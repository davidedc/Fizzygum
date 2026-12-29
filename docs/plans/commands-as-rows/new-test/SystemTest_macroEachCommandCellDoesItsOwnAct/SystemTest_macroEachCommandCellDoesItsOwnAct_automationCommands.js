// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroEachCommandCellDoesItsOwnAct.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroEachCommandCellDoesItsOwnAct_automationCommands;

SystemTest_macroEachCommandCellDoesItsOwnAct_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # EACH COMMAND'S CELL DOES ITS OWN ACT AND SHOWS ITS OWN STATE. One cell class shows every command
  # (CommandButtonWdgt): what tells one cell from another is its command's ROW in the command tables (CoreCommands,
  # AuthoringCommands) -- its act, and the state it shows. So each text command's cell is pressed here on each kind
  # of subject it has -- a paragraph, the style of a sheet's selected cell, and for an alignment a widget standing
  # in a document's column -- and what each press must do is WRITTEN OUT below, press by press: never read off the
  # tables, which are what is being held.
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  cellIn = (bar, commandName) -> bar.topWdgtSuchThat (w) -> w.commandName is commandName
  fontOf = (stack) -> (label for [ offered, label ] in StringWdgt.fontStackMenuEntries() when offered is stack)[0] ? "no offered font"
  alignOf = (alignment) -> (name for name in ["LEFT", "CENTER", "RIGHT"] when AlignmentSpecHorizontal[name] is alignment)[0] ? "none"
  textCommands = ["change font", "bold", "italic", "format as code", "increase font size", "decrease font size", "align left", "align center", "align right"]
  showingAState = ["bold", "italic", "format as code", "align left", "align center", "align right"]

  # ---- 0) A CELL IS MADE FOR A COMMAND THE TABLES HAVE: any other name is refused in words, before anything is built ----
  refusalOf = (make) -> try (make(); "made") catch e then e.message
  @assertValuesEqual "a cell asked for a command no table has is refused by its name", "CommandButtonWdgt: no command is named no such command", refusalOf -> new CommandButtonWdgt "no such command"
  # ... AND THE TABLES' ROSTER IS WRITTEN OUT. A row is data no gate reads, so a row added to a table fails here
  # until it is listed: the moment to write, in this test or another, what a press of its cell must do.
  roster = "change font,bold,italic,format as code,increase font size,decrease font size,align left,align center,align right,undo,redo,fill color,fewer decimals,more decimals,slider in cell,useful snippets"
  @assertValuesEqual "the commands the tables state / the commands that have a face (a new row is pressed by a test before it is listed here)", roster + " / " + roster, ((name for name of table.rows()).join "," for table in CommandCatalog.tables()).join(",") + " / " + (name for name of CommandButtonWdgt.faces()).join ","

  # ---- 1) A PARAGRAPH of a Docs Maker, its text bar docked on its top edge with every cell in view ----
  docs = world.openFrameWith (new DocumentWdgt), (new Point 700, 330), (new Point 60, 60)
  yield "waitNoInputsOngoing"
  column = docs.contents.contents
  para = (column.children.filter (c) -> c instanceof SimpleTextWdgt)[0]
  bar = (docs.dockedPayloads().filter (p) -> p instanceof TextToolbarWdgt)[0]
  actingIn = (bar) -> (name for name in textCommands when (cellIn bar, name).hasSomethingToActOn()).join ","
  litIn = (bar) -> (name for name in showingAState when (cellIn bar, name).isActiveTool()).join ","
  styleOfPara = -> [para.isBold is true, para.isItalic is true, (fontOf para.fontName), para.originallySetFontSize, (alignOf para.horizontalAlignment)].join "|"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the fixture: every cell of the bar is in view", 0, bar.contents.cellsBehindTheOverflowChevron().length
  @assertValuesEqual "with nothing being edited no text command has something to act on, and none is lit", " / ", (actingIn bar) + " / " + (litIn bar)
  @clickOnTextSlot_InputEvents para, 0
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the caret in the paragraph: every text command has something to act on", textCommands.join(","), actingIn bar
  @assertValuesEqual "the paragraph as it is born, and the one cell lit for it", "false|false|Arial|15|LEFT / align left", styleOfPara() + " / " + litIn bar
  pressesOnTheParagraph = [
    ["italic",             "false|true|Arial|15|LEFT",    "italic,align left"]
    ["italic",             "false|false|Arial|15|LEFT",   "align left"]
    ["format as code",     "false|false|Mono|15|LEFT",    "format as code,align left"]
    ["format as code",     "false|false|Arial|15|LEFT",   "align left"]
    ["increase font size", "false|false|Arial|17|LEFT",   "align left"]
    ["decrease font size", "false|false|Arial|15|LEFT",   "align left"]
    ["decrease font size", "false|false|Arial|13|LEFT",   "align left"]
    ["increase font size", "false|false|Arial|15|LEFT",   "align left"]
    ["align center",       "false|false|Arial|15|CENTER", "align center"]
    ["align right",        "false|false|Arial|15|RIGHT",  "align right"]
    ["align left",         "false|false|Arial|15|LEFT",   "align left"]
    ["bold",               "true|false|Arial|15|LEFT",    "bold,align left"]
    ["bold",               "false|false|Arial|15|LEFT",   "align left"]
  ]
  for [ commandName, style, lit ], n in pressesOnTheParagraph
    @moveToAndClick_InputEvents cellIn bar, commandName
    yield "waitNoInputsOngoing"
    @assertValuesEqual "the paragraph, press " + (n + 1) + " (" + commandName + "): its style / the cells lit", style + " / " + lit, styleOfPara() + " / " + litIn bar

  # ---- 2) A WIDGET STANDING IN THE DOCUMENT'S COLUMN: only an alignment can be asked of it, and it is aligned
  #         in its stack; no cell lights for it ----
  box = new RectangleWdgt
  world.embed box
  box.setExtent new Point 60, 40
  column.embed box
  yield "waitNoInputsOngoing"
  @moveToAndClick_InputEvents box
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the fixture: the box is the focus and stands at its column's left", "true|LEFT", [world.editorFocusWdgt is box, box.alignmentInStack()].join "|"
  @assertValuesEqual "of a box in a column only the alignments can be asked, and none is lit", "align left,align center,align right / ", (actingIn bar) + " / " + (litIn bar)
  for [ commandName, alignment ] in [["align center", "CENTER"], ["align right", "RIGHT"], ["align left", "LEFT"]]
    @moveToAndClick_InputEvents cellIn bar, commandName
    yield "waitNoInputsOngoing"
    @assertValuesEqual "the box in the column, " + commandName + ": where it stands in its stack / the cells lit", alignment + " / ", box.alignmentInStack() + " / " + litIn bar
  docs.fullDestroy()
  yield "waitNoInputsOngoing"

  # ---- 3) THE STYLE OF A SHEET'S SELECTED CELL: the text commands its bar offers (it has no format-as-code
  #         cell), and the decimals pair ----
  (new SpreadsheetApp).launch()
  yield "waitNoInputsOngoing"
  sheet = @findTopWidgetByClassNameOrClass SimpleSpreadsheetWdgt
  sheetWindow = world.topmostChildSuchThat (w) -> w.isFrame?()
  # wide enough that the sheet's bar shows every cell: a cell behind the overflow chevron takes no press
  sheetWindow.setExtent new Point 900, 500
  yield "waitNoInputsOngoing"
  sheetBar = (sheetWindow.dockedPayloads().filter (p) -> p instanceof SheetToolbarWdgt)[0]
  @assertValuesEqual "the fixture: every cell of the sheet's bar is in view", 0, sheetBar.contents.cellsBehindTheOverflowChevron().length
  cellNamed = (commandName) -> world.topWdgtSuchThat (w) -> w.commandName is commandName
  litOnTheSheet = -> (name for name in showingAState when (cellNamed name)?.isActiveTool()).join ","
  formatOfA1 = ->
    format = sheet.model.cellAt("A1")?.format ? {}
    [format.bold is true, format.italic is true, (if format.fontName? then fontOf format.fontName else "unset"), (format.fontSize ? "unset"), (format.align ? "unset"), (format.decimals ? "unset")].join "|"
  @moveToAndClick_InputEvents (@spreadsheetCellAt sheet, "A1").center()
  yield "waitNoInputsOngoing"
  @syntheticEventsStringKeys_InputEvents "1.5"
  @syntheticEventsShortcutsAndSpecialKeys_InputEvents "Enter"
  yield "waitNoInputsOngoing"
  @moveToAndClick_InputEvents (@spreadsheetCellAt sheet, "A1").center()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the fixture: A1 holds 1.5 with no format of its own, and no cell is lit", "1.5|false|false|unset|unset|unset|unset / ", [sheet.model.cellAt("A1").value, formatOfA1()].join("|") + " / " + litOnTheSheet()
  pressesOnTheCell = [
    ["italic",             "false|true|unset|unset|unset|unset",    "italic"]
    ["italic",             "false|false|unset|unset|unset|unset",   ""]
    ["increase font size", "false|false|unset|18|unset|unset",      ""]
    ["decrease font size", "false|false|unset|16|unset|unset",      ""]
    ["decrease font size", "false|false|unset|14|unset|unset",      ""]
    ["align center",       "false|false|unset|14|CENTER|unset",     "align center"]
    ["align right",        "false|false|unset|14|RIGHT|unset",      "align right"]
    ["align left",         "false|false|unset|14|LEFT|unset",       "align left"]
    ["more decimals",      "false|false|unset|14|LEFT|2",           "align left"]
    ["fewer decimals",     "false|false|unset|14|LEFT|1",           "align left"]
    ["fewer decimals",     "false|false|unset|14|LEFT|0",           "align left"]
  ]
  for [ commandName, format, lit ], n in pressesOnTheCell
    @moveToAndClick_InputEvents cellNamed commandName
    yield "waitNoInputsOngoing"
    @assertValuesEqual "the cell A1, press " + (n + 1) + " (" + commandName + "): its format / the cells lit", format + " / " + lit, formatOfA1() + " / " + litOnTheSheet()

  sheetWindow.fullDestroy()
  yield "waitNoInputsOngoing"
`
};
