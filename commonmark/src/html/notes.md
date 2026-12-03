Queue line done: 4. `ready` — **fix round: `<ol>` attributes come out in the other order under `--sourcepos`** (src/html/).

# Notes — Part 9: `html` (module `cm_html`)

Writer: Neon (Google)
Date: 2026-12-03 (fix rounds — `<ol>` `--sourcepos` attribute order, `language-` prefix); initial delivery 2026-12-02
Compiler pin: `3a45b7c4` (`pin/npkc` sha256 `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`, `pin/npkrt.o` sha256 `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`), Ubuntu LLVM / LLD `20.1.2`.

## Fix Round (2026-12-03): `<ol>` attribute order under `--sourcepos`

- **Change in `cm_html.npk`:** In `render_node` (`NodeKind.List`, ordered list with `start != 1`), emit `start="..."` before `emit_sourcepos(...)` — matching cmark 0.31.2 `src/html.c` (`<ol start="N" data-sourcepos="...">\n` instead of `<ol data-sourcepos="..." start="N">\n`). Checked all other `emit_sourcepos` call sites in `cm_html.npk`; no other element emits a second attribute on the same tag as `data-sourcepos`.
- **Checks updated/added in `checks/check_html.npk` (`group_sourcepos`):** Updated the existing `start=5` expectation to `<ol start="5" data-sourcepos="11:1-12:6">`, added the exact acceptance-review finding 5 case (`2) x` -> `<ol start="2" data-sourcepos="1:1-1:4">\n<li data-sourcepos="1:1-1:4">x</li>\n</ol>\n`), and added `start=1` (no `start` attribute) and `start=0` (`start="0"` before `data-sourcepos`) cases under `sourcepos=true`.
- **Verification:**
  - `python3 commonmark/src/html/checks/check.py`: **PASS** at `-O0` and `-O2` (all 10 groups, zero compiler warnings/diagnostics, byte-identical output; updated log in `commonmark/src/html/checks/check.log`).
  - End-to-end spot-check via `cm_main.npk` built in `/tmp` at `-O0` and `-O2`: `2) x\n` with `--sourcepos` produces `<ol start="2" data-sourcepos="1:1-1:4">\n<li data-sourcepos="1:1-1:4">x</li>\n</ol>\n`, `1) x\n` and `0. x\n` under `--sourcepos` and `2) x\n` without `--sourcepos` match cmark, and `spec/spec.txt` (`--unsafe`) remains 652/652 at both levels.

## Fix Round (2026-12-03): Avoid doubling `language-` prefix on `CodeBlock`

