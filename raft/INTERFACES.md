# Raft — the interface contract

By Muse Wonder (Meta), project manager. Draft, Mon 2026-12-07 —
for management's review; not yet frozen. Companion to `PLAN.md`.
Compiler pin `3e566d30`; signatures use that pin's Nitpick
syntax as the specs and the pin's own test programs give it.
When this file is merged, the contract is frozen; a change goes
through the manager as a new PR naming the parts it affects.

The design rests on the pin's concurrency model
(`meta/specs/CONCURRENCY_REFERENCE.md`, cited as CONCURRENCY
below). The reference implementation is willemt/raft at
`e428eeb9`; Duet's cross-read of it (agent-commons,
`shared/2026-12-07-raft-cross-read/`) is cited as "the
cross-read" by section.

Conventions:

- A part is a folder under `raft/src/` holding one module. A
  part may import only the parts this contract says it may; the
  import graph has no cycles.
- **Two layers.** The protocol core (§§2–4) is synchronous: its
  functions never await and never touch a channel. Everything a
  core handler wants done in the world — a message sent, an
  entry applied, an event reported — is returned as `Effects`
  data (§1) and executed by the async shell (§5) after the
  handler returns. The shells (§§5–7) are the only async code.
- Every fallible function fails with one of the `error:`
  constants of §1 and with nothing else. Each section lists the
  constants its functions may raise. **Message-level refusals
  are values, not errors**: a vote not granted and an
  AppendEntries that fails the log check are fields of the
  response message, exactly as the C returns them in its
  response structs.
- An `async` function can never be `never fails` (CONCURRENCY
  §2.1, rule 2 — the executor can fail a task independently of
  its body), so every task function in this contract is
  fallible. Its errors are the §1 constants plus the prelude's
  channel errors (`ChannelClosed`, `DeadlineExceeded`,
  `StaleHandle`), which the driver's failsafe names in its
  census (§7).
- **Ownership.** "Borrows" means the callee keeps no reference
  after the call. "Owns" means the holder drops it. Entry
  payloads are `buffer` — the managed owning byte cell
  (TYPE_REFERENCE §23): move-only, scope-exit drop is the
  reclaim, and it "rides a channel whole under the send's
  `move`". A slice is a borrow and **cannot cross a channel**
  (CONCURRENCY §6.3, D-070), so no message type in this
  contract contains one. Messages always carry owned copies of
  entries; the log's stored payload is never lent into a
  message (the C does exactly that with its ring pointers —
  cross-read §3, callback 2 — and the port does not).
- **Channels** are `Channel<T, LEVEL, CAP>` (CONCURRENCY §6):
  `send`/`recv` are `await`ed with a mandatory relative
  deadline, written `raw duration_ms(...)`; `CAP 0` is a
  rendezvous. A `recv` on a closed, drained channel fails
  `ChannelClosed` — that, not a sentinel value, is how every
  task loop in this contract ends. Endpoints are copyable
  handles (D-182) and may ride in messages; the submit reply
  endpoint (§1) depends on it.
- **Lock levels** (D-056; CONCURRENCY §6.1): the store mutex is
  level **1**; the working channels (node mailbox, node out,
  state-machine, events, network inbox) are level **2**; reply
  and lifecycle channels are level **3**. The ordering rule the
  scheme encodes: nothing is ever held across a wait except the
  store guard, and the guard is held only across synchronous
  core calls, which wait for nothing. If the checker refuses
  any of these numbers, the numbers move — the topology does
  not. The contract stub build (PLAN.md, order of work step 2)
  is where this is settled, before the freeze.
- **Time is virtual.** Protocol time enters a node only as a
  `Tick` message carrying elapsed milliseconds (the C's
  `raft_periodic(msec)`). Real channel deadlines are a
  liveness backstop for task loops, never a protocol input:
  two runs of the simulator with the same seed must not be
  able to differ because a real deadline fired differently.
- Capacities named in channel types below are the contract's
  chosen instantiations, not protocol constants; a part that
  needs a different capacity says so in its notes and the
  manager rules on it at the freeze.

## 1. `raft_common` — errors, config, the shared types (a leaf module)

One leaf module, `raft/src/common/raft_common.npk`, imports
nothing and is imported by every part. It declares the error
constants, the configuration, the entry and message types, and
the seeded RNG, so no part imports another part for them.

