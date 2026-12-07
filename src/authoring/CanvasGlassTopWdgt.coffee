# THE PAINT SURFACE ("the glass"): the transparent canvas over a drawing's canvas
# (@underlyingCanvasWdgt). A tool lays its paint on the canvas under me, in the drawing's own pixels,
# and shows its feedback -- the outline of where it would land, the shape it would paint -- on my own
# raster, which holds nothing else.
#
# I TAKE MY TOOL UP WHEN I AM USED. A tool is the person's DrawingTool for a key (DrawingTool.of: made
# from DrawingTool's stock recipes for a stock key, from the person's own variant for its key), whose
# members I carry as INSTANCE members of mine while I carry it, each compiled on me from its source. A
# press and a move that lays no paint each ask, at that very event, which tool I should carry: none while my
# drawing sits in view-mode content, else the one my nearest holder of the tool holds (_holderOf: the
# nearest window whose content I stand in and that wears a toolbar choosing that piece, else the
# person). Nothing pushes a tool onto me and nothing has to tell me when the answer changes, so no
# change of hand, of window, of docking, of nesting, of mode or of the person's own tools can leave me
# carrying a stale one. The ink and the pen's size step are read the same way, each from its own
# piece's nearest holder, at every use (ink, penSize) -- the person's where that holder holds none
# (_choiceToPaintWith).
#
# A STROKE IS A PRESS. My six pointer handlers are the stroke's whole life, and each maps its point
# ONCE, through the canvas's drawingPointAt, to a drawing pixel before any tool code sees it. A tool's
# members are HOOKS I call, each one a tool may leave out: strokeBegan at the press that opens a
# stroke, strokeMoved at each pressed move over me while it is open, strokeEnded at its release,
# hovered at a move that lays no paint. A stroke is one STEP of the canvas's (beginStep at its press,
# endStep at its release), so a press that is cancelled puts the drawing back as the step found it,
# its pixels and what a first paint sets (cancelStep), and calls no hook. A hook paints only through
# my paint verbs, below: the one vocabulary every tool speaks, in whole drawing pixels.

