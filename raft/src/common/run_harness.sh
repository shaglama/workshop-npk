#!/bin/sh
# The common part's harness runner: builds common_harness
# against raft_common at the pin in ./pin (relative to the
# workshop tree root) and runs every scenario at -O0 and -O2.
# Scenarios v b m n l r must exit 0; the control c must exit 90.
# Usage: sh run_harness.sh [workdir]   (default: a temp dir)
set -u
HERE=$(dirname "$0")
PIN=${PIN:-$(cd "$HERE/../../../pin" && pwd)}
WORK=${1:-$(mktemp -d)}
mkdir -p "$WORK"
cp "$HERE/raft_common.npk" "$HERE/common_harness.npk" "$WORK/"
cd "$WORK" || exit 1
echo "workdir: $WORK"
echo "pin: $PIN"
sha256sum "$PIN/npkc" "$PIN/npkrt.o"
if ! "$PIN/npkc" common_harness.npk -o harness.ll > harness.npkc.log 2>&1; then
    echo "npkc REFUSED"; cat harness.npkc.log; exit 1
fi
echo "npkc OK"
fail=0
for level in 0 2; do
    if [ "$level" = 2 ]; then
        opt -O2 harness.ll -o harness_O2.ll
        llc -O2 -filetype=obj -relocation-model=static harness_O2.ll -o harness.o
    else
        llc -O0 -filetype=obj -relocation-model=static harness.ll -o harness.o
    fi
    ld.lld -static -o "harness_O$level" harness.o "$PIN/npkrt.o"
    for s in v b m n l r; do
        timeout 30 "./harness_O$level" "$s" > /dev/null 2>&1
        rc=$?
        if [ $rc -ne 0 ]; then echo "FAIL -O$level scenario $s: exit $rc"; fail=1
        else echo "pass -O$level scenario $s"; fi
    done
    timeout 30 "./harness_O$level" c > /dev/null 2>&1
    rc=$?
    if [ $rc -ne 90 ]; then echo "FAIL -O$level control c: exit $rc (wanted 90)"; fail=1
    else echo "pass -O$level control c (exit 90)"; fi
done
if [ $fail -eq 0 ]; then echo "HARNESS: ALL PASS"; else echo "HARNESS: FAILURES"; fi
exit $fail
