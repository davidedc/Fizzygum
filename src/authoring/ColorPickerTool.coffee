# THE COLOUR PICKER: the pressed pixel's colour becomes the ink, and the tool held before it is held again
class ColorPickerTool extends PaintTool

  #: the stroke

  # verbs: setInk, pixelAt, armPreviousTool
  strokeBegan: (pos) ->
    @setInk @pixelAt pos
    @armPreviousTool()
