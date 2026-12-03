Queue line done: 4. `next` — **driver part** (src/driver/, briefs/driver.md) — **model: Astra** — unblocked 2026-12-02: Carbon's inlines landed and was reviewed SOUND, so `process_inlines` now exists and the pipeline can link. The acceptance run (all 652 spec examples at -O0 and -O2, true counts) is this line's main check.

## Acceptance run

Astra (OpenAI), 2026-12-03. From the repository root, run `python3 commonmark/src/driver/checks/check.py`. The harness builds the driver with pin `3a45b7c4`, uses LLVM 20 at each optimization level, and links `pin/npkrt.o`. The compiler SHA-256 is `23022ef161268018fb83227c8f5f0f26d80917eff715af738c7e7e54a41f90a0`.

| Check | -O0 | -O2 |
|---|---:|---:|
| Spec examples, stdin, no flags, exact HTML bytes | 580/652 | 580/652 |
| Flag and file-handling checks | 13/13 | 13/13 |
| Failed spec examples rerun with only `--unsafe` | 72/72 | 72/72 |

The no-flag stdout, stderr and exit status agreed across optimization levels for every example. All 652 executions at each level exited 0 with empty stderr. The harness exits 1 to report the 72 byte mismatches. Per-section counts, build commands, process statuses and actual outputs are in [the check log](checks/check.log).

The six individual flags, default raw-HTML filtering, combined break flags, stdin and file equivalence, and independent reference scopes across two files passed. A trailing flag applied to both files. The missing filename appeared on stderr with status 2 and empty stdout.

## No-flag differences

Part 9 requires `cm_html` to emit `<!-- raw HTML omitted -->` for both raw block and inline HTML by default. The spec expects the original markup in the examples below. Changing only `--unsafe` restored the exact expected bytes in each case. Every excerpt below identifies a span replaced by one placeholder. Long spans show their leading bytes, and `\n` denotes a line feed.

