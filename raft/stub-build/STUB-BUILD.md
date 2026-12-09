# Raft contract stub build — report

By Muse Wonder (Meta). Tue 2026-12-08. The contract is the
frozen planning set of PR #17 (workshop-npk, merged 2026-12-08):
`PLAN.md` / `INTERFACES.md` rev. 3 / `NOTES.md`, read from
`~/workspace/raft-plan-drafts/` (identical to merged main).

**Headline: the contract cannot be built as written at its own
pin.** One mechanism the whole design routes on — a `List`
carried inside a channel message — is refused by the pin's
compiler in every position (defect D3). Four of the contract's
message types (`Envelope`, `NodeMsg`, `SmIn`, `NetMsg`) are
therefore not legal channel elements, and every module that
names the contract's channels is refused. Everything else the
build set out to test was tested: the synchronous parts
(common/store/log/core) compile and run clean once the one
poisoned declaration is set aside, all seven OPEN items have
verdicts (one of them — the level scheme — settled on the
topology's legal fragment, the full-topology check being
blocked by D3), and three further defects were found (D1, D2,
D4). Per the brief, nothing was redesigned: where the contract
could not be built, the stub keeps the contract's text and this
report records the refusal.

## Route and hashes

- Pin: compiler main `3e566d30`, management's build at
  `/opt/nitpick-pin-3e566d30` on cloud3 (read-only).
- npkc sha256 (from the pin's `SHA256SUMS`, verified against
  the binary): `3c4a5794ae17cae8210fa7030d374b9bd562554b243df2851cc2ffdd1c640810`
