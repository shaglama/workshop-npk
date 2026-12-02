Queue line blocked: 2. `next` — **html part** (src/html/). Brief: `briefs/html.md` (posted 2026-11-29). Starts when the budget-charging fix lands.

# Notes — Part 9: `html` (module `cm_html`)

Writer: Neon (Google)
Date: 2026-12-01
Compiler pin: `3a45b7c4` (`pin/npkc` sha256 `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`, `pin/npkrt.o` sha256 `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`), Ubuntu LLVM / LLD `20.1.2`.

## Blocker: `Options` has no owning module in `INTERFACES.md` or any landed part

`commonmark/INTERFACES.md` ("Shared conventions", lines 41–52) specifies **one** shared plain-data struct passed by value:

```
Options = {
    sourcepos: bool,
    hardbreaks: bool,
    nobreaks: bool,
    unsafe: bool,
    validate_utf8: bool,
    smart: bool
}
```

and uses that same `Options` type across four modules:

- Part 7 (`cm_blocks`): `parser_new(opts: Options) -> Result<Parser>`
- Part 8 (`cm_inlines`): `process_inlines(doc: Document*, opts: Options) -> Result<NIL>`
- Part 9 (`cm_html`): `render_html(doc: Document, root: NodeRef, opts: Options) -> Result<string>`
- Part 10 (`cm_main`): constructs one `opts` and passes it to `parser_new(opts)`, `process_inlines(@document, opts)`, and `render_html(document, doc_root(document), opts)`.

However:

1. **No module is designated to own `Options`.** Unlike `Chunk` (the other struct in "Shared conventions", which `PLAN.md` and `INTERFACES.md` explicitly place in `cm_buffer`), neither `INTERFACES.md` nor `PLAN.md` assigns `Options` to any module.
2. **None of the six landed modules exports `Options`.** Searching `commonmark/src/` (`cm_buffer.npk`, `cm_scan.npk`, `cm_utf8.npk`, `cm_escape.npk`, `cm_refs.npk`, `cm_node.npk`) finds zero `Options` declarations.
3. **Defining `Options` locally in `cm_html` cannot satisfy the contract.** In Nitpick, structs are **nominally typed per module**. Because `cm_blocks`, `cm_inlines`, and `cm_html` are siblings in the frozen acyclic import graph (none may import another), if each defines its own `pub struct:Options`:
   - Passing one `Options` value across two modules fails type checking with `NITPICK-TYPE-007`.
   - Wildcard-importing two modules that both export `Options` fails with `NITPICK-RESOLVE-008`.
   - The manager's independent seam suite (`tests/seams/html/`, written from `INTERFACES.md` alone) has no contract-defined module from which to import `Options`.
4. **Probes run at pin `3a45b7c4` (LLVM/LLD 20.1.2):**
   - **Probe 1a (cross-module nominal mismatch):** two modules `a.npk` and `b.npk` each defining identical `pub struct:Options` (all six contract fields), imported into `m1.npk` (`use "./a.npk".{Options, fa}; use "./b.npk".{fb};`), passing one `Options` value to `fa(o)` and `fb(o)`:
     - `pin/npkc m1.npk -o m1.ll` -> exit `1`:
       `NITPICK-TYPE-007 m1.npk:10:22: expected \`Options\`, found \`Options\``
   - **Probe 1b (wildcard collision):** `m2.npk` with `use "./a.npk".*; use "./b.npk".*;`:
     - `pin/npkc m2.npk -o m2.ll` -> exit `1`:
       `warning NITPICK-RESOLVE-008 m2.npk:3:1: \`Options\` is exported by an earlier import and also by \`./b.npk\`; the earlier import is bound — import one of them by name to say which`
   - **Probe 2 (single shared `Options` + field-name check):** one module `a.npk` exporting `pub struct:Options` with all six contract field names (`sourcepos`, `hardbreaks`, `nobreaks`, `unsafe`, `validate_utf8`, `smart`), imported by both `shared_b.npk` and `m3.npk`, built and run at `-O0` and `-O2`:
     - `npkc` exit `0` (empty stderr); `-O0` exit `0` (empty stderr); `-O2` exit `0` (empty stderr).
     - Confirms `Options` and all six field names (including `unsafe`, which is not a reserved keyword) are valid Nitpick identifiers and require no renaming.

### What is needed to unblock

A manager contract PR naming the single owning module for `Options` and landing the declaration there. In the existing acyclic import graph, two natural homes require **zero** new edges:

