#!/bin/sh
set -eu

part_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pin_dir="$part_dir/../../../pin"
build_dir=$(mktemp -d "$part_dir/.bits-check.XXXXXX")
cleanup() {
    for artifact in bits.ll bits_O2.bc bits.o bits_check; do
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
"$pin_dir/npkc" "$part_dir/checks/bits_check.npk" -o "$build_dir/bits.ll"

for level in 0 2; do
    ir="$build_dir/bits.ll"
    if [ "$level" = 2 ]; then
        "$opt" -O2 "$ir" -o "$build_dir/bits_O2.bc"
        ir="$build_dir/bits_O2.bc"
    fi
    "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o "$build_dir/bits.o"
    ld.lld -static -o "$build_dir/bits_check" "$build_dir/bits.o" "$pin_dir/npkrt.o"
    status=0
    "$build_dir/bits_check" || status=$?
    printf 'bits_check -O%s exit %s\n' "$level" "$status"
    test "$status" = 0
done
