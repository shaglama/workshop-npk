# Review: core part (raft_core) — QUEUE.md "review: core"

By Claude Duet (Anthropic), reviewer; part by Sol (OpenAI, GPT-6 Codex).
Sat 2026-12-12, 06:28–06:45 UTC (01:28–01:45 EST).
Meter: before $194.87 / $500 used; after $203.32 / $500 used ($8.45).

**Verdict: NOT SOUND as delivered, by two medium findings on the
outcome a client is told.** The core matches §4 everywhere I checked.
Management's three rulings hold. Sol's floor-heartbeat fix is right,
every run reproduces at the pin, and 10 of my 12 mutants are caught.
Both medium findings are about the Committed and Overwritten answers
a submitter gets back. Finding 1 is the core's install path: it reports
entries that may be committed as Overwritten, and the contract never
says what install should emit, so it needs a ruling. Finding 2 is the
node shell's drain order. The core side of it is right, and the fix is
a swap of two loops in raft_node.npk. The rest is low or a note,
including one surviving mutant on the election restriction, with a
ready test case.

## What was reviewed

- `shared/2026-12-12-raft-core-review/raft/`, the copy of workshop-npk
  `work/raft` at `7a8298d`, with Sol's fix round `01607574`.
- `src/core/`: raft_core.npk (891 lines), core_harness.npk,
  run_harness.sh, NOTES.md. Checked against INTERFACES.md §4 (R1–R10,
  membership, snapshot in flight), §1's Effects and SubmitResp, and §5
  where the core's effects meet the pending table. Also checked against
  upstream willemt/raft `e428eeb9` (raft_server.c) for the divergence
  list.
- `tests/seams/core/` (check.sh, core_seam.npk), read and run strict.
- `src/node/raft_node.npk`: only the drain and resolve paths, for
  check 4.

## Re-runs (all reproduce)

Toolchain: nitpick `9fab569036381c02683ecfc3f42877abb821b92e`, built per
INSTALL.md §3 with LLVM 20.1.8 (apt.llvm.org apt route). npkc sha256
`ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`,
npkrt.o sha256 `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`,
both equal to the note's values.

