"""Hand-worked expected inline ASTs from CommonMark 0.31.2 (`spec/spec.txt`)
and cmark 0.31.2 (`src/inlines.c` and smart punctuation rules).

Every string/bytes field after ` |` is parsed with `ast.literal_eval` and
encoded to lowercase hex so comparisons are byte-exact across UTF-8, NUL, and
whitespace boundaries.
"""
import ast
import struct


def tree(rows: str) -> str:
    stripped = rows.strip("\n")
    if not stripped:
        return ""
    out = []
    for row in stripped.splitlines():
        maxsplit = 2 if row.lstrip().startswith(("link", "image")) else 1
        parts = row.split(" |", maxsplit)
        head = parts[0]
        vals = [ast.literal_eval(v) for v in parts[1:]]
        hex_parts = [
            " |" + (v.encode("utf-8") if isinstance(v, str) else v).hex()
            for v in vals
        ]
        out.append(head + "".join(hex_parts))
    return "\n".join(out) + "\n"


# Each entry: (name, smart, consolidate, budget_or_none, refs, blocks, expected_dump)
# block tuple: (kind_code, raw_str_or_bytes)
#   0 = Paragraph, 1 = Heading(1), 2 = Heading(2),
#   3 = BlockQuote>Paragraph, 4 = List>Item>Paragraph,
#   5 = CodeBlock, 6 = HtmlBlock
CASES = []


def add_case(name, source, expected, *, smart=False, consolidate=True, budget=None, refs=()):
    blocks = [(0, source)] if isinstance(source, (str, bytes)) else list(source)
    CASES.append((name, smart, consolidate, budget, list(refs), blocks, tree(expected)))


# ---------------------------------------------------------------------------
# Group 1: Backslash escapes & HTML5 / numeric character references
# ---------------------------------------------------------------------------
add_case(
    "esc-all-ascii-punct",
    r"\!\"\#\$\%\&\'\(\)\*\+\,\-\.\/\:\;\<\=\>\?\@\[\\\]\^\_\`\{\|\}\~",
    r"""
para
  text |'!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}~'
""",
)

add_case(
    "esc-non-punct",
    "\\\t\\A\\a\\ \\3\\φ\\«",
    r"""
para
  text |'\\\t\\A\\a\\ \\3\\φ\\«'
""",
)

add_case(
    "esc-double-backslash-emph",
    r"\\*emphasis*",
    r"""
para
  text |'\\'
  emph
    text |'emphasis'
""",
)

add_case(
    "esc-suppressed-constructs",
    r"\*not emphasized* \<br/> \[not a link](/foo) \`not code` \&ouml;",
    r"""
para
  text |'*not emphasized* <br/> [not a link](/foo) `not code` &ouml;'
""",
)

add_case(
    "ent-named-and-two-codepoint",
    "&nbsp; &amp; &copy; &AElig; &ClockwiseContourIntegral; &ngE; &acE;",
    r"""
para
  text |'\u00a0 & © Æ ∲ \u2267\u0338 \u223e\u0333'
""",
)

add_case(
    "ent-numeric-dec-hex-invalid",
    "&#35; &#1234; &#992; &#0; &#X22; &#XD06; &#xcab; &#xD800; &#x110000;",
    r"""
para
  text |'# \u04d2 \u03e0 \ufffd " \u0d06 \u0cab \ufffd \ufffd'
""",
)

add_case(
    "ent-nonentities",
    "&nbsp &x; &#; &#x; &#87654321; &#abcdef0; &ThisIsNotDefined; &hi?; &copy",
    r"""
para
  text |'&nbsp &x; &#; &#x; &#87654321; &#abcdef0; &ThisIsNotDefined; &hi?; &copy'
""",
)

add_case(
    "ent-not-structural",
    '&#42;foo&#42; *foo* [a](url &quot;tit&quot;)',
    r"""
para
  text |'*foo* '
  emph
    text |'foo'
  text |' [a](url "tit")'
""",
)

add_case(
    "ent-spaces-before-newline",
    "foo&#32;&#32;\nbar",
    r"""
para
  text |'foo  '
  softbreak
  text |'bar'
""",
)

# ---------------------------------------------------------------------------
# Group 2: Code spans
# ---------------------------------------------------------------------------
add_case(
    "code-basic-and-trailing-tick",
    "`foo` `hi`lo`",
    r"""
para
  code |'foo'
  text |' '
  code |'hi'
  text |'lo`'
""",
)

