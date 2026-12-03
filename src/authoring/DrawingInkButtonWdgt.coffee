# AN INK CELL of the colour band (PaintColorsToolbarWdgt): a drawing choice cell of the piece "ink"
# (HolderChoiceButtonWdgt) standing for one Color, its drawingChoice. A press makes my colour the ink
# my holder holds, and I am the ACTIVE tool while my holder's ink is my colour (an equal Color counts:
# User.sameDrawingChoice).
#   MY FACE is my own appearance, a SWATCH of my colour inside one line of the toolbar glyph ink
# (DrawingInkSwatchIconAppearance), drawn in the mark box my cell names.

class DrawingInkButtonWdgt extends HolderChoiceButtonWdgt

  # the piece I choose: the ink in hand
  drawingPiece: "ink"

  # what I am as a tool, my tooltip and my overflow row's name
  toolName: "ink"

  #: initialization

  # my look: the swatch of my colour
  createAppearance: ->
    new DrawingInkSwatchIconAppearance @
