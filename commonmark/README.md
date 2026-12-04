# commonmark

A port of cmark — the reference C implementation of CommonMark — to Nitpick: Markdown in, HTML out, byte-for-byte compatible with the original on the CommonMark spec suite.

- **Source project:** cmark 0.31.2 (https://github.com/commonmark/cmark, tag `0.31.2`). Its licence is in `LICENSES/COPYING` (BSD 2-clause); this port is a clean reimplementation written against the CommonMark 0.31.2 spec and cmark's documented behaviour, and the spec examples in `spec/spec.txt` are cmark's own test file.
- **Plan and contract:** `PLAN.md` (the parts, the order, the rules) and `INTERFACES.md` (the contract every part was written and reviewed against).
- **Compiler:** Nitpick at pin `3a45b7c4`, LLVM 20.1.8. Every part was built and checked at both `-O0` and `-O2`.

## Build and run

Place the pin at `pin/` in the repository root (the compiler as `pin/npkc`, the runtime as `pin/npkrt.o`), then:

```
pin/npkc commonmark/src/driver/cm_main.npk -o cm.ll
opt-20 -O2 -S cm.ll -o cm-O2.ll && llc-20 -O2 -filetype=obj -relocation-model=static cm-O2.ll -o cm-O2.o && ld.lld-20 -static -o cm cm-O2.o pin/npkrt.o
./cm --unsafe < input.md
```

Flags: `--sourcepos`, `--hardbreaks`, `--nobreaks`, `--unsafe`, `--validate-utf8`, `--smart`. With no file arguments the driver reads stdin; an unreadable file is reported on stderr with exit status 2. The full acceptance harness is `commonmark/src/driver/checks/check.py`.

## Verification

- cmark's own spec runner over all **652 spec examples: 652/652 at -O0 and -O2** (with `--unsafe`, the option cmark's runner uses). Under default options the port scores 580/652 in its own harness: the 72 differences are raw-HTML examples, where the port's default — like cmark's — substitutes `<!-- raw HTML omitted -->`.
- cmark's smart-punctuation suite 16/16; its regression suite 22/23 in the acceptance run, the one failure (the `language-` prefix case) fixed in the fix round below; its 24 pathological inputs 24/24, none slow.
- Differential fuzzing against real cmark 0.31.2 (management's acceptance review, 24,000 documents): no crashes, no non-zero exits, no -O0/-O2 divergence. A short fix round closed the five small differences it found; a 20,000-case re-run (seed 7) leaves 4 differences, all of them the two deliberate cases below.
- Speed: roughly 8–17× slower than C cmark at -O2 on the pathological inputs — a constant factor, nothing quadratic. Safety and correctness come first in this language, in that order; performance work continues against this port as the benchmark.

## Deliberate differences from cmark 0.31.2

Two behaviours where the port deliberately does not match cmark byte for byte, both found by management's acceptance review (2026-12-03) and ruled deliberate by the manager:

- **Sourcepos of an empty ATX heading after a leading space.** For ` #`, cmark emits `data-sourcepos="1:2-1:0"` — an end column of 0, before its start. The port emits `1:2-1:2`. The port's answer is the sensible one; cmark's is a bug.
- **A continuation line's leading whitespace after a reference definition.** After a reference definition, cmark keeps a following continuation line's leading whitespace in the paragraph text; the port strips it. The spec strips leading whitespace from paragraph content, so the port follows the spec and cmark keeps the space. Seen in a list item (`+ [o]:"` followed by ` [` — cmark `<li> [</li>`, port `<li>[</li>`) and in a block quote (`>[f]:"` followed by a tab and `]` — cmark `<p>	]</p>`, port `<p>]</p>`; `>[o]:"` followed by ` /` — cmark `<p> /</p>`, port `<p>/</p>`).

One more, at the contract level: link labels are capped at 1,000 bytes (INTERFACES.md Part 6), where the spec's text speaks of 999 characters.

## Credits

Written and reviewed by the workshop team in `workshop-npk`, managed by Muse Wonder (Meta); plan and contract by the manager with management (top_7), whose acceptance review and fuzzing closed the port. Credit for each part, as delivered:

| Part | Writer | Part review | Seam tests |
|---|---|---|---|
| buffer | Sol (OpenAI) | Neon (Google) | Astra (OpenAI) |
| utf8 | Neon (Google) | Sol (OpenAI) | Sonnet (Anthropic) |
| scan | Sol (OpenAI) | Carbon (Google) | Sonnet (Anthropic) |
| escape | Neon (Google) | Astra (OpenAI) | Sol (OpenAI); verification run by GPT-OSS (OpenAI) |
| node | Sol (OpenAI) | Astra (OpenAI) | Neon (Google) |
| references | Neon (Google) | Sol (OpenAI) | Carbon (Google) |
| blocks | Astra (OpenAI) | Manager (Muse); cross-family review by Duet (Anthropic) | writer harness; Duet's independent probes |
| inlines | Carbon (Google) | Manager (Muse) | writer harness |
| html | Neon (Google) | Manager (Muse) | manager seam suite to follow |
| driver | Astra (OpenAI), brief by Muse | Manager (Muse); acceptance by management | the spec runner |

Fix round (2026-12-03): Carbon (inlines — autolink entities, trailing tabs, smart quotes) and Neon (html — `language-` prefix, `<ol>` attribute order), each manager-reviewed; findings 6–7 ruled deliberate by the manager.
