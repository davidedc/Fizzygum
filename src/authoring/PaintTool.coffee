# A PAINT TOOL, and the STROKE it lays: a plain object (no widget) a paint surface makes at the press that
# opens a stroke (CanvasGlassTopWdgt.pressBegan: `new` the tool class its holder of the tool names) and
# drops at the release. I hold the surface I work on (surface), my stroke's state -- where it began, its
# last point, how far it has run, its trail and its seeded random source -- and the PAINT VERBS a tool's
# code speaks (my category of that name), which lay whole drawing pixels on the canvas under the surface
# through my rasterizers (my category "drawing"); the feedback I show goes on the surface's own raster.
# A surface hovered makes one of me too, for my `hovered` alone, and keeps none.
#
# A TOOL IS A SUBCLASS OF MINE, one file each for the stock tools (PencilTool, SprayTool, …), and a class
# made here for a person's own ("Make my own" on a paint tool cell: Spray2Tool, a subclass of SprayTool). A
# subclass writes the HOOKS my surface calls through me, each one a tool may leave out -- strokeBegan at
# the press, strokeMoved at each pressed move to a new point, strokeEnded at the release, hovered at a move
# that lays no paint, each told its drawing pixel -- any helpers they call, and `sizes`, the pen's pixels
# at the size steps a holder may hold (penSize reads it); it writes no constructor, and inherits mine. A
# hook speaks my verbs (`@dot`, `@segment`, `@ink()`…), `super` where it builds on a tool, and @surface for
# what no verb says. Holders hold a tool by its class's NAME ("PencilTool"), which named turns back into
# the class, so an edit of a tool's code reaches its next stroke through the class itself, with nothing
# told.

