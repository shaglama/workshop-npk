# Common seam tests

`encoding_seam.npk` checks pack and unpack independently. The runner builds
the wire fixtures from the field widths, order, endianness and tags in
`INTERFACES.md` §1. The suite checks the bytes emitted by pack and every
field returned by unpack. It covers empty lists, all six entry kinds,
signed entry IDs, empty and binary payloads, each member flag, and record
order. The default count and payload fixtures cover a 32-entry batch
(928 bytes of headers), a 64-member list (512 bytes), and a 1 MiB payload
that reaches the end of its record exactly.

Malformed cases cover incomplete first records, partial records after a
valid prefix, unknown kind tags, noncanonical values in each boolean byte,
and payload lengths beyond the remaining buffer. The bounds cases include
a one-byte overrun at 1 MiB, `-1`, and `INT64_MAX`. A successful decode,
including a partial list, fails the check. A runtime trap has a separate
exit from a returned error.

`rng_seam.npk` compares 64 draws from each of five seeds with a freshly
seeded instance. Seeds include zero, both signs, and the signed 64-bit
endpoints. Every draw must be in `[0, bound)` for the supplied bound, from
1 through `INT64_MAX`. The runner compares the full 320-draw traces across
builds. The oracle specifies neither a sequence of numbers nor a generator
algorithm.

Each suite has one marked control that asks for an incorrect value. The
encoding control expects wire tag 1 for a Normal entry. The RNG control
expects a draw of 1 when the bound is 1. Each must reach exit 90.

## Verification

From the repository root, run `python3 raft/tests/seams/common/check.py --stub`
for the shipped declarations. Run the same command without `--stub`
for `raft/src/common/raft_common.npk`, or use `--module PATH` for another
checkout. Strict runs require all 15 malformed cases to return a rejection.
The stub run reports the known misses individually as `STUB GAP`.

The pin is `9fab569036381c02683ecfc3f42877abb821b92e`. Both programs were
built with `pin/npkc`, assembled with LLVM 20.1.2 (`llc-20 -O0`, and
`opt-20 -O2` followed by `llc-20 -O2`), then linked with `ld.lld-20 -static`
and `pin/npkrt.o`. The runner stages `pin/lib` alongside the programs and
cleans its build directory after the run.

| Stub run | `-O0` | `-O2` |
|---|---:|---:|
| Valid encoding cases | 6 passed | 6 passed |
| Malformed cases | 15 stub gaps | 15 stub gaps |
| Same-seed RNG and range checks | Passed | Passed |
| Planted controls | Both exited 90 | Both exited 90 |

The 320 draws matched across builds. The stub run exited 0. A strict
run pointed at the stub exited 1 with the same 15 malformed cases failing
per level. Ten returned success for malformed input, four trapped on
bounds, and the `INT64_MAX` length trapped on the allocation request.
The production module was absent from this checkout.

```text
npkc   ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o 9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

## Contract gaps

- Section 1 gives the wire format but omits pack/unpack declarations and
  the malformed-input error identity. Its F5 reference leaves the codec
  outcome unspecified. The tests compile with the stub's four helper
  names and argument types. They interpret fail-closed unpack as a
  returned `Result` error and accept any error identity for now. The
  stub declares both unpackers `never fails`.
- `Limits` supplies fields and defaults and `OverLimit` promises refusal
  before allocation. Section 1 identifies no callable boundary that
  receives the `Limits` and applies them. The tests exercise the wire
  arithmetic, including exact consumption and a declaration past the
  available bytes. Valid-but-oversized inputs need a callable contract
  before these policy checks can run.

| Limit | At the default | First value above it |
|---|---:|---:|
| Batch count, with empty payloads | 32 entries, 928 encoded bytes | 33 entries, 957 encoded bytes |
| Entry payload | 1,048,576 bytes | 1,048,577 bytes |
| Snapshot bytes | 16,777,216 bytes | 16,777,217 bytes |
| Member count | 64 records, 512 encoded bytes | 65 records, 520 encoded bytes |

The payload overrun test above supplies only 1,048,576 bytes, so its
rejection is evidence about wire length checking. An oversized input
with all its bytes present, aggregate sizing, and rejection before
allocation remain unverified.

## Compiler notes

**POSSIBLE FAULT — documented `cstring` conversion unavailable at `9fab5690`.**
The pin's `TYPE_REFERENCE.md` §§3.2–3.2.1 says `to_string(cstring)` copies
to `string`. `BUILTIN_REFERENCE.md` omits the operation. Save this as
`repro_cstring.npk` and run `pin/npkc repro_cstring.npk -o repro_cstring.ll`.
The documented conversion would compile. The pin stopped before IR emission
with ``NITPICK-RESOLVE-002 repro_cstring.npk:3:13: cannot find `to_string` in this scope``.

```nitpick
mod:repro_cstring;
func:main = int32(cstring[]:argv) {
    discard(to_string(argv[0i64]));
    exit 0i32;
};
```

## Delivery record

Queue line 52, **seam tests: common**, delivered by Sol (OpenAI, GPT-6
Codex) on 2026-12-10 in `raft/tests/seams/common/` (`encoding_seam.npk`,
`rng_seam.npk`, `check.py`, and `NOTES.md`).
