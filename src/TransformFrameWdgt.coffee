# TransformFrameWdgt — the "island" that makes a widget subtree rotatable/scalable: an
# invisible clipping frame (extends PanelWdgt, a ClippingWdgt, for its clipping
# terminal) that owns ONE content subtree + a TransformSpec, rasterizing content
# UN-transformed into a back buffer and compositing it through the transform at paint time.
# DORMANT GUARANTEE: at identity every override here falls back to stock super, so an
# identity island is byte-for-byte its bare children (referenced elsewhere in this file as
# "dormant guarantee"). Mental model + composite dispatch: docs/architecture/transforms.md §1, §8.

class TransformFrameWdgt extends PanelWdgt

  # I am a structural transform WRAPPER around ONE content subtree, never editor content myself: when a
  # MOVE of a tilted widget makes ME world.editorFocusWdgt, the editor-focus selection must frame my
  # CONTENT (which draws its frame WARPED inside my island buffer), not ME (my own @bounds are un-rotated,
  # so framing me draws an axis-aligned box that ignores the tilt). WorldWdgt._widgetTheFocusSelects resolves
  # through this to my content. Capability, not an `instanceof` type-test (type-test-elimination convention).
  resolvesEditorSelectionToContent: -> true

  # ... and I paint no ring for a mark standing on me (PanelWdgt.hostsSelectionRingsOfMarks): my content paints into
  # my buffer, turned, where its own ring turns with it, while what I paint myself stands outside that, unturned. A
  # mark I wrap keeps the ring any widget wears inside its box (MarkWdgt.hostOfMySelectionRing).
  hostsSelectionRingsOfMarks: -> false

  transformSpec: undefined
  # Phase 3 (§4.9): last claimed extent reported to the parent layout, for reflow-on-change
  # detection. undefined for a 'slot' island (paint-only, never reflows) -- 'footprint' is the
  # default since the D1 flip (claimsSpace arc, 2026-07-17; TransformSpec.claimsSpace).
  _lastClaimedExtent: undefined
  # D2 scroll reachability (claimsSpace arc): last claimed ∪ ink box handed to an enclosing
  # viewport, for refit-on-change detection — the REACHABILITY twin of _lastClaimedExtent
  # (claim → sibling layout; union → scroll extent: two questions, two memos, two edges).
  _lastScrollOverflowBox: undefined
  # Phase 4C (§6): true when this island was MATERIALIZED by the Widget-level property sugar
  # (widget.setRotationDegrees / setScaleFactor). Only a sugar-materialized island is auto-REMOVED
  # when its spec returns to identity (an explicitly-authored island stays, merely dormant). Serializes
  # as a plain boolean so a saved-then-reloaded sugar island stays sugar-removable.
  _materializedBySugar: false

  # §4.4 island buffer cache: the fields below are DERIVED render state (never truth) ->
  # serializationTransients below; a deepCopy drops them (see _reactToBeingCopied). Mechanism +
  # rebuild/reuse/damage-rect policy: docs/architecture/transforms.md §8.1.
  _islandBuffer: undefined                 # the kept content canvas (physical pixels), or undefined
  _islandBufferSlotExtent: undefined       # Point: the slot extent the buffer was built at (the realloc key)
  _islandBufferDamageRects: undefined        # undefined (clean) | Array<Rectangle> (coalesced disjoint, relative to my slot's origin) | "all"
  _islandBufferGeneration: -1        # WorldWdgt.immutableBackBufferGeneration the buffer was built at
                                     # (async glyph-atlas warmup invalidation; -1 ⇒ never built)
  # black-silhouette twin of _islandBuffer for the shadow pass, or undefined. falls-with: _islandBuffer
  _islandShadowSilhouette: undefined
  # THE WARPED LAYER of a rotated island, on the SWCanvas page (_warpedLayerLive says when): _islandBuffer warped
  # ONCE into device space by the SLOT-RELATIVE matrix (TransformSpec.slotRelativeMatrixFor), so a composite is a
  # copy at a whole device-pixel offset instead of a bilinear warp of the whole buffer. Derived like the fields
  # above (transients, dropped with the buffer); it follows the buffer at the funnel, _rasterizeIslandContent.
  _warpedLayer: undefined                  # the warped canvas (device pixels), or undefined
  _warpedLayerKey: undefined               # what it was warped for: rotation, scale, slot-relative anchor, slot extent,
                                           # ceilPixelRatio -- never the slot's position, so a move keeps it
  _warpedLayerOffset: undefined            # Point: where the layer's top-left pixel stands, in whole device pixels
                                           # from my slot's top-left
  # black-silhouette twin of _warpedLayer for the shadow pass, or undefined, let go with the layer, which goes with
  # the buffer. falls-with: _islandBuffer
  _warpedLayerSilhouette: undefined
  # Per-island opt-out of the cache. Public + macro-readable (no `_`). Serialises as a plain boolean
  # (like _materializedBySugar) so a saved island keeps its policy; the GLOBAL kill-switch is the class
  # property WorldWdgt.islandBufferCacheEnabled.
  cachesBuffer: true

  # §4.4 rect-list damage coalescing: cost-ceiling tunables for the coalesced disjoint damage-rect list
  # (docs/archive/island-buffer-cache-rectlist-plan.md; mechanism: docs/architecture/transforms.md §8.1).
  @ISLAND_DAMAGE_MAX_RECTS: 8
  @ISLAND_DAMAGE_AREA_FRACTION: 0.75

  # SWCanvas refuses a surface, and an image to draw, wider or taller than this many pixels (its Surface and
  # ImageProcessor): a warped layer that would exceed it is not made, and the island composites the direct way.
  @WARPED_LAYER_MAX_SIDE: 16384

  # Serialization: _lastClaimedExtent and _lastScrollOverflowBox are pure reflow/refit memos
  # (re-derived on the next preferredExtentForWidth / _reFitViewportIfReachChangedNoSettle), NOT
  # truth -- skip them so a restored island carries no stale memo. The _islandBuffer* and _warpedLayer*
  # fields are DERIVED render state (canvases + their cache keys) that a restored island rebuilds on first
  # composite -- never persist a canvas. transformSpec (the only real serialized state) round-trips
  # structurally as scalars, and _materializedBySugar / cachesBuffer as plain booleans. Merged up the
  # chain by Serializer.transientsForClass -- this ADDS to Widget's list.
  @serializationTransients: [
    "_lastClaimedExtent"
    "_lastScrollOverflowBox"
    "_islandBuffer"
    "_islandBufferSlotExtent"
    "_islandBufferDamageRects"
    "_islandBufferGeneration"
    "_islandShadowSilhouette"
    "_warpedLayer"
    "_warpedLayerKey"
    "_warpedLayerOffset"
    "_warpedLayerSilhouette"
  ]

  constructor: (contentWidget, transformSpec) ->
    super()   # PanelWdgt ctor (sets the appearance) — we blank it below
    @transformSpec = transformSpec ? new TransformSpec()
    # invisible frame: no background, no stroke, no chrome of its own (no appearance, and no look
    # either: _surfaceFill / _surfaceStroke).
    @appearance = undefined
    # The invisible frame itself never accepts drops — permanent design, not just the Phase-1
    # §4.6 scope cut it began as: 4D confirmed no flip is needed (a drop-accepting CONTENT
    # container inside the island resolves as the dropTargetFor climb target; when the climb
    # reaches the frame — the sole-content sugar-figure case — it continues up the parent
    # chain past it, like any other non-accepting widget).
    @_acceptsDrops = false
    if contentWidget?
      @_wrapContent contentWidget

  # LENS (§5.4 family): my name is my content's — a window bar / inspector title / console
  # title naming me should name the DISPLAYED thing, not the invisible plumbing. An empty
  # authored island falls back to its own name.
  colloquialName: ->
    @soleContent()?.colloquialName() ? "transform frame"

  # I am no surface: I answer no panel look (not the generic panel's), so a text standing in me
  # finds no page fill to melt into (SimpleTextWdgt._fillOfMyPage), and nothing paints me.
  _surfaceFill: ->
    undefined

  _surfaceStroke: ->
    undefined

  # A ROW that names me (a hierarchy menu's, a chooser's) names the transform itself: beside my
  # content's own row, my content's name a second time would read as a second such widget
  # ("Rectangle", "Rectangle 2"), so a rotated rectangle's hierarchy reads "Rectangle", "Transform".
  rowName: ->
    "Transform"

  # LENS timing twin of the materialize's spec pre-seed: the ONE consumer that CAPTURES my
  # name — a FrameWdgt titles its bar at mount — asks while the materialize still holds me
  # EMPTY (the homing order), so when my content arrives, nudge a labeling parent to
  # re-derive. Intent-named public note on the receiver (the noteWallpaperChanged idiom);
  # runs inside the add's settle, so the receiver uses its non-settling label core.
  # no super: the notification hook is ?.-dispatched with no base implementation — the
  # scroll-holder relay lives on ScrolledPaneWdgt, a plane role an island never plays
  _reactToChildAdded: (aWdgt) ->
    @parent?.noteContentsNameMayHaveChanged?() unless aWdgt.isLayoutInert?()
    # homed EMPTY by the materialize, I took a shadow before there was a content to ask
    # public-call-sanctioned: removeShadow is the one way a cast shadow goes, public as addShadow is, and settles nothing
    @removeShadow() unless @castsShadow()

  # RE-HOMED WITH A FRAME INSIDE: a frame that is my sole content -- directly, or through islands
  # nested in me, each the sole content of the one around it -- takes its look from the container
  # it really lives in, seen THROUGH its sole-content islands (FrameWdgt.isInternal reads
  # Widget._parentThroughIslands, which climbs sugar and explicit islands alike), and offers its grip
  # by the attachment of the figure it really is (FrameWdgt.offersAResizeHandle reads
  # Widget._enclosingIslandFigure). Re-homing me changes both, but only the ROOT of an add hears
  # _reactToBeingAdded -- here, me -- so the frame inside would keep the skin and the grip of the home
  # I left (a tilted window dwell-embedded into a panel would go on wearing the window look, though it
  # is now a card; one taken out of a window onto the desktop would go on hiding a grip it now owns).
  # So I re-derive both myself, for the one frame that classifies through me: its look-through figure
  # is me or an island around me.
  # Its grip re-asks wherever I land, the hand included, as the frame's own does on its own add
  # (FrameWdgt._reactToBeingAdded). Its skin not while the hand carries me, exactly like the frame's
  # own re-derivation: the skin settles on release. The materialize homes me EMPTY before my content
  # moves in, and the content then hears its own add, so nothing reaches a frame twice there.
  _reactToBeingAdded: (whereTo, beingDropped) ->
    super
    frame = @_frameClassifyingThroughMe()
    frame?.resizer?.updateVisibility()
    return if whereTo is world?.hand
    frame?._deriveAndSetSkin()

  # The ONE frame that classifies through me (FrameWdgt.isInternal looks through sole-content
  # islands): a frame that is my sole content -- directly, or through islands nested in me, each
  # the sole content of the one around it -- and whose look-through figure is me or an island
  # around me. undefined when my content is anything else. Its look is what I re-derive on a re-home
  # (above) and what the shadow I cast for it reads (addShadow).
  #   An explicit type test, never a probe for the method: a duck-typed `?.()` would start calling
  # into whatever unrelated class next gained a method of that name.
  _frameClassifyingThroughMe: ->
    figure = @
    loop
      onlyChildren = figure.childrenNotHandlesNorCarets()
      break unless onlyChildren.length is 1
      figure = onlyChildren[0]
    return undefined unless figure instanceof FrameWdgt and figure._enclosingIslandFigure().isAncestorOf @
    figure

  # THE DESKTOP SHADOW I CAST AT REST. Standing on the desktop with a frame classifying through me,
  # I am that frame's world child -- a tilted or scaled window's -- and cast the shadow its look
  # names (FrameWdgt._frameLook), the focused window's own alpha among them, while the frame casts
  # none of its own inside me (FrameWdgt._reCastRestingShadow re-takes mine when its look's shadow
  # moves). Wrapping anything else I cast the one desktop shadow every world child wears
  # (Widget.addShadow's default). An EXPLICIT offset or alpha always wins: the hand gives me its
  # lifted one while it carries me.
  addShadow: (offset, alpha) ->
    look = @_frameClassifyingThroughMe()?._frameLook()
    super (offset ? look?.shadowOffset), (alpha ? look?.shadowAlpha)

  # I cast my content's shadow for it, so none where it casts none: a turned eraser mark's
  castsShadow: ->
    super() and (@soleContent()?.castsShadow() ? true)

  # Phase 4B-universal (§6): an EXPLICIT island drives the halo rotation protocol against its OWN spec
  # (not the Widget base, which would wrap the island in ANOTHER sugar island). screenAnchor honours an
  # explicit anchor; rotationHalo_apply drives the self-settling setRotation (see its note below).
  rotationHalo_screenAnchor: ->
    @screenAnchor()

  rotationHalo_currentDegrees: ->
    @transformSpec.rotationDegrees

  # Self-settling (like the plain-widget sugar path), NOT the deferred setter: the halo protocol is a
  # polymorphic dispatch, not a per-event stream handler, so it must not textually call a *DeferredSettle
  # (check-layering rule [O] — the allowlist is for the actual stream, nonFloatDragging). Since the D1
  # default flip (claimsSpace arc, 2026-07-17) a sugar island claims 'footprint', so a halo drag
  # inside a tracking container reflows the siblings PER DRAG EVENT (each settle re-reserves the
  # rotated AABB) — the owner-accepted D1 implication; a 'slot' island's per-drag settle stays a no-op.
  rotationHalo_apply: (deg) ->
    @setRotation deg

  # I am invisible PLUMBING and never claim a pointer hit anywhere: my CONTENT provides the
  # clickable surface. The descent still recurses into that content subtree, whose widgets ARE
  # hit-tested (against the point mapped into their plane). See docs/architecture/transforms.md §7.
  catchesPointerAt: (aPoint) ->
    false

  # Bug-E fix (interaction transparency): PanelWdgt.activated raises on
  # click (bringToForeground) -- a behavior the WRAPPED content never had (FrameWdgt's
  # click is escalate-only). The invisible wrapper must not add interaction behavior of
  # its own: revert to the Widget-base escalate-only click, so a click inside the island
  # behaves exactly as it would untransformed (e.g. a save-as prompt spawned by the close
  # button is NOT buried by a post-spawn raise of the island).
  activated: (pos, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9) ->
    @escalateEvent "activated", pos, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9

  # My constructor's one settle around the wrap below: wrap via the NoSettle core, settle ONCE
  # (orphan-settledness: `new X()` returns settled; built inside a flush, I am still an orphan, so
  # the settle defers). The pair is not named _buildAndConnectChildren: it adopts the one widget it
  # is handed rather than building children, and a base constructor (TrackingTransformFrameWdgt
  # extends me) calling the canonical name would run a subclass's own pair instead
  # (widget-authoring-guidelines §3.3).
  _wrapContent: (contentWidget) ->
    @_settleLayoutsAfter => @_wrapContentNoSettle contentWidget

  # MY SLOT BOX ROUND `content`: its box; round a figure that is itself turned or scaled (an island), the box that
  # figure shows in, since I clip what I show to my slot.
  _slotRound: (content) ->
    box = content.scrollOverflowBoundsInParentPlane?() ? content.bounds
    new Rectangle box.left(), box.top(), box.right(), box.bottom()

  # Wrap an existing widget: the slot box becomes the widget's current bounds (the
  # untransformed footprint), and the widget becomes the island's single free-
  # floating child, keeping its absolute position (virtual ≡ screen at identity).
  _wrapContentNoSettle: (contentWidget) ->
    @bounds = @_slotRound contentWidget
    @_addNoSettle contentWidget
    @

  # my single wrapped content subtree (handles/carets are chrome, never content). Public: a holder that offers
  # what I show reads it through me (a tool cell: GlassBoxBottomWdgt.glassBoxItem)
  soleContent: ->
    @childrenNotHandlesNorCarets()?[0]

  # Am I an island round `aWidget` alone -- is it all I hold, handles and carets aside? At identity too:
  # a sole-content island is transform plumbing round ONE figure whoever authored it, which is what a
  # re-home moves and what a classification looks through (Widget._enclosingSoleContentIsland).
  isSoleContentIslandOf: (aWidget) ->
    kids = @childrenNotHandlesNorCarets()
    kids.length == 1 and kids[0] == aWidget

  # Affine transforms (§6 Phase 4D-2b): RE-EXPRESS a dropped SUGAR FIGURE relative to the plane it lands in.
  # When a _materializedBySugar figure (from a 4D-2a pick-out or a 4C rotate/scale) is float-dropped into a
  # container that lives inside a non-identity island, its spec is ABSOLUTE (Σ degrees / ∏ scales over its
  # former ancestor islands) but it is about to composite THROUGH the destination plane's transform as well --
  # so without re-expression a 30° figure dropped into a 30° window would render at 60° (transforms compose;
  # the 4D-1 block maps only POSITION). Re-express the figure's spec RELATIVE to the destination plane:
  #     rel_r = figure.deg − Σ(destination-plane island degrees),  rel_s = figure.scale ÷ ∏(… island scales)
  # so composited through the plane it renders at its ORIGINAL absolute look. When rel is identity (a
  # return-to-SAME-plane round-trip: x−x, x÷x are IEEE-exact and the absolute spec was BUILT as Σ/∏ over the
  # same chain in the same order at pick-out) the figure becomes an identity sugar island -- the drop's
  # post-add _unwrapIfIdentitySugarNoSettle then dissolves it (the 4C auto-unwrap), so a round-trip leaves no
  # island behind. Returns me (the re-spec'd figure) for the 4D-1 position-map + target.add to place. SCOPE
  # (locked): ONLY _materializedBySugar figures re-express; an EXPLICIT island nest-composes like any content
  # (the user authored that frame -- mutating its spec on drop would rewrite their structure). An explicit
  # island, or a drop into an identity plane, is a no-op returning me unchanged: a rotated figure dropped onto
  # the plain desktop re-specs to its own value (the setters early-return unchanged). A bare (non-island)
  # payload is Widget's half of this method. Inverse of _pickOutRotatedFigureNoSettle's accumulation;
  # NoSettle -- the drop's target.add carries the settle.
  _reExpressFigureForPlaneOfNoSettle: (target) ->
    return @ if !@_materializedBySugar   # explicit island payload: nest-compose, never re-spec
    # The destination plane's linear part: the accumulated similitude over the non-identity islands the
    # dropped payload will composite through -- target's ancestors. target is never itself a non-identity
    # island (islands refuse drops, so dropTargetFor climbs past them), so target.accumulated*() (STRICT
    # ancestors) equals the target-inclusive walk this used to inline -- byte-equivalent (a normalized Σ
    # differs from the raw sum only by a multiple of 360, which relDeg's own mod cancels; the ∏ is the
    # same ordered product). Mirrors _pickOutRotatedFigureNoSettle's accumulation (this is its inverse).
    degPlane = target.accumulatedRotationDegrees()
    sPlane = target.accumulatedScaleFactor()
    relDeg = (((@transformSpec.rotationDegrees - degPlane) % 360) + 360) % 360
    relScale = @transformSpec.scale / sPlane
    @_setRotationNoSettle relDeg   # the island's own spec cores; each early-returns when unchanged (identity
    @_setScaleNoSettle relScale    # plane ⇒ no-op ⇒ dormant byte-identical). rel identity ⇒ I become identity.
    @

  # The dock's half for a TILT'S figure (Widget._shedFigureForDockNoSettle has the rule): I am set
  # straight and dissolved, and the frame I held, now the hand's own child where I stood, is what the
  # dock takes -- through every tilt's island round it, as the offer looked through them
  # (Widget._dropPolicyProxy). An island a person made is never offered a dock (that look-through stops
  # at it, and an island is no frame), so it never comes here as anything but itself.
  _shedFigureForDockNoSettle: ->
    return @ if !@_materializedBySugar
    @_setRotationNoSettle 0
    @_setScaleNoSettle 1
    content = @_unwrapIfIdentitySugarNoSettle()
    return @ if content is @
    content._shedFigureForDockNoSettle()

  # ---------------------------------------------------------------------------
  # The LENS declarations: an island's content-stack preferences ARE its content's knob.
  # The content-stack spec holds preferences about the DISPLAYED thing's nature ("empty
  # vertical space around a clock is meaningless", "this paragraph centers") — and the
  # island displays exactly that thing, transformed; it has no content-nature of its own.
  # Same doctrine as catchesPointerAt / the escalate-only click /
  # resolvesEditorSelectionToContent: the invisible wrapper adds no behavior of its own.
  # Creation DELEGATES to the content's own class-specific initialiser (a clock content
  # yields clock defaults) and the OBJECT is SHARED — identity-mapped by both graph
  # engines (kept-spec fold E1-M4), so edits made through the island hit the one knob the
  # content resumes on unwrap, and unwrap needs no hand-off. Delegation re-runs off the
  # CURRENT sole content at every (re)initialisation, so a content change cannot leave a
  # stale borrowed knob; an EMPTY authored island falls back to its own base defaults.
  # The mount/adoption seams then operate on the shared object exactly as for any veteran
  # knob (role flip, un-latch, captureInitialPlacement re-binding .element to ME while I
  # am the armed carrier).
  # ---------------------------------------------------------------------------
  initialiseDefaultFrameContentLayoutSpec: ->
    content = @soleContent()
    return super() if !content?
    # mirror the mount seam's own guard: only create fresh on the content when it has no
    # frame-content-capable knob — a veteran knob's explicit edits stay alive
    content.initialiseDefaultFrameContentLayoutSpec() unless content._contentStackSpec?.isFrameContentSpec?()
    @_contentStackSpec = content._contentStackSpec

  initialiseDefaultVerticalStackLayoutSpec: ->
    content = @soleContent()
    return super() if !content?
    # the content's own initialiser carries the keep-a-capable-knob guard
    content.initialiseDefaultVerticalStackLayoutSpec()
    @_contentStackSpec = content._contentStackSpec

  # ---------------------------------------------------------------------------
  # the transform spec + its mutation (invalidation mirrors a move: §6 step 2).
  # Each public mutator is the canonical self-settling wrapper (@_settleLayoutsAfter
  # => the _<name>NoSettle core) — the SAME public tier moveTo/setExtent use. The
  # settle is where a coupled island's reflow (_invalidateLayout, reached bare inside
  # the core) is resolved; for a 'slot' island the core invalidates NOTHING, so the
  # settle is a genuine no-op and Phase-1/2 rendering is byte-identical.
  # ---------------------------------------------------------------------------
  setScale: (s) ->
    @_settleLayoutsAfter => @_setScaleNoSettle s

  # SHOWN SMALL IN `box` (a tool cell's mark box, a menu row's glyph box): scaled until all of me fits, never
  # enlarged, and centred there. A WIDE one is never shown lower than half the box, since a line of text fitted
  # by its length alone is a hair: it starts at the box's left edge and runs past its right one, where my holder
  # cuts it. My content keeps its own size and its own layout: only what is shown of it is small.
  _showSmallInNoSettle: (box) ->
    scaleThatFits = Math.min box.width() / @width(), box.height() / @height()
    @_setScaleNoSettle Math.min 1, Math.max scaleThatFits, box.height() / 2 / @height()
    shownWidth = @width() * @transformSpec.scale
    shownLeft = box.left() + (Math.max 0, box.width() - shownWidth) / 2
    @_applyMoveTo (new Point shownLeft + (shownWidth - @width()) / 2, box.center().y - @height() / 2).round()

  _setScaleNoSettle: (s) ->
    return if !(s > 0) or s == @transformSpec.scale
    @transformSpec = @transformSpec.withScale s   # replace the immutable spec (guarded above)
    @_transformChangedNoSettle()

  # Phase 2: rotate the island by `deg` degrees about its anchor (default the slot centre).
  # A transform change damages the screen (old ∪ new footprint) but never dirties the buffer
  # (§4.5 invariant).
  setRotation: (deg) ->
    @_settleLayoutsAfter => @_setRotationNoSettle deg

  _setRotationNoSettle: (deg) ->
    return if deg == @transformSpec.rotationDegrees
    @transformSpec = @transformSpec.withRotationDegrees deg   # replace the immutable spec
    @_transformChangedNoSettle()


  # Phase 3: change the layout-coupling mode (plan §4.9). Entering/leaving a coupled mode
  # ('footprint'/'sweep') changes the claimed extent, so it reflows the parent's layout —
  # through the SAME entry a resize uses (_invalidateLayout), settled by the wrapper above.
  setClaimsSpace: (mode) ->
    @_settleLayoutsAfter => @_setClaimsSpaceNoSettle mode

  _setClaimsSpaceNoSettle: (mode) ->
    return if mode == @transformSpec.claimsSpace
    @transformSpec = @transformSpec.withClaimsSpace mode   # replace the immutable spec
    @_lastClaimedExtent = undefined
    @__breakMoveResizeCaches()
    @_fullChanged()
    @_invalidateLayout()
    @_reFitViewportIfReachChangedNoSettle()

  # The immediate (no-settle) transform-change core: invalidates the version-keyed bounds caches
  # exactly as a move does (__breakMoveResizeCaches bumps WorldWdgt.geometryVersion), queues the
  # new footprint via _fullChanged() (the OLD footprint is the last-painted snapshot the flesh-out
  # lane reads as the "source" rect), and — for a coupled island — invalidates the parent's layout.
  _transformChangedNoSettle: ->
    # §4.5 invariant (buffer cache): a transform change damages the SCREEN (old ∪ new footprint),
    # NEVER the buffer -- buffer content depends only on VIRTUAL content, the matrix affects only
    # compositing. So we deliberately do NOT deposit a buffer-damage rect here. (The warped layer DOES
    # depend on the spec, and is keyed on it: the next composite finds its key stale and warps it anew,
    # _compositeWarpedLayer.) The one exception is hygiene: if the spec just returned to IDENTITY, the
    # identity composite path bypasses the buffer entirely, so drop it (else a window-sized canvas would
    # linger on a de-tilted explicit island).
    @_dropIslandBufferIfIdentity()
    @__breakMoveResizeCaches()
    @_fullChanged()
    @_reflowIfClaimChangedNoSettle()
    @_reFitViewportIfReachChangedNoSettle()

  # §3.6 lifecycle: release the cached buffer when the island is identity (the identity path never
  # reads it) or on any teardown. Cheap; keeps a de-tilted explicit island from pinning a big canvas.
  _dropIslandBufferIfIdentity: ->
    return if !@transformSpec.isIdentity()
    @_dropIslandBuffer()

  _dropIslandBuffer: ->
    @_islandBuffer = undefined
    @_islandBufferSlotExtent = undefined
    @_islandBufferDamageRects = undefined
    @_islandBufferGeneration = -1
    @_islandShadowSilhouette = undefined
    @_dropWarpedLayer()

  # Release the warped layer and its silhouette twin: with the buffer (above), when the funnel hands the
  # buffer a fresh canvas or finds the layer warped for another key (_keepWarpedLayerInStepWithBuffer), and
  # when a composite finds the layer not live (_compositeIslandBuffer). A layer is never kept through a spell
  # in which nothing refreshes it, so it cannot come back stale.
  _dropWarpedLayer: ->
    @_warpedLayer = undefined
    @_warpedLayerKey = undefined
    @_warpedLayerOffset = undefined
    @_warpedLayerSilhouette = undefined

  # deepCopy safety (§3.1): the buffer fields and the warped layer's are DERIVED render state.
  # HTMLCanvasElement::deepCopy clones the canvas into the copy (a DISTINCT canvas -- no sharing), but a
  # copied island must not silently reuse a snapshot (the fizzytiles rebuildDerivedValue lesson: transients
  # alone don't guarantee copy-coherence). Drop them on the CLONE so it rebuilds from its own content on
  # first composite. Runs after the Duplicator's content-clone pass, so it eagerly frees the clone.
  _reactToBeingCopied: ->
    @_dropIslandBuffer()

  # ---------------------------------------------------------------------------
  # layout coupling (plan §4.9): a non-identity island is a FIXED FIGURE for its parent's
  # layout (claimed box, never stretched); reflow-on-transform-change is gated on
  # claimsSpace != 'slot' (paint-only Lively firewall). Mechanism: docs/architecture/transforms.md §5.1.
  # ---------------------------------------------------------------------------
  _claimsFixedFigure: ->
    !@transformSpec.isIdentity()

  # 'slot' NEVER reflows (paint-only firewall) — it invalidates nothing, so the enclosing
  # wrapper's settle is a no-op and Phase-1/2 rendering is byte-identical. A coupled island
  # invalidates the parent's layout (bare — the public wrapper's _settleLayoutsAfter settles it)
  # but ONLY when the claimed extent actually changed: 'footprint' reflows on angle/scale (its
  # AABB changes), 'sweep' reflows on scale/extent but NOT rotation (its square is rotation-
  # invariant). Correct by construction — no need to know what changed.
  _reflowIfClaimChangedNoSettle: ->
    return if @transformSpec.claimsSpace == "slot"
    newClaim = @transformSpec.claimedExtentFor @bounds
    return if @_lastClaimedExtent? and newClaim.equals @_lastClaimedExtent
    @_lastClaimedExtent = newClaim
    @_invalidateLayout()

  # D2 scroll reachability (claimsSpace arc plan §4.1/F2): the REACHABILITY twin of the claim
  # reflow above — when my claimed ∪ ink box changed, ask the enclosing NON-content-sizing
  # viewport to re-fit its content frame, so my rotated ink stays reachable by scrolling in
  # EVERY mode including 'slot' (whose claim never changes). Deliberately NOT the climbing
  # _invalidateLayout: a free-floating child's climb DROPS at the frame's non-tracking @contents
  # PanelWdgt (Widget._invalidateLayout's freefloating gate). _reFitContainer is the sanctioned
  # phase-valved intent verb of the drop/remove/scatter seams, and the @parent.parent hop is the
  # SAME folder-frame hop the settle-time up-edge uses (_reFitMyTrackingContainerAfterSettle) —
  # it self-gates on _reLayoutChildren?, a no-op everywhere else. 'sweep' never fires on pure
  # rotation (union = rotation-invariant square ∪ nested ink hull — see
  # TransformSpec.scrollOverflowBoxFor), so a spinning sweep island keeps a perfectly still
  # scrollbar. A stale memo (after a plain move — the move paths deliberately don't maintain it)
  # can only FALSE-FIRE, never false-skip; the extra re-fit is idempotent recorded intent.
  _reFitViewportIfReachChangedNoSettle: ->
    newBox = if @transformSpec.isIdentity() then @bounds else @transformSpec.scrollOverflowBoxFor @bounds
    return if @_lastScrollOverflowBox? and newBox.equals @_lastScrollOverflowBox
    @_lastScrollOverflowBox = newBox
    @_reFitContainer @parent.parent if @_amIDirectlyInsideNonTextWrappingViewport()

  # D2 (claimsSpace arc plan §4.1): my contribution to an enclosing viewport's content
  # extent — claimed box ∪ ink hull in the PARENT plane (integer; deliberately neither the
  # layout-box family, which stays the slot box, nor the screen family, which is
  # fractional/global — docs/archive/affine-geometry-api-plan.md). Per-class capability (`?()` dispatch,
  # NO Widget base default — type-test-elimination convention); the ONE consumer is
  # Widget.subWidgetsMergedFullBounds' merge walk. undefined at identity, so the walk's stock
  # fullBounds merge runs and an untransformed island stays byte-identical (dormant guarantee).
  scrollOverflowBoundsInParentPlane: ->
    return undefined if @transformSpec.isIdentity()
    @transformSpec.scrollOverflowBoxFor @bounds

  # what we report to the parent's arrange: a non-identity island claims a FIXED figure size (the
  # slot box / footprint AABB / sweep square, §4.9), independent of the offered width — measured,
  # not stretched. An identity island measures normally (super).
  #
  # PURE-MEASURE EXEMPTION (deliberate): this writes @_lastClaimedExtent, which the pure-measure
  # campaign would normally forbid in a preferredExtentFor* method. It is load-bearing here:
  # @_lastClaimedExtent is the reflow-detection memo (see _reflowIfClaimChangedNoSettle), and it must
  # track the claim across BOTH a transform change AND a plain slot-box RESIZE. The transform path
  # updates it itself; a slot resize does NOT go through that path — its only contact with the claim is
  # this measure. So the memo lives here by necessity. It is idempotent (same @bounds ⇒ same value) and
  # observed only by this widget's own reflow gate, so it introduces no cross-widget measure impurity.
  preferredExtentForWidth: (availW) ->
    return super availW if !@_claimsFixedFigure()
    @_lastClaimedExtent = @transformSpec.claimedExtentFor @bounds
    @_lastClaimedExtent

  # the parent's arrange sizes leaf children to their reported (claimed) extent; a non-identity
  # island IGNORES that so @bounds stays the SLOT box (Phases 1-2 build the buffer + composite
  # from it — the slot box is fixed by _wrapContentNoSettle, never stretched). Identity islands size normally.
  _applyExtentBase: (aPoint) ->
    return if @_claimsFixedFigure()
    super aPoint

  # the parent's arrange hands us the top-left of our CLAIMED box; commit the SLOT box at
  # claimedOrigin + slotOffset so the slot sits correctly inside the reserved footprint/sweep
  # region (§4.9; the offset is ZERO for 'slot', whose claimed box IS the slot box). Only the
  # arrange-leaf placement comes through _applyMoveToBase; a drag/direct move comes through
  # _applyMoveTo/moveTo and is NOT offset. Identity islands place directly.
  _applyMoveToBase: (aPoint) ->
    if @_claimsFixedFigure()
      aPoint = aPoint.add @transformSpec.slotOffsetWithinClaim(@bounds)
    super aPoint

  # §7.5 Bug F (reparent-transparency, MOVE level): a PINNED anchor (transformSpec.anchor non-undefined, set by
  # the Bug-D asymmetric-extent-change rule) is stored as an ABSOLUTE point in the island's plane, so it
  # must RIDE a rigid translation of the island — else the figure renders about a STALE anchor and its
  # content swings by (sR − I)·delta on a plain drag (probe-verified: a 40° figure dragged by (40,30) moved
  # its centre by (11,49), i.e. R(40°)·(40,30)). An UNDEFINED anchor derives from the slot centre and rides for
  # free; the tracking re-fit translates a pinned anchor only on CONTENT-relative moves (it sets @bounds
  # directly, bypassing these primitives), so these overrides cover exactly the DIRECT-move paths it
  # early-returns on — the THREE distinct primitives that rigidly translate this island's bounds (each
  # fires for a different move kind, never two for one move): _applyMoveBy (I am the mover — a drag or the
  # 4D-2a / Bug-F pick-out re-home; ClippingWdgt's move-and-notify path, which bypasses
  # _applyMoveByBase), _applyMoveByBase (I am arrange-placed as a leaf — the base path), and __commitMoveBy
  # (I am moved as a child of a moving ancestor). Restoring the fixed-point property also makes the pick-out
  # re-home's numeric delta correct under a pinned anchor. Dormant off pinned anchors (the entire pre-Bug-D
  # population — undefined anchor ⇒ the guard skips).
  _applyMoveBy: (delta) ->
    super delta
    @transformSpec = @transformSpec.withAnchor @transformSpec.anchor.add delta if @transformSpec?.anchor? and !delta.isZero()

  _applyMoveByBase: (delta) ->
    moved = super delta
    @transformSpec = @transformSpec.withAnchor @transformSpec.anchor.add delta if moved and @transformSpec?.anchor?
    moved

  __commitMoveBy: (delta) ->
    super delta
    @transformSpec = @transformSpec.withAnchor @transformSpec.anchor.add delta if @transformSpec?.anchor? and !delta.isZero()

  # §7.5 Bug G (reparent-transparency, PICK-UP NORMALIZATION): re-express a PINNED anchor
  # (Bug-D anchor-stability, set by a tracked resize) as the equivalent ABSENT-anchor similitude before
  # this figure travels across planes. An (anchor A, slot B) similitude renders identically to
  # (anchor undefined, whole figure translated by t = (I − sR)(A − centre)) — the Bug-D compensation algebra,
  # inverted, computed by TransformSpec._nilAnchorEquivalentTranslation (the spec owns its own
  # algebra). Every hand-carry apply-site assumes the pivot IS the slot centre (the 2b-i relative
  # re-spec, the 4D-1 slot-centre placement, the Bug-F pick re-home): true only for an ABSENT anchor, so the
  # pick-up seam normalizes once and they all stay in their simple exact math. ORDER MATTERS: CLEAR the
  # anchor FIRST (`withAnchor undefined`) — the move-level anchor-ride overrides above would otherwise drag
  # A along with the compensating translate and void the algebra. Integer rounding of t ⇒ ≤1px, acceptable
  # at a grab (a new state). No-op for an absent anchor (every un-resized figure) and at identity (anchor is inert).
  _normalizePinnedAnchorNoSettle: ->
    return if !@transformSpec?.anchor? or @transformSpec.isIdentity()
    t = @transformSpec._nilAnchorEquivalentTranslation @bounds   # read t while the anchor is still pinned
    @transformSpec = @transformSpec.withAnchor undefined
    @_applyMoveBy t.round()

  # ---------------------------------------------------------------------------
  # compositing (plan §4.2)
  # ---------------------------------------------------------------------------
  # We intercept at the content-recursion point (…ContentPotentiallyAsShadow), which
  # the base fullPaintIntoAreaOrBlitFromBackBuffer calls for both the normal pass
  # and the "paint as shadow" pass — so honouring appliedShadow here covers both.
  _fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow: (aContext, clippingRectangle, appliedShadow) ->
    if @transformSpec.isIdentity()
      # stock invisible-clipping-panel behaviour: children painted, clipped to the
      # slot box, no chrome (appearance is undefined). Byte-identical to the children alone.
      return super aContext, clippingRectangle, appliedShadow
    @_compositeIslandBuffer aContext, clippingRectangle, appliedShadow

  # The island is TRANSPARENT (appearance undefined), so it must cast its CONTENT's shadow,
  # not a box silhouette. ClippingWdgt's JustShadow
  # takes an opaque-panel shortcut (paint the box silhouette; skip children when
  # alpha==1) — wrong here (there is no box to silhouette). Revert to the BASE Widget
  # behaviour: translate to the shadow offset and paint the CONTENT as shadow, which
  # routes through …ContentPotentiallyAsShadow above — so identity casts the children's
  # shadow (⇒ an identity island is pixel-identical to the bare wrapped widget, which
  # as a world child would itself cast that shadow) and a non-identity island casts a
  # correctly SCALED content shadow for free (plan §4.8).
  _fullPaintIntoAreaOrBlitFromBackBufferJustShadow: (aContext, clippingRectangle, appliedShadow) ->
    # Explicit delegation, past my clipping ancestors, to the base Widget shadow-paint (was a byte-for-byte inline copy of it,
    # kept in sync by hand): `super` can't reach it — it binds to ClippingWdgt's
    # opaque-box override. The @…ContentPotentiallyAsShadow call inside Widget's body still dispatches on `@`
    # to THIS class's override, so the routing (and pixels) are identical.
    Widget::_fullPaintIntoAreaOrBlitFromBackBufferJustShadow.call @, aContext, clippingRectangle, appliedShadow

  # the cache is live only when BOTH the global kill-switch and this island's opt-in are on.
  _islandBufferCacheActive: ->
    WorldWdgt.islandBufferCacheEnabled and @cachesBuffer

  # DOES THIS PAGE DRAW ON SWCANVAS? The entry page's build-time preset, window.FIZZYGUM_USE_SWCANVAS (there is no
  # runtime switch). Two things I do are done on that page alone, the warped layer (_warpedLayerLive) and the occlusion
  # claim (opaqueCoveredRect), for one reason: each rests on how SWCanvas draws a turned canvas -- JavaScript this
  # project vendors, reads and measures, and the backend every SystemTest draws on. The native page's canvas is the
  # browser's own: it warps a canvas itself, cheaply, through a sampler (its filter, its edge anti-aliasing, a GPU's)
  # that nothing here can read or check.
  _pageDrawsOnSWCanvas: ->
    window.FIZZYGUM_USE_SWCANVAS is true

  # IS THE WARPED LAYER LIVE for this composite? When the buffer cache is (the layer is warped from the kept
  # buffer), on the SWCanvas page, for a ROTATED spec at a whole-pixel slot origin, and not for a picture.
  #  - SWCanvas only (_pageDrawsOnSWCanvas): the layer answers a cost only that backend has, a bilinear warp in
  #    JavaScript, and on the native page would hold two canvases the size of the turned footprint for nothing.
  #  - rotated: a pure scale composites axis-aligned (_compositeScaleOnly), and an identity island never comes here.
  #  - THE WHOLE-PIXEL RULE: a copy is a copy only at a whole device-pixel offset, so the layer serves a slot whose
  #    origin is a whole number of device pixels and no other. A payload dropped into a rotated container is wrapped
  #    in a compensating island at a FRACTIONAL place in that container's plane (the two-vocabulary law's one
  #    sanctioned fractional class), and whatever it holds rides the same fraction: copied there, the layer would be
  #    resampled a second time, so those islands warp the direct way. The rule reads my own slot alone and rests on
  #    one invariant: above an island that stands on whole pixels, every paint-time translation is whole too (the
  #    shadow's offset, a viewport's scroll, a parent island's buffer translated by minus its own slot origin -- and
  #    a parent at a fractional origin has no child at a whole one, a plane's fraction being one landing's delta
  #    carried by everything under it). The three tests that hold such an island are the rule's standing gate:
  #    SystemTest_macroDropStrokedRectIntoRotatedPanel, SystemTest_macroDropIntoRotatedStretchablePanelStretchesOnResize
  #    and SystemTest_macroTransformFramePickOutStaysRotated fail without it.
  #  - not for a picture: a picture reads no buffer (_compositeIslandBuffer says why), and its context may be scaled.
  _warpedLayerLive: (forAPicture) ->
    return false if forAPicture or !@_pageDrawsOnSWCanvas() or !@_islandBufferCacheActive()
    return false if @transformSpec.rotationDegrees % 360 == 0
    Number.isInteger(@bounds.left() * ceilPixelRatio) and Number.isInteger(@bounds.top() * ceilPixelRatio)

  # §3.2 invalidation: record a content-damage region (handed in VIRTUAL coords, THIS island's plane) to be
  # re-rasterised at the next composite. v2 keeps a COALESCED DISJOINT rect-LIST (rects that touch are
  # merged), so a frame damaging several far-apart regions rebuilds only those instead of one bounding
  # box that spans them (docs/archive/island-buffer-cache-rectlist-plan.md §3.2). The "all" sentinel forces a
  # full rebuild and is sticky. Called ONLY from the §4.5 damage lanes, through
  # mapDamageRectFromChildPlane (the destination half's Widget.mapRectToScreen, and its mark for a widget
  # not showing, Widget.markOnTheBuffersAboveMe; the source half's screenRectOfBufferRect) — never from a spec change (the §4.5 invariant: a
  # transform change damages the screen, not the buffer). Coverage invariant (§3.0): the list's union
  # only ever GROWS, so it always ⊇ every deposited grown rect ⇒ the partial rebuild stays byte-identical
  # to a full rebuild for any coalesce policy.
  _depositIslandBufferDamageRect: (aRect) ->
    return if !@_islandBufferCacheActive()
    return if @_islandBufferDamageRects == "all"
    return if !aRect? or aRect.isEmpty()
    # The incoming rect is SHADOW-INCLUSIVE in this buffer's plane: both damage lanes grow it to
    # the depositing child's drawnAreaAround in the child's own plane before it reaches here
    # (destination via mapRectToScreen's pre-grown input, source via the shadow-inclusive record of
    # _recordDrawnAreaForNextDamageRects), so an oversized shadow's band is covered exactly, and a
    # selected kept mark's ring with it. The
    # fixed grow below is the AA-fringe/margin floor (AA touches a 1px fringe; without margin the
    # old fringe ghosts under the partial rebuild — the byte-identity gate would catch it).
    # Kept RELATIVE TO MY SLOT'S ORIGIN, as the buffer's pixels are: damage that waits for a repaint
    # (I was not painted — covered, clipped away, hidden) is still in the right place on the buffer
    # after I move. _refreshIslandBuffer puts it back at the slot's origin as it stands then, and
    # clamps it to the slot. (The grow, the merge and the coalesce are translation-blind.)
    damage = (aRect.translateBy @bounds.origin.neg()).expandBy(1).growBy world.damageRectMargin
    if !@_islandBufferDamageRects?
      @_islandBufferDamageRects = [damage]
      return
    # Fold every rect `damage` touches into it, keeping the rest disjoint. Repeat to a fixpoint: a merge
    # grows `damage` and may make it touch a rect that was clear before. isIntersecting is edge-inclusive
    # so adjacent rects coalesce too. Then apply the cost-ceiling collapse (_coalesceDamageList).
    remainder = @_islandBufferDamageRects
    loop
      touching = (r for r in remainder when damage.isIntersecting r)
      break if touching.length == 0
      remainder = (r for r in remainder when not damage.isIntersecting r)
      damage = touching.reduce ((acc, r) -> acc.merge r), damage
    remainder.push damage
    @_islandBufferDamageRects = @_coalesceDamageList remainder

  # Cost ceiling for the rect-list (§3.4): a disjoint list in, the list to store out. NEVER shrinks
  # coverage — only trades separate rects for their single bounding box, so byte-identity is preserved.
  # Collapses to the bounding box when the rect-list is disabled (the A/B baseline = v1 policy), when the
  # list grows past MAX_RECTS (N clipped subtree walks would cost more than one bbox walk), or when the
  # rects already cover AREA_FRACTION of their bounding box (one bbox walk is then as cheap).
  _coalesceDamageList: (list) ->
    return [@_boundingBoxOfRects list] if !WorldWdgt.damageRectListEnabled
    bbox = @_boundingBoxOfRects list
    return [bbox] if list.length > TransformFrameWdgt.ISLAND_DAMAGE_MAX_RECTS
    totalArea = list.reduce ((a, r) -> a + r.area()), 0
    return [bbox] if totalArea >= TransformFrameWdgt.ISLAND_DAMAGE_AREA_FRACTION * bbox.area()
    list

  _boundingBoxOfRects: (list) ->
    list.reduce ((acc, r) -> acc.merge r), list[0]

  # (re)build / reuse the island buffer: the content subtree rasterised UN-transformed at device
  # resolution, exactly as Widget#…RenderCanvas does for a subtree snapshot. §4.4 cache:
  #  - cache OFF  -> a fresh throwaway buffer every composite (byte-identical to the pre-cache code).
  #  - no buffer / slot EXTENT changed (realloc) -> full rebuild into a NEW canvas.
  #  - damaged     -> partial rebuild: clear + clipped repaint of the damage sub-rect (or the whole
  #                   slot for the "all" sentinel), INTO the kept canvas.
  #  - clean       -> reuse as-is (the transform-animation fast path: ZERO rasterisation). Each
  #                   damaged frame composites the island twice (shadow pass, then normal pass); the
  #                   first refresh clears the recorded damage so the second reuses — no special-casing.
  # A pure slot MOVE keeps the buffer: content and origin move together and the per-refresh ctx
  # translate uses the CURRENT origin, so the cached pixels stay valid (§3.2).
  _refreshIslandBuffer: ->
    slot = @bounds
    physExtent = slot.extent().scaleBy ceilPixelRatio
    return undefined if physExtent.x < 1 or physExtent.y < 1

    if !@_islandBufferCacheActive()
      return @_rasterizeIslandContent slot, physExtent

    # A full rebuild is forced by: no buffer yet; a slot EXTENT change (realloc); OR a stale
    # text-back-buffer epoch -- the one non-event async glyph-atlas invalidation the cache needs
    # (native never loads an atlas, so this never fires there). See docs/architecture/transforms.md §8.1.
    slotExtent = slot.extent()
    if !@_islandBuffer? or !(@_islandBufferSlotExtent? and @_islandBufferSlotExtent.equals slotExtent) or @_islandBufferGeneration != WorldWdgt.immutableBackBufferGeneration
      @_islandBuffer = @_rasterizeIslandContent slot, physExtent
      @_islandBufferSlotExtent = slotExtent
      @_islandBufferGeneration = WorldWdgt.immutableBackBufferGeneration
    else if @_islandBufferDamageRects?
      # "all" -> one whole-slot rebuild; otherwise clear+HARD-clip+repaint EACH disjoint damage rect, kept
      # relative to my slot's origin and so put back at the origin the slot has now (each reuses the same
      # per-rect path that is already byte-identical to a full rebuild). N is capped by
      # _coalesceDamageList so this never costs more than one bbox walk.
      if @_islandBufferDamageRects == "all"
        @_rasterizeIslandContent slot, physExtent, clip: slot
      else
        for damageRect in @_islandBufferDamageRects
          clip = (damageRect.translateBy slot.origin).intersect slot
          @_rasterizeIslandContent slot, physExtent, {clip: clip}  if clip.isNotEmpty()
    # else: clean -> reuse @_islandBuffer as-is.
    @_islandBufferDamageRects = undefined
    @_islandBuffer

  # A whole raster of my content for a PICTURE of me (_compositeIslandBuffer), made fresh: my buffer and its
  # bookkeeping are left exactly as they were. undefined for a slot under a device pixel, as for the buffer.
  _freshRasterForAPicture: ->
    slot = @bounds
    physExtent = slot.extent().scaleBy ceilPixelRatio
    return undefined if physExtent.x < 1 or physExtent.y < 1
    @_rasterizeIslandContent slot, physExtent, forAPicture: true

  # Rasterise the content subtree into the buffer, UN-transformed at device resolution. No `clip` (opts) =>
  # a FULL build into a FRESH canvas (returned); a sub-rect => a PARTIAL rebuild INTO the kept canvas
  # (@_islandBuffer), clearing the region first — the island background is TRANSPARENT, so an
  # un-cleared region would ghost the old pixels under alpha. The buffer context is a SINGLETON per
  # canvas (getContext returns the same object), so save/restore is MANDATORY on the reused path to
  # keep the -slotOrigin translate from accumulating across composites. While the subtree paints, the
  # world is flagged so descendants record their (virtual) last-painted bounds (§4.5) — save/restore
  # for nested islands.
  #   `forAPicture` (opts) rasterises for a PICTURE instead (_compositeIslandBuffer): a fresh canvas that is not
  # my buffer, so my buffer's silhouette twin and my warped layer stay valid, and with the world NOT flagged, so no
  # descendant records a last-painted bound -- a picture is not the screen, and a bound recorded off it would
  # misplace the next repaint.
  #   Being the one place the buffer's pixels change, this is also where the warped layer follows them, at once
  # (_keepWarpedLayerInStepWithBuffer), so no list of pending layer damage exists for the frame's two composites
  # (shadow pass, then content pass) to disagree about.
  _rasterizeIslandContent: (slot, physExtent, opts = {}) ->
    clip = opts.clip
    forAPicture = opts.forAPicture ? false
    # every change to the buffer's pixels funnels through here, so this is the one
    # invalidation point the shadow-silhouette twin needs.
    @_islandShadowSilhouette = undefined  unless forAPicture
    if clip?
      buffer = @_islandBuffer
      clipRect = clip
    else
      buffer = HTMLCanvasElement.createOfPhysicalDimensions physExtent
      clipRect = slot
    bctx = buffer.getContext "2d"
    bctx.save()
    bctx.translate -slot.origin.x * ceilPixelRatio, -slot.origin.y * ceilPixelRatio
    if clip?
      # clear the damage region to transparent before repaint (device px; the translate above is
      # already applied, so this is the VIRTUAL rect × ceilPixelRatio). No appliedShadow here —
      # shadow faintness is applied at composite time.
      bctx.clearRect clipRect.left() * ceilPixelRatio, clipRect.top() * ceilPixelRatio, clipRect.width() * ceilPixelRatio, clipRect.height() * ceilPixelRatio
      # HARD-clip the repaint to the cleared region. The clippingRectangle arg below is only a CULLING
      # hint — a child's SHADOW (painted via a ctx translate) or an over-hanging blit can escape it and
      # paint OUTSIDE the cleared region, over the still-valid old pixels there → a doubled (alpha-
      # accumulated) shadow. A real ctx clip guarantees the partial rebuild touches ONLY the cleared
      # rect, so it is byte-identical to a full rebuild there and leaves the rest of the buffer intact.
      bctx.clipToRectangle clipRect.left() * ceilPixelRatio, clipRect.top() * ceilPixelRatio, clipRect.width() * ceilPixelRatio, clipRect.height() * ceilPixelRatio
    prevIslandBuffer = world.paintingIntoIslandBuffer
    world.paintingIntoIslandBuffer = @  unless forAPicture
    try
      @children.forEach (child) =>
        child.fullPaintIntoAreaOrBlitFromBackBuffer bctx, clipRect, undefined
    finally
      # restore in `finally`: a throwing child paint propagates to _repaintDamagedRects's per-rect
      # catch, and a skipped restore would leave the world flag stuck on this island (every
      # later ordinary paint would record its place on this island's buffer instead of the screen
      # in Widget._recordDrawnAreaForNextDamageRects) and the buffer ctx clipped
      world.paintingIntoIslandBuffer = prevIslandBuffer
      bctx.restore()
    @_keepWarpedLayerInStepWithBuffer clip  unless forAPicture
    buffer

  # Dispatch the non-identity composite (identity is handled by the caller). A rotation with a live warped layer
  # (_warpedLayerLive) copies the layer (_compositeWarpedLayer); otherwise a pure uniform scale takes the
  # axis-aligned fast path, and any rotation the general warp path (§4.2). The path is decided FIRST, before the
  # shadow pass swaps in my buffer's silhouette: an island the layer serves never builds that whole-buffer
  # silhouette (the shadow pass copies the layer's own twin), which would otherwise be paid at every content change.
  #   A PICTURE never reads my buffer. A composite into a context that is neither the world canvas nor a parent
  # island's buffer is a picture of me (Widget.fullImage: a drawing's stamp, the hand's trial of what it carries, a
  # menu row's miniature), and my buffer is a cache of what the SCREEN last showed: a widget's damage reaches it
  # only at the next repaint, so a picture taken before then -- in the input that follows an atlas's arrival --
  # would copy the placeholder boxes the arrival just retired. A picture rasterises me fresh instead, outside the
  # cache (_rasterizeIslandContent forAPicture), so it shows what I am now, and warps that raster the direct way.
  _compositeIslandBuffer: (aContext, clippingRectangle, appliedShadow) ->
    forAPicture = aContext isnt world.worldCanvasContext and !world.paintingIntoIslandBuffer?
    layerGeometry = @_warpedLayerGeometry() if @_warpedLayerLive forAPicture
    return @_compositeWarpedLayer aContext, clippingRectangle, appliedShadow, layerGeometry if layerGeometry?
    # No layer serves this composite (the spec turned to a pure scale, the cache went off, the slot stands at a
    # fractional place, or the layer would exceed the engine's size): drop one I hold, so it is never kept through a
    # spell in which nothing refreshes it. A picture drops nothing: the layer is still the screen's.
    @_dropWarpedLayer()  unless forAPicture
    buffer = if forAPicture then @_freshRasterForAPicture() else @_refreshIslandBuffer()
    return if !buffer?
    # The shadow pass must composite a BLACK SILHOUETTE of the content — the same thing the
    # recursive shadow paint produces widget-by-widget (every appearance swaps its fill to
    # Theme.shadowColor). Compositing the buffer's own colours at shadow alpha would cast a faint
    # COPY instead, which over a light background LIGHTENS where a shadow must darken (the
    # tilted-window faint-shadow bug). A picture's fresh raster takes its own silhouette, uncached.
    if appliedShadow?
      buffer = if forAPicture then HTMLCanvasElement.blackSilhouetteOf(buffer, WorldWdgt.theme.shadowColor) else @_shadowSilhouetteOfIslandBuffer buffer
    if @transformSpec.rotationDegrees % 360 == 0
      @_compositeScaleOnly aContext, clippingRectangle, appliedShadow, buffer
    else
      @_compositeTransformed aContext, clippingRectangle, appliedShadow, buffer

  # The buffer's alpha channel with every visible pixel black ("source-in" fill), so
  # per-pixel coverage — AA fringes, semi-transparent content — carries into the shadow
  # exactly as the recursive shadow paint would. Cached: every buffer-pixel change funnels
  # through _rasterizeIslandContent, which clears it, so it rebuilds at most once per content
  # change and never on a pure transform change. The composite's globalAlpha then applies
  # the shadow's faintness, exactly as on the normal pass.
  _shadowSilhouetteOfIslandBuffer: (buffer) ->
    if !@_islandShadowSilhouette?
      @_islandShadowSilhouette = HTMLCanvasElement.blackSilhouetteOf buffer, WorldWdgt.theme.shadowColor
    @_islandShadowSilhouette

  # §4.2 scale-only fast path: a uniform scale needs no setTransform — the whole buffer
  # is drawn through the ONE slot→dst mapping under a rect clip to the damage region,
  # every mapped rect stays axis-aligned. The clip (not a src sub-rect) is what confines
  # the draw: SWCanvas samples scaled draws BILINEAR, and a per-strip src sub-rect would
  # give each damage strip its own rounded mapping — a half-texel phase shift per strip —
  # so an incremental composite would visibly diverge from a full one at every strip
  # seam. One continuous
  # mapping + clip makes strips byte-identical to the full composite BY CONSTRUCTION
  # (the rotation path's proven shape; SWCanvas' rect clip clamps the iterated pixels,
  # so this costs the same inner-loop work as the old sub-rect spelling).
  _compositeScaleOnly: (aContext, clippingRectangle, appliedShadow, buffer) ->
    slot = @bounds
    s = @transformSpec.scale
    A = @transformSpec._anchorFor slot

    # exact on-screen destination rect (logical) = slot scaled by s about anchor A
    dstLeft  = A.x + s * (slot.left()   - A.x)
    dstTop   = A.y + s * (slot.top()    - A.y)
    dstRight = A.x + s * (slot.right()  - A.x)
    dstBot   = A.y + s * (slot.bottom() - A.y)
    dstRect  = new Rectangle dstLeft, dstTop, dstRight, dstBot

    visibleDst = dstRect.intersect clippingRectangle
    return if visibleDst.isEmpty()

    cpr = ceilPixelRatio
    aContext.save()
    aContext.globalAlpha = (if appliedShadow? then appliedShadow.alpha else 1) * @alpha
    # INTEGER-scale zooms stay NEAREST-NEIGHBOR by explicit opt-out (owner D2a,
    # scale-smoothing arc): an integer axis-aligned upscale is pure pixel
    # duplication — crisp and information-preserving — and both backends honor
    # the standard flag, so native and SWCanvas agree at every scale: integer
    # crisp, non-integer smooth. Restored by the restore() below. (Rotated
    # composites — 90°-multiples included — keep the smoothing sampler: the
    # spec matrix carries ~1e-16 trig residues at quadrant angles, and NN's
    # floor through a residue-skewed inverse picks wrong texels; the bilinear
    # zero-fraction path absorbs residues instead. See docs/BACKLOG.md.)
    aContext.imageSmoothingEnabled = false if s == Math.round s
    # Round the four clip EDGES and derive extents from them (dr-dl, db-dt), NOT
    # round(width) independently: if one cycle splits this island's damage into adjacent
    # strips, strip A's right edge round(boundary*cpr) equals strip B's left edge —
    # gapless partition by construction. The clip is in the INCOMING coordinate space
    # (identity on the normal pass, the shadow-offset translate on the shadow pass),
    # exactly like the rotation path's damage clip.
    dl = Math.round visibleDst.left() * cpr
    dt = Math.round visibleDst.top() * cpr
    dr = Math.round visibleDst.right() * cpr
    db = Math.round visibleDst.bottom() * cpr
    aContext.clipToRectangle dl, dt, dr - dl, db - dt
    aContext.drawImage buffer, 0, 0, buffer.width, buffer.height,
      dstLeft * cpr, dstTop * cpr, (dstRight - dstLeft) * cpr, (dstBot - dstTop) * cpr
    aContext.restore()

  # §4.2 general warp path (Phase 2 — rotation, and rotation+scale): render-straight-then-warp,
  # composing onto the incoming CTM (transform, not setTransform) so the shadow pass' offset
  # translate warps correctly for free. A REAL path clip to (damage ∩ screen footprint) is
  # MANDATORY — a transformed drawImage can't express the damage-rect clip via src/dst rects, and
  # a spill would paint over un-repainted front content (z-order corruption). The whole buffer
  # is warped under the clip, every composite: this is the DIRECT warp, for a rotation the warped
  # layer does not serve (_warpedLayerLive: the native page, the cache off, a slot at a fractional
  # place, a picture, a layer past the engine's size); the layer is this same warp made once
  # (_compositeWarpedLayer). Mechanism and the bilinear sampling contract:
  # docs/architecture/transforms.md §8, §9.
  _compositeTransformed: (aContext, clippingRectangle, appliedShadow, buffer) ->
    slot = @bounds
    footprint = @_screenFootprintForDamage()          # rotated slot-box AABB (logical, padded)
    visibleDst = footprint.intersect clippingRectangle
    return if visibleDst.isEmpty()
    m = @transformSpec.matrixForSlot slot             # virtual-logical → screen-logical
    cpr = ceilPixelRatio
    aContext.save()
    aContext.globalAlpha = (if appliedShadow? then appliedShadow.alpha else 1) * @alpha
    # clip in the INCOMING coordinate space (device pixels — identity CTM on the normal pass,
    # the shadow-offset translate on the shadow pass) BEFORE the warp, so the clip is the actual
    # on-screen damage region and the warp transform below does not move it.
    aContext.clipToRectangle visibleDst.left() * cpr, visibleDst.top() * cpr, visibleDst.width() * cpr, visibleDst.height() * cpr
    # CTM ← (incoming CTM) · (device-scale · island matrix): maps virtual-logical slot coords → device.
    aContext.transform cpr * m.a, cpr * m.b, cpr * m.c, cpr * m.d, cpr * m.e, cpr * m.f
    aContext.drawImage buffer, 0, 0, buffer.width, buffer.height, slot.left(), slot.top(), slot.width(), slot.height()
    aContext.restore()

  # ---------------------------------------------------------------------------
  # THE WARPED LAYER (a rotated island on the SWCanvas page; _warpedLayerLive says when). A drag moves me by whole
  # device pixels, so my turned picture is the same every frame up to a whole-pixel offset: the buffer is warped ONCE,
  # into device space by the SLOT-RELATIVE matrix, and every composite copies that layer at my slot's device origin --
  # a step-1 blit, which SWCanvas runs as a 32-bit row copy, where the direct warp resamples the whole buffer
  # bilinearly twice a frame (shadow pass, content pass). Warped by the slot-relative matrix, the layer depends on my
  # content, my slot's extent, my spec and the pixel ratio, never on where I stand: a move keeps it.
  #   It equals the direct warp (_compositeTransformed) by construction wherever the two matrices sample alike: the
  # layer is drawn over transparent at alpha 1, so it holds each sampled pixel unchanged, and the copy reads it back
  # unresampled under the same clip and applies the alpha arithmetic the warp applies; and a silhouette of a warp is
  # a warp of the silhouette (alpha is filtered alone, and black stays black). What is left is the floating point of
  # two matrices equal as mathematics, the absolute and the slot-relative one, which shows only at an exact TIE (a
  # pixel centre exactly on a turned edge, a filtered channel exactly on .5): there the direct warp's own answer
  # depends on where I stand, and the layer gives one answer at every position. SystemTest_macroIslandBufferCacheByteIdentity
  # holds the layer against the direct warp (the cache off warps the direct way).
  # ---------------------------------------------------------------------------

  # The layer's geometry for my spec, my slot and the pixel ratio -- or undefined when the layer would exceed the
  # engine's size (WARPED_LAYER_MAX_SIDE): there is no layer then, and I warp the direct way.
  #  - matrix: D, the slot-relative matrix scaled to device pixels, as the direct warp scales the absolute one;
  #  - origin: O, the layer's top-left in whole device pixels from my slot's top-left: the turned slot box's top-left
  #    floored, less a margin of 2;
  #  - extent: the layer's size, from O to the turned box's bottom-right ceiled, plus 2;
  #  - key: the scalars D and the layer are a pure function of -- rotation, scale, the slot-relative anchor, the slot's
  #    extent, ceilPixelRatio -- joined as text, which names each number exactly. Never the slot's position.
  _warpedLayerGeometry: ->
    slot = @bounds
    spec = @transformSpec
    cpr = ceilPixelRatio
    m = spec.slotRelativeMatrixFor slot
    D = { a: cpr * m.a, b: cpr * m.b, c: cpr * m.c, d: cpr * m.d, e: cpr * m.e, f: cpr * m.f }
    box = spec._mapRectExactWithMatrix D, new Rectangle 0, 0, slot.width(), slot.height()
    origin = new Point (Math.floor(box.left()) - 2), (Math.floor(box.top()) - 2)
    extent = new Point (Math.ceil(box.right()) - origin.x + 2), (Math.ceil(box.bottom()) - origin.y + 2)
    return undefined if extent.x > TransformFrameWdgt.WARPED_LAYER_MAX_SIDE or extent.y > TransformFrameWdgt.WARPED_LAYER_MAX_SIDE
    anchor = spec.slotRelativeAnchorFor slot
    key = [spec.rotationDegrees, spec.scale, anchor.x, anchor.y, slot.width(), slot.height(), cpr].join ","
    { key: key, matrix: D, origin: origin, extent: extent }

  # Composite by COPYING the layer: what _compositeTransformed does up to its clip -- my buffer refreshed (its funnel
  # keeps a layer in step), the alpha, the clip to footprint ∩ damage in device pixels -- then one drawImage of the
  # layer, or on the shadow pass of its silhouette twin, at my slot's device origin plus O. Every context this draws
  # into carries a translation and nothing else (the world canvas, the shadow pass's offset, a viewport's scroll, a
  # parent island's buffer), a whole one by the whole-pixel rule (_warpedLayerLive), and my slot's device origin is
  # whole by the same rule: a translation by whole device pixels, so a copy. The layer is built here, at the first
  # composite that shows it, when it is missing or was warped for another key.
  _compositeWarpedLayer: (aContext, clippingRectangle, appliedShadow, geometry) ->
    buffer = @_refreshIslandBuffer()
    return if !buffer?
    visibleDst = @_screenFootprintForDamage().intersect clippingRectangle
    return if visibleDst.isEmpty()
    @_buildWarpedLayer buffer, geometry  unless @_warpedLayer? and @_warpedLayerKey == geometry.key
    image = if appliedShadow? then @_shadowSilhouetteOfWarpedLayer() else @_warpedLayer
    cpr = ceilPixelRatio
    aContext.save()
    aContext.globalAlpha = (if appliedShadow? then appliedShadow.alpha else 1) * @alpha
    aContext.clipToRectangle visibleDst.left() * cpr, visibleDst.top() * cpr, visibleDst.width() * cpr, visibleDst.height() * cpr
    aContext.drawImage image, @bounds.left() * cpr + @_warpedLayerOffset.x, @bounds.top() * cpr + @_warpedLayerOffset.y
    aContext.restore()

  # A new layer for `geometry`, warped from `buffer` whole (a fresh canvas is transparent: nothing to clear).
  _buildWarpedLayer: (buffer, geometry) ->
    @_warpedLayer = HTMLCanvasElement.createOfPhysicalDimensions geometry.extent
    @_warpedLayerKey = geometry.key
    @_warpedLayerOffset = geometry.origin
    @_warpedLayerSilhouette = undefined
    @_warpBufferIntoLayer buffer, geometry.matrix

  # The one warp into the layer, the build's and every partial refresh's: the buffer drawn onto my slot box at the
  # origin through D, shifted by -O so that the layer's pixel (0, 0) is device pixel O. With a `clip` (opts: a rect of
  # whole layer pixels) that rect is cleared first and the draw hard-clipped to it: the warp computes each pixel from
  # the buffer alone, so the rect comes out as a whole rebuild would make it, and the rest of the layer stays as it
  # is. The layer's context is mine alone and always restored, so it stands at the identity transform here.
  _warpBufferIntoLayer: (buffer, D, opts = {}) ->
    clip = opts.clip
    lctx = @_warpedLayer.getContext "2d"
    lctx.save()
    if clip?
      lctx.clearRect clip.left(), clip.top(), clip.width(), clip.height()
      lctx.clipToRectangle clip.left(), clip.top(), clip.width(), clip.height()
    lctx.setTransform D.a, D.b, D.c, D.d, D.e - @_warpedLayerOffset.x, D.f - @_warpedLayerOffset.y
    lctx.drawImage buffer, 0, 0, buffer.width, buffer.height, 0, 0, @bounds.width(), @bounds.height()
    lctx.restore()

  # THE FUNNEL'S SECOND DUTY: the layer follows the buffer, at once, wherever the buffer's pixels change
  # (_rasterizeIslandContent, after its repaint; never for a picture, whose raster is not the buffer).
  #  - a fresh buffer canvas (no `clip`: the first build, an extent change, a new atlas generation, the cache off) or
  #    a layer warped for another key: the layer goes, and the next composite that shows it builds it anew;
  #  - a rect repainted into the kept buffer: the layer rect that rect can reach is warped again, and so is the
  #    silhouette twin's same rect, if the twin has been built.
  _keepWarpedLayerInStepWithBuffer: (clip) ->
    return if !@_warpedLayer?
    geometry = @_warpedLayerGeometry() if clip?
    unless geometry? and geometry.key == @_warpedLayerKey
      @_dropWarpedLayer()
      return
    rect = @_warpedLayerRectReachedBy clip, geometry.matrix
    return if rect.isEmpty()
    @_warpBufferIntoLayer @_islandBuffer, geometry.matrix, {clip: rect}
    @_refreshWarpedLayerSilhouetteRect rect  if @_warpedLayerSilhouette?

  # The layer rect, in layer pixels, that a buffer repaint of `clip` (virtual, my plane) can change: a layer pixel
  # outside it samples no texel the repaint touched. `clip` is taken relative to my slot's origin and snapped OUTWARD
  # to whole buffer texels (1/ceilPixelRatio px), so the refresh's coverage does not rest on every damage lane handing
  # over whole pixels; then grown by 1 logical px a side IN THE BUFFER'S PLANE, before the mapping: the bilinear taps
  # reach one texel, and a texel is 1/ceilPixelRatio px in that plane but `scale` px on the device, so a grow made
  # there is right at every scale where a fixed number of device px is not. Mapped through D, its box is taken out to
  # whole pixels plus 1 a side, moved by -O into the layer, and cut to the layer.
  _warpedLayerRectReachedBy: (clip, D) ->
    cpr = ceilPixelRatio
    relative = clip.translateBy @bounds.origin.neg()
    texels = new Rectangle (Math.floor(relative.left() * cpr) / cpr), (Math.floor(relative.top() * cpr) / cpr), (Math.ceil(relative.right() * cpr) / cpr), (Math.ceil(relative.bottom() * cpr) / cpr)
    box = @transformSpec._mapRectExactWithMatrix D, texels.expandBy 1
    O = @_warpedLayerOffset
    reached = new Rectangle (Math.floor(box.left()) - 1 - O.x), (Math.floor(box.top()) - 1 - O.y), (Math.ceil(box.right()) + 1 - O.x), (Math.ceil(box.bottom()) + 1 - O.y)
    reached.intersect new Rectangle 0, 0, @_warpedLayer.width, @_warpedLayer.height

  # The silhouette twin follows the layer rect just warped again: that rect's silhouette made apart, in a canvas of
  # its own size (HTMLCanvasElement.blackSilhouetteOfRect: a copy, then a whole-canvas "source-in" fill), the twin's
  # rect cleared and the patch copied in -- every step a step-1 copy or a whole-surface fill, the two SWCanvas runs as
  # 32-bit loops. (The same fill under a clip on the twin itself takes SWCanvas's two-pass path: three times slower.)
  _refreshWarpedLayerSilhouetteRect: (rect) ->
    patch = HTMLCanvasElement.blackSilhouetteOfRect @_warpedLayer, rect, WorldWdgt.theme.shadowColor
    sctx = @_warpedLayerSilhouette.getContext "2d"
    sctx.clearRect rect.left(), rect.top(), rect.width(), rect.height()
    sctx.drawImage patch, rect.left(), rect.top()

  # The layer's black silhouette, which the shadow pass copies (the shadow a rotated island casts is its content's
  # silhouette: docs/architecture/transforms.md §8.2): built at the first shadow pass that wants it, then kept in step
  # by the funnel (_refreshWarpedLayerSilhouetteRect) for as long as the layer lives.
  _shadowSilhouetteOfWarpedLayer: ->
    if !@_warpedLayerSilhouette?
      @_warpedLayerSilhouette = HTMLCanvasElement.blackSilhouetteOf @_warpedLayer, WorldWdgt.theme.shadowColor
    @_warpedLayerSilhouette

  # ---------------------------------------------------------------------------
  # THE OCCLUSION CLAIM (docs/architecture/occlusion-culling.md §2a). A turned or scaled island answers the hook every
  # coverer answers, Widget.opaqueCoveredRect, with the largest upright rect inside its turned opaque body, and the
  # three readers of that hook then skip what it covers: what lies under me on the desktop
  # (WorldWdgt._paintedFromFrontmostCoverer), the shadow under my own body (Widget._partsWhereMyShadowCanShow), and
  # what the hand carries me across (WorldWdgt._partCoveredByWhatTheHandCarries).
  #   Safe for the reason every claim is: inside the rect my composite writes fully opaque pixels alone -- every tap it
  # samples is opaque, at a globalAlpha of 1 -- so the shadow pass and everything behind me are painted over there, and
  # skipping them changes no pixel; and whatever else my content paints over its opaque fill leaves it opaque. A claim
  # may only err small: each condition below that is in doubt answers undefined, a redundant repaint, never a dropped
  # pixel.
  # ---------------------------------------------------------------------------

  # The rect I provably paint fully opaque, in my parent's plane, or undefined for none -- never an empty rect (the
  # readers take undefined as "covers nothing"). At identity I am a plain invisible panel and answer as one (super: I
  # hold no fill, so I claim nothing). Turned or scaled, when my composite may claim at all
  # (_compositeMayClaimOpaqueCover), I claim where my warp lays down my content's opaque rect as it is about to paint
  # (_opaqueRectMyContentIsAboutToPaint), drawn in until every pixel inside samples opaque texels only
  # (_rectMyWarpPaintsOpaqueInside). A pure scale claims by the same geometry, at an angle of 0.
  opaqueCoveredRect: ->
    return super() if @transformSpec.isIdentity()
    return undefined if !@_compositeMayClaimOpaqueCover()
    covered = @_opaqueRectMyContentIsAboutToPaint()
    return undefined if !covered?
    @_rectMyWarpPaintsOpaqueInside covered

  # May my composite claim opaque cover at all?
  #  - On the SWCanvas page alone (_pageDrawsOnSWCanvas): the claim says that every pixel inside it comes out of a warp
  #    opaque, a statement about a sampler, and SWCanvas's is the one read and measured here; there is nothing to win
  #    on the native page either, where the browser warps a turned window itself, at almost no cost.
  #  - Not as an ephemeral: a translucent screen-topper is never a coverer (Widget.opaqueCoveredRect's own first gate).
  #  - At an alpha of 1 only: my composite draws at a globalAlpha of my alpha.
  #  - Round exactly one child, the content whose opaque fill I pass on. With more, I claim nothing.
  _compositeMayClaimOpaqueCover: ->
    @_pageDrawsOnSWCanvas() and !@isEphemeral() and @alpha == 1 and @children.length == 1

  # My content's opaque rect (its own opaqueCoveredRect, in my virtual plane) cut to my slot, outside which my buffer
  # holds nothing -- when my content is about to paint there; else undefined.
  #   THE PAINT GATE LOOKS BELOW ME. A content hidden or collapsed leaves my buffer EMPTY while I stay visible, and each
  # reader's own guard asks about me alone (the frontmost scan my clippedThroughBounds, the carried scan my
  # preliminaryCheckNothingToDraw, the shadow split my own paint running at all), never about what I hold. So my
  # content is asked here the question the carried scan asks of a carried widget, as of the live screen.
  _opaqueRectMyContentIsAboutToPaint: ->
    content = @children[0]
    covered = content.opaqueCoveredRect()
    return undefined if !covered?
    covered = covered.intersect @bounds
    return undefined if covered.isEmpty() or content.preliminaryCheckNothingToDraw covered, world.worldCanvasContext
    covered

  # The rect, in my parent's plane, inside which my warp of `covered` (my content's opaque rect, virtual) paints every
  # pixel from opaque texels alone -- or undefined when none is left. The geometry is my spec's
  # (TransformSpec.largestAxisAlignedRectInsideTurned); the margins round it are mine, each for its own reason:
  #  - first `covered` is drawn in by _opaqueClaimInset a side, in my VIRTUAL plane, where the warp's taps read my buffer;
  #  - the largest upright rect inside that, as my spec turns and scales it, is moved to where my spec takes its EXACT
  #    centre (Rectangle.center floors a half), mapPoint being right for an absent and a pinned anchor alike;
  #  - its edges are rounded inward to whole px, and one more px is taken off each side: the geometry is exact
  #    mathematics carried out in floating point, apart from the matrices the composite samples through, and a claim
  #    may only err small.
  _rectMyWarpPaintsOpaqueInside: (covered) ->
    drawnIn = covered.insetBy @_opaqueClaimInset()
    return undefined if drawnIn.isEmpty()
    centre = new Point drawnIn.left() + drawnIn.width() / 2, drawnIn.top() + drawnIn.height() / 2
    turned = @transformSpec.largestAxisAlignedRectInsideTurned drawnIn
    inside = turned.translateBy @transformSpec.mapPoint(centre, @bounds).subtract(centre)
    claim = new Rectangle (Math.ceil(inside.left()) + 1), (Math.ceil(inside.top()) + 1), (Math.floor(inside.right()) - 1), (Math.floor(inside.bottom()) - 1)
    return undefined if claim.isEmpty()
    claim

  # How far my claim stands in from my content's opaque rect, a side, in logical px of my VIRTUAL plane (where the
  # warp's taps read my buffer): 2 at a scale of 1 or more -- 2 texels at a pixel ratio of 1 and 4 at 2, where
  # SWCanvas's bilinear taps reach one texel past a sample point, at any scale; below a scale of 1, 2 / scale rounded
  # up, a margin that grows as the warp minifies, kept for a sampler that averages more texels the more it does.
  _opaqueClaimInset: ->
    scale = @transformSpec.scale
    if scale >= 1 then 2 else Math.ceil 2 / scale

  # ---------------------------------------------------------------------------
  # THE PLANE-MAPPING PROTOCOL, my half (ViewportWdgt answers it too, for its scrolled contents).
  # Widget's screen↔plane walks ask every ancestor they climb through whether it maps the plane
  # of the child they climbed from: a non-identity island maps its content's (virtual) plane into
  # its own by its similitude, pivoting on its slot box (@bounds); at identity it maps nothing, so
  # the walks pass it by and their same-object dormant returns hold. Each mapping verb is one
  # TransformSpec call with my slot box as the pivot — mapRect (the padded integer damage AABB) and
  # mapRectExact stay the two separate bodies TransformSpec keeps them; the clip I impose is my own
  # clippedThroughBounds, and rotationDegreesOfChildPlane / scaleOfChildPlane read my spec's fields.
  # ---------------------------------------------------------------------------
  mapsPlaneOfChild: (child) ->
    !@transformSpec.isIdentity()

  mapPointFromChildPlane: (aPoint) ->
    @transformSpec.mapPoint aPoint, @bounds

  mapPointIntoChildPlane: (aPoint) ->
    @transformSpec.inverseMapPoint aPoint, @bounds

  # The damage lane (Widget.mapRectToScreen). §4.4 buffer cache — the "destination" (new-position)
  # deposit: the PRE-mapping rect is in my virtual (buffer) plane, so it is exactly the region the
  # widget now occupies in my buffer — and the damage lanes pass it already grown to the widget's
  # drawnAreaAround, so it covers the shadow px (and a selected kept mark's ring) in every crossed
  # plane too. Deposit it as
  # content-damage. Only the two damage-flesh-out lanes pass depositBufferDamage=true -- the
  # destination half through Widget.mapRectToScreen, the source half through screenRectOfBufferRect
  # below -- and every other walk passes false, so a mere repaint never dirties the buffer. Each
  # crossed island deposits, which handles nesting for free; a widget off every island never gets here.
  mapDamageRectFromChildPlane: (aRect, depositBufferDamage) ->
    @_depositIslandBufferDamageRect aRect if depositBufferDamage
    @transformSpec.mapRect aRect, @bounds

  # WHERE A PLACE ON MY BUFFER SHOWS ON SCREEN, as I stand now: the place (relative to my slot origin, as a
  # widget painted into my buffer records it, Widget._recordDrawnAreaForNextDamageRects) put back in my
  # content plane at my slot origin now, then carried up by the damage lane's walk begun at me -- or above me,
  # when I have since become the identity and map nothing. With depositBufferDamage the place is also marked
  # for rastering again, in my buffer and in the buffer of every island above me.
  screenRectOfBufferRect: (aRect, depositBufferDamage) ->
    firstRoot = if @transformSpec.isIdentity() then @_enclosingMappedPlaneRoot() else @
    @_carryRectToScreenFrom firstRoot, (aRect.translateBy @bounds.origin), depositBufferDamage

  # The OUTERMOST island's visible rect clips the mapped damage (§4.11), so each island crossed
  # replaces the clip so far with its own — read at the crossing (pure per geometryVersion, so the
  # value equals an after-the-walk read) and carried along by any LATER translation, so the damage
  # lane's one final intersect meets both rects in the same (screen) plane even when an island sits
  # inside a scrolled pane.
  mapClipFromChildPlane: (clipSoFar) ->
    @clippedThroughBounds()

  mapRectExactFromChildPlane: (aRect) ->
    @transformSpec.mapRectExact aRect, @bounds

  # the linear part of my similitude, for Widget's accumulated* (Σ degrees, ∏ scales over the
  # islands above a widget, innermost first); a translation contributes neither, so only an island
  # answers these
  rotationDegreesOfChildPlane: ->
    @transformSpec.rotationDegrees

  scaleOfChildPlane: ->
    @transformSpec.scale

  # ---------------------------------------------------------------------------
  # the island's TWO FACES for clipping/bounds (plan §4.11); mechanism: docs/architecture/transforms.md §4.
  # fullClippedBounds / SLOWfullClippedBounds are inherited from ClippingWdgt and
  # delegate to clippedThroughBounds / SLOWclippedThroughBounds, so overriding those two (+ clipThrough)
  # is sufficient. SLOW-oracle twins are overridden IN LOCKSTEP (doubleCheckCachedMethodsResults gate).
  # ---------------------------------------------------------------------------

  # screen footprint of the slot box under the current spec (padded integer AABB).
  _screenFootprintForDamage: ->
    @transformSpec.mapRect @bounds, @bounds

  # Phase 4B (§6): the SCREEN position of the rotation anchor. The anchor is a FIXED POINT of the
  # island's OWN transform (matrixForSlot maps A→A), so it is constant as the island spins — a stable
  # pivot for the rotate handle. localPointToScreen applies any ANCESTOR islands' transforms (none for
  # a top-level island ⇒ the anchor returns unchanged); it deliberately does NOT re-apply my own.
  screenAnchor: ->
    @localPointToScreen @transformSpec._anchorFor(@bounds)

  # THE CLIP ABOVE ME, as it reaches me: my first clipping ancestor's clip-through, as that ancestor
  # answers it for the child of its own I stand in (ClippingWdgt.clipThroughForDescendant) -- a
  # window cuts it to the box it gives its content when I stand in that content (as the content, or
  # inside a content that clips nothing), a viewport to its plane box when I stand in its plane. That
  # ancestor is a ClippingWdgt, the only class that clips at its rectangle, so the question is sent
  # unprobed. My world-facing face cuts my turned footprint by it (clippedThroughBounds below), the
  # box the pointer's test of my descendants reads too (Widget.isPointerTargetAt, AM-I-UNHIDDEN).
  _ancestorScreenClip: ->
    (@firstParentClippingAtBounds() ? world).clipThroughForDescendant @

  # The uncached twin, in lockstep (the SLOW oracle's).
  _SLOWancestorScreenClip: ->
    (@SLOWfirstParentClippingAtBounds() ? world).SLOWclipThroughForDescendant @

  # child-facing clip terminal: the slot box only (plane-pure).
  clipThrough: ->
    return super() if @transformSpec.isIdentity()
    if @checkClipThroughCache == WorldWdgt.geometryVersion
      result = @cachedClipThrough
    else if @isOrphan() or !@visibleBasedOnIsVisibleProperty() or @isInCollapsedSubtree()
      @checkClipThroughCache = WorldWdgt.geometryVersion
      @cachedClipThrough = Rectangle.EMPTY
      result = @cachedClipThrough
    else
      @checkClipThroughCache = WorldWdgt.geometryVersion
      @cachedClipThrough = @boundingBox()   # slot box, virtual — NO ancestor intersect
      result = @cachedClipThrough
    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "clipThrough", result, @SLOWclipThrough(), "island"
    return result

  SLOWclipThrough: ->
    return super() if @transformSpec.isIdentity()
    if @isOrphan() or !@SLOWvisibleBasedOnIsVisibleProperty() or @SLOWisInCollapsedSubtree()
      return Rectangle.EMPTY
    @boundingBox()

  # world-facing damage rect: screen footprint ∩ ancestor screen clips.
  clippedThroughBounds: ->
    return super() if @transformSpec.isIdentity()
    if @checkClippedThroughBoundsCache == WorldWdgt.geometryVersion
      result = @cachedClippedThroughBounds
    else if @isOrphan() or !@visibleBasedOnIsVisibleProperty() or @isInCollapsedSubtree()
      @checkClippedThroughBoundsCache = WorldWdgt.geometryVersion
      @cachedClippedThroughBounds = Rectangle.EMPTY
      result = @cachedClippedThroughBounds
    else
      @checkClippedThroughBoundsCache = WorldWdgt.geometryVersion
      @cachedClippedThroughBounds = @_screenFootprintForDamage().intersect @_ancestorScreenClip()
      result = @cachedClippedThroughBounds
    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "clippedThroughBounds", result, @SLOWclippedThroughBounds(), "island"
    return result

  SLOWclippedThroughBounds: ->
    return super() if @transformSpec.isIdentity()
    if @isOrphan() or !@SLOWvisibleBasedOnIsVisibleProperty() or @SLOWisInCollapsedSubtree()
      return Rectangle.EMPTY
    @_screenFootprintForDamage().intersect @_SLOWancestorScreenClip()
