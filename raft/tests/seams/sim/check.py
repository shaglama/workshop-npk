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


def restore_early_overwrite(work):
    """Negative control for Figure 8. Restore the pre-line-115 conflict path."""
    common = work / "src/common/raft_common.npk"
    core = work / "src/core/raft_core.npk"
    node = work / "src/node/raft_node.npk"
    replace_once(common, "List<CommitMark>:committed;",
                 "List<CommitMark>:committed;\n    List<int64>:overwritten;")
    replace_once(node, "committed: raw list_init::<CommitMark>(0i64),",
                 "committed: raw list_init::<CommitMark>(0i64),\n"
                 "                  overwritten: raw list_init::<int64>(0i64),")
    anchor = "    drop report(fx, n.self_id, Event.Log(LOG_TRUNCATED));"
    replace_once(core, anchor, """    for (int64:lost in idx..old_tail) {
        drop list_push(@fx.overwritten, lost);
    }
""" + anchor)
    anchor = "    relay await resolve_snapshot(d, @discarded);"
    replace_once(node, anchor, """    for (int64:j in 0i64...fx.overwritten.count) {
        int64:lost = fx.overwritten[j];
        int64:slot = raw pending_slot(d, lost);
        if (slot >= 0i64) { relay await resolve(d, slot, SubmitResp.Overwritten(lost)); }
    }
""" + anchor)


def observe_figure(sim):
    # One submit in this script. Capture the actual replies and successful
    # applies so that a refused or forgotten ticket cannot pass silently.
    for variant, tag in (("Appended", "P"), ("Committed", "K"),
                         ("Overwritten", "O"), ("Unknown", "U")):
        anchor = f"(SubmitResp.{variant}(idx)) {{"
        replace_once(sim, anchor, anchor + f" relay seam_pair({ord(tag)}i64, idx);")
    anchor = "relay await end_life(d, p, (<-eps)[i], id, true);"
    replace_once(sim, anchor, anchor + " relay seam_pair(88i64, id => int64);")
    anchor = "        bool:owed = !d.nodes[slot].acked;"
    replace_once(sim, anchor, """        pick (e.event) {
            (Event.LeaderChanged(id, term)) {
                if (id == e.from) {
                    relay seam_pair(76i64, id => int64);
                    relay seam_int(term);
                }
            },
            (*) { }
        }
""" + anchor)
    anchor = "if (code == 0i32) { m.total = m.total + 1i64; }"
    replace_once(sim, anchor, """if (code == 0i32) {
                    relay seam_pair(70i64, from => int64);
                    relay seam_pair(idx, term);
                    relay seam_int(a.entry.id);
                }
                """ + anchor)


def observe_majority(node):
    # Sample the leader after the tick and its preceding deliveries
    # have drained, just before its ack. S1 lives through the run.
    anchor = "    if (tick) {\n        relay await notify(ep.events,"
    replace_once(node, anchor, """    if (tick && n.self_id == 1i32) {
        Peer:three = raw node_peer(n, 3i32);
        Peer:four = raw node_peer(n, 4i32);
        relay seam_pair(77i64, raw node_term(n));
        relay seam_int(raw node_commit(n));
        relay seam_pair(three.match_idx, four.match_idx);
        relay seam_int(d.pending.count);
    }
""" + anchor)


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
        elif tag in ("R", "W", "L"):
            yield (tag, *numbers(2))
        elif tag == "F":
            yield (tag, *numbers(4))
        elif tag == "M":
            yield (tag, *numbers(5))
        elif tag in "ABCTJXPKOU":
            yield (tag, number())
        else:
            raise ValueError(f"unknown trace tag {tag!r}")


# §1 wire records. The only Figure 8 command is E, with submit()'s payload.
HEADER = struct.Struct(">qqBiq")
E = HEADER.pack(2, 42, 0, 0, 3) + b"\xc3\x5a\x00"


def noop(term):
    return HEADER.pack(term, 0, 1, 0, 0)


