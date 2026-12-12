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
ln -s "$raft/src" src

echo "Compiler commit $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" src/core/core_harness.npk -o harness.ll
cases=(m s e v q p r a f h o i n)
labels=(
    static-membership single-voter election-votes vote-retry quorum partial-pop
    matched-prefix-response as-of-snapshot terminal-floor snapshot-floor-ack oversize-higher-term
    install-before-commit nonvoters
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

# The independent runner writes beside its source. Run its original code and
# assertions from a staged copy so all generated files stay in this part.
seam=raft/tests/seams/core
mkdir -p "$seam"
ln -s "$pin" pin
ln -s "$raft/src" raft/src
cp "$raft/tests/seams/core/"{check.sh,core_seam.npk} "$seam/"
bash "$seam/check.sh" || failed=1
exit "$failed"
