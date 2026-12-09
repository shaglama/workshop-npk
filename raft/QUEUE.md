# Raft — the queue

Line format: `QUEUE_FORMAT.md`; classes: `CLASS_TABLE.md` —
the workshop's generic machinery, kept with the PNG project
(`png/`) and reused unchanged (PLAN.md step 3). Contract:
`INTERFACES.md`. Plan: `PLAN.md`.

**The pin gate.** The parts do not build at `3e566d30`. The
pin moves to the 177d2p landing when management sends its
main commit (the pin-move line under Planning, below); the
manager flips lines to `ready` only after that PR merges and
the stub build has re-run at the new pin. Every part line
below is `planned` until then. Store and log build on common
(PLAN's foundation order); a part's build line flips when its
predecessor has delivered. Seam-test and review lines get
their `not:` (and `not family:`) filled in when the part's
write line is claimed; a seam suite is written from the
contract alone and does not wait on the part it tests.

## Writers' rules (stand until the compiler fixes land)

Six rules from compiler faults that are open on main
today. They apply to every part, every harness and every
seam suite.

**Not yet complete (top_8, 12-09 10:1x):** the library
writers' brief holds older standing rules, numbered from
63 up. management is checking which of them still apply on
main 9fab5690 to code that uses no `wild`, `wildx`,
`extern`, `mcpy`, `mmov` or `memset`. Until that answer is
added here, stay inside those limits, and keep any write
through a pointer, a range or a `.ptr` to the plainest
form that does the job.

1. **The `#size_of` rule (v3.1).** In an array length, a
   module or local constant, a comptime value, an
   `assert_static`, or the operand of a same-width cast:
   write `#size_of` only of a scalar, or of a plain,
   non-generic struct declared earlier in the same file. An
   instance of a generic struct counts as a generic, even
   when the struct is declared first. For anything else (an
   enum, `List<…>` or any other built-in generic, an
   Optional, a type parameter, an array type, a type
   declared later), read the size at run time instead, in a
   variable or an `if`. Never size a struct's array field by
   `#size_of` of a type declared after that struct.
2. **The pointer-parameter rule (DEF-348).** Don't re-point
   a pointer parameter, and don't take the address of a
   pointer parameter's own slot (or a copy read back from
   it), to hand it on to a writer while the caller holds a
   view into what it reaches: the checker can miss a write
   made two calls down. Hand on the parameter itself
   (`W(pp)`); that form is checked.
3. **Rule 169 (a struct by value).** Don't hand a function a
   struct by value if it writes through one of the struct's
   slice or pointer fields while another view of the same
   storage is live: another field of the struct, or a view
   the caller holds. With an owning element (a string, a
   buffer), a replacing store through the element's address
   frees the old value under the view. **Default road: copy
   first.** One measured road also holds: hand the view
   itself as a slice or byte-view parameter (`T[]`, `fixed
   uint8[]`), and the place written as a pointer parameter
   (`@root` or `@root[i]`): `f(v, @root)`. The call refuses
   it when they overlap. Never a struct holding the view,
   never two pointers, never one slice local passed twice.
4. **Rule 171 (by-value parameters, DEF-926).** Don't write
   through a range of a parameter you take by value, or
   through a `pick` binding of one (or of a `fixed`
   binding): the language gives the function no write there,
   but the compiler doesn't yet stop it, and a replacing
   write there can free memory the caller still holds a view
   of (DEF-926). To write, take the parameter by pointer
   (`T->`) and say so in the signature. Don't cross a `pick`
   binding's `.ptr` with `=>!`.
5. **Rule 172 (one place, two parameters, DEF-418).** Don't
   hand one place to two parameters of one call when the
   function writes through one of them (a replacing store, a
   growth) while it reads or holds a view through the other:
   two pointers (`f(@s, @s)`, `f(@arr, @arr[i])`), or one
   slice or view local passed twice (`f(v, v)`). The
   compiler doesn't relate them, so the old value can be
   freed under the view. Pass the place once, or copy first.
6. **Rule 173 (a slice parameter copied to a local,
   DEF-930).** Don't copy a slice parameter to a slice
   local and then write through a pointer to the local's
   element (`string[]:t = sl; string->:p = @t[i]; <-p =
   …`). The compiler doesn't trace the local back to the
   parameter on that road, so the caller's view can be
   freed under it (DEF-930). Write through the parameter
   itself (`sl[i] = …`, or a pointer `@sl[i]`), which the
   compiler checks.

**Standing close, for every rule:** if you meet one, stop
that program and report the minimal repro. Don't probe it.
No fault numbers: report a POSSIBLE FAULT.

## Known false refusals (safe: the compiler refuses wrongly; use the road)

