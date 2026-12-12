# Raft simulator seam tests

Run from the repo root.

```sh
raft/tests/seams/sim/check.py
raft/tests/seams/sim/check.py --stub
```

Both commands build and run with the pinned Nitpick toolchain
(`9fab5690`) at `-O0` and `-O2`, with LLVM 20 and the pinned
`lib` and `npkrt.o`. The runner makes and removes a build
directory inside this part's folder.

| File | SHA-256 |
|---|---|
| `pin/npkc` | `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd` |
| `pin/npkrt.o` | `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13` |

## Checker

`checker.npk` drives `sm_run` through the §7 channels. Each
negative case requires exactly one CheckMsg and checks its
sender, incoming index, and incoming term.

| Key | Input or assertion | Contract result |
|---|---|---|
| `v` | Two matching logs with a no-op and a demotion between Normal IDs 40 and 41 | No check |
| `g` | First apply is index 2 | Code 1 |
| `d` | Apply index 1 twice on the same node | Code 1 |
| `t` | Node 2 records an entry first, then node 1 applies the same ID in a different term | Code 2 from node 1 |
| `i` | Apply the same index and term with a different Normal ID on node 2 | Code 2 from node 2 |
| `e`, `l` | Apply ID 40, then a no-op, then Normal ID 40 or 39 on the same node | Code 3 |
| `r` | Request a snapshot at index 2 after index 4, rewind node 2 with those bytes, and replay indices 3 and 4 | Reply for index 2 with state, no check |
| `C` | **Planted failing check**. Run the skipped-index input and test the false claim that its verified code 1 equals 2 | Exit 90 |

At both levels all eight ordinary cases exit 0 against production
and the control exits 90. The declaration stub builds the checker
with a temporary declaration for §1's later `Malformed` error.
It passes `v`, `g`, and `d`, and the control exits 90. The
four code 2 and code 3 cases report missing checks (101) and
the snapshot case reports the stub's empty reply (104).

## Tick barrier and teardown

The fixture hands the first node's outbound packet back to the
second node as a gate. Until the gate arrives, node 2 cannot
finish the tick. On every tick it persists and sends an apply
and sends a peer effect before its event. On tick 1 it reports
`Down(true)` in place of an ack. On ticks 2 and 3 it acks,
so the next incarnation is included in the barrier again. The
trace checks that both nodes' outbound effects reached the net's
FIFO and that the driver consumed both settlements before the
next tick. The two scripted link actions follow the first
barrier and retain their input order ahead of tick 2. The
report accounts for three settled ticks and three applies.

The same trace checks that both mailboxes close before either
life channel, followed by state-machine inbox, net inbox,
events, and checks. Both supervisors require closed events
when sending their final Down and write distinct terms (71
and 72) as their last durable actions. The trace requires both
supervisors, the net, and the state machine to reach their
returns before the first final image, and checks both terms
in the images. This passes at both levels.

Two one-change mutants were built and run in temporary copies
at both levels. Changing the settle loop from `left > 0` to
`left > 1` fails the fixture with exit 212 (OutOfBounds before
the delayed node supplies its state). Swapping the state-machine
and net closes returns a report but fails the trace check with
close sequence `1 1 2 2 4 3 5 6`.

## Determinism

The uninstrumented sim passes a single-voter `run_cluster`
smoke run and both scripted runs at both levels. The fixed
three-node script gives the majority time to submit and take a
snapshot while node 3 is partitioned, then heals it, submits
again, and restarts node 3. The loss, duplication, delay and
reorder settings are identical for both seeds.

Each seed runs twice per optimization level. The suite
byte-compares the ordered successful deliveries (virtual
time, endpoints, message kind, fields, and payloads), the
three complete joined store images, and the report. The
reports also match the uninstrumented runs. The other seed
must produce a different delivery stream. The counts and
hashes below are run results, rather than fixed oracles.

| Seed | Successful deliveries per run | SHA-256 of full trace |
|---|---:|---|
| 419 | 333 | `ac9d773651a66825e15b77470be667633184f7f508c44d979fe378f082c7bb39` |
| 813 | 302 | `765ec6c81edb4d61e7fb48ef21d61a692a2f9d3d457d17b5e2364e2f57077e8f` |

## Contract observations

- §7 promises a command script, a delivery trace and final
  store images. Its declarations expose only `run_cluster` and
  a four-field report. The scripted tests use the delivered
  `run_script` adapter, which is absent from the declaration
  stub. The runner observes successful sends and final image
  reads in temporary copies with synchronous trace writes.
  The ordering fixture also observes consumed acks and closes
  at their call sites. The observation points are checked
  for a unique match before the build.
- §7 describes the meaning of snapshot state without assigning
  its byte format. The checker uses the reply as opaque state
  in Restore and checks its point and the subsequent applies.

## Compiler notes

**POSSIBLE FAULT** at `9fab5690`. When the parent fails
while a spawned child is waiting on a channel, the following
program traps MachineFault (exit 217) at both levels. The
original occurrence was an early return on the stub's empty
snapshot reply. In the suite the parent records the failed
assertion, closes the inbox, and then joins. Ruled by the compiler manager (2026-12-12): DEF-945, new, HIGH — a MachineFault in safe code, in main itself; the trigger is the child's recv loop and its error branches together. The workaround in this suite (record the failure, close the inbox, then join) is the road.

CONCURRENCY §2.2 specifies a bounded scope-exit join. If the
child winds up, the parent's own error should win (exit 42).
If the join's deadline fires, the specified trap is
DeadlineExceeded (exit 207). The reproducer has one channel
and the first handoff makes the child's wait reachable
before the parent fails. Build it as `join_repro.npk` with
the same pin, library, runtime and flags as the suite.

```nitpick
mod:join_repro;
error:Stopped;

async func:child = NIL(Channel<int64, 2i32, 0i64>:ch) {
    Duration:d = raw duration_ms(60000i64);
    relay await ch.send(1i64, d);
    while (true) unbounded {
        Result<int64>:r = await ch.recv(d);
        if (r.is_error) {
            if (r.err == ChannelClosed) { pass NIL; }
            if (r.err != DeadlineExceeded) { fail r.err; }
        }
    }
    pass NIL;
};

async func:parent = NIL() {
    Channel<int64, 2i32, 0i64>:ch = channel() ?! Unreachable;
    drop child(ch);
    discard(relay await ch.recv(raw duration_ms(2000i64)));
    fail Stopped;
};

async func:main = int32(cstring[]:_args) {
    Result<NIL>:r = await parent();
    if (r.is_error) {
        if (r.err == Stopped) { exit 42i32; }
    }
    exit 1i32;
};

func:failsafe = int32(Error:e) {
    pick (e) {
        (MachineFault) { exit 217i32; },
        (DeadlineExceeded) { exit 207i32; },
        (Stopped, ChannelClosed, StaleHandle, IntOverflow, DivByZero, DivOverflow,
         OutOfBounds, HeapOom, HeapBadRequest, WildLeak, StackExhausted, Unreachable,
         DecreasesViolated, LimitViolated) { exit 229i32; },
        (*) { exit 230i32; }
    }
    exit 230i32;
};
```

## Delivery record

Sol (OpenAI Codex, GPT-6), 2026-12-12. Queue line 101,
**seam tests: sim**, delivered in `raft/tests/seams/sim/`.
Production suite and declaration-stub checker run passed as
tabled at `-O0` and `-O2` at pin `9fab5690`.
