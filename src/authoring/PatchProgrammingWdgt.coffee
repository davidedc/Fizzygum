# The framed PATCH-PROGRAMMING citizen (Frame-model plan §5.B): kind name +
# icon + toolbar variant on the GenericPanelWdgt family base. (Re-based from
# the retired StretchableEditableWdgt editor shape -- the plain name was
# already the citizen name.)

class PatchProgrammingWdgt extends GenericPanelWdgt

  #: printing

  # the app's one name, as its desktop caption writes it (AppCatalog)
  colloquialName: ->
    "Patch programming"

  #: shortcuts

  representativeIcon: ->
    new PatchProgrammingIconWdgt

  #: docking

  # the toolbars the frame docks in its edge slots (§5.C), each at its own side -- the SAME list the
  # floating components toolbar summons (one-variant rule)
  _toolbarClasses: ->
    [PatchProgrammingToolbarWdgt]
