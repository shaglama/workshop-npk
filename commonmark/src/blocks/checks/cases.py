"""Expected block trees worked from the 0.31.2 spec and tagged blocks.c.

Rows use byte columns. Each | introduces bytes in Python literal notation,
translated to hex for unambiguous comparison with the public tree dump.
"""
import ast


def tree(rows):
    result = []
    for row in rows.strip("\n").splitlines():
        fields = row.split(" |")
        data = [ast.literal_eval(value) for value in fields[1:]]
        result.append(fields[0] + "".join(" |" + (s.encode() if isinstance(s, str) else s).hex()
                                          for s in data))
    return ("\n".join(result) + "\n").encode()


# name, original bytes, expected tree, validate UTF-8
CASES = []


def case(name, source, rows, validate=False):
    CASES.append((name, source.encode() if isinstance(source, str) else source, tree(rows), validate))


case("empty", "", "doc 1:1-0:0")
case("atx-closing-hashes", "  ## A  ###  \n#\n", r"""
doc 1:1-2:1
 head 1:3-1:6 2 0 |'A'
 head 2:1-2:1 1 0 |''
""")
case("setext-or-thematic", "---\nFirst\n second\n===\n\n- - -", r"""
doc 1:1-6:5
 hr 1:1-1:3
 head 2:1-5:0 1 1 |'First\nsecond\n'
 hr 6:1-6:5
""")
case("nested-lazy-crlf", "> - first\r\nlazy\r>   next\n>\n> end", r"""
doc 1:1-5:5
 quote 1:1-5:5
  list 1:3-4:1 bullet 0 0 45 0 2 1
   item 1:3-4:1 bullet 0 0 45 0 2 0
    para 1:5-3:8 |'first\nlazy\nnext\n'
  para 5:3-5:5 |'end\n'
""")
case("ordered-padding-loose", "  7) one\n\n  8) two\n", r"""
doc 1:1-3:8
 list 1:3-3:8 ordered 7 2 0 2 3 0
  item 1:3-2:0 ordered 7 2 0 2 3 0
   para 1:6-1:8 |'one\n'
  item 3:3-3:8 ordered 8 2 0 2 3 0
   para 3:6-3:8 |'two\n'
""")
case("list-interruption", "a\n2. b\n+\n1. c\n2. d", r"""
doc 1:1-5:4
 para 1:1-3:1 |'a\n2. b\n+\n'
 list 4:1-5:4 ordered 1 1 0 0 3 1
  item 4:1-4:4 ordered 1 1 0 0 3 0
   para 4:4-4:4 |'c\n'
  item 5:1-5:4 ordered 2 1 0 0 3 0
   para 5:4-5:4 |'d\n'
""")
case("list-loose-within-item", "- a\n\n  b", r"""
doc 1:1-3:3
 list 1:1-3:3 bullet 0 0 45 0 2 0
  item 1:1-3:3 bullet 0 0 45 0 2 0
   para 1:3-1:3 |'a\n'
   para 3:3-3:3 |'b\n'
""")
case("nested-list", "* a\n  + b\n* c", r"""
doc 1:1-3:3
 list 1:1-3:3 bullet 0 0 42 0 2 1
  item 1:1-2:5 bullet 0 0 42 0 2 0
   para 1:3-1:3 |'a\n'
   list 2:3-2:5 bullet 0 0 43 0 2 1
    item 2:3-2:5 bullet 0 0 43 0 2 0
     para 2:5-2:5 |'b\n'
  item 3:1-3:3 bullet 0 0 42 0 2 0
   para 3:3-3:3 |'c\n'
""")
case("indented-code", "\tfoo  \n    \n    bar\t\n\nend", r"""
doc 1:1-5:3
 code 1:2-4:0 0 0 0 0 |'' |'foo  \n\nbar\t\n'
 para 5:1-5:3 |'end\n'
""")
case("partial-tab-after-marker", "-\t\tfoo", r"""
doc 1:1-1:6
 list 1:1-1:6 bullet 0 0 45 0 2 1
  item 1:1-1:6 bullet 0 0 45 0 2 0
   code 1:3-1:6 0 0 0 0 |'' |'  foo\n'
""")
case("fence-info-and-offset", "  ~~~ &#32;a&amp;b\\!&#32;\r\n\tX\r ~~\n   ~~~~ ", r"""
doc 1:1-4:8
 code 1:3-4:8 1 3 2 126 |'a&b!' |'  X\n~~\n'
""")
case("unclosed-fence", "> ```\n> hi\nelse", r"""
doc 1:1-3:4
 quote 1:1-2:4
  code 1:3-3:4 1 3 0 96 |'' |'hi\n'
 para 3:1-3:4 |'else\n'
""")
case("fence-outdented-from-list", "- ~~~\na\n", r"""
doc 1:1-2:1
 list 1:1-1:5 bullet 0 0 45 0 2 1
  item 1:1-1:5 bullet 0 0 45 0 2 0
   code 1:3-2:1 1 3 0 126 |'' |''
 para 2:1-2:1 |'a\n'
""")
case("list-fence-retains-blanks", "- ~~~\n  a\n\n\n\n  b\n  ~~~", r"""
doc 1:1-7:5
 list 1:1-7:5 bullet 0 0 45 0 2 1
  item 1:1-7:5 bullet 0 0 45 0 2 0
   code 1:3-7:5 1 3 0 126 |'' |'a\n\n\n\nb\n'
""")
case("fence-length-cap", "~" * 256 + "\ntext\n" + "~" * 255, r"""
doc 1:1-3:255
 code 1:1-3:255 1 255 0 126 |'' |'text\n'
""")
# A terminating HTML delimiter closes immediately, with cmark's previous-line
# endpoint. Types 6 and 7 close on a blank line. <script/> matches only 7.
for num, start, end in [(1, "<ScRiPt>", "</pre>"), (2, "<!--", "-->"), (3, "<?", "?>"),
                        (4, "<!Doctype", ">"), (5, "<![CDATA[", "]]>")]:
    literal = start + "\n\n" + end + "\n"
    case(f"html-{num}", literal + "P", f"doc 1:1-4:1\n html 1:1-2:0 {num} |{literal!r}\n para 4:1-4:1 |'P\\n'")
