# Filter review

**Verdict — SOUND for `png_filter`.** Both suites passed at `-O0` and
`-O2`. One harness defect can hide a row mismatch. A rerun with a fixed
failure status confirmed that all rows in the delivered harness match.

## Contract and libspng comparison

Reviewed the Nitpick module against §6 and the generic code in the supplied
libspng v0.7.4 source archive, tag commit
`5c2183e3e81bf9d989dce3162cd903f986ef9c6e`. The archive hash matches
`ref/libspng/BUILD.txt`. The libspng line numbers below refer to
`spng/spng.c` in that archive.
[INTERFACES.md §6](../INTERFACES.md#6-png_filter--unfilter-and-unpack-png-team)

- `unfilter` checks the filter byte before any write, returns `BadFilter`
  for 5–255, and leaves the filter byte intact. libspng checks the first
  and subsequent filter bytes in its decode path (lines 3983–3990 and
  3232–3239). Nitpick's checks sit at the point where §6 consumes the byte.
  [Nitpick source](../src/filter/png_filter.npk#L27)
- None leaves the row as read. Sub uses the reconstructed byte one
  `bpp` back, Up adds the byte above, and Average floors the sum of left
  and above divided by two. Paeth uses the same distances and the same
  left, above, upper-left tie order. The first pixel has zero left and
  upper-left bytes, and an empty `prev` supplies the all-zero previous
  row that libspng uses at the start of each pass. The final mask gives
  the same modulo-256 result as the C byte assignment (lines 1425–1445,
  1460, 1492–1537, and 3241–3245).
  [Nitpick source](../src/filter/png_filter.npk#L8)
- `unpack` yields raw 1-, 2-, and 4-bit samples from the most significant
  bits first, matching `unpack_scanline` and its sample iterator (lines
  485–514 and 1983–1996). With sufficient buffers it writes exactly
  `n_samples`, leaving padding slots untouched. Clamping the count to both
  buffers keeps the reads and writes in bounds. The pin's slice length
  ceiling of 2^47 keeps the available-bit calculation within `int64`.
  [Nitpick source](../src/filter/png_filter.npk#L62)
- The signatures, sole `png_common` import, and borrowed slices agree with
  §6. The documented behavior for an empty row, a short nonempty previous
  row, and `bpp < 1` covers out-of-contract calls. The rows caller supplies
  a positive `bpp` and either a full previous data row or an empty slice at
  each pass start. [Rows call site](../src/rows/png_rows.npk#L126)

## Harness finding

`check_unfilter` reports a byte mismatch as `100 + cases`, and `main`
uses that value as its process exit status. Linux only exposes its low
eight bits to the shell. A mismatch at zero-based case 156 therefore exits
with shell status 0, as do 18 later cases spaced 256 cases apart. Reserve a
fixed nonzero status below 256 for this check. The part notes also
undercount this loop. It checks 4,800 rows (6 byte strides × 5 filters ×
2 previous-row states × 40 lengths × 2 byte distributions).
[Mismatch branch](../src/filter/checks/filter_check.npk#L88)
[Entry point](../src/filter/checks/filter_check.npk#L193)

To verify the finding, I flipped the low bit of the first expected data
byte only at case 156 in a scratch copy. The original status calculation
reported success at both levels. Replacing the mismatch return with
`pass 3i32;` made the injected mismatch report status 3 at both levels.
The same fixed-status harness with the original expected bytes passed
at both levels.

## Test runs

Compiler pin `369603c4`. `npkc` SHA-256
`a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd`.
LLVM 20.1.2 and the pinned `npkrt.o`.

| Program | `-O0` exit | `-O2` exit |
|---|---:|---:|
| Delivered `filter_check.npk` | 0 | 0 |
| Delivered `seam_filter.npk` (29 cases) | 0 | 0 |
| Scratch harness with fixed mismatch status | 0 | 0 |
| Scratch harness with injected mismatch and original status calculation | 0 (masked) | 0 (masked) |
| Scratch harness with injected mismatch and fixed status | 3 (expected) | 3 (expected) |

I used the build commands from the part and seam scripts in `/tmp`.
For each program, `pin/npkc <source> -o <ir>` emitted LLVM IR, and
`llc-20 -O0 -filetype=obj -relocation-model=static` built the unoptimized
object. The optimized build ran `opt-20 -O2` before
`llc-20 -O2 -filetype=obj -relocation-model=static`. I linked each
object with `ld.lld -static` and `pin/npkrt.o`, then ran each executable.

## Compiler notes

No new suspected compiler fault. The earlier large-array compile-time
report in the part notes was outside these reruns.

## Delivery record

Queue line 44, **review: filter**, delivered by Sol (OpenAI) on
2026-12-04 in `png/reviews/filter.md`. The manager updates the queue.
