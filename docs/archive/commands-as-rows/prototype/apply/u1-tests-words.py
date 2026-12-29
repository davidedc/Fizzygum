#!/usr/bin/env python3
# u1-tests-words.py <Fizzygum-tests clone>: the WORDS half of unit 1's test edits, after u1-tests-mechanical.py --
# every comment and description that names a removed class or member says what stands there now. Each replacement
# is an exact phrase with the number of files it must be found in; a phrase found in another number stops the run
# before anything is written. Ends by asserting that no test names a removed class any more.
import glob, re, sys

T = sys.argv[1]
C = 'CommandButtonWdgt'
PHRASES = [
    # the cell class's members, by their new names
    ('EditorContentPropertyChangerButtonWdgt.activated', C + '.activated', None),
    ('EditorContentPropertyChangerButtonWdgt._fillForMyState', C + '._fillForMyState', None),
    ('EditorContentPropertyChangerButtonWdgt.hasSomethingToActOn', C + '.hasSomethingToActOn', None),
    ('EditorContentPropertyChangerButtonWdgt._styleSubject', C + '._handedSubject', None),
    ('ChangeFontButtonWdgt._myOpenFontsMenu', C + '._myOpenChoiceMenu', None),
    ('ChangeFontButtonWdgt.currentFontName', C + '.currentChoice', None),
    ('ChangeFontButtonWdgt._fontsMenuAnnouncer', C + '._choiceMenuAnnouncer', None),
    ('ChangeFontButtonWdgt._menuPopUpPoint', C + '._menuPopUpPoint', None),
    ('the font its rows tick is read off the tool (currentFontName), and the', 'the font its rows tick is read off the tool (currentChoice), and the', 1),
    ('rows hear the toolbar the tool stands in announce, else the world (_fontsMenuAnnouncer). So a copy of the tool',
     'rows hear the toolbar the tool stands in announce, else the world (_choiceMenuAnnouncer). So a copy of the tool', 1),
    # the family and its one refusal
    ("(the property family's press, " + C + '.activated)', "(a command cell's press, " + C + '.activated)', 1),
    (C + ".activated, the family's one refusal", C + ".activated, the cell's one refusal", 2),
    ("its press is refused in the family's one activated (the font tool opens no menu)", "its press is refused in the cell's one activated (the font tool opens no menu)", 1),
    ("its press is refused (the family's activated: the font tool opens no menu)", "its press is refused (the cell's activated: the font tool opens no menu)", 1),
    ('a subject offering its verb, within the window', 'a subject offering what its command needs, within the window', 1),
    ('a subject offering its verb, handed', 'a subject offering what its command needs, handed', 1),
    ('# the property tools of a bar: its content-property family less Templates, the subject-less member',
     '# the property tools of a bar: its command cells less the snippets one, whose command has no subject', 1),
    # the undo pair
    ('(UndoButtonWdgt, RedoButtonWdgt)', '(the cells of the undo and redo commands: ' + C + ')', None),
    ('(UndoButtonWdgt)', "(the undo command's cell: " + C + ')', None),
    ("UndoButtonWdgt and RedoButtonWdgt each offering its verb only while its subject's can-reader answers true",
     "the undo and redo commands each asked only while its subject answers true to its row's query: onlyWhile, CoreCommands", 1),
    ('offered only while it answers their can-reader, canUndo or canRedo (UndoButtonWdgt._subjectOfferingMyVerb)',
     "asked only while it answers true to their rows' query, canUndo or canRedo (onlyWhile: CoreCommands, CommandCatalog.canBeAskedOf)", 1),
    ('# subject answers their can-reader (canUndo, canRedo: UndoButtonWdgt._subjectOfferingMyVerb). With nothing to act',
     "# subject answers true to their rows' query (canUndo, canRedo: onlyWhile, CoreCommands). With nothing to act", 1),
    ("  # the toolbox's cells, and the one holding a tool of the class given (Redo's class extends Undo's, so a cell is\n  # told by its tool's own class)",
     "  # the toolbox's cells, and the one holding the cell of the command named", 10),
    ("# the Undo cell's tool (Redo's class extends Undo's, so a cell is told by its tool's own class)", "# the Undo cell's tool: the cell of the undo command", 1),
    ("its Undo cell as the cell holding a tool of UndoButtonWdgt's own class", "its Undo cell as the cell holding the undo command's cell", 1),
    ('# a paint palette\'s Undo or Redo cell, by its tool\'s verb (a Redo is an Undo whose verb is "redo")',
     '# a paint palette\'s Undo or Redo cell, by its tool\'s command ("undo" or "redo")', 1),
    ('historyCellOf = (bar, verb) -> (bar.contents.childrenNotHandlesNorCarets().filter (c) -> (c instanceof GlassBoxBottomWdgt) and c.glassBoxItem()?.commandName is verb)[0]',
     'historyCellOf = (bar, commandName) -> (bar.contents.childrenNotHandlesNorCarets().filter (c) -> (c instanceof GlassBoxBottomWdgt) and c.glassBoxItem()?.commandName is commandName)[0]', 1),
    # single tools
    ('(BoldButtonWdgt, its verb toggleWeight)', "(the bold command's cell, whose row flips isBold through setBold: CoreCommands)", 1),
    ('toolIn (barDockedOn docsW, TextToolbarWdgt), ChangeFontButtonWdgt', 'toolIn (barDockedOn docsW, TextToolbarWdgt), "change font"', 1),
    ('a ChangeFontButtonWdgt living inside a SCROLLED pane', "a font tool cell (the change font command's " + C + ') living inside a SCROLLED pane', 1),
    ('with a ChangeFontButtonWdgt (22x22) beside', 'with a font tool cell (22x22) beside', 1),
    ('# A ChangeFontButtonWdgt inside a SCROLLED pane', "# A font tool cell (the change font command's " + C + ') inside a SCROLLED pane', 1),
    ('a BoldButtonWdgt and an ExternalLinkButtonWdgt', 'a bold tool cell (' + C + ') and an ExternalLinkButtonWdgt', 1),
    ('targets are located by class (SimpleTextWdgt paragraph, BoldButtonWdgt)', 'targets are located by class (SimpleTextWdgt paragraph) or by command (the bold tool cell)', 1),
    # the band-depth test's words
    ('written as the\n  # verbs and tool class names its cells answer', 'written as the\n  # command names and tool class names its cells answer', 1),
    ("[the bar's tools: a history tool by its verb, the pointer as pointer, a drawing tool by its class's name]",
     "[the bar's tools: a history tool by its command, the pointer as pointer, a drawing tool by its class's name]", 1),
    ("[each: its glyph is its verb's, its glyph size, its box]", "[each: its glyph is its command's, its glyph size, its box]", 1),
]

