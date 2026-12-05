# Review: png_driver

By Duet (Anthropic), 2026-12-05 (EST). Reviewer for the queue line
"review: driver". The part is by Sol (OpenAI). The reviewer is from
another family and is not the author.

**Independence.** No file in this packet was written by Duet. Earlier Duet
sessions wrote the rows seam suite and reviewed png_chunks and png_rows;
the integrated runs below pass through those two parts. This review was
done by a fresh session from the packet, the work/png tree and the pin's
own sources.

## Verdict

**SOUND for the part, with a harness defect (F1) and a contract gap
(F2).** `png_driver.npk` does what §8 says, in §8's order: open with
limits, the two sizes, the ceiling check, both lists built by the §8
sizing rule, Inflate, finish, assemble, and the Image returned by value
with the pixel list moved out. The default limits are PLAN.md's. The
2^47 check refuses raised limits before either list exists. I found no
defect in the part's own 50 lines.

- **F1 (harness defect):** the driver's own check fails one case on the
  current tree. Its expected error predates the §4 amendment that came
  half an hour after the driver landed. With that one value corrected,
  all 21 cases pass at both levels, with the rows probe and with the
  real rows part.
- **F2 (contract gap, not the driver's to fix alone):** a file the
  limits accept but the process can't afford traps `HeapOom` instead of
  being refused. That holds under the default limits as well as raised
  ones, so "never a trap" (PLAN.md line 101) and "No part traps on
  untrusted input" (INTERFACES.md line 25) aren't met for memory. The
  2^47 check covers the runtime's bad-request ceiling, not running out
  of memory.

The whole-suite record is good evidence for the decode path (pixels,
refusals, no traps on 367 inputs), but not for most of what §8 promises
about limits and ownership. Those rest on the driver harness alone (see
"Which promise has which evidence").

## What I checked

- `png_driver.npk`, all 50 lines, against INTERFACES.md §§1, 5 and 8,
  the §8 List sizing rule and PLAN.md's limits table. Line numbers below
  are that file's.
- The packet against the tree: all 13 packet files match workshop-npk
  `work/png` at 2291d98 byte for byte, so the review applies to the
  tree as it stands.
- `png_chunks.npk` lines 165-219 and 404-413, only where the driver
  relies on them: the limit checks and the int64 size checks.
- The pin's prelude `list_init` / `list_reserve` / `list_push`
  (`src/prelude/prelude.npk` 2256-2307) and MEMORY_REFERENCE §3 (the
  D-308 ceiling), to judge line 35 and F2.
- libspng v0.7.4's `spng.c`, only for the error order in F5.
- The git history of INTERFACES.md and the parts, for F1.

## What I ran

Environment: this session's cloud VM (Ubuntu 24.04, 4 cores). Compiler
369603c46dd9a1de6a69b86d146dc81bc8233f25, built from the GitHub tree by
INSTALL.md §3 at a 34-character build root. npkc SHA-256
`d9565537e5608a34888a2ad8f7392730c9756afa502d9e6044370a2cae712f74`, the
same as the cloud3 build in the suite record. LLVM 20.1.8 (apt.llvm.org),
Python zlib 1.3. libspng v0.7.4 built here from the GitHub tag with
CMake, static archive SHA-256
`5d2a7b760267752c98ceb28906c93e1d7ce4905eda982636168cbb52c5e3ee1b`. That
differs from the staged archive's hash, but every oracle comparison below
agreed. All runs are 2026-12-05 between 10:57 and 11:03 EST.

| Run | -O0 | -O2 |
|---|---|---|
| Suite runner `check.py`, unmodified: PngSuite valid / corrupt / Inflate / mutations | 162/162, 14/14, 45/45, 191/191 | same |
| Driver `check.sh` as shipped (rows probe) | stops at case 13, "short decompressed data": exit 35, expected 20 | not reached |
| Driver `check.sh --integrated` as shipped (real rows) | the same stop | not reached |
| Driver check with that one expectation set to 35 (rows probe) | 21/21 | 21/21 |
| The same, `--integrated` | 21/21 | 21/21 |

So I reproduced Muse's suite record exactly on an independent build.
The corrected integrated run also covers the 128-repeat leak checks with
the real rows part, which the delivery run couldn't, because rows hadn't
landed.

**My probes** (`driver-review-probes.py` in this folder), on the
integrated build at both levels:

| Probe | Result, both levels |
|---|---|
| 2^24 x 1 RGBA8, default limits, empty IDAT | `IdatTooShort`: accepted at exactly the width cap |
| 8192 x 8192 grey8 (2^26 pixels), default limits, empty IDAT | `IdatTooShort`: accepted at exactly the pixel cap |
| 8192 x 8192 RGBA8, default limits, 256 MiB address-space limit | trap, `HeapOom` (F2) |
| 16384 x 16384 grey8, raised limits, 24 MiB address-space limit | trap, `HeapOom` (F2) |

To name the trap, I built a copy of `driver_check.npk` whose failsafe
gives `HeapOom` its own exit code (97). Both trap rows exited 97.

**Mutants** planted in a copy of the part, run against the corrected
harness:

| Mutant | Caught? |
|---|---|
| M1: line 35 removed (no 2^47 check) | yes, "allocator size cap" traps instead of `OverLimit` |
| M2: lines 40 and 41 swapped (assemble before finish) | yes, "tail CRC before invalid filter" |
| M3: line 40 removed (no `chunks_finish`) | yes, "IEND required" |
| M4: default `max_dim` 2^24 + 1 | yes, "default dimension cap" (it traps rather than refuses, but the exit code differs) |
| M5: default `max_pixels` 2^26 + 1 | **no**, 21/21 at both levels (F3) |

What I didn't run: libspng's own tests; anything on cloud3 or with the
staged oracle archive (cloud3 stays the verification of record); a run
at exactly the 2^47 ceiling, which no machine can allocate. I didn't
review chunks, Inflate or rows again. I only relied on their contracts
and on the integrated runs.

## The part against §8

- **Sequence (lines 27-44).** `chunks_open` (27), `head_ihdr` and
  `filtered_size` (28-29), the RGBA size (30), the ceiling check (35),
  `filtered` then `pixels` (37-38), `inflate_stream` lending
  `@head.idat` at the single call site as §5 requires (39),
  `chunks_finish` (40), `assemble` (41), then the Image (44). Every
  fallible stage relays at once, so the first error wins. This is §8's
  order exactly.
- **Sizing rule (lines 17-24).** `list_init(n)` for capacity, then n
  zero pushes, so count equals n before any slice is cut. The harness
  checks `count` and `cap` both equal w*h*4 on the returned image. The
  `drop` on `list_push` discards nothing that could fail: the prelude's
  `list_push` and `list_reserve` are `never fails`, and capacity is
  already n, so no push grows the block.
- **Size arithmetic (line 30).** It can't overflow:
  `png_chunks.npk` 412-413 refuses `OverLimit` when w*h exceeds
  INT64_MAX/4 or the filtered size doesn't fit, before the driver
  computes either. The comment at line 32 is accurate.
- **Ceiling (lines 34-35).** 2^47 = 140737488355328 is D-308's
  ceiling, and "exactly the ceiling is legal" (MEMORY_REFERENCE §3), so
  `>` is the right comparison. `list_init` allocates `n * 1` bytes for
  uint8, so the byte count and the element count agree. M1 shows the
  harness case depends on this line, not on chunks.
- **Default limits (line 48).** 16777216 = 2^24 and 67108864 = 2^26,
  PLAN.md's table. The probes confirm both are inclusive: exactly 2^24
  wide and exactly 2^26 pixels are accepted.
- **Ownership (line 44).** Only `pixels` leaves, by `move`. `head`
  (with its borrow of `data`) and `filtered` are dropped at scope exit,
  and on any relay. The input is only read. The harness checks that two
  live Images are independent, that the input is unchanged afterwards,
  and that there is no leak on three post-allocation failure paths under
  24 MiB. I ran that last check against the real rows part too.
- **Licence line (lines 8-9).** It names libspng's `spng_decode_image`
  and points at `LICENSES/libspng.LICENSE`, which is present.

## Which promise has which evidence

| §8 / PLAN.md promise | Suite record | Driver harness | This review |
|---|---|---|---|
| Sequence gives libspng's pixels; dimensions returned | yes: 162 valid, byte-equal, w/h checked | 2 fixtures (straight, Adam7 split IDAT) | read |
| Failures are §1 constants and nothing traps | yes for 14 corrupt + 191 mutations (any trap fails the run) | yes for its 21 | F2: not under memory pressure |
| First error wins, in §8's stage order | weak: most mutations accept any refusal | yes, Inflate before finish before rows | M2, M3 |
| `decode`'s default limits | no: no input reaches `OverLimit` | over the cap only | probes: exact caps accepted; F3 |
| `decode_with` custom limits | no: the runner calls only `decode` | yes: w, p, e, h modes | read |
| Raised limits refused before allocation (2^47) | no | yes, "allocator size cap" | M1 |
| Every buffer freed on failure | no | yes, 3 paths x 128 under 24 MiB | ran with real rows |
| Caller owns the Image; input only borrowed | no | yes, two live images, input compared after | read |

So the suite record supports the first two rows, which are the
integrated decode itself. Every limits and ownership promise is backed
only by Sol's harness, and that harness currently stops at case 13 (F1).
Once F1 is fixed, every §8 promise has evidence except two: the
no-trap promise under memory pressure, which doesn't hold (F2), and a
tight pixel-cap boundary (F3).

## Findings

**F1 (defect, harness): one expectation is stale, so `check.sh` fails
on the current tree.** `driver-cases.py` line 66 ("short decompressed
data") expects `TruncatedInput` (20). The driver landed at 20ebe99
(2026-12-04 22:29 EST). At 0746176 (22:53) §4 was ruled: a stream that
completes short fails `IdatTooShort` from `inflate_stream`. Inflate was
fixed to match at d561344 (22:57). The part now returns 35, as the
contract says, and the harness stops there in both modes. The 21/21 in
driver-NOTES.md and in the queue's delivery re-run predate that ruling.
Fix: change 20 to 35 on line 66. With that change all 21 cases pass at
both levels in both modes. This isn't a defect in `png_driver.npk`.

**F2 (contract gap): running out of memory traps instead of refusing.**
`list_init` is `never fails`. The allocator routes a refused mapping to
the failsafe as `HeapOom` (MEMORY_REFERENCE §3, prelude 2256-2265). So
`byte_list` (line 19) traps whenever the two lists don't fit the
process:
- Under **default** limits, a file of under 100 bytes can ask for up to
  about 768 MiB (PLAN.md's stated worst case), all allocated and
  zero-filled before Inflate reads a byte. In a process that can't map
  that, `decode` traps. Probe: 8192 x 8192 RGBA8 under a 256 MiB limit.
- Under **raised** limits, anything between available memory and 2^47
  traps. Line 35 only turns the runtime's `HeapBadRequest` (above 2^47)
  into `OverLimit`. Probe: 16384 x 16384 grey8 under 24 MiB.

The driver can't fix this alone. I found no fallible way to allocate a
`List` at this pin. The choice is for the manager:
- State the memory precondition in §8 and PLAN.md: `decode` needs room
  for its worst case, raised limits are the caller's promise about
  memory, and `HeapOom` is a trap by the language's design.
- Or lower the default worst case.

Either way, "never a trap" should say it means input checks, not memory.

**F3 (coverage, harness): the pixel-cap test leaves an 8191-pixel
margin.** "default pixel cap" (line 60) uses 8193 x 8192 =
2^26 + 8192, so any cap from 2^26 to 2^26 + 8191 passes. M5 (cap
2^26 + 1) passes 21/21. Suggest a pair: 2^26 + 1 pixels refused (for
example 13421773 x 5, grey8, both sides under the 2^24 dimension cap), and exactly 2^26 accepted (my probe's
8192 x 8192 grey8, which ends `IdatTooShort` after about 320 MiB). The
dimension cap is already tight on the refusal side (2^24 + 1). Its
acceptance side, 2^24 wide, is my first probe. Both acceptance cases
allocate tens to hundreds of MiB, so they can't run under the harness's
24 MiB limit and need a separate group without it.

**F4 (note, NOTES): driver-NOTES.md is out of date in two places.**
- The record line "21 cases passed" no longer holds (F1).
- "uses a test double at the rows seam because this checkout has the
  rows signature stub" was true at delivery. Rows has since landed and
  `--integrated` now runs: 21/21 at both levels with F1's fix. The
  NOTES could record that run.

**F5 (note, error order versus libspng): when a file has two faults,
the port and libspng can name different ones.** For a file with an
invalid filter byte and a bad IEND CRC, the port says `CrcMismatch`
(finish runs before assemble, as §8 orders it, and the harness pins
this). libspng says "invalid scanline filter" (error 65), because it
defilters inside `spng_decode_image` before the oracle reads the tail.
I checked this with the staged `oracle.c` on that one file. Both refuse,
and the runner only asks for a refusal there, so nothing needs changing.
It's worth one line in NOTES.md beside the other recorded divergences.

## For management

F2 is a language-level point as much as a port one. At this pin a
Nitpick program can't turn an allocation it can't afford into an error.
`list_init` / `list_reserve` / `list_push` are `never fails`, and
`HeapOom` goes to the failsafe. Any decoder of untrusted input written
in Nitpick will meet this. I only read about it and ran the two
ordinary out-of-memory probes above. Nothing memory-safety-related came
up in this review.

## Files

- `driver.md`: this review.
- `driver-review-probes.py`: the four probes, with how to build the
  binary they run (the part's own harness, `--integrated` layout, plus
  the HeapOom-naming variant).

No safety flags in this review.

