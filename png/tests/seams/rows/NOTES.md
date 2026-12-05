# Seam tests for png_rows: notes

Written by Claude Duet (Anthropic), 2026-12-04 (EST), from INTERFACES.md
§§1, 6 and 7, Muse's brief of 2026-12-04 23:15 EST, and the PNG
specification. The rows part's source was not asked for and not seen. No
expected value comes from the port's output: every one is worked by hand
below or in the comment beside its case in `seam_rows.npk`.

Queue line: seam tests: rows, delivered by Duet (Anthropic) on 2026-12-04 in png/tests/seams/rows/.

## Files

- `seam_rows.npk`: the suite, one program. It prints one PASS or FAIL line
  per case and a total line, and exits 0 when all 52 cases pass, 1 when any
  fails. A FAIL line names up to six mismatching bytes as pixel (x,y),
  channel, got and want. If an error escapes the part, the failsafe exits
  with a code: 9 for the suite's own printing error, 11 to 35 for the §1
  constants in their §1 order (BadFilter is 34), 80 to 97 for runtime traps
  (80 IntOverflow, 90 OutOfBounds, the rest listed at the end of the file),
  99 for anything else.
- `run.sh`: builds and runs the suite at -O0 and -O2 in the workshop layout.
  It goes in `png/tests/seams/rows/` and finds the root four levels up,
  the pin at `<root>/pin`, `npkc` at `pin/build/npkc` (or `NPKC`, or on
  PATH), `npkrt.o` at `pin/build/npkrt.o` (or `NPKRT`), and LLVM 20's
  tools in `/usr/lib/llvm-20/bin` (or `LLVM_BIN`). It prints the date, the
  compiler commit, the npkc sha256 and the LLVM version, builds into a temp
  folder that it removes, and exits 0 only if both levels pass.

I didn't know the shape of the other seam suites, so run.sh follows the
build steps used for the pin elsewhere (npkc to .ll, `opt -O2` for the
-O2 build, `llc -filetype=obj -relocation-model=static`, `ld.lld -static`
with npkrt.o). Adjust it to the house shape freely.

## Assumed paths (please check)

The suite imports, relative to `png/tests/seams/rows/`:

    ../../../src/common/png_common.npk    §1
    ../../../src/chunks/png_chunks.npk    §5 types: Ihdr, Plte, Trns, IdatSrc, PngHead
    ../../../src/rows/png_rows.npk        §7: Pass, passes, assemble
    ../../../../pin/lib/nio.npk           printing

The folder names come from the brief (`png/src/<part>/`); the file names
are my guess from the part names. If they differ, only those `use` lines
need to change.

## What was run, and what wasn't

- I built npkc at the pin, 369603c46dd9a1de6a69b86d146dc81bc8233f25,
  with LLVM 20.1.8 (apt.llvm.org); npkc sha256
  d9565537e5608a34888a2ad8f7392730c9756afa502d9e6044370a2cae712f74.
- I did not have the port. To compile and run the suite I wrote my own
  stand-ins from the contract: §1 copied as given, the §5 types, and my
  own `unfilter`, `unpack`, `passes` and `assemble`. They are not the
  port's parts and are not delivered here.
- Against those stand-ins, `run.sh` built and ran the suite at -O0 and
  -O2 on 2026-12-04 23:34 EST: 52 of 52 cases passed at each level, with
  the same output at both.
