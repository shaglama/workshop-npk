#!/usr/bin/env python3
"""Seam cases for png_chunks (INTERFACES.md sections 3 and 5).

Every fixture is built here from the contract and the PNG specification, never
from the part's source.  Each case runs in its own process of seam_chunks, which
writes a text report; this file judges the report.  Case categories:

  contract  the contract (sections 1, 3, 5) fixes the outcome
  spec      the contract defers to the PNG specification / PLAN.md for it
  loose     the contract names no constant; any contract refusal is accepted

A trap, a signal, a timeout or an escaped error is always a failure.
"""
import os
import random
import resource
import struct
import subprocess
import sys
import tempfile
import zlib

SIG = b"\x89PNG\r\n\x1a\n"
CHUNK_ERRS = {"BadSignature", "BadIhdr", "OverLimit", "CrcMismatch", "ChunkTooLarge",
              "ChunkOrder", "DuplicateChunk", "UnknownCritical", "MissingPlte",
              "TruncatedInput"}
DEF_DIM, DEF_PIX = 1 << 24, 1 << 26

# ---------------------------------------------------------------- builders


def chunk(typ, data=b"", crc=None, length=None, crc_xor=0):
    if crc is None:
        crc = zlib.crc32(typ + data) & 0xFFFFFFFF
    crc ^= crc_xor
    ln = len(data) if length is None else length
    return struct.pack(">I", ln) + typ + data + struct.pack(">I", crc)


def ihdr_data(w, h, bd, ct, il=0, comp=0, filt=0):
    return struct.pack(">IIBBBBB", w, h, bd, ct, comp, filt, il)


def ihdr(w=1, h=1, bd=8, ct=0, il=0, **kw):
    return chunk(b"IHDR", ihdr_data(w, h, bd, ct, il, **kw))


def plte(n, base=0):
    return chunk(b"PLTE", plte_bytes(n, base))


def plte_bytes(n, base=0):
    return bytes((base + 3 * i + k * 37 + 11) & 0xFF for i in range(n) for k in range(3))


def idat(data):
    return chunk(b"IDAT", data)


IEND = chunk(b"IEND")


def rnd(n, seed):
    r = random.Random(seed)
    return bytes(r.randrange(256) for _ in range(n))


def png(*chunks, sig=SIG):
    return sig + b"".join(chunks)


VALID_COMBOS = [(0, 1), (0, 2), (0, 4), (0, 8), (0, 16), (2, 8), (2, 16),
                (3, 1), (3, 2), (3, 4), (3, 8), (4, 8), (4, 16), (6, 8), (6, 16)]


def simple(w=1, h=1, bd=8, ct=0, il=0, payload=b"\x00\x01\x02\x03", extra_before=(), extra_after=()):
    cs = [ihdr(w, h, bd, ct, il)]
    if ct == 3:
        cs.append(plte(1 << bd if bd < 8 else 4))
    cs += list(extra_before)
    cs.append(idat(payload))
    cs += list(extra_after)
    cs.append(IEND)
    return png(*cs)


# ------------------------------------------------------------------ cases

CASES = []   # (category, name, data, job, payload, check)


def job_of(max_dim=DEF_DIM, max_pix=DEF_PIX, stop=-1, sizes=(4096,), finish=1):
    return dict(max_dim=max_dim, max_pix=max_pix, stop=stop, sizes=list(sizes), finish=finish)


def add(cat, name, data, check, payload=b"", job=None, mem=256):
    CASES.append((cat, name, data, job or job_of(), payload, check, mem))


# checks take the parsed report r and return None or a problem string
class R:
    pass


def parse(text):
    r = R()
    r.errs = []          # (stage, name)
    r.ihdr = r.plte = r.trns = None
    r.idat = None        # (total, bad_at)
    r.flags = []
    r.finish_ok = False
    r.open_ok = False
    for line in text.splitlines():
        t = line.split()
        if not t:
            continue
        if t[0] == "open":
            if t[1] == "err":
                r.errs.append(("open", t[2]))
            else:
                r.open_ok = True
        elif t[0] == "ihdr":
            r.ihdr = tuple(int(x) for x in t[1:6])
        elif t[0] == "plte":
            n = int(t[1])
            r.plte = (n, tuple(int(x) for x in t[3:]))
        elif t[0] == "trns":
            r.trns = (int(t[1]), tuple(int(x) for x in t[2:7]), tuple(int(x) for x in t[8:]))
        elif t[0] == "idat":
            if t[1] == "ok":
                r.idat = (int(t[2]), int(t[3]))
            elif t[1] == "err":
                r.errs.append(("idat", t[2]))
                r.idat = (int(t[3]), None)
            else:
                r.flags.append(t[1])
        elif t[0] == "idatmatch":
            r.idat = (r.idat[0], int(t[1]))
        elif t[0] == "finish":
            if t[1] == "err":
                r.errs.append(("finish", t[2]))
            else:
                r.finish_ok = True
    return r


def OK(ihdr=None, plte=None, trns=None):
    def chk(r, payload, job):
        if r.errs:
            return "refused with %s, expected success" % (r.errs[0],)
        if r.flags:
            return "idat flags %s" % r.flags
        if not r.open_ok:
            return "open did not report ok"
        if ihdr is not None and r.ihdr != tuple(ihdr):
            return "ihdr %s != %s" % (r.ihdr, tuple(ihdr))
        if plte is not None and r.plte != plte:
            return "plte %s != %s" % (r.plte, plte)
        if trns is not None:
            present, samples, alpha = r.trns
            colour = r.ihdr[3]
            if not present:
                actual = ()
            elif colour == 0:
                actual = samples[:1]
            elif colour == 2:
                actual = samples[1:4]
            else:
                actual = (samples[4], alpha)
            if actual != trns:
                return "trns %s != %s" % (actual, trns)
        if job["stop"] != 0 and job["sizes"]:
            want = len(payload) if job["stop"] < 0 else min(len(payload), job["stop"])
            if r.idat is None:
                return "idat did not report any reads"
            if r.idat[0] != want:
                return "idat total %d != %d" % (r.idat[0], want)
            if r.idat[1] != -1:
                return "idat payload differs at byte %d" % r.idat[1]
        if job["finish"] and not r.finish_ok:
            return "finish did not report ok"
        return None
    return chk


