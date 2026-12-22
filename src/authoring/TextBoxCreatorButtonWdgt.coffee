class TextBoxCreatorButtonWdgt extends CreatorButtonWdgt

  toolTipMessage: "text box"

  createAppearance: -> new TextIconAppearance @, WorldWdgt.theme.toolbarGlyph

  # a text box (TextWdgt.textBox, the one construction of it the text tool's text off a drawing shares), 150 x 75
  # where I stand
  _createWidgetToBeHandled: ->
    switcheroo = TextWdgt.textBox "insert text here"
    switcheroo._applyBounds @position(), new Point 150, 75
    return switcheroo