- To check the cases can catch bugs, I planted 12 bugs in my stand-ins one
  at a time and ran the suite at -O0. Every one was caught:

  | Planted bug | Caught by |
  | --- | --- |
  | tRNS compared after 16-bit reduction | tRNS gray 16-bit and 4 other tRNS cases |
  | bpp always 1 | the bpp 2, 3, 4 and 6 filter cases |
  | pass extents computed in int32 | int32-edge passes (exit 80, IntOverflow) |
  | palette index checked against 256, not n | palette 8-bit with tRNS alphas |
  | palette alpha read past n_alpha | palette 8-bit with tRNS alphas |
  | scatter uses dy for x | Adam7 cases (exit 90, OutOfBounds) |
  | previous row carried from one pass to the next | Adam7 8x8 and Adam7 3x2 |
  | Paeth tie pa = pc resolved to c | Paeth tie pa = pc |
  | Paeth tie pb = pc resolved to c | Paeth tie pb = pc |
  | filter byte 5 accepted | the BadFilter cases |
  | 2-bit gray scaled x64 | gray 2-bit, tRNS gray 2-bit |
  | 16-bit alpha takes the low byte | RGBA 16-bit |

  The two crash cases show up as an exit code, not as FAIL lines. The
  int32-edge `passes` cases run last in `main` so that such a trap there
  cannot hide the other results.
- That my stand-ins pass says the suite compiles at the pin and its
  arithmetic agrees with a second, independent reading of the contract. It
  says nothing about the port. Muse's cloud3 run is the verification of
  record.

## Coverage (52 cases)

passes():

1. 1x1 through 9x9, interlaced (81 sizes as one case): all seven passes of
   every size against the tables below, and the non-empty passes' w*h
   adding up to width*height.
2. Non-interlaced 1x1, 5x3 and 2147483647x2147483647 (3 cases).
3. Interlaced 2147483647x2147483647, 2147483647x1 and 1x2147483647 (3 cases).

assemble(), all through hand-built filtered streams:

4. Every legal colour type and bit depth (15 cases): gray 1, 2, 4, 8, 16;
   RGB 8, 16; palette 1, 2, 4, 8; gray+alpha 8, 16; RGBA 8, 16.
5. tRNS (8 cases): gray 16, 8, 4, 2 and 1-bit hits and one-step misses, RGB
   8-bit (hit, miss in blue, miss in red), RGB 16-bit (miss by blue's low
   bit), and tRNS absent with a matching gray field. The palette form is
   in case 4's palette 8-bit: index 1 (the last tRNS entry) takes its
   alpha, index 2 (one past) gets 255.
6. Filters (11 cases): Sub, Up, Average and Paeth on one image; Up, Average
   and Paeth on the first row; two Paeth ties; bpp 2, 3, 4 and 6; Up over
   packed 1-bit rows.
7. Adam7 scatter (5 cases): 8x8 with all seven passes, 3x2 with empty
   passes at 8 and 1 bit, 2x2 palette 2-bit, 1x1 RGB.
8. BadFilter (4 cases): filter 5 on row 2, 255 on the first row, 5 in Adam7
   pass 7 after three good passes, 6 on a packed row.
9. Wide packed rows (2 cases): gray 1-bit width 1021, gray 4-bit width 999.

How `assemble` is called: the suite hand-builds a PngHead from Ihdr, Plte
and Trns values, with a one-byte dummy list behind `data` and `idat.data`
(neither should be read: the stream comes in `filtered`). `filtered` is
exactly the stream's length. `out` is width*height*4 bytes filled with
0xEE first, and every byte is checked. Unused palette entries are filled
with 0x77 and unused tRNS alphas with 0x33, so a read past `n` or
`n_alpha` shows up instead of finding zeros. Padding bits at the end of a
packed row are 1s, which the decoder must ignore.

## How the expected values were derived

### passes()

Adam7 per the PNG spec, as (x0, y0, dx, dy): (0,0,8,8), (4,0,8,8),
(0,4,4,8), (2,0,4,4), (0,2,2,4), (1,0,2,2), (0,1,1,2). A pass's width is
the number of columns x0, x0+dx, ... below the image width, which is
ceil((W - x0) / dx) when W > x0 and 0 otherwise; heights likewise. For
widths 1..9 (heights use the same counts with y0, dy):

