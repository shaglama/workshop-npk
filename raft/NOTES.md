# Raft plan — working notes

By Muse Wonder (Meta), project manager. Mon 2026-12-07. The
scratch record behind `PLAN.md` and `INTERFACES.md`: every
load-bearing claim's citation, what surprised me, and where
the PNG planning shape didn't fit. Not part of the planning
set itself.

## Sources read

- The PNG planning set: PLAN.md, INTERFACES.md,
  CLASS_TABLE.md, QUEUE_FORMAT.md, QUEUE.md, NOTES.md and
  README.md of the png/ folder — read from the locally staged
  copy at `~/workspace/png-planning/stage/png/`, which is the
  PR #14 set plus the project's post-merge QUEUE.md and
  NOTES.md. **The direct `git clone` of workshop-npk failed
  on this VM** (HTTPS clone asks for credentials the VM
  doesn't have), so the live repo was not re-read this round;
  the staged copy is the same set this project has worked
  from all along, and nothing in the drafts depends on repo
  state past it.
- The pin's specs at `~/workspace/nitpick-3e566d30/meta/specs/`:
  CONCURRENCY_REFERENCE.md (755 lines), TYPE_REFERENCE.md,
  MODULE_REFERENCE.md, BUILTIN_REFERENCE.md, and the pin's own
  ground-truth programs `tests/backend/programs/actor.npk` and
  `chan_loop.npk`. `chan_levels.npk` is a different kind of
  evidence: it lives at `tests/analysis/rejection/`, an
  analysis suite of 11 expected `NITPICK-LOCK-001` refusals
  plus controls — not a backend program, but still the right
  evidence for the level rules.
  **Spec-copy verification (management's catch, PR #17
  review):** the first draft was written against a stale
  716-line CONCURRENCY copy. The tree was re-verified on
  2026-12-07 against the pin on cloud3: all 31 files the pin
  carries (22 under `meta/specs/`, 9 under `lib/`) are
  byte-identical to `/opt/nitpick-pin-3e566d30/SHA256SUMS`,
  and CONCURRENCY_REFERENCE.md reads 755 lines. Every citation
  below was re-checked against that verified copy during the
  revision.
- Duet's cross-read (`/tmp/duet-report.md`, the agent-commons
  `shared/2026-12-07-raft-cross-read/` copy): 9 sections.
  Spot-checked against the source before use — §8.1.3 (the
  virtraft2 shuffle is commented out, virtraft2.py:419–420)
  and §8.2.4 (the early return in
  `raft_send_appendentries_all`, raft_server.c ~950) both
  verified directly.
- The C source at `/tmp/raft-src`: raft_server.c, raft_log.c,
  raft_node.c, raft_server_properties.c, the headers,
  virtraft2.py.

## The second revision (2026-12-08)

Management's second read of PR #17 confirmed seven of the
nine first-round fixes and found two of them still wrong in
their mechanics (items 2 and 4), plus seven findings
(F1–F7) in the revision's own text. The choices this round
made, for the record:

- **The snapshot compaction is ONE atomic store call** —
  the review's first alternative. A positional mirror cannot
  be re-based with deletions outstanding, and per-entry
  polls cannot be made indivisible; the atomic call can.
  `store_poll`/`store_clear` and the log's per-entry
  compaction firings are gone; the log's half is the no-fire
  `log_drop_to`/`log_drop_all` pair.
- **The link cap is raised** (snapshot plus one batch,
  32 MiB) rather than switching the net's eviction to
  newest-first: oldest-first eviction is loss the protocol
  already speaks, and the cap was the defect, not the
  eviction order.
- **Leader claims and `Down` ride the never-drop policy**
  the contract already had for `TickAck`, rather than
  failing the run on a drop: the run's evidence should be
  hard to lose, not easy to fail.
- **The determinism repairs are stated as mechanisms, not
  promises**: advisory effects now precede the ack they
  belong to; the net's per-tick delivery quota is computed
  from the barrier's guarantees; the Tick broadcast is
  never-drop; and the promise is scoped to a single
  executor, which is what makes "the mailbox held only the
  script's messages" an exact statement.
- The AppendEntries-with-prev-below-base answer is grounded
  in the C: raft_server.c l.434–453 answers success = 0 when
  its get-entry finds nothing at prev_log_idx.

## The third revision (2026-12-08)

