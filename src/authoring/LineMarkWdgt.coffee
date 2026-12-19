# THE LINE: a line of the ink from the press to the pointer, previewed while dragged, painted at the release
class LineMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: previewShape, shape, strokeStart, ink, penSize
  strokeMoved: (pos) -> @previewShape 'line', @strokeStart(), pos, @ink(), @penSize(), false

  strokeEnded: (pos) -> @shape 'line', @strokeStart(), pos, @ink(), @penSize(), false

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [1, 4, 12]
