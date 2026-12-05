"""Independent byte fixtures from PngSuite and Python's zlib."""

from dataclasses import dataclass
import random
import struct
import zlib


# Each entry documents the first failing check in the frozen contract.
CORRUPT = {
    "xc1n0g08.png": "BadIhdr",       # Colour type 1 is invalid.
    "xc9n2c08.png": "BadIhdr",       # Colour type 9 is invalid.
    "xcrn0g04.png": "BadSignature", # Incorrect CR bytes in the signature.
    "xcsn0g01.png": "CrcMismatch",  # IDAT has 'CSUM' in place of its CRC.
    "xd0n2c08.png": "BadIhdr",       # RGB bit depth 0 is invalid.
    "xd3n2c08.png": "BadIhdr",       # RGB bit depth 3 is invalid.
    "xd9n2c08.png": "BadIhdr",       # RGB bit depth 99 is invalid.
    "xdtn0g01.png": "ChunkOrder",   # IEND precedes any IDAT.
    "xhdn0g08.png": "CrcMismatch",  # IHDR has 'CSUM' in place of its CRC.
    "xlfn0g04.png": "BadSignature", # Signature has LF where CR belongs.
    "xs1n0g01.png": "BadSignature", # Signature byte 0 changed.
    "xs2n0g01.png": "BadSignature", # Signature byte 1 changed.
    "xs4n0g01.png": "BadSignature", # Signature byte 3 changed.
    "xs7n0g01.png": "BadSignature", # Signature byte 6 changed.
}


def chunks(png):
    offset = 8
    while offset < len(png):
        size, kind = struct.unpack_from(">I4s", png, offset)
        start = offset + 8
        yield offset, kind, png[start:start + size]
        offset = start + size + 4


def chunk(kind, body):
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))


def replace_chunk(png, offset, kind, body):
    old_size, = struct.unpack_from(">I", png, offset)
    return png[:offset] + chunk(kind, body) + png[offset + 12 + old_size:]


def flip_bit(data, offset, bit):
    return data[:offset] + bytes([data[offset] ^ (1 << bit)]) + data[offset + 1:]


@dataclass(frozen=True)
class Mutation:
    name: str
    data: bytes
    refusal: str = ""
    masked: bytes = b""


def mutations(suite):
    for stem in ("basn0g08", "basi6a16", "basn3p08", "tbbn0g04", "z03n2c08"):
        png = (suite / f"{stem}.png").read_bytes()
        for offset, bit in ((0, 7), (3, 0), (7, 4)):
            yield Mutation(f"{stem}-signature-{offset}-{bit}", flip_bit(png, offset, bit))

        cuts = {0, 7, 8}
        for offset, kind, body in chunks(png):
            label = f"{stem}-{kind.decode()}-{offset}"
            crc = offset + 8 + len(body)
            cuts.update((offset, offset + 7))
            # libspng v0.7.4 treats EOF inside the IEND CRC as CRC_DISCARD.
            # Cut before and inside the IEND header for the differential test.
            if kind != b"IEND":
                cuts.update((crc, crc + 3))
            if body:
                middle = offset + 8 + len(body) // 2
                cuts.add(middle)
                if kind in (b"IHDR", b"IDAT", b"PLTE"):
                    yield Mutation(f"{label}-payload-bit", flip_bit(png, middle, 0))
            if kind in (b"IHDR", b"IDAT", b"IEND", b"PLTE"):
                yield Mutation(f"{label}-crc-bit", flip_bit(png, crc + 3, 0))

            if kind == b"IHDR":
                width, height = struct.unpack_from(">II", body)
                for name, w, h in (("zero-width", 0, height), ("zero-height", width, 0),
                                   ("high-bit-width", width | (1 << 31), height),
                                   ("extra-row", width, height + 1)):
                    new_body = struct.pack(">II", w, h) + body[8:]
                    yield Mutation(f"{label}-{name}", replace_chunk(png, offset, kind, new_body))
            if kind == b"IDAT":
                for name, size in (("past-eof", len(png)), ("high-bit-length", 1 << 31)):
                    wire = png[:offset] + struct.pack(">I", size) + png[offset + 4:]
                    yield Mutation(f"{label}-{name}", wire)

        for size in sorted(cuts):
            yield Mutation(f"{stem}-cut-{size}", png[:size])

    # A harmless ancillary chunk with bad CRC, before and after the pixel stream.
    png = (suite / "basn0g08.png").read_bytes()
    text = chunk(b"tEXt", b"Comment\x00suite runner")
    bad_text = flip_bit(text, len(text) - 1, 0)
    for label, offset in (("before-IDAT", 33), ("after-IDAT", len(png) - 12)):
        yield Mutation(f"ancillary-crc-{label}", png[:offset] + bad_text + png[offset:], "CrcMismatch")

    offset, kind, stream = next(part for part in chunks(png) if part[1] == b"IDAT")
    # Repair the enclosing CRC so the zlib trailer is the only corrupt part.
    for index in range(1, 5):
        broken = flip_bit(stream, len(stream) - index, 0)
        yield Mutation(f"adler-bit-{index}", replace_chunk(png, offset, kind, broken), "AdlerMismatch")
        yield Mutation(f"adler-cut-{index}", replace_chunk(png, offset, kind, stream[:-index]), "IdatTooShort")

    # A valid bit flip in a filtered sample with fresh Adler-32 and chunk CRC.
    filtered = zlib.decompress(stream)
    for bit in (0, 7):
        changed = zlib.compress(flip_bit(filtered, 1, bit))
        yield Mutation(f"valid-sample-bit-{bit}", replace_chunk(png, offset, kind, changed))

    # PNG Third Edition §11.3.1.1 requires masking the key to the IHDR depth.
    png = (suite / "tbbn0g04.png").read_bytes()
    depth = png[24]
    mask = (1 << depth) - 1
    offset, kind, body = next(part for part in chunks(png) if part[1] == b"tRNS")
    key = int.from_bytes(body, "big")
    for bit in (depth, 15):
        raised = key | (1 << bit)
        mutated = replace_chunk(png, offset, kind, raised.to_bytes(2, "big"))
        normalized = replace_chunk(png, offset, kind, (raised & mask).to_bytes(2, "big"))
        yield Mutation(f"grayscale-trns-high-bit-{bit}", mutated, masked=normalized)


