#!/bin/sh
set -eu

part_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pin_dir="$part_dir/../../../pin"
build_dir=$(mktemp -d "$part_dir/.filter-check.XXXXXX")
cleanup() {
    for artifact in filter.ll filter_O2.bc filter.o filter_check; do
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
"$pin_dir/npkc" "$part_dir/checks/filter_check.npk" -o "$build_dir/filter.ll"

for level in 0 2; do
    ir="$build_dir/filter.ll"
    if [ "$level" = 2 ]; then
        "$opt" -O2 "$ir" -o "$build_dir/filter_O2.bc"
        ir="$build_dir/filter_O2.bc"
    fi
    "$llc" "-O$level" -filetype=obj -relocation-model=static "$ir" -o "$build_dir/filter.o"
    ld.lld -static -o "$build_dir/filter_check" "$build_dir/filter.o" "$pin_dir/npkrt.o"
    status=0
    "$build_dir/filter_check" || status=$?
    printf 'filter_check -O%s exit %s\n' "$level" "$status"
    test "$status" = 0
done
