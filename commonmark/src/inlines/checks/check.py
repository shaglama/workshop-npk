#!/usr/bin/env python3
"""Build and run cm_inlines writer checks at -O0 and -O2 with the supplied pin.

Uses LLVM 20 tools (opt-20, llc-20, ld.lld-20), verifies every spec-derived case
and programmatic self-check at both -O0 and -O2, cleans temporary build files,
and writes check.log in this folder.
"""
import difflib
import hashlib
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
from cases import CASES, encode_batch  # noqa: E402

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
SOURCE = (HERE / "check_inlines.npk").relative_to(ROOT)


def parse_batch_output(stdout_text: str):
    lines = stdout_text.splitlines(keepends=True)
    results = {}
    i = 0
    self_ok = False
    while i < len(lines):
        line = lines[i]
        if line == "SELF_CHECKS PASS\n":
            self_ok = True
            i += 1
            continue
        if not line.startswith("CASE "):
            raise ValueError(f"unexpected output line at {i}: {line!r}")
        name = line[5:].rstrip("\n")
        i += 1
        body = []
        while i < len(lines) and lines[i] != "END\n":
            body.append(lines[i])
            i += 1
        if i >= len(lines):
            raise ValueError(f"unterminated CASE block for {name}")
        i += 1
        results[name] = "".join(body)
    return results, self_ok


def main() -> int:
    log = [
        "# Check log — Part 8: `inlines` (module `cm_inlines`)",
        "",
        "Writer: Carbon (Google)",
        "Compiler commit: 3a45b7c4",
    ]
    for rel in ("pin/npkc", "pin/npkrt.o"):
        digest = hashlib.sha256((ROOT / rel).read_bytes()).hexdigest()
        log.append(f"{rel} sha256: {digest}")

    batch_bytes = encode_batch()
    batch_hash = hashlib.sha256(batch_bytes).hexdigest()
    log.append(f"encoded fixture batch ({len(CASES)} cases, {len(batch_bytes)} bytes) sha256: {batch_hash}")
    log.append("")

    def run_cmd(*args):
        cmd_str = shlex.join(map(str, args))
        log.append("$ " + cmd_str)
        proc = subprocess.run(args, cwd=ROOT, capture_output=True, text=True, timeout=120)
        if proc.stdout.strip():
            log.append(proc.stdout.rstrip())
        if proc.stderr.strip():
            log.append("stderr: " + proc.stderr.rstrip())
        if proc.returncode != 0 or proc.stderr.strip():
            raise RuntimeError(f"command failed (exit {proc.returncode}): {cmd_str}")

    failed = False
    level_outputs = {}
    try:
        with tempfile.TemporaryDirectory(prefix="build-", dir=HERE) as tmp:
            work = Path(tmp).relative_to(ROOT)
            for tool in ("opt-20", "llc-20", "ld.lld-20"):
                run_cmd(tool, "--version")

            ir = work / "check_inlines.ll"
            log.append("")
            log.append("Compile Nitpick source to LLVM IR:")
            run_cmd("pin/npkc", SOURCE, "-o", ir)

            for level in ("-O0", "-O2"):
                log.append("")
                log.append(f"Build and run ({level}):")
                opt_ir = work / f"check_inlines{level}.ll"
                obj = work / f"check_inlines{level}.o"
                exe = work / f"check_inlines{level}"
                run_cmd("opt-20", level, "-S", ir, "-o", opt_ir)
                run_cmd("llc-20", level, "-filetype=obj", "-relocation-model=static", opt_ir, "-o", obj)
                run_cmd("ld.lld-20", "-static", "-o", exe, obj, "pin/npkrt.o")

                log.append(f"$ {shlex.join([str(exe)])} < batch({len(CASES)} cases)")
                res = subprocess.run(
                    [str(exe)],
                    cwd=ROOT,
                    input=batch_bytes,
                    capture_output=True,
                    timeout=60,
                )
                if res.returncode != 0 or res.stderr:
                    failed = True
                    log.append(f"FAIL {level}: exit={res.returncode} stderr={res.stderr!r}")
                    continue

                stdout_text = res.stdout.decode("utf-8", errors="replace")
                level_outputs[level] = res.stdout
                parsed, self_ok = parse_batch_output(stdout_text)

                passed = 0
                for name, _smart, _cons, _budget, _refs, _blocks, expected in CASES:
                    got = parsed.get(name)
                    if got != expected:
                        failed = True
                        log.append(f"FAIL {level} case {name}:")
                        got_lines = (got or "").splitlines()
                        exp_lines = expected.splitlines()
                        log.extend(
                            difflib.unified_diff(
                                exp_lines,
                                got_lines,
                                fromfile="expected",
                                tofile=f"actual({level})",
                                lineterm="",
                            )
                        )
                    else:
                        passed += 1
                        log.append(f"PASS {level} {name}")

                if not self_ok:
                    failed = True
                    log.append(f"FAIL {level}: programmatic self-checks did not complete")
                else:
                    log.append(f"PASS {level} programmatic self-checks (rootless, empty, binary bytes, linear-time stress)")

                log.append(f"{level} summary: {passed}/{len(CASES)} fixture cases PASS, self-checks={'PASS' if self_ok else 'FAIL'}, exit=0, stderr=empty")

            if "-O0" in level_outputs and "-O2" in level_outputs:
                if level_outputs["-O0"] != level_outputs["-O2"]:
                    failed = True
                    log.append("FAIL: -O0 and -O2 outputs differ!")
                else:
                    out_sha = hashlib.sha256(level_outputs["-O0"]).hexdigest()
                    log.append("")
                    log.append(f"-O0 vs -O2 byte-identical stdout verified (sha256: {out_sha})")
    except Exception as exc:
        failed = True
        log.append(f"ERROR: {exc}")
    finally:
        log.append("")
        log.append("Overall writer checks: " + ("FAIL" if failed else "PASS"))
        text = "\n".join(log) + "\n"
        (HERE / "check.log").write_text(text, encoding="utf-8")
        print(text, end="")

    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
