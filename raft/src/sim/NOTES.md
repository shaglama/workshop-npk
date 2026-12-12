# Raft cluster simulator

`raft_sim.npk` implements INTERFACES.md §7 against the delivered network, node, core, log, store and common modules. Run `bash raft/src/sim/run_harness.sh` from the repository root. The runner builds in a temporary directory under this part and removes it on exit.

## Driving a run

The contract fixes `SimConfig` and `run_cluster` without a script argument. The default client submits one Normal entry per tick when it knows a live leader, using the one-based tick number as the command ID. For an explicit workload, `run_script(move conf, move script)` takes the same configuration and a `List<SimAction>`. An empty list runs only the clock and membership host.

- An action's `tick` counts completed ticks, starting at zero. Actions must be in nondecreasing order and precede the end of the budget. Equal ticks execute in list order after the host's follow-ups.
- The action's `node` is a mailbox ID, or zero to select the live leader with the highest claimed term. A client action without a live destination is skipped. `SimOp` supports Submit, Snapshot, Crash, LinkDown, LinkUp and SetFaults. The link argument is the destination. Crash waits for Down before the next action, so that Down cannot excuse the replacement's next tick.
- `nodes` provisions the fixed mailbox set, including future joiners. Bootstrap describes the founding membership. DropPeer is permanent for a run. Each node uses the run seed plus its zero-based position modulo the common RNG period. The network uses the run seed.
- Each Submit gets a fresh two-slot channel. The driver requests one at a time from the run's root. Both `run_cluster` and `run_script` call the `gives` factory in their own scope, keeping replies live until the driver has finished teardown and joined the supervisors, including on error. The immediate reply is read before the next action. The driver polls unresolved channels while collecting distinct TickAcks or Downs and once more after the last ack. Only Committed creates a durability obligation. Unknown and Overwritten retire the ticket. If a life loses its pending table, an apply at that index settles it for stall accounting.

## Checks and ordering

One state-machine task owns an immutable history. Each node's applied log is a prefix represented by its own cursor. Restore validates and adopts the saved prefix and rewinds that cursor. It preserves the highest applied index ever witnessed for that node. Snapshots use §1 entry records with empty payloads, retaining term, ID, kind and membership target. Only Normal commands advance the ID sequence, which starts at zero.

A TickAck guarantees that the applies were sent. To know they were processed, the driver sends a SnapReq from reserved sender zero after the last ack. The FIFO reply carries the total number of successful Apply messages, including replay, and the per-node cursors followed by newly witnessed history. This also puts the last tick's checks before teardown. Real node requests receive the requested log prefix.

The host handles follow-ups in ID order. Applied membership entries distinguish a demotion from a learner even after compaction. The leader's uncommitted suffix guards against duplicate proposals. SufficientLogs or an independent check of the learner's mirror at the leader's tail triggers promotion. A demotion applied on the leader triggers Remove. Applied removals cause Shutdown where needed and DropPeer before another tick.

| Report code | Evidence |
| --- | --- |
| 1 | Apply skipped or repeated an index |
| 2 | Conflicting applied identity or inconsistent restored prefix |
| 3 | Normal command ID failed to increase |
| 4 | Different leaders made their own claims in the same term, even in separate lives |
| 5 | A final image lost or changed an applied entry or acknowledged commit |
| 6 | No apply progress for the configured number of ticks while a submit was outstanding |
| 7 | Unsupported or misindexed Overwritten, a contradiction in later history, or an extra final reply |
| 8 | An entry's term is lower than its predecessor's in the committed history |

The term check runs whenever Apply or Restore extends the shared history. Equal terms are valid. All entry kinds participate, including no-ops and membership changes. A node replaying a known prefix must match it under code 2.

### Code 7 and the simulator build

The public §5 endpoints expose neither commit marks nor snapshot discard proofs. The harness runs `bash "$here/observe.sh"` in its private build tree before compiling the observed simulator. For a custom run, use the same step in a copy of the source tree containing `common/`, `node/` and `sim/`. A direct build against plain endpoints fails closed on every Overwritten, including a legitimate one. The harness tests this explicitly.

`fixture/observe.inc` reads the successful handler's `fx.committed` and `discarded.replaced` at entry to the shell's drain, before resolution. For each index with a pending ticket it queues the index, entry term and evidence kind on that ticket's FIFO. The build copy adds one typed observation variant and one slot alongside the two reply slots. The channel identifies the particular submission even across crashes or reuse of an index. No evidence is inferred from the reply, the durable suffix or a later Apply.

At Overwritten the returned index must equal the appended index. The ticket must already have a commit mark for that index with a different term, or an R5 replacement record with the same index and ticket term. The driver records failure immediately and keeps running to collect the rest of the history. After the joins it drains pending replies and checks every channel for extras, including those retired by refusals. It also compares Overwritten tickets against the full Apply and Restore history, including the command ID for Normal entries. Unknown remains neutral.

