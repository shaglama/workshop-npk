import resource
import struct
import subprocess
import sys
import zlib
from pathlib import Path


SIGNATURE = b"\x89PNG\r\n\x1a\n"


def chunk(kind, body=b"", *, bad_crc=False):
    crc = zlib.crc32(kind + body) ^ bad_crc
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", crc)


def header(width, height, *, adam7=False, depth=8, colour_type=6):
    return SIGNATURE + chunk(
        b"IHDR", struct.pack(">IIBBBBB", width, height, depth, colour_type, 0, 0, adam7)
    )


IEND = chunk(b"IEND")
BAD_IEND = chunk(b"IEND", bad_crc=True)


def small(stream, *, adam7=False, tail=IEND):
    return header(2, 2, adam7=adam7) + chunk(b"IDAT", stream) + tail


def bound_memory():
    # A leaked 257x257 buffer per iteration would exceed this limit.
    ceiling = 24 * 1024 * 1024
    resource.setrlimit(resource.RLIMIT_AS, (ceiling, ceiling))


def run(build):
    image = build / "case.png"
    expected = build / "case.rgba"
    rgba = bytes((17, 33, 49, 65, 81, 97, 113, 129, 145, 161, 177, 193, 209, 225, 241, 255))
    straight = b"\0" + rgba[:8] + b"\0" + rgba[8:]
    adam7 = b"\0" + rgba[:4] + b"\0" + rgba[4:8] + b"\0" + rgba[8:]
    valid = zlib.compress(straight)
    bad_filter = zlib.compress(b"\x05" + straight[1:])
    split = b"".join(chunk(b"IDAT", bytes((b,))) for b in zlib.compress(adam7))
    split_adam7 = header(2, 2, adam7=True) + split + IEND
    bad_idat = header(2, 2) + chunk(b"IDAT", valid, bad_crc=True) + IEND
    undrained = (
        header(2, 2) + chunk(b"IDAT", bad_filter)
        + chunk(b"IDAT", bytes(9000), bad_crc=True) + IEND
    )
    short_gray8_tail = chunk(b"IDAT", zlib.compress(b"\0")) + IEND

    cases = [
        ("straight with default limits", small(valid), "d", 0, False),
        ("Adam7 with split IDAT and exact custom limits", split_adam7, "e", 0, False),
        ("short signature", SIGNATURE[:4], "d", 11, False),
        ("width before Inflate", small(b"\0\0", tail=BAD_IEND), "w", 13, False),
        ("pixel count before Inflate", small(b"\0\0", tail=BAD_IEND), "p", 13, False),
        ("default dimension cap", header(2**24 + 1, 1) + chunk(b"IDAT") + IEND, "d", 13, False),
        ("one pixel over default cap", header(65281, 257, colour_type=0) + short_gray8_tail, "d", 13, False),
        ("int64 RGBA size cap", header(2**31 - 1, 2**31 - 1) + chunk(b"IDAT") + IEND, "h", 13, False),
        ("allocator size cap", header(2**24, 2**24) + chunk(b"IDAT") + IEND, "h", 13, False),
        ("Inflate before trailing CRC", small(b"\0\0", tail=BAD_IEND), "d", 21, False),
        ("IDAT CRC during Inflate", bad_idat, "d", 14, False),
        ("IDAT ends during zlib trailer", small(valid[:-1]), "d", 35, False),
        ("short decompressed data", small(zlib.compress(straight[:-1])), "d", 35, False),
        ("long decompressed data", small(zlib.compress(straight + b"\0")), "d", 20, False),
        ("IEND required", small(valid, tail=IEND[:8]), "d", 20, False),
        ("tail CRC before invalid filter", small(bad_filter, tail=BAD_IEND), "d", 14, False),
        ("CRC on undrained IDAT before invalid filter", undrained, "d", 14, False),
        ("invalid filter", small(bad_filter), "d", 34, False),
    ]

    big = header(257, 257)
    big_filtered = bytes((1 + 257 * 4) * 257)
    for stage, stream, tail, status in [
        ("Inflate", b"\0\0", IEND, 21),
        ("finish", zlib.compress(big_filtered), BAD_IEND, 14),
        ("rows", zlib.compress(b"\x05" + big_filtered[1:]), IEND, 34),
    ]:
        cases.append((f"release buffers on {stage} failure", big + chunk(b"IDAT", stream) + tail, "d", status, True))

    # The exact cap allows allocation of about 80 MiB before Inflate runs.
    uncapped_cases = [
        ("exactly at default pixel cap", header(4096, 4096, colour_type=0) + short_gray8_tail, "d", 35, False),
    ]
    for group, memory_limit in ((cases, bound_memory), (uncapped_cases, None)):
        for name, data, mode, status, repeat in group:
            image.write_bytes(data)
            want = b""
            if status == 0:
                want = subprocess.check_output([build / "reference", image])
                if want != rgba:
                    raise SystemExit(f"{name}: libspng disagrees with fixture pixels")
            expected.write_bytes(want)
            result = subprocess.run(
                [build / "check", image, expected, mode, "r" if repeat else "s"],
                preexec_fn=memory_limit,
            )
            if result.returncode != status:
                raise SystemExit(f"{name}: exit {result.returncode}, expected {status}")
    print(f"{len(cases) + len(uncapped_cases)} cases passed")


if __name__ == "__main__":
    run(Path(sys.argv[1]).resolve())
