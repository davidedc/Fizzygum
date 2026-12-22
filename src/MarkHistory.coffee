# A SURFACE'S HISTORY OF MARKS, owned by the surface it is of (PanelWdgt: a slide's page, a plain panel, the
# desktop): the MARKS an undo takes back and a redo puts back, each one a mark made on that surface and kept
# there as a widget at its release (MarkWdgt.finishAt tells the surface, PanelWdgt.noteMarkKept). I hold the
# marks themselves, never their pixels: a mark is a widget, and the tree or the bin keeps it. Two lists: the undo
# list, the oldest mark first, and the redo list, the mark taken back last at its end.
#   LINEAR: a mark recorded drops every mark kept for redo.
#   CAPPED BY COUNT, at each mark recorded (record): the undo list holds at most MAXIMUM_MARKS, the oldest
# dropped first.
#   WHAT AN UNDO TAKES is the newest mark that still STANDS on the surface: alive, and its home seen through any
# island that turns it (Widget._parentThroughIslands) the surface itself. So a mark moved within the surface
# stands still; a mark the person moved off it is passed over and kept, and stands again once moved back; a
# destroyed mark (deleted, stamped into a drawing) is dropped. I keep, with the mark an undo takes, the place it
# stood: its top left's offset from the surface's, as at the undo (takeForUndo); the surface sends it to the bin
# (a close).
#   WHAT A REDO TAKES is the newest mark taken back that still RESTS in the bin or on the shelf (alive, the test a
# program's way back out of storage makes, Widget.restoreFromStorage), with that place; one taken out of storage
# meanwhile is passed over and kept, a destroyed one dropped (the bin emptied).
#   In memory only: the surface leaves me out of every copy and every save (its transient lists), so a copied or
# a loaded surface has nothing to undo.

class MarkHistory

  # the most marks my undo list holds once a mark is recorded (record)
  @MAXIMUM_MARKS: 100

  undoMarks: undefined
  # each a record {mark, offset}: the mark taken back, and its top left's offset from its surface's at the undo
  redoMarks: undefined

  #: initialization

  constructor: ->
    @undoMarks = []
    @redoMarks = []

  #: testing

  # Have I a mark to undo on `surface`, the surface I am of: does a mark of my undo list still stand on it?
  canUndo: (surface) ->
    @undoMarks.some (mark) => @_stands mark, surface

  # Have I a mark to redo: does a mark of my redo list still rest in the bin or on the shelf?
  canRedo: ->
    @redoMarks.some (taken) => @_rests taken.mark

  # Is `mark` one of mine, to undo or to redo?
  remembers: (mark) ->
    (@undoMarks.indexOf(mark) >= 0) or @redoMarks.some (taken) -> taken.mark is mark

  # Does `mark` STAND on `surface`: alive, and its home seen through any island that turns it the surface itself?
  _stands: (mark, surface) ->
    not mark.destroyed and mark._parentThroughIslands() is surface

  # Does `mark` REST in the bin or on the shelf: alive, and held by either (their holds looks through an island)?
  _rests: (mark) ->
    not mark.destroyed and (world.binWdgt?.holds(mark) or world.shelfWdgt?.holds(mark))

  #: recording

  # KEEP `mark`, the newest: the destroyed marks go, then every mark kept for redo, then the oldest marks while my
  # undo list holds more than MAXIMUM_MARKS.
  record: (mark) ->
    @undoMarks = @undoMarks.filter (each) -> not each.destroyed
    @redoMarks = []
    @undoMarks.push mark
    @undoMarks.shift()  while @undoMarks.length > MarkHistory.MAXIMUM_MARKS
    return

  # LET GO OF `mark`, from either list: the surface tells me at its death on it (PanelWdgt._reactToChildRemoved)
  forget: (mark) ->
    @undoMarks = @undoMarks.filter (each) -> each isnt mark
    @redoMarks = @redoMarks.filter (taken) -> taken.mark isnt mark
    return

  #: undoing

  # THE MARK TO UNDO on `surface`, the surface I am of: my newest mark that still stands on it, moved to my redo
  # list with its top left's offset from the surface's, and answered, for the surface to put it away; undefined
  # with none. The destroyed marks go; a mark passed over that is alive stays where it is in my list.
  takeForUndo: (surface) ->
    @undoMarks = @undoMarks.filter (each) -> not each.destroyed
    mark = @_newestOf @undoMarks, (each) => @_stands each, surface
    return undefined  unless mark?
    @undoMarks.splice @undoMarks.indexOf(mark), 1
    @redoMarks.push mark: mark, offset: mark._enclosingIslandFigure().position().subtract surface.position()
    mark

  # THE MARK TO REDO, as its record {mark, offset}: the newest one taken back that still rests in the bin or on
  # the shelf, moved back to my undo list and answered, for the surface to put it back at that offset from its top
  # left; undefined with none. The destroyed marks go; a record passed over whose mark is alive stays where it is.
  takeForRedo: ->
    @redoMarks = @redoMarks.filter (taken) -> not taken.mark.destroyed
    taken = @_newestOf @redoMarks, (each) => @_rests each.mark
    return undefined  unless taken?
    @redoMarks.splice @redoMarks.indexOf(taken), 1
    @undoMarks.push taken.mark
    taken

  # the newest entry of `list` (its last) that `isIt` answers true of, or undefined
  _newestOf: (list, isIt) ->
    for index in [list.length - 1..0] by -1
      return list[index]  if isIt list[index]
    undefined
