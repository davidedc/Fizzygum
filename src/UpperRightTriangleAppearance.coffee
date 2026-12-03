class UpperRightTriangleAppearance extends Appearance

  positionWithinParent: undefined

  constructor: (widget, @positionWithinParent = "topRight") ->
    super widget

  # This method only paints this very widget's "image",
  # it doesn't descend the children
  # recursively. The recursion mechanism is done by fullPaintIntoAreaOrBlitFromBackBuffer, which
  # eventually invokes paintIntoAreaOrBlitFromBackBuffer.
  # Note that this widget might paint something on the screen even if
  # it's not a "leaf".
  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->

    @_paintInLocalScope aContext, clippingRectangle, appliedShadow, (ctx) =>
      # Shadow-pass paint contract (Widget.coffee "How the shadow painting works"): the art
      # colour goes BLACK under appliedShadow — the scope already applied the shadow's alpha.
      @_renderingHelper ctx, (if appliedShadow? then WorldWdgt.theme.shadowColor else @_fillColor())

  # The colour I fill my widget's triangle with, asked in the order every filling appearance asks it:
  # the fill its pointer STATE shows, for a widget whose look is a function of its state (its
  # _fillForMyState, a soft hook, which my one wearer, the code pane's modified mark, does not answer);
  # else its own colour -- or, for a widget that holds none of its own because it wears a theme role
  # until a colour is set on it, the role it answers (its _surfaceFill, a soft hook: the modified
  # mark's), read here as I paint, so a saved or duplicated widget wears the look of the world it is
  # painted in.
  _fillColor: ->
    @widget._fillForMyState?() ? @widget.color ? @widget._surfaceFill?()

  _renderingHelper: (context, color) ->
    context.save()

    # (no lineCap here: this paint only ever fill()s — caps affect strokes alone,
    # and a stray cap/width state is exactly what blocks the strokeLine/arc
    # direct fast paths, which are butt-cap-gated)
    context.lineWidth = 1

    context.fillStyle = color.toString()

    context.beginPath()
    if @positionWithinParent == "topRight"
      context.moveTo 0, 0
      context.lineTo @widget.width(), @widget.height()
      context.lineTo @widget.width(), 0
    else if @positionWithinParent == "topLeft"
      context.moveTo 0, 0
      context.lineTo 0, @widget.height()
      context.lineTo @widget.width(), 0
    context.closePath()
    context.fill()

    context.restore()

  # The triangular half of the box, which is the whole reason the two triangle widgets carry
  # this appearance: they react to the pointer over the drawn half only, and that is stated
  # HERE, in the shape, rather than on the widgets.
  shapeContainsPoint: (aPoint) ->
    # first quickly check if the point is even
    # within the bounding box
    if !@widget.boundsContainPoint aPoint
      return false

    thisWidgetPosition = @widget.position()

    relativePoint = new Point aPoint.x - thisWidgetPosition.x, aPoint.y - thisWidgetPosition.y

    relativePoint.x / relativePoint.y >= @widget.width()/@widget.height()

