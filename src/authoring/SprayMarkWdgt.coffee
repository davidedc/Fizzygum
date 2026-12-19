# THE SPRAY: a puff of one-pixel dots of the ink inside a disc at the press and at each point, drawn from
# the stroke's seeded random source
class SprayMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: sprayAt, ink, penSize
  strokeBegan: (pos) -> @sprayAt pos, @ink(), @penSize(), 12

  strokeMoved: (pos) -> @sprayAt pos, @ink(), @penSize(), 12

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [8, 16, 28]
