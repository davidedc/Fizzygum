# Shows the selected spreadsheet cell's number with one decimal place fewer: the places it shows now, one
# fewer, set by the sheet's one style writer (SheetCellStyle.setDecimals, SimpleSpreadsheetWdgt.setCellStyle),
# which refuses a count below 0 in words, said beside the hand. A display format, the value itself
# unchanged; a cell showing no number has nothing to step from, and a press on me there does nothing. See
# EditorContentPropertyChangerButtonWdgt for the shared family contract.
# scripting API calls: SimpleSpreadsheetWdgt.setCellStyle

class FewerDecimalsButtonWdgt extends EditorContentPropertyChangerButtonWdgt

  toolTipMessage: "fewer decimals"

  # the decimal places stated, set one fewer than the cell shows (decimalsShown)
  verb: "setDecimals"

  _actOn: (subject) ->
    shown = subject.decimalsShown()
    subject.setDecimals shown - 1  if shown?
    return

  createAppearance: -> new FewerDecimalsIconAppearance @
