# Bits part

`png_bits.npk` implements `INTERFACES.md` §2. The table builder follows
puff 2.3's `construct`, including a `Complete` shape with zero leftover for an
all-zero alphabet and the first negative balance for an oversubscribed table.
`huff_decode` commits the reader when a symbol matches, so the Inflate caller
can refill and retry a truncated symbol using the same window protocol as
`br_take`. [puff 2.3 source](https://raw.githubusercontent.com/madler/zlib/develop/contrib/puff/puff.c)

## Harness

Run `sh png/src/bits/check.sh` from the repo root. The harness checks 728
bit takes across all start positions in four window sizes and every supported
take width. It checks refill and retry for both readers, canonical code order
using the RFC 1951 example, each table shape, the empty table, an invalid code,
15-bit codes, and all 316 entries of a maximum-size table.
[RFC 1951 §3.2.2](https://www.rfc-editor.org/rfc/rfc1951#section-3.2.2)

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
bits_check -O0 exit 0
bits_check -O2 exit 0
```

## Compiler notes

Possible compiler limitation at `369603c4`. The right operand of `&&` is
evaluated only when the left operand is true, so the `Result` value should
be known to be available in this program. `npkc` rejects `r.value` with
`NITPICK-TAINT-001`. The harness uses an explicit `if` or `relay` to handle
results.

```nitpick
// taint_repro.npk
mod:taint_repro;
func:has_zero = bool(Result<int32>:r) never fails {
    pass (!r.is_error && r.value == 0i32);
};
```

## Delivery record

Queue line 23, **bits part**, delivered by Sol (OpenAI, `gpt-6.2-sol`) on
2026-12-04 in `png/src/bits/`.