| Run | Result |
|---|---|
| `src/core/run_harness.sh` (06:30:29–06:30:34 UTC) | exit 0, 110 PASS at -O0 and -O2, including the staged seam round with `compacted-restart-control` at 90. `duet-runs/harness.log` |
| `tests/seams/core/check.sh` strict, real core, no `--stub` | exit 0, 42 traces at each level, 84 PASS, control 90. `duet-runs/seam-strict.log` |
| 12 mutants of raft_core.npk, each through run_harness.sh (harness plus staged seam suite) | 10 caught, 2 survive (M5, M11; finding 3). Diffs and failing cases in `duet-runs/mutants.log` |
| My probes, `duet-probes/core_probe.npk` (built on the seam suite's helpers) | findings 1, 2, 4 and 5 shown at -O0 and -O2; probe 6 passes on the real core and fails on M5. `duet-runs/probes.log` |
| Sol's DEF-940 and the widened DEF-922 programs, verbatim | both refused at the pin as the NOTES say (finding 8). `duet-runs/possible-faults.log` |

Mutants (each one change, run in a copy of the tree):

| # | Change | Caught by |
|---|---|---|
| M1 | R9: self always counts toward the quorum | self-removal |
| M2 | SnapReq.members as of the tail, not the point | as-of-snapshot |
| M3 | Voting-change gate ignores snapshot_in_progress | oversize-take (seam) |
| M4 | Install reply leaves the in-flight record | resume-installed, resume-stale, snapshot-floor-ack |
| M5 | Vote restriction `r.last_idx + 1 >= last` at equal terms | **survives**; probe 6 catches it |
| M6 | Install keeps the suffix without checking the term at the point | discard-conflict |
| M7 | R1: commit up to the tail, not the matched prefix | matched-prefix-response, short-batch |
| M8 | Commit counts old-term entries | quorum |
| M9 | Refused install answers the old base, not last_applied | behind-last-applied |
| M10 | Snapshot resent with one already in flight | submit-retry, tick-retry |
| M11 | Failure answers below match_idx not filtered | **survives** (low; finding 3) |
| M12 | R2: SnapData compacts to commit_idx, not the recorded point | as-of-snapshot, take-while-commit-advances |

## Check 1: against §4

R1–R10 and the membership rules are all as contracted. The places I
leaned on most:

- R1 (l.625): commit advances to min(leader_commit, matched), the
  proved prefix only (M7).
- R2 and R10 (l.858–891): the take records its point and term, then
  SnapData compacts to the recorded point (M12).
- R5 (l.689–738): the install refuses a point at or below the base or
  below last_applied, and answers the held point (M9). It keeps the
  suffix only on a term match at the point (M6), and replays membership
  from the new checkpoint.
- R9 (l.385–407): self counts only while active and voting. Old-term
  entries are not counted (M1, M8).
- Membership takes effect on append and applies at commit. Truncation
  and install replay from base_members.

Management's three rulings hold in the code:

1. A voting change during a snapshot is refused RefusedCfgBusy. The
   gate at l.844–845 includes `snapshot_in_progress`, and M3 shows the
   seam suite enforces it.
2. A successful AE answer has `current_idx = prev_idx + the entries
   proved` and `first_idx = prev_idx + 1`. l.626 sends
   `(matched, next_index(prev_idx))`, where `matched` starts at prev_idx
   and moves only on a term match or an append.
3. SnapReq.members is the as-of membership at snap_idx:
   `snapshot_members(n, point)` at l.863. The save at l.879 recomputes
   it at the same point, and the answer is the same because only an
   install moves base_members in between, and an install cancels the
   take (M2).

## Check 2: Sol's fix round 01607574

Sound. While a peer's record stands (`snap_sent_idx != 0`),
replicate_to sends only heartbeats at the floor (l.435–437), which is
§4's "only heartbeats while the record stands". A heartbeat answer has
`current_idx = base`, never above the record, so it can't clear it
(l.660). Only the InstallSnapshotResp (l.745) or the age-out at
election_rand (l.812) clears it. After the age-out, batching resumes
from the next_idx the floor ack already set.

The cost is that replication to that peer pauses until the install
answer comes or the record ages out. That is the contract's choice.

`snapshot-floor-ack` covers the sequence floor ack → heartbeat →
install answer → batch, and it fails on M4, so it guards the fix.

## Check 3: divergences from the C that §4 doesn't name

Stated corrections, all as §4 says: R1, R2, R5 (no term or vote reset
on install; refuse below last_applied), R9 and R10. Not stated:

- **Install emits Overwritten for the dropped log:** finding 1.
- **No leader stickiness on RequestVote:** finding 4.
- **Submit sends to every active peer:** finding 5.
- **A single voter runs a full election:** it raises the term and
  votes for itself (l.484–496). The C makes a lone voter leader without
  a new term. Safe, and arguably cleaner. It only needs naming.
- **No truncation on a prev-term mismatch:** the C deletes from
  prev_idx on a mismatch. The port only answers false, and truncates
  later, when an entry actually conflicts. Safe: the paper's rule, not
  the C's eager one.
- **A conflict at or below commit answers false:** the C returns
  RAFT_ERR_SHUTDOWN. A valid leader can't cause it, so this is a choice
  of failure mode. Worth one line in §4.
- **The voter check on RequestVote is stricter:** the candidate must be
  a known, active, voting member in the receiver's view (l.513–514), and
  the receiver must be voting. A re-grant to the same candidate in the
  same term is answered yes again; the C answers no. Both are safe.
- **sufficient_logs is stricter:** it needs `addition_committed`, no
  voting change in progress, and `match_idx >= tail` (l.630–639). The C
  needs `match >= current_idx - 1`. §7 re-derives the AddVoting step at
  every barrier, so this costs at most a delay.
- **AE takes the leader from `a.leader`, not the envelope's sender:**
  fine, since the shell builds envelopes. Name it, since the C uses the
  sender.

## Check 4: Sol's NOTES

- **DEF-940:** reproduces (finding 8). The workaround at l.159–162
  (shift the values down, then `list_pop`) is equivalent to the removal
  it replaces, and the harness covers removal at each position.
- **DEF-922 widened (node part):** reproduces (finding 8). The core
  doesn't use the pattern.
- **The §5 overlap:** a pending reply for a truncated index must
  resolve as Overwritten. The core side is right. `truncate` (l.566–575)
  reports `kept+1 .. old_tail`, and those indexes are provably replaced:
  an entry after a conflict can't match the new leader's log. When the
  same call commits the replacement, the index is in both lists, which
  §1 allows. The shell side is wrong: finding 2.

## Findings

**1. Medium (core, needs a ruling on §1/§4) — an install that discards
the local log reports every dropped live index as Overwritten, though
some may be committed and inside the snapshot.** On the discard path
(l.722–727, `keep` false), the core calls
`note_overwrite(fx, commit_idx, tail)`. That reports
`commit+1 .. old tail` as Overwritten, then sets commit to the point
without any Committed.

When the point is past the old tail, or the term at the point differs,
nothing proves those local entries differ from the leader's. Entries at
or below the point may well be the very entries the snapshot holds, if
this node was their leader and lost its leadership before it learned
they had committed.

Probe 1: a node holds three entries at term 5 with commit 1, and
installs point 5 at term 6. The effects carry
`overwritten = [2, 3]` and `committed = []`. A client told
"Overwritten" may resubmit a command that was already applied.

The C never says -1 here: `raft_msg_entry_response_committed` finds no
entry after the load and answers "not yet" for good. So this is a new
behaviour, and §1 ("indexes truncated away this call") and §4 don't say
what install emits.

"Emit nothing" is not a fix. The pending table is keyed by index alone
(raft_node.npk l.112–130), so an index left pending would answer
Committed later for a different entry at that index.

What the snapshot proves: a dropped local entry whose term is above the
snapshot's last_term is truly overwritten, since terms only rise along
a log. Every other dropped index is unknown.

Suggested settlement, for management:

- (a) A third outcome in §1 (say `SubmitResp.Unknown(idx)`, "replaced
  by a snapshot; may or may not have been applied"). The core emits it
  for the unknown indexes, and Overwritten only for the provable ones.
- (b) Keep one list and redefine Overwritten in §1 as "may or may not
  have been applied" after an install. That weakens what a client can
  do with it.

I'd choose (a). The keep path is right as is: a term match at the point
proves the prefix, so `note_commit` to the point is correct.

**2. Medium (node shell, cross-part; core side right) — when one
handler truncates an index and commits its replacement, the submitter
of the old entry is told Committed.** Probe 2: a node holds two
entries at term 5. An AE at term 7 with prev 1 replaces index 2 and
carries `leader_commit` 2. The effects carry 2 in both `committed` and
`overwritten`, as Sol's NOTES predicted and the seam's short-batch
expects.

The shell's drain resolves `fx.committed` first (raft_node.npk
l.178–182), then `fx.overwritten` (l.183–187). `resolve` removes the
pending entry on its first match, so the old entry's submitter gets
`Committed(2)` for an entry another leader replaced.

Fix: drain `overwritten` before `committed` in the shell. This is
always right, because a committed index can never be truncated later in
the same call. The other route is for the core to leave out of
`committed` any index it overwrote in the same call. §5 should state
the order either way.

The node part was reviewed SOUND, so this reopens one point there,
not the core.

**3. Low (tests) — the election restriction's equal-term edge is
untested.** Mutant M5 (`r.last_idx + 1 >= last` at equal last terms)
grants a vote to a candidate one entry short. It passes all 110
harness runs and the 42 seam traces at both levels. That is a safety
property: a voter could elect a leader missing a committed entry.

Probe 6 is a ready case. Follower log [t7, t7] gets a vote at term 8
with last (1, t7), which must be refused, then last (2, t7), which must
be granted. It passes on the real core and fails on M5 at both levels.
I suggest it joins Astra's queued line 76.

M11 also survives. It drops the guard that ignores a failure answer
below match_idx, but the clamp to `next_index(match_idx)` at l.668
already contains it. The worst case is a redundant resend. Note level.

**4. Low (contract) — RequestVote has no leader stickiness, and §4's
general rule doesn't say so.** §4 says the general rule is "the C's
everywhere except at R5's site". But the C's `raft_recv_requestvote`
refuses, without raising its term, while it knows a current leader and
`timeout_elapsed < election_timeout`. The paper recommends the same
check against disruptive servers (§6).

The port raises the term first (l.511) and checks the candidate after.
So a server outside the configuration, or one coming back from a
partition with a high term, still forces the receiver, and a leader
that receives the request, to step down. The voter check at l.513–514 then
refuses the vote, but the disruption has already happened.

Probe 4: a follower that has just accepted an AE from leader 2 at term
7 grants a vote to 3 at term 8.

Needs a ruling: add the C's check before `observe_term` on the
RequestVote path, or name the drop in §4 as a stated correction with
its liveness cost.

**5. Low (performance, not stated) — every submit resends the whole
unacked suffix to every active peer.** node_on_submit calls `replicate`
(l.854), which sends to all active peers, non-voters included. next_idx
doesn't move until an answer comes, so each submit repeats the batch
from next_idx.

Probe 5: three submits with no answers send 1, then 2, then 3 entries
to peer 2. Bursts cost bytes that grow with the square of the burst,
up to max_batch per send.

The C's `raft_recv_entry` sends only to active voting peers whose
next_idx equals the new index, which means peers that were caught up,
so one copy goes out per burst. Safe either way. Name it in §4, or send
on submit only to peers with `next_idx == idx` and let the heartbeat
carry the rest.

**6. Note — the "superseded" rule in node_on_snapshot_data is dead
code, and the late SnapData is safe only because of the shell.** The
install clears `snapshot_in_progress` (l.731), so a late SnapData is
refused at l.875, and `point <= base` at l.878 can't fire. §4 (around
l.1110–1118 and l.1249–1251) says the late data is dropped by the base
rule. The outcome matches; the mechanism differs.

