# THE FILLED RECTANGLE: the box of the press and the pointer filled with the ink, previewed while dragged,
# painted at the release
class FilledRectangleMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: previewShape, shape, strokeStart, ink (filled, a shape takes no size: 1 stands for none)
  strokeMoved: (pos) -> @previewShape 'rectangle', @strokeStart(), pos, @ink(), 1, true

  strokeEnded: (pos) -> @shape 'rectangle', @strokeStart(), pos, @ink(), 1, true
