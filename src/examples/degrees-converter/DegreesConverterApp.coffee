# DegreesConverterApp -- the Examples folder's "°C ↔ °F converter" (a patch-
# programming window wiring two sliders/calc nodes into a live converter). One of the
# per-app WindowedApp subclasses (Phase 6 step 6c.3): it declares
# that it opens ONE window and builds its window inline in buildWindow; its launcher
# caption lives in AppCatalog, keyed by class name, and it has NO icon there (its art
# is in the lazy examples-icons part, passed in by ExamplesFolderWindowWdgt -- the one
# override in the system). The base owns the launcher/opener + bring-up-or-create
# launch logic. The window body was lifted verbatim from MenusHelper's
# createDegreesConverterWindowOrBringItUpIfAlreadyCreated (minus the final registration
# of the window, which the base's launch does).

class DegreesConverterApp extends WindowedApp

  requiredParts: ["authoring"]

  opensOneWindow: true

  #: launching

  buildWindow: ->
    xCorrection = 32
    yCorrection = 50
    patchProgrammingWdgt = new PatchProgrammingWdgt

    container = patchProgrammingWdgt.contents.contents
    container._applyExtent new Point 584,552

    # Build this orphan window tree settle-free: `container` is part of the not-yet-attached
    # patchProgrammingWdgt, so add the body widgets via the non-settling _addNoSettle core (orphan
    # construction). Under orphan-settledness a public container.add() would settle MID-construction
    # on the half-built tree and crash; the single `world.add wm` below settles the whole tree once.

    slider1 = new SliderWdgt 1, 100, 50, 10, smallestValueIsAtBottomEnd: true
    slider1._applyBounds (container.position().add new Point 43+xCorrection, 195+yCorrection), new Point 20, 100
    container._addNoSettle slider1

    slider2 = new SliderWdgt 1, 100, 50, 10, smallestValueIsAtBottomEnd: true
    slider2._applyBounds (container.position().add new Point 472+xCorrection, 203+yCorrection), new Point 20, 100
    container._addNoSettle slider2

    cText = new TextWdgt "0"
    cText._applyBounds (container.position().add new Point 104, 253), new Point 150, 75
    container._addNoSettle cText

    fText = new TextWdgt "0"
    fText._applyMoveTo container.position().add new Point 344, 255
    fText.alignRight()
    fText._applyExtent new Point 150, 75
    container._addNoSettle fText

    # Each calc frame is tall enough for what its node lays out inside a window's chrome: the node
    # splits its height 2:1 between the formula box (two lines) and the output box (one line), and
    # holds neither box below one line of its text -- fonts.code's 18px line box plus 5px of padding
    # top and bottom, 28px (PatchNodeWdgt._heightsSplitByWeights). At 186 (scaled by the stretch
    # panel to ~181) the output box's third of the height is 27, so it takes its 28 and the formula
    # box the rest, its two lines included. calc2 at 186 still ends inside the 552px container.
    calcFrameExtent = new Point 241, 186
    calc1 = new FrameWdgt new CalculatingPatchNodeWdgt("# °C → °F formula\n(in1)->Math.round in1*9/5+32")
    calc1._applyBounds (container.position().add new Point 148+xCorrection/2, 19), calcFrameExtent
    container._addNoSettle calc1

    calc2 = new FrameWdgt new CalculatingPatchNodeWdgt("# °F → °C formula\n(in1)->Math.round (in1-32)*5/9")
    calc2._applyBounds (container.position().add new Point 148+xCorrection/2, 365), calcFrameExtent
    container._addNoSettle calc2


    slider1.wiring().wireTo cText, "setText"
    cText.wiring().wireTo calc1.contents, "setInput1"
    calc1.contents.wiring().wireTo fText, "setText"
    fText.wiring().wireTo slider2, "setValue"
    slider2.wiring().wireTo calc2.contents, "setInput1"
    calc2.contents.wiring().wireTo slider1, "setValue"



    cLabel = new TextWdgt "°C"
    cLabel._applyBounds (container.position().add new Point 0+xCorrection, 102+yCorrection), new Point 90, 90
    container._addNoSettle cLabel

    fLabel = new TextWdgt "°F"
    fLabel._applyBounds (container.position().add new Point 422+xCorrection, 102+yCorrection), new Point 90, 90
    container._addNoSettle fLabel


    patchProgrammingWdgt._applyBounds (new Point 114, 10), new Point 596, 592
    # the converter opens in VIEW mode, its program locked. disableDragsDropsAndEditing self-settles
    # (wrapper + _disableDragsDropsAndEditingNoSettle core), so it is as legal before world.add as
    # after it. See docs/archive/disable-editing-family-convert-plan.md.
    patchProgrammingWdgt.disableDragsDropsAndEditing()
    world.add patchProgrammingWdgt
    patchProgrammingWdgt.setTitleWithoutPrependedContentName @_title()

    # the two number fields are the converter's INPUTS: a person types a temperature into either,
    # so view mode leaves them live (takesTypingInViewMode, which no mode flip writes: they stay
    # live across any pencil round trip, and these lines may stand before the flip above or after
    # it). The formula boxes declare nothing: they are the program, which view mode locks.
    cText.isEditable = true
    cText.takesTypingInViewMode = true
    fText.isEditable = true
    fText.takesTypingInViewMode = true

    # closing just closes (no save prompt) -- a sample window isn't worth
    # saving. The tracked close policy (§5.E E2).
    patchProgrammingWdgt.closeFromFrameBarPolicy = 'close'

    return patchProgrammingWdgt
