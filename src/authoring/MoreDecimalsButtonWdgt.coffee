# Shows the selected spreadsheet cell's number with one decimal place more: the places it shows now, one
# more, set by the sheet's one style writer (SheetCellStyle.setDecimals, SimpleSpreadsheetWdgt.setCellStyle),
# which refuses a count above 10 in words, said beside the hand. A display format, the value itself
# unchanged; a cell showing no number has nothing to step from, and a press on me there does nothing. See
# EditorContentPropertyChangerButtonWdgt for the shared family contract.
# scripting API calls: SimpleSpreadsheetWdgt.setCellStyle

class MoreDecimalsButtonWdgt extends EditorContentPropertyChangerButtonWdgt

  toolTipMessage: "more decimals"

  # the decimal places stated, set one more than the cell shows (decimalsShown)
  verb: "setDecimals"

  _actOn: (subject) ->
    shown = subject.decimalsShown()
    subject.setDecimals shown + 1  if shown?
    return

  createAppearance: -> new MoreDecimalsIconAppearance @
