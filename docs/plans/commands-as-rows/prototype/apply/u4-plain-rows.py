#!/usr/bin/env python3
"""u4-plain-rows.py <abs Fizzygum clone> <abs Fizzygum-tests clone> : UNIT 4 (only on the owner's D1 = "all plain") --
the five rows of a text's menu that still start with a typed arrow lose it, so the menu's alignment and fitting
rows read alike: "Align top", "Align middle", "Align bottom", "Expand to fill", "Shrink to fit".
A label is DATA a test finds its row by, so every mention goes at once: the text class's rows and their ticks, the
rows a paragraph leaves out by label, the macro patterns' words, and the tests. Pictures are recaptured, not edited.
Counts are asserted BEFORE the first write; nothing naming an arrowed label may be left after.
"""
import sys, os

F, T = sys.argv[1], sys.argv[2]
PAIRS = [('↑ Align top', 'Align top'), ('⍿ Align middle', 'Align middle'), ('↓ Align bottom', 'Align bottom'),
         ('←→ Expand to fill', 'Expand to fill'), ('→← Shrink to fit', 'Shrink to fit')]
# file -> the number of arrowed labels it holds on the base this was cut against
SRC = {'src/basic-widgets/StringWdgt.coffee': 10, 'src/SimpleTextWdgt.coffee': 5, 'src/macros/MACRO-PATTERNS.md': 5}
TESTS = ['macroAMenuRowPastTheFoldIsPressedOnlyOnceInView', 'macroOverTallMenuScrollsToReachItsLastRow',
         'macroPinnedTextMenuGreysItsEditingRowsInViewMode', 'macroStringEllipsisation', 'macroStringWdgtAlignments',
         'macroStringWdgtAndTextWdgtResizingInLayout', 'macroTextMenuShowsItsStateAsTicks',
         'macroTextWdgtCaretKeepsCorrectAlignment', 'macroTextWdgtFillModesWeightAndPasteOverSelection',
         'macroTextWdgtShrinksToFitLongToken', 'macroTripleClickSelection']


def count(text):
    return sum(text.count(old) for old, _ in PAIRS)


def plain(text):
    for old, new in PAIRS:
        text = text.replace(old, new)
    return text


texts = {}
for rel, expected in SRC.items():
    full = os.path.join(F, rel)
    text = open(full, encoding='utf-8').read()
    assert count(text) == expected, '%s: %d arrowed labels, expected %d' % (rel, count(text), expected)
    texts[full] = plain(text)
per_test = {}
for test in TESTS:
    n = 0
    for suffix in ('.js', '_automationCommands.js'):
        full = os.path.join(T, 'tests', 'SystemTest_' + test, 'SystemTest_%s%s' % (test, suffix))
        text = open(full, encoding='utf-8').read()
        if count(text):
            n += count(text)
            texts[full] = plain(text)
    assert n > 0, '%s names no arrowed label' % test
    per_test[test] = n
for full, text in texts.items():
    with open(full, 'w', encoding='utf-8') as f:
        f.write(text)
# nothing left, in the sources, the harness, the rigs and the tests' own files (a reference's record holds no label)
left = []
for root, where in ((F, 'src'), (T, 'Automator-and-test-harness-src'), (T, 'scripts'), (T, 'tests')):
    for d, dirs, files in os.walk(os.path.join(root, where)):
        dirs[:] = [x for x in dirs if x not in ('automation-assets', 'node_modules')]
        for name in files:
            if not name.endswith(('.coffee', '.js', '.md')):
                continue
            p = os.path.join(d, name)
            if count(open(p, encoding='utf-8', errors='replace').read()):
                left.append(p)
assert not left, 'still naming an arrowed label: %s' % left
print('u4-plain-rows: %d files edited; labels per test: %s' % (len(texts), per_test))
