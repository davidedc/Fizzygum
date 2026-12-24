# A SURFACE'S HISTORY, owned by the surface it is of (PanelWdgt: a slide's page, a plain panel, the desktop): the
# STEPS a person took on it that an undo takes back and a redo takes again, in the order taken. Two kinds, one list:
#   A WIDGET MADE on the surface (PanelWdgt.noteWidgetMadeOnMe: a paint tool's mark kept there as a widget at its
# release, a new widget the hand dropped, a creator's product, the text tool's note). Its undo sends the widget to
# the bin; its redo puts it back as the surface kept it.
#   A WIDGET PLACED AGAIN on the surface (PanelWdgt.noteWidgetPlacedOnMe: moved, resized or turned by the hand or by
# a handle, staying on the surface). Its undo puts it back as it stood before the gesture; its redo, as the gesture
# left it.
# A step is a record {widget, made, kept}. `kept` is what its next undo or redo puts back, a record {place, aspects}:
# a place as the surface keeps one (PanelWdgt.placeOf) and the names of the aspects of it that count. A made step
# waiting to be undone keeps nothing; taken back, it keeps the whole place its widget stood at. A placed step keeps,
# of the place its gesture changed, the aspects the gesture changed; each undo or redo of it puts those back and
# keeps what it found in their place (PanelWdgt._swapPlaceOfNoSettle), so the two are one act.
#   I hold the widgets themselves, never their pixels: the tree or the bin keeps them. I ask nothing of them that any
# widget does not answer, so no class of widget is named here. Two lists: the undo list, the oldest step first, and
# the redo list, the step taken back last at its end.
#   LINEAR: a step recorded drops every step kept for redo.
#   CAPPED BY COUNT, at each step recorded (_record): the undo list holds at most MAXIMUM_STEPS, the oldest dropped
# first.
#   WHAT AN UNDO TAKES is the newest step whose widget still STANDS on the surface: alive, and its home seen through
# any island that turns it (Widget._parentThroughIslands) the surface itself. A step of a widget the person moved off
# the surface is passed over and kept, and counts again once the widget is moved back; a step of a destroyed widget
# (deleted, stamped into a drawing) is dropped.
#   WHAT A REDO TAKES is the newest step taken back that can be taken again: a made one whose widget still RESTS in
# the bin or on the shelf (alive, the test a program's way back out of storage makes, Widget.restoreFromStorage), a
# placed one whose widget still stands on the surface. Any other is passed over and kept, a destroyed widget's dropped.
#   In memory only: the surface leaves me out of every copy and every save (its transient lists), so a copied or
# a loaded surface has nothing to undo.