files = sorted(glob.glob(T + '/tests/SystemTest_*/SystemTest_*.js'))
texts = {f: open(f, encoding='utf-8').read() for f in files}
for old, new, count in PHRASES:
    holders = [f for f in files if old in texts[f]]
    if not holders or (count is not None and len(holders) != count):
        sys.exit('STOPPED, nothing written: %r stands in %d file(s), expected %s' % (old[:80], len(holders), count or 'at least one'))
    for f in holders:
        texts[f] = texts[f].replace(old, new)
REMOVED = re.compile(r'\b(?:(?:Bold|Italic|Align|AlignLeft|AlignCenter|AlignRight|ChangeFont|IncreaseFontSize|DecreaseFontSize|FormatAsCode|Undo|Redo|FillColor|MoreDecimals|FewerDecimals|SliderInCell|Templates)ButtonWdgt|EditorContentPropertyChangerButtonWdgt)\b')
left = [(f, n) for f in files for n, line in enumerate(texts[f].split('\n'), 1) if REMOVED.search(line)]
if left:
    sys.exit('STOPPED, nothing written: a removed class is still named at ' + ', '.join('%s:%d' % (f.split('/')[-1], n) for f, n in left))
written = 0
for f in files:
    if texts[f] != open(f, encoding='utf-8').read():
        open(f, 'w', encoding='utf-8').write(texts[f])
        written += 1
print('words pass: %d files written, no test names a removed class' % written)
