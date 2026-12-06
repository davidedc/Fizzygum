# Shared base for the "code/text area + footer band of buttons" widget family:
# ConsoleWdgt ("dev -> console"), ScriptWdgt (a standalone script on the desktop),
# ErrorsLogViewerWdgt (the error log) and MemberEditorWdgt (an inspector's view of one member).
# It carries what is common to the family: the code-area fields + the padding, the build
# settle-wrapper, the two code-area builder variants (the EDITABLE panel with
# modified-content tracking -- Script/MemberEditor -- and the plain mono panel --
# Console/ErrorsLog, both in the code pane's roles),
# my look, whether my text is CoffeeScript drawn in the looks of code (showsCoffeeScript: yes but
# for the error log and a member editor on a class's comment), and my ARRANGEMENT: the code area on top, then my footer band (FooterBandLayout), whose
# rule is my one seam -- or, when my build made no footer button at all (_hasAFooterBand), the code
# area alone, down to my bottom, and no seam. Everything that differs per class stays on the
# subclass: the constructor signature, the buttons, which of them sit in the footer's left group and
# which in its right (_footerLeftButtons / _footerRightButtons), and what their actions DO.
class CodeAreaWdgt extends Widget

  tempPromptEntryField: undefined
  textWidget: undefined

  # space between my top and side edges and the code area -- 0, because as a window's content I am
  # a PANE: I run flush with its body, whose border and strip's rule are my lines (a window keeps a
  # gutter only around a PAGE, visual-design-system §4.10). The code area always runs down to my
  # footer band.
  externalPadding: 0

  #: initialization

  # I paint no background (my window's body shows) -- only my footer band's rule.
  constructor: ->
    super()
    @appearance = new SeamRulesAppearance @

  # build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns settled).
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  # My CODE AREA, as both variants below build it: a TextAreaWdgt in the CODE role -- its text born in
  # fonts.code and the codeText ink, codePanePadding in from its edges -- dressed in the code pane's
  # roles (ViewportWdgt.wearPaneRoles, read as it paints, and kept by name wherever it is taken): the
  # codePaneFill, and the codePaneStroke, NO BORDER of its own: it is my window's content down to my
  # footer band, so the window's border runs along its sides, the window's title strip ends in a rule
  # above it and my footer band's rule ends it below, and a border of its own would double each of
  # those lines (visual-design-system §4.1). Dressed here, my code area only: a TextAreaWdgt anywhere
  # else keeps its own look and its border.
  _newCodeArea: (initialText) ->
    theme = WorldWdgt.theme
    codeArea = new TextAreaWdgt initialText, false, theme.codePanePadding, fontRole: theme.fonts.code, textColor: theme.codeText
    codeArea.wearPaneRoles fill: "codePaneFill", stroke: "codePaneStroke"
    codeArea

  # the EDITABLE code-area variant (ScriptWdgt / MemberEditorWdgt): my code area (_newCodeArea), drops
  # disabled, modified-content indicator, its text transparent, editable, with selection enabled. The
  # text it opens with is the text it compares against, so it starts UNMODIFIED: the indicator stays
  # hidden, and a save button the notified widget keeps in step starts disabled, until the text
  # diverges.
  _buildEditableCodeAreaNoSettle: (initialText) ->
    @tempPromptEntryField = @_newCodeArea initialText
    @tempPromptEntryField.textWdgt.considerCurrentTextAsReferenceText()
    @tempPromptEntryField.disableDrops()
    @tempPromptEntryField.contents.disableDrops()
    @tempPromptEntryField.addModifiedContentIndicator()

    # register this wdgt as one to be notified when the text
    # changes/unchanges from "reference" content
    # so we can enable/disable the save button (@saveButton)
    @tempPromptEntryField.widgetToBeNotifiedOfTextModificationChange = @

    @textWidget = @tempPromptEntryField.textWdgt
    @textWidget.backgroundColor = WorldWdgt.theme.textAreaTextFill
    @textWidget.isEditable = true
    @textWidget.enableSelecting()

    @_addNoSettle @tempPromptEntryField

  # the plain mono-panel variant (ConsoleWdgt / ErrorsLogViewerWdgt): my code area (_newCodeArea),
  # configured as an editable mono text panel (TextAreaWdgt.configureAsMonoTextPanel)
  _buildMonoCodeAreaNoSettle: (initialText) ->
    @tempPromptEntryField = @_newCodeArea initialText
    @tempPromptEntryField.configureAsMonoTextPanel true
    @textWidget = @tempPromptEntryField.textWdgt
    @_addNoSettle @tempPromptEntryField

  #: layout

  # My footer band's two groups of buttons, each in order, left to right (FooterBandLayout).
  # None by default: each subclass names its own.
  _footerLeftButtons: ->
    []

  _footerRightButtons: ->
    []

  # Do I have a FOOTER BAND at all? Exactly when my build made a footer button: a button of my two
  # groups, whether or not it is still my child -- a band a person has emptied by picking every button
  # out stays, so my band never comes or goes with a button. Every class of my family
  # builds one but a member editor whose member no Save edits (MemberEditorWdgt), whose code area then
  # runs down to my bottom. Read by my arrangement and my seam, so the two cannot disagree.
  _hasAFooterBand: ->
    (@_footerLeftButtons().concat @_footerRightButtons()).some (button) -> button?

  #: testing

  # A text standing in me stands in a code area (TextWdgt._codeAreaIStandIn asks, of the place).
  holdsCode: -> true

  # ... and the code it holds is CoffeeScript, drawn in its looks (TextWdgt.codeLooks): a script's, a
  # console's, a member's. A member of my family whose text is something else says so: the error log
  # (ErrorsLogViewerWdgt), a member editor on a class's comment (MemberEditorWdgt).
  showsCoffeeScript: -> true

  #: drawing

  # My one seam: my footer band's rule, between the code area and the buttons -- none without a band.
  _seamRects: ->
    return [] unless @_hasAFooterBand()
    [FooterBandLayout.ruleIn new Rectangle 0, 0, @width(), @height()]

  #: layout

  _reLayout: (newBoundsForThisLayout) ->
    @_reLayoutWithOwnContents newBoundsForThisLayout

  # position my contents against my CURRENT frame (already committed by
  # _reLayoutWithOwnContents, so the @-geometry read below is the frame this layout grants me):
  # the code area from externalPadding in at my top and sides, flush down to my footer band (to my
  # bottom when I have none, _hasAFooterBand), then the band's buttons. The code area's height is
  # clamped at 0: a transient degenerate height mid window-negotiation must not invert its rect.
  _layOutOwnContents: ->
    codeAreaTop = @top() + @externalPadding
    codeAreaBottom = if @_hasAFooterBand() then FooterBandLayout.topIn @bounds else @bottom()
    codeAreaHeight = Math.max 0, codeAreaBottom - codeAreaTop

    if @tempPromptEntryField.parent == @
      @tempPromptEntryField._applyBounds (new Point @left() + @externalPadding, codeAreaTop), new Point @width() - 2 * @externalPadding, codeAreaHeight

    FooterBandLayout._arrange @, @_footerLeftButtons(), @_footerRightButtons()
