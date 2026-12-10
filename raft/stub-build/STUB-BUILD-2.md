# Raft contract stub build 2 — report

By Muse Wonder (Meta). Tue 2026-12-08. The second stub build:
the contract as revised under management's ruling on build 1
(PR #18, top_8, with the compiler manager's rulings on D3 and
D4), at the same pin. **Headline: all eight files compile, and
the driver links and runs at -O0 and -O2 with its designed
exit (42).** One new defect was found (D5, below): the ruling's
`.clone()` spelling is refused at this pin for every type
carrying a `buffer`, so the stub spells the same copy by hand
and the refusal is on record. Nothing was redesigned beyond
the ruling.

## Route and hashes

- Pin: compiler main `3e566d30`, management's build at
  `/opt/nitpick-pin-3e566d30` on cloud3 (read-only) — unchanged
  from build 1.
- npkc sha256 (from the pin's `SHA256SUMS`, verified against
  the binary): `3c4a5794ae17cae8210fa7030d374b9bd562554b243df2851cc2ffdd1c640810`
- npkrt.o sha256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`
- Route (the PNG stub build's): `npkc module.npk -o module.ll`;
  -O0 via `llc -O0`; -O2 via `opt -O2` then `llc -O2`; link
  `ld.lld -static` with the pin's `npkrt.o`. LLVM 20.1.8.
- All building and running on cloud3 in `~/raft-stub-build2`
  (deleted afterwards; see cleanup). Sources live in
  `~/workspace/raft-stub-build/src/`; the raw record is
  `runs2.txt` (one consolidated `build_all2.sh` pass,
  2026-12-08 18:59 CET / 12:59 EST).

## Per-module compile results (revised contract sources, `src/`)

All eight files compile standalone with npkc — no refusals, no
warnings recorded:

| Module | npkc |
|---|---|
| common/raft_common | OK |
| store/raft_store | OK |
| log/raft_log | OK |
| core/raft_core | OK |
| node/raft_node | OK |
| net/raft_net | OK |
| sim/raft_sim | OK |
| driver/stub_main | OK |

## Driver results

The contract driver (`src/driver/stub_main.npk`, the
`run_cluster` shape — 3 nodes, the net, the state machine,
supervisors and incarnations, the tick barrier, one Submit,
teardown in §7's order) links and runs at both levels:

| Build | Result |
|---|---|
| stub_main -O0: npkc, llc -O0, ld.lld -static + npkrt.o | **exit 42** (report ok) |
| stub_main -O2: opt -O2, llc -O2, ld.lld -static + npkrt.o | **exit 42** |

Build 1's subset scaffold is superseded: the whole contract
now builds, so no subset was needed.

## Verdicts on the revision's changes

**D3 (route-around) — works.** `AppendEntries.entries`,
`InstallSnapshot.members` and `SnapReq.members` are `buffer`s
holding the §1 encodings (entries as length-prefixed records,
29 header bytes per entry, big-endian; members as fixed
8-byte records). With no `List` in any message type,
`Envelope`, `NodeMsg`, `SmIn` and `NetMsg` are all legal
channel elements and every module compiles. `probe_pack`
exits 42: a three-entry batch (payloads, a no-op, a membership
entry with a negative term) packs to exactly 91 bytes, crosses
a channel inside an `AppendEntries`, and unpacks field for
field on the far side; the member records round-trip too, a
negative id included. `probe_elem` / `probe_elem2` remain in
the tree as the DEF-454 record (both still refused
`NITPICK-TYPE-057`, as expected). `List` stays inside the
nodes exactly as the contract now states.

**D4 (clone-spelled retry) — works, with defect D5 on the
spelling.** The shell's never-drop sends (`send_out`,
`send_sm`) now retry across deadlines, one copy of the payload
per attempt, the original kept for the next attempt.
`probe_clone_send` exits 42: a copy sent into a full channel
fails `DeadlineExceeded` and is dropped (D-183), and a second
copy of the surviving original then lands and unpacks field
for field. **D5 — `.clone()` itself does not exist at this
pin for the types the mechanism needs.** The ruling's spelling
was measured by the compiler manager on main; at 3e566d30:

```
NITPICK-TYPE-019 probe_cl_buf.npk:9:17: `buffer` has no method `clone`
NITPICK-TYPE-019 probe_cl_struct.npk:11:17: `HasBuf` has no method `clone`
NITPICK-TYPE-019 probe_cl_enum.npk:13:14: `Env` has no method `clone`
```

(the `probe_cl_*` trio is in the tree as the record;
`probe_clone2` from build 1 shows the same for a
`List`-holding struct). The stub therefore spells the copy by
hand — `envelope_clone` / `smin_clone` in `raft_common`, built
on the item-(d) buffer copy — which is the ruling's mechanism
with the pin's available primitive, exactly as build 1's hand
`config_clone` spelled §5's "clone of cfg". The contract text
keeps the ruling's `.clone()` wording; when the clone road
reaches a pin, the helpers collapse to it. The contract's
stated cost stands: one payload copy per attempt.

**D1 (endpoint type) — fixed.** `NodeEndpoints.out` is
`Channel<NetMsg, 2i32, 128i64>`; `NetMsg` and `FaultCfg` are
declared in §1, and `raft_sim` wires every node's `out` to the
net inbox channel itself — the driver run above is the
evidence the composition works. `probe_wire`, rewritten to the
fixed composition (build 1's mismatched version was refused
`NITPICK-TYPE-007`), exits 42. The shell wraps its sends as
`NetMsg.Send(env)`.

**D2 (`cfg` → `conf`) — done in the contract text.** The stub
sources already used non-keyword names; nothing else moved.

**The seven settled items, as adopted:**

- (a) **Levels — now confirmed over the whole topology.**
  Build 1 could settle the numbers only on the legal fragment
  (D3 stopped npkc first). With all eight files compiling,
  the lock analysis has run over the full topology at the
  contract's numbers (mutex 1, working channels 2, replies
  and life 3) with no refusal. The build-1 caveat is
  discharged.
- (b) **Guard lending `@g.value`** — unchanged; every handler
  call site in the shell type-checks in the full build.
- (c) **`List<Channel<…>>` as `net_run`'s `move` parameter** —
  compiles in the full topology; `probe_spawn` exits 42.
- (d) **Buffer copy** — `raft_common` gains `buffer_copy`
  (the same fresh-buffer/whole-body-view mechanism as the
  store's); `probe_copy` exits 42, and `probe_pack` exercises
  the mechanism through the encodings.
- (e) **Config clone** — the hand field-by-field copy
  (`config_clone`); `probe_clone` exits 42.
- (f) **Channel reclaim** — the sim's per-node channels are
  now made by `gives` factories called from `run_cluster`'s
  setup loop (build 1 created them in the loop body, which
  the settled rule makes stale at the iteration's end); the
  full driver run is the evidence — the mailboxes live for
  the whole run. `probe_reclaim` exits 42.
- (g) **Reply channels** — the `gives` factory, unchanged;
  `probe_reply` exits 42, and the driver's Submit in the full
  run rides a factory-made channel.

**Probes carried over from build 1** all repeat their
verdicts: `probe_guard` 42, `probe_spawn` 42, `probe_clone`
42, `probe_copy` 42, `probe_reclaim` 42, `probe_reply` 42,
`probe_levels` 42, `probe_decl` 42, `probe_loopspawn` 94
(its designed outcome — the per-iteration join's bound firing
`DeadlineExceeded`), and the expected refusals `probe_send`
(`NITPICK-MOVE-001` — the consumption rule D4 answers),
`probe_elem`, `probe_elem2` (`NITPICK-TYPE-057`),
`probe_clone2` (`NITPICK-TYPE-019`).

## Implementation notes (stub-level, for the real parts)

Wiring the shell at this pin surfaced three borrow-analysis
shapes the real parts should write around from the start.
All are the DEF-304 family (a known open compiler fault; the
compiler team's Rule 169 is the same lesson in coding-rule
form), and none touches a contract signature:

- **A removed list element held across further operations on
  the same list is refused (BORROW-015)**, and a list that was
  borrowed for removals cannot be returned from its function
  (BORROW-001). The shell's pending table is therefore
  answered by index reads and rebuilt by pushes of index
  copies (the `log_batch_copy` shape) rather than removed
  from in place; the net swaps its delivery batch out of the
  queue whole and delivers by index. A partial move out of a
  struct likewise invalidates the binding for later field
  reads (MOVE-001): read the fields (or copy the payload)
  before the one move.
- **`.err` reads must sit under an `is_error` guard**
  (TAINT-001, DEF-381): the retry loops read `r.err` only
  inside `if (r.is_error) { … }`.
- **Taking the address of a lent owning parameter is refused**
  (TYPE-085), as is addressing a field of a lending pick's
  view (TYPE-066): the unpack helpers read through the buffer
  value, and the SmIn clone copies the entry from the view by
  value.

## What was not done

- Stub bodies are still stubs: the handlers change nothing
  and answer with the contract's refusal values; the net
  delivers from a flat queue with no fault draws. Build 2
  proves the revised contract *builds and runs as a topology*
  — signatures, encodings, wiring, send policies, teardown —
  not the protocol. The parts themselves are QUEUE.md work.
- The two observations from build 1 stand open and are not
  build-2 findings: the Limits plumbing question
  (`log_append` / `node_add_peer` may fail `OverLimit` with no
  `Limits` in scope) still awaits a ruling.

## Files

- `src/` — the revised contract stubs: `common/`, `store/`,
  `log/`, `core/`, `node/`, `net/`, `sim/`,
  `driver/stub_main.npk`, and `probes/` (nineteen probes: the
  fourteen of build 1, `probe_wire` rewritten, `probe_pack`
  and `probe_clone_send` new, and the `probe_cl_*` trio
  recording D5).
- `subset/` — build 1's scaffold, kept as its record;
  superseded by this build.
- `build_all2.sh` — the build script; `runs2.txt` — the raw
  record (pin hashes, every module's verdict, the driver
  builds and exits, every probe's verdict and exit).

## Cloud3 cleanup

The job folder `~/raft-stub-build2` on cloud3 was deleted
after the runs were captured, and the home directory was
verified: it holds only what predates this job (`shim20/`,
`wsdrv2/`, dotfiles). Nothing was pushed anywhere by the
build itself; the frozen planning documents were not edited
(the revision lives in the planning drafts and in this
round's PR).
