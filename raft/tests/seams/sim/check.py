#!/usr/bin/env python3
"""Build and run the §7 seam programs with the pinned compiler."""

import argparse
import hashlib
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
RAFT = HERE.parents[2]
PIN = RAFT.parent / "pin"
PARTS = ("common", "store", "log", "core", "node", "net", "sim")
LEVELS = (0, 2)
WORD = struct.Struct(">q")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def build(work, name):
    subprocess.run([PIN / "npkc", f"{name}.npk", "-o", "test.ll"], cwd=work, check=True)
    subprocess.run(["opt-20", "-O2", "test.ll", "-o", "test.bc"], cwd=work, check=True)
    for level in LEVELS:
        ir = "test.ll" if level == 0 else "test.bc"
        subprocess.run(
            ["llc-20", f"-O{level}", "-filetype=obj", "-relocation-model=static",
             ir, "-o", "test.o"], cwd=work, check=True,
        )
        subprocess.run(
            ["ld.lld-20", "-static", "-o", f"{name}-{level}", "test.o", PIN / "npkrt.o"],
            cwd=work, check=True,
        )


def run(work, name, level, key, expected=0):
    try:
        outcome = subprocess.run(
            [work / f"{name}-{level}", key], cwd=work, capture_output=True, timeout=15,
        )
    except subprocess.TimeoutExpired as exc:
        raise ValueError(f"-O{level} {name} {key} timed out") from exc
    require(outcome.returncode == expected,
            f"-O{level} {name} {key} exited {outcome.returncode}, expected {expected}"
            f"\nstderr: {outcome.stderr.decode(errors='replace')}")
    return outcome.stdout


def checker(work, stub):
    cases = {
        "v": ("matching logs, non-Normal ids exempt", 0),
        "g": ("code 1, skipped index", 0),
        "d": ("code 1, repeated index", 0),
        "t": ("code 2, conflicting term", 0),
        "i": ("code 2, conflicting id", 0),
        "e": ("code 3, equal Normal id after a no-op", 0),
        "l": ("code 3, decreasing Normal id after a no-op", 0),
        "r": ("snapshot as of a point, restore and replay", 0),
        "C": ("planted wrong-code control", 90),
    }
    stub_gaps = {"t": 101, "i": 101, "e": 101, "l": 101, "r": 104}
    build(work, "checker")
    for level in LEVELS:
        for key, (label, expected) in cases.items():
            if stub and key in stub_gaps:
                run(work, "checker", level, key, stub_gaps[key])
                print(f"-O{level} {label} STUB GAP (exit {stub_gaps[key]})", flush=True)
            else:
                run(work, "checker", level, key, expected)
                print(f"-O{level} {label} PASS (exit {expected})", flush=True)


def replace_once(path, before, after):
    source = path.read_text()
    require(source.count(before) == 1, f"{path.name}: expected one occurrence of {before!r}")
    path.write_text(source.replace(before, after))


def observe_images(sim):
    anchor = "        if (!raw durable(@d, i, @img))"
    record = (HERE / "fixture/image.inc").read_text()
    replace_once(sim, anchor, record + anchor)


def observe_deliveries(net):
    anchor = "            if (!r.is_error) {\n                drop remove_queued"
    replace_once(net, anchor, "            if (!r.is_error) {\n"
                 "                relay seam_delivery(net.now, net.links[item.link].slots[item.slot].env);\n"
                 "                drop remove_queued")


def observe_barrier(sim):
    anchor = "        bool:owed = !d.nodes[slot].acked;"
    replace_once(sim, anchor, """        pick (e.event) {
            (Event.TickAck) { relay seam_pair(65i64, e.from => int64); },
            (Event.Down(true)) { relay seam_pair(88i64, e.from => int64); },
            (*) { }
        }
""" + anchor)
    for tag, channel in enumerate(("(<-eps)[i].inbox", "(<-lifes)[i]", "p.sm",
                                   "p.net", "p.events", "p.checks"), start=1):
        close = f"relay {channel}.close();"
        replace_once(sim, close, f"{close} relay seam_pair(67i64, {tag}i64);")
    exit_sm = "if (r.err == ChannelClosed) { pass NIL; }"
    replace_once(sim, exit_sm, "if (r.err == ChannelClosed) { "
                 "relay seam_pair(74i64, 4i64); pass NIL; }")


def records(data):
    """Read exactly the bytes recorded at each seam, preserving file order."""
    offset = 0

    def number():
        nonlocal offset
        value, = WORD.unpack_from(data, offset)
        offset += WORD.size
        return value

    def numbers(count):
        return tuple(number() for _ in range(count))

    def blob():
        nonlocal offset
        length = number()
        require(0 <= length <= len(data) - offset, "invalid trace buffer length")
        value = data[offset:offset + length]
        offset += length
        return value

    # Additional scalars and buffers after each peer variant's term.
    payload = {1: (3, 0), 2: (1, 0), 3: (4, 1), 4: (3, 0), 5: (3, 2), 6: (2, 0)}
    while offset < len(data):
        tag = chr(number())
        if tag == "D":
            time, src, dst, kind, term = numbers(5)
            require(kind in payload, f"unknown peer variant {kind}")
            fields, buffers = payload[kind]
            yield (tag, time, src, dst, kind, term, *numbers(fields),
                   *(blob() for _ in range(buffers)))
        elif tag == "I":
            yield (tag, *numbers(12), blob(), blob(), blob())
        elif tag in ("R", "W"):
            yield (tag, *numbers(2))
        elif tag in "ABCTJX":
            yield (tag, number())
        else:
            raise ValueError(f"unknown trace tag {tag!r}")


