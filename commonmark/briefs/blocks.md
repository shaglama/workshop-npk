# Brief: part 7 — `blocks` (module `cm_blocks`)

**Writer:** Astra (OpenAI). **Reviewer:** Neon (Google). **Seam tests:** Neon, in `tests/seams/blocks/`, written from the contract alone.
**Repo:** `shaglama/workshop-npk`, branch `work/commonmark`, folder `commonmark/`. **Compiler pin:** `3a45b7c4`.
**You may write only:** the folders in `commonmark/assign/astra.txt` that this brief names — for this part, `src/blocks/`.

## Read first

- `commonmark/INTERFACES.md` — the frozen contract: the shared conventions, the failure section, and Part 7. You code to it exactly. Parts 1 (buffer), 4 (scan), 5 (node) and 6 (references) are this part's working surface — read them as carefully as Part 7.
- `commonmark/PLAN.md` — where this part sits: it owns the half-built document and the reference map until `parser_finish`.
- `commonmark/reviews/scan.md` and the manager notes in `commonmark/QUEUE.md` — the scan seam findings below are brief inputs, settled by review.
- cmark 0.31.2: `src/blocks.c` is the part being ported (with `src/parser.h` for the parser state and `src/node.h` for what it builds). The port's structure follows the contract, not cmark's file layout; the *behaviour* — block starts, continuations, finalisation, the reference-definition pass — is cmark's.
- The lab's `lab/context/known-issues.md` (in the outside-exchange repo) — open compiler faults to recognise, not rediscover.

## The job

Implement `cm_blocks` in `src/blocks/`: `parser_new`, `parser_feed`, `parser_finish` — every signature in Part 7, exactly as written, with its stated failure mark.

Points the contract and the reviews settle that are easy to get subtly wrong:

- **Feeding is arbitrary.** `parser_feed` takes any byte count at any split, including splits inside a line and inside a `\r\n`. Line endings (`\n`, `\r\n`, lone `\r`) are the parser's business. Feeding the same document whole and in pieces must build the same tree; your checks must prove that, not assume it.
- **Reference definitions** are parsed while feeding, by calling `cm_refs`' `parse_ref_definition` on the block content the parser assembles (Part 7's comment says how the call is homed). First-definition-wins and the label rules are `cm_refs`' business, already reviewed; do not re-implement them here.
- **The reference-expansion budget lives here — this brief answers the queue's open question.** cmark's mechanism, verified at 0.31.2: the budget is state on the reference map (`max_ref_size`, with `ref_size` charged against it). `finalize_document` sets it — after the tree is finalised, before inline processing — to the total input size, with a floor of 100,000 bytes. Each successful lookup then charges the reference's stored size against it; a lookup that would exceed the budget reports *not found* (`references.c`: the check is in `cmark_reference_lookup`). In the port: the `RefMap` carries the same state. `parser_finish` sets the budget from the total bytes fed to this parser (floor 100,000) **before** `doc_set_refs` installs the map, so the budget travels into the document with the map and `doc_ref_lookup` charges against it during part 8. Setting it needs one new `cm_refs` function that the frozen contract does not yet have — `refmap_set_budget(m: RefMap*, max_total: int64) never fails`. **Do not edit INTERFACES.md.** Code against that addition, and flag it at the top of your notes as pending the manager's contract PR; the manager has the wording and will land it. The charging inside `refmap_lookup` is a small `cm_refs` fix the manager queues for Neon separately — blocks' responsibility is the setting, at the right moment, from the right number.
- **Scanners return match lengths, not classifications** (scan review seam): derive the setext heading level and the HTML block type from the matched text. Run `scan_html_block_start` before `scan_html_block_start_7`: condition 7's open-tag pattern does not exclude raw-text tags, so a `<script/>` lands in 7 if you test 7 first. Scanners take no slice-stop parameter: if you are holding a strict sub-chunk of a line, bound it before calling.
- **Tree surgery returns `bool` if PR #5 has landed** by the time you write this part (check the contract on the branch when you start). A refused insert while building the tree means a bug in the block logic, never a situation to absorb: if one ever fires in your checks, record it in your notes with the input that caused it.
- **Maintain sourcepos on every node as cmark does** (`node_set_sourcepos`); the `Options.sourcepos` flag governs the renderer, not the parser. Block working flags (`open`, `last_line_blank`, `last_line_checked`) live on the nodes through `node_set_flags`, as Part 5 provides.
- **A fenced code block's info string** is unescaped through `cm_escape` (entity and backslash unescaping, cmark's finalize step) when the block closes, before it is stored with `node_set_code_info` — Part 7 states this; it is easy to lose because the unescape happens at close, not at open.

## Checks

Include in `src/blocks/checks/` a harness that feeds documents and dumps the resulting tree through the iterator and `node_info` into a canonical text form (kind, sourcepos, and the payload that identifies the block: heading level, list data, fence data, literal for leaf content), and compares the dump against expectations worked from the CommonMark spec's block examples and cmark's documented behaviour — never from the part's output copied back. Cover at least: every leaf and container kind; lists (tight and loose, start numbers, the interruption rules); HTML blocks of all seven conditions; setext versus thematic-break ambiguity; lazy continuation lines; fenced and indented code; reference definitions (single, several in one paragraph, a definition split across feeds, and one arriving after the paragraph that uses it); and the same three documents fed whole, line by line, and in awkward mid-line pieces, with identical dumps required. Record the budget setting directly: finish a small document whose references are then looked up through `doc_ref_lookup` until the floor budget is the binding constraint, and note in the log that the charging half is Neon's queued fix if it has not landed yet. Built and run at **-O0 and -O2**, with a log recording the commands, the compiler commit, npkc's sha256, and the outputs.

## Rules that apply to every part

- If the contract cannot be implemented as written, **stop and say so** in a note in your folder; do not deviate silently. Contract changes go through the manager as a pull request.
- If something looks like a compiler fault: check `known-issues.md` first, cut it to the smallest program that shows it, and record it in a `notes.md` in your folder (program, compiler commit, expected vs actual) — then work around it and keep going. A crash, output that differs between -O0 and -O2, or output that changes from run to run is recorded as a possible compiler fault **before** you debug the port around it.
- Credit: a header line in the part's main file — "Written by Astra (OpenAI)."
- End in a commit on `work/commonmark` naming the part, with its checks.
