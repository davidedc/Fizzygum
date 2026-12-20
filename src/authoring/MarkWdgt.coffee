# A MARK, the widget one stroke of a paint tool makes: one of the tool class the holder of a drawing's tool names is
# made at the press or call that opens a stroke on it -- the hand's, at a press on a surface that takes marks
# (ActivePointerWdgt._beginHostedStroke), or a program's (StretchableCanvasWdgt._openStrokeAt): `new`, then beginOn --
# and I am destroyed as the stroke ends (finishAt) or is cancelled (abandon). In this build I stand in no tree and
# hold no pixels: my stroke lays straight into my surface's painting -- the drawing it is laid on
# (_surface) -- inside the step its press opens, through my one funnel (_layingContext). I hold my stroke's state
# -- where it began, its last point, how far it has run, its trail and its seeded random source -- and the PAINT
# VERBS a tool's code speaks (my category of that name), which lay whole drawing pixels through my rasterizers
# (my category "drawing"); the feedback I show I DECLARE (WorldWdgt.toolFeedbackDeclared), and the world's one
# feedback widget lays it in front of my drawing (ToolFeedbackWdgt). The hand keeps one of me for my `hovered`
# alone (hoverAt; ActivePointerWdgt._hoverMarkOf), made at the first hover that asks and used again while my
# class and my surface stay the ones in its reach. I never paint, so my own raster is never made.
#
# A PAINT TOOL IS A WIDGET CLASS, a subclass of mine: one file each for the stock tools (PencilMarkWdgt,
# SprayMarkWdgt, …), and a class made here for a person's own ("Make my own" on a paint tool cell:
# Spray2MarkWdgt, a subclass of SprayMarkWdgt). A subclass writes the HOOKS my stroke calls, each one a tool
# may leave out -- strokeBegan at the press, strokeMoved at each pressed move to a new point, strokeEnded at
# the release, hovered at a move that lays no paint, each told its drawing pixel -- any helpers they call,
# and `sizes`, the pen's pixels at the size steps a holder may hold (penSize reads it); it writes no
# constructor. A hook speaks my verbs (`@dot`, `@segment`, `@ink()`…), `super` where it builds on a tool, and
# @_surface, the drawing, for what no verb says. Holders hold a tool by its class's NAME ("PencilMarkWdgt"),
# which named turns back into the class, so an edit of a tool's code reaches its next stroke through the class
# itself, with nothing told.

