# A SURFACE'S HISTORY, owned by the surface it is of (PanelWdgt: a slide's page, a plain panel, the desktop): the
# STEPS a person took on it that an undo takes back and a redo takes again, in the order taken. Three kinds, one list:
#   A WIDGET MADE on the surface (PanelWdgt.noteWidgetMadeOnMe: a paint tool's mark kept there as a widget at its
# release, a new widget the hand dropped, a creator's product, the text tool's note). Its undo sends the widget to
# the bin; its redo puts it back as the surface kept it.
#   A WIDGET REMOVED from the surface (PanelWdgt._removeAsAStepNoSettle: a person's close of it sent it to the bin, by its
# menu's Delete or, a window standing there, by its Close). The made step's mirror: its undo puts the widget back as
# the surface kept it; its redo sends it to the bin again.
#   A WIDGET PLACED AGAIN on the surface (PanelWdgt.noteWidgetPlacedOnMe: moved, resized or turned by the hand or by
# a handle, or nudged by an arrow key, staying on the surface). Its undo puts it back as it stood before the gesture;
# its redo, as the gesture left it. The nudges of one widget are ONE step while their RUN stays open (openRun): any
# other step recorded closes it, and so does an undo.
# A step is a record {widget, kind, kept}: `kind` is "made", "removed" or "placed", and `kept` is what its next undo
# or redo puts back, a record {place, aspects}: a place as the surface keeps one (PanelWdgt.placeOf) and the names of
# the aspects of it that count. A made or a removed step keeps the whole place its widget stood at for as long as
# the widget is off the surface, and nothing while it stands there. A placed step keeps, of the place its gesture
# changed, the aspects the gesture changed; each undo or redo of it puts those back and keeps what it found in their
# place (PanelWdgt._swapPlaceOfNoSettle), so the two are one act.
#   I hold the widgets themselves, never their pixels: the tree or the bin keeps them. I ask nothing of them that any
# widget does not answer, so no class of widget is named here. Two lists: the undo list, the oldest step first, and
# the redo list, the step taken back last at its end.
#   LINEAR: a step recorded drops every step kept for redo.
#   CAPPED BY COUNT, at each step recorded (_record): the undo list holds at most MAXIMUM_STEPS, the oldest dropped
# first.
#   WHAT AN UNDO OR A REDO TAKES is the newest step of its list whose widget is WHERE THE ACT FINDS IT (_canBeTaken).
# The act that puts a widget back on the surface -- a removed step taken back, a made step taken again -- finds it
# RESTING in the bin or on the shelf (alive, the test a program's way back out of storage makes,
# Widget.restoreFromStorage). Every other act finds it STANDING on the surface: alive, and its home seen through any
# island that turns it (Widget._parentThroughIslands) the surface itself. A step whose widget is elsewhere is passed
# over and kept, and counts again once the widget is back where the act finds it (moved off the surface and back;
# taken out of the bin by hand and deleted again); a step of a destroyed widget (the bin emptied, a widget stamped
# into a drawing) is dropped.
#   In memory only: the surface leaves me out of every copy and every save (its transient lists), so a copied or
# a loaded surface has nothing to undo.