def ERR(names, stage=None, before=None, check_payload=True):
    names = {names} if isinstance(names, str) else set(names)

    def chk(r, payload, job):
        if r.flags:
            return "idat flags %s" % r.flags
        if not r.errs:
            return "accepted, expected one of %s" % sorted(names)
        st, nm = r.errs[0]
        if nm not in names:
            return "refused with %s at %s, expected %s" % (nm, st, sorted(names))
        if stage is not None and st not in ((stage,) if isinstance(stage, str) else stage):
            return "refused at stage %s, expected %s" % (st, stage)
        if check_payload and st == "idat" and r.idat[1] != -1:
            return "payload delivered before the error differs at byte %d" % r.idat[1]
        if before is not None and st == "idat" and not before[0] <= r.idat[0] <= before[1]:
            return "delivered %d bytes before the error, expected %d to %d" % (r.idat[0], *before)
        return None
    return chk


ANY = ERR(CHUNK_ERRS)


# ---- A. signature ----------------------------------------------------------
base = simple()
add("contract", "baseline 1x1 gray8 accepted", base, OK(ihdr=(1, 1, 8, 0, 0)), b"\x00\x01\x02\x03")
for i in range(8):
    b = bytearray(base)
    b[i] ^= 0xFF
    add("contract", "signature byte %d corrupted" % i, bytes(b), ERR("BadSignature"))
    b = bytearray(base)
    b[i] ^= 0x01
    add("contract", "signature byte %d low bit flipped" % i, bytes(b), ERR("BadSignature"))
add("contract", "LF-translated signature", base[:5] + base[6:], ERR("BadSignature"))
add("contract", "text file", b"hello, this is not a PNG file at all\n" * 3, ERR("BadSignature"))
add("contract", "JPEG header", b"\xff\xd8\xff\xe0\x00\x10JFIF\x00\x01\x01" + bytes(40), ERR("BadSignature"))
add("contract", "signature only", SIG, ERR("TruncatedInput"))
for n in range(0, 8):
    add("loose", "input of %d signature bytes" % n, SIG[:n], ERR({"BadSignature", "TruncatedInput"}))

# ---- B. IHDR validation ------------------------------------------------------
for ct, bd in VALID_COMBOS:
    for il in (0, 1):
        add("contract", "IHDR ct%d bd%d interlace%d accepted" % (ct, bd, il),
            simple(5, 3, bd, ct, il), OK(ihdr=(5, 3, bd, ct, il)), b"\x00\x01\x02\x03")
add("contract", "IHDR width 0", png(ihdr(0, 1), idat(b"x"), IEND), ERR("BadIhdr"))
add("contract", "IHDR height 0", png(ihdr(1, 0), idat(b"x"), IEND), ERR("BadIhdr"))
add("contract", "IHDR width and height 0", png(ihdr(0, 0), idat(b"x"), IEND), ERR("BadIhdr"))
for bd in (0, 3, 5, 6, 7, 9, 12, 15, 17, 24, 32, 255):
    add("contract", "IHDR bit depth %d" % bd, png(ihdr(1, 1, bd, 0), idat(b"x"), IEND), ERR("BadIhdr"))
for ct in (1, 5, 7, 8, 9, 16, 255):
    add("contract", "IHDR colour type %d" % ct, png(ihdr(1, 1, 8, ct), idat(b"x"), IEND), ERR("BadIhdr"))
for ct, bds in ((2, (1, 2, 4)), (3, (16,)), (4, (1, 2, 4)), (6, (1, 2, 4))):
    for bd in bds:
        cs = [ihdr(1, 1, bd, ct)]
        if ct == 3:
            cs.append(plte(2))
        add("contract", "IHDR ct%d with bit depth %d" % (ct, bd), png(*cs, idat(b"x"), IEND), ERR("BadIhdr"))
for comp in (1, 2, 255):
    add("contract", "IHDR compression method %d" % comp, png(ihdr(1, 1, 8, 0, comp=comp), idat(b"x"), IEND), ERR("BadIhdr"))
for filt in (1, 2, 255):
    add("contract", "IHDR filter method %d" % filt, png(ihdr(1, 1, 8, 0, filt=filt), idat(b"x"), IEND), ERR("BadIhdr"))
for il in (2, 3, 255):
    add("contract", "IHDR interlace method %d" % il, png(ihdr(1, 1, 8, 0, il), idat(b"x"), IEND), ERR("BadIhdr"))
for w in (1 << 31, 0xFFFFFFFF, 0x80000001):
    add("loose", "IHDR width 0x%X (over the spec's 2^31-1)" % w,
        png(chunk(b"IHDR", ihdr_data(w, 1, 8, 0)), idat(b"x"), IEND), ERR({"BadIhdr", "OverLimit"}))
    add("loose", "IHDR height 0x%X (over the spec's 2^31-1)" % w,
        png(chunk(b"IHDR", ihdr_data(1, w, 8, 0)), idat(b"x"), IEND), ERR({"BadIhdr", "OverLimit"}))
for ln in (0, 5, 12, 14, 20, 25):
    d = (ihdr_data(1, 1, 8, 0) + bytes(30))[:ln] if ln > 13 else ihdr_data(1, 1, 8, 0)[:ln]
    add("spec", "IHDR chunk of %d bytes" % ln, png(chunk(b"IHDR", d), idat(b"x"), IEND), ERR("BadIhdr"))
add("loose", "first chunk is tEXt, no IHDR", png(chunk(b"tEXt", b"a\0b"), ihdr(), idat(b"x"), IEND),
    ERR({"BadIhdr", "ChunkOrder"}))
add("loose", "first chunk is IDAT, no IHDR", png(idat(b"x"), IEND), ERR({"BadIhdr", "ChunkOrder"}))
add("loose", "first chunk is IEND", png(IEND), ERR({"BadIhdr", "ChunkOrder"}))
add("loose", "IHDR twice", png(ihdr(), ihdr(), idat(b"x"), IEND), ERR({"DuplicateChunk", "ChunkOrder"}))
add("loose", "IHDR after PLTE", png(ihdr(1, 1, 8, 2), plte(2), ihdr(1, 1, 8, 2), idat(b"x"), IEND),
    ERR({"DuplicateChunk", "ChunkOrder"}))

# ---- C. limits, refused before anything is allocated ----------------------------
tail = [idat(b"abc"), IEND]


def dims(w, h, bd=8, ct=0, il=0):
    return png(ihdr(w, h, bd, ct, il), *tail)


