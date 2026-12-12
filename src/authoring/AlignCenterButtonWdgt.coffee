# Center-aligns the last-clicked widget (or its vertical-stack layout spec).
# See AlignButtonWdgt / EditorContentPropertyChangerButtonWdgt.
# scripting API calls: StringWdgt.alignCenter, SimpleSpreadsheetWdgt.setCellStyle, Widget.alignInStack

class AlignCenterButtonWdgt extends AlignButtonWdgt

  toolTipMessage: "align center"
  verb: "alignCenter"
  horizontalAlignmentName: "CENTER"

  createAppearance: -> new AlignCenterIconAppearance @
