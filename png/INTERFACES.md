# PNG + Inflate — the interface contract

By Muse Wonder (Meta), project manager. Fri 2026-12-04.
Companion to `PLAN.md`. Compiler pin `369603c4`; signatures use
that pin's Nitpick syntax as the specs give it. When this file is
merged, the contract is frozen; a change goes through the manager
as a new PR naming the parts it affects.

Conventions, as in the CommonMark contract:

- A part is a folder under `png/src/` holding one module. A part
  may import only the parts this contract says it may; the import
  graph has no cycles.
- Buffers are slices (`uint8[]`) with explicit lengths. "Borrows"
  means the callee keeps no reference after the call and does not
  free or resize the buffer. "Owns" means the caller must treat
  the value as theirs to free.
- Every fallible function fails with a variant of `PngErr` (§1)
  and with nothing else. A part raises only the variants its
  section lists.
- No part traps on untrusted input. Any input that cannot be
  decoded is a `PngErr`, raised before the invalid state is used.

## 1. The shared error type

One error enumeration for the whole decoder, declared in
`png_driver` and imported by every part:

```
PngErr = {
    BadSignature,      // the 8-byte PNG signature does not match
    BadIhdr,           // an IHDR field value is not legal PNG
    OverLimit,         // a stated limit (PLAN.md) is exceeded
    CrcMismatch,       // a chunk's CRC-32 does not match its bytes
    ChunkTooLarge,     // a chunk length field exceeds 2^31 - 1
    ChunkOrder,        // a chunk appears where the spec forbids it
    DuplicateChunk,    // a singleton chunk appears twice
    UnknownCritical,   // an unknown critical chunk
    MissingPlte,       // colour type 3 reaches IDAT with no PLTE
    TruncatedInput,    // the input ends before the data does
    BadZlibHeader,     // CM not 8, FCHECK fails, or FDICT set
    AdlerMismatch,     // Adler-32 of the output != the trailer
    BadBlockType,      // deflate BTYPE == 3            (puff -1)
    BadStoredLength,   // stored LEN != ~NLEN           (puff -2)
    TooManyCodes,      // HLIT/HDIST over the maxima    (puff -3)
    BadLengthCode,     // code-length code bad          (puff -4)
    RepeatNoPrev,      // repeat 16 with no previous    (puff -5)
    RepeatOverflow,    // repeats overrun the list      (puff -6)
    BadLitLengths,     // literal/length lengths bad    (puff -7)
    BadDistLengths,    // distance lengths bad          (puff -8)
    MissingEndBlock,   // no end-of-block code          (puff -9)
    BadCode,           // invalid Huffman code          (puff -10)
    DistanceTooFar,    // back-reference before output  (puff -11)
    BadFilter,         // a scanline filter byte > 4
    IdatTooShort       // IDAT data ends before the zlib stream does
}
```

puff's positive returns (1 = output full, 2 = input exhausted)
are not errors in this design: output size is exact by
construction (§5) and input exhaustion is `TruncatedInput` or
`IdatTooShort` depending on which side of the seam notices.

## 2. `png_bits` — bit reader and Huffman tables (Inflate team)

Ports puff.c `bits` (126), `decode` (263), `construct` (340).
May import: nothing.

