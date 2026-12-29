#!/usr/bin/env python3
"""u3-tests.py <abs Fizzygum-tests clone> <marks|plain> : UNIT 3's test edits -- the words a test finds a text menu's
row by. In both variants the font row reads "Change font" (was "Font"); in `plain` the three horizontal alignment
rows also lose their typed arrow. A test's pictures are recaptured, not edited here.
Asserts what it expects to find BEFORE the first write, and that nothing is left naming an old label after.
"""
import sys, os, re

T, VARIANT = sys.argv[1], sys.argv[2]
assert VARIANT in ('marks', 'plain')
TESTS = os.path.join(T, 'tests')


def files_of(test):
    d = os.path.join(TESTS, 'SystemTest_' + test)
    return [os.path.join(d, 'SystemTest_%s%s' % (test, s)) for s in ('.js', '_automationCommands.js')]


# (regex, replacement): the font row, by its quoted label and by the words "Font row"
FONT = [(re.compile(r'"Font"'), '"Change font"'), (re.compile(r"\bFont row\b"), 'Change font row')]
FONT_TESTS = {'macroPinnedTextMenuGreysItsEditingRowsInViewMode': 11, 'macroViewModeTextRefusesFloatingBold': 2,
              'macroFontsMenuTickTracksSelection': 4, 'macroFontsMenuFollowsAChangeByACall': 1,
              'macroTextMenuRowsAreTheToolbarsCommands': 4}
ARROWS = [(re.compile('← Align left'), 'Align left'), (re.compile('∸ Align center'), 'Align center'), (re.compile('→ Align right'), 'Align right')]
ARROW_TESTS = ['macroPinnedTextMenuGreysItsEditingRowsInViewMode', 'macroStringWdgtAlignments', 'macroStringWdgtAndTextWdgtResizingInLayout',
               'macroTextMenuShowsItsStateAsTicks', 'macroTextWdgtCaretKeepsCorrectAlignment', 'macroTextWdgtCaretPlacementUnderAlignments',
               'macroTextMenuRowsAreTheToolbarsCommands']
# unit 2's test writes its presses as two aligned tables: each is replaced whole, so its columns stay aligned
TABLES = [('''    ["Italic",         "false|true|Arial|LEFT",    "Italic,← Align left",  "italic,align left"]
    ["Italic",         "false|false|Arial|LEFT",   "← Align left",         "align left"]
    ["∸ Align center", "false|false|Arial|CENTER", "∸ Align center",       "align center"]
    ["→ Align right",  "false|false|Arial|RIGHT",  "→ Align right",        "align right"]
    ["← Align left",   "false|false|Arial|LEFT",   "← Align left",         "align left"]
    ["Bold",           "true|false|Arial|LEFT",    "Bold,← Align left",    "bold,align left"]
''', '''    ["Italic",       "false|true|Arial|LEFT",    "Italic,Align left", "italic,align left"]
    ["Italic",       "false|false|Arial|LEFT",   "Align left",        "align left"]
    ["Align center", "false|false|Arial|CENTER", "Align center",      "align center"]
    ["Align right",  "false|false|Arial|RIGHT",  "Align right",       "align right"]
    ["Align left",   "false|false|Arial|LEFT",   "Align left",        "align left"]
    ["Bold",         "true|false|Arial|LEFT",    "Bold,Align left",   "bold,align left"]
'''), ('''    ["bold",         "false|false|Georgia|LEFT",   "← Align left",   "align left"]
    ["align center", "false|false|Georgia|CENTER", "∸ Align center", "align center"]
''', '''    ["bold",         "false|false|Georgia|LEFT",   "Align left",   "align left"]
    ["align center", "false|false|Georgia|CENTER", "Align center", "align center"]
''')]

texts, counts = {}, {}
for test, expected in FONT_TESTS.items():
    n = 0
    for f in files_of(test):
        text = texts.get(f) or open(f, encoding='utf-8').read()
        for rx, new in FONT:
            text, k = rx.subn(new, text); n += k
        texts[f] = text
    assert n == expected, '%s: %d font-row mentions, expected %d' % (test, n, expected)
    counts[test] = n
if VARIANT == 'plain':
    for test in ARROW_TESTS:
        n = 0
        for f in files_of(test):
            text = texts.get(f) or open(f, encoding='utf-8').read()
            if test == 'macroTextMenuRowsAreTheToolbarsCommands' and f.endswith('_automationCommands.js'):
                for old, new in TABLES:
                    assert text.count(old) == 1, '%s: a press table is not as expected' % test
                    text = text.replace(old, new); n += 1
            for rx, new in ARROWS:
                text, k = rx.subn(new, text); n += k
            texts[f] = text
        assert n > 0, '%s names no arrowed alignment label' % test
        counts[test] = counts.get(test, 0) + n
for f, text in texts.items():
    with open(f, 'w', encoding='utf-8') as out:
        out.write(text)
# nothing left: no test names the old font label as a row, nor (plain) an arrowed horizontal alignment
left = []
for d in sorted(os.listdir(TESTS)):
    for f in files_of(d.replace('SystemTest_', '')) if d.startswith('SystemTest_') else []:
        text = open(f, encoding='utf-8').read()
        if re.search(r'ItemOf(Top)?MenuAndClick_InputEvents( \w+,)? "Font"|getTextMenuItemFromMenu \w+, "Font"', text): left.append(f + ': the font row by its old label')
        if VARIANT == 'plain' and any(rx.search(text) for rx, _ in ARROWS): left.append(f + ': an arrowed alignment label')
assert not left, left
print('u3-tests (%s): %d files edited; mentions per test: %s' % (VARIANT, len(texts), counts))
