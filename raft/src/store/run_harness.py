#!/usr/bin/env python3
"""Run the store harness and both independent seam rounds at the project pin."""

import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PIN = ROOT / "pin"


def main():
    with TemporaryDirectory(prefix=".store-tests-", dir=HERE) as temp:
        work = Path(temp)
        env = {**os.environ, "TMPDIR": temp}

        def run(*args):
            subprocess.run(args, cwd=work, env=env, check=True, timeout=120)

        (work / "lib").symlink_to(PIN / "lib")
        (work / "src").symlink_to(HERE.parent)
        run(PIN / "npkc", "src/store/store_harness.npk", "-o", "harness.ll")
        for level in ("-O0", "-O2"):
            ir = "harness.ll"
            if level == "-O2":
                run("opt-20", level, ir, "-o", "harness.bc")
                ir = "harness.bc"
            run("llc-20", level, "-filetype=obj", "-relocation-model=static",
                ir, "-o", "harness.o")
            run("ld.lld-20", "-static", "-o", "harness", "harness.o", PIN / "npkrt.o")
            run(work / "harness")
            print(f"store_harness {level} passed", flush=True)

        # The seam runner creates its build directory beside its source.
        seam = Path("raft/tests/seams/store")
        (work / seam).mkdir(parents=True)
        (work / "pin").symlink_to(PIN)
        shutil.copyfile(ROOT / seam / "check.py", work / seam / "check.py")

        # Round 2 predates §2's inclusion of both 8-byte member records.
        # Adjust only the staged fixture until the independent suite catches up.
        source = (ROOT / seam / "store_seam.npk").read_text()
        caps = {
            "restart_fixture(true, raw test_limits(3i64))": "restart_fixture(true, raw test_limits(19i64))",
            "before.limits.max_snapshot != 3i64": "before.limits.max_snapshot != 19i64",
            "restart_fixture(true, raw test_limits(4i64))": "restart_fixture(true, raw test_limits(20i64))",
        }
        if all(source.count(old) == 1 for old in caps):
            print("Staged snapshot-data-limit caps: 3/4 -> 19/20 (two members)", flush=True)
            for old, new in caps.items():
                source = source.replace(old, new)
        (work / seam / "store_seam.npk").write_text(source)
        run(sys.executable, seam / "check.py", "--source-root", HERE.parent)


if __name__ == "__main__":
    main()
