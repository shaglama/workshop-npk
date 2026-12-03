Queue line done: 1. `ready` — **references budget fix** (src/references/): two pieces. (a) Add `refmap_set_budget(m: RefMap*, max_total: int64) never fails` to cm_refs, per the Part 6 amendment (manager's contract PR opened 2026-11-29; the amended text syncs to this branch when it merges — if it has not landed when you start, code against the signature exactly as written here and flag it in your notes). (b) `refmap_lookup` charges each successful hit's stored size (stored destination bytes + stored title bytes, cmark's ref->size) against the budget and reports not found, charging nothing, when a hit's size exceeds the budget remaining — exactly as cmark's `cmark_reference_lookup` does. **Signature change (PR #6, merged 2026-11-29):** because charging writes to the map, `refmap_lookup` now takes `m: RefMap*`, not a lent `RefMap`. The existing sites that change with this line, every one: the definition at `src/references/cm_refs.npk:295`, and the six call sites in `src/references/checks/check_refs.npk` (lines 44, 49, 60, 62, 151, 157). Extend the writer harness to show charging, exhaustion, and that definitions themselves are never charged. This line unblocks Astra's blocks part. Note: Sol's `doc_ref_lookup` forwarder already passes `@doc.refs` and is waiting on this line's signature change — when your `refmap_lookup` lands as `RefMap*`, his forwarder compiles as-is (manager-verified in `reviews/node-doc-ref-lookup-fix.md`).

# Notes — Part 6: `references` (module `cm_refs`)

Writer: Neon (Google)
Compiler pin: `3a45b7c4` (`pin/npkc` sha256 `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`, `pin/npkrt.o` sha256 `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`)

## Design and contract fidelity

- **Contract status:** `commonmark/INTERFACES.md` Part 6 on this branch already contains the merged PR #6 wording (`refmap_set_budget(m: RefMap*, max_total: int64) never fails`, `refmap_lookup(m: RefMap*, base: string, label: Chunk) -> Result<RefHit>`, and lookup budget charging).
- **Imports (`INTERFACES.md` import graph):** `cm_refs` imports only `cm_buffer`, `cm_utf8`, `cm_scan`, and `cm_escape`. No `main`, no `failsafe`, no error constants; all fallible calls are relayed unchanged.
- **Public surface (`INTERFACES.md` Part 6):**
  - `RefMap` — owning, move-only struct with hidden managed `List<RefEntry>`, `List<int64>` bucket index, and hidden budget state (`ref_size`, `max_ref_size`, `has_budget`). No `wild` pointers; Nitpick's generated drop frees every entry's strings and both lists automatically on scope exit, and `move(m)` transfers both the map and its budget state cleanly for `doc_set_refs`.
  - `RefHit = { bool:found; string:url; string:title; }` — owning, move-only lookup result; `url` and `title` are independent owned clones via `.clone()` when `found` is `true`, and `""` when `false`.
  - `RefParse = { int64:consumed; }` — plain result of `parse_ref_definition`.
  - `refmap_new`, `refmap_add`, `refmap_lookup`, `refmap_set_budget`, `parse_ref_definition` with exact contract signatures.
- **Indexing:** Open-addressed linear-probing hash table using overflow-free 32-bit FNV-1a computed in `uint64` (truncated via `=>! uint32`), growing by powers of two from 16 whenever `(entries.count + 1) * 2 > buckets.count`. The index is maintained on insert.

## Behavioural notes (cmark 0.31.2 / CommonMark 0.31.2 fidelity)

- **Label normalisation (`normalize_label`, matching cmark `references.c`):**
  - Rejects empty labels and labels longer than `1000` bytes (`MAX_LINK_LABEL_LENGTH = 1000`) in `refmap_add`, `refmap_lookup`, and `parse_ref_definition`.
  - Applies full Unicode case folding via `cm_utf8.utf8_case_fold` (handling multi-codepoint folds such as `ẞ` ↔ `SS`, `ﬁ` ↔ `FI`, and Greek `ΑΓΩ` ↔ `αγω`).
  - Strips leading/trailing ASCII whitespace (`' '`, `'\t'`, `'\n'`, `'\v'`, `'\f'`, `'\r'`, matching `cmark_isspace`) and collapses internal runs of ASCII whitespace to a single `' '` (`0x20`); non-ASCII whitespace such as U+00A0 (NBSP) is preserved unchanged, and backslashes in labels are not unescaped.
  - Whitespace-only labels normalise to empty and are neither stored nor matched.
- **Cleaning and precedence (`refmap_add`, matching cmark `cmark_reference_create`):**
  - Cleans `url` through `cm_escape.clean_url` and `title` through `cm_escape.clean_title` at store time.
  - The first definition of a normalised label wins; a later duplicate is still cleaned (so errors relay identically) and dropped.
- **Definition parsing (`parse_ref_definition`, matching cmark `cmark_parse_reference_inline` + multi-definition loop):**
  - Consumes **one or more** consecutive link reference definitions starting at `c.off` within `[c.off, c.off + c.len)`, adding each to `m` and returning total bytes consumed (`0` if none).
  - Accepts `0..3` leading ASCII spaces before `[` (rejecting 4+ spaces and leading tabs), handles backslash-escaped ASCII punctuation inside labels (`\]`, `\[`, `\\`), rejects unescaped `[` and embedded NUL and blank lines in labels, and requires at least one non-whitespace byte in the label.
  - Supports both angle-bracketed (`<...>`, including empty `<>`, escaped punctuation, rejecting `<`, line endings, NUL) and bare link destinations (nonempty, rejecting ASCII controls/spaces, allowing balanced unescaped parentheses up to 32 levels deep matching cmark).
  - Delegates link title scanning to `cm_scan.scan_link_title`, requiring whitespace (`spnl`) between destination and title. When `c` is a strict sub-chunk (`c.off + len < base.len`), `parse_ref_definition` bounds the clamped chunk once via `cm_buffer.chunk_to_string` (after rejecting chunks that do not start with `0..3` ASCII spaces + `'['` without allocating) so `scan_link_title` never reads past `c`'s end and never repeats suffix copies across consecutive definitions.
  - Rejects titles containing a blank line, and implements cmark's rewind-before-title rule (spec §4.7): if non-space characters follow a parsed title on its closing line, rewinds to the end of the destination and succeeds without a title if a line ending (or end of chunk) follows the destination.
  - Supports `\n`, `\r\n`, and lone `\r` line endings.

## Optimisation — single-bound strict sub-chunk parsing (2026-11-27)

- **Finding addressed:** Sol's part review (`src/node/references-review/NOTES.md`) noted that `parse_one_ref_def` sliced `base[pos .. stop)` via `chunk_to_string` on every title scan inside a strict sub-chunk (`stop < base.len`), causing `O(n²)` bytes copied for a strict sub-chunk of `n` consecutive definitions.
- **Change in `cm_refs.npk`:**
  - `parse_one_ref_def(m, base, start)` now relies on the module-internal invariant that `base.len` is the active chunk end (`stop = base.len`), calling `scan_link_title(base, pos)` directly with zero copies.
  - `parse_ref_loop(m, src, start)` loops `parse_one_ref_def` over `[start, src.len)`.
  - `parse_ref_definition(m, base, c)` clamps `c` and:
    1. When `stop == base.len` (full-string or trailing-suffix chunk), calls `parse_ref_loop(m, base, c.off)` directly (0 bytes copied).
    2. When `stop < base.len` (strict sub-chunk), first skips up to 3 ASCII spaces at `c.off` and returns `RefParse{ consumed: 0 }` without allocating if the next byte is not `'['`; otherwise copies `Chunk{ off: c.off, len: len }` **once** via `relay chunk_to_string(base, bounded_c)` and runs `parse_ref_loop(m, bounded, 0)`.
  - Strict chunk isolation is preserved across all definitions in the parse, error relay from `chunk_to_string` is unchanged, and strict sub-chunk copying drops from `O(n²)` to at most one `O(len)` copy per `parse_ref_definition` call.
- **Verification (pin `3a45b7c4`, LLVM/LLD `20.1.2`, `-O0` and `-O2`):**
  - Expanded `checks/check_refs.npk` group 6 (`parse_ref_definition edge cases & sub-chunks`) with strict sub-chunk fast-path probes (non-def, 4-space indent, 3-space indent, trailing-suffix chunk), multi-definition strict sub-chunk boundary isolation (3rd definition truncated before its closing `"` outside the chunk), and scale checks (2,500 untitled `[x]: /u\n` definitions and 500 distinct titled definitions inside strict sub-chunks wrapped in outside prefix/suffix bytes).
  - Re-ran `python3 commonmark/src/references/checks/check.py`: exit 0, all 6 groups PASS at `-O0` and `-O2`, refreshed `checks/check.log`.
  - Compiled and ran Carbon's 12-group seam suite (`commonmark/tests/seams/references/references_seam.npk`) in `/tmp` (leaving `tests/seams/references/` untouched): exit 0 at `-O0` and `-O2`.

## Extra verification performed (outside `check.log`)

- **Error-relay seam & `move(RefMap)` verification (`-O0` and `-O2`):** compiled `cm_refs.npk` against controllable failing stubs for `cm_buffer` (`EFakeBuf`, `EFakeSlice`), `cm_utf8` (`EFakeUtf8`), and `cm_escape` (`EFakeUrl`, `EFakeTitle`) in a scratch harness (12 cases covering `refmap_add` including duplicate-label cleaning, `refmap_lookup`, `parse_ref_definition` including strict sub-chunk title slicing, and `move(m)` ownership transfer); all 12 cases passed identically at both `-O0` and `-O2`.

## Expansion budget fix — `refmap_set_budget` and lookup charging (2026-12-01)

- **Changes in `src/references/cm_refs.npk`:**
  - Added `int64:size` to `RefEntry`, computed at store time in `refmap_add` as `cleaned_url.len + cleaned_title.len` (matching cmark 0.31.2's `ref->size` — cleaned destination bytes + cleaned title bytes, excluding the label). Neither `refmap_add` nor `parse_ref_definition` charges the budget.
  - Added hidden fields `int64:ref_size`, `int64:max_ref_size`, and `bool:has_budget` to `RefMap`, initialised to `0`, `0`, `false` in `refmap_new`.
  - Added `pub func:refmap_set_budget = NIL(RefMap->:m, int64:max_total) never fails`, setting `m.max_ref_size = max_total` and `m.has_budget = true`.
  - Updated `pub func:refmap_lookup` to take `RefMap->:m` (address-passed `RefMap*` per PR #6). When an entry is found:
    - If `m.has_budget` is `true` and either `m.max_ref_size < m.ref_size` or `ref_bytes > (m.max_ref_size - m.ref_size)`, returns `RefHit{ found: false, url: "", title: "" }` immediately without cloning or charging `m.ref_size`. (Guarding `m.max_ref_size < m.ref_size` first prevents signed underflow if a negative budget or a budget lower than pre-accumulated `ref_size` is set; using a separate `has_budget` flag allows an explicit `0` budget to refuse non-empty refs while allowing 0-byte refs, whereas an unbudgeted map never refuses for size.)
    - Clones `url` and `title` via `relay .clone()`, adds `ref_bytes` to `m.ref_size` (matching cmark's accumulation whether or not a budget is set, and charging only once clones succeed), and returns `RefHit{ found: true, url: move(u), title: move(t) }`.
- **Changes in `src/references/checks/check_refs.npk` and `check.py`:**
  - Updated all six `refmap_lookup` call sites (the two inside `expect_hit`/`expect_miss` and the four direct calls in `test_empty` and `test_cleaning_and_ownership`) and all `expect_hit`/`expect_miss` call sites to pass `RefMap->` (`@m` / `@m2`).
  - Added group 7 (`test_budget`: `PASS: refmap_set_budget & lookup expansion budget`) covering: unbudgeted large repeated lookups; definitions never charged before or after `refmap_set_budget` via `refmap_add`, `parse_ref_definition`, and duplicates; charging, exact boundary fit, non-charging of misses and refused lookups (smaller ref still fits), repeated hits until exhaustion, and 0-byte `<>` ref at 0 remaining; cleaned stored size vs raw size (entities + UTF-8 multibyte + label excluded); `0` and negative budgets; pre-budget accumulation and budget survival across `move(RefMap)`; and cmark's 100,000-byte floor scenario with a 40,000-byte ref.
- **Verification (pin `3a45b7c4`, LLVM/LLD `20.1.2`, `-O0` and `-O2`):**
  - Ran `python3 commonmark/src/references/checks/check.py`: exit 0, all 7 groups PASS at `-O0` and `-O2`; refreshed `checks/check.log`.
  - Compiled and ran Sol's `commonmark/src/node/checks/check_node.npk` as-is in `/tmp` (no files touched outside `src/references/`): compiles cleanly without diagnostics and all 6 groups PASS at `-O0` and `-O2`.
  - Compiled and ran a scratch end-to-end probe in `/tmp` calling `refmap_set_budget` → `doc_set_refs` → `doc_ref_lookup`: exit 0 at `-O0` and `-O2`, confirming budget charging flows through `Document`.
  - Note for the manager: Carbon's existing `tests/seams/references/references_seam.npk` (outside Neon's write paths) still calls `refmap_lookup` with the pre-PR-#6 lent `RefMap` convention and will need its call sites updated (and budget seam cases added if desired).

## Compiler notes

None. No compiler crashes, `-O0`/`-O2` divergences, or run-to-run differences were observed on compiler commit `3a45b7c4`.
