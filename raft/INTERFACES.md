# Raft — the interface contract

By Muse Wonder (Meta), project manager. Draft, Mon 2026-12-07 —
for management's review; not yet frozen. Revised the same day
against management's review of PR #17, and again Tue 2026-12-08
against the second read (items 2 and 4 corrected in their
mechanics; findings F1–F7 answered), and a third time that day
against the third read (six short edits in the snapshot,
restart, teardown and error-policy text; see the replies on
the PR for the item-by-item record), and a fourth time Tue
2026-12-08 against management's ruling on the contract stub
build (PR #18): the DEF-454 route-around for the two
peer-message fields plus `SnapReq.members` that would
carry a `List` (D3), the clone-spelled
never-drop sends (D4), the endpoint type fix (D1), the
`cfg` → `conf` rename (D2), FaultCfg.max_delay_ms widened
from int32 to int64 in the move to §1, and the stub
build's seven settled items adopted in place of the
OPENs they stood behind. Revised Fri 2026-12-11 with the
common part's delivery: the encodings gain their signatures
and their error identity, and Limits gains its callable
boundary — the two gaps the seam tests' cold read named,
left with this part to settle (the settlement note in §1). Companion to `PLAN.md`.
Compiler pin `9fab5690`; signatures use that pin's Nitpick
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
  constants its functions may raise. **Refusals are values,
  not errors — the one rule, with no exceptions in this
  contract**: a vote not granted, an AppendEntries that fails
  the log check, a submit to a non-leader, a second voting
  change, an illegal change, a snapshot already in progress —
  each is a field or a variant of a response value, exactly as
  the C returns them in its response structs and return codes.
  No `error:` constant names a protocol refusal; the §1 set is
  only what is left when refusals are values: unusable
  configuration, a stated limit exceeded, a durability
  failure, a log index out of range.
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
  cross-read §3, callback 2 — and the port does not). Two
  peer-message fields plus `SnapReq.members` would
  naturally carry a `List` (a batch of entries, member
  lists); at this pin a `List` cannot be a
  channel element (DEF-454), so those fields are encoded
  `buffer`s — §1 states the encodings where the fields are
  declared, and `List` itself stays inside the nodes.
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
  core calls, which wait for nothing. The stub build settled
  the numbers: they were refused nowhere the compiler could
  judge them, the incarnation's pattern at these numbers
  passes the lock check, and the second stub build confirms
  them over the whole topology. If a future checker refuses
  any of these numbers, the numbers move — the topology
  does not.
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

pub error:BadConfig;      // a Config/Limits value is unusable (election timeout 0,
                          // cluster of 0, a limit of 0 where 0 is meaningless,
                          // max_snapshot below max_payload plus the 29-byte
                          // entry header, a repeated bootstrap id, no
                          // voting member)
pub error:OverLimit;      // a stated limit (PLAN.md) is exceeded — checked before the
                          // data is stored or acted on; where a size is known
                          // without parsing, before unpacking
pub error:StoreFailed;    // the store refused a durability operation
pub error:LogRange;       // a log index outside the live range reached raft_log
pub error:Malformed;      // a packed buffer (the encodings below) is not
                          // well-formed — the settlement note at the encodings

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
    List<Member>:bootstrap;
                          // the static initial membership, self included,
                          // for a founding node.
                          // The base membership whenever the store image
                          // holds no snapshot: node_new starts from it and
                          // replays the log's membership entries on top
                          // (§4) — a fresh image is the special case where
                          // the replay is empty. Only a snapshot image
                          // overrides it. Only id and voting are read; the
                          // flags are set committed.
};
```

The Limits boundary (settled with the common part,
2026-12-11). The declarations above state the limits and
BadConfig's grounds, but as first written no callable check
existed — OverLimit's "checked before allocation" had no
enforcement point. These functions are that boundary; a
sender runs the batch and payload checks before packing. A
receiver unpacks first — unpack allocates no more than the
received buffer it was handed — and runs the batch and
payload checks on the unpacked list before storing or
acting on it; where a size is known without parsing (an
InstallSnapshot's byte count and member count), the
snapshot check runs before unpacking. (Settled in this
form on Duet's review, finding 2: an AppendEntries' entry
count and payload lengths are only known by parsing, so no
callable check could run on them before unpacking.)

```
pub func:config_check = NIL(Config->:config);
    // Fails BadConfig on exactly the grounds the error's
    // declaration names — an election timeout of 0, a cluster
    // of 0, a limit of 0 where 0 is meaningless, max_snapshot
    // below max_payload plus the 29-byte entry header (an
    // entry accepted at the payload limit could then never
    // be batched: batches are cut by payload plus 29 per
    // entry against max_snapshot, §3, so replication would
    // stall at that entry silently), a repeated bootstrap
    // id, no voting member — plus the id
    // range stated above (ids are 1..max_nodes, 0 means
    // "none"), applied to the node's own id and to every
    // bootstrap member, and a heartbeat interval of 0,
    // refused as the port's choice: in the C a 0 request
    // timeout only means a heartbeat on every periodic call
    // (wasteful, not broken), and the port refuses it rather
    // than run such a configuration. A joining node (§4)
    // legitimately starts outside the founding membership,
    // so the node's own id NOT being in bootstrap is not a
    // ground (management's ruling, 2026-12-11).

pub func:limits_check_payload = NIL(Limits:lim, int64:payload_len);
pub func:limits_check_batch = NIL(Limits:lim, int64:entry_count,
                                  int64:encoded_bytes);
pub func:limits_check_snapshot = NIL(Limits:lim, int64:snapshot_bytes);
pub func:limits_check_nodes = NIL(Limits:lim, int64:node_count);
    // Each fails OverLimit when its size is negative or past
    // the stated limit, and only then; at the limit passes.
    // The batch check admits by count and by bytes together:
    // PLAN.md's limits table cuts a batch by bytes as well as
    // by count and lets no peer message exceed the snapshot
    // limit, so the byte cap is max_snapshot — the Limits
    // struct carries no separate batch-bytes field. The byte
    // argument is the ENCODED size: callers pass payload plus
    // 29 per entry, the measure §3 cuts a batch by, so the
    // sender's cut and the receiver's check on the unpacked
    // list are one measure (management's ruling, 2026-12-12).
```

Entries. The C's `raft_entry_t` is `{term, id, type, data:
{void*, len}}`; the port's entry is typed where the C is not.
The membership target is a field, not a payload encoding — the
C's `log_get_node_id` callback exists only because the library
cannot read its own entries' payloads, and it disappears here.

```
pub enum:EntryKind = { Normal; NoOp; AddNonVoting; AddVoting; Demote; Remove; };

pub struct:Entry = {
    int64:term;
    int64:id;          // host-chosen identity, as in the C (the log fuzzer
                       // and the simulator's checks rely on it); meaningful
                       // for Normal entries only — the election no-op is
                       // its own kind (NoOp, R6 in §4), not an id
    EntryKind:kind;
    int32:node;        // the membership target for the membership kinds
                       // (AddNonVoting, AddVoting, Demote, Remove);
                       // 0 for Normal and for NoOp, which targets nothing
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
                                 buffer:entries; };
pub struct:AppendEntriesResp = { int64:term; bool:success;
                                 int64:current_idx; int64:first_idx; };
pub struct:InstallSnapshot   = { int64:term; int32:leader;
                                 int64:last_idx; int64:last_term;
                                 buffer:members; buffer:data; };
pub struct:InstallSnapshotResp = { int64:term; bool:success;
                                   int64:last_idx; };
    // last_idx is the snapshot point the responder now holds:
    // the installed point when success is true, and the
    // responder's own point when it is false (stale, R5) —
    // for a refusal because the point is behind last_applied,
    // the greater of its snapshot point and last_applied, so
    // the leader resumes where the follower already is (§4,
    // R5). The leader resumes AppendEntries from it either
    // way.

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

The encodings. Two peer-message fields plus
`SnapReq.members` would naturally carry a
`List` — `AppendEntries.entries` and `InstallSnapshot.members`
(and `SnapReq.members` below) — and at this pin they cannot:
the compiler reads `List`'s owning internal pointer as a
borrow and refuses any `List` in a channel element
(DEF-454, widened; stub build 1, D3). So the fields are
`buffer`s holding packed records, and `List` stays inside
the nodes — the sender packs from its list, the receiver
unpacks into its own:

- `AppendEntries.entries`: the batch's entries in log
  order, each as a 29-byte header — term (i64, bytes
  0–7), id (i64, bytes 8–15), kind (one byte, byte 16),
  node (i32, bytes 17–20), payload length (i64, bytes
  21–28) — then the payload bytes, from byte 29.
  Integers are big-endian. The kind byte names the
  entry's `EntryKind` variant in declaration order:
  0 = Normal, 1 = NoOp, 2 = AddNonVoting, 3 = AddVoting,
  4 = Demote, 5 = Remove.
- `InstallSnapshot.members` and `SnapReq.members`: the
  members as fixed 8-byte records — id (i32, big-endian),
  then voting, active, voting_committed and
  addition_committed as one byte each (1 = true,
  0 = false; a byte above 1 is a malformed buffer).

Unpack fails closed: only the port's own pack produces
these buffers, so a malformed one — a length field that
runs past the buffer's end, a bool byte above 1 — is a
contract defect, relayed as F5 says.

