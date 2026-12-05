"""Generate independent zlib fixtures and check the two Inflate entry points."""

import struct
import subprocess
import sys
import zlib
from collections import Counter
from pathlib import Path


BYTES, IDAT_ONE_BYTE, IDAT_WINDOW, IDAT_NEXT_CRC = range(4)
SOURCES = ("bytes", "IDAT one byte", "IDAT full window", "IDAT CRC on next read")
NORMAL_SOURCES = (BYTES, IDAT_ONE_BYTE, IDAT_WINDOW)
STATUSES = {
    0: "success",
    1: "bad test invocation",
    2: "output guard overwritten",
    3: "incorrect compressed byte count",
    4: "incorrect output bytes",
    10: "BadZlibHeader",
    11: "AdlerMismatch",
    12: "BadBlockType",
    13: "BadStoredLength",
    14: "DistanceTooFar",
    15: "TruncatedInput",
    16: "IdatTooShort",
    17: "CrcMismatch",
    18: "other contracted error",
    19: "unexpected error",
    20: "TooManyCodes",
    70: "test failsafe reached",
    71: "OutOfBounds trap",
}


def wrap(deflate, original):
    return b"\x78\x01" + deflate + struct.pack(">I", zlib.adler32(original))


def stored(data, final):
    return struct.pack("<BHH", final, len(data), len(data) ^ 0xffff) + data


