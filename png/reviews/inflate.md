# Review: inflate (`png/src/inflate/png_inflate.npk`)

Queue line 31, **review: inflate**. Reviewer: Claude Sonnet 5.5 (Anthropic).
Date: 2026-12-04. Reviewed against `INTERFACES.md` §§3–4 (with §1's error
constants and §2's `png_bits`) and puff 2.3 (`stored`, `codes`, `fixed`,
`dynamic`, `puff`). Author: Astra (OpenAI). Seam tests by Sol (OpenAI).

## Verdict: SOUND, with one defect in the part's harness

`png_inflate.npk` has no defect that I could find, by reading or by test.
The part's own **harness does not compile at the pin as delivered** (finding 1
below). That is a one-line fix in `png/src/inflate/checks/inflate_check.npk`.
It needs a small fix round, not a rewrite, and it does not touch the part's
code.

## What I did

1. Read `png_inflate.npk` line by line against §§3–4 and puff 2.3. (No puff.c
   is in the folder and there is no network here; I compared against puff 2.3
   as I know it and RFC 1950/1951.)
2. Checked the two concrete items the queue line asks for (see "Bits-review
   checks").
3. Re-ran the part's harness and the seam tests at both levels, building by
   hand in a `/tmp` copy of the tree so as to write nowhere but this file.
4. Wrote a throwaway differential fuzzer (in `/tmp`, not delivered): Python's
   `zlib` as the oracle, mutated zlib streams, both entry points, both levels.
5. Read libspng v0.7.4's inflate loop in `ref/libspng/source/` to check what the
   port's errors and strictness mean against the oracle.

## Test runs

Compiler commit `369603c4`, npkc sha256
`a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd` (matches the
logs). LLVM 20 `opt`/`llc`, `ld.lld -static`, `npkrt.o`.

| Program | -O0 | -O2 |
|---|---|---|
| `src/inflate/check.sh` as delivered | **does not compile** (finding 1) | same |
| the same, with the one missing `(LimitViolated)` arm added in my copy: `inflate_bytes` | 74 cases passed | 74 cases passed |
| the same: `inflate_stream` | 75 cases passed | 75 cases passed |
| `tests/seams/inflate/run.sh` (unmodified) | bytes 45/45, one-byte IDAT 45/45, full-window IDAT 45/45, CRC 3/3 | identical |
| review fuzz, `inflate_bytes` | 1,500 mutants: 0 divergences | 3,000 mutants: 0 divergences |
| review fuzz, `inflate_stream` | 1,500 mutants: 0 divergences | 1,500 mutants: 0 divergences |

The seam numbers equal Sol's. The harness numbers equal Astra's once finding 1
is patched.

**The fuzzer.** Each case compresses a random corpus (text, random bytes, long
runs, mixed, tiny alphabet, zeros; sizes 0 to 70,000) with a random zlib level,
strategy (default, filtered, Huffman-only, RLE, fixed) and window size. Then
it applies one or two mutations (bit flips anywhere or in the first 70 bytes,
byte replacement, insertion, deletion, truncation). Three pad bytes follow the
stream. Python's `zlib` decides acceptance and gives the expected output. The
rules were: when zlib accepts, the port must succeed with identical bytes and a
consumed count that ends at the trailer; when zlib refuses, the port must
refuse with some §1 constant. Over the 7,500 mutants there were **no
disagreements, no traps, no wrong bytes, no wrong consumed counts**. The
refusals spread over 14 different constants: AdlerMismatch, BadBlockType,
BadCode, BadDistLengths, BadLengthCode, BadLitLengths, BadStoredLength,
BadZlibHeader, DistanceTooFar, MissingEndBlock, RepeatNoPrev, RepeatOverflow,
TooManyCodes, TruncatedInput (plus IdatTooShort on the stream path). A 12 MB
stream (text, level 6) decodes correctly: 0.4 s at -O2 and 0.5 s through the
stream path; 30 s at -O0.

## Findings

1. **The harness does not compile at the pin (harness defect, easy fix).**
   `./pin/npkc png/src/inflate/checks/inflate_check.npk` stops with
   `NITPICK-REACH-002 inflate_check.npk:58:5: failsafe does not name
   LimitViolated, which can reach it (D-179)`. The `failsafe` `pick` names
   every error but not `LimitViolated`, and `(*)` does not count for REACH. The
   chunks, rows and driver harnesses and the seam test already carry the arm.
   Adding `(LimitViolated) { exit 105i32; },` before `(*)` makes the harness
   build, and it then passes (table above). I cannot say why the delivery and
   the manager's cloud3 re-run saw it build; the compiler sha is the same.
   **Fix round needed:** add the arm. (I could not write there; my copy was in
   `/tmp`.) The seam tests are unaffected.
2. **Stricter than zlib and libspng on the declared window (a deliberate
   addition; record it).** The port refuses a distance larger than the window
   declared in the header's CINFO (`max_dist = 1 << (CINFO + 8)`), with
   `DistanceTooFar`. §4 gives only "a distance beyond the bytes produced so
   far" as the cause. puff does not check this. zlib (which libspng uses with a
   15-bit window) does not either unless built with `INFLATE_STRICT`. I tested a
   stream made at window 15 with its header rewritten to CINFO = 1: zlib
   accepts it, the port refuses `DistanceTooFar` (CINFO = 7: accepted by both).
   Refusing is the allowed direction under PLAN.md's mutation rule, and no
   conforming encoder writes such a stream, so I call it acceptable. It should
   be in NOTES.md's spec-vs-libspng list. Astra's part NOTES mention the check
   but not the difference.