class PaintTool

  # THE PAINT SURFACE I work on (a CanvasGlassTopWdgt), given as I am made
  surface: undefined
  # MY STROKE'S LAST POINT, a drawing pixel (what previousPoint answers a tool that joins its points),
  # or undefined where the run is broken: the pointer left my surface mid-stroke (strokeRunBreaks), and
  # my next point starts the run again at its own point, so no join crosses the drawing where the
  # pointer never went
  _previousPoint: undefined
  # WHERE MY STROKE BEGAN: the press's drawing pixel (what strokeStart answers a tool that draws from
  # it, a shape), undefined before my stroke opens
  _strokeStart: undefined
  # HOW FAR MY STROKE HAS RUN, in drawing pixels (what strokeLength answers): the distances between its
  # successive points, each added once its pressed move is done with, 0 at the press. A run the pointer
  # broke (strokeRunBreaks) adds nothing across the gap.
  _strokeLength: 0
  # MY STROKE'S TRAIL (what strokePointAt answers from): each point my stroke has passed through, with
  # the length run when it got there ({point, run}), from the press's pixel at 0, the point a pressed
  # move paints at put in before its strokeMoved runs; undefined before my stroke opens. A run the
  # pointer broke adds a point at the same length, so the trail jumps the gap at once.
  _strokeTrail: undefined
  # MY STROKE'S RANDOM SOURCE (a SeededRandom: what random draws from), made as my stroke opens and
  # seeded with the drawing's count of strokes (StretchableCanvasWdgt.nextStrokeSeed), so the same
  # strokes on the same drawing paint the same pixels; asked for before my stroke opens (a hover's
  # tool), it is made seeded with the count as it stands, which it does not count on.
  _random: undefined

  # THE TOOL CLASS `name` NAMES, or undefined. A name is DATA (a holder's field, a loaded file's), so it
  # is asked of boot's classNamed and answered only for a subclass of mine: never me (I paint nothing),
  # never another class, never a name that names none.
  @named: (name) ->
    toolClass = classNamed name  if typeof name is "string"
    toolClass  if toolClass? and toolClass.prototype instanceof PaintTool

  # DOES THE TOOL `name` NAMES TAKE A SIZE: does it answer `sizes`, its own or inherited? What a pen size
  # cell dims by (DrawingSizeButtonWdgt.hasSomethingToActOn). A name of no tool, and none, take no size.
  @takesASize: (name) ->
    PaintTool.named(name)?.prototype.sizes?

  # WHAT A PERSON CALLS the tool a class named `name` is: the name less a closing "Tool", its humps and
  # its number apart, in lower case ("PencilTool": "pencil"; "FilledRectangleTool": "filled rectangle";
  # "Spray2Tool": "spray 2"). Read off the NAME, never off code: a cell's tooltip, its overflow row and
  # its menu's title say it.
  @wordsFor: (name) ->
    name.replace(/Tool$/, "").replace(/([a-z])([A-Z0-9])/g, "$1 $2").replace(/([0-9])([A-Z])/g, "$1 $2").toLowerCase()

  # THE NUMBER in that name ("Spray2Tool": 2), undefined where it carries none: what a cell of a tool made
  # from another types on its face (ToolVariantNumberWdgt)
  @numberIn: (name) ->
    digits = name.replace(/Tool$/, "").match /[0-9]+$/
    Number digits[0]  if digits?

  # THE NAMES OF THE TOOL CLASSES MADE HERE, in the order made: each class the source vault marks as made
  # here (SourceVault.isMadeHere; its names stand in insertion order) that is a tool (named)
  @namesMadeHere: ->
    (each for each in SourceVault.names() when SourceVault.isMadeHere(each) and PaintTool.named(each)?)

  # A NAME A TOOL MADE FROM the tool class `original` CAN TAKE: its name's stem (less "Tool" and a closing
  # number) with the first number from 2 that names nothing yet ("SprayTool": "Spray2Tool";
  # "Spray2Tool": "Spray3Tool"), asked as a new class's name is asked (SourceEditsRegistry.nameIsTaken)
  @aNameAToolMadeFromCanTake: (original) ->
    stem = original.name.replace(/Tool$/, "").replace /[0-9]+$/, ""
    n = 2
    n++  while SourceEditsRegistry.nameIsTaken stem + n + "Tool"
    stem + n + "Tool"

  #: initialization

  constructor: (@surface) ->

  #: the stroke

  # MY STROKE OPENS at the drawing pixel `point` (my surface's pressBegan, the drawing's step already
  # open), its random source seeded with `seed`: it starts at that pixel with no length run yet, its trail
  # that pixel alone, then my strokeBegan runs there, where I have one
  strokeOpensAt: (point, seed) ->
    @_previousPoint = point
    @_strokeStart = point
    @_strokeLength = 0
    @_strokeTrail = [{point, run: 0}]
    @_random = new SeededRandom seed
    @strokeBegan? point
    return

  # MY STROKE REACHES `point` (my surface's pressMoved): it joins my trail, my feedback goes, my
  # strokeMoved runs at its pixel, then my length takes in the step from my last point, and the pixel
  # becomes my last point. A run the pointer broke (strokeRunBreaks) starts again here, adding no length
  # across the gap.
  #   strokeMoved is told when the point CHANGES: a move mapping to my last point does nothing. The
  # pointer re-sends a pressed move at a standing position every cycle, so without this a stroke held
  # still would lay its segment again and again -- unseen in an opaque ink, a translucent one darkening
  # once per cycle. Paint is a function of the pointer's events, never of the clock: a tool held still
  # paints once.
  strokeReaches: (point) ->
    return if @_previousPoint?.equals point
    @_previousPoint ?= point
    step = @_previousPoint.distanceTo point
    @_strokeTrail.push {point, run: @_strokeLength + step}
    @surface.clearPreview()
    @strokeMoved? point
    @_strokeLength += step
    @_previousPoint = point
    return

  # MY STROKE'S RUN BREAKS (the pointer left my surface: its hoverExited): my next point is joined to none
  strokeRunBreaks: ->
    @_previousPoint = undefined
    return

  #: paint verbs

  # THE INK TO PAINT WITH: the one my nearest holder of the ink holds, else the person's
  # (_choiceToPaintWith), read at every use
  ink: ->
    @_choiceToPaintWith "ink"

  # THE PEN'S SIZE, in drawing pixels: my `sizes` table at the size step my nearest holder of
  # the step holds, else the person's (_choiceToPaintWith, from 1), and 1 for a tool with no table or a
  # step it has no size for
  penSize: ->
    @sizes?[@_choiceToPaintWith("sizeStep") - 1] ? 1

  # THE DRAWING'S PAPER (CanvasWdgt.paperColor of the canvas under my surface): what an eraser paints with
  paper: ->
    @surface.underlyingCanvasWdgt.paperColor()

  # MY STROKE'S LAST POINT (_previousPoint): the press's pixel during strokeBegan, the point before
  # this one during strokeMoved, the point itself where the run broke
  previousPoint: ->
    @_previousPoint

  # THE INK my nearest holder of the ink holds becomes `color` (a Color; undefined changes nothing)
  setInk: (color) ->
    return unless color?
    @_holderOf("ink").holdDrawingChoice "ink", color

  # THE TOOL my nearest holder of the tool held before this one (previousDrawingTool) is held again, if any
  armPreviousTool: ->
    holder = @_holderOf "tool"
    holder.holdDrawingChoice "tool", holder.previousDrawingTool  if holder.previousDrawingTool?

  # WHERE MY STROKE BEGAN: its press's drawing pixel (undefined before it opens)
  strokeStart: ->
    @_strokeStart

  # HOW FAR MY STROKE HAS RUN, in drawing pixels: the distances between its points so far, summed
  strokeLength: ->
    @_strokeLength

  # MY STROKE'S POINT `length` drawing pixels along its run from its start (strokeLength's measure), on
  # the line between the two points of its trail it falls between (_strokeTrail: during strokeMoved, the
  # point being painted is in it): the press's pixel at 0 or less, the last point past the run's end,
  # undefined before my stroke opens. A point between pixels is taken at its pixel by every painting
  # verb. Searched from the trail's end, where a tool asks. Each coordinate is multiplied by the way
  # gone BEFORE it is divided by the step's length, so along a row or a column, where the runs are
  # whole, the point is a whole pixel exactly, never a hair short of it (a fraction taken first, then
  # multiplied, can land at 2.9999...: the pixel before), whatever moves the device delivered.
  strokePointAt: (length) ->
    trail = @_strokeTrail
    return undefined unless trail?
    index = trail.length - 1
    return trail[index].point if trail[index].run < length
    index-- while index > 0 and trail[index - 1].run >= length
    return trail[index].point if index is 0
    before = trail[index - 1]
    after = trail[index]
    gone = length - before.run
    step = after.run - before.run
    new Point before.point.x + gone * (after.point.x - before.point.x) / step, before.point.y + gone * (after.point.y - before.point.y) / step

  # THE DRAWING'S SIZE, in drawing pixels (the drawingExtent of the canvas under my surface)
  drawingExtent: ->
    @surface.underlyingCanvasWdgt.drawingExtent()

  # THE NEXT NUMBER, in [0, 1), from my stroke's seeded source (_random), so the same strokes draw the same
  random: ->
    @_random ?= new SeededRandom @surface.underlyingCanvasWdgt.strokesBegun
    @_random.next()

  # THE COLOUR of the drawing pixel `at` in the painting (a Color; undefined off it), read with no step
  pixelAt: (at) ->
    @surface.underlyingCanvasWdgt.paintingColorAt at

  # THE DRAWING'S OWN CONTEXT, in drawing pixels, for what no verb says: the step keeps the whole drawing
  paintContext: ->
    @surface.underlyingCanvasWdgt.getContextForPainting()

  # A DOT of `ink`, `size` pixels across, centred on the drawing pixel `at`: a segment from the pixel to
  # itself, so a dot and a segment's every step are the same nib
  dot: (at, ink, size) ->
    @segment at, at, ink, size

  # DOTS of `ink`, one drawing pixel each, at the points `pixels` (each taken at its pixel, as every
  # painting verb takes a point), laid together: the drawing's funnel asked once, for the box they
  # span, and a pixel named more than once laid once, so a translucent ink lays one layer there. For a
  # tool that works out many single pixels at a time (the toothpaste's shine, whose discs overlap all
  # along a stroke), where a dot apiece asks the funnel again for every one. None given lays nothing.
  dots: (pixels, ink) ->
    return if pixels.length is 0
    left = top = Infinity
    right = bottom = -Infinity
    for each in pixels
      x = Math.floor each.x
      y = Math.floor each.y
      left = x if x < left
      right = x if x > right
      top = y if y < top
      bottom = y if y > bottom
    across = right - left + 1
    laid = new Uint8Array across * (bottom - top + 1)
    context = @surface.underlyingCanvasWdgt.getContextForPainting new Rectangle left, top, right + 1, bottom + 1
    context.fillStyle = ink.toString()
    for each in pixels
      x = Math.floor each.x
      y = Math.floor each.y
      index = (y - top) * across + x - left
      continue if laid[index]
      laid[index] = 1
      context.fillRect x, y, 1, 1
    return

  # A LINE of `ink` from the drawing pixel `from` to `to`, both ends included, with no gap however far
  # apart they are: the integer line between them (Bresenham's), one pixel per step, the nib
  # (_nibRows) stamped at every step. Size 1 is that line itself; a larger size is a round nib `size`
  # pixels across, so a stroke of size 6 covers the rows from 3 above its line to 2 below it. Every
  # pixel is WHOLE, laid by integer fillRect on the canvas's painting context in drawing pixels
  # (getContextForPainting, the funnel, told the rectangle the line covers: _nibBoxOver), so every
  # backend lays the same pixels. Points are taken at their pixel (floored) and the size at its nearest
  # whole pixel, 1 at least (_wholeSize). The line itself is laid by _laySegment, which a preview shares.
  segment: (from, to, ink, size) ->
    @_laySegment @surface.underlyingCanvasWdgt.getContextForPainting(@_nibBoxOver [from, to], @_wholeSize size), from, to, ink, size

  # `density` DOTS of `ink`, each one drawing pixel, at whole offsets inside the disc of `radius` around `at`
  # (offsets drawn from random, each one outside the disc drawn again; a puff takes at most four tries for
  # each of its dots, 4 x density in all, so a puff whose tries run out lays fewer)
  sprayAt: (at, ink, radius, density) ->
    radius = Math.max 0, Math.round radius
    x = Math.floor at.x
    y = Math.floor at.y
    context = @surface.underlyingCanvasWdgt.getContextForPainting new Rectangle x - radius, y - radius, x + radius + 1, y + radius + 1
    context.fillStyle = ink.toString()
    across = 2 * radius + 1
    laid = 0
    for [0...4 * density]
      break if laid >= density
      offsetX = Math.floor(@random() * across) - radius
      offsetY = Math.floor(@random() * across) - radius
      continue if offsetX * offsetX + offsetY * offsetY > radius * radius
      context.fillRect x + offsetX, y + offsetY, 1, 1
      laid++
    return

  # FILL with `ink` the region joined to the drawing pixel `at` whose colour is within `tolerance` of its own
  fillAt: (at, ink, tolerance = 64) ->
    @surface.underlyingCanvasWdgt.fillFrom at, ink, tolerance

  # A SHAPE of `ink` from `from` to `to`, both included: a line, or a rectangle / ellipse / roundedRectangle
  # in their box, filled, or a ring `size` thick inside it (_shapeRuns)
  shape: (kind, from, to, ink, size, filled) ->
    return @segment from, to, ink, size  if kind is "line"
    box = @_nibBoxOver [from, to], 1
    runs = @_shapeRuns kind, box, size, filled
    @_layRuns @surface.underlyingCanvasWdgt.getContextForPainting(box), runs, box, ink

  # A POLYGON of `ink` through `points`: its closed outline of segments `size` across, or its inside, filled
  polygon: (points, ink, size, filled) ->
    return if points.length is 0
    damage = @_nibBoxOver points, (if filled then 1 else @_wholeSize size)
    @_layPolygon @surface.underlyingCanvasWdgt.getContextForPainting(damage), points, ink, size, filled

  # A STAMP of `widget`'s picture, no shadow, its top left at drawing pixel `at`: one step, or part of the step open there
  stamp: (widget, at) ->
    @surface.underlyingCanvasWdgt.stampPictureOf widget, at, noShadow: true

  # A PENDING TEXT at the drawing pixel `at`, in the ink and at the pen's size as they stand now, typed in at once
  # (my surface holds it: CanvasGlassTopWdgt.openPendingText)
  openPendingText: (at) ->
    @surface.openPendingText at, @penSize(), @ink()

  # THE OUTLINE OF THE NIB `size` pixels across, centred on the drawing pixel `at`, shown on my surface's raster
  # in the preview role (Theme.paintPreviewOutline): the nib's pixels that touch a pixel outside it,
  # side by side or above and below (the whole nib, for a nib 2 pixels across or less). It replaces the
  # outline shown before it; the drawing under my surface is never touched.
  previewDot: (at, size) ->
    x = Math.floor at.x
    y = Math.floor at.y
    rows = @_nibRows @_wholeSize size
    @surface.showPreview (context) =>
      context.fillStyle = WorldWdgt.theme.paintPreviewOutline.toString()
      for [row, first, last], index in rows
        above = rows[index - 1]
        below = rows[index + 1]
        for column in [first..last]
          onTheEdge = column is first or column is last or !above? or !below? or
            column < above[1] or column > above[2] or column < below[1] or column > below[2]
          context.fillRect x + column, y + row, 1, 1  if onTheEdge
      return

  # THE SHAPE `shape` would paint, shown on my surface's raster instead of the drawing, replacing what showed before
  previewShape: (kind, from, to, ink, size, filled) ->
    @surface.showPreview (context) =>
      return @_laySegment context, from, to, ink, size  if kind is "line"
      box = @_nibBoxOver [from, to], 1
      @_layRuns context, @_shapeRuns(kind, box, size, filled), box, ink

  # THE POLYGON `polygon` would paint, shown on my surface's raster instead of the drawing, replacing what showed before
  previewPolygon: (points, ink, size, filled) ->
    @surface.showPreview (context) =>
      @_layPolygon context, points, ink, size, filled

  # MY FEEDBACK GOES, if any shows: my surface's raster cleared (CanvasGlassTopWdgt.clearPreview), the raster
  # being the surface's
  clearPreview: ->
    @surface.clearPreview()

  #: my holders

  # WHO HOLDS `piece` OF MY SURFACE'S DRAWING CHOICES (User.DRAWING_CHOICE_FIELDS): the nearest window
  # whose content my surface stands in and that wears a toolbar choosing that piece, else the person --
  # the one climb every asker of a drawing's holder makes (ToolbarWdgt.holderOfDrawingPieceFor), a pen
  # size cell's among them, so a cell and a stroke never disagree on the tool in hand
  _holderOf: (piece) ->
    ToolbarWdgt.holderOfDrawingPieceFor @surface, piece

  # WHAT I PAINT WITH of `piece` -- the ink, the pen's size step: my nearest holder's choice of it
  # (_holderOf), else, that holder holding none, the person's, which always answers: the person is the
  # holder every climb ends at, and always holds both (User.DRAWING_PIECES_ALWAYS_HELD, which their
  # write keeps when handed none). A window wearing a cell of a piece may hold none of it -- its toolbar's
  # arrival gave it the person's (ToolbarWdgt.noteDockedOn), but a cell put into a band already docked
  # brings nothing -- and a stroke there still paints. Never the tool: a holder holding no tool is an
  # empty hand, which makes no tool of mine (CanvasGlassTopWdgt._toolClassInReach).
  _choiceToPaintWith: (piece) ->
    @_holderOf(piece).heldDrawingChoice(piece) ? world.user.heldDrawingChoice piece

  #: drawing

  # A SIZE as a painter takes it: at its nearest whole pixel, 1 at least
  _wholeSize: (size) ->
    Math.max 1, Math.round size

  # THE BOX a nib `size` pixels across covers, stamped at each of `points` (at their pixels, floored): a
  # Rectangle of drawing pixels from the nib's top left at the least point to its bottom right at the
  # greatest. At size 1 it is the box of the points' pixels, both ends included.
  _nibBoxOver: (points, size) ->
    half = Math.floor size / 2
    left = top = Infinity
    right = bottom = -Infinity
    for each in points
      left = Math.min left, Math.floor each.x
      top = Math.min top, Math.floor each.y
      right = Math.max right, Math.floor each.x
      bottom = Math.max bottom, Math.floor each.y
    new Rectangle left - half, top - half, right - half + size, bottom - half + size

  # LAY THE LINE of `ink` from the drawing pixel `from` to `to` on `context` (the funnel's, or my surface's
  # raster's, each framed in drawing pixels), both ends included: the integer line between them (Bresenham's), one
  # pixel per step, the nib (_nibRows) of the whole size (_wholeSize) stamped at every step
  _laySegment: (context, from, to, ink, size) ->
    x = Math.floor from.x
    y = Math.floor from.y
    endX = Math.floor to.x
    endY = Math.floor to.y
    rows = @_nibRows @_wholeSize size
    context.fillStyle = ink.toString()
    stepX = if x < endX then 1 else -1
    stepY = if y < endY then 1 else -1
    spanX = Math.abs endX - x
    spanY = -Math.abs endY - y
    error = spanX + spanY
    loop
      for [row, first, last] in rows
        context.fillRect x + first, y + row, last - first + 1, 1
      break if x is endX and y is endY
      twice = 2 * error
      if twice >= spanY
        error += spanY
        x += stepX
      if twice <= spanX
        error += spanX
        y += stepY
    return

  # LAY `runs` of `ink` on `context` (the funnel's, or my surface's raster's): each [row, first, last], counted
  # from the top left of `box`, one whole-pixel fillRect
  _layRuns: (context, runs, box, ink) ->
    context.fillStyle = ink.toString()
    for [row, first, last] in runs
      context.fillRect box.left() + first, box.top() + row, last - first + 1, 1
    return

  # LAY THE POLYGON through `points` on `context` (the funnel's, or my surface's raster's): filled, its
  # inside (_polygonRuns) in the box of its corners; else its closed outline, a segment from each corner to
  # the next and from the last back to the first (one point: a dot)
  _layPolygon: (context, points, ink, size, filled) ->
    return if points.length is 0
    if filled
      box = @_nibBoxOver points, 1
      @_layRuns context, @_polygonRuns(points, box), box, ink
    else
      for each, index in points
        @_laySegment context, each, points[(index + 1) % points.length], ink, size
    return

  # THE NIB `size` pixels across, as its rows from top to bottom, each [row, first, last]: the row's
  # offset from the pixel it is centred on and the first and last columns it covers there. It is the
  # ellipse inscribed in a box `size` by `size` (_ellipseSpans), centred on the pixel: the circle
  # `size` across around the nib's centre (the centre of the middle pixel for an odd size, the corner
  # where the middle four meet for an even one), so a size covers exactly `size` rows and columns,
  # those of size 6 from 3 before its pixel to 2 after, and size 1 is the pixel alone.
  _nibRows: (size) ->
    half = Math.floor size / 2
    ([row - half, first - half, last - half] for [row, first, last] in @_filledRuns @_ellipseSpans size, size)

  # THE RUNS of the shape `kind` ("rectangle" | "ellipse" | "roundedRectangle") in `box`, counted from
  # its top left: filled, every row of the shape; else its RING `size` thick (_ringRuns). Any other kind
  # throws, before anything is painted.
  _shapeRuns: (kind, box, size, filled) ->
    spans = switch kind
      when "rectangle" then ([0, box.width() - 1] for row in [0...box.height()])
      when "ellipse" then @_ellipseSpans box.width(), box.height()
      when "roundedRectangle" then @_roundedRectangleSpans box.width(), box.height()
      else throw new Error "no shape is called " + kind
    if filled then @_filledRuns spans else @_ringRuns spans, @_wholeSize size

  # THE ROWS of a shape, `spans` (each row's [first, last], undefined where the row is empty), as runs
  # [row, first, last]
  _filledRuns: (spans) ->
    ([row, span[0], span[1]] for span, row in spans when span?)

  # THE RING `size` thick of the shape whose rows are `spans`: the shape less its HOLE, the pixels every
  # pixel within `size` of which is in the shape (its erosion by `size`, _holeSpan), so the ring is
  # closed wherever the shape bends and holds a fill. A rectangle's ring is its bands `size` thick; a
  # shape no more than twice `size` across has no hole. At most two runs a row.
  _ringRuns: (spans, size) ->
    runs = []
    for span, row in spans when span?
      hole = @_holeSpan spans, row, size
      if hole?
        runs.push [row, span[0], hole[0] - 1], [row, hole[1] + 1, span[1]]
      else
        runs.push [row, span[0], span[1]]
    runs

  # ROW `row` OF THE HOLE of the shape whose rows are `spans`, eroded by `size`, as [first, last], or
  # undefined where it has none: each row within `size` above and below, shrunk at both ends by how far
  # the disc of radius `size` reaches across at that height (_reachAcross), all of them met
  _holeSpan: (spans, row, size) ->
    first = -Infinity
    last = Infinity
    for down in [-size..size]
      there = spans[row + down]
      return undefined unless there?
      reach = @_reachAcross size, down
      first = Math.max first, there[0] + reach
      last = Math.min last, there[1] - reach
    [first, last]  if first <= last

  # HOW FAR THE DISC of radius `radius` reaches across at `down` rows from its centre, in whole pixels:
  # the greatest whole number whose square, with down's, is no more than radius's
  _reachAcross: (radius, down) ->
    room = radius * radius - down * down
    reach = Math.floor Math.sqrt room
    reach-- while reach * reach > room
    reach++ while (reach + 1) * (reach + 1) <= room
    reach

  # THE ELLIPSE INSCRIBED in a box `width` by `height` (whole pixels), as its rows (each [first, last],
  # undefined where the row is empty): a pixel is in when the centre of its square lies strictly inside
  # (_inEllipse). Each row is symmetric about the box's middle and found from the row before it, so the
  # whole ellipse costs a walk around its edge.
  _ellipseSpans: (width, height) ->
    middle = Math.floor (width - 1) / 2
    last = middle
    for row in [0...height]
      last++ while last < width - 1 and @_inEllipse width, height, last + 1, row
      last-- while last >= middle and !@_inEllipse width, height, last, row
      if last >= middle then [width - 1 - last, last] else undefined

  # IS THE PIXEL at `column`, `row` of a box `width` by `height` in its inscribed ellipse: does its
  # square's centre lie strictly inside? Measured at twice the coordinates, in whole numbers, so every
  # backend reads the same ellipse.
  _inEllipse: (width, height, column, row) ->
    across = (2 * column + 1 - width) * height
    down = (2 * row + 1 - height) * width
    across * across + down * down < width * width * height * height

  # THE ROUNDED RECTANGLE filling a box `width` by `height` (whole pixels), as its rows: the box with its
  # corners rounded at a radius of 8 drawing pixels, or half the box's shorter side where that is less; a
  # pixel is in when the centre of its square lies strictly inside, measured at twice the coordinates (so
  # the radius, doubled, is a whole number) in whole numbers
  _roundedRectangleSpans: (width, height) ->
    corner = Math.min 16, width, height
    for row in [0...height]
      first = 0
      first++ while first < width and !@_inRoundedRectangle width, height, corner, first, row
      if first < width then [first, width - 1 - first] else undefined

  # IS THE PIXEL at `column`, `row` of a box `width` by `height` in its rounded rectangle whose corners'
  # radius, doubled, is `corner`: is its square's centre (doubled) nearer than the radius to the box
  # shrunk by the radius on every side?
  _inRoundedRectangle: (width, height, corner, column, row) ->
    across = Math.max 0, corner - (2 * column + 1), 2 * column + 1 - (2 * width - corner)
    down = Math.max 0, corner - (2 * row + 1), 2 * row + 1 - (2 * height - corner)
    across * across + down * down < corner * corner

  # THE INSIDE OF THE POLYGON through `points`, as runs counted from the top left of `box` (the box of
  # its corners): on each row, the pixels whose centres lie between a crossing of its edges and the next
  # (_rowCrossings, even-odd), a crossing at a pixel's centre taking that pixel and none at its end
  _polygonRuns: (points, box) ->
    corners = (new Point Math.floor(each.x), Math.floor(each.y) for each in points)
    runs = []
    for row in [0...box.height()]
      crossings = @_rowCrossings corners, box.top() + row
      for pair in [0...crossings.length - 1] by 2
        first = Math.ceil(crossings[pair]) - box.left()
        last = Math.ceil(crossings[pair + 1]) - 1 - box.left()
        runs.push [row, first, last]  if last >= first
    runs

  # WHERE THE EDGES of the closed polygon through `corners` (whole drawing pixels) cross the row `y`
  # through its pixels' centres, in order along the row: an edge takes the rows from its upper corner
  # to the one just above its lower corner, so two edges meeting at a corner cross a row there once and
  # a level edge crosses none
  _rowCrossings: (corners, y) ->
    crossings = []
    for from, index in corners
      to = corners[(index + 1) % corners.length]
      [upper, lower] = if from.y <= to.y then [from, to] else [to, from]
      continue unless upper.y <= y < lower.y
      crossings.push upper.x + (y - upper.y) * (lower.x - upper.x) / (lower.y - upper.y)
    crossings.sort (a, b) -> a - b