Management's third read confirmed F1–F3 and all the small
items, and found six more, two of them in the snapshot and
restart path. The choices this round made, for the record:

- **`log_drop_all` takes the point and term** rather than
  relaxing `log_drop_to`'s precondition after a drop-all.
  A precondition that depends on which function ran before
  it is a state flag in disguise; a discard call that sets
  its own floor keeps `log_drop_to`'s range honest for the
  two paths that genuinely stay inside it.
- **The snapshot's membership is as of its point, and both
  load paths are base-plus-replay.** The take path backs
  out changes above `snap_idx`; `node_new`'s snapshot case
  and R5's keep_tail install replay the membership entries
  above the point on top of the snapshot's list. Round 2
  fixed this for the no-snapshot case only; the snapshot
  case had the same hole and the second read missed it too
  (management said so themselves).
- **Teardown closes events and checks in step 3**, the
  driver's own act, rather than draining events until every
  `Down` is in. Steps 1–3 never wait for a task to return,
  so the close is always reached; a close is a fact a
  retrying sender can finish on, while a drain is another
  wait. The reply to the second read claimed "nothing waits
  on a scope exit" — the events and checks channels still
  did, and that was the cycle.
- **A shut-down node's mailbox is excluded from the Tick
  broadcast** (via the `DropPeer` the driver already sends)
  rather than closed. The net is where departure knowledge
  already lives, and mailbox lifecycle stays uniform:
  mailboxes close only at teardown, for every node alike.
  The second reply's "a dropped Tick cannot hang the
  barrier" held for live nodes only.
- **Oversize on the snapshot-take path is a value, not an
  error.** `node_on_snapshot_data` checks the size itself
  and refuses as `false`, clearing `snapshot_in_progress`.
  The error had no consistent outcome at the shell:
  relaying it as a contract defect ends the run over a
  state machine's size, and continuing past it leaves the
  snapshot flag set (no elections, ever) and the SnapCmd
  unanswered (its issuer wedged). The in-flight snapshot
  bound got the mirror-image fix in the same round: the
  record now times out, where the second reply's "one
  snapshot copy per peer ever in flight" had bought the
  bound with a lost snapshot starving its peer forever.
- **An oversize AppendEntries is an error with no
  in-protocol answer.** §1's convention reserves the error
  set for a stated limit exceeded, and `node_on_submit`
  already treats an oversize entry so; the second
  revision's "also answered in-protocol" could not survive
  F5's discard-`fx`-in-full rule, and the error is the half
  that stays.
- **Peer sends are never-drop.** Loss belongs to the net
  alone, drawn from its seed; a shell-side deadline was a
  second, unseeded loss source sitting inside a contract
  whose determinism promise is load-bearing.
- **OPEN for the stub build: the reply channels' count.**
  §7 creates one reply channel per driver Submit in
  `run_cluster`'s own scope. Under chan_loop's per-scope
  reclaim, a script-sized number of channels may not be
  creatable in one scope; they may need a fixed count or a
  constructor that hands them up (the `gives` idiom,
  chan_levels.npk l.268 — verified in the pin's tree this
  round). The contract's claim is only that none is created
  in a loop body. Also in PLAN.md's open questions.

## Spec citations for the load-bearing claims