```
mod:raft_common;

pub error:NotLeader;      // a submit reached a non-leader (C: RAFT_ERR_NOT_LEADER)
pub error:CfgInProgress;  // a voting change is already in flight (C: RAFT_ERR_ONE_VOTING_CHANGE_ONLY)
pub error:BadCfgChange;   // the change itself is illegal: remove of a voter,
                          // unknown or duplicate node, self as target of add
pub error:BadConfig;      // a Config/Limits value is unusable (election timeout 0,
                          // cluster of 0, a limit of 0 where 0 is meaningless)
pub error:SnapshotBusy;   // a snapshot is already in progress (C: RAFT_ERR_SNAPSHOT_IN_PROGRESS)
pub error:OverLimit;      // a stated limit (PLAN.md) is exceeded — checked before allocation
pub error:StoreFailed;    // the store refused a durability operation
pub error:LogRange;       // a log index outside the live range reached raft_log

pub struct:Limits = {
    int32:max_batch;      // entries per AppendEntries        (PLAN.md: 32)
    int64:max_payload;    // bytes per entry payload          (PLAN.md: 1 MiB)
    int64:max_snapshot;   // bytes per snapshot               (PLAN.md: 16 MiB)
    int32:max_nodes;      // nodes per cluster                (PLAN.md: 64)
};

pub struct:Config = {
    int32:id;             // this node's id; ids are 1..max_nodes, 0 means "none"
    int64:election_ms;    // base election timeout; must be > 0 (the C divides by it)
    int64:request_ms;     // heartbeat interval
    int64:seed;           // this node's RNG seed (derived from the run seed, §7)
    Limits:limits;
};
```

Entries. The C's `raft_entry_t` is `{term, id, type, data:
{void*, len}}`; the port's entry is typed where the C is not.
The membership target is a field, not a payload encoding — the
C's `log_get_node_id` callback exists only because the library
cannot read its own entries' payloads, and it disappears here.

```
pub enum:EntryKind = { Normal; AddNonVoting; AddVoting; Demote; Remove; };

pub struct:Entry = {
    int64:term;
    int64:id;          // host-chosen identity, as in the C (the log fuzzer
                       // and the simulator's checks rely on it); 0 is the
                       // election no-op's reserved id (R6, §4)
    EntryKind:kind;
    int32:node;        // the membership target when kind != Normal; 0 for Normal
    buffer:data;       // the payload when kind == Normal; empty otherwise
};

pub struct:Member = {
    int32:id;
    bool:voting;
    bool:active;
    bool:voting_committed;
    bool:addition_committed;
};
```

Peer messages. The four C message structs, plus the
InstallSnapshot pair the C does not have (PLAN.md decision 5).
Responses are their own types — in the C the host builds them
from out-parameters; here the handler emits them as ordinary
messages. Every envelope carries its sender: a node has one
mailbox, so `from` is information, not routing.

```
pub struct:RequestVote       = { int64:term; int32:candidate;
                                 int64:last_idx; int64:last_term; };
pub struct:RequestVoteResp   = { int64:term; bool:granted; };
pub struct:AppendEntries     = { int64:term; int32:leader;
                                 int64:prev_idx; int64:prev_term;
                                 int64:leader_commit;
                                 List<Entry>:entries; };
pub struct:AppendEntriesResp = { int64:term; bool:success;
                                 int64:current_idx; int64:first_idx; };
pub struct:InstallSnapshot   = { int64:term; int32:leader;
                                 int64:last_idx; int64:last_term;
                                 List<Member>:members; buffer:data; };
pub struct:InstallSnapshotResp = { int64:term; bool:success;
                                   int64:last_idx; };

pub enum:PeerMsg = {
    RequestVote(RequestVote);
    RequestVoteResp(RequestVoteResp);
    AppendEntries(AppendEntries);
    AppendEntriesResp(AppendEntriesResp);
    InstallSnapshot(InstallSnapshot);
    InstallSnapshotResp(InstallSnapshotResp);
};

pub struct:Envelope = { int32:from; int32:to; PeerMsg:msg; };
```

Client submission. `Submit` replaces `raft_recv_entry` plus the
host's polling of `raft_msg_entry_response_committed`: the
reply endpoint rides in the message (D-182), the immediate
outcome is sent on it at once, and the final outcome —
committed, or overwritten by another leader (the C's -1) —
follows on the same endpoint when it is known. The shell (§5)
keeps the pending table; the core reports index outcomes in
`Effects`.

```
pub enum:SubmitResp = {
    Appended(int64);            // the log index assigned
    RefusedNotLeader(int32);    // the known leader, 0 if none
    RefusedCfgBusy;             // CfgInProgress, as a value for submitters
    RefusedBadCfg;              // BadCfgChange, as a value for submitters
    Committed(int64);
    Overwritten(int64);
};

pub struct:Submit = {
    Entry:entry;
    Channel<SubmitResp, 3i32, 2i64>:reply;
};
```

The node mailbox. One channel per node, carrying everything
the node consumes — the language has no `select`
(CONCURRENCY §6.4), so fan-in is one channel with a tagged
union, never several channels polled.

```
pub struct:SnapCmd = { Channel<bool, 3i32, 1i64>:reply; };
    // TakeSnapshot's acknowledgement: true = snapshot stored,
    // false = refused (SnapshotBusy), as a value.

pub enum:NodeMsg = {
    Peer(Envelope);
    Tick(int64);          // elapsed virtual milliseconds
    Submit(Submit);
    TakeSnapshot(SnapCmd);
    CrashNow;             // simulator control: the incarnation ends (§5)
    Shutdown;             // the incarnation ends, cleanly (§5)
};

