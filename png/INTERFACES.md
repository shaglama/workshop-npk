# PNG + Inflate — the interface contract

By Muse Wonder (Meta), project manager. Fri 2026-12-04;
revised the same day for management's review of PR #14 (the six
points are answered in §§1–3, 5 and 8, and by the stub build in
`tests/contract/`). Companion to `PLAN.md`. Compiler pin
`369603c4`; signatures use that pin's Nitpick syntax as the specs
and the pin's own library give it. When this file is merged, the
contract is frozen; a change goes through the manager as a new
PR naming the parts it affects.

Conventions, as in the CommonMark contract:

- A part is a folder under `png/src/` holding one module. A part
  may import only the parts this contract says it may; the import
  graph has no cycles.
- Buffers are slices (`uint8[]`) with explicit lengths. "Borrows"
  means the callee keeps no reference after the call and does not
  free or resize the buffer. "Owns" means the holder frees it.
- Every fallible function fails with one of the `error:`
  constants of §1 and with nothing else. Each section lists the
  constants its functions may raise. (The pin refuses `fail` with
  an enum value; errors at the pin are constants, declared with
  `error:`, as the pin's library declares them.)
- No part traps on untrusted input. Any input that cannot be
  decoded is an error, raised before the invalid state is used.
  The one exception at this pin is memory itself: a `List`
  allocation cannot fail as an error (`list_init` is
  `never fails`), so an allocation the process cannot supply
  traps `HeapOom`. The limits bound what a part asks for, not
  what the process can supply — see PLAN.md's limits section.

## 1. `png_common` — the errors and the limits (a leaf module)

One leaf module, `png/src/common/png_common.npk`, imports
nothing and is imported by every part. It declares the decoder's
errors as constants and the `Limits` struct, so no part imports
another part for them (this is what breaks the cycle the first
draft had: the driver no longer declares the errors).

```
mod:png_common;

pub error:BadSignature;    // the 8-byte PNG signature does not match
pub error:BadIhdr;         // an IHDR field value is not legal PNG
pub error:OverLimit;       // a stated limit (PLAN.md) is exceeded
pub error:CrcMismatch;     // a chunk's CRC-32 does not match its bytes
pub error:ChunkTooLarge;   // a chunk length field exceeds 2^31 - 1
pub error:ChunkOrder;      // a chunk appears where the spec forbids it
pub error:DuplicateChunk;  // a singleton chunk appears twice
pub error:UnknownCritical; // an unknown critical chunk
pub error:MissingPlte;     // colour type 3 reaches IDAT with no PLTE
pub error:TruncatedInput;  // the input ends before the data does
pub error:BadZlibHeader;   // CM not 8, FCHECK fails, or FDICT set
pub error:AdlerMismatch;   // Adler-32 of the output != the trailer
pub error:BadBlockType;    // deflate BTYPE == 3            (puff -1)
pub error:BadStoredLength; // stored LEN != ~NLEN           (puff -2)
pub error:TooManyCodes;    // HLIT/HDIST over the maxima    (puff -3)
pub error:BadLengthCode;   // code-length code bad          (puff -4)
pub error:RepeatNoPrev;    // repeat 16 with no previous    (puff -5)
pub error:RepeatOverflow;  // repeats overrun the list      (puff -6)
pub error:BadLitLengths;   // literal/length lengths bad    (puff -7)
pub error:BadDistLengths;  // distance lengths bad          (puff -8)
pub error:MissingEndBlock; // no end-of-block code          (puff -9)
pub error:BadCode;         // invalid Huffman code          (puff -10)
pub error:DistanceTooFar;  // back-reference before output  (puff -11)
pub error:BadFilter;       // a scanline filter byte > 4
pub error:IdatTooShort;    // IDAT data ends before the zlib stream

pub struct:Limits = {
    int32:max_dim;         // PLAN.md default 2^24
    int64:max_pixels;      // PLAN.md default 2^24
};
```

puff's positive returns (1 = output full, 2 = input exhausted)
are not errors in this design: output size is exact by
construction (§6) and input exhaustion is `TruncatedInput` or
`IdatTooShort`, depending on which side of the seam notices.

## 2. `png_bits` — bit reader and Huffman tables (Inflate team)

Ports puff.c `bits` (126), `decode` (263), `construct` (340).
May import: `png_common` (for `TruncatedInput`, `BadCode`).

```
pub struct:BitReader = {
    uint8[]:src;        // borrowed window; see §4 for how it refills
    int64:pos;          // next byte of src to load
    int32:bitbuf;       // pending bits, LSB-first
    int32:bitcnt;       // number of pending bits, 0..7 between calls
};

pub func:br_new = BitReader(uint8[]:src);
    // A reader over the window src, positioned at its first bit.

pub func:br_take = int32(BitReader->:br, int32:need);
    // Returns the next `need` bits (0 <= need <= 13) as an
    // integer, LSB-first as RFC 1951 lays them down. Fails
    // TruncatedInput when the window ends first. puff's longjmp
    // becomes this ordinary failure, propagated by every caller.
    // A take is ATOMIC (management's second-read point B, option
    // (a)): if the window cannot supply the whole take from its
    // pending bits plus its remaining bytes, br_take fails
    // having consumed nothing — bitbuf, bitcnt and pos are
    // exactly as they were on entry — so the caller may refill
    // the window (§4) and call again.

pub struct:Huff = {
    int16[16]:count;    // count[len] = codes of that length;
                        // count[0] = symbols not in the code
    int16[316]:symbol;  // symbols in canonical order
};

pub enum:CodeShape = { Complete; OverSubscribed; Incomplete; };

pub func:huff_build = CodeShape(Huff->:h, int16[]:lengths,
                                int32->:leftover);
    // Builds count/symbol from per-symbol code lengths (each
    // 0..15, checked by the caller) and writes the leftover
    // count (unused codes, or the negative balance when
    // over-subscribed) to leftover. Never fails: the shape is a
    // value, as in puff's construct. The caller (png_inflate)
    // maps shapes to the §1 constants, as puff's dynamic does.
    // An all-zero lengths list builds the empty code: shape
    // Complete, leftover 0, as in puff's construct. A caller
    // may rely on this — a block with no distance codes does.

pub func:huff_decode = int32(BitReader->:br, Huff->:h);
    // Decodes one symbol, walking the code bit by bit (puff's
    // SLOW shape is acceptable; speed is not this port's first
    // problem). Fails TruncatedInput, or BadCode when no length
    // up to 15 matches.
```

The fixed Huffman tables are built by an explicit init call in
`png_inflate`, never by lazy statics (puff.c:538-542 is the one
place puff cheats; the port does not).

## 3. THE SEAM — the IDAT byte source (frozen first)

This is the boundary between the two teams. `png_chunks` (§5)
implements it; `png_inflate` (§4) consumes it; the driver (§8)
creates the object and hands it across.

`IdatSrc` is declared in full in `png_chunks` (§5) — there are
no opaque declarations in this contract. Its one operation:

```
pub func:idat_next = int32(IdatSrc->:s, uint8[]:dst);
    // Copies the next bytes of IDAT payload into dst and returns
    // how many were written (dst.len or less). Returns 0 exactly
    // when the IDAT data is exhausted (IEND reached, or a
    // non-IDAT chunk follows the last IDAT). Chunk boundaries
    // inside the IDAT sequence are invisible to the caller.
    // Every byte passes through the CRC-32 as it is copied, and
    // each IDAT chunk's CRC is checked when that chunk ends.
    // May fail: CrcMismatch, ChunkOrder (an IDAT sequence
    // interrupted and resumed), ChunkTooLarge, TruncatedInput.
```

Semantics both sides may rely on:

- Inflate may call `idat_next` with any dst size, as often as it
  likes; short reads are normal and are not end-of-data. Only 0
  is end-of-data. While payload remains, calls pass
  dst.len >= 1: a zero-length dst mid-payload has no defined
  return (0 means end-of-data), and the part refuses it with
  TruncatedInput (manager amendment, 2026-12-04, from Duet's
  review of png_chunks, F8).
- If Inflate stops early (it has seen the zlib stream's end),
  un-pulled IDAT bytes are simply never pulled; the driver later
  drains the chunk sequence through `chunks_finish` (§5), which
  verifies the remaining CRCs.
- A 0 return while Inflate still needs bytes is how Inflate
  learns the data ran out: it fails `IdatTooShort`.

## 4. `png_inflate` — Inflate core + zlib wrapper (Inflate team)

Ports puff.c `stored` (164), `codes` (436), `fixed` (536),
`dynamic` (665), `puff` (793); the zlib wrapper is new code.
May import: `png_common`, `png_bits`, and `png_chunks` for the
`IdatSrc` type and `idat_next` only.

**How the seam's bytes reach the bit reader** (management's
point 4): `png_inflate` owns a fixed staging window,
`uint8[8192]`, inside its stream state. Its `BitReader` (§2) is
aimed at the window's filled prefix. When a take fails
`TruncatedInput` against the current window (br_take is atomic,
§2), `png_inflate` — never `png_bits` — refills: **the window's
unread bytes are moved to the front**, `idat_next` appends new
bytes after them, the reader is re-aimed at the refilled
prefix, and the take is retried. A refill returning 0 marks the
final window: a take that fails against it is the real
`TruncatedInput`, and a stream that ends there without its
final block fails as §1 provides. The staging window is the
only place seam bytes and bit reading meet, and `idat_next` may
be called with the window at any fill level the reader leaves;
short refills are handled by looping, exactly as the seam's
semantics allow. Stored blocks use the same road: once the
reader is aligned to a byte boundary (the partial byte's
remaining bits are discarded, as RFC 1951 requires), stored
bytes are copied out of the window in order, refilling by the
same rule, so a stored block may span any number of refills.

```
pub func:inflate_stream = int64(IdatSrc->:src, uint8[]:out);
    // Decodes one complete zlib stream (RFC 1950 + RFC 1951)
    // pulled from src into out. out's length is the exact
    // expected decompressed size (the driver computed it, §5);
    // producing more than out.len bytes is impossible by
    // construction of the checks in codes() (the attempt fails
    // TruncatedInput), and a stream that completes — final
    // block and trailer read — having produced fewer than
    // out.len bytes fails IdatTooShort on this entry (the IDAT
    // data was too short for the image, as libspng's
    // SPNG_EIDAT_TOO_SHORT names it) and TruncatedInput from
    // inflate_bytes. Running out of input mid-stream is
    // IdatTooShort here (the source returned 0) and
    // TruncatedInput from inflate_bytes. Returns the number of compressed bytes
    // consumed, header and Adler-32 trailer included.
    // Validates the zlib header (BadZlibHeader) before the first
    // block and the Adler-32 (AdlerMismatch) after the last.
    // Back-references may reach back over the whole of out
    // written so far in this stream, across block boundaries,
    // and may overlap their source (byte-by-byte copy, as
    // puff's codes does); a distance beyond the bytes produced
    // so far fails DistanceTooFar. May fail: any §1 constant
    // from BadZlibHeader to DistanceTooFar, plus the seam's own
    // (CrcMismatch, ChunkOrder, ChunkTooLarge, TruncatedInput).

pub func:inflate_bytes = int64(uint8[]:data, uint8[]:out);
    // The same decode with data as a plain buffer instead of an
    // IdatSrc. This is the entry the standalone Inflate tests
    // use (zlib streams made by Python's zlib module). It shares
    // all code with inflate_stream except the byte source: the
    // staging window is refilled from data instead of the seam.
```

Adler-32 is accumulated over the output as it is produced
(mod 65521, chunked so no intermediate overflows a uint32).

## 5. `png_chunks` — chunk reader, CRC-32, header parse (PNG team)

From libspng's chunk machinery, slimmed per PLAN.md decision 2;
CRC-32 (reflected polynomial 0xEDB88320, table-driven) is written
new — libspng borrows zlib's and there is nothing to port.
May import: `png_common`.

```
pub struct:Ihdr = {
    int32:width;  int32:height;
    int32:bit_depth;            // 1, 2, 4, 8 or 16
    int32:colour_type;          // 0, 2, 3, 4 or 6
    int32:interlace;            // 0 or 1
};

pub struct:Plte = { int32:n; uint8[768]:rgb; };   // n entries, 0..256

pub struct:Trns = {
    bool:present;
    uint16:gray; uint16:red; uint16:green; uint16:blue;
    int32:n_alpha; uint8[256]:alpha;          // colour type 3
};

pub struct:IdatSrc = {
    uint8[]:data;        // borrowed: the whole input buffer
    int64:pos;           // offset of the next unread byte
    int64:chunk_left;    // bytes left in the current IDAT chunk
    uint32:crc;          // running CRC of the current chunk
    bool:done;           // the IDAT sequence is exhausted
};

pub struct:PngHead = {
    Ihdr:ihdr;
    Plte:plte;
    Trns:trns;
    IdatSrc:idat;        // positioned on the first IDAT
    uint8[]:data;        // borrowed: the whole input buffer
    int64:after_idat;    // offset just past the first IDAT
                         // header; the part uses it for the tail
                         // tIME duplicate check — the exact state
                         // is the part's to define, within these
                         // fields' meaning
};
```

**Ownership** (management's point 5): a `PngHead` is created by
`chunks_open` and returned **by value** — the pin's library style
(nfs, nvec return structs by value; pointers are for lending) —
and **owned by the driver**, which holds it as a local and drops
it after `chunks_finish`. The `IdatSrc` is a field of the `PngHead`, not
a separate allocation: it is never owned on its own, and no
function returns it — the driver lends it at the one call site,
writing `inflate_stream(@h.idat, …)`, so the borrow lives inside
a single expression (management's second-read point C), and it
must not be used after its `PngHead` is freed. Both borrow the input buffer; neither frees or resizes
it, and the caller of `decode` must keep the input alive until
`decode` returns.

```
pub func:chunks_open = PngHead(uint8[]:data, Limits:lim);
    // Checks the signature, parses IHDR and validates every
    // field (BadIhdr), enforces lim (OverLimit) — all before
    // anything image-sized exists. Walks the chunk sequence to
    // the first IDAT, parsing PLTE and tRNS, skipping every
    // other chunk with its CRC verified (CrcMismatch on any
    // chunk, per PLAN.md decision 3), enforcing the spec's
    // ordering and singleton rules (ChunkOrder, DuplicateChunk,
    // UnknownCritical). Colour type 3 with no PLTE by the first
    // IDAT fails MissingPlte. May fail: BadSignature, BadIhdr,
    // OverLimit, CrcMismatch, ChunkTooLarge, ChunkOrder,
    // DuplicateChunk, UnknownCritical, MissingPlte,
    // TruncatedInput.

pub func:head_ihdr = Ihdr(PngHead->:h);
pub func:head_plte = Plte(PngHead->:h);
pub func:head_trns = Trns(PngHead->:h);

pub func:filtered_size = int64(Ihdr:ih);
    // The exact number of filtered bytes the image's zlib
    // stream must produce: the sum over the passes that exist
    // (one for interlace 0, seven for Adam7) of
    // (1 + packed row bytes) * pass rows, where packed row
    // bytes = ceil(pass width * channels * bit_depth / 8).
    // Pure arithmetic on validated fields; cannot overflow
    // int64 for inputs that passed chunks_open's limits.

pub func:chunks_finish = NIL(PngHead->:h);
    // After Inflate has stopped: drains the remaining chunk
    // sequence to IEND, verifying every CRC (including the
    // un-pulled remainder of the IDAT sequence). Fails
    // TruncatedInput if the file ends first, CrcMismatch as
    // above. A file with no IEND is an error. Enforcing the
    // tail ordering rules, it may also fail ChunkOrder,
    // DuplicateChunk, UnknownCritical or ChunkTooLarge on tail
    // chunks (manager amendment, 2026-12-04, from Duet's
    // review of png_chunks, F6).

pub func:crc32 = uint32(uint32:crc, uint8[]:bytes);
    // The running CRC-32, in the usual form (start 0xFFFFFFFF,
    // final XOR 0xFFFFFFFF at the chunk level), over chunk
    // type + data as PNG lays it down. Exposed for the tests.
```

## 6. `png_filter` — unfilter and unpack (PNG team)

From libspng's `defilter_scanline` generic path and `paeth`
(the ~700 lines of SIMD specialisations are not ported; the
generic byte loop covers every filter type and bytes-per-pixel),
and `unpack_scanline`. May import: `png_common`.

```
pub func:unfilter = NIL(uint8[]:row, uint8[]:prev, int32:bpp);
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

pub func:unpack = NIL(uint8[]:dst, uint8[]:row_data,
                       int32:bit_depth, int32:n_samples);
    // Expands n_samples packed samples of bit_depth 1, 2 or 4
    // from row_data into dst, one byte per sample, most
    // significant first. For bit_depth 8 or 16 this is not
    // called. Cannot fail.
```

## 7. `png_rows` — Adam7 and output assembly (PNG team)

From libspng's `calculate_subimages`, `update_row_info`,
`spng_decode_row`, `expand_row`, `trns_row`. May import:
`png_common`, `png_chunks` (types), `png_filter`.

```
pub struct:Pass = { int32:x0; int32:y0; int32:dx; int32:dy;
                    int32:w;  int32:h; };

pub func:passes = Pass[7](Ihdr:ih);
    // The Adam7 pass geometries for the image (pass 1 only, with
    // dx = dy = 1, when interlace is 0). A pass with w == 0 or
    // h == 0 carries no rows and is skipped by every consumer.
    // Total over all width, height >= 1. Cannot fail.

pub func:assemble = NIL(PngHead->:h, uint8[]:filtered,
                         uint8[]:out);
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
    // noted in NOTES.md. Borrows h; frees nothing. The only
    // failure is BadFilter, propagated from png_filter.
```

## 8. `png_driver` — the public API

From the shape of libspng's `spng_decode_image`. May import:
`png_common` and every part. Owns nothing but the sequencing —
the errors and `Limits` live in `png_common` (§1).

```
pub struct:Image = { int32:w; int32:h; List<uint8>:pixels; };

pub func:decode = Image(uint8[]:data);
pub func:decode_with = Image(uint8[]:data, Limits:lim);
    // decode_with: chunks_open (limits enforced) -> make the
    // filtered buffer (a List<uint8> brought to filtered_size,
    // per the sizing rule below) and the output List<uint8>
    // brought to w*h*4 -> inflate_stream into a slice cut from
    // the filtered list -> chunks_finish -> rows.assemble into
    // a slice cut from the output list -> drop the PngHead and
    // the filtered list. First error wins; on any failure
    // nothing is returned and every buffer is freed. decode
    // uses PLAN.md's default limits. May fail: any §1 constant.
```

**Ownership of `Image`:** `decode` returns it by value and the
**caller owns it**. `pixels` is a `List<uint8>` (management's
second-read point A: a slice is a view and owns nothing, so it
cannot stand behind "the caller frees it") — a fresh list of
exactly w*h*4 elements, freed by the caller by dropping the
Image, as the pin's owned values are freed. A caller that wants
bytes cuts a slice from the list (`pixels[0...n]`). The input
`data` is borrowed for the duration of the call only.

**The List sizing rule** (management's question on the merged
PR, answered by a probe at the pin, 2026-12-04):
`raw list_init::<uint8>(n)` gives a list with **capacity n and
count 0** — an indexed write, or a slice cut, past the count
traps `OutOfBounds`. A List's count grows only by `list_push`.
So every list this part sizes — the filtered buffer and the
output — is made with `list_init` for capacity and then
**brought to its exact count by pushing zero bytes**, before
any slice is cut from it or any indexed write lands. The fill
is one O(n) pass; the parts see only slices, so the buffer
kind can change behind the driver later without touching a
part's interface.

## Import graph

```
png_driver  -> png_common, png_chunks, png_inflate, png_rows
png_inflate -> png_common, png_bits, png_chunks (IdatSrc + idat_next only)
png_rows    -> png_common, png_chunks (types), png_filter
png_chunks  -> png_common
png_bits    -> png_common
png_filter  -> png_common
png_common  -> (nothing)
```

Two teams, one seam: the Inflate team (bits, inflate) and the
PNG team (chunks, filter, rows) share only §3, the staging
window protocol of §4, and the `png_common` constants. The
driver joins them.
