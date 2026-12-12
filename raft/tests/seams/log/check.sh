#!/usr/bin/env bash
set -eu -o pipefail

here=$(cd "$(dirname "$0")" && pwd)
raft=$(cd "$here/../../.." && pwd)
pin="$raft/../pin"
case "${1:-}" in
    --stub) src="$raft/stub-build/src" ;;
    "") src="$raft/src" ;;
    *) echo "usage: $0 [--stub]" >&2; exit 2 ;;
esac
if [[ ! -f "$src/log/raft_log.npk" ]]; then
    echo "Missing $src/log/raft_log.npk. Use --stub for the contract build." >&2
    exit 2
fi

work=$(mktemp -d "$here/.build-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
export TMPDIR="$work"
cd "$work"
ln -s "$src" src
ln -s "$pin/lib" lib
cp "$here/log_seam.npk" .
echo "Modules: $src"
echo "Compiler commit: $(cat "$pin/COMMIT")"
sha256sum "$pin/npkc" "$pin/npkrt.o"
"$pin/npkc" log_seam.npk -o log_seam.ll

failed=0
check() {
    local expected=$1 label=$2 status=0
    shift 2
    ./log_seam "$@" || status=$?
    if [[ $status == "$expected" ]]; then
        echo "-O$level $label PASS (exit $status)"
    else
        echo "-O$level $label FAIL (exit $status, expected $expected)" >&2
        failed=1
    fi
}

for level in 0 2; do
    ir=log_seam.ll
    if [[ $level == 2 ]]; then
        opt-20 -O2 "$ir" -o opt.bc
        ir=opt.bc
    fi
    llc-20 "-O$level" -filetype=obj -relocation-model=static "$ir" -o log_seam.o
    ld.lld-20 -static -o log_seam log_seam.o "$pin/npkrt.o"
    check 0 truncate-and-replace a a a a a d3 a a d4 d1 a
    check 0 retain-and-rebase a a a a a k2 a d2 a a k1 a k3 a
    check 0 discard-and-rebase a a x a a d1 a a k2 a
    check 0 empty-ranges r
    check 0 live-ranges a a a r
    check 0 retained-ranges a a a a k2 r
    check 0 compacted-ranges a a k2 r
    check 0 installed-ranges a x r a r
    check 90 compacted-term-control a a k2 c
    check 0 payload-boundary a o r a
    check 0 failed-first-offer '!' f r a
    check 0 failed-offer-after-compaction a a a k1 '!' f r a
    check 0 payload-check-before-offer a a k1 '!' o f a
    check 91 failed-offer-tail-control a a k1 '!' F
done
exit "$failed"
