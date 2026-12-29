#!/usr/bin/env python3
"""u3-src.py <abs Fizzygum clone> <marks|plain> : UNIT 3's source edits -- ONE WORDING PER COMMAND. A text's menu no
longer hands a command's row words of its own: the row says the command's name.
  marks  an alignment's arrow is a fact of its command's row (`mark`), which a menu's row starts with: the menu
         reads as it did, but for "Font", which reads "Change font"
  plain  no mark: the three rows read "Align left", "Align center", "Align right"
Every anchor is asserted to occur exactly once BEFORE the first write.
"""
import sys, os

F, VARIANT = sys.argv[1], sys.argv[2]
assert VARIANT in ('marks', 'plain')
edits = {}


def edit(path, old, new):
    edits.setdefault(path, []).append((old, new))


SW = 'src/basic-widgets/StringWdgt.coffee'
edit(SW, '    CommandCatalog.addRowTo menu, "change font", @, label: "Font", toolTip: "pick a font", enablement: editable\n',
         '    CommandCatalog.addRowTo menu, "change font", @, enablement: editable\n')
edit(SW, '''    CommandCatalog.addRowTo menu, "align left", @, label: "← Align left", enablement: editable
    CommandCatalog.addRowTo menu, "align center", @, label: "∸ Align center", enablement: editable
    CommandCatalog.addRowTo menu, "align right", @, label: "→ Align right", enablement: editable
''', '''    CommandCatalog.addRowTo menu, "align left", @, enablement: editable
    CommandCatalog.addRowTo menu, "align center", @, enablement: editable
    CommandCatalog.addRowTo menu, "align right", @, enablement: editable
''')
edit(SW, '''  # ROW, asked of me (CommandCatalog.addRowTo): the act, the tick and the font's menu of values are the ones the
  # toolbar's cell of that command has, read from the one row that states the command (CoreCommands). Where my
  # menu words a command otherwise than its name, the row is handed my words.
''', '''  # ROW, asked of me (CommandCatalog.addRowTo): the words, the act, the tick and the font's menu of values are the
  # ones the toolbar's cell of that command has, read from the one row that states the command (CoreCommands).
''')

CC = 'src/CommandCatalog.coffee'
OLD_ROW_NOTE = '''  # A MENU'S ROW FOR A COMMAND OVER ONE SUBJECT, added to `menu`: what a widget's own menu shows of the commands a
  # toolbar's cells show (a text's menu, over the text). The row says the command's name as a row words it
  # (CommandPanelWdgt.rowLabelOfValue; opts.label where the menu words it otherwise, opts.toolTip its hover words),
  # is ticked while the command's state is on for the subject, and acts as a press on the command's cell acts
  # (performFromMenu; a choice opens its values beside the row, openChoiceFromMenu). opts.enablement is the menu's
  # own answer to when its rows act (a text's: StringWdgt._editingRowEnablement).
'''
OLD_BODY = '''    label = opts.label ? CommandPanelWdgt.rowLabelOfValue commandName
    if @rowOf(commandName).choice?
      menu.addMenuItem label, CommandCatalog, "openChoiceFromMenu", arg1: commandName, arg2: subject, closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: opts.toolTip, enablement: opts.enablement
    else
      reflection = if @showsAState commandName then MenuRowReflectionSpec.tickWhen CommandCatalog, "isOnFor", true, label, readerArguments: [commandName, subject], announcedBy: subject
      menu.addMenuItem label, CommandCatalog, "performFromMenu", arg1: commandName, arg2: subject, toolTip: opts.toolTip, reflection: reflection, enablement: opts.enablement
'''
NEW_BODY_TAIL = '''    if @rowOf(commandName).choice?
      menu.addMenuItem label, CommandCatalog, "openChoiceFromMenu", arg1: commandName, arg2: subject, closesUnpinnedPopUps: false, opensSubmenu: true, enablement: opts.enablement
    else
      reflection = if @showsAState commandName then MenuRowReflectionSpec.tickWhen CommandCatalog, "isOnFor", true, label, readerArguments: [commandName, subject], announcedBy: subject
      menu.addMenuItem label, CommandCatalog, "performFromMenu", arg1: commandName, arg2: subject, reflection: reflection, enablement: opts.enablement
'''
if VARIANT == 'marks':
    edit(CC, OLD_ROW_NOTE, '''  # A MENU'S ROW FOR A COMMAND OVER ONE SUBJECT, added to `menu`: what a widget's own menu shows of the commands a
  # toolbar's cells show (a text's menu, over the text). The row says what a menu says of the command (menuLabelOf:
  # its name, after its mark where it has one), is ticked while the command's state is on for the subject, and acts
  # as a press on the command's cell acts (performFromMenu; a choice opens its values beside the row,
  # openChoiceFromMenu). opts.enablement is the menu's own answer to when its rows act (a text's:
  # StringWdgt._editingRowEnablement).
''')
    edit(CC, OLD_BODY, '    label = @menuLabelOf commandName\n' + NEW_BODY_TAIL)
    edit(CC, '''  # THE MENU ADAPTER. A menu/button action is dispatched as
''', '''  # WHAT A MENU'S ROW OF A COMMAND SAYS: the command's name as a row words it (CommandPanelWdgt.rowLabelOfValue:
  # "Change font"), after the mark its row states where it states one ("← Align left")
  @menuLabelOf: (commandName) ->
    mark = @rowOf(commandName).mark
    (if mark? then mark + " " else "") + CommandPanelWdgt.rowLabelOfValue commandName

  # THE MENU ADAPTER. A menu/button action is dispatched as
''')
    edit(CC, '''#   orInAStack   for an alignment: where its subject offers no such method, the alignment a widget standing in
#                a document's column takes in its stack (Widget.alignInStack)
''', '''#   orInAStack   for an alignment: where its subject offers no such method, the alignment a widget standing in
#                a document's column takes in its stack (Widget.alignInStack)
#   mark         the glyph a MENU's row of the command starts with, typed before its name (an alignment's arrow:
#                "← Align left"). A cell shows the command's face instead and says the bare name on hover
''')
    CO = 'src/CoreCommands.coffee'
    for name, arrow, const in (('left', '←', 'LEFT'), ('center', '∸', 'CENTER'), ('right', '→', 'RIGHT')):
        edit(CO, '    "align %s": {does: "align%s", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.%s}, orInAStack: "%s"}\n' % (name, name.capitalize(), const, const),
                 '    "align %s": {does: "align%s", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.%s}, orInAStack: "%s", mark: "%s"}\n' % (name, name.capitalize(), const, const, arrow))
