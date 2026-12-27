// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroEveryCreatorMakesItsProduct.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroEveryCreatorMakesItsProduct_automationCommands;

SystemTest_macroEveryCreatorMakesItsProduct_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->

  # EVERY CREATOR MAKES ITS PRODUCT, AND ONE THING HOWEVER IT IS TAKEN. Each creator of the five toolbars that list
  # creators is taken both ways a person takes it: a click on its cell, and a drag out of its cell. The sixteen
  # products come out of the Dashboards, Slides, Patch programming and Windows toolbars (a product two toolbars list
  # comes out of both); the nine tool windows out of the Super toolbar.
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  desktopAtStart = world.children.slice()
  putAwayAllMade = -> each.fullDestroy() for each in world.children.slice() when each not in desktopAtStart

  # THE DASHBOARDS TOOLBAR'S EIGHT, floating with no other window, so a click places beside the creator on the
  # desktop: each by a click, then each by a drag to a place of its own
  toolbar = new DashboardsToolbarWdgt
  world.openFrameHuggingPayload toolbar, (new Point 20, 10)
  yield "waitNoInputsOngoing"
  said = takeEachProductOut_InputEvents_Macro toolbar, 0
  @assertValuesEqual "the Dashboards toolbar's creators, each by its hover words: what a click on it places and a drag out of it lands", "text box: TextWdgt 150x75 | external link: SimpleLinkWdgt 330x65 | scatter plot: FrameWdgt 200x200 | function plot: FrameWdgt 200x200 | bar plot: FrameWdgt 200x200 | 3D plot: FrameWdgt 200x200 | world map: SimpleWorldMapIconWdgt 240x125 | USA map: SimpleUSAMapIconWdgt 230x145", said
  park()
  yield "waitNoInputsOngoing"
  yield "waitForScreenshotReady"
  # image_1: the Dashboards toolbar and, laid out by the drags, a text box, a link, the four plots in their
  # windows (scatter, function, bar, 3D) and the two maps
  takeScreenshot_InputEvents_Macro "SystemTest_macroEveryCreatorMakesItsProduct_image_1"
  putAwayAllMade()
  yield "waitNoInputsOngoing"

  # THE SLIDES TOOLBAR'S FIVE: the link to a video is its own; the other four the Dashboards toolbar lists too,
  # and they come out of this one the same
  toolbar = new SlidesToolbarWdgt
  world.openFrameHuggingPayload toolbar, (new Point 20, 10)
  yield "waitNoInputsOngoing"
  said = takeEachProductOut_InputEvents_Macro toolbar, 0
  @assertValuesEqual "the Slides toolbar's creators", "text box: TextWdgt 150x75 | external link: SimpleLinkWdgt 330x65 | link to video: SimpleVideoLinkWdgt 330x65 | world map: SimpleWorldMapIconWdgt 240x125 | USA map: SimpleUSAMapIconWdgt 230x145", said
  park()
  yield "waitNoInputsOngoing"
  yield "waitForScreenshotReady"
  # image_2: the Slides toolbar and a text box, a link, a link to a video and the two maps
  takeScreenshot_InputEvents_Macro "SystemTest_macroEveryCreatorMakesItsProduct_image_2"
  putAwayAllMade()
  yield "waitNoInputsOngoing"

  # THE PATCH PROGRAMMING TOOLBAR'S FIVE, then THE WINDOWS TOOLBAR'S THREE on the same desktop (the elastic panel,
  # the one product that takes a click-placed widget, is the last taken out, so no click places into a product)
  toolbar = new PatchProgrammingToolbarWdgt
  patchFrame = world.openFrameHuggingPayload toolbar, (new Point 20, 10)
  yield "waitNoInputsOngoing"
  said = takeEachProductOut_InputEvents_Macro toolbar, 0
  @assertValuesEqual "the Patch programming toolbar's creators", "text box: TextWdgt 150x75 | slider node: SliderWdgt 20x100 | color palette: FrameWdgt 200x200 | grayscale palette: FrameWdgt 200x200 | calculating node: FrameWdgt 260x265", said
  patchFrame.fullDestroy()
  yield "waitNoInputsOngoing"
  toolbar = new WindowsToolbarWdgt
  world.openFrameHuggingPayload toolbar, (new Point 20, 10)
  yield "waitNoInputsOngoing"
  said = takeEachProductOut_InputEvents_Macro toolbar, 5
  @assertValuesEqual "the Windows toolbar's creators", "empty window: FrameWdgt 200x200 | panel: FrameWdgt 200x200 | elastic panel: GenericPanelWdgt 200x200", said
  park()
  yield "waitNoInputsOngoing"
  yield "waitForScreenshotReady"
  # image_3: the Windows toolbar and, in the first row, a text box, a slider, the colour palette and the grey one
  # in their windows and a calculating node in its window; in the second, an empty window, a window with a
  # scrolling panel and an elastic panel
  takeScreenshot_InputEvents_Macro "SystemTest_macroEveryCreatorMakesItsProduct_image_3"
  putAwayAllMade()
  yield "waitNoInputsOngoing"

  # THE SUPER TOOLBAR'S NINE: a click on each opens a tool window on the desktop beside it, which is then stood in
  # a row of its own so that the next opens clear of it (the snippets window and the one-off note the windows
  # toolbar brings, which are no narrow strips, to the right). What a click opened is read back to front: the
  # windows toolbar's window stands in front of the note it brings.
  #   A document stands open all the while. A click on a product's creator places into the topmost window that
  # takes a placed widget, as a document does, so each tool window standing on the DESKTOP is its own creator's
  # doing: the line below reads what each click added to the desktop, and a tool window placed into the document
  # would be missing from it.
  toolbar = new SuperToolbarWdgt
  world.openFrameHuggingPayload toolbar, (new Point 20, 10)
  world.openFrameWith (new DocumentWdgt), (new Point 250, 330), (new Point 1010, 520)
  yield "waitNoInputsOngoing"
  openerCells = (cell for cell in toolbar.contents.childrenNotHandlesNorCarets() when cell.glassBoxItem?() instanceof CreatorButtonWdgt)
  opened = []
  strips = 0
  wide = 0
  firstOpened = undefined
  for cell in openerCells
    before = world.children.slice()
    @moveToAndClick_InputEvents cell
    yield "waitNoInputsOngoing"
    fresh = world.children.filter (w) -> w not in before
    firstOpened ?= fresh[0]
    opened.push cell.glassBoxItem().toolTipMessage.split("\\n").join(" ") + ": " + (each.constructor.name + " of " + each.contents?.constructor.name for each in fresh).join " and "
    for each in fresh
      if each.contents instanceof ToolbarWdgt
        each.moveTo new Point 180 + 110 * strips++, 10
      else
        each.moveTo new Point 1500, 10 + 420 * wide++
    yield "waitNoInputsOngoing"
  @assertValuesEqual "the Super toolbar's creators, each by its hover words: the windows a click on it opens on the desktop, a document standing open", "Text tools: FrameWdgt of TextToolbarWdgt | Useful text snippets: FrameWdgt of DocumentViewportWdgt | items for slides: FrameWdgt of SlidesToolbarWdgt | Sheet tools: FrameWdgt of SheetToolbarWdgt | Dashboard tools: FrameWdgt of DashboardsToolbarWdgt | plots/graphs: FrameWdgt of PlotsToolbarWdgt | Paint tools: FrameWdgt of PaintToolbarWdgt | components that can be connected: FrameWdgt of PatchProgrammingToolbarWdgt | many types of pre-made windows: DocumentWdgt of DocumentViewportWdgt and FrameWdgt of WindowsToolbarWdgt", opened.join " | "

  # and a drag out of the first of them carries the same tool window as its click opened
  before = world.children.slice()
  @dragWidgetTo_InputEvents openerCells[0], (new Point 1300, 200)
  yield "waitNoInputsOngoing"
  dragged = world.children.filter (w) -> w not in before
  @assertValuesEqual "a drag out of the Text tools creator lands one tool window, as large as the one its click opened", "1 TextToolbarWdgt true", dragged.length + " " + dragged[0]?.contents?.constructor.name + " " + (dragged[0]?.extent().equals firstOpened.extent())
  park()
  yield "waitNoInputsOngoing"
  yield "waitForScreenshotReady"
  # image_4: the Super toolbar; in a row, the eight toolbars its creators open, each in its window (text, slides,
  # sheet, dashboards, plots, paint, patch programming, windows); to the right the snippets window and, under it,
  # the note the windows toolbar brings; the second text toolbar, the one the drag landed; and, under the row, the
  # document that stood open, as it was
  takeScreenshot_InputEvents_Macro "SystemTest_macroEveryCreatorMakesItsProduct_image_4"

  # put away what the test made
  putAwayAllMade()
  yield "waitNoInputsOngoing"`,
    "extraSubroutineSources": [
`takeEachProductOut_InputEvents_Macro = (toolbar, firstPlace) ->
  # Each creator of the toolbar (a cell whose tool is a creator button), in the toolbar's order, taken both ways: first
  # a click on each cell, what it places noted and destroyed, so the next click finds the desktop as the first did;
  # then a drag out of each cell to a place of its own on the desktop, in a grid of five across from the place
  # numbered firstPlace, where what it lands stays (a product hangs from the pointer by a point a little inside its
  # left edge, so the places leave the widest of them, 330, clear of the next and of the desktop's right edge).
  # Answers one line: each creator by its hover words with the one thing both gestures made, its class and size,
  # or what each made where they differ.
  placeOfThePointer = (n) -> new Point 285 + 348 * (n % 5), 150 + 290 * Math.floor(n / 5)
  widgetsIn = (w) -> 1 + w.children.reduce ((sum, each) -> sum + widgetsIn each), 0
  factsOf = (made) ->
    return made.length + " widgets" unless made.length is 1
    [made[0].constructor.name + " " + made[0].width() + "x" + made[0].height(), (widgetsIn made[0]), made[0].isTemplate is true].join " / "
  cells = (cell for cell in toolbar.contents.childrenNotHandlesNorCarets() when cell.glassBoxItem?() instanceof CreatorButtonWdgt)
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
    @dragWidgetTo_InputEvents cell, (placeOfThePointer firstPlace + i)
    yield "waitNoInputsOngoing"
    draggedFacts = factsOf world.children.filter (w) -> w not in before
    words = cell.glassBoxItem().toolTipMessage
    if draggedFacts is clickedFacts[i] and draggedFacts.endsWith " / false"
      lines.push words + ": " + draggedFacts.split(" / ")[0]
    else
      lines.push words + ": a click " + clickedFacts[i] + " BUT a drag " + draggedFacts
  lines.join " | "`
    ]
};
