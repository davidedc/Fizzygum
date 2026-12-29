#!/usr/bin/env python3
"""u2-test-own-claim.py <abs Fizzygum-tests clone> : unit 2's new test FAILS BY ITS OWN CLAIM when the font row opens
no menu (it read the rows of a menu that was not there, and died of an uncaught error with no assertion named): the
readings of a Fonts menu answer for a menu that is not there, and the test stops at that failed premise. Its words
name that row by what it is ("the font's row"), never by a label, which a later unit changes.
Every anchor is asserted to occur exactly once before the first write.
"""
import sys, os

T = sys.argv[1]
F = os.path.join(T, 'tests', 'SystemTest_macroTextMenuRowsAreTheToolbarsCommands', 'SystemTest_macroTextMenuRowsAreTheToolbarsCommands_automationCommands.js')
pairs = [('''  fontTickedIn = (menu) -> ((menu.rowsPanel.children.filter (c) -> c instanceof MenuItemWdgt and c.isTicked()).map (r) -> r.labelString).join ","
''', '''  # (a menu that did not open has no rows: the claim below is what fails then, never a reading of nothing)
  rowsOfMenu = (menu) -> (menu?.rowsPanel?.children ? []).filter (c) -> c instanceof MenuItemWdgt
  fontTickedIn = (menu) -> (((rowsOfMenu menu).filter (r) -> r.isTicked()).map (r) -> r.labelString).join ","
'''), ('''  @assertValuesEqual "the Font row opens a Fonts menu of nine, Arial ticked", "true,9,Arial", [fonts isnt pinned and (@popUpIsShown fonts), (fonts.rowsPanel.children.filter (c) -> c instanceof MenuItemWdgt).length, fontTickedIn fonts].join()
''', '''  @assertValuesEqual "the font's row opens a Fonts menu of nine, Arial ticked", "true,9,Arial", [fonts? and fonts isnt pinned and (@popUpIsShown fonts), (rowsOfMenu fonts).length, fontTickedIn fonts].join()
  return unless fonts? and fonts isnt pinned
'''), ('''  @assertValuesEqual "the Fonts menu opened again ticks Georgia alone", "true,Georgia", [fontsAgain isnt pinned and fontsAgain isnt fonts, fontTickedIn fontsAgain].join()
''', '''  @assertValuesEqual "the Fonts menu opened again ticks Georgia alone", "true,Georgia", [fontsAgain? and fontsAgain isnt pinned and fontsAgain isnt fonts, fontTickedIn fontsAgain].join()
  return unless fontsAgain? and fontsAgain isnt pinned
''')]
text = open(F, encoding='utf-8').read()
for old, new in pairs:
    assert text.count(old) == 1, 'anchor occurs %d times: %r' % (text.count(old), old[:80])
    text = text.replace(old, new)
with open(F, 'w', encoding='utf-8') as f:
    f.write(text)
print('u2-test-own-claim: 1 file edited, %d edits' % len(pairs))
