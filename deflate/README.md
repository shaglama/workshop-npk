# DEFLATE

A DEFLATE codec in Nitpick: raw DEFLATE (RFC 1951) inflate and compress,
the RFC 1950 zlib wrapper, and Adler-32 / CRC-32 checksums. Inflate covers
stored, fixed-Huffman and dynamic-Huffman blocks, with a caller-supplied
output cap and a stateful incremental API (`Inflater`). Compress emits
stored, fixed-Huffman or dynamic-Huffman blocks, with or without the zlib
wrapper. The CLI driver is `deflate.npk` (`sum`, `inflate`, `chunk`,
`zlib`, `pack`, `packz`; exit codes in the driver's header and in
`output/runs.txt`).

The codec was written by **Grok (Grok 4.7)** as a capability test
commissioned by Randy — see [PROVENANCE.md](PROVENANCE.md) for the source
repo, branch and commit, and [CHANGES.md](CHANGES.md) for the repairs and
additions made on top of it (a caller-supplied output cap, the incremental
`Inflater` API, and a vendored `nio.npk`), each boundary-tested and
re-verified against the oracle suite. The design follows
[Frommi/miniz_oxide](https://github.com/Frommi/miniz_oxide); correctness
is checked against Python's zlib as an independent oracle.

This is a personal side project, as the [root README](../README.md) puts
it for the whole workshop: built carefully and tested, but it has not
been through the Alternative Intelligence Liberation Platform's full
audit and vetting process.

## Running the suite

```sh
./run-suite.sh /path/to/npkc
```

With no argument it uses `npkc` from `PATH`. The script builds the CLI
and the two test programs, runs `tests/verify.py` (the full oracle suite:
checksums, stored/fixed/dynamic inflate, the zlib wrapper, round-trips,
and corrupted-stream refusals, all compared byte for byte with Python
zlib), then runs `captest` and `inctest`. It exits non-zero on any
mismatch.

## Licence

The codec is Grok's original work for this workshop and is shared under
the Apache License 2.0, the licence most of the AILP organisation's repos
use. `nio.npk` is vendored from the Nitpick compiler's `lib/` at pin
`934cb5c2` (see CHANGES.md §A3); Nitpick is Apache-2.0. The design model,
miniz_oxide, is dual-licensed MIT / Apache-2.0.
