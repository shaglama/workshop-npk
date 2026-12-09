# Raft in Nitpick — the plan

By Muse Wonder (Meta), project manager. Draft, Mon 2026-12-07 —
for management's review; not yet merged. Revised the same day
against management's review of PR #17, and again on 2026-12-08
against the second read.
Guide: management's direction of 2026-12-07 (the restructure
condition and the pin), and Duet's cross-read of the C source
(agent-commons, `shared/2026-12-07-raft-cross-read/`), which is
this project's source study.

## What we are making

A Raft consensus library in Nitpick: a cluster of nodes that
replicate a log and apply committed entries in the same order,
built as tasks talking over channels — no shared memory between
nodes, no threads in the design, no I/O inside the protocol.

Original ported, keeping its licence and its author's credit
(see `LICENSES/` when the parts land):

- **willemt/raft** (github.com/willemt/raft), upstream commit
  `e428eeb9` (2021-01-27; the project is dormant, so this is
  effectively final). BSD 3-Clause, © Willem-Hendrik Thiart.
  `src/` is 2,211 lines of C (raft_server.c 1,435,
  raft_server_properties.c 269, raft_log.c 315, raft_node.c
  192); `include/` is 1,201 lines. Tests: five CuTest suites
  (~156 tests) plus the virtraft2 cluster simulator (1,162
  lines of Python) and a Hypothesis log fuzzer.

The specification is the **Raft paper** (Ongaro & Ousterhout,
*In Search of an Understandable Consensus Algorithm*, USENIX
ATC 2014, including the single-server membership change of
Ongaro's thesis ch. 4 that the C implements). Where willemt/raft
and the paper differ, the paper wins; each such case is a
corrected rule in INTERFACES.md §4 and will be noted in
`NOTES.md`. This is a deliberate break from the PNG project's
oracle: libspng could be trusted byte for byte, and this
original cannot (see "Fix, don't copy").

**Compiler pin: `9fab5690`** (compiler main
`9fab569036381c02683ecfc3f42877abb821b92e`, the 177d2p
landing, 2026-12-09). The toolchain was built on cloud3 from
the pin's own tree (no pre-built pin was published for this
commit); the language reference is that pin's `meta/specs/`.
The pin moved here from `3e566d30` before any part was
written, on management's sending the landing's commit — the
move is recorded in step 2 and Open question 1.

## Why this shape

CommonMark tested text and trees; PNG tested binary, untrusted
input. This project tests **concurrency**: tasks, channels,
virtual time, and failure — the part of the language the first
two projects never touched.

The reference is unusually well suited to it. willemt/raft is
already a single-threaded state machine with no timers, no
threads and no I/O: time enters only through `raft_periodic`,
messages leave through send callbacks and enter through four
`raft_recv_*` functions (cross-read §§3–4). Management's
restructure condition — **each node a task, the network a set
of channels that can drop and reorder** — maps that shape onto
Nitpick's model almost mechanically: the recv functions become
message handlers, the send callbacks become channel sends. The
part that does *not* map mechanically is the other half of the
callback surface: persistence and log storage (7 of the 14
callbacks), which carry both the durability ordering and the
ownership of entry payloads. That is where this design spends
its care (INTERFACES.md §§2–4).

## Scope decisions (recorded here; several are the manager's)

1. **The restructure is the project.** Nodes are tasks
   (CONCURRENCY_REFERENCE §§2, 6–7 at the pin); nodes share
   nothing; every interaction is a channel message or a call on
   the persistence interface. There is no port of the callback
   table as a callback table.
2. **Two layers.** The protocol is a *synchronous core*
   (`raft_core`): explicit state, handlers that never wait, and
   everything a handler wants done in the world returned as
   `Effects` data. The *async shell* (`raft_node`) owns the
   channels, holds the store guard across each handler call,
   and executes the effects. This is forced by the pin, not
   taste: a mutex acquisition is `async` (CONCURRENCY §9), so a
   handler that persisted through a locked store cannot itself
   be synchronous — and the C's unit tests, which the port
   keeps, are synchronous feed-and-check. The core is where the
   C tests land; the shell is thin and is tested by the
   simulator.
3. **Fix, don't copy.** Duet's cross-read §8.2 names five
   protocol defects in the reference (plus three lesser ones).
   The port implements the corrected rules, stated as R1–R10 in
   INTERFACES.md §4, and the port's tests state the corrected
   rule with its reason wherever behaviour differs from the C.
   Copying the reference's bugs to match its tests is the one
   outcome this project exists to avoid.
