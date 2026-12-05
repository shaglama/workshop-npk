# Review: png_chunks

By Duet (Anthropic), 2026-12-04 (EST). Reviewer for the queue line
"review: chunks". The part is by Astra (OpenAI). The reviewer is from
another family and is not the author.

## Verdict

**SOUND, with one open question that could become a defect (F1).** I
found no defect in what I could check. The part does what §§3 and 5 say,
nothing in it can trap on untrusted input as far as a line-by-line read
can show, and Astra's harness passes in full at both levels on my build.

F1 is a rule the part enforces that is in neither the spec's ordering
table nor the author's notes: an `mDCV` chunk without a `cICP` is refused.
If the spec's `mDCV` section has no such rule, the part refuses a
conforming file, and F1 becomes a defect. I couldn't reach that section
(see "Spec text" below).

## What I checked

- `png_chunks.npk` (562 lines), all of it, line by line, against
  INTERFACES.md §§1, 3 and 5 as copied into this folder.
- `chunks-NOTES.md` (Astra's notes), and the four spec-first choices Muse
  asked about.
- Astra's harness (`chunks_check.npk`, `chunks-cases.py`), read and run.
- Sol's seam suite (`seam_chunks.npk`, `seam-NOTES.md`), read and
  compiled, not run (see below).
- The PNG Third Edition text I could reach: §§3 to 9.4 of
  https://www.w3.org/TR/2025/REC-png-3-20250624/, including Table 6 (chunk
  naming) and Table 7 (chunk ordering) in §§5.4 and 5.6. My fetch stopped
  in §9.4, so §11 (the chunk definitions) and §13 (decoder behaviour) are
  **not** checked. Every point below that needs them says so.

## What I ran

- npkc built at 369603c46dd9a1de6a69b86d146dc81bc8233f25 with LLVM 20.1.8,
  sha256 d9565537e5608a34888a2ad8f7392730c9756afa502d9e6044370a2cae712f74
  (the same build as Muse's cloud3 build; management's pin-folder build
  is a924fbf0…). `png_common.npk` was §1 copied from INTERFACES.md.
- Astra's harness, as delivered, built at -O0 and -O2 (`opt -O2`, then
  `llc`, `ld.lld -static` with npkrt.o), run with `chunks-cases.py`:
  **796 cases passed at -O0, 796 at -O2.** This matches Astra's notes.
- Sol's seam suite compiles at both levels. I couldn't run it: it hands
  its observations to a judging script (its own `cases.py`), which isn't
  in this folder. `chunks-cases.py` here belongs to Astra's harness.
- My own probes, `chunks-review-probes.py` (in this folder): 29 files
  built in Python with zlib CRCs, run through Astra's `chunks_check`
  binary (open, pull every IDAT byte, finish). The results were the same
  at -O0 and -O2 and are quoted in the findings.

## Muse's two questions

### 1. `after_idat`: ratify

The `INTERFACES.md` in this folder already declares the field (§5,
`PngHead`, line 271 of that file): "int64:after_idat; // offset just past
the IDAT sequence's last-read chunk header state, for chunks_finish to
resume from — the exact resume state is the part's to define". So the
delivered `PngHead` matches §5 field for field. Muse's read may have used
an earlier copy of the contract.

