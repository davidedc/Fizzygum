# "MORE COLORS…", the colour band's last cell (PaintColorsToolbarWdgt): a drawing choice cell of the
# piece "ink" (HolderChoiceButtonWdgt) with NO choice of its own. A press opens the colour prompt
# (Widget.pickColor), seeded with the ink my holder holds, and the colour the person picks there
# becomes my holder's ink and the colour of the text in my reach, as a swatch's press does (holdInkFromPrompt:
# the prompt is editor chrome, so the text stays in reach while it stands). I am the ACTIVE tool while my
# holder's ink is none of the band's twelve (PaintColorsToolbarWdgt.paletteInks): a custom ink shows as
# mine. I keep no colour: the band's size dots show the ink in hand.
#   MY FACE is my own appearance, an artist's palette in the toolbar glyph ink (MoreColorsIconAppearance),
# drawn in the mark box my cell names.

class MoreColorsButtonWdgt extends HolderChoiceButtonWdgt

  # the piece I choose: the ink in hand
  drawingPiece: "ink"

  # what I am as a tool, my tooltip and my overflow row's name: I open a prompt, hence the ellipsis
  toolName: "more colors…"

  #: initialization

  # my look: the artist's palette
  createAppearance: ->
    new MoreColorsIconAppearance @

  #: testing

  # Am I the ACTIVE tool -- does my holder hold an ink, and none of the band's twelve?
  isActiveTool: ->
    ink = @_holder().heldDrawingChoice @drawingPiece
    ink? and not PaintColorsToolbarWdgt.paletteInks().some (each) -> User.sameDrawingChoice each, ink

  #: event handling

  # A PRESS ON ME opens the colour prompt at the hand, seeded with my holder's ink: what the person
  # picks there arrives as my holder's ink (holdInkFromPrompt), and a cancel leaves the ink as it is.
  # The click ends here, as every choice cell's does (HolderChoiceButtonWdgt.activated).
  activated: ->
    if @ifInsidePopUpThenClosesUnpinnedPopUpsWhenClicked
      @propagateKillPopUps()
    @pickColor "ink:", "holdInkFromPrompt", @_holder().heldDrawingChoice @drawingPiece
    return

  # THE COLOUR PROMPT'S ANSWER (its callback, named by my press: one parameter, the colour picked):
  # the ink my holder holds from now on -- my holder as it is when the answer comes, so a band that
  # docked or floated while the prompt stood open writes where it works now -- and the colour of the
  # text in my reach, as it is then (HolderChoiceButtonWdgt._inkTheTextInReach): the prompt is editor
  # chrome (ColorPromptWdgt), so a press in it leaves the text the focus.
  holdInkFromPrompt: (ink) ->
    @_holder().holdDrawingChoice @drawingPiece, ink
    @_inkTheTextInReach ink
    return
