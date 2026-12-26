# The dashboard-authoring toolbar -- DashboardsWdgt's tool column (docked-only
# today; the class is home-agnostic like every ToolbarWdgt).

class DashboardsToolbarWdgt extends ToolbarWdgt

  # The plots and the maps are products of the LAZY 'plots' and 'maps' parts, so they are not on offer
  # on a profile without those parts, nor on one that has them but has not loaded them (the hosting app
  # awaits both when it launches, so a docked toolbar has the lot). The list names them all in their
  # places, and a product not on offer gets no creator (ToolbarWdgt._creatorsOf), so the strip keeps its
  # ORDER whichever are missing.
  _toolbarItems: ->
    (@_creatorsOf ["text box", "external link", "scatter plot", "function plot", "bar plot", "3D plot", "world map", "USA map"]).concat [
      new MapPinIconWdgt

      new SpeechBubbleWdgt

      new ArrowNIconWdgt
      new ArrowSIconWdgt
      new ArrowWIconWdgt
      new ArrowEIconWdgt
      new ArrowNWIconWdgt
      new ArrowNEIconWdgt
      new ArrowSWIconWdgt
      new ArrowSEIconWdgt
    ]
