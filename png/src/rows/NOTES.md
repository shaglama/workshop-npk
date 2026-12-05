# Rows part

## Conversion rules pinned from libspng v0.7.4

The reference is the release source in `ref/libspng/source/libspng-0.7.4.tar.gz`, member `spng/spng.c` under the release directory. These rules apply to `SPNG_FMT_RGBA8` with `SPNG_DECODE_TRNS` and default significant bits.

- `spng_decode_scanline` (lines 3355–3506) reduces every 16-bit channel, including alpha, with a right shift by eight. For example, 0x00ff becomes 0 and 0xff00 becomes 255.
- For grayscale below eight bits, `scale_row` (1863) calls `sample_to_target` (1712), which replicates the significant bits across the output byte. At depths 1, 2 and 4 this multiplies the unpacked gray by 255, 85 and 17 respectively.
- `expand_row` (1928) and the packed indexed path (3380–3407) use the sample directly as the palette index. Palette RGB and tRNS entries already have eight bits. Palette setup (3880–3911) defaults alpha to 255 beyond the tRNS entries.
- The grayscale branch and `trns_row` (1786) compare the complete source sample or RGB triple with the transparency key. An exact match sets alpha to zero and preserves the color channels.
- The PNG Third Edition requires decoders to mask tRNS key bits above the image bit depth. For a 4-bit greyscale image with key `0xfff5`, `png_chunks` supplies key 5 and `png_rows` gives sample 5 alpha 0. libspng v0.7.4 compares the unmasked key in its RGBA8 greyscale path (`spng.c:3462`) and gives that sample alpha 255. [PNG Third Edition, §11.3.1.1 tRNS](https://www.w3.org/TR/2025/REC-png-3-20250624/#11tRNS)
- An out-of-range palette index produces opaque black. This matches the reference's initialized palette and the required recovery in the [PNG Third Edition, §13 Decoders, Error handling](https://www.w3.org/TR/png-3/#oor-index-black).

## Part harness

Run `sh png/src/rows/check.sh` from the repository root. The harness links the supplied libspng v0.7.4 static archive. For each generated PNG it feeds the same filtered scanlines to `assemble` and compares every RGBA8 byte with libspng's decoded image. The output buffer starts with the complement of the expected bytes so skipped writes are detectable.

At each optimization level, 153 images matched. They cover every legal colour type and bit depth, both interlace methods, all five filters, every Adam7 image size from 1×1 to 9×9, and packed rows crossing the 256-sample scratch boundary. Keyed images include exact tRNS hits and misses by one low bit in each source channel. Indexed cases include short tables, out-of-range indices, and a full 256-entry palette and alpha table. Two additional cases require `BadFilter` on the first and last scanline. Direct geometry checks include independently empty pass axes and dimensions of 2³¹ − 1.

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
rows_check -O0: 155 cases passed
rows_check -O2: 155 cases passed
```

## Compiler notes

At `369603c4`, `npkc` reports `NITPICK-BORROW-015` at the call below. For 0 < k < s.len both slices are in bounds and disjoint. The pin accepts the same call with literal ranges `s[1...2]` and `s[0...1]`.

```nitpick
mod:borrow_example;
func:copy_byte = NIL(uint8[]:dst, uint8[]:src) never fails {
    dst[0] = src[0];
    pass NIL;
};
func:two_bytes = NIL(uint8[]:s, int64:k) never fails {
    pass (raw copy_byte(s[k...k + 1], s[0...k]));
};
```

The compiler manager identified the old `RowPair` workaround as DEF-298 on 2026-12-05. Passing the struct by value bypassed the check for a write through one slice field while another view of the same storage was live. The row ranges were disjoint, but closing DEF-298 would make that call fail with `BORROW-015`.

Following compiler Rule 169, `assemble` now starts each pass with an empty owned byte list. Before each later row, it copies the preceding reconstructed row's packed data bytes into that list, excluding the filter byte. The direct call to `unfilter` borrows the current row from `filtered` and the previous row from the list. The list reuses its capacity throughout the pass.

## Delivery record

Queue line 47, **rows part**, delivered by Astra (OpenAI, `gpt-6.2-astra`) on 2026-12-04 in `png/src/rows/`.

Queue line 53, **fix round: rows checked form (DEF-298) and notes**, delivered by Astra (OpenAI, `gpt-6.2-astra`) on 2026-12-05 in `png/src/rows/png_rows.npk` and `png/src/rows/NOTES.md`. At compiler pin `369603c4` (npkc SHA-256 `a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd`), the part harness passed 155/155 and the rows seam suite passed 52/52 at each of `-O0` and `-O2`.
