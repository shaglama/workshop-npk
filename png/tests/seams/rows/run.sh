#!/bin/sh
# run.sh: build and run the png_rows seam suite at -O0 and -O2.
# Written by Claude Duet (Anthropic). Lives in png/tests/seams/rows/ of the
# workshop layout: the pin's checkout at <root>/pin, the parts under
# <root>/png/src/<part>/. The suite imports, relative to this folder:
#   ../../../src/common/png_common.npk   (§1)
#   ../../../src/chunks/png_chunks.npk   (§5 types: Ihdr Plte Trns IdatSrc PngHead)
#   ../../../src/rows/png_rows.npk       (§7: Pass, passes, assemble)
#   ../../../../pin/lib/nio.npk          (printing)
# If the workshop names a part file differently, change the use lines at the
# top of seam_rows.npk; nothing else depends on the names.
#
# Overrides: NPKC (the compiler), NPKRT (npkrt.o), LLVM_BIN (llc, opt, ld.lld).
# Exits 0 only when the suite builds and passes at both levels.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../../.." && pwd)
PIN="$ROOT/pin"
NPKC=${NPKC:-}
if [ -z "$NPKC" ]; then
  if [ -x "$PIN/build/npkc" ]; then NPKC="$PIN/build/npkc"; else NPKC=$(command -v npkc || true); fi
fi
NPKRT=${NPKRT:-$PIN/build/npkrt.o}
# npkc at the pin builds against LLVM 20, so its tools come first when present.
if [ -n "${LLVM_BIN:-}" ]; then PATH="$LLVM_BIN:$PATH"
elif [ -d /usr/lib/llvm-20/bin ]; then PATH=/usr/lib/llvm-20/bin:$PATH; fi
export PATH
for t in llc opt ld.lld; do
  command -v $t >/dev/null 2>&1 || { echo "run.sh: $t not found (set LLVM_BIN)"; exit 2; }
done
[ -n "$NPKC" ] && [ -x "$NPKC" ] || { echo "run.sh: npkc not found (set NPKC)"; exit 2; }
[ -f "$NPKRT" ] || { echo "run.sh: npkrt.o not found at $NPKRT (set NPKRT)"; exit 2; }

echo "date:     $(date)"
echo "compiler: $(git -C "$PIN" rev-parse HEAD 2>/dev/null || echo 'commit unknown (pin is not a git checkout)')"
echo "npkc:     $NPKC sha256 $(sha256sum "$NPKC" | cut -d' ' -f1)"
echo "llvm:     $(command -v llc), version $(llc --version | sed -n 's/.*LLVM version \(.*\)/\1/p' | head -1)"

OUT=$(mktemp -d "${TMPDIR:-/tmp}/seam_rows.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
cd "$HERE" || exit 2
if ! "$NPKC" seam_rows.npk -o "$OUT/seam.ll"; then echo "run.sh: npkc failed"; exit 2; fi

status=0
for lvl in 0 2; do
  echo "---- -O$lvl"
  if [ $lvl = 0 ]; then
    llc -O0 -filetype=obj -relocation-model=static "$OUT/seam.ll" -o "$OUT/s0.o" || { echo "llc -O0 failed"; status=2; continue; }
  else
    opt -O2 -S "$OUT/seam.ll" -o "$OUT/seam.opt.ll" &&
    llc -O2 -filetype=obj -relocation-model=static "$OUT/seam.opt.ll" -o "$OUT/s2.o" || { echo "opt/llc -O2 failed"; status=2; continue; }
  fi
  ld.lld -static -o "$OUT/seam$lvl" "$OUT/s$lvl.o" "$NPKRT" || { echo "ld.lld -O$lvl failed"; status=2; continue; }
  "$OUT/seam$lvl"
  rc=$?
  echo "-O$lvl exit $rc"
  # exit 1: some case failed; 9..99: a §1 error or a runtime trap escaped the
  # part (see the failsafe at the end of seam_rows.npk for the numbers)
  [ $rc -ne 0 ] && [ $status -eq 0 ] && status=1
done
[ $status -eq 0 ] && echo "seam rows: passed at -O0 and -O2" || echo "seam rows: NOT passed (status $status)"
exit $status

