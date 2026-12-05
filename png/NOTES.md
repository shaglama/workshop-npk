# PNG + Inflate — project notes

## Divergences from libspng v0.7.4 (all deliberate or documented)

- **Any chunk's CRC mismatch is an error** (PLAN.md decision 3).
  libspng silently discards some ancillary chunks with bad CRCs.
- **The Adler-32 trailer is always read and checked.** libspng
  need not check it, so a trailer mutation may decode in libspng
  and is refused here.
- **Greyscale tRNS keys are masked to the bit depth** (PNG Third
  Edition §11.3.1.1). libspng 0.7.4 compares the unmasked key on
  its RGBA8 grey path (spng.c:3462), so a key with bits above the
  depth set gives different pixels there.
- **A file cut inside the IEND CRC is refused** (TruncatedInput).
  libspng 0.7.4 decodes it: its IEND path conflates SPNG_IO_EOF
  with -SPNG_CRC_DISCARD (both −1, spng.c:2440–2449).
- **Two-fault files can name a different error.** With an invalid
  filter byte and a bad IEND CRC, the port reports CrcMismatch
  (chunks_finish runs before rows assemble, as §8 orders);
  libspng reports the filter error, because it defilters inside
  spng_decode_image before the tail is read. Both refuse.

## The memory case (driver review F2, 2026-12-05)

At this pin a `List` allocation cannot fail as an error, so a
file the limits accept can still trap `HeapOom` if the process
cannot supply the memory the decode needs — under the default
limits at most about 192 MiB at peak (PLAN.md's worst case).
The default pixel limit was lowered (2^26 → 2^24) on
management's direction to bound that case; `decode_with` limits
are the caller's promise about their own memory. A formal
language decision (opened 2026-12-05) covers fallible
allocation operations; when it lands, this section is revisited.
