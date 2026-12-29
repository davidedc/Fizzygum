#!/usr/bin/env python3
"""u2-docs.py <abs Fizzygum clone> : UNIT 2's words in the living docs -- the menu half of a command's row
(docs/architecture/toolbars.md, 5.2). The anchor is asserted to occur exactly once before the write."""
import sys, os

F = sys.argv[1]
path = os.path.join(F, 'docs/architecture/toolbars.md')
old = """- A command that `launches` has no subject: its cell always has something to act on.
"""
new = """- A command that `launches` has no subject: its cell always has something to act on.
- **A command's row in a widget's own menu** (`CommandCatalog.addRowTo menu, name, subject`): a text's menu shows
  bold, italic, the three horizontal alignments and the font from the rows its toolbar's cells read. The menu's row
  dispatches to the catalog (`performFromMenu`, the gesture's adapter; the font's row opens its values beside it,
  `openChoiceFromMenu`, and a value's row is `chooseFromMenu`), its subject the widget the menu is about, bound as
  an argument where a cell finds its subject at each press. It is ticked by the catalog's own readers (`isOnFor`,
  `chosenFor`), announced by the subject's changes, and enabled by the menu's own answer (a text's
  `_editingRowEnablement`: an edit, so greyed in view-mode content). A text holds no menu action of its own for a
  command: the act, the tick and the font's values are stated once, in the row. The menu still says its own words
  for a row where they differ from the command's name (`opts.label`, `opts.toolTip`).
"""
text = open(path, encoding='utf-8').read()
assert text.count(old) == 1, 'anchor occurs %d times' % text.count(old)
with open(path, 'w', encoding='utf-8') as f:
    f.write(text.replace(old, new))
print('u2-docs: 1 file edited')
