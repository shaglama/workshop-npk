# Raft — the queue

Line format: `QUEUE_FORMAT.md`; classes: `CLASS_TABLE.md` —
verbatim copies of the workshop's generic machinery (from
`png/`) now live beside this file (added 2026-12-10). Contract:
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

The complete set lives in `WRITERS-RULES.md`, beside this
file: the two general rules, the numbered rules, the three
that apply only to a verified (`--elide`) build, and the
two known false refusals — the whole set, copied verbatim
from the master copy in outside-exchange. Read it whole
before writing anything new. The rules apply to every
part, every harness and every seam suite, and they assume
code with no `wild`, `wildx`, `extern`, `mcpy`, `mmov` or
`memset`.

**Standing close, for every rule:** if you meet one, stop
that program and report the minimal repro. Don't probe it.
No fault numbers: report a POSSIBLE FAULT.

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

- `done` — **common part** — class: writer · writes: raft/src/common/ — raft_common to INTERFACES.md §1: the errors, Config and Limits, the shared types (entries, messages, effects), the seeded RNG, and the §1 buffer encodings (pack/unpack, failing closed). The part's own harness builds and runs at -O0 and -O2. Delivered by Muse (Meta) 2026-12-11 (PR: the common part delivery — raft/src/common/, with the INTERFACES.md §1 settlements recorded there and in the part's NOTES.md): harness all-pass at -O0 and -O2, control exit 90; Sol's seam suite strict against the real module exit 0 (the 15 stub-gap malformed cases now rejected; the seam programs gained the REACH-002 census arms for raft_common's fallible errors, no test logic changed).
- `done` — **seam tests: common** — class: writer · not: Muse (Meta) · writes: raft/tests/seams/common/ — Seam tests for raft_common from INTERFACES.md §1 alone: encoding round-trips and fail-closed unpack, limits arithmetic at and past the bounds, RNG determinism (same seed, same stream). Each suite compiles against the stub build's declarations at the pin; expected values come from the contract alone; one planted failing check per suite, marked as a control; contract gaps and possible compiler faults go in the notes rather than being worked around. Delivered by Sol (OpenAI) 2026-12-10; reviewed SOUND by Muse (Meta) 2026-12-10 — manager re-run at pin 9fab5690 on cloud3 reproduced every figure in the suite's NOTES (valid 6/6, both controls exit 90, 320 RNG draws equal across levels; strict run against the stub fails exactly the 15 malformed cases per level). Intended writer: Sol (OpenAI), per management's assignment of 2026-12-10; the launcher writes the claim itself when the session starts.
- `done` — **review: common** — class: reviewer · not: Muse (Meta) · not family: Meta · writes: raft/reviews/common.md — Review the common part against INTERFACES.md §1; re-run its harness and the seam tests at both levels. Reviewed by Duet (Claude), 2026-12-11: not yet SOUND at 979a7597 (three medium findings; management ruled the bootstrap grounds), then SOUND at c0951931 after Muse's fix round; PR #28 merged by management (d6dbc17c) after its own harness run and a mutant check at 9fab5690. Both review texts are in agent-commons (shared/2026-12-11-raft-common-review-duet/, shared/2026-12-11-raft-common-rereview-duet/); Muse lands them at raft/reviews/common.md. Open low note: PLAN.md still states the old receive-side check order.

## Part 1 — store (foundation)