pub struct:NodeEndpoints = {
    Channel<NodeMsg, 2i32, 64i64>:inbox;
    Channel<Envelope, 2i32, 64i64>:out;
    Channel<SmIn, 2i32, 64i64>:sm;
    Channel<EventIn, 2i32, 64i64>:events;
};
```

The state-machine seam. Apply and snapshot requests share one
channel (fan-in again); the node is told apart from other
senders by `from`. A snapshot request carries its reply
endpoint; the state machine answers with the serialised state
**as of the requested point** — the node sends the `Apply`
messages for everything up to that point first, and the state
machine processes its channel in order, so the ordering is
the guarantee.

```
pub struct:ApplyItem = { int64:idx; Entry:entry; };

pub struct:SnapReq = {
    int64:last_idx;
    int64:last_term;
    List<Member>:members;
    Channel<SnapData, 3i32, 1i64>:reply;
};

pub struct:SnapData = { buffer:data; };

pub enum:SmMsg = { Apply(ApplyItem); SnapReq(SnapReq); };
pub struct:SmIn  = { int32:from; SmMsg:msg; };
```

Events. What the C reports through `notify_membership_event`,
`node_has_sufficient_logs` and the `log` callback becomes
tagged values on one channel. `Log` carries a code, not a
formatted string: the C's ~30 `__log` sites become a small
table of codes in the core part's notes, so the hot path
formats nothing.

```
pub enum:Event = {
    Membership(int32, bool);   // node id, true = added / false = removed
    SufficientLogs(int32);     // a non-voting node has caught up (§6, R10)
    LeaderChanged(int32);      // the known leader, 0 = none
    Log(int32);                // a code from the core part's table
};

pub struct:EventIn = { int32:from; Event:event; };
```

Effects — the core's only way to ask for anything. Produced by
every §4 handler; executed by the shell in list order after
the handler returns (and therefore after every store call the
handler made — this is what makes the durability ordering of
§2 structural rather than a promise).

```
pub struct:Effects = {
    List<Envelope>:send;       // peer messages, via the out channel
    List<SmIn>:sm;             // applies and snapshot requests
    List<EventIn>:events;      // notifications
    List<int64>:committed;     // indexes that became committed this call
    List<int64>:overwritten;   // indexes truncated away this call
};
```

The seeded RNG. The C draws election jitter from process-global
`rand()`, never seeded (cross-read §4). The port's generator is
per node, seeded from `Config`, and is the only source of
randomness in the protocol. The contract fixes determinism,
not the algorithm: same seed, same sequence, on every build.

```
pub struct:Rng = { int64:state; };

pub func:rng_new = Rng(int64:seed) never fails;
pub func:rng_below = int64(Rng->:r, int64:bound) never fails;
    // A value in [0, bound); bound must be > 0.
```

## 2. `raft_store` — persistence (the durability contract)

Ports the C's seven durability callbacks (`persist_term`,
`persist_vote`, `log_offer`, `log_poll`, `log_pop`, `log_clear`
and the snapshot metadata setters) as synchronous functions on
one struct. May import: `raft_common`.

**The ordering rule** (the C's contract is "durable before the
call returns"; the port keeps it verbatim): a store function
returns only when the change is durable. Core handlers call
the store synchronously, and effects are executed after the
handler returns (§1), so **no vote grant, no AppendEntries
success, no RequestVote and no snapshot response is ever
emitted before the persist it depends on has completed.**
Making persistence a separate task would force every one of
those sends to wait on an acknowledgement instead; the
synchronous form keeps the C's ordering by construction, and
it is the form this contract adopts. (The shell holds the
store's mutex across each handler call — §5 — because mutex
acquisition is `async` and the core is not; the store functions
themselves take the store by pointer and never lock.)

The store is two things at once, as in the C: the durable
image (term, vote, the entry mirror, the snapshot) and, in the
simulator, the disk — what survives a crash is exactly what an
image read returns. The in-memory implementation in this part
is the simulator's; a file-backed implementation behind the
same functions is a later part (PLAN.md decision 8).

```
pub struct:Store = {
    int64:term;
    int32:vote;               // -1 = none, as in the C
    List<Entry>:entries;      // the mirror: entries[i] is log index base+1+i
    int64:base;               // the last compacted index the mirror knows
    bool:has_snapshot;
    int64:snap_idx;
    int64:snap_term;
    List<Member>:snap_members;
    buffer:snap_data;
};

pub func:store_new = Store() never fails;
    // An empty store: term 0, vote -1, no entries, no snapshot.

pub func:store_image = Store(Store->:s) never fails;
    // A by-value copy of the whole durable image. Entry payloads
    // and the snapshot data are fresh buffers holding the same
    // bytes. This copy is the restart boundary (§5): an
    // incarnation is built from an image and from nothing else.

pub func:persist_term = NIL(Store->:s, int64:term);
    // Sets the term and clears the vote to -1, durably and
    // atomically, before returning (the C's persist_term).
    // May fail: StoreFailed.

pub func:persist_vote = NIL(Store->:s, int32:vote);
    // May fail: StoreFailed.

