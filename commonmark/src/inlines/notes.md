Queue line done: 5. `ready` — **fix round: `--smart` quote straight after an opening bracket, followed at once by another quote, closes when it should open** (src/inlines/, smart punctuation, the can-open test after `(`/`[`). Acceptance review finding 3, word for word: `(""`: cmark gives `(“”`; the port gives `(””`. `[""]`: cmark gives `[“”]`; the port gives `[””]`. `('')`: cmark gives `(‘’)`; the port gives `(’’)`. Single quotes in these spots are otherwise right (`("x`, `(" x`, `(""b`, `""` and `a ""` all match). Add the three cases to the inlines writer checks (run with `--smart`); checks pass at -O0 and -O2. **model: Carbon** — the smart-punctuation state machine is his.

# Part 8 (`inlines` / `cm_inlines`) smart-quote opening-after-bracket fix — Carbon (Google), 2026-12-03

## What changed

- **`cm_inlines.npk` (`handle_delim`).** Updated the `'` / `"` `can_open` condition from `left_flanking && !right_flanking && before_char != 93i64 && before_char != 41i64` to `left_flanking && (!right_flanking || before_char == 40i64 || before_char == 91i64) && before_char != 93i64 && before_char != 41i64`, matching `cmark` 0.31.2's `scan_delims` in `src/inlines.c` (`(!right_flanking || before_char == '(' || before_char == '[')`). When a quote immediately follows `(` or `[` and is followed by another punctuation character (such as a second quote or emphasis marker), it is both left- and right-flanking and now retains `can_open = true` alongside `can_close = true` so a subsequent closing quote matches it as an opener (while an unmatched quote in `(""b` still resolves to `”` via `can_close`).
- **`checks/cases.py` (+4 cases, 70 total, all with `smart=True`).** Added the three acceptance-review cases (`smart-open-paren-empty-double-quotes` on `(""`, `smart-open-bracket-empty-double-quotes` on `[""]`, `smart-open-paren-empty-single-quotes` on `('')`) plus `smart-bracket-quote-boundaries` covering `("x`, `(" x`, `(""b`, `""`, `a ""`, `['']`, `("")`, `("*a*")`, `[""](/u)`, and non-`(`/`[` punctuation `)"", ]"", {""`.

## Verification

Run from the repository root:

```sh
python3 -B commonmark/src/inlines/checks/check.py
```

Compiler pin `3a45b7c4`, Ubuntu LLVM / LLD `20.1.2`:

- `pin/npkc` SHA-256: `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`
- `pin/npkrt.o` SHA-256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`

| Suite | `-O0` | `-O2` |
| --- | --- | --- |
| Spec-worked fixture batch (`checks/cases.py`, 70 cases) | 70/70 PASS, exit 0, empty stderr | 70/70 PASS, exit 0, empty stderr |
| Programmatic self-checks (rootless/empty docs, raw `0x00`/`0xFF`, linear-time adversarial stress) | PASS | PASS |
| `-O0` vs `-O2` stdout comparison | Byte-identical (`05c8968f503951e54e75dea84b27dd8ccf4b02e64b0359652f6fc5dbdb487691`) | Same |

Full commands, tool versions, hashes, and per-case results are recorded in [check.log](checks/check.log).

- **Mutant & end-to-end checks (in scratch outside the repo).** Four targeted mutants (`no_open_brackets`, restoring `!right_flanking`; `paren_only`, omitting `before_char == 91i64`; `bracket_only`, omitting `before_char == 40i64`; and `any_punct`, allowing any `before_is_punct` to open) were compiled and run at `-O0` and `-O2`, and all four failed as expected at both optimization levels (4, 2, 3, and 1 failing cases respectively). Building `src/driver/cm_main.npk` in scratch at `-O0` and `-O2` verified exact `--smart` HTML output on `(""` (`<p>(“”</p>\n`), `[""]` (`<p>[“”]</p>\n`), `('')` (`<p>(‘’)</p>\n`), `("x` (`<p>(“x</p>\n`), `(" x` (`<p>(” x</p>\n`), `(""b` (`<p>(”“b</p>\n`), `""` (`<p>“”</p>\n`), `a ""` (`<p>a “”</p>\n`), `['']` (`<p>[‘’]</p>\n`), `("")` (`<p>(“”)</p>\n`), `("*a*")` (`<p>(“<em>a</em>”)</p>\n`), `[""](/u)` (`<p><a href="/u">“”</a></p>\n`), and `)"", ]"", {""` (`<p>)””, ]””, {””</p>\n`), plus `652/652` CommonMark 0.31.2 spec examples under `--unsafe` (`580/652` default) at both `-O0` and `-O2`.

## Compiler notes

No possible compiler faults observed: no crashes, no `-O0` vs `-O2` differences, and no run-to-run variation.

---

Previous session (2026-12-03, earlier):

Queue line done: 4. `ready` — **fix round: a trailing tab before a line ending is kept** (src/inlines/, line-end handling). Acceptance review finding 2: cmark strips trailing spaces *and tabs* before a soft or hard break; the port stops at the tab. Word for word: `a\t\nb`: cmark gives `<p>a\nb</p>`; the port gives `<p>a\t\nb</p>`. `a \t\nb`: the port gives `<p>a \t\nb</p>`. `a\t  \nb`: cmark gives `<p>a<br />\nb</p>`; the port gives `<p>a\t<br />\nb</p>`. With `--nobreaks`, a tab survives before the space. Add the cases to the inlines writer checks; checks pass at -O0 and -O2. **model: Carbon** — line-end handling lives in his inlines code.

# Part 8 (`inlines` / `cm_inlines`) trailing-tab line-end fix — Carbon (Google), 2026-12-03

## What changed

- **`cm_inlines.npk` (`parse_block_inlines` plain-text branch).** Replaced space-only (`== 32i64`) backward stripping before `\n` / `\r` with `is_cmark_space` (`' '`, `'\t'`, `'\n'`, `'\v'`, `'\f'`, `'\r'`), matching `cmark` 0.31.2's `S_is_line_end_char(peek_char(subj))` + `cmark_chunk_rtrim(&contents)` in `src/inlines.c` while keeping `handle_newline`'s hard-break check (`input[nlpos - 1] == ' ' && input[nlpos - 2] == ' '`) on the untrimmed subject bytes.
- **`checks/cases.py` (+4 cases, 66 total, plus updated expectation in `breaks-block-ends-headings-and-tabs`).** Corrected `"foo\t\nbar"` in `breaks-block-ends-headings-and-tabs` to strip the trailing tab per `cmark`, and added `breaks-trailing-tab-soft` (`"a\t\nb"`), `breaks-trailing-space-tab-soft` (`"a \t\nb"`), `breaks-trailing-tab-two-spaces-hard` (`"a\t  \nb"`), and `breaks-trailing-tabs-boundaries` (`"a  \t\nb"`, `"a\t\t\nb"`, `"*a*\t\nb"`, `"*a*\t  \nb"`, `"a\tb\t\nc"`, `"a\t\\\nb"`, `"a\u00a0\t\nb"`, `"a\t\r\nb"`).

## Verification

Run from the repository root:

```sh
python3 -B commonmark/src/inlines/checks/check.py
```

Compiler pin `3a45b7c4`, Ubuntu LLVM / LLD `20.1.2`:

- `pin/npkc` SHA-256: `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`
- `pin/npkrt.o` SHA-256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`

| Suite | `-O0` | `-O2` |
| --- | --- | --- |
| Spec-worked fixture batch (`checks/cases.py`, 66 cases) | 66/66 PASS, exit 0, empty stderr | 66/66 PASS, exit 0, empty stderr |
| Programmatic self-checks (rootless/empty docs, raw `0x00`/`0xFF`, linear-time adversarial stress) | PASS | PASS |
| `-O0` vs `-O2` stdout comparison | Byte-identical (`ee7c077be52e1dfeb8c678337b71ffe088e1d29534d4579e513810f9cfb959da`) | Same |

Full commands, tool versions, hashes, and per-case results are recorded in [check.log](checks/check.log).

- **Mutant & end-to-end checks (in scratch outside the repo).** Two targeted mutants (`space_only`, restoring `== 32i64`, and `no_rtrim`, disabling line-end trailing whitespace stripping) were compiled and run at `-O0` and `-O2`; `space_only` failed all 5 trailing-tab cases and `no_rtrim` failed all 6 break-trimming cases at both optimization levels. Building `src/driver/cm_main.npk` in scratch at `-O0` and `-O2` verified exact HTML output on `a\t\nb` (`<p>a\nb</p>\n`, and `<p>a b</p>\n` under `--nobreaks`), `a \t\nb` (`<p>a\nb</p>\n`, and `<p>a b</p>\n` under `--nobreaks`), `a\t  \nb` (`<p>a<br />\nb</p>\n`), `a  \t\nb` (`<p>a\nb</p>\n`), `a\tb\t\nc` (`<p>a\tb\nc</p>\n`), `*a*\t\nb` (`<p><em>a</em>\nb</p>\n`), `*a*\t  \nb` (`<p><em>a</em><br />\nb</p>\n`), and `a\t\\\nb` (`<p>a\t<br />\nb</p>\n`), plus `652/652` CommonMark 0.31.2 spec examples under `--unsafe` (`580/652` default) at both `-O0` and `-O2`.

## Compiler notes

No possible compiler faults observed: no crashes, no `-O0` vs `-O2` differences, and no run-to-run variation.

---

Previous session (2026-12-03, earlier):

Queue line done: 3. `next` — **fix round: entity references not decoded inside autolinks** (src/inlines/). Management's acceptance review (2026-12-03, `results/top/2026-12-03-commonmark-acceptance-review` in the exchange), finding 1: cmark decodes entity and numeric character references inside autolinks (its `cmark_clean_autolink` unescapes them); the port escapes the `&` again on output. Word for word from the review: `<http://a/&amp;>`: cmark gives `<a href="http://a/&amp;">http://a/&amp;</a>`; the port gives `<a href="http://a/&amp;amp;">http://a/&amp;amp;</a>`. `<http://a/&#35;>`: cmark gives `href="http://a/#"`, text `http://a/#`; the port gives `href="http://a/&amp;#35;"`. `<tp:&#0;>`: cmark gives `href="tp:%EF%BF%BD"`; the port gives `href="tp:&amp;#0;"`. Entities in ordinary links already match cmark; the difference is specific to autolinks. Add all three cases to the inlines writer checks so it stays fixed; checks pass at -O0 and -O2. **model: Carbon** — the autolink path is his inlines code, and his inlines delivery was the most exacting in the port.

# Part 8 (`inlines` / `cm_inlines`) autolink entity fix — Carbon (Google), 2026-12-03

## What changed

- **`cm_inlines.npk` (`append_autolink` / `handle_pointy_brace`).** Replaced raw slicing of URI and email autolinks with `append_autolink`, mirroring `cmark` 0.31.2's `make_autolink` + `cmark_clean_autolink` + `make_str_with_entities`: trims ASCII whitespace before decoding (preserving any entity-decoded whitespace), unescapes HTML entity and numeric character references through `cm_escape`'s `unescape_entities_into` (without backslash unescaping), and stores the decoded string in both the `Link` destination (`mailto:`-prefixed for email autolinks) and its child `Text` literal.
- **`checks/cases.py` (+4 cases, 62 total).** Added all three acceptance-review cases (`autolinks-entity-amp` on `<http://a/&amp;>`, `autolinks-entity-num-hash` on `<http://a/&#35;>`, `autolinks-entity-num-nul` on `<tp:&#0;>`) plus `autolinks-entity-named-hex-backslash-nonentity` covering named non-ASCII entities (`&ouml;`), hexadecimal numeric references (`&#x23;&#X41;`), literal backslash retention before a decoded entity (`\&amp;` -> `\&`), and unrecognized/unterminated entity preservation (`&MadeUpEntity;&copy`).

## Verification

Run from the repository root:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 commonmark/src/inlines/checks/check.py
```

Compiler pin `3a45b7c4`, Ubuntu LLVM / LLD `20.1.2`:

- `pin/npkc` SHA-256: `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`
- `pin/npkrt.o` SHA-256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`

| Suite | `-O0` | `-O2` |
| --- | --- | --- |
| Spec-worked fixture batch (`checks/cases.py`, 62 cases) | 62/62 PASS, exit 0, empty stderr | 62/62 PASS, exit 0, empty stderr |
| Programmatic self-checks (rootless/empty docs, raw `0x00`/`0xFF`, linear-time adversarial stress) | PASS | PASS |
| `-O0` vs `-O2` stdout comparison | Byte-identical (`b5255a6f9b62f577d13e76883a0f6e876e4b924bbb6330d8e4454ba4a0f2ef2e`) | Same |

Full commands, tool versions, hashes, and per-case results are recorded in [check.log](checks/check.log).

- **Mutant & end-to-end checks (in scratch outside the repo).** Three targeted mutants (`raw_both`, `raw_url_only`, `raw_text_only`) were compiled and run at `-O0` and `-O2`; each mutant failed all 4 new autolink-entity cases at both optimization levels. Building `src/driver/cm_main.npk` in scratch at `-O0` and `-O2` verified exact HTML output on `<http://a/&amp;>` (`<p><a href="http://a/&amp;">http://a/&amp;</a></p>`), `<http://a/&#35;>` (`<p><a href="http://a/#">http://a/#</a></p>`), `<tp:&#0;>` (`<p><a href="tp:%EF%BF%BD">tp:</a></p>`, with U+FFFD in text), `<http://a/&ouml;>`, and `<http://a/\&amp;>`, plus `652/652` CommonMark 0.31.2 spec examples under `--unsafe` at both `-O0` and `-O2`.

## Compiler notes

No possible compiler faults observed: no crashes, no `-O0` vs `-O2` differences, and no run-to-run variation.

---

Previous session (2026-12-02):

Queue line done: 2. `next` — **inlines part** (src/inlines/). Brief: `briefs/inlines.md` (posted 2026-11-29). Note the scan seam from `reviews/scan.md`, as for blocks, and the Part 4 caller duty the brief spells out. Nothing else is queued for Carbon until the inlines part is reviewed.

# Part 8 (`inlines` / `cm_inlines`) — Carbon (Google), 2026-12-02

## Implementation summary

`cm_inlines.npk` implements `process_inlines(doc: Document*, opts: Options) -> Result<NIL>` per `INTERFACES.md` Part 8 and `briefs/inlines.md`, porting `cmark` 0.31.2's `src/inlines.c`:

- **Module & contract discipline.** Module `cm_inlines` imports only `cm_buffer` (including the shared `Options` and `Chunk` declarations), `cm_utf8`, `cm_escape`, `cm_scan`, `cm_node`, and `cm_refs` (`RefHit`), preserving the frozen acyclic import graph. It contains no `main`, `failsafe`, or error constants, stores no `Chunk` views across calls, and relays every fallible call unchanged via `relay`.
- **Strict walk mutation discipline (Part 5 & Part 8).** Each `Paragraph` or `Heading` block's stored content is parsed into an internal `InlPool` arena (where emphasis delimiter resolution and link/image bracket nesting run before touching the `Document`). During the `iter_new` / `iter_next` walk, `process_inlines` edits only the fields of the node whose `Event.Enter` was just yielded (`node_set_literal` clearing the block's raw text to `""`, or populating a newly entered inline child's literal / link URL & title) and appends only direct children to that exact `Event.Enter` node via `node_append_child` (trapping via `#unreachable()` if any append were ever refused; none were). Zero calls are made to `node_unlink`, `node_replace`, `node_insert_before`, `node_insert_after`, or `consolidate_text_nodes` during the walk.
- **Scanner bounding & Part 4 HTML caller duties.** Each block's trimmed content is materialized as an exact-length `input` string before scanning, so `cm_scan` calls never cross a sub-chunk boundary. `handle_pointy_brace` checks URI autolinks, email autolinks, and `scan_html_tag`, then special-cases the short comments `<!-->` and `<!--->` before calling `scan_html_comment`, and verifies both the closing delimiters (`?>`, `>`, `]]>`) and total bounds (`pos + n + 3 <= input.len`, `pos + n + 2 <= input.len`, `pos + n + 5 <= input.len`) for `scan_html_pi`, `scan_html_declaration`, and `scan_html_cdata`.
- **Linear-time worst-case guarantees.** Unmatched backtick runs cache per-length last-seen offsets (`scanned_for_backticks` + `backticks`), `process_emphasis` maintains the 24-slot `openers_bottom` table indexed by `(delim_char, orig_len % 3, can_open)`, link deactivation walks a `prev_link` chain skipping image brackets and halting at already-deactivated openers (CVE-2023-22486), and failed HTML comment / PI / declaration / CDATA body scans advance monotonic skip watermarks (`skip_html_comment`, `skip_pi_until`, `skip_decl_until`, `skip_cdata_until`; CVE-2023-22484).
- **References, escaping, and smart punctuation.** Reference links and images (full, collapsed, and shortcut) look up definitions exclusively through `doc_ref_lookup` (charging the `RefMap` budget transparently). Inline destinations and titles are cleaned through `cm_escape`'s `clean_url` and `clean_title`; entities and numeric character references delegate to `unescape_entities_into`. Under `opts.smart`, curly single/double quotes (including `]`/`)` apostrophe guards, unmatched quote defaults, and quote-emphasis interleaving), en/em-dash hyphen decomposition, and ellipses match `cmark` 0.31.2.

## Writer checks

Run from the repository root:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 commonmark/src/inlines/checks/check.py
```

Compiler pin `3a45b7c4`, Ubuntu LLVM / LLD `20.1.2`:

- `pin/npkc` SHA-256: `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`
- `pin/npkrt.o` SHA-256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`

| Suite | `-O0` | `-O2` |
| --- | --- | --- |
| Spec-worked fixture batch (`checks/cases.py`, 58 multi-block cases) | 58/58 PASS, exit 0, empty stderr | 58/58 PASS, exit 0, empty stderr |
| Programmatic self-checks (rootless/empty docs, raw `0x00`/`0xFF`, linear-time adversarial stress) | PASS | PASS |
| `-O0` vs `-O2` stdout comparison | Byte-identical (`a72467ee009dc507b3faa13437ab7cd0097de9c240915fa1da562fa9c339675a`) | Same |

Full commands, tool versions, hashes, and per-case results are recorded in [check.log](checks/check.log).

- **Coverage & mutant verification.** `checks/cases.py` builds documents directly through `cm_node` and `cm_refs` (without `cm_blocks`) and verifies backslash escapes, HTML5/numeric entities (including two-codepoint entities), code spans, `*` and `_` emphasis/strong Rules 1–17 (including original-run-length modulo-3 cases), inline and full/collapsed/shortcut reference links and images, link-in-link prohibition vs link-in-image allowance, reference budget exhaustion, URI/email autolinks, inline raw HTML tags/short comments/comments/PI/declarations/CDATA and all unterminated/cut-short forms (`<?>`, `<?x`, `<?x?`, `<???>`, `<!x`, `<![CDATA[x`, `<![CDATA[x]`, `<![CDATA[x]]`, `<![CDATA[]]]>`, `<!-- unclosed`), hard/soft breaks, block containers, unconsolidated text-node granularity, and `opts.smart` on/off. Six targeted mutants (omitted PI bound check, `closer` or `opener` `rem_len` in place of `orig_len` in modulo-3 check, omitted `]`/`)` smart-quote guard, omitted nested-link deactivation, and omitted `<!-->` short-comment check) were tested in scratch and all six failed as expected.
- **Auxiliary end-to-end CommonMark 0.31.2 spec check.** In a scratch directory outside the repo, `cm_blocks` + `cm_inlines` + `consolidate_text_nodes` + a minimal HTML renderer were run over all **652 examples** in `commonmark/spec/spec.txt` at both `-O0` and `-O2`: **652/652 matched** at both optimization levels (`src/references/` remained unread throughout).

## Compiler notes

Checked `/home/outside/jobs/lab/context/known-issues.md` before implementation. No possible compiler faults observed: no crashes, no `-O0` vs `-O2` differences, and no run-to-run variation. (This checkout has no `.git` directory, so deliverables are left in `commonmark/src/inlines/` for sync.)

---

Previous session (2026-11-27):

Queue line done: 2. `next` — **part review: scan**.

Queue line blocked: 1. `blocked: brief` — **inlines part** (src/inlines/). Brief: `briefs/inlines.md` (manager to post).

# Part 4 (`scan` / `cm_scan`) review — Carbon (Google), 2026-11-27

These review notes live in Carbon's assigned `src/inlines/` handback folder while `src/inlines/` awaits `briefs/inlines.md`.

**Verdict: passes review (no changes requested for `src/scan/`).**

`cm_scan.npk` satisfies `INTERFACES.md` Part 4 and matches `cmark` 0.31.2's `src/scanners.re` patterns across all 22 public scanners:

- **Contract & module discipline.** Module `cm_scan` has zero imports (matching the acyclic import graph), owns no state, stores no borrowed views, defines no `main`, `failsafe`, or error constants, and exports the exact 22 functions in `INTERFACES.md` Part 4 with signature `int64(string:base, int64:at) never fails`.
- **Bounds, sentinel & termination safety.** Out-of-range offsets (`at < 0` or `at >= base.len`, including `INT64_MIN` and `INT64_MAX`) return `0` without overflow or out-of-bounds indexing. `byte_at` supplies a virtual NUL at `base.len` instead of mutating the lent `base`, while embedded `0x00` bytes act as pattern terminators just as in `cmark`'s sentinel buffer. Every `while` loop carries a non-negative, strictly decreasing `decreases` measure (`word.len - i` or `base.len - i`), including multi-byte advances in `scan_html_comment`, `scan_html_pi`, `scan_html_cdata`, and attribute-whitespace rewinds in `scan_html_tag`.
- **Pattern fidelity & linear worst-case runtime.**
  - `scan_atx_heading_start`, `scan_setext_heading_line`, `scan_open_code_fence`, and `scan_close_code_fence` implement `scanners.re`'s whitespace/EOL rules (`[\r\n]` consumes a single CR on CRLF; fence scanners validate trailing line context while returning only the fence-run length `>= 3`).
  - `scan_html_block_start` checks all 62 CommonMark 0.31.2 condition-6 block tag names case-insensitively (including `search`), case-insensitive condition-1 raw tags (`script`, `pre`, `textarea`, `style`), case-sensitive `<![CDATA[`, `<!--`, `<?`, and `<!` + ASCII letter. `scan_html_block_start_7` delegates to `scan_html_tag` after `<` and handles `[\t\n\f ]*[\r\n]` LF backtracking in one pass.
  - `scan_html_block_end_1` .. `scan_html_block_end_5` match the longest `[^\n\x00]*` prefix through the last terminator before `\n` or `\x00`.
  - `scan_spacechars`, `scan_scheme`, `scan_autolink_uri`, `scan_autolink_email`, and `scan_html_tag` match their `scanners.re` character classes, length caps (2–32 scheme bytes; 1–63 domain-label bytes with alphanumeric endpoints), and quote/attribute rules in `O(n)` time.
  - `scan_link_title` models `scanners.re`'s `(escaped_char | [^"\x00])*` / `[^'\x00]*` / `[^()\x00]*` maximal-munch ambiguity in a single linear pass by bookmarking candidate closing delimiters when preceded by `\`.
  - `scan_dangerous_url` implements `cmark`'s case-insensitive prefix whitelist (`data:image/(png|gif|jpeg|webp)` -> `0`) ahead of `javascript:` (`11`), `vbscript:` (`9`), `file:` (`5`), and `data:` (`5`).

## Integration seams & `scanners.re` notes for callers (`blocks`, `inlines`, `references`, `html`)

None of the items below are defects in `cm_scan`; they are exact consequences of Part 4 and `cmark` 0.31.2's `src/scanners.re` that callers and seam tests should account for:

1. **Match lengths vs `cmark` classification codes (`blocks`, `tests/seams/scan/`).** Per Part 4, `scan_setext_heading_line`, `scan_html_block_start`, and `scan_html_block_start_7` return matched byte counts rather than `cmark`'s level (`1`/`2`) or HTML block type (`1`–`7`). `cm_blocks` must derive setext level from `base[at]` (`'='` vs `'-'`) and HTML block type `1`–`6` from the matched prefix, and must run `scan_html_block_start` before `scan_html_block_start_7` (note also that `scanners.re`'s `opentag` in condition 7 does not exclude `pre`/`script`/`style`/`textarea`, so self-closing `<script/>\n` misses condition 1 and matches `scan_html_block_start_7` with length `10`, as in `cmark`).
2. **No slice-stop parameter (`references`, `blocks`, `inlines`).** Every scanner reads `base` from `at` up to `base.len` (or embedded NUL). Callers holding a strict sub-chunk (`off + len < base.len`) must bound the slice before calling scanners whose match could cross `off + len` (as `cm_refs` does for `scan_link_title`).
3. **Inline raw HTML entry offsets, body-only returns, and short comments (`inlines`).**
   - `scan_autolink_uri`, `scan_autolink_email`, and `scan_html_tag` start at `at + 1` (after `<`) and include closing `>`.
   - `scan_html_comment` starts at `at + 2` (at `--` after `<!`), includes closing `-->`, and implements `scanners.re`'s `--(?:[^\x00-]|-[^\x00-]|--[^\x00>])*-->`. Because re2c maximal-munch would otherwise swallow `<!--> foo -->` (`--> foo -->` returns `11`) and `<!---> foo -->` (`---> foo -->` returns `12`) while `-->`, `--->`, `----->`, and `--a--->` return `0`, `cm_inlines` must handle CommonMark 0.31.2's `<!-->` / `<!--->` cases and linear-time comment closing rules in the inline parser (as `cmark` 0.31.2's `inlines.c` does).
   - `scan_html_pi` (after `<?`), `scan_html_declaration` (after `<!`), and `scan_html_cdata` (at `CDATA[` after `<![`) return **body prefix lengths** without requiring or consuming `?>`, `>`, or `]]>` (and `scanners.re`'s `html_pi` / `html_cdata` patterns consume past the closing delimiter on `??>` -> `3` and `CDATA[]]]>` -> `10`). `cm_inlines` must verify the closing delimiter at `pos + n` and use the scanned span to avoid quadratic re-scanning on unclosed sequences.
4. **Tagged `scanners.re` vs spec prose details.** `scan_autolink_uri` follows `scanners.re`'s `[^\x00-\x20<>]*>` and accepts `0x7F` (`DEL`), whereas CommonMark 0.31.2 §6.5 excludes all ASCII control characters (`0x00–0x1F` and `0x7F`); `scan_html_tag` uses `spacechar` (`[ \t\v\f\r\n]`) for internal tag whitespace. Both match `cmark` 0.31.2.
5. **Minor writer-harness note (non-blocking).** `checks/patterns.py` lists `title` twice in its `BLOCK` regex alternation (mirroring `scanners.re`); regex set membership is unaffected and `cm_scan.npk`'s `block_tag` checks each of the 62 tags once.

## Verification

Compiler pin `3a45b7c4`, Ubuntu LLVM / LLD `20.1.2`:

- `pin/npkc` SHA-256: `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`
- `pin/npkrt.o` SHA-256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`

1. **Writer check suite (`commonmark/src/scan/checks/scan_check.npk`).** Re-generated `cases.bin` from `checks/check.py` (`199,271` cases across `8,576` corpus strings, SHA-256 `ac5c5dedf67a4d315a56ebe42a49d3455dc39c42563199a49dac9d1228185b93`, matching `checks/scan.log`) and built/ran in `/tmp` without touching `src/scan/`:
   - `pin/npkc commonmark/src/scan/checks/scan_check.npk -o scan.O{0,2}.ll`
   - `opt-20 -O{0,2} -S scan.O{0,2}.ll -o scan.O{0,2}.opt.ll`
   - `llc-20 -O{0,2} -filetype=obj -relocation-model=static scan.O{0,2}.opt.ll -o scan.O{0,2}.o`
   - `ld.lld-20 -static -o scan.O{0,2} scan.O{0,2}.o pin/npkrt.o`
   - `-O0`: exit `0`, empty stderr, stdout `scan writer checks: PASS; cases=199271`
   - `-O2`: exit `0`, empty stderr, stdout `scan writer checks: PASS; cases=199271`

2. **Independent reviewer probe (`scan_review_probe.npk`, built and run in `/tmp` at `-O0` and `-O2` with the same `npkc` / `opt-20` / `llc-20` / `ld.lld-20` pipeline).** Verified:
   - Lent `base` non-consumption across all 22 scanners plus extreme `int64` offsets (`INT64_MIN`, `-2`, `-1`, `base.len`, `base.len + 1`, `INT64_MAX`, and `""` at `0`).
   - Raw binary bytes `0x00`, `0x7F`, `0x80`, and `0xFF` constructed via `cm_buffer`'s `buffer_putc` (avoiding string-literal `\xNN` UTF-8 encoding).
   - Seam cases (`scan_setext_heading_line`, `<SeArCh>`, `<script/>` vs `<script/>\n`, `--> foo -->` / `---> foo -->` / `---->` / `----->` / `--a--->`, `scan_html_pi` on `php?>` / `??>` / `???>`, `scan_html_declaration`, `scan_html_cdata` on `CDATA[x]]>` / `CDATA[]]]>`, `scan_html_tag` boolean and `/` attributes, and `scan_link_title` backslash-paren ambiguity).
   - 50,000-byte adversarial unclosed inputs (`"\"..."x` on `scan_link_title`, 10,000-attribute unclosed `<div ...` on `scan_html_tag` and `scan_html_block_start_7`, and `--` repeats without `-->` on `scan_html_comment` and `scan_html_block_end_2`).
   - Both `-O0` and `-O2` exited `0` with empty stderr and identical output (`PASS 1` .. `PASS 4`, `ALL SCAN REVIEW PROBES PASSED`).

*(Note: `tests/seams/scan/` is queued separately under Sonnet in `QUEUE.md` and has not been delivered yet.)*

## Compiler notes

No possible compiler faults observed; `-O0` and `-O2` builds succeeded cleanly and produced identical results across all 199,271 writer cases and all reviewer probes.
