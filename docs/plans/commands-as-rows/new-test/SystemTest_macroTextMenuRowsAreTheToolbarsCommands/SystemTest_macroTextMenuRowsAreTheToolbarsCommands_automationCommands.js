// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroTextMenuRowsAreTheToolbarsCommands.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroTextMenuRowsAreTheToolbarsCommands_automationCommands;

SystemTest_macroTextMenuRowsAreTheToolbarsCommands_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # A TEXT'S MENU AND ITS TOOLBAR SHOW THE SAME COMMANDS. The menu's rows for bold, italic, the three horizontal
  # alignments and the font are built from the rows of the command tables that the toolbar's cells read
  # (CommandCatalog.addRowTo), and each dispatches to the catalog with the text as an argument. So a press on a
  # menu row must do what a press on that command's cell does, the row's tick and the cell's light must agree
  # after every press on either, and a copy of the menu must act on the same text. What each press must do is
  # WRITTEN OUT below, press by press: never read off the tables, which are what is being held.
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  fontOf = (stack) -> (label for [ offered, label ] in StringWdgt.fontStackMenuEntries() when offered is stack)[0] ? "no offered font"
  alignOf = (alignment) -> (name for name in ["LEFT", "CENTER", "RIGHT"] when AlignmentSpecHorizontal[name] is alignment)[0] ? "none"
  showingAState = ["bold", "italic", "format as code", "align left", "align center", "align right"]
  # the menu's rows of the commands that show a state, by the words the menu says
  stateRows = ["Bold", "Italic", "← Align left", "∸ Align center", "→ Align right"]

  # ---- the fixture: a Docs Maker, its paragraph's own menu pinned and set clear of the window ----
  docs = world.openFrameWith (new DocumentWdgt), (new Point 700, 330), (new Point 60, 60)
  yield "waitNoInputsOngoing"
  para = (docs.contents.contents.children.filter (c) -> c instanceof SimpleTextWdgt)[0]
  bar = (docs.dockedPayloads().filter (p) -> p instanceof TextToolbarWdgt)[0]
  cellOf = (commandName) -> bar.topWdgtSuchThat (w) -> w.commandName is commandName
  lit = -> (name for name in showingAState when (cellOf name).isActiveTool()).join ","
  tickedIn = (menu) => (label for label in stateRows when (@getTextMenuItemFromMenu menu, label).isTicked()).join ","
  styleOfPara = -> [para.isBold is true, para.isItalic is true, (fontOf para.fontName), (alignOf para.horizontalAlignment)].join "|"
  openOwnMenuAtFractionOf_InputEvents_Macro para
  pinned = @getMostRecentlyOpenedMenu()
  @clickMenuHeaderToPin_InputEvents pinned
  yield "waitNoInputsOngoing"
  @dragWindowByTitleTo_InputEvents pinned, (new Point 1100, 0)
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the fixture: the pinned menu is the paragraph's, clear of the window, and the paragraph is the editor focus", "true,false,true", [pinned.target is para, (pinned.fullBounds().isIntersecting docs.fullBounds()), world.editorFocusWdgt is para].join()
  @assertValuesEqual "the fixture: every cell of the bar is in view", 0, bar.contents.cellsBehindTheOverflowChevron().length
  @assertValuesEqual "as born: the paragraph / the menu's ticked rows / the bar's lit cells", "false|false|Arial|LEFT / ← Align left / align left", styleOfPara() + " / " + (tickedIn pinned) + " / " + lit()

  # ---- 1) EACH MENU ROW DOES ITS COMMAND: the paragraph, the menu's ticks and the bar's lights after each press ----
  # (the menu is as tall as the screen and scrolls its rows: a row is brought into view before its press)
  pressesInTheMenu = [
    ["Italic",         "false|true|Arial|LEFT",    "Italic,← Align left",  "italic,align left"]
    ["Italic",         "false|false|Arial|LEFT",   "← Align left",         "align left"]
    ["∸ Align center", "false|false|Arial|CENTER", "∸ Align center",       "align center"]
    ["→ Align right",  "false|false|Arial|RIGHT",  "→ Align right",        "align right"]
    ["← Align left",   "false|false|Arial|LEFT",   "← Align left",         "align left"]
    ["Bold",           "true|false|Arial|LEFT",    "Bold,← Align left",    "bold,align left"]
  ]
  for [ label, style, ticked, lights ], n in pressesInTheMenu
    bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu pinned, label)
    @moveToItemOfMenuAndClick_InputEvents pinned, label
    yield "waitNoInputsOngoing"
    @assertValuesEqual "the menu, press " + (n + 1) + " (" + label + "): the paragraph / the menu's ticked rows / the bar's lit cells", style + " / " + ticked + " / " + lights, styleOfPara() + " / " + (tickedIn pinned) + " / " + lit()
  @assertValuesEqual "the presses in the menu leave the paragraph the editor focus", true, world.editorFocusWdgt is para

  # ---- 2) THE FONT ROW opens the font's values beside it; a value's row sets the font, and is the one ticked ----
  # (a menu that did not open has no rows: the claim below is what fails then, never a reading of nothing)
  rowsOfMenu = (menu) -> (menu?.rowsPanel?.children ? []).filter (c) -> c instanceof MenuItemWdgt
  fontTickedIn = (menu) -> (((rowsOfMenu menu).filter (r) -> r.isTicked()).map (r) -> r.labelString).join ","
  bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu pinned, "Font")
  @moveToItemOfMenuAndClick_InputEvents pinned, "Font"
  yield "waitNoInputsOngoing"
  fonts = @getMostRecentlyOpenedMenu()
  @assertValuesEqual "the font's row opens a Fonts menu of nine, Arial ticked", "true,9,Arial", [fonts? and fonts isnt pinned and (@popUpIsShown fonts), (rowsOfMenu fonts).length, fontTickedIn fonts].join()
  return unless fonts? and fonts isnt pinned
  @moveToItemOfMenuAndClick_InputEvents fonts, "Georgia"
  yield "waitNoInputsOngoing"
  @assertValuesEqual "its Georgia row sets the paragraph's font: the paragraph / the menu's ticked rows / the bar's lit cells", "true|false|Georgia|LEFT / Bold,← Align left / bold,align left", styleOfPara() + " / " + (tickedIn pinned) + " / " + lit()
  bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu pinned, "Font")
  @moveToItemOfMenuAndClick_InputEvents pinned, "Font"
  yield "waitNoInputsOngoing"
  fontsAgain = @getMostRecentlyOpenedMenu()
  @assertValuesEqual "the Fonts menu opened again ticks Georgia alone", "true,Georgia", [fontsAgain? and fontsAgain isnt pinned and fontsAgain isnt fonts, fontTickedIn fontsAgain].join()
  return unless fontsAgain? and fontsAgain isnt pinned
  fontsAgain.fullDestroy()
  yield "waitNoInputsOngoing"

  # ---- 3) THE CELLS MOVE THE MENU'S TICKS: a press on a cell of the bar, read in the menu ----
  pressesOnTheBar = [
    ["bold",         "false|false|Georgia|LEFT",   "← Align left",   "align left"]
    ["align center", "false|false|Georgia|CENTER", "∸ Align center", "align center"]
  ]
  for [ commandName, style, ticked, lights ], n in pressesOnTheBar
    @moveToAndClick_InputEvents cellOf commandName
    yield "waitNoInputsOngoing"
    @assertValuesEqual "the bar, press " + (n + 1) + " (" + commandName + "): the paragraph / the menu's ticked rows / the bar's lit cells", style + " / " + ticked + " / " + lights, styleOfPara() + " / " + (tickedIn pinned) + " / " + lit()

  # ---- 4) A COPY OF THE PINNED MENU acts on the same paragraph: a copied row's target is the catalog, its subject
  #         the paragraph it was built over ----
  copy = pinned.duplicate()
  yield "waitNoInputsOngoing"
  @dragWindowByTitleTo_InputEvents copy, (new Point 1500, 0)
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the copy stands clear of the window and of the menu it copies, and shows the same ticks", "false,false,∸ Align center", [(copy.fullBounds().isIntersecting docs.fullBounds()), (copy.fullBounds().isIntersecting pinned.fullBounds()), tickedIn copy].join()
  bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu copy, "Italic")
  @moveToItemOfMenuAndClick_InputEvents copy, "Italic"
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the copy's Italic row slants the paragraph: the paragraph / the menu's ticked rows / the copy's / the bar's lit cells", "false|true|Georgia|CENTER / Italic,∸ Align center / Italic,∸ Align center / italic,align center", styleOfPara() + " / " + (tickedIn pinned) + " / " + (tickedIn copy) + " / " + lit()

  copy.fullDestroy()
  pinned.fullDestroy()
  docs.fullDestroy()
  yield "waitNoInputsOngoing"
`
};
