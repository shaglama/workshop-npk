# commonmark

A port of a CommonMark Markdown-to-HTML converter to Nitpick. Planned: the source project, its licence and the plan come first.

## Deliberate differences from cmark 0.31.2

Two behaviours where the port deliberately does not match cmark byte for byte, both found by management's acceptance review (2026-12-03) and ruled deliberate by the manager:

- **Sourcepos of an empty ATX heading after a leading space.** For ` #`, cmark emits `data-sourcepos="1:2-1:0"` — an end column of 0, before its start. The port emits `1:2-1:2`. The port's answer is the sensible one; cmark's is a bug.
- **A leading space in a list item after a reference definition, then a lazy line.** For `+ [o]:"` followed by ` [`, cmark gives `<li> [</li>`; the port gives `<li>[</li>`. The spec strips leading whitespace from paragraph content, so the port follows the spec and cmark keeps the space.