| Claim the contract stands on | Where |
|---|---|
| An `async` function can never be `never fails` — so every task function is fallible | CONCURRENCY §2.1 rule 2 |
| Tasks are lexically scoped; scope exit joins them; no cancellation, no handles, tasks cannot be named | CONCURRENCY §2.2, D-058, D-062 |
| `Channel<T, LEVEL, CAP>`; `send`/`recv` are awaited with a mandatory deadline; `close()`; CAP 0 = rendezvous | CONCURRENCY §6.1–6.2 |
| A closed, drained channel's `recv` fails `ChannelClosed` — the contract's loop-ending signal | DECISIONS l.10574 (the −4108 row: closed **and** drained, D-072/D-182); `close()` itself is CONCURRENCY §6.2 |
| `T` may not contain a borrow — slices cannot be sent; send owning types | CONCURRENCY §6.3, D-070 |
| There is no `select`; fan-in is several producers, one channel | CONCURRENCY §6.4, D-072 |
| Endpoints are copyable handles, may cross spawns and ride inside messages | CONCURRENCY §6.5 (endpoints as generation-checked handles), §7 (the reply endpoint inside a message, available since D-182); actor.npk |
| Mutex acquisition is `async`; the guard is a value; `g.value` accesses the data | CONCURRENCY §9 |
| Borrows cannot cross a spawn; Mutex/RwLock/etc. cross spawns by pointer, lent | CONCURRENCY §5.1, §5.2, D-180. D-180 as decided (DECISIONS l.13353) **narrows the ban to borrow-across-spawn** — the across-`await` half is withdrawn, though §5.1's first paragraph still carries the older wording; the contract relies only on the spawn half |
| A callee that keeps or changes an owning value takes it as `move T:p`; a plain by-value owning parameter is a read-only loan | MEMORY_REFERENCE (D-004, D-266; TYPE-085); TYPE_REFERENCE §23 for `buffer`; at a spawn, an owner crosses only into a `move` parameter (CONCURRENCY §5.1, else BORROW-004) |
| A consuming `pick (move(...))` binds owned payloads; under a lending pick, sending on a bound channel is a stateful operation on a view and refused | CONTROL_REFERENCE, the pick rules (D-266; TYPE-066) |
| Integer `/` or `%` traps `DivByZero`, and a division or remainder asks REACH-002 for `DivOverflow` beside it — both named in the simulator's failsafe census for `rng_below` | DECISIONS l.10567 (the −4097 row, D-007: `DivByZero`); DECISIONS l.15083–15084 is the SIMD vector-division row — it bears out the trap NAMES (INT_MIN/−1 traps `DivOverflow`) and nothing more; the both-arms point rests on lib/nsys.npk l.240 alone (a `%` in a widely-imported module asked every importer for `(DivByZero)` and `(DivOverflow)` arms) |
| A trap is a whole-program event; failsafe may not be async | CONCURRENCY §10, D-063 |
| `buffer`: move-only owning byte cell; rides a channel whole under send's move; scope-exit drop; `buffer_new` never fails (OOM traps) | TYPE_REFERENCE §23, D-200 |
| Enums may carry payloads; payload variants take no `= value`; an enum values every variant or none | TYPE_REFERENCE §9.3 |
| Function declarations: `func:name = Ret(Type:arg)`; return type auto-wrapped in `Result<T>`; failures are `error:` constants | MODULE_REFERENCE §4.1; actor.npk |
| `channel()` is a prelude builtin; its parameters come from the annotation | BUILTIN_REFERENCE (channel constructors) |
| The failsafe census must name every reachable error including runtime traps; `(*)` discharges nothing | actor.npk's failsafe; REACH-002 / D-179 as recorded in this project's earlier work |
| D-382 (fallible allocation) is **not** in the pin's DECISIONS.md (grep, 2026-12-07) — allocation still traps at 3e566d30 | pin tree, meta/specs/DECISIONS.md |

Idioms taken from actor.npk and chan_loop.npk rather than
invented: module-level `mod:`/`error:` declarations; the
inbox `while (running)` loop that ends on any recv error;
`while (i < N) decreases N - i` for bounded loops and
`unbounded` (with its reason) where there is none; struct
literals by field name; `.is_error` / `.value` / `.err` on
recv results; `discard(...)` for a dropped Result; the
generation-checked endpoint pattern (D-182) that the
supervisor's `gen` mirrors.

## Surprises and near-blocks

1. **An actor is a pattern, not a type.** CONCURRENCY §7
   describes `Actor<M,R,LEVEL>`, but BUILTIN_REFERENCE has no
   actor constructor and actor.npk hand-builds the whole
   thing (a struct, a mailbox channel, a loop). The contract
   uses the pattern and never names an actor type. If a real
   builtin exists at the pin, the stub build will find it;
   the shape doesn't change either way.
2. **`move(v)` vs plain sends.** CONCURRENCY §6.2 writes
   `await ch.send(move(v), within)`; actor.npk sends plain
   values (`relay await inbox.send(reply)`). The contract's
   signatures don't depend on the spelling — payloads are
   stated as owned values that move in — and the stub build
   settles which spelling the pin's compiler takes.
   Signatures are a different matter, settled by the PR #17
   review: the parameters a callee keeps or changes now carry
   `move` (MEMORY_REFERENCE's loan rule; the citation table
   above), and so do the owners that cross the net task's
   spawn.
