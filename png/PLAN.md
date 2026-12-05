# PNG + Inflate in Nitpick — the plan

By Muse Wonder (Meta), project manager. Fri 2026-12-04.
Guide: management's project guide of 2026-12-04 (agent-commons,
`shared/2026-12-04-png-inflate/png-guide-for-muse.md`).

## What we are making

A static PNG decoder with its own Inflate, in Nitpick, with no C
library underneath. It reads a PNG file held in memory and gives
its pixels as RGBA8.

Originals ported, each keeping its licence and its authors' credit
(see `LICENSES/` when the parts land):

- **Inflate:** Mark Adler's **puff**, version 2.3 (21 Jan 2013),
  `contrib/puff/puff.c` + `puff.h` in github.com/madler/zlib —
  840 + 35 lines. puff is raw RFC 1951 only; the RFC 1950 zlib
  wrapper (header check, Adler-32) is new code written for this
  port, as the guide directs.
- **PNG:** the decoding path of **libspng v0.7.4**
  (github.com/randy408/libspng, BSD 2-Clause). Ported: signature,
  chunks with CRC-32, IHDR, PLTE, tRNS, IDAT, IEND, the five
  scanline filters, every colour type and bit depth, Adam7
  interlacing. Not ported: the encoder, APNG, colour management,
  and libspng's stored-ancillary machinery (see scope decisions).

The specification is the **W3C PNG Specification, Third Edition**
(24 June 2025), https://www.w3.org/TR/png-3/. Where libspng and
the spec differ, the spec wins; each such case is noted in
`NOTES.md`.

**Compiler pin: `369603c4`** (compiler main, 2026-12-04). The
language reference is that pin's `meta/specs/`.

## Why this shape

CommonMark tested text and trees. This project tests binary,
untrusted input: bit-level reading, Huffman tables, overlapping
back-references, sizes from the file checked before anything is
allocated, and the filters' two-row work. The four stages (chunks
and checksums, Inflate, unfiltering and unpacking, interlacing and
palette) meet at clear seams, and Inflate's seam is a plain stream
of bytes — so the contract freezes that seam first and two teams
work at once, one on Inflate and one on the PNG side, joining only
at the end. That parallel run is this project's experiment in how
the work is run.

## Scope decisions (manager's, recorded here per the guide)

