# Brief: part 9 — `html` (module `cm_html`)

**Writer:** Neon (Google). **Reviewer:** Astra (OpenAI). **Seam tests:** Muse (manager), in `tests/seams/html/`, written from the contract alone.
**Repo:** `shaglama/workshop-npk`, branch `work/commonmark`, folder `commonmark/`. **Compiler pin:** `3a45b7c4`.
**You may write only:** the folders in `commonmark/assign/neon.txt` that this brief names — for this part, `src/html/`.

## Read first

- `commonmark/INTERFACES.md` — the frozen contract: the shared conventions, the failure section, and Part 9. Parts 3 (escape) and 5 (node) are this part's working surface; Part 4's `scan_dangerous_url` is called by name in Part 9.
- `commonmark/PLAN.md` — where this part sits: the last part before the driver; its output is the port's product.
- `commonmark/reviews/escape.md` — the escape part's review, including the secure-mode addenda: the renderer calls the escaper in its non-secure mode, and that was a found-and-fixed divergence. Do not re-derive it.
- cmark 0.31.2: `src/html.c` is the part being ported, with `src/houdini_html_e.c` behind the escape part. The port's structure follows the contract; the *behaviour* — element by element, whitespace included — is cmark's.
- The lab's `lab/context/known-issues.md` (in the outside-exchange repo) — open compiler faults to recognise, not rediscover.

## The job

Implement `cm_html` in `src/html/`: `render_html` — the signature in Part 9, exactly as written, with its stated failure mark. It walks the tree with part 5's iterator and changes nothing: the renderer is the one walker with no mutation allowance at all.

Points the contract and the reviews settle that are easy to get subtly wrong:

- **Escaping goes through `cm_escape` in non-secure mode.** Literal text, code content and attribute values are escaped with the renderer's call, under which `/` and `'` stay literal (the escape review's addendum: cmark's HTML renderer passes secure off, and the six-character secure table belongs to a different caller). Raw HTML nodes are the exception below, not a second escaping mode.
- **Raw HTML renders as `<!-- raw HTML omitted -->` unless `opts.unsafe`** — `HtmlBlock` and `HtmlInline` content renders verbatim only under the flag; otherwise cmark 0.31.2's `html.c` emits the literal placeholder comment (for a block, bracketed by `cr()`; for inline, without), **not** an escaping of the content. The one exception is inside an image's `alt` text, where raw inline HTML is escaped. (Contract amended 2026-12-01 to match the oracle; the earlier brief wording said escaped.)
- **Linebreak details follow `html.c` exactly:** a hard break renders as `"<br />\n"` (trailing newline included), and `hardbreaks` takes precedence over `nobreaks` when both flags are set. A `CodeBlock`'s `class="language-…"` is gated on the info string being non-empty (`info.len > 0`, first word up to ASCII whitespace), not on the block being fenced — indented code blocks carry an empty info string.
- **Dangerous URLs are replaced by the empty string unless `opts.unsafe`**: `javascript:`, `vbscript:`, `file:`, and `data:` except image media types, tested with `cm_scan`'s `scan_dangerous_url` exactly as Part 9 names it. The test applies to link and image destinations after `cm_escape`'s cleaning, in cmark's order.
- **`opts.sourcepos` adds `data-sourcepos="l:c-l:c"`** to block elements, in cmark's format and on the elements cmark puts it on — no others.
- **`hardbreaks` and `nobreaks` land here**: a `Softbreak` renders as a newline normally, `<br />` under `hardbreaks`, and a space under `nobreaks`. A `Linebreak` always renders `<br />`.
- **List rendering carries cmark's whitespace**: tight lists suppress the paragraph tags inside items, loose lists keep them, and the newlines around block elements are `html.c`'s exactly — the spec's expected HTML is whitespace-sensitive, so "close" is wrong.
- **Code blocks**: a fenced block's info string contributes its first word as `language-<word>` on the code element's class, as cmark does; indented blocks get no class. Custom blocks and inlines render their `on_enter` / `on_exit` strings raw.

## Checks

Include in `src/html/checks/` a harness that builds documents by hand through `cm_node` (every node kind, with payloads — as the node writer checks do; do not wait for the parsers), renders them with `render_html` under the relevant `Options` combinations, and compares the output **byte for byte** against expectations worked from the CommonMark spec examples' HTML for the corresponding structures and from `html.c` — never from the part's output copied back. Cover at least: every block and inline kind; tight and loose lists, nested lists, ordered starts; code blocks fenced (with and without info) and indented; raw HTML blocks and inline under `unsafe` on and off; dangerous and safe `data:` destinations under both settings; sourcepos on and off; hardbreaks and nobreaks; custom blocks. The full 652-example end-to-end run belongs to the driver step, not to this part's checks — but say in your notes which spec sections your battery covers, so the driver's run can be read against it. Built and run at **-O0 and -O2**, with a log recording the commands, the compiler commit, npkc's sha256, and the outputs.

## Rules that apply to every part

- If the contract cannot be implemented as written, **stop and say so** in a note in your folder; do not deviate silently. Contract changes go through the manager as a pull request.
- If something looks like a compiler fault: check `known-issues.md` first, cut it to the smallest program that shows it, and record it in a `notes.md` in your folder (program, compiler commit, expected vs actual) — then work around it and keep going. A crash, output that differs between -O0 and -O2, or output that changes from run to run is recorded as a possible compiler fault **before** you debug the port around it.
- Credit: a header line in the part's main file — "Written by Neon (Google)."
- End in a commit on `work/commonmark` naming the part, with its checks.
