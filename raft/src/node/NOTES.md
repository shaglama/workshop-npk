# Raft node shell and supervisor

Each generation takes one guarded store image, copies out the restore point and bytes, and gives the image to `node_new`. It sends `Up` and `Restore` before reading the mailbox. Only the image read and individual synchronous core calls hold the guard. Every life gets a fresh pending table and a configuration copied by `config_clone`.

## Delivery decisions

- Generation numbers start at 0. The supervisor joins each crashed generation before starting its successor. A clean Down ends respawning. The supervisor continues draining the life channel until the driver closes it.
- The supervisor uses `drop` on a thin error handler that awaits `node_incarnation`. Direct callers receive relayed errors. In supervised runs the wrapper takes a contract defect to the failsafe with the original error identity. Waiting for the implicit join to relay a child error would leave the supervisor waiting for a Down that never comes.
- One snapshot reply channel lives for the incarnation. §5 serializes requests. Each send attempt puts that endpoint in a fresh copy of the request. Timeouts leave the request pending. If the state-machine channel closes before receiving the request, the shell answers false and ends cleanly.
- Each advisory gets one zero-deadline attempt. The drop count stays local to the incarnation since §5 exposes no counter endpoint. As in the stub, `Event.Log(1)` reports OverLimit and an ending tick drains its effects and closes the barrier with Down on self-removal.

## Verification

Run `raft/src/node/run_harness.sh` from the repository root. The runner stages builds under this part, uses `pin/npkc`, `pin/lib` and `pin/npkrt.o`, and links with `ld.lld-20`. It runs `llc-20 -O0` for the first level and `opt-20 -O2` followed by `llc-20 -O2` for the second.

The first five checks used the delivered common, store and log with the unchanged `raft/stub-build/src/core/raft_core.npk` per line 79. The runner selects the production core automatically when present. The other checks use `fixture/raft_core.npk`, a test double that emits scripted effects and calls the real store. The declaration stub cannot exercise those paths. The production core and `raft/tests/seams/node/` were absent from this copy, so the real-core rerun and independent node seam suite remain unverified.

On 2026-12-12 the runner exited 0 at compiler commit `9fab569036381c02683ecfc3f42877abb821b92e`. All 12 checks matched at each level.

| Check | -O0 exit | -O2 exit |
| --- | ---: | ---: |
| Closed mailbox drains queued tick and ends cleanly | 0 | 0 |
| Explicit crash and generation identity | 0 | 0 |
| Three restarts with a snapshot, suffix and write failure armed | 0 | 0 |
| Planted wrong restore term | 90 | 90 |
| Driver closes channels before join | 0 | 0 |
| Appended, committed, overwritten, OverLimit and ordered effects | 0 | 0 |
| Second write fails, first survives and pending client is forgotten | 0 | 0 |
| Self-removal drains advisories and final reply | 0 | 0 |
| Apply before request, delayed oversize refusal, save and restart | 0 | 0 |
| Snapshot write fails and next generation restores point zero | 0 | 0 |
| LogRange reaches failsafe while life is open | 202 | 202 |
| Full peer, state-machine and event channels across deadlines | 0 | 0 |

The last trace reads the durable term and vote while payload sends are blocked. It checks the payload copies after making room, then verifies advisory loss and the surviving TickAck. The snapshot trace separately acquires the guard while the shell waits for bytes.

SHA-256 digests for this run

