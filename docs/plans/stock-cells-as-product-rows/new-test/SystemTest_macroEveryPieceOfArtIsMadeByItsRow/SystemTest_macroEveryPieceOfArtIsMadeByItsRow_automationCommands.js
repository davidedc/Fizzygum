// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroEveryPieceOfArtIsMadeByItsRow.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroEveryPieceOfArtIsMadeByItsRow_automationCommands;

SystemTest_macroEveryPieceOfArtIsMadeByItsRow_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->

  # EVERY PIECE OF ART COMES OUT OF ITS CELL AS ITS ROW MAKES IT, HOWEVER IT IS TAKEN. A piece of art a toolbar
  # offers (a rectangle, a map pin, an arrow) is a row of the product table, as a text box is. Its cell shows the
  # piece itself, and over it lies the row's creator: a click on the cell places the row's product and a drag out
  # of it carries one, at the size the row states, and a pointer resting on the cell is shown the row's name.
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  desktopAtStart = world.children.slice()
  putAwayAllMade = -> each.fullDestroy() for each in world.children.slice() when each not in desktopAtStart
  across = (y, xs) -> (new Point x, y for x in xs)
  artCellsOf = (toolbar) -> (cell for cell in toolbar.contents.childrenNotHandlesNorCarets() when cell.lid instanceof CreatorButtonWdgt)
  cellNamed = (toolbar, words) -> (cell for cell in artCellsOf toolbar when cell.lid.toolTipMessage is words)[0]

  # THE SLIDES TOOLBAR'S TWENTY, floating with no other window, so a click places beside the cell on the desktop;
  # its window made two cells wide, so that every cell shows (as a strip one cell wide, the desktop's height
  # leaves eleven of them behind the chevron). Each by a click, then each by a drag to a place of its own: eight
  # in a first row, the two logos, the vaporwave background (320 across) and its sun in a second, the eight
  # arrows in a third.
  toolbar = new SlidesToolbarWdgt
  slidesWindow = world.openFrameHuggingPayload toolbar, (new Point 20, 10)
  slidesWindow.setExtent new Point 120, 760
  yield "waitNoInputsOngoing"
  places = (across 110, [330, 520, 660, 810, 920, 1030, 1140, 1250]).concat (across 340, [330, 500, 760, 1040]), (across 620, (330 + 110 * n for n in [0...8]))
  @assertValuesEqual "the premise: the Slides toolbar shows twenty cells of art, every one of them [how many | how many shown]", "20|20", [(artCellsOf toolbar).length, (cell for cell in artCellsOf toolbar when cell.isVisible).length].join("|")
  said = takeEachPieceOfArtOut_InputEvents_Macro toolbar, places
  @assertValuesEqual "the Slides toolbar's pieces of art, each by its hover words: what a click on its cell places and a drag out of it lands", "rectangle: RectangleWdgt 200x130 | map pin: MapPinIconWdgt 35x50 | speech bubble: SpeechBubbleWdgt 130x100 | explosion: DestroyIconWdgt 80x80 | scratch area: ScratchAreaIconWdgt 80x80 | flora: FloraIconWdgt 80x80 | scooter: ScooterIconWdgt 80x80 | heart: HeartIconWdgt 80x80 | Fizzygum logo: FizzygumLogoIconWdgt 140x140 | Fizzygum logo with text: FizzygumLogoWithTextIconWdgt 140x140 | vaporwave background: VaporwaveBackgroundIconWdgt 320x320 | vaporwave sun: VaporwaveSunIconWdgt 140x140 | arrow N: ArrowNIconWdgt 80x80 | arrow S: ArrowSIconWdgt 80x80 | arrow W: ArrowWIconWdgt 80x80 | arrow E: ArrowEIconWdgt 80x80 | arrow NW: ArrowNWIconWdgt 80x80 | arrow NE: ArrowNEIconWdgt 80x80 | arrow SW: ArrowSWIconWdgt 80x80 | arrow SE: ArrowSEIconWdgt 80x80", said
  park()
  yield "waitNoInputsOngoing"
  yield "waitForScreenshotReady"
  # image_1: the Slides toolbar and, laid out by the drags, its twenty pieces of art, each at its own size: a
  # rectangle, a map pin, a speech bubble, an explosion, a scratch area, a flower, a scooter and a heart; the
  # two logos, the vaporwave background and its sun; the eight arrows
  takeScreenshot_InputEvents_Macro "SystemTest_macroEveryPieceOfArtIsMadeByItsRow_image_1"
  each.fullDestroy() for each in world.children.slice() when each not in desktopAtStart and each isnt slidesWindow
  yield "waitNoInputsOngoing"

  # WHAT A CELL MAKES IS ITS ROW'S, NOT A COPY OF ITS PICTURE. The rectangle's picture in its cell is made red (by
  # a program: the picture lies under its cell's lid, where no gesture reaches it). A click on the cell and a
  # drag out of it still give a rectangle as the row makes one.
  rectangleCell = cellNamed toolbar, "rectangle"
  picture = rectangleCell.glassBoxItem()
  fresh = ProductCatalog.make AuthoringProducts, "rectangle"
  asTheRowMakesOne = fresh.color.toString()
  fresh.fullDestroy()
  picture.setColor Color.RED
  yield "waitNoInputsOngoing"
  @moveToAndClick_InputEvents rectangleCell
  yield "waitNoInputsOngoing"
  clicked = world.children.filter (w) -> w instanceof RectangleWdgt
  @dragWidgetTo_InputEvents rectangleCell, (new Point 700, 400)
  yield "waitNoInputsOngoing"
  dragged = world.children.filter (w) -> (w instanceof RectangleWdgt) and w not in clicked
  @assertValuesEqual "with the picture in the cell made red, a click and a drag each give one rectangle in the colour its row makes it in, never the picture's [the picture is red | the click: how many, its colour is the row's | the drag: the same]",
    "true|1,true|1,true", [(picture.color.toString() is Color.RED.toString()), [clicked.length, (clicked[0]?.color.toString() is asTheRowMakesOne)].join(), [dragged.length, (dragged[0]?.color.toString() is asTheRowMakesOne)].join()].join("|")

  # A PIECE OF ART HAS A NAME UNDER THE POINTER: a pointer that rests on the heart's cell is shown the row's name
  # (a finger rests nowhere, and is shown none)
  heartCell = cellNamed toolbar, "heart"
  @syntheticEventsMouseMove_InputEvents heartCell, "no button", 100
  yield "waitNoInputsOngoing"
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  tip = (world.children.filter (each) -> each instanceof ToolTipWdgt)[0]
  @assertValuesEqual "a pointer resting on the heart's cell is shown the heart's name, raised by the cell's lid [the tip's words | its raiser is the lid]",
    (if world.hand.pointerCanRest() then "heart|true" else "none|none"), (if tip? then [tip.contents, (tip.widgetInvokingThis is heartCell.lid)].join("|") else "none|none")
  yield "waitForScreenshotReady"
  # image_2: the Slides toolbar, its rectangle's picture red in its cell and the heart's name standing by the
  # heart's cell (a mouse; under a finger no name); the two rectangles the red cell gave, both in the row's grey
  takeScreenshot_InputEvents_Macro "SystemTest_macroEveryPieceOfArtIsMadeByItsRow_image_2"
  park()
  yield "waitNoInputsOngoing"
  putAwayAllMade()
  yield "waitNoInputsOngoing"

  # THE DASHBOARDS TOOLBAR'S TEN: the same rows the Slides toolbar lists, so the same things at the same sizes
  toolbar = new DashboardsToolbarWdgt
  (world.openFrameHuggingPayload toolbar, (new Point 20, 10)).setExtent new Point 120, 760
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the premise: the Dashboards toolbar shows ten cells of art, every one of them [how many | how many shown]", "10|10", [(artCellsOf toolbar).length, (cell for cell in artCellsOf toolbar when cell.isVisible).length].join("|")
  said = takeEachPieceOfArtOut_InputEvents_Macro toolbar, (across 110, [330, 480]).concat (across 340, (330 + 110 * n for n in [0...8]))
  @assertValuesEqual "the Dashboards toolbar's pieces of art", "map pin: MapPinIconWdgt 35x50 | speech bubble: SpeechBubbleWdgt 130x100 | arrow N: ArrowNIconWdgt 80x80 | arrow S: ArrowSIconWdgt 80x80 | arrow W: ArrowWIconWdgt 80x80 | arrow E: ArrowEIconWdgt 80x80 | arrow NW: ArrowNWIconWdgt 80x80 | arrow NE: ArrowNEIconWdgt 80x80 | arrow SW: ArrowSWIconWdgt 80x80 | arrow SE: ArrowSEIconWdgt 80x80", said
  park()
  yield "waitNoInputsOngoing"

  # put away what the test made
  putAwayAllMade()
  yield "waitNoInputsOngoing"`,
    "extraSubroutineSources": [
`takeEachPieceOfArtOut_InputEvents_Macro = (toolbar, places) ->
  # Each piece of art of the toolbar (a cell whose lid is a product's creator), in the toolbar's order, taken both
  # ways: first a click on each cell, what it places noted and destroyed, so the next click finds the desktop as
  # the first did; then a drag out of each cell to its place in \`places\` (where the pointer lets go: the hand
  # carries a creator's product by its centre, or, for a piece so wide that this would put it past the desktop's
  # left edge as it lifts beside the toolbar, by a point nearer its left side, which lies a few pixels apart
  # under a mouse and under a finger: the three widest pieces), where what it lands stays. Answers one line: each
  # cell by its hover words with the one thing both gestures made, its class and size, or what each made where
  # they differ (in class, size, number of widgets inside, or a template left behind).
  widgetsIn = (w) -> 1 + w.children.reduce ((sum, each) -> sum + widgetsIn each), 0
  factsOf = (made) ->
    return made.length + " widgets" unless made.length is 1
    [made[0].constructor.name + " " + made[0].width() + "x" + made[0].height(), (widgetsIn made[0]), made[0].isTemplate is true].join " / "
  cells = (cell for cell in toolbar.contents.childrenNotHandlesNorCarets() when cell.lid instanceof CreatorButtonWdgt)
  clickedFacts = []
  for cell in cells
    before = world.children.slice()
    @moveToAndClick_InputEvents cell
    yield "waitNoInputsOngoing"
    clicked = world.children.filter (w) -> w not in before
    clickedFacts.push factsOf clicked
    each.fullDestroy() for each in clicked
    yield "waitNoInputsOngoing"
  lines = []
  for cell, i in cells
    before = world.children.slice()
    @dragWidgetTo_InputEvents cell, places[i]
    yield "waitNoInputsOngoing"
    draggedFacts = factsOf world.children.filter (w) -> w not in before
    words = cell.lid.toolTipMessage
    if draggedFacts is clickedFacts[i] and draggedFacts.endsWith " / false"
      lines.push words + ": " + draggedFacts.split(" / ")[0]
    else
      lines.push words + ": a click " + clickedFacts[i] + " BUT a drag " + draggedFacts
  lines.join " | "`
    ]
};
