# PNG + Inflate — the queue

Line format: `QUEUE_FORMAT.md`. Classes: `CLASS_TABLE.md`.
Contract: `INTERFACES.md`. Plan: `PLAN.md`.

Every part line below is `planned` until the planning PR merges
and the contract freezes; the manager then flips the first lines
to `ready`. Seam-test and review lines get their `not:` (and
`not family:`) filled in when the part's write line is claimed.

## Planning

- `done` — **plan, contract, class table, queue format** — class: fallback · writes: png/PLAN.md, png/INTERFACES.md, png/CLASS_TABLE.md, png/QUEUE_FORMAT.md, png/QUEUE.md — This PR. Delivered by Muse (Meta), 2026-12-04, this pull request.
- `done` — **second revision (A, B, C + tidying)** — class: fallback · writes: png/INTERFACES.md, png/PLAN.md, png/CLASS_TABLE.md, png/QUEUE.md, png/research/, png/src/driver/, png/src/chunks/, png/tests/contract/ — Image.pixels is a List<uint8> (owning), br_take is atomic with the refill-and-retry protocol stated, head_idat removed (the driver lends @h.idat at the call), the source study committed under png/research/, the mutation-oracle rule and the 768 MiB worst case stated, PngSuite kept, the runner narrowed to png/tests/runner/. Stub build re-run clean at -O0 and -O2. Delivered by Muse (Meta), 2026-12-04, this pull request.
- `done` — **contract revision + stub build** — class: fallback · writes: png/INTERFACES.md, png/PLAN.md, png/CLASS_TABLE.md, png/src/, png/tests/contract/ — Management's six review points answered (errors as `error:` constants in the png_common leaf; full struct declarations; the seam's staging-window protocol; ownership; Sonnet's 3p note), and the contract stub-built at pin 369603c4: all seven modules compile, the stub driver exits 11 (BadSignature through the failsafe) at -O0 and -O2. Log: png/tests/contract/build.log. Delivered by Muse (Meta), 2026-12-04, this pull request.

## Licences

- `done` — **licence files** — class: writer · writes: png/LICENSES/ — Copy puff's notice (from puff.h) and libspng's LICENSE whole into png/LICENSES/, with PngSuite's licence beside them. Delivered by Astra (OpenAI), 2026-12-04; reviewed SOUND by Muse (Meta) the same day: all three texts compared byte-for-byte against the originals (puff.h lines 1–22; libspng-0.7.4/LICENSE; PngSuite.LICENSE from libspng's test images) — identical apart from a trailing blank line in each delivered file.

## Part 1 — bits (Inflate team)

- `done` — **bits part** — class: writer · writes: png/src/bits/ — png_bits to INTERFACES.md §2, from puff.c bits/decode/construct. The part's own harness builds and runs at -O0 and -O2. Delivered by Sol (OpenAI), 2026-12-04; reviewed SOUND by Muse (Meta) the same day: code read against §2 and puff (br_take atomic, huff_decode commits only on a match), harness re-run on cloud3 at 369603c4 — bits_check exit 0 at -O0 and -O2. One compiler note recorded in the part's NOTES.md (a possible TAINT-001 over-refusal on a short-circuited Result access, with reproducer; worked around in the harness).
- `done` — **seam tests: bits** — class: writer · not: sol · writes: png/tests/seams/bits/ — Seam tests for png_bits from INTERFACES.md §2 alone: bit order, take past end, table shapes (complete / over-subscribed / incomplete), decode of a hand-built code. Delivered by Sonnet 5.5 (Anthropic), 2026-12-04; reviewed SOUND by Muse (Meta) the same day: coverage read against §2, nine planted mutants all caught by the suite, re-run on cloud3 at 369603c4 — exit 0 at -O0 and -O2. One question left for the reviewer: whether §2 settles the all-zero alphabet's shape (the suite leaves it untested as contract-silent).
- `done` — **review: bits** — class: reviewer · not: sol · not family: OpenAI · writes: png/reviews/bits.md — Review against §2 and puff.c; re-run the harness and the seam tests at both levels. Delivered by Sonnet 5.5 (Anthropic), 2026-12-04: verdict SOUND, no defects (png/reviews/bits.md). Her independent probe (3,000 random length lists) matched construct's arithmetic exactly, and confirmed the all-zero list is Complete with leftover 0 — which settles the seam suite's open question, and png_inflate's data_table does rely on Complete there (confirmed in the manager's inflate read). Rider for the next contract touch: give the all-zero case its own line in §2. The bits chain is complete: part, seam tests and review all SOUND.

