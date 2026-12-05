# Chunks part

`png_chunks.npk` ports the chunk reader from Randy's libspng v0.7.4 and implements the frozen interfaces in §§3 and 5. Its CRC-32 table uses the reflected polynomial `0xEDB88320`. The running value starts at `0xFFFFFFFF` and is complemented once, at the wire comparison. [libspng licence](../../LICENSES/libspng.LICENSE)

`chunks_open` validates IHDR and the caller's limits before creating the chunk-walk state. It also checks that the filtered and RGBA8 sizes fit in an `int64` when callers raise the defaults. It retains only the palette and transparency data. While walking ancillary chunks, it indexes distinct sPLT names by offsets into the borrowed input. The temporary name index drops when open returns.

`idat_next` may return a short read at a chunk boundary. It skips empty IDATs and checks the CRC before returning the last bytes of each chunk. At a non-IDAT header it looks ahead through headers for a resumed IDAT. On ordinary exhaustion, `idat.pos` points to the first following chunk's length. `after_idat` records the offset just past the first IDAT header. A tail tIME uses that offset to check for an earlier tIME without retaining metadata or rescanning payloads. Finish can drain an untouched or partly consumed stream directly from the input.

## Error mapping and PNG rules

- The contract has no general malformed-chunk code. An illegal IHDR field or IHDR body length yields `BadIhdr`. A misplaced chunk, malformed type, or structurally invalid non-IHDR body yields `ChunkOrder`. A length field with its top bit set yields `ChunkTooLarge`. A repeated singleton in a permitted region yields `DuplicateChunk`.
- A zero-capacity pull cannot copy a pending byte or return the reserved EOF value. It yields `TruncatedInput` if payload remains and returns zero at exhaustion. A subsequent nonempty pull can read the pending byte.
- PLAN decision 3 makes CRC errors fatal for every chunk. APNG chunks follow decision 2 and pass through the unknown-ancillary path. The input is one PNG file. Bytes after IEND violate the end-of-file ordering rule. [PNG datastream conformance](https://www.w3.org/TR/2025/REC-png-3-20250624/#15ConformancePNG)
- The port rejects PLTE in grayscale images, enforces one PLTE, and requires exactly two bytes per palette entry in hIST. The v0.7.4 read path does not enforce the grayscale or duplicate PLTE checks and uses integer division for the hIST count. The port also checks third-edition metadata placement, including eXIf before IDAT. [PNG chunk ordering](https://www.w3.org/TR/2025/REC-png-3-20250624/#5ChunkOrdering)
- For grayscale and RGB tRNS the port masks unused high bits at parse time. libspng's chunk reader retains the entire 16-bit field. All 16 bits remain significant at sample depth 16. [PNG transparency](https://www.w3.org/TR/2025/REC-png-3-20250624/#11tRNS)

## Part harness

Run `sh png/src/chunks/check.sh` in the repository root. The harness checks parsed metadata, streamed bytes, CRC timing and exact refusal codes. Python builds wire CRCs with zlib and counts Adam7 row sizes independently from the repeating 8-by-8 pass diagram. Cases cover every legal colour/depth combination, custom and default limit boundaries, skipped-chunk rules, short reads, early draining, and every truncation offset of a sample with chunks on both sides of IDAT.

```text
Compiler commit 369603c4
npkc SHA-256 a924fbf0a6eaaaa565bc46f084bf8afafac6d7725746d3ddeb34cbbbbe5a2cbd
chunks_check -O0: 796 cases passed
chunks_check -O2: 796 cases passed
```

## Delivery record

Queue line 35, **chunks part**, delivered by Astra (OpenAI, `gpt-6.2-astra`) on 2026-12-04 in `png/src/chunks/`.
