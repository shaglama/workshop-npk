# Seam tests: bits

Tests for `png_bits` written from `INTERFACES.md` §2 alone (plus §4's refill
protocol for the retry-after-refill case). Expected values are hand-computed
(marked in the source) or come from oracles written in the test from RFC 1951
(LSB-first bit order, §3.2.2 canonical codes, §3.2.6 fixed code). `png_bits`
output is never used as its own expected value.

Run from the repo root: `sh png/tests/seams/bits/run.sh` (builds
`seam_bits.npk` once, then runs it at -O0 and -O2; the build directory is
removed afterwards). The program exits 0 on success, or with the id of the
first failing check.

## What is covered

- Bit order and widths: hand-computed takes, across-byte and 13-bit takes;
  every width 0..13 from every start bit over windows of 0..4 bytes against a
  bit-by-bit oracle; mixed-width runs to the end of a 7-byte window.
- `br_new`: starts at `pos` 0 with no pending bits.
- Take past the end: `TruncatedInput`, and the take is atomic (`pos`, `bitbuf`,
  `bitcnt` unchanged); empty window; a narrower take still succeeds afterwards;
  `bitcnt` stays in 0..7; zero-width takes consume nothing.
- Refill and retry as §4 describes (unread bytes to the front, `pos` back to 0).
- `huff_build` shapes: Complete (leftover 0), OverSubscribed (leftover < 0),
  Incomplete (leftover > 0, including one unused 15-bit code); `count[0..15]`
  and canonical `symbol[]` order; rebuilding over an old table; the full
  316-symbol table.
- `huff_decode`: the RFC 1951 example code; the 288-symbol fixed literal/length
  code and the 30-symbol fixed distance code; a 15-bit-deep code; a scrambled
  mixed-length code; each symbol round-tripped through oracle-made canonical
  codes, with the exact number of bits consumed checked; `BadCode` on an unused
  code of an incomplete table; `TruncatedInput` on a short or empty window;
  `br_take` and `huff_decode` interleaved on one reader.

## Not tested, on purpose

- An all-zero length list: §2 does not say what shape it is.
- What `huff_decode` leaves in the reader when it fails: §2 does not say.
- Exact leftover values, beyond sign: §2 says only "unused codes, or the
  negative balance".
- `BadCode` versus `TruncatedInput` when the window ends before 15 bits and no
  code has matched: §2 leaves it open, so every `BadCode` case is given at
  least 15 bits.

## Results

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
seam_bits -O0 exit 0
seam_bits -O2 exit 0
```

Against the delivered `png/src/bits/png_bits.npk`. To check the tests can fail,
I ran them against copies of `png_bits` with one deliberate fault each (a
non-atomic failing take, no bit shift after a take, no mask on the result,
reversed symbol order, no commit in `huff_decode`, a zeroed leftover, an
off-by-one on the Incomplete test, `BadCode` raised as `TruncatedInput`, a
decode loop cut at 14 bits). All nine were caught (the off-by-one only after I
added the lengths-1..15 case). The mutated copies were temporary and are not
kept.

## Compiler notes

None. Nothing here looked like a compiler fault. (For the next person:
a `never fails` function called from a fallible one still needs `raw` at the
call site, and a `Result` can't be passed to a plain function without it; the
tests are written that way.)

## Delivery record

Queue line 24, **seam tests: bits**, done by Claude Sonnet 5.5 (Anthropic) on
2026-12-04 in `png/tests/seams/bits/` (`seam_bits.npk`, `run.sh`, this file).
The manager updates QUEUE.md.
