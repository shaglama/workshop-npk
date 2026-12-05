# Chunk seam tests

The harness exercises the public `png_chunks` functions in
`INTERFACES.md` §§3 and 5. Python builds the wire fixtures and uses
`zlib.crc32` for the CRC oracle. IDAT bytes are checked directly at the
chunk seam, before Inflate.

- Signature and IHDR cases cover all legal colour-type and bit-depth
  combinations, both interlace methods, invalid fields, and truncated
  headers. Limit cases cover exact and one-past default and supplied
  bounds, including a pixel product above `2^32`. Tiny fixtures run
  under a 64 MiB address-space cap to check that large images are
  accepted or refused at `chunks_open` before image-sized allocation.
- CRC cases cover IHDR, PLTE, tRNS, IDAT (including an empty chunk),
  IEND, and skipped ancillary chunks on both sides of IDAT. Early-stop
  cases require `chunks_finish` to find CRC failures in the unread
  remainder and to refuse a missing IEND. The exposed `crc32` also
  checks whole and split inputs from two initial states against zlib.
- Ordering and singleton cases cover the required palette, resumed
  IDAT, unknown critical chunks, repeated ancillary chunks, and
  oversized or incomplete chunk bodies. Separate cases check parsed
  PLTE and tRNS values and filtered sizes for straight and Adam7 images.
- IDAT reads use sizes from 1 to 65,536, with empty chunks mixed into
  the stream. The harness compares the returned bytes, checks both
  destination guards, and requires repeated reads after exhaustion to
  return zero. It also exercises every truncation point and three
  single-bit flips per byte in one small fixture.

## Verification

From the repo root, run `sh png/tests/seams/chunks/run.sh`. The runner
builds against the pinned compiler and runtime and removes its build
directory after both runs.

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
seam_chunks -O0 contract 2107/2107, loose 59/59, spec 94/94; total 2260/2260
seam_chunks -O2 contract 2107/2107, loose 59/59, spec 94/94; total 2260/2260
```

The inherited extreme-limit probe returned `OverLimit` at both levels
for a `2147483647 × 2147483647` grayscale image with `max_dim = 2147483647`
and `max_pixels = 2^62`. The supplied-limit boundary pair now uses
`65536 × 65537` with `max_pixels` equal to the pixel product or one below
it, within the range where filtered and RGBA8 sizes both fit in `int64`.

## Compiler notes

No suspected compiler faults in these runs.

## Delivery record

Queue line 37, **seam tests: chunks**, delivered by Sol (OpenAI) on
2026-12-04 in `png/tests/seams/chunks/`. The delivery builds on the
partial suite by Sonnet 5.5 (Anthropic) in `c1295698`.
