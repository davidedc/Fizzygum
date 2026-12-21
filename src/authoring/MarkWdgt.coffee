# A MARK, the widget one stroke of a paint tool makes: one of the tool class the holder of a surface's tool names is
# made at the press or call that opens a stroke on it -- the hand's, at a press on a surface that takes marks
# (ActivePointerWdgt._beginHostedStroke), or a program's (strokeThrough, my static): `new`, then beginOn.
# For my stroke's length I stand on my surface -- the widget that takes marks my stroke is laid on (_surface): a
# drawing, the desktop, a plain panel, a Maker's page being edited -- as its front child, and my stroke lays on my OWN
# raster, through my one funnel (_layingContext): whole pixels of my surface's grid, a raster that grows by whole
# chunks as my stroke reaches past it, my box the plane units that hold it. My stroke ends (finishAt) one of three
# ways: where I laid nothing I am destroyed alone; on a surface that keeps its marks as paint (a drawing) it takes my
# raster into its painting, pixel for pixel, and I am destroyed (StretchableCanvasWdgt.takeAsPaint); on any other I
# am KEPT, a widget standing where I was drawn -- cut to what I laid (_cutToWhatILaid), shown from my drawn raster
# (CanvasWdgt's drawnRaster, which a save and a copy carry), taking the pointer on my ink alone, and content of my
# surface as every widget it holds is, which an empty hand picks up and moves. A cancelled stroke (abandon)
# destroys me with nothing of mine taken. A fill and a stamp lay on my raster as every verb of mine does (fillAt,
# stamp), and what my verbs read of my surface (pixelAt, fillAt) is its picture as my stroke found it, never my own
# ink: nothing of my stroke reaches my surface before its release. I hold my stroke's state -- where it began, its last
# point, how far it has run, its trail and its seeded random source -- and the PAINT VERBS a tool's code speaks (my
# category of that name), which lay whole drawing pixels through my rasterizers (my category "drawing"); the
# feedback I show I DECLARE (WorldWdgt.toolFeedbackDeclared), and the world's one feedback widget lays it in front
# of me (ToolFeedbackWdgt). The hand keeps one of me for my `hovered` alone (hoverAt;
# ActivePointerWdgt._hoverMarkOf), made at the first hover that asks and used again while my class and my surface
# stay the ones in its reach; that one stands in no tree and lays nothing.
#
# A PAINT TOOL IS A WIDGET CLASS, a subclass of mine: one file each for the stock tools (PencilMarkWdgt,
# SprayMarkWdgt, …), and a class made here for a person's own ("Make my own" on a paint tool cell:
# Spray2MarkWdgt, a subclass of SprayMarkWdgt). A subclass writes the HOOKS my stroke calls, each one a tool
# may leave out -- strokeBegan at the press, strokeMoved at each pressed move to a new point, strokeEnded at
# the release, hovered at a move that lays no paint, each told its drawing pixel -- any helpers they call,
# and `sizes`, the pen's pixels at the size steps a holder may hold (penSize reads it); it writes no
# constructor. A hook speaks my verbs (`@dot`, `@segment`, `@ink()`…), `super` where it builds on a tool, and
# @_surface, the surface, for what no verb says. Holders hold a tool by its class's NAME ("PencilMarkWdgt"),
# which named turns back into the class, so an edit of a tool's code reaches its next stroke through the class
# itself, with nothing told.