else:
    edit(CC, OLD_ROW_NOTE, '''  # A MENU'S ROW FOR A COMMAND OVER ONE SUBJECT, added to `menu`: what a widget's own menu shows of the commands a
  # toolbar's cells show (a text's menu, over the text). The row says the command's name as a row words it
  # (CommandPanelWdgt.rowLabelOfValue: "Change font"), is ticked while the command's state is on for the subject,
  # and acts as a press on the command's cell acts (performFromMenu; a choice opens its values beside the row,
  # openChoiceFromMenu). opts.enablement is the menu's own answer to when its rows act (a text's:
  # StringWdgt._editingRowEnablement).
''')
    edit(CC, OLD_BODY, '    label = CommandPanelWdgt.rowLabelOfValue commandName\n' + NEW_BODY_TAIL)
edit(CC, '''# A ROW is a plain object, and its key in its table is the command's NAME, which is what a person reads of it: a
# cell's hover words. It states ONE ACT, of:
''', '''# A ROW is a plain object, and its key in its table is the command's NAME, which is what a person reads of it: a
# cell's hover words, and a menu's row of it (capitalised as a row is). It states ONE ACT, of:
''')

# the living doc: a menu's row says the command's name
TB = 'docs/architecture/toolbars.md'
if VARIANT == 'marks':
    edit(TB, '''  command: the act, the tick and the font's values are stated once, in the row. The menu still says its own words
  for a row where they differ from the command's name (`opts.label`, `opts.toolTip`).
''', '''  command: the words, the act, the tick and the font's values are stated once, in the row. The row says the
  command's name as a row words it (`CommandCatalog.menuLabelOf`: "Change font"), after the row's `mark` where it
  states one (an alignment's arrow, typed before its name in a menu: "← Align left").
''')
else:
    edit(TB, '''  command: the act, the tick and the font's values are stated once, in the row. The menu still says its own words
  for a row where they differ from the command's name (`opts.label`, `opts.toolTip`).
''', '''  command: the words, the act, the tick and the font's values are stated once, in the row. The row says the
  command's name as a row words it (`CommandPanelWdgt.rowLabelOfValue`: "Change font", "Align left"), the words
  its cell says on hover.
''')
    MP = 'src/macros/MACRO-PATTERNS.md'
    full = os.path.join(F, MP)
    text = open(full, encoding='utf-8').read()
    n = text.count('"∸ Align center"') + text.count('"→ Align right"') + text.count('"← Align left"')
    assert n == 7, '%s: %d arrowed horizontal labels, expected 7' % (MP, n)
    # (applied below, after the anchored edits, as three whole-file replacements)

texts = {}
for path, pairs in edits.items():
    full = os.path.join(F, path)
    text = open(full, encoding='utf-8').read()
    for old, new in pairs:
        assert text.count(old) == 1, '%s: anchor occurs %d times: %r' % (path, text.count(old), old[:90])
        text = text.replace(old, new)
    texts[full] = text
if VARIANT == 'plain':
    full = os.path.join(F, 'src/macros/MACRO-PATTERNS.md')
    text = texts.get(full) or open(full, encoding='utf-8').read()
    for old, new in (('"← Align left"', '"Align left"'), ('"∸ Align center"', '"Align center"'), ('"→ Align right"', '"Align right"')):
        text = text.replace(old, new)
    texts[full] = text
for full, text in texts.items():
    with open(full, 'w', encoding='utf-8') as f:
        f.write(text)
print('u3-src (%s): %d files edited, %d edits' % (VARIANT, len(texts), sum(len(p) for p in edits.values())))
