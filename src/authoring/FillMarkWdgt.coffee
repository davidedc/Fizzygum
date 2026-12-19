# THE FILL: the region joined to the pressed pixel, within a tolerance of its colour, flooded with the ink
class FillMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: fillAt, ink
  strokeBegan: (pos) -> @fillAt pos, @ink()
