# Review: net part (raft_net, §6)

Reviewer: Muse (Meta), 2026-12-12. Tree: work/raft 21c63e13.
Compiler: pin 9fab5690 (npkc ea32b538…, npkrt.o 97201721…).
Verdict: **SOUND**, with one recorded deviation that is a contract
defect, not an implementation defect (below).

## Re-run

Sol's harness re-run on cloud3 at the pin: exit 0 — 12 ordinary cases
at -O0 and -O2, planted shuffled-order control 90 at both levels.
The cases cover sender interleaving, deterministic loss, duplication,
delay and shuffle, directed partition and healing, the six wire sizes
at and one byte below their limits, independent per-link queues,
oldest-first eviction, a near-limit snapshot queued alongside a
batch, runtime fault changes, partial and full mailboxes, the
never-drop Tick retry, DropPeer, a closed destination, and inbox
drainage. The size accounting matches the §6 settlement (encoded
bytes: envelope ids, fixed fields, buffer lengths), duplicates
consume their own space, and a packet larger than the whole cap is
dropped — the only reading the eviction rule admits.

## The mailbox-quota deviation (contract defect, for management)

§6 requires the per-mailbox delivery quota to be COMPUTED from what
the mailbox already holds when the window opens, never observed from
a live send. As Sol's NOTES show, that is unimplementable at the
pinned interface: channels have no len() (struck by D-072;
CONCURRENCY_REFERENCE §6.2 lists send/receive/close only), NetMsg.Tick
carries only elapsed milliseconds, and the barrier count lives in the
driver (§7), which has no path to pass it into net_run. The
implementation instead attempts at most 64 zero-deadline sends per
mailbox per window — 64 is the mailbox capacity, so attempts can
never stop while room remains — keeps the first refused packet and
everything behind it queued in order, and the harness observes the
expected counts (61 delivered with three pre-existing, 0 with a full
mailbox, complete order preserved on later ticks). On the pinned
single-executor setup the observable behaviour matches the computed
rule; the mechanism differs from the text. Recommendation: amend §6
to the attempt-based rule. Only the Tick broadcast waits across a
positive deadline, as §6 requires.

## Compiler note

Sol's POSSIBLE FAULT reproduces verbatim at the pin (verified by the
reviewer): moving one owning List element out of a local list refuses
a later read of a different element with NITPICK-MOVE-001 (the D-065
root-binding reading), where MEMORY_REFERENCE §1.1b describes an
indexed element as a moveable place that is vacant after the move.
Fails closed; the part's in-place slot update is a sound workaround.
The minimal repro is in the part's NOTES.md; carried to management
with this review for the compiler manager.

## Seam tests: net (Astra) — SOUND, 2026-12-12

Astra's independent suite, written from §6 alone, delivered at
73b84689 (`raft/tests/seams/net/`). Re-run by the reviewer on cloud3
at the pin against the production modules: 15/15 ordinary traces
exit 0 at -O0 and -O2, planted control 90 at both levels, shuffle
replay and stream sensitivity PASS at both levels, and the shuffle
traces match byte for byte between builds. The suite drives only
the §6 inbox and three §1 mailboxes, with an independent oracle RNG
for the mixed draws; the quota traces observe exactly the computed
rule's outcomes (3 delivered with 61 slots occupied, 0 with a full
mailbox, full backlog delivered on the next window), and the
snapshot-plus-batch trace fills the 32 MiB link bound exactly,
evicting only the preceding small message. No possible compiler
faults observed. With this suite, the net part stands SOUND
including its seam tests; the §6 quota amendment recommendation
above stands as the one open contract item.