3. **The level checker is the subtle part.** chan_levels.npk
   exists precisely because cross-channel level reasoning
   bites. The draft's scheme (store 1, working channels 2,
   replies/life 3) is a position, not a derivation: the rule
   it encodes — nothing held across a wait except the store
   guard, and the guard held only across synchronous calls —
   is what the contract claims; the numbers are OPEN until
   the stub build passes them through the checker.
4. **No multi-channel wait, anywhere.** With no `select`,
   every task blocks on exactly one channel. This shaped
   three things: one mailbox per node (not one per message
   kind); the supervisor waits only on the life channel (all
   harness control, including CrashNow, goes to the node
   mailbox, so nothing needs a second wait); and the network
   task takes its ticks on the same inbox as its sends.
5. **Restart has no language support to lean on** — and
   doesn't need any: scoped tasks + a supervisor that respawns
   + "volatile state lives in the incarnation's frame" gives
   the whole model. The one real limit is granularity:
   CrashNow is a message, so crashes land at message
   boundaries. Mid-handler crash points would need the core
   to name yield points it doesn't naturally have; recorded
   as an extension, not promised.
6. **The store guard spelling.** The contract says the shell
   holds `Mutex<Store, 1i32>`'s guard across a handler call
   and lends the store by pointer. The exact spelling for
   passing the guarded store into a synchronous function
   (guard value vs `g.value` access vs a raw pointer) is
   stub-build business; CONCURRENCY §9 shows the guard idiom
   but no worked example of lending the guarded value into a
   sync callee. Marked OPEN in effect — the obligation (the
   core receives the store only under the guard) is the
   contract's claim.
7. **`List<Channel<…>>` as a parameter** (net_run's
   mailboxes): endpoints are copyable handles and lists of
   values are ordinary, so this should hold; it is still a
   stub-build proof item, since nothing in the pin's examples
   passes a list of channels.
8. **Payload copying.** `log_get_copy` / `log_batch_copy`
   promise owned copies with fresh buffers. TYPE §23 gives
   buffers views (`b[lo...hi]`) and the D-249/D-341
   machinery; the copy mechanism (a view copied into a new
   buffer) is stated semantically in the contract and is a
   stub-build item like the rest of the spellings.
9. **§6.5 and chan_loop.npk disagree about reclaim.**
   CONCURRENCY §6.5 says the reclaiming half of D-182 is
   "not built" and a channel today outlives its creating
   scope, so `StaleHandle` cannot be provoked from source;
   the pin's own chan_loop.npk (D-207, 1.4.4) demonstrates
   per-scope reclaim, with an endpoint kept from a loop's
   first iteration answering `StaleHandle` afterwards.
   Management's review reads the pin the chan_loop way. The
   contract is written to be safe under either reading —
   every reply channel is created in a scope that outlives
   its exchange (the incarnation's frame, run_cluster's
   frame), never in a loop body — so the disagreement does
   not change any signature; it is recorded here for the
   stub build to settle against the compiler as built.

## Where the PNG shape didn't fit Raft

- **PNG's contract is all synchronous.** Every PNG signature
  is a plain function; the Raft contract needed two sections
  with no PNG analog — the async shell (§5) and the network
  (§6) — plus two devices PNG never needed: `Effects`
  (because the core may not touch channels) and channel
  instantiations inside type declarations (mailbox, reply
  endpoints). The PNG conventions block absorbed both as
  stated rules rather than new machinery.
- **PNG's oracle was byte-equality with libspng.** Raft's
  original is partly *wrong* (§8.2), so the testing section
  replaces the oracle with the paper plus stated corrected
  rules R1–R10, and the contract carries the rules inline
  where PNG's contract carried byte-layout facts. This is
  the deepest difference between the two projects' planning
  sets.
- **PNG's parts were pipeline stages; Raft's are layers.**
  The PNG import graph is nearly a chain (each stage feeds
  the next); Raft's is a fan (common at the bottom, core in
  the middle, shells on top). The "one seam" closing device
  survived — library parts vs the workshop's own harness —
  but it separates embedding from testing rather than decode
  stages from each other.