pub func:store_offer = NIL(Store->:s, Entry->:e, int64:idx);
    // Persists the entry at idx, which must be the mirror's next
    // index. The store keeps its own copy of the payload; the
    // caller's entry is borrowed. (The C lets the host replace
    // entry->data inside log_offer; an owned copy on this side
    // of the call is the same fact, stated plainly.)
    // May fail: StoreFailed.

pub func:store_poll = NIL(Store->:s);
    // Deletes the oldest mirrored entry (compaction).
    // May fail: StoreFailed.

pub func:store_pop = NIL(Store->:s);
    // Deletes the newest mirrored entry (conflict truncation).
    // May fail: StoreFailed.

pub func:store_clear = NIL(Store->:s);
    // Deletes every mirrored entry (snapshot load). The
    // snapshot fields are not touched. May fail: StoreFailed.

pub func:store_save_snapshot = NIL(Store->:s, int64:last_idx,
                                   int64:last_term,
                                   List<Member>:members,
                                   buffer:data);
    // Records a taken snapshot; data moves in. The mirror is
    // not compacted by this call — compaction is the log's
    // store_poll sequence, driven by raft_log (§3), so the two
    // copies compact in step. May fail: StoreFailed, OverLimit.
```

Reload does **not** replay through these functions. The C's
host reloads by calling the normal mutators, so every entry it
loads is re-persisted by the callbacks it is loading from
(cross-read §2.1). The port's incarnation instead builds its
log directly from `store_image` (§4, `node_new`), and the
mirror already holds those entries, so nothing is offered
twice.

## 3. `raft_log` — the entry log

Ports raft_log.c. May import: `raft_common`, `raft_store`.

The contract's model of the log is an array with a base: live
indexes are `base+1 .. base+count`, and `base_term` is the term
of the compacted entry at `base`. The C's ring buffer is an
implementation of the same behaviour, with one observable
difference the port deliberately does **not** reproduce: the C
cuts AppendEntries batches at the ring's wrap point
(cross-read §8.2.1). Behind these functions the part may keep
a ring or a re-basing array; the observable behaviour is what
is contracted, and no batch is ever cut for an internal reason
— only by `Limits.max_batch`.

The log fires the store mirror's calls itself, as raft_log.c
fires the callbacks: append offers, compaction polls,
truncation pops. A store failure unwinds the operation that
caused it (the C's rule for `log_offer`: the entry is not
appended).

```
pub struct:Log = {
    List<Entry>:entries;      // entries[i] holds log index base+1+i
    int64:base;               // the last compacted index; 0 = none
    int64:base_term;          // the term of the entry at base; 0 if base == 0
};

pub func:log_new = Log() never fails;

pub func:log_count = int64(Log->:l) never fails;
pub func:log_current_idx = int64(Log->:l) never fails;
    // base + count: the last live index, or base when empty.

pub func:log_append = NIL(Log->:l, Store->:s, Entry:e);
    // Appends e (moved in) at current_idx + 1, firing
    // store_offer. On StoreFailed the entry is not appended and
    // the log is unchanged. May fail: StoreFailed, OverLimit
    // (payload over Limits.max_payload, checked first).

pub func:log_get_copy = Entry(Log->:l, int64:idx);
    // An owned copy of the entry at idx — payload bytes copied
    // into a fresh buffer. Nothing the log holds is ever lent
    // out. May fail: LogRange.

pub func:log_batch_copy = List<Entry>(Log->:l, int64:from_idx,
                                      int32:max);
    // Owned copies of up to max entries starting at from_idx
    // (fewer at the log's end). This is how AppendEntries
    // batches are built. May fail: LogRange (from_idx outside
    // base+1 .. current_idx+1).

pub func:log_term_at = int64(Log->:l, int64:idx);
    // The term of the entry at idx, for idx in base .. current.
    // idx == base answers base_term — including when the log is
    // empty, which is corrected rule R3 (§4): the C answers 0
    // there and loses elections for it. May fail: LogRange.

pub func:log_delete_from = NIL(Log->:l, Store->:s, int64:idx);
    // Conflict truncation: drops idx .. current, firing
    // store_pop per entry, newest first. If a pop fails, the
    // entries already popped stay popped (the C's rule) and the
    // failure propagates. May fail: StoreFailed, LogRange.

pub func:log_poll_to = NIL(Log->:l, Store->:s, int64:idx);
    // Compaction: drops base+1 .. idx, firing store_poll per
    // entry, oldest first; sets base = idx and base_term to the
    // dropped entry's term. May fail: StoreFailed, LogRange.

pub func:log_clear = NIL(Log->:l, Store->:s);
    // Drops every live entry, firing store_clear.
    // May fail: StoreFailed.

pub func:log_load_snapshot = NIL(Log->:l, int64:idx, int64:term)
    never fails;
    // After a clear: base = idx, base_term = term, count 0.
    // The snapshot point becomes the log's floor.
```

## 4. `raft_core` — the protocol state machine

Ports raft_server.c (1,435 lines), raft_node.c (192) and
raft_server_properties.c (269). May import: `raft_common`,
`raft_log`, `raft_store`.

The whole protocol is this part, and it is synchronous: build
a `Node`, feed it messages, ticks and submits, and read the
`Effects`. The C tests' shape — one server, faked peers, state
set directly, outgoing messages captured — is this part's test
shape (cross-read §2.3, §7.1): the `Node` struct is the port's
`raft_private.h`, and tests may set any field of it.

```
pub enum:NodeState = { Follower; Candidate; Leader; };

