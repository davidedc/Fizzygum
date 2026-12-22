# A MARK, the widget one stroke of a paint tool makes: one of the tool class the holder of a surface's tool names is
# made at the press or call that opens a stroke on it -- the hand's, at a press on a surface that takes marks
# (ActivePointerWdgt._beginHostedStroke), or a program's (strokeThrough, my static): `new`, then beginOn.
# For my stroke's length I stand on my surface -- the widget that takes marks my stroke is laid on (_surface): a
# drawing, the desktop, a plain panel, a Maker's page being edited -- as its front child, and my stroke lays on my OWN
# raster, through my one funnel (_layingContext): whole pixels of my surface's grid, a raster that grows by whole
# chunks as my stroke reaches past it, my box the plane units that hold it. My stroke ends (finishAt) one of three
# ways: where I laid nothing I am destroyed alone; on a surface that keeps its marks as paint (a drawing) it takes my
# raster into its painting, pixel for pixel, and I am destroyed (StretchableCanvasWdgt.takeAsPaint); on any other I
# am KEPT, a widget standing where I was drawn -- cut to what I laid (_cutToWhatILaid), keeping my STROKE (its
# points, its ink, its pen's size, its seed: what a save and a copy carry), shown from my raster, which is my stroke
# laid again at my box as it stands whenever that raster is made anew (_createRefreshOrGetBackBuffer), taking the
# pointer on my ink and within a press's reach of it (catchesPointerAt, REACH), and content of my surface as every
# widget it holds is, which an empty hand picks up and moves, and selects with a click -- the panel holding me, my
# surface or another, the desktop too, then painting my selection ring outside my box at my place among its children
# (hostOfMySelectionRing), a ring my damage counts as part of my place (drawnAreaAround) -- and a swatch then lays my
# stroke again in its colour
# (setTextColor), a size dot gives me the box my stroke has at its step's size (setPenSizeAtStep). A cancelled
# stroke (abandon) destroys me with nothing of mine taken. A fill and a stamp lay on my raster as every verb of mine
# does (fillAt, stamp: refused where I would be kept), and what my verbs read of my surface (pixelAt, fillAt) is what
# it shows there as each read is made (its pictureForMarks), never my own ink: nothing of my stroke reaches my
# surface before its release, and no picture of it holds my open stroke. A kept mark keeps what its stroke read
# (_reads), so it lays its stroke again with nothing read anew. I hold my stroke's state -- where it began, its last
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
# and `sizes`, the pen's pixels at the size steps a holder may hold (penSize reads it, 1 at least); it writes no
# constructor. A hook speaks my verbs (`@dot`, `@segment`, `@ink()`…), `super` where it builds on a tool, and
# @_surface, the surface, for what no verb says. Holders hold a tool by its class's NAME ("PencilMarkWdgt"),
# which named turns back into the class, so an edit of a tool's code reaches its next stroke through the class
# itself, with nothing told.