class CanvasGlassTopWdgt extends CanvasWdgt

  underlyingCanvasWdgt: undefined
  defaultRejectDrags: true

  # THE CODE MY TOOL MEMBERS CAME FROM: the member code (DrawingToolBase.memberCode, a JSON text of
  # member name -> source) of the tool I last took up, undefined while I carry none. My take-up
  # compares it with the code of the tool I should carry now, and takes the next tool up on a change.
  # A plain saved field: after a load or a copy it still names what my restored members came from, so
  # the first use after either compares truly.
  _takenUpToolCode: undefined
  # THE MEMBERS I PUT ON ME at that take-up, by name, in its order: the members of that code I took up
  # and made (_takeUpToolInReach), and the names my next change removes, so what I remove is exactly
  # what I put on me. A plain saved field, as the code beside it.
  _takenUpMemberNames: undefined

  # IS A STROKE OPEN ON ME: from the press that opens it (pressBegan) until that press ends or is
  # cancelled. A moment of one gesture, which neither a copy nor a save carries.
  _strokeOpen: false
  # THE STROKE'S LAST POINT, a drawing pixel (what previousPoint answers a tool that joins its points),
  # or undefined where the run is broken: the pointer left me mid-stroke (hoverExited), and the next
  # pressed move over me starts the run again at its own point, so no join crosses the drawing where
  # the pointer never went. A moment of one gesture, as the flag above.
  _previousPoint: undefined
  # DOES FEEDBACK SHOW ON MY RASTER (_showPreview)? A fact of my raster, so it goes where my raster
  # goes: a copy keeps both (the Duplicator copies a raster's pixels), a save keeps neither (my raster
  # is a render cache, Widget's backBuffer, so a restored glass starts clear).
  _previewShown: false
  # WHERE THE STROKE BEGAN: the press's drawing pixel (what strokeStart answers a tool that draws from
  # it, a shape), undefined while no stroke is open. A moment of one gesture, as the flag above.
  _strokeStart: undefined
  # HOW FAR THE STROKE HAS RUN, in drawing pixels (what strokeLength answers): the distances between its
  # successive points, each added once its pressed move is done with, 0 at the press and again once the
  # stroke ends. A run the pointer broke by leaving me (hoverExited) adds nothing across the gap. A
  # moment of one gesture, as the flag above.
  _strokeLength: 0
  # THE STROKE'S TRAIL (what strokePointAt answers from): each point the stroke has passed through, with
  # the length run when it got there ({point, run}), from the press's pixel at 0, the point a pressed
  # move paints at put in before its strokeMoved runs; undefined while no stroke is open. A run the
  # pointer broke (hoverExited) adds a point at the same length, so the trail jumps the gap at once. A
  # moment of one gesture, as the flag above.
  _strokeTrail: undefined
  # THE STROKE'S RANDOM SOURCE (a SeededRandom: what random draws from), made at each press and seeded
  # with the drawing's count of strokes (StretchableCanvasWdgt.nextStrokeSeed), so the same strokes on
  # the same drawing paint the same pixels. It stays after its stroke ends, until the next press; asked
  # for before any press, it is made seeded with the count as it stands, which it does not count on.
  # Neither a copy nor a save carries it: a copied or loaded glass makes its own.
  _random: undefined
  # MY PENDING STAMP: the widget I hold over my drawing until it is COMMITTED -- its picture stamped into
  # the drawing as one step, then destroyed (the next press on me off it, pressBegan) -- or CANCELLED
  # (Esc while it is typed in, cancel): a text the text tool opens (openPendingText). My child, never the
  # canvas's (the canvas stretches its children over the drawing); undefined while I hold none, and
  # cleared in one place, as it leaves me (_reactToChildRemoved). A field naming a child is part of my
  # structure, so a copy names its own copy of the child and a save keeps it, as the child itself is kept.
  pendingStamp: undefined
  @serializationTransients: ["_strokeOpen", "_previousPoint", "_previewShown", "_strokeStart", "_strokeLength", "_strokeTrail", "_random"]
  @copyTransients: ["_strokeOpen", "_previousPoint", "_strokeStart", "_strokeLength", "_strokeTrail", "_random"]

  #: initialization

  constructor: ->
    super
    # the overlay canvas is usually attached to a Canvas
    # which unfortunately is a Panel (it shouldn't, it should
    # just clip at its bounds as a ClippingWdgt TODO ). So, usually
    # things inside a Panel can be dragged-out of it, so we have
    # to avoid that here
    @isLockingToPanels = true

  #: printing

  # what a person calls me: the surface a drawing is painted on
  colloquialName: -> "paint surface"

  #: hit testing

  # I clear myself to FULLY TRANSPARENT, so my CanvasAppearance's per-pixel answer (which I would
  # otherwise take, as every CanvasWdgt does) is "the pointer is never on me" — and hover would stop
  # registering the moment the paint surface is clean. My whole box takes the pointer instead:
  # that is what makes me the glass over the canvas. ⚠ It belongs HERE and not in whichever
  # client builds me (ImageWdgt today) — set from outside, a second client, or one dropped line,
  # silently gets a dead paint surface.
  catchesPointerAt: (aPoint) ->
    @boundsContainPoint aPoint

  #: colour roles

  # I lay no paper: my raster starts clear, so the canvas under me shows through me (CanvasWdgt
  # lays its role's paper when it holds no colour of its own; as glass, I answer none).
  _surfaceFill: ->
    undefined

  # my border, the panel's (PanelWdgt._surfaceStroke), while the canvas under me keeps its own
  # (StretchableCanvasWdgt.keepsItsBorder): we lie on one box, so we draw one edge or none
  _surfaceStroke: ->
    return undefined unless @underlyingCanvasWdgt?.keepsItsBorder?() ? true
    super

  #: event handling

  # WHILE A TOOL IS IN MY REACH a drag that starts on me is that tool's stroke, which is what I am for,
  # and nothing competes for it. The hand asks this of a press's ancestry
  # (ActivePointerWdgt._touchPressArmsAtOnce) to know whether a FINGER must press and hold before its
  # drag means what a mouse drag means: on a drawing with a tool in reach it never does. With none (view
  # mode, an empty holder) I own no drag, and a finger's drag on me scrolls the pane around my drawing.
  ownsDragsStartingOnMe: ->
    @_toolInReach()?

  # A PRIMARY PRESS ON ME (Widget.pressBegan says what a receiver answers). While a tool is in my reach
  # I take the press as the start of its stroke and KEEP it, as a piece of layout chrome owning its
  # drag does (LayoutChromeWdgt.pressBegan): I raise what I stand in, as every press does, and the
  # press goes no further, so a pane around my drawing that scrolls by a plain drag never takes the
  # stroke for a drag-scroll and scrolls under it. The stroke opens here: my feedback goes, my pending
  # stamp, if I hold one, is committed (_commitPendingStamp: stamped as a step of its own, before the
  # stroke's step opens, so an undo takes the stroke back first and the stamp after it), I take up the
  # tool in my reach (a finger has no hover, so a press must), the canvas opens a step, the stroke
  # starts at the press's pixel with no length run yet, its trail that pixel alone and a random source
  # of its own (_random, seeded with the drawing's next stroke number), and the tool's strokeBegan runs
  # at that pixel. A take-up
  # that throws does so before the stroke or its step opens (a commit before it has opened and closed
  # its own step, and stands), and I stay in the press's audience, so its ending finds no stroke; a
  # strokeBegan that throws does so with the stroke and its step open, so its pressed moves
  # go on and its release closes both, keeping what was laid. A press ON my pending stamp that the text
  # passes on to me (StringWdgt.pressBegan: a text that starts no selection there) I keep and open no
  # stroke for: its release lands on the text, whose click puts the caret back in it. With no tool in
  # reach I pass the press on, as any widget does.
  pressBegan: (pos) ->
    if @ownsDragsStartingOnMe()
      return false if @pendingStamp?.isPointerTargetAt pos
      @bringToForeground()
      @clearPreview()
      @_commitPendingStamp()  if @pendingStamp?
      @_takeUpToolInReach()
      point = @underlyingCanvasWdgt.drawingPointAt pos
      @underlyingCanvasWdgt.beginStep()
      @_strokeOpen = true
      @_previousPoint = point
      @_strokeStart = point
      @_strokeLength = 0
      @_strokeTrail = [{point, run: 0}]
      @_random = new SeededRandom @underlyingCanvasWdgt.nextStrokeSeed()
      @strokeBegan? point
      return false
    super

  # A PRESSED MOVE OVER ME. With a stroke open on me it is the stroke's next point: it joins the
  # stroke's trail, the tool's strokeMoved runs at its pixel, then the stroke's length takes in the step
  # from its last point, and the pixel becomes its last point. A run the pointer broke by leaving me (hoverExited) starts again
  # here, at this point, adding no length across the gap. With no stroke open on me -- a
  # stroke that began elsewhere passing over, a press that is not primary -- it lays no paint: it is a
  # hover (the pointer's own rule: a paint tool lays paint under the primary button, and previews under
  # any other), so ink stays on the drawing its stroke began on.
  #   strokeMoved is told when the point CHANGES: a pressed move mapping to the stroke's last point
  # does nothing. The pointer re-sends a pressed move at a standing position every cycle, so without
  # this a stroke held still would lay its segment again and again -- unseen in an opaque ink, a
  # translucent one darkening once per cycle. Paint is a function of the pointer's events, never of
  # the clock: a tool held still paints once.
  pressMoved: (pos) ->
    return @hoverMoved pos  unless @_strokeOpen
    point = @underlyingCanvasWdgt.drawingPointAt pos
    return if @_previousPoint?.equals point
    @_previousPoint ?= point
    step = @_previousPoint.distanceTo point
    @_strokeTrail.push {point, run: @_strokeLength + step}
    @clearPreview()
    @strokeMoved? point
    @_strokeLength += step
    @_previousPoint = point

  # THE STROKE'S RELEASE: my feedback goes -- a shape's preview never outlives the release that paints
  # it, nor waits for a move that, under a finger, never comes -- then the tool's strokeEnded runs at the
  # release's pixel, then the stroke closes (_closeStroke) and the canvas closes the step, whatever the
  # hook did. A release that ends no stroke of mine does nothing.
  pressEnded: (pos) ->
    return unless @_strokeOpen
    try
      @clearPreview()
      @strokeEnded? @underlyingCanvasWdgt.drawingPointAt pos
    finally
      @_closeStroke()
      @underlyingCanvasWdgt.endStep()

  # A CANCELLED PRESS (a scroll took it, a lift, an abort): my feedback goes, and a stroke it opened
  # leaves no trace -- it closes (_closeStroke), the canvas puts the drawing back as the step found it,
  # and no hook runs.
  pressCancelled: ->
    @clearPreview()
    return unless @_strokeOpen
    @_closeStroke()
    @underlyingCanvasWdgt.cancelStep()

  # A MOVE THAT LAYS NO PAINT: my old feedback goes, and the tool in my reach shows where it would
  # land (its hovered hook) -- unless the hand carries a widget, whose drop is what a person is aiming
  # then, or the pointer stands on my pending stamp, where a press puts the caret back in the text
  # rather than painting (pressBegan): then I show nothing.
  hoverMoved: (pos) ->
    @clearPreview()
    return if world.hand.isThisPointerDraggingSomething() or @pendingStamp?.isPointerTargetAt pos
    @_takeUpToolInReach()
    @hovered? @underlyingCanvasWdgt.drawingPointAt pos

  # The pointer leaves me: my feedback goes, and a stroke open on me breaks its run (_previousPoint),
  # so its next point over me is not joined to the point where it left.
  hoverExited: ->
    @clearPreview()
    @_previousPoint = undefined

  # THE PENDING STAMP A PRESS ON ME WOULD COMMIT (pressBegan: a press with a tool in my reach), else
  # undefined. Asked by the hand of the widget a press lands on, before the press is processed
  # (ActivePointerWdgt.pressWouldBakeColdText): a commit keeps the stamp's picture for good, so a press
  # whose commit would keep placeholder glyphs waits until the letters are in. A press on the stamp
  # itself lands on the stamp, not on me, and commits nothing, so I am asked only of a press off it.
  pendingStampAPressWouldCommit: ->
    @pendingStamp  if @ownsDragsStartingOnMe()

  # ESC WHILE MY PENDING TEXT IS TYPED IN: the caret ends the edit and escalates `cancel` from the text
  # to me (CaretWdgt.cancel), and I CANCEL the pending stamp -- it is destroyed, and nothing is stamped
  cancel: ->
    @pendingStamp?.fullDestroy()

  # A CHILD LEAVES ME: when it is my pending stamp -- committed, cancelled, destroyed with my drawing,
  # or re-homed elsewhere -- I hold none from here on. The ONE place my field is cleared: a destroy and
  # a reparent both tell me here (Widget._destroyNoSettle, Widget._addNoSettle). A re-add to me is no
  # leaving: the add tells me once it has made me the child's parent again, so a child whose parent is
  # still me stays my pending stamp (the lid's rule, GlassBoxBottomWdgt._reactToChildRemoved). The
  # pending stamp is the style my drawing hands the text tools (StretchableCanvasWdgt.textStyleSubject),
  # so once it is gone that style has moved, and the world is told so through its one door
  # (WorldWdgt.noteStyleChanged), so a text bar mirroring it re-reads it.
  _reactToChildRemoved: (child) ->
    if child is @pendingStamp and child.parent isnt @
      @pendingStamp = undefined
      world.noteStyleChanged @underlyingCanvasWdgt
    super

  # THE STROKE CLOSES, at its release or its cancel: no stroke open, no last point, no start, no
  # length and no trail. Its random source stays, for a random asked between strokes (random).
  _closeStroke: ->
    @_strokeOpen = false
    @_previousPoint = undefined
    @_strokeStart = undefined
    @_strokeLength = 0
    @_strokeTrail = undefined

  #: paint verbs

  # THE INK TO PAINT WITH: the one my nearest holder of the ink holds, else the person's
  # (_choiceToPaintWith), read at every use
  ink: ->
    @_choiceToPaintWith "ink"

  # THE PEN'S SIZE, in drawing pixels: my tool's `sizes` table at the size step my nearest holder of
  # the step holds, else the person's (_choiceToPaintWith, from 1), and 1 for a tool with no table or a
  # step it has no size for
  penSize: ->
    @sizes?[@_choiceToPaintWith("sizeStep") - 1] ? 1

  # THE DRAWING'S PAPER (CanvasWdgt.paperColor of the canvas under me): what an eraser paints with
  paper: ->
    @underlyingCanvasWdgt.paperColor()

  # THE STROKE'S LAST POINT (_previousPoint): the press's pixel during strokeBegan, the point before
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

  # WHERE THE STROKE BEGAN: its press's drawing pixel (undefined while no stroke is open)
  strokeStart: ->
    @_strokeStart

  # HOW FAR THE STROKE HAS RUN, in drawing pixels: the distances between its points so far, summed
  strokeLength: ->
    @_strokeLength

  # THE STROKE'S POINT `length` drawing pixels along its run from its start (strokeLength's measure), on
  # the line between the two points of its trail it falls between (_strokeTrail: during strokeMoved, the
  # point being painted is in it): the press's pixel at 0 or less, the last point past the run's end,
  # undefined while no stroke is open. A point between pixels is taken at its pixel by every painting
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

  # THE DRAWING'S SIZE, in drawing pixels (the canvas under me's drawingExtent)
  drawingExtent: ->
    @underlyingCanvasWdgt.drawingExtent()

  # THE NEXT NUMBER, in [0, 1), from the stroke's seeded source (_random), so the same strokes draw the same
  random: ->
    @_random ?= new SeededRandom @underlyingCanvasWdgt.strokesBegun
    @_random.next()

  # THE COLOUR of the drawing pixel `at` in the painting (a Color; undefined off it), read with no step
  pixelAt: (at) ->
    @underlyingCanvasWdgt.paintingColorAt at

  # THE DRAWING'S OWN CONTEXT, in drawing pixels, for what no verb says: the step keeps the whole drawing
  paintContext: ->
    @underlyingCanvasWdgt.getContextForPainting()

  # A DOT of `ink`, `size` pixels across, centred on the drawing pixel `at`: a segment from the pixel to
  # itself, so a dot and a segment's every step are the same nib
  dot: (at, ink, size) ->
    @segment at, at, ink, size

  # DOTS of `ink`, one drawing pixel each, at the points `pixels` (each taken at its pixel, as every
  # painting verb takes a point), laid together: the drawing's door asked once, for the box they span,
  # and a pixel named more than once laid once, so a translucent ink lays one layer there. For a tool
  # that works out many single pixels at a time (the toothpaste's shine, whose discs overlap all along
  # a stroke), where a dot apiece asks the door again for every one. None given lays nothing.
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
    context = @underlyingCanvasWdgt.getContextForPainting new Rectangle left, top, right + 1, bottom + 1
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
  # (getContextForPainting, the door, told the rectangle the line covers: _nibBoxOver), so every
  # backend lays the same pixels. Points are taken at their pixel (floored) and the size at its nearest
  # whole pixel, 1 at least (_wholeSize). The line itself is laid by _laySegment, which a preview shares.
  segment: (from, to, ink, size) ->
    @_laySegment @underlyingCanvasWdgt.getContextForPainting(@_nibBoxOver [from, to], @_wholeSize size), from, to, ink, size

  # `density` DOTS of `ink`, each one drawing pixel, at whole offsets inside the disc of `radius` around `at`
  # (offsets drawn from random, each one outside the disc drawn again; a puff takes at most four tries for
  # each of its dots, 4 x density in all, so a puff whose tries run out lays fewer)
  sprayAt: (at, ink, radius, density) ->
    radius = Math.max 0, Math.round radius
    x = Math.floor at.x
    y = Math.floor at.y
    context = @underlyingCanvasWdgt.getContextForPainting new Rectangle x - radius, y - radius, x + radius + 1, y + radius + 1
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
    @underlyingCanvasWdgt.fillFrom at, ink, tolerance

  # A SHAPE of `ink` from `from` to `to`, both included: a line, or a rectangle / ellipse / roundedRectangle
  # in their box, filled, or a ring `size` thick inside it (_shapeRuns)
  shape: (kind, from, to, ink, size, filled) ->
    return @segment from, to, ink, size  if kind is "line"
    box = @_nibBoxOver [from, to], 1
    runs = @_shapeRuns kind, box, size, filled
    @_layRuns @underlyingCanvasWdgt.getContextForPainting(box), runs, box, ink

  # A POLYGON of `ink` through `points`: its closed outline of segments `size` across, or its inside, filled
  polygon: (points, ink, size, filled) ->
    return if points.length is 0
    damage = @_nibBoxOver points, (if filled then 1 else @_wholeSize size)
    @_layPolygon @underlyingCanvasWdgt.getContextForPainting(damage), points, ink, size, filled

  # A STAMP of `widget`'s picture, no shadow, its top left at drawing pixel `at`: one step, or part of the step open there
  stamp: (widget, at) ->
    @underlyingCanvasWdgt.stampPictureOf widget, at, noShadow: true

  # A PENDING TEXT at the drawing pixel `at`, in the ink and at the pen's size as they stand now, typed in at once
  openPendingText: (at) ->
    text = new TextWdgt "", fontSize: @penSize(), color: @ink()
    text.isEditable = true
    # it is always edited in place (StringWdgt.edit), never in a pop-out prompt, whose edit bypasses the
    # commit that stamps it
    text.alwaysEditsInline = true
    # it refuses the lift: a grab on it climbs to me, and I reject drags (defaultRejectDrags), so a drag
    # from it never carries it off the drawing to be stamped as a drop and left on the desktop
    text.lockToPanels()
    planePoint = @underlyingCanvasWdgt.planePointOf at
    @_settleLayoutsAfter =>
      text._sizeToTextAndDisableFittingNoSettle()
      @_holdPendingStampNoSettle text, planePoint
    world.edit text

  # THE OUTLINE OF THE NIB `size` pixels across, centred on the drawing pixel `at`, shown on my raster
  # in the preview role (Theme.paintPreviewOutline): the nib's pixels that touch a pixel outside it,
  # side by side or above and below (the whole nib, for a nib 2 pixels across or less). It replaces the
  # outline shown before it; the drawing under me is never touched.
  previewDot: (at, size) ->
    x = Math.floor at.x
    y = Math.floor at.y
    rows = @_nibRows @_wholeSize size
    @_showPreview (context) =>
      context.fillStyle = WorldWdgt.theme.paintPreviewOutline.toString()
      for [row, first, last], index in rows
        above = rows[index - 1]
        below = rows[index + 1]
        for column in [first..last]
          onTheEdge = column is first or column is last or !above? or !below? or
            column < above[1] or column > above[2] or column < below[1] or column > below[2]
          context.fillRect x + column, y + row, 1, 1  if onTheEdge
      return

  # THE SHAPE `shape` would paint, shown on my raster instead of the drawing, replacing what showed before
  previewShape: (kind, from, to, ink, size, filled) ->
    @_showPreview (context) =>
      return @_laySegment context, from, to, ink, size  if kind is "line"
      box = @_nibBoxOver [from, to], 1
      @_layRuns context, @_shapeRuns(kind, box, size, filled), box, ink

  # THE POLYGON `polygon` would paint, shown on my raster instead of the drawing, replacing what showed before
  previewPolygon: (points, ink, size, filled) ->
    @_showPreview (context) =>
      @_layPolygon context, points, ink, size, filled

  # MY FEEDBACK GOES, if any shows (_previewShown): my raster cleared to transparent, which is all it
  # ever holds besides the feedback, so the drawing under me shows through again.
  clearPreview: ->
    return unless @_previewShown
    @_previewShown = false
    return unless @backBuffer?
    context = @backBuffer.canvasContext
    context.setTransform 1, 0, 0, 1, 0, 0
    context.clearRect 0, 0, @backBuffer.canvas.width, @backBuffer.canvas.height
    @_changed()

  #: the pending stamp

  # HOLD `widget` AS MY PENDING STAMP, its top left at `planePoint`, a point in my plane: the pending
  # stamp I held before, if any, is committed first (one is held at a time), the widget becomes my
  # child there, named by my field, and my feedback goes, as it does whenever a pending stamp opens.
  # The pending stamp is the style my drawing hands the text tools
  # (StretchableCanvasWdgt.textStyleSubject), so once the field names it that style has moved, and the
  # world is told so through its one door (WorldWdgt.noteStyleChanged), so a text bar mirroring it
  # re-reads it.
  # The core openPendingText settles.
  _holdPendingStampNoSettle: (widget, planePoint) ->
    @_commitPendingStampNoSettle()
    @_addNoSettle widget
    widget._moveToNoSettle planePoint
    @pendingStamp = widget
    world.noteStyleChanged @underlyingCanvasWdgt
    # public-call-sanctioned: clearPreview is the paint verb a tool's member calls and the ONE clearing of
    # my raster -- settle-free, touching nothing but my own raster -- and holding a pending stamp clears it
    @clearPreview()

  # COMMIT MY PENDING STAMP, for a press on me off it (pressBegan), where no settle is open
  _commitPendingStamp: ->
    @_settleLayoutsAfter => @_commitPendingStampNoSettle()

  # The core: my pending stamp, if I hold one, stamped into the drawing where it shows, with no shadow (the
  # canvas's one stamp verb, StretchableCanvasWdgt.stampPictureOf: one step of the drawing's history,
  # or part of the step open there), then destroyed, which clears my field (_reactToChildRemoved).
  #   Its picture is the TEXT, never its edit state, so its selection is cleared before the picture is
  # taken (StringWdgt.clearSelection, settle-free: marks and the text's own repaint; a stamp that keeps
  # no marks has none to clear). A text typed in until this press has had its marks cleared already, by
  # the edit the press ended (WorldWdgt.stopEditing), but a copied or loaded pending text carries its
  # marks -- a copy and a save keep a text's selection -- with no caret to clear them.
  _commitPendingStampNoSettle: ->
    pending = @pendingStamp
    return unless pending?
    canvas = @underlyingCanvasWdgt
    pending.clearSelection?()
    canvas.stampPictureOf pending, (canvas.drawingPointAt pending.position()), noShadow: true
    pending._fullDestroyNoSettle()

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

  # LAY THE LINE of `ink` from the drawing pixel `from` to `to` on `context` (the door's, or my raster's,
  # each framed in drawing pixels), both ends included: the integer line between them (Bresenham's), one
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

  # LAY `runs` of `ink` on `context` (the door's, or my raster's): each [row, first, last], counted from
  # the top left of `box`, one whole-pixel fillRect
  _layRuns: (context, runs, box, ink) ->
    context.fillStyle = ink.toString()
    for [row, first, last] in runs
      context.fillRect box.left() + first, box.top() + row, last - first + 1, 1
    return

  # LAY THE POLYGON through `points` on `context` (the door's, or my raster's): filled, its inside
  # (_polygonRuns) in the box of its corners; else its closed outline, a segment from each corner to the
  # next and from the last back to the first (one point: a dot)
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

  # MY RASTER'S CONTEXT, framed in the DRAWING's pixels: my raster made, or remade at my size, here at
  # use (a drawing that appears under a resting pointer is hovered before anything paints it, so my
  # feedback can come before my raster), and scaled so a drawing pixel covers the part of my raster
  # that shows it (my extent over the drawing's grid, at the pixel ratio).
  _previewContext: ->
    context = @_createRefreshOrGetBackBuffer().canvasContext
    grid = @underlyingCanvasWdgt.drawingExtent()
    context.setTransform ceilPixelRatio * @width() / grid.x, 0, 0, ceilPixelRatio * @height() / grid.y, 0, 0
    context

  # MY FEEDBACK BECOMES what `paint` lays on my raster's context (_previewContext, in drawing pixels),
  # the feedback that showed before it gone first (clearPreview)
  _showPreview: (paint) ->
    # public-call-sanctioned: clearPreview is the paint verb a tool's member calls and the ONE clearing of
    # my raster -- settle-free, touching nothing but my own raster -- and showing feedback begins with it
    @clearPreview()
    paint @_previewContext()
    @_previewShown = true
    @_changed()

  #: the tool

  # Bring my tool members in line with the tool I should carry NOW. COST PER USE, while nothing
  # changed: the tool asked of my holder (DrawingTool.of: a lookup and an identity compare) and one
  # string compare of its member code with the one I took up -- the same string, so equal by
  # reference. On a change, every member I put on me at my last take-up goes, read from my own saved
  # field, before the new tool's members are compiled on me from their sources, never shared as the
  # tool's own functions: a `=>` a person types binds me, and a copied or loaded drawing compiles its
  # own from its {"$src"} either way. So two tools never mix on me.
  #   The member code is read ONCE, where it is parsed, and filtered there: a member under a name I
  # already answer is NEVER put on me (DrawingToolBase.nameTheSurfaceAnswers), whatever brought it into
  # the tool -- a file's record, code run elsewhere -- since standing over a name of mine would break me;
  # such a record is inert on every surface, while the inspector on the tool still lists the member and
  # its Remove removes it. Each other member is put on me in its own try, and the code and the names I
  # made are recorded whatever happened, so no failure is tried again at the next use; a member that
  # fails (its text throws as it is evaluated: DrawingToolBase._standInFor) is simply absent from me,
  # and after all of them the first failure is rethrown, ONCE, to the pointer event's catch, which says
  # it in the Error log.
  _takeUpToolInReach: ->
    wanted = @_toolInReach()?.memberCode()
    return if wanted is @_takenUpToolCode
    # public-call-sanctioned: removeOwnProperty and injectProperty are the edit verbs of my own
    # instance members -- settle-free, touching no geometry -- and taking a tool up IS editing them
    @removeOwnProperty name for name in @_takenUpMemberNames ? []
    @_takenUpToolCode = wanted
    @_takenUpMemberNames = made = []
    firstFailure = undefined
    for own name, source of (if wanted? then JSON.parse wanted else {}) when !DrawingToolBase.nameTheSurfaceAnswers name
      try
        @injectProperty name, source
        made.push name
      catch error
        firstFailure ?= error
    throw firstFailure if firstFailure?
    return

  # The tool I should carry now, or undefined for none: none while my drawing sits in view-mode content
  # (Widget.sitsInViewModeContent: the canvas under me holds my drawing's mode, which the container
  # coordinating it sets -- a Drawings Maker's edit toggle reaches it there, through the Maker's pane,
  # which flips its page (DrawingViewportWdgt's edit mode cores), and the page's own toggle reaches the
  # Maker's bar through that pane -- and view mode around the drawing reaches in too, up to the nearest
  # window with an edit toggle), else the person's tool for
  # the key my holder of the tool holds (DrawingTool.of: a stock key's stock tool, a variant's key the
  # person's variant); a holder holding no key, or a key naming no tool, gives none.
  _toolInReach: ->
    return undefined if @sitsInViewModeContent()
    toolKey = @_holderOf("tool").heldDrawingChoice "tool"
    DrawingTool.of toolKey  if toolKey?

  # WHO HOLDS `piece` OF MY DRAWING CHOICES (User.DRAWING_CHOICE_FIELDS): the nearest window whose
  # content I stand in and that wears a toolbar choosing that piece, else the person -- the one climb
  # every asker of a drawing's holder makes (ToolbarWdgt.holderOfDrawingPieceFor), a pen size cell's
  # among them, so a cell and a stroke never disagree on the tool in hand
  _holderOf: (piece) ->
    ToolbarWdgt.holderOfDrawingPieceFor @, piece

  # WHAT I PAINT WITH of `piece` -- the ink, the pen's size step: my nearest holder's choice of it
  # (_holderOf), else, that holder holding none, the person's, which always answers: the person is the
  # holder every climb ends at, and always holds both (User.DRAWING_PIECES_ALWAYS_HELD, which their
  # write keeps when handed none). A window wearing a cell of a piece may hold none of it -- its toolbar's
  # arrival gave it the person's (ToolbarWdgt.noteDockedOn), but a cell put into a band already docked
  # brings nothing -- and a stroke there still paints. Never the tool: a holder holding no tool is an
  # empty hand, which paints nothing (_toolInReach).
  _choiceToPaintWith: (piece) ->
    @_holderOf(piece).heldDrawingChoice(piece) ? world.user.heldDrawingChoice piece