class MarkWdgt extends CanvasWdgt

  # THE SURFACE MY STROKE OR MY HOVER IS ON: the drawing (a StretchableCanvasWdgt) I am handed as my stroke
  # opens (beginOn) or as I am asked where I would land (hoverAt). Every verb of mine that lays, reads or shows
  # feedback asks it.
  _surface: undefined
  # MY STROKE'S LAST POINT, a drawing pixel (what previousPoint answers a tool that joins its points),
  # undefined before my stroke opens
  _previousPoint: undefined
  # WHERE MY STROKE BEGAN: the press's drawing pixel (what strokeStart answers a tool that draws from
  # it, a shape), undefined before my stroke opens
  _strokeStart: undefined
  # HOW FAR MY STROKE HAS RUN, in drawing pixels (what strokeLength answers): the distances between its
  # successive points, each added once its pressed move is done with, 0 at the press.
  _strokeLength: 0
  # MY STROKE'S TRAIL (what strokePointAt answers from): each point my stroke has passed through, with
  # the length run when it got there ({point, run}), from the press's pixel at 0, the point a pressed
  # move paints at put in before its strokeMoved runs; undefined before my stroke opens.
  _strokeTrail: undefined
  # MY STROKE'S RANDOM SOURCE (a SeededRandom: what random draws from), made as my stroke opens and
  # seeded with the drawing's count of strokes (StretchableCanvasWdgt.nextStrokeSeed), so the same
  # strokes on the same drawing paint the same pixels; asked for by a hover (hoverAt, which unmakes it
  # first, so each hover draws afresh), it is made seeded with the count as it stands, which it does
  # not count on.
  _random: undefined

  # WHERE A TOOL'S VOCABULARY ENDS: at me. A tool's code view lists the members of its class and of each class
  # above it up to me -- its hooks, its helpers, its sizes and my paint verbs -- and none that only a class above
  # me holds, a widget's own (MemberListWdgt.prototypesListedFor, the one reader of this line); and a tool's
  # editing refuses a name a class above me holds (`step`, `bounds`, `children`), since a tool's member under it
  # would stand over the widget's on every mark of the tool (ClassMemberRef.whyNameIsAboveTheLine). A reader
  # takes the OUTERMOST line: among the answers of the classes of a chain that declare one, the class of the
  # chain standing furthest up it, whichever class declared it, an answer that is no class of the chain passed
  # over. So a class below me that declares one of its own moves nothing down: a tool's variant keeps
  # redefining its parent tool's hooks, which is what a variant is for. Every tool class answers it, its own
  # copy of mine (extend copies a class's statics down as it is defined).
  @inheritedMembersEndAt: -> MarkWdgt

  # THE TOOL CLASS `name` NAMES, or undefined. A name is DATA (a holder's field, a loaded file's), so it
  # is asked of boot's classNamed and answered only for a subclass of mine: never me (I paint nothing),
  # never another class, never a name that names none.
  @named: (name) ->
    toolClass = classNamed name  if typeof name is "string"
    toolClass  if toolClass? and toolClass.prototype instanceof MarkWdgt

  # DOES THE TOOL `name` NAMES TAKE A SIZE: does it answer `sizes`, its own or inherited? What a pen size
  # cell dims by (DrawingSizeButtonWdgt.hasSomethingToActOn). A name of no tool, and none, take no size.
  @takesASize: (name) ->
    MarkWdgt.named(name)?.prototype.sizes?

  # WHAT A PERSON CALLS the tool a class named `name` is: the name less a closing "MarkWdgt", its humps
  # and its number apart, in lower case ("PencilMarkWdgt": "pencil"; "FilledRectangleMarkWdgt": "filled
  # rectangle"; "Spray2MarkWdgt": "spray 2"). Read off the NAME, never off code: a cell's tooltip, its
  # overflow row and its menu's title say it.
  @wordsFor: (name) ->
    name.replace(/MarkWdgt$/, "").replace(/([a-z])([A-Z0-9])/g, "$1 $2").replace(/([0-9])([A-Z])/g, "$1 $2").toLowerCase()

  # THE NUMBER in that name ("Spray2MarkWdgt": 2), undefined where it carries none: what a cell of a tool
  # made from another types on its face (ToolVariantNumberWdgt)
  @numberIn: (name) ->
    digits = name.replace(/MarkWdgt$/, "").match /[0-9]+$/
    Number digits[0]  if digits?

  # THE NAMES OF THE TOOL CLASSES MADE HERE, in the order made: each class the source vault marks as made
  # here (SourceVault.isMadeHere; its names stand in insertion order) that is a tool (named)
  @namesMadeHere: ->
    (each for each in SourceVault.names() when SourceVault.isMadeHere(each) and MarkWdgt.named(each)?)

  # A NAME A TOOL MADE FROM the tool class `original` CAN TAKE: its name's stem (less "MarkWdgt" and a
  # closing number) with the first number from 2 that names nothing yet ("SprayMarkWdgt":
  # "Spray2MarkWdgt"; "Spray2MarkWdgt": "Spray3MarkWdgt"), asked as a new class's name is asked
  # (SourceEditsRegistry.nameIsTaken)
  @aNameAToolMadeFromCanTake: (original) ->
    stem = original.name.replace(/MarkWdgt$/, "").replace /[0-9]+$/, ""
    n = 2
    n++  while SourceEditsRegistry.nameIsTaken stem + n + "MarkWdgt"
    stem + n + "MarkWdgt"

  # THE TOOL CLASS ASKED (`@`) IS BEING REMOVED: every holder holding it holds the class it was made from instead,
  # its superclass (User.everyHolderOfTheToolHolds: each window, the bin's and the shelf's among them, each person,
  # and each tool held before that names it), so no holder is left holding the name of a class gone, whose presses
  # would lay nothing, nor comes to hold, unasked, the next tool made from the same original, which takes the freed
  # name (aNameAToolMadeFromCanTake). Asked of the class by the one step that removes a class made here
  # (PackageRef.removeClass), whichever door reaches it -- a tool cell's "Remove this tool", the code browser's
  # Remove, a program's call -- once its refusal passes and before anything of the class goes, so the class still
  # answers its name and its superclass. A hook of a CLASS, public, asked by another part's step: not one of a
  # widget's `_beforeBeing...` notifications. Every tool class answers through its own copy of mine (extend copies
  # a class's statics down as it is defined); a class that is no tool has none, and is removed as it stands. A class
  # made straight under me hands its holders "MarkWdgt", no tool: a toolbox offers a class made here only where it
  # descends from one of its stock tools (PaintToolbarWdgt, _faceClassFor), so no gesture holds such a class.
  @beforeBeingRemoved: ->
    User.everyHolderOfTheToolHolds @name, superclassOf(@).name
    return

  #: the stroke

  # MY STROKE OPENS ON `surface` (the drawing a press or a call lays it on: ActivePointerWdgt._beginHostedStroke,
  # StretchableCanvasWdgt._openStrokeAt) at `planePoint`, a point in its plane: the drawing is told a stroke opens
  # (aStrokeOpens: its pending stamp,
  # if it holds one, committed as a step of its own, then a step opened, what a cancel puts back), then my
  # stroke opens at the drawing pixel under the point, mapped once that commit is done, its random source
  # seeded with the drawing's next stroke number (_strokeOpensAt, which runs my strokeBegan). The step opens
  # before the seed is asked, so a strokeBegan that throws does so with the stroke and its step open, which my
  # finishAt or abandon closes. I stand in no tree: my verbs lay straight into the drawing's painting
  # (_layingContext).
  beginOn: (surface, planePoint) ->
    @_surface = surface
    surface.aStrokeOpens()
    point = surface.drawingPointAt planePoint
    @_strokeOpensAt point, surface.nextStrokeSeed()
    return

  # MY STROKE REACHES `planePoint` (a pressed move of the hand's stroke, a call's next point), at its drawing
  # pixel (_strokeReaches)
  goTo: (planePoint) ->
    @_strokeReaches @_surface.drawingPointAt planePoint
    return

  # MY STROKE ENDS at `planePoint` (the hand's release, a call's last point: StretchableCanvasWdgt._closeStrokeAt):
  # my feedback goes -- a shape's preview never outlives the stroke that paints it, nor waits for a move that,
  # under a finger, never comes -- then my strokeEnded runs at its drawing pixel, and whatever the hook did, the
  # drawing closes the step (endStep) and I am destroyed.
  finishAt: (planePoint) ->
    point = @_surface.drawingPointAt planePoint
    try
      @clearPreview()
      @strokeEnded? point
    finally
      @_surface.endStep()
      @fullDestroy()
    return

  # MY STROKE IS CANCELLED (the hand's: a press that comes before my stroke's release,
  # ActivePointerWdgt.processPointerDown), settled round the cancel (_abandonNoSettle)
  abandon: ->
    @_settleLayoutsAfter => @_abandonNoSettle()

  # MY STROKE IS CANCELLED, the core (abandon; the hand's forget of a press it ends with no release, and of a
  # stroke whose surface leaves the world: ActivePointerWdgt._letMarksGo): my feedback goes, the drawing
  # puts back what the step found (cancelStep) -- unless it is destroyed, a corpse being owed nothing -- no
  # hook runs, and I am destroyed
  _abandonNoSettle: ->
    @clearPreview()
    @_surface.cancelStep()  unless @_surface.destroyed
    @_fullDestroyNoSettle()
    return

  # THE SURFACE MY STROKE BEGAN ON, or my last hover asked about (_surface): what the hand asks of the mark it
  # keeps, to end a stroke there and to know whether a hover is still on it
  surfaceBegunOn: ->
    @_surface

  # THE POINT IN MY SURFACE'S PLANE that `screenPoint`, a point on the screen, falls on (its own mapping,
  # screenPointToMyPlane, through every island and scrolled pane round it): where the hand's pressed moves
  # and its release take my stroke
  surfacePlanePointOf: (screenPoint) ->
    @_surface.screenPointToMyPlane screenPoint

  # WHERE MY TOOL WOULD LAND at `planePoint` on `surface` (my hovered hook, told its drawing pixel), asked of
  # the instance the hand keeps for its hovers alone (ActivePointerWdgt._hoverMarkOf), never of a stroke's.
  # Each hover asks afresh: my random source is unmade first, so what a hovered hook draws from it never
  # depends on how many hovers came before.
  hoverAt: (surface, planePoint) ->
    @_surface = surface
    @_random = undefined
    @hovered? surface.drawingPointAt planePoint
    return

  # MY STROKE OPENS at the drawing pixel `point` (beginOn, the drawing's step already open), its random
  # source seeded with `seed`: it starts at that pixel with no length run yet, its trail that pixel alone,
  # then my strokeBegan runs there, where I have one
  _strokeOpensAt: (point, seed) ->
    @_previousPoint = point
    @_strokeStart = point
    @_strokeLength = 0
    @_strokeTrail = [{point, run: 0}]
    @_random = new SeededRandom seed
    @strokeBegan? point
    return

  # MY STROKE REACHES `point` (goTo): it joins my trail, my feedback goes, my
  # strokeMoved runs at its pixel, then my length takes in the step from my last point, and the pixel
  # becomes my last point.
  #   strokeMoved is told when the point CHANGES: a move mapping to my last point does nothing. A
  # pointer can send a pressed move at a standing position many times over, so without this a stroke held
  # still would lay its segment again and again -- unseen in an opaque ink, a translucent one darkening
  # once per move. Paint is a function of where the pointer goes, never of how often it says so: a tool held
  # still paints once.
  _strokeReaches: (point) ->
    return if @_previousPoint.equals point
    step = @_previousPoint.distanceTo point
    @_strokeTrail.push {point, run: @_strokeLength + step}
    @clearPreview()
    @strokeMoved? point
    @_strokeLength += step
    @_previousPoint = point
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

  # THE DRAWING'S PAPER (CanvasWdgt.paperColor of my surface, the drawing): what an eraser paints with
  paper: ->
    @_surface.paperColor()

  # MY STROKE'S LAST POINT (_previousPoint): the press's pixel during strokeBegan, the point before
  # this one during strokeMoved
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

  # THE DRAWING'S SIZE, in drawing pixels (the drawingExtent of my surface, the drawing)
  drawingExtent: ->
    @_surface.drawingExtent()

  # THE NEXT NUMBER, in [0, 1), from my stroke's seeded source (_random), so the same strokes draw the same
  random: ->
    @_random ?= new SeededRandom @_surface.strokesBegun
    @_random.next()

  # THE COLOUR of the drawing pixel `at` in the painting (a Color; undefined off it), read with no step
  pixelAt: (at) ->
    @_surface.paintingColorAt at

  # THE DRAWING'S OWN CONTEXT, in drawing pixels, for what no verb says (_layingContext, told no box): the
  # step keeps the whole drawing
  paintContext: ->
    @_layingContext()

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
    context = @_layingContext new Rectangle left, top, right + 1, bottom + 1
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
  # pixel is WHOLE, laid by integer fillRect on the context my stroke lays on, in drawing pixels
  # (_layingContext, my funnel, told the rectangle the line covers: _nibBoxOver), so every backend lays
  # the same pixels. Points are taken at their pixel (floored) and the size at its nearest whole pixel,
  # 1 at least (_wholeSize). The line itself is laid by _laySegment, which a preview shares.
  segment: (from, to, ink, size) ->
    @_laySegment @_layingContext(@_nibBoxOver [from, to], @_wholeSize size), from, to, ink, size

  # `density` DOTS of `ink`, each one drawing pixel, at whole offsets inside the disc of `radius` around `at`
  # (offsets drawn from random, each one outside the disc drawn again; a puff takes at most four tries for
  # each of its dots, 4 x density in all, so a puff whose tries run out lays fewer)
  sprayAt: (at, ink, radius, density) ->
    radius = Math.max 0, Math.round radius
    x = Math.floor at.x
    y = Math.floor at.y
    context = @_layingContext new Rectangle x - radius, y - radius, x + radius + 1, y + radius + 1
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
    @_surface.fillFrom at, ink, tolerance

  # A SHAPE of `ink` from `from` to `to`, both included: a line, or a rectangle / ellipse / roundedRectangle
  # in their box, filled, or a ring `size` thick inside it (_shapeRuns)
  shape: (kind, from, to, ink, size, filled) ->
    return @segment from, to, ink, size  if kind is "line"
    box = @_nibBoxOver [from, to], 1
    runs = @_shapeRuns kind, box, size, filled
    @_layRuns @_layingContext(box), runs, box, ink

  # A POLYGON of `ink` through `points`: its closed outline of segments `size` across, or its inside, filled
  polygon: (points, ink, size, filled) ->
    return if points.length is 0
    damage = @_nibBoxOver points, (if filled then 1 else @_wholeSize size)
    @_layPolygon @_layingContext(damage), points, ink, size, filled

  # A STAMP of `widget`'s picture, no shadow, its top left at drawing pixel `at`: one step, or part of the step open there
  stamp: (widget, at) ->
    @_surface.stampPictureOf widget, at, noShadow: true

  # A PENDING TEXT at the drawing pixel `at`, in the ink and at the pen's size as they stand now, typed in at once
  # (my drawing holds it: StretchableCanvasWdgt.openPendingText)
  openPendingText: (at) ->
    @_surface.openPendingText at, @penSize(), @ink()

  # THE OUTLINE OF THE NIB `size` pixels across, centred on the drawing pixel `at`, declared as the tool's feedback
  # on my drawing (WorldWdgt.toolFeedbackDeclared: the box the nib covers, and the paint that lays the outline) in
  # the preview role (Theme.paintPreviewOutline): the nib's pixels that touch a pixel outside it, side by side or
  # above and below (the whole nib, for a nib 2 pixels across or less). It replaces the feedback declared before
  # it; the drawing is never touched.
  previewDot: (at, size) ->
    x = Math.floor at.x
    y = Math.floor at.y
    rows = @_nibRows @_wholeSize size
    world.toolFeedbackDeclared =
      surface: @_surface
      box: @_nibBoxOver [at], @_wholeSize size
      paint: (context) =>
        context.fillStyle = WorldWdgt.theme.paintPreviewOutline.toString()
        for [row, first, last], index in rows
          above = rows[index - 1]
          below = rows[index + 1]
          for column in [first..last]
            onTheEdge = column is first or column is last or !above? or !below? or
              column < above[1] or column > above[2] or column < below[1] or column > below[2]
            context.fillRect x + column, y + row, 1, 1  if onTheEdge
        return
    return

  # THE SHAPE `shape` would paint, declared as the tool's feedback on my drawing instead of painting it, replacing
  # the feedback declared before it: its box the one `shape` lays in (a line's, the nib's whole size over its two
  # ends)
  previewShape: (kind, from, to, ink, size, filled) ->
    world.toolFeedbackDeclared =
      surface: @_surface
      box: @_nibBoxOver [from, to], (if kind is "line" then @_wholeSize size else 1)
      paint: (context) =>
        return @_laySegment context, from, to, ink, size  if kind is "line"
        box = @_nibBoxOver [from, to], 1
        @_layRuns context, @_shapeRuns(kind, box, size, filled), box, ink
    return

  # THE POLYGON `polygon` would paint, declared as the tool's feedback on my drawing instead of painting it,
  # replacing the feedback declared before it: its box the one `polygon` lays in. With no point it declares none, as
  # `polygon` lays none, and the feedback declared before it goes. The points are taken as they stand now: a tool
  # that goes on growing its array shows them at its next call.
  previewPolygon: (points, ink, size, filled) ->
    if points.length is 0
      world.toolFeedbackDeclared = undefined
      return
    points = points.slice()
    world.toolFeedbackDeclared =
      surface: @_surface
      box: @_nibBoxOver points, (if filled then 1 else @_wholeSize size)
      paint: (context) =>
        @_layPolygon context, points, ink, size, filled
    return

  # MY FEEDBACK GOES: the tool's feedback declared on the world cleared (WorldWdgt.toolFeedbackDeclared), so the
  # world's reconcile takes its widget away before the next paint
  clearPreview: ->
    world.toolFeedbackDeclared = undefined
    return

  #: my holders

  # WHO HOLDS `piece` OF MY DRAWING'S CHOICES (User.DRAWING_CHOICE_FIELDS): the nearest window whose
  # content my surface, the drawing, stands in and that wears a toolbar choosing that piece, else the
  # person -- the one climb every asker of a drawing's holder makes (User.holderOfDrawingPieceFor), a pen
  # size cell's and the hand's among them (User.toolClassHeldFor), so a cell, the hand and a stroke never
  # disagree on the tool in hand
  _holderOf: (piece) ->
    User.holderOfDrawingPieceFor @_surface, piece

  # WHAT I PAINT WITH of `piece` -- the ink, the pen's size step: my nearest holder's choice of it
  # (_holderOf), else, that holder holding none, the person's, which always answers: the person is the
  # holder every climb ends at, and always holds both (User.DRAWING_PIECES_ALWAYS_HELD, which their
  # write keeps when handed none). A window wearing a cell of a piece may hold none of it -- its toolbar's
  # arrival gave it the person's (ToolbarWdgt.noteDockedOn), but a cell put into a band already docked
  # brings nothing -- and a stroke there still paints. Never the tool: a holder holding no tool is an
  # empty hand, which makes no tool of mine (User.toolClassHeldFor).
  _choiceToPaintWith: (piece) ->
    @_holderOf(piece).heldDrawingChoice(piece) ? world.user.heldDrawingChoice piece

  #: drawing

  # THE CONTEXT MY STROKE LAYS ON, framed in drawing pixels: my surface's painting, through the drawing's one
  # funnel (StretchableCanvasWdgt.getContextForPainting), told the box about to be laid, `damage` (none said:
  # the whole drawing, which the step then keeps whole). Every verb of mine that lays asks here and nowhere
  # else, so a tool's code never asks what it lays on.
  _layingContext: (damage) ->
    @_surface.getContextForPainting damage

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

  # LAY THE LINE of `ink` from the drawing pixel `from` to `to` on `context` (my funnel's, or the tool feedback's
  # raster's, each framed in drawing pixels), both ends included: the integer line between them
  # (Bresenham's), one pixel per step, the nib (_nibRows) of the whole size (_wholeSize) stamped at every step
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

  # LAY `runs` of `ink` on `context` (my funnel's, or the tool feedback's raster's): each [row, first, last], counted
  # from the top left of `box`, one whole-pixel fillRect
  _layRuns: (context, runs, box, ink) ->
    context.fillStyle = ink.toString()
    for [row, first, last] in runs
      context.fillRect box.left() + first, box.top() + row, last - first + 1, 1
    return

  # LAY THE POLYGON through `points` on `context` (my funnel's, or the tool feedback's raster's): filled, its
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
