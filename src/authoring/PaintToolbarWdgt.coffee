# The PAINT palette (Frame-model plan §5.D): the tool strip that occupies an ImageWdgt's
# toolbar-slot (docked left), or floats like any toolbar. It is the PALETTE VARIANT of the ONE
# toolbar construction (ToolbarWdgt), and like every variant it is an ITEM LIST -- a toolbox of
# cells in the shared tool grid, each holding a tool that answers its own tap: Undo and Redo
# first (UndoButtonWdgt, RedoButtonWdgt), then the paint tools of my ROSTER, each a cell named by its
# tool's key: the twelve stock tools (_toolFaces: pencil, toothpaste, spray, eraser, fill, color picker,
# line, text, rectangle, ellipse, filled rectangle, filled ellipse: their keys), then the person's
# own (User.drawingToolVariants: "spray 2"), each on its original's face with its number. My roster
# is KEYED (_rosterKeys), so my cells follow the person's tools as they come and go
# (ToolbarWdgt._reconcileRosterNoSettle). Undo and Redo are
# property tools of the editor's family: they act on what an undo acts on (WorldWdgt.undoSubject),
# the text a live caret edits or the drawing in focus -- docked, my window's own drawing while the
# focus stands elsewhere -- and show dimmed while there is nothing to take back or bring again.
# What makes it a palette rather than a rack of drag-out thumbnails is SELECTION -- and the tool
# chosen is not MINE. It is my HOLDER's: the window whose edge slot I occupy while I am docked (its
# choice of the piece "tool", FrameWdgt.heldDrawingChoice), the person while I float (User) -- the
# one question every toolbar answers, who I work for (ToolbarWdgt.hostWindow). Each of my tools asks
# it itself, so I am only where the tools stand: a tap on one sets that tool on the holder, and each
# cell shows whether its tool is the one the holder holds, re-derived by the refresh every toolbar
# shares (ToolbarWdgt.noteToolStatesChanged, run as the person's choices change -- after my cells follow
# their tools, ToolbarWdgt.notePersonsDrawingChoicesOrToolsChanged -- and told by a host window when its
# own change). The ink and the pen's size step are the colour band's pieces
# (PaintColorsToolbarWdgt), never mine. See CommandSpec for the dispatch law both projections of a
# command obey.
#
# Nothing of mine paints a drawing, and what a tool key MEANS is not mine either. A paint surface
# takes its tool up when it is USED (CanvasGlassTopWdgt), from its own nearest holder: the person's
# tool for that holder's key (DrawingTool.of), made from a stock key's stock recipe
# (DrawingTool.stockRecipes), else from the members of the person's variant the key names.
#
# Clicking anywhere in here -- a tool, its icon, the grid between them -- must not
# steal the editor focus pointer from the image being edited. ToolbarWdgt declares that exclusion
# for the whole strip, and it is honored by ANCESTRY at the pointer's set sites
# (ActivePointerWdgt._excludedFromEditorFocusTrackingByAncestry, §5.D: the top widget at a tool
# click is the icon FACE, so a self-only check could not cover the subtree).

class PaintToolbarWdgt extends ToolbarWdgt

  # two cells deep: I am a toolbox -- floating, or docked down a side as a Maker docks me, my tools
  # stand in two columns, and docked across a top or bottom they fit one row of the band's two. My
  # strip's PIXELS are no constant of mine -- ToolbarWdgt derives them from this count and the grid's
  # own cell metrics, like every other strip's.
  depthInCells: 2

  # My cells, in strip order: Undo and Redo, then a cell for each key of my roster (_rosterKeys,
  # _toolbarItemFor). Each tool acts on its own press, so the grid wraps it bare -- no glass lid over
  # it -- and a tap on the cell reaches the tool itself, which is what the dispatch law asks of a cell
  # (CommandSpec's header). Undo and Redo read the toolbar glyph ink as they paint, as every property
  # tool does.
  _toolbarItems: ->
    [new UndoButtonWdgt, new RedoButtonWdgt].concat (@_toolbarItemFor key for key in @_rosterKeys())

  # MY ROSTER: the keys of the paint tools I show a cell for, in strip order, read anew at every ask (my
  # keyed roster: ToolbarWdgt._reconcileRosterNoSettle) -- my one table's keys (_toolFaces), then the
  # keys of the person's variants (User.drawingToolVariants), in the order made, each of a tool my table
  # holds (its `basedOn`).
  _rosterKeys: ->
    stock = Object.keys @_toolFaces()
    stock.concat (each.key for each in world.user.drawingToolVariants ? [] when each.basedOn in stock)

  # THE KEY my cell holding `item` stands for (my keyed roster): a paint tool cell's (its drawingChoice,
  # the tool's key it chooses); none for Undo's or Redo's, which stand for no key.
  _rosterKeyOf: (item) ->
    item.drawingChoice  if item?.drawingPiece is "tool"

  # THE CELL FOR the paint tool `key` names: a tool cell choosing that key, named by it
  # (CodeInjectingSimpleRectangularButtonWdgt), on its face from my one table (_toolFaces) -- a
  # variant's on its original's (its `basedOn`), the cell then typing its number on it -- built in the
  # toolbar glyph ink, the ink of every toolbar's glyphs (a creator button takes it in its
  # createAppearance, a text tool reads it as it paints), where an icon built without a colour would
  # take the plain icon ink (IconWdgt). Its menu opens the inspector on the person's tool for the key
  # ("Edit code": CodeInjectingSimpleRectangularButtonWdgt._memberToEdit). The key is my roster's, so
  # it or its original is always one of my table's own keys.
  _toolbarItemFor: (key) ->
    faceClass = @_toolFaces()[world.user.drawingToolVariantFor(key)?.basedOn ? key]
    new CodeInjectingSimpleRectangularButtonWdgt (new faceClass WorldWdgt.theme.toolbarGlyph), key

  # MY ONE TABLE, the roster as DATA: each stock paint tool's KEY (what it means is DrawingTool's
  # stockRecipes), in strip order, to the icon class of its face. A method, never a class-level value: a
  # class-level value is evaluated as my class is defined, before the face classes may be, while a method
  # runs only once every class is.
  _toolFaces: ->
    pencil: Pencil2IconWdgt
    toothpaste: ToothpasteIconWdgt
    spray: SprayCanIconWdgt
    eraser: EraserIconWdgt
    fill: PaintBucketIconWdgt
    "color picker": ColorPickerIconWdgt
    line: LineIconWdgt
    text: TextIconWdgt
    rectangle: RectangleIconWdgt
    ellipse: EllipseIconWdgt
    "filled rectangle": FilledRectangleIconWdgt
    "filled ellipse": FilledEllipseIconWdgt
