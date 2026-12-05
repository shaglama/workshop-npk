# Seam tests for Inflate

Run `sh png/tests/seams/inflate/run.sh` from the repository root. The runner
builds one Nitpick test program with the pinned compiler, library and runtime.
It links the same Inflate source against a stub `png_chunks` in a temporary
directory. Python's `zlib` creates the reference streams and checks the
hand-built streams against their original bytes. Each fixture runs in a
separate process with a timeout. The runner reports the case and source for
each wrong result, trap, signal or timeout.

## Contract coverage

- `inflate_bytes` and `inflate_stream` compare every output byte with the
  original input to compression. Cases cover zlib levels 0–9, empty output at
  every level, stored, fixed and dynamic blocks, and long overlapping matches.
- Hand-built valid streams check matches across block boundaries, a stored
  length split at an 8192-byte window boundary, a stored payload spanning
  several windows, and a 13-bit distance read that must retain one unread byte
  across a refill.
- The returned byte count includes the header and Adler-32 trailer. A trailing
  second zlib stream and extra bytes check that the count ends at the first
  trailer, even if the source has already supplied more bytes.
- Corrupt fixtures check `BadZlibHeader` for CM, FCHECK and FDICT, plus
  `AdlerMismatch`, `BadBlockType`, `BadStoredLength`, `DistanceTooFar` and
  `TooManyCodes`. Truncated input checks `TruncatedInput` on the byte path and
  the section 3 `IdatTooShort` rule for a zero read on the IDAT path.
- Guard bytes surround every output slice. A short output stream can return
  either error named for that case in section 4. A stream that would overfill
  the slice must return an Inflate error, since section 4 leaves the exact
  constant open for that case.
- The IDAT stub supplies one byte per read or as many bytes as the destination
  can hold. CRC cases inject `CrcMismatch` during the payload and during the
  trailer. A complete stream followed by a pending CRC failure checks that
  Inflate returns without asking for another read after the trailer.

## Results

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
seam_inflate -O0 bytes 45/45, IDAT one byte 45/45, IDAT full window 45/45, IDAT CRC on next read 3/3
seam_inflate -O2 bytes 45/45, IDAT one byte 45/45, IDAT full window 45/45, IDAT CRC on next read 3/3
```

Both builds and runs exited 0 with LLVM 20.1.2, LLD 18.1.3, Python 3.12.3 and
zlib 1.3.

## Compiler notes

No suspected compiler faults in this seam suite.

## Delivery record

Queue line 30, **seam tests: inflate**, delivered by Sol (OpenAI,
`gpt-6.2-sol`) on 2026-12-04 in `png/tests/seams/inflate/` (`cases.py`,
`idat_stub.npk`, `seam_inflate.npk`, `run.sh` and this file).