3. **Wrapper checks libspng does not make (as PLAN.md decision 4 intends).**
   libspng stops inflating once its output is full
   (`read_scanline_bytes`, spng.c:1389–1421) and never has to read the
   trailer, so it can accept a stream with a wrong Adler-32 or a cut trailer.
   The port reads and checks the trailer. Both are refusals, in the allowed
   direction. Note it for the runner's mutation expectations: a mutant that
   flips an Adler byte is refused here and may be decoded by libspng.
4. **Output-size errors (§4 leaves the constant open; a note for the suite
   runner).** A stream that would produce more than `out.len` bytes fails
   `TruncatedInput` (the name misleads; puff returns 1 for "output full"). A
   complete stream that produces fewer bytes fails `TruncatedInput` on both
   entry points. §4 allows `IdatTooShort` or `TruncatedInput` for the second
   case. The libspng analogue is `SPNG_EIDAT_TOO_SHORT` (spng.c:1409), which
   `IdatTooShort` would match better on the stream path. No PngSuite corrupt
   file depends on it, as far as I can tell, so the runner's table should not
   assume either constant for this case until the manager chooses.
5. **The two compiler notes reproduce.** I ran both of Astra's reproducers at
   `369603c4`. The first gives `NITPICK-BORROW-015` as she says (a write
   through `s.p`, an optional `int32->`, against a view of `s.buf`; the
   diagnostic cites D-325, so it may be a deliberate conservative rule rather
   than a fault; I leave that to the compiler team). The second gives
   `NITPICK-TAINT-001` at `r.err`, as she says (the known DEF-399). I have no
   new compiler fault to add.

## Code against the contract and puff

- **Seam use (§3).** `pull` treats a zero from `idat_next` as the end and
  fails `IdatTooShort`; a short read is looped. Errors from `idat_next`
  (CrcMismatch, ChunkOrder, ChunkTooLarge, TruncatedInput) escape `refill`
  directly (the `Result` guard in `read_retry` covers only the bit read, so
  they are not swallowed). The bytes path fails `TruncatedInput` on an empty
  source.
- **Staging window (§4).** `refill` moves the unread bytes to the front,
  advances `base` by the old `pos`, and asks the source for the byte at
  `base + unread`; I checked that offset for the bytes path by hand and the
  one-byte and full-window seam runs confirm it. `read_window` lends only the
  filled prefix and writes the cursor back, so the atomic `br_take` and
  `huff_decode` (committing only on a match, confirmed in the bits review)
  can be retried after a refill. `read_retry` terminates: a take needs at most
  three bytes and `decreases` counts the window's unread bytes, which grow by
  at least one per refill; a failed read never occurs on a full window.
- **Consumed count.** `bitcnt` is 0..7 between calls (bits review), so the
  partial byte is already inside `pos`; `align_byte` before the trailer drops
  it as RFC 1951 requires, and the four trailer takes read exactly four whole
  bytes. `base + pos` is then the bytes consumed, over-refilled bytes
  excluded. The seam tests' trailing-garbage and second-stream cases confirm
  it, and so did every successful fuzz case.
- **Header.** CM = 8, CINFO ≤ 7, `(CMF·256 + FLG) % 31`, FDICT: all per
  RFC 1950 and §1's `BadZlibHeader`; checked before the first block.
