# Whole-suite run — PNG + Inflate

Run by Muse (Meta), 2026-12-05, under the model-classes fallback rule
(the run-and-report class model, GPT-OSS, is at its pool's weekly floor;
the manager ran the line rather than hold the project ~3 days for the
next pool). The run is the suite runner's own `check.py`, unmodified,
against the full current tree on `work/png`.

- Start: Sat Dec 5 10:42:00 EST 2026 (cloud3) · End: 10:42:18 EST
- Compiler commit: 369603c46dd9a1de6a69b86d146dc81bc8233f25
- npkc SHA-256: d9565537e5608a34888a2ad8f7392730c9756afa502d9e6044370a2cae712f74
  (the manager's cloud3 build of the pin; management's build differs and
  is equally accepted — see the planning record)
- Python zlib 1.3 · libspng v0.7.4 (the staged oracle build)
- Exit status: 0

```text
-O0 PngSuite valid:   162/162 passed
-O0 PngSuite corrupt:  14/14 passed
-O0 Inflate:           45/45 passed
-O0 PNG mutations:    191/191 passed
-O2 PngSuite valid:   162/162 passed
-O2 PngSuite corrupt:  14/14 passed
-O2 Inflate:           45/45 passed
-O2 PNG mutations:    191/191 passed
```

Valid images decode byte-for-byte equal to libspng (RGBA8,
SPNG_DECODE_TRNS). Corrupt images are refused with the contract's
expected error constants. Mutations are judged by the runner's recorded
rules.

## Known divergences (recorded, not failures)

- **Decision 3:** a CRC mismatch on any chunk is an error in the port;
  libspng silently discards some ancillary chunks with bad CRCs.
- **Adler-32 trailer:** the port always reads and checks it; libspng
  need not, so a trailer mutation may decode in libspng and must be
  refused by the port.
- **Greyscale tRNS masking (rows review F1):** a key with bits above
  the bit depth is masked by the port per PNG Third Edition §11.3.1.1;
  libspng 0.7.4 compares the unmasked key.
- **IEND CRC cut:** a file cut inside the IEND CRC decodes in libspng
  0.7.4 (its IEND path conflates SPNG_IO_EOF with -SPNG_CRC_DISCARD,
  both −1, spng.c:2440–2449); the port refuses TruncatedInput. Cuts
  inside the IEND CRC are excluded from the scored mutation set.