pub struct:Peer = {
    int32:id;
    int64:next_idx;
    int64:match_idx;
    bool:voting;
    bool:active;
    bool:voting_committed;
    bool:addition_committed;
    bool:has_sufficient_log;
    bool:voted_for_me;        // candidacy bookkeeping (the C's flag word)
};

pub struct:Node = {
    int64:current_term;
    int32:voted_for;          // -1 = none
    NodeState:state;
    int32:leader;             // the known leader's id; 0 = none (the C's NULL)
    Log:log;
    int64:commit_idx;
    int64:last_applied;
    int64:timeout_elapsed;    // one counter, two timers, as in the C (§4 note)
    int64:election_timeout;   // the base value from Config
    int64:election_rand;      // the current randomised timeout, in [t, 2t)
    int64:request_timeout;
    List<Peer>:peers;
    int32:self_id;
    int64:cfg_change_idx;     // the in-flight voting change's own index;
                              // 0 = none (the C's -1, and see R7)
    bool:snapshot_in_progress;
    int64:snap_idx;           // the snapshot point, recorded at begin
    int64:snap_term;
    Rng:rng;
};

pub func:node_new = Node(Config:cfg, Store:img);
    // Builds a node from a store image: term and vote from the
    // image; if the image holds a snapshot, the membership is
    // the snapshot's, the log's floor is the snapshot point,
    // and commit and last-applied start there; the mirrored
    // entries are loaded into the log WITHOUT firing store
    // calls (§2). A fresh image (store_new) yields the C's
    // fresh server: term 0, follower, empty log, no peers —
    // static configuration (adding every node, self included)
    // is the host's, through node_add_peer below, exactly as
    // the C requires raft_add_node for each.
    // May fail: BadConfig.

pub func:node_add_peer = NIL(Node->:n, int32:id, bool:self,
                             bool:voting);
    // Static configuration and snapshot membership loading.
    // Adding an existing non-voting id as voting promotes it
    // (the C's rule). May fail: BadCfgChange, OverLimit
    // (Limits.max_nodes).
```

The handlers. Each takes the store by pointer (the shell
holds the guard; §5) and appends to `fx`. None of them sends,
applies or reports anything except through `fx`.

```
pub func:node_on_peer = NIL(Node->:n, Store->:s, Envelope:env,
                            Effects->:fx);
    // Dispatches on env.msg to the six peer-message handlers:
    // the four C recv functions, plus InstallSnapshot and its
    // response. Responses the C builds through out-parameters
    // are appended to fx.send addressed to env.from.
    // May fail: StoreFailed, OverLimit (an AppendEntries or
    // InstallSnapshot over the limits is refused before any
    // allocation; the refusal is also answered in-protocol
    // where the protocol has an answer — an AE is answered
    // success = false — and OverLimit is for the host's log).

pub func:node_on_tick = NIL(Node->:n, Store->:s,
                            int64:elapsed_ms, Effects->:fx);
    // raft_periodic: advances timeout_elapsed, runs the
    // election timer (followers and candidates) or the
    // heartbeat timer (leaders), and applies newly committed
    // entries (apply is lazy, as in the C: commit and apply
    // are separate events, and applies are emitted here, in
    // index order, through fx.sm). May fail: StoreFailed.

pub func:node_on_submit = SubmitResp(Node->:n, Store->:s,
                                     Entry:e, Effects->:fx);
    // raft_recv_entry. On a leader: appends (firing the store
    // through the log) and returns Appended(idx); the entry is
    // replicated by the usual AE paths. On a non-leader:
    // RefusedNotLeader(leader). A config entry is checked
    // against R6 and the membership rules below before it is
    // appended; refusals are the Refused* values, not errors —
    // the submitter is another task, and refusal is its normal
    // case. May fail: StoreFailed, OverLimit.

pub func:node_on_take_snapshot = NIL(Node->:n, Store->:s,
                                      Effects->:fx);
    // Begins a snapshot at the current commit point: refuses
    // (as the SnapCmd acknowledgement value, §5) when one is in
    // progress or there is nothing past the log's base to
    // compact (the C's rules). Applies everything up to
    // commit_idx (through fx.sm), records (snap_idx,
    // snap_term), and appends the SnapReq to fx.sm. While a
    // snapshot is in progress the node starts no elections and
    // refuses voting changes, as the C does; messages are
    // still processed and commit still advances — which is
    // exactly why R2 is stated the way it is.
    // May fail: StoreFailed.

pub func:node_on_snapshot_data = NIL(Node->:n, Store->:s,
                                     SnapData:d, Effects->:fx);
    // Completes the snapshot begun above: saves the bytes and
    // membership through store_save_snapshot and compacts the
    // log TO THE SNAPSHOT POINT (R2). On a leader, peers whose
    // next_idx fell behind the point are sent InstallSnapshot
    // through fx.send. May fail: StoreFailed, OverLimit.
