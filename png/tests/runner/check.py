#!/usr/bin/env python3
"""Build and run the integrated PNG and standalone Inflate tests offline."""

import hashlib
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

sys.dont_write_bytecode = True
from fixtures import CORRUPT, mutations, streams


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PIN = ROOT / "pin"
REF = ROOT / "ref/libspng"
ORACLE = HERE.parent / "oracle"
SUITE = ORACLE / "pngsuite"
LEVELS = ("-O0", "-O2")


class CheckFailure(Exception):
    pass


def build_tools(work):
    def tool(name):
        return shutil.which(f"{name}-20") or name

    def run(*args):
        subprocess.run(args, check=True, cwd=work, env={**os.environ, "TMPDIR": str(work)})

    ir = work / "port.ll"
    run(PIN / "npkc", HERE / "port.npk", "-o", ir)
    for level in LEVELS:
        lowered = ir
        if level == "-O2":
            lowered = work / "port.bc"
            run(tool("opt"), level, ir, "-o", lowered)
        obj = work / f"port{level}.o"
        port = work / f"port{level}"
        oracle = work / f"oracle{level}"
        run(tool("llc"), level, "-filetype=obj", "-relocation-model=static", lowered, "-o", obj)
        run("ld.lld", "-static", "-o", port, obj, PIN / "npkrt.o")
        run("gcc", "-std=c99", "-Wall", "-Wextra", "-Werror", level,
            "-I", REF / "include", ORACLE / "oracle.c", REF / "lib/libspng_static.a",
            "-lz", "-lm", "-o", oracle)
        yield level, port, oracle


def invoke(exe, *args):
    try:
        return subprocess.run([exe, *args], capture_output=True, cwd=exe.parent, timeout=15)
    except subprocess.TimeoutExpired as exc:
        raise CheckFailure(f"{exe.name} timed out after {exc.timeout}s") from exc


def diagnostics(run):
    return run.stderr.decode(errors="replace").strip()


def oracle_outcome(oracle, path):
    run = invoke(oracle, path)
    if run.returncode == 0 and not run.stderr:
        header = path.read_bytes()[:24]
        if len(header) >= 24:
            width, height = struct.unpack_from(">II", header, 16)
            if width and height and len(run.stdout) == width * height * 4:
                return run
        raise CheckFailure(f"oracle RGBA8 size invalid ({len(run.stdout)} bytes)")
    if run.returncode == 1 and not run.stdout and b": libspng " in run.stderr:
        return run
    raise CheckFailure(f"oracle failed: exit {run.returncode}, {len(run.stdout)} output bytes, "
                       f"stderr {diagnostics(run)!r}")


def check_pixels(run, expected):
    if run.returncode != 0 or run.stderr:
        raise CheckFailure(f"expected success, port exit {run.returncode}, stderr {diagnostics(run)!r}")
    if len(run.stdout) != len(expected):
        raise CheckFailure(f"expected {len(expected)} bytes, port wrote {len(run.stdout)}")
    if run.stdout != expected:
        index = next(i for i, (want, got) in enumerate(zip(expected, run.stdout)) if want != got)
        raise CheckFailure(f"first differing byte {index}: expected 0x{expected[index]:02x}, "
                           f"port wrote 0x{run.stdout[index]:02x}")


def check_refusal(run, expected=""):
    error = diagnostics(run)
    # Only the front end's handled png_common errors have exit 1. Unexpected
    # errors, traps, signals, I/O failures and usage mistakes have other exits.
    if run.returncode != 1 or run.stdout or not error or (expected and error != expected):
        raise CheckFailure(f"expected {expected or 'a decoder refusal'}, port exit {run.returncode}, "
                           f"{len(run.stdout)} output bytes, stderr {error!r}")


def check_suite(port, oracle, path):
    reference = oracle_outcome(oracle, path)
    expected = CORRUPT.get(path.name)
    if expected:
        if reference.returncode != 1:
            raise CheckFailure(f"oracle accepted corrupt fixture, expected {expected}")
        check_refusal(invoke(port, path), expected)
    else:
        if reference.returncode != 0:
            raise CheckFailure(f"oracle refused valid fixture: {diagnostics(reference)}")
        check_pixels(invoke(port, path), reference.stdout)


