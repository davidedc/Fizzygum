# The plots/graphs toolbar (floating home: the window the Super toolbar's "plots toolbar" creator opens).

class PlotsToolbarWdgt extends ToolbarWdgt

  _toolbarItems: ->
    @_creatorsOf ["scatter plot", "function plot", "bar plot", "3D plot"]
