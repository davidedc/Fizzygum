# The PAINT palette (Frame-model plan §5.D): the tool strip that occupies an DrawingWdgt's
# toolbar-slot (docked left), or floats like any toolbar. It is the PALETTE VARIANT of the ONE
# toolbar construction (ToolbarWdgt), and like every variant it is an ITEM LIST -- a toolbox of
# cells in the shared tool grid, each holding a tool that answers its own tap: Undo and Redo
# first (the cells of those two commands: CommandButtonWdgt), then the POINTER, the choice of no tool (PointerButtonWdgt), then
# the paint tools of my ROSTER, each a cell named by its tool class's NAME: the twelve stock tools
# (_toolFaces: PencilMarkWdgt, ToothpasteMarkWdgt, SprayMarkWdgt, EraserMarkWdgt, FillMarkWdgt,
# ColorPickerMarkWdgt, LineMarkWdgt, TextMarkWdgt, RectangleMarkWdgt, EllipseMarkWdgt,
# FilledRectangleMarkWdgt, FilledEllipseMarkWdgt), then each tool class made here from one of them
# (MarkWdgt.namesMadeHere: "Spray2MarkWdgt"), each on the face of the tool it descends from, with its
# number.
# My roster is KEYED (_rosterKeys), so my cells follow the tool classes as they come and go
# (ToolbarWdgt._reconcileRosterNoSettle, run as code changes: ToolbarWdgt._codeChangedNoSettle). Undo and Redo are
# property tools of the editor's family: they act on what an undo or a redo acts on (WorldWdgt.undoSubject, redoSubject),
# the text a live caret edits or the drawing in focus -- docked, my window's own drawing while the
# focus stands elsewhere -- and show dimmed while there is nothing to take back or bring again.
# What makes it a palette rather than a rack of drag-out thumbnails is SELECTION -- and the tool
# chosen is not MINE. It is my HOLDER's: the window whose edge slot I occupy while I am docked on one
# (its choice of the piece "tool", FrameWdgt.heldDrawingChoice), the person while I float or stand at
# the desktop's edge (User) -- the
# one question every toolbar answers, who I work for (ToolbarWdgt.hostWindow). Each of my tools asks
# it itself, so I am only where the tools stand: a tap on one sets that tool on the holder, and each
# cell shows whether its tool is the one the holder holds, re-derived by the refresh every toolbar
# shares (ToolbarWdgt.noteToolStatesChanged, run as the person's choices change -- after my cells follow
# the tool classes, ToolbarWdgt.noteDrawingChoicesOrToolsChanged -- and told by a host window when its
# own change). The ink and the pen's size step are the colour band's pieces
# (PaintColorsToolbarWdgt), never mine. See CommandSpec for the dispatch law both projections of a
# command obey.
#
# Nothing of mine paints a drawing, and what a tool's name MEANS is not mine either: it names a tool,
# a widget class (MarkWdgt.named), whose instance is a stroke's mark, made when the tool is USED
# (User.toolClassHeldFor, asked of the drawing's own nearest holder).
#
# Clicking anywhere in here -- a tool, its icon, the grid between them -- must not
# steal the editor focus pointer from the image being edited. ToolbarWdgt declares that exclusion
# for the whole strip, and it is honored by ANCESTRY at the pointer's set sites
# (ActivePointerWdgt._excludedFromEditorFocusTrackingByAncestry, §5.D: the top widget at a tool
# click is the icon FACE, so a self-only check could not cover the subtree).

class PaintToolbarWdgt extends ToolbarWdgt

  # two cells deep: I am a toolbox -- floating, or docked down a side as a Maker docks me, my tools
  # stand in two columns, and docked across a top or bottom they lie along the band. My
  # strip's PIXELS are no constant of mine -- ToolbarWdgt derives them from this count and the grid's
  # own cell metrics, like every other strip's.
  depthInCells: 2

  # My cells, in strip order: Undo and Redo, the pointer, first of the tools it is the absence of, then a
  # cell for each key of my roster (_rosterKeys, _toolbarItemFor). Each tool acts on its own press, so the
  # grid wraps it bare -- no glass lid over it -- and a tap on the cell reaches the tool itself, which is
  # what the dispatch law asks of a cell (CommandSpec's header). Undo, Redo and the pointer read the
  # toolbar glyph ink as they paint, as every property tool does.
  _toolbarItems: ->
    [(new CommandButtonWdgt "undo"), (new CommandButtonWdgt "redo"), new PointerButtonWdgt].concat (@_toolbarItemFor key for key in @_rosterKeys())

  # MY ROSTER: the names of the tool classes I show a cell for, in strip order, read anew at every ask
  # (my keyed roster: ToolbarWdgt._reconcileRosterNoSettle): my one table's (_toolFaces), then each tool
  # class made here (MarkWdgt.namesMadeHere, in the order made) that descends from one of them, so it
  # has a face (_faceClassFor)
  _rosterKeys: ->
    Object.keys(@_toolFaces()).concat (each for each in MarkWdgt.namesMadeHere() when @_faceClassFor(each)?)

  # THE KEY my cell holding `item` stands for (my keyed roster): a paint tool cell's (its drawingChoice,
  # the name of the tool class it chooses); none for Undo's, Redo's or the pointer's (whose choice is no
  # tool: undefined), which stand for no key.
  _rosterKeyOf: (item) ->
    item.drawingChoice  if item?.drawingPiece is "tool"

  # THE CELL FOR the tool class `key` names: a tool cell choosing it (PaintToolButtonWdgt),
  # on its face (_faceClassFor), the cell typing the number its name carries on it, built in the toolbar
  # glyph ink, the ink of every toolbar's glyphs (a creator button takes it in its createAppearance, a text
  # tool reads it as it paints), where an icon built without a colour would take the plain icon ink
  # (IconWdgt). The key is my roster's, so it has a face.
  _toolbarItemFor: (key) ->
    new PaintToolButtonWdgt (new (@_faceClassFor key) WorldWdgt.theme.toolbarGlyph), key

  # THE FACE of the tool class `name` names: my table's for it, else for the nearest superclass my table
  # holds (a tool made from the spray wears the spray can); undefined for a name of no tool or a tool
  # descending from none of mine
  _faceClassFor: (name) ->
    faces = @_toolFaces()
    toolClass = MarkWdgt.named name
    while toolClass?
      return faces[toolClass.name]  if Object::hasOwnProperty.call faces, toolClass.name
      toolClass = toolClass.__super__?.constructor
    undefined

  # MY ONE TABLE, the roster as DATA: each stock paint tool's class NAME (PencilMarkWdgt …: a class of its
  # own in authoring), in strip order, to the icon class of its face. A method, never a class-level value: a
  # class-level value is evaluated as my class is defined, before the face classes may be, while a method
  # runs only once every class is.
  _toolFaces: ->
    PencilMarkWdgt: Pencil2IconWdgt
    ToothpasteMarkWdgt: ToothpasteIconWdgt
    SprayMarkWdgt: SprayCanIconWdgt
    EraserMarkWdgt: EraserIconWdgt
    FillMarkWdgt: PaintBucketIconWdgt
    ColorPickerMarkWdgt: ColorPickerIconWdgt
    LineMarkWdgt: LineIconWdgt
    TextMarkWdgt: TextIconWdgt
    RectangleMarkWdgt: RectangleIconWdgt
    EllipseMarkWdgt: EllipseIconWdgt
    FilledRectangleMarkWdgt: FilledRectangleIconWdgt
    FilledEllipseMarkWdgt: FilledEllipseIconWdgt
