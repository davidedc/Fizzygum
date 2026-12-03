# The PAINT palette (Frame-model plan §5.D): the tool strip that occupies an ImageWdgt's
# toolbar-slot (docked left), or floats like any toolbar. It is the PALETTE VARIANT of the ONE
# toolbar construction (ToolbarWdgt), and like every variant it is an ITEM LIST -- a toolbox of five
# cells in the shared tool grid, each holding a tool that answers its own tap: Undo and Redo first
# (UndoButtonWdgt, RedoButtonWdgt), then three commands (pencil / brush / eraser). Undo and Redo are
# property tools of the editor's family: they act on what an undo acts on (WorldWdgt.undoSubject),
# the text a live caret edits or the drawing in focus -- docked, my window's own drawing while the
# focus stands elsewhere -- and show dimmed while there is nothing to take back or bring again.
# What makes it a palette rather than a rack of drag-out thumbnails is SELECTION -- and the tool
# chosen is not MINE. It is my HOLDER's: the window whose edge slot I occupy while I am docked (its
# choice of the piece "tool", FrameWdgt.heldDrawingChoice), the person while I float (User) -- the
# one question every toolbar answers, who I work for (ToolbarWdgt.hostWindow). Each of my tools asks
# it itself, so I am only where the tools stand: a tap on one sets that tool on the holder, and each
# cell shows whether its tool is the one the holder holds, re-derived by the refresh every toolbar
# shares (ToolbarWdgt.noteToolStatesChanged, which hears the person's choices and is told by a host
# window when its own change). The ink and the pen's size step are the colour band's pieces
# (PaintColorsToolbarWdgt), never mine. See CommandSpec for the dispatch law both projections of a
# command obey.
#
# Nothing of mine paints a drawing, and what a tool key MEANS is not mine either. A paint surface
# takes its tool up when it is USED (CanvasGlassTopWdgt), from its own nearest holder: the person's
# tool for that holder's key (DrawingTool.of), made from the person's edit of that tool, else from
# the key's stock recipe (DrawingTool.stockRecipes).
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

  # my three commands, each named by its key (its drawingChoice)
  pencilTool: undefined
  brushTool: undefined
  eraserTool: undefined

  # My five cells, in strip order: Undo and Redo, then my three commands (_tools). Each tool acts on
  # its own press, so the grid wraps it bare -- no glass lid over it -- and a tap on the cell reaches
  # the tool itself, which is what the dispatch law asks of a cell (CommandSpec's header). A
  # command's menu opens the inspector on the person's tool for that command ("Edit code": the code
  # the tool names, CodeInjectingSimpleRectangularButtonWdgt._memberToEdit).
  #   Each command's face is built in the toolbar glyph ink, the ink of every toolbar's glyphs (a
  # creator button takes it in its createAppearance, a text tool reads it as it paints), where an
  # icon built without a colour would take the plain icon ink (IconWdgt); Undo and Redo read it as
  # they paint, as every property tool does.
  _toolbarItems: ->
    glyphInk = WorldWdgt.theme.toolbarGlyph
    @pencilTool = new CodeInjectingSimpleRectangularButtonWdgt (new Pencil2IconWdgt glyphInk), 'pencil'
    @brushTool = new CodeInjectingSimpleRectangularButtonWdgt (new BrushIconWdgt glyphInk), 'brush'
    @eraserTool = new CodeInjectingSimpleRectangularButtonWdgt (new EraserIconWdgt glyphInk), 'eraser'
    [new UndoButtonWdgt, new RedoButtonWdgt].concat @_tools()

  # my tools, in strip order
  _tools: ->
    (each for each in [@pencilTool, @brushTool, @eraserTool] when each?)
