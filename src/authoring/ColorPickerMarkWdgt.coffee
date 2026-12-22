# THE COLOUR PICKER: the pressed pixel's colour becomes the ink, and what the hand held before it, a tool or none, is held again
class ColorPickerMarkWdgt extends MarkWdgt

  # MY STROKE READS ITS SURFACE (pixelAt takes the colour the surface shows), so a press opening it waits while any
  # text's letters are not in yet (ActivePointerWdgt.pressWouldBakeColdText): what it reads it keeps. A person's own
  # tool whose stroke reads its surface (pixelAt, fillAt) says so the same way.
  readsItsSurface: true

  #: the stroke

  # verbs: setInk, pixelAt, armPreviousTool
  strokeBegan: (pos) ->
    @setInk @pixelAt pos
    @armPreviousTool()
