# THE ERASER: the pencil's nib in the drawing's paper
class EraserMarkWdgt extends MarkWdgt

  # WHAT I LAY IS THE BACKGROUND, seen as nothing there, so no mark of mine casts a shadow, which would be all of it
  # that showed (MarkWdgt.castsShadow). A person's own tool that lays its paper alone says so the same way.
  erases: true

  #: the stroke

  # verbs: dot, segment, previousPoint, paper, penSize, previewDot
  strokeBegan: (pos) -> @dot pos, @paper(), @penSize()

  strokeMoved: (pos) -> @segment @previousPoint(), pos, @paper(), @penSize()

  #: the hover

  hovered: (pos) -> @previewDot pos, @penSize()

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [6, 14, 30]
