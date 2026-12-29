# AuthoringCommands -- the command table of the authoring part: what only its toolbars offer. The four commands
# of a sheet's selected cell (its fill, its decimals shown, a slider entered in it), which a sheet's cell style
# offers and a text does not, and the snippets window, whose app class its row names. What a row is, and why this
# table stands in this part: CommandCatalog, the tables' one reader.

class AuthoringCommands

  # The sheet toolbar's own commands in its order, then the snippets window. ONE LINE PER ROW, no blank line
  # and no comment inside the object (CommandCatalog).
  @rows: ->
    "fill color": {does: "pickFillColor"}
    "fewer decimals": {steps: {from: "decimalsShown", by: ((places) -> places - 1), to: "setDecimals"}}
    "more decimals": {steps: {from: "decimalsShown", by: ((places) -> places + 1), to: "setDecimals"}}
    "slider in cell": {does: "enterSource", with: ["new SliderWdgt 1, 100, 50, 1"]}
    "useful snippets": {launches: TemplatesApp}
