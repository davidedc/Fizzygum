// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroUndoPutsBackAWidgetAPersonDeleted.js); HOW macro tests work in general is
// documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroUndoPutsBackAWidgetAPersonDeleted_automationCommands;

SystemTest_macroUndoPutsBackAWidgetAPersonDeleted_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # A WIDGET A PERSON DELETES IS A STEP OF THE SURFACE IT STOOD ON. The widget menu's Delete, and Close on a window
  # standing on a page, by its menu or by its bar's button, are a person's close (Widget.closeAsAStep): the surface
  # the widget stood on takes it off as a step of its history (PanelWdgt._removeAsAStepNoSettle, SurfaceHistory.recordRemoved)
  # and becomes the focus, so the undo keys act on it next. So:
  #   - Cmd+Z right after a delete puts the widget back as the surface kept it: its box, the record a slide's page
  #     keeps of it, its turn, and its depth among what stands there; Shift+Cmd+Z sends it to the bin again;
  #   - on a page resized since the delete it comes back where its RECORD says, at the size the page grants now;
  #   - a window standing on the page is put back whichever way the person closed it;
  #   - no step is made by a program's close, of a window standing on the desktop, or in a document's flow, which
  #     keeps none; and a deleted widget that is destroyed is a step no more.
  #   Every expected value is derived here from the test's own acts: a box, a record, an order or corners read before
  # the delete they must survive.
  key = (k) => @syntheticEventsShortcutsAndSpecialKeys_InputEvents k
  toolAsFound = world.user.heldDrawingChoice "tool"
  bareDesktop = new Point 1880, 840
  park = => @syntheticEventsMouseMove_InputEvents bareDesktop, "no button"
  # does a widget rest in the bin (as a program reads it, WorldWdgt.binContents)
  rests = (w) -> world.binContents().indexOf(w) >= 0
  boxOn = (surface, w) -> (w.position().subtract surface.position()).toString() + " " + w.extent().toString()
  # would the browser's own default be kept off Cmd+Z, asked as the bridge asks it of a keydown on the world's canvas
  keptOffTheBrowser = ->
    fake = {key: "z", code: "KeyZ", shiftKey: false, ctrlKey: false, altKey: false, metaKey: true, target: world.worldCanvas}
    world.browserInput._keydownDefaultIsPrevented fake   # macro-private-call-sanctioned: oracle -- the bridge's own verdict, which no headless browser can show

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
  # A ROW OF A WIDGET'S OWN MENU, chosen the way a person reaches it: a right-click at the widget's centre on the
  # screen (a hold under a finger); where that opens the hierarchy menu, one row per widget under the pointer, the row
  # standing for the widget, which opens its own menu; then the row named there, and the pointer parked. Run as
  # chooseFromOwnMenuOf.call @, ..., so @ is the toolkit
  chooseFromOwnMenuOf = (widget, rowLabel) ->
    @moveToAndClickAtScreenFractionOf_InputEvents widget, [0.5, 0.5], "right button"
    yield "waitNoInputsOngoing"
    menu = @getMostRecentlyOpenedMenu()
    if (@rowsOfMenuStandingFor menu, widget).length > 0
      @moveToRowOfMenuStandingForAndClick_InputEvents menu, widget
      yield "waitNoInputsOngoing"
    @moveToItemOfMenuAndClick_InputEvents @getMostRecentlyOpenedMenu(), rowLabel
    yield "waitNoInputsOngoing"
    park()
    yield "waitNoInputsOngoing"
  undo = ->
    key "Meta+z"
    yield "waitNoInputsOngoing"
  redo = ->
    key "Shift+Meta+z"
    yield "waitNoInputsOngoing"
  blue = Color.create 120, 160, 230
  red = Color.create 230, 130, 120
  green = Color.create 130, 200, 140
  # the record the page keeps of a widget's box, in fractions of the page, to 6 places, and the box that record grants
  # on the page as it is now: each edge the fraction of the page, rounded alone
  recordOf = (w) -> page.placeOf(w).edges
  inPlaces = (edges) -> ((edges[side].toFixed 6) for side in ["left", "top", "right", "bottom"]).join " "
  boxGranted = (edges) ->
    left = Math.round edges.left * page.width()
    top = Math.round edges.top * page.height()
    (new Point left, top).toString() + " " + (new Point Math.round(edges.right * page.width()) - left, Math.round(edges.bottom * page.height()) - top).toString()
  # a widget as it shows on the screen: its top left, top right and bottom left corners, rounded -- its place, its size
  # and its angle at once
  cornersOnScreen = (w) ->
    ((w.localPointToScreen corner).round() for corner in [w.topLeft(), w.topRight(), w.bottomLeft()])
  # what this test puts on the page, by name, as it stands among the page's children, back to front (a turned one
  # stands there in its island); one that does not stand there is left out
  a = b = c = nested = undefined
  backToFront = ->
    named = [[a, "A"], [b, "B"], [c, "C"], [nested, "W"]]
    names = page.children.map (child) -> (named.find ([w]) -> w? and child.isAncestorOf w)?[1] ? ""
    (names.filter (name) -> name isnt "").join " "
  @assertValuesEqual "the fixture: the page a stretchable panel in edit mode, empty, with nothing to undo or redo; the docked toolbar shows a cell holding a rectangle [the page's class, edit mode, its rectangles, the cell shows, the page can undo, the page can redo]",
    "StretchablePanelWdgt|true|0|true|false|false", [page.constructor.name, slides.isInEditMode(), rectanglesOn(page).length, (rectangleCell?.isVisible is true), page.canUndo(), page.canRedo()].join("|")

  # (1) THE MENU'S DELETE IS A STEP OF THE PAGE. A, blue, made at page point (260, 200), then B, red, at (380, 270),
  # over A's corner and in front of it: B's making is the page's newest step. Delete, from A's own menu, sends A to
  # the bin and makes the page the focus. Cmd+Z puts A back in its box, with its record, BEHIND B; a build that keeps
  # no step of the delete takes B's making back instead. Shift+Cmd+Z sends A to the bin again, Cmd+Z brings it back.
  a = yield from rectangleOnto.call @, page, (pagePoint 260, 200), blue
  b = yield from rectangleOnto.call @, page, (pagePoint 380, 270), red
  stateOf = (w) -> (boxOn page, w) + " / " + (inPlaces recordOf w)
  aBefore = stateOf a
  @assertValuesEqual "the premise of (1): A and B stand on the page, B over A's corner and in front, with nothing to redo [they overlap, back to front, the page can undo, can redo]",
    "true|A B|true|false", [(a.bounds.isIntersecting b.bounds), backToFront(), page.canUndo(), page.canRedo()].join("|")
  yield from chooseFromOwnMenuOf.call @, a, "Delete"
  @assertValuesEqual "(1) Delete, from A's own menu, sends A to the bin and leaves B; the page is the focus and what an undo acts on [A rests, back to front, the focus is the page, the undo subject is the page, the page can undo, can redo]",
    "true|B|true|true|true|false", [rests(a), backToFront(), (world.editorFocusWdgt is page), (world.undoSubject() is page), page.canUndo(), page.canRedo()].join("|")
  yield from undo()
  @assertValuesEqual "(1) Cmd+Z puts A back behind B, in the box and with the record it had; B never left [A rests, B rests, back to front, A's box and record, the page can redo]",
    "false|false|A B|" + aBefore + "|true", [rests(a), rests(b), backToFront(), stateOf(a), page.canRedo()].join("|")
  yield "waitForScreenshotReady"
  # image_0: the Slides window, its page in the selection ring (the page is the focus since the delete); on it A,
  # blue, put back by the undo UNDER the corner of B, red, as it stood before the delete.
  takeScreenshot_InputEvents_Macro "SystemTest_macroUndoPutsBackAWidgetAPersonDeleted_image_0"
  yield from redo()
  afterRedo = [rests(a), backToFront(), page.canRedo()].join "|"
  yield from undo()
  @assertValuesEqual "(1) Shift+Cmd+Z sends A to the bin again, with nothing more to redo, and Cmd+Z brings it back as it stood [after the redo: A rests, back to front, can redo; after the undo: back to front, A's box and record]",
    "true|B|false|A B|" + aBefore, [afterRedo, backToFront(), stateOf(a)].join("|")

  # (2) THE RECORD, NOT THE PIXELS: A deleted, the window made 200 wider and 160 taller by its grip, then Cmd+Z. A
  # comes back with the record it had, in the box the page grants from that record at its size now. Then, the page
  # resized BEFORE the gesture, B deleted and put back: its box and record as read before that delete, in front of A.
  recordBefore = inPlaces recordOf a
  widthBefore = a.width()
  pageWidthBefore = page.width()
  yield from chooseFromOwnMenuOf.call @, a, "Delete"
  restedBeforeTheResize = rests a
  @resizeWindowBy_InputEvents slides, new Point 200, 160
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the premise of (2): A rests in the bin and the page is 200 wider [it rested, it rests, wider by]",
    "true|true|200", [restedBeforeTheResize, rests(a), page.width() - pageWidthBefore].join("|")
  yield from undo()
  @assertValuesEqual "(2) Cmd+Z puts A back on the larger page with the record it had, to 6 places, behind B [on the page, its record, back to front]",
    "true|" + recordBefore + "|A B", [(a.parent is page), inPlaces(recordOf a), backToFront()].join("|")
  @assertValuesEqual "(2) its box is the one that record grants on the page as it is now, wider than the one it had [its box, wider]",
    (boxGranted recordOf a) + "|true", [(boxOn page, a), a.width() > widthBefore].join("|")
  bBefore = stateOf b
  yield from chooseFromOwnMenuOf.call @, b, "Delete"
  bRested = rests b
  yield from undo()
  @assertValuesEqual "(2) on the page so resized, B deleted comes back in front of A with the box and the record it had [it rested, back to front, its box and record]",
    "true|A B|" + bBefore, [bRested, backToFront(), stateOf(b)].join("|")

  # (3) A TURNED ONE COMES BACK TURNED: C, green, made at page point (760, 180) and turned 20 degrees by the call a
  # program turns one with, so it stands on the page in an island. Deleted by its own menu and put back, its corners
  # show on the screen where they showed, and it stands in front of A and B as before.
  c = yield from rectangleOnto.call @, page, (pagePoint 760, 180), green
  c.setRotationDegrees 20
  yield "waitNoInputsOngoing"
  cornersBefore = cornersOnScreen(c).join()
  orderBefore = backToFront()
  turnedOnTheScreen = (cornersOnScreen(c)[1].y - cornersOnScreen(c)[0].y) > 40
  yield from chooseFromOwnMenuOf.call @, c, "Delete"
  cRested = rests c
  yield from undo()
  @assertValuesEqual "(3) C, turned on the page, deleted and put back, shows its corners where they showed, in front of A and B [turned on the screen, it rested, it rests, back to front before, back to front, its corners]",
    "true|true|false|A B C|A B C|" + cornersBefore, [turnedOnTheScreen, cRested, rests(c), orderBefore, backToFront(), cornersOnScreen(c).join()].join("|")

  # (4) A WINDOW STANDING ON THE PAGE, closed three ways, each a step of the page that Cmd+Z takes back: Close from
  # the window's own menu; Delete from its content's menu, which closes the window in the content's place
  # (Widget.windowClosedInMyPlace); and its bar's close button, pressed with the DESKTOP the focus (the bare desktop
  # clicked first): the page takes the focus all the same, or Cmd+Z would act on the desktop.
  nested = world.openFrameWith (new RectangleWdgt (new Point 100, 80), (Color.create 240, 220, 150)), (new Point 240, 180), (new Point 1300, 100)
  yield "waitNoInputsOngoing"
  page.embed nested, at: pagePoint 60, 470
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  nestedBefore = boxOn page, nested
  @assertValuesEqual "the premise of (4): the window stands on the page, in front of all [on the page, back to front]",
    "true|A B C W", [(nested.parent is page), backToFront()].join("|")
  closings = []
  clickMenuItemOfWindow_InputEvents_Macro nested, "Close"
  park()
  yield "waitNoInputsOngoing"
  closings.push [rests(nested), (world.editorFocusWdgt is page)].join " "
  yield from undo()
  closings.push [backToFront(), (boxOn page, nested)].join " "
  yield from chooseFromOwnMenuOf.call @, nested.contents, "Delete"
  closings.push [rests(nested), (world.editorFocusWdgt is page)].join " "
  yield from undo()
  closings.push [backToFront(), (boxOn page, nested)].join " "
  @clickOnDesktopAt_InputEvents new Point 1500, 300
  yield "waitNoInputsOngoing"
  desktopWasTheFocus = world.editorFocusWdgt is world
  @closeWindow_InputEvents nested
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  closings.push [rests(nested), (world.editorFocusWdgt is page)].join " "
  yield from undo()
  closings.push [backToFront(), (boxOn page, nested)].join " "
  closed = "true true"
  putBack = "A B C W " + nestedBefore
  @assertValuesEqual "(4) the window on the page closed by its menu's Close, by its content's Delete and by its bar's button: each time it rests in the bin with the page the focus, and Cmd+Z puts it back in its box in front of all [for each: it rests and the focus is the page; then back to front and its box; the desktop was the focus before the button's press]",
    [closed, putBack, closed, putBack, closed, putBack, "true"].join("|"), closings.concat([desktopWasTheFocus]).join("|")
  yield "waitForScreenshotReady"
  # image_1: the larger Slides window, its page in the selection ring; on it A under B's corner, both grown with the
  # page; C, green, turned 20 degrees, to their right; and the small window holding a yellow rectangle at the page's
  # lower left, put back by the last undo.
  takeScreenshot_InputEvents_Macro "SystemTest_macroUndoPutsBackAWidgetAPersonDeleted_image_1"

  # (5) NO STEP WHERE NONE IS KEPT. A program's close of B records nothing: the page's step to redo, which a step
  # recorded would drop, is still there. A window standing on the DESKTOP, closed by its menu's Close, is no step of
  # the desktop, and the desktop does not become the focus. In a DOCUMENT's flow, which keeps no steps, a rectangle
  # deleted by its menu rests in the bin, there is nothing an undo acts on and Cmd+Z is left to the browser.
  couldRedo = page.canRedo()
  b.close()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(5) a program's close of B sends it to the bin and records no step: the page's step to redo stands [the page could redo, B rests, the page can redo]",
    "true|true|true", [couldRedo, rests(b), page.canRedo()].join("|")
  loose = world.openFrameWith (new RectangleWdgt), (new Point 260, 200), (new Point 1300, 600)
  yield "waitNoInputsOngoing"
  clickMenuItemOfWindow_InputEvents_Macro loose, "Close"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(5) a window standing on the desktop, closed by its menu, rests in the bin and is no step of the desktop, which is not the focus [it rests, the desktop can undo, the focus is the desktop]",
    "true|false|false", [rests(loose), world.canUndo(), (world.editorFocusWdgt is world)].join("|")
  docs = world.openFrameWith (new DocumentWdgt), (new Point 460, 480), (new Point 1300, 40)
  yield "waitNoInputsOngoing"
  @dragWidgetTo_InputEvents rectangleCell, @contentPointOf docs
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  [inFlow] = docs.collectAllChildrenBottomToTopSuchThat (w) -> w.constructor is RectangleWdgt
  stoodInTheFlow = inFlow? and docs.isAncestorOf inFlow
  yield from chooseFromOwnMenuOf.call @, inFlow, "Delete"
  @assertValuesEqual "(5) a rectangle deleted from a document's flow rests in the bin and is a step of nothing: nothing for an undo to act on, Cmd+Z left to the browser [it stood in the flow, it rests, an undo subject, the desktop can undo, Cmd+Z kept off the browser]",
    "true|true|false|false|false", [stoodInTheFlow, rests(inFlow), world.undoSubject()?, world.canUndo(), keptOffTheBrowser()].join("|")

  # (6) ON THE DESKTOP: D, made at (1700, 700) on the bare desktop, is deleted by its own menu: a step of the
  # desktop, which is then the focus. Cmd+Z puts it back in its box, and the delete is the desktop's step to redo. A
  # MENU STILL MID-GESTURE, the desktop's own, closed as the Close of its own menu closes it, is destroyed and is no
  # step: the step to redo, which a step recorded would drop, stands. D deleted again and then DESTROYED is a step no
  # more: the desktop has nothing to undo or to redo.
  yield from rectangleOnto.call @, world, (new Point 1700, 700), green
  [d] = world.children.filter (w) -> w.constructor is RectangleWdgt
  dBefore = boxOn world, d
  yield from chooseFromOwnMenuOf.call @, d, "Delete"
  @assertValuesEqual "(6) D, deleted from the desktop by its own menu, rests in the bin, a step of the desktop, which is the focus and what an undo acts on [it rests, the desktop can undo, the focus is the desktop, the undo subject is the desktop]",
    "true|true|true|true", [rests(d), world.canUndo(), (world.editorFocusWdgt is world), (world.undoSubject() is world)].join("|")
  yield from undo()
  @assertValuesEqual "(6) Cmd+Z puts D back on the desktop in its box, its delete the step to redo [it rests, on the desktop, its box, the desktop can redo]",
    "false|true|" + dBefore + "|true", [rests(d), (d.parent is world), (boxOn world, d), world.canRedo()].join("|")
  @clickOnDesktopAt_InputEvents (new Point 1500, 760), "right button"
  yield "waitNoInputsOngoing"
  desktopMenu = @getMostRecentlyOpenedMenu()
  midGesture = desktopMenu.isTransientPopUp()
  desktopMenu.closeAsAStep()
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(6) the desktop's menu, mid-gesture, closed as a person's close, is destroyed and is no step: the desktop's step to redo stands [mid-gesture, destroyed, the desktop can redo]",
    "true|true|true", [midGesture, desktopMenu.destroyed, world.canRedo()].join("|")
  yield from chooseFromOwnMenuOf.call @, d, "Delete"
  restedAgain = rests d
  d.fullDestroy()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(6) deleted again and destroyed, D is a step no more: the desktop has nothing to undo or redo [it rested, the desktop can undo, can redo]",
    "true|false|false", [restedAgain, world.canUndo(), world.canRedo()].join("|")

  # the world as the test found it: the person's tool given back; what rests in the bin and the windows, with all
  # they hold, destroyed
  world.user.holdDrawingChoice "tool", toolAsFound
  b.fullDestroy()
  inFlow.fullDestroy()
  loose.fullDestroy()
  slides.fullDestroy()
  docs.fullDestroy()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the world holds no window and no rectangle, and the bin none again [windows, rectangles on the desktop, widgets in the bin]",
    "0|0|0", [world.windows().length, (world.children.filter (w) -> w.constructor is RectangleWdgt).length, world.binContents().length].join("|")
`
};
