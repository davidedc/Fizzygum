class IconAppearance extends Appearance

  # preferredSize and specificationSize should be
  # in the same ratio
  preferredSize: new Point 200, 200

  # this is the dimension of the "original" canvas
  # that the actual code paints on.
  specificationSize: new Point 200, 200

  # Does my art TYPE glyphs (a letter, a word) from the glyph atlases? A declared fact of the face: a
  # face that types one cannot be kept as pixels taken once (livePictureOn, below). The typed faces
  # (TypedFaceIconAppearance: the text tools' B, I and </>, the sheet's decimals) and the logo with its
  # word do.
  typesGlyphs: false

  #: colour roles

  # Icon fill color: the explicit ownColorInsteadOfWidgetColor if set, otherwise the ink the
  # host widget's STATE shows, for a widget whose ink is a function of its state (an icon
  # button's glyph by its pointer state, IconButtonWdgt._fillForMyState; a toolbar property
  # tool's by whether it has something to act on,
  # EditorContentPropertyChangerButtonWdgt._fillForMyState), read as I paint, otherwise the
  # host widget's color. The one precedence: my paint reads it as a string
  # (_iconColorString), a live picture of me takes it as a colour (livePictureOn).
  _iconColor: ->
    @ownColorInsteadOfWidgetColor ? @widget._fillForMyState?() ? @widget.color

  # The icon fill color as a string. Subclass paintFunctions call this instead of
  # repeating the ownColorInsteadOfWidgetColor?-ternary inline (was copied ~64×).
  # _-tier: internal paint helper, only ever @-self-called from paintFunctions.
  _iconColorString: ->
    @_iconColor().toString()

  #: copying and serialization

  # A PICTURE OF MY FACE THAT STAYS LIVE, for a widget that shows what my widget looks like
  # (InertIconHolderWdgt: a toolbar overflow menu's row picture), when my face types glyphs
  # (typesGlyphs); for any other face, none (the holder keeps a raster). The picture is my own kind of
  # face, worn by that widget, with no colour of its own: the ink my face shows as the picture is taken
  # (_iconColor) becomes the HOLDER's colour, so a face that paints in its icon ink (a typed face) paints
  # in the holder's ink by the one icon-ink precedence -- the ink its state asks for when it asks one
  # (its row disabled), else that colour; a face that paints its own fixed colours (the logo with its
  # word) keeps them. A raster taken once cannot be that picture: a face typed while its atlas is still loading
  # is typed in placeholder boxes, and only a face that is typed again when the atlas lands -- the
  # holder's own, recorded as the holder's cold draw -- shows the glyph.
  livePictureOn: (aWidget) ->
    return undefined unless @typesGlyphs
    aWidget.setColor @_iconColor()
    new @constructor aWidget

  #: colour roles

  # The system-wide icon outline colour, as a string (the theme's iconOutline role; Color.toString
  # computes the string once per Color and keeps it, so every paint after the first reads a field).
  _outlineColorString: ->
    WorldWdgt.theme.iconOutline.toString()

  #: drawing

  # default icon is a ring — one direct mid-radius stroke: outer r 91.5, inner r 78.1 in
  # specification space. It stays a circle under the icon transform because
  # calculateRectangleOfIcon aspect-fits to a square, so the paint scale is always UNIFORM.
  paintFunction: (context) ->
    context.strokeStyle = @_iconColorString()
    context.lineWidth = 13.4
    context.strokeCircle 100.5, 98.5, 84.8




  #: geometry

  calculateRectangleOfIcon: ->
    boxHeight = @widget.height()
    boxWidth = @widget.width()

    # THE INK'S OWN SIDE, where my widget names one: a chrome icon is a TARGET first (ruling G3 --
    # "the bar arrange must never equate glyph with box"), so a title-strip button sized to the
    # whole slot the strip reserved for it still draws the smaller glyph, centred in that slot; so
    # does a toolbar tool that is its own target in a tool cell, its picture in the cell's mark box
    # (GlassBoxBottomWdgt). A widget naming no glyph side -- a desktop icon, a Template's
    # thumbnail, a glyph-faced toolbar tool -- has its mark fill its box, which is what those want.
    glyphSide = @widget.glyphSize
    height = if glyphSide? then Math.min boxHeight, glyphSide else boxHeight
    width = if glyphSide? then Math.min boxWidth, glyphSide else boxWidth

    scaleW = Math.abs(width / @preferredSize.width())
    scaleH = Math.abs(height / @preferredSize.height())


    # default: stretch
    # nothing to do


    # aspect fit
    scaleW = Math.min(scaleW, scaleH)
    scaleH = scaleW

    # aspect fill
    #scaleW = Math.max(scaleW, scaleH)
    #scaleH = scaleW

    # center
    #scaleW = 1
    #scaleH = 1

    result = new Rectangle(Math.min(0, @preferredSize.width()), Math.min(0, @preferredSize.height()), Math.abs(@preferredSize.width()), Math.abs(@preferredSize.height()))
    result2W = result.width() * scaleW
    result2H = result.height() * scaleH
    # centred in the WIDGET's box -- the target -- which the ink is free to be smaller than
    result2X = @widget.left() + (boxWidth - (result2W)) / 2
    result2Y = @widget.top() + (boxHeight - (result2H)) / 2

    result = new Rectangle result2X, result2Y, result2X + result2W, result2Y + result2H
    return result.round()

  widthWithoutSpacing: ->
    @calculateRectangleOfIcon().width()

  # MY PICTURE'S SILHOUETTE, where it is far from filling its square: closed polygons in my own
  # specification units (the units paintFunction draws in), a point inside ANY of them being on
  # the picture. Undefined -- the default, and what most faces want -- is the whole fitted square
  # (calculateRectangleOfIcon). A face declares it when most of its square is empty and what it
  # draws is one plain figure (the eight arrows, whose paint fills this same polygon). A rough
  # hull is right: this says where a press MEANS the picture, it is not a test of its ink.
  pictureOutlines: undefined

  # IS THIS POINT ON MY PICTURE? aPoint is in my widget's plane. Not shapeContainsPoint: that is
  # my widget's SHAPE, its whole box (a chrome button wears me and is a target first: ruling G3);
  # this is the picture alone, which IconWdgt.yieldsPointerAt asks. The square my paint draws in,
  # and within it my declared outlines where I declare some, tested at the logical pixel's centre
  # carried into specification units by the mapping _paintColoredIcon paints through.
  pictureContainsPoint: (aPoint) ->
    square = @calculateRectangleOfIcon()
    return false unless square.containsPoint aPoint
    return true unless @pictureOutlines?
    x = (Math.floor(aPoint.x) + 0.5 - square.left()) * @specificationSize.width() / square.width()
    y = (Math.floor(aPoint.y) + 0.5 - square.top()) * @specificationSize.height() / square.height()
    for outline in @pictureOutlines
      return true if IconAppearance.outlineContainsPoint outline, x, y
    false

  # Is (x, y) inside this closed polygon, an array of [x, y] corners? Even-odd, by the crossings of
  # a ray to the right. Asked of the CLASS: it needs only the corners.
  @outlineContainsPoint: (outline, x, y) ->
    inside = false
    previous = outline[outline.length - 1]
    for corner in outline
      if (corner[1] > y) isnt (previous[1] > y) and x < (previous[0] - corner[0]) * (y - corner[1]) / (previous[1] - corner[1]) + corner[0]
        inside = not inside
      previous = corner
    inside

  #: drawing

  # This method only paints this very widget's "image",
  # it doesn't descend the children
  # recursively. The recursion mechanism is done by fullPaintIntoAreaOrBlitFromBackBuffer, which
  # eventually invokes paintIntoAreaOrBlitFromBackBuffer.
  # Note that this widget might paint something on the screen even if
  # it's not a "leaf".
  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
    keyValues = @_calculateKeyValuesOrNil aContext, clippingRectangle
    return undefined unless keyValues?
    [damageBox,sl,st,al,at,w,h] = keyValues

    # the icon art (paintFunction) sets its own colours, so the shadow pass renders it to a
    # scratch and blits the black silhouette (the shadow-pass paint contract).
    if appliedShadow?
      @_paintDamagedAreaAsBlackSilhouette aContext, al, at, w, h, appliedShadow, (sctx) =>
        @_paintColoredIcon sctx, al, at, w, h
      return

    @_paintColoredIcon aContext, al, at, w, h

  _paintColoredIcon: (aContext, al, at, w, h) ->
    aContext.save()

    # clip out the damage rectangle as we are
    # going to paint the whole of the box
    aContext.clipToRectangle al,at,w,h

    aContext.globalAlpha = @widget.alpha

    aContext.useLogicalPixelsUntilRestore()

    result = @calculateRectangleOfIcon()


    aContext.translate(result.left(), result.top())
    aContext.scale(result.width() / @preferredSize.width(), result.height() / @preferredSize.height())
    aContext.scale(@preferredSize.width() / @specificationSize.width(), @preferredSize.height() / @specificationSize.height())

    ## at this point, you draw in a squareSize x squareSize
    ## canvas, and it gets painted in a square that fits
    ## the widget, right in the middle.
    @paintFunction aContext

    aContext.restore()

  #: path building

  # a closed polygon through these [x, y] corners, as the current path
  _closedPolygon: (context, corners) ->
    context.beginPath()
    context.moveTo corners[0][0], corners[0][1]
    for corner in corners[1..]
      context.lineTo corner[0], corner[1]
    context.closePath()

  oval: (context, x, y, w, h) ->
    context.save()
    context.beginPath()
    context.translate x, y
    context.scale w / 2, h / 2
    context.arc 1, 1, 1, 0, 2 * Math.PI
    context.closePath()
    context.restore()
    return

  # uses moveTos to create unconnected circles
  # (otherwise the arcs create a joint path)
  # basically does the equivalent of what context.rect does
  circle: (context, x, y, r) ->
    context.moveTo x, y
    context.arc x, y, r, 0, 2 * Math.PI

  arc: (context, x, y, w, h, startAngle, endAngle, isClosed) ->
    context.save()
    context.beginPath()
    context.translate x, y
    context.scale w / 2, h / 2
    context.arc 1, 1, 1, Math.PI / 180 * startAngle, Math.PI / 180 * endAngle
    if isClosed
      context.lineTo 1, 1
      context.closePath()
    context.restore()
    return

  #: shared figures

  # ---- shared icon frame primitives (pure code-motion from subclass paintFunctions) ----
  # These emit exactly the same context ops, in the same order, as the inline copies
  # they replace, so the rendered pixels are byte-identical. Where a subclass draws its
  # own content BETWEEN the two halves of a frame (e.g. SimpleSlide's card, the
  # scrolling/cropping window panels), the halves are split into two helpers so call
  # order is preserved.

  # (The SimpleSlide / PatchProgramming / GenericPanel / Dashboards icons draw
  # their card through SizeAwareIconAppearance._contentCard.)

  # The two window title-bar dots, shared by every window-chrome icon.
  _paintWindowTitleDots: (context, colorString) ->
    @oval context, 11, 11, 6, 6
    context.fillStyle = colorString
    context.fill()
    @oval context, 22, 11, 6, 6
    context.fillStyle = colorString
    context.fill()

  # The window frame: the title-bar underline plus the outer border rectangle.
  _paintWindowFrame: (context, colorString) ->
    context.beginPath()
    context.moveTo 5, 24
    context.lineTo 91, 24
    context.strokeStyle = colorString
    context.lineWidth = 4
    context.stroke()
    context.beginPath()
    context.rect 4, 4, 88, 88
    context.strokeStyle = colorString
    context.lineWidth = 3.5
    context.lineJoin = 'round'
    context.stroke()

  # The rounded-square badge (outer frame filled with the outline colour, plus the
  # inner rounded square with a hole filled with the icon colour). Shared by the
  # ShortcutArrow icon and the FanoutPin appearance; both draw it contiguously.
  _paintRoundedSquareBadge: (context, outlineColorString, iconColorString) ->
    context.beginPath()
    context.moveTo 81.16, 4
    context.lineTo 19.84, 4
    context.lineTo 19.84, 4
    context.bezierCurveTo 11.09, 4, 4, 11.09, 4, 19.84
    context.lineTo 4, 81.16
    context.lineTo 4, 81.16
    context.bezierCurveTo 4, 89.91, 11.09, 97, 19.84, 97
    context.lineTo 81.16, 97
    context.lineTo 81.16, 97
    context.bezierCurveTo 89.91, 97, 97, 89.91, 97, 81.16
    context.lineTo 97, 19.84
    context.lineTo 97, 19.84
    context.bezierCurveTo 97, 11.09, 89.91, 4, 81.16, 4
    context.closePath()
    context.fillStyle = outlineColorString
    context.fill()
    context.beginPath()
    context.moveTo 78.82, 7.72
    context.lineTo 22.83, 7.72
    context.lineTo 22.83, 7.72
    context.bezierCurveTo 14.84, 7.72, 8.37, 14.19, 8.37, 22.18
    context.lineTo 8.37, 78.17
    context.lineTo 8.37, 78.17
    context.bezierCurveTo 8.37, 86.16, 14.84, 92.63, 22.83, 92.63
    context.lineTo 78.82, 92.63
    context.lineTo 78.82, 92.63
    context.bezierCurveTo 86.81, 92.63, 93.28, 86.16, 93.28, 78.17
    context.lineTo 93.28, 22.18
    context.lineTo 93.28, 22.18
    context.bezierCurveTo 93.28, 14.19, 86.81, 7.72, 78.82, 7.72
    context.closePath()
    context.moveTo 85.39, 78.17
    context.lineTo 85.39, 78.17
    context.bezierCurveTo 85.39, 81.8, 82.45, 84.74, 78.82, 84.74
    context.lineTo 22.83, 84.74
    context.lineTo 22.83, 84.74
    context.bezierCurveTo 19.2, 84.74, 16.26, 81.8, 16.26, 78.17
    context.lineTo 16.26, 22.18
    context.lineTo 16.26, 22.18
    context.bezierCurveTo 16.26, 18.55, 19.2, 15.61, 22.83, 15.61
    context.lineTo 78.82, 15.61
    context.lineTo 78.82, 15.61
    context.bezierCurveTo 82.45, 15.61, 85.39, 18.55, 85.39, 22.18
    context.lineTo 85.39, 78.17
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()

  # The L-shaped plot axes glyph, shared by the Function / Scatter / Bar plot icons.
  _paintPlotAxes: (context, iconColorString) ->
    context.beginPath()
    context.moveTo 7, 8
    context.lineTo 11.25, 8
    context.lineTo 11.25, 88.76
    context.lineTo 92, 88.76
    context.lineTo 92, 93
    context.lineTo 7, 93
    context.lineTo 7, 8
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()

  # The palette swatch (gradient-filled background, bordered rectangle, picker line and
  # handle oval), shared by the Color/Grayscale palette icons — the gradient is the only
  # difference between them, so it is built by each subclass and passed in.
  _paintPaletteSwatch: (context, gradient, iconColorString) ->
    context.fillStyle = gradient
    context.fillRect 21, 19, 58, 63
    context.beginPath()
    context.rect 20.5, 17.5, 60, 66
    context.strokeStyle = iconColorString
    context.lineWidth = 4
    context.lineCap = 'round'
    context.lineJoin = 'round'
    context.stroke()
    context.beginPath()
    context.moveTo 81, 51
    context.lineTo 90, 51
    context.strokeStyle = iconColorString
    context.lineWidth = 2
    context.stroke()
    @oval context, 88.5, 48, 6, 6
    context.fillStyle = iconColorString
    context.fill()
