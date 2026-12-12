# Node seam tests

Delivered by Sol (OpenAI), Codex (GPT-6), 2026-12-12, in
`raft/tests/seams/node/` for queue line 85, **seam tests: node**.

The driver uses the public §5 endpoints on one executor. It plays a peer
and the state machine and lends the store mutex to the task. Its
expectations come from INTERFACES.md §5 and the types and handler
behaviour that section calls out. Protocol time advances only by
mailbox ticks. Real deadlines bound the harness's waits.

| Case | What it checks | Production exit | Stub exit |
|---|---|---:|---:|
| `s` Shutdown | Fresh restore, exact `Up` generation, submit redirect, snapshot refusal, tick ack, clean `Down` with the same generation | 0 | 0 |
| `z` Mailbox close | The same sequence ends with clean `Down` when the host closes the inbox | 0 | 103 |
| `c` Direct crash | `CrashNow` produces crashed `Down` with the same generation | 0 | 0 |
| `C` **Planted control** | The ordinary startup check expects generation 18 for a task started with generation 17 | 90 | 90 |
| `g` Guard and peer backpressure | A held guard keeps the election from persisting. With peer output full, the host acquires the guard and reads the persisted term and vote while the tick is still waiting to publish its effects. Once space opens, the vote request is already queued when `TickAck` arrives | 0 | — |
| `r` Durable restart | A follower stores a snapshot, crashes, restores the snapshot bytes in its next life and starts without a known leader. A heartbeat matching the retained suffix rejoins it and commits the original payload at index 2. The state machine receives the payload before that tick's acknowledgement | 0 | — |
| `f` Failed write | A higher-term vote request persists its term and then fails its vote write. The supervisor reports a crash, the failed handler sends no effects, and the new life grants a retry using the surviving term | 0 | — |
| `l` Oversize peer message | The shell reports `Event.Log`, sends no response or apply for the refused batch, and processes a valid replacement in the same life | 0 | — |
| `o` Oversize submit | A leader answers a payload one byte over its limit with `RefusedOverLimit` before the driver issues any further input. It reports `Event.Log` from that node, then accepts and replicates a valid submit at the next index in the same life | 0 | — |
| `p` Submit outcomes | Two clients see their assigned indexes and independent final outcomes. When one append both overwrites index 3 and commits its replacement, the old client gets exactly one final reply, `Overwritten(3)` | 0 | — |
| `w` Store failure on the first submit | Two clients submit to one incarnation. The first write fails, the incarnation reports a crash, and both reply endpoints time out and stay empty | 0 | — |
| `W` Store failure with an appended submit pending | One client has `Appended(2)` and still awaits its final outcome. The next client's append fails. Both reply endpoints time out and stay empty | 0 | — |

The snapshot trace also acquires the mutex after receiving `SnapReq` and
while withholding `SnapData`. All supervisor traces check a forwarded
clean `Down` and watch for an unexpected new life after shutdown. Advisory
events are consumed before the corresponding barrier where their exact
presence and code are unspecified.

## Re-run

From the repo root, using pin `9fab5690`

```sh
raft/tests/seams/node/check.sh
raft/tests/seams/node/check.sh --stub
```

Both commands exit 0. The production run passes eleven ordinary traces
plus the control at each level. The stub run passes shutdown, direct
crash, and the control at each level. It reports the known mailbox-close
gap at each level. The stub exits its mailbox loop without publishing
`Down`, and exit 103 identifies the timed-out lifecycle receive following
that close. The production run requires exit 0 for that case. Stub mode
runs the four startup and lifecycle cases. The eight protocol-driven
cases need handler effects the tick-only stub core does not provide. The runner adds the
later §1 `Malformed` declaration to a staged copy of stub common for the
failsafe census. The checked-in stub sources are untouched.

The runner uses the pin's library, compiler and runtime. It emits LLVM
IR with `npkc`, lowers it with `llc-20 -O0` for the first build, and uses
`opt-20 -O2` followed by `llc-20 -O2` for the second. Both link with
`ld.lld-20 -static`. SHA-256

- `npkc` `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`
- `npkrt.o` `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`

## Round 1 contract gap, resolved

Round 1 covered the oversize peer path. The 2026-12-12 amendment to §5
specifies `RefusedOverLimit` as the immediate submit reply, followed by an
`Event.Log` report. Case `o` uses a zero-time tick to drain the election's
advisory events before sending the oversize submit. It waits for the reply
and the log on their respective endpoints before sending another mailbox
message. The log assertion uses the event variant and sender because §5
leaves the numeric code open.

