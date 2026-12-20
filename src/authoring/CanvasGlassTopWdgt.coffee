# THE PAINT SURFACE ("the glass"): the transparent canvas over a drawing's canvas
# (@underlyingCanvasWdgt), the host of a stroke over the drawing. I take a stroke's pointer events over the
# drawing and hand each press to a MARK I make for it. The pending stamp a tool opens is the drawing's
# (StretchableCanvasWdgt.pendingStamp), a child of the drawing in front of me, and I give its box up to it
# (yieldsPointerAt), so the pointer over it is its own. My raster stays clear: a tool's feedback -- the outline
# of where it would land, the shape it would paint -- is the mark's to declare and the world's to show in front
# of the drawing (WorldWdgt.toolFeedbackDeclared, ToolFeedbackWdgt), and my handlers clear that declaration
# where the feedback must go.
#
# THE TOOL IN MY REACH IS A CLASS, a subclass of MarkWdgt, asked at every use (_toolClassInReach): none while my
# drawing sits in view-mode content, else the tool class (MarkWdgt.named) whose NAME my nearest holder of the tool
# holds -- the nearest window whose content I stand in and that wears a toolbar choosing that piece, else
# the person (User.holderOfDrawingPieceFor). Nothing pushes a tool onto me and nothing has to tell
# me when the answer changes, so no change of hand, of window, of docking, of nesting, of mode or of a
# tool's code can leave me with a stale one: an edit of a tool's class reaches my next stroke through the
# class itself. The ink and the pen's size step are read the same way by the mark, each from its own
# piece's nearest holder, at every use (MarkWdgt.ink, MarkWdgt.penSize).
#
# A STROKE IS A PRESS, OR A CALL. My six pointer handlers are a pressed stroke's whole life, and each hands its
# point, in my plane, to the stroke's mark, which maps it ONCE, through the drawing's drawingPointAt, to a
# drawing pixel before any tool code sees it; a program lays the same stroke through drawing pixels it names
# (strokeThrough), each handed on as the point at its pixel's centre (StretchableCanvasWdgt
# .planePointAtCentreOf), and the two run ONE path: the stroke opens at its first point (_openStrokeAt),
# reaches each next one, and closes at its last (_closeStrokeAt). Opening makes an INSTANCE of the tool class
# in my reach (_strokeMark), a widget that stands in no tree, holds the stroke's state and runs its hooks
# (MarkWdgt: strokeBegan at the press, strokeMoved at each pressed move over me while it is open, strokeEnded
# at its release), and I keep it until the stroke ends or is cancelled, when it destroys itself; a move that
# lays no paint asks a mark I keep for my hovers alone (_hoverMark) where its tool would land. A stroke is one
# STEP of the canvas's (the mark's beginOn has it opened, after the drawing's pending stamp is committed:
# StretchableCanvasWdgt.aStrokeOpens; its finishAt closes it), so a press that is cancelled
# puts the drawing back as the step found it, its pixels and what a first paint sets (MarkWdgt.abandon), and
# calls no hook. A hook paints only through the mark's paint verbs (MarkWdgt's category of that name): the one
# vocabulary every tool speaks, in whole drawing pixels.
# scripting API calls: CanvasGlassTopWdgt.strokeThrough