- `list_remove` and `list_swap_remove` over a `List` of
  payload-carrying enums are refused (BORROW-015). Use
  `list_pop`.
- String `+` with a view operand is refused (BORROW-002).
  Use `string_concat(a, b)`; stay under 84 nested calls.

## Planning

- `done` — **plan and contract** — class: fallback · writes: raft/PLAN.md, raft/INTERFACES.md, raft/NOTES.md — Planning PR #17 and the contract-revision PR #19; the contract froze on PR #19's merge (7edd30c4). Delivered by Muse (Meta), 2026-12-07/08.
- `done` — **contract stub builds** — class: fallback · writes: raft/stub-build/ — Two builds at 3e566d30 (PRs #18 and #19): the first found the contract unbuildable as written (the DEF-454 route-around and the other rulings were adopted into the contract); the second compiles all eight files, driver exit 42 at -O0 and -O2. Delivered by Muse (Meta), 2026-12-08.
- `done` — **queue: foundation lines** — class: fallback · writes: raft/QUEUE.md — This PR: the foundation line sets below, the pin gate, and the writers' rules in this header. Delivered by Muse (Meta), 2026-12-09, this pull request.
- `claimed: Muse (Meta) 2026-12-09 09:39` — **pin move: 177d2p** — class: fallback · writes: raft/PLAN.md, raft/stub-build/ — When management sends the 177d2p landing's main commit: move the pin, re-run the stub build at the new pin, and record which hand helpers (envelope_clone, smin_clone) collapse to the derived `.clone()` the landing gives buffer-carrying types. The foundation lines flip to `ready` on this line's delivery.
  This pull request works the line: the pin is `9fab5690`
  (177d2p's main commit, sent by management 2026-12-09), stub
  build 3 is in `raft/stub-build/` — all eight files compile
  at the new pin, the driver exits 42 at -O0 and -O2,
  `envelope_clone` collapsed to the derived `.clone()` and
  `smin_clone` did not (DERIVE-006).

## Part 0 — common (foundation)

- `planned` — **common part** — class: writer · writes: raft/src/common/ — raft_common to INTERFACES.md §1: the errors, Config and Limits, the shared types (entries, messages, effects), the seeded RNG, and the §1 buffer encodings (pack/unpack, failing closed). The part's own harness builds and runs at -O0 and -O2.
- `planned` — **seam tests: common** — class: writer · not: <the common author> · writes: raft/tests/seams/common/ — Seam tests for raft_common from INTERFACES.md §1 alone: encoding round-trips and fail-closed unpack, limits arithmetic at and past the bounds, RNG determinism (same seed, same stream).
- `planned` — **review: common** — class: reviewer · not: <the common author> · not family: <the common author's family> · writes: raft/reviews/common.md — Review the common part against INTERFACES.md §1; re-run its harness and the seam tests at both levels.

## Part 1 — store (foundation)

- `planned` — **store part** — class: writer · writes: raft/src/store/ — raft_store to INTERFACES.md §2: the persistence interface and its in-memory implementation (the store image, the atomic snapshot save, bootstrap and replay). The part's own harness builds and runs at -O0 and -O2. Builds on part 0 (common).
- `planned` — **seam tests: store** — class: writer · not: <the store author> · writes: raft/tests/seams/store/ — Seam tests for raft_store from INTERFACES.md §2 alone: durability ordering, the atomic snapshot install, bootstrap and replay reproducing the image. Written from the contract alone; does not wait on the store part's delivery.
- `planned` — **review: store** — class: reviewer · not: <the store author> · not family: <the store author's family> · writes: raft/reviews/store.md — Review the store part against INTERFACES.md §2 and the C's persist/log callbacks (cross-read §3); re-run its harness and the seam tests at both levels.

## Part 2 — log (foundation)

- `planned` — **log part** — class: writer · writes: raft/src/log/ — raft_log to INTERFACES.md §3, from raft_log.c: the entry log (append, truncate, the compaction base). The part's harness carries the model fuzz — the Hypothesis command mix (append, poll, delete) driven against a plain list model by the seeded RNG — and builds and runs at -O0 and -O2. Builds on parts 0 and 1 (common, store).
- `planned` — **seam tests: log** — class: writer · not: <the log author> · writes: raft/tests/seams/log/ — Seam tests for raft_log from INTERFACES.md §3 alone: append/truncate/compaction sequences checked against a plain list model, indexes at and past the base. Written from the contract alone; does not wait on the log part's delivery.
- `planned` — **review: log** — class: reviewer · not: <the log author> · not family: <the log author's family> · writes: raft/reviews/log.md — Review the log part against INTERFACES.md §3 and raft_log.c; re-run its harness (including the model fuzz) and the seam tests at both levels.
