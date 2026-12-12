# Raft entry log

The log implements `INTERFACES.md` §3 as amended by PR #30. It uses a contiguous list indexed relative to the snapshot floor. An append checks the log's bound payload limit, offers the entry to the store and then takes ownership. Truncation persists each newest-first pop before removing that entry from the live list. If a pop fails, the remaining live entries still agree with the store. Snapshot compaction drops the covered prefix and records the new floor and term. A partial compaction copies the retained suffix once, so temporary memory scales with that suffix's payload bytes.

Batch admission scans the contiguous prefix under the caller's count, the log's count limit and the full encoded byte budget, including 29 bytes per entry. It allocates the result and copies payloads after admission. At the floor, the term lookup answers the saved term even after full compaction (R3). One-past-tail remains a valid empty batch start and returns `LogRange` from deletion.

The port follows the offer, newest-first delete and floor arithmetic of Willem-Hendrik Thiart's C log. The growth case adapts the append/poll/regrowth sequence from `TestLog_front_and_back_pushed_across_boundary_with_enlargement_required` to the §3 contiguous batch rule. I cross-read the available upstream master pages for the C log and tests. The commit-addressed pages and upstream Python fuzzer could not be retrieved, so the seeded harness uses the append, poll and delete mix specified in PLAN.md. [C log](https://github.com/willemt/raft/blob/master/src/raft_log.c) · [C tests](https://github.com/willemt/raft/blob/master/tests/test_log.c) · [Upstream license](https://github.com/willemt/raft/blob/master/LICENSE)

## Verification

From the repository root, run `python3 raft/src/log/run_harness.py`. It uses the real common and store modules in the checkout, LLVM 20, and the pinned compiler, runtime and library. The seeded harness checks the index, term, metadata and payload at every position against a plain list model and compares the store mirror after each command. Its poll removes the oldest item using the paired retaining snapshot call. The other harness cases check the exact encoded batch limit, rollback and retry after a failed offer, partial progress and retry after a failed pop, batch order after compaction and regrowth, and a live entry at the largest representable index.

The seam runner and source are staged under the log part. The staged source adds `Malformed` to the common import and failsafe arm to satisfy the documented module-wide census at this pin. It runs the original assertions, traces and planted controls.

| Test | `-O0` | `-O2` |
| --- | --- | --- |
| Batch bounds, failed offer, failed pop, compaction and growth | 4/4 exited 0 | 4/4 exited 0 |
| Seeded model fuzz | 8/8 exited 0, 4,096 commands | 8/8 exited 0, 4,096 commands |
| Round 1 ordinary seam traces | 8/8 exited 0 | 8/8 exited 0 |
| Round 1 compacted-term control | Exited 90 | Exited 90 |
| Round 2 additional seam traces | 4/4 exited 0 | 4/4 exited 0 |
| Round 2 failed-offer control | Exited 91 | Exited 91 |

Case 23 uses a 35-byte payload limit and a 64-byte snapshot limit. An entry at the payload limit plus its 29-byte header fills the batch exactly. The standalone failed-offer case (`f`) arms the next store write, requires `StoreFailed`, checks that the log and mirror are still empty, and verifies that the retry lands at index 1 in both. With a temporary copy of the log that pushes before offering, `f` exits 51 at both levels on the state check.

Compiler commit `9fab569036381c02683ecfc3f42877abb821b92e`. SHA-256 digests follow.

```text
npkc     ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o  9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

## Compiler notes

**POSSIBLE FAULT at 9fab5690.** The pinned compiler refuses the read of `r.err` on the right of `!r.is_error || ...` with `NITPICK-TAINT-001`, before either optimization pass can run. The right operand runs only when `r.is_error` is true under OP_REFERENCE §0's short-circuit rule, so the read should be permitted and this program should exit 0. The harness uses a standalone positive `is_error` guard.

```nitpick
mod:or_error_guard;
error:Expected;

func:example = NIL() { fail Expected; };

func:main = int32(cstring[]:argv) {
    Result<NIL>:r = example();
    if (!r.is_error || r.err != Expected) { exit 1i32; }
    exit 0i32;
};

func:failsafe = int32(Error:e) {
    pick (e) {
        (Expected, HeapOom, HeapBadRequest, WildLeak, StackExhausted,
         MachineFault, Unreachable) { exit 2i32; },
        (*) { exit 3i32; }
    }
    exit 3i32;
};
```

## Delivery record

Queue line 64, **log part**, delivered by Sol (OpenAI, GPT-6 Codex) on 2026-12-11 in `raft/src/log/`. The delivery includes `raft_log.npk`, `log_harness.npk`, `run_harness.py`, `LICENSE` and these notes.

Queue line 68, **log harness: case 23 config and the failed-offer case**, delivered by Sol (OpenAI, GPT-6 Codex) on 2026-12-12 in `raft/src/log/` (`log_harness.npk`, `run_harness.py` and these notes). The runner exited 0 with 26 checks per level at `-O0` and `-O2`, including the seam controls.
