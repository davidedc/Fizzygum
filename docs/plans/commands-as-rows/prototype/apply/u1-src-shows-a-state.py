#!/usr/bin/env python3
# u1-src-shows-a-state.py <Fizzygum clone>: a command's cell says whether its command SHOWS A STATE, so a toolbar's
# overflow row ticks for a command that can be on and reserves no tick for one that never is (one class now holds
# both kinds, so "has the query" no longer tells them apart).
import sys

W = sys.argv[1]


def edit(path, pairs):
    p = W + '/' + path
    s = open(p, encoding='utf-8').read()
    for a, b in pairs:
        assert s.count(a) == 1, (path, a[:90], s.count(a))
        s = s.replace(a, b)
    open(p, 'w', encoding='utf-8').write(s)


edit('src/CommandCatalog.coffee', [
    ("# only a toolbar draws it (CommandFaces, read by CommandButtonWdgt).",
     "# only a toolbar draws it (CommandButtonWdgt.faces)."),
    ("""  # IS THE STATE THIS COMMAND SHOWS ON for `subject`: its flag at its on value, or its `lit` field at its""",
     """  # DOES THIS COMMAND SHOW A STATE of its subject -- a flag, or one value it sets among several? One that does can
  # be ON (isOnFor); one that does not (a step, a choice, a launch, an undo) never is.
  @showsAState: (commandName) ->
    row = @rowOf commandName
    row.flag? or row.lit?

  # IS THE STATE THIS COMMAND SHOWS ON for `subject`: its flag at its on value, or its `lit` field at its"""),
])
edit('src/authoring/CommandButtonWdgt.coffee', [
    ("""  # ACTIVE while the state my command shows is on for what I am handed (CommandCatalog.isOnFor): what a press
""",
     """  # CAN I BE THE ACTIVE TOOL at all? Only a command that shows a state can (bold, an alignment: its row's flag
  # or `lit`); a step, a choice, a launch and an undo never light. My one class holds both kinds, so a reader that
  # tells a tool that can be active by its having the query (isActiveTool) asks me this as well: a toolbar
  # overflow row, which ticks for the first kind and reserves no tick for the second (OverflowChevronButtonWdgt).
  showsAState: ->
    CommandCatalog.showsAState @commandName

  # ACTIVE while the state my command shows is on for what I am handed (CommandCatalog.isOnFor): what a press
"""),
])
edit('src/app-kit/OverflowChevronButtonWdgt.coffee', [
    ("""      # gives a row with no tick.
      reflection = if tool.isActiveTool? and cell.holdsActiveTool?
""",
     """      # gives a row with no tick. A command's cell is one class for the commands that show a state and for those
      # that show none, so it says which its command is (showsAState).
      reflection = if tool.isActiveTool? and (tool.showsAState?() ? true) and cell.holdsActiveTool?
"""),
])
