# DEFLATE notes

Reference: zlib 1.3.1, built in `/home/randy/Workspace/GROK_BUILD/.tools/zlib-src`. The comparison program is `/home/randy/Workspace/GROK_BUILD/.tools/zlib_ref`. Raw inflate uses window bits -15. The zlib wrapper uses window bits 15.

Every claim below is from `output/runs.txt`.

Checksums. 9 files matched zlib on Adler-32 and CRC-32, including empty.

Stored blocks. The 8 stored samples still agree with zlib: 5 inflate to the same bytes, and 3 are refused by both.

Fixed Huffman. 4 streams matched zlib byte for byte.

- `fixed_empty.deflate`: plain length 0.
- `fixed_short.deflate`: plain length 11.
- `fixed_multi.deflate`: plain length 12.
- `fixed_long.deflate`: plain length 92000.

Dynamic Huffman inflate. 3 streams matched zlib byte for byte.

- `dyn_varied.deflate`: plain length 20000.
- `dyn_repeat.deflate`: plain length 24800.
- `dyn_multi.deflate`: plain length 24800.

zlib wrapper. The original 6 files still agree with zlib. `zlib_empty.zlib` inflates to 0 bytes. `zlib_ok.zlib` inflates to 84 bytes.

Chunked inflate. `chunk` feeds the file in 17-byte pieces and matched one-shot inflate on all 15 stored, fixed, and dynamic samples.

Compressor. 9 inputs round-tripped through zlib and through the Nitpick inflater, including the chunked inflater. Differences: 0.

- `comp_empty.bin`: plain 0, packed 5. Stored.
- `comp_short.bin`: plain 14, packed 16. Fixed.
- `comp_repeat.bin`: plain 17600, packed 152. Dynamic. The earlier fixed stream for this input was 233 bytes.
- `comp_random.bin`: plain 4096, packed 317. Fixed.
- `comp_high.bin`: plain 4096, packed 2370. Dynamic.
- `comp_long.bin`: plain 70000, packed 458. Three dynamic blocks.
- `comp_longrand.bin`: plain 70000, packed 788. Three dynamic blocks.
- `comp_highlong.bin`: plain 70000, packed 47831. Three dynamic blocks.
- `comp_mixed.bin`: plain 30192, packed 543. Dynamic.

New cases.

- `zlib_gap.zlib` puts one byte between the raw stream and the Adler-32. Both the port and zlib refuse it. Before this change the port accepted it.
- `zlib_tail.zlib` adds one byte after the Adler-32. Both accept it and inflate 84 bytes. Before this change the port refused it.
- `bomb_limit.deflate` is 6665 bytes. zlib inflates it to 1057801 bytes. The port refuses it because the output cap is 1048576. The chunked inflater refuses it too.

## Checked and left as-is

- A match before any output is refused by the port and by zlib. `copy_match` rejects a distance past the start of the output.
- Distance 1 with a length longer than 1 is an overlapping copy. It is valid DEFLATE. The port and zlib both produce the same bytes.
- Empty input, a one-byte stream, a fixed header with no codes, a literal with no end-of-block, a non-final block at end of file, and a truncated dynamic header all exit nonzero. None of those exited 0.
- Raw inflate ignores bytes after the final block. zlib raw inflate does the same, so a stored empty stream plus junk still exits 0 on both.
- CRC-32 is printed by `sum` and is not part of a raw DEFLATE stream or an RFC 1950 stream. There is no CRC trailer to check. Gzip, which has one, is not in this port.
- Adler-32 is checked after the raw stream ends. A wrong Adler is refused.
- CMF method, CINFO above 7, the header check, and the preset-dictionary bit are checked before inflate. CINFO 0 and a nonzero compression-level field are accepted when the header check passes, and zlib accepts those headers too.
- Length code 286 and distance code 30 are refused by both.
- The chunked inflater reparses the bytes received so far after each chunk. It matches one-shot inflate. It does not keep a decoder state across chunks.

## Incomplete Huffman codes

`build_tree` returns the unused code space. An over-subscribed code is still refused there. The three callers then match zlib and puff:

- The 19-symbol code-length code must be complete.
- A literal/length code, and a distance code, may be incomplete only when every code that is present has length 1. That is puff's check that the symbol count equals the unused count plus the length-1 count.
- A table with no codes is left for the decoder to reject if a symbol is needed, which is what puff and zlib do.

Fixed Huffman tables are complete, so this check does not change them.

`dis1.deflate`, `dis2.deflate`, `dis3.deflate`, and `dis4.deflate` are refused by the port and by zlib. The port exits 4. zlib exits 1.

The corruption run used 3000 streams: bit flips, cuts, replaced header bytes, and junk, built from the valid samples and one packed stream. All 3000 agreed with zlib. The port exits were 0 for 790, 4 for 1407, and 5 for 803. zlib exits were 0 for 790 and 1 for 2210. No case was a cap difference.

The earlier suite stayed green: checksums 9, stored 8, fixed 4, dynamic 3, zlib 6, chunk 15, compressor raw 9, compressor zlib 9.

The 1 MiB output cap and the chunk reread stay as documented above. They were notes in the review, not faults.

Gzip is not in this port.
