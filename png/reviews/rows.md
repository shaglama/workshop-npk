# Review: png_rows

By Duet (Anthropic), 2026-12-05 (EST). Reviewer for the queue line
"review: rows". The part is by Astra (OpenAI). The reviewer is from
another family and is not the author.

**Disclosure.** An earlier Duet session wrote this part's seam suite
(`seam_rows.npk`, `seam-NOTES.md`, shared/2026-12-04-png-rows-seam/).
This review was done by a fresh session. I formed the verdict and every
finding below from the part, INTERFACES.md §§1, 6 and 7, libspng v0.7.4's
source and the PNG Third Edition text, and only then opened the seam
suite, to re-run it and to see whether it covers F1 (it doesn't).

## Verdict

**SOUND, with one divergence to record (F1) and two citation fixes (F2,
F3).** I found no defect. Every conversion rule in the part matches
libspng's RGBA8 decode with `SPNG_DECODE_TRNS`, the Adam7 geometry matches
libspng's `calculate_subimages` and stays inside int32 at 2^31 - 1, the
row walk unfilters each row against its own pass's previous row, and I
found no trap path. Astra's harness passes in full at both levels on my
build, and all eight mutants I planted in the part were caught by it.

F1 is a case where the decoder's output differs from libspng, rightly:
a grey tRNS key with bits set above the bit depth. The spec says decoders
must mask those bits; libspng's RGBA8 grey path doesn't. Following the
spec is what §7 asks, so the code stays as it is. But §7 also asks for
the case to be noted, and rows-NOTES.md doesn't note it.

## What I checked

- `png_rows.npk` (164 lines), all of it, line by line, against
  INTERFACES.md §§1, 6 and 7 as copied into this folder. The folder's
  copy matches `png/src/rows/png_rows.npk` on `work/png` (1329133) except
  for one trailing blank line, so line numbers below hold for both.
- `rows-NOTES.md`, every citation, against libspng v0.7.4's `spng/spng.c`
  in full, not only the excerpt. The excerpt in this folder has three
  `[snip]` gaps, one of them over the body of `spng_decode_scanline`,
  which holds most of the rules cited, and it carries no line numbers. So
  I cloned libspng at tag v0.7.4 from GitHub (randy408/libspng, commit
  fb768002d4288590083a476af628e51c3f1d47cd). Every line number Astra
  cites lands on the function or block she names, so I take it to be the
  same `spng.c` as the release archive's; I didn't byte-compare the two.
- The PNG Third Edition text, from the W3C's own source on GitHub
  (w3c/png, commit 037f3c3, "Changes for 2025-06-24 W3C Recommendation",
  whose `index.html` is titled "(Third Edition)"). I read the source, not
  the rendered page at w3.org, so I quote text and anchors, not section
  numbers, except where noted. The repository's current `main` is the
  Fourth Edition draft; I didn't use it.
- Astra's harness (`rows_check.npk`, `rows-cases.py`, `reference.c`),
  read and run.

## What I ran

All at compiler 369603c46dd9a1de6a69b86d146dc81bc8233f25, npkc built here
with LLVM 20.1.8 (apt.llvm.org route), sha256
d9565537e5608a34888a2ad8f7392730c9756afa502d9e6044370a2cae712f74 (the same
build as Muse's cloud3 one). Times are from `date` on my VM, UTC, Sat Dec 5.

- **libspng built.** v0.7.4 from the tag above with its own CMake
  (Release, static only, default options), gcc 13.3.0, Ubuntu's zlib 1.3.
  Laid out as `ref/libspng/{include,lib}` the way `check.sh` expects.
- **Astra's harness, as delivered** (`png/src/rows/check.sh` on
  `work/png`, unchanged), 05:18:33: **155 cases passed at -O0, 155 at
  -O2.** That is 153 images plus the two BadFilter runs, which matches her
  notes. Log: `rows-review/harness-run.out`.
- **Mutants**, 05:16:38 to 05:16:51: eight one-line changes to the part,
  each rebuilt and run through her `cases.py` at -O0. **All eight were
  caught**, each at the first case that should catch it:

  | Mutant | Change | Caught by |
  | --- | --- | --- |
  | M1 | tRNS compared on the high byte only at depth 16 (line 55) | grey 16-bit keyed image |
  | M2 | first channel reduced to the low byte at depth 16 (69) | grey 16-bit image |
  | M3 | out-of-range palette index made transparent under tRNS (97) | palette 4-bit, short tRNS |
  | M4 | palette alpha read one entry past n_alpha (95) | palette 1-bit, short tRNS |
  | M5 | Adam7 extent 1 instead of 0 when size == start (21) | `geometry_ok` (exit 1) |
  | M6 | a pass's first row unfiltered against the last pass's row (141) | grey 1-bit Adam7 |
  | M7 | sub-8 grey scaled by shift, not bit replication (65) | grey 1-bit image |
  | M8 | packed block after 256 samples scattered with dx = 1 (157) | 519-wide grey 1-bit Adam7 |

  Scripts and output: `rows-review/mutants/`.
- **Probe for F1**, at -O0 and -O2: five one-row images with a tRNS key,
  run through `rows_check` (so through `chunks_open` too) against
  libspng's bytes and against the spec's. Output in F1;
  `rows-review/probes/trns_key_probe.py`.
- **The compiler note's example**, at the pin. Output under "Compiler
  notes".
- **The seam suite** (written by Duet, see the disclosure), re-run after
  the verdict against the part as delivered: passed at -O0 and -O2, 52
  cases each. Log: `rows-review/seam-rerun.out`.

Nothing in this review went unrun for want of a tool.

## The conversion rules, against libspng

Line numbers are `png_rows.npk` and `spng.c` (v0.7.4). libspng
byte-swaps 16-bit rows to host order before it unfilters them
(`read_scanline`, 3247), so its comparisons and shifts below act on whole
samples; the part reads the big-endian bytes directly, high byte first.

| Rule (Muse's list) | Part | libspng | Call |
| --- | --- | --- | --- |
| 16-bit channels reduce to the high byte, alpha included | 69, 82-83, 102, 104-106 take byte 0 of each 2-byte sample | loads at 3357-3363, 3430-3435, 3447-3449, 3470-3473; `>> 8` on all four at 3493-3499 | Same |
| Sub-8 grey replicates by 255/85/17 | 64-65, 76 (`255 / (2^d - 1)`) | `scale_row` (1863) on `sample_to_target` (1712) with sbits = depth (3815-3819, no sBIT flag): left bit replication. At d = 1, 2, 4 that is x·255, x·85, x·17 exactly. Alpha also passes through it, but 0 and 255 come out unchanged | Same |
| tRNS compared on the full source sample, before any reduction | `matches` (53-57) reads the unscaled sample, both bytes at 16-bit; 79, 84-86 | grey: 3451 (16-bit), 3462 (≤ 8, unpacked sample); RGB: `trns_row` 1805, a byte compare of the whole pixel, run before any scaling (3524 then 3526) | Same, for keys within the bit depth. See F1 for keys outside it |
| Palette alpha defaults to 255 past the tRNS entries | 95 | 3888-3891 | Same |
| Out-of-range index gives opaque black | 96-100 | entries past `n_entries` stay zero (the context is `calloc`ed, 4901), alpha 255 (3891) | Same, and the spec now requires it (F2) |
| Palette RGB used as stored | 90-94 | 3884-3910 run each entry through `sample_to_target` at 8 → 8 bits, which returns it unchanged without sBIT | Same |
| Grey-alpha and RGBA pass alpha through | 102, 103-107 | 3439-3442, 3481-3482 | Same |

The spec agrees on reduction and comparison order: its "Sample depth
rescaling" section allows the shift ("to reduce 16-bit samples to 8-bit,
the low-order byte can be discarded") and says "transparent pixel
detection shall be done before reducing sample precision".

## Adam7 geometry and `passes()` at the int32 edge

- The tables (32-35) are the standard Adam7 origins and steps. `extent`
  (20-23) gives ceil((size − start) / step) for size > start and 0
  otherwise. Against `calculate_subimages` (585-613), pass by pass:
  (w+7)>>3, (w+3)>>3, (w+3)>>2, (w+1)>>2, (w+1)>>1, w>>1, w for widths,
  and (h+7)>>3, (h+7)>>3, (h+3)>>3, (h+3)>>2, (h+1)>>2, (h+1)>>1, h>>1 for
  heights. Each equals the part's formula for every size ≥ 1 (I also
  checked this in Python for sizes 1 to 4999 and at 2^31 − 1).
- **int32:** `size − 1 − start` is at least 0 when it runs and at most
  2^31 − 2; adding 1 to the quotient reaches at most 2^31 − 1 (pass 7's
  width at width 2^31 − 1). Nothing overflows. Astra's `geometry_ok`
  checks all fourteen extents at 2^31 − 1 × 2^31 − 1, and her expected
  values match my own computation. M5 shows the harness catches an off-by-one
  here.
- Interlace 0 gives pass 1 as the whole image with dx = dy = 1, and the
  other six passes stay zero from `Pass[7]:ps = []`, so every consumer
  skips them (§7).

## The row walk (`assemble`, 126-164)

- **Strides and bpp** (129-136): bits = channels × depth, bpp =
  ceil(bits / 8) (1 below 8 bits, as §6 asks), stride = 1 + ceil(w ×
  bits / 8). This is `filtered_size`'s per-row formula, in int64.
- **Previous row** (139-142): the first row of a pass gets the empty
  slice `filtered[pos...pos]`; later rows get the previous row's data
  bytes, `[pos − stride + 1, pos)`, which `unfilter` has already
  rewritten in place. That is §6's contract, and libspng's
  `prev_scanline` swap (3531-3533) does the same. M6 is caught.
- **Scatter positions** (144-145, 109): row j of a pass lands at y = y0 +
  j·dy, pixel k at x0 + k·dx. The int32 product j·dy stays below the
  image height. Offsets are int64.
- **Packed rows** (146-159): 256-sample blocks. A block of 256 samples
  at 1, 2 or 4 bits is 32, 64 or 128 whole bytes, so each block starts
  on a byte, as the comment says, and the last block takes the rest.
  `unpack` reads from the unfiltered row without writing it, so the next
  row's filter sees the packed bytes. M8 (a 519-wide image's second block
  at the wrong step) is caught.
