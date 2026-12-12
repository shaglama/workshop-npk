#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
raft=$(cd "$here/../.." && pwd)
pin="$raft/../pin"
work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$pin/lib" lib
mkdir node core common
for part in store log; do ln -s "$raft/src/$part" "$part"; done
# Stage the §1 commit-mark amendment when using the pre-amendment common.
cp "$raft/src/common/raft_common.npk" common/
if rg -qF '    List<int64>:overwritten;' common/raft_common.npk; then
    patch --batch --forward -p3 < "$raft/src/core/common-contract.patch"
fi
cp "$here/raft_node.npk" node/
core="$raft/src/core/raft_core.npk"
cp "$core" core/
echo "Core $core"
echo "Compiler $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" node/raft_node.npk -o node.ll
cp "$here/node_harness.npk" node/
build() {
    "$pin/npkc" node/node_harness.npk -o harness.ll
    opt-20 -O2 harness.ll -o harness.bc
    for level in 0 2; do
        ir=harness.ll
        if [[ $level == 2 ]]; then ir=harness.bc; fi
        llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o harness.o
        ld.lld-20 -static -o "node$level" harness.o "$pin/npkrt.o"
    done
}
failed=0
check() {
    local key=$1 label=$2 expected=${3:-0} level status
    for level in 0 2; do
        status=0
        timeout 12 "./node$level" "$key" || status=$?
        if [[ $status == "$expected" ]]; then
            echo "-O$level $label PASS (exit $status)"
        else
            echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
            failed=1
        fi
    done
}
build
check d close-mailbox
check c crash
check r restart
check C restore-control 90
check t teardown
check a overwrite-and-commit
check b truncated-entry-commits
check v reply-scope-ends-before-repair
check u reused-index
check j snapshot-proved-replacement
check J snapshot-detached-ticket
check l oversize-submit
echo "Scripted effect fixture"
cp "$here/fixture/raft_core.npk" core/
build
check o outcomes
check f failed-write
check m self-removal
check s snapshots
check x failed-snapshot
check e fatal-handler-error 202
check p backpressure
exit "$failed"
