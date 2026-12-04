# Source study: puff 2.3 and libspng v0.7.4 (decode path)

Prepared for the PNG + Inflate port planning (PLAN.md / INTERFACES.md input).
All line numbers refer to the copies saved under
`~/workspace/png-planning/originals/`. Facts are from the sources as
fetched; where a claim is an inference it is marked as such.

## 0. What was fetched

| Source | Origin | Local copy | Bytes | Lines (`wc -l`) |
|---|---|---|---|---|
| puff.c | github.com/madler/zlib, branch `develop`, `contrib/puff/puff.c` | `originals/puff/puff.c` | 37,891 | 840 |
| puff.h | same repo/branch, `contrib/puff/puff.h` | `originals/puff/puff.h` | 1,415 | 35 |
| libspng v0.7.4 archive | github.com/randy408/libspng, tag `v0.7.4` (`archive/refs/tags/v0.7.4.tar.gz`, 159,230 bytes) | `originals/libspng/libspng-0.7.4.tar.gz`, extracted tree kept alongside | — | — |
| spng.c | from the archive, `spng/spng.c` | `originals/libspng/spng.c` | 199,677 | 6,980 |
| spng.h | from the archive, `spng/spng.h` | `originals/libspng/spng.h` | 13,338 | 537 |

Versions as stated in the files themselves:

- puff: "version 2.3, 21 Jan 2013" (puff.c:5, puff.h:3).
- libspng: `SPNG_VERSION_MAJOR 0`, `SPNG_VERSION_MINOR 7`,
  `SPNG_VERSION_PATCH 4` (spng.h:29-31).

Licence headers present:

- puff.h:2-23 — zlib-style licence, "Copyright (C) 2002-2013 Mark
  Adler". puff.c:2-4 carries the copyright and defers to puff.h for
  conditions.
- spng.c:1 — SPDX line: `(BSD-2-Clause AND libpng-2.0)`.
  spng.h:1 — SPDX line: `BSD-2-Clause`. The archive's `LICENSE` file
  is the BSD 2-Clause text, "Copyright (c) 2018-2023, Randy
  <randy408@protonmail.com>".

Note on scope inside spng.c: the file is one translation unit
containing decoder, encoder, and public getters/setters. Of its
6,980 lines, the encoder occupies roughly lines 4020-4878 plus the
filter (forward) code at 1543-1711, and the SIMD/scalar defilter
specialisations occupy roughly 6212-6980. The decode path proper is
the subject of §2.

---

## 1. puff 2.3 — raw DEFLATE (RFC 1951) only

puff decodes a raw deflate stream. It knows nothing about the zlib
wrapper (RFC 1950), Adler-32, PNG, or CRCs (see §1.6).

### 1.1 Function inventory

All functions except `puff()` are `static` (`#define local static`,
puff.c:85). Line numbers are definition lines.

| Function | Line | Lines (span) | Purpose |
|---|---|---|---|
| `bits` | puff.c:126 | 126-162 | Pull `need` bits LSB-first from the input; longjmps on end of input. |
| `stored` | puff.c:164 | 164-201 | Process a stored (uncompressed) block: align to byte, check LEN vs NLEN, copy. |
| `decode` (SLOW variant, `#ifdef SLOW`) | puff.c:235 | 235-256 | Decode one Huffman symbol bit-by-bit (reference version). |
| `decode` (fast variant, compiled by default) | puff.c:263 | 263-301 | Same contract; works on a local copy of the bit buffer. Also longjmps on end of input. |
| `construct` | puff.c:340 | 340-386 | Build decode tables (count/symbol) from a list of code lengths; classifies the code as complete / over-subscribed / incomplete. |
| `codes` | puff.c:436 | 436-508 | Decode literal/length + distance symbols until end-of-block; emits literals and back-reference copies. Holds the `lens[]`/`lext[]`/`dists[]`/`dext[]` base+extra-bits tables (puff.c:442-456). |
| `fixed` | puff.c:536 | 536-578 | Build the fixed Huffman tables (once, in statics) and run `codes`. |
| `dynamic` | puff.c:665 | 665-757 | Parse a dynamic block header (HLIT/HDIST/HCLEN, code-length code, run-length-coded lengths), build both tables, run `codes`. |
| `puff` | puff.c:793 | 793-840 | Entry point: initialise state, `setjmp`, loop over blocks dispatching on BTYPE to `stored`/`fixed`/`dynamic`. |

There is no recursion and no function pointer anywhere in puff.c.

### 1.2 State struct

`struct state` (puff.c:98-112) is stack-allocated inside `puff()`
(puff.c:798) and passed by pointer to everything:

- Output: `unsigned char *out` (NIL = size-counting scan mode),
  `unsigned long outlen` (space available), `unsigned long outcnt`
  (bytes written).
- Input: `const unsigned char *in`, `unsigned long inlen`,
  `unsigned long incnt` (bytes consumed).
- Bit reader: `int bitbuf`, `int bitcnt`.
- `jmp_buf env` — the landing pad for out-of-input longjmps from
  `bits()` and `decode()`.

Huffman tables are a separate `struct huffman` (puff.c:206-209): two
`short *` pointers, `count` and `symbol`, pointing at caller-provided
arrays. In `dynamic()` those arrays are stack arrays
(`lencnt[MAXBITS+1]`, `lensym[MAXLCODES]`, etc., puff.c:670-672); in
`fixed()` they are function-local statics (puff.c:539-542, see §3).

Format-fixed maxima (puff.c:91-95): `MAXBITS 15`, `MAXLCODES 286`,
`MAXDCODES 30`, `MAXCODES 316`, `FIXLCODES 288`. puff allocates no
heap memory at all; the header comment (puff.c:19-21) states all
dynamic memory is stack, under 2 KB.

### 1.3 How input bits are read

`bits(s, need)` (puff.c:126-148):

- Bits are consumed least-significant-bit first within each byte
  (format note, puff.c:118-124).
- It accumulates into a local `long val` seeded from `s->bitbuf`,
  appending whole input bytes at `<< s->bitcnt` until
  `bitcnt >= need`, then returns the low `need` bits and keeps the
  remainder in `bitbuf`.