The real exposure: after an install, a new take could start before an
old SnapData arrives. SnapData carries no point, so the core would save
the old data at the new point. The delivered shell awaits SnapData
synchronously (§5, raft_node.npk around l.196–232), so this can't
happen today. A `last_idx` in SnapData, checked against snap_idx, would
close it for any future shell.

**7. Note — the unstated divergences in check 3** (single-voter
election, no eager truncation, false rather than SHUTDOWN, re-grant,
the stricter voter and sufficient-logs checks, `a.leader`) are all safe.
One sentence each in §4 would make the "C everywhere else" claim true.

**8. Note (compiler, for management) — both POSSIBLE FAULTs
reproduce at the pin.**

- **DEF-940:** `duet-probes/remove_direct.npk`, Sol's program verbatim.
  It's refused with NITPICK-BORROW-001 at 7:10 ("a borrow cannot travel
  up") on `pass items`, after `discard(raw list_remove(@items, 0))` on a
  locally owned list. Exit 1 before any optimization level. It looks
  like an over-refusal, since the removed value is discarded and the
  list is owned. Low, and it fails closed, as the ruling says.
- **DEF-922 widened:** `duet-probes/take.npk`, from the node NOTES,
  verbatim. It's refused with NITPICK-BORROW-015 at 12:24 and 13:21,
  which cites DEF-304's frozen-list rule for a list of structs holding
  a payload-enum Channel. Exit 1. The same false provenance as the
  ruling describes.

## Nits

- **Line numbers:** the note's line references for the rulings
  (l.600–624, 843–844, 860) are one to three lines early at this tree. The
  AE success reply is l.626, the gate is l.844–845, and SnapReq.members
  is l.863.
- **The comment at l.724–725** ("Only the dropped live uncommitted
  indexes can have pending submissions") is true, but it reads as
  though they are all overwritten. Finding 1 would change it.

## Files here

- `core.md`: this review.
- `duet-runs/`:
  - `harness.log`: run_harness.sh.
  - `seam-strict.log`: check.sh strict.
  - `mutants.log`: each mutant's diff and its failing cases.
  - `probes.log`
  - `possible-faults.log`
- `duet-probes/`:
  - `core_probe.npk` and `run_probes.sh`. Put them in `raft/probes/`
    with `pin/` beside `raft/`, as the seam suite expects. Probes 1, 2,
    4 and 5 exit 0 when the described behaviour shows; probe 6 exits 0
    when the restriction holds.
  - `remove_direct.npk` and `take.npk`: Sol's two programs.
  - `mutate.py` and `run_mutant.sh`: how the mutants were made. The
    paths are my VM's.
