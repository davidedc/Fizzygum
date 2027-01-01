# The WorldWdgt takes over the canvas on the page
# no-scripting-api: a press and a click on the desktop do nothing of mine (pressBegan answers false, activated nothing)
class WorldWdgt extends IconGridPanelWdgt

  # world.browserInput -- the page's DOM input adapter (BrowserInputBridge): the browser's event
  # listeners, which turn browser events into records on @inputEventsQueue, and the on-screen
  # keyboard's hidden <input>. Built by the constructor, released by the dissolution.
  browserInput: undefined

  errorConsole: undefined

  # Scratch buffer holding the last serialised widget's string. It is a CARRIER between two
  # separate user actions -- the "Serialise widget to memory" test-menu row (or a macro's
  # evaluateString step) writes it, and the "Deserialize from memory and attach to …" rows
  # that follow read it back -- which is what lets serialization be driven as two menu picks instead of one
  # atomic call. It is undefined until a widget has been serialised to memory. Nothing else reads it, and its
  # value means nothing outside the pair.
  lastSerializationString: undefined

  # these variables shouldn't be static to the WorldWdgt, because
  # in pure theory you could have multiple worlds in the same
  # page with different settings
  @preferencesAndSettings: undefined
  # the world's LOOK (colours, font roles, chrome metrics); preferencesAndSettings keeps behaviour
  @theme: undefined

  @dateOfPreviousCycleStart: undefined
  @dateOfCurrentCycleStart: undefined

  # The .time of the input event currently being dispatched by _playQueuedEvents
  # (a deterministic scheduled ms for macro playback; a real ms for browser users).
  # Exposed so event handlers can reason in EVENT time rather than wall-clock time —
  # used by the hand's multi-click recognition to forget a stale double/triple-click
  # candidate on an event-time gap (deterministic), instead of depending on a
  # wall-clock setTimeout that can fire late under heavy-cycle load.
  @timeOfEventBeingProcessed: undefined

  # THE NAME OF AN INFO-DOC FLAG, in one place: "the info doc of <key> was created" is an own boolean
  # field of the world, `infoDoc_<key>_created`, set by InfoDocs, saved and restored with the world, and
  # cleared by its teardown -- each of which asks here.
  @infoDocFlagName: (key) ->
    "infoDoc_" + key + "_created"

  @isInfoDocFlagName: (name) ->
    typeof name is "string" and /^infoDoc_.+_created$/.test name

  showRedraws: false
  doubleCheckCachedMethodsResults: false

  # affine transforms (docs/plans/affine-transforms-plan.md §4.5): set to the island
  # currently refreshing its buffer while its content subtree paints INTO that
  # buffer (not the world canvas), so those descendants still record their
  # (virtual) last-painted bounds for the flesh-out "source" cleanup rect. undefined on
  # every ordinary paint — the whole affine machinery is dormant otherwise.
  paintingIntoIslandBuffer: undefined

  # THE SURFACE WHOSE PICTURE FOR ITS MARKS IS BEING PAINTED (PanelWdgt.pictureForMarks: what a mark's reading verbs
  # read of a surface that keeps its marks as widgets), set around that one paint and undefined on every other. While
  # it is set the walk paints what a person sees of the surface's plane and nothing that only stands over it: no
  # widget left out of copies and saves, nor its subtree (Widget.preliminaryCheckNothingToDraw: an open stroke's mark,
  # the tool's feedback, the caret, a grip, a drag affordance), no selection ring, highlight or hosted mark's ring
  # (Widget._paintOverlaysOverMySubtree, my own overlays and highlights, PanelWdgt._paintMyChildrenFrom,
  # FrameWdgt.paintIntoAreaOrBlitFromBackBuffer) and not the hand; and it keeps the screen's live-tree gates, as an
  # island buffer's paint does. The paint goes to a canvas of its own, so it records no drawn area, and an island on
  # the surface rasterises a fresh picture (TransformFrameWdgt._compositeIslandBuffer, forAPicture).
  paintingAPictureForMarksOf: undefined

  # The A/B switch for the _-private *DeferredSettle layout methods (Widget._setMaxDimDeferredSettle, ...; _-private +
  # stream-handler-restricted by check-layering [O]). ON (default): a *DeferredSettle call defers its layout flush to
  # the ONE end-of-cycle settle (a gesture/stream draining many mutations per frame collapses N flushes into 1).
  # OFF: every *DeferredSettle call self-settles immediately (its NoSettle core under _settleLayoutsAfter, exactly like
  # the plain public setter), so we can A/B and MEASURE whether deferred settling is actually warranted for a given stream
  # -- toggle at runtime (`world.deferredSettlingEnabled = false`) and re-run docs/tooling/coalescing-measurement.md. (Default
  # ON keeps current behaviour: the *DeferredSettle calls are byte-identical to the _NoSettle cores they wrap.)
  deferredSettlingEnabled: true

  # *DeferredSettle DECLARATION tracking (Widget._deferredSettleDeclare / _setMaxDimDeferredSettle). _deferredSettleDeclarationDepth
  # is > 0 while a DECLARED deferred-settle mutation runs, so the off-settle invalidates it schedules are known to be
  # intentional. auditUndeclaredEndOfCycle (DEBUG, default off) turns on the end-of-cycle check that LOGS every
  # UNDECLARED off-settle push -- the "careless" set (a public method that forgot to self-settle, or a stream
  # not yet on a *DeferredSettle entrypoint) the eventual declared-deferred-settling gate will reject. Off => ~zero overhead.
  _deferredSettleDeclarationDepth: 0
  auditUndeclaredEndOfCycle: false
  _undeclaredEndOfCyclePushes: undefined

  # PAINT must be READ-ONLY: the cycle PROCESSES EVENTS (fixing layouts step by step) -> FIXES the deferred-settle
  # layouts (recalculateLayouts) -> PAINTS (_repaintDamagedRects), with NO layout work at paint. auditPaintTimeLayout-
  # Scheduling (DEBUG, default off) turns on the check that LOGS every layout (re-)schedule reached DURING the
  # paint pass (healingRectanglesPhase true) -- i.e. a widget that scheduled layout while being painted, crossing
  # the render/layout boundary. The caret's paint-time scroll-follow (the original offender) was moved off paint
  # and now settles per-event IN PLACE as the caret's _reLayout (CaretWdgt._requestScrollFollow). Off => ~zero overhead.
  auditPaintTimeLayoutScheduling: false
  _paintTimeLayoutSchedules: undefined

  # ⛔ The tier-naming and notification-settle gates deliberately have NO flag here, and adding one
  # is a mistake this note exists to prevent. Both take every observation from their prelude's own
  # prototype wrappers, which never consult a flag -- so a flag for either would have no reader, and
  # arming it would be a no-op in both directions (measured; docs/archive/world-reset-by-reconstruction-plan.md §D5c). Any flag in this family
  # needs a READER in product code first. auditUndeclaredEndOfCycle above is the live member: there
  # the recording genuinely sits behind it, in Widget._invalidateLayout.

  automator: undefined

  # this is the actual reference to the canvas
  # on the html page, where the world is
  # finally painted to.
  worldCanvas: undefined
  worldCanvasContext: undefined

  # where the world actually RENDERS, and the context that carries the result to the page.
  # Under the SWCanvas backend @worldRenderCanvas is a separate software canvas whose pixels
  # are blitted onto the DOM canvas once per painted frame through @domBlitContext (see
  # blitRenderCanvasToDOM). Under the native backend the render canvas IS the DOM canvas and
  # there is no blit, so @domBlitContext stays undefined. Both are set in the constructor.
  worldRenderCanvas: undefined
  domBlitContext: undefined

  canvasForTextMeasurements: undefined
  canvasContextForTextMeasurements: undefined
  cacheForTextMeasurements: undefined
  cacheForTextParagraphSplits: undefined
  cacheForParagraphsWordsSplits: undefined
  cacheForParagraphsWrappingData: undefined
  cacheForTextWrappingData: undefined
  cacheForTextBreakingIntoLinesTopLevel: undefined

  # the shared BackBuffers of texts and palettes, keyed by their content (each class's
  # createBufferCacheKey: everything the buffer's pixels are a function of), so every text or
  # palette drawn the same blits one buffer. Sized like the text measurement cache above.
  cacheForImmutableBackBuffers: undefined

  # By default the world will always fill
  # the entire page, also when browser window
  # is resized.
  # When this flag is set, the onResize callback
  # automatically adjusts the world size.
  automaticallyAdjustToFillEntireBrowserAlsoOnResize: true

  # The "keep filling the browser on every resize" decision the world was BUILT with, recorded at the
  # end of the constructor — i.e. AFTER the constructor's own sizing branch, so on the index page the
  # recorded value is the latched true. It is load-bearing at reconstruction: resetWorld hands it to
  # the replacement's constructor, so the successor is built with the policy BOOT chose rather than
  # with whatever the finished session left in @automaticallyAdjustToFillEntireBrowserAlsoOnResize
  # ("Fit whole page", the dev context-menu item, latches that ON for good).
  #   There is deliberately no companion record of the boot EXTENT. A world's size is world-level
  # mutable state, and coming back from a mid-session resize is CONSTRUCTION's job: the replacement
  # runs the same sizing branch boot's world ran — size the canvas, then set the bounds from it —
  # so a remembered extent would be a second, weaker answer to a question construction already
  # settles.
  _bootAutoAdjustToFillEntireBrowserAlsoOnResize: undefined

  wdgtsDetectingClickOutsideMeOrAnyOfMeChildren: undefined
  hierarchyOfClickedWdgts: undefined
  hierarchyOfClickedMenus: undefined
  popUpsMarkedForClosure: undefined
  freshlyCreatedPopUps: undefined
  openPopUps: undefined

  @frameCount: 0
  # Monotonic GEOMETRY-CACHE VERSIONS (integers; replaced the four numberOf* counters
  # whose string-concatenated key was rebuilt on every bounds query, Tier F 2026-07-02):
  #   structureVersion  -- bumped on tree adds/removes only
  #   visibilityVersion -- bumped on adds/removes + visibility flips + collapse flips
  #   geometryVersion   -- bumped on all of the above + raw moves/resizes
  # A cache stamps the version it was computed at and is valid iff it is unchanged; each
  # event bumps every version whose caches it could invalidate, so hit/miss behaviour is
  # IDENTICAL to the old concatenated keys (misses cost recompute, never values).
  @structureVersion: 0
  @visibilityVersion: 0
  @geometryVersion: 0

  # THE CODE VERSION: how many times code changed under the world, a person's edit or run (noteCodeStepped, the one
  # place it moves). What running code COMPUTED and a store keeps holds only while that code stands, so a cache stamps
  # the version it was filled at and is filled again once it moved, as the three above are by theirs: every LRUCache
  # by itself, a picture kept in a field by its holder (MarkWdgt._myRasterStands). No cache is told of a code change,
  # and the build refuses one that is not stamped (buildSystem/check-code-stamped-caches.js).
  @codeVersion: 0

  @noteStructureChange: ->
    @structureVersion++
    @visibilityVersion++
    @geometryVersion++

  @noteVisibilityOrCollapseChange: ->
    @visibilityVersion++
    @geometryVersion++

  # Occlusion culling (docs/plans/occlusion-culling-plan.md P2, Avenue A). CLASS property so it is
  # untouched by world-snapshot serialization, and so a test / the profiler's --cull A/B and
  # DETERMINISM.md's "disable the mechanism" move can flip it globally. See
  # @fullPaintIntoAreaOrBlitFromBackBuffer / @_paintedFromFrontmostCoverer below.
  @occlusionCullingEnabled: true

  # §4.4 island buffer cache (docs/archive/island-buffer-cache-plan.md). CLASS property (untouched by
  # world-snapshot serialization; flippable by a test / the byte-identity A/B macro / the profiler's
  # --cache A/B). Default ON; a flip is pixel-invisible (the cache is byte-identical to rebuild-always
  # by construction, so it may simply drop caches). The per-island opt-out is
  # TransformFrameWdgt::cachesBuffer; the cache is active iff BOTH are on.
  @islandBufferCacheEnabled: true

  # §4.4 rect-list damage coalescing A/B (docs/archive/island-buffer-cache-rectlist-plan.md). Default ON: a frame
  # damaging several disjoint content regions rebuilds only those sub-rects. Flip OFF to force the v1
  # policy (collapse every deposit to one bounding box) — the instrument that proves the rect-list is
  # byte-identical to the bbox policy (macroIslandBufferCacheByteIdentity CASE 9) and measures the
  # multi-region win. Runtime-flippable; a flip is pixel-invisible (both policies keep the coverage
  # invariant). Class property, like islandBufferCacheEnabled.
  @damageRectListEnabled: true

  # §4.4 island buffer cache — the async-atlas invalidation epoch. SWCanvas loads glyph atlases
  # asynchronously; until warm, text rasterises as placeholder BLOCKS into cached back buffers
  # (SWCanvasElement-extensions swCanvasScheduleTextRefresh). When an atlas warms, the immutable
  # text-back-buffer cache is RESET so the text re-renders — and an island buffer is a FURTHER cache
  # downstream of those, so it must invalidate too (else a plain composite re-blits the frozen block
  # glyphs). This counter bumps on every immutable-cache reset (via resetImmutableBackBuffersCache
  # below), which also repaints the whole world: a bump without that repaint would have every island
  # rebuild while the screen repaints only what was damaged, and the two would disagree wherever a fresh
  # rasterization differs from the buffer an island kept. A TransformFrameWdgt full-rebuilds when its
  # stored epoch is stale. Class property (survives
  # world-snapshot serialization; matched to islandBufferCacheEnabled). See docs/archive/island-buffer-cache-plan.md §6.
  @immutableBackBufferGeneration: 0

  #: drawing

  # The single reset entry for the immutable text-back-buffer cache: resets it AND bumps the epoch so
  # downstream island buffers rebuild from the now-warm text, AND repaints everything — dropping the
  # cache means every text-bearing pixel on screen may be stale, so the full repaint is intrinsic to
  # the reset, not the caller's business (widget-citizenship point 2: I invalidate myself). Callers:
  # the test ground-truth oracles, and swCanvasScheduleTextRefresh's UNATTRIBUTED fallback — the
  # attributed atlas-warm path is the surgical noteColdGlyphRegionsWarm below. The requested repaint
  # needs no capture-side flag: every pixel read rides the end-of-cycle seam
  # (MacroToolkit.captureAtEndOfCycle, delivered after _repaintDamagedRects), so a read can never land
  # between this request and its flush.
  resetImmutableBackBuffersCache: ->
    @cacheForImmutableBackBuffers?.reset?()
    WorldWdgt.immutableBackBufferGeneration++
    @_fullChanged()

  #: code editing

  # A CLASS'S MEMBER CHANGED BY ONE CALL, a script's: the member `name` of the class named `className`
  # becomes `source` (CoffeeScript), the edit an inspector's Save makes, recorded and told once
  # (ClassMemberRef.changeSource: the member's comment and category KEPT unless `opts` names them,
  # opts.comment as lines of `#`, "" clearing it). Whatever it needs is loaded first, through the one door
  # to what loads on demand (world.parts.whenAvailable: the class's part, and the member reference's,
  # which brings the class source text with it), and at once where it is in. ANSWERS A PROMISE of the member
  # (its reference, as it now exists) once it runs the new code; rejected, the member as it was, by code that does not compile
  # (its error's isCompileError), a Refusal (`constructor`, the class itself, is no member to change, nor
  # is a name above the line the class's chain draws: a widget's own member, on a tool), and a class this
  # build can never provide. The classes come from the door's answer, named by string,
  # since core names no class of a lazy part bare (buildSystem/check-part-edges.js).
  # scripting API
  changeMethod: (className, name, source, opts = {}) ->
    @parts.whenAvailable [className, "MemberRef"], ([theClass, references]) ->
      references.of(theClass.prototype, name).changeSource source, opts

  #: notifications

  # PUBLIC notification: THE CODE STEPPED, in one of the two ways it can: under every widget (noteCodeChanged) or
  # under one (Widget.sourceChanged), whose run reaches whatever it names. Every cache of what code computed goes
  # stale at once, by the version it is stamped with: the code's own (codeVersion); the three the geometry caches
  # read, since a bound or a visibility is computed by code too; and the pictures', with the full repaint that step
  # owes (resetImmutableBackBuffersCache: an island drawn afresh over a screen that was not would disagree with it).
  # And the change may have mended what made a widget's paint or step throw (_giveBannedWidgetsAnotherChance).
  # Settles nothing: each caller settles round it as its own change asks.
  noteCodeStepped: ->
    WorldWdgt.codeVersion++
    WorldWdgt.noteStructureChange()
    @resetImmutableBackBuffersCache()
    @_giveBannedWidgetsAnotherChance()
    return

  # PUBLIC notification: CODE changed under every widget -- an inspector's gesture edited,
  # added, renamed, moved or removed a member of a class (its member reference's step, ClassMemberRef),
  # or edited the class's comment or categories (ClassCommentRef, CategoryRef), or
  # a snapshot's load returned the page's own such edits to boot and replayed the file's
  # (loadWorldSnapshot). What layout and paint DERIVE from code then shows on the next frame, as a
  # fresh build would show it:
  #   - the code steps (noteCodeStepped): every cache filled by running code is stale, everything is
  #     repainted, and every banned widget gets another chance;
  #   - every widget but me that stands when the change is noted, off-tree ones included, runs the step
  #     of a code change once (Widget._codeChangedNoSettle: its re-layout hook, its layout invalidated,
  #     its style noted), in one settle (my own repaint is the buffer reset's). A step may read a list
  #     again: a row it makes is made from the code as it now stands and is not told, a row it destroys
  #     before that row's turn is not told -- so each walk goes over the widgets standing when it
  #     begins, never over the live set it changes;
  #   - then, on the geometry that settle left, every widget that answers it is told the settle is done
  #     (noteCodeChangeSettled): what its step changed that a person must SEE and that reads laid-out
  #     geometry is done there -- a list whose chosen row followed the change, in a list read again,
  #     brings that row into view (ObjectListWdgt, MemberListWdgt).
  # The readers are the whole world, not the edited class's instances: a menu row re-fits its label's
  # measured lines, a stack reads its children's layout specs, an inspector's object list reflects its
  # verbs (ObjectListWdgt._codeChangedNoSettle), what stands on a method category follows its rename
  # and lets go of its removal (a categories list's choice, the inspector chosen there and a category's
  # member list: CategoryRef.asItStandsNow), and any widget may paint with a value
  # class or an appearance. What code already STORED (a colour a state change computed) shows the
  # edit only at its next trigger, as in a fresh build: an edit changes code, not state.
  noteCodeChanged: ->
    @noteCodeStepped()
    @_settleLayoutsAfter =>
      for eachWidget in Array.from(Widget.instances) when eachWidget isnt @ and !eachWidget.destroyed
        eachWidget._codeChangedNoSettle()
      return
    for eachWidget in Array.from(Widget.instances) when eachWidget isnt @ and !eachWidget.destroyed
      eachWidget.noteCodeChangeSettled?()
    return

  # PUBLIC notification (SWCanvas pages only — the fillText seam in SWCanvasElement-extensions
  # records the callers per DRAW): these widgets painted placeholder glyphs while their atlas
  # was cold, and the atlas has now warmed. Evict exactly the cache entries built during the
  # cold window (they may embed placeholder pixels, and entries are shared content-keyed across
  # widgets, so a kept entry would re-blit placeholders on the next hit) and repaint exactly
  # the affected widgets, through their shadow owners. The island-buffer epoch stays put: each
  # widget's own damage deposits into its island buffer through the exact flesh-out lanes, at the next
  # repaint -- and a picture taken before that repaint never reads an island's buffer
  # (TransformFrameWdgt._compositeIslandBuffer rasterises it fresh for a picture). resetImmutableBackBuffersCache
  # above remains the whole-world verb (test oracles; the unattributed-cold-draw fallback).
  #   Every widget ON SCREEN is repainted, and a widget the hand carries is on screen: its root is the
  # hand, not me (isOrphan asks for neither). Nothing else would heal it -- a carried widget is painted
  # again only when it moves -- so an atlas landing after a drag's last move would leave its boxes up
  # while the text gate, its flags cleared, reports the text settled. Only an orphan is skipped
  # (destroyed, detached, in the bin): its pixels are already erased.
  noteColdGlyphRegionsWarm: (widgets, cacheKeys) ->
    for key in cacheKeys
      @cacheForImmutableBackBuffers?.remove key
    for w in widgets
      continue unless w? and !w.isOrphan()
      # cross-invalidation-sanctioned: atlas-warm orchestration — the world repaints the
      # widgets recorded as having painted cold placeholder glyphs
      w._fullChangedIncludingShadowOwner()
    return

  # PUBLIC notification — a widget currently marked in my damage-bookkeeping lists was
  # deep-copied: the copy must inherit the mark (it will paint this cycle exactly where the
  # original would). I mutate MY OWN lists here, in the method the widget's deep-copy hook
  # (Widget.alignCopiedWidgetToDamageInfoDataStructures) invokes on me — widgets never push
  # onto my lists directly (widget-citizenship point 2).
  noteWidgetCopied: (originalWidget, copiedWidget) ->
    if @widgetsWithMaybeChangedPaintBounds.includes(originalWidget) and
     !@widgetsWithMaybeChangedPaintBounds.includes(copiedWidget)
      @widgetsWithMaybeChangedPaintBounds.push copiedWidget

    if @widgetsWithMaybeChangedFullPaintBounds.includes(originalWidget) and
     !@widgetsWithMaybeChangedFullPaintBounds.includes(copiedWidget)
      @widgetsWithMaybeChangedFullPaintBounds.push copiedWidget

  # PUBLIC notification — the wallpaper (world.wallpaper, my delegated collaborator) changed its
  # pattern. My DesktopAppearance paints the backdrop by reading world.wallpaper, so a pattern
  # change means my own pixels are stale. I invalidate MYSELF here, in the method the wallpaper
  # invokes on me (widget-citizenship point 2) — the wallpaper never reaches into my _changed().
  noteWallpaperChanged: ->
    @_changed()

  damageRects: undefined
  duplicatedDamageRectsTracker: undefined
  numberOfDuplicatedDamageRects: 0

  # THE HIGHLIGHTS DECLARED: target -> style (Highlight's style factories), written by the producers Highlight's
  # header names, and read once a cycle by _deriveHighlightRecords, beside the dock band's declaration below.
  widgetsToBeHighlighted: undefined

  # THE HIGHLIGHTS AS PAINTED (Highlight's header has the model): painter -> the records it paints, each a
  # value {style, box, radii}, its box in the painter's own plane. Derived once a cycle from the two
  # declarations (widgetsToBeHighlighted above, dragEmbedDockBandDeclared below) by _deriveHighlightRecords,
  # and read at paint time through highlightRecordsPaintedBy. A map, not a widget: nothing here is in the
  # tree, so nothing here is copied, saved or hit.
  _highlightRecordsByPainter: undefined

  # --- drag-embed affordance overlays (docs/specs/drag-embed-interaction-spec.md §6/§11) --------
  # The hand's state machine sets the *Declared slots each cycle (undefined = not wanted); the pre-paint
  # reconciler addDragAffordanceWidgets creates/moves/destroys the reconciler-owned overlay widgets. The dock
  # band's declaration makes no widget: it is a highlight, a record its host's painter paints
  # (_deriveHighlightRecords).
  # PRODUCT code (unlike the pinout debug path) — ships in the homepage build.
  dragEmbedChargeRingDeclared: undefined
  dragEmbedLabelDeclared: undefined
  dragEmbedLockBadgeDeclared: undefined
  dragEmbedDockBandDeclared: undefined
  dragEmbedChargeRingWdgt: undefined
  dragEmbedLabelWdgt: undefined
  dragEmbedLockBadgeWdgt: undefined

  # --- the tool's feedback (MarkWdgt.previewDot / previewShape / previewPolygon) ---------------------
  # WHAT A HELD TOOL SHOWS, as a mark declares it: {surface, box, paint} -- `surface` the drawing it shows on,
  # `box` a Rectangle in the surface's grid pixels (its drawingExtent), `paint` a function laying the feedback on
  # a context framed in those grid pixels -- or undefined for none. A mark's feedback verbs write it, and
  # MarkWdgt.clearPreview, the hand (ActivePointerWdgt._beginHostedStroke, _showTheToolInReach) and a drawing
  # opening a stroke or a pending text of its own (StretchableCanvasWdgt.strokeThrough, _holdPendingStampNoSettle)
  # clear it; reconcileToolFeedback reads it once a cycle, before paint.
  toolFeedbackDeclared: undefined
  # the EPHEMERAL that shows it (ToolFeedbackWdgt), the declaration's surface's front child, or undefined while
  # none shows: made and placed by reconcileToolFeedback alone, and destroyed there, or with its surface
  toolFeedbackWdgt: undefined

  # --- the tooltip ---------------------------------------------------------------------------------
  # THE TIP THE POINTER'S REST HAS EARNED, as the hand declares it: {host, contents} -- `host` the widget rested
  # on, `contents` its toolTipMessage as read then -- or undefined for none. The hand writes it at every dispatch
  # of the pointer's position, so at least once a cycle (ActivePointerWdgt._declareToolTip, the one seat of when
  # a tip shows), and clears it at a press and at a release (spendToolTipStay); reconcileToolTip reads it once a
  # cycle, before paint.
  toolTipDeclared: undefined
  # the EPHEMERAL that shows it (a ToolTipWdgt, my child), or undefined while none shows: made, placed and
  # destroyed by reconcileToolTip alone. The one tip there is.
  toolTipWdgt: undefined

  # --- editor-focus selection (§5.D D-3/D21; selection-overlay-unification arc) --------------------
  # The widget generically SELECTED for editing this cycle, or undefined. PULL model: recomputed each cycle from
  # editorFocusWdgt + the edit-mode predicate + where the caret is (_updateEditorSelectionOverlay), so it can't drift. The
  # selection is drawn as a per-widget PAINT-TIME overlay (Widget._drawSelectionOverlay) on top of the
  # selected widget's own content, NOT a separate world-attached widget -- so it rides that widget's own
  # z-order + back-buffer for free. This is a once-per-cycle cache; the per-widget paint reads it via the
  # O(1) _isEditorSelected identity check (never the tree-walking _widgetBeingEdited).
  _editorSelectedWidget: undefined
  # The HOST that paints the selected widget's ring, or undefined (_editorSelectionRingHostOf): the
  # nearest ancestor of the selected widget that answers the host question, when it answers that it
  # hosts that ring (hostsSelectionRingOf -- a window keeping a page gutter, whose page the selected
  # widget fills: FrameWdgt; a viewport, whose plane the selected widget is: ViewportWdgt), else the
  # host the selected widget names itself (hostOfMySelectionRing -- a kept mark names the panel it
  # stands on, a page, the desktop, a folder's panel or a viewport's plane: MarkWdgt, PanelWdgt). That
  # host paints the ring outside the selected widget's box -- in the window's gutter, in the viewport's
  # margin or at the viewport's box, round the mark at its place among the panel's children -- and the
  # selected widget paints none of its own. Derived in the same once-per-cycle pass and cached beside
  # the selection (_updateEditorSelectionOverlay), because it can change while the selection does not:
  # the page can stop or start filling, the gutter can open or close. Read through
  # editorSelectionRingHost.
  _editorSelectionRingHost: undefined
  # ... and the box of the ring that host paints (hostedSelectionRingBox, told the selected widget), or
  # undefined with no such host: kept beside the host by the same pass so a ring that MOVES while the
  # selection and its host stay put (a band floated out of the window, docked into it or collapsed,
  # changing the page's box inside an unchanged window; a mark moved, resized or re-cut on its panel) is
  # still a change, and the host is told of it.
  _editorSelectionRingBox: undefined
  # The SELECTED ICON this cycle -- the desktop icon (a WidgetHolderWithCaptionWdgt of any class: an
  # app launcher, a shortcut, a folder, the bin) the selection names, on my desktop or in a folder or
  # a document -- or undefined. An icon wears its OWN selected look (its tile's border, its plate,
  # its caption's ink: DesktopIconAppearance, WidgetHolderWithCaptionWdgt.inkForChildText), never
  # the ring, so it is cached apart from the selected widget, by the same once-per-cycle pass
  # (_updateEditorSelectionOverlay) and read through the O(1) isSelectedIcon as the icon paints.
  _selectedIcon: undefined

  # --- focus (focus-and-selection plan, D1/D2) -------------------------------------------------------
  # The FOCUSED FRAME this cycle -- the window the user works IN -- or undefined. Derived, never set by
  # an event: recomputed each cycle from my children's z-order (and what the hand carries) by
  # _updateFocusedFrameNoSettle, so no reordering path can leave it stale. A once-per-cycle cache, read
  # through the O(1) isFocusedFrame (a frame's look asks it: FrameWdgt._frameLook); the walk itself is
  # _deriveFocusedFrame, run once by the station.
  _focusedFrame: undefined

  steppingWdgts: undefined

  # widgets that entered a fractional-consuming holder (me, or a StretchablePanelWdgt) this
  # turn and whose proportional bookkeeping the drain station derives once their builder is
  # done placing them -- the __add seed (stretch-fractional auto-bookkeeping arc). Cleared
  # in the world teardown like every other world-level ephemeral collection.
  pendingFractionalBookkeepingSeeds: undefined

  # widgets whose fractional bookkeeping must be RE-derived because an external gesture just
  # changed their geometry (a resize/move HandleWdgt release -- the F6 re-record family,
  # deferred because the handle's writes are deferred-settle). Drained AFTER the geometry
  # flush, so the re-record reads the settled fixed point. Cleared in the world teardown.
  pendingFractionalReRecords: undefined

  #: lifecycle

  # Does the world step this member of its stepping set now? A widget steps while it is on the world or on
  # the hand (TreeNode.isOrphan): off them -- taken off its holder, closed into the bin or onto the shelf, a
  # copy or a loaded widget not placed yet -- it keeps its membership and waits, and steps again once it is
  # back, so a step may read its parent and where it stands. A member whose step threw waits for code to
  # change (_giveBannedWidgetsAnotherChance). A member that is no widget (a dataflow time source) has no tree
  # and always steps. The stepping station asks it of every member, and so do the two "still moving?"
  # queries below: what the world does not step cannot finish moving, so nothing waits for it.
  _stepsMember: (member) ->
    !member.isOrphan?() and !@widgetsGivingErrorWhileStepping.includes member

  # Is a viewport's post-release MOMENTUM glide still running (ViewportWdgt's drag-to-scroll step decaying
  # its last delta by friction each frame)? It is frame-cadence driven, so the macro pump holds
  # "waitNoInputsOngoing" and screenshots until it settles — the same idea as waiting for font atlases
  # before a capture. Asked of the stepping set rather than kept in a set of its own, as a knob's slide is
  # below, so there is no second registry for a gesture's end, a destroy or a teardown to forget; and only
  # of the members the world steps (_stepsMember): one put away mid-glide holds nothing until it is back.
  anyScrollMomentumOngoing: ->
    gliding = false
    @steppingWdgts.forEach (eachSteppingWidget) =>
      gliding = true if @_stepsMember(eachSteppingWidget) and eachSteppingWidget.isScrollGliding?()
    gliding

  # Is an edit-mode toggle's knob still on its way (EditIconButtonWdgt)? A slide is cycle-clock driven,
  # so the macro pump holds until it has landed, as it does for a scroll glide. Asked of the stepping
  # set rather than kept in a set of its own, so there is no second registry for a teardown to forget;
  # and only of the members the world steps (_stepsMember): one put away mid-slide holds nothing until
  # it is back.
  anyKnobSlideOngoing: ->
    sliding = false
    @steppingWdgts.forEach (eachSteppingWidget) =>
      sliding = true if @_stepsMember(eachSteppingWidget) and eachSteppingWidget.isKnobSliding?()
    sliding

  binWdgt: undefined
  shelfWdgt: undefined

  # The flat margin every damage rect is grown by (AA fringe + slack). Shadows are NOT
  # covered by this margin: a shadow is covered EXACTLY, whatever its size or direction, by the
  # pre-map shadow extension in the widget's own plane — Widget.drawnAreaAround at the record
  # site (source side) and at the flesh-out destination lanes.
  damageRectMargin: 6

  inputEventsQueue: undefined

  widgetsReferencingOtherWidgets: undefined
  incrementalGcSessionId: 0

  # The window of each app that opens ONE window (WindowedApp.opensOneWindow), keyed by the app's
  # class name -- the name AppCatalog keys it by. The ONE place the world keeps them: the launch
  # that brings a window back, the storage sort (a closed one stays reachable, so it is shelved, not
  # binned), the liveness roots, a snapshot and the teardown all walk this Map rather than a list of
  # names, so no app can be missing from any of them. A window may be orphaned-but-revivable.
  appWindows: undefined

  # the desktop lays down icons vertically
  laysIconsHorizontallyInGrid: false
  iconsLayingInGridWrapCount: 5

  errorsWhileRepainting: undefined
  # each distinct report of a paint throw this world has written to the console -> how many times it
  # was thrown (notePaintError writes each one once); made at the first paint throw
  paintErrorReportsWritten: undefined
  paintingWidget: undefined
  widgetsGivingErrorWhileRepainting: undefined
  # widgets whose step threw: the stepping loop passes them by (_stepsMember) until code changes give them another
  # chance (_giveBannedWidgetsAnotherChance), as the paint offenders above stay hidden until then. They stay members of
  # steppingWdgts: membership is theirs (a saved world keeps it), the ban is mine.
  widgetsGivingErrorWhileStepping: undefined

  # errors thrown by a _reLayout() DURING the recalculateLayouts flush. We can't build the
  # error console there: createErrorConsole uses the public, self-flushing geometry setters,
  # which would re-enter recalculateLayouts and throw. So we stash them here and show them in
  # the world next cycle, outside the flush (the console line is written at the catch) --
  # exactly like errorsWhileRepainting. (task #18)
  layoutErrorsToReport: undefined

  # this one is so we can left/center/right align in
  # a document editor the last widget that the user "touched"
  # Read as a field by anyone; WRITTEN only through _setEditorFocusNoSettle, the one write, which
  # announces every change to whatever mirrors the edited text (a text toolbar's tools) and never
  # names a top-level window (a window on the desktop is focused, never selected).
  # TODO this could be extended so we keep a "list" of
  # "selected" widgets (e.g. if the user ctrl-clicks on a widget
  # then it highlights in some manner and ends up in this list)
  # and then operations can be performed on the whole list
  # of widgets.
  editorFocusWdgt: undefined

  # WHERE THE EDITOR FOCUS STOOD at the last look of the station that announces where it stands
  # (_keepEditingOnScreenNoSettle): the focus with every widget above it, whether the editing
  # tools could act on it (editableEditorFocus), and what the subject of an undo answered to
  # canUndo and canRedo, as "<canUndo> <canRedo>" ("false false" with no subject: undoSubject).
  # Kept only to tell when any of them moves.
  _focusChainSeen: undefined
  _focusEditableSeen: false
  _undoAnswersSeen: "false false"
  # THE COUNT OF STEPS STAMPED (stampForAStep), none yet
  _stepsStamped: 0

  # the world's input and text-editing state, all established in the constructor.
  #   @hand — the ONE ActivePointerWdgt: the pointer, and the carrier of whatever is being dragged.
  #   @caret — the single live CaretWdgt, or undefined when nothing is being edited.
  #   @lastEditedText — the widget the caret was last in, kept after the caret goes so an editor
  #     can still act on "the text the user last touched" (see @editorFocusWdgt above).
  #   @temporaryHandlesAndLayoutAdjusters — the ephemeral handles/adjusters overlaid on a widget.
  hand: undefined
  caret: undefined
  lastEditedText: undefined
  temporaryHandlesAndLayoutAdjusters: undefined

  wallpaper: undefined

  untitledNamingService: undefined
  widgetFactory: undefined

  # THE PEOPLE AT THIS WORLD and the one who is acting (User): the modal state a person carries
  # from one widget to the next -- today, the drawing tool in their hand. A list because the
  # concept is per-person; ONE member, because attributing input to more than one is out of scope.
  users: undefined
  user: undefined

  # world.parts — the runtime loader for lazily-loadable PARTS of the system
  # (buildSystem/parts.json), and world.dataflow / world.storageSorter / world.sourceEditsRegistry,
  # the three other shipped product collaborators. All four are constructed unguarded.
  parts: undefined
  dataflow: undefined
  storageSorter: undefined
  sourceEditsRegistry: undefined

  # the pinout debug overlay, a dev-only collaborator: present only when its class ships, so
  # every caller soaks (@pinouts?.…) and it is legitimately undefined in a production build.
  pinouts: undefined

  isIndexPage: undefined
  # dev mode: the in-world editing/inspection affordances. Toggled from the world menu.
  isDevMode: undefined

  healingRectanglesPhase: false

  # a DISSOLVED world is one that resetWorld has already replaced: its tree, hand and listeners are
  # gone, another WorldWdgt owns the page, and nothing will ever pump this one again. The flag is
  # what lets the corpse recognise itself at the two seams where it could still act — the damage
  # funnels below (_changed / _fullChanged) and the cycle it was dissolved in the middle of
  # (doOneCycle). Set LAST by _dissolveWorldNoSettle, never cleared: nothing revives a world.
  _dissolved: false

  # damage-suppression nesting depth (Widget._repaintAsOneUnit): while > 0,
  # _changed/_fullChanged marks are dropped — the unit's owner issues the one
  # covering mark at close. Transient (never serialized, like the trackChanges
  # stack it replaced); the teardown re-zeroes it, and _repaintDamagedRects self-heals
  # + reports DAMAGE_SUPPRESSION_UNBALANCED (a headless fail-gate token) if it
  # is ever nonzero at flush.
  _damageSuppressionDepth: 0

  # count of _changed/_fullChanged attempts dropped under the depth above.
  # MONOTONIC, never reset — only deltas are read: _repaintAsOneUnit snapshots
  # it at open and skips its closing cover when it did not advance (a provably
  # vacuous unit). Transient like the depth (never serialized); exempted by
  # name in the tests' world-state fingerprint audit.
  _suppressedMarkAttempts: 0

  widgetsWithMaybeChangedPaintBounds: undefined
  widgetsWithMaybeChangedFullPaintBounds: undefined
  widgetsThatMaybeChangedLayout: undefined
  # (ordered down-walk Stage B1) the nodes currently flagged hasDirtyDescendant, recorded by
  # Widget.__flagHasDirtyDescendantUpwards as it sets each flag, so the flush that drains
  # widgetsThatMaybeChangedLayout can clear exactly the flagged set (recalculateLayouts' finally).
  # The two lists share one lifecycle: dirt appears -> both grow; drain completes -> both empty.
  _widgetsFlaggedHasDirtyDescendant: undefined
  # (ordered down-walk Stage B2) re-lays performed by the current flush's down-walk; reset at each
  # _recalculateLayoutsBody entry. Feeds the RECALC_NONCONVERGENCE never-fire assert and the
  # zero-progress stuck-detection (DOWNWALK_UNREACHABLE_CHAINTOP).
  _downWalkRelaidCount: 0

  # THE COMPOSITES AN ARRANGE SIZED AS LEAVES, still waiting for their own layout: widget -> the
  # serial of the resize that noted it (__noteCompositeResizedByAnArrange). It exists only while a
  # flush runs -- recalculateLayouts creates it and drops it -- so at rest the field is undefined and a
  # note made outside a flush is ignored. See __reLayoutOneSettleNode for who reads it.
  _compositesResizedByAnArrange: undefined
  _arrangeResizeSerial: 0

  # self-settling public geometry methods (prototype 2026-06-19): re-entrancy guards.
  # _inLayoutMutation is set while a public geometry setter is running its
  # core+flush; _recalculatingLayouts is set while recalculateLayouts runs. Both
  # exist to THROW on re-entry, so a public setter calling another (or a layout
  # pass calling a public setter) -- which would flush more than once per logical
  # mutation -- is found and removed rather than silently tolerated.
  _inLayoutMutation: false
  _recalculatingLayouts: false

  # THE WORK AREA WHAT STANDS ON ME WAS LAST LAID OUT BY (workArea): undefined until a reflow has run, which reads
  # as my bounds -- no band. My arrange and a child's leaving compare it with the work area as my bands now leave
  # it, and where the two differ the desktop is laid out again (_reLayoutDesktop, which also moves my icons by the
  # shift of its corner). Derived state, in no file: a loaded desktop's children stand as its bands placed them,
  # so the load states it from the bands it has just attached (_attachSnapshotChildrenNoSettle).
  _workAreaLaidOut: undefined

  macroToolkit: undefined

  #: initialization

  constructor: (
      @worldCanvas,
      @automaticallyAdjustToFillEntireBrowserAlsoOnResize = true
      ) ->

    # The WorldWdgt is the very first widget to
    # be created.

    # world at the moment is a global variable, there is only one
    # world and this variable needs to be initialised as soon as possible, which
    # is right here. This is because there is code in this constructor that
    # will reference that global world variable, so it needs to be set
    # very early
    window.world = @

    # The world's mutable containers are per-instance and must exist before super():
    # the ancestor constructors and the sizing/extent calls below already mark damage
    # and layout dirtiness into them, and a class-body initializer would be a
    # prototype-level object shared by every world ever constructed on the page.
    @wdgtsDetectingClickOutsideMeOrAnyOfMeChildren = new Set
    @hierarchyOfClickedWdgts = new Set
    @hierarchyOfClickedMenus = new Set
    @popUpsMarkedForClosure = new Set
    @freshlyCreatedPopUps = new Set
    @openPopUps = new Set
    @widgetsToBeHighlighted = new Map
    @_highlightRecordsByPainter = new Map
    @steppingWdgts = new Set
    @pendingFractionalBookkeepingSeeds = new Set
    @pendingFractionalReRecords = new Set
    @widgetsReferencingOtherWidgets = new Set
    @appWindows = new Map
    @errorsWhileRepainting = []
    @widgetsGivingErrorWhileRepainting = []
    @widgetsGivingErrorWhileStepping = []
    @layoutErrorsToReport = []
    @widgetsWithMaybeChangedPaintBounds = []
    @widgetsWithMaybeChangedFullPaintBounds = []
    @widgetsThatMaybeChangedLayout = []
    @_widgetsFlaggedHasDirtyDescendant = []

    if window.location.href.includes "worldWithSystemTestHarness"
      @isIndexPage = false
    else
      @isIndexPage = true

    WorldWdgt.preferencesAndSettings = new PreferencesAndSettings
    WorldWdgt.theme = new Theme

    super()
    # the desktop's wallpaper (available patterns + current choice + picker menu),
    # constructed before @appearance, which paints the desktop reading from it.
    @wallpaper = new Wallpaper
    @appearance = new DesktopAppearance @

    @color = WorldWdgt.theme.worldFill

    @alpha = 1

    # additional properties:
    @isDevMode = false
    @hand = new ActivePointerWdgt
    @lastEditedText = undefined
    @caret = undefined
    @temporaryHandlesAndLayoutAdjusters = new Set

    # Every page fills the browser except the test harness's, which sizes the canvas to the
    # SystemTest screen through a member the harness part installs (WorldTestSupport). That page
    # never ships without the part (lib/profile.js), so the guard names the dependency; it is not
    # a fallback.
    if @automaticallyAdjustToFillEntireBrowserAlsoOnResize and @isIndexPage
      @stretchWorldToFillEntirePage()
    else if WorldTestSupport?
      @_sizeCanvasToTestScreenResolution()

    # @worldCanvas.width and height here are in physical pixels
    # so we want to bring them back to logical pixels
    @setBounds new Rectangle 0, 0, @worldCanvas.width / ceilPixelRatio, @worldCanvas.height / ceilPixelRatio

    @browserInput = new BrowserInputBridge @
    @browserInput.initEventListeners()
    if Automator?
      # the page's ONE automator (Automator.current) -- a reconstructed world re-aims at it, never replaces it
      @automator = Automator.current ?= new Automator
    if MacroToolkit?
      @macroToolkit = new MacroToolkit
    @untitledNamingService = new UntitledNamingService
    # world.users / world.user — the person at the machine and what they are holding (User). A
    # shipped product collaborator, constructed unguarded, before anything a person can act with:
    # a palette subscribes to the acting user as it is built.
    @users = [new User]
    @user = @users[0]
    # the per-world log of in-world source edits (instance + class scope), embedded in and
    # replayed from a whole-world snapshot. A product collaborator (ships in production).
    @sourceEditsRegistry = new SourceEditsRegistry
    # WidgetFactory is dev/demo scaffolding (homepage-excluded), so guard like
    # the other test/dev collaborators above -- in a production build the class is
    # stripped and the demo menus that use it are stripped too.
    if WidgetFactory?
      @widgetFactory = new WidgetFactory
    # the pinout debug overlay (floating labels naming the widget they point at), same
    # dev-only collaborator shape as @widgetFactory above -- every caller soaks.
    if PinoutsOverlay?
      @pinouts = new PinoutsOverlay

    # world.parts — the runtime loader for lazily-loadable PARTS of the system
    # (buildSystem/parts.json). A shipped product collaborator, constructed unguarded: every
    # artifact has a partition, even one whose every part is eager.
    @parts = new PartsRegistry

    # world.dataflow — the ONE calculation/dataflow engine (spec docs/specs/dataflow-engine-spec.md).
    # A shipped product collaborator (like @sourceEditsRegistry above), so it is constructed
    # UNGUARDED, unlike the dev-only @widgetFactory. It drains once per cycle in doOneCycle,
    # between value-settling (its own) and geometry-settling (recalculateLayouts).
    @dataflow = new DataflowEngine

    # world.storageSorter — the eager bin/shelf sorter (StorageSorter): keeps the
    # standing storage invariant (shelf = reachable, bin = lost) by draining a
    # marked pending sort once per cycle in doOneCycle, right after dataflow.
    # A shipped product collaborator, constructed unguarded like @dataflow.
    @storageSorter = new StorageSorter

    # The DOM <canvas id="world"> (@worldCanvas) stays the event target. Under the
    # SWCanvas backend all rendering goes to a separate software render canvas
    # (@worldRenderCanvas), whose pixels are blitted onto the DOM canvas once per
    # painted frame (see _repaintDamagedRects / blitRenderCanvasToDOM). When the flag is
    # off, the render canvas IS the DOM canvas and there is no blit, so behaviour
    # is identical to before.
    if window.FIZZYGUM_USE_SWCANVAS and window.SWCanvas?
      @worldRenderCanvas = HTMLCanvasElement.createOfPhysicalDimensions new Point @worldCanvas.width, @worldCanvas.height
      @domBlitContext = @worldCanvas.getContext "2d"
    else
      @worldRenderCanvas = @worldCanvas
      @domBlitContext = undefined
    @worldCanvasContext = @worldRenderCanvas.getContext "2d"
    @worldCanvasContext.textPixelDensity = ceilPixelRatio if @worldCanvasContext.textPixelDensity?

    @canvasForTextMeasurements = HTMLCanvasElement.createOfPhysicalDimensions()
    @canvasContextForTextMeasurements = @canvasForTextMeasurements.getContext "2d"
    @canvasContextForTextMeasurements.useLogicalPixelsUntilRestore()
    @canvasContextForTextMeasurements.textAlign = "left"
    @canvasContextForTextMeasurements.textBaseline = "bottom"

    # when using an inspector it's not uncommon to render
    # 400 labels just for the properties, so trying to size
    # the cache accordingly...
    @cacheForTextMeasurements = new LRUCache 1000
    @cacheForTextParagraphSplits = new LRUCache 300
    @cacheForParagraphsWordsSplits = new LRUCache 300
    @cacheForParagraphsWrappingData = new LRUCache 300
    @cacheForTextWrappingData = new LRUCache 300
    @cacheForImmutableBackBuffers = new LRUCache 1000
    @cacheForTextBreakingIntoLinesTopLevel = new LRUCache 10

    @inputEventsQueue = new InputEventsQueue

    # the resize policy this world was built with, recorded so a reconstruction can be built with
    # the same one -- see the _bootAutoAdjustToFillEntireBrowserAlsoOnResize declaration above
    @_bootAutoAdjustToFillEntireBrowserAlsoOnResize = @automaticallyAdjustToFillEntireBrowserAlsoOnResize

    @_changed()

  #: geometry

  # Memoised absolute position of the world canvas within the document.
  # Reading offsetLeft/offsetTop/offsetParent forces a synchronous style+layout
  # reflow whenever the DOM is dirty; the SystemTests control panel writes to the
  # DOM on every logged message, so recomputing this per synthesised input event
  # was ~5.8% of suite CPU (a forced reflow each time). The world canvas is
  # absolutely positioned and only moves on a resize / explicit reposition — and
  # appending control-panel messages (not an ancestor of the canvas) never moves
  # it — so we cache the value and invalidate it only where the canvas geometry
  # actually changes (see _invalidateCanvasPositionCache callers). Fizzygum's world
  # canvas fills a fixed viewport, so page scroll is not a factor; add scroll
  # invalidation here if the canvas is ever embedded in a scrollable container.
  _cachedCanvasPosition: undefined

  _invalidateCanvasPositionCache: ->
    @_cachedCanvasPosition = undefined

  # answer the absolute coordinates of the world canvas within the document
  getCanvasPosition: ->
    unless @_cachedCanvasPosition?
      if !@worldCanvas?
        # not cached: recompute once worldCanvas exists
        return {x: 0, y: 0}
      x = @worldCanvas.offsetLeft
      y = @worldCanvas.offsetTop
      offsetParent = @worldCanvas.offsetParent
      while offsetParent?
        x += offsetParent.offsetLeft
        y += offsetParent.offsetTop
        if offsetParent isnt document.body and offsetParent isnt document.documentElement
          x -= offsetParent.scrollLeft
          y -= offsetParent.scrollTop
        offsetParent = offsetParent.offsetParent
      @_cachedCanvasPosition = {x: x, y: y}
    # always hand back a fresh object — callers (e.g. stretchWorldToFillEntirePage)
    # mutate the returned position, which must never corrupt the cache
    {x: @_cachedCanvasPosition.x, y: @_cachedCanvasPosition.y}

  #: printing

  colloquialName: ->
    "Desktop"

  #: evaluating code

  # What code typed in a text on me runs against when no tool around it names something else
  # (TextWdgt._codeReceiver, whose climb ends at me): I am the workspace's receiver, as a script
  # window's "Try it" is.
  codeReceiver: ->
    @

  #: error handling

  createErrorConsole: ->
    errorsLogViewerWdgt = new ErrorsLogViewerWdgt()
    wm = new FrameWdgt errorsLogViewerWdgt
    wm.setExtent new Point 460, 400
    @add wm


    @errorConsole = wm
    @errorConsole.setBounds (new Point 190,10), new Point 550,415
    @errorConsole.hide()

  #: initialization

  # Remove the loading spinner and the fake desktop the page paints while the world is still being
  # built. Both elements belong to the LOADING PAGE, not to any world — which is why this is boot's
  # business (startWorld calls it) and NOT part of finishWorldSetup: a reconstructed world arrives
  # long after they are gone, and there is nothing for it to hide.
  # IDEMPOTENT: both lookups are soaked, so a second call finds nothing to remove rather than a
  # missing element to dereference.
  removeSpinnerAndFakeDesktop: ->
    spinner = document.getElementById 'spinner'
    spinner?.parentNode?.removeChild spinner
    splashScreenFakeDesktop = document.getElementById 'splashScreenFakeDesktop'
    splashScreenFakeDesktop?.parentNode?.removeChild splashScreenFakeDesktop

  #: colour roles

  # The desktop draws no border of its own (not the generic panel's): my DesktopAppearance asks this
  # while I hold no stroke colour, as every panel's does. My fill is my own colour, the desktop's,
  # which the user can set.
  _surfaceStroke: ->
    undefined

  #: initialization

  createDesktop: ->
    # the desktop's own furnishing -- its backdrop colour (the theme's desktopFill). Its wallpaper
    # is the Wallpaper's own default, plain: the bare desk. Every other chrome DIMENSION and COLOUR
    # is read from the theme where it is used, so what a page renders does not depend on whether
    # this method ran.
    @setColor WorldWdgt.theme.desktopFill

    acm = new AnalogClockWdgt
    acm._applyExtent new Point WorldWdgt.theme.desktopClockSize, WorldWdgt.theme.desktopClockSize
    # the creator ARMS the clock's corner knob (top-right); the corner pass places it, so
    # no hand-computed position here. Corner-anchored until the user grabs it -- the grab
    # disarms the slot and the membership rule takes over (proportional tracking).
    @add acm, layoutSpec: acm.cornerSpec

    # ⚠⚠ EVERY DESKTOP ICON IS BUILT WITHOUT ITS APP. An icon needs its ART -- all of it core, below
    # -- and the app's class NAME; the launcher resolves that name to a part when it is CLICKED
    # (AppLauncherWdgt holds the name and nothing of the app). So the Makers' eight app classes sit
    # in the lazy 'authoring' part they already build from, Sheets Maker's SpreadsheetApp in lazy
    # 'spreadsheet' beside the grid it opens, the last opener's FridgeMagnetsApp in lazy
    # 'fizzytiles', and a session that never opens a Maker never downloads or compiles one.
    # ⇒ what forces an app to be eager is BOOT-TIME REACHABILITY, and an icon is not its app: reading
    # a name at boot is not reaching the class. (Before this, an eager sliver part existed for each
    # lazy app precisely because createDesktop constructed the app to ask it for its title and icon.)
    # ⚠ The guard is canEverProvideClass, NOT `if SimpleDocumentApp?`: for a lazy class an existence
    # test reads "not fetched yet" and would silently drop the icon for ever. This asks the other
    # question -- can this artifact EVER produce it -- so `lean`, which ships neither part, draws
    # none of these rather than icons whose click could only reject.
    # ⚠ ORDER IS THE LAYOUT: createDesktop places icons in call order down a column (wrapping after
    # 5), so this sequence, and the bin's position inside it, is what the user sees.
    # ⚠ A NAME IS ALL THIS NEEDS. The caption and the art come from AppCatalog, which is the one
    # place either is written down; naming them again here is how one of the two loses a field --
    # tooltips. The app class itself is NOT touched — that is what keeps every app lazy.
    addOpener = (appClassName) ->
      AppLauncherWdgt.addToDesktop appClassName
    addOpener "HowToSaveMessageApp"
    menusHelper.binIconAndText()
    addOpener "SimpleDocumentApp"
    addOpener "SpreadsheetApp"
    addOpener "FizzyPaintApp"
    addOpener "SimpleSlideApp"
    addOpener "DashboardsApp"
    addOpener "PatchProgrammingApp"
    addOpener "GenericPanelApp"
    addOpener "ToolbarsApp"
    addOpener "FridgeMagnetsApp"
    # The Examples folder is created EMPTY and fills itself the first time it is opened: its five
    # openers, and the C-F art only they draw, are LAZY parts. See ExamplesFolderWindowWdgt for
    # the three tiers (boot / open / click) and why a folder — unlike the desktop icons above —
    # can defer its contents at all.
    @makeFolder "Examples", new ExamplesFolderWindowWdgt


  #: pop ups

  mostRecentlyCreatedPopUp: ->
    mostRecentPopUp = undefined
    mostRecentPopUpID = -1

    # Membership is doublechecked against the TREE here, and pruned lazily. The close
    # and destroy CORES drop a pop-up from @openPopUps as it dies, so a dying pop-up
    # announces itself; what nothing announces is a pop-up that merely LEAVES the tree
    # (isOrphan = my root is neither the world nor the hand). Pruning on this query --
    # which the pointer asks on a click, not the cycle -- keeps the set honest without
    # a per-cycle walk over it.
    @openPopUps.forEach (eachPopUp) =>
      if eachPopUp.isOrphan()
        @openPopUps.delete eachPopUp
      else if eachPopUp.instanceNumericID >= mostRecentPopUpID
        mostRecentPopUp = eachPopUp

    return mostRecentPopUp

  # used to close temporary menus. Every caller is a top-level gesture -- the "Pin" menu row, the
  # title-strip tap, the hand's own click-outside sweep -- so each marked popup closes via the
  # self-settling close(), one settle per popup. Only TRANSIENT pop-ups ever enter the marked set
  # (propagateKillPopUps gates on the lifetime), so each drained close lands on
  # FrameWdgt._closeNoSettle's destroy branch.
  closePopUpsMarkedForClosure: ->
    @popUpsMarkedForClosure.forEach (eachWidget) =>
      eachWidget.close()
    @popUpsMarkedForClosure.clear()
  
  #: drawing

  # My own paint, then the highlights I am the painter of: only the one on me, as a chooser's "Desktop" row
  # declares it (_deriveHighlightRecords). It lies on the bare desktop, under every window and menu, as a
  # window's highlights lie under the windows in front of it (the owner's ruling D5,
  # docs/archive/highlights-paint-time-records-plan.md): painted with my fill, before my children, never in
  # the shadow pass. Where an opaque window covers the damage my own paint is skipped
  # (_paintedFromFrontmostCoverer), and so is the wash, which that window covers too. A picture of me for my marks
  # (paintingAPictureForMarksOf) holds none of them.
  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
    super
    @_paintMyHighlights aContext, clippingRectangle if !appliedShadow? and !@paintingAPictureForMarksOf?

  # Over my whole subtree, only the selection ring: my highlights are painted with my own fill, under my
  # children (paintIntoAreaOrBlitFromBackBuffer above), never over them. None in a picture of a surface for its
  # marks (paintingAPictureForMarksOf).
  _paintOverlaysOverMySubtree: (aContext, clippingRectangle, appliedShadow) ->
    return if appliedShadow? or @paintingAPictureForMarksOf?
    @_paintEditorSelectionOverlayIfSelected aContext, clippingRectangle

  # fullPaintIntoAreaOrBlitFromBackBuffer results into actual painting of pieces of
  # widgets done
  # by the paintIntoAreaOrBlitFromBackBuffer function.
  # The paintIntoAreaOrBlitFromBackBuffer function is defined in Widget.
  fullPaintIntoAreaOrBlitFromBackBuffer: (aContext, aRect) ->
    # invokes the Widget's fullPaintIntoAreaOrBlitFromBackBuffer, which has only three implementations:
    #  * the default one by Widget which just invokes the paintIntoAreaOrBlitFromBackBuffer of all children
    #  * the interesting one in ClippingWdgt which a) narrows the damage
    #    rectangle (intersecting it with its border
    #    since a ClippingWdgt clips at its border) and b) stops recursion on all
    #    the children that are outside such intersection.
    #  * this implementation which just takes into account that the hand
    #    (which could contain a Widget being floatDragged)
    #    is painted on top of everything.
    #
    # Occlusion culling (docs/plans/occlusion-culling-plan.md P2): if some top-level opaque widget fully
    # covers this damage rect, paint STARTING FROM it (skipping the desktop fill + every child behind
    # it, within this rect) instead of the full back-to-front super() pass. _paintedFromFrontmostCoverer
    # returns true iff it did that painting; otherwise we fall back to the normal super() path.
    # No widget answers for a paint that throws until its own full paint runs and takes the blame
    # (Widget.fullPaintIntoAreaOrBlitFromBackBuffer): a blame an earlier paint's throw left must not answer
    # for this one.
    @paintingWidget = undefined

    # Occlusion culling, the CARRIED coverer (docs/architecture/occlusion-culling.md §2d): what the hand
    # carries is painted after everything else, so where its opaque covered rect lies, the desktop and
    # every child under it are pure overdraw. That part of the rect is painted with the hand alone; the
    # rest of it -- the strips round it, up to four -- the full way.
    coveredByWhatTheHandCarries = @_partCoveredByWhatTheHandCarries aContext, aRect
    if coveredByWhatTheHandCarries?
      # the world's own paint-record bookkeeping, kept as _paintedFromFrontmostCoverer keeps it
      @_recordDrawnAreaForNextDamageRects()
      rectsPaintedInFull = aRect.areasOutside coveredByWhatTheHandCarries
    else
      rectsPaintedInFull = [aRect]

    for eachRect in rectsPaintedInFull
      if !@_paintedFromFrontmostCoverer aContext, eachRect
        super aContext, eachRect

      # the mouse cursor is always drawn on top of everything
      # and it's not attached to the WorldWdgt; a picture of me for my marks holds neither it nor what it
      # carries (paintingAPictureForMarksOf)
      @hand.fullPaintIntoAreaOrBlitFromBackBuffer aContext, eachRect  unless @paintingAPictureForMarksOf?

    if coveredByWhatTheHandCarries?
      @hand.fullPaintIntoAreaOrBlitFromBackBuffer aContext, coveredByWhatTheHandCarries
    return

  # The part of aRect a widget the hand carries covers with an opaque fill, or undefined: the carried
  # coverer of the full paint above. Asked with the same predicate the frontmost-coverer scan below asks
  # (opaqueCoveredRect), of a carried widget that will in fact paint there, and under the same two gates:
  # the live screen only, and only while WorldWdgt.occlusionCullingEnabled. A carried widget hangs from
  # the hand, which clips nothing, so no ancestor clip can cut its fill.
  _partCoveredByWhatTheHandCarries: (aContext, aRect) ->
    return undefined if !WorldWdgt.occlusionCullingEnabled
    return undefined if aContext != @worldCanvasContext
    for eachCarried in @hand.children
      coveredRect = eachCarried.opaqueCoveredRect()
      continue if !coveredRect?
      coveredPart = aRect.intersect(@boundingBox()).intersect coveredRect
      continue if coveredPart.isEmpty() or eachCarried.preliminaryCheckNothingToDraw coveredPart, aContext
      return coveredPart
    undefined

  # Occlusion culling (docs/plans/occlusion-culling-plan.md P2, Avenue A -- a stateless per-rect pre-scan).
  # Reverse-scan world.children (the array is BACK-to-front, so reverse = front-to-back) for the
  # frontmost widget that provably paints a fully-opaque fill covering the WHOLE damage rect; if one
  # is found, paint only it and the widgets in front of it -- skipping the desktop self-paint and
  # every child behind the coverer (all pure overdraw in this rect). Returns true iff it painted (the
  # caller then skips super()); false = no coverer, caller paints the normal full-depth way.
  # CONSERVATIVE: opaqueCoveredRect and clippedThroughBounds both err to "not covered", so a wrong
  # answer here can only be a false NEGATIVE -> a redundant repaint, never a dropped pixel.
  _paintedFromFrontmostCoverer: (aContext, aRect) ->
    return false if !WorldWdgt.occlusionCullingEnabled
    # cull ONLY the live on-screen paint; scratch / back-buffer contexts (and their damage
    # bookkeeping) must be left exactly as they are
    return false if aContext != @worldCanvasContext
    damagedPart = aRect.intersect @boundingBox()          # identical to ClippingWdgt's narrowing of the damage rect to the desktop
    return false if damagedPart.isEmpty()
    testRect = damagedPart.expandBy 1                      # +1px margin: painting rounds on the logical grid (calculateKeyValues)
    covererIndex = undefined
    for i in [@children.length - 1 .. 0] by -1          # front-to-back
      child = @children[i]
      coveredRect = child.opaqueCoveredRect()
      if coveredRect? and coveredRect.containsRectangle(testRect) and
          child.clippedThroughBounds().containsRectangle damagedPart
        covererIndex = i
        break
    return false if !covererIndex?
    # A coverer owns every pixel of damagedPart. Preserve the world's OWN paint-record bookkeeping even
    # though its self-paint is bypassed -- the world can itself be a damagedWidget (e.g. wallpaper
    # change), see occlusion-culling-plan.md §1b(b).
    @_recordDrawnAreaForNextDamageRects()
    # paint the coverer and everything in front of it, narrowed to damagedPart, by my children's own loop
    # (PanelWdgt._paintMyChildrenFrom: the trajectory ClippingWdgt's paint takes, narrowed to the same rect,
    # a selected mark's ring I host painted at its place among them)
    @_paintMyChildrenFrom covererIndex, aContext, damagedPart
    # replicate ClippingWdgt's trailing panel-stroke pass (a no-op for the world unless a strokeColor is
    # ever set -- RectangularAppearance.paintStroke gates on @widget.strokeColor?)
    @paintStroke aContext, aRect
    return true

  #: geometry

  clippedThroughBounds: ->
    # always recompute -- the world is the clip terminal, so its clipped bounds ARE its boundingBox; trivial, no version cache.
    return @boundingBox()

  # terminal of every desktop widget's clipThrough recursion (via the firstParentClippingAtBounds -> world
  # fallback); recomputes trivially, does not participate in the version caches.
  clipThrough: ->
    return @boundingBox()

  # SLOW-oracle mirrors of the two overrides above (Tier J2): the world is the clip terminal, so its
  # clipped / clip-through bounds ARE its boundingBox -- exactly what the cached overrides return. These keep
  # the base SLOWclipThrough recursion terminating at the world, mirroring the cached recursion.
  SLOWclippedThroughBounds: ->
    return @boundingBox()

  SLOWclipThrough: ->
    return @boundingBox()

  #: damage

  _pushDamageRect: (damagedWidget, theRect, isSrc) ->
    if @duplicatedDamageRectsTracker[theRect.toString()]?
      @numberOfDuplicatedDamageRects++
    else
      if isSrc
        damagedWidget.srcDamageRectIndex = @damageRects.length
      else
        damagedWidget.dstDamageRectIndex = @damageRects.length
      @damageRects.push theRect
    @duplicatedDamageRectsTracker[theRect.toString()] = true

  # both lanes produced a rect for this widget (e.g. it moved in place): push ONE merged
  # rect when merging wastes little area — the dominant case in practice — else push both
  _mergeDamageRectsIfCloseOrPushBoth: (damagedWidget, sourceDamageRect, destinationDamageRect) ->
    mergedDamageRect = sourceDamageRect.merge destinationDamageRect
    mergedDamageRectArea = mergedDamageRect.area()
    sumArea = sourceDamageRect.area() + destinationDamageRect.area()
    if mergedDamageRectArea < sumArea + sumArea/10
      @_pushDamageRect damagedWidget, mergedDamageRect, true
    else
      @_pushDamageRect damagedWidget, sourceDamageRect, true
      @_pushDamageRect damagedWidget, destinationDamageRect, false


  _checkARectWithHierarchy: (aRect, damagedWidget, isSrc) ->
    damagedWidgetAncestor = damagedWidget

    while damagedWidgetAncestor.parent?
      damagedWidgetAncestor = damagedWidgetAncestor.parent
      if damagedWidgetAncestor.srcDamageRectIndex?
        if !@damageRects[damagedWidgetAncestor.srcDamageRectIndex]?
          console.error "INVARIANT_VIOLATED: an ancestor's srcDamageRectIndex names no damage rect"
        if @damageRects[damagedWidgetAncestor.srcDamageRectIndex].containsRectangle aRect
          if isSrc
            @damageRects[damagedWidget.srcDamageRectIndex] = undefined
            damagedWidget.srcDamageRectIndex = undefined
          else
            @damageRects[damagedWidget.dstDamageRectIndex] = undefined
            damagedWidget.dstDamageRectIndex = undefined
        else if aRect.containsRectangle @damageRects[damagedWidgetAncestor.srcDamageRectIndex]
          @damageRects[damagedWidgetAncestor.srcDamageRectIndex] = undefined
          damagedWidgetAncestor.srcDamageRectIndex = undefined

      if damagedWidgetAncestor.dstDamageRectIndex?
        if !@damageRects[damagedWidgetAncestor.dstDamageRectIndex]?
          console.error "INVARIANT_VIOLATED: an ancestor's dstDamageRectIndex names no damage rect"
        if @damageRects[damagedWidgetAncestor.dstDamageRectIndex].containsRectangle aRect
          if isSrc
            @damageRects[damagedWidget.srcDamageRectIndex] = undefined
            damagedWidget.srcDamageRectIndex = undefined
          else
            @damageRects[damagedWidget.dstDamageRectIndex] = undefined
            damagedWidget.dstDamageRectIndex = undefined
        else if aRect.containsRectangle @damageRects[damagedWidgetAncestor.dstDamageRectIndex]
          @damageRects[damagedWidgetAncestor.dstDamageRectIndex] = undefined
          damagedWidgetAncestor.dstDamageRectIndex = undefined


  # Each damaged widget's source (where it was) and destination (where it is) rects, each checked against its
  # ancestors' rects, saying which of the two it is: a rect an ancestor's already contains is dropped, and only
  # that one. The widgets whose paint bounds changed come first, then those whose full paint bounds did.
  _rectAlreadyIncludedInParentDamagedWidget: ->
    for damagedWidgets in [@widgetsWithMaybeChangedPaintBounds, @widgetsWithMaybeChangedFullPaintBounds]
      for damagedWidget in damagedWidgets
        if damagedWidget.srcDamageRectIndex?
          aRect = @damageRects[damagedWidget.srcDamageRectIndex]
          @_checkARectWithHierarchy aRect, damagedWidget, true
        if damagedWidget.dstDamageRectIndex?
          aRect = @damageRects[damagedWidget.dstDamageRectIndex]
          @_checkARectWithHierarchy aRect, damagedWidget, false

  _cleanupSrcAndDestRectsOfWidgets: ->
    for damagedWidget in @widgetsWithMaybeChangedPaintBounds
      damagedWidget.srcDamageRectIndex = undefined
      damagedWidget.dstDamageRectIndex = undefined
    for damagedWidget in @widgetsWithMaybeChangedFullPaintBounds
      damagedWidget.srcDamageRectIndex = undefined
      damagedWidget.dstDamageRectIndex = undefined

  # THE "SOURCE" DAMAGE RECT OF A LAST-PAINTED RECORD (one of a widget's two, each lane reading its own): where
  # the place that paint left shows on screen now, grown by the margin, or undefined for nowhere. A widget
  # painted on the world canvas recorded the screen rect itself. One painted into an island's buffer recorded
  # a place on that buffer (Widget._recordDrawnAreaForNextDamageRects): the island carries it to the screen as
  # it stands now, and the walk marks the place for rastering again in that buffer and in every buffer above.
  # That is right because what is on screen is the last painted frame: if the island's way to the screen has
  # not changed since, the map now is that frame's map; if it has, whatever changed it damaged the island's
  # whole old footprint, and the buffer is slot-sized, so no pixel of the place lies outside it. An island
  # that is not showing gets the marks and no screen rect: what hid it or took it off damaged its place.
  # The record is SHADOW-INCLUSIVE (extended by the shadow that painted), so the grow here is pure margin —
  # a shadow term would double-cover and hide a record-time regression.
  _sourceDamageRectOfRecord: (damagedWidget, record) ->
    return undefined if !record? or record.isEmpty()
    onScreen = record
    island = damagedWidget._islandBufferSourceIsland
    if island?
      onScreen = island.screenRectOfBufferRect record, true
      return undefined if island.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage() or onScreen.isEmpty()
    onScreen.expandBy(1).growBy @damageRectMargin


  _fleshOutDamage: ->
    for damagedWidget in @widgetsWithMaybeChangedPaintBounds
      # fresh per widget: a value carried over from a previous iteration would be
      # re-pushed attributed to THIS widget — spurious extra repaint area (any widget
      # lacking one of its own rects would consume its predecessor's)
      sourceDamageRect = undefined
      destinationDamageRect = undefined

      # let's see if this Widget that marked itself as damaged
      # was actually painted in the past frame.
      # If it was then we have to clean up the "before" area
      # even if the Widget is not visible anymore. The record is where that paint put it, on the
      # screen or on an island's buffer (_sourceDamageRectOfRecord).
      sourceDamageRect = @_sourceDamageRectOfRecord damagedWidget, damagedWidget.clippedBoundsWhenLastPainted

      # for the "destination" damage rectangle we can actually
      # check whether the Widget is still visible because we
      # can skip the destination rectangle in that case
      # (not the source one!)
      unless damagedWidget.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()
        # @clippedThroughBounds() should be smaller area
        # than bounds because it clips
        # the bounds based on the clipping widgets up the
        # hierarchy. What is about to be painted at the widget's place is that, its shadow and
        # whatever else is drawn there for it (drawnAreaAround: a selected kept mark's ring, which
        # can show where the mark itself is clipped away), so the area is asked before its emptiness.
        areaToBeChanged = damagedWidget.drawnAreaAround damagedWidget.clippedThroughBounds()

        if areaToBeChanged.isNotEmpty()
          # affine transforms (§4.5): map the current (virtual for island descendants)
          # rect to screen BEFORE spread/expand/margin-grow. Mapped BEFORE the merge/
          # dedupe below so those never see mixed planes. Identity → unchanged object.
          # depositBufferDamage=true deposits the NEW (destination) virtual footprint onto the island (§4.4).
          # The shadow of what is about to be painted is applied PRE-map, in the widget's own
          # plane (drawnAreaAround: the map composes island scale and rotation over it), which
          # also makes the island deposits shadow-inclusive; the post-map grow is pure margin.
          destinationDamageRect = (damagedWidget.mapRectToScreen areaToBeChanged, true).spread().expandBy(1).growBy @damageRectMargin
      else
        # not on screen now, yet still content of every island above it: their buffers must hold it
        # where it stands when they show again. Its clipped bounds answer EMPTY while it is not
        # showing, hence the plain ones (each island clamps the mark to its slot).
        damagedWidget.markOnTheBuffersAboveMe damagedWidget.drawnAreaAround damagedWidget.boundingBox()

      if sourceDamageRect? and destinationDamageRect?
        @_mergeDamageRectsIfCloseOrPushBoth damagedWidget, sourceDamageRect, destinationDamageRect
      else if sourceDamageRect? or destinationDamageRect?
        if sourceDamageRect?
          @_pushDamageRect damagedWidget, sourceDamageRect, true
        else
          @_pushDamageRect damagedWidget, destinationDamageRect, true

      damagedWidget.paintBoundsMaybeChanged = false
      damagedWidget.clippedBoundsWhenLastPainted = undefined

    

  _fleshOutFullDamage: ->
    for damagedWidget in @widgetsWithMaybeChangedFullPaintBounds
      # fresh per widget: see the twin note in _fleshOutDamage
      sourceDamageRect = undefined
      destinationDamageRect = undefined

      # the place the last paint left, as in _fleshOutDamage, from the full record
      sourceDamageRect = @_sourceDamageRectOfRecord damagedWidget, damagedWidget.fullClippedBoundsWhenLastPainted

      # for the "destination" damage rectangle we can actually
      # check whether the Widget is still visible because we
      # can skip the destination rectangle in that case
      # (not the source one!)
      unless damagedWidget.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()

        # its subtree's area, what else is drawn at its place included (see the twin note in _fleshOutDamage)
        areaToBeChanged = damagedWidget.drawnAreaAround damagedWidget.fullClippedBounds()

        if areaToBeChanged.isNotEmpty()
          # affine transforms (§4.5): map to screen before spread/expand/margin-grow, before merge (identity → unchanged).
          # depositBufferDamage=true deposits the NEW (destination) virtual footprint onto each crossed island (§4.4).
          # Shadow applied PRE-map in the widget's own plane (see the twin note in _fleshOutDamage).
          destinationDamageRect = (damagedWidget.mapRectToScreen areaToBeChanged, true).spread().expandBy(1).growBy @damageRectMargin
      else
        # not on screen now: the buffers above it are told, as in _fleshOutDamage, of its whole subtree
        damagedWidget.markOnTheBuffersAboveMe damagedWidget.drawnAreaAround damagedWidget.fullBounds()

      if sourceDamageRect? and destinationDamageRect?
        @_mergeDamageRectsIfCloseOrPushBoth damagedWidget, sourceDamageRect, destinationDamageRect
      else if sourceDamageRect? or destinationDamageRect?
        if sourceDamageRect?
          @_pushDamageRect damagedWidget, sourceDamageRect, true
        else
          @_pushDamageRect damagedWidget, destinationDamageRect, true

      damagedWidget.fullPaintBoundsMaybeChanged = false
      damagedWidget.fullClippedBoundsWhenLastPainted = undefined
      # painted into an island's buffer, the widget's own record lies inside the full one just erased,
      # and neither may outlive the island that gives it meaning: read without it, a place on a buffer
      # would pass for a screen rect
      if damagedWidget._islandBufferSourceIsland?
        damagedWidget.clippedBoundsWhenLastPainted = undefined
        damagedWidget._islandBufferSourceIsland = undefined


  _showDamageRects: (aContext) ->
    aContext.save()
    aContext.globalAlpha = 0.5
    aContext.useLogicalPixelsUntilRestore()
 
    for eachDamageRect in @damageRects
      if eachDamageRect?
        randomR = Math.round Math.random() * 255
        randomG = Math.round Math.random() * 255
        randomB = Math.round Math.random() * 255

        aContext.fillStyle = "rgb("+randomR+","+randomG+","+randomB+")"
        aContext.fillRect  Math.round(eachDamageRect.origin.x),
            Math.round(eachDamageRect.origin.y),
            Math.round(eachDamageRect.width()),
            Math.round(eachDamageRect.height())
    aContext.restore()


  #: layout

  # layouts are recalculated like so:
  # there will be several subtrees
  # that will need relayout.
  # So take the head of any subtree and re-layout it
  # The relayout might or might not visit all the subnodes
  # of the subtree, because you might have a subtree
  # that lives inside a floating widget, in which
  # case it's not re-layout.
  # So, a subtree might not be healed in one go,
  # rather we keep track of what's left to heal and
  # we apply the same process: we heal from the head node
  # and take out of the list what's healed in that step,
  # and we continue doing so until there is nothing else
  # to heal.
  # recalculateLayouts is the FLUSH primitive itself (re-entrancy guard + _recalculateLayoutsBody), not
  # a public geometry setter -- so its core is named _Body (the guarded recalc body), NOT the
  # _<name>NoSettle convention, and the thin-wrap lint does not pair it (no exempt marker needed).
  recalculateLayouts: ->
    # DEBUG (auditUndeclaredEndOfCycle): at the END-OF-CYCLE flush only (NOT a self-settle -- a settle has
    # @_inLayoutMutation set), report this frame's UNDECLARED off-settle pushes -- the "careless" set (a public
    # method that forgot to self-settle, or a stream not yet on a *DeferredSettle entrypoint) that the eventual
    # declared-deferred-settling gate will reject. Declared deferred settling (_setMaxDimDeferredSettle) is intentional and excluded.
    if @auditUndeclaredEndOfCycle and not @_inLayoutMutation and @_undeclaredEndOfCyclePushes?.length
      summary = {}
      for c in @_undeclaredEndOfCyclePushes
        summary[c] = (summary[c] ? 0) + 1
      parts = []
      for own k, v of summary
        parts.push k + " x" + v
      console.log "UNDECLARED-EOC frame=" + WorldWdgt.frameCount + " total=" + @_undeclaredEndOfCyclePushes.length + " :: " + parts.join(", ")
    # reset the per-frame accumulator at the end-of-cycle flush ONLY -- a mid-frame self-settle (which calls
    # recalculateLayouts with @_inLayoutMutation set) must not drop off-settle pushes recorded before it.
    @_undeclaredEndOfCyclePushes = undefined unless @_inLayoutMutation
    # re-entrancy guard: recalculateLayouts must not run inside itself. This fires if a
    # public geometry setter (which flushes via recalculateLayouts) is reached from a
    # layout pass (_reLayout/_positionAndResizeChildren). Internal layout must use the immediate (geometry)
    # mutators, never the public deferred methods. (prototype 2026-06-19)
    if @_recalculatingLayouts
      throw new Error "Fizzygum: re-entrant recalculateLayouts() -- a public geometry setter was called from within a layout pass. Internal layout code must use the immediate (geometry) mutators, not the public deferred methods."
    @_recalculatingLayouts = true
    @_compositesResizedByAnArrange = new Map
    @_arrangeResizeSerial = 0
    try
      @_recalculateLayoutsBody()
    finally
      @_recalculatingLayouts = false
      @_compositesResizedByAnArrange = undefined
      # (ordered down-walk Stage B1) the hasDirtyDescendant flags mirror the work-list: once the
      # drain has emptied it no widget is pending, so no flag may survive (a stale true would
      # weaken the reachability audit and, come Stage B2, cause spurious walk visits). Clear
      # exactly the flagged set. If the body THREW with work still pending (RECALC_NONCONVERGENCE)
      # keep the flags — those widgets still need to be reachable on the next flush. This clearing
      # also covers resetWorld: the teardown rides a settle, so its flush lands here with the
      # work-list drained, leaving both structures empty for the next test (no state leak).
      if @widgetsThatMaybeChangedLayout.length == 0
        for w in @_widgetsFlaggedHasDirtyDescendant
          w.hasDirtyDescendant = false
        @_widgetsFlaggedHasDirtyDescendant = []

  # (ordered down-walk Stage B2, 2026-07-16 -- docs/archive/ordered-downwalk-stage-b-plan.md §4-B2) The
  # settle is now a ROOT-DOWN VISITATION of the dirty tree. The old shape (pop the work-list from
  # the tail; on an invalid entry CLIMB to the top-most invalid ancestor; _reLayout that chain-top)
  # discovered dirt bottom-up; this shape discovers it top-down along the hasDirtyDescendant flags
  # the Stage-B1 scaffold maintains (audit-verified suite-wide before any behaviour read them).
  # Equivalence to the old drain, piece by piece:
  #   - CLIMB-TO-TOPMOST-INVALID (Opt-2, 2026-07-02: a freefloating widget may be sized FROM its
  #     parent, so a dirty parent must lay out FIRST or the child settles against a stale size and
  #     again after -- a wasted double-lay): subsumed by parent-first order. The walk arrives from
  #     above, so a dirty ancestor is ALWAYS re-laid before its dirty descendants; the chain-top
  #     concept disappears because every visit IS its own chain-top.
  #   - POP-VALID: the walk re-lays only layoutIsValid==false nodes, so a child healed by its
  #     parent's arrange is skipped exactly like the old lazy tail-pop; the work-list sweep below
  #     drops the settled entries each round.
  #   - PROCESSING ORDER across disjoint subtrees changes (old: work-list LIFO; new: tree order,
  #     roots in work-list encounter order) -- byte-exact because the settled layout is an
  #     order-independent fixpoint (verified: reversing the loop's processing order was 165/165 at
  #     dpr1/dpr2/webkit), re-verified for this rewrite by the per-test re-laid-SET trace
  #     (relayset-prelude/diff, union identical over the full suite) plus the full §5 protocol.
  #   - The WORK-LIST stays -- deliberately, and not only as a trace: it is the enqueue-dedup
  #     structure (__markForRelayout's layoutIsValid flip) AND the loop-termination oracle. The
  #     flags STEER the descent; the work-list decides when the flush is done. A mid-walk enqueue
  #     (the settle-time re-fit's in-pass arm, the caret scroll-follow) lands in the work-list and
  #     re-flags its chain, and the next round's walk picks it up.
  #   - The settle-time up-edge (_reFitMyTrackingContainerAfterSettle) and the per-_reLayout error
  #     containment move unchanged into __downWalkLayout, applied at every walk re-lay exactly as
  #     they applied at every chain-top.
  _recalculateLayoutsBody: ->

    # DEFENSIVE ASSERTION -- NOT a convergence budget. (proper-layouts Stage 6, 2026-07-01; counter
    # moved to the walk's re-lay site in Stage B2, same RECALC_NONCONVERGENCE token.) Instrumenting
    # the FULL suite (dpr1 + dpr2) measured a peak of 428 re-lays in one flush -- 427 DISTINCT
    # widgets with ZERO re-visits (one big tree settling at once); the only residual iteration is a
    # small, bounded size-negotiation cycle for constrained NESTED containers (measured peak: 10
    # re-visits, down to 2 after the up-edge's no-op skip). The old recalcIterationsCap masked a
    # possible non-convergence SILENTLY (log + abandon the work-list + ship a broken layout); that
    # suppression is DELETED. What remains is a pure never-fire assertion at a generous-but-finite
    # bound: if the settle ever fails to TERMINATE it is a BUG (a real non-terminating layout
    # cycle), so THROW loudly rather than freeze the tab or silently ship broken layout.
    # (Per-_reLayout errors are a different path, handled inside __downWalkLayout.)
    @_downWalkRelaidCount = 0

    until @widgetsThatMaybeChangedLayout.length == 0
      # SWEEP the settled entries (the old loop's lazy tail-pop, as a whole-list filter): what
      # remains is the still-invalid set this round must reach. NB the REPLACED array: mid-walk
      # enqueues push through world.widgetsThatMaybeChangedLayout (a property read at push time),
      # so they land on the new array and are seen by the next round's sweep.
      stillInvalid = []
      for w in @widgetsThatMaybeChangedLayout
        # a DESTROYED entry has no layout to settle -- and laying out a corpse re-marks
        # paint damage on it (a teardown-then-flush would zombie the damage queues with
        # the widgets the teardown just destroyed)
        stillInvalid.push w unless w.layoutIsValid or w.destroyed
      @widgetsThatMaybeChangedLayout = stillInvalid
      break if stillInvalid.length == 0

      # DERIVE the dirtiness flags + the dirty roots FRESH from the still-invalid entries, by
      # climbing the CURRENT parent pointers -- flush-time truth. This is deliberately NOT
      # incremental enqueue-time bookkeeping (the first Stage-B2 cut maintained the flags in
      # __markForRelayout/__add and CLEARED them during the descent -- which broke the flagging
      # atom's stop-at-first-flagged short-circuit for mid-walk enqueues: propagation stopped at a
      # stale flag below the walk's cleared frontier, the upper chain stayed unflagged, the next
      # round could not descend to the entry, and the settle threw with the work-list non-empty).
      # Deriving per round flags every still-invalid entry INCLUSIVE (the atom starts at self), so
      # the walk below reaches every entry whose ancestor chain is traversable through the children
      # arrays -- the parent-pointer-only attachments it cannot see are settled by the FALLBACK
      # after the walks (see below). Parent pointers are STABLE
      # inside a flush (public add/remove self-settles and would throw on re-entry; the FLOWRULE
      # throw bars mid-pass scheduling), so flags accumulated across rounds stay correct and the
      # stop-at-first-flagged short-circuit is sound; recalculateLayouts' finally clears the whole
      # flagged set once the flush completes. Roots (the world, the hand, orphan roots -- an
      # off-world under-construction subtree settles here too, cf. PanelWdgt._reactToChildRemoved)
      # are collected in work-list encounter order, so root order is deterministic.
      dirtyRoots = []
      for w in stillInvalid
        w.__flagHasDirtyDescendantUpwards()
        r = w
        r = r.parent while r.parent?
        dirtyRoots.push r if dirtyRoots.indexOf(r) == -1

      progressAtRoundStart = @_downWalkRelaidCount

      for r in dirtyRoots
        @__downWalkLayout r

      # FALLBACK — the PARENT-POINTER-ONLY attachment class (found the hard way, 2026-07-16: the
      # first derive-per-round cut spun at 100% CPU during the harness boot). The derivation climbs
      # PARENT pointers, but the walk descends CHILDREN arrays — a widget attached by parent
      # pointer WITHOUT membership in its parent's children (the bin is the documented
      # example: "not attached to the world tree so it's not in the children") is flaggable but
      # structurally unreachable from any root, so a walk-only round made zero progress and the
      # outer until-loop never terminated. Any entry still invalid after the walks gets EXACTLY
      # the old drain's treatment — climb to the top-most contiguously-invalid ancestor, settle
      # that chain-top — which never touches children arrays, so it reaches this class the same
      # way the old engine always did. Set-equivalence is preserved by construction: this IS the
      # old per-entry processing, applied to the (normally tiny) remainder the walk cannot see.
      for w in stillInvalid
        continue if w.layoutIsValid
        chainTop = w
        while chainTop.parent? and not chainTop.parent.layoutIsValid
          chainTop = chainTop.parent
        @__reLayoutOneSettleNode chainTop

      # STUCK TRIPWIRE, reinstated. The first cut removed it as "structurally impossible" and the
      # impossibility proof was falsified within the hour (the parent-pointer-only class above) —
      # the failure mode without it is a SILENT infinite spin pegging the tab, strictly worse than
      # a loud throw. With the fallback in place a zero-progress round should be truly unreachable
      # (every still-invalid entry is either walked or fallback-settled); if it ever fires anyway,
      # console.error the greppable token (wired into the headless runners' fail-gate like
      # NON_INTEGER_GEOMETRY) and throw out of the flush.
      if @_downWalkRelaidCount == progressAtRoundStart
        console.error "DOWNWALK_UNREACHABLE_CHAINTOP: settle round made no progress with " + stillInvalid.length + " still-invalid widget(s); first: " + (stillInvalid[0]?.constructor?.name) + " spec=" + (stillInvalid[0]?.layoutSpec)
        throw new Error "Fizzygum: DOWNWALK_UNREACHABLE_CHAINTOP -- settle round made no progress with " + stillInvalid.length + " still-invalid widget(s); first: " + (stillInvalid[0]?.constructor?.name)
    return

  # (ordered down-walk Stage B2) ONE parent-first visitation of the dirty tree below (and including)
  # `node`. Re-lays exactly the layoutIsValid==false nodes it reaches; descends ONLY along the
  # Stage-B1 dirtiness flags, so a clean subtree costs nothing.
  __downWalkLayout: (node) ->
    unless node.layoutIsValid
      @__reLayoutOneSettleNode node
    # descend along the FLAGS ONLY -- the walk must not clear them (the per-round derivation in
    # _recalculateLayoutsBody owns their lifecycle; clearing mid-descent is exactly what broke the
    # first cut, see the derivation comment). Flags mark the still-invalid work-list entries and
    # their ancestor chains INCLUSIVE, so flags-only descent reaches every entry whose chain is
    # traversable through the children arrays; the parent-pointer-only attachments (a parent set
    # without children membership, e.g. the bin) are unreachable HERE by construction and are
    # settled by the fallback in _recalculateLayoutsBody instead. Deliberately NOT
    # `child.layoutIsValid == false` as a descent arm: a stale-invalid widget with NO work-list
    # entry (e.g. copied dirt -- a duplicate can clone layoutIsValid own-props) was invisible to
    # the old engine unless an entry's climb passed through it, and the walk must not start healing
    # a population the old engine ignored while the acceptance bar is set-equivalence.
    for child in node.children
      if child.hasDirtyDescendant
        @__downWalkLayout child
    return

  # (ordered down-walk Stage B2) settle ONE node: the old drain's per-chain-top processing --
  # snapshot box, _reLayout, settle-time up-edge when the box changed, minimal error
  # containment -- shared verbatim by the walk and by the unreachable-entry fallback.
  __reLayoutOneSettleNode: (node) ->
    try
      # (proper-layouts §4.3, 2026-07-01) ORDERED settle-time re-fit: now that this widget has
      # SETTLED, re-fit its size-tracking container so the container tracks the just-settled
      # geometry. This REPLACES the deleted mutation-time geometry seam
      # (_announceGeometryChangeToContainer): because the content is fully settled when this
      # fires, the container reads its FINAL geometry and re-fits correctly in one visit -- no
      # per-mutation notification, and no convergence iteration from a container reading
      # half-applied content. The method gates on the parent being a tracking container
      # (_reLayoutChildren?), so a non-tracking parent is a no-op.
      #
      # (proper-layouts Stage 6, 2026-07-01) NO-OP EARLY RETURN: only re-fit the container if this
      # _reLayout actually CHANGED my frame (position OR extent). A size-tracking container fits
      # itself to its content's FRAME, so if my frame is identical before and after I settle,
      # re-fitting the container is provably a no-op. Sound either way I am sized: if I am
      # fit-to-content my frame moves WITH my content, so a real content change IS caught here; if
      # I am fixed-size my container fits my fixed frame regardless of my subtree -- so an
      # unchanged frame always means my container's fit is unchanged. Measured byte-exact across
      # dpr1 / dpr2 / webkit + determinism torture when introduced; carried unchanged into the
      # down-walk (applied at every walk re-lay exactly as at every old chain-top).
      # (ordered down-walk Stage B3 — THE PAYOFF, docs/archive/ordered-downwalk-stage-b-plan.md §4-B3) the
      # ENGINE now guarantees what the per-class INV-2 idiom could not: a child-placing composite
      # whose frame my arrange is about to move or resize gets its OWN layout re-run afterwards.
      # This kills the bypass staleness class — VerticalStackPanelWdgt (and any arrange)
      # sizes a non-tracking child via the override-BYPASSING _applyExtentBase/_applyMoveToBase and
      # never calls the child's _reLayout: a leaf heals (the base fires _reLayoutSelf) but a
      # composite that places ITS children inside _reLayout stayed stale — the census's shipping
      # BinWdgt instance (viewport ~100px short after the bin opens). The predicate is
      # PER-CHILD box delta (not my own box delta, which the plan sketched): a divider drag
      # redistributes children while MY box stays put, so gating on me would miss it. Snapshot
      # EVERY valid child (§9-N4, 2026-07-16: the _placesChildrenInLayout capability gate is GONE —
      # the engine guarantees every arrange-moved child a re-lay, no per-class declaration; a moved
      # LEAF's re-visit is a no-op via the equal-extent top guard, measured ~27 extra idempotent
      # re-lays per test, plan §11); skip already-invalid ones (the walk/fallback settles them
      # this flush anyway). Re-laying a CONVERGED child is idempotent (the order-independent
      # fixpoint), so extra visits are pixel-neutral; a STALE one heals — the deliberate behaviour
      # fix. Runs through this same method recursively, so heals cascade, the up-edge applies
      # (no-op unless the child's OWN _reLayout moved its frame — an arrange-placed child re-applies
      # the same frame), the error containment applies, and the RECALC counter bounds it.
      #   The snapshot sees my CHILDREN only, and my arrange can reach further: a viewport runs its
      # content stack's arrange itself (ViewportWdgt._positionAndResizeChildren, the
      # arrangesOwnScrolledChildren contract), a stack sizes a nested window or stack through
      # _setWidthSizeHeightAccordingly, which arranges that one's children too. A composite those
      # deeper arranges size as a LEAF (through _applyExtentBase) is a grandchild or deeper, and by
      # the time its own parent is settled the resize has already happened, so that parent's snapshot
      # sees no change. The base notes every such composite (__noteCompositeResizedByAnArrange) and
      # the note is struck when it next marks its layout fixed, so after my re-lay I lay out the ones
      # still noted (__reLayoutCompositesResizedSince) -- the same guarantee at any depth. The
      # "How to save?" window's link row is the case that showed it: widened from 282 to 347 px by
      # the document viewport's delegated stack arrange, its button stayed placed for 282.
      watchedChildren = undefined
      for c in node.children when c.layoutIsValid
        (watchedChildren ?= []).push [c, c.left(), c.top(), c.width(), c.height()]
      preL = node.left(); preT = node.top(); preW = node.width(); preH = node.height()
      resizesNotedBefore = @_arrangeResizeSerial
      node._reLayout()
      myFrameChanged = node.left() != preL or node.top() != preT or node.width() != preW or node.height() != preH
      node._reFitMyTrackingContainerAfterSettle() if myFrameChanged
      if watchedChildren?
        for [c, cLeft, cTop, cWidth, cHeight] in watchedChildren
          if c.layoutIsValid and (c.left() != cLeft or c.top() != cTop or c.width() != cWidth or c.height() != cHeight)
            @__reLayoutOneSettleNode c
      @__reLayoutCompositesResizedSince resizesNotedBefore, node
    catch err
      # We are INSIDE the recalculateLayouts flush here (_recalculatingLayouts is true), so this
      # block must do the ABSOLUTE MINIMUM and stay strictly non-flushing / non-invalidating:
      #   - createErrorConsole uses public, self-flushing setters -> it would re-enter
      #     recalculateLayouts and throw BEFORE @errorConsole is assigned (masking the real error);
      #   - even _softResetWorld is unsafe here (its hand.drop -> target.add can flush too).
      # And because the throwing _reLayout() never reached its trailing _markLayoutAsFixed(),
      # node is still layoutIsValid==false, so unless we settle it here the outer until-loop
      # would spin (and the stuck-detection would fire on a genuine _reLayout bug's error). So:
      # settle + ban the offender (both layout-clean), then defer the softReset + the in-world
      # report to the next cycle's drain, outside the flush. (task #18)
      node._markLayoutAsFixed()   # it threw before doing this itself; do it now so the settle converges
      node.__hide()          # ban from paint -- silent: clears caches only, no _invalidateLayout/flush
      @layoutErrorsToReport.push err
      # REPORTED HERE, AT THE CATCH: a console line settles nothing, so it is safe inside the flush,
      # and whoever listens -- a rig driving the world in one synchronous evaluate and closing at
      # once, a runner filing the line under the test that threw -- hears it whatever happens next.
      # Only the in-world report waits for the next cycle (_showLayoutErrorsFromPreviousCycle: its
      # soft reset and the error console use self-settling setters).
      console.error "LAYOUT_ERROR: a _reLayout() threw during recalculateLayouts: " + reportOfThrownValue(err)
    # the never-fire termination assert (see _recalculateLayoutsBody's header comment). Counted
    # OUTSIDE the try: this throw must propagate out of the flush, never be swallowed by the
    # per-_reLayout containment above.
    @_downWalkRelaidCount++
    if @_downWalkRelaidCount > 100000
      console.error "RECALC_NONCONVERGENCE: recalculateLayouts did not terminate after 100000 re-lays. Last widget: " + (node.constructor?.name) + " spec=" + node.layoutSpec
      throw new Error "Fizzygum: RECALC_NONCONVERGENCE -- recalculateLayouts did not terminate after 100000 re-lays (a non-terminating layout cycle). Last widget: " + (node.constructor?.name)

  # A COMPOSITE AN ARRANGE SIZED AS A LEAF. An arrange sizes a child it treats as a leaf through the
  # override-bypassing _applyExtentBase (VerticalStackPanelWdgt's leaf branch), where a leaf heals
  # itself (_reLayoutSelf). A widget that places its own children in its _reLayout yet is no tracking
  # container (no _reLayoutChildren) -- a link row, a labelled button -- is sized the same way and is
  # left with its children placed for its old extent until its own layout runs. The base notes it here;
  # Widget._markLayoutAsFixed strikes the note (__strikeArrangeResizeNote), so what stays noted is
  # exactly the composites nothing has laid out since an arrange resized them. Outside a flush there is
  # no map and the note is dropped.
  __noteCompositeResizedByAnArrange: (aWdgt) ->
    @_compositesResizedByAnArrange?.set aWdgt, ++@_arrangeResizeSerial

  __strikeArrangeResizeNote: (aWdgt) ->
    @_compositesResizedByAnArrange?.delete aWdgt

  # Lay out every composite noted after `serial` that nothing has laid out since: the resizes made
  # while `node` was re-laid, at any depth below it (__reLayoutOneSettleNode). Each is settled the way
  # the snapshot settles a moved child, so heals cascade and the up-edge, the error containment and
  # the RECALC counter apply. Skipped, and struck all the same: `node` itself (its re-lay is the one
  # just run), an invalid one (the walk settles it this flush anyway) and a destroyed one.
  __reLayoutCompositesResizedSince: (serial, node) ->
    noted = @_compositesResizedByAnArrange
    return unless noted?.size
    resized = []
    noted.forEach (noteSerial, w) -> resized.push w if noteSerial > serial
    # delete answers false for one an earlier re-lay in this loop has laid out (and struck) already
    for w in resized when noted.delete w
      @__reLayoutOneSettleNode w unless w is node or not w.layoutIsValid or w.destroyed
    return


  #: damage

  clearPaintBoundsMaybeChangedFlags: ->
    for m in @widgetsWithMaybeChangedPaintBounds
      m.paintBoundsMaybeChanged = false

  clearFullPaintBoundsMaybeChangedFlags: ->
    for m in @widgetsWithMaybeChangedFullPaintBounds
      m.fullPaintBoundsMaybeChanged = false

  #: drawing

  _repaintDamagedRects: ->
    @damageRects = []
    @duplicatedDamageRectsTracker = {}
    @numberOfDuplicatedDamageRects = 0

    @_fleshOutFullDamage()
    @_fleshOutDamage()
    @_rectAlreadyIncludedInParentDamagedWidget()
    @_cleanupSrcAndDestRectsOfWidgets()

    @clearPaintBoundsMaybeChangedFlags()
    @clearFullPaintBoundsMaybeChangedFlags()

    @widgetsWithMaybeChangedPaintBounds = []
    @widgetsWithMaybeChangedFullPaintBounds = []

    # each damage rectangle requires traversing the scenegraph to
    # redraw what's overlapping it. Not all Widgets are traversed
    # in particular the following can stop the recursion:
    #  - invisible Widgets
    #  - PanelWdgts that don't overlap the damage rectangle
    # Since potentially there is a lot of traversal ongoing for
    # each damage rectangle, one might want to consolidate overlapping
    # and nearby rectangles.

    @healingRectanglesPhase = true

    # the errors THIS repaint adds are the ones after these (the list keeps, until shown next cycle, any a
    # picture taken earlier in the cycle recorded: notePaintError)
    errorsBeforeThisRepaint = @errorsWhileRepainting.length

    # the phase flag clears in `finally`: the per-rect catch below contains widget paint
    # errors, but a throw from the whole-screen error recovery (or any other escape) would
    # otherwise leave the flag stuck true across frames
    try
      @damageRects.forEach (rect) =>
        if !rect?
          return
        if rect.isNotEmpty()
          try
            # public-call-sanctioned: fullPaintIntoAreaOrBlitFromBackBuffer is the polymorphic
            # paint recursion (parent paints child through it, tree-wide) — it stays public;
            # the paint executor here is simply its top-level entry.
            @fullPaintIntoAreaOrBlitFromBackBuffer @worldCanvasContext, rect
          catch err
            @resetWorldCanvasContext()
            @notePaintError err
            @_softResetWorld()

      # IF we got errors while repainting, the
      # screen might be in a bad state (because everything in front of the
      # "bad" widget is not repainted since the offending widget has
      # thrown, so nothing in front of it could be painted properly)
      # SO do COMPLETE repaints of the screen and hide
      # further offending widgets until there are no more errors
      # (i.e. the offending widgets are progressively hidden so eventually
      # we should repaint the whole screen without errors, hopefully)
      if @errorsWhileRepainting.length > errorsBeforeThisRepaint
        @_findOutAllOtherOffendingWidgetsAndPaintWholeScreen()

      if @showRedraws
        @_showDamageRects @worldCanvasContext

      # Under the SWCanvas backend, everything above painted into the software
      # render surface; lift it onto the DOM <canvas id="world"> so it becomes
      # visible. Only when something was actually painted this cycle.
      if @domBlitContext? and @damageRects.length != 0
        @blitRenderCanvasToDOM()

      @_resetDataStructuresForDamageRects()
    finally
      @healingRectanglesPhase = false

    # DEBUG (auditPaintTimeLayoutScheduling, default off): report any layout scheduled DURING this frame's paint
    # pass, then reset for the next frame. A non-empty log => paint was NOT read-only (a widget scheduled layout
    # while being painted -- a render/layout boundary crossing). Recorded in Widget._invalidateLayout.
    if @auditPaintTimeLayoutScheduling and @_paintTimeLayoutSchedules?.length
      summary = {}
      for c in @_paintTimeLayoutSchedules
        summary[c] = (summary[c] ? 0) + 1
      parts = []
      for own k, v of summary
        parts.push k + " x" + v
      console.log "PAINT-SCHEDULES frame=" + WorldWdgt.frameCount + " total=" + @_paintTimeLayoutSchedules.length + " :: " + parts.join(", ")
    @_paintTimeLayoutSchedules = undefined

    # tripwire for the one corruption the _repaintAsOneUnit construct cannot
    # prevent (direct field tampering / a future bug): a nonzero depth at flush
    # means damage recording is silently OFF — report on the fail-gated token
    # channel and HEAL, so a live world degrades loudly-but-visibly instead of
    # going dark
    if @_damageSuppressionDepth isnt 0
      console.error "DAMAGE_SUPPRESSION_UNBALANCED depth=" + @_damageSuppressionDepth
      @_damageSuppressionDepth = 0

  # SWCanvas backend only: copy the whole software render surface onto the DOM
  # <canvas id="world"> so the frame becomes visible. (Per-damage-rect partial
  # blits via the putImageData dirty-rect overload are a future optimization.)
  blitRenderCanvasToDOM: ->
    w = @worldRenderCanvas.width
    h = @worldRenderCanvas.height
    return if w < 1 or h < 1
    # @worldRenderCanvas.data is the SWCanvas surface's Uint8ClampedArray
    # (non-premultiplied RGBA8); wrap it as a real ImageData with no copy.
    @domBlitContext.putImageData (new ImageData @worldRenderCanvas.data, w, h), 0, 0

  # SWCanvas backend only: keep the software render canvas the same physical size
  # as the DOM world canvas after a resize. Setting the size recreates the
  # SWCanvas surface (which resets textPixelDensity), so re-apply it.
  _syncRenderCanvasToWorldCanvas: ->
    return unless @worldRenderCanvas? and @worldRenderCanvas isnt @worldCanvas
    @worldRenderCanvas.width = @worldCanvas.width
    @worldRenderCanvas.height = @worldCanvas.height
    @worldCanvasContext = @worldRenderCanvas.getContext "2d"
    @worldCanvasContext.textPixelDensity = ceilPixelRatio if @worldCanvasContext.textPixelDensity?

  # True while the screen may still be showing SWCanvas placeholder boxes instead of real
  # glyphs — either an atlas is still loading, or one has landed and its placeholder-clearing
  # repaint has not been applied yet (SWCanvasElement-extensions). Both states are covered
  # deliberately: the half-warm one renders STABLY (the boxes sit in a cached back buffer that
  # re-blits identically), so a capture that merely waits for frame-to-frame convergence cannot
  # tell it from a finished render. Every pixel-reading gate waits on this. Always false under
  # the native backend.
  anyTextDirty: ->
    if window.swCanvasAnyTextDirty?
      window.swCanvasAnyTextDirty()
    else
      false

  #: error handling

  _findOutAllOtherOffendingWidgetsAndPaintWholeScreen: ->
    # we keep repainting the whole screen while a pass finds a NEW offender.
    # Why do we need multiple repaints and not just one?
    # Because remember that when a widget throws an error while
    # repainting, it bubble all the way up and stops any
    # further repainting of the other widgets, potentially
    # preventing the finding of errors in the other
    # widgets. Hence, we need to keep repainting while
    # each pass bans a widget it had not banned before.
    # A pass that bans no one new ENDS the loop: a clean pass; a throw no widget is blamed for (the world's
    # own paint, its occlusion scan -- _hideOffendingWidget); or a throw blamed on a widget already banned
    # (one shown again while still listed: the error log's own window, which showUpWithError shows). Each
    # would otherwise throw the same way on every pass, forever. Each pass either bans a new widget, of
    # finitely many, or ends; its error is reported like the rest -- and a throw that bans no one comes back
    # with the next frame's paint.

    currentBannedCount = @widgetsGivingErrorWhileRepainting.length
    previousBannedCount = undefined
    numberOfTotalRepaints = 0
    until previousBannedCount == currentBannedCount
      numberOfTotalRepaints++
      try
        # public-call-sanctioned: fullPaintIntoAreaOrBlitFromBackBuffer is the public paint-pipeline
        # verb (externally driven); this error-recovery loop consciously re-drives the world repaint.
        @fullPaintIntoAreaOrBlitFromBackBuffer @worldCanvasContext, @bounds
      catch err
        @resetWorldCanvasContext()
        @notePaintError err
        @_softResetWorld()

      previousBannedCount = currentBannedCount
      currentBannedCount = @widgetsGivingErrorWhileRepainting.length


  resetWorldCanvasContext: ->
    # when an error is thrown while painting, it's
    # possible that we are left with a context in a strange
    # mixed state, so try to bring it back to
    # normality as much as possible
    # We are doing this for "cleanliness" of the context
    # state, not because we care of the drawing being
    # perfect (we are eventually going to repaint the
    # whole screen without the offending widgets)
    @worldCanvasContext.closePath()
    @worldCanvasContext.resetTransform?()
    for j in [1...2000]
      @worldCanvasContext.restore()

  # PUBLIC notification: a paint threw. Recorded to be reported in the next cycle, and the offending widget
  # banned. Called by both paint catches here, and by a picture taken outside the repaint whose paint threw
  # (ActivePointerWdgt._wouldBakeColdText's trial picture of what a drop or a press would stamp): the throw of a
  # picture is a paint error like any other, so it is reported, its offender banned and hidden, and the
  # in-world log shows it next cycle -- the list is emptied only once shown, never by a repaint, so a
  # picture's error recorded before this cycle's repaint survives it.
  notePaintError: (err) ->
    @errorsWhileRepainting.push err
    # The console hears it at once, here, the one home both paint catches go through -- ONCE per
    # world for each distinct report: a throw no widget is blamed for (the world's own paint, its
    # occlusion scan) bans no one, so it comes back on every damaged frame, twice (the damaged
    # rect's paint, then the whole-screen retry), without end. Its repeats are counted in
    # paintErrorReportsWritten, never printed; its first occurrence, the one a runner's judge reads,
    # always is. The in-world log, shown next cycle (_showErrorsHappenedInRepaintingStepInPreviousCycle:
    # no widget is built while painting), dedupes nothing: it appends every report until its Pause
    # toggle stops it.
    report = reportOfThrownValue err
    @paintErrorReportsWritten ?= new Map
    timesWritten = @paintErrorReportsWritten.get(report) ? 0
    console.error "PAINT_ERROR: a widget's paint threw: " + report if timesWritten is 0
    @paintErrorReportsWritten.set report, timesWritten + 1
    @_hideOffendingWidget()

  # The widget the blame names (the one whose full paint was running when the paint threw) is banned and
  # hidden, once -- never the world itself: hidden, it would take the whole screen with it, the error log
  # that says why included. A throw no widget is blamed for (the world's own paint, its occlusion scan)
  # names no one: its error is reported and no one is banned, which also ends the retry loop
  # (_findOutAllOtherOffendingWidgetsAndPaintWholeScreen).
  _hideOffendingWidget: ->
    return if !@paintingWidget? or @paintingWidget is @
    if !@widgetsGivingErrorWhileRepainting.includes @paintingWidget
      @widgetsGivingErrorWhileRepainting.push @paintingWidget
      @paintingWidget.__hide()

  # A person changed something, and it may have mended what made a widget's paint or step throw: every widget banned
  # for it gets another chance -- a hidden one shows again, a passed-by one is stepped again. The world cannot tell
  # which change is the mend, so each asks again. Two notices reach me, through
  # the code's step (noteCodeStepped): a person's edit or run under one widget
  # (Widget.sourceChanged: an inspector's edits of an object's members, a person's run of code -- a text's run
  # rows, a script shortcut's press, Widget._runningAPersonsCode) and a change of code under every widget
  # (noteCodeChanged: a class's member edit; a load's replay calls it too, after the load's teardown
  # emptied both lists, so there it finds no one). A change that mended nothing has the widget throw once more, at a
  # throw's whole cost, and be banned again: the error log shown again, and brought to the front; for a paint, the
  # screen repainted; for a step, the world soft-reset (_softResetWorld: what the hand carries dropped, its hover and
  # the editing focus cleared) -- what an inspector's Save that mended nothing has always cost.
  _giveBannedWidgetsAnotherChance: ->
    for eachWidget in @widgetsGivingErrorWhileRepainting
      eachWidget.show()
    @widgetsGivingErrorWhileRepainting = []
    @widgetsGivingErrorWhileStepping = []
    return

  #: damage

  _resetDataStructuresForDamageRects: ->
    @damageRects = []
    @duplicatedDamageRectsTracker = {}
    @numberOfDuplicatedDamageRects = 0

  
  #: drawing

  # THE HIGHLIGHTS, DERIVED: once a cycle, after the layout flush and before the paint, where every box it
  # reads is final, each declared highlight becomes a RECORD (Highlight) filed under its painter
  # (_highlightPainterOf). A target that is on no screen (isOrphan: destroyed, or in neither me nor my hand)
  # yields none. A declared target's record lies over the box it presents to an overlay, following the
  # corners it shows (boxPresentedToOverlays, cornerRadiiFollowingMyOutline); the dock band's lies over the
  # declared box, in its host's plane, following the host's corners where they reach it -- a turned host's
  # too, since a band docks turned with its host.
  #   The new map is compared with the last, painter by painter, by value (Highlight.recordsPaintTheSame): a painter
  # whose records came, went or changed is TOLD, through its public notification (noteHighlightsChanged),
  # and repaints itself -- unless it left the screen, whose leaving repainted where it was. A steady
  # highlight tells nobody, so it costs no damage at all.
  #   I can be a target myself: the target, attach, new-parent and bind choosers list me as their "Desktop"
  # row (plausibleTargetAndDestinationWidgets), and hovering it declares me. Then I am my own painter (the
  # climb below stops at once), and my wash lies on the bare desktop, under every window and menu
  # (paintIntoAreaOrBlitFromBackBuffer: the owner's ruling D5).
  _deriveHighlightRecords: ->
    derived = new Map
    file = (painter, record) ->
      if derived.has painter then derived.get(painter).push record else derived.set painter, [record]
    @widgetsToBeHighlighted.forEach (style, target) =>
      return if target.isOrphan()
      box = target.boxPresentedToOverlays()
      file @_highlightPainterOf(target), {style, box, radii: target.cornerRadiiFollowingMyOutline box}
    band = @dragEmbedDockBandDeclared
    if band? and !band.host.isOrphan()
      file @_highlightPainterOf(band.host),
        {style: Highlight.landingAreaStyle(), box: band.box, radii: band.host.cornerRadiiFollowingMyOutline band.box}
    previous = @_highlightRecordsByPainter
    @_highlightRecordsByPainter = derived
    previous.forEach (records, painter) ->
      painter.noteHighlightsChanged() unless derived.has(painter) or painter.isOrphan()
    derived.forEach (records, painter) =>
      painter.noteHighlightsChanged() unless Highlight.recordsPaintTheSame records, previous.get painter
    return

  # THE PAINTER OF A HIGHLIGHT on `aWidget` (the owner's ruling D1, docs/archive/highlights-paint-time-
  # records-plan.md): the outermost widget sharing its plane, climbing from it while the parent is neither
  # me nor my hand and does not map the plane of the child climbed through (mapsPlaneOfChild: a turned or
  # scaled island, a scrolled viewport). A widget in a window on my desktop is painted by that window, one
  # standing on my desktop or in a composite standing there by itself or that composite, one inside a
  # turned island by the island's content, one on a scrolled pane by the pane's content. Painter and widget
  # share a plane, so a record's box needs no mapping.
  _highlightPainterOf: (aWidget) ->
    painter = aWidget
    while (parent = painter.parent)? and parent isnt @ and parent isnt @hand and !parent.mapsPlaneOfChild?(painter)
      painter = parent
    painter

  # The highlights `aWidget` paints this cycle, as records (Highlight), or undefined when it paints none.
  # PUBLIC query, read at paint time by the painter itself (Widget._paintMyHighlights): one map read.
  highlightRecordsPaintedBy: (aWidget) ->
    @_highlightRecordsByPainter.get aWidget

  # WHERE A DRAG AFFORDANCE OF `extent` STANDS BY WHAT THE HAND CARRIES (the charging ring, the armed label; the
  # hand declares the carried box with each): in the row just BELOW the box, from its left edge, and ON ME. A frame
  # carried to one of my edges by its strip (my edges take docks: edgeDocks) hangs past my bottom edge or starts
  # left of me, and its affordances with it. So where the row below would fall past my bottom edge it is the row
  # just ABOVE the box, and the affordance is kept inside me (the one clamp, against my box): at each of my four
  # edges the label shows whole. PURE, and PUBLIC: the ring asks it for itself
  # (DragChargingRingWdgt.updateChargeDeclaration).
  dragAffordancePlaceBy: (carriedBox, extent) ->
    below = new Point carriedBox.left(), carriedBox.bottom() + 6
    above = new Point carriedBox.left(), carriedBox.top() - 6 - extent.y
    @_clampedPositionWithin @bounds, (if below.y + extent.y > @bottom() then above else below), extent

  # Reconcile the drag-embed AFFORDANCE overlays (charging ring / armed label / lock badge) to the
  # hand's declarative *Declared slots — created/moved/destroyed once per cycle just before paint, never
  # recreated while they stand. All are EPHEMERALS (isEphemeral -> hit-test-excluded, snapshot-excluded).
  # docs/specs/drag-embed-interaction-spec.md §11-12. The label and the badge are words, so each is on the plate
  # every floating label wears (ToolTipWdgt), as wide as its words. (The dock band the hand declares beside them is a
  # highlight, no widget: _deriveHighlightRecords.)
  addDragAffordanceWidgets: ->
    # charging ring — the DragChargingRingWdgt computes its own fill from the declared linger origin
    if @dragEmbedChargeRingDeclared?
      unless @dragEmbedChargeRingWdgt?
        @dragEmbedChargeRingWdgt = new DragChargingRingWdgt
        @add @dragEmbedChargeRingWdgt
      @dragEmbedChargeRingWdgt.updateChargeDeclaration @dragEmbedChargeRingDeclared
    else if @dragEmbedChargeRingWdgt?
      @dragEmbedChargeRingWdgt.fullDestroy()
      @dragEmbedChargeRingWdgt = undefined

    # armed label — a plate by what the hand carries, where it shows (dragAffordancePlaceBy)
    if @dragEmbedLabelDeclared?
      if @dragEmbedLabelWdgt? and @dragEmbedLabelWdgt.contents isnt @dragEmbedLabelDeclared.text
        @dragEmbedLabelWdgt.fullDestroy()
        @dragEmbedLabelWdgt = undefined
      unless @dragEmbedLabelWdgt?
        @dragEmbedLabelWdgt = new ToolTipWdgt @dragEmbedLabelDeclared.text
        @dragEmbedLabelWdgt._ephemeralOverlay = true
        @dragEmbedLabelWdgt.openOnTheWorld()
      @dragEmbedLabelWdgt._applyMoveTo @dragAffordancePlaceBy @dragEmbedLabelDeclared.carriedBox, @dragEmbedLabelWdgt.extent()
    else if @dragEmbedLabelWdgt?
      @dragEmbedLabelWdgt.fullDestroy()
      @dragEmbedLabelWdgt = undefined

    # lock badge — a plate inside the top right corner of the reluctant (view-mode) target
    if @dragEmbedLockBadgeDeclared?
      unless @dragEmbedLockBadgeWdgt?
        @dragEmbedLockBadgeWdgt = new ToolTipWdgt "view-only"
        @dragEmbedLockBadgeWdgt._ephemeralOverlay = true
        @dragEmbedLockBadgeWdgt.openOnTheWorld()
      # the badge is a world child, so anchor it to the target's SCREEN footprint — the target can sit
      # inside a rotated/scaled island, where the plane-local box is the wrong plane (§7.11 mapping;
      # off any island mapRectToScreen returns the box unchanged) — at the box the target presents to
      # an overlay, as its outline does (boxPresentedToOverlays: a viewport keeping a margin presents its
      # plane box)
      badgeTarget = @dragEmbedLockBadgeDeclared.target
      box = badgeTarget.mapRectToScreen badgeTarget.boxPresentedToOverlays()
      inset = WorldWdgt.theme.dragBadgeInset
      @dragEmbedLockBadgeWdgt._applyMoveTo new Point(box.right() - inset - @dragEmbedLockBadgeWdgt.width(), box.top() + inset)
    else if @dragEmbedLockBadgeWdgt?
      @dragEmbedLockBadgeWdgt.fullDestroy()
      @dragEmbedLockBadgeWdgt = undefined

  # THE TOOL'S FEEDBACK reconciled to its declaration (toolFeedbackDeclared), once a cycle before paint, as the drag
  # affordances are (addDragAffordanceWidgets). A widget destroyed with its surface is let go, and so is a declaration
  # whose surface is destroyed. With no declaration, or its surface attached to neither me nor the hand (isOrphan:
  # closed, filed in the bin or on the shelf), the widget goes; else it is
  # made if absent, stands as the surface's front child (raised again when a child came in front of it), and shows
  # the declaration (ToolFeedbackWdgt.showFeedback, which does nothing for the declaration it shows at the surface
  # bounds it laid it for). The widget lives from the first cycle a declaration stands to the first that finds none
  # (a hover's stay over the drawing, a stroke's preview): it serves every move between, never made per move or per
  # cycle.
  # The declaration's paint is a person's tool's code as much as a stock tool's (a MarkWdgt subclass made from a
  # paint tool cell), laid here outside the repaint: a throw from it is a paint error like any other (notePaintError:
  # reported, in the log next cycle), and the feedback goes, declaration and widget, so the cycle goes on.
  reconcileToolFeedback: ->
    @toolFeedbackWdgt = undefined  if @toolFeedbackWdgt?.destroyed
    @toolFeedbackDeclared = undefined  if @toolFeedbackDeclared?.surface.destroyed
    declared = @toolFeedbackDeclared
    unless declared? and !declared.surface.isOrphan()
      @toolFeedbackWdgt?.fullDestroy()
      @toolFeedbackWdgt = undefined
      return
    @toolFeedbackWdgt ?= new ToolFeedbackWdgt
    unless @toolFeedbackWdgt.parent is declared.surface and @toolFeedbackWdgt.isLastChild()
      declared.surface.add @toolFeedbackWdgt
    try
      @toolFeedbackWdgt.showFeedback declared
    catch err
      @notePaintError err
      @toolFeedbackDeclared = undefined
      @toolFeedbackWdgt.fullDestroy()
      @toolFeedbackWdgt = undefined
    return

  # THE TOOLTIP reconciled to its declaration (toolTipDeclared), once a cycle before paint, as the drag affordances
  # and the tool's feedback are. A tip destroyed under me (a sweep of my children) is let go. The tip that shows
  # something else than what is declared -- nothing declared, another widget, other words -- goes; then, where one
  # is declared, it is made if absent (opened by its raiser, marked my overlay first: the pointer never lands on
  # it, a copy or a save leaves it out, a raised window stays under it) and stood by its raiser, which moves it
  # only when the raiser moved. So the tip lives from the first cycle its declaration stands to the first that
  # finds it gone or changed, never made per cycle, and there is never a second.
  #   The declaration is this cycle's: the hand's re-sync writes it right after the geometry settle, from the
  # widgets under the pointer as they stand, so its host is in my tree.
  reconcileToolTip: ->
    @toolTipWdgt = undefined  if @toolTipWdgt?.destroyed
    declared = @toolTipDeclared
    if @toolTipWdgt? and not (declared? and @toolTipWdgt.showsWhatIsDeclared declared)
      @toolTipWdgt.fullDestroy()
      @toolTipWdgt = undefined
    return  unless declared?
    if @toolTipWdgt?
      @toolTipWdgt.standByMyRaiser()
    else
      @toolTipWdgt = new ToolTipWdgt declared.contents, widgetInvokingThis: declared.host
      @toolTipWdgt._ephemeralOverlay = true
      @toolTipWdgt.openOnTheWorld()
    return

  #: focus and selection

  # THE ONE WRITE OF THE EDITOR FOCUS (editorFocusWdgt). The pointer's click and drop sites
  # (ActivePointerWdgt), a dying widget taking itself out of the focus (Widget._destroyNoSettle) and
  # the error-recovery reset (_softResetWorld) all come through here, so a change is ANNOUNCED
  # whichever of them made it: a markNonValueChange of mine (the focus is not my VALUE), heard by
  # every toolbar (ToolbarWdgt subscribes to me, firesOnAnyChange) and drained by the cycle's
  # dataflow station, ahead of layout and paint -- so what the text tools show is a function of the
  # event stream, with no timer. DARK while nothing subscribes. Settles nothing, so it is safe inside
  # a pass (the destroy core runs under layout flushes).
  #   A TOP-LEVEL WINDOW IS FOCUSED, NEVER SELECTED (focus-and-selection plan D11). A write naming
  # one -- a frame standing on my desktop (FrameWdgt.isTopLevelWindow), or the transform island it
  # rides tilted (_frameSeenThroughIslands) -- changes nothing: the selection stays where it was.
  # Focus is for the window the user works IN (isFocusedFrame, derived from z-order), the selection
  # for the thing they work ON: dropping a window after a move, or clicking its own body (its border,
  # its grip strip, its page gutter), raises and focuses it and leaves selected the paragraph or the
  # item the tools act on. This is no ancestry opt-out: everything INSIDE the window stays
  # selectable, and a window NESTED as content (a card -- a Docs Maker dropped into a document) is
  # an item like any other, selectable and never focused. One case clears the selection instead:
  # the window named IS the selection (itself, or the island it rides) -- it was selected as a
  # nested item and has just come to stand on my desktop, carried out of its container, so it is
  # selected no more, and the clear goes through this same write, announced like any change.
  # undefined (a clear) and I (a click on the bare desktop, which selects nothing) pass through. The
  # rule sits HERE, at the one write, rather than at the sites that call it, so every path that
  # writes the focus, present and future, obeys it by construction; a window that comes to stand on
  # my desktop with no write at all is covered where the selection is read (_widgetTheFocusSelects).
  #   A WIDGET FOCUSED AS A WHOLE takes a write naming any part of it (_focusedAsAWholeAround,
  # applied first): a click on a spreadsheet's cell focuses the spreadsheet.
  _setEditorFocusNoSettle: (aWdgt) ->
    aWdgt = @_focusedAsAWholeAround aWdgt if aWdgt?
    frame = @_frameSeenThroughIslands aWdgt if aWdgt?
    if frame?.isTopLevelWindow()
      return unless @editorFocusWdgt? and @_frameSeenThroughIslands(@editorFocusWdgt) is frame
      aWdgt = undefined
    return if aWdgt is @editorFocusWdgt
    @editorFocusWdgt = aWdgt
    @dataflow?.markNonValueChange @
    return

  # The widget a write naming `aWdgt` focuses: the nearest of aWdgt and its ancestors that is FOCUSED
  # AS A WHOLE (answers focusesAsAWhole), else aWdgt itself. A spreadsheet answers it: a click on a
  # cell, a header, its formula bar or a widget hosted in a cell focuses the SHEET, whose selection
  # is what the editing tools act on (SimpleSpreadsheetWdgt.textStyleSubject) — never the label the
  # click happened to hit. A press on one of its scroll bars names no focus at all: a host's bar is
  # chrome excluded from editor-focus tracking (SliderWdgt.excludedFromEditorFocusTracking), so the
  # hand writes nothing and the focus stays where it was — a bar scrolls without focusing, as the
  # wheel and a window's title strip do. Like the top-level-window rule beside it, it sits in the
  # one write, so every path that names a focus obeys it.
  _focusedAsAWholeAround: (aWdgt) ->
    w = aWdgt
    while w? and w isnt @
      return w if w.focusesAsAWhole?()
      w = w.parent
    aWdgt

  #: notifications

  # A WIDGET'S STYLE MOVED -- a text's weight, slant, font or alignment (StringWdgt's setters), or
  # whatever a code change may have touched (Widget._codeChangedNoSettle: a person's edit under the
  # widget, or code changed under every widget), or, for a widget focused as a whole, the style it
  # hands the editor's tools (its textStyleSubject) becoming another (a drawing's pending text arriving
  # or leaving: StretchableCanvasWdgt). When that widget is the one being edited I announce it exactly as I announce a
  # new focus, so what mirrors the edited text re-reads it: the widget that is the focus, or one inside
  # the widget FOCUSED AS A WHOLE around it (_focusedAsAWholeAround) that is the focus, which may hand
  # the editor's tools that very text (a drawing hands over its pending text:
  # StretchableCanvasWdgt.textStyleSubject). Any other widget's style is nothing the editor's tools show.
  noteStyleChanged: (aWdgt) ->
    return unless aWdgt is @editorFocusWdgt or @_focusedAsAWholeAround(aWdgt) is @editorFocusWdgt
    @dataflow?.markNonValueChange @
    return

  # A WIDGET'S EDIT MODE FLIPPED -- told by the cores that write the mode (Widget's and
  # ViewportWdgt's enable/disable cores, on the root they stand under), at every flip and only
  # then. Whatever reads a mode may have moved with it, wherever the flip is: what the editing tools
  # act on, when the flip is above the editor focus (editableEditorFocus), and whether a text's
  # editing rows in a menu left open still act, whatever the focus (StringWdgt._editingRowEnablement:
  # the rows read their text's sitsInViewModeContent). A mode is the flipped widget's own, so nothing
  # the text announces carries it, and no reader can tell which flip it hangs on: I announce EVERY
  # flip, exactly as I announce a new focus, and whoever subscribed to me re-reads. One toggle can
  # flip several widgets (a window's page and the stack in it): the announcement is one mark, so
  # each reader re-reads once.
  noteEditModeChanged: ->
    @dataflow?.markNonValueChange @
    return

  # WHAT AN UNDO WOULD DO HAS CHANGED: told by a history when its undo list, or its redo list, comes to hold a step or
  # to hold none (UndoHistory._changing: a text's, a drawing's, a surface's),
  # by a window whose own subject is replaced (ImageWdgt, as its page or its payload is rebuilt; the holder of its
  # page, StretchableWidgetContainerWdgt._reactToChildRemoved, as a fresh page takes the page's place), and by me
  # where a caret is built or torn down (_editTearingAndAddingCaretWith, _stopEditingTearingCaretDownWith): the
  # subject of the undo cells and keys (undoSubject) changes there while the focus stands. A surface whose answers
  # follow where the widgets of its steps stand too (PanelWdgt._stepCanBeTaken) tells nothing of that, whether it is
  # the subject as the focus or as the surface under it: they leave it and come back through generic writes no teller
  # could list, so my station derives its answers instead (_keepEditingOnScreenNoSettle).
  # Nothing the focus announces carries a history's answers: I announce, as I announce a new focus, and every
  # toolbar re-reads (ToolbarWdgt.noteToolStatesChanged), so an Undo or Redo cell shows lit exactly while its
  # subject answers that it can (its row's onlyWhile: CoreCommands). A drawing in the middle of a stroke
  # answers as its history stands and refuses the press until the stroke ends (StretchableCanvasWdgt._undoNoSettle,
  # _redoNoSettle), so there a lit cell's press does nothing. A step that leaves both answers as they were tells no
  # one: the announcement is per flip, never per step.
  noteUndoAnswersChanged: ->
    @dataflow?.markNonValueChange @
    return

  # A STAMP FOR A STEP of a history: my count of steps, one more at each asking, so a later stamp is the greater,
  # whichever history asks (UndoHistory: a step is stamped as it is recorded, taken back and taken again). It says which
  # of two steps is the newer, and nothing else. Started again where my histories go (my teardown).
  stampForAStep: ->
    ++@_stepsStamped

  #: focus and selection

  # THE EDITOR FOCUS THE EDITING TOOLS MAY ACT ON: the focus, or undefined while it sits in content in
  # VIEW mode (the focus's own sitsInViewModeContent, the question a text's menu asks too before it
  # offers its editing rows) -- a paragraph of a document whose window shows the eye, a sheet inside
  # such a document, a text in a stack whose editing is off. Content in view mode refuses restyling
  # whatever toolbar asks, docked or floating: the text and cell tools
  # (the commands' cells: CommandButtonWdgt) take their subject from here, through
  # editorStyleSubject and an alignment's stack branch (_activeStackSpecOfMyFocus), so they do nothing there and
  # show inactive. The focus itself stands: a click in view mode still sets it, and the selection
  # reads it as it is.
  #   WITHIN A WINDOW: a tool standing in a toolbar docked on `hostWindow` works for that window
  # (ToolbarWdgt.hostWindowOf), so it is handed the focus only while the focus is in the window's
  # REACH -- its content or anything inside it (a band is not its host's content). Otherwise,
  # wherever else the focus is, it is handed the WINDOW'S OWN SUBJECT, where the window names one
  # (subjectForToolsWithNoFocusInReach: a drawing's window names its drawing), and else nothing. The
  # window's own subject takes the focus's place FIRST and then meets every refusal below, so a focus
  # in view mode elsewhere does not hide it. With no window (the tool works for the person: its
  # toolbar floats, or it stands in none) the answer is the focus wherever it is.
  #   A FOCUS ON NO SCREEN HANDS OVER NOTHING either: a paragraph filed to the bin, hidden, or standing
  # in a collapsed window keeps the focus (a press in a menu never moves it, and putting a widget away
  # does not clear it), but no tool acts on what the person cannot see; once it shows again, the
  # tools act on it again. A widget the hand carries is on screen, so it still hands itself over.
  #   PUBLIC query. Whatever moves its answer is announced like a new focus, so a tool's look follows
  # it: the station below derives where the focus stands once per cycle.
  editableEditorFocus: (hostWindow) ->
    focus = @editorFocusWdgt
    if hostWindow? and not (focus? and hostWindow.contents?.isAncestorOf focus)
      focus = hostWindow.subjectForToolsWithNoFocusInReach?()
    return undefined unless focus?
    return undefined if focus.sitsInViewModeContent()
    return undefined if focus.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()
    focus

  # THE STYLE THE EDITOR FOCUS HANDS OVER: what the editing tools act on and what mirrors the edited
  # text reads — the focus's textStyleSubject when it has one (a spreadsheet hands over its selected
  # cell's, SheetCellStyle), else the focus itself (a text is its own style). Content in view mode
  # hands over nothing, and neither does a focus outside the `hostWindow` a tool works for, when it
  # works for one (editableEditorFocus), so every tool of the family does nothing there and shows
  # inactive. PUBLIC query; its changes are the ones I announce (a new focus, noteStyleChanged,
  # noteEditModeChanged, and where the focus stands: _keepEditingOnScreenNoSettle).
  editorStyleSubject: (hostWindow) ->
    focus = @editableEditorFocus hostWindow
    focus?.textStyleSubject?() ? focus

  # EDITING FOLLOWS THE SCREEN: the station that keeps the two editing registers -- the caret and the
  # editor focus -- true to what the person can see, run once per cycle by doOneCycle. Widgets leave
  # the screen through generic tree and flag writes that know nothing of editing: a close to the bin,
  # a hide, a collapse, a drag out of a window, a script's reparent. Hooking each of them would be a
  # list no one could keep complete (only a widget's DEATH clears both registers at the event,
  # Widget._destroyNoSettle), so I DERIVE instead, like the focused frame and the selection:
  #   - AN EDIT ENDS when its text is on no screen (surelyNotShowingUp…: in the bin, hidden, in a
  #     collapsed window). Its caret is no child of the text but of the text's container, so it would
  #     stay blinking where the text was, and keys would still edit what the person cannot see. Ended
  #     as a death ends it (_stopEditingNoSettle: stopped, not accepted); the focus stays, so the text
  #     is selected again once it shows, and a click goes back to typing. A text the hand carries is
  #     on screen, so its edit goes on.
  #   - WHERE THE FOCUS STANDS IS ANNOUNCED. What the editing tools may act on (editableEditorFocus)
  #     is a function of the focus, of every widget above it (which window's reach holds it, whose
  #     content is in view mode) and of their flags (edit mode, visibility, collapse). A new focus is
  #     announced by its one write, and a mode flip above it by the cores that write the mode
  #     (noteEditModeChanged); for the rest, I read the focus with every widget above it, and whether
  #     the tools may act on it, and when that differs from my last look (_focusChainSeen,
  #     _focusEditableSeen) I announce it like a new focus. Every toolbar then re-reads
  #     (ToolbarWdgt.noteToolStatesChanged), so a tool's LOOK follows its answer: a tool that refuses
  #     its press never shows lit.
  #   - WHAT AN UNDO WOULD DO IS ANNOUNCED for a surface, which tells nothing: its undo answers
  #     follow where the widgets of its history stand (noteUndoAnswersChanged says why), and they leave
  #     it and come back through generic writes only I see -- the bin emptied (a yes in its "Empty
  #     bin…" menu), a program's add of one to another widget. So every cycle I read what the
  #     subject of an undo with no window answers to canUndo, and the subject of a redo to canRedo
  #     (undoSubject, redoSubject: the ones the undo keys and a floating toolbar's cells act on, by the
  #     newest step in the focus's reach; _undoAnswersSeen), and announce a flip, as for the focus: an
  #     Undo or Redo cell that would refuse its press never shows lit. A toolbar docked
  #     on a window that names its own subject (subjectForToolsWithNoFocusInReach) reads that subject
  #     while the focus is out of the window's reach, and I do not: it hears only the tells, which
  #     today reach it from the Draw window's drawing.
  # Run just before the dataflow station, so the toolbars re-read in the cycle that moved the focus,
  # ahead of layout and paint; the ended edit's caret leaves a layout for this cycle's flush, a
  # deferral DECLARED as such (_deferredSettleDeclare), as the focused-frame station declares its own.
  # What I read each cycle: whether the caret's text shows, one walk up from the focus, whether the
  # tools may act on the focus (editableEditorFocus), and the answers of the undo's subject and of the
  # redo's (undoSubject, redoSubject: each, with no caret live, asks editableEditorFocus once more and
  # walks the widgets standing on the focus's page once, UndoHistory.keepersInReachOf).
  _keepEditingOnScreenNoSettle: ->
    if @caret?.target.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()
      @_deferredSettleDeclare => @_stopEditingNoSettle()
    chain = @editorFocusWdgt?.allParentsBottomToTop() ? []
    editable = @editableEditorFocus()?
    undoAnswers = "#{@undoSubject()?.canUndo() is true} #{@redoSubject()?.canRedo() is true}"
    seen = @_focusChainSeen ? []
    return if editable is @_focusEditableSeen and undoAnswers is @_undoAnswersSeen and chain.length is seen.length and chain.every (each, i) -> each is seen[i]
    @_focusChainSeen = chain
    @_focusEditableSeen = editable
    @_undoAnswersSeen = undoAnswers
    @dataflow?.markNonValueChange @
    return

  # The widget the editor-focus selection outline frames (§5.D D-3, decisions D18/D21), or undefined.
  # editorFocusWdgt is the sticky focus POINTER (the last content clicked/dropped), read first as the
  # widget it SELECTS (_widgetTheFocusSelects: never the desktop, a top-level window, a detached widget
  # or a widget a caret is in); this narrows that to a SELECTED op-target within an active editing
  # context, so the outline frames "this is what an op will act on":
  #   CITIZEN   — an edit-capable widget (providesAmenitiesForEditing) with its edit toggle on
  #               (isInEditMode: a window answers its content's mode), when the focus leaf IS the panel.
  #   SELECTED  — (D21) a widget SELECTED inside an editable container that is in edit mode, e.g. a clock
  #     ITEM      or image dropped into a document: it has no "edit mode" of its own, but ops (alignment,
  #               …) target it, so it shows the same outline. It must have an editing-amenities ANCESTOR
  #               (excluding the world) — a bare selection on the desktop is NOT framed (the world is an
  #               editable panel but is not an "editor" holding selected items).
  #   A KEPT MARK ON THE DESKTOP, the one desktop selection framed: a floating colour band's swatch or size
  #               dot recolours or re-cuts the mark the focus names (editableEditorFocus), so its ring,
  #               which the desktop paints outside its box (hostOfMySelectionRing), says what the band
  #               will change.
  # NEVER content in VIEW mode (Widget.sitsInViewModeContent, the question every edit asks): the
  # outline frames what an op may act on, and in view mode none may.
  # NEVER a desktop icon: an icon shows its selection in its own look, not in the ring (the SELECTED
  # ICON, isSelectedIcon), so a holder in a folder window or a document -- an item of an editable
  # container in edit mode, which the walk below would otherwise frame -- wears no ring.
  _widgetBeingEdited: ->
    focus = @_widgetTheFocusSelects()
    return undefined unless focus?
    return undefined if focus.isDesktopIcon?()
    # a focus that shows its own selection wears no outline round it, whatever its containers say:
    # one FOCUSED AS A WHOLE, whose selection is a part of it or is all of it (a spreadsheet rings its
    # selected cell; a drawing's canvas is the drawing it edits), and one that EXPLICITLY opts out of
    # editing amenities (a list's rows panel)
    return undefined if focus.focusesAsAWhole?() or focus.providesAmenitiesForEditing is false
    # content in VIEW mode is selected for no editing: the one question every edit asks
    # (Widget.sitsInViewModeContent), so the outline never frames what the tools refuse -- however
    # near a holder that keeps its own flag on (a drawing's canvas, a bare slide panel) stands
    return undefined if focus.sitsInViewModeContent()
    if focus.providesAmenitiesForEditing and focus.isInEditMode()
      return focus
    # a kept mark standing on the desktop names the desktop the host of its ring: framed, though the walk
    # below stops before the desktop
    return focus if focus.hostOfMySelectionRing?() is @
    # SELECTED ITEM (D21): frame focus when it sits inside an EDITABLE container (the early return above
    # has already refused view-mode content, so the container's own flag is not asked: the focus is in
    # edit mode, by the mode around it or by a fixed one between, a folder or the bin, that bounds it).
    # Walk to the nearest container that has an OPINION on editing amenities, stopping BEFORE the world
    # (a desktop selection is not "in an editor"):
    #   amenities === true  → frame focus.
    #   amenities === false → STOP, no frame: a container that EXPLICITLY opts out manages its own
    #                         selection UI (a list's rows panel plates its selected row, a sheet's
    #                         cells panel stands in a sheet that rings its selected cell), so a
    #                         second outline would just be clutter.
    #   undefined (no opinion, the Widget default) → keep walking up.
    container = focus.parent
    while container? and container isnt @
      if container.providesAmenitiesForEditing is true
        return focus
      if container.providesAmenitiesForEditing is false
        return undefined
      container = container.parent
    undefined

  # The widget the editor focus SELECTS -- the UNIT a selection names -- or undefined: the ONE reading
  # of editorFocusWdgt that both selection looks start from, the ring (_widgetBeingEdited) and a
  # desktop icon's own (the SELECTED ICON, _updateEditorSelectionOverlay), so the two can never
  # disagree about what is selected.
  # Stale-pointer guarded (belt to D2b's destroy-time clear): the focus must still be attached here.
  # NEVER a widget a CARET is in — the caret's target is the focus or a widget inside it (a text being
  # typed into, a text field whose text is being edited, a desktop icon's caption being renamed): the
  # accent caret already says "focus", so a selected look on it as well would say it twice. That is
  # decided here, in the walk, and not when a look paints, because this answer is what
  # _updateEditorSelectionOverlay caches and compares each cycle: a caret coming or going changes it,
  # and that change is what repaints the widget with its selected look or without it. Once the caret
  # goes (Escape, or an accept), the focus is selected again.
  _widgetTheFocusSelects: ->
    focus = @editorFocusWdgt
    return undefined unless focus?
    # Never the desktop itself: a click on empty desktop sets editorFocusWdgt = world (the world is not
    # editor-focus-excluded), and the world is a PanelWdgt with editing enabled, so the ring's citizen
    # branch would otherwise outline the WHOLE screen. A click on the bare desktop selects nothing.
    return undefined if focus is @
    return undefined unless focus.root() is @
    # D11: a top-level window, or the island it rides, is focused, never selected
    return undefined if @_frameSeenThroughIslands(focus)?.isTopLevelWindow()
    # A transform ISLAND (the sugar wrapper setRotationDegrees / setScaleFactor materialises, or an explicit
    # TransformFrameWdgt) is structural chrome around content -- never editor content ITSELF. A MOVE of a
    # tilted widget makes the island the focus (a click INTO the content focuses the content directly), and
    # the island is a PanelWdgt with editing enabled, so the ring's citizen branch would frame the ISLAND --
    # drawing an AXIS-ALIGNED box around the island's own (un-rotated) bounds (the rotation lives in its
    # transformSpec, not its @bounds). Resolve to the wrapped CONTENT instead: it draws its frame WARPED
    # inside the island buffer, so a tilted editor is framed exactly like the non-tilted one, and a tilted
    # icon dropped after a move is selected like an untilted one. Loop for nested islands
    # (rotate-then-scale can wrap twice); an empty wrapper resolves to undefined. A viewport keeping a
    # margin answers the same capability (ViewportWdgt.resolvesEditorSelectionToContent): a click in
    # its margin makes it the focus, and selecting it selects its plane, its first such child, as a
    # click on the plane's empty area does.
    while focus.resolvesEditorSelectionToContent?()
      focus = focus.childrenNotHandlesNorCarets()?[0]
      return undefined unless focus?
    # A list ROW (MenuItemWdgt; a menu's rows are chrome and never selected) is the selectable UNIT, and
    # it is FULL-WIDTH in its list; but a click lands on its tight LABEL child (the deepest widget).
    # Resolve the label up to the row so the selection frame hugs the whole entry, not the label's text
    # bounds (owner: a tight-text frame is visual noise).
    # A desktop icon is a unit the same way: a click on its caption's text, or on a glyph that takes the
    # pointer, selects the icon (WidgetHolderWithCaptionWdgt.absorbsDescendantEditorSelection).
    if focus.parent?.absorbsDescendantEditorSelection?()
      focus = focus.parent
    # a caret in the focus or in a widget inside it: the caret says "focus" by itself (see above)
    caretTarget = @caret?.target
    return undefined if caretTarget? and focus.isAncestorOf caretTarget
    focus

  # Recompute, once per cycle just before paint, which widget is generically SELECTED for editing
  # (_widgetBeingEdited, §5.D D-3/D21) and cache it for the per-widget paint-time selection overlay
  # (Widget._drawSelectionOverlay) -- together with the HOST that paints its ring instead
  # (_editorSelectionRingHostOf): the window, when the selected widget fills a page whose window's
  # gutter holds the ring, the viewport, when the selected widget is its plane, or the panel a
  # selected kept mark stands on -- and the box of that ring (hostedSelectionRingBox, told the
  # selected widget: a window and a viewport host one ring each, a panel the ring of whichever of
  # its marks is selected). On a CHANGE of the widget or the host (retarget, on/off, or
  # the ring passing to or from a host) invalidate BOTH the old and new widgets, so their paint
  # (hence the after-subtree overlay draw, or its absence) re-runs and the damage-rect repaint
  # clears the old outline / draws the new one -- and tell the old and new
  # ring hosts through their public notification, since a ring in a window's gutter or a viewport's
  # margin lies outside the selected widget's box, where that widget's repaint cannot reach. A
  # panel's ring round a kept mark is the exception: it is part of what the MARK's place shows to the
  # damage machinery (MarkWdgt.drawnAreaAround, read as the flush turns this cycle's marks into rects,
  # after this pass), so the mark's own invalidation repaints its place and its ring alone, and the
  # panel, told, does nothing (PanelWdgt.noteHostedSelectionRingChanged). A MOVING target needs no
  # handling here: moving a widget already invalidates it, so its overlay follows for free (unlike the
  # old reconciler, which had to re-bounds); a window that moves or resizes repaints its whole box,
  # ring included. What a moving widget cannot cover is a ring that moves while its host stays put --
  # a band floated out of the window, docked into it or collapsed changes the page's box inside an
  # unchanged window, and the page's own damage misses the ring's top and left sides -- so a change of
  # the ring's box alone, with the same widget and host, tells that host and nothing else: its
  # whole-box repaint clears the old ring and paints the new one. A mark moved, resized or re-cut on
  # its panel invalidates itself, its ring with it. A mark carried off, binned or destroyed is
  # selected no more (_widgetTheFocusSelects: not in my tree): its own damage as it left erased the
  # place its last paint recorded, its ring included.
  #   The same pass caches the SELECTED ICON: the widget the focus selects (_widgetTheFocusSelects)
  # when it is a desktop icon (isDesktopIcon), else undefined -- so none while a caret is in its
  # caption (a rename). On a change it invalidates the old icon (on a screen or off it, unless destroyed)
  # and the new one, whole subtree, since its caption's ink changes with its border and plate and the
  # caption is its child, which may stand outside its box (WidgetHolderWithCaptionWdgt).
  # PULL, not push (D-3-iii): the target is recomputed here, never wired into the focus-set sites. Same
  # doOneCycle slot the old addEditorFocusIndicatorWidget reconciler ran in.
  _updateEditorSelectionOverlay: ->
    selection = @_widgetTheFocusSelects()
    icon = if selection?.isDesktopIcon?() then selection else undefined
    unless icon is @_selectedIcon
      previousIcon = @_selectedIcon
      @_selectedIcon = icon
      # off the screen too, for the picture the island turning it keeps, as the previous widget below is
      # cross-invalidation-sanctioned: selection-overlay reconciler — PULL model (D-3-iii), no method
      # ever runs on the old/new icon in which it could self-invalidate
      previousIcon._fullChanged() if previousIcon? and !previousIcon.destroyed
      # cross-invalidation-sanctioned: selection-overlay reconciler (see above)
      icon?._fullChanged()
    target = @_widgetBeingEdited()
    host = @_editorSelectionRingHostOf target
    ringBox = host?.hostedSelectionRingBox target
    sameRingBox = if ringBox? then ringBox.equals(@_editorSelectionRingBox) else !@_editorSelectionRingBox?
    return if target is @_editorSelectedWidget and host is @_editorSelectionRingHost and sameRingBox
    previous = @_editorSelectedWidget
    previousHost = @_editorSelectionRingHost
    @_editorSelectedWidget = target
    @_editorSelectionRingHost = host
    @_editorSelectionRingBox = ringBox
    # only the ring's box moved (the same widget selected, the same host painting its ring): the
    # selected widget draws nothing either way, so only the host is told
    if target is previous and host is previousHost
      host.noteHostedSelectionRingChanged()
      return
    # A previous widget is invalidated wherever it is, unless destroyed (its region was invalidated as it died): in
    # the world, on the hand, which paints it again only when it moves, and off the screen too. One resting in the
    # bin left no ring on the screen, but the island turning it keeps its own picture of it, ring included, and would
    # show that ring again as it came back (an undo's redo on a turned page): the flush tells the buffers above a
    # widget that is not showing (Widget.markOnTheBuffersAboveMe), and off any island does nothing.
    # cross-invalidation-sanctioned: selection-overlay reconciler — PULL model (D-3-iii), no
    # method ever runs on the old/new target in which it could self-invalidate
    previous._changed() if previous? and !previous.destroyed
    # cross-invalidation-sanctioned: selection-overlay reconciler (see above)
    target?._changed()
    # the same rule for the hosts painting a ring outside the selected widget (a window in its gutter,
    # a viewport in its margin or at its box, a panel round a mark on it, whose mark's damage above
    # already covers it): an old one still on a screen clears the ring it painted, a new one paints it,
    # and one that keeps the ring repaints it where its box has moved to
    previousHost.noteHostedSelectionRingChanged() if previousHost? and previousHost isnt host and !previousHost.isOrphan()
    host?.noteHostedSelectionRingChanged() if host isnt previousHost or !sameRingBox

  # The host that paints `target`'s selection ring outside it, or undefined. Only the NEAREST ancestor
  # of `target` that answers the host question is asked (hostsSelectionRingOf, through ?(): a window,
  # FrameWdgt, or a viewport, ViewportWdgt): a widget filling a frame nested in a page fills that
  # frame's page, never the outer one, a widget in a docked band answers to its band, and a widget on
  # a viewport's plane answers to that viewport, which hosts its plane's ring alone. Where it hosts no
  # ring, `target` may name its own host (hostOfMySelectionRing, through ?()): a kept mark names the
  # panel it stands on -- a page, the desktop, a folder's panel, a viewport's plane -- which paints its
  # ring outside its box (MarkWdgt, PanelWdgt) -- asked after the ancestors, so a mark filling a window's
  # page keeps the ring that window paints in its gutter, where its page, cutting the ring at its own
  # box, would show none of it.
  _editorSelectionRingHostOf: (target) ->
    return undefined unless target?
    host = target.parent
    host = host.parent while host? and !host.hostsSelectionRingOf?
    return host  if host?.hostsSelectionRingOf target
    target.hostOfMySelectionRing?()

  # Is w the widget generically selected for editing this cycle? PUBLIC query (called cross-object from
  # any widget's Widget._showsSelectionOverlay, like the spreadsheet's public isSelectedAddress): an O(1)
  # identity check against the once-per-cycle cache, so the per-widget paint never walks the tree (that is
  # _widgetBeingEdited, run once above).
  isEditorSelected: (w) ->
    w is @_editorSelectedWidget

  # Is `aHolder` the SELECTED ICON this cycle? PUBLIC query, read at paint time by the icon's own look
  # (DesktopIconAppearance: its tile's border and its plate; WidgetHolderWithCaptionWdgt.inkForChildText:
  # its caption's ink): an O(1) identity check against the once-per-cycle cache, like isEditorSelected.
  isSelectedIcon: (aHolder) ->
    aHolder? and aHolder is @_selectedIcon

  # The host painting the selected widget's ring this cycle -- a window in its page gutter, a viewport
  # in its margin or at its box, a panel round a kept mark on it -- or undefined (no selection, or a
  # ring the selected widget paints inside itself). PUBLIC query, read at paint time: by that host,
  # which then paints the ring (FrameWdgt.paintIntoAreaOrBlitFromBackBuffer,
  # ViewportWdgt._drawSelectionOverlay, PanelWdgt._paintMyChildrenFrom), and by the
  # selected widget, which then paints none (Widget._paintEditorSelectionOverlayIfSelected). A read
  # of the once-per-cycle cache, like isEditorSelected.
  editorSelectionRingHost: ->
    @_editorSelectionRingHost

  # THE FOCUSED FRAME, derived: a PURE query over z-order, read once per cycle by the station below
  # (focus-and-selection plan D1, D2).
  #   - A persistent frame the hand carries -- directly, or as the frame of a carried transform island
  #     -- is focused for the whole carry (D2): the press that took hold of it raised it first, so focus
  #     stays with it rather than passing to the window behind for the length of the drag.
  #   - Otherwise the FRONTMOST visible top-level window: the first of the desktop's windows (windows, the
  #     front one first, each seen through a transform island that wraps it) that shows.
  #   - Neither: undefined, and nothing is focused.
  _deriveFocusedFrame: ->
    for carried in (@hand?.children ? [])
      frame = @_frameSeenThroughIslands carried
      return frame if frame?.isPersistent()
    for frame in @windows()
      return frame if frame.visibleBasedOnIsVisibleProperty()
    undefined

  # The frame `aWdgt` is, or the frame a transform island `aWdgt` wraps as its sole content (through
  # nested islands, each the sole content of the one around it); undefined for anything else. An
  # island is recognised as it is in _widgetTheFocusSelects, by the capability it answers; a viewport
  # keeping a margin answers it too, and its plane and two bars leave it no sole content, so it wraps
  # no frame.
  _frameSeenThroughIslands: (aWdgt) ->
    figure = @_widgetSeenThroughIslands aWdgt
    return undefined  if figure.resolvesEditorSelectionToContent?()
    if figure.isFrame?() then figure else undefined

  # The widget a person sees where `aWdgt` stands: through each transform island that turns ONE widget, that widget
  # (the island an embed, a turn or a drop wrapped round it: TransformFrameWdgt.resolvesEditorSelectionToContent); an
  # island holding none or several stops the look, and is what is seen. Anything else is itself.
  _widgetSeenThroughIslands: (aWdgt) ->
    figure = aWdgt
    while figure.resolvesEditorSelectionToContent?()
      onlyContents = figure.childrenNotHandlesNorCarets()
      break unless onlyContents.length is 1
      figure = onlyContents[0]
    figure

  # Is `aFrame` the focused frame this cycle? PUBLIC query (a frame's look asks it of the world:
  # FrameWdgt._frameLook): an O(1) identity check against the station's cache, like isEditorSelected.
  # scripting API
  isFocusedFrame: (aFrame) ->
    aFrame? and aFrame is @_focusedFrame

  # THE FOCUS STATION, run once per cycle by doOneCycle just before the geometry settle (why there:
  # see doOneCycle). It derives the focused frame (_deriveFocusedFrame) and, when that CHANGED, records
  # it, then tells the frame that lost focus and the one that gained it (FrameWdgt.noteFocusChanged):
  # each re-skins what focus changes about it and invalidates itself. A flip that changes a title's
  # weight marks that strip's layout here, out of any pass, for this cycle's flush to settle -- a
  # deferral DECLARED as such (_deferredSettleDeclare), since riding the flush that follows is its
  # whole design and no settle may open inside the station.
  _updateFocusedFrameNoSettle: ->
    focused = @_deriveFocusedFrame()
    return if focused is @_focusedFrame
    previous = @_focusedFrame
    @_focusedFrame = focused
    @_deferredSettleDeclare =>
      previous?.noteFocusChanged()
      focused?.noteFocusChanged()
    return


  #: event handling

  # THE INPUT CLOCK: the time up to which a queued input event is due, the one "now" an input reader may
  # compare an event's time with. With no macro playing it is the start of the current cycle (undefined
  # between two cycles); while a macro plays it is the macro's own due clock
  # (MacroToolkit.inputClockNow), so the events it schedules drain over their own spans of real time and
  # a hold between two of its steps is what the macro wrote, never how long its waits took. A build
  # without the harness part has no toolkit and answers the cycle start.
  inputClockNow: ->
    @macroToolkit?.inputClockNow() ? WorldWdgt.dateOfCurrentCycleStart?.getTime()

  _playQueuedEvents: ->
    try

      dueBy = @inputClockNow()

      for event in @inputEventsQueue
        if !event.time? then console.error "INVARIANT_VIOLATED: a queued input event has no time"

        # this happens when you consume synthetic events: you can inject
        # MANY of them across frames (say, a slow drag across the screen),
        # so you want to consume only the ones that pertain to the current
        # frame and return
        if event.time > dueBy
          @inputEventsQueue.removeEventsUpTo event
          return

        # an event that must wait (a release or a press that would stamp text whose letters are not in
        # yet: InputEvent.waitsBeforeProcessing) stays queued the same way, with every event after it, in
        # order: it is asked again next cycle, and what follows it never overtakes it. A playing
        # macro's due clock is told, and does not run on while the event waits
        # (MacroToolkit.noteInputHeld), so nothing behind it comes due in a burst
        if event.waitsBeforeProcessing()
          @macroToolkit?.noteInputHeld()
          @inputEventsQueue.removeEventsUpTo event
          return

        # Expose THIS event's own timestamp to its handlers (see
        # WorldWdgt.timeOfEventBeingProcessed): the hand's multi-click recognition
        # reads it to forget a stale double/triple-click candidate on an event-time
        # gap, deterministically — rather than depending on a wall-clock setTimeout.
        WorldWdgt.timeOfEventBeingProcessed = event.time

        # currently not handled: DOM virtual keyboard events
        event.processEvent()

    catch err
      # The console hears it here, at the catch. This catch also carries a person's own code that
      # throws (a console's Run, a script shortcut's press), which is why a test that runs such code
      # on purpose declares INPUT_ERROR among the caught errors it expects.
      console.error "INPUT_ERROR: handling an input event threw: " + reportOfThrownValue(err)
      # public-call-sanctioned: createErrorConsole is a public method (macros and rigs build the
      # console with it; its body drives the public setExtent/setBounds and the settling add, which [A]
      # and [G] keep out of a _-form); this discrete error-recovery path consciously pops it outside
      # any pass.
      @_softResetWorld()
      if !@errorConsole? then @createErrorConsole()
      @errorConsole.contents.showUpWithError err

    @inputEventsQueue.clear()

  #: world cycle

  # Batch-FETCH pacing: each waitNextTurn parks its resolving function in the
  # framePacedPromises array and each frame we release one, so a sources-batch
  # <script> load gets a whole frame of network time without causing gitter.
  # This paces FETCHES only -- compiling the fetched sources goes through
  # window.SourceCompileScheduler, drained at END of frame under a time budget
  # (the compile station at the tail of doOneCycle).
  # At the moment using an array is overkill because
  # we only load one batch at a time.
  progressFramePacedActions: ->
    if window.framePacedPromises.length > 0
      resolvingFunction = window.framePacedPromises.shift()
      resolvingFunction.call()

  #: error handling

  _showErrorsHappenedInRepaintingStepInPreviousCycle: ->
    # public-call-sanctioned: createErrorConsole is a public method (macros and rigs build the
    # console with it; its body drives the public setExtent/setBounds and the settling add, which [A]
    # and [G] keep out of a _-form); this discrete error-report path consciously pops it.
    for eachErr in @errorsWhileRepainting
      if !@errorConsole? then @createErrorConsole()
      @errorConsole.contents.showUpWithError eachErr
    # shown, so emptied: here, and only here (notePaintError)
    @errorsWhileRepainting = []

  # Shows IN THE WORLD the layout errors stashed during the previous cycle's recalculateLayouts
  # flush (see the catch in __reLayoutOneSettleNode, which has already written each one's
  # console line). Runs at cycle start, OUTSIDE the flush, so building the error console via
  # the public setters is safe here. (task #18)
  _showLayoutErrorsFromPreviousCycle: ->
    if @layoutErrorsToReport.length == 0 then return
    errorsToShow = @layoutErrorsToReport
    @layoutErrorsToReport = []
    # We run at cycle start, OUTSIDE the recalculateLayouts flush, so the operations that were
    # unsafe in the catch are safe here: _softResetWorld (its hand.drop -> add may flush) and
    # createErrorConsole (public setters). This is the deferred tail of that catch. (task #18)
    @_softResetWorld()
    for eachErr in errorsToShow
      # public-call-sanctioned: createErrorConsole is a public method (macros and rigs build the
      # console with it; its body drives the public setExtent/setBounds and the settling add, which [A]
      # and [G] keep out of a _-form); this discrete error-report path consciously pops it.
      if !@errorConsole? then @createErrorConsole()
      @errorConsole.contents.showUpWithError eachErr


  #: world cycle

  _updateTimeReferences: ->
    WorldWdgt.dateOfCurrentCycleStart = new Date
    if !WorldWdgt.dateOfPreviousCycleStart?
      WorldWdgt.dateOfPreviousCycleStart = new Date WorldWdgt.dateOfCurrentCycleStart.getTime() - 30

    # macro playback pacing — @macroToolkit only exists where the macro family ships
    # (WorldWdgt's constructor builds it behind `if MacroToolkit?`)
    if @macroToolkit?
      if !@macroToolkit.msSinceLastExecutedMacroStep?
        @macroToolkit.msSinceLastExecutedMacroStep = 0
      else
        @macroToolkit.msSinceLastExecutedMacroStep += WorldWdgt.dateOfCurrentCycleStart.getTime() - WorldWdgt.dateOfPreviousCycleStart.getTime()

  doOneCycle: ->
    # for the end-of-frame compile station only -- a local, deliberately not a
    # static: nothing for the resetWorld completeness audit to track
    cycleStartPerfMs = performance.now()

    @_updateTimeReferences()

    @_showErrorsHappenedInRepaintingStepInPreviousCycle()
    @_showLayoutErrorsFromPreviousCycle()

    @macroToolkit?.progressOnMacroSteps()

    @_playQueuedEvents()

    # THE DISSOLUTION SEAM. resetWorld can run from EITHER of the two stations that hand control to
    # user/test code — a queued event's menu action (just above), or the start step every
    # SystemTest opens with (just below) — and it DESTROYS this world and hands the page to its
    # replacement. Everything after this point in the cycle belongs to that replacement: this world
    # has no tree, no hand and no listeners left, and the animation pump gives the new world a whole
    # cycle of its own at the next frame, so nothing is skipped, only re-aimed.
    # ⚠ The concrete hazard is not theoretical: the stations below include
    # @hand.reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges(), and dissolution has
    # destroyed the hand and cleared the field.
    # The FRAME still has to close out, though — that bookkeeping is the page's, not this world's.
    return @_closeCycleBookkeepingNoSettle cycleStartPerfMs  if @_dissolved

    # takes the playing test's next start step when its time has come, and ends the test once its
    # macro is done (AutomatorPlayer.advanceTestPlaying)
    if aTestIsPlaying()
      @automator.player.advanceTestPlaying()

    # the second half of the dissolution seam above: a reset reached from a test's start step
    # lands here instead. Same reasoning, same close-out.
    return @_closeCycleBookkeepingNoSettle cycleStartPerfMs  if @_dissolved

    # paces the FETCHING of coffeescript source batches, one per frame (early in
    # the cycle so a fetch gets the whole frame of network time); compiling them
    # happens at the end-of-frame compile station below
    @progressFramePacedActions()
    
    @_runChildrensStepFunction()
    # Keep editing true to the screen once an event, a step or a macro has put a widget away (a close,
    # a hide, a collapse, a drag out of a window): an edit whose text left the screen ends, and where
    # the editor focus stands is announced. HERE, after every event and step and just ahead of the
    # dataflow station, so the toolbars re-read in this cycle.
    @_keepEditingOnScreenNoSettle()
    # Drain the dataflow engine's stale pool (spec docs/specs/dataflow-engine-spec.md §4.1). Two
    # deliberately-parallel drain stations sit here: recalculateDataflow settles VALUES,
    # recalculateLayouts settles GEOMETRY. Placed AFTER stepping so this frame's time-source ticks
    # join this frame's batch, and BEFORE recalculateLayouts so sink applications feed this frame's
    # geometry settle and paint (running after layouts would reintroduce the one-cadence-lag bug
    # class). The coupling is ONE-WAY: dataflow may dirty layout; layout must never mark dataflow
    # stale. Dark-cheap — early-returns on an empty stale pool.
    @dataflow.recalculateDataflow()
    # Drain the pending storage sort (bin/shelf eager sorting, StorageSorter):
    # reachability events mark, this station classifies ONCE and moves misplaced
    # residents between the bin and the shelf. AFTER dataflow (unrelated pools),
    # BEFORE recalculateLayouts: a move may dirty real layout when a bin window
    # is open, and that must feed THIS frame's geometry settle (the
    # recalculateDataflow station precedent above). Dark-cheap when nothing is
    # pending.
    @storageSorter.drainPendingSort()
    # Drain the pending fractional-bookkeeping seeds (the __add seed; stretch-fractional
    # auto-bookkeeping arc): bookkeeping-only writes, no geometry mutation, so it sits with
    # the other drain stations BEFORE the geometry settle. Dark-cheap when empty.
    @_drainPendingFractionalBookkeepingSeeds()
    # Decide the FOCUSED FRAME. Focus is a pure function of z-order, so it is read HERE, at the cycle's
    # fixed point, once every event, step and drain above has reordered my children: a snapshot load
    # adds its windows one by one, each the last at its own add, and only the final order says which
    # is frontmost. It precedes the geometry settle because a focus flip can change a title's weight,
    # and a title's weight is a layout input (a bolder title is a wider one, and whether a title shows
    # at all is decided at its strip's arrange): this cycle's flush lays the flipped strip out before
    # anything paints it.
    @_updateFocusedFrameNoSettle()
    @recalculateLayouts()
    # Hover re-sync AFTER the flush: re-derive the widgets-under-(stationary)-pointer set against the
    # frame's SETTLED geometry -- the same fixed point paint reads -- so hover never lags geometry within
    # a painted frame (pre-swap it read pre-flush bounds, one stage too early; deferred-settle drag geometry
    # was still unapplied). Handlers fired here write paint-layer state and at most SELF-SETTLING
    # mutations, so the world is settled again before _repaintDamagedRects; a careless
    # (off-settle) push from a hover handler would be caught by the end-of-cycle capstone gate.
    # See docs/archive/hover-resync-after-flush-plan.md.
    @hand.reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges()
    # Re-derive fractional bookkeeping for handle-gestured widgets against the SETTLED
    # geometry (bookkeeping-only writes, no geometry mutation -- see the drain method).
    @_drainPendingFractionalReRecords()

    # (There is no caret scroll-follow step here any more: a caret MOVE settles its scroll-follow IN-PLACE,
    # during the event that moved it -- a discrete click/arrow move self-settles (CaretWdgt.gotoSlot), and a
    # typing/delete/paste advance settles at its editing handler's tail (CaretWdgt._settleScrollFollow).
    # The caret enqueues itself (CaretWdgt._requestScrollFollow) and its _reLayout runs the follow in-line with
    # every other widget, but it is drained by that in-place per-event settle, NOT this end-of-cycle
    # flush (the caret is discrete, not a deferred-settle stream). So the cycle is purely process events fixing layouts
    # step by step -> fix deferred-settle layouts -> re-sync hover to settled geometry -> paint, with NO caret
    # special-case and paint still read-only. A
    # plain wheel/scroll does not move the caret, so the panel still chases it only when the caret MOVES. Cf. the
    # paint-time-caret-resync arc, which first moved this work out of the paint pass into a post-flush step; the
    # Option-C arc folded it into the flush; this arc folds it into the per-event in-place settle.)

    @pinouts?.reconcile()
    @_deriveHighlightRecords()
    @_updateEditorSelectionOverlay()
    @addDragAffordanceWidgets()
    @reconcileToolFeedback()
    @reconcileToolTip()
    @hand.reconcilePageCursor()

    # here is where the repainting on screen happens
    @_repaintDamagedRects()

    # END-OF-CYCLE pixel-read seam: deliver pending capture requests (macro screenshots,
    # page-side rig reads) now that this cycle's damage — including any repaint a cache
    # reset requested earlier in the cycle — has been painted. The position IS the contract:
    # delivered one cycle earlier, a read can catch a requested-but-unflushed warm repaint
    # (fuzz-proven at adoption). See MacroToolkit.captureAtEndOfCycle. Guarded like the
    # pump: absent from production.
    @macroToolkit?.drainEndOfCycleCaptures()

    @_closeCycleBookkeepingNoSettle cycleStartPerfMs

  # THE PAGE'S SHARE OF A CYCLE, as opposed to the world's: the source-compile budget drain and the
  # frame clock. It is its own method because a reset DISSOLVES the world half-way through a cycle
  # (see doOneCycle's dissolution seam) and that frame must still close out — none of this is
  # per-world. WorldWdgt.frameCount stamps geometry caches, and dateOfPreviousCycleStart paces macro
  # playback; a frame that silently failed to advance either would stall both.
  _closeCycleBookkeepingNoSettle: (cycleStartPerfMs) ->
    # END-OF-FRAME compile station: budget-drain pending class-source compiles
    # AFTER paint, so a lazy-part load burst spends only the frame time paint
    # left over -- and at least one source per frame regardless. Guarded: on a
    # precompiled boot the world steps before
    # js/src/loading-and-compiling-coffeescript-sources-min.js arrives.
    window.SourceCompileScheduler?.drainAtEndOfCycle cycleStartPerfMs

    WorldWdgt.frameCount++

    WorldWdgt.dateOfPreviousCycleStart = WorldWdgt.dateOfCurrentCycleStart
    WorldWdgt.dateOfCurrentCycleStart = undefined

  #: lifecycle
  _runChildrensStepFunction: ->


    # note that a widget can remove itself while stepping using the
    # Set.delete method. This is fine, because the forEach method
    # is not affected by the removal of elements while iterating.
    #
    # TODO all these set modifications should be immutable...
    @steppingWdgts.forEach (eachSteppingWidget) =>

      # a member off the world and the hand, or banned for a throw, waits (_stepsMember)
      return unless @_stepsMember eachSteppingWidget

      # for objects where @fps is defined, check which ones are due to be stepped
      # and which ones want to wait.
      millisBetweenSteps = Math.round(1000 / eachSteppingWidget.fps)
      timeOfCurrentCycleStart = WorldWdgt.dateOfCurrentCycleStart.getTime()

      if eachSteppingWidget.fps <= 0
        # if fps 0 or negative, then just run as fast as possible,
        # so 0 milliseconds remaining to the next invocation
        millisecondsRemainingToWaitedFrame = 0
      else
        if eachSteppingWidget.synchronisedStepping
          millisecondsRemainingToWaitedFrame = millisBetweenSteps - (timeOfCurrentCycleStart % millisBetweenSteps)
          if eachSteppingWidget.previousMillisecondsRemainingToWaitedFrame != 0 and millisecondsRemainingToWaitedFrame > eachSteppingWidget.previousMillisecondsRemainingToWaitedFrame
            millisecondsRemainingToWaitedFrame = 0
          eachSteppingWidget.previousMillisecondsRemainingToWaitedFrame = millisecondsRemainingToWaitedFrame
        else
          # a RESTORED stepper has no lastTime: the "stepping" membership marker re-adds it
          # here, but lastTime is serialization-transient (a wall-clock instant) and the
          # deserializer's Object.create skips the constructor's Date.now() seed — without
          # this re-seed the subtraction below is NaN, "NaN <= 0" never fires, and the
          # widget silently never steps again (measured: a snapshot-restored fps-5 blinker
          # fired 0 steps while a fresh control fired 12). Treating "now" as its last step
          # is exactly the fresh-construction semantics.
          eachSteppingWidget.lastTime ?= timeOfCurrentCycleStart
          elapsedMilliseconds = timeOfCurrentCycleStart - eachSteppingWidget.lastTime
          millisecondsRemainingToWaitedFrame = millisBetweenSteps - elapsedMilliseconds
      
      # when the firing time comes (or as soon as it's past):
      if millisecondsRemainingToWaitedFrame <= 0
        @_stepWidget eachSteppingWidget

        # Increment "lastTime" by millisBetweenSteps. Two notes:
        # 1) We don't just set it to timeOfCurrentCycleStart so that there is no drifting
        # in running it the next time: we run it the next time as if this time it
        # ran exactly on time.
        # 2) We are going to update "last time" with the loop
        # below. This is because in case the window is not in foreground,
        # requestAnimationFrame doesn't run, so we might skip a number of steps.
        # In such cases, just bring "lastTime" up to speed here.
        # If we don't do that, "skipped" steps would catch up on us and run all
        # in contiguous frames when the window comes to foreground, so the
        # widgets would animate frantically (every frame) catching up on
        # all the steps they missed. We don't want that.
        #
        # while eachSteppingWidget.lastTime + millisBetweenSteps < timeOfCurrentCycleStart
        #   eachSteppingWidget.lastTime += millisBetweenSteps
        #
        # 3) and finally, here is the equivalent of the loop above, but done
        # in one shot using remainders.
        # Again: we are looking for the last "multiple" k such that
        #      lastTime + k * millisBetweenSteps
        # is less than timeOfCurrentCycleStart.

        eachSteppingWidget.lastTime = timeOfCurrentCycleStart - ((timeOfCurrentCycleStart - eachSteppingWidget.lastTime) % millisBetweenSteps)



  # A widget whose step THROWS is banned from stepping, its error shown once -- the step twin of a widget whose paint
  # throws, which is hidden (_hideOffendingWidget). Stepped on, it would throw, and soft-reset the world (the hand's
  # carry and hover, any drag), on every frame it is due, and nothing could be dragged. Like a hidden one, it gets
  # another chance when code changes (_giveBannedWidgetsAnotherChance).
  _stepWidget: (whichWidget) ->
    try
      whichWidget.step()
    catch err
      @widgetsGivingErrorWhileStepping.push whichWidget
      # the console hears it here, at the catch, as the error log does just below
      console.error "STEP_ERROR: a widget's step threw: " + reportOfThrownValue(err)
      # public-call-sanctioned: createErrorConsole is a public method (macros and rigs build the
      # console with it; its body drives the public setExtent/setBounds and the settling add, which [A]
      # and [G] keep out of a _-form); this discrete error-recovery path consciously pops it outside
      # any pass.
      @_softResetWorld()
      if !@errorConsole? then @createErrorConsole()
      @errorConsole.contents.showUpWithError err

  #: geometry

  stretchWorldToFillEntirePage: ->
    # once you call this, the world will forever take the whole page
    @automaticallyAdjustToFillEntireBrowserAlsoOnResize = true
    pos = @getCanvasPosition()
    clientHeight = window.innerHeight
    clientWidth = window.innerWidth
    if pos.x > 0
      @worldCanvas.style.position = "absolute"
      @worldCanvas.style.left = "0px"
      pos.x = 0
    if pos.y > 0
      @worldCanvas.style.position = "absolute"
      @worldCanvas.style.top = "0px"
      pos.y = 0
    # scrolled down b/c of viewport scaling
    clientHeight = document.documentElement.clientHeight  if document.body.scrollTop
    # scrolled left b/c of viewport scaling
    clientWidth = document.documentElement.clientWidth  if document.body.scrollLeft

    if (@worldCanvas.width isnt clientWidth) or (@worldCanvas.height isnt clientHeight)
      @_fullChanged()
      @worldCanvas.width = (clientWidth * ceilPixelRatio)
      @worldCanvas.style.width = clientWidth + "px"
      @worldCanvas.height = (clientHeight * ceilPixelRatio)
      @worldCanvas.style.height = clientHeight + "px"
      @_syncRenderCanvasToWorldCanvas()
      @_applyExtent new Point clientWidth, clientHeight
      @_reLayoutDesktop()
    # the canvas may have been repositioned (style.left/top above) and/or resized —
    # drop the memoised position so the next read reflects the new geometry
    @_invalidateCanvasPositionCache()


  #: layout

  # MY DOCKS: I take frames in at the screen's four edges as a window takes them in at its own (EdgeDocks, whose
  # header says what a host is). I answer none of the questions my docks may ask a host, so I am a plain box to
  # them: my bounds are the body my bands share with what stands on me, I keep no margin of my own (each band
  # stands the theme's band inset in from the screen's edge), I offer my edges always, and I have no mode that puts
  # a band away. A frame docks by the add every arrival is (_addNoSettle below, its dockSide option), and what
  # stands on me makes room (workArea).
  edgeDocks: ->
    new EdgeDocks @

  # MY WORK AREA: what the bands at my edges leave of me (EdgeDocks.thicknessAt: a side with no band that counts
  # takes nothing), so my bounds while no band stands. It is THE ROOM WHAT STANDS ON ME STANDS IN, and every reader
  # of that room asks it (PanelWdgt.workArea lists them): the windows and loose widgets whose places I keep as
  # fractions are placed in it and kept inside it, my icon grid starts at its corner, and the clock and the bin
  # opener stand in its corners. So docking a band at an edge is all it takes for the desktop to make room, and
  # the band's leaving for it to give the room back. PURE: read off my bands' specs, never off a laid-out box.
  workArea: ->
    docks = @edgeDocks()
    new Rectangle @left() + docks.thicknessAt("left"), @top() + docks.thicknessAt("top"),
      @right() - docks.thicknessAt("right"), @bottom() - docks.thicknessAt("bottom")

  # MY ARRANGE: the base pass (my box, and the furniture in my work area's corners), then my bands. Where the work
  # area is the one what stands on me was laid out by, only the bands are placed (two bands of one side may have
  # changed places with the room unchanged). Where it differs -- a band docked, left, or changed how thick it
  # stands, each of which marks my layout -- the whole desktop is laid out again in it (_reLayoutDesktop). Not at
  # every pass: a reflow grants each window the place its record states and keeps it inside, which a builder still
  # placing what it added must not meet.
  _reLayout: (newBoundsForThisLayout) ->
    super
    if @workArea().equals @_workAreaLaidOut ? @bounds
      @_reLayoutEdgeBands()
    else
      @_reLayoutDesktop()

  # Each band that counts, driven to the box my docks answer for it (EdgeDocks.placements, which places nothing
  # itself: laying a band out is an arrange's act), my content as tall as my work area. No band, nothing to do.
  _reLayoutEdgeBands: ->
    for each in @edgeDocks().placements @workArea().height()
      each.band._reLayout each.box
    return

  # The desktop consumes its children's proportional records (position-only, in
  # _reLayoutDesktop below) -- my COMPLETE child rule, asked by the __add seed, both drain
  # stations, and _reLayoutDesktop itself (see Widget.consumesFractionalGeometryOf):
  # layout-inert chrome (handles / carets) is never a reflow subject, the
  # hand is world chrome, and desktop icons live in the icon grid -- _reLayoutDesktop
  # never repositions them, so seeding them would store records nothing reads -- and a
  # child whose spec owns its placement (the corner-armed clock: Widget.isFreeFloating)
  # keeps no record: the corner pass places it.
  consumesFractionalGeometryOf: (child) ->
    !child.isLayoutInert?() and child.isFreeFloating() and child != @hand and !child.isDesktopIcon?()

  # Drain station for the __add fractional-record seeds: derive the proportional
  # record (a StretchLayoutSpec) of every widget that entered a consuming holder since the
  # last cycle, AFTER its builder's JS turn finished placing it, and BEFORE geometry
  # settles and paints. FILL, never overwrite a RECORDED spec: existing records are
  # authoritative -- a builder's deliberate record, a drop's, or a spec that rode an
  # island wrap (the layoutSpec: add-arg, whose islands have a DIFFERENT box than the
  # figure the values were derived from) -- and a re-derive over an integer imposition
  # also drifts the fractions a little each time. The ONE sanctioned overwrite is a
  # PROVISIONAL spec (the stretch arrange's pre-placement heal guess, D8): re-derived
  # HERE, once, at builder-final geometry -- which is what retired the place-before-add
  # builder rule. The figure-parent gate skips widgets that moved on to a non-consuming
  # holder (or died) in the meantime -- deriving would write data nothing reads.
  # Dark-cheap when the set is empty. (Both halves measured: the overwriting form churned
  # the island-wrap and sample-slide tests, auto-bookkeeping arc P1 ledger.)
  _drainPendingFractionalBookkeepingSeeds: ->
    return if @pendingFractionalBookkeepingSeeds.size == 0
    @pendingFractionalBookkeepingSeeds.forEach (w) ->
      fig = w._enclosingIslandFigure()
      if !w.destroyed and fig.parent?.consumesFractionalGeometryOf(fig) and
      (!fig.layoutSpec?.isStretchElement?() or fig.layoutSpec.provisional)
        w._rememberFractionalSituationInHoldingPanel()
    @pendingFractionalBookkeepingSeeds.clear()

  # Drain the pending RE-records (HandleWdgt release enqueues its target; so does a public
  # geometry setter whose settle was deferred, Widget._reRecordStatedPlace): unlike the
  # fill-only seed drain above, a re-record OVERWRITES -- the gesture deliberately changed
  # the widget's geometry, so its stored proportions are stale by user intent. Runs AFTER
  # recalculateLayouts (the handle's writes are deferred-settle, so only the post-flush
  # geometry is the gesture's outcome). Without this, a handle-resized stretch child snapped
  # back to its pre-gesture proportions on the next holder reflow (the auto-bookkeeping
  # arc's P0 probe, GAP A -- a long-standing product bug). Dark-cheap when empty.
  _drainPendingFractionalReRecords: ->
    return if @pendingFractionalReRecords.size == 0
    @pendingFractionalReRecords.forEach (w) ->
      fig = w._enclosingIslandFigure()
      if !w.destroyed and fig.parent?.consumesFractionalGeometryOf(fig)
        w._rememberFractionalSituationInHoldingPanel()
    @pendingFractionalReRecords.clear()

  # THE DESKTOP LAID OUT IN ITS WORK AREA, whenever that area changed: the browser was resized (its handler calls
  # this directly) or the room my bands leave changed (my arrange calls it). My bands first, against my box as it
  # is now; then what stands on me, in the room they leave.
  _reLayoutDesktop: ->
    @_reLayoutEdgeBands()
    room = @workArea()
    # my icons stand where a person put them, in pixels, with no record: they move by the shift of the work
    # area's corner (a band at my left or my top edge moves them over, its leaving moves them back) and stay put
    # under any other change of the room, a smaller browser among them
    cornerShift = room.origin.subtract (@_workAreaLaidOut ? @bounds).origin
    @_workAreaLaidOut = room
    @children.forEach (child) =>
      # reposition the consumed desktop children -- membership is the SAME
      # consumesFractionalGeometryOf rule the seed and the drains ask, so read-side and
      # seed-side exclusions (icons, chrome, the hand) cannot drift. A corner-ARMED child
      # (the clock) is not consumed (its spec owns its placement): only the corner pass
      # below places it, and a band is placed by my docks, above.
      if @consumesFractionalGeometryOf child
        if child.layoutSpec?.isStretchElement?()
          child._moveInDesktopToFractionalPosition room
        if !child.layoutSpec?.wasPositionedSlightlyOutsidePanel
          child._moveWithin @
      else if child.isDesktopIcon?() and child.isFreeFloating() and not cornerShift.isZero()
        child._applyMoveTo child.position().add cornerShift
    # the desktop furniture (bin opener bottom-right, clock top-right) rides the standard
    # corner pass; this reflow runs OUTSIDE the settle's base _reLayout (the browser-resize
    # handler calls it directly), so run the pass here too
    @_reLayoutCornerInternalChildren()
  
  #: structure

  # opts.dockSide -- the incoming frame takes one of my EDGE SLOTS, not a place on me: the hand's drop-to-dock
  # names the side the release resolved to (a program states it), and my docks arm the edge spec that places it
  # (EdgeDocks.dockNoSettle), exactly as a window's do (FrameWdgt._addNoSettle). Every other add is the base one.
  _addNoSettle: (aWdgt, opts = {}) ->
    return @edgeDocks().dockNoSettle aWdgt, opts.dockSide if opts.dockSide?
    super

  # A CHILD LEFT ME. Where it took room at an edge, the work area differs from the one I am laid out by, and my
  # layout is marked: the arrange gives the room back (_reLayout). A band's leaving is seen HERE, by the room it
  # leaves behind, because by the time I hear of it the frame is no band: its edge spec went as it was lifted, or
  # the frame went with it.
  _reactToChildRemoved: (child) ->
    super
    @_invalidateLayout()  unless @workArea().equals @_workAreaLaidOut ? @bounds

  #: event handling

  # the top of every press's climb: nothing raises me, and there is nothing above me to pass it to
  pressBegan: ->
    false

  # I TAKE MARKS, always (Widget.takesMarks): the desktop is paper to a tool in hand, and so is what stands on me
  # that is neither chrome nor a window (an icon, the clock, a loose widget), so a stroke there leaves the tool's
  # mark standing on me, where it was drawn. Asked of me by the hand's climb last of all, as its top. Mine, not
  # the icon grid's I extend: a folder's panel, an icon grid too, takes none.
  takesMarks: ->
    true

  # THE PAPER a mark on me lays where it lays paper (MarkWdgt.paper: an eraser's), a Paper: what a person sees of my
  # background -- my fill (PanelWdgt.paperForMarks) under the pattern my wallpaper lays (Wallpaper.laidPatternName),
  # none where it is plain. Read at each use: a kept mark on me asks it at its paint, so it follows a wallpaper
  # changed under it (MarkWdgt._myRasterStands).
  paperForMarks: ->
    new Paper super().color, @wallpaper.laidPatternName()

  activated: ->
    noOperation


  #: event handling
  nextTab: (editField) ->
    next = @nextEntryField editField
    if next
      @switchTextFieldFocus editField, next
  
  previousTab: (editField) ->
    prev = @previousEntryField editField
    if prev
      @switchTextFieldFocus editField, prev

  switchTextFieldFocus: (current, next) ->
    current.clearSelection()
    next.bringToForeground()
    next.selectAll()
    next.edit()

  #: error handling

  # if an error is thrown, the state of the world might
  # be messy, for example the pointer might be
  # dragging an invisible widget, etc.
  # So, try to clean-up things as much as possible.
  _softResetWorld: ->
    # settling-call-sanctioned: the world's error recovery (the input, step and paint catches; the layout errors'
    # report at the next cycle's start) and resetWorld's first step, each outside any settle or pass: the hand's own
    # drop settles here, which is what a cleanup wants
    @hand.drop()
    # where the pointer is and what it non-float drags are the hand's facts, so the hand forgets them
    # itself, and tells whoever shows a look by them
    @hand.forgetHoverAndNonFloatDrag()
    @wdgtsDetectingClickOutsideMeOrAnyOfMeChildren.clear()
    @_setEditorFocusNoSettle undefined

  #: lifecycle

  # There is something special about the
  # "world" version of fullDestroyChildren:
  # it resets the counter used to count
  # how many widgets exist of each Widget class.
  # That counter is also used to determine the
  # unique ID of a Widget. So, destroying
  # all widgets from the world causes the
  # counts and IDs of all the subsequent
  # widgets to start from scratch again.
  fullDestroyChildren: ->
    # Zero every per-class id counter (the actual population count is `instancesCounter`;
    # labels are built from instanceNumericID, set from lastBuiltInstanceNumericID) --
    # enumerated by the `instances`-Set marker every class carries (allClassFunctions),
    # NEVER by a name-suffix scan, which misses e.g. FrameContentsPlaceholderText. Only
    # widget-chain classes carry the field (declared on Widget); everything else skips.
    # ⚠ WorldWdgt is SKIPPED because this sweep serves BOTH callers of the shared teardown core, and
    # loadWorldSnapshot keeps its LIVE world — whose id must stay the one it was issued, since a
    # snapshot carries no WorldWdgt counter to restore it from (Serializer.collectIdCounters skips
    # it for the same reason). A world being REPLACED gives its id up in _dissolveWorldNoSettle
    # instead, which is the only path that builds a successor to hand it to.
    for eachClassFunction in allClassFunctions()
      continue if eachClassFunction is WorldWdgt
      if typeof eachClassFunction.lastBuiltInstanceNumericID is "number"
        eachClassFunction.lastBuiltInstanceNumericID = 0

    super()

  #: copying and serialization

  # "Open from file…" world-menu action: pop the file picker; FileLoading routes the chosen
  # *.fzw.json by its envelope `kind` (a widget is attached to the desktop, a world snapshot
  # replaces the world). A product feature — ships in all builds.
  openFromFile: ->
    FileLoading.openFromFileDialog()

  # --- whole-world snapshot save/load (kind:"world") ---------------------------------------
  # See docs/architecture/serialization-duplication-reference.md §11 and the plan §4.9. Serialization is a
  # PRODUCT feature — these ship in production (they are core-part code). The world is NOT saved as a
  # widget record (that would drag in its canvases/caches/hand/listener closures and crash the
  # walker, defect D8); Serializer.serializeWorld captures the desktop tree + off-tree bin
  # + the registered app windows into the object table, and the genuine world state into a `world` section.

  # A program's save of the whole world, "Save world snapshot…"'s step: answers the file's text, which loadWorld
  # reads back. A value it cannot encode is refused (its SerializationError, a Refusal).
  # scripting API
  serializeWorldSnapshot: (opts = {}) ->
    Serializer.serializeWorld @, opts

  # `world.serialize()` is a GUIDED error: a world is not a widget subtree, so the inherited
  # Widget.serialize would crash the graph walker (D8). Point callers at the snapshot entry.
  serialize: (opts) ->
    throw new SerializationError "a whole world cannot be saved as a widget — call world.serializeWorldSnapshot() instead (menu: \"Save world snapshot…\")",
      rootDescription: SerializationError.WORLD_ROOT
      remediation: "Use world.serializeWorldSnapshot() to save the whole desktop, or serialize an individual widget subtree."

  # "Save world snapshot…" world-menu action: serialize + download over file://, the person's gesture, so
  # a SerializationError (a value the save cannot encode) is said beside the hand (Refusal.saidBy).
  saveWorldSnapshotToFile: ->
    envelope = Refusal.saidBy @, => @serializeWorldSnapshot prettyPrint: true
    FileSaving.saveStringAsFile envelope, "world.fzw.json"  if envelope?

  # A PROGRAM'S LOAD OF A WHOLE WORLD: the snapshot `envelopeOrString` (a file's text, or its parsed
  # envelope) replacing the desktop as the file's gesture replaces it (loadWorldSnapshot below), but asking
  # no confirm: the program has asked. Answers a promise, always, that resolves (to undefined) once the
  # world is the file's, and rejects with the load's refusal where it will not load -- what is no world
  # file, a file this build can never restore, the desktop left as it was (a Refusal, in the words the
  # gesture says); a file that failed part-way or a part that did not load (a SerializationError, a Refusal
  # too) -- or with a fault. Inline stays inline: a file that needs nothing this page lacks is the world
  # before this answers.
  # scripting API
  loadWorld: (envelopeOrString) ->
    new Promise (resolve) => resolve @loadWorldSnapshot envelopeOrString, skipConfirm: true

  # A PROGRAM'S LOAD OF A WIDGET FILE: the widget `envelopeOrString` (a file's text, or its parsed envelope)
  # restored and added to the desktop, at opts.at (a world point) where given, else where it was saved
  # (FileLoading.loadWidgetEnvelope, the file gesture's own step). Answers a promise, always, of the
  # widget, rejecting with the refusal where it will not load -- a Refusal for what is no widget file, a
  # SerializationError (a Refusal too) for one this build cannot restore, nothing added -- or with a
  # fault. Inline stays inline: a file that needs nothing this page lacks is on the desktop before this
  # answers.
  # scripting API
  loadWidget: (envelopeOrString, opts = {}) ->
    new Promise (resolve) =>
      envelope = if typeof envelopeOrString is "string" then FileLoading.envelopeIn envelopeOrString else envelopeOrString
      unless envelope? and envelope.format is Serializer.FORMAT and envelope.kind is "widget"
        throw new Refusal "This is not a Fizzygum widget file."
      resolve FileLoading.loadWidgetEnvelope envelope, opts.at

  # Load a whole-world snapshot, REPLACING the current desktop: the step both openers take, the person's
  # (a world file opened, FileLoading.loadEnvelopeString, which says what this throws beside the hand:
  # Refusal.saidBy) and a program's (loadWorld above, which rejects with it). A step that will not act:
  # every refusal below is THROWN, before anything changes. A snapshot can carry code ($src methods,
  # source edits), so it confirms first unless opts.skipConfirm (loadWorld's, the rigs'); a declined
  # confirm is no refusal (the person said no) and answers undefined. Answers the load's promise when the
  # load waits for what the file needs, else undefined. This is a PUBLIC orchestrator (like resetWorld):
  # it sequences self-settling operations at the top level, so its setColor / _settleLayoutsAfter
  # calls are the sanctioned public path. NB the teardown is the SHARED shipping core
  # (_teardownWorldStructureNoSettle), the one resetWorld calls too: a reset then dissolves its
  # world and constructs another, while a load keeps its world and restores the file onto it, so
  # every step below is one half of that core's split contract: the core drops all references to
  # what it destroyed, and this method fills the world back in.
  #   The steps run in the order their comments argue. Each one that settles nothing and leaves no
  # local for a later step is a private core below this method (steps 2, 4, 5 and 6, and step 7's
  # body inside its settle), and the notice's text is composed by a pure core; what stays here is
  # what must: the guards, every settle (the teardown, the note that code changed, the attach, the
  # colour, the wallpaper and the informs), step 3's declared deferral, the try that guarantees a bin
  # and a shelf, and the locals that try hands past itself (the restored registry, the notice, the
  # deserialized result and its reader).
  loadWorldSnapshot: (envelopeOrString, opts = {}) ->
    # early-return-sanctioned: every guard below MUST precede the settle, and none of them can live
    # in a core that only runs after the teardown they exist to prevent — a format check that throws
    # its refusal, a refusal of a file this build can never restore (thrown too, leaving no class step 0
    # made for the file), a user confirm that may decline, and the branch that loads what the file needs
    # (lazy parts, the reflective layer, the classes it defines), which RE-ENTERS this same public method
    # once that arrives rather than continuing.
    envelope = if typeof envelopeOrString is "string" then FileLoading.envelopeIn envelopeOrString else envelopeOrString
    unless envelope? and envelope.format is Serializer.FORMAT and envelope.kind is "world"
      throw new Refusal "This is not a Fizzygum world snapshot file."
    # A FILE THIS BUILD CAN NEVER RESTORE IS REFUSED HERE, before anything changes: a newer format
    # version, a malformed object table or world section (a record's shape, a reference's form, a
    # section field), a method's source where no widget can take it, a record, an
    # app key or a class key naming a class that is neither here nor owned by a part this build ships
    # nor defined by the file where a class can be made (Deserializer.classNamesIn, the one list of
    # the classes a file needs), a class the file defines that can never be made here (defined twice,
    # a name the page or this build holds otherwise -- another text, another package, a class of the
    # build's partition --, a package this build lacks, a superclass
    # that will not stand: SourceEditsRegistry.whyItsDefinitionsCanNeverBeMade), or an app key naming a
    # class that is not an app. Each would make the restore throw AFTER step 1 has destroyed the
    # whole desktop, leaving the user an empty one.
    # Like the format check it is a fact about the file, so it precedes the confirm — nobody is
    # asked to replace their desktop with a file that cannot load — and it precedes step 0, so a
    # file refused anyway costs no part fetch. A class a LAZY part provides is not refused, nor one
    # the file defines: that file takes step 0's load-then-re-enter path, and the re-entry runs this
    # pure check again — which is also when a method's source on such a class, an app key naming it,
    # and its records' ids (a second record with one id, an id above its class's count) are judged,
    # after the confirm and the part's fetch or the class's make, still before step 1. A source edit's
    # method category is judged where Class is
    # loaded, its rule being the meta-system's (SourceEditsRegistry.malformedCategoryIn): on a page that
    # compiles at boot (or wherever Class has come already), here; on a pre-compiled tree before the
    # reflective layer arrives, at the re-entry once step 0 has brought it, after the confirm and still
    # before step 1; on a build with no meta-system (lean) never -- no class record is applied there,
    # and each rides the restored registry as the file wrote it.
    whyNot = Deserializer.whyItCanNeverBeRestored envelope, (className) => @parts.canEverProvideClass className
    if whyNot?
      # a refusal on the re-entry that step 0's third trip makes leaves none of the classes that trip
      # made for the file (no registry of the page defines them); before it, the trip made none
      @sourceEditsRegistry.forgetClassesMadeFor envelope.world?.sourceEdits
      throw new Refusal "This world snapshot cannot be loaded here: " + whyNot + ".\nYour desktop has been left as it was."
    # The confirm names everything the load replaces: the desktop, every class edit this page holds
    # (by a person here, or by an earlier load) -- a member's source, comment or category, a class's
    # own comment or category list -- which step 2b returns to how it stood at boot, and every class
    # made in this page that the file does not define, which step 2b forgets
    # (SourceEditsRegistry.whatALoadDoesToThisPagesCode).
    unless opts.skipConfirm
      msg = "Load this world snapshot?\n\nIt REPLACES everything on your desktop" +
        SourceEditsRegistry.whatALoadDoesToThisPagesCode(envelope.world?.sourceEdits) +
        ", and can run code the snapshot carries."
      return unless (typeof window.confirm is "function") and window.confirm msg
    # 0. WHAT THE FILE NEEDS, LOADED FIRST, then re-enter (Deserializer.loadWhatItNeeds, the step the
    #    widget door takes too). A snapshot can name classes that live in a LAZY part this page has
    #    never loaded (a saved Fizzytiles window on a freshly-booted index.html), and its class-level
    #    source edits can name such a part's code with none of its widgets in the file; and on a
    #    `sources: "lazy"` build it can need the reflective layer, which nothing has asked for yet --
    #    for its CLASS-level source edits, replayed against the meta-system, or for an inspector it
    #    holds, which reads the class member maps; and, last, the classes the file DEFINES that this
    #    page does not have are made, at run time, so the re-entry judges each of them as it judges
    #    any class the page has, and a load that tears down cannot then fail for want of one. One
    #    thing per trip, then re-enter: it cannot loop, because each trip's predicate requires its
    #    thing to be absent, and the re-entry runs with it present. A build that can NEVER load the
    #    layer (`sources: "none"`) does not wait for it and makes no class; its replay applies
    #    nothing, and the load's notice says so.
    #
    #    ⚠ THE POSITION OF THIS BLOCK IS THE WHOLE CORRECTNESS ARGUMENT. Step 1 below destroys the
    #    entire desktop, so the bail-out has to happen before ANY mutation: the re-entry then runs
    #    the body below exactly once, on an intact world, with everything already resident. Put it
    #    any lower and a lazy load would re-enter over a half-torn-down world — and a part that
    #    FAILS to load would leave the user with nothing instead of the desktop they still have.
    #    The scan itself is pure (it only reads the envelope), and it sits after the confirm so the
    #    user is asked exactly once; the re-entry passes skipConfirm for that reason and no other.
    #    A failure rejects with a load SerializationError, which the person's opener says
    #    (FileLoading.loadEnvelopeString, through Refusal.saidBy) and a program's rejects with (loadWorld).
    arriving = Deserializer.loadWhatItNeeds envelope
    if arriving?
      # double-settle-sanctioned: BRANCH-EXCLUSIVE, and that is the whole design. This branch
      # RETURNS before reaching any of the settling body below, so the re-entered call performs the
      # one and only flush; the two never run in one pass. It is a tail re-entry precisely so that
      # nothing is mutated twice (or, worse, torn down twice). A trip that FAILS -- the third's make, or
      # a later trip on a re-entry after the third made the classes the file defines (a part the made
      # classes' records ask for) -- leaves none of those classes, as a refusal there does
      # (forgetClassesMadeFor, above): the second handler hears this trip's promise alone, which settles
      # before any teardown, never the re-entered load, which may throw after its own.
      return arriving.then (=>
        @loadWorldSnapshot envelope, Object.assign {}, opts, skipConfirm: true
      ), (error) =>
        @sourceEditsRegistry.forgetClassesMadeFor envelope.world?.sourceEdits
        throw error
    section = envelope.world or {}
    # 1. tear the current world down — one settle over the shared NoSettle core, which also zeroes
    #    every per-class lastBuiltInstanceNumericID, giving the clean id space the restored iids need.
    #    Every way this method stops WITHOUT changing the world is above this line (the
    #    early-return-sanctioned list at its head); from here on the desktop is replaced.
    @_settleLayoutsAfter => @_teardownWorldStructureNoSettle()
    # From the teardown to step 6 the world has NO STORAGE: the core destroyed the bin and the shelf
    # (snapshot roots, which no caller keeps), and step 6 installs the file's pair. The `finally`
    # guarantees a bin and a shelf whatever happens in between — a file carrying none, or a load
    # that throws part-way (an edit whose source throws when it runs, say: the refusal above vets
    # every record's and the section's shape, not what code does) — because without them the
    # next storage drain (StorageSorter.drainPendingSort, once per world cycle) throws, and the
    # world's animation loop stops. The pair is built exactly as finishWorldSetup builds a fresh world's.
    try
      # 2. restore the per-class id counters into the freshly-zeroed space BEFORE deserializing,
      #    so assignUniqueID -- for a record that carries no iid, and for every widget built
      #    after the load -- continues past the restored high-water marks (§4.4/§4.9).
      @_restoreSnapshotIdCounters section
      # 2b. replay CLASS-scope source edits against the live prototypes BEFORE deserializing, so
      #     restored shells (Object.create(prototype)) already see the edited methods (§12). The
      #     confirm above warned that a load can run code the snapshot carries. Instance-scope
      #     edits ride the normal {"$src"} path on their own widget, re-injected as plumbing that
      #     records nothing (Widget.injectProperty). The rebuilt registry is installed with the
      #     rest of the world, below.
      restoredRegistry = SourceEditsRegistry.fromRecords section.sourceEdits
      # The file's records reproduce its class edits from boot, so the page goes back to boot first:
      # every class edit here -- a member's source, comment or category, a class's own comment or
      # category list -- returns to how it stood at boot, and every class made in this page that the
      # file does not define is forgotten, as none stands in the page as it booted
      # (SourceEditsRegistry.returnThePageToBootSources), so the loaded world is the file's, not the
      # file's edits laid over this page's. Code changed under every widget when any edit returned or
      # any record replayed (noteCodeChanged): a load keeps its world, and with it the caches the code
      # before the replay filled.
      {returned, unreturned} = SourceEditsRegistry.returnThePageToBootSources section.sourceEdits
      replayed = restoredRegistry.replayClassEdits()
      @noteCodeChanged() if returned + replayed > 0
      # What either step did NOT do is said ONCE, to the user, once the rest is restored -- counted,
      # never predicted. The class-level records the replay did not apply: an artifact that ships no
      # class source text has no meta-system and applies none (arc 5's lean profile); a build that lacks
      # the class a record names (step 0 brought in every part that holds one, and made every class
      # the file defines) skips it; a record the
      # meta-object refuses -- a source this build does not compile, or a note it does not take -- is
      # caught and logged. And the members this page
      # had edited that still run its edited version: each one the return could not give back (its boot
      # source failed to apply, caught and logged) that no replayed record has since replaced. The
      # alternative is that code changes in the loaded world without a word. The widgets and their
      # per-widget {"$src"} function edits still load normally.
      unreplayedCount = restoredRegistry.classLevelRecordCount() - replayed
      # the members it still runs as the page edited them are the loaded world's code now, so its registry
      # records them (a save of it carries them) -- and the notice counts them
      stillEditedCount = restoredRegistry.recordMembersStillRunning unreturned
      # composed here, where the counts are known, in the registry's words of what a load does to the
      # page's code; SAID once the rest has loaded (after step 9), with the promise that everything else
      # did -- or, if the restore throws, before its error, without it (the return and the replay changed
      # the page's code either way)
      sourceEditsNotice = SourceEditsRegistry.whatALoadDidNotDoToThisPagesCode unreplayedCount, stillEditedCount
      # 3. deserialize the object table (kind:"world" preserves each widget's iid), a deferral DECLARED as
      #    such (_deferredSettleDeclare): each desktop child comes back with the world as its parent, so
      #    what a restored widget lays out at the next settle as it is made (a viewport's own layout,
      #    ViewportWdgt._afterDeserialization; a toolbar meeting the tool classes that stand -- the file's,
      #    its class edits replayed above -- ToolbarWdgt._afterCopyOrRestore) is pushed on a widget that reads as attached, and step 7's
      #    settle, in this call, lays it out (a load that throws before it leaves it to the world's next
      #    layout pass).
      result = @_deferredSettleDeclare => Deserializer.deserialize envelope
      # the section's references resolve through the Deserializer's own reader (the refusal above vetted
      # every one of them: Deserializer._worldSectionProblem)
      resolve = result.resolve
      # 4. restore the static preferences bag (values only) from its forced data record.
      @_restoreSnapshotPreferences section, resolve
      # 5. apply the world-state scalars, and the file's state of the people at this world, to the
      #    LIVE world.
      @_restoreSnapshotWorldState section, resolve
      # 6. install the restored (self-contained, off-tree) storage containers (the teardown
      #    destroyed the previous pair) so every $r pointer at them (the bin opener's target, ...)
      #    stays consistent, and re-bind the app windows into the registry, @appWindows
      #    (orphaned-but-revivable — NOT re-attached to the desktop here).
      @_installSnapshotStorageAndAppWindows section, resolve
    catch error
      @inform sourceEditsNotice.trim() if sourceEditsNotice?
      throw error
    finally
      @binWdgt ?= new BinWdgt
      @shelfWdgt ?= new ShelfWdgt
    # 7. attach the desktop children in ONE settle batch, each at its restored position and with its
    #    restored layout spec (the core says how).
    @_settleLayoutsAfter => @_attachSnapshotChildrenNoSettle section, resolve
    # 8. desktop colour + wallpaper (sequential self-settling public ops).
    restoredColor = resolve section.desktopColor
    @setColor restoredColor if restoredColor?
    @wallpaper.setPattern section.wallpaperPatternName if section.wallpaperPatternName? and @wallpaper?
    # 9. install the restored source-edit registry -- the file's records, then each page member the load
    #    could not return that the loaded world still runs (its class edits are already replayed; this
    #    makes the loaded world's edit history authoritative), then repaint now and again once any async
    #    image/canvas assets have decoded.
    @sourceEditsRegistry = restoredRegistry
    result.whenReady?.then? => @_fullChanged()
    @_fullChanged()
    # the notice, once the restore has run (the images and canvases it carries may still be decoding)
    @inform sourceEditsNotice + "Everything else in the file loaded normally." if sourceEditsNotice?
    # restore completion: storage membership was rebuilt wholesale -- mark for
    # the next cycle's sort (a snapshot saved with the sort still pending is
    # legitimate: each resident serialized wherever it rested, and re-sorts here).
    @noteStorageMembershipMayHaveChanged()
    return

  # loadWorldSnapshot's step 2: reads the file's per-class id counters (section.idCounters) and
  # writes each onto its class, into the space the teardown zeroed; returns nothing.
  # A key is a name read out of the file: classNamed, so one naming a native global or an
  # inherited/accessor property of window writes onto nothing.
  _restoreSnapshotIdCounters: (section) ->
    if section.idCounters?
      for own className, n of section.idCounters
        klass = classNamed className
        klass.lastBuiltInstanceNumericID = n if klass?
    return

  # loadWorldSnapshot's step 4: reads the file's preferences record (section.preferences, through
  # the deserialized result's reader) and writes its values into the static preferences bag,
  # WorldWdgt.preferencesAndSettings; returns nothing.
  _restoreSnapshotPreferences: (section, resolve) ->
    if section.preferences?
      restoredPrefs = resolve section.preferences
      if restoredPrefs?
        WorldWdgt.preferencesAndSettings[k] = v for own k, v of restoredPrefs
    return

  # loadWorldSnapshot's step 5: reads the file's world-state scalars, info-doc flags, naming
  # counters and users (section, a user's ink through the deserialized result's reader) and writes
  # them onto the LIVE world and the people at it; returns nothing.
  _restoreSnapshotWorldState: (section, resolve) ->
    @isDevMode = section.isDevMode if section.isDevMode?
    @alpha = section.alpha if section.alpha?
    @[name] = val for own name, val of (section.infoDocFlags or {})
    if section.untitledNamingCounters? and @untitledNamingService?
      @untitledNamingService.howManyUntitledShortcuts = section.untitledNamingCounters.howManyUntitledShortcuts or 0
      @untitledNamingService.howManyUntitledFoldersShortcuts = section.untitledNamingCounters.howManyUntitledFoldersShortcuts or 0
    # the people at this world: the file's state onto the LIVE users, positionally, a record with no
    # live user at its place skipped. Through the write VERBS, so the announcement reaches every
    # toolbar the load has just restored -- and each verb states a fact and announces only a change,
    # so re-stating what the live user already holds is simply quiet. The tool classes a person made are
    # the file's already (step 2b's replay), so the names the record holds here may name them. The hand
    # is re-stated
    # (User.holdDrawingChoice), an absent tool being an empty hand, and then the tool it replaced is
    # the record's (User.previousDrawingTool, an absent one none): a re-stated tool that changes keeps
    # the live tool it replaced, which is not the file's. The ink (a reference to the file's Color
    # record) and the size step are re-stated
    # where the record holds them, a person always holding both.
    for eachRecord, i in (section.users or [])
      user = @users?[i]
      continue unless user?
      user.holdDrawingChoice "tool", eachRecord.armedDrawingTool
      user.previousDrawingTool = eachRecord.previousDrawingTool
      user.holdDrawingChoice "ink", resolve(eachRecord.drawingInk) if eachRecord.drawingInk?
      user.holdDrawingChoice "sizeStep", eachRecord.drawingSizeStep if eachRecord.drawingSizeStep?
    return

  # loadWorldSnapshot's step 6: reads the file's bin, shelf and app windows (section, through the
  # deserialized result's reader) and installs them: the storage pair onto this world, each app
  # window into @appWindows; returns nothing. A pair the file lacks is built by the load's finally.
  _installSnapshotStorageAndAppWindows: (section, resolve) ->
    restoredBin = resolve section.bin
    @binWdgt = restoredBin if restoredBin?
    restoredShelf = resolve section.shelf
    @shelfWdgt = restoredShelf if restoredShelf?
    @appWindows.set appName, resolve(refVal) for own appName, refVal of (section.appWindows or {})
    return

  # loadWorldSnapshot's step 7, run inside its one settle: reads the file's desktop children
  # (section.children, through the deserialized result's reader) and attaches each to this world;
  # returns nothing. Via the base _addNoSettle so the icon grid (IconGridPanelWdgt.add) does NOT
  # re-place them (their restored positions are preserved) — the sanctioned public-equivalent path
  # (never a raw layout core; see DETERMINISM.md). Clear each child's parent first (deserialize
  # pre-set it to {"$wk":"world"}) so the attach is a clean re-parent. The SNAPSHOT's attachment
  # state is authoritative: re-arm each child's deserialized spec explicitly, else the add would
  # resolve defaultLayoutSpecWhenAddedTo (undefined) over it — disarming the furniture's corner
  # knobs, and downgrading every stretch record to a geometry re-derive (the fraction drift the
  # record law forbids).
  _attachSnapshotChildrenNoSettle: (section, resolve) ->
    for childRef in (section.children or [])
      child = resolve childRef
      if child?
        child.parent = undefined
        @_addNoSettle child, layoutSpec: child.layoutSpec
    # a band comes back as a band (its edge spec is its attachment), and what the file holds stands where the
    # file's bands placed it: the work area they leave is the one the desktop is laid out by
    @_workAreaLaidOut = @workArea()
    return

  #: lifecycle

  # A RESET IS A RECONSTRUCTION, not a cleaning. This world is torn down and DISSOLVED, a
  # replacement WorldWdgt is constructed over the same canvas, and the page runs on that one from
  # here on. The point of building rather than scrubbing is that "did the teardown forget field X?"
  # stops being a question anyone can ask: a world that has just been constructed cannot inherit a
  # stale field, because it has never had one. What survives a reset survives because it lives OFF
  # the world — PAGE lifetime: the class functions themselves, the font atlases and the metrics
  # probed off them, the interned immutables, the monotonic lifetime counters, the page's ONE
  # Automator (the constructor re-aims at `Automator.current`, it never replaces it) — never
  # because a cleanup pass happened to spare it. Doctrine:
  # docs/architecture/world-lifetime-and-inventory.md §1.
  #   The ONE invariant left is machine-checkable rather than argued: the world we replace must be
  # COLLECTIBLE. Anything still pinning it is a named bug, and `fg vmtruth`'s WeakRef oracle is
  # what names it.
  #
  # ⚠⚠ THE ORDER IS THE CORRECTNESS ARGUMENT: dissolution completes BEFORE the replacement is
  # constructed, because CONSTRUCTION is what moves `window.world` (WorldWdgt's constructor, first
  # statement). Widget._destroyNoSettle reads that global to unregister a dying widget from the
  # world's collections — so a widget destroyed AFTER the swap would reach into the LIVE world's
  # collections instead of its own, leaving the corpse's registrations behind in the world that
  # replaced it and mutating a world it never belonged to.
  #
  # The two `?.`-soaked hooks are the harness's seats, and WHERE each sits is its meaning:
  #   _beforeBeingDissolved runs on the world the finished test ran IN. Its question — did
  #     this test leave residue the teardown could not reach — is about THIS world, and is
  #     meaningless asked of a world that has existed for no time at all.
  #   _afterWorldResetNoSettle runs on the world that now owns the page: construction determinism
  #     and the page-wide object-lifetime audit both need the incoming world, not the outgoing one.
  # Both are soaked because a product build ships no harness at all.
  #
  # SETTLE GRAMMAR — a self-settling public method, like loadWorldSnapshot above: a SEQUENCE of
  # self-settling operations, each flushing once (_settleLayoutsAfter's doc blesses sequential
  # setters). _softResetWorld stays OUTSIDE the settle because its @hand.drop() is a real
  # re-parenting drop that self-flushes, and re-entering the flush would throw the flow violation.
  # @_dissolveWorldNoSettle() is deliberately NOT wrapped either, and for a different reason:
  # nothing may be laid out after dissolution — there is no tree, no hand and no listeners left —
  # and any damage mark it could still make is dropped at the funnel (see @_dissolved).
  #
  # It answers `undefined` ON PURPOSE. The new world is `window.world`, which is how everything
  # reaches a world anyway; answering it instead would make every `page.evaluate(-> world.resetWorld())`
  # serialise a cyclic widget graph over the debugger protocol.
  # softReset (its hand.drop self-flushes) must precede the settle, and the dissolution + reconstruction
  # follow it, so this is a SEQUENCE, not the bare @_settleLayoutsAfter => @_<name>NoSettle wrap.
  resetWorld: ->
    @_softResetWorld()
    @_settleLayoutsAfter => @_teardownWorldStructureNoSettle()
    @_beforeBeingDissolved?()
    @_dissolveWorldNoSettle()
    # @_bootAutoAdjustToFillEntireBrowserAlsoOnResize is the value BOOT passed (the constructor
    # records it at its own tail), so the replacement is built the way boot built this one — NOT
    # with whatever a test happened to leave in @automaticallyAdjustToFillEntireBrowserAlsoOnResize.
    newWorld = new WorldWdgt @worldCanvas, @_bootAutoAdjustToFillEntireBrowserAlsoOnResize
    finishWorldSetup newWorld
    newWorld._afterWorldResetNoSettle?()
    return

  # DISSOLUTION: the last thing that happens to a world. It follows the shared structural teardown
  # (which destroys the TREE and drops every reference to what it destroyed) and takes care of the
  # world's own remains — the things a world holds that are not tree children, and the registrations
  # that would otherwise outlive it for the life of the page.
  _dissolveWorldNoSettle: ->
    # (a) THE BROWSER LISTENERS. Every one @browserInput attached is a closure over this world's
    # bridge, pushing into THIS world's @inputEventsQueue, and their targets (@worldCanvas,
    # document.body, window) outlive every world
    # the page ever builds — so an undetached set keeps delivering a dead world's events forever.
    # The bridge's initEventListeners / removeEventListeners are the attach/detach pair; that method's
    # own comment carries the target-matching rules.
    @browserInput.removeEventListeners()
    # (a2) THE DOM NODE A WORLD PUT IN THE PAGE. The on-screen keyboard's hidden input is appended
    # to document.body, which outlives every world, so a world that built one takes it away again —
    # otherwise each world leaves another invisible input behind, and the last one to be FOCUSED
    # keeps the keystrokes a later world's canvas expects. Its listeners are already off (the
    # detach above); this is the node itself.
    if @browserInput.inputDOMElementForVirtualKeyboard
      document.body.removeChild @browserInput.inputDOMElementForVirtualKeyboard
      @browserInput.inputDOMElementForVirtualKeyboard = undefined
    # (b) THE HAND (built by the constructor): the one widget a world owns that is not a tree child
    # and that the shared core leaves standing. fullDestroyChildren cannot reach it, and the core
    # cannot destroy it either, because the core's other caller, loadWorldSnapshot, keeps its world
    # and goes on using the hand. It sits in its class's `instances` registry, so leaving it
    # undestroyed pins it — and the whole object graph it references — for the life of the page.
    # The world's other off-tree widgets, the two storage containers, are snapshot roots that
    # neither caller keeps, so the core has already destroyed them and let go of them.
    @hand._fullDestroyNoSettle()
    # ...and then hold no reference to what was just destroyed — the same seam contract the shared
    # teardown core keeps for the tree and the containers.
    @hand = undefined
    # (c) THE WORLD LEAVES ITS OWN CLASS CHAIN'S `instances` SETS. This is also the line that arms
    # the collectibility oracle for free: `fg vmtruth`'s prelude records a WeakRef at exactly this
    # seam and asserts, one teardown later, that the VM was allowed to let the object go.
    @unregisterThisInstance()
    # (d) EVERY REPLACEMENT IS WorldWdgt#1, exactly as this one was — world identity carries no run
    # history, and no drawn value shifts because a page has reset a few hundred times (Widget.toString
    # -> uniqueIDString is DRAWN wherever a widget shows as a value: the inspector's fields).
    # ⚠ It is zeroed HERE and not in fullDestroyChildren's per-class sweep (which skips WorldWdgt)
    # because this is the one place a world is actually REPLACED. loadWorldSnapshot shares that
    # sweep and keeps its LIVE world, whose id must stay the one it was issued — and a snapshot
    # carries no WorldWdgt counter to restore it from (Serializer.collectIdCounters skips it too).
    WorldWdgt.lastBuiltInstanceNumericID = 0
    # (e) ...and a world that has been replaced READS as destroyed, like any other widget that has
    # been torn down. It matters to the liveness instruments rather than to the framework: the
    # registry cross-check in scripts/heap-forensics.js separates a VM-alive CORPSE (destroyed, out
    # of the registry — a retention to hunt) from a REGISTRATION HOLE (alive, never registered — a
    # bug in the meta-system) by exactly this flag, so a dissolved world that left `destroyed`
    # false would be filed as the second and send the reader looking for the wrong defect.
    @destroyed = true
    # (f) THE PAGE-LIFETIME COLD-GLYPH STORE, AGAIN. The shared teardown core already ran this filter,
    # but it runs it as ITS last act — and dissolution is a FOURTH destroy phase behind it, so at that
    # point the hand and this world were both still `destroyed == false` and both survived the pass.
    # The filter keys on `destroyed`, which is only true for them HERE.
    # Both calls are needed and neither is redundant: the core's covers the tree and the two storage
    # containers (and is the only one loadWorldSnapshot gets, since that path keeps its world and
    # never dissolves), this one covers the two the core cannot yet see. Idempotent — it rebuilds the
    # array from a predicate.
    window.swCanvasDropDestroyedColdGlyphEntriesForTeardown?()
    # (g) MY OWN DAMAGE QUEUES, for the same reason and at the same seam. The shared core filters
    # destroyed entries out of them as ITS last act, and destruction RE-MARKS a dying widget (it
    # posts damage so its pixels get erased) — so the hand and its subtree, destroyed above, marked
    # their way back in after that filter had already run. (The two storage containers cannot: the
    # core destroys them BEFORE its own filter, which is why their destroys sit where they do.)
    # EMPTIED rather than filtered: a dissolved world never repaints, so nothing in here is owed to
    # anyone, and the queues are exactly the "no reference to anything just destroyed" the lines
    # above promise.
    # ⭐ It is also what keeps a future finding HONEST. Once @hand is dropped above, these
    # collections are this world's only edges to whatever they still list — the hand and its subtree
    # at the least — so while they stand, anything retaining a dissolved world transitively retains
    # those corpses too, and the object-lifetime gate reports one retention defect as a page of
    # destroyed-widget findings instead of the one world it is.
    # ⚠ ALL of them, not the ones that happened to show up in a retainer path: the paint queues and
    # the layout queue were each found this way in turn, and enumerating "the ones that bite" is how
    # the next one gets missed. Every widget collection the world owns is reset to its empty shape.
    @widgetsToBeHighlighted = new Map
    @_highlightRecordsByPainter = new Map
    @steppingWdgts = new Set
    @widgetsReferencingOtherWidgets = new Set
    @appWindows = new Map
    @widgetsGivingErrorWhileRepainting = []
    @widgetsGivingErrorWhileStepping = []
    @widgetsWithMaybeChangedPaintBounds = []
    @widgetsWithMaybeChangedFullPaintBounds = []
    @widgetsThatMaybeChangedLayout = []
    # (h) LAST: from here on I am a corpse, and the two damage funnels below drop everything I try
    # to mark — see the _changed / _fullChanged overrides.
    @_dissolved = true

  #: drawing

  # A DISSOLVED WORLD MARKS NO DAMAGE. Every damage funnel routes its mark through the `world`
  # GLOBAL (Widget._changed pushes onto world.widgetsWithMaybeChangedPaintBounds, Widget._fullChanged
  # onto world.widgetsWithMaybeChangedFullPaintBounds) — so a mark made by a corpse AFTER the swap
  # would land a destroyed widget (this one) in the LIVE world's per-cycle queues, which is exactly
  # what the object-lifetime audit calls a zombie: the new world would then walk a dead world's
  # geometry on its way to paint.
  # This is the SECOND lock on that path, not the first — nothing pumps a corpse, because doOneCycle
  # returns at its dissolution seam and the animation loop reads the global. Both are cheap and the
  # failure they prevent is silent, so both stay.
  _changed: ->
    return if @_dissolved
    super

  _fullChanged: ->
    return if @_dissolved
    super

  #: lifecycle

  # --- THE SHARED STRUCTURAL TEARDOWN ----------------------------------------------------------
  # ONE core, two callers: resetWorld (which dissolves this world after it returns and constructs
  # the replacement) and loadWorldSnapshot (which KEEPS this world and refills it from the file).
  # It discharges TWO obligations. They have different lifetimes, different failure modes and
  # different gates, so a line added here belongs to one of them and should say which:
  #
  #   (A) THE WORLD DROPS EVERY REFERENCE TO WHAT fullDestroyChildren() JUST DESTROYED, and every
  #       piece of bookkeeping that assumed it still exists. Only observable where the world
  #       SURVIVES, so loadWorldSnapshot is the enforcer and world.teardownHygiene.* in
  #       ../Fizzygum-tests/scripts/serialization-roundtrip-headless.js is the measurement. On the
  #       resetWorld path these are free — that world is dissolved and, per fg vmtruth's
  #       reachability gate, unreachable — which is not the same as optional: the OTHER caller has
  #       no reconstruction to hide behind, and this is the half that rots if anyone forgets that.
  #
  #   (B) PAGE-LIFETIME STATE LETS GO OF WHAT WAS JUST DESTROYED. Class statics, class-level timer
  #       registries and module-level stores outlive every world the page builds, so discarding a
  #       world does not touch them: (B) is owed on BOTH paths, and a miss pins a corpse for the
  #       life of the page rather than merely dangling inside one world. The object-lifetime tier
  #       enforces it — the WORLD_INVENTORY_* audits and fg vmtruth. There are three (B) items
  #       below, each marked at its line.
  #
  # Each obligation has a plant that proves it is load-bearing where it claims to be. Removing
  # `@errorConsole = undefined` leaves a 3-test reset sequence green and fails the snapshot rig on
  # teardownHygiene.noDanglingSlots; removing `WorldWdgt.timeOfEventBeingProcessed = undefined`
  # fails the RESET path with WORLD_INVENTORY_DRIFT, even though that world is discarded a phase
  # later. Neither result is reachable by reading the contract — measure before trusting either.
  #
  # Restoring what the world should LOOK like afterwards is the CALLER's business, and since Arc C
  # the two answer it differently: resetWorld restores nothing at all, because its replacement is
  # born correct; the loader paints the file's contents back on. That split is what lets one core
  # serve both.
  #
  # WHY IT IS SHARED RATHER THAN MIRRORED. fullDestroyChildren() is what creates the dangling
  # references, and both callers run it — but neither caller's name said "and I am responsible for
  # the dangling refs", so the obligation kept being satisfied on one path and forgotten on the
  # other. The two drifted twice in two days, in OPPOSITE directions. A shared core makes "did the
  # other teardown get this too?" un-askable, which is the point; hand-synchronised twins are what
  # this replaces. It SHIPS in every profile — it is `core`-part code, and loadWorldSnapshot is a
  # product feature — whereas the harness's own seats at this reset travel with the `harness` part
  # (../Fizzygum-tests/Automator-and-test-harness-src/WorldTestSupport.coffee), so a test-only verb
  # could never have been the shared one. Every (A) leak below was measured surviving a real
  # loadWorldSnapshot, not argued.
  #
  # NoSettle tier: BOTH callers already wrap this in exactly ONE @_settleLayoutsAfter, so no
  # self-settling public setter may move in here. The loader calls setColor / wallpaper setPattern
  # OUTSIDE its settle wrap on purpose, and resetWorld needs neither — it builds a fresh world
  # rather than repainting this one. Mixing tiers here is how the flow-violation throw gets
  # reintroduced.
  _teardownWorldStructureNoSettle: ->
    # destroys the widget TREE and zeroes every per-class lastBuiltInstanceNumericID, giving the
    # clean id space a snapshot's restored iids need. Everything after it exists because it CANNOT
    # reach world-level state held outside the tree.
    @fullDestroyChildren()
    # THE HAND'S CARGO (a widget picked up, or mid float-drag) is world-owned state held OUTSIDE the
    # tree, so the destroy above cannot reach it — obligation (A). A load replaces everything and the
    # file does not contain the cargo, so it dies with the world it came from rather than landing on
    # the restored desktop at the next release. On the resetWorld path _softResetWorld has already
    # dropped it, so this finds nothing there. It sits BESIDE the tree destroy so that its destroy,
    # which re-marks damage like any other, precedes the cold-glyph and damage-queue filters below.
    @hand._discardCarriedWidgetNoSettle()
    # THE HIGHLIGHTS are world-level state NOT held in the widget tree, so fullDestroyChildren above does
    # NOT empty them: the declarations name the just-destroyed targets, and the records derived from them
    # are filed under just-destroyed painters. Tearing down with a highlight still active (nothing ever
    # called turnOffHighlight: the R2 highlight-tracking test leaves its highlight on to exercise exactly
    # this) leaks those dead references into whatever comes next, the world it is torn down for on the
    # LOAD path.
    @widgetsToBeHighlighted.clear()
    @_highlightRecordsByPainter.clear()
    @pinouts?.reset()
    # ...and the PINOUT twins of those three, which mirror them exactly. These used to be barred from
    # this core: the sets were declared inside `»>>` markers, so in a product build the fields did not
    # exist and clearing them threw — the strip boundary drew the seam, and the clears had to live with
    # the test-only caller. Arc 3 re-homed pinouts into the optional PinoutsOverlay collaborator, so the
    # soak below is correct in EVERY build (no overlay ⇒ nothing to reset) and the seam is gone.
    # the editor-focus selection is world-level state NOT held as tracked-tree bookkeeping: it is a bare
    # ref to a selected widget (which fullDestroyChildren above tears down), so just drop the dangling ref.
    # editorFocusWdgt itself is cleared in _softResetWorld, so the PULL update would compute undefined next cycle
    # regardless; the selected widget's own repaint clears its overlay. The host that painted its ring (a window
    # in its page gutter, a viewport in its margin) is a bare ref of the same kind, to a widget fullDestroyChildren
    # also tore down; the box of its ring goes with it, and so does the selected icon, a bare ref to an icon torn
    # down with it.
    @_editorSelectedWidget = undefined
    @_editorSelectionRingHost = undefined
    @_editorSelectionRingBox = undefined
    @_selectedIcon = undefined
    # the focused frame is a bare ref of the same kind, to a frame fullDestroyChildren just tore down.
    # The station re-derives it from the restored desktop on the next cycle, and the frames a load
    # re-adds derive their look while nothing is focused, so the station's flip finds them all unfocused.
    @_focusedFrame = undefined
    # where the editor focus stood at the station's last look holds bare refs of the same kind (the
    # focus and every widget above it); cleared to the look of no focus, which the restored world
    # starts from (_softResetWorld clears the focus itself), the undo answers of no subject included.
    @_focusChainSeen = undefined
    @_focusEditableSeen = false
    @_undoAnswersSeen = "false false"
    # DANGLING APP WINDOWS. The app-window registry holds widgets that fullDestroyChildren above
    # just destroyed, so it would keep DEAD references into the next test (or, on the load path,
    # into the rest of the session). StorageSorter's furniture marking reads it unconditionally, so
    # a dead ref there is walked every sort. The loader re-binds it from the snapshot afterwards
    # (step 6), which is exactly the teardown-empties / caller-fills split this core is built on.
    @appWindows.clear()
    # the error console is worse than a dead ref: _showErrorsHappenedInRepaintingStepInPreviousCycle
    # only builds one `if !@errorConsole?`, so a destroyed-but-non-undefined console makes every later
    # paint error in the page report into a dead widget -- silently swallowing the errors the
    # headless runners' fail-gate exists to catch. For a real user past a snapshot load, it silently
    # swallows every paint error for the rest of the session.
    @errorConsole = undefined
    # the last text the user edited (used by the document editor's align ops) -- a bare ref to a
    # widget fullDestroyChildren just destroyed.
    @lastEditedText = undefined
    # MY HISTORY (PanelWdgt._history, the desktop's undo) names widgets made on the desktop, moved there or
    # deleted from it. One that dies as my child lets itself go as it dies (PanelWdgt._reactToChildRemoved); every
    # one that does not -- resting in the
    # bin or on the shelf, which die whole below, or standing anywhere off the desktop -- dies in this teardown
    # unheard, and my history would go on naming it. The load keeps me, and the file carries no history (a
    # transient), so the restored desktop starts with nothing to undo, as a fresh world does; the next widget made on
    # me makes a new one.
    @_history = undefined
    @_stepsStamped = 0
    # EPHEMERAL WORLD-LEVEL COLLECTIONS, same shape as the highlights and the pinout sets above: none is
    # emptied by fullDestroyChildren (they are world state, not tree state) and none is emptied by
    # Widget._destroyNoSettle (which unregisters the dying widget from the registries of LIVE widgets --
    # stepping, the click-outside set, the caret, the editor focus, dataflow,
    # the hand's press bookings -- and leaves these ephemeral world-level collections outside its
    # remit). So tearing down
    # with a menu open or handles shown leaks dead refs into
    # whatever comes next -- the next test in the same headless process, or the loaded desktop.
    #   openPopUps / freshlyCreatedPopUps  mostRecentlyCreatedPopUp and the macro toolkit's
    #                             "the pop-up that just opened" both pick out of these
    #   popUpsMarkedForClosure    the next drain would close() an already-destroyed pop-up
    #   hierarchyOfClicked*       stale gesture bookkeeping (cleared per click, not per teardown)
    #   temporaryHandles...       dead resize/move handles
    @openPopUps.clear()
    @freshlyCreatedPopUps.clear()
    @popUpsMarkedForClosure.clear()
    @hierarchyOfClickedWdgts.clear()
    @hierarchyOfClickedMenus.clear()
    @temporaryHandlesAndLayoutAdjusters.clear()
    @pendingFractionalBookkeepingSeeds.clear()
    @pendingFractionalReRecords.clear()
    # ...and the drag-embed affordances, which are the same bug in a shape the list above does not
    # cover: the three *Declared records name the widget being dragged over, and the three *Wdgt
    # slots name overlays that ARE tree children, so fullDestroyChildren destroys them and leaves
    # every slot pointing at a corpse. The reconciler (addDragAffordanceWidgets) reads exactly
    # these six: a surviving declaration with a destroyed overlay makes it call
    # updateChargeDeclaration on the corpse, and a cleared declaration with a surviving slot makes
    # it fullDestroy() something already destroyed. Clearing the declarations alone is NOT enough --
    # the slots are what the reconciler tests for existence.
    # ⚠ This restores a CONTRACT; it is not a bug fix, and the difference is worth stating so nobody
    # re-derives it as a symptom. Three things narrow it: the hand rewrites all three declarations
    # every cycle it processes and clears them in its else-branch, so outside an in-flight drag all
    # six are already undefined; on the resetWorld path the world holding any corpses is itself
    # discarded a phase later; and even after a load-during-a-drag the next cycle SELF-HEALS (the
    # hand clears the declarations, then the reconciler destroys and nulls the overlay slots). What
    # is left is a real violation of the core's unconditional promise, observable in the window
    # between the teardown returning and the next cycle -- which is exactly where
    # world.teardownHygiene.dragAffordancesCleared reads it, because measured any later the
    # assertion passes with this clearing removed and is therefore vacuous.
    @dragEmbedChargeRingDeclared = undefined
    @dragEmbedLabelDeclared = undefined
    @dragEmbedLockBadgeDeclared = undefined
    @dragEmbedDockBandDeclared = undefined
    @dragEmbedChargeRingWdgt = undefined
    @dragEmbedLabelWdgt = undefined
    @dragEmbedLockBadgeWdgt = undefined
    # ...and the tool's feedback, the same shape: its declaration names a drawing this teardown destroys (and holds
    # the closure that paints it), and its widget is that drawing's child, destroyed with it. A mark writes the
    # declaration and a handler clears it, so it stands for as long as a pointer rests on a drawing; the reconciler
    # lets go of a destroyed surface's declaration and widget only at the next cycle, after the window the core's
    # promise covers, so both are cleared here.
    @toolFeedbackDeclared = undefined
    @toolFeedbackWdgt = undefined
    # ...and the tooltip, the same shape again: its declaration names the widget the pointer rested on and its
    # widget is my child, both destroyed by this teardown. The hand writes the declaration at every dispatch, so it
    # stands for as long as a pointer rests on a widget with a tip; the hand's own forget below lets go of the stay
    # behind it (ActivePointerWdgt._forgetGestureBookkeepingNoSettle), and the reconciler would let go of the
    # destroyed tip only at the next cycle, after the window the core's promise covers.
    @toolTipDeclared = undefined
    @toolTipWdgt = undefined
    # paint-error bookkeeping: errorsWhileRepainting is re-emptied every paint, but its companion
    # list never was, so it accumulated dead widgets for the whole life of the page. Its stepping twin likewise.
    @widgetsGivingErrorWhileRepainting = []
    @widgetsGivingErrorWhileStepping = []
    # ...and the paint reports already written to the console, so a world that keeps itself through a load tells
    # the console of a paint throw its new contents make, as a fresh world does (made again at the first one)
    @paintErrorReportsWritten = undefined
    # the current-event time register (the event-time clock the input consumers read --
    # multi-click staleness, the drag-charging ring's linger): between events it is stale
    # by definition, and across a teardown the next world's event clock may even REWIND
    # (synthetic test clocks restart) -- back to the declared "no event being processed"
    # default. ⭐ OBLIGATION (B): a world STATIC, so it survives the world being discarded and is
    # owed on both paths. The world-field ratchet cannot see it (it reads world FIELDS); the
    # inventory audit is what catches it drifting, and removing this line fires
    # WORLD_INVENTORY_DRIFT on the reset path.
    WorldWdgt.timeOfEventBeingProcessed = undefined
    # the HAND's gesture bookkeeping: the hand itself survives this teardown, so its
    # grab/press/drag-embed fields and armed multi-click records would keep DEAD
    # references to widgets fullDestroyChildren just destroyed -- and with the event
    # clock rewinding (above), a stale armed record could even RECOGNIZE a multi-click
    # across worlds. One verb owns the family (see its comment).
    @hand._forgetGestureBookkeepingNoSettle()
    # the damage-suppression depth: direct tampering (the serialization rig does it
    # deliberately) leaves it nonzero, and Widget._changed() drops marks while it is —
    # so a stuck depth means damage stops being recorded and the world stops repainting.
    # It is not serialized and not restored by the loader, so re-zeroing it is the only
    # thing that can put a loaded world back on its feet (the _repaintDamagedRects tripwire
    # heals mid-life corruption the same way).
    @_damageSuppressionDepth = 0
    # the one-shot "this info doc was already created" flags (InfoDocs.REGISTRY entries, set as
    # plain own booleans on the world): once set, InfoDocs.createNextTo early-returns, so the SAME
    # app launch silently builds NO info doc. Collected first, then deleted -- deleting while
    # iterating own props is not safe.
    # The loader's restore is ADDITIVE ONLY (`@[name] = val for own name, val of section.infoDocFlags`
    # -- it never deletes a flag the live world has and the file lacks), so without this clear a flag
    # set before a load would survive it FOREVER and that info doc could never be created again in
    # the loaded world. Teardown empties, loader fills.
    infoDocFlagNames = (name for own name of @ when WorldWdgt.isInfoDocFlagName name)
    delete @[name] for name in infoDocFlagNames
    # the storage containers (bin, shelf) are world-owned widgets that are never tree children, so
    # fullDestroyChildren above cannot reach them -- and they are SNAPSHOT ROOTS that neither caller
    # keeps: resetWorld's replacement world builds its own pair (finishWorldSetup), and
    # loadWorldSnapshot installs the file's (its step 6). So they die WHOLE here, chrome and
    # residents alike, and the world lets go of them -- obligation (A). Emptying them instead would
    # keep the two shells, and every load would then leak the pair (the bin's viewport, scroll bars
    # and button with it), pinned by the class `instances` registries and the dataflow index for the
    # life of the page. The gate is world.teardownHygiene.loadLeavesNoOrphanedWidgets in
    # ../Fizzygum-tests/scripts/serialization-roundtrip-headless.js.
    # ⚠ The destroys must sit HERE, BEFORE the cold-glyph filter and the damage-queue filters below:
    # a dying widget re-marks damage (so its pixels get erased), and a destroy placed after those
    # filters leaves its corpses queued -- measured: destroying the old pair from the loader instead
    # left 9 zombies in widgetsWithMaybeChangedFullPaintBounds.
    @binWdgt?._fullDestroyNoSettle()
    @shelfWdgt?._fullDestroyNoSettle()
    @binWdgt = undefined
    @shelfWdgt = undefined
    # the SWCanvas cold-glyph store holds LIVE WIDGET REFS between a cold placeholder draw and the
    # atlas-warm refresh that drains it. ⭐ OBLIGATION (B): a module-level array outside the world
    # entirely, so nothing above can have emptied it, discarding the world does not empty it either,
    # and on a page whose atlases are all warm the drain may never come.
    # It sits BESIDE the damage-queue filter below rather than after it: both must
    # follow every destroy (the bin/shelf destroys directly above included), but unlike the damage
    # queues this store feeds no repaint the reset caller is depending on, so their ordering
    # constraint neither reaches it nor is disturbed by it. Soaked because it is a boot-bundle
    # facility, reached the same way anyTextDirty reaches swCanvasAnyTextDirty.
    # ⚠ This pass covers the TREE and the two storage containers, which is everything this core
    # destroys — but it is not the last word on the reset path: _dissolveWorldNoSettle destroys the
    # hand and the world itself AFTER this returns, so those two are still `destroyed == false` right
    # here and survive the filter. Dissolution runs it a second time, once they are corpses. The load
    # path keeps its world and never dissolves, so for loadWorldSnapshot this call IS the whole story.
    window.swCanvasDropDestroyedColdGlyphEntriesForTeardown?()
    # the per-cycle damage queues (drained by the next _repaintDamagedRects) still hold
    # widgets destroyed above -- and destruction itself RE-MARKS them (a dying widget posts
    # damage so its pixels get erased), so this filter must be the teardown's LAST act,
    # after the bin/shelf destroys directly above have destroyed the containers and their
    # residents too. The seam contract ("no reference to anything just destroyed") wants the
    # dead entries gone NOW, not next frame. A filter, not a clear, because a SURVIVING widget's
    # pending damage is still owed a repaint: on the load path the restored desktop is painted
    # from marks made after this, but anything the teardown did not destroy keeps whatever it
    # had queued. (The reset path
    # does not depend on that -- this world is about to be dissolved, and the world that replaces it
    # marks its own whole screen in its constructor.)
    @widgetsWithMaybeChangedPaintBounds = (w for w in @widgetsWithMaybeChangedPaintBounds when !w.destroyed)
    @widgetsWithMaybeChangedFullPaintBounds = (w for w in @widgetsWithMaybeChangedFullPaintBounds when !w.destroyed)
    # the currently-painting register: nothing is painting at this seam, but the paint
    # loop's ERROR path can leave the last (possibly just-destroyed) painter here -- a
    # dead ref the seam contract forbids.
    @paintingWidget = undefined

  #: menus

  # ONE desktop menu, with no fork on which HTML file booted the world. What a desktop can offer
  # does not depend on the page: it depends on which PARTS shipped and whether dev mode is on, and
  # both of those are asked directly below, per item, where they are true facts about capability.
  #   ⚠ `isIndexPage` is false ONLY on the test harness, so a fork on it is a fork between "the
  # product" and "the tests" — a distinction the menu has no business drawing. It also compounded
  # rather than composed with the dev-mode gate: the six items its own comment called
  # "unconditional now, so the homepage gains them" sat inside `if @isDevMode` AND behind the
  # fork's early return, so a product desktop offered four rows, gained nothing from dev mode, and
  # had no row with which to turn dev mode on in the first place.
  #   ⚠ The per-item guards are deliberate rather than one contributor list appended at the end,
  # because the items INTERLEAVE (the demo tree before inspect, the code browser and the test menu
  # straight after it) and a single append point cannot reproduce that order.
  buildContextMenu: ->

    # titled with my human name in every mode ("Desktop"), which my header shows in capitals
    menu = new MenuWdgt @, target: @, title: @colloquialName()

    # DEV ONLY — the demo tree, and the bulk operations that reach every widget in the world.
    # `world.parts.isAvailable "demos"` is false in a production build, so those two are not
    # offered there even with dev mode on: the part gate is about what SHIPPED, the dev gate about
    # what is being SHOWN, and an item can need both.
    if @isDevMode
      menu.addMenuItem "Demo", @, "popUpDemoMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "sample widgets"  if world.parts.isAvailable "demos"
      menu.addLine()
      menu.addMenuItem "Delete all", @, "closeChildren"
      menu.addMenuItem "Move all inside", @, "keepAllSubwidgetsWithin", toolTip: "keep all subwidgets\nwithin and visible"

    # EVERY DESKTOP — look at it, size it, colour it, paper it, and say how you are driving it.
    # None of these is a developer's tool: they are what owning a desktop means.
    menu.addMenuItem "Inspect", @, "inspect", toolTip: "open a window on\nall properties"
    # DEV ONLY, as the Dev tools menu holding the same row is, and only where the inspector's part
    # SHIPPED (a `lean` build ships none, so no row is offered there): the code browser, opened by the
    # Dev tools row's own action, which awaits that part and then the reflective layer
    # (MenusHelper.openCodeBrowser), so the production desktop reaches it without the demos part
    menu.addMenuItem "Code browser", menusHelper, "openCodeBrowser", toolTip: "open a window\non all the code"  if @isDevMode and world.parts.isAvailable "meta-tools"
    menu.addMenuItem "Test menu", @, "popUpDemoTestMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "debugging and testing operations"  if @isDevMode and world.parts.isAvailable "demos"
    menu.addLine()
    menu.addMenuItem "Fit whole page", @, "stretchWorldToFillEntirePage", toolTip: "let the World automatically\nadjust to browser resizings"
    menu.addMenuItem "Color…", @, "popUpColorSetter", toolTip: "choose the World's\nbackground color"
    menu.addMenuItem "Wallpapers", @wallpaper, "wallpapersMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "choose a wallpaper for the Desktop"
    menu.addLine()

    if Automator?
      menu.addMenuItem "System tests", @, "popUpSystemTestsMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: ""

    # the switch, and it goes both ways from every page — a desktop that cannot be switched INTO
    # dev mode is a desktop whose developer affordances do not exist
    if @isDevMode
      menu.addMenuItem "Switch to user mode", @, "toggleDevMode", toolTip: "disable developers'\ncontext menus"
    else
      menu.addMenuItem "Switch to dev mode", @, "toggleDevMode"

    menu.addMenuItem "New folder", @, "makeFolderFromMenu"
    menu.addMenuItem "Save world snapshot…", @, "saveWorldSnapshotToFile", toolTip: "save the whole desktop\nto a *.fzw.json file"
    menu.addMenuItem "Open from file…", @, "openFromFile", toolTip: "load a widget or world\nfrom a *.fzw.json file"
    menu



  #: structure

  create: (aWdgt) ->
    aWdgt.pickUp()

  # Wrap a content widget in a window, size and place it, add it to the world --
  # the windowed sibling of `create`. Returns the window. The single home for the
  # "fresh window" wrap (windowed apps' buildWindow, demoMenus' window demos, the
  # inspector/console/prompt spawners). Titled / _applyExtent windows build directly.
  # A framed CITIZEN (a FrameWdgt subclass that IS its own window -- Frame-model
  # plan §5.B) passes through un-wrapped: it is sized and placed directly.
  #   A window opened around a widget FOCUSED AS A WHOLE selects it: such a widget shows its own
  # selection from the start (a spreadsheet rings its selected cell), so the editing tools and the
  # keys act on it at once, as they would after a click in it. A program's way to put a widget in a window of its
  # own on the desktop: answers the window.
  # scripting API
  openFrameWith: (contentWidget, extent, position) ->
    wm = @_frameAround contentWidget
    wm.setExtent extent
    wm._applyMoveTo position
    wm._moveWithin @
    @add wm
    @_setEditorFocusNoSettle wm.contents if wm.contents?.focusesAsAWhole?()
    wm

  # The sibling funnel for a payload that names its OWN box: the opener says WHERE and the payload
  # says HOW BIG (FrameWdgt.sizeToPayloadNaturalExtent). Every free-floating toolbar comes through
  # here, which is what makes ONE derivation serve them all instead of a size constant per
  # toolbar. The framed payload then rides the funnel above, which passes a frame through
  # un-wrapped and places it exactly as it places any fresh window.
  openFrameHuggingPayload: (contentWidget, position) ->
    wm = @_frameAround contentWidget
    wm.sizeToPayloadNaturalExtent()
    @openFrameWith wm, wm.extent(), position

  # A framed CITIZEN is already its own window; anything else gets wrapped.
  _frameAround: (contentWidget) ->
    return contentWidget if contentWidget.isFrame?()
    new FrameWdgt contentWidget

  # THE DESKTOP'S WINDOWS, the front one first: each of my children that is a top-level window
  # (FrameWdgt.isTopLevelWindow), seen through a transform island that wraps one (_frameSeenThroughIslands), shown
  # or not -- a collapsed window, or a hidden one, is a window still. An icon, the clock, an inspector with no
  # window and a pop-up open for a moment are none; a pinned pop-up is one. A program's list of the windows a
  # person sees on the desk; the focused frame is the first of them that shows (_deriveFocusedFrame).
  # scripting API
  windows: ->
    frames = []
    for child in @children by -1
      frame = @_frameSeenThroughIslands child
      frames.push frame  if frame?.isTopLevelWindow()
    frames

  # THE DESKTOP'S WIDGETS, the front one first: each widget standing on the desktop -- a window, an icon, a shortcut,
  # a widget put there by a program or a drop -- seen through a transform island that turns one
  # (_widgetSeenThroughIslands), as a person sees it standing there and as the program that turned it holds it. A
  # handle, a caret and a pop-up open for a moment (a transient frame: FrameWdgt.isTransientPopUp) are none; the windows
  # among them are what windows answers. A program's way to learn what a call put on the desktop or took off it.
  # scripting API
  desktopWidgets: ->
    widgets = []
    for child in @childrenNotHandlesNorCarets() by -1
      widget = @_widgetSeenThroughIslands child
      widgets.push widget  unless widget.isTransientPopUp?()
    widgets

  # THE FRONT WINDOW TITLED `title` (windows), or undefined where none is. A title is read as the window keeps it,
  # its title piece's text (FrameWdgt._retitleNoSettle, the one write of it): the words its strip shows, as stored,
  # before any display case it shows them in (FrameWdgt._titleDisplayCase), matched whole and in their case ("Bin",
  # "Drawings Maker"). A program finds a window by what it is called, as a person does.
  # scripting API
  windowTitled: (title) ->
    for frame in @windows()
      return frame  if frame.label?.text is title
    undefined

  #: menus

  # The demo/parts-bin menu and the layout-tests menu. They stay on the WORLD (not in DemoMenus)
  # because they are bound as world ACTIONS: the world menu names them on `@`, and a SystemTest
  # builds a MenuItemWdgt wired to (world, "popUpDemoMenu") to exercise button float-drag
  # semantics. Their CONTENT is what is dev-only, and it is reached through @widgetFactory /
  # demoMenus, both absent from a production build -- where nothing links here either, since
  # the world menu offers "Demo" only when DemoMenus ships.
  # ONE catalogue (arc 3 phase 7). This forked on isIndexPage too — a short "parts bin" on the
  # product page and a long "make a widget" on the harness page — so the two disagreed both on
  # WHICH widgets you could make and on whether a palette arrived bare or wrapped in a window.
  # The union below keeps every distinct item from both; the window-wrapped palettes keep an
  # explicit label rather than silently replacing the bare ones.
  # The one item of the demo menu that reaches the LAZY `demos` part, routed through core so the
  # menu itself can still be BUILT synchronously -- the menu's other items are all widgetFactory's,
  # and offering "Demo" only says the part is available, never that it has arrived. Deferring the
  # whole popUpDemoMenu instead would move every item a world cycle later for the sake of one.
  # ⚠ The delegate is `demoMenus.analogClock`, which is a one-liner over the CORE AnalogClockWdgt --
  # so this awaits the part for the sake of where the method lives, not what it builds. If the demo
  # menu is ever reorganised, this item wants to become a plain widgetFactory entry and lose the
  # await entirely.
  createDemoAnalogClock: ->
    world.parts.whenAllLoaded ["demos"], ->
      window.demoMenus ?= new DemoMenus
      window.demoMenus.analogClock()

  # THE DOOR into the demo family's "Test menu", from the world menu AND from any widget's context
  # menu. `demos` is a LAZY part, so three things have to be true here and none is the obvious one:
  #
  # ⚠ 1. The menu ITEM's visibility asks `world.parts.isAvailable "demos"`, never `if DemoMenus?`.
  # For a lazy part an undefined class means BOTH "this artifact never shipped it" and "nobody has
  # fetched it yet", and those want opposite answers -- hide the entry forever, versus offer it and
  # fetch on click. Only the part-level question separates them.
  #
  # ⚠ 2. The item's target is `world`, not the widget and not the `demoMenus` singleton. The menu
  # binds its target when the menu is BUILT and on a lazy build there is no singleton yet to bind;
  # and it lives on WorldWdgt rather than Widget because a public member on Widget's prototype is
  # listed by every inspector, which churns the inspector-list references (measured: it failed
  # SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly, whose fixture is a RectangleWdgt).
  # The widget being inspected arrives through the ARGUMENTS instead.
  #
  # ⚠ 3. The singleton is built HERE on first use, inside the whenAllLoaded callback, naming the
  # class outright: check-part-edges reads that await as the guard of every line indented under it.
  # On a page that forces every part eager (the harness, index-sw.html) startWorld already built it,
  # whenAllLoaded runs inline, and this whole path stays byte-identical to what the suite has always
  # measured.
  popUpDemoTestMenu: (widgetOpeningThePopUp, targetWidget) ->
    world.parts.whenAllLoaded ["demos"], ->
      # door-callback law (PartsRegistry's header): both subjects can die during the fetch,
      # and a menu built for a corpse dispatches its every row at a destroyed widget
      return if widgetOpeningThePopUp?.destroyed or targetWidget?.destroyed
      window.demoMenus ?= new DemoMenus
      window.demoMenus.testMenu widgetOpeningThePopUp, targetWidget

  popUpDemoMenu: (widgetOpeningThePopUp) ->
    menu = new MenuWdgt widgetOpeningThePopUp, target: @, title: "make a widget"
    menu.addMenuItem "Rectangle", @widgetFactory, "createNewRectangleWdgt"
    menu.addMenuItem "Box", @widgetFactory, "createNewBoxWdgt"
    menu.addMenuItem "Circle box", @widgetFactory, "createNewCircleBoxWdgt"
    menu.addLine()
    menu.addMenuItem "Slider", @widgetFactory, "createNewSliderWdgt"
    menu.addMenuItem "Panel", @widgetFactory, "createNewPanelWdgt"
    menu.addMenuItem "Viewport", @widgetFactory, "createNewViewportWdgt"
    menu.addMenuItem "Canvas", @widgetFactory, "createNewCanvas"
    menu.addMenuItem "Handle", @widgetFactory, "createNewHandle"
    menu.addLine()
    menu.addMenuItem "String", @widgetFactory, "createNewString"
    menu.addMenuItem "Text", @widgetFactory, "createNewText"
    menu.addMenuItem "Tool tip", @widgetFactory, "createNewToolTipWdgt"
    menu.addMenuItem "Speech bubble", @widgetFactory, "createNewSpeechBubbleWdgt"
    menu.addLine()
    menu.addMenuItem "Gray scale palette", @widgetFactory, "createNewGrayPaletteWdgt"
    menu.addMenuItem "Color palette", @widgetFactory, "createNewColorPaletteWdgt"
    menu.addMenuItem "Color picker", @widgetFactory, "createNewColorPickerWdgt"
    menu.addMenuItem "Gray scale palette in window", @widgetFactory, "createNewGrayPaletteWdgtInWindow"
    menu.addMenuItem "Color palette in window", @widgetFactory, "createNewColorPaletteWdgtInWindow"
    menu.addLine()
    menu.addMenuItem "Analog clock", @, "createDemoAnalogClock"
    menu.addMenuItem "Animation demo", @widgetFactory, "createNewAnimationDemo"
    menu.addMenuItem "Pen", @widgetFactory, "createNewPenWdgt"

    menu.addLine()
    menu.addMenuItem "Layout tests", @, "layoutTestsMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "sample widgets"
    menu.addLine()
    menu.addMenuItem "Under the carpet", @widgetFactory, "underTheCarpet"

    menu.popUpAtHand()

  layoutTestsMenu: (widgetOpeningThePopUp) ->
    menu = new MenuWdgt widgetOpeningThePopUp, target: @, title: "Layout tests"
    menu.addMenuItem "Adjuster widget", @widgetFactory, "createNewStackElementsSizeAdjustingWdgt"
    menu.addMenuItem "Adder/droplet", @widgetFactory, "createNewLayoutElementAdderOrDropletWdgt"
    menu.addMenuItem "Test screen 1", @widgetFactory, "setupTestScreen1"
    menu.popUpAtHand()
    
  
  # THE DEVELOPER MODE SWITCHED, either way (my menu's "Switch to user mode" and "Switch to dev mode").
  # What the mode decides is read where it is used -- a menu asks it as it is built -- so whatever is
  # built after the switch is the new mode's by itself. A widget already SHOWING something by the mode is
  # told, in ONE settle, as a code change tells every widget (noteCodeChanged): every widget that answers
  # _devModeChangedNoSettle (an inspector's Children list, whose verbs band stands in developer mode
  # only: ObjectListWdgt). As there, the walk goes over the widgets standing when it BEGINS, never over
  # the live set an answer changes: a widget an answer builds is built in the new mode and is not told,
  # and one an answer destroys before its turn is not told. A write of the flag itself (boot's, a world
  # snapshot's, a test's) tells no one.
  toggleDevMode: ->
    @isDevMode = not @isDevMode
    @_settleLayoutsAfter =>
      for eachWidget in Array.from(Widget.instances) when !eachWidget.destroyed
        eachWidget._devModeChangedNoSettle?()
      return
    return


  #: undo

  # WHAT AN UNDO ACTS ON -- the subject of the undo protocol's undo and canUndo, for the Undo cell of a toolbar and
  # the undo key (focusVerbForKey):
  #   - the live caret, while the text it edits stands in `hostWindow`'s reach or no window is given: inside a text
  #     the keys are the text's, a letter or so at a time, whatever else was done since;
  #   - else, of the keepers in the REACH of the editor focus (UndoHistory.keepersInReachOf: the page the focus stands on
  #     and every surface and text standing on that page; off any page, the focus alone), THE ONE WHOSE STEP IS THE
  #     NEWEST (undoStamp). So an undo takes back the last thing done on the page a person works on, whatever is
  #     selected there: a widget made, moved, resized or removed on it, or on a panel standing on it, or the typing of
  #     a text box on it, a whole edit at a time (StringWdgt.undo). The focus is the one the editing tools may act on
  #     (editableEditorFocus: within `hostWindow`'s reach, else the window's own subject, never content in view mode
  #     nor anything on no screen);
  #   - else, with no step in the reach, its first keeper (the page, or the focus alone), which answers that it
  #     cannot; undefined with no focus, or none that keeps steps.
  # PUBLIC query: what moves its answer is announced (noteUndoAnswersChanged, the focus's own announcements, and my
  # once-per-cycle look, _keepEditingOnScreenNoSettle), so a cell's look follows it.
  undoSubject: (hostWindow) ->
    @_historySubject hostWindow, true

  # WHAT A REDO ACTS ON -- the subject of the undo protocol's redo and canRedo, for the Redo cell of a toolbar and
  # the redo key: as undoSubject, by the step taken back last in the reach (redoStamp). It can be another keeper than
  # the undo's: with a text's typing taken back and a shape's move still to take back, the redo is the text's and
  # the undo the page's. PUBLIC query, announced as undoSubject is.
  redoSubject: (hostWindow) ->
    @_historySubject hostWindow, false

  # The core of the two: the subject of an undo (`back` true) or of a redo.
  _historySubject: (hostWindow, back) ->
    return @caret if @caret? and (!hostWindow? or hostWindow.contents?.isAncestorOf @caret.target)
    focus = @editableEditorFocus hostWindow
    return undefined  unless focus?
    keepers = UndoHistory.keepersInReachOf focus
    subject = keepers[0]
    newest = 0
    for keeper in keepers
      stamp = (if back then keeper.undoStamp() else keeper.redoStamp()) ? 0
      [subject, newest] = [keeper, stamp]  if stamp > newest
    subject

  # THE VERB I TAKE A KEY FOR, or undefined:
  #   - a HISTORY verb, "undo" or "redo", when the key pressed with these modifiers is that chord on the person's
  #     keyboard (CaretWdgt.historyVerbFor, the one reading of a chord and Shift, with the family a caret reads) and
  #     the verb has a subject (undoSubject, redoSubject);
  #   - an ITEM verb, on the selected item the keys act on (_itemTakingKeys), with none of Ctrl, Alt and Meta held:
  #     "delete" for Delete and Backspace; "nudge" for an arrow (WorldWdgt.arrowDirectionOf), with Shift or
  #     without, where no layout places the item's figure (Widget.isFreeFloating).
  # None while a caret is live: its keys are its own (CaretWdgt.processKeyDown), a rule the key route
  # (KeydownInputEvent.processEvent) leaves to me. Asked where the browser's own default is kept off a key I take
  # (keyIsACommand), and by the key's own route (pressKey), once the editor focus has left the key to me, so a caret
  # the focus built for it (a sheet's edit left open) keeps it.
  focusVerbForKey: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    return undefined if @caret?
    verb = CaretWdgt.historyVerbFor key, code, shiftKey, ctrlKey, altKey, metaKey, @user.keyboardFamily
    return (verb if @_historySubject(undefined, verb is "undo")?)  if verb?
    return undefined  if ctrlKey or altKey or metaKey
    item = @_itemTakingKeys()
    return undefined  unless item?
    return "delete"  if key is "Delete" or key is "Backspace"
    "nudge"  if WorldWdgt.arrowDirectionOf(key)? and item._enclosingIslandFigure().isFreeFloating()

  # THE DIRECTION OF AN ARROW KEY, as [dx, dy] in unit steps, right and down positive, or undefined for any other
  # key. Read by whoever moves something on the arrows: my nudge of the selected item (pressKey), a spreadsheet's
  # move of its selection (SimpleSpreadsheetWdgt).
  @arrowDirectionOf: (key) ->
    switch key
      when "ArrowRight" then [1, 0]
      when "ArrowLeft" then [-1, 0]
      when "ArrowDown" then [0, 1]
      when "ArrowUp" then [0, -1]

  # THE SELECTED ITEM THE KEYS ACT ON, or undefined: the widget wearing the selection ring (_widgetBeingEdited: what
  # an op acts on, never content in view mode), where the surface it stands on keeps as a step what a person does to
  # it (PanelWdgt.surfaceKeepingStepsOf: a slide's page being edited, a plain panel, the desktop). So a key acts
  # only where an undo takes it back. Never in a document's flow nor in a folder, which keep no such step; never on a
  # window's content, which stands on its window (a page ringed while nothing on it is selected, the widget a plain
  # window shows: the window itself, selected, is the item, and its content's menu still deletes it); never on a
  # widget with no ring, a shape selected on the desktop among them.
  _itemTakingKeys: ->
    ringed = @_widgetBeingEdited()
    ringed  if ringed? and PanelWdgt.surfaceKeepingStepsOf(ringed)?

  # A KEY GOES DOWN: the keyboard's one funnel, through which a keydown event (KeydownInputEvent.processEvent) and a
  # program typing (the macro toolkit's script mode: src/macros/CLAUDE.md, "Drive mode") both hand me a key, with the
  # modifiers held as it goes down. ONE of these takes it, the first that can:
  #   - the live caret, whose keys are its own (CaretWdgt.processKeyDown);
  #   - with no caret live, the editor focus, where it takes keys of its own (it answers processKeyDown: a spreadsheet,
  #     for the keys of its grid; a text, for Shift with a movement key while a drag's selection stands in it) and
  #     answers true, that this key was one of them;
  #   - else I, by the verb I take the key for (focusVerbForKey, none while a caret is live):
  #       - a history verb is sent to its subject (undoSubject, redoSubject), as it stands, while its query (canUndo /
  #         canRedo, as the Undo and Redo cells ask: their rows' onlyWhile, CoreCommands) says the verb has something to act
  #         on: a key with nothing to undo does nothing, where a drawing asked to undo nothing refuses a program in
  #         words (StretchableCanvasWdgt._undoNoSettle). A verb that refuses all the same -- a drawing in the middle
  #         of a stroke -- is said by its subject in a bubble beside the hand (Refusal.saidBy), as the Undo cell's
  #         press says it;
  #       - "delete" closes the selected item as a person closes it (Widget.closeAsAStep, the menu's Delete): it
  #         rests in the bin, a step of the surface it stood on, which is the focus then, so the undo keys put it
  #         back;
  #       - "nudge" has the surface the item stands on move it one pixel the arrow's way, ten with Shift held, a
  #         step of that surface (PanelWdgt.nudgeAsAStep).
  #     Each act is a public verb of what it acts on, which settles its own change.
  #   WHO TAKES THE KEY IS DECIDED AS IT ARRIVES. A caret built while the key is handled (world.edit from inside a
  # handler -- a Tab hop's switchTextFieldFocus, a spreadsheet starting a cell edit on a printable key or on Enter) is
  # not handed it by me: handed it as well, one Tab press hopped through every entry field (each new caret handled
  # the same Tab), and an edit-starting key was delivered twice (a seeded character typed twice; Enter-to-edit
  # accepted at once). A focus that builds a caret for the key hands it over itself where it means to (a sheet's edit
  # left open resumes: SimpleSpreadsheetWdgt.processKeyDown).
  #   A key the focus leaves is mine. The rule that while a caret is live the keys are its own is stated once where
  # I would act (focusVerbForKey, which answers none then), so a key the focus built a caret for and then left is not
  # acted on by me either. A key's release goes to no one (KeyupInputEvent).
  pressKey: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    if @caret?
      @caret.processKeyDown key, code, shiftKey, ctrlKey, altKey, metaKey
    else unless @editorFocusWdgt?.processKeyDown?(key, code, shiftKey, ctrlKey, altKey, metaKey) is true
      verb = @focusVerbForKey key, code, shiftKey, ctrlKey, altKey, metaKey
      switch verb
        when "undo", "redo"
          subject = @_historySubject undefined, verb is "undo"
          Refusal.saidBy subject, (=> subject[verb]())  if subject[if verb is "undo" then "canUndo" else "canRedo"]()
        when "delete" then @_itemTakingKeys().closeAsAStep()
        when "nudge"
          item = @_itemTakingKeys()
          [dx, dy] = WorldWdgt.arrowDirectionOf key
          reach = if shiftKey then 10 else 1
          PanelWdgt.surfaceKeepingStepsOf(item).nudgeAsAStep item, new Point dx * reach, dy * reach
    return

  # WHETHER A KEY IS ACTED ON AS A COMMAND, so that the browser's own default must stay off it (the arrows, Home and
  # End scroll the page; asked by BrowserInputBridge._theWorldActsOnAsCommand for both of its listeners). The question
  # goes the key's own way (pressKey), to each that may take it: a live caret answers for its verbs
  # (CaretWdgt.actsOnKeyAsCommand, through CaretWdgt.verbFor, the one definition its own keystroke handling reads
  # too), and no one else is asked; with none, the editor focus where it takes keys (a spreadsheet in selection mode
  # for the arrows it moves on, a text for the keys that extend a selection standing in it), or I, for a key I read
  # as a verb (focusVerbForKey: an undo chord, Delete and the arrows on the selected item). Typing is never one.
  #   Named apart from the question it puts to the caret and to the focus (actsOnKeyAsCommand): I am the editor focus
  # myself after a click on the bare desktop, and as one I take no key.
  # PUBLIC query.
  keyIsACommand: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    return (@caret.actsOnKeyAsCommand key, code, shiftKey, ctrlKey, altKey, metaKey) is true  if @caret?
    (@editorFocusWdgt?.actsOnKeyAsCommand?(key, code, shiftKey, ctrlKey, altKey, metaKey) is true) or
      (@focusVerbForKey key, code, shiftKey, ctrlKey, altKey, metaKey)?


  #: editing

  # THE TEXT WHOSE SELECTION A COPY TAKES: the text being edited, or, with no edit under way, the text a
  # drag left a selection standing in (ActivePointerWdgt.textWithStandingSelection: a text that takes no
  # typing where it stands -- content in view mode, read-only code -- is selected with no caret in it).
  # undefined where neither stands. Asked by the clipboard's funnel (ClipboardInputEvent.fromBrowserEvent)
  # and by a macro's copy (MacroToolkit).
  textHoldingSelection: ->
    @caret?.target ? @hand.textWithStandingSelection

  # edit self-settles via the public add / fullDestroy (EACH opens its own settle) exactly as it always has --
  # every event-time editing caller (inspectors, text fields) depends on that unchanged timing. _editNoSettle
  # shares the IDENTICAL caret-teardown-and-creation body via a strategy thunk (the _stopEditingTearingCaretDownWith
  # pattern below), but routes it through the NON-settling _fullDestroyNoSettle / _addNoSettle for a caller ALREADY
  # inside a layout flush/pass -- a dataflow connection sink delivering into a prompt slider's editable field
  # (PromptWdgt._takeSliderValueConnector -> StringWdgt._editNoSettle), where the public self-settling add /
  # fullDestroy would throw the flow-rule (Widget._settleLayoutsAfter's re-entrancy throw).
  # thin-wrap-exempt: shares its body with _editNoSettle via a teardown/add-strategy thunk -- NOT the bare
  # @_settleLayoutsAfter => @_editNoSettle wrap.
  edit: (aStringWidgetOrTextWidget) ->
    @_editTearingAndAddingCaretWith aStringWidgetOrTextWidget,
      ((caret) -> caret.fullDestroy()),
      ((parent, caret) -> parent.add caret)

  _editNoSettle: (aStringWidgetOrTextWidget) ->
    @_editTearingAndAddingCaretWith aStringWidgetOrTextWidget,
      ((caret) -> caret._fullDestroyNoSettle()),
      ((parent, caret) -> parent._addNoSettle caret)

  _editTearingAndAddingCaretWith: (aStringWidgetOrTextWidget, tearDownCaret, addCaret) ->
    # No "is it editable?" here: that is asked where an edit STARTS -- a person's by the text
    # (StringWdgt.isTextEntryField), a program's scripting door by StringWdgt.editAt, which refuses -- and the
    # starts the system makes itself (a prompt's field, a sheet mounting its cell editor, the hand-off to the
    # pop-out editor) edit the text they mean to.

    # there is only one caret in the World, so destroy
    # the previous one if there was one.
    if @caret
      # empty the previously ongoing selection
      # if there was one.
      previouslyEditedText = @lastEditedText
      @lastEditedText = @caret.target
      if @lastEditedText != previouslyEditedText
        @lastEditedText.clearSelection()
      @caret = tearDownCaret @caret
      # the edit of the text left ends here, unless the new edit is of that very text (a press back in it)
      @_editOfTextEnded @lastEditedText, tearDownCaret  unless @lastEditedText is aStringWidgetOrTextWidget

    # create the new Caret
    @caret = new CaretWdgt aStringWidgetOrTextWidget
    addCaret aStringWidgetOrTextWidget.parent, @caret
    # a live caret is what the undo cells and keys act on (undoSubject), whether or not the focus moved
    @noteUndoAnswersChanged()

    # THE STARTING TAP DECIDES: an edit begun by a finger summons the on-screen keyboard, one begun
    # by a mouse or a pen does not (see BrowserInputBridge.initVirtualKeyboard, which keys the same way).
    if @hand.pointerType is 'touch' and WorldWdgt.preferencesAndSettings.useVirtualKeyboard
      @browserInput.initVirtualKeyboard()
      # For touch devices, giving focus on the textbox causes
      # the keyboard to slide up, and since the page viewport
      # shrinks, the page is scrolled to where the texbox is.
      # So, it is important to position the textbox around
      # where the caret is, so that the changed text is going to
      # be visible rather than out of the viewport.
      pos = @getCanvasPosition()
      @browserInput.inputDOMElementForVirtualKeyboard.style.top = @caret.top() + pos.y + "px"
      @browserInput.inputDOMElementForVirtualKeyboard.style.left = @caret.left() + pos.x + "px"
      @browserInput.inputDOMElementForVirtualKeyboard.focus()
    
    # Widgetic.js provides the "slide" method but I must have lost it
    # in the way, so commenting this out for the time being
    #
    #if WorldWdgt.preferencesAndSettings.useSliderForInput
    #  if !aStringWidgetOrTextWidget.parentThatIsA MenuWdgt
    #    @slide aStringWidgetOrTextWidget
  
  # Editing can stop because of four reasons:
  #   cancel (user hits ESC)
  #   accept (on string widget, user hits enter)
  #   user clicks/floatDrags another widget
  #   the text leaves the screen: it dies (Widget._destroyNoSettle), or it is put away -- closed to the
  #   bin, hidden, collapsed -- and the world's screen station ends the edit (_keepEditingOnScreenNoSettle)
  # Tearing the caret down re-fits the text it was editing, so stopEditing self-settles -- but ONLY
  # when there is a caret (no caret -> no geometry change -> no flush). The public method tears the
  # caret down via fullDestroy (which self-settles); _stopEditingNoSettle tears it down via the
  # non-settling _fullDestroyNoSettle, for callers already inside a layout flush (Widget._destroyNoSettle
  # stopping editing while it destroys a widget that contains the caret). Both share the body below.
  # thin-wrap-exempt: CONDITIONAL self-settle (only when a caret exists), shared with _stopEditingNoSettle
  # via a teardown-strategy thunk -- not the bare @_settleLayoutsAfter => @_stopEditingNoSettle wrap.
  stopEditing: ->
    @_stopEditingTearingCaretDownWith (caret) -> caret.fullDestroy()

  _stopEditingNoSettle: ->
    @_stopEditingTearingCaretDownWith (caret) -> caret._fullDestroyNoSettle()

  _stopEditingTearingCaretDownWith: (tearDownCaret) ->
    if @caret
      @lastEditedText = @caret.target
      @lastEditedText.clearSelection()
      @caret = tearDownCaret @caret
      @_editOfTextEnded @lastEditedText, tearDownCaret
      # with no caret live, the undo cells and keys act on the editor focus again (undoSubject), whether or
      # not the focus moved
      @noteUndoAnswersChanged()

    # the virtual keyboard's hidden input is removed
    if @browserInput.inputDOMElementForVirtualKeyboard
      @browserInput.inputDOMElementForVirtualKeyboard.blur()
      document.body.removeChild @browserInput.inputDOMElementForVirtualKeyboard
      @browserInput.inputDOMElementForVirtualKeyboard = undefined
    @worldCanvas.focus()

  # AN EDIT OF `text` HAS ENDED, its caret just torn down (both teardowns above; a press back in the text being
  # typed keeps its edit, so it reaches neither): a text that goes when an edit ends with it empty
  # (TextWdgt.goesWhenLeftEmpty: one the text tool opened) and is empty goes, destroyed through `destroy`, the
  # strategy the caret was torn down by -- a full destroy, settling or not as the teardown runs. On a drawing its
  # pending stamp goes with it (StretchableCanvasWdgt._reactToChildRemoved). Gone, it has no parent, so an accept
  # or a cancel the caret escalates from it next reaches no one (CaretWdgt.accept, CaretWdgt.cancel,
  # Widget.escalateEvent). Any other text is told its edit ended, where it hears it (asked through ?():
  # TextWdgt.noteEditEnded, which ends a text box's first edit: from then on its letters fit its box). A text
  # already destroyed is left alone (its own death ended the edit: Widget._destroyNoSettle).
  _editOfTextEnded: (text, destroy) ->
    unless text.destroyed
      if text.goesWhenLeftEmpty and text.text is "" then destroy text else text.noteEditEnded?()
    return

  #: notifications

  # Chokepoint mark for the eager storage sort (StorageSorter): called after
  # any event that may change which storage container a widget belongs in --
  # the reference tracker's mutations, wire add / un-wire / wire-holder death
  # (liveness follows wires too -- graph-edges plan §4.3), close filing,
  # arrivals into/departures from an open bin window, app-window registrations,
  # snapshot restore. Mark-only and O(1), so it is safe inside bulk destroy
  # storms; the sort itself drains once per cycle in doOneCycle.
  noteStorageMembershipMayHaveChanged: ->
    @storageSorter.noteMembershipMayHaveChanged()

  #: storage

  # WHAT RESTS IN THE BIN, by data: the widgets resting there, each seen through a transform island that turns it
  # (_widgetSeenThroughIslands), as the desktop's widgets are: a turned widget rests in its island, as every re-home
  # moves it (Widget._enclosingIslandFigure), and is listed as itself, the widget a program holds. The bin
  # holds what is LOST and the shelf what is closed but still reached, and a sort that may still be
  # pending from this very cycle is run first (StorageSorter.drainPendingSort), as emptying the bin
  # runs it, so the answer is the one the sort keeps true. A fresh list. A query a program asks; a
  # person reads the bin's window.
  # scripting API
  binContents: ->
    @storageSorter.drainPendingSort()
    (@_widgetSeenThroughIslands each for each in @binWdgt.viewport.contents.childrenNotHandlesNorCarets())

  # WHAT RESTS ON THE SHELF, by data: the widgets closed but still reached (through a shortcut or a
  # wire), each seen through the island that turns it, the pending sort run first, as binContents runs and
  # lists it. A fresh list. The shelf has no view at all (ShelfWdgt): this is the only way to read it.
  # scripting API
  shelfContents: ->
    @storageSorter.drainPendingSort()
    (@_widgetSeenThroughIslands each for each in @shelfWdgt.childrenNotHandlesNorCarets())

  # THE BIN'S WINDOW, opened as a press on the bin's icon opens it (BinOpenerWdgt._activateMyTile asks
  # me, `beside` its icon): a bin not on the desktop unfolds in a fresh window at its first place; an
  # open one comes `beside` what opened it, as its whole figure (Widget.spawnAt: a window a person turned comes
  # turned), or, opened with nothing beside, stays where it stands. Either way the desktop's record of the window
  # is the cycle's seed's: a record belongs to one attachment, so the re-add spawnAt makes drops the old
  # one, and the seed records the place the window comes to.
  # Answers the window. A program's scripting-API call for what the icon opens.
  # scripting API
  openBin: (opts = {}) ->
    bin = @binWdgt
    if bin.isOrphan()
      bin.unCollapse()
      return @openFrameWith bin, (new Point 460, 400), (new Point 140, 90)
    window = bin.parent
    window.spawnAt opts.beside.center(), opts.beside.parent  if opts.beside?
    window

  # Is any liveness edge -- a REFERENCE or a declared WIRE (flow), the same two
  # kinds that confer reachability in the storage classifier (graph-edges plan
  # §4.3, decisions G5/G8 there) -- aimed at this widget or anything inside it,
  # from OUTSIDE it? The close paths ask this to decide park-vs-destroy: an
  # inbound edge means something out there can still reach me, so park (the
  # storage drain then shelves whatever stays reachable). Internal wiring (a
  # window's own scrollbars track its panels) must not count, hence the
  # outside-the-figure test; and edges held by storage residents DO count --
  # the holder itself resting in the bin only means the rescue is one step
  # further away.
  # A tree walk, not an index read: wires live on each widget's own `wires`
  # list, and the engine's index mirrors a list only once its widget has
  # joined the world (Wiring.declareEdges), so only the walk answers
  # completely. O(everything widget-bearing), and close is a user gesture, so
  # that is fine.
  anyReferenceOrWireIntoWdgt: (whichWdgt) ->
    @_livenessEdgesIntoWdgt(whichWdgt).length > 0

  # THE one enumeration of the world's liveness roots — shared by the trash-liveness
  # query/sever pair below AND the WorldInventory's containment reachability, so trash
  # logic and leak accounting structurally cannot disagree about what a root is. Note the
  # bin and shelf CONTAINERS are deliberately not roots (residency in the bin must not
  # read as an inbound edge) while their RESIDENTS are; an accounting consumer that must
  # also reach the containers' own chrome appends them itself (WorldInventory does).
  graphLivenessRoots: ->
    roots = [@, @hand]
    roots.push appWindow for appWindow from @appWindows.values()
    binContents = @binWdgt?.viewport?.contents
    roots.push binContents.children... if binContents?
    roots.push @shelfWdgt.children... if @shelfWdgt?
    roots

  # The shared enumeration under the query above AND the trash sever below — ONE walk, so the
  # two can never disagree about which edges exist: whatever the query counts is exactly what
  # the sever cuts, which is what makes "Move to trash" land in the bin by graph truth rather
  # than by an intent tag (reference-widgets plan §4.3). Returns [{holder, edge}].
  _livenessEdgesIntoWdgt: (whichWdgt) ->
    found = []
    # public-call-sanctioned: graphLivenessRoots is a pure read (no settle, no mutation).
    for eachRoot in @graphLivenessRoots()
      @_collectLivenessEdgesIntoWdgtWithin eachRoot, whichWdgt, found
    found

  _collectLivenessEdgesIntoWdgtWithin: (subtreeRoot, whichWdgt, found) ->
    return if subtreeRoot == @binWdgt or subtreeRoot == @shelfWdgt
    # a holder inside the asked-about figure is internal wiring, not an inbound edge
    return if subtreeRoot == whichWdgt
    for edge in subtreeRoot.graphEdgesOut()
      continue unless edge.kind == 'flow' or edge.kind == 'reference'
      continue unless edge.to? and !edge.to.destroyed
      found.push {holder: subtreeRoot, edge: edge} if edge.to == whichWdgt or whichWdgt.isAncestorOf edge.to
    for child in subtreeRoot.children
      @_collectLivenessEdgesIntoWdgtWithin child, whichWdgt, found
    return

  # THE TRASH SEVER (reference-widgets plan §4.3): cut every liveness edge the walk above can
  # see into `whichWdgt`'s subtree, so the close that follows files it to the bin and the
  # end-of-cycle drain KEEPS it there — genuinely lost, by graph truth. A REFERENCE edge is
  # severed by its holder's own protocol (a shortcut dies with its edge; dispatched without
  # `?.` so a future emitter class must choose rather than silently inherit destruction); a
  # FLOW edge is derived from the holder's own wire records, so every record aimed at that
  # target is revoked through the one un-wire verb. Holders destroyed by an earlier
  # iteration's cascade are skipped — their edges died with them.
  _severLivenessEdgesIntoWdgtNoSettle: (whichWdgt) ->
    for {holder, edge} in @_livenessEdgesIntoWdgt whichWdgt
      continue if holder.destroyed
      if edge.kind == 'reference'
        holder._severReferenceEdgeToNoSettle edge.to
      else
        continue unless holder.wires?
        for wire in holder.wires.slice() when wire.target == edge.to
          # unwireFrom is THE one un-wire verb, and settle-neutral (pure list + engine-index
          # bookkeeping, no geometry)
          holder.wiring().unwireFrom wire.target, wire.action
    return
