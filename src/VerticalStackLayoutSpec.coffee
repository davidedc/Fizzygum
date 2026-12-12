# VerticalStackLayoutSpec

class VerticalStackLayoutSpec extends LayoutSpec

  stack: undefined
  element: undefined

  # ONE constraint-box sizing model (sizing-model unification U1 — docs/archive/sizing-model-unification-plan.md):
  #
  #   width in stack = round( min( availW, desiredWidth + grow * (availW - desiredWidth) ) )
  #
  # - desiredWidth: the element's width WISH — captured from its natural width at placement
  #   (an initialisation default, user-editable via the "Base width…" menu entry), NOT
  #   load-bearing history: nothing samples the container's PAST width.
  # - grow: the 0..1 share of the EXTRA space (availW - desiredWidth) the element takes.
  #   0 = keep the desired width (fixed); 1 = fill the row / track the stack width. The
  #   "Elasticity…" menu knob edits it on a 0..100 scale. undefined = NOT DECIDED YET: the
  #   capture below derives it from the add-time relationship (an element placed at/above
  #   the stack width is fill-class and tracks; a narrower one keeps its size — D2-def). An
  #   EXPLICIT grow (the fixed/aspect classes' 0, a menu edit, a constructor arg) always wins
  #   over the derivation. (The aspect CONTRACT — pure measure + role-appropriate grow — is
  #   documented at RatioLockedWdgt, D6.)
  desiredWidth: undefined
  grow: undefined
  alignment: 'left'

  # ROLE while ACTIVE: false = an element of a content STACK; true = a frame's CONTENT.
  # Class default false (FrameContentLayoutSpec overrides true); the adopting arranges keep
  # it truthful — a kept spec re-adopted by a stack flips back to false. This is what lets
  # the family tell the two adoptions of the SAME object apart without a type test.
  attachedAsFrameContent: false

  # Capability queries (duck-typed at the call sites, never a type test):
  # may a content stack ADOPT me, keeping my explicit grow/alignment edits?
  # (FrameContentLayoutSpec inherits true — a window content moved into a document keeps its spec)
  isContentStackCapable: ->
    true

  # am I currently an element of a content STACK (as opposed to frame content)?
  isStackElementActive: ->
    !@attachedAsFrameContent

  constructor: (@grow) ->
    super()
    return undefined

  # Capture the spec's initial desiredWidth from the element's natural width at THIS
  # placement — re-run at every (re)placement, exactly the old capture timing (the arrange
  # initialises every spec before asking; pre-U4 name: rememberInitialDimensions). Also
  # binds @element/@stack for the no-arg getWidthInStack. An element WIDER than the
  # available width is clamped and FORCED fill-class (grow 1, trampling an explicit grow —
  # the old model forced elasticity 1 the same way); at or below it, an undecided grow is
  # DERIVED (see the field comment above) and an explicit grow is preserved (the aspect
  # trio's 0 keeps a clock added at exactly the hugged window width fixed).
  captureInitialPlacement: (@element, @stack) ->

    availableWidthInStack = @stack.availableWidthForContents()
    elementWidthWithoutSpacing = @element.widthWithoutSpacing()

    if elementWidthWithoutSpacing > availableWidthInStack
      @desiredWidth = availableWidthInStack
      @grow = 1
    else
      @desiredWidth = elementWidthWithoutSpacing
      @grow ?= if elementWidthWithoutSpacing >= availableWidthInStack then 1 else 0

  # TOTAL, including BEFORE the capture has run (U2): an outer container may measure a
  # subtree whose specs are not yet captured (e.g. a window's content stack measured during
  # the window's own first placement -- the recursion the deleted contentNeverSetInPlaceYet
  # measure guard used to cut off). An uncaptured spec answers with the SAME derivation the
  # capture will apply -- desired from the element's natural width (fill if no element is
  # bound yet), grow keep-vs-track from the same >= relationship -- so a pre-capture measure
  # approximates the post-capture answer instead of NaN-ing (the old model divided by the
  # uncaptured wStk snapshot here).
  getWidthInStack: (availableWidthOverride) ->
    availableWidthInStack = availableWidthOverride ? @stack.availableWidthForContents()

    desired = @desiredWidth ? Math.min availableWidthInStack, (@element?.widthWithoutSpacing?() ? availableWidthInStack)
    grow = @grow ? (if desired >= availableWidthInStack then 1 else 0)

    width = desired + grow * (availableWidthInStack - desired)
    width = Math.round width

    return Math.min width, availableWidthInStack


  # My menu's rows name me by my ELEMENT and its reader, contentStackSpec, never by holding me: a menu
  # is a widget a person can copy, and a copied row holding me would act on a clone of me while my
  # element re-lays out with me (Widget.actOnLayoutKnobFromMenu, the funnel every row goes through). The
  # reader answers the knob my element keeps at the PRESS -- me, while it keeps me; a window that mounts
  # my element gives it a frame-content knob, and a row pressed after that acts on that one.
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    menu.addLine()
    menu.addMenuItem "Layout in stack", @element, "actOnLayoutKnobFromMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "", arg1: "contentStackSpec", arg2: "vertStackMenu"

  vertStackMenu: (widgetOpeningThePopUp,targetWidget)->
    menu = new MenuWdgt widgetOpeningThePopUp, target: targetWidget
    menu.addMenuItem "Base width…", targetWidget, "actOnLayoutKnobFromMenu", toolTip: "", arg1: "contentStackSpec", arg2: "desiredWidthPopout"
    menu.addMenuItem "Elasticity…", targetWidget, "actOnLayoutKnobFromMenu", toolTip: "", arg1: "contentStackSpec", arg2: "growPopout"
    menu.addMenuItem "Align left", targetWidget, "actOnLayoutKnobFromMenu", arg1: "contentStackSpec", arg2: "setAlignmentToLeft"  if @alignment isnt "left"
    menu.addMenuItem "Align right", targetWidget, "actOnLayoutKnobFromMenu", arg1: "contentStackSpec", arg2: "setAlignmentToRight"  if @alignment isnt "right"
    menu.addMenuItem "Align center", targetWidget, "actOnLayoutKnobFromMenu", arg1: "contentStackSpec", arg2: "setAlignmentToCenter"  if @alignment isnt "center"
    menu.popUpAtHand()

  # The spec's layout setters below (align / elasticity / base-width) are DISCRETE public mutations -- driven
  # from the "Layout in stack" menu, the align/elasticity buttons, the base-width prompt, or an app building
  # its starting content. Each must therefore SELF-SETTLE (one layout flush per outermost public mutation),
  # instead of leaving its re-fit to ride the per-frame end-of-cycle flush. The spec is not a Widget, so the
  # settle is taken on @element (the stack element). Canonical public-wrapper / _NoSettle-core split: each
  # public setter is JUST the settle over its _<name>NoSettle core, and ALL the work -- INCLUDING the
  # already-in-this-state guard -- lives in the core, so no wrapper hides a pre-settle early return
  # (check-layering rule [H]). Each core sets its property then calls @element._invalidateLayout() -- the
  # uniform dirty-tree climb (element -> stack -> D1 viewport) that replaced the deleted property re-fit
  # seam (a freefloating child's invalidate climbs THROUGH the freefloating boundary to its size-tracking
  # container off-pass). (Off-world content hits _settleLayoutsAfter's orphan early-return, so it still just
  # defers, unchanged.) (end-of-cycle-flush-drawdown -- CONVERT)
  # NB (U4) the setters carry the MODEL's names (setGrow / setDesiredWidth — pre-U4:
  # setElasticity / setWidthOfElementWhenAdded); the USER-FACING wording ("Elasticity…",
  # "Base width…", the prompt titles) deliberately keeps the old menu vocabulary — labels
  # are product wording and pixel-asserted, methods are code vocabulary.
  # The spec is NOT a Widget, so each setter settles on @element (the stack element), not @: the same thin wrap,
  # delegated to @element. The thin-wrap gate's canonical form anchors _settleLayoutsAfter on @ (a self-settle), so
  # each setter below that owns a _<name>NoSettle twin carries a thin-wrap-exempt marker for this reason.
  setAlignmentToLeft: ->
    @element._settleLayoutsAfter => @_setAlignmentNoSettle "left"

  setAlignmentToRight: ->
    @element._settleLayoutsAfter => @_setAlignmentNoSettle "right"

  setAlignmentToCenter: ->
    @element._settleLayoutsAfter => @_setAlignmentNoSettle "center"

  # thin-wrap-exempt: settles on @element (not @) -- not a Widget; canonical otherwise (see setAlignmentToLeft).
  # My element aligned by the alignment's own name, "left", "center" or "right": what a widget's alignInStack
  # (the scripting API's call, and the alignment tools' press) reaches me by.
  setAlignment: (alignment) ->
    @element._settleLayoutsAfter => @_setAlignmentNoSettle alignment

  # ONE parameterized core for the three alignment wrappers above (they collapse onto it -- identical bar
  # the "left"|"right"|"center" string; the wrappers stay separate because vertStackMenu addresses them BY NAME).
  _setAlignmentNoSettle: (newAlignment) ->
    if @alignment isnt newAlignment
      @alignment = newAlignment
      @element._invalidateLayout()   # (property sub-seam deletion) uniform climb: element -> stack -> (D1) viewport

  growPopout: (menuItem)->
    @element.prompt menuItem.parent.promptTitleAsking("elasticity:"), @, "setGrowFromPercent",
      defaultContents: ((@grow ? 1) * 100).toString()
      floorNum: 0
      ceilingNum: 100
      isRounded: true

  # thin-wrap-exempt: settles on @element (not @) -- not a Widget; canonical otherwise (see setAlignmentToLeft).
  # The prompt's adapter: the user-facing "elasticity" knob speaks 0..100, the model's grow
  # is 0..1 -- this converts and delegates.
  setGrowFromPercent: (percent) ->
    @element._settleLayoutsAfter => @_setGrowFromPercentNoSettle percent
  _setGrowFromPercentNoSettle: (percent) ->
    @_setGrowNoSettle Number(percent) / 100

  # thin-wrap-exempt: settles on @element (not @) -- not a Widget; canonical otherwise (see setAlignmentToLeft).
  # MODEL scale: grow is the 0..1 share of the extra space (pre-U4 name: setElasticity,
  # which took the prompt's 0..100 scale -- that conversion now lives in the adapter above).
  setGrow: (newGrow) ->
    @element._settleLayoutsAfter => @_setGrowNoSettle newGrow
  _setGrowNoSettle: (newGrow) ->
    unless @grow == newGrow
      @grow = newGrow
      @element._invalidateLayout()   # (property sub-seam deletion) uniform climb: element -> stack -> (D1) viewport

  desiredWidthPopout: (menuItem)->
    @element.prompt menuItem.parent.promptTitleAsking("base width:"), @, "setDesiredWidth",
      defaultContents: @desiredWidth.toString()
      floorNum: 10
      ceilingNum: 1000
      isRounded: true

  # thin-wrap-exempt: settles on @element (not @) -- not a Widget; canonical otherwise (see setAlignmentToLeft).
  # (pre-U4 name: setWidthOfElementWhenAdded; the user-facing prompt still says "base width".)
  setDesiredWidth: (newDesiredWidth) ->
    @element._settleLayoutsAfter => @_setDesiredWidthNoSettle newDesiredWidth
  # An explicit base-width edit PINS the element (grow 0): "I want THIS width" — under the grow
  # model a desired width is moot at grow 1 (the element fills regardless), so without the pin
  # the menu's base-width knob would silently do nothing on a fill-class element (the old
  # proportional model re-anchored the ratio instead, so the knob always bit). The user can
  # raise elasticity again afterwards — the knobs stay independent edits.
  _setDesiredWidthNoSettle: (newDesiredWidth) ->
    newDesiredWidth = Math.round(newDesiredWidth)

    if newDesiredWidth
      unless @desiredWidth == newDesiredWidth and @grow == 0
        @desiredWidth = newDesiredWidth
        @grow = 0
        @element._invalidateLayout()   # (property sub-seam deletion) uniform climb: element -> stack -> (D1) viewport
