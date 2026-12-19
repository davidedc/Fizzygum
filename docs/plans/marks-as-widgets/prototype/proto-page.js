// MARKS AS WIDGETS -- the in-page PROTOTYPE (2026-12-19). No source change: this file is injected into a
// booted page (after the `authoring` part is in) and installs
//   1. ProtoMarkWdgt, a CoffeeScript class made by the meta-system as a test's own class is: a stroke kept
//      as a widget. It holds the stroke (tool class name, points, ink, pen size, seed) and lays it, by
//      the tool's own hooks and paint verbs, on its own raster (what it shows) or on a context it is handed
//      (a drawing's painting, when it lands there). In the prototype the tool is reached through an ADAPTER (a
//      PaintTool instance handed stand-ins for its surface); the plan's shape merges the two classes.
//   2. the hand's stroke host: wrappers round ActivePointerWdgt's press, move and release, so a primary
//      press with a tool in reach of a surface that takes marks makes a mark on that surface, pressed
//      moves feed it wherever the pointer goes, and the release closes it.
//   3. the surface rule (Proto.surfaceFor) and a census of what it answers across a scene.
// Everything is under window.Proto. Proto.enabled switches the host off (the page behaves as built).
(function () {
  'use strict';
  const P = (x, y) => new Point(x, y);
  const madeClass = (source) => classNamed((new Class(source, false, true)).name);

  const MARK_SOURCE = `
# PROTOTYPE (marks as widgets): a stroke kept as a widget
class ProtoMarkWdgt extends CanvasWdgt

  toolName: undefined
  inkColor: undefined
  penSizeAsMade: 1
  seed: 0
  points: undefined
  closedAt: undefined
  madeGridExtent: undefined
  grid: undefined
  paperSource: undefined
  # a mark not begun, made for its tool's hovered alone: the surface a press would make it on
  surfaceInReach: undefined
  # the drawing my stroke lays straight into, as it goes (I stand in no tree then): the variant of the plan's D15
  layStraightInto: undefined
  thicknessFollowsBox: true
  strokeIsOpen: false
  hitSlack: 0
  _tool: undefined
  _damageBox: undefined
  _previewShown: false
  _replaying: false
  # the rows each fill of my stroke took of its surface's picture, in order, and how many a re-lay has laid again
  _floodsTaken: undefined
  _floodsLaidAgain: 0
  # on a surface whose grid is not the device's (a drawing shown scaled): my raster is at the GRID and I show
  # it stretched over my box, as that drawing shows its painting
  showsGridRasterStretched: false
  _gridRaster: undefined
  _gridRasterContext: undefined
  _frontIsStale: false
  # the grid pixels my grid raster holds, counted from my surface's top left (a box that grows: _growGridRasterToHold)
  _gridBox: undefined
  # MY SHEET GROWS WITH MY STROKE (Proto.sheetGrows): while my stroke is open my box is what I have laid so far
  # (outward to whole chunks, never past my surface), not my surface's box. _growthSurfaceBox: my surface's box
  # as my stroke opened; _sheetOrigin: my top left counted from my surface's, plane units.
  _growthSurfaceBox: undefined
  _sheetOrigin: undefined
  _sheetHasBox: false

  constructor: ->
    super()
    @defaultRejectDrags = false

  colloquialName: -> "mark"

  # I lay no paper and draw no border: my raster holds my stroke and nothing else
  _surfaceFill: -> undefined
  _surfaceStroke: -> undefined
  paperColor: -> undefined

  # THE PAPER A TOOL OF MINE READS (the eraser's, the toothpaste's shine): the surface's I stand on, read as I lay
  paperForMyTool: ->
    source = @paperSource ? @parent
    return Color.WHITE unless source?
    source.paperColor?() ? source.color ? source._viewModeSurfaceFill?() ? source._surfaceFill?() ? Color.WHITE

  # where I take the pointer: where I am painted, or within hitSlack plane units of it
  catchesPointerAt: (aPoint) ->
    return false unless @boundsContainPoint aPoint
    return true if BackBuffer.isPaintedAt @, aPoint
    slack = @hitSlack
    return false if slack <= 0
    for dy in [-slack..slack]
      for dx in [-slack..slack]
        probe = new Point aPoint.x + dx, aPoint.y + dy
        return true if @boundsContainPoint(probe) and BackBuffer.isPaintedAt @, probe
    false

  # MY RASTER: made at my extent; a stroke I hold closed is laid on it again whenever it is remade
  _createRefreshOrGetBackBuffer: ->
    physical = @extent().scaleBy ceilPixelRatio
    unless @backBuffer? and @backBuffer.canvas.width is physical.x and @backBuffer.canvas.height is physical.y
      canvas = HTMLCanvasElement.createOfPhysicalDimensions physical
      context = canvas.getContext "2d"
      @backBuffer = new BackBuffer canvas, context
      if @showsGridRasterStretched
        @_frontIsStale = true
      else
        @_layMyStrokeOnMyRaster()  if @points? and !@strokeIsOpen and @madeGridExtent?
    if @showsGridRasterStretched and @_frontIsStale and @_gridRaster?
      @_frontIsStale = false
      context = @backBuffer.canvasContext
      context.setTransform 1, 0, 0, 1, 0, 0
      context.clearRect 0, 0, @backBuffer.canvas.width, @backBuffer.canvas.height
      if @_gridBox?
        # a grid pixel g lies at the plane unit g / grid counted from my surface's top left; my box starts at
        # _sheetOrigin there: the raster lands at a fraction of a unit inside my box, and is cut by my box
        origin = @_sheetOrigin
        context.setTransform 1 / @grid.x, 0, 0, 1 / @grid.y, (@_gridBox.left() / @grid.x - origin.x) * ceilPixelRatio, (@_gridBox.top() / @grid.y - origin.y) * ceilPixelRatio
      else
        context.scale @backBuffer.canvas.width / @_gridRaster.width, @backBuffer.canvas.height / @_gridRaster.height
      context.drawImage @_gridRaster, 0, 0
      context.setTransform 1, 0, 0, 1, 0, 0
      @backBuffer.noteRasterChanged()
    @backBuffer

  # my raster's context framed in GRID pixels (my grid: grid pixels per plane unit)
  _myRasterContext: ->
    if @showsGridRasterStretched and @_gridBox?
      @_gridRasterContext.setTransform ceilPixelRatio, 0, 0, ceilPixelRatio, -@_gridBox.left() * ceilPixelRatio, -@_gridBox.top() * ceilPixelRatio
      @_frontIsStale = true
      return @_gridRasterContext
    if @showsGridRasterStretched
      unless @_gridRaster?
        gridExtent = new Point Math.round(@width() * @grid.x), Math.round(@height() * @grid.y)
        @_gridRaster = HTMLCanvasElement.createOfPhysicalDimensions gridExtent.scaleBy ceilPixelRatio
        @_gridRasterContext = @_gridRaster.getContext "2d"
      @_gridRasterContext.setTransform ceilPixelRatio, 0, 0, ceilPixelRatio, 0, 0
      @_frontIsStale = true
      return @_gridRasterContext
    context = @_createRefreshOrGetBackBuffer().canvasContext
    origin = @_sheetOrigin
    context.setTransform ceilPixelRatio / @grid.x, 0, 0, ceilPixelRatio / @grid.y, -(origin?.x ? 0) * ceilPixelRatio, -(origin?.y ? 0) * ceilPixelRatio
    context

  _clearMyRaster: ->
    if @showsGridRasterStretched
      return unless @_gridRaster?
      @_gridRasterContext.setTransform 1, 0, 0, 1, 0, 0
      @_gridRasterContext.clearRect 0, 0, @_gridRaster.width, @_gridRaster.height
      @_frontIsStale = true
      return
    return unless @backBuffer?
    context = @backBuffer.canvasContext
    context.setTransform 1, 0, 0, 1, 0, 0
    context.clearRect 0, 0, @backBuffer.canvas.width, @backBuffer.canvas.height

  # the pen's size where my box is k times its made size
  sizeAt: (k) ->
    return @penSizeAsMade unless @thicknessFollowsBox
    Math.max 1, Math.round @penSizeAsMade * Math.min k.x, k.y

  # A TOOL OF MY CLASS laying through contextFor (a function of the damage box, in grid pixels), at pen size
  toolLayingThrough: (contextFor, size) ->
    mark = @
    canvasStandIn =
      getContextForPainting: (damage) -> contextFor damage
      paperColor: -> mark.paperForMyTool()
      drawingExtent: ->
        return mark.madeGridExtent if mark.madeGridExtent?
        box = mark._growthSurfaceBox ? mark.bounds
        new Point box.width() * mark.grid.x, box.height() * mark.grid.y
      strokesBegun: mark.seed
      paintingColorAt: (at) -> mark._drawingIStandOn()?.paintingColorAt at
      fillFrom: (at, ink, tolerance) -> mark.fillThrough contextFor, at, ink, tolerance
      stampPictureOf: -> undefined
    surfaceStandIn =
      underlyingCanvasWdgt: canvasStandIn
      clearPreview: -> mark.clearToolPreview()
      showPreview: (paint) -> mark.showToolPreview paint
      openPendingText: -> undefined
    tool = new (PaintTool.named @toolName) surfaceStandIn
    tool.ink = -> mark.inkColor
    tool.penSize = -> size
    tool

  # the drawing my stroke was begun on, where my surface is one
  _drawingIStandOn: ->
    source = @paperSource ? @parent
    source  if source instanceof StretchableCanvasWdgt

  # A FILL through contextFor, on a drawing: the rows a flood from the grid point at takes of the painting, by the
  # drawing's own flood, REMEMBERED, so that laying my stroke again lays the same rows whatever the painting
  # holds by then; laid in the painting's own pixels (the frame of grid pixels divided by the pixel ratio)
  fillThrough: (contextFor, at, ink, tolerance) ->
    drawing = @_drawingIStandOn()
    return unless drawing?
    if @_replaying
      spans = @_floodsTaken?[@_floodsLaidAgain++]
    else
      drawing._makePaintingBuffersIfMissing()
      seed = drawing._paintingPixelOf at
      spans = if seed? then drawing._floodedSpans(drawing._wholePainting(), seed, tolerance) else []
      (@_floodsTaken ?= []).push spans
    return unless spans? and spans.length > 0
    context = contextFor drawing._drawingPixelsCovering spans
    context.save()
    context.scale 1 / ceilPixelRatio, 1 / ceilPixelRatio
    context.fillStyle = ink.toString()
    context.fillRect first, row, last - first + 1, 1  for [row, first, last] in spans
    context.restore()
    return

  # a tool's feedback, while my stroke is open: it replaces what my raster showed (a shape's preview)
  showToolPreview: (paint) ->
    return if @_replaying
    return Proto.declareFeedback (@surfaceInReach ? @parent), paint  if Proto.feedbackAsWidget
    @_clearMyRaster()
    paint @_myRasterContext()
    @_previewShown = true
    @backBuffer?.noteRasterChanged()
    @_changed()

  clearToolPreview: ->
    return if @_replaying
    return Proto.undeclareFeedback()  if Proto.feedbackAsWidget
    return unless @_previewShown
    @_previewShown = false
    @_clearMyRaster()
    @backBuffer?.noteRasterChanged()
    @_changed()

  # the context my open stroke lays on: my raster, the damage kept (what I crop to as it closes)
  _openStrokeContext: (damage) ->
    @_damageBox = @_damageBox?.merge(damage) ? damage  if damage?
    @_growSheetToHold damage  if @_growthSurfaceBox?
    context = @_myRasterContext()
    @backBuffer?.noteRasterChanged()
    @_changed()
    context

  # MY BOX COMES TO HOLD damage (grid pixels counted from my surface's top left; none said: my whole
  # surface) before a verb lays there: my raster is remade at the larger box, what I laid so far copied across
  _growSheetToHold: (damage) ->
    return @_growGridRasterToHold damage  if @showsGridRasterStretched
    surfaceBox = @_growthSurfaceBox
    chunk = Proto.sheetChunk
    if damage?
      left = Math.max 0, Math.floor damage.left() / @grid.x
      top = Math.max 0, Math.floor damage.top() / @grid.y
      right = Math.min surfaceBox.width(), Math.ceil damage.right() / @grid.x
      bottom = Math.min surfaceBox.height(), Math.ceil damage.bottom() / @grid.y
    else
      [left, top, right, bottom] = [0, 0, surfaceBox.width(), surfaceBox.height()]
    return unless right > left and bottom > top
    origin = @_sheetOrigin
    if @_sheetHasBox
      return if left >= origin.x and top >= origin.y and right <= origin.x + @width() and bottom <= origin.y + @height()
      left = Math.min left, origin.x
      top = Math.min top, origin.y
      right = Math.max right, origin.x + @width()
      bottom = Math.max bottom, origin.y + @height()
    left = Math.max 0, chunk * Math.floor left / chunk
    top = Math.max 0, chunk * Math.floor top / chunk
    right = Math.min surfaceBox.width(), chunk * Math.ceil right / chunk
    bottom = Math.min surfaceBox.height(), chunk * Math.ceil bottom / chunk
    canvas = HTMLCanvasElement.createOfPhysicalDimensions new Point (right - left) * ceilPixelRatio, (bottom - top) * ceilPixelRatio
    context = canvas.getContext "2d"
    if @_sheetHasBox and @backBuffer?
      context.drawImage @backBuffer.canvas, (origin.x - left) * ceilPixelRatio, (origin.y - top) * ceilPixelRatio
    @backBuffer = new BackBuffer canvas, context
    @_sheetOrigin = new Point left, top
    @_sheetHasBox = true
    Proto.sheetGrowths++
    @setBounds new Rectangle surfaceBox.left() + left, surfaceBox.top() + top, surfaceBox.left() + right, surfaceBox.top() + bottom
    return

  # the same, where my raster is at my surface's GRID: the raster grows by whole chunks of grid pixels, and my
  # box is the whole plane units that hold it (cut at my surface's box)
  _growGridRasterToHold: (damage) ->
    surfaceBox = @_growthSurfaceBox
    chunk = Proto.sheetChunk
    gridWidth = Math.round surfaceBox.width() * @grid.x
    gridHeight = Math.round surfaceBox.height() * @grid.y
    if damage?
      left = Math.max 0, Math.floor damage.left()
      top = Math.max 0, Math.floor damage.top()
      right = Math.min gridWidth, Math.ceil damage.right()
      bottom = Math.min gridHeight, Math.ceil damage.bottom()
    else
      [left, top, right, bottom] = [0, 0, gridWidth, gridHeight]
    return unless right > left and bottom > top
    held = @_gridBox
    if held?
      return if left >= held.left() and top >= held.top() and right <= held.right() and bottom <= held.bottom()
      left = Math.min left, held.left()
      top = Math.min top, held.top()
      right = Math.max right, held.right()
      bottom = Math.max bottom, held.bottom()
    left = Math.max 0, chunk * Math.floor left / chunk
    top = Math.max 0, chunk * Math.floor top / chunk
    right = Math.min gridWidth, chunk * Math.ceil right / chunk
    bottom = Math.min gridHeight, chunk * Math.ceil bottom / chunk
    canvas = HTMLCanvasElement.createOfPhysicalDimensions new Point (right - left) * ceilPixelRatio, (bottom - top) * ceilPixelRatio
    context = canvas.getContext "2d"
    context.drawImage @_gridRaster, (held.left() - left) * ceilPixelRatio, (held.top() - top) * ceilPixelRatio  if held?
    @_gridRaster = canvas
    @_gridRasterContext = context
    @_gridBox = new Rectangle left, top, right, bottom
    planeLeft = Math.max 0, Math.floor left / @grid.x
    planeTop = Math.max 0, Math.floor top / @grid.y
    planeRight = Math.min surfaceBox.width(), Math.ceil right / @grid.x
    planeBottom = Math.min surfaceBox.height(), Math.ceil bottom / @grid.y
    @_sheetOrigin = new Point planeLeft, planeTop
    @_sheetHasBox = true
    @_frontIsStale = true
    Proto.sheetGrowths++
    @setBounds new Rectangle surfaceBox.left() + planeLeft, surfaceBox.top() + planeTop, surfaceBox.left() + planeRight, surfaceBox.top() + planeBottom
    return

  #: the stroke

  strokeOpensAt: (gridPoint, seed) ->
    @seed = seed
    @points = [gridPoint]
    @closedAt = gridPoint
    @strokeIsOpen = true
    if @layStraightInto?
      canvas = @layStraightInto
      @_tool = @toolLayingThrough ((damage) -> canvas.getContextForPainting damage), @penSizeAsMade
      # the tool lays on, and reads, the drawing itself: its funnel, its paper, its extent, its flood
      @_tool.surface.underlyingCanvasWdgt = canvas
    else
      @_tool = @toolLayingThrough ((damage) => @_openStrokeContext damage), @penSizeAsMade
    @_tool.strokeOpensAt gridPoint, seed
    return

  strokeReaches: (gridPoint) ->
    return unless @strokeIsOpen
    return if @points[@points.length - 1].equals gridPoint
    @points.push gridPoint
    @closedAt = gridPoint
    @_tool.strokeReaches gridPoint
    return

  strokeClosesAt: (gridPoint) ->
    return unless @strokeIsOpen
    @closedAt = gridPoint
    @clearToolPreview()
    try
      @_tool.strokeEnded? gridPoint
    finally
      @_tool = undefined
      @strokeIsOpen = false
    return

  # LAY MY WHOLE STROKE through contextFor, my box k times its made size: the tool's hooks over my points,
  # each point carried from my made box to the box as it is (corners to corners, the pen's margin kept)
  layOn: (contextFor, k) ->
    size = @sizeAt k
    tool = @toolLayingThrough contextFor, size
    carry = @_carrierOfPoints k, size
    @_replaying = true
    @_floodsLaidAgain = 0
    try
      tool.strokeOpensAt carry(@points[0]), @seed
      tool.strokeReaches carry(each)  for each in @points[1..]
      tool.strokeEnded? carry(@closedAt)
    finally
      @_replaying = false
    return

  # the function carrying a made point to where it lies with my box k times its made size
  _carrierOfPoints: (k, size) ->
    return ((p) -> p)  if k.x is 1 and k.y is 1
    all = @points.concat [@closedAt]
    left = Math.min (p.x for p in all)...
    right = Math.max (p.x for p in all)...
    top = Math.min (p.y for p in all)...
    bottom = Math.max (p.y for p in all)...
    made = @madeGridExtent
    margin = size / @penSizeAsMade
    nowWidth = Math.round made.x * k.x
    nowHeight = Math.round made.y * k.y
    nowLeft = Math.round left * margin
    nowTop = Math.round top * margin
    nowRight = Math.max nowLeft, nowWidth - 1 - Math.round (made.x - 1 - right) * margin
    nowBottom = Math.max nowTop, nowHeight - 1 - Math.round (made.y - 1 - bottom) * margin
    (p) ->
      x = if right is left then nowLeft else nowLeft + Math.round (p.x - left) * (nowRight - nowLeft) / (right - left)
      y = if bottom is top then nowTop else nowTop + Math.round (p.y - top) * (nowBottom - nowTop) / (bottom - top)
      new Point x, y

  _layMyStrokeOnMyRaster: ->
    @_clearMyRaster()
    k = new Point @width() * @grid.x / @madeGridExtent.x, @height() * @grid.y / @madeGridExtent.y
    @layOn (=> @_myRasterContext()), k
    @backBuffer.noteRasterChanged()

  # MY STROKE IS CLOSED AND I STAY: I am cut to what I laid (whole plane units), my points counted from my new
  # top left, my made box kept. Answers the rectangle, in my plane, I am cut to; undefined where I laid nothing.
  cutToWhatILaid: ->
    box = @_damageBox
    return undefined unless box?
    # my top left counted from my surface's (a sheet that grew stands inside its surface's box)
    origin = @_sheetOrigin ? new Point 0, 0
    left = Math.max origin.x, Math.floor box.left() / @grid.x
    top = Math.max origin.y, Math.floor box.top() / @grid.y
    right = Math.min origin.x + @width(), Math.ceil box.right() / @grid.x
    bottom = Math.min origin.y + @height(), Math.ceil box.bottom() / @grid.y
    return undefined unless right > left and bottom > top
    physical = new Point (right - left) * ceilPixelRatio, (bottom - top) * ceilPixelRatio
    canvas = HTMLCanvasElement.createOfPhysicalDimensions physical
    context = canvas.getContext "2d"
    context.drawImage @backBuffer.canvas, -(left - origin.x) * ceilPixelRatio, -(top - origin.y) * ceilPixelRatio
    surfaceLeft = @left() - origin.x
    surfaceTop = @top() - origin.y
    @_sheetOrigin = undefined
    @_growthSurfaceBox = undefined
    shift = new Point left * @grid.x, top * @grid.y
    @points = (each.subtract shift for each in @points)
    @closedAt = @closedAt.subtract shift
    @madeGridExtent = new Point (right - left) * @grid.x, (bottom - top) * @grid.y
    @_cutRaster = new BackBuffer canvas, context
    @_damageBox = undefined
    new Rectangle surfaceLeft + left, surfaceTop + top, surfaceLeft + right, surfaceTop + bottom

  # my cut raster becomes my raster (after my bounds are the cut's)
  takeCutRaster: ->
    return unless @_cutRaster?
    @backBuffer = @_cutRaster
    @_cutRaster = undefined
    @backBuffer.noteRasterChanged()
    @_changed()
`;

  const FILL_SOURCE = `
# PROTOTYPE (marks as widgets): a fill kept as a widget -- the rows a flood took of its surface's picture,
# and its ink
class ProtoFillWdgt extends CanvasWdgt

  inkColor: undefined
  # rows [row, first, last] in the pixels I was made at, counted from my top left
  spans: undefined
  madePhysicalExtent: undefined

  constructor: ->
    super()
    @defaultRejectDrags = false

  colloquialName: -> "fill"
  _surfaceFill: -> undefined
  _surfaceStroke: -> undefined
  paperColor: -> undefined

  _createRefreshOrGetBackBuffer: ->
    physical = @extent().scaleBy ceilPixelRatio
    if @backBuffer? and @backBuffer.canvas.width is physical.x and @backBuffer.canvas.height is physical.y
      return @backBuffer
    canvas = HTMLCanvasElement.createOfPhysicalDimensions physical
    context = canvas.getContext "2d"
    @backBuffer = new BackBuffer canvas, context
    if @spans?
      kx = physical.x / @madePhysicalExtent.x
      ky = physical.y / @madePhysicalExtent.y
      context.fillStyle = @inkColor.toString()
      for [row, first, last] in @spans
        top = Math.round row * ky
        bottom = Math.round (row + 1) * ky
        left = Math.round first * kx
        right = Math.round (last + 1) * kx
        context.fillRect left, top, right - left, bottom - top  if right > left and bottom > top
    @backBuffer
`;

  const FEEDBACK_SOURCE = `
# PROTOTYPE (marks as widgets): a tool's feedback -- the outline of where it would land, the shape it would
# paint -- shown by a small widget on the surface, there only while feedback shows: the hand's, never saved,
# copied or hit (an ephemeral overlay), cut to the box the feedback lays
class ProtoFeedbackWdgt extends CanvasWdgt

  _ephemeralOverlay: true

  constructor: ->
    super()

  colloquialName: -> "tool feedback"
  _surfaceFill: -> undefined
  _surfaceStroke: -> undefined
  paperColor: -> undefined
`;

  const Proto = window.Proto = {
    enabled: true,
    // off a drawing, a mark's grid: 'device' (a grid pixel is a device pixel) or 'logical' (a plane unit)
    gridOffADrawing: 'device',
    thicknessFollowsBox: true,
    // on a drawing, a mark's raster is at the drawing's grid and shown stretched as the painting is
    rasterAtGridOnADrawing: true,
    // off a drawing: the sheet's box is what the stroke has laid so far (grown a chunk at a time), not the surface's
    sheetGrows: false,
    // how a drawing takes a mark finished on it: 'pixels' (the mark's raster is at the drawing's grid, shown
    // stretched as the painting is, and taken pixel for pixel), 'stamp' (the drawing's stamp verb takes the
    // mark's picture, resampled where the drawing shows scaled), 'relay' (the mark lays its stroke again, into
    // the painting), 'picture' (the stamp at the drawing's own size, the re-lay on a scaled drawing)
    landBy: 'relay',
    // on a drawing the fill goes through the mark too (see strokeHostAt)
    fillThroughTheMark: false,
    sheetChunk: 64,
    sheetGrowths: 0,
    // a tool's feedback (the nib's outline under a resting pointer, a shape's preview) is shown by a small
    // ephemeral widget on the surface, declared at event time and reconciled once a cycle before paint,
    // instead of on the glass's raster (a drawing) or the mark's (a stroke off the glass)
    feedbackAsWidget: false,
    // on a drawing, the mark lays straight into the painting as its stroke goes (no sheet, no replay at the release)
    straightOnDrawings: false,
    feedbackDeclared: undefined,
    feedbackShown: undefined,
    feedback: undefined,
    feedbackReconciles: 0,
    hitSlack: 3,
    strokesBegunOffDrawings: 0,
    current: undefined,
    log: [],
    cycleTimes: undefined,
  };

  Proto.install = function () {
    Proto.MarkWdgt = madeClass(MARK_SOURCE);
    Proto.FillWdgt = madeClass(FILL_SOURCE);
    Proto.FeedbackWdgt = madeClass(FEEDBACK_SOURCE);
    // the glass's feedback goes to the feedback widget too, with the glass's own timing
    // a drawing lays every child over itself at its layout (its glass): a mark whose box grows with its stroke
    // keeps its own box (the plan rewrites that layout: no child lies over a drawing once the glass is gone)
    const C = StretchableCanvasWdgt.prototype, laidOver = C.childrenNotHandlesNorCarets;
    C.childrenNotHandlesNorCarets = function () { return laidOver.call(this).filter((c) => !(c instanceof Proto.MarkWdgt && c._growthSurfaceBox)); };
    const G = CanvasGlassTopWdgt.prototype;
    const glassShow = G.showPreview, glassClear = G.clearPreview;
    G.showPreview = function (paint) { if (!Proto.feedbackAsWidget) return glassShow.call(this, paint); Proto.declareFeedback(this.underlyingCanvasWdgt, paint); };
    G.clearPreview = function () { glassClear.call(this); if (Proto.feedbackAsWidget) Proto.undeclareFeedback(); };   // the glass's own raster is wiped too: an outline it showed before the option came on must not stay under the feedback widget
    // reconciled where the drag affordances are: once a cycle, before paint
    const W = WorldWdgt.prototype;
    const affordances = W.addDragAffordanceWidgets;
    W.addDragAffordanceWidgets = function () { const r = affordances.call(this); Proto.reconcileFeedback(); return r; };
    const H = ActivePointerWdgt.prototype;
    const original = Proto.original = {
      down: H.processPointerDown, move: H.processPointerMove, up: H.processPointerUp, cancel: H.processPointerCancel,
      dispatch: H._dispatchEventsFollowingMouseMove, meansMouseDrag: H.strokeMeansMouseDrag,
    };

    H.processPointerDown = function (e) {
      if (!Proto.enabled) return original.down.call(this, e);
      const primary = !(e.button === 2 || e.ctrlKey);
      if (primary && !this.isThisPointerFloatDraggingSomething()) {
        this._takePointerTypeOf(e);
        // the press's own position head, as the original's
        if (e.worldX != null) {
          const at = this.position();
          if (this._pointerIsAbsent || e.worldX !== at.x || e.worldY !== at.y) { this._pointerIsAbsent = false; this.processPointerMove(e); }
        }
        const pressed = this.topWdgtUnderPointer();
        const host = Proto.strokeHostAt(pressed);
        if (host) {
          this._cancelPressOf(() => true);
          this._forgetPressAndHoldRecognition();
          this._pointerIsAbsent = false;
          world.destroyToolTips();
          this.wdgtToGrab = undefined;
          this.textToSelectIn = undefined;
          this.mouseDownPosition = this.position();
          this.destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem(pressed);
          this.stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere(pressed);
          this.cleanupMenuWdgts(pressed, { alsoKillFreshMenus: true });
          this.mouseButton = 'left';
          this.mouseDownWdgt = undefined;
          this.pressOriginPoint = this.position();
          this.pressOriginEventTime = WorldWdgt.timeOfEventBeingProcessed;
          this._pressArmedForMouseSemantics = true;
          host.surface.bringToForeground();
          if (host.kind === 'fill') { Proto.lastFill = Proto.fillAt(host.surface, host.surface.screenPointToMyPlane(this.position()), choice(host.surface, 'ink')); Proto.swallowRelease = true; return; }
          Proto.begin(this, host);
          return;
        }
      }
      return original.down.call(this, e);
    };

    H.strokeMeansMouseDrag = function () { return Proto._withholdPressedMoves ? false : original.meansMouseDrag.call(this); };
    H._dispatchEventsFollowingMouseMove = function (over, atDrainedEvent) {
      // while a mark's stroke is open, no widget is handed a pressed move: the stroke is the hand's
      Proto._withholdPressedMoves = !!Proto.current;
      try { return original.dispatch.call(this, over, atDrainedEvent); } finally { Proto._withholdPressedMoves = false; if (Proto.enabled && Proto.feedbackAsWidget) Proto.hover(this); }
    };

    H.processPointerMove = function (e) {
      const result = original.move.call(this, e);
      if (Proto.current) Proto.reach(this);
      return result;
    };

    H.processPointerUp = function (e) {
      if (Proto.swallowRelease) { Proto.swallowRelease = false; this.mouseButton = undefined; return; }
      if (!Proto.current) return original.up.call(this, e);
      if (e.worldX != null) {
        const at = this.position();
        if (e.worldX !== at.x || e.worldY !== at.y) this.processPointerMove(e);
      }
      world.destroyToolTips();
      world.freshlyCreatedPopUps.clear();
      Proto.close(this);
      this.mouseButton = undefined;
      this._dissolveHoverStateOfTouchStroke();
    };

    H.processPointerCancel = function (e) {
      if (!Proto.current) return original.cancel.call(this, e);
      const { mark, surface, straight } = Proto.current;
      Proto.current = undefined;
      if (straight) surface.cancelStep();
      mark.fullDestroy();
      this.mouseButton = undefined;
    };
  };

  // ---- a tool's feedback ---------------------------------------------------------------------------------

  // device pixels per grid pixel of `surface`, spelled as the glass spells it for a drawing
  Proto.deviceScaleOf = function (surface) {
    if (surface instanceof StretchableCanvasWdgt) {
      const grid = surface.drawingExtent();
      return P(ceilPixelRatio * surface.width() / grid.x, ceilPixelRatio * surface.height() / grid.y);
    }
    const g = Proto.gridOf(surface);
    return P(ceilPixelRatio / g.x, ceilPixelRatio / g.y);
  };
  // FEEDBACK IS DECLARED at event time: `paint` lays it, in grid pixels of `surface`, on a context it is handed
  Proto.declareFeedback = function (surface, paint) { Proto.feedbackDeclared = surface ? { surface, paint } : undefined; };
  Proto.undeclareFeedback = function () { Proto.feedbackDeclared = undefined; };
  // ...AND RECONCILED once a cycle, before paint: a widget on the surface, cut to the box the feedback lays
  // (outward to whole plane units), there only while a declaration stands
  Proto.reconcileFeedback = function () {
    const declared = Proto.feedbackDeclared;
    const gone = () => { if (Proto.feedback) { Proto.feedback.fullDestroy(); Proto.feedback = undefined; } Proto.feedbackShown = undefined; };
    if (!declared || declared.surface.isOrphan()) return gone();
    if (declared === Proto.feedbackShown) return;
    const { surface, paint } = declared;
    // the box it lays, in grid pixels: asked of the paint itself, on a context that only measures
    let left = Infinity, top = Infinity, right = -Infinity, bottom = -Infinity;
    paint({ fillStyle: '', fillRect(x, y, w, h) { left = Math.min(left, x); top = Math.min(top, y); right = Math.max(right, x + w); bottom = Math.max(bottom, y + h); } });
    if (!(right > left && bottom > top)) return gone();
    const scale = Proto.deviceScaleOf(surface);
    const r = ceilPixelRatio;
    const pl = Math.floor(left * scale.x / r), pt = Math.floor(top * scale.y / r), pr = Math.ceil(right * scale.x / r), pb = Math.ceil(bottom * scale.y / r);
    const box = new Rectangle(surface.left() + pl, surface.top() + pt, surface.left() + pr, surface.top() + pb);
    let widget = Proto.feedback;
    if (widget && widget.parent !== surface) { widget.fullDestroy(); widget = undefined; }
    if (!widget) { widget = Proto.feedback = new Proto.FeedbackWdgt(); surface.add(widget); }
    widget._applyMoveTo(box.origin);
    widget._applyGrantedBounds(box);
    const buffer = widget._createRefreshOrGetBackBuffer();
    const context = buffer.canvasContext;
    context.setTransform(1, 0, 0, 1, 0, 0);
    context.clearRect(0, 0, buffer.canvas.width, buffer.canvas.height);
    context.setTransform(scale.x, 0, 0, scale.y, -pl * r, -pt * r);
    paint(context);
    context.setTransform(1, 0, 0, 1, 0, 0);
    buffer.noteRasterChanged();
    widget._changed();
    Proto.feedbackShown = declared;
    Proto.feedbackReconciles++;
  };
  // THE HAND'S HOVER, off a drawing (on one, the glass still asks its tool in the prototype): where a hover
  // move is sent, the tool in reach of the surface under the pointer shows where it would land
  Proto.hover = function (hand) {
    if (Proto.current) return;
    const onADrawing = (d) => d && d.surface instanceof StretchableCanvasWdgt;
    const top = hand.topWdgtUnderPointer();
    const blocked = hand.mouseButton != null || hand._pointerIsAbsent || hand.isThisPointerDraggingSomething();
    const host = blocked ? undefined : Proto.strokeHostAt(top);
    if (!host || host.isDrawing || host.kind === 'fill') { if (Proto.feedbackDeclared && !onADrawing(Proto.feedbackDeclared)) Proto.undeclareFeedback(); return; }
    if (hand.mouseDownPosition && hand.mouseDownPosition.equals(hand.position())) return;
    if (!host.toolClass.prototype.hovered) { Proto.undeclareFeedback(); return; }
    const mark = new Proto.MarkWdgt();
    mark.toolName = host.toolName;
    mark.inkColor = choice(host.surface, 'ink');
    mark.grid = Proto.gridOf(host.surface);
    mark.paperSource = host.surface;
    mark.surfaceInReach = host.surface;
    const sizes = host.toolClass.prototype.sizes;
    const size = (sizes && sizes[choice(host.surface, 'sizeStep') - 1]) || 1;
    mark.toolLayingThrough(() => { throw new Error('a hover lays no paint'); }, size).hovered(Proto.gridPointUnderHand(hand, host.surface, mark.grid));
  };

  // ---- the surface rule ----------------------------------------------------------------------------------

  // DOES `widget` TAKE MARKS: does it leave a child where it is put, and is it being edited?
  Proto.takesMarks = function (widget) {
    if (widget === world) return true;
    if (widget instanceof StretchableCanvasWdgt || widget instanceof StretchablePanelWdgt) return !widget.sitsInViewModeContent();
    if (widget.constructor === PanelWdgt) return !widget.sitsInViewModeContent();
    return false;
  };
  // WHY A PRESS ON `pressed` MAKES NO MARK, or the surface it makes one on: climbing from the pressed widget,
  // chrome keeps its press (the editor-chrome answer, asked by ancestry), the first widget that takes marks
  // is the surface, and a window's edge ends a tool's reach
  Proto.verdictFor = function (pressed) {
    let each = pressed;
    while (each) {
      if (each.excludedFromEditorFocusTracking && each.excludedFromEditorFocusTracking()) return { why: 'chrome: ' + each.constructor.name };
      if (Proto.takesMarks(each)) return { surface: each };
      if (each.isFrame && each.isFrame()) return { why: 'window: ' + each.constructor.name };
      if (each.isMenu && each.isMenu()) return { why: 'menu: ' + each.constructor.name };
      each = each.parent;
    }
    return { why: 'no surface' };
  };
  Proto.surfaceFor = (pressed) => Proto.verdictFor(pressed).surface;

  Proto.strokeHostAt = function (pressed) {
    const surface = Proto.surfaceFor(pressed);
    if (!surface) return undefined;
    const toolName = ToolbarWdgt.holderOfDrawingPieceFor(surface, 'tool').heldDrawingChoice('tool');
    const toolClass = PaintTool.named(toolName);
    if (!toolClass) return undefined;
    const isDrawing = surface instanceof StretchableCanvasWdgt;
    // on a drawing the three tools that make no stroke mark stay with the drawing's glass in the prototype;
    // off a drawing the fill is prototyped (a press: a fill widget), the text and the picker are not
    if (toolName === 'FillTool' && !isDrawing) return { surface, toolName, toolClass, isDrawing, kind: 'fill' };
    // Proto.fillThroughTheMark: on a drawing too the fill is a mark's (its rows laid on the mark, taken as paint
    // at the release); it needs the growing box and the re-lay
    if (toolName === 'FillTool' && isDrawing && Proto.fillThroughTheMark && Proto.sheetGrows) return { surface, toolName, toolClass, isDrawing };
    if (['TextTool', 'FillTool', 'ColorPickerTool'].includes(toolName)) return undefined;
    return { surface, toolName, toolClass, isDrawing };
  };

  // the surface's grid: grid pixels per plane unit
  Proto.gridOf = function (surface) {
    if (surface instanceof StretchableCanvasWdgt) {
      const grid = surface.drawingExtent();
      return P(grid.x / surface.width(), grid.y / surface.height());
    }
    return Proto.gridOffADrawing === 'device' ? P(ceilPixelRatio, ceilPixelRatio) : P(1, 1);
  };
  // the grid pixel of the surface under the hand
  Proto.gridPointUnderHand = function (hand, surface, grid) {
    const at = surface.screenPointToMyPlane(hand.position());
    if (surface instanceof StretchableCanvasWdgt) return surface.drawingPointAt(at);
    return P(Math.floor((at.x - surface.left()) * grid.x), Math.floor((at.y - surface.top()) * grid.y));
  };
  const choice = (surface, piece) => {
    const held = ToolbarWdgt.holderOfDrawingPieceFor(surface, piece).heldDrawingChoice(piece);
    return held != null ? held : world.user.heldDrawingChoice(piece);
  };

  Proto.begin = function (hand, host) {
    const { surface, toolName, toolClass, isDrawing } = host;
    const mark = new Proto.MarkWdgt();
    mark.toolName = toolName;
    mark.inkColor = choice(surface, 'ink');
    const sizes = toolClass.prototype.sizes;
    mark.penSizeAsMade = (sizes && sizes[choice(surface, 'sizeStep') - 1]) || 1;
    mark.grid = Proto.gridOf(surface);
    mark.paperSource = surface;
    mark.thicknessFollowsBox = Proto.thicknessFollowsBox;
    mark.hitSlack = Proto.hitSlack;
    // with a box that grows, a mark over a drawing shows as a mark does everywhere: its own raster in its box
    // 'pixels': where the drawing shows at its own size its pixels are the screen's, and the mark's raster is what
    // it shows, as on every other surface; only on a drawing shown scaled is the raster apart, at the grid
    const shownScaled = isDrawing && !surface.extent().equals(surface.drawingExtent());
    mark.showsGridRasterStretched = isDrawing && Proto.rasterAtGridOnADrawing && (!Proto.sheetGrows || (Proto.landBy === 'pixels' && shownScaled));
    // public-call-sanctioned in a prototype: the sheet over the surface
    // the sheet over the surface: placed while it stands nowhere, then added (a drawing stretches its
    // children over itself from then on; any other surface is told the place again, so it keeps its record)
    if (isDrawing && Proto.straightOnDrawings) {
      // the glass's own order: a pending stamp is laid as a step of its own, the stroke's step opens, the seed is taken
      const glass = surface.paintSurface && surface.paintSurface();
      if (glass && glass.pendingStamp) glass._layPendingStamp();
      surface.beginStep();
      mark.layStraightInto = surface;
      mark.surfaceInReach = surface;
      Proto.current = { mark, surface, isDrawing, grid: mark.grid, straight: true };
      mark.strokeOpensAt(Proto.gridPointUnderHand(hand, surface, mark.grid), surface.nextStrokeSeed());
      return;
    }
    if (Proto.sheetGrows) {
      // the sheet starts as one unit under the pointer and grows to hold what each verb is about to lay
      const at = surface.screenPointToMyPlane(hand.position());
      const start = new Rectangle(Math.floor(at.x), Math.floor(at.y), Math.floor(at.x) + 1, Math.floor(at.y) + 1);
      mark._growthSurfaceBox = surface.bounds;
      mark._sheetOrigin = P(start.left() - surface.left(), start.top() - surface.top());
      mark._sheetHasBox = false;
      mark.setBounds(start);
      surface.add(mark);
      mark.setBounds(start);
    } else {
      mark.setBounds(surface.bounds);
      surface.add(mark);
      if (!isDrawing) mark.setBounds(surface.bounds);
    }
    const seed = isDrawing ? surface.nextStrokeSeed() : ++Proto.strokesBegunOffDrawings;
    Proto.current = { mark, surface, isDrawing, grid: mark.grid };
    mark.strokeOpensAt(Proto.gridPointUnderHand(hand, surface, mark.grid), seed);
  };

  Proto.reach = function (hand) {
    const { mark, surface, grid } = Proto.current;
    mark.strokeReaches(Proto.gridPointUnderHand(hand, surface, grid));
  };

  Proto.close = function (hand) {
    const { mark, surface, isDrawing, grid, straight } = Proto.current;
    Proto.current = undefined;
    if (straight) {
      try { mark.strokeClosesAt(Proto.gridPointUnderHand(hand, surface, grid)); } finally { surface.endStep(); mark.fullDestroy(); }
      Proto.lastMark = undefined;
      return;
    }
    mark.strokeClosesAt(Proto.gridPointUnderHand(hand, surface, grid));
    if (isDrawing) Proto.land(surface, mark);
    else Proto.keep(mark);
    Proto.lastMark = isDrawing ? undefined : mark;
  };

  // A MARK LANDS ON A DRAWING: it lays its stroke on the painting, in drawing pixels, as one step, and goes
  Proto.land = function (canvas, mark) {
    // 'stamp' (the plan's D17): the mark's picture, by the drawing's stamp verb, on every drawing. 'relay': the
    // stroke laid again into the painting on every drawing (rejected). 'picture': the stamp where the drawing
    // shows at its own size, the stroke laid again where it shows scaled (rejected)
    if (Proto.landBy === 'pixels') {
      // the mark's raster is at the drawing's pixels: the drawing lays it where it stands, pixel for pixel, as
      // one step holding the box the stroke laid
      // (at the drawing's own size a plane unit is a grid pixel: the raster the mark shows IS at the grid)
      const laid = mark._damageBox;
      const raster = mark._gridBox ? mark._gridRaster : (mark._sheetHasBox && mark.backBuffer && mark.backBuffer.canvas);
      const origin = mark._gridBox ? P(mark._gridBox.left(), mark._gridBox.top()) : mark._sheetOrigin;
      if (laid && raster && origin) {
        canvas.beginStep();
        try {
          const context = canvas.getContextForPainting(laid);
          context.save();
          context.scale(1 / ceilPixelRatio, 1 / ceilPixelRatio);
          context.drawImage(raster, origin.x * ceilPixelRatio, origin.y * ceilPixelRatio);
          context.restore();
        } finally { canvas.endStep(); }
      }
      mark.fullDestroy();
      return;
    }
    const pixelsAreTheDrawings = canvas.extent().equals(canvas.drawingExtent());
    if (Proto.landBy === 'stamp' || (Proto.landBy === 'picture' && pixelsAreTheDrawings)) {
      // the drawing's own stamp verb takes the mark's picture (the verb a dropped widget goes through), no shadow
      const cut = mark.cutToWhatILaid();
      if (cut) { mark.setBounds(cut); mark.takeCutRaster(); canvas.stampPictureOf(mark, canvas.drawingPointAt(mark.position())); }
      mark.fullDestroy();
      return;
    }
    canvas.beginStep();
    try { mark.layOn((damage) => canvas.getContextForPainting(damage), P(1, 1)); } finally { canvas.endStep(); }
    mark.fullDestroy();
  };

  // A MARK STAYS: cut to what it laid
  Proto.keep = function (mark) {
    const cut = mark.cutToWhatILaid();
    if (!cut) { mark.fullDestroy(); return; }
    mark.setBounds(cut);
    mark.takeCutRaster();
  };

  // A STROKE BY A CALL on any surface: the stroke a press at the first plane point, moves through the rest and
  // a release at the last would lay with `toolName` (plane points of the surface)
  Proto.strokeThrough = function (surface, toolName, planePoints, opts) {
    opts = opts || {};
    const toolClass = PaintTool.named(toolName);
    const isDrawing = surface instanceof StretchableCanvasWdgt;
    const fakeHand = { at: planePoints[0], position() { return surface.localPointToScreen ? surface.localPointToScreen(this.at) : this.at; } };
    const holderInk = choice(surface, 'ink');
    Proto.begin(fakeHand, { surface, toolName, toolClass, isDrawing });
    const mark = Proto.current.mark;
    if (opts.ink) mark.inkColor = opts.ink; else mark.inkColor = holderInk;
    for (const each of planePoints.slice(1)) { fakeHand.at = each; Proto.reach(fakeHand); }
    fakeHand.at = planePoints[planePoints.length - 1];
    Proto.close(fakeHand);
    return isDrawing ? undefined : mark;
  };

  // A FILL ON A SURFACE THAT IS NO DRAWING: the surface's own picture is read once, flooded from the pixel
  // under planePoint by the drawing's own flood (its rows of pixels), and the rows kept as a widget of the ink,
  // cut to their box, on the surface. Answers { widget, ms: { picture, flood, lay }, spans }.
  Proto.fillAt = function (surface, planePoint, ink, tolerance) {
    const t0 = performance.now();
    const box = surface.bounds;
    const picture = surface.fullImage({ bounds: box, noShadow: true });
    const pixels = picture.getContext('2d').getImageData(0, 0, picture.width, picture.height);
    const t1 = performance.now();
    const seed = P(Math.floor((planePoint.x - box.left()) * ceilPixelRatio), Math.floor((planePoint.y - box.top()) * ceilPixelRatio));
    if (seed.x < 0 || seed.y < 0 || seed.x >= pixels.width || seed.y >= pixels.height) return undefined;
    const flooder = StretchableCanvasWdgt.prototype;
    const spans = flooder._floodedSpans.call(flooder, pixels, seed, tolerance == null ? 64 : tolerance);
    const t2 = performance.now();
    if (spans.length === 0) return undefined;
    let left = Infinity, top = Infinity, right = 0, bottom = 0;
    for (const [row, first, last] of spans) { left = Math.min(left, first); right = Math.max(right, last + 1); top = Math.min(top, row); bottom = Math.max(bottom, row + 1); }
    // the box, outward to whole plane units
    const r = ceilPixelRatio;
    const pl = Math.floor(left / r), pt = Math.floor(top / r), pr = Math.ceil(right / r), pb = Math.ceil(bottom / r);
    const fill = new Proto.FillWdgt();
    fill.inkColor = ink;
    fill.spans = spans.map(([row, first, last]) => [row - pt * r, first - pl * r, last - pl * r]);
    fill.madePhysicalExtent = P((pr - pl) * r, (pb - pt) * r);
    const cut = new Rectangle(box.left() + pl, box.top() + pt, box.left() + pr, box.top() + pb);
    fill.setBounds(cut);
    surface.add(fill);
    fill.setBounds(cut);
    const t3 = performance.now();
    return { widget: fill, spans: spans.length, ms: { picture: +(t1 - t0).toFixed(1), flood: +(t2 - t1).toFixed(1), lay: +(t3 - t2).toFixed(1) }, box: cut.toString() };
  };

  // ---- the census ----------------------------------------------------------------------------------------
  // What would a primary press with a tool in hand do at each point of a grid over the screen: the pressed
  // widget's class, the classes up to its window or the world, and the rule's verdict
  Proto.census = function (step) {
    const rows = new Map();
    const extent = world.extent();
    for (let y = 4; y < extent.y; y += step) {
      for (let x = 4; x < extent.x; x += step) {
        const pressed = world.hand.topWdgtUnderPointer(P(x, y));
        const names = [];
        let each = pressed;
        while (each && names.length < 7) { names.push(each.constructor.name); if (each.isFrame && each.isFrame() && each !== world) break; each = each.parent; }
        const verdict = Proto.verdictFor(pressed);
        const key = names.join(' < ') + '  =>  ' + (verdict.surface ? 'MARK on ' + verdict.surface.constructor.name : 'no mark (' + verdict.why + ')');
        const row = rows.get(key) || { count: 0, at: [x, y] };
        row.count++;
        rows.set(key, row);
      }
    }
    return Array.from(rows, ([key, row]) => ({ key, count: row.count, at: row.at })).sort((a, b) => b.count - a.count);
  };

  // every member a PaintTool has that the widget class a mark would be already answers
  Proto.nameClashes = function () {
    const clashes = [];
    for (const name of Object.getOwnPropertyNames(PaintTool.prototype)) {
      if (name === 'constructor') continue;
      if (name in CanvasWdgt.prototype) clashes.push(name + (name in Widget.prototype ? ' (Widget)' : ' (below Widget)'));
    }
    return clashes;
  };
})();
