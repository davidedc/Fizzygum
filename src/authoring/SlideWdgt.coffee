# The framed SLIDE citizen (Frame-model plan §5.B, owner decision D2): kind
# name + icon + toolbar variant on the GenericPanelWdgt family base.

class SlideWdgt extends GenericPanelWdgt

  #: printing

  colloquialName: ->
    "Slides Maker"

  #: shortcuts

  representativeIcon: ->
    new SimpleSlideIconWdgt

  #: docking

  # the toolbars the frame docks in its edge slots (§5.C), each at its own side
  _toolbarClasses: ->
    [SlidesToolbarWdgt]
