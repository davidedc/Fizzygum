# The "Super toolbar" -- the toolbar of the creators whose products are toolbars
# (ToolbarsApp opens it in a window; each creator opens one specific toolbar in a window of its own), the place a toolbar
# can be called up floating, whichever window docks it too: the text, snippets, slides, sheet,
# dashboards, plots, paint, patch-programming and windows toolbars. A Drawings Maker's colour band
# (PaintColorsToolbarWdgt) has no entry here: it comes with its window, and a window missing it
# brings it back through its "Toolbar" row (FrameWdgt._missingToolbarClasses).

class SuperToolbarWdgt extends ToolbarWdgt

  #: printing

  # the app's one name, as its desktop caption writes it (AppCatalog), so my window is titled with
  # it; every other toolbar is plain "toolbar" (ToolPanelWdgt.viewportColloquialName)
  colloquialName: ->
    "Super toolbar"

  #: initialization

  # The plots toolbar, and the row that opens it, both belong to the LAZY 'plots' part (PlotProducts),
  # so this strip simply does not offer it until the part is in. That is deliberate and it is why the
  # toolbar lives in the part too: every one of PlotsToolbarWdgt's items is a plot's creator, so a row
  # here opening a toolbar whose own list comes up empty would pop an EMPTY window -- a worse answer
  # than not offering the toolbar yet.
  _toolbarItems: ->
    @_creatorsOf ["text toolbar", "text snippets", "slides toolbar", "sheet toolbar", "dashboards toolbar", "plots toolbar", "paint toolbar", "patch programming toolbar", "windows toolbar"]
