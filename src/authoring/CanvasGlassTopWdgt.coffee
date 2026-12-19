# THE PAINT SURFACE ("the glass"): the transparent canvas over a drawing's canvas
# (@underlyingCanvasWdgt). I take a stroke's pointer events over the drawing, show a tool's feedback -- the
# outline of where it would land, the shape it would paint -- on my own raster, which holds nothing else,
# hold the pending stamp a tool opens, and hand each press to a MARK I make for it.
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
# STEP of the canvas's (the mark's beginOn opens it, its finishAt closes it), so a press that is cancelled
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
  # DOES FEEDBACK SHOW ON MY RASTER (showPreview)? A fact of my raster, so it goes where my raster
  # goes: a copy keeps both (the Duplicator copies a raster's pixels), a save keeps neither (my raster
  # is a render cache, Widget's backBuffer, so a restored glass starts clear).
  _previewShown: false
  # MY PENDING STAMP: the widget I hold over my drawing until it is COMMITTED -- its picture stamped into
  # the drawing as one step, then destroyed (the next press on me off it, pressBegan) -- or CANCELLED
  # (Esc while it is typed in, cancel): a text the text tool opens (openPendingText). My child, never the
  # canvas's (the canvas stretches its children over the drawing); undefined while I hold none, and
  # cleared in one place, as it leaves me (_reactToChildRemoved). A field naming a child is part of my
  # structure, so a copy names its own copy of the child and a save keeps it, as the child itself is kept.
  pendingStamp: undefined
  @serializationTransients: ["_strokeMark", "_hoverMark", "_previewShown"]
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
    @_toolClassInReach()?

  # A PRIMARY PRESS ON ME (Widget.pressBegan says what a receiver answers). While a tool is in my reach
  # I take the press as the start of its stroke and KEEP it, as a piece of layout chrome owning its
  # drag does (LayoutChromeWdgt.pressBegan): I raise what I stand in, as every press does, and the
  # press goes no further, so a pane around my drawing that scrolls by a plain drag never takes the
  # stroke for a drag-scroll and scrolls under it. The mark I keep for my hovers goes (a stroke's own mark
  # answers its pointer from here), my feedback goes, my pending stamp, if I hold one, is committed
  # (_layPendingStamp: stamped as a step of its own, before the stroke's step opens, so an undo takes the
  # stroke back first and the stamp after it), then the stroke opens at the press's point, with the mark
  # class in reach AT THE PRESS (_openStrokeAt). A strokeBegan that throws does so with the stroke and its
  # step open, so its pressed moves go on and its release closes both, keeping what was laid. A press ON
  # my pending stamp that the text passes on to me (a text passes every press on) I keep and open no stroke
  # for: its release lands on the text, whose click puts the caret back in it. With no tool in reach I pass
  # the press on, as any widget does.
  pressBegan: (pos) ->
    toolClass = @_toolClassInReach()
    if toolClass?
      return false if @pendingStamp?.isPointerTargetAt pos
      @_hoverMark?.fullDestroy()
      @_hoverMark = undefined
      @bringToForeground()
      @clearPreview()
      @_layPendingStamp()  if @pendingStamp?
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

  # A CANCELLED PRESS (a scroll took it, a lift, an abort): my feedback goes, and a stroke it opened
  # leaves no trace -- I let its mark go, and the mark has the canvas put the drawing back as the step
  # found it, runs no hook, and is destroyed (MarkWdgt.abandon).
  pressCancelled: ->
    @clearPreview()
    return unless @_strokeMark?
    mark = @_strokeMark
    @_strokeMark = undefined
    mark.abandon()

  # A MOVE THAT LAYS NO PAINT: my old feedback goes, and the tool in my reach shows where it would
  # land (its hovered hook, MarkWdgt.hoverAt), asked of the mark I keep for my hovers (_hoverMark): made at
  # the first hover whose tool has a hovered hook, and made anew only when another class comes into my
  # reach (none in reach lets it go) -- unless the hand carries a widget, whose drop is what a person is
  # aiming then, or the pointer stands on my pending stamp, where a press puts the caret back in the text
  # rather than painting (pressBegan): then I show nothing. A class remade under its name is another class;
  # an edit of a class's code reaches the kept mark through its class.
  hoverMoved: (pos) ->
    @clearPreview()
    toolClass = @_toolClassInReach()
    if @_hoverMark? and @_hoverMark.constructor isnt toolClass
      @_hoverMark.fullDestroy()
      @_hoverMark = undefined
    return if world.hand.isThisPointerDraggingSomething() or @pendingStamp?.isPointerTargetAt pos
    return unless toolClass?.prototype.hovered?
    @_hoverMark ?= new toolClass
    @_hoverMark.hoverAt @underlyingCanvasWdgt, pos

  # The pointer leaves me: my feedback goes, a stroke open on me breaks its run (MarkWdgt.strokeRunBreaks),
  # so its next point over me is not joined to the point where it left, and the mark I keep for my hovers
  # goes.
  hoverExited: ->
    @clearPreview()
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
  # so once it is gone that style has moved, and the world is told so through its one funnel
  # (WorldWdgt.noteStyleChanged), so a text bar mirroring it re-reads it.
  _reactToChildRemoved: (child) ->
    if child is @pendingStamp and child.parent isnt @
      @pendingStamp = undefined
      world.noteStyleChanged @underlyingCanvasWdgt
    super

  #: the stroke

  # A STROKE BY A CALL: the stroke of the tool in my reach through `points`, whole drawing pixels (Points), one or
  # more -- the stroke a press at the first, pressed moves through the rest and a release at the last lay, on
  # their path (_openStrokeAt, MarkWdgt.goTo, _closeStrokeAt), each pixel handed on as the point in my drawing's
  # plane at its centre (StretchableCanvasWdgt.planePointAtCentreOf), which the mark maps back to that very
  # pixel: one step of my drawing's history, its random source seeded as a press's, my feedback gone and a
  # pending stamp I hold committed first, as a press's are (pressBegan). What a press does as a PRESS is
  # the pointer's and not done here: no window rises, no focus moves. A program's scripting-API call, and the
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
    @clearPreview()
    @_layPendingStamp()  if @pendingStamp?
    try
      @_openStrokeAt (canvas.planePointAtCentreOf points[0]), toolClass
      @_strokeMark.goTo canvas.planePointAtCentreOf each  for each in points[1..]
    finally
      @_closeStrokeAt canvas.planePointAtCentreOf points[points.length - 1]  if @_strokeMark?
    return

  # A STROKE OPENS at `planePoint`, a point in my drawing's plane, with an instance of `toolClass` (a press's,
  # pressBegan, and a call's, strokeThrough, each of which first clears my feedback and commits my pending
  # stamp, with the settle that commit takes): an instance of the class -- the one in reach as the stroke
  # opens: a colour picker that hands the hand back inside its strokeBegan keeps the rest of its stroke -- is
  # made and kept (_strokeMark), then its stroke opens on my drawing (MarkWdgt.beginOn: the drawing opens a
  # step, and the stroke opens at the point's drawing pixel with a random source of its own, seeded with the
  # drawing's next stroke number, which runs its strokeBegan). The mark is kept before its hook runs, so a
  # strokeBegan that throws does so with the stroke and its step open.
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

  #: the pending stamp

  # A PENDING TEXT at the drawing pixel `at`, at `fontSize` and in `color` (the text tool's verb hands me the
  # pen's size and the ink as they stand now: MarkWdgt.openPendingText), typed in at once
  openPendingText: (at, fontSize, color) ->
    text = new TextWdgt "", fontSize: fontSize, color: color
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

  # HOLD `widget` AS MY PENDING STAMP, its top left at `planePoint`, a point in my plane: the pending
  # stamp I held before, if any, is committed first (one is held at a time), the widget becomes my
  # child there, named by my field, and my feedback goes, as it does whenever a pending stamp opens.
  # The pending stamp is the style my drawing hands the text tools
  # (StretchableCanvasWdgt.textStyleSubject), so once the field names it that style has moved, and the
  # world is told so through its one funnel (WorldWdgt.noteStyleChanged), so a text bar mirroring it
  # re-reads it.
  # The core openPendingText settles.
  _holdPendingStampNoSettle: (widget, planePoint) ->
    @_layPendingStampNoSettle()
    @_addNoSettle widget
    widget._moveToNoSettle planePoint
    @pendingStamp = widget
    world.noteStyleChanged @underlyingCanvasWdgt
    # public-call-sanctioned: clearPreview is the ONE clearing of my raster, which a mark's verbs call too --
    # settle-free, touching nothing but my own raster -- and holding a pending stamp clears it
    @clearPreview()

  # COMMIT MY PENDING STAMP, for a press on me off it (pressBegan), where no settle is open
  _layPendingStamp: ->
    @_settleLayoutsAfter => @_layPendingStampNoSettle()

  # The core: my pending stamp, if I hold one, stamped into the drawing where it shows, with no shadow (the
  # canvas's one stamp verb, StretchableCanvasWdgt.stampPictureOf: one step of the drawing's history,
  # or part of the step open there), then destroyed, which clears my field (_reactToChildRemoved).
  #   Its picture is the TEXT, never its edit state, so its selection is cleared before the picture is
  # taken (StringWdgt.clearSelection, settle-free: marks and the text's own repaint; a stamp that keeps
  # no marks has none to clear). A text typed in until this press has had its marks cleared already, by
  # the edit the press ended (WorldWdgt.stopEditing), but a copied or loaded pending text carries its
  # marks -- a copy and a save keep a text's selection -- with no caret to clear them.
  _layPendingStampNoSettle: ->
    pending = @pendingStamp
    return unless pending?
    canvas = @underlyingCanvasWdgt
    pending.clearSelection?()
    canvas.stampPictureOf pending, (canvas.drawingPointAt pending.position()), noShadow: true
    pending._fullDestroyNoSettle()

  #: feedback

  # MY FEEDBACK GOES, if any shows (_previewShown): my raster cleared to transparent, which is all it
  # ever holds besides the feedback, so the drawing under me shows through again. Asked by my handlers,
  # by a mark's verbs (MarkWdgt.clearPreview: at each new point of its stroke and at its end) and by my
  # pending stamp's arrival.
  clearPreview: ->
    return unless @_previewShown
    @_previewShown = false
    return unless @backBuffer?
    context = @backBuffer.canvasContext
    context.setTransform 1, 0, 0, 1, 0, 0
    context.clearRect 0, 0, @backBuffer.canvas.width, @backBuffer.canvas.height
    @_changed()

  # MY FEEDBACK BECOMES what `paint` lays on my raster's context (_previewContext, in drawing pixels),
  # the feedback that showed before it gone first (clearPreview). Asked by a mark's feedback verbs
  # (MarkWdgt.previewDot, previewShape, previewPolygon): the raster is mine, the outline the mark's.
  showPreview: (paint) ->
    @clearPreview()
    paint @_previewContext()
    @_previewShown = true
    @_changed()

  # MY RASTER'S CONTEXT, framed in the DRAWING's pixels: my raster made, or remade at my size, here at
  # use (a drawing that appears under a resting pointer is hovered before anything paints it, so my
  # feedback can come before my raster), and scaled so a drawing pixel covers the part of my raster
  # that shows it (my extent over the drawing's grid, at the pixel ratio).
  _previewContext: ->
    context = @_createRefreshOrGetBackBuffer().canvasContext
    grid = @underlyingCanvasWdgt.drawingExtent()
    context.setTransform ceilPixelRatio * @width() / grid.x, 0, 0, ceilPixelRatio * @height() / grid.y, 0, 0
    context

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
