#!/bin/sh
set -eu
part=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pin="$part/../../../pin"
ref="$part/../../../ref/libspng"
build=$(mktemp -d "$part/.rows-check.XXXXXX")
trap 'rm -rf -- "$build"' EXIT
trap 'exit 1' HUP INT TERM
export TMPDIR="$build"

if command -v llc-20 >/dev/null && command -v opt-20 >/dev/null; then
    llc=llc-20
    opt=opt-20
else
    llc=llc
    opt=opt
fi
printf 'Compiler commit %s\n' "$(cat "$pin/COMMIT")"
sha256sum "$pin/npkc"
"$pin/npkc" "$part/checks/rows_check.npk" -o "$build/check.ll"
for level in 0 2; do
    ir="$build/check.ll"
    if [ "$level" = 2 ]; then
        "$opt" -O2 "$ir" -o "$build/check.bc"
        ir="$build/check.bc"
    fi
    "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o "$build/check.o"
    ld.lld -static -o "$build/rows_check" "$build/check.o" "$pin/npkrt.o"
    gcc "-O$level" -Wall -Wextra -Werror -I "$ref/include" "$part/checks/reference.c" \
        "$ref/lib/libspng_static.a" -lz -lm -o "$build/reference"
    printf 'rows_check -O%s: ' "$level"
    python3 "$part/checks/cases.py" "$build"
done
