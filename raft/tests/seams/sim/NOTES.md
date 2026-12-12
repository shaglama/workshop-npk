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

## Round 2 — truncated then committed

`check.py` runs `cluster.npk` case `8` with five real voting nodes,
the real network and the §7 simulator. The script uses seed 3435,
10 ms ticks, a 100 ms base election timeout and 40 ms heartbeats.
Only directed link changes and one crash disturb delivery. All
elections, ballots, appends and client replies come from the tasks.

| Tick | Evidence |
|---|---|
| 30–37 | After an isolated first election, S1 wins term 2. R6 puts its no-op at index 1 everywhere. S1 accepts Normal ID 42 (E) at index 2. S2 alone receives and acknowledges E. |
| 46–65 | S3 and S4 elect S5 with its self-vote. Its term-3 no-op stays at index 2 on S5 alone. A term-4 ballot unseats S5 without electing a leader. |
| 80–86 | S5 wins term 5. S1 rejects the first probe, then accepts the term-3 and term-5 no-ops at indexes 2 and 3 with leader commit still 1. S5 crashes after tick 86 and its replacement stays isolated. |
| 98–102 | S2 wins term 6 with S3 and S4. Both acknowledge E and the term-6 no-op through index 3. S2 applies both. |
| 106–108 | S1 rejects the probe for index 2, term 2 with a three-entry log. S2 sends E and its no-op with leader commit 3. S1 applies both. |

**First run, early Overwritten control.** This copy already contained
line 115 and had no earlier revision available. In a temporary build
`restore_early_overwrite` reinstates the prior conflict path. The core
lists the indexes it actually truncates and the shell resolves their
pending tickets as Overwritten before processing commit marks. The
simulator and its verdict are unchanged. At both levels S1 answered
`Overwritten(2)` at the term-5 truncation, before the crash. E later
committed and the simulator rejected the run with code 7 (exit 7).

**Fixed core and shell.** At both levels the ticket stayed open
through truncation and the crash. S1 answered `Committed(2)` after
receiving the committed suffix in term 6. Both runs exited 0.
Excluding the final reply, all four traces matched, including
deliveries, leader claims, applies and joined store images. S1–S4
ended with entry terms [2, 2, 6] and S5 with [2, 3, 5]. The
uninstrumented fixed run also finished 115 ticks with 13 applies.

The declaration stub has no script adapter. For `--stub` the runner
parenthesizes `(raw list_remove(@fx.committed, 0i64)).idx` in its
temporary node copy when needed. Without the parentheses the amended
stub selects `.idx` on `Result<CommitMark>` (TYPE-019 at line 212).
This follows the pin's operator precedence. No new compiler fault
surfaced.

## Round 3 — Figure 8(c), (e) and (d)

Cases `e` and `d` share the five-voter setup, seed and timing of
case `8`. Both set `max_batch` to 1 so a retry can carry E alone.
R6 supplies the common first entry in term 2, S5's competing entry
in term 3, and each new leader's entry at index 3. Directed link
changes keep S1's original incarnation and client ticket alive.

| Tick | Checked evidence |
|---|---|
| 30–46 | S1 wins term 2. S2 acknowledges E (Normal ID 42, term 2, index 2). S5 wins term 3 with S3 and S4. |
| 62–65 | S3 and S4 elect S1 in term 4. Both reject its initial no-op probe because they lack E. Each receives E alone on retry. The script then cuts both outbound links. |
| 66–68 | Both acknowledgements reach S1. Its match indexes for S3 and S4 are 2, its commit index is 1 and its sole ticket remains pending. S1 and those two voters form a fresh majority even without counting S2's earlier copy. |
| 70–71, case `e` | The released term-4 no-op reaches a quorum at index 3. S1 advances commit to 3 and the client receives `Committed(2)`. All five logs end with terms [2, 2, 4]. |
| 76–85, case `d` | S5 campaigns with last term 3 and wins term 5 with S3 and S4. S1 accepts S5's replacement at index 2 on tick 80. The ticket stays pending through tick 84. S1 learns commit 3 on tick 85 and answers `Overwritten(2)`. All five logs end with terms [2, 3, 5]. |

In a private build copy, `check.py` runs the simulator's
`observe.sh` to supply code 7 with ordered commit evidence.
The seam samples S1 just before each TickAck, checks the actual
replies and delivered packets, and compares every node's applied
history and final durable entries with the branch's expected log.
Both branches completed 115 ticks and 15 applies at both levels.

For a negative control I removed the current-term condition in
`advance_commit` in a temporary copy, leaving `point > n.commit_idx`.
Case `e` still ended with the correct log, but at both levels the
seam rejected tick 66 with commit 2 and zero pending tickets.
The old entry had been committed by count alone.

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

Astra (OpenAI Codex, GPT-6), 2026-12-12. Queue line 114,
**seam tests: sim, round 2 (Figure 8)**, delivered in
`raft/tests/seams/sim/` (`cluster.npk`, `check.py` and these notes).
Both commands above exited 0 at pin `9fab5690` with the hashes above,
including the expected control exits and documented stub gaps at
`-O0` and `-O2`.

Astra (OpenAI Codex, GPT-6), 2026-12-12. Queue line 119,
**seam tests: sim, round 3 — a paper-faithful Figure 8**, delivered
in `raft/tests/seams/sim/` (`cluster.npk`, `check.py` and these notes).
Both commands above exited 0 at pin `9fab5690` with the hashes above.
The retained round-2 regression and both new branches passed at
`-O0` and `-O2`. The stub gaps were unchanged. No new compiler
faults observed.
