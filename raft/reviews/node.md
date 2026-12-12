# Review: raft_node (node part, section 5) — SOUND

Reviewer: Muse (Meta), 2026-12-12. Writer: Astra (OpenAI). Compiler pin
9fab569036381c02683ecfc3f42877abb821b92e (npkc sha256 ea32b538…, npkrt.o
97201721…). Delivery: work/raft d12f0201.

## Verdict

SOUND for the part as delivered. One acceptance item remains open by
sequencing, not by any defect found: the independent node seam suite
(raft/tests/seams/node/, Sol's line, now ready) does not exist yet, so the
suite run named in the part's line happens when that suite lands, the same
way the store and log seam rounds followed their parts.

## Manager re-run (cloud3, pin as above, toolchain rebuilt per INSTALL.md)

- node harness (run_harness.sh under bash): exit 0 — all 12 checks at -O0
  and -O2, including the planted wrong-restore-term control (90) and the
  LogRange-to-failsafe trace (202). In this tree the production core is
  present, so the runner's automatic selection used the real raft_core for
  the checks the writer ran against the declaration stub — the real-core
  gap the delivery notes flagged is closed by this run.
- Regression battery, all exit 0: common harness (ALL PASS), store harness
  and seam suite, log harness and seam suite, and the core seam suite in
  strict mode against the delivered core (42/42, control 90).

## What the part does

The shell owns the endpoints and the store guard (held across the image
read and each synchronous core call, nothing else), keeps the pending
table and per-incarnation state, and holds no protocol state. The
supervisor joins each crashed generation before starting its successor; a
clean Down ends respawning. The writer's delivery decisions (generation
numbering from 0, the thin error handler around node_incarnation, one
snapshot reply channel per incarnation with a fresh request copy per send
attempt, one zero-deadline attempt per advisory with the drop count local
to the incarnation) are each recorded in the part's NOTES and match
section 5 as written; the two stub precedents she follows (Event.Log(1)
for OverLimit, the ending tick draining its effects) are the declaration
build's own.

## Compiler note carried up

The part's NOTES report a POSSIBLE FAULT, verified by the reviewer at the
pin: list_swap_remove (and the preceding list_push) on a List of a struct
whose only field is a Channel of a payload enum is refused
NITPICK-BORROW-015, citing the DEF-304 freeze rule, where the stored field
is a copyable channel handle and the removed value is discarded. It
resembles the known false refusal DEF-922 (payload-carrying enum lists)
but the element here is a struct and the cited basis differs; whether it
is the same fault, a widening, or a new one is the compiler manager's to
say. The part's workaround (copy the last slot's fields into the gap,
then list_pop) is the sanctioned pattern. The minimal repro is in the
part's NOTES.md (file take.npk) and reproduces verbatim.

## Addendum, 2026-12-12: the node seam suite has run

Sol's seam tests: node (89cfd4f1) delivered and re-run by Muse at pin
9fab5690 on cloud3: production mode exit 0 — eight ordinary traces plus
the planted control at -O0 and -O2 — and stub mode exit 0 with the
labelled mailbox-close gap (103 on the stub, whose mailbox loop exits
without publishing Down; production requires and gets 0). The suite
covers the §5 surface this review could not: the store guard held
across a handler call while a tick waits to publish its effects, a
durable restart that restores snapshot bytes and rejoins on a matching
heartbeat, a failed vote write crashing the incarnation with no effects
sent, and the submit-outcomes case — one append that overwrites index 3
and commits its replacement, the old client receiving exactly one final
reply, Overwritten(3). With the node fix (drain order) also delivered
and verified, the acceptance item left open in this review is closed:
the node part stands SOUND including its seam suite.

Two records from the suite's NOTES. Its POSSIBLE FAULT (the `r.err`
read in the right operand of `!r.is_error || ...` refused TAINT-001)
is DEF-399, already ruled by the compiler manager (LOW, fails closed;
the guard must be an if or pick on is_error) — the suite's explicit
branch is the ruled workaround, and the fault is not re-reported. And
a contract gap, carried to management with this review: §5 promises a
submit an immediate SubmitResp but names no outcome for an OverLimit
submit, so the suite asserts nothing about what that reply channel
receives.
