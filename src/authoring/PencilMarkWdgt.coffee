# THE PENCIL: a dot at the press, then a line of the ink from each point to the next, at the pen's size
class PencilMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: dot, segment, previousPoint, ink, penSize, previewDot
  strokeBegan: (pos) -> @dot pos, @ink(), @penSize()

  strokeMoved: (pos) -> @segment @previousPoint(), pos, @ink(), @penSize()

  #: the hover

  hovered: (pos) -> @previewDot pos, @penSize()

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [1, 4, 12]