def verify_figure(data, early):
    entry = E
    rows = list(records(data))
    require([r for r in rows if r[0] == "L"] ==
            [("L", 1, 2), ("L", 5, 3), ("L", 5, 5), ("L", 2, 6)],
            "Figure 8: wrong leaders or terms")
    require([r for r in rows if r[0] == "X"] == [("X", 5)], "Figure 8: missing S5 crash")
    final = ("O" if early else "K", 2)
    require([r for r in rows if r[0] in "PKOU"] == [("P", 2), final],
            f"Figure 8: expected Appended(2) followed by {final}")

    # Check causal order without pinning heartbeat counts or the order
    # of replies from independent followers within one window.
    def between(start, end):
        return [r[2:] for r in rows[rows.index(start) + 1:rows.index(end)] if r[0] == "D"]

    for leader, term in ((5, 3), (5, 5), (2, 6)):
        votes = [r[2] for r in rows[:rows.index(("L", leader, term))]
                 if r[0] == "D" and r[3:] == (leader, 2, term, 1)]
        require(sorted(votes) == [3, 4], f"term {term}: wrong votes for S{leader}: {votes}")

    # D records here omit tag and time. AE is (src,dst,3,term,leader,
    # prev_idx,prev_term,commit,bytes), its reply (src,dst,4,term,ok,last,first).
    initial = between(("P", 2), ("L", 5, 3))
    require((1, 2, 3, 2, 1, 1, 2, 1, entry) in initial and
            (2, 1, 4, 2, 1, 2, 2) in initial, "S2 never acknowledged E at index 2")
    require(all(r[2:4] == (1, 2) for r in rows[:rows.index(("X", 5))]
                if r[0] == "D" and r[4] == 3 and entry in r[-1]), "E escaped S1/S2")
    conflict = between(("L", 5, 5), ("X", 5))
    repair = (5, 1, 3, 5, 5, 1, 2, 1, noop(3) + noop(5))
    require(repair in conflict and (1, 5, 4, 5, 1, 3, 2) in conflict,
            "S1 never accepted S5's conflicting suffix")
    if early:
        require(repair in between(("L", 5, 5), final) and rows.index(final) < rows.index(("X", 5)),
                "control did not answer at truncation")

    applied = ("F", 2, 2, 2, 42)
    quorum = between(("L", 2, 6), applied)
    for peer in (3, 4):
        require((2, peer, 3, 6, 2, 1, 2, 1, entry + noop(6)) in quorum and
                (peer, 2, 4, 6, 1, 3, 2) in quorum, f"S{peer} missed E or the term-6 no-op")
    require(rows.index(("X", 5)) < rows.index(("L", 2, 6)), "S5 still up at S2 election")
    # S1 must now reject prev=(2,2) with a three-entry log. This
    # distinguishes a real truncation from an ack that left E in place.
    recovery = between(applied, ("R", 115, 13) if early else final)
    require((1, 2, 4, 6, 0, 3, 1) in recovery and
            (2, 1, 3, 6, 2, 1, 2, 3, entry + noop(6)) in recovery,
            "S1 did not need and receive the committed prefix from S2")

    for node in range(1, 6):
        expected = [(1, 2, 0)]
        if node != 5:
            expected += [(2, 2, 42), (3, 6, 0)]
        require([r[2:] for r in rows if r[:2] == ("F", node)] == expected,
                f"S{node}: unexpected applied history")
    images = {r[1]: r[-3] for r in rows if r[0] == "I"}
    require(images == {i: noop(2) + (noop(3) + noop(5) if i == 5 else entry + noop(6))
                       for i in range(1, 6)}, "Figure 8: wrong durable suffix")
    require(rows[-1] == ("R", 115, 13), f"Figure 8: incomplete report {rows[-1]}")
    return [r for r in rows if r[0] not in "OK"]


def figure_eight(work):
    reference = None
    for early in (True, False):
        with tempfile.TemporaryDirectory(dir=work) as folder:
            stage = Path(folder)
            (stage / "lib").symlink_to(PIN / "lib")
            shutil.copytree(work / "src", stage / "src")
            shutil.copyfile(work / "cluster.npk", stage / "cluster.npk")
            if early:
                restore_early_overwrite(stage)
            sim = stage / "src/sim/raft_sim.npk"
            observe_figure(sim)
            observe_images(sim)
            observe_deliveries(stage / "src/net/raft_net.npk")
            build(stage, "cluster")
            for level in LEVELS:
                expected = 7 if early else 0
                trace = verify_figure(run(stage, "cluster", level, "8", expected), early)
                if reference is None:
                    reference = trace
                require(trace == reference, "Figure 8: protocol trace changed beyond the final reply")
                outcome = "early Overwritten control" if early else "Committed after repair"
                print(f"-O{level} truncated then committed: {outcome} PASS (exit {expected})", flush=True)


