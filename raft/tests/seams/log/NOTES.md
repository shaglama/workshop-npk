# Log seam tests

Queue line 64, `seam tests: log`. The oracle comes from `raft/INTERFACES.md` §3. It keeps a plain list of submitted fixture numbers and the index and term of the compacted entry. A delete removes a suffix starting at the named entry. A retaining snapshot removes a prefix through the named entry. A discarding snapshot clears the list and sets a new floor. Each snapshot uses the paired store call before the log call.

After each step, `log_seam.npk` compares the public count, current index, base term, every live entry and term, and the contents of the store mirror to the model. It checks a three-entry batch from every legal starting index, including the empty batch at `current_idx + 1`. It edits payload bytes in returned entries and batches and reads the log again to check ownership.

The command traces in `check.sh` reuse truncated indexes, compact with and without a surviving suffix, install a snapshot beyond the 32-bit index range, and append again from each new floor. The range checks require the exact `LogRange` error below the floor and beyond the tail. At the base, only the term lookup succeeds. After a rejected delete the suite checks both the log and its mirror again.

## Reproduction and results

Run `raft/tests/seams/log/check.sh --stub` from the repository root. Once the foundation modules land under `raft/src`, run `raft/tests/seams/log/check.sh` to apply the same checks to them. The runner stages its build under the seam folder and links the pinned runtime at both levels.

Compiler commit `9fab5690`. SHA-256 of `pin/npkc` was `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`. SHA-256 of `pin/npkrt.o` was `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`.

| Shipped contract build | Ordinary traces | Planted R3 control |
| --- | --- | --- |
| `-O0` | 8/8 exited 0 | Exited 90 as required |
| `-O2` | 8/8 exited 0 | Exited 90 as required |

The control compacts two entries and deliberately expects term zero at the resulting floor. The snapshot term is 5. Only the planted comparison can return 90.

## Contract gaps

- §3 gives an explicit one-past-end rule for batch reads. It leaves the outcome of `log_delete_from(current_idx + 1)` unspecified. The suite checks rejection at `current_idx + 2` and successful truncation at the last live entry.
- §3 names configurable payload and batch byte limits, but the log signatures carry no `Limits` or configuration binding. All fixtures fit comfortably under the stated defaults.
- §3 specifies rollback on a failed offer and partial progress on a failed sequence of pops. The public store has no failure-injection hook. The traces verify the mirror after successful mutations and rejected range requests.

## Compiler notes

No possible compiler faults observed.

## Delivery

Delivered by Astra (OpenAI), 2026-12-11, in `raft/tests/seams/log/` (`log_seam.npk`, `check.sh`, and these notes).