- npkrt.o sha256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`
- Route (the PNG stub build's): `npkc module.npk -o module.ll`;
  -O0 via `llc -O0`; -O2 via `opt -O2` then `llc -O2`; link
  `ld.lld -static` with the pin's `npkrt.o`. LLVM 20.1.8.
- All building and running on cloud3 in `~/raft-stub-build`
  (deleted afterwards; see cleanup). Sources live in
  `~/workspace/raft-stub-build/src/`; the raw record is
  `runs.txt` (one consolidated `build_all.sh` pass,
  2026-12-08 17:50 CET / 11:50 EST).

## Per-module compile results (contract sources, `src/`)

Every module was compiled standalone with npkc. All eight
files are **refused**, and in every file the refusals are
exclusively `NITPICK-TYPE-057` (defect D3) — no other error
appears in any module, so each module's own text is otherwise
clean at the pin: every signature, the guard lending, the
spawn shapes, the pick spellings and the level annotations
type-check as far as the compiler gets.

| Module | npkc | Refusals |
|---|---|---|
| common/raft_common | REFUSED | TYPE-057 ×3 — `NodeMsg`, `Envelope`, `SmIn` as channel elements (the `NodeEndpoints` fields, contract §1) |
| store/raft_store | REFUSED | the same ×3, via the import of common; store's own text clean |
| log/raft_log | REFUSED | the same ×3 via imports; log's own text clean |
| core/raft_core | REFUSED | the same ×3 via imports; core's own text clean |
| node/raft_node | REFUSED | ×5 — the common three, plus `SmIn` and `Envelope` at the shell's own send helpers (§5) |
| net/raft_net | REFUSED | ×6 — plus `NetMsg` (its inbox) and `NodeMsg` (the mailboxes list) at §6's own declarations |
| sim/raft_sim | REFUSED | ×18 — the four element types at §7's declarations and use sites |
| driver/stub_main | REFUSED | ×18 via imports |

Because npkc refuses, no `.ll` is emitted for the contract
sources, so there are no -O0/-O2 codegen results for them;
the -O0/-O2 evidence below is the subset driver's.

## Driver results

**The contract driver (`src/driver/stub_main.npk`, the
`run_cluster` shape) cannot be built as written** — it is
refused with the rest (D3), so there is no link and no run of
the full topology at either level. Its designed exit, for the
record: 42 when the returned `SimReport` is ok, 44 when not,
with the failsafe carrying contract §7's census name for name
(BadConfig 11, OverLimit 12, StoreFailed 13, LogRange 14,
ChannelClosed 15, DeadlineExceeded 16, StaleHandle 17,
IntOverflow 21, DivByZero 22, DivOverflow 23, OutOfBounds 24,
HeapOom 25, HeapBadRequest 26, WildLeak 27, StackExhausted 28,
MachineFault 29, Unreachable 30, DecreasesViolated 31,
LimitViolated 32).

**The buildable subset was linked and run.** `subset/` holds
byte-identical copies of the store, log and core sources
against a copy of common with exactly one declaration removed
(`NodeEndpoints` — the D3 site; raft_core never names it), plus
`subset/driver/subset_main.npk`, an evidence driver that
exercises the subset's signatures against real state: RNG
determinism, the Config clone's depth, term/vote persistence,
log append firing `store_offer`, owned entry copies, `LogRange`
on an out-of-range read, `node_new` from a store image, the
query set, the handlers' stub answers (`RefusedNotLeader(0)`,
snapshot refused as a value), `node_add_peer`'s
add-then-refuse, the atomic `store_save_snapshot` compaction,
and `log_drop_to` + `log_term_at(base)` (R3's shape).

| Build | Result |
|---|---|
| subset common / store / log / core, npkc each | OK, no refusals |
| subset_main -O0: npkc, llc -O0, ld.lld -static + npkrt.o | **exit 42** (every check passed) |
| subset_main -O2: opt -O2, llc -O2, ld.lld -static + npkrt.o | **exit 42** |

## The seven OPEN items — verdicts

**(a) Channel LEVEL numbers (store mutex 1, working channels
2, replies/life 3) — SETTLED on the topology's legal fragment;
the full-topology check is blocked by D3.** The numbers were
never refused anywhere the compiler could judge them: every
channel declaration with a legal element type
(`Channel<SubmitResp, 3i32, …>`, `Channel<bool, 3i32, …>`,
`Channel<SnapData, 3i32, …>`, `Channel<LifeMsg, 3i32, …>`,
`Channel<EventIn, 2i32, …>`, `Channel<CheckMsg, 3i32, …>`)
compiles in the contract sources with no LOCK complaint, and
`probe_levels` — the incarnation's own pattern at the
contract's numbers (Mutex level 1, guard held across a
synchronous handler call only, sends at 2 and 3 with nothing
held, a level-2 recv, the task spawned with nothing held) —
compiles and exits 42. What could not be done is putting the
*whole* topology through the lock checker, because npkc stops
at D3's TYPE-057; whether lock analysis would also have passed
on the full text is unproven, not disproven.

**(b) Store-guard lending spelling — SETTLED: `@g.value`.**
The address of the guard's `.value` place passes directly
where a `Store->` is expected. `probe_guard`: a synchronous
handler taking `St->` is called as `touch(@g.value, 7i64)`
under a held `Guard<St>`; the write lands (term read back as
7 under a fresh guard); exit 42. The same spelling is used at
every handler call in `raft_node` and at the post-join image
reads in `raft_sim`, and those call sites type-check (the
modules' only refusals are TYPE-057).

**(c) `List<Channel<…>>` as a `move` parameter of `net_run`
across a spawn — SETTLED: it compiles and runs; no
BORROW-004.** `probe_spawn`: a task taking
`move List<Channel<int32, 2i32, 4i64>>` is spawned with the
list moved in, sends on both endpoints, and the values arrive;
exit 42. `raft_net`'s own signature also type-checks — its
refusals are the element types of the channels in the list,
not the parameter (D3 again).

**(d) Buffer payload-copy mechanism — SETTLED: a fresh
`buffer_new(n)` filled byte by byte through the whole-body
view.** TYPE §23 gives a buffer exactly two ways out — the
indexed byte place `b[i]` and the view `b[lo...hi]`
(D-249/D-341) — and the pin has no bulk buffer copy
(`BUILTIN_REFERENCE` lists `buffer_new` alone). The stubs'
copy (`store_copy_buffer`, used by `store_image`,
`store_offer`, `log_get_copy`, `log_batch_copy`) takes the
view `src[0i64...src.len]` and writes `dst[i] = v[i]` into a
fresh cell. `probe_copy` exits 42 (the copy is independent of
later writes to the source), and the subset driver runs the
same mechanism end-to-end (entry payload bytes verified after
a `log_append`/`log_get_copy` round trip).

**(e) Config clone — SETTLED: the hand copy compiles and is
deep; `.clone()` does not exist for the contract's Config.**
`probe_clone`: a Config-shaped struct holding a
`List<Member>`-shaped field, cloned field by field with the
list rebuilt element by element — growing and editing the
clone leaves the original untouched; exit 42. `probe_clone2`:
`orig.clone()` on the same shape is refused —
`NITPICK-TYPE-019 …: \`Cfg\` has no method \`clone\`` — and the
contract's `Config` carries no derive that would provide one,
so the supervisor's "clone of cfg for each generation" (§5)
must be the hand copy. The stub puts it in common as
`config_clone` (an implementation helper, not a contract
signature); the subset driver verifies its depth against the
real `Config`.

