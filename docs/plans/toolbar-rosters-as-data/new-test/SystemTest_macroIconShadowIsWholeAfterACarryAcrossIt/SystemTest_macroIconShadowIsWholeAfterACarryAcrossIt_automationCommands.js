// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt.js); HOW macro tests work in general is
// documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt_automationCommands;

SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->

  # AN ICON'S SHADOW IS ONE PICTURE, WHICHEVER PART OF IT A REPAINT ASKS FOR. A world map and a USA map come out of
  # the Dashboards toolbar onto the desktop, where each casts a shadow. The USA map is carried across the world map
  # in steps, each awaited, so each step is one repaint of the part of the screen the carried map left; released
  # clear of the world map, the screen must be what a whole repaint paints.
  parkingSpot = new Point 1900, 860
  toolbar = new DashboardsToolbarWdgt
  toolbarWindow = world.openFrameHuggingPayload toolbar, (new Point 20, 10)
  yield "waitNoInputsOngoing"
  cellOf = (hoverWords) ->
    (cell for cell in toolbar.contents.childrenNotHandlesNorCarets() when cell.glassBoxItem?().toolTipMessage is hoverWords)[0]

  @dragWidgetTo_InputEvents (cellOf "world map"), (new Point 675, 440)
  yield "waitNoInputsOngoing"
  worldMap = (each for each in world.children when each instanceof SimpleWorldMapIconWdgt)[0]
  # the fixture: the steps below are places of the carried map over THIS place of the world map, where a mouse's
  # drag lands it (a finger's lands it five pixels to the left: its drag starts later), so the test stands it there
  worldMap.moveTo new Point 623, 378
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the fixture: the world map dragged out of the toolbar stands on the desktop [on the desktop, its place, its size]", "true | 623@378 | 240@125", (worldMap?.parent is world) + " | " + worldMap?.position() + " | " + worldMap?.extent()

  step_Macro "press the USA map creator, carry the USA map across the world map in five awaited steps, and let go clear of it",
    why: "the subject is the repaint each step of the carry leaves behind it, which only the carry's own moves make"
    events: ->
      @pressToCarry_InputEvents (cellOf "USA map")
      yield "waitNoInputsOngoing"
      for x in [300, 890, 900, 910, 1500]
        @syntheticEventsMouseMoveWhileDragging_InputEvents (new Point x, 440), 1
        yield "waitNoInputsOngoing"
      @syntheticEventsMouseUp_InputEvents()
      yield "waitNoInputsOngoing"
  usaMap = (each for each in world.children when each instanceof SimpleUSAMapIconWdgt)[0]
  @assertValuesEqual "the USA map, carried across the world map and released, stands on the desktop clear of it [on the desktop, clear of the world map]", "true | true", (usaMap?.parent is world) + " | " + (usaMap? and not usaMap.fullBounds().isIntersecting worldMap.fullBounds())

  @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  yield "waitNoInputsOngoing"
  yield "waitForScreenshotReady"
  # image_1: the Dashboards toolbar, the world map and, to its right, the USA map, each over its shadow
  takeScreenshot_InputEvents_Macro "SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt_image_1"
  # the screen as the repaints of the carry left it is the screen a whole repaint paints
  world.automator.player.assertPaintTruthfulAfterFullRepaint()

  # put away what the test made
  worldMap.fullDestroy()
  usaMap.fullDestroy()
  toolbarWindow.fullDestroy()
  yield "waitNoInputsOngoing"`
};