add_case(
    "code-strip-space-rules",
    "`` foo ` bar `` | ` `` ` | `  ``  ` | ` a` | `\u00a0b\u00a0` | `\u00a0` | `  `",
    r"""
para
  code |'foo ` bar'
  text |' | '
  code |'``'
  text |' | '
  code |' `` '
  text |' | '
  code |' a'
  text |' | '
  code |'\u00a0b\u00a0'
  text |' | '
  code |'\u00a0'
  text |' | '
  code |'  '
""",
)

add_case(
    "code-line-endings-and-interior-spaces",
    "``\nfoo\nbar  \nbaz\n``|`a\r\nb\rc`|`foo   bar \nbaz`",
    r"""
para
  code |'foo bar   baz'
  text |'|'
  code |'a b c'
  text |'|'
  code |'foo   bar  baz'
""",
)

add_case(
    "code-literals-and-precedence",
    [
        (0, r"`foo\`bar`"),
        (0, "`f&ouml;&ouml;`"),
        (0, "*foo`*`"),
        (0, "[not a `link](/foo`)"),
        (0, '`<a href="`">`'),
        (0, "`<https://foo.bar.`baz>`"),
    ],
    r"""
para
  code |'foo\\'
  text |'bar`'
para
  code |'f&ouml;&ouml;'
para
  text |'*foo'
  code |'*'
para
  text |'[not a '
  code |'link](/foo'
  text |')'
para
  code |'<a href="'
  text |'">`'
para
  code |'<https://foo.bar.'
  text |'baz>`'
""",
)

add_case(
    "code-unmatched-and-escaped-opener",
    [
        (0, "```foo``"),
        (0, "`foo"),
        (0, "`foo``bar``"),
        (0, r"\``foo`"),
    ],
    r"""
para
  text |'```foo``'
para
  text |'`foo'
para
  text |'`foo'
  code |'bar'
para
  text |'`'
  code |'foo'
""",
)

# ---------------------------------------------------------------------------
# Group 3: Emphasis and strong emphasis (Rules 1–17)
# ---------------------------------------------------------------------------
add_case(
    "emph-rule1-and-unicode",
    '*foo bar* | a * foo bar* | a*"foo"* | *\u00a0a\u00a0* | *$*alpha. *£*bravo. *€*charlie.',
    r"""
para
  emph
    text |'foo bar'
  text |' | a * foo bar* | a*"foo"* | *\u00a0a\u00a0* | *$*alpha. *£*bravo. *€*charlie.'
""",
)

add_case(
    "emph-intraword-star-vs-underscore",
    "foo*bar* 5*6*78 *foo*bar foo**bar** **foo**bar | foo_bar_ 5_6_78 пристаням_стремятся_ _foo_bar __foo__bar",
    r"""
para
  text |'foo'
  emph
    text |'bar'
  text |' 5'
  emph
    text |'6'
  text |'78 '
  emph
    text |'foo'
  text |'bar foo'
  strong
    text |'bar'
  text |' '
  strong
    text |'foo'
  text |'bar | foo_bar_ 5_6_78 пристаням_стремятся_ _foo_bar __foo__bar'
""",
)

add_case(
    "emph-underscore-punctuation-flanking",
    [
        (0, "_foo bar_"),
        (0, 'a_"foo"_'),
        (0, 'aa_"bb"_cc'),
        (0, "foo-_(bar)_"),
        (0, "_(bar)_."),
        (0, "_foo_bar_baz_"),
        (0, "foo-__(bar)__"),
        (0, "__(bar)__."),
        (0, "__foo__bar__baz__"),
    ],
    r"""
para
  emph
    text |'foo bar'
para
  text |'a_"foo"_'
para
  text |'aa_"bb"_cc'
para
  text |'foo-'
  emph
    text |'(bar)'
para
  emph
    text |'(bar)'
  text |'.'
para
  emph
    text |'foo_bar_baz'
para
  text |'foo-'
  strong
    text |'(bar)'
para
  strong
    text |'(bar)'
  text |'.'
para
  strong
    text |'foo__bar__baz'
""",
)

add_case(
    "emph-nested-parens-and-mismatches",
    "_foo* | *foo bar * | *(*foo) | *(*foo*)* | _(_foo_)_ | *(**foo**)* | _(__foo__)_",
    r"""
para
  text |'_foo* | *foo bar * | *(*foo) | '
  emph
    text |'('
    emph
      text |'foo'
    text |')'
  text |' | '
  emph
    text |'('
    emph
      text |'foo'
    text |')'
  text |' | '
  emph
    text |'('
    strong
      text |'foo'
    text |')'
  text |' | '
  emph
    text |'('
    strong
      text |'foo'
    text |')'
""",
)

