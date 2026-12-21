# The difference between this and a Canvas is that once the
# user starts to paint on the StretchableCanvas, it locks the
# aspect ratio... and any further resizing keeps the original
# painting and the user can keep painting at any new scale...
#
# This is achieved by keeping an extra canvas behind the scenes
# that keeps the original resolution of when the first paint
# action happened. The user keeps painting on that "behind
# the scenes canvas" with the original resolution, no matter
# what the scale of the "front facing" canvas is on screen.
# So any time the user resizes the front canvas or she paints
# on the "behind the scenes", the "behind the scenes"
# is painted on the front one at the correct scale.
#
# Note that since the "behind the scenes" canvas
# keeps the same size... if the user starts painting
# when the size is small... then enlarging the canvas
# will just cause the smaller "behind the scenes" canvas
# to be painted on the smaller "front facing" canvas...
# so everything new will be painted blurry.
#
# You could enhance this so that if the user scales up
# the canvas, then the "behind the scenes" is also
# resized-up (previous content will be blurry but new
# content will be sharp).
#
# The DRAWING'S SIZE -- the grid of the "behind the scenes"
# canvas -- is set apart from any stretching, by
# _setDrawingExtent (my "Canvas size…" row): the picture
# keeps its pixels at the top left, and the page I stand
# in takes the new size, so I show the drawing at 1:1.
# Only a page that places itself takes a size so
# (_takesADrawingSize: a Draw window's page, a page bare on
# the desktop); a page a stack or a window lays out has the
# size its holder grants, so there I offer no such row and
# set no such size.
#
# EVERY PAINTER SPEAKS DRAWING PIXELS: a point where I show maps
# to the drawing's pixel by ONE mapping (drawingPointAt), and the
# one funnel to my painting (getContextForPainting) is framed in
# those pixels. A painter can hold its changes as one STEP
# (beginStep, endStep), which, closed, is kept in my HISTORY
# (DrawingHistory), as a stamp and a size change are, and I answer
# the undo protocol for it (undo, redo, canUndo, canRedo): an undo
# takes the newest step back, a redo brings it again. I am a WHOLE
# FOCUS (focusesAsAWhole): a press anywhere on me makes me the
# editor focus, so the undo keys and the Undo and Redo cells find
# my history wherever on me the press landed.
#
# A STROKE ON ME IS A TOOL'S: a press with a tool in my
# reach (_toolClassInReach) is the stroke the hand lays on me
# (ActivePointerWdgt.strokeHostOf climbs from what the press
# meets to the first widget that takes marks: takesMarks),
# through a MARK, an instance of the tool class, which stands
# on me as my front child while its stroke is open and lays
# on its own raster, at my grid; at its release I take that
# raster into my painting, pixel for pixel, as paint
# (takeAsPaint), one step of my history: a stroke cancelled
# before its release never reaches my painting, which has
# nothing to put back. A program lays the same stroke by
# a call (strokeThrough). A drop on me is stamped
# (_reactToChildDropped), and so is a widget a program nests
# in me by a call (Widget.embed).
# scripting API calls: StretchableCanvasWdgt.strokeThrough, Widget.embed

