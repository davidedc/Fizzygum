# THE POINTER, the first of a paint toolbox's tools (PaintToolbarWdgt): a drawing choice cell of the piece
# "tool" (HolderChoiceButtonWdgt) whose choice is NO tool -- the empty hand. Built with no choice, so mine
# is undefined, what a press on me gives my holder to hold: I am the ACTIVE tool exactly while it holds no tool
# -- a second tap on the tool in hand (PaintToolButtonWdgt._choiceAPressHolds) lights me as a press on me
# does --, and a press on me puts the tool in hand down. Pressed again, I state the empty hand again.
#   I name no tool class, so I am no PaintToolButtonWdgt: there is no tool to make another from, to edit or
# to remove. Nor am I in my toolbox's roster of tool classes (PaintToolbarWdgt._rosterKeyOf): I stand
# whatever tools come and go.
#   MY FACE is my own appearance, the mouse pointer's arrow in the toolbar glyph ink
# (PointerIconAppearance), drawn in the mark box my cell names.

class PointerButtonWdgt extends HolderChoiceButtonWdgt

  # the piece I choose: the tool in hand
  drawingPiece: "tool"

  # what I am as a tool, my tooltip and my overflow row's name
  toolName: "pointer"

  #: testing

  # AM I THE ACTIVE TOOL: does my holder hold no tool. A name that names no tool is an empty hand too (User.armedDrawingTool:
  # a window restored from a file where the tool made there is missing holds such a name), so I ask for the class it
  # names, not whether it holds a name.
  isActiveTool: ->
    not (MarkWdgt.named @_holder().heldDrawingChoice @drawingPiece)?

  #: initialization

  # my look: the mouse pointer's arrow
  createAppearance: ->
    new PointerIconAppearance @
