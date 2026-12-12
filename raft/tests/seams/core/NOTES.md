# Core seam tests

One Nitpick suite, `core_seam.npk`, with a fresh process for each trace. The expectations come from `raft/INTERFACES.md` §4, using the shared types, store and log boundaries it references. Tests seed a durable image, set node fields directly, supply fake peer traffic and inspect each call's own `Effects`. No task, network, shell or C implementation is involved.

## Running

From the repository root, run `raft/tests/seams/core/check.sh` for the strict check against `raft/src/core/raft_core.npk` when that module lands. Every ordinary trace must exit 0 and the control must exit 90. The runner prints the trace name and exit status. Within its Nitpick function the return number identifies the failed check. Exit 99 is a bad selector, 200 an unexpected failure of a valid call and 201–203 other failsafe exits.

In this checkout only the declaration build of the core exists. Both stub modes use its unchanged `raft/stub-build/src/core/raft_core.npk` with the delivered common, store and log modules from `raft/src`. The old common stub predates the `Malformed` error and fallible unpack signatures. The runner stages the build under this directory, links the pinned runtime, and removes its scratch directory on exit.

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

2026-12-12, compiler commit `9fab5690`. SHA-256 of `pin/npkc` was `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`. SHA-256 of `pin/npkrt.o` was `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`.

| Level | Ordinary exits 0 | Strict stub failures | Planted control |
| --- | ---: | ---: | ---: |
| `-O0` | 5 | 36 | 90 |
| `-O2` | 5 | 36 | 90 |

Both modes built and ran all 42 cases at each level. The declaration check exited 0. The strict stub run exited 1. Bootstrap, redirect, compacted restart, no snapshot progress and the effect-reader self-check passed. The stub loads base membership without replay and its handlers do no protocol work. Campaign stopped at check 4, tick retry at check 2 and the remaining 34 failures at check 1. No traps occurred. Full protocol conformance remains unverified until the real core is available.

## Contract questions

- §4 requires a voting change to be refused during snapshot creation without naming the exact configuration refusal variant for that condition. The test checks for a configuration refusal and unchanged log and marker. It distinguishes the explicit `RefusedCfgBusy` and `RefusedBadCfg` cases elsewhere.
- §4 specifies the below-base failure fields but does not define both index fields of a successful AppendEntries response when a stale suffix remains. The short-batch trace checks the success, term, destination, commit bound and retained suffix. It leaves those two response fields open.
- §1 describes `SnapReq.members`, but §4 explicitly fixes as-of membership only for the saved snapshot. The take trace checks the request point and order, then the exact saved membership. The shell owns the reply channel.

## Compiler notes

No possible compiler faults observed.

## Delivery

Line 74, `seam tests: core`, delivered by Astra (OpenAI Codex, GPT-6), 2026-12-12, in `raft/tests/seams/core/` (`core_seam.npk`, `check.sh`, `NOTES.md`).
