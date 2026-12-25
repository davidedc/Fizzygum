# this is made to go inside a StretchableWidgetContainerWdgt,
# it probably makes no sense on its own
#
# I am the PAGE of the Slides Maker, the Dashboards Maker, the Generic panel and Patch programming,
# and I wear the page's own look, read as I am painted (StretchablePanelAppearance): my fill is the
# stretchablePageFill role, or the content-editing tone while my window is edited (_surfaceFill),
# until a colour is set on me, and my border is an edge along the sides where my container letterboxes
# me -- in a window's room, on all four sides while the window is edited or while I leave room on any
# side (_insetEdgeRects).

class StretchablePanelWdgt extends PanelWdgt

  # Like every panel I hold no colour of my own: my appearance reads my look from the theme as it
  # paints (my fill, _surfaceFill, and my edges, _insetEdgeRects -- it never asks the panel's
  # _surfaceStroke), so a page saved, loaded or duplicated wears the look of the world it is shown
  # in, and a colour set on me later is mine.
  constructor: ->
    super()
    @appearance = new StretchablePanelAppearance @

  # the fill I am painted with while I hold no colour of my own (RectangularAppearance._fillColor):
  # the theme's content-editing tone while my window shows my container's extent -- it keeps room
  # round my container and is edited (Widget.showsExtentInWindow) -- else my view-mode fill. My
  # container is the window's content and I fill it, so its question is mine. Read at paint: the
  # mode cores repaint me when the mode flips.
  _surfaceFill: ->
    return WorldWdgt.theme.contentEditingFill if @parent?.showsExtentInWindow()
    @_viewModeSurfaceFill()

  # MY FILL IN VIEW MODE, whatever my mode: the page's paper, the one a text sitting on me melts
  # into in view mode and stands out from in edit mode (SimpleTextWdgt._fillOfMyPage)
  _viewModeSurfaceFill: ->
    WorldWdgt.theme.stretchablePageFill

  # MY EDGES, as integer rectangles in my LOCAL logical coordinates, which my appearance fills in the
  # stretchablePageEdge role: the line that marks my sheet's extent (what a slide or a dashboard
  # presents) wherever nothing else marks it. One along each side where I stand INSET from my
  # container, none along a side flush with it: my container letterboxes me once my ratio has
  # crystallized (StretchableWidgetContainerWdgt._layOutOwnContents), and there my edge is my own
  # boundary against the room around me, while along a flush side what lies past my container's edge
  # (a window's frame, its strip's rule or a docked band, the desk) is the boundary. While my
  # container stands in a window's room (Widget.standsInWindowPageGutter), the window's body and its room
  # are paper, and so am I in view mode: there I draw one along each of my four sides while the window is edited
  # (Widget.showsExtentInWindow: the tone fills me, and my edges close it) or while I stand inset on
  # any side (a letterboxed sheet shows its whole extent), and none while I fill my container in view
  # mode, where the room round me already shows where I end. The letterbox test is exact (any inset).
  # Outside a container (where I make no sense) I draw none. Asked at every paint, of my container and
  # from where I stand in it (my situation: my top-left in its frame -- we share a plane, I am its
  # child) and the two extents, so it follows every re-lay, every mode flip and every re-parenting of
  # my container; the two vertical edges stop short of a horizontal one, so no pixel is filled twice.
  _insetEdgeRects: ->
    container = @parent
    return [] unless container?.setRatio?
    w = @width()
    h = @height()
    offset = @situation().position
    edgeTop = offset.y > 0
    edgeBottom = offset.y + h < container.height()
    edgeLeft = offset.x > 0
    edgeRight = offset.x + w < container.width()
    if container.standsInWindowPageGutter()
      edgeTop = edgeBottom = edgeLeft = edgeRight =
        container.showsExtentInWindow() or edgeTop or edgeBottom or edgeLeft or edgeRight
    sideTop = if edgeTop then 1 else 0
    sideBottom = if edgeBottom then h - 1 else h
    edges = []
    edges.push new Rectangle 0, 0, w, 1 if edgeTop
    edges.push new Rectangle 0, h - 1, w, h if edgeBottom
    edges.push new Rectangle 0, sideTop, 1, sideBottom if edgeLeft
    edges.push new Rectangle w - 1, sideTop, w, sideBottom if edgeRight
    edges

  # I re-lay my FREE-FLOATING children from their proportional records (StretchLayoutSpecs,
  # see _reLayout below) -- my COMPLETE child rule, asked by the __add seed, the world's
  # drain stations and my arrange (see Widget.consumesFractionalGeometryOf): layout-inert
  # chrome (handles / carets) is never a reflow subject, exactly as my
  # arrange's childrenNotHandlesNorCarets excludes it, and a child whose spec OWNS its
  # placement (a division cell, a corner knob: Widget.isFreeFloating) keeps no record -- the
  # base pass my _reLayout's trailing super runs places it from its own spec (the division
  # arrange, the corner pass), as the desktop's corner pass places its furniture.
  consumesFractionalGeometryOf: (child) ->
    !child.isLayoutInert?() and child.isFreeFloating()

  # A FRESH, EMPTY PAGE OF MY KIND: what my container builds in my place once I leave it
  # (StretchableWidgetContainerWdgt._reactToChildRemoved, which gives it the container's mode and
  # box). My colour and what I hold go with me: the page left behind is blank, in the page's look.
  freshPageOfMyKind: ->
    new StretchablePanelWdgt

  # A CHILD LEAVES ME, and an empty page gives up its proportions (_giveUpProportionsIfEmpty). One a person's lift is
  # taking (ActivePointerWdgt.isLiftingOff) is still my widget while it is on the hand: I keep my proportions under
  # it, so put down on me again it finds the page it left. The record I take of it there, and the place an undo puts
  # it back at, are fractions of that page; on a page that had taken its window's shape meanwhile, a widget put back
  # would come back another size. The hand tells me when the lift is over (_reactToChildLiftEnded). A program's pickUp
  # says nothing to the hand of where its widget stood, and I give my proportions up as its widget leaves.
  _reactToChildRemoved: (child) ->
    super
    @_giveUpProportionsIfEmpty()  unless world.hand.isLiftingOff child, @

  # THE LIFT THAT TOOK A WIDGET OFF ME IS OVER, wherever the widget came to stand (the hand's drop tells me,
  # ActivePointerWdgt.drop, which owns the settle): one put down elsewhere has left me, as any departing child does.
  # no super: the hook is ?.-dispatched with no base implementation
  _reactToChildLiftEnded: (child) ->
    @_giveUpProportionsIfEmpty()

  # WITH NO WIDGET LEFT ON ME, MY CONTAINER GIVES UP THE PROPORTIONS my first widget crystallized (_reactToChildAdded):
  # an empty page takes any shape, and its next first widget crystallizes the shape it then has.
  _giveUpProportionsIfEmpty: ->
    return  unless @parent?.setRatio? and @parent.ratio?
    @parent.resetRatio()  if @childrenNotHandlesNorCarets().length is 0

  # no super: the notification hook is ?.-dispatched with no base implementation — the
  # scroll-holder relay lives on ScrolledPaneWdgt, a plane role a stretchable never plays
  _reactToChildAdded: (child) ->
    # only set ratio with the first added child
    # the following ones don't change it
    if @parent?.setRatio? and !@parent.ratio?
      childrenNotHandlesNorCarets = @childrenNotHandlesNorCarets()

      if childrenNotHandlesNorCarets.length != 0
        @parent.setRatio @width() / @height()



  _reLayout: (newBoundsForThisLayout) ->

    newBoundsForThisLayout = @__calculateNewBoundsWhenDoingLayout newBoundsForThisLayout

    if @_handleCollapsedStateShouldWeReturn() then return

    @_repaintAsOneUnit =>

      childrenNotHandlesNorCarets = @childrenNotHandlesNorCarets()

      # The engine-standard GRANT-BOUNDS arrange (spec-unification arc, closing the founding
      # "antipattern" TODO): each consumed child is granted the integer box its
      # StretchLayoutSpec derives for my granted bounds, through the child's OWN
      # _reLayout(bounds) — the same shape StackLayoutEngine uses. ⚠⚠ The grant MUST keep
      # routing through base Widget._reLayout's PLAIN twins (_applyMoveTo / _applyExtent),
      # never Base twins — falsified both ways (auto-bookkeeping arc, measured): the island's
      # anchor-carrying _applyMoveTo override (Bug-G) is load-bearing for a tilted child, and
      # _applyExtent's schedule-valve gives a resized composite interior (wrapping text,
      # nested scroll) its deferred second re-lay. Base _reLayout provides exactly those on
      # the granted path — see the imposer comment in Widget._moveInDesktopToFractionalPosition.
      for w in childrenNotHandlesNorCarets
        # the SAME membership rule the __add seed and the world drains ask (D10): a
        # child whose spec owns its placement is placed by the base pass below (super) —
        # skip it, don't undefined-deref
        continue unless @consumesFractionalGeometryOf w
        # Hardening (§5b): a child that somehow lacks its proportional record — a stale/foreign child,
        # or one added mid-pass before the world's fill drain could seed it — must NOT abort my WHOLE
        # relayout by dereferencing an undefined spec in the grant below (that TypeError is caught as
        # LAYOUT_ERROR and silently aborts the pass). Lazily derive it from the child's current place in
        # me, marked PROVISIONAL (D8): a pre-placement guess the fill drain re-derives once at
        # builder-final geometry — which is what retired the place-before-add builder rule.
        # (No-op when the record is already present — the common case.)
        w._rememberFractionalSituationInHoldingPanel true if !w.layoutSpec?.isStretchElement?()
        # the panel OWNS a spec-carrying child's box: a pending desire against it is stale
        # by definition (user intent arrives through the post-flush re-record drain), and a
        # desire left to linger would fire at the child's next own settle — clear both.
        w.desiredPosition = undefined
        w.desiredExtent = undefined
        # layout-apply-sanctioned: this IS the arrange — grant the spec-derived integer box
        w._reLayout w.layoutSpec.grantedBoundsWithin newBoundsForThisLayout

      # Apply my OWN bounds FIRST (do NOT defer this to the trailing super): children below are
      # positioned from my frame, so applying via super-at-the-bottom would lag them one cadence
      # (the InspectorWdgt 2026-06-16 bug; enforced by buildSystem/check-relayout-bounds-first.js).
      @_applyGrantedBounds newBoundsForThisLayout

    super
    @_markLayoutAsFixed()

  # I scale what I hold: my record of a child grants its whole box (my _reLayout's own grant)
  _boxMyRecordGrants: (spec, box) ->
    spec.grantedBoundsWithin @bounds


  # DO I TAKE MARKS (Widget.takesMarks; a plain panel's rule, PanelWdgt.takesMarks, names that class alone): while
  # I am in edit mode and sit in no view-mode content (Widget.sitsInViewModeContent, which starts at my parent: my
  # own mode is asked here) -- the rule a drawing answers by (StretchableCanvasWdgt.takesMarks). So a stroke on me,
  # or on what stands on me, leaves the tool's mark standing on me while I am edited, and I take none in view mode:
  # my container's "Disable editing" puts me there too (_disableDragsDropsAndEditingNoSettle), and where that
  # container stands bare, no window round it, my own mode is the only one that says so.
  takesMarks: ->
    @isInEditMode() and not @sitsInViewModeContent()

  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @_addEditingLockMenuEntries menu, @childrenNotHandlesNorCarets()

  # THE EDIT-MODE RELAY. A container that coordinates editing for its children
  # (coordinatesDragsDropsAndEditingForChildren?() -- a slide's, a dashboard's StretchableWidgetContainerWdgt)
  # owns the mode of the page it holds: a toggle raised on me, from my own menu's "Enable editing" /
  # "Disable editing", is handed to it, and it acts on itself and on me and tells its window's bar. Anywhere
  # else I act on myself (Widget's core). The query keeps the relay to a coordinator: Widget defines the
  # cores, so a bare `@parent._enable…` would hand the toggle to ANY parent. It cannot come back to me: a
  # coordinator's core is Widget's, which writes my flag and never calls my core.
  _enableDragsDropsAndEditingNoSettle: ->
    if @dragsDropsAndEditingEnabled
      return
    if @parent? and @parent.coordinatesDragsDropsAndEditingForChildren?()
      @parent._enableDragsDropsAndEditingNoSettle()
    else
      super()

  _disableDragsDropsAndEditingNoSettle: ->
    if !@dragsDropsAndEditingEnabled
      return
    if @parent? and @parent.coordinatesDragsDropsAndEditingForChildren?()
      @parent._disableDragsDropsAndEditingNoSettle()
    else
      super()
