# The slide-authoring toolbar, shared by SlideWdgt (the Slides Maker's docked
# toolbar) and the Super toolbar's "slides toolbar" creator (which opens the
# same toolbar in a window) -- one `new SlidesToolbarWdgt` at each site. The
# extraction precedent the whole ToolbarWdgt family follows: construction,
# batching and the born-locked rule all live on the ToolbarWdgt base.

class SlidesToolbarWdgt extends ToolbarWdgt

  # The two maps are products of the LAZY 'maps' part -- see DashboardsToolbarWdgt for how the list
  # keeps its order while they are not on offer.
  _toolbarItems: ->
    (@_creatorsOf ["text box", "external link", "link to video", "world map", "USA map"]).concat [
      new RectangleWdgt

      new MapPinIconWdgt

      new SpeechBubbleWdgt

      new DestroyIconWdgt
      new ScratchAreaIconWdgt
      new FloraIconWdgt
      new ScooterIconWdgt
      new HeartIconWdgt

      new FizzygumLogoIconWdgt
      new FizzygumLogoWithTextIconWdgt
      new VaporwaveBackgroundIconWdgt
      new VaporwaveSunIconWdgt

      new ArrowNIconWdgt
      new ArrowSIconWdgt
      new ArrowWIconWdgt
      new ArrowEIconWdgt
      new ArrowNWIconWdgt
      new ArrowNEIconWdgt
      new ArrowSWIconWdgt
      new ArrowSEIconWdgt
    ]