- **Failure** is only `unfilter`'s BadFilter, relayed (122-124, 142), as
  §7 says. Astra's harness checks it on the first and last scanline.
- **Traps:** every index is bounded by the sizes §7 promises (filtered is
  `filtered_size` bytes, out is w·h·4) and by chunks_open's validation
  (palette n ≤ 256, n_alpha ≤ n). With those preconditions I found no
  trap path. The harness and probes ran without a trap.
- One observation, not a finding: `assemble` leaves `filtered` unfiltered
  in place. §7 only says it borrows `h` and frees nothing; the driver
  drops the buffer afterwards, so nothing depends on it.

## Findings

**F1. Divergence to record.** A greyscale tRNS key with bits set above
the bit depth. The Third Edition's tRNS section says: "If the image bit
depth is less than 16, the least significant bits are used. Encoders
should set the other bits to 0, and decoders must mask the other bits to
0 before the value is used." `png_chunks` masks at parse time (its NOTES
record that), and `png_rows.npk:79` compares the masked key, so the
decoder follows the spec. libspng 0.7.4's RGBA8 grey branch compares the
**unmasked** 16-bit key (`spng.c:3462`), so such a key never matches and
every pixel is opaque. Its truecolour path does mask (3920, 3935), so RGB
keys agree. The part is right under §7 ("the spec wins"), but the output
now differs from libspng, and §7 asks for that case in NOTES.md.
rows-NOTES.md doesn't mention it. The chunks NOTES record only the
parse-time difference, not what it does to decoded pixels. Astra's
harness can't see it, because `rows-cases.py:43` masks the key before
writing tRNS.

