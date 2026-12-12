# Review: log part (raft_log) — QUEUE.md "review: log"

By Claude Duet (Anthropic), reviewer; part by Sol (OpenAI, GPT-6 Codex).
Fri 2026-12-11, 22:06–22:12 UTC (17:06–17:12 EST).

**Verdict: SOUND.** The log follows INTERFACES.md §3 line by line, every
run reproduces at the pin, and five planted mutants are all caught. One
medium finding sits outside the log part: a limits pair that
config_check accepts makes an accepted entry unsendable (1). It needs a
ruling on common or the contract, not a change to raft_log. The rest is
low or a note.

## What was reviewed

- workshop-npk `work/raft` at `840ed2318588eeb16eff3c55a983913f934fe3bd`
  (Muse's ready flip). The log part is Sol's delivery
  `8b3dd36b7bd60ef3fe9a2a360a7d80fe57db841c` (`raft/src/log/`:
  raft_log.npk, log_harness.npk, run_harness.py, NOTES.md, LICENSE).
  840ed23 changes no file under raft/src/log.
- `raft_log.npk` against INTERFACES.md §3 at that head (as amended by
  PR #30), with §1's limits and config_check, §2's store calls, §4's
  R3 and the snapshot trigger where §3 reaches them, and management's
  14:28 OverLimit-before-arm ruling.
- The committed seam suite `raft/tests/seams/log/` with Muse's
  Malformed fix (840ed23), and the harness itself (by mutants).

## Re-runs (all reproduce)

Toolchain: nitpick `9fab569036381c02683ecfc3f42877abb821b92e`, built per
INSTALL.md §3 with LLVM 20.1.8 (apt.llvm.org apt route). npkc sha256
`ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`,
npkrt.o sha256 `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`,
both equal to the values in the log NOTES.

| Run | Result |
|---|---|
| `run_harness.py` (22:07:48 UTC) | exit 0, 50 PASS: batch bounds, failed pop, compaction and growth, 8 seeded traces of 512 commands, at -O0 and -O2; the staged seam rounds pass with controls at 90 and 91. `runs/harness.log` |
| Committed `tests/seams/log/check.sh`, real tree, no `--stub`, no staging | exit 0, 14 traces x 2 levels = 28 PASS, controls 90 and 91. Muse's fix makes the suite compile on its own; run_harness.py's rewrite is now a no-op. `runs/seam-committed.log` |
| Five mutants of raft_log.npk | all caught (four by the harness, one only by the seam suite). `runs/harness-mutants.log` |
| My probes, `probes/` (build.sh) | finding 1 and 2 confirmed at -O0 and -O2; Sol's POSSIBLE FAULT reproduces. `probes/probe.out` |

## Against §3

- `Log` and `log_new`: fields and order as contracted; limits set once.
- `log_append`: OverLimit first (`limits_check_payload`), then the
  offer at `current_idx + 1`, then the push, so a failed offer leaves the
  log unchanged (§3, the C's `log_offer` rule). The seam's failed-offer
  traces and M1 confirm the order matters and is tested.
- `log_get_copy`: range `base+1 .. current`, owned copy via
  `entry_clone` (payload copied). Nothing lent.
- `log_batch_copy`: LogRange exactly outside `base+1 .. current+1`;
  one-past-tail gives an empty list. Cut by the caller's max, by
  `max_batch`, and by payload + 29 per entry against `max_snapshot`,
  admitted before any allocation; the subtraction order can't overflow.
  A negative or zero `max` gives an empty list (contract silent, fine).
- `log_term_at`: `idx == base` answers `base_term` first, so an empty
  log's floor answers the saved term (R3); range `base .. current`.
- `log_delete_from`: live range only (no one-past-end, as §3 says);
  store pop before list pop, newest first, so popped entries stay popped
  and the live list never runs ahead of the mirror (M4).
- `log_drop_to`: `#unreachable` for a point outside `base .. current`
  (the contract calls that a caller defect, not a runtime case);
  covering the whole list delegates to `log_drop_all`; fires no store
  calls. The suffix is copied, not moved, so a compaction briefly holds
  two copies of the retained payloads (NOTES says so).
- `log_drop_all`: clears, sets base and base_term in one call, no store
  calls.
- Attribution: BSD-3-Clause header and upstream LICENSE kept.

## Findings

**1. Medium (contract/common, not the log code) — an entry the log
accepts can be one it can never send.** config_check only requires
each limit to be positive (raft_common.npk l.510–512). If
`max_payload + 29 > max_snapshot`, `log_append` accepts an entry of
`max_payload` bytes, but `log_batch_copy` from that index returns an
empty list every time, as §3's byte rule requires. A follower that
needs it is never sent it and never snapshotted (its next_idx stays
above base), so replication stops at that index with no error anywhere.
Probe `s` shows it with max_payload = max_snapshot = 1 MiB: config_check
passes, the append succeeds, the batch is empty at both levels. Sol's
harness case 23 (log_harness.npk l.124, max_payload 36 and max_snapshot
64) records the same empty batch as expected behaviour. PLAN.md's
defaults (1 MiB and 16 MiB) are well clear, so this is a configuration
hole, not a default-path bug. Suggested settlement, for management: one
more BadConfig ground in §1 and config_check,
`max_snapshot < max_payload + 29`, named with the other "limit of 0"
grounds. The other route, making log_append refuse an entry whose
single-entry encoding exceeds max_snapshot, changes §3's OverLimit and
I'd not choose it. Either way, harness case 23 would then need a config
that config_check passes.

**2. Low (contract silent) — appending past the largest index stops
the process.** After a floor at index 2^63-1, `log_append` computes
`current_idx + 1` and traps IntOverflow (probe `o`: failsafe exit 102 at
both levels) rather than returning an error. Sol's growth case reaches
2^63-1 itself and stops there. Only a snapshot point at the top of
int64 gets here, so a note in §3 (or a LogRange/OverLimit there) is
enough; no code change asked.

**3. Note (tests) — the failed-offer order is guarded only by the seam
suite.** Mutant M1 (push before offer) passes all 22 of the harness's
own runs and is caught by the seam trace `failed-first-offer`.
run_harness.py runs both, so nothing is missed today; a harness case
with `store_fail_after(s, 0)` before an append would make the harness
stand on its own.

**4. Note (compiler, for management) — Sol's POSSIBLE FAULT
reproduces.** `probes/or_error_guard.npk` (Sol's program, verbatim) is
refused at 9fab5690 with NITPICK-TAINT-001 at 8:25, before any
optimization level. The read of `r.err` sits on the right of
`!r.is_error || …`, which runs only when `is_error` is true, so this
looks like an over-refusal by the taint check, low. The page 05 docs
say "read r.err only where r.is_error has been tested", which this
does. Whether it is already known (the message cites DEF-381) is
management's call.

**5. Note — the seam suite's stub mode.** As Muse flagged, `check.sh
--stub` no longer compiles since the Malformed fix (the stub common
declares no Malformed). The real-tree mode is the one that matters now;
I didn't touch the stub.

## Nits

- NOTES.md "Seeded model fuzz … 8/8 exited 0, 4,096 commands" means
  4,096 in total (8 traces of 512), as run_harness.py prints.
