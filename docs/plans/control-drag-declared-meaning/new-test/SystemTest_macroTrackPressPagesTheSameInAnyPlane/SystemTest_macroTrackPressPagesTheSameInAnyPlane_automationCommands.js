// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroTrackPressPagesTheSameInAnyPlane.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroTrackPressPagesTheSameInAnyPlane_automationCommands;

SystemTest_macroTrackPressPagesTheSameInAnyPlane_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # A PRESS ON A SCROLL BAR'S TRACK PAGES ITS DOCUMENT TO THE SAME PLACE, WHATEVER PLANE THE BAR STANDS IN.
  # The press asks the hand to drag the button as if the pointer had taken hold of it by its centre
  # (SliderWdgt.pressBegan, ActivePointerWdgt.nonFloatDragWdgtFarAwayToHere), handing on the press point it was
  # itself handed, which is in the bar's plane: the hand measures the drag from that point as it is. So the same
  # press on the same document pages it to the same place in every plane. Two pairs of the same document, one of
  # each pair where its plane is the screen's: upright and turned on an island (a rotation); inside a document at
  # rest and inside one that is scrolled (a translation).
  loremText = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer rhoncus pharetra nulla, vel maximus lectus posuere a. Phasellus finibus blandit ex vitae varius. Vestibulum blandit velit elementum, ornare ipsum sollicitudin, blandit nunc. Mauris a sapien nibh. Nulla nec bibendum quam, eu condimentum nisl. Cras consequat efficitur nisi sed ornare. Pellentesque vitae urna vitae libero malesuada pharetra.\\n\\nPellentesque commodo, nulla mattis vulputate porttitor, elit augue vestibulum est, nec congue ex dui a velit. Nullam lectus leo, lobortis eget erat ac, lobortis dignissim magna. Morbi ac odio in purus blandit dignissim. Maecenas at sagittis odio. Suspendisse tempus mattis erat id euismod. Duis semper mauris nec odio sagittis vulputate. Praesent varius ac erat id fringilla. Suspendisse porta sollicitudin bibendum. Pellentesque imperdiet at eros nec euismod. Etiam ac mattis odio, ac finibus nisi."
  documentIn = (holder) ->
    doc = new DocumentViewportWdgt
    doc.setExtent new Point 300, 240
    holder.add doc
    doc.addNormalParagraph loremText  for i in [1..8]
    doc
  # a document holding one: a short line, the inner document, then enough text to scroll by
  documentHoldingOneAt = (position) ->
    outer = new DocumentViewportWdgt
    world.add outer
    outer.moveTo position
    outer.setExtent new Point 420, 420
    outer.addNormalParagraph "A document inside a document."
    inner = documentIn outer
    outer.addNormalParagraph loremText  for i in [1..4]
    [outer, inner]
  upright = documentIn world
  upright.moveTo new Point 40, 60
  turned = documentIn world
  turned.moveTo new Point 470, 130
  turned.setRotationDegrees 30
  [outerAtRest, innerAtRest] = documentHoldingOneAt new Point 900, 60
  [outerScrolled, innerScrolled] = documentHoldingOneAt new Point 1380, 60
  yield "waitNoInputsOngoing"
  # one outer document scrolled: its inner one's plane is the screen's moved by that scroll
  outerScrolled.setScrollY 40
  yield "waitNoInputsOngoing"
  @assertValuesEqual "premise: the turned document stands on an island", true, (turned.parent instanceof TransformFrameWdgt)
  @assertValuesEqual "premise: one outer document is at rest and the other scrolled", "0,40", [outerAtRest.getScrollY(), outerScrolled.getScrollY()].join ","
  @assertValuesEqual "premise: no document is paged before its press", "0,0,0,0", [upright.getScrollY(), turned.getScrollY(), innerAtRest.getScrollY(), innerScrolled.getScrollY()].join ","
  @assertValuesEqual "premise: the documents of each pair scroll over the same range", "true,true", [upright.vBar.rangeSize() is turned.vBar.rangeSize(), innerAtRest.vBar.rangeSize() is innerScrolled.vBar.rangeSize()].join ","
  for doc in [upright, turned, innerAtRest, innerScrolled]
    step_Macro "press a document's scroll bar on its track, 60% along",
      why: "the subject is the track press itself: a press on a scroll bar's track pages the bar, its button non-float-dragged to the press point by the hand (SliderWdgt.pressBegan), and no public method does that"
      events: ->
        @clickOnSliderTrackAtFraction_InputEvents doc.vBar, [0.5, 0.6]
  @assertValuesEqual "the upright press paged its document", true, (upright.getScrollY() > 0)
  # a turned bar's press point falls between two pixels of its track, so the two may differ by one pixel of track:
  # a hundredth of the range is two of them here, where a press measured in another plane differs by many
  @assertValuesEqual "the turned document is paged to where the upright one is (within a hundredth of its range)", true, (Math.abs(turned.getScrollY() - upright.getScrollY()) <= upright.vBar.rangeSize() / 100)
  @assertValuesEqual "the press inside the document at rest paged its inner document", true, (innerAtRest.getScrollY() > 0)
  @assertValuesEqual "the inner document of the scrolled one is paged exactly where the other is", innerAtRest.getScrollY(), innerScrolled.getScrollY()
  @assertValuesEqual "the presses left the outer documents where they were", "0,40", [outerAtRest.getScrollY(), outerScrolled.getScrollY()].join ","
  # image_1: the four documents, each paged to the place its press named
  takeScreenshot_InputEvents_Macro "SystemTest_macroTrackPressPagesTheSameInAnyPlane_image_1"`
};