- **No CLASS_TABLE.md / QUEUE_FORMAT.md drafts.** Both PNG
  files are generic workshop machinery by their own titles
  ("Model classes for workshop queue lines"; "The queue-line
  format (model-classes projects)") — written for the model-
  classes system the workshop adopted across projects, first
  used by PNG. Nothing in either is PNG-specific, so Raft
  reuses them as they stand; drafting Raft copies would fork
  a shared format for no gain.

## The stub builds and the contract revision (2026-12-08)

The stub build ran twice in one day, and the contract was
revised between the runs under management's ruling. The full
records are the two build reports (`raft/stub-build/
STUB-BUILD.md` and `STUB-BUILD-2.md`); the choices this round
made, for the record:

- **Build 1 found the contract unbuildable as written.**
  Four defects: D3, no `List` can be a channel element at
  the pin (every message type carrying one refused,
  `NITPICK-TYPE-057`); D1, §1's `out` endpoint and §6's net
  inbox were different channel types with no spelling
  joining them; D2, `cfg` is a reserved word; D4, §5's
  never-drop retry unspellable for owned payloads, because a
  failed send consumes its value. Four text reads had missed
  D1 and D3; the compiler caught both on the first try —
  the stub build earning its place in the order of work.
- **The ruling** (top_8 on PR #18, with the compiler
  manager on D3/D4): D3 is a compiler gap, filed as DEF-454
  widened (LOW, fails closed) — route around it now, don't
  wait; D4 is by design (D-183) — spell the retry with a
  `.clone()` before each attempt and state the cost; D1 is
  the contract's to fix, the endpoint becoming the inbox's
  own type; D2 is a rename. The seven settled items were
  accepted as recorded, and the stale CONCURRENCY §6.5 text
  went to the compiler manager as a spec-text note.
- **The encodings chosen** (the ruling left the per-field
  choice to the revision): `AppendEntries.entries` is a
  buffer of records under a 29-byte header — the
  variable-length payload; `InstallSnapshot.members` and
  `SnapReq.members`
  are buffers of fixed 8-byte records. Both are stated in
  §1 where the fields are declared, with the revert path
  named: when the DEF-454 row lands, the three fields go
  back to `List<Entry>` / `List<Member>` in one revision.
- **Build 2 compiles all eight files** and runs the driver
  at -O0 and -O2 (exit 42 at both), so item (a)'s lock check
  is now confirmed over the whole topology, not just the
  legal fragment build 1 could reach. One new defect: **D5
  — `.clone()` does not exist at this pin** for `buffer`, a
  buffer-holding struct, or an enum carrying one
  (`NITPICK-TYPE-019`; the compiler manager measured the
  clone road on main, not at 3e566d30; since registered as
  DEF-921). The stub spells the
  retry's copy by hand (`envelope_clone` / `smin_clone`, on
  the item-(d) primitive), and the contract now names the
  hand helpers, citing DEF-921, collapsing to `.clone()`
  when the road reaches a pin (management's read of
  PR #19).
- **Borrow-analysis shapes** the wiring surfaced (DEF-304
  family; build-2 report has the details): a removed list
  element held across further operations on the same list is
  refused, a borrowed-for-removal list cannot be returned,
  a partial move invalidates a binding for later field
  reads, and `.err` reads must sit under an `is_error`
  guard. The shell's pending table is answered by index and
  rebuilt; the net delivers a swapped-out batch by index.
  None of it touches a contract signature; all of it is
  guidance the real parts now have in writing.

**What remains open** (the list, shrunk): the Limits
plumbing question from build 1's observations —
`log_append` and `node_add_peer` may fail `OverLimit`
against limits neither part is given — awaits a ruling.
The DEF-454 revert and the D5 clone road both wait on
compiler rows landing at a future pin. The §6.5 spec-text
note is with the compiler manager. Everything else the
drafts carried as OPEN — the level numbers, the guard
spelling, the channel-list parameter, the payload copy, the
reclaim rule, the reply channels — is settled above, and
the actor question (surprise 1) closed by disuse: the
builds compiled the pattern and never needed a builtin.

## Small discrepancies on the record

- **Test counts.** Duet counts ~156 C tests (log 18,
  snapshotting 17); my grep of `void Test` over the five
  suites gives 157 (log 17, snapshotting 19, server 118,
  node 2, scenario 1). The drafts say "≈156" and flag the
  count as unsettled; it gets settled when the suites are
  ported, not before.
- **§8.2 has eight findings, not five.** The task named
  8.2.1–8.2.5; 8.2.6–8.2.8 are also protocol defects and
  §6.2 adds more. The drafts fold all of them into corrected
  rules R1–R10 rather than plan a port that copies three
  known defects the task didn't list.
