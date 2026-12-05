#!/bin/sh
set -eu
part=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
root=$(CDPATH='' cd -- "$part/../../.." && pwd)
pin="$root/pin"
ref="$root/ref/libspng"
build=$(mktemp -d "$part/.driver-check.XXXXXX")
trap 'rm -rf -- "$build"' EXIT
trap 'exit 1' HUP INT TERM

if command -v llc-20 >/dev/null && command -v opt-20 >/dev/null; then
    llc=llc-20
    opt=opt-20
else
    llc=llc
    opt=opt
fi

case ${1:-} in
    '')
        mkdir -p "$build/src/driver" "$build/src/rows"
        for dependency in common chunks inflate bits; do
            ln -s "$part/../$dependency" "$build/src/$dependency"
        done
        cp "$part/png_driver.npk" "$build/src/driver/"
        cp -R "$part/checks" "$build/src/driver/"
        cp "$part/checks/rows_probe.npk" "$build/src/rows/png_rows.npk"
        main="$build/src/driver/checks/driver_check.npk"
        implementation=rows-probe
        ;;
    --integrated)
        main="$part/checks/driver_check.npk"
        implementation=integrated
        ;;
    *)
        echo "Usage: $0 [--integrated]" >&2
        exit 2
        ;;
esac

printf 'Compiler commit %s\n' "$(cat "$pin/COMMIT")"
sha256sum "$pin/npkc"
"$pin/npkc" "$main" -o "$build/check.ll"
for level in 0 2; do
    ir="$build/check.ll"
    if [ "$level" = 2 ]; then
        "$opt" -O2 "$ir" -o "$build/check.bc"
        ir="$build/check.bc"
    fi
    "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o "$build/check.o"
    ld.lld -static -o "$build/check" "$build/check.o" "$pin/npkrt.o"
    gcc "-O$level" -Wall -Wextra -Werror -I "$ref/include" "$part/checks/reference.c" \
        "$ref/lib/libspng_static.a" -lz -lm -o "$build/reference"
    printf 'driver_check (%s) -O%s: ' "$implementation" "$level"
    python3 "$part/checks/cases.py" "$build"
done
