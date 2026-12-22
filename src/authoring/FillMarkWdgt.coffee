# THE FILL: the region joined to the pressed pixel, within a tolerance of its colour, flooded with the ink
class FillMarkWdgt extends MarkWdgt

  # MY STROKE READS ITS SURFACE (fillAt floods what the surface shows), so a press opening it waits while any text's
  # letters are not in yet (ActivePointerWdgt.pressWouldBakeColdText): what it reads it keeps. A person's own tool
  # whose stroke reads its surface (pixelAt, fillAt) says so the same way.
  readsItsSurface: true

  #: the stroke

  # verbs: fillAt, ink
  strokeBegan: (pos) -> @fillAt pos, @ink()
