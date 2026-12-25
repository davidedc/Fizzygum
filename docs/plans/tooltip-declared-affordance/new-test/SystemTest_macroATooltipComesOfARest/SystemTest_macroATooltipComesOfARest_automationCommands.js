// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroATooltipComesOfARest.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroATooltipComesOfARest_automationCommands;

SystemTest_macroATooltipComesOfARest_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # A TOOLTIP COMES OF A REST. A widget's toolTipMessage is a declaration, and nothing calls its tooltip up or takes
  # it down: the hand keeps the pointer's stay on the widget it is over (ActivePointerWdgt._declareToolTip) and
  # declares the tip once the pointer has stood still on it for the tip's delay, while it is free (no button held,
  # nothing carried) and no press has spent the stay; the world shows what is declared, one tip, made, placed by its widget
  # and destroyed by its reconciler (WorldWdgt.reconcileToolTip), an overlay no pointer lands on. Each rule is met
  # here once, read as values; one picture shows the tip standing over a window raised after it came.
  #   A FINGER is shown none of it: it walks nowhere before it presses (a buttonless move emits nothing), its stroke
  # is a press, and once it lifts nothing is under it. So every expected value is derived from whether the pointer
  # that came can rest (ActivePointerWdgt.pointerCanRest), never from which pointer drives the run.
  bareDesktop = new Point 900, 600
  besideTheCarrier = new Point 250, 240
  firstWords = "what a rest shows"
  newWords = "its new words"
  othersWords = "what another shows"

  # THE FIXTURE, built by a program (no menu builds a rectangle that carries a tooltip): a window, added first so
  # that it stands UNDER what follows, and placed so that the first carrier, once a program has moved it (3), lies
  # over the window's left edge; two rectangles that each carry a tooltip, the second placed so that its top edge is
  # the moved first one's bottom edge (the pointer then walks straight from one onto the other, over no bare desktop
  # between them: claim 7); one that carries none, to be carried
  win = new FrameWdgt()
  world.add win
  win.setExtent new Point 220, 140
  win.moveTo new Point 430, 150
  carrier = new RectangleWdgt (new Point 120, 60), (Color.create 120, 160, 200)
  carrier.toolTipMessage = firstWords
  carrier.moveTo new Point 300, 200
  world.add carrier
  other = new RectangleWdgt (new Point 120, 60), (Color.create 200, 160, 120)
  other.toolTipMessage = othersWords
  other.moveTo new Point 300, 270
  world.add other
  plain = new RectangleWdgt (new Point 120, 60), (Color.create 160, 200, 120)
  plain.moveTo new Point 300, 420
  world.add plain
  yield "waitNoInputsOngoing"

  nameOf = (aWdgt) -> if aWdgt is carrier then "carrier" else if aWdgt is other then "other" else "neither"
  # THE TIP ON THE DESKTOP, read off the desktop as a person sees it and from no slot of the mechanism: the tips
  # standing on it, and the first of them (there is never a second: claim 2 counts them)
  tipsOnTheDesktop = -> (world.children.filter (each) -> each instanceof ToolTipWdgt).length
  theTip = -> (world.children.filter (each) -> each instanceof ToolTipWdgt)[0]
  # THE TIP SHOWING, as values: whose it is and its words, or "none"
  shown = ->
    tip = theTip()
    if tip? then [(nameOf tip.widgetInvokingThis), tip.contents].join(": ") else "none"
  # HOW THE TIP STANDS: its bottom left measured from its widget's top right on the screen (8 to the left of the
  # corner, its bottom on the widget's top: ToolTipWdgt._placeByMyRaiser), whether it is an overlay
  # (Widget.isEphemeral), and whether a pointer at its centre lands on something that is not the tip
  standing = ->
    tip = theTip()
    return "none"  unless tip?
    fromCorner = tip.bottomLeft().subtract tip.widgetInvokingThis.topRight()
    under = world.hand.topWdgtUnderPointer tip.center()
    [fromCorner.x, fromCorner.y, tip.isEphemeral(), (under.rootForFocus() isnt tip)].join ","

  # THE POINTER COMES, by a gesture both pointers make: a click on the bare desktop
  @clickOnDesktopAt_InputEvents bareDesktop
  yield "waitNoInputsOngoing"
  canRest = world.hand.pointerCanRest()
  aRestShows = (whose, words) -> if canRest then [whose, words].join(": ") else "none"
  @assertValuesEqual "the premise: nothing shows a tooltip before the pointer walks anywhere, and the window stands under the widgets added after it [the tip showing, the window atop the furniture]",
    "none|false", [shown(), win.isInForeground()].join("|")

  # (1) NO REST, NO TIP: the pointer walks onto the carrier and keeps moving about within it for longer than the
  # tip's delay, a quarter of a second at each place; then time passes with no event in it
  tipsDelay = WorldWdgt.preferencesAndSettings.toolTipDelayMs
  beforeTheWalkOn = @stepTimeNow()
  @syntheticEventsMouseMove_InputEvents carrier, "no button", 100
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(1) a pointer that has just come onto a widget carrying a tooltip is shown none [the pointer rests on the widget, the tip showing]",
    [canRest, "none"].join("|"), [world.hand.restsOn(carrier), shown()].join("|")
  for aside in [(new Point 10, 5), (new Point -10, 5), (new Point 10, -5)]
    yield 250
    @syntheticEventsMouseMove_InputEvents (carrier.center().add aside), "no button", 100
    yield "waitNoInputsOngoing"
  @assertValuesEqual "... and none while it keeps moving about within the widget, though it has been on it for longer than the tip's delay: the wait runs from its last move [the tip showing | the event time since before it walked on is past the delay and that walk's own tenth of a second]",
    "none|true", [shown(), (@stepTimeNow() - beforeTheWalkOn >= tipsDelay + 100)].join("|")
  yield 600
  @assertValuesEqual "... nor of time alone while a test plays, where an event decides [the tip showing]",
    "none", shown()

  # (2) THE REST: the pointer stays where it is for the tip's delay
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  firstTip = theTip()
  @assertValuesEqual "(2) once the pointer has stayed for the tip's delay its widget's tooltip shows, where a pointer of its kind rests [the tip showing]",
    (aRestShows "carrier", firstWords), shown()
  @assertValuesEqual "... standing by its widget's top right corner, an overlay no pointer lands on, and the only tip on the desktop [from the corner: x, y; an overlay; a pointer at its centre lands elsewhere | the tips on the desktop]",
    (if canRest then "-8,0,true,true|1" else "none|0"), [standing(), tipsOnTheDesktop()].join("|")
  @syntheticEventsMouseMove_InputEvents (carrier.center().add new Point -10, -5), "no button", 100
  yield "waitNoInputsOngoing"
  @assertValuesEqual "... and a stay that has rested keeps its tip while the pointer moves within the widget [the tip showing | it is the same tip]",
    [(aRestShows "carrier", firstWords), true].join("|"), [shown(), (theTip() is firstTip)].join("|")

  # (3) THE TIP FOLLOWS ITS WIDGET: the carrier moved by a program, the pointer still over it
  placeBefore = firstTip?.topLeft()
  carrier.moveTo carrier.topLeft().add new Point 20, 10
  yield "waitNoInputsOngoing"
  travelled = if firstTip? and theTip() is firstTip then firstTip.topLeft().subtract placeBefore else undefined
  @assertValuesEqual "(3) the same tip follows its widget where a program moves it [the tip showing | how it stands | how far the tip travelled]",
    (if canRest then [(aRestShows "carrier", firstWords), "-8,0,true,true", "20,10"].join("|") else "none|none|none"),
    [shown(), standing(), (if travelled? then [travelled.x, travelled.y].join(",") else "none")].join("|")

  # (4) A WINDOW RAISED STAYS UNDER THE TIP: the window, under the widgets added after it, raised by a program
  win.bringToForeground()
  yield "waitNoInputsOngoing"
  tipOverTheWindow = if theTip()? then (world.children.indexOf(theTip()) > world.children.indexOf(win)) else "none"
  @assertValuesEqual "(4) a window raised while a tip shows comes atop the furniture and stays under the tip [the window atop the furniture | the tip over the window | the tip showing]",
    ["true", (if canRest then "true" else "none"), (aRestShows "carrier", firstWords)].join("|"), [win.isInForeground(), tipOverTheWindow, shown()].join("|")
  yield "waitForScreenshotReady"
  # image_1: the window, raised, covering the right edge of the carrier it stood under, and the carrier's tooltip
  # standing over the window (a mouse; under a finger the same scene with no tooltip); the two other rectangles
  # below the carrier
  takeScreenshot_InputEvents_Macro "SystemTest_macroATooltipComesOfARest_image_1"

  # (5) THE WORDS ARE READ AS THE TIP IS DECLARED: the carrier's message changed by a program
  carrier.toolTipMessage = newWords
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(5) a widget that changes its words while its tip shows shows the new words, in one tip [the tip showing | the tips on the desktop]",
    [(aRestShows "carrier", newWords), (if canRest then 1 else 0)].join("|"), [shown(), tipsOnTheDesktop()].join("|")

  # (6) A PRESS SPENDS THE STAY: a click on the carrier, and a rest after it; then the pointer leaves and returns
  @moveToAndClick_InputEvents carrier
  yield "waitNoInputsOngoing"
  afterTheClick = shown()
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(6) a click on the widget takes its tooltip down, and none comes back while the pointer stays there, however long [after the click | after a rest there]",
    "none|none", [afterTheClick, shown()].join("|")
  @syntheticEventsMouseMove_InputEvents bareDesktop, "no button", 100
  yield "waitNoInputsOngoing"
  @syntheticEventsMouseMove_InputEvents carrier, "no button", 100
  yield "waitNoInputsOngoing"
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "... until the pointer has left the widget and come back, a new stay [the tip showing]",
    (aRestShows "carrier", newWords), shown()
  # ... and a press spends the stay whatever ends it: the browser takes the stroke away (a cancel), so no release comes
  step_Macro "press the carrier and have the stroke taken away",
    why: "the subject is what a press leaves of the tooltip when no release ends it: only a press and a cancel have that"
    events: ->
      @moveToAndMouseDown_InputEvents carrier
      yield "waitNoInputsOngoing"
      @syntheticEventsPointerCancel_InputEvents()
      yield "waitNoInputsOngoing"
  afterTheCancel = shown()
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "... and a press whose stroke is taken away, with no release, has spent the stay all the same [after the cancel | after a rest there]",
    "none|none", [afterTheCancel, shown()].join("|")

  # (7) ANOTHER WIDGET IS ANOTHER STAY, in both of the ways a stay could be carried over. The pointer stands on the
  # carrier with its stay SPENT (the cancelled press) and walks straight onto the other carrier, whose top edge is
  # the carrier's bottom edge: the stay there is new, so a rest shows the other's tip
  @assertValuesEqual "the premise of (7): the other carrier's top edge is the first one's bottom edge, so a walk between them crosses no bare desktop [the first's bottom, the other's top]",
    "270|270", [carrier.bottom(), other.top()].join("|")
  @syntheticEventsMouseMove_InputEvents other, "no button", 100
  yield "waitNoInputsOngoing"
  onArrival = shown()
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(7) a pointer walking straight from a widget it had spent its stay on onto another that carries a tooltip starts a new stay there: none on arrival, and that widget's tip once it has stayed [on arrival | after a rest there]",
    ["none", (aRestShows "other", othersWords)].join("|"), [onArrival, shown()].join("|")
  # ... and it walks straight back while the other's tip shows: the wait starts again, the long stay there counts for
  # nothing here
  @syntheticEventsMouseMove_InputEvents carrier, "no button", 100
  yield "waitNoInputsOngoing"
  onTheWayBack = shown()
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "... and walking straight back while that tip shows, it is shown none until it has stayed on the first one again [on arrival | after a rest there]",
    ["none", (aRestShows "carrier", newWords)].join("|"), [onTheWayBack, shown()].join("|")

  # (8) NO TIP WHILE A BUTTON IS HELD: a press on the bare desktop beside the carrier, a slide onto the carrier with
  # the button held, and the press held still there for the tip's delay; then the release, and a rest
  step_Macro "press beside the carrier, slide onto it with the button held, stay, and let go",
    why: "the subject is what a pointer is shown while its button is held, and after its release: only a press, its moves and its release have that"
    events: ->
      @moveToAndMouseDown_InputEvents besideTheCarrier
      yield "waitNoInputsOngoing"
      @syntheticEventsMouseMove_InputEvents carrier, "left button", 100
      yield "waitNoInputsOngoing"
      @restPointer_InputEvents()
      yield "waitNoInputsOngoing"
      @assertValuesEqual "(8) a pointer that slid onto the widget with its button held and stays there is shown none [a button is held, the pointer is over the widget | the tip showing]",
        "true,true|none", [[world.hand.mouseButton?, world.hand.mouseOverList.has(carrier)].join(","), shown()].join("|")
      @syntheticEventsMouseUp_InputEvents()
      yield "waitNoInputsOngoing"
  afterTheRelease = shown()
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "... and none after its release there, which spends the stay as a press does [after the release | after a rest there]",
    "none|none", [afterTheRelease, shown()].join("|")

  # (9) NO TIP WHILE THE HAND CARRIES: the plain rectangle put on the hand by a program (as a creator's click puts
  # what it makes), walked over the carrier with no button held, and held there for the tip's delay; then dropped
  # on the bare desktop
  @syntheticEventsMouseMove_InputEvents bareDesktop, "no button", 100
  yield "waitNoInputsOngoing"
  plain.pickUp()
  @syntheticEventsMouseMove_InputEvents carrier, "no button", 100
  yield "waitNoInputsOngoing"
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(9) a pointer carrying a widget over the carrier and staying there is shown none [the hand carries, no button is held, the pointer is over the carrier | the tip showing]",
    [["true", "true", canRest].join(","), "none"].join("|"), [[world.hand.isThisPointerFloatDraggingSomething(), !world.hand.mouseButton?, world.hand.mouseOverList.has(carrier)].join(","), shown()].join("|")
  @dropCarriedWidgetAt_InputEvents bareDesktop, 100
  yield "waitNoInputsOngoing"

  # (10) THE TIP GOES WITH ITS WIDGET: the pointer back on the carrier and rested, then the carrier destroyed
  @syntheticEventsMouseMove_InputEvents carrier, "no button", 100
  yield "waitNoInputsOngoing"
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
  beforeItGoes = shown()
  carrier.fullDestroy()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(10) a tooltip goes with the widget it is the tip of [before the widget goes | after | the tips on the desktop]",
    [(aRestShows "carrier", newWords), "none", 0].join("|"), [beforeItGoes, shown(), tipsOnTheDesktop()].join("|")

  # the world as the test found it: what it built destroyed, nothing selected
  other.fullDestroy()
  plain.fullDestroy()
  win.fullDestroy()
  @clickOnDesktopAt_InputEvents bareDesktop
  yield "waitNoInputsOngoing"
  @assertValuesEqual "nothing the test built stands on the desktop, and no tooltip [the tips on the desktop, the tip showing]", "0|none", [tipsOnTheDesktop(), shown()].join("|")
`
};