add_case(
    "emph-rule9-10-mod3-torture",
    "*foo**bar**baz* | *foo**bar* | ***foo** bar* | *foo **bar*** | *foo**bar*** | foo***bar***baz | foo******bar*********baz",
    r"""
para
  emph
    text |'foo'
    strong
      text |'bar'
    text |'baz'
  text |' | '
  emph
    text |'foo**bar'
  text |' | '
  emph
    strong
      text |'foo'
    text |' bar'
  text |' | '
  emph
    text |'foo '
    strong
      text |'bar'
  text |' | '
  emph
    text |'foo'
    strong
      text |'bar'
  text |' | foo'
  emph
    strong
      text |'bar'
  text |'baz | foo'
  strong
    strong
      strong
        text |'bar'
  text |'***baz'
""",
)

add_case(
    "emph-mod3-original-run-length",
    [
        (0, "foo****bar**baz*"),
        (0, "foo*****bar**baz*"),
        (0, "a*b**c*****"),
    ],
    r"""
para
  text |'foo***'
  emph
    text |'bar**baz'
para
  text |'foo***'
  strong
    text |'bar'
  text |'baz*'
para
  text |'a*b'
  strong
    text |'c'
  text |'***'
""",
)

add_case(
    "emph-rule11-12-excess-delims",
    [
        (0, "foo ***"),
        (0, r"foo *\**"),
        (0, "**foo*"),
        (0, "*foo**"),
        (0, "***foo**"),
        (0, "****foo*"),
        (0, "**foo***"),
        (0, "*foo****"),
        (0, "__foo_"),
        (0, "_foo__"),
        (0, "____foo_"),
        (0, "_foo____"),
    ],
    r"""
para
  text |'foo ***'
para
  text |'foo '
  emph
    text |'*'
para
  text |'*'
  emph
    text |'foo'
para
  emph
    text |'foo'
  text |'*'
para
  text |'*'
  strong
    text |'foo'
para
  text |'***'
  emph
    text |'foo'
para
  strong
    text |'foo'
  text |'*'
para
  emph
    text |'foo'
  text |'***'
para
  text |'_'
  emph
    text |'foo'
para
  emph
    text |'foo'
  text |'_'
para
  text |'___'
  emph
    text |'foo'
para
  emph
    text |'foo'
  text |'___'
""",
)

add_case(
    "emph-rules13-to-17",
    "*_foo_* | _*foo*_ | ****foo**** | ***foo*** | _____foo_____ | *foo _bar* baz_ | *foo __bar *baz bim__ bam* | **foo **bar baz** | *foo *bar baz*",
    r"""
para
  emph
    emph
      text |'foo'
  text |' | '
  emph
    emph
      text |'foo'
  text |' | '
  strong
    strong
      text |'foo'
  text |' | '
  emph
    strong
      text |'foo'
  text |' | '
  emph
    strong
      strong
        text |'foo'
  text |' | '
  emph
    text |'foo _bar'
  text |' baz_ | '
  emph
    text |'foo '
    strong
      text |'bar *baz bim'
    text |' bam'
  text |' | **foo '
  strong
    text |'bar baz'
  text |' | *foo '
  emph
    text |'bar baz'
""",
)

# Finding 8 (cmark scan_delims, inlines.c l.434-463): a neighbour that fails
# to decode as UTF-8 counts as a line feed for flanking, on both sides. On the
# before side cmark walks back over every continuation byte and uses whatever
# decodes there, even with continuation bytes left over. A genuine U+FFFD
# (EF BF BD) decodes normally and stays punctuation.
add_case(
    "emph-flank-invalid-utf8-after",
    [
        (0, b"**.*\xad"),
        (0, b"__<_\xea"),
        (0, b"_>__\xc2"),
        (0, b"**]*\xe3"),
        (0, b"**.*\xef\xbf\xbd"),
    ],
    r"""
para
  text |'*'
  emph
    text |'.'
  text |b'\xad'
para
  text |'_'
  emph
    text |'<'
  text |b'\xea'
para
  emph
    text |'>'
  text |b'_\xc2'
para
  text |'*'
  emph
    text |']'
  text |b'\xe3'
para
  text |b'**.*\xef\xbf\xbd'
""",
)

