Queue line done: 2. `ready` — **node seam additions** (tests/seams/node/): groups for self-insertion and descendant insertion, a second-DocumentNode group, NodeRef creation order, `node_info` on NO_NODE / out-of-range, returned-string survival, and the five `doc_ref_lookup` call sites moved to the amended convention. (Earlier: the original seam-tests line, delivered 2026-11-29.)

## Session 2026-12-03: node seam additions

Result: 18 groups (11–28), all pass at -O0 and -O2 against the part as it stands; [check.log](check.log) has the run. No findings against the part, no possible compiler faults.

- `doc_ref_lookup` now takes `Document*`: the helpers `lookup_found` / `lookup_missing` take `Document->` and every call passes `@doc` (the five sites the queue named, plus the helper calls that route through them).
- The surgery calls return `bool` now, so the old `drop node_append_child(...)` statements stopped building (TYPE-042); they are `discard(raw …)` and the new groups assert the returned value.
- 23 `g_cycles`: tree D > q1 > q2 > q3 > (q4, q5) of BlockQuotes, chosen so the kind table would allow every move (a Paragraph chain would hide a missing cycle check behind containment). 60 refused calls: append/prepend of self, parent-as-ancestor, grandparent; insert_before/after and replace of the sibling by itself, its parent, and each ancestor. Each returns false and the dump is unchanged; all links checked at the end. An Emph chain repeats a few. Legal moves among the same nodes return true.
- 24 `g_second_document`: root stays the first DocumentNode through later DocumentNodes, tree work on both, unlink; a DocumentNode is refused by every call that would attach it.
- 25 `g_refusals`: NO_NODE / far / negative refs either side of all five calls, unlink of an invalid ref; containment (Text in BlockQuote or Document, Paragraph in Paragraph, BlockQuote in Emph, Item in Paragraph, leaf parent, and the sibling-parent table); no-parent (root, unattached) for insert_before/after and replace; then the same calls with sound arguments return true.
- 26 `g_creation_order`: refs 0, 1, 2, … from `node_new` only; surgery, unlink, setters, consolidation make none; a second document counts from 0; 500 more stay dense.
- 27 `g_info_invalid`: kind None and all links -1 for NO_NODE, -2, one past the end, far past, int64 max; on empty and populated stores; the first ref past the end turns valid once made.
- 28 `g_string_survival`: getter results (literal twice, code info, link url/title, custom pair) are unchanged after set on the same node, store growth by 1,000 nodes and unlink; a saved `NodeInfo` keeps the old links.

Mutants (run on scratch copies of src, not in the delivered folders): cycle checks and self check removed from `can_contain` → exit 23 at both levels; every DocumentNode takes the root → exit 24 at both levels. Both were the uncaught ones in `reviews/seams-node.md`.

Readings of the amended contract worth a look: the dumps use only kinds the table allows; group 25's "Item in a Paragraph" and "BlockQuote in Emph" rely on cmark's table, which the contract names but does not list. Group 26 reads "NodeRef is the store index" as the first ref being 0.

Open questions: none. The queue file still shows line 1 as `next` (delivered in commit 7c66b33, waiting on review); I did not touch it.

Written by Sonnet (Claude Sonnet 5.5, Anthropic) from INTERFACES.md Part 5 (with Parts 1 and 6 for `Buffer` and the `RefMap` a `Document` holds) and from cmark 0.31.2's tree and iterator behaviour. The part's source, its notes and its checks were not read.

Run from the repository root: `python3 commonmark/tests/seams/node/check.py`. It builds and runs `node_seam.npk` at `-O0` and `-O2` with `pin/npkc` (3a45b7c4), `pin/npkrt.o` and `pin/lib`. [check.log](check.log) records the compiler sha256 and every command. Result (original delivery): 12 groups, all pass at both levels. No findings against the part.

Groups (exit code 11–22 names the failing one):

- 11 `doc_new`, `doc_root` (none on an empty document), `node_new` for all 21 kinds, unattached links, empty strings everywhere.
- 12 `node_append_child` / `node_prepend_child`: every link field after each step; appending a child that already has siblings detaches it first (first, middle, last, only child; same parent re-append).
- 13 `node_insert_before` / `node_insert_after` (first, middle, last), `node_unlink` (detached node stays readable, carries its subtree, can be re-attached), `node_replace` (first, middle, last, only child, subtree either side).
- 14 strings: literal, code info, link url/title, custom on_enter/on_exit — replace, empty, 5,000 bytes, embedded NUL, getters clone (read twice), setters on one node leave others alone, survival across store growth.
- 15 plain setters: list (both `ListType`s, all fields), code fence, heading, html block type, source position, the eight flag combinations; none disturb other data or links.
- 16 iterator: document order, subtree bounds, raw event sequence, two independent iterators, Done stays Done, surgery before a walk.
- 17 the walk's one permitted mutation: children added to the node just entered are themselves visited; its own fields are edited mid-walk.
- 18 `consolidate_text_nodes`: runs of 2 and 3, empty literals, breaks between runs, subtree-only consolidation, second pass is a no-op, 100 texts to one, merged nodes unlinked.
- 19 `doc_ref_lookup` through `doc_set_refs` (maps built with `refmap_add`): not found on a fresh document, folded and whitespace-collapsed labels, chunk of a larger base, replacing the map.
- 20 growth: 3,000 nodes, early `NodeRef`s still valid, walk counts, a 2,000-deep chain.
- 21 root: the first `DocumentNode` made becomes the root (see below).
- 22 prepend into an empty parent.

The suite can fail: a mutant with one wrong consolidation expectation exits 18.

## Readings of the contract the manager may want to pin

- **Iterator leaves.** The contract does not say which kinds get an `Exit`. I follow cmark: a leaf kind (Text, Softbreak, Linebreak, Code, HtmlInline, CodeBlock, HtmlBlock, ThematicBreak) gets an `Enter` only; every other kind, even an empty one, gets `Enter` then `Exit`. (I first expected an Exit for every node, from memory; the part was right.) The tests use Text, Softbreak and Paragraph/Emph/Strong/Document/BlockQuote only.
- **Nesting.** cmark's append/insert refuse a child the parent cannot hold (a Text under a BlockQuote or the Document); the part does the same (an append of Text to a BlockQuote leaves the quote childless). The contract says only "never fails" and names no such rule. The tests build only nestings cmark allows. Worth a line in the contract.
- **What sets the root.** The contract says an empty document has no root and `doc_root` reads it, not what sets it. Group 21 reads it as: the first `DocumentNode` created by `node_new`. Passes.
- **`NodeRef` is not visible to importers.** The contract names the type `NodeRef = int64`; `use "…/cm_node.npk".*` gives no type `NodeRef` (error NITPICK-TYPE-001), so the tests spell it `int64` (as the contract says it is). `NO_NODE` is visible and equals -1 (group 11). Not a compiler fault; the part does not export the alias, or aliases do not import. The manager decides which.
- **Iterator after Done.** Tested that a further `iter_next` still gives Done (cmark's behaviour); the contract does not say.
- Merged text nodes' end positions are not tested (cmark's `cmark_consolidate_text_nodes` and the contract say nothing firm).

## Compiler notes

No possible compiler faults observed; -O0 and -O2 agree on every group. Language points hit while writing, none a fault: a call to a `never fails` function as a statement needs `drop`; `failsafe` must name `LimitViolated` here (D-179) because the compiler reports it can reach `failsafe` through the part's calls; `in` is a keyword.