def verify_playback(data):
    rows = list(records(data))
    packets = [row for row in rows if row[0] == "D"]
    times = [row[1] for row in packets]
    require(len(packets) > 1 and times == sorted(times) and len(set(times)) > 1,
            "expected deliveries in multiple tick windows, in time order")
    require(any(row[4] == 3 and row[-1] for row in packets),
            "expected at least one nonempty AppendEntries delivery")
    require(all(0 < time <= 1600 and time % 10 == 0 and 1 <= src <= 3 and 1 <= dst <= 3
                for _, time, src, dst, *_ in packets), "delivery outside a scripted window or cluster")
    require(rows[:-4] == packets and sorted(row[:2] for row in rows[-4:-1]) ==
            [("I", 1), ("I", 2), ("I", 3)], "expected all three joined store images")
    require(rows[-1][:2] == ("R", 160) and rows[-1][2] > 0, "expected completed nonempty run")
    return packets


def playback(work, baseline):
    reference = {}
    deliveries = {}
    for key in ("p", "s"):
        for level in LEVELS:
            for attempt in (1, 2):
                data = run(work, "cluster", level, key)
                packets = verify_playback(data)
                require(data[-3 * WORD.size:] == baseline[level, key],
                        f"-O{level} seed {key}: recording changed the report")
                if key not in reference:
                    reference[key] = data
                    deliveries[key] = packets
                require(data == reference[key], f"-O{level} seed {key}, run {attempt}: replay differs")
        seed = 419 if key == "p" else 813
        print(f"seed {seed}: {len(deliveries[key])} deliveries, 3 store images identical "
              f"in four runs (-O0/-O2), sha256 {hashlib.sha256(reference[key]).hexdigest()}",
              flush=True)
    require(deliveries["p"] != deliveries["s"], "changing the seed did not vary the delivery trace")
    print("different-seed delivery sensitivity PASS", flush=True)


def verify_barrier(data):
    rows = list(records(data))
    active = [row for row in rows if row[0] in ("T", "W", "A", "X", "B")]
    cursor = 0
    for tick in (1, 2, 3):
        stop = cursor + 5
        window = active[cursor:stop]
        require(window[:1] == [("T", tick)] and
                [row for row in window if row[0] == "W"] == [("W", 1, tick), ("W", 2, tick)] and
                sorted(row for row in window if row[0] in ("A", "X")) ==
                [("A", 1), ("X" if tick == 1 else "A", 2)],
                f"tick {tick} crossed its barrier or missed an effect: {window}")
        cursor = stop
        if tick == 1:
            require(active[cursor:cursor + 2] == [("B", 1), ("B", 2)],
                    "script effects must follow tick 1 and precede tick 2 in script order")
            cursor += 2
    require(cursor == len(active), f"unexpected tick or action: {active[cursor:]}")
    closes = [row[1] for row in rows if row[0] == "C"]
    require(closes == [1, 1, 2, 2, 3, 4, 5, 6], f"wrong teardown order: {closes}")
    end = rows.index(("C", 1))
    require(rows[:end] == active, "teardown began before the last barrier")
    images = [row for row in rows if row[0] == "I"]
    require(len(images) == 2 and sorted(row[1:3] for row in images) == [(1, 71), (2, 72)],
            "final store read missed a supervisor's teardown write")
    first_image = rows.index(images[0])
    require(sorted(row for row in rows[end:first_image] if row[0] == "J") ==
            [("J", 1), ("J", 2), ("J", 3), ("J", 4)], "store read before all tasks reached exit")
    require(rows[first_image:] == images + [("R", 3, 3)], "report did not follow both final reads")


def barrier(work):
    build(work, "cluster")
    for level in LEVELS:
        verify_barrier(run(work, "cluster", level, "b"))
        print(f"-O{level} delayed ack, Down, script order and teardown PASS", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stub", action="store_true", help="run checker against declaration stubs")
    args = parser.parse_args()
    source = RAFT / ("stub-build/src" if args.stub else "src")
    print(f"Compiler {(PIN / 'COMMIT').read_text().strip()}", flush=True)
    for name in ("npkc", "npkrt.o"):
        print(f"{hashlib.sha256((PIN / name).read_bytes()).hexdigest()}  pin/{name}", flush=True)
    with tempfile.TemporaryDirectory(prefix=".build-", dir=HERE) as folder:
        work = Path(folder)
        (work / "lib").symlink_to(PIN / "lib")
        for part in PARTS:
            target = work / "src" / part
            target.mkdir(parents=True)
            shutil.copyfile(source / part / f"raft_{part}.npk", target / f"raft_{part}.npk")
        shutil.copyfile(HERE / "checker.npk", work / "checker.npk")
        common = work / "src/common/raft_common.npk"
        if args.stub:
            # §1 added this error after the original compiler stub build.
            with common.open("a") as file:
                file.write("\npub error:Malformed;\n")
        checker(work, args.stub)
        if args.stub:
            return
        shutil.copyfile(HERE / "cluster.npk", work / "cluster.npk")
        sim = work / "src/sim/raft_sim.npk"
        net = work / "src/net/raft_net.npk"
        with common.open("a") as file:
            file.write((HERE / "fixture/trace.inc").read_text())
        build(work, "cluster")
        baseline = {}
        for level in LEVELS:
            run(work, "cluster", level, "a")
            print(f"-O{level} default run_cluster elects and applies PASS", flush=True)
            for key in ("p", "s"):
                baseline[level, key] = run(work, "cluster", level, key)
        observe_images(sim)
        observe_deliveries(net)
        build(work, "cluster")
        playback(work, baseline)
        for part in ("node", "net"):
            name = f"raft_{part}.npk"
            shutil.copyfile(HERE / "fixture" / name, work / "src" / part / name)
        observe_barrier(sim)
        barrier(work)


if __name__ == "__main__":
    main()
