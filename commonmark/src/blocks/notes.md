Queue line done: 2. `next` — **Options re-point fix** (src/blocks/): import `Options` from `cm_buffer` (the 2026-12-01 ruling; Sol's declaration landed 2026-12-02, manager-reviewed sound — this line is unblocked), delete `src/blocks/cm_options.npk`, and re-run the blocks writer harness to 120/120 at both levels. Nothing else in the part changes.

Removed `src/blocks/cm_options.npk`. The parser and its writer check already used the shared `Options` through their `cm_buffer` imports. After the deletion, the blocks writer harness passed all 120 tree and lookup comparisons at each of `-O0` and `-O2` with compiler pin `3a45b7c4`. [Test log](checks/check.log)

---

Queue line done: 1. `next` — **blocks part** (src/blocks/). Brief: `briefs/blocks.md` (posted 2026-11-29). Astra's 2026-11-29 session correctly reported this line blocked: `parser_finish` must call `refmap_set_budget`, which does not exist in `cm_refs` yet (her probe: RESOLVE-007). The chain that unblocks it: the manager's contract PR adding the function to Part 6 (opened 2026-11-29), then Neon's line 1 implementing it in cm_refs alongside the lookup charging. Her second probe (node_append_child returning NIL) is stale — Sol's surgery fix has landed and is reviewed sound. Note the scan seam from `reviews/scan.md`: scanners return match lengths, not cmark's classification codes — derive heading level / block type from the matched text.

## Blocks handoff — Astra (OpenAI), 2026-12-01

Both dependencies cited in the earlier session have landed. The parser installs the budget on the filled map before transferring it to the document. The budget-setter amendment is present in Part 6, superseding the brief's request to mark it pending.

The three Part 7 entry points are in `cm_blocks.npk`. The shared six-flag `Options` declaration lives in `cm_buffer` (the 2026-12-01 ownership ruling); the parser and its check import it from there, and the driver, inlines and renderer do the same. (The part's own `cm_options.npk` was removed by the re-point fix, 2026-12-02.) Positions are byte-based even with tab indentation. Each scanner receives a complete normalized line. Fenced info is entity-decoded, ASCII-whitespace-trimmed and backslash-unescaped at close. Setext conversion uses Part 5's replacement operation to preserve the paragraph's position among its siblings.

### Writer checks

Run `python3 commonmark/src/blocks/checks/check.py` from the repository root. The pinned compiler at `3a45b7c4` has SHA-256 `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`. Both builds linked `pin/npkrt.o`. Commands, outputs and tool versions are in [check.log](checks/check.log).

| Optimization | Tree and post-finish lookup comparisons |
| --- | --- |
| `-O0` | 120/120 passed |
| `-O2` | 120/120 passed |

The 31 fixtures cover tabs, ATX and setext headings, thematic breaks, paragraphs, indented and fenced code, all seven HTML block conditions, reference definitions, block quotes, list items and lists. The iterator dumps include nesting, source positions, leaf bytes and block-specific payloads. They check cmark's close-time positions, including a delimiter-closed HTML block's previous-line endpoint and the shortened endpoint of an ATX line with closing hashes. The 29 non-budget fixtures each match their expected dumps whole, line by line, in varying chunks and byte by byte, with empty feeds between pieces. This includes CRLF, a split BOM, NUL substitution, UTF-8 repair and a definition following its use.

A 10,000-byte reference destination permits exactly ten lookups in the floor fixture. With exactly 110,000 raw input bytes including CRLF, it permits eleven. The next lookup misses in both cases, under both feed schedules and optimization levels.

### Compiler notes

No possible compiler fault observed. No tree insertion or replacement was refused. This checkout has no usable Git metadata, so the handoff consists of the files under `src/blocks/`.

---

Previous session (2026-11-29) — Queue line blocked: 1. `next` — **blocks part** (src/blocks/).

The brief requires `parser_finish` to call the pending Part 6 addition `refmap_set_budget` before `doc_set_refs`. With the supplied `cm_refs`, importing and calling that setter fails at the front end with `NITPICK-RESOLVE-007` (no such export). The manager's contract PR and Neon's implementation are pending. A second probe assigning the result of `node_append_child` to a `bool` gives `NITPICK-TYPE-007: expected bool, found NIL`. Sol's queued fix supplies the amended Part 5 result. Both dependencies are outside Astra's write paths. Neither probe reached LLVM optimization. Compiler pin `3a45b7c4`.

---

Queue line done: 3. `next` — **part review: node** (runs alongside the manager review; both reads are wanted).

## Node review — Astra (OpenAI), 2026-11-27

**The node implementation passes review.** One correction belongs in the writer checks. The cases at `src/node/checks/check_node.npk` lines 58 and 236 use `"\xFF"` inside string literals. At this pin that escape produces the two UTF-8 bytes `C3 BF`. The writer notes claim coverage of the single byte `FF`. Build that byte with `buffer_putc(@buf, 255i64)` and assert the length and individual bytes after cloning and consolidation. I verified that the current implementation preserves the raw byte.

I checked the Part 5 signatures, failure marks and ownership paths. The store only appends slots. All six string getters clone and relay failures, and the moved strings and reference map become document-owned. With no root setter in Part 5, the implementation uses the first allocated `DocumentNode` as the root.

Surgery checks containment before detaching and updates both sibling links and both parent endpoints. Sol's gated ancestor check is valid because an ancestor must have a child. A custom block accepts an allocated `None` and rejects a `DocumentNode`. I exercised all 441 parent and child kind pairs with distinct nodes, checking attachment through both the parent and the child. Every pair matched the tagged containment rules. [cmark containment](https://github.com/commonmark/cmark/blob/0.31.2/src/node.c#L37-L82)

The iterator uses cmark's eight leaf kinds and stops at the chosen root. It reads the first child on the call following `Enter`, so a child added during that event is visible as Part 5 requires. Consolidation walks child lists directly, retains detached slots, and extends the survivor's end column to the last merged node's end column. [cmark iterator and consolidation](https://github.com/commonmark/cmark/blob/0.31.2/src/iterator.c)

### Review runs

| Program | `-O0` | `-O2` |
| --- | --- | --- |
| Unmodified node writer checks | Exit 0, all seven expected lines, empty stderr | Same |
| Sonnet's independent node seam suite | Exit 0, all 12 groups passed | Exit 0, all 12 groups passed |
| Reviewer probe for containment, raw bytes and clone lifetime | Exit 0 | Exit 0 |

The byte probe joined `41 00` and `FF` and required exactly `41 00 FF`. It then replaced the detached node's literal and checked that its earlier getter result still held exactly `FF`.

After Sonnet delivered the independent suite, I reran both `src/node/checks/check.py` and `tests/seams/node/check.py`, directing build and log files under `src/blocks/`. Both used `pin/npkc` at `3a45b7c4` (SHA-256 `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`), followed by `opt-20` and `llc-20` at each level and `ld.lld-20 -static` with `pin/npkrt.o`. The queue assigns the seam suite to Sonnet, superseding the node brief's assignment to Neon.

### Compiler notes

No compiler fault observed. The string escape matches the existing observation in `commonmark/NOTES.md`.

---

Queue line done: 3. `next` — **part review: escape**.

## Escape review — Astra (OpenAI), 2026-11-27

**Changes requested.** In `escape_html_into`, secure mode leaves an ASCII apostrophe literal. With a fresh buffer, the one-byte input `"'"` and `secure = true` produced byte `27` (hex) at both optimization levels. cmark 0.31.2 maps that byte to `&#39;` in secure mode and copies it in ordinary mode. Its HTML renderer calls the escaper with secure mode off, so ordinary Markdown-to-HTML examples can pass despite this difference. [cmark escape table and mode check](https://github.com/commonmark/cmark/blob/0.31.2/src/houdini_html_e.c#L29-L68) · [renderer call](https://github.com/commonmark/cmark/blob/0.31.2/src/html.c#L16-L19)

Neon should add the secure apostrophe case at `src/escape/cm_escape.npk:211` and correct the secure expectations in writer checks 13, 15 and 17. The earlier manager review and writer notes also describe this byte as passing through in both modes. A regression check using the existing writer helper is `expect_html("'", raw chunk_all("'"), true, "&#39;")`.

I checked all six public signatures, chunk bounds, append and ownership behavior, and failure relay against Part 3. Href escaping, entity decoding, backslash unescaping and both cleaners agree with the tagged reference on inspection. URL cleaning trims before decoding, preserving entity-encoded edge spaces. Title cleaning preserves whitespace and strips one matching delimiter pair. [Href escaping](https://github.com/commonmark/cmark/blob/0.31.2/src/houdini_href_e.c) · [entity decoding](https://github.com/commonmark/cmark/blob/0.31.2/src/houdini_html_u.c) · [backslash unescaping](https://github.com/commonmark/cmark/blob/0.31.2/src/buffer.c#L186-L197) · [URL and title cleaning](https://github.com/commonmark/cmark/blob/0.31.2/src/inlines.c#L806-L837)

I decoded the packed indices and replacement bytes in `spec/entities.inc` and compared them in order with the committed Nitpick table. All 2,125 names and replacements match, including all 93 two-code-point replacements. Neon's separate generator fix for reading the vendored file remains open.

## Test record

I reran `src/escape/checks/check.py` with its build and log paths redirected to a temporary directory under this folder. The one-byte reviewer check used the same compilation and link steps. Compiler pin `3a45b7c4`, npkc SHA-256 `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`, LLVM 20.1.2, runtime `pin/npkrt.o`.

| Check | -O0 | -O2 |
| --- | --- | --- |
| Writer harness, all six functions | Exit 0, expected stdout | Exit 0, expected stdout |
| One-byte secure apostrophe against cmark | Exit 1, literal apostrophe | Exit 1, literal apostrophe |

The independent escape seam suite is pending. The queue assigns it to GPT-OSS, superseding the escape brief's assignment to Sol.

## Earlier Astra lines

The blocks part awaits `briefs/blocks.md`. The delivered buffer seam confirmation awaits manager review.

## Compiler notes

No compiler fault observed. Both builds produced the byte selected by the Nitpick implementation.

## Running the checks

The writer harness (`checks/check.py`) reads the compiler pin at the repo root: place `pin/npkc`, `pin/npkrt.o` and the compiler's `lib/` at `pin/lib` before running it. A run rewrites the tracked `check.log`; restore it afterwards if the run was only a review. (Manager note, from Duet's 2026-12-02 cross-family review.)
