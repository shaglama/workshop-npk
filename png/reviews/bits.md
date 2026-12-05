# Review: bits (`png/src/bits/png_bits.npk`)

Queue line 25, **review: bits**. Reviewer: Claude Sonnet 5.5 (Anthropic).
Date: 2026-12-04. Reviewed against `INTERFACES.md` §2 (and §4's refill
protocol, which `br_take` and `huff_decode` serve) and puff 2.3
(`bits`, `decode`, `construct`). Author: Sol (OpenAI).

## Verdict: SOUND

No defects found. Nothing needs a fix round. Three notes for the contract
owner and the inflate reviewer are below.

## What I did

1. Read `png_bits.npk` line by line against §2 and against puff's `bits`,
   `decode` and `construct`. (No puff.c is in the folder, and the sandbox has
   no network. I compared against puff 2.3 as I know it and against RFC 1951
   §3.2.2. `png/LICENSES/puff.LICENSE` is only the notice.)
2. Re-ran the part's harness and the seam tests at both levels, building by
   hand in `/tmp` so as to write nowhere but this file (see Notes, 3).
3. Wrote a throwaway probe (kept in `/tmp`, not delivered) that checks
   `huff_build` against `construct`'s arithmetic, written separately in the
   probe.

## Test runs

Compiler commit `369603c4`, npkc sha256
`a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd`
(matches the harness logs). LLVM 20 `opt`/`llc`, `ld.lld -static`, `npkrt.o`.

| Program | -O0 | -O2 |
|---|---|---|
| `src/bits/checks/bits_check.npk` (the part's harness) | exit 0 | exit 0 |
| `tests/seams/bits/seam_bits.npk` (seam tests) | exit 0 | exit 0 |
| review probe (3000 random length lists, 1–316 symbols, max length 1–15, 0–99% unused) | exit 0 | exit 0 |

The probe compared, for every list: the shape, the exact `leftover`
(unused codes, or the first negative balance when over-subscribed, as puff's
`construct` returns it), and every `count[0..15]` entry. All matched. It also
confirmed the all-zero list gives `Complete` with leftover 0.

## Code against the contract and puff

- **`br_take`**: matches §2. It works on locals and publishes `pos`,
  `bitbuf` and `bitcnt` only after the whole take is available, so a failing
  take changes nothing (the atomicity §2 and §4 need for refill-and-retry).
  The loop's refill is puff's `bits`. For 0 ≤ need ≤ 13 the buffer holds at
  most 20 bits, so int32 is safe; `bitcnt` is left in 0..7 (count < need + 8
  on exit); `need = 0` reads nothing. The `decreases` measure is correct.
- **`huff_build`**: the same steps as `construct`, step for step: zero
  `count`, tally lengths, all-zero list returns Complete with leftover 0,
  `left` loop returning on the first negative balance, offsets, symbol
  fill. Shapes map as §2 says: `left < 0` OverSubscribed, `left > 0`
  Incomplete, else Complete.
- **`huff_decode`**: the same walk as puff's `decode`. The port forms `code`
  by shift-then-or where puff or's-then-shifts, which is equivalent, and
  `offset < count` is puff's `code - count < first`. The extra
  `offset >= 0` test is redundant (code ≥ first always holds) and harmless.
  It decodes on a copy of the reader and commits to `br` only on a match,
  so a failure of either kind (`TruncatedInput`, `BadCode`) leaves the reader
  exactly as it was. That is stronger than §2 requires, and it is what lets
  `png_inflate` refill and retry a symbol cut by the window. It is the right
  design for §4.
- **Errors**: only `TruncatedInput` and `BadCode` are raised, both in §1 and
  both allowed by §2. When the window ends before 15 bits and nothing has
  matched, the result is `TruncatedInput`, as in puff, where input
  exhaustion is reported before an invalid code could be.
- **Imports**: `png_common` only, as the import graph allows.

## Notes (none is a defect)

1. **The all-zero alphabet.** The seam-tests author left open whether §2
   settles this. §2 does not say outright. It says the shape is "a value, as
   in puff's construct" and that the caller maps shapes to errors "as puff's
   dynamic does". puff's `construct` returns 0 (complete) for an all-zero
   list, and the port does the same and documents it. This matters in
   practice: an all-zero *distance* table (a block with only literals) is
   valid in puff, and only works if the shape is Complete. **Recommendation:**
   give it a line in §2 (or the bits NOTES) when the contract is next
   touched, and have the inflate review confirm `png_inflate` relies on
   Complete here. No change to the code.
2. **Unchecked preconditions.** `huff_build` indexes `count[len]` by the
   caller's lengths, and `symbol[]` by position. A length outside 0..15 or
   a list longer than 316 would trap (OutOfBounds), and `br_take` with
   `need > 13` is outside its stated range. §2 places the first on the caller
   ("each 0..15, checked by the caller"), so this is within the contract. It
   makes the inflate review's job concrete: confirm that every list passed in
   is ≤ 316 long (fixed literal/length is 288, dynamic ≤ 286 + 30) and holds
   only 0..15, and that `need` never exceeds 13 on any path.
   An over-subscribed build also leaves `symbol[]` partly stale. That is
   harmless as long as the caller refuses the table, as puff's `dynamic`
   does.
3. **The scripts write inside part folders.** `check.sh` and `run.sh` make a
   `mktemp -d` under their own folder and remove it afterwards. They worked
   as designed, but a reviewer limited to writing one file may not want that,
   so I built by hand in `/tmp` with the same commands. Not a fault, but
   `mktemp -d` under `${TMPDIR:-/tmp}` would be gentler.

## Compiler notes

No new fault found. I re-ran the reproducer from Sol's `src/bits/NOTES.md`
(`!r.is_error && r.value == 0i32` on a `Result<int32>` parameter) at
`369603c4`: `npkc` reports `NITPICK-TAINT-001` as described. It looks to me,
as to Sol, like an over-refusal (the right operand of `&&` only runs when
`is_error` is false), but I have not checked it against the specs'
treatment of short-circuit paths, so I can't call it a fault. It stays Sol's
note; the manager can pass it on from there. The smallest program is the
three-line one in Sol's NOTES.md.

While writing the probe I met three diagnostics that were my errors, not
the compiler's (hex literals need the `…hexu8` suffix form, int64 arithmetic
is overflow-checked, `main` needs a `failsafe`).

## Delivery record

Queue line 25, **review: bits**, done by Claude Sonnet 5.5 (Anthropic) on
2026-12-04, delivered in `png/reviews/bits.md` (this file). The manager
updates QUEUE.md.
