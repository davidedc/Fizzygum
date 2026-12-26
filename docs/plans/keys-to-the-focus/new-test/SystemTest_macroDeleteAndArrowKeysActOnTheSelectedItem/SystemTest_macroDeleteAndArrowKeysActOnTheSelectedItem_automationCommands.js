// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem.js); HOW macro tests work in general is
// documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem_automationCommands;

SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # DELETE AND THE ARROW KEYS ACT ON THE SELECTED ITEM. With no caret live and a key the editor focus leaves, the
  # world acts on the widget wearing the selection ring, where the surface it stands on keeps as a step what a person
  # does to it (WorldWdgt.pressKey, focusVerbForKey): a slide's page being edited, a plain panel, the desktop. So:
  #   - an arrow nudges the item one pixel, ten with Shift held, placed as a program's moveTo places it
  #     (PanelWdgt.nudgeAsAStep); the nudges of one item, no other step of the surface between, are ONE step, which
  #     one Cmd+Z takes back whole;
  #   - Delete and Backspace close it as its menu's Delete does (Widget.closeAsAStep): it rests in the bin, a step
  #     of its surface, which is the focus then, so Cmd+Z puts it back;
  #   - the keys do nothing, and the browser's own default stays on them (WorldWdgt.keyIsACommand), on the page
  #     itself, with Cmd or Alt held, in view mode, on a widget wearing no ring, on a window's content and in a
  #     document's flow; and while a caret is live they are the caret's. A panel on the desktop wears the ring, and
  #     takes them.
  #   Every expected value is derived here from the test's own acts: a box read before the keys, plus what they add.
  key = (k) => @syntheticEventsShortcutsAndSpecialKeys_InputEvents k
  toolAsFound = world.user.heldDrawingChoice "tool"
  bareDesktop = new Point 1880, 840
  park = => @syntheticEventsMouseMove_InputEvents bareDesktop, "no button"
  # does a widget rest in the bin (as a program reads it, WorldWdgt.binContents)
  rests = (w) -> world.binContents().indexOf(w) >= 0
  boxOn = (surface, w) -> (w.position().subtract surface.position()).toString() + " " + w.extent().toString()
  # the box a widget would have, moved by (dx, dy) from the box given as boxOn gives it
  movedBy = (surface, w, dx, dy) -> (w.position().subtract(surface.position()).add new Point dx, dy).toString() + " " + w.extent().toString()
  # would the browser's own default be kept off a key, asked as the bridge asks the world of a keydown
  # (WorldWdgt.keyIsACommand); the chord as the key verb takes it ("Shift+ArrowRight", "Meta+ArrowRight")
  aCommand = (chord) ->
    parts = chord.split "+"
    k = parts[parts.length - 1]
    world.keyIsACommand k, k, ("Shift" in parts), ("Ctrl" in parts), ("Alt" in parts), ("Meta" in parts)
  # press each key in turn, the queue drained after each. Run as press.call @, ..., so @ is the toolkit
  press = (keys...) ->
    for k in keys
      key k
      yield "waitNoInputsOngoing"
    return
  undo = ->
    key "Meta+z"
    yield "waitNoInputsOngoing"
  redo = ->
    key "Shift+Meta+z"
    yield "waitNoInputsOngoing"

  # FIXTURE: a Slides window, 840 x 640 at (20, 40), opened as a program opens one round a slide, its Slides toolbar
  # docked on it; its page; and the toolbar's cell holding a rectangle, 200 x 130. The person holds no tool.
  world.user.holdDrawingChoice "tool", undefined
  slides = world.openFrameWith (new SlideWdgt), (new Point 840, 640), (new Point 20, 40)
  yield "waitNoInputsOngoing"
  page = slides.workpiece()
  pagePoint = (dx, dy) -> page.position().add new Point dx, dy
  slidesBar = (slides.dockedPayloads().filter (p) -> p instanceof SlidesToolbarWdgt)[0]
  rectangleCell = slidesBar.contents.childrenNotHandlesNorCarets().find (c) -> (c instanceof GlassBoxBottomWdgt) and c.glassBoxItem()?.constructor is RectangleWdgt
  park()
  yield "waitNoInputsOngoing"
  # the plain rectangles standing on a surface itself
  rectanglesOn = (surface) -> surface.children.filter (w) -> w.constructor is RectangleWdgt
  # a rectangle dragged out of its cell and dropped at a screen point (it is carried centred under the pointer), then
  # the pointer parked: answers the rectangle that came to stand on the surface, in the colour given. Run as
  # rectangleOnto.call @, ..., so @ is the toolkit
  rectangleOnto = (surface, at, colour) ->
    before = rectanglesOn(surface).slice()
    @dragWidgetTo_InputEvents rectangleCell, at
    yield "waitNoInputsOngoing"
    park()
    yield "waitNoInputsOngoing"
    [made] = rectanglesOn(surface).filter (w) -> w not in before
    made.setColor colour
    made
  # a left click on a widget, where it shows, and the pointer parked: the click that selects it. Run as
  # select.call @, ..., so @ is the toolkit
  select = (widget, fraction = [0.5, 0.5]) ->
    @moveToAndClickAtScreenFractionOf_InputEvents widget, fraction
    yield "waitNoInputsOngoing"
    park()
    yield "waitNoInputsOngoing"
  blue = Color.create 120, 160, 230
  red = Color.create 230, 130, 120
  # the record the page keeps of a widget's box, and the box that record grants on the page as it is now: each edge
  # the fraction of the page, rounded alone
  recordOf = (w) -> page.placeOf(w).edges
  boxGranted = (edges) ->
    left = Math.round edges.left * page.width()
    top = Math.round edges.top * page.height()
    (new Point left, top).toString() + " " + (new Point Math.round(edges.right * page.width()) - left, Math.round(edges.bottom * page.height()) - top).toString()
  # a widget as it shows on the screen: its top left, top right and bottom left corners, rounded
  cornersOnScreen = (w) ->
    ((w.localPointToScreen corner).round() for corner in [w.topLeft(), w.topRight(), w.bottomLeft()])
  a = b = undefined
  backToFront = ->
    named = [[a, "A"], [b, "B"]]
    names = page.children.map (child) -> (named.find ([w]) -> w? and child.isAncestorOf w)?[1] ? ""
    (names.filter (name) -> name isnt "").join " "
  @assertValuesEqual "the fixture: the page a stretchable panel in edit mode, empty, with nothing to undo; the docked toolbar shows a cell holding a rectangle [the page's class, edit mode, its rectangles, the cell shows, the page can undo]",
    "StretchablePanelWdgt|true|0|true|false", [page.constructor.name, slides.isInEditMode(), rectanglesOn(page).length, (rectangleCell?.isVisible is true), page.canUndo()].join("|")

  # (1) THE ARROWS NUDGE THE ITEM IN THE RING. A, blue, made at page point (260, 200), then B, red, at (560, 360):
  # B's drop leaves it the focus, in the ring. Each arrow moves B one pixel its way, ten with Shift held; the record
  # the page keeps of B's box follows it; A stays. The browser's default is kept off each of these keys.
  a = yield from rectangleOnto.call @, page, (pagePoint 260, 200), blue
  b = yield from rectangleOnto.call @, page, (pagePoint 560, 360), red
  aStart = boxOn page, a
  bStart = boxOn page, b
  @assertValuesEqual "the premise of (1): B, just dropped on the page, is the focus and wears the ring; no caret is live [the focus is B, B is selected, a caret, back to front]",
    "true|true|false|A B", [(world.editorFocusWdgt is b), world.isEditorSelected(b), world.caret?, backToFront()].join("|")
  arrows = ["ArrowRight", "ArrowDown", "ArrowLeft", "ArrowUp", "Shift+ArrowRight", "Shift+ArrowDown", "Shift+ArrowLeft", "Shift+ArrowUp", "ArrowRight", "Shift+ArrowDown"]
  reaches = [[1, 0], [1, 1], [0, 1], [0, 0], [10, 0], [10, 10], [0, 10], [0, 0], [1, 0], [1, 10]]
  commands = (aCommand chord for chord in arrows)
  expectedBoxes = (movedBy(page, b, dx, dy) for [dx, dy] in reaches)
  foundBoxes = []
  for chord in arrows
    yield from press.call @, chord
    foundBoxes.push boxOn page, b
  @assertValuesEqual "(1) each arrow is a command of the world, kept off the browser [ArrowRight, ArrowDown, ArrowLeft, ArrowUp, then each with Shift, then ArrowRight and Shift+ArrowDown]",
    (true for chord in arrows).join("|"), commands.join("|")
  @assertValuesEqual "(1) each arrow moves B one pixel its way, ten with Shift held [B's box on the page after each of the ten keys]",
    expectedBoxes.join("|"), foundBoxes.join("|")
  bNudged = boxOn page, b
  @assertValuesEqual "(1) the record the page keeps of B grants the box B stands in; A never moved; B is the focus, in the ring [the box B's record grants, B's box, A's box, the focus is B, B is selected]",
    bNudged + "|" + bNudged + "|" + aStart + "|true|true", [boxGranted(recordOf b), (boxOn page, b), (boxOn page, a), (world.editorFocusWdgt is b), world.isEditorSelected(b)].join("|")
  yield "waitForScreenshotReady"
  # image_0: the Slides window; on its page A, blue, where it was dropped, and B, red, in the selection ring, one
  # pixel right of and ten below where it was dropped.
  takeScreenshot_InputEvents_Macro "SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem_image_0"

  # (2) A RUN OF NUDGES IS ONE STEP. The page keeps two steps: B's making, and the ten nudges. One Cmd+Z puts B back
  # where it stood before the first; a second takes B's making back, so B rests in the bin: there was no other nudge
  # step between. Shift+Cmd+Z twice brings B back, then to where the run left it.
  yield from undo()
  afterOneUndo = [(boxOn page, b), rests(b), page.canUndo()].join " "
  yield from undo()
  afterTwoUndos = [rests(b), page.canUndo()].join " "
  yield from redo()
  afterOneRedo = [(boxOn page, b), rests(b)].join " "
  yield from redo()
  afterTwoRedos = [(boxOn page, b), page.canRedo()].join " "
  @assertValuesEqual "(2) one Cmd+Z takes the whole run back, the next B's making; the two redos bring B back and then to where the run left it [after one undo: B's box, B rests, can undo; after two: B rests, can undo; after one redo: B's box, B rests; after two: B's box, can redo]",
    [bStart + " false true", "true true", bStart + " false", bNudged + " false"].join("|"), [afterOneUndo, afterTwoUndos, afterOneRedo, afterTwoRedos].join("|")

  # (3) A RUN ENDS AT ANOTHER STEP, AND IS OF ONE ITEM. B selected again by a click and nudged right by one; A
  # selected and nudged down twice; B selected and nudged right by one more. Three steps: Cmd+Z takes B back by its
  # last nudge alone, the next takes both of A's back, the next B's first.
  yield from select.call @, b
  selectedByAClick = world.isEditorSelected b
  # A's and B's boxes, and the ones expected: where the two stand now, A moved down and B moved right by so much
  boxes = -> (boxOn page, a) + " / " + (boxOn page, b)
  both = (aDown, bRight) -> movedBy(page, a, 0, aDown) + " / " + movedBy(page, b, bRight, 0)
  expectedBoxes = [both(2, 2), both(2, 1), both(0, 1), both(0, 0)]
  yield from press.call @, "ArrowRight"
  yield from select.call @, a
  yield from press.call @, "ArrowDown", "ArrowDown"
  yield from select.call @, b
  yield from press.call @, "ArrowRight"
  foundBoxes = [boxes()]
  for each in [1..3]
    yield from undo()
    foundBoxes.push boxes()
  @assertValuesEqual "(3) a click selects B; three runs are three steps, each taken back alone [B selected by the click; A's and B's boxes after the runs, after one undo, after two, after three]",
    ["true"].concat(expectedBoxes).join("|"), [selectedByAClick].concat(foundBoxes).join("|")

  # A RUN ENDS AT AN UNDO TOO, AND AT A STEP OF ANOTHER KIND. B is the focus still. ArrowRight, after the three
  # undos, is a step of its own; B dragged by the hand to page point (400, 400) is another; ArrowDown after the drag
  # another. Cmd+Z takes each back alone: the nudge down, the drag, the nudge right.
  stillSelected = world.isEditorSelected b
  nudgedRight = movedBy page, b, 1, 0
  yield from press.call @, "ArrowRight"
  @dragWidgetTo_InputEvents b, pagePoint 400, 400
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  dragged = boxOn page, b
  draggedAndSelected = [(dragged isnt nudgedRight), world.isEditorSelected(b)].join " "
  nudgedDown = movedBy page, b, 0, 1
  yield from press.call @, "ArrowDown"
  foundBoxes = [boxOn page, b]
  for each in [1..3]
    yield from undo()
    foundBoxes.push boxOn page, b
  @assertValuesEqual "(3) a nudge after an undo, a drag by the hand and a nudge after the drag are three steps, each taken back alone [B selected after the undos; B moved by the drag and selected; B's box after the three acts, after one undo, after two, after three]",
    ["true", "true true", nudgedDown, dragged, nudgedRight, bNudged].join("|"), [stillSelected, draggedAndSelected].concat(foundBoxes).join("|")

  # (4) DELETE AND BACKSPACE CLOSE THE ITEM IN THE RING AS ITS MENU'S DELETE DOES. B is the focus still. Backspace
  # sends it to the bin, a step of the page, which is the focus then; a second Backspace finds the page in the ring,
  # no item, and does nothing. Cmd+Z puts B back in its box, in front of A. Then A, selected, and the Delete key.
  bHere = boxOn page, b
  backspaceIsACommand = aCommand "Backspace"
  yield from press.call @, "Backspace"
  @assertValuesEqual "(4) Backspace, with B in the ring, is a command of the world and sends B to the bin: a step of the page, which is the focus and what an undo acts on [a command, B rests, back to front, the focus is the page, the undo subject is the page]",
    "true|true|A|true|true", [backspaceIsACommand, rests(b), backToFront(), (world.editorFocusWdgt is page), (world.undoSubject() is page)].join("|")
  commandOnThePage = [aCommand("Backspace"), aCommand("Delete"), aCommand("ArrowRight")].join " "
  yield from press.call @, "Backspace", "Delete", "ArrowRight"
  @assertValuesEqual "(4) with the page itself in the ring, Backspace, Delete and an arrow are no command and do nothing: the window stands, A stands where it was [commands, the page is selected, the window stands, back to front, A's box]",
    "false false false|true|true|A|" + aStart, [commandOnThePage, world.isEditorSelected(page), (slides.parent is world), backToFront(), (boxOn page, a)].join("|")
  yield from undo()
  @assertValuesEqual "(4) Cmd+Z puts B back in its box, in front of A [B rests, back to front, B's box]",
    "false|A B|" + bHere, [rests(b), backToFront(), (boxOn page, b)].join("|")
  yield from select.call @, a
  yield from press.call @, "Delete"
  aRested = rests a
  yield from undo()
  @assertValuesEqual "(4) the Delete key sends A, selected, to the bin, and Cmd+Z puts it back behind B, in its box [A rested, A rests, back to front, A's box]",
    "true|false|A B|" + aStart, [aRested, rests(a), backToFront(), (boxOn page, a)].join("|")

  # (5) A TURNED ITEM is nudged as it shows: B, turned 20 degrees by a program, then selected; ArrowRight and
  # Shift+ArrowDown move each of its corners on the screen one pixel right and ten down; Cmd+Z puts them back.
  b.setRotationDegrees 20
  yield "waitNoInputsOngoing"
  yield from select.call @, b
  cornersBefore = cornersOnScreen b
  turnedAndSelected = [((cornersBefore[1].y - cornersBefore[0].y) > 40), world.isEditorSelected(b)].join " "
  yield from press.call @, "ArrowRight", "Shift+ArrowDown"
  cornersNudged = cornersOnScreen(b).join()
  yield "waitForScreenshotReady"
  # image_1: the page with A, blue, and B, red, turned 20 degrees in its ring, which turns with it, one pixel right
  # of and ten below where it stood when it was turned.
  takeScreenshot_InputEvents_Macro "SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem_image_1"
  yield from undo()
  @assertValuesEqual "(5) B, turned, is nudged where it shows, and one Cmd+Z puts it back [turned on the screen and selected; its corners after the two keys; after the undo]",
    ["true true", (corner.add(new Point 1, 10) for corner in cornersBefore).join(), cornersBefore.join()].join("|"), [turnedAndSelected, cornersNudged, cornersOnScreen(b).join()].join("|")

  # (6) THE KEYS ARE LEFT ALONE where they would act on no item of a surface that keeps steps. Each time: the key is
  # no command of the world, and nothing moves or leaves.
  #   With Cmd or Alt held, B in the ring: nothing.
  bTurnedBox = cornersOnScreen(b).join()
  withModifiers = (aCommand chord for chord in ["Meta+ArrowRight", "Alt+ArrowRight", "Meta+Backspace", "Alt+Delete"]).join " "
  yield from press.call @, "Meta+ArrowRight", "Alt+ArrowRight", "Meta+Backspace", "Alt+Delete"
  @assertValuesEqual "(6) with Cmd or Alt held the keys are no command and B, in the ring, stays [commands, B selected, B rests, B's corners]",
    "false false false false|true|false|" + bTurnedBox, [withModifiers, world.isEditorSelected(b), rests(b), cornersOnScreen(b).join()].join("|")
  #   While a caret is live the keys are the caret's: a text on the page, clicked at its end, loses a letter to
  #   Backspace and its caret a slot to ArrowLeft, and stands where it was. Escape ends the edit: the text is the
  #   item in the ring, and ArrowRight nudges it.
  note = new StringWdgt "note"
  note.isEditable = true
  page.embed note, at: pagePoint 80, 470
  yield "waitNoInputsOngoing"
  noteBox = boxOn page, note
  @clickOnTextSlot_InputEvents note, 4
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  caretBefore = [world.caret?.target is note, world.caret?.slot].join " "
  yield from press.call @, "Backspace", "ArrowLeft"
  whileEditing = [note.text, world.caret?.slot, rests(note), (boxOn page, note)].join " "
  yield from press.call @, "Escape"
  afterEscape = [world.caret?, world.isEditorSelected(note)].join " "
  noteNudged = movedBy page, note, 1, 0
  yield from press.call @, "ArrowRight"
  @assertValuesEqual "(6) with a caret in a text the keys are the caret's; once Escape ends the edit the text is the item, and an arrow nudges it [the caret in the text and its slot; after Backspace and ArrowLeft: the text, the caret's slot, it rests, its box; after Escape: a caret, the text selected; after ArrowRight: its box]",
    ["true 4", "not 2 false " + noteBox, "false true", noteNudged].join("|"), [caretBefore, whileEditing, afterEscape, (boxOn page, note)].join("|")
  #   A window's content stands on its window, not on the page: the rectangle a small window on the page shows,
  #   selected, takes no key, and the window stays (its bar's button and its menu close it, each a step of the page:
  #   SystemTest_macroUndoPutsBackAWidgetAPersonDeleted).
  nested = world.openFrameWith (new RectangleWdgt (new Point 100, 80), (Color.create 240, 220, 150)), (new Point 240, 180), (new Point 1300, 100)
  yield "waitNoInputsOngoing"
  page.embed nested, at: pagePoint 560, 60
  yield "waitNoInputsOngoing"
  nestedBox = boxOn page, nested
  yield from select.call @, nested.contents
  onContent = [world.isEditorSelected(nested.contents), aCommand("Backspace"), aCommand("Delete"), aCommand("ArrowRight")].join " "
  yield from press.call @, "Backspace", "Delete", "ArrowRight"
  @assertValuesEqual "(6) a window's content, selected, takes no key, and its window stays on the page where it was [selected, Backspace a command, Delete a command, ArrowRight a command; the window on the page, it rests, its box]",
    "true false false false|true|false|" + nestedBox, [onContent, (nested.parent is page), rests(nested), (boxOn page, nested)].join("|")
  #   In view mode nothing is an item: A, clicked, wears no ring and takes no key.
  slides.disableDragsDropsAndEditing()
  yield "waitNoInputsOngoing"
  yield from select.call @, a
  inViewMode = [slides.isInEditMode(), world.isEditorSelected(a), aCommand("Backspace"), aCommand("ArrowRight")].join " "
  yield from press.call @, "Backspace", "ArrowRight"
  viewModeLeftAlone = [rests(a), (boxOn page, a)].join " "
  slides.enableDragsDropsAndEditing()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(6) in view mode A, clicked, wears no ring; the keys are no command and A stays [edit mode, A selected, Backspace a command, ArrowRight a command; then A rests, A's box]",
    "false false false false|false " + aStart, [inViewMode, viewModeLeftAlone].join("|")
  #   On the desktop a shape wears no ring: D, dropped at (1700, 700), is the focus, and takes no key.
  d = yield from rectangleOnto.call @, world, (new Point 1700, 700), blue
  dBox = boxOn world, d
  onTheDesktop = [(world.editorFocusWdgt is d), world.isEditorSelected(d), aCommand("Backspace"), aCommand("ArrowRight")].join " "
  yield from press.call @, "Backspace", "ArrowRight"
  @assertValuesEqual "(6) a shape on the desktop is the focus but wears no ring; the keys are no command and it stays [the focus is D, D selected, Backspace a command, ArrowRight a command, D on the desktop, D's box]",
    "true false false false|true|" + dBox, [onTheDesktop, (d.parent is world), (boxOn world, d)].join("|")
  #   A PANEL on the desktop does wear the ring, the surface a person edits and an item of the desktop at once: an
  #   arrow nudges it, Backspace sends it to the bin, a step of the desktop, and Cmd+Z puts it back.
  panel = new PanelWdgt
  panel.setExtent new Point 160, 120
  world.embed panel, at: new Point 1480, 560
  yield "waitNoInputsOngoing"
  yield from select.call @, panel
  panelBox = boxOn world, panel
  onThePanel = [world.isEditorSelected(panel), aCommand("Backspace"), aCommand("ArrowRight")].join " "
  panelNudged = movedBy world, panel, 0, 10
  yield from press.call @, "Shift+ArrowDown"
  panelAfterTheArrow = boxOn world, panel
  yield from press.call @, "Backspace"
  panelGone = [rests(panel), (world.editorFocusWdgt is world)].join " "
  yield from undo()
  @assertValuesEqual "(6) a panel on the desktop, clicked, wears the ring and takes the keys [selected, Backspace a command, ArrowRight a command; its box after Shift+ArrowDown; after Backspace: it rests, the focus is the desktop; after Cmd+Z: on the desktop, its box]",
    ["true true true", panelNudged, "true true", "true " + panelNudged].join("|"), [onThePanel, panelAfterTheArrow, panelGone, [(panel.parent is world), (boxOn world, panel)].join " "].join("|")
  #   In a document's flow, which keeps no step, an item in the ring takes no key.
  docs = world.openFrameWith (new DocumentWdgt), (new Point 460, 480), (new Point 1300, 40)
  yield "waitNoInputsOngoing"
  @dragWidgetTo_InputEvents rectangleCell, @contentPointOf docs
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  [inFlow] = docs.collectAllChildrenBottomToTopSuchThat (w) -> w.constructor is RectangleWdgt
  flowBox = boxOn docs, inFlow
  inADocument = [world.isEditorSelected(inFlow), aCommand("Backspace"), aCommand("Delete"), aCommand("ArrowRight")].join " "
  yield from press.call @, "Backspace", "Delete", "ArrowRight"
  @assertValuesEqual "(6) a rectangle in a document's flow wears the ring; the keys are no command and it stays in the flow [selected, Backspace a command, Delete a command, ArrowRight a command; it stands in the document, it rests, its box]",
    "true false false false|true|false|" + flowBox, [inADocument, docs.isAncestorOf(inFlow), rests(inFlow), (boxOn docs, inFlow)].join("|")

  # the world as the test found it: the person's tool given back; the windows, with all they hold, and D destroyed
  world.user.holdDrawingChoice "tool", toolAsFound
  d.fullDestroy()
  panel.fullDestroy()
  slides.fullDestroy()
  docs.fullDestroy()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the world holds no window and no rectangle, and the bin none again [windows, rectangles on the desktop, widgets in the bin]",
    "0|0|0", [world.windows().length, (world.children.filter (w) -> w.constructor is RectangleWdgt).length, world.binContents().length].join("|")
`
};
