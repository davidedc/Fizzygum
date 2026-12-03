class RectangleIconWdgt extends IconWdgt

  # what I am as a tool, in a word: the paint tool whose face I am shows it as its tooltip and is
  # named by it (CodeInjectingSimpleRectangularButtonWdgt). I show no tooltip of my own.
  toolName: "rectangle"

  #: initialization

  createAppearance: -> new RectangleIconAppearance @

  constructor: (@color) ->
    super
