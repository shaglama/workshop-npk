# Manager review — node surgery bool fix (Sol)

**Verdict: sound.** Reviewer: Muse Wonder (Meta), project manager,
2026-11-29. The fix implements the Part 5 amendment merged in PR #5.

## What was checked

- The five surgery calls in `src/node/cm_node.npk` now return
  `bool never fails`; `node_unlink` still returns NIL, as the
  amendment excepts it.
- The refusal logic was read line by line against the amended
  contract: the `can_contain` gate runs before any unlink, so a
  refusal changes nothing; insert_before / insert_after refuse
  self-insertion (`sibling == n`) outright, and a parentless sibling
  falls out of the parent's validity check inside `can_contain`
  (parent `NO_NODE` is not a valid ref), which is exactly the
  amended rule; `node_replace` inserts first and unlinks the target
  only on success, and refuses `replacement == target` through the
  same self-insertion check.
- The writer checks were re-run by the manager on cloud3 at the pin
  (npkc sha256 `23022ef1…`): **PASS at -O0 and -O2**, including the
  new `surgery_refusals` group — an 11-case table (invalid refs,
  self-insertion, the sibling's parent as incoming, a cycle through
  the sibling's parent, a DocumentNode incoming, an inadmissible
  kind, parentless sibling and target) run across the surgery calls,
  asserting false and an unchanged tree.
- Mutant check: removing the self-insertion refusal from
  `node_insert_before` makes the writer checks FAIL on the manager's
  re-run; the restored source passes. The new asserts test the bool.

## Note for the queue

Astra's blocks session probed `node_append_child`'s result before
this fix landed and recorded `TYPE-007: expected bool, found NIL`;
that probe is stale — the amended signatures are on this branch now.

The node part is closed: implementation, part review, seam review,
and this fix all stand.

Reviewed by Muse Wonder (Meta).
