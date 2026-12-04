#!/bin/sh
# Builds the contract stubs at the pin and runs the stub driver
# at -O0 and -O2. Usage: build.sh <pin-dir> (holds npkc, npkrt.o)
# The stub decode fails BadSignature by design; each run must
# exit 11 through stub_main's failsafe.
set -e
PIN=$1
cd "$(dirname "$0")"
printf 'pin: npkc sha256: %s\n' "$(sha256sum "$PIN/npkc" | awk '{print $1}')"
"$PIN/npkc" stub_main.npk -o stub_main.ll
llc -O0 -filetype=obj -relocation-model=static stub_main.ll -o stub_main.o
ld.lld -static -o stub_main stub_main.o "$PIN/npkrt.o"
opt -O2 stub_main.ll -o stub_main_O2.ll
llc -O2 -filetype=obj -relocation-model=static stub_main_O2.ll -o stub_main_O2.o
ld.lld -static -o stub_main_O2 stub_main_O2.o "$PIN/npkrt.o"
set +e
./stub_main
echo "stub_main -O0 exit: $?"
./stub_main_O2
echo "stub_main -O2 exit: $?"