The encodings' signatures (settled with the common part,
2026-12-11 — §1 as first written stated the formats but
declared no signatures and no malformed-input error
identity, a gap the seam tests' cold read named):

```
pub func:entries_pack = buffer(List<Entry>->:es) never fails;
pub func:entries_unpack = List<Entry>(buffer:packed);
    // May fail: Malformed.
pub func:members_pack = buffer(List<Member>->:ms) never fails;
pub func:members_unpack = List<Member>(buffer:packed);
    // May fail: Malformed.
```

Unpack validates the whole buffer before allocating
anything — a truncated header or record, a payload length
negative or running past the buffer's end, a kind byte
above 5, a flag byte above 1, a member buffer whose length
is not a multiple of 8 — so no allocation is ever sized by
an unchecked length field. Pack stays `never fails`: the
sender admits a batch with `limits_check_batch` first (the
Limits boundary above); the encoding itself carries no
limit. One consequence at this pin, recorded in the common
part's notes: the failsafe census (REACH-002) is
module-granular, so every program importing raft_common
names BadConfig, OverLimit and Malformed in its failsafe,
whether or not it calls a fallible function.

This encoding is the DEF-454 route-around, not a design
preference: when the compiler row lands, the three fields
go back to `List<Entry>` / `List<Member>` in one revision.
Message meaning and topology do not change in the
revert; the revert also removes this encoding section,
the Conventions paragraph on the encoded fields, the §3
packing sentence and the hand-clone helpers of §5.

Client submission. `Submit` replaces `raft_recv_entry` plus the
host's polling of `raft_msg_entry_response_committed`: the
reply endpoint rides in the message (D-182), the immediate
outcome is sent on it at once, and the final outcome —
committed, overwritten, or unknown after a snapshot
install replaced it (section 4, R5) — follows on the same
endpoint when it is known. A final outcome is decided
only by commitment (section 4): Committed when the entry
at the submit's index commits with the submit's term,
Overwritten when a different entry commits at that index.
A truncation alone decides nothing — an entry truncated
on one node can still commit through another leader (the
paper's Figure 8) — so until commitment decides it, no
final answer is sent. The shell (§5)
keeps the pending table; the core reports index outcomes in
`Effects`.

```
pub enum:SubmitResp = {
    Appended(int64);            // the log index assigned
    RefusedNotLeader(int32);    // the known leader, 0 if none
    RefusedCfgBusy;             // a voting change is already in flight
    RefusedBadCfg;              // the change itself is illegal (remove of a
                                // voter, unknown or duplicate node)
    RefusedOverLimit;           // the submission exceeds a stated limit;
                                // refused at once, nothing is appended
                                // (section 5)
    Committed(int64);           // the entry at this index committed
                                // with the submit's term (section 4)
    Overwritten(int64);         // a different entry committed at this
                                // index (section 4); decided only at
                                // commitment, never by truncation
    Unknown(int64);             // the entry left the log without a
                                // deciding mark — replaced by an
                                // installed snapshot (section 4, R5),
                                // or displaced by a new append at
                                // its index (section 5); this node
                                // cannot tell whether it was applied
};

pub struct:Submit = {
    Entry:entry;
    Channel<SubmitResp, 3i32, 2i64>:reply;
};
    // Reply-channel policy: one channel per Submit, created by
    // the submitter, never shared between submits. Exactly two
    // sends ever ride it — the immediate outcome and the final
    // one — which is its CAP; and the receiver drains reply
    // channels while it waits (in the simulator, the driver
    // drains them at the barrier, §7), so a full reply channel
    // can never wedge a node short of its TickAck.
```

The node mailbox. One channel per node, carrying everything
the node consumes — the language has no `select`
(CONCURRENCY §6.4), so fan-in is one channel with a tagged
union, never several channels polled. A channel is
reclaimed at its creating scope's exit — function, block
or loop-body iteration; an endpoint kept past that scope
answers `StaleHandle`, and a `gives` factory moves the
reclaim to the caller function's exit — a channel the
factory makes inside a loop lives to the caller
function's exit, not to the iteration's end. (Settled
by the stub build against the compiler as built;
CONCURRENCY §6.5's text says otherwise and is stale —
the compiler manager has the note.)

```
pub struct:SnapCmd = { Channel<bool, 3i32, 1i64>:reply; };
    // TakeSnapshot's acknowledgement: true = snapshot stored,
    // false = refused (one already in progress) or superseded
    // before it completed, as a value (§5). The issuer awaits
    // the answer before doing anything else (in the simulator
    // it is a barrier-point action, §7), so the CAP-1 reply
    // can never wedge the node either.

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
    Channel<NetMsg, 2i32, 128i64>:out;
    Channel<SmIn, 2i32, 64i64>:sm;
    Channel<EventIn, 2i32, 64i64>:events;
};
```

The node's inbox and the net's mailbox list (§6) are one
channel type; their shared capacity has the one name in
this contract: MAILBOX_CAP, 64. At this pin a channel's
capacity is part of the type's identity and the type
position takes a literal (TYPE-016), so both declarations
write the literal 64i64, and the net's per-window delivery
attempts (§6) are bounded by the same number, by this
contract. A seam case fills a mailbox and counts exactly
MAILBOX_CAP deliveries in a window, so the literal and the
bound cannot drift apart silently. (Management's ruling,
2026-12-12.)

The network's types, declared here with the other shared
types: the `out` endpoint above is the net task's inbox
(§6) — one channel type, `Channel<NetMsg, 2i32, 128i64>`,
named in both places, so the wiring agrees by construction.
(The first draft typed `out` as a channel of bare
`Envelope`s and the inbox as a channel of `NetMsg`, and no
spelling joined the two — stub build 1, D1.) The node wraps
each peer message it sends as `NetMsg.Send(env)`.

```
pub struct:FaultCfg = {
    int32:loss_pct;       // 0..100 per message
    int32:dupe_pct;       // 0..100; a delivered message is duplicated
    int64:max_delay_ms;   // delivery delay is drawn in [0, max_delay_ms]
    bool:reorder;         // shuffle each tick's due set before delivery
    int64:link_queue_max; // bytes queued per directed link (§6)
};

pub enum:NetMsg = {
    Send(Envelope);
    Tick(int64);                    // elapsed virtual milliseconds
    LinkDown(int32, int32);         // (from, to): one-way, as in virtraft2
    LinkUp(int32, int32);
    DropPeer(int32);                // a node has left the cluster (§7)
    SetFaults(FaultCfg);
};
```

The state-machine seam. Apply, snapshot requests and restores
share one channel (fan-in again); the node is told apart from
other senders by `from`. A snapshot request carries its reply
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
    buffer:members;    // the as-of membership at last_idx:
                       // every change at or below the point
                       // and none above — the same list the
                       // saved snapshot gets (section 4,
                       // node_on_snapshot_data)
    Channel<SnapData, 3i32, 1i64>:reply;
};

pub struct:SnapData = { int64:last_idx; buffer:data; };
    // last_idx is the point the data was built at;
    // node_on_snapshot_data refuses data whose last_idx is
    // not the recorded point (section 4).

pub struct:SnapRestore = {
    int64:last_idx;
    int64:last_term;
    buffer:data;       // the snapshot bytes; empty when the point is 0
};

pub enum:SmMsg = { Apply(ApplyItem); SnapReq(SnapReq); Restore(SnapRestore); };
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
    SufficientLogs(int32);     // a non-voting node has caught up (§4, R10)
    LeaderChanged(int32, int64);
                               // the known leader (0 = none) and the term
                               // of the claim; emitted by followers too —
                               // the election-safety check reads only the
                               // events whose sender is the leader named
                               // (leaders' own claims, §7). NEVER-DROP (§5):
                               // this event is the election-safety
                               // evidence, so it does not ride the advisory
                               // policy — a dropped claim would let a
                               // second leader in one term pass the run
    Down(bool);                // an incarnation of the sender ended:
                               // true = crashed, false = ended cleanly.
                               // Forwarded by the supervisor (§5) from the
                               // life channel — the driver reads no life
                               // channel (it has no second wait to read
                               // one with), so this is the only road Down
                               // reaches it by. Also never-drop: §7's
                               // barrier excuses a missing TickAck by it
    TickAck;                   // the node has finished a Tick (§7's barrier);
                               // sent under the never-drop policy (§5),
                               // after that tick's other effects (§5)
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
pub struct:CommitMark = {
    int64:idx;                 // an index that became committed
    int64:term;                // the term of the entry committed there
};

pub struct:Effects = {
    List<Envelope>:send;       // peer messages, via the out channel
    List<SmIn>:sm;             // applies and snapshot requests
    List<EventIn>:events;      // notifications
    List<CommitMark>:committed; // indexes that became committed this
                               // call, each with its entry's term
    List<int64>:unknown;       // indexes an install replaced this
                               // call, applied or not unknowable (R5)
};

**Deciding a submit's final outcome.** A pending submit
is a ticket: its index, and the term of its entry. A
ticket is decided only by commitment at its index. When
commit reaches the index, the mark for it decides the
ticket: the mark's term equal to the ticket's term
answers Committed; a different term answers Overwritten.
Truncation reports nothing and answers nothing (see the
final-outcome rule in section 1). The snapshot path is
the one exception: an install decides the indexes it
drops at once, by R5's provable set.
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
one struct. May import: `raft_common`. Two of the seven have
no separate port: `log_poll` and `log_clear` are subsumed by
the atomic snapshot call below — the mirror's compaction drop
happens inside it, because a re-base with the deletions still
owed is an ordering hazard in a positional mirror
(management's second read, item 2).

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
    Limits:limits;            // set once at store_new; the
                              // store's OverLimit is judged
                              // against it (below)
    int64:fail_after;         // the failure-injection arm:
                              // -1 = disarmed (store_fail_after,
                              // below)
};

