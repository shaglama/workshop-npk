# Net seam tests

Run `raft/tests/seams/net/check.sh` from the repository root. The runner builds
`net_seam.npk` against the production common and net modules, starts a fresh
process for each trace and removes its local build directory on exit. It uses
the pinned compiler, library and runtime with LLVM 20. A timeout fails the run.

The tests drive only the §6 inbox and three §1 mailboxes on one executor.
Each expected peer must arrive at the specified mailbox before that window's
Tick. Each Tick must carry the exact elapsed time. Deadlines bound the test
waits. Only the script advances virtual time.

## Round 1 checks from INTERFACES.md §6

| Keys | What the trace checks |
| --- | --- |
| `w` | Fill a net inbox capacity behind three sends to force consumption before checking for premature delivery. After the first mailbox's Tick, read all three peers with zero deadlines. Check source order, same-link arrival order and the next window. |
| `a b c` | Three batches of 16 tagged sends over four links, followed by three drain ticks. Interleaved and grouped arrival orders use seed 17. A second run of the interleaved script uses 8321. |
| `q z` | Start with 61 or 64 occupied slots. Wait for an independent delivery to another mailbox before freeing any. Require exactly 3 or 0 peers before the first Tick, then 64 before the second. Check every remaining tag on the third, including a new arrival behind the backlog. |
| `p` | A one-way outage drops sends at arrival even if healed before the Tick. Reverse traffic and post-heal sends survive. |
| `d` | Drop peer 2 with delayed traffic on four incident links, sends in the open batch and further sends after removal. Unrelated traffic survives. Leave mailbox 2 open and unread for more than 64 broadcasts, require both live peers to progress and check that 2 received nothing. |
| `s` | A 17-byte prefix followed by each of the six message types at the exact encoded bound and one byte over. At 100% duplication, a 51-byte link retains three of four 17-byte copies. |
| `e` | Across windows, a new 36-byte request forces two oldest-first evictions from a 53-byte queue of three delayed replies. The reverse link keeps all three replies. |
| `n` | A snapshot of 36 fixed bytes, 16 membership bytes and 16 MiB minus 96 data bytes, followed by 44 fixed bytes and a 16 MiB packed batch. This fills 32 MiB exactly. Only the preceding small message is evicted. Check both deliveries, buffer lengths and markers. |
| `h g j x` | Two windows of 24 peers each. Check exact permutations, mixing across links, identical replay under changed interleaving and across builds, and sensitivity to a different seed and to a preceding all-loss window. |

The mixed-draw oracle uses a separate §1 RNG seeded at spawn. It enumerates
links in canonical order, draws loss below 100, then only for survivors draws
delay below 7 and duplication below 100. Percentages are 31 and 43. Copies
share the original due time, calculated before advancing the clock. Scanning
the expected records by millisecond, source and insertion order gives the
exact sequence for each destination. The net's output supplies no expected
values.

Section 6 leaves the shuffle algorithm open. The shuffle checks compare
48-byte tag sequences and test seed and stream sensitivity for these fixtures
without prescribing a specific permutation. The public channels expose the
quota through delivery counts and carryover, and the purge through absence of
traffic. They cannot show internal queue storage, loss counters or how room
was calculated.

## Round 1 test record

2026-12-12, compiler commit `9fab5690`. The runner exited 0.
SHA-256 for `pin/npkc` was `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`.
SHA-256 for `pin/npkrt.o` was `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`.

| Build | Ordinary cases | Planted control `C` | Shuffle comparisons |
| --- | --- | --- | --- |
| `-O0` | 15/15 exited 0 | Exited 90 | Passed |
| `-O2` | 15/15 exited 0 | Exited 90 | Passed |

The control deliberately expects tag 4 first in the window whose first
tag is 9. Only that check can return 90. All four shuffle traces matched
byte for byte between builds.

## Round 2 checks and test record

On 2026-12-12, `raft/tests/seams/net/check.sh` exited 0 at pin `9fab5690`
with the compiler and runtime hashes above. At both `-O0` and `-O2`, all
19 ordinary traces exited 0, control `C` exited 90, all shuffle comparisons
passed and each mutant failed at its intended assertion.

The new cases set loss and duplication to 0% and disable reordering.
For `L`, `l` and `M`, one window on link 1 → 2 holds a 16 MiB snapshot
(including two 8-byte members), a 16 MiB encoded batch (including sixteen
29-byte headers) and four empty AppendEntries heartbeats. Fixed fields
and envelopes add 36 + 44 + 4 × 44 = 256 bytes. The independent §1 RNG
with seed 17 gives delays of 573, 725, 942, 219, 545 and 828 ms in send
order. The first Tick advances 1 ms with no deliveries. The next advances
999 ms and checks every survivor in due order. The snapshot is oldest
even though two heartbeats fall due earlier.

| Case | Expected and observed at both levels |
| --- | --- |
| `L` | At 32 MiB + 64 KiB all six arrive, with zero losses. |
| `l` small-bound control | At 16 MiB + 220 bytes the batch and four heartbeats fit exactly. Only the snapshot is evicted. Losses rise to one in the first window and stay there. |
| `M` bound mutant | Only the bound changes from `L`, to 32 MiB. One eviction, five delivery attempts and exit 101 (`MissingSnapshot`). |
| `r` | With 61 slots occupied, tags 1–3 arrive, tag 4 is refused, then 4, 5, 6 arrive in order next Tick. Zero losses. |
| `r` discard mutant | Removing the refused packet leaves only two deliveries next Tick and zero losses. Exit 95 (`MissingDelivery`). |
| `r` tail mutant | Moving the refused packet to the tail with its due time unchanged gives 5, 6, 4 next Tick. All three arrive with zero losses. Exit 100 (`WrongTag`). |
| `f` | From empty with 67 due, exactly MAILBOX_CAP (64) attempts and deliveries to mailbox 3 precede its Tick. Tags 65–67 follow in order next Tick. Zero losses. |

The suite first checks deliveries against unmodified production code.
Since the public interface hides loss counts and refused attempts, the
runner repeats the new cases with a temporary copy of `raft_net.npk`
that writes two bytes before each broadcast (cumulative losses and
peer send attempts across all mailboxes for that window). In `r` and
`f` an independent signal to mailbox 1 precedes any reads of mailbox 3
and adds one attempt to the first window. This makes an extra attempt
at an already full mailbox detectable. Both refusal mutants start from
that measured copy and change only the deadline refusal path. The runner
checks exact exits and counts and removes all staged files on exit.

## Compiler notes

No possible compiler faults observed.

## Delivery

Line 95, `seam tests: net`, delivered by Astra (OpenAI Codex, GPT-6),
2026-12-12, in `raft/tests/seams/net/` (`net_seam.npk`, `check.sh`, `NOTES.md`).

Line 106, `seam tests: net, round 2`, delivered by Astra (OpenAI Codex, GPT-6),
2026-12-12, in `raft/tests/seams/net/` (`net_seam.npk`, `check.sh`, `NOTES.md`).
