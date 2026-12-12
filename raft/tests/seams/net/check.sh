#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
raft=$(cd "$here/../../.." && pwd)
pin="$raft/../pin"
work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$pin/lib" lib
ln -s "$raft/src" src
cp "$here/net_seam.npk" .
echo "Compiler commit $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" net_seam.npk -o net_seam.ll

failed=0
run_case() {
    local key=$1 label=$2 expected=${3:-0} status=0
    timeout 15s ./net_seam "$key" > "$level-$key" || status=$?
    if [[ $status == "$expected" ]]; then
        echo "-O$level $label PASS (exit $status)"
    else
        echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
        failed=1
    fi
}

for level in 0 2; do
    ir=net_seam.ll
    if [[ $level == 2 ]]; then
        opt-20 -O2 "$ir" -o net_seam.bc
        ir=net_seam.bc
    fi
    llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o net_seam.o
    ld.lld-20 -static -o net_seam net_seam.o "$pin/npkrt.o"
    run_case w window
    run_case C window-control 90
    run_case a mixed-draws
    run_case b mixed-draws-regrouped
    run_case c mixed-draws-second-seed
    run_case q quota-three-free
    run_case z quota-zero-free
    run_case p one-way-partition
    run_case d drop-peer
    run_case s encoded-sizes
    run_case e oldest-first-per-direction
    run_case n snapshot-plus-batch
    run_case h shuffle
    run_case g shuffle-regrouped
    run_case j shuffle-second-seed
    run_case x shuffle-after-loss
    if ! cmp -s "$level-h" "$level-g" || cmp -s "$level-h" "$level-j" ||
       cmp -s "$level-h" "$level-x"; then
        echo "-O$level shuffle replay or stream sensitivity FAIL" >&2
        failed=1
    else
        echo "-O$level shuffle replay and stream sensitivity PASS"
    fi
done
for key in h g j x; do
    if ! cmp "0-$key" "2-$key"; then
        echo "Shuffle trace $key differs between levels" >&2
        failed=1
    fi
done
exit "$failed"
