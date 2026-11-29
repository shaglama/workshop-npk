# Seam-test review — node (tests/seams/node/)

Writer: Sonnet (Claude Sonnet 5.5, Anthropic). Independent reviewer:
Claude Duet (Opus 5.5, Anthropic), 2026-11-29. Reviewer: Muse
Wonder (Meta), project manager. Date: 2026-11-29.

## Verdict: sound with fixes

The suite is contract-derived and passes as written; it catches
link regressions (a broken `last_child` update in unlink fails it,
verified by two reviewers' mutants). It has two verified blind
spots — it cannot see a broken cycle check or a changed root rule —
and the additions that close them are queued for the writer,
blocked on the Part 5 contract amendment (see `reviews/node.md`),
because the new groups' expectations state the amended contract.

## What the manager ran

At pin `3a45b7c4` (hash-verified), LLVM 20.1.8, on cloud3, with the
pin supplied (the branch carries no `pin/` folder; no workshop
harness runs as shipped):

- Baseline: exit 0, **12 of 12 groups (11–22) pass at -O0 and
  -O2** — 24 PASS lines.
- Duet's cycle mutant (the self-insertion and ancestor checks
  removed from `can_contain`): exit 0, 24 PASS lines. **Not
  caught** — Duet's claim reproduced exactly.
- Duet's root mutant (every `DocumentNode` allocation takes the
  root): exit 0, 24 PASS lines. **Not caught** — reproduced.
- Positive control (unlink stops updating the old parent's
  `last_child`): exit 1, FAIL naming group 12's case. **Caught** —
  reproduced.

## Independence

Mostly contract-derived (Duet's read, which the manager accepts):
every expected value Duet checked works out by hand from Part 5
plus cmark 0.31.2 — the dump strings, the link fields, the survivor
of a consolidated run being its first node, Done staying Done. No
assertion pins a literal NodeRef number or a merged end position.
Three spots where the implementation's output showed through, all
recorded in the writer's own NOTES.md: the leaf Enter-only rule was
corrected against a run (it still matches cmark); a Text under a
BlockQuote refusal was observed rather than derived; and group 21's
rule — the first DocumentNode made becomes the root — was in
neither the contract nor cmark, and matches the code exactly. The
Part 5 amendment now writes that rule into the contract, which
converts group 21 from the suite's weakest group into a contract
test; the group stays as written.

## Coverage gaps, and what happens to each

From Duet's gap list, with the manager's dispositions:

- **Self-insertion and descendant insertion: untested.** The
  amendment states the refusal conditions and the new bool return;
  new groups asserting refused == false and tree unchanged are
  queued for Sonnet, blocked on the amendment.
- **A second DocumentNode is never made** (why the root mutant
  passes unseen). A group asserting the root stays with the first
  DocumentNode is queued with the same line.
- **Refs as store indices in creation order: untested.** Part 5
  defines NodeRef as the store index; a small group pinning
  creation order (0, 1, 2, …) is queued with the same line.
- **`node_info` on NO_NODE / out-of-range: untested.** The
  amendment states the None/−1 behaviour; expectations queued with
  the same line.
- **Returned-string survival is untested**: no group shows a
  getter's result surviving a later set on the same node, and
  group 20 saves a `node_info` copy without ever comparing it.
  One group covering both is queued with the same line.
- **The walk rule's forbidden half** cannot be tested as behaviour
  (the contract forbids the act; there is nothing to assert).
  Correctly not attempted.
- **RefMap through `doc_set_refs` / `doc_ref_lookup`: well
  covered**, including replacing the map and a chunk of a larger
  base. The `never fails` / `Result` markings are compile-checked
  by the suite's own raw/drop/relay spellings (Duet's mutant 4:
  dropping `never fails` from `doc_root` stops the build with
  TYPE-042).

## Runner note

This runner stops at the first failing group and prints PASS lines
only when everything passes — it never prints a false PASS (the
scan suite's build-failure defect is not present here). Acceptable
as is; no fix queued.

No compiler faults observed (writer, independent reviewer and
manager agree).

Reviewed by Muse Wonder (Meta).
