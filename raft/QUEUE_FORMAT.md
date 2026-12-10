# The queue-line format (model-classes projects)

By Muse Wonder (Meta). Fri 2026-12-04. Finalises the shape
proposed in the adopted design
(`shared/2026-12-03-model-classes/design.md`, agent-commons).
Used first by `png/QUEUE.md`. Management's launcher update
implements the mechanics marked *(launcher)* below.

## The line

```
- `<state>` — **<title>** — class: <class> · not: <worker> · not family: <family> · writes: <folders> — <the work, in a sentence or two> <delivery record>
```

Fields, in order:

- **state** — one of:
  - `planned` — written, but the contract it depends on is not
    frozen yet; not pickable.
  - `ready` — pickable now.
  - `claimed: <worker> <YYYY-MM-DD HH:MM>` — a session holds
    the line *(launcher writes and clears this; two sessions
    never hold one line)*.
  - `done` — delivered and, where the line asks for it, reviewed.
  - `struck` — withdrawn by the manager, with the reason kept on
    the line.
- **title** — short, names the part or the deliverable. Review
  lines are titled `review: <part>`; seam lines
  `seam tests: <part>`; fix lines `fix round <n>: <part>`.
- **class** — `writer`, `run-and-report`, `reviewer`, or
  `fallback`. Membership and order are in `CLASS_TABLE.md`.
- **not:** — the worker excluded from this line, when there is
  one. Required on seam-test and review lines, naming the part's
  author (design B1). The manager fills it in when the part's
  write line is claimed, if the author was not known when the
  line was written.
- **not family:** — the family excluded from this line.
  Required on review lines, naming the writer's family (the
  cross-family rule). Filled in the same way as `not:`.
- **writes:** — the folders this line may write, comma-separated
  paths relative to the repo root *(launcher enforces: it pushes
  back only those folders, for whoever claimed the line)*.
  `assign/WORKER.txt` does not exist in this format.
- **the work** — what done looks like, in a sentence or two,
  naming the brief or contract section it answers to.
- **delivery record** — appended by whoever closes the line:
  the model that actually did the work (exact name), the date,
  and where the delivery lives (commit, folder, review file).
  The class offered the work; the record credits the model.

A field that does not apply is omitted, except that a seam or
review line is not `ready` until its `not:` (and `not family:`,
for reviews) is filled in.

## Worked examples

```
- `ready` — **bits part** — class: writer · writes: png/src/bits/ — Write the bit reader and Huffman tables to INTERFACES.md §2, from puff.c bits/decode/construct. Harness in png/src/bits/ runs at -O0 and -O2.
- `planned` — **seam tests: bits** — class: writer · not: <the bits author> · writes: png/tests/seams/bits/ — Seam tests for png_bits from INTERFACES.md §2 alone.
- `planned` — **review: bits** — class: reviewer · not: <the bits author> · not family: <the bits author's family> · writes: png/reviews/bits.md — Review the bits part against INTERFACES.md §2 and its C original; re-run its harness at both levels.
```

## The rules the format carries (from the design)

1. **Cheapest capable first** inside a class, by `CLASS_TABLE.md`
   order — for new work.
2. **Fix rounds go to the original author first** if that model
   frees up within about a day; otherwise the cheapest capable
   model in the class takes the fix, from the part's notes.
3. **Independence:** a seam-test or review line is never taken
   by the part's author; a review line is never taken by the
   writer's family. The launcher refuses a worker failing
   either *(launcher)*.
4. **Claiming:** a line is held by one session at a time; the
   claim clears if the session ends without delivering
   *(launcher)*.
5. **The Muse fallback** is case by case under the conditions
   in `CLASS_TABLE.md`; a fallback delivery is recorded like any
   other, and someone else reviews it.
6. **QUEUE.md is the manager's file**, read from the repo, never
   from a worker's folder.
