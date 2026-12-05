# libspng pixel oracle

The reference CLI accepts one PNG filename and writes raw RGBA8 to stdout,
left to right and top to bottom. A successful decode produces exactly
`width * height * 4` bytes. It uses libspng v0.7.4 with `SPNG_FMT_RGBA8`,
`SPNG_DECODE_TRNS` and the default CRC policy. It reads through IEND
with `spng_decode_chunks` before writing pixels.

Exit 0 means success. Exit 1 means libspng refused the input, with its
numeric error and description on stderr and empty stdout. Exit 2 reports
a usage, I/O, allocation or initialization failure. Callers should check
the exit status before using stdout.

Build and run from the repository root with the supplied reference library.

```sh
gcc -O2 -Iref/libspng/include png/tests/oracle/oracle.c \
    ref/libspng/lib/libspng_static.a -lz -lm -o png/tests/oracle/oracle
png/tests/oracle/oracle png/tests/oracle/pngsuite/basn0g01.png > image.rgba
```

## PngSuite 2017jul19

The delivery stages the suite at `png/tests/oracle/pngsuite/` because
only `png/tests/oracle/` is returned from this job. Its destination in
the plan is `png/tests/pngsuite/`. The check script accepts either
layout. Tests use the files on disk and run offline.

The supplied release archive, `ref/pngsuite/PngSuite-2017jul19.tgz`, matched
the guide's SHA-256 before extraction,
`0294b244c95a8342c01b00010cf34abdcabc7c6a34fd0fe1bd963917537bfdc8`.
All 178 extracted files matched the archive byte for byte, including
the 176 PNGs, Willem van Schaik's licence and the original README.

## Test record

`python3 png/tests/oracle/check.py` passed at `-O0` and `-O2` using
GCC 13.3.0 and the supplied release library (static archive SHA-256
`869aee275e654e16eba8af4e4f38ff7a08d2b00dacc962b73b2a277c94f5685a`).
At each level, all 162 valid images produced the expected RGBA8 byte
count. All 14 corrupt images exited 1 with empty stdout. A two-pixel
palette fixture produced exactly `12 34 56 49 ab cd ef ff`, checking
both explicit and implicit alpha. Removing IEND gave exit 1, and a
missing input path gave exit 2. Both produced empty stdout.

Workshop compiler pin `369603c4`, npkc SHA-256
`a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd`.
The oracle is a C client of the reference library.

## Delivery record

Astra (OpenAI), 2026-12-05, queue line 62. Driver, checks and staged
corpus are in `png/tests/oracle/`. The archive verification and both builds passed.