- Invariant after return: 0-7 bits remain in the buffer.
- End of input is not a return value: if `incnt == inlen` while more
  bits are needed it executes `longjmp(s->env, 1)` (puff.c:134).
  The fast `decode()` does the same at puff.c:299. `puff()` catches
  this with `setjmp` (puff.c:815) and reports error 2.
- `stored()` is the exception: it bypasses the bit reader, checks
  bounds with ordinary returns (puff.c:178, 190).

`need` is small in practice: header fields ≤ 5 bits, extra bits
≤ 13 (distance extra, puff.c:453-456), code-length fields ≤ 7; the
comment at puff.c:128 notes the accumulator uses up to 20 bits.

### 1.4 Huffman table representation

Canonical Huffman codes, represented exactly as `struct huffman`:

- `count[len]` for `len` in 1..15 = number of symbols whose code has
  that length. `count[0]` is repurposed as the number of symbols
  *not* in the code (puff.c:326-329) and is used by `dynamic()` to
  recognise the one permitted incomplete-code case.
- `symbol[]` = the symbols sorted by code length, ties in symbol
  order — i.e. canonical order.

`construct(h, length, n)` (puff.c:340-386) builds both arrays from a
per-symbol length list. Return value: 0 = complete code; negative =
over-subscribed (the actual value is the negative "codes left"
balance, not a fixed code); positive = incomplete (value = number of
unused codes of the longest length). An all-zero length list returns
0 with `count[0] == n` (an empty code; `decode` will then fail on
any input).

`decode(s, h)` walks the code one bit at a time, tracking
`first`/`index`/`count` per length (puff.c:235-256 reference
version). If no length ≤ 15 matches it returns -10 (puff.c:255,
300). Because lengths are validated ≤ 15 by construction of the
length arrays, `construct` itself does not re-check its precondition
(puff.c:331-333 states this assumption explicitly).

### 1.5 Error-code scheme

`puff()` returns an `int`; the authoritative list is the comment at
puff.c:768-782, confirmed against the code:

| Code | Meaning | Raised at |
|---|---|---|
| 2 | Input did not terminate / ran out of input | longjmp landing (puff.c:815-816); also returned directly by `stored` (puff.c:179, 191) |
| 1 | Output space exhausted before inflate completed | `stored` puff.c:195; `codes` puff.c:470, 491 |
| 0 | Success | — |
| -1 | Invalid block type (BTYPE == 3) | puff.c:830 |
| -2 | Stored block LEN did not match one's complement NLEN | puff.c:186 |
| -3 | Dynamic block: too many length or distance codes (HLIT+257 > 286 or HDIST+1 > 30) | puff.c:687 |
| -4 | Dynamic block: code-length code incomplete (or over-subscribed) | puff.c:698 |
| -5 | Dynamic block: repeat (16) with no preceding length | puff.c:712 |
| -6 | Dynamic block: repeat count exceeds total lengths to read | puff.c:720 |
| -7 | Dynamic block: invalid literal/length code lengths (over-subscribed, or incomplete beyond the single-length-1 allowance) | puff.c:733 |
| -8 | Dynamic block: invalid distance code lengths (same rule) | puff.c:739 |
| -9 | Dynamic block: missing end-of-block code (lengths[256] == 0) | puff.c:726 |
| -10 | Invalid literal/length or distance code in fixed or dynamic block | `decode` puff.c:255/300; also `codes` puff.c:477 for fixed-code symbols 286/287 |
| -11 | Distance too far back (exceeds bytes output so far) | puff.c:486 |

Conventions a port must preserve or consciously change:

- Sign split: negative = the data is invalid; positive (1, 2) = the
  caller provided too little input or output space, i.e. retryable
  in puff's model.
- On error ≤ 0, `puff()` writes back `*destlen = outcnt` and
  `*sourcelen = incnt` (puff.c:836-839) — on negative errors this is
  documented as a deflater-debugging aid (puff.c:762-767). On
  positive errors the lengths are deliberately *not* updated.
- `construct()`'s raw return (negative balance / positive leftover)
  is internal; `dynamic()` maps it onto -4/-7/-8 as above.

### 1.6 What puff does NOT contain — the zlib wrapper a port must add

puff consumes a raw RFC 1951 stream starting at a bit boundary. A
PNG IDAT payload is an RFC 1950 zlib stream, so the port must add,
around puff's equivalent:

1. **Zlib header (2 bytes, CMF/FLG)**: check CM (low nibble of CMF)
   == 8; check `(CMF*256 + FLG) % 31 == 0`; reject FDICT (FLG bit 5)
   — PNG forbids preset dictionaries. puff has no header handling at
   all. (libspng only peeks at these two bytes to guess a
   compression level, spng.c:3648-3664, and leaves validation to
   zlib's inflate; see §2.8.)
2. **Adler-32 trailer (4 bytes, big-endian)**: Adler-32 of the
   *decompressed* bytes, checked after the final deflate block.
   puff never computes it. A port must accumulate it over the output
   (mod 65521; the standard 5552-byte NMAX chunking avoids 32-bit
   overflow if done naively — an implementation note, not in either
   source).
3. **Byte-stream assembly**: the zlib stream is split arbitrarily
   across IDAT chunks; the inflate part must be fed from a source
   that hides chunk boundaries (libspng does this with
   `read_idat_bytes`, §2.4).
4. Optionally, trailing-data policy: bytes after the Adler-32 inside
   the last IDAT, and deflate streams that end before IDAT does.
   puff reports consumed input via `*sourcelen`, which is the hook a
   wrapper would use.

---

## 2. libspng v0.7.4 — decode path

libspng delegates compression to zlib (`#include <zlib.h>`,
spng.c:21; miniz is an alternative build-time backend,
spng.c:18-19). CRC-32 is also zlib's `crc32()` (e.g. spng.c:896,
1088-1089, 2288-2289). There is no second inflate implementation to
study: **the inflate call point is zlib's `inflate()`**, driven from
`read_scanline_bytes` (spng.c:1403) for image data and from
`spng__inflate_stream` (spng.c:1280) for iCCP/zTXt/iTXt payloads.

### 2.1 Decode pipeline, in order

Entry point for whole-image decode: `spng_decode_image`
(spng.c:3618). Progressive decode uses the same machinery via
`spng_decode_chunks` (spng.c:3608) + repeated
`spng_decode_scanline`/`spng_decode_row` (spng.c:3289, 3551).

