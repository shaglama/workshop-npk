#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
pin="$root/pin"
work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
mkdir net
ln -s "$root/raft/src/common" common
ln -s "$pin/lib" lib
cp "$here/raft_net.npk" "$here/net_harness.npk" net/

echo "Compiler $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" net/raft_net.npk -o net.ll
"$pin/npkc" net/net_harness.npk -o harness.ll
opt-20 -O2 harness.ll -o harness.bc
failed=0
for level in 0 2; do
    ir=harness.ll
    if [[ $level == 2 ]]; then ir=harness.bc; fi
    llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o harness.o
    ld.lld-20 -static -o "net$level" harness.o "$pin/npkrt.o"

    while read -r key expected label; do
        status=0
        timeout 20 "./net$level" "$key" || status=$?
        if [[ $status == "$expected" ]]; then
            echo "-O$level $label PASS (exit $status)"
        else
            echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
            failed=1
        fi
    done <<'CASES'
s 0 sorted-seeded
S 0 sorted-seeded-interleaved
r 0 shuffled-seeded
R 0 shuffled-seeded-interleaved
p 0 one-way-partition
d 0 drop-peer-and-skip-broadcast
q 0 partially-full-mailbox
f 0 full-mailbox-and-tick-retry
e 0 all-six-encoded-sizes
b 0 near-limit-snapshot-and-batch
c 0 closed-destination-and-inbox-drain
u 0 fault-update-and-link-isolation
C 90 planted-order-control
CASES
done
exit "$failed"