pub func:store_new = Store(Limits:lim) never fails;
    // An empty store: term 0, vote -1, no entries, no snapshot.
    // The limits are set once, here: the store's OverLimit
    // (store_save_snapshot's, below) is judged against them,
    // and no store call takes limits again. The caller passes
    // limits config_check has passed (§1) — the same values
    // the node's log is created with (§3) and the message
    // boundary checks with (§1): one set of numbers, held at
    // each boundary that enforces it.

pub func:store_image = Store(Store->:s) never fails;
    // A by-value copy of the whole durable image. Entry payloads
    // and the snapshot data are fresh buffers holding the same
    // bytes. This copy is the restart boundary (§5): an
    // incarnation is built from an image and from nothing else.
    // The copies are made byte by byte into fresh buffers
    // through the whole-body view — the pin has no bulk buffer
    // copy (stub build, item (d)); the log's owned copies (§3)
    // are made the same way.

pub func:persist_term = NIL(Store->:s, int64:term);
    // Sets the term and clears the vote to -1, durably and
    // atomically, before returning (the C's persist_term).
    // Called ONLY when the term rises, under the general rule
    // (§4): this is the one place the vote is ever cleared, so
    // no vote is ever wiped within a term (R5).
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

pub func:store_pop = NIL(Store->:s);
    // Deletes the newest mirrored entry (conflict truncation).
    // May fail: StoreFailed.

pub func:store_save_snapshot = NIL(Store->:s, int64:last_idx,
                                   int64:last_term,
                                   move List<Member>:members,
                                   move buffer:data,
                                   bool:keep_tail);
    // Records a snapshot — taken (§4) or installed (R5) — and
    // compacts the mirror, as ONE atomic call: before it
    // returns, it has recorded the snapshot fields, dropped
    // the mirrored entries the point covers (with keep_tail,
    // the entries at or below last_idx, keeping the live
    // suffix above the point; without it, every mirrored
    // entry), and set base = last_idx. The mirror is
    // positional — entries[i] is index base+1+i, and Entry
    // carries no index — so the drop and the re-base are
    // indivisible: there is no state, observable by an image
    // read or a restart, in which base has moved and the
    // deletions are still owed. (The first revision's
    // sequence — re-base in this call, delete afterwards
    // through per-entry polls — left exactly that state
    // behind, on both the install path and the snapshot-take
    // path; management's second read, item 2.) The members
    // list and the data move in; the caller builds the list
    // for the call. The log's own half of the compaction is
    // log_drop_to / log_drop_all (§3), which fire no store
    // calls — this call is the mirror's whole half.
    // May fail: StoreFailed, OverLimit (data plus 8 bytes
    // per member longer than the store's max_snapshot, set
    // at store_new — the §3 measure, members counted in).
