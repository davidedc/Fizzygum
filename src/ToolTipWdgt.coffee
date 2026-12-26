# THE TIP OF A REST: what a widget carrying a toolTipMessage shows of it once the pointer has rested on it.
# I am never raised by a call: the hand DECLARES the tip its rest has earned (ActivePointerWdgt._declareToolTip:
# which widget, when, and what ends it) and the world RECONCILES me to that declaration once a cycle, before paint
# (WorldWdgt.reconcileToolTip), as it does the drag's affordances and a tool's feedback. It makes me, marks me an
# overlay it keeps for itself (_ephemeralOverlay: the pointer never lands on me, a copy or a save leaves me out, a
# raised window stays under me), stands me by my raiser every cycle I show, and destroys me when the declaration
# goes or names another widget or other contents. So there is one of me at most, and nothing else keeps one.
#   I am also the LABEL the world floats by a thing, raised by nobody: a drag's armed label and its view-only badge
# (WorldWdgt.addDragAffordanceWidgets), a pin-out's name (PinoutsOverlay.reconcile). Each is an overlay its own
# reconciler makes, opens (openOnTheWorld), stands where it belongs and destroys, so every floating label wears one plate.
#   Made by the bare constructor and added like any widget (the world menu's "Tool tip"), I am a plate that just
# sits there, an ordinary widget, and no tip.
# I am no pop-up (I cannot be pinned), and I stand on the world, under no layout.
#
# I am a PLATE, the label plate of docs/archive/redesign/UI-guidelines.md §5.3 (a desktop icon's
# caption stands on its sibling, painted by DesktopIconAppearance): a rounded box in my fill, with
# no border -- a bordered rounded rectangle means "press me", and I am not pressable -- and no tail,
# casting the desktop shadow. My margin around my contents is my own padding, never my corner
# radius. A text shows each of its lines on its own line box (the tooltip font role's line height),
# one under the other: each line centred, for a text of one PARAGRAPH (every hover text of a control);
# for a text of several -- paragraphs parted by an empty line, as a list's verb gives its words and
# then the reason it does not apply (ListVerbsBandWdgt.reflectVerbs) -- each line LEFT-aligned, each
# paragraph a block of its own, half a line box below the one before it.
#   I stand with my bottom at the top of the widget that raised me, my left 8 px inside its right
# edge, kept within the span across the screen of that widget's parent where the parent asks it
# (keepsMyPiecesToolTipsAcrossMe: a list's verbs band, so a verb's tip stays in its list's column),
# and then within the world (_placeByMyRaiser).