def verify_majority(data, key):
    rows = list(records(data))
    release = key == "e"
    leaders = [("L", 1, 2), ("L", 5, 3), ("L", 1, 4)]
    if not release:
        leaders.append(("L", 5, 5))
    require([r for r in rows if r[0] == "L"] == leaders, "Figure 8: wrong election sequence")
    for _, leader, term in leaders[1:]:
        votes = [r[2] for r in rows if r[0] == "D" and r[3:] == (leader, 2, term, 1)]
        require(sorted(votes) == [3, 4], f"term {term}: wrong votes for S{leader}: {votes}")

    # Times in D are milliseconds. M samples S1 once per settled tick
    # (term, commit, match[S3], match[S4], pending ticket count).
    samples = [r[1:] for r in rows if r[0] == "M"]
    require(len(samples) == 115, "Figure 8: missing S1 ticks")
    require(("D", 360, 1, 2, 3, 2, 1, 1, 2, 1, E) in rows and
            ("D", 370, 2, 1, 4, 2, 1, 2, 2) in rows, "S2 did not accept E in term 2")
    for peer in (3, 4):
        require(("D", 630, 1, peer, 3, 4, 1, 2, 2, 1, noop(4)) in rows and
                ("D", 640, peer, 1, 4, 4, 0, 1, 1) in rows,
                f"S{peer} did not reject the initial term-4 probe")
        require(("D", 650, 1, peer, 3, 4, 1, 1, 2, 1, E) in rows and
                ("D", 660, peer, 1, 4, 4, 1, 2, 2) in rows,
                f"S{peer} did not acknowledge E alone in term 4")
    for tick in range(66, 69):
        require(samples[tick - 1] == (4, 1, 2, 2, 1),
                f"Figure 8(c): expected majority for E, commit 1 and one pending ticket "
                f"at tick {tick}, got {samples[tick - 1]}")

    if release:
        # (e) Only the current-term quorum licenses commitment of E.
        for peer in (3, 4):
            require(("D", 700, 1, peer, 3, 4, 1, 2, 2, 1, noop(4)) in rows and
                    ("D", 710, peer, 1, 4, 4, 1, 3, 3) in rows,
                    f"S{peer} did not acknowledge the released no-op")
        decision, final = 71, ("K", 2)
        history = [(1, 2, 0), (2, 2, 42), (3, 4, 0)]
        image = noop(2) + E + noop(4)
    else:
        # (d) The same two voters now prefer S5's higher last term.
        for peer in (3, 4):
            require(("D", 760, 5, peer, 1, 5, 5, 2, 3) in rows,
                    f"S5 did not campaign with its term-3 entry on S{peer}")
        require(("D", 800, 5, 1, 3, 5, 5, 1, 2, 1, noop(3)) in rows and
                ("D", 810, 1, 5, 4, 5, 1, 2, 2) in rows and
                ("D", 850, 5, 1, 3, 5, 5, 3, 5, 3, b"") in rows,
                "S1 must accept the replacement before learning it committed")
        decision, final = 85, ("O", 2)
        history = [(1, 2, 0), (2, 3, 0), (3, 5, 0)]
        image = noop(2) + noop(3) + noop(5)

    # Check the original ticket through the last undecided tick, including
    # truncation in (d), and independently check the actual client replies.
    for tick in range(36, decision):
        state = samples[tick - 1]
        require(state[1] == 1 and state[-1] == 1, f"early decision at tick {tick}: {state}")
    require(all(s[1] == 3 and s[-1] == 0 for s in samples[decision - 1:]),
            f"S1 failed to commit through index 3 and resolve E at tick {decision}")
    replies = [r for r in rows if r[0] in "PKOU"]
    require(replies == [("P", 2), final] and
            sum(r[0] == "M" for r in rows[:rows.index(final)]) in (decision - 1, decision),
            f"Figure 8({key}): expected {final} at tick {decision}, got {replies}")
    for node in range(1, 6):
        require([r[2:] for r in rows if r[:2] == ("F", node)] == history,
                f"S{node}: unexpected applied history in Figure 8({key})")
    require({r[1]: r[-3] for r in rows if r[0] == "I"} == dict.fromkeys(range(1, 6), image),
            f"Figure 8({key}): wrong durable suffix")
    require(rows[-1] == ("R", 115, 15), f"Figure 8({key}): incomplete report {rows[-1]}")


def paper_branches(work):
    with tempfile.TemporaryDirectory(dir=work) as folder:
        stage = Path(folder)
        (stage / "lib").symlink_to(PIN / "lib")
        shutil.copytree(work / "src", stage / "src")
        shutil.copyfile(work / "cluster.npk", stage / "cluster.npk")
        # Code 7 requires the sim's ordered commit evidence for Overwritten.
        subprocess.run(["bash", RAFT / "src/sim/observe.sh"], cwd=stage / "src", check=True)
        sim = stage / "src/sim/raft_sim.npk"
        observe_figure(sim)
        observe_images(sim)
        observe_deliveries(stage / "src/net/raft_net.npk")
        observe_majority(stage / "src/node/raft_node.npk")
        build(stage, "cluster")
        for level in LEVELS:
            for key, label in (("e", "release no-op"), ("d", "S5 replaces E")):
                verify_majority(run(stage, "cluster", level, key), key)
                print(f"-O{level} Figure 8(c) → ({key}) {label} PASS", flush=True)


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
            # The Figure 8 amendment changed committed elements to
            # CommitMark. Unwrap the staged stub's Result before .idx.
            node = work / "src/node/raft_node.npk"
            call = "raw list_remove(@fx.committed, 0i64)"
            if call + ".idx" in node.read_text():
                replace_once(node, call + ".idx", f"({call}).idx")
                print("Staged stub: parenthesized CommitMark unwrap", flush=True)
        checker(work, args.stub)
        if args.stub:
            return
        shutil.copyfile(HERE / "cluster.npk", work / "cluster.npk")
        sim = work / "src/sim/raft_sim.npk"
        net = work / "src/net/raft_net.npk"
        with common.open("a") as file:
            file.write((HERE / "fixture/trace.inc").read_text())
        figure_eight(work)
        paper_branches(work)
        build(work, "cluster")
        baseline = {}
        for level in LEVELS:
            require(list(records(run(work, "cluster", level, "8"))) == [("R", 115, 13)],
                    f"-O{level} Figure 8: uninstrumented run differs")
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
