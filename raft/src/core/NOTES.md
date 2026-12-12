# Raft core

The synchronous protocol handlers in `raft_core.npk` use the delivered common, store and log modules. The store writes complete before their dependent replies enter the effect list. The same replication path builds heartbeats, bounded batches and snapshot sends on election, submit, retry and tick.

I used §4 and its recorded cross-read settlements as the behavioral contract. I cross-read the upstream master pages for the server, peer representation, property accessors and C harnesses. The commit-addressed upstream pages for `e428eeb9` were unavailable in this checkout and through the web reader. The tests adapt selected C scenarios in the one-server fixture, with fake peers and captured effects. The single-voter case names the R6 no-op and the resulting index shift. [C server](https://github.com/willemt/raft/blob/master/src/raft_server.c) · [C peer](https://github.com/willemt/raft/blob/master/src/raft_node.c) · [C properties](https://github.com/willemt/raft/blob/master/src/raft_server_properties.c) · [C server tests](https://github.com/willemt/raft/blob/master/tests/test_server.c) · [C snapshot tests](https://github.com/willemt/raft/blob/master/tests/test_snapshotting.c) · [Raft paper](https://raft.github.io/raft.pdf)

## Contract decisions

- `Node.base_members` holds the membership at the log floor. Restart, install and conflict truncation replay on top of it. Snapshot requests and saves replay only through the requested point, including the flags set by applying through that point. The checkpoint adds one field to the concrete `Node` layout.
- The same `RefusedCfgBusy` value covers an in-flight voting change, a voting change during snapshot creation, and the R6 current-term commit gate. Demote keeps the peer available for replication and removes its vote immediately. Remove deactivates the peer on append and emits the removal notification when it applies. Leader submit rejects demotion of the last voter.
- Successful AppendEntries replies carry the last index matched by the RPC and the batch start, `prev_idx + 1`. Failure carries the local tail and `base + 1`, which supplies the floor hint for probe retries. Index successors saturate at the largest representable index for response and progress fields. An attempt to append past that index still traps through the log boundary.
- A single handler can truncate a pending index and commit its replacement. The seam expects the index in both effect lists. In §5 the pending reply for the old entry needs to resolve as overwritten when those effects overlap.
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

Run `bash raft/src/core/run_harness.sh` from the repository root. The runner stages Astra's independent seam program and runner unchanged under this part. It builds both programs with the pinned compiler and library, optimizes and lowers at the requested levels, links the pinned runtime, and runs each trace in a fresh process. Both optimization levels use LLVM 20.

| Program | `-O0` | `-O2` |
| --- | --- | --- |
| Core harness | 13/13 exited 0 | 13/13 exited 0 |
| Independent core seam (including round 2) | 43/43 ordinary cases exited 0 | 43/43 ordinary cases exited 0 |
| Independent planted control | Exited 90 | Exited 90 |

The harness covers static membership, duplicate and ineligible ballots, persistence on re-voting, solo election and submit, current-term quorum, partial durable truncation, the matched-prefix reply, membership as of a snapshot point, a retained committed suffix, the last representable floor, and an oversized higher-term append before any write.

The `snapshot-floor-ack` trace checks that an acknowledgement of the snapshot floor leaves the snapshot in flight and keeps the retry to an empty heartbeat. An install response clears the record and normal batching resumes. The trace exited 2 at both levels before the fix and 0 at both levels after it.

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
