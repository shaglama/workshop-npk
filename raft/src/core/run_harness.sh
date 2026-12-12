#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
raft=$(cd "$here/../.." && pwd)
pin="$raft/../pin"
work=$(mktemp -d "$here/.core-tests-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$pin/lib" lib
ln -s "$pin" pin
mkdir -p raft/src/{common,store,log,core} raft/tests/seams/core
ln -s raft/src src
for part in common store log; do
    cp "$raft/src/$part/raft_$part.npk" "src/$part/"
done
cp "$here/"{raft_core.npk,core_harness.npk} src/core/
seam=raft/tests/seams/core
cp "$raft/tests/seams/core/"{check.sh,core_seam.npk} "$seam/"

# Use the amended §1 declarations in the staged copy until they land.
if rg -qF 'pub struct:SnapData = { buffer:data; };' src/common/raft_common.npk; then
    patch --batch --forward -p1 < "$here/common-contract.patch"
fi
# The checked-in suite still supplies the old SnapData and expects
# lagging peers to receive traffic on submit. Exercise the same traces
# with the amended inputs and wait for the heartbeat in those assertions.
if rg -qF 'SnapData{ data:' "$seam/core_seam.npk"; then
    patch --batch --forward -p1 < "$here/seam-contract.patch"
fi

echo "Compiler commit $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" src/core/core_harness.npk -o harness.ll
cases=(m s e v q p r a f h o i n U W V R D)
labels=(
    static-membership single-voter election-votes vote-retry quorum partial-pop
    matched-prefix-response as-of-snapshot terminal-floor snapshot-floor-ack oversize-higher-term
    install-before-commit nonvoters
    install-unknown install-proven-overwrites leader-stickiness submit-replication snapshot-data-point
)
failed=0
for level in 0 2; do
    ir=harness.ll
    if [[ $level == 2 ]]; then
        opt-20 -O2 "$ir" -o harness.bc
        ir=harness.bc
    fi
    llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o harness.o
    ld.lld-20 -static -o harness harness.o "$pin/npkrt.o"
    for i in "${!cases[@]}"; do
        status=0
        ./harness "${cases[$i]}" || status=$?
        if [[ $status == 0 ]]; then
            echo "-O$level ${labels[$i]} PASS"
        else
            echo "-O$level ${labels[$i]} FAIL (exit $status)" >&2
            failed=1
        fi
    done
done

bash "$seam/check.sh" --mutants || failed=1
exit "$failed"
