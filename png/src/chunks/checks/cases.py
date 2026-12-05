"""Build independent wire-format fixtures for the png_chunks part harness."""
from pathlib import Path
import random
import struct
import subprocess
import sys
import zlib

build = Path(sys.argv[1])
count = 0
sig = bytes.fromhex("89504e470d0a1a0a")


def chunk(tag, body=b""):
    wire = tag.encode("ascii") + body
    return struct.pack(">I", len(body)) + wire + struct.pack(">I", zlib.crc32(wire))


def damaged(wire):
    return wire[:-1] + bytes([wire[-1] ^ 1])


def header(w=1, h=1, depth=8, colour=2, interlace=0, compression=0, filt=0):
    return chunk("IHDR", struct.pack(">IIBBBBB", w, h, depth, colour, compression, filt, interlace))


end = chunk("IEND")
idat = chunk("IDAT", b"abc")
rgb = header()


def png(*parts, ih=rgb):
    return sig + ih + b"".join(parts) + end


def check(label, data, code=0, *, want=b"", mode="A"):
    global count
    source, expectation = build / "input", build / "expected"
    source.write_bytes(data)
    expectation.write_bytes(want)
    proc = subprocess.run([build / "check", source, expectation, mode], timeout=10)
    if proc.returncode != code:
        raise SystemExit(f"{label} ({mode}): expected {code}, got {proc.returncode}")
    count += 1


# Count row membership in the repeating 8x8 Adam7 diagram. Large dimensions
# use the multiplicity of each residue class, without allocating image data.
tile = ("16462646", "77777777", "56565656", "77777777",
        "36463646", "77777777", "56565656", "77777777")


