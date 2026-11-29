# when invoked using...
#    createInAWhileIfHandStillContainedInWidget / openAt
#	... I can temporarily display any widget.
# (is you just use the default constructor it will just sit there
# and basically _not_ behave like a tool tip)
# Note that I'm not a PopUp, for example I can't be pinned.
# I'm always attached to the world, without any layout constraints.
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
# and then within the world.

class ToolTipWdgt extends Widget

  @ongoingTimeouts: new Set

  contents: undefined
  # the plate's margin around my contents: at each side of them, and above and below them
  horizontalPadding: undefined
  verticalPadding: undefined
  widgetInvokingThis: undefined
  # per class, not pulled up: this extends Widget, not BoxWdgt
  cornerRadius: undefined
  # the children showing @contents, built when the tip is opened and torn down with it: one
  # TextWdgt per line of a text, or the one widget showing any other contents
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
  
  @createBubbleHelpIfHandStillOnWidget: (contents, widgetInvokingThis) ->
    # Only proceed if the invoking widget is still rooted in the world and the
    # hand is still over it. The hand is SCREEN-plane and bounds are PLANE-local — map the point into
    # the widget's plane so the containment holds for tilted widgets too (off any island the
    # mapping returns the same point; the raw-pointer lint's same-line shape).
    if widgetInvokingThis.root() == world and widgetInvokingThis.boundsContainPoint (widgetInvokingThis.screenPointToMyPlane world.hand.position())
      theTip = new @ contents, widgetInvokingThis: widgetInvokingThis
      # the tip is a WORLD child placed against a widget whose plane may be MAPPED (scrolled
      # pane, tilted island) — aim at the widget's on-screen corner, not its plane corner
      # (identity for the common unmapped widget). Screen-family points can be FRACTIONAL
      # under a tilt: round before the integer placement funnel.
      theTip.openAt (widgetInvokingThis.localPointToScreen widgetInvokingThis.topRight()).round()

  @cancelAllScheduledToolTips: ->
    @ongoingTimeouts.forEach (eachTimeout) =>
      clearTimeout eachTimeout
    @ongoingTimeouts.clear()

  @createInAWhileIfHandStillContainedInWidget: (widgetInvokingThis, contents, delay = 500) ->
    if aTestIsPlaying()
      @createBubbleHelpIfHandStillOnWidget contents, widgetInvokingThis
    else
      # the set tracks PENDING timeouts only (cancelAllScheduledToolTips clears them):
      # a fired timeout removes itself, otherwise the set grows for the life of the page
      timeoutID = setTimeout (=>
        @ongoingTimeouts.delete timeoutID
        @createBubbleHelpIfHandStillOnWidget contents, widgetInvokingThis
        )
        , delay
      @ongoingTimeouts.add timeoutID
  
  openAt: (pos) ->
    @_buildAndConnectChildren()
    @_applyMoveTo pos.subtract new Point 8, @height()
    @_keepWithinTheSpanOfMyInvokersParent()
    @_moveWithin world
    world.add @
    # addShadow's own _fullChanged closes the invalidation (the add already set the
    # dedup flag) — no trailing repaint call needed.
    @addShadow()
    world.destroyToolTips()
    world.toolTipsList.add @

  # KEPT ACROSS THE PARENT OF THE WIDGET THAT RAISED ME, where that parent asks it
  # (keepsMyPiecesToolTipsAcrossMe): moved left until my right edge is at most the parent's right edge
  # on the screen, and never left of its left edge -- a tip wider than the parent starts at its left and
  # overflows its right. Only across: my bottom stays at the raiser's top. I am a world child, so my
  # box is on the screen; the parent's is mapped there (screenBounds: through any scrolled pane or
  # tilted island it stands in), and rounded, as every placed box is integral. A read of laid-out
  # geometry as I open, outside any layout.
  _keepWithinTheSpanOfMyInvokersParent: ->
    holder = @widgetInvokingThis?.parent
    return  unless holder?.keepsMyPiecesToolTipsAcrossMe?()
    left = Math.min @left(), Math.round(holder.screenBounds().right()) - @width()
    left = Math.max left, Math.round holder.screenBounds().left()
    @_applyMoveTo new Point left, @top()
    return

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

