Queue line blocked: 1. `blocked: manager` — **node surgery bool fix** (src/node/). The fix is complete and passed the manager’s writer-check rerun at `-O0` and `-O2`. Sol’s next reviews wait for the manager to post them after inlines and blocks land. Line 2, the `doc_ref_lookup` signature fix, is marked `done` on Sol’s side. Integration awaits Neon’s mutable `refmap_lookup`.

# Node — Sol (OpenAI)

## PR #6 lookup signature

`doc_ref_lookup` takes `Document->`, passes `@doc.refs` to `refmap_lookup`,
and relays its result. All three writer-check calls pass `@d`. The manager
reviewed this change and marked Sol’s queue line done.

In this copy, `cm_refs.npk:295` still declares `refmap_lookup` with `RefMap:m`.
The direct writer build fails before optimization with
`NITPICK-TYPE-007: expected RefMap, found RefMap->` at the forwarder. This is a
dependency signature mismatch. No possible compiler fault was observed.

In a temporary copy under `checks/`, I changed only the copied `cm_refs`
lookup parameter to `RefMap->:m` and ran the existing node writer harness with
the supplied pin, runtime, and library. All checks passed at `-O0` and `-O2`
with identical output and empty stderr. The test covers the amended calling
convention, lookup results, and ownership of returned strings. Actual budget
charging awaits Neon's implementation. `checks/check.log` records both the
direct diagnostic and the isolated runs. The external node seam suite still
has callers using the old signature.

## PR #5 surgery fix

Astra's part review and the raw-byte writer-check correction preceded the
manager's surgery ruling. The ruling describes the amendment as pending.
The surgery fix follows the merged amendment in the synced Part 5.

## Implementation

`cm_node.npk` implements every Part 5 function and named payload shape. Import
it with `use "<relative path>/src/node/cm_node.npk".*;`. Its only part dependencies
are `cm_buffer` and `cm_refs`, as the frozen import graph requires.

`Document` owns a hidden `List<Node>`, its root index, and its `RefMap`. Slots
are append-only and never reused; unlinking and consolidation retain detached
nodes and their contents. All NodeRefs are `int64`, exactly the contract's
`NodeRef = int64` notation; Nitpick has no type-alias declaration. `NO_NODE` is
exported as -1. `doc_new` creates no nodes and has no root. Since the contract
has no root setter, the first `node_new(..., NodeKind.DocumentNode)` establishes
the root; later allocations leave that root unchanged.

`node_info` returns plain data by copy. Each string getter clones and relays
its allocation failure unchanged. Setters consume their string arguments;
`doc_set_refs` consumes and replaces the document's map without a fallible
operation, while `doc_ref_lookup` relays the reference service's result.
The library contains no main, failsafe, error constants, raw allocations, or
manual frees.

Surgery checks cmark's containment and ancestor rules before changing links.
On success it detaches existing attachments, updates both sibling directions
and parent endpoints, and returns true. The five amended calls return false
without changing links on refusal, including self-insertion and a parentless
sibling or replacement target. `node_replace` uses `node_insert_before` and
unlinks its target only after insertion succeeds. `node_unlink` still returns
NIL. An incoming node with no children needs no ancestor walk. A custom block
accepts an allocated `None` node and rejects a `DocumentNode`, as cmark does.
Accessors and setters expect NodeRefs belonging to the supplied Document.
`node_info` of an absent reference returns None with absent links.

The iterator is plain state and reads the current node's children on the next
call, so children appended after Enter are visible, as the frozen walk rule
requires. It emits cmark's event sequence, including no Exit for leaf kinds,
and repeats Done with NO_NODE after completion. It does not traverse beyond
its chosen root. This deliberately defers successor selection until the next
call: cmark's C iterator precomputes it, which would miss newly added children.

Consolidation walks child lists directly, without the iterator or recursion.
It copies each adjacent Text run into one buffer, makes an owned string with
the never-failing floor constructor, then unlinks the merged nodes without
removing their store slots. As in cmark, it extends the first node's end_column
to the last merged node's end_column and retains the other source coordinates.
A Text selected as root also absorbs its following Text siblings, matching
cmark's special case. Allocation failure here may trap, as the contract permits
for never-failing functions. Work is linear in visited nodes and copied bytes.

