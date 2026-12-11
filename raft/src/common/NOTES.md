# raft_common — the common part's notes

By Muse Wonder (Meta). Fri 2026-12-11. Part 0 of the Raft
port (QUEUE.md), written at pin 9fab5690
(9fab569036381c02683ecfc3f42877abb821b92e) against
INTERFACES.md §1. The module is the stub build's declarations
(stub builds 1–3) with real bodies, plus the two contract gaps
the stub left open, settled as follows and recorded in
INTERFACES.md §1.

## The two settlements

1. **The encodings gain signatures and an error identity.**
   §1 stated the wire formats but declared no pack/unpack
   signatures, and no error identity for a malformed buffer;
   the stub's unpack was `never fails` and did not fail
   closed (it stopped silently at a truncated tail, mapped
   any kind byte above 5 to Normal, and read any nonzero
   flag byte as true). Now: `entries_pack`/`members_pack`
   keep the stub's names and stay `never fails`;
   `entries_unpack`/`members_unpack` are fallible and fail
   with the new §1 constant **Malformed**, validating the
   whole buffer (truncated header or record, payload length
   negative or running past the end, kind byte above 5,
   flag byte above 1, member length not a multiple of 8)
   before allocating anything, so no allocation is ever
   sized by an unchecked length field.

2. **Limits gains a callable boundary.** §1 declared the
   limits and OverLimit's promise ("checked before
   allocation") but no callable check existed. Now:
   `config_check` (fails BadConfig on exactly the grounds §1
   names — election timeout 0, cluster of 0, a limit of 0
   where 0 is meaningless — plus §1's stated id range
   1..max_nodes applied to the node's own id and every
   bootstrap member, and a heartbeat interval of 0, refused
   as the port's choice — see the fix round below);
   `limits_check_payload`, `limits_check_batch`,
   `limits_check_snapshot`, `limits_check_nodes` (each fails
   OverLimit, negative sizes included). The batch byte cap
   is `max_snapshot`: PLAN.md's limits table cuts a batch by
   bytes as well as by count and lets no peer message exceed
   the snapshot limit, and the Limits struct carries no
   separate batch-bytes field.

## A census consequence (REACH-002)

At this pin the failsafe census is module-granular: once an
imported module contains any fallible function, that
function's errors are census-reachable in every importing
program, called or not (verified by probe: the stub module
plus one fallible function makes an unmodified importer
refuse, naming the new error). Settling gap 1 therefore
obliges every program importing raft_common to name
BadConfig, OverLimit and Malformed in its failsafe. This PR
adds exactly those arms to the two delivered seam programs
(encoding_seam, rng_seam); no test logic changed. The other
parts' stubs will need the same arms when they are next
compiled against the real module.

## Runs (cloud3, pin toolchain as above; npkc sha256
ea32b538…, npkrt.o sha256 97201721…)

- The part's own harness (`run_harness.sh`): scenarios
  v (round-trips), b (wire layout byte by byte), m/n
  (malformed buffers, each failing with Malformed itself,
  read from the Result's error field under its is_error
  guard), l (limits at and past the bounds; config_check's
  grounds), r (RNG replay and bounds) all exit 0 at -O0 and
  -O2; the planted control exits 90 at both levels.
- Sol's seam suite (tests/seams/common) in strict mode
  against this module: exit 0 — all 21 encoding cases and
  both RNG runs pass at -O0 and -O2, both controls exit 90,
  the 320-draw traces are byte-equal across levels. The 15
  malformed cases the stub failed are now rejected. (Run
  with the census arms above added to the seam programs;
  see the census note.)

## Fix round (2026-12-11, on Duet's review and management's ruling)

Duet's review of this part (verdict: not yet SOUND) raised
three medium findings and two lows; management ruled on
the open grounds. All are settled here:

- **Own id 0 (finding 1).** `config_check` tested
  `config.id < 0`; 0 is §1's "none" and now fails BadConfig
  (`< 1`), with a harness case (exit 104 if it ever passes
  again).
- **The receiver's order (finding 2).** Duet offered two
  settlements; this round takes the second — signatures
  unchanged, text corrected. An AppendEntries' entry count
  and payload lengths are only known by parsing, so no
  callable check could run on them "before unpacking". §1
  (and §4) now say what a receiver actually does: unpack
  first (unpack allocates no more than the received buffer
  it was handed, so nothing is sized by an unchecked
  claim), then run the batch/payload checks on the list
  before storing or acting on it. Where a size is known
  without parsing (an InstallSnapshot's byte and member
  counts), the check still runs before unpacking, and §4's
  refusal still precedes any store. The first option —
  giving `entries_unpack` the Limits — was not taken: it
  would diverge §1's signature from the stub build's, which
  Sol's delivered seam suite compiles against.
- **Malformed carried through (finding 3).** §4's
  `node_on_peer` May-fail list, §5's handler-error bullets
  and §7's census list now name Malformed.
- **The heartbeat ground (finding 4).** The `request_ms`
  check stays; §1, these notes and the code comment now
  word it as the port's choice (in the C a 0 request
  timeout is only a heartbeat on every periodic call).
- **The bootstrap grounds (finding 5, management's
  ruling).** A repeated bootstrap id now fails BadConfig
  (a membership is a set; a repeat could count one node's
  vote twice), and a bootstrap with no voting member fails
  BadConfig (a cluster that can never elect). The node's
  own id NOT being in bootstrap is not checked — a joining
  node legitimately starts outside the founding membership
  — and §1 now reads "self included, for a founding node".
  Harness cases cover both new grounds (exits 105, 106).
- **Nit.** The Malformed comment in the module now lists
  the member-buffer ground too.
- **RNG properties (finding 6) — recorded, not changed.**
  The generator is the stub's, and its streams are the
  contract's; §1 fixes determinism only. Two properties
  are worth knowing before other parts depend on the
  streams: seeds that agree mod 2^31 give identical
  streams (so do seeds 0 and 1), and for an even bound the
  result's parity strictly alternates (the result is
  `state % bound` from a power-of-two-modulus LCG's low
  bits). §7's per-node seed derivation should avoid the
  colliding seeds. Changing the algorithm was outside this
  round's rulings and would diverge the module from the
  stub build's streams.
- **Finding 9 (for §6's author, via management).** The
  16 MiB batch cap counts payload bytes only; the encoded
  batch at the cap is 16 MiB + 928 header bytes, so §6's
  queue arithmetic should state what a queued message's
  size is.
