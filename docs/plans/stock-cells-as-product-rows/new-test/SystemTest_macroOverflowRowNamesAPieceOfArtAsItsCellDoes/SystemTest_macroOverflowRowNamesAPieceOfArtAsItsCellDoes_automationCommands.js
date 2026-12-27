// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes_automationCommands;

SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->

  # A PIECE OF ART HAS ONE NAME. A toolbar too long for its window keeps the tools that do not fit behind a
  # chevron, whose menu lists them, one row each. The row of a piece of art carries the name a pointer resting on
  # its cell is told, the name of its product row: "heart" in both places, never "heart" in one and "heart icon"
  # in the other.
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  desktopAtStart = world.children.slice()

  # THE SLIDES TOOLBAR in a floating window one cell wide: the desktop's height leaves eleven of its pieces of
  # art behind the chevron
  toolbar = new SlidesToolbarWdgt
  world.openFrameHuggingPayload toolbar, (new Point 300, 10)
  yield "waitNoInputsOngoing"
  hidden = toolbar.contents.cellsBehindTheOverflowChevron()
  told = (cell.lid?.toolTipMessage for cell in hidden)
  @assertValuesEqual "the premise: eleven cells stand behind the chevron, each a piece of art whose lid has hover words [the words]",
    "Fizzygum logo with text|vaporwave background|vaporwave sun|arrow N|arrow S|arrow W|arrow E|arrow NW|arrow NE|arrow SW|arrow SE", told.join("|")

  @moveToAndClick_InputEvents toolbar.contents.overflowChevron
  yield "waitNoInputsOngoing"
  menu = @getMostRecentlyOpenedMenu()
  rows = if @popUpIsShown menu then (item.labelString for item in menu.testItems()) else ["no menu shown"]
  @assertValuesEqual "each row is named as a pointer resting on its cell is told, capitalised as a row is [the rows' words]",
    (CommandPanelWdgt.rowLabelOfValue words for words in told).join("|"), rows.join("|")
  park()
  yield "waitNoInputsOngoing"
  yield "waitForScreenshotReady"
  # image_1: the Slides toolbar, one cell wide, its chevron at its foot, and the chevron's menu over it: eleven
  # rows, each a small picture of its piece and the piece's name (Fizzygum logo with text, Vaporwave background,
  # Vaporwave sun, Arrow N ... Arrow SE)
  takeScreenshot_InputEvents_Macro "SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes_image_1"

  # A ROW DOES WHAT ITS CELL DOES: the "Arrow SE" row places the arrow its row of the product table makes
  @moveToItemOfMenuAndClick_InputEvents menu, "Arrow SE"
  yield "waitNoInputsOngoing"
  placed = world.children.filter (w) -> w instanceof ArrowSEIconWdgt
  @assertValuesEqual "a click on the Arrow SE row places one arrow, at its row's size, and puts the menu away [how many, its size | the menu shown]",
    "1,80x80|false", [[placed.length, placed[0]?.width() + "x" + placed[0]?.height()].join(), (@popUpIsShown menu)].join("|")

  # put away what the test made
  park()
  yield "waitNoInputsOngoing"
  each.fullDestroy() for each in world.children.slice() when each not in desktopAtStart
  yield "waitNoInputsOngoing"`
};
