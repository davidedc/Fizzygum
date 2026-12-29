# CoreCommands -- the command table of core: what a text's style is asked (its font, weight, slant, size and
# alignment) and the undo pair. What a row is, and why this table stands in core: CommandCatalog, the tables'
# one reader. A command's name is what a person reads of it: a toolbar cell's hover words, a menu row's label.
#
# A recipe that is more than one expression is a method below, named by the row through the class: inside a row's
# function `@` is the row.

class CoreCommands

  # The text's commands in the text toolbar's order, then the undo pair. ONE LINE PER ROW, no blank line and no
  # comment inside the object (CommandCatalog).
  @rows: ->
    "change font": {choice: {title: "Fonts", of: (-> StringWdgt.fontStackMenuEntries()), field: "fontName", set: "setFontName"}}
    "bold": {flag: {field: "isBold", set: "setBold"}}
    "italic": {flag: {field: "isItalic", set: "setItalic"}}
    "format as code": {flag: {field: "fontName", set: "setFontName", onValue: "monoFontStack", offValue: "justArialFontStack"}}
    "increase font size": {steps: {from: "originallySetFontSize", by: ((size) -> CoreCommands.fontSizeAbove size), to: "setFontSize"}}
    "decrease font size": {steps: {from: "originallySetFontSize", by: ((size) -> CoreCommands.fontSizeBelow size), to: "setFontSize"}}
    "align left": {does: "alignLeft", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.LEFT}, orInAStack: "LEFT"}
    "align center": {does: "alignCenter", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.CENTER}, orInAStack: "CENTER"}
    "align right": {does: "alignRight", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.RIGHT}, orInAStack: "RIGHT"}
    "undo": {does: "undo", subject: "undoSubject", onlyWhile: "canUndo"}
    "redo": {does: "redo", subject: "undoSubject", onlyWhile: "canRedo"}

  # THE FONT SIZE ONE STEP UP THE LADDER from `size`: by ones below 12, by twos to 28, then 36, 48, 72 and 80,
  # then by tens
  @fontSizeAbove: (size) ->
    if size < 12
      size + 1
    else if size < 28
      size + 2
    else if size < 36
      36
    else if size < 48
      48
    else if size < 72
      72
    else if size < 80
      80
    else
      size + 10

  # THE FONT SIZE ONE STEP DOWN THE LADDER from `size`: the same rungs, taken downwards
  @fontSizeBelow: (size) ->
    if size > 90
      size - 10
    else if size > 80
      80
    else if size > 72
      72
    else if size > 48
      48
    else if size > 36
      36
    else if size > 28
      28
    else if size > 12
      size - 2
    else
      size - 1