add_case(
    "emph-flank-invalid-utf8-before",
    [
        (0, b"\xad**.*"),
        (0, b"a\xad_b_"),
        (0, b"a\x80\x80\x80\x80_b_"),
        (0, b"\xef\xbf\xbd_b_"),
    ],
    r"""
para
  text |b'\xad*'
  emph
    text |'.'
para
  text |b'a\xad_b_'
para
  text |b'a\x80\x80\x80\x80_b_'
para
  text |b'\xef\xbf\xbd'
  emph
    text |'b'
""",
)

# ---------------------------------------------------------------------------
# Group 4: Links and images (inline, full/collapsed/shortcut refs, budget)
# ---------------------------------------------------------------------------
add_case(
    "link-inline-basic-and-empty",
    '[link](/uri "title") | [link](/uri) | [](./target.md) | [link]() | [link](<>) | []()',
    r"""
para
  link |'/uri' |'title'
    text |'link'
  text |' | '
  link |'/uri' |''
    text |'link'
  text |' | '
  link |'./target.md' |''
  text |' | '
  link |'' |''
    text |'link'
  text |' | '
  link |'' |''
    text |'link'
  text |' | '
  link |'' |''
""",
)

add_case(
    "link-inline-pointy-and-linebreaks",
    r"[link](/my uri) | [link](</my uri>) | [link](foo" + "\n" + r"bar) | [link](<foo" + "\n" + r"bar>) | [a](<b)c>) | [link](<foo\>) | [a](<b>c)",
    r"""
para
  text |'[link](/my uri) | '
  link |'/my uri' |''
    text |'link'
  text |' | [link](foo'
  softbreak
  text |'bar) | [link]('
  html_inline |'<foo\nbar>'
  text |') | '
  link |'b)c' |''
    text |'a'
  text |' | [link](<foo>) | [a]('
  html_inline |'<b>'
  text |'c)'
""",
)

add_case(
    "link-inline-parens-and-escapes",
    r"[link](\(foo\)) | [link](foo(and(bar))) | [link](foo(and(bar)) | [link](foo\(and\(bar\)) | [link](foo\)\:) | [link](foo\bar)",
    r"""
para
  link |'(foo)' |''
    text |'link'
  text |' | '
  link |'foo(and(bar))' |''
    text |'link'
  text |' | [link](foo(and(bar)) | '
  link |'foo(and(bar)' |''
    text |'link'
  text |' | '
  link |'foo):' |''
    text |'link'
  text |' | '
  link |'foo\\bar' |''
    text |'link'
""",
)

add_case(
    "link-inline-titles-and-cleaning",
    '[link](foo%20b&auml;) | [link]("title") | [link](/url \'title\') | [link](/url (title)) | [link](/url "title \\"&quot;") | [link](/url\u00a0"title") | [link](/url "title "and" title") | [link](   /uri\n  "  spaced title  "  )',
    r"""
para
  link |'foo%20bä' |''
    text |'link'
  text |' | '
  link |'"title"' |''
    text |'link'
  text |' | '
  link |'/url' |'title'
    text |'link'
  text |' | '
  link |'/url' |'title'
    text |'link'
  text |' | '
  link |'/url' |'title ""'
    text |'link'
  text |' | '
  link |'/url\u00a0"title"' |''
    text |'link'
  text |' | [link](/url "title "and" title") | '
  link |'/uri' |'  spaced title  '
    text |'link'
""",
)

add_case(
    "link-nesting-and-precedence",
    r"[link [foo [bar]]](/uri) | [link [bar](/uri) | [link \[bar](/uri) | [link *foo **bar** `#`*](/uri) | [![moon](moon.jpg)](/uri) | *[foo*](/uri) | [foo *bar](baz*)",
    r"""
para
  link |'/uri' |''
    text |'link [foo [bar]]'
  text |' | [link '
  link |'/uri' |''
    text |'bar'
  text |' | '
  link |'/uri' |''
    text |'link [bar'
  text |' | '
  link |'/uri' |''
    text |'link '
    emph
      text |'foo '
      strong
        text |'bar'
      text |' '
      code |'#'
  text |' | '
  link |'/uri' |''
    image |'moon.jpg' |''
      text |'moon'
  text |' | *'
  link |'/uri' |''
    text |'foo*'
  text |' | '
  link |'baz*' |''
    text |'foo *bar'
""",
)

add_case(
    "link-no-links-inside-links",
    "[foo [bar](/u1)](/u2) | [foo *[bar [baz](/u1)](/u2)*](/u3) | ![[[foo](uri1)](uri2)](uri3)",
    r"""
para
  text |'[foo '
  link |'/u1' |''
    text |'bar'
  text |'](/u2) | [foo '
  emph
    text |'[bar '
    link |'/u1' |''
      text |'baz'
    text |'](/u2)'
  text |'](/u3) | '
  image |'uri3' |''
    text |'['
    link |'uri1' |''
      text |'foo'
    text |'](uri2)'
""",
)