class MarkWdgt extends CanvasWdgt

  # I TAKE NO DROPS (a panel takes them): a widget let go over a kept mark lands on what holds us both, my surface
  _acceptsDrops: false
  # NO OPINION ON EDITING AMENITIES (a panel offers them): I hold no edit mode of my own, so a kept mark selected wears
  # the selection outline only where what holds it frames what stands on it -- a page being edited does, and the
  # desktop, which frames no other selection, does for a kept mark (WorldWdgt._widgetBeingEdited); the panel holding
  # me paints it outside my box (hostOfMySelectionRing) -- and a window holding me offers no edit toggle for me
  # (FrameWdgt.offersEditToggle)
  providesAmenitiesForEditing: undefined
  # THE SURFACE MY STROKE OR MY HOVER IS ON: the widget that takes marks (a drawing, the desktop, a plain panel, a
  # Maker's page being edited) I am handed as my stroke opens (beginOn) or as I am asked where I would land
  # (hoverAt), let go as my stroke ends (finishAt): a kept mark holds none. Every verb of mine that lays, reads or
  # shows feedback asks it.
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
  # grid (_cutToWhatILaid), counted as it was laid; and once a size dot gives me another pen's size, what my stroke
  # laid again at that size lays there (setPenSizeAtStep). While my stroke is measured at a size, what that
  # measure has laid so far (_cutOfMyStrokeAtSize).
  _laidBox: undefined
  # MY RASTER, a canvas of whole grid pixels at the pixel ratio, and its context: what my verbs lay on, made at my
  # first lay on my surface's grid and made again, larger, each time my stroke reaches past it
  # (_growToHoldNoSettle); undefined while nothing I laid reached the grid. Once I am kept, a raster of my box
  # holding my stroke: what I laid, at my cut (_cutToWhatILaid), then my stroke laid again each time my raster is
  # made anew (_relayOnMyRaster); undefined in a copy or a loaded mark until its first paint lays it.
  _raster: undefined
  _rasterContext: undefined
  # THE GRID PIXELS MY RASTER HOLDS, counted from my surface's top left: a Rectangle of whole chunks
  # (RASTER_CHUNK) from that top left, cut at my surface's grid. Once I am kept, my made box (_cutToWhatILaid), then,
  # as my stroke is laid again, my extent as it stands from where my carrier lands my box's top left in my made
  # frame (_relayOnMyRaster, _myCarrier): my made box itself at the extent I was cut to.
  _rasterBox: undefined
  # WHAT I SHOW IS STALE: my raster changed since what I show was drawn from it, where I show it stretched
  # (_createRefreshOrGetBackBuffer)
  _shownIsStale: false

  # MY KEPT STROKE: what my stroke was, kept from its press and its release on, so that my raster can be laid again
  # at my box as it stands (_relayOnMyRaster), and what a save and a copy carry of a kept mark. Its points are grid
  # pixels counted from my surface's top left as my stroke was laid -- my MADE FRAME -- never shifted as I am cut or
  # moved, so a tool that reads where it lays (the toothpaste's speckles) lays the same pixels again.
  # EVERY POINT MY STROKE REACHED, in order from the press's: my trail's points (_strokeTrail), kept as I am cut
  # (_cutToWhatILaid); undefined while my stroke is open, on a mark taken as paint and on the hover's instance
  points: undefined
  # THE GRID PIXEL MY STROKE ENDED AT, told to my strokeEnded (finishAt)
  closedAt: undefined
  # THE SEED MY STROKE'S RANDOM SOURCE WAS MADE WITH (beginOn)
  seed: undefined
  # THE INK AND THE PEN'S SIZE MY STROKE IS LAID IN: my holders' at my press (beginOn), a holder's later choice
  # reaching the next stroke. The ink is the one my stroke starts in, and starts in again as it is laid again
  # (_inkNow, which my stroke's own setInk changes from that call on); the size is what penSize answers from then
  # on. Undefined on the hover's instance, whose ink and size are its holders' at each hover
  inkColor: undefined
  penSizeAsMade: undefined
  # THE BOX I WAS CUT TO (_cutToWhatILaid): grid pixels in my made frame, at my extent as I was placed then -- what
  # I laid, widened to a widget's least extent and centred on it where thinner (_keptBoxAround) -- and once a size
  # dot gives me another pen's size, the box my stroke laid again at that size is cut to, by the same cut
  # (setPenSizeAtStep). My stroke is laid again carried from it to my box as it stands (_myCarrier)
  madeBox: undefined
  # THE GRID MY STROKE WAS LAID ON: what drawingExtent answered at my release (_cutToWhatILaid)
  madeGridExtent: undefined
  # WHAT MY STROKE READ OF MY SURFACE, KEYED BY THE PLACE of the hook that read it: at the place's index, that hook's
  # reads in the order it made them -- a colour pixelAt answered, a region fillAt flooded ({runs, ratio}: its runs,
  # PictureFlood.runs, and the pixel ratio they were read at). A hook's place is its point's in my points and my
  # release's after them (points ++ [closedAt]): strokeBegan's 0, each strokeMoved its point's index, strokeEnded my
  # points' count. What each read answers again, read for read within its hook, as my stroke is laid again (_readAgain),
  # so a hook the laying again skips (a point that lands on the last one, _strokeReaches) skips its own reads alone.
  # Kept as plain arrays and objects, the runs one flat array of numbers, so a save and a copy carry them. Undefined
  # where my stroke read none, and on a drawing, which takes my stroke as paint
  _reads: undefined
  # THE PAPER MY STROKE READ (paper, while my stroke was open: an eraser's cover, a toothpaste's shine), the last one
  # it read; undefined where my stroke read none, and then what holds me never has my stroke laid again for its paper
  paperAsMade: undefined
  # THE PAPER MY RASTER WAS LAID WITH: at my cut the one my stroke read (paperAsMade), then the one each laying again
  # took from what holds me (_containersPaper). Where what holds me hands another, my raster is laid again
  # (_myRasterStands)
  _paperLaidWith: undefined
  # THE PHASE MY RASTER WAS LAID AT on that paper (Paper.phaseAt, a Point): at my cut my place's on my surface, then
  # the one each laying again took from where I stand (_containersPhase). A move never lays me again: the phase I was
  # laid at travels with me, as all I show does (_myRasterStands)
  _phaseLaidAt: undefined
  # AM I LAYING MY STROKE AGAIN (_layMyStrokeAgainThrough: on my raster, _relayOnMyRaster, or measuring it at a
  # size, _cutOfMyStrokeAtSize): while I am, my verbs lay on my raster -- or, measured, nowhere -- and tell no damage,
  # grow nothing and settle nothing, my feedback verbs do nothing, my choosing verbs change no one's choice, and what
  # my stroke read is answered as my stroke read it
  _relaying: false
  # THE PLACE OF THE HOOK RUNNING (_hookRunsAt), in my points and my release's after them: what my stroke's reads
  # are kept under and answered from (_reads); undefined before my first hook
  _hookPlace: undefined
  # HOW MANY READS THE HOOK RUNNING HAS MADE as my stroke is laid again: the number, within that hook's place, of the
  # read it is answered next (_readAgain)
  _readsInThisHook: 0
  # THE PEN'S SIZE MY STROKE IS MEASURED AT (_cutOfMyStrokeAtSize): while it is laid again to find the box it lays at
  # that size, what penSize answers, and my verbs lay nowhere, each box they tell my funnel joined to what the
  # measure has laid (_layingContext); undefined otherwise
  _sizeMeasured: undefined
  # THE GRID MY STROKE WAS LAID ON, CARRIED by my carrier as my points are (_myCarrier): what drawingExtent answers
  # while my stroke is laid again, and where what it lays is cut (_cutAtTheGrid)
  _gridCarried: undefined
  # THE SCALE my made frame is carried by while my stroke is laid again (_myCarrier's, a Point; 1 and 1 where it is
  # measured at a size, _cutOfMyStrokeAtSize): what a kept fill lays its runs at (fillAt)
  _scaleCarried: undefined
  # THE INK MY STROKE PAINTS IN NOW, what ink answers while my stroke is open and while it is laid again: my press's
  # (inkColor) as it opens (beginOn) and as it is laid again (_relayOnMyRaster), then each ink my stroke's own
  # setInk sets, in the order my hooks set it, so a laying again paints each part in the ink it was laid in;
  # undefined once my stroke is closed and once it is laid
  _inkNow: undefined
  # MY REACH MASK, what the pointer's hit test reads of a kept mark (_reachAt): a byte per plane unit of my box, row
  # by row from my top left -- 2 on my ink, 1 where the unit's centre lies within REACH of the centre of a unit of
  # ink, 0 elsewhere -- made from ONE read of my raster at the first hit test that asks after it is laid
  # (_reachMaskOfMyRaster), and let go with it (_letMyRasterGo): a hit test reads a byte, never my raster. Undefined
  # until then, and on a mark keeping no stroke
  _reachMask: undefined

  # A stroke's moment: neither a copy nor a save carries it (an open mark is left out of both whole:
  # isLeftOutOfCopiesAndSaves), and a kept mark's raster is no content of it: a copy or a loaded mark lays its kept
  # stroke again at its first paint (_createRefreshOrGetBackBuffer)
  @serializationTransients: ["_surface", "_previousPoint", "_strokeStart", "_strokeLength", "_strokeTrail", "_random", "_hoverPoint", "_strokeOpen", "_laidBox", "_raster", "_rasterContext", "_rasterBox", "_shownIsStale", "_paperLaidWith", "_phaseLaidAt", "_relaying", "_hookPlace", "_readsInThisHook", "_sizeMeasured", "_gridCarried", "_scaleCarried", "_inkNow", "_reachMask"]
  @copyTransients: ["_surface", "_previousPoint", "_strokeStart", "_strokeLength", "_strokeTrail", "_random", "_hoverPoint", "_strokeOpen", "_laidBox", "_raster", "_rasterContext", "_rasterBox", "_shownIsStale", "_paperLaidWith", "_phaseLaidAt", "_relaying", "_hookPlace", "_readsInThisHook", "_sizeMeasured", "_gridCarried", "_scaleCarried", "_inkNow", "_reachMask"]

  # THE CHUNK MY RASTER GROWS BY, in grid pixels a side: a raster made again at each pixel a stroke reaches would be
  # made again at nearly every move, one the size of my surface's grid would cost by the surface, not the stroke
  @RASTER_CHUNK: 64

  # A PRESS'S REACH ROUND A KEPT MARK'S INK, in plane units: a press inside my box on a plane unit whose centre lies
  # this near the centre of a unit of my ink, or nearer, takes me (catchesPointerAt), so a line one unit thin is taken
  # by a press beside it, a finger's as a mouse's: the same geometry for both
  @REACH: 3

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

  # WOULD A STROKE OF MINE PRESSED AT `planePoint` ON `surface` READ TEXT WHOSE LETTERS ARE NOT IN YET? Asked by a
  # press before the world processes it, on a SWCanvas page (ActivePointerWdgt.pressWouldBakeColdText). Only a class
  # whose strokes read their surface (readsItsSurface: the fill's, the picker's, a person's own tool that says so)
  # has anything to wait for: what such a stroke reads it keeps for good (_reads, a kept fill's region). Asked of a
  # TRIAL read, as a stamp's question asks a trial picture (ActivePointerWdgt._wouldBakeColdText): the surface's
  # picture of the box a stroke's first read takes there -- the chunk holding the pressed grid pixel (_chunkHolding,
  # the flood's first box, which holds the picker's one pixel) -- so a text never painted yet (made or restyled in
  # the cycle of the press, a call's in the step of the press) asks there for any atlas it lacks; then letters not in
  # yet anywhere (world.anyTextDirty: an atlas in flight, or one landed whose repaint is not applied) make the press
  # wait. A trial reads a chunk, never the whole surface. A paint that throws in it is a paint error like any other
  # (WorldWdgt.notePaintError), and the press looks again next cycle. Every tool class carries this static, a copy,
  # so `@` is the tool class in reach.
  @pressWouldReadColdText: (surface, planePoint) ->
    return false  unless @prototype.readsItsSurface is true
    box = MarkWdgt._chunkHolding MarkWdgt._gridPointOn(surface, planePoint), surface.gridExtentForMarks()
    try
      surface.pictureForMarks box  unless box.isEmpty()
    catch err
      world.notePaintError err
      return true
    world.anyTextDirty()

  # THE GRID PIXEL UNDER `planePoint`, a point in `surface`'s plane: the surface's own mapping where it has one (a
  # drawing's, shown at any size over its grid: StretchableCanvasWdgt.drawingPointAt), else the plane unit the point
  # falls in, counted from the surface's top left, for a surface whose grid pixels are its plane units. The one rule
  # every point of a stroke and of a hover is taken by (_gridPointOf), and a press's trial read (pressWouldReadColdText)
  @_gridPointOn: (surface, planePoint) ->
    return surface.drawingPointAt planePoint  if surface.drawingPointAt?
    new Point Math.floor(planePoint.x - surface.left()), Math.floor(planePoint.y - surface.top())

  # THE CHUNK HOLDING the grid pixel `at` (RASTER_CHUNK a side, counted from the grid's top left), cut at a grid of
  # `gridExtent`: empty where `at` lies off it. The first box a flood reads (_floodGrowingFrom), and a press's trial
  # read (pressWouldReadColdText)
  @_chunkHolding: (at, gridExtent) ->
    chunk = MarkWdgt.RASTER_CHUNK
    left = chunk * Math.floor at.x / chunk
    top = chunk * Math.floor at.y / chunk
    new Rectangle(left, top, left + chunk, top + chunk).intersect new Point(0, 0).extent gridExtent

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
  # strokeBegan. The seed, the ink and the pen's size my holders hold now are my stroke's, kept (seed, inkColor,
  # penSizeAsMade). My stroke is open before its strokeBegan runs, so a strokeBegan that throws does so with my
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
    @seed = surface.nextStrokeSeed?() ? MarkWdgt.seedOfAStrokeAt pressedPixel
    @inkColor = @_choiceToPaintWith "ink"
    @_inkNow = @inkColor
    @penSizeAsMade = @_heldPenSize()
    @_strokeOpensAt pressedPixel, @seed
    return

  # MY STROKE REACHES `planePoint` (a pressed move of the hand's stroke, a call's next point), at its grid pixel
  # (_gridPointOf, _strokeReaches)
  goTo: (planePoint) ->
    @_strokeReaches @_gridPointOf planePoint
    return

  # MY STROKE ENDS at `planePoint` (the hand's release, a call's last point: strokeThrough), its grid pixel kept
  # (closedAt): my feedback goes -- a shape's preview never outlives the stroke that paints it, nor waits for a move
  # that, under a finger, never comes -- then my strokeEnded runs at that pixel, at the place after my trail's points
  # (_hookRunsAt), and whatever the hook did, my stroke has one of three endings: where I laid nothing on my
  # surface's grid (no raster) I am destroyed alone; where my surface keeps marks as paint (keepsMarksAsPaint: a
  # drawing), it takes my raster into its painting and destroys me (StretchableCanvasWdgt.takeAsPaint, one step of
  # its history); else I am KEPT, cut to what I laid (_cutToWhatILaid, which destroys me instead where none of it is
  # left on the grid). A mark destroyed already has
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
    @closedAt = point
    surface = @_surface
    try
      @clearPreview()
      @_hookRunsAt @_strokeTrail?.length ? 0
      @strokeEnded? point
    finally
      unless @destroyed
        if !@_raster? then @fullDestroy()
        else if surface.keepsMarksAsPaint() then surface.takeAsPaint @
        else @_cutToWhatILaid()
      @_surface = undefined
      @_strokeOpen = false
      @_inkNow = undefined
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
  # the raster of my box (_cutToWhatILaid, _relayOnMyRaster); undefined in a copy or a loaded mark until its first
  # paint lays its stroke again.
  strokeRaster: ->
    @_raster

  # THE GRID PIXEL MY RASTER'S TOP LEFT STANDS ON, counted from my surface's top left, for the surface that takes
  # me as paint; once I am kept, my made box's top left, counted as my stroke was laid (_cutToWhatILaid), and where
  # my stroke is laid again at another extent, where my carrier lands my box's top left (_relayOnMyRaster); undefined
  # where I hold no raster
  strokeRasterOrigin: ->
    @_rasterBox?.topLeft()

  # THE BOX MY STROKE HAS LAID, in grid pixels counted from my surface's top left (_laidBox: every box my verbs told
  # my funnel), for the surface that takes me as paint: the drawing pixels my raster changes there, where my raster
  # is up to a chunk wider and transparent past it. Once I am kept, what of it is left on my surface's grid, counted
  # as it was laid (_cutToWhatILaid), and after a size dot what my stroke lays there at its size (setPenSizeAtStep).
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
  # while I lay. Once I am kept it lands on my ink and within a press's reach of it (REACH), inside my box
  # (_reachAt): a pencil line one unit thin is taken by a press beside it, a finger's as a mouse's. Off my ink my
  # claim is loose (yieldsPointerAt). A closed mark keeping no stroke is hit as a canvas is, pixel by pixel
  # (CanvasAppearance: on its paint alone).
  catchesPointerAt: (aPoint) ->
    return false  if @_strokeOpen
    return super aPoint  unless @points?
    @_reachAt(aPoint) isnt 0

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
  # never of a stroke's. Each hover asks afresh: my random source is let go first, so what a hovered hook draws from
  # it never depends on how many hovers came before, and what it reads of my surface is read as the surface stands
  # (pixelAt).
  hoverAt: (surface, planePoint) ->
    @_surface = surface
    @_random = undefined
    @_hoverPoint = @_gridPointOf planePoint
    @hovered? @_hoverPoint
    return

  # MY STROKE OPENS at the drawing pixel `point` (beginOn, once I stand on the drawing; _relayOnMyRaster, as my kept
  # stroke is laid again), its random source seeded with `seed`: it starts at that pixel with no length run yet, its
  # trail that pixel alone, then my strokeBegan runs there, where I have one, at the first place (_hookRunsAt 0)
  _strokeOpensAt: (point, seed) ->
    @_previousPoint = point
    @_strokeStart = point
    @_strokeLength = 0
    @_strokeTrail = [{point, run: 0}]
    @_random = new SeededRandom seed
    @_hookRunsAt 0
    @strokeBegan? point
    return

  # MY STROKE REACHES `point` (goTo; _relayOnMyRaster): it joins my trail, my feedback goes, my
  # strokeMoved runs at its pixel, then my length takes in the step from my last point, and the pixel
  # becomes my last point. The hook runs at `place` (_hookRunsAt): as my stroke lays, the index the point takes in
  # my trail, which my kept points are; as it is laid again, the index of the point in my kept points, which the
  # laying again names (_layMyStrokeAgainThrough).
  #   strokeMoved is told when the point CHANGES: a move mapping to my last point does nothing. A
  # pointer can send a pressed move at a standing position many times over, so without this a stroke held
  # still would lay its segment again and again -- unseen in an opaque ink, a translucent one darkening
  # once per move. Paint is a function of where the pointer goes, never of how often it says so: a tool held
  # still paints once.
  _strokeReaches: (point, place = @_strokeTrail.length) ->
    return if @_previousPoint.equals point
    step = @_previousPoint.distanceTo point
    @_strokeTrail.push {point, run: @_strokeLength + step}
    @clearPreview()
    @_hookRunsAt place
    @strokeMoved? point
    @_strokeLength += step
    @_previousPoint = point
    return

  # A HOOK OF MINE RUNS AT `place`, its point's index in my points and my release's after them: what it reads is
  # kept under that place as my stroke lays, and answered from it as my stroke is laid again, from its first read
  # (_hookPlace, _readsInThisHook)
  _hookRunsAt: (place) ->
    @_hookPlace = place
    @_readsInThisHook = 0
    return

  # THE GRID PIXEL UNDER `planePoint`, a point in my surface's plane (MarkWdgt._gridPointOn, told my surface): the one
  # rule every point of my stroke and of my hover is taken by (beginOn, goTo, finishAt, hoverAt).
  _gridPointOf: (planePoint) ->
    MarkWdgt._gridPointOn @_surface, planePoint

  #: paint verbs

  # THE INK TO PAINT WITH: while my stroke is open or laid again, the one it paints in now (_inkNow: its press's,
  # then each one its own setInk set); once it is closed, its press's (inkColor); on the hover's instance, which
  # opens no stroke, the one my nearest holder of the ink holds, else the person's (_choiceToPaintWith), read at
  # every use
  ink: ->
    @_inkNow ? @inkColor ? @_choiceToPaintWith "ink"

  # THE PEN'S SIZE, in drawing pixels: my stroke's, the size my holders held at its press (penSizeAsMade), and as my
  # stroke is laid again that size followed by my box (_penSizeAtMyBox), or the size it is measured at
  # (_sizeMeasured); on the hover's instance, which opens no stroke, the size my holders hold at each use
  # (_heldPenSize)
  penSize: ->
    return @_sizeMeasured ? @_penSizeAtMyBox()  if @_relaying
    @penSizeAsMade ? @_heldPenSize()

  # THE DRAWING'S PAPER, as my surface hands it to its marks, a Paper: the background it is shown on
  # (StretchableCanvasWdgt.paperForMarks; off a drawing the fill the surface is shown with, PanelWdgt.paperForMarks,
  # and on the desktop that fill under its wallpaper's pattern, WorldWdgt.paperForMarks): what an eraser paints with.
  # Handed to a verb as its ink, it is laid as that background, where the verb lays (_layInkOver). Read by my open
  # stroke, it is kept (paperAsMade); as my stroke is laid again, the paper my raster is laid with, what holds me
  # then hands (_paperLaidWith)
  paper: ->
    return @_paperLaidWith  if @_relaying
    paper = @_surface.paperForMarks()
    @paperAsMade = paper  if @_strokeOpen
    paper

  # MY STROKE'S LAST POINT (_previousPoint): the press's pixel during strokeBegan, the point before
  # this one during strokeMoved
  previousPoint: ->
    @_previousPoint

  # THE INK becomes `color` (a Color; a paper, the colour of its ground; undefined changes nothing): the one my
  # stroke paints in now (_inkNow), while it is open and while it is laid again, so it paints on in `color`; and the
  # one my nearest holder of the ink holds, for the strokes to come, but never as my stroke is laid again: a laying
  # again changes no one's choice. On the hover's instance, the holder's alone.
  setInk: (color) ->
    return unless color?
    color = color.color  if color.paintBackgroundInto?
    @_holderOf("ink").holdDrawingChoice "ink", color  unless @_relaying
    @_inkNow = color  if @_strokeOpen or @_relaying
    return

  # THE TOOL my nearest holder of the tool held before this one (previousDrawingTool) is held again, if any; nothing
  # as my stroke is laid again
  armPreviousTool: ->
    return  if @_relaying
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
  # drawing the surface's extent, PanelWdgt.gridExtentForMarks), never my own box, which grows as I lay. As my stroke
  # is laid again, the grid it was laid on carried as its points are (_gridCarried), so a tool finds its points
  # against it where my stroke found them
  drawingExtent: ->
    return @_gridCarried  if @_relaying
    @_surface.gridExtentForMarks()

  # THE NEXT NUMBER, in [0, 1), from my stroke's seeded source (_random), so the same strokes draw the same. A
  # stroke's source is made as it opens (_strokeOpensAt), so the one instance that makes it here is a hover's
  # (hoverAt lets it go at each hover): seeded with my surface's count of strokes as it stands (a drawing's
  # strokesBegun), else, on a surface that counts none, with the number of the grid pixel the hover is at
  # (seedOfAStrokeAt, _hoverPoint)
  random: ->
    @_random ?= new SeededRandom(@_surface.strokesBegun ? MarkWdgt.seedOfAStrokeAt @_hoverPoint)
    @_random.next()

  # THE COLOUR of the drawing pixel `at` as my surface shows it there, never in my own ink: a Color, the one pixel
  # asked of my surface as it stands (its pictureForMarks told the one-pixel box at `at`: on a drawing its painting,
  # elsewhere what a person sees of its plane, StretchableCanvasWdgt.pictureForMarks, PanelWdgt.pictureForMarks),
  # built from its bytes as a raster's pixel is read (BackBuffer.colorOfImageBytes), so on a drawing it is the colour
  # the drawing's own read of that pixel answers (StretchableCanvasWdgt.paintingColorAt); undefined off the grid (a
  # point left of it or above it included). The one read, my open stroke's and a hover's alike (a hover's instance,
  # hoverAt, at every move over the surface): one pixel, never the whole surface. Read with no step, and laying
  # nothing. What it answers my open stroke is kept (_keepRead), and as my stroke is laid again it answers that again,
  # read for read within its hook, whatever `at` is (_readAgain)
  pixelAt: (at) ->
    return @_readAgain()  if @_relaying
    onePixel = @_surface.pictureForMarks at.extent new Point 1, 1  unless at.x < 0 or at.y < 0
    color = BackBuffer.colorOfImageBytes onePixel.data, 0  if onePixel?
    @_keepRead color  if @_strokeOpen
    color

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
    @_layInkOver (new Rectangle left, top, right + 1, bottom + 1), ink, (context, fill) ->
      context.fillStyle = fill.toString()
      for each in pixels
        x = Math.floor each.x
        y = Math.floor each.y
        index = (y - top) * across + x - left
        continue if laid[index]
        laid[index] = 1
        context.fillRect x, y, 1, 1
      return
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
    @_layInkOver @_nibBoxOver([from, to], @_wholeSize size), ink, (context, fill) =>
      @_laySegment context, from, to, fill, size

  # `density` DOTS of `ink`, each one drawing pixel, at whole offsets inside the disc of `radius` around `at`
  # (offsets drawn from random, each one outside the disc drawn again; a puff takes at most four tries for
  # each of its dots, 4 x density in all, so a puff whose tries run out lays fewer)
  sprayAt: (at, ink, radius, density) ->
    radius = Math.max 0, Math.round radius
    x = Math.floor at.x
    y = Math.floor at.y
    @_layInkOver (new Rectangle x - radius, y - radius, x + radius + 1, y + radius + 1), ink, (context, fill) =>
      context.fillStyle = fill.toString()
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
    return

  # FILL with `ink` the region joined to the drawing pixel `at` whose colour is within `tolerance` of its own, as my
  # surface shows it (its pictureForMarks, read in the boxes the flood grows through: _floodGrowingFrom): the region
  # its flood takes (PictureFlood, in the picture's own pixels: side by side and above and below, never corner to
  # corner), laid on my raster through my funnel told the box of drawing pixels it covers (_layingContext,
  # PictureFlood.gridBox), each of its runs one fillRect in the picture's own pixels (PictureFlood.layOn, at 1 and 1),
  # so a translucent ink composites over the region once. Off the grid, or where the flood takes nothing, nothing is
  # laid, and a stroke that laid nothing else is destroyed at its release (finishAt). The region is a read of my
  # surface: its runs, with the pixel ratio they were read at, are kept (_keepRead), and as my stroke is laid again
  # they are what is laid, nothing flooded and no surface asked (_readAgain) -- at my carried scale times the pixel
  # ratio as it stands over the one they were read at (_scaleCarried), each run's edges at the nearest device pixel.
  fillAt: (at, ink, tolerance = 64) ->
    if @_relaying
      read = @_readAgain()
      runs = read?.runs ? []
      scale = @_scaleCarried.scaleBy ceilPixelRatio / read.ratio  if runs.length > 0
    else
      runs = @_floodGrowingFrom(at, tolerance)?.runs() ? []
      @_keepRead {runs, ratio: ceilPixelRatio}  if @_strokeOpen
      scale = new Point 1, 1
    return  if runs.length is 0
    @_layInkOver PictureFlood.gridBox(runs, scale), ink, (context, fill) ->
      PictureFlood.layOn context, runs, fill, scale
    return

  # A SHAPE of `ink` from `from` to `to`, both included: a line, or a rectangle / ellipse / roundedRectangle
  # in their box, filled, or a ring `size` thick inside it (_shapeRuns)
  shape: (kind, from, to, ink, size, filled) ->
    return @segment from, to, ink, size  if kind is "line"
    box = @_nibBoxOver [from, to], 1
    runs = @_shapeRuns kind, box, size, filled
    @_layInkOver box, ink, (context, fill) =>
      @_layRuns context, runs, box, fill

  # A POLYGON of `ink` through `points`: its closed outline of segments `size` across, or its inside, filled
  polygon: (points, ink, size, filled) ->
    return if points.length is 0
    damage = @_nibBoxOver points, (if filled then 1 else @_wholeSize size)
    @_layInkOver damage, ink, (context, fill) =>
      @_layPolygon context, points, fill, size, filled

  # A STAMP of `widget`'s picture, no shadow, its top left at the drawing pixel `at`, laid on my raster as a drawing
  # lays a stamp into its painting: the picture a stamp lays (StretchableCanvasWdgt.pictureToStampOf: none for a
  # widget not shown, nor for one whose picture lays no pixel), through my funnel told the box it covers
  # (StretchableCanvasWdgt.boxOfImage), by the drawing's own lines (StretchableCanvasWdgt.layImageOn), at the grid
  # pixels a plane unit -- one logical pixel of the picture -- covers on my surface as it stands at the stamp
  # (_gridPixelsPerPlaneUnit), so it lands the size the widget shows then, as a stamp straight into the drawing
  # lands (StretchableCanvasWdgt._paintImage). It reaches my surface with the rest of my stroke, at its release.
  # REFUSED, by a thrown Refusal, where my surface keeps its marks as widgets (keepsMarksAsPaint answering false):
  # a kept mark keeps no picture to lay again, so a hook that stamps there throws at my stroke, and throws again
  # where my stroke is laid again (_relayOnMyRaster). While my stroke is not open (a hover's instance, a cancelled
  # stroke whose hook runs on) a stamp lays nothing, as every verb of mine then lays nowhere (_layingContext)
  stamp: (widget, at) ->
    throw new Refusal "A stamp is laid\non a drawing"  if @_relaying or (@_strokeOpen and !@_surface.keepsMarksAsPaint())
    return unless @_strokeOpen
    image = StretchableCanvasWdgt.pictureToStampOf widget, noShadow: true
    return unless image?
    scale = @_gridPixelsPerPlaneUnit()
    StretchableCanvasWdgt.layImageOn @_layingContext(StretchableCanvasWdgt.boxOfImage at, image, scale), at, image, scale

  # A TEXT at the grid pixel `at`, in the ink and at the pen's size as they stand now, typed in at once, opened by my
  # surface: a drawing holds it PENDING until a stroke stamps it into its painting
  # (StretchableCanvasWdgt.openPendingText), any other surface -- the desktop, a panel, a page being edited -- holds
  # it as a text that stays (PanelWdgt.openPendingText). Either goes if its edit ends with it empty. My own stroke
  # lays nothing, so my mark is destroyed alone at its release (finishAt). A surface that opens none (asked through
  # ?()) opens nothing. Nothing as my stroke is laid again.
  openPendingText: (at) ->
    return  if @_relaying
    @_surface.openPendingText? at, @penSize(), @ink()

  # THE OUTLINE OF THE NIB `size` pixels across, centred on the drawing pixel `at`, declared as the tool's feedback
  # on my drawing (WorldWdgt.toolFeedbackDeclared: the box the nib covers, and the paint that lays the outline) in
  # the preview role (Theme.paintPreviewOutline): the nib's pixels that touch a pixel outside it, side by side or
  # above and below (the whole nib, for a nib 2 pixels across or less). It replaces the feedback declared before
  # it; the drawing is never touched. Nothing as my stroke is laid again, as for each preview of mine.
  previewDot: (at, size) ->
    return  if @_relaying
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
    return  if @_relaying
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
    return  if @_relaying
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
  # world's reconcile takes its widget away before the next paint. Nothing as my stroke is laid again: the feedback
  # then declared is another stroke's or a hover's, never mine
  clearPreview: ->
    world.toolFeedbackDeclared = undefined  unless @_relaying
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

  # THE PEN'S SIZE MY HOLDERS HOLD, in drawing pixels: my pen's size (_penSizeAtStep) at the size step my nearest
  # holder of the step holds, else the person's (_choiceToPaintWith, from 1). What my stroke is laid in from its press
  # (beginOn: penSizeAsMade), and what a hover is shown at (penSize)
  _heldPenSize: ->
    @_penSizeAtStep @_choiceToPaintWith "sizeStep"

  #: drawing

  # A READ MY OPEN STROKE MADE OF MY SURFACE (`read`: what pixelAt answered, the runs and ratio fillAt flooded), kept
  # under the place of the hook that made it (_hookPlace), after that hook's reads before it (_reads) -- where my
  # surface keeps its marks as widgets: a drawing takes my stroke as paint, and nothing of mine is laid again
  _keepRead: (read) ->
    return  if @_surface.keepsMarksAsPaint()
    ((@_reads ?= [])[@_hookPlace] ?= []).push read
    return

  # THE READ MY STROKE MADE NEXT IN THE HOOK RUNNING, as my stroke is laid again: the one kept under the hook's
  # place (_hookPlace) with the number of the reads the hook has made so far (_readsInThisHook, counted on), so each
  # read answers what it answered my stroke whatever hooks the laying again skips; undefined where none was kept
  _readAgain: ->
    @_reads?[@_hookPlace]?[@_readsInThisHook++]

  # THE FLOOD FROM `at` (a drawing pixel) within `tolerance`, over as much of my surface's picture as its region
  # needs (fillAt's): first the chunk of my raster's chunks holding `at`, cut at my surface's grid (_chunkHolding),
  # read (pictureForMarks told that box) and flooded; then, while the region reaches a
  # side of the box that is not the grid's own edge, each such side moved out by the box's own size that way, out to
  # a whole chunk and cut at the grid, and the box read and flooded again from scratch -- so a side keeps doubling the
  # box its way until the region stops short of it or the grid's edge stops it: the whole grid at most, in as many
  # steps as doublings take a chunk to the grid. A region joined side by side that reaches no side of its box but the
  # grid's is the whole region the whole picture would give (a path out of the box leaves it through a pixel on its
  # side the region holds), so its runs are the whole picture's. A small region reads a chunk, never the whole
  # surface. Undefined where `at` lies off the grid (nothing to read there).
  _floodGrowingFrom: (at, tolerance) ->
    extent = @drawingExtent()
    grid = new Point(0, 0).extent extent
    chunk = MarkWdgt.RASTER_CHUNK
    box = MarkWdgt._chunkHolding at, extent
    loop
      picture = @_surface.pictureForMarks box  unless box.isEmpty()
      return undefined  unless picture?
      flood = new PictureFlood picture, at, tolerance, box.topLeft()
      reached = flood.sidesReached()
      grown = new Rectangle(
        (if reached.left then chunk * Math.floor((box.left() - box.width()) / chunk) else box.left()),
        (if reached.top then chunk * Math.floor((box.top() - box.height()) / chunk) else box.top()),
        (if reached.right then chunk * Math.ceil((box.right() + box.width()) / chunk) else box.right()),
        (if reached.bottom then chunk * Math.ceil((box.bottom() + box.height()) / chunk) else box.bottom())
      ).intersect grid
      return flood  if grown.equals box
      box = grown

  # THE CONTEXT MY STROKE LAYS ON: my own raster's, framed in drawing pixels (_myRasterContext), told the box about
  # to be laid, `damage` (none said: my surface's whole grid). The box joins what my stroke has laid (_laidBox),
  # and my raster first comes to hold it (_rasterBoxToHold), in ONE settle round my own growth
  # (_growToHoldNoSettle): a verb lays at event time, inside a hook, and my box is my place on my surface, so the
  # growth is settled where it is made, and only it -- the hook round it runs outside any settle, free to call
  # what settles. Every verb of mine that lays asks here and nowhere else (one that lays an ink through _layInkOver),
  # so a tool's code never asks what it lays on. As my stroke is laid again, my raster's context framed in my made
  # frame carried (_myRasterFramed), with no box joined, no growth, no settle and no damage told: my raster is being
  # made inside a paint or a hit test
  # (_relayOnMyRaster). As my stroke is MEASURED at a size (_sizeMeasured, _cutOfMyStrokeAtSize), the box joins what
  # the measure has laid as an open stroke's does, and the verb lays nowhere: nothing grows, settles or is damaged.
  # While my stroke is not open (a hover's instance; a cancelled stroke whose hook runs on) a verb lays nowhere
  # (_contextLayingNowhere).
  _layingContext: (damage) ->
    return @_myRasterFramed()  if @_relaying and !@_sizeMeasured?
    return @_contextLayingNowhere()  unless @_strokeOpen or @_sizeMeasured?
    damage ?= new Point(0, 0).extent @drawingExtent()
    @_laidBox = @_laidBox?.merge(damage) ? damage
    return @_contextLayingNowhere()  if @_sizeMeasured?
    box = @_rasterBoxToHold damage
    @_settleLayoutsAfter (=> @_growToHoldNoSettle box)  if box?
    @_myRasterContext()

  # `laying` RUN on my funnel's context told `damage` (_layingContext), with `ink`: the one road every verb of mine
  # that lays an ink takes, and the one place where the ink decides how it is laid. `laying` is told a context and
  # what to fill with, and fills as the verb fills. A colour: my funnel's context and the ink itself. A paper
  # (paper), on my raster: laid as its background where the laying covers (_layPaperOver), one composite a laying;
  # where my funnel lays nowhere, the paper itself, filled as its ground (Paper.toString), which no one sees.
  _layInkOver: (damage, ink, laying) ->
    # settling-call-sanctioned: my verbs are my only callers, run by my tool's hooks as my stroke opens, moves and
    #   ends, at event time, outside any settle or pass: my funnel's one settle round my own growth is the point, as
    #   when a verb asks it itself; laid again or measured, my funnel settles nothing
    context = @_layingContext damage
    return laying context, ink  unless ink.paintBackgroundInto? and context is @_rasterContext
    @_layPaperOver damage, ink, laying

  # `paper` LAID WHERE `laying` COVERS, on my raster (_layInkOver), over the device pixels of my raster `damage`
  # reaches (a box of grid pixels, my funnel's): the laying run once, its fills a COVER on a scratch canvas of those
  # pixels framed exactly as my raster is (_myRasterFramed), filled opaque whatever the paper, so the paper lays one
  # layer where it covers; the paper's background painted on a second scratch of the same pixels, in DEVICE pixels,
  # anchored where the paper's tile starts for my raster (_phaseOfMyRaster), and cut to the cover (destination-in);
  # that drawn onto my raster at those whole device pixels, and my raster's context framed again. Where `damage`
  # reaches none of my raster, the laying runs on a context that lays nowhere, so a laying that draws from random
  # draws as it draws everywhere.
  _layPaperOver: (damage, paper, laying) ->
    corner = @_rasterBox.topLeft()
    pixels = new Rectangle(
      Math.floor((damage.left() - corner.x) * ceilPixelRatio), Math.floor((damage.top() - corner.y) * ceilPixelRatio),
      Math.ceil((damage.right() - corner.x) * ceilPixelRatio), Math.ceil((damage.bottom() - corner.y) * ceilPixelRatio)
    ).intersect new Rectangle 0, 0, @_raster.width, @_raster.height
    if pixels.isEmpty()
      laying @_contextLayingNowhere(), paper
      return
    cover = HTMLCanvasElement.createOfPhysicalDimensions pixels.extent()
    coverContext = cover.getContext "2d"
    coverContext.setTransform 1, 0, 0, 1, -corner.x * ceilPixelRatio - pixels.left(), -corner.y * ceilPixelRatio - pixels.top()
    coverContext.useLogicalPixelsUntilRestore()
    laying coverContext, Color.BLACK
    background = HTMLCanvasElement.createOfPhysicalDimensions pixels.extent()
    backgroundContext = background.getContext "2d"
    phase = @_phaseOfMyRaster paper
    paper.paintBackgroundInto backgroundContext, (new Rectangle 0, 0, pixels.width(), pixels.height()),
      new Point -phase.x * ceilPixelRatio - pixels.left(), -phase.y * ceilPixelRatio - pixels.top()
    backgroundContext.globalCompositeOperation = "destination-in"
    backgroundContext.drawImage cover, 0, 0
    @_rasterContext.setTransform 1, 0, 0, 1, 0, 0
    @_rasterContext.drawImage background, pixels.left(), pixels.top()
    @_myRasterFramed()
    return

  # THE PHASE `paper`'s TILE STARTS AT for my raster (Paper.phaseAt), a Point of plane units: its top left's from the
  # top left of what hands the paper. While my stroke is open, my surface's: my raster's box's top left, counted in
  # grid pixels from my surface's top left (on the desktop, the one surface wearing a pattern, a grid pixel is a
  # plane unit). As my stroke is laid again, the phase it is laid again at, from where I stand (_phaseLaidAt).
  _phaseOfMyRaster: (paper) ->
    return @_phaseLaidAt  if @_relaying
    paper.phaseAt @_rasterBox.topLeft()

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
  # and `box` my raster's box. The one way my raster changes its box: as my stroke grows (_growToHoldNoSettle), as
  # I am kept (_cutToWhatILaid) and as my kept stroke is laid again, with no raster held (_relayOnMyRaster).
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
  # box my stroke laid (_laidBox) within my surface's grid as it stands now, outward to whole plane units (_cutOn) --
  # on such a surface a grid pixel is a plane unit (PanelWdgt.gridExtentForMarks) -- widened to a widget's least extent
  # where it is thinner, centred on what I laid (_keptBoxAround), becomes my box, set in ONE settle round my bounds
  # core. Then my stroke is KEPT, in the frame it was laid in (my made frame: grid pixels counted from my surface's
  # top left, never shifted): the box I was cut to, at my extent as placed (madeBox), the grid my stroke was laid on
  # (madeGridExtent), its points (my trail's), the paper my raster holds (_paperLaidWith: the one my stroke read) and
  # the phase it holds it at (_phaseLaidAt: my made box's top left on my surface, where my raster's top left stands).
  # My raster is made again at that box (_rasterMadeToHold), what I laid drawn across where it stands: what I show
  # and am hit on once my stroke is closed (_createRefreshOrGetBackBuffer) until it is made anew, my stroke laid
  # again then (_relayOnMyRaster). My laid box keeps what of it was cut to. Where none of my laid box is left on the
  # grid (my surface shrunk under my stroke) I keep nothing: that one settle destroys me instead.
  _cutToWhatILaid: ->
    grid = @drawingExtent()
    cut = @_cutOn @_laidBox, grid
    box = @_keptBoxAround cut
    @_settleLayoutsAfter =>
      if cut.isEmpty() then @_fullDestroyNoSettle() else @_setBoundsNoSettle box.translateBy @_surface.position()
    return  if @destroyed
    @madeBox = box.topLeft().extent @extent()
    @madeGridExtent = grid
    @points = (each.point for each in @_strokeTrail)
    @_paperLaidWith = @paperAsMade
    @_phaseLaidAt = @paperAsMade?.phaseAt @madeBox.topLeft()
    @_rasterMadeToHold @madeBox
    @_laidBox = cut
    @backBuffer = undefined
    @_changed()
    return

  # MY KEPT BOX AROUND `cut` (what my stroke laid, cut at my surface's grid, in grid pixels: _cutToWhatILaid; what it
  # lays at a size dot's size, setPenSizeAtStep): `cut` itself each way it is no thinner than a widget's least extent
  # (Widget.minimumExtent); each way it is thinner,
  # that least extent CENTRED on it -- the spare split, its odd unit after what I laid (below it, to its right) -- so
  # a thin line stands in the middle of its box, my reach (REACH) on both its sides. Centred, my box can reach past
  # the grid's top or left edge by the margin before what I laid (a thin line laid along that edge), as it can past
  # the grid's right or bottom edge by the margin after it: no ink of mine is there, as my stroke laid nothing past
  # the grid, and my stroke laid again clears what its pen lays there (_cutAtTheGrid).
  _keptBoxAround: (cut) ->
    least = @minimumExtent
    left = cut.left() - Math.floor Math.max(0, least.x - cut.width()) / 2
    top = cut.top() - Math.floor Math.max(0, least.y - cut.height()) / 2
    new Rectangle left, top, Math.max(cut.right(), left + least.x), Math.max(cut.bottom(), top + least.y)

  # WHAT A STROKE OF MINE KEEPS OF `laid`, the box it laid (grid pixels): its part on the grid `grid` (an extent from
  # the grid's origin), outward to whole pixels -- the cut my stroke ends with (_cutToWhatILaid), and the one it is
  # measured by at a size (_cutOfMyStrokeAtSize). Empty where none of `laid` lies on the grid.
  _cutOn: (laid, grid) ->
    laid.intersect(new Point(0, 0).extent grid).spread()

  # MY RASTER'S CONTEXT, framed (_myRasterFramed), and I am repainted, what I show stale: the context is handed out
  # to be laid on. With no raster (nothing laid has reached my surface's grid), a context that lays nowhere.
  _myRasterContext: ->
    return @_contextLayingNowhere()  unless @_raster?
    @_shownIsStale = true
    @_changed()
    @_myRasterFramed()

  # MY RASTER'S CONTEXT FRAMED in grid pixels counted from my surface's top left -- as my surface frames its own
  # painting's (StretchableCanvasWdgt.getContextForPainting: logical pixels at the pixel ratio), shifted to my
  # raster's top left at its box's. Asked with a raster held: as my stroke lays (_myRasterContext) and as it is laid
  # again (_layingContext), then in my made frame as my carrier carries it (_myCarrier)
  _myRasterFramed: ->
    @_rasterContext.setTransform 1, 0, 0, 1, -@_rasterBox.left() * ceilPixelRatio, -@_rasterBox.top() * ceilPixelRatio
    @_rasterContext.useLogicalPixelsUntilRestore()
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

  # WHAT I SHOW (BackBuffer.blitOf paints it), which the pointer's hit test reads too (a kept mark's reach mask is
  # made from it, _reachAt; a closed mark keeping no stroke is read pixel by pixel, BackBuffer.isPaintedAt). Once my
  # stroke is closed -- I am kept, a copy of one, or one loaded -- my kept stroke on a raster at my extent
  # (_bufferOfMyKeptStroke), laid again whenever that raster is made anew, which asks nothing of a surface: a kept
  # mark has none. A closed mark keeping no stroke shows as any canvas shows its raster (CanvasWdgt: a drawn raster
  # a file carries, else nothing of mine). While my stroke is open: nothing while I hold no raster. Where a
  # plane unit covers one grid pixel each way on my surface as it stands now (_gridPixelsPerPlaneUnit), my raster
  # itself, whose top left stands at mine (my box is the plane units that hold it), laid on in place, so its shadow
  # twin goes stale whenever it changed (BackBuffer.noteRasterChanged). Elsewhere a buffer of its own at my extent,
  # never my raster -- a buffer kept from a show at 1 and 1 is my raster, and drawing into it would draw my raster
  # over itself -- into which my raster is drawn stretched as my surface shows its grid (_drawMyRasterStretched),
  # again only when my raster changed (_shownIsStale) or the buffer is new. No changes of position or extent are
  # performed in here.
  _createRefreshOrGetBackBuffer: ->
    return @_bufferOfMyKeptStroke()  if !@_strokeOpen and @points?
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

  # WHAT I SHOW ONCE MY STROKE IS CLOSED: my raster, wrapped as it stands, its context framed in logical pixels from
  # its top left (as a canvas leaves its own), where it stands for me (_myRasterStands); else my raster made anew at
  # my extent, my stroke laid on it again (_relayOnMyRaster). So a kept mark at the extent it was cut to shows the
  # raster its stroke laid, and one resized, copied, loaded, set on a surface of another paper or at another phase of
  # a patterned one, or whose tool's code changed (_codeChangedNoSettle), shows its stroke laid again at its box as
  # it stands.
  _bufferOfMyKeptStroke: ->
    @_relayOnMyRaster()  unless @_myRasterStands()
    unless @backBuffer?.canvas is @_raster
      @_rasterContext.setTransform 1, 0, 0, 1, 0, 0
      @_rasterContext.useLogicalPixelsUntilRestore()
      @backBuffer = new BackBuffer @_raster, @_rasterContext
    @backBuffer

  # DOES MY RASTER STAND FOR ME: one is held, it is my extent at the pixel ratio, and -- where my stroke read the
  # paper (paperAsMade) -- it was laid with the paper what holds me hands now (_paperLaidWith), or what holds me hands
  # none (the hand carrying me). Where I stand on it is not asked: a move never lays me again, so what I show travels
  # with me, a pattern's phase included, and a patch moved over a patterned desktop drops where it drops (the owner's
  # ruling, 2026-12-21); laid again for a reason of my own (another paper, another extent, a change of code, a load),
  # I am laid at the phase of where I stand then (_containersPhase)
  _myRasterStands: ->
    return false  unless @_raster?
    physical = @extent().scaleBy ceilPixelRatio
    return false  unless @_raster.width is physical.x and @_raster.height is physical.y
    return true  unless @paperAsMade?
    paper = @parent?.paperForMarks?()
    return true  unless paper?
    paper.equals @_paperLaidWith

  # THE PAPER MY STROKE IS LAID AGAIN WITH (paper, as it is): what holds me hands its marks (PanelWdgt.paperForMarks:
  # a page's fill, the desktop's), else -- held by what hands none, the hand carrying me -- the paper my raster was
  # last laid with, and at first the one my stroke read
  _containersPaper: ->
    @parent?.paperForMarks?() ? @_paperLaidWith ? @paperAsMade

  # THE PHASE MY STROKE IS LAID AGAIN AT on its paper (_containersPaper, Paper.phaseAt): my place on what holds me,
  # my top left from its top left (Widget.situation), where it hands a paper; else -- held by what hands none, the
  # hand carrying me -- the phase my raster was last laid at, and at first the one my stroke laid it at, my made box's
  # top left on its surface
  _containersPhase: ->
    paper = @parent?.paperForMarks?()
    return paper.phaseAt @situation().position  if paper?
    @_phaseLaidAt ? @_paperLaidWith?.phaseAt? @madeBox.topLeft()

  # MY KEPT STROKE LAID AGAIN, on a raster made anew at my box as it stands, inside the paint or the hit test asking
  # what I show (_bufferOfMyKeptStroke). ONE carrier takes everything of my made frame to my box as it stands
  # (_myCarrier): my points, my release's (closedAt), the grid my stroke was laid on (_gridCarried) and a kept fill's
  # runs (at the carrier's scale, _scaleCarried), each scaled about the grid's origin, and my raster's box is my extent
  # from where it lands my box's top left (_rasterMadeToHold); at the extent I was cut to it moves nothing. My hooks
  # run again through the points carried (_layMyStrokeAgainThrough): my verbs lay on my raster telling no damage,
  # growing nothing and settling nothing (_layingContext), the pen's size is my stroke's followed by my box
  # (_penSizeAtMyBox) and the drawing's size is the grid carried. What they laid is then cut at the grid carried, as
  # my surface's grid cut my stroke (_cutAtTheGrid). A hook that throws lets the raster go and throws on, out of the
  # paint, as any widget's paint throw does (WorldWdgt: I am hidden and the error shown, and shown again at the next
  # change of code, which lays my stroke again).
  _relayOnMyRaster: ->
    all = @points.concat [@closedAt]
    carrier = @_myCarrier all
    @_gridCarried = @madeGridExtent.scaleBy(carrier.scale).round()
    @_scaleCarried = carrier.scale
    @_letMyRasterGo()
    @_rasterMadeToHold carrier.topLeft.extent @extent()
    laid = false
    try
      @_layMyStrokeAgainThrough (each.scaleBy(carrier.scale).round() for each in all)
      @_cutAtTheGrid()
      laid = true
    finally
      @_letMyRasterGo()  unless laid
    return

  # MY HOOKS RUN AGAIN through `all`, my points and my release's last, as my stroke ran them -- strokeBegan at the
  # first with my seed (_strokeOpensAt), strokeMoved at each later one (_strokeReaches), strokeEnded at my release's
  # -- each at its point's place in `all`, named here (_hookRunsAt), so a point the laying again skips (one landing on
  # the point before it at a shrunk extent) skips its own hook's reads alone; with _relaying set: my feedback verbs do
  # nothing and my choosing verbs change no one's choice, pixelAt and fillAt answer what they read as my stroke laid
  # (_readAgain), the ink starts at my press's and follows my hooks' own setInk as it did (_inkNow), and the paper
  # is what holds me hands (_containersPaper), laid at the phase of where I stand on it (_containersPhase). The one
  # running of my stroke again, whether it lays on my raster (_relayOnMyRaster) or is measured at a size
  # (_cutOfMyStrokeAtSize); a hook that throws throws on, _relaying and the ink let go.
  _layMyStrokeAgainThrough: (all) ->
    @_paperLaidWith = @_containersPaper()
    @_phaseLaidAt = @_containersPhase()
    @_inkNow = @inkColor
    @_relaying = true
    try
      @_strokeOpensAt all[0], @seed
      @_strokeReaches all[place], place  for place in [1...all.length - 1]
      @_hookRunsAt all.length - 1
      @strokeEnded? all[all.length - 1]
    finally
      @_relaying = false
      @_inkNow = undefined
    return

  # WHAT MY STROKE LAID AGAIN, CUT AT THE GRID it was laid on, carried (_gridCarried): as my stroke laid, my surface's
  # grid cut it -- my raster never reached past it -- so what of my raster lies past the grid carried is cleared,
  # where my box reaches past it (a box widened to a widget's least extent, centred on a thin line laid along any
  # edge of the grid, _keptBoxAround; a margin carried past its left or top). Counted at the pixel ratio from my
  # raster's top left.
  _cutAtTheGrid: ->
    context = @_rasterContext
    context.setTransform 1, 0, 0, 1, 0, 0
    left = -@_rasterBox.left() * ceilPixelRatio
    top = -@_rasterBox.top() * ceilPixelRatio
    right = (@_gridCarried.x - @_rasterBox.left()) * ceilPixelRatio
    bottom = (@_gridCarried.y - @_rasterBox.top()) * ceilPixelRatio
    width = @_raster.width
    height = @_raster.height
    context.clearRect 0, 0, left, height  if left > 0
    context.clearRect 0, 0, width, top  if top > 0
    context.clearRect right, 0, width - right, height  if right < width
    context.clearRect 0, bottom, width, height - bottom  if bottom < height
    return

  # MY RASTER LET GO, with what I show from it and my reach mask read off it (_reachMask): the next paint or hit test
  # lays my kept stroke again (_bufferOfMyKeptStroke), and the next hit test makes the mask anew from what it lays
  _letMyRasterGo: ->
    @_raster = undefined
    @_rasterContext = undefined
    @backBuffer = undefined
    @_reachMask = undefined
    return

  # MY BOX OVER MY MADE BOX, each way (a Point): what my pen's size follows as my stroke is laid again
  # (_penSizeAtMyBox); 1 and 1 at the extent I was cut to
  _relayScale: ->
    new Point @width() / @madeBox.width(), @height() / @madeBox.height()

  # MY STROKE'S PEN SIZE FOLLOWED BY MY BOX: the size it was laid in (penSizeAsMade) at the extent I was cut to;
  # elsewhere that size times the lesser of my box's two scales (_relayScale), at its nearest whole pixel, 1 at
  # least, so my stroke grows thicker as my box grows and thinner as it shrinks
  _penSizeAtMyBox: ->
    scale = @_relayScale()
    return @penSizeAsMade  if scale.x is 1 and scale.y is 1
    Math.max 1, Math.round @penSizeAsMade * Math.min scale.x, scale.y

  # MY CARRIER, from my made frame to my box as it stands, worked out each way (_carrierAlong) from `all` my points
  # (my release's among them): `scale`, what every coordinate of my made frame is multiplied by, about my grid's
  # origin, then taken at its nearest whole pixel (a Point), and `topLeft`, where my box's top left then stands (a
  # Point): corners to corners, my pen's margin kept, and the grid's edge on my box's edge on a side where my stroke
  # ran off the grid. At the extent I was cut to, scale 1 and 1 and my made box's top left: my frame as made.
  #   A stroke that read a flood (_readsAFlood) is carried by my made box's CORNERS instead, whatever its points: my
  # box over my made box each way, my made box's top left carried to my box's. A flood's region is no neighbourhood
  # of the points its stroke ran through -- a fill's one point can lie anywhere in its region, a long way from its
  # edges -- so anchoring on its points carries its runs off my box; my made box is the box of what it laid, so
  # corners to corners lays the runs inside my box at any scale.
  _myCarrier: (all) ->
    anchors = if @_readsAFlood() then [@madeBox.topLeft(), @madeBox.bottomRight()] else all
    margin = @_penSizeAtMyBox() / @penSizeAsMade
    across = @_carrierAlong (each.x for each in anchors), @madeBox.left(), @madeBox.width(), @width(), margin
    down = @_carrierAlong (each.y for each in anchors), @madeBox.top(), @madeBox.height(), @height(), margin
    {scale: new Point(across.scale, down.scale), topLeft: new Point(across.edge, down.edge)}

  # DID MY STROKE READ A FLOOD: is any of my reads a region fillAt flooded (its runs: _reads), which my carrier
  # carries by my made box's corners (_myCarrier)
  _readsAFlood: ->
    (@_reads ? []).some (reads) -> reads?.some (read) -> read?.runs?

  # ONE WAY OF MY CARRIER (_myCarrier): `values`, my points' coordinates that way in my made frame; my made box
  # `made` grid pixels long from `madeEdge`; my box `now` long. Each side has an ANCHOR, a place of my made frame and
  # where it comes to stand in my box. Where my stroke stays on the grid on that side, the extreme value there, which
  # comes to stand `margin` times as far from my box's edge as it stood from my made box's (my pen's margin followed
  # by its size). Where my stroke ran off the grid there (its extreme value outside my made box, which the grid cut
  # there, _keptBoxAround), my made box's edge itself, which comes to stand on my box's edge: the grid's edge lands on
  # my box's, so what the grid cut stays cut there (_cutAtTheGrid) and my ink reaches that edge. The scale is the one
  # that carries the one anchor's span onto the other's -- my box's own scale where my stroke ran off both sides; where
  # the anchors are one, or my box leaves them no room between them, my box's own scale too. Answers `scale` and
  # `edge`, where my box's near edge stands then: the near anchor carried, less where it stands in my box. My press's
  # point always lies in my made box (a stroke opens on its surface's grid), so the two anchors keep their order.
  _carrierAlong: (values, madeEdge, made, now, margin) ->
    low = high = values[0]
    for each in values
      low = Math.min low, each
      high = Math.max high, each
    [from, nowFrom] = if low < madeEdge then [madeEdge, 0] else [low, Math.round (low - madeEdge) * margin]
    [to, nowTo] = if high >= madeEdge + made then [madeEdge + made, now]
    else [high, now - 1 - Math.round (madeEdge + made - 1 - high) * margin]
    scale = if to > from and nowTo > nowFrom then (nowTo - nowFrom) / (to - from) else now / made
    {scale, edge: Math.round(from * scale) - nowFrom}

  # CODE CHANGED under me (Widget._codeChangedNoSettle: an edit made on me, or code changed under every widget,
  # WorldWdgt.noteCodeChanged): a kept mark lets its raster go (_letMyRasterGo), which was laid by running my tool's
  # code, so my next paint lays my stroke again by that code as it stands -- then a widget's own step. An open
  # stroke keeps its raster: it is what my stroke has laid. Both callers repaint me, so I mark no damage here.
  _codeChangedNoSettle: ->
    @_letMyRasterGo()  if @points? and !@_strokeOpen
    super
    return

  # A SWATCH'S COLOUR, ON ME SELECTED: a swatch's press, and More colors' answer, colour the subject the editor focus
  # hands the tools of the window they work for (HolderChoiceButtonWdgt._inkTheTextInReach), which asks it for this
  # verb, a text's (StringWdgt.setTextColor) -- and a mark hands over itself. A kept mark takes `color` as the ink its
  # stroke is laid in (inkColor) and lets its raster go (_letMyRasterGo), so my next paint lays my stroke again in it;
  # the damage is my own. An open stroke and the hover's instance keep no stroke (points) and take nothing; no colour,
  # or my ink already, changes nothing.
  setTextColor: (color) ->
    return  unless color? and @points?
    return  if @inkColor?.equals color
    @inkColor = color
    @_letMyRasterGo()
    @_changed()
    return

  # DO I TAKE A SIZE STEP, selected: am I a kept mark, keeping my stroke (points), whose class gives its pen's size at
  # each step (sizes). What a size dot asks the subject the editor focus hands its window's tools
  # (DrawingSizeButtonWdgt.hasSomethingToActOn)
  takesASizeStep: ->
    @points? and @sizes?

  # A SIZE DOT'S STEP, ON ME SELECTED (DrawingSizeButtonWdgt.activated): my stroke is laid in my class's pen's size
  # at `step` (_penSizeAtStep, the rule a holder's step is read by) from here on (penSizeAsMade), and I take the box
  # my stroke has at that size: my stroke measured at it in my made frame, over the grid it was laid on, and cut as
  # every stroke of mine is cut as it ends (_cutOfMyStrokeAtSize, _keptBoxAround) -- so a thicker pen grows my box
  # and is never cut, and a thinner one shrinks it. That box is my made box from here on (madeBox), what the measure
  # kept my laid box (_laidBox), and my box as it stands follows it (_boxCarriedFromMadeBox: at the extent I was cut
  # to, the new made box where my made box stood; resized, the new made box at my scale), stated as a program states
  # my place (setBounds: one settle, then, where what holds me keeps a proportional record of me -- a page, the
  # desktop -- that record derived anew from my new box, _reRecordStatedPlace, so its next re-lay grants that box),
  # unless what holds me places me (_whyAProgramCannotPlaceMe), where my box stays the one it grants. A size whose
  # box is my made box leaves my box and its record as they stand, as does one at which my stroke lays nothing on
  # its grid. My raster is let go (by the measure), so my next paint lays my stroke again at that size in my box;
  # the damage is my own. Nothing where I take no size step (takesASizeStep), or where that size is the one my
  # stroke is laid in.
  setPenSizeAtStep: (step) ->
    return  unless @takesASizeStep()
    size = @_penSizeAtStep step
    return  if size is @penSizeAsMade
    cut = @_cutOfMyStrokeAtSize size
    made = if cut? then @_keptBoxAround cut else @madeBox
    box = @_boxCarriedFromMadeBox made  unless made.equals @madeBox
    @penSizeAsMade = size
    @madeBox = made
    @_laidBox = cut  if cut?
    @setBounds box  if box? and !@_whyAProgramCannotPlaceMe()?
    @_changed()
    return

  # WHAT MY STROKE KEEPS AT THE PEN'S SIZE `size`, in grid pixels of my made frame: my stroke MEASURED -- laid again
  # as it was made (_layMyStrokeAgainThrough), my points as kept, over the grid it was laid on (madeGridExtent, what
  # drawingExtent answers then), the pen `size` across (_sizeMeasured, what penSize answers then), a kept fill's runs
  # uncarried (_scaleCarried 1 and 1), laying nowhere, each box its verbs tell my funnel joined as an open stroke's
  # boxes are (_layingContext) -- then cut as my stroke
  # was cut as it ended (_cutOn). Undefined where none of what it lays lies on the grid. My raster is let go first,
  # to be laid again at my next paint with the paper the measure read (what holds me hands: _containersPaper), and
  # my laid box is left as it was. What a size dot asks (setPenSizeAtStep).
  _cutOfMyStrokeAtSize: (size) ->
    laidBefore = @_laidBox
    @_letMyRasterGo()
    @_laidBox = undefined
    @_gridCarried = @madeGridExtent
    @_scaleCarried = new Point 1, 1
    @_sizeMeasured = size
    try
      @_layMyStrokeAgainThrough @points.concat [@closedAt]
      laid = @_laidBox
    finally
      @_sizeMeasured = undefined
      @_laidBox = laidBefore
    cut = @_cutOn laid, @madeGridExtent  if laid?
    cut  if cut?.isNotEmpty()

  # WHERE `made`, A BOX OF MY MADE FRAME (grid pixels), STANDS WITH ME AS I STAND, on what holds me: carried by my
  # carrier as it stands (_myCarrier) as my stroke laid again carries my points -- each corner scaled about my grid's
  # origin and taken at its nearest whole pixel -- and set off by where that carrier lands my box's top left. The
  # carrier a laying again uses is the one rule that says where a pixel of my made frame stands in my box, so `made`
  # lands where that laying would lay what lies in it: at the extent I was cut to (scale 1 and 1, my made box's top
  # left) `made` moved as my made box was moved to my box -- `made` itself, where I stand -- and, resized, `made`
  # scaled as my points are, so I keep my scale. What a size dot gives my box (setPenSizeAtStep), asked before my
  # made box and my pen's size change, since my carrier is theirs.
  _boxCarriedFromMadeBox: (made) ->
    carrier = @_myCarrier @points.concat [@closedAt]
    offset = @topLeft().subtract carrier.topLeft
    topLeft = made.topLeft().scaleBy(carrier.scale).round().add offset
    topLeft.corner made.bottomRight().scaleBy(carrier.scale).round().add offset

  # THE HOST OF MY SELECTION RING, selected: what holds me, where it paints the rings of the marks standing on it
  # (hostsSelectionRingsOfMarks: a panel -- a page, the desktop, a folder's panel, a viewport's plane, whether or
  # not it takes marks itself), which paints my ring OUTSIDE my box, framing my ink and never over it, at my place
  # among its children, cut at its own box as I am (PanelWdgt.hostedSelectionRingBox, _paintMyChildrenFrom);
  # undefined on any other holder -- a transform island, the hand carrying me -- where my ring is the one any widget
  # wears inside its box. PUBLIC: asked by the world of the selected widget where none of its ancestors hosts its
  # ring (WorldWdgt._editorSelectionRingHostOf), so a mark filling a window's page keeps the ring that window paints
  # in its gutter, and of a desktop selection, which is framed only where it names the desktop here
  # (WorldWdgt._widgetBeingEdited).
  hostOfMySelectionRing: ->
    @parent  if @parent?.hostsSelectionRingsOfMarks?()

  # DO I PAINT THE RING OF A MARK STANDING ON ME (PanelWdgt.hostsSelectionRingsOfMarks): no, no mark stands on a
  # mark
  hostsSelectionRingsOfMarks: ->
    false

  # THE AREA PAINTED AT MY PLACE when my content occupies `aRect` (Widget.drawnAreaAround: my content and my shadow),
  # and my selection ring as much of it as shows, while what holds me paints it (_selectionRingMyHolderPaints). So the
  # damage machinery reads my ring as part of my place: the place my last paint left (my record,
  # Widget._recordDrawnAreaForNextDamageRects) and the place I take now (the world's lanes, WorldWdgt._fleshOutDamage)
  # each hold it, and a select, a deselect, a move, a re-cut, a carry, a bin or a destroy of me repaints my place and
  # my ring alone, never my holder's whole box.
  drawnAreaAround: (aRect) ->
    area = super aRect
    ring = @_selectionRingMyHolderPaints()
    if ring? then area.merge ring else area

  # THE PART OF MY SELECTION RING THAT SHOWS, in my plane, or undefined: while the world names me selected and my
  # parent the host of my ring (WorldWdgt.isEditorSelected, editorSelectionRingHost, the once-per-cycle cache the
  # flush reads after it is set), its box (PanelWdgt.hostedSelectionRingBox) cut at my parent's visible box, as its
  # paint cuts it; none while I am hidden or collapsed, where my parent paints none (PanelWdgt._paintMyChildrenFrom).
  _selectionRingMyHolderPaints: ->
    host = world.editorSelectionRingHost()
    return undefined unless host? and host is @parent and world.isEditorSelected(@)
    return undefined unless @isVisible and !@collapsed
    (host.hostedSelectionRingBox @).intersect host.clippedThroughBounds()

  # THE PEN'S SIZE AT THE SIZE STEP `step` (counted from 1), in drawing pixels: my `sizes` table's, 1 at least, and 1
  # for a tool with no table or a step it has no size for -- a pen is never thinner than a pixel, and my carrier
  # divides by the size my stroke was made in (_myCarrier). The one place a step's size is read: for the step my
  # holders hold (_heldPenSize) and for a size dot's step on me selected (setPenSizeAtStep)
  _penSizeAtStep: (step) ->
    Math.max 1, (@sizes?[step - 1] ? 1)

  # MY CLAIM ON THE POINTER IS LOOSE OFF MY INK, within my reach of it (_reachAt answers 1 there), as a text's is off
  # its lines (Widget.yieldsPointerAt). The hand's pick (ActivePointerWdgt.topWdgtUnderPointer) keeps the frontmost
  # widget whose claim at the point is firm, unless the frontmost loose one, me, stands in that widget's own subtree:
  # so over my surface, or anything else holding me, a press within my reach is mine, and where a widget that does
  # not hold me takes the pointer firmly there behind me (a button standing on my page, another mark's ink) the press
  # is that widget's -- my reach takes no press from what shows through it. On my ink my claim is firm. Asked only
  # where I take the pointer (Widget.isPointerTargetAt), so never while my stroke is open; a closed mark keeping no
  # stroke holds its claim firm wherever it takes the pointer, as a canvas does.
  yieldsPointerAt: (aPoint) ->
    @points? and @_reachAt(aPoint) is 1

  # WHAT A PRESS AT `aPoint` (a point in my plane) MEETS OF ME, read off my reach mask (_reachMask): 2 my ink, 1
  # within my reach of it, 0 neither -- outside my box among them, where nothing is read or made. The mask is made at
  # the first ask after my raster is laid (_reachMaskOfMyRaster), that raster first laid again wherever it does not
  # stand for me, as a paint would lay it (_createRefreshOrGetBackBuffer): a hit test can lay my kept stroke before
  # any paint does. A point an island carries into my plane, a fraction of a unit off, is read in the unit it falls in.
  _reachAt: (aPoint) ->
    local = aPoint.toLocalCoordinatesOf @
    x = Math.floor local.x
    y = Math.floor local.y
    return 0  unless 0 <= x < @width() and 0 <= y < @height()
    @_createRefreshOrGetBackBuffer()
    @_reachMask ?= @_reachMaskOfMyRaster()
    @_reachMask[y * @width() + x]

  # MY REACH MASK MADE (_reachAt) from ONE read of my raster as it stands, my extent at the pixel ratio: my ink first,
  # a plane unit of my box being ink where any device pixel it covers (ceilPixelRatio of them each way) is painted,
  # not fully transparent, as a canvas's hit test asks of a pixel (BackBuffer.isPaintedAt); then my reach laid round
  # each unit of ink (_layReachRound). It reads each device pixel of my raster once and visits each plane unit of my
  # box once more, and my reach costs by the edge of my ink, never by its area.
  _reachMaskOfMyRaster: ->
    width = @width()
    height = @height()
    across = @_raster.width
    bytes = @_rasterContext.getImageData(0, 0, across, @_raster.height).data
    mask = new Uint8Array width * height
    for row in [0...@_raster.height]
      for column in [0...across] when bytes[4 * (row * across + column) + 3] isnt 0
        mask[Math.floor(row / ceilPixelRatio) * width + Math.floor(column / ceilPixelRatio)] = 2
    for y in [0...height]
      for x in [0...width] when mask[y * width + x] is 2
        @_layReachRound mask, x, y
    mask

  # MY REACH LAID ROUND the unit of ink at `x`, `y` of `mask` (_reachMaskOfMyRaster) where it stands at my ink's edge
  # (_standsAtMyInksEdge): 1 on each unit of my box with no ink whose centre lies within REACH of its centre, row by
  # row, as far across each row as the disc of that radius reaches there (_reachAcross). A unit of ink inside my ink
  # lays none, and none is lost: a unit within reach of some unit of ink is within reach of one at the edge --
  # walking from that ink to it a unit at a time, each step a unit across or a unit up or down towards it, the unit
  # before the first one without ink the walk meets is ink at the edge, inside my box (the walk keeps to the box the
  # two span) and no further from it.
  _layReachRound: (mask, x, y) ->
    return  unless @_standsAtMyInksEdge mask, x, y
    width = @width()
    reach = MarkWdgt.REACH
    for row in [Math.max(0, y - reach)..Math.min(@height() - 1, y + reach)]
      across = @_reachAcross reach, row - y
      for column in [Math.max(0, x - across)..Math.min(width - 1, x + across)] when mask[row * width + column] is 0
        mask[row * width + column] = 1
    return

  # DOES THE UNIT OF INK at `x`, `y` of `mask` STAND AT MY INK'S EDGE: is a unit beside it -- left, right, above or
  # below, inside my box -- without ink? (_layReachRound)
  _standsAtMyInksEdge: (mask, x, y) ->
    width = @width()
    at = y * width + x
    (x > 0 and mask[at - 1] isnt 2) or (x < width - 1 and mask[at + 1] isnt 2) or
      (y > 0 and mask[at - width] isnt 2) or (y < @height() - 1 and mask[at + width] isnt 2)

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