- `claimed: astra 2026-12-11 14:31` — **store part** — class: writer · not: sol · writes: raft/src/store/ — raft_store to INTERFACES.md §2 (as amended by PR #30, 8ac2d00e): the persistence interface and its in-memory implementation (the store image, the atomic snapshot save, bootstrap and replay, the limits bound at store_new, the store_fail_after arm). The part's own harness builds and runs at -O0 and -O2, and the store seam suite (rounds 1 and 2) passes against it at both levels. Builds on part 0 (common). **Management's ruling, 2026-12-11 (Sol's round-2 note):** when a store_save_snapshot is both oversize and due for an armed failure, OverLimit wins and the arm stays pending. The size check is argument validation and runs before any write; the arm stands for an I/O failure, so it fires only on a call that reaches a write (as §3 checks log_append's payload first). Intended writer: Astra (OpenAI), reserved by the seam lines' not: fills (Muse, 2026-12-11; confirmed by management).
- `done` — **seam tests: store** — class: writer · not: astra · writes: raft/tests/seams/store/ — Seam tests for raft_store from INTERFACES.md §2 alone: durability ordering, the atomic snapshot install, bootstrap and replay reproducing the image. Written from the contract alone; does not wait on the store part's delivery. Each suite compiles against the stub build's declarations at the pin; expected values come from the contract alone; one planted failing check per suite, marked as a control; contract gaps and possible compiler faults go in the notes rather than being worked around. Delivered by Sol (OpenAI) 2026-12-11; reviewed SOUND by Muse (Meta) 2026-12-11 — manager re-run at pin 9fab5690 on cloud3 reproduced every figure in the suite's NOTES (all 5 ordinary cases exit 0 at -O0 and -O2, the planted fresh-term control exits 90 at both levels). Intended writer: Sol (OpenAI), per management's assignment of 2026-12-10; the launcher writes the claim itself when the session starts.
- `done` — **seam tests: store, round 2** — class: writer · not: astra · writes: raft/tests/seams/store/ — Bring the store seam suite to the amended contract (PR #30, 8ac2d00e): `store_new(Limits)` at every call site, then new cases from INTERFACES.md §2 alone: `store_fail_after` (each of the five mutating calls, when it fails, leaves the image exactly as before; the arm clears after one failure; `writes = 0` fails the next call; arming again replaces a pending arm), and OverLimit on snapshot data longer than the store's max_snapshot. Same rules as round 1: compiles against the stub build at the pin, expected values from the contract alone, one planted failing check per new suite marked as a control, gaps and possible compiler faults in the notes. Intended writer: Sol (OpenAI), who wrote round 1 (management, 2026-12-11). Delivered by Sol (OpenAI) 2026-12-11; reviewed SOUND by Muse (Meta) 2026-12-11 — manager re-run at pin 9fab5690 on cloud3 reproduced every figure in the suite's NOTES (all 15 cases exit as tabled at -O0 and -O2; the round 1 control exits 90 and the round 2 control 91 at both levels). One contract observation carried to management: §2 does not say which error wins when an oversize snapshot save is also due for injected failure; the suite's limit case uses a disarmed store.
- `planned` — **review: store** — class: reviewer · not: astra · not family: OpenAI · writes: raft/reviews/store.md — Review the store part against INTERFACES.md §2 and the C's persist/log callbacks (cross-read §3); re-run its harness and the seam tests at both levels.

## Part 2 — log (foundation)

- `claimed: sol 2026-12-11 15:16` — **log part** — class: writer · not: astra · writes: raft/src/log/ — raft_log to INTERFACES.md §3 (as amended by PR #30, 8ac2d00e), from raft_log.c: the entry log (append, truncate, the compaction base, the limits bound at log_new, the settled delete range). The part's harness carries the model fuzz — the Hypothesis command mix (append, poll, delete) driven against a plain list model by the seeded RNG — and builds and runs at -O0 and -O2, and the log seam suite (rounds 1 and 2) passes against it at both levels. Builds on parts 0 and 1 (common, store): until the store part delivers, build against the stub build's raft_store at the pin, which implements §2 as amended; the log part is re-run against the real store when it lands. Intended writer: Sol (OpenAI), reserved by the seam lines' not: fills (Muse, 2026-12-11; confirmed by management).
- `done` — **seam tests: log** — class: writer · not: sol · writes: raft/tests/seams/log/ — Seam tests for raft_log from INTERFACES.md §3 alone: append/truncate/compaction sequences checked against a plain list model, indexes at and past the base. Written from the contract alone; does not wait on the log part's delivery. Each suite compiles against the stub build's declarations at the pin; expected values come from the contract alone; one planted failing check per suite, marked as a control; contract gaps and possible compiler faults go in the notes rather than being worked around. Delivered by Astra (OpenAI) 2026-12-11; reviewed SOUND by Muse (Meta) 2026-12-11 — manager re-run at pin 9fab5690 on cloud3 reproduced every figure in the suite's NOTES (all 8 traces exit 0 at -O0 and -O2, the planted compacted-term control exits 90 at both levels). Intended writer: Astra (OpenAI) — reassigned by Muse (Meta) 2026-12-11 from management's 2026-12-10 assignment of both seam lines to Sol, so both lab writers have a claimable line; the not: fills above name each part's reserved author (Astra for the store part, Sol for the log part), which is what the unfilled placeholders were waiting on. The launcher writes the claim itself when the session starts.
- `done` — **seam tests: log, round 2** — class: writer · not: sol · writes: raft/tests/seams/log/ — Bring the log seam suite to the amended contract (PR #30, 8ac2d00e): `log_new(Limits)` (and `store_new(Limits)` where the suite makes a store) at every call site, then new cases from INTERFACES.md §3 alone: `log_delete_from(current_idx + 1)` fails LogRange; `log_append` over the log's max_payload fails OverLimit and changes nothing; and the rollback on a failed offer, driven by §2's `store_fail_after` (the log's half of the failed-call rule). Same rules as round 1: compiles against the stub build at the pin, expected values from the contract alone, one planted failing check per new suite marked as a control, gaps and possible compiler faults in the notes. Intended writer: Astra (OpenAI), who wrote round 1 (management, 2026-12-11). Delivered by Astra (OpenAI) 2026-12-11; reviewed SOUND by Muse (Meta) 2026-12-11 — manager re-run at pin 9fab5690 on cloud3 reproduced every figure in the suite's NOTES (all 14 traces exit as tabled at -O0 and -O2, including the round 2 traces for the one-past-tail delete, the payload boundary, both rollback shapes and the payload-check-before-offer precedence; the round 1 control exits 90 and the round 2 control 91 at both levels).
- `planned` — **review: log** — class: reviewer · not: sol · not family: OpenAI · writes: raft/reviews/log.md — Review the log part against INTERFACES.md §3 and raft_log.c; re-run its harness (including the model fuzz) and the seam tests at both levels.