add_case(
    "link-references-all-forms",
    r"[foo][BaR] | [ẞ] | [Baz][Foo bar] | [bar][] | [Bar] | \[bar] | [bar][foo\!]",
    r"""
para
  link |'/url*' |'ti*tle'
    text |'foo'
  text |' | '
  link |'/german' |''
    text |'ẞ'
  text |' | '
  link |'/ws' |'t'
    text |'Baz'
  text |' | '
  link |'/url*' |'ti*tle'
    text |'bar'
  text |' | '
  link |'/url*' |'ti*tle'
    text |'Bar'
  text |' | [bar] | [bar][foo!]'
""",
    refs=[
        ("bar", r" /url\* ", r'"ti\*tle"'),
        ("bar", "/ignored-duplicate", '"dup"'),
        ("SS", "/german", ""),
        ("Foo\n  bar", "/ws", "'t'"),
        ("foo!", "/bang", ""),
    ],
)

add_case(
    "link-references-chaining-and-fallbacks",
    "[foo]() | [foo](not a link) | [foo][bar][baz] | [foo][ref[] | [foo][unclosed",
    r"""
para
  link |'' |''
    text |'foo'
  text |' | '
  link |'/url1' |''
    text |'foo'
  text |'(not a link) | [foo]'
  link |'/url3' |''
    text |'bar'
  text |' | '
  link |'/url1' |''
    text |'foo'
  text |'[ref[] | '
  link |'/url1' |''
    text |'foo'
  text |'[unclosed'
""",
    refs=[
        ("foo", "/url1", ""),
        ("baz", "/url3", ""),
    ],
)

add_case(
    "link-references-nested-and-precedence",
    [
        (0, "[*foo* bar]"),
        (0, "[[*foo* bar]]"),
        (0, "[foo [bar](/uri)][ref]"),
        (0, "*[foo*][ref]"),
        (0, "[foo *bar][ref]*"),
    ],
    r"""
para
  link |'/url' |'title'
    emph
      text |'foo'
    text |' bar'
para
  text |'['
  link |'/url' |'title'
    emph
      text |'foo'
    text |' bar'
  text |']'
para
  text |'[foo '
  link |'/uri' |''
    text |'bar'
  text |']'
  link |'/r' |''
    text |'ref'
para
  text |'*'
  link |'/r' |''
    text |'foo*'
para
  link |'/r' |''
    text |'foo *bar'
  text |'*'
""",
    refs=[
        ("*foo* bar", "/url", '"title"'),
        ("ref", "/r", ""),
    ],
)

add_case(
    "images-all-forms",
    r'![foo](/url "title") | ![foo *bar*] | ![foo [bar](/url)](/url2) | ![foo *bar*][] | ![Foo][bar] | ![[foo]] | !\[bar] | \![bar]',
    r"""
para
  image |'/url' |'title'
    text |'foo'
  text |' | '
  image |'train.jpg' |'train & tracks'
    text |'foo '
    emph
      text |'bar'
  text |' | '
  image |'/url2' |''
    text |'foo '
    link |'/url' |''
      text |'bar'
  text |' | '
  image |'train.jpg' |'train & tracks'
    text |'foo '
    emph
      text |'bar'
  text |' | '
  image |'/b' |''
    text |'Foo'
  text |' | ![[foo]] | ![bar] | !'
  link |'/b' |''
    text |'bar'
""",
    refs=[
        ("foo *bar*", "train.jpg", '"train &amp; tracks"'),
        ("bar", "/b", ""),
    ],
)

add_case(
    "link-ref-budget-exhaustion",
    "[big] [big] [big]",
    r"""
para
  link |'/1234567890' |'12345'
    text |'big'
  text |' '
  link |'/1234567890' |'12345'
    text |'big'
  text |' [big]'
""",
    budget=32,
    refs=[("big", "/1234567890", '"12345"')],
)

