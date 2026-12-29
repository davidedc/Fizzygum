#!/usr/bin/env python3
"""u1-test-roster.py <abs Fizzygum-tests clone> : unit 1's new test also WRITES OUT THE TABLES' ROSTER -- the commands
the tables state and the commands that have a face -- so a row added to a table later fails the test until it is
listed, which is the moment to write what a press of its cell must do. (A row is data no gate reads.)
Every anchor is asserted to occur exactly once before the first write.
"""
import sys, os

T = sys.argv[1]
D = os.path.join(T, 'tests', 'SystemTest_macroEachCommandCellDoesItsOwnAct', 'SystemTest_macroEachCommandCellDoesItsOwnAct')
edits = {
    D + '_automationCommands.js': [('''  @assertValuesEqual "a cell asked for a command no table has is refused by its name", "CommandButtonWdgt: no command is named no such command", refusalOf -> new CommandButtonWdgt "no such command"
''', '''  @assertValuesEqual "a cell asked for a command no table has is refused by its name", "CommandButtonWdgt: no command is named no such command", refusalOf -> new CommandButtonWdgt "no such command"
  # ... AND THE TABLES' ROSTER IS WRITTEN OUT. A row is data no gate reads, so a row added to a table fails here
  # until it is listed: the moment to write, in this test or another, what a press of its cell must do.
  roster = "change font,bold,italic,format as code,increase font size,decrease font size,align left,align center,align right,undo,redo,fill color,fewer decimals,more decimals,slider in cell,useful snippets"
  @assertValuesEqual "the commands the tables state / the commands that have a face (a new row is pressed by a test before it is listed here)", roster + " / " + roster, ((name for name of table.rows()).join "," for table in CommandCatalog.tables()).join(",") + " / " + (name for name of CommandButtonWdgt.faces()).join ","
''')],
    D + '.js': [('''"assertions": "Values only. ''', '''"assertions": "Values only. The tables' roster, written out: the sixteen commands the two tables state, and the same sixteen in the table of faces, so a row added later fails here until it is listed. ''')],
}
texts = {}
for path, pairs in edits.items():
    text = open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert text.count(old) == 1, '%s: anchor occurs %d times: %r' % (path, text.count(old), old[:80])
        text = text.replace(old, new)
    texts[path] = text
for path, text in texts.items():
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)
print('u1-test-roster: %d files edited' % len(texts))
