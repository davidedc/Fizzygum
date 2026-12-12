# Left-aligns the last-clicked widget (or its vertical-stack layout spec).
# See AlignButtonWdgt / EditorContentPropertyChangerButtonWdgt.
# scripting API calls: StringWdgt.alignLeft, SimpleSpreadsheetWdgt.setCellStyle, Widget.alignInStack

class AlignLeftButtonWdgt extends AlignButtonWdgt

  toolTipMessage: "align left"
  verb: "alignLeft"
  horizontalAlignmentName: "LEFT"

  createAppearance: -> new AlignLeftIconAppearance @