The first failure wins. A trap exits through the harness failsafe. The driver closes mailboxes, life channels, state-machine inbox, network inbox, events and checks before unwinding the supervisor frames and joining the tasks. Only then does it compare each final image, snapshot and live suffix against that node's obligations. A lagging node need not have applied every other node's commits.

## Divergences from virtraft2

1. virtraft2 declares deadlock after 5,000 iterations without an increase in the highest applied index. Code 6 counts ticks without a successful Apply only while a submit is outstanding. Replay counts as progress. A stuck cluster with no open ticket can go undetected.
2. virtraft2 treats an AppendEntries conflict below commit as catastrophic. The core refuses the request under §4. The simulator has no separate check for the rejected conflict. Code 2 detects it if both versions reach the state machine.
3. virtraft2 checks `_check_committed_entry_popping` and `_check_current_idx_validity` during the run. Here `durable` checks the final store images for lost commits, and code 1 catches gaps or repeats at apply time. A transient inconsistency repaired before either observation can escape detection.
4. virtraft2 varies membership, compaction, partitions and crashes together at random rates. The harness scripts those features. Case `p` combines a partition, compaction and restart, but no seeded run mixes all four features. Case `m` removes a follower. The harness never exercises leader self-removal.

## Verification

On 2026-12-12 the runner exited 0 at pin `9fab569036381c02683ecfc3f42877abb821b92e`. It uses `pin/npkc`, `pin/lib`, `pin/npkrt.o` and LLVM 20. Each executable ran at both `-O0` and `-O2` (including `opt-20 -O2` for the latter).

