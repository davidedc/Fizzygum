// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection.js); HOW macro tests work in general is
// documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection_automationCommands;

SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # SHIFT AND A MOVEMENT KEY EXTEND A SELECTION STANDING IN A TEXT WITH NO CARET. A drag on a text that takes no
  # typing (content in view mode) leaves a selection standing in it with no caret, the text the editor focus
  # (ActivePointerWdgt.textWithStandingSelection). A key then goes to the focus (WorldWdgt.pressKey), and the text
  # takes Shift with a key the caret reads as a movement (StringWdgt.processKeyDown, through CaretWdgt.verbFor): its
  # moving end goes where a caret's move of that verb lands from it (CaretWdgt.slotAMoveLandsOn), the end the drag
  # began at stays, and the selection may cross it. No caret appears, a copy takes what is selected then, and any
  # other key is not the text's: a key with no Shift, typing, a chord of the other keyboard family. With no
  # selection standing the text takes no key at all, and with a caret in it the keys are the caret's as before.
  #   The expected slots are derived here from the paragraph's own wording, and from where it wraps (a premise).
  key = (k) => @syntheticEventsShortcutsAndSpecialKeys_InputEvents k
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  # would the browser's own default be kept off a key, asked as the bridge asks the world of a keydown
  # (WorldWdgt.keyIsACommand); the chord as the key verb takes it ("Shift+ArrowRight", "Shift+Alt+ArrowRight")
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
  # the clipboard funnel as the browser's copy listener calls it, on a stand-in for the browser's event: whether
  # it claimed the event, and what it wrote to the clipboard
  whatACopyTakes = =>
    claimed = false
    written = []
    browserEvent =
      clipboardData:
        setData: (type, data) -> written.push data
      preventDefault: -> claimed = true
    CopyInputEvent.fromBrowserEvent browserEvent, true, @stepTimeNow()
    [claimed, written.join "+"].join "|"
  wording = "Second paragraph: words to select among, and enough of them to wrap onto a second line."
  # the selection from the slot where the drag began to the slot of its moving end: the two marks as the text
  # holds them, then the text between them
  selected = (from, to) -> [from, to, (wording.slice (Math.min from, to), (Math.max from, to))].join "|"

  # FIXTURE: a Docs Maker D, 420 x 420 at (200, 100), holding three paragraphs after its own; the second is P.
  docs = world.openFrameWith (new DocumentWdgt), (new Point 420, 420), (new Point 200, 100)
  docs.contents.addNormalParagraph "First paragraph: a line of words above."
  docs.contents.addNormalParagraph wording
  docs.contents.addNormalParagraph "Third paragraph: a line of words below."
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  vp = docs.contents
  page = vp.contents
  paragraph = (c for c in page.children when c instanceof StringWdgt and c.text is wording)[0]
  marks = -> [paragraph.startMark, paragraph.endMark, paragraph.selection()].join "|"
  @clickOnControl_InputEvents docs.editButton
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  # where P wraps: its second line's first slot, and the slot its first line ends at (its break's own slot)
  secondLine = paragraph.wrappedLineSlots[1]
  firstLineEnd = secondLine - 1
  @assertValuesEqual "the fixture: D in view mode, P an item of its page that takes no typing and selects when dragged; P lays out as two lines, breaking at the space after '" + (wording.slice secondLine - 9, secondLine - 1) + "', the second line the shorter",
    "false,true,false,true,2,true,true", [docs.isInEditMode(), paragraph.parent is page, paragraph.isTextEntryField(), paragraph.selectsWhenDragged(), paragraph.wrappedLines.length, (wording.charAt firstLineEnd) is " ", wording.length - secondLine < firstLineEnd].join()
  docsAt = (@screenTopLeftOf docs).toString()
  scrollAsFound = vp.getScrollY()

  # (1) THE PREMISE: a drag from slot 3 to slot 16 of P leaves a selection standing with no caret, P the focus
  [from, to] = [(@textSlotScreenPoint paragraph, 3), (@textSlotScreenPoint paragraph, 16)]
  step_Macro "a drag from slot 3 to slot 16 of P, in view mode",
    why: "it leaves a selection standing in a text with no caret, which only a stroke that travels makes"
    events: ->
      @pressMustLandOn paragraph
      @syntheticEventsMouseMovePressDragRelease_InputEvents from, to
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(1) the drag leaves 'ond paragraph' selected in P with no caret, P the editor focus and the text the hand remembers [the marks and the selection, a caret, the focus, the hand's text]",
    [(selected 3, 16), false, true, true].join(), [marks(), world.caret?, world.editorFocusWdgt is paragraph, world.hand.textWithStandingSelection is paragraph].join()
  @assertValuesEqual "(1) Shift with a movement key is a command then, on a Mac's keyboard: the arrows, Home and End, Option+arrow, Cmd+arrow [Shift+Right, Shift+Left, Shift+Up, Shift+Down, Shift+Home, Shift+End, Shift+Option+Right, Shift+Option+Left, Shift+Cmd+Right, Shift+Cmd+Down]",
    "true,true,true,true,true,true,true,true,true,true", (aCommand c for c in ["Shift+ArrowRight", "Shift+ArrowLeft", "Shift+ArrowUp", "Shift+ArrowDown", "Shift+Home", "Shift+End", "Shift+Alt+ArrowRight", "Shift+Alt+ArrowLeft", "Shift+Meta+ArrowRight", "Shift+Meta+ArrowDown"]).join()
  @assertValuesEqual "(1) and no other key is: a movement key with no Shift, typing, Backspace, Enter, a PC's chord, Cmd+A [Right, Home, Option+Right, Shift+A, Shift+Backspace, Shift+Enter, Shift+Ctrl+Right, Shift+Ctrl+End, Shift+Cmd+A]",
    "false,false,false,false,false,false,false,false,false", (aCommand c for c in ["ArrowRight", "Home", "Alt+ArrowRight", "Shift+A", "Shift+Backspace", "Shift+Enter", "Shift+Ctrl+ArrowRight", "Shift+Ctrl+End", "Shift+Meta+a"]).join()

  # (2) Shift+Right and Shift+Left move the end the drag left, a character a key; the end it began at stays, and
  #     the selection crosses it
  yield from press.call @, "Shift+ArrowRight", "Shift+ArrowRight"
  @assertValuesEqual "(2) Shift+Right twice extends the selection by two characters, from the end the drag left", (selected 3, 18), marks()
  @repeatSpecialKey_InputEvents "Shift+ArrowLeft", 17
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(2) Shift+Left seventeen times takes the moving end back past the end the drag began at, which stays: 'ec' is selected, from slot 3 back to slot 1", (selected 3, 1), marks()

  # (3) by a word, as a Mac's Option+arrow moves a caret: right to a word's end, left to a word's start
  yield from press.call @, "Shift+Alt+ArrowRight"
  @assertValuesEqual "(3) Shift+Option+Right takes the moving end to the end of 'Second'", (selected 3, 6), marks()
  yield from press.call @, "Shift+Alt+ArrowRight"
  @assertValuesEqual "(3) and again to the end of 'paragraph'", (selected 3, (wording.indexOf ":")), marks()
  yield from press.call @, "Shift+Alt+ArrowLeft"
  @assertValuesEqual "(3) Shift+Option+Left takes it back to the start of 'paragraph'", (selected 3, (wording.indexOf "paragraph")), marks()

  # (4) by a line: End, Down (the second line is the shorter, so under the first line's end stands its own end),
  #     Home, Up
  yield from press.call @, "Shift+End"
  @assertValuesEqual "(4) Shift+End takes the moving end to the end of P's first line", (selected 3, firstLineEnd), marks()
  yield from press.call @, "Shift+ArrowDown"
  @assertValuesEqual "(4) Shift+Down takes it to the line below, under where it stood: the end of the shorter second line, the text's end; no caret, nothing scrolled, the window where it was",
    [(selected 3, wording.length), false, scrollAsFound, docsAt].join(), [marks(), world.caret?, vp.getScrollY(), (@screenTopLeftOf docs).toString()].join()
  takeScreenshot_InputEvents_Macro "SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection_image_0"
  @assertValuesEqual "(4) a copy takes the selection as the keys left it", "true|" + (wording.slice 3), whatACopyTakes()
  yield from press.call @, "Shift+Home"
  @assertValuesEqual "(4) Shift+Home takes the moving end to the start of the second line", (selected 3, secondLine), marks()
  yield from press.call @, "Shift+ArrowUp"
  @assertValuesEqual "(4) Shift+Up takes it to the line above, under where it stood: the start of the first line, the text's start, past the end the drag began at", (selected 3, 0), marks()

  # (5) to the text's ends, as a Mac's Cmd+Down and Cmd+Up move a caret; and Cmd+Right to the line's end
  yield from press.call @, "Shift+Meta+ArrowDown"
  @assertValuesEqual "(5) Shift+Cmd+Down takes the moving end to the text's end", (selected 3, wording.length), marks()
  yield from press.call @, "Shift+Meta+ArrowUp"
  @assertValuesEqual "(5) Shift+Cmd+Up takes it to the text's start", (selected 3, 0), marks()
  yield from press.call @, "Shift+Meta+ArrowRight"
  @assertValuesEqual "(5) Shift+Cmd+Right takes it to the end of the first line", (selected 3, firstLineEnd), marks()

  # (6) a key that is not the selection's changes nothing: a movement key with no Shift, typing, Backspace, Cmd+A
  yield from press.call @, "ArrowLeft", "Home", "Alt+ArrowLeft", "Backspace", "Meta+a"
  @syntheticEventsStringKeys_InputEvents "xY"
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(6) a movement key with no Shift, Backspace, Cmd+A and typing change nothing: the selection, the text, no caret", [(selected 3, firstLineEnd), wording, false].join("|"), [marks(), paragraph.text, world.caret?].join("|")

  # (7) on a PC's keyboard the chords are a PC's: Ctrl+Right to the next word's start, Ctrl+End to the text's end;
  #     Alt+Left is Left; a Mac's Cmd chord is nothing
  world.user.keyboardFamily = "pc"
  @assertValuesEqual "(7) on a PC's keyboard Shift+Ctrl+Right and Shift+Ctrl+End are commands, and a Mac's Shift+Cmd+Down is none", "true,true,false", (aCommand c for c in ["Shift+Ctrl+ArrowRight", "Shift+Ctrl+End", "Shift+Meta+ArrowDown"]).join()
  yield from press.call @, "Shift+Home", "Shift+Ctrl+ArrowRight"
  @assertValuesEqual "(7) pc: from the first line's start Shift+Ctrl+Right takes the moving end to the start of the next word, 'paragraph'", (selected 3, (wording.indexOf "paragraph")), marks()
  yield from press.call @, "Shift+Ctrl+End", "Shift+Alt+ArrowLeft", "Shift+Meta+ArrowUp"
  @assertValuesEqual "(7) pc: Shift+Ctrl+End takes it to the text's end, Shift+Alt+Left one character back, and Shift+Cmd+Up nowhere", (selected 3, wording.length - 1), marks()
  world.user.keyboardFamily = "mac"

  # (8) a click on P ends the selection. P is still the focus, and the text the hand names until a press elsewhere;
  #     holding no selection it takes no key: none is a command, none selects
  @clickOnTextSlot_InputEvents paragraph, 30
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "(8) a click on P ends the selection; P is the focus, with no caret, the text the hand still names until a press elsewhere, and Shift+Right is no command [the marks and the selection, the focus, a caret, the hand's text, Shift+Right a command, Shift+End a command]",
    ["||", true, false, true, false, false].join(), [marks(), world.editorFocusWdgt is paragraph, world.caret?, world.hand.textWithStandingSelection is paragraph, (aCommand "Shift+ArrowRight"), (aCommand "Shift+End")].join()
  yield from press.call @, "Shift+ArrowRight", "Shift+End", "Shift+Alt+ArrowLeft"
  @assertValuesEqual "(8) and the keys select nothing there", "||", marks()

  # (9) with a caret in P the keys are the caret's, as they were: Shift+Right extends from the caret
  @clickOnControl_InputEvents docs.editButton
  yield "waitNoInputsOngoing"
  @clickOnTextSlot_InputEvents paragraph, 5
  yield "waitNoInputsOngoing"
  yield from press.call @, "Shift+ArrowRight", "Shift+ArrowRight"
  @assertValuesEqual "(9) in edit mode, a caret at slot 5 of P: Shift+Right twice selects two characters from it, the caret at the moving end [the marks and the selection, the caret's text and slot]",
    [(selected 5, 7), true, 7].join(), [marks(), world.caret?.target is paragraph, world.caret?.slot].join()

  @assertValuesEqual "no step opened the error console", false, world.errorConsole?.parent?
  world.stopEditing()
  docs.fullDestroy()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the world holds no window again", 0, world.windows().length`
};