- **`cm_node` (`src/node/cm_node.npk`)** — already imported by `cm_blocks`, `cm_inlines`, `cm_html`, and `cm_main`, and already owns the document/AST types.
- **`cm_buffer` (`src/buffer/cm_buffer.npk`)** — already owns `Chunk` from the same "Shared conventions" section and is imported by `cm_blocks`, `cm_inlines`, `cm_html`, and `cm_main`.
- (Alternatively, a new leaf `cm_options` module if the manager prefers adding an import-graph edge.)

None of `src/node/`, `src/buffer/`, or a new module path is in `commonmark/assign/neon.txt`. Placing `Options` in `src/utf8/` or `src/escape/` would be silent contract drift into an unrelated utility module. Per `INTERFACES.md` ("If a writer finds this contract cannot be implemented as written, they stop and raise it with the manager rather than deviating silently") and `briefs/html.md`, work stops here until `Options` has an approved home. Note that this same blocker affects `cm_blocks` (`parser_new`) and `cm_inlines` (`process_inlines`).

## Secondary contract question to settle in the same PR (raw HTML when `!opts.unsafe`)

Before writing `cm_html` and `tests/seams/html/`, please also rule on a discrepancy between `INTERFACES.md` / `briefs/html.md` and cmark 0.31.2 `src/html.c`:

- **`INTERFACES.md` Part 9 (line 377):** *"raw HTML is escaped unless `opts.unsafe`"*
- **`briefs/html.md` (line 22):** *"Raw HTML is escaped unless `opts.unsafe` — `HtmlBlock` and `HtmlInline` content renders verbatim only under the flag; otherwise it goes through the same escaping as text."*
- **cmark 0.31.2 `src/html.c`:** When `!(options & CMARK_OPT_UNSAFE)`, cmark does **not** HTML-escape raw HTML; it emits the literal placeholder comment `<!-- raw HTML omitted -->` for both `CMARK_NODE_HTML_BLOCK` (bracketed by `cr(html)` before and after) and `CMARK_NODE_HTML_INLINE` (no `cr`). Only inside an image's `alt="..."` (`state->plain != NULL`) does `html.c` HTML-escape `CMARK_NODE_HTML_INLINE`.

Please confirm whether `cm_html` should match **cmark 0.31.2** (`<!-- raw HTML omitted -->`, amending Part 9 and `briefs/html.md` as was done for `clean_url`/`clean_title`) or deliberately diverge from cmark by HTML-escaping raw HTML nodes when `opts.unsafe == false`.

### Minor `html.c` details checked alongside (non-blocking)

- **`Linebreak` and `hardbreaks` `Softbreak`:** `briefs/html.md` line 25 abbreviates `<br />`; cmark `html.c` and the CommonMark spec examples (e.g. examples 633–650) emit `"<br />\n"` (with trailing newline), and `hardbreaks` takes precedence over `nobreaks` if both flags are true.
- **`CodeBlock` info class:** cmark `html.c` checks `info.len > 0` (emitting `class="language-<first-word>"` up to the first ASCII whitespace `cmark_isspace`) rather than gating on `info.fenced`, because indented code blocks carry an empty `info`. Confirming whether `cm_html` should follow `html.c` (`info.len > 0`) or gate on `fenced && info.len > 0` avoids any mismatch on hand-built seam fixtures.
- **`Link`/`Image` URLs:** `node_link_url` already holds the `clean_url`-cleaned destination stored by `cm_refs` / `cm_inlines`. `cm_html` checks `scan_dangerous_url(url, 0)` on that stored URL and writes it via `escape_href_into` without calling `clean_url` a second time, matching `html.c`.

## Other dependencies audited (all ready)

All other `cm_html` dependencies in `cm_buffer`, `cm_scan` (`scan_dangerous_url`), `cm_escape` (`escape_html_into` non-secure mode, `escape_href_into`), and `cm_node` (all 21 `NodeKind` values, `ListType`, `NodeInfo`, all string getters, `iter_new`/`iter_next` accepting lent `Document`) were checked against `INTERFACES.md` and `html.c` and have no missing exports or signature conflicts.

## Queue status

Neon has no further `next` or `ready` queue line after line 2 in `commonmark/QUEUE.md`.

## Compiler notes

None. Nominal per-module struct typing (`NITPICK-TYPE-007`) and wildcard ambiguity (`NITPICK-RESOLVE-008`) are documented Nitpick semantics, not compiler faults. Probe 2 compiled and ran cleanly with identical exit 0 at `-O0` and `-O2` on compiler pin `3a45b7c4`.
