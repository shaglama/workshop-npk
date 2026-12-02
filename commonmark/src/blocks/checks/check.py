#!/usr/bin/env python3
"""Build the block-tree dumper with the pin and compare both executables."""
import difflib
import hashlib
from pathlib import Path
import shlex
import subprocess
import tempfile

from cases import CASES

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
SOURCE = (HERE / "check_blocks.npk").relative_to(ROOT)


def main():
    log = ["cm_blocks writer checks, Astra (OpenAI)", "Compiler commit 3a45b7c4"]
    for path in ("pin/npkc", "pin/npkrt.o"):
        log.append(f"{path} sha256 {hashlib.sha256((ROOT / path).read_bytes()).hexdigest()}")

    def build(*args):
        log.append("$ " + shlex.join(map(str, args)))
        proc = subprocess.run(args, cwd=ROOT, capture_output=True, text=True, timeout=120)
        log.extend(filter(None, [proc.stdout.rstrip(), proc.stderr.rstrip()]))
        proc.check_returncode()

    failed = False
    try:
        with tempfile.TemporaryDirectory(prefix="build-", dir=HERE) as temp:
            work = Path(temp).relative_to(ROOT)
            for tool in ("opt-20", "llc-20", "ld.lld-20"):
                build(tool, "--version")
            ir = work / "blocks.ll"
            build("pin/npkc", SOURCE, "-o", ir)
            for level in ("-O0", "-O2"):
                bc, obj, exe = (work / ("blocks" + ext) for ext in (".bc", ".o", level))
                build("opt-20", level, ir, "-o", bc)
                build("llc-20", level, "-filetype=obj", "-relocation-model=static", bc, "-o", obj)
                build("ld.lld-20", "-static", obj, "pin/npkrt.o", "-o", exe)
                passed = total = 0
                for name, source, expected, validate in CASES:
                    modes = ("whole", "lines", "mixed", "bytes")
                    if name.startswith("budget-"):
                        modes = ("whole", "lines")
                    for mode in modes:
                        cmd = [str(exe), mode] + (["validate"] if validate else [])
                        log.append("$ " + shlex.join(cmd) + f" < fixture({name})")
                        result = subprocess.run(cmd, cwd=ROOT, input=source, capture_output=True, timeout=30)
                        total += 1
                        if result.returncode or result.stderr or result.stdout != expected:
                            failed = True
                            log.append(f"FAIL {name} {mode} exit {result.returncode} stderr {result.stderr!r}")
                            log.extend(difflib.unified_diff(expected.decode().splitlines(),
                                                            result.stdout.decode(errors="replace").splitlines(),
                                                            fromfile="expected", tofile="dump", lineterm=""))
                        else:
                            passed += 1
                            if mode == "whole":
                                log.append("exit 0, stderr empty, stdout:")
                                log.append(result.stdout.decode().rstrip("\n"))
                            else:
                                log.append("exit 0, stderr empty, stdout matches whole-feed expectation")
                log.append(f"{level} {passed}/{total} tree and lookup dumps match")
    finally:
        output = "\n".join(log) + "\n"
        (HERE / "check.log").write_text(output)
        print(output, end="")
    return int(failed)


if __name__ == "__main__":
    raise SystemExit(main())
