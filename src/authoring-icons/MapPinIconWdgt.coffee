class MapPinIconWdgt extends IconWdgt

  # what I am as a tool in a panel, in a word: the lid over me in a tool cell a person put me into shows it
  # as its tooltip (ToolPanelWdgt._cellFor; a toolbar's own cell of me shows its product row's name), and a
  # toolbar's overflow row names me by it (OverflowChevronButtonWdgt). I show no tooltip of my own.
  toolName: "map pin"

  #: initialization

  createAppearance: -> new MapPinIconAppearance @

  constructor: (@color) ->
    super