# ---------------------------------------------------------------------------
# Group 5: Autolinks & Raw HTML Inline (including Part 4 caller duties)
# ---------------------------------------------------------------------------
add_case(
    "autolinks-uri-and-email",
    r"<http://foo.bar.baz> | <https://foo.bar.baz/test?q=hello&id=22&boolean> | <MAILTO:FOO@BAR.BAZ> | <https://example.com/\[\> | <foo@bar.example.com> | <foo+special@Bar.baz-bar0.com>",
    r"""
para
  link |'http://foo.bar.baz' |''
    text |'http://foo.bar.baz'
  text |' | '
  link |'https://foo.bar.baz/test?q=hello&id=22&boolean' |''
    text |'https://foo.bar.baz/test?q=hello&id=22&boolean'
  text |' | '
  link |'MAILTO:FOO@BAR.BAZ' |''
    text |'MAILTO:FOO@BAR.BAZ'
  text |' | '
  link |'https://example.com/\\[\\' |''
    text |'https://example.com/\\[\\'
  text |' | '
  link |'mailto:foo@bar.example.com' |''
    text |'foo@bar.example.com'
  text |' | '
  link |'mailto:foo+special@Bar.baz-bar0.com' |''
    text |'foo+special@Bar.baz-bar0.com'
""",
)

add_case(
    "autolinks-entity-amp",
    "<http://a/&amp;>",
    r"""
para
  link |'http://a/&' |''
    text |'http://a/&'
""",
)

add_case(
    "autolinks-entity-num-hash",
    "<http://a/&#35;>",
    r"""
para
  link |'http://a/#' |''
    text |'http://a/#'
""",
)

add_case(
    "autolinks-entity-num-nul",
    "<tp:&#0;>",
    r"""
para
  link |'tp:\ufffd' |''
    text |'tp:\ufffd'
""",
)

add_case(
    "autolinks-entity-named-hex-backslash-nonentity",
    r"<http://a/&ouml;> | <http://a/&#x23;&#X41;> | <http://a/\&amp;> | <http://a/&MadeUpEntity;&copy>",
    r"""
para
  link |'http://a/ö' |''
    text |'http://a/ö'
  text |' | '
  link |'http://a/#A' |''
    text |'http://a/#A'
  text |' | '
  link |'http://a/\\&' |''
    text |'http://a/\\&'
  text |' | '
  link |'http://a/&MadeUpEntity;&copy' |''
    text |'http://a/&MadeUpEntity;&copy'
""",
)

add_case(
    "autolinks-non-matches",
    r"<> | < https://foo.bar > | <m:abc> | <foo.bar.baz> | <foo\+@bar.example.com>",
    r"""
para
  text |'<> | < https://foo.bar > | <m:abc> | <foo.bar.baz> | <foo+@bar.example.com>'
""",
)

add_case(
    "html-inline-valid-tags",
    '<a><bab><c2c> | <a/><b2/> | <a  /><b2\ndata="foo" > | <a foo="bar" bam = \'baz <em>"</em>\'\n_boolean zoop:33=zoop:33 /> | </a></foo >',
    r"""
para
  html_inline |'<a>'
  html_inline |'<bab>'
  html_inline |'<c2c>'
  text |' | '
  html_inline |'<a/>'
  html_inline |'<b2/>'
  text |' | '
  html_inline |'<a  />'
  html_inline |'<b2\ndata="foo" >'
  text |' | '
  html_inline |'<a foo="bar" bam = \'baz <em>"</em>\'\n_boolean zoop:33=zoop:33 />'
  text |' | '
  html_inline |'</a>'
  html_inline |'</foo >'
""",
)

add_case(
    "html-inline-invalid-tags",
    '<33> <__> <a h*#ref="hi"> <a href="hi\'> <a href=hi\'> < a><bar/ > <a href=\'bar\'title=title> </a href="foo"> <a href="\\"">',
    r'''
para
  text |'<33> <__> <a h*#ref="hi"> <a href="hi\'> <a href=hi\'> < a><bar/ > <a href=\'bar\'title=title> </a href="foo"> <a href=""">'
''',
)

add_case(
    "html-inline-comments-pi-decl-cdata",
    "foo <!-- this is a --\ncomment - with hyphens --> | <!--> foo --> | <!---> foo --> | <?php echo $a; ?> | <??> | <!ELEMENT br EMPTY> | <![CDATA[>&<]]>",
    r"""
para
  text |'foo '
  html_inline |'<!-- this is a --\ncomment - with hyphens -->'
  text |' | '
  html_inline |'<!-->'
  text |' foo --> | '
  html_inline |'<!--->'
  text |' foo --> | '
  html_inline |'<?php echo $a; ?>'
  text |' | '
  html_inline |'<??>'
  text |' | '
  html_inline |'<!ELEMENT br EMPTY>'
  text |' | '
  html_inline |'<![CDATA[>&<]]>'
""",
)

