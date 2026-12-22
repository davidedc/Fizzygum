# THE TEXT TOOL: a text at the press, opened at the release by the surface (a drawing holds it pending), typed in at
# once, in the ink and at the pen's size
class TextMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: openPendingText, strokeStart
  strokeEnded: (pos) -> @openPendingText @strokeStart()

  # A PRESS ON A WIDGET THAT TAKES TYPING (StringWdgt.isTextEntryField) IS THE WIDGET'S, not my stroke's
  # (ActivePointerWdgt.strokeHostOf asks, at a press and at a hover): it puts the caret in it there, or a drag
  # from it selects in it, as a press with no tool held does, and no new text opens over it. Asked of my class's
  # prototype with the pressed widget, before any instance of mine is made.
  leavesThePressTo: (pressed) ->
    pressed.isTextEntryField?() ? false

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [12, 18, 28]
