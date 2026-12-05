"""Build the reference CLI at both levels and check its output contract offline."""
import hashlib
import os
from pathlib import Path
import struct
import subprocess
import tempfile
import zlib


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]


def chunk(kind, body):
    return (struct.pack(">I", len(body)) + kind + body
            + struct.pack(">I", zlib.crc32(kind + body)))


def check(exe, path, status, size=0):
    run = subprocess.run([exe, path], capture_output=True)
    if run.returncode != status or len(run.stdout) != size:
        raise RuntimeError(
            f"{exe.name} {path.name}: exit {run.returncode}, {len(run.stdout)} bytes; "
            f"expected exit {status}, {size} bytes. {run.stderr.decode(errors='replace')}"
        )
    return run.stdout


def main():
    pin = ROOT / "pin"
    ref = ROOT / "ref/libspng"
    print("Compiler pin", (pin / "COMMIT").read_text().strip(),
          "npkc sha256", hashlib.sha256((pin / "npkc").read_bytes()).hexdigest())
    suite = HERE / "pngsuite"
    if not suite.is_dir():
        suite = HERE.parent / "pngsuite"
    images = sorted(suite.glob("*.png"))
    corrupt = sum(path.name.startswith("x") for path in images)
    if (len(images) - corrupt, corrupt) != (162, 14):
        raise RuntimeError(f"{suite}: expected 162 valid and 14 corrupt PNGs")

    with tempfile.TemporaryDirectory(dir=HERE) as tmp:
        build = Path(tmp)
        # The palette has two entries. Only the first has an explicit alpha.
        palette = build / "palette.png"
        body = (b"\x89PNG\r\n\x1a\n"
                + chunk(b"IHDR", struct.pack(">IIBBBBB", 2, 1, 8, 3, 0, 0, 0))
                + chunk(b"PLTE", bytes.fromhex("123456 abcdef"))
                + chunk(b"tRNS", bytes([73]))
                + chunk(b"IDAT", zlib.compress(bytes([0, 0, 1]))))
        palette.write_bytes(body + chunk(b"IEND", b""))
        missing_iend = build / "missing-iend.png"
        missing_iend.write_bytes(body)
        for level in ("-O0", "-O2"):
            exe = build / f"oracle{level}"
            subprocess.run([
                "gcc", "-std=c99", "-Wall", "-Wextra", "-Werror", level,
                "-I", ref / "include", HERE / "oracle.c", ref / "lib/libspng_static.a",
                "-lz", "-lm", "-o", exe,
            ], check=True, env={**os.environ, "TMPDIR": tmp})
            if check(exe, palette, 0, 8) != bytes.fromhex("12345649 abcdefff"):
                raise RuntimeError(f"{level}: wrong RGBA8 palette or tRNS output")
            check(exe, missing_iend, 1)
            check(exe, build / "absent.png", 2)
            for path in images:
                if path.name.startswith("x"):
                    check(exe, path, 1)
                else:
                    width, height = struct.unpack_from(">II", path.read_bytes(), 16)
                    check(exe, path, 0, 4 * width * height)
            print(f"{level}: 162 RGBA8 sizes, 14 clean refusals, "
                  "exact tRNS pixels, missing IEND and missing input passed")


if __name__ == "__main__":
    main()
