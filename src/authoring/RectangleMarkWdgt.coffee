# THE RECTANGLE: a ring of the ink at the pen's size in the box of the press and the pointer, previewed while
# dragged, painted at the release
class RectangleMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: previewShape, shape, strokeStart, ink, penSize
  strokeMoved: (pos) -> @previewShape 'rectangle', @strokeStart(), pos, @ink(), @penSize(), false

  strokeEnded: (pos) -> @shape 'rectangle', @strokeStart(), pos, @ink(), @penSize(), false

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [1, 4, 12]
