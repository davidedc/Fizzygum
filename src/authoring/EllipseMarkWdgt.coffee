# THE ELLIPSE: a ring of the ink at the pen's size, the ellipse inscribed in the box of the press and the
# pointer, previewed while dragged, painted at the release
class EllipseMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: previewShape, shape, strokeStart, ink, penSize
  strokeMoved: (pos) -> @previewShape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), false

  strokeEnded: (pos) -> @shape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), false

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [1, 4, 12]
