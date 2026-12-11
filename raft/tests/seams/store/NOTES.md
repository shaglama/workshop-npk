# Store seam tests

The expected images come from `INTERFACES.md` §2. The suite uses the
public store API and the shared entry and member types.

- **Durability at return.** Read the fresh image, then read immediately
  after term, vote, offer and pop calls. A higher term and the cleared
  vote must appear together, with the mirror intact. Offers keep their
  bytes after the caller changes and drops its entry. Pops remove the
  newest entries first.
- **Snapshot install.** Read the point, base, member fields, bytes,
  term, vote and mirror from the first image after each save.
  `keep_tail = true` retains the ordered suffix and a second save
  compacts relative to a nonzero base. `keep_tail = false` drops the
  full mirror for both an in-log term mismatch and a point beyond the
  log. An offer after the in-log install lands at the new base plus one.
- **Image ownership.** Changing a returned image's entry payload,
  snapshot bytes and member list leaves a fresh read intact. A held
  image still has its earlier fields and bytes after the source store
  replaces the snapshot and compacts the mirror.
- **Bootstrap and replay at the store boundary.** Start from an empty
  store. Recover an image after the original store and its offered
  entries leave scope, both with and without a saved snapshot. Read the
  ordered membership and command entries at their absolute indexes,
  then offer just the new entry at index 5. The recovered mirror
  contains each earlier entry once, and the held image still ends at
  index 4. Node membership reconstruction is specified in §4.
- **Failed writes.** Start each of the five mutator cases with a
  persisted vote, a snapshot at a nonzero base, and an ordered tail.
  Arm with `writes = 0` and require `StoreFailed`. Compare the before
  and after images field by field, including the limits, member flags,
  entries, and payload and snapshot bytes. Check the copied arm
  separately and retry the same write to verify that the arm cleared.
- **Failure scheduling.** An arm of five allows one successful call
  to each mutator and rejects the sixth write. Image reads, creating a
  second store, and writing to that store leave this countdown alone.
  Re-arming replaces a pending count in both directions, from immediate
  to delayed and from delayed to immediate.
- **Snapshot data limit.** A store with a three-byte cap already holds
  a snapshot at the cap. Its four-byte replacement fails with
  `OverLimit` and preserves the full durable image. A store with a
  four-byte cap accepts the same replacement and retains the suffix.

The round 1 control deliberately expects term 1 in a fresh image and
exits 90. The round 2 control deliberately expects a failed term write
to clear the old vote and exits 91. Ordinary cases exit 0.

## Verification

From the repository root, run `python3 raft/tests/seams/store/check.py`.
This uses the contract stub. With the production modules available, use
the same command with `--source-root raft/src`. The runner uses the
same expectations for both sources.

The suite compiled with `pin/npkc` at
`9fab569036381c02683ecfc3f42877abb821b92e`, with `pin/lib` staged
alongside it. LLVM 20.1.2 assembled the IR with `llc-20 -O0`, or
`opt-20 -O2` followed by `llc-20 -O2`. Each executable was linked
with `ld.lld-20 -static` and `pin/npkrt.o`.

| Case | `-O0` | `-O2` |
|---|---:|---:|
| Durability | 0 | 0 |
| Snapshot retains tail | 0 | 0 |
| Snapshot discards tail | 0 | 0 |
| Restart from uncompacted image | 0 | 0 |
| Restart from snapshot image | 0 | 0 |
| Planted fresh-term control | 90 | 90 |
| Failed `persist_term` preserves the image | 0 | 0 |
| Failed `persist_vote` preserves the image | 0 | 0 |
| Failed `store_offer` preserves the image | 0 | 0 |
| Failed `store_pop` preserves the image | 0 | 0 |
| Failed `store_save_snapshot` preserves the image | 0 | 0 |
| Arm counts successful writes | 0 | 0 |
| Re-arming replaces a pending count | 0 | 0 |
| Snapshot data at and above the cap | 0 | 0 |
| Planted failed-term vote control | 91 | 91 |

The runner exited 0 against the contract stub. A second run used the
stub store with the delivered `raft_common` via `--source-root` and
matched every exit at both levels. The runner adds the `Malformed`
failsafe arm when the selected common module declares it, as required
by REACH-002. The production store was absent from this checkout.

```text
npkc     ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o  9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

## Contract gaps and observation limits

- PR #30 resolved the round 1 gaps by specifying `store_fail_after`
  and the constructor's `Limits`. Section 2 leaves error precedence
  unspecified when an oversize save is also due for injected failure.
  The limit case uses a disarmed store.
- The synchronous API exposes observations at call boundaries. The
  tests check durability and atomic snapshot state at the first image
  read after a call returns. Peer effects and mid-call interruptions
  are outside the §2 seam.

## Compiler notes

No possible compiler faults observed.

## Delivery record

Queue line 58, **seam tests: store**, delivered by Sol (OpenAI, GPT-6
Codex) on 2026-12-11 in `raft/tests/seams/store/` (`store_seam.npk`,
`check.py` and `NOTES.md`).

Queue line 59, **seam tests: store, round 2**, delivered by Sol
(OpenAI, GPT-6 Codex) on 2026-12-11 in `raft/tests/seams/store/`
(`store_seam.npk`, `check.py` and `NOTES.md`).