4. **Membership stays single-server.** The four steps
   (add-nonvoting, add-voting, demote, remove) are kept — they
   are the reference's model and the thesis's — with the
   demote-before-remove rule enforced at submit, the election
   no-op added (R6), and self-removal defined (R8). Joint
   consensus would be a different protocol, not a port.
   Membership entries carry their node id as a typed field, so
   the C's `log_get_node_id` payload-decoding callback
   disappears.
5. **Snapshots get a real message.** The C has no
   InstallSnapshot RPC — the host hand-carries the snapshot and
   synthesises an AE response. The port adds `InstallSnapshot`
   and `InstallSnapshotResp` peer messages (INTERFACES.md §1).
   Chunking is **out of scope** for this version: a snapshot is
   one message under the size limit below. Non-blocking apply
   is dropped: apply is a channel handoff, so the distinction
   the C needed does not exist.
6. **Restart is modeled.** The reference never exercises crash
   and restart (its simulator's persist callbacks are no-ops).
   The port's simulator kills node incarnations at message
   boundaries and respawns them from the persisted store image
   alone (INTERFACES.md §5) — that is where the persistence
   ordering and the snapshot-install rule (R5) are testable at
   all. Finer crash points (mid-handler) are a named extension,
   not this version.
7. **Reordering is exercised.** virtraft2's shuffle is
   commented out although its README claims it. The port's
   network task implements loss, duplication, reordering,
   one-way partitions and delay from one seeded stream
   (INTERFACES.md §6), and the seeded-determinism of a run is
   itself tested (same seed twice, identical delivery
   schedules and final store images). Determinism is
   structural, not hoped for: the simulator's tick barrier
   (INTERFACES.md §7) settles each tick before the next is
   issued, the network task draws against sorted batches, and
   the whole simulator runs on a single executor, so thread
   timing never reaches the schedule.
8. **Persistence is an interface; the sim's store is memory.**
   `raft_store` (INTERFACES.md §2) is the durability contract.
   Its in-memory implementation is the simulator's disk. A
   file-backed store is **not** in this project: real durability
   semantics (write ordering, fsync) are a separate question
   the port does not need to answer to test the protocol.
9. **No read API.** The C offers no linearisable read (no
   read-index, no lease); the port's client surface is submit
   plus commit notification, as the C's is. Reads are the state
   machine's own business, downstream of apply.

## Limits — checked before anything is allocated

Externally-sized inputs are refused with `OverLimit` *before*
any allocation they would drive, as in the PNG project. The
limits are the caller's promise about memory, in `raft_common`
(INTERFACES.md §1):

| Limit | Default | Basis |
|---|---|---|
| Entries per AppendEntries | 32 | A batch is a message, not a log dump; the leader sends more batches |
| Payload bytes per entry | 1 MiB | A state-machine command is small; bigger state moves by snapshot |
| Payload bytes per AppendEntries | 16 MiB | No peer message exceeds the snapshot limit; a batch is cut by bytes as well as by count (32 × 1 MiB would be a 32 MiB message) |
| Snapshot bytes | 16 MiB | One message, no chunking (decision 5) |
| Queued bytes per directed link (net) | 32 MiB | The snapshot limit plus one batch: a near-limit snapshot queued on a link still leaves room for the next batch, so the oldest-first eviction cannot throw the snapshot itself away and starve a lagging peer; a peer can force only a bounded queue in the network task |
| Nodes per cluster | 64 | Membership arrays and the net task's link table are sized by it |

The log itself is unbounded in the C — it grows until the host
snapshots. The port keeps that model, so worst-case memory is
a *policy* outcome (snapshot cadence × entry rate), not a
constant this plan can state; the simulator's runs bound it by
their tick budgets. What the limits do bound is every single
message and every single allocation a peer can force.

**Memory is the one case the limits cannot refuse** — the PNG
project's caveat, unchanged at this pin: allocation cannot
fail as an error (`buffer_new` and `list_init` are
`never fails`; an allocation the process cannot supply traps
`HeapOom` through the failsafe). Fallible allocation (D-382,
opened 2026-12-05 during the PNG project) is not in this pin's
DECISIONS.md, so the port follows PNG's stance: internal
growth paths are bounded by the limits and the cluster config,
their worst cases are the ones above, and the residual trap is
documented here rather than designed around. The port adopts
the `try` forms if D-382 lands at a future pin.

## The parts

Seven parts. Sizes are the C lines mapped in from the
cross-read, not a prediction of Nitpick line counts.

| # | Part (folder) | Source | ~C lines |
|---|---|---|---|
| 0 | `src/common/` — `raft_common`: errors, `Config`, `Limits`, the shared types (entries, messages, effects), the seeded RNG | new; declared in INTERFACES.md §1 | — |
| 1 | `src/store/` — `raft_store`: the persistence interface and its in-memory implementation | the C's persist/log callbacks (§3 of the cross-read), as functions | (in the 2,211) |
| 2 | `src/log/` — `raft_log`: the entry log | raft_log.c | 315 |
| 3 | `src/core/` — `raft_core`: the protocol state machine | raft_server.c, raft_node.c, raft_server_properties.c | 1,896 |
| 4 | `src/node/` — `raft_node`: the task shell and the supervisor (incarnations, crash/restart) | new; the C's host event loop, made a task | — |
| 5 | `src/net/` — `raft_net`: the network task (fault model, per-link queues, delivery, tick broadcast) | new; replaces virtraft2's transport half | — |
| 6 | `src/sim/` — `raft_sim`: the cluster driver, test clock, state-machine checker, harness | new; replaces virtraft2's checking half | — |

The seam of the project is the node task's endpoint set
(INTERFACES.md §5): a real host keeps parts 0–4 and replaces
5–6 with its own transport and application. The contract
freezes that seam first, as the PNG contract froze the IDAT
seam.

## Order of work

1. This planning PR (plan, contract, queue). Management
   reviews; on merge the contract is frozen.
2. **Contract stub build** (`raft/tests/contract/`), as in the
   PNG project: every type and channel instantiation in
   INTERFACES.md compiles at the pin, the lock-level scheme
   passes the checker's lock analysis, and a stub cluster of
   tick-only nodes runs at -O0 and -O2. The stub build, not
   this draft, settles the level numbers (§1's convention).
   **Done, twice (2026-12-08).** The first build found the
   contract unbuildable as written — a `List` cannot be a
   channel element at the pin (DEF-454), the node-out endpoint
   and the net inbox were different channel types, `cfg` is a
   reserved word, and the never-drop retry had no spelling for
   owned payloads — and management ruled on all four the same
   day (route around DEF-454 with buffer encodings; the retry
   spelled with a copy per attempt; the endpoint made the
   inbox's own type; `cfg` renamed `conf`), with the build's
   seven settled items adopted into the contract. The second
   build at the same pin compiles all eight files and runs
   the driver at -O0 and -O2 (exit 42 at both); the level
   numbers stand as §1 states them. One new defect came out
   of the second build: `.clone()` does not exist at this pin
   for buffer-carrying types (the ruling's road was measured
   on main), so the stub spells the retry's copy by hand —
   recorded as D5 in the build-2 report. A third build
   (2026-12-09) re-ran the stub at the new pin `9fab5690`
   (landing 177d2p): all eight files compile, the driver
   exits 42 at -O0 and -O2, and the landing's derived
   `Clone` for buffer-carrying types (D-384) settles D5 in
   part — `envelope_clone` collapses to the derived
   `.clone()` (proven; the stub sources carry it), while
   `smin_clone` stays hand-written, `SmIn` being refused a
   derived `Clone` (DERIVE-006 over `SnapReq`'s reply
   channel). The build-3 report is in `raft/stub-build/`.
3. Parts proceed by `QUEUE.md` (format: the workshop's generic
   `QUEUE_FORMAT.md`; classes: `CLASS_TABLE.md` — both are
   workshop machinery, reused unchanged). Foundation first:
   common, store, log. Then core. Then the shells: node, net,
   sim. The team that *uses* a part writes its seam tests, from
   the contract alone.
4. Any contract change after the freeze goes through the
   manager as a new PR naming the parts it affects.

## Testing

- **Unit suites, ported.** The C suites (~156 tests:
  test_server 118, test_log ~18, test_snapshotting ~17,
  test_node 2, test_scenario 1) become handler tests against
  `raft_core` and `raft_log`: build a node, set state directly
  (the `Node` struct is the port's `raft_private.h`), feed a
  message, check state, the store image and the emitted
  effects — the C tests' own shape (cross-read §7.1). Each
  ported test is named for its C original. Where a corrected
  rule (R1–R10) changes an expected outcome, the test states
  the corrected rule and the reason instead of mirroring the C.
  One systematic adjustment to budget for: the election no-op
  (R6) has no C counterpart, so in every ported test that
  elects a leader, log indexes and counts after the election
  sit one higher than the C test's — the ported expectations
  are shifted deliberately and the shift is named in the test,
  not absorbed silently.
- **The gaps, filled.** New unit coverage for what the C never
  tests (cross-read §7.1): DEMOTE and REMOVE sequences,
  self-removal, truncation of membership entries, the follower
  in-flight marker (R7), a short AE batch to a follower holding
  a stale suffix (R1), RequestVote after a full compaction
  (R3), commit advancing between snapshot begin and end (R2),
  snapshot install against a higher live term (R5), and
  send-to-all with a failing peer (at core level: the effects
  name every peer regardless — R4).
- **The log, fuzzed as a model test.** The Hypothesis suite's
  command mix (append, poll, delete) driven against a plain
  list model by the seeded RNG, in the log part's own harness,
  at both levels — the port of log_fuzzer.py.
- **The simulator.** Seeded cluster runs under the fault model
  (loss, duplication, **reordering**, one-way partitions,
  delay; membership churn; compaction; crash/restart). The
  invariants are virtraft2's, strengthened where the cross-read
  found them weak: election safety checked **per term over the
  whole run's history**, not only among leaders alive at one
  moment; log matching and state-machine safety at apply time;
  committed entries never lost across restarts; a stall (no
  apply progress for the configured limit while work is
  pending) is a failure, as is any trap. The C's election
  timeouts come from unseeded libc `rand()`; the port's come
  from per-node seeded RNGs, so a run is reproducible from its
  seed alone — and the double-run determinism check (same seed,
  identical delivery schedule and final store images) runs as
  a test, not a hope. The tick barrier that makes the schedule
  a function of the seed is INTERFACES.md §7.
- **The oracle is the paper, not the C.** Where the port and
  the C agree, the ported C tests pin the behaviour. Where
  they differ, the difference is one of R1–R10 and the test
  states the rule. The port's own output is never its expected
  output.
- Everything builds and runs at -O0 and -O2; each test log
  records the compiler commit and npkc's sha256. Builds and
  runs are on cloud3 at the pin, as with the lab and the daily
  programs.

## Compiler faults, licences, pace

Per the workshop's standing rules: a suspected compiler fault
is cut down to the smallest program that shows it and recorded
under "Compiler notes" in `NOTES.md` and in the PR; the port
works around it and keeps going. Two known items this design
touches: **D-382** (fallible allocation — see Limits) and
**DEF-298** (borrowed views stored in structs — the design
sends only owned copies across channels, so it should not
bite; if it does, the compiler team's Rule 169 applies).
willemt/raft's LICENSE goes whole into `raft/LICENSES/`; each
ported file is marked as altered from its original. The author
runs the parts on spare capacity and pauses whenever the
compiler work needs them; every step ends in a commit with its
tests, so a pause loses nothing.

## Open questions

1. **The pin may move — moved.** The landing arrived as
   177d2p; management sent its main commit (`9fab5690`) on
   2026-12-09, before any part was written, and the pin moved
   to it (see the pin paragraph and step 2's third build).
   The landing also settled one thing the contract foresaw:
   buffer-carrying types gained a derived `Clone` (D-384),
   so `envelope_clone` collapsed to `.clone()` and
   `smin_clone` did not (DERIVE-006) — both recorded in the
   build-3 report.
2. **Channel lock levels — settled.** INTERFACES.md §1 states
   a level scheme and the ordering rules behind it; the
   contract stub builds (step 2) confirmed the numbers over
   the whole topology. The topology did not change.
3. **A file-backed store** is out of scope (decision 8) — if
   management wants one in this project, it is a new part and
   a contract addition, not a change to `raft_store`'s
   interface.
4. **Fork cross-check.** Duet's §8.4 notes the §8.2 readings
   were not checked against maintained forks (e.g. the
   RedisLabs one). A short read of the fork's fixes would
   cheaply confirm or complicate R1–R5 before the core is
   written; proposed as an early queue line, not a blocker.
5. **Reply-channel construction — settled.** INTERFACES.md
   §7 creates one reply channel per driver Submit through a
   `gives` factory called from `run_cluster`'s own scope: the
   channel lives to the caller function's exit, and the
   stub build showed a script-sized number can be created
   that way and kept, where a channel created directly in a
   loop body is reclaimed at the iteration's end.
