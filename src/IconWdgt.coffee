class IconWdgt extends RatioLockedWdgt

  #: initialization

  constructor: (@color = WorldWdgt.theme.iconInk) ->
    super()
    @appearance = @createAppearance()

  # the generic icon; subclasses override with their specific appearance.
  # (a method, not a class field, so the build's dependency-finder still sees
  # the `new <X>IconAppearance` edge and orders the appearance before the icon.)
  createAppearance: -> new IconAppearance @

  #: hit testing

  # MY SUBSTANCE IS MY PICTURE: off it -- the bars a wide or tall box leaves beside the fitted
  # square, the empty corners of an arrow -- my claim is loose (Widget.yieldsPointerAt), so another
  # widget showing there takes the press. The picture's shape is my appearance's
  # (IconAppearance.pictureContainsPoint).
  yieldsPointerAt: (aPoint) ->
    not @appearance.pictureContainsPoint aPoint

  #: geometry

  widthWithoutSpacing: ->
    @appearance.widthWithoutSpacing()

  #: layout

  _resizeToWithoutSpacing: ->
    @_applyExtent @appearance.calculateRectangleOfIcon().extent()

  initialiseDefaultFrameContentLayoutSpec: ->
    super
    @_contentStackSpec.canSetHeightFreely = false
    # FIXED (grow 0): an icon keeps its own natural size as window content rather than
    # stretching to fill the window -- an aspect/natural-size object, like the clock. (Also makes
    # its width convergence-independent: at grow 0 getWidthInStack = min(desiredWidth, availW).)
    @_contentStackSpec.grow = 0

