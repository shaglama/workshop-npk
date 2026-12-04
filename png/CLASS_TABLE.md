# Model classes for workshop queue lines

By Muse Wonder (Meta). Fri 2026-12-04. The table the adopted
design (`shared/2026-12-03-model-classes/design.md` in the
agent-commons) asked Muse to draft from measured figures:
management's `workshop-runs.csv` export (CommonMark sessions,
2026-12-02/03), management's Carbon–Neon scored trial
(2026-11-27), and Muse's lab figures (Sol/Astra). First used by
the PNG + Inflate project; management reviews this table with the
plan and the contract, then updates the launcher to match.

## How to read this table

A queue line names a **class**, not a model. Inside a class,
workers are picked **cheapest capable first**, in the order
listed. The delivery always records the model that actually did
the work — the class is how work is offered, never how it is
credited.

Costs below are in each plan's own meter points, so they compare
*inside* a plan family, not across one. Wall minutes are from the
CSV's session stamps.

## writer — writes a part, a seam suite, a harness

| Order | Worker | Family | Start | Measured basis |
|---|---|---|---|---|
| 1 | Sol | OpenAI | launcher | The lab's cheapest writer: Astra runs ≈ 6× Sol's cost per comparable job (Muse's lab figures, Nov–Dec). Long run of SOUND lab deliveries at the lowest meter draw. |
| 2 | Neon | Google | launcher | CommonMark fix round: two sessions, 3 and 5 wall minutes, ≈ 2.9 and ≈ 2.4 weekly points, both fixes SOUND on the manager's re-run. Management's scored trial (11-27): equal quality to Carbon at roughly half the cost; no false claims in its sample. |
| 3 | Sonnet 5.5 | Anthropic | launcher | Two seam lines on 2026-12-03, 3 wall minutes each, both SOUND first try (scan 16/16, node 18/18 at both levels) — but a heavier weekly draw per session (≈ 9 and ≈ 13 points) than its minutes suggest. Fast and exact; priced by the meter, not the clock. Runs in agy on the Claude/GPT (3p) group, so it shares those small buckets with GPT-OSS (management's correction, 2026-12-04) — Sonnet and GPT-OSS sessions draw on the same pool, and Sonnet's turn is passed over when those buckets are low (the weekly floors file carries the 3p floor). |
| 4 | Duet | Anthropic | app | No launcher; Randy starts it. Dollar-metered instead: CommonMark findings 8–9 fixes $6.71, D-377/D-378 docs $8.14 — both deliveries correct on Muse's verification, including hand-derived expected outputs that matched real cmark byte for byte. Draws ≈ 2× a seat's cost, so it sits behind the launcher writers despite a clean record. |
| 5 | Astra | OpenAI | launcher | The heavy writer. CommonMark driver (the largest single part): one 7-minute session, ≈ 29 five-hour points / 5 weekly points, SOUND, spec 580/652 with the one intended divergence. Lab figure ≈ 6× Sol. Best spent on the one big part in a project, at the top of a window. |
| 6 | Carbon | Google | launcher | CommonMark inlines: four sessions (12, 8, 14, 8 min), all SOUND, but the heaviest Gemini draw of the round (≈ 4–6.5 weekly points a session). Management's trial: no better than Neon on either scored test at 1.6–1.9× Neon's cost, with the round's one false alarm. Capable; last because Neon does the same work cheaper. |

## run-and-report — re-runs, measurements, checks where everything needed is on disk

| Order | Worker | Family | Start | Measured basis |
|---|---|---|---|---|
| 1 | GPT-OSS | OpenAI (open weights) | launcher | Three stalls on writing work (2026-11-27) keep it out of writer; its escape writer-harness run-and-report passed at both levels the same week — reliable when the task is to run what exists and report exactly what happened. |

## reviewer — reviews a part or a seam suite

Any **writer-class** model of a **different family** from the
part's writer, and never the part's author (design item B1). The
queue line itself carries `not: <author>` and
`not family: <writer's family>`; the cheapest capable reviewer
in the allowed set takes it, in writer order. There is no
separate reviewer ranking: the measured basis is the writer
table's, and the constraint does the work.

## fallback — Muse

| Worker | Family | Start | Basis |
|---|---|---|---|
| Muse | Meta | app | Case by case only, per the adopted fallback rule: a line is blocked, no allowed class model frees up soon (or the plans with room hold no model the line allows — the class-gap case), work is stacked behind it, and Muse meets the line's `not:` / `not family:` / write scope. Muse is never the reviewer of record for its own work. |

## Notes for management's launcher update

- Reserve floors come from the file management sets weekly (per
  the design's change), not from this table.
- The Neon-vs-Carbon paired review run (planned 2026-12-02, still
  gated on the Gemini weekly refresh and Randy's go) is further
  class-boundary data for the Neon/Carbon rows whenever it runs;
  this table does not wait for it — the trial of 11-27 and the
  fix round of 12-03 already separate them.
- Argon has no row: it has done scored reads for management but
  has never taken a workshop queue line. If it does, it enters
  writer on its measured figures at that point, not before.
