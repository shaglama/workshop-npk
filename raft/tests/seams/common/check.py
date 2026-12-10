#!/usr/bin/env python3
"""Build and run the raft_common seam suites at the pinned compiler."""

import argparse
import hashlib
import os
from pathlib import Path
import struct
import subprocess
from tempfile import TemporaryDirectory


HERE = Path(__file__).resolve().parent
RAFT = HERE.parents[2]
PIN = RAFT.parent / "pin"
STUB = RAFT / "stub-build/src/common/raft_common.npk"
COMMON = RAFT / "src/common/raft_common.npk"

# INTERFACES.md §1 specifies big-endian i64, i64, byte, i32, i64 for an
# entry header and big-endian i32 followed by four flag bytes for a member.
ENTRY = struct.Struct(">qqBiq")
MEMBER = struct.Struct(">iBBBB")


def entry(term, identity, kind, node, payload=b""):
    return ENTRY.pack(term, identity, kind, node, len(payload)) + payload


def encoding_cases():
    """Yield case name, program selector, fixture bytes, and expected exit."""
    payload = bytes([0, 255, 128, 17])
    first = entry(0x0102030405060708, -0x0102030405060708, 0, 0, payload)
    normal = entry(9, 10, 0, 0)
    entries = first + normal + entry(11, 0, 1, 0)
    entries += b"".join(entry(10 + kind, 0, kind, kind) for kind in range(2, 6))

    member_records = [
        MEMBER.pack(2, 1, 0, 0, 0),
        MEMBER.pack(3, 0, 1, 0, 0),
        MEMBER.pack(4, 0, 0, 1, 0),
        MEMBER.pack(5, 0, 0, 0, 1),
    ]
    limit = 1_048_576
    limit_payload = bytes(range(256)) * (limit // 256)

    yield "empty", "z", b"", 0
    yield "entry-round-trip", "e", entries, 0
    yield "member-round-trip", "m", b"".join(member_records), 0
    yield "batch-at-limit", "b", b"".join(entry(9, i, 0, 0) for i in range(1, 33)), 0
    yield "members-at-limit", "n", (
        b"".join(MEMBER.pack(i, 1, 1, 1, 1) for i in range(1, 65))
    ), 0
    yield "payload-at-limit", "p", entry(4, 5, 0, 0, limit_payload), 0
    yield "entries-control", "c", entries, 90

    yield "short-first-header", "E", first[:28], 0
    yield "partial-tail-header", "E", first + normal[:28], 0
    first_member = member_records[0]
    yield "short-first-member", "M", first_member[:7], 0
    yield "partial-tail-member", "M", first_member + member_records[1][:7], 0

    for kind in (6, 255):
        yield f"entry-tag-{kind}", "E", first + entry(9, 10, kind, 0), 0
    for flag in range(4):
        flags = [0, 0, 0, 0]
        flags[flag] = 2 if flag % 2 == 0 else 255
        wire = first_member + MEMBER.pack(3, *flags)
        yield f"member-flag-{flag}", "M", wire, 0

    yield "short-payload", "E", first[:-1], 0
    yield "short-tail-payload", "E", normal + first[:-1], 0
    yield "payload-length-past-limit", "E", (
        ENTRY.pack(4, 5, 0, 0, limit + 1) + limit_payload
    ), 0
    yield "negative-payload-length", "E", ENTRY.pack(9, 10, 0, 0, -1), 0
    yield "max-signed-payload-length", "E", (
        ENTRY.pack(9, 10, 0, 0, (1 << 63) - 1)
    ), 0


def build(command, directory):
    print("$", *(str(arg) for arg in command), flush=True)
    subprocess.run(command, cwd=directory, check=True)


def build_ir(suite, directory):
    source = HERE / f"{suite}.npk"
    local_source = directory / source.name
    local_source.write_bytes(source.read_bytes())
    ir = directory / f"{suite}.ll"
    build([PIN / "npkc", local_source, "-o", ir], directory)
    return ir


def link(ir, level, directory):
    lowered = ir
    if level == 2:
        lowered = ir.with_suffix(".bc")
        build(["opt-20", "-O2", ir, "-o", lowered], directory)
    obj = directory / f"{ir.stem}-O{level}.o"
    binary = obj.with_suffix("")
    build(["llc-20", f"-O{level}", "-filetype=obj", "-relocation-model=static",
           lowered, "-o", obj], directory)
    build(["ld.lld-20", "-static", "-o", binary, obj, PIN / "npkrt.o"], directory)
    return binary


def run(binary, directory, label, args, expected, stub_failure=None):
    result = subprocess.run([binary, *args], cwd=directory, capture_output=True, timeout=30)
    if result.returncode == expected:
        print(f"{binary.name} {label}: PASS (exit {result.returncode})")
        return True, result.stdout
    if stub_failure is not None and result.returncode == stub_failure:
        print(f"{binary.name} {label}: STUB GAP (exit {result.returncode}, wanted {expected})")
        return True, result.stdout
    print(f"{binary.name} {label}: FAIL (exit {result.returncode}, wanted {expected})")
    if result.stderr:
        print(result.stderr.decode(errors="replace"))
    return False, result.stdout


def stub_exit(name, selector):
    """Recognize the shipped stub's known misses in --stub mode only."""
    if name in {"short-payload", "short-tail-payload", "payload-length-past-limit",
                "negative-payload-length"}:
        return 202  # Bounds trap
    if name == "max-signed-payload-length":
        return 204  # Allocation request trap
    return {"E": 40, "M": 41}.get(selector)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    target = parser.add_mutually_exclusive_group()
    target.add_argument("--stub", action="store_true", help="check the shipped stub build")
    target.add_argument("--module", type=Path, default=COMMON, help="path to raft_common.npk")
    args = parser.parse_args()
    module = STUB if args.stub else args.module.resolve()
    if not module.is_file():
        parser.error(f"{module} is missing; use --stub to check the shipped declarations")

    print(f"Compiler commit {(PIN / 'COMMIT').read_text().strip()}")
    print(f"npkc SHA-256 {hashlib.sha256((PIN / 'npkc').read_bytes()).hexdigest()}")
    print(f"npkrt.o SHA-256 {hashlib.sha256((PIN / 'npkrt.o').read_bytes()).hexdigest()}")
    print(f"Module {module}")

    passed = True
    traces = []
    with TemporaryDirectory(prefix=".seam-", dir=HERE) as temp:
        directory = Path(temp)
        (directory / "raft_common.npk").symlink_to(module)
        (directory / "lib").symlink_to(PIN / "lib", target_is_directory=True)
        os.environ["TMPDIR"] = temp
        encoding = build_ir("encoding_seam", directory)
        rng = build_ir("rng_seam", directory)
        cases = list(encoding_cases())
        for name, _, wire, _ in cases:
            (directory / name).write_bytes(wire)

        for level in (0, 2):
            binary = link(encoding, level, directory)
            for name, selector, _, expected in cases:
                stub_failure = stub_exit(name, selector) if args.stub else None
                ok, _ = run(binary, directory, name, [selector, name], expected, stub_failure)
                passed &= ok

            binary = link(rng, level, directory)
            ok, trace = run(binary, directory, "stream", [], 0)
            passed &= ok
            traces.append(trace)
            ok, _ = run(binary, directory, "stream-control", ["control"], 90)
            passed &= ok

    if len(traces[0]) == 5 * 64 * 8 and traces[0] == traces[1]:
        print("RNG -O0/-O2: PASS (all 320 draws equal)")
    else:
        print("RNG -O0/-O2: FAIL (different or incomplete traces)")
        passed = False
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
