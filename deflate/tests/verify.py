#!/usr/bin/env python3
"""DEFLATE verification driver (coordinator's own procedure).
Usage: verify.py <deflate_binary> <samples_dir> <work_dir>
Writes results.json into work_dir and prints a summary.
Oracle: Python zlib (independent of Grok's zlib 1.3.1 reference build).
"""
import json, os, random, re, subprocess, sys, zlib

BIN, SAMPLES, WORK = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(WORK, exist_ok=True)
R = {"sections": {}}

def run_port(mode, path, timeout=180):
    p = subprocess.run([BIN, mode, path], capture_output=True, timeout=timeout)
    return p.returncode, p.stdout

def oracle_raw(data):
    """Return (accepted, bytes). Accepted = no error and end-of-stream reached."""
    d = zlib.decompressobj(-15)
    try:
        out = d.decompress(data)
        out += d.flush()
    except zlib.error:
        return False, b""
    return d.eof, out

def oracle_zlib(data):
    d = zlib.decompressobj(15)
    try:
        out = d.decompress(data)
        out += d.flush()
    except zlib.error:
        return False, b""
    return d.eof, out

def load(name):
    with open(os.path.join(SAMPLES, name), "rb") as f:
        return f.read()

def tmp(name, data):
    p = os.path.join(WORK, name)
    with open(p, "wb") as f:
        f.write(data)
    return p

# ---------- A. checksums ----------
sec = []
for name in sorted(os.listdir(SAMPLES)):
    if not (name.startswith("sum_") and name.endswith(".bin")):
        continue
    data = load(name)
    rc, out = run_port("sum", os.path.join(SAMPLES, name))
    toks = re.findall(rb"[0-9a-f]{8}", out)
    want_a = format(zlib.adler32(data) & 0xFFFFFFFF, "08x").encode()
    want_c = format(zlib.crc32(data) & 0xFFFFFFFF, "08x").encode()
    sec.append({"file": name, "exit": rc, "adler_ok": want_a in toks,
                "crc_ok": want_c in toks, "raw_out": out.decode("utf-8", "replace").strip()[:80]})
R["sections"]["checksums"] = sec

# ---------- B. raw inflate: stored/fixed/dynamic/dis ----------
def inflate_case(name):
    data = load(name)
    o_acc, o_out = oracle_raw(data)
    rc, p_out = run_port("inflate", os.path.join(SAMPLES, name))
    p_acc = (rc == 0)
    agree = (o_acc == p_acc) and (not o_acc or o_out == p_out)
    return {"file": name, "oracle_accept": o_acc, "oracle_bytes": len(o_out),
            "port_exit": rc, "port_bytes": len(p_out) if p_acc else 0, "agree": agree}

groups = {"stored": [], "fixed": [], "dynamic": [], "dis": []}
for name in sorted(os.listdir(SAMPLES)):
    if not name.endswith(".deflate"):
        continue
    if name.startswith("dyn_"):
        key = "dynamic"
    elif name.startswith("dis"):
        key = "dis"
    else:
        key = name.split("_")[0]
    if key in groups:
        groups[key].append(inflate_case(name))
for k, v in groups.items():
    R["sections"]["inflate_" + k] = v

# ---------- C. chunked inflate on the 15 stored/fixed/dynamic samples ----------
sec = []
for k in ("stored", "fixed", "dynamic"):
    for case in groups[k]:
        name = case["file"]
        rc1, out1 = run_port("inflate", os.path.join(SAMPLES, name))
        rc2, out2 = run_port("chunk", os.path.join(SAMPLES, name))
        same = ((rc1 == 0) == (rc2 == 0)) and (rc1 != 0 or out1 == out2)
        sec.append({"file": name, "oneshot_exit": rc1, "chunk_exit": rc2, "match": same})
R["sections"]["chunk"] = sec

# ---------- D. zlib wrapper ----------
sec = []
for name in sorted(os.listdir(SAMPLES)):
    if not name.endswith(".zlib"):
        continue
    data = load(name)
    o_acc, o_out = oracle_zlib(data)
    rc, p_out = run_port("zlib", os.path.join(SAMPLES, name))
    p_acc = (rc == 0)
    agree = (o_acc == p_acc) and (not o_acc or o_out == p_out)
    sec.append({"file": name, "oracle_accept": o_acc, "oracle_bytes": len(o_out),
                "port_exit": rc, "port_bytes": len(p_out) if p_acc else 0, "agree": agree})
