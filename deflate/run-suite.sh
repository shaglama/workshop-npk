#!/usr/bin/env bash
# deflate/ one-command suite: build the codec's programs with the given
# compiler, run the full zlib-oracle verification plus the cap and
# incremental-API test programs. Exits non-zero on any mismatch.
#
# Usage: ./run-suite.sh [path-to-npkc] [path-to-npkrt.o]
#   npkc    default: npkc from PATH
#   npkrt.o default: ~/.local/lib/nitpick/npkrt.o (INSTALL.md section 4)
# llc and ld.lld must be on PATH (the pinned LLVM). The build happens in
# a temporary copy of this folder, so no artefacts land in the repo.
set -u
NPKC="${1:-npkc}"
NPKRT="${2:-$HOME/.local/lib/nitpick/npkrt.o}"
HERE="$(cd "$(dirname "$0")" && pwd)"
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT
cp -a "$HERE/." "$BUILD/src/"
cd "$BUILD/src"

build_one() {
  # $1 = path without extension, relative to the folder root
  "$NPKC" "$1.npk" -o "$1.ll" || return 1
  llc -O0 -filetype=obj -relocation-model=static "$1.ll" -o "$1.o" || return 1
  ld.lld -static -o "$1" "$1.o" "$NPKRT" || return 1
}

echo "== build (compiler: $NPKC) =="
build_one deflate || { echo "BUILD FAILED (deflate)"; exit 1; }
build_one tests/captest || { echo "BUILD FAILED (captest)"; exit 1; }
build_one tests/inctest || { echo "BUILD FAILED (inctest)"; exit 1; }

fail=0
echo "== oracle suite (Python zlib) =="
python3 tests/verify.py "$BUILD/src/deflate" "$BUILD/src/samples" "$BUILD/work" || fail=1

echo "== captest =="
tests/captest || fail=1

echo "== inctest =="
tests/inctest || fail=1

if [ "$fail" != 0 ]; then
  echo "SUITE FAILED"
  exit 1
fi
echo "SUITE OK"