```

A failed store call changes nothing: whichever of the five
mutating calls fails — StoreFailed or OverLimit — the image
afterwards is exactly the image before the call. (The
snapshot call's atomicity above is the success side of the
same rule; §3 states the log's half for `log_append`.) To
make that guarantee testable, the in-memory store can be
told to fail on a chosen write:

```
pub func:store_fail_after = NIL(Store->:s, int64:writes)
    never fails;
    // Arms the failure injection: after `writes` more
    // mutating calls (persist_term, persist_vote,
    // store_offer, store_pop, store_save_snapshot) have
    // succeeded, the next mutating call fails StoreFailed
    // and changes nothing; the arm then clears. writes = 0
    // fails the very next mutating call; a negative count
    // is a contract defect in the caller. Arming again
    // replaces a pending arm. store_image and store_new
    // are not mutating calls and never fail from an arm.
    // The arm is test machinery, not durable state: it
    // sits in the struct because the struct is the whole
    // store, an image copy carries it like everything
    // else, and nothing in §§4–7 ever arms it — only
    // tests do.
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
fires the callbacks: append offers and truncation pops. (The
C's other two firings, the compaction polls and the snapshot
clear, are not per-entry here: snapshot compaction is the
paired atomic operation of §2, for the reason stated there.)
A store failure unwinds the operation that caused it (the
C's rule for `log_offer`: the entry is not appended).

```
pub struct:Log = {
    List<Entry>:entries;      // entries[i] holds log index base+1+i
    int64:base;               // the last compacted index; 0 = none
    int64:base_term;          // the term of the entry at base; 0 if base == 0
    Limits:limits;            // set once at log_new; the log's
                              // OverLimit and batch bounds are
                              // judged against it
};

pub func:log_new = Log(Limits:lim) never fails;
    // An empty log. The limits are set once, here: the log's
    // OverLimit (log_append's payload check) and its batch
    // bound (log_batch_copy's encoded-size cut) are judged
    // against them, and no log call takes limits again. The
    // caller passes the same limits the store was created
    // with (§2), from a config config_check has passed (§1).

pub func:log_count = int64(Log->:l) never fails;
pub func:log_current_idx = int64(Log->:l) never fails;
    // base + count: the last live index, or base when empty.

pub func:log_append = NIL(Log->:l, Store->:s, move Entry:e);
    // Appends e (moved in) at current_idx + 1, firing
    // store_offer. On StoreFailed the entry is not appended and
    // the log is unchanged. May fail: StoreFailed, OverLimit
    // (payload over the log's max_payload, set at log_new;
    // checked first). Index 2^63-1 is the last there is:
    // appending past it stops the process (failsafe) and
    // returns no error.

pub func:log_get_copy = Entry(Log->:l, int64:idx);
    // An owned copy of the entry at idx — payload bytes copied
    // into a fresh buffer. Nothing the log holds is ever lent
    // out. May fail: LogRange.

pub func:log_batch_copy = List<Entry>(Log->:l, int64:from_idx,
                                      int32:max);
    // Owned copies of up to max entries starting at from_idx
    // (fewer at the log's end). This is how AppendEntries
    // batches are built — the core packs the batch into the
    // §1 buffer encoding before it enters an Envelope; a batch
    // is cut by count (max_batch)
    // AND by encoded size: payload plus 29 bytes per entry
    // never exceeds the log's max_snapshot (set at log_new),
    // so no peer message — batch or
    // snapshot — is larger than the snapshot limit (32 entries
    // at the 1 MiB payload limit would otherwise make a
    // 32 MiB message). A snapshot is held to the same bound
    // with its members counted in: its data plus 8 bytes per
    // member never exceeds max_snapshot. May fail: LogRange
    // (from_idx outside base+1 .. current_idx+1).

pub func:log_term_at = int64(Log->:l, int64:idx);
    // The term of the entry at idx, for idx in base .. current.
    // idx == base answers base_term — including when the log is
    // empty, which is corrected rule R3 (§4): the C answers 0
    // there and loses elections for it. May fail: LogRange.

pub func:log_delete_from = NIL(Log->:l, Store->:s, int64:idx);
    // Conflict truncation: drops idx .. current, firing
    // store_pop per entry, newest first. idx must name a
    // live entry — base+1 .. current_idx. Unlike
    // log_batch_copy there is no one-past-the-end case:
    // deleting from current_idx + 1 names no entry and
    // fails LogRange, the same as any other index outside
    // the range. If a pop fails, the
    // entries already popped stay popped (the C's rule) and the
    // failure propagates. May fail: StoreFailed, LogRange.

pub func:log_drop_to = NIL(Log->:l, int64:idx, int64:term)
    never fails;
    // Snapshot compaction, the log's half: drops base+1 .. idx
    // from the log's own list and sets base = idx,
    // base_term = term — the snapshot point becomes the log's
    // floor. Fires NO store calls: the mirror's half of the
    // same compaction is inside store_save_snapshot's atomic
    // call (§2), and a per-entry firing here would drop the
    // mirror's entries twice. Used only paired with that
    // call, on the snapshot-take path (R2) and the install's
    // retain case (R5 step 2); the install's discard case
    // uses log_drop_all, which takes the point itself and
    // sets its own floor. The two calls of a pairing run back
    // to back inside one handler, and the core is synchronous,
    // so no observer can catch the log dropped and the mirror
    // not, or the reverse. A point
    // outside base .. current is a contract defect in the
    // caller, not a runtime case: the points it is given come
    // from the node's own records.

pub func:log_drop_all = NIL(Log->:l, int64:idx, int64:term)
    never fails;
    // The install's discard half (R5 step 2): drops every
    // live entry from the log's own list AND sets the floor
    // — base = idx, base_term = term, the snapshot point —
    // in the same call; fires no store calls; paired with
    // store_save_snapshot (keep_tail = false). It takes the
    // point itself because the discard's point is outside
    // log_drop_to's range by construction: a lagging
    // follower's snapshot point lies beyond its current
    // index — the ordinary install — and once everything is
    // dropped, current equals the old base, so a following
    // log_drop_to(point) would name a point outside
    // base .. current and trip that function's own
    // contract-defect clause. One call, one floor: the
    // discard never passes through a state where the log is
    // empty and its floor is stale (management's third
    // read, item 2).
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
    int64:snap_sent_idx;      // the snapshot point last sent to this peer
                              // and not yet answered; 0 = none in flight
                              // (the in-flight bound, at node_on_tick)
    int64:snap_age_ms;        // elapsed tick time accumulated since that
                              // send — the in-flight record's timeout
                              // clock (node_on_tick)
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

pub func:node_new = Node(Config:conf, move Store:img);
    // Builds a node from a store image (moved in and consumed):
    // term and vote from the image; the mirrored entries are
    // loaded into the log WITHOUT firing store calls (§2).
    // Membership comes from the image's snapshot, or from
    // bootstrap-plus-replay:
    //   - the image holds a snapshot: the membership STARTS
    //     from the snapshot's, the log's floor is the
    //     snapshot point, and commit and last-applied start
    //     there — and the log's membership entries ABOVE the
    //     snapshot point are then replayed on top, in index
    //     order, exactly as in the no-snapshot case below:
    //     the snapshot's membership is the configuration as
    //     of its point, not as of the log's end, and changes
    //     already in effect above the point — an in-flight
    //     voting change among them, whose cfg_change_idx the
    //     replay restores (R7) — are not the snapshot's to
    //     erase (management's third read, item 1; the same
    //     base-plus-replay as R5's keep_tail install);
    //   - else — entries or none — the membership starts from
    //     Config.bootstrap, every member committed (the C's
    //     static configuration, where the host adds every
    //     node, self included, before anything runs), and the
    //     log's membership entries are then REPLAYED in index
    //     order as the log loads, each taking effect as if
    //     appended (the membership rules below). Bootstrap is
    //     ALWAYS the base when there is no snapshot: its
    //     members are never in the log, so a replay that
    //     started from the log alone would lose the original
    //     cluster on any restart that has entries but no
    //     snapshot — and a replayed Remove of a bootstrap
    //     member would name a node the node never heard of
    //     (management's second read, item 4). A fresh image
    //     is the special case where the replay is empty. The
    //     replay also restores the in-flight marker: an
    //     unapplied voting change leaves cfg_change_idx set,
    //     exactly as R7 requires of the reload path.
    // May fail: BadConfig.

pub func:node_add_peer = bool(Node->:n, int32:id, bool:self,
                              bool:voting);
    // Static configuration and snapshot membership loading, for
    // hosts and tests building a node by hand. Adding an
    // existing non-voting id as voting promotes it (the C's
    // rule). The answer is the refusal rule of §1: true =
    // added or promoted; false = refused (duplicate, unknown
    // form, self misuse) — a value, not an error.
    // May fail: OverLimit (Limits.max_nodes).
```

**The general rule** (the paper's Rules for All Servers, and
the C's everywhere except at R5's site): when any peer message
carries a term higher than `current_term`, the node first
persists the new term — `persist_term`, which clears the vote
— becomes follower, and only then handles the message.
Exactly one other path raises the term: starting an election,
where the candidate raises its OWN term by one — through the
same `persist_term`, so the vote clears there too — before
the RequestVotes go out. Nothing else raises the term, and
nothing clears the vote except that call. R5 is this rule
applied to snapshot install, where the C breaks it.

One check runs before that rule on a RequestVote: leader
stickiness (the C's, and the paper's section 6
recommendation against disruptive servers). While the node
knows a current leader and `timeout_elapsed` is below the
election timeout, a RequestVote is refused — the vote is not
granted and the term is not raised; `observe_term` does not
run for it. The check runs only when the RequestVote's sender
is not the node's known leader, and it never runs on a leader:
a node that is itself leading answers by the ordinary rule
(the C's behaviour — its leader holds no current_leader of its
own and steps down by the term rule).

The handlers. Each takes the store by pointer (the shell
holds the guard; §5) and appends to `fx`. None of them sends,
applies or reports anything except through `fx`.

```
pub func:node_on_peer = NIL(Node->:n, Store->:s,
                            move Envelope:env, Effects->:fx);
    // Dispatches on env.msg to the six peer-message handlers:
    // the four C recv functions, plus InstallSnapshot and its
    // response. Responses the C builds through out-parameters
    // are appended to fx.send addressed to env.from.
    // May fail: StoreFailed, OverLimit, Malformed (an
    // AppendEntries or InstallSnapshot over the limits is
    // refused by the OverLimit failure before its contents
    // are stored or acted on — the unpack that precedes the
    // check allocates no more than the received buffer it
    // was handed, and an InstallSnapshot's sizes, known
    // without parsing, are refused before unpacking; there
    // is NO in-protocol
    // answer to an oversize message: the handler fails, fx
    // is discarded in full (§5), and nothing is sent, the
    // AE success = false included. A stated limit exceeded
    // is what the §1 error set is for, and node_on_submit
    // treats an oversize entry the same way; recovery is
    // the leader's own timeout and retry, and a conformant
    // leader never sends one — log_batch_copy caps its
    // batches by bytes (§3). The shell reports the refusal
    // through Event.Log and the incarnation continues (§5);
    // management's third read, item 6).
    //
    // An AppendEntries whose prev_idx is below the log's base
    // is answered, not failed: success = false, with
    // first_idx = base + 1 (the first live index) and
    // current_idx as usual — and log_term_at is never
    // consulted below base, where it would fail LogRange.
    // The point is committed ground the follower no longer
    // holds as entries; the leader's answer to the refusal is
    // the snapshot trigger (node_on_tick), not a retry at an
    // index that no longer exists. (The C answers the same
    // case success = 0: its get-entry finds nothing below the
    // held range, raft_server.c l.434-453.)

pub func:node_on_peer_with_snapshot = SnapshotDiscard(Node->:n, Store->:s,
                            move Envelope:env, Effects->:fx);
    // The same dispatch, returning the install's discard
    // record: the point the snapshot covers (through) and,
    // for each local entry it replaced, that entry's index
    // and local term (the R5 proofs). Only an
    // InstallSnapshot fills the record; every other message
    // returns it empty. Callers that track tickets — the
    // shell (section 5) — must call this entry point: the
    // plain node_on_peer above wraps it and discards the
    // record, and without the proofs a ticket the install
    // dropped can only be answered Unknown, never
    // Overwritten.

pub func:node_on_tick = NIL(Node->:n, Store->:s,
                            int64:elapsed_ms, Effects->:fx);
    // raft_periodic: advances timeout_elapsed, runs the
    // election timer (followers and candidates) or the
    // heartbeat timer (leaders), and applies newly committed
    // entries (apply is lazy, as in the C: commit and apply
    // are separate events, and applies are emitted here, in
    // index order, through fx.sm). May fail: StoreFailed.
    //
    // The snapshot trigger lives on this path and on the
    // submit path — on EVERY path that builds an AppendEntries
    // for a peer: if the peer's next_idx has fallen to or
    // below the log's base, the entries it needs no longer
    // exist (log_batch_copy would fail LogRange), and the core
    // emits an InstallSnapshot carrying the store's current
    // snapshot instead (the C's trigger, raft_server.c
    // l.901-904, where next_idx < snapshot_last_idx sends the
    // snapshot rather than a batch).
    //
    // Snapshot sends in flight are bounded: the core records
    // the point sent in the peer's snap_sent_idx, and while
    // it stands — no InstallSnapshotResp received, and no
    // AppendEntriesResp advancing the peer's match past the
    // point — the AE paths emit NO further snapshot copy for
    // that peer, only an empty AppendEntries heartbeat. One
    // snapshot copy per peer is ever in flight. (Unbounded,
    // the trigger above costs a full snapshot copy per peer
    // per heartbeat — 16 MiB each at the limit — for as long
    // as a peer lags; management's second read, F6.) An
    // InstallSnapshotResp clears the record whatever it
    // answers (R5); an AppendEntriesResp that advances match
    // past the point clears it too. The empty heartbeat sent
    // meanwhile is a real AppendEntries with no entries, and
    // its prev is the leader's own floor — prev_idx = the
    // log's base, prev_term = base_term, a point the leader
    // holds by definition, whose term log_term_at answers
    // from base_term (R3): building it never consults an
    // index below base, where log_term_at would fail
    // LogRange. And the record times out: node_on_tick adds
    // each tick's elapsed to the peer's snap_age_ms, and
    // when the age reaches the node's current election_rand
    // — an election timeout's worth of ticks with no answer
    // — the record clears, and the next AE path for the peer
    // sends the snapshot again. A snapshot dropped by the
    // net's loss draw, a down link, queue eviction or the
    // follower's own crash is never answered; without the
    // timeout the peer would take heartbeats forever and
    // never catch up (management's third read, item 3).

pub func:node_on_submit = SubmitResp(Node->:n, Store->:s,
                                     move Entry:e, Effects->:fx);
    // raft_recv_entry. On a leader: appends (firing the store
    // through the log) and returns Appended(idx); the entry is
    // replicated by the usual AE paths — on submit, only to
    // active voting peers whose next_idx equals the new index
    // (the C's rule); the heartbeat carries the rest, so a
    // burst does not resend the unacked suffix to every peer. On a non-leader:
    // RefusedNotLeader(leader). A config entry is checked
    // against R6 and the membership rules below before it is
    // appended; refusals are the Refused* values, not errors —
    // the submitter is another task, and refusal is its normal
    // case. May fail: StoreFailed, OverLimit.

pub func:node_on_take_snapshot = bool(Node->:n, Store->:s,
                                      Effects->:fx);
    // Begins a snapshot at the current commit point. The answer
    // is the refusal rule of §1, as a value: false when one is
    // already in progress or there is nothing past the log's
    // base to compact (the C's rules) — the shell answers the
    // SnapCmd with it at once (§5). On true: applies everything
    // up to commit_idx (through fx.sm), records (snap_idx,
    // snap_term), and appends the SnapReq to fx.sm. While a
    // snapshot is in progress the node starts no elections and
    // refuses voting changes with RefusedCfgBusy, as the C
    // does; messages are
    // still processed and commit still advances — which is
    // exactly why R2 is stated the way it is.
    // May fail: StoreFailed.

pub func:node_on_snapshot_data = bool(Node->:n, Store->:s,
                                      move SnapData:d,
                                      Effects->:fx);
    // Completes the snapshot begun above: builds the member
    // list as the configuration AS OF snap_idx — every
    // membership change whose entry sits at or below the
    // point in effect, and NO change above it — saves the
    // bytes and membership through store_save_snapshot's
    // atomic call (keep_tail = true), and drops the log's
    // half with log_drop_to — compacting TO THE SNAPSHOT
    // POINT (R2). The as-of list is not the node's current
    // membership: changes take effect on append, so the
    // current list can carry an uncommitted change above
    // snap_idx, and a snapshot that persisted it would,
    // after a restart, count a quorum over a configuration
    // that never committed (a truncation above the point can
    // still remove it here). The thesis's rule (ch. 4) is
    // that a snapshot's configuration is the one in effect
    // at its last included index; the core derives the
    // as-of list from its own records, backing out the
    // changes above the point (management's third read,
    // item 1).
    // The answer is what the shell reports on the SnapCmd:
    // true = stored. The data must be the data of the
    // recorded point: if d.last_idx is not snap_idx, the data
    // is dropped, nothing is saved, and the answer is false,
    // as for superseded below — saving one point's bytes at
    // another would corrupt the state machine. If an install
    // (R5) moved the log's base
    // past the recorded point while the snapshot was being
    // built, the snapshot was superseded: the data is
    // dropped, nothing is saved, and the answer is false. On
    // a leader, peers whose next_idx fell behind the point
    // are sent InstallSnapshot through fx.send — one instance
    // of the trigger stated with node_on_tick below, and
    // under its in-flight bound.
    // Oversize data (data plus 8 bytes per member over
    // Limits.max_snapshot — the §3 measure, members counted
    // in) is refused
    // the same way, as a value: the size is checked here,
    // before the store call; the attempt is abandoned —
    // snapshot_in_progress clears, the data is dropped,
    // nothing is saved — an Event.Log code reporting the
    // refusal is appended to fx.events, and the answer is
    // false. A stuck snapshot_in_progress would bar
    // elections and voting changes for the rest of the life,
    // and an unanswered SnapCmd would wedge its issuer (§5)
    // — so OverLimit is never an error outcome of this
    // path, and store_save_snapshot's OverLimit is
    // unreachable from it (management's third read, item 6).
    // May fail: StoreFailed.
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
  none of it. The successful response acknowledges only
  what the message proved: `current_idx = prev_idx +` the
  number of entries in the message, and
  `first_idx = prev_idx + 1`, whether or not a stale suffix
  remains past them; an empty heartbeat answers
  `current_idx = prev_idx`. The leader sets the peer's
  match_idx from `current_idx`, so a response reporting the
  follower's whole log would let the leader count a quorum
  over entries it never sent — the same fault from the
  other side.
- **R2 — compact to the snapshot point** (8.2.2).
  `node_on_snapshot_data` compacts the log to `snap_idx`
  recorded at begin, never to the current `commit_idx`,
  however far commit advanced while the snapshot was built.
- **R3 — an empty log's last term is the snapshot's** (8.2.3).
  Via `log_term_at(base)` (§3). A fully compacted node can
  still be elected.
- **R4 — one peer's failure suppresses nobody** (8.2.4).
  Sending to all peers is the core emitting one `Envelope`
  per peer into `fx.send`; the shell's per-envelope outcome
  cannot reach back into the list. There is no
  send-to-all function to stop early.
- **R5 — installing a snapshot never touches the term or
  the vote** (8.2.5). The C's `raft_begin_load_snapshot` sets
  `current_term = last_included_term` and `voted_for = -1`
  directly (raft_server.c l.1383-1384): a term set without
  the general rule, possibly backwards, and a vote wiped
  mid-term — a duplicated or delayed RequestVote, which the
  fault model produces, can then win a second vote in the
  same term. The port's install does neither. The message's
  term is handled by the general rule (§4) before the
  handler runs, like every other message's; the install
  itself changes no term and clears no vote.
  The install proper, in order:
  1. **Staleness.** The snapshot's point is *newer* iff its
     `last_idx` exceeds the node's own snapshot point
     (`snap_idx` in the store image). A point at or behind
     the node's own, or behind `last_applied` (installing it
     would roll back applied state — the C's own guard), is
     stale: the node answers `success = false` and changes
     nothing. On the behind-`last_applied` refusal the
     response's `last_idx` is max(the node's snapshot point,
     `last_applied`): the leader resumes AppendEntries where
     the follower already is, and everything up to
     `last_applied` is committed, so the resume point is
     safe (third read, small items).
  2. **Retain or discard** (the paper's Figure 13, step 6).
     If the log holds an entry at the snapshot's `last_idx`
     whose term equals its `last_term`, the entries after
     the point are kept; otherwise the whole log goes. A
     duplicated old snapshot therefore cannot wipe entries
     the follower has already acknowledged beyond the point.
  3. **Persist before replying — one atomic call.**
     `store_save_snapshot` (keep_tail per step 2) records the
     snapshot, drops the mirror's covered entries and
     re-bases it indivisibly (§2); `log_drop_to` drops the
     log's half without firing store calls (§3) — or, on
     the discard, `log_drop_all(point, term)`, which drops
     the whole log and sets its floor to the point in the
     same call (§3). The membership becomes the snapshot's,
     with the membership entries of the kept suffix replayed
     on top in index order — on the discard there is no
     suffix and the snapshot's stands alone — so a change
     already in effect above the point survives the install,
     and an unapplied voting change in the suffix restores
     cfg_change_idx (R7): the same base-plus-replay as
     node_new (§4; third read, item 1). Commit
     and last-applied rise to the point; a `Restore` (§1)
     goes to the state machine through fx.sm, and
     `InstallSnapshotResp` is emitted through fx.send. The
     two are effects of the one handler, and §5 executes
     sends before state-machine sends, so the response can
     reach the leader before the Restore reaches the state
     machine — against the ordering this step's first draft
     claimed, and safe: the response and the restore travel
     to different tasks on different channels, the state
     machine's own channel still carries the Restore ahead
     of every later Apply from this node, and the state
     machine is volatile — its record is whatever the last
     Restore set, whenever it lands (F7).
  `success = false` is the port's own field (the paper's RPC
  returns only a term; the C's host path has the equivalent
  in its return codes), and it means exactly *not installed:
  stale, or already held*. The leader's rule on receiving it:
  the follower already holds a snapshot at or past the point
  sent, so the leader sets that peer's match/next from the
  response's `last_idx` and resumes with AppendEntries from
  there — it does **not** resend the snapshot. (Without this
  rule a stale answer could cost a 16 MiB resend per
  heartbeat.)
  An InstallSnapshot arriving while the node's own snapshot
  is in progress is installed the same way; the install
  cancels the in-progress snapshot (its point is superseded),
  and the late `SnapData` is dropped by
  `node_on_snapshot_data`'s own rule (§4).
  **What the install tells pending submitters.** On the
  discard path, a dropped live index above commit is
  answered **Overwritten** only where that is provable:
  (i) any index above the snapshot point — when the discard
  is a term mismatch at the point, log matching rules out
  every later local entry; (ii) the index at the point
  itself, if its local term differs from `last_term`;
  (iii) any index below the point whose local term is above
  `last_term`. Every other dropped index is answered
  **Unknown** (fx.unknown): the entry was replaced by the
  snapshot, and this node cannot tell whether it was
  applied. The distinction is load-bearing — a client told
  Overwritten may resubmit a command the snapshot already
  applied, which is a correctness fault for any state
  machine that is not idempotent; and silence is not an
  option, because the pending table is keyed by index, so a
  later Committed would answer for a different entry. The
  keep path is unchanged: retained entries answer as they
  always did.
- **R6 — a leader commits its own term before configuring**
  (8.2.8, 6.2 item 1). On becoming leader the node appends a
  no-op entry in its own term: kind `NoOp` (§1), empty
  payload. The no-op is applied like any entry — last-applied
  advances over it — but it is not a state-machine command:
  the simulator's checker exempts non-Normal kinds from its
  entry-id sequence (§7), so a second election's no-op cannot
  fail the run the way an id-0 Normal entry would. A config
  submit while no entry of the leader's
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

**Named divergences from the C, all safe, none of them
corrections.** A single voter runs a full election — it
raises its term and votes for itself; the C makes a lone
voter leader without a new term. A prev-term mismatch
answers false without truncating; truncation waits for an
entry that actually conflicts (the paper's rule, not the
C's eager one). A conflict at or below commit answers
false; the C shuts down (RAFT_ERR_SHUTDOWN), and a valid
leader cannot cause it. The voter check on RequestVote is
stricter than the C's: the candidate must be a known,
active, voting member in the receiver's view, the receiver
must itself be voting, and a re-grant to the same candidate
in the same term is answered yes again, where the C
answers no. `sufficient_logs` is stricter: it needs
`addition_committed`, no voting change in progress, and
`match_idx >= tail`, where the C needs only
`match >= current_idx - 1`; section 7 re-derives the
AddVoting step at every barrier, so this costs at most a
delay. AppendEntries takes the leader from `a.leader`, not
the envelope's sender — fine, since the shell builds the
envelopes; the C uses the sender. The submit whose
write fails is answered differently: in the C,
`log_offer`'s error propagates through `raft_recv_entry`
and that client gets an immediate error; here the failed
write ends the incarnation (section 5), so the submitter
observes nothing and its deadline expires — a reply on
the crash path would be the shell's guess about a write
whose durable outcome it does not know. Already-appended
waiters match the C, which has no crash-time notice for
them either. (The C reading for this entry is from
upstream master, not e428eeb9.)
Final answers differ in kind from the C's -1: that is an
instantaneous poll of one node's log, and it returns 1
once the log is repaired; this port's final answers are
decided only by commitment, so an Overwritten here is a
fact about the committed history, not about one node's
current log.

### Membership rules (the rest of cross-read §6, as contracted)

The four steps take effect **on append**, as in the C, with
commit tracked in the peer flags. Only AddVoting and Demote
are *voting changes*: one may be in flight
(`cfg_change_idx`), and a second is refused
(`RefusedCfgBusy`). A voting change is likewise refused
`RefusedCfgBusy` while a snapshot is in progress: the
change is legal and the node is busy, so a later retry can
succeed — `RefusedBadCfg`, which says the change itself is
illegal and must not be retried, would be false there. The
C has its own code for this case apart from the
one-voting-change error; the caller's action is the same
as for an in-flight change, so the one value serves. AddNonVoting and Remove are not gated in
the C and stay ungated, with one exception — **demote before
remove is enforced at submit**: a Remove for a node that is
currently voting is refused `RefusedBadCfg` (the §1 rule: a
value, not an error). The C enforces nothing (6.2 item 2),
and a remove of a voter silently shrinks the voting set
outside the one-change rule. The enforcement is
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
§2 are called by the core through the lent store pointer:
the address of the guard's `.value` place, spelled
`@g.value` — the spelling the stub build settled (item (b)).)

```
pub async func:node_incarnation = NIL(
    move Config:conf, int32:gen,
    NodeEndpoints:ep, Mutex<Store, 1i32>->:store,
    Channel<LifeMsg, 3i32, 4i64>:life);
    // One life of one node. Builds its Node from store_image
    // (under the guard), sends LifeMsg.Up(gen) on life, then
    // loops on ep.inbox. Before the loop, it resynchronises
    // the state machine: the image's snapshot point and data
    // are copied out before node_new consumes the image, and
    // a SmMsg.Restore carrying them (point 0 and empty data
    // when the image holds no snapshot) is sent on ep.sm — so
    // after any restart, and after every install (which sends
    // its own Restore as an effect), the state machine's
    // record for this node stands at the point the new
    // incarnation will apply from (§7).
    // The loop dispatches with a consuming pick (move(...)):
    // arms bind payloads that hold channels (Submit.reply,
    // SnapCmd.reply) and send on them, which a lending pick
    // forbids (TYPE-066; CONTROL_REFERENCE, the pick rules).
    //   Peer(env)   -> node_on_peer_with_snapshot (the drain
    //                  below consumes its discard record; the
    //                  plain node_on_peer wrapper drops it);
    //                  Tick(ms) -> node_on_tick;
    //   Submit(s)   -> node_on_submit; the immediate SubmitResp
    //                  is sent on s.reply at once, and if it was
    //                  Appended the shell records (idx, the
    //                  entry's term, s.reply) in its pending
    //                  table;
    //   TakeSnapshot(c) -> node_on_take_snapshot; on false,
    //                  c.reply receives false at once. On true,
    //                  the shell creates the SnapReq's reply
    //                  channel itself — the core cannot — in
    //                  the incarnation's own scope, which lives
    //                  for the node's whole life: a channel is
    //                  reclaimed at its creating scope's exit
    //                  (item (f)), so one created inside the
    //                  loop body would go stale at the
    //                  iteration's end (chan_loop.npk);
    //                  it puts that endpoint in the SnapReq
    //                  effect before sending it, awaits one
    //                  SnapData on it, answers it through
    //                  node_on_snapshot_data, and c.reply
    //                  receives that call's answer — which
    //                  always comes: the take path refuses
    //                  oversize and superseded snapshots as
    //                  false values inside the core (§4), so
    //                  the only outcome that sends no answer
    //                  is StoreFailed, which ends the
    //                  incarnation as a crash, and the issuer
    //                  learns of that from the forwarded
    //                  Down, as the barrier excuses any
    //                  crashed node (§7);
    //   CrashNow    -> LifeMsg.Down(gen, true) is sent and the
    //                  incarnation returns;
    //   Shutdown    -> LifeMsg.Down(gen, false) and it returns.
    //                  A Down that meets a closed life channel
    //                  is discarded — teardown is already under
    //                  way (§7) and nobody is waiting for it.
    // After every handler: the effects are executed in order —
    // fx.send onto ep.out, fx.sm onto ep.sm, fx.events onto
    // ep.events — and fx.committed's marks and fx.unknown
    // are matched against the pending table. The table
    // stores, beside each index, the term of the submitted
    // entry. A mark decides its index's ticket: the mark's
    // term equal to the ticket's term answers Committed on
    // the reply endpoint; a different term answers
    // Overwritten. An index with no mark yet stays pending:
    // truncation alone never answers a ticket (section 4).
    // The Peer arm's discard record is matched against the
    // table the same way: a proof whose index and term match
    // a ticket's answers Overwritten, and every ticket the
    // install dropped without a matching proof is answered
    // Unknown (R5).
    // fx.unknown is passed through as Unknown; section 7's
    // checker treats it as neither a loss nor a commit. If
    // an Appended lands on an index that already holds a
    // live ticket, the old ticket is answered Unknown at
    // once, never Overwritten, and the new ticket takes its
    // place. A normal path reaches this: a ticket survives
    // truncation now (section 4), and the append that
    // replaces its entry reuses the index — the real-core
    // reused-index case runs through it. The old entry has
    // no deciding mark, so Unknown is the only honest
    // answer; the replacement's ticket is decided by its
    // own mark in turn.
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
    move Config:conf, NodeEndpoints:ep,
    Mutex<Store, 1i32>->:store,
    Channel<LifeMsg, 3i32, 4i64>:life);
    // Owns the incarnation counter. Spawns node_incarnation
    // (drop) with a hand copy of conf for each generation —
    // field by field, the bootstrap list rebuilt element by
    // element: Config holds a List and has no `.clone()` at
    // this pin (stub build, item (e)) — and on
    // Down(gen, crashed = true) spawns the next generation;
    // on Down(gen, false) it does not. Every Down it receives
    // it also forwards on ep.events as Event.Down(crashed),
    // from = this node's id, under the never-drop rule: the
    // life channel has exactly one receiver (this loop), and
    // the driver — which cannot wait on N life channels
    // beside its other channels, there being no select —
    // learns of endings only here (§7's barrier excuses a
    // missing TickAck by the forwarded Down). Its loop ends
    // when the life channel closes and drains: at teardown
    // the DRIVER closes the life channels (§7's order), the
    // supervisor drains and forwards the Downs already sent,
    // and returns — nothing here waits on a scope exit or a
    // join, which is what makes the teardown order acyclic.
    // The store mutex is the driver's (§7): the supervisor
    // lends it to each incarnation in turn and never touches
    // the store itself.