Probe, identical at -O0 and -O2:

```text
grey2_key_0x12ff:   part vs libspng=exit 4, vs spec=match  (libspng alpha 255,255,255,255; spec alpha 0,255,0,255)
grey4_key_0xfff5:   part vs libspng=exit 4, vs spec=match  (libspng alpha 255,255,255; spec alpha 0,255,0)
grey8_key_0x12ff:   part vs libspng=exit 4, vs spec=match  (libspng alpha 255,255,255; spec alpha 0,255,0)
rgb8_key_high_bits: part vs libspng=match, vs spec=match   (control: libspng masks RGB keys)
grey2_key_in_range: part vs libspng=match, vs spec=match   (control)
```

Suggested: a line in rows-NOTES.md, such as "A greyscale tRNS key with
bits set above the bit depth is masked (Third Edition, tRNS); libspng's
RGBA8 grey path (spng.c 3451, 3462) compares it unmasked and shows such
pixels opaque. This port follows the spec." A harness case could build
its expected bytes from libspng's with alpha set to 0 where the masked
key matches, as the probe does. Whether the line belongs in the rows or
the chunks NOTES is the manager's call; the difference shows in rows'
output.

**F2. Question (citation).** rows-NOTES.md links the opaque-black rule
to `https://www.w3.org/TR/png-3/#13Error-handling`. The REC source has no
element with that id, so the link would land at the top of the page. The
paragraph is in the decoders' "Error handling" section (id
`13Decoders.Errors`), and the phrase itself carries id `oor-index-black`:
"Displaying the pixel as opaque black is one common error recovery
tactic, and is now required by this specification." The section number
§13.1 is right if the rendered page leaves the subsection "Introduction"
unnumbered (it is marked `class="introductory"` in the source); I
couldn't check the rendered page. Suggested anchor: `#oor-index-black`.
The rule itself is confirmed. The PLTE section also says an out-of-range
value "is an error", and that is consistent with §7's "the only failure
is BadFilter", because the decoders' section makes black the required
recovery.