@dataclass(frozen=True)
class Stream:
    name: str
    packed: bytes
    plain: bytes
    refusal: str = ""
    suffix: bytes = b""


def streams():
    # This corpus spans several 8 KiB reads and uses overlapping back-references
    # at compression levels 1–9. The second corpus gives stored blocks >8 KiB.
    overlap = b"A" * 24_000 + (b"Nitpick testing zlib " * 1024)
    rng = random.Random(3696034)
    noise = bytes(rng.randrange(256) for _ in range(20_000))
    for level in range(10):
        for name, plain in (("empty", b""), ("overlap", overlap), ("noise", noise)):
            packed = zlib.compress(plain, level)
            if name == "overlap":
                first_block = (packed[2] >> 1) & 3
                expected_block = 0 if level == 0 else 2
                if first_block != expected_block:
                    raise ValueError(f"zlib level {level}: wanted BTYPE {expected_block}, got {first_block}")
            yield Stream(f"level-{level}-{name}", packed, plain)

    fixed = zlib.compressobj(6, zlib.DEFLATED, zlib.MAX_WBITS, 8, zlib.Z_FIXED)
    packed = fixed.compress(overlap) + fixed.flush()
    if (packed[2] >> 1) & 3 != 1:
        raise ValueError("zlib Z_FIXED fixture has no initial fixed block")
    yield Stream("fixed-overlap", packed, overlap, suffix=b"\x00\xff\x42")
    yield Stream("bad-fcheck", flip_bit(packed, 1, 0), overlap, "BadZlibHeader")
    yield Stream("reserved-btype", bytes([packed[0], packed[1], packed[2] | 6]) + packed[3:],
                 overlap, "BadBlockType")
    for index in range(1, 5):
        yield Stream(f"bad-adler-{index}", flip_bit(packed, len(packed) - index, 0),
                     overlap, "AdlerMismatch")
    for size in (0, 1, 2, len(packed) // 2, len(packed) - 1):
        yield Stream(f"truncated-{size}", packed[:size], overlap, "TruncatedInput")

    stored = zlib.compress(noise, 0)
    yield Stream("stored-bad-nlen", flip_bit(stored, 5, 0), noise, "BadStoredLength")
    yield Stream("short-output-buffer", packed, overlap[:-1], "TruncatedInput")
    yield Stream("long-output-buffer", packed, overlap + b"\x00", "TruncatedInput")
