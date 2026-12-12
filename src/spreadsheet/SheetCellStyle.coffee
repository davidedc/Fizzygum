# SheetCellStyle — what the editing tools act on while a spreadsheet is the editor focus: the STYLE of
# its selected cell (docs/archive/spreadsheet-ux-plan.md R4/R5). The text tools duck-type their target
# (EditorContentPropertyChangerButtonWdgt._styleSubject asks the focus for textStyleSubject, else uses
# the focus itself), so this answers the same small protocol a StringWdgt does — the FIELDS they read
# (isBold, isItalic, fontName, originallySetFontSize, horizontalAlignment, and the font stacks a font
# tool picks from) and the METHODS they call (toggleWeight, toggleItalic, setFontName, setFontSize, the
# three aligns) — plus the sheet's own tools' (pickFillColor, setDecimals and the decimalsShown it steps
# from, enterSource).
#   It holds no style of its own. The style is the cell's FORMAT (SheetCellRecord.format, document
# state, so it survives scroll, zoom, save/load and duplicate); the fields below are read from it as
# this object is made, which is when a tool asks, and every method writes it through the sheet's one
# writer, the program's call too (SimpleSpreadsheetWdgt.setCellStyle), which refuses what no cell is set
# in, shows the cell in its new style and tells the tools.
#   A plain class, never a widget, never kept: the sheet makes a fresh one per ask.

class SheetCellStyle

  # the default a cell without a format of its own shows: the theme's cell role at 100%
  constructor: (@sheet, @address) ->
    format = @sheet.model.cellAt(@address)?.format
    base = WorldWdgt.theme.fonts.spreadsheetCell
    @isBold = (format?.bold ? base.bold) is true
    @isItalic = format?.italic is true
    @fontName = format?.fontName ? base.family
    @originallySetFontSize = format?.fontSize ? base.size
    # the alignment the cell SETS, or none: a cell without one shows its content's (numbers right,
    # the rest left — SimpleSpreadsheetWdgt._textLookFor), and no alignment tool reads as active
    # for it, so the tools hold still as the selection crosses numbers, text and empty cells
    @horizontalAlignment = if format?.align? then AlignmentSpecHorizontal[format.align] else undefined
    # the font stacks a font tool sets by name (ChangeFontButtonWdgt, FormatAsCodeButtonWdgt): the
    # text widget's, so a cell and a text agree on what "mono" is
    for own key, value of StringWdgt.prototype when /FontStack$/.test key
      @[key] = value

  toggleWeight: ->
    @sheet.setCellStyle @address, bold: not @isBold

  toggleItalic: ->
    @sheet.setCellStyle @address, italic: not @isItalic

  setFontName: (fontName) ->
    @sheet.setCellStyle @address, fontName: fontName

  setFontSize: (size) ->
    @sheet.setCellStyle @address, fontSize: size

  alignLeft: ->
    @sheet.setCellStyle @address, align: "LEFT"

  alignCenter: ->
    @sheet.setCellStyle @address, align: "CENTER"

  alignRight: ->
    @sheet.setCellStyle @address, align: "RIGHT"

  # ── the sheet's own tools ───────────────────────────────────────────────────────────────

  # the fill tool: the colour prompt, whose choice fills the cell
  pickFillColor: ->
    @sheet.pickFillFor @address

  # the decimals tools' write: the cell shows its number to `count` places (the sheet refuses a count off
  # 0 to 10, which a step past either end meets, and the tool's press says beside the hand)
  setDecimals: (count) ->
    @sheet.setCellStyle @address, decimals: count

  # the decimal places the cell shows now, or undefined when it shows no number: what the decimals tools
  # step one fewer or one more from, counted from the number's own text where the format sets none
  decimalsShown: ->
    record = @sheet.model.cellAt @address
    return undefined unless typeof record?.value is "number"
    return record.format.decimals if record.format?.decimals?
    text = record.value.toString()
    point = text.indexOf "."
    if point < 0 then 0 else text.length - point - 1

  # the slider-in-cell tool: a source entered in the cell as if typed
  enterSource: (source) ->
    @sheet.enterSource @address, source
