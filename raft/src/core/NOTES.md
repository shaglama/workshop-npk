# Raft core

The synchronous protocol handlers in `raft_core.npk` use the common, store and log modules. The store writes complete before their dependent replies enter the effect list. Election, submit, retry and tick share the builder for heartbeats, bounded batches and snapshot sends.

I used §4 and its recorded cross-read settlements as the behavioral contract. I cross-read the upstream master pages for the server, peer representation, property accessors and C harnesses. The commit-addressed upstream pages for `e428eeb9` were unavailable in this checkout and through the web reader. The tests adapt selected C scenarios in the one-server fixture, with fake peers and captured effects. The single-voter case names the R6 no-op and the resulting index shift. [C server](https://github.com/willemt/raft/blob/master/src/raft_server.c) · [C peer](https://github.com/willemt/raft/blob/master/src/raft_node.c) · [C properties](https://github.com/willemt/raft/blob/master/src/raft_server_properties.c) · [C server tests](https://github.com/willemt/raft/blob/master/tests/test_server.c) · [C snapshot tests](https://github.com/willemt/raft/blob/master/tests/test_snapshotting.c) · [Raft paper](https://raft.github.io/raft.pdf)

## Contract decisions

- `Node.base_members` holds the membership at the log floor. Restart, install and conflict truncation replay on top of it. Snapshot requests and saves replay only through the requested point, including the flags set by applying through that point. The checkpoint adds one field to the concrete `Node` layout.
- The same `RefusedCfgBusy` value covers an in-flight voting change, a voting change during snapshot creation, and the R6 current-term commit gate. Demote keeps the peer available for replication and removes its vote immediately. Remove deactivates the peer on append and emits the removal notification when it applies. Leader submit rejects demotion of the last voter.
- Successful AppendEntries replies carry the last index matched by the RPC and the batch start, `prev_idx + 1`. Failure carries the local tail and `base + 1`, which supplies the floor hint for probe retries. Index successors saturate at the largest representable index for response and progress fields. An attempt to append past that index still traps through the log boundary.
- (Historical — the pre-amendment behaviour; superseded by the provable-Overwritten rule: truncation reports nothing, and commitment alone decides.) A single handler can truncate a pending index and commit its replacement. The seam expects the index in both effect lists. In §5 the pending reply for the old entry needs to resolve as overwritten when those effects overlap.
- A discard-path snapshot install classifies each dropped live index above the old commit. A term mismatch proves the index at the snapshot point and the suffix were overwritten. Below the point, a local term above the snapshot's last term proves replacement. The other dropped indexes go to `fx.unknown`.
- Within the base election timeout of known leader contact, a node that is not leading refuses RequestVote from other senders before observing the ballot's term. A ballot from the known leader or received by a node that is itself leading follows the ordinary term and vote rules.
- A submit sends immediately only to active voting peers whose next index is the newly appended index. Heartbeats continue replication to lagging voters and learners.
- Snapshot data must identify the point recorded when the take began. A mismatch ends the attempt and returns false before saving or compacting.
- `SnapReq.reply` is required by the shared type. At the pin, omitting it is refused by `NITPICK-TYPE-027`, and D-379 excludes channels from zero construction. §4 requires the core to produce the request and §5 assigns the usable reply channel to the shell. The take handler allocates a scoped placeholder solely to construct the effect. Its endpoint is reclaimed on return, and the shell replaces it before sending, as in the declaration build's shell. The core remains synchronous throughout.

## Event.Log codes

| Code | Meaning |
| ---: | --- |
| 1 | Started an election after persisting own vote |
| 2 | Became leader after appending the current-term no-op |
| 3 | Changed role to follower |
| 4 | Granted a vote |
| 5 | Refused a vote |
| 6 | Refused an AppendEntries log or term check |
| 7 | Truncated a conflicting suffix |
| 8 | Saved a local snapshot |
| 9 | Installed a peer snapshot |
| 10 | Refused oversized snapshot data as a value |

## Verification

Run `bash raft/src/core/run_harness.sh` from the repository root. The runner stages all build inputs under this part, builds the harness and seam program with the pinned compiler and library, and links the pinned runtime. Both levels use LLVM 20 and run each trace in a fresh process.

The amended shared declarations and seam cases now ship in the checkout. The runner uses the seam suite as checked in. `common-contract.patch` still supplies `SubmitResp.Unknown`, `Effects.unknown` and `SnapData.last_idx` to the staged common module when run against an older checkout.

The core fix round used staged updates to those declarations and the round 1–2 seam assertions. Its results follow.

| Program | `-O0` | `-O2` |
| --- | --- | --- |
| Core harness | 18/18 exited 0 | 18/18 exited 0 |
| Staged core seam (rounds 1–2) | 43/43 ordinary cases exited 0 | 43/43 ordinary cases exited 0 |
| Planted seam control | Exited 90 | Exited 90 |
| Round 2 seam mutants | All five caught | All five caught |

The harness covers static membership, duplicate and ineligible ballots, persistence on re-voting, solo election and submit, current-term quorum, partial durable truncation, the matched-prefix reply, membership as of a snapshot point, a retained committed suffix, the last representable floor, and an oversized higher-term append before any write.

The `snapshot-floor-ack` trace checks that an acknowledgement of the snapshot floor leaves the snapshot in flight and keeps the retry to an empty heartbeat. An install response clears the record and normal batching resumes. The trace exited 2 at both levels before the fix and 0 at both levels after it.

The probe source in agent-commons was unavailable in this checkout. The harness reconstructs Duet's probes 1, 4 and 5 from `raft/reviews/core.md`. The additional cases cover the provable overwrite set and the wrong-point snapshot refusal. Each new case exited 0 with the fix at both levels.

| Harness case | Exit against the original core at both levels |
| --- | --- |
| Install unknown (probe 1) | 1 |
| Install proven overwrites | 1 |
| Leader stickiness (probe 4) | 1 |
| Submit replication (probe 5) | 6 |
| Snapshot data point | 2 |

For the stickiness follow-up, both new cases (`vote-from-known-leader`
and `vote-steps-down-leader`) exited 2 with the original guard and 0
with the revised guard at `-O0` and `-O2`. Each checks the durable term
and vote, the follower state, and the granted response in the new term.
The existing `leader-stickiness` case still passes at both levels and
covers refusal of a third-party ballot before the base timeout.

Compiler commit `9fab569036381c02683ecfc3f42877abb821b92e`.

```text
npkc     ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o  9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

## Compiler notes

**POSSIBLE FAULT at 9fab5690 — DEF-940** (compiler manager's ruling, 2026-12-12; new, LOW, fails closed). The compiler refuses `pass items` with `NITPICK-BORROW-001` after removal from a locally owned `List<int64>`. MEMORY_REFERENCE §1.1b says that the removed element moves into the temporary discarded by its statement. The list is still owned by the function and should return empty, making this program exit 0. The refusal occurs before either optimization level. The core shifts the remaining peer values and discards the last slot with `list_pop`.

```nitpick
mod:remove_direct;

func:empty_after_removal = List<int64>() never fails {
    List<int64>:items = raw list_init::<int64>(1i64);
    drop list_push(@items, 7i64);
    discard(raw list_remove(@items, 0i64));
    pass items;
};

func:main = int32(cstring[]:argv) {
    List<int64>:items = raw empty_after_removal();
    if (items.count != 0i64) { exit 1i32; }
    exit 0i32;
};

func:failsafe = int32(Error:e) {
    pick (e) {
        (HeapOom, HeapBadRequest, OutOfBounds, IntOverflow, WildLeak,
         StackExhausted, MachineFault, Unreachable, LimitViolated,
         DecreasesViolated) { exit 2i32; },
        (*) { exit 3i32; }
    }
    exit 3i32;
};
```

## Delivery record

Sol (OpenAI Codex, GPT-6) delivered queue line 73, **core part**, on 2026-12-12 in `raft/src/core/`. The delivery includes the snapshot retry fix, `raft_core.npk`, `core_harness.npk`, `run_harness.sh`, the upstream license, and these notes. The harness and independent seam suite passed at `-O0` and `-O2` on pin `9fab5690`.

Sol (OpenAI Codex, GPT-6) reverified queue line 73 on 2026-12-12 in
`raft/src/core/` using `bash raft/src/core/run_harness.sh`. At both `-O0`
and `-O2`, all 13 harness cases and all 43 independent seam cases exited
0, and the planted seam control exited 90. This verification changed
only these notes and surfaced no new possible compiler faults.

Sol (OpenAI GPT-6 Codex) delivered queue line 78, **core fix round**, on
2026-12-12 in `raft/src/core/`. The delivery includes the four core fixes,
five harness regressions, and the staged contract patches used by
`run_harness.sh`. Both optimization levels passed at pin `9fab5690`.
No new possible compiler faults surfaced.

Sol (OpenAI Codex, GPT-6) delivered queue line 79, **core: stickiness as
the C**, on 2026-12-12 in `raft/src/core/`. The delivery includes both
RequestVote exemptions, their harness cases, and removal of
`seam-contract.patch` and its detector. `bash raft/src/core/run_harness.sh`
exited 0 at pin `9fab5690`. At each of `-O0` and `-O2`, all 20 harness
cases and all 45 ordinary core seam cases passed, the seam control
exited 90, and the seam suite caught all nine mutants. No new possible
compiler faults surfaced.

Sol (OpenAI Codex, GPT-6) delivered queue line 108, **core: snapshot size
measure**, on 2026-12-12 in `raft/src/core/`. The checked-out
`node_on_snapshot_data` already counted the data plus eight bytes per
member of the snapshot's as-of configuration before calling the store.
The delivery adds `snapshot-size-boundary` to `core_harness.npk` and
`run_harness.sh`. The case verifies that a 129-byte snapshot against a
128-byte cap returns false, reports `Event.Log(10)`, clears the attempt,
and leaves the store and log uncompacted. A retry at exactly 128 bytes
saves and compacts, with the fourth member still in the live suffix.

`bash raft/src/core/run_harness.sh` exited 0 at pin `9fab5690`. At each of
`-O0` and `-O2`, all 21 harness cases and 45 ordinary core seam cases
passed, the seam control exited 90, and all nine seam mutants were
caught. The new harness case exited 2 at both levels when a staged guard
counted snapshot data alone. No new possible compiler faults surfaced.

### Line 115 — core + shell, the provable Overwritten

Sol (OpenAI Codex, GPT-6) delivered this line on 2026-12-12 in
`raft/src/core/` and `raft/src/node/`. The core emits one
`CommitMark` for each newly committed index, with that entry's own term.
Conflict truncation still repairs membership and logs the truncation.
It leaves the submit outcome pending.

R5's discard proofs travel in the result of `node_on_peer_with_snapshot`
because the amended `Effects` has no overwrite field. Each proof identifies
the discarded local entry by index and term. The original `node_on_peer`
signature remains available for callers that only consume ordinary
`Effects`. On a matching snapshot install, the core reads the committed
terms before dropping the compacted entries.

The Figure 8 harness drives S1 and S2 through real core handlers, with
scripted ballots, acknowledgements and S5's append. S1 loses index 2
locally in term 5 without emitting an outcome. S2 wins term 6 and commits
the original term-2 entry through its no-op. Both cores emit the term-2
mark at index 2. Repeating the heartbeat emits no second mark. A separate
case checks mixed-term commit marks on a matching snapshot install.

`bash raft/src/core/run_harness.sh` passed all 23 harness cases and 45
ordinary seam cases at both `-O0` and `-O2` at pin `9fab5690` with the
compiler and runtime digests above. The planted seam control exited 90
and all nine seam mutants were caught at both levels. The shared module
and core seam still had the previous effects shape in this checkout.
The runners apply `common-contract.patch` only to a staged copy of the
pre-amendment common module. The core runner also adapts the staged core
seam and its R5 mutant edits with `seam-commit-marks.patch`. Direct
production builds require the amended common declaration.

In a temporary build, substituting the node's current term for the
committed entry's term made Figure 8 exit 6 at both levels.

No new possible compiler faults surfaced.