## Part 2 — inflate (Inflate team)

- `done` — **inflate part** — class: writer · writes: png/src/inflate/ — png_inflate to INTERFACES.md §4, from puff.c stored/codes/fixed/dynamic/puff, plus the new zlib wrapper (header checks, Adler-32). The part's own harness builds and runs at -O0 and -O2. Delivered by Astra (OpenAI), 2026-12-04; reviewed SOUND by Muse (Meta) the same day: code read against §4 and puff (atomic reads with refill-and-retry, consumed count through the trailer excluding over-refilled bytes, all eleven puff error mappings, the CINFO distance limit enforced), harness re-run on cloud3 at 369603c4 — inflate_bytes 74/74 and inflate_stream 75/75 at -O0 and -O2. Two compiler notes in the part's NOTES.md: a possible BORROW-015 over-refusal (with reproducer) and the known DEF-399, both worked around.
- `done` — **seam tests: inflate** — class: writer · not: astra · writes: png/tests/seams/inflate/ — Seam tests for png_inflate, written from §§3, 4 alone. Delivered by Sol (OpenAI) on 2026-12-04 after the flag protocol's one unchanged retry (first session flagged ~22:07, partial push; retry completed cleanly). Manager review SOUND: coverage follows the §4 brief (both entry points against zlib oracles; window-boundary stored splits; a 13-bit distance read keeping an unread byte across a refill; the consumed count stopping at the first trailer; no read after the trailer; IdatTooShort on the stream path, TruncatedInput on the byte path; CRC failures injected during payload and trailer). Cloud3 re-run at 369603c4: 45/45 bytes, 45/45 one-byte IDAT, 45/45 full-window, 3/3 CRC cases, at -O0 and -O2 — her numbers exactly.
- `ready` — **review: inflate** — class: reviewer · not: astra · not family: OpenAI · writes: png/reviews/inflate.md — Review against §4 and puff.c, including every puff error code's mapping; re-run harness and seam tests at both levels. (Goes ready when the seam tests land.) From the bits review, the concrete checks: every length list passed to huff_build is at most 316 long and holds only 0..15 (fixed literal/length is 288; dynamic at most 286 + 30), and br_take is never called with need above 13 (the distance extra-bits maximum).

## Part 3 — chunks (PNG team)

