# THE FILLED ELLIPSE: the ellipse inscribed in the box of the press and the pointer, filled with the ink,
# previewed while dragged, painted at the release
class FilledEllipseMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: previewShape, shape, strokeStart, ink (filled, a shape takes no size: 1 stands for none)
  strokeMoved: (pos) -> @previewShape 'ellipse', @strokeStart(), pos, @ink(), 1, true

  strokeEnded: (pos) -> @shape 'ellipse', @strokeStart(), pos, @ink(), 1, true