```

**Effect-send policy** (the bounded-channel cycle the level
checker cannot see: driver → net inbox → node mailbox →
events → driver; waits hold nothing, so no level rule is
violated, and the policy below is what keeps the cycle from
wedging). Effects are executed in this order: peer sends,
state-machine sends, never-drop events, advisory events, and
the tick acknowledgement LAST — so everything a tick caused,
advisory events included, is in its channel before the ack
that closes the tick (§7). Which barrier point an event
belongs to is therefore fixed by the tick that produced it,
never by timing.

- **Peer sends** (ep.out): never dropped by the shell. The
  send is retried across deadlines until it lands or the
  channel closes, like the state-machine sends. Each attempt
  sends a deep copy of the envelope, wrapped as
  `NetMsg.Send` (§1): a failed send consumes the value
  sent (D-183), so the shell keeps the original and a copy
  is what an attempt may lose. At this pin the copy is the
  derived `.clone()`: the hand helper `envelope_clone` of
  the earlier pins collapsed to it when the prelude gained
  the buffer Clone impl (DEF-921, fixed at this pin). The
  cost is one payload copy per
  attempt: a copy is made before every attempt, the
  successful one included, and only a refused attempt's
  copy is wasted. Loss is the
  net's job, drawn from its seed (§6): a real deadline
  firing at this hop would be a second, unseeded loss
  source, and whether a protocol message arrived would
  depend on thread timing — which the determinism promise
  (§7) forbids. No cycle follows from retrying here: an
  incarnation sends only as the effect of a message it has
  received, so it has freed a slot in its own mailbox
  before it can block on a send, and the net's deliveries
  land in slots freed the same way. A send that fails
  ChannelClosed is teardown (§7), and the shell discards
  its Result (management's third read, residual).
- **State-machine sends** (ep.sm): never dropped. An `Apply`
  that is lost is a committed entry the state machine never
  sees — not loss the protocol tolerates — so the send is
  retried across deadlines until it lands or the channel
  closes (`ChannelClosed` is the run ending; §7's teardown).
  Each attempt sends a deep copy of the message — at this
  pin the hand helper `smin_clone`, which does NOT
  collapse to `.clone()`: Clone cannot be derived over a
  type holding a Channel field (DERIVE-006, D-258) — at
  the same per-attempt copy cost as the peer sends. SnapReq and
  Restore ride under the same rule.
- **Never-drop events** (ep.events: `LeaderChanged`,
  `Down`): retried across deadlines until they land or the
  channel closes, like the state-machine sends.
  `LeaderChanged` is the election-safety evidence (§7 reads
  the run's history of leaders' own claims; a dropped claim
  would pass a second leader in one term), and `Down` is
  what the barrier excuses a missing ack by — neither may
  be lost to a full channel.
- **Advisory events** (ep.events: `Membership`,
  `SufficientLogs`, `Log`): one attempt each, sent BEFORE
  the acknowledgement. A failed send is dropped and
  counted. Events advise; they do not carry the protocol —
  and the one follow-up that matters is re-derivable
  without them: the driver owns the stores, and a
  non-voting node whose store image's mirror has reached
  the leader image's last index is caught up whether or
  not its `SufficientLogs` arrived, so a dropped one
  delays the AddVoting step by a tick, never loses it
  (§7). (R8's self-removal is not carried by the event
  either: the shell sees `Membership(self, false)` in the
  effects it is executing and ends the incarnation itself,
  above.)
- **The tick acknowledgement**: after a Tick's peer,
  state-machine and advisory effects are out, the shell
  sends `Event.TickAck` on ep.events under the never-drop
  rule above, LAST among the tick's effects. The driver's
  barrier (§7) is built on it: an ack means every effect
  of that tick — protocol and advisory alike — is in its
  channel.

**Handler errors.** A handler that fails returns no effects:
the shell discards `fx` in full on any error, so nothing is
sent ahead of a failed persist — no peer message, no apply,
no event from a half-completed handler ever leaves the node.
(What the handler already persisted stays persisted; durable
state is not rolled back, and Raft tolerates a persisted
state nobody announced — a vote whose grant was never sent
only makes the candidate retry.) The error then decides the
incarnation's fate, by kind:

- `OverLimit` (from `node_on_peer` or `node_on_submit`): the
  shell reports it through an `Event.Log` code on ep.events
  and the incarnation CONTINUES. When the failure came from
  `node_on_submit`, the shell first sends
  `SubmitResp.RefusedOverLimit` on the submit's reply endpoint
  at once — section 1 promises every Submit an immediate
  outcome — and then reports the event as above. One oversize message — a
  peer's fault, or a host's — must not end a life; the
  message is refused, the node is not punished for it. The
  snapshot paths never raise it to the shell: the take path
  refuses oversize data as a false value inside the core
  (§4, at `node_on_snapshot_data`), and an oversize
  InstallSnapshot is refused by `node_on_peer` before any
  allocation, under this same bullet.
- `StoreFailed`: the incarnation ends as a crash —
  `LifeMsg.Down(gen, true)`, and the supervisor respawns
  from the image. A store that refused a durability
  operation is not trusted with the next one in the same
  life. A submit pending when the incarnation ends,
  including the one whose store failure ended it, receives
  no reply; its caller sees its own deadline expire, and
  the outcome is unknown (§4's Unknown outcome).
- Any other §1 error reaching the shell (`LogRange`,
  `BadConfig`, `Malformed`) is a contract defect — the
  handlers' own preconditions exclude it — and the shell
  relays it: the run ends through the failsafe, where the
  census (§7) names it.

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

`FaultCfg` and `NetMsg` are declared in §1, with the other
shared types — the node's `out` endpoint and this inbox are
the one channel type by construction (D1, above). The link
queue bound (§1, `link_queue_max`) is at least
2 × max_snapshot + 64 KiB.

A queued message's size — the measure the bound and the
oldest-first eviction are judged in — is its encoded size:
the envelope's 8 bytes (from, to), the message's fixed
fields at their §1 widths (int64 8, int32 4, bool 1), and
the byte lengths of its buffers. The largest batch message
is max_snapshot + 44: §3 cuts a batch by encoded size
(payload plus 29 bytes per entry, headers included), so
the entries buffer never exceeds max_snapshot, and the
envelope and the AppendEntries fixed fields add 44. The
largest InstallSnapshot is max_snapshot + 36: its members
and data together are held to max_snapshot (§3), and its
envelope and fixed fields add 36. The bound therefore
holds one snapshot message with room to spare for about
1,490 heartbeat-sized messages behind it on a slow link.
With dupe_pct above 0, or delays longer than request_ms,
a large message can still be evicted; eviction is counted
as loss, which the protocol survives — the leader resends
on timeout. `link_queue_max` stays a FaultCfg knob: a
test may set it lower on purpose to exercise eviction.
The sim's default (§7) is the figure above. (The
encoded-size measure settled by Muse (Meta) 2026-12-12,
closing the gap logged when parts 3–4 were queued; the
maxima and the bound ruled by management, 2026-12-12,
correcting the first settlement's example and its 32 MiB
figure.)

```
pub async func:net_run = NIL(
    Channel<NetMsg, 2i32, 128i64>:inbox,
    move List<Channel<NodeMsg, 2i32, 64i64>>:mailboxes,
    FaultCfg:faults, int64:seed);
    // mailboxes[i] is node i+1's inbox endpoint; the list is
    // fixed at spawn (nodes are configured, not discovered).
    // The list crosses the spawn into this task, so it moves
    // (CONCURRENCY §5.1; a by-value owner at a spawn is
    // BORROW-004). The stub build confirmed the shape: the
    // list of channels crosses as a `move` parameter with no
    // BORROW-004 (item (c)).
    //
    // Delivery runs in windows, one per Tick — this is what
    // makes a run a function of its seed (§7). Messages that
    // arrive between two Ticks form a window's batch. When the
    // next Tick arrives, the batch is first sorted by
    // (from, to, per-link arrival order) and only then drawn
    // against: the loss draw may drop a message; survivors are
    // queued per directed link with due = now + a delay draw;
    // the duplication draw may queue a second copy. Arrival
    // order across senders therefore never reaches the RNG:
    // the batch's contents are fixed by the barrier (§7), and
    // the draws are a function of the sorted batch. On
    // Tick(ms): now += ms; the due set across all links is
    // collected and sorted by (due, from, to, queue order),
    // shuffled with the run's RNG when reorder is on, and
    // delivered — sends of NodeMsg.Peer(env) into
    // mailboxes[env.to - 1], attempted with a zero
    // deadline in the sorted (or shuffled) due order,
    // until one is refused or MAILBOX_CAP (§1) sends to
    // that mailbox have been made in this window. The
    // first refused message and everything behind it to
    // that mailbox stay queued in their link queues for
    // the next tick (with reorder on, the next window
    // reshuffles the remainder with everything else);
    // delivery to the other mailboxes goes on. A refusal
    // is not a loss: it is never counted as loss and never
    // consumes a loss draw. Loss is counted only on the
    // loss draw, a down link, an eviction (a message
    // larger than link_queue_max counts as eviction), a
    // dropped peer, the closed-mailbox purge below, and a
    // malformed from/to. This attempt rule replaces the
    // computed quota an earlier draft required; it is
    // deterministic, NOT equivalent to that rule — a node
    // task may drain messages before the net handles the
    // Tick, so delivered counts can differ from a computed
    // quota's. Determinism rests on two things: the single
    // executor's schedule is a fixed function of program
    // state (§7), and a zero-deadline send's outcome
    // depends only on the mailbox's occupancy at that
    // moment, never on wall time. A multi-executor build
    // would need the computed rule back, and with it a
    // channel length query (struck by D-072) or a count
    // passed in. Messages past the attempts stay queued
    // for the next tick, so delivery is at-least-once and
    // duplicates are the protocol's problem, exactly as
    // the C's README requires of its transport — and no
    // real deadline is ever a protocol input, because
    // delivery is attempted only at ticks. A delivery send
    // that fails ChannelClosed is teardown (§7): the link
    // is purged, as stated below.
    // Then NodeMsg.Tick(ms) is broadcast to every mailbox
    // of a node still in the cluster, under a never-drop
    // rule: each broadcast send is retried across deadlines
    // until it lands or the channel closes — the broadcast
    // is the only positive-deadline SEND in this task (the
    // inbox receive also waits, 1000 ms, but a receive is
    // not a send). A Tick is never
    // dropped — the quota bounds what precedes it and the
    // node drains as it processes, so room always comes, for
    // a mailbox someone reads — and the barrier (§7) can
    // therefore never hang waiting for an ack to a Tick a
    // live node never saw. A mailbox nobody reads is never
    // written: a node the driver has shut down (§7: a
    // removal it saw applied) is announced here with
    // DropPeer, and from then on the broadcast skips its
    // mailbox entirely — 64 unread Ticks would fill it
    // (CAP 64) and the never-drop broadcast would block on
    // it forever (management's third read, item 5).
    // On Send for a link that is down, or to or from a dropped
    // peer: dropped and counted. Per-link queues are bounded:
    // a link holding link_queue_max bytes drops its OLDEST
    // queued message to make room (counted as loss) — a peer
    // can force only a bounded queue, never an unbounded one.
    // On DropPeer(id): purge its queues, drop its traffic —
    // every queue to or from id is purged,
    // later traffic for id is dropped on arrival, and the
    // Tick broadcast skips id's mailbox from then on
    // (above); a delivery that fails ChannelClosed (the
    // mailbox is gone) purges that link the same way. A removed node therefore leaves
    // no queue behind (R8's other half: the core removes the
    // peer from its list; the driver tells the net to forget
    // it here).
    // Every draw — loss, delay, duplication, shuffle — comes
    // from the one Rng seeded at spawn, taken in the sorted
    // order above, so a run is a function of its seed and its
    // command script. The loop ends when the inbox closes and
    // drains.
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

