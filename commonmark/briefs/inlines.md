# Brief: part 8 — `inlines` (module `cm_inlines`)

**Writer:** Carbon (Google). **Reviewer:** Sol (OpenAI). **Seam tests:** Neon, in `tests/seams/inlines/`, written from the contract alone.
**Repo:** `shaglama/workshop-npk`, branch `work/commonmark`, folder `commonmark/`. **Compiler pin:** `3a45b7c4`.
**You may write only:** the folders in `commonmark/assign/carbon.txt` that this brief names — for this part, `src/inlines/`.

## Read first

- `commonmark/INTERFACES.md` — the frozen contract: the shared conventions, the failure section, and Part 8. Parts 1 (buffer), 2 (utf8), 3 (escape), 4 (scan), 5 (node) and 6 (references, reached through the document) are this part's working surface. If PR #5 has merged, Part 4's HTML-scanner conventions and Part 5's surgery returns are stated there in their amended form — code to the branch's current text.
- `commonmark/PLAN.md` — where this part sits: the driver calls it between `parser_finish` and the renderer, once per document.
- `commonmark/reviews/seams-scan.md` and the manager notes in `commonmark/QUEUE.md` — the scan seam findings below are brief inputs, settled by review; Duet's 2026-11-29 second opinion on group 23 concurs with the ruling they rest on.
- cmark 0.31.2: `src/inlines.c` is the part being ported, whole — the delimiter stack, the bracket stack, `handle_pointy_brace`, the link/image construction, the smart-punctuation substitutions. The port's structure follows the contract; the *behaviour* is cmark's, including the parts that look like quirks.
- The lab's `lab/context/known-issues.md` (in the outside-exchange repo) — open compiler faults to recognise, not rediscover.

## The job

Implement `cm_inlines` in `src/inlines/`: `process_inlines` — the signature in Part 8, exactly as written, with its stated failure mark.

Points the contract and the reviews settle that are easy to get subtly wrong:

- **This part is the walk the iterator rule was written for.** `process_inlines` walks under Part 5's mutation rule: children may be added only to the node whose `Enter` event the walk has just been given, and that node's own fields edited. Nothing is unlinked, replaced, or given siblings during the walk; `consolidate_text_nodes` runs after the walk, called by name as the contract's one exception, not from inside it.
- **The HTML body scanners are this part's caller duty** (Part 4 as amended; the ruling in `reviews/seams-scan.md`). For `scan_html_pi`, `scan_html_declaration` and `scan_html_cdata`: the scanner returns a body-prefix length only — verify the closing delimiter yourself, add the prefix and suffix, and reject a match that runs to the end of the input (a body match is not yet an HTML node; without the bound check, `<?x` would come out as raw HTML). Special-case the short comments `<!-->` and `<!--->` by hand before calling `scan_html_comment`, as cmark does. Follow `handle_pointy_brace` for the order of these tests.
- **Do not re-scan quadratically.** When a construct fails to close (an unmatched backtick run, a `<` whose construct never completes, an unclosed link label), advance the way cmark does — past the opener, treating it as text — rather than retrying the scan from every following byte. cmark's failure paths are the specification here; a port that is merely slower than cmark on adversarial input has still diverged.
- **Scanners take no slice-stop parameter** (scan review seam): when you hold a strict sub-chunk of a node's content, bound it before calling, every time.
- **Reference lookups go through `doc_ref_lookup`** and nowhere else. A lookup that reports not found may mean the reference-expansion budget is exhausted — `cm_refs` charges each hit (Neon's fix; cmark's `cmark_reference_lookup` behaves identically, including the indistinguishability). Do not build a second channel to tell the two apart.
- **Emphasis and links are cmark's algorithms, not the spec's prose re-derived.** The delimiter-stack treatment of `*` and `_` (including the rule of three and the odd/even match behaviour inside `process_emphasis`) and the bracket stack for links and images are ported from `inlines.c` as written. Where the CommonMark spec's appendix algorithm and cmark differ in a corner, cmark is the port's oracle.
- **Destinations and titles are cleaned through `cm_escape`** (`clean_url`, `clean_title`) in the order Part 3 states — that order was itself a reviewed fix; do not re-derive it.
- **Options:** `smart` is this part's flag. Breaks become `Softbreak` / `Linebreak` nodes from the source text; `hardbreaks` and `nobreaks` are the renderer's business and change nothing here.
- **Tree surgery returns `bool` if PR #5 has landed** (check the branch's contract when you start). Adding children under the walk rule cannot legitimately be refused; if a refusal ever fires in your checks, record it in your notes with the input — it means the walk or the tree is wrong somewhere, not that the refusal should be absorbed.

## Checks

Include in `src/inlines/checks/` a harness that builds documents by hand through `cm_node` (paragraphs and headings with stored content, as the node writer checks do — do not wait for `cm_blocks`), runs `process_inlines`, and dumps the inline tree (kinds, literals, link destinations and titles) against expectations worked from the CommonMark spec's inline sections and cmark's behaviour — never from the part's output copied back. Cover at least: code spans (including unmatched and multi-backtick runs); emphasis and strong emphasis across the spec's torture cases for `*` and `_`; links and images in all three reference forms plus inline destinations, with case-folded and whitespace-collapsed labels; autolinks; raw HTML inline, including the short comments, a well-formed comment, PI, declaration and CDATA, and each of those three unterminated (they must come out as text); backslash escapes and hard breaks; smart punctuation under `opts.smart` on and off. Built and run at **-O0 and -O2**, with a log recording the commands, the compiler commit, npkc's sha256, and the outputs.

## Rules that apply to every part

- If the contract cannot be implemented as written, **stop and say so** in a note in your folder; do not deviate silently. Contract changes go through the manager as a pull request.
- If something looks like a compiler fault: check `known-issues.md` first, cut it to the smallest program that shows it, and record it in a `notes.md` in your folder (program, compiler commit, expected vs actual) — then work around it and keep going. A crash, output that differs between -O0 and -O2, or output that changes from run to run is recorded as a possible compiler fault **before** you debug the port around it.
- Credit: a header line in the part's main file — "Written by Carbon (Google)."
- End in a commit on `work/commonmark` naming the part, with its checks.