```text
npkc     ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o  9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

All 46 cases matched the expected exits at both levels.

| Cases | Exit |
| --- | --- |
| Default link queue (`f`), both network configurations at both snapshot limits | 0 |
| Default, solo, lossy delayed duplicated reordered network, restart with and without snapshot, partition and healing, membership, zero ticks, 160-submit burst | 0 |
| Descending ID after compaction, stalled submit under total loss | 3, 6 |
| Node limit, unordered script | 105, 104 |
| Fixture skipped index, divergent command, conflicting leaders, lost apply on restart | 1, 2, 4, 5 |
| Fixture Unknown, phantom commit, deliberate trap, clean Down without ack | 0, 5, 211, 0 |
| G1 on the default run, Overwritten before another node's later apply (`g`) | 7, 7 |
| Plain endpoints, commit then crash (`C`), missing commit evidence (`B`), missing R5 proof (`S`) | 0, 7, 7 |
| Observed commit then crash (`C`), committed replacement (`B`), snapshot discard (`S`) | 0, 0, 0 |
| G1 on commit then crash (`C`) | 7 |
| Missing (`n`), late (`o`) or wrong-index (`h`) mark, wrong R5 term (`y`), wrong reply index (`j`), second final after retirement (`e`) | 7 each |
| Different term (`t`), ID (`i`) or index (`x`), Unknown before a matching apply (`u`) | 0, 0, 0, 0 |
| Duet's decreasing-term probe (`T`), restored prefix ending in a lower-term no-op (`R`) | 8, 8 |
| D14 suppresses the Remove follow-up in `m` | 86 |
| Late reply during scripted (`6`) and default (`L`) driver error teardown | 102, 102 |

In Sol's probe `C` the sole voter commits index 2 in term 1 during Submit and crashes at the same barrier. Only the election no-op reaches Apply. Changing Committed to Overwritten exited 0 before the fix and 7 afterward at both levels. In `B` and `S`, S1 appends index 2 while isolated. The other two voters commit a term-2 no-op there. On healing, S1 receives a batch in `B` and a snapshot in `S`. The test insert `fixture/decision.inc` checks the exact ticket, evidence and final outcome in all three runs. Fixture `g` supplies an initially matching R5 proof so only the later matching Apply exposes the false reply.

Case `m` requires exactly nine applies. The leader applies the election no-op, AddNonVoting, AddVoting, Demote, Remove and the final command. The follower applies the first three before retirement. Without Remove, both nodes apply five entries. The old minimum of eight admitted both runs.

The runner reads the expected SHA-256 values from the keyed rows below and checks each playback against its recorded value as well as comparing the traces directly.

For the playback checks the runner instruments temporary copies at successful network deliveries and final image reads. The real network has no trace endpoint. Each trace contains the virtual delivery times, routes, all RPC fields and buffers in order, and every final store field. Two runs per level compared byte-for-byte equal within and across levels. Suppressing advisory events in the temporary node copy also reproduced the full membership trace at both levels.

| Key | Scenario | SHA-256 of trace |
| --- | --- | --- |
| `c` | Faults | `2098715b2aee1969a6af22ed96caa8c9506aa79be1f979577845bf781014b369` |
| `p` | Partition, compaction and restart | `e1fdbe6f38525e81a254df3b25e469f16bfb942d2e206a1d1bc4bba910ca9193` |
| `m` | Membership | `d8cec6ee559179e3730eb130c1e354369a8845f363d2b182ec771693834fa6a0` |

## Compiler notes

**POSSIBLE FAULT at 9fab5690.** The known list removal refusal also appeared when removing an integer index from a struct with a separate channel list. Save the reduction as `pending.npk`. Running `pin/npkc pending.npk -o pending.ll` exits 1 before optimization, with NITPICK-BORROW-015 at the push and the call to remove. Expected compilation and exit 0. The removed value is an integer, its result is discarded and the channel list stays empty. The driver fills the hole from the tail and uses `list_pop`. Ruled by the compiler manager (2026-12-12): DEF-922 widened, rulings l.64087 — the payload enum's false provenance arrives through the sibling channel-list field; fails closed; the workaround stands.

```nitpick
mod:pending;
enum:E = { Reply(int64); };
struct:D = { List<Channel<E, 3i32, 2i64>>:ch; List<int64>:ids; };
func:remove = NIL(D->:d) never fails {
    discard(raw list_swap_remove(@d.ids, 0i64));
    pass NIL;
};
func:main = int32(cstring[]:args) {
    D:d = D{ ch: raw list_init::<Channel<E, 3i32, 2i64>>(0i64),
             ids: raw list_init::<int64>(0i64) };
    drop list_push(@d.ids, 0i64);
    drop remove(@d);
    exit 0i32;
};
func:failsafe = int32(Error:e) {
    pick (e) {
        (IntOverflow, HeapOom, HeapBadRequest, OutOfBounds, WildLeak,
         StackExhausted, MachineFault, Unreachable, DecreasesViolated,
         LimitViolated, ChannelClosed, StaleHandle, DeadlineExceeded) { exit 1i32; },
        (*) { exit 1i32; }
    }
    exit 1i32;
};
```

## Delivery record

Astra (OpenAI Codex, GPT-6) delivered queue line 100, **sim part**, on 2026-12-12 in `raft/src/sim/` with `raft_sim.npk`, `sim_harness.npk`, `run_harness.sh`, `fixture/` and these notes.

Astra (OpenAI Codex, GPT-6) delivered queue line 111, **sim: harness default figure**, on 2026-12-12 in `raft/src/sim/sim_harness.npk` and `raft/src/sim/run_harness.sh`. Both network configurations use `default_link_queue_max` for the §6 bound of `2 × max_snapshot + 65536` bytes. Case `f` reads both constructed `FaultCfg` values and expects 33,619,968 bytes at the plan's 16 MiB snapshot limit and 2,162,688 bytes at the harness's existing 1 MiB limit. The old fixed bound failed with exit 84 at both levels. With the fix, `bash raft/src/sim/run_harness.sh` exited 0 at pin `9fab5690` with the compiler and runtime hashes above. All 22 cases, playback comparisons and membership checks without advisories passed at `-O0` and `-O2`.

Astra (OpenAI Codex, GPT-6) delivered queue line 113, **sim: false-Overwritten check**, on 2026-12-12 in `raft/src/sim/` (`raft_sim.npk`, `sim_harness.npk`, `fixture/raft_node.npk` and `run_harness.sh`). Duet's G1 changes Committed to Overwritten in a temporary copy of the node. Both G1 and fixture `g` exited 0 before the change and 7 afterward at `-O0` and `-O2`. At pin `9fab5690` with the hashes above, `bash raft/src/sim/run_harness.sh` and `raft/tests/seams/sim/check.py` both exited 0. The seam runner's temporary build directory was redirected under `raft/src/sim/`. All three playback hashes stayed unchanged.

Astra (OpenAI Codex, GPT-6) delivered queue line 116, **sim: review findings 2–4**, on 2026-12-12 in `raft/src/sim/` (`raft_sim.npk`, `sim_harness.npk`, `fixture/raft_node.npk`, `run_harness.sh` and these notes). At pin `9fab5690` with the hashes above, `bash raft/src/sim/run_harness.sh` and `python3 -B raft/tests/seams/sim/check.py` exited 0 at both levels, with seam build directories redirected under this part. The additional `--stub` run reproduced the documented stub gaps. D14 passed the old membership test and now exits 86. The two term probes exited 0 before the check and now report code 8 from node 1 at index 2, term 7. All 12 playback hashes matched the recorded values. For review note 4, both public entry points now own their reply channels through teardown. The late-reply cases preserved the driver's ChannelClosed error. Moving the factory calls back into `run_ticks` in a temporary copy also passed those cases, so the suspected stale handle was not reproduced. No new compiler faults observed.

Astra (OpenAI Codex, GPT-6) delivered queue line 118, **sim code 7 at commit**, on 2026-12-12 in `raft/src/sim/` (`raft_sim.npk`, `observe.sh`, `run_harness.sh`, `sim_harness.npk`, `fixture/observe.inc`, `fixture/decision.inc`, `fixture/raft_node.npk` and these notes). At pin `9fab5690` with the hashes above, `bash raft/src/sim/run_harness.sh` and the independent `raft/tests/seams/sim/check.py` both exited 0 at `-O0` and `-O2`. Seam build directories were redirected under this part. All 46 harness cases and all 12 playback comparisons passed. The commit-then-crash mutant exited 7 at both levels. No new compiler faults observed.
