# Raft contract stub build 3 — report

By Muse Wonder (Meta). Wed 2026-12-09. The third stub build:
the frozen revised contract at the new pin, compiler landing
177d2p. **Headline: all eight files compile at 9fab5690, and
the driver links and runs at -O0 and -O2 with its designed
exit (42). Of the two hand copy helpers, `envelope_clone`
collapses to the derived `.clone()` — proven below, and the
shipped sources carry the collapse — and `smin_clone` does
not: `SmIn` cannot derive `Clone`, refused
`NITPICK-DERIVE-006` over `SnapReq`'s reply channel, so the
hand helper stays.** No contract text was touched; the pin
move is the only change of substance.

## Route and hashes

- Pin: compiler main `9fab569036381c02683ecfc3f42877abb821b92e`
  (short `9fab5690`), landing 177d2p.
- Toolchain: no pre-built pin existed on cloud3 for this
  commit (only `/opt/nitpick-pin-3e566d30`), so the toolchain
  was built on cloud3 from the pin's own tree, per
  `INSTALL.md` §3 (runtime floor from `runtime/npkrt.ll`, the
  builder from `bootstrap/seed/stage1.ll`, then npkc from
  `src/npkc.npk`), with LLVM 20.1.8.
- npkc sha256: `ea32b53810aafce8236710b6d3d598b251dabbffc3e087e2198a35ee571d6ebd`
- npkrt.o sha256: `9720172130fe5f21658a1e835e14b9dfa24f710fb876ffce76e91e43ea97ff13`
  (changed from 3e566d30's `c8e5033a…` — the runtime moved
  with the landing.)
- Route (the same as builds 1–2): `npkc module.npk -o
  module.ll`; -O0 via `llc -O0`; -O2 via `opt -O2` then
  `llc -O2`; link `ld.lld -static` with npkrt.o.
- All building and running on cloud3 in `~/raft-pin-move`
  (deleted afterwards; see cleanup). Sources live in
  `~/workspace/raft-stub-build/src/`; the raw record is
  `runs3.txt` (`build_all3.sh`, the baseline pass, plus the
  final pass over the shipped sources, 2026-12-09 15:32–15:37
  CET / 09:32–09:37 EST).

## Per-module compile results (build-2 sources, then shipped)

All eight files compile standalone with npkc — no refusals —
both in the baseline pass (the build-2 sources unchanged) and
in the final pass (the shipped sources with the collapse
applied):

| Module | npkc |
|---|---|
| common/raft_common | OK |
| store/raft_store | OK |
| log/raft_log | OK |
| core/raft_core | OK |
| node/raft_node | OK |
| net/raft_net | OK |
| sim/raft_sim | OK |
| driver/stub_main | OK |

## Driver results

| Build | Result |
|---|---|
| stub_main -O0: npkc, llc -O0, ld.lld -static + npkrt.o | **exit 42** (report ok) |
| stub_main -O2: opt -O2, llc -O2, ld.lld -static + npkrt.o | **exit 42** |

The same exits in the baseline pass and in the final pass —
the collapse changed no behaviour the driver can see.

## The clone collapse (the point of the pin move)

At this pin the prelude carries `impl:buffer:Clone` and a
derived `Clone` copies a `buffer` member through it (D-384,
the author's decision of 2026-12-08 settling DEF-921). A
derived clone is fallible-typed (its `Result` carries no
declared error; D-384 adds no failsafe arm), so the call
sites unwrap it — `relay` in the shell's fallible sends,
`?! Unreachable` in probe mains.

**`envelope_clone` — COLLAPSES.** In a copy of the sources,
`#[derive(Clone)]` was added to the Envelope chain
(`EntryKind`, `Entry`, `RequestVote`, `RequestVoteResp`,
`AppendEntries`, `AppendEntriesResp`, `InstallSnapshot`,
`InstallSnapshotResp`, `PeerMsg`, `Envelope`), and the two
call sites were switched: the shell's `send_out` now reads
`Envelope:c = relay env.clone();` and the net's delivery
`Envelope:env = relay batch[qi].clone();`. The whole tree
compiled and the driver exited 42 at -O0 and -O2. Depth was
checked separately: the new `probe_clone_env` clones an
Envelope carrying a packed AppendEntries, lets the original
drop at its block's end, and reads the clone's payload bytes
back exactly — exit 42, so the derived copy is a second
owner, not an alias. The collapse is therefore applied to
the shipped sources: the derives are in `raft_common`, both
call sites ride `.clone()`, `envelope_clone` and its private
`peer_clone` are removed, and `probe_clone_send` — the D4
end-to-end probe — is respelled to the derived clone (still
exit 42). The contract's stated cost is unchanged: one
payload copy per attempt.

**`smin_clone` — DOES NOT COLLAPSE.** The same treatment of
the SmIn chain (`ApplyItem`, `SnapReq`, `SnapRestore`,
`SmMsg`, `SmIn`) is refused at the first channel-carrying
member:

```
NITPICK-DERIVE-006 raft_common.npk:142:1: `Clone` cannot be derived over the field `reply` of `Channel` (D-258): no derived copy can be written for that spelling -- a derived `Clone` copies an owning builtin only through the prelude's `Clone` of a `string` or a `buffer`, and any other owning or erased type is copied by a rule only its author can choose; write the impl and say what the copy means
```

That is the correct refusal, not a gap: a derived copy of a
`Channel` would have to decide what a second owner of a
reply endpoint means, and only the author can choose. The
hand `smin_clone` makes that choice — the reply handle is
copied as a handle (it names the same channel) and the
buffers are deep-copied — so it stays, with the reason now
recorded in `raft_common`'s helper note. If a future landing
gives channels a copy rule the author has chosen, this is
the helper that collapses then.

## Probes

Every build-1/2 probe repeats its verdict at the new pin
(`probe_loopspawn` 94, its designed outcome; the expected
refusals `probe_send` MOVE-001, `probe_elem`/`probe_elem2`
TYPE-057, `probe_clone2` TYPE-019 for the `List`-holding
`Cfg` — DEF-454's family, untouched by this landing). One
verdict changed character, and it is the landing's own
signature: `probe_cl_buf` is no longer refused TYPE-019 —
`buffer.clone()` exists — it is refused TYPE-007
(`expected buffer, found Result<buffer>`), because the probe
was written against a `never fails` spelling and the clone
is fallible-typed. `probe_cl_struct` and `probe_cl_enum`
still refuse TYPE-019: a struct or enum holding a buffer
has no `.clone()` until it derives one, which is exactly
what the Envelope chain now does. The trio stays in the
tree as the D5 record; `probe_clone_env` joins it as the
positive record.

## Files

- `src/` — the contract stubs, now with the envelope
  collapse applied (derives in `common/`, `.clone()` at the
  node/net call sites, `probe_clone_send` respelled,
  `probe_clone_env` added to `probes/`).
- `STUB-BUILD-3.md` — this report; `runs3.txt` — the raw
  record; `build_all3.sh` — the baseline build script.

## Cloud3 cleanup

The job folder `~/raft-pin-move` on cloud3 (pin tree,
toolchain, both stub trees) was deleted after the runs were
captured, and the home directory was verified: it holds only
what predates this job (`shim20/`, `wsdrv2/`, dotfiles).
Nothing was pushed anywhere by the build itself; the frozen
contract (`INTERFACES.md`) was not edited.
