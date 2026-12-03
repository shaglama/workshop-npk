#!/usr/bin/env python3
"""Build cm_main and compare its stdout to the CommonMark 0.31.2 examples."""

from collections import Counter
from hashlib import sha256
from pathlib import Path
import shlex
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
SPEC = ROOT / "commonmark/spec/spec.txt"
DRIVER = HERE.parent.relative_to(ROOT) / "cm_main.npk"
PIN = Path("pin/npkc")
RUNTIME = Path("pin/npkrt.o")


def examples():
    # Only LF separates source lines. All other bytes, including trailing spaces,
    # are significant. The spec uses a right arrow to display a literal tab.
    lines = iter(SPEC.read_bytes().split(b"\n"))
    fence = b"`" * 32
    section = ""
    for line in lines:
        if line.startswith((b"# ", b"## ", b"### ", b"#### ")):
            section = line.split(b" ", 1)[1].decode()
        if line == fence + b" example":
            def body(terminator):
                result = bytearray()
                for row in lines:
                    if row == terminator:
                        return bytes(result).replace("→".encode(), b"\t")
                    result.extend(row + b"\n")
                raise ValueError("unterminated spec example")

            yield section, body(b"."), body(fence)


def invoke(log, command, stdin=b"", label=""):
    command = [str(arg) for arg in command]
    print(f"$ {shlex.join(command)}  {label}".rstrip(), file=log)
    run = subprocess.run(command, cwd=ROOT, input=stdin, capture_output=True, timeout=120)
    print(f"exit {run.returncode}  stdout {run.stdout!r}  stderr {run.stderr!r}", file=log)
    return run


def build(log, command):
    run = invoke(log, command)
    if run.returncode:
        raise RuntimeError(f"build failed (exit {run.returncode}), see {HERE / 'check.log'}")


def matches(run, expected):
    return run.returncode == 0 and run.stdout == expected and run.stderr == b""


def spec_checks(log, binary, cases):
    passed, total = Counter(), Counter()
    for number, (section, markdown, html) in enumerate(cases, 1):
        total[section] += 1
        run = invoke(log, [binary], markdown, f"# spec {number}")
        if matches(run, html):
            passed[section] += 1
        else:
            print(f"FAIL spec {number} ({section}), expected {html!r}", file=log)
            # Help locate raw-HTML/URL filtering differences at the rendering step.
            check = invoke(log, [binary, "--unsafe"], markdown, f"# diagnose spec {number}")
            print(f"  matches with --unsafe: {matches(check, html)}", file=log)
    for section, count in total.items():
        print(f"  {section}: {passed[section]}/{count}", file=log)
    return sum(passed.values())


def cli_checks(log, binary, work):
    checks = []

    def case(label, args, data, expected):
        run = invoke(log, [binary, *args], data, f"# {label}")
        checks.append(matches(run, expected))
        if not checks[-1]:
            print(f"FAIL {label}, expected {expected!r}", file=log)
        return run.stdout

    case("source positions", ["--sourcepos"], b"# A\n", b'<h1 data-sourcepos="1:1-1:3">A</h1>\n')
    case("hard breaks", ["--hardbreaks"], b"a\nb\n", b"<p>a<br />\nb</p>\n")
    case("no breaks", ["--nobreaks"], b"a\nb\n", b"<p>a b</p>\n")
    case("combined breaks", ["--nobreaks", "--hardbreaks"], b"a\nb", b"<p>a<br />\nb</p>\n")
    case("default HTML filtering", [], b"<b>hi</b>",
         b"<p><!-- raw HTML omitted -->hi<!-- raw HTML omitted --></p>\n")
    case("raw HTML", ["--unsafe"], b"<i>hi</i>", b"<p><i>hi</i></p>\n")
    case("UTF-8 repair", ["--validate-utf8"], b"a\xffb", "<p>a�b</p>\n".encode())
    case("smart punctuation", ["--smart"], b"Wait...", "<p>Wait…</p>\n".encode())

    first, second = work / "first input.md", work / "second.md"
    data = b"[id]: /one\r\n\r\n*[x][id]*..."
    (ROOT / first).write_bytes(data)
    (ROOT / second).write_bytes(b"[x][id]...")
    html = b'<p><em><a href="/one">x</a></em>...</p>\n'
    stdin = case("stdin", [], data, html)
    file_out = case("one file", [first], b"ignored", html)
    checks.append(file_out == stdin)
    case("ordered independent files and trailing flag", [first, second, "--smart"], b"ignored",
         '<p><em><a href="/one">x</a></em>…</p>\n<p>[x][id]…</p>\n'.encode())

    missing = work / "missing input.md"
    run = invoke(log, [binary, missing], label="# missing file")
    checks.append(run.returncode == 2 and not run.stdout and bytes(missing) in run.stderr)
    return sum(checks), len(checks)


def main():
    cases = list(examples())
    if len(cases) != 652:
        raise ValueError(f"expected 652 spec examples, found {len(cases)}")
    ok = True
    with (HERE / "check.log").open("w", encoding="utf-8") as log, tempfile.TemporaryDirectory(dir=HERE) as tmp:
        work = Path(tmp).relative_to(ROOT)
        print("Compiler commit: 3a45b7c4", file=log)
        for path in (PIN, RUNTIME, SPEC.relative_to(ROOT)):
            print(f"sha256 {sha256((ROOT / path).read_bytes()).hexdigest()}  {path}", file=log)
        ir = work / "cm_main.ll"
        build(log, [PIN, DRIVER, "-o", ir])
        for level in ("-O0", "-O2"):
            optimized, obj, binary = (work / ("cm_main" + level + ext) for ext in (".ll", ".o", ""))
            build(log, ["opt-20", level, "-S", ir, "-o", optimized])
            build(log, ["llc-20", level, "-filetype=obj", "-relocation-model=static", optimized, "-o", obj])
            build(log, ["ld.lld-20", "-static", "-o", binary, obj, RUNTIME])
            passed = spec_checks(log, binary, cases)
            cli, total_cli = cli_checks(log, binary, work)
            summary = f"{level}: spec {passed}/{len(cases)} (no flags), CLI {cli}/{total_cli}"
            print(summary, file=log)
            print(summary)
            ok = ok and passed == len(cases) and cli == total_cli
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