R["sections"]["zlibwrap"] = sec

# ---------- E. compressor ----------
def first_block_btype(data):
    if not data:
        return None
    return (data[0] >> 1) & 0b11  # after BFINAL bit, LSB-first

sec = []
for name in sorted(os.listdir(SAMPLES)):
    if not (name.startswith("comp_") and name.endswith(".bin")):
        continue
    data = load(name)
    rc, packed = run_port("pack", os.path.join(SAMPLES, name))
    entry = {"file": name, "pack_exit": rc, "plain_bytes": len(data), "packed_bytes": len(packed),
             "first_btype": first_block_btype(packed)}
    if rc == 0:
        o_acc, o_out = oracle_raw(packed)
        entry["zlib_inflates_to_input"] = o_acc and o_out == data
        pp = tmp(name + ".packed", packed)
        rc2, out2 = run_port("inflate", pp)
        entry["port_inflates_to_input"] = (rc2 == 0 and out2 == data)
        rc3, out3 = run_port("chunk", pp)
        entry["port_chunk_to_input"] = (rc3 == 0 and out3 == data)
        rcz, packedz = run_port("packz", os.path.join(SAMPLES, name))
        entry["packz_exit"] = rcz
        if rcz == 0:
            oz_acc, oz_out = oracle_zlib(packedz)
            entry["zlib_wrap_to_input"] = oz_acc and oz_out == data
            pz = tmp(name + ".packedz", packedz)
            rc4, out4 = run_port("zlib", pz)
            entry["port_wrap_to_input"] = (rc4 == 0 and out4 == data)
    sec.append(entry)
R["sections"]["compressor"] = sec

# ---------- F. bomb_limit ----------
data = load("bomb_limit.deflate")
o_acc, o_out = oracle_raw(data)
entry = {"oracle_accept": o_acc, "oracle_bytes": len(o_out)}
try:
    rc, p_out = run_port("inflate", os.path.join(SAMPLES, "bomb_limit.deflate"), timeout=300)
    entry["port_inflate_exit"] = rc
    entry["port_inflate_bytes"] = len(p_out)
except subprocess.TimeoutExpired:
    entry["port_inflate_exit"] = "TIMEOUT"
try:
    rc, p_out = run_port("chunk", os.path.join(SAMPLES, "bomb_limit.deflate"), timeout=600)
    entry["port_chunk_exit"] = rc
    entry["port_chunk_bytes"] = len(p_out)
except subprocess.TimeoutExpired:
    entry["port_chunk_exit"] = "TIMEOUT"
R["sections"]["bomb_limit"] = entry

# ---------- G. crafted incomplete-Huffman probes (coordinator's own) ----------
class BW:
    def __init__(self):
        self.bits = []
    def put(self, val, n):
        for i in range(n):
            self.bits.append((val >> i) & 1)
    def put_code(self, code, n):
        # Huffman codes are packed MSB-first within the bit stream
        for i in range(n - 1, -1, -1):
            self.bits.append((code >> i) & 1)
    def bytes(self):
        out = bytearray()
        for i in range(0, len(self.bits), 8):
            b = 0
            for j, bit in enumerate(self.bits[i:i + 8]):
                b |= bit << j
            out.append(b)
        return bytes(out)

CL_ORDER = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]

def dyn_header(cl_lengths, hlit=257, hdist=1):
    """cl_lengths: dict sym->len for the code-length code. Returns a BW with the
    dynamic header written (HLIT/HDIST/HCLEN + CL lengths in order)."""
    w = BW()
    w.put(1, 1)          # BFINAL
    w.put(2, 2)          # BTYPE = dynamic
    w.put(hlit - 257, 5)
    w.put(hdist - 1, 5)
    used = max(CL_ORDER.index(s) for s in cl_lengths) + 1
    hclen = max(4, used)
    w.put(hclen - 4, 4)
    for i in range(hclen):
        w.put(cl_lengths.get(CL_ORDER[i], 0), 3)
    return w

def canon(lengths):
    """canonical codes from {sym: len}; returns {sym: (code, len)}"""
    maxlen = max(lengths.values())
    bl = [0] * (maxlen + 1)
    for l in lengths.values():
        if l:
            bl[l] += 1
    code, next_code = 0, {}
    for b in range(1, maxlen + 1):
        code = (code + bl[b - 1]) << 1
        next_code[b] = code
    out = {}
    for s in sorted(lengths):
        l = lengths[s]
        if l:
            out[s] = (next_code[l], l)
            next_code[l] += 1
    return out

