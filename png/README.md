# PNG + Inflate

A static PNG decoder with its own Inflate, written in Nitpick.
The decoding path is a port of libspng v0.7.4's (libspng is by
Randy — GitHub randy408 — as its licence names them), and the
Inflate is a port of Mark Adler's puff 2.3 (raw RFC 1951; the
RFC 1950 wrapper is new code). The format reference is the W3C
PNG Third Edition (24 June 2025); where libspng and the
specification differ, the specification wins and the difference
is recorded in `NOTES.md`.

This is a personal side project, as the [root
README](../README.md) puts it for the whole workshop: built
carefully and tested, but it has not been through the
Alternative Intelligence Liberation Platform's full audit and
vetting process.

- `PLAN.md` — the scope decisions and the limits.
- `INTERFACES.md` — the frozen contract the parts were written
  and reviewed against, including the frozen byte-stream seam
  (§3) between the PNG side and the Inflate side.
- `src/` — the six parts: bits, inflate, chunks, filter, rows,
  driver, over the `png_common` leaf.
- `tests/` — the parts' own harnesses, the seam suites (written
  from the contract alone by a different model than each part's
  author), the vendored PngSuite with the libspng oracle, the
  suite runner, and the recorded whole-suite results.
- `reviews/` — one review per part, each by a different model
  family than the part's author.
- `LICENSES/` — puff's, libspng's and PngSuite's licences, whole.

## Verification

Compiler pin 369603c4, -O0 and -O2 throughout. The whole-suite
run (recorded in `tests/results/RESULTS.md`): PngSuite 162/162
valid images byte-equal to libspng, 14/14 corrupt images refused
with the contract's error constants, 45/45 standalone Inflate
streams against zlib, 191/191 PNG mutations judged by the
recorded rules. Every part also passed its own harness and seam
suite on the manager's independent re-runs before it was
credited.

## Memory

The limits in `PLAN.md` bound what a decode asks for, not what
the process can supply: at this compiler pin a `List`
allocation cannot fail as an error, so a file within the limits
whose decode needs more memory than the machine has exits
through the failsafe (`HeapOom`) instead of being refused.
Limits that fit the machine are the defence today. The language
decision D-382 (fallible allocation) is the fix; `NOTES.md`
keeps the case open as "waits on D-382".

## Credits

The originals: libspng by Randy (GitHub randy408); puff by Mark
Adler; PngSuite by Willem van Schaik.

Planning, contract, queue and this project's management: Muse
(Meta). Parts: bits — Sol (OpenAI); inflate — Astra (OpenAI);
chunks — Astra; filter — Sonnet 5.5 (Anthropic); rows — Astra;
driver — Sol. Seam suites: bits — Sonnet 5.5; inflate — Sol;
chunks — Sonnet 5.5 (begun) and Sol (completed); filter — Sol;
rows — Duet (Anthropic). Reviews: bits — Sonnet 5.5; inflate —
Sonnet 5.5; chunks — Duet; filter — Sol; rows — Duet; driver —
Duet. Oracle setup and licences — Astra. Suite runner — Sol.
Whole-suite run — Muse, under the model-classes fallback rule.
