# Core seam tests

One Nitpick suite, `core_seam.npk`, with a fresh process for each trace. The expectations come from `raft/INTERFACES.md` §4, using the shared types, store and log boundaries it references. Tests seed a durable image, set node fields directly, supply fake peer traffic and inspect each call's own `Effects`. No task, network, shell or C implementation is involved.

## Running

From the repository root, run `raft/tests/seams/core/check.sh` for the strict check against `raft/src/core/raft_core.npk`. Every ordinary trace must exit 0 and the control must exit 90. The runner prints the trace name and exit status. Within its Nitpick function the return number identifies the failed check. Exit 99 is a bad selector, 200 an unexpected failure of a valid call and 201–203 other failsafe exits.

`raft/tests/seams/core/check.sh --mutants` runs the strict check first, then rebuilds a fresh copy of the real core for each mutation and runs its targeted trace at both levels. Each must reach the exact assertion listed below. The runner stages all builds under this directory, links the pinned runtime and removes its scratch directory on exit.

Both stub modes use the unchanged `raft/stub-build/src/core/raft_core.npk` with the delivered common, store and log modules from `raft/src`. The old common stub predates the `Malformed` error and fallible unpack signatures.

- `raft/tests/seams/core/check.sh --stub` runs the entire suite and labels known missing behavior as `STUB GAP`. Only the indicated check number for each such trace is allowed in this mode. Unexpected failures, traps and a missed control fail the run.
- `raft/tests/seams/core/check.sh --strict-stub` applies the same requirements as the production run to that same stub. The Nitpick program and its assertions are identical in all modes.

## Coverage

| Traces | Contract checks |
| --- | --- |
| Bootstrap, redirect, compacted restart, campaign, vote freshness, higher-term responses, failed self-vote | Election deadline, durable term and vote, vote freshness in both directions after full compaction (R3), leader claim, no-op and lazy apply (R6), step-down on all three response types, recovery after the second election write fails |
| Short batch, below floor, replicate | A matched prefix followed by a stale suffix, empty heartbeat, conflict replacement, commit and overwrite indexes, ordered applies (R1), below-base refusal, both replication recipients and packed payloads (R4), majority and duplicate acknowledgement |
| Prior term, illegal changes, join, self-removal, nonvoting while busy, both replays, truncate demotion | Current-term gate (R6), voting change index through append, apply, truncation and restart (R7), demote before remove, self-removal event and step-down (R8), quorum without self (R9), explicit host follow-ups (R10) |
| Snapshot take, oversize, supersession, no progress, leader compaction | Apply before request, election and voting restrictions, commit advancing while the bytes are built, membership and compaction as of the original point (R2), stale completion, logged refusal, send to a lagging peer |
| Install, retain, discard, behind apply, retry and resume | RPC term versus included term, vote preservation, matching and conflicting tails, replay, duplicate and stale answers, durable image and restore (R5), one snapshot in flight, floor heartbeat, timeout, clearing on either answer or append progress |
| Error cases | Failed offer and install, oversized submit, batch count, snapshot data plus member bytes, malformed batch. On handler error the shell discards effects, so the tests inspect the error and store. |
| Effect readers | Harness self-check with hand-built envelopes, applies, restore and leader event. Exercises the readers even when no handler emits effects. |

The single planted control runs the compacted restart fixture. It deliberately expects a last term of zero at index 8, where the snapshot term is 4. Only this comparison returns 90.

## Test record

All three rounds ran on 2026-12-12 at compiler commit `9fab5690`. SHA-256 of `pin/npkc` was `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`. SHA-256 of `pin/npkrt.o` was `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`.

### Round 1 declaration build

| Level | Ordinary exits 0 | Strict stub failures | Planted control |
| --- | ---: | ---: | ---: |
| `-O0` | 5 | 36 | 90 |
| `-O2` | 5 | 36 | 90 |

Both modes built and ran all 42 cases at each level. The declaration check exited 0. The strict stub run exited 1. Bootstrap, redirect, compacted restart, no snapshot progress and the effect-reader self-check passed. The stub loads base membership without replay and its handlers do no protocol work. Campaign stopped at check 4, tick retry at check 2 and the remaining 34 failures at check 1. No traps occurred.

### Round 2 on the real core

The amended §§1 and 4 settle all three round 1 questions. The fourth check covers the floor acknowledgement while a snapshot is in flight.

- `short-batch` checks R1 with a stale entry at 3. The one-entry batch after 1 returns `(current_idx, first_idx) = (2, 2)`. The empty heartbeat after 2 returns `(2, 3)`.
- `oversize-take` submits a legal demotion during the take. Only `RefusedCfgBusy` permits the caller to retry it. The log, mirror and voting change marker stay unchanged.
- `snapshot-request-members` includes learner 4 at index 1 and leaves its promotion at 2 outside the snapshot. The trace checks all saved ids and flags, then compares the entire packed list with `SnapReq.members`. The original take trace also compares them when the membership changes after the request.
- `snapshot-floor-ack` sends a snapshot at 8, then acknowledges the empty heartbeat at 8. Match reaches 8 and next reaches 9. The immediate retry, tick and submit paths may send only empty floor heartbeats to that peer. After the install answer clears the record, the next tick sends the no-op at 9 and command at 10.

