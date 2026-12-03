# The framed DASHBOARD citizen (Frame-model plan §5.B, owner decision D2):
# kind name + icon + toolbar variant on the GenericPanelWdgt family base.

class DashboardWdgt extends GenericPanelWdgt

  #: printing

  colloquialName: ->
    "Dashboards Maker"

  #: shortcuts

  representativeIcon: ->
    new DashboardsIconWdgt

  #: docking

  # the toolbars the frame docks in its edge slots (§5.C), each at its own side
  _toolbarClasses: ->
    [DashboardsToolbarWdgt]