class SurfaceHistory

  # the most steps my undo list holds once a step is recorded (_record)
  @MAXIMUM_STEPS: 100

  # each a step {widget, made, kept} (my header)
  undoSteps: undefined
  redoSteps: undefined

  #: initialization

  constructor: ->
    @undoSteps = []
    @redoSteps = []

  #: testing

  # Have I a step to undo on `surface`, the surface I am of: does the widget of a step of my undo list still stand
  # on it? Asked every cycle (WorldWdgt._keepEditingOnScreenNoSettle): it reads no place and cannot throw.
  canUndo: (surface) ->
    @undoSteps.some (step) => @_stands step.widget, surface

  # Have I a step to redo on `surface`? Asked every cycle, as canUndo is.
  canRedo: (surface) ->
    @redoSteps.some (step) => @_canBeRedone step, surface

  # Is `aWdgt` the widget of a step of mine, to undo or to redo?
  remembers: (aWdgt) ->
    (@undoSteps.some (step) -> step.widget is aWdgt) or @redoSteps.some (step) -> step.widget is aWdgt

  # Does `aWdgt` STAND on `surface`: alive, and its home seen through any island that turns it the surface itself?
  _stands: (aWdgt, surface) ->
    not aWdgt.destroyed and aWdgt._parentThroughIslands() is surface

  # Does `aWdgt` REST in the bin or on the shelf: alive, and held by either (their holds looks through an island)?
  _rests: (aWdgt) ->
    not aWdgt.destroyed and (world.binWdgt?.holds(aWdgt) or world.shelfWdgt?.holds(aWdgt))

  # Can `step`, taken back, be taken again on `surface`: a made one while its widget rests, a placed one while its
  # widget stands on the surface?
  _canBeRedone: (step, surface) ->
    if step.made then @_rests step.widget else @_stands step.widget, surface

  #: recording

  # WHERE `aWdgt` STANDS, for a gesture about to move it: a record {surface, widget, place} of the widget proper (the
  # content of an island that turns it), the holder it stands on seen through that island, and its place there as
  # that holder keeps one (PanelWdgt.placeOf); undefined where it stands on nothing that keeps a place. Asked by the
  # two gestures that place a widget again, each before its first write: the hand as a person lifts
  # (ActivePointerWdgt.noteAboutToLift), a handle at its drag's first sample (HandleWdgt.noteDragOfMyTargetBegins).
  @standingOf: (aWdgt) ->
    widget = aWdgt._dropPolicyProxy()
    surface = widget._parentThroughIslands()
    place = surface?.placeOf? widget
    return undefined  unless place?
    {surface, widget, place}

  # THE GESTURE THAT READ `stood` (standingOf) IS OVER: its widget, if it is alive and stands on that surface still,
  # was placed again there, and the surface hears of it with the place it stood at before
  # (PanelWdgt.noteWidgetPlacedOnMe). One that left for another holder, or died, is no step of the surface.
  @notePlacedAgain: (stood) ->
    return  unless stood? and not stood.widget.destroyed
    return  unless stood.widget._parentThroughIslands() is stood.surface
    stood.surface.noteWidgetPlacedOnMe stood.widget, stood.place
    return

  # `aWdgt` WAS MADE on my surface: the newest step
  recordMade: (aWdgt) ->
    @_record widget: aWdgt, made: true

  # `aWdgt` WAS PLACED AGAIN on my surface, the newest step; `kept` is the record {place, aspects} of where it stood
  # before, in the aspects the gesture changed
  recordPlaced: (aWdgt, kept) ->
    @_record widget: aWdgt, made: false, kept: kept

  # KEEP `step`, the newest: the steps of destroyed widgets go, then every step kept for redo, then the oldest steps
  # while my undo list holds more than MAXIMUM_STEPS.
  _record: (step) ->
    @undoSteps = @undoSteps.filter (each) -> not each.widget.destroyed
    @redoSteps = []
    @undoSteps.push step
    @undoSteps.shift()  while @undoSteps.length > SurfaceHistory.MAXIMUM_STEPS
    return

  # LET GO OF every step of `aWdgt`, in either list: the surface tells me at its death on it
  # (PanelWdgt._reactToChildRemoved)
  forget: (aWdgt) ->
    @undoSteps = @undoSteps.filter (step) -> step.widget isnt aWdgt
    @redoSteps = @redoSteps.filter (step) -> step.widget isnt aWdgt
    return

  #: undoing

  # THE STEP TO UNDO on `surface`, the surface I am of: my newest step whose widget still stands on it, moved to my
  # redo list and answered, for the surface to take back; undefined with none. The steps of destroyed widgets go; a
  # step passed over whose widget is alive stays where it is in my list.
  takeForUndo: (surface) ->
    @undoSteps = @undoSteps.filter (each) -> not each.widget.destroyed
    step = @_newestOf @undoSteps, (each) => @_stands each.widget, surface
    return undefined  unless step?
    @undoSteps.splice @undoSteps.indexOf(step), 1
    @redoSteps.push step
    step

  # THE STEP TO REDO on `surface`: the newest one taken back that can be taken again (_canBeRedone), moved back to my
  # undo list and answered, for the surface to take again; undefined with none. The steps of destroyed widgets go; a
  # step passed over whose widget is alive stays where it is.
  takeForRedo: (surface) ->
    @redoSteps = @redoSteps.filter (each) -> not each.widget.destroyed
    step = @_newestOf @redoSteps, (each) => @_canBeRedone each, surface
    return undefined  unless step?
    @redoSteps.splice @redoSteps.indexOf(step), 1
    @undoSteps.push step
    step

  # the newest entry of `list` (its last) that `isIt` answers true of, or undefined
  _newestOf: (list, isIt) ->
    for index in [list.length - 1..0] by -1
      return list[index]  if isIt list[index]
    undefined