The strict run and `--mutants` both exited 0. At each of `-O0` and `-O2`, all 43 ordinary traces exited 0 and the planted control exited 90. All 42 round 1 cases remain in the 44. The production core's SHA-256 before and after was `ce62161f8112b373d59011e18cccc6eabf3cf22412d19a144889575981f4c305`.

| Mutation in the staged core | Trace | Exit at -O0 | Exit at -O2 |
| --- | --- | ---: | ---: |
| Replace `matched` with `tail` in the successful reply only | short-batch | 7 | 7 |
| Set `first_idx` to the first live log index | short-batch | 7 | 7 |
| Return `RefusedBadCfg` for the snapshot refusal | oversize-take | 2 | 2 |
| Build only the request membership at the log tail | snapshot-request-members | 6 | 6 |
| Revert the `01607574` guard to the `f638ee36` condition `next <= n.log.base \|\| p.match_idx == LAST_INDEX` | snapshot-floor-ack | 4 | 4 |

The declaration build still exits 0 with `--stub` and 1 with `--strict-stub`. Both new traces stop at check 1 there, bringing the known stub gaps to 38 at each level.

### Round 3 on the amended core

`vote-equal-term` follows Duet's probe 6 as described in [core review finding 3](../../../reviews/core.md). A follower with two term-7 entries receives two term-8 requests from peer 2. At last index 1 and last term 7 it refuses, advances the term and leaves the vote open. At index 2 with the same last term it grants. The trace checks both replies and both the live and durable votes.

`discard-outcomes` installs two snapshots into independent copies of the same log. Its floor is 8, index 9 is committed and the terms at indexes 10 through 14 are 5, 6, 7, 7, 7. Both installs discard the log. R5 requires the following exact sets, with no duplicates, no answer for 9 and no committed effects.

| Snapshot point and term | Unknown | Overwritten | Proof |
| --- | --- | --- | --- |
| 13, term 6 | 10, 11 | 12, 13, 14 | Index 12 has a higher term. The mismatch at 13 rules out 13 and its suffix. |
| 13, term 8 | 10, 11, 12 | 13, 14 | The mismatch still rules out 13 and 14. No earlier term exceeds 8. |

The suite now initializes `Effects.unknown` and supplies the original snapshot point in all five `SnapData` literals. Under amended §4, `submit-retry` and `snapshot-floor-ack` check that only peer 3 receives the submit. Peer 2 gets its snapshot or empty floor heartbeat on the heartbeat path. The core harness's guard for old literals no longer matches, so it skips `raft/src/core/seam-contract.patch`. The unused patch file is outside this line's write scope.

`check.sh` and `check.sh --mutants` both exited 0 against the real core (SHA-256 `b5688f5919009174af707c1079ad1b22427bc7022c2f5fb73b475b0d000403b9`). At each of `-O0` and `-O2`, 45 ordinary traces exited 0 and the control exited 90. The five round 2 mutants retained their recorded exits. The four new mutants failed as follows.

| Mutation in the staged core | Trace | Exit at -O0 | Exit at -O2 |
| --- | --- | ---: | ---: |
| Duet's M5, allow `r.last_idx + 1 >= last` at equal terms | vote-equal-term | 1 | 1 |
| Send every discarded pending index to `overwritten` | discard-outcomes | 2 | 2 |
| Treat an equal term below the point as proof of overwrite | discard-outcomes | 2 | 2 |
| Change `i >= point` to `i > point`, missing the lower-term conflict at 13 | discard-outcomes | 5 | 5 |

`--stub` exited 0 and `--strict-stub` exited 1 as expected. Both new traces stopped at check 1 on the declaration stub, bringing the known gaps to 40 per level.

## Compiler notes

No possible compiler faults observed.

## Delivery

Line 74, `seam tests: core`, delivered by Astra (OpenAI Codex, GPT-6), 2026-12-12, in `raft/tests/seams/core/` (`core_seam.npk`, `check.sh`, `NOTES.md`).

Line 76, `seam tests: core, round 2`, delivered by Astra (OpenAI Codex, GPT-6), 2026-12-12, in `raft/tests/seams/core/` (`core_seam.npk`, `check.sh`, `NOTES.md`).

Line 79, `seam tests: core, round 3`, delivered by Astra (OpenAI Codex, GPT-6), 2026-12-12, in `raft/tests/seams/core/` (`core_seam.npk`, `check.sh`, `NOTES.md`).
