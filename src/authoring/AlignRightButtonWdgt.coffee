# Right-aligns the last-clicked widget (or its vertical-stack layout spec).
# See AlignButtonWdgt / EditorContentPropertyChangerButtonWdgt.
# scripting API calls: StringWdgt.alignRight, SimpleSpreadsheetWdgt.setCellStyle, Widget.alignInStack

class AlignRightButtonWdgt extends AlignButtonWdgt

  toolTipMessage: "align right"
  verb: "alignRight"
  horizontalAlignmentName: "RIGHT"

  createAppearance: -> new AlignRightIconAppearance @
