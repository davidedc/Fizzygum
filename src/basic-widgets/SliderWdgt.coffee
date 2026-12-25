# Sliders (and hence slider button widgets)
# are also the scroll bars every host of scroll indicators presents (ScrollIndicatorHostWdgt:
# a viewport, a spreadsheet).

# The orientation is auto-derived from my geometry (taller-than-wide = vertical);
# a user-forced orientation existed once and was simplified away as uncommon.

class SliderWdgt extends ControllerWdgt

  #: testing

  # Am I a scroll bar my parent presents? I ASK my parent whether it owns me as one (isMyScrollBar,
  # which every host of scroll indicators answers: ScrollIndicatorHostWdgt's), dispatched via ?() so a
  # parent that presents no indicators answers undefined. A content slider -- even one dropped INTO a
  # viewport's content, or into a sheet's cell -- is never its host's vBar/hBar. The one question my
  # chrome-ness (excludedFromEditorFocusTracking) and my click (activated) ask.
  _isMyParentsScrollBar: ->
    @parent?.isMyScrollBar?(@) is true

  #: event handling

  # A slider is editor content when dropped alone (a value control you can select/align), but a
  # host's scroll bar is CHROME: a press on it must neither take the editor focus nor get the
  # editor-focus SELECTION overlay (the hand asks this of a press's ancestry,
  # ActivePointerWdgt._excludedFromEditorFocusTrackingByAncestry), so it scrolls its host and leaves
  # the focus where it was. The SAME class serves both, so I can't blanket-exclude: only the actual
  # bars are excluded, and a content slider stays framable.
  excludedFromEditorFocusTracking: ->
    @_isMyParentsScrollBar()

  # A click on a scroll bar is the bar's: a press on my track has already paged my host (pressBegan's
  # jump), and nothing above me may take the click for one on whatever lies under me -- a spreadsheet
  # would select the cell under its bar, a panel would come forward. A plain slider passes its click
  # on, as every widget does (Widget.activated).
  activated: ->
    return if @_isMyParentsScrollBar()
    super

  #: initialization

  start: undefined
  stop: undefined
  value: undefined
  size: undefined
  offset: undefined
  button: undefined
  # my as-built width, frozen at the first menuEntryPreferredWidth ask (see
  # that method); declared so Duplicator duplication carries it.
  menuEntryNaturalWidth: undefined

  smallestValueIsAtBottomEnd: false

  # ── SCROLL-INDICATOR PRESENTATION (program ruling G4) ─────────────────────────────────────
  # A host's scroll bar wears an indicator presentation: 'thin' (thumb only, untouchable) or
  # 'fat' (the full control, under a hovering pointer). undefined on every OTHER slider — a value
  # control is not an indicator, and none of this touches it.
  indicatorMode: undefined
  # my thumb's alpha in both indicator states: full, because the indicator's thumb colours carry
  # their own (Theme.scrollIndicatorThumb is the scrollbar token, α .35) and a second alpha would
  # dim them twice. My track's alpha in the fat state is the theme's (scrollIndicatorTrackAlpha);
  # a thin indicator paints no track.
  indicatorThumbAlpha: 1
  # and the pair a PLAIN slider wears: an opaque track (the groove) and an opaque thumb (the
  # button's look). Named because two places need them: my constructor (my thumb is built at the
  # class default alpha, opaque too), and the return from an indicator presentation.
  plainTrackAlpha: 1
  plainThumbAlpha: 1
  # The presentation does not ride a file: my host RE-DERIVES it from its own overflow at the
  # first arrange after a restore (a viewport's _afterDeserialization schedules it, a sheet's restore
  # runs it), exactly as it does on a freshly built world, so a snapshot carrying a mode could only
  # ever disagree with it. Merged up
  # the chain by Serializer.transientsForClass, which ADDS to Widget's list.
  @serializationTransients: ["indicatorMode"]

  # I drive numbers, and the number I export is my `value` pin (see `pins`, below).
  producesPinKind: "numerical"
  principalPinLabel: "value"

  idealRatioWidthToHeight: 1/4

  # POSITIONAL for the four numbers, an OPTIONS object for the rest.
  #
  # The numbers are a natural ordered tuple (range, then value, then size) and they are the
  # USER-FACING spelling: a spreadsheet cell accepts typed CoffeeScript, so `new SliderWdgt 0, 100,
  # 30, 10` is a formula a user enters (FormulaCompiler), and it is the documented idiom in
  # src/macros/MACRO-PATTERNS.md. Keeping them positional keeps that terse.
  #
  # The two trailing knobs are FLAGS, and they are why the options object exists: they used to be
  # reachable only by passing holes through the four numbers, and the two groups of callers that
  # wanted them wanted DISJOINT tails — 6 sites wanted only the flag, 2 only the colour — so no
  # parameter ORDER could serve both. Those callers now state the numbers they want and name the
  # knob. Assigned before the super call, preserving the order the all-`@param` form compiled to.
  #   My track holds a colour of its own only when my builder names one (`color`); otherwise I wear
  # my presentation's role, read as I am painted (_surfaceFill), so a slider saved, loaded or
  # duplicated wears the look of the world it is shown in, and a colour set on me later is mine.
  constructor: (@start = 1, @stop = 100, @value = 50, @size = 10, opts = {}) ->
    @color = opts.color
    @smallestValueIsAtBottomEnd = opts.smallestValueIsAtBottomEnd ? false
    super()
    @appearance = new CircleBoxyAppearance(@)
    @__commitExtent new Point 20, 100
    @alpha = @plainTrackAlpha
    # a scrollbar wearing its THIN indicator presentation is narrower than the generic 5px
    # floor every widget carries, and the dial that names that width must mean what it says.
    # (DividerWdgt relaxes its own minimum the same way, for the same kind of reason.)
    @_setMinimumExtent new Point 1, 1
    @__commitExtent new Point 20, 100
    @_buildAndConnectChildren()

  # build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns settled).
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  # The button used to be built BEFORE super -- legacy placement, nothing in the
  # constructor chain reads @button (the Widget ctor and mine size through the
  # _commitBounds/__commitExtent leaves, which never dispatch to _applyExtent).
  _buildAndConnectChildrenNoSettle: ->
    @button = new SliderButtonWdgt
    @_addNoSettle @button

  #: geometry

  # My orientation follows my shape: taller than wide is vertical.
  autoOrientation: ->
    if @height() > @width()
      return "vertical"
    else
      return "horizontal"

  #: drawing

  # Wear an indicator presentation (my host derives it; see
  # ScrollIndicatorHostWdgt._refreshScrollIndicators).
  # PRESENTATION ONLY: my value, my range and my wiring are untouched, which is exactly why the
  # bars stay SliderWdgts instead of becoming a second overlay family. The thin state paints the
  # thumb alone — the track's alpha goes to zero; the fat one shows my track faintly. In both, my
  # thumb wears the indicator's colours and no border instead of the button's look
  # (SliderButtonWdgt._fillForMyState / _strokeForMyState read my mode), and my track the
  # indicator's role instead of the groove (_surfaceFill) unless I hold a colour of my own.
  # `undefined` is the third state and means "not an indicator at all": the plain slider look — the
  # opaque groove, my thumb back in the button's look — and a pointer that stops on me again.
  #   The mode is also an input to my thumb's GEOMETRY (thumbInsetInTrack), so a flip that changes
  # the inset re-lays the thumb here, at the one funnel the mode changes through: a caller that has
  # just laid me out for the old look (my host's _reLayoutScrollbars, my own _reactToBeingAdded)
  # never leaves a thumb sized for one look on a bar wearing the other. Nothing else may be trusted
  # to repair it — a duplicated viewport's bars have no reverse edge to re-read through.
  showAsScrollIndicator: (mode) ->
    return if @indicatorMode is mode
    insetBefore = @thumbInsetInTrack()
    @indicatorMode = mode
    @alpha = switch mode
      when 'fat'  then WorldWdgt.theme.scrollIndicatorTrackAlpha
      when 'thin' then 0
      else             @plainTrackAlpha
    @button?.showAsScrollIndicatorThumb? (if mode? then @indicatorThumbAlpha else @plainThumbAlpha)
    @_reLayoutSelfAndButton() if @thumbInsetInTrack() isnt insetBefore
    @_fullChanged()

  #: colour roles

  # The fill my track wears while I hold no colour of my own (CircleBoxyAppearance._fillColor), read
  # as I am painted: the scroll indicator's track role while I wear an indicator presentation (shown
  # faintly fat, not at all thin: my alpha), else a plain slider's opaque groove. A bar picked up off
  # its host is a plain slider, so it shows the groove, never the indicator's ink at full alpha.
  _surfaceFill: ->
    theme = WorldWdgt.theme
    if @indicatorMode? then theme.scrollIndicatorTrack else theme.sliderTrack

  #: hit testing

  # Am I an indicator the pointer must pass THROUGH? True in every state but 'fat': an indicator
  # is not a target (ruling G3), so a click over a thin bar reaches the content under it.
  # Asked by me and by my thumb.
  indicatorIsIntangible: ->
    @indicatorMode? and @indicatorMode isnt 'fat'

  catchesPointerAt: (aPoint) ->
    return false if @indicatorIsIntangible()
    super

  #: event handling

  # I am CHROME: a drag that starts on me moves my value — that is the whole of what I am — and
  # nothing competes for it. The hand asks this of a press's ancestry
  # (ActivePointerWdgt._touchPressArmsAtOnce) to know whether a FINGER must press and hold before its
  # drag means what a mouse drag means; on a value control it never does (ruling I2: chrome drags
  # need no hold on either device). True in every presentation I can be pressed IN: a THIN scroll
  # indicator is intangible (above), so a press only ever reaches me fat or plain. My thumb is
  # covered by ancestry.
  ownsDragsStartingOnMe: -> true

  #: layout

  # How far my thumb sits inside my track, read by the thumb's own arrange. A thin indicator
  # paints no track for a thumb to sit inside, so there the thumb fills the bar; every look a
  # pointer can press keeps `trackThumbInset` (ScrollIndicatorHostWdgt.buttonScreenBoxOnArrival asks
  # for it).
  trackThumbInset: 2
  thumbInsetInTrack: ->
    if @indicatorIsIntangible() then 0 else @trackThumbInset

  # As a menu entry, prefer the width I was BUILT at, frozen at the first ask
  # (a slider is a stretch control with no intrinsic content width, so its
  # natural width IS its as-built width). The first ask happens at the rows-
  # panel's first arrange — byte-what the old `@width()` read-back answered —
  # but freezing kills the no-shrink ratchet: after the panel stretches me to
  # the widest row, later asks kept reporting the STRETCHED width, so a menu
  # could never narrow again (menu-row-conformance plan, Phase 1).
  menuEntryPreferredWidth: -> @menuEntryNaturalWidth ?= @width()


  initialiseDefaultVerticalStackLayoutSpec: ->
    # use the existing VerticalStackLayoutSpec (if it's there)
    unless @_contentStackSpec?.isContentStackCapable?()
      @_contentStackSpec = new VerticalStackLayoutSpec 0

  #: structure

  _reactToBeingAdded: (whereTo, beingDropped) ->
    @_reLayoutSelfAndButton()
    # An indicator presentation is something a HOST of scroll indicators puts on the bar it HOLDS.
    # Landing anywhere else — the hand, the desktop, a panel — I am a plain slider again, and a plain slider is a
    # target: a thin, pointer-through look must not survive being picked up, or the bar becomes a
    # widget on the desktop that nothing can ever click, with no scroll band left to hover it back.
    # public-call-sanctioned: showAsScrollIndicator IS the one funnel onto this presentation (my
    # host comes through it too) and it settles nothing — it writes two alphas, re-lays my own
    # thumb if the look changes its inset, and repaints.
    @showAsScrollIndicator undefined  unless whereTo.isMyScrollBar? @
    # (My tracking edges are re-declared by the add itself, for me and for every control in a
    # subtree that joins the world with me — see Widget._addNoSettle.)

  #: layout

  # Re-lay-out me and my thumb, then repaint -- the couplet every value/geometry change
  # ends with.
  _reLayoutSelfAndButton: ->
    @_reLayoutSelf()
    @_reLayoutChildren()
    @_changed()

  # I am a size-tracking container of my one child: the thumb tracks my frame
  # (its position is derived from my value + my track geometry). Conforming to
  # the engine's child contract (menu-row-conformance plan, Phase 2b) replaces
  # the old bespoke `_applyExtent` re-lay hook: in a stack/rows-panel arrange
  # the tracking branch sizes me via _setWidthSizeHeightAccordingly (virtual
  # _applyWidth + synchronous _reLayout since I now defer), and any base
  # _applyExtent resize schedules my _reLayout via the valve -- both end HERE.
  # The button guard covers deserialization, where @button can still be a
  # string reference (see unitSize).
  _reLayoutChildren: ->
    if @button? and @button instanceof SliderButtonWdgt
      @button._reLayoutSelf()

  _reLayout: (newBoundsForThisLayout) ->
    super
    @_reLayoutChildren()
    
  initialiseDefaultFrameContentLayoutSpec: ->
    @_contentStackSpec = new FrameContentLayoutSpec FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW , FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW, 0

  
  #: accessing

  rangeSize: ->
    @stop - @start
  
  ratio: ->
    @size / @rangeSize()
  
  unitSize: ->
    # might happen in phase of deserialization that
    # the button reference here is still a string
    # so skip in that case
    if !(@button? and @button instanceof SliderButtonWdgt)
      return 1
    if @autoOrientation() is "vertical"
      return (@height() - @button.height()) / @rangeSize()
    else
      return (@width() - @button.width()) / @rangeSize()

  # A program's move of my knob, as a person's drag of it moves it: `newvalue` becomes my value, my knob is placed
  # for it and what I am wired to is told (updateTarget). A value that is no number, or off my range (start to
  # stop), is refused in words, nothing changed. Read back by getValue.
  # scripting API
  setValue: (newvalue) ->
    value = Number newvalue
    unless Math.min(@start, @stop) <= value <= Math.max(@start, @stop)
      throw new Refusal "This slider takes\n#{@start} to #{@stop}"
    @_takeValue value

  # A WIRE'S DELIVERY into my `value` pin (DataflowEngine._deliverWireValue routes a wired "setValue" here): any
  # value, as delivered, a wire never refused -- a refusal thrown in the drain would reach no one who can answer it.
  _setValueConnector: (newvalue) ->
    @_takeValue Number newvalue

  # MY VALUE BECOMES `value`: the field, what I am wired to told, my knob placed for it
  _takeValue: (value) ->
    @value = value
    # public-call-sanctioned: updateTarget is my one tell of what I am wired to, a public step with no core,
    # reused here by a drag, a program's setValue and a wire alike.
    @updateTarget()
    @_reLayoutSelfAndButton()
    
  # `constrainedButtonPosition`, when supplied, is the button's already-clamped
  # new top-left (passed by SliderButtonWdgt.nonFloatDragging right after it moves
  # the thumb there). Deriving the value from it — instead of reading the just-moved
  # @button.top()/.left()/.bottom() back — decouples value-derivation from the thumb's
  # APPLIED geometry, which is the precondition for ever deferring the thumb's move.
  # It is byte-identical to the old read-back: the raw move inside
  # SliderButtonWdgt.nonFloatDragging (its @_applyMoveTo newPosition call) runs
  # synchronously BEFORE this call, so @button.top() ≡ arg.y, @button.left() ≡
  # arg.x, @button.bottom() ≡ arg.y + @button.height() at that instant. No argument ⇒
  # fall back to the applied button geometry (safe for any other/serialization caller).
  # See docs/archive/softwrap-deferred-layout-conversion-plan.md §6a.
  updateValue: (constrainedButtonPosition) ->
    if constrainedButtonPosition?
      buttonTop = constrainedButtonPosition.y
      buttonLeft = constrainedButtonPosition.x
      buttonBottom = constrainedButtonPosition.y + @button.height()
    else
      buttonTop = @button.top()
      buttonLeft = @button.left()
      buttonBottom = @button.bottom()

    if @autoOrientation() is "vertical"
      if @smallestValueIsAtBottomEnd
        relPos = @bottom() - buttonBottom
      else
        relPos = buttonTop - @top()
    else
      relPos = buttonLeft - @left()

    newvalue = Math.round relPos / @unitSize() + @start

    # the drag's own value, taken as the drag makes it (a program's setValue is what refuses)
    if @value != newvalue
      @_takeValue newvalue

  #: pins and dataflow

  # the bang makes the node fire the current output value
  bang: (newvalue) ->
    # a bang is a FORCE-fire (spec §8): mark stale+forced so it propagates despite the equal-value cutoff.
    world.dataflow.markStale @, true
    return


  updateTarget: ->
    @_fireConnection @value
    return

  reactToTargetConnection: ->
    @updateTarget()

  # The REVERSE half of my wire (connector plan §P8): my target announced that something about it
  # changed, and I RE-READ it instead of being handed a value — a `firesOnAnyChange` edge, the same
  # shape a reflected menu row uses (MenuItemWdgt._subscribeToWhatIShow, which likewise
  # ignores what is delivered). What I re-read is the pin my TRACKING WIRE's own action writes, so I
  # follow exactly what I drive.
  #   A target that a slider can be bound to also says what SCALE that pin lives on
  # (`sliderRangeForPin`, capability-probed — most targets have no answer and want none). Without a
  # range there is no thumb geometry to derive, so I keep what I have; a degenerate range would
  # divide by zero in unitSize.
  #   Public, and sound as the edge's action with no `_<action>Connector` lane: _updateSpecs applies
  # through the non-notifying re-lay tiers and opens no settle, so it JOINS the drain's pass settle
  # the way setValue / setColor do (ControllerWdgt._fireConnection's note on routing).
  reflectTarget: ->
    wire = @_trackingWire()
    return unless wire?
    pin = wire.target.pinDrivenBy? wire.action
    return unless pin?.getterName?
    range = wire.target.sliderRangeForPin? pin
    return unless range?
    @_updateSpecs range.start, range.stop, wire.target[pin.getterName](), range.size

  #: testing

  # Could I FOLLOW this pin of this target — is there a thumb geometry to derive?
  # (ControllerWdgt._canTrackWire, which asks this of the follower because only the follower knows
  # what it can render.) A scale is what I need and what most targets have no answer for, so this is
  # the condition that keeps the "Follows it too" row off almost every wire.
  #   ⚠ Asked again at fire time by reflectTarget, deliberately rather than cached: a menu is built
  # at one moment and clicked at another, and a target can be re-sized or emptied in between — the
  # same reasoning _bindableTargets states for the bind chooser.
  _canReflectPin: (theTarget, pin) ->
    return (theTarget.sliderRangeForPin? pin)?

  #: pins and dataflow

  # My `value` pin's reader (dataflow spec §9.3), which is also what exportedValue answers because
  # `value` is my principal pin: a slider-valued spreadsheet cell reads as its number, and a
  # reference to that cell yields the number. The duck-typed cluster already probed `x.getValue?()`
  # at the setStart/setStop/setSize call sites; this makes a SliderWdgt answer it on itself too.
  # scripting API
  getValue: -> @value

  #: menus
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    menu.addLine()
    menu.addMenuItem "Show value", @, "showValue", toolTip: "display a dialog box\nshowing the selected number"
    menu.addMenuItem "Floor…", @, "floorPopout", toolTip: "set the minimum value\nwhich can be selected"
    menu.addMenuItem "Ceiling…", @, "ceilingPopout", toolTip: "set the maximum value\nwhich can be selected"
    menu.addMenuItem "Button size…", @, "buttonSizePopout", toolTip: "set the range\ncovered by\nthe slider button"
    @_addTargetConnectionMenuEntries menu

  # The three range prompts. ⚠ An action MUST be a STRING method name: ButtonWdgt dispatches
  # `@target[@action]`, so a function literal indexes the target with a stringified function,
  # finds nothing, and throws (its own dev tripwire says so). These read the menu's title from
  # the dispatcher's first slot — the MENU ITEM — which is the same idiom
  # Widget.transparencyPopout uses: the row's rows panel joins its pop-up's title and the question
  # (CommandPanelWdgt.promptTitleAsking).
  floorPopout: (menuItem) ->
    @prompt menuItem.parent.promptTitleAsking("floor:"), @, "setStart",
      defaultContents: @start.toString()
      floorNum: 0
      ceilingNum: @stop - @size
      isRounded: true

  ceilingPopout: (menuItem) ->
    @prompt menuItem.parent.promptTitleAsking("ceiling:"), @, "setStop",
      defaultContents: @stop.toString()
      floorNum: @start + @size
      ceilingNum: @size * 100
      isRounded: true

  buttonSizePopout: (menuItem) ->
    @prompt menuItem.parent.promptTitleAsking("button size:"), @, "setSize",
      defaultContents: @size.toString()
      floorNum: 1
      ceilingNum: @stop - @start
      isRounded: true

  # my value in a bubble, as the value it is (_informOfValue)
  showValue: ->
    @_informOfValue @value

  #: accessing

  # Adopt a whole scale at once — the APPLY half of reflectTarget, and a reflect-without-firing (it
  # deliberately does not call updateTarget: I am SHOWING a value, not producing one, so announcing
  # would drive my target from my own reflection).
  #   PRIVATE: the only caller is my own reflectTarget. It was public while a viewport pushed
  # four numbers into the bars it held fields for; the reverse edge (connector §P8) makes the bar
  # pull instead, so there is no external caller left and the [U] call-separation rule is right to
  # say so.
  _updateSpecs: (start, stop, value, size)->
    if start? then @start = start
    if stop? then @stop = stop
    if value? then @value = value
    if size? then @size = size
    @_reLayoutSelf()

    @button._reLayoutSelf()

    # self + thumb: the re-lays above move/resize the button through
    # non-notifying tiers — a widget invalidates only itself
    # (widget-citizenship contract point 2).
    @_fullChanged()
  
  setStart: (num) ->
    if typeof num is "number"
      @start = Math.min Math.max(num, 0), @stop - @size
    else
      newStart = parseFloat num
      @start = Math.min Math.max(newStart, 0), @stop - @size  unless isNaN newStart
    @value = Math.max @value, @start
    @updateTarget()
    @_reLayoutSelfAndButton()
  
  setStop: (num) ->
    if typeof num is "number"
      @stop = Math.max num, @start + @size
    else
      newStop = parseFloat num
      @stop = Math.max newStop, @start + @size  unless isNaN newStop
    @value = Math.min @value, @stop
    @updateTarget()
    @_reLayoutSelfAndButton()
  
  #: event handling

  # A track press JUMPS my button to the pointer and drags it from there when my owning context asks
  # for that, and then the press STOPS here; otherwise it goes on up (a slider sitting on a pane lets
  # a press on its track reach the pane).
  pressBegan: (pos) ->
    # jump-drag policy is the OWNING CONTEXT's (a host of scroll indicators / a prompt) — capability via ?(),
    # instead of `(parent instanceof ViewportWdgt) or (parent instanceof PromptWdgt)`
    # (type-test-elimination ε)
    if @button.parent == @ and @parent?.sliderTrackPressJumpsButton?()
      # the hand now non-float drags my button, so the button shows pressed: that is the hand's
      # answer about it (ActivePointerWdgt.pressesOn), and the hand tells it so. `pos` is the press point in my
      # plane, which is my button's: the hand measures the drag from it as it is
      world.hand.nonFloatDragWdgtFarAwayToHere @button, pos
      return false
    true


  #: accessing

  setSize: (size) ->
    if typeof size is "number"
      @size = Math.min Math.max(size, 1), @stop - @start
    else
      newSize = parseFloat size
      @size = Math.min Math.max(newSize, 1), @stop - @start  unless isNaN newSize
    @value = Math.min @value, @stop - @size
    # the resize mechanism happens to keep the
    # button's value stable, so there is no
    # need to update the target.
    #@updateTarget()
    @_reLayoutSelfAndButton()
  
  
  #: pins and dataflow

  # `value` is my principal pin and the only READABLE one here (getValue -> @value). start/stop/size
  # are write-only for want of readers, not by policy. Each pin states its own kinds, so "a bang takes
  # anything" and "a value takes a number or the string spelling of one" are said once each.
  # ⚠ `value` is the ONE readable pin in the tree that cannot declare `announces`, and the reason is
  # worth keeping because the answer looks like "obviously yes". Every value-PRODUCING path
  # (setValue / setStart / setStop) does announce — but my value-SHOWING path does not, and must
  # not yet: `_updateSpecs` is how I REFLECT a target, and an announcement there would re-fire on
  # every drain pass, because it has no equal-value cutoff.
  # That is a self-sustaining loop with no cycle in it at all.
  #   ⇒ closing it is the follower arc's business, not a one-liner: that path needs the cutoff first,
  # and the only thing it would buy is a follower OF a follower — which needs a second reflector to
  # exist, since I am the only one and I can only render a pin whose target answers
  # `sliderRangeForPin`. Filed in BACKLOG.
  pins: -> super().concat [
    new PinSpec "bang!", "any",                    set: "bang"
    new PinSpec "value", ["numerical", "string"],  set: "setValue", get: "getValue"
    new PinSpec "start", "numerical",              set: "setStart"
    new PinSpec "stop",  "numerical",              set: "setStop"
    new PinSpec "size",  "numerical",              set: "setSize"
  ]

  