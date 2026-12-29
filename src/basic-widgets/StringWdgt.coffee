# It's a SINGLE line of text, i.e.
# it doesn't represent line breaks as multiple lines
# and there is no concept of soft-wrapping.
# It's useful when you mean an "enter" from the user to mean
# "accept the changes", and to represent things that are
# necessarily on one line and one line only such as
# numbers, booleans, method and property names, file names,
# colors, passwords etc.
# If there is a chance that the text might span more
# than one line (e.g. most button captions) then do
# use a text widget instead.
# It fits any given size (see the FITTING MODEL comment below), so it
# behaves well in layouts.
#
# TODO Note that this class has problems with text that has multi-code characters, i.e. characters that for a cursor behave like a single character
# (i.e. the cursor moves around them with one single arrow key press) BUT that, unintuitively, have .length property > 1 (e.g. "ä".length is 2)
# this is because the code assumes that the .length property of a string is the number of characters in the string, which, as in the "ä"
# example, is not true.

class StringWdgt extends ControllerWdgt

  # my picture's BackBuffer, shared with every text drawn the same -- kept by
  # _createRefreshOrGetBackBuffer, and a serialization transient (Widget's list)
  backBuffer: undefined

  #: drawing

  # A text has no appearance: its paint is its buffer.
  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
    BackBuffer.blitOf @, aContext, clippingRectangle, appliedShadow

  #: hit testing

  # CLICKING TEXT MEANS CLICKING THE LINE, not the strokes — so my whole box takes the pointer,
  # never the per-pixel test a canvas or a palette answers with (BackBuffer.isPaintedAt).
  # This is not a nicety: 97% of a string's box is ink-free (measured on a 50×40 StringWdgt —
  # 1946 of 2000 px), so per-pixel hit-testing would make text clickable only on the
  # letters' own strokes. My whole box takes the pointer; off my line my claim is LOOSE
  # (yieldsPointerAt, below), so a widget that is not my ancestor and shows there takes the press.
  #   Dressed as an ITEM (THE ITEM SHAPE, below) my box is a rounded block, pressed as a whole, and
  # it takes the pointer where its fill is: a logical pixel is mine iff its centre lies inside the
  # rounded outline (BoxyAppearance.roundedBoxContainsPixelCentreOf, the one rounded hit test), so a
  # corner's notch lets a press through to the page under it, as every rounded box's does.
  catchesPointerAt: (aPoint) ->
    cornerRadii = @_itemShape()?.cornerRadii
    return @boundsContainPoint aPoint unless cornerRadii?
    (@boundsContainPoint aPoint) and BoxyAppearance.roundedBoxContainsPixelCentreOf (aPoint.subtract @position()), @width(), @height(), cornerRadii

  # MY SUBSTANCE IS MY LINE, not my box: off the line box my text is painted in -- past its end,
  # above or below it in a taller box -- my claim is loose (Widget.yieldsPointerAt), so another
  # widget showing there takes the press. The line box is the paint's own
  # (_createRefreshOrGetBackBuffer): one line pitch tall at _textVerticalPosition, my text's width
  # wide at _textHorizontalPosition. Never by ink: between the letters and in the line's leading
  # the line is mine.
  yieldsPointerAt: (aPoint) ->
    return false if @_holdsMyWholeBox()
    @reflowText()
    pitch = @linePitch @fittingFontSize
    width = @calculateTextWidth @textPossiblyCroppedToFit
    top = @top() + @_textVerticalPosition pitch
    left = @left() + @_textHorizontalPosition width
    not (aPoint.y >= top and aPoint.y < top + pitch and aPoint.x >= left and aPoint.x < left + width)

  # DO I HOLD MY WHOLE BOX? Where the box itself is something a person sees or works in, none of
  # it is loose: a background fill or an item's block (the box is drawn), the text the caret is in
  # (a press past a line's end places the caret there), and a text with no characters (its box is
  # all there is of it to press).
  _holdsMyWholeBox: ->
    @text is "" or @_itemShape()? or @_backgroundFill()? or world.caret?.target is @

  #: printing

  # a line of text is "text" to a person ("string" is a programmer's word); my subclasses inherit
  # it, so one that is something more than a text names itself
  colloquialName: ->
    "text"

  # I drive text, and the text I export is my `text` pin (see `pins`, below).
  # ⚠ "string", not "numerical": the target-property menu I open offers my target's STRING pins,
  # because a text widget drives text. SimpleTextWdgt's set-target tooltip said "numerical" — the
  # other, disagreeing half of what is now this one declaration.
  producesPinKind: "string"
  principalPinLabel: "text"

  # clear unadulterated text
  text: ""
  # the text as it actually shows.
  # It might have undergone transformations
  # and cropping.
  textPossiblyCroppedToFit: ""

  fittingFontSize: undefined
  originallySetFontSize: undefined

  # MY LINE BOX's height (see linePitch) and the font size it is stated at. Undefined = unset: my
  # lines stack at the font's em box. A font role may carry it as its `lineHeight` member, stated
  # at the role's size; an explicit `lineHeight` option is stated at the size I am set in, and so
  # is a line height given no stated size.
  lineHeight: undefined
  lineHeightStatedAtFontSize: undefined

  # MY INK: no colour of my own until one is given to me (the `color` option, setColor) --
  # declared here over Widget's content default. While I hold none I paint in the ink my parent
  # gives me, or else the theme's defaultTextInk (_textInk), read as I paint each line
  # (_drawTextLine) and in my buffer's key, so a text saved, loaded or duplicated without a colour
  # of its own wears the ink of the world it is shown in.
  color: undefined

  fontName: undefined
  isBold: undefined
  # THE WEIGHT MY FIT IS MEASURED IN, where isBold is the weight I draw in: every fit decision of
  # mine -- whether I show whole, how much of me a crop keeps (numberOfCharactersThatFit), the size
  # a scaling fit picks -- measures me in it (doesTextFitInExtent). Undefined measures me in the
  # weight I draw in, as every text is but a frame's title: a window's title is measured in the
  # weight it wears when its window is FOCUSED (FrameWdgt._frameLook's titleFitBold), so a focus
  # flip, which changes the weight it draws in, never changes which characters it shows. My
  # single-line fit reads it; a TextWdgt fits through its wrap, in the weight it draws in.
  fitBold: undefined
  isItalic: undefined
  isHeaderLine: undefined
  isEditable: false
  # AN INPUT MY AUTHOR DECLARES LIVE IN VIEW MODE: true keeps me taking typing in content in view
  # mode, where every other text refuses it (isTextEntryField) -- a fixed answer to the mode question,
  # as alwaysInEditMode answers it for a folder. My author writes it; no mode flip writes it.
  takesTypingInViewMode: false
  # MY AUTHOR DECLARES MY TEXT SELECTABLE WHERE I TAKE NO TYPING (enableSelecting): a paragraph of a
  # document read in view mode, read-only code, an output. A standing declaration, written by my
  # author and by nothing else, which selectsWhenDragged reads; a text holding the caret selects
  # without it. A serializable MODE, never a pair of instance-assigned handler functions: an own
  # function property has no editable source, so a text carrying one in a snapshot's graph crashes
  # serializeWorldSnapshot.
  isSelectable: false
  # if "isNumeric", it rejects all inputs
  # other than numbers and "-" and "."
  isNumeric: undefined
  isPassword: false
  # HOW MY TEXT SHOWS, as a case over the words I store: undefined shows them as they are, "upper"
  # every character in capitals, "sentence" the first character in capitals and the rest as they
  # are. A DISPLAY case, never written into `text`: every reader of `text` reads the stored words,
  # while every measure, fit, wrap, paint and back-buffer key of mine reads the shown form through
  # transformTextOneToOne, so a box that hugs me hugs what shows. A password shows no case.
  displayCase: undefined

  # Used for when the cursor movement causes the
  # text to scroll, so that the caret is in-view when
  # used, say, on a text in a ViewportWdgt.
  isScrollable: true

  # When true, the box re-sizes itself to its text on every setText ("box hugs
  # text" behaviour). Set by sizeToTextAndDisableFitting; OFF by default so a
  # generic StringWdgt in a layout still fits its text into its FIXED box (the
  # modern model). See sizeToTextAndDisableFitting for why the chrome labels
  # need this.
  autoSizeBoxToText: false

  # When true, this widget NEVER hands its edit off to the pop-out "edit:" prompt: entering
  # an edit stays inline even when the text is already ellipsised (edit/_editNoSettle skip
  # their CROP branch), and GROWING past the box mid-edit keeps the inline caret
  # (handOffToPopoutEditorIfOverflowing declines) — the display simply stays ellipsised,
  # with the caret clamping at the box edge. For editors that live INSIDE a fixed-geometry
  # host whose commit semantics a pop-out would bypass (the spreadsheet cell editor: Enter
  # must commit to the CELL, a prompt window has no such wiring). A plain boolean, so a
  # mid-edit snapshot carries it harmlessly.
  alwaysEditsInline: false

  # startMark and endMark contain the slot of the
  # slot first selected IN TIME, not "in space".
  # i.e. startMark might be higher than endMark if
  # text had been selected starting from the
  # right and "going left"
  startMark: undefined
  endMark: undefined

  horizontalAlignment: AlignmentSpecHorizontal.LEFT
  verticalAlignment: AlignmentSpecVertical.TOP

  # ===========================================================================
  # FITTING MODEL — the two complementary fitting modes (the `fittingSpec` axis).
  #
  # MODE 1, FIT_TEXT_TO_BOX (the DEFAULT): the box extent is FIXED (set by the
  # layout / the user) and the TEXT is fitted INTO it — the two specs below decide
  # how (they only ever change @textPossiblyCroppedToFit and @fittingFontSize,
  # NEVER @extent()):
  #   - fittingSpecWhenBoundsTooLarge: FLOAT (keep the set font size, the text
  #     floats per horizontal/verticalAlignment) | SCALEUP (grow the font via
  #     searchLargestFittingFont to fill the box).
  #   - fittingSpecWhenBoundsTooSmall: CROP (ellipsise via
  #     searchLongestFittingTextByMultiCroppingIt, keep the font) | SCALEDOWN
  #     (shrink the font so the whole text fits).
  # Both are consumed only in _fitToExtent(), called from reflowText().
  # An EMPTY text fits any box at its set size, so SCALEUP sizes it: to the largest size
  # whose ONE line fits the box (searchLargestFittingFont), and its caret stands as tall
  # as that line -- the size a first letter typed there takes.
  #   A text box whose box FOLLOWS ITS LETTERS for a while (TextWdgt.boxFollowsItsLetters:
  # the text tool's, in its first edit) stays in this mode: its letters still fit its box,
  # and the box is hugged to them at each change of them (TextWdgt's own
  # _reflowContainedTextThenInvalidateLayout), so they show at their set size.
  #
  # MODE 2, FIT_BOX_TO_TEXT (opt-in): the COMPLEMENTARY mode — the widget resizes
  # its OWN extent to hug its text, at the SET font size (the font is NEVER scaled:
  # reflowText short-circuits _fitToExtent for this mode and renders at
  # @originallySetFontSize — without that, SCALEUP's searchLargestFittingFont would
  # blow the font up, since the render leaks force every fit-measure to the set
  # size). The box-to-text SIZING lives in TextWdgt::_reLayoutSelf — a LAYOUT pass, NOT
  # the paint path (_createRefreshOrGetBackBuffer must never change @extent()):
  #   - softWrap ON  → HEIGHT_ADJUSTS_TO_WIDTH: keep the width (the container feeds
  #     it), wrap the text to it, the height follows the line count.
  #   - softWrap OFF → the box hugs the natural, un-wrapped text width (the
  #     "code view" / horizontal-scroll case).
  # This is what makes a SimpleTextWdgt — and now ANY TextWdgt used as window
  # / panel / scroll content — re-wrap and auto-grow/shrink its height. Two
  # sub-axes refine it (both part of createBufferCacheKey):
  #   - TIGHT or LOOSE: the box is exactly the text's extent (tight), or that extent
  #     plus a padding margin (loose: where the text lives dresses it as an ITEM, as a
  #     document dresses its text items). Not stored: asked of the text's container at
  #     every measure, paint and point mapping (THE ITEM SHAPE, below).
  #   - fittingSpecBoxWhichDimensionAdjusts: HEIGHT_ADJUSTS_TO_WIDTH (the contained
  #     default) | WIDTH_ADJUSTS_TO_HEIGHT (reserved). The single-line "box hugs
  #     text in BOTH dims" case is the chrome-label path,
  #     StringWdgt#sizeToTextAndDisableFitting (flagged by autoSizeBoxToText).
  #
  # The mode is driven off reflowText()/_reLayoutSelf(), NOT a menu and NOT a
  # type-check: the window / panel / scroll layout sites opt their text content in
  # by setting `fittingSpec` (they RESPECT the mode rather than impose it, so the
  # empty-window placeholder text — a FIT_TEXT_TO_BOX TextWdgt — is left alone),
  # and a FIT_BOX_TO_TEXT widget re-flows its box then invalidates its container
  # (_reflowContainedTextThenInvalidateLayout, below) so the surrounding layout follows.
  #
  # Keep FIT_BOX_TO_TEXT implemented HERE (where the SWCanvas font cap
  # and undo/redo already live); do NOT re-introduce a menu-only
  # version whose toggle items are no-op handlers that don't actually resize the
  # widget — that approach was tried and is a dead end.
  # ===========================================================================
  fittingSpecWhenBoundsTooLarge: FittingSpecTextInLargerBounds.FLOAT
  fittingSpecWhenBoundsTooSmall: FittingSpecTextInSmallerBounds.CROP

  # The top-level fitting MODE + its two FIT_BOX_TO_TEXT sub-axes (see the three
  # FittingSpecText* classes and the FITTING MODEL comment above). Defaults =
  # today's behaviour for every free-floating widget: FIT_TEXT_TO_BOX, so the
  # widget never resizes itself and the two fittingSpecWhenBounds* axes above are
  # what act. A contained TextWdgt opts into FIT_BOX_TO_TEXT (set by the window /
  # panel / scroll layout sites, and by SimpleTextWdgt's ctor) to re-wrap +
  # auto-height instead. The sub-axes are honoured by the FIT_BOX_TO_TEXT sizing
  # in TextWdgt::_reLayoutSelf and are part of createBufferCacheKey so a mode/sub-axis
  # change re-renders the cached back-buffer.
  fittingSpec: FittingSpecText.FIT_TEXT_TO_BOX
  # The FIT_BOX_TO_TEXT sub-axis that is stored (honoured by TextWdgt::_reLayoutSelf, keyed into
  # the buffer-cache key). It had two values but only one ever shipped, so it is inlined here as a
  # raw boolean rather than carrying a single-valued spec class. Re-introduce a named axis only if
  # a second value ships. (The tight-or-loose sub-axis is derived, never stored: THE ITEM SHAPE.)
  #   HEIGHT_ADJUSTS_TO_WIDTH: true = width is given, height follows the wrapped lines.
  #     (was FittingSpecTextBoxFittingTextWhichDimensionAdjusts.HEIGHT_ADJUSTS_TO_WIDTH;
  #      WIDTH_ADJUSTS_TO_HEIGHT=false never shipped.)
  fittingSpecBoxWhichDimensionAdjusts: true

  # THE INVISIBLE CARRIAGE RETURN (U+2063, the invisible separator): a wrapped line's last slot, where its
  # trailing space or its paragraph's end stood (TextWdgt.replaceLastSpaceWithInvisibleCarriageReturn), so a
  # line's length counts every slot it holds. One constant of the text model, never a widget's own field: the
  # wrapping, the measuring (eliminateInvisibleCharacter) and the paint all read it inside the world's shared
  # text caches, whose keys name every input a widget can hold on its own -- and this is not one.
  @INVISIBLE_CARRIAGE_RETURN: '\u2063'

  # Since we let the browser paint the text, we can't guarantee that
  # a specific font will be available to the user.
  # So we do what web designers do: we allow for a few families of
  # very similar fonts (at least in style if not in shape),
  # each specifying a list of fallbacks that
  # are chosen to be similar and, collectively, widely available.
  # On top of that we also add a justArialFontStack, since Arial
  # is actually available on all devices, it's useful for testing
  # to have a font that is supposed to be identical across all
  # devices.
  # These stacks have been taken from
  # http://www.sitepoint.com/eight-definitive-font-stacks/
  justArialFontStack: 'Arial, sans-serif'

  # THE FONT SIZES a text is set in, in px: a size set past either end stands at it
  # (_setFontSizeNoSettle); a sheet's cell is set in the same range (SimpleSpreadsheetWdgt.setCellStyle)
  @LEAST_FONT_SIZE: 4
  @MOST_FONT_SIZE: 500
  timesFontStack: 'Cambria, "Hoefler Text", Utopia, "Liberation Serif", "Nimbus Roman No9 L Regular", Times, "Times New Roman", serif'
  georgiaFontStack: 'Constantia, "Lucida Bright", Lucidabright, "Lucida Serif", Lucida, "DejaVu Serif", "Bitstream Vera Serif", "Liberation Serif", Georgia, serif'
  garamoFontStack: '"Palatino Linotype", Palatino, Palladio, "URW Palladio L", "Book Antiqua", Baskerville, "Bookman Old Style", "Bitstream Charter", "Nimbus Roman No9 L", Garamond, "Apple Garamond", "ITC Garamond Narrow", "New Century Schoolbook", "Century Schoolbook", "Century Schoolbook L", Georgia, serif'
  helveFontStack: 'Frutiger, "Frutiger Linotype", Univers, Calibri, "Gill Sans", "Gill Sans MT", "Myriad Pro", Myriad, "DejaVu Sans Condensed", "Liberation Sans", "Nimbus Sans L", Tahoma, Geneva, "Helvetica Neue", Helvetica, Arial, sans-serif'
  verdaFontStack: 'Corbel, "Lucida Grande", "Lucida Sans Unicode", "Lucida Sans", "DejaVu Sans", "Bitstream Vera Sans", "Liberation Sans", Verdana, "Verdana Ref", sans-serif'
  trebuFontStack: '"Segoe UI", Candara, "Bitstream Vera Sans", "DejaVu Sans", "Bitstream Vera Sans", "Trebuchet MS", Verdana, "Verdana Ref", sans-serif'
  heavyFontStack: 'Impact, Haettenschweiler, "Franklin Gothic Bold", Charcoal, "Helvetica Inserat", "Bitstream Vera Sans Bold", "Arial Black", sans-serif'
  # Menlo leads the mono stack because a Mac has it and it has a bold face, which code's looks draw keywords in
  # (TextWdgt.codeLooks); Andale Mono, which a Mac also has, has none, so a bold run in it draws as regular. A machine
  # without Menlo reads on from Consolas. SWCanvas draws its own mono font whatever the order
  # (mapFontStackToSWCanvasFamily).
  monoFontStack: 'Menlo, Consolas, "Andale Mono WT", "Andale Mono", "Lucida Console", "Lucida Sans Typewriter", "DejaVu Sans Mono", "Bitstream Vera Sans Mono", "Liberation Mono", "Nimbus Mono L", Monaco, "Courier New", Courier, monospace'

  hashOfTextConsideredAsReference: undefined
  widgetToBeNotifiedOfTextModificationChange: undefined

  # MY HISTORY (UndoHistory): the steps of my typing an undo takes back and a redo takes again, made with the first step
  # kept (pushUndoState), and THE STATE IT STANDS AT (a TextEditingState: my text, the caret's slot and my selection
  # as the newest push found them; undefined before a first push). My undo section says what a step holds. Both kept
  # in memory only: a copy and a save carry my text as it stands and nothing to undo, so a copied or a loaded text
  # starts with no history.
  # A subclass's transient lists add to these (classStaticListMergedUpTheChain).
  _history: undefined
  _stateKept: undefined
  # THE EDIT MY NEXT STEP IS RECORDED IN, a count: one more as each edit of me begins (noteEditBegins), and at each
  # step recorded with no caret editing me, which is an edit of its own (pushUndoState). A step keeps the count it
  # was recorded at, so the steps of one edit are told from the next one's.
  _edit: 0
  @serializationTransients: ["_history", "_stateKept", "_edit"]
  @copyTransients: ["_history", "_stateKept", "_edit"]

  # the most bytes of step letters my history keeps (its budget, UndoHistory): 32 MB, as a drawing's of its pixels
  @MAXIMUM_STEP_BYTES: 32 * 1024 * 1024

  #: initialization

  # The text is the identity — what this widget SHOWS, and the one argument every caller
  # passes. Everything else, font SIZE included, is an independently-optional knob and rides
  # `opts` (docs/architecture/constructor-and-parameter-conventions.md).
  #
  # Size is an option and not a second positional because the hole test (R3) says so: measured
  # across the family's construction sites, only ~28% pass a size, while ~50 would have had to
  # pass `undefined` THROUGH it to reach a colour. The tuple that would justify a positional
  # pair does not exist here — a size is just the most popular of nine knobs.
  #
  # NONE of these is a `@param`: a `@param` assigns its field unconditionally, which is the
  # trap this class's own backgroundColor guard was written to dodge (§3.2 of
  # widget-authoring-guidelines.md). Reading options in the body puts the guard in plain sight.
  #
  # `?` and not a parameter default, so an explicit "" survives as a real value while an
  # omitted argument still gets "StringWdgt".
  #
  # The FONT comes as a ROLE: `fontRole` is one of WorldWdgt.theme.fonts' {family, size, bold}
  # objects, and gives all three at once. An explicit fontName / fontSize / bold still wins over
  # the role's member, so a caller can take a role and override one member of it. A text built
  # without a role takes the defaultText role. The role is read here and not kept: I hold the
  # three values I render with. A role may also state a line height (`lineHeight`, at the role's
  # size), and so may an explicit `lineHeight` option (at the size I am set in): I hold it with
  # the size it is stated at, and only when one is given, so a text without one keeps the class's
  # unset default. A role may also carry `italic`, which an explicit `italic` overrides. A
  # `fitBold` gives the weight my fit is measured in (fitBold, above), and only when passed, so a
  # text given none is measured in the weight it draws in.
  constructor: (text, opts = {}) ->
    @text = text ? "StringWdgt"
    fontRole = opts.fontRole ? WorldWdgt.theme.fonts.defaultText
    @originallySetFontSize = opts.fontSize ? fontRole.size
    @fontName = opts.fontName ? fontRole.family
    @isBold = opts.bold ? fontRole.bold
    @fitBold = !!opts.fitBold if opts.fitBold?
    if opts.lineHeight?
      @lineHeight = opts.lineHeight
      @lineHeightStatedAtFontSize = @originallySetFontSize
    else if fontRole.lineHeight?
      @lineHeight = fontRole.lineHeight
      @lineHeightStatedAtFontSize = fontRole.size
    @isItalic = opts.italic ? fontRole.italic ? false
    @isHeaderLine = opts.headerLine ? false
    @isNumeric = opts.numeric ? false
    # only when passed, so a text given no ink keeps the class's: none, and paints in the theme's
    # default text ink
    @color = opts.color if opts.color?
    # only when passed, so a text without a case keeps the class's: my shown text is computed from
    # it on the next line, so it is set before anything measures me
    @displayCase = opts.displayCase if opts.displayCase?

    # additional properties:
    @textPossiblyCroppedToFit = @transformTextOneToOne @text

    # properties that override existing ones only when passed
    @backgroundColor = opts.backgroundColor if opts.backgroundColor?
    @backgroundTransparency = opts.backgroundTransparency if opts.backgroundTransparency?

    super()

    @_changed()

  #: line box

  # This font height comes out thin: tall characters such as ⎲█ƒ⎳À⎷ ⎸⎹ get cut.
  fontHeight: (fontSize) ->
    minHeight = Math.max fontSize, WorldWdgt.preferencesAndSettings.minimumFontHeight
    Math.ceil minHeight * 1.2 # assuming 1/5 font size for ascenders

  # ── THE LINE BOX ───────────────────────────────────────────────────────────────────────────
  # Each line of my text stands in a LINE BOX, and the queries below are its ONE home: how tall
  # the box is (linePitch: my lines stack at it), where the baseline sits in it (_baselineInLine),
  # where a caret stands in it (caretBoxInLine, caretTopLeftAt) and how paint spells that baseline
  # (_lineInkTextBaseline, _lineInkOffset). Wrapping heights and fit checks, measuring, box sizing,
  # paint, selection, slotCoordinates / slotAt, the caret and the macro toolkit's text aim all read
  # them, so a click, the caret, the selection and the ink agree on where every line is.
  #   My `lineHeight` picks the branch:
  #   - UNSET (undefined): the box is the font's em box, fontHeight tall (ceil(1.2 x size)), and a
  #     line is drawn with textBaseline "bottom" at the box's bottom, which puts its baseline the
  #     font's descent above that bottom.
  #   - SET: the box is my lineHeight, scaled with the font's em box (fontHeight) from the size it
  #     is stated at to the size in use, and the baseline sits where an explicit line height puts
  #     it: the half-leading above the font box rounds down, floor((pitch - (A + D)) / 2) + A, with
  #     A and D the font box's ascent and descent rounded to whole pixels. A line is drawn
  #     "alphabetic" at that baseline.
  #   Every number is a whole LOGICAL pixel, so dpr 2 doubles each one exactly.

  # How tall each of my lines is at `fontSize`: the pitch my lines stack at. Unset, the em box
  # (fontHeight). Set, my lineHeight scaled with the font's em box (fontHeight) from the size it is
  # stated at to `fontSize`, and rounded: an enlarged text keeps its proportions, at the stated size
  # the pitch IS the line height, and a line height at least its em box stays at least the em box
  # at every size, below the smallest renderable font too, where fontHeight holds steady. A line
  # height given no stated size is stated at the size I am set in. A fitted text (SCALEUP /
  # SCALEDOWN) passes its fitted size, as every row computation does.
  linePitch: (fontSize) ->
    if @lineHeight?
      statedAtFontSize = @lineHeightStatedAtFontSize ? @originallySetFontSize
      Math.round @lineHeight * (@fontHeight fontSize) / (@fontHeight statedAtFontSize)
    else
      Math.ceil @fontHeight fontSize

  # Where the baseline sits in a line box at `fontSize`, below the box's top. Unset, the font
  # box's descent above the box's bottom (where "bottom" at that bottom draws it); set, the
  # explicit-line-height rule above.
  _baselineInLine: (fontSize) ->
    [ascent, descent] = @_fontBoxAscentAndDescent fontSize
    if @lineHeight?
      Math.floor((@linePitch(fontSize) - (ascent + descent)) / 2) + ascent
    else
      @fontHeight(fontSize) - descent

  # The font box's ascent and descent at `fontSize`, each rounded to a whole pixel: [A, D], in the
  # font I paint with.
  _fontBoxAscentAndDescent: (fontSize) ->
    StringWdgt.fontBoxAscentAndDescentOf @buildCanvasFontProperty fontSize

  # THE FONT BOX of a canvas font string ("bold 20px Arial"): its ascent and descent, each rounded to
  # a whole pixel, [A, D]. Measured on the widgets' shared measuring context about the ALPHABETIC
  # baseline -- a canvas reports these relative to its textBaseline, and that context keeps its own
  # for every other measure -- and cached per font, like measureText. My line box reads it at the font
  # I paint with, and so does a line of text centred in a box by its font box elsewhere (a typed
  # icon face, TypedFaceIconAppearance), so one measure and one cache serve both.
  @fontBoxAscentAndDescentOf: (font) ->
    cacheKey = "fontBox-" + font
    cacheHit = world.cacheForTextMeasurements.get cacheKey
    if cacheHit? then return cacheHit
    context = world.canvasContextForTextMeasurements
    context.font = font
    textBaselineToRestore = context.textBaseline
    context.textBaseline = "alphabetic"
    metrics = context.measureText "Hg"
    context.textBaseline = textBaselineToRestore
    cacheEntry = [(Math.round metrics.fontBoundingBoxAscent), (Math.round metrics.fontBoundingBoxDescent)]
    world.cacheForTextMeasurements.set cacheKey, cacheEntry
    cacheEntry

  # Where a caret stands in a line box at `fontSize`: the font's em box, fontHeight tall, ending at
  # the font box's bottom (the baseline plus the descent). Unset, that is the whole line box. The
  # box spans no width: how wide a caret is, its caret decides.
  caretBoxInLine: (fontSize) ->
    emBoxHeight = @fontHeight fontSize
    if @lineHeight?
      top = @_baselineInLine(fontSize) + @_fontBoxAscentAndDescent(fontSize)[1] - emBoxHeight
    else
      top = 0
    new Rectangle 0, top, 0, top + emBoxHeight

  # WHERE A CARET STANDS at `slot`, in my plane, as far as my line box decides it: the slot's boundary
  # on its line (slotCoordinates, which answers the top of the slot's LINE box) moved down to the caret
  # box's top in that line, read at the size my slot geometry uses. How far right of that boundary a
  # caret draws itself is its own look (CaretWdgt._myTopLeftAtSlot, the theme's caretGap), so this and
  # slotCoordinates both keep the boundary itself.
  caretTopLeftAt: (slot) ->
    lineTopLeft = @slotCoordinates slot
    lineTopLeft.add new Point 0, (@caretBoxInLine @fittingFontSize).top()

  # How paint spells a line's baseline: the textBaseline my back buffer draws with, and the y below
  # a line box's top that each line is handed to fillText at. Unset, "bottom" at the box's bottom;
  # set, "alphabetic" at the baseline itself, so a font whose box descent is not a whole pixel
  # cannot move it.
  _lineInkTextBaseline: ->
    if @lineHeight? then "alphabetic" else "bottom"

  _lineInkOffset: (fontSize) ->
    if @lineHeight? then @_baselineInLine fontSize else @linePitch fontSize

  # What my line box adds to the key of a cache that keeps a pitch-derived value (a wrap's height
  # and fit verdict, a back buffer): nothing while my lineHeight is unset, so an unset text keys
  # its entries exactly as a text with no line box does; the line height and the size it is stated
  # at once it is set, so two texts that differ only in their line box never share an entry.
  _lineBoxCacheKeySuffix: ->
    if @lineHeight? then "-lineHeight" + @lineHeight + "@" + (@lineHeightStatedAtFontSize ? @originallySetFontSize) else ""

  #: item shape

  # ── THE ITEM SHAPE ─────────────────────────────────────────────────────────────────────────
  # Where I live can dress me as an ITEM: a block filled rounded at its corners, my text standing in
  # from its edges -- as a document dresses the texts on its page (DocumentViewportWdgt
  # .itemShapeOfTextOnPlane, asked through its stack). It is my box's LOOSE fit (the FITTING MODEL,
  # above): a box that hugs my text (FIT_BOX_TO_TEXT) is my text's own extent, tight, or that extent
  # plus the item's inset at each side, loose; a box of any other fit is never loose. A TEMPLATE (a
  # widget a drag copies instead of moving, as the templates window shows its building blocks) is a
  # picture of an item, not an item, and wears none; the copy a drag takes is an item wherever it
  # lands. I ASK for the shape at every measure, paint and point mapping and keep nothing of it, so a
  # text dragged out of a document is a plain text again, one dropped back in an item again (each
  # re-parenting re-lays me: Widget._reactToBeingAdded), and a text saved, loaded or duplicated
  # wears what its new place gives it.
  #   The inset moves every query that places my text, consistently: where my text starts
  # (_textVerticalPosition / _textHorizontalPosition, which paint, slotCoordinates, slotAt, the caret
  # and the selection all read), the width it wraps at (TextWdgt.breakTextIntoLines), my box's size
  # (TextWdgt._reLayoutSelf and preferredExtentForWidth, the box hugs), whether my text fits
  # (doesTextFitInExtent), where a point picks a slot (_pointTakenOutOfPadding) and where a header
  # line runs (_drawHeaderUnderline); the rounding shapes my fill (_prepareTextBufferContext), my
  # hit shape (catchesPointerAt) and the corners a ring or a wash laid over me follows
  # (_outlineCornerRadii). Wearing no shape, my inset is Point.ZERO and my fill square, and
  # each of those answers exactly what it answers for a text that was never dressed.

  # My item shape -- {cornerRadii, inset}: my fill's rounding at each corner, in CSS border-radius order
  # (topLeft, topRight, bottomRight, bottomLeft), and how far my text stands in from my box (inset.x
  # from each side, inset.y from the top and the bottom) -- or undefined, wearing none.
  _itemShape: ->
    return undefined unless @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT and !@isTemplate
    @parent?.itemShapeOfContainedText? @

  # Am I dressed as an ITEM now (THE ITEM SHAPE, above)? PUBLIC: asked by the page that dresses me, as it
  # stands my grip's bar beside me, joined to my block (DocumentViewportWdgt._standGripBeside).
  wearsAnItemShape: ->
    @_itemShape()?

  _textInset: ->
    @_itemShape()?.inset ? Point.ZERO

  # the part of my box my text stands in, in my plane: my box less my inset (my box itself when I
  # wear no shape)
  _textArea: ->
    @boundingBox().insetBy @_textInset()

  # WHERE A POINT PICKS A SLOT: a point in my padding (inside my box, around my text area) is taken to
  # the nearest point of my text area, so a press there picks the nearest slot of the nearest line --
  # in the top padding, the first line's slot under it; beside a line, that line's nearer end. Any
  # other point is its own: one outside my box keeps its above / below / beside answers, and with no
  # inset my text area is my box, so every point is.
  _pointTakenOutOfPadding: (aPoint) ->
    return aPoint if @_textInset().isZero() or !@boundsContainPoint aPoint
    area = @_textArea()
    new Point (Math.min (Math.max aPoint.x, area.left()), area.right()),
      (Math.min (Math.max aPoint.y, area.top()), area.bottom())

  # What my item shape adds to my back buffer's cache key: nothing while I wear none; its rounding and
  # inset once I do, so a dressed text and an otherwise identical plain one never share a buffer.
  _itemShapeCacheKeySuffix: ->
    shape = @_itemShape()
    if shape? then "-item" + shape.cornerRadii.join("_") + "-" + shape.inset.x + "x" + shape.inset.y else ""

  #: drawing

  # The corners of the rounded body I paint myself (Widget._outlineCornerRadii): dressed as an item,
  # my fill's rounding at each corner; else whatever my appearance answers. A ring or a wash laid over
  # me reads them (Widget.cornerRadiiFollowingMyOutline: the selection outline around a selected
  # paragraph, the drop outline, the hover wash), so it follows the item's corners. Nothing clips to
  # them.
  _outlineCornerRadii: ->
    @_itemShape()?.cornerRadii ? super()

  #: fitting

  # the actual font size used might be
  # different than the one specified originally
  # because this widget has to be able to fit
  # any extent by shrinking.
  actualFontSizeUsedInRendering: ->
    @reflowText()
    @fittingFontSize

  #: undo

  # WHAT MY HISTORY KEEPS, stated here and nowhere else: THE STATE IT STANDS AT is mine to hold (_stateKept), and each
  # STEP of it (UndoHistory) is a record {state, edit}: the state I stood at before the push that recorded it, and the
  # edit it was recorded in (_edit). An undo SWAPS: the step taken gives me its state to stand at and keeps the one I
  # stood at, so the redo takes that back, and the two are one act (_swapStateWith). A step weighs its state's
  # letters, two bytes each. I answer the undo protocol from it (canUndo, canRedo, undo, redo) to a program and to a
  # person's undo keys and Undo and Redo cells (WorldWdgt.undoSubject, redoSubject), and to the caret editing me,
  # which they act on while it is live and which asks me in turn (CaretWdgt.canUndo, canRedo); my history tells the
  # world when either answer flips (UndoHistory._changing).
  #   INSIDE ME, A STEP AT A TIME; FROM OUTSIDE, AN EDIT AT A TIME. While a caret edits me an undo takes back one
  # step, a letter or so (CaretWdgt.undo). With no caret in me -- I am selected, or something on my page is, or a
  # program asks -- an undo takes back the whole of my newest edit, from the click that began it to the one that
  # ended it, and a redo takes a whole edit again: the letters of one edit are one step of the page they stand on
  # (UndoHistory), as the nudges of one widget are.

  # Have I a state before the one I stand at, to go back to?
  # scripting API
  canUndo: ->
    @undoStamp()?

  # Have I a state undone, to bring back?
  # scripting API
  canRedo: ->
    @redoStamp()?

  # THE STAMP OF THE STEP MY UNDO WOULD TAKE (UndoHistory: the greater, the newer), or undefined with none. Whoever
  # answers it keeps steps (UndoHistory.keepersInReachOf), and the newest stamp in a reach says whose undo a person's undo
  # is (WorldWdgt.undoSubject). Asked every cycle (WorldWdgt._keepEditingOnScreenNoSettle). PUBLIC query.
  undoStamp: ->
    @_history?.stepToUndo()?.at

  # THE STAMP OF THE STEP MY REDO WOULD TAKE, or undefined with none: the newest in a reach says whose redo a
  # person's redo is (WorldWdgt.redoSubject). Asked every cycle, as undoStamp is. PUBLIC query.
  redoStamp: ->
    @_history?.stepToRedo()?.at

  # LET GO OF WHAT I KEPT FOR REDO: a step was recorded by another keeper in my reach (UndoHistory.endRedosAround).
  # PUBLIC notification.
  forgetRedo: ->
    @_history?.forgetRedo()
    return

  # GO BACK: a program's undo of my text, and a person's. With a caret editing me it is the caret's undo, which takes
  # back one step and brings back my text, its own slot and my selection (CaretWdgt.undo); with none, my newest edit
  # whole (_takeAnEdit), and my text alone through my public setter (setText), as a program's replaceRange sets it.
  # Refuses with nothing to undo, a thrown Refusal: the keys and the cells ask canUndo first, so only a program's
  # call meets it. Read back by canUndo and canRedo.
  # scripting API
  undo: ->
    throw new Refusal "Nothing\nto undo"  unless @canUndo()
    caret = world.caret  if world.caret?.target is @
    if caret?
      caret.undo()
    else
      @setText @_takeAnEdit(true).textContent
    return

  # BRING BACK WHAT WAS UNDONE LAST: a program's redo of my text, and a person's, the caret's while one edits me
  # (CaretWdgt.redo: one step), else the edit taken back last, whole, my text alone. Refuses with nothing to redo.
  # Read back by canRedo and canUndo.
  # scripting API
  redo: ->
    throw new Refusal "Nothing\nto redo"  unless @canRedo()
    caret = world.caret  if world.caret?.target is @
    if caret?
      caret.redo()
    else
      @setText @_takeAnEdit(false).textContent
    return

  # MY HISTORY GOES BACK A WHOLE EDIT (`back` true), or takes one again: every step of the edit its newest step to
  # take was recorded in, and on through the edits beyond it while my letters still read as they do now (an edit
  # that moved the caret and left the letters alone shows nothing, with no caret in me). Answers the state my
  # history then stands at. Asked only while there is a step to take.
  _takeAnEdit: (back) ->
    letters = @text
    newest = => if back then @_history.stepToUndo() else @_history.stepToRedo()
    loop
      edit = newest().edit
      while newest()?.edit is edit
        if back then @takeStateBack() else @takeStateAgain()
      break  unless newest()? and @_stateKept.textContent is letters
    @_stateKept

  # MY HISTORY GOES BACK A STEP, and I answer the state it then stands at, for whoever shows it: my undo, with my
  # text alone, and the caret editing me, with its slot and my selection too (CaretWdgt.undo). Asked only while I can
  # undo.
  takeStateBack: ->
    @_swapStateWith @_history.takeForUndo()

  # MY HISTORY TAKES AGAIN THE STEP TAKEN BACK LAST, and I answer the state it then stands at, as takeStateBack does.
  # Asked only while I can redo.
  takeStateAgain: ->
    @_swapStateWith @_history.takeForRedo()

  # THE UNDO AND THE REDO OF A STEP are one act: its state is the one my history stands at, and it keeps the one my
  # history stood at, for the next time. Answers the state now stood at.
  _swapStateWith: (step) ->
    [step.state, @_stateKept] = [@_stateKept, step.state]
    @_stateKept

  # MY HISTORY'S WRITERS are these: a push (pushUndoState), an undo and a redo (takeStateBack, takeStateAgain) and
  # the two that forget (noteEditBegins, forgetUndoHistory).

  # MY STATE AS IT STANDS, the caret at `slot`, IS THE ONE MY HISTORY STANDS AT FROM NOW, and the one it stood at is
  # the newest step, to go back to: pushed before and after each change of my letters (CaretWdgt.insert says why
  # both). Two pushes keep no step, so that typing and deleting leave one step a change and no more.
  pushUndoState: (slot, justFirstClickToPositionCursor) ->
    kept = @_stateKept
    if kept?
      # Little definition here: a "positional" change
      # are pairs of states that only differ for the
      # position.

      # Since we push a:
      #                  position, text
      #
      # pair for each insert and each delete that deletes
      # something (see comment in CaretWdgt's "insert" for why)
      # we want to actually forget the "trivial" positional
      # changes when the user is just typing or deleting, so discard the
      # positional changes of one character (TextSlots: an emoji
      # is one character, two code units)
      if kept.selectionStart == @startMark and
       kept.selectionEnd == @endMark and
       kept.textContent == @text and
       (TextSlots.count @text.slice (Math.min slot, kept.cursorPos), (Math.max slot, kept.cursorPos)) <= 1
        return

      # We never want three consecutive positional-only states -- just the
      # initial and the last. Check the state stood at and the one before it (my
      # newest step's): if both are purely positional (same selection/text as
      # each other and @), the state stood at is replaced by the new one below,
      # no step kept for it. This makes undo land on the position BEFORE an
      # edit rather than jumping to the end of the prior one. A push that is
      # kept drops what could be redone, this one too.
      before = @_history?.stepToUndo()?.state
      if before? and
       before.selectionStart == kept.selectionStart == @startMark and
       before.selectionEnd == kept.selectionEnd == @endMark and
       before.textContent == kept.textContent == @text
        @_history.forgetRedo()
      else
        # a step recorded with no caret editing me (a program's push) is an edit of its own
        @_edit++  unless world.caret?.target is @
        @_history ?= new UndoHistory StringWdgt.MAXIMUM_STEP_BYTES
        @_history.record {state: kept, edit: @_edit}, 2 * kept.textContent.length
        UndoHistory.endRedosAround @

    @_stateKept = new TextEditingState @startMark, @endMark, slot, @text, justFirstClickToPositionCursor
    return

  # Does my history lead back to no letters: is the oldest state it keeps an empty text? Asked by a text that goes
  # when left empty, as an edit of it ends (TextWdgt.noteEditEnded).
  undoLeadsBackToNoLetters: ->
    @_history?.undoSteps[0]?.state.textContent is ""

  # Does my history stand at no state yet: has nothing been pushed since it was made, or since it last forgot? Asked
  # by the caret a click places in me, which pushes the click's state only then (CaretWdgt._gotoSlotNoSettle).
  keepsNoUndoState: ->
    not @_stateKept?

  # Caret-editing-session state (my history) lives here so the caret asks rather than pokes; history:
  # docs/archive/oo-smells-refactoring-backlog.md (Phase 7a). The column an Up or Down keeps is no state of mine:
  # the caret derives it from its own vertical run (CaretWdgt._columnForVerticalMove).

  # AN EDIT OF ME BEGINS: a caret is built to edit me (CaretWdgt's constructor tells me). The steps recorded from
  # here to its end are one edit (_edit). And when the only state kept is a positioning click's, with no step to go
  # back to, it is discarded, so the user's first real edit becomes the first undo step; what could be redone goes
  # with it: it led away from the state discarded. PUBLIC notification.
  noteEditBegins: ->
    @_edit++
    @forgetUndoHistory()  if @_stateKept?.isJustFirstClickToPositionCursor and not @canUndo()
    return

  # AN UNDO HISTORY BELONGS TO THE TEXT IT WAS BUILT IN. An owner that LOADS me with a subject's text tells me
  # so, and I forget the undo and the redo I kept, so neither brings back a text from before the load: a sheet's
  # formula bar at the start of every edit, whatever cell it edits (SheetFormulaBarWdgt.beginEditNoSettle). An
  # inspector's member editor needs no such telling: it is built afresh for each member, its text with a history
  # of its own, and a reload of its member pushes the reloaded text as an undo state instead (pushUndoState,
  # MemberEditorWdgt._reloadNoSettle), so an undo brings back the typing the reload replaced. Only the loader
  # knows it loaded: a setText keeps my history and pushes no state, since the caret's own typing and its undo
  # and redo set my text through it.
  forgetUndoHistory: ->
    @_history?.forgetWhere -> true
    @_stateKept = undefined
    return

  #: style

  # My weight, slant, font and alignment are MY STYLE, which a text toolbar's tools mirror while I am
  # the text being edited (TextToolbarWdgt): each of my setters for them tells the world it moved
  # (WorldWdgt.noteStyleChanged), and the world announces it if I am its editor focus.
  setHorizontalAlignment: (newAlignment) ->
    if @horizontalAlignment != newAlignment
      @horizontalAlignment = newAlignment
      @_changed()
      world.noteStyleChanged @
      # announced, so every alignment row showing it re-ticks (see the fitting toggles' comment)
      world.dataflow?.markNonValueChange @

  setVerticalAlignment: (newAlignment) ->
    if @verticalAlignment != newAlignment
      @verticalAlignment = newAlignment
      @_changed()
      world.dataflow?.markNonValueChange @

  # PUBLIC: my text stands at my left edge (the alignment tools' act, a text's half; read back by
  # currentHorizontalAlignment). Answers me, so a text being built can be aligned in one line.
  # scripting API
  alignLeft: ->
    @setHorizontalAlignment AlignmentSpecHorizontal.LEFT
    @
  # PUBLIC: my text stands centred between my edges (as alignLeft).
  # scripting API
  alignCenter: ->
    @setHorizontalAlignment AlignmentSpecHorizontal.CENTER
    @
  # PUBLIC: my text stands at my right edge (as alignLeft).
  # scripting API
  alignRight: ->
    @setHorizontalAlignment AlignmentSpecHorizontal.RIGHT
    @
  alignTop: ->
    @setVerticalAlignment AlignmentSpecVertical.TOP
    @
  alignMiddle: ->
    @setVerticalAlignment AlignmentSpecVertical.MIDDLE
    @
  alignBottom: ->
    @setVerticalAlignment AlignmentSpecVertical.BOTTOM
    @
  
  #: printing

  # What tells me from another text on a row that names me (Widget.distinguishedRowName): the text
  # I SHOW — in my display case, a password as its asterisks — whose start the row quotes.
  _rowNameDistinction: ->
    @transformTextOneToOne @text

  # My DEBUG representation (Widget.toString) with an extract of my text: 'a StringWdgt#3
  # ("Hello↵World...")'. A row that NAMES me reads my rowName instead. While the test harness plays,
  # the extract is hidden, like the instance number.
  toString: ->
    # e.g. 'a StringWdgt("Hello World")'
    firstPart = super()
    if aTestIsPlaying()
      return firstPart
    else
      return firstPart + " (\"" + @text.slice(0, 30).replace(/(?:\r\n|\r|\n)/g, '↵') + "...\")"

  # used to identify widgets in macros/tests.
  # identifying widgets this way resists more
  # to tampering such as adding/removing widgets and
  # changing their locations.
  getTextDescription: ->
    if @textDescription?
      return @textDescription + " (adhoc description of string)"
    textWithoutLocationOrInstanceNo = @text.replace /#\d*/, ""
    return textWithoutLocationOrInstanceNo.slice(0, 30) + " (content of string)"
  
  #: accessing

  # My text MASKED: one "*" per character (TextSlots). A character longer than one code unit (an emoji) pads its "*"
  # with the invisible character every measure and paint strips (eliminateInvisibleCharacter), so the mask is
  # exactly as long as my text (transformTextOneToOne's contract) and a slot of one is the same slot of the other.
  obfuscateAsPassword: (theText) ->
    ("*" + StringWdgt.INVISIBLE_CARRIAGE_RETURN.repeat(character.length - 1) for character in TextSlots.characters theText).join ""

  #: measuring

  # in the weight I draw in, or in `bold` when given (my fit measures in fitBold): my font's canvas
  # font string (canvasFontOf)
  buildCanvasFontProperty: (overrideFontSize = @fittingFontSize, bold = @isBold) ->
    StringWdgt.canvasFontOf @fontName, overrideFontSize, bold, @isItalic

  # THE CANVAS FONT STRING of a font, e.g. 'bold italic 12px Arial': its weight and slant when
  # given, its size in px, its family. The ONE composition of it: a text's own (buildCanvasFontProperty)
  # and a control's that sizes itself by a label it has not built yet (LabelledToggleWdgt.widthForLabel).
  @canvasFontOf: (fontName, fontSize, bold, italic) ->
    font = ""
    font = font + "bold "  if bold
    font = font + "italic "  if italic
    font + fontSize + "px " + fontName

  #: fitting

  # does a binary search to see which font size
  # we need to apply to the text to fit to the
  # current extent.
  # AN EMPTY TEXT is sized as ONE LINE: the largest size it fits at is the largest whose one line fits my text
  # area's height (linePitch), so an emptied box that scales its letters up (SCALEUP) shows its caret as tall as
  # that line -- the size a first letter typed there takes, where a short word is bound by the height -- never
  # the search's cap. The rule is this search's alone: doesTextFitInExtent still answers that "" fits any box,
  # which the crop search's floor (searchLongestFittingTextByMultiCroppingIt: "" where not even "…" fits) relies
  # on.
  # If this gets slow: some optimisations can be done,
  # for example trying to make a couple of preliminary guesses
  # assuming that the user is just resizing something slightly,
  # which means that the font size is gonna change only slightly
  # from the current one, so you can try to narrow the bracket
  # a lot at the very start.
  searchLargestFittingFont: (textToFit) ->

    # decimalFloatFiguresOfFontSizeGranularity allows you to go into sub-points
    # in the font size. This is so the resizing of the
    # text is less "jumpy".
    # "1" seems to be perfect in terms of jumpiness,
    # but obviously this routine gets quite a bit more
    # expensive.
    PreferencesAndSettings.decimalFloatFiguresOfFontSizeGranularity = 0

    # minimum font size that we are gonna examine. No backend needs a floor here: SWCanvas
    # measures and draws a size under its smallest atlas the same way (as rectangles, see
    # SWCanvasElement-extensions), so a text that fits only that small is laid out for what
    # is drawn.
    start = 0
    # maximum font size that we are gonna examine. Normally 200, but under a
    # backend that can only render up to a fixed size (SWCanvas clamps to its
    # largest shipped atlas), cap the search there: a larger size would render
    # no bigger, yet would still inflate fontHeight() — which is pure arithmetic
    # on the requested size and is NOT clamped — so the caret/line height
    # (derived from @fittingFontSize) would balloon while the glyphs stay capped.
    # Capping the search keeps @fittingFontSize == the size actually painted.
    maxExaminedFontSize = 200
    if window.FIZZYGUM_USE_SWCANVAS and window.SWCANVAS_MAX_FONT_SIZE?
      maxExaminedFontSize = Math.min maxExaminedFontSize, window.SWCANVAS_MAX_FONT_SIZE
    stop  = Math.round maxExaminedFontSize * Math.pow 10,
            PreferencesAndSettings.decimalFloatFiguresOfFontSizeGranularity

    # does the text fit at `size`: an empty one where its one line does (above)
    fitsAt = (size) =>
      if textToFit is "" then (@linePitch size) <= @_textArea().height() else @doesTextFitInExtent textToFit, size

    # A text that does not fit even at 0 (its box narrower than its inset, or shorter than its
    # lines at the smallest line height the backend floors a font at: StringWdgt.fontHeight) is
    # drawn at 0, which draws nothing. Never a negative size, which no canvas reads as one.
    if !fitsAt start
      return 0


    if fitsAt stop
      return stop / Math.pow 10, PreferencesAndSettings.decimalFloatFiguresOfFontSizeGranularity

    # since we round the pivot to the floor, we
    # always end up start and pivot coinciding
    while start != (pivot = Math.floor (start + stop) / 2)

      itFitsAtPivot = fitsAt pivot / Math.pow 10, PreferencesAndSettings.decimalFloatFiguresOfFontSizeGranularity

      if itFitsAtPivot
        # bring forward the start since there are still
        # zeroes at the pivot
        start = pivot
      else
        # bring backwards the stop since there is already
        # a one at the pivot
        stop = pivot

    return start / Math.pow 10, PreferencesAndSettings.decimalFloatFiguresOfFontSizeGranularity

  generateTextWithEllipsis: (startingText) ->
    if startingText != ""
      return startingText + "…"
    return ""

  # HOW MUCH OF ME SURVIVES THE CROP into the box I hold right now: the number of characters I
  # would actually draw, the ellipsis itself not counted, measured in the weight my fit is measured
  # in (fitBold). A pure query -- it measures, it changes nothing -- asked by a caller that has to
  # decide whether a cropped text is still worth drawing at all: a frame bar grades its title on it
  # (ruling C13), because a title cropped to "W…" names nothing and is worse than no title.
  numberOfCharactersThatFit: ->
    TextSlots.count @searchLongestFittingTextByMultiCroppingIt().replace "…", ""

  # what we are tyring to do here is to fit the text into
  # a boundary that potentially is too small. We are not going
  # to fit it by changing the font size, rather we are fitting
  # it by cropping it.
  # Note that the text could be set to wrap, so we also have
  # to take that into account when measuring if it fits.
  #
  # Note that the resulting text might contain more than one
  # crop, because several lines might be extending beyond the
  # width of the boundary.
  #
  # See comment above for "searchLargestFittingFont" for some
  # ideas on how to optimise this further.
  searchLongestFittingTextByMultiCroppingIt: (textToFit) ->
    textToFit = @transformTextOneToOne @text

    # check if it fits as is, maybe we don't
    # need to do any cropping.
    if @doesTextFitInExtent(textToFit, @originallySetFontSize)
       return textToFit


    # split textToFit into lines i.e. into paragraphs
    splitText = textToFit.split /\n/
    
    fittingText = ""

    for i in [0...splitText.length]

      eachParagraph  = splitText[i]
      fittingText += eachParagraph
      
      # also add the newline, except if it's
      # the last element of the array, in which
      # case there is no newline after it.
      if i != splitText.length - 1
        fittingText += "\n"


      # add each new line of textToFit to the existing blurb to be tested
      # (if we are done with adding lines of textToFit, then we have our
      # successful blurb)

      if !@doesTextFitInExtent(fittingText, @originallySetFontSize)

        # the search runs over CHARACTERS, never code units, so no crop cuts a character in two (an emoji's
        # two halves): start, stop, pivot and reducing count characters, and slots[n] is where the n-th ends
        slots = TextSlots.slotsOf fittingText
        start = 0    # minimum number of characters that we are gonna examine
        stop  = slots.length - 1

        # since we round the pivot to the floor, we
        # always end up start and pivot coinciding
        while start != (pivot = Math.floor (start + stop) / 2)


          textAtPivot = fittingText.substring 0, slots[pivot]
          itFitsAtPivot = @doesTextFitInExtent textAtPivot, @originallySetFontSize

          if itFitsAtPivot
            # bring forward the start since there are still
            # zeroes at the pivot
            start = pivot
          else
            # bring backwards the stop since there is already
            # a one at the pivot
            stop = pivot

        #replace the blurb we just tested with the piece of it that actually
        # fits, and that might have a crop in it.
        if slots[start] != fittingText.length

          # TODO you should count the newlines
          paragraphBeforeWithNewLineHasBeenCropped = false
          if fittingText.substr(fittingText.length - 1) == "\n"
            paragraphBeforeWithNewLineHasBeenCropped = true

          reducing = 0
          while (start - reducing > 0) and !@doesTextFitInExtent(
              @generateTextWithEllipsis(
                fittingText.substring(0, slots[start - reducing])
                ),
              @originallySetFontSize
              )
            reducing++

          if (start - reducing == 0)
            if @doesTextFitInExtent "…", @originallySetFontSize
              fittingText = "…"
            else
              fittingText = ""
          else
            fittingText = @generateTextWithEllipsis(fittingText.substring 0, slots[start - reducing])

          if paragraphBeforeWithNewLineHasBeenCropped
            if !@doesTextFitInExtent fittingText + "\n", @originallySetFontSize
              break
            else
              fittingText += "\n"

          if !@doesTextFitInExtent fittingText, @originallySetFontSize
            # the report first: an alert blocks the page until dismissed (a headless Chrome page never is)
            console.error "INVARIANT_VIOLATED: a cropped text that should fit its extent does not: >" + fittingText + "<"
            alert "something wrong, this really should have fit: >" + fittingText + "<"



    # we either found the fitting blurb or we are in the
    # degenerate case where almost nothing fits

    # check degenerate case where (almost) nothing fits
    if fittingText.length == 0
      if @doesTextFitInExtent "…", @originallySetFontSize
        fittingText = "…"
      else
        fittingText = ""



    return fittingText


  _synchroniseTextAndActualText: ->
    textToFit = @transformTextOneToOne @text
    if @doesTextFitInExtent textToFit, @originallySetFontSize
      @textPossiblyCroppedToFit = textToFit
    else
      if @fittingSpecWhenBoundsTooSmall == FittingSpecTextInSmallerBounds.SCALEDOWN
        @textPossiblyCroppedToFit = textToFit

  #: measuring

  # every invisible character goes, not only the first: a wrapped line ends with one, and a password's mask holds
  # one per extra code unit of each character it hides (obfuscateAsPassword)
  eliminateInvisibleCharacter: (string) ->
    string.replaceAll StringWdgt.INVISIBLE_CARRIAGE_RETURN, ''

  # there are many factors beyond the font size that affect
  # the measuring, such as font style, but we only pass
  # the font size here because is the one we are going to
  # change when we do the binary search for trying to
  # see the largest fitting size. The weight is mine unless `bold` is given: my fit passes the
  # weight it is measured in (doesTextFitInExtent). Measured by the one measure (widthOfTextIn), keyed
  # by my own code too and, where it measures, without the invisible character as my code leaves it out.
  measureText: (text, overrideFontSize = @fittingFontSize, bold = @isBold) ->
    StringWdgt.widthOfTextIn (@buildCanvasFontProperty overrideFontSize, bold), text, cacheKeySuffix: @_ownCodeKeySuffix, holder: @

  # THE WIDTH OF `text` IN `font` (a canvas font string: canvasFontOf), on the widgets' shared measuring
  # context, cached per font and text, and per opts.cacheKeySuffix (a text's own code, which can be a
  # step of its measure: Widget._ownCodeKeySuffix). What is measured, on a miss only, is `text` with
  # the invisible character left out as opts.holder, the text measuring itself, leaves it out (its
  # eliminateInvisibleCharacter, asked then and only then, so a hit leaves nothing out: you'd think it
  # needs no leaving out, being of zero length, but some fonts do draw it), else `text` itself, a label
  # a control writes, which holds none. The ONE measure of a text's width: a text's own (measureText)
  # and a control's that sizes itself by a label it has not built (LabelledToggleWdgt.widthForLabel),
  # so the two cannot disagree.
  @widthOfTextIn: (font, text, opts = {}) ->
    cacheKey = font + "-" + text.length + ":" + text + (opts.cacheKeySuffix ? "")
    cacheHit = world.cacheForTextMeasurements.get cacheKey
    if cacheHit? then return cacheHit
    world.canvasContextForTextMeasurements.font = font
    measured = if opts.holder? then opts.holder.eliminateInvisibleCharacter text else text
    cacheEntry = world.canvasContextForTextMeasurements.measureText(measured).width
    world.cacheForTextMeasurements.set cacheKey, cacheEntry
    cacheEntry

  #: accessing

  # My text as it SHOWS. This must be a 1-1 transformation: the shown text is exactly as long as
  # the stored one, so a slot in one is the same slot in the other. A password shows one "*" per
  # character (obfuscateAsPassword) and no case (an asterisk has none); any other text shows in my
  # display case.
  transformTextOneToOne: (theText) ->
    return @obfuscateAsPassword theText if @isPassword
    StringWdgt.inDisplayCase theText, @displayCase

  # A text in a DISPLAY CASE, one character for one (TextSlots): "upper" capitalises every
  # character, "sentence" the first one only, and no case leaves the text as it is. A character
  # whose capital is longer than itself ("ß" capitalises to "SS") is kept as it is, so the result is
  # always exactly as long as the text (transformTextOneToOne's contract).
  @inDisplayCase: (theText, displayCase) ->
    capitalOf = (character) ->
      capital = character.toUpperCase()
      if capital.length is character.length then capital else character
    switch displayCase
      when "upper"
        (capitalOf character for character in TextSlots.characters theText).join ""
      when "sentence"
        first = TextSlots.slotAfter theText, 0
        (capitalOf theText.slice 0, first) + theText.slice first
      else
        theText

  # The NON-settling core of a display-case change: what shows follows at once (and a box that hugs
  # my text re-hugs it), while the stored text is untouched. Called inside an enclosing settle, like
  # _setTextNoSettle: a frame re-asserts its title's case as it re-titles it
  # (FrameWdgt._retitleNoSettle).
  _setDisplayCaseNoSettle: (aDisplayCase) ->
    return if @displayCase is aDisplayCase
    @displayCase = aDisplayCase
    @_synchroniseTextAndActualText()
    @_sizeToTextAndDisableFittingNoSettle() if @autoSizeBoxToText
    @_changed()
    @_reflowContainedTextThenInvalidateLayout()

  #: fitting

  # there are many factors beyond the font size that affect
  # the measuring, such as font style, but we only pass
  # the font size here because is the one we are going to
  # change when we do the binary search for trying to
  # see the largest fitting size.
  # The text fits when it fits my text area (my box less my item inset), measured in the weight my
  # fit is measured in (fitBold; the weight I draw in while it is undefined).
  doesTextFitInExtent: (text = (@transformTextOneToOne @text), overrideFontSize) ->
    if !@measureText?
      console.error "INVARIANT_VIOLATED: a text asked whether it fits has no measureText"
    if text == ""
      return true
    extentOccupiedByText = new Point Math.ceil(@measureText text, overrideFontSize, @fitBold ? @isBold), @linePitch(overrideFontSize)
    return extentOccupiedByText.le @_textArea().extent()

  _fitToExtent: ->
    # this if is just to check if the text fits in the
    # current extent. If it does, we either leave the size
    # as is or we try to
    # make the font size bigger if that's the policy.
    # If it doesn't fit, then we either crop it or make the
    # font smaller.
    

    textToFit = @transformTextOneToOne @text

    if @doesTextFitInExtent textToFit, @originallySetFontSize
      @textPossiblyCroppedToFit = textToFit
      if @fittingSpecWhenBoundsTooLarge == FittingSpecTextInLargerBounds.SCALEUP
        largestFittingFontSize = @searchLargestFittingFont textToFit
        return largestFittingFontSize
      else
        return @originallySetFontSize
    else
      if @fittingSpecWhenBoundsTooSmall == FittingSpecTextInSmallerBounds.CROP
        @textPossiblyCroppedToFit = @searchLongestFittingTextByMultiCroppingIt textToFit
        return @originallySetFontSize
      else
        @textPossiblyCroppedToFit = textToFit
        largestFittingFontSize = @searchLargestFittingFont textToFit
        return largestFittingFontSize

  #: measuring

  calculateTextWidth: (text, overrideFontSize) ->
    return @measureText text, overrideFontSize

  #: fitting

  _setFittingFontSize: (theValue) ->
    if @fittingFontSize != theValue
      @fittingFontSize = theValue
      @_changed()

  #: drawing

  # The key of my back buffer: everything its pixels are a function of. My selection is its two
  # marks and the theme's two selection roles, my header line's ink is the headerLineRule role, and
  # my text's ink is my own colour or, while I hold none, my parent's answer or the defaultTextInk
  # role (_textInk; drawSelection, _drawHeaderUnderline and _drawTextLine read them as they paint,
  # as _backgroundFill reads a role I wear), so a changed selection, a changed role, or a parent's
  # changed answer re-renders me.
  #   My crop (textPossiblyCroppedToFit) is decided by the reflow that runs, after this key is taken,
  # whenever I show a buffer I was not already showing (a miss, or a twin's), so the key names the weight my fit is measured in itself, while it differs from the
  # weight I draw in (the canvas font names that one): a text whose fit weight moves re-renders,
  # and two texts that differ only in it never share a buffer. While the two agree it adds nothing,
  # so such a text keys its buffer exactly as a text with no fit weight of its own.
  #   Everything above is read from my fields; how my CODE paints them is not, so the key holds for
  # every text running my class's code, which a class edit flushes (WorldWdgt.noteCodeChanged). A text
  # holding code of its own adds that code's hash (_ownCodeKeySuffix).
  createBufferCacheKey: ->
    theme = WorldWdgt.theme
    @extent().toString() + "-" +
    @isPassword  + "-" +
    @displayCase  + "-" +
    @originallySetFontSize + "-" +
    @buildCanvasFontProperty() + "-" +
    @isHeaderLine + "-" +
    theme.headerLineRule.toString()  + "-" +
    @_textInk().toString()  + "-" +
    (@_backgroundFill()?.toString() ? "transp") + "-" +
    (if @backgroundTransparency? then @backgroundTransparency.toString() else "transp") + "-" +
    @text.length + ":" + @text + "-" +
    @textPossiblyCroppedToFit.length + ":" + @textPossiblyCroppedToFit + "-" +
    @startMark  + "-" +
    @endMark  + "-" +
    theme.textSelectionFill.toString()  + "-" +
    theme.textSelectionText.toString()  + "-" +
    @horizontalAlignment  + "-" +
    @verticalAlignment  + "-" +
    @fittingSpecWhenBoundsTooLarge  + "-" +
    @fittingSpecWhenBoundsTooSmall  + "-" +
    @fittingSpec  + "-" +
    @fittingSpecBoxWhichDimensionAdjusts +
    (if @fitBold? and @fitBold isnt !!@isBold then "-fitBold" + @fitBold else "") +
    @_lineBoxCacheKeySuffix() +
    @_itemShapeCacheKeySuffix() +
    @_ownCodeKeySuffix

  #: measuring

  # Where my text starts inside my box, along each axis: flush with the side of my text area it is
  # aligned to (my box less my item inset, THE ITEM SHAPE), or centred. The paint and the caret /
  # selection math (slotCoordinates, slotAt) both read these, so the caret always sits on the text
  # it edits.
  _textVerticalPosition: (heightOfText) ->
    inset = @_textInset().y
    switch @verticalAlignment
      when AlignmentSpecVertical.TOP
        inset
      when AlignmentSpecVertical.MIDDLE
        (@height() - heightOfText)/2
      when AlignmentSpecVertical.BOTTOM
        @height() - inset - heightOfText

  _textHorizontalPosition: (widthOfText) ->
    inset = @_textInset().x
    switch @horizontalAlignment
      when AlignmentSpecHorizontal.LEFT
        inset
      when AlignmentSpecHorizontal.CENTER
        @width()/2 - widthOfText/2
      when AlignmentSpecHorizontal.RIGHT
        @width() - inset - widthOfText


  #: drawing

  # Draw ONE complete line of text at (x, y) in my ink (_textInk, a key of my buffer too). StringWdgt's
  # single-line paint and TextWdgt's wrapped-lines loop both draw every line through here, so this is
  # where the invisible character goes (eliminateInvisibleCharacter): some fonts draw it, and the
  # SWCanvas fonts have no glyph for it at all.
  _drawTextLine: (backBufferContext, line, x, y) ->
    backBufferContext.fillStyle = @_textInk().toString()
    backBufferContext.fillText (@eliminateInvisibleCharacter line), x, y

  # MY INK, the ONE answer my line paint and my buffer's key both read: my own colour; while I hold
  # none, the ink my PARENT answers for me (its inkForChildText, a soft hook asked through ?(): a
  # desktop icon answers it for its caption, by whether it is the selected icon); else the theme's
  # defaultTextInk. The hook is the parent's, not mine, because the text that needs it is a plain
  # text with no class of its own to answer one (an icon's caption is a TextWdgt), and the ink is a
  # fact about its holder -- whether it is selected -- that only the holder knows; read here, at
  # paint, it lets a selection change re-render the text through its key and leaves no ink copied
  # into a text a save or a copy would carry.
  _textInk: ->
    @color ? @parent?.inkForChildText?(@) ? WorldWdgt.theme.defaultTextInk

  # The fill behind my text: my backgroundColor -- or, for a text that holds none of its own because
  # it wears a theme role until one is set on it, the role it answers (its _surfaceBackgroundFill, a
  # soft hook no plain text defines: Fizzytiles' code pane), read here as my buffer is keyed, sized
  # and filled, so a saved or duplicated text wears the look of the world it is painted in.
  _backgroundFill: ->
    @backgroundColor ? @_surfaceBackgroundFill?()

  # Shared by StringWdgt and TextWdgt (which extends StringWdgt): set the text
  # font/alignment on the freshly-created back-buffer context and, if a background
  # colour is set, fill it. Operates entirely within the caller's
  # useLogicalPixelsUntilRestore() scope. Kept byte-identical across both sites.
  _prepareTextBufferContext: (backBufferContext) ->
    backBufferContext.useLogicalPixelsUntilRestore()
    backBufferContext.font = @buildCanvasFontProperty()
    backBufferContext.textAlign = "left"
    backBufferContext.textBaseline = @_lineInkTextBaseline()

    # paint the background so we have a better sense of
    # where the text is fitting into.
    # This fillRect is passed logical pixels rather than actual pixels
    # (contrary to most direct canvas calls elsewhere in the codebase).
    # This is because it's inside the scope of the
    # "useLogicalPixelsUntilRestore()".
    # An ABSENT backgroundTransparency means fully opaque (Widget's class-level default
    # is 1) — never hand the canvas an undefined. `ctx.globalAlpha = undefined` is an invalid
    # assignment that HTML5 says to IGNORE, but SWCanvas stores it raw, and some engine
    # builds then composite the fill at NaN coverage: the specified backgroundColor
    # silently paints NOTHING, with no error anywhere. Belt-and-braces since the two
    # constructors that used to leave the field undefined were fixed (TextWdgt/SimpleTextWdgt),
    # because the failure mode is invisible rather than loud.
    # Dressed as an item (THE ITEM SHAPE) the fill is the item's rounded block, its corners left
    # clear in the buffer, so the page under it shows there; otherwise it is the whole square box.
    background = @_backgroundFill()
    if background
      backBufferContext.save()
      backBufferContext.fillStyle = background.toString()
      backBufferContext.globalAlpha = @backgroundTransparency ? 1
      cornerRadii = @_itemShape()?.cornerRadii
      if cornerRadii?
        backBufferContext.fillRoundRect 0, 0, Math.round(@width()), Math.round(@height()), cornerRadii
      else
        backBufferContext.fillRect  0,
            0,
            Math.round(@width()),
            Math.round(@height())
      backBufferContext.restore()


  # Shared by StringWdgt and TextWdgt: draw the "header line" — two horizontal
  # rule segments flanking the text, through the middle of the line box (its bottom less half its
  # pitch). The geometry values are passed in because each call site computes them its own way
  # (single fitting line here vs one wrapped line in TextWdgt), so only the
  # drawing itself is factored out (honouring the TODO in TextWdgt._createRefreshOrGetBackBuffer).
  # The rule runs across my text area (my box less my item inset: the whole box when I wear no
  # shape), broken at least 5 px either side of the text, and a segment with no length left in that
  # span (text at or near an end of it) is not drawn: there it could only cover pixels outside the span.
  # The rule fills WHOLE pixels at every density, as chrome does: 1 px tall, its centre on a pixel
  # row's centre -- the half-pixel just above the middle when the middle falls between two rows (an
  # even pitch), where a 1-px line would cover half of each and a non-AA rasterizer one row or, at a
  # float tie, none -- and its ends on pixel edges, the gap round the text widened to the next one;
  # drawn with strokeLine, the one crisp spelling of a straight segment
  # (docs/architecture/integer-pixel-placement-and-sizing.md §7).
  # Its ink is the headerLineRule role, read here (and in my buffer's key).
  _drawHeaderUnderline: (backBufferContext, lineBottom, pitch, textHorizontalPosition, widthOfText) ->
    spanLeft = @_textInset().x
    spanRight = @width() - spanLeft
    y = Math.ceil(lineBottom - pitch / 2) - 0.5
    leftEnd = Math.floor textHorizontalPosition - 5
    rightStart = Math.ceil textHorizontalPosition + widthOfText + 5
    backBufferContext.strokeStyle = WorldWdgt.theme.headerLineRule.toString()
    if leftEnd > spanLeft
      backBufferContext.strokeLine spanLeft, y, leftEnd, y
    if rightStart < spanRight
      backBufferContext.strokeLine rightStart, y, spanRight, y


  # no changes of position or extent should be
  # performed in here
  _createRefreshOrGetBackBuffer: ->

    cacheKey = @createBufferCacheKey()
    cacheHit = world.cacheForImmutableBackBuffers.get cacheKey
    # A buffer I am already showing needs nothing. Any other -- one I paint now, or one a TWIN painted (a text
    # of my key: everything the pixels are a function of), whose reflow ran on the twin and never on me -- is
    # met reflowed, so my fit and my crop are mine for every reader of them (slotAt, slotCoordinates, the
    # caret), and the caret is told, since the text it sits on changed.
    return @backBuffer if cacheHit? and @backBuffer is cacheHit

    # public-call-sanctioned: reflowText is a public text method macros call (see _sizeToTextAndDisableFittingInMyParentsArrangeNoSettle).
    @reflowText()
    world.caret?.noteTextChanged()
    return @backBuffer = cacheHit if cacheHit?

    text = @textPossiblyCroppedToFit
    # Initialize my surface property.
    # If don't have to paint the background then the surface is just as
    # big as the text - which is likely to be smaller than the whole widget
    # (because it needs to fit in both height and width, it's likely that
    # it's gonna be smaller in one of the two dimensions).
    # If, on the other hand, we have to paint the background then the surface is
    # as big as the whole widget,
    # so potentially we could be wasting some space as the string might
    # be really small so to fit, say, the width, while a lot of height of
    # the widget could be "wasted" in memory.
    # Text standing inset (an item, THE ITEM SHAPE) is not at the surface's
    # top-left either, so it takes the whole widget too.
    widthOfText = @calculateTextWidth text
    heightOfText = @linePitch @fittingFontSize
    if @_backgroundFill()? or
     @verticalAlignment != AlignmentSpecVertical.TOP or
     @horizontalAlignment != AlignmentSpecHorizontal.LEFT or
     @fittingSpecWhenBoundsTooLarge == FittingSpecTextInLargerBounds.FLOAT or
     !@_textInset().isZero()
      width = @width()
      height = @height()
    else
      width = widthOfText
      height = heightOfText

    canvas = HTMLCanvasElement.createOfPhysicalDimensions (new Point width, height).scaleBy ceilPixelRatio

    backBufferContext = canvas.getContext "2d"

    @_prepareTextBufferContext backBufferContext


    # my one line's box, placed by my vertical alignment, and the y its text is drawn at in it
    lineTop = @_textVerticalPosition heightOfText
    textVerticalPosition = lineTop + @_lineInkOffset @fittingFontSize
    textHorizontalPosition = @_textHorizontalPosition widthOfText

    # NB: no SHADOW is baked into this buffer. A text widget's shadow is the
    # unified widget drop-shadow (see Widget.coffee "How the shadow painting
    # works" + addShadow); a per-glyph shadowOffset/shadowColor route is
    # deliberately not used here.
    @_drawTextLine backBufferContext, text, textHorizontalPosition, textVerticalPosition

    # header line
    if @isHeaderLine
      @_drawHeaderUnderline backBufferContext, lineTop + heightOfText, heightOfText, textHorizontalPosition, widthOfText




    @drawSelection backBufferContext

    @backBuffer = new BackBuffer canvas, backBufferContext
    world.cacheForImmutableBackBuffers.set cacheKey, @backBuffer
    return @backBuffer

  # Draw the selection. This is done by re-drawing the
  # selected text, one character at the time, just with
  # a background rectangle.
  #
  # TODO would really benefit from some batching, it's often the
  # case that entire lines can be done in one shot instead of doing
  # them char by char. It's not just the painting that is slow, it's
  # also the slot coordinates calculations that become quite taxing done
  # this way. I profiled this, just see how highlighting gets slower
  # and slower as selection gets longer.
  #
  # One plate per selected CHARACTER (TextSlots), however many code units it is, and each plate spans
  # its whole line box (slotCoordinates answers the box's top), so a selection over several lines has
  # no gaps between them.
  #   The look is the theme's, read here as I paint (so a saved or duplicated text wears the look of
  # the world it is painted in): the plate textSelectionFill, the character on it textSelectionText
  # -- a solid accent plate with paper text. The plate must stay OPAQUE: each one is a pixel wider
  # than its character's advance, so neighbouring plates overlap, and a translucent plate would show
  # every overlap as a darker seam.
  drawSelection: (backBufferContext) ->
    startSlot = @firstSelectedSlot()
    return unless startSlot?
    endSlot = @lastSelectedSlot()
    plateFill = WorldWdgt.theme.textSelectionFill.toString()
    characterInk = WorldWdgt.theme.textSelectionText.toString()
    for [from, to] in TextSlots.spansOf @text.slice startSlot, endSlot
      p = @slotCoordinates(startSlot + from).subtract @position()
      c = @eliminateInvisibleCharacter @textPossiblyCroppedToFit.slice startSlot + from, startSlot + to
      backBufferContext.fillStyle = plateFill
      backBufferContext.fillRect p.x, p.y, Math.ceil(@measureText c) + 1, @linePitch @fittingFontSize
      backBufferContext.fillStyle = characterInk
      backBufferContext.fillText c, p.x, p.y + @_lineInkOffset @fittingFontSize
    
  
  #: measuring
  slotCoordinates: (slot) ->
    # PURE geometry: the position point of the given index ("slot") -- no side effects.
    # (used to fire one here; moved to handOffToPopoutEditorIfOverflowing -- see docs/archive/layout-system-architecture-assessment.md.)

    # answer the position point of the given index ("slot"): its boundary, at the top of my line
    # box (caretTopLeftAt moves it down to the caret box's top; a caret stands just right of it),
    # measured on my text as it SHOWS -- a password's asterisks, a display case's capitals -- which is
    # as long as my stored text, slot for slot (transformTextOneToOne)
    text = @transformTextOneToOne @text

    # let's be defensive and check that the
    # slot is in the right interval
    checkedSlot = Math.min Math.max(slot, 0), text.length
    if slot != checkedSlot
      alert "something wrong - slot is out of range"
    slot = checkedSlot

    xOffset = Math.ceil @calculateTextWidth text.substring 0, slot
    x = @left() + xOffset
    y = @top()

    widthOfText = @calculateTextWidth text

    textVerticalPosition = @_textVerticalPosition @linePitch @fittingFontSize
    textHorizontalPosition = @_textHorizontalPosition widthOfText

    x += textHorizontalPosition
    y += textVerticalPosition

    new Point x, y

  # THE SLOT OF `line` NEAREST xPosition, the hit test of a press. `line` is shown text (a password's
  # asterisks, a display case's capitals, a crop's ellipsis) standing at lineStartSlot of my text; its
  # characters are my STORED text's (TextSlots), each measured as it SHOWS, and the press picks the nearer
  # boundary of the character it falls in (the later one on a tie). A press past the line's last character
  # answers the line's end, which my caller states: the end of my one line as it shows, a wrapped line's
  # invisible break for TextWdgt's. Every answer is a slot of my stored text (TextSlots.slotAtOrBefore): a
  # crop's ellipsis stands for characters longer than itself, and a wrapped line's break can be one character
  # with what precedes it (a "\r\n").
  slotAtSingleLineString: (xPosition, line, lineStartSlot = 0, lineEndSlot = lineStartSlot + line.length) ->
    slotAt = (offset) => TextSlots.slotAtOrBefore @text, offset
    widthOfText = @calculateTextWidth line
    x = xPosition - (@_textHorizontalPosition widthOfText) - @left()
    return slotAt lineEndSlot if x >= widthOfText
    left = 0
    for [from, to] in TextSlots.spansOf @text.slice lineStartSlot, lineStartSlot + line.length
      right = left + @calculateTextWidth line.slice from, to
      return slotAt lineStartSlot + (if x - left < right - x then from else to) if right > x
      left = right
    slotAt lineEndSlot

  pointIsAboveFirstLine: (aPoint) ->
    textVerticalPosition = @_textVerticalPosition @linePitch @fittingFontSize

    if aPoint.y - @top() < textVerticalPosition
      return 0

    return false

  pointIsUnderLastLine: (aPoint) ->
    textVerticalPosition = @_textVerticalPosition(@linePitch @fittingFontSize) + @linePitch(@fittingFontSize)

    # if pointer is below the line, the slot is at
    # the end of my one line (endOfLine).
    if (aPoint.y - textVerticalPosition) - @top() > @linePitch @fittingFontSize
      return @endOfLine()

    return false

  # a point in my padding picks from the nearest point of my text area (_pointTakenOutOfPadding)
  slotAt: (aPoint) ->
    aPoint = @_pointTakenOutOfPadding aPoint
    if (isPointBeforeFirstLine = @pointIsAboveFirstLine aPoint) != false
      return isPointBeforeFirstLine

    if (isPointUnderLastLine = @pointIsUnderLastLine aPoint) != false
      return isPointUnderLastLine

    return @slotAtSingleLineString aPoint.x, @textPossiblyCroppedToFit
  
  # my one line has no line above or below: Up goes to its start and Down to its end, whatever the column the
  # caret's vertical run keeps (TextWdgt's pair reads it)
  upFrom: (slot, columnSlot) ->
    @startOfLine()

  downFrom: (slot, columnSlot) ->
    @endOfLine()
  
  startOfLine: ->
    # answer the first slot (index) of the line for the given slot
    0
  
  # the slot at the end of my one line as it SHOWS: my text's end, or, where a crop ends me in an ellipsis,
  # the slot where the ellipsis stands, which is never inside a character it hides (TextSlots.slotAtOrBefore)
  endOfLine: ->
    TextSlots.slotAtOrBefore @text, @textPossiblyCroppedToFit.length

  #: menus

  fontSizePopout: (menuItem)->
    @prompt menuItem.parent.promptTitleAsking("font\nsize:"), @, "setFontSizeFromText",
      defaultContents: @originallySetFontSize.toString()
      floorNum: 6
      ceilingNum: 500
      isRounded: true

  # My text in a prompt of its own, opened by a person (the "Edit…" row, and an edit of me while I do
  # not show whole: edit), opening with all of it selected, as a prompt a person opens does
  # (Widget.prompt), so typing replaces it.
  editPopout: (menuItem)->
    if menuItem?
      title = menuItem.parent.promptTitleAsking "edit:"
    else
      title = "edit:"
    @prompt title, @, "setText", @_myTextPromptOptions()

  # THE OPTIONS OF MY TEXT'S PROMPT, whose OK sets my text (setText): the one statement of them, for a
  # person's opening of it (editPopout) and for the hand-off of typing that stopped fitting
  # (handOffToPopoutEditorIfOverflowing), which says so (opts.continuesTyping, Widget.prompt's: the
  # prompt's caret at the end of my text, nothing selected).
  _myTextPromptOptions: (opts = {}) ->
    defaultContents: @text
    floorNum: 6
    isRounded: true
    continuesTyping: opts.continuesTyping

  #: style

  # PUBLIC: I am set in the font named `theNewFontName`, one every fonts menu offers (isOfferedFont: the font
  # tools' act and a fonts menu's rows; read back by currentFontName). A font no fonts menu offers is refused in
  # words, as a sheet's cell refuses it (SimpleSpreadsheetWdgt.setCellStyle); a name that is no string is a
  # mistake in the call, an Error. SELF-SETTLES via the single @_settleLayoutsAfter, like the other text setters.
  # thin-wrap-exempt: judges a program's argument before its settle, throwing its refusal or its Error; the core
  #   it settles over is the font's writer for code holding a settle already, which hands it no such argument
  # scripting API
  setFontName: (theNewFontName) ->
    throw new Error "setFontName: a font's name is a string, not #{theNewFontName}"  unless typeof theNewFontName is "string"
    throw new Refusal "Not a font the\nfonts menu offers"  unless StringWdgt.isOfferedFont theNewFontName
    @_settleLayoutsAfter => @_setFontNameNoSettle theNewFontName

  # The NON-settling core of setFontName. The public setFontName self-settles over this; low-level code
  # that changes a text's font inside a settle it already holds reaches the core directly (cores call
  # cores). A text that is BUILT in a font takes it as a role at construction instead (`fontRole`).
  _setFontNameNoSettle: (theNewFontName) ->
    if @fontName != theNewFontName
      @fontName = theNewFontName
      @_changed()
      # ANNOUNCE it, so every open fonts menu re-ticks — this one, another copy, or one left open
      # while a script changed the font. markNonValueChange rather than markStale: my font is not my
      # VALUE (my value is my text), and saying otherwise would re-deliver my text along my wire.
      world.dataflow.markNonValueChange @
      world.noteStyleChanged @   # ... and my font is my style (see setHorizontalAlignment)
    @_reflowContainedTextThenInvalidateLayout()

  #: menus

  # what a reflecting menu row reads to decide whether it is the ticked one
  # (MenuRowReflectionSpec.readerName); the font a program set (setFontName), read back
  # scripting API
  currentFontName: -> @fontName

  # ONE READER PER STATE: what a program reads my weight, my slant, my font and my alignment back by, and what
  # my text menu's own rows tick on (_addTextMenuEntries: my header line, my mask, my vertical alignment and my
  # fitting; the rows of a text COMMAND -- bold, italic, the font, a horizontal alignment -- are built from the
  # command's row and tick on what it reads, CommandCatalog.addRowTo). Each is announced where it changes: the
  # three rows of an alignment axis share their axis's reader, each ticked at its own value. A weight, slant,
  # header line or mask never set answers false, not undefined, so a row's comparison to true holds. Here: am I
  # drawn bold (setBold)?
  # scripting API
  drawsBold: -> !!@isBold
  # am I drawn italic (setItalic)?
  # scripting API
  drawsItalic: -> !!@isItalic
  drawsHeaderLine: -> !!@isHeaderLine
  hidesCharacters: -> !!@isPassword
  # where my text stands between my edges, an AlignmentSpecHorizontal (alignLeft, alignCenter, alignRight)
  # scripting API
  currentHorizontalAlignment: -> @horizontalAlignment
  currentVerticalAlignment: -> @verticalAlignment
  currentFittingWhenBoundsTooLarge: -> @fittingSpecWhenBoundsTooLarge
  currentFittingWhenBoundsTooSmall: -> @fittingSpecWhenBoundsTooSmall

  # THE FONTS A FONTS MENU OFFERS, in menu order, each stack paired with the label it shows — ONE list
  # for every fonts menu (the one my menu's font row opens and the one the text toolbar's font cell opens, both
  # built from the font command's row, which names me: CoreCommands), so the menus are built by iterating it
  # rather than by hand-numbered rows.
  # NB the "Treby" label intentionally differs from its trebuFontStack property name.
  @fontStackMenuEntries: ->
    [
      [ @::justArialFontStack, "Arial"   ]
      [ @::timesFontStack,     "Times"   ]
      [ @::georgiaFontStack,   "Georgia" ]
      [ @::garamoFontStack,    "Garamo"  ]
      [ @::helveFontStack,     "Helve"   ]
      [ @::verdaFontStack,     "Verda"   ]
      [ @::trebuFontStack,     "Treby"   ]
      [ @::heavyFontStack,     "Heavy"   ]
      [ @::monoFontStack,      "Mono"    ]
    ]

  # Is `fontName` a font every fonts menu offers (fontStackMenuEntries)? What a sheet's cell may be set
  # in (SimpleSpreadsheetWdgt.setCellStyle).
  @isOfferedFont: (fontName) ->
    fontName in (fontStack for [ fontStack ] in @fontStackMenuEntries())

  # My menu: the base's entries, my text rows, then the ONE connection block every controller ends
  # its menu with (ControllerWdgt._addTargetConnectionMenuEntries) — on every page, since what a
  # text can connect to does not depend on which HTML file booted the world.
  #   ⚠ The block closes the menu, so a subclass adds its rows by extending _addTextMenuEntries;
  # rows appended after this method's super would land below it.
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @_addTextMenuEntries menu
    @_addTargetConnectionMenuEntries menu

  # My text rows: content, font, style, then alignment and fitting
  # (_addAlignmentAndFittingMenuEntries). TextWdgt extends them with its own. Every one of them edits
  # me, so content in VIEW mode (sitsInViewModeContent) offers none of them: it refuses restyling
  # from my menu as it does from the editing tools (WorldWdgt.editableEditorFocus). A menu built in
  # edit mode and left open across a flip greys them instead (_editingRowEnablement).
  #   THE ROWS OF A TEXT COMMAND -- the font, bold, italic, and below the three alignments -- ARE THE COMMAND'S
  # ROW, asked of me (CommandCatalog.addRowTo): the words, the act, the tick and the font's menu of values are the
  # ones the toolbar's cell of that command has, read from the one row that states the command (CoreCommands).
  _addTextMenuEntries: (menu) ->
    return if @sitsInViewModeContent()
    editable = @_editingRowEnablement()
    menu.addLine()
    menu.addMenuItem "Edit…", @, "editPopout", toolTip: "set this String's\ncontent", enablement: editable
    menu.addMenuItem "Font size…", @, "fontSizePopout", toolTip: "set this String's\nfont point size", enablement: editable

    CommandCatalog.addRowTo menu, "change font", @, enablement: editable

    # a STATE is drawn as a TICK, never typed into a label (owner ruling 2026-11-18): each row keeps ONE label
    # whatever my state, and SHOWS the state through its reflection (a command's row through the command's own
    # state; a row of mine through MenuRowReflectionSpec.tickWhen over one reader per state), so a menu left open
    # re-ticks as the state changes by any route
    CommandCatalog.addRowTo menu, "bold", @, enablement: editable
    CommandCatalog.addRowTo menu, "italic", @, enablement: editable
    menu.addMenuItem "Header line", @, "toggleHeaderLine",
      reflection: MenuRowReflectionSpec.tickWhen @, "drawsHeaderLine", true, "Header line"
      enablement: editable
    menu.addMenuItem "Hide characters", @, "toggleIsPassword",
      reflection: MenuRowReflectionSpec.tickWhen @, "hidesCharacters", true, "Hide characters"
      enablement: editable

    @_addAlignmentAndFittingMenuEntries menu

  # my rows placing my text in my box -- alignment, then fitting -- the rest of my text rows
  # (_addTextMenuEntries), and so offered only where I may be edited, and enabled only while I may
  # (_editingRowEnablement). Every alignment is offered, the current one ticked: the three rows of the horizontal
  # axis are the three alignment commands' (each lit at its own value of my one alignment), the three of the
  # vertical axis read that axis's ONE reader, each ticked at its own value.
  _addAlignmentAndFittingMenuEntries: (menu) ->
    editable = @_editingRowEnablement()
    menu.addLine()
    CommandCatalog.addRowTo menu, "align left", @, enablement: editable
    CommandCatalog.addRowTo menu, "align center", @, enablement: editable
    CommandCatalog.addRowTo menu, "align right", @, enablement: editable

    menu.addLine()
    menu.addMenuItem "Align top", @, "alignTop",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentVerticalAlignment", AlignmentSpecVertical.TOP, "Align top"
      enablement: editable
    menu.addMenuItem "Align middle", @, "alignMiddle",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentVerticalAlignment", AlignmentSpecVertical.MIDDLE, "Align middle"
      enablement: editable
    menu.addMenuItem "Align bottom", @, "alignBottom",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentVerticalAlignment", AlignmentSpecVertical.BOTTOM, "Align bottom"
      enablement: editable

    menu.addLine()
    menu.addMenuItem "Expand to fill", @, "togglefittingSpecWhenBoundsTooLarge",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentFittingWhenBoundsTooLarge", FittingSpecTextInLargerBounds.SCALEUP, "Expand to fill"
      enablement: editable
    menu.addMenuItem "Shrink to fit", @, "togglefittingSpecWhenBoundsTooSmall",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentFittingWhenBoundsTooSmall", FittingSpecTextInSmallerBounds.SCALEDOWN, "Shrink to fit"
      enablement: editable

  # WHEN MY EDITING ROWS ACT: the enablement every menu row that edits me carries (my text rows, my
  # Fonts menu's, TextWdgt's "Soft wrap"): enabled exactly while I do not sit in content in view
  # mode -- the question that leaves those rows out of a menu built there (_addTextMenuEntries). A
  # menu built in edit mode and left open (pinned) across a flip of the content around me greys
  # them, and they refuse their press, as the editing tools dim and refuse
  # (WorldWdgt.editableEditorFocus). The flip is not mine, so no edge from me carries it: the world
  # announces every flip (WorldWdgt.noteEditModeChanged), and it is the rows' announcer.
  #   About MYSELF only: a widget standing in a toolbar, which is born locked, answers
  # sitsInViewModeContent true too, so this is never the enablement of a row acting on another.
  _editingRowEnablement: ->
    MenuRowReflectionSpec.enabledWhile @, "sitsInViewModeContent", false, announcedBy: world


  #: fitting

  # EVERY STATE MY MENU'S ROWS TICK ON is ANNOUNCED where it changes (world.dataflow.markNonValueChange, as
  # _setFontNameNoSettle does: the state is not my VALUE, so it re-delivers nothing along a wire), so every row
  # showing it re-ticks, whichever route changed it -- a menu's row, a toolbar's tool, a script. DARK when nobody
  # watches.
  togglefittingSpecWhenBoundsTooSmall: ->
    @fittingSpecWhenBoundsTooSmall = not @fittingSpecWhenBoundsTooSmall
    @_changed()
    world.dataflow?.markNonValueChange @
    world.stopEditing()

  togglefittingSpecWhenBoundsTooLarge: ->
    world.stopEditing()
    @fittingSpecWhenBoundsTooLarge = not @fittingSpecWhenBoundsTooLarge
    @_changed()
    world.dataflow?.markNonValueChange @


  #: style

  # weight and slant are my style: see setHorizontalAlignment for who mirrors it.
  # PUBLIC: I am drawn bold, or not (`bold`, true or false: the bold tool's act, which flips what I draw now;
  # read back by drawsBold). The weight my fit is measured in (fitBold) stays what it is. A `bold` that is
  # neither is a mistake in the call, an Error.
  # thin-wrap-exempt: judges a program's argument before its settle, throwing its Error, and tells the world my
  #   style moved inside it; the core is my weights' one writer, a frame's title weights included, which tell no one
  # scripting API
  setBold: (bold) ->
    throw new Error "setBold: bold is true or false, not #{bold}"  unless typeof bold is "boolean"
    @_settleLayoutsAfter =>
      @_setBoldNoSettle bold, @fitBold
      world.noteStyleChanged @

  # The NON-settling core of a weight change: my two weights set -- `bold` the one I draw in,
  # `fitBold` the one my fit is measured in (fitBold; undefined measures me in `bold`) -- my repaint
  # (my canvas font and, while it differs from it, my fit's weight are keys of my back buffer) and
  # my contained-text re-fit. Code that sets a text's weights inside a settle or a pass it already
  # holds reaches it directly (cores call cores): a frame's title takes the weights its frame's look
  # names (FrameBarWdgt._setTitleWeightNoSettle). The two weights I already have are a no-op, and a
  # fit weight is written only when it moves, so a text that never had one keeps the class's.
  # Answers whether either weight moved: a caller whose layout reads my measure re-arranges only
  # then.
  _setBoldNoSettle: (bold, fitBold) ->
    bold = !!bold
    fitBold = !!fitBold if fitBold?
    return false if !!@isBold is bold and @fitBold is fitBold
    @isBold = bold
    @fitBold = fitBold unless @fitBold is fitBold
    @_changed()
    @_reflowContainedTextThenInvalidateLayout()
    # announced here, the one writer of my weight: a frame re-weighting its title reaches it too, sometimes inside a
    # layout pass (DataflowEngine's header allows a non-value announcement there)
    world.dataflow?.markNonValueChange @
    true

  # PUBLIC: I am drawn italic, or not (`italic`, true or false: the italic tool's act; read back by
  # drawsItalic). Already so, nothing moves and no one is told. An `italic` that is neither is a mistake in the
  # call, an Error.
  # scripting API
  setItalic: (italic) ->
    throw new Error "setItalic: italic is true or false, not #{italic}"  unless typeof italic is "boolean"
    @_settleLayoutsAfter =>
      return if !!@isItalic is italic
      @isItalic = italic
      @_changed()
      world.noteStyleChanged @
      world.dataflow?.markNonValueChange @
      @_reflowContainedTextThenInvalidateLayout()

  # THE COLOUR I AM WRITTEN IN becomes `color` (a Color; none changes nothing): the verb a colour swatch
  # calls on the text in its reach (DrawingInkButtonWdgt). My colour is my style, as my font and my
  # weight are, but nothing mirrors it, so no one is told.
  setTextColor: (color) ->
    @setColor color  if color?
    return

  toggleHeaderLine: ->
    @isHeaderLine = not @isHeaderLine
    @_changed()
    world.dataflow?.markNonValueChange @

  toggleIsPassword: ->
    world.stopEditing()
    @_settleLayoutsAfter =>
      @isPassword = not @isPassword
      @_changed()
      world.dataflow?.markNonValueChange @
      @_reflowContainedTextThenInvalidateLayout()

  #: drawing

  _changed: ->
    super
    world.caret?.noteTextChanged()

  #: fitting

  # adjust the data models behind the text. E.g.
  # is it going to be shown as cropped? What size
  # is it going to be? How is the text broken down
  # into rows?
  # this method doesn't draw anything.
  reflowText: ->
    @_synchroniseTextAndActualText()
    # FIT_BOX_TO_TEXT sizes the BOX to the text at the SET font size (see
    # TextWdgt::_reLayoutSelf), so the font must NOT be scaled — render at
    # @originallySetFontSize. We must skip _fitToExtent here because its
    # scale-up/scale-down search is broken FOR this mode: the FIT_BOX_TO_TEXT
    # render leaks force every fit-measurement to @originallySetFontSize, so
    # searchLargestFittingFont sees "every candidate size fits" and returns the
    # MAXIMUM (a giant font). SimpleTextWdgt sidesteps this because its ctor
    # pins fittingSpecWhenBoundsTooLarge = FLOAT (no scale-up search); a bare
    # TextWdgt defaults to SCALEUP, so the mode itself must force the set size.
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      @_setFittingFontSize @originallySetFontSize
    else
      @_setFittingFontSize @_fitToExtent()

  # Make "the BOX sizes itself to the TEXT" behaviour for chrome labels (menu
  # items, menu headers, tooltips, plain buttons). The default model does the
  # OPPOSITE — it fits the TEXT into a FIXED box and never resizes its own extent
  # (see the FITTING MODEL comment above) — so a freshly-built label is the 50×40
  # Widget default, not the width of its text. Chrome layout reads @label.extent()
  # right after construction to size its container, so each such label must
  # instead make its OWN extent track the text. This helper does that:
  #   - pin fittingSpecWhenBoundsTooLarge = FLOAT  → never grow the font;
  #   - pin fittingSpecWhenBoundsTooSmall = SCALEDOWN → never ellipsise the text
  #     and never pop the "edit:" PromptWdgt (that is gated on == CROP, see
  #     handOffToPopoutEditorIfOverflowing) and, since the box ends up == the text, never shrink it;
  #   - measure the text at its set font size and resize the box to it.
  # With box == text the "bounds too small" branch is unreachable, so neither
  # cropping, the edit-prompt, nor any font scaling ever fires — i.e. it draws
  # the text at its exact set size.
  # (TextWdgt overrides the hug with a multi-line, soft-wrap-off variant.)
  # PUBLIC self-settling entry for STANDALONE callers (a tick toggle on an open menu, a header/tooltip
  # build on an orphan). The IN-SETTLE callers -- _setTextNoSettle, _setFontSizeNoSettle, the chrome
  # builders -- call _sizeToTextAndDisableFittingNoSettle DIRECTLY, and a label button's _createLabel the
  # hug-only variant below, because a single self-settle reached mid-pass/mid-settle re-enters the flush
  # guard and THROWS. That throw is the wanted discipline (it surfaces a mis-routed caller); an absorbing
  # batch settler would silently swallow it.
  # Returns @ (the core ends with @) so callers can chain -- several macros do
  # `s = (new StringWdgt ...).sizeToTextAndDisableFitting()` then `world.add s`.
  sizeToTextAndDisableFitting: ->
    @_settleLayoutsAfter => @_sizeToTextAndDisableFittingNoSettle()

  # The box-hug, minus the settle: hug my box to my text, then tell my managing parent. A chrome label is a
  # freefloating child laid out by its managing container (button/menu centres it in _reLayoutSelf); the
  # generic _reFitContainer seam can't reach a non-scroll/stack container and a freefloating child doesn't
  # climb, so schedule the managing parent's re-lay explicitly, through the phase-valve
  # (_scheduleRelayoutRespectingPhase): off-pass it invalidates the parent and the enclosing settle flushes
  # it; in-pass, where a climbing _invalidateLayout throws, it enqueues just the parent, which the walk
  # re-lays in this same flush -- nothing else promises that an arrange of the parent follows. This is the
  # hug for every caller but one (the variant below names it); TextWdgt overrides only the hug, so this one
  # tail serves both classes.
  _sizeToTextAndDisableFittingNoSettle: ->
    @_sizeToTextAndDisableFittingInMyParentsArrangeNoSettle()
    @parent?._scheduleRelayoutRespectingPhase()
    @  # return self so the public wrapper is chainable (macros do `(new StringWdgt …).sizeToTextAndDisableFitting()`)

  # The box-hug ALONE, telling my parent nothing -- for the one caller that builds me for my parent's
  # arrange, which places me next: my parent building its label (LabelButtonWdgt._createLabel,
  # MenuItemWdgt._createLabel) in its own _reLayoutSelf, or in a relabel that schedules that arrange itself
  # (LabelButtonWdgt._setLabelNoSettle), and reading my extent right after to centre or place me and, as a
  # menu row, to size itself. Remembers the box-hugs-text mode (autoSizeBoxToText) so a later setText
  # (editing a button label in place) keeps the box tracking the text instead of cramming the new text into
  # the stale box. The box is the text's extent plus my item inset at each side (none when I wear no item shape).
  #   ⚠ THE CONSTRAINT: call this only where my parent's arrange is already under way or already owed, with
  # that arrange placing me -- that is what makes the missing schedule safe; every other caller takes the core above.
  # The core is wrong there, not merely redundant: once my parent's _reLayout has marked it fixed
  # (LabelButtonWdgt._reLayout runs the base arrange, which does, and only then _reLayoutSelf ->
  # _createLabel), the in-pass enqueue leaves my parent invalid and the walk re-lays it a SECOND time in
  # that flush -- a depth-0 re-visit, which the standing revisit gate (Fizzygum-tests/scripts/
  # revisit-gate.js, baseline EMPTY) fails on.
  _sizeToTextAndDisableFittingInMyParentsArrangeNoSettle: ->
    @autoSizeBoxToText = true
    # my fitting, which my menu's rows tick on, is announced where it changes (as every writer of it does)
    fittingChanges = @fittingSpecWhenBoundsTooLarge isnt FittingSpecTextInLargerBounds.FLOAT or @fittingSpecWhenBoundsTooSmall isnt FittingSpecTextInSmallerBounds.SCALEDOWN
    @fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.FLOAT
    @fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.SCALEDOWN
    world.dataflow?.markNonValueChange @ if fittingChanges
    measuredWidth = @calculateTextWidth (@transformTextOneToOne @text), @originallySetFontSize
    widthOfText = Math.max (Math.ceil measuredWidth), 1
    heightOfText = @linePitch @originallySetFontSize
    inset = @_textInset()
    @__commitExtent new Point widthOfText + 2 * inset.x, heightOfText + 2 * inset.y
    # public-call-sanctioned: reflowText is a public text method — macros call it directly
    # (macroBoxTransparencyAndColorChanging), so it stays public; consciously reused by this hug.
    @reflowText()

  # ── Contained-text (FIT_BOX_TO_TEXT) edit: the re-fit core ───────────────────
  # The NON-settling re-fit behind the six text-property setters (setText / setFontSize
  # / setFontName / setBold / setItalic / toggleIsPassword) and the display case: the ONE
  # seam every change of my letters ends at.
  # A FIT_BOX_TO_TEXT widget re-flows its box to the new text measure (_reLayoutSelf)
  # and, ONLY if the box actually changed size, invalidates its tracking container so it
  # re-fits (@parent._invalidateLayout, the uniform dirty-tree climb). An edit that leaves the
  # measure unchanged needs no redundant up-then-down container re-fit. For a bare StringWdgt the
  # base Widget::_reLayoutSelf is empty (box-to-text sizing lives in
  # TextWdgt::_reLayoutSelf), so the gated body is a no-op. TextWdgt overrides the seam: while
  # its box follows its letters (boxFollowsItsLetters) it hugs its box to them here instead.
  _reflowContainedTextThenInvalidateLayout: ->
    return unless @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
    extentBefore = @extent()
    @_reLayoutSelf()
    @parent?._invalidateLayout() unless @extent().equals extentBefore   # (property sub-seam deletion) invalidate the container BARE (no freefloating trigger)

  #: accessing

  # The NON-settling core of setText: apply a text change IN PLACE -- re-hug the box if this
  # is a box-hugs-text chrome label, notify any connection target, and re-fit if contained-text
  # -- WITHOUT settling layouts. The public setText wraps this in its single self-settler; callers
  # that must set text WITHOUT opening a settle -- because they run INSIDE another settle or a
  # LAYOUT PASS -- call this directly ("cores call cores"): structural re-titles (FrameWdgt.
  # _addNoSettle / _setEmptyWindowLabelNoSettle), layout code (AxisWdgt._reLayout's tick labels),
  # menu re-ticking (MenuItemWdgt._rereadReflectionNoSettle). The
  # change rides the enclosing settle / the frame's recalculateLayouts. The stringFieldWidget
  # decoding is setText-specific and stays in setText (these callers pass plain text, so the core
  # needs none).
  _setTextNoSettle: (theTextContent) ->
    theNewText = theTextContent + ""
    if @text != theNewText
      # other widgets might send something like a
      # number or a color so let's make sure we
      # convert to a string.
      # public-call-sanctioned: clearSelection is the public text-selection method (driven
      # cross-object by the caret machinery) — settle-free, consciously reused by this core.
      @clearSelection()
      @text = theNewText
      @checkIfTextContentWasModifiedFromTextAtStart()
      @_synchroniseTextAndActualText()
      # chrome labels (menu items, button captions, …) keep their box hugging the
      # text on every edit; without this the new text would be crammed/scaled into
      # the box sized to the OLD text. Generic StringWdgts leave the flag off and
      # keep their fixed box.
      if @autoSizeBoxToText
        # _setTextNoSettle always runs inside an enclosing settle → the NoSettle core (the public
        # self-settling wrapper would re-enter the flush guard and throw).
        @_sizeToTextAndDisableFittingNoSettle()
      @_changed()
      # a parent that lays itself out from my text is told it changed (a desktop icon sizes its
      # caption's plate from the caption's lines: WidgetHolderWithCaptionWdgt); every other parent
      # has no such reaction
      @parent?._reactToChildTextChanged? @
    @updateTarget()
    @_reflowContainedTextThenInvalidateLayout()

  # This is also invoked for example when you take a slider
  # and set it to target this.
  #
  # SELF-SETTLES via the single @_settleLayoutsAfter -- the ordinary self-settling-setter convention.
  # Single is SAFE here because the one
  # flow that used to reach setText MID-PASS -- a window RE-TITLING its label from inside an add's settle
  # -- now calls @_setTextNoSettle DIRECTLY (see FrameWdgt._addNoSettle), so NO flow reaches setText
  # under a layout pass anymore (VERIFIED: full suite green with the single settler). The single settler's
  # flow-violation throw stays as the NET: if some future caller (e.g. a connection's updateTarget
  # dynamically dispatching to setText) reaches it mid-pass, it SURFACES the violation rather than
  # silently deferring it.
  # scripting API
  setText: (theTextContent) ->
    @_settleLayoutsAfter => @_setTextNoSettle theTextContent

  #: pins and dataflow

  # The reactive-CONNECTOR entrypoint for setText (the connection lane -- see Widget.
  # _settleLayoutsAfterOrJoinEnclosingPass and check-layering [P]). IDENTICAL to the public setText
  # EXCEPT it JOINS an already-open layout pass instead of opening a nested settle
  # (which the public setText's _settleLayoutsAfter would reject mid-pass). The engine's edge apply
  # (DataflowEngine._deliverWireValue) routes wired "setText" deliveries here; direct callers keep using the
  # public setText.
  _setTextConnector: (theTextContent) ->
    @_settleLayoutsAfterOrJoinEnclosingPass =>
      @_setTextNoSettle theTextContent

  #: notifications

  considerCurrentTextAsReferenceText: ->
    @hashOfTextConsideredAsReference = hashOfString @text

  checkIfTextContentWasModifiedFromTextAtStart: ->
    if @widgetToBeNotifiedOfTextModificationChange?
      if @hashOfTextConsideredAsReference == hashOfString @text
        @widgetToBeNotifiedOfTextModificationChange.textContentUnmodified?()
      else
        @widgetToBeNotifiedOfTextModificationChange.textContentModified?()
  
  #: style

  _setFontSizeNoSettle: (size) ->
    if typeof size is "number"
      newSize = Math.round Math.min Math.max(size, StringWdgt.LEAST_FONT_SIZE), StringWdgt.MOST_FONT_SIZE
    else
      newSize = parseFloat size
      newSize = Math.round Math.min Math.max(newSize, StringWdgt.LEAST_FONT_SIZE), StringWdgt.MOST_FONT_SIZE  unless isNaN newSize

    if newSize != @originallySetFontSize
      @originallySetFontSize = newSize
      # a box-hugs-text widget (e.g. a chrome label) must track its text size on a
      # font change too; otherwise the bigger/smaller font would just be fitted
      # into the box sized for the old font.
      if @autoSizeBoxToText
        # this core always runs in-settle (the public setFontSize / _setFontSizeConnector each wrap it) → the NoSettle sibling.
        @_sizeToTextAndDisableFittingNoSettle()
      @_changed()
    @_reflowContainedTextThenInvalidateLayout()

  # PUBLIC: I am set in `size` px, a whole number from LEAST_FONT_SIZE to MOST_FONT_SIZE (the size tools' act,
  # which steps from the size I am set in; read back by currentFontSize). A size off that range is refused in
  # words, as a sheet's cell refuses it (SimpleSpreadsheetWdgt.setCellStyle); one that is no whole number is a
  # mistake in the call, an Error. A wire into my "font size" pin is no call of this: it reaches my core
  # through _setFontSizeConnector, which stands a size past either end at it.
  # thin-wrap-exempt: judges a program's argument before its settle, throwing its refusal or its Error; the core
  #   it settles over is shared with a wire's connector, which hands it any number and stands it in my range
  # scripting API
  setFontSize: (size) ->
    throw new Error "setFontSize: a font size is a whole number, not #{size}"  unless Number.isInteger size
    unless StringWdgt.LEAST_FONT_SIZE <= size <= StringWdgt.MOST_FONT_SIZE
      throw new Refusal "A font size goes\nfrom #{StringWdgt.LEAST_FONT_SIZE} to #{StringWdgt.MOST_FONT_SIZE}"
    @_settleLayoutsAfter => @_setFontSizeNoSettle size

  # the size I am set in, in px, as set (setFontSize): what the size tools step from
  # scripting API
  currentFontSize: -> @originallySetFontSize

  # THE "Font size…" PROMPT'S ANSWER, as typed: a number, rounded to whole px, handed to setFontSize as a person's
  # gesture: a size it refuses (off its range) is said in a bubble beside the hand (Refusal.saidBy). Text that is
  # no number changes nothing and says nothing. A prompt callback: it takes the one value delivered.
  setFontSizeFromText: (text) ->
    size = parseFloat text
    return if isNaN size
    Refusal.saidBy @, => @setFontSize Math.round size

  #: pins and dataflow

  # The reactive-CONNECTOR entrypoint for setFontSize (see _setTextConnector above / check-layering [P]).
  # setFontSize is a SINK -- it never calls updateTarget, so a circuit cannot cycle through it.
  _setFontSizeConnector: (size) ->
    @_settleLayoutsAfterOrJoinEnclosingPass =>
      @_setFontSizeNoSettle size

  # My `text` pin's reader, and so what exportedValue answers (`text` is my principal pin).
  # ⚠ It did not exist before: the exported-value chain ended by reading the FIELD `@text` directly,
  # which is why the two classes where `@text` holds a child WIDGET rather than a string exported a
  # widget (see Widget.exportedValue). setText's reader twin is now spelled out, so a pin can promise
  # it and the reverse edge can dispatch it.
  # scripting API
  getText: -> @text

  # `text` accepts a number's string spelling as readily as a string, hence the two kinds.
  #   ⚠ NOT declared here: `bang!`. `bang` is implemented on SimpleTextWdgt, so declaring the pin on
  # THIS class would offer a plain StringWdgt/TextWdgt a target property that dispatches to nothing
  # (`consumer[action]?.call` swallows the miss silently). A pin belongs to the class that has the verb.
  # `text` ANNOUNCES, and it is the funnel that earns the word: every post-construction write goes
  # through `setText` — the caret's edits included — and `setText` raises `updateTarget`, which
  # announces whether or not I drive anything.
  pins: -> super().concat [
    new PinSpec "text",      ["string", "numerical"],  set: "setText", get: "getText", announces: true
    new PinSpec "font size", "numerical",              set: "setFontSize"
  ]

  updateTarget: ->
    @_fireConnection @text
    return

  reactToTargetConnection: ->
    @updateTarget()

  
  #: testing

  # On Enter, a single-line StringWdgt commits (accept); subclasses override this to
  # false so multi-line/derived text inserts a newline instead. The caret keys off
  # this rather than an exact class-name check. (type-test-elimination campaign)
  enterKeyAccepts: ->
    true

  # DO I TAKE A PERSON'S TYPING HERE, NOW? The one funnel every edit start a person makes on me asks -- a
  # click (activated), a drag that selects (beginDragSelection), a double or a triple click, a click on the
  # empty part of the pane I stand alone in (ScrolledPaneWdgt.activated), a press on the plate I stand on as a
  # desktop icon's caption (WidgetHolderWithCaptionWdgt._pressIsOnMyPlate) -- and Tab, which goes to the next
  # text answering yes (Widget.allEntryFields). The starts a program makes call edit() themselves: a prompt's
  # field, a sheet mounting its cell editor, the hand-off to the pop-out editor, and Tab's own switch once
  # this funnel has picked the field. Yes iff my author made me editable (isEditable) and I sit in no
  # view-mode content (sitsInViewModeContent: view mode locks editing, at any depth), unless my author
  # declared me an input that view mode leaves live (takesTypingInViewMode: the °C↔°F converter's two number
  # fields). The view-mode half is asked of where I stand, never written on me by a flip; a widget outside the
  # StringWdgt family has no such method, so the Tab walk asks it through ?().
  isTextEntryField: ->
    @isEditable and (@takesTypingInViewMode or not @sitsInViewModeContent())

  #: editing
  # thin-wrap-exempt: edit BRANCHES (inline world.edit when the text fits, else editPopout) and returns a fit
  # flag -- not the bare @_settleLayoutsAfter => @_editNoSettle wrap. Its NoSettle sibling _editNoSettle below
  # mirrors the branch, routing the inline case to world._editNoSettle (the drain-safe caret core).
  edit: ->
    if @_editsInline()
      world.edit @
      return true
    else
      @editPopout()
      return undefined

  # The NoSettle sibling of edit, for a caller already inside a layout flush/pass -- a dataflow connection sink
  # delivering into a prompt slider's editable field (PromptWdgt._takeSliderValueConnector). Routes the
  # inline-edit case to world._editNoSettle (the non-settling caret core, joining the enclosing settle); the
  # overflow branch hands off to editPopout exactly as edit does (not reached for a short prompt value, which
  # fits inline).
  _editNoSettle: ->
    if @_editsInline()
      world._editNoSettle @
      return true
    else
      @editPopout()
      return undefined

  # DOES AN EDIT OF ME OPEN IN MY OWN TEXT, a caret in me, and not in a prompt? Yes where my author says
  # so (alwaysEditsInline), or where the whole of my text shows in my box: a text cropped to fit is
  # edited in its prompt (editPopout), where all of it can be seen. A query.
  _editsInline: ->
    @alwaysEditsInline or @textPossiblyCroppedToFit == @transformTextOneToOne @text

  # When inline editing and the just-grown text no longer fits a CROP-overflow field, abandon inline
  # editing and hand off to my text's prompt (stopEditing tears down the inline caret; the text does not
  # fit, so that prompt is the edit there is -- the one editPopout opens, _myTextPromptOptions). The
  # ONE place that knows it hands over typing in progress, and it says so (continuesTyping): the
  # prompt's caret stands at the end of what the person typed, nothing selected, so the rest of their
  # run and their next key add to it -- what they typed is never under a selection a key replaces (a
  # prompt a person opens has its default selected instead, Widget.prompt). Returns true if it handed
  # off. OFF the layout flush: called from CaretWdgt.insert (the only place editing can GROW the text)
  # right after setText, at event time -- edit() on an already-overflowing field goes straight to
  # editPopout(), so insert is the only way to exceed CROP inline. History (why this moved off
  # slotCoordinates): see docs/archive/layout-system-architecture-assessment.md.
  handOffToPopoutEditorIfOverflowing: ->
    return false if @alwaysEditsInline
    return false unless @fittingSpecWhenBoundsTooSmall == FittingSpecTextInSmallerBounds.CROP
    return false if @textPossiblyCroppedToFit == @transformTextOneToOne @text
    world.stopEditing()
    @prompt "edit:", @, "setText", @_myTextPromptOptions continuesTyping: true
    return true

  # WHY NO EDIT REACHES ME, in words for a bubble, or undefined where one does: content in view mode takes no edit
  # (sitsInViewModeContent: no click edits me there, and my menu offers no Edit… row, _addTextMenuEntries), unless
  # I am an input view mode leaves live (isTextEntryField). Asked by a program's two edits of me, replaceRange and
  # editAt, each refusing where no edit of a person's reaches me. A query.
  _whyNoEditReachesMe: ->
    "This text is shown\nin view mode: it\ntakes no edit"  if @sitsInViewModeContent() and not @isTextEntryField()

  # WHY I CANNOT TAKE `aText` AS TEXT, in words for a bubble, or undefined where I can: a numeric text takes only a
  # number, or what starts one ("-", "."), and the empty text. The one statement of that rule: my caret's typing
  # ignores a key I cannot take (CaretWdgt.insert), my range edit refuses a text I cannot take (replaceRange), and
  # so does a string field's value (StringFieldWdgt.setValue). A query.
  whyCannotTake: (aText) ->
    aText += ""
    if @isNumeric and aText isnt "" and isNaN(parseFloat aText) and aText not in ["-", "."]
      "This text takes\nonly numbers"

  # EDIT ME WITH THE CARET AT `slot`, as a program puts it there: my public edit method (edit), then the caret moved
  # to the slot, snapped to the start of the character it falls in (TextSlots). Answers the caret; a text cropped
  # too short to edit in place opens its pop-out prompt instead, as a click on it does, and answers undefined.
  # REFUSES, by a thrown Refusal and before any caret is made, a text no click puts a caret in: one in view-mode
  # content (_whyNoEditReachesMe), and one that takes no typing (isTextEntryField: its author made it no input).
  # scripting API
  editAt: (slot) ->
    Refusal.throwIfAny @_whyNoEditReachesMe()
    throw new Refusal "This text takes\nno typing"  unless @isTextEntryField()
    return undefined unless @edit()
    world.caret.gotoSlot TextSlots.slotAtOrBefore @text, slot
    world.caret

  # REPLACE MY TEXT BETWEEN TWO SLOTS by `newText`, as a program edits me: what typing over a selection does
  # (CaretWdgt.insert), with no caret and no selection needed. The slots come in either order and are snapped to
  # whole characters (TextSlots): two that meet, an insertion, to the start of the character holding them; two that
  # differ, out to the whole characters they reach into. The state before and the state after are pushed on my undo
  # history, as typing pushes them, so an undo brings back what was replaced; my text changes through my public
  # setter (setText); and a caret editing me stays beside the text around it: before the range it stays, after the
  # range it moves with the text, on or inside the range it stands after the new text -- where typing leaves it --
  # and a text grown past a cropped field's fit hands its caret to the pop-out prompt, as typing does. A numeric
  # text refuses a text that is no number, as its typing ignores such a key (whyCannotTake), and a text in view-mode
  # content refuses any (_whyNoEditReachesMe): a thrown Refusal, my text unchanged. Answers the slot after the new
  # text.
  # scripting API
  replaceRange: (start, end, newText) ->
    Refusal.throwIfAny @_whyNoEditReachesMe()
    newText += ""
    Refusal.throwIfAny @whyCannotTake newText
    [start, end] = @_wholeCharactersBetween start, end
    caret = world.caret  if world.caret?.target is @
    caretSlot = caret?.slot ? start
    @pushUndoState caretSlot
    @setText @text.slice(0, start) + newText + @text.slice end
    after = TextSlots.slotAtOrAfter @text, start + newText.length
    if caret?
      return after  if @handOffToPopoutEditorIfOverflowing()
      caretSlot = if caretSlot < start then caretSlot else if caretSlot > end then caretSlot + after - end else after
      caret.gotoSlot caretSlot
    @pushUndoState (if caret? then caretSlot else after)
    after

  # the slots `start` and `end` (in either order) as replaceRange takes them, snapped to whole characters: two that
  # meet to the start of the character holding them, two that differ out to the characters they reach into
  _wholeCharactersBetween: (start, end) ->
    first = TextSlots.slotAtOrBefore @text, Math.min start, end
    return [first, first]  if start is end
    [first, TextSlots.slotAtOrAfter @text, Math.max start, end]

  #: selecting

  selection: ->
    start = Math.min @startMark, @endMark
    stop = Math.max @startMark, @endMark
    @text.slice start, stop
  
  firstSelectedSlot: ->
    if !@startMark? or !@endMark?
      return undefined
    return Math.min @startMark, @endMark

  lastSelectedSlot: ->
    if !@startMark? or !@endMark?
      return undefined
    return Math.max @startMark, @endMark

  currentlySelecting: ->
    if !@startMark? and !@endMark?
     return false
    return true
  
  clearSelection: ->
    if !@startMark? and !@endMark?
      return
    @startMark = undefined
    @endMark = undefined
    @_changed()

  _setEndMark: (slot) ->
    @endMark = slot
    @_changed()
  
  selectBetween: (start, end) ->
    @startMark = Math.min start, end
    @endMark = Math.max start, end
    @_changed()
  
  deleteSelection: ->
    start = Math.min @startMark, @endMark
    stop = Math.max @startMark, @endMark
    @setText @text.slice(0, start) + @text.slice(stop)

  # everything that SHOWS: to my text's end, or to where a crop's ellipsis stands, never inside a character it
  # hides (TextSlots.slotAtOrBefore)
  selectAll: ->
    @startMark = 0
    @endMark = TextSlots.slotAtOrBefore @text, @textPossiblyCroppedToFit.length
    @_changed()

  # used when shift-clicking somewhere when there is
  # no selection ongoing
  _startSelectionUpToSlot: (previousCaretSlot, slotToExtendTo) ->
    @startMark = previousCaretSlot
    @endMark = slotToExtendTo
    @_changed()

  # used when shift-clicking somewhere when there is
  # already a selection ongoing
  _extendSelectionUpToSlot: (slotToExtendTo) ->
    @endMark = slotToExtendTo
    @_changed()

  # Caret-driven selection (shift + arrow / Home / End): anchor a fresh selection at slot if none
  # is ongoing, otherwise move the moving end to slot. Distinct from the shift-CLICK pair above
  # (_startSelectionUpToSlot / _extendSelectionUpToSlot, which carry the click's previous caret slot)
  # -- this one grows the selection to wherever the caret just moved. Used to be done inside
  # CaretWdgt.updateSelection by reading @target.startMark / @target.endMark directly. (Phase 7a)
  anchorOrExtendSelectionTo: (slot) ->
    if (!@endMark?) and (!@startMark?)
      @selectBetween slot, slot
    else if @endMark isnt slot
      @_setEndMark slot

  # Collapse a zero-width selection (the two marks met) back to no selection. Used to be done in
  # CaretWdgt.clearSelectionIfStartAndEndMeet by reading the marks directly. (Phase 7a)
  clearSelectionIfCollapsed: ->
    if @startMark == @endMark
      @clearSelection()

  # THE MOVE A KEY EXTENDS MY STANDING SELECTION BY: a movement verb of the caret's, read as the caret reads it
  # (CaretWdgt.verbFor, by the person's keyboard), or undefined. With Shift held, while a selection stands in me
  # with no caret: a drag's, where I take no typing. I answer from my own marks (currentlySelecting), never from
  # the hand's record of the drag (ActivePointerWdgt.textWithStandingSelection): a click on me ends my selection
  # (activated) while the hand goes on naming me until a press elsewhere. A key with no Shift is not mine: there
  # is no caret here for it to move. I am asked only while no caret is live (my two callers' callers:
  # WorldWdgt.pressKey, keyIsACommand).
  _moveExtendingMyStandingSelection: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    return undefined  unless shiftKey and @currentlySelecting()
    verb = CaretWdgt.verbFor key, code, ctrlKey, altKey, metaKey, world.user.keyboardFamily
    verb  if (CaretWdgt.slotAMoveLandsOn verb, @, @endMark, @endMark)?

  # A KEY THAT COMES TO ME AS THE EDITOR FOCUS, no caret live (WorldWdgt.pressKey): mine, answered true, where it
  # extends the selection standing in me (_moveExtendingMyStandingSelection). My moving end (endMark) goes where a
  # caret's move of that verb lands from it (CaretWdgt.slotAMoveLandsOn) and the end the drag began at stays, as
  # Shift with an arrow extends a selection on a page that takes no typing. An Up or a Down goes by the moving
  # end's own column, and nothing scrolls to follow it. Any other key I leave, answering false.
  processKeyDown: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    verb = @_moveExtendingMyStandingSelection key, code, shiftKey, ctrlKey, altKey, metaKey
    return false  unless verb?
    @_setEndMark CaretWdgt.slotAMoveLandsOn verb, @, @endMark, @endMark
    true

  # whether I act on this key as a COMMAND, asked so that the browser's own default stays off it
  # (WorldWdgt.keyIsACommand): a key that extends the selection standing in me
  actsOnKeyAsCommand: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    (@_moveExtendingMyStandingSelection key, code, shiftKey, ctrlKey, altKey, metaKey)?

  #: event handling

  # A string that takes typing (isTextEntryField) selects the WORD around the caret
  # (TextSlots.wordAround: letters, digits and underscores); one that takes none escalates (the same
  # else-escalate activated has), so a double-click on a passive label reaches the first ancestor that
  # wants it — e.g. a spreadsheet cell's scalar-text child escalating to the CellWdgt, which starts a
  # caret edit at the clicked slot. It escalates every fact of the release the hand handed it, as the
  # click does, so the widget that takes the double click knows the keys it was made with
  # (ActivePointerWdgt.processDoubleClick).
  doubleActivated: (pos, arg2, arg3, arg4, arg5, arg6, arg7) ->
    if @isTextEntryField()
      [start, end] = TextSlots.wordAround @text, world.caret?.slot
      @selectBetween start, end
      world.caret?.gotoSlot end
    else
      @escalateEvent "doubleActivated", pos, arg2, arg3, arg4, arg5, arg6, arg7

  tripleActivated: ->
    if @isTextEntryField()
      @selectAll()
      world.caret?.gotoSlot @text.length


  # Every click on me while I take typing (isTextEntryField) triggers a new edit(), which creates a
  # new caret; while I take none the click escalates, as a click on a label does.
  activated: (pos, arg2, arg3, arg4, shiftKey, arg6, arg7, arg8, arg9) ->
    @bringToForeground()
    world.caret?.bringToForeground()
    if @isTextEntryField()
      # doesn't matter what we set editResult to initially,
      # just not undefined or undefined cause that's
      # going to be significant
      editResult = true
      previousCaretSlot = world.caret?.slot
      # a selection is carried through a click only in the text the caret is in (Shift with a click
      # extends it there). One standing with no caret -- a drag left it while I took no typing, or while
      # my edit opens in a prompt -- is no edit under way: the click opens the edit as on any text.
      unless @currentlySelecting() and world.caret?.target is @
        editResult = @edit()
      slotUserClickedOn = @slotAt pos

      if shiftKey
        if @currentlySelecting()
          @_extendSelectionUpToSlot slotUserClickedOn
        else
          if previousCaretSlot?
            @_startSelectionUpToSlot previousCaretSlot, slotUserClickedOn
      else
        @clearSelection()

      if editResult?
        world.caret.gotoSlot slotUserClickedOn, true
        world.caret.show()

    else
      # a click on me where I take no typing ends a selection a drag left in me, as a click in a
      # text being edited ends the one there
      @clearSelection()
      @escalateEvent "activated", pos, arg2, arg3, arg4, shiftKey, arg6, arg7, arg8, arg9

  #: selecting

  enableSelecting: ->
    @isSelectable = true

  # DOES A DRAG THAT STARTS ON ME SELECT MY TEXT? The hand asks it at the press (ActivePointerWdgt:
  # the stroke's selection), and from then on the stroke is a selection once it means a mouse drag --
  # a mouse's or a pen's at once, a finger's after its hold where a plain finger drag scrolls. Two
  # ways:
  #  - I HOLD THE CARET: an edit is under way in me, so a drag across my text selects in it and lifts
  #    nothing (rejectDrags), wherever I stand -- a paragraph of a document, a text box on a slide,
  #    a text on the desktop. With no caret in me the same drag lifts me where I am loose: the click
  #    that puts the caret in is what turns the drag from moving me to selecting in me.
  #  - MY AUTHOR DECLARED MY TEXT SELECTABLE (enableSelecting) AND NOTHING WOULD LIFT from a press on
  #    me (findRootForGrab answers nothing): content in view mode, a field or a code pane in a window,
  #    which its strip moves. No caret is needed, so text that takes no typing is selected, and
  #    copied, all the same.
  selectsWhenDragged: ->
    return true  if world.caret?.target is @
    @isSelectable and not @findRootForGrab()?

  # While I hold the caret no drag lifts me, or anything through me: the drag is a selection in my
  # text (selectsWhenDragged).
  rejectDrags: ->
    return true  if world.caret?.target is @
    super()

  # A DRAG'S SELECTION, driven by the hand (ActivePointerWdgt: the stroke's selection), with the
  # pointer in my plane: it begins at the slot the press went down on, and extends to the slot
  # nearest the pointer at each of the stroke's events, in either direction (startMark stays where it
  # began, endMark moves). A caret in me follows the moving end, as it follows a word a double click
  # selects, so what is typed next replaces the selection and Shift with an arrow extends it from
  # there.
  #   Where I take typing the drag opens my edit, as a click on me does, so what is typed next
  # replaces what the drag selects; only an edit that opens in my own text (_editsInline), since a
  # prompt opening under a drag would take the stroke from the hand. Where I take none, or my edit is a
  # prompt's, the selection stands with no caret (ActivePointerWdgt.textWithStandingSelection).
  beginDragSelection: (pos) ->
    @edit()  if @isTextEntryField() and world.caret?.target isnt @ and @_editsInline()
    slot = @slotAt pos
    @startMark = slot
    @endMark = slot
    world.caret.gotoSlot slot  if world.caret?.target is @
    @_changed()

  extendDragSelection: (pos) ->
    slot = @slotAt pos
    return if slot is @endMark
    @_setEndMark slot
    world.caret.gotoSlot slot  if world.caret?.target is @


  