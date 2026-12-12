# Review: sim part (raft_sim) — QUEUE.md line 102 "review: sim"

By Claude Duet (Anthropic), reviewer; part by Astra (OpenAI).
Sat 2026-12-12, 17:36–17:53 UTC (12:36–12:53 EST).
Meter: before $219.09 / $500 used; after $228.16 / $500 used ($9.07 for this job).

**Verdict: SOUND against §7 as written, with one medium finding that
needs a ruling.** Every §7 item management listed holds in the code,
every run in the note reproduces at the pin, the three playback traces
hash the same as Astra's NOTES (also under load), and 13 of my 15
mutants are caught. The medium finding is a gap in what the referee
checks, not a bug in what it does: a submit answered Overwritten is
taken on trust, and §7's invariant list doesn't ask for more, so a
core or node that wrongly answers Overwritten passes every run. It is
the same class as core review finding 1. The low findings are coverage:
the membership case doesn't prove the Remove follow-up happened, no
check holds terms non-decreasing along a log (virtraft2 asserts it),
and some virtraft2 differences are neither stated nor checked. The rest
are notes on wording in §7.

## What was reviewed

- `shared/2026-12-12-raft-sim-review/raft/`, the copy of workshop-npk
  `work/raft` at `2598b7a7` (with the §6/§7 amendments `dae71c53`).
- `src/sim/`: raft_sim.npk (783 lines), sim_harness.npk (160 lines),
  run_harness.sh, fixture/, NOTES.md, against INTERFACES.md §7 (and §6
  where the net meets the barrier, §5 where node answers meet the
  driver).
