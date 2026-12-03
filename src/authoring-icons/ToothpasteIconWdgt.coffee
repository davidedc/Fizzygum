class ToothpasteIconWdgt extends IconWdgt

  # what I am as a tool, in a word: my own word, since no paint tool has me as its face. Whatever shows
  # me as a tool shows it as its tooltip -- a button wearing me as its face
  # (CodeInjectingSimpleRectangularButtonWdgt), the lid over me in a tool cell (ToolPanelWdgt). I show
  # no tooltip of my own.
  toolName: "toothpaste"

  createAppearance: -> new ToothpasteIconAppearance @

  constructor: (@color) ->
    super