pub struct:CheckMsg = {
    int32:from;        // the node whose apply violated a check
    int32:code;        // 1 = index not the next expected;
                       // 2 = log-matching mismatch at the index;
                       // 3 = entry id not increasing (Normal entries)
    int64:idx;
    int64:term;
};

pub async func:run_cluster = SimReport(move SimConfig:conf);
    // Builds the cluster, runs it, and returns the report.
    // conf moves in: run_cluster is spawned as the run's root
    // task, and an owner crosses a spawn only into a move
    // parameter (CONCURRENCY §5.1).
    // The run is paced by the tick barrier (below): a tick is
    // not issued until the previous one has settled. The
    // script's actions for a tick (submits, partitions healed
    // or opened, crashes, snapshot commands, membership steps)
    // are issued at barrier points, between ticks, in script
    // order; membership follow-ups are acted on there too —
    // SufficientLogs submits the AddVoting step, and the step
    // is also re-derived at every barrier point from the
    // store images, so a dropped event costs a tick, not the
    // step (§5); an applied own-Demote on the leader submits
    // the Remove step (R10: the follow-ups the C took from
    // inside callbacks, taken here from outside). A node
    // whose removal the driver has seen applied is told to
    // end: the driver sends Shutdown on its mailbox — its
    // incarnation returns cleanly (§5); R8's ending, driven
    // from outside for a node that cannot see its own
    // removal, e.g. one that was down when it applied — and
    // announces it to the net with DropPeer (§6).
    // Reply channels for the driver's submits are made by a
    // `gives` factory (the chan_levels.npk idiom) called from
    // run_cluster's own scope: the factory's channel is
    // reclaimed at the caller function's exit, not the
    // factory's and not at the end of the loop iteration
    // that called it, so a script-sized number can be
    // created across the run
    // and kept (stub build, item (g)) — where one created
    // directly in the tick loop's body would be reclaimed at
    // the iteration's end (item (f)). One per Submit, never
    // shared (§1); while the driver waits at the barrier it
    // drains every outstanding reply channel alongside the
    // events channel, so no node's immediate outcome can sit
    // in a full reply channel and wedge it short of its ack.
    // Teardown, in order — every step is the driver's own
    // act, and no step waits on a scope exit or a join (the
    // first draft's order did: supervisors ended when the
    // life channels closed, the life channels closed as
    // scopes exited and joins completed, and the joins
    // waited on the supervisors — a cycle; management's
    // second read, F4):
    //   1. the driver closes the nodes' mailboxes:
    //      incarnations drain and return, sending their
    //      Downs;
    //   2. the driver closes the life channels: supervisors
    //      drain and forward the Downs already sent (§5) and
    //      return;
    //   3. the driver closes the state machine's inbox, then
    //      the net inbox, then the events and checks
    //      channels — the driver's own closes, in this step,
    //      not scope exits after the join: steps 1–3 wait
    //      for no task to return, so this step is always
    //      reached, and a never-drop send still retrying on
    //      events (an incarnation's final effects, a
    //      supervisor forwarding a Down) meets a closed
    //      channel here and finishes, instead of filling a
    //      CAP-64 channel nobody is reading while the step-4
    //      join waits on the very tasks retrying — the cycle
    //      the second revision's "close as their scopes exit"
    //      left behind (management's third read, F4);
    //   4. the spawn block joins (D-062) — after the join,
    //      no task exists that could write a store;
    //   5. only then does the driver read the final store
    //      images for the report's checks: the stores are the
    //      driver's own and outlive the block, and reading
    //      after the join — not before — is what makes the
    //      images final rather than mid-handler.
    // A send to a closed channel fails ChannelClosed; during
    // teardown that failure is expected — the net drops
    // undeliverable messages instead of requeueing them, and
    // the shells discard the Result of an effect send that
    // meets a closed channel.

