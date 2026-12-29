# A HISTORY, owned by its KEEPER: the STEPS a person took there that an undo takes back and a redo takes again, in the
# order taken. One class behind every undo. Three kinds of keeper today, each with steps of its own making:
#   a SURFACE (PanelWdgt: a slide's page, a plain panel, the desktop), for the widgets made on it, placed again on it
# and removed from it;
#   a DRAWING (StretchableCanvasWdgt), for the pixels its strokes, stamps and size changes replaced;
#   a TEXT (StringWdgt), for the states its typing left.
# A STEP is a plain record its keeper makes and reads; I read nothing of it and write two fields of my own on it: `at`,
# its STAMP, and `weight`. What a step holds is what its keeper needs to go to the other side of it, and TAKING a step
# SWAPS: the keeper puts back what the step holds and leaves in it what it replaced, so an undo and a redo of a step are
# one act of its keeper, and the step taken back holds what a redo needs.
#   Two lists: the undo list, the oldest step first, and the redo list, the step taken back last at its end.
#   STAMPED: a step's `at` is the world's count of steps (WorldWdgt.stampForAStep) when it last changed sides --
# recorded, taken back or taken again -- so within a list a later step has the greater stamp, and the newest steps of
# two histories can be told apart.
#   LINEAR: a step recorded drops every step kept for redo.
#   CAPPED BY WEIGHT, at each step recorded (record): its keeper states my BUDGET when it makes me and what each step
# WEIGHS as it records it (a surface: one a step, a hundred steps; a drawing and a text: the bytes the step holds).
# Once a step is kept my undo list weighs at most my budget, the oldest steps dropped first and the newest always kept,
# however heavy.
#   WHAT AN UNDO OR A REDO TAKES is the newest step of its list that its keeper CAN TAKE now, by the test the keeper
# hands me (a surface: a step whose widget is where the act finds it; a drawing and a text hand none, and every step
# of theirs can be taken). A step passed over stays where it is in my list, and counts again once it can be taken.
#   A STEP MAY STAY OPEN (openStep): the newest step, which its keeper may go on joining acts to in place of recording
# a step for each (a surface: the nudges of one widget are one step). The next step recorded closes it, and so does a
# step taken back.
#   I TELL THE WORLD WHEN MY ANSWERS FLIP (_changing): whenever my undo list, or my redo list, comes to hold a step or
# to hold none, so the Undo and Redo cells read their subject again (WorldWdgt.noteUndoAnswersChanged).
#   In memory only: every keeper leaves me out of its copies and its saves (its transient lists), so a copied or a
# loaded keeper has nothing to undo.

class UndoHistory

  # each a step, a record of my keeper's (my header)
  undoSteps: undefined
  redoSteps: undefined
  # the most my undo list weighs once a step is recorded (record), in the unit my keeper weighs its steps in
  budget: undefined
  # THE STEP STILL OPEN, the newest of my undo list then, or undefined (my header)
  openStep: undefined

  #: initialization

  constructor: (@budget) ->
    @undoSteps = []
    @redoSteps = []

  #: testing

  # THE STEP AN UNDO WOULD TAKE: the newest of my undo list that `canBeTaken` answers true of (every step, with no
  # test handed), or undefined. Asked every cycle (WorldWdgt._keepEditingOnScreenNoSettle), so the test reads no place
  # and cannot throw.
  stepToUndo: (canBeTaken) ->
    @_newestOf @undoSteps, canBeTaken

  # THE STEP A REDO WOULD TAKE: the newest of my redo list that `canBeTaken` answers true of. Asked every cycle, as
  # stepToUndo is.
  stepToRedo: (canBeTaken) ->
    @_newestOf @redoSteps, canBeTaken

  #: recording

  # KEEP `step`, the newest, weighing `weight`, and answer it: every step kept for redo goes, then the oldest steps
  # while my undo list weighs more than my budget, never `step` itself. With `staysOpen` it is the step still open
  # (openStep).
  record: (step, weight, staysOpen) ->
    @_changing =>
      step.at = world.stampForAStep()
      step.weight = weight
      @redoSteps = []
      @undoSteps.push step
      held = 0
      held += each.weight  for each in @undoSteps
      held -= @undoSteps.shift().weight  while held > @budget and @undoSteps.length > 1
      @openStep = if staysOpen then step else undefined
      step

  # LET GO OF every step `isIt` answers true of, in either list
  forgetWhere: (isIt) ->
    @_changing =>
      @undoSteps = @undoSteps.filter (step) -> not isIt step
      @redoSteps = @redoSteps.filter (step) -> not isIt step
      @openStep = undefined  if @openStep? and isIt @openStep
      return

  # LET GO OF every step kept for redo
  forgetRedo: ->
    @_changing =>
      @redoSteps = []
      return

  #: undoing

  # THE STEP TO UNDO: my newest step that can be taken back (stepToUndo), moved to my redo list, stamped and answered,
  # for my keeper to swap with what stands; undefined with none. It closes the step still open.
  takeForUndo: (canBeTaken) ->
    @_take @stepToUndo(canBeTaken), @undoSteps, @redoSteps

  # THE STEP TO REDO: the newest one taken back that can be taken again (stepToRedo), moved back to my undo list, its
  # newest then, stamped and answered, for my keeper to swap with what stands; undefined with none.
  takeForRedo: (canBeTaken) ->
    @_take @stepToRedo(canBeTaken), @redoSteps, @undoSteps

  # MOVE `step` from the list it is in to the end of the other, stamped, and answer it; nothing with no step
  _take: (step, from, to) ->
    return undefined  unless step?
    @_changing =>
      from.splice from.indexOf(step), 1
      to.push step
      step.at = world.stampForAStep()
      @openStep = undefined
      step

  # RUN `change`, a change of my lists, and answer what it answers; where my undo list, or my redo list, came to hold
  # a step or to hold none, the world hears that what an undo would do has changed.
  _changing: (change) ->
    hadUndo = @undoSteps.length > 0
    hadRedo = @redoSteps.length > 0
    answer = change()
    world.noteUndoAnswersChanged()  if (@undoSteps.length > 0) isnt hadUndo or (@redoSteps.length > 0) isnt hadRedo
    answer

  # the newest entry of `list` (its last) that `isIt` answers true of (the last itself with no test), or undefined
  _newestOf: (list, isIt) ->
    return list[list.length - 1]  unless isIt?
    for index in [list.length - 1..0] by -1
      return list[index]  if isIt list[index]
    undefined