class ToolTipWdgt extends Widget

  contents: undefined
  # the plate's margin around my contents: at each side of them, and above and below them
  horizontalPadding: undefined
  verticalPadding: undefined
  widgetInvokingThis: undefined
  # per class, not pulled up: this extends Widget, not BoxWdgt
  cornerRadius: undefined
  # the children showing @contents, built once as I open (openOnTheWorld) and torn down
  # with it: one TextWdgt per line of a text, or the one widget showing any other contents
  contentsWidgets: undefined

  # An opener may name my fill, my rounding, and a padding (both axes alike); what it leaves out
  # comes from the theme's tooltip roles and metrics.
  constructor: (@contents = "text here", opts = {}) ->
    @widgetInvokingThis = opts.widgetInvokingThis
    @color = opts.color ? WorldWdgt.theme.tooltipFill
    @horizontalPadding = opts.padding ? WorldWdgt.theme.tooltipHorizontalPadding
    @verticalPadding = opts.padding ? WorldWdgt.theme.tooltipVerticalPadding
    super()
    @cornerRadius = opts.cornerRadius ? WorldWdgt.theme.tooltipCornerRadius
    # the rounded box, and no strokeColor: a plate paints its fill and no border
    @appearance = new BoxyAppearance @
  
  # A PLATE CASTS THE DESKTOP SHADOW, kept by the world as its overlay or not: an overlay is nothing material
  # and casts none (Widget.castsShadow), and mine is the one kind that is a thing lying on the desktop.
  castsShadow: -> true

  # MY WORDS ARE A PICTURE (Widget.isPointerTargetAt, AM-I-A-PICTURE): nothing I hold is a pointer target, so a
  # pointer over my words meets ME -- and where I am the world's overlay it meets none of me, but what stands
  # under me: a tip never takes the pointer from the widget it is the tip of, nor from its neighbours.
  _showsChildAsAPicture: (child) -> true

  # PUBLIC -- DO I SHOW what `declared` asks: the tip of that widget, with those contents (a declaration is
  # {host, contents}: ActivePointerWdgt._declareToolTip). Asked by the world's reconciler each cycle, which makes
  # another of me when I do not: I am built once and never changed.
  showsWhatIsDeclared: (declared) ->
    @widgetInvokingThis is declared.host and @contents is declared.contents

  # PUBLIC -- I OPEN: my contents built, so I have my size, I stand by the widget that raised me, where one did,
  # and go on the world, which gives me my shadow as it gives one to every child that casts one. My reconciler's,
  # once, as it makes me; it stands a label no widget raised where it belongs itself.
  openOnTheWorld: ->
    @_buildAndConnectChildren()
    @standByMyRaiser()  if @widgetInvokingThis?
    world.add @
    return

  # PUBLIC -- I STAND BY THE WIDGET THAT RAISED ME, moved only when where I belong is not where I stand: asked
  # as I open and then every cycle I show (WorldWdgt.reconcileToolTip), so I follow a raiser that moves
  # under a pointer still resting on it.
  standByMyRaiser: ->
    @_applyMoveTo @_placeByMyRaiser()
    return

  # WHERE I BELONG, a pure read of laid-out geometry, outside any layout: my bottom at my raiser's top and my
  # left 8 px inside its right edge; then kept across its parent where the parent asks it
  # (_leftKeptAcrossMyRaisersParent); then kept within the world (the one clamp: Widget._clampedPositionWithin).
  # I am a WORLD child placed against a widget whose plane may be MAPPED (a scrolled pane, a tilted island), so I
  # aim at its corner ON THE SCREEN, not its plane corner (the same point for the common unmapped widget), and
  # round it: a screen point can be FRACTIONAL under a tilt, and every placed box is integral.
  _placeByMyRaiser: ->
    raiser = @widgetInvokingThis
    corner = (raiser.localPointToScreen raiser.topRight()).round()
    place = new Point (@_leftKeptAcrossMyRaisersParent corner.x - 8), corner.y - @height()
    @_clampedPositionWithin world, place, @extent()

  # KEPT ACROSS THE PARENT OF THE WIDGET THAT RAISED ME, where that parent asks it
  # (keepsMyPiecesToolTipsAcrossMe): `left` moved left until my right edge is at most the parent's right edge
  # on the screen, and never left of its left edge -- a tip wider than the parent starts at its left and
  # overflows its right. Only across: my bottom stays at the raiser's top. I am a world child, so my
  # box is on the screen; the parent's is mapped there (screenBounds: through any scrolled pane or
  # tilted island it stands in), and rounded, as every placed box is integral.
  _leftKeptAcrossMyRaisersParent: (left) ->
    holder = @widgetInvokingThis.parent
    return left  unless holder?.keepsMyPiecesToolTipsAcrossMe?()
    left = Math.min left, Math.round(holder.screenBounds().right()) - @width()
    Math.max left, Math.round holder.screenBounds().left()

  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->
    # re-build my contents
    if @contentsWidgets?
      eachContentsWidget._destroyNoSettle() for eachContentsWidget in @contentsWidgets
    if @contents instanceof Widget
      @contentsWidgets = [@contents]
      @_addNoSettle @contents
      slotTops = [0]
      slotsHeight = @contents.height()
    # canvas-like (a DOM canvas OR an SWCanvasElement under the software backend)
    else if @contents? and typeof @contents.getContext is "function"
      canvasWidget = new Widget
      canvasWidget.__commitWidth @contents.width
      canvasWidget.__commitHeight @contents.height
      canvasWidget.backBuffer = new BackBuffer @contents, @contents.getContext "2d"
      @contentsWidgets = [canvasWidget]
      @_addNoSettle canvasWidget
      slotTops = [0]
      slotsHeight = canvasWidget.height()
    else
      # a text, or anything else shown as its string
      {slotTops, slotsHeight} = @_buildLinesOfTextNoSettle @contents.toString()

    # adjust my layout: my padding around the stacked slots
    @__commitWidth @contentsWidgets[0].width() + 2 * @horizontalPadding
    @__commitHeight slotsHeight + 2 * @verticalPadding

    # position my contents: each widget at the top of its slot, the slots stacked down from my top
    # padding (a slot is as tall as what stands in it)
    for eachContentsWidget, slotIndex in @contentsWidgets
      eachContentsWidget._applyMoveTo @position().add new Point @horizontalPadding, @verticalPadding + slotTops[slotIndex]

  # A TEXT AS MY LINES (_buildAndConnectChildrenNoSettle's text case): one TextWdgt per line, my
  # contents widgets, in the tooltip's own font and ink (both passed explicitly rather than left to
  # TextWdgt's defaults), each hugging its line -- the modern family does not self-size -- before I
  # read its extent. Its paragraphs are parted by an empty line; a text of one paragraph centres its
  # lines, a text of several sets each line LEFT, so each paragraph reads as a block of its own (my
  # header says why). Answers where each line's slot starts below my top padding (slotTops, in my
  # contents widgets' order) and how tall the slots stand in all (slotsHeight). A core: my build's.
  _buildLinesOfTextNoSettle: (text) ->
    paragraphs = text.split "\n\n"
    @contentsWidgets = []
    paragraphOfLine = []
    for eachParagraph, paragraphIndex in paragraphs
      for eachLine in eachParagraph.split "\n"
        lineWidget = new TextWdgt eachLine,
          fontRole: WorldWdgt.theme.fonts.tooltip
          color: WorldWdgt.theme.tooltipText
        if paragraphs.length > 1 then lineWidget.alignLeft() else lineWidget.alignCenter()
        @_addNoSettle lineWidget
        lineWidget._sizeToTextAndDisableFittingNoSettle()
        @contentsWidgets.push lineWidget
        paragraphOfLine.push paragraphIndex
    # every line spans the widest one, so each sets its own text, centred or left, across the same
    # width
    linesWidth = 0
    linesWidth = Math.max linesWidth, eachLineWidget.width() for eachLineWidget in @contentsWidgets
    eachLineWidget.__commitWidth linesWidth for eachLineWidget in @contentsWidgets
    # each line's slot is its own line box (the tooltip font role's line height), which the line
    # hugs, so the lines stack one line box apart, and a paragraph starts half a line box, rounded
    # to the pixel, below the line box the one before it ends in
    lineBox = @contentsWidgets[0].linePitch @contentsWidgets[0].originallySetFontSize
    paragraphGap = Math.round lineBox / 2
    slotTops = ((lineIndex * lineBox + paragraphOfLine[lineIndex] * paragraphGap) for lineIndex in [0...@contentsWidgets.length])
    {slotTops, slotsHeight: @contentsWidgets.length * lineBox + (paragraphs.length - 1) * paragraphGap}

