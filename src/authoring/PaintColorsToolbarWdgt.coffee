# The COLOUR BAND: the toolbar of a Drawings Maker's ink and pen size, docked along its window's
# bottom, two cells deep, or floating like any toolbar. A variant of the ONE toolbar construction
# (ToolbarWdgt), an ITEM LIST of drawing choice cells (HolderChoiceButtonWdgt): the twelve inks of my
# palette (paletteInks, each a swatch: DrawingInkButtonWdgt), the pen's size steps (each a dot in the
# ink in hand: DrawingSizeButtonWdgt), then "More colors…" (MoreColorsButtonWdgt), colours first.
#   The choices I show are not MINE, as no toolbar's are: each is my HOLDER's -- the window whose edge
# slot I occupy while I am docked on one, the person while I float or stand at the desktop's edge
# (ToolbarWdgt.hostWindow) -- piece by
# piece, so a window wearing me holds its own ink and size step (FrameWdgt.heldDrawingChoice), which
# the drawings in its content paint with, while a toolbox beside me, or floating, holds the tool.
#   Nothing of mine reaches a drawing: a stroke's mark reads its ink and its size step, when it is
# used, from its drawing's nearest holder of each (User.holderOfDrawingPieceFor).

class PaintColorsToolbarWdgt extends ToolbarWdgt

  # MY SIDE: a Drawings Maker's bottom edge, across the drawing, its toolbox down the left beside me
  dockSide: 'bottom'

  # two cells deep: docked across a window's bottom, my cells stand in two rows; my strip's PIXELS
  # are no constant of mine -- ToolbarWdgt derives them from this count and the grid's own cell
  # metrics, like every other strip's
  depthInCells: 2

  # MY PALETTE, the inks my swatches hold, in strip order -- a first palette, its rows as a person
  # reads them: black, grey, red, orange, yellow, green; white, light grey, blue, purple, pink, brown.
  # CONTENT, the colours a person paints with, never a chrome look (no Theme role decides them). A
  # method, never a class-level list: a class constant may not name another class (Color).
  @paletteInks: ->
    table = [
      [0, 0, 0], [127, 127, 127], [237, 28, 36], [255, 127, 39], [255, 242, 0], [34, 177, 76]
      [255, 255, 255], [195, 195, 195], [63, 72, 204], [163, 73, 164], [255, 174, 201], [185, 122, 87]
    ]
    (Color.create red, green, blue for [red, green, blue] in table)

  #: initialization

  # My cells, in strip order: a swatch per ink of my palette, a dot per size step (User
  # .DRAWING_SIZE_STEPS of them, from 1), then "More colors…". Each acts on its own press, so the grid
  # wraps it bare, with no glass lid over it.
  _toolbarItems: ->
    inkCells = (new DrawingInkButtonWdgt eachInk for eachInk in PaintColorsToolbarWdgt.paletteInks())
    sizeCells = (new DrawingSizeButtonWdgt step for step in [1..User.DRAWING_SIZE_STEPS])
    inkCells.concat sizeCells, [new MoreColorsButtonWdgt]
