# A PEN SIZE CELL of the colour band (PaintColorsToolbarWdgt): a drawing choice cell of the piece
# "sizeStep" (HolderChoiceButtonWdgt) standing for one size step, its drawingChoice, counted from 1 (a
# tool's `sizes` table gives its pen's pixels at each: DrawingTool). A press makes my step the one my
# holder holds, and I am the ACTIVE tool while it is.
#   MY FACE is my own appearance, a DOT as many px across as my step's nominal diameter
# (DOT_DIAMETERS: the steps' sizes as a person compares them, whatever each tool lays at that step),
# in the ink my holder holds NOW while I stand in a toolbar (_fillForMyState, read as the dot is
# painted): my band's dots double as its current-colour well, following the ink with nothing copied.
# My toolbar repaints my cell whenever my holder's choices move (ToolbarWdgt.noteToolStatesChanged),
# so a dot in a toolbar is never stale. A copy of me standing in no toolbar -- the one an overflow
# row photographs (OverflowChevronButtonWdgt._miniatureOf) -- has no holder whose ink it could show,
# and paints its dot in the toolbar glyph ink, as every other copy's face is pictured.

class DrawingSizeButtonWdgt extends HolderChoiceButtonWdgt

  # THE DOTS' DIAMETERS, in px, one per size step from 1 (User.DRAWING_SIZE_STEPS of them)
  @DOT_DIAMETERS: [4, 8, 16]

  # the piece I choose: the pen's size step
  drawingPiece: "sizeStep"

  # what I am as a tool, my tooltip and my overflow row's name
  toolName: "pen size"

  #: initialization

  # my look: the dot of my step
  createAppearance: ->
    new DrawingSizeDotIconAppearance @

  #: drawing

  # MY DOT'S DIAMETER, in px: my step's (DOT_DIAMETERS), asked by my dot as it paints
  dotDiameter: ->
    DrawingSizeButtonWdgt.DOT_DIAMETERS[@drawingChoice - 1]

  # THE INK MY DOT IS DRAWN IN, asked by it as it paints (IconAppearance._iconColor): standing in a
  # toolbar (ToolbarWdgt.toolbarOf), the ink my holder holds now; standing in none, or my holder
  # holding no ink, the toolbar glyph ink of every other face
  _fillForMyState: ->
    ink = @_holder().heldDrawingChoice "ink" if ToolbarWdgt.toolbarOf(@)?
    ink ? super()