class StretchableCanvasWdgt extends CanvasWdgt

  anythingPaintedYet: false
  extentWhenCanvasGotDirty: undefined

  behindTheScenesBackBuffer: undefined
  behindTheScenesBackBufferContext: undefined

  # WHAT I SHOW IS STALE: my painting, the buffer I show it through, or code I run changed since I last
  # drew the one into the other (_createRefreshOrGetBackBuffer). Never saved, never copied: a restored or a
  # copied drawing starts stale
  _shownIsStale: true
  # MY PAINTING MAY STILL ARRIVE: a restored painting's pixels are decoded after the restore hands it to me
  # (_afterDeserialization), and no writer of mine hears the decode land, so what I show is drawn from my
  # painting at every paint until my painting next changes (_paintingChanged). The cost: a restored drawing
  # nobody has painted on since its load redraws at every paint. Never saved, never copied
  _paintingMayStillArrive: false

  # HOW MANY STROKES HAVE BEGUN ON ME (nextStrokeSeed counts them on): each stroke's random source is
  # seeded with its number (MarkWdgt.random), so the same strokes on the same drawing draw the
  # same numbers -- a spray lays the same dots. A plain declared field, so a copy and a save carry it,
  # and a copied or loaded drawing's strokes go on from where its count stands. An undo does not count
  # back: a stroke made again after an undo is another stroke, with numbers of its own.
  strokesBegun: 0

  # MY PENDING STAMP: my child over my drawing, not in it yet -- a text the text tool opens (openPendingText),
  # typed into at once -- until it is COMMITTED, its picture stamped into my drawing as a step of its own and
  # then destroyed (a stroke's opening on me, aStrokeOpens, or a newer pending stamp replacing it), or
  # CANCELLED (Esc while it is typed in, cancel); undefined while I hold none, and cleared in one place, as it
  # leaves me (_reactToChildRemoved). A field naming a child is part of my structure, so a copy names its own
  # copy of the child and a save keeps it, as the child itself is kept.
  pendingStamp: undefined

  # I REJECT DRAGS: a drag that starts on me, or that climbs to me from what stands on me, lifts nothing --
  # neither me nor the page I stand in (Widget.findFirstLooseWidget answers no root where a widget on the
  # grab's chain rejects drags). With no tool in my reach it is the pane's around me to pan with; with one, a
  # press on me is the stroke the hand lays (ActivePointerWdgt.strokeHostOf), and one on my pending stamp I
  # keep from the pane (pressBegan).
  defaultRejectDrags: true

  # THE OPEN STEP (beginStep), undefined while none is open: the drawing as the step found it -- the `box` of
  # drawing pixels its opener tells it its painters paint inside (undefined: none told), the `pixels` it keeps of my
  # painting as an ImageData (under that box, none where it lies off my painting; told none, my whole painting)
  # and my painting's size then (`paintingExtent`, in its own pixels) -- and the rectangle of drawing pixels its
  # painters have told the funnel they change, undefined until one has. A moment of one change of my painting,
  # which neither a copy nor a save carries (an ImageData is neither copied nor saved).
  _openStep: undefined
  _openStepDamage: undefined
  # MY HISTORY (DrawingHistory): the steps an undo takes back and a redo brings again, made with the
  # first step I record (_recordStep). Pixels only, kept in memory only: a copy and a save carry my
  # picture as it stands and nothing to undo (a save refuses an ImageData), so a copied or a loaded
  # drawing starts with no history.
  _history: undefined
  # THE MARK WHOSE STROKE A CALL HAS OPEN ON ME (strokeThrough: an instance of the tool class in my reach as the
  # call began, _openStrokeAt), undefined while none is: kept for the call alone, which closes the stroke
  # whatever its hooks do (_closeStrokeAt), so it never outlives the call, and a hook that calls me again while
  # it is open is refused. It stands on me as my front child while its stroke is open (MarkWdgt.beginOn). A
  # moment of one call, which neither a copy nor a save carries. A stroke a press opens on me is the hand's to hold
  # (ActivePointerWdgt._strokeMark).
  _strokeMark: undefined
  @serializationTransients: ["_openStep", "_openStepDamage", "_history", "_strokeMark", "_shownIsStale", "_paintingMayStillArrive"]
  @copyTransients: ["_openStep", "_openStepDamage", "_history", "_strokeMark", "_shownIsStale", "_paintingMayStillArrive"]

  # A CHILD LEAVES ME. When it is my PENDING STAMP -- committed, cancelled, destroyed with me, or re-homed
  # elsewhere -- I hold none from here on: the ONE place my field is cleared (a destroy and a reparent both
  # tell me here: Widget._destroyNoSettle, Widget._addNoSettle). A re-add to me is no leaving: the add tells
  # me once it has made me the child's parent again, so a child whose parent is still me stays my pending
  # stamp (the lid's rule, GlassBoxBottomWdgt._reactToChildRemoved). My pending stamp is the style I hand the
  # text tools (textStyleSubject), so once it is gone that style has moved, and the world is told so through
  # its one funnel (WorldWdgt.noteStyleChanged), so a text bar mirroring it re-reads it.
  _reactToChildRemoved: (child) ->
    if child is @pendingStamp and child.parent isnt @
      @pendingStamp = undefined
      world.noteStyleChanged @
    super

  # A FRESH, BLANK DRAWING OF MY KIND: what my page builds in my place once I leave it,
  # destroyed or carried away (StretchableWidgetContainerWdgt._reactToChildRemoved, which gives it the page's mode
  # and box), so a Drawings Maker that loses its drawing has a fresh one, as a Sheets window that loses its sheet
  # does. My picture and my history go with me: the drawing left behind is blank, with nothing to undo.
  freshPageOfMyKind: ->
    new StretchableCanvasWdgt


  # THE BUFFER I SHOW (BackBuffer.blitOf paints it, BackBuffer.pixelColorOf reads it), made at my extent
  # at my pixel ratio where I have none or the one I have is another size (a resize through a silent
  # leaf, Widget._commitBounds, skips my re-lay and leaves me one). A painted drawing shows my painting
  # drawn into it at my scale (my extent over my grid), and the buffer is KEPT, answered untouched, its
  # context's transform included, while what it shows is not stale (_shownIsStale) and my painting is
  # not still arriving (_paintingMayStillArrive): my painting is drawn into it only when my painting
  # changed (_paintingChanged), the buffer is new (_createNewFrontFacingBuffer) or code changed under me
  # (_codeChangedNoSettle: this very method may be what changed). So a paint of me that
  # changes nothing of mine -- the tool's feedback, a carried widget or a menu moving over me -- costs
  # by what moves, never by my picture (a whole redraw, a resampling wherever I show scaled). A
  # drawing never painted shows its paper, laid at every paint (one fill, its colour read at each use).
  # No changes of position or extent are performed in here.
  _createRefreshOrGetBackBuffer: ->

    extent = @extent()

    physicalExtent = extent.scaleBy ceilPixelRatio
    unless @backBuffer? and @backBuffer.canvas.width is physicalExtent.x and @backBuffer.canvas.height is physicalExtent.y
      @_createNewFrontFacingBuffer extent

    return @backBuffer  if @anythingPaintedYet and !@_shownIsStale and !@_paintingMayStillArrive

    # little shortcut: if nothing has been painted yet then
    # we can omit painting the big canvas on the small one,
    # just clean up the small canvas
    paper = @paperColor()
    if !@anythingPaintedYet and paper?
      @backBuffer.canvasContext.fillStyle = paper.toString()
      @backBuffer.canvasContext.fillRect 0, 0, extent.x * ceilPixelRatio, extent.y * ceilPixelRatio

    # if something *has* been painted (and what I show is stale, or
    # my painting may still arrive: a kept buffer is answered
    # above), the "behind the scenes"
    # buffer is drawn into the one I show on screen, and what I
    # show is fresh
    if @anythingPaintedYet
      @backBuffer.canvasContext.setTransform 1, 0, 0, 1, 0, 0
      @backBuffer.canvasContext.scale @width()/@extentWhenCanvasGotDirty.x, @height()/@extentWhenCanvasGotDirty.y
      @backBuffer.canvasContext.drawImage @behindTheScenesBackBuffer, 0, 0
      @_shownIsStale = false


    # my pixel ratio laid on top of the transform the paths above leave (a kept buffer is answered
    # above, untouched): nothing reads the transform of the buffer I show, which is blitted and read
    # by its pixels
    @backBuffer.canvasContext.useLogicalPixelsUntilRestore()
    return @backBuffer

  # MY PAINTING CHANGED: what I show is stale, and I am to be repainted. The ONE place a writer of my
  # painting says so (a painter taking my funnel, an undo's swap, a new size): never _changed()
  # alone. A writer of mine draws on the painting a restore's decode filled,
  # so from here what I show is kept again once drawn (_paintingMayStillArrive)
  _paintingChanged: ->
    @_shownIsStale = true
    @_paintingMayStillArrive = false
    @_changed()

  # CODE CHANGED under me (Widget._codeChangedNoSettle: an edit made on me, sourceChanged's core, or code changed
  # under every widget, WorldWdgt.noteCodeChanged): my base's step, then what I show is stale. The buffer I keep
  # was drawn by running my code (_createRefreshOrGetBackBuffer and whatever it calls), which the change may have
  # edited: it is a cache filled by running code, dropped as WorldWdgt.noteCodeChanged drops every such cache, so
  # my next paint draws my painting afresh through the code as it stands. Not _paintingChanged: my painting did not
  # change, and a code change is no landing of a restored painting's decode, so whether my painting may still arrive
  # (_paintingMayStillArrive) stays as it stands. Both callers repaint me (sourceChanged's core my whole subtree,
  # WorldWdgt.noteCodeChanged the whole world, through its buffer reset), so I mark no damage here.
  _codeChangedNoSettle: ->
    super
    @_shownIsStale = true
    return

  _createNewBehindTheScenesBuffer: (extent) ->
    @behindTheScenesBackBuffer = HTMLCanvasElement.createOfPhysicalDimensions extent.scaleBy ceilPixelRatio
    @behindTheScenesBackBufferContext = @behindTheScenesBackBuffer.getContext "2d"

    paper = @paperColor()
    if paper?
      @behindTheScenesBackBufferContext.fillStyle = paper.toString()
      @behindTheScenesBackBufferContext.fillRect 0, 0, extent.x * ceilPixelRatio, extent.y * ceilPixelRatio

    # we leave the context with the correct scaling.
    # ALWAYS leave the context with the correct pixel scaling.
    @behindTheScenesBackBufferContext.useLogicalPixelsUntilRestore()

  # A RESTORED canvas comes back with its painting -- behindTheScenesBackBuffer is CONTENT and rides a
  # save as a $Canvas record -- but without the painting's context: a canvas context is a derived
  # value the Serializer drops and the Deserializer does not rebuild, and getContextForPainting,
  # every paint tool's way in, reads it. Its pixels land later, at the record's decode, which tells me
  # nothing: so my painting may still arrive (_paintingMayStillArrive), and I show it drawn afresh at
  # every paint until it next changes. (A duplicate needs nothing here: the Duplicator rebuilds the
  # context off the copied canvas, and getContextForPainting re-lays its transform on every call.)
  _afterDeserialization: ->
    if @behindTheScenesBackBuffer?
      @behindTheScenesBackBufferContext = @behindTheScenesBackBuffer.getContext "2d"
      @behindTheScenesBackBufferContext.useLogicalPixelsUntilRestore()
      @_paintingMayStillArrive = true

  _createNewFrontFacingBuffer: (extent) ->
    canvas = HTMLCanvasElement.createOfPhysicalDimensions extent.scaleBy ceilPixelRatio
    context = canvas.getContext "2d"


    # we leave the context with the correct scaling.
    # ALWAYS leave the context with the correct pixel scaling.
    context.useLogicalPixelsUntilRestore()
    @backBuffer = new BackBuffer canvas, context
    # a new buffer shows nothing yet
    @_shownIsStale = true


  # Reconcile my paint buffers to the COMMITTED extent on every real resize (the schedule-valve
  # arc; see docs/archive/layout-system-architecture-assessment.md §10). Guarded on the front
  # buffer's physical size vs my extent, so an unchanged-frame re-lay never touches the buffers.
  # The behind-the-scenes buffer -- the user's PAINTING -- is deliberately kept once anything is
  # painted: recreating it would erase the strokes.
  _reLayoutSelf: ->
    super
    targetPhysicalExtent = @extent().scaleBy ceilPixelRatio
    unless @backBuffer? and @backBuffer.canvas.width == targetPhysicalExtent.x and @backBuffer.canvas.height == targetPhysicalExtent.y
      if !@behindTheScenesBackBuffer? or !@anythingPaintedYet
        @_createNewBehindTheScenesBuffer @extent()
      @_createNewFrontFacingBuffer @extent()


  # THE FUNNEL every painter of my drawing goes through (_paintImage, which lays a stamp and a mark taken as paint;
  # clear; a program painting between strokes): my
  # painting's context, framed in DRAWING pixels -- the drawing's grid (drawingExtent), its top left at
  # 0, 0, only the pixel ratio scaling it -- so a painter's coordinates are the drawing's own pixels
  # whatever size I show at. `damage` is the rectangle of drawing pixels the painter is about to
  # change (undefined: any of them); an open step takes it in (beginStep), which is how a step knows
  # that its painters touched my painting and, told no box, what they touched (endStep). My painting is
  # made here if I have none yet, so a painter needs no guard of its own. Handing out the context means
  # my painting is about to change, so I say so here
  # (_paintingChanged: what I show is stale, and I am repainted), the one seam every painter goes
  # through: a painter must not reach back with a _changed() of its own (widget-citizenship point 2),
  # and marking before the paint lands is equivalent to after, since broken rects are fleshed out at
  # the end-of-cycle flush from the last-painted and current bounds, and what I show is drawn from my
  # painting at my next paint, once the painter is done. The first paint fixes the drawing's grid at
  # my extent and marks me painted wherever I stand -- in a page or out of any (a canvas picked up
  # alone): my picture shows my painting only once I am marked, and a re-lay keeps my painting only
  # then (_reLayoutSelf). A paint on a page holding no ratio fixes my grid and locks my page's ratio
  # to my shape. A stroke's paint is its release's (takeAsPaint), so a stroke cancelled before it sets
  # none of this.
  getContextForPainting: (damage) ->
    @_makePaintingBuffersIfMissing()
    @_paintingChanged()
    pageTakesItsRatio = @parent?.setRatio? and !@parent.ratio?
    if pageTakesItsRatio or !@anythingPaintedYet
      @extentWhenCanvasGotDirty = @extent()
      @anythingPaintedYet = true
    @parent.setRatio @width() / @height()  if pageTakesItsRatio

    if @_openStep?
      damage ?= new Point(0, 0).extent @drawingExtent()
      @_openStepDamage = @_openStepDamage?.merge(damage) ? damage

    context = @behindTheScenesBackBufferContext
    context.setTransform 1, 0, 0, 1, 0, 0
    context.useLogicalPixelsUntilRestore()
    context

  # TODO don't need this at the moment, you'd need to
  # paint on the "behind the scenes" backbuffer
  # (a line primitive stays on the raster's owner -- see CanvasWdgt.drawLine)
  drawLine: (start, dest, lineWidth, color) ->
    throw new Error "not implemented yet"

  # MY TWO BUFFERS, made at my extent where I have none yet: the one I show (the front) and my
  # painting (behind the scenes)
  _makePaintingBuffersIfMissing: ->
    extent = @extent()
    @_createNewFrontFacingBuffer extent  if !@backBuffer?
    @_createNewBehindTheScenesBuffer extent  if !@behindTheScenesBackBuffer?

  # PAINT `image` -- a picture at the pixel ratio -- into my drawing, its top left at the drawing pixel `at`, at
  # `scale`: the drawing pixels one logical pixel of the image covers. A stamp's picture, taken as it shows on me (a
  # dropped widget's, my pending text's), covers my grid over my extent, so it lands in the drawing the size it shows
  # on me (_stampPictureOf); a mark's raster, at my grid, covers 1 and 1 and is copied pixel for pixel (takeAsPaint).
  # `damage`: the drawing pixels the picture changes, told my funnel (getContextForPainting), which an open step
  # takes in: the box each caller tells the step it opens too (beginStep) -- a stamp's the picture's whole box
  # (boxOfImage); a mark's the box its stroke laid (MarkWdgt.strokeLaidBox), as a stroke laid straight into my
  # painting would have told it, since its raster is up to a chunk wider than that box and transparent past it.
  _paintImage: (at, image, scale, damage) ->
    # public-call-sanctioned: getContextForPainting is my one painting funnel, public because a program paints
    # through it straight into the drawing between strokes, and a stamp and a mark taken as paint go through it
    # as that program does
    context = @getContextForPainting damage
    StretchableCanvasWdgt.layImageOn context, at, image, scale

  # THE DRAWING PIXELS `image` (a picture at the pixel ratio) COVERS laid with its top left at the drawing pixel `at`
  # at `scale` (the drawing pixels one logical pixel of it covers): from `at`, its logical pixels times the scale
  # across and down, outward to whole pixels. The box a painter of a picture tells its funnel it lays: my stamp's
  # (_stampPictureOf, which tells its step that box too), and a mark's on its own raster (MarkWdgt.stamp)
  @boxOfImage: (at, image, scale) ->
    at.extent new Point Math.ceil(image.width * scale.x / ceilPixelRatio), Math.ceil(image.height * scale.y / ceilPixelRatio)

  # THE LINES THAT LAY A PICTURE, `image` (at the pixel ratio), on `context`, a context framed in drawing pixels at
  # that ratio, its top left at the drawing pixel `at`, at `scale` (the drawing pixels one logical pixel of it
  # covers): the ratio taken back out and the scale put in, from the picture's top left pixel, for this one picture.
  # Class-level: I lay into my painting with them (_paintImage), and a mark onto its own raster (MarkWdgt.stamp), so
  # the two lay a picture by the same lines
  @layImageOn: (context, at, image, scale) ->
    context.save()
    context.translate at.x, at.y
    context.scale scale.x / ceilPixelRatio, scale.y / ceilPixelRatio
    context.drawImage image, 0, 0
    context.restore()
    return

  # STAMP `widget`'S PICTURE into my drawing, its top left at the drawing pixel `at`: the ONE stamp verb of my
  # painting, which a drop on me (_reactToChildDropped) and my commit of my pending stamp
  # (_layPendingStampNoSettle) go through, each saying with `opts` how its picture is taken (Widget.fullImage: the
  # drop with the shadow a carried widget shows, the commit with none). What a stamp lays is said in one place
  # (pictureToStampOf: nothing for a widget not shown, nor for a picture that lays no pixel, which is then no step),
  # which a mark's `stamp` verb asks too, laying the picture on its own raster by my lines (MarkWdgt.stamp,
  # layImageOn). The picture lands the size it shows on me: at my grid over my extent, the drawing pixels one of its
  # logical pixels covers here (said here alone: _paintImage takes it as told), over the box it covers at that scale
  # (boxOfImage). A stamp is ONE STEP (_paintImage): painted inside the step open on me, if one is (it joins
  # that step, telling it nothing), else inside a step of its own, told that box -- it paints nowhere else, so the
  # step keeps my painting's pixels under the box alone (beginStep) -- opened here and closed here whatever the
  # paint does, so my history keeps it as one step an undo takes back whole. My funnel is told that same box.
  _stampPictureOf: (widget, at, opts = {}) ->
    # public-call-sanctioned: beginStep and endStep open and close a step of my history, public because a
    # program painting straight into my drawing through my funnel (getContextForPainting) holds what it paints
    # as one step with them, and they have no core to call instead: a stamp finding no step open opens and
    # closes its own through them, as clear and takeAsPaint do
    image = StretchableCanvasWdgt.pictureToStampOf widget, opts
    return unless image?
    grid = @drawingExtent()
    scale = new Point grid.x / @width(), grid.y / @height()
    box = StretchableCanvasWdgt.boxOfImage at, image, scale
    opensItsOwnStep = !@_openStep?
    @beginStep box  if opensItsOwnStep
    try
      @_paintImage at, image, scale, box
    finally
      @endStep()  if opensItsOwnStep

  # THE PICTURE A STAMP OF `widget` LAYS, taken as `opts` says (Widget.fullImage: with or without the shadow it
  # wears), or undefined where a stamp lays nothing. A stamp is a picture of what shows: a widget not shown -- one
  # whose paint threw and was banned and hidden (WorldWdgt.notePaintError) -- is not stamped, and its paint is never
  # run again here; and a picture that lays no pixel (_laysNoPixel: an empty text's) changes nothing. The ONE
  # statement of what a stamp lays, which my stamp verb (_stampPictureOf) and a mark's (MarkWdgt.stamp) both ask
  @pictureToStampOf: (widget, opts) ->
    return undefined  unless widget.visibleBasedOnIsVisibleProperty()
    image = widget.fullImage opts
    return undefined  if @_laysNoPixel image
    image

  # Does `image`, a widget's picture, lay no pixel: is it empty, or transparent through and through?
  @_laysNoPixel: (image) ->
    return true if image.width is 0 or image.height is 0
    channels = image.getContext("2d").getImageData(0, 0, image.width, image.height).data
    for alpha in [3...channels.length] by 4
      return false if channels[alpha] isnt 0
    true

  # CLEAR MY DRAWING to `color`, my paper unless another is given: the colour laid over the whole drawing
  # (drawingExtent) as ONE STEP of my history, which an undo takes back whole -- painted inside the step open on
  # me, if one is (it joins that step), else inside a step of its own, as a stamp is (_stampPictureOf). A drawing
  # never painted is paper through and through: cleared to its paper, it changes nothing and opens no step, so it
  # still reads as never painted. The canvas's clear (CanvasWdgt.clear, which lays its colour over the raster it
  # shows) made the drawing's: what I show is my painting, so my painting is what my clear lays its colour on.
  # REFUSED in view-mode content (sitsInViewModeContent), by a thrown Refusal and before anything changes, as a
  # stroke is there (strokeThrough: no paint tool reaches a drawing in view mode). Answers
  # nothing: the step it records is my undo's to take back.
  # scripting API
  clear: (color = @paperColor()) ->
    throw new Refusal "This drawing is shown\nin view mode: it\ntakes no paint"  if @sitsInViewModeContent()
    return if !@anythingPaintedYet and color.equals @paperColor()
    opensItsOwnStep = !@_openStep?
    @beginStep()  if opensItsOwnStep
    try
      context = @getContextForPainting()
      grid = @drawingExtent()
      context.fillStyle = color.toString()
      context.fillRect 0, 0, grid.x, grid.y
    finally
      @endStep()  if opensItsOwnStep
    return

  # I STAMP WHAT IS DROPPED ON ME: a drop paints the dropped widget's picture into my image and hands
  # the widget itself back to the world (_reactToChildDropped below), so a drop never leaves a live
  # widget in me. Asked through ?() by the container holding me
  # (StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets): a creator's click ends in the same
  # kind of result a drop would, so a drawing takes no click-placed widget and the click passes over
  # it (CreatorWdgt.activated). Asked by the hand too: a stamp keeps its pixels for good, so a release
  # whose drop would land on me a widget whose own text's glyph atlas is not in yet waits until it is
  # (ActivePointerWdgt.landingWouldBakeColdText): a drop made through the input queue stamps the letters.
  stampsDroppedWidgets: -> true

  # I AM FOCUSED AS A WHOLE (WorldWdgt._focusedAsAWholeAround): a press anywhere on me -- the stroke the hand
  # lays on me (ActivePointerWdgt._finishHostedStroke), a click on what stands on me, a widget dropped on me as
  # it lands -- makes ME the editor focus, as a press in a sheet makes the sheet the focus. So what acts on a
  # drawing finds it wherever the press landed: the undo keys and the Undo and Redo cells
  # (WorldWdgt.undoSubject). A whole focus shows no selection ring (WorldWdgt._widgetBeingEdited).
  focusesAsAWhole: -> true

  # THE STYLE I HAND THE TEXT TOOLS as the editor focus (WorldWdgt.editorStyleSubject), as a sheet hands
  # over its selected cell: the text I hold pending (pendingStamp), so Bold from a text toolbar acts on a
  # text being typed on my drawing; undefined while I hold none.
  textStyleSubject: ->
    @pendingStamp

  # Runs inside the drop's single settle: re-home the dropped widget through the non-settling add core.
  # The drop stamps the widget's picture with the shadow it showed while carried (_stampPictureOf, the
  # one stamp verb: one step of my history, so an undo takes it back whole; a widget not shown is handed
  # back unstamped), at the drawing pixel under its top left (drawingPointAt).
  #   The widget arrives expressed in MY plane (the drop re-expresses it there, ActivePointerWdgt.drop),
  # which is the stamp's place; the world's plane is the screen's. Where my plane is mapped -- a
  # scrolled pane or document showing me, an island turning me -- the widget goes back to the world
  # where it showed: its centre mapped from my plane to the screen (localPointToScreen, the mapping
  # the re-home out of a scrolled plane uses, Widget._resolveStandingFigureNoSettle), as an island's
  # pick-out keeps a figure's centre. Off any mapped plane the mapping hands the same point back, and
  # nothing moves.
  _reactToChildDropped: (droppedWidget) ->
    @_stampPictureOf droppedWidget, (@drawingPointAt droppedWidget.position()), forceShadow: true
    halfExtent = droppedWidget.extent().floorDivideBy 2
    centreInMyPlane = droppedWidget.position().add halfExtent
    centreOnScreen = droppedWidget.localPointToScreen centreInMyPlane
    world._addNoSettle droppedWidget, beingDropped: true
    if centreOnScreen isnt centreInMyPlane
      droppedWidget._applyMoveTo centreOnScreen.subtract(halfExtent).round()

  # WHAT STANDS ON ME GOES WHERE MY LAYOUT TAKES ME (a moveTo on me, a holder granting me another place: a
  # document reflowing above me, my page's letterbox moving me, a toolbox docking beside me). I MOVE to my
  # granted top left first, and my move carries every child of mine with it (_applyMoveTo, the float-follow
  # every move does: ClippingWdgt._applyMoveBy): my pending stamp (pendingStamp), the caret in it (a caret
  # stands on its text's parent, WorldWdgt.edit), the island a turn wraps a text of mine in, a mark whose stroke
  # is open on me. So each keeps its offset from my top left, and a stretch of me keeps that offset too, not the
  # drawing pixel under it (a mark's raster lands by its grid pixels all the same: takeAsPaint). Then I
  # take my granted extent (_applyGrantedBounds, which by now has no distance to translate). A handle on me
  # rides the move and is put back in place right after (super: the corner-internal step); the tool's feedback
  # rides it and is placed again over its declared box once a cycle, after layout
  # (WorldWdgt.reconcileToolFeedback). All of it inside my one repaint unit (_repaintAsOneUnit), whose cover is
  # my whole box where I was painted and where I am.
  _reLayout: (newBoundsForThisLayout) ->

    newBoundsForThisLayout = @__calculateNewBoundsWhenDoingLayout newBoundsForThisLayout

    if @_handleCollapsedStateShouldWeReturn() then return

    @_repaintAsOneUnit =>
      @_applyMoveTo newBoundsForThisLayout.origin
      @_applyGrantedBounds newBoundsForThisLayout

    super
    @_markLayoutAsFixed()

  # ===== the pointer =====

  # MY WHOLE BOX TAKES THE POINTER, whatever my pixels' alpha (as a canvas I would answer pixel by pixel,
  # CanvasAppearance), so a press anywhere on me is a press on the drawing, a paper that lets what is behind
  # me show through included, and a hover anywhere on me shows where the tool in my reach would land
  # (ActivePointerWdgt._showTheToolInReach). Over my pending stamp's box the stamp is met, on its lines or off
  # them: on them it stands in front of me, and off them (its claim loose there, TextWdgt.yieldsPointerAt) I
  # am the firm ancestor a loose stamp is met through (ActivePointerWdgt.topWdgtUnderPointer).
  catchesPointerAt: (aPoint) ->
    @boundsContainPoint aPoint

  # MY PENDING STAMP IS NOT LIFTED OFF ME. A drag that starts on it finds nothing to lift
  # (Widget.findFirstLooseWidget asks me this of the child the climb came through, before it asks the child
  # whether it grabs to me), so the drag is never a carry off my drawing that would stamp it as a drop and
  # leave it on the desktop. While a tool is in my reach I keep its press (pressBegan) and the drag is the
  # text's own to use: a selection while it holds the caret, nothing otherwise; with none, its press climbs
  # on, and a pane around me may take the drag for a scroll. Answered from my field, so no flip of my mode
  # (my flip to edit mode unlocks my children: Widget._enableDragsDropsAndEditingNoSettle), no save and no
  # copy undoes it; any other child of mine (the island a turn wraps a text of mine in) is asked of as any
  # child is.
  takesNoDragThrough: (aWdgt) ->
    aWdgt is @pendingStamp

  # WHILE A TOOL IS IN MY REACH (_toolClassInReach) a drag that starts on me is that tool's stroke, one that
  # starts on my pending stamp the text's own (a selection in it), and nothing competes for either. The hand
  # asks this of a press's ancestry (ActivePointerWdgt._touchPressArmsAtOnce) to know whether a FINGER must
  # press and hold before its drag means what a mouse drag means. A press on me lays the stroke, which arms at
  # once without asking (ActivePointerWdgt._beginHostedStroke); the ones that ask are presses that climb to me
  # from a widget keeping its press on me -- my pending stamp, chrome standing on me --, and they never hold
  # first either, though a pane around me can scroll. With none (view mode, a holder holding no tool) I own no
  # drag, and a finger's drag on me scrolls the pane around me.
  ownsDragsStartingOnMe: ->
    @_toolClassInReach()?

  # THE TOOL CLASS IN MY REACH NOW, or undefined for none: none while I take no marks (takesMarks: my edit
  # mode, which the container coordinating me sets -- a Drawings Maker's edit toggle reaches me there, through
  # the Maker's pane, which flips its page (DrawingViewportWdgt's edit mode cores), and the page's own toggle
  # reaches the Maker's bar through that pane -- and view mode around me, up to the nearest window with an
  # edit toggle), else the tool class my holder of the tool names (User.toolClassHeldFor: a holder holding
  # nothing, or a name that names no tool, gives none). The hand's climb asks the same two questions of the
  # surface it finds (ActivePointerWdgt.strokeHostOf). Asked at every use, so nothing has to tell me when
  # the answer changes, and never kept: an edit of a tool's code reaches my next stroke through the class
  # itself.
  _toolClassInReach: ->
    return undefined unless @takesMarks()
    User.toolClassHeldFor @

  # DO I TAKE MARKS: does a stroke begun on me, or on what stands on me, lay on me? While I am in edit mode and
  # sit in no view-mode content (Widget.sitsInViewModeContent, which starts at my parent: my own mode is asked
  # here). Asked by the hand's climb at a press and at a hover (ActivePointerWdgt.strokeHostOf), which lays
  # the stroke of the tool in my reach on the first widget up from the pressed one that answers it.
  takesMarks: ->
    @isInEditMode() and not @sitsInViewModeContent()

  # A PRIMARY PRESS THAT CLIMBS TO ME from what stands on me (Widget.pressBegan says what a receiver
  # answers): a press with a tool in my reach is the hand's stroke and reaches no widget
  # (ActivePointerWdgt._beginHostedStroke), so I am asked of the others. One on my pending stamp, while a
  # tool is in my reach (ownsDragsStartingOnMe), I KEEP: the text has raised what it stands in, as every
  # press does, and the press goes no further, so a pane around me that scrolls by a plain drag never takes
  # a drag from the text for a scroll. It opens no stroke: a click's release lands on the text, which puts
  # the caret back in it. Every other press I pass on, as any widget does.
  pressBegan: (pos) ->
    return false  if @ownsDragsStartingOnMe() and @pendingStamp?.isPointerTargetAt pos
    super

  # ===== a mark on me =====

  # MY GRID, the drawing's size (drawingExtent): what a mark on me lays whole pixels of. Its stroke takes it as it
  # opens (MarkWdgt.beginOn), and its verbs are told it (MarkWdgt.drawingExtent).
  gridExtentForMarks: ->
    @drawingExtent()

  # THE PAPER a mark on me lays where it lays paper (MarkWdgt.paper: an eraser's): my paper (paperColor)
  paperForMarks: ->
    @paperColor()

  # MY PICTURE, what a mark on me reads of me (MarkWdgt.pixelAt, MarkWdgt.fillAt): my painting, an ImageData in
  # drawing pixels at the pixel ratio, read in one go (_paintingPixelsUnder). With no `box`, my whole painting -- a
  # mark takes it once a stroke, at its first read, and keeps it. With `box`, a Rectangle of drawing pixels, only the
  # part of my painting it covers, the area a step told that box keeps (beginStep), and undefined where none of it
  # lies on my painting -- so a hover's read of one pixel (MarkWdgt.pixelAt with no stroke open) reads that pixel,
  # never my whole painting. My buffers are made if I have none, and nothing is marked painted: a read changes
  # nothing, and opens no step.
  pictureForMarks: (box) ->
    @_makePaintingBuffersIfMissing()
    @_paintingPixelsUnder box

  # A MARK WHOSE STROKE CLOSES ON ME IS KEPT AS MY PAINT (MarkWdgt.finishAt asks, at the release): its raster laid
  # into my painting, and the mark gone (takeAsPaint)
  keepsMarksAsPaint: ->
    true

  # A MARK WHOSE STROKE CLOSED ON ME BECOMES MY PAINT, and is gone (MarkWdgt.finishAt, where the mark laid anything
  # on my grid). Its raster holds pixels of my grid (MarkWdgt: every verb of it lays in my grid pixels, and its
  # raster grows and is cut by my grid as it stands), so its pixels are mine already: through my one picture-laying
  # body (_paintImage) I lay it where it stands, its top left at the grid pixel it stands on
  # (MarkWdgt.strokeRasterOrigin), 1 and 1, pixel for pixel, whatever size I show at. One step of my history, as a
  # stamp is one (_stampPictureOf): a step of its own, opened here where none is open and closed here whatever the
  # paint does -- a stroke opens none, laying on its mark alone until its release (aStrokeOpens) -- told the box the
  # stroke laid (MarkWdgt.strokeLaidBox), not the raster's wider one, which my funnel is told too: the raster lays
  # nothing past that box, so the step keeps my painting's pixels under it alone (beginStep), and what the release
  # reads of my painting follows the stroke, not my size. A step already open on me (a program's) it joins, telling
  # it nothing. Then the mark is destroyed, whatever the paint did.
  takeAsPaint: (mark) ->
    laid = mark.strokeLaidBox()
    opensItsOwnStep = !@_openStep?
    @beginStep laid  if opensItsOwnStep
    try
      @_paintImage mark.strokeRasterOrigin(), mark.strokeRaster(), (new Point 1, 1), laid
    finally
      @endStep()  if opensItsOwnStep
      mark.fullDestroy()
    return

  # ===== a stroke by a call =====

  # A STROKE BY A CALL: the stroke of the tool in my reach through `points`, whole drawing pixels (Points), one or
  # more -- the stroke a press at the first, pressed moves through the rest and a release at the last lay, on
  # their path (_openStrokeAt, MarkWdgt.goTo, _closeStrokeAt), each pixel handed on as the point in my plane at
  # its centre (planePointAtCentreOf), which the mark maps back to that very pixel: one step of my history, its
  # random source seeded as a press's, the tool's feedback gone and my pending stamp committed first by the
  # stroke's opening, as a press's are (ActivePointerWdgt._beginHostedStroke, aStrokeOpens). What a press does
  # as a PRESS is the pointer's and not done here: no window rises, no focus moves. A program's scripting-API
  # call, and the macro toolkit's stroke verbs' in script mode. REFUSED, by a thrown Refusal and before anything
  # changes, where a press would lay nothing -- no tool in my reach: I take no marks (view mode, view-mode
  # content around me), or a holder holds none -- or while a stroke is open on me (_aStrokeIsOpenOnMe). A list
  # with no point is an Error. Answers nothing: what it lays is one step of my history, which my undo takes back
  # (undo).
  # scripting API
  strokeThrough: (points) ->
    throw new Error "strokeThrough: a stroke goes through one point at least"  unless points?.length > 0
    toolClass = @_toolClassInReach()
    throw new Refusal "No paint tool\nreaches this drawing"  unless toolClass?
    throw new Refusal "A stroke is being\nlaid here"  if @_aStrokeIsOpenOnMe()
    world.toolFeedbackDeclared = undefined
    try
      @_openStrokeAt (@planePointAtCentreOf points[0]), toolClass
      @_strokeMark.goTo @planePointAtCentreOf each  for each in points[1..]
    finally
      @_closeStrokeAt @planePointAtCentreOf points[points.length - 1]  if @_strokeMark?
    return

  # IS A STROKE OPEN ON ME: does a mark whose stroke is open stand on me, as my child -- each child asked
  # (MarkWdgt.strokeIsOpen, a capability: a child that is no mark answers nothing). One fact, the mark's own, for a
  # call's stroke (strokeThrough) and for a press's the hand lays alike, from the stroke's opening until its release
  # has laid it into my painting or a cancel has destroyed it, through its own strokeEnded too, whoever still names
  # its mark then. The one question behind the refusals of a second stroke (strokeThrough) and of an undo or a redo
  # (_undoNoSettle, _redoNoSettle) while one is: an open stroke lays on its mark, and only its release lays it into
  # my painting, as my newest step (takeAsPaint), over the painting it found.
  _aStrokeIsOpenOnMe: ->
    @children.some (each) -> each.strokeIsOpen?()

  # A CALL'S STROKE OPENS at `planePoint`, a point in my plane, with an instance of `toolClass` (strokeThrough,
  # which first clears the tool's feedback): an instance of the class -- the one in reach as the stroke opens: a
  # colour picker that hands the hand back inside its strokeBegan keeps the rest of its stroke -- is made and
  # kept (_strokeMark), then its stroke opens on me (MarkWdgt.beginOn: I am told a stroke opens -- aStrokeOpens:
  # my pending stamp committed, with the settle that commit takes -- the mark stands on me as my front child,
  # and the stroke opens at the point's drawing pixel with a random source of its own, seeded with my next
  # stroke number, which runs its strokeBegan). The mark is kept before its hook runs, so a strokeBegan that
  # throws does so with the stroke open, and the call's close still closes it.
  _openStrokeAt: (planePoint, toolClass) ->
    @_strokeMark = new toolClass
    @_strokeMark.beginOn @, planePoint
    return

  # A CALL'S STROKE CLOSES at `planePoint`, a point in my plane (the call's last, strokeThrough): the mark ends
  # its stroke there (MarkWdgt.finishAt: its feedback gone, its strokeEnded run, then, whatever the hook did, the
  # mark taken as my paint -- takeAsPaint, one step of my history -- or, where it laid nothing, destroyed), and I
  # let it go once it has, as I hold it through its hook.
  _closeStrokeAt: (planePoint) ->
    try
      @_strokeMark.finishAt planePoint
    finally
      @_strokeMark = undefined
    return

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

  # ===== my pending stamp =====

  # A PENDING TEXT at the drawing pixel `at`, at `fontSize` and in `color` (the text tool's verb hands me the
  # pen's size and the ink as they stand now: MarkWdgt.openPendingText), typed in at once
  openPendingText: (at, fontSize, color) ->
    text = new TextWdgt "", fontSize: fontSize, color: color
    text.isEditable = true
    # it is always edited in place (StringWdgt.edit), never in a pop-out prompt, whose edit bypasses the
    # commit that stamps it
    text.alwaysEditsInline = true
    # it shows as locked to the panel it stands on (its menu offers "Unlock from panel"), as my flip back
    # to view mode locks it anyway. Its lift is refused by me, from my field (takesNoDragThrough), not by
    # the lock, which my flip to edit mode undoes
    text.lockToPanels()
    planePoint = @planePointOf at
    @_settleLayoutsAfter =>
      text._sizeToTextAndDisableFittingNoSettle()
      @_holdPendingStampNoSettle text, planePoint
    world.edit text

  # HOLD `widget` AS MY PENDING STAMP, its top left at `planePoint`, a point in my plane: the pending
  # stamp I held before, if any, is committed first (one is held at a time), the widget becomes my
  # child there, in front of my painting, named by my field, and the tool's feedback goes (its declaration
  # cleared: WorldWdgt.toolFeedbackDeclared), as it does whenever a pending stamp opens.
  # My pending stamp is the style I hand the text tools (textStyleSubject), so once the field names it
  # that style has moved, and the world is told so through its one funnel (WorldWdgt.noteStyleChanged),
  # so a text bar mirroring it re-reads it.
  # The core openPendingText settles.
  _holdPendingStampNoSettle: (widget, planePoint) ->
    @_layPendingStampNoSettle()
    @_addNoSettle widget
    widget._moveToNoSettle planePoint
    @pendingStamp = widget
    world.noteStyleChanged @
    world.toolFeedbackDeclared = undefined

  # COMMIT MY PENDING STAMP, where no settle is open: a stroke opening on me (aStrokeOpens)
  _layPendingStamp: ->
    @_settleLayoutsAfter => @_layPendingStampNoSettle()

  # The core: my pending stamp, if I hold one, stamped into my drawing where it shows, with no shadow (my one
  # stamp verb, _stampPictureOf: one step of my history, or part of the step open on me), then destroyed,
  # which clears my field (_reactToChildRemoved).
  #   Its picture is the TEXT, never its edit state, so its selection is cleared before the picture is
  # taken (StringWdgt.clearSelection, settle-free: marks and the text's own repaint; a stamp that keeps
  # no marks has none to clear). A text typed in until the stroke that commits it has had its marks
  # cleared already, by the edit that stroke's press ended (WorldWdgt.stopEditing), but a copied or loaded
  # pending text carries its marks -- a copy and a save keep a text's selection -- with no caret to clear
  # them.
  _layPendingStampNoSettle: ->
    pending = @pendingStamp
    return unless pending?
    pending.clearSelection?()
    @_stampPictureOf pending, (@drawingPointAt pending.position()), noShadow: true
    pending._fullDestroyNoSettle()

  # ESC WHILE MY PENDING TEXT IS TYPED IN: the caret ends the edit and escalates `cancel` from the text to
  # me, its parent (CaretWdgt.cancel, Widget.escalateEvent), and I CANCEL the pending stamp -- it is
  # destroyed, and nothing is stamped
  cancel: ->
    @pendingStamp?.fullDestroy()

  # ===== a step =====

  # A STROKE OPENS ON ME (a stroke's mark tells me as its stroke opens, MarkWdgt.beginOn: a press's the hand
  # lays on me, or a call's, my strokeThrough): my pending stamp, if I hold one, is committed, a step of its own
  # (_layPendingStamp, with the settle that commit takes). The stroke opens no step: until its release it lays on
  # its mark and touches nothing of mine, and its release lays it into my painting as a step of its own
  # (takeAsPaint), so an undo takes the stroke back first and the stamp after it
  aStrokeOpens: ->
    @_layPendingStamp()  if @pendingStamp?
    return

  # OPEN A STEP: keep my painting as the step finds it, so its close can keep, of it, what the step's painters
  # change through my funnel (endStep). Told `box`, a Rectangle of drawing pixels its painters paint inside and
  # nowhere else, it keeps my painting's pixels under that box alone, read in one go (_paintingPixelsUnder: the
  # area _paintingAreaOf gives; nothing where the box lies off my painting), so what opening a step reads follows
  # what its painters paint, not my painting's size; told none, it keeps my whole painting, which its close cuts
  # down to what its painters said they changed. Either way it keeps my painting's size, which its close asks
  # again. A step opened while one is open replaces it. Where none is open, a mark taken as my paint (takeAsPaint)
  # and a stamp (_stampPictureOf) open one told the box they paint, and a clear (clear), which paints my whole
  # drawing, one told none; a program painting straight into my drawing through my funnel holds what it paints as
  # one step with it. While one stands open my undo and my redo refuse (_undoNoSettle, _redoNoSettle).
  beginStep: (box) ->
    @_makePaintingBuffersIfMissing()
    painting = @behindTheScenesBackBuffer
    @_openStep =
      box: box
      pixels: @_paintingPixelsUnder box
      paintingExtent: new Point painting.width, painting.height
    @_openStepDamage = undefined

  # CLOSE THE OPEN STEP, keeping what its painters changed as one step of my history, which an undo takes back.
  # A step told its box (beginStep) records the area it kept, its pixels as it kept them: a step told its box
  # paints nowhere else, which its opener answers for (takeAsPaint and _stampPictureOf tell my funnel that same
  # box). A step told none records the rectangle of my painting its painters told my funnel they change
  # (getContextForPainting) -- drawing pixels times the pixel ratio, rounded outward and clipped to my painting
  # (_paintingAreaOf) -- cut, as the step found it, out of the whole picture it kept (_pixelsCutOut). Either
  # records nothing where no painter touched it, where its area lies off my painting, or where my painting changed
  # size while it stood open (what it kept is of another painting). A mark taken as my paint (takeAsPaint), a
  # stamp (_stampPictureOf) and a clear (clear) each close the one they opened.
  endStep: ->
    kept = @_openStep
    damage = @_openStepDamage
    @_openStep = undefined
    @_openStepDamage = undefined
    return unless kept? and damage? and @_paintingIsTheSizeOf kept.paintingExtent
    area = @_paintingAreaOf kept.box ? damage
    return unless area?
    pixels = if kept.box? then kept.pixels else @_pixelsCutOut kept.pixels, area
    @_recordStep {x: area.left(), y: area.top(), pixels}

  # Is my painting `extent` in size (a Point of my painting's own pixels: the size an open step found it)?
  _paintingIsTheSizeOf: (extent) ->
    painting = @behindTheScenesBackBuffer
    painting? and extent.x is painting.width and extent.y is painting.height

  # THE RECTANGLE OF MY PAINTING that `damage`, a rectangle of drawing pixels, covers: in my painting's
  # own pixels (the drawing's times the pixel ratio), its edges rounded outward and clipped to my
  # painting; undefined where none of it lies on my painting
  _paintingAreaOf: (damage) ->
    painting = @behindTheScenesBackBuffer
    left = Math.max 0, Math.floor damage.left() * ceilPixelRatio
    top = Math.max 0, Math.floor damage.top() * ceilPixelRatio
    right = Math.min painting.width, Math.ceil damage.right() * ceilPixelRatio
    bottom = Math.min painting.height, Math.ceil damage.bottom() * ceilPixelRatio
    new Rectangle left, top, right, bottom  if right > left and bottom > top

  # THE PIXELS OF `area`, a rectangle of my painting, cut out of `whole`, an ImageData of my whole
  # painting: copied row by row into one ImageData of the area's size, made by my painting's own
  # context, so it is each backend's own kind (SWCanvas reads and writes an ImageData whole, at a point)
  _pixelsCutOut: (whole, area) ->
    cut = @behindTheScenesBackBufferContext.createImageData area.width(), area.height()
    rowBytes = area.width() * 4
    for row in [0...area.height()]
      start = ((area.top() + row) * whole.width + area.left()) * 4
      cut.data.set whole.data.subarray(start, start + rowBytes), row * rowBytes
    cut

  # MY PAINTING'S PIXELS UNDER `box`, a Rectangle of drawing pixels, as an ImageData read in one go: the rectangle
  # of my painting it covers (_paintingAreaOf: its edges rounded outward and clipped to my painting), undefined
  # where none of it lies on my painting; with no `box`, my whole painting (_wholePainting). The one read of a part
  # of my painting: what a mark reads of me (pictureForMarks) and what a step keeps (beginStep)
  _paintingPixelsUnder: (box) ->
    return @_wholePainting()  unless box?
    area = @_paintingAreaOf box
    @behindTheScenesBackBufferContext.getImageData area.left(), area.top(), area.width(), area.height()  if area?

  # MY WHOLE PAINTING'S PIXELS, an ImageData read in one go (_paintingPixelsUnder told no box): what a step told
  # no box keeps (beginStep: a clear's, a program's), what a mark's open stroke reads of me (pictureForMarks asked
  # for no box: a fill floods it, MarkWdgt.fillAt), and what my drawing's pixels are read from (drawingPixels)
  _wholePainting: ->
    painting = @behindTheScenesBackBuffer
    @behindTheScenesBackBufferContext.getImageData 0, 0, painting.width, painting.height

  # ===== the painting's pixels =====

  # THE SEED OF THE STROKE BEGINNING NOW: my count of strokes (strokesBegun) counted on by one, and
  # answered. A stroke's mark asks it as its stroke opens (MarkWdgt.beginOn), for the stroke's random source.
  nextStrokeSeed: ->
    @strokesBegun += 1

  # THE COLOUR OF THE DRAWING PIXEL `at` in my painting, or undefined off it: read as a raster's pixel
  # is read (BackBuffer.pixelColorAt, over my painting), at the drawing pixel's top left in my
  # painting's own pixels (PictureFlood.pixelOf). My painting is opaque -- made of paper, and every painter
  # composites over it -- so the colour is a plain one; where nothing is painted, my paper. My buffers are made
  # if I have none, and nothing is marked painted: a read changes nothing, and opens no step.
  paintingColorAt: (at) ->
    @_makePaintingBuffersIfMissing()
    return undefined unless PictureFlood.pixelOf(@behindTheScenesBackBuffer, at)?
    new BackBuffer(@behindTheScenesBackBuffer, @behindTheScenesBackBufferContext).pixelColorAt at

  # MY DRAWING'S PIXELS, read whole: an ImageData the drawing's size (drawingExtent), each pixel the colour of that
  # drawing pixel as paintingColorAt reads it -- my painting's pixel at the square's top left -- so a program reads
  # the same pixels at every pixel ratio. A read of the whole drawing where paintingColorAt reads one pixel; as it
  # does, it makes my buffers if I have none, marks nothing painted and opens no step.
  # scripting API
  drawingPixels: ->
    @_makePaintingBuffersIfMissing()
    grid = @drawingExtent()
    whole = @_wholePainting()
    pixels = @behindTheScenesBackBufferContext.createImageData grid.x, grid.y
    for y in [0...grid.y]
      for x in [0...grid.x]
        from = (y * ceilPixelRatio * whole.width + x * ceilPixelRatio) * 4
        to = (y * grid.x + x) * 4
        pixels.data[to + channel] = whole.data[from + channel] for channel in [0...4]
    pixels

  # ===== undo and redo =====

  # The undo protocol, as a text's caret answers it (CaretWdgt): what an Undo or Redo cell and the
  # undo keys ask of whatever they act on (WorldWdgt.undoSubject). Mine acts on my history: a step is
  # a stroke, a stamp (_stampPictureOf) or a size change (_setDrawingExtentNoSettle). An undo or a
  # redo SWAPS the step with the drawing -- a paint step's rectangle of pixels with the pixels now
  # there, a size step's painting, grid and extent with those now standing -- so the step taken holds
  # what it replaced, and the redo takes that back. Pixels and size only: what a first paint sets
  # (getContextForPainting) stays as it stands, so a drawing whose every step is undone still reads
  # as painted. Neither acts while a stroke is open on me (_aStrokeIsOpenOnMe) -- its release lays it into
  # my painting as my newest step, over the painting it found (takeAsPaint) -- and each refuses in words
  # then, "A stroke is under way": canUndo answers as my history stands, so the
  # Undo cell and the undo keys meet that refusal too, and say it in a bubble beside the hand
  # (EditorContentPropertyChangerButtonWdgt.activated, WorldWdgt.processKeyDownAsFocusVerb). With nothing to
  # take back, or to bring again, each refuses in words too, "Nothing to undo": the cells and the keys ask
  # canUndo / canRedo first (UndoButtonWdgt.canReader), so only a program's call meets that one. Nor does either
  # act while a step of mine stands open (_openStep), refusing in words of its own, "A step is under way": only a
  # program's beginStep ... endStep holds one open across calls (a mark taken as paint, a stamp and a clear open
  # theirs and close them in the one call), and an undo swaps a step's pixels straight into my painting, past my
  # funnel, while the open step keeps as its "before" my painting from before that swap -- closed, it would keep,
  # wherever its painters and the swap met, the undone step's pixels as what an undo of it puts back.

  # Have I a step to undo?
  # scripting API
  canUndo: ->
    !!@_history?.canUndo()

  # Have I a step to redo?
  # scripting API
  canRedo: ->
    !!@_history?.canRedo()

  # TAKE MY NEWEST STEP BACK: a program's undo of a drawing, the Undo cell's and the undo key's. Read back by
  # canUndo / canRedo.
  # scripting API
  undo: ->
    @_settleLayoutsAfter => @_undoNoSettle()

  _undoNoSettle: ->
    throw new Refusal "Nothing\nto undo"  unless @canUndo()
    throw new Refusal "A stroke is\nunder way"  if @_aStrokeIsOpenOnMe()
    throw new Refusal "A step is\nunder way"  if @_openStep?
    @_swapWithDrawingNoSettle @_changingMyHistory => @_history.takeForUndo()

  # BRING THE STEP UNDONE LAST AGAIN: a program's redo of a drawing, the Redo cell's and the redo key's. Read back
  # by canRedo / canUndo.
  # scripting API
  redo: ->
    @_settleLayoutsAfter => @_redoNoSettle()

  _redoNoSettle: ->
    throw new Refusal "Nothing\nto redo"  unless @canRedo()
    throw new Refusal "A stroke is\nunder way"  if @_aStrokeIsOpenOnMe()
    throw new Refusal "A step is\nunder way"  if @_openStep?
    @_swapWithDrawingNoSettle @_changingMyHistory => @_history.takeForRedo()

  # SWAP `step` WITH THE DRAWING: a paint step's pixels (it holds `pixels`), else a size step's size
  _swapWithDrawingNoSettle: (step) ->
    if step.pixels? then @_swapPixelsWith step else @_swapSizeWithNoSettle step

  # A paint step's rectangle of my painting: the pixels it holds put back, the pixels they replace
  # kept in it. My painting is the one the step was taken on: the steps after it are undone first, and
  # a size step gives back the very painting it replaced.
  _swapPixelsWith: (step) ->
    context = @behindTheScenesBackBufferContext
    replaced = context.getImageData step.x, step.y, step.pixels.width, step.pixels.height
    context.putImageData step.pixels, step.x, step.y
    step.pixels = replaced
    @_paintingChanged()

  # A size step's painting, grid and extent: the drawing takes them through the size core
  # (_takeDrawingSizeNoSettle), and the step keeps those they replace (_drawingSizeAsItStands)
  _swapSizeWithNoSettle: (step) ->
    replaced = @_drawingSizeAsItStands()
    @_takeDrawingSizeNoSettle step.painting, step.grid, step.extent
    step.painting = replaced.painting
    step.grid = replaced.grid
    step.extent = replaced.extent

  # KEEP `step` in my history (DrawingHistory.record), the history made with the first step kept
  _recordStep: (step) ->
    @_changingMyHistory =>
      @_history ?= new DrawingHistory
      @_history.record step

  # RUN `change`, a change of my history, and answer what it answers; where it flips what I answer to
  # canUndo or canRedo, the world hears of it (WorldWdgt.noteUndoAnswersChanged), so the Undo and Redo
  # cells read me again. A step that leaves both answers as they were tells no one.
  _changingMyHistory: (change) ->
    couldUndo = @canUndo()
    couldRedo = @canRedo()
    answer = change()
    world.noteUndoAnswersChanged()  if @canUndo() isnt couldUndo or @canRedo() isnt couldRedo
    answer

  # ===== the drawing's size =====

  # THE DRAWING'S SIZE, in pixels: the grid my painting lives on (extentWhenCanvasGotDirty, fixed at
  # the first paint) once anything is painted, else my extent, which a first paint would fix as the
  # grid. The tool's feedback reads it to lay itself over the drawing's pixels (ToolFeedbackWdgt.showFeedback).
  # scripting API
  drawingExtent: ->
    @extentWhenCanvasGotDirty ? @extent()

  # THE DRAWING PIXEL UNDER `pos`, a point in my plane (a pointer handler's mapped `pos`, a dropped
  # widget's position): whole pixels of the drawing's grid (drawingExtent), counted from its top left,
  # the pixel whose square holds the point. The ONE mapping from where I show to what I hold: a stroke's
  # mark maps each point of its stroke through it once (MarkWdgt.beginOn, goTo, finishAt, hoverAt), and a
  # stamp's caller maps the stamped widget's top left through it (a drop on me, my commit of my pending
  # stamp). A point off my box maps off the grid, where nothing paints.
  drawingPointAt: (pos) ->
    grid = @drawingExtent()
    new Point Math.floor((pos.x - @left()) * grid.x / @width()), Math.floor((pos.y - @top()) * grid.y / @height())

  # THE POINT IN MY PLANE WHERE THE DRAWING PIXEL `at` SHOWS: its square's top left, in whole pixels
  # (rounded up, so the point maps back to `at` through drawingPointAt wherever I show the drawing at
  # its size or larger) -- the mapping's inverse, for what stands over a drawing pixel: my pending stamp
  # (openPendingText) and the tool's feedback (ToolFeedbackWdgt.showFeedback)
  planePointOf: (at) ->
    grid = @drawingExtent()
    new Point @left() + Math.ceil(at.x * @width() / grid.x), @top() + Math.ceil(at.y * @height() / grid.y)

  # THE POINT IN MY PLANE AT THE CENTRE OF THE DRAWING PIXEL `at`, fractional wherever I show the drawing at
  # another size than its grid's: what a stroke named in drawing pixels passes through
  # (strokeThrough). The centre, never the corner planePointOf answers, because the
  # centre is what drawingPointAt maps back to `at` at EVERY scale -- it stands half a pixel inside the
  # pixel's square, never on its edge, while the corner, rounded to a whole point, lands in another pixel
  # wherever I show the drawing smaller than its grid -- so a stroke by a call lays the very pixels it names.
  planePointAtCentreOf: (at) ->
    grid = @drawingExtent()
    new Point @left() + (at.x + 0.5) * @width() / grid.x, @top() + (at.y + 0.5) * @height() / grid.y

  # SET THE DRAWING'S SIZE to `extent`, a Point of whole pixels from 1 to 2000 a side (a fraction is rounded),
  # keeping what is painted where it is and at its scale: the picture stays at the top left, a larger drawing adds
  # paper right and below, a smaller one crops it. A size change is one step of my history, an undo takes it back;
  # the size the drawing has is nothing to do, and records nothing. A size I cannot take is REFUSED (a Refusal,
  # thrown by my core before anything changes): one off that range, or any while I take no size where I stand
  # (_takesADrawingSize). A program's scripting-API call, and where the "Canvas size…" prompt's answer reaches me
  # (setDrawingExtentFromText). Answers nothing: the step it records is my undo's to take back.
  # scripting API
  setDrawingExtent: (extent) ->
    return if extent.round().equals @drawingExtent()
    @_settleLayoutsAfter => @_setDrawingExtentNoSettle extent

  # The non-settling core. I size my drawing through the page I stand in, while it places itself
  # (_takesADrawingSize); anywhere else I take no size, and say so -- a stack or a window grants its page its
  # size, so a size set there would only regrid my picture into a box that does not follow (a prompt left
  # pinned can still answer after my page has moved into one). The drawing takes the size through the
  # core an undo and a redo take theirs through (_takeDrawingSizeNoSettle): a drawing never painted
  # just takes the extent, a painted one a fresh painting at it, onto which its old painting is drawn
  # at its top left at the old grid's physical size, 1:1 (_drawAtItsTopLeft). The drawing as it stood
  # is recorded as the step, its old painting whole (_drawingSizeAsItStands).
  _setDrawingExtentNoSettle: (extent) ->
    throw new Refusal "This drawing takes\nno size here" unless @_takesADrawingSize()
    extent = extent.round()
    unless 1 <= extent.x <= 2000 and 1 <= extent.y <= 2000
      throw new Refusal "A drawing is 1 to 2000\npixels a side"
    step = @_drawingSizeAsItStands()
    @_takeDrawingSizeNoSettle undefined, extent, extent
    @_drawAtItsTopLeft step.painting, step.grid  if step.painting?
    @_recordStep step
    return

  # THE DRAWING'S SIZE AS IT STANDS, as a size step keeps it (DrawingHistory): my painting while
  # anything is painted (none for a drawing never painted, whose painting my re-lay remakes at my
  # extent: _reLayoutSelf), the grid it lives on, and my page's extent.
  _drawingSizeAsItStands: ->
    painting: (@behindTheScenesBackBuffer  if @anythingPaintedYet)
    grid: @extentWhenCanvasGotDirty
    extent: @parent.extent()

  # THE DRAWING TAKES A SIZE -- the ONE core the size change, its undo and its redo go through: a
  # painted drawing takes `painting` (a fresh painting of paper where none is given: a size change's
  # new one, or the drawing an undo finds never painted when the step was taken), its grid `grid`
  # (`extent` where none is given), and my page's ratio follows the grid (as a first paint sets it:
  # getContextForPainting); a drawing never painted keeps its painting, which my re-lay remakes. Then
  # my page takes `extent` while it places itself, so it lays me at the grid's scale again; a holder
  # granting my page its size keeps granting it, and my picture shows at the size granted. A new ratio
  # re-lays my page even where its extent already is `extent` (StretchableWidgetContainerWdgt.setRatio),
  # so my box always follows the grid. A painted drawing's new painting says so (_paintingChanged), so
  # what I show follows it even where my box does not move and the buffer I show stays: a page
  # already at `extent` and at the grid's ratio, or one a holder keeps granting the same size.
  _takeDrawingSizeNoSettle: (painting, grid, extent) ->
    page = @parent
    if @anythingPaintedYet
      grid ?= extent
      if painting? then @_adoptPainting painting else @_createNewBehindTheScenesBuffer grid
      @extentWhenCanvasGotDirty = grid
      page?.setRatio? grid.x / grid.y
      @_paintingChanged()
    page._setExtentNoSettle extent  if page?.setRatio? and page.isFreeFloating()

  # MY PAINTING BECOMES `painting`, a painting a size step kept: its context taken off it and left at
  # the pixel ratio's scale, as a fresh painting's is (_createNewBehindTheScenesBuffer)
  _adoptPainting: (painting) ->
    @behindTheScenesBackBuffer = painting
    @behindTheScenesBackBufferContext = painting.getContext "2d"
    @behindTheScenesBackBufferContext.setTransform 1, 0, 0, 1, 0, 0
    @behindTheScenesBackBufferContext.useLogicalPixelsUntilRestore()

  # DRAW `painting`, an old painting on the grid `grid`, onto mine at its top left, 1:1: at that
  # grid's physical size
  _drawAtItsTopLeft: (painting, grid) ->
    context = @behindTheScenesBackBufferContext
    context.save()
    context.setTransform 1, 0, 0, 1, 0, 0
    context.drawImage painting, 0, 0, painting.width, painting.height,
      0, 0, grid.x * ceilPixelRatio, grid.y * ceilPixelRatio
    context.restore()

  # THE "Canvas size…" PROMPT'S ANSWER, as typed: two whole numbers with an `x` or a `×` between them, spaces
  # free around each ("542 x 415"), handed to my size funnel (setDrawingExtent) as a person's gesture: a size
  # the funnel refuses (off its range, or a prompt left pinned answering after my page moved where I take no
  # size) is said in a bubble beside the hand (Refusal.saidBy). Text that is no size, and the size the drawing
  # has, change nothing and say nothing. A prompt callback: it takes the one value delivered.
  setDrawingExtentFromText: (text) ->
    typed = /^\s*(\d+)\s*[x×]\s*(\d+)\s*$/.exec String text
    return unless typed?
    extent = new Point (parseInt typed[1], 10), (parseInt typed[2], 10)
    Refusal.saidBy @, => @setDrawingExtent extent

  # the "Canvas size…" row's action: the house's text prompt, pre-filled with the drawing's size as
  # "W x H", its answer handed to setDrawingExtentFromText
  canvasSizePopout: (menuItem) ->
    extent = @drawingExtent()
    @prompt menuItem.parent.promptTitleAsking("canvas\nsize:"), @, "setDrawingExtentFromText",
      defaultContents: "#{extent.x} x #{extent.y}"

  # DO I KEEP MY BORDER? Yes, except while I am the drawing of a pane that crosses it: a Draw window's
  # pane, standing in its window's room and scrolling me both ways (DrawingViewportWdgt
  # .crossesItsDrawingsBorder), where the pane's edges cut the drawing and a border along some of my
  # sides would read as the drawing's end. Everywhere else -- on the pane at any other size, in a
  # document, on the desk, out of my page -- my border is my drawing's edge. Asked at every paint
  # (_surfaceStroke), so it follows the pane's scrolling as the pane's resize repaints me.
  _keepsItsBorder: ->
    not @parent?._paneShowingMeAsItsPage?()?.crossesItsDrawingsBorder()

  # my border, the panel's (PanelWdgt._surfaceStroke), while I keep it (_keepsItsBorder), else none
  _surfaceStroke: ->
    return undefined unless @_keepsItsBorder()
    super

  # DO I TAKE A DRAWING SIZE? While I stand in a page (my parent answers setRatio, the stretchable
  # container's ratio lock) that places itself (Widget.isFreeFloating: no holder's spec owns its
  # placement -- a Draw window's page on its pane's plane, a page bare on the desktop): that page takes
  # the size I set (_setDrawingExtentNoSettle) -- and while I am not in view mode: a size is an edit,
  # and content in view mode refuses editing whatever asks (Widget.sitsInViewModeContent), as a text's
  # menu then offers none of its editing rows. The one condition of my "Canvas size…" row in both
  # menus that offer it, and of the size itself.
  _takesADrawingSize: ->
    !!(@parent?.setRatio? and @parent.isFreeFloating()) and not @sitsInViewModeContent()

  # MY "Canvas size…" ROW, while I take a drawing size (_takesADrawingSize). The one statement of the
  # row, in the two menus that offer it: my rows in a developer's menu (addWidgetSpecificMenuEntries)
  # and, in user mode, the menu I then build (_addUserModeMenuEntries).
  _addCanvasSizeMenuEntry: (menu) ->
    menu.addMenuItem "Canvas size…", @, "canvasSizePopout", toolTip: "the drawing's size\nin pixels"  if @_takesADrawingSize()

  # my rows, then "Canvas size…" (_addCanvasSizeMenuEntry)
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @_addCanvasSizeMenuEntry menu

  # MY USER-MODE MENU (Widget.buildContextMenu: a widget offering rows a person uses in user mode
  # gets a menu of its own holding them). I offer one row, "Canvas size…", under the condition of my
  # developer's row (_takesADrawingSize); elsewhere I offer none and answer no title, so a right-click
  # or a press-and-hold on me climbs on as it does from any widget. The title is the person's word for
  # what they pressed: the name of the pane showing my page as its one page
  # (StretchableWidgetContainerWdgt._paneShowingMeAsItsPage: a Draw window's pane is a "drawing"); a
  # page no pane shows -- one bare on the desktop -- leaves my own name.
  _userModeMenuTitle: ->
    return undefined unless @_takesADrawingSize()
    @parent._paneShowingMeAsItsPage()?.colloquialName() ? @colloquialName()

  _addUserModeMenuEntries: (menu) ->
    @_addCanvasSizeMenuEntry menu

