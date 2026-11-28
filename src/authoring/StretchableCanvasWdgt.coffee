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

class StretchableCanvasWdgt extends CanvasWdgt

  anythingPaintedYet: false
  extentWhenCanvasGotDirty: undefined

  behindTheScenesBackBuffer: undefined
  behindTheScenesBackBufferContext: undefined


  # No changes of position or extent should be
  # performed in here.
  # There is really little hope to cache this buffer
  # cross-widget, unless you key the buffer with the
  # order of all the primitives and their
  # parameters. So if user wants a cache it will have to specify
  # a dedicated one in here. See textWidget for an example.
  _createRefreshOrGetBackBuffer: ->

    extent = @extent()

    if !@backBuffer?
      @_createNewFrontFacingBuffer extent

    # little shortcut: if nothing has been painted yet then
    # we can omit painting the big canvas on the small one,
    # just clean up the small canvas
    paper = @color ? @_surfaceFill()
    if !@anythingPaintedYet and paper?
      @backBuffer.canvasContext.fillStyle = paper.toString()
      @backBuffer.canvasContext.fillRect 0, 0, extent.x * ceilPixelRatio, extent.y * ceilPixelRatio

    # if something *has* been painted then
    # we need to paint the "behind the scenes" buffer into the
    # one we show on screen
    if @anythingPaintedYet
      @backBuffer.canvasContext.setTransform 1, 0, 0, 1, 0, 0
      @backBuffer.canvasContext.scale @width()/@extentWhenCanvasGotDirty.x, @height()/@extentWhenCanvasGotDirty.y
      @backBuffer.canvasContext.drawImage @behindTheScenesBackBuffer, 0, 0

    
    # we leave the context with the correct pixel scaling.
    # ALWAYS leave the context with the correct pixel scaling.
    @backBuffer.canvasContext.useLogicalPixelsUntilRestore()
    return @backBuffer


  # don't need this at the moment, you'd need to
  # clear both backbuffers and invoke a @parent?.resetRatio?()
  # since once it's empty you can really let the user re-think
  # the aspect ratio of her painting
  clear: (color = @color) ->
    throw new Error "not implemented yet"

  _createNewBehindTheScenesBuffer: (extent) ->
    @behindTheScenesBackBuffer = HTMLCanvasElement.createOfPhysicalDimensions extent.scaleBy ceilPixelRatio
    @behindTheScenesBackBufferContext = @behindTheScenesBackBuffer.getContext "2d"

    paper = @color ? @_surfaceFill()
    if paper?
      @behindTheScenesBackBufferContext.fillStyle = paper.toString()
      @behindTheScenesBackBufferContext.fillRect 0, 0, extent.x * ceilPixelRatio, extent.y * ceilPixelRatio

    # we leave the context with the correct scaling.
    # ALWAYS leave the context with the correct pixel scaling.
    @behindTheScenesBackBufferContext.useLogicalPixelsUntilRestore()

  # A RESTORED canvas comes back with its painting -- behindTheScenesBackBuffer is CONTENT and rides a
  # save as a $Canvas record -- but without the painting's context: a canvas context is a derived
  # value the Serializer drops and the Deserializer does not rebuild, and getContextForPainting,
  # every paint tool's way in, reads it. (A duplicate needs nothing here: the Duplicator rebuilds the
  # context off the copied canvas, and getContextForPainting re-lays its transform on every call.)
  _afterDeserialization: ->
    if @behindTheScenesBackBuffer?
      @behindTheScenesBackBufferContext = @behindTheScenesBackBuffer.getContext "2d"
      @behindTheScenesBackBufferContext.useLogicalPixelsUntilRestore()

  _createNewFrontFacingBuffer: (extent) ->
    canvas = HTMLCanvasElement.createOfPhysicalDimensions extent.scaleBy ceilPixelRatio
    context = canvas.getContext "2d"


    # we leave the context with the correct scaling.
    # ALWAYS leave the context with the correct pixel scaling.
    context.useLogicalPixelsUntilRestore()
    @backBuffer = new BackBuffer canvas, context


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


  getContextForPainting: ->
    # handing out my painting context means my pixels are about to be
    # mutated, so self-invalidate here — the one seam every painter goes
    # through (the injected tool sources, _paintImage). Callers must not
    # reach back with a _changed() of their own (widget-citizenship point 2);
    # marking before the strokes land is equivalent to after, since broken
    # rects are fleshed out at end-of-cycle flush from last-painted + current bounds.
    @_changed()
    # only set ratio with the first paint operation
    # the following ones don't change it
    if @parent?.setRatio? and !@parent.ratio?
      @parent.setRatio @width() / @height()
      @extentWhenCanvasGotDirty = @extent()
      @anythingPaintedYet = true

    @behindTheScenesBackBufferContext.setTransform 1, 0, 0, 1, 0, 0
    @behindTheScenesBackBufferContext.useLogicalPixelsUntilRestore()

    @behindTheScenesBackBufferContext.scale @extentWhenCanvasGotDirty.x/@width(), @extentWhenCanvasGotDirty.y/@height()

    @behindTheScenesBackBufferContext.translate -@bounds.origin.x, -@bounds.origin.y
    return @behindTheScenesBackBufferContext

  # TODO don't need this at the moment, you'd need to
  # paint on the "behind the scenes" backbuffer
  # (a line primitive stays on the raster's owner -- see CanvasWdgt.drawLine)
  drawLine: (start, dest, lineWidth, color) ->
    throw new Error "not implemented yet"

  _paintImage: (pos, image) ->
    # public-call-sanctioned: getContextForPainting is public canvas API — user-facing injected
    # live-code calls it (PaintToolbarWdgt's tool sources), so it stays public.

    extent = @extent()
    if !@backBuffer?
      @_createNewFrontFacingBuffer extent

    if !@behindTheScenesBackBuffer?
      @_createNewBehindTheScenesBuffer extent

    contextForPainting = @getContextForPainting()

    # Hi-dpi: the widget image is 2x logical size, but pos (from the mouse) is logical.
    # Undo the 2x scale here, then re-apply it explicitly just for the positioning below.

    @behindTheScenesBackBufferContext.scale 1/ceilPixelRatio, 1/ceilPixelRatio
    contextForPainting.drawImage image, pos.x * ceilPixelRatio, pos.y * ceilPixelRatio

    # put back the scaling so it's right again.
    # (always leave the scaling correct)
    # TODO: you could use a save() / restore() here to avoid
    # the anti-scaling followed by re-scaling introducing any artifacts
    # due to rounding errors
    @behindTheScenesBackBufferContext.useLogicalPixelsUntilRestore()

  # I STAMP WHAT IS DROPPED ON ME: a drop paints the dropped widget's picture into my image and hands
  # the widget itself back to the world (_reactToChildDropped below), so a drop never leaves a live
  # widget in me. Asked through ?() by the container holding me
  # (StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets): a creator's click ends in the same
  # kind of result a drop would, so a drawing takes no click-placed widget and the click passes over
  # it (CreatorWdgt.activated). Asked by the hand too: a stamp keeps its pixels for good, so a release
  # whose drop would land on me a widget whose own text's glyph atlas is not in yet waits until it is
  # (ActivePointerWdgt.landingWouldBakeColdText): a drop made through the input queue stamps the letters.
  stampsDroppedWidgets: -> true

  # Runs inside the drop's single settle: re-home the dropped widget through the non-settling add core.
  # A stamp is a picture of what shows: a widget not shown -- one whose paint threw and was banned and
  # hidden (WorldWdgt.notePaintError) -- is handed back unstamped, and its paint is never run again here.
  _reactToChildDropped: (droppedWidget) ->
    if droppedWidget.visibleBasedOnIsVisibleProperty()
      @_paintImage droppedWidget.position(), droppedWidget.fullImage(forceShadow: true)
    world._addNoSettle droppedWidget, beingDropped: true
  
  _reLayout: (newBoundsForThisLayout) ->

    newBoundsForThisLayout = @__calculateNewBoundsWhenDoingLayout newBoundsForThisLayout

    if @_handleCollapsedStateShouldWeReturn() then return

    @_repaintAsOneUnit =>

      # Apply my OWN bounds FIRST (do NOT defer this to the trailing super): children below are
      # positioned from my frame, so applying via super-at-the-bottom would lag them one cadence
      # (the InspectorWdgt 2026-06-16 bug; enforced by buildSystem/check-relayout-bounds-first.js).
      @_applyGrantedBounds newBoundsForThisLayout

      childrenNotHandlesNorCarets = @childrenNotHandlesNorCarets()

      for w in childrenNotHandlesNorCarets
        w._applyGrantedBounds @bounds

    super
    @_markLayoutAsFixed()