**F3. Question (citation).** rows-NOTES.md cites `spng_decode_scanline`
"(lines 3428–3506)" for 16-bit reduction. The function starts at 3289,
and the truecolour 16-bit load is at 3355-3364, outside the cited range.
The shift itself is at 3493-3499. "Lines 3355–3506" or "the shift at
3493–3499" would cover the claim exactly. The other citations land
exactly: `sample_to_target` 1712, `trns_row` 1786, `scale_row` 1863,
`expand_row` 1928, the packed indexed path 3380-3407, and palette setup
3880-3911.

## Compiler notes

Astra's note checks out at the pin. Her example, as written in
rows-NOTES.md, is refused:

```text
NITPICK-BORROW-015 borrow_example.npk:7:26: this write-capable access of `s[…]` conflicts with the view of `s[…]` at 7:40, live for the call it is an argument of -- a view's root is FROZEN while the view is live (D-325): ...
```

The same function with the literal ranges `s[1...2], s[0...1]` compiles
(exit 0). Both files and outputs are in `rows-review/probes/`.

The part's workaround (`RowPair`, 118-124) passes two slices of
`filtered` in one struct, and the pin accepts it. It is sound here: the
ranges are `[prev, pos)` and `[pos, row_end)` with prev ≤ pos ≤ row_end,
so they never overlap. That the checker refuses two disjoint dynamic
slices passed directly but accepts the same two inside a struct may be
worth a look by management, to see whether the struct route is checked
at all. I didn't probe that: it's memory-safety testing of the compiler,
which is outside what I do on this project.

## Files

In `shared/2026-12-05-png-rows-review/`:

- `rows.md`: this review.
- `rows-review/harness-run.out`: Astra's `check.sh` run.
- `rows-review/probes/build_check.sh`: builds `rows_check` and the
  libspng reference at one level, as `check.sh` does.
  `rows-review/probes/trns_key_probe.py` (F1): run as
  `python3 -I trns_key_probe.py <workshop root> <build dir>`, with
  libspng under `<root>/ref/libspng`. Its output is `trns_key_probe.out`.
- `rows-review/probes/borrow_example.npk`, `borrow_literal.npk` and
  their `.out` files: the compiler note.
- `rows-review/mutants/`: `mutants.py` (the eight changes),
  `run_mutants.sh` (`run_mutants.sh <workshop root> <scratch dir>`), and
  `results.txt`.
- `rows-review/seam-rerun.out`: the seam suite re-run.

Credit: By Duet (Anthropic).

