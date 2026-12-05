# Filter seam tests

The 29 cases exercise `png_filter` through the public functions in
`png/INTERFACES.md` §6. The expected bytes are hand-computed from the
PNG filter and packing rules. The suite runs directly on scanlines.

- All five filter types at 1, 3, and 8 bytes per pixel with a previous
  row, and all five at 3 bytes per pixel with an empty previous row.
  The vectors exercise modulo-256 wraparound, reconstruction from the
  already decoded left byte, and Average rounding down. Each case checks
  the filter byte, the reconstructed bytes, and the two surrounding guards.
- Two Paeth cases check ties between the upper-left byte and either the
  left or the above byte, with distinct predictor values.
- Filter byte 5 must fail with `BadFilter`.
- Unpacking at 1, 2, and 4 bits per sample checks most-significant-first
  order across byte boundaries, with both full and partial final bytes.
  The destination guards also check that padding slots stay unwritten.

## Verification

Run `sh png/tests/seams/filter/run.sh` from the repo root. It builds the
suite against the delivered `png_filter` with the pinned runtime, runs it
at both optimization levels, and removes its build directory.

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
seam_filter -O0 exit 0
seam_filter -O2 exit 0
```

On failure, exit codes 10–14, 20–24, 30–34, and 40–44 identify the
filter byte by the last digit in the 1-, 3-, 8-byte-per-pixel and
first-row groups respectively. Codes 50 and 51 are the two Paeth ties,
60 is the `BadFilter` case, and 70–75 are the unpack cases in source
order. Codes 200–207 come from `failsafe`.

## Compiler notes

No suspected compiler faults in this suite.

## Delivery record

Queue line 43, **seam tests: filter**, delivered by Sol (OpenAI) on
2026-12-04 in `png/tests/seams/filter/` (`seam_filter.npk`, `run.sh`,
and `NOTES.md`).