# Each unterminated / cut-short form must come out as plain text (Part 4 caller duty).
for _tag_name, _unterm_src in [
    ("html-unterm-pi-short", "<?>"),
    ("html-unterm-pi-body", "<?x"),
    ("html-unterm-pi-half-close", "<?x?"),
    ("html-unterm-pi-triple-q", "<???>"),
    ("html-unterm-decl", "<!x"),
    ("html-unterm-cdata-body", "<![CDATA[x"),
    ("html-unterm-cdata-one-bracket", "<![CDATA[x]"),
    ("html-unterm-cdata-two-brackets", "<![CDATA[x]]"),
    ("html-unterm-cdata-triple-bracket", "<![CDATA[]]]>"),
    ("html-unterm-comment", "<!-- unclosed"),
]:
    add_case(
        _tag_name,
        _unterm_src,
        f"para\n  text |{_unterm_src!r}\n",
    )

# ---------------------------------------------------------------------------
# Group 6: Hard breaks, soft breaks, trimming, and container walks
# ---------------------------------------------------------------------------
add_case(
    "breaks-hard-and-soft",
    "foo  \nbaz\nfoo\\\n     bar\nfoo \n\tbaz\n*foo  \nbar*\n*foo\\\nbar*",
    r"""
para
  text |'foo'
  linebreak
  text |'baz'
  softbreak
  text |'foo'
  linebreak
  text |'bar'
  softbreak
  text |'foo'
  softbreak
  text |'baz'
  softbreak
  emph
    text |'foo'
    linebreak
    text |'bar'
  softbreak
  emph
    text |'foo'
    linebreak
    text |'bar'
""",
)

add_case(
    "breaks-block-ends-headings-and-tabs",
    [
        (0, "foo\\\n"),
        (0, "foo   \n"),
        (1, "foo\\"),
        (2, "  foo *bar*   "),
        (0, "foo\t\nbar"),
        (0, "   \n\t "),
    ],
    r"""
para
  text |'foo\\'
para
  text |'foo'
head 1
  text |'foo\\'
head 2
  text |'foo '
  emph
    text |'bar'
para
  text |'foo'
  softbreak
  text |'bar'
para
""",
)

add_case(
    "breaks-trailing-tab-soft",
    "a\t\nb",
    r"""
para
  text |'a'
  softbreak
  text |'b'
""",
)

add_case(
    "breaks-trailing-space-tab-soft",
    "a \t\nb",
    r"""
para
  text |'a'
  softbreak
  text |'b'
""",
)

add_case(
    "breaks-trailing-tab-two-spaces-hard",
    "a\t  \nb",
    r"""
para
  text |'a'
  linebreak
  text |'b'
""",
)

add_case(
    "breaks-trailing-tabs-boundaries",
    [
        (0, "a  \t\nb"),
        (0, "a\t\t\nb"),
        (0, "*a*\t\nb"),
        (0, "*a*\t  \nb"),
        (0, "a\tb\t\nc"),
        (0, "a\t\\\nb"),
        (0, "a\u00a0\t\nb"),
        (0, "a\t\r\nb"),
    ],
    r"""
para
  text |'a'
  softbreak
  text |'b'
para
  text |'a'
  softbreak
  text |'b'
para
  emph
    text |'a'
  softbreak
  text |'b'
para
  emph
    text |'a'
  linebreak
  text |'b'
para
  text |'a\tb'
  softbreak
  text |'c'
para
  text |'a\t'
  linebreak
  text |'b'
para
  text |'a\u00a0'
  softbreak
  text |'b'
para
  text |'a'
  softbreak
  text |'b'
""",
)

add_case(
    "containers-and-untouched-blocks",
    [
        (3, "quote *em* [r]"),
        (4, "item `code`"),
        (5, "*not parsed*\n"),
        (6, "<em>raw</em>\n"),
    ],
    r"""
quote
  para
    text |'quote '
    emph
      text |'em'
    text |' '
    link |'/q' |''
      text |'r'
list
  item
    para
      text |'item '
      code |'code'
code_block |'*not parsed*\n'
html_block |'<em>raw</em>\n'
""",
    refs=[("r", "/q", "")],
)

add_case(
    "unconsolidated-text-nodes-preserved",
    r"\*a*",
    r"""
para
  text |'*'
  text |'a'
  text |'*'
""",
    consolidate=False,
)

