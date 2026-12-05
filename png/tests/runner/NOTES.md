# Suite runner

Run `python3 png/tests/runner/check.py` from the repository root. The runner
builds `port.npk` with `pin/npkc`, LLVM and `pin/npkrt.o` and builds the staged
`tests/oracle/oracle.c` against the read-only libspng v0.7.4 reference. The
Nitpick program calls the integrated `decode` and the standalone
`inflate_bytes`. Both executables are built and run at `-O0` and `-O2`. The
runner uses the staged PngSuite offline and removes its temporary builds and
fixtures when it finishes. A failure includes the fixture name and makes the
runner exit nonzero.

- **PngSuite.** Compare every valid image's RGBA8 bytes against the oracle and
  check returned dimensions against IHDR. `fixtures.py` lists all 14 corrupt
  filenames, their first failing checks and the required error constants. Each
  must also be refused by libspng.
- **Inflate.** Python zlib produces streams at levels 0–9 for empty input,
  overlapping runs and deterministic noise, plus an explicit fixed-Huffman
  stream. Compare the output with the original bytes and check the compressed
  byte count, including a case with bytes beyond the first trailer. Require
  specific errors for damaged headers, block type, stored lengths, trailers,
  truncations and wrong output sizes.
- **PNG mutations.** Flip bits in signatures, chunks, CRCs and filtered
  samples, cut headers and payloads, and rewrite the declared chunk lengths or
  image dimensions. Compare bytes on oracle acceptance and require a clean
  refusal on oracle refusal. The ancillary CRC probes require `CrcMismatch`
  before and after IDAT. The Adler-32 probes repair the enclosing IDAT CRC and
  require `AdlerMismatch` for a changed trailer and `IdatTooShort` for a cut
  trailer, regardless of libspng's outcome. For the excess greyscale `tRNS`
  bits, the expected pixels come from the oracle using the same key masked to
  the source depth, per PNG Third Edition §11.3.1.1.

## Reference discrepancy

Truncating `basn0g08.png` to 134 or 137 bytes leaves the IEND header and
removes all or part of its CRC. At both levels the staged oracle returned
4096 RGBA8 bytes and the port returned `TruncatedInput`. The libspng v0.7.4
IEND path in `spng.c` (lines 2440–2449) treats `SPNG_IO_EOF` as
`-SPNG_CRC_DISCARD` because both values are `-1`. The differential fixture
set tests missing IEND, cuts in its header and a flipped IEND CRC. Cuts
inside the IEND CRC are outside the queue's agreed exceptions and excluded
from the scored set.

## Verification

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
Python zlib 1.3
-O0 PngSuite valid: 162/162 passed
-O0 PngSuite corrupt: 14/14 passed
-O0 Inflate: 45/45 passed
-O0 PNG mutations: 191/191 passed
-O2 PngSuite valid: 162/162 passed
-O2 PngSuite corrupt: 14/14 passed
-O2 Inflate: 45/45 passed
-O2 PNG mutations: 191/191 passed
```

## Compiler notes

No possible compiler faults found in the runner work.

## Delivery record

Queue line 63, **suite runner**, delivered by Sol (OpenAI, `gpt-6.2-sol`) on
2026-12-05 in `png/tests/runner/`.