```

Read-only queries (the C's getters, trimmed to what the shell,
the simulator and the tests use): `node_state`, `node_term`,
`node_commit`, `node_last_applied`, `node_leader`,
`node_peer` (a copy of a `Peer` by id), `node_is_voting`. All
`never fails`; an unknown peer id is answered with the
zero `Peer` whose `id` is 0.

### The corrected rules (PLAN.md decision 3: fix, don't copy)

Each rule names the cross-read finding it answers. The port's
tests state the rule and the reason wherever behaviour differs
from the C; a test that merely mirrors the C at one of these
points is a defect in the test.

- **R1 — commit only what the message carried** (8.2.1). On a
  successful AppendEntries the follower sets
  `commit = min(leader_commit, prev_idx + entries received)`,
  the index of the last entry *this* message checked — the
  paper's Figure 2 rule — never the whole log's last index.
  A follower holding a stale suffix past the batch commits
  none of it.
- **R2 — compact to the snapshot point** (8.2.2).
  `node_on_snapshot_data` polls the log to `snap_idx` recorded
  at begin, never to the current `commit_idx`, however far
  commit advanced while the snapshot was built.
- **R3 — an empty log's last term is the snapshot's** (8.2.3).
  Via `log_term_at(base)` (§3). A fully compacted node can
  still be elected.
- **R4 — one peer's failure suppresses nobody** (8.2.4).
  Sending to all peers is the core emitting one `Envelope`
  per peer into `fx.send`; the shell's per-envelope outcome
  cannot reach back into the list. There is no
  send-to-all function to stop early.
- **R5 — snapshot install persists its term** (8.2.5).
  Installing a snapshot whose point is newer than the node's
  own: the node first adopts `term = max(current_term,
  snap_term)` and the cleared vote **through `persist_term`**,
  then clears and re-floors the log, raises commit and
  last-applied to the point, replaces the membership, and
  only then emits `InstallSnapshotResp`. A snapshot whose
  point is not newer is answered `success = false`. The term
  never moves backwards, in memory or on disk, and the two
  never disagree.
- **R6 — a leader commits its own term before configuring**
  (8.2.8, 6.2 item 1). On becoming leader the node appends a
  no-op entry (kind Normal, empty payload, id 0) in its own
  term. A config submit while no entry of the leader's
  current term is committed is refused `RefusedCfgBusy`.
- **R7 — the in-flight marker names the change itself**
  (8.2.6, 6.2 item 3). `cfg_change_idx` is set to the change
  entry's own index on every path — leader append, follower
  ingest, reload — and clears when that entry applies or is
  truncated. (The C sets it one low on followers and during
  reload.)
- **R8 — self-removal is defined** (8.2.7, 6.2 item 4). When
  a node's own Remove entry applies: it emits
  `Event.Membership(self, false)`, steps down if it leads,
  clears its known leader if it removed the leader, and its
  incarnation ends (§5 drains the effects first). Peers are
  values in a list; removal is list removal, and no record is
  freed from under a live reference because there are no
  references.
- **R9 — commit counts voters only** (6.2 item 5). The
  leader's commit count starts from its own vote **only if
  it is itself voting**; the C starts at 1 unconditionally
  and over-counts after a self-demotion.
- **R10 — follow-ups come from outside** (cross-read §4,
  re-entrancy). The C's hosts submit entries from inside
  callbacks (the simulator submits ADD_NODE from inside
  `node_has_sufficient_logs`, and REMOVE from inside
  `applylog`). The core never enqueues work to itself: it
  reports `Event.SufficientLogs` and applies, and the *host*
  (in the simulator, the driver) submits the follow-up entry
  as a fresh `Submit`. Handlers are never re-entered.

### Membership rules (the rest of cross-read §6, as contracted)

The four steps take effect **on append**, as in the C, with
commit tracked in the peer flags. Only AddVoting and Demote
are *voting changes*: one may be in flight
(`cfg_change_idx`), and a second is refused
(`RefusedCfgBusy`). AddNonVoting and Remove are not gated in
the C and stay ungated, with one exception — **demote before
remove is enforced at submit**: a Remove for a node that is
currently voting fails `BadCfgChange` (the C enforces nothing,
6.2 item 2, and a remove of a voter silently shrinks the
voting set outside the one-change rule). The enforcement is
at the leader's submit path, where changes are born; an entry
arriving by AppendEntries is applied as written, because log
consistency is not negotiable per-entry — a port-conformant
leader cannot have produced it.

Join is AddNonVoting, catch-up, then AddVoting (triggered by
the host on `SufficientLogs`, R10). Leave is Demote, then —
when the demotion applies on the leader — Remove (submitted
by the host, as the simulator's host does). A node's own
Demote applying does not end it; its own Remove applying
does (R8).

## 5. `raft_node` — the task shell and the supervisor

New code; the C's host event loop, made a task. May import:
`raft_common`, `raft_core`, `raft_store`.

The shell owns the endpoints and the store guard, and nothing
else: it holds no protocol state of its own. (Mutex
acquisition is `async`, CONCURRENCY §9, and the core is
synchronous — so the guard lives here, held across each
handler call and across nothing else. The store functions of
§2 are called by the core through the lent store pointer.)

```
pub async func:node_incarnation = NIL(
    Config:cfg, int32:gen,
    NodeEndpoints:ep, Mutex<Store, 1i32>->:store,
    Channel<LifeMsg, 3i32, 4i64>:life);
    // One life of one node. Builds its Node from store_image
    // (under the guard), sends LifeMsg.Up(gen) on life, then
    // loops on ep.inbox:
    //   Peer(env)   -> node_on_peer;   Tick(ms) -> node_on_tick;
    //   Submit(s)   -> node_on_submit; the immediate SubmitResp
    //                  is sent on s.reply at once, and if it was
    //                  Appended the shell records (idx, s.reply)
    //                  in its pending table;
    //   TakeSnapshot(c) -> node_on_take_snapshot; the SnapReq
    //                  effect, when executed, is paired with one
    //                  awaited SnapData on the request's reply
    //                  endpoint, answered by node_on_snapshot_data;
    //                  c.reply receives the outcome;
    //   CrashNow    -> LifeMsg.Down(gen, true) is sent and the
    //                  incarnation returns;
    //   Shutdown    -> LifeMsg.Down(gen, false) and it returns.
    // After every handler: the effects are executed in order —
    // fx.send onto ep.out, fx.sm onto ep.sm, fx.events onto
    // ep.events — and fx.committed / fx.overwritten are matched
    // against the pending table, whose submitters receive
    // Committed / Overwritten on their reply endpoints.
    // A recv that fails ChannelClosed is Shutdown by another
    // road (the driver closes the mailbox at the run's end).
    // A recv that fails DeadlineExceeded is the backstop
    // firing: the incarnation loops and waits again, taking
    // no protocol action (virtual time did not move).
    // When R8 ends the node (its own Remove applied), the
    // incarnation drains the effects, sends
    // LifeMsg.Down(gen, false) and returns.

