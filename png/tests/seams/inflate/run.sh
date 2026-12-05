#!/bin/sh
# Builds and runs the png_inflate seam tests at -O0 and -O2.
set -eu

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
png="$here/../../.."
pin="$png/../pin"
build=$(mktemp -d "$here/.seam-inflate.XXXXXX")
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
printf 'npkc SHA-256 %s\n' "$(sha256sum "$pin/npkc" | cut -d ' ' -f 1)"

# Preserve relative module imports while substituting just the IDAT source.
mkdir -p "$build/src/chunks" "$build/src/inflate" "$build/tests/seams/inflate"
ln -s "$png/src/common" "$build/src/common"
ln -s "$png/src/bits" "$build/src/bits"
cp "$png/src/inflate/png_inflate.npk" "$build/src/inflate/"
cp "$here/idat_stub.npk" "$build/src/chunks/png_chunks.npk"
cp "$here/seam_inflate.npk" "$build/tests/seams/inflate/"

"$pin/npkc" "$build/tests/seams/inflate/seam_inflate.npk" -o "$build/seam.ll"
failed=0
for level in 0 2; do
    ir="$build/seam.ll"
    if [ "$level" = 2 ]; then
        "$opt" -O2 "$ir" -o "$build/seam.bc"
        ir="$build/seam.bc"
    fi
    "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o "$build/seam.o"
    ld.lld -static -o "$build/seam_inflate" "$build/seam.o" "$pin/npkrt.o"
    python3 "$here/cases.py" "$build/seam_inflate" "-O$level" || failed=1
done
exit "$failed"
