"""Exercise the part's two public entry points with zlib and hand-built block headers."""
import random
import struct
import subprocess
import sys
import zlib
from pathlib import Path


def compressed(data, level=6, strategy=zlib.Z_DEFAULT_STRATEGY):
    enc = zlib.compressobj(level, strategy=strategy)
    return enc.compress(data) + enc.flush()


def bits(fields):
    """Pack (value, width) fields low bit first, as in RFC 1951."""
    value = count = 0
    for field, width in fields:
        assert 0 <= field < 1 << width
        value |= field << count
        count += width
    return value.to_bytes((count + 7) // 8, "little")


def wrapped(raw, plain):
    return b"\x78\x01" + raw + struct.pack(">I", zlib.adler32(plain))


def dynamic_header(nlit=257, ndist=1, alphabet=(0, 0, 0, 0)):
    # The alphabet argument gives lengths in the descriptor's permutation order.
    return [(5, 3), (nlit - 257, 5), (ndist - 1, 5), (len(alphabet) - 4, 4),
            *((length, 3) for length in alphabet)]


def cases(stream_mode):
    rng = random.Random(1951)
    data = b'\xff' * 40000 + bytes(range(251)) * 4
    for level in range(10):
        for plain in (b"", data):
            yield f"zlib level {level}, size {len(plain)}", compressed(plain, level), plain, 0

    # Exercise a full staging window multiple times in each block reader.
    for strategy, name, kind in [(zlib.Z_FIXED, "fixed", 1),
                                  (zlib.Z_HUFFMAN_ONLY, "dynamic", 2)]:
        plain = bytes(rng.randrange(16) for _ in range(42000))
        stream = compressed(plain, strategy=strategy)
        assert len(stream) > 16384 and ((stream[2] >> 1) & 3) == kind
        yield name + " across windows", stream, plain, 0

    plain = rng.randbytes(70000)
    yield "stored across blocks and windows", compressed(plain, 0), plain, 0
    history = rng.randbytes(20000)
    enc = zlib.compressobj()
    stream = enc.compress(history) + enc.flush(zlib.Z_SYNC_FLUSH)
    stream += enc.compress(history) + enc.flush()
    yield "history across block boundary", stream, history * 2, 0

    # A stored block ending in each position around a window boundary exercises
    # the final fixed block and the trailer on both sides of a refill.
    for length in range(8180, 8196):
        plain = b'x' * length
        raw = b'\0' + struct.pack('<HH', length, length ^ 65535) + plain + b'\x03\0'
        yield f"trailer boundary {length}", wrapped(raw, plain), plain, 0

    # Fixed length code 257 (length 3), distance code 29 and all 13 extra
    # bits set copy the first three stored bytes from exactly 32768 bytes back.
    history = rng.randbytes(32768)
    stored = b'\0' + struct.pack('<HH', 32768, 32767) + history
    match = bits([(3, 3), (64, 7), (23, 5), (8191, 13), (0, 7)])
    plain = history + history[:3]
    stream = wrapped(stored + match, plain)
    yield "maximum back-reference", stream, plain, 0
    yield "advertised 256-byte window", b'\x08\x1d' + stream[2:], plain, 23

    empty = compressed(b"")
    for cut in range(len(empty)):
        yield f"empty stream cut at {cut}", empty[:cut], b"", 24 if stream_mode else 10
    for cmf, flg in [(0x79, 0), (0x88, 0), (0x78, 32)]:
        flg += (-(cmf * 256 + flg)) % 31
        yield f"invalid CM, CINFO or FDICT {cmf} {flg}", bytes([cmf, flg]) + empty[2:], b"", 11
    yield "FCHECK", b"\x78\x00" + empty[2:], b"", 11
    yield "Adler-32", empty[:-1] + b'\xff', b"", 12
    for level in [0, 6]:
        yield "output too small", compressed(data, level), data[:-1], 10
        yield "output too large", compressed(data, level), data + b'!', 24 if stream_mode else 10

    yield "reserved block", wrapped(b'\x07', b''), b'', 13
    yield "stored complement", wrapped(b'\x01\x00\x00\xff\xfe', b''), b'', 14
    for params in [(287, 1), (257, 31)]:
        yield "table count", wrapped(bits(dynamic_header(*params)), b''), b'', 15
    for alphabet in [(1, 1, 1, 0), (2, 2, 0, 0)]:
        yield "code length tree", wrapped(bits(dynamic_header(alphabet=alphabet)), b''), b'', 16
    header = dynamic_header(alphabet=(1, 0, 0, 1))  # 0 and 16 have one bit each
    yield "repeat without prior length", wrapped(bits(header + [(1, 1)]), b''), b'', 17
    header = dynamic_header(alphabet=(0, 0, 1, 1))  # 0 and 18
    for second, name, error in [(138, "repeat overflow", 18), (120, "missing EOB", 21)]:
        fields = header + [(1, 1), (127, 7), (1, 1), (second - 11, 7)]
        yield name, wrapped(bits(fields), b''), b'', error

    # Encode lengths 0 and 1 directly in the dynamically built descriptor.
    header = dynamic_header(ndist=3, alphabet=[0, 0, 0, 1] + [0] * 13 + [1])
    for lit, dist, name, error in [([1] * 257, [0] * 3, "oversubscribed literals", 19),
                                    ([0] * 256 + [1], [1] * 3, "oversubscribed distances", 20),
                                    ([0] * 256 + [1], [0] * 3, "EOB only, empty distances", 0)]:
        fields = header + [(length, 1) for length in lit + dist] + [(0, 1)]
        yield name, wrapped(bits(fields), b''), b'', error

    # Fixed codewords below are reversed for bits(), which writes LSB first.
    yield "reserved literal", wrapped(bits([(3, 3), (99, 8)]), b''), b'', 22
    yield "reserved distance", wrapped(bits([(3, 3), (64, 7), (15, 5)]), b''), b'', 22
    yield "distance before output", wrapped(bits([(3, 3), (64, 7), (0, 5)]), b''), b'', 23


def main():
    build = Path(sys.argv[1])
    stream_mode = sys.argv[2] == "stream"
    flags = ["stream"] if stream_mode else []
    count = 0
    for name, stream, plain, expected in cases(stream_mode):
        if expected == 0:
            assert zlib.decompress(stream) == plain, name
            stream += b'end'
        packed_file, plain_file = build / 'packed', build / 'plain'
        packed_file.write_bytes(stream)
        plain_file.write_bytes(plain)
        result = subprocess.run([build / 'check', packed_file, plain_file, *flags], timeout=10)
        if result.returncode != expected:
            sys.exit(f"{name}: expected {expected}, got {result.returncode}")
        count += 1
    if stream_mode:
        plain = b"stored data"
        packed_file.write_bytes(compressed(plain, 0))
        plain_file.write_bytes(plain)
        result = subprocess.run([build / 'check', packed_file, plain_file, "stream", "crc"], timeout=10)
        if result.returncode != 25:
            sys.exit(f"injected IDAT CRC error: expected 25, got {result.returncode}")
        count += 1
    print(f"{count} cases passed")


if __name__ == '__main__':
    main()
