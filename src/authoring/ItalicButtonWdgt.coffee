# Toggles italic on the last-clicked widget, and shows active while that text is italic.
# See EditorContentPropertyChangerButtonWdgt for the shared family contract.
# scripting API calls: StringWdgt.setItalic, SimpleSpreadsheetWdgt.setCellStyle

class ItalicButtonWdgt extends EditorContentPropertyChangerButtonWdgt

  toolTipMessage: "italic"

  # a slant stated, the one the text I act on is not drawn in now
  verb: "setItalic"

  # the slant flipped: the toggle is mine, the subject's setter states the result
  _actOn: (subject) ->
    # settling-call-sanctioned: a press at event time, outside any pass (activated, my one caller): my
    #   subject's own public setter settles it, a text's the text, a SheetCellStyle's its cell through its sheet
    subject.setItalic not subject.isItalic
    return

  createAppearance: -> new ItalicIconAppearance @

  # ACTIVE while the text I act on is italic: what I would undo if pressed (the family's mirror)
  isActiveTool: ->
    @_subjectOfferingMyVerb()?.isItalic is true