1. **Signature + IHDR** — `read_chunks(ctx, 0)` (spng.c:3104) calls
   `read_ihdr` (spng.c:2265), which reads the first 29 bytes in one
   go (signature 8 + IHDR length/type/data), checks the 8-byte
   signature by `memcmp` against `spng_signature` (spng.c:373,
   check at 2280; mismatch → `SPNG_ESIGNATURE`), requires length 13
   and type `IHDR` (spng.c:2286-2287), seeds the running CRC over
   type+data (spng.c:2288-2289), parses the five IHDR fields
   (spng.c:2291-2296), validates them with `check_ihdr`
   (spng.c:2030: nonzero width/height, user limits, bit-depth vs
   colour-type table, compression/filter method 0, interlace ≤ 1),
   derives `bytes_per_pixel`, and calls `calculate_subimages`
   (spng.c:585) to precompute all 7 Adam7 pass geometries.
2. **Chunk loop (pre-IDAT)** — `read_chunks` loops
   `read_non_idat_chunks` (spng.c:2358) until the first IDAT.
   Each iteration: `read_header` (spng.c:1052) first verifies the
   *previous* chunk's CRC (`read_and_check_crc`, spng.c:1021) and
   then reads the next 8-byte chunk header (length + type),
   rejecting `length > INT32_MAX` (spng.c:1092 area;
   `SPNG_ECHUNK_STDLEN`). Chunk bodies for "small" chunks are staged
   whole in memory; others are streamed or discarded (see §2.5).
3. **CRC** — CRC is accumulated incrementally over type+data as
   bytes are read (`read_chunk_bytes`, spng.c:1109;
   `read_chunk_bytes2`, spng.c:1140) into `ctx->cur_actual_crc`, and
   compared when the next header is read (`read_and_check_crc`,
   spng.c:1021-1050). Policy on mismatch: critical chunk →
   `SPNG_ECHUNK_CRC` unless action is CRC_USE; ancillary → per
   `crc_action_ancillary`, whose default is `SPNG_CRC_DISCARD`
   (chunk silently dropped, decode continues). Defaults are set in
   `spng_ctx_new2` (spng.c:4915-4916 region: critical =
   `SPNG_CRC_ERROR`, ancillary = `SPNG_CRC_DISCARD`). IDAT chunk
   CRCs go through exactly the same mechanism — an IDAT's CRC is
   verified when the header *after* it is read.
4. **PLTE / tRNS** — parsed inside `read_non_idat_chunks`:
   PLTE at spng.c:2421-2440 (length must be a multiple of 3;
   `n_entries = length/3`; entries copied into the fixed
   `ctx->plte.entries[256]`; ordering rules enforced, e.g. PLTE
   after tRNS/hIST/bKGD → `SPNG_ECHUNK_POS`). tRNS is parsed into
   the fixed `struct spng_trns` (spng.h:247-257: gray/red/green/blue
   uint16s plus `type3_alpha[256]`). For colour type 3 without a
   PLTE, hitting IDAT returns `SPNG_ENOPLTE` (spng.c:2388 region).
5. **IDAT accumulation** — libspng does **not** accumulate IDAT into
   one buffer. The first `read_idat_bytes` call (spng.c:1359) is
   made by `spng_decode_image` (spng.c:3648) to peek at the zlib
   header; thereafter `read_scanline_bytes` (spng.c:1389) pulls
   more IDAT bytes on demand: whenever zlib reports `Z_BUF_ERROR`
   (needs input), `read_idat_bytes` advances to the next IDAT chunk
   if the current one is exhausted (spng.c:1368-1375) and stages its
   bytes in the internal buffer (`ctx->data`). Non-IDAT chunk where
   IDAT data is expected → `SPNG_EIDAT_TOO_SHORT`.
6. **Inflate call point** — `spng__inflate_init` (spng.c:1182) runs
   `inflateInit2(&ctx->zstream, window_bits)` with
   `window_bits = 15` by default (spng.c:4921 region), and enables
   zlib's Adler-32 checking unless the context was created with
   `SPNG_CTX_IGNORE_ADLER32` (then `inflateValidate` is used to turn
   it off, spng.c:1192-1212). The actual image-data `inflate()` call
   is spng.c:1403 inside `read_scanline_bytes`, looped until the
   requested scanline byte count is produced; `Z_STREAM_END` with
   output space remaining → `SPNG_EIDAT_TOO_SHORT`; other zlib
   errors → `SPNG_EIDAT_STREAM`.
7. **Unfiltering** — `read_scanline` (spng.c:3216) reads one
   scanline's worth of inflated bytes (filter byte handled by a
   one-byte lookahead scheme, spng.c:3226-3242 and the comment at
   3988-3992), byte-swaps 16-bit samples to host order
   (`u16_row_to_host`, spng.c:3248) unless the format is
   `SPNG_FMT_RAW`, then calls `defilter_scanline`
   (spng.c:1452-1542) with the previous scanline and
   `bytes_per_pixel`. `paeth` is at spng.c:1425. Filter type > 4 →
   `SPNG_EFILTER` (spng.c:3240, 3995).
8. **Interlace / Adam7** — geometry for all 7 passes is precomputed
   by `calculate_subimages` (spng.c:585-630) using the
   `adam7_x/y_start/delta` tables (spng.c:369-372). Pass/row
   progression is `update_row_info` (spng.c:3257-3288): empty
   passes are skipped; for interlaced images `row_num` is mapped
   back to the full-image row. Whole rows are assembled by
   `spng_decode_row` (spng.c:3551): non-interlaced (or pass 6) it
   forwards to `spng_decode_scanline`; otherwise it decodes a pass
   scanline into `ctx->row` and scatters pixels into the output row
   at `adam7_x_start + k*adam7_x_delta` offsets (spng.c:3562-3603
   region; the per-pixel `memcpy` scatter is at ~spng.c:3602).