Porting references read from the cmark 0.31.2 tag:
[node.c](https://raw.githubusercontent.com/commonmark/cmark/0.31.2/src/node.c),
[node.h](https://raw.githubusercontent.com/commonmark/cmark/0.31.2/src/node.h),
[iterator.c](https://raw.githubusercontent.com/commonmark/cmark/0.31.2/src/iterator.c),
and [inlines.c](https://raw.githubusercontent.com/commonmark/cmark/0.31.2/src/inlines.c).
Brief content correction for the manager: `cmark_consolidate_text_nodes` is in
`src/iterator.c`, rather than `src/inlines.c`. This does not affect queue order
or the frozen interfaces. Licence notices remain in `commonmark/LICENSES/COPYING`.

## Checks

Run from the repository root:

```sh
python3 commonmark/src/node/checks/check.py
```

The surgery fix passed at both -O0 and -O2: npkc IR emission, opt, llc, static link against the
supplied `pin/npkrt.o`, and execution. Both runs exit 0, emit the same seven
expected lines, and have no stderr. `checks/check.log` records every command,
exit status, output, LLVM tool versions, compiler commit `3a45b7c4`, and hashes:

- npkc SHA-256: `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`
- npkrt.o SHA-256: `c8e5033ad17c70f838d567157738a6cc046af0ca3140ad92259fa71f0e747b4e`

The corrected writer checks construct raw `FF` with `buffer_putc(@buf, 255i64)`.
They verify the exact length and bytes of the saved clone (`41 00 FF 5A`)
after replacing the stored literal, the consolidated literal (`41 00 FF 42`)
after each merge pass, and the detached node's literal (`FF 42`).

The surgery checks assert true on successful calls, including reparenting and
replacement with an adjacent sibling. They check false, the root, and all five
link fields of every fixture node after each of 51 refusals. The cases cover
`NO_NODE` and out-of-range refs in either argument, self-insertion, moving an
ancestor under its descendant, invalid containment, a `DocumentNode` as the
incoming node, and a root or detached sibling or replacement target.

`checks/check_node.npk` exercises every public call: empty creation; every kind;
root establishment; store growth; all plain payload fields and all string
getters/setters; independent clones surviving replacement; byte strings with
NUL and 0xFF; wide positions; every surgery with endpoint and sibling checks;
reparenting, adjacent replacement, idempotent unlink, invalid containment,
custom-block containment and cycle rejection; a hand-written full iterator trace with Exit and Done; subtree
and leaf walks; child creation on Enter; nested text consolidation, retained
detached nodes, end_column, idempotence, a Text root, and a 1024-node text run;
and moved reference maps, normalized sub-chunk lookup, map replacement, and
lookup clones surviving replacement. Expected results are hand-written from
the frozen contract and cmark behavior, never captured from the port's output.
The check functions return normally to exercise Document and node-store drops.

An initial harness run exited 61 because its URL expectation incorrectly
assumed clean_url removes angle brackets. Part 3 specifies whitespace trimming
and unescaping only. Corrected the input to ` a&amp;b ` with the independently
specified expectation `a&b`; no dependency implementation was changed.

The existing independent seam suite still uses `drop` for the five calls and
gets `NITPICK-TYPE-042` with the amended signatures. As a regression check, I ran
Sonnet's runner on a temporary copy under `src/node/checks/`, updating the
relative imports and mechanically replacing the old calls with
`discard(raw node_…(...));`. All 12 existing groups passed at both -O0 and -O2.
The seam source migration belongs to Sonnet's queued line.

## Compiler notes

Checked `/home/outside/jobs/lab/context/known-issues.md` before implementation.
No possible compiler fault observed: no crash, optimization divergence, or
unstable output. Compiler diagnostics encountered during writing were ordinary
language rules (reserved `end`, cast precedence, and main/exit/relay restrictions)
and were corrected without a workaround or contract change.
The raw-byte correction uses the string-escape behavior documented in
`commonmark/NOTES.md`. The surgery checks passed at both optimization levels
with no new compiler finding.

## Handoff

Integrate the node signature fix with Neon's mutable `refmap_lookup` and rerun
the direct writer checks. Sol has no further unblocked queue line. This copy
has an empty, read-only `.git` directory, so no `work/commonmark` commit was
created. The implementation, writer checks, and log are in this folder.
