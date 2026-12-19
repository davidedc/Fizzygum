# THE TEXT TOOL: a pending text at the press, opened at the release, typed in at once, in the ink and at the
# pen's size
class TextMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: openPendingText, strokeStart
  strokeEnded: (pos) -> @openPendingText @strokeStart()

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [12, 18, 28]
