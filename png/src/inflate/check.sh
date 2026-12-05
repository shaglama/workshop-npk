#!/bin/sh
set -eu
part=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pin="$part/../../../pin"
build=$(mktemp -d "$part/.inflate-check.XXXXXX")
trap 'rm -rf -- "$build"' EXIT
trap 'exit 1' HUP INT TERM

if command -v llc-20 >/dev/null && command -v opt-20 >/dev/null; then
    llc=llc-20
    opt=opt-20
else
    llc=llc
    opt=opt
fi

printf 'Compiler commit %s\n' "$(cat "$pin/COMMIT")"
sha256sum "$pin/npkc"
# Compile the shipped module against the checkout, then against a short-read
# IDAT source. Relative imports in the production file are identical in both.
mkdir -p "$build/src/chunks" "$build/src/inflate/checks"
ln -s "$part/../bits" "$build/src/bits"
ln -s "$part/../common" "$build/src/common"
cp "$part/png_inflate.npk" "$build/src/inflate/"
cp "$part/checks/inflate_check.npk" "$build/src/inflate/checks/"
cp "$part/checks/short_reads.npk" "$build/src/chunks/png_chunks.npk"

for source in bytes stream; do
    main="$part/checks/inflate_check.npk"
    if [ "$source" = stream ]; then
        main="$build/src/inflate/checks/inflate_check.npk"
    fi
    "$pin/npkc" "$main" -o "$build/check.ll"
    for level in 0 2; do
        ir="$build/check.ll"
        if [ "$level" = 2 ]; then
            "$opt" -O2 "$ir" -o "$build/check.bc"
            ir="$build/check.bc"
        fi
        "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o "$build/check.o"
        ld.lld -static -o "$build/check" "$build/check.o" "$pin/npkrt.o"
        printf 'inflate_%s -O%s: ' "$source" "$level"
        python3 "$part/checks/cases.py" "$build" "$source"
    done
done