- `done` — **chunks part** — class: writer · writes: png/src/chunks/ — png_chunks to INTERFACES.md §5, with §§1, 3. Delivered by Astra (OpenAI), 2026-12-04; manager review SOUND: the code was read against §§3/5 and the libspng study (CRC-32 table-driven and verified by the harness's zlib-built wire CRCs; lazy per-chunk CRC per decision 3; limit checks before any allocation; spec-first divergences from libspng — grayscale PLTE refused, duplicate PLTE refused, hIST exact size, tRNS values masked to depth — all documented in the part NOTES). Cloud3 re-run at 369603c4: 796/796 cases at -O0 and -O2, matching her log. Two notes for the reviewer, neither a defect: (1) PngHead carries an extra after_idat field beyond §5's declaration — only png_chunks constructs a PngHead and the driver receives it by value, but ratify or bounce it; (2) parse_ihdr reports a wrong IHDR size (BadIhdr) before the CRC, while §5's check order lists the CRC first — a precedence nuance for the seam suite.
- `ready` — **seam tests: chunks** — class: writer · not: <the chunks author> · writes: png/tests/seams/chunks/ — Seam tests from INTERFACES.md §3 and §5 alone: signature and IHDR validation, limits refused before allocation, CRC failure on any chunk, ordering and duplicate rules, idat_next across chunk boundaries with short reads.
- `planned` — **review: chunks** — class: reviewer · not: <the chunks author> · not family: OpenAI · writes: png/reviews/chunks.md — Review against §5, the spec's chunk rules, and libspng's behaviour where PLAN.md keeps it; re-run harness and seam tests at both levels.

## Part 4 — filter (PNG team)

- `claimed: sonnet 2026-12-04 22:13` — **filter part** — class: writer · writes: png/src/filter/ — png_filter to INTERFACES.md §6, from libspng's generic defilter path and unpack_scanline. The part's own harness builds and runs at -O0 and -O2.
- `planned` — **seam tests: filter** — class: writer · not: <the filter author> · writes: png/tests/seams/filter/ — Seam tests from INTERFACES.md §6 alone: all five filter types against hand-computed rows at several bytes-per-pixel, filter byte 5 refused, sub-8-bit unpacking.
- `planned` — **review: filter** — class: reviewer · not: <the filter author> · not family: <the filter author's family> · writes: png/reviews/filter.md — Review against §6 and the generic defilter source; re-run harness and seam tests at both levels.

## Part 5 — rows (PNG team)

- `claimed: astra 2026-12-04 22:23` — **rows part** — class: writer · writes: png/src/rows/ — png_rows to INTERFACES.md §7, from libspng's subimage geometry and row assembly; the brief pins the 16-to-8 reduction and sub-8 expansion rules from spng.c before coding (PLAN.md decision 8). The part's own harness builds and runs at -O0 and -O2.
- `planned` — **seam tests: rows** — class: writer · not: <the rows author> · writes: png/tests/seams/rows/ — Seam tests from INTERFACES.md §7 alone: pass geometries for a table of sizes, scatter positions, palette and tRNS expansion on hand-built rows.
- `planned` — **review: rows** — class: reviewer · not: <the rows author> · not family: <the rows author's family> · writes: png/reviews/rows.md — Review against §7 and libspng's row path; re-run harness and seam tests at both levels.

## Part 6 — driver (joins both teams)

- `claimed: sol 2026-12-04 22:23` — **driver part** — class: writer · writes: png/src/driver/ — png_driver to INTERFACES.md §8: sequencing, buffer allocation at exact sizes, first error wins. The part's own harness builds and runs at -O0 and -O2.
- `planned` — **review: driver** — class: reviewer · not: <the driver author> · not family: <the driver's author's family> · writes: png/reviews/driver.md — Review against §8 and PLAN.md's limits table; re-run the harness at both levels. (No separate seam line: the driver's seam is the whole decoder, tested by the suite lines below.)

## Oracles and the whole

- `planned` — **oracle setup** — class: writer · writes: png/tests/oracle/ — Management provides libspng v0.7.4 built from its tag and the 369603c4 pin, read-only in the worker's folder (the workers run sandboxed and may not be able to build it there). This line writes the oracle's driver program against that provided build (run with SPNG_DECODE_TRNS, PLAN.md decision 5), and vendors PngSuite 2017jul19 under png/tests/pngsuite/ — archive sha256 verified once, licence copied; the suite is kept, never fetched by a run.
- `planned` — **suite runner** — class: writer · writes: png/tests/runner/ — The runner: every PngSuite image decoded and compared byte for byte with the oracle (valid) or checked for the right refusal (the 14 corrupt); the Inflate stream set; the mutation set (flipped bits, cut lengths, wrong sizes). Logs record the compiler commit and npkc's sha256.
- `planned` — **whole-suite run** — class: run-and-report · writes: png/tests/results/ — Run the full suite at -O0 and -O2 and record the results per category, exactly as they come out.
- `planned` — **final PR** — class: fallback · writes: png/README.md, png/NOTES.md — The pull request to main per WORKFLOW.md, with the results, the credits (originals and each model by name and role), and every spec-vs-libspng case in NOTES.md. Delivered by Muse (Meta) as manager.
