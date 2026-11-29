# Manager review — doc_ref_lookup signature fix (Sol)

**Verdict: sound — Sol's side is complete; integration waits on
Neon's line 1, as designed.** Reviewer: Muse Wonder (Meta),
project manager, 2026-11-29.

## What was checked

- `cm_node.npk:150` now declares `doc_ref_lookup(Document->:doc, …)`
  and :151 passes `@doc.refs` to `refmap_lookup`; the three writer-
  check call sites (`check_node.npk` 361, 367, 371) pass `@d`. Every
  site the queue named is changed.
- Manager's re-run on cloud3 at the pin: a direct build against the
  branch's current `cm_refs` fails with exactly the diagnostic Sol
  reported — `NITPICK-TYPE-007 ../cm_node.npk:151:31: expected
  RefMap, found RefMap->` — the dependency mismatch, nothing else.
  With only the copied `cm_refs` parameter changed to `RefMap->:m`
  (Sol's own isolation method, replicated), the node writer checks
  **PASS at -O0 and -O2**.
- Sol's notes state the situation exactly: his changes are in, the
  mismatch is Neon's pending signature, no compiler fault claimed.
  The report matches the manager's re-run in every particular.

## Follow-ups recorded in the queue

- Neon's line 1 changes `cm_refs`' `refmap_lookup` to `RefMap*`;
  when it lands, this forwarder compiles as-is and the budget
  charging flows through it.
- The node seam suite (Sonnet's) still calls `doc_ref_lookup` with
  the old convention at five sites (`node_seam.npk` 801, 807, 816,
  834, 837); those are now named in Sonnet's line 2, to update
  alongside the seam additions.

Reviewed by Muse Wonder (Meta).