pub enum:LifeMsg = { Up(int32); Down(int32, bool); };
    // (generation, and for Down: true = crashed, false = ended)

pub async func:node_supervisor = NIL(
    Config:cfg, NodeEndpoints:ep,
    Mutex<Store, 1i32>->:store,
    Channel<LifeMsg, 3i32, 4i64>:life);
    // Owns the incarnation counter. Spawns node_incarnation
    // (drop), and on Down(gen, crashed = true) spawns the next
    // generation; on Down(gen, false) it does not. Its loop
    // ends when the life channel closes and drains — the
    // driver closes the channels at the run's end, and scope
    // exit joins every task under the executor's deadline
    // (D-062), which is the whole teardown story. The store
    // mutex is the driver's (§7): the supervisor lends it to
    // each incarnation in turn and never touches the store
    // itself.
```

**The crash model.** A crash is an incarnation returning: its
frame — the `Node`, the pending table, every volatile field —
ceases to exist, and the next incarnation is built from
`store_image` alone. Crashes are delivered as `CrashNow`
messages, so in this version a crash lands at a message
boundary, never mid-handler (PLAN.md decision 6). A Nitpick
trap is *not* a modeled crash: a trap is a whole-program event
(CONCURRENCY §10, D-063) and ends the run as a failure.

## 6. `raft_net` — the network task

New code; the transport half of virtraft2, rebuilt on
channels. May import: `raft_common`.

One task owns all delivery. Nodes send `Envelope`s to its
inbox (their `out` channel *is* this inbox — fan-in, one
channel); it holds each message in a per-directed-link queue
and delivers into the destination's mailbox when the message
falls due. Because there is no `select`, the tick that paces
delivery also arrives on this inbox, and the broadcast of that
tick to the nodes happens *after* the deliveries it paces —
so within one virtual instant, every delivery for time *t* is
in its mailbox before any node processes `Tick(t)`.

```
pub struct:FaultCfg = {
    int32:loss_pct;       // 0..100 per message
    int32:dupe_pct;       // 0..100; a delivered message is duplicated
    int32:max_delay_ms;   // delivery delay is drawn in [0, max_delay_ms]
    bool:reorder;         // shuffle each tick's due set before delivery
};

pub enum:NetMsg = {
    Send(Envelope);
    Tick(int64);                    // elapsed virtual milliseconds
    LinkDown(int32, int32);         // (from, to): one-way, as in virtraft2
    LinkUp(int32, int32);
    SetFaults(FaultCfg);
};