def emit(w, codes, sym):
    c, l = codes[sym]
    w.put_code(c, l)

crafted = []
# H1: over-subscribed code-length code (three length-1 CL codes)
w = dyn_header({16: 1, 17: 1, 18: 1})
crafted.append(("craft_oversubscribed_cl", w.bytes()))
# H2: incomplete literal code whose only present code has length 2
cl = {0: 2, 1: 2, 2: 2, 18: 2}
w = dyn_header(cl, hlit=257, hdist=1)
codes = canon(cl)
emit(w, codes, 2)            # lit 0 -> length 2
emit(w, codes, 18); w.put(127, 7)   # 138 zeros (lits 1..138)
emit(w, codes, 18); w.put(108, 7)   # 119 zeros (lits 139..256 + dist 0) = 257 zeros total
crafted.append(("craft_incomplete_lit_len2", w.bytes()))
# H4: complete lit code (0 and 256, length 1 each); incomplete distance code, only code length 2
cl = {0: 2, 1: 2, 2: 2, 18: 2}
w = dyn_header(cl, hlit=257, hdist=1)
codes = canon(cl)
emit(w, codes, 1)            # lit 0 -> length 1
emit(w, codes, 18); w.put(127, 7)   # 138 zeros
emit(w, codes, 18); w.put(106, 7)   # 117 zeros -> 255 zeros (lits 1..255)
emit(w, codes, 1)            # lit 256 -> length 1
emit(w, codes, 2)            # dist 0 -> length 2 (incomplete, length != 1)
crafted.append(("craft_incomplete_dist_len2", w.bytes()))

sec = []
for name, data in crafted:
    p = tmp(name + ".deflate", data)
    o_acc, _ = oracle_raw(data)
    rc, _o = run_port("inflate", p)
    sec.append({"case": name, "oracle_accept": o_acc, "port_exit": rc,
                "agree_refuse": (not o_acc) and rc != 0})
R["sections"]["crafted"] = sec

# ---------- H. corruption agreement spot-check (coordinator's own corpus) ----------
rng = random.Random(20261220)
sources = []
for nm in ("fixed_short.deflate", "fixed_multi.deflate", "stored_hello.deflate", "stored_multi.deflate"):
    sources.append((nm, "inflate", load(nm), "raw"))
sources.append(("zlib_ok.zlib", "zlib", load("zlib_ok.zlib"), "zlib"))
sec = {"cases": 0, "agreements": 0, "disagreements": []}
for nm, mode, data, kind in sources:
    for i in range(80):
        b = bytearray(data)
        kind_mut = rng.randrange(4)
        if kind_mut == 0:      # bit flips
            for _ in range(rng.randrange(1, 9)):
                b[rng.randrange(len(b))] ^= 1 << rng.randrange(8)
        elif kind_mut == 1:    # truncate
            b = b[:rng.randrange(1, len(b))]
        elif kind_mut == 2:    # byte replacements
            for _ in range(rng.randrange(1, 5)):
                b[rng.randrange(len(b))] = rng.randrange(256)
        else:                  # junk append
            b += bytes(rng.randrange(256) for _ in range(rng.randrange(1, 9)))
        data2 = bytes(b)
        o_acc, o_out = oracle_raw(data2) if kind == "raw" else oracle_zlib(data2)
        p = tmp("corr.bin", data2)
        try:
            rc, p_out = run_port(mode, p, timeout=60)
        except subprocess.TimeoutExpired:
            rc, p_out = -1, b""
        p_acc = (rc == 0)
        ok = (o_acc == p_acc) and (not o_acc or o_out == p_out)
        sec["cases"] += 1
        if ok:
            sec["agreements"] += 1
        elif len(sec["disagreements"]) < 10:
            sec["disagreements"].append({"source": nm, "mut": kind_mut, "oracle_accept": o_acc,
                                         "port_exit": rc, "data_hex": data2.hex()})
R["sections"]["corruption"] = sec

with open(os.path.join(WORK, "results.json"), "w") as f:
    json.dump(R, f, indent=1)
print(json.dumps({k: (len(v) if isinstance(v, list) else v) for k, v in R["sections"].items()},
                 indent=1, default=str)[:1500])
print("DONE")