def expected(w, h, depth, colour, interlace, *, plte=b"", samples=None, alpha=None, payload=b"abc"):
    bpp = depth * {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[colour]
    size = 0
    for y, row in enumerate(tile):
        rows = len(range(y, h, 8))
        widths = [0] * 8
        for x, label in enumerate(row):
            widths[int(label) if interlace else 0] += len(range(x, w, 8))
        size += rows * sum(1 + (n * bpp + 7) // 8 for n in widths if n)
    return (struct.pack(">IIBBBQH", w, h, depth, colour, interlace, size, len(plte) // 3)
            + plte + struct.pack(">B5H", int(samples is not None or alpha is not None),
                                 *(samples or (0, 0, 0, 0)), len(alpha or b"")) + (alpha or b"") + payload)


depths = {0: (1, 2, 4, 8, 16), 2: (8, 16), 3: (1, 2, 4, 8), 4: (8, 16), 6: (8, 16)}
palette = bytes.fromhex("15a6b717c8d9")
for colour, legal in depths.items():
    for depth in legal:
        pl = palette if colour == 3 else b""
        pre = [chunk("PLTE", pl)] if pl else []
        for interlace in (0, 1):
            for w, h in [(1, 1), (1, 7), (5, 1), (3, 5), (8, 8), (17, 13)]:
                fields = w, h, depth, colour, interlace
                check(f"IHDR {fields}", png(*pre, idat, ih=header(*fields)),
                      want=expected(*fields, plte=pl))
    for bad in set(range(18)) - set(legal):
        check(f"depth {colour}/{bad}", png(idat, ih=header(depth=bad, colour=colour)), 12)
for invalid in (1, 5, 7, 255):
    check("colour", png(idat, ih=header(colour=invalid)), 12)
for fields in (dict(w=0), dict(h=0), dict(w=2**31), dict(h=2**32-1),
               dict(filt=1), dict(compression=1), dict(interlace=2)):
    check(str(fields), png(idat, ih=header(**fields)), 12)
for w, h in [(2**24, 4), (4, 2**24), (8192, 8192)]:
    fields = w, h, 16, 6, 1
    check("inclusive limits", png(idat, ih=header(*fields)), want=expected(*fields))
for w, h in [(2**24 + 1, 1), (1, 2**24 + 1), (8192, 8193)]:
    check("default limits", png(idat, ih=header(w, h)), 13)
for w, h, code in [(5, 3, 0), (4, 4, 13), (6, 1, 13)]:
    check("caller limits", png(idat, ih=header(w, h)), code, mode="S")
check("widened limits", png(idat, ih=header(2**31-1, 1)), mode="H",
      want=expected(2**31-1, 1, 8, 2, 0))
for w, h in [(2**31-1, 2**31-1), (2**30, 2**30)]:
    check("unrepresentable size", png(idat, ih=header(w, h, 16, 6)), 13, mode="H")

for depth, colour, wire, samples in [(2, 0, b"\xff\xfd", (1, 0, 0, 0)),
                                     (16, 0, b"\xb3\x15", (0xb315, 0, 0, 0)),
                                     (8, 2, bytes.fromhex("ee33dd66ff99"), (0, 51, 102, 153)),
                                     (16, 2, bytes.fromhex("1234abcd9876"), (0, 0x1234, 0xabcd, 0x9876))]:
    fields = 1, 1, depth, colour, 0
    check("transparent sample", png(chunk("tRNS", wire), idat, ih=header(*fields)),
          want=expected(*fields, samples=samples))
for n, na in [(2, 0), (2, 1), (256, 256)]:
    pl = (bytes(range(256)) * 3)[:3*n]
    alpha = bytes(range(na))
    fields = 4, 3, 8, 3, 0
    check("indexed alpha", png(chunk("PLTE", pl), chunk("tRNS", alpha), idat, ih=header(*fields)),
          want=expected(*fields, plte=pl, alpha=alpha))
pchunk = chunk("PLTE", palette)
trns = chunk("tRNS", bytes(6))
check("missing PLTE", png(idat, ih=header(colour=3)), 19)
for body in (b"", b"1", bytes(769), bytes(771)):
    check("PLTE size", png(chunk("PLTE", body), idat), 16)
check("PLTE depth", png(chunk("PLTE", bytes(9)), idat, ih=header(depth=1, colour=3)), 16)
for colour in (0, 4):
    check("forbidden PLTE", png(pchunk, idat, ih=header(colour=colour)), 16)
for colour, n in [(0, 1), (2, 7), (4, 2), (6, 6), (3, 3)]:
    pre = [pchunk] if colour == 3 else []
    check("tRNS shape", png(*pre, chunk("tRNS", bytes(n)), idat, ih=header(colour=colour)), 16)
for first in (trns, chunk("bKGD", bytes(6))):
    check("late optional PLTE", png(first, pchunk, idat), 16)
check("early indexed tRNS", png(chunk("tRNS", b"a"), pchunk, idat, ih=header(colour=3)), 16)
check("empty indexed tRNS before PLTE", png(chunk("tRNS"), pchunk, idat, ih=header(colour=3)), 16)
check("invalid indexed background", png(pchunk, chunk("bKGD", b"\x02"), idat, ih=header(colour=3)), 16)
check("hIST without PLTE", png(chunk("hIST", bytes(4)), idat), 16)
check("hIST odd size", png(pchunk, chunk("hIST", bytes(5)), idat), 16)

profile = b"ICC\0\0" + zlib.compress(b"profile")
time = chunk("tIME", bytes.fromhex("07e80c04010203"))
early = {"cHRM": bytes(32), "gAMA": bytes.fromhex("0000b18f"), "sRGB": b"\x00",
         "iCCP": profile, "cICP": bytes.fromhex("01010001"), "mDCV": bytes(24),
         "cLLI": bytes(8), "sBIT": bytes([8]*3)}
before = {"pHYs": bytes(9), "eXIf": b"II*\0"+bytes(10), "oFFs": bytes(9), "bKGD": bytes(6)}
for name, body in {**early, **before}.items():
    c = chunk(name, body)
    extra = [chunk("cICP", early["cICP"])] if name == "mDCV" else []
    check(name, png(c, *extra, idat))
    check(name + " duplicate", png(c, c, idat), 17)
    check(name + " late", png(idat, c), 16)
    check(name + " size", png(chunk(name, b""), idat), 16)
    if name in early:
        check(name + " after PLTE", png(pchunk, c, idat), 16)
check("mDCV needs cICP", png(chunk("mDCV", bytes(24)), idat), 16)
for c in (pchunk, trns, rgb):
    check("duplicate", png(c, c, idat), 17)
check("duplicate histogram", png(pchunk, *[chunk("hIST", bytes(4))]*2, idat), 17)
for pre, post in [([time, time], []), ([time], [time]), ([], [time, time])]:
    check("duplicate tIME", png(*pre, idat, *post), 17)
for a in (chunk("tEXt", b"k\0"), chunk("zTXt", b"k\0\0" + zlib.compress(b"")),
          chunk("iTXt", b"k\0\0\0en\0key\0"), chunk("vpAg"), chunk("acTL"),
          chunk("fcTL"), chunk("fdAT")):
    check("repeatable on both sides", png(a, a, idat, a, a))
for name, body in [("tEXt", b"missing nul"), ("iTXt", b"k\0\0\0en\0x"),
                   ("zTXt", b"k\0\0"), ("sPLT", b"k\0\x08abc"), ("iCCP", bytes(8))]:
    check("variable shape", png(chunk(name, body), idat), 16)
def splt(name):
    return chunk("sPLT", name + b"\0\x10" + bytes(10))


names = [b"a"*k for k in range(1, 80)] + [f"palette {n}".encode() for n in range(150)]
random.Random(311).shuffle(names)
suggestions = b"".join(map(splt, names))
check("unique suggested palette names", png(suggestions, idat))
check("repeated suggested palette name", png(suggestions, splt(names[0]), idat), 17)
check("late sPLT", png(idat, splt(b"name")), 16)
for depth in (8, 16):
    empty = chunk("sPLT", b"name\0" + bytes([depth]))
    check(f"empty sPLT depth {depth}", png(empty, idat))
    check(f"duplicate empty sPLT depth {depth}", png(empty, splt(b"name"), idat), 17)
check("sPLT missing depth", png(chunk("sPLT", b"name\0"), idat), 16)
check("empty sPLT invalid depth", png(chunk("sPLT", b"name\0\x04"), idat), 16)

unknown = chunk("vpAg", bytes(range(256)))
data = bytes(range(256)) * 16
parts = [chunk("IDAT"), chunk("IDAT", data[:1]), chunk("IDAT"),
         chunk("IDAT", data[1:]), chunk("IDAT")]
for mode in ("A", "D", "P"):
    check("read or drain", png(unknown, *parts, time, unknown), mode=mode,
          want=expected(1, 1, 8, 2, 0, payload=data))
    for i in range(len(parts)):
        bad = parts.copy()
        bad[i] = damaged(bad[i])
        check("crc in split payload", png(*bad), 14, mode=mode)
    for tail in (unknown, time, end):
        check("crc in tail", png(idat, damaged(tail)), 14, mode=mode)
    check("no IEND", sig + rgb + idat + unknown, 20, mode=mode)
    check("resumed IDAT", png(idat, unknown, idat), 16, mode=mode)
check("immediate final-byte CRC", png(damaged(idat)), 14, mode="R")
check("resumed IDAT during pull", png(idat, unknown, idat), 16, mode="R")
check("bad CRC before resumption", png(idat, damaged(unknown), idat), 14, mode="R")
check("duplicate IEND", png(idat) + end, 17)
check("empty IDAT run", png(chunk("IDAT")*8), want=expected(1, 1, 8, 2, 0, payload=b""))
check("zero capacity at EOS", png(chunk("IDAT")*8), mode="Z")
check("zero capacity in payload", png(idat), 20, mode="Z")
for c in (pchunk, unknown, trns):
    check("pre-IDAT crc", png(damaged(c), idat), 14)
check("IHDR crc", png(idat, ih=damaged(rgb)), 14)
for pre in (True, False):
    for name, c, code in [("critical", chunk("VpAg"), 18),
                          ("reserved critical", chunk("PLtE"), 18),
                          ("reserved ancillary", chunk("gAmA"), 0),
                          ("reserved ancillary CRC", damaged(chunk("gAmA")), 14)]:
        check(name, png(c, idat) if pre else png(idat, c), code)
check("first chunk", png(idat, ih=unknown), 16)
check("missing IDAT", png(), 16)
check("IHDR length", png(idat, ih=chunk("IHDR", bytes(12))), 12)
check("IEND length", sig + rgb + idat + chunk("IEND", bytes(1)), 16)
check("trailing data", png(idat) + b"!", 16)
check("malformed type", png(chunk("v1Ag"), idat), 16)
for prefix in (sig, sig + rgb, sig + rgb + idat, sig + rgb + idat + unknown):
    check("oversized chunk", prefix + bytes.fromhex("80000000") + b"IDAT", 15)
check("maximum length is legal but absent", sig + rgb + bytes.fromhex("7fffffff") + b"IDAT", 20)
for i in range(8):
    s = bytearray(sig)
    s[i] ^= 128
    check("signature", bytes(s) + rgb + idat + end, 11)
complete = png(unknown, idat, time)
for cut in range(len(complete)):
    check("prefix " + str(cut), complete[:cut], 11 if cut < 8 else 20)
print(f"{count} cases passed")