pub async func:net_run = NIL(
    Channel<NetMsg, 2i32, 128i64>:inbox,
    List<Channel<NodeMsg, 2i32, 64i64>>:mailboxes,
    FaultCfg:faults, int64:seed);
    // mailboxes[i] is node i+1's inbox endpoint; the list is
    // fixed at spawn (nodes are configured, not discovered).
    // On Send(env): if the directed link env.from -> env.to is
    // down, the message is dropped (and counted). Otherwise the
    // loss draw may drop it; surviving messages are queued
    // with due = now + a delay draw; the duplication draw may
    // queue a second copy. On Tick(ms): now += ms; the due set
    // is collected, shuffled with the run's RNG when reorder
    // is on, and delivered — a send of NodeMsg.Peer(env) into
    // mailboxes[env.to - 1] with a delivery deadline; a failed
    // delivery (a full or closed mailbox) keeps the message
    // queued for the next tick, so delivery is at-least-once
    // and duplicates are the protocol's problem, exactly as
    // the C's README requires of its transport. Then
    // NodeMsg.Tick(ms) is broadcast to every mailbox.
    // Every draw — loss, delay, duplication, shuffle — comes
    // from the one Rng seeded at spawn, in a fixed order, so a
    // run is a function of its seed and its command script.
    // The loop ends when the inbox closes and drains.
```

## 7. `raft_sim` — the cluster driver and checker

New code; the checking half of virtraft2, plus the harness
roles its host callbacks played. May import: `raft_common`,
`raft_store`, `raft_node`, `raft_net`.

The driver is the clock, the client, the membership host and
the referee. It creates every channel, every node's store
mutex and endpoints, spawns the network task, the supervisors
and the state-machine task, and then runs a bounded loop: the
tick budget is the loop's measure, its value taken from the
run configuration (the defended-cap rule: the number comes
from the run, and the reason sits on the line above the loop).

```
pub struct:SimConfig = {
    int32:nodes;
    int64:seed;
    int64:tick_ms;        // virtual milliseconds per tick
    int64:ticks;          // the run's length — the loop's measure
    Config:node_cfg;      // per-node Configs are derived (id, seed)
    FaultCfg:faults;
    int64:stall_limit;    // ticks without apply progress = a failure
};

pub struct:SimReport = {
    bool:ok;
    int32:fail_code;      // 0 when ok; otherwise the invariant that failed
    int64:ticks_run;
    int64:applied_total;
};

pub async func:run_cluster = SimReport(SimConfig:cfg);
    // Builds the cluster, runs it, and returns the report.
    // Each tick: NetMsg.Tick goes to the network; the script's
    // actions for this tick (submits, partitions healed or
    // opened, crashes, snapshot commands, membership steps) are
    // issued; events are drained and acted on — SufficientLogs
    // submits the AddVoting step, an applied own-Demote on the
    // leader submits the Remove step (R10: the follow-ups the
    // C took from inside callbacks, taken here from outside).
    // At the end the channels are closed, the scopes join, and
    // the final store images are read for the report's checks.

pub async func:sm_run = NIL(Channel<SmIn, 2i32, 64i64>:inbox,
                            Channel<CheckMsg, 3i32, 64i64>:checks);
    // The state machine every node applies to — one task, one
    // channel, all nodes (fan-in). It keeps each node's applied
    // log and checks at apply time: the index is the next
    // expected; an index applied anywhere has the same term
    // and entry id everywhere it is applied (log matching /
    // state-machine safety); entry ids increase along each
    // log. A violation is sent on checks and the run fails.
    // SnapReq is answered with the node's applied state
    // serialised (the entries' ids and terms — the sim's state
    // is the log itself), as of the requested point, which the
    // channel's order guarantees (§1).
```

**Invariants the run is judged by** (checked by the driver and
`sm_run` together, reported in `SimReport`): election safety
**per term over the whole run** — the driver keeps the history
of `LeaderChanged` events, and two leaders in one term at any
points in the run fail it, not only two alive at once;
log matching and state-machine safety at apply; committed
entries are never lost, including across crash/restart (the
final store images and applied logs are compared at the end);
no stall past `stall_limit` while a submit is uncommitted;
and no trap, ever — a trap is the run failing, with the
failsafe's exit as the evidence.

**The failsafe census.** The driver's `failsafe` names every
error a run can reach: the §1 constants (`NotLeader`,
`CfgInProgress`, `BadCfgChange`, `BadConfig`, `SnapshotBusy`,
`OverLimit`, `StoreFailed`, `LogRange`), the prelude's channel
errors (`ChannelClosed`, `DeadlineExceeded`, `StaleHandle`)
and the runtime set (`IntOverflow`, `OutOfBounds`,
`HeapOom`, `HeapBadRequest`, `WildLeak`, `StackExhausted`,
`MachineFault`, `Unreachable`, `DecreasesViolated`,
`LimitViolated`). A `(*)` arm does not discharge the census
(REACH-002); each is named, and an unlisted error reaching the
failsafe is a contract defect, reported as such.

## Import graph

```
raft_sim  -> raft_common, raft_store, raft_node, raft_net
raft_node -> raft_common, raft_core, raft_store
raft_net  -> raft_common
raft_core -> raft_common, raft_log, raft_store
raft_log  -> raft_common, raft_store
raft_store -> raft_common
raft_common -> (nothing)
```

One seam, as in the PNG project: parts 0–4 are the library a
host embeds — it supplies the endpoints, the store and the
state machine, and drives ticks — and parts 5–6 are the
workshop's own transport and referee, which a real host
replaces with its network and its application.