class SurfaceHistory

  # the most steps my undo list holds once a step is recorded (_record)
  @MAXIMUM_STEPS: 100

  # each a step {widget, kind, kept} (my header)
  undoSteps: undefined
  redoSteps: undefined
  # THE RUN STILL OPEN: the placed step a placing in a run joins (recordPlaced), the newest of my undo list then; or
  # undefined. Closed by the next step recorded (_record), by an undo (takeForUndo; a redo only ever follows one, so
  # it finds none open) and when its widget dies (forget).
  openRun: undefined

  #: initialization

  constructor: ->
    @undoSteps = []
    @redoSteps = []

  #: testing

  # Have I a step to undo on `surface`, the surface I am of: can a step of my undo list be taken back
  # (_canBeTaken)? Asked every cycle (WorldWdgt._keepEditingOnScreenNoSettle): it reads no place and cannot throw.
  canUndo: (surface) ->
    @undoSteps.some (step) => @_canBeTaken step, surface, true

  # Have I a step to redo on `surface`? Asked every cycle, as canUndo is.
  canRedo: (surface) ->
    @redoSteps.some (step) => @_canBeTaken step, surface, false

  # Is `aWdgt` the widget of a step of mine, to undo or to redo?
  remembers: (aWdgt) ->
    (@undoSteps.some (step) -> step.widget is aWdgt) or @redoSteps.some (step) -> step.widget is aWdgt

  # Does `aWdgt` STAND on `surface`: alive, and its home seen through any island that turns it the surface itself?
  _stands: (aWdgt, surface) ->
    not aWdgt.destroyed and aWdgt._parentThroughIslands() is surface

  # Does `aWdgt` REST in the bin or on the shelf: alive, and held by either (their holds looks through an island)?
  _rests: (aWdgt) ->
    not aWdgt.destroyed and (world.binWdgt?.holds(aWdgt) or world.shelfWdgt?.holds(aWdgt))

  # CAN `step` BE TAKEN on `surface` -- back, for an undo (`back` true), or again, for a redo: is its widget where
  # the act finds it (my header)? The act that puts the widget back on the surface (a removed step taken back, a
  # made step taken again) finds it resting; every other finds it standing on the surface.
  _canBeTaken: (step, surface, back) ->
    if step.kind is (if back then "removed" else "made") then @_rests step.widget else @_stands step.widget, surface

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

  # THE SURFACE THAT KEEPS AS A STEP WHAT A PERSON DOES TO `aWdgt` WHERE IT STANDS -- its move, its resize, its turn,
  # its close -- or undefined: the holder it stands on seen through any island that turns it (standingOf), where that
  # holder keeps such steps (PanelWdgt.keepsStepsOf). Asked before a person's close of a widget (Widget.closeAsAStep).
  @surfaceKeepingStepsOf: (aWdgt) ->
    stood = @standingOf aWdgt
    stood.surface  if stood?.surface.keepsStepsOf stood.widget

  # `aWdgt` WAS MADE on my surface: the newest step
  recordMade: (aWdgt) ->
    @_record widget: aWdgt, kind: "made"

  # `aWdgt` IS BEING REMOVED from my surface by a person's close of it: the newest step, answered so the surface, as
  # it takes the widget off, gives it the place to keep (PanelWdgt._removeAsAStepNoSettle)
  recordRemoved: (aWdgt) ->
    @_record widget: aWdgt, kind: "removed"

  # `aWdgt` WAS PLACED AGAIN on my surface, the newest step; `kept` is the record {place, aspects} of where it stood
  # before, in the aspects the gesture changed.
  #   A placing `inARun` (an arrow key's nudge, PanelWdgt.nudgeAsAStep, which changes where and nothing else) joins
  # the run still open (openRun) where that run is of the same widget: it is that step still, which goes on keeping
  # where the widget stood before the run, so one undo takes the whole run back. Else it is a step that opens a run.
  recordPlaced: (aWdgt, kept, inARun) ->
    return @openRun  if inARun and @openRun?.widget is aWdgt
    step = @_record widget: aWdgt, kind: "placed", kept: kept
    @openRun = step  if inARun
    step

  # KEEP `step`, the newest, and answer it: the steps of destroyed widgets go, then every step kept for redo, then
  # the oldest steps while my undo list holds more than MAXIMUM_STEPS.
  _record: (step) ->
    @undoSteps = @undoSteps.filter (each) -> not each.widget.destroyed
    @redoSteps = []
    @openRun = undefined
    @undoSteps.push step
    @undoSteps.shift()  while @undoSteps.length > SurfaceHistory.MAXIMUM_STEPS
    step

  # LET GO OF every step of `aWdgt`, in either list: the surface tells me at its death on it
  # (PanelWdgt._reactToChildRemoved)
  forget: (aWdgt) ->
    @undoSteps = @undoSteps.filter (step) -> step.widget isnt aWdgt
    @redoSteps = @redoSteps.filter (step) -> step.widget isnt aWdgt
    @openRun = undefined  if @openRun?.widget is aWdgt
    return

  #: undoing

  # THE STEP TO UNDO on `surface`, the surface I am of: my newest step that can be taken back (_canBeTaken), moved to
  # my redo list and answered, for the surface to take back; undefined with none. The steps of destroyed widgets go;
  # a step passed over whose widget is alive stays where it is in my list.
  takeForUndo: (surface) ->
    @undoSteps = @undoSteps.filter (each) -> not each.widget.destroyed
    step = @_newestOf @undoSteps, (each) => @_canBeTaken each, surface, true
    return undefined  unless step?
    @undoSteps.splice @undoSteps.indexOf(step), 1
    @redoSteps.push step
    @openRun = undefined
    step

  # THE STEP TO REDO on `surface`: the newest one taken back that can be taken again (_canBeTaken), moved back to my
  # undo list and answered, for the surface to take again; undefined with none. The steps of destroyed widgets go; a
  # step passed over whose widget is alive stays where it is.
  takeForRedo: (surface) ->
    @redoSteps = @redoSteps.filter (each) -> not each.widget.destroyed
    step = @_newestOf @redoSteps, (each) => @_canBeTaken each, surface, false
    return undefined  unless step?
    @redoSteps.splice @redoSteps.indexOf(step), 1
    @undoSteps.push step
    step

  # the newest entry of `list` (its last) that `isIt` answers true of, or undefined
  _newestOf: (list, isIt) ->
    for index in [list.length - 1..0] by -1
      return list[index]  if isIt list[index]
    undefined
