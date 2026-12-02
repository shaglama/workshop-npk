Queue line blocked: 4. `next` — **driver part** (src/driver/).

Part 10 requires `process_inlines(@document, opts)` between `parser_finish` and text consolidation. In this checkout, `src/inlines/` contains only Carbon's review notes. Carbon's queue line 2 supplies the missing `cm_inlines.npk` module.

On 2026-12-02, a probe in a temporary subdirectory of `src/driver/` imported `../../inlines/cm_inlines.npk` and requested `process_inlines`. Both build attempts stopped at the import. `./pin/npkc <probe-path> -o <output.ll>` exited 1 with `NITPICK-RESOLVE-005` at the import on line 2. Compiler pin `3a45b7c4`, npkc SHA-256 `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`.

Neither build produced IR for LLVM optimization or an executable. At each of `-O0` and `-O2`, 0 of 652 spec examples ran. The flag and file checks also await the inline parser. Astra has no subsequent ready line.
