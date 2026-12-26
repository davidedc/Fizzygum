# The patch-programming toolbar -- ONE list for both homes (PatchProgrammingWdgt's
# docked column and the floating window the Super toolbar's "patch programming toolbar"
# creator opens), per the one-variant-per-content-type rule (Frame-model plan §5.C).

class PatchProgrammingToolbarWdgt extends ToolbarWdgt

  _toolbarItems: ->
    @_creatorsOf ["text box", "slider node", "color palette", "grayscale palette", "calculating node"]
