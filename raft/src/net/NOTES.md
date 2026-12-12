# Raft simulator network

`raft_net.npk` implements the tick-paced network task in INTERFACES.md
§6. Each directed link stages its arrivals in order. At Tick the task
walks the links by (from, to), draws loss, delay and duplication from
one RNG, and schedules survivors relative to the previous virtual time.
It then advances the clock, sorts due packets by (due, from, to, queue
order), and optionally shuffles that list with the same RNG. The task
finishes all peer delivery attempts before it starts the never-drop
Tick broadcast.

The scheduled queue's byte cap counts the envelope IDs, fixed fields
and the actual buffer lengths. Each duplicate uses the same due time
and consumes its own space. A packet larger than the whole cap is
dropped. Oldest-first eviction admits packets that can fit. A decrease
of the cap also evicts oldest packets immediately. The staging batch
holds admitted arrivals until sorted draws are possible. The scheduled
queue has a hard byte cap and the staging batch has no separate cap in
§6. Its size depends on the barrier workload.

A one-way LinkDown rejects arrivals while the link is down and pauses
delivery of packets already in flight until LinkUp. SetFaults applies to
the pending batch's draws at the next Tick. Due times already drawn
stay fixed. DropPeer purges both directions, including pending arrivals,
and skips that mailbox in later broadcasts. ChannelClosed establishes
that the destination is gone, so every incoming link to that mailbox
is purged. The task counts losses internally.

## Mailbox quota

The precomputed opening quota in §6 is blocked by the pinned interface.
CONCURRENCY_REFERENCE §6.2 lists send, receive and close as the channel
operations and explicitly records the removal of `len()`.
`net_run` receives opaque endpoints and `NetMsg.Tick` carries only
elapsed milliseconds. The barrier tells the driver what it queued and
has no means to pass that count to the network task.

The implementation attempts at most 64 zero-deadline peer sends per
mailbox per window. At the first full result it keeps that packet and
the rest for the destination queued for the next tick. On the pinned
single-executor setup, the harness observes 61 deliveries with three
pre-existing messages and zero deliveries with a full mailbox. In both
cases it checks the complete remaining delivery order on later ticks.
Among sends, only the Tick broadcast waits for room across a positive
deadline. Literal conformance requires a contract change to carry the opening
counts or a compiler operation to obtain them.

## Verification

From the repository root, run `bash raft/src/net/run_harness.sh`. The
runner compiles the module on its own, builds the endpoint harness
against the production common module with the pinned compiler and LLVM
20, and links both builds against the pinned runtime. All 12 ordinary
cases exited 0 at each optimization level. The planted shuffled-order
control exited 90 at both levels. The independent net seam suite is a
later queue line and is absent from this checkout.

The endpoint suite checks sender interleaving, deterministic loss,
duplication, delay and shuffle, directed partition and healing, the
six wire sizes at and one byte below their limits, independent per-link
queues, oldest-first eviction, a near-limit snapshot alongside a batch,
runtime changes to fault settings, partial and full mailboxes,
never-drop Tick retry, DropPeer, a closed destination and inbox drainage.

Compiler commit `9fab569036381c02683ecfc3f42877abb821b92e`.

```text
npkc     ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o  9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

## Compiler notes

**POSSIBLE FAULT at 9fab5690.** Moving one owning List element from
a local owner prevents reading a different element afterwards.
MEMORY_REFERENCE §1.1b describes an indexed element as a moveable
place that is vacant after a move. §1.1c also describes D-065 in terms
of invalidating the root binding. The compiler applies the latter
reading here and refuses the second index with `NITPICK-MOVE-001`,
before IR generation. With element vacancy alone this should compile
and read the untouched second buffer's length. The transport changes
a slot's queue membership in place, so it can keep the envelope in
the same slot.

```nitpick
mod:list_move;
func:read_other = int64(move List<buffer>:items) never fails {
    discard(move(items[0i64]));
    pass items[1i64].len;
};
```

## Delivery record

Sol (OpenAI Codex, GPT-6) delivered queue line 94, **net part**, on
2026-12-12 in `raft/src/net/` with `raft_net.npk`, `net_harness.npk`,
`run_harness.sh` and these notes. The harness passed at `-O0` and
`-O2` at pin `9fab5690`. The mailbox quota deviation is recorded above.
