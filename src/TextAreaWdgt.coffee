# The TextAreaWdgt allows you show/edit ONE
# text blurb only.
# It doesn't allow you to view/edit multiple text blurbs or
# other Widgets like the VerticalStackPanelWdgt/DocumentWdgt do.
#
# However, what the TextAreaWdgt DOES
# in respect to the VerticalStackPanelWdgt/DocumentWdgt is to
# view/edit UNWRAPPED text, which is quite important for
# code, since really code must have the option of an
# unwrapped view.

class TextAreaWdgt extends ViewportWdgt

  textWdgt: undefined
  modifiedTextTriangleAnnotation: undefined
  widgetToBeNotifiedOfTextModificationChange: undefined

  # a text panel's scroll behavior is intrinsic (the unwrapped code view exists
  # to scroll horizontally); belt+braces — my menus are taken over by the text
  # anyway (see ViewportWdgt.offersScrollPolicyToggle)
  offersScrollPolicyToggle: false

  # The head is the text I show, whether it wraps to my width, and how far in from my edges it
  # stands (setContents' padding). `opts` carries my TEXT's look, which it is BORN with: `fontRole`,
  # a WorldWdgt.theme.fonts role (family, size and bold at once), and `textColor`, its ink -- each
  # absent leaves StringWdgt's own default. A code pane takes fonts.code and codeText this way. My
  # text paints no background of its own (Theme.textAreaTextFill: none), so my pane shows behind it.
  constructor: (
    textAsString,
    wraps,
    padding,
    opts = {}
    ) ->

    super()
    @takesOverAndMergesChildrensMenus = true
    @disableDrops()
    @contents.disableDrops()
    @isTextLineWrapping = wraps
    @textWdgt = new SimpleTextWdgt textAsString,
      fontRole: opts.fontRole
      color: opts.textColor
      backgroundColor: WorldWdgt.theme.textAreaTextFill
      backgroundTransparency: 1
    @textWdgt.isEditable = true
    if !wraps
      # non-wrapping ("code view"): the box hugs the natural, un-wrapped text width
      # and scrolls horizontally.
      @textWdgt.softWrap = false
    @textWdgt.enableSelecting()
    @setContents @textWdgt, padding
    @textWdgt.lockToPanels()

  # Configure this panel as the "mono text-entry box" the code-editing widgets share: a drops-disabled
  # panel whose text widget has no background (textAreaTextFill), editable-and-selectable when isEditable,
  # read-only otherwise. Its text's MONOSPACED font is not set here: a mono text panel is BUILT in the
  # code role (`fontRole: WorldWdgt.theme.fonts.code`, the constructor's option), so its text is born
  # mono. The Console / errors-log family reaches this through CodeAreaWdgt's shared
  # _buildMonoCodeAreaNoSettle (whose code area is built in the code role -- fonts.code, the codeText
  # ink, codePanePadding); the patch nodes (CalculatingPatchNodeWdgt, RegexSubstitutionPatchNodeWdgt,
  # DiffingPatchNodeWdgt) build theirs through PatchNodeWdgt._newTextBox -- fonts.code and the codeText
  # ink at the node's own padding, inside the node's own border -- each node keeping its own
  # textWdgt-derived field. My look is not set here: it is my pane's (_defaultPaneFill), or the roles
  # my builder dresses me in (ViewportWdgt.wearPaneRoles), read as I paint.
  # The drops/background lines re-assert the constructor's defaults verbatim — kept so
  # this is pure code-motion (the exact op sequence the call sites ran), not an idempotency argument.
  configureAsMonoTextPanel: (isEditable) ->
    @disableDrops()
    @contents.disableDrops()
    @textWdgt.backgroundColor = WorldWdgt.theme.textAreaTextFill
    @textWdgt.isEditable = isEditable
    if isEditable then @textWdgt.enableSelecting()
    return @

  # The least height at which I show one whole line of my text without scrolling: one line at my
  # text's font, plus the content inset I keep above and below it (_positionAndResizeChildren's
  # padding). It measures the font, not the text, so a container that floors a text box at it gets
  # the same floor whatever the box holds.
  heightShowingOneLine: ->
    (@textWdgt.linePitch @textWdgt.originallySetFontSize) + 2 * Math.floor(@extraPadding + @planeMargin)

  colloquialName: ->
    return "text"

  # my pane's fill, mine and my plane's, read as we paint while no builder dresses me otherwise
  # (ViewportWdgt._paneFill)
  _defaultPaneFill: ->
    WorldWdgt.theme.textAreaFill

  # always content-sizing, wrap on or off (type-test-elimination ε; see
  # ViewportWdgt._isContentSizing)
  _isContentSizing: ->
    true

  initialiseDefaultFrameContentLayoutSpec: ->
    @_contentStackSpec = new FrameContentLayoutSpec FrameContentLayoutSpec.DONT_MIND , FrameContentLayoutSpec.DONT_MIND, 1

  # MY TEXT, set and read as a program sets and reads it: the text I show, through its own scripting-API calls
  # (StringWdgt.setText, getText), so a script needs no reach into my textWdgt
  # scripting API
  setText: (aString) ->
    @textWdgt.setText aString

  # MY TEXT, read: setText's pair above.
  # scripting API
  getText: ->
    @textWdgt.getText()

  checkIfTextContentWasModifiedFromTextAtStart: ->
    @textWdgt.checkIfTextContentWasModifiedFromTextAtStart()

  addModifiedContentIndicator: ->
    @modifiedTextTriangleAnnotation = new ModifiedTextTriangleAnnotationWdgt @
    @textWdgt.widgetToBeNotifiedOfTextModificationChange = @

    @textWdgt.checkIfTextContentWasModifiedFromTextAtStart()

  textContentModified: ->
    @modifiedTextTriangleAnnotation?.show()
    @widgetToBeNotifiedOfTextModificationChange?.textContentModified()

  textContentUnmodified: ->
    @modifiedTextTriangleAnnotation?.hide()
    @widgetToBeNotifiedOfTextModificationChange?.textContentUnmodified()