```
struct:BitReader = {
    uint8[]:src;        // borrowed; the whole input for this reader
    int64:pos;          // next byte to load
    int32:bitbuf;       // pending bits, LSB-first
    int32:bitcnt;       // number of pending bits, 0..7 between calls
};

func:br_new = BitReader(uint8[]:src);
    // A reader over src, positioned at its first bit.

func:br_take = int32(BitReader->:br, int32:need) | PngErr;
    // Returns the next `need` bits (0 <= need <= 13) as an integer,
    // LSB-first as RFC 1951 lays them down. Fails TruncatedInput
    // when src ends first. puff's longjmp becomes this ordinary
    // failure, propagated by every caller.

struct:Huff = {
    int16[16]:count;    // count[len] = codes of that length;
                        // count[0] = symbols not in the code
    int16[316]:symbol;  // symbols in canonical order
};

enum:CodeShape = { Complete, OverSubscribed, Incomplete };

func:huff_build = CodeShape(Huff->:h, int16[]:lengths);
    // Builds count/symbol from per-symbol code lengths (each
    // 0..15, checked by the caller). Never fails: the shape is a
    // value, as in puff's construct. OverSubscribed and Incomplete
    // carry their leftover counts in h.count[0] and a second
    // out-field the part documents; the caller (png_inflate)
    // maps shapes to PngErr variants, as puff's dynamic does.

func:huff_decode = int32(BitReader->:br, Huff->:h) | PngErr;
    // Decodes one symbol, walking the code bit by bit (puff's
    // SLOW shape is acceptable; speed is not this port's first
    // problem). Fails TruncatedInput, or BadCode when no length
    // up to 15 matches.
```

The fixed Huffman tables are built by an explicit init call in
`png_inflate`, never by lazy statics (puff.c:538-542 is the one
place puff cheats; the port does not).

## 3. THE SEAM — the IDAT byte source (frozen first)

This is the boundary between the two teams. `png_chunks`
implements it; `png_inflate` consumes it; the driver (§7) owns
the state object and hands it across.

```
struct:IdatSrc;   // opaque; defined in png_chunks. Holds the
                  // input buffer, the current IDAT chunk's
                  // remaining length, and the running CRC state.

func:idat_next = int32(IdatSrc->:s, uint8[]:dst) | PngErr;
    // Copies the next bytes of IDAT payload into dst and returns
    // how many were written (dst.len or less). Returns 0 exactly
    // when the IDAT data is exhausted (IEND reached, or a
    // non-IDAT chunk follows the last IDAT). Chunk boundaries
    // inside the IDAT sequence are invisible to the caller.
    // Every byte passes through the CRC-32 as it is copied, and
    // each IDAT chunk's CRC is checked when that chunk ends;
    // a mismatch fails CrcMismatch. Fails also ChunkOrder (an
    // IDAT sequence interrupted and resumed), ChunkTooLarge,
    // TruncatedInput.
```

Semantics both sides may rely on:

- Inflate may call `idat_next` with any dst size, as often as it
  likes; short reads are normal and are not end-of-data. Only 0
  is end-of-data.
