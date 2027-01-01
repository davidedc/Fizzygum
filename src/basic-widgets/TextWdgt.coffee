# A multi-line, word-wrapping String. A slot is a UTF-16 offset that stands between two characters
# (TextSlots), so a character of more than one code unit (an emoji, a decomposed "ä") is stepped over,
# deleted, selected and hit whole.
#   Standing in a code area that shows CoffeeScript (CodeAreaWdgt.showsCoffeeScript), I draw in the
# LOOKS OF CODE (codeLooks, Theme.codeLooks): by the kind CodeScanner reads of each character, a tint
# behind it or my bold face, every glyph in my ink, and a comment paragraph on one note. Every other
# text of mine draws plain.
#   Standing in any code area (_codeAreaIStandIn), I FIND IN CODE what my selection names, while it reads
# as one name (nameReadInCode): my menu's "Find in code" row, in both modes, opens a code browser on the
# class or the member of that name (findSelectionInCode).

class TextWdgt extends StringWdgt

  # The wrapped-text render model: wrappedLines is one string per rendered line,
  # wrappedLineSlots one entry LONGER (getTextWrappingData's header has the worked example).
  # ⚠ BOTH ARE REPLACED WHOLESALE AND NEVER MUTATED IN PLACE -- reflowText and _reLayoutSelf
  # destructure a fresh pair straight over them -- and that is load-bearing:
  # the arrays breakTextIntoLines hands back come straight out of
  # world.cacheForTextWrappingData, so they are SHARED with every other widget wrapping the
  # same text at the same measure. A push/splice here would edit that cache entry for all of
  # them. They are per-instance (built in the constructor, not class-body `[]`, which would be
  # ONE array on the prototype shared by every TextWdgt ever made) so that the reads before the
  # first reflow -- the caret's slot math, the paint height -- see an empty text.
  wrappedLines: undefined
  wrappedLineSlots: undefined
  softWrap: true

  backgroundColor: undefined

  # "left" / "right" / "center", set by the three alignment menu actions
  alignment: undefined

  # DO I GO WHEN AN EDIT ENDS WITH ME EMPTY: true for a text the text tool opens (PanelWdgt.openPendingText,
  # StretchableCanvasWdgt.openPendingText), so a tap that types nothing leaves nothing behind. The world destroys
  # me as an edit of mine ends with my text "" (WorldWdgt._editOfTextEnded), whenever that edit began -- the text
  # tool's text box after its first edit too. Any other text, emptied by a person or by a program, stays. A field
  # of mine, so a copy and a save keep it.
  goesWhenLeftEmpty: false

  # DOES MY BOX FOLLOW MY LETTERS: true from the text tool's opening of me off a drawing (PanelWdgt.openPendingText)
  # until that first edit of mine ends (noteEditEnded). While it is, my box is hugged to my letters at my set size at
  # each change of them (_followMyLettersNoSettle): it grows right as I am typed, a line taller at Enter, and a box
  # imposed on me (a page's re-lay at another size, a handle) restates my set size as the size my letters show in it
  # (_applyExtent). Otherwise I am the text box I am made as (TextWdgt.textBox): my letters fit my box. Left out of a
  # copy and a save, which carry no caret, so no edit of the copy or of the loaded text could end it: each arrives
  # an ordinary text box. A subclass's transient lists add to these (classStaticListMergedUpTheChain).
  boxFollowsItsLetters: false
  @serializationTransients: ["boxFollowsItsLetters"]
  @copyTransients: ["boxFollowsItsLetters"]

  heightOfPossiblyCroppedText: undefined
  widthOfPossiblyCroppedText: undefined

  #: initialization

  # Same head and same opts vocabulary as StringWdgt, which does all the assigning: every
  # option this class accepts is one StringWdgt already knows, and every default except the
  # placeholder text is StringWdgt's own. So this constructor assigns no option of its own: it
  # builds the wrapped-text model (above) and forwards.
  #
  # NOTHING here is a `@param`. A `@param` assigns its field unconditionally, so
  # `@backgroundTransparency = undefined` shadowed Widget's class-level default of 1 on every
  # construction; that undefined reached `ctx.globalAlpha` in _prepareTextBufferContext, and a
  # specified backgroundColor then painted nothing at all, silently
  # (docs/archive/dropped-background-fill-investigation.md). Options are immune by
  # construction — StringWdgt reads them in its body, behind a visible guard.
  constructor: (text, opts = {}) ->
    # the wrapped-text model is per-instance and exists for the whole of construction, the
    # inherited constructors included -- nothing in the chain may find it absent (declarations
    # above). ⚠ Built HERE rather than in the class body, so it must precede the forward below.
    @wrappedLines = []
    @wrappedLineSlots = []
    super (text ? "TextWdgt"), opts
    # override inherited properties:
    @textPossiblyCroppedToFit = @transformTextOneToOne @text

    @fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.SCALEUP
    @fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.CROP

  # A TEXT BOX: `text`, `opts` as my constructor takes them (a size, an ink), editable, its letters fitting its box
  # both ways -- grown to fill it (SCALEUP) and shrunk to fit it whole (SCALEDOWN), never cropped -- set middle-left.
  # The ONE construction of what the Text button makes (the product tables' text box row, AuthoringProducts, which names its box) and
  # of the text the text tool opens off a drawing (PanelWdgt.openPendingText, whose box starts as one line at the
  # pen's size and follows its letters through its first edit).
  @textBox: (text, opts = {}) ->
    box = new TextWdgt text, opts
    box.isEditable = true
    box.fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.SCALEUP
    box.fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.SCALEDOWN
    box.alignMiddle()
    box.alignLeft()
    box


  #: fitting

  # there are many factors beyond the font size that affect
  # the measuring, such as font style, but we only pass
  # the font size here because is the one we are going to
  # change when we do the binary search for trying to
  # see the largest fitting size.
  # The text fits when it fits my text area (my box less my item inset, StringWdgt's THE ITEM SHAPE).
  doesTextFitInExtent: (text = (@transformTextOneToOne @text), overrideFontSize) ->
    if text == ""
      return true
    doesItFit = @breakTextIntoLines text, overrideFontSize, @_textArea().extent()
    return doesItFit

  #: wrapping

  # The paragraph and word splits are keyed by their text alone: the split runs no code of mine, so
  # my own code (Widget._ownCodeKeySuffix, which keys every cache whose work runs some) cannot change it.
  getParagraphs: (text) ->
    cacheKey = text
    paragraphs = world.cacheForTextParagraphSplits.get cacheKey
    if paragraphs? then return paragraphs
    paragraphs = text.split "\n"
    world.cacheForTextParagraphSplits.set cacheKey, paragraphs
    paragraphs

  getWordsOfParagraph: (eachParagraph) ->
    cacheKey = eachParagraph
    wordsOfThisParagraph = world.cacheForParagraphsWordsSplits.get cacheKey
    if wordsOfThisParagraph? then return wordsOfThisParagraph
    wordsOfThisParagraph = eachParagraph.split " "
    wordsOfThisParagraph.push "\n"
    world.cacheForParagraphsWordsSplits.set cacheKey, wordsOfThisParagraph
    wordsOfThisParagraph

  replaceLastSpaceWithInvisibleCarriageReturn: (string) ->
    string = string.substr(0, string.length-1)
    string = string + StringWdgt.INVISIBLE_CARRIAGE_RETURN

  getWrappingData: (overrideFontSize, maxTextWidth, eachParagraph, wordsOfThisParagraph) ->
    cacheKey = @buildCanvasFontProperty(overrideFontSize) + "-" + maxTextWidth + "-" + eachParagraph.length + ":" + eachParagraph + @_ownCodeKeySuffix
    wrappingData = world.cacheForParagraphsWrappingData.get cacheKey


    if wrappingData? then return wrappingData
    wrappedLinesOfThisParagraph = []
    wrappedLineSlotsOfThisParagraph = []
    maxWrappedLineWidthOfThisParagraph = 0

    currentLine = ""
    slotsInParagraph = 0

    # currently unused: token-level wrapping (breaking a single too-long
    # token) is not implemented -- see the note below.
    carryoverFromWrappingLine = ""

    for word in wordsOfThisParagraph

      # TOKEN-LEVEL WRAPPING (breaking a single too-long token) is not implemented:
      # wrapping a token can shrink/grow the line, changing whether it still needs
      # to wrap -- no fixed point in general. Only safe if the box is width-
      # constrained but not height-constrained.


      if word is "\n"
        # we reached the end of the line in the
        # original text, so push the line and the
        # slotsInParagraph count in the arrays
        currentLine = @replaceLastSpaceWithInvisibleCarriageReturn currentLine
        wrappedLinesOfThisParagraph.push currentLine
        wrappedLineSlotsOfThisParagraph.push slotsInParagraph
        maxWrappedLineWidthOfThisParagraph = Math.max maxWrappedLineWidthOfThisParagraph, Math.ceil @measureText currentLine, overrideFontSize
        currentLine = ""
      else
        if maxTextWidth > 0 # there is a width limit, we might have to wrap
          # build a prospective line (current line + word)
          # and check it against the width limit.
          lineForOverflowTest = currentLine + word + " "
          w = Math.ceil @measureText lineForOverflowTest, overrideFontSize
          if w > maxTextWidth
            # overflowed: push the line *without the last word* --
            # that word starts the next line.

            currentLine = @replaceLastSpaceWithInvisibleCarriageReturn currentLine
            # if we don't do this test there is a strange behaviour
            # when one types a very long word
            if currentLine != StringWdgt.INVISIBLE_CARRIAGE_RETURN
              wrappedLinesOfThisParagraph.push currentLine
              wrappedLineSlotsOfThisParagraph.push slotsInParagraph
              maxWrappedLineWidthOfThisParagraph = Math.max maxWrappedLineWidthOfThisParagraph, Math.ceil @measureText currentLine, overrideFontSize
            currentLine = word + " "
          else
            # no overflow happened, so just proceed as normal
            currentLine = lineForOverflowTest
        else # there is no width limit, we never have to wrap
          currentLine = currentLine + word + " "
        slotsInParagraph += word.length + 1

    # words of this paragraph have been scanned
    wrappingDataCacheEntry = [wrappedLinesOfThisParagraph,wrappedLineSlotsOfThisParagraph,maxWrappedLineWidthOfThisParagraph, slotsInParagraph]
    world.cacheForParagraphsWrappingData.set cacheKey, wrappingDataCacheEntry
    wrappingData = wrappingDataCacheEntry

  # there are many factors beyond the font size that affect
  # how the text wraps, such as font style, but we only pass
  # the font size here because is the one we are going to
  # change when we do the binary search for trying to
  # see the largest fitting size.
  getTextWrappingData: (overrideFontSize, maxTextWidth, text, paragraphs, justCheckIfItFitsInThisExtent) ->
    # FIT_BOX_TO_TEXT renders at the SET font size and grows the box to the text
    # (it never scales the font or crops to fit), so never take the fit-check
    # fast-path and always measure at @originallySetFontSize. The behaviour
    # follows the mode, not the subclass, so a bare contained TextWdgt gets it too.
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      justCheckIfItFitsInThisExtent = null
      overrideFontSize = @originallySetFontSize

    # the entry keeps a pitch-derived height and fit verdict, so my line box is part of its key, and so
    # is code of my own (a linePitch of my own measures differently from my class's)
    cacheKey = @buildCanvasFontProperty(overrideFontSize) + "-" + maxTextWidth + "-" + text.length + ":" + text + "-" + justCheckIfItFitsInThisExtent + @_lineBoxCacheKeySuffix() + @_ownCodeKeySuffix
    textWrappingData = world.cacheForTextWrappingData.get cacheKey
    if textWrappingData? then return textWrappingData
    wrappedLinesOfWholeText = []
    wrappedLineSlotsOfWholeText = [0]
    maxWrappedLineWidthOfWholeText = 0
    cumulativeSlotAcrossText = 0
    previousCumulativeSlotAcrossText = 0

    for eachParagraph in paragraphs

      wordsOfThisParagraph = @getWordsOfParagraph eachParagraph



      ## LATER FOR ANOTHER TIME IS TO MAKE THE PAINTING ALSO FAST.
      ## You'd also love to cache the bitmap of each paragraph
      ## rather than keeping one huge bitmap.
      ## so this wouldn't be a BackBuffer anymore
      ## SO this class would keep no backBuffer of its own.
      ## cause there would be a paint method and it would
      ## compose the
      ## it would be much better to handle AND in theory
      ## the single bitmaps per paragraph would be easy
      ## to cache and could be created
      ## only on demand if they ever get damaged.
      ## GET THE stringWidget2 to cache the actual bitmap that they
      ## generate so you can use that too from here, cause there
      ## might be a lot of reuse rather than re-painting the
      ## text all the times or even a paragraph.

      # takes the text, word by word, and re-flows
      # it according to the available width for the
      # text (if there is such limit).
      # The end result is an array of lines
      # called @wrappedLines, which contains the string for
      # each line (excluding the end of lines).
      # Also another array is created, called
      # @wrappedLineSlots -- one entry longer than @wrappedLines:
      # a leading 0, then the cumulative count of characters
      # consumed up to the end of each line (each line counts
      # its invisible trailing carriage-return/space slot), so
      # @wrappedLineSlots[row] is the slot where row starts.
      #  example: original text: "Hello\nWorld"
      # then @wrappedLines[0] = "Hello" @wrappedLines[1] = "World"
      # and @wrappedLineSlots = [0, 6, 12]
      # Note that this algorithm doesn't work in case
      # of single non-spaced words that are longer than
      # the allowed width.
      
      wrappingData = @getWrappingData overrideFontSize, maxTextWidth, eachParagraph, wordsOfThisParagraph

      # we either cache-hit wrappingData or we re-built it
      [wrappedLinesOfThisParagraph, wrappedLineSlotsOfThisParagraph, maxWrappedLineWidthOfThisParagraph, slotsInParagraph] = wrappingData

      previousCumulativeSlotAcrossText = cumulativeSlotAcrossText
      cumulativeSlotAcrossText += slotsInParagraph
      wrappedLinesOfWholeText = wrappedLinesOfWholeText.concat wrappedLinesOfThisParagraph
      advancedWrappedLineSlotsOfThisParagraph =  wrappedLineSlotsOfThisParagraph.map (i) -> i + previousCumulativeSlotAcrossText
      wrappedLineSlotsOfWholeText = wrappedLineSlotsOfWholeText.concat advancedWrappedLineSlotsOfThisParagraph
      maxWrappedLineWidthOfWholeText = Math.max maxWrappedLineWidthOfWholeText, maxWrappedLineWidthOfThisParagraph

      if justCheckIfItFitsInThisExtent?
        heightOfPossiblyCroppedText = (wrappedLineSlotsOfWholeText.length - 1) * @linePitch(overrideFontSize)
        if heightOfPossiblyCroppedText > justCheckIfItFitsInThisExtent.y or maxWrappedLineWidthOfWholeText > justCheckIfItFitsInThisExtent.x
          world.cacheForTextWrappingData.set cacheKey, false
          return false



    if justCheckIfItFitsInThisExtent?
      world.cacheForTextWrappingData.set cacheKey, true
      return true
    heightOfPossiblyCroppedText = wrappedLinesOfWholeText.length * @linePitch(overrideFontSize)
    textWrappingDataCacheEntry = [wrappedLinesOfWholeText, wrappedLineSlotsOfWholeText, maxWrappedLineWidthOfWholeText, heightOfPossiblyCroppedText]
    world.cacheForTextWrappingData.set cacheKey, textWrappingDataCacheEntry
    textWrappingData = textWrappingDataCacheEntry

  # there are many factors beyond the font size that affect
  # how the text is broken, such as font style, but we only pass
  # the font size here because is the one we are going to
  # change when we do the binary search for trying to
  # see the largest fitting size.
  breakTextIntoLines: (text = (@transformTextOneToOne @text), overrideFontSize, justCheckIfItFitsInThisExtent, widthOverride) ->

    # FIT_BOX_TO_TEXT always breaks the text at the SET font size (the box is what
    # grows; the font is never scaled), and never answers a fit check: getTextWrappingData
    # applies both, and so does my key below, so a text sizing its box to its text and a
    # text fitted to its box never share an entry.
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      overrideFontSize = @originallySetFontSize
      justCheckIfItFitsInThisExtent = undefined

    # Easy, lazy way to get soft-wrapping.
    # TODO you can actually simplify lots of code in the
    # case of soft-wrapping as really there is a lot
    # less to measure and the wrapping becomes trivial.
    # Also testing if it fits in an extent can be made
    # really easy.
    if @softWrap
      # widthOverride lets the pure measure (preferredExtentForWidth, §4.1 proper-layouts)
      # wrap at an EXPLICIT available width instead of the applied @width(). Without it this
      # is the unchanged commit path: an undefined override falls through to @width().
      # This is the ONE seam through which BOTH the fit check (doesTextFitInExtent) and the
      # render wrap (reflowText) get their width. Either width is a BOX's: my text wraps at it
      # less my item inset at each side (StringWdgt's THE ITEM SHAPE; none when I wear none).
      widgetWidth = (widthOverride ? @width()) - 2 * @_textInset().x
    else
      widgetWidth = Number.MAX_VALUE

    # what this caches is getTextWrappingData's answer, which reads my line box and my code (my own
    # getParagraphs, say)
    cacheKey = text.length + ":" + text + "-" + @buildCanvasFontProperty(overrideFontSize) + "-" + widgetWidth + "-" + justCheckIfItFitsInThisExtent + @_lineBoxCacheKeySuffix() + @_ownCodeKeySuffix
    textWrappingData = world.cacheForTextBreakingIntoLinesTopLevel.get cacheKey
    if textWrappingData? then return textWrappingData


    

    paragraphs = @getParagraphs text

    textWrappingData = @getTextWrappingData overrideFontSize, widgetWidth, text, paragraphs, justCheckIfItFitsInThisExtent


    world.cacheForTextBreakingIntoLinesTopLevel.set cacheKey, textWrappingData
    return textWrappingData

  #: layout

  # §4.1 PURE MEASURE (proper-layouts): the side-effect-free preferred extent of this
  # wrapping text -- round+min-extent clamp MUST mirror __commitExtent (byte-matches the
  # commit). Campaign history: docs/archive/proper-layouts-4.1-pure-measure-campaign-plan.md
  # The box is my text's extent plus my item inset at each side (_reLayoutSelf's arithmetic): wrapping,
  # my text wraps at the box's width less the inset (breakTextIntoLines).
  preferredExtentForWidth: (availW) ->
    # a non-growing text keeps its box (FIT_TEXT_TO_BOX scales/crops the text, it does not
    # size to it), so its preferred extent is simply its current extent.
    if @fittingSpec != FittingSpecText.FIT_BOX_TO_TEXT then return @extent()
    inset = @_textInset()
    if @softWrap
      wrapW = Math.round availW
      minExtent = @getMinimumExtent()
      if minExtent? and wrapW < minExtent.x then wrapW = minExtent.x
      tuple = @breakTextIntoLines @text, @originallySetFontSize, @extent(), wrapW
      measuredWidth = wrapW
    else
      veryWideExtent = new Point 10000000, 10000000
      tuple = @breakTextIntoLines @text, @originallySetFontSize, veryWideExtent
      measuredWidth = tuple[2] + 2 * inset.x   # the natural (un-wrapped) max line width, inset
    measuredHeight = tuple[0].length * @linePitch(@originallySetFontSize) + 2 * inset.y
    return new Point measuredWidth, measuredHeight

  # Wrapping text is FILL-CLASS in a stack BY TYPE: its box tracks the column and the text
  # re-wraps to it -- that is what wrapping MEANS -- so a FIT_BOX_TO_TEXT text gets an
  # EXPLICIT grow 1 instead of the base add-time derivation (which would freeze a paragraph
  # dropped narrower than the column at its drop width, killing the re-wrap-on-resize
  # affordance -- asserted by macroStackPanelLooseWhenEmptyTightWhenFilled image_3). The
  # class-owned-explicit-grow pattern mirrors the fixed/aspect pair's grow 0 (IconWdgt /
  # AnalogClockWdgt -- SimpleSpreadsheetWdgt has been a grow-1 fill since F6, per
  # RatioLockedWdgt's header). A FIT_TEXT_TO_BOX text keeps its box (see the
  # measure above), so it keeps the base derivation; so does a spec that already carries a
  # decided grow (a prior placement's derivation or a user's elasticity edit) -- the ?= only
  # fills UNDECIDED. (U1 -- sizing-model unification §9.5.)
  initialiseDefaultVerticalStackLayoutSpec: ->
    super
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      @_contentStackSpec.grow ?= 1

  #: fitting

  # adjust the data models behind the text. E.g.
  # is it going to be shown as cropped? What size
  # is it going to be? How is the text broken down
  # into rows?
  # this method doesn't draw anything.
  reflowText: ->
    super
    [@wrappedLines,@wrappedLineSlots,@widthOfPossiblyCroppedText,@heightOfPossiblyCroppedText] =
      @breakTextIntoLines @textPossiblyCroppedToFit, @fittingFontSize


    return @heightOfPossiblyCroppedText

  # multi-line variant of the StringWdgt helper: size the box to the NATURAL,
  # un-soft-wrapped text — the widest hard-newline-separated line × the line
  # count (width = maxLineWidth, height = lines × linePitch). softWrap is turned
  # OFF so the text never re-wraps to the container; the box just hugs the text.
  # A parent may BOUND the hug (widthMyHuggingTextWrapsAt, asked through ?(): a pop-up's message
  # title, FrameBarWdgt): where the natural text would make my box wider than that bound, the box is
  # the bound instead, softWrap ON, and the height the line count of my text wrapped at the bound
  # less my inset -- the width every later break of my text wraps at (breakTextIntoLines reads my
  # width), so the reflow below and each repaint break the very lines measured here. A text within
  # the bound, and every text whose parent states none, hugs exactly as above.
  # See StringWdgt::sizeToTextAndDisableFitting for the full rationale — only the HUG is overridden here:
  # StringWdgt's core (_sizeToTextAndDisableFittingNoSettle: this hug, then the managing parent told
  # through the phase-valve) and its public settle-wrap dispatch straight to it, so a menu item's or a
  # tooltip's TextWdgt label is told to its container exactly as a StringWdgt one is. The same constraint
  # holds (StringWdgt._sizeToTextAndDisableFittingInMyParentsArrangeNoSettle): called directly only where
  # my parent's arrange is under way or owed, with that arrange placing me (MenuItemWdgt._createLabel).
  _sizeToTextAndDisableFittingInMyParentsArrangeNoSettle: ->
    # remember the box-hug, as StringWdgt's core does: a later setFontSize / setText re-hugs the text
    # instead of fitting the new size into the box sized for the old one
    @autoSizeBoxToText = true
    softWrapBefore = @softWrap
    fittingChanges = @fittingSpecWhenBoundsTooLarge isnt FittingSpecTextInLargerBounds.FLOAT or @fittingSpecWhenBoundsTooSmall isnt FittingSpecTextInSmallerBounds.SCALEDOWN
    @softWrap = false
    @fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.FLOAT
    @fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.SCALEDOWN
    # softWrap == false → breakTextIntoLines uses an unbounded width, so lines
    # split only on hard "\n" and maxLineWidth is the natural text width.
    text = @transformTextOneToOne @text
    [lines, lineSlots, naturalWidth, heightOfLines] = @breakTextIntoLines text, @originallySetFontSize
    # the box is the text plus my item inset at each side (none when I wear no item shape) -- or my
    # parent's bound, my text wrapped at it less that inset, when the text would make me wider
    inset = @_textInset()
    widthOfBox = (Math.max naturalWidth, 1) + 2 * inset.x
    bound = @parent?.widthMyHuggingTextWrapsAt?()
    if bound? and widthOfBox > bound
      @softWrap = true
      widthOfBox = bound
      heightOfLines = (@getTextWrappingData @originallySetFontSize, bound - 2 * inset.x, text, @getParagraphs text)[3]
    # my soft wrap and fitting, which my menu's rows tick on, are announced where they change (as every writer
    # of them does)
    world.dataflow?.markNonValueChange @ if fittingChanges or @softWrap isnt softWrapBefore
    heightOfText = Math.max heightOfLines, (@linePitch @originallySetFontSize)
    @__commitExtent new Point widthOfBox, heightOfText + 2 * inset.y
    @reflowText()

  # MY BOX FOLLOWS MY LETTERS (while boxFollowsItsLetters: the text tool's text box, in its first edit): my box is
  # hugged to my letters at my set size (_extentOfMyLettersAt), my fitting and my soft wrap left as they are -- a
  # text box's, so they fill the box at exactly that size -- and, where the box changed, my holder is told. Where
  # my holder keeps a record of my place (a slide's page: StretchLayoutSpec.reTakeExtentFor) its far edges are
  # re-taken from my new extent AT ONCE, before the holder's re-lay this schedules, which would otherwise grant me
  # the box I had. The holder is told through the phase valve (_scheduleRelayoutRespectingPhase), as the generic
  # hug's core tells it (StringWdgt._sizeToTextAndDisableFittingNoSettle): my letters' seam may run inside a pass.
  _followMyLettersNoSettle: ->
    boxChanged = @__commitExtent @_extentOfMyLettersAt @originallySetFontSize
    # public-call-sanctioned: reflowText is a public text method — macros call it directly
    # (macroBoxTransparencyAndColorChanging), so it stays public; consciously reused by this hug, as by the generic one.
    @reflowText()
    return unless boxChanged
    @_changed()
    return unless @parent?
    @layoutSpec?.reTakeExtentFor? @  if @_enclosingIslandFigure() is @
    @parent._scheduleRelayoutRespectingPhase()

  # THE ONE SEAM EVERY CHANGE OF MY LETTERS ENDS AT (StringWdgt's): while my box follows my letters it hugs them
  # (above); otherwise the contained-text re-fit StringWdgt runs.
  _reflowContainedTextThenInvalidateLayout: ->
    if @boxFollowsItsLetters then @_followMyLettersNoSettle() else super()

  #: layout

  # FIT_BOX_TO_TEXT layout pass: resize our OWN extent to hug the text. This is
  # the contained-text engine — gated by the mode, so ANY TextWdgt used as window
  # / panel / scroll content (not just a SimpleTextWdgt) re-wraps +
  # auto-heights. It belongs in this LAYOUT pass, NOT in reflowText / the paint
  # path (_createRefreshOrGetBackBuffer must not change the extent — it only
  # recomputes the paint height).
  #   - softWrap ON  → HEIGHT_ADJUSTS_TO_WIDTH: keep the width (the container
  #     feeds it), wrap the text to it, the height follows the line count.
  #   - softWrap OFF → the box hugs the NATURAL (un-wrapped) text width — the
  #     "code view" / horizontal-scroll case (old maxTextWidth == 0).
  # The text is always broken at @originallySetFontSize (the box grows; the font
  # is never scaled — see the render-path FIT_BOX_TO_TEXT branches above).
  # FIT_TEXT_TO_BOX (the default) keeps its given box → this is a no-op for it.
  _reLayoutSelf: ->
    super()

    if @fittingSpec != FittingSpecText.FIT_BOX_TO_TEXT then return

    # TIGHT or LOOSE: the box is the text's extent, plus my item inset at each side when where
    # I live dresses me as an item (StringWdgt's THE ITEM SHAPE), and the text wraps at the box's
    # width less that inset (breakTextIntoLines). Asked here, at every re-lay, so a re-parented
    # text takes its new place's fit (Widget._reactToBeingAdded re-lays it).
    inset = @_textInset()
    if @softWrap
      [@wrappedLines,@wrappedLineSlots,@widthOfPossiblyCroppedText,@heightOfPossiblyCroppedText] =
        @breakTextIntoLines @text, @originallySetFontSize, @extent()
      width = @width()
    else
      veryWideExtent = new Point 10000000, 10000000
      [@wrappedLines,@wrappedLineSlots,@widthOfPossiblyCroppedText,@heightOfPossiblyCroppedText] =
        @breakTextIntoLines @text, @originallySetFontSize, veryWideExtent
      width = @widthOfPossiblyCroppedText + 2 * inset.x

    height = @wrappedLines.length * @linePitch(@originallySetFontSize) + 2 * inset.y

    # fittingSpecBoxWhichDimensionAdjusts is HEIGHT_ADJUSTS_TO_WIDTH — the only
    # configuration any current caller uses (and what the default encodes). The
    # WIDTH_ADJUSTS_TO_HEIGHT variant is reserved: it is stored + part of
    # createBufferCacheKey so a future opt-in re-renders, but its sizing is left
    # for the first caller that needs it.
    @__commitExtent new Point width, height

    @_changed()

  #: geometry

  # a FIT_BOX_TO_TEXT widget re-wraps + re-heights to the new measure whenever its
  # extent is set by the layout (a container resize feeds it the width). Gated by
  # the mode, so it is a no-op for a normal free-floating (FIT_TEXT_TO_BOX)
  # TextWdgt.
  #   While my box follows my letters (boxFollowsItsLetters), a box IMPOSED on me -- my holder's re-lay at another
  # size, a handle -- that changes my extent restates my set size as the size my letters show in it, stood in
  # LEAST_FONT_SIZE..MOST_FONT_SIZE as a size set is (StringWdgt._setFontSizeNoSettle), so the next change of my
  # letters hugs them at the size they show instead of jumping back to the one set before. A plain write, never
  # through the setter, whose seam would hug inside this arrange. A size shown is a whole one, so letters typed while
  # my holder shows me at another size may come back a size smaller at the first one. My own hug commits its extent
  # below this method (_followMyLettersNoSettle), so it restates nothing.
  _applyExtent: (aPoint) ->
    extentChanges = !aPoint.equals @extent()
    super
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT then @_reLayoutSelf()
    if extentChanges and @boxFollowsItsLetters
      # public-call-sanctioned: actualFontSizeUsedInRendering is the public read of the size my letters show,
      # re-fitting them first (the caret sizes itself by it; tests read it); consciously reused by this restate.
      shown = @actualFontSizeUsedInRendering()
      @originallySetFontSize = Math.round Math.min Math.max(shown, StringWdgt.LEAST_FONT_SIZE), StringWdgt.MOST_FONT_SIZE

  #: hit testing

  # MY SUBSTANCE IS MY LINES, each as wide as its own text: the row the point is in (rows one line
  # pitch tall from _textVerticalPosition, as my paint lays them: _createRefreshOrGetBackBuffer), and
  # within it the span that row's text covers. Off them -- past a short line's end, under my last
  # line in a taller box -- my claim is loose (Widget.yieldsPointerAt; what holds my whole box
  # instead: StringWdgt._holdsMyWholeBox).
  yieldsPointerAt: (aPoint) ->
    return false if @_holdsMyWholeBox()
    contentHeight = @reflowText()
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      contentHeight = @wrappedLines.length * @linePitch @originallySetFontSize
    pitch = @linePitch @fittingFontSize
    return false unless pitch > 0
    row = Math.floor (aPoint.y - @top() - @_textVerticalPosition contentHeight) / pitch
    return true unless row >= 0 and row < @wrappedLines.length
    width = Math.ceil @measureText @wrappedLines[row]
    left = @left() + @_textHorizontalPosition width
    not (aPoint.x >= left and aPoint.x < left + width)

  # AM I STILL BEING MADE BY A TOOL: while the drawing I stand on names me its pending stamp
  # (StretchableCanvasWdgt.pendingStamp: a text the text tool opened there, not stamped into it yet). Asked by
  # the hand's climb at a press and at a hover (ActivePointerWdgt.strokeHostOf): a press on a text a tool is
  # still making is the text's own -- it puts the caret back in it -- never the start of a stroke on what I
  # stand on, and no tool's feedback shows over me.
  isStillBeingMadeByATool: ->
    @parent?.pendingStamp is @

  #: drawing

  # THE RUNS OF ONE LOOK in a wrapped line `line` whose first character is slot `firstSlot` of the text
  # `kinds` was read from (CodeScanner.kindsOf): each {from, to, look}, columns of the line, `look` what
  # `looks` holds for its characters' kind (Theme.codeLooks), absent for plain. Neighbouring characters
  # whose kinds share a look are one run. A query of no text's state, so a test reads a line's runs
  # without reading its pixels.
  @runsOf: (line, firstSlot, kinds, looks) ->
    runs = []
    from = 0
    while from < line.length
      look = looks[kinds[firstSlot + from]]
      to = from + 1
      to++ while to < line.length and looks[kinds[firstSlot + to]] is look
      runs.push {from, to, look}
      from = to
    runs

  createBufferCacheKey: ->
    return super() +  "-" + @softWrap + @_codeLooksKey()

  # THE CODE AREA I STAND IN: the nearest container of mine that says it holds code (holdsCode, asked
  # through ?(): CodeAreaWdgt), or none. Asked of the place, never kept, as _codeReceiver asks.
  _codeAreaIStandIn: ->
    container = @parent
    while container?
      return container  if container.holdsCode?()
      container = container.parent
    undefined

  # THE LOOKS MY CODE IS DRAWN IN (Theme.codeLooks, one per kind CodeScanner tells), while the code area
  # I stand in shows CoffeeScript (its showsCoffeeScript); none for every other text, which draws its
  # lines as it always has. A query, so a test reads which texts show code without reading pixels.
  codeLooks: ->
    WorldWdgt.theme.codeLooks  if @_codeAreaIStandIn()?.showsCoffeeScript()

  # My code's looks as my buffer's key names them: nothing for a text that shows no code, which keys
  # its buffer exactly as before; else each kind's tint and weight, and the note's margin, so a text
  # moved into or out of a code area, or a changed look, re-renders. The kinds need no place in it:
  # they are a function of my text, which is in it.
  _codeLooksKey: ->
    looks = @codeLooks()
    return ""  unless looks?
    "-code" + ((look?.tint?.toString() ? "") + (if look?.bold then "b" else "") for look in looks).join(";") + "-" + WorldWdgt.theme.codeNoteMargin

  # THE NOTES OF MY CODE, read off its kinds: per wrapped line, the note it stands in, or undefined. A
  # NOTE ROW is a line whose first character that is not a space is a comment's, and the note rows that
  # follow one another are ONE NOTE, which _drawCodeLine draws as one block: from the nearest of its
  # rows' first characters (left) to the farthest of their last ones (right), each measured from its
  # line's start. A query, as codeLooks is.
  notesOf: (kinds) ->
    notes = []
    note = undefined
    for line, row in @wrappedLines
      shown = (@eliminateInvisibleCharacter line).replace /\s+$/, ""
      column = shown.search /\S/
      if column >= 0 and kinds[@wrappedLineSlots[row] + column] is CodeScanner.COMMENT
        note ?= left: Infinity, right: 0
        note.left = Math.min note.left, @measureText shown.slice 0, column
        note.right = Math.max note.right, @measureText shown
        notes[row] = note
      else
        note = undefined
    notes

  # ONE WRAPPED LINE OF CODE in its looks (`runs`, runsOf), its line box's top at `boxTop`. First the
  # tints, each over the whole line box, as far along it as _tintSpanOf says. Then the glyphs, every one
  # in my ink: a plain run in one go, a bold run glyph by glyph in my bold face. A column stands where my
  # caret and my selection say it does (slotCoordinates: the measured width of the line before it), so a
  # bold face that advances otherwise than the face I measure in moves no glyph off its cell.
  _drawCodeLine: (backBufferContext, line, x, boxTop, runs, note) ->
    pitch = @linePitch @fittingFontSize
    columnX = (column) => x + @measureText line.slice 0, column
    for run in runs when run.look?.tint?
      [left, right] = @_tintSpanOf run, line, x, note
      backBufferContext.fillStyle = run.look.tint.toString()
      backBufferContext.fillRect left, boxTop, right - left, pitch
    baseline = boxTop + @_lineInkOffset @fittingFontSize
    backBufferContext.fillStyle = @_textInk().toString()
    for run in runs
      piece = @eliminateInvisibleCharacter line.slice run.from, run.to
      continue  if piece.trim() is ""
      if run.look?.bold
        backBufferContext.font = StringWdgt.canvasFontOf @fontName, @fittingFontSize, true, @isItalic
        for character, column in piece
          backBufferContext.fillText character, (columnX run.from + column), baseline
        backBufferContext.font = @buildCanvasFontProperty()
      else
        backBufferContext.fillText piece, (columnX run.from), baseline
    return

  # WHERE THE TINT OF `run` REACHES along a line of code drawn from x, as [left, right] in whole pixels:
  # its own columns -- except the comment that opens a note row (`note`, notesOf), whose tint is its
  # note's block, codeNoteMargin out from the note's text on either side and no wider than me.
  _tintSpanOf: (run, line, x, note) ->
    if note? and (line.slice 0, run.from).trim() is ""
      margin = WorldWdgt.theme.codeNoteMargin
      return [(Math.max 0, Math.round(x + note.left) - margin), (Math.min @width(), Math.round(x + note.right) + margin)]
    [(Math.round x + @measureText line.slice 0, run.from), (Math.round x + @measureText line.slice 0, run.to)]

  # no changes of position or extent should be
  # performed in here
  _createRefreshOrGetBackBuffer: ->
    
    cacheKey = @createBufferCacheKey()

    cacheHit = world.cacheForImmutableBackBuffers.get cacheKey
    # A buffer I am not already showing -- a twin's too -- is met reflowed, my wrapping (wrappedLines,
    # wrappedLineSlots) mine for every reader of it, and the caret told: StringWdgt._createRefreshOrGetBackBuffer.
    return @backBuffer if cacheHit? and @backBuffer is cacheHit

    contentHeight = @reflowText()
    world.caret?.noteTextChanged()
    return @backBuffer = cacheHit if cacheHit?

    # FIT_BOX_TO_TEXT paints its text exactly lineCount × linePitch tall at the SET font
    # size (the box was already grown to this, plus my item inset, by _reLayoutSelf; here we
    # only recompute the paint height, we do NOT resize — see the "no extent changes" note above).
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      contentHeight = @wrappedLines.length * @linePitch @originallySetFontSize

    canvas = HTMLCanvasElement.createOfPhysicalDimensions()
    backBufferContext = canvas.getContext "2d"

    canvas.width = @width() * ceilPixelRatio
    canvas.height = @height() * ceilPixelRatio

    @_prepareTextBufferContext backBufferContext

    textVerticalPosition = @_textVerticalPosition contentHeight

    # now draw the actual text, line by line through the shared
    # _drawTextLine -- or, for a text showing code, through _drawCodeLine, in its looks, reading the
    # kinds of the very string the reflow just wrapped, so each line's slots index them. The per-line
    # x comes from the base _textHorizontalPosition
    # — the same function the caret/selection math (slotCoordinates) uses. Each line stands in
    # its line box, one pitch below the one before, and is drawn at the box's ink offset (the
    # LINE BOX queries in StringWdgt).
    pitch = @linePitch @fittingFontSize
    inkOffset = @_lineInkOffset @fittingFontSize
    looks = @codeLooks()
    if looks?
      kinds = CodeScanner.kindsOf @textPossiblyCroppedToFit
      notes = @notesOf kinds
    for line, row in @wrappedLines
      width = Math.ceil(@measureText line)
      x = @_textHorizontalPosition width
      lineTop = row * pitch

      # the line ends with its invisible break, which each draw strips
      if looks?
        @_drawCodeLine backBufferContext, line, x, lineTop + textVerticalPosition, (TextWdgt.runsOf line, @wrappedLineSlots[row], kinds, looks), notes[row]
      else
        @_drawTextLine backBufferContext, line, x, lineTop + inkOffset + textVerticalPosition

      # header line
      # NB the geometry means one wrapped line here and the whole fitting line at the
      # StringWdgt call site, so only the drawing is shared — the geometry is computed
      # here and passed in.
      if @isHeaderLine and @wrappedLines.length <= 1
        @_drawHeaderUnderline backBufferContext, (lineTop + pitch + textVerticalPosition), pitch, x, width

    @drawSelection backBufferContext

    @backBuffer = new BackBuffer canvas, backBufferContext
    world.cacheForImmutableBackBuffers.set cacheKey, @backBuffer
    return @backBuffer


  #: measuring

  # MY LETTERS' BOX at `size`: my widest line by as many lines as my text holds at that size's pitch, plus my inset
  # at each side -- each line as wide as soft wrap needs to keep it whole: a line of two words or more (a typed
  # trailing space included) wraps where it and the space after it are wider than my box (getWrappingData's
  # overflow test), so such a line is measured with that space; a line of one word never wraps. A box this extent
  # shows my letters at exactly `size`, its height binding (a line pitch grows with every whole size).
  _extentOfMyLettersAt: (size) ->
    lines = @getParagraphs @transformTextOneToOne @text
    widest = 1
    for line in lines
      widest = Math.max widest, Math.ceil @measureText (if line.includes " " then line + " " else line), size
    inset = @_textInset()
    new Point widest + 2 * inset.x, lines.length * (@linePitch size) + 2 * inset.y

  # answer the logical position point of the given index ("slot")
  # i.e. the row and the column where a particular character is.
  slotRowAndColumn: (slot) ->


    @reflowText()
    idx = 0
    # Note that this solution scans all the characters
    # in all the rows up to the slot. This could be
    # done a lot quicker by stopping at the first row
    # such that @wrappedLineSlots[theRow] <= slot
    # You could even do a binary search if one really
    # wanted to, because the contents of @wrappedLineSlots are
    # in order, as they contain a cumulative count...
    for row in [0...@wrappedLines.length]
      idx = @wrappedLineSlots[row]
      for col in [0...@wrappedLines[row].length]
        return [row, col]  if idx is slot
        idx += 1
    [@wrappedLines.length - 1, @wrappedLines[@wrappedLines.length - 1].length - 1]
  
  # Answer the position (in pixels) of the given index ("slot"): its boundary on its line, at
  # the top of the line's box (caretTopLeftAt moves it down to the caret box's top; a caret stands
  # just right of it).
  # This is in absolute world coordinates.
  # Accounts for horizontal alignment via _textHorizontalPosition (unlike
  # StringWdgt.slotCoordinates, which is left-justified only).
  slotCoordinates: (slot) ->
    # PURE geometry (see StringWdgt.slotCoordinates): the overflow hand-off to the pop-out editor that used to
    # be a side effect here moved to an explicit event-time step (handOffToPopoutEditorIfOverflowing, from
    # CaretWdgt.insert), so this read has no side effect and is safe inside the flush / at paint.
    @reflowText()
    [slotRow, slotColumn] = @slotRowAndColumn slot

    lineWidth = @measureText @wrappedLines[slotRow]
    xOffset = Math.ceil @measureText @wrappedLines[slotRow].substring(0,slotColumn)
    yOffset = slotRow * @linePitch @fittingFontSize

    textVerticalPosition = @_textVerticalPosition @heightOfPossiblyCroppedText
    textHorizontalPosition = @_textHorizontalPosition lineWidth

    x = @left() + xOffset + textHorizontalPosition
    y = @top() + yOffset + textVerticalPosition
    new Point x, y


  slotAtRow: (row, xPosition) ->

    if row > @wrappedLines.length
      return @textPossiblyCroppedToFit.length

    # a wrapped line ends with its invisible break, and a press past its last character picks that break's own
    # slot (endOfLine)
    line = @wrappedLines[row - 1]
    start = @wrappedLineSlots[Math.max(row - 1, 0)]
    @slotAtSingleLineString xPosition, line, start, start + line.length - 1


  pointIsAboveFirstLine: (aPoint) ->
    textVerticalPosition = @_textVerticalPosition @heightOfPossiblyCroppedText

    if aPoint.y - @top() < textVerticalPosition
      return 0

    return false
  
  # Returns the slot (index) closest to the given point
  # so the caret can be moved accordingly
  # Accounts for horizontal alignment (slotAtRow -> slotAtSingleLineString applies
  # the _textHorizontalPosition offset), not left-justified-only. A point in my padding picks
  # from the nearest point of my text area (StringWdgt._pointTakenOutOfPadding): the nearest
  # slot of the nearest line.
  slotAt: (aPoint) ->
    aPoint = @_pointTakenOutOfPadding aPoint

    if (isPointBeforeFirstLine = @pointIsAboveFirstLine aPoint) != false
      return isPointBeforeFirstLine

    textVerticalPosition = @_textVerticalPosition @heightOfPossiblyCroppedText

    row = 0

    # rows are whole line boxes, so a point between two lines' ink picks the line whose box it is in. The walk
    # stops one row past the last line (slotAtRow answers the text's end there), which also ends it for a text
    # fitted at size 0, whose line pitch is 0 and whose rows all stand at one height.
    while row <= @wrappedLines.length and aPoint.y - @top() > textVerticalPosition + row * @linePitch @fittingFontSize
      row += 1
    row = Math.max row, 1

    return @slotAtRow row, aPoint.x

  
  # the slot on the line above `slot`, under the column of `columnSlot` (the column the caret's vertical run keeps:
  # CaretWdgt._columnForVerticalMove)
  upFrom: (slot, columnSlot) ->
    [slotRow, slotColumn] = @slotRowAndColumn slot
    if slotRow < 1
      return 0
    return @slotAtRow slotRow, (@slotCoordinates columnSlot).x

  # the slot on the line below `slot`, under the column of `columnSlot` (as upFrom)
  downFrom: (slot, columnSlot) ->
    [slotRow, slotColumn] = @slotRowAndColumn slot
    if slotRow > @wrappedLines.length - 2
      return @textPossiblyCroppedToFit.length
    return @slotAtRow(slotRow+2, (@slotCoordinates columnSlot).x)
  
  startOfLine: (slot) ->
    # answer the first slot (index) of the line for the given slot
    [row] = @slotRowAndColumn slot
    @wrappedLineSlots[row]

  endOfLine: (slot) ->
    # answer the slot (index) indicating the EOL for the given slot: a wrapped line's string ends with
    # its invisible trailing break, and the EOL is that break's own slot, right after the line's last
    # visible character -- or, where that break is one character with what precedes it (a "\r\n"), that
    # character's start (TextSlots.slotAtOrBefore)
    [row] = @slotRowAndColumn slot
    TextSlots.slotAtOrBefore @text, @wrappedLineSlots[row] + @wrappedLines[row].length - 1

  #: wrapping

  toggleSoftWrap: ->
    @softWrap = not @softWrap
    @_changed()
    # ANNOUNCE it, so every open menu showing this row re-ticks. markNonValueChange rather than
    # markStale: soft wrap is not my VALUE (my value is my text), and saying otherwise would
    # re-deliver my text along my wire.
    world.dataflow.markNonValueChange @
    world.stopEditing()

  #: menus

  # what a reflecting menu row reads to decide whether it is ticked (MenuRowReflectionSpec.readerName)
  isSoftWrapping: -> @softWrap

  # my rows after my chain's text rows, and so before the connection block that closes the menu
  # (StringWdgt.addWidgetSpecificMenuEntries). A wrap is an edit, so content in VIEW mode
  # (sitsInViewModeContent) gets no "Soft wrap" row, as it gets none of my chain's rows, and a menu
  # left open across a flip greys it as it greys theirs (_editingRowEnablement); running the code
  # typed in me edits nothing, nor does finding what it names, so my run rows and my find row are
  # offered, and act, in either mode.
  _addTextMenuEntries: (menu) ->
    super
    unless @sitsInViewModeContent()
      menu.addLine()
      # the row SHOWS my soft-wrap state rather than being built from a snapshot of it, so a menu
      # left open while the state changes (another copy of this menu, a script) re-ticks instead of
      # lying
      menu.addMenuItem "Soft wrap", @, "toggleSoftWrap",
        reflection: MenuRowReflectionSpec.tickWhen @, "isSoftWrapping", true, "Soft wrap"
        enablement: @_editingRowEnablement()

    # my FIND row, in a group of its own, while my selection names something to find in code
    # (_nameToFindInCode): ahead of the run rows, since a code text whose place names no code receiver (a
    # class's member, a paint tool's recipe) offers it all the same
    if @_nameToFindInCode()?
      menu.addLine()
      @_addFindInCodeMenuEntry menu

    # my RUN rows, in a group of their own: code typed in me runs against what the place I stand in
    # names (_codeReceiver), and where it names nothing I offer none. The selection rows only while
    # something other than blanks is selected.
    return unless @_codeReceiver()?
    menu.addLine()
    if @selection().trim() != ''
      menu.addMenuItem "Run selection", @, "runSelection"
      menu.addMenuItem "Show selection", @, "showSelection", toolTip: "run the\nselected code\nand show its value"
      menu.addMenuItem "Inspect selection", @, "inspectSelection", toolTip: "run the\nselected code\nand inspect its value"
    menu.addMenuItem "Run contents", @, "runContents"

  #: style

  setAlignmentToLeft: ->
    @alignment = "left"
    @_changed()
  
  setAlignmentToRight: ->
    @alignment = "right"
    @_changed()
  
  setAlignmentToCenter: ->
    @alignment = "center"
    @_changed()
  
  #: testing

  # Multi-line text inserts a newline on Enter rather than accepting -- override of
  # StringWdgt.enterKeyAccepts, inherited by all TextWdgt subclasses. (type-test-elimination campaign)
  enterKeyAccepts: ->
    false

  #: editing
  edit: ->
    # force a repaint on entering edit
    # mode; the actual editing setup is
    # StringWdgt's (super).
    @_changed()
    return super

  # AN EDIT OF MINE HAS ENDED (told by the world as it ends one: WorldWdgt._editOfTextEnded, at either caret
  # teardown -- Escape, a tap elsewhere, a stroke of another tool on me, my being put away -- never at a press back
  # in me, which keeps my edit): my box stops following my letters (boxFollowsItsLetters), and from here on I am the
  # text box I am made as, my letters fitting my box. Every other text is told too, and takes no field of its own by it.
  #   MY TYPING FROM NO LETTERS BELONGS TO MY MAKING. Where I go when an edit leaves me empty (goesWhenLeftEmpty: a
  # text the text tool opened, a page's note or a drawing's pending text) and the history of my typing leads back to no
  # letters (StringWdgt.undoLeadsBackToNoLetters: my first edit's does), I forget it: an undo from outside me, which
  # takes back a whole edit, would leave me standing empty. What takes back that typing is what takes back my making,
  # the step of the page I was made on (PanelWdgt.noteWidgetMadeOnMe), and I go with my letters. A later edit of me
  # starts from letters, and its typing is kept.
  #   WHOEVER FOLLOWS MY CHANGES HEARS HOW MY TEXT STANDS, once more, now that nobody is typing in me
  # (checkIfTextContentWasModifiedFromTextAtStart, the notice each change of my text gives): a follower that waits
  # for an edit to end before taking my text takes it here (CalculatingPatchNodeWdgt.textContentModified: a node's
  # formula). The others are told what they were told at my last change.
  noteEditEnded: ->
    @boxFollowsItsLetters = false  if @boxFollowsItsLetters
    @forgetUndoHistory()  if @goesWhenLeftEmpty and @undoLeadsBackToNoLetters()
    @checkIfTextContentWasModifiedFromTextAtStart()
    return

  #: evaluating code

  # The object code typed in me runs against, asked of the place I stand in rather than kept in a
  # field: the nearest container of mine that DEFINES codeReceiver answers, and its answer stands
  # even when it is nothing. The world answers itself, at the root of every climb; a tool that
  # names a receiver answers on the way up (ConsoleWdgt: its target; MemberEditorWdgt: its member's
  # holder, while that holder's members are edited as an object's, and nothing otherwise). A text no
  # container of which answers -- one outside the world and every tool -- has none.
  _codeReceiver: ->
    container = @parent
    while container?
      return container.codeReceiver() if container.codeReceiver?
      container = container.parent
    undefined

  # My RUN actions -- the run rows I add to my menu (_addTextMenuEntries), and a console's buttons
  # -- run typed code against my code receiver, asked as they run (_runningTypedCode). Show shows
  # every value the code answered, undefined included, as a value (_informOfValue: a show answers
  # every value, and Run is the gesture that shows nothing); Inspect inspects what the code answered,
  # where it answered something. A selection runs as it is selected, its indentation
  # included: whole indented lines compile as they stand and would not once trimmed. A run leaves
  # my editing as it finds it: the caret stays and so does the selection that ran, to run again or
  # to edit (re-entering the edit would drop the selection, and open the pop-out editor on a text
  # that does not fit).
  runContents: ->
    @_runningTypedCode @text

  runSelection: ->
    @_runningTypedCode @selection()

  showSelection: ->
    @_runningTypedCode @selection(), (value) => @_informOfValue value

  inspectSelection: ->
    result = @_runningTypedCode @selection()
    if result? then @spawnInspector result

  # Run typed code against my code receiver as every run gesture runs a person's code
  # (Widget._runningTypedCodeAgainst): text that is not code is reported beside the hand rather than
  # thrown at the world, and code that ran tells the receiver. The receiver is asked again here, at the
  # run: a row offered while I stood in a place that names one can be clicked after I moved to one that
  # names none (a pinned menu, a window closed into the bin), and then I say so instead of running
  # nothing silently. withTheValue, when given, is handed the value once the code has run
  # (Widget._runningTypedCodeAgainst): code that ran against nothing, or did not compile, has none.
  _runningTypedCode: (code, withTheValue) ->
    receiver = @_codeReceiver()
    unless receiver?
      @inform "There is nothing here for this code to run against"
      return undefined
    @_runningTypedCodeAgainst receiver, code, withTheValue

  #: finding in code

  # A NAME AS CODE WRITES IT, read whole: one name (letters, digits, "_" and "$", not opening with a digit),
  # with or without an "@" before it, or a class's name and a member's joined by one "." -- the only texts
  # a find in code reads (nameReadInCode).
  @_NAME_IN_CODE: /^(@?)([A-Za-z_$][\w$]*)$|^([A-Za-z_$][\w$]*)\.([A-Za-z_$][\w$]*)$/

  # WHAT `text`, its blanks trimmed, NAMES AS CODE (_NAME_IN_CODE): {name, memberOnly} for one name,
  # memberOnly where an "@" stands before it (a member of what the code runs against, never a class);
  # {className, name} for "Class.member"; undefined for any other text -- an expression, a call, a name
  # with two "." in it, nothing. Read by the text that offers a find (_nameToFindInCode) and by the find
  # (InspectorBrowserWdgt.findInCode). A query.
  @nameReadInCode: (text) ->
    match = TextWdgt._NAME_IN_CODE.exec text.trim()
    return undefined  unless match?
    if match[2]? then {name: match[2], memberOnly: match[1] is "@"} else {className: match[3], name: match[4]}

  # THE NAME MY SELECTION READS AS, to be found in code: my selection, its blanks trimmed, while it reads
  # as a name (TextWdgt.nameReadInCode) and I stand in a code area (_codeAreaIStandIn) of an artifact that
  # ships the code browser's part (world.parts.isAvailable: a `lean` build ships none); else undefined.
  # Asked as a menu of mine is built, to offer the row (_addTextMenuEntries, _userModeMenuTitle), and
  # again as the row is pressed (findSelectionInCode).
  _nameToFindInCode: ->
    return undefined  unless world.parts.isAvailable("meta-tools") and @_codeAreaIStandIn()?
    selected = @selection().trim()
    selected  if TextWdgt.nameReadInCode(selected)?

  # FIND IN CODE: the class or the member my selection names, found among every class's code and shown
  # in a code browser beside the window I stand in, or in a menu or a bubble by the hand
  # (MenusHelper.findInCode, the door into the code browser's part). The action of my "Find in code"
  # row; it reads my selection at the press, as my run rows read theirs, so a row pressed while the
  # selection names nothing -- a menu a person pinned, pressed after the selection changed -- says so
  # instead of finding nothing silently.
  findSelectionInCode: ->
    name = @_nameToFindInCode()
    if name? then menusHelper.findInCode name, @ else @inform "select one name\nto find it in code"
    return

  # MY "Find in code" ROW, the one statement of it in the two menus that offer it: my rows in a
  # developer's menu (_addTextMenuEntries) and, in user mode, the menu I then build
  # (_addUserModeMenuEntries). No "…": it asks nothing more before it finds.
  _addFindInCodeMenuEntry: (menu) ->
    menu.addMenuItem "Find in code", @, "findSelectionInCode", toolTip: "open a code browser\non what this name names"

  # MY USER-MODE MENU (Widget.buildContextMenu: a widget that offers rows a person uses in user mode gets
  # a menu of its own holding them). I offer one row, "Find in code", while my selection names something
  # to find (_nameToFindInCode), and the menu is titled by the person's word for what they pressed,
  # "code"; with nothing to find I offer none and answer no title, so a right-click or a press-and-hold on
  # me climbs on to the desktop's menu, as it does from any widget.
  _userModeMenuTitle: ->
    "code"  if @_nameToFindInCode()?

  _addUserModeMenuEntries: (menu) ->
    @_addFindInCodeMenuEntry menu

  #: event handling

  # selects the whole line (if it's wrapped, just
  # what sits on the very line, not what wraps
  # above or under). Just like normal editors. Only while I take typing (isTextEntryField).
  tripleActivated: ->
    if @isTextEntryField()
      [row, column] = @slotRowAndColumn world.caret?.slot
      slotBeginOfLine = @slotAtRow row + 1, 0
      slotsInRow = @wrappedLineSlots[row + 1]
      @selectBetween slotBeginOfLine, slotsInRow
      world.caret?.gotoSlot slotsInRow