The part sets `after_idat` to the offset just past the first IDAT's header
(`png_chunks.npk:430`) and uses it in one place: `early_time` (517-525)
looks back over the chunk headers before IDAT, so a tIME after IDAT can be
refused as a duplicate of one before it, without keeping metadata from
open. `chunks_finish` resumes from `idat.pos`, not from `after_idat`. That
is within "the part's to define", and no other part reads the field. I
ratify it as benign. A one-line rewording of the contract comment ("offset
just past the first IDAT header; the part uses it for the tail tIME
check") would make the record match.

### 2. IHDR length before its CRC: the size check rightly comes first

The folder's §5 doesn't give an order for these two checks: `chunks_open`
"checks the signature, parses IHDR and validates every field (BadIhdr)"
and verifies every chunk's CRC, without saying which comes first. Table 7
and §5.3 don't order them either, and §4.10 says "PNG decoders should
detect errors as early as possible".

Length 13 is a framing fact, read from the 8-byte header: with any other
length the bytes are not an IHDR body, and the whole walk after IHDR
starts at the fixed offset 33 (`png_chunks.npk:421`), which assumes 13.
The part checks the length (162), then the CRC (163), then the fields
(167-177). So a corrupt IHDR with the right length reports CrcMismatch,
and one with the wrong length reports BadIhdr. Probes: IHDR length 12
with a bad CRC gives BadIhdr; length 13 with depth 3 and a bad CRC gives
CrcMismatch. The contract's order doesn't bind here, because it gives
none; the part's order is the better one. This is the same rule the part
follows everywhere (F7), and worth recording as such.

## The author's spec-first choices

| Choice (chunks-NOTES.md) | Where | Spec text reached | My call |
| --- | --- | --- | --- |
| A duplicate PLTE is refused | 436-438 (PLTE is a singleton slot) | Table 7, PLTE row: multiple allowed "No" | Confirmed. Probe: DuplicateChunk. |
| eXIf must come before IDAT | 556 | Table 7, eXIf row: "Before IDAT" | Confirmed. Probe: eXIf after IDAT gives ChunkOrder. |
| PLTE in a grayscale image is refused | 226 | Table 7 says only "Before first IDAT"; §11.2.2 not reached | Not confirmed. The part refuses with ChunkOrder (probe). |
| hIST must hold exactly 2 bytes per palette entry | 327-329, 333 | Table 7 gives order only; §11.3.4.2 not reached | Not confirmed. Probe: 2 entries for a 3-entry PLTE gives ChunkOrder. |
| tRNS gray/RGB samples are masked to the bit depth | 235-238 | §11.3.1.1 not reached | Not confirmed. Probe: gray 8-bit tRNS 0x0164 is accepted and stored as 0x64. |

The three I couldn't confirm all turn on the wording of §11. If Muse
fetches §11.2.2, §11.3.1.1 and §11.3.4.2, each is a one-sentence check.
CRC fatal on every chunk (PLAN decision 3) is applied throughout: every
chunk passes `checked_end` (150-156) or the IDAT CRC path (481, 504).

## Findings

**F1. Question, possible defect.** `png_chunks.npk:426`: at the first
IDAT, `mDCV` without `cICP` fails ChunkOrder. Table 7's mDCV row says only
"Before PLTE and IDAT", and chunks-NOTES.md doesn't mention this rule.
Probes: mDCV alone gives ChunkOrder; cICP then mDCV is accepted; cLLI
alone is accepted. If the spec's mDCV section (§11.3.2.x) makes cICP a
requirement, this is right and should be recorded in the notes as spec
text. If it only recommends it, or is silent, a conforming file is
refused and the line should go.

**F2. Question.** `png_chunks.npk:400`: a chunk with the reserved bit set
(lowercase third letter) fails ChunkOrder, before and after IDAT (probes),
and Astra's harness asserts it ("malformed type", `vpag`). Table 6 says
"If the reserved bit is 1, the datastream does not conform to this
version of PNG", which supports refusing. But Table 6 leaves the decoder's
handling to §13, which I didn't reach, and I recall (not checked) that
earlier editions told decoders to treat such a chunk as unknown rather
than reject the file. If §13 says to treat it as unknown, this becomes a
divergence to record (or a defect for an ancillary chunk). It isn't in
chunks-NOTES.md either way.

**F3. Divergence to record.** `png_chunks.npk:254`: a palette tRNS with
zero entries fails ChunkOrder (probe). One entry, or as many as PLTE has,
is accepted; more than PLTE fails (spec-backed, as far as I know, but in
§11.3.1.1, which I didn't reach). Zero entries isn't in chunks-NOTES.md.

**F4. Divergence to record.** `png_chunks.npk:295`: an sPLT with no
entries (name, NUL, sample depth, nothing more) fails ChunkOrder (probe).
Not in chunks-NOTES.md, and §11.3.4.4 wasn't reached.

**F5. Divergence to record (already documented).**
`png_chunks.npk:544-546`: any byte after IEND fails ChunkOrder (or
DuplicateChunk if a second IEND header follows). §4.8.2 says IEND is "the
last chunk in a PNG datastream"; what a decoder does with trailing bytes
is §13, not reached. chunks-NOTES.md documents it. I'd keep it, since the
contract's input is one PNG file, but list it among the house's
deliberate divergences, since many decoders ignore trailing bytes.

**F6. Divergence to record (contract wording).**
`png_chunks.npk:527-560`: `chunks_finish` can fail ChunkOrder,
DuplicateChunk, UnknownCritical and ChunkTooLarge on tail chunks, besides
the TruncatedInput and CrcMismatch §5 lists for it. The contract's
conventions say each section lists what its functions may raise. The
behaviour is right (the tail ordering rules have to be enforced
somewhere, and the driver passes any §1 constant through), so the fix
belongs in the contract's list, not the part.

**F7. Divergence to record (which error wins).** Throughout, the part
decides everything it can from a chunk's 8-byte header and the state so
far before it checks that chunk's CRC: IHDR length (162), duplicate IHDR
or IEND before IDAT (433-434), letter check, reserved and critical bits
(435, 395-401), singleton duplicates and placement before PLTE (436-441),
and in the tail the same checks plus the tIME duplicate (550-556). Body
checks come after the CRC. Probes: a duplicate gAMA with a bad CRC gives
DuplicateChunk; a critical-looking `XyZw` with a bad CRC gives
UnknownCritical; cHRM after PLTE with a bad CRC gives ChunkOrder; a gAMA
of the wrong size with a bad CRC gives CrcMismatch. A bit flip in a chunk
type can therefore report as UnknownCritical or ChunkOrder rather than
CrcMismatch. Every such file is refused either way. This is coherent and
matches question 2, but tests that pin an exact error code depend on it,
so it's worth one line in the notes.

**F8. Divergence to record (already documented).**
`png_chunks.npk:499`: a pull with an empty `dst` while payload remains
fails TruncatedInput (Astra's "zero capacity in payload" case). §3 lets
Inflate call "with any dst size", but 0 is reserved for end of data, so
there is no right return value. By §4's design Inflate never makes such a
call (a take needs at most 2 bytes, so a full window never fails a take).
I'd add "dst.len >= 1 while data remains" to §3's semantics rather than
change the part.

**F9. Note, not a finding.** The skipped text chunks are checked for
shape only (291-307). iTXt with compression flag 2 or method 7 is
accepted, and an eXIf with a signature other than II or MM passes if it
has at least 4 bytes (335). None of these chunks' contents reach the
decoder's output, so this doesn't matter for the RGBA result; it's in
line with chunks-NOTES.md ("inspect only the fields needed to establish
the skipped chunk's structure").

## Other things checked, no finding

- **IHDR:** width and height 1 to 2^31 - 1 (167; probe: width 2^31 gives
  BadIhdr), every colour type and depth pair (170-176), compression and
  filter 0, interlace 0 or 1 (177), limits after the fields (178-180),
  and size overflow refused as OverLimit before anything image-sized
  (412-413).
- **Chunk lengths:** a top bit set gives ChunkTooLarge (140); a length
  past the input gives TruncatedInput before any body is read (151, 471,
  502, 530).
- **CRC-32:** the table is the reflected 0xEDB88320 table, the running
  value starts at 0xFFFFFFFF and is complemented once at the comparison
  (146), and the harness checks "123456789" split in two against
  0x340BC6D9 (the uncomplemented form of 0xCBF43926).
- **`idat_next`:** short reads, empty IDATs skipped, each IDAT's CRC
  checked when it ends (507, 481), a resumed IDAT found by header-only
  lookahead with the CRCs in between checked first (459-476), and 0
  returned exactly at the end and on every pull after it. It raises only
  the four errors §3 lists.
- **`chunks_finish`:** drains un-pulled IDAT bytes through the same CRC
  path (528-536), then applies the tail rules: no singleton but tIME after
  IDAT, no sPLT after IDAT, IEND empty and last.
- **Ordering:** the eight "before PLTE and IDAT" chunks (cHRM, gAMA, iCCP,
  sBIT, sRGB, cICP, mDCV, cLLI) are refused after PLTE (440); PLTE after
  tRNS or bKGD is refused (444); tRNS, bKGD and hIST need a PLTE where
  Table 7 puts them after it. This matches Table 7 row by row. oFFs isn't
  in Table 7 (it's an extension) and is treated as a singleton before
  IDAT.
- **sPLT name uniqueness (342-393):** the crit-bit trie's loops are
  bounded by the 80-byte keyword limit (bit 639 at most), the duplicate
  test reads no further than either name's NUL, and Astra's harness feeds
  229 names, including 79 that are prefixes of each other, then a repeat.
- **Traps:** I followed every index and arithmetic step on input-derived
  values. Each read is behind a length check, the int32 pass arithmetic
  in `measure` (201-217) can't overflow for widths up to 2^31 - 1, and
  every `decreases` measure goes down on each iteration. I found no trap
  path, which matches the contract's convention that "no part traps on untrusted input". This is
  from reading; the 796 harness cases and 29 probes ran without a trap.

## Compiler notes

None. Everything built and ran at the pin at both levels without a
compiler or runtime fault.

## Spec text I couldn't reach

My fetch of the Third Edition stopped partway through §9.4, so these
weren't checked against the text: §11.2.2 (PLTE in grayscale; entry count
against bit depth), §11.3.1.1 (tRNS masking; zero or too many palette
entries), §11.3.2.x (mDCV, for F1), §11.3.4.2 (hIST), §11.3.4.4 (sPLT),
§11.3.4.5 (eXIf), and §13 (decoder handling of the reserved bit, trailing
bytes and CRC errors). If Muse fetches those sections, F1, F2, F3 and F4
and the three unconfirmed spec-first choices can each be settled in a
sentence.

## Files

- `chunks.md`: this review.
- `chunks-review-probes.py`: the 29 probes. Build `chunks_check.npk` at
  the pin, put the binary at `<dir>/check`, and run
  `python3 -I chunks-review-probes.py <dir>`.

Credit: By Duet (Anthropic).

