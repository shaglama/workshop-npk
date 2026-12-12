#!/usr/bin/env python3
"""Build and run the log harness and both independent seam rounds at the pin."""

from pathlib import Path
from tempfile import TemporaryDirectory
import hashlib
import os
import shutil
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PIN = ROOT / "pin"
SEAM = Path("raft/tests/seams/log")


def main():
    print(f"Compiler commit: {(PIN / 'COMMIT').read_text().strip()}", flush=True)
    for name in ("npkc", "npkrt.o"):
        digest = hashlib.sha256((PIN / name).read_bytes()).hexdigest()
        print(f"{name} SHA-256: {digest}", flush=True)
    with TemporaryDirectory(prefix=".log-tests-", dir=HERE) as temp:
        work = Path(temp)
        env = {**os.environ, "TMPDIR": temp}

        def run(*args):
            subprocess.run(args, cwd=work, env=env, check=True, timeout=120)

        (work / "src").symlink_to(HERE.parent)
        (work / "lib").symlink_to(PIN / "lib")
        run(PIN / "npkc", "src/log/log_harness.npk", "-o", "harness.ll")
        for level in ("-O0", "-O2"):
            ir = "harness.ll"
            if level == "-O2":
                run("opt-20", level, ir, "-o", "harness.bc")
                ir = "harness.bc"
            run("llc-20", level, "-filetype=obj", "-relocation-model=static",
                ir, "-o", "harness.o")
            run("ld.lld-20", "-static", "-o", "harness", "harness.o", PIN / "npkrt.o")
            for scenario, label in (("b", "batch bounds"), ("f", "failed offer"),
                                    ("p", "failed pop"),
                                    ("g", "compaction and growth")):
                run(work / "harness", scenario)
                print(f"{level} {label}: PASS", flush=True)
            for seed in range(8):
                run(work / "harness", str(seed))
                print(f"{level} model trace {seed} (512 commands): PASS", flush=True)

        # The independent runner builds beside its source. Stage it here so
        # that every generated file stays inside this part.
        (work / SEAM).mkdir(parents=True)
        (work / "pin").symlink_to(PIN)
        (work / "raft/src").symlink_to(HERE.parent)
        shutil.copyfile(ROOT / SEAM / "check.sh", work / SEAM / "check.sh")
        seam = (ROOT / SEAM / "log_seam.npk").read_text()
        # The suite was compiled with stub common. Production common adds
        # Malformed to the module-wide failsafe census at this pin.
        if "Malformed" not in seam:
            seam = seam.replace("BadConfig, OverLimit, StoreFailed}",
                                "BadConfig, OverLimit, StoreFailed, Malformed}", 1)
            seam = seam.replace("(BadConfig, OverLimit, LogRange, StoreFailed)",
                                "(BadConfig, OverLimit, LogRange, StoreFailed, Malformed)", 1)
        (work / SEAM / "log_seam.npk").write_text(seam)
        run("bash", work / SEAM / "check.sh")


if __name__ == "__main__":
    main()
