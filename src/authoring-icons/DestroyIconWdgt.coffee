class DestroyIconWdgt extends IconWdgt

  colloquialName: ->
    "\"Destroy\" icon"

  # what I am as a tool in a panel, in a word: the lid over me in a tool cell a person put me into shows it
  # as its tooltip (ToolPanelWdgt._cellFor; a toolbar's own cell of me shows its product row's name), and a
  # toolbar's overflow row names me by it (OverflowChevronButtonWdgt). I show no tooltip of my own.
  toolName: "explosion"

  createAppearance: -> new DestroyIconAppearance @

  constructor: (@color) ->
    super