for num, start in [(6, "<div>"), (7, "<script/>")]:
    literal = start + "\nraw\n"
    case(f"html-{num}", literal + "\nP", f"doc 1:1-4:1\n html 1:1-2:3 {num} |{literal!r}\n para 4:1-4:1 |'P\\n'")
case("html-interruption", "p\n<x>\n<div>\n\n", r"""
doc 1:1-4:0
 para 1:1-2:3 |'p\n<x>\n'
 html 3:1-3:5 6 |'<div>\n'
""")
case("definition-after-use", "[a]\r\n\r\n[A]: /one 'title'\r\n[b]: <two>\n[A]: /lost", r"""
doc 1:1-5:10
 para 1:1-1:3 |'[a]\n'
ref a |'/one' |'title'
ref b |'two' |''
""")
case("definition-before-setext", "[a]: /u\nbody\n---", r"""
doc 1:1-3:3
 head 1:1-3:3 2 1 |'body\n'
ref a |'/u' |''
""")
case("definition-only-before-setext", "[a]: /u\n---", r"""
doc 1:1-2:3
 para 1:1-2:3 |'---\n'
ref a |'/u' |''
""")
case("bom-and-nul", b"\xef\xbb\xbf# \xc3\xa9\r\n\nA\0B", r"""
doc 1:1-3:5
 head 1:1-1:4 1 0 |'é'
 para 3:1-3:5 |'A�B\n'
""")
case("unvalidated-bytes", b"X\xff\xc3\xa9", r"doc 1:1-1:4" + "\n" + r" para 1:1-1:4 |b'X\xff\xc3\xa9\n'")
case("validated-bytes", b"X\xff\xc3\xa9", r"doc 1:1-1:6" + "\n" + r" para 1:1-1:6 |'X�é\n'", True)

# Finding 9. blocks.c add_child finalizes a list that cannot hold the new
# block (here a block quote, or a list of another type) before the unmatched
# item and paragraph inside it are finalized, so the definitions-only
# paragraph still follows `a` when tightness is decided: loose. With a blank
# line first, that paragraph is gone by then: tight. A lazy line keeps a
# second paragraph: loose either way. The label is `a` (the finding used
# `o`) because the harness looks up only a, b and budget.
case("definitions-only-item-end-closed-by-quote", "1. a\n\n   [a]: x\n>", r"""
doc 1:1-4:1
 list 1:1-3:9 ordered 1 1 0 0 3 0
  item 1:1-3:9 ordered 1 1 0 0 3 0
   para 1:4-1:4 |'a\n'
 quote 4:1-4:1
ref a |'x' |''
""")
case("definitions-only-item-end-closed-by-list", "1. a\n\n   [a]: x\n- b", r"""
doc 1:1-4:3
 list 1:1-3:9 ordered 1 1 0 0 3 0
  item 1:1-3:9 ordered 1 1 0 0 3 0
   para 1:4-1:4 |'a\n'
 list 4:1-4:3 bullet 0 0 45 0 2 1
  item 4:1-4:3 bullet 0 0 45 0 2 0
   para 4:3-4:3 |'b\n'
ref a |'x' |''
""")
case("definitions-only-item-end-blank-first", "1. a\n\n   [a]: x\n\n>", r"""
doc 1:1-5:1
 list 1:1-4:0 ordered 1 1 0 0 3 1
  item 1:1-4:0 ordered 1 1 0 0 3 0
   para 1:4-1:4 |'a\n'
 quote 5:1-5:1
ref a |'x' |''
""")
case("definitions-then-lazy-line", "1. a\n\n   [a]: x\nb", r"""
doc 1:1-4:1
 list 1:1-4:1 ordered 1 1 0 0 3 0
  item 1:1-4:1 ordered 1 1 0 0 3 0
   para 1:4-1:4 |'a\n'
   para 3:4-4:1 |'b\n'
ref a |'x' |''
""")

# At 10,000 bytes per hit the floor permits exactly ten. On the second
# document the input totals 110,000 raw bytes, including the CRLFs. Counting
# normalized bytes, even by one byte, would refuse the eleventh lookup.
definition = "[budget]: " + "u" * 10000
case("budget-floor", definition, f"doc 1:1-1:{len(definition)}\nref budget 10")
padding = 110000 - len(definition) - 4
case("budget-raw-input", definition + "\r\n" + " " * padding + "\r\n",
     f"doc 1:1-2:{padding}\nref budget 11")