- **`stored`.** Alignment, LEN, NLEN: `LEN + NLEN == 65535` is the same test as
  puff's `len != (~nlen & 0xffff)`, on 16-bit values. Mapped to
  `BadStoredLength` (puff −2) before the capacity check, as in puff's order.
  Bytes are copied from the window in order with a refill when it empties, so
  a stored block can span any number of windows.
- **`codes`.** puff's order is kept: decode a symbol; 256 ends the block;
  literal with a full output; length symbol above 285 is `BadCode` (puff −10)
  before any extra bits are read; extra bits; distance symbol (30–31 are
  `BadCode`); distance extra bits; `DistanceTooFar` (puff −11) before the
  capacity check; copy byte by byte from `o.pos - back`, so overlapping runs
  repeat as RFC 1951 needs. The tables `len_base`, `len_extra`, `dist_base`,
  `dist_extra` match RFC 1951 §3.2.5 entry for entry.
- **`fixed`.** The tables are built by an explicit call, not a lazy static
  (the contract's rule). The distance code is built over 32 symbols of
  length 5 (puff builds 30 and leaves it incomplete); the decoded symbols 30
  and 31 are refused `BadCode` just after. The only difference from puff is
  where on the last bits of input an input shortage shows up; the result is a
  refusal either way and zlib's too.
- **`dynamic`.** The mapping of all eleven puff errors is right:
  `TooManyCodes` (−3) checked after all three counts are read, as puff does;
  `BadLengthCode` (−4) unless the code-length code is `Complete` (all-zero is
  `Complete`, as in puff, and then fails when a symbol is read);
  `RepeatNoPrev` (−5); `RepeatOverflow` (−6) with the one running index so a
  repeat can cross from the literal to the distance lengths; `MissingEndBlock`
  (−9) checked before the tables are built, as puff does; `BadLitLengths` (−7)
  and `BadDistLengths` (−8) through `data_table`, which accepts `Complete`, or
  `Incomplete` with exactly one code of length 1, which is puff's
  `nlen != count[0] + count[1]` test (one code of length 1 and every other
  entry zero is exactly that condition; the all-zero distance table is
  `Complete`, which settles the open note of the bits review:
  `png_inflate` does rely on it, and Huffman-only streams from zlib exercise
  it and pass); `BadCode` (−10) from `huff_decode` while decoding.
  The code-length array is reused for the literal lengths, but the loop writes
  every index below `total` before anything reads it, so no stale value
  leaks.
- **Adler-32.** `a`, `b` accumulate per byte and reduce at 5552 pending bytes
  (zlib's NMAX, which keeps a uint32 from overflowing starting from reduced
  values); the final value is reduced again and compared with the big-endian
  trailer. Seam and fuzz cases cross the 5552 boundary many times.
- **Capacity.** Every write is preceded by a check: literal against
  `bytes.len - pos`, match length against the same, stored run length against
  the same. Nothing indexes `bytes` past the end, and no trap occurred in
  7,500 mutants or in either harness.

## Bits-review checks (the queue line's concrete items)

- **`huff_build` length lists**: every list is ≤ 316 long and holds only
  0..15. Fixed literal/length is 288, fixed distance 32; dynamic literal ≤ 286
  (`TooManyCodes` above), distance ≤ 30; the code-length list is 19, values 0..7
  (3 bits). Lengths read from the code-length code are `sym < 16`, so 0..15;
  a repeat of 16 copies a previous value, 17/18 write 0. No list can exceed
  the bounds.
- **`br_take` need**: the calls use 8, 1, 2, 3, 4, 5, 7 and the table's
  `len_extra` (0..5) and `dist_extra` (0..13). The maximum is 13, the contract's
  limit, reached only by distance symbols 28–29. Nothing calls it with a larger
  value.
- **The all-zero alphabet** relied on by `data_table`: confirmed above.

## Notes (none is a defect)

- `inflate` allocates the 8 KiB window and two 664-byte `Huff` tables on the
  stack: fine for the runtime's stack at both levels (all tests pass; 12 MB
  inputs behave).
- The block loop (`while (last == 0) unbounded`) ends on input exhaustion,
  because every block consumes at least three bits; a stream of endless empty
  stored blocks costs time linear in its size.
- At -O0 a 12 MB stream takes 30 s against 0.4 s at -O2. That is the
  compiler's unoptimised code, not a defect of the part.

## Delivery record

Queue line 31, **review: inflate**, delivered by Claude Sonnet 5.5 (Anthropic)
on 2026-12-04 in `png/reviews/inflate.md`. Verdict: SOUND for
`png/src/inflate/png_inflate.npk`; one fix round for the harness (finding 1).
The manager updates QUEUE.md.
