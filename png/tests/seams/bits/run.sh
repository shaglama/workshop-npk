#!/bin/sh
# Builds and runs the png_bits seam tests at -O0 and -O2.
set -eu

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pin_dir="$here/../../../../pin"
build_dir=$(mktemp -d "$here/.seam-bits.XXXXXX")
cleanup() {
    for artifact in seam.ll seam_O2.bc seam.o seam_bits; do
        if [ -f "$build_dir/$artifact" ]; then
            rm -- "$build_dir/$artifact"
        fi
    done
    rmdir -- "$build_dir"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

if command -v llc-20 >/dev/null && command -v opt-20 >/dev/null; then
    llc=llc-20
    opt=opt-20
else
    llc=llc
    opt=opt
fi

printf 'Compiler commit %s\n' "$(cat "$pin_dir/COMMIT")"
printf 'npkc SHA-256 %s\n' "$(sha256sum "$pin_dir/npkc" | cut -d ' ' -f 1)"
"$pin_dir/npkc" "$here/seam_bits.npk" -o "$build_dir/seam.ll"

for level in 0 2; do
    ir="$build_dir/seam.ll"
    if [ "$level" = 2 ]; then
        "$opt" -O2 "$ir" -o "$build_dir/seam_O2.bc"
        ir="$build_dir/seam_O2.bc"
    fi
    "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o "$build_dir/seam.o"
    ld.lld -static -o "$build_dir/seam_bits" "$build_dir/seam.o" "$pin_dir/npkrt.o"
    status=0
    "$build_dir/seam_bits" || status=$?
    printf 'seam_bits -O%s exit %s\n' "$level" "$status"
    test "$status" = 0
done
