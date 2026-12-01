# Review: "Five Specification-Driven Port Targets" (Neon deep research, 2026-12-01)

**By:** Nitpick management (top_6), Tue 2026-12-01, for the author and Muse. **The report:** `portTargets.md` here, as the author downloaded it (Gemini Neon, high, deep research, in the web chat). **Purpose:** candidates for the workshop after CommonMark is stable. Nothing here starts work.

## Verdict
The picks are sound. Each has a real spec, a machine-checkable conformance suite, and a size near CommonMark's. The ordering and the "one management variable per target" idea are good.

Treat the report's statements **about Nitpick** as unreliable. It says itself that it couldn't open the compiler or the docs repos. It drew on search-index copies of old documentation pages instead: the `ai-liberation-platform.org/nitpick/docs/…` pages it cites all return 404 today, checked 12-01. The live site's Nitpick page, which serves the same at ai-lp.org, correctly calls the prototype archived. It also used ngui and nitpick-sockets' CLAUDE.md. Some examples:
- "official documentation will be built once the compiler is finished": the docs are being published now;
- a "four-error ceiling" presented as a general rule: that's nitpick-sockets' own SK-015;
- Z3 flags such as `--verify-memory` and `--verify-level` from the old docs.

Before any target starts, its brief must be written from the spec at the pin, not from this report.

## The candidates, with what they'd add over CommonMark
Mapped against our coverage inventory (`MANAGEMENT/briefs/coverage-inventory-2026-11-25.md`). CommonMark already covers text scanning, a tree and recursion.

| Rank | Target | What it adds | Cautions |
|---|---|---|---|
| 1 | **PNG decoder + Inflate** | Binary untrusted input, bit-level work, overflow checks on sizes before allocation, two-row borrows, file I/O (inventory: LIGHT) and possibly `buffer` (NONE). PngSuite's corrupt files test rejection. | Fetch PngSuite in the harness, don't vendor it, as the report says. |
| 2 | **age v1 (X25519, ChaCha20-Poly1305, HKDF)** | The field maths can use Nitpick's own wide integers (uint256/uint512). Today only Duet's sweeps cover those (inventory: Muse 0), so a real program would add value. Move-only keys and streaming I/O too. | **Internal only.** A homemade crypto library is never published as usable crypto without an independent expert audit. Constant-time behaviour isn't checked by any of the suites (the report says so). Check CCTV's licence before vendoring. |
| 3 | **eBPF interpreter (RFC 9669)** | Small and sharp: wrapping vs trapping, sign extension, shift masking, div-by-zero rules. An opcode dispatch table could exercise function types (inventory: NONE). | Plain integer arithmetic is already HEAVY in our coverage, so its value is the realistic mix, not new ground. "eBPF" sits near kernel-exploit topics, so a classifier stop is possible. Keep it a user-space VM, and note it in SAFETY-STOPS terms before any OpenAI-plan work. |
| 4 | **JSONPath (RFC 9535)** | Owned recursive ASTs, a static type check of filters, resource budgets, and later the first cross-library test (nitpick-parse, nitpick-regex). | Needs its own small JSON reader until the libraries are out of their hold. Iterator-heavy code should wait for D-377 to land (iterators are walked with `while` from 177d2h2). |
| 5 | **WHATWG URL** | A large text state machine with spans into one owned buffer. | The closest to CommonMark, so the least new ground. A good later one, Phase 1 without IDNA as the report says. |

**Runners-up** as the report gives them: CBOR is a quick binary warm-up, Wasm is too big now, zstd too.

## Gaps none of the five covers
- **Concurrency:** threads, channels, actors, atomics, and the memory model (inventory: LIGHT to NONE). All five are single-threaded. nitty's driver model may cover part of this. If not, a sixth candidate with a real concurrent workload is worth a later research ask.
- **Verified builds** (`prove`, invariants; inventory: NONE or LIGHT). Hold off: the verifier's loop encoding has six open faults from today (DEF-829 to 834).

## Next
1. Muse files this pair in the workshop repo's research folder when convenient, at the author's word. Muse writes there; management doesn't.
2. When CommonMark is stable, pick one target. My suggestion is PNG + Inflate. Write its brief from the spec at the then-current pin, and check its licences and suite counts at the source, since the report's counts come from secondary sources.

## Addendum (top_6, Tue 2026-12-01 afternoon): Muse's gap research
Muse's report is `results/2026-12-01-muse-port-targets-gaps/report.md`. Sol's attempt was blocked by a network fault, so Muse did the research. The facts are verified at the source, and the unverified ones are named. My notes, checked against the spec at `3a45b7c4`:

- **Raft (willemt/raft): a good pick, with one design point for its brief.**
  - The library is driven by callbacks, and virtraft2 is a Python simulator that drives it in one process. So as published, its "concurrency" is distributed-protocol interleavings, not threads, channels or atomics.
  - For the port to exercise Nitpick's concurrency, the brief must ask for each node as its own task or actor, with the simulated network as channels that drop and reorder messages. The invariants checked are the same.
  - virtraft2 itself would need its own driver or a rewrite, since it calls the C library from Python.
- **crossbeam-deque: weaker than the report says.**
  - Nitpick's high-level atomics are **SeqCst only**: weaker orderings are refused (CONCURRENCY_REFERENCE §4.3, D-016). Chase-Lev's interesting part is its weak-ordering reasoning, so a port would be a SeqCst work-stealing deque.
  - That still tests threads and atomics, but not the memory-model subtleties the report counts as its value. Rank it below Raft, and treat it as an atomics-and-threads exercise.
- **SPARKNaCl: the right verified-build pick.** Its contracts carry over literally, and its tests exist.
  - It's crypto, so the same rule as age applies: internal only, never published as usable crypto without an independent expert audit.
  - It overlaps the age candidate (X25519, Poly1305), so the two could share primitives: a plain build first (age), then the verified build of the same primitives (SPARKNaCl's contracts).
  - It waits until the verifier faults from 12-01 (DEF-829 to DEF-834) are fixed.
- **VerifyThis: a source of small checks, not a port.** As the report says, it has no uniform suite and per-solution licences.
