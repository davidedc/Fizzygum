# Stacks don't necessarily enforce a width on contents, so the contents could stick out: I clip
# at my bounds, as a ClippingWdgt.
# scripting API calls: Widget.embed
class VerticalStackPanelWdgt extends ClippingWdgt

  _acceptsDrops: true
  tight: true
  constrainContentWidth: true
  # no fill colour of my own (declared here over Widget's content default) until one is given to me
  # (opts.color) or set on me: until then my RectangularAppearance paints me in my look, read as I
  # am painted (_surfaceFill, _surfaceStroke)
  color: undefined
  # my INSET: how far in from my edges my elements stand (above the first, below the last, beside
  # each as its alignment puts it) -- and the gap between two of them too, unless the viewport I am
  # the plane of names one for its page (interElementGap). The constructor takes it as opts.padding
  # and defaults it to 5. A document's page sets its stack's at every arrange, from the theme: its
  # item spacing, which is also the margin the document keeps around me
  # (DocumentViewportWdgt._takeItemSpacing).
  padding: undefined

  colloquialName: ->
    "stack"

  # MY LOOK while I hold no colour of my own. As the plane of a viewport (a stack sample's page, a
  # document's) I wear its pane's fill and draw no border (the viewport's border is the box's line);
  # standing on my own, the stack's fill and border -- none as a window's whole content (my frame's
  # contents), along which the frame's border and its strip's rule run.
  _surfaceFill: ->
    if @parent?.isMyContentsPanel?(@) then @parent._paneFill() else WorldWdgt.theme.stackPanelFill

  # MY FILL IN VIEW MODE, whatever my mode: as a viewport's plane, its pane's view-mode fill (a
  # document's paper, not the content-editing tone it shows while edited: ViewportWdgt._paneFill);
  # standing on my own, my fill, which no mode changes. Asked by a text standing on me, which melts
  # into it in view mode and stands out from it in edit mode (SimpleTextWdgt._fillOfMyPage).
  _viewModeSurfaceFill: ->
    if @parent?.isMyContentsPanel?(@) then @parent._viewModePaneFill() else @_surfaceFill()

  _surfaceStroke: ->
    return undefined if @parent?.isMyContentsPanel?(@) or @parent?.isMyContents?(@)
    WorldWdgt.theme.stackPanelStroke

  # A vertical stack constrains a dropped child to its width/height ratio, and frees that
  # constraint when the child is grabbed back out. These container capabilities replace the
  # `whereIn/whereFrom instanceof VerticalStackPanelWdgt` tests in the ratio-keeping hooks and
  # Example3DPlotWdgt; FrameWdgt declares its own pair (imposes false / releases true) --
  # a frame does NOT impose the ratio on its contents. (type-test-elimination campaign)
  imposesRatioConstraintOnDroppedChildren: ->
    true

  releasesRatioConstraintOnGrabbedChildren: ->
    true

  # ── the scrolled-content contract (scroll-frame role plan P5): what a viewport asks
  # its contents instead of testing instanceof VerticalStackPanelWdgt ──

  # a WIDTH-CONSTRAINING stack's width is the VIEWPORT's contract (it tracks the viewport);
  # a FREE-width stack (constrainContentWidth false) OWNS its width — the whole point of the
  # horizontal scrollbar
  viewportConstrainsMyWidth: ->
    @constrainContentWidth

  # the viewport delegates my interior arrange to me (I place my own children); it still owns
  # my FRAME either way, sizing it from the pure measure below
  arrangesOwnScrolledChildren: ->
    true

  # THE ITEM SHAPE of `text`, a text I hold (StringWdgt._itemShape asks me, at every measure, paint
  # and point mapping): the one the viewport I am the plane of gives that text on its page -- a
  # document's (DocumentViewportWdgt.itemShapeOfTextOnPlane) -- or none: a stack nested in another,
  # or the plane of any other viewport, dresses nothing.
  itemShapeOfContainedText: (text) ->
    @parent?.itemShapeOfTextOnPlane? @, text

  # I measure at my OWN width — I subtract my own padding (§4.1 Stage C); the viewport-derived
  # width hint is for planes whose children wrap to the viewport
  scrolledContentMeasure: (ignored_widthHint) ->
    @subWidgetsMergedPreferredBounds @width()

  # my scroll position is managed by the arrange's clamp — a wrapping viewport's
  # reset-scroll-on-resize must not touch it (see ViewportWdgt._applyExtent)
  managesOwnScrollPinning: ->
    true

  # keep an enclosing viewport's MIMIC paint values true when I am recolored/faded DIRECTLY —
  # the same parent-soaked pair PanelWdgt gives every panel-family plane (I extend Widget, so
  # I declare it myself); a no-op under any non-viewport parent.
  setColor: (aColor) ->
    aColor = super aColor
    @parent?._reactToChildColorChanged? @, aColor
    return aColor

  setAlphaScaled: (alpha) ->
    alpha = super alpha
    @parent?._reactToChildAlphaChanged? @, alpha
    return alpha

  # _addNoSettle -- the non-settling core of add(): Widget.add, the one public settle wrapper, reaches
  # it by late binding. The stack-specific work (_resizeToWithoutSpacing + the drop's sibling slot)
  # only uses immediate mutators / structural cores, so build-time / layout-time / teardown adders
  # can call it directly without flushing layouts.
  # opts.positionInPlane -- where the widget was released: the POINTER's position at the release
  # (the hand's), or the point a program's nest names (Widget.embed's `at`), expressed in MY plane (the drop
  # dispatcher maps it through screenPointToMyPlane before handing it over -- ActivePointerWdgt.drop --
  # and a viewport holding me takes its scroll
  # off it on the way in -- ViewportWdgt.add), so the stack can compare it against its children's
  # plane-local middles to work out which sibling it goes before (_indexForDropAt). opts.atIndex
  # names that slot outright, and wins over it.
  # A key this receiver does not read (opts.notContent, which only the frame acts on) is simply
  # ignored -- which is why one drop-site call can address any container in the add family.
  _addNoSettle: (aWdgt, opts = {}) ->
    aWdgt._resizeToWithoutSpacing()
    unless opts.atIndex?
      dropIndex = @_indexForDropAt opts.positionInPlane
      if dropIndex?
        opts = Object.assign {}, opts, atIndex: dropIndex
    super aWdgt, opts

  # WHERE A WIDGET DROPPED AT `positionInPlane` GOES among my children, which I stack in sibling
  # order: BEFORE the first of them whose vertical middle is below the drop point, so a drop above
  # an element's middle -- on its upper half, in the gap above it, or in my top padding -- lands
  # just before it; past every element's middle it lands after them all (undefined: the add
  # appends). The answer indexes @children, as atIndex does. An element's middle is its centre
  # (Rectangle.center, a whole pixel), so a drop aimed at an element's centre lands after it; the
  # point is taken to the nearest whole pixel first, so a point mapped through a rotated plane
  # (which can come back a hair either side of a whole pixel) cannot fall either side of a centre
  # at random. No point (a programmatic add): no index.
  _indexForDropAt: (positionInPlane) ->
    return undefined unless positionInPlane?
    dropY = Math.round positionInPlane.y
    for w in @childrenNotHandlesNorCarets()
      return @children.indexOf w if w.center().y > dropY
    undefined

  # ALL options, no operand — a positional-hole-test call (R1/R3); see
  # docs/archive/constructor-parameter-conformance-plan.md.
  constructor: (opts = {}) ->
    extent = opts.extent
    color = opts.color
    @padding = opts.padding ? 5
    @constrainContentWidth = opts.constrainContentWidth ? true
    super()
    @appearance = new RectangularAppearance @
    @__commitExtent(extent) if extent?
    @color = color if color?

  # Capability query (duck-typed at the call sites): may "Edit layout" show content
  # drop-slots between my elements? Asks the ONE drop funnel (Widget.wantsDropOfChild: my
  # drops are on and I sit in no view-mode content) — slots are DROP targets, so a stack
  # that refuses drops refuses slots for the same reason: one that never takes any
  # (CommandPanelWdgt: menus are not user-editable layouts), and one standing in content in
  # view mode, which takes none whatever its own flag says.
  hostsContentStackDropSlots: ->
    @wantsDropOfChild()

  # The content-stack drop-slot reconciler — the content twin of the division engine's
  # _addOrRemoveAdders hook (StackLayoutEngine.arrange): run at the top of every arrange,
  # it inserts SPEC-LESS droplets between the real content children (and at both ends)
  # while @_showsAdders, and destroys my direct-child droplets when not. The arrange
  # below then ADOPTS each spec-less droplet as an ordinary stack element (the same
  # initialiseDefaultVerticalStackLayoutSpec capture every dropped widget gets), which is
  # what makes a slot a thin, droppable row of the document.
  _reconcileContentDropSlots: ->
    return unless LayoutElementAdderOrDropletWdgt?
    if !@_showsAdders
      for C in @children.filter((m) -> m.isLayoutAdderOrDroplet?())
        # non-settling core: this runs from inside the arrange (rule [G]); the spec is
        # detached FIRST so the teardown's parent-invalidate takes the free-floating
        # silent no-op instead of the mid-pass FLOWRULE throw (see _insertAddersSuchThat)
        C._setLayoutSpec undefined
        C._fullDestroyNoSettle()
      return
    if @children.length == 0
      @_addNoSettle new LayoutElementAdderOrDropletWdgt
    # membership = any real (non-inert) child: content children need no particular spec —
    # a just-dropped one is adopted by this very arrange. No axis ⇒ spec-less insert.
    contentMember = (m) -> !m.isLayoutInert?()
    @_insertAddersSuchThat "lastSiblingBeforeMeSuchThat", "addAsSiblingBeforeMe", isMember: contentMember
    @_insertAddersSuchThat "firstSiblingAfterMeSuchThat", "addAsSiblingAfterMe", isMember: contentMember

  # The re-fit chokepoint for a stack (no scrollbars): re-lay-out my stacked
  # contents. See Widget._reLayoutChildren.
  _reLayoutChildren: ->
    @_positionAndResizeChildren()

  # ===== Phase 3b (Slice 2): re-fit on the _reLayout cycle =====
  # Mirror of ViewportWdgt's Slice-1 pair (see there). super applies my own bounds first
  # (DETERMINISM.md case-3c), then I re-lay-out my stacked contents. (FrameWdgt carries the
  # same stack-pattern _reLayout of its own since the A2a de-inherit.)
  # This is a fixed point ONLY because _positionAndResizeChildren sizes its (deferred-layout)
  # children via _setWidthSizeHeightAccordingly, which -- when called during a layout pass --
  # settles them in place (synchronous _reLayout, no invalidate-climb); see that method + the
  # design doc's "Phase 3b -- Slice 2".
  # implementsDeferredLayout pinned false so adding this _reLayout doesn't flip the two read
  # sites (_setWidthSizeHeightAccordingly invalidate + subWidgetsMergedFullBounds).
  _reLayout: (newBoundsForThisLayout) ->
    super
    @_reLayoutChildren()
    # (schedule-valve arc V3, 2026-07-16) my arrange above may have re-committed my own HEIGHT (the
    # tight-hug), AFTER super's corner-internal tail already placed my handle overlays -- re-place
    # them at the FINAL frame (idempotent when the hug was a no-op). The retired synchronous hook
    # masked this ordering by running the arrange inside super's self-extent-apply, so the hug used
    # to land before the corner tail.
    @_reLayoutCornerInternalChildren()

  implementsDeferredLayout: ->
    false

  # When my membership changes, tell my container its contained panel changed.
  # If the container absorbs that (a viewport re-fits me + its scrollbars,
  # returning true), I'm done; otherwise I re-lay-out myself. This is the
  # polymorphic replacement for if @amIPanelOfScrollPanelWdgt() -- the stack
  # no longer asks where it sits in the scroll structure; it just notifies, and
  # only a (non-List) viewport reacts. See
  # ViewportWdgt._reLayOutAfterContainedPanelChange.
  # Membership-change re-fit. The absorb query (_reLayOutAfterContainedPanelChange) STAYS synchronous --
  # its truthy answer decides whether I skip my own re-fit (return-value contract). If not absorbed, my
  # own re-fit DEFERS to the cycle (else arm; my _reLayout is 'super; @_reLayoutChildren'). These run
  # outside a pass (drop gesture / destroy / add-flush re-parent -- where invalidate is legal); the
  # in-pass arm keeps the synchronous re-fit. (fam 2 -- deferred-layout-residuals-audit.md)
  _reactToChildRemoved: (child) ->
    return if @parent?._reLayOutAfterContainedPanelChange?()
    @_reFitContainer()

  _reactToChildDropped: (child) ->
    return if @parent?._reLayOutAfterContainedPanelChange?()
    @_reFitContainer()

  initialiseDefaultFrameContentLayoutSpec: ->
    super
    @_contentStackSpec.canSetHeightFreely = false

  availableWidthForContents: ->
    @width() - @padding - @_leftPadding()

  # MY INSET ON THE LEFT, beside my padding on my other three sides: the viewport I am the plane of
  # names it when its page keeps a room there (leftPaddingOfPlane, asked through ?(): a document
  # being edited keeps one for its items' grips); otherwise it is
  # my padding. Asked at every read, like interElementGap, so the three walkers and the arrange read
  # one answer.
  _leftPadding: ->
    (@parent?.leftPaddingOfPlane? @) ? @padding

  # A DRAG THAT STARTS ON MY ITEM LIFTS NOTHING where the viewport I am the plane of says so
  # (takesNoDragThroughItemOnPlane, asked through ?(): a document's page lifts none of the
  # paragraphs it places, which their grip lifts instead). Asked by the grab funnel of the holder of
  # what a press met (Widget.findFirstLooseWidget); everywhere else I take every drag as before.
  takesNoDragThrough: (aWdgt) ->
    (@parent?.takesNoDragThroughItemOnPlane? @, aWdgt) is true

  # A child of mine shown or hidden (Widget.hide / show): the viewport I am the plane of hears it (noteItemShownOrHidden,
  # asked through ?(): a document being edited shows or hides the item's grip with it). A hide or a show moves no
  # layout, and nothing here does.
  _reactToChildShownOrHidden: (child) ->
    @parent?.noteItemShownOrHidden? @, child

  # The gap between two consecutive stacked elements -- a layout role apart from my padding, the
  # inset from my edges (CSS gap vs padding), so each can change without the other. The viewport I
  # am the plane of names it when its page has its own (interElementGapOfPlane, asked through ?():
  # a document's item spacing); otherwise it is my padding. A subclass may set its own policy --
  # CommandPanelWdgt stacks its rows FLUSH (gap 0) inside its padding. Asked at every read, so the
  # three walkers (_positionAndResizeChildren / preferredExtentForWidth /
  # subWidgetsMergedPreferredBounds) read one answer, exactly like the _childWidthInStack trio.
  interElementGap: ->
    (@parent?.interElementGapOfPlane? @) ? @padding

  # The per-child stack sizing POLICY, in ONE place for the three siblings that walk my children
  # (the pure measures preferredExtentForWidth / subWidgetsMergedPreferredBounds and the applying
  # _positionAndResizeChildren): the width my stack recommends for a child, and the left edge its
  # alignment puts it at. A child transiently without its layoutSpec (mid drop/delete) gets the raw
  # available width -- keeps the pure measures TOTAL (never throw), mirroring
  # FrameWdgt.preferredExtentForWidth's guard; the arrange initialises every spec before asking.
  _childWidthInStack: (widget, availForContents) ->
    widget.contentStackSpec()?.getWidthInStack(availForContents) ? availForContents

  _childLeftInStack: (widget, childWidth) ->
    if widget.contentStackSpec()?.alignment == 'right'
      @left() + @width() - @padding - childWidth
    else if widget.contentStackSpec()?.alignment == 'center'
      # centred in what my left room leaves (none on most stacks)
      room = @_leftPadding() - @padding
      @left() + room + Math.floor (@width() - room - childWidth) / 2
    else
      # 'left' (or a transiently-missing spec)
      @left() + @_leftPadding()

  # The per-child MEASURED EXTENT at a recommended width, in ONE place for the three walkers
  # (the pure measures preferredExtentForWidth / subWidgetsMergedPreferredBounds and the applying
  # _positionAndResizeChildren): measure via the child's own preferredExtentForWidth (fallback: a
  # width-invariant child keeps its current height), then ROUND + MIN-CLAMP exactly as __commitExtent
  # will when the arrange applies it -- so what a measure REPORTS is byte-what the arrange COMMITS.
  # (Before this helper the three sites disagreed: no-clamp-no-round / clamp-no-round /
  # commit-clamped-but-hand-forward-unclamped -- masked only by every measure returning integers
  # >= the (5,5) default minimumExtent.)
  _childMeasuredExtentInStack: (widget, recommendedWidth) ->
    measured = widget.preferredExtentForWidth?(recommendedWidth)
    ext = if measured? then measured.round() else new Point recommendedWidth, widget.height()
    minE = widget.getMinimumExtent?()
    if minE? then ext = ext.max minE
    ext

  # §4.1 pure measure (proper-layouts): the side-effect-free preferred extent of the stack at an
  # available width -- Σ over children of (padding + child preferred height), + a trailing padding,
  # mirroring _positionAndResizeChildren's arithmetic. Each child measures via its OWN
  # preferredExtentForWidth (text wrap / clock square / ratio); a child without one (a plain widget
  # whose height is width-independent) falls back to its current height. NO mutation, NO seam --
  # this is the composable container measure a parent (the viewport, Stage C) will consume
  # instead of the subWidgetsMergedFullBounds applied-bounds read-back. FrameWdgt (not a stack)
  # has its own content+chrome measure (Stage D). Proven byte-exact suite-wide: 3252
  # measure-vs-committed-height differentials, 0 mismatches. CONSUMED by
  # FrameWdgt.preferredExtentForWidth (a window recursing into its stack content) and by any
  # enclosing stack/viewport measuring a nested stack.
  preferredExtentForWidth: (availW) ->
    availForContents = availW - @padding - @_leftPadding()
    children = @childrenNotHandlesNorCarets()
    totalHeight = 0
    for widget, i in children
      if @constrainContentWidth
        childHeight = (@_childMeasuredExtentInStack widget, @_childWidthInStack widget, availForContents).y
      else
        childHeight = widget.height()
      # top border above the first element, inter-element gap above the rest (mirrors the arrange)
      totalHeight += (if i == 0 then @padding else @interElementGap()) + childHeight
    totalHeight += @padding
    if !@tight or children.length == 0
      totalHeight = Math.max totalHeight, @height()
    return new Point availW, totalHeight

  # §4.1 Stage C (proper-layouts) override of Widget.subWidgetsMergedPreferredBounds: my children's merged
  # bounds derived PURELY from measures -- I compute each child's SIZE (preferredExtentForWidth) AND POSITION
  # (the SAME cumulative-stack + alignment arithmetic as _positionAndResizeChildren below, but WITHOUT
  # applying it), so a viewport parent can size its content frame without my children having been
  # resized+moved first. Unlike the base (which reads stable applied positions of a non-laying-out panel's
  # children), a stack's child positions are layout-derived, so they are RE-DERIVED here from measured
  # heights. availW = my available width (I subtract my own padding, exactly as the arrange does). Sizes are
  # min-extent-clamped to match __commitExtent. Byte-identical to subWidgetsMergedFullBounds at the fixed
  # point (Stage-C probe: 0/1429 converged mismatches). NB the tight=false viewport grow in
  # preferredExtentForWidth is deliberately NOT applied here -- the viewport does its own viewport grow,
  # and the frame wants the NATURAL children union.
  subWidgetsMergedPreferredBounds: (availW) ->
    kids = @childrenNotHandlesNorCarets()
    return undefined if kids.length == 0
    avail = (availW ? @width()) - @padding - @_leftPadding()
    merged = undefined
    cumH = 0
    for widget, i in kids
      if @constrainContentWidth
        recW = @_childWidthInStack widget, avail
        e = @_childMeasuredExtentInStack widget, recW
        w = e.x
        h = e.y
        left = @_childLeftInStack widget, recW
      else
        h = widget.height()
        w = widget.width()
        left = @left() + @_leftPadding()
      # border above the first element, gap above the rest (mirrors the arrange)
      top = @top() + @padding + i * @interElementGap() + cumH
      r = new Rectangle left, top, left + w, top + h
      merged = if merged? then merged.merge r else r
      cumH += h
    merged

  _positionAndResizeChildren: ->
    @_reconcileContentDropSlots()

    stackHeight = 0
    verticalPadding = 0

    childrenNotHandlesNorCarets = @childrenNotHandlesNorCarets()

    childrenNotHandlesNorCarets.forEach (widget) =>
      unless widget.layoutSpec?.isStackElementActive?()
        widget.initialiseDefaultVerticalStackLayoutSpec()
        # a kept spec may come from a FRAME-content life — this adoption makes it a stack
        # element again (see VerticalStackLayoutSpec.attachedAsFrameContent)
        widget._contentStackSpec.attachedAsFrameContent = false
        widget._contentStackSpec.captureInitialPlacement widget, @
        widget._setLayoutSpec widget._contentStackSpec

    childrenNotHandlesNorCarets.forEach (widget, childIndex) =>
      # top border above the first element, inter-element gap above the rest
      verticalPadding += if childIndex == 0 then @padding else @interElementGap()
      elementHeight = undefined   # set in the else-branch from the handed-forward resize result; see stackHeight += below

      if !@constrainContentWidth
        # If the stack doesn't constrain child widths, alignment can't be honored consistently (e.g.
        # removing an element could let a centered child define the new bounds) -- so when
        # constrainContentWidth is false, everything is simply left-aligned.
        leftPosition = @left() + @_leftPadding()
      else
        recommendedElementWidth = @_childWidthInStack widget, @availableWidthForContents()

        # Size the child at the recommended width -- two paths by child KIND, neither of
        # which notifies anyone (the notify-by-mutation seam was deleted 2026-07-01; my
        # container re-fits at settle time via the up-edge):
        #  - a TRACKING-CONTAINER child (_reLayoutChildren? -- Window / Stack / Viewport)
        #    goes through _setWidthSizeHeightAccordingly: applying its width must ALSO
        #    arrange its own subtree at that width (a pure measure cannot apply a subtree
        #    arrange), and the call HANDS the resulting height forward (Path B), so I never
        #    read the child's geometry back.
        #  - a LEAF child (text / clock / box) is sized by the PURE measure
        #    preferredExtentForWidth -- it carries each type's width->height sizing (wrapped
        #    text / clock square / ratio), proven byte-exact vs the old mutate-and-read-back
        #    by the §4.1 Stage-A/B differential probes -- applied through the
        #    override-bypassing _applyExtentBase.
        # (NB do NOT use implementsDeferredLayout() as the discriminator -- it is pinned
        # false on Window/Stack/Viewport precisely so it doesn't flip their read sites, so it
        # would mis-route them to the leaf branch.)
        if widget._reLayoutChildren?
          elementHeight = widget._setWidthSizeHeightAccordingly recommendedElementWidth
        else
          measured = @_childMeasuredExtentInStack widget, recommendedElementWidth
          widget._applyExtentBase measured
          elementHeight = measured.y

        # contained text that OPTED INTO FIT_BOX_TO_TEXT (a SimpleTextWdgt or a
        # bare TextWdgt put into that mode) fits its BOX to the TEXT: wrap to the
        # width set above, height follows the wrapped content. We RESPECT the mode
        # (so a FIT_TEXT_TO_BOX placeholder is left alone); reassert soft-wrap.
        if widget.fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
          widget.softWrap = true

        leftPosition = @_childLeftInStack widget, recommendedElementWidth


      # Move the child -- same discriminator as the resize above, DIFFERENT reason (nothing
      # notifies anything anymore; the notify-by-mutation seam was deleted 2026-07-01):
      # _applyMoveTo is the POLYMORPHIC move corner (ClippingWdgt's
      # whole-subtree move override dispatches through it), _applyMoveToBase the uniform
      # base translate. Each child KIND keeps the path it has always taken: a tracking
      # container (a clipping widget) keeps its override's repaint behaviour, a leaf keeps
      # the base translate. Unifying onto either name is a REPAINT-PATH change (e.g. a
      # clipping leaf panel would gain the override), not a free cleanup -- see the
      # twin-collapse verdict on Widget._applyMoveBy.
      # Integer placement (Layer A): the running stackHeight / centred leftPosition are kept EXACT (fractional
      # child heights sum without accumulating rounding error), but the child's committed @bounds origin must be
      # integer -- round only at placement. docs/archive/fractional-widget-bounds-investigation-plan.md (Option B).
      targetPos = (new Point leftPosition, @top() + verticalPadding + stackHeight).round()
      if widget._reLayoutChildren?
        widget._applyMoveTo targetPos
      else
        widget._applyMoveToBase targetPos
      # else-branch: consume the handed-forward height (no read-back of applied @bounds). The
      # !constrainContentWidth if-branch does NO resize -- there is no mutate-then-read-back to remove there --
      # so it falls back to reading the child's already-settled height. (proper-layouts Phase B)
      stackHeight += elementHeight ? widget.height()

    newHeight = stackHeight + verticalPadding + @padding

    if !@tight or childrenNotHandlesNorCarets.length == 0
      newHeight = Math.max newHeight, @height()

    # Apply my arranged height via the override-bypassing base apply: it commits my frame + repaints WITHOUT
    # re-entering _reLayoutChildren (I am mid-arrange; my children are already placed), and it notifies nobody
    # (the notify-by-mutation seam is deleted -- my container re-fits at settle time via the up-edge, from my
    # FINAL frame). The old parentWillSizeMe fork here ("my scroll-panel sizer owns my frame, don't notify it"
    # vs "notify") died with the seam: both arms had become this same call, differing only by a redundant
    # unconditional cache-break (Tier D, 2026-07-02).
    @_applyExtentBase new Point @width(), newHeight