9. **Output format conversion** — `spng_decode_scanline`
   (spng.c:3289-3550) converts one defiltered pass scanline to the
   requested format: `unpack_scanline` (spng.c:1983) for sub-8-bit
   unpacking, `expand_row` (spng.c:1928) for palette/gray/alpha
   expansion into RGBA, plus optional `trns_row` (spng.c:1786),
   `scale_row` (spng.c:1863) / `sample_to_target` (spng.c:1712),
   and `gamma_correct_row` (spng.c:1741) — the last three only when
   the corresponding decode flags were requested. The conversion
   plan is precomputed as a `struct decode_flags` bitset in
   `spng_decode_image` (spng.c:3690-3770 region: `same_layout`,
   `do_scaling`, `apply_trns`, `apply_gamma`, `unpack`, `indexed`,
   `interlaced`). `spng_decode_image` then loops
   `spng_decode_row` into the caller's buffer at
   `row_num * image_width` until `SPNG_EOI` (spng.c:3997-4005).

### 2.2 Function inventory for the decode stages, with line counts

Line counts are spans between a function's definition line and the
next function's definition line (so they include leading comments);
treat them as ±a few lines.

| Stage | Functions (definition line) | Approx. lines |
|---|---|---|
| Byte order / sampling helpers | `read_u16` 439, `read_u32` 446, `read_s32` 454, `spng__iter_init` 486, `get_sample` 501, `u16_row_to_host` 516 | ~100 |
| Geometry | `num_channels` 548, `calculate_scanline_width` 563, `calculate_subimages` 585, `check_decode_fmt` 631, `calculate_image_width` 652, `calculate_image_size` 698 | ~165 |
| Input plumbing | `read_data` 770, `require_bytes` 793, `trim_chunk` 910, `finish_chunk` 920 (shared with encoder writers at 852-1020) | ~250 (decode share ~150) |
| CRC + chunk header | `read_and_check_crc` 1021, `read_header` 1052, `read_chunk_bytes` 1098, `read_chunk_bytes2` 1117, `discard_chunk_bytes` 1152 | ~160 |
| Inflate glue | `spng__inflate_init` 1182, `spng__inflate_stream` 1244 (iCCP/text only), `read_idat_bytes` 1359, `read_scanline_bytes` 1389 | ~245 |
| Unfilter | `paeth` 1425, `defilter_up` 1439, `defilter_scanline` 1452 (generic path) | ~120, plus ~700 of optimised `defilter_sub/avg/paeth{3,4}` bodies at 6278-6980 |
| Row conversion | `sample_to_target` 1712, `gamma_correct_row` 1741, `trns_row` 1786, `scale_row` 1863, `expand_row` 1928, `unpack_scanline` 1983 | ~320 |
| IHDR validation | `check_ihdr` 2030, `check_plte` 2077 (+ other `check_*` for ancillary chunks, 2092-2256) | ~230 |
| IHDR parse | `read_ihdr` 2265 | ~50 |
| Chunk dispatch | `read_non_idat_chunks` 2358, `read_chunks` 3104 | ~860 (of which a large share is ancillary-chunk parsing the pixel path never uses) |
| Scanline/row drivers | `read_scanline` 3216, `update_row_info` 3257, `spng_decode_scanline` 3289, `spng_decode_row` 3551, `spng_decode_chunks` 3608 | ~475 |
| Whole-image driver | `spng_decode_image` 3618 | ~390 |

### 2.3 Structs carrying decode state

- `struct spng_ctx` (spng.c:227-365) — the single context object
  (heap-allocated via the user's allocator, `spng_ctx_new2`,
  spng.c:4891). Decode-relevant members:
  - Input: `data`, `data_size`, `bytes_read`, `stream_buf`/
    `stream_buf_size`, `read_fn`/`write_fn`/`stream_user_ptr`,
    `png_base`/`bytes_left` (buffer mode), `streaming` flag.
  - Chunk tracking: `current_chunk` (`struct spng_chunk`),
    `cur_chunk_bytes_left`, `cur_actual_crc`, `state`
    (`enum spng_state`), `first_idat`/`last_idat`, three
    chunk-presence bitfields (`file`, `user`, `stored`) plus
    `prev_stored` for error rollback, and `undo` (a function
    pointer to a rollback routine, spng.c:279).
  - Limits: `max_width`, `max_height`, `max_chunk_size`,
    `chunk_cache_limit`, `chunk_cache_usage`, `chunk_count_limit`,
    CRC actions.
  - Parsed chunks stored inline: `ihdr`, `plte`, `trns`, `chrm_int`,
    `iccp`, `gama`, `sbit`, `bkgd`, `hist`, `phys`, `time`, `offs`,
    `exif`, plus heap lists `text_list`, `splt_list`, `chunk_list`.
  - Decode working state: `z_stream zstream` (embedded zlib state),
    `scanline_buf`/`prev_scanline_buf`/`row_buf`/
    `filtered_scanline_buf` and their cursor aliases,
    `subimage[7]` (per-pass width/height/scanline_width/out_width),
    `widest_pass`, `last_pass`, `image_size`, `image_width`,
    `bytes_per_pixel`, `pixel_size`, `decode_plte` (a 256-entry
    union, spng.c:200-207), `gamma_lut`/`gamma_lut16`/`gamma_lut8[256]`,
    `trns_px[8]`, `decode_flags`, `row_info`
    (`struct spng_row_info`: pass, scanline_idx, row_num, filter).
- `struct spng_ihdr` (spng.h:221-230), `struct spng_plte`
  (spng.h:241-245, fixed 256 entries), `struct spng_trns`
  (spng.h:247-257) — public, fixed-size, no heap.
- `struct spng__iter` (spng.c:200-207) — sub-byte sample iterator
  state for unpacking (mask, shift, bit depth, sample pointer).
- `struct decode_flags` (defined in spng.c near the ctx) — the
  per-image conversion plan bitset described in §2.1 step 9.

### 2.4 Every place a file-supplied size drives an allocation (decode path)

Allocator wrappers are `spng__malloc/calloc/realloc` (spng.c:398-413),
dispatching through `struct spng_alloc` function pointers.

Driven by IHDR (width/height/bit depth/colour type):

1. `spng_decode_image` spng.c:3678-3679 — `scanline_buf` and
   `prev_scanline_buf`, each `widest_pass scanline_width + 32`
   bytes, where scanline width comes from
   `calculate_scanline_width` (spng.c:563) = f(width, bit depth,
   channels). Overflow-checked (`SPNG_EOVERFLOW`, spng.c:3676).
2. `spng_decode_image` spng.c:3697 — `row_buf` of `image_width`
   bytes, only when interlaced. `image_width` is the *output* row
   size for the requested format (`calculate_image_width`,
   spng.c:652).