- If Inflate stops early (it has seen the zlib stream's end),
  un-pulled IDAT bytes are simply never pulled; the driver later
  drains the chunk sequence through `chunks_finish` (§5), which
  verifies the remaining CRCs.
- A 0 return while Inflate still needs bytes is how Inflate
  learns the data ran out: it fails `IdatTooShort`.

## 4. `png_inflate` — Inflate core + zlib wrapper (Inflate team)

Ports puff.c `stored` (164), `codes` (436), `fixed` (536),
`dynamic` (665), `puff` (793); the zlib wrapper is new code.
May import: `png_bits`, and `png_chunks` for the `IdatSrc` type
and `idat_next` only.

```
func:inflate_stream = int64(IdatSrc->:src, uint8[]:out) | PngErr;
    // Decodes one complete zlib stream (RFC 1950 + RFC 1951)
    // pulled from src into out. out's length is the exact
    // expected decompressed size (the driver computed it, §5);
    // producing more than out.len bytes is impossible by
    // construction of the checks in codes(), and producing
    // fewer before the stream's final block fails IdatTooShort
    // or TruncatedInput. Returns the number of compressed bytes
    // consumed, header and Adler-32 trailer included.
    // Validates the zlib header (BadZlibHeader) before the first
    // block and the Adler-32 (AdlerMismatch) after the last.
    // Back-references may reach back over the whole of out
    // written so far in this stream, across block boundaries,
    // and may overlap their source (byte-by-byte copy, as
    // puff's codes does); a distance beyond the bytes produced
    // so far fails DistanceTooFar.

func:inflate_bytes = int64(uint8[]:data, uint8[]:out) | PngErr;
    // The same decode with data as a plain buffer instead of an
    // IdatSrc. This is the entry the standalone Inflate tests
    // use (zlib streams made by Python's zlib module). It shares
    // all code with inflate_stream except the byte source.
```

Adler-32 is accumulated over the output as it is produced
(mod 65521, chunked so no intermediate overflows a uint32).

## 5. `png_chunks` — chunk reader, CRC-32, header parse (PNG team)

From libspng's chunk machinery, slimmed per PLAN.md decision 2;
CRC-32 (reflected polynomial 0xEDB88320, table-driven) is written
new — libspng borrows zlib's and there is nothing to port.
May import: nothing.

```
struct:Ihdr = {
    int32:width;  int32:height;
    int32:bit_depth;            // 1, 2, 4, 8 or 16
    int32:colour_type;          // 0, 2, 3, 4 or 6
    int32:interlace;            // 0 or 1
};

struct:Plte = { int32:n; uint8[768]:rgb; };   // n entries, 0..256

struct:Trns = {
    bool:present;
    uint16:gray; uint16:red; uint16:green; uint16:blue;
    int32:n_alpha; uint8[256]:alpha;          // colour type 3
};

struct:PngHead;   // opaque; the parsed file up to the first
                  // IDAT, plus the IdatSrc positioned on it.

func:chunks_open = PngHead->(uint8[]:data, Limits:lim) | PngErr;
    // Checks the signature, parses IHDR and validates every
    // field (BadIhdr), enforces lim (OverLimit) — all before
    // anything image-sized exists. Walks the chunk sequence to
    // the first IDAT, parsing PLTE and tRNS, skipping every
    // other chunk with its CRC verified (CrcMismatch on any
    // chunk, per PLAN.md decision 3), enforcing the spec's
    // ordering and singleton rules (ChunkOrder, DuplicateChunk,
    // UnknownCritical). Colour type 3 with no PLTE by the first
    // IDAT fails MissingPlte.

func:head_ihdr = Ihdr(PngHead->:h);
func:head_plte = Plte(PngHead->:h);
func:head_trns = Trns(PngHead->:h);
func:head_idat = IdatSrc->(PngHead->:h);   // the §3 seam object

func:filtered_size = int64(Ihdr:ih) ;
    // The exact number of filtered bytes the image's zlib
    // stream must produce: the sum over the passes that exist
    // (one for interlace 0, seven for Adam7) of
    // (1 + packed row bytes) * pass rows, where packed row
    // bytes = ceil(pass width * channels * bit_depth / 8).
    // Pure arithmetic on validated fields; cannot overflow
    // int64 for inputs that passed chunks_open's limits.

func:chunks_finish = void(PngHead->:h) | PngErr;
    // After Inflate has stopped: drains the remaining chunk
    // sequence to IEND, verifying every CRC (including the
    // un-pulled remainder of the IDAT sequence). Fails
    // TruncatedInput if the file ends first, CrcMismatch as
    // above. A file with no IEND is an error.

struct:Limits = { int32:max_dim; int64:max_pixels; };
    // PLAN.md's values are the defaults the driver passes:
    // max_dim = 2^24, max_pixels = 2^26.
```

CRC-32 is also exposed for the driver's use and the tests:
`func:crc32 = uint32(uint32:crc, uint8[]:bytes)` in the usual
running form (start 0xFFFFFFFF, final XOR 0xFFFFFFFF at the
chunk level, as PNG lays it down over chunk type + data).

## 6. `png_filter` — unfilter and unpack (PNG team)

From libspng's `defilter_scanline` generic path and `paeth`
(the ~700 lines of SIMD specialisations are not ported; the
generic byte loop covers every filter type and bytes-per-pixel),
and `unpack_scanline`. May import: nothing.

```
func:unfilter = void(uint8[]:row, uint8[]:prev, int32:bpp) | PngErr;
    // row is one scanline as it came from the stream: filter
    // byte first, then the packed data. prev is the previous
    // unfiltered scanline's data (length = row.len - 1), or an
    // empty slice for the first row of a pass. On return, row's
    // data bytes are unfiltered, in place; the filter byte is
    // left as read. bpp = ceil(channels * bit_depth / 8), and 1
    // when bit_depth < 8, as libspng computes it. A filter byte
    // over 4 fails BadFilter — the check lives here, where the
    // byte is consumed. All arithmetic is mod 256 by
    // construction; no other failure is possible.

func:unpack = void(uint8[]:dst, uint8[]:row_data, int32:bit_depth,
                   int32:n_samples);
    // Expands n_samples packed samples of bit_depth 1, 2 or 4
    // from row_data into dst, one byte per sample, most
    // significant first. For bit_depth 8 or 16 this is not
    // called. Cannot fail.
```

## 7. `png_rows` — Adam7 and output assembly (PNG team)

From libspng's `calculate_subimages`, `update_row_info`,
`spng_decode_row`, `expand_row`, `trns_row`. May import:
`png_chunks` (types), `png_filter`.

```
struct:Pass = { int32:x0; int32:y0; int32:dx; int32:dy;
                int32:w;  int32:h; };

func:passes = Pass[7](Ihdr:ih);
    // The Adam7 pass geometries for the image (pass 1 only, with
    // dx = dy = 1, when interlace is 0). A pass with w == 0 or
    // h == 0 carries no rows and is skipped by every consumer.
    // Total over all width, height >= 1.

func:assemble = void(PngHead->:h, uint8[]:filtered,
                     uint8[]:out) | PngErr;
    // filtered is the whole decompressed stream, laid out pass
    // by pass in stream order, exactly filtered_size bytes.
    // out is width * height * 4 bytes of RGBA8, caller-owned.
    // For each pass, for each row: unfilter the row (via
    // png_filter, with the pass's own previous row), unpack if
    // sub-8-bit, expand to RGBA — palette lookup, gray and RGB
    // expansion, tRNS applied, 16-bit reduced — and scatter the
    // row's pixels to their image positions (x0 + k*dx,
    // y0 + row*dy). Expansion and reduction follow libspng's
    // RGBA8 decode exactly (PLAN.md decision 8); where the PNG
    // spec and libspng disagree, the spec wins and the case is
    // noted in NOTES.md. The only failure is BadFilter,
    // propagated from png_filter.
```

## 8. `png_driver` — the public API

From the shape of libspng's `spng_decode_image`. May import:
every part. Owns the `PngErr` declaration and `Limits`.

```
struct:Image = { int32:w; int32:h; uint8[]:pixels; };  // owns pixels

func:decode = Image(uint8[]:data) | PngErr;
func:decode_with = Image(uint8[]:data, Limits:lim) | PngErr;
    // decode_with: chunks_open (limits enforced) -> allocate
    // the filtered buffer at filtered_size and the output at
    // w*h*4 -> inflate_stream into the filtered buffer ->
    // chunks_finish -> rows.assemble. First error wins; on any
    // failure nothing is returned and every buffer is freed.
    // decode uses PLAN.md's default limits.
```

## Import graph

```
png_driver -> png_chunks, png_inflate, png_rows
png_inflate -> png_bits, png_chunks (IdatSrc + idat_next only)
png_rows    -> png_chunks (types), png_filter
png_chunks  -> (nothing)
png_bits    -> (nothing)
png_filter  -> (nothing)
```

Two teams, one seam: the Inflate team (bits, inflate) and the
PNG team (chunks, filter, rows) share only §3 and the `PngErr`
list. The driver joins them.