class CanvasGlassTopWdgt extends CanvasWdgt

  underlyingCanvasWdgt: undefined
  defaultRejectDrags: true

  # THE MARK WHOSE STROKE IS OPEN ON ME (an instance of the tool class in my reach at the press or call that
  # opened it: _openStrokeAt), undefined while none is: the stroke's state is the mark's. It stands in no tree
  # and lays straight into my drawing's painting; it destroys itself as its stroke ends or is cancelled
  # (MarkWdgt.finishAt, abandon), and dies with me (_destroyNoSettle) where no release or cancel reached it. A
  # moment of one gesture, which neither a copy nor a save carries.
  _strokeMark: undefined
  # THE MARK I ASK WHERE THE TOOL IN MY REACH WOULD LAND (its hovered hook: MarkWdgt.hoverAt), undefined while
  # I keep none: made at the first hover that asks, used again while the tool class in my reach stays its
  # class, and destroyed when another class or none comes into reach, when the pointer leaves me
  # (hoverExited, or the hand forgets me without one: notePointerStateChanged), at a stroke's press, and with me
  # (_destroyNoSettle). Never in the tree, and never one per move: a widget takes its class's next instance
  # number when it is made, and I am hovered once a cycle while the pointer rests on me. Neither a copy nor a
  # save carries it.
  _hoverMark: undefined
  @serializationTransients: ["_strokeMark", "_hoverMark"]
  @copyTransients: ["_strokeMark", "_hoverMark"]

  #: initialization

  constructor: ->
    super
    # the overlay canvas is usually attached to a Canvas
    # which unfortunately is a Panel (it shouldn't, it should
    # just clip at its bounds as a ClippingWdgt TODO ). So, usually
    # things inside a Panel can be dragged-out of it, so we have
    # to avoid that here
    @isLockingToPanels = true

  #: lifecycle

  # I AM DESTROYED, and the marks I hold go with me: a teardown, a load, or a destroy that reaches me
  # mid-stroke or under a resting pointer tells me no ending, and neither mark stands in any tree that
  # would take it down. Core to core, as every teardown recurses.
  _destroyNoSettle: ->
    @_strokeMark?._fullDestroyNoSettle()
    @_hoverMark?._fullDestroyNoSettle()
    @_strokeMark = undefined
    @_hoverMark = undefined
    super

  #: printing

  # what a person calls me: the surface a drawing is painted on
  colloquialName: -> "paint surface"

  #: hit testing

  # My raster is FULLY TRANSPARENT, so my CanvasAppearance's per-pixel answer (which I would
  # otherwise take, as every CanvasWdgt does) is "the pointer is never on me" — and hover would never
  # register on the paint surface. My whole box takes the pointer instead:
  # that is what makes me the glass over the canvas. ⚠ It belongs HERE and not in whichever
  # client builds me (ImageWdgt today) — set from outside, a second client, or one dropped line,
  # silently gets a dead paint surface.
  catchesPointerAt: (aPoint) ->
    @boundsContainPoint aPoint

  # I GIVE MY DRAWING'S PENDING STAMP ITS WHOLE BOX (StretchableCanvasWdgt.pendingStamp, which stands in front
  # of me): over it my claim is loose (Widget.yieldsPointerAt), so a point of its box off its lines -- past a
  # short line's end, once its edit has ended -- is the text's, since every firm widget behind me there is its
  # ancestor (ActivePointerWdgt.topWdgtUnderPointer). A press there puts the caret back in the text and opens no
  # stroke, and a hover there shows no tool's feedback. With no pending stamp, or no drawing under me, my whole
  # box is mine.
  yieldsPointerAt: (aPoint) ->
    @underlyingCanvasWdgt?.pendingStamp?.boundsContainPoint(aPoint) ? false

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
  # My drawing answers mine for what stands on it (StretchableCanvasWdgt.ownsDragsStartingOnMe).
  ownsDragsStartingOnMe: ->
    @_toolClassInReach()?

  # A PRIMARY PRESS ON ME (Widget.pressBegan says what a receiver answers). While a tool is in my reach
  # I take the press as the start of its stroke and KEEP it, as a piece of layout chrome owning its
  # drag does (LayoutChromeWdgt.pressBegan): I raise what I stand in, as every press does, and the
  # press goes no further, so a pane around my drawing that scrolls by a plain drag never takes the
  # stroke for a drag-scroll and scrolls under it. The mark I keep for my hovers goes (a stroke's own mark
  # answers its pointer from here), the tool's feedback goes (its declaration cleared:
  # WorldWdgt.toolFeedbackDeclared), then the stroke opens at the press's point, with the tool class in
  # reach AT THE PRESS (_openStrokeAt), and its opening commits my drawing's pending stamp first, if it
  # holds one (StretchableCanvasWdgt.aStrokeOpens: stamped as a step of its own, before the stroke's step
  # opens, so an undo takes the stroke back first and the stamp after it). A strokeBegan that throws does
  # so with the stroke and its step open, so its pressed moves go on and its release closes both, keeping
  # what was laid. A press on the pending stamp is not mine: the stamp stands in front of me and I give its
  # box up to it (yieldsPointerAt). With no tool in reach I pass the press on, as any widget does.
  pressBegan: (pos) ->
    toolClass = @_toolClassInReach()
    if toolClass?
      @_hoverMark?.fullDestroy()
      @_hoverMark = undefined
      @bringToForeground()
      world.toolFeedbackDeclared = undefined
      @_openStrokeAt pos, toolClass
      return false
    super

  # A PRESSED MOVE OVER ME. With a stroke open on me it is the stroke's next point (MarkWdgt.goTo: at its
  # drawing pixel, the trail, the hook, the length). With no stroke open on me -- a stroke that began
  # elsewhere passing over, a press that is not primary -- it lays no paint: it is a hover (the pointer's
  # own rule: a paint tool lays paint under the primary button, and previews under any other), so ink
  # stays on the drawing its stroke began on.
  pressMoved: (pos) ->
    return @hoverMoved pos  unless @_strokeMark?
    @_strokeMark.goTo pos

  # THE STROKE'S RELEASE: the stroke closes at the release's point (_closeStrokeAt). A release that ends no
  # stroke of mine does nothing.
  pressEnded: (pos) ->
    return unless @_strokeMark?
    @_closeStrokeAt pos

  # A CANCELLED PRESS (a scroll took it, a lift, an abort): the tool's feedback goes (its declaration cleared),
  # and a stroke it opened leaves no trace -- I let its mark go, and the mark has the canvas put the drawing
  # back as the step found it, runs no hook, and is destroyed (MarkWdgt.abandon).
  pressCancelled: ->
    world.toolFeedbackDeclared = undefined
    return unless @_strokeMark?
    mark = @_strokeMark
    @_strokeMark = undefined
    mark.abandon()

  # A MOVE THAT LAYS NO PAINT: the tool's old feedback goes (its declaration cleared), and the tool in my
  # reach shows where it would land (its hovered hook, MarkWdgt.hoverAt), asked of the mark I keep for my
  # hovers (_hoverMark): made at the first hover whose tool has a hovered hook, and made anew only when
  # another class comes into my reach (none in reach lets it go) -- unless the hand carries a widget, whose
  # drop is what a person is aiming then: then nothing shows. A hover over my drawing's pending stamp is the
  # stamp's, not mine (I give its box up to it: yieldsPointerAt), so no tool's feedback shows there, where a
  # press puts the caret back in the text. A class remade under its name is another class; an edit of a
  # class's code reaches the kept mark through its class.
  hoverMoved: (pos) ->
    world.toolFeedbackDeclared = undefined
    toolClass = @_toolClassInReach()
    if @_hoverMark? and @_hoverMark.constructor isnt toolClass
      @_hoverMark.fullDestroy()
      @_hoverMark = undefined
    return if world.hand.isThisPointerDraggingSomething()
    return unless toolClass?.prototype.hovered?
    @_hoverMark ?= new toolClass
    @_hoverMark.hoverAt @underlyingCanvasWdgt, pos

  # The pointer leaves me: the tool's feedback goes (its declaration cleared), a stroke open on me breaks its
  # run (MarkWdgt.strokeRunBreaks), so its next point over me is not joined to the point where it left, and the
  # mark I keep for my hovers goes.
  hoverExited: ->
    world.toolFeedbackDeclared = undefined
    @_strokeMark?.strokeRunBreaks()
    @_hoverMark?.fullDestroy()
    @_hoverMark = undefined

  # The hand's answers about me moved (ActivePointerWdgt._tellPointerStateChanged). Where it does not count me
  # among what the pointer is over, though it told me no exit -- its forget after a thrown error
  # (forgetHoverAndNonFloatDrag), which runs no exit, the world being in no state for one -- the mark I keep for
  # my hovers goes as at an exit, so no instance of a tool class outlives the pointer's stay on me (a class with
  # an instance standing is not removed: PackageRef.removeClass). Nothing else of an exit runs here.
  notePointerStateChanged: ->
    return if world.hand.mouseOverList.has @
    @_hoverMark?.fullDestroy()
    @_hoverMark = undefined

  # THE PENDING STAMP A PRESS ON ME WOULD COMMIT (a press with a tool in my reach opens a stroke, pressBegan,
  # and the stroke's opening commits my drawing's pending stamp: StretchableCanvasWdgt.aStrokeOpens), else
  # undefined. Asked by the hand of the widget a press lands on, before the press is processed
  # (ActivePointerWdgt.pressWouldBakeColdText): a commit keeps the stamp's picture for good, so a press
  # whose commit would keep placeholder glyphs waits until the letters are in. A press on the stamp
  # itself lands on the stamp, not on me, and commits nothing, so I am asked only of a press off it.
  pendingStampAPressWouldCommit: ->
    @underlyingCanvasWdgt.pendingStamp  if @ownsDragsStartingOnMe()

  #: the stroke

  # A STROKE BY A CALL: the stroke of the tool in my reach through `points`, whole drawing pixels (Points), one or
  # more -- the stroke a press at the first, pressed moves through the rest and a release at the last lay, on
  # their path (_openStrokeAt, MarkWdgt.goTo, _closeStrokeAt), each pixel handed on as the point in my drawing's
  # plane at its centre (StretchableCanvasWdgt.planePointAtCentreOf), which the mark maps back to that very
  # pixel: one step of my drawing's history, its random source seeded as a press's, the tool's feedback gone and
  # my drawing's pending stamp committed first by the stroke's opening, as a press's are (pressBegan,
  # StretchableCanvasWdgt.aStrokeOpens). What a press does as a PRESS is the pointer's and not done here: no
  # window rises, no focus moves. A program's scripting-API call, and the
  # macro toolkit's stroke verbs' in script mode. REFUSED, by a thrown Refusal and before anything changes, where
  # a press would lay nothing -- no tool in my reach: my drawing in view-mode content, or a holder holding none --
  # or while a press holds a stroke open on me. A list with no point is an Error. Answers nothing: what it lays is
  # one step of my drawing's history, which its undo takes back (StretchableCanvasWdgt.undo).
  # scripting API
  strokeThrough: (points) ->
    throw new Error "strokeThrough: a stroke goes through one point at least"  unless points?.length > 0
    toolClass = @_toolClassInReach()
    throw new Refusal "No paint tool\nreaches this drawing"  unless toolClass?
    throw new Refusal "A stroke is being\nlaid here"  if @_strokeMark?
    canvas = @underlyingCanvasWdgt
    world.toolFeedbackDeclared = undefined
    try
      @_openStrokeAt (canvas.planePointAtCentreOf points[0]), toolClass
      @_strokeMark.goTo canvas.planePointAtCentreOf each  for each in points[1..]
    finally
      @_closeStrokeAt canvas.planePointAtCentreOf points[points.length - 1]  if @_strokeMark?
    return

  # A STROKE OPENS at `planePoint`, a point in my drawing's plane, with an instance of `toolClass` (a press's,
  # pressBegan, and a call's, strokeThrough, each of which first clears the tool's feedback): an instance of the
  # class -- the one in reach as the stroke opens: a colour picker that hands the hand back inside its
  # strokeBegan keeps the rest of its stroke -- is made and kept (_strokeMark), then its stroke opens on my
  # drawing (MarkWdgt.beginOn: the drawing is told a stroke opens -- StretchableCanvasWdgt.aStrokeOpens: its
  # pending stamp committed, with the settle that commit takes, and a step opened -- and the stroke opens at
  # the point's drawing pixel with a random source of its own, seeded with the drawing's next stroke number,
  # which runs its strokeBegan). The mark is kept before its hook runs, so a strokeBegan that throws does so
  # with the stroke and its step open.
  _openStrokeAt: (planePoint, toolClass) ->
    @_strokeMark = new toolClass
    @_strokeMark.beginOn @underlyingCanvasWdgt, planePoint
    return

  # THE STROKE CLOSES at `planePoint`, a point in my drawing's plane (a release's, pressEnded, and a call's
  # last, strokeThrough): the mark ends its stroke there (MarkWdgt.finishAt: its feedback gone, its
  # strokeEnded run, the drawing's step closed whatever the hook did, the mark destroyed), and I let it go
  # once it has, as I hold it through its hook.
  _closeStrokeAt: (planePoint) ->
    try
      @_strokeMark.finishAt planePoint
    finally
      @_strokeMark = undefined
    return

  #: the tool

  # THE TOOL CLASS IN MY REACH NOW, or undefined for none: none while my drawing sits in view-mode
  # content (Widget.sitsInViewModeContent: the canvas under me holds my drawing's mode, which the container
  # coordinating it sets -- a Drawings Maker's edit toggle reaches it there, through the Maker's pane,
  # which flips its page (DrawingViewportWdgt's edit mode cores), and the page's own toggle reaches the
  # Maker's bar through that pane -- and view mode around the drawing reaches in too, up to the nearest
  # window with an edit toggle), else the tool class my holder of the tool names (MarkWdgt.named: a holder
  # holding nothing, or a name that names no tool, gives none). Asked at every use, so nothing has to tell
  # me when the answer changes, and never kept: an edit of a tool's code reaches my next stroke through the
  # class itself.
  _toolClassInReach: ->
    return undefined if @sitsInViewModeContent()
    MarkWdgt.named User.holderOfDrawingPieceFor(@, "tool").heldDrawingChoice "tool"

  # THE TOOL MY NEXT STROKE LAYS becomes the tool class named `name` ("PencilMarkWdgt", "Spray2MarkWdgt"),
  # held by my holder of the tool (User.holderOfDrawingPieceFor: the window I stand in when it wears a toolbar
  # choosing the tool, else the person) as a press on its cell there holds it. A program's scripting-API call:
  # the person's own choice (world.user.holdDrawingChoice) is not what a drawing in a Draw window reads, since
  # that window wears its own. A name that names no paint tool (MarkWdgt.named) is an Error.
  # scripting API
  holdTool: (name) ->
    throw new Error "holdTool: no paint tool is named " + name  unless MarkWdgt.named(name)?
    User.holderOfDrawingPieceFor(@, "tool").holdDrawingChoice "tool", name
    return

  # THE PEN'S SIZE STEP my next stroke paints at becomes `step`, counted from 1 (User.DRAWING_SIZE_STEPS of them; a
  # tool's `sizes` table says the pixels each lays, MarkWdgt.penSize), held by my holder of the step as a press
  # on a size cell there holds it. A step that is none of them is an Error.
  # scripting API
  holdPenSizeStep: (step) ->
    unless Number.isInteger(step) and 1 <= step <= User.DRAWING_SIZE_STEPS
      throw new Error "holdPenSizeStep: a size step is a whole number from 1 to " + User.DRAWING_SIZE_STEPS + ", not " + step
    User.holderOfDrawingPieceFor(@, "sizeStep").holdDrawingChoice "sizeStep", step
    return