3. `spng_decode_image` spng.c:3789 — `gamma_lut16`, 65,536 × 2
   bytes, only when gamma correction is requested with an
   `SPNG_FMT_RGBA16` output. Fixed size, not file-driven beyond the
   branch condition.
4. The caller's output buffer: libspng does not allocate it, but
   `image_size = image_width * height` is computed at
   spng.c:3644-3646 with an overflow check that zeroes the size and
   yields `SPNG_EOVERFLOW`; the supplied `len` must be ≥
   `image_size` (`SPNG_EBUFSIZ`, spng.c:3651-3652).

Driven by chunk lengths:

5. Input staging buffer `stream_buf`: grown by `realloc` in
   `require_bytes` (spng.c:808) to whatever byte count the reader
   asks for; in buffer (non-streaming) mode chunk bodies up to the
   full chunk length are staged through it / pointed into via
   `ctx->data`. Chunk length itself is capped at `INT32_MAX`
   (spng.c:1092 region) and by the user-set `max_chunk_size`
   (default also `INT32_MAX`, spng.c:4910 region).
6. `spng__inflate_stream` (spng.c:1258, 1301, 1339) — used for iCCP
   profiles and zTXt/iTXt text on the chunk-parse path: starts at
   8 KiB and doubles via `realloc` until the decompressed payload
   fits, bounded by `chunk_cache_limit - chunk_cache_usage` and
   `max_chunk_size` (spng.c:1249-1254); exceeding them →
   `SPNG_ECHUNK_LIMITS`. Call sites: iCCP spng.c:2755, text
   spng.c:2873. (Not used for IDAT.)
7. eXIF: `exif.data = spng__malloc(ctx, chunk.length)`
   (spng.c:2706).
8. Text chunks: keyword `calloc(peek_bytes)` (spng.c:2866) or
   `malloc(chunk.length + 1)` (spng.c:2884); `text_list` grown by
   `realloc` per chunk (spng.c:2777).
9. sPLT: name buffer `malloc(chunk.length)` (spng.c:2949), entries
   `malloc(list_size)` (spng.c:3004), `splt_list` realloc
   (spng.c:2939).
10. Unknown chunks, only if the caller opted into keeping them:
    `chunk_list` realloc (spng.c:3055) + `malloc(chunk.length)`
    (spng.c:3076), accounted against `chunk_cache_limit` via
    `increase_cache_usage` (call at spng.c:~3050).

Not file-driven: `spng_ctx` itself is one fixed-size `calloc`
(spng.c:4902 region) — but note it embeds `decode_plte` (1 KiB),
`gamma_lut8`, `subimage[7]`, and all parsed-chunk structs, so the
context is large and fixed. PLTE and tRNS never allocate: both are
fixed 256-entry arrays (spng.h:241-257).

Default limits are permissive: `max_width = max_height =
max_chunk_size = INT32_MAX`, `chunk_cache_limit = SIZE_MAX`,
`chunk_count_limit = 1000` (`SPNG_MAX_CHUNK_COUNT`, spng.c:32), all
set in `spng_ctx_new2` (spng.c:4906-4912 region). A port that wants
a hard memory bound must impose its own; libspng's safety story
relies on the caller setting limits and on the output-buffer size
check.

### 2.5 Ancillary chunks: read vs skipped in decode

Inside `read_non_idat_chunks` (spng.c:2358-3103):

- **Parsed and stored** (each with position/duplicate/size checks):
  PLTE, cHRM, gAMA, sBIT, sRGB, bKGD, tRNS, hIST, pHYs, tIME, oFFs,
  eXIF, iCCP, sPLT, tEXt, zTXt, iTXt. The "small chunk" fast path
  (`is_small_chunk`, spng.c:2249-2263) covers PLTE, cHRM, gAMA,
  sBIT, sRGB, bKGD, tRNS, hIST, pHYs, tIME, oFFs — these are read
  whole into memory and parsed from the buffer.
- **IEND**: recognised in the small-chunk path (spng.c:2444 region);
  valid only after IDAT.
- **Unknown critical chunk** → hard error
  `SPNG_ECHUNK_UNKNOWN_CRITICAL` (spng.c:2454 region).
- **Unknown ancillary chunk**: discarded with
  `discard_chunk_bytes` (spng.c:1152) unless the caller set the
  keep-unknown-chunks option, in which case it is copied to the
  heap list (§2.4 item 10). The discard path still CRCs the bytes
  as they pass through.
- **APNG**: libspng 0.7.4 contains no references to `acTL`, `fcTL`,
  or `fdAT` at all (grep count 0 in spng.c) — those chunks fall in
  the unknown-ancillary bucket and are skipped; only the first
  frame's IDAT is decoded, as a plain PNG.
- For the *pixel* decode, only IHDR, PLTE, tRNS (when the TRNS
  decode flag is requested), gAMA/sBIT (only when those flags are
  requested) and IDAT/IEND affect output. Everything else is parsed
  solely to serve the `spng_get_*` API. A minimal port can skip
  storing most of it — but note libspng still *validates* those
  chunks (sizes, duplicates, ordering) and can fail decode on them.

### 2.6 Output formats the decoder can produce

`enum spng_format` (spng.h:168-182):

| Value | Constant | Notes |
|---|---|---|
| 1 | `SPNG_FMT_RGBA8` | 8-bit RGBA, host-endian |
| 2 | `SPNG_FMT_RGBA16` | 16-bit RGBA, host-endian |
| 4 | `SPNG_FMT_RGB8` | 8-bit RGB |
| 16 | `SPNG_FMT_GA8` | gray+alpha 8-bit; header comment: "Partially implemented" (spng.h:173-177) |
| 32 | `SPNG_FMT_GA16` | gray+alpha 16-bit; same "partially implemented" note |
| 64 | `SPNG_FMT_G8` | gray 8-bit; same note |
| 256 | `SPNG_FMT_PNG` | pixels in the file's own layout (no conversion/scaling) |
| 512 | `SPNG_FMT_RAW` | like PNG but big-endian samples ("everything else is host-endian", spng.h:181) |

