# A prompt whose value is a colour: a ColorPickerWdgt above the [Close] [OK]
# buttons. This is the folded Widget.pickColor: the ad-hoc inline MenuWdgt that
# colour picking hand-rolls becomes a first-class member of the prompt family.
# Widget.pickColor routes here.

class ColorPromptWdgt extends PromptWdgt

  # the picker is this prompt's value editor (color has no text field, so the
  # base's tempPromptEntryField stays undefined); declared for duplicate remapping.
  colorPicker: undefined

  #: initialization

  constructor: (widgetOpeningThePopUp, target, opts = {}) ->
    super widgetOpeningThePopUp, target, opts
    @_buildPromptRows()

  _buildAndAddValueEditorInto: (panel) ->
    @colorPicker = new ColorPickerWdgt @defaultValue
    panel._addNoSettle @colorPicker
    # _addNoSettle skips the child's calculateAndUpdateExtent (which the old bare
    # @__add ran to size the picker into the panel's width); run it explicitly.
    @colorPicker.calculateAndUpdateExtent?()

  #: accessing

  # my value is the picker's colour, not an entry field's string.
  _promptValue: ->
    @colorPicker.getColor()

  #: testing

  # I am editor CHROME (Frame-model plan §5.D D2a), as a menu is: I hold no text a person types into, only a
  # picker and my buttons, so a press anywhere in me neither takes the editor focus nor clears it, and ends no
  # edit (the pointer asks by ANCESTRY: my picker, its palette, my bar and buttons). So the text in a tool's reach
  # stays in reach while a colour is picked here, and the answer reaches it (MoreColorsButtonWdgt.holdInkFromPrompt).
  excludedFromEditorFocusTracking: ->
    true