def check_stream(port, work, fixture):
    path = work / f"{fixture.name}.zlib"
    plain = work / "inflate-size.bin"
    path.write_bytes(fixture.packed + fixture.suffix)
    plain.write_bytes(fixture.plain)
    args = [path, plain]
    if fixture.suffix:
        args.append("suffix")
    result = invoke(port, *args)
    if fixture.refusal:
        check_refusal(result, fixture.refusal)
    else:
        check_pixels(result, fixture.plain)


def check_mutation(port, oracle, work, fixture):
    path = work / f"{fixture.name}.png"
    path.write_bytes(fixture.data)
    reference = oracle_outcome(oracle, path)
    result = invoke(port, path)
    try:
        if fixture.refusal:
            # The two strict checks (ancillary chunk CRC and zlib trailer)
            # apply even if the oracle accepts this fixture.
            check_refusal(result, fixture.refusal)
        elif fixture.masked:
            # Get pixels for the spec's effective key by giving libspng the
            # canonical key with its unused high bits cleared.
            normalized = work / "trns-masked.png"
            normalized.write_bytes(fixture.masked)
            masked = oracle_outcome(oracle, normalized)
            if reference.returncode != 0 or masked.returncode != 0:
                raise CheckFailure("expected oracle success on both forms of the tRNS key")
            if reference.stdout == masked.stdout or 0 not in masked.stdout[3::4]:
                raise CheckFailure("fixture does not exercise the difference in tRNS key masking")
            check_pixels(result, masked.stdout)
        elif reference.returncode == 1:
            check_refusal(result)
        else:
            check_pixels(result, reference.stdout)
    except CheckFailure as exc:
        oracle_note = f"oracle exit {reference.returncode}"
        if reference.stderr:
            oracle_note += f", {diagnostics(reference)}"
        raise CheckFailure(f"{exc} ({oracle_note})") from exc


def check_group(level, label, cases, name, check):
    passed = 0
    for case in cases:
        try:
            check(case)
        except CheckFailure as exc:
            print(f"{level} {label} {name(case)}: {exc}", file=sys.stderr, flush=True)
        else:
            passed += 1
    print(f"{level} {label}: {passed}/{len(cases)} passed", flush=True)
    return passed == len(cases)


def main():
    pin_hash = hashlib.sha256((PIN / "npkc").read_bytes()).hexdigest()
    print(f"Compiler commit {(PIN / 'COMMIT').read_text().strip()}", flush=True)
    print(f"npkc SHA-256 {pin_hash}", flush=True)
    print(f"Python zlib {zlib.ZLIB_RUNTIME_VERSION}", flush=True)

    images = sorted(SUITE.glob("*.png"))
    corrupt = [path for path in images if path.name.startswith("x")]
    valid = [path for path in images if not path.name.startswith("x")]
    if {path.name for path in corrupt} != set(CORRUPT) or len(valid) != 162:
        raise SystemExit(f"Expected 162 valid PNGs and the 14 named corrupt PNGs in {SUITE}")
    stream_cases = list(streams())
    mutant_cases = list(mutations(SUITE))
    passed = True
    with tempfile.TemporaryDirectory(prefix=".suite-", dir=HERE) as tmp:
        work = Path(tmp)
        for level, port, oracle in build_tools(work):
            for label, group in (("PngSuite valid", valid), ("PngSuite corrupt", corrupt)):
                passed &= check_group(level, label, group, lambda path: path.name,
                                      lambda path: check_suite(port, oracle, path))
            passed &= check_group(level, "Inflate", stream_cases, lambda case: case.name,
                                  lambda case: check_stream(port, work, case))
            passed &= check_group(level, "PNG mutations", mutant_cases, lambda case: case.name,
                                  lambda case: check_mutation(port, oracle, work, case))
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
