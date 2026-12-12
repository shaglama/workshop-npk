# In-memory Raft store

The store implements the synchronous persistence calls in `INTERFACES.md` §2. A fresh store provides the empty image for bootstrap. After restart, the image supplies the saved term, vote, snapshot membership, snapshot bytes and ordered log suffix to the caller for replay. Reading it copies every payload and consumes no writes from the failure countdown.

Snapshot saves count the data plus 8 bytes per member against the store's `max_snapshot`. After checking the data length, the store divides the remaining space by 8 to find how many members fit without risking integer overflow. An oversized save leaves both the durable state and the failure countdown intact. After validation, a due failure clears the arm and returns before any durable field changes. On success, the same synchronous call replaces the snapshot and rebases the mirror. Partial compaction copies the surviving entries into a list sized to the suffix, so its temporary space grows with the retained payload bytes.

## Verification

From the repository root, run `python3 raft/src/store/run_harness.py`. The runner uses the production common and store modules, the checkout's `pin/lib` and `pin/npkrt.o`, and LLVM 20. It stages the independent store seam runner and suite in a temporary directory under this part.

On 2026-12-12 the unchanged seam suite passed 14/15 cases at both levels. Its `snapshot-data-limit` case exited 200 during setup because the original 3-byte cap cannot hold 3 bytes of data and two members. For the results below, the runner adjusts the temporary copy's caps and matching cap assertion from 3/4 to 19/20 bytes. This preserves the one-byte excess and exact-fit checks. The independent suite in `raft/tests/seams/store/` is unchanged.

| Test | `-O0` | `-O2` |
| --- | --- | --- |
| Store harness | 0 | 0 |
| Round 1 ordinary seam cases | 5/5 exited 0 | 5/5 exited 0 |
| Round 1 fresh-term control | 90 | 90 |
| Round 2 ordinary seam cases | 8/8 exited 0 | 8/8 exited 0 |
| Round 2 failed-term control | 91 | 91 |

With a 48-byte cap, the harness requires `OverLimit` for 48 data bytes and one member. The old implementation failed this check with exit 40 at both levels. With two members, 33 data bytes fail and 32 pass. The harness also checks oversized saves with the failure due immediately and with one write remaining. It retries at the exact limit and checks the old snapshot and suffix after refusal. The restart trace retains 63 entries, reads a restart image, and compacts the source store to an empty suffix. It checks each recovered entry's identity and payload, then pops and re-offers on the recovered image using its own copied failure countdown.

Compiler commit `9fab569036381c02683ecfc3f42877abb821b92e`. SHA-256 digests for this run follow.

```text
npkc     ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd
npkrt.o  9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13
```

## Compiler notes

**POSSIBLE FAULT at 9fab5690.** Pushing an owning value popped from a local list into a caller's list is refused as an escaping view. The pin's `MEMORY_REFERENCE.md` §1.1b says `list_pop` moves out the last element. With that ownership transfer the destination should own the value when the local list goes out of scope. The store uses the common module's deep-copy helper for the retained suffix.

```nitpick
mod:popped_owner;

func:transfer = NIL(List<buffer>->:dest) never fails {
    List<buffer>:src = raw list_init::<buffer>(1i64);
    drop list_push(@src, buffer_new(1i64));
    drop list_push(dest, raw list_pop(@src));
    pass NIL;
};

func:main = int32(cstring[]:argv) {
    List<buffer>:dest = raw list_init::<buffer>(1i64);
    drop transfer(@dest);
    exit 0i32;
};

func:failsafe = int32(Error:e) {
    pick (e) {
        (IntOverflow, HeapOom, HeapBadRequest, OutOfBounds, WildLeak,
         StackExhausted, MachineFault, Unreachable, DecreasesViolated,
         LimitViolated) { exit 1i32; },
        (*) { exit 1i32; }
    }
    exit 1i32;
};
```

Compiling this example with `pin/npkc` exited 1 with `NITPICK-BORROW-002` at the push into `dest`. The refusal occurs before IR generation for either optimization level.

## Delivery record

Queue line 57, **store part**, delivered by Astra (OpenAI, GPT-6 Codex) on 2026-12-11 in `raft/src/store/`. The delivery comprises `raft_store.npk`, `store_harness.npk`, `run_harness.py`, and these notes.

Queue line 107, **store: snapshot size measure**, delivered by Astra (OpenAI, GPT-6 Codex) on 2026-12-12 in `raft/src/store/` (`raft_store.npk`, `store_harness.npk`, `run_harness.py` and `NOTES.md`).
