#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
raft=$(cd "$here/../../.." && pwd)
pin="$raft/../pin"
case "${1:-}" in
    "") source="$raft/src" ;;
    --stub) source="$raft/stub-build/src" ;;
    *) echo "usage: $0 [--stub]" >&2; exit 2 ;;
esac

work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$pin/lib" lib
if [[ ${1:-} == --stub ]]; then
    # The stub common predates the Malformed error in the §1 census.
    cp -R "$source" src
    printf '\npub error:Malformed;\n' >> src/common/raft_common.npk
else
    ln -s "$source" src
fi
cp "$here/node_seam.npk" .
echo "Modules $source"
echo "Compiler commit $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" node_seam.npk -o node_seam.ll

mode=${1:-}
failed=0
run_case() {
    local key=$1 label=$2 expected=$3 stub_gap=${4:-} status=0
    timeout 15s ./node_seam "$key" || status=$?
    if [[ $status == "$expected" ]]; then
        echo "-O$level $label PASS (exit $status)"
    elif [[ $mode == --stub && $status == "$stub_gap" ]]; then
        echo "-O$level $label STUB GAP (exit $status, contract requires $expected)"
    else
        echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
        failed=1
    fi
}

for level in 0 2; do
    ir=node_seam.ll
    if [[ $level == 2 ]]; then
        opt-20 -O2 "$ir" -o node_seam.bc
        ir=node_seam.bc
    fi
    llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o node_seam.o
    ld.lld-20 -static -o node_seam node_seam.o "$pin/npkrt.o"
    run_case s shutdown 0
    run_case z mailbox-close 0 103
    run_case c direct-crash 0
    run_case C up-generation-control 90
    if [[ $source == "$raft/src" ]]; then
        run_case g guard-and-peer-backpressure 0
        run_case r durable-restart 0
        run_case f failed-write-restart 0
        run_case l oversize-continues 0
        run_case o oversize-submit 0
        run_case p submit-outcomes 0
    fi
done
exit "$failed"