for w, h, ok in ((1 << 24, 1, True), ((1 << 24) + 1, 1, False), (1, 1 << 24, True), (1, (1 << 24) + 1, False),
                 (8192, 8192, True), (8193, 8192, False), (8192, 8193, False), (1 << 24, 4, True),
                 (1 << 24, 5, False), (1 << 24, 1 << 24, False), ((1 << 31) - 1, 1, False),
                 (1, (1 << 31) - 1, False), ((1 << 31) - 1, (1 << 31) - 1, False),
                 (67108864, 1, False), (1, 67108864, False), (16384, 4096, True), (16385, 4096, False),
                 (4096, 16384, True), (4096, 16385, False)):
    name = "default limits %dx%d" % (w, h)
    if ok:
        add("contract", name + " accepted", dims(w, h), OK(ihdr=(w, h, 8, 0, 0)), b"abc", mem=64)
    else:
        add("contract", name + " refused", dims(w, h), ERR("OverLimit", stage="open"), mem=64)
    add("contract", name + " 16-bit RGBA, interlaced", dims(w, h, 16, 6, 1),
        OK(ihdr=(w, h, 16, 6, 1)) if ok else ERR("OverLimit", stage="open"), b"abc", mem=64)
for w, h, ok, md, mp in ((100, 1, True, 100, 1 << 40), (101, 1, False, 100, 1 << 40), (1, 100, True, 100, 1 << 40),
                         (1, 101, False, 100, 1 << 40), (10, 5, True, 1000, 50), (10, 6, False, 1000, 50),
                         (50, 1, True, 1000, 50), (51, 1, False, 1000, 50), (1, 1, True, 1, 1), (2, 1, False, 1, 1),
                         (1, 2, False, 1, 1), (1000, 1000, True, 1000, 1000000), (1000, 1001, False, 1000, 1000000),
                         (1 << 24, 1 << 24, True, 1 << 24, 1 << 48), ((1 << 31) - 1, 1, True, (1 << 31) - 1, 1 << 40),
                         (65536, 65537, True, 65537, 65536 * 65537),
                         (65536, 65537, False, 65537, 65536 * 65537 - 1),
                         (1 << 25, 1, True, 1 << 26, 1 << 26), ((1 << 25) + 1, 1, False, 1 << 25, 1 << 40)):
    name = "limits max_dim=%d max_pixels=%d, %dx%d" % (md, mp, w, h)
    add("contract", name + (" accepted" if ok else " refused"), dims(w, h),
        OK(ihdr=(w, h, 8, 0, 0)) if ok else ERR("OverLimit", stage="open"), b"abc",
        job=job_of(max_dim=md, max_pix=mp), mem=64)
add("spec", "over-limit IHDR with nothing after it", png(ihdr(1 << 24, 1 << 24)), ERR("OverLimit", stage="open"), mem=64)
add("spec", "over-limit IHDR followed by garbage", png(ihdr(1 << 24, 1 << 24), b"\xde\xad\xbe\xef" * 8),
    ERR("OverLimit", stage="open"), mem=64)
add("spec", "over-limit palette image, PLTE follows", png(ihdr(1 << 20, 1 << 20, 8, 3), plte(4), *tail),
    ERR("OverLimit", stage="open"), mem=64)

