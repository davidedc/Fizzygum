class FridgeMagnetsWdgt extends Widget

  # panes:
  fridge: undefined
  codeOutput: undefined
  magnetsBox: undefined
  visualOutput: undefined

  dragTheTilesHereHeader: undefined
  tilesBinHeader: undefined
  liveCodeLangOutputHeader: undefined
  outputAnimationHeader: undefined

  # the four sample magnets built into @magnetsBox -- the starting tile vocabulary
  scale: undefined
  rotate: undefined
  box: undefined
  move: undefined

  externalPadding: 0
  internalPadding: 5


  #: initialization

  constructor: ->
    super()
    @_buildAndConnectChildren()

  #: printing

  colloquialName: ->
    "Fizzytiles"

  #: layout

  # I am a PAGE, not a pane (three boards you work on): a window holding me keeps the theme's page
  # gutter (windowPageGutter) around me on every side and between me and each band it docks, and my
  # own box carries no outer margin of its own for that purpose (my externalPadding is 0). Asked by
  # that window, through ?(), at every measure and arrange (FrameWdgt._keepsRoomRoundMyContent) and
  # for its page services (FrameWdgt._hostsAPage): a payload that does not answer is a pane.
  wantsWindowPageGutter: -> true

  #: initialization

  # build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns settled).
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->

    #super

    # visual output
    @visualOutput = new FridgeMagnets3DCanvasWdgt
    @visualOutput.disableDrops()
    @_addNoSettle @visualOutput
    
    theme = WorldWdgt.theme

    # source code output pane: its text in the code role (its background is its own role,
    # FizzytilesCodeWdgt._surfaceBackgroundFill)
    @codeOutput = new FizzytilesCodeWdgt "",
      fontRole: theme.fonts.code
      color: theme.codeText
    @codeOutput.fridgeMagnetsCanvas = @visualOutput
    @codeOutput.isEditable = true
    @codeOutput.enableSelecting()
    # off TextWdgt's default SCALEUP, onto FLOAT: the code stays at the code role's size however
    # large the pane is
    @codeOutput.togglefittingSpecWhenBoundsTooLarge()
    @_addNoSettle @codeOutput

    # fridge
    @fridge = new FridgeWdgt
    @fridge.fridgeMagnetsCanvas = @visualOutput
    @fridge.sourceCodeHolder = @codeOutput
    @_addNoSettle @fridge

    # magnets box (the tiles bin)
    @magnetsBox = new MagnetsBoxWdgt
    @_addNoSettle @magnetsBox


    # sample magnets -------------------------------
    # the magnets are orphan members built here; label them through the non-settling _setLabelNoSettle core
    # (the public setLabel would re-enter the settle from this low-level build), like the @_addNoSettle adds above.
    @scale = new MagnetWdgt @
    @scale._setLabelNoSettle "scale"
    @scale.alignCenter()
    @magnetsBox.add @scale

    @rotate = new MagnetWdgt @
    @rotate._setLabelNoSettle "rotate"
    @rotate.alignCenter()
    @magnetsBox.add @rotate

    @box = new MagnetWdgt @
    @box._setLabelNoSettle "box"
    @box.alignCenter()
    @magnetsBox.add @box

    @move = new MagnetWdgt @
    @move._setLabelNoSettle "move"
    @move.alignCenter()
    @magnetsBox.add @move

    # ----------------------------------------------

    # headers --------------------------------------
    # each a caption centred over its pane between its header-line rules, in the caption role, whose
    # em box fits the 15 px band each is laid in (_layOutOwnContents)
    @dragTheTilesHereHeader = new StringWdgt "Drag tiles here", fontRole: theme.fonts.fizzytilesCaption, color: theme.fizzytilesCaptionText
    @dragTheTilesHereHeader.toggleHeaderLine()
    @dragTheTilesHereHeader.alignCenter()
    @_addNoSettle @dragTheTilesHereHeader

    @tilesBinHeader = new StringWdgt "Tiles bin", fontRole: theme.fonts.fizzytilesCaption, color: theme.fizzytilesCaptionText
    @tilesBinHeader.toggleHeaderLine()
    @tilesBinHeader.alignCenter()
    @_addNoSettle @tilesBinHeader

    @liveCodeLangOutputHeader = new StringWdgt "LiveCodeLang output", fontRole: theme.fonts.fizzytilesCaption, color: theme.fizzytilesCaptionText
    @liveCodeLangOutputHeader.toggleHeaderLine()
    @liveCodeLangOutputHeader.alignCenter()
    @_addNoSettle @liveCodeLangOutputHeader

    @outputAnimationHeader = new StringWdgt "Output animation", fontRole: theme.fonts.fizzytilesCaption, color: theme.fizzytilesCaptionText
    @outputAnimationHeader.toggleHeaderLine()
    @outputAnimationHeader.alignCenter()
    @_addNoSettle @outputAnimationHeader
    # -----------------------------------------------

    @_invalidateLayout()

  #: layout

  _reLayout: (newBoundsForThisLayout) ->
    @_reLayoutWithOwnContents newBoundsForThisLayout

  # position my contents against my CURRENT frame (already committed by
  # _reLayoutWithOwnContents, so the @-geometry read below is the frame this layout grants me)
  _layOutOwnContents: ->

    eachPaneWidth = Math.floor( (@width() - 2*@externalPadding - 2 * @internalPadding) / 3)


    # fridge
    fridgeWidth = eachPaneWidth
    fridgeHeight = Math.floor((@height() - 2 * @externalPadding - 2 * 15 - 3 * @internalPadding)/2)

    magnetsBoxLeft = @left() + @externalPadding + eachPaneWidth + @internalPadding

    if @fridge.parent == @
      @fridge._applyBounds (new Point magnetsBoxLeft, @top() + @externalPadding +  15 + @internalPadding), new Point eachPaneWidth, fridgeHeight

    if @liveCodeLangOutputHeader.parent == @
      @liveCodeLangOutputHeader._applyBounds (new Point magnetsBoxLeft, @fridge.bottom() + @internalPadding), new Point eachPaneWidth, 15

    # codeOutput
    if @codeOutput.parent == @
      @codeOutput._applyBounds (new Point magnetsBoxLeft, @liveCodeLangOutputHeader.bottom() + @internalPadding), new Point fridgeWidth, fridgeHeight

    if @dragTheTilesHereHeader.parent == @
      @dragTheTilesHereHeader._applyBounds (new Point magnetsBoxLeft, @top() + @externalPadding), new Point eachPaneWidth, 15

    if @tilesBinHeader.parent == @
      @tilesBinHeader._applyBounds (new Point @left() + @externalPadding, @top() + @externalPadding), new Point eachPaneWidth, 15

    # magnets box
    magnetsBoxHeight = @height() - 2 * @externalPadding - 15 - @internalPadding
    if @magnetsBox.parent == @
      @magnetsBox._applyBounds (new Point @left() + @externalPadding, @top() + @externalPadding +  15 + @internalPadding), new Point(eachPaneWidth, magnetsBoxHeight).round()

    # visual output
    visualOutputLeft = @codeOutput.right() + @internalPadding
    if @visualOutput.parent == @
      @visualOutput._applyBounds (new Point visualOutputLeft, @top() + @externalPadding +  15 + @internalPadding), new Point(eachPaneWidth, magnetsBoxHeight).round()

    if @outputAnimationHeader.parent == @
      @outputAnimationHeader._applyBounds (new Point visualOutputLeft, @top() + @externalPadding), new Point eachPaneWidth, 15


    # sample magnets -------------------------------
    if @scale.parent == @magnetsBox
      @scale._applyMoveTo new Point @magnetsBox.left() + @internalPadding, @magnetsBox.top() + @internalPadding

    if @rotate.parent == @magnetsBox
      @rotate._applyMoveTo new Point @magnetsBox.left() + @internalPadding, @scale.bottom() + @internalPadding

    if @box.parent == @magnetsBox
      @box._applyMoveTo new Point @magnetsBox.left() + @internalPadding, @rotate.bottom() + @internalPadding

    if @move.parent == @magnetsBox
      @move._applyMoveTo new Point @magnetsBox.left() + @internalPadding, @box.bottom() + @internalPadding

    # ----------------------------------------------