`check_decode_fmt` (spng.c:631) rejects format/colour-type
combinations the decoder cannot produce (e.g. G8 only from grayscale
sources). Gamma and tRNS application are *not* different formats;
they are decode flags (`SPNG_DECODE_TRNS`, `SPNG_DECODE_GAMMA`,
`SPNG_DECODE_PROGRESSIVE`; spng.h:190-199).

### 2.7 Error scheme (for comparison with puff)

libspng returns `int` error codes from `enum spng_errno`
(spng.h:33-122): `SPNG_OK = 0`, `SPNG_IO_EOF = -1`,
`SPNG_IO_ERROR = -2`, then ~90 positive codes in declaration order
(`SPNG_EINVAL`, `SPNG_EMEM`, `SPNG_EOVERFLOW`, `SPNG_ESIGNATURE`,
per-field IHDR errors, `SPNG_ECHUNK_*`, per-chunk `SPNG_EDUP_*` and
content errors, `SPNG_EIDAT_TOO_SHORT`, `SPNG_EIDAT_STREAM`,
`SPNG_EZLIB`, `SPNG_EFILTER`, `SPNG_EBUFSIZ`, …). One special
negative sentinel: `-SPNG_CRC_DISCARD` is returned by
`read_and_check_crc` to mean "drop this ancillary chunk, keep
going" (spng.c:1044) — a control-flow value wearing an error
type's clothes. `SPNG_EOI` is likewise returned by
`update_row_info` (spng.c:3270) as an end-of-image signal, not a
failure.

### 2.8 Spots where libspng and a plain reading of the PNG spec may diverge

Cheap observations only — not an audit:

1. **Ancillary CRC failure is silent by default.** Default
   `crc_action_ancillary = SPNG_CRC_DISCARD` (§2.1 step 3): a
   corrupted gAMA/tRNS/etc. is dropped and decoding continues with
   no signal to the caller. The spec permits decoders latitude on
   CRC handling, but a port copying this default inherits a
   silent-data-loss behaviour that should be a conscious choice.
2. **Zlib header validation is delegated and partially peeked.**
   `spng_decode_image` reads the first two IDAT bytes itself
   (spng.c:3648-3664) only to guess a compression level from FLEVEL
   (stored into `image_options.compression_level`, which decode
   does not otherwise need); it checks `(read_u16 % 31)` for that
   purpose but does **not** reject an invalid header there —
   rejection happens inside zlib's inflate, including the FDICT
   case (zlib returns `Z_NEED_DICT`, which surfaces as
   `SPNG_EIDAT_STREAM`). A port structured like spng but with a
   puff-style inflate underneath would have *no* zlib-header check
   unless the wrapper adds one (§1.6).
3. **Duplicate singleton chunks are hard errors.** libspng returns
   `SPNG_EDUP_GAMA`, `SPNG_EDUP_CHRM`, etc. for a second occurrence
   (dispatch in `read_non_idat_chunks`). For several of these the
   spec does say "at most one", but libspng applies the rule
   uniformly, including to chunks where the spec is less explicit —
   it is stricter than the minimum a spec-only reading would
   require. (Direction: rejects some files a lenient decoder
   accepts.)
4. **Strict chunk-ordering enforcement.** e.g. PLTE after
   tRNS/hIST/bKGD → `SPNG_ECHUNK_POS` (spng.c:2423); a non-IDAT
   chunk interrupting the IDAT sequence makes later IDATs an error
   (spng.c:2402 region). The IDAT-consecutiveness rule is in the
   spec; some of the ancillary ordering checks go beyond what the
   spec states as decoder requirements.
5. **`SPNG_FMT_G8/GA8/GA16` are marked "Partially implemented" in
   the library's own header** (spng.h:173-177) — a port should not
   treat their behaviour as a reference for those formats without
   checking the specific path.
6. **No APNG.** Animated files decode as their first frame only,
   silently (§2.5). That matches "a PNG decoder" but should be a
   stated decision for the port.

---

## 3. Proposed parts split for the port

Line estimates are C source lines mapped in (definition-to-next-
definition spans, comments included), i.e. the size of the C being
replaced, not a prediction of Nitpick line count.

### Part 1 — Bit reader + Huffman tables (from puff)

- **Source mapped in**: puff.c `bits` (126), `decode` both variants
  (235, 263), `construct` (340), `struct state` bit fields (98-112),
  `struct huffman` (206-209), MAXBITS/MAXLCODES/MAXDCODES defines
  (91-95). ≈ 200 lines.
- **Inputs**: a byte source with an explicit end (the port should
  pass "input exhausted" as a value, not an exception — see §4);
  for `construct`, a length list with all lengths ≤ 15.
- **Outputs**: `bits` → an integer of `need` bits or an
  out-of-input error; `decode` → a symbol or invalid-code error;
  `construct` → a table plus a three-way classification
  (complete / over-subscribed / incomplete-with-leftover-count).
