# IMMUTABLE — a value object; fields are never written after construction. See
# docs/architecture/immutable-value-classes.md.
#
# A PAPER: the background a surface is shown on, as it hands it to its marks to lay where they lay paper (an
# eraser's cover, a toothpaste's shine): a GROUND colour, and over it a wallpaper pattern where the surface wears one
# (the desktop: WorldWdgt.paperForMarks), else none (a page, a drawing: PanelWdgt.paperForMarks,
# StretchableCanvasWdgt.paperForMarks). A mark lays a paper through its one road (MarkWdgt._layInkOver): this
# background painted where its laying covers, at the place it is laid at.
class Paper

  # THE GROUND, a Color: under my pattern, and all of me where I have none
  color: undefined
  # MY PATTERN'S NAME, one of the wallpaper's (Wallpaper.pattern2..7), drawn over my ground; undefined for none
  patternName: undefined

  # a shared, immutable value: deep copies keep the reference (see Duplicator)
  keptByReferenceOnDeepCopy: true

  #: initialization

  # `color` my ground, `patternName` my pattern (none: a flat paper, my ground alone)
  constructor: (@color, patternName) ->
    @patternName = patternName  if patternName?

  #: comparing

  # THE SAME PAPER: `other` is a paper with my ground and my pattern (a colour has neither, and is no paper)
  equals: (other) ->
    @ is other or (other?.color? and other.patternName is @patternName and @color.equals other.color)

  #: printing

  # my ground's, as a colour prints (Color.toString)
  toString: ->
    @color.toString()

  #: drawing

  # THE PHASE I AM LAID AT FOR `place`, a Point of whole plane units from the top left of what lays me to the top
  # left of what I am laid on: where in my pattern's tile that place falls, each way the place modulo the tile's
  # side (Wallpaper.TILE_SIDE), never negative -- two places of one phase show my pattern alike. A flat paper
  # looks alike everywhere: one phase for every place.
  phaseAt: (place) ->
    return Point.ZERO  unless @patternName?
    side = Wallpaper.TILE_SIDE
    new Point ((place.x % side) + side) % side, ((place.y % side) + side) % side

  # ME, PAINTED over `area` of `context`, a Rectangle of the context's DEVICE pixels (the context drawn at no
  # scale): my ground, then my pattern's tile repeated from the device point `origin` (Wallpaper.fillPattern: the
  # tile the desktop paints its wallpaper with). The one way a paper is painted.
  paintBackgroundInto: (context, area, origin) ->
    context.save()
    context.fillStyle = @color.toString()
    context.fillRect area.left(), area.top(), area.width(), area.height()
    context.restore()
    Wallpaper.fillPattern context, @patternName, area, origin, 1
    return
