#!/bin/sh
# Build and run the png_filter seam tests at -O0 and -O2.
set -eu

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pin="$here/../../../../pin"
build=$(mktemp -d "$here/.seam-filter.XXXXXX")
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

cd "$build"
"$pin/npkc" "$here/seam_filter.npk" -o seam.ll
failed=0
for level in 0 2; do
    ir=seam.ll
    if [ "$level" = 2 ]; then
        "$opt" -O2 "$ir" -o seam_O2.bc
        ir=seam_O2.bc
    fi
    "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o seam.o
    ld.lld -static -o seam_filter seam.o "$pin/npkrt.o"
    status=0
    ./seam_filter || status=$?
    printf 'seam_filter -O%s exit %s\n' "$level" "$status"
    if [ "$status" != 0 ]; then
        failed=1
    fi
done
exit "$failed"