class MarkWdgt extends CanvasWdgt

  # I TAKE NO DROPS (a panel takes them): a widget let go over a kept mark lands on what holds us both, my surface
  _acceptsDrops: false
  # NO OPINION ON EDITING AMENITIES (a panel offers them): I hold no edit mode of my own, so a kept mark selected wears
  # the selection outline only where what holds it frames what stands on it -- a page being edited does, the desktop
  # does not (WorldWdgt._widgetBeingEdited) -- and a window holding me offers no edit toggle for me
  # (FrameWdgt.offersEditToggle)
  providesAmenitiesForEditing: undefined
  # THE SURFACE MY STROKE OR MY HOVER IS ON: the widget that takes marks (a drawing, the desktop, a plain panel, a
  # Maker's page being edited) I am handed as my stroke opens (beginOn) or as I am asked where I would land
  # (hoverAt), let go as my stroke ends (finishAt): a kept mark holds none. Every verb of mine that lays, reads or
  # shows feedback asks it.
  _surface: undefined
  # MY STROKE'S LAST POINT, a drawing pixel (what previousPoint answers a tool that joins its points),
  # undefined before my stroke opens; counted from my own top left once I am kept, as all my points are
  # (_cutToWhatILaid)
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
  # seeded with my surface's count of strokes where it counts them (a drawing's:
  # StretchableCanvasWdgt.nextStrokeSeed), else with the number of the press's grid pixel (seedOfAStrokeAt),
  # so the same strokes on the same surface paint the same pixels; asked for by a hover (hoverAt, which
  # unmakes it first, so each hover draws afresh), it is made seeded with the count as it stands, which it
  # does not count on, else with the number of the grid pixel the hover is at (_hoverPoint).
  _random: undefined
  # THE GRID PIXEL MY LAST HOVER WAS AT (hoverAt), what a hover's random source is seeded from on a surface that
  # counts no strokes (random); undefined while I have hovered nowhere
  _hoverPoint: undefined
  # IS MY STROKE OPEN: from beginOn, before I stand on my surface, until finishAt has ended it -- destroying me, or
  # keeping me -- or a cancel (_abandonNoSettle) has destroyed me. While it is, my verbs lay (_layingContext), the
  # pointer never lands on me (catchesPointerAt), I am no content of my surface (isLayoutInert), a copy or a save
  # leaves me out (isLeftOutOfCopiesAndSaves), I show my raster as my stroke lays it (_createRefreshOrGetBackBuffer)
  # and my surface refuses an undo, a redo and a second stroke (strokeIsOpen, which it asks). A hover's instance
  # never opens one.
  _strokeOpen: false
  # THE BOX MY STROKE HAS LAID, in grid pixels counted from my surface's top left: every box my verbs told my
  # funnel (_layingContext), merged; undefined before the first. Once I am kept, what of it lies on my surface's
  # grid, counted from my own top left (_cutToWhatILaid).
  _laidBox: undefined
  # MY RASTER, a canvas of whole grid pixels at the pixel ratio, and its context: what my verbs lay on, made at my
  # first lay on my surface's grid and made again, larger, each time my stroke reaches past it
  # (_growToHoldNoSettle); undefined while nothing I laid reached the grid. Once I am kept, a raster of my box
  # holding what I laid, which is my drawn raster too (_cutToWhatILaid).
  _raster: undefined
  _rasterContext: undefined
  # THE GRID PIXELS MY RASTER HOLDS, counted from my surface's top left: a Rectangle of whole chunks
  # (RASTER_CHUNK) from that top left, cut at my surface's grid. Once I am kept, my box, counted from my own top
  # left.
  _rasterBox: undefined
  # WHAT I SHOW IS STALE: my raster changed since what I show was drawn from it, where I show it stretched
  # (_createRefreshOrGetBackBuffer)
  _shownIsStale: false
  # MY SURFACE'S PICTURE AS MY STROKE FOUND IT (its pictureForMarks, an ImageData: on a drawing its painting), what
  # my reading verbs read (pixelAt while my stroke is open, fillAt): taken at my stroke's first read
  # (_surfacePictureAsFound) and kept to its end; undefined before it, let go at each hover (hoverAt) and as I am
  # kept (_cutToWhatILaid)
  _surfacePicture: undefined
  # A stroke's moment: neither a copy nor a save carries it (an open mark is left out of both whole:
  # isLeftOutOfCopiesAndSaves; a kept mark is carried by its drawn raster, CanvasWdgt's drawnRaster)
  @serializationTransients: ["_surface", "_previousPoint", "_strokeStart", "_strokeLength", "_strokeTrail", "_random", "_hoverPoint", "_strokeOpen", "_laidBox", "_raster", "_rasterContext", "_rasterBox", "_shownIsStale", "_surfacePicture"]
  @copyTransients: ["_surface", "_previousPoint", "_strokeStart", "_strokeLength", "_strokeTrail", "_random", "_hoverPoint", "_strokeOpen", "_laidBox", "_raster", "_rasterContext", "_rasterBox", "_shownIsStale", "_surfacePicture"]

  # THE CHUNK MY RASTER GROWS BY, in grid pixels a side: a raster made again at each pixel a stroke reaches would be
  # made again at nearly every move, one the size of my surface's grid would cost by the surface, not the stroke
  @RASTER_CHUNK: 64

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

  # THE SEED OF A STROKE PRESSED AT the grid pixel `gridPoint` on a surface that counts no strokes (a drawing counts
  # its own: StretchableCanvasWdgt.nextStrokeSeed): a whole number made of the pixel's two coordinates, so the same
  # stroke at the same pixel draws the same numbers (random) and a stroke at another pixel draws others. What a
  # stroke's random source is seeded with there (beginOn), and a hover's (random)
  @seedOfAStrokeAt: (gridPoint) ->
    gridPoint.x * 73856093 ^ gridPoint.y * 19349663

  # IS A STROKE OPEN ON `surface`: does a mark standing on it say its stroke is open (strokeIsOpen, a capability: a
  # child that is no mark answers nothing)? Asked of the marks themselves, so one fact holds for a call's stroke and
  # for a press's alike, from the stroke's opening until its release has laid it or a cancel has destroyed its mark,
  # through its own strokeEnded too, whoever still names the mark then. The one question behind the refusal of a
  # second stroke (strokeThrough) and, on a drawing, of an undo or a redo while one is
  # (StretchableCanvasWdgt._aStrokeIsOpenOnMe asks it).
  @aStrokeIsOpenOn: (surface) ->
    surface.children.some (each) -> each.strokeIsOpen?()

  # A STROKE BY A CALL on `surface` through `planePoints`, points in its plane, one or more: the stroke a press at
  # the first, pressed moves through the rest and a release at the last lay, on their path. A mark of the tool
  # class the surface's holder of the tool names (User.toolClassHeldFor) is made and held here, for this call
  # alone: its stroke opens at the first point (beginOn: the surface told a stroke opens, the mark standing on it),
  # reaches each later one (goTo) and ends at the last (finishAt, in a finally: a hook that throws still ends the
  # stroke, and the throw goes on to the caller), each point taken at its grid pixel (_gridPointOf). The tool's
  # feedback declared before goes first, as a press's does (ActivePointerWdgt._beginHostedStroke). What a press
  # does as a PRESS is the pointer's and not done here: no window rises, no focus moves. REFUSED, by a thrown
  # Refusal and before anything changes, where a press would lay nothing -- `surface` takes no marks (takesMarks,
  # which every widget answers), or its holder holds no tool -- and while a stroke is open on it (aStrokeIsOpenOn). A
  # list with no point is an Error. ANSWERS the mark where it still stands after the call, the mark the stroke
  # leaves standing on a surface that keeps its marks as widgets (the desktop, a plain panel, a Maker's page: finishAt
  # keeps it), else undefined: a drawing takes it as paint, and a stroke that laid nothing leaves none. A drawing's
  # own call (StretchableCanvasWdgt.strokeThrough) takes its points as grid pixels, refuses in words of its own,
  # and comes here with each pixel's centre in its plane. Every tool class carries this static, a copy (extend
  # copies a class's statics down), so a caller that names no paint class asks it of the tool class in reach
  # (MacroToolkit._strokeByScript), and it names me, never `@`, so each copy does what mine does.
  # scripting API
  @strokeThrough: (surface, planePoints) ->
    throw new Error "strokeThrough: a stroke goes through one point at least"  unless planePoints?.length > 0
    toolClass = User.toolClassHeldFor surface  if surface.takesMarks()
    throw new Refusal "No paint tool\nreaches here"  unless toolClass?
    throw new Refusal "A stroke is being\nlaid here"  if MarkWdgt.aStrokeIsOpenOn surface
    world.toolFeedbackDeclared = undefined
    mark = new toolClass
    try
      mark.beginOn surface, planePoints[0]
      mark.goTo each  for each in planePoints[1..]
    finally
      mark.finishAt planePoints[planePoints.length - 1]
    if mark.destroyed then undefined else mark

  #: the stroke

  # MY STROKE OPENS ON `surface` (the surface a press or a call lays it on: ActivePointerWdgt._beginHostedStroke,
  # strokeThrough) at `planePoint`, a point in its plane: the surface is told a stroke opens, where it listens
  # (aStrokeOpens: a drawing's pending stamp, if it holds one, committed as a step of its own; my stroke opens no
  # step, as it touches nothing of the drawing's before its release). Once that commit is done my stroke is open
  # -- so from my first moment on the surface I am no content of it (isLayoutInert) and the pointer passes through
  # me (catchesPointerAt) -- and I stand on it as its front child at the press: my box asked one plane unit across
  # from the press's whole point, which a widget's least extent (Widget.minimumExtent) makes 5 by 5 -- set before
  # the add and again after it, so a holder that keeps its children's places keeps mine -- to grow from there as I
  # lay (_layingContext). I take nothing of the surface's grid here: every reader of mine reads it as it stands
  # (drawingExtent, _gridPixelsPerPlaneUnit), so a drawing resized or given another grid while my stroke is open is
  # laid on, shown and taken by its grid as it then stands. Then my stroke opens at the grid pixel under the point
  # (_gridPointOf), its random source seeded with the surface's next stroke number where it counts them
  # (nextStrokeSeed, a drawing's), else with that pixel's number (seedOfAStrokeAt) -- _strokeOpensAt, which runs my
  # strokeBegan. My stroke is open before its strokeBegan runs, so a strokeBegan that throws does so with my
  # stroke open, which my finishAt or abandon closes.
  beginOn: (surface, planePoint) ->
    @_surface = surface
    surface.aStrokeOpens?()
    @_strokeOpen = true
    pressed = new Point Math.floor(planePoint.x), Math.floor(planePoint.y)
    @setBounds pressed, new Point 1, 1
    surface.add @
    @setBounds pressed, new Point 1, 1
    pressedPixel = @_gridPointOf planePoint
    @_strokeOpensAt pressedPixel, surface.nextStrokeSeed?() ? MarkWdgt.seedOfAStrokeAt pressedPixel
    return

  # MY STROKE REACHES `planePoint` (a pressed move of the hand's stroke, a call's next point), at its grid pixel
  # (_gridPointOf, _strokeReaches)
  goTo: (planePoint) ->
    @_strokeReaches @_gridPointOf planePoint
    return

  # MY STROKE ENDS at `planePoint` (the hand's release, a call's last point: strokeThrough):
  # my feedback goes -- a shape's preview never outlives the stroke that paints it, nor waits for a move that,
  # under a finger, never comes -- then my strokeEnded runs at its grid pixel, and whatever the hook did, my
  # stroke has one of three endings: where I laid nothing on my surface's grid (no raster) I am destroyed alone;
  # where my surface keeps marks as paint (keepsMarksAsPaint: a drawing), it takes my raster into its painting and
  # destroys me (StretchableCanvasWdgt.takeAsPaint, one step of its history); else I am KEPT, cut to what I laid
  # (_cutToWhatILaid, which destroys me instead where none of it is left on the grid). A mark destroyed already has
  # none: a full destroy of its surface under its hook (Widget.fullDestroy) destroys me with it. A plain destroy of
  # the surface (Widget.destroy) destroys it alone and leaves me standing on it, so my ending runs as on a living
  # one: where I laid nothing I am destroyed alone; on a drawing my raster is laid into the dead drawing's painting
  # as one step and I am destroyed; on any other surface I am cut and kept, and the surface's add (below) takes me
  # again on the dead surface, where its other children stand too (a plain destroy orphans the surface with them
  # all still on it), and a call's stroke answers me (strokeThrough). My surface and my open stroke are let go
  # next, and last a kept mark becomes CONTENT of its surface, which an open one never is (isLayoutInert): the
  # surface's one add (Widget.add) takes me again where I stand, my stroke closed, so I come out of it as every
  # widget it takes does -- a proportional record seeded where it keeps one (a page:
  # Widget.consumesFractionalGeometryOf), a page's ratio set by its first content
  # (StretchablePanelWdgt._reactToChildAdded), the desktop's shadow kept on me (its add at my press gave it), standing
  # in front.
  finishAt: (planePoint) ->
    point = @_gridPointOf planePoint
    surface = @_surface
    try
      @clearPreview()
      @strokeEnded? point
    finally
      unless @destroyed
        if !@_raster? then @fullDestroy()
        else if surface.keepsMarksAsPaint() then surface.takeAsPaint @
        else @_cutToWhatILaid()
      @_surface = undefined
      @_strokeOpen = false
      surface.add @  unless @destroyed
    return

  # MY STROKE IS CANCELLED (the hand's: a press that comes before my stroke's release,
  # ActivePointerWdgt.processPointerDown), settled round the cancel (_abandonNoSettle)
  abandon: ->
    @_settleLayoutsAfter => @_abandonNoSettle()

  # MY STROKE IS CANCELLED, the core (abandon; the hand's forget of a press it ends with no release, and of a
  # stroke that leaves the world with me or with its surface: ActivePointerWdgt._letMarksGo): my feedback goes,
  # no hook runs, I am destroyed, once (a mark the hand lets go as it dies with its drawing, children dying first,
  # is destroyed already), and nothing of mine is taken as paint: what I laid is on my raster alone, so the
  # drawing has nothing to put back. My stroke closes last, as at finishAt, so I leave the drawing as I stood on
  # it, no content of it, and a hook still running lays nothing more.
  _abandonNoSettle: ->
    @clearPreview()
    @_fullDestroyNoSettle()  unless @destroyed
    @_strokeOpen = false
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

  # MY RASTER (whole grid pixels at the pixel ratio), for the surface that takes me as paint
  # (StretchableCanvasWdgt.takeAsPaint); undefined while nothing I laid reached my surface's grid. Once I am kept,
  # the raster of my box (_cutToWhatILaid); undefined in a copy or a loaded mark, which carry my drawn raster alone.
  strokeRaster: ->
    @_raster

  # THE GRID PIXEL MY RASTER'S TOP LEFT STANDS ON, counted from my surface's top left, for the surface that takes
  # me as paint; once I am kept, counted from my own top left (_cutToWhatILaid); undefined where I hold no raster
  strokeRasterOrigin: ->
    @_rasterBox?.topLeft()

  # THE BOX MY STROKE HAS LAID, in grid pixels counted from my surface's top left (_laidBox: every box my verbs told
  # my funnel), for the surface that takes me as paint: the drawing pixels my raster changes there, where my raster
  # is up to a chunk wider and transparent past it. Once I am kept, what of it is left on my surface's grid, counted
  # from my own top left (_cutToWhatILaid).
  strokeLaidBox: ->
    @_laidBox

  # IS MY STROKE OPEN (_strokeOpen): from my opening, before I stand on my surface, until my release's ending is done
  # (finishAt) or a cancel has destroyed me -- through my strokeEnded too, whoever still names me then. What is
  # asked of each mark standing on a surface before a second stroke, or on a drawing an undo or a redo, acts on it
  # (aStrokeIsOpenOn): my ink reaches its painting only at my release, as its newest step
  strokeIsOpen: ->
    @_strokeOpen

  # THE POINTER NEVER LANDS ON ME WHILE MY STROKE IS OPEN: what it is over is the surface under me, over my ink as
  # anywhere else on it, so the hover, the widgets the pointer is over and the release's target stay the surface's
  # while I lay; else as a canvas answers, pixel by pixel (CanvasAppearance: a kept mark is hit on its ink alone)
  catchesPointerAt: (aPoint) ->
    return false  if @_strokeOpen
    super

  # A COPY OR A SAVE LEAVES ME OUT, whole, while my stroke is open: a drawing copied or a world saved with the
  # button down holds no half-made mark
  isLeftOutOfCopiesAndSaves: ->
    @_strokeOpen

  # NO CONTENT OF MY SURFACE'S WHILE MY STROKE IS OPEN: what a drawing holds is its painting, which my stroke
  # touches only at its release, so its page's arrange, content bounds and re-fit leave me alone
  # (TreeNode.childrenNotHandlesNorCarets) -- a page re-laid under a held stroke does not lock its ratio to a
  # drawing still blank -- and I stand where my stroke puts me, as the tool's feedback in front of me does. A mark
  # kept becomes content as my stroke closes (finishAt)
  isLayoutInert: ->
    @_strokeOpen

  # WHERE MY TOOL WOULD LAND at `planePoint` on `surface` (my hovered hook, told its grid pixel: _gridPointOf, kept
  # as _hoverPoint), asked of the instance the hand keeps for its hovers alone (ActivePointerWdgt._hoverMarkOf),
  # never of a stroke's. Each hover asks afresh: my random source and the picture of my surface I read are let go
  # first, so what a hovered hook draws from the one never depends on how many hovers came before, and what it reads
  # of the other is the surface as it stands.
  hoverAt: (surface, planePoint) ->
    @_surface = surface
    @_random = undefined
    @_surfacePicture = undefined
    @_hoverPoint = @_gridPointOf planePoint
    @hovered? @_hoverPoint
    return

  # MY STROKE OPENS at the drawing pixel `point` (beginOn, once I stand on the drawing), its random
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

  # THE GRID PIXEL UNDER `planePoint`, a point in my surface's plane: my surface's own mapping where it has one (a
  # drawing's, shown at any size over its grid: StretchableCanvasWdgt.drawingPointAt), else the plane unit the point
  # falls in, counted from my surface's top left, for a surface whose grid pixels are its plane units. The one rule
  # every point of my stroke and of my hover is taken by (beginOn, goTo, finishAt, hoverAt).
  _gridPointOf: (planePoint) ->
    return @_surface.drawingPointAt planePoint  if @_surface.drawingPointAt?
    new Point Math.floor(planePoint.x - @_surface.left()), Math.floor(planePoint.y - @_surface.top())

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

  # THE DRAWING'S PAPER, as my surface hands it to its marks (StretchableCanvasWdgt.paperForMarks; off a drawing the
  # fill the surface is shown with, PanelWdgt.paperForMarks): what an eraser paints with
  paper: ->
    @_surface.paperForMarks()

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

  # THE DRAWING'S SIZE, in drawing pixels: my surface's grid (StretchableCanvasWdgt.gridExtentForMarks; off a
  # drawing the surface's extent, PanelWdgt.gridExtentForMarks), never my own box, which grows as I lay
  drawingExtent: ->
    @_surface.gridExtentForMarks()

  # THE NEXT NUMBER, in [0, 1), from my stroke's seeded source (_random), so the same strokes draw the same. A
  # stroke's source is made as it opens (_strokeOpensAt), so the one instance that makes it here is a hover's
  # (hoverAt lets it go at each hover): seeded with my surface's count of strokes as it stands (a drawing's
  # strokesBegun), else, on a surface that counts none, with the number of the grid pixel the hover is at
  # (seedOfAStrokeAt, _hoverPoint)
  random: ->
    @_random ?= new SeededRandom(@_surface.strokesBegun ? MarkWdgt.seedOfAStrokeAt @_hoverPoint)
    @_random.next()

  # THE COLOUR of the drawing pixel `at` in my surface's picture (on a drawing its painting), never in my own ink: a
  # Color, read at the picture's pixel where `at` begins and built from its bytes as a raster's pixel is read
  # (BackBuffer.colorOfImageBytes), so it is the colour the drawing's own read of that pixel answers
  # (StretchableCanvasWdgt.paintingColorAt); undefined off it. While my stroke is open, read in the picture as my
  # stroke found it (_surfacePictureAsFound, at PictureFlood.pixelOf), kept for the rest of my stroke's reads. While
  # it is not (a hover's instance: hoverAt, at every move over the drawing), the one pixel asked of my surface as it
  # stands (StretchableCanvasWdgt.pictureForMarks told the one-pixel box at `at`), and nothing kept: a hover reads one
  # pixel, never the whole painting. A point left or above the grid is off it on either path. Read with no step,
  # and laying nothing
  pixelAt: (at) ->
    unless @_strokeOpen
      onePixel = @_surface.pictureForMarks at.extent new Point 1, 1  unless at.x < 0 or at.y < 0
      return if onePixel? then BackBuffer.colorOfImageBytes onePixel.data, 0 else undefined
    picture = @_surfacePictureAsFound()
    pixel = PictureFlood.pixelOf picture, at
    BackBuffer.colorOfImageBytes picture.data, (pixel.y * picture.width + pixel.x) * 4  if pixel?

  # A CONTEXT FOR WHAT NO VERB SAYS, framed in drawing pixels: my raster's, grown to hold my surface's whole grid
  # (_layingContext, told no box), so what it paints anywhere on the drawing lands there, and the step keeps the
  # whole drawing
  paintContext: ->
    @_layingContext()

  # A DOT of `ink`, `size` pixels across, centred on the drawing pixel `at`: a segment from the pixel to
  # itself, so a dot and a segment's every step are the same nib
  dot: (at, ink, size) ->
    @segment at, at, ink, size

  # DOTS of `ink`, one drawing pixel each, at the points `pixels` (each taken at its pixel, as every
  # painting verb takes a point), laid together: my funnel asked once, for the box they span
  # (_layingContext), and a pixel named more than once laid once, so a translucent ink lays one layer there. For a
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

  # FILL with `ink` the region joined to the drawing pixel `at` whose colour is within `tolerance` of its own, in my
  # surface's picture as my stroke found it (_surfacePictureAsFound): the region its flood takes (PictureFlood, in
  # the picture's own pixels: side by side and above and below, never corner to corner), laid on my raster through
  # my funnel told the box of drawing pixels it covers (_layingContext, PictureFlood.gridBox), each of its runs one
  # fillRect in the picture's pixels, so a translucent ink composites over the region once. Off the picture, or where
  # the flood takes nothing, nothing is laid, and a stroke that laid nothing else is destroyed at its release
  # (finishAt)
  fillAt: (at, ink, tolerance = 64) ->
    flood = new PictureFlood @_surfacePictureAsFound(), at, tolerance
    return if flood.takesNothing()
    flood.layOn @_layingContext(flood.gridBox()), ink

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

  # A STAMP of `widget`'s picture, no shadow, its top left at the drawing pixel `at`, laid on my raster as a drawing
  # lays a stamp into its painting: the picture a stamp lays (StretchableCanvasWdgt.pictureToStampOf: none for a
  # widget not shown, nor for one whose picture lays no pixel), through my funnel told the box it covers
  # (StretchableCanvasWdgt.boxOfImage), by the drawing's own lines (StretchableCanvasWdgt.layImageOn), at the grid
  # pixels a plane unit -- one logical pixel of the picture -- covers on my surface as it stands at the stamp
  # (_gridPixelsPerPlaneUnit), so it lands the size the widget shows then, as a stamp straight into the drawing
  # lands (StretchableCanvasWdgt._paintImage). It reaches my surface with the rest of my stroke, at its release.
  # While my stroke is not open (a hover's instance, a cancelled stroke whose hook runs on) a stamp lays nothing,
  # as every verb of mine then lays nowhere (_layingContext)
  stamp: (widget, at) ->
    return unless @_strokeOpen
    image = StretchableCanvasWdgt.pictureToStampOf widget, noShadow: true
    return unless image?
    scale = @_gridPixelsPerPlaneUnit()
    StretchableCanvasWdgt.layImageOn @_layingContext(StretchableCanvasWdgt.boxOfImage at, image, scale), at, image, scale

  # A PENDING TEXT at the drawing pixel `at`, in the ink and at the pen's size as they stand now, typed in at once,
  # where my surface holds one (a drawing: StretchableCanvasWdgt.openPendingText). A surface that holds none opens
  # nothing: the text tool's stroke there lays nothing, and its mark is destroyed alone at its release (finishAt).
  openPendingText: (at) ->
    @_surface.openPendingText? at, @penSize(), @ink()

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

  # WHAT MY VERBS READ OF MY SURFACE (pixelAt while my stroke is open, fillAt): its whole picture (pictureForMarks
  # asked for no box: on a drawing its painting, in
  # drawing pixels at the pixel ratio), taken at my stroke's first read and kept to its end (_surfacePicture). So a
  # stroke reads its surface as the press found it: never its own ink, which is on my raster until its release, nor
  # what a program painted into the surface since
  _surfacePictureAsFound: ->
    @_surfacePicture ?= @_surface.pictureForMarks()

  # THE CONTEXT MY STROKE LAYS ON: my own raster's, framed in drawing pixels (_myRasterContext), told the box about
  # to be laid, `damage` (none said: my surface's whole grid). The box joins what my stroke has laid (_laidBox),
  # and my raster first comes to hold it (_rasterBoxToHold), in ONE settle round my own growth
  # (_growToHoldNoSettle): a verb lays at event time, inside a hook, and my box is my place on my surface, so the
  # growth is settled where it is made, and only it -- the hook round it runs outside any settle, free to call
  # what settles. Every verb of mine that lays asks here and nowhere else, so a tool's code never asks what it
  # lays on. While my stroke is not open (a hover's instance; a cancelled stroke whose hook runs on) a verb lays
  # nowhere (_contextLayingNowhere).
  _layingContext: (damage) ->
    return @_contextLayingNowhere()  unless @_strokeOpen
    damage ?= new Point(0, 0).extent @drawingExtent()
    @_laidBox = @_laidBox?.merge(damage) ? damage
    box = @_rasterBoxToHold damage
    @_settleLayoutsAfter (=> @_growToHoldNoSettle box)  if box?
    @_myRasterContext()

  # THE GRID PIXELS MY RASTER MUST HOLD before `damage` (a Rectangle of grid pixels counted from my surface's top
  # left) is laid: what it holds and `damage`'s part on my surface's grid together, outward to whole chunks counted
  # from the grid's top left (RASTER_CHUNK), cut at the grid, which is the cut at my surface's edge (my box, which
  # follows it, can reach past that edge: _growToHoldNoSettle). Undefined
  # where it holds them already, and where no part of `damage` lies on the grid: what a verb lays there my surface
  # could never take.
  _rasterBoxToHold: (damage) ->
    grid = @drawingExtent()
    onTheGrid = damage.intersect new Point(0, 0).extent grid
    return undefined  if onTheGrid.isEmpty() or @_rasterBox?.containsRectangle onTheGrid
    wanted = @_rasterBox?.merge(onTheGrid) ? onTheGrid
    chunk = MarkWdgt.RASTER_CHUNK
    new Rectangle chunk * Math.floor(wanted.left() / chunk), chunk * Math.floor(wanted.top() / chunk),
      Math.min(grid.x, chunk * Math.ceil(wanted.right() / chunk)), Math.min(grid.y, chunk * Math.ceil(wanted.bottom() / chunk))

  # MY RASTER MADE AGAIN TO HOLD `box`, a Rectangle of grid pixels counted from where my raster's box is counted:
  # a raster of its extent at the pixel ratio, what I have laid drawn across where it stands (if I laid anything),
  # and `box` my raster's box. The one way my raster changes its box: as my stroke grows (_growToHoldNoSettle) and
  # as I am kept (_cutToWhatILaid).
  _rasterMadeToHold: (box) ->
    raster = HTMLCanvasElement.createOfPhysicalDimensions box.extent().scaleBy ceilPixelRatio
    context = raster.getContext "2d"
    context.drawImage @_raster, (@_rasterBox.left() - box.left()) * ceilPixelRatio, (@_rasterBox.top() - box.top()) * ceilPixelRatio  if @_raster?
    @_raster = raster
    @_rasterContext = context
    @_rasterBox = box
    return

  # MY RASTER COMES TO HOLD `box` (_rasterBoxToHold's answer), inside the settle my funnel opens round me
  # (_layingContext): a raster of its size made, what I have laid drawn across where it stands (_rasterMadeToHold),
  # and my box set to the whole plane units that hold it -- a grid pixel g is the plane unit g times my surface's
  # width over its grid's from its top left, as my surface maps its own (StretchableCanvasWdgt.planePointOf) -- cut
  # at my surface's box. My bounds core records the box, and the settle round me places me there, no smaller than a
  # widget's least extent (Widget.minimumExtent, 5 by 5): a chunk cut at the grid's edge fewer than 5 plane units
  # across leaves my box reaching up to 4 units past my surface's, where my surface clips me (a panel clips its
  # children at its bounds) and what I show holds nothing.
  _growToHoldNoSettle: (box) ->
    @_rasterMadeToHold box
    surface = @_surface
    grid = @drawingExtent()
    left = Math.floor box.left() * surface.width() / grid.x
    top = Math.floor box.top() * surface.height() / grid.y
    right = Math.min surface.width(), Math.ceil box.right() * surface.width() / grid.x
    bottom = Math.min surface.height(), Math.ceil box.bottom() * surface.height() / grid.y
    @_setBoundsNoSettle new Rectangle surface.left() + left, surface.top() + top, surface.left() + right, surface.top() + bottom
    return

  # I AM CUT TO WHAT I LAID, the ending that keeps me (finishAt, on a surface that keeps its marks as widgets): the
  # box my stroke laid (_laidBox) within my surface's grid as it stands now, outward to whole plane units -- on such
  # a surface a grid pixel is a plane unit (PanelWdgt.gridExtentForMarks) -- becomes my box, set in ONE settle round
  # my bounds core; my raster is made again at my box as placed (_rasterMadeToHold; no smaller than a widget's least
  # extent, Widget.minimumExtent), what I laid drawn across where it stands, and it becomes my drawn raster too
  # (CanvasWdgt's drawnRaster): what I show and am hit on once my stroke is closed (_createRefreshOrGetBackBuffer), and
  # what a save and a copy carry. From then on my raster's box, my laid box and my points are counted from my own top
  # left, and my surface's picture as my stroke found it is let go. Where none of my laid box is left on the grid (my
  # surface shrunk under my stroke) I keep nothing: that one settle destroys me instead.
  _cutToWhatILaid: ->
    cut = @_laidBox.intersect(new Point(0, 0).extent @drawingExtent()).spread()
    @_settleLayoutsAfter =>
      if cut.isEmpty() then @_fullDestroyNoSettle() else @_setBoundsNoSettle cut.translateBy @_surface.position()
    return  if @destroyed
    shift = cut.topLeft()
    @_rasterMadeToHold shift.extent @extent()
    @_rasterBox = new Point(0, 0).extent @extent()
    @_laidBox = new Point(0, 0).extent cut.extent()
    @_strokeTrail = ({point: each.point.subtract(shift), run: each.run} for each in @_strokeTrail)
    @_strokeStart = @_strokeStart.subtract shift
    @_previousPoint = @_previousPoint.subtract shift
    @_surfacePicture = undefined
    @drawnRaster = @_raster
    @backBuffer = undefined
    @_changed()
    return

  # MY RASTER'S CONTEXT, framed in grid pixels counted from my surface's top left -- as my surface frames its own
  # painting's (StretchableCanvasWdgt.getContextForPainting: logical pixels at the pixel ratio), shifted to my
  # raster's top left at its box's -- and I am repainted, what I show stale: the context is handed out to be laid
  # on. With no raster (nothing laid has reached my surface's grid), a context that lays nowhere.
  _myRasterContext: ->
    return @_contextLayingNowhere()  unless @_raster?
    @_rasterContext.setTransform 1, 0, 0, 1, -@_rasterBox.left() * ceilPixelRatio, -@_rasterBox.top() * ceilPixelRatio
    @_rasterContext.useLogicalPixelsUntilRestore()
    @_shownIsStale = true
    @_changed()
    @_rasterContext

  # A CONTEXT THAT LAYS NOWHERE: a canvas of one pixel, made for the one verb and shown by no one, what my funnel
  # hands a verb whose paint nothing could take (_layingContext, _myRasterContext)
  _contextLayingNowhere: ->
    HTMLCanvasElement.createOfPhysicalDimensions(new Point 1, 1).getContext "2d"

  # THE GRID PIXELS ONE PLANE UNIT COVERS on my surface, each way (a Point): its grid (drawingExtent) over its extent,
  # both as they stand at the asking, never kept -- a program can resize the drawing, or give it another grid, while
  # my stroke is open. 1 and 1 where a grid pixel is a plane unit. Asked only while my stroke is open, the one time
  # I have a surface: by what I show then (_createRefreshOrGetBackBuffer: my raster itself at 1 and 1, stretched
  # elsewhere) and by my stamp's scale (stamp, which lays nothing on a closed stroke)
  _gridPixelsPerPlaneUnit: ->
    grid = @drawingExtent()
    new Point grid.x / @_surface.width(), grid.y / @_surface.height()

  # WHAT I SHOW (BackBuffer.blitOf paints it), which the pointer's hit test reads too (BackBuffer.isPaintedAt). Once
  # my stroke is closed -- I am kept, a copy of one, or one loaded -- my drawn raster, as any canvas shows it
  # (CanvasWdgt: the canvas a cut made, or a copy or a save carried, wrapped as it stands, at my extent), which asks
  # nothing of a surface: a kept mark has none. While my stroke is open: nothing while I hold no raster. Where a
  # plane unit covers one grid pixel each way on my surface as it stands now (_gridPixelsPerPlaneUnit), my raster
  # itself, whose top left stands at mine (my box is the plane units that hold it), laid on in place, so its shadow
  # twin goes stale whenever it changed (BackBuffer.noteRasterChanged). Elsewhere a buffer of its own at my extent,
  # never my raster -- a buffer kept from a show at 1 and 1 is my raster, and drawing into it would draw my raster
  # over itself -- into which my raster is drawn stretched as my surface shows its grid (_drawMyRasterStretched),
  # again only when my raster changed (_shownIsStale) or the buffer is new. No changes of position or extent are
  # performed in here.
  _createRefreshOrGetBackBuffer: ->
    return super()  unless @_strokeOpen
    return undefined  unless @_raster?
    scale = @_gridPixelsPerPlaneUnit()
    if scale.x is 1 and scale.y is 1
      @backBuffer = new BackBuffer @_raster, @_rasterContext  unless @backBuffer?.canvas is @_raster
      @backBuffer.noteRasterChanged()  if @_shownIsStale
      @_shownIsStale = false
      return @backBuffer
    physical = @extent().scaleBy ceilPixelRatio
    unless @backBuffer? and @backBuffer.canvas isnt @_raster and @backBuffer.canvas.width is physical.x and @backBuffer.canvas.height is physical.y
      canvas = HTMLCanvasElement.createOfPhysicalDimensions physical
      @backBuffer = new BackBuffer canvas, canvas.getContext "2d"
      @_shownIsStale = true
    @_drawMyRasterStretched()  if @_shownIsStale
    @backBuffer

  # MY RASTER DRAWN INTO WHAT I SHOW, stretched as my surface shows its grid: a grid pixel g lands g times my
  # surface's width over its grid's across from my surface's top left -- the number spelled as the surface spells
  # it for its own show and for the tool's feedback (ToolFeedbackWdgt.showFeedback) -- less where my box stands
  # within the surface, and my box cuts it. Only while my stroke is open (_createRefreshOrGetBackBuffer), on a
  # surface that shows its grid scaled: a drawing, which takes my raster as paint, so no kept mark is ever stretched
  _drawMyRasterStretched: ->
    surface = @_surface
    grid = @drawingExtent()
    scaleX = surface.width() / grid.x
    scaleY = surface.height() / grid.y
    context = @backBuffer.canvasContext
    context.setTransform 1, 0, 0, 1, 0, 0
    context.clearRect 0, 0, @backBuffer.canvas.width, @backBuffer.canvas.height
    context.setTransform scaleX, 0, 0, scaleY, (@_rasterBox.left() * scaleX - (@left() - surface.left())) * ceilPixelRatio, (@_rasterBox.top() * scaleY - (@top() - surface.top())) * ceilPixelRatio
    context.drawImage @_raster, 0, 0
    @_shownIsStale = false
    return

  # NO PAPER: a canvas lays its paper under a raster it makes, at a resize too (CanvasWdgt.paperColor), and mine
  # holds what I laid and nothing round it, so what stands under me shows through everywhere my ink is not
  _surfaceFill: ->
    undefined

  # NO BORDER: a panel strokes one round its box (PanelWdgt._surfaceStroke), and mine only holds what I laid
  _surfaceStroke: ->
    undefined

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

  #: printing

  # MY NAME in the product's own words (Widget.colloquialName): the words a person calls my tool by
  # (wordsFor, read off my class's name, as a tool cell's tooltip says them) and "mark" -- "pencil mark", "spray 2
  # mark" -- on a window's title, an inspector's, a row that names me
  colloquialName: ->
    MarkWdgt.wordsFor(@constructor.name) + " mark"
