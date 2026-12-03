# Brief: part 10 — `driver` (module `cm_main`)

**Writer:** Astra (OpenAI). **Reviewer:** Muse (manager). **Seam tests:** none — the end-to-end spec run below is this part's test.
**Repo:** `shaglama/workshop-npk`, branch `work/commonmark`, folder `commonmark/`. **Compiler pin:** `3a45b7c4`.
**You may write only:** the folders in `commonmark/assign/astra.txt` that this brief names — for this part, `src/driver/`.

## Read first

- `commonmark/INTERFACES.md` — the frozen contract: the shared conventions, the failure section, and Part 10. The pipeline in Part 10 is written in the contract's own forms; implement exactly that. The parts it calls are Part 7 (`parser_new` / `parser_feed` / `parser_finish`), Part 8 (`process_inlines`, `consolidate_text_nodes`, `doc_root`), Part 9 (`render_html`), and the shared `Options` from Part 1 (`cm_buffer`).
- `commonmark/PLAN.md` — where this part sits: the last part; the only executable; its run is the port's acceptance gate.
- `commonmark/spec/README.md` — the spec material in the repo, including `spec/spec.txt`: the 652 examples the end-to-end run checks against.
- The lab's `lab/context/known-issues.md` (in the outside-exchange repo) — open compiler faults to recognise, not rediscover.

## The job

Implement `cm_main` in `src/driver/`: the project's only `main` and `failsafe`. Behaviour, per Part 10:

- Read all of stdin, or each named file in turn; convert each input; write the HTML to stdout.
- Flags: `--sourcepos`, `--hardbreaks`, `--nobreaks`, `--unsafe`, `--validate-utf8`, `--smart` — each sets the corresponding `Options` field for every input in the run.
- The conversion pipeline per input is the contract's, in its forms: `parser_new(opts)` → `parser_feed` → `parser_finish` → `process_inlines` → `consolidate_text_nodes` → `render_html` → write to stdout. Every fallible call is relayed, per the failure section.
- A file that cannot be read fails with the driver's `InputError`, exit status 2, and a message on stderr naming the file. Every other failure arrives by relay from the parts and reaches the same `failsafe` unchanged.
- The driver states its full failsafe census in its own source, as every Nitpick program must — the census covers the relayed errors of every part in the pipeline plus the driver's own.

## Checks

Include in `src/driver/checks/` a harness that builds the executable at **-O0 and -O2** and runs, at both levels:

1. **The end-to-end spec run.** All 652 examples from `spec/spec.txt`, each fed whole to the executable (no flags), output compared byte for byte against the example's HTML from the spec file itself — never against output copied back from the executable. Report the pass count per level, and in your notes list every failing example by number with a one-line account of the difference.
2. **Flags.** One small input per flag showing its visible effect (e.g. `--sourcepos` adds the attributes, `--unsafe` passes raw HTML through), plus `--hardbreaks` and `--nobreaks` on a softbreak.
3. **The error cases.** A named file that does not exist: exit status 2, stderr naming the file, nothing on stdout. The same input via stdin and via a named file: identical stdout.

Report the true counts, whatever they are. A failing spec example is a finding against the pipeline, not something to tune the driver around: if the difference points at another part, name the part and the evidence in your notes and leave that part's code alone — fixes to other parts are separate queue lines, and the manager routes them. Faults in the driver's own code are yours to fix within this line.

The log records the commands, the compiler commit, npkc's sha256, and the outputs.

## Rules that apply to every part

- If the contract cannot be implemented as written, **stop and say so** in a note in your folder; do not deviate silently. Contract changes go through the manager as a pull request.
- If something looks like a compiler fault: check `known-issues.md` first, cut it to the smallest program that shows it, and record it in a `notes.md` in your folder (program, compiler commit, expected vs actual) — then work around it and keep going. A crash, output that differs between -O0 and -O2, or output that changes from run to run is recorded as a possible compiler fault **before** you debug the port around it.
- Credit: a header line in the part's main file — "Written by Astra (OpenAI)."
- End in a commit on `work/commonmark` naming the part, with its checks.
