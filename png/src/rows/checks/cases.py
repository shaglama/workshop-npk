"""Build rows fixtures. Only the release libspng supplies expected image bytes."""
from pathlib import Path
import random
import struct
import subprocess
import sys
import zlib


DEPTHS = {0: (1, 2, 4, 8, 16), 2: (8, 16), 3: (1, 2, 4, 8), 4: (8, 16), 6: (8, 16)}
CHANNELS = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
# The repeating 8-by-8 Adam7 diagram, with pass numbers in stream order.
TILE = ("16462646", "77777777", "56565656", "77777777",
        "36463646", "77777777", "56565656", "77777777")


def chunk(tag, body):
    return struct.pack(">I", len(body)) + tag + body + struct.pack(">I", zlib.crc32(tag + body))


def samples(values, depth):
    if depth == 16:
        return struct.pack(f">{len(values)}H", *values)
    if depth == 8:
        return bytes(values)
    per_byte = 8 // depth
    packed = bytearray()
    for start in range(0, len(values), per_byte):
        group = values[start:start + per_byte]
        byte = 0
        for value in group:
            byte = (byte << depth) | value
        padding = (per_byte - len(group)) * depth
        packed.append((byte << padding) | ((1 << padding) - 1))
    return bytes(packed)


def image(width, height, colour, depth, adam7, trns, exact=False):
    header = struct.pack(">IIBBBBB", width, height, depth, colour, 0, 0, adam7)
    parts = [b"\x89PNG\r\n\x1a\n", chunk(b"IHDR", header)]
    maximum = (1 << depth) - 1
    channels = CHANNELS[colour]
    key = tuple(v & maximum for v in (0x12ff, 0x8033, 0xfe80)[:channels])
    if colour == 3:
        # Short PLTE when possible, short tRNS, and indices beyond each.
        entries = maximum + 1 if exact else min(maximum + 1, 11)
        palette = bytes((index * 73 + 21) % 256 for index in range(3 * entries))
        parts.append(chunk(b"PLTE", palette))
        if trns:
            alpha_count = entries if exact else entries - 1
            parts.append(chunk(b"tRNS", bytes((v * 127) % 256 for v in range(alpha_count))))
    elif trns:
        parts.append(chunk(b"tRNS", struct.pack(f">{len(key)}H", *key)))

    rng = random.Random(37 + width + depth * 100 + colour * 10000)
    filtered = bytearray()
    starts = []
    for part in (range(1, 8) if adam7 else [0]):
        row_number = 0
        for y in range(height):
            xs = [x for x in range(width) if not adam7 or int(TILE[y % 8][x % 8]) == part]
            if not xs:
                continue
            starts.append(len(filtered))
            # Encoded filter residuals can be arbitrary bytes. libspng reconstructs
            # the independent answer. First rows also use filters that read "up".
            kind = 0 if exact else (part + row_number + 2) % 5
            filtered.append(kind)
            if exact and colour == 3:
                filtered.extend(samples([x & maximum for x in xs], depth))
            elif exact:
                values = []
                for x in xs:
                    pixel = list(key)
                    # A full key hit followed by one low-bit miss per channel.
                    which = x % (channels + 1) - 1
                    if which >= 0:
                        pixel[which] ^= 1
                    values.extend(pixel)
                filtered.extend(samples(values, depth))
            else:
                n = (len(xs) * channels * depth + 7) // 8
                filtered.extend(rng.randbytes(n))
            row_number += 1
    parts.extend((chunk(b"IDAT", zlib.compress(filtered)), chunk(b"IEND", b"")))
    return b"".join(parts), filtered, starts


def main(build):
    png_file = build / "input.png"
    scan_file = build / "filtered"
    rgba_file = build / "expected.rgba"
    count = 0

    def check(params, *, damage=False):
        nonlocal count
        png, scan, starts = image(*params)
        png_file.write_bytes(png)
        rgba = subprocess.run([build / "reference"], input=png, stdout=subprocess.PIPE, check=True).stdout
        rgba_file.write_bytes(rgba)

        def run(expected_exit):
            nonlocal count
            scan_file.write_bytes(scan)
            rc = subprocess.run([build / "rows_check", png_file, scan_file, rgba_file]).returncode
            if rc != expected_exit:
                raise SystemExit(f"{params}, expected exit {expected_exit}, got {rc}")
            count += 1

        run(0)
        if damage:
            for offset, bad_filter in [(starts[0], 5), (starts[-1], 255)]:
                saved = scan[offset]
                scan[offset] = bad_filter
                run(34)
                scan[offset] = saved

    for colour, depths in DEPTHS.items():
        for depth in depths:
            for adam7 in (0, 1):
                check((17, 15, colour, depth, adam7, False))
                if colour in (0, 2, 3):
                    check((17, 15, colour, depth, adam7, True, colour != 3))
                if colour == 3:
                    check((257, 3, colour, depth, adam7, True, True))
                if depth < 8:
                    check((519, 5, colour, depth, adam7, colour == 3))
    for width in range(1, 10):
        for height in range(1, 10):
            check((width, height, 6, 8, 1, False), damage=(width, height) == (9, 9))
    print(f"{count} cases passed")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
