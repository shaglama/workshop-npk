#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
raft=$(cd "$here/../../.." && pwd)
pin="$raft/../pin"
case "${1:-}" in
    "") core="$raft/src/core" ;;
    --stub|--strict-stub) core="$raft/stub-build/src/core" ;;
    *) echo "usage: $0 [--stub|--strict-stub]" >&2; exit 2 ;;
esac
if [[ ! -f "$core/raft_core.npk" ]]; then
    echo "Missing $core/raft_core.npk. Use --stub for the declaration build." >&2
    exit 2
fi

work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$pin/lib" lib
mkdir -p src/core
cp "$core/raft_core.npk" src/core/
for part in common store log; do
    ln -s "$raft/src/$part" "src/$part"
done
cp "$here/core_seam.npk" .
echo "Core $core, dependencies $raft/src"
echo "Compiler commit $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" core_seam.npk -o core_seam.ll

mode=${1:-}
failed=0
check_trace() {
    local key=$1 label=$2 gap=${3:-0} expected=0 status=0
    if [[ $key == C ]]; then expected=90; fi
    ./core_seam "$key" || status=$?
    if [[ $status == "$expected" ]]; then
        echo "-O$level $label PASS (exit $status)"
    elif [[ $mode == --stub && $gap != 0 && $status == "$gap" ]]; then
        echo "-O$level $label STUB GAP (exit $status, contract requires 0)"
    else
        echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
        failed=1
    fi
}

for level in 0 2; do
    ir=core_seam.ll
    if [[ $level == 2 ]]; then
        opt-20 -O2 "$ir" -o opt.bc
        ir=opt.bc
    fi
    llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o core_seam.o
    ld.lld-20 -static -o core_seam core_seam.o "$pin/npkrt.o"
    check_trace b bootstrap
    check_trace r redirect
    check_trace f compacted-restart
    check_trace C compacted-restart-control
    check_trace e campaign 4
    check_trace v vote-freshness 1
    check_trace V higher-vote-response 1
    check_trace A higher-append-response 1
    check_trace I higher-install-response 1
    check_trace w failed-self-vote 1
    check_trace s short-batch 1
    check_trace p below-floor 1
    check_trace a replicate 1
    check_trace m bootstrap-replay 1
    check_trace M snapshot-replay 1
    check_trace t truncate-demotion 1
    check_trace d illegal-changes 1
    check_trace j join 1
    check_trace l self-removal 1
    check_trace k take-while-commit-advances 1
    check_trace o oversize-take 1
    check_trace u superseded-take 1
    check_trace i retain-and-replay 1
    check_trace x discard-conflict 1
    check_trace h install-past-tail 1
    check_trace z behind-last-applied 1
    check_trace y tick-retry 2
    check_trace Y submit-retry 1
    check_trace R resume-installed 1
    check_trace S resume-stale 1
    check_trace P resume-append-progress 1
    check_trace L leader-compacts 1
    check_trace F failed-install 1
    check_trace E failed-offer 1
    check_trace B batch-count 1
    check_trace D install-size 1
    check_trace O submit-size 1
    check_trace T truncated-entry 1
    check_trace g prior-term-gate 1
    check_trace n nonvoting-while-busy 1
    check_trace q no-snapshot-progress
    check_trace H effect-readers
done
exit "$failed"