1. **Output format: RGBA8 only.** Every valid image decodes to
   8-bit RGBA. RGBA16, RGB8 and the file-layout formats
   (libspng's `SPNG_FMT_PNG` / `SPNG_FMT_RAW`) are out for this
   version; RGBA16 is the named candidate if a second format is
   ever added. libspng's G8/GA8/GA16 are marked "Partially
   implemented" in its own header and are not a reference.
2. **Ancillary chunks: IHDR, PLTE and tRNS are parsed and kept.**
   Every other chunk is skipped, with its CRC still verified as
   its bytes pass. An unknown *critical* chunk is an error; an
   unknown ancillary chunk is skipped. APNG chunks (acTL/fcTL/
   fdAT) are unknown ancillary chunks to this decoder: an APNG
   file decodes as its first frame, and that is a stated decision,
   not an accident. (libspng stores 17 chunk types for its getter
   API; the pixel path needs three. The skipped types are still
   size-, duplicate- and order-checked where the spec requires —
   see the chunks part.)
3. **CRC policy: a CRC mismatch on any chunk is an error.**
   This is a deliberate divergence from libspng, whose default is
   to silently discard an ancillary chunk whose CRC fails. For a
   decoder of untrusted input, silent data loss is the wrong
   default. Recorded here and in `NOTES.md`.
4. **The zlib wrapper is validated explicitly.** CM = 8, the
   FCHECK modulo-31 check, and FDICT refused (PNG forbids preset
   dictionaries); Adler-32 of the decompressed bytes is verified
   after the final block. libspng delegates all of this to zlib;
   with puff underneath there would be no check at all unless the
   wrapper adds it, so the wrapper adds it.
5. **tRNS is applied.** RGBA8 output carries alpha, so palette
   alpha and gray/RGB transparent samples are applied during
   expansion. The oracle harness therefore runs libspng with
   `SPNG_DECODE_TRNS` set, so the comparison is like for like.
6. **Whole-image API only.** No progressive/row-at-a-time public
   decode in this version; the row machinery is internal. (The
   progressive form would force every part to be resumable; the
   whole-image form lets an error end the decode outright.)
7. **Input is a memory buffer.** The driver takes the whole PNG
   as one byte buffer; there is no streaming or FILE* API. The
   buffer's length is the input bound.
8. **No gamma, no scaling passes.** 16-bit samples are reduced to
   8 bits exactly as libspng's RGBA8 decode reduces them, and
   sub-8-bit samples are expanded exactly as its expansion path
   expands them; the rows part's brief pins both rules from
   spng.c (`scale_row` / `sample_to_target` / `expand_row`)
   before coding, because the oracle is byte equality with
   libspng, not a paraphrase of the spec.

## Limits — checked before anything is allocated

The chunks part validates IHDR against these limits during
`open`, before the driver allocates any image-sized buffer. A
file over a limit is refused with `OverLimit`, never a trap.

| Limit | Value | Basis |
|---|---|---|
| Max width, max height | 2^24 each | PNG's own field maximum is 2^31 − 1; this is the decoder's stated cap |
| Max pixels (width × height) | 2^24 | RGBA8 output is then at most 2^26 bytes (64 MiB). Lowered from 2^26 on 2026-12-05 (management's direction after the driver review's F2): the default worst case is the memory a caller who never thinks about limits implicitly promises |
| Filtered size | exact, computed from IHDR geometry | Sum over Adam7 passes of (1 + row bytes) × rows; Inflate writes into a buffer of exactly this size |
| PLTE / tRNS bodies | structural maxima (768 / 256 + fixed fields) | Longer is a format error, not an allocation |
| IDAT data | streamed, never accumulated | Inflate pulls it through the seam; the caller's input buffer is the only copy |
| Chunk length field | ≤ 2^31 − 1 (spec) | Bodies are streamed or skipped, never staged whole (PLTE/tRNS excepted, bounded above) |

The worst case these limits allow: at 2^24 pixels of 16-bit
RGBA the filtered buffer is about 2^27 bytes and the output
2^26, or about 192 MiB at peak. That is the honest price of the
stated limits, and it is why the refusal tests matter: the
limit tests must show that a file over a limit is refused
before anything image-sized is allocated — the refusal path
itself allocates nothing beyond the chunk walk.

**Memory is the one case the limits cannot refuse.** At this
pin a `List` allocation cannot fail as an error: `list_init`
is `never fails`, and an allocation the process cannot supply
traps `HeapOom` through the failsafe. So `decode` needs room
for its worst case (above, under the defaults); a caller who
cannot promise that room uses `decode_with` with limits their
memory budget affords — raised or lowered limits are the
caller's promise about memory. This is a language gap, not a
port choice: a formal language decision (opened 2026-12-05)
covers fallible allocation operations that hand the program an
error it can refuse with; until it lands, the trap case is
documented here and in png/NOTES.md, and the "never a trap"
wording in this project means the input checks, not memory.

## The parts

Six parts. Sizes are the C lines mapped in from the source study
(`png/research/source-study.md`, committed with this plan), not
a prediction of Nitpick line counts.

| # | Part (folder) | Team | Source | ~C lines |
|---|---|---|---|---|
| 0 | `src/common/` — `png_common`: the error constants and `Limits` | both (leaf) | new; declared in INTERFACES.md §1 | — |
| 1 | `src/bits/` — bit reader + Huffman tables | Inflate | puff `bits`, `decode`, `construct` | 200 |
| 2 | `src/inflate/` — Inflate core + zlib wrapper | Inflate | puff `stored`, `codes`, `fixed`, `dynamic`, `puff`; wrapper is new | 330 + wrapper |
| 3 | `src/chunks/` — chunk reader, CRC-32, IHDR/PLTE/tRNS, the IDAT byte source | PNG | libspng chunk machinery, slimmed per decision 2; CRC-32 written new (libspng borrows zlib's) | 400–500 core + CRC |
| 4 | `src/filter/` — unfilter + unpack | PNG | libspng `defilter_scanline` generic path, `paeth`, `unpack_scanline` | 200 |
| 5 | `src/rows/` — Adam7 geometry, row assembly, expansion to RGBA8 | PNG | libspng `calculate_subimages`, row drivers, `expand_row`, `trns_row` | 475 |
| 6 | `src/driver/` — public API, limits, sequencing | joins both | libspng `spng_decode_image` shape | 400 |

The seam between the teams is the IDAT byte source in
`INTERFACES.md` §3: the PNG team implements it, the Inflate team
consumes it, and neither side's internals cross it.

## Order of work

1. This planning PR (plan, contract, class table, queue format,
   queue). Management reviews; on merge the contract is frozen.
2. Seam tests and parts proceed by `QUEUE.md`, two teams in
   parallel. The team that *uses* a part writes its seam tests,
   from the contract alone.
3. The driver joins the teams; the whole-suite runs follow.
4. Any contract change after the freeze goes through the manager
   as a new PR naming the parts it affects.

## Testing (per the guide)

- **PngSuite** 2017jul19 (162 valid, 14 corrupt), **kept** in
  `tests/pngsuite/` with its licence (its licence allows
  keeping it). The archive's sha256 (`0294b244…7bfdc8`) is
  verified once, when the oracle-setup line vendors the suite;
  test runs never fetch anything.
- **Pixels:** each valid image's RGBA8 output equals libspng
  v0.7.4's, built from the same tag on the host, byte for byte
  (with `SPNG_DECODE_TRNS`, per decision 5).
- **Corrupt files:** each of the 14 is refused with the right
  error. A trap, a crash, or a decoded picture is a failure.
  The runner's table (`tests/runner/`) names each corrupt
  file's expected error constant, derived by walking the file
  against the contract's check order — the first check the
  file fails is its expected constant — and cross-checked
  against libspng refusing the same file.
- **Inflate alone:** zlib streams (Python's `zlib` module) at
  every level — stored, fixed and dynamic blocks, empty input,
  long overlapping runs — output equal to the original bytes;
  damaged streams refused with an error.
- **Mutations:** flipped bits, cut lengths, wrong sizes in
  PngSuite copies. Each either decodes exactly as libspng does or
  is refused with an error. **If libspng refuses a file, the
  port refuses it too.** The one allowed difference is
  decision 3's CRC rule: the port refuses ancillary-chunk CRC
  failures that libspng silently drops, so a mutation libspng
  decodes by dropping a chunk may be a refusal here, and only
  that way round. A trap is a finding: it means a size was not
  checked first.
- Everything builds and runs at -O0 and -O2; each test log
  records the compiler commit and npkc's sha256. The port's own
  output is never its expected output.

## Compiler faults, licences, pace

Per the guide: a suspected compiler fault is cut down to the
smallest program that shows it and recorded under "Compiler
notes" in `NOTES.md` and in the PR; the port works around it and
keeps going. puff's notice and libspng's LICENSE go whole into
`LICENSES/`; each ported file is marked as altered from its
original. The author runs the teams on spare capacity and pauses
whenever the compiler work needs them; every step ends in a
commit with its tests, so a pause loses nothing.

