# The single string-input field, backed by the modern StringWdgt.
# The field BOX follows @width() (flexible, set by the containing menu/prompt layout);
# the inner StringWdgt is given a generous fixed width + SCALEDOWN so short values never
# render "cropped" — that keeps StringWdgt.edit on its INLINE branch (e.g.
# PromptWdgt.takeSliderValue calls @text.edit() on every
# slider step and must NOT pop the "edit:" prompt).
# A stringWidget that can "scroll" as the cursor moves along the text
# but note that there are no scrollbars, since the container
# is just a Panel not a Viewport.
#
# I wear a text field's look, read as I am painted (StringFieldAppearance): a borderless well
# rounded at textFieldCornerRadius, in the textFieldFill role (_surfaceFill) until a colour is set
# on me. Like every panel I hold no colour of my own, so a field saved, loaded or duplicated wears
# the look of the world it is shown in. My whole box is my press target, the well's rounded corners
# included.

class StringFieldWdgt extends PanelWdgt

  colloquialName: ->
    "text field"

  defaultContents: undefined
  minTextWidth: undefined
  fontSize: undefined
  fontStyle: undefined
  isBold: undefined
  isItalic: undefined
  isNumeric: undefined
  text: undefined
  isEditable: true
  # my as-built width, frozen at the first menuEntryPreferredWidth ask (see
  # that method); declared so Duplicator duplication carries it.
  menuEntryNaturalWidth: undefined
  # MY TEXT'S SCROLL: how far, in whole pixels, my text stands right of where I pin it -- 0 until a caret
  # at the end of a line longer than my well scrolls it left (CaretWdgt's horizontal clamp, through
  # scrollTextByNoSettle). The scroll is mine, as a viewport's offset is its own: every placement of my
  # text reads it (_reLayoutChildren), so no re-lay of mine puts a scrolled text back at my edge.
  textScrollX: 0

  # The entry text's font is a ROLE, as StringWdgt's is: `fontRole` gives its family, size and
  # weight, and an explicit fontStyle / fontSize / isBold overrides that member. Without a role the
  # text is 12 px, plain, in the prompt role's family. The role is resolved into my three font
  # fields here and not kept; the text I build reads those.
  constructor: (@defaultContents = "", opts = {}) ->
    @minTextWidth = opts.minTextWidth ? 100
    fontRole = opts.fontRole
    @fontSize = opts.fontSize ? fontRole?.size ? 12
    @fontStyle = opts.fontStyle ? fontRole?.family ? WorldWdgt.theme.fonts.prompt.family
    @isBold = opts.isBold ? fontRole?.bold ? false
    @isItalic = opts.isItalic ? false
    @isNumeric = opts.isNumeric ? false
    super()
    @appearance = new StringFieldAppearance @

  # the fill my StringFieldAppearance paints my well in while I hold no colour of my own (it paints
  # no border, so it never asks the panel's _surfaceStroke)
  _surfaceFill: ->
    WorldWdgt.theme.textFieldFill

  # As a menu entry, answer my natural width as DERIVED in
  # calculateAndUpdateExtent (max(minTextWidth, text width) — every prompt
  # builder runs it right after adding me). The `?=` arm only covers a field
  # built without that derivation: freeze the as-built width at the first ask.
  # Either way the answer is stretch-immune — the old `@width()` read-back
  # reported the post-stretch width forever, the no-shrink ratchet
  # (menu-row-conformance plan, Phase 1).
  menuEntryPreferredWidth: -> @menuEntryNaturalWidth ?= @width()

  # I am a size-tracking container of my one child: the inner text tracks my
  # frame -- pinned at my origin +(5,2), shifted sideways by its scroll
  # (textScrollX), at the generous fixed 300x18 (see the header comment:
  # SCALEDOWN keeps StringWdgt.edit on its INLINE branch).
  # Conforming to the engine's child contract (menu-row-conformance plan,
  # Phase 2d) replaces the old bespoke `_applyWidth` hook (whose
  # `@text._applyWidth 300` duplicated the 300 sizing _reLayoutSelf applies):
  # a rows-panel arrange sizes me via _setWidthSizeHeightAccordingly (virtual
  # _applyWidth + synchronous _reLayout since I now defer), and any base
  # _applyExtent resize schedules my _reLayout via the valve -- both end HERE.
  # A re-lay keeps the scroll, so a caret editing my text finds it where its
  # clamp left it. A re-lay that put the text back at my edge would have the
  # caret's follow slide it back and visit again to confirm, in the same flush --
  # and a code change re-lays every widget while a prompt still stands
  # (WorldWdgt.noteCodeChanged, from an Add… prompt's OK).
  _reLayoutChildren: ->
    return unless @text?
    @text._applyBounds (@position().add new Point 5 + @textScrollX, 2), new Point 300, 18

  # whether I keep the scroll of aWidget: of my text, which a caret's clamp then
  # scrolls through me (scrollTextByNoSettle) rather than moving it itself
  keepsTheScrollOf: (aWidget) ->
    aWidget is @text

  # MY TEXT SCROLLED SIDEWAYS by dx whole pixels -- a caret's clamp keeping its
  # box inside my well (CaretWdgt._slideTargetBy): the scroll noted and the text
  # placed by it. Settles nothing: the caret's pass runs in a flush, or inline in
  # the event that moved it.
  scrollTextByNoSettle: (dx) ->
    @textScrollX += dx
    @_reLayoutChildren()

  _reLayout: (newBoundsForThisLayout) ->
    super
    @_reLayoutChildren()

  calculateAndUpdateExtent: ->
    txt = (if @text then @getValue() else @defaultContents)
    measuringText = new StringWdgt txt,
      fontSize: @fontSize
      fontName: @fontStyle
      bold: @isBold
      italic: @isItalic
      numeric: @isNumeric
    measuringText.fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.SCALEDOWN
    # THIS is the field's natural-width derivation — capture it for
    # menuEntryPreferredWidth at the source rather than reading applied
    # geometry back later (menu-row-conformance plan, Phase 1).
    @menuEntryNaturalWidth = Math.max @minTextWidth, measuringText.width()
    # the measurer is an orphan INSTRUMENT, never a child: destroy it (through the
    # non-settling core -- this runs inside the prompt build's settle) or the
    # instances registry keeps it alive forever, one leaked StringWdgt per prompt.
    measuringText._fullDestroyNoSettle()
    @_applyWidth @menuEntryNaturalWidth

  _reLayoutSelf: ->
    super()
    txt = (if @text then @getValue() else @defaultContents)
    if !@text?
      @text = new StringWdgt txt,
        fontSize: @fontSize
        fontName: @fontStyle
        bold: @isBold
        italic: @isItalic
        numeric: @isNumeric
      @text.isNumeric = @isNumeric
      @text.isEditable = @isEditable
      @text.enableSelecting()
      @text.fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.SCALEDOWN
      # _addNoSettle (NOT add): _reLayoutSelf runs inside a layout pass -- and via
      # _reactToBeingAdded -> _reLayoutSelf inside another mutation's settle -- so a
      # self-settle here would re-enter the flush guard and throw.
      @_addNoSettle @text
    @_reLayoutChildren()
    @__commitExtent new Point @width(), 18

  # MY VALUE, read as a program reads it: my text's own text.
  # scripting API
  getValue: ->
    @text.text

  # MY VALUE, set as a program sets it: my text's own setter (StringWdgt.setText), any value taken as its text --
  # but a numeric field refuses a value that is no number, as its typing ignores such a key (StringWdgt.whyCannotTake):
  # a thrown Refusal, my value unchanged.
  # scripting API
  setValue: (aValue) ->
    Refusal.throwIfAny @text.whyCannotTake aValue
    @text.setText aValue

  # READ-ONLY principal pin: I hold my string in a child StringWdgt (@text is that WIDGET, not a
  # string), so getValue reaches through it. A program sets it with setValue; no wire does, the pin
  # declaring no setter (a wire's write into a field is a wiring question of its own, never asked).
  # Declaring the pin is what makes my exported value `@text.text` rather than the child widget
  # itself — see the warning on Widget.exportedValue.
  # (no `announces` question here: a follower follows the pin its own wire DRIVES, and a wire's
  # action is a setter — a read-only pin can never be one, so it is unfollowable by construction.)
  pins: -> super().concat [ new PinSpec "value", "string", get: "getValue" ]
  principalPinLabel: "value"

  # a click on my well edits my text while it takes typing, asked of the text's own funnel
  # (StringWdgt.isTextEntryField: my isEditable, given to it as I build it, and where it stands)
  activated: (pos)->
    @bringToForeground()
    if @text?.isTextEntryField()
      @text.edit()
    else
      @escalateEvent 'activated', pos


