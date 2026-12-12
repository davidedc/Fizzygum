# Shows the selected spreadsheet cell's number with one decimal place fewer: the places it shows now, one
# fewer, set by the sheet's one style writer (SheetCellStyle.setDecimals, SimpleSpreadsheetWdgt.setCellStyle),
# which refuses a count below 0 in words, said beside the hand. A display format, the value itself
# unchanged; a cell showing no number has nothing to step from, so on it I show dimmed and a press is refused. See
# EditorContentPropertyChangerButtonWdgt for the shared family contract.
# scripting API calls: SimpleSpreadsheetWdgt.setCellStyle

class FewerDecimalsButtonWdgt extends EditorContentPropertyChangerButtonWdgt

  toolTipMessage: "fewer decimals"

  # the decimal places the cell shows (SheetCellStyle.decimalsShown), which I step one fewer than: a cell showing no
  # number has none, so it offers me nothing to act on (EditorContentPropertyChangerButtonWdgt: I show dimmed there,
  # and a press is refused), as a font size tool steps from the size a text has
  verb: "decimalsShown"

  _actOn: (subject) ->
    subject.setDecimals subject.decimalsShown - 1
    return

  createAppearance: -> new FewerDecimalsIconAppearance @
