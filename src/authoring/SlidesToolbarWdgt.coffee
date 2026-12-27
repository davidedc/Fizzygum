# The slide-authoring toolbar, shared by SlideWdgt (the Slides Maker's docked
# toolbar) and the Super toolbar's "slides toolbar" creator (which opens the
# same toolbar in a window) -- one `new SlidesToolbarWdgt` at each site. The
# extraction precedent the whole ToolbarWdgt family follows: construction,
# batching and the born-locked rule all live on the ToolbarWdgt base.

class SlidesToolbarWdgt extends ToolbarWdgt

  # The two maps are products of the LAZY 'maps' part -- see DashboardsToolbarWdgt for how the list
  # keeps its order while they are not on offer.
  _toolbarItems: ->
    @_creatorsOf [
      "text box", "external link", "link to video", "world map", "USA map"
      "rectangle", "map pin", "speech bubble"
      "explosion", "scratch area", "flora", "scooter", "heart"
      "Fizzygum logo", "Fizzygum logo with text", "vaporwave background", "vaporwave sun"
      "arrow N", "arrow S", "arrow W", "arrow E", "arrow NW", "arrow NE", "arrow SW", "arrow SE"
    ]