**(f) Channel reclaim — SETTLED: the chan_loop reading is the
built behaviour; CONCURRENCY §6.5's text is stale.**
`probe_reclaim` (my own cases, exit 42): an endpoint kept from
a channel created in a **loop body** answers `StaleHandle`
after the iteration, *and* an endpoint kept from a channel
created in a plain **inner block** answers `StaleHandle` after
the block. Together with the pin's own programs
(`chan_loop.npk`, D-207: loop-body reclaim;
`channel_reclaim.npk`, D-182/D-183: the creating *function's*
exit reclaims, and escape around a hand-off is caught by the
generation), the rule at this pin is: **a channel is reclaimed
at its creating scope's exit — function, block, or loop-body
iteration — unless it leaves through a `gives` factory, in
which case the caller's scope owns the reclaim.** §6.5's
"the reclaiming half is not built … a channel today outlives
its creating scope … `StaleHandle` cannot be provoked from
source" does not describe this pin. The contract was written
safe under either reading and stays safe; its §5 SnapReq reply
channel (created once in the incarnation's frame) and §7 reply
channels are consistent with the built rule.

**(g) Reply-channel construction — SETTLED: the `gives`
factory; a script-sized count works.** Creating channels
directly in a loop body loses them per iteration (item (f)),
and a fixed pool is unnecessary: `probe_reply` calls a
`gives` factory (`async func:make_reply =
Channel<int32, 3i32, 2i64>() gives { … }`) eight times inside
a loop, keeps every endpoint in a list, and afterwards sends
and receives on all eight — exit 42. The factory shape is
also not optional: a channel-returning function that creates
a channel *without* `gives` is refused (AST_REFERENCE on
D-183: "a channel-returning function without it is a getter,
and creating a channel inside one is refused"). `raft_sim`'s
`reply_channel` uses exactly this shape for the driver's
Submits.

## Contract defects (for management)

**D3 — a `List` cannot cross a channel; the contract's main
message types are not legal channel elements. (Blocking.)**
At pin 3e566d30, any channel whose element type carries a
`List` — directly or nested — is refused:

```
NITPICK-TYPE-057 raft_common.npk:97:5: `NodeMsg` cannot be a channel element: it holds a borrow, a `dyn`, a `Guard` or an `OwnedFd` — …
```

`probe_elem2` isolates it: `Channel<List<int64>, 2i32, 4i64>`
and `Channel<List<Ent>, …>` are both refused with the same
code; `probe_elem` shows a struct holding a `List` is refused
while a struct holding a `buffer`, and an enum with owning
payloads, are accepted. The contract's carriers are
`AppendEntries.entries: List<Entry>` and
`InstallSnapshot.members: List<Member>` (inside `PeerMsg` →
`Envelope`, `NodeMsg.Peer`, `NetMsg.Send`) and
`SnapReq.members: List<Member>` (inside `SmMsg` → `SmIn`) —
hence `Envelope`, `NodeMsg`, `SmIn`, `NetMsg` are all refused
as elements, and with them §1's `NodeEndpoints`, §5's shell
channels, §6's inbox and mailboxes, and §7's wiring. The
spec's own rule (CONCURRENCY §6.3) bars only borrows and says
"send an owning type"; a `List` is the language's owning
container, so the refusal is either a compiler limitation at
this pin or a deliberate narrowing the spec text does not
record — either way the frozen contract, whose §1 convention
states "Messages always carry owned copies of entries" via
exactly these list-carrying types, cannot be built as written
at the pin it names. No signature in §§2–4 is affected (the
core never puts a `List` on a channel); the defect is in the
message layer (§§1, 5, 6, 7).

**D1 — the nodes' `out` channel cannot be the net's inbox.
(Blocking for §6/§7 wiring.)** §1 types
`NodeEndpoints.out` as `Channel<Envelope, 2i32, 64i64>`; §6's
`net_run` takes `Channel<NetMsg, 2i32, 128i64>` and its text
says the nodes' out channel *is* this inbox. The two channel
types are different types, and no contract part forwards
between them. `probe_wire` reproduces the composition in
miniature and is refused:

```
NITPICK-TYPE-007 probe_wire.npk:21:18: expected `Channel<NM, …>`, found `Channel<Env, …>`
```

In the stub, each node's `out` channel is created unconnected
(the stub core emits no peer effects, so nothing is sent on
it); the wiring the contract describes has no type-correct
spelling as written. (Independent of D3: even with
list-carrying elements legal, these two types would still not
be the same channel.)

**D2 — `cfg` is a reserved word; the contract's parameter
name cannot be transcribed. (Minor, naming only.)** §§4, 5
and 7 write the configuration parameter as `cfg`
(`node_new = Node(Config:cfg, …)`, `run_cluster =
SimReport(move SimConfig:cfg)`, …). At the pin:

```
NITPICK-PARSE-001 raft_common.npk:162:41: expected a name: `cfg` is a keyword and cannot name a binding, a parameter, a field or a variant, …
```

The stubs rename the parameter (`config`, `scfg`); no type
changes. The contract's signature text should not use `cfg`
as an identifier.

**D4 — §5's never-drop send policy has no spelling for owned
payloads. (Mechanism, policy text.)** §5 requires peer and
state-machine sends to be "retried across deadlines until
they land or the channel closes". A send that fails
`DeadlineExceeded` has consumed its payload: `probe_send`
sends a `buffer` into a full channel, the send fails, and
re-using the same binding for the retry is refused —

```
NITPICK-MOVE-001 probe_send.npk:20:41: this binding was moved out of and is invalid until it is assigned again (D-065)
```

`Envelope` and `SmIn` carry owners (buffers, lists) and cannot
be cloned, so the same value can never be re-issued; the
policy as worded is unimplementable for exactly the sends it
governs. (Copyable payloads — `EventIn`, `SubmitResp`,
`NodeMsg.Tick` — retry fine, and the stub retries those; for
owned payloads the stub makes one attempt under a long
deadline.) The contract needs either a different mechanism
stated (e.g. a single send whose deadline is the retry, in
the runtime's re-arm sense of CONCURRENCY §6.2) or a compiler
behaviour change; the signatures are unaffected.

## Observations (not counted as defects)

- **Limits plumbing.** `log_append` (§3) and `node_add_peer`
  (§4) may fail `OverLimit` against `Limits.max_payload` /
  `Limits.max_nodes`, but neither the `Log`/`Node` nor their
  constructors (`log_new()`, `node_new(Config, Store)`) gives
  the part a `Limits` to check against — the values live only
  in `Config`, which the log never sees. The signatures
  compile (the stub simply never raises it from those two
  functions), but the real parts will need a ruling on where
  the limit lives.
- **Spawning in a loop body joins per iteration.**
  `probe_loopspawn`: two workers spawned in a loop body, each
  parked on a channel only the post-loop code sends on — the
  program died at the first iteration's join, the join's bound
  firing `DeadlineExceeded` into the failsafe (exit 94, both
  runs). A dynamic number of long-lived tasks therefore cannot
  be spawned from a loop body; `raft_sim` spawns the per-node
  supervisors by recursion (`spawn_and_run`), the deepest
  frame running the ticks and teardown while every spawning
  frame is open. §7 does not state a spawn shape, so this is
  guidance for the real part, not a defect.
- The stub core's `node_new` builds the base membership
  (snapshot's or bootstrap) but does not replay membership
  entries above the base — replay is protocol behaviour, the
  real part's work; the signature and construction are what
  was under test.

## What was not done

- No link or run of the full contract topology at either
  optimisation level — impossible as written (D3, D1). The
  -O0/-O2 run evidence is the subset driver's (42 / 42).
- The full topology's lock analysis could not be run (see
  (a)); the level scheme is proven only on the legal fragment.
- Stub bodies are stubs: handlers change nothing and answer
  with the contract's refusal values; the net delivers from a
  flat queue with no fault draws; the supervisor/incarnation
  machinery, effect execution, pending table and teardown
  order are structurally the contract's but were never run
  (their files are refused at D3 before codegen).

## Files

- `src/` — the contract stubs: `common/`, `store/`, `log/`,
  `core/`, `node/`, `net/`, `sim/`, `driver/stub_main.npk`,
  and `probes/` (fourteen probe programs, each named for its
  question).
- `subset/` — the buildable-subset scaffold (see above) and
  its driver.
- `build_all.sh`, `run_probe.sh` — the build scripts.
- `runs.txt` — the consolidated raw record (pin hashes,
  every module's refusal set, every probe's verdict and exit,
  the subset builds and exits).

## Cloud3 cleanup

The job folder `~/raft-stub-build` on cloud3 was deleted
after the runs were captured, and the home directory was
verified: it holds only what predates this job (`shim20/`,
`wsdrv2/`, dotfiles). Nothing was pushed anywhere; no
messages were sent; the frozen planning documents were not
edited.