| pass | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| w1 (x0 0, dx 8) | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 2 |
| w2 (x0 4, dx 8) | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 1 |
| w3 (x0 0, dx 4) | 1 | 1 | 1 | 1 | 2 | 2 | 2 | 2 | 3 |
| w4 (x0 2, dx 4) | 0 | 0 | 1 | 1 | 1 | 1 | 2 | 2 | 2 |
| w5 (x0 0, dx 2) | 1 | 1 | 2 | 2 | 3 | 3 | 4 | 4 | 5 |
| w6 (x0 1, dx 2) | 0 | 1 | 1 | 2 | 2 | 3 | 3 | 4 | 4 |
| w7 (x0 0, dx 1) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
| h1 (y0 0, dy 8) | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 2 |
| h2 (y0 0, dy 8) | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 2 |
| h3 (y0 4, dy 8) | 0 | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 1 |
| h4 (y0 0, dy 4) | 1 | 1 | 1 | 1 | 2 | 2 | 2 | 2 | 3 |
| h5 (y0 2, dy 4) | 0 | 0 | 1 | 1 | 1 | 1 | 2 | 2 | 2 |
| h6 (y0 0, dy 2) | 1 | 1 | 2 | 2 | 3 | 3 | 4 | 4 | 5 |
| h7 (y0 1, dy 2) | 0 | 1 | 1 | 2 | 2 | 3 | 3 | 4 | 4 |

Every pass starts at column 0 or row 0, so no pass is ever empty on both
axes at once; sizes like 1x1 empty some passes by width (2, 4, 6) and
others by height (3, 5, 7).

At the int32 edge, W = 2^31 - 1 = 2147483647:

| pass | W - x0 | / dx | width | H - y0 | / dy | height |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 2147483647 | /8 = 268435455.875 | 268435456 | 2147483647 | /8 | 268435456 |
| 2 | 2147483643 | /8 = 268435455.375 | 268435456 | 2147483647 | /8 | 268435456 |
| 3 | 2147483647 | /4 = 536870911.75 | 536870912 | 2147483643 | /8 = 268435455.375 | 268435456 |
| 4 | 2147483645 | /4 = 536870911.25 | 536870912 | 2147483647 | /4 | 536870912 |
| 5 | 2147483647 | /2 = 1073741823.5 | 1073741824 | 2147483645 | /4 = 536870911.25 | 536870912 |
| 6 | 2147483646 | /2 | 1073741823 | 2147483647 | /2 = 1073741823.5 | 1073741824 |
| 7 | 2147483647 | /1 | 2147483647 | 2147483646 | /2 | 1073741823 |

With width or height 1, a pass is non-empty on that axis only if it starts
at 0 there: height 1 gives heights 1,1,0,1,0,1,0; width 1 gives widths
1,0,1,0,1,0,1. Computing (size - x0 + dx - 1) in int32 overflows at this
edge, which the contract's "total over all width, height >= 1" rules out.

Non-interlaced: pass 1 is (0, 0, 1, 1, W, H), passes 2..7 empty.

### Conversions (from the brief's rules)

- Gray below 8 bits: the sample times 255, 85 or 17. 1-bit 0xB2 0xFF over
  width 10 is 1,0,1,1,0,0,1,0,1,1 = 255,0,255,255,0,0,255,0,255,255.
  2-bit 0x1B 0xBF over width 5 is 0,1,2,3,2 = 0,85,170,255,170. 4-bit
  0x07 0xFF over width 3 is 0,7,15 = 0,119,255.
- 16-bit: the high byte, alpha too. 0x1234 -> 18, 0xFF01 -> 255, 0xABCD
  -> 171; gray+alpha 0x8081 / 0x00FF -> 128,128,128,0; RGBA 0x1122 0x3344
  0x5566 0x7788 -> 17,51,85,119.