# ---- D. CRC failure on any chunk -------------------------------------------------
def with_bad(which, how):
    """A 4x4 palette image with many chunks; chunk `which` gets a damaged CRC
    (how == 'crc') or a flipped data bit (how == 'data')."""
    names = ["IHDR", "gAMA", "PLTE", "tRNS", "tEXt", "zzZz", "IDAT1", "IDAT2", "IDAT3e", "IDAT4", "tIME", "tEXt2", "IEND"]
    items = {
        "IHDR": (b"IHDR", ihdr_data(4, 4, 8, 3)),
        "PLTE": (b"PLTE", plte_bytes(4)),
        "tRNS": (b"tRNS", bytes([255, 128])),
        "gAMA": (b"gAMA", struct.pack(">I", 45455)),
        "tEXt": (b"tEXt", b"Title\0hello"),
        "zzZz": (b"zzZz", b"private ancillary"),
        "IDAT1": (b"IDAT", rnd(40, 1)),
        "IDAT2": (b"IDAT", rnd(25, 2)),
        "IDAT3e": (b"IDAT", b""),
        "IDAT4": (b"IDAT", rnd(7, 3)),
        "tIME": (b"tIME", struct.pack(">HBBBBB", 2026, 12, 4, 22, 55, 1)),
        "tEXt2": (b"tEXt", b"Comment\0after the image"),
        "IEND": (b"IEND", b""),
    }
    out = []
    payload = bytearray()
    for nm in names:
        typ, d = items[nm]
        if nm == which:
            if how == "crc":
                out.append(chunk(typ, d, crc_xor=0x00000100))
            elif how == "crcLow":
                out.append(chunk(typ, d, crc_xor=0x00000001))
            elif how == "crcHigh":
                out.append(chunk(typ, d, crc_xor=0x80000000))
            elif how == "dataonly":
                out.append(chunk(typ, d, crc=zlib.crc32(d) & 0xFFFFFFFF))
            elif how == "data":
                dd = bytearray(d)
                if dd:
                    dd[len(dd) // 2] ^= 0x10
                    crc = zlib.crc32(typ + d)
                    d = bytes(dd)
                    out.append(chunk(typ, d, crc=crc))
                else:
                    out.append(chunk(typ, d, crc_xor=0x10))
        else:
            out.append(chunk(typ, d))
        if typ == b"IDAT":
            payload.extend(d)
    return png(*out), bytes(payload)


GOOD_FULL, GOOD_PAYLOAD = with_bad("none", "crc")
add("contract", "many-chunk baseline accepted", GOOD_FULL, OK(ihdr=(4, 4, 8, 3, 0)), GOOD_PAYLOAD)
for which, stage in (("IHDR", "open"), ("PLTE", "open"), ("tRNS", "open"), ("gAMA", "open"), ("tEXt", "open"),
                     ("zzZz", "open"), ("IDAT1", "idat"), ("IDAT2", "idat"), ("IDAT3e", "idat"),
                     ("tIME", "finish"), ("tEXt2", "finish"), ("IEND", "finish")):
    for how in ("crc", "crcLow", "crcHigh", "dataonly", "data"):
        data, pay = with_bad(which, how)
        add("contract", "bad CRC in %s (%s), full drain" % (which, how), data, ERR("CrcMismatch", stage=stage), pay)
for which in ("IDAT1", "IDAT2", "IDAT3e", "tIME", "tEXt2", "IEND"):
    data, pay = with_bad(which, "crc")
    add("contract", "bad CRC in %s, IDAT never pulled, finish only" % which, data,
        ERR("CrcMismatch", stage="finish"), pay, job=job_of(stop=0))
    add("contract", "bad CRC in %s, IDAT pulled 1 byte then finish" % which, data,
        ERR("CrcMismatch", stage="finish"), pay, job=job_of(stop=1))
data, pay = with_bad("IDAT2", "crc")
add("contract", "bad CRC in IDAT2 surfaces on read before any later chunk", data,
    ERR("CrcMismatch", stage="idat", before=(40, 65)), pay, job=job_of(sizes=(1,)))
data, pay = with_bad("IDAT1", "crc")
add("contract", "bad CRC in IDAT1: not more than IDAT1's bytes before the error", data,
    ERR("CrcMismatch", stage="idat", before=(0, 40)), pay, job=job_of(sizes=(1,)))
data, pay = with_bad("IDAT1", "data")
add("contract", "flipped data bit in IDAT1: not more than IDAT1's bytes before the error", data,
    ERR("CrcMismatch", stage="idat", before=(0, 40)), pay, job=job_of(sizes=(1000,)))

# ---- E. ordering, duplicates, critical chunks -------------------------------------
P4 = plte(4)
TRN3 = chunk(b"tRNS", bytes([255, 0]))
GAMA = chunk(b"gAMA", struct.pack(">I", 45455))
pal = lambda *mid, after=(): png(ihdr(2, 2, 8, 3), *mid, idat(b"abc"), *after, IEND)
add("contract", "PLTE twice", pal(P4, P4), ERR("DuplicateChunk", stage="open"))
add("contract", "PLTE twice with tRNS between", pal(P4, TRN3, P4), ERR({"DuplicateChunk", "ChunkOrder"}, stage="open"))
add("contract", "tRNS twice (palette)", pal(P4, TRN3, TRN3), ERR("DuplicateChunk", stage="open"))
add("contract", "tRNS twice (gray)", png(ihdr(), chunk(b"tRNS", b"\0\5"), chunk(b"tRNS", b"\0\5"), idat(b"abc"), IEND),
    ERR("DuplicateChunk", stage="open"))
add("contract", "palette tRNS before PLTE", pal(TRN3, P4), ERR("ChunkOrder", stage="open"))
add("contract", "RGB tRNS before (suggested) PLTE",
    png(ihdr(1, 1, 8, 2), chunk(b"tRNS", bytes(6)), P4, idat(b"abc"), IEND), ERR("ChunkOrder", stage="open"))
add("contract", "colour type 3 without PLTE", png(ihdr(2, 2, 8, 3), idat(b"abc"), IEND), ERR("MissingPlte", stage="open"))
add("contract", "colour type 3 with tRNS but no PLTE", png(ihdr(2, 2, 8, 3), TRN3, idat(b"abc"), IEND), ERR({"MissingPlte", "ChunkOrder"}, stage="open"))
add("contract", "colour type 3, PLTE only after the IDAT", png(ihdr(2, 2, 8, 3), idat(b"abc"), P4, IEND), ERR("MissingPlte", stage="open"))
add("contract", "colour type 3, PLTE present", pal(P4), OK(ihdr=(2, 2, 8, 3, 0), plte=(4, tuple(plte_bytes(4)))), b"abc")
for t in (b"ABCD", b"AbCd", b"QRSt", b"ZZZZ"):
    nm = t.decode()
    add("contract", "unknown critical chunk %s before IDAT" % nm, png(ihdr(), chunk(t, b"data"), idat(b"abc"), IEND),
        ERR("UnknownCritical", stage="open"))
    add("contract", "unknown critical chunk %s between IDATs" % nm,
        png(ihdr(), idat(b"abc"), chunk(t, b"data"), idat(b"def"), IEND), ERR({"UnknownCritical", "ChunkOrder"}))
    add("contract", "unknown critical chunk %s after IDAT" % nm,
        png(ihdr(), idat(b"abc"), chunk(t, b"data"), IEND), ERR("UnknownCritical"), b"abc")
    add("contract", "unknown critical chunk %s empty, before IDAT" % nm, png(ihdr(), chunk(t, b""), idat(b"abc"), IEND),
        ERR("UnknownCritical", stage="open"))
for t in (b"zzZz", b"abCD", b"prVt", b"xxXx", b"teSt"):
    add("contract", "unknown ancillary chunk %s before IDAT skipped" % t.decode(),
        png(ihdr(), chunk(t, b"data" * 10), idat(b"abc"), IEND), OK(), b"abc")
    add("contract", "unknown ancillary chunk %s after IDAT skipped" % t.decode(),
        png(ihdr(), idat(b"abc"), chunk(t, b"data" * 10), IEND), OK(), b"abc")
add("contract", "several unknown ancillary chunks of the same type",
    png(ihdr(), chunk(b"zzZz", b"1"), chunk(b"zzZz", b"2"), chunk(b"zzZz", b""), idat(b"abc"), IEND), OK(), b"abc")
add("contract", "three tEXt, one zTXt, one iTXt",
    png(ihdr(), chunk(b"tEXt", b"a\0b"), chunk(b"tEXt", b"c\0d"), chunk(b"zTXt", b"k\0\0xx"), chunk(b"iTXt", b"k\0\0\0\0\0t"),
        chunk(b"tEXt", b"e\0f"), idat(b"abc"), IEND), OK(), b"abc")
add("contract", "APNG chunks skipped around first-frame IDAT (PLAN decision 2)",
    png(ihdr(2, 2), chunk(b"acTL", struct.pack(">II", 2, 0)), chunk(b"fcTL", bytes(26)), idat(b"frame0"),
        chunk(b"fcTL", bytes(26)), chunk(b"fdAT", b"\0\0\0\1frame1"), IEND),
    OK(ihdr=(2, 2, 8, 0, 0)), b"frame0")
for t in ("gAMA", "pHYs", "tIME", "cHRM", "sRGB", "sBIT", "iCCP", "bKGD"):
    body = {"gAMA": bytes(4), "pHYs": bytes(9), "tIME": bytes(7), "cHRM": bytes(32), "sRGB": b"\0",
            "sBIT": b"\x08", "iCCP": b"p\0\0xx", "bKGD": b"\0\5"}[t]
    add("spec", "%s twice" % t, png(ihdr(), chunk(t.encode(), body), chunk(t.encode(), body), idat(b"abc"), IEND),
        ERR("DuplicateChunk"))
    add("spec", "%s once accepted" % t, png(ihdr(), chunk(t.encode(), body), idat(b"abc"), IEND), OK(), b"abc")
for t, body in (("gAMA", bytes(4)), ("cHRM", bytes(32)), ("sRGB", b"\0"), ("sBIT", bytes(3)), ("iCCP", b"p\0\0xx")):
    add("spec", "%s after PLTE" % t, png(ihdr(1, 1, 8, 2), P4, chunk(t.encode(), body), idat(b"abc"), IEND),
        ERR("ChunkOrder", stage="open"))
    add("spec", "%s after IDAT" % t, png(ihdr(), idat(b"abc"), chunk(t.encode(), body), IEND), ERR("ChunkOrder"))
add("spec", "pHYs after IDAT", png(ihdr(), idat(b"abc"), chunk(b"pHYs", bytes(9)), IEND), ERR("ChunkOrder"))
add("spec", "bKGD before PLTE (palette image)", pal(chunk(b"bKGD", b"\0"), P4), ERR("ChunkOrder", stage="open"))
add("spec", "bKGD after PLTE (palette image)", pal(P4, chunk(b"bKGD", b"\0")), OK(), b"abc")
add("spec", "hIST before PLTE", pal(chunk(b"hIST", bytes(8)), P4), ERR("ChunkOrder", stage="open"))
add("spec", "hIST after PLTE", pal(P4, chunk(b"hIST", bytes(8))), OK(), b"abc")
add("spec", "tIME and tEXt after IDAT accepted",
    png(ihdr(), idat(b"abc"), chunk(b"tIME", bytes(7)), chunk(b"tEXt", b"a\0b"), IEND), OK(), b"abc")
add("spec", "PLTE after IDAT (RGB image)", png(ihdr(1, 1, 8, 2), idat(b"abc"), P4, IEND), ERR("ChunkOrder"))
add("spec", "tRNS after IDAT", png(ihdr(), idat(b"abc"), chunk(b"tRNS", b"\0\5"), IEND), ERR("ChunkOrder"))
add("contract", "IDAT, tEXt, IDAT", png(ihdr(), idat(b"abc"), chunk(b"tEXt", b"a\0b"), idat(b"def"), IEND), ERR("ChunkOrder"), b"abc")
add("contract", "IDAT, IDAT, unknown ancillary, IDAT", png(ihdr(), idat(b"abc"), idat(b"def"), chunk(b"zzZz", b"x"), idat(b"ghi"), IEND),
    ERR("ChunkOrder"), b"abcdef")
add("contract", "IDAT, IEND, IDAT", png(ihdr(), idat(b"abc"), IEND, idat(b"def")),
    ERR({"ChunkOrder", "UnknownCritical", "TruncatedInput", "DuplicateChunk"}), b"abc")
add("loose", "no IDAT at all", png(ihdr(), IEND), ANY)
add("loose", "palette image: PLTE then IEND", png(ihdr(1, 1, 8, 3), P4, IEND), ANY)
add("loose", "IDAT chunks interrupted by PLTE", png(ihdr(1, 1, 8, 2), idat(b"abc"), P4, idat(b"def"), IEND), ANY)
add("contract", "no IEND", png(ihdr(), idat(b"abc")), ERR("TruncatedInput"), b"abc")
add("contract", "no IEND after an early stop", png(ihdr(), idat(b"abc")),
    ERR("TruncatedInput", stage="finish"), b"abc", job=job_of(stop=1))
add("contract", "no IEND, trailing unknown ancillary", png(ihdr(), idat(b"abc"), chunk(b"zzZz", b"x")), ERR("TruncatedInput"), b"abc")

# ---- F. chunk length field -------------------------------------------------------
for ln in (1 << 31, (1 << 31) + 1, 0xFFFFFFFE, 0xFFFFFFFF):
    h = hex(ln)
    add("contract", "unknown ancillary of length %s before IDAT" % h,
        png(ihdr(), chunk(b"zzZz", b"abc", length=ln), idat(b"abc"), IEND), ERR("ChunkTooLarge", stage="open"), mem=64)
    add("contract", "tEXt of length %s before IDAT, file ends" % h,
        png(ihdr(), chunk(b"tEXt", b"abc", length=ln)), ERR("ChunkTooLarge", stage="open"), mem=64)
    add("contract", "PLTE of length %s" % h, png(ihdr(1, 1, 8, 2), chunk(b"PLTE", plte_bytes(4), length=ln), idat(b"abc"), IEND),
        ERR({"ChunkTooLarge", "BadIhdr", "ChunkOrder"}, stage="open"), mem=64)
    add("contract", "second IDAT of length %s" % h, png(ihdr(), idat(b"abc"), chunk(b"IDAT", b"def", length=ln), IEND),
        ERR("ChunkTooLarge", stage="idat"), b"abc", mem=64)
    add("contract", "first IDAT of length %s" % h, png(ihdr(), chunk(b"IDAT", b"def", length=ln), IEND),
        ERR("ChunkTooLarge", stage=("open", "idat")), mem=64)
    add("contract", "chunk of length %s after the IDATs" % h,
        png(ihdr(), idat(b"abc"), chunk(b"zzZz", b"def", length=ln), IEND),
        ERR("ChunkTooLarge", stage=("idat", "finish")), b"abc", mem=64)
    add("contract", "IEND of length %s" % h, png(ihdr(), idat(b"abc"), chunk(b"IEND", b"", length=ln)),
        ERR({"ChunkTooLarge", "TruncatedInput"}), b"abc", mem=64)
    add("loose", "IHDR of length %s" % h, png(chunk(b"IHDR", ihdr_data(1, 1, 8, 0), length=ln), idat(b"abc"), IEND),
        ERR({"ChunkTooLarge", "BadIhdr"}), mem=64)
for ln in ((1 << 31) - 1, (1 << 31) - 2, 1 << 30, 1 << 24, 70000):
    h = hex(ln)
    add("contract", "unknown ancillary claims %s bytes, file is short" % h,
        png(ihdr(), chunk(b"zzZz", b"abc", length=ln), idat(b"abc"), IEND), ERR("TruncatedInput", stage="open"), mem=64)
    add("contract", "IDAT claims %s bytes, file is short" % h, png(ihdr(), chunk(b"IDAT", b"abcdef", length=ln)),
        ERR("TruncatedInput", stage="idat"), b"abcdef", mem=64)
    add("contract", "chunk after IDAT claims %s bytes, file is short" % h,
        png(ihdr(), idat(b"abc"), chunk(b"zzZz", b"abc", length=ln), IEND),
        ERR("TruncatedInput", stage=("idat", "finish")), b"abc", mem=64)
    add("contract", "PLTE claims %s bytes, file is short" % h, png(ihdr(1, 1, 8, 2), chunk(b"PLTE", plte_bytes(4), length=ln), idat(b"abc"), IEND),
        ERR({"TruncatedInput", "BadIhdr"}, stage="open"), mem=64)

# ---- G. PLTE and tRNS parsing -----------------------------------------------------
for ct, bd, n in [(3, 8, 1), (3, 8, 2), (3, 8, 100), (3, 8, 255), (3, 8, 256), (3, 4, 1), (3, 4, 16), (3, 2, 4),
                  (3, 2, 1), (3, 1, 1), (3, 1, 2), (2, 8, 1), (2, 8, 256), (6, 8, 7), (2, 16, 3), (6, 16, 256)]:
    d = plte_bytes(n, base=n)
    add("contract", "PLTE ct%d bd%d with %d entries parsed" % (ct, bd, n),
        png(ihdr(3, 3, bd, ct), chunk(b"PLTE", d), idat(b"abc"), IEND),
        OK(ihdr=(3, 3, bd, ct, 0), plte=(n, tuple(d))), b"abc")
add("contract", "no PLTE reports no entries", png(ihdr(), idat(b"abc"), IEND), OK(plte=(0, ())), b"abc")
for ct, bd, ln in [(3, 8, 0), (3, 8, 1), (3, 8, 2), (3, 8, 4), (3, 8, 767), (3, 8, 769), (3, 8, 770), (3, 8, 771), (3, 8, 1536),
                   (3, 8, 100000), (3, 1, 9), (3, 1, 6), (3, 2, 15), (3, 2, 18), (3, 4, 51), (3, 4, 48 + 3),
                   (2, 8, 0), (2, 8, 5), (2, 8, 771), (6, 8, 1000), (2, 16, 769)]:
    ok = ln % 3 == 0 and 1 <= ln // 3 <= min(256, 1 << bd if ct == 3 else 256)
    if ok:
        continue
    add("spec", "PLTE of %d bytes, ct%d bd%d" % (ln, ct, bd),
        png(ihdr(3, 3, bd, ct), chunk(b"PLTE", bytes(ln)), idat(b"abc"), IEND), ANY, mem=64)
for ct, bd in ((0, 8), (0, 16), (4, 8), (4, 16), (0, 1)):
    add("spec", "PLTE in colour type %d bd%d" % (ct, bd), png(ihdr(3, 3, bd, ct), P4, idat(b"abc"), IEND), ANY)
for ct, bd, n, na in [(3, 8, 4, 1), (3, 8, 4, 2), (3, 8, 4, 4), (3, 8, 256, 256), (3, 8, 256, 100), (3, 1, 2, 1), (3, 4, 16, 16),
                      (3, 2, 4, 3)]:
    al = bytes((7 * i + 3) & 0xFF for i in range(na))
    add("contract", "tRNS palette, %d alpha entries of %d palette entries" % (na, n),
        png(ihdr(3, 3, bd, 3), chunk(b"PLTE", plte_bytes(n)), chunk(b"tRNS", al), idat(b"abc"), IEND),
        OK(trns=(na, tuple(al))), b"abc")
for n, na in ((4, 5), (4, 256), (2, 3), (1, 2), (200, 201)):
    add("spec", "tRNS palette, %d alpha entries for %d palette entries" % (na, n),
        png(ihdr(3, 3, 8, 3), chunk(b"PLTE", plte_bytes(n)), chunk(b"tRNS", bytes(na)), idat(b"abc"), IEND), ANY)
add("spec", "tRNS palette, 257 alpha entries", png(ihdr(3, 3, 8, 3), chunk(b"PLTE", plte_bytes(256)), chunk(b"tRNS", bytes(257)), idat(b"abc"), IEND), ANY)
for bd, v in ((1, 1), (2, 3), (4, 9), (8, 77), (8, 255), (16, 0x1234), (16, 0xFFFF), (16, 0), (8, 0)):
    add("contract", "tRNS gray bd%d value %d" % (bd, v),
        png(ihdr(3, 3, bd, 0), chunk(b"tRNS", struct.pack(">H", v)), idat(b"abc"), IEND),
        OK(trns=(v,)), b"abc")
for bd, rgb in ((8, (1, 2, 3)), (8, (255, 0, 128)), (16, (0x1234, 0xABCD, 0xFFFF)), (16, (0, 0, 0)), (16, (1, 256, 257))):
    add("contract", "tRNS RGB bd%d %s" % (bd, rgb),
        png(ihdr(3, 3, bd, 2), chunk(b"tRNS", struct.pack(">HHH", *rgb)), idat(b"abc"), IEND),
        OK(trns=rgb), b"abc")
add("contract", "no tRNS reports not present", png(ihdr(), idat(b"abc"), IEND), OK(trns=()), b"abc")
for ln in (0, 1, 3, 4, 6):
    add("spec", "tRNS of %d bytes for gray" % ln, png(ihdr(3, 3, 8, 0), chunk(b"tRNS", bytes(ln)), idat(b"abc"), IEND), ANY)
for ln in (0, 1, 2, 4, 5, 7, 8):
    add("spec", "tRNS of %d bytes for RGB" % ln, png(ihdr(3, 3, 8, 2), chunk(b"tRNS", bytes(ln)), idat(b"abc"), IEND), ANY)
for ct in (4, 6):
    for ln in (0, 1, 2, 6):
        add("spec", "tRNS of %d bytes in colour type %d" % (ln, ct),
            png(ihdr(3, 3, 8, ct), chunk(b"tRNS", bytes(ln)), idat(b"abc"), IEND), ANY)

# ---- H. idat_next across chunk boundaries with short reads ---------------------------
def idats(parts):
    return png(ihdr(2, 2), *[idat(p) for p in parts], IEND), b"".join(parts)


SIZESETS = [(1,), (2,), (3,), (5,), (7,), (64,), (99,), (100,), (101,), (251,), (355,), (1000,), (4096,), (8192,), (65536,),
            (1, 2, 3, 4, 5), (100, 1, 250, 3), (1000, 1), (3, 1, 1, 7000)]
PARTS = [rnd(100, 11), b"", rnd(1, 12), rnd(250, 13), b"", b"", rnd(3, 14), rnd(1000, 15)]
d, p = idats(PARTS)
for sz in SIZESETS:
    add("contract", "IDAT chunks 100,0,1,250,0,0,3,1000, reads of %s" % (sz,), d, OK(), p, job=job_of(sizes=sz))
    add("contract", "same read sizes %s, stop after 50 bytes then finish" % (sz,), d, OK(), p,
        job=job_of(sizes=sz, stop=50))
single = [rnd(300, 21)]
d, p = idats(single)
for sz in ((1,), (299,), (300,), (301,), (7,), (65536,)):
    add("contract", "one IDAT of 300 bytes, reads of %s" % (sz,), d, OK(), p, job=job_of(sizes=sz))
d, p = idats([b""])
add("contract", "one empty IDAT", d, OK(), p, job=job_of(sizes=(1,)))
add("contract", "one empty IDAT, big read", d, OK(), p, job=job_of(sizes=(4096,)))
d, p = idats([b"", b"", b""])
add("contract", "three empty IDATs", d, OK(), p, job=job_of(sizes=(1,)))
d, p = idats([b"", rnd(10, 31)])
add("contract", "empty IDAT first", d, OK(), p, job=job_of(sizes=(4,)))
d, p = idats([rnd(10, 32), b""])
add("contract", "empty IDAT last", d, OK(), p, job=job_of(sizes=(4,)))
d, p = idats([b"", rnd(10, 33), b"", b"", rnd(10, 34), b""])
for sz in ((1,), (3,), (10,), (11,), (20,), (64,)):
    add("contract", "empty IDATs among two chunks of 10, reads of %s" % (sz,), d, OK(), p, job=job_of(sizes=sz))
parts = [rnd(8192, 41), rnd(70000, 42), rnd(1, 43), rnd(8191, 44), rnd(8193, 45), rnd(65536, 46)]
d, p = idats(parts)
for sz in ((65536,), (8192,), (1000,), (4097,), (8191, 8193), (65536, 1), (2999,)):
    add("contract", "large IDAT chunks (%d bytes), reads of %s" % (len(p), sz), d, OK(), p, job=job_of(sizes=sz))
d, p = idats([rnd(5, 51)] * 400)
add("contract", "400 IDAT chunks of 5 bytes, reads of 1", d, OK(), p, job=job_of(sizes=(1,)))
add("contract", "400 IDAT chunks of 5 bytes, reads of 7", d, OK(), p, job=job_of(sizes=(7,)))
add("contract", "400 IDAT chunks of 5 bytes, reads of 4096", d, OK(), p, job=job_of(sizes=(4096,)))
add("contract", "400 IDAT chunks of 5 bytes, reads of 1 stopped after 3 bytes", d, OK(), p, job=job_of(sizes=(1,), stop=3))
d, p = idats([rnd(20, 61), rnd(20, 62), rnd(20, 63)])
for stop in (0, 1, 19, 20, 21, 39, 40, 41, 59, 60):
    add("contract", "three IDATs of 20, stopped after %d bytes, finish" % stop, d, OK(), p, job=job_of(sizes=(1,), stop=stop))
    add("contract", "three IDATs of 20, stopped after %d bytes, reads of 7, finish" % stop, d, OK(), p, job=job_of(sizes=(7,), stop=stop))
add("contract", "IDAT followed by unknown ancillary then IEND: exhausted at the ancillary",
    png(ihdr(2, 2), idat(b"abc"), idat(b"def"), chunk(b"tEXt", b"a\0b"), IEND), OK(), b"abcdef", job=job_of(sizes=(2,)))
add("contract", "no finish call needed for the drain itself", idats([rnd(30, 71)])[0], OK(), idats([rnd(30, 71)])[1],
    job=job_of(sizes=(4,), finish=0))

# ---- I. truncation and single-bit damage of a small file --------------------------------
SMALL_PAY = rnd(30, 81) + rnd(9, 82)
SMALL = png(ihdr(4, 4, 8, 3), GAMA, chunk(b"PLTE", plte_bytes(4)), chunk(b"tRNS", bytes([255, 3])),
            chunk(b"tEXt", b"k\0v"), idat(SMALL_PAY[:30]), idat(SMALL_PAY[30:]), chunk(b"tIME", bytes(7)), IEND)
add("contract", "small file baseline", SMALL, OK(ihdr=(4, 4, 8, 3, 0)), SMALL_PAY, job=job_of(sizes=(5,)))
for cut in range(len(SMALL)):
    if cut < 8:
        exp = ERR({"BadSignature", "TruncatedInput"})
        cat = "loose"
    elif cut < 33:
        exp = ERR({"TruncatedInput", "BadIhdr"})
        cat = "loose"
    else:
        exp = ERR("TruncatedInput")
        cat = "contract"
    add(cat, "small file cut to %d of %d bytes" % (cut, len(SMALL)), SMALL[:cut], exp, SMALL_PAY, job=job_of(sizes=(5,)))
# A flipped length or type can change which wire bytes the reader reaches
# before it detects the corruption. Only the refusal is fixed for this sweep.
mutation_refusal = ERR(CHUNK_ERRS, check_payload=False)
for pos in range(len(SMALL)):
    for bit in (0, 3, 7):
        b = bytearray(SMALL)
        b[pos] ^= 1 << bit
        add("contract", "small file, byte %d bit %d flipped" % (pos, bit), bytes(b), mutation_refusal, job=job_of(sizes=(5,)))

# ---- J. filtered_size and crc32 -------------------------------------------------------
FSIZE = []


def adam7(w, h):
    P = [(0, 0, 8, 8), (4, 0, 8, 8), (0, 4, 4, 8), (2, 0, 4, 4), (0, 2, 2, 4), (1, 0, 2, 2), (0, 1, 1, 2)]
    out = []
    for x0, y0, dx, dy in P:
        pw = (w - x0 + dx - 1) // dx if w > x0 else 0
        ph = (h - y0 + dy - 1) // dy if h > y0 else 0
        out.append((pw, ph))
    return out


def fsize_oracle(w, h, bd, ct, il):
    ch = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ct]
    passes = adam7(w, h) if il else [(w, h)]
    total = 0
    for pw, ph in passes:
        if pw and ph:
            total += (1 + (pw * ch * bd + 7) // 8) * ph
    return total


SIZES = [(1, 1), (1, 2), (2, 1), (2, 2), (3, 3), (4, 4), (5, 5), (7, 3), (8, 8), (9, 9), (10, 1), (1, 10), (13, 17), (16, 16),
         (17, 13), (33, 5), (100, 1), (1, 100), (255, 2), (257, 3), (1000, 1000), (4097, 3), (1 << 24, 1), (1, 1 << 24),
         (8192, 8192), (1 << 24, 4), (16384, 4096)]


def run_one(binary, tmp, data, job, payload, mem_mib, timeout=60):
    paths = [os.path.join(tmp, n) for n in ("fixture", "job", "payload", "report")]
    open(paths[0], "wb").write(data)
    open(paths[2], "wb").write(payload)
    if os.path.exists(paths[3]):
        os.unlink(paths[3])
    if job.get("raw") is not None:
        text = job["raw"]
    else:
        text = "0 %d %d %d %d %d %s" % (job["max_dim"], job["max_pix"], job["stop"], len(job["sizes"]), job["finish"],
                                         " ".join(str(s) for s in job["sizes"]))
    open(paths[1], "w").write(text)

    def limit():
        lim = mem_mib << 20
        resource.setrlimit(resource.RLIMIT_AS, (lim, lim))
    try:
        p = subprocess.run([binary] + paths, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout, preexec_fn=limit)
    except subprocess.TimeoutExpired:
        return None, "timeout"
    if p.returncode != 0:
        return None, "exit %d (signal or trap; stderr %r)" % (p.returncode, p.stderr[-120:])
    if not os.path.exists(paths[3]):
        return None, "no report written"
    return open(paths[3]).read(), None


def main():
    binary, level = sys.argv[1], sys.argv[2]
    # pure-function cases first
    tallies = {}
    failures = []
    with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(binary))) as tmp:
        def record(cat, name, problem):
            t = tallies.setdefault(cat, [0, 0])
            t[1] += 1
            if problem is None:
                t[0] += 1
            else:
                failures.append((cat, name, problem))

        # filtered_size
        for (w, h) in SIZES:
            for ct, bd in VALID_COMBOS:
                for il in (0, 1):
                    rep, err = run_one(binary, tmp, b"", dict(raw="2 %d %d %d %d %d" % (w, h, bd, ct, il), sizes=[]), b"", 256)
                    name = "filtered_size %dx%d ct%d bd%d il%d" % (w, h, ct, bd, il)
                    want = fsize_oracle(w, h, bd, ct, il)
                    if err:
                        record("contract", name, err)
                    else:
                        got = int(rep.split()[1])
                        record("contract", name, None if got == want else "got %d, want %d" % (got, want))
        # crc32
        vecs = [(b"", "empty"), (b"a", "a"), (b"123456789", "check string"), (b"IEND", "IEND type"), (b"\0" * 100, "zeros"),
                (b"\xff" * 33, "ones")] + [(rnd(n, 900 + n), "random %d" % n) for n in (2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 255, 256, 1000, 65536, 100001)]
        for data, nm in vecs:
            for split in sorted({0, len(data) // 3, len(data) // 2, len(data)}):
                rep, err = run_one(binary, tmp, data, dict(raw="1 %d %d" % (0xFFFFFFFF, split), sizes=[]), b"", 256)
                name = "crc32 %s split at %d" % (nm, split)
                if err:
                    record("contract", name, err)
                    continue
                whole, chained = int(rep.split()[1]), int(rep.split()[2])
                want = zlib.crc32(data) & 0xFFFFFFFF
                problem = None
                if (whole ^ 0xFFFFFFFF) != want:
                    problem = "crc32(0xFFFFFFFF, data) ^ 0xFFFFFFFF = %08x, zlib says %08x" % (whole ^ 0xFFFFFFFF, want)
                elif chained != whole:
                    problem = "chained call %08x != one call %08x" % (chained, whole)
                record("contract", name, problem)
            seed = 0x12345678
            rep, err = run_one(binary, tmp, data, dict(raw="1 %d %d" % (seed, len(data) // 2), sizes=[]), b"", 256)
            name = "crc32 %s chaining from an arbitrary running value" % nm
            if err:
                record("contract", name, err)
            else:
                whole, chained = int(rep.split()[1]), int(rep.split()[2])
                want = zlib.crc32(data, seed ^ 0xFFFFFFFF) ^ 0xFFFFFFFF
                record("contract", name, None if whole == chained == want else
                       "one call %08x, chained %08x, zlib running value %08x" % (whole, chained, want))
        # chunk CRCs on the wire are what crc32 gives: IEND's famous constant
        rep, err = run_one(binary, tmp, b"IEND", dict(raw="1 %d 0" % 0xFFFFFFFF, sizes=[]), b"", 256)
        record("contract", "crc32 of IEND is the wire constant AE426082",
               err or (None if (int(rep.split()[1]) ^ 0xFFFFFFFF) == 0xAE426082 else "wrong"))

        for cat, name, data, job, payload, check, mem in CASES:
            rep, err = run_one(binary, tmp, data, job, payload, mem)
            if err:
                record(cat, name, err)
                continue
            record(cat, name, check(parse(rep), payload, job))

    total = sum(t[1] for t in tallies.values())
    good = sum(t[0] for t in tallies.values())
    print("seam_chunks %s " % level + ", ".join("%s %d/%d" % (c, t[0], t[1]) for c, t in sorted(tallies.items())) +
          "; total %d/%d" % (good, total))
    for cat, name, problem in failures[:60]:
        print("  FAIL [%s] %s: %s" % (cat, name, problem))
    if len(failures) > 60:
        print("  ... %d more failures" % (len(failures) - 60))
    return 0 if not failures else 1


if __name__ == "__main__":
    sys.exit(main())
