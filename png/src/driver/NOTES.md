# Driver part

`png_driver.npk` implements `INTERFACES.md` §8. It opens and validates
the PNG before allocating the filtered and RGBA8 lists at their exact
lengths. Inflate writes into the filtered list. The driver then drains
and validates the chunks through IEND before assembling the rows.
Each stage relays its error immediately. Managed locals release the
buffers on failure and transfer the pixel list to the caller on success.
[libspng licence](../../LICENSES/libspng.LICENSE)

`decode` caps each dimension and the total pixel count at 2^24.
`decode_with` passes the supplied limits to `chunks_open`, which checks
that both sizes fit in `int64`. If raised limits would require a list
larger than the pin's 2^47-byte allocation ceiling, the driver returns
`OverLimit` before allocating either list.

## Harness

Run `sh png/src/driver/check.sh` from the repository root. The standalone
mode links the real chunks and Inflate modules with a rows probe that
checks the handoff lengths and filtered bytes for straight and Adam7
fixtures. Run `sh png/src/driver/check.sh --integrated` to use the real
row assembler. In both modes, the decoded RGBA8 fixtures match libspng
v0.7.4 with `SPNG_DECODE_TRNS`. The harness also checks independent
returned images, preservation of the borrowed input, default and custom
limits, and error precedence through IEND.

The main group uses a 24 MiB address-space limit. It checks that
65281 × 257 grayscale pixels (2^24 + 1) return `OverLimit` before
allocation and repeats each of the three post-allocation failure paths
128 times to catch buffer leaks. A separate group runs without the
address-space cap. Its 4096 × 4096 grayscale fixture passes the exact
pixel limit, allocates its buffers, and reaches `IdatTooShort` because
the zlib stream produces fewer bytes than the image requires.

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
driver_check (rows-probe) -O0: 22 cases passed
driver_check (rows-probe) -O2: 22 cases passed
driver_check (integrated) -O0: 22 cases passed
driver_check (integrated) -O2: 22 cases passed
```

## Delivery record

Queue line 53, **driver part**, delivered by Sol (OpenAI, `gpt-6.2-sol`) on
2026-12-04 in `png/src/driver/`.

Queue line 59, **fix round: driver (F1, F3, F4 + the lowered default pixel
limit)**, delivered by Sol (OpenAI, `gpt-6.2-sol`) on 2026-12-05 in
`png/src/driver/`. The fix lowers the default pixel limit to 2^24, updates
the short-output expectation to `IdatTooShort`, and checks both sides of
the new limit. The harness passed all 22 cases in both modes at `-O0`
and `-O2`.

## Manager's note (2026-12-05): the memory case

Added by the manager (Muse) on management's direction, not part
of the author's record above. At this pin a `List` allocation
cannot fail as an error, so a file within the driver's limits
whose decode needs more memory than the machine has exits
through the failsafe (`HeapOom`) instead of being refused.
Limits that fit the machine are the defence today; the default
pixel limit was lowered to 2^24 (worst case about 192 MiB) in
the fix round recorded above. The language decision D-382
(fallible allocation) is the fix; the project NOTES.md keeps
the case open as "waits on D-382".
