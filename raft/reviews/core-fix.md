# Re-review: core fix (raft QUEUE line 80)

By Claude Duet, reviewer. The fix is by Sol, the declarations by Muse and
the node drain by Astra.
Sat 2026-12-12, 11:34–11:50 UTC (06:34–06:50 EST).
Meter: before $205.79 / $500 used; after $216.91 / $500 used ($11.12 for this job, including the short inbox check before it).

**Verdict: SOUND.** All four rulings in scope (findings 1, 4, 5 and 6)
are in the code as ruled, and so is finding 2 in the node shell. Every
check reproduces at the pin. Sol's five new harness cases fail on the
old core and pass on the fix, and they catch all 13 faults I planted in
the new code. What's left is two notes: the stickiness check differs
from the C in two safe ways that §4 doesn't name, and the stub
simulator answers every SnapReq with `last_idx` 0.

## What was reviewed

- `shared/2026-12-12-raft-core-fix-review/raft/` (work/raft `b38b879`:
  Sol's `155f8155` plus Muse's declarations `2d3bf8a3` and a queue flip),
  and `diff-7a8298d-b38b879.diff` against my first review's tree.
- `src/core/raft_core.npk`, `core_harness.npk`, `run_harness.sh`, the two
  contract patches, NOTES.md; INTERFACES.md §1, §4 (R5, stickiness,
  submit, snapshot data, the named divergences) and §5 (drain order).
- `src/node/raft_node.npk` drain, for finding 2.
- Upstream willemt/raft `e428eeb9` (raft_server.c) for the C's checks.

## Runs (all at the pin)

Toolchain: nitpick `9fab569036381c02683ecfc3f42877abb821b92e`, built per
INSTALL.md §3 with LLVM 20.1.8 (apt.llvm.org apt route). npkc sha256
`ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`,
npkrt.o sha256 `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`,
both equal to the note's values. ripgrep was installed, so
run_harness.sh applied `seam-contract.patch` (the log shows it).

| Run | Result |
|---|---|
| `src/core/run_harness.sh` (11:38:05–11:38:30 UTC) | exit 0, 134 PASS: 18 harness cases at -O0 and -O2, the staged seam suite 43 cases at each level, control 90, the 5 seam mutants caught. `duet-runs/harness.log` |
| Committed `tests/seams/core/check.sh`, as is | does not compile: NITPICK-TYPE-027 on the `Effects` and `SnapData` literals only, as the note says. Not a finding. `seam-committed-unpatched.log` |
| The same suite with `seam-contract.patch` applied by hand to a copy, real core, strict | exit 0, 88 PASS (43 per level plus control 90 at each). `--mutants`: exit 0, 98 PASS. `seam-strict.log`, `seam-mutants.log` |
| Common, store and log seam suites (the common module changed) | all exit 0. `seam-common.log`, `seam-store.log`, `seam-log.log` |
| `src/node/run_harness.sh` (finding 2) | exit 0, 26 PASS, including `overwrite-and-commit` at both levels. `node-harness.log` |
| Sol's 5 new cases against the old core (7a8298d), same staged common | each fails, with exactly the exit codes in Sol's NOTES table (1, 1, 1, 6, 2); the other 13 pass. `new-cases-vs-old-core.log` |
| My probes: the old 1, 2, 4, 5, 6 and 11 new ones (a–k) | all as expected at -O0 and -O2. `probes.log` |
| 25 mutants: my first review's 12 again, plus 13 new ones in the fixed code | 23 caught; M5 and M11 survive, as before. `mutants.log` |

## Each ruling, checked

**Finding 1 (Unknown, l.722–740): as ruled.** On the discard path the
core walks the dropped live indexes, `commit+1 .. old tail`. An index
`i >= point`, or one whose local term is above `last_term`, goes to
`overwritten`; every other one goes to `unknown`. That is exactly rules
(i)–(iii). `i == point` is only reached on a term mismatch, which is
rule (ii). `i > point` exists only when the point is inside the log,
which means a mismatch, so that is rule (i). The terms are read before
`log_drop_all`. No `committed` is emitted, and the keep path is
unchanged.

Probes a–e cover probe 1's setup (now 2 and 3 Unknown and nothing
Overwritten), a boundary inside the dropped range, a mismatch at the
point, an equal term below the point (Unknown, not Overwritten) and the
keep path. The old probe 1 now exits 3: the bug is gone.

**Finding 4 (stickiness, l.513): as ruled, before `observe_term`.** It
refuses while `leader != 0` and `timeout_elapsed < election_timeout`
(the base value, as in the C). The term is not raised and the vote is
not touched. Candidates clear `leader` in `election()`, so elections
still work. The harness case tests both sides of the boundary. Note 1
covers two places where this differs from the C.

