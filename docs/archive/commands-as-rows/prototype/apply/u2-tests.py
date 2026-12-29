#!/usr/bin/env python3
"""u2-tests.py <abs Fizzygum-tests clone> <abs Fizzygum clone> : UNIT 2's test edits -- three tests called the text
menu's two flips (toggleWeight, toggleItalic), which are gone: a text's weight and slant are set by their public
setters (setBold, setItalic), which is what the flips called. Same pixels, same values.

Every anchor is asserted to occur exactly once BEFORE the first write.
"""
import sys, os

T, F = sys.argv[1], sys.argv[2]
edits = {}


def edit(root, path, old, new):
    edits.setdefault(os.path.join(root, path), []).append((old, new))


def test(name, suffix):
    return 'tests/SystemTest_%s/SystemTest_%s%s' % (name, name, suffix)


edit(T, test('macroColdPendingTextStampsItsLetters', '_automationCommands.js'),
     "  pending?.toggleWeight()\n  pending?.toggleItalic()\n",
     "  pending?.setBold true\n  pending?.setItalic true\n")
edit(T, test('macroMixedToolbarKeepsEveryLookCurrent', '_automationCommands.js'),
     "  para.toggleWeight()\n",
     "  para.setBold true\n")
FILL = 'macroTextWdgtFillModesWeightAndPasteOverSelection'
edit(T, test(FILL, '_automationCommands.js'),
     """  # "Bold" (StringWdgt.coffee:965, toggleWeight) -- the suite's only asserted bold pixels.
  txt.toggleWeight()
""",
     """  # Bold, by the setter the "Bold" row and the bold tool call (StringWdgt.setBold) -- the suite's only asserted
  # bold pixels.
  txt.setBold true
""")
edit(T, test(FILL, '_automationCommands.js'),
     """  # "Bold" again (its tick cleared) -- the same toggle back. Nothing else changed in between, so this must be a
  # perfect round-trip.
  txt.toggleWeight()
""",
     """  # Normal weight again (the row's tick cleared). Nothing else changed in between, so this must be a
  # perfect round-trip.
  txt.setBold false
""")
edit(T, test(FILL, '.js'),
     "(3) BOLD -- toggleWeight (StringWdgt.coffee:1034-1036, the 'Bold' row, ticked while bold) renders",
     "(3) BOLD -- setBold (the setter the 'Bold' row and the bold tool call; the row is ticked while bold) renders")
edit(F, 'src/macros/MACRO-PATTERNS.md',
     "  `txt.toggleWeight()` twice (bold → normal weight, `:1034-1036`) is a perfect round-trip",
     "  `txt.setBold true` then `txt.setBold false` (bold → normal weight) is a perfect round-trip")

texts = {}
for full, pairs in edits.items():
    text = open(full, encoding='utf-8').read()
    for old, new in pairs:
        assert text.count(old) == 1, '%s: anchor occurs %d times: %r' % (full, text.count(old), old[:90])
        text = text.replace(old, new)
    texts[full] = text
for full, text in texts.items():
    with open(full, 'w', encoding='utf-8') as f:
        f.write(text)
print('u2-tests: %d files edited' % len(texts))
