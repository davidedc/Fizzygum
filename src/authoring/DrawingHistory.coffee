# A DRAWING'S HISTORY, owned by its canvas (StretchableCanvasWdgt): the STEPS an undo takes back and a
# redo brings again, each one the pixels a step changed, never a widget. Two lists: the undo list, oldest
# step first, and the redo list, the step undone last at its end.
#   LINEAR: a step recorded drops every step kept for redo.
#   CAPPED BY BYTES, at each step recorded (record): once it is kept, the steps of both lists hold at most
# MAXIMUM_BYTES of pixels between them, the oldest steps dropped first and the newest always kept, however
# large. Between records the lists may hold more: an undo or a redo of a size step leaves in the step the
# painting the drawing stood in, which may be larger than the one it gave back, until the next record trims
# them. That swap moves a painting between the drawing and its step and adds none to the memory they hold.
#   A STEP is a plain record the canvas makes and reads. A PAINT step holds a rectangle of the painting,
# its top left (`x`, `y`, in the painting's own pixels) and its `pixels` (an ImageData of the rectangle's
# size); a SIZE step holds the drawing's `painting` as it was (a canvas, or none for a drawing never
# painted), its `grid` and its page's `extent`. A step's bytes are its pixels' bytes (_bytesOf).
#   Undo and redo SWAP a step with the drawing, which is the canvas's work: a step taken for undo moves to
# the redo list, and the canvas hands it what it replaced, so a redo takes it back the other way.
#   In memory only: the canvas leaves me out of every copy and every save (its transient lists), so a
# copied or a loaded drawing has nothing to undo.

class DrawingHistory

  # the most bytes of step pixels my two lists hold between them once a step is recorded (record): 32 MB
  @MAXIMUM_BYTES: 32 * 1024 * 1024

  undoSteps: undefined
  redoSteps: undefined

  #: initialization

  constructor: ->
    @undoSteps = []
    @redoSteps = []

  #: testing

  # Have I a step to undo?
  canUndo: ->
    @undoSteps.length > 0

  # Have I a step to redo?
  canRedo: ->
    @redoSteps.length > 0

  #: recording

  # KEEP `step`, the newest: every step kept for redo goes, then the oldest steps go while both my lists
  # hold more than MAXIMUM_BYTES of pixels, never `step` itself.
  record: (step) ->
    @redoSteps = []
    @undoSteps.push step
    held = @_bytesHeld()
    while held > DrawingHistory.MAXIMUM_BYTES and @undoSteps.length > 1
      held -= @_bytesOf @undoSteps.shift()
    return

  #: undoing

  # THE STEP TO UNDO, my newest, moved to my redo list and answered, for the canvas to swap with its
  # drawing; undefined with none
  takeForUndo: ->
    step = @undoSteps.pop()
    @redoSteps.push step  if step?
    step

  # THE STEP TO REDO, the one undone last, moved back to my undo list and answered, for the canvas to
  # swap with its drawing; undefined with none
  takeForRedo: ->
    step = @redoSteps.pop()
    @undoSteps.push step  if step?
    step

  #: measuring

  # the bytes of pixels my two lists hold, counted afresh: a size step swapped with its drawing holds a
  # painting of another size than it held before
  _bytesHeld: ->
    held = 0
    held += @_bytesOf step  for step in @undoSteps
    held += @_bytesOf step  for step in @redoSteps
    held

  # A STEP'S BYTES, its pixels': four bytes a pixel of a paint step's rectangle or of a size step's
  # painting; none for a size step of a drawing never painted
  _bytesOf: (step) ->
    pixels = step.pixels ? step.painting
    if pixels? then pixels.width * pixels.height * 4 else 0
