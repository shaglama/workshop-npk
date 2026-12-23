# DEFLATE inflater plan

Nitpick only. No C bridge in the port. The model is Frommi/miniz_oxide: a bit reader, block inflate, a compressor, and a zlib wrapper around raw DEFLATE. The reference is a zlib built inside `GROK_BUILD/.tools` and called by full path.

Gzip is later. This plan covers raw DEFLATE inflate (RFC 1951), the RFC 1950 zlib wrapper, and a compressor that emits stored or fixed-Huffman blocks.

## Modules

| Module | Owns |
|---|---|
| `checksum.npk` | Adler-32 (RFC 1950) and CRC-32 (ISO 3309 / zlib `crc32`). Takes a byte string and returns the 32-bit value. No file IO. |
| `inflate.npk` | Raw DEFLATE inflate. Owns the bit reader, the block loop, and the output bytes. First gate: stored blocks only. Later: fixed Huffman, then dynamic Huffman, then the 32 KiB window and length/distance copies. |
| `zlibwrap.npk` | RFC 1950. On inflate: CMF, FLG, header check, and the Adler-32 trailer, then `inflate`. On compress: CMF `0x78`, FLG `0x01`, the raw stream from `compress`, and the Adler-32 trailer from `checksum`. |
| `compress.npk` | Raw DEFLATE compress. Owns the bit writer, the match search, and the choice of a stored block or a fixed-Huffman block. |
| `deflate.npk` | Command line, file read, stdout write, and the exit status. Calls the modules. Does not parse or emit DEFLATE itself. |

## Errors

A helper that can fail returns a named error. The caller uses `relay` so the error stays the one the helper raised.

| Error | Meaning | Exit |
|---|---|---|
| `BadDeflate` | The stream is not a valid stored block for this gate: bad block type, LEN/NLEN mismatch, or a later block type before that decoder exists. | 4 |
| `Truncated` | The stream ends inside a block header or inside the stored bytes. | 5 |
| `E9` | An unexpected fault, such as a failed string copy. | 9 |

Usage is exit 2. A file that cannot be read is exit 3. A refused stream does not exit 9.

`checksum` does not fail on ordinary input. An out-of-bounds read is a trap, not a DEFLATE error.

No `wild` and no raw pointer arithmetic in the port unless a compile failure forces one. A forced case is recorded in `ISSUES.md`.

## Test gates

1. **Checksums.** Adler-32 and CRC-32 against the zlib reference on several lengths, including empty. Recorded in `output/runs.txt`.
2. **Stored blocks.** Inflate of raw stored DEFLATE: one block, a multi-block stream, an empty stored block, and a block whose LEN is 65535, the stored-length maximum. A second stream puts that 65535-byte block first and a short block after it, so the output spans that boundary. Byte-for-byte match against zlib raw inflate. Bad NLEN and a truncated stored block are refused. Recorded in `output/runs.txt`.
3. **Fixed Huffman.** Not this turn.
4. **Dynamic Huffman.** Not this turn.
5. **zlib wrapper.** CMF/FLG and Adler-32, after raw inflate is solid. Not this turn.
6. **Compressor.** Raw DEFLATE and the RFC 1950 wrapper. zlib inflates every output back to the input, and the Nitpick inflater does the same. Gzip is later.

The length boundary for gate 2 is 65535 bytes.
