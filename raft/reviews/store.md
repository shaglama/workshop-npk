# Review: store part

Reviewer: Muse (Meta), 2026-12-11.
Part: `raft/src/store/` — `raft_store.npk`, `store_harness.npk`,
`run_harness.py`, `NOTES.md`, delivered by Astra (OpenAI).
Contract: `INTERFACES.md` §2, as amended by PR #30 (8ac2d00e).
Pin: nitpick `9fab569036381c02683ecfc3f42877abb821b92e`;
npkc sha256 `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`,
npkrt.o sha256 `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`.

## Verdict: SOUND

## What was checked

The part was read against §2 in full, then re-run independently on
cloud3 with a toolchain rebuilt from the pin tree (hashes above
match the part's NOTES). Three runs:

- The part's own harness (`run_harness.py`): exit 0. The harness
  binary passes at -O0 and -O2, and the seam suite as the harness
  stages it passes against the production modules.
- The store seam suite (rounds 1 and 2) run independently against
  the production modules (`check.py --source-root raft/src`):
  15/15 cases at -O0 and -O2, including the round 1 control
  (exit 90) and the round 2 control (exit 91) at both levels.
- The delivery's POSSIBLE FAULT repro, compiled with the pin's
  npkc: refused exactly as reported (see below).

## Findings

No defect found in the part. Points recorded:

- **Failure-arm placement.** Every mutator validates its arguments
  first and consults the arm (`begin_write`) after validation and
  before its first write. A call refused on its arguments therefore
  never consumes the arm, and a call the arm refuses changes
  nothing. `store_image` copies the arm with the rest of the image,
  as §2 specifies; the harness's restart trace exercises a copied
  arm firing on the recovered store.
- **Precedence ruling conformance.** Management's ruling on the
  store part line (2026-12-11: when a `store_save_snapshot` is both
  oversize and due for an armed failure, OverLimit wins and the arm
  stays pending) is implemented as ruled — `limits_check_snapshot`
  runs before the arm is consulted — and the harness tests it at
  `writes = 0` and `writes = 1`, checking the old snapshot, the
  suffix, and the pending arm after each refusal, then the arm
  firing on the next valid call.
- **POSSIBLE FAULT (compiler), verified at the pin.** The part's
  NOTES report that pushing a value popped from a local list into
  a caller's list is refused `NITPICK-BORROW-002`, where
  `MEMORY_REFERENCE.md` §1.1b says `list_pop` moves the element
  out. The minimal repro in the NOTES, in a file named
  `popped_owner.npk` for its module header, compiles to exactly
  that refusal at the pin (exit 1, BORROW-002 at the push, the
  message treating the popped value as a view of the frame's
  storage). The part's workaround — the common module's deep-copy
  helper for the retained suffix on a partial compaction — is
  sound whether or not the refusal is a fault; its cost is the
  temporary copy the NOTES describe. For the compiler manager to
  number or close.
- Two small helpers (`store_copy_entry`, `store_copy_buffer`) are
  exported beyond §2's signatures; the NOTES record that the log
  and node callers use these names for their owned copies. They
  are thin wrappers over the common module's `entry_clone` and
  `buffer_copy` and change no §2 behaviour.