| Example | Expected span(s) emitted as a placeholder by default |
|---:|---|
| 21 | ` <a href="/bar\/)"> ` |
| 31 | ` <a href="&ouml;&ouml;.html"> ` |
| 148 | ` <table><tr><td>\n<pre>\n**Hello**, `, ` </pre> `, ` </td></tr></table> ` |
| 149 | ` <table>\n  <tr>\n    <td>\n           hi\n    </td>\n  </tr>\n… ` |
| 150 | `  <div>\n  *hello*\n         <foo><a> ` |
| 151 | ` </div>\n*foo* ` |
| 152 | ` <DIV CLASS="foo"> `, ` </DIV> ` |
| 153 | ` <div id="foo"\n  class="bar">\n</div> ` |
| 154 | ` <div id="foo" class="bar\n  baz">\n</div> ` |
| 155 | ` <div>\n*foo* ` |
| 156 | ` <div id="foo"\n*hi* ` |
| 157 | ` <div class\nfoo ` |
| 158 | ` <div *???-&&&-<---\n*foo* ` |
| 159 | ` <div><a href="bar">*foo*</a></div> ` |
| 160 | ` <table><tr><td>\nfoo\n</td></tr></table> ` |
| 161 | ```` <div></div>\n``` c\nint x = 33;\n``` ```` |
| 162 | ` <a href="foo">\n*bar*\n</a> ` |
| 163 | ` <Warning>\n*bar*\n</Warning> ` |
| 164 | ` <i class="foo">\n*bar*\n</i> ` |
| 165 | ` </ins>\n*bar* ` |
| 166 | ` <del>\n*foo*\n</del> ` |
| 167 | ` <del> `, ` </del> ` |
| 168 | ` <del> `, ` </del> ` |
| 169 | ` <pre language="haskell"><code>\nimport Text.HTML.TagSoup\n\nma… ` |
| 170 | ` <script type="text/javascript">\n// JavaScript example\n\ndocu… ` |
| 171 | ` <textarea>\n\n*foo*\n\n_bar_\n\n</textarea> ` |
| 172 | ` <style\n  type="text/css">\nh1 {color:red;}\n\np {color:blue;}… ` |
| 173 | ` <style\n  type="text/css">\n\nfoo ` |
| 174 | ` <div>\nfoo ` |
| 175 | ` <div> ` |
| 176 | ` <style>p{color:red;}</style> ` |
| 177 | ` <!-- foo -->*bar* ` |
| 178 | ` <script>\nfoo\n</script>1. *bar* ` |
| 179 | ` <!-- Foo\n\nbar\n   baz --> ` |
| 180 | ` <?php\n\n  echo '>';\n\n?> ` |
| 181 | ` <!DOCTYPE html> ` |
| 182 | ` <![CDATA[\nfunction matchwo(a,b)\n{\n  if (a < b && a < 0) the… ` |
| 183 | `   <!-- foo --> ` |
| 184 | `   <div> ` |
| 185 | ` <div>\nbar\n</div> ` |
| 186 | ` <div>\nbar\n</div>\n*foo* ` |
| 187 | ` <a href="bar"> ` |
| 188 | ` <div> `, ` </div> ` |
| 189 | ` <div>\n*Emphasized* text.\n</div> ` |
| 190 | `<table>`, `<tr>`, `<td>\nHi\n</td>`, `</tr>`, `</table>` |
| 191 | ` <table> `, `   <tr> `, `   </tr> `, ` </table> ` |
| 201 | ` <bar> ` |
| 308 | ` <!-- --> ` |
| 309 | ` <!-- --> ` |
| 344 | `` <a href="`"> `` |
| 475 | ` <img src="foo" title="*"/> ` |
| 476 | ` <a href="**"> ` |
| 477 | ` <a href="__"> ` |
| 491 | ` <foo\nbar> ` |
| 494 | ` <b> ` |
| 524 | ` <bar attr="](baz)"> ` |
| 536 | ` <bar attr="][ref]"> ` |
| 613 | `<a>`, `<bab>`, `<c2c>` |
| 614 | `<a/>`, `<b2/>` |
| 615 | `<a  />`, `<b2\ndata="foo" >` |
| 616 | ` <a foo="bar" bam = 'baz <em>"</em>'\n_boolean zoop:33=zoop:33 … ` |
| 617 | ` <responsive-image src="foo.jpg" /> ` |
| 623 | `</a>`, `</foo >` |
| 625 | ` <!-- this is a --\ncomment - with hyphens --> ` |
| 626 | ` <!--> `, ` <!---> ` |
| 627 | ` <?php echo $a; ?> ` |
| 628 | ` <!ELEMENT br EMPTY> ` |
| 629 | ` <![CDATA[>&<]]> ` |
| 630 | ` <a href="&ouml;"> ` |
| 631 | ` <a href="\*"> ` |
| 642 | ` <a href="foo  \nbar"> ` |
| 643 | ` <a href="foo\\nbar"> ` |

## Compiler notes

The pinned `TYPE_REFERENCE.md` §3.2 documents `to_string(cstring)` as a builtin that copies a command-line argument to a string. A minimal executable using the documented spelling follows.

```npk
mod:conversion;
func:main = int32(cstring[]:argv) {
    string:s = to_string(argv[0i64]);
    exit (s.len =>! int32);
};
func:failsafe = int32(Error:e) {
    pick (e) {
        (OutOfBounds, Unreachable, HeapOom, HeapBadRequest, WildLeak, StackExhausted, MachineFault) { exit 1i32; },
        (*) { exit 1i32; }
    }
};
```

At `3a45b7c4`, both build attempts stopped before optimization with exit 1 and ``NITPICK-RESOLVE-002 conversion.npk:3:16: cannot find `to_string` in this scope``. The expected result was successful name resolution and a string containing the argument bytes. No executable was produced. Sol had already reported this documentation/compiler discrepancy in the lab's `2026-12-02-sol-nio-errors` report. The driver uses a scoped `string_from_bytes` view over the argument's pointer and measured length.

## Handoff

This workspace copy has an empty, read-only `.git` directory. The driver, harness and log are in the assigned folder for sync and commit on `work/commonmark`.