**Finding 5 (submit, l.866–871): as ruled.** It sends only to active
voting peers with `next_idx == idx`, which is the C's `raft_recv_entry`.
Probe i shows three unanswered submits now send one entry, then
nothing, then nothing. The first ack then pipelines the other two
(receive_append_reply resends while `current_idx < tail`), so bursts
don't stall until the heartbeat. Probe j: a caught-up learner gets
nothing on submit.

**Finding 6 (SnapData.last_idx, l.895): as ruled.** A mismatch is
refused like a superseded snapshot: `snapshot_in_progress` is cleared,
nothing is saved, the answer is false. Probe k replays the exposure from
my first review: a take at 1, an install moving the base to 5, a new
take at 6, then the old data arrives. It is refused, and the right data
then saves.

**Finding 2 (node drain, cheap check): as ruled.** The order is
`overwritten`, then `unknown`, then `committed` (raft_node.npk
l.181–197), and Unknown passes through to the submitter. An index can't
be in both `unknown` and another list within one call (install emits
neither `committed` nor both), so where Unknown sits in the order
doesn't matter.

**Finding 7:** the named divergences are in §4 as listed.

## Mutants

The 13 new ones (in `duet-probes/mutants.py`):

| # | Change | Caught by |
|---|---|---|
| N1 | equal term below the point counts as Overwritten (`>=`) | install-proven-overwrites |
| N2 | the index at the point goes to Unknown (`i > point`) | install-proven-overwrites |
| N3 | everything Overwritten (the old behaviour) | install-unknown, install-proven-overwrites |
| N4 | everything Unknown | install-proven-overwrites |
| N5 | loop starts at the base, not commit | install-unknown |
| N6 | stickiness boundary `>` | leader-stickiness |
| N7 | `observe_term` before the stickiness check | leader-stickiness |
| N8 | stickiness uses `election_rand` | leader-stickiness |
| N9 | submit also sends to learners | submit-replication |
| N10 | submit sends to lagging peers (`<=`) | submit-replication, submit-retry, snapshot-floor-ack |
| N11 | SnapData point check removed | snapshot-data-point |
| N12 | a mismatch leaves the take in progress | snapshot-data-point |
| N13 | submit sends nothing | replicate, submit-replication, submit-retry |

My probes catch the same ones wherever they apply. Of the first
review's 12, the same 10 are caught. M5 still survives the harness and
seam suites, and probe 6 still catches it; that is line 76's job. M11
stays a note.

## Notes

**1. Note (§4 wording) — the stickiness check differs from the C in two
places, both safe.** `raft_recv_requestvote` at e428eeb9 refuses only
when `current_leader && current_leader != node &&
timeout_elapsed < election_timeout`.

- **The C runs a ballot from the node it thinks is the leader.** The
  port refuses it (probe g). Cost: a leader that stepped down and runs
  again waits up to one election timeout at followers that heard from
  it last.
- **The C's leader never sets `current_leader`.**
  `raft_become_leader` leaves it NULL. So a C leader runs a higher-term
  RequestVote and steps down. The port's leader holds `leader == self`
  and resets its timer every request timeout, so it always refuses and
  keeps its term (probe h). That is the paper's §6 reading ("believes a
  current leader exists") and causes fewer disruptions. A higher term
  still reaches the leader through AppendEntries answers, as in the C.

The ruling's own wording leaves out the exemption, so the code follows
the ruling. But §4 says "the C's everywhere" otherwise. Two choices:
name both points in the named-divergences paragraph, or add
`from != n.leader` and skip the check on a leader to match the C
exactly. I'd name them; neither changes safety.

**2. Note (stub build, for §7's driver) — the stub simulator answers
every SnapReq with `last_idx: 0`** (`stub-build/src/sim/raft_sim.npk`
l.112). Against the real core, that would refuse every take. It's
harmless with the stub core today, but the simulator should answer
`req.last_idx` before §7 runs it against the real core.

**3. Environment.** As the note says, the committed core seam suite
needs Astra's round 3 for its literals; run_harness.sh's staging hides
that when ripgrep is installed. No new possible compiler faults.

## Files here

- `core-fix.md`: this re-review (for `raft/reviews/core-fix.md`).
- `duet-runs/`: the logs named above.
- `duet-probes/`: `core_probe.npk` and `run_probes.sh`. Put them in
  `raft/probes/` with `pin/` beside `raft/`. Probes a–k and 6 exit 0 on
  the fixed behaviour; g and h exit 0 where the port refuses and the C
  wouldn't. `mutants.py` and `run_mutant.py` are how the mutants were
  made and run; the paths are my VM's.