- **Error behaviour**: out-of-input (puff's longjmp, code 2) and
  invalid code (-10) are the only failures; `construct` reports
  over-subscription/incompleteness as *values* the caller maps to
  errors (-4/-7/-8 in puff's `dynamic`).

### Part 2 — Inflate core + zlib wrapper (from puff, plus new wrapper)

- **Source mapped in**: puff.c `stored` (164), `codes` (436),
  `fixed` (536), `dynamic` (665), `puff` (793). ≈ 330 lines.
  New code with no C original: the RFC 1950 wrapper of §1.6
  (header check + Adler-32 accumulate/verify) — small, tens of
  lines; libspng's contribution here is only the call pattern
  (`inflateInit2` window_bits 15, Adler on unless explicitly
  ignored, spng.c:1182-1212).
- **Inputs**: a byte source that hides IDAT chunk boundaries (the
  seam with Part 3: "next N compressed bytes or end"); an output
  sink with a stated capacity or a size-counting mode (puff's NIL
  mode, puff.h:29-31, is worth keeping as a seam: it lets a caller
  measure before allocating).
- **Outputs**: decompressed bytes (for PNG: filtered scanline
  bytes, filter byte included); count of compressed bytes consumed
  (needed to detect stream-end vs IDAT-end mismatch).
- **Error behaviour**: puff's full code set (§1.5): invalid-data
  codes -1..-11 distinct from input-exhausted (2) and
  output-exhausted (1); wrapper adds header-invalid and
  Adler-mismatch as distinct errors. Distance-too-far-back (-11)
  must be checked against total bytes produced *by this stream*,
  including across block boundaries — puff does this via the single
  shared `outcnt`.

### Part 3 — Chunk reader + CRC-32 (from libspng)

- **Source mapped in**: spng.c `read_data`/`require_bytes`
  (770/793, decode share), `read_and_check_crc` (1021),
  `read_header` (1052), `read_chunk_bytes`/`read_chunk_bytes2`/
  `discard_chunk_bytes` (1098/1117/1152), `read_ihdr` (2265),
  `check_ihdr` (2030), `read_non_idat_chunks` (2358),
  `read_chunks` (3104), `is_small_chunk` (2249),
  `is_critical_chunk` (748). ≈ 1,300 lines as written — but a port
  that stores only IHDR/PLTE/tRNS and skips the rest can cut most
  of the ancillary parsing inside `read_non_idat_chunks`; the
  irreducible core (header loop, CRC, ordering, skip machinery) is
  roughly 400-500 of those lines. CRC-32 itself is *not* in libspng
  (it is zlib's `crc32`); the port must implement the PNG CRC-32
  (same reflected polynomial 0xEDB88320 as zlib) — table-driven,
  ~30 lines plus a 256-entry table.
- **Inputs**: the PNG byte stream (buffer or reader callback —
  see §4 on libspng's function-pointer input); configured limits
  (max width/height, max chunk size) and a CRC policy.
- **Outputs**: parsed IHDR (validated), PLTE (fixed 256×3), tRNS
  (fixed struct), a stream of IDAT payload bytes handed to Part 2,
  and notification of IEND. Ancillary chunk payloads are either
  skipped (CRC still verified as bytes pass) or surfaced, per the
  port's chosen scope.
- **Error behaviour**: distinct errors for bad signature, bad IHDR
  field (per field, following spng.h:33-122), chunk too large,
  chunk out of order, duplicate chunk, unknown critical chunk, CRC
  mismatch (critical). The ancillary-CRC policy (error vs discard)
  must be an explicit interface decision, not a hidden default
  (§2.8 item 1).

### Part 4 — Unfilter + unpack (from libspng)

- **Source mapped in**: spng.c `paeth` (1425), `defilter_up`
  (1439), `defilter_scanline` (1452), `spng__iter_init`/`get_sample`
  (486/501), `u16_row_to_host` (516), `unpack_scanline` (1983).
  ≈ 200 lines for the generic paths. The ~700 lines of
  `defilter_sub/avg/paeth{3,4}` optimised bodies (spng.c:6278-6980)
  are performance specialisations of the same contract and are
  *not* mapped in; the generic byte loop in `defilter_scanline`
  (spng.c:1498-1540) covers all filter types and bytes-per-pixel
  values.
- **Inputs**: one filtered scanline (filter byte + packed samples)
  plus the previous *unfiltered* scanline (zeros for the first row
  of each pass — libspng handles this at spng.c:3244-3247),
  `bytes_per_pixel` = ceil(channels × bit_depth / 8) as libspng
  computes it (spng.c:2310-2311: 1 for bit depth < 8).
- **Outputs**: the unfiltered packed scanline, in place.
- **Error behaviour**: filter byte > 4 → error (`SPNG_EFILTER`);
  this check happens in Part 5's driver in libspng (spng.c:3240)
  and the part boundary should put it where the byte is consumed.
  No other failures: all arithmetic is mod-256 by construction.

### Part 5 — Adam7 + output assembly (from libspng)

- **Source mapped in**: spng.c `calculate_subimages` (585),
  `read_scanline` (3216), `update_row_info` (3257),
  `spng_decode_row` (3551), `spng_decode_scanline` (3289),
  `expand_row` (1928), and — if formats beyond the file's own
  layout are in scope — `trns_row` (1786), `scale_row` (1863),
  `sample_to_target` (1712), `gamma_correct_row` (1741).
  ≈ 475 lines core (subimages + row drivers + expand), + ~250 if
  tRNS/scale/gamma conversion is included.
- **Inputs**: unfiltered pass scanlines from Part 4 (via the
  driver loop), IHDR + PLTE + tRNS from Part 3, the requested
  output format.
- **Outputs**: full-image rows in the output format, written into a
  caller buffer whose size was checked up front (Part 6's job in
  libspng: `image_size` computation and `SPNG_EBUFSIZ` check,
  spng.c:3644-3652).
- **Error behaviour**: output-size overflow (`SPNG_EOVERFLOW`),
  unsupported format/colour-type combination
  (`check_decode_fmt`, spng.c:631), end-of-image delivered as a
  sentinel (`SPNG_EOI` from `update_row_info`, spng.c:3270) — the
  port should make EOI a state, not an error value. Adam7 itself
  adds no error cases: pass geometry is total over all
  width/height ≥ 1, with empty passes skipped.

### Part 6 — Driver / API (from libspng)

- **Source mapped in**: spng.c `spng_decode_image` (3618),
  `spng_decode_chunks` (3608), `spng_ctx_new2`/`spng_ctx_free`
  (4891/4949, decode-relevant parts), `spng_set_png_buffer`
  (5048), `spng_decoded_image_size` (5360), the `spng_errno` enum
  (spng.h:33-122) as the model for the error vocabulary. ≈ 400
  lines mapped, much of it option plumbing a port may trim.
- **Role**: own the context object (Part 3's chunk state + Part
  2's inflate state + Part 5's pass state — libspng keeps all of
  it in the one `struct spng_ctx`, spng.c:227-365), sequence the
  pipeline (chunks → inflate init → per-row loop), precompute the
  conversion plan (libspng's `decode_flags`, §2.1 step 9), and
  present either a whole-image call or a progressive row-by-row
  call. libspng supports both from the same state machine; the
  port should decide whether it needs the progressive form,
  because it constrains Parts 2-5 to be resumable.
- **Error behaviour**: first error wins and is sticky in effect —
  libspng marks the context via `decode_err` (spng.c:756) and the
  chunk-presence bitfields are rolled back via the `undo` pointer
  for chunk-level APIs; a whole-image port can simplify this to
  "context is dead after an error", which libspng's whole-image
  path effectively assumes.

---

## 4. Awkward constructs for a safety-critical language with no C library

Format: construct — location — why it is awkward.

**puff**

1. `setjmp`/`longjmp` as the out-of-input mechanism — puff.c:82
   (`#include <setjmp.h>`), `jmp_buf env` in the state struct
   (puff.c:111), `longjmp` at puff.c:134 (`bits`) and puff.c:299
   (fast `decode`), `setjmp` at puff.c:815 (`puff`). Non-local
   control flow that bypasses the call chain; a port must turn
   "input exhausted" into an ordinary propagated error through
   `bits`/`decode`/`codes`/`dynamic`, which changes every
   signature on that path.
2. Lazily-initialised mutable statics — puff.c:538-542 (`fixed()`:
   `static int virgin`, static table storage, "may not be thread
   safe" per the comment at puff.c:537). A port should build the
   fixed tables as constants or initialise them in an explicit
   init step.
3. Loop whose termination depends on the data — puff.c:463-507
   (`codes`' do-while ends only when symbol 256 is decoded; a
   stream without end-of-block terminates only via the
   out-of-input longjmp). Likewise the `while (1)` in fast
   `decode` (puff.c:279), exited by return or longjmp. Both need
   explicit fuel/bounds reasoning in a language that wants loop
   termination measures.
4. Pointer-arithmetic output window with a NIL "count-only" mode —
   puff.c:98-104, puff.h:29-31. The dual behaviour (write vs
   measure) is a useful seam but is expressed as a null-pointer
   mode in C.
5. No allocation, no recursion, no function pointers, no floating
   point — puff is otherwise close to a model citizen; its tables
   are fixed-size stack arrays (§1.2).

**libspng**

6. Function pointers as core architecture — input/output are
   `spng_read_fn *`/`spng_write_fn *` members of the context
   (spng.c:236-237; typedefs spng.h:437-440, public
   `spng_set_png_stream` spng.h:447); the allocator is four
   function pointers (`struct spng_alloc`, used at spng.c:398-413
   and required non-null at spng.c:4895-4899); error rollback is a
   function pointer `spng__undo *undo` (spng.c:225, 279). A port
   must replace these with static dispatch, generics, or a
   buffer-only API.
7. zlib as a hard dependency — `inflate`/`inflateInit2`/
   `inflateValidate`/`crc32` (spng.c:21, 896, 1184-1212, 1280,
   1403). The whole point of the port is to remove this; noted
   because libspng's decode *structure* (pull-based scanline
   reads, §2.1 steps 5-6) is shaped by zlib's streaming interface
   and the port's Part 2/Part 3 seam has to re-derive it.
8. `goto`-based error handling — pervasive (e.g. `goto err` /
   `goto mem` in `spng__inflate_stream`, spng.c:1288-1357;
   `goto discard` in `read_non_idat_chunks`, spng.c:~3047-3095;
   `goto no_opt` inside `defilter_scanline`, spng.c:1461). Mostly
   mechanical to convert to structured error returns, but the
   cleanup obligations on each path must be re-derived, not
   transliterated.
9. CPU-dispatched function multiversioning — `SPNG_TARGET_CLONES`
   (spng.c:54, applied at spng.c:1438) and AVX2 intrinsics
   (`#include <immintrin.h>`, spng.c:6212) for the optimised
   defilter bodies (spng.c:6278-6980). Not portable to a
   from-scratch language; the generic path (§3 Part 4) is the
   porting source.
10. Floating point in the decode path — gamma LUT construction
    uses `pow`, `float` division and `fpclassify` (spng.c:3780-3808
    region: `exponent = 1.0f / exponent`, `pow((float)i / max,
    exponent)` at ~spng.c:3803). Only on the optional gamma path;
    a port can exclude gamma or use fixed-point, but cannot copy
    this verbatim without an FP story.
11. Open-ended `while` in sample scaling — `sample_to_target`'s
    bit-replication loop `while(shift_amount >= 0)` (spng.c:1730),
    whose termination depends on `sbits ≥ 1`; libspng itself
    guards the precondition with a defensive check and the comment
    "Prevent infinite loops in sample_to_target()"
    (spng.c:3869-3879). Bounded in fact (≤ 16 iterations given the
    guard), but the bound is not visible in the loop.
12. Doubling-realloc growth loop — `spng__inflate_stream`
    (spng.c:1277-1357): `while(ret != Z_STREAM_END)` with the
    output buffer doubling each round; termination and memory use
    rest on the cache-limit checks at spng.c:1296-1300 rather than
    on the loop itself. (iCCP/text path only, but it is the
    library's only "inflate to a heap buffer" helper, so a port
    that grows one for IDAT would inherit the pattern.)
13. C-library surface — `FILE *` streaming API
    (`spng_set_png_file`, spng.c:5104; `file_read_fn` uses
    `fread`, spng.c:5024), `memcpy`/`memset`/`memcmp` throughout,
    and `#include <pthread.h>` (spng.c:26, for a spinlock used by
    the optimised paths). A no-libc port needs its own byte
    primitives (trivial) and should drop the FILE* API in favour
    of buffers/callbacks it defines itself.
14. Negative-sentinel control flow — `-SPNG_CRC_DISCARD`
    (spng.c:1044) and `SPNG_EOI`-as-return-code (spng.c:3270):
    non-error outcomes travelling in the error channel. A port
    with a real sum type should separate these.
15. No `setjmp`/`longjmp` and no recursion anywhere in spng.c
    (grep-verified, count 0 for both patterns) — the decode call
    graph is a DAG, which is good news for the port.

---

## 5. One-paragraph summary for the planner

puff (840 lines, ~half comments) is a complete, allocation-free
RFC 1951 inflate whose only structural sins are longjmp-based
error handling and one lazy static; it maps cleanly onto Parts 1-2
with the RFC 1950 wrapper (header + Adler-32) as genuinely new
code. libspng's decode path is a chunk state machine
(`read_non_idat_chunks`, 746 lines, mostly ancillary-chunk parsing
a minimal port can slim) feeding zlib inflate on a pull basis per
scanline, then a generic defilter (91-line dispatcher + Paeth) and
a format-conversion row layer; its state all lives in one large
context struct, its file-driven allocations are enumerable (§2.4),
and its defaults are permissive on limits and silent on ancillary
CRC failure — the two policy points the port should decide
explicitly rather than inherit.