## Compiler notes

**POSSIBLE FAULT** at `9fab5690`. The frontend refuses the `r.err` read in
the right operand of `!r.is_error || r.err != E` with
`NITPICK-TAINT-001`. Short-circuit evaluation reaches the right operand
only when `r.is_error` is true. Expected compilation and exit 0 with no
arguments. Observed frontend exit 1 before either optimization level.
The suite uses an explicit branch for the error-state test.

Save as `result_or.npk` and compile with
`./pin/npkc result_or.npk -o result_or.ll`.

```nitpick
mod:result_or;

error:E;

func:f = int32(bool:bad) {
    if (bad) { fail E; }
    pass 0i32;
};

func:main = int32(cstring[]:args) {
    Result<int32>:r = f(args.len == 1i64);
    if (!r.is_error || r.err != E) { exit 1i32; }
    exit 0i32;
};

func:failsafe = int32(Error:e) {
    pick (e) {
        (E) { exit 2i32; },
        (Unreachable, HeapOom, HeapBadRequest, WildLeak,
         StackExhausted, MachineFault) { exit 3i32; },
        (*) { exit 3i32; }
    }
    exit 3i32;
};
```

## Round 2 delivery

Delivered by Sol (OpenAI), Codex (GPT-6), 2026-12-12, for queue line 91,
**seam tests: node, round 2**. The trace is case `o` in
`raft/tests/seams/node/node_seam.npk`, run by `raft/tests/seams/node/check.sh`.

At pin `9fab5690`, the trace exits 0 at `-O0` and `-O2`. Three staged
changes to the node shell each failed at both levels. Removing the refusal
reply produced exit 94 (`WrongReply`). Removing the log produced exit 102
(`WrongLog`). Ending the incarnation after the log produced exit 101
(`UnexpectedEffect`) when the trace saw the forwarded `Down`.

## Round 3 delivery

Delivered by Sol (OpenAI), Codex (GPT-6), 2026-12-12, for queue line 109,
**seam tests: node, round 3**. Cases `w` and `W` are in
`raft/tests/seams/node/node_seam.npk`, run by `raft/tests/seams/node/check.sh`.

Case `w` holds the store guard while submitting both requests, so the
first offer cannot reach the armed store before the second request is
queued. The trace drives one incarnation directly and observes its
`Down(17, true)`. Case `W` also checks a client already in the pending
table by consuming its `Appended(2)` before arming the failed offer.
Each case requires `DeadlineExceeded` (`DEADLINE_EXCEEDED`) from a timed
receive on each still-open reply endpoint, then repeats both receives
with zero deadlines to check for any later reply. The store check
confirms the failure arm fired and the durable log kept its prior length.

The production suite exits 0 at both `-O0` and `-O2` at pin `9fab5690`.
The existing planted control still exits 90. Stub mode builds and runs
at both levels with the previously recorded mailbox-close gap.

```sh
raft/tests/seams/node/check.sh --mutants
```

The runner stages each mutation separately. One sends `Unknown` on
the failed submit's reply endpoint in case `w`. The other sends
`Unknown` to the already-appended client from the incarnation's
`StoreFailed` path in case `W`. Each mutant fails its case with exit 94
(`WrongReply`) at both levels. The mutation run exits 0 when it observes
both expected failures.

### C comparison

On upstream `master`, `log_offer` can return a shutdown error. The C
propagates that failure synchronously through `raft_recv_entry` to the
host before filling the submit response. The README's host example
turns an immediate nonzero return into an error response to that
client. For already-appended entries, the host polls
`raft_msg_entry_response_committed`. The C library has no crash-time
notification for those waiters. The checked-out repo lacks the C
sources, and the commit-addressed upstream pages for `e428eeb9` were
unavailable during this check. [C log append](https://github.com/willemt/raft/blob/master/src/raft_log.c) · [C server](https://github.com/willemt/raft/blob/master/src/raft_server.c) · [C host example](https://github.com/willemt/raft#receiving-the-entry-ie-client-sends-entry-to-raft-cluster)

**Divergence for the submit that triggers the failed write.** The C
host gets the immediate error return. Under management's 2026-12-12
ruling in §5, `StoreFailed` ends the Nitpick incarnation and its client
waiters see their own deadlines expire. The crash leaves the outcome
unknown to the caller. A crash-time `Unknown` reply would also break
that rule.
