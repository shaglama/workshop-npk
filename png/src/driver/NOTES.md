# Driver part

`png_driver.npk` implements `INTERFACES.md` §8. It opens and validates
the PNG before allocating the filtered and RGBA8 lists at their exact
lengths. Inflate writes into the filtered list. The driver then drains
and validates the chunks through IEND before assembling the rows.
Each stage relays its error immediately. Managed locals release the
buffers on failure and transfer the pixel list to the caller on success.
[libspng licence](../../LICENSES/libspng.LICENSE)

`decode` uses the plan's default dimension and pixel limits. `decode_with`
passes the supplied limits to `chunks_open`, which checks that both sizes
fit in `int64`. If raised limits would require a list larger than the
pin's 2^47-byte allocation ceiling, the driver returns `OverLimit` before
allocating either list.

## Harness

Run `sh png/src/driver/check.sh` from the repository root. It links the
real chunks and Inflate modules and uses a test double at the rows seam
because this checkout has the rows signature stub. The double checks the
exact handoff lengths and filtered bytes for both straight and Adam7
fixtures. Both decoded RGBA8 outputs match libspng v0.7.4 with
`SPNG_DECODE_TRNS`. The harness also checks independent returned images,
preservation of the borrowed input, default and custom limits, and error
precedence through IEND. It repeats each of the three post-allocation
failure paths 128 times under a 24 MiB address-space limit to catch a leak
of either image buffer. The `--integrated` switch uses the checkout's row
assembler once it is available.

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
driver_check (rows-probe) -O0: 21 cases passed
driver_check (rows-probe) -O2: 21 cases passed
```

## Delivery record

Queue line 53, **driver part**, delivered by Sol (OpenAI, `gpt-6.2-sol`) on
2026-12-04 in `png/src/driver/`.
