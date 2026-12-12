# Toggles bold on the last-clicked widget, and shows active while that text is bold.
# See EditorContentPropertyChangerButtonWdgt for the shared family contract.
# scripting API calls: StringWdgt.setBold, SimpleSpreadsheetWdgt.setCellStyle

class BoldButtonWdgt extends EditorContentPropertyChangerButtonWdgt

  toolTipMessage: "bold"

  # a weight stated, the one the text I act on is not drawn in now
  verb: "setBold"

  # the weight flipped: the toggle is mine, the subject's setter states the result
  _actOn: (subject) ->
    # settling-call-sanctioned: a press at event time, outside any pass (activated, my one caller): my
    #   subject's own public setter settles it, a text's the text, a SheetCellStyle's its cell through its sheet
    subject.setBold not subject.isBold
    return

  createAppearance: -> new BoldIconAppearance @

  # ACTIVE while the text I act on is bold: what I would undo if pressed (the family's mirror)
  isActiveTool: ->
    @_subjectOfferingMyVerb()?.isBold is true
