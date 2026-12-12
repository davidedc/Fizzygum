# DivisionStackLayoutSpec

# The per-child spec for a DIVISION stack element: siblings that jointly divide their
# container's main axis, each bringing a three-point constraint box (min / desired / max)
# to base Widget._reLayout's three-regime distribution (under-min shrink / desired-margin
# grow / max-margin fill).
#
# LIFECYCLE — a per-widget KNOB, not per-placement state (contrast VerticalStackLayoutSpec,
# which captures at each placement): built on demand — by a box setter
# (setMinAndMaxBoundsAndSpreadability / setMaxDim) — and kept for the widget's whole life,
# so a divider-tuned cell dragged out of its stack and dropped back in keeps its box. The
# widget retains it as @_divisionBox (Widget._ensureDivisionBox() materializes it).
#
# A widget with no private box reads through the shared @defaults() instance, so a plain
# widget costs no allocation. The defaults are the box every widget is born with: desired
# (30,30), min (30,30), max (330,330) = desired + SPREADABILITY_MEDIUM of the desired.
class DivisionStackLayoutSpec extends LayoutSpec

  minWidth: 30
  minHeight: 30
  desiredWidth: 30
  desiredHeight: 30
  maxWidth: 330
  maxHeight: 330

  # WHICH of the container's axes my row divides: 'x' = a horizontal row dividing width
  # (the cross axis stretches to the container's height), 'y' = a vertical division stack
  # dividing height (cross stretches to width). Set at attach (`divisionBox('y')`); the
  # engine reads it off the children (mixed axes under one parent: first child wins,
  # loudly — see Widget._divisionChildrenAxis).
  axis: 'x'

  # CROSS-AXIS placement of my cell: 'stretch' (the default — fill the container's whole
  # cross extent, the classic row/toolbar look) or 'start' | 'center' | 'end', where the
  # cell takes its own cross-axis DESIRED extent (recursively derived for a nested
  # container) and sits at the chosen edge/middle of the band.
  crossAlign: 'stretch'

  # The widget whose knob I am — the back-ref for the settle-on-element setter idiom below
  # (the spec is not a Widget, so a public setter settles on @element, mirroring
  # VerticalStackLayoutSpec). Bound at the ONE place a private box is materialized
  # (Widget._ensureDivisionBox) and never re-bound: the box is a per-widget knob and never
  # changes owner. The shared @defaults() instance deliberately keeps NO element — it backs
  # plain widgets read-only, and no menu is ever built on it.
  element: undefined

  constructor: ->
    super()
    return undefined

  # The shared read-only instance backing every widget without a private box (see the class
  # comment). Built lazily at first use rather than as a class-level instance, so boot pays
  # nothing. Readers must not write it — writers go through Widget._ensureDivisionBox(),
  # which materializes a private box.
  @defaults: ->
    @_defaults ?= new DivisionStackLayoutSpec

  # Capability query (duck-typed at the call sites): am I a division-stack attachment?
  isDivisionElement: ->
    true

  # Spreadability sugar: a preset distance between desired and max, as a percentage of the desired
  # size: max = desired + spreadability·desired/100. maxFor is the ONE statement of that arithmetic:
  # setMinAndMaxBoundsAndSpreadability writes what it answers into a box, and a holder that must know
  # what a box it would give holds (an inspector's default most width) asks it, never a copy of it.
  @maxFor: (desired, spreadability) ->
    desired + spreadability * desired/100

  @SPREADABILITY_HANDLES: 1
  @SPREADABILITY_NONE: 10
  @SPREADABILITY_MEDIUM: 1000
  @SPREADABILITY_SPACERS: 100000000

  # The division cell's DIRECT-MANIPULATION surface, dispatched from the widget's menu gate
  # (Widget.addWidgetSpecificMenuEntries — an active division element that is not layout
  # chrome). Mirrors VerticalStackLayoutSpec's "Layout in stack" submenu, and names me the same
  # way: every row targets my ELEMENT, the widget whose box I am, and names me by its reader,
  # divisionBox, never holding me (a copied row would hold a clone of me — see
  # Widget.actOnLayoutKnobFromMenu). The element, not the widget whose menu this is: a sugar
  # island wrapping a cell rides my slot without a box of its own, and its own divisionBox would
  # make it one.
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    menu.addLine()
    menuLabel = if @axis == 'y' then "Layout in column" else "Layout in row"
    menu.addMenuItem menuLabel, @element, "actOnLayoutKnobFromMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "", arg1: "divisionBox", arg2: "divisionCellMenu"

  divisionCellMenu: (widgetOpeningThePopUp,targetWidget)->
    menu = new MenuWdgt widgetOpeningThePopUp, target: targetWidget
    menu.addMenuItem "Desired size…", targetWidget, "actOnLayoutKnobFromMenu", toolTip: "", arg1: "divisionBox", arg2: "desiredMainDimPopout"
    menu.addMenuItem "Max size…", targetWidget, "actOnLayoutKnobFromMenu", toolTip: "", arg1: "divisionBox", arg2: "maxMainDimPopout"
    menu.addMenuItem "Cross: stretch", targetWidget, "actOnLayoutKnobFromMenu", arg1: "divisionBox", arg2: "setCrossAlignToStretch"  if @crossAlign isnt "stretch"
    menu.addMenuItem "Cross: start", targetWidget, "actOnLayoutKnobFromMenu", arg1: "divisionBox", arg2: "setCrossAlignToStart"  if @crossAlign isnt "start"
    menu.addMenuItem "Cross: center", targetWidget, "actOnLayoutKnobFromMenu", arg1: "divisionBox", arg2: "setCrossAlignToCenter"  if @crossAlign isnt "center"
    menu.addMenuItem "Cross: end", targetWidget, "actOnLayoutKnobFromMenu", arg1: "divisionBox", arg2: "setCrossAlignToEnd"  if @crossAlign isnt "end"
    menu.popUpAtHand()

  # The setters below are DISCRETE public mutations (menu entries / prompts / an app
  # building its content), so each SELF-SETTLES — taken on @element since the spec is not a
  # Widget, the canonical wrapper/_NoSettle-core split with ALL logic (incl. the
  # already-in-state guard) in the core, each core ending in @element._invalidateLayout().
  # VerticalStackLayoutSpec's setter block is the family's canonical comment — same idiom,
  # division knobs instead of stack knobs. The size setters address the box pair of the
  # spec's CURRENT axis (main dim: width under 'x', height under 'y'); the cross pair of a
  # box stays set at construction or by a call — the read side tolerates any inconsistency (the
  # recursive dim walkers clamp desired/min to max, and getMaxDim clamps max to desired).
  # The four cross-align setters settle on @element (not @): the spec is not a Widget (see
  # VerticalStackLayoutSpec.setAlignmentToLeft).
  setCrossAlignToStretch: ->
    @element._settleLayoutsAfter => @_setCrossAlignNoSettle "stretch"

  setCrossAlignToStart: ->
    @element._settleLayoutsAfter => @_setCrossAlignNoSettle "start"

  setCrossAlignToCenter: ->
    @element._settleLayoutsAfter => @_setCrossAlignNoSettle "center"

  setCrossAlignToEnd: ->
    @element._settleLayoutsAfter => @_setCrossAlignNoSettle "end"

  # ONE parameterized core for the four wrappers above (the wrappers stay separate because
  # divisionCellMenu addresses them BY NAME).
  _setCrossAlignNoSettle: (newCrossAlign) ->
    if @crossAlign isnt newCrossAlign
      @crossAlign = newCrossAlign
      @element._invalidateLayout()

  desiredMainDimPopout: (menuItem)->
    currentDesired = if @axis == 'y' then @desiredHeight else @desiredWidth
    @element.prompt menuItem.parent.promptTitleAsking("desired size:"), @, "setDesiredMainDim",
      defaultContents: currentDesired.toString()
      floorNum: 10
      ceilingNum: 1000
      isRounded: true

  # thin-wrap-exempt: settles on @element (not @) — not a Widget; canonical otherwise (see above).
  setDesiredMainDim: (newDim) ->
    @element._settleLayoutsAfter => @_setDesiredMainDimNoSettle newDim
  _setDesiredMainDimNoSettle: (newDim) ->
    newDim = Math.round newDim
    return unless newDim
    if @axis == 'y'
      unless @desiredHeight == newDim
        @desiredHeight = newDim
        @element._invalidateLayout()
    else
      unless @desiredWidth == newDim
        @desiredWidth = newDim
        @element._invalidateLayout()

  maxMainDimPopout: (menuItem)->
    currentMax = if @axis == 'y' then @maxHeight else @maxWidth
    @element.prompt menuItem.parent.promptTitleAsking("max size:"), @, "setMaxMainDim",
      defaultContents: currentMax.toString()
      floorNum: 10
      ceilingNum: 1000
      isRounded: true

  # thin-wrap-exempt: settles on @element (not @) — not a Widget; canonical otherwise (see above).
  setMaxMainDim: (newDim) ->
    @element._settleLayoutsAfter => @_setMaxMainDimNoSettle newDim
  _setMaxMainDimNoSettle: (newDim) ->
    newDim = Math.round newDim
    return unless newDim
    if @axis == 'y'
      unless @maxHeight == newDim
        @maxHeight = newDim
        @element._invalidateLayout()
    else
      unless @maxWidth == newDim
        @maxWidth = newDim
        @element._invalidateLayout()
