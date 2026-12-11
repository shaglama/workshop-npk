#!/usr/bin/env python3
"""Build and run the raft_store contract seam at the pinned compiler."""

import argparse
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


HERE = Path(__file__).resolve().parent
RAFT = HERE.parents[2]
PIN = RAFT.parent / "pin"
STUB_SRC = RAFT / "stub-build" / "src"
CASES = (
    ("durability", "d", 0),
    ("snapshot-retains-tail", "k", 0),
    ("snapshot-discards-tail", "x", 0),
    ("restart-from-uncompacted-image", "b", 0),
    ("restart-from-snapshot-image", "s", 0),
    ("fresh-term-control", "c", 90),
)


def build(command, directory):
    print("$", *(str(arg) for arg in command), flush=True)
    subprocess.run(command, cwd=directory, env={**os.environ, "TMPDIR": str(directory)},
                   check=True, timeout=120)


def build_binary(ir, level, directory):
    lowered = ir
    if level == 2:
        lowered = directory / "store_seam-O2.bc"
        build(["opt-20", "-O2", ir, "-o", lowered], directory)
    binary = directory / f"store_seam-O{level}"
    obj = binary.with_suffix(".o")
    build(["llc-20", f"-O{level}", "-filetype=obj", "-relocation-model=static",
           lowered, "-o", obj], directory)
    build(["ld.lld-20", "-static", "-o", binary, obj, PIN / "npkrt.o"], directory)
    return binary


def run_cases(binary, directory):
    failures = 0
    for label, selector, expected in CASES:
        result = subprocess.run(
            [binary, selector], cwd=directory, capture_output=True, text=True, timeout=30
        )
        if result.returncode == expected:
            print(f"{binary.name} {label}: PASS (exit {expected})")
        else:
            failures += 1
            print(f"{binary.name} {label}: FAIL (exit {result.returncode}, wanted {expected})")
            for output in (result.stdout, result.stderr):
                if output:
                    print(output, end="" if output.endswith("\n") else "\n")
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-root", type=Path, default=STUB_SRC,
                        help="root containing store/ and common/ (default: contract stub)")
    source_root = parser.parse_args().source_root.resolve()
    for path in ("store/raft_store.npk", "common/raft_common.npk"):
        if not (source_root / path).is_file():
            parser.error(f"missing module: {source_root / path}")

    print(f"Compiler commit {(PIN / 'COMMIT').read_text().strip()}")
    for name in ("npkc", "npkrt.o"):
        print(f"{name} SHA-256 {hashlib.sha256((PIN / name).read_bytes()).hexdigest()}")
    print(f"Source root {source_root}")

    failures = 0
    with TemporaryDirectory(prefix=".seam-", dir=HERE) as temp:
        directory = Path(temp)
        (directory / "src").symlink_to(source_root, target_is_directory=True)
        (directory / "lib").symlink_to(PIN / "lib", target_is_directory=True)
        source = directory / "store_seam.npk"
        shutil.copyfile(HERE / source.name, source)
        ir = source.with_suffix(".ll")
        build([PIN / "npkc", source, "-o", ir], directory)
        for level in (0, 2):
            binary = build_binary(ir, level, directory)
            failures += run_cases(binary, directory)
    return int(failures != 0)


if __name__ == "__main__":
    raise SystemExit(main())