- **Change in `cm_html.npk`:** Added `has_language_prefix(string:s) -> bool never fails` matching cmark 0.31.2 `src/html.c`'s `strncmp((char *)node->as.code.info, "language-", 9) != 0` check. In `NodeKind.CodeBlock`, `"language-"` is now prepended inside `class="..."` only when `code_info` does not already begin with the exact 9-byte ASCII prefix `"language-"`.
- **Checks added in `checks/check_html.npk` (`group_code_blocks`):** Added cases for `language-r` (cmark `test/regression.txt` example 20 -> `class="language-r"`), `language-r extra`, bare `language-`, short `language` (`class="language-language"`), case-sensitive `Language-r` (`class="language-Language-r"`), escaped `language-a&b"c\tignored`, and leading-space ` language-r` (`class="language-"`).
- **Verification:**
  - `python3 commonmark/src/html/checks/check.py`: **PASS** at `-O0` and `-O2` (all 10 groups, zero compiler warnings/diagnostics, byte-identical output; updated log in `commonmark/src/html/checks/check.log`).
  - End-to-end spot-check via `cm_main.npk` built in `/tmp` at `-O0` and `-O2`: ```` ```language-r ```` produces `<pre><code class="language-r">x &lt;- 1\n</code></pre>\n`, and `spec/spec.txt` (`--unsafe`) remains 652/652 at both levels.

## Summary

Implemented `cm_html` in `commonmark/src/html/cm_html.npk` against `commonmark/INTERFACES.md` Part 9 (as amended 2026-12-01), `commonmark/briefs/html.md`, and cmark 0.31.2 `src/html.c`.

### Contract & Architecture

- **Exported signature:** `pub func:render_html = string(Document:doc, int64:root, Options:opts)` (returns `Result<string>`). Takes `doc` lent, walks the tree exclusively with `cm_node`'s `iter_new` / `iter_next`, and mutates nothing.
- **Imports (acyclic, subset of frozen graph):** `cm_buffer` (including the single shared `Options` declaration), `cm_scan` (`scan_dangerous_url`), `cm_node`, and `cm_escape` (`escape_html_into`, `escape_href_into`).
- **Error relay rule:** Every fallible call inside `cm_html.npk` (`buffer_create`, `buffer_puts`, `buffer_putc`, `escape_html_into`, `escape_href_into`, `node_literal`, `node_code_info`, `node_link_url`, `node_link_title`, `node_custom_on_enter`, `node_custom_on_exit`, and internal helpers) uses `relay` so any error propagates unchanged to `render_html`'s caller. No `main`, no `failsafe`, and no error constants.

### cmark 0.31.2 `src/html.c` Behaviour Implemented

- **Conditional newline (`cr`):** Because `cm_buffer.Buffer`'s backing storage is hidden, `RenderCtx.last_was_nl` tracks whether the most recently appended byte was `'\n'`, checked together with `buffer_len > 0`. Every output wrapper (`emit_str`, `emit_byte`, `emit_html_escaped`, `emit_href_escaped`, `emit_int`) maintains `last_was_nl` identically to `html->size && html->ptr[html->size - 1] != '\n'`.
- **Non-secure HTML escaping:** All text, inline code, code blocks, code info first-word classes, link/image titles, and image alt text call `escape_html_into(..., false)`, escaping only `"`, `&`, `<`, `>` and leaving `'` and `/` literal (matching `houdini_escape_html0(..., 0)` and `reviews/escape.md`).
- **Raw HTML (`HtmlBlock` / `HtmlInline`):** Under `opts.unsafe`, emitted raw (`HtmlBlock` bracketed by `cr()`, `HtmlInline` without). Under `!opts.unsafe`, emits the literal placeholder `<!-- raw HTML omitted -->` (`HtmlBlock` bracketed by `cr()`, `HtmlInline` without). Inside an `Image`'s alt text (`ctx.plain != NO_NODE`), `HtmlInline` is HTML-escaped regardless of `opts.unsafe`.
- **Image alt-text plain mode (`ctx.plain`):** Stores the outer `Image` `NodeRef` so nested `Image` nodes do not exit plain mode early. Inside plain mode, `Text`, `Code`, and `HtmlInline` are HTML-escaped, `Softbreak` and `Linebreak` emit a single space `' '` (even under `opts.hardbreaks`), and container tags (`Emph`, `Strong`, `Link`, nested `Image`, `CustomInline`) are suppressed while their children are visited.
- **Dangerous URLs (`Link` / `Image`):** Checked at offset 0 with `cm_scan.scan_dangerous_url` on the stored cleaned destination (`node_link_url`). Unless `opts.unsafe`, dangerous schemes (`javascript:`, `vbscript:`, `file:`, and `data:` other than `data:image/png|gif|jpeg|webp`, case-insensitive) emit an empty `href=""` / `src=""` while still rendering any `title` attribute. Safe destinations are escaped via `cm_escape.escape_href_into`.
- **Breaks:** `Linebreak` always renders `"<br />\n"`. `Softbreak` renders `"<br />\n"` when `opts.hardbreaks`, else `" "` when `opts.nobreaks`, else `"\n"` (`hardbreaks` takes precedence over `nobreaks`).
- **Code blocks:** Gated on `code_info.len > 0` (matching `html.c`, not `fenced`), extracting the prefix up to the first ASCII whitespace (`cmark_isspace`: `' '`, `'\t'`, `'\n'`, `'\v'`, `'\f'`, `'\r'`, not Unicode space), prepending `"language-"` only when `code_info` does not already begin with `"language-"` (`strncmp(..., "language-", 9) != 0`), and HTML-escaping the first word into `class="..."`. `data-sourcepos` is placed on `<pre>`, not `<code>`.
- **Lists & paragraphs:** Tightness checks whether the paragraph's grandparent is a `List` with `tight == true` (so a paragraph inside a `BlockQuote` inside a tight list item still renders `<p>`). Ordered lists omit `start` only when `start == 1`; when `opts.sourcepos` is set, `start="..."` precedes `data-sourcepos`.
- **Sourcepos:** Emitted as ` data-sourcepos="sl:sc-el:ec"` on the seven block HTML elements `html.c` annotates (`BlockQuote`, `List`, `Item`, `Heading`, `CodeBlock`'s `<pre>`, `ThematicBreak`, and non-tight `Paragraph`) and never on `DocumentNode`, tight `Paragraph`, `HtmlBlock`, `CustomBlock`, or any inline.
- **Custom nodes:** `CustomBlock` emits `on_enter` / `on_exit` raw bracketed by `cr()`; `CustomInline` emits `on_enter` / `on_exit` raw without `cr()`.

## Writer Checks & Spec Section Coverage

`commonmark/src/html/checks/check_html.npk` (runner `commonmark/src/html/checks/check.py`, log `commonmark/src/html/checks/check.log`) builds documents directly via `cm_node` and checks `render_html` byte-for-byte across 10 groups at both `-O0` and `-O2`:

1. Empty / rootless / out-of-range roots, subtree roots (`Paragraph`, `Text`), repeated rendering with different `Options` (non-mutation).
2. Leaf blocks & escaping — covers **§4.1 Thematic breaks** (spec ex 77), **§4.2 ATX headings / §4.3 Setext headings** (`<h1>`–`<h6>`, spec ex 62), **§5.1 Block quotes** (nested & empty), **§2.2 / §6.9 Textual content** (non-secure escaping of `& < > "` with literal `'` and `/`, plus UTF-8 multibyte preservation).
3. Lists — covers **§5.2 List items** and **§5.3 Lists** (tight and loose bullet lists, empty items per spec ex 280 & 314, ordered starts 1 / 0 / 3 per spec ex 266 & 301, nested mixed lists per spec ex 298, tight paragraph followed by nested list, and blockquote inside tight list item).
4. Code blocks — covers **§4.4 Indented code blocks** (spec ex 112) and **§4.5 Fenced code blocks** (no info per spec ex 119, multi-word info per spec ex 143, empty body per spec ex 144, non-secure escaping in info, tab delimiter, U+00A0 NBSP non-splitting, info-gated `fenced=false`, leading-space info, and existing `"language-"` prefix per cmark `test/regression.txt` ex 20 plus boundary/case-sensitivity cases).
5. Inlines, links & images — covers **§6.1 Code spans**, **§6.2 Emphasis and strong emphasis**, **§6.3 Links** (href percent-escaping including UTF-8, `&amp;`, `&#x27;`, preserved `%20`, empty URL, HTML-escaped title), and **§6.4 Images** (empty alt per spec ex 580, title & emphasis alt per spec ex 572, nested image + link + code + inline HTML + softbreak + linebreak + custom inline in plain alt mode under default and `hardbreaks+unsafe`, plus direct `Image` subtree root).
6. Raw HTML — covers **§4.6 HTML blocks** and **§6.6 Raw HTML** under `unsafe=false` (`<!-- raw HTML omitted -->`) and `unsafe=true` (verbatim, with `cr()` handling trailing-newline and no-trailing-newline HTML blocks and tight list items).
7. Dangerous & safe URLs — covers cmark's `UNSAFE` filtering on both `Link` and `Image` (`javascript:`, mixed-case `JaVaScRiPt:`, `vbscript:`, `file:`, `data:text/html`, `data:image/svg+xml` blocked under `unsafe=false` while preserving `title`; `data:image/png|gif|jpeg|webp` case-insensitively allowed; all emitted under `unsafe=true`).
8. Breaks — covers **§6.7 Hard line breaks** and **§6.8 Soft line breaks** across all four `(hardbreaks, nobreaks)` combinations, including `hardbreaks` precedence over `nobreaks`.
9. Sourcepos — covers `opts.sourcepos` on and off across all block elements (`h1`, `blockquote`, loose `p`, `hr`, `pre`, `ol` with `start`, `ul`, `li`) and verifying omission on `DocumentNode`, tight `p`, `HtmlBlock`, and inlines, including multi-digit line/column numbers.
10. Custom nodes — covers `CustomBlock` (with and without trailing `\n` on `on_enter`/`on_exit`, empty strings, unaffected by `unsafe=false`) and `CustomInline`.

(Not applicable to `cm_html` directly because handled by upstream parsers: §2.1–2.4 tabs/backslash/entity unescaping, §4.7 link reference definitions, §6.5 autolink parsing, `validate_utf8`, `smart`.)

### Cross-module `Options` integration check

Also verified via a standalone temporary probe importing `cm_buffer`, `cm_node`, `cm_blocks`, and `cm_html` together: a single `Options` value constructed from `cm_buffer.Options` passes cleanly into both `cm_blocks.parser_new` and `cm_html.render_html` and produces identical HTML output at `-O0` and `-O2` with zero compiler diagnostics, confirming the 2026-12-01 `Options` ownership ruling end to end.

### Results

- `python3 commonmark/src/html/checks/check.py`: **PASS** at `-O0` and `-O2` (all 10 groups, zero compiler warnings/diagnostics, byte-identical output; full log in `commonmark/src/html/checks/check.log`).

## Previous Session History (Resolved)

The 2026-12-01 session stopped and raised the missing owning module for `Options` and the raw-HTML `!opts.unsafe` contract discrepancy. Both were resolved by the manager's 2026-12-01 contract amendment (`0137b789`) and Sol's 2026-12-02 `cm_buffer.Options` declaration, unblocking this implementation.

## Compiler notes

None. `cm_html` and its writer check harness compiled cleanly with zero warnings and produced identical passing results at `-O0` and `-O2` on compiler pin `3a45b7c4`.