# ---------------------------------------------------------------------------
# Group 7: Smart punctuation (`opts.smart` on vs off)
# ---------------------------------------------------------------------------
add_case(
    "smart-on-quotes-and-dialogue",
    [
        (0, '"Hello," said the \'spider\' --- "\'Shelob\' is my name."'),
        (0, '\'A\', \'B\', and \'C\''),
        (0, '"Unmatched opening quote across paragraph.'),
    ],
    r"""
para
  text |'“Hello,” said the ‘spider’ — “‘Shelob’ is my name.”'
para
  text |'‘A’, ‘B’, and ‘C’'
para
  text |'“Unmatched opening quote across paragraph.'
""",
    smart=True,
)

add_case(
    "smart-on-apostrophes-and-primes",
    [
        (0, "'tis 'twere '80s"),
        (0, "[foo](/url)'s (bar)'s don't 5'8\""),
        (0, "'tis don't"),
    ],
    r"""
para
  text |'’tis ’twere ’80s'
para
  link |'/url' |''
    text |'foo'
  text |'’s (bar)’s don’t 5’8”'
para
  text |'‘tis don’t'
""",
    smart=True,
)

add_case(
    "smart-on-quotes-with-emphasis",
    '"foo *bar" baz* | \'*hello*\' | "*world*"',
    r"""
para
  text |'“foo '
  emph
    text |'bar” baz'
  text |' | ‘'
  emph
    text |'hello'
  text |'’ | “'
  emph
    text |'world'
  text |'”'
""",
    smart=True,
)

add_case(
    "smart-open-paren-empty-double-quotes",
    '(""',
    r"""
para
  text |'(“”'
""",
    smart=True,
)

add_case(
    "smart-open-bracket-empty-double-quotes",
    '[""]',
    r"""
para
  text |'[“”]'
""",
    smart=True,
)

add_case(
    "smart-open-paren-empty-single-quotes",
    "('')",
    r"""
para
  text |'(‘’)'
""",
    smart=True,
)

add_case(
    "smart-bracket-quote-boundaries",
    [
        (0, '("x'),
        (0, '(" x'),
        (0, '(""b'),
        (0, '""'),
        (0, 'a ""'),
        (0, "['']"),
        (0, '("")'),
        (0, '("*a*")'),
        (0, '[""](/u)'),
        (0, ')"", ]"", {""'),
    ],
    r"""
para
  text |'(“x'
para
  text |'(” x'
para
  text |'(”“b'
para
  text |'“”'
para
  text |'a “”'
para
  text |'[‘’]'
para
  text |'(“”)'
para
  text |'(“'
  emph
    text |'a'
  text |'”)'
para
  link |'/u' |''
    text |'“”'
para
  text |')””, ]””, {””'
""",
    smart=True,
)

add_case(
    "smart-on-dashes-and-ellipses",
    "- | -- | --- | ---- | ----- | ------ | ------- | -------- | .. | ... | .... | ..... | ......",
    r"""
para
  text |'- | – | — | –– | —– | —— | —–– | –––– | .. | … | …. | ….. | ……'
""",
    smart=True,
)

add_case(
    "smart-on-escaped-punctuation",
    r'\"quoted\" \'single\' \-- \--- \-\-\- \...',
    r"""
para
  text |'"quoted" \'single\' -- -– --- ...'
""",
    smart=True,
)

add_case(
    "smart-off-ascii-preserved",
    '"Hello" \'world\' -- --- ... 5\'8" \'tis',
    r"""
para
  text |'"Hello" \'world\' -- --- ... 5\'8" \'tis'
""",
    smart=False,
)


def encode_batch() -> bytes:
    buf = bytearray()
    buf += struct.pack("<I", len(CASES))

    def put_bytes(v):
        b = v.encode("utf-8") if isinstance(v, str) else bytes(v)
        buf.extend(struct.pack("<I", len(b)))
        buf.extend(b)

    for name, smart, consolidate, budget, refs, blocks, _expected in CASES:
        put_bytes(name)
        buf.append(1 if smart else 0)
        buf.append(1 if consolidate else 0)
        if budget is None:
            buf.append(0)
            buf.extend(struct.pack("<I", 0))
        else:
            buf.append(1)
            buf.extend(struct.pack("<I", budget))
        buf.extend(struct.pack("<I", len(refs)))
        for lab, rurl, rtit in refs:
            put_bytes(lab)
            put_bytes(rurl)
            put_bytes(rtit)
        buf.extend(struct.pack("<I", len(blocks)))
        for bkind, blit in blocks:
            buf.append(bkind)
            put_bytes(blit)
    return bytes(buf)