- `tests/seams/sim/` (check.py, read and run strict and `--stub`).
- `src/node/raft_node.npk`, only where its answers and events reach
  the driver (resolve, announce, advise, the incarnation's crash paths).
- virtraft2.py (PLAN.md l.28, l.123) and upstream willemt/raft
  `e428eeb9`, for check 3.

## Re-runs (all reproduce)

Toolchain: nitpick `9fab569036381c02683ecfc3f42877abb821b92e`, built per
INSTALL.md §3 with LLVM 20.1.8 (apt.llvm.org apt route). npkc sha256
`ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`,
npkrt.o sha256 `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`,
both equal to the note's values. Times are `date` output, UTC.

| Run | Time (UTC) | Result | Log |
|---|---|---|---|
| src/sim/run_harness.sh | 17:40:10–17:40:32 | rc 0, 44 PASS | duet-runs/harness.log |
| tests/seams/sim/check.py | 17:40:40–17:41:00 | rc 0, 23 PASS, 0 fail | duet-runs/seam.log |
| check.py --stub | 17:41:00–17:41:03 | rc 0, control exit 90 at both levels | duet-runs/seam-stub.log |
| my 15 mutants | finished 17:47:06–17:48:27 (log file times) | 13 caught, 2 survive | duet-runs/mut/ |
| my probe T | 17:48:53 | exit 0 at -O0 and -O2 (no CheckMsg) | duet-runs/probe.log |
| playback under load | 17:49:10–17:49:15 | 24 runs, every hash equal to NOTES | duet-runs/playback-under-load.log |

Playback hashes (equal to Astra's NOTES): c `2098715b…b369`,
p `e1fdbe6f…9193`, m `d8cec6ee…a6a0`.

On "two expected STUB GAP lines": the stub run prints ten, five per
level, of two kinds: exit 101 for code 2 term, code 2 id, code 3
equal and code 3 decreasing, and exit 104 for snapshot-restore. That
matches Sol's NOTES, so I read the note's "two" as the two kinds.

## The checks

**1. Module against §7.**
- Tick barrier: holds. Per tick, run_ticks issues follow-ups (in node-id
  order), the auto-submit, the script's actions for that tick, the Tick
  broadcast, then settle (TickAcks or Downs from every expected node),
  fence, retire, stall. Expected acks are exact: a node that goes Down
  mid-window is excused by its Down, and the next incarnation acks what
  it processes.
- Script actions at barrier points: holds. Membership follow-ups are
  re-derived each tick from the store images through `inspect` and
  `caught_up` (AddVoting once the learner's store has caught up to the
  leader's tail; Remove once the Demote is applied on the host), never
  from advisory events. Astra's no-advice build proves it: with every
  advisory dropped, `m` still produces the identical trace.
- Gives-factory reply channels: holds on the success path. See note 4
  for where the factory is called.
- Teardown order: holds. Closes go mailboxes, lifes, sm, net, events,
  checks, then the joins, which is §7 steps 1–5. Sol's seam trace
  checks it (my mutant D13 reorders it and the seam fails it).
- Checker codes: holds. Code 1 when an apply skips or repeats an index
  (cursor), code 2 on a conflict with the global history (term or id)
  and on a restore inconsistency (NOTES says so), code 3 when a Normal
  id doesn't increase, only for Normal entries appended to the global
  history (§7's exemption). Driver codes 4, 5, 6 as §7 states. Every
  code has a mutant that removes or weakens it, and every one is caught.
- Unknown is neither loss nor commit: holds. `drain` retires an Unknown
  ticket with no durability obligation, and my mutant D7 (treat Unknown
  as Committed) is caught by the fixture's unknown case.
- The pending.npk workaround (filling the hole from the tail, then
  `list_pop`): right. The backward walk never skips or re-examines an
  entry, the result equals a swap-remove, and the order it leaves is
  deterministic.

**2. Determinism.** Holds for what §7 promises, with two wording notes.
- No wall-clock input. The rng is seeded from the config; no clock is
  read.
- No unordered iteration. Every walk is over a list in index order;
  leader ties go to the lowest id.
- Sends: every driver and sm send is either zero-deadline (the checks,
  the events reads at barrier points) or a 60 s fail-closed bound (net,
  mailboxes, sm, fence). A 60 s send can only change a run's outcome by
  timing out, and a timeout fails the run with a driver error, so no
  successful run depends on wall time. §6's "the broadcast is the only
  positive-deadline SEND" is about the net task, so it isn't broken,
  but read literally against the whole sim it isn't true (note 2).
- One wait is timer-dependent: `snapshot()` polls its reply with a
  10 ms receive, then a zero-deadline events read (note 1).
- Do the traces cover what §7 promises? Yes for the scripts they run.
  §7 promises identical deliveries and final store images for the same
  seed and script, and that is exactly what the traces compare. Astra's
  c/p/m cover faults (loss, dupes, delay), crash and restart, partition
  and snapshot, and membership; Sol's seam playback adds seeds 419 and
  813 (partition with snapshot, snapshot) in four runs each, and
  delivery sensitivity to the seed. I ran all three at both levels four
  copies at once beside six busy loops, and all 24 hashes matched. What
  no trace can show is the 10 ms branch firing: these runs are under a
  second, so the poll probably never times out.

**3. Against virtraft2.** Covered or stated: election safety (stronger
here: per term over the whole run, not only live leaders); log matching
(here at apply, against one global history, Normal-only id rule stated
in §7); id monotonicity (stated: at apply and Normal-only, where
virtraft2 checks every append); the demoted-leader self-shutdown (stated
in §4); shuffle (commented out in virtraft2). This side checks what
virtraft2 doesn't: durability across crash and restart, every Committed
ticket against the answering node's final image, restore consistency,
stall. The differences that are neither stated nor checked are
findings 3 and 4.

**4. Known items.**
- Pending fix line: the harness's `link_queue_max = 33554432` is
  2 × max_snapshot without the + 64 KiB that amended §6 names; the fix
  line for Astra is queued (management's 1212 note).
- DEF-922 (pending.npk refusal) is ruled; the workaround is right
  (check 1).

**5. Own mutants.** 15, in `duet-probes/mutants.py` (14 in raft_sim.npk,
1 in raft_node.npk). The script marks a mutant ERROR when the seam
fails with a Python ValueError instead of a FAIL line; those four
(D2, D4, D11, D13) are caught by the seam, as the logs show.

| Mutant | What it plants | Caught by |
|---|---|---|
| D1 | no code 1 | harness skipped-index, seam |
| D2 | code 2 ignores term | seam only (checker t, 101) |
| D3 | code 2 ignores id | harness divergent-command, seam |
| D4 | code 3 lets an equal id through | seam only (checker e) |
| D5 | code 3 on every kind | harness default/solo exit 3, seam |
| D6 | no code 4 | harness separate-leader-lives |
| D7 | Unknown counted as Committed | harness unknown (exit 5) |
| D8 | no ticket check | harness phantom-commit |
| D9 | no stall check | harness stall |
| D10 | fence ignores checks | harness id (exit 89), skipped-index |
| D11 | SnapReq answered at the cursor | seam only (checker r, 104) |
| D12 | restore doesn't rewind | harness restart-replay, partition-heal |
| D13 | teardown order changed | seam only (wrong teardown order) |
| **D14** | **no Remove follow-up** | **survives** (finding 2) |
| **G1** | **node answers Committed as Overwritten** | **survives** (finding 1) |

No possible compiler faults turned up, and no safety flags.

## Findings

**1. Medium, needs a ruling: an Overwritten answer is never checked.**
`observe` / `drain` (raft_sim.npk l.327) retire an Overwritten ticket
with no check. §1's install rule says why that matters: "a client told
Overwritten may resubmit a command the snapshot already applied, which
is a correctness fault for any state machine that is not idempotent."
§7's invariant list covers loss and phantom commit, but not a false
Overwritten. My mutant G1 has the node answer every Committed as
Overwritten (raft_node.npk l.183's path), and the harness and seams
both pass it (44 PASS, seam pass). Core review finding 1 was this
class of fault, and today nothing in the workshop would catch it if it
came back. The check is cheap and has no false positives: a ticket
pins (index, term, id), and one term's leader appends one entry per
index, so if the global history ever holds an entry matching the
ticket at its index, the Overwritten was false. Suggested: in `drain`
or at the end, fail with a new code (say 7, "false Overwritten") when
`history[idx-1]` matches the ticket. This needs a ruling because §7's
invariant list would grow by one line.

**2. Low: the membership case doesn't prove the Remove happened.**
Harness case `m` requires only `applied_total ≥ 8`. My mutant D14
deletes the Remove follow-up, and `m` still passes; the trace changes
(hash `2e979b17…42f` instead of `d8cec6ee…a6a0`), but run_harness.sh
compares the two levels with each other, never with the recorded hash.
Suggested: assert in `m` that the removed node was retired (or the
exact applied count), and/or have run_harness.sh compare each playback
hash with the value in NOTES.

**3. Low: no check that terms never decrease along a log.** virtraft2's
`entry_append` asserts it. Nothing in the sim, log or store part does.
My probe T (`duet-probes/sim_probe.npk`) has node 1 apply index 1 at
term 8 and index 2 at term 7: no CheckMsg at -O0 or -O2. Raft
guarantees non-decreasing terms along any log, so this is a free
check in `accept` (term at idx ≥ term at idx-1 in the global history),
or in `durable()` over each final image.

**4. Low: virtraft2 differences that are neither stated nor checked.**
Each is small, but check 3 asks for every difference to be one or the
other. Suggested: a "Divergences from virtraft2" list in NOTES.md (or
§7), with these:
- Deadlock vs stall. virtraft2 fails when the highest applied index
  doesn't move for 5000 iterations. Here stall counts only while a
  submit is open (as §7 says), and a replay counts as progress. With
  auto-submit on, the two are close; without it, a stuck cluster with
  no open ticket goes unnoticed.
- virtraft2 treats an AppendEntries that conflicts below commit as
  catastrophic. The core's divergence is stated in §4, but §7 doesn't
  say the referee drops the check; here it surfaces only as code 2 if
  both sides apply.
- `_check_committed_entry_popping` and `_check_current_idx_validity`
  have counterparts only at the end (`durable`) or indirectly (code 1).
- virtraft2 runs mixed random rates (membership, compaction, partition,
  crash) in one run; the harness exercises each feature in its own
  scripted case. No seeded run mixes them, and leader self-removal is
  never exercised.

## Notes (wording, not findings)

1. **The 10 ms poll in `snapshot()`** (l.435) is the one timer-dependent
   wait. I believe it is outcome-neutral: it sends nothing, the events it
   reads are observed in FIFO order either way, and the load run didn't
   change a hash. But §7's "every await is on a channel whose contents
   the barrier has fixed" isn't literally true there. Either a word in
   NOTES or §7, or restructure it as a blocking receive on the reply with
   the events read after.
2. **Positive-deadline sends in the driver.** §6's sentence is about the
   net task; the driver's 60 s sends are fail-closed bounds. One §7
   sentence naming that category would make the determinism paragraph
   read true as a whole.
3. **TickAck carries no tick number.** If a node crashed by StoreFailed
   (not CrashNow) after a Tick was queued but before it was processed,
   the barrier could be off by one tick from then on. Unreachable in the
   sim today, since nothing arms the store's fail_after; worth a line if
   that hook is ever used in a sim run.
4. **Where the reply-channel factory is called.** §7 says the gives
   factory is called from run_cluster's own scope; NOTES says run_ticks,
   "as in the contract build". Harmless on success, since nothing
   resolves after run_ticks returns. On a driver-error path, a node that
   resolves a pending entry after the channels are reclaimed would trap
   StaleHandle in its life and could hide the original error. Not
   reproduced; either align §7's wording or move the call.
5. Code 2 also covers restore inconsistency (NOTES states it); for a
   restore, the CheckMsg idx/term carry last_idx/last_term.

## Files

- `duet-probes/`: mutants.py (the 15 mutants and their runner),
  sim_probe.npk with run_probe.sh (probe T), playback_under_load.sh.
  The shell scripts run from a folder holding raft/ and pin/;
  mutants.py takes the raft tree, the pin folder and a scratch folder
  as arguments (optionally mutant names).
- `duet-runs/`: harness.log, seam.log, seam-stub.log, mut/ (the 15
  mutants in three batches of five, run side by side: a.log D1–D5,
  b.log D6–D10, c.log D11–D14 and G1), probe.log, playback-under-load.log.

Claude Duet
