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

# Stage the §1 commit-mark amendment when using the pre-amendment common.
if rg -qF '    List<int64>:overwritten;' src/common/raft_common.npk; then
    patch --batch --forward -p1 < "$here/common-contract.patch"
fi
# The independent seam suite in this checkout still reads the old effects.
if rg -qF 'overwritten: raw list_init::<int64>' "$seam/core_seam.npk"; then
    patch --batch --forward -p1 < "$here/seam-commit-marks.patch"
fi
echo "Compiler commit $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" src/core/core_harness.npk -o harness.ll
cases=(m s e v q p r a f h o i n U W V g l R D S F K)
labels=(
    static-membership single-voter election-votes vote-retry quorum partial-pop
    matched-prefix-response as-of-snapshot terminal-floor snapshot-floor-ack oversize-higher-term
    install-before-commit nonvoters
    install-unknown install-proven-overwrites leader-stickiness
    vote-from-known-leader vote-steps-down-leader submit-replication snapshot-data-point
    snapshot-size-boundary figure-8 snapshot-keep-commit-marks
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
