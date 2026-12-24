# A SURFACE'S HISTORY, owned by the surface it is of (PanelWdgt: a slide's page, a plain panel, the desktop): the
# WIDGETS MADE ON IT that an undo takes back and a redo puts back, in the order made -- a paint tool's mark, kept
# there as a widget at its release, among them. The surface tells me each (PanelWdgt.noteWidgetMadeOnMe). I hold the
# widgets themselves, never their pixels: the tree or the bin keeps them. I ask nothing of them that any widget does
# not answer, so no class of widget is named here. Two lists: the undo list, the oldest widget first, and the redo
# list, the widget taken back last at its end.
#   LINEAR: a widget recorded drops every widget kept for redo.
#   CAPPED BY COUNT, at each widget recorded (record): the undo list holds at most MAXIMUM_WIDGETS, the oldest
# dropped first.
#   WHAT AN UNDO TAKES is the newest widget that still STANDS on the surface: alive, and its home seen through any
# island that turns it (Widget._parentThroughIslands) the surface itself. So a widget moved within the surface
# stands still; one the person moved off it is passed over and kept, and stands again once moved back; a destroyed
# one (deleted, stamped into a drawing) is dropped. I keep, with the widget an undo takes, the place it stood: its
# top left's offset from the surface's, as at the undo (takeForUndo); the surface sends it to the bin (a close).
#   WHAT A REDO TAKES is the newest widget taken back that still RESTS in the bin or on the shelf (alive, the test a
# program's way back out of storage makes, Widget.restoreFromStorage), with that place; one taken out of storage
# meanwhile is passed over and kept, a destroyed one dropped (the bin emptied).
#   In memory only: the surface leaves me out of every copy and every save (its transient lists), so a copied or
# a loaded surface has nothing to undo.

class SurfaceHistory

  # the most widgets my undo list holds once a widget is recorded (record)
  @MAXIMUM_WIDGETS: 100

  undoWidgets: undefined
  # each a record {widget, offset}: the widget taken back, and its top left's offset from its surface's at the undo
  redoWidgets: undefined

  #: initialization

  constructor: ->
    @undoWidgets = []
    @redoWidgets = []

  #: testing

  # Have I a widget to undo on `surface`, the surface I am of: does a widget of my undo list still stand on it?
  canUndo: (surface) ->
    @undoWidgets.some (aWdgt) => @_stands aWdgt, surface

  # Have I a widget to redo: does a widget of my redo list still rest in the bin or on the shelf?
  canRedo: ->
    @redoWidgets.some (taken) => @_rests taken.widget

  # Is `aWdgt` one of mine, to undo or to redo?
  remembers: (aWdgt) ->
    (@undoWidgets.indexOf(aWdgt) >= 0) or @redoWidgets.some (taken) -> taken.widget is aWdgt

  # Does `aWdgt` STAND on `surface`: alive, and its home seen through any island that turns it the surface itself?
  _stands: (aWdgt, surface) ->
    not aWdgt.destroyed and aWdgt._parentThroughIslands() is surface

  # Does `aWdgt` REST in the bin or on the shelf: alive, and held by either (their holds looks through an island)?
  _rests: (aWdgt) ->
    not aWdgt.destroyed and (world.binWdgt?.holds(aWdgt) or world.shelfWdgt?.holds(aWdgt))

  #: recording

  # KEEP `aWdgt`, the newest: the destroyed widgets go, then every widget kept for redo, then the oldest widgets
  # while my undo list holds more than MAXIMUM_WIDGETS.
  record: (aWdgt) ->
    @undoWidgets = @undoWidgets.filter (each) -> not each.destroyed
    @redoWidgets = []
    @undoWidgets.push aWdgt
    @undoWidgets.shift()  while @undoWidgets.length > SurfaceHistory.MAXIMUM_WIDGETS
    return

  # LET GO OF `aWdgt`, from either list: the surface tells me at its death on it (PanelWdgt._reactToChildRemoved)
  forget: (aWdgt) ->
    @undoWidgets = @undoWidgets.filter (each) -> each isnt aWdgt
    @redoWidgets = @redoWidgets.filter (taken) -> taken.widget isnt aWdgt
    return

  #: undoing

  # THE WIDGET TO UNDO on `surface`, the surface I am of: my newest widget that still stands on it, moved to my redo
  # list with its top left's offset from the surface's, and answered, for the surface to put it away; undefined
  # with none. The destroyed widgets go; a widget passed over that is alive stays where it is in my list.
  takeForUndo: (surface) ->
    @undoWidgets = @undoWidgets.filter (each) -> not each.destroyed
    aWdgt = @_newestOf @undoWidgets, (each) => @_stands each, surface
    return undefined  unless aWdgt?
    @undoWidgets.splice @undoWidgets.indexOf(aWdgt), 1
    @redoWidgets.push widget: aWdgt, offset: aWdgt._enclosingIslandFigure().position().subtract surface.position()
    aWdgt

  # THE WIDGET TO REDO, as its record {widget, offset}: the newest one taken back that still rests in the bin or on
  # the shelf, moved back to my undo list and answered, for the surface to put it back at that offset from its top
  # left; undefined with none. The destroyed widgets go; a record passed over whose widget is alive stays where it is.
  takeForRedo: ->
    @redoWidgets = @redoWidgets.filter (taken) -> not taken.widget.destroyed
    taken = @_newestOf @redoWidgets, (each) => @_rests each.widget
    return undefined  unless taken?
    @redoWidgets.splice @redoWidgets.indexOf(taken), 1
    @undoWidgets.push taken.widget
    taken

  # the newest entry of `list` (its last) that `isIt` answers true of, or undefined
  _newestOf: (list, isIt) ->
    for index in [list.length - 1..0] by -1
      return list[index]  if isIt list[index]
    undefined
