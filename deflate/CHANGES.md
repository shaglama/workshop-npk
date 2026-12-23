# Changes on top of Grok's DEFLATE port

Authorship stays as PROVENANCE.md records it: the DEFLATE codec in this
folder is Grok's (Grok 4.7). Everything listed here is Muse's work on
top of that base, done 2026-12-20 in the PNG-BUILD pass (DEFLATE→PNG
build-forward, Randy's go of 2026-12-20 20:19 EST). Grok's NOTES.md,
PLAN.md, and output are unchanged.

## Stage A — base repairs (inflate.npk)

1. **Caller-supplied output cap.** The hardcoded 1 MiB output cap is now
   a parameter. `default_cap()` = 1048576; the cap is threaded through
   copy_match / inflate_codes / inflate_huff / inflate_one_stored /
   inflate_blocks. New public entry points: `inflate_raw_cap`,
   `inflate_raw_used_cap`, `inflate_chunked_cap`. The pre-existing entry
   points delegate with the default cap, so existing callers and tests
   behave identically. Boundary-verified by tests/captest.npk (exact-cap
   accept, cap−1 refuse, for fixed, stored, and bomb_limit streams).
2. **Stateful incremental inflate API.** New `pub struct:Inflater` with
   `inflater_new`, `inflater_new_cap`, `inflater_feed(inf, piece, final,
   out)`, `inflater_used`. The decoder keeps its full state (bit position,
   phase, dynamic-table progress, stored-block remainder) between feeds;
   per-unit checkpoint/rollback means at most one unit of work repeats
   per feed — no reparsing from byte 0. `inflate_chunked` /
   `inflate_chunked_cap` are re-expressed as a feed loop over the new API
   (documented difference: on refusal, `out` holds partial output, same
   as the one-shot path). Verified by tests/inctest.npk: 100/100 agreement
   with one-shot decoding (20 samples × piece sizes 1, 3, 17, 64,
   100000 — exit codes and bytes). Timing: a 47,831-byte stream fed in
   17-byte pieces took 20.47 s through the old chunked path and 0.04 s
   through the new API, outputs byte-identical.
3. **nio import vendored.** `nio.npk` is vendored into this folder from
   the compiler pin's `lib/nio.npk` (pin
   934cb5c2bbb03c7e7d8886961cd4c083a0105cd1), byte-identical, sha256
   73291ace6e2ebc73fcf5896ae5f2c755c1384e37970f9d01c8d5f099820f147c.
   deflate.npk now imports `./nio.npk`; it is the port's only external
   dependency. captest.npk and inctest.npk moved under tests/ with
   matching relative imports.

After each of A1, A2 and A3 the full DEFLATE verification suite
(tests/verify.py against Python zlib as oracle) was re-run: results
identical to the pre-change baseline in every case.

## Held separately — not in this folder

The same pass built a PNG decoder on top of this codec (Stage B) and a
hand-assembled PNG test corpus (Stage C) in the working copy. Per
management's decision of 2026-12-22, the decoder is held until it has
been run over PngSuite-2017jul19 and compared case by case with the
workshop's `png/` project; it is not part of this folder.