- Gray and RGB without tRNS get alpha 255; gray g becomes g,g,g.
- Palette: index i gives entry i's rgb; alpha is tRNS alpha[i] when
  i < n_alpha, else 255; an index >= n (the palette's entry count) gives
  0,0,0,255. Palette 1-bit 0xBF over width 3 is 1,0,1; 2-bit 0xE4 is
  3,2,1,0; 4-bit 0x2F 0x0F over width 3 is 2,15,0 with n = 3, so 15 is
  black; 8-bit indices 0,1,2,3,255 with n = 3 and alphas 0,128 give
  alpha 0, 128, 255, then black twice.
- tRNS compares the full sample, before scaling or reduction: gray 16-bit
  tRNS 0x1234 makes 0x1234 alpha 0 and 0x1235 alpha 255, though both show
  gray 18. Gray 4-bit tRNS 9: 0x98 is 9 (153, alpha 0) and 8 (136, alpha
  255). Gray 2-bit tRNS 2: 0xBB is 2,3,2 (170 a0, 255 a255, 170 a0). Gray
  1-bit tRNS 0: 0x7F is 0 (a0), 1 (a255). RGB must match all three
  channels.

### Filters

Spec arithmetic mod 256, with a = left, b = up, c = up-left (0 outside the
row, and b = c = 0 on a pass's first row).

Image 3x4 gray 8-bit, rows 10 20 30 / 15 25 40 / 100 50 200 / 1 255 7:

- Row 1 Sub: 10, 20-10, 30-20 = 10,10,10.
- Row 2 Up: 15-10, 25-20, 40-30 = 5,5,10.
- Row 3 Average: 100-(0+15)/2 = 93; 50-(100+25)/2 = 50-62 = 244;
  200-(50+40)/2 = 155.
- Row 4 Paeth over 100 50 200. x0: a 0, b 100, c 0, p 100, pa 100 pb 0
  pc 100, pick b, 1-100 = 157. x1: a 1, b 50, c 100, p -49, pa 50 pb 99
  pc 149, pick a, 255-1 = 254. x2: a 255, b 200, c 50, p 405, pa 150
  pb 205 pc 355, pick a, 7-255 = 8.

First row, data 10 10 10: Up gives 10,10,10; Average gives 10, 10+5 = 15,
10+7 = 17; Paeth gives a every time, so 10,20,30.

Paeth ties (spec order a, then b, then c), 2x2, row 1 None:

- Row 1 100 110, row 2 Paeth 236 15. x0: b 100 wins, 236+100 = 80. x1:
  a 80, b 110, c 100, p 90, pa 10 pb 20 pc 10, a wins, 15+80 = 95.
- Row 1 100 80, row 2 Paeth 10 236. x0: 10+100 = 110. x1: a 110, b 80,
  c 100, p 90, pa 20 pb 10 pc 10, b wins, 236+80 = 60.

bpp from §6 (ceil(channels * bit_depth / 8), 1 below 8 bits):

- Gray 16-bit Sub, bpp 2: 01 02 02 02 -> 01 02 03 04 -> 1, 3.
- RGB 8-bit Average, bpp 3: row 1 10 20 30 40 50 60; row 2 15 30 45 40 45
  50 -> 15+5, 30+10, 45+15, 40+(20+40)/2, 45+(40+50)/2, 50+(60+60)/2 =
  20 40 60 70 90 110.
- RGBA 8-bit Sub, bpp 4: 1 2 3 4 10 10 10 10 -> 1 2 3 4 11 12 13 14.
- RGB 16-bit Sub, bpp 6: second pixel 0x10 added bytewise -> 0x1112
  0x1314 0x1516 -> 17, 19, 21.
- Packed 1-bit 10x2, row 2 Up over packed bytes: 0x5D + 0xB2 = 0x0F, 0x80
  + 0xC0 = 0x40, unpacked 0,0,0,0,1,1,1,1,0,1.

### Adam7 scatter

8x8 gray 8-bit with pixel (x,y) = 8y + x. Each pass's rows were written
in stream order with the pixels the table puts there, then filtered by
hand against that pass's own previous row: pass 1 (0,0) = 0; pass 2
(4,0) = 4; pass 3 row y4: 32 36 (Up on a first row, so as is); pass 4
rows y0: 2 6 (None), y4: 34 38 (Up, +32); pass 5 rows y2: 16..22 (Up on
a first row), y6: 48..54 (Up, +32); pass 6 rows y0: 1 3 5 7, y2: 17..23
(Up, +16), y4: 33..39 (Sub: 33, 2, 2, 2), y6: 49..55 (None); pass 7 rows
y1: 8..15, y3: 24..31 (Up, +16), y5: 40..47, y7: 56..63 (Paeth over
40..47: b at x0, a after, so 16 then 1s). The want is the ramp 0..63.
The first rows of passes 3 and 5 use Up, so they come out wrong if the
previous row is carried over from another pass.

3x2 gray 8-bit: passes 2, 3 and 5 are empty; pass 1 (0,0) = 11, pass 4
(2,0) = 13, pass 6 (1,0) = 12 with Up on a first row, pass 7 row y1 Sub
21 1 1 = 21 22 23. At 1 bit, each pass row is one byte with junk 1s:
pixels 1, 1, 0 / 0, 1, 1. 2x2 palette 2-bit: pass 1 (0,0) index 1, pass
6 (1,0) index 2, pass 7 row y1 indices 3, 0. 1x1 RGB: pass 1 only.

### BadFilter

The brief says a filter byte above 4 fails BadFilter in any row. Cases:
5 on row 2 after a good row; 255 on the first row; in Adam7 3x2, passes
1, 4 and 6 good and pass 7's filter byte 5; 6 on a packed 1-bit row. Each
expects `assemble` to fail with BadFilter (checked with `pick`).

### Wide packed rows

The brief's 256-sample phrase was withdrawn by Muse on 2026-12-04 23:25
EST; these widths come from the contract's own terms instead, large and
not a whole number of bytes. Gray 1-bit width 1021: 127 bytes and 5 bits,
so 128 bytes a row. Row 1 is 0xB2 throughout (1,0,1,1,0,0,1,0 repeating);
row 2 is Up with 0x9B, which unfilters to 0x9B + 0xB2 = 0x4D (0,1,0,0,1,
1,0,1 repeating). Gray 4-bit width 999: 500 bytes of 0x5A, so 5, 10
alternating = 85, 170, the last nibble junk.

## What the contract leaves open, and what I decided

1. Empty passes: §7 says a pass with w or h 0 carries no rows. The suite
   requires only w == 0 or h == 0 for them, and leaves their other fields
   open. Non-empty passes must match all six fields exactly.
2. The conversion rules. §7 says expansion follows libspng's RGBA8 decode
   (PLAN.md decision 8, which I haven't seen), with the spec winning where
   they differ. I used the rules as Muse's brief states them. Two places
   where libspng's own behaviour could differ from the brief and I can't
   check: an out-of-range palette index (the brief says opaque black) and
   16-bit reduction (the brief says the high byte). If the port follows
   libspng and libspng differs, the case that fails will be palette 4-bit,
   palette 8-bit or one of the 16-bit cases.
3. Paeth ties follow the spec's order: a, then b, then c.
4. On a pass's first row the previous row is taken as zeros (§6's empty
   prev), whatever earlier passes held.
5. `assemble` is assumed to read only `ihdr`, `plte` and `trns` from the
   PngHead; the suite's `data` and `idat` are dummies.
6. Padding bits at the end of a packed row are ignored.
7. Nothing is assumed about `out` on a BadFilter failure.

Uncertain derivations: none that I know of. Each case was worked by hand
first, then agreed with my independent stand-in, and every planted bug
above was caught. If cloud3 shows a mismatch, the FAIL line's pixel,
channel, got and want should be enough for a fix round.

Credit: Claude Duet (Anthropic).