```text
npkc     ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o  9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

## Compiler notes

**POSSIBLE FAULT at 9fab5690 — DEF-922, widened** (compiler manager's ruling, 2026-12-12: the payload enum is the cause, reached here through a struct field and a Channel's type argument; DEF-304 itself is not widened — its freeze rule is right and the false part is the provenance). A list element containing a channel of a payload enum encounters the writers' known removal refusal. With the following program in `take.npk`, `pin/npkc take.npk -o take.ll` exits 1 before either optimization level. It reports `NITPICK-BORROW-015` at the push and the call to remove, saying the list holds a pointer into itself. The only stored field is a copyable channel handle, and the removed value is discarded. Expected compilation and exit 0. The pending table copies the last slot's fields into the gap and uses `list_pop`.

```nitpick
mod:take;
enum:E = { V(int64); };
struct:Slot = { Channel<E, 3i32, 2i64>:reply; };
func:remove = NIL(List<Slot>->:s) never fails {
    discard(raw list_swap_remove(s, 0i64));
    pass NIL;
};
async func:main = int32(cstring[]:argv) {
    List<Slot>:s = raw list_init::<Slot>(1i64);
    Channel<E, 3i32, 2i64>:ch = channel() ?! Unreachable;
    for (int32:i in 0i32...2i32) {
        drop list_push(@s, Slot{reply:ch});
        drop remove(@s);
    }
    exit 0i32;
};
func:failsafe = int32(Error:e) {
    pick (e) {
        (ChannelClosed, StaleHandle, DeadlineExceeded, IntOverflow, HeapOom, HeapBadRequest, OutOfBounds, WildLeak,
         StackExhausted, MachineFault, Unreachable, DecreasesViolated,
         LimitViolated) { exit 1i32; },
        (*) { exit 1i32; }
    }
    exit 1i32;
};
```

**POSSIBLE FAULT at 9fab5690 — moving a struct after list removal (line 90).** Save as `spawn_list.npk` and run `pin/npkc spawn_list.npk -o spawn_list.ll`. The frontend exits 1 with `NITPICK-BORROW-004` at `move(s)` on line 8, before either optimization level. Expected compilation and exit 0. The list holds only integers, the removed element is discarded, and the task takes the owner through a `move` parameter (CONCURRENCY_REFERENCE §5.1). The harness builds the single-voter bootstrap directly.

```nitpick
mod:spawn_list;
struct:S = { List<int32>:xs; };
async func:consume = NIL(move S:s) { pass NIL; };
async func:main = int32(cstring[]:args) {
    S:s = S{ xs: raw list_init::<int32>(1i64) };
    drop list_push(@s.xs, 1i32);
    discard(raw list_swap_remove(@s.xs, 0i64));
    drop consume(move(s));
    exit 0i32;
};
func:failsafe = int32(Error:e) {
    pick (e) {
        (ChannelClosed, StaleHandle, DeadlineExceeded, IntOverflow, HeapOom,
         HeapBadRequest, OutOfBounds, WildLeak, StackExhausted, MachineFault,
         Unreachable, DecreasesViolated, LimitViolated) { exit 1i32; },
        (*) { exit 1i32; }
    }
    exit 1i32;
};
```

## Delivery record

Queue line 79, **node part**, delivered by Astra (OpenAI, GPT-6 Codex) on 2026-12-12 in `raft/src/node/`. The files are `raft_node.npk`, `node_harness.npk`, `fixture/raft_core.npk`, `run_harness.sh` and `NOTES.md`.

### Line 88 — node fix

Delivered by Astra (OpenAI, GPT-6 Codex) on 2026-12-12 in `raft/src/node/`, in the five files listed above.

(Historical — the pre-amendment drain order; superseded by the commit-mark drain.) `drain` resolves overwritten indexes first, then unknown and committed indexes. The first match removes the pending client. The state machine in the harness sets `SnapData.last_idx` from `SnapReq.last_idx`. The shell forwards the reply intact so the core can detect a mismatch.

Duet's probe 2 (core review, finding 2) now runs through the mailbox against the real core. A term-5 leader accepts index 2 after its election no-op. One term-7 AppendEntries replaces and commits index 2. The old drain failed this case with `BadReply` (exit 4) at both levels. The fixed drain answers only `Overwritten(2)`, and the following tick applies the replacement. The scripted fixture also checks that `Unknown(4)` reaches its client exactly once and that a reply for point 7 on a request for 8 is refused before a successful retry.

`bash raft/src/node/run_harness.sh` exited 0 at pin `9fab5690` with the SHA-256 digests above. All 13 checks passed at each of `-O0` and `-O2` (six real-core checks and seven fixture checks, including expected exits 90 and 202).

**Integration dependency.** This checkout's `raft_common` predates the §1 amendment. For that exact source digest the runner stages only the three missing declarations (`SubmitResp.Unknown`, `Effects.unknown`, `SnapData.last_idx`) in its temporary copy. Other versions pass through unchanged. Direct builds need the amended common module. The real core ran unchanged and still predates its separate R5 and snapshot validation fixes, so only the fixture exercised those two new inputs to the shell. No new compiler faults observed.

### Line 90 — node: OverLimit reply

Delivered by Astra (OpenAI, GPT-6 Codex) on 2026-12-12 in `raft/src/node/` (`raft_node.npk`, `node_harness.npk`, `run_harness.sh` and `NOTES.md`).

After releasing the store guard, the shell answers a failed oversize submit with `RefusedOverLimit` and propagates `OverLimit` to the existing `Event.Log(1)` handler. It discards the failed call's effects and keeps the incarnation running.

The real-core case sends nine bytes against an eight-byte limit. On receiving the log event it checks for an already queued refusal with a zero-deadline receive. The same leader then appends and commits index 2 immediately after the election no-op. The refused client receives no second reply. The fixture checks the same refusal while the failing handler fills every effects list. Both checks failed with `BadReply` (exit 4) before the fix at both levels.

At pin `9fab5690` with the SHA-256 digests above, `bash raft/src/node/run_harness.sh` passed 14/14 checks and the production node seam suite passed 9/9 at each of `-O0` and `-O2`, including expected control and failsafe exits. The seam runner used a temporary build directory under `raft/src/node/`. Both used the delivered common module unchanged. The bootstrap compiler refusal is recorded under Compiler notes.

### Line 115 — core + shell, the provable Overwritten

Sol (OpenAI Codex, GPT-6) delivered this line on 2026-12-12 in
`raft/src/core/` and `raft/src/node/`. The pending table records the
entry's term alongside its index and reply endpoint. A matching
commit mark answers Committed, a different term answers Overwritten,
and the ticket is then removed. A fresh Appended at an occupied index
answers the previous ticket Unknown before recording the new one.
The collision is reachable when a short conflict batch drops a longer
suffix and a later election and submit reuse one of its indexes.

R5 still answers a proved replacement on snapshot discard. The shell
checks the proof against the ticket's term because a ticket can survive
an earlier truncation and refer to a different entry at that index.
A discarded ticket without a proof receives Unknown.

`bash raft/src/node/run_harness.sh` passed all 18 checks at both `-O0`
and `-O2` at pin `9fab5690` with the compiler and runtime digests above.
The real-core cases cover an unanswered truncation followed by the
original entry's commit, different-term commitment at the same index,
index reuse, and both matching and detached tickets on snapshot discard.
The independent node seam suite passed all 12 checks at each level,
including control exit 90, and both crash-path mutants were caught.
The simulator's existing harness also passed all 22 checks, its
same-seed playback comparisons, and the runs with advisory sends
suppressed. Both regression suites used temporary build copies with
the shared declaration staged as described in the core notes.

The shell harness rejected three temporary mutants at both levels with
exit 4. They inverted the commit-term comparison, replied Overwritten
on index reuse, and applied a snapshot proof to any ticket at its index.

No new possible compiler faults surfaced.

### Line 117 — node: an expired reply endpoint must not stop the node

Sol (OpenAI Codex, GPT-6) delivered this line on 2026-12-12 in
`raft/src/node/raft_node.npk`, `raft/src/node/node_harness.npk`, and
`raft/src/node/run_harness.sh`.

`answer` treats `StaleHandle` like `ChannelClosed` for `Committed`,
`Overwritten`, and `Unknown`. The shell removes the resolved ticket and
continues draining the batch. Other send errors still propagate.

The real-core `reply-scope-ends-before-repair` case adapts Sol's review
probe. The client at index 2 leaves its reply channel's scope after an
unanswered truncation. The repair commits the original entry at index 2
and replaces the live client's entry at index 3. The live client receives
exactly one `Overwritten(3)`, and the node acknowledges the next tick and
shuts down cleanly. The case trapped with exit 208 (`StaleHandle`) on the
original shell and exited 0 after the fix at both `-O0` and `-O2`.

At pin `9fab5690`, `bash raft/src/node/run_harness.sh` passed all 19
checks at both levels. The independent `raft/tests/seams/node/check.sh
--mutants` suite, with its temporary build directory under `raft/src/node/`,
passed all 12 checks and rejected both crash-path mutants at each level.
No new possible compiler faults surfaced.