def pack_bits(fields):
    nbits = 0
    packed = 0
    for value, width in fields:
        packed |= value << nbits
        nbits += width
    return packed.to_bytes((nbits + 7) // 8, "little")


def fixed_cross_block(distance_code=0):
    # Fixed block 1 emits literal A and ends. Fixed block 2 uses length
    # symbol 285 (258 bytes) and a distance code, then emits EOB. With
    # distance 1 the match starts in block 1 and overlaps itself 257 times.
    deflate = pack_bits((
        (2, 3), (0x8e, 8), (0, 7),  # BFINAL=0/BTYPE=1, reversed code for A, EOB
        (3, 3), (0xa3, 8), (distance_code, 5), (0, 7),  # final fixed block
    ))
    return wrap(deflate, b"A" * 259)


def header(cmf, flags):
    # Independently set FCHECK so the CM and FDICT cases isolate those checks.
    return bytes([cmf, flags + (-(256 * cmf + flags) % 31)])


def good_streams():
    original = b"one fish, two fish, red fish, blue fish\n" * 900 + bytes(range(251)) * 20
    for level in range(10):
        stream = zlib.compress(original, level)
        assert (stream[2] >> 1) & 3 == (0 if level == 0 else 2)
        yield f"level-{level}", stream, original, b""
        yield f"empty-level-{level}", zlib.compress(b"", level), b"", b""

    original = b"short fixed block\x00\xff\x80"
    stream = zlib.compress(original)
    assert (stream[2] >> 1) & 3 == 1
    yield "fixed-literals", stream, original, b""
    yield "trailing-input", stream, original, zlib.compress(b"second stream") + b"\xff\x00"

    original = b"xyz" * 20000
    encoder = zlib.compressobj(level=6, strategy=zlib.Z_FIXED)
    stream = encoder.compress(original) + encoder.flush()
    assert (stream[2] >> 1) & 3 == 1
    assert len(stream) < len(original) // 100
    yield "fixed-long-overlap", stream, original, b""
    yield "fixed-cross-block-overlap", fixed_cross_block(), b"A" * 259, b""

    # The second LEN straddles the first 8192-byte boundary (starts at
    # 2 + 5 + 8183 + 1). The second body spans several more refills.
    first = bytes(range(256)) * 31 + bytes(range(247))
    second = bytes(range(255, -1, -1)) * 81
    original = first + second
    yield "stored-split-len", wrap(stored(first, 0) + stored(second, 1), original), original, b""

    # Length symbol 285 and distance symbol 28 follow the final fixed header.
    # They end on a byte boundary, placing the 13 extra distance bits at
    # offset 24575 (2 + 5 + 24566 + 2), one byte before the third refill
    # boundary. The first byte must survive a refill to finish the take.
    first = bytes((i ^ (i >> 8)) & 255 for i in range(24566))
    distance = 20000
    start = len(first) - distance
    original = first + first[start:start + 258]
    match = pack_bits(((3, 3), (0xa3, 8), (0x07, 5), (distance - 16385, 13), (0, 7)))
    yield "fixed-split-distance-extra", wrap(stored(first, 0) + match, original), original, b""


def rejected_streams():
    original = b"stored data split across IDAT reads"
    stream = zlib.compress(original, 0)
    yield "bad-cm", header(0x79, 0) + stream[2:], len(original), 10
    yield "bad-fcheck", bytes([stream[0], stream[1] ^ 1]) + stream[2:], len(original), 10
    yield "preset-dictionary", header(0x78, 0x20) + b"\0" * 4 + stream[2:], len(original), 10
    yield "bad-adler", stream[:-1] + bytes([stream[-1] ^ 1]), len(original), 11
    yield "reserved-block-type", stream[:2] + b"\x07" + stream[3:], len(original), 12
    yield "bad-stored-complement", stream[:5] + bytes([stream[5] ^ 1]) + stream[6:], len(original), 13
    # Reverse the five distance bits for symbol 1 (distance 2). Only A exists.
    yield "distance-before-output", fixed_cross_block(0x10), 259, 14
    # BTYPE=2 and HLIT=31 would announce 288 literal/length codes (max 286).
    yield "too-many-dynamic-codes", wrap(b"\xfd\x00\x00", b""), 0, 20


def status_name(code):
    if code < 0:
        return f"signal {-code}"
    return STATUSES.get(code, f"exit {code}")


def run(binary, level):
    fixture = binary.with_name("fixture.bin")
    expected = binary.with_name("expected.bin")
    passes = Counter()
    totals = Counter()
    failures = []

    def check(name, source, data, output, consumed, *statuses):
        fixture.write_bytes(struct.pack("<IB", consumed, source) + data)
        expected.write_bytes(output)
        totals[source] += 1
        label = f"{name} / {SOURCES[source]}"
        try:
            code = subprocess.run([binary, fixture, expected], timeout=10, check=False).returncode
        except subprocess.TimeoutExpired:
            failures.append(f"{label}: timed out")
            return
        if code in statuses:
            passes[source] += 1
        else:
            want = " or ".join(map(status_name, statuses))
            failures.append(f"{label}: expected {want}, got {status_name(code)}")

    for name, stream, original, suffix in good_streams():
        oracle = zlib.decompressobj()
        assert oracle.decompress(stream + suffix) == original
        assert oracle.eof and oracle.unused_data == suffix
        for source in NORMAL_SOURCES:
            check(name, source, stream + suffix, original, len(stream), 0)

    for name, stream, size, status in rejected_streams():
        try:
            zlib.decompress(stream)
        except zlib.error:
            pass
        else:
            raise AssertionError(f"zlib accepted the {name} fixture")
        for source in NORMAL_SOURCES:
            check(name, source, stream, bytes(size), 0, status)

    original = b"incomplete input" * 25
    stream = zlib.compress(original, 0)
    # No input, partial header, missing Deflate, cut LEN, cut stored payload,
    # missing Adler, and partial Adler. A separate cut is inside fixed codes.
    prefixes = [(f"stored-prefix-{n}", stream[:n]) for n in (0, 1, 2, 4, 19, len(stream) - 4, len(stream) - 1)]
    prefixes.append(("cut-fixed-code", fixed_cross_block()[:3]))
    for name, prefix in prefixes:
        for source in NORMAL_SOURCES:
            check(name, source, prefix, bytes(len(original)), 0, 15 if source == BYTES else 16)

    for source in NORMAL_SOURCES:
        # The contract names two allowed errors when output ends up too short.
        check("too-little-output", source, stream, bytes(len(original) + 1), 0, 15, 16)
        # It requires refusal without a trap when the stream would overfill the
        # slice, with no specific error named for that case.
        allowed = (*range(10, 19), 20)
        check("stored-overfills-output", source, stream, bytes(len(original) - 1), 0, *allowed)
        check("match-overfills-output", source, fixed_cross_block(), bytes(258), 0, *allowed)

    # Supply the header, LEN/NLEN, and 12 of a valid block's payload bytes
    # through short reads. The next fetch fails instead of returning EOF.
    check("crc-during-payload", IDAT_NEXT_CRC, stream[:7 + 12], original, 0, 17)
    check("crc-during-adler", IDAT_NEXT_CRC, stream[:-2], original, 0, 17)
    # With the complete trailer delivered, fetching the following IDAT chunk
    # is the driver's responsibility. Probing for another byte would fail.
    check("stop-before-next-chunk-crc", IDAT_NEXT_CRC, stream, original, len(stream), 0)

    for failure in failures:
        print(f"seam_inflate {level} {failure}", file=sys.stderr)
    summary = ", ".join(f"{name} {passes[i]}/{totals[i]}" for i, name in enumerate(SOURCES))
    print(f"seam_inflate {level} {summary}", flush=True)
    return bool(failures)


if __name__ == "__main__":
    sys.exit(run(Path(sys.argv[1]), sys.argv[2]))