pub async func:sm_run = NIL(Channel<SmIn, 2i32, 64i64>:inbox,
                            Channel<CheckMsg, 3i32, 64i64>:checks);
    // The state machine every node applies to — one task, one
    // channel, all nodes (fan-in). It keeps each node's applied
    // log and checks at apply time: the index is the next
    // expected; an index applied anywhere has the same term
    // and entry id everywhere it is applied (log matching /
    // state-machine safety); entry ids increase along each
    // log — the id rule over Normal entries only: NoOp and
    // membership entries carry no command id and are checked
    // for index and term like the rest (R6). A violation is
    // sent on checks and the run fails. The checks are per-node
    // sequential or cross-node comparisons, so their verdict
    // does not depend on the order nodes' applies arrive in.
    // Restore resets the node's record to the snapshot point:
    // everything recorded past the point is discarded, the
    // snapshot's serialised state is adopted as the state at
    // the point, and the next expected index becomes
    // last_idx + 1 — which is what lets a restarted node
    // re-apply from its snapshot point (or from the start)
    // without tripping the index check. SnapReq is answered
    // with the node's applied state serialised (the entries'
    // ids and terms — the sim's state is the log itself), as
    // of the requested point, which the channel's order
    // guarantees (§1).
```

**The tick barrier.** A run is a function of its seed and its
command script — the plan's determinism promise (PLAN.md,
decision 7) — and the barrier is what makes that true rather
than hoped. The driver issues `NetMsg.Tick` for tick *t* only
after tick *t−1* has settled: every node the driver believes
live has sent its `Event.TickAck` for *t−1* (§5: the ack is
sent after that tick's peer, state-machine and advisory
effects are in their channels, under a never-drop rule — the
ack is the tick's LAST effect, so the events the driver
drains while waiting are exactly the tick's, no earlier and
no later). While waiting, the
driver drains the events channel, buffering the advisory
events; at the barrier point it acts on them in node-id order
and issues the script's actions for the tick. Three facts do
the work. Per-channel order: a node's effects precede its ack
in the net's inbox, because the shell awaits each send before
the ack is sent — so when every ack is in, every effect of the
tick is in the net's window, and the window's contents are a
function of the protocol state, not of thread timing. The
net's sorted draws (§6) then make the schedule a function of
the window. And liveness changes only at barrier points:
crashes are driver-issued `CrashNow` messages, and every
ending — crash, self-removal, shutdown — reaches the driver
as a forwarded `Event.Down` on the one events channel (§5):
the driver reads no life channel and has no second wait to
miss one by. The expected-ack set is therefore never a
guess — a node that crashes mid-window is excused by its
`Down`, and its next incarnation acks the ticks it actually
processes. One more fact underlies the three: the whole
simulator runs on ONE executor — driver, net, supervisors,
incarnations and the state machine are tasks on a single
thread of control, interleaving only at awaits, and every
await is on a channel whose contents the barrier has fixed.
§6's delivery rule rests on the same two facts: the
schedule is a fixed function of program state, and a
zero-deadline send's outcome depends only on the mailbox's
occupancy at that moment. On several executors neither
holds, and the determinism promise is not made for
several.
The determinism check compares what this makes comparable: the
net's delivery schedule (its deliveries, in order) and the
final store images — same seed, same script, identical both.

**Invariants the run is judged by** (checked by the driver and
`sm_run` together, reported in `SimReport`): election safety
**per term over the whole run** — the driver keeps the history
of `LeaderChanged` events and reads only **leaders' own
claims** (events whose sender is the leader they name, in the
term they carry); two different leaders claiming one term at
any points in the run fail it, not only two alive at once;
log matching and state-machine safety at apply; committed
entries are never lost, including across crash/restart (the
final store images and applied logs are compared at the end);
no stall past `stall_limit` while a submit is uncommitted;
and no trap, ever — a trap is the run failing, with the
failsafe's exit as the evidence.

**The failsafe census.** The driver's `failsafe` names every
error a run can reach: the §1 constants (`BadConfig`,
`OverLimit`, `StoreFailed`, `LogRange`, `Malformed`), the prelude's channel
errors (`ChannelClosed`, `DeadlineExceeded`, `StaleHandle`)
and the runtime set (`IntOverflow`, `DivByZero`,
`DivOverflow` — `rng_below`'s `%` is the reachable site, and
a division or remainder asks REACH-002 for BOTH arms: the
pin's own library makes the point at lib/nsys.npk l.240,
where a `%` in a widely-imported module asked every importer
for `(DivByZero)` and `(DivOverflow)` arms — so both are
named here — `OutOfBounds`, `HeapOom`, `HeapBadRequest`,
`WildLeak`, `StackExhausted`, `MachineFault`, `Unreachable`,
`DecreasesViolated`, `LimitViolated`). A `(*)` arm does not
discharge the census (REACH-002); each is named, and an
unlisted error reaching the failsafe is a contract defect,
reported as such.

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
