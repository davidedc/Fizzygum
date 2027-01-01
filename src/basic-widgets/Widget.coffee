# "Widget" is a more understandable name for the concept of "Morph"
# (from the Greek "shape" or "form"). A Widget is an interactive
# graphical object.
# (General information on the Morphic system
# can be found at http://wiki.squeak.org/squeak/30 )

# Widgets exist in a tree, rooted at a World or at the Hand.
# The widgets owns subwidgets. Widgets are drawn recursively;
# if a Widget has no owner it never gets drawn
# (but note that there are other ways to hide a Widget).
# scripting API calls: Widget.embed, Widget.moveTo

class Widget extends TreeNode

  # we want to keep track of how many instances we have
  # of each Widget for a few reasons:
  # 1) it gives us an identifier for each Widget
  # 2) profiling
  # 3) generate a uniqueIDString that we can use
  #    for example for hashtables
  # each subclass of Widget has its own static
  # instancesCounter which starts from zero. First object
  # has instanceNumericID of 1.
  # instanceNumericID is initialised in the constructor.
  @instancesCounter: 0
  # lastBuiltInstanceNumericID is the source of instanceNumericID (see assignUniqueID). Unlike
  # instancesCounter (the never-reset lifetime/profiling count) it is RESET to 0 per widget class
  # at ResetWorld (WorldWdgt), so SystemTest widget IDs restart deterministically each test.
  @lastBuiltInstanceNumericID: 0
  instanceNumericID: 0

  # Serialization: own properties the serializer must SKIP (frame timing + the
  # WorldWdgt.geometryVersion-keyed derived geometry caches — all re-derived on demand
  # after a restore). Merged up the class chain by Serializer.transientsForClass; a
  # subclass ADDS to this list, so a subclass declares its OWN fields and nothing else.
  # See docs/architecture/serialization-duplication-reference.md §5.
  @serializationTransients: [
    # frame timing for throttled stepping (fps > 0, non-synchronised: BlinkerWdgt, BouncerWdgt, the
    # sample plots) — wall-clock, so it cannot ride a file. A restored stepper has none, and the stepping
    # loop re-seeds it on first sight (WorldWdgt._runChildrensStepFunction, `lastTime ?=`); the
    # DUPLICATOR copies it, which keeps a throttled clone's cadence in phase with its original.
    "lastTime"
    # a widget's BackBuffer, its render cache — the canvas, its context and its shadow-silhouette
    # twin all travel inside it. Rebuilt on demand by _createRefreshOrGetBackBuffer, so it is never
    # serialized; the restored widget re-renders it on its first paint. (A DRAWN CanvasWdgt's raster
    # is no cache but content: CanvasWdgt.drawnRaster holds that same canvas under a name that rides
    # a save.)
    "backBuffer"
    # (the DERIVED-STATE fields -- every cached<X>/check<X>Cache pair, childrenBoundsUpdatedAt, the
    # island my last-painted records are on -- are not listed: the serializer skips them by NAME, through
    # Widget.isDerivedStateField below, so a new cache pair needs no line here)
    # flush-scoped settle-engine bookkeeping (ordered down-walk Stage B1): the flag mirrors the
    # work-list's lifecycle and is cleared when the drain completes, so persisting it would only
    # bake a stale own-property into saved files (a restored flag has no matching work-list entry).
    # Duplication needs no handling: outside a layout flush every flag is false
    # (__flagHasDirtyDescendantUpwards is flush-local scratch) and a copy cannot run mid-flush
    # (recalculateLayouts' re-entrancy guard), so a field-copy only ever copies false.
    "hasDirtyDescendant"
    # per-frame damage-rect bookkeeping — every field pairs with world-level per-flush
    # state that is never serialized: the _changed()/_fullChanged() dedupe flags mirror membership
    # in world.widgetsWithMaybeChanged(Full)PaintBounds, the *WhenLastPainted footprints and the
    # src/dst indices are consumed by the flesh-out. A restored `true` dedupe flag has no matching
    # work-list entry, so it would permanently SUPPRESS damage reporting on the restored widget
    # (the menu a world snapshot was saved from came back leaving repaint artifacts when moved —
    # the triggering click's bringToForeground marks the menu damaged right before the save runs).
    # Duplication keeps the whole family consistent: world.noteWidgetCopied (the
    # alignCopiedWidgetToDamageInfoDataStructures aligner) inherits work-list membership, so a
    # copied true dedupe flag always has its matching entry; copied *WhenLastPainted footprints on
    # the SCREEN are truthful for a copy born at the original's position (worst case an over-erase
    # of the original's box — extra repaint, never lost damage), while footprints on an island's
    # buffer are dropped by the same aligner, the copy not carrying the island that gives them
    # meaning; and the src/dst indices are flush-local (_cleanupSrcAndDestRectsOfWidgets),
    # undefined whenever a copy can run.
    "paintBoundsMaybeChanged", "fullPaintBoundsMaybeChanged"
    "clippedBoundsWhenLastPainted", "fullClippedBoundsWhenLastPainted"
    "srcDamageRectIndex", "dstDamageRectIndex"
    # my emptying mark (_beingEmptied): true only inside one synchronous destroy-until-empty loop, so a save, which
    # never runs inside one, would only bake a stale own-property into the file
    "_beingEmptied"
  ]

  # DERIVED STATE, told by the field's NAME -- ONE rule with three readers that must agree: the
  # Serializer never writes such a field, the Duplicator never copies one, and WorldInventory never
  # counts retention through one.
  #   - the version-keyed cache pairs, cached<X> + check<X>Cache (TreeNode's root() and
  #     firstParentClippingAtBounds(), my bounds/clip/visibility caches), and the frame-stamped
  #     childrenBoundsUpdatedAt: each re-derives on its first read. A copied cache arrives stamped at
  #     the CURRENT version yet holds the ORIGINAL's value (a mid-assembly clone's root() answered
  #     the original's world), and a saved one can point into a subtree destroyed since the last
  #     structure change (root() never reads it stale, but a walker reads the raw field), which pulls
  #     dead subtrees into a snapshot;
  #   - the island my last-painted records are on, _islandBufferSource* (transforms §8.1): paint state
  #     spent at flesh-out. A snapshot must not pin an island, and a clone has never painted, so a
  #     copied island would mark a false "vacated" place on the original's buffer.
  # A new cache is covered by being NAMED like one: there is no list to add it to.
  @isDerivedStateField: (name) ->
    /^cached[A-Z]/.test(name) or /^check[A-Z].*Cache$/.test(name) or
      name is "childrenBoundsUpdatedAt" or /^_islandBufferSource/.test(name)

  appearance: undefined

  # HOW ROUND MY CORNERS ARE, when I wear an appearance that has any. It lives HERE rather than on
  # BoxWdgt because it is part of the widget↔appearance contract and always was: every rounded
  # appearance reads `@widget.cornerRadius` unconditionally and supplies its own default when the
  # widget declares none (BoxyAppearance.getCornerRadius). Undeclared, that read was the only
  # statement of the contract — and its setter twin lived on ONE subclass, so the "Corner radius…"
  # prompt and the `corner radius` pin that every rounded widget offers reached nothing on the
  # sixteen classes that are not BoxWdgts.
  #   `undefined` means "I have no opinion, use the shape's default" — which is why the field is not
  # given a number here.
  cornerRadius: undefined

  dragsDropsAndEditingEnabled: true

  # we conveniently keep all geometry information
  # into a single property (a Rectangle). Only
  # a few geometry-related methods should directly
  # access this property.
  bounds: undefined
  minimumExtent: undefined
  color: Color.create 80, 80, 80
  strokeColor: undefined

  lastTime: undefined
  # when you use the high-level geometry-change methods
  # you don't actually change the geometry right away,
  # you just ask for the desired change and wait for the
  # layouting mechanism to do its best to satisfy it.
  # Here we store the desired extent and position.
  desiredExtent: undefined
  desiredPosition: undefined

  # 1: fully opaque, 0: fully transparent
  alpha: 1

  # the padding area of a widget is INSIDE a widget and
  # responds to mouse events.
  # The padding area should be empty, not drawn, except
  # for debugging or "interim painting" purposes such
  # as highlights.
  # The padding's purpose is to give the option to widgets
  # to accommodate for spacing between their contents and
  # their bounds, so to enable consecutive widgets to
  # have some spacing in between them.
  # Note that paddings of consecutive widgets do add up.
  # The padding area reacts to mouse events ONLY IF
  # it's filled with color. Otherwise, it doesn't.
  # This is consistent with the concept that Widgets only
  # react within their "filled" region.
  paddingTop: 0
  paddingBottom: 0
  paddingLeft: 0
  paddingRight: 0

  # backgroundColor and backgroundTransparency fill the
  # entire rectangular bounds of the widget.
  # I.e. they area they fill is not affected by the
  # padding or the actual design of the widget.
  backgroundColor: undefined
  backgroundTransparency: 1

  # for a Widget, being visible and collapsed
  # are two separate things.
  # isVisible means that the widget is meant to show
  #  as empty or without any surface. BUT the widget
  #  will still take the usual space.
  # Collapsed means that the widget, whatever its
  #  content or appearance or design, is not drawn
  #  on the desktop AND it doesn't occupy any space.
  isVisible: true
  collapsed: false

  # if a widget is a "template" it means that
  # when you floatDrag it, it creates a copy of itself.
  # it's a nice shortcut instead of doing
  # right click and then "Duplicate"
  isTemplate: false
  _acceptsDrops: false
  fps: 0

  # usually Widgets can be detached from Panels
  # by grabbing them (there are exceptions, for example
  # buttons don't stick to the world but stick to Panels,
  # widget that "select" based on dragging such as the colour palette).
  # However you can get them to stick to Panels (and the desktop)
  # by toggling this flag
  isLockingToPanels: false
  # even if a Widget is locked to its parent (which is
  # the default) or locks to Panels (because isLockingToPanels is
  # set to true), it could be STILL BE dragged
  # (if any of its parents is loose).
  #
  # Setting this flag prevents that: a Widget rejecting
  # a drag can never be part of a chain that is dragged.
  # An example is buttons that are part of a compound Widget
  # (such as the Inspector):
  # in those cases you can never drag the compound Widget by
  # dragging a button (because it is a common behaviour to
  # "drag away" from a button to avoid actioning it when one
  # mousedowns on it). (Note however that buttons on the desktop
  # are draggable).
  # Another example are widgets like the colour palette where
  # users can drag the mouse on them to pick a color: it would be
  # weird if that caused a drag of anything.
  defaultRejectDrags: false

  # menu merging is useful when you want a "parent"
  # menu to take over the menus of their children.
  # This assumes that for certain widgets is OK to just exist
  # "in their whole" without letting the user obviously take it
  # apart or mess with its parts.
  #
  # The best example is scrollable text: when one right-clicks
  # on scrollable text, the menu OF THE VIEWPORT that
  # contains it takes over.
  #
  # Otherwise, without merging, there would FIRST be a
  # multiple-selection menu to spacially demultiplex which
  # widget is the one of interest
  # (the text widget, or the Panel, or the ViewportWdgt?). And
  # if the user wanted to resize the scroll text, which Widget
  # would the user have to pick? It would be very confusing.
  #
  # Instead, in this example above, one can naturally
  # resize the Viewport, or change its color, or delete it,
  # instead of operating on the text content.
  #
  # Note that, on the other side, for this to work the menu of
  # the ViewportWdgt has to give menu entries "peeking" them
  # from the text widget it contains, e.g. to change the font size
  #
  # Note that this mechanism could be overridden for "advanced"
  # users who want to mangle with the sub-components of a scrollable
  # text
  takesOverAndMergesChildrensMenus: false

  clickOutsideMeOrAnyOfMeChildrenCallback: [undefined]

  # ── the two per-class halves of the PIN protocol (see `pins`, below) ──────────────────────────
  # What kind of value I produce when I act as a dataflow SOURCE ("numerical" | "string" | "color", or
  # "any" for a widget that forwards whatever it received), and so THE DECLARATION THAT I DRIVE OTHERS:
  # a class that names a kind answers its wires to whoever asks (wiring), and one that names none
  # drives nothing.
  #   The same declaration feeds both halves of the connect UI: Wiring.openTargetPropertySelector filters
  # the target's pins by it, and Wiring.openConnectionGestureMenu words its tooltip from it. Stating the
  # kind separately in each place lets the two drift silently — nothing compares a tooltip's adjective
  # against the menu it describes.
  producesPinKind: undefined

  # THE WIRES I DRIVE OTHERS BY: an ordered list of WireSpec, one per relationship. Mine to hold, since
  # they are saved with me, copied with me, and read where they stand by the storage graph
  # (graphEdgesOut); made, cut and fired by my Wiring (wiring), never by hand.
  #   A PROTOTYPE default of `undefined`, NOT an empty array: a shared array on the prototype would be
  # mutated by whichever widget wired first and seen by every other one. So an unwired widget carries no
  # own `wires` property and serializes without one, which is why Wiring.unwireFrom `delete`s the field
  # rather than leaving an empty array behind.
  #   ⛔ There is deliberately NO single target/action pair beside it: a wire's facts stand once, in its
  # record, and a second wire is a second record.
  wires: undefined

  # The LABEL of my principal pin — the one `exportedValue` reads when something asks for my value
  # without naming a pin (a spreadsheet reference, the dataflow drain). undefined => I export no
  # value. By label rather than by setter because a principal pin may legitimately be READ-ONLY
  # (StringFieldWdgt's value), and then there is no setter to name it by.
  principalPinLabel: undefined

  # hover help text: the tooltip shown once the pointer has rested on me. Declared on the base because
  # the hand reads it on whatever widget the pointer is over (ActivePointerWdgt._declareToolTip, the one
  # seat of when a tip shows: it declares the tip, the world reconciles it) — widgets on branches that
  # share no ancestor below Widget.
  # A subclass may state its own by declaring a value; ButtonWdgt's constructor reads
  # opts.toolTip GUARDED so that a declared value survives construction.
  toolTipMessage: undefined

  textDescription: undefined

  # note that not all the changed widgets have this flag set
  # because if a parent does a _fullChanged, we don't set this
  # flag in the children. This is intentionally so,
  # as we don't want to navigate the children too many times.
  # If you want to know whether a widget has changed its
  # position, use the hasMaybeChangedPaintBounds:
  # method instead, which looks at this flag (and another one).
  # See comment below on fullPaintBoundsMaybeChanged
  # for more information.
  paintBoundsMaybeChanged: false
  clippedBoundsWhenLastPainted: undefined

  # you'd be tempted to check this flag to figure out
  # whether any widget has possibly changed position but
  # you can't. If a PARENT has done a _fullChanged, the
  # children are NOT set this flag. This flag is set
  # only for the parent widget, and it's important that
  # it stays that way for how the mechanism for fleshing out
  # the damage rectangles works. We flesh out the rectangles
  # of the "fully damaged" widgets separately looking at this
  # flag, and we remove the rectangles of the sub-widgets that
  # have a parent with this flag since we know that they are
  # already covered.
  # If you want to figure out whether a widget has changed,
  # use the hasMaybeChangedPaintBounds: method,
  # which checks recursively with the parents both the
  # fullPaintBoundsMaybeChanged flag and the
  # paintBoundsMaybeChanged flag.
  # Another way of doing this is to mark with a special flag
  # all the widget that touch their bounds or positions, but
  # then it's sort of costly to un-set such flag in all such
  # widgets, as we'd have to keep the "changed" widgets in a special
  # array to do that. Seems quite a bit more work and complication,
  # so just use the method.
  fullPaintBoundsMaybeChanged: false
  fullClippedBoundsWhenLastPainted: undefined

  # THE SURFACE MY TWO LAST-PAINTED RECORDS ABOVE ARE ON (transforms §8.1). undefined: I was last painted on
  # the world canvas, and they are screen rects. An island: I was last painted into its buffer, and they are
  # places ON THAT BUFFER, relative to the island's slot origin; at flush the island carries them to the
  # screen as it stands then (WorldWdgt._screenRectOfLastPaintedRecord). Written with the records at paint,
  # spent with them by the full lane, never carried by a copy or a file (isDerivedStateField): a place on a
  # buffer read without its island would pass for a screen rect.
  _islandBufferSourceIsland: undefined

  cachedFullBounds: undefined
  checkFullBoundsCache: undefined
  childrenBoundsUpdatedAt: -1

  cachedFullClippedBounds: undefined
  checkFullClippedBoundsCache: undefined

  cachedVisibleBasedOnIsVisibleProperty: undefined
  checkVisibleBasedOnIsVisiblePropertyCache: undefined

  cachedClippedThroughBounds: undefined
  checkClippedThroughBoundsCache: undefined

  cachedClipThrough: undefined
  checkClipThroughCache: undefined

  cachedIsInCollapsedSubtree: undefined
  checkIsInCollapsedSubtreeCache: undefined

  srcDamageRectIndex: undefined
  dstDamageRectIndex: undefined

  layoutIsValid: true
  # (ordered down-walk Stage B2 — docs/archive/ordered-downwalk-stage-b-plan.md) FLUSH-LOCAL dirty-path
  # flag: true while I am a still-invalid work-list entry or an ancestor of one, steering the
  # settle engine's root-down walk (WorldWdgt.__downWalkLayout descends only through flagged
  # nodes). Derived FRESH each settle round from the work-list itself
  # (__flagHasDirtyDescendantUpwards, called only by _recalculateLayoutsBody's derivation — never
  # at enqueue/attach time), and cleared wholesale when the flush completes (recalculateLayouts'
  # finally, via world._widgetsFlaggedHasDirtyDescendant). Outside a flush every flag is false — which is why
  # it must stay in @serializationTransients even though its resting own-value is false.
  hasDirtyDescendant: false
  # The ACTIVE layout spec (a LayoutSpec-family object) — HOW I participate in my
  # container's layout right now. FREE-FLOATING = no spec OWNS my placement: undefined, or a
  # follower spec (StretchLayoutSpec — proportional placement MEMORY, ownsPlacement()
  # false) — see isFreeFloating and the LayoutSpec family contract.
  layoutSpec: undefined
  # The kept content-stack spec (VerticalStackLayoutSpec / FrameContentLayoutSpec) — spec
  # DATA persists across detachment (an element grabbed OUT of a stack keeps its explicit
  # grow/alignment for a later re-adoption); the adopting arranges read/refresh it and make
  # it the active @layoutSpec.
  _contentStackSpec: undefined
  # the widget's division constraint box (a DivisionStackLayoutSpec) once it has a private
  # one — see _ensureDivisionBox() / _divisionBoxOrDefaults() in the Layouts section
  _divisionBox: undefined

  _showsAdders: false

  highlighted: false

  # I am a transient EPHEMERAL overlay (a pin-out label, a drag affordance: the charging ring, the
  # armed label, the view-only badge), created and destroyed by a per-cycle reconciler in
  # WorldWdgt.doOneCycle, not by normal widget code. A dedicated overlay class (DragChargingRingWdgt)
  # sets this on its prototype; ad-hoc overlays (the ToolTipWdgts that show a pin-out, a drag's label, a tip) set it
  # per-instance at creation. Read via the isEphemeral()
  # capability, which drives hit-test exclusion, shadow-skip and exclusion from every copy and save (below).
  _ephemeralOverlay: false

  destroyed: false

  # AM I BEING EMPTIED, destroy by destroy, until no child of mine is left: from the ENTRY of my teardown
  # (_fullDestroyNoSettle, which destroys every child of mine, then me) and for the length of an emptying of me
  # (fullDestroyChildren: the world's reset, a viewport replacing its contents). Read through isBeingEmptied.
  _beingEmptied: false

  shadowInfo: undefined

  #: layout

  initialiseDefaultFrameContentLayoutSpec: ->
    @_contentStackSpec = new FrameContentLayoutSpec FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW , FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW, 1
    # bind the element NOW (the capture re-binds it later): a PRE-capture measure's
    # total-fallback (getWidthInStack, U2) derives its answer from the element's
    # natural width, so it needs the back-ref before the first arrange runs.
    @_contentStackSpec.element = @

  initialiseDefaultVerticalStackLayoutSpec: ->
    # use the existing kept spec (if it's there — including a FrameContentLayoutSpec whose
    # widget moved from a window into a stack: the capability keeps explicit edits alive)
    unless @_contentStackSpec?.isContentStackCapable?()
      # no grow arg: UNDECIDED — the capture derives it from the add-time relationship
      # (a full-width add tracks the stack, a narrower add keeps its size — D2-def,
      # docs/archive/sizing-model-unification-plan.md §9.1/§9.5)
      @_contentStackSpec = new VerticalStackLayoutSpec
      # element bound now for the pre-capture measure fallback (see the window-content twin above)
      @_contentStackSpec.element = @

  #: event handling

  # THE CERTIFIED CONTEXT GESTURE HAPPENED — from EITHER trigger. A secondary press's release and a
  # press-and-hold certify the same thing ("your context menu was asked for"), so the hand dispatches
  # this one verb for both, and an override here is reached by both alike. `pos` is where the gesture
  # landed, in my own plane; the standard menu opens at the pointer and so reads nothing from it.
  contextMenuRequested: (pos) ->
    # you could bring up what you right-click,
    # however for example that's not how OSX works.
    # Perhaps this could be a system setting?
    #@bringToForeground()

    world.hand.openContextMenuAtPointer @

  #: printing

  getTextDescription: ->
    if @textDescription?
      return @textDescription + "" + (@constructor.name.replace "Wdgt", "") + " (adhoc description of widget)"
    else
      return (@constructor.name.replace "Wdgt", "") + " (class name)"

  uniqueIDString: ->
    @widgetClassString() + "#" + @instanceNumericID

  widgetClassString: ->
    @constructor.name or @constructor.toString().split(" ")[1].split("(")[0]

  #: initialization

  assignUniqueID: ->
    @constructor.instancesCounter++
    @constructor.lastBuiltInstanceNumericID++
    @instanceNumericID = @constructor.lastBuiltInstanceNumericID

  #: initialization

  constructor: ->
    super()
    # every construction of every widget passes here, the one place it is registered (see
    # registerThisInstance)
    @registerThisInstance()
    @assignUniqueID()

    @bounds = Rectangle.EMPTY
    @minimumExtent = new Point 5,5

    @_commitBounds new Rectangle 0,0,50,40

    @lastTime = Date.now()
    # Note that we don't call
    # that's because the actual extending widget will probably
    # set more details of how it should look (e.g. size),
    # so we wait and we let the actual extending
    # widget to draw itself.

  # A widget is in the `instances` set of its class AND OF EVERY SUPERCLASS while it lives: this
  # adds it to each, walking up from its own class (unregisterThisInstance takes it out of each).
  # It is called once per widget that comes into being: by Widget's constructor -- every
  # construction reaches it, since every widget constructor calls super -- by the Duplicator for
  # a copy and by the Deserializer for a restored widget, neither of which runs a constructor.
  # Only widgets register; every class carries the set (the meta-system emits it, and it is the
  # mark boot's classNamed knows a class by), so another class's stays empty.
  #
  # TODO this mechanism can be tested like so:
  # open AnalogClockWdgt and then from the console:
  #    window.AnalogClockWdgt.instances
  # ...should give one object
  #    window.AnalogClockWdgt.__super__.constructor.instances.forEach((each) => console.log(each.constructor.name==="AnalogClockWdgt"));
  # should only give one 'true'
  #    window.AnalogClockWdgt.instances.forEach((each) => each.fullDestroy());
  # should destroy all clocks
  #    window.AnalogClockWdgt.instances
  # should show empty set
  #    window.AnalogClockWdgt.__super__.constructor.instances.forEach((each) => console.log(each.constructor.name==="AnalogClockWdgt"));
  # should type all 'false'
  registerThisInstance: ->
    goingUpClassHierarchy = @constructor
    loop
      # __super__ will always get to Object,
      # which doesn't have the "instances" property
      if !goingUpClassHierarchy.instances?
        break
      goingUpClassHierarchy.instances.add @
      goingUpClassHierarchy = goingUpClassHierarchy.__super__.constructor

  #: lifecycle

  # When a widget is destroyed (_destroyNoSettle), and a world as it dissolves
  # (WorldWdgt._dissolveWorldNoSettle): it leaves each `instances` set registerThisInstance
  # put it in, its class's and every superclass's.
  unregisterThisInstance: ->
    goingUpClassHierarchy = @constructor
    loop
      # __super__ will always get to Object,
      # which doesn't have the "instances" property
      if !goingUpClassHierarchy.instances?
        break
      goingUpClassHierarchy.instances.delete @
      goingUpClassHierarchy = goingUpClassHierarchy.__super__.constructor


  #: hit testing

  # ===== the pointer hit test: TWO questions, and this is the outer one =====

  # IS THE POINTER'S TARGET ME, HERE? The whole question ActivePointerWdgt.topWdgtUnderPointer
  # asks of every candidate, in ONE place and under a name — so that a class can state its own
  # answer (CaretWdgt does) and any other subsystem can ask exactly what the pointer asks,
  # neither of which a conjunction spelled out at the call site allows.
  # aPoint is in MY plane (the caller maps it through screenPointToMyPlane).
  #   The conjuncts are AM-I-THERE (clipped bounds), AM-I-SHOWN (visible, not collapsed),
  # DOES-MY-SURFACE-STOP-IT (catchesPointerAt), AM-I-EVEN-MATERIAL (ephemerals — pinout
  # markers, drag affordances — are reconciler-owned overlays, non-interactable by
  # definition; the isEphemeral() capability replaced the two former per-marker predicates),
  # AM-I-A-PICTURE, AM-I-UNCUT and AM-I-UNHIDDEN (asked last, because they walk my ancestors: see
  # below). CaretWdgt overrides the whole thing to false, with its own reason.
  isPointerTargetAt: (aPoint) ->
    return false unless @clippedThroughBounds().containsPoint(aPoint) and
      @visibleBasedOnIsVisibleProperty() and
      not @isInCollapsedSubtree() and
      @catchesPointerAt(aPoint) and
      not @isEphemeral()
    # AM-I-A-PICTURE: an ancestor may show one of its children as a PICTURE (a desktop link's glyph:
    # DesktopLinkWdgt._showsChildAsAPicture). Nothing in that child's subtree is then a pointer
    # target, so a press there falls to the ancestor, which takes the press, the release and the
    # click as one widget. It has to be asked on this walk, of the child the walk came up through:
    # TreeNode.topWdgtSuchThat asks CHILDREN FIRST, so an answer of the ancestor's own never reaches
    # them (InertIconHolderWdgt's header). An ancestor that declares no picture answers nothing here.
    # AM-I-UNCUT: clipped bounds answer only for the RECTANGLE a clipping ancestor clips to. An
    # ancestor that clips its children to a ROUNDED outline (FrameWdgt's rounded child clip, and a
    # tool cell's, GlassBoxBottomWdgt: each answers _roundedChildClipRadii — probed like
    # mapsPlaneOfChild in the plane walks) also cuts its corner notches away, and a point
    # there falls through to whatever lies behind that ancestor, exactly as a press in the
    # ancestor's OWN notch does: the pointer agrees with the paint. Each such ancestor tests the
    # point in its own plane with its own shape test (the one its notch answers with), the point
    # carried there through the screen by the same plane mappings that brought it from the screen
    # to me.
    # AM-I-UNHIDDEN: inside a transform island (an ancestor that rotates or scales the plane of the
    # child the walk came up through: it answers rotationDegreesOfChildPlane and maps that plane) my
    # clipped bounds stop at the island's slot box: the island cuts its children to that box alone, a
    # clip pure in their plane (TransformFrameWdgt.clipThrough), so no clip above the island reaches
    # them -- a window's box for its content, a panel's edge, a viewport's. Each such island tests
    # the point, carried into its own plane the same way, against the box it SHOWS (its
    # clippedThroughBounds: its turned footprint cut by every clip above it), as its paint is cut: a
    # press where my ink is hidden meets whatever shows there.
    # With no such ancestor (no rounded frame, tool cell or island above me), one walk up, no mapping;
    # with some, the screen point is found once, at the first of them.
    screenPoint = undefined
    pointIn = (widget) => widget.screenPointToMyPlane (screenPoint ?= @localPointToScreen aPoint)
    childOnMyPath = @
    ancestor = @parent
    while ancestor?
      return false if ancestor._showsChildAsAPicture? childOnMyPath
      return false if ancestor._roundedChildClipRadii?()? and !ancestor.appearance.shapeContainsPoint pointIn ancestor
      return false if ancestor.rotationDegreesOfChildPlane? and ancestor.mapsPlaneOfChild(childOnMyPath) and !ancestor.clippedThroughBounds().containsPoint pointIn ancestor
      childOnMyPath = ancestor
      ancestor = ancestor.parent
    true

  # DOES MY SURFACE STOP THE POINTER HERE? The inner half: purely about the surface I present,
  # with no say about visibility, materiality or z-order. TOTAL — false outside my bounds — so
  # it is safe to ask on its own.
  #   ⚠ THIS IS NOT "AM I SEE-THROUGH HERE", and the trap runs in both directions. A widget can
  # paint almost nothing and still stop the pointer everywhere: a StringWdgt is ~97% ink-free
  # (measured) and stays clickable between its glyphs, because clicking text means clicking the
  # LINE, not the strokes (off its line its claim is loose, yieldsPointerAt: a widget that is not
  # its ancestor and shows there takes the press). And a widget can be as opaque as you like and
  # stop nothing: a MenuWdgt is a pure structural wrapper whose body is drawn by a child, so it
  # declares `-> false` and the hit falls through to that child (and, at the rounded corners, past
  # it). Neither is a statement about @alpha, which this NEVER consults — an alpha-0 panel is
  # invisible and still stops clicks.
  #   The default follows the SHAPE, which is the appearance's business (Appearance.shapeContainsPoint);
  # an appearance-LESS widget claims its whole box. That default is load-bearing, not a convenience:
  # flipping it to "appearance-less means pointer-through" was tried and regressed ~70 tests
  # (docs/archive/container-regularization-plan.md §5.6) — menus, inspectors, spreadsheets and
  # sliders all rely on a plain widget catching clicks over its bounds.
  catchesPointerAt: (aPoint) ->
    if @appearance?
      @appearance.shapeContainsPoint aPoint
    else
      @boundsContainPoint aPoint

  # IS MY CLAIM ON THE POINTER LOOSE HERE? Asked only of a point I am the pointer's target at
  # (isPointerTargetAt), and it takes nothing back from that answer: it says the point is inside
  # my box but OFF MY SUBSTANCE -- beside a text's lines (StringWdgt, TextWdgt), outside an icon's
  # picture (IconWdgt). A loose claim is still a claim: over the bare page the press is mine, and
  # so it is over my own ancestors (a label in its panel, a row's text in its row). It gives way
  # only to a widget that is not my ancestor and takes the pointer at that point behind me: what
  # a person sees there and means to press (ActivePointerWdgt.topWdgtUnderPointer holds the rule).
  # A widget's box is its substance unless it says otherwise.
  yieldsPointerAt: (aPoint) -> false

  #: drawing

  # Selection overlay (selection-overlay-unification arc). The editor-focus selection is a per-widget
  # decoration drawn ON TOP of the selected
  # widget -- NOT a separate world/island widget -- so it rides that widget's own z-order (a click that
  # brings the window to the front can't bury it, the old bug) and is never baked into any cached buffer.
  # It is drawn AFTER my whole subtree (_fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow),
  # so a CONTAINER's frame sits on top of its children too (own-content-level would let the children hide
  # it). Both halves are overridable so every widget decides WHETHER it is selected and HOW that looks;
  # the default outlines the editor-selected widget (WorldWdgt._widgetBeingEdited, cached once per cycle;
  # never a widget a caret is in, whose accent caret already says "focus") in the selection outline
  # below. (The spreadsheet cell's ring is a separate MODEL selection drawn inline -- CellAppearance --
  # since a cell is never the editor-focus widget.) One ring is not mine to draw though I am selected:
  # when I fill a window's PAGE and that window keeps a gutter around it, the window paints my ring in
  # its gutter, outside my box, when I am a viewport's PLANE, the viewport paints it, in its
  # margin or at its own box (hostsSelectionRingOf, WorldWdgt.editorSelectionRingHost), and when I am
  # a kept mark on a panel -- a page, the desktop, a folder's panel, a viewport's plane -- that panel
  # paints it outside my box, right after me among its children (MarkWdgt.hostOfMySelectionRing,
  # PanelWdgt._paintRingOfHostedMark); I draw none (_paintEditorSelectionOverlayIfSelected).
  _showsSelectionOverlay: ->
    world?.isEditorSelected @
  # THE SELECTION OUTLINE, mine: the editor-focus ring (Highlight.paintSelectionRing, the scope every painter
  # of it opens) lying wholly inside my box, its corners the ones I show (cornerRadiiFollowingMyOutline: my
  # own rounded outline and my ancestors' rounded clips), so it follows a rounded body instead of squaring it
  # off, with its stroke half on only when my body draws a 1 px border along its outline (my appearance's
  # outlineIsStroked: a bordered box, a bordered rectangle, a magnet) -- over a borderless rounded body the
  # stroke would cover pixels my corners leave to whatever is behind me. It is clipped to the damaged part of
  # my box (al, at, w, h: device pixels), so a partially-scrolled widget is not outlined past its clip; its
  # geometry is my whole box, never the damage box, laid out the way an appearance body lays out its
  # widget's pixels (Appearance._paintInLocalScope), in my plane: in the buffer of the transform island I
  # sit in, it warps with me.
  _drawSelectionOverlay: (aContext, al, at, w, h) ->
    box = @boundingBox()
    Highlight.paintSelectionRing aContext, al, at, w, h, box, (@cornerRadiiFollowingMyOutline box),
      (@appearance?.outlineIsStroked?() is true)

  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
    @appearance?.paintIntoAreaOrBlitFromBackBuffer aContext, clippingRectangle, appliedShadow

  # painting strokes is a little delicate because they need to
  # be painted INSIDE the widget (otherwise a) adjacent widgets, of widgets
  # within a layout would make a mess and b) clipping widget would
  # present a problem).
  # Also, Panels are tricky
  # because they need to paint the strokes after they paint their
  # content (because the content could paint everywhere inside the
  # Panel).
  # If you are thinking that you could paint the stroke before
  # the contents, by just
  # painting the contents of the Panel slightly clipped "inside" the
  # border of the Panel, that could potentially work with enough
  # changes, but it would only be easy to do with rectangular Panels,
  # since clipping "on the inside" of a border of arbitrary shape is
  # not trivial, maybe you'd have to examine how the lines cross at
  # different angles to paint "inside" of the lines, looks very messy.
  # Much easier to just paint the stroke after the content.
  paintStroke: (aContext, clippingRectangle) ->
    if @appearance?
      if @appearance.paintStroke?
        @appearance.paintStroke aContext, clippingRectangle

  # The rules I paint between my children: the 1 px gaps between the panes I place 1 px apart, as
  # integer rectangles in my LOCAL logical coordinates (relative to my own top-left). My appearance
  # fills each with WorldWdgt.theme.seamRule after its own fill and before my children paint
  # (Appearance._paintSeamRules), so every seam is ONE line with ONE owner at any size, and a pane
  # reused elsewhere carries no border of its own (docs/architecture/visual-design-system.md §4.1). None by
  # default; a container that places its panes 1 px apart answers the gaps from the same geometry its
  # layout places them with.
  _seamRects: ->
    []

  #: menus

  addShapeSpecificMenuItems: (menu) ->
    if @appearance?.addShapeSpecificMenuItems?
      return @appearance.addShapeSpecificMenuItems menu
    return menu



  #: printing

  # Widget string representation: e.g. 'a Widget' or 'a Widget#2' — my DEBUG name, the one I show
  # as a VALUE (the inspector's fields, error messages) and the seed of my scatter spot in a panel
  # (PanelWdgt._addInPseudoRandomPositionNoSettle hashes it). A row that NAMES me reads my rowName
  # instead. While the test harness plays, the instance number is hidden, so none of these depends
  # on how many widgets of my class were built before me, the framework's own constructions included.
  toString: ->
    if aTestIsPlaying()
      name = @widgetClassString()
    else
      name = @uniqueIDString()
    # "an" before a vowel-initial name, else "a" (e.g. "an Image", "a Rectangle")
    firstPart = if name[0]?.toLowerCase() in ["a", "e", "i", "o", "u"] then "an " else "a "
    firstPart + name

  #: lifecycle

  # A program's close of a widget: it leaves the screen and rests in the bin, as a window's close button sends it
  # there (the end-of-cycle sort files it on the shelf where something still reaches it). A window whose close may
  # ask whether to save it is closed by closeWindow, which answers that question for the program.
  # scripting API
  close: ->
    # SELF-SETTLE (single-mutation tier). _closeNoSettle re-homes me to the bin through the NON-settling
    # core _addLostWidgetNoSettle (-> _addInPseudoRandomPositionNoSettle -> _addNoSettle) and recurses
    # @parent._closeNoSettle(), so it reaches no public setter. Anchored on @ (the canonical wrap): I'm
    # attached at entry so the orphan guard passes, then the global flush re-lays-out my parent.
    @_settleLayoutsAfter => @_closeNoSettle()

  # A PERSON'S CLOSE OF ME: the widget menu's Delete (Close, on a window), an inspector's Remove of a child
  # (ObjectListWdgt.removeChosenChild), and a window's bar's close button where it ends in a close (FrameWdgt's
  # closeButtonInBarPressed and closeFromFrameBar, closeFromContainerFrame below and its overriders, the Makers' and
  # the folders' _closeFromFrameBarWhenSaveOrAsk). What leaves is what a close of me closes (windowClosedInMyPlace: my
  # window, where I am its content, else I), and where it stands on a surface that keeps what a person does to it
  # (PanelWdgt.surfaceKeepingStepsOf: a page being edited, a plain panel, the desktop), that surface removes it
  # (PanelWdgt._removeAsAStepNoSettle): its removal is a step there, which an undo takes back, the widget put back as it
  # stood, and the surface is the focus. Anywhere else -- in a document's flow or a folder, which keep no steps, or a
  # window standing on the desktop -- it is closed as a program closes it (close): nothing takes that back but the
  # bin, and the focus stays where it was.
  closeAsAStep: ->
    @_settleLayoutsAfter => @_closeAsAStepNoSettle()

  _closeAsAStepNoSettle: ->
    leaving = @windowClosedInMyPlace() ? @
    surface = PanelWdgt.surfaceKeepingStepsOf leaving
    if surface? then surface._removeAsAStepNoSettle leaving else @_closeNoSettle()
    return

  # restingContainer: which storage container the closed figure comes to rest
  # in -- undefined = the bin (the generic close verdict; the end-of-cycle storage
  # sort re-files anything reachable to the shelf that same cycle). The
  # save-close path passes the shelf directly: the reference demonstrably
  # exists, so filing there just skips the bin hop the sort would fix up.
  _closeNoSettle: (restingContainer) ->

    # closing a frame's content closes the FRAME (windowClosedInMyPlace says which, and why); a
    # nested frame closes alone, and its host stays, reverting to an empty frame
    frame = @windowClosedInMyPlace()
    if frame?
      # private chain: the core, not public close() -- we are already inside close()'s settle batch.
      frame._closeNoSettle restingContainer
      return

    world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren.delete @
    restingContainer ?= world.binWdgt
    if restingContainer?
      # §7.5 Bug B (model a) + latent 2 (Option B): re-home the whole FIGURE, not just me -- if I am the
      # sole content of an island (sugar OR explicit), the island IS my transform, so sending only me to
      # the bin would strand the empty island and drop my transform. Only the re-homing TARGET
      # changes; my own close bookkeeping above still runs on me. Off any island this is me (byte-identical).
      figure = @_enclosingIslandFigure()
      # Pointer hygiene, the death funnel's twin (_destroyNoSettle tells the hand the same way): a
      # stroke in progress may have booked what is being put away — what its drag picks up, the widget
      # its click or hold is about, the non-float drag target — or be carrying it, and a booking left
      # naming it lifts it back out of storage at the next pressed move. Told the figure that leaves,
      # before it leaves its parent, so the hand can still see that it is the payload it carries.
      world.hand.noteWidgetClosed figure
      restingContainer._addRestingWidgetNoSettle figure
      world.noteStorageMembershipMayHaveChanged()
    else
      world.inform "There is no\nbin to go in!"

  # ⚠ A DIRECT-CALL protocol, never a button action: the container window passes ITSELF
  # (FrameWdgt.close -> @contents?.closeFromContainerFrame @), and the parameter is read. Wiring
  # this name into a ButtonWdgt would hand it the BUTTON in slot 1 (trigger passes itself) and
  # silently close the button. A chrome button that means "dismiss" dispatches a zero-parameter
  # verb of its own (ErrorsLogViewerWdgt.hideLog is the worked example).
  closeFromContainerFrame: (containerWindow) ->
    containerWindow.closeAsAStep()

  # "Move to trash" (reference-widgets plan §4.3, ratified sever-and-close): close, but FIRST cut
  # every liveness edge aimed at my figure — shortcuts pointing at me die, wires into me are
  # revoked — so the close's bin filing STICKS: nothing reachable is left to make the end-of-cycle
  # drain re-file me to the shelf. Where no such edge exists this is exactly close-to-bin, which is
  # why the menu only offers it when _wouldTrashSeverAnything says it differs.
  moveToTrash: ->
    # SELF-SETTLE (single-mutation tier): sever + close share the one settle batch.
    @_settleLayoutsAfter => @_moveToTrashNoSettle()

  _moveToTrashNoSettle: ->
    # trashing a frame's content trashes the FRAME — the same one-step redirect _closeNoSettle
    # makes, to the same frame, with the same exemption: a nested frame is trashed alone
    # (windowClosedInMyPlace)
    frame = @windowClosedInMyPlace()
    if frame?
      # private chain: the core, not public moveToTrash() -- we are already inside its settle batch.
      frame._moveToTrashNoSettle()
      return
    world._severLivenessEdgesIntoWdgtNoSettle @_enclosingIslandFigure()
    @_closeNoSettle()

  # Does "Move to trash" differ from plain close/delete for me right now? — i.e. is there an
  # inbound liveness edge the sever would cut. Asked by the context-menu builder so the trash row
  # only appears when it MEANS something (a row on every menu is rent nothing measures); the walk
  # is O(everything widget-bearing) but menu-opening is a user gesture, like the close sites' ask.
  # Redirects like _closeNoSettle/_moveToTrashNoSettle so the question is asked about the same
  # figure the trash would file.
  _wouldTrashSeverAnything: ->
    frame = @windowClosedInMyPlace()
    if frame?
      # private chain: the same one-step content-to-frame redirect as _moveToTrashNoSettle, to the
      # same frame (windowClosedInMyPlace), nested frames exempt for the same reason.
      return frame._wouldTrashSeverAnything()
    # public-call-sanctioned: anyReferenceOrWireIntoWdgt is a pure read (a tree walk that
    # mutates nothing and settles nothing), the same ask the close sites make.
    world.anyReferenceOrWireIntoWdgt @_enclosingIslandFigure()

  # THE WAY BACK OUT OF STORAGE, by a program: I come back from the bin or the shelf onto the desktop, my
  # top-left `at` the place the program states, and that place is kept: a record belongs to one attachment,
  # so I come back holding none, and the cycle's seed records me where I was put. Close's twin, with
  # close's redirect: closing a window's content closes its window (windowClosedInMyPlace), so restoring that
  # content restores the window, and the window is answered. What comes back is the figure that rests, a turned
  # widget in the island that turns it, its top-left `at`; what is answered is the widget a program holds, me (as
  # binContents lists me), never the island. A widget resting in neither, or a place not stated, is a program's
  # mistake: an Error, before anything moves. A person's ways back are a shortcut's
  # press (ShortcutWdgt.bringUpReferencedWidget, which brings its referent beside it from wherever it is)
  # and a drag out of the bin's window.
  # scripting API
  restoreFromStorage: (opts = {}) ->
    frame = @windowClosedInMyPlace()
    return frame.restoreFromStorage opts  if frame?
    unless world.binWdgt.holds(@) or world.shelfWdgt.holds(@)
      throw new Error "restoreFromStorage: this #{@colloquialName()} rests neither in the bin nor on the shelf"
    unless opts.at instanceof Point
      throw new Error "restoreFromStorage: say where it comes back, at: a Point"
    figure = @_enclosingIslandFigure()
    world.add figure
    figure.moveTo opts.at
    @

  # THE WINDOW A CLOSE OF ME CLOSES IN MY PLACE, or undefined. Closing a frame's content closes the
  # FRAME: the chrome is there to manipulate what it holds, so the two leave together -- and so does
  # any other part of it that is no frame (its strip, its resizer). The frame is the one I really live
  # in, seen through any transform island I am the sole content of (_parentThroughIslands), so a tilted
  # or scaled content closes its window exactly as an upright one does. A nested FRAME is not that kind
  # of content -- it is its own thing, with its own chrome and its own identity -- so it closes ALONE
  # (undefined) and its host stays. ONE step: the frame answered is a frame, which answers undefined
  # itself. The one statement of that redirect, asked by every close path -- a close (_closeNoSettle), a
  # trash (_moveToTrashNoSettle), whether a trash differs from a close (_wouldTrashSeverAnything) -- by
  # the way back out of storage (restoreFromStorage), and by an inspector's Children list, which offers its Remove, the widget menu's Delete, only on a child
  # this redirect leaves as itself (ObjectListWdgt.verbApplies): on a window's part, the menu's Delete
  # closes the window itself, the subject whose children that list shows.
  windowClosedInMyPlace: ->
    frame = @_parentThroughIslands()
    frame  if !@isFrame?() and frame?.isFrame?()

  #: edit mode

  # The window title-bar edit toggle announces its press to the window's
  # contents (FrameWdgt.editButtonInBarPressed -> @contents.editButtonPressedFromFrameBar?()).
  # The button is only shown when providesAmenitiesForEditing is set -- by PanelWdgt
  # on contents, and by the framed citizens (the Makers' documents, MakerDocumentWdgt, §5.B)
  # on the frame itself -- so this shared press body lives here on the base.
  editButtonPressedFromFrameBar: ->
    if @isInEditMode()
      @disableDragsDropsAndEditing()
    else
      @enableDragsDropsAndEditing()

  # Is my editing switched on -- the edit toggle on, so things can be dragged in and out of me and
  # edited in place? My own dragsDropsAndEditingEnabled. A window answers for its content, which
  # holds the mode (FrameWdgt.isInEditMode), so a reader that may be handed a window asks this and
  # never reads the field.
  # scripting API
  isInEditMode: ->
    @dragsDropsAndEditingEnabled

  # Do I stand in my window's ROOM -- does the container I live in, seen through any island a
  # rotation wrapped me in (_parentThroughIslands), keep room round me (FrameWdgt.pageGutterAround,
  # asked through ?(): a container that does not answer keeps none)? A Maker's content asks it for
  # what it shows of its own edge there, in either mode: a sheet draws no outline in its room
  # (SheetAppearance), a stretchable page's edges follow the mode
  # (StretchablePanelWdgt._insetEdgeRects), a drawing's paper drops its border while its pane
  # scrolls it both ways (DrawingViewportWdgt.crossesItsDrawingsBorder). PUBLIC: a page's panel and
  # a sheet's appearance ask it of the content they paint for. Read live and never kept, so it
  # follows the theme and every re-parenting.
  standsInWindowPageGutter: ->
    ((@_parentThroughIslands()?.pageGutterAround? @) ? 0) > 0

  # Does my window SHOW MY EXTENT -- does it keep room round me and is it in edit mode
  # (FrameWdgt.showsContentExtentOf, asked through ?() of my container seen through my islands)?
  # Then a Maker's content paints itself in the theme's content-editing tone in place of its own
  # fill (ViewportWdgt._paneFill, StretchablePanelWdgt._surfaceFill, SheetAppearance), so the room
  # round it shows where it ends. PUBLIC: a page's panel and a sheet's appearance ask it of the
  # content they paint for. Read at paint and never kept.
  showsExtentInWindow: ->
    !!(@_parentThroughIslands()?.showsContentExtentOf? @)

  # Do I sit in content in VIEW mode -- content whose editing is off, which refuses editing whatever
  # asks: the editing tools (WorldWdgt.editableEditorFocus), a text's own menu, which then offers
  # none of its editing rows (StringWdgt._addTextMenuEntries), a text's typing, which it then takes
  # only as an input its author declares (StringWdgt.isTextEntryField), a sheet's entries and a
  # drawing's paint? View mode is INHERITED DOWNWARD, bounded by windows:
  #   - a WINDOW that offers its own edit toggle (FrameWdgt.offersEditToggle) answers alone for its
  #     content, by its mode: what stands around that window does not reach in, so an edit-mode
  #     Maker nested in a view-mode document stays editable;
  #   - any other ancestor that holds an edit mode (answers providesAmenitiesForEditing true) and is
  #     in view mode makes everything in it view-only, whatever a holder nearer me says -- a canvas
  #     or a viewport is a holder by class, with its own flag on, and must not mask the content's mode.
  # The walk starts at my PARENT, so a widget that holds a mode of its own is asked about the content
  # it stands in. A window with its own toggle STOPS the walk only when the walk came up through the
  # window's CONTENTS; coming up through its chrome (its bar, its title, its docked bands) the walk
  # passes on, so chrome answers to the content around the window -- and to the window's own view
  # mode as well, where the window itself holds a mode (a Docs Maker is one).
  # An ancestor answering providesAmenitiesForEditing false (a sheet's cell panel, a command panel)
  # holds no mode and is passed over. A spreadsheet holds one (its own, which its window's pencil
  # switches), so what stands in a sheet in view mode sits in view-mode content, as does what stands
  # in an edit-mode sheet nested bare in a view-mode document. My ROOT is never asked: the root (on
  # screen, the world) holds no mode for what stands on it, so a text on the desktop is never in view
  # mode. A mode held FIXED (alwaysInEditMode: a folder window, the bin, the links to them) is always
  # edit mode: such a widget answers false itself, and a window holding one -- itself (a folder window)
  # or in its content (the bin's window) -- answers edit mode for its content, bounding the walk that
  # came through its content exactly as a window with its own toggle does. Chrome is no part of that:
  # a nested folder window's title and a link's caption follow the content around them. PUBLIC query
  # of me about myself.
  #   The selection ring (WorldWdgt._widgetBeingEdited) asks this first, so it never frames view-mode
  # content; its own walk then asks who paints the ring, and STOPS at an ancestor answering false
  # instead, because such a container draws its own selection.
  sitsInViewModeContent: ->
    return false if @alwaysInEditMode
    cameThrough = @
    holder = @parent
    while holder?.parent?
      if holder.contents is cameThrough
        return false if holder.alwaysInEditMode or cameThrough.alwaysInEditMode
        return not holder.isInEditMode() if holder.offersEditToggle?()
      return true if holder.providesAmenitiesForEditing is true and not holder.isInEditMode()
      cameThrough = holder
      holder = holder.parent
    false

  #: menus

  # The shared "Enable editing" / "Disable editing" lock menu entry appended by the content-locking
  # containers (StretchableWidgetContainerWdgt, StretchablePanelWdgt,
  # VerticalStackViewportWdgt, DrawingViewportWdgt). The children list varies by
  # container (the viewports source it from @contents), so it is passed in.
  _addEditingLockMenuEntries: (menu, childrenInLayout) ->
    if childrenInLayout? and childrenInLayout.length > 0
      menu.addLine()
      if !@dragsDropsAndEditingEnabled
        menu.addMenuItem "Enable editing", @, "enableDragsDropsAndEditing", toolTip: "lets you drag content in and out"
      else
        menu.addMenuItem "Disable editing", @, "disableDragsDropsAndEditing", toolTip: "prevents dragging content in and out"
    menu.removeConsecutiveLines()

  #: lifecycle
  # this is different from a widget being closed/deleted
  # when a widget is destroyed, it's removed from the stepping
  # list and marked as destroyed.
  # NOTE that the tree under this widget is kept intact,
  # so this widget could be duplicated and revived
  destroy: ->
    # SELF-SETTLE (single-mutation tier, the canonical wrap). _settleLayoutsAfter checks orphan at
    # the START (I'm still attached) then flushes globally, so my parent settles even though _destroyNoSettle
    # orphans me.
    # The two hooks that rebuild during destroy -- a window losing its @contents
    # (FrameWdgt._reactToChildRemoved -> _resetToDefaultContents) and a stretchable container losing its page
    # (StretchableWidgetContainerWdgt._reactToChildRemoved) -- are safe inside this _inLayoutMutation:
    # _resetToDefaultContents rebuilds through the non-settling @_buildAndConnectChildrenNoSettle (not the
    # public self-settler), and the chrome it constructs adds to ORPHANS, which are exempt from the
    # flush-throw (see _settleLayoutsAfter's orphan guard); the container builds its fresh page with
    # no settle of its own (cores, and resetRatio, which settles nothing). So nothing re-enters a
    # settle mid-destroy.
    @_settleLayoutsAfter => @_destroyNoSettle()

  _destroyNoSettle: ->

    @unregisterThisInstance()
    world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren.delete @
    # node-death, both halves (spec §2 + graph-edges plan §4.3). First SEVER the wires still
    # aiming at me: they live on each living producer's own @wires list, which the engine's
    # reverse index — still populated at this point — can find; left in place, the next
    # declaration of the producer's list (a wire made or cut on it) would re-declare an edge
    # onto my corpse and the drain would deliver into it (the dead-target-wire spike). Then
    # drop my own edges from the shared index — a dead node left in @edgesFrom/@edgesTo is a
    # leak AND a ghost recompute. Both are cheap no-ops for a widget that was never a node.
    world.dataflow?.severWiresIntoDyingNode @
    world.dataflow?.removeAllEdgesOf @
    # my own wires die with me: anything only I was driving may just have become lost
    # (storage liveness follows wires — graph-edges plan §4.3), so mark the membership
    # chokepoint. O(1) and drain-suppressed, so it is safe inside bulk destroy storms.
    world.noteStorageMembershipMayHaveChanged() if @wires?

    @destroyed = true
    # FREEFLOATING-skip is centralized in _invalidateLayout(triggeringChild): passing @ lets the
    # parent skip when I'm freefloating (removing a freefloating child can't change the parent's
    # layout). Containers that MANAGE a freefloating child (e.g. LabelButton/MenuItem centring their
    # label) self-settle on the change itself (sizeToTextAndDisableFitting / setLabel), not here.
    @parent?._invalidateLayout(@)
    @__breakMoveResizeCaches()
    WorldWdgt.noteStructureChange()

    world.steppingWdgts.delete @

    # if there is anything being edited inside
    # what we are destroying, then also
    # stop editing -- through the NON-settling core, since _destroyNoSettle is a pure core that may run
    # under a layout flush (e.g. resetWorld / fullDestroyChildren): the public stopEditing tears the
    # caret down via fullDestroy (a self-settler) which would re-enter the flush and throw.
    if world.caret?
      if @isAncestorOf world.caret.target
        world._stopEditingNoSettle()

    # Editor-focus hygiene (Frame-model plan §5.D D2b): if the widget the editor
    # chrome acts on (the focus register) is in the dying subtree, clear it -- a
    # dangling register let a text button silently format a detached widget
    # (a data structure referencing a dead widget). Ancestor-or-self, mirroring
    # the caret check above, so a single-widget destroy (which orphans its
    # children rather than destroying them) still covers a focused descendant.
    focusWdgt = world.editorFocusWdgt
    if focusWdgt? and (focusWdgt == @ or @isAncestorOf focusWdgt)
      world._setEditorFocusNoSettle undefined

    # Pointer hygiene, the same kind of register: the hand books the widgets a stroke in progress
    # goes on acting on (what a drag picks up, the widget its click or hold is about, the non-float
    # drag target) and carries a float drag's payload. A booking left naming me, or a widget inside
    # me, is acted on later in the stroke — the next pressed move lifts my corpse onto the hand and
    # the release drops it back into the tree. Told here, before I leave my parent, so the hand can
    # still see that I am the payload it carries.
    world.hand.noteWidgetDestroyed @

    # remove callback when user clicks outside
    # me or any of my children
    # public-call-sanctioned: onClickOutsideMeOrAnyOfMyChildren is pure REGISTRY bookkeeping (one
    # add/delete on world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren) — it settles nothing and
    # touches no geometry, so calling it from a NoSettle core is settle-neutral. Deregistering here
    # is the point: a destroyed widget must not stay in that set.
    @onClickOutsideMeOrAnyOfMyChildren undefined

    if @parent?
      previousParent = @parent
      @_fullChangedIncludingShadowOwner()

      previousParent.removeChild @
      if previousParent._reactToChildRemoved?
        previousParent._reactToChildRemoved @

    # in case I'm a destroy at the end of a fullDestroy,
    # the children array is already empty
    if @children.length != 0
      @children = []

    # THE REFERENCE HALF of node-death (reference-widgets plan §4.3): no reference edge
    # outlives its referent, the twin of the wire invariant above — a shortcut left pointing
    # at my corpse is a dead opener whose click can only apologise. The tracker enumerates
    # every holder wherever it lives (orphans and storage residents included), so this is
    # total where the classifier's walk is deliberately not. O(tracker) per death, the tracker
    # is small, so bulk destroy storms stay cheap.
    #   ⚠ IT GOES LAST, and that placement is what makes it TERMINATE. Severing is not an edge
    # rewrite: a shortcut's whole meaning IS the edge, so it answers by destroying its own
    # SUBTREE — and a holder is free to CONTAIN its referent (drop a widget onto its own
    # shortcut icon, or reparent it in there with "Attach"), which points that cascade back
    # down at me. The recursion therefore walks inbound-REFERENCE edges and CONTAINMENT edges
    # together, and their union holds a two-cycle exactly there; reference edges alone are a
    # DAG (a referent is ctor-fixed, so every edge points at an OLDER widget) and the
    # destroyed-holder guard below only covers diamonds among holders, so neither closes it.
    # From here I am already marked destroyed, already detached from my parent and already
    # emptied of children: the containment edge into me is gone before the first sever fires,
    # so the cycle cannot close and every holder still dies.
    if world.widgetsReferencingOtherWidgets.size > 0
      for eachHolder in Array.from world.widgetsReferencingOtherWidgets
        continue if eachHolder.destroyed or eachHolder.referencedWidget != @
        eachHolder._severReferenceEdgeToNoSettle @

    return undefined

  # destroys the whole tree
  # from the bottom (leaf widgets, drawn on top
  # of everything) to the top
  # A program's "remove what I made, all of it", and the dev menu's "Destroy": I and everything inside me
  # are destroyed, so nothing is left orphaned (destroy alone orphans what I hold). What goes is my FIGURE: where
  # an island turns me, the island goes with me (_enclosingIslandFigure, the unit close and every re-home move),
  # since an island left turning nothing would stand on where I stood, empty and unseen. Answers nothing.
  # thin-wrap-exempt: destroys my figure, the island turning me or me, through the core each widget recurses on
  # scripting API
  fullDestroy: ->
    # SELF-SETTLE (single-mutation tier). _fullDestroyNoSettle is a PURE core (recurses cores). Anchored on @:
    # attached at entry so the orphan guard passes, then the global flush re-fits.
    @_settleLayoutsAfter => @_enclosingIslandFigure()._fullDestroyNoSettle()

  _fullDestroyNoSettle: ->
    @_beingEmptied = true
    WorldWdgt.noteStructureChange()
    # we can't use a normal iterator because
    # we are iterating over an array that changes
    # its length as we are deleting its contents
    # while we are iterating on it.
    # core-to-core recursion (no public fullDestroy/destroy): a PURE core. The public fullDestroy
    # wrapper supplies the single settle, so _fullDestroyNoSettle is safe to call directly from another
    # private chain even under _inLayoutMutation (where the public destroy() would throw).
    until @children.length == 0
      @children[0]._fullDestroyNoSettle()
    @_destroyNoSettle()
    return undefined

  closeChildren: ->
    WorldWdgt.noteStructureChange()
    # we can't use a normal iterator because
    # we are iterating over an array that changes
    # its length as we are deleting its contents
    # while we are iterating on it.
    # bulk teardown through the non-settling core (see fullDestroyChildren): looping the public
    # self-settling close() would re-home + flush once PER child, and under the single-mutation tier
    # each immediate settle re-fits a half-emptied container. The caller settles once afterwards.
    until @children.length == 0
      @children[0]._closeNoSettle()
    return undefined

  fullDestroyChildren: ->
    if @children.length == 0
      return

    WorldWdgt.noteStructureChange()
    # we can't use a normal iterator because
    # we are iterating over an array that changes
    # its length as we are deleting its contents
    # while we are iterating on it.
    # Bulk teardown through the non-settling core, NOT the public self-settling fullDestroy(): looping
    # the public method would self-settle once PER child (O(children) flushes), and -- with fullDestroy
    # on the single-mutation tier -- each immediate settle re-fits a half-emptied container. Callers
    # (the world teardown / a viewport replacing its contents) are reset/rebuild
    # contexts that settle once afterwards (or redraw an empty container), so no per-child flush is
    # wanted. I am marked as being emptied for the length of the loop (isBeingEmptied), and given back the
    # mark I held after it.
    wasBeingEmptied = @_beingEmptied
    @_beingEmptied = true
    try
      until @children.length == 0
        @children[0]._fullDestroyNoSettle()
    finally
      @_beingEmptied = wasBeingEmptied
    return undefined

  # AM I BEING EMPTIED (_beingEmptied), OR GONE (destroyed)? The one question a holder asks before it builds a
  # fresh part in place of one that left it, alive or destroyed -- asked of the widget the part LEFT: the holder
  # itself for a child of its own (FrameWdgt its content, StretchableWidgetContainerWdgt its page,
  # the inspector, its row and its browser their parts), the pane's plane for a
  # Drawings Maker's page (DrawingWdgt._reactToChildRemovedInViewport). Yes, and it builds nothing: a part built
  # inside a destroy-until-empty loop is destroyed in turn, and the next one with it, so the loop never ends, and
  # one built into a destroyed widget would be pinned forever by the instances registry. A teardown enters every
  # holder before it destroys what that holder holds, so the widget a part left answers for every teardown above
  # it too: a part destroyed ALONE finds it unmarked (widget-authoring-guidelines.md, "A holder that keeps a part").
  isBeingEmptied: ->
    @_beingEmptied or @destroyed

  #: layout

  # Free-floating = NO SPEC OWNS MY PLACEMENT: no layoutSpec at all, or a follower spec
  # (StretchLayoutSpec — proportional placement MEMORY whose ownsPlacement() is false).
  # Both mean the layouting system leaves me alone between my holder's own re-lays: I am
  # user-movable/resizable, my mutations don't climb into my parent's layout, handles
  # show. See the LayoutSpec family contract.
  isFreeFloating: ->
    !@layoutSpec? or !@layoutSpec.ownsPlacement()

  # WHY A PROGRAM CANNOT PLACE OR SIZE ME, in words for a bubble, or undefined where it can: while a spec owns my
  # placement (isFreeFloating) my holder places and sizes me, so a geometry setter's core does nothing (each of the
  # five refuses there, keeping no wish: _setLayoutSpec) and the call would be a promise no one keeps. Asked by the
  # five public geometry setters (moveTo, setExtent, setBounds, setWidth, setHeight), each refusing aloud where it
  # would do nothing. A query.
  _whyAProgramCannotPlaceMe: ->
    "What holds this\nplaces and sizes it"  unless @isFreeFloating()

  _setLayoutSpec: (newLayoutSpec) ->
    if @layoutSpec == newLayoutSpec
      return

    @layoutSpec = newLayoutSpec

    # A pending geometry WISH (@desiredExtent / @desiredPosition) is a free-floating-only value:
    # the five deferred setters that record one (_setExtentNoSettle, _setBoundsNoSettle,
    # _moveToNoSettle, _setWidthNoSettle, _setHeightNoSettle) all refuse the moment a spec owns
    # my placement. So a spec that OWNS my placement voids any wish I am still carrying from my
    # free-floating life -- my holder's grant is the answer to it, and a wish left pending would
    # fire behind the holder's back at my next UN-granted _reLayout
    # (__calculateNewBoundsWhenDoingLayout consumes it there), moving me off the frame the
    # holder just gave me and arming the settle-time up-edge back onto the holder. The FOLLOWER
    # spec is exempt by the same rule: its carrier stays free-floating and keeps recording
    # wishes, which is why its consumer clears them per arrange instead
    # (StretchablePanelWdgt._positionAndResizeChildren).
    if newLayoutSpec?.ownsPlacement?()
      @desiredExtent = undefined
      @desiredPosition = undefined

    # Every handle on me shows only while I am free-floating (HandleWdgt.wouldShow asks my spec), so
    # each one re-asks now. A handle is my direct child whoever I am: it corner-attaches to the widget
    # it is added to (HandleWdgt.defaultLayoutSpecWhenAddedTo; a viewport takes it directly,
    # attachesToViewportDirectly). So my children are every handle there is to tell, and a widget
    # carrying several -- its own resizer and a halo's, or two attached -- has each follow.
    child.updateVisibility?() for child in @children


  # What the world calls for me on each frame my fps is due, while I am in world.steppingWdgts and on
  # the world or the hand (WorldWdgt._stepsMember): taken off my holder, closed into the bin or onto the
  # shelf, or a copy not yet placed, I keep my membership and wait, and step again once I am back -- so
  # a step may read my parent and my place. That set is FLAT: a widget steps because it joined it (a
  # clock, a blinker, a gesture's scroll), never because an ancestor did, and my children are not
  # visited. The no-op is what a member of the set without a step of its own runs. A step that throws
  # (an undefined one included) is caught by the loop: the world soft-resets, shows the error once in
  # the error console, and passes me by -- I stay a member -- until code changes give me another
  # chance, as a widget whose paint throws is hidden until then (WorldWdgt._stepWidget,
  # _giveBannedWidgetsAnotherChance).
  step: noOperation
  
  
  #: geometry
  left: ->
    @bounds.left()
  
  right: ->
    @bounds.right()
  
  top: ->
    @bounds.top()
  
  bottom: ->
    @bounds.bottom()
  
  center: ->
    @bounds.center()
  
  bottomCenter: ->
    @bounds.bottomCenter()
  
  bottomLeft: ->
    @bounds.bottomLeft()
  
  bottomRight: ->
    @bounds.bottomRight()
  
  boundingBox: ->
    @bounds
  
  #: geometry
  leftTight: ->
    @bounds.left() + @paddingLeft
  
  rightTight: ->
    @bounds.right() - @paddingRight
  
  topTight: ->
    @bounds.top() + @paddingTop
  
  bottomTight: ->
    @bounds.bottom() - @paddingBottom
  
  boundingBoxTight: ->
    new Rectangle @leftTight(), @topTight(), @rightTight(), @bottomTight()

  #: layout

  _resizeToWithoutSpacing: ->

  # Set my width and re-fit my height / children to it. The width->height POLICY is
  # POLYMORPHIC: shape-keepers override this WHOLE method (AnalogClockWdgt -> square,
  # RatioLockedWdgt -> ratio (the icons, the plots), GenericCompositeIconWdgt / Stretchable* -> their own
  # extent rule). The base sets the width and re-fits a size-tracking widget's children at it NOW:
  # a deferred-layout widget always, a non-deferred tracking container (a window, a stack) when
  # the width left its re-fit pending (the branch below). HOW the deferred re-fit is triggered depends on WHETHER A LAYOUT PASS IS ALREADY RUNNING:
  #  - normally (from an event handler / the public-setter flush): @_invalidateLayout() --
  #    schedule the re-fit for the current frame's recalculateLayouts (the deferred path).
  #  - WHILE recalculateLayouts is running (a CONTAINER sizing this child from inside its own
  #    _reLayout / _positionAndResizeChildren -- Phase 3b's window/stack re-fit on the cycle):
  #    _invalidateLayout would, for a non-freefloating deferred-layout child, CLIMB back and
  #    re-dirty the container in the SAME pass -> the until-loop never converges. So settle
  #    this child IN PLACE with a synchronous @_reLayout() (no invalidate, no climb), making
  #    the container's _reLayout a FIXED POINT -- the same outcome ViewportWdgt reaches via
  #    the non-notifying _apply*Base twins. (See docs/archive/deferred-layout-refit-and-add-design.md, "Phase 3b -- Slice 2".)
  # RETURNS the RESULTING height (Path B de-read-back). A container re-fit that sizes a child this way
  # (FrameWdgt / VerticalStackPanelWdgt _positionAndResizeChildren) must NOT then read the child's
  # geometry back to learn its new height -- that synchronous mutate-then-read-back is exactly what forces
  # the container re-fit to stay on the synchronous seam (it broke C1; see
  # docs/archive/softwrap-deferred-layout-conversion-plan.md §6b + docs/archive/deferred-layout-OVERVIEW.md §5). Instead it
  # HANDS the height forward: read once HERE, at the source, immediately after the synchronous mutation (so
  # byte-equal to the caller's old `child.height()`), and returned. EVERY override must likewise return its
  # resulting height (the 8 overrides are the historical break point -- keep them in sync).
  _setWidthSizeHeightAccordingly: (newWidth) ->
    @_applyWidth newWidth
    if @implementsDeferredLayout()
      # immediate mutator: APPLY the re-fit now (synchronous _reLayout), never SCHEDULE it
      # (no _invalidateLayout). See task #17 -- low-level mutators must not schedule layout.
      @_reLayout()
    else if @_reLayoutChildren? and !@layoutIsValid and !@_reLayoutMayResizeOwnWidth?()
      # A size-tracking container that pins implementsDeferredLayout false (a window, a stack): the
      # width just applied left its re-fit PENDING, so settle it now -- the same _reLayout() the
      # settle loop would run on its own turn, pulled into my container's arrange, so byte-exact.
      # Then the height handed back is the one I take at this width. Left to my own later visit, a
      # height that follows the width (a window round a ratio-keeping plot, a stack of wrapped text)
      # changes after my container has placed me, and the settle-time up-edge re-visits it
      # (sync-settle-in-arrange, docs/archive/upedge-endgame-plan.md §6 P2). EXCLUDES a widget whose
      # re-lay may re-negotiate its OWN width (a free-floating window before its first placement):
      # settled early, it diverges from its normal independent settle.
      @_reLayout()
    @height()

  # §4.1 pure measure -- the side-effect-free counterpart of _setWidthSizeHeightAccordingly above:
  # "what extent would I take at this available width?", computed WITHOUT mutating @bounds or firing the
  # re-fit seam, so a parent can MEASURE a child instead of sizing-it-then-reading-the-height-back. The
  # BASE default is for a widget whose height is INVARIANT under width (a plain box, an icon, a menu): its
  # height at any width is just its current height. Width->height-coupled widgets OVERRIDE it with their
  # real measure -- TextWdgt (wrapped-text height), VerticalStackPanelWdgt (Sigma of children's),
  # FrameWdgt (content + chrome), AnalogClockWdgt / RatioLockedWdgt (aspect). Reading
  # @height()/@width() here is allowed: those are STABLE applied geometry, NOT a mutate-then-read-back.
  preferredExtentForWidth: (availW) ->
    new Point (availW ? @width()), @height()

  # (U3-C, sizing-model unification) The no-input sibling of preferredExtentForWidth: "the
  # extent I would take given my druthers" -- PURE. For a plain widget that IS its applied
  # extent (identical to the THIS_ONE_I_HAVE_NOW sentinel's old raw width()/height() reads,
  # byte-for-byte). A widget whose own pending first placement will CHANGE its extent
  # (FrameWdgt pre-capture) overrides this with the extent that placement will produce, so a
  # container placing it mid-construction sizes to its FINAL extent in one shot instead of a
  # stale transient (the last first-placement settle re-visits died here).
  preferredExtent: ->
    @extent()

  #: geometry

  # The apply-tier twin of setBounds — same two call shapes (aRectangle | aPosition, anExtent):
  # place AND size in ONE immediate call. The move is subtree-FOLLOWING (_applyMoveTo — children
  # ride along, like every unmarked move verb): the one-shot for the ubiquitous construction
  # idiom `w._applyMoveTo p; w._applyExtent e`. CONTRAST _applyGrantedBounds below, the arrange
  # engine's box commit, whose translate deliberately does NOT carry children.
  _applyBounds: (aRectangleOrPosition, extent) ->
    aRectangle = if extent? then aRectangleOrPosition.extent extent else aRectangleOrPosition
    # deliberately NOT re-fusable into a self-call: this IS the one-shot the pairs fuse into
    @_applyMoveTo aRectangle.origin
    @_applyExtent aRectangle.extent()

  # The ARRANGE engine's box commit (the bounds-first rule: a _reLayout override applies the
  # bounds the layout pass GRANTED it before its first own-geometry read — enforced by
  # buildSystem/check-relayout-bounds-first.js). The translate deliberately does NOT carry
  # children: the widget's own arrange places them from the new box right after, and
  # float-followers ride the float-follow machinery — auto-following here would double-move them.
  _applyGrantedBounds: (newBounds) ->
    if @bounds.equals newBounds
      return

    unless @bounds.origin.equals newBounds.origin
      @bounds = @bounds.translateTo newBounds.origin
      @_assertBoundsWellFormed "_applyGrantedBounds"
      @__breakMoveResizeCaches()
      @_changed()

    @_applyExtent newBounds.extent()

  #: layout

  # a high-level geometry-change method:
  # you don't actually change the geometry right away,
  # you just ask for the desired change and wait for the
  # layouting mechanism to do its best to satisfy it
  # ===== self-settling public geometry methods (prototype, 2026-06-19) =====
  # A public geometry setter records the DESIRED change (@desired* + _invalidateLayout)
  # and then FLUSHES the layout (world.recalculateLayouts) before returning, so the
  # world's geometry is consistent between public calls -- the caller never needs a
  # "settle"/yield. (See docs/archive/deferred-layout-16-macro-breakages.md.) Re-entrancy is
  # forbidden and THROWS: a public setter must not be called from within another
  # public setter (or a layout pass), which would flush more than once per logical
  # mutation. Calling several public setters in SEQUENCE is fine -- each completes,
  # flushing once, before the next begins.
  # The same wrapper also backs the public STRUCTURAL mutator add() (a tree
  # change re-fits layouts too), so it RETURNS the thunk's value -- those need to hand
  # back the added widget (see docs/archive/deferred-layout-refit-and-add-design.md, D3).
  _settleLayoutsAfter: (coreThunk) ->
    # early world bootstrap: the `world` singleton isn't wired up yet, so there's
    # nothing to flush to -- just record the desired change; the first frame settles it.
    unless world?
      return coreThunk()
    # ALREADY inside a flush/pass?  Two cases, split by whether the receiver is part of the live world:
    #  - ORPHAN receiver -> DEFER (record the change, do NOT flush). This is the ONE remaining settle
    #    deferral, and it is framework-internal: a constructor that builds its innards (e.g. the icon
    #    buttons FrameWdgt._buildAndConnectChildren makes) runs INSIDE the enclosing mutation's settle and
    #    adds to an orphan; it must not re-enter recalculateLayouts (which would throw). It settles for real
    #    when that enclosing operation's flush completes -- or, for a widget that stays detached, on its next
    #    public call / on attach. (isOrphan() is false for the world itself and for anything on the hand, so
    #    world.add / dragged-widget mutations are NOT orphans and fall through to the throw.) See
    #    docs/archive/orphan-settledness-plan.md and docs/archive/deferred-layout-refit-and-add-design.md (D3).
    #  - ATTACHED receiver -> THROW. A public geometry setter reached on an attached widget mid flush/pass is
    #    a flow-soundness violation: internal layout (_reLayout / _reLayoutSelf / ...) must use the immediate
    #    (geometry) mutators, never the public deferred methods -- otherwise recalculateLayouts would re-enter.
    #    The static gate buildSystem/check-layering.js catches the name-recognized internal methods at BUILD
    #    time ([A] the public geometry/text setters, [G] the structural self-settling wrappers
    #    destroy/close/fullDestroy/...); this runtime backstop covers what the name-scanner CANNOT: a
    #    structural add() (its name collides with Point#add, so [G] excludes it) and any wrapper reached
    #    TRANSITIVELY or via a dynamically-typed receiver.
    if world._inLayoutMutation or world._recalculatingLayouts
      return coreThunk() if @isOrphan()
      throw new Error "Fizzygum: a public geometry setter was reached during a layout flush/pass -- internal layout code (_reLayout / _reLayoutSelf / ...) must use the immediate (geometry) mutators, not the public deferred methods (see buildSystem/check-layering.js)."
    # NOT in a flush: settle NOW -- for ATTACHED widgets (always have) AND for ORPHANS (orphan-settledness,
    # docs/archive/orphan-settledness-plan.md): a public mutation leaves the receiver's OWN subtree settled on return,
    # so there is no "is it settled here?" question for a detached/under-construction widget either.
    # recalculateLayouts lays out the orphan's queued invalidations, which are its own subtree (an orphan's
    # _invalidateLayout can't climb into the world -- it stops at parent==undefined), so when the world is already
    # settled this flushes ONLY the orphan. The orphan's intrinsic (parentless) geometry re-settles to its
    # in-context form when it is later added to the world.
    world._inLayoutMutation = true
    try
      result = coreThunk()
      world.recalculateLayouts()
      return result
    finally
      world._inLayoutMutation = false

  # The REACTIVE-CONNECTOR settle lane: like _settleLayoutsAfter, but when an enclosing settle's MUTATION WINDOW
  # is already open (world._inLayoutMutation) it JOINS it (runs the core in it) instead of throwing. A connection
  # cascade (a wired reactive circuit) legitimately reaches a self-settling connector entrypoint mid-window --
  # e.g. the C<->F converter: cText's connector opens the settle, and the calc renders + fText's connector hops
  # run inside it -- so the whole cascade settles ONCE, when the OUTERMOST connector returns.
  # Reached from INSIDE the flush walk itself (world._recalculatingLayouts -- only layout code can get here, e.g.
  # a wired AxisWdgt tick label re-titled by its _reLayout firing its connection) it KEEPS the strict lane's
  # orphan-defer + flow-violation throw: layout code must not fire settling entrypoints, cascade or not.
  # RESTRICTED to _<name>Connector callers by check-layering rule [P] -- general/internal code must keep using
  # _settleLayoutsAfter (which also throws mid-WINDOW, surfacing the violation) or a _<name>NoSettle core.
  _settleLayoutsAfterOrJoinEnclosingPass: (coreThunk) ->
    unless world?
      return coreThunk()
    if world._recalculatingLayouts
      return coreThunk() if @isOrphan()
      throw new Error "Fizzygum: a connector entrypoint was reached from inside the layout flush walk -- layout code (_reLayout / _reLayoutSelf / ...) must not fire a connection's settling entrypoint (see buildSystem/check-layering.js, rule [P])."
    if world._inLayoutMutation
      return coreThunk()          # JOIN the enclosing settle's mutation window (no nested settle, no throw)
    world._inLayoutMutation = true
    try
      result = coreThunk()
      world.recalculateLayouts()
      return result
    finally
      world._inLayoutMutation = false

  #: geometry

  # The ONE-SHOT frame setter: position AND extent in a single public mutation (ONE flush --
  # prefer this over a setExtent-then-moveTo pair, which flushes twice). Two call shapes:
  #   setBounds aRectangle            -- the Morphic/Cocoa-setFrame form
  #   setBounds aPosition, anExtent   -- origin + size as Points (the friendly form)
  # thin-wrap-exempt: a program's stated place is its place -- after the settle the setter re-records it where
  # a holder keeps records (_reRecordStatedPlace); the core stays bare, since a holder's reflow imposes geometry through it
  # REFUSES, by a thrown Refusal, a widget its holder's layout places (_whyAProgramCannotPlaceMe): the core would do nothing
  # scripting API
  setBounds: (aRectangleOrPosition, extent) ->
    Refusal.throwIfAny @_whyAProgramCannotPlaceMe()
    @_settleLayoutsAfter => @_setBoundsNoSettle aRectangleOrPosition, extent
    @_reRecordStatedPlace()

  # Non-settling bounds core (the setMaxDim/_setMaxDimNoSettle pattern): record @desiredExtent /
  # @desiredPosition + invalidate, no flush -- rides an OUTER settle. Was setBounds' inline thunk.
  _setBoundsNoSettle: (aRectangleOrPosition, extent) ->
    aRectangle = if extent? then aRectangleOrPosition.extent extent else aRectangleOrPosition
    if not @isFreeFloating()
      return
    else
      aRectangle = aRectangle.round()

      newExtent = new Point aRectangle.width(), aRectangle.height()
      unless @extent().equals newExtent
        @desiredExtent = newExtent
        @_invalidateLayout()

      newPos = aRectangle.origin
      unless @position().equals newPos
        @desiredPosition = newPos
        @_invalidateLayout()

  # Silently commit my bounds (origin + extent): translate my origin, then commit my extent via the __commitExtent
  # leaf -- NO repaint, NO self-relayout. Used for construction-time sizing and by the top-down arrange (a container
  # sizing my frame already knows my new bounds, so no repaint/relayout is owed here). The silent-commit corner of
  # the apply 2x2 (layering-naming-convention.md §2), a leaf-like bottom; its REACTING sibling is
  # _applyGrantedBounds, the arrange engine's box commit, which repaints and applies its extent polymorphically.
  _commitBounds: (newBounds) ->
    if @bounds.equals newBounds
      return

    unless @bounds.origin.equals newBounds.origin
      @bounds = @bounds.translateTo newBounds.origin
      @_assertBoundsWellFormed "_commitBounds"
      @__breakMoveResizeCaches()

    @__commitExtent newBounds.extent()
  
  
  leftCenter: ->
    @bounds.leftCenter()
  
  rightCenter: ->
    @bounds.rightCenter()
  
  topCenter: ->
    @bounds.topCenter()
  
  # same as position()
  topLeft: ->
    @bounds.origin
  
  topRight: ->
    @bounds.topRight()

  # WHERE I STAND: my top-left, in the coordinates my parent places its children in -- the point moveTo
  # takes, so a program reads back the place it stated.
  # scripting API
  position: ->
    @bounds.origin

  # MY SIZE, as a point: my width and my height -- what setExtent takes, so a program reads back the size it
  # stated.
  # scripting API
  extent: ->
    @bounds.extent()
  
  width: ->
    @bounds.width()

  # e.g. images can have a lot of spacing
  # around them, so here is a method to get
  # the width of the actual thing, ignoring all
  # the spacing that might be around
  widthWithoutSpacing: ->
    @width()
  
  height: ->
    @bounds.height()

  #: structure

  # used for example:
  # - to determine which widgets you can attach a widget to
  # - for a SliderWdgt's "set target" so you can change properties of another Widget
  # - by the HandleWdgt when you attach it to some other widget
  # Note that this method has a slightly different
  # version in ClippingWdgt (because it clips, so we need
  # to check that we don't consider overlaps with
  # widgets contained in a clipping widget that are clipped and
  # hence *actually* not overlapping).
  # The 4-clause "is THIS widget itself a plausible attach/set-target for theWidget" predicate — shared
  # verbatim by plausibleTargetAndDestinationWidgets below and by its clipping variant in
  # ClippingWdgt (the two differ only in whether they recurse into the children). A pop-up and what it
  # holds never reach it: the clipping variant prunes a transient pop-up whole, marked for closure or
  # standing.
  # Pure query, no side effects.
  # The overlap test runs in the SCREEN plane: either side can live on a mapped plane (a scrolled
  # pane's residents, an island's), where its @bounds are plane-local and a raw cross-plane
  # isIntersecting compares apples to oranges. MY side is the mapped VISIBLE box —
  # clippedThroughBounds (plane box ∩ every ancestor clip, EMPTY when I'm scrolled/clipped
  # out of view) mapped to screen — so a widget the user cannot SEE is never offered as an
  # attach/set-target candidate; theWidget's side stays its full mapped box (the subject being
  # attached may itself poke out of a pane and still probes with all of itself). Both are the
  # identity (same object) off any mapped plane, so the unmapped world pays nothing.
  _isSelfPlausibleAttachTargetFor: (theWidget) ->
    @visibleBasedOnIsVisibleProperty() and
      !@isInCollapsedSubtree() and
      !theWidget.isAncestorOf(@) and
      ((@mapRectToScreen @clippedThroughBounds()).isIntersecting theWidget.screenBounds())

  plausibleTargetAndDestinationWidgets: (theWidget) ->
    # find if I intersect theWidget,
    # then check my children recursively
    # exclude me if I'm a child of theWidget
    # (cause it's usually odd to attach a Widget
    # to one of its subwidgets or for it to
    # control the properties of one of its subwidgets)
    result = []
    if @_isSelfPlausibleAttachTargetFor theWidget
      result = [@]

    @children.forEach (child) ->
      result = result.concat(child.plausibleTargetAndDestinationWidgets(theWidget))

    return result


  #: visibility

  # both methods invoked in here
  # are cached
  # used in the method _fleshOutDamage
  # to skip the "destination" damage rects
  # for widgets that marked themselves
  # as damaged but at moment of destination
  # might be invisible
  surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage: ->
    if !@isVisible
      return true

    if @isOrphan()
      return true

    if !@visibleBasedOnIsVisibleProperty()
      return true

    if @isInCollapsedSubtree()
      return true

    return false


  SLOWvisibleBasedOnIsVisibleProperty: ->
    if !@isVisible
      return false
    if @parent?
      return @parent.SLOWvisibleBasedOnIsVisibleProperty()
    else
      return true

  # doesn't check orphanage
  visibleBasedOnIsVisibleProperty: ->
    if !@isVisible
      # I'm not sure updating the cache here does
      # anything but it's two lines so let's do it
      @checkVisibleBasedOnIsVisiblePropertyCache = WorldWdgt.visibilityVersion
      @cachedVisibleBasedOnIsVisibleProperty = false
      result = @cachedVisibleBasedOnIsVisibleProperty
    else # @isVisible is true
      if !@parent?
        result = true
      else
        if @checkVisibleBasedOnIsVisiblePropertyCache == WorldWdgt.visibilityVersion
          result = @cachedVisibleBasedOnIsVisibleProperty
        else
          @checkVisibleBasedOnIsVisiblePropertyCache = WorldWdgt.visibilityVersion
          @cachedVisibleBasedOnIsVisibleProperty = @parent.visibleBasedOnIsVisibleProperty()
          result = @cachedVisibleBasedOnIsVisibleProperty

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "visibleBasedOnIsVisibleProperty", result, @SLOWvisibleBasedOnIsVisibleProperty()

    return result


  #: geometry

  # doesn't take into account orphanage
  # or visibility
  SLOWfullBounds: ->
    result = @bounds
    @children.forEach (child) ->
      if child.SLOWvisibleBasedOnIsVisibleProperty() and
      !child.SLOWisInCollapsedSubtree()
        result = result.merge child.SLOWfullBounds()
    result

  SLOWfullClippedBounds: ->
    if @isOrphan() or !@SLOWvisibleBasedOnIsVisibleProperty() or @SLOWisInCollapsedSubtree()
      return Rectangle.EMPTY
    result = @SLOWclippedThroughBounds()
    @children.forEach (child) ->
      if child.SLOWvisibleBasedOnIsVisibleProperty() and !child.SLOWisInCollapsedSubtree()
        result = result.merge child.SLOWfullClippedBounds()
    result

  # Independent (de-circularized) re-derivations of the version-keyed clipThrough /
  # clippedThroughBounds, mirroring their CACHED bodies exactly. Like the cached clipThrough,
  # the recursion terminates at the two overriders -- world and the hand -- which return their
  # raw @boundingBox() via matching SLOW* overrides (WorldWdgt / ActivePointerWdgt), exactly as
  # their cached clippedThroughBounds/clipThrough overrides do. The hand's override is NOT the
  # same as the generic clip-through-world computation (the hand is painted on top of
  # everything, unclipped -- and its @boundingBox() can be inside-out/empty, which the generic
  # intersect would normalize to EMPTY), so it MUST be mirrored explicitly per overrider; a
  # base-only guard cannot reproduce it.
  SLOWclipThrough: ->
    if @isOrphan() or !@SLOWvisibleBasedOnIsVisibleProperty() or @SLOWisInCollapsedSubtree()
      return Rectangle.EMPTY
    # the clip that reaches me, asked as clipThrough below asks it, over the uncached walk
    upstream = (@SLOWfirstParentClippingAtBounds() ? world).SLOWclipThroughForDescendant @
    if @clipsAtRectangularBounds
      @boundingBox().intersect upstream
    else
      upstream

  SLOWclippedThroughBounds: ->
    if @isOrphan() or !@SLOWvisibleBasedOnIsVisibleProperty() or @SLOWisInCollapsedSubtree()
      return Rectangle.EMPTY
    @boundingBox().intersect @SLOWclipThrough()

  #: layout

  # for PanelWdgt scrolling support
  # (D4, sizing-model unification U3-A) THE ONE NAMED STATE-READ of the layout system --
  # reclassified, kept. Single consumer: ViewportWdgt's NON-content-sizing (folder /
  # toolbar) frame-fit branch. Its children there are USER-PLACED free-floating widgets:
  # their positions are genuine STATE (not derivable from any spec or measure -- §4.1 proved
  # a measure pass alone could not replace this read), and that arrange never mutates them
  # first, so this is a read of STABLE applied geometry -- NOT the mutate-then-read-back
  # impurity the pure-measure campaign retires (cf. preferredExtentForWidth's rule: reading
  # applied geometry is allowed when nothing just mutated it). Lint note: any NEW caller of
  # this method should justify itself against subWidgetsMergedPreferredBounds (below) first.
  # D2 scroll reachability (docs/archive/claimsspace-footprint-default-and-scroll-reachability-plan.md):
  # a child that answers scrollOverflowBoundsInParentPlane?() contributes that box INSTEAD of its
  # stock bounds: a transformed island its claimed ∪ ink box — its rotated overhang is §4.11 ink
  # overflow, invisible to fullBounds (= the slot box), yet must stay reachable by scrolling — and a
  # tool cell (GlassBoxBottomWdgt) its own box, where its children stand being its seating's output.
  # The SEED takes the same capability answer: a coupled island's union does not contain its
  # (pixel-less, virtual) slot box, which must not inflate the frame. Still a read of stable
  # applied geometry + a pure derived box — the D4/U3-A classification is unchanged.
  subWidgetsMergedFullBounds: ->
    result = undefined
    @children.forEach (child) ->
      # we exclude the HandleWdgts because they
      # mangle how the Panel inside ViewportWdgts
      # calculate their size when they are resized
      # (remember that the resizing handle of ViewportWdgts
      # actually end up in the Panel inside them.)
      # HIDDEN children are deliberately NOT excluded (owner ruling, 2026-07-23,
      # reverting a short-lived bin-era filter): visibility is a PAINT/INPUT
      # toggle, never a layout input -- an invisible widget keeps its seat, its
      # extent and its scroll contribution, ghost-like. To take a widget out of
      # a layout, take it out of the tree. (Making the fit visibility-dependent
      # would also hand the auto-hiding scrollbars a feedback loop: hiding a
      # bar changing the fit that decides whether the bar shows.)
      if !child.isLayoutInert?()
        contribution = child.scrollOverflowBoundsInParentPlane?()
        if !contribution?
          # if a widget implements deferred layout, then
          # really we can't consider the sizes and positions
          # of its children, so stick to the parent bounds
          # only
          contribution = if child.implementsDeferredLayout() then child.bounds else child.fullBounds()
        result = if result? then result.merge contribution else contribution
    result

  # §4.1 Stage C (proper-layouts): the side-effect-free counterpart of subWidgetsMergedFullBounds above --
  # the merged bounds of my children with each child's SIZE taken from its pure preferredExtentForWidth
  # measure (min-extent-clamped, as __commitExtent applies on commit) instead of its just-mutated applied
  # extent, at the child's current position. A viewport consumes this to size its content frame WITHOUT
  # first resizing my children and reading the result back -- the mutate-then-read-back the re-fit seam exists
  # for (assessment §2.4). KEEPS the historical child[0] seed (contributes even if inert) that
  # subWidgetsMergedFullBounds dropped in its 2026-07-22 rewrite -- re-aligning this one would shift real
  # content-sizing measurements, so the divergence is deliberate; visibility-blind like it (and fullBounds).
  # Byte-identical to the applied fit at the fixed point, where measured extent
  # == applied extent (Stage-C probe: 0/1429 converged mismatches). childMeasureWidth = the width to measure
  # each child at (the caller subtracts its own padding). VerticalStackPanelWdgt overrides this to also
  # derive child POSITIONS from measures (its children's positions are layout-derived, not stable state).
  subWidgetsMergedPreferredBounds: (childMeasureWidth) ->
    result = undefined
    if @children.length
      result = @children[0].bounds
      @children.forEach (child) ->
        if !child.isLayoutInert?()
          measured = child.preferredExtentForWidth?(childMeasureWidth)
          ext = if measured? then measured else child.extent()
          minE = child.getMinimumExtent?()
          w = if minE? then Math.max(ext.x, minE.x) else ext.x
          h = if minE? then Math.max(ext.y, minE.y) else ext.y
          result = result.merge new Rectangle child.left(), child.top(), child.left() + w, child.top() + h
    result

  #: geometry

  # does not take into account orphanage or visibility
  fullBounds: ->
    if @checkFullBoundsCache == WorldWdgt.geometryVersion
      if world.doubleCheckCachedMethodsResults
        @_reportIfCachedDiverges "fullBounds", @cachedFullBounds, @SLOWfullBounds(), "cached"
      return @cachedFullBounds

    result = @bounds
    @children.forEach (child) ->
      if child.visibleBasedOnIsVisibleProperty() and !child.isInCollapsedSubtree()
        result = result.merge child.fullBounds()

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "fullBounds", result, @SLOWfullBounds(), "uncached"

    @checkFullBoundsCache = WorldWdgt.geometryVersion
    @cachedFullBounds = result

  # this one does take into account orphanage and
  # visibility. The reason is that this is used to
  # find the smallest damage rectangle created by
  # a _fullChanged(), which means that really we
  # are interested in what's visible on screen so
  # we do take into account orphanage and
  # visibility.
  fullClippedBounds: ->
    if @isOrphan() or !@visibleBasedOnIsVisibleProperty() or @isInCollapsedSubtree()
      result = Rectangle.EMPTY
    else
      if @checkFullClippedBoundsCache == WorldWdgt.geometryVersion
        if world.doubleCheckCachedMethodsResults
          @_reportIfCachedDiverges "fullClippedBounds", @cachedFullClippedBounds, @SLOWfullClippedBounds()
        return @cachedFullClippedBounds

      # you'd be thinking this is the same as
      #   result = @fullBounds().intersect @clipThrough()
      # but it's not, because fullBounds doesn't
      # take into account orphanage and visibility

      result = @clippedThroughBounds()
      @children.forEach (child) ->
        if child.visibleBasedOnIsVisibleProperty() and !child.isInCollapsedSubtree()
          result = result.merge child.fullClippedBounds()

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "fullClippedBounds", result, @SLOWfullClippedBounds()

    @checkFullClippedBoundsCache = WorldWdgt.geometryVersion
    @cachedFullClippedBounds = result
  
  # this one does take into account orphanage and
  # visibility. The reason is that this is used to
  # find the smallest damage rectangle created by
  # a _changed(), which means that really we
  # are interested in what's visible on screen so
  # we do take into account orphanage and
  # visibility.
  clippedThroughBounds: ->

    if @checkClippedThroughBoundsCache == WorldWdgt.geometryVersion
      result = @cachedClippedThroughBounds
    else if @isOrphan() or !@visibleBasedOnIsVisibleProperty() or @isInCollapsedSubtree()
      @checkClippedThroughBoundsCache = WorldWdgt.geometryVersion
      @cachedClippedThroughBounds = Rectangle.EMPTY
      result = @cachedClippedThroughBounds
    else
      @checkClippedThroughBoundsCache = WorldWdgt.geometryVersion
      @cachedClippedThroughBounds = @boundingBox().intersect @clipThrough()
      result = @cachedClippedThroughBounds

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "clippedThroughBounds", result, @SLOWclippedThroughBounds()

    return result
  
  # this one does take into account orphanage and
  # visibility. The reason is that this is used to
  # find the "smallest damage rectangles"
  # which means that really we
  # are interested in what's visible on screen so
  # we do take into account orphanage and
  # visibility.
  clipThrough: ->
    # answer which part of me is not clipped by a Panel
    if @checkClipThroughCache == WorldWdgt.geometryVersion
      result = @cachedClipThrough
    else if @isOrphan() or !@visibleBasedOnIsVisibleProperty() or @isInCollapsedSubtree()
      @checkClipThroughCache = WorldWdgt.geometryVersion
      @cachedClipThrough = Rectangle.EMPTY
      result = @cachedClipThrough
    else
      # the clip that reaches me: my first clipping ancestor's clip-through, as that ancestor answers it
      # for the subtree I reach it through, in that subtree's plane (ClippingWdgt.clipThroughForDescendant:
      # a viewport answers it inside its plane box and through its scroll translation, a window cuts
      # it to the box it gives its content; a child shown in place gets the same object through). Sent
      # unprobed: only a ClippingWdgt clips at its rectangle, so that ancestor, or the world, is one.
      upstream = (@firstParentClippingAtBounds() ? world).clipThroughForDescendant @
      @checkClipThroughCache = WorldWdgt.geometryVersion
      @cachedClipThrough = if @clipsAtRectangularBounds then @boundingBox().intersect upstream else upstream
      result = @cachedClipThrough

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "clipThrough", result, @SLOWclipThrough()

    return result

  # Affine transforms (docs/plans/affine-transforms-plan.md §4.5): map a damage rect from
  # THIS widget's plane up to the SCREEN plane, through each ancestor
  # TransformFrameWdgt ("island") on my parent chain that currently has a
  # non-identity transform. A widget not inside any non-identity island — the
  # overwhelming common case, and ALWAYS when the feature is dormant — gets its rect
  # back UNCHANGED (same object), so the damage-rect machinery stays byte-identical.
  # The pre-image is an axis-aligned virtual-plane rect; each island maps it to an
  # integer axis-aligned AABB (§4.3), so the result is a plain Rectangle safe to feed
  # the existing merge/dedupe. The mapped inner damage is clipped in the correct
  # (screen) plane against the OUTERMOST island's own visible rect (= its footprint ∩
  # its ancestor screen clips) — clipping the pre-image plane would not commute with
  # the transform (§4.11).
  # Every screen↔plane walk here climbs the same way: through the MAPPING ancestors above me, innermost
  # first, one at a time, by _enclosingMappedPlaneRoot (the one upward iterator — called again on the
  # root it returned, it steps on). A mapping ancestor is one that answers the PLANE-MAPPING PROTOCOL —
  # `mapsPlaneOfChild(child)` for the child edge just climbed through — and maps by its own verbs
  # (`mapPointFromChildPlane`, `mapPointIntoChildPlane`, `mapDamageRectFromChildPlane`,
  # `mapClipFromChildPlane`, `mapRectExactFromChildPlane`, and, for an island,
  # `rotationDegreesOfChildPlane` / `scaleOfChildPlane`). Two kinds answer today: a non-identity
  # TransformFrameWdgt (its similitude) and a ViewportWdgt for its scrolled contents (an integer
  # translation; per child edge, so its bars stay FIXED chrome with no stored role,
  # docs/archive/paint-time-scroll-translation-plan.md §3.2). The walks never ask what class an
  # ancestor is: a third kind of plane is a class answering the protocol. An ancestor that maps
  # nothing contributes nothing, so off any mapped plane every walk still returns its input
  # UNCHANGED (same object) — the dormant guarantee the byte-exact suite stands on.
  # The damage lane: each mapping ancestor deposits (an island, when asked) and maps the rect, then
  # updates the outermost island's clip (an island replaces it, a translation carries it along); ONE
  # final intersect.
  mapRectToScreen: (aRect, depositBufferDamage = false) ->
    @_carryRectToScreenFrom @_enclosingMappedPlaneRoot(), aRect, depositBufferDamage

  # mapRectToScreen's walk, begun at `firstRoot`, the plane `aRect` is in being the one that root maps
  # (an island also begins it at itself: TransformFrameWdgt.screenRectOfBufferRect). No root: nothing
  # maps, and the rect comes back unchanged.
  _carryRectToScreenFrom: (firstRoot, aRect, depositBufferDamage) ->
    result = aRect
    outermostIslandClip = undefined
    root = firstRoot
    while root?
      result = root.mapDamageRectFromChildPlane result, depositBufferDamage
      outermostIslandClip = root.mapClipFromChildPlane outermostIslandClip
      root = root._enclosingMappedPlaneRoot()
    if outermostIslandClip?
      result = result.intersect outermostIslandClip
    result

  # A CHANGE OF MINE THE SCREEN CANNOT SEE NOW (I am hidden, collapsed or off the world, and the flush's lanes
  # skip my "destination" rect): I am still content of every island above me, so each is told that `aRect`, a
  # rect of my plane, must be rastered again, and its buffer holds me where I stand when it shows again. The
  # screen is told nothing. Off any island there is no buffer to tell, and this does nothing.
  markOnTheBuffersAboveMe: (aRect) ->
    @mapRectToScreen aRect, true
    return

  # A rect of my plane as a place on the buffer of `island`, the island above me rastering me now: carried
  # up to the island's content plane through the mapping ancestors between us -- scrolled panes only, since
  # world.paintingIntoIslandBuffer names the INNERMOST island being rastered -- then made relative to the
  # island's slot origin, the buffer's own coordinates.
  _rectOnBufferOf: (island, aRect) ->
    result = aRect
    root = @_enclosingMappedPlaneRoot()
    while root? and root isnt island
      result = root.mapDamageRectFromChildPlane result, false
      root = root._enclosingMappedPlaneRoot()
    result.translateBy island.bounds.origin.neg()

  # Affine transforms (§4.6): map a SCREEN point down into THIS widget's plane, by
  # applying the INVERSE of each mapping ancestor's map (a non-identity island's transform, a
  # scrolled viewport's translation), OUTERMOST first (the inverse of mapRectToScreen's
  # innermost-first forward chain). A widget with no mapping ancestor gets the point back
  # UNCHANGED — so hit-testing is byte-identical when dormant. Used by the hit-test predicate so a widget's
  # bounds/pixel test runs in the plane where its (virtual) geometry lives; corner
  # fall-through and per-pixel transparency then come out exact for free (§10.4).
  # The inverses apply OUTERMOST first, so the walk recurses: the screen point is first brought down
  # into the plane my innermost mapping ancestor lives in (that ancestor's own screenPointToMyPlane,
  # which recurses the same way), and only then mapped through it into my plane — no array of steps,
  # and the same order of operations a loop over a collected list would give.
  screenPointToMyPlane: (aPoint) ->
    root = @_enclosingMappedPlaneRoot()
    return aPoint if !root?
    root.mapPointIntoChildPlane root.screenPointToMyPlane aPoint

  # Affine transforms (§4.6): the exact inverse of screenPointToMyPlane — map a point in THIS
  # widget's (virtual) plane UP to the SCREEN plane, applying each mapping ancestor's FORWARD
  # map innermost → outermost. A widget with no mapping ancestor gets the point back UNCHANGED
  # (same object), so this is byte-identical when dormant. Used by the macro
  # toolkit to click an island-inner widget at the on-screen pixel its virtual point maps to:
  # once an ancestor island scales/rotates, a widget's screen position is NOT its bounds
  # position, so `.center()` alone would click the wrong pixel (and miss).
  localPointToScreen: (aPoint) ->
    result = aPoint
    root = @_enclosingMappedPlaneRoot()
    while root?
      result = root.mapPointFromChildPlane result
      root = root._enclosingMappedPlaneRoot()
    result

  # Affine transforms (§6 R2): the INNERMOST enclosing non-identity island (TransformFrameWdgt) on my
  # parent chain, or undefined. My (virtual) geometry lives in THIS island's plane — clippedThroughBounds and
  # the mapRectToScreen / screenPointToMyPlane chain are all expressed there. Dormant returns undefined
  # (no island), byte-identical. isVisuallyTransformed asks whether there is one.
  # The mapping ancestors that rotate or scale are the islands: they alone answer the linear part
  # (rotationDegreesOfChildPlane), a translation having none — so the iterator, asked for those only,
  # never asks a viewport whether it is scrolled.
  _enclosingNonIdentityIsland: ->
    @_enclosingMappedPlaneRoot true

  # The GENERAL siblings of _enclosingNonIdentityIsland above and of isVisuallyTransformed
  # (paint-time-scroll-translation plan §3.2): is any MAPPING ancestor — a non-identity island OR a
  # scroll-translation provider for the child edge crossed — between me and the screen plane? The
  # island questions serve ROTATION-specific policy (the pick-out and re-express of a turned figure,
  # a corner or an outline a turned box cannot follow); this pair is for PLANE-MAPPING policy — the
  # call sites that must re-express coordinates whenever my plane is mapped at all, however it is
  # mapped (the drop re-centre gate). Off any mapped
  # plane: false / undefined — byte-identical dormant.
  _isInsideMappedPlane: ->
    @_enclosingMappedPlaneRoot()?

  # The INNERMOST mapping ancestor — the first one, climbing from me, that maps the plane of the child
  # I climbed through (the protocol in mapRectToScreen's header) — or undefined. It is also THE upward
  # iterator of every screen↔plane walk: asked again of the root it returned, it answers the next one up.
  # For an island the root is the island itself (overlay chrome parented into it composites through
  # the transform); for a scrolled pane it is the VIEWPORT — whose add() redirects non-chrome
  # into its contents, i.e. onto the scrolled plane. With rotatingOrScalingOnly it answers only an
  # ancestor that rotates or scales (one answering rotationDegreesOfChildPlane), asking no other.
  _enclosingMappedPlaneRoot: (rotatingOrScalingOnly = false) ->
    previous = @
    ancestor = @parent
    while ancestor?
      if !rotatingOrScalingOnly or ancestor.rotationDegreesOfChildPlane?
        return ancestor if ancestor.mapsPlaneOfChild?(previous)
      previous = ancestor
      ancestor = ancestor.parent
    undefined

  # ---------------------------------------------------------------------------
  # PUBLIC GEOMETRY METHODS UNDER TRANSFORMS — the two-vocabulary law.
  # Canonical spec: docs/archive/affine-geometry-api-plan.md (§1 is the normative text).
  #
  # THE LAW: a widget's public geometry methods are split into two families distinguishable BY NAME:
  #  - LAYOUT-BOX family (width/height/extent/bounds/boundingBox/position/center/left/…): the
  #    widget's OWN-plane layout box — plane-local, untransformed, integer. Inside an island these
  #    are virtual-plane values; outside, screen values. Transforms NEVER affect them; layout /
  #    settle / arrange / content code operate on these (the load-bearing invariant, plan §4.1).
  #  - SCREEN family (every name contains "screen": screenBounds/localPointToScreen/screenPoint-
  #    ToMyPlane/…): post-transform screen-plane values, possibly FRACTIONAL. NEVER feed them to
  #    layout / moveTo.
  # No non-"screen" method ever returns transformed geometry; no "screen" method ever returns
  # plane-local geometry. (The island's clippedThroughBounds/fullClippedBounds two-faces overrides
  # are framework-internal damage/hit machinery, NOT a public screen-bounds proxy — that is exactly
  # why screenBounds() exists; plan §1.2 / §4.11.)
  # ---------------------------------------------------------------------------

  # SCREEN family. The screen-plane axis-aligned bounding box of my layout box under all ancestor
  # island transforms — an exact, possibly-FRACTIONAL Rectangle (never feed it to layout / moveTo).
  # Walk @parent innermost→outermost (same order as localPointToScreen), mapping the rect's 4
  # corners through each non-identity island's EXACT (unpadded) matrix. NO ancestor-clip
  # intersection (that is mapRectToScreen's damage-lane job) and NO padding. Identity fast path: no
  # non-identity ancestor island ⇒ return @boundingBox() (the same object — zero-alloc dormant,
  # matching boundingBox / localPointToScreen). For the ISLAND itself the walk starts at @parent, so
  # its OWN transform (which applies to its CONTENT, not its slot box) is correctly excluded.
  screenBounds: ->
    result = @boundingBox()
    root = @_enclosingMappedPlaneRoot()
    while root?
      result = root.mapRectExactFromChildPlane result
      root = root._enclosingMappedPlaneRoot()
    result

  #: transforms

  # My OWN sugar transform — getter symmetry with the 4C setters setRotationDegrees / setScaleFactor
  # (reads what they wrote). 0 / 1 for a bare widget AND for a widget that is CONTENT of an EXPLICIT
  # (non-sugar) island: the sugar getters mirror the sugar setters' scope. For the TOTAL visual
  # transform of my rendering (through explicit + nested islands) use accumulated*() below.
  # A program reads back the turn it stated by setRotationDegrees.
  # scripting API
  rotationDegrees: ->
    @_enclosingSugarIsland()?.transformSpec.rotationDegrees ? 0

  scaleFactor: ->
    @_enclosingSugarIsland()?.transformSpec.scale ? 1

  # The TOTAL visual transform of my rendering: Σ rotationDegrees (normalized to [0,360)) and
  # ∏ scale over ALL ancestor non-identity islands (sugar AND explicit) — the linear part of the
  # accumulated similitude (plan 4D-2a: scalar rotations commute + multiply, so no matrix product /
  # decomposition; summing integer degrees is EXACT). The walk starts at @parent (STRICT ancestors),
  # and my own sugar island IS an ancestor, so my own transform is included. ONE greppable
  # accumulation shared with the pick-out (_pickOutRotatedFigureNoSettle) and drop-re-express
  # (_reExpressFigureForPlaneOfNoSettle) verbs. Off any island ⇒ 0 / 1.
  # The two step over the ISLANDS only (_enclosingNonIdentityIsland, which skips a translation: it
  # contributes no rotation and no scale), ITERATIVELY and innermost first — the drop-back unwrap needs
  # this Σ / ∏ in exactly the order the pick-out built it.
  accumulatedRotationDegrees: ->
    total = 0
    island = @_enclosingNonIdentityIsland()
    while island?
      total = total + island.rotationDegreesOfChildPlane()
      island = island._enclosingNonIdentityIsland()
    ((total % 360) + 360) % 360

  accumulatedScaleFactor: ->
    product = 1
    island = @_enclosingNonIdentityIsland()
    while island?
      product = product * island.scaleOfChildPlane()
      island = island._enclosingNonIdentityIsland()
    product

  # True iff a STRICT ancestor island turns or scales me (a non-identity spec on my parent chain):
  # my layout-box geometry does not coincide with my screen appearance. An island's own spec does not
  # count (it transforms the island's CONTENT; its slot box IS plane geometry), and neither does a
  # scroll translation. The dock band's preview asks it of the band's host
  # (WorldWdgt.addDragAffordanceWidgets): a band on a turned or scaled host is washed square.
  isVisuallyTransformed: ->
    @_enclosingNonIdentityIsland()?

  # ---------------------------------------------------------------------------
  # Affine transforms (§6 Phase 4B-universal): the halo ROTATION PROTOCOL. The rotate handle drives
  # ANY widget through these three, so it needs no knowledge of whether its target is a plain widget
  # (rotates by MATERIALIZING a sugar island via setRotationDegrees) or an explicit TransformFrameWdgt
  # island (which overrides all three to drive its own spec directly). Base = the plain-widget case.
  # ---------------------------------------------------------------------------
  # The SCREEN pivot for a halo rotation: the FIXED POINT of my sugar island's rotation. That fixed
  # point is the island's ANCHOR (its transformSpec._anchorFor) — which for an un-pinned island is my
  # bounds centre, but after §7.5 Bug D a collapse/resize can PIN it OFF the centre, so we must ask the
  # island for its true anchor rather than assume the centre (that assumption was one of the two
  # trip-ups this unit of methods exists to close — geometry-api-plan §1.4). Delegate to the island's own
  # screenAnchor() (the authoritative anchor→screen map). Bare-widget (no island yet, e.g. the FIRST
  # halo grab) fallback: my centre mapped to screen — dormant that is my plain centre, and it matches
  # the slot-centre anchor the about-to-materialise sugar island will use.
  rotationHalo_screenAnchor: ->
    island = @_enclosingSugarIsland()
    return island.screenAnchor() if island?
    @localPointToScreen @center()

  # My current halo rotation in degrees: my own sugar transform (the public getter), or 0 if I am not
  # (yet) wrapped — so a re-grab continues from where a prior rotation left off. rotationHalo_* is the
  # documented halo-consumer family; this stays as its blessed alias of rotationDegrees().
  rotationHalo_currentDegrees: ->
    @rotationDegrees()

  # Apply a halo rotation: the 4C property sugar (materialises a sugar island on demand, removes it at
  # identity). Self-settling; called per drag from the (allowlisted) rotate-handle stream — a 'slot'
  # island settles to nothing, so per-call settling is a no-op there.
  rotationHalo_apply: (deg) ->
    @setRotationDegrees deg

  # ---------------------------------------------------------------------------
  # Affine transforms (§6 Phase 4C): the Lively-flavoured property sugar. Rotate / scale ANY widget
  # by MATERIALIZING an enclosing TransformFrameWdgt island on demand, and REMOVING it when the
  # transform returns to identity — so the widget's structural identity is restored at identity (the
  # dormant guarantee + serialization cleanliness). These wrap the island's own setRotation/setScale.
  # The names are deliberately NOT the island's setRotation/setScale, so there is no layering-gate
  # name collision and calling them on a bare widget is unambiguous. Public tier owns the single
  # settle (the wrap/adjust/unwrap all run NoSettle inside it).
  # ---------------------------------------------------------------------------
  # A program's turn of a widget, in degrees, as its halo's rotate handle turns it (rotationHalo_apply); 0 takes
  # the turn off. Read back by rotationDegrees.
  # scripting API
  setRotationDegrees: (deg) ->
    @_settleLayoutsAfter => @_setRotationDegreesNoSettle deg

  _setRotationDegreesNoSettle: (deg) ->
    @_changeTransformSugarNoSettle rotation: deg

  setScaleFactor: (s) ->
    @_settleLayoutsAfter => @_setScaleFactorNoSettle s

  _setScaleFactorNoSettle: (s) ->
    @_changeTransformSugarNoSettle scale: s

  # shared core: find-or-materialize the enclosing sugar island, apply the PARTIAL change, then
  # dematerialize if it returned to identity. The change is keyed — `rotation:` (degrees) and/or
  # `scale:` — and an absent key leaves that part of the transform as it is: the two callers each
  # want a different one, so no positional order could serve both (R3's options case).
  _changeTransformSugarNoSettle: (change = {}) ->
    island = @_enclosingSugarIsland()
    if !island?
      # nothing exists yet: materialize only if the target is non-identity (else it is a no-op).
      deg = change.rotation ? 0
      s = change.scale ? 1
      return if (deg % 360 == 0) and (s == 1)
      island = @_materializeSugarIslandNoSettle()
    island._setRotationNoSettle change.rotation if change.rotation?
    island._setScaleNoSettle change.scale if change.scale?
    @_dematerializeSugarIslandIfIdentityNoSettle island

  # the enclosing island IFF it was materialized by the sugar AND wraps EXACTLY me (so adjusting it
  # only affects me). An explicitly-authored island (or one wrapping a larger subtree) is NOT reused —
  # it stays put; the sugar wraps a fresh island around just me. The sole-content test is
  # _enclosingSoleContentIsland's — this just adds the sugar gate up front (only islands define
  # _materializedBySugar, so the guard also rejects any non-island parent before the delegate runs).
  _enclosingSugarIsland: ->
    return undefined if !@parent?._materializedBySugar
    @_enclosingSoleContentIsland()

  # wrap me in a fresh sugar island IN PLACE: the island's slot box becomes my current bounds and I
  # become its single free-floating child, keeping my absolute position (virtual ≡ screen at identity).
  # The island inherits MY former index AND layoutSpec in my parent — so wrapping is position-invariant
  # (no z-order raise on the desktop, no slot reshuffle in an arranged panel). Capture both BEFORE the
  # reparent (which shrinks the sibling list). Orphan-safe: a parentless widget just gets an orphan island.
  _materializeSugarIslandNoSettle: ->
    formerParent = @parent
    myIndex = formerParent?.children.indexOf @
    myLayoutSpec = @layoutSpec
    # A sugar island TRACKS its single content's size (rough edge R3): materialize the tracking capability
    # variant, so resizing the wrapped widget grows the slot instead of clipping. TrackingTransformFrameWdgt
    # IS-A TransformFrameWdgt (every instanceof / serialization / dematerialize path is unchanged).
    island = new TrackingTransformFrameWdgt()
    island._materializedBySugar = true
    island.bounds = new Rectangle @left(), @top(), @right(), @bottom()
    # LENS pre-seed (island content preferences): the island is homed EMPTY first (order
    # comment below), so a FrameWdgt former parent's mount guard would find no knob on it
    # and create fresh BASE preferences — share MY content-stack knob NOW, so the mount
    # operates on the one object. The island's lens initialiser overrides cover every flow
    # where the island already holds its content when asked; this covers the one seam that
    # asks during the empty window.
    island._contentStackSpec = @_contentStackSpec if @_contentStackSpec?
    # HOME the (empty) island into MY former slot + spec FIRST, THEN reparent me into it. Order matters:
    # _addNoSettle fires the added widget's _reactToBeingAdded, and a widget whose appearance is DERIVED from
    # its nesting (a FrameWdgt's internal/external skin, via isInternal looking THROUGH this _materializedBySugar
    # island to the real parent) must derive against the island's TRUE parent -- so the island has to be homed
    # before I move in. The reverse order derived my skin while the island was still a detached root (parent
    # undefined), flipping a tilted window to the wrong skin. The final tree is identical either way (island ends at
    # myIndex, me free-floating inside it); homing an empty tracking island is safe (its _reLayoutChildren
    # no-ops with no content, and __add skips the extent recalculation). Orphan-safe: no formerParent => the
    # island stays a detached root and I move into it, exactly as before.
    formerParent?._addNoSettle island, atIndex: myIndex, layoutSpec: myLayoutSpec   # drop the (empty) island into MY former slot + spec (incl. a stretch record; my kept content-stack knob stays MINE — container reads find the riding spec slot-first, see contentStackSpec)
    island._addNoSettle @                                      # then reparent me into the now-homed island (free-floating child)
    island

  # if the sugar island is back at identity, unwrap: reparent me back into the island's parent at the
  # island's index + layoutSpec (position-invariant, the exact inverse of the wrap), preserve my absolute
  # position (identity ⇒ screen-coincident), then drop the now-empty island. Restores the exact
  # pre-materialize structure — the round-trip leaves no island behind and no z-order/slot change.
  _dematerializeSugarIslandIfIdentityNoSettle: (island) ->
    return if !island._materializedBySugar or !island.transformSpec.isIdentity()
    islandParent = island.parent
    return if !islandParent?
    islandIndex = islandParent.children.indexOf island
    islandLayoutSpec = island.layoutSpec
    pos = @position()
    islandParent._addNoSettle @, atIndex: islandIndex, layoutSpec: islandLayoutSpec   # reparent me back into the island's slot + spec (incl. a stretch record)
    @_moveToNoSettle pos                                          # preserve my absolute position (desktop case)
    # Layout-inert chrome standing in this island beside me (isLayoutInert: a handle, a caret) must ride
    # OUT before we drop it — else _destroyNoSettle just nulls island.children (it does not orphan/clean
    # them), leaving whatever keeps that chrome holding a dead widget. Dematerialize only happens at
    # identity, where virtual ≡ screen, so each inert child's bounds are already screen-coincident:
    # re-home it to the island's parent at unchanged position. Iterate a COPY since _addNoSettle mutates
    # island.children. (The content @ is already out, so these are only chrome.)
    for inertChild in island.children.slice() when inertChild.isLayoutInert?()
      inertChildPos = inertChild.position()
      islandParent._addNoSettle inertChild                       # free-floating (default layoutSpec)
      inertChild._moveToNoSettle inertChildPos
    island._destroyNoSettle()                                    # drop the now-empty island (I was inserted before it)

  # ---------------------------------------------------------------------------
  # Affine transforms (§6 Phase 4D-2a): THE STANDING FIGURE of a pick-up. When a widget is grabbed,
  # resolve the FIGURE that already stands for it on the hand's behalf (the grab dispatch calls this on the
  # loose unit the normal grabsToParentWhenDragged rules already picked — a window title resolves to the
  # window, a loose content child to the child):
  #   • I am my innermost island's SOLE content ⇒ grabbing me ≡ grabbing that island (and any outer islands
  #     it is in turn the sole content of), so REUSE the existing island (climb to the outermost sole-content
  #     island) — no churn, Phase-1's whole-figure grab. macroTransformFrameScaledDragged relies on this.
  #   • I am a genuine SUB-part (my innermost island wraps a larger subtree) ⇒ no figure stands for me yet, so
  #     I answer none: _resolvePickUpFigure extracts me into a FRESH island carrying the accumulated
  #     similitude (_pickOutRotatedFigureNoSettle), inside a settle of its own.
  # Off any island ⇒ returns me unchanged (byte-identical dormant). NoSettle: what the reuse marks (the claim
  # reflow of the fold below, which turns the reused island by its ancestors' transform) rides the grab's first
  # settle, declared intentional by my caller (_resolvePickUpFigure).
  _resolveStandingFigureNoSettle: ->
    island = @_enclosingNonIdentityIsland()
    if !island?
      # paint-time scroll (plan Phase 2c): grabbed OUT of a scrolled plane (no island on my
      # chain), my bounds are plane-local while the hand carries me on the SCREEN plane —
      # re-home me at my on-screen position so the lift has no jump (the translation-only
      # analogue of the island pick-out's centre-preserving re-home below). Dormant path:
      # off any mapped plane localPointToScreen returns the SAME object, so nothing moves.
      planePos = @position()
      screenPos = @localPointToScreen planePos
      @_applyMoveTo screenPos.round() if screenPos isnt planePos
      return @
    kids = island.childrenInLayout()
    if kids? and kids.length == 1 and kids[0] == @
      # sole content: reuse; climb to the outermost island of the sole-content chain
      figure = island
      loop
        outer = figure._enclosingNonIdentityIsland()
        break if !outer?
        outerKids = outer.childrenInLayout()
        break if !(outerKids? and outerKids.length == 1 and outerKids[0] == figure)
        figure = outer
      # §7.5 Bug G (reparent-transparency, PICK-UP NORMALIZATION): a PINNED anchor (Bug-D
      # anchor-stability, set by a tracked resize) breaks every downstream apply-site that assumes the
      # pivot is the slot centre — the 2b-i relative re-spec pivots about the pinned anchor and the 4D-1
      # placement homes the SLOT centre, so a tilted+RESIZED figure dropped into a counter-tilted
      # container lands off by O((I−sR)(A−centre)) (probe: −50,+49 px at 45°/−45°; the un-resized
      # control is exact). Normalize at the pick-up seam: re-express the similitude as its equivalent
      # undefined-anchor form (identical rendering, ≤1px rounding), so the ENTIRE hand-carry pipeline
      # (drag, re-spec, placement, re-home) runs its already-exact centre-pivot math.
      figure._normalizePinnedAnchorNoSettle()
      # §7.5 Bug F (reparent-transparency, PICK half): the reused figure keeps its user-observed look
      # when lifted to the hand (the identity plane). When the figure still has non-identity ANCESTOR
      # islands (e.g. a compensating wrapper living inside a tilted container), its own spec alone would
      # render differently on the hand than the accumulated look it had nested — so fold the ancestors
      # into its spec (degrees add, scales multiply — the 4D-2a scalar-composition finding) and re-home
      # so its visual centre stays put. Off nested planes (a figure sitting directly on the desktop — the
      # entire pre-Bug-F population) both accumulators are exactly 0/1 and this block is byte-identical
      # dormant. The transient mid-gesture re-spec is never painted (the synchronous-gesture argument):
      # both centre points below are NUMERIC values used only to compute the re-homed bounds that render
      # on the identity hand plane AFTER the grab reparents (which preserves numeric bounds), so they need
      # not share a coordinate frame here. UNDEFINED-anchor correct by that numeric argument; PINNED-anchor
      # correct because the move-level override (TransformFrameWdgt._applyMoveBy et al.) rides the anchor
      # on the re-home _applyMoveTo, restoring the fixed-point property (probe-verified 0.5px, scenarios
      # 4 + 5b — see docs §7.5 Bug F).
      degAnc = figure.accumulatedRotationDegrees()
      sAnc = figure.accumulatedScaleFactor()
      if !(degAnc == 0 and sAnc == 1)
        # visual centre BEFORE (pinned-anchor-safe READ: own-map via mapPoint honours a pinned anchor,
        # then up the ancestor planes)
        screenCentreBefore = figure.parent.localPointToScreen figure.transformSpec.mapPoint(figure.center(), figure.bounds)
        figure._setRotationNoSettle (((figure.transformSpec.rotationDegrees + degAnc) % 360) + 360) % 360
        figure._setScaleNoSettle figure.transformSpec.scale * sAnc
        if figure._materializedBySugar and figure.transformSpec.isIdentity()
          # the ancestors exactly cancel my spec (the drop→pick round-trip): the figure is now an IDENTITY
          # compensating sugar wrapper. Position it at the visual centre and RETURN it — determineGrabs
          # dissolves it self-settling before the grab, exactly as the drop side dissolves its re-expressed
          # sugar figure via the self-settling wrap AFTER target.add. The dissolve reparents the wrapper's
          # content into its ATTACHED parent (an off-settle layout mutation → a careless end-of-cycle push
          # if done bare), and this is a NoSettle method that must not self-settle (rule [G]) — so the
          # settle belongs at the non-NoSettle caller, NOT here. Dematerialize preserves the content's
          # position and the sugar wrapper hugs its content, so positioning the wrapper positions the
          # content. (A sub-part's extraction settles at that caller too: it re-homes into a FRESH orphan
          # island, but out of an attached holder, which hears it leave and may build.)
          figure._applyMoveTo screenCentreBefore.round().subtract figure.extent().floorDivideBy 2
          return figure
        # non-identity total: post-reparent the figure renders its own map at its numeric bounds — home
        # its visual centre back to where it was. The move-level anchor-ride (see the block comment)
        # keeps this exact for a pinned anchor too; undefined anchor is exact by the numeric argument.
        centreAfter = figure.transformSpec.mapPoint(figure.center(), figure.bounds)
        figure._applyMoveTo figure.position().add (screenCentreBefore.subtract centreAfter).round()
      return figure
    # a genuine sub-part: no figure stands for me yet (my caller extracts me, inside a settle)
    return undefined

  # Affine transforms (§6 Phase 4D-2a): extract me from my island chain into a FRESH sugar-style island that
  # carries the ACCUMULATED similitude of ALL my ancestor islands, positioned so I stay screen-coincident
  # (no jump). Returns the fresh island for the hand to grab. The accumulated map's LINEAR part is exactly
  # (scale = ∏ ancestor scales, rotation = Σ ancestor degrees) — scalar rotations commute + multiply, so no
  # matrix product / decomposition and no TransformSpec.compose is needed (and summing integer degrees is
  # EXACT, dodging the atan2 wobble 4B had to quantize). Two similitudes with the same linear part differ
  # only by a translation, so matching ONE point (my centre) makes the fresh figure coincide with the
  # original everywhere: the fresh island pivots on its slot centre (= my centre), which renders my centre at
  # my (virtual) centre, and localPointToScreen(centre) — which composes all N ancestors — is where it was,
  # so translating by their difference re-homes the whole figure. For n=1 this is pixel-identical; for n≥2 it
  # resamples once instead of per-level (crisper — a new state anyway). My centre on the screen is a point
  # mapped through a turn, a fraction, so the island lands on the whole pixel nearest it, as the two re-homes
  # of a standing figure above do: at most half a pixel from where it was, and every widget in whole pixels
  # (docs/architecture/integer-pixel-placement-and-sizing.md).
  _pickOutRotatedFigureNoSettle: ->
    # the accumulated similitude of ALL my ancestor islands (∏ scales, Σ degrees normalized) — the
    # public getters ARE this walk, extracted (byte-equivalent). Read them BEFORE _addNoSettle re-parents
    # me (they walk MY current ancestors).
    accScale = @accumulatedScaleFactor()
    accDeg = @accumulatedRotationDegrees()
    screenCentreBefore = @localPointToScreen @center()     # my on-screen centre BEFORE extraction
    island = new TrackingTransformFrameWdgt()
    island._materializedBySugar = true                     # behaves as a sugar island (auto-unwrap at identity, scalar serialization)
    island.transformSpec = new TransformSpec accDeg, accScale
    island.bounds = new Rectangle @left(), @top(), @right(), @bottom()   # slot = my bounds ⇒ slot centre = my centre
    island._addNoSettle @                                  # extract me from my old container into the fresh island
    island._applyMoveTo island.position().add (screenCentreBefore.subtract @center()).round()   # re-home so my centre lands where it was
    island

  # Affine transforms (§7.5 Bug B latent 2, Option B): the enclosing island IFF it wraps EXACTLY me —
  # sugar OR explicitly authored. The ONE sole-content predicate (_enclosingSugarIsland delegates
  # here, adding its `_materializedBySugar` gate): for re-homing/classification, a sole-content
  # transform island is transform plumbing around ONE figure regardless of who authored it. Sugar-ONLY machinery
  # (materialize/dissolve/unwrap, halo anchor) keeps using _enclosingSugarIsland — an explicit island
  # must never auto-dissolve or be reused by the property sugar.
  # An island at IDENTITY counts too (an explicit identity island travels whole), so this cannot ask
  # the plane-mapping protocol, which an identity island answers nothing to: it asks my parent, and
  # only an island answers (TransformFrameWdgt.isSoleContentIslandOf).
  _enclosingSoleContentIsland: ->
    p = @parent
    return p if p?.isSoleContentIslandOf?(@)
    undefined

  # Affine transforms (§7.5 Bug B + latent 2, Option B): the outermost island of which I am (transitively)
  # the SOLE content — sugar or explicit — i.e. the whole "figure" that a RE-HOME (close-to-bin,
  # reopen, a future "send to desktop") must move AS A UNIT so its rotation/scale travels with it — or ME
  # when I am not island-wrapped. This is the re-home SIBLING of the pick-up's figure resolution
  # _resolvePickUpFigure: pick-OUT may EXTRACT a sub-part onto the hand; re-home never
  # extracts — it moves the intact figure. ONE greppable home for every re-home site: route
  # close/reopen/eject through this, NEVER inline the climb. Pure (no mutation, no settle). Explicit
  # sole-content islands travel too (Option B): the island IS the authored transform, so leaving it behind
  # would strand an empty invisible frame AND lose the transform across close/reopen — the same principle
  # that locked Bug B's model (a) for sugar. A MULTI-child explicit island is not sole-content ⇒ not
  # climbed (content travels bare, siblings stay). Off any island ⇒ me.
  _enclosingIslandFigure: ->
    figure = @
    loop
      island = figure._enclosingSoleContentIsland()
      break if !island?
      figure = island
    figure

  # The container I really live in, seen THROUGH my sole-content island(s) — my @parent off any island
  # wrap, or the figure's parent when I am tilted/scaled (sugar) or explicitly islanded. The ONE
  # look-through idiom for "where does this widget really belong" (§7.5 Bug A/B + latent 2 Option B): a
  # widget's CLASSIFICATION must not be fooled by transform plumbing. FrameWdgt.isInternal
  # (internal/external skin) and BinWdgt.holds (bin residency) both classify against THIS, so a
  # tilted or explicitly-islanded widget is judged by its real home, not the island.
  _parentThroughIslands: ->
    @_enclosingIslandFigure().parent

  # Affine transforms (§6 Phase 4D-2b): the PAYLOAD-side look-through for drop POLICY. When a widget is
  # rotated/scaled it rides the hand as a transient _materializedBySugar TransformFrameWdgt, which HIDES its
  # content's class from every drop-policy predicate -- so a tilted WINDOW arrives as a "transform frame" and
  # bypasses the dwell-to-arm gate (requiresDeliberateEmbedding), sticky re-embed, and the wantsDropOfChild
  # type checks. This returns my sole content THROUGH sugar wrapper(s) so those predicates see the real payload
  # class; off any sugar figure (a plain widget, or an EXPLICIT authored island -- a real container, not
  # sugar) it returns ME. The payload-side sibling of _parentThroughIslands (the container-side
  # look-through). Consult it ONLY where the payload's CLASS/policy is inspected -- NEVER at geometry/add sites,
  # which must keep the figure (it is what actually gets placed + parented). The same class question is
  # asked of a figure standing on a plane, not only of one on the hand: a Draw window's pane finds its
  # page through the island a rotation wrapped it in (DrawingViewportWdgt.pageInFigure), and a window
  # asks its tilted content whether it keeps room round it (FrameWdgt._keepsRoomRoundMyContent). Only islands define
  # _materializedBySugar, so the one test also stops the walk at any figure that is not an island
  # (the same guard _enclosingSugarIsland makes).
  _dropPolicyProxy: ->
    figure = @
    loop
      break if !figure._materializedBySugar
      content = figure.childrenInLayout()?[0]
      break if !content?
      figure = content
    figure

  # Affine transforms (§6 Phase 4D-2b, §7.5 Bug F): RE-EXPRESS a dropped payload relative to the plane it lands
  # in, so it keeps the look it had on the hand. An ISLAND payload re-expresses as an island —
  # TransformFrameWdgt's override (a sugar figure re-specs, an explicit island nest-composes); this is a
  # bare payload, whose own transform is identity. NoSettle -- the drop's target.add carries the settle.
  _reExpressFigureForPlaneOfNoSettle: (target) ->
    # §7.5 Bug F (reparent-transparency, DROP half): EVERY payload keeps the look it had on
    # the hand — not just sugar figures. A bare payload is a figure whose own transform is identity, so
    # its relative similitude vs the destination plane is (0 − plane, 1/plane): when the plane is
    # non-identity, wrap it in a fresh COMPENSATING sugar island at rel so it does not visibly rotate/
    # scale at the moment of drop ("what you see while dragging is what you get").
    degPlane = target.accumulatedRotationDegrees()
    sPlane = target.accumulatedScaleFactor()
    return @ if degPlane == 0 and sPlane == 1     # identity plane — the common path, byte-identical dormant
    relDeg = (((0 - degPlane) % 360) + 360) % 360
    island = new TrackingTransformFrameWdgt()
    island._materializedBySugar = true
    # explicit 'slot' (claimsSpace arc S2, owner decision 2026-07-17): a COMPENSATING wrapper is
    # invisible look-correction plumbing (it exists so the payload does NOT appear to rotate at
    # the drop moment), not a user-authored transform — it must never claim layout space in the
    # tilted container it lands in. The 4C/4D-2a sugar islands, by contrast, FOLLOW the
    # 'footprint' default (they carry a user-visible rotation — D1's mainstream case).
    island.transformSpec = new TransformSpec relDeg, 1 / sPlane, "slot"
    # slot = my bounds (I am on the hand, screen coords); the wrapper pivots on the slot centre so my
    # on-screen look is unchanged, and the 4D-1 block below places the wrapper by its visual centre.
    island.bounds = new Rectangle @left(), @top(), @right(), @bottom()
    island._addNoSettle @
    return island

  # THE DOCK'S counterpart of the re-expression above, which ActivePointerWdgt.drop calls in its place
  # for a release on a dock offer: a docked band is laid out by its host along the host's edge and
  # stands in the host's plane, turned with a turned host and straight in a straight one, so it keeps
  # no look of its own from the hand. The figure the frame rides in is shed and none is made for it,
  # since the dock takes the frame itself (EdgeDocks.dockNoSettle reads its contents). A bare
  # payload is already that frame: me. A tilt's figure is TransformFrameWdgt's half. NoSettle -- the
  # drop's target.add carries the settle.
  _shedFigureForDockNoSettle: ->
    @

  # Affine transforms (§6 Phase 4D-2b): the UNWRAP half of the drop re-expression, invoked on a JUST-DROPPED
  # figure. Self-settling twin of _unwrapIfIdentitySugarNoSettle -- the drop calls it AFTER target.add's settle
  # has closed, so the dematerialize's NoSettle re-home needs its own settle (else a careless end-of-cycle
  # push). The canonical thin wrap; the core self-guards, so a non-identity / non-sugar receiver just returns
  # itself (the settle then flushes nothing).
  _unwrapIfIdentitySugar: ->
    @_settleLayoutsAfter => @_unwrapIfIdentitySugarNoSettle()

  # If _reExpressFigureForPlaneOfNoSettle re-spec'd me to identity (rel was identity) I am now a
  # _materializedBySugar island at identity nested in my drop target, so I should DISSOLVE -- my content
  # becomes the target's own child at my slot, no nested-island buildup (the 4D risk-2 round-trip guarantee).
  # This is EXACTLY the 4C auto-unwrap, so I delegate to the proven _dematerializeSugarIslandIfIdentityNoSettle
  # (which reparents my sole content into my parent at my slot + preserves its position + rides inert chrome
  # out + drops me) rather than re-homing by hand -- and I am placed by the SAME 4D-1 path a non-identity
  # re-expressed figure uses, so there is no bespoke positioning. Returns my content on unwrap, else me
  # unchanged (not a sugar island, or still non-identity ⇒ I stay a relative wrapper). Off any island ⇒ me.
  _unwrapIfIdentitySugarNoSettle: ->
    return @ if !(@_materializedBySugar and @transformSpec?.isIdentity())
    content = @childrenInLayout()?[0]
    return @ if !content?
    content._dematerializeSugarIslandIfIdentityNoSettle @
    content

  # Affine transforms (§6 Phase 4D-2a): the shared figure resolution for BOTH pick-up entry points — the
  # drag pipeline (ActivePointerWdgt.determineGrabs) and the menu "Pick up" item (pickUpMenuAction) — so
  # the two cannot drift. Three steps:
  #   1. The FIGURE that already stands for me (_resolveStandingFigureNoSettle): off any island, me
  #      (byte-identical dormant); in one, the existing island I am the sole content of (the whole figure
  #      grabbed as one, no churn), its ancestors' transform folded into it. DECLARED deferred settle: the
  #      fold calls the island's _set*NoSettle cores, whose claim reflow (_invalidateLayout) fires now that
  #      sugar figures default to 'footprint', and that push rides the caller's own grab settle (the drag's
  #      @grab, pickUpMenuAction's pickUp). The declaration window only marks the push intentional to the
  #      end-of-cycle capstone audit, and changes no behaviour (the reason the 'footprint' default gave it:
  #      docs/archive/claimsspace-footprint-default-and-scroll-reachability-plan.md).
  #   2. A genuine SUB-part has no figure yet, so I am EXTRACTED into a FRESH island carrying the
  #      accumulated N-deep similitude, re-homed screen-coincident (_pickOutRotatedFigureNoSettle). That
  #      core takes me OUT of the attached holder I stand in, so it dispatches the holder's removal
  #      notification (_reactToChildRemoved), which the holder may answer by BUILDING -- a window shows its
  #      default content again, a Maker a fresh payload whose constructors settle -- and a constructor
  #      defers only to a settle that is OPEN: outside one it lays the whole world out, in the middle of the
  #      holder's rebuild. So I settle round the core that dispatches that notification; a declaration
  #      window is no settle.
  #   3. Reparent transparency: a drop→pick round-trip can leave an IDENTITY compensating sugar
  #      wrapper (the -deg wrapper's spec folded to identity against its +deg container on pick-out).
  #      DISSOLVE it — self-settling (_unwrapIfIdentitySugar) — so the BARE content is what goes on the hand,
  #      the sibling of the drop side's post-add self-settling unwrap. Guarded so it fires ONLY for the
  #      identity round-trip wrapper: a plain widget has no _materializedBySugar, a genuinely rotated/scaled
  #      figure is non-identity. (The dissolve reparents into the ATTACHED parent — a settling layout
  #      mutation — which is why THIS is a non-NoSettle helper and the pick-out resolver stays NoSettle.)
  # Returns the figure to grab.
  _resolvePickUpFigure: ->
    figure = @_deferredSettleDeclare => @_resolveStandingFigureNoSettle()
    # throws if reached inside an open settle's mutation window; neither caller is (both run from event handling)
    figure ?= @_settleLayoutsAfter => @_pickOutRotatedFigureNoSettle()
    if figure._materializedBySugar and figure.transformSpec?.isIdentity()
      # settling-call-sanctioned: called ONLY from event-stream contexts (the drag pipeline determineGrabs and
      # the menu pickUpMenuAction), never mid-pass, so the deliberate self-settling dissolve is correct:
      # it settles on its own before the grab starts, as the extraction above does.
      figure = figure._unwrapIfIdentitySugar()
    figure

  #: geometry

  # Widget accessing - simple changes: translate me + my children + repaint.
  # (Stage 5, 2026-07-01) The re-fit seam this used to fire is DELETED -- the settle loop now re-fits my tracking
  # container AFTER I settle (see _reFitMyTrackingContainerAfterSettle) -- so this immediate mutator is PURE geometry
  # now (what the FLOWRULE always wanted), a thin wrapper over the shared move core _applyMoveByBase. The "AndNotify"
  # suffix is historical -- but this twin is NOT collapsible into _applyMoveByBase (2026-07-01 twin-collapse verdict):
  # it is the polymorphic DISPATCH POINT for the ClippingWdgt whole-subtree move OVERRIDE
  # (which repaints via @_changed, not @_fullChanged) and TransformFrameWdgt's anchor-ride override, whereas bare _applyMoveByBase
  # is the uniform base translate the top-down arrange calls for leaf children. Folding the overrides onto _applyMoveByBase
  # would route arrange moves through them on clipping panels and change their damage regions -- so the two names are a
  # genuine dispatch distinction, not redundant twins. (Only the truly-redundant SILENT-commit twins collapsed in that
  # pass: _commitExtentAndNotify folded into the __commitExtent leaf, _commitBoundsAndNotify + _applyGrantedBounds into _commitBounds.)
  _applyMoveBy: (delta) ->
    @_applyMoveByBase delta

  # The bare move primitives _applyMoveByBase / _applyMoveToBase, used by the top-down arrange for LEAF children: translate me
  # + my children + repaint via the UNIFORM base translate. A leaf child is placed through these rather than
  # _applyMoveBy / _applyMoveTo precisely so its move takes the base path and NOT the
  # ClippingWdgt / TransformFrameWdgt overrides _applyMoveBy dispatches to (see the
  # _applyMoveBy note above -- that override difference is why the two are not collapsible). _applyMoveByBase is
  # the shared move core (returns true iff it actually moved).
  _applyMoveByBase: (delta) ->
    return false if delta.isZero()
    @__breakMoveResizeCaches()
    @_fullChanged()
    @bounds = @bounds.translateBy delta
    @_assertBoundsWellFormed "_applyMoveByBase"   # move ROOT: children inherit this (finite) delta via __commitMoveBy, so the root check covers the subtree
    @children.forEach (child) ->
      child.__commitMoveBy delta
    return true

  _applyMoveToBase: (aPoint) ->
    delta = aPoint.toLocalCoordinatesOf @
    if !delta.isZero()
      @_applyMoveByBase delta

  __commitMoveBy: (delta) ->
    @__breakMoveResizeCaches()
    @bounds = @bounds.translateBy delta
    @children.forEach (child) ->
      child.__commitMoveBy delta
  
  __breakMoveResizeCaches: ->
    # EMPTY-HAND CARVE-OUT (load-bearing -- measured: hover hit-testing stays ~96%-cached
    # because of this): a BARE pointer move must NOT bump geometryVersion, or every mouse
    # move would invalidate every version-keyed bounds cache in the world. The hand
    # compensates locally: its fullBounds / fullClippedBounds / clippedThroughBounds /
    # clipThrough overrides all recompute fresh (ActivePointerWdgt), so the hand never
    # serves a stale version-keyed bounds. With children (mid float-drag) the bump proceeds
    # as normal.
    if @ == world.hand
      if @children.length == 0
        return
    WorldWdgt.geometryVersion++

  #: layout

  # The desktop's position-only imposition from the child's StretchLayoutSpec (the panel
  # consumer instead GRANTS whole boxes through the child's _reLayout — see
  # StretchablePanelWdgt._reLayout; the desktop moves without sizing, so it keeps this
  # imposer). `holderBox` is the box the record's fractions are of: the desktop's work area
  # (WorldWdgt.workArea, handed in by its reflow), the box the record was taken in
  # (StretchLayoutSpec._holderBoxOf).
  _moveInDesktopToFractionalPosition: (holderBox) ->
    # we do one dimension at a time here for a subtle reason: if
    # say a window has the left side beyond the left side of the desktop
    # then its recorded left-edge fraction is NEGATIVE
    # and as one shrinks the browser the window comes TO THE RIGHT.
    # This might make some mathematical sense but is very unintuitive so
    # we just don't move widgets along the dimensions that have a negative
    # edge fraction. An edge recorded AT the box's own edge (a fraction of zero) is inside
    # it, and follows that edge as it moves: a window standing flush against the screen's left
    # edge moves in with it when a band docks there, and back out with it when the band leaves.
    # ⚠ Fractional IMPOSITION — here and on the panel's granted path — MUST ride the
    # polymorphic PLAIN twins (_applyMoveTo / _applyExtent), never the Base twins:
    # FALSIFIED BOTH WAYS (auto-bookkeeping arc P1, 2026-08-05): a TransformFrameWdgt
    # island OVERRIDES _applyMoveTo to ride its pinned anchor along (Bug-G), so a
    # Base-twin imposition strands the anchor and renders a tilted stretch child offset;
    # and _applyExtent's schedule-valve gives a resized composite child the deferred
    # second re-lay its interior (wrapping text, nested scroll) needs to converge -- on
    # the Base twin both classes of test churned. Imposition is arrange-driven but its
    # TARGETS are arbitrary figures, so the polymorphic dispatch is load-bearing (base
    # Widget._reLayout's granted path routes through exactly these twins, which is what
    # sanctions the panel's grant shape).
    spec = @layoutSpec
    if spec.leftFraction >= 0
      @_applyMoveTo new Point holderBox.left() + Math.round(spec.leftFraction * holderBox.width()), @top()
    if spec.topFraction >= 0
      @_applyMoveTo new Point @left(), holderBox.top() + Math.round(spec.topFraction * holderBox.height())

  
  #: geometry

  # this one actually immediately changes the position and
  # bounds of widgets
  _applyMoveTo: (aPoint) ->
    delta = aPoint.toLocalCoordinatesOf @
    if !delta.isZero()
      @_applyMoveBy delta

  # a high-level geometry-change method:
  # you don't actually change the geometry right away,
  # you just ask for the desired change and wait for the
  # layouting mechanism to do its best to satisfy it
  # thin-wrap-exempt: a program's stated place is its place -- after the settle the setter re-records it where
  # a holder keeps records (_reRecordStatedPlace); the core stays bare, since a holder's reflow imposes geometry through it
  # REFUSES, by a thrown Refusal, a widget its holder's layout places (_whyAProgramCannotPlaceMe): the core would do nothing
  # scripting API
  moveTo: (aPoint) ->
    Refusal.throwIfAny @_whyAProgramCannotPlaceMe()
    @_settleLayoutsAfter => @_moveToNoSettle aPoint
    @_reRecordStatedPlace()

  # Non-settling move core (the setMaxDim/_setMaxDimNoSettle pattern): record @desiredPosition + invalidate,
  # no flush -- rides an OUTER settle. Callers: public moveTo (self-settles) + _moveToDeferredSettle
  # (rides the ONE end-of-cycle flush). Feature code uses those PUBLIC entrypoints, never this core directly.
  # (No proportional record is taken here: a core runs before its settle applies the geometry, and a
  # holder's own reflow reaches it too. A gesture's record is taken at its drag's end, through the
  # world's post-flush drain (HandleWdgt.endOfNonFloatDrag); a program's at its public setter's return
  # (_reRecordStatedPlace).)
  _moveToNoSettle: (aPoint) ->
    if not @isFreeFloating()
      return
    else
      aPoint = aPoint.round()
      newX = Math.max aPoint.x, 0
      newY = Math.max aPoint.y, 0
      newPos = new Point newX, newY
      unless @position().equals newPos
        @desiredPosition = newPos
        @_invalidateLayout()

  # PRIVATE DEFERRED-SETTLE move entrypoint -- see the FAMILY comment on _setMaxDimDeferredSettle (rule [O]
  # caller-allowlist; world.deferredSettlingEnabled A/B switch; BOTH branches reach the _moveToNoSettle core).
  _moveToDeferredSettle: (aPoint) ->
    if world?.deferredSettlingEnabled
      @_deferredSettleDeclare => @_moveToNoSettle aPoint
    else
      @_settleLayoutsAfter => @_moveToNoSettle aPoint


  #: layout

  # Record my proportional situation in my holding panel — a StretchLayoutSpec derived from
  # CURRENT geometry, created/updated on the FIGURE (my enclosing sole-content island) w.r.t.
  # the figure's REAL holding panel, not on ME w.r.t. @parent (§5c: when I am wrapped in a
  # sugar island a handle gesture mutates ME, but the panel iterates + reads the ISLAND — so
  # the record must live there; _enclosingIslandFigure() is identity off any island ⇒
  # byte-identical dormant for the entire un-wrapped population; guarded on fig.parent? so a
  # content wrapped in an ORPHAN island skips instead of throwing). The framework OWNS
  # ordinary placement records (auto-bookkeeping arc, 2026-08-05): a widget entering a
  # fractional-consuming holder is seeded automatically (the __add seed -> the world's fill
  # drain station), so a plain builder never calls this — builders may place before OR after
  # adding, since the arrange-time heal's pre-placement guess is marked PROVISIONAL and the
  # drain re-derives it once at builder-final geometry (the D8 provenance gate; the historical
  # place-before-add builder rule is retired). The remaining explicit callers are the
  # RE-RECORD family: a drop's and a copy's landing (their add has just cleared any record, and
  # recording at once keeps a holder a program reflows before the fill drain from granting a
  # provisional guess the drain re-derives from imposed integers), and sites re-placing or
  # re-sizing a widget that ALREADY carries a recorded spec (file-load, app re-home, uncollapse,
  # handle-release via the post-flush drain, a public geometry setter's return:
  # _reRecordStatedPlace), which the fill drain deliberately respects.
  # ⚠ Gated on the figure's parent CONSUMING the record: the F6 sites fire for drops /
  # uncollapses into ARBITRARY containers (stacks, documents, nested windows), and arming an
  # ACTIVE spec there would shadow the container's own adoption (a stack child whose
  # layoutSpec is suddenly a stretch spec breaks every isStackElementActive path) — the old
  # field writes were inert on non-consuming parents, an armed spec is not, so the recorder
  # carries the membership gate for every caller -- and a consumer consumes only
  # free-floating children (consumesFractionalGeometryOf), so a spec that owns its placement
  # is never shadowed by a record.
  _rememberFractionalSituationInHoldingPanel: (provisional = false) ->
    fig = @_enclosingIslandFigure()
    return if !fig.parent? or !fig.parent.consumesFractionalGeometryOf fig
    spec = fig.layoutSpec
    unless spec?.isStretchElement?()
      spec = new StretchLayoutSpec()
      fig._setLayoutSpec spec
    spec.recordFor fig, provisional

  # A PROGRAM'S STATED PLACE IS ITS PLACE. The public geometry setters (moveTo, setExtent, setBounds,
  # setWidth, setHeight) ask this after their settle: where a holder keeps proportional records (the
  # desktop, a stretch panel: consumesFractionalGeometryOf), my record is re-derived from the place the
  # program just stated, as a handle's drag re-records at its end (HandleWdgt.endOfNonFloatDrag), so the
  # holder's next reflow keeps it instead of putting me back where I was before the call. Only a RE-record:
  # a figure with no record yet, or a provisional one, is the seed drain's to fill at builder-final
  # geometry (WorldWdgt._drainPendingFractionalBookkeepingSeeds), so a builder placing what it just added
  # records exactly as before. After the settle the setter's outcome is applied -- unless the settle was
  # deferred (an orphan reached inside a flush, see _settleLayoutsAfter): then the world's post-flush
  # drain takes it, as it takes a handle's. Only the setters ask: their cores are also how a holder's own
  # reflow imposes geometry (WorldWdgt._reLayoutDesktop through _moveWithin, a frame's payload wrap), and
  # re-deriving a record from geometry the record itself granted would only drift it.
  _reRecordStatedPlace: ->
    return unless world?
    spec = @_enclosingIslandFigure().layoutSpec
    return unless spec?.isStretchElement?() and !spec.provisional
    if world._inLayoutMutation or world._recalculatingLayouts
      world.pendingFractionalReRecords.add @
    else
      @_rememberFractionalSituationInHoldingPanel()
  
  #: geometry

  __commitMoveTo: (aPoint) ->
    # no cache-break here: __commitMoveBy breaks the caches itself, so a zero-delta move
    # no longer bumps the cache version key (the Tier-D D4 discipline).
    delta = aPoint.toLocalCoordinatesOf @
    @__commitMoveBy delta  if (delta.x isnt 0) or (delta.y isnt 0)
  
  _moveLeftSideTo: (x) ->
    @_applyMoveTo new Point x, @top()

  _moveToSideOf: (aWidget) ->
    @_applyMoveTo aWidget.topRight().add new Point 10, -Math.round((@height() - aWidget.height())/2)
    @_moveWithin @parent
  
  _moveFullCenterTo: (aPoint) ->
    @_applyMoveTo aPoint.subtract @fullBounds().extent().floorDivideBy 2
  
  # make sure I am completely within another Widget's bounds
  _moveWithin: (aWdgt) ->
    # in case of widgets with deferred layouts we need
    # to look into desired extent and desired position
    if @desiredExtent?
      newBoundsForThisLayout = @desiredExtent
      @desiredExtent = undefined
    else
      newBoundsForThisLayout = @extent()

    if @desiredPosition?
      newBoundsForThisLayout = (new Rectangle @desiredPosition).setBoundsWidthAndHeight newBoundsForThisLayout
      @desiredPosition = undefined
    else
      newBoundsForThisLayout = (new Rectangle @position()).setBoundsWidthAndHeight newBoundsForThisLayout

    # "bake" the "deferred" size and position
    # into the current size and position
    @_applyGrantedBounds newBoundsForThisLayout

    # Clamp me inside aWdgt via the ONE clamp home, then bake the move (immediate twin).
    # Net translation is identical to the old per-axis _applyMoveBy quartet (per-axis,
    # right/bottom first + left/top last-wins); one _applyMoveTo replaces four incremental
    # bakes -- intermediate damage-rects differ, but repaint is idempotent over the settled world.
    @_applyMoveTo @_clampedPositionWithin aWdgt, @position(), @extent()
    return

  # ONE home for the keep-me-inside-aWdgt position clamp (consumed by the immediate
  # _moveWithin bake AND the deferred _moveWithinNoSettle core): clamp right/bottom FIRST,
  # left/top LAST (last-wins), so a too-big widget pins its top-left and window-bar
  # controls stay reachable. Pure -- no reads of @, no mutation.
  #   INSIDE aWdgt is inside the room it keeps for what stands on it, where it says what that is
  # (PanelWdgt.workArea: the desktop's is what the bands at its edges leave of it), so whatever is
  # kept inside the desktop -- a window an opener places, a tooltip, a widget fresh on the hand --
  # is kept clear of its bands by this one clamp. A box (a Rectangle) is its own room.
  _clampedPositionWithin: (aWdgt, pos, ext) ->
    room = aWdgt.workArea?() ? aWdgt
    newX = pos.x
    newY = pos.y
    rightOff = (newX + ext.x) - room.right()
    if rightOff > 0 then newX = newX - rightOff
    if newX < room.left() then newX = room.left()
    bottomOff = (newY + ext.y) - room.bottom()
    if bottomOff > 0 then newY = newY - bottomOff
    if newY < room.top() then newY = room.top()
    new Point newX, newY

  # Deferred core of the public moveWithin (the _moveToNoSettle lattice pattern): clamp me
  # inside aWdgt using the not-yet-applied @desired* geometry when present, then DEFER the move
  # via the move CORE (cores call cores -- NOT the public moveTo, which would be the rule-[C]
  # public-calls-public shape), so it settles in the recalculateLayouts -> _reLayout phase
  # together with any other pending change.
  _moveWithinNoSettle: (aWdgt) ->
    ext = if @desiredExtent?   then @desiredExtent   else @extent()
    pos = if @desiredPosition? then @desiredPosition else @position()
    @_moveToNoSettle @_clampedPositionWithin aWdgt, pos, ext

  # Canonical thin wrap: the PUBLIC deferred "keep me inside aWdgt" -- one settle over the
  # _moveWithinNoSettle core. (_moveWithin is the IMMEDIATE sibling for bake-now callers.)
  moveWithin: (aWdgt) ->
    @_settleLayoutsAfter => @_moveWithinNoSettle aWdgt

  # more complex Widgets, e.g. layouts, might
  # do a more complex calculation to get the
  # minimum extent
  getMinimumExtent: ->
    @minimumExtent

  _setMinimumExtent: (@minimumExtent) ->

  #: geometry
  # The polymorphic extent-apply -- the override DISPATCH POINT (TextWdgt /
  # TrackingTransformFrameWdgt / ViewportWdgt specialize it for their own,
  # non-composite reasons). The base is _applyExtentBase (exactly like _applyMoveBy -> _applyMoveByBase: ONE
  # body per behaviour, two names for dispatch; the bare twin is the override-BYPASSING base apply the
  # top-down arrange uses) PLUS the SCHEDULE-VALVE (B4 hook retirement §9-N1, gate made STRUCTURAL by
  # §9-N4, ordered-downwalk plan, 2026-07-16): an immediate resize of any widget WITH CHILDREN schedules
  # its re-lay through the phase-valve -- in-pass the same flush's next round heals it, off-pass the
  # wrapping settle / the end-of-cycle flush does, always before the next paint. No declared capability
  # gates this (N4 deleted _placesChildrenInLayout + its lint): "has children" is the structural fact --
  # a childless widget's COMPLETE heal is _reLayoutSelf, which _applyExtentBase fires on every real
  # commit, so scheduling it would buy nothing (measured: the ungated variant adds ~12k schedules per
  # suite run for zero healing, incl. 142 end-of-cycle CaretWdgt scroll-follow re-lays -- plan §11).
  # This valve RETIRED the Stage-A SYNCHRONOUS hook (_reLayoutMyChildrenAfterImmediateResize -- itself
  # the unification of the INV-2 self-protecting-resize idiom,
  # docs/archive/layout-regressions-2026-07-icons-plots-editghosts-plan.md, whose 9th forgotten hand-copy
  # proved the opt-in unenforceable): the settle ENGINE is the one healer of composite interiors on
  # every route -- the ordered walk, the B3 frame-changed injection (the bypass path, also ungated by
  # N4), and this valve (the immediate path). A ctor that _applyExtents a placeholder size does so
  # BEFORE its first child add (verified per class, §11), so the gate is inert mid-construction and the
  # ctor-tail settle lays the built children out -- the retired _compositeChildrenBuilt guard's job.
  # Scheduling from an apply is the DELIBERATE, SANCTIONED exception to rule [E]'s schedule ban
  # (check-layering.js names exactly this line): the valve enqueues SELF only (no climb in-pass),
  # converges (a re-lay's own re-commit hits the equal-extent top guard, so no re-enqueue), and never
  # runs feature code synchronously. Mid-re-lay self-applies (base _reLayout applies its own new extent
  # through HERE) self-enqueue benignly: _reLayout / __reLayoutOneSettleNode marks the widget valid right
  # after, and the next round's sweep drops the entry. Nothing notifies: the notify-by-mutation seam
  # was deleted 2026-07-01 (the settle-time up-edge does any container re-fit), and the historical *AndNotify
  # names were renamed away 2026-07-02 (Tier B -- this method WAS _applyExtentAndNotify). Ordering is
  # load-bearing: _applyExtentBase COMMITS first, so when the composite's _reLayout re-commits its own frame
  # (bounds-first) the equal-extent top guard here absorbs that re-entry as a no-op.
  _applyExtent: (aPoint) ->
    if aPoint.equals @extent()
      return
    @_applyExtentBase aPoint
    if @children.length != 0
      @_scheduleRelayoutRespectingPhase()

  # a high-level geometry-change method:
  # you don't actually change the geometry right away,
  # you just ask for the desired change and wait for the
  # layouting mechanism to do its best to satisfy it
  # thin-wrap-exempt: a program's stated place is its place -- after the settle the setter re-records it where
  # a holder keeps records (_reRecordStatedPlace); the core stays bare, since a holder's reflow imposes geometry through it
  # REFUSES, by a thrown Refusal, a widget its holder's layout places (_whyAProgramCannotPlaceMe): the core would do nothing
  # scripting API
  setExtent: (aPoint) ->
    Refusal.throwIfAny @_whyAProgramCannotPlaceMe()
    @_settleLayoutsAfter => @_setExtentNoSettle aPoint
    @_reRecordStatedPlace()

  # Non-settling extent core (the setMaxDim/_setMaxDimNoSettle pattern): record @desiredExtent + invalidate,
  # but do NOT flush -- so the mutation rides an OUTER settle: the public setExtent's own (_settleLayoutsAfter),
  # the ONE end-of-cycle flush _setExtentDeferredSettle declares, or one already open around a core that
  # resizes a widget (a frame re-wrapping its payload as it is grabbed). Code at event time, inside no
  # settle, reaches it only through those two entrypoints.
  # (No proportional record is taken here: a core runs before its settle applies the geometry, and a
  # holder's own reflow reaches it too. A gesture's record is taken at its drag's end, through the
  # world's post-flush drain (HandleWdgt.endOfNonFloatDrag); a program's at its public setter's return
  # (_reRecordStatedPlace).)
  _setExtentNoSettle: (aPoint) ->
    if not @isFreeFloating()
      return
    else
      aPoint = aPoint.round()
      newWidth = Math.max aPoint.x, 0
      newHeight = Math.max aPoint.y, 0
      newExtent = new Point newWidth, newHeight
      unless @extent().equals newExtent
        @desiredExtent = newExtent
        @_invalidateLayout()

  # PRIVATE DEFERRED-SETTLE extent entrypoint -- see the FAMILY comment on _setMaxDimDeferredSettle (rule [O]
  # caller-allowlist; world.deferredSettlingEnabled A/B switch; BOTH branches reach the _setExtentNoSettle core).
  _setExtentDeferredSettle: (aPoint) ->
    if world?.deferredSettlingEnabled
      @_deferredSettleDeclare => @_setExtentNoSettle aPoint
    else
      @_settleLayoutsAfter => @_setExtentNoSettle aPoint

  
  # The silent extent-commit LEAF: round + min-extent clamp + commit @bounds, NO repaint / NO self-relayout. Returns
  # true iff @bounds actually changed. This is the bottom of the extent-sizing family -- external agents sizing a
  # widget (construction-time defaultSize / initial extent) call it directly, exactly like its __commitWidth /
  # __commitHeight siblings. (Collapsed 2026-07-01: the single-underscore _commitExtentAndNotify was a pure
  # pass-through to this leaf once the re-fit seam it used to fire was deleted -- it is gone, and its ~20 callers
  # reach the leaf directly. The §4.2 arrange still applies geometry through the non-notifying _apply* path; this
  # leaf is what those apply methods, and _commitBounds, commit through.)
  # GEOMETRY FINITENESS GUARD (always-on; ONE cheap check per bounds-COMMIT, not per read). My committed
  # @bounds must be FINITE: a NaN/Infinity coordinate is NEVER legitimate (a FRACTIONAL one IS -- vector
  # icons, rotated strokes -- so we assert ONLY finiteness, never integer-ness, and false-positive on
  # nothing). The native canvas silently TOLERATES non-finite draw args, so such a bug stays invisible
  # until it surfaces far downstream as an SWCanvas clip() throw ("Point ... must be a finite number") --
  # an error console + many widgets stop painting. Catch it HERE instead, at the commit SOURCE (my ~6
  # `@bounds =` leaves: __commitExtent/Width/Height + the move commits), on BOTH backends, naming the
  # widget + the value + a stack: a mystery paint crash becomes a pinpointed error. The distinctive
  # NON_FINITE_GEOMETRY signature is what the boot-smoke / apps-launch gates and the SystemTest runners
  # fail on (see Fizzygum-tests). console.error, NOT throw -- non-fatal, so the guard never itself becomes
  # the crash it guards against. Born from the 2026-07-15 plot-uncollapse NaN
  # (the ratio-keeping _setWidthSizeHeightAccordingly returned undefined -> FrameWdgt `stackHeight += undefined` -> NaN
  # window height -> NaN damage rect). (This supersedes the old dormant no-op Point/Rectangle `debugIfFloats`
  # hooks, deleted in the same arc: a per-accessor check there was too hot AND would false-positive on the
  # legitimate fractional values that flow through those accessors; the never-legitimate non-finite case is
  # better caught once, HERE, at the bounds-commit source with the owning widget in hand.)
  _assertBoundsWellFormed: (where) ->
    o = @bounds.origin
    c = @bounds.corner
    unless isFinite(o.x) and isFinite(o.y) and isFinite(c.x) and isFinite(c.y)
      console.error "NON_FINITE_GEOMETRY: #{@constructor.name} committed non-finite @bounds #{@bounds} via #{where}\n" + (new Error()).stack
    else unless Number.isInteger(o.x) and Number.isInteger(o.y) and Number.isInteger(c.x) and Number.isInteger(c.y)
      # INTEGER-PLACEMENT gate (Layer A): a widget is PLACED and SIZED in integer pixels; only Layer B (desired
      # geometry, kept in @desiredPosition / @desiredExtent) and Layer C (internal content rendering) are
      # fractional. The arrange-apply path no longer rounds for callers (the DELIBERATE-since-2015 "round at the
      # producer, assert here" contract, whose debugIfFloats assertion was silently stubbed to a no-op in 2018 and
      # this restores). Like NON_FINITE, wired into the headless runners' fail-gate. See
      # docs/archive/fractional-widget-bounds-investigation-plan.md + docs/architecture/integer-pixel-placement-and-sizing.md.
      console.error "NON_INTEGER_GEOMETRY: #{@constructor.name} committed fractional @bounds #{@bounds} via #{where}\n" + (new Error()).stack

  __commitExtent: (aPoint) ->
    aPoint = aPoint.round()
    minExtent = @minimumExtent  # the __ leaf reads the field directly (getMinimumExtent is the non-overridden accessor -> @minimumExtent, so byte-identical); keeps __commitExtent a pure bottom (§3c)
    if ! aPoint.ge minExtent
      aPoint = aPoint.max minExtent
    newWidth = Math.max aPoint.x, 0
    newHeight = Math.max aPoint.y, 0
    newBounds = new Rectangle @bounds.origin, new Point @bounds.origin.x + newWidth, @bounds.origin.y + newHeight
    if @bounds.equals newBounds then return false
    @bounds = newBounds
    @_assertBoundsWellFormed "__commitExtent"
    @__breakMoveResizeCaches()
    return true

  # Base extent-apply WITHOUT the polymorphic override: commit @bounds + @_changed repaint + @_reLayoutSelf. THE
  # single body of the extent-apply pair -- the polymorphic _applyExtent base is a pure pass-through to
  # this. A container arranging a child top-down uses this to apply the child's measured extent while BYPASSING
  # the child's own _applyExtent override (e.g. VerticalStackPanelWdgt applies its arranged height
  # via _applyExtentBase so it does NOT re-enter its own _reLayoutChildren -- the box commit that follows handles
  # that). The re-fit seam this pair used to differ on is gone (2026-07-01); the override-bypass keeps the two
  # NAMES distinct.
  _applyExtentBase: (aPoint) ->
    unless aPoint.equals @extent()
      # no cache-break here: __commitExtent breaks the caches itself, under its own did-anything-change
      # guard -- so a round/min-clamp no-op commit no longer bumps the clipped-bounds cache version key
      # (misses cost recompute, never values -- the Tier-D D4 discipline).
      @__commitExtent aPoint
      @_changed()
      @_reLayoutSelf()
      # a leaf is healed by the line above; a composite sized as one (children, but no
      # _reLayoutChildren) needs its own layout, which the settle engine runs for it
      # (WorldWdgt.__noteCompositeResizedByAnArrange)
      world?.__noteCompositeResizedByAnArrange @ if @children.length != 0 and not @_reLayoutChildren?


  #: layout

  # (proper-layouts, 2026-07-01) The notify-by-mutation seams that re-fit a freefloating content's
  # size-tracking container (_announceLayoutPropertyChangeToContainer / _announceGeometryChangeToContainer)
  # are DELETED -- that dependency now rides the uniform dirty-tree (the D1 climb-through in _invalidateLayout)
  # and the settle-time re-fit below. See docs/archive/proper-layouts-geometry-seam-removal-plan.md.

  # (proper-layouts §4.3 / Stage 5, 2026-07-01) Re-fit MY size-tracking container now that I have SETTLED.
  # Called by the settle loop (WorldWdgt._recalculateLayoutsBody) right after my chain-top _reLayout completes --
  # NOT by the geometry mutators. This is the ORDERED-settle successor to the DELETED notify-by-mutation geometry
  # seam (the old _announceGeometryChangeToContainer, which fired from the extent-commit and _applyMoveBy
  # mutators per mutation). A freefloating child's _invalidateLayout does not climb to its
  # size-tracking container, so the container must be re-fit explicitly when my geometry changes. The old seam
  # did that at MUTATION time -- while I was mid-settle -- so the container read my HALF-applied geometry and had
  # to re-fit again and again (an empirical fixpoint the old iteration cap backstopped). Firing at
  # SETTLE-completion instead, the container reads my FINAL geometry and re-fits correctly: for a simple chain a
  # bounded O(depth) up-walk (leaf content -> container -> its container -> ...), each widget re-fit once after its
  # content settles. (Constrained NESTED containers -- a width-capping stack of window cells inside a resized outer
  # window -- still re-negotiate size over a SMALL bounded number of re-visits; measured suite-wide peak 10, see
  # WorldWdgt._recalculateLayoutsBody.) The immediate mutators are now PURE (no layout side effect) -- what the
  # FLOWRULE always wanted. Reverse-probe: OLD-seam OFF + this up-edge = 165/165 byte-exact at dpr1/dpr2/webkit,
  # so §8's "irreducible in-pass seam" verdict was over-general. Both containers are covered: a NON-text-wrapping
  # viewport a level up past my non-tracking @contents PanelWdgt (@parent.parent), and my direct parent
  # (stack/window). _reFitContainer gates on _reLayoutChildren?, so a non-tracking parent is a no-op. OVERLAY
  # CHROME (carets, resize handles -- isLayoutInert) is excluded from every container's content-bounds
  # (TreeNode.childrenInLayout), so re-fitting for it would be pure waste -- skip it. (Capability
  # `?()`, not a Widget base default -- type-test-elimination convention.) docs/archive/proper-layouts-geometry-seam-removal-plan.md.
  _reFitMyTrackingContainerAfterSettle: ->
    return if @isLayoutInert?()
    return unless @parent?
    @_reFitContainer @parent.parent if @_amIDirectlyInsideNonTextWrappingViewport()
    @_reFitContainer @parent

  # The ONE phase-dispatch primitive for the whole "re-fit a container at the next settle point" family:
  # the drag/drop gesture handlers (PanelWdgt / ViewportWdgt / VerticalStackPanelWdgt
  # _reactToChildDropped / _reactToChildGrabbed / _reactToChildRemoved), the ORDERED settle-time re-fit
  # (_reFitMyTrackingContainerAfterSettle above, called by the settle loop after each chain-top settles), the
  # attach re-fit, and the newParentChoice* menu actions all route through here. Two states:
  #  - INSIDE a layout pass (world._recalculatingLayouts): ENQUEUE the container into the recalculateLayouts
  #    until-loop via the shared bare-push atom (__markForRelayout). Enqueuing is legal mid-pass -- unlike
  #    _invalidateLayout the atom neither throws (the freeze guard, see _invalidateLayout below) nor climbs to
  #    ancestors; it enqueues only the directly-affected container.
  #  - OUTSIDE a pass: _invalidateLayout() so the next doOneCycle re-fits the container.
  # Gated on _reLayoutChildren? so only a tracking container (Window / Stack / Viewport -- the only
  # classes that define it) reacts; any other widget is a no-op. Low-level (leading underscore) so lint
  # rule [F] exempts it, and the callers read as pure intent (@_reFitContainer @parent / @_reFitContainer()).
  # DETERMINISM: the gesture + menu callers fire OUTSIDE passes, so their in-pass arm is dead (kept uniform
  # for safety); the settle-time re-fit's in-pass enqueue IS live and is the determinism-exempt path
  # (deferred-layout-OVERVIEW.md §11).
  #
  # (proper-layouts Phase D, 2026-06-28) The cross-method `return if container._adjustingContentsBounds`
  # suppression was DELETED here. Post-Phase-C every container arrange is a fixed point, so re-enqueuing a
  # container that is mid its OWN _positionAndResizeChildren now CONVERGES (one extra convergence pass instead
  # of being skipped) rather than looping forever -- which is why the skip is no longer needed for correctness.
  # (proper-layouts Phase E, 2026-06-28) The @_adjustingContentsBounds field itself is now GONE too: its last
  # use was the per-arrange re-entrancy guard, retired by having each container arrange apply its own geometry
  # through the override-bypassing _applyExtentBase (the interim _resizeOwn*SkippingChildRelayout helpers were
  # inlined away in Tier D, 2026-07-02).
  # (Stage 5, 2026-07-01) The notify-by-mutation geometry seam the immediate mutators used to fire is fully DELETED:
  # its in-pass half is now the ordered settle-time re-fit above (_reFitMyTrackingContainerAfterSettle -- see that
  # method's comment for the mechanism + the reverse-probe record), its off-pass half the uniform dirty-tree (bare
  # _invalidateLayout at the semantic points). docs/archive/proper-layouts-geometry-seam-removal-plan.md.
  _reFitContainer: (container = @) ->
    return unless container?._reLayoutChildren?
    container._scheduleRelayoutRespectingPhase()

  # The PHASE-VALVE, shared by the re-fit seam (_reFitContainer, which also serves the
  # scatter-into-scroll-contents seam), the collapse/unCollapse cores, the composite
  # SCHEDULE-VALVE in _applyExtent (B4 hook retirement, ordered-downwalk plan §9-N1 -- the ONE
  # rule-[E]-sanctioned immediate-mutator caller, named in check-layering.js), and the scroll
  # panel arrange's declared-contents schedule: schedule MY re-layout correctly in EITHER phase.
  # In-pass, enqueue just me with the no-climb atom (a bare _invalidateLayout THROWS mid-pass; the
  # directly-affected widget needs no climb); off-pass, take the canonical climbing
  # _invalidateLayout.
  _scheduleRelayoutRespectingPhase: ->
    if world?._recalculatingLayouts
      @__markForRelayout()
    else
      @_invalidateLayout()


  #: geometry

  _applyWidth: (width) ->
    @_applyExtent new Point(width or 0, @height())

  # a high-level geometry-change method:
  # you don't actually change the geometry right away,
  # you just ask for the desired change and wait for the
  # layouting mechanism to do its best to satisfy it
  # thin-wrap-exempt: a program's stated place is its place -- after the settle the setter re-records it where
  # a holder keeps records (_reRecordStatedPlace); the core stays bare, since a holder's reflow imposes geometry through it
  # REFUSES, by a thrown Refusal, a widget its holder's layout places (_whyAProgramCannotPlaceMe): the core would do nothing
  # scripting API
  setWidth: (width) ->
    Refusal.throwIfAny @_whyAProgramCannotPlaceMe()
    @_settleLayoutsAfter => @_setWidthNoSettle width
    @_reRecordStatedPlace()

  # Non-settling width core (the setMaxDim/_setMaxDimNoSettle pattern): record @desiredExtent + invalidate,
  # no flush. Callers: public setWidth (self-settles) + _setWidthDeferredSettle (rides the end-of-cycle flush).
  _setWidthNoSettle: (width) ->
    if not @isFreeFloating()
      return
    else
      newWidth = Math.max width, 0
      newExtent = new Point newWidth, @height()
      unless @extent().equals newExtent
        @desiredExtent = newExtent
        @_invalidateLayout()

  # PRIVATE DEFERRED-SETTLE width entrypoint -- see the FAMILY comment on _setMaxDimDeferredSettle (rule [O]
  # caller-allowlist; world.deferredSettlingEnabled A/B switch; BOTH branches reach the _setWidthNoSettle core).
  _setWidthDeferredSettle: (width) ->
    if world?.deferredSettlingEnabled
      @_deferredSettleDeclare => @_setWidthNoSettle width
    else
      @_settleLayoutsAfter => @_setWidthNoSettle width
  
  __commitWidth: (width) ->
    w = Math.max Math.round(width or 0), 0
    newBounds = new Rectangle @bounds.origin, new Point @bounds.origin.x + w, @bounds.corner.y
    return if @bounds.equals newBounds
    @bounds = newBounds
    @_assertBoundsWellFormed "__commitWidth"
    # cache-break under the did-anything-change guard, like __commitExtent (the D4/E1 discipline)
    @__breakMoveResizeCaches()
  
  _applyHeight: (height) ->
    @_applyExtent new Point(@width(), height or 0)

  # a high-level geometry-change method:
  # you don't actually change the geometry right away,
  # you just ask for the desired change and wait for the
  # layouting mechanism to do its best to satisfy it
  # thin-wrap-exempt: a program's stated place is its place -- after the settle the setter re-records it where
  # a holder keeps records (_reRecordStatedPlace); the core stays bare, since a holder's reflow imposes geometry through it
  # REFUSES, by a thrown Refusal, a widget its holder's layout places (_whyAProgramCannotPlaceMe): the core would do nothing
  # scripting API
  setHeight: (height) ->
    Refusal.throwIfAny @_whyAProgramCannotPlaceMe()
    @_settleLayoutsAfter => @_setHeightNoSettle height
    @_reRecordStatedPlace()

  # Non-settling height core (the setMaxDim/_setMaxDimNoSettle pattern): record @desiredExtent + invalidate,
  # no flush. Callers: public setHeight (self-settles) + _setHeightDeferredSettle (rides the end-of-cycle flush).
  _setHeightNoSettle: (height) ->
    if not @isFreeFloating()
      return
    else
      newHeight = Math.max 0, height
      newExtent = new Point @width(), newHeight
      unless @extent().equals newExtent
        @desiredExtent = newExtent
        @_invalidateLayout()

  # PRIVATE DEFERRED-SETTLE height entrypoint -- see the FAMILY comment on _setMaxDimDeferredSettle (rule [O]
  # caller-allowlist; world.deferredSettlingEnabled A/B switch; BOTH branches reach the _setHeightNoSettle core).
  _setHeightDeferredSettle: (height) ->
    if world?.deferredSettlingEnabled
      @_deferredSettleDeclare => @_setHeightNoSettle height
    else
      @_settleLayoutsAfter => @_setHeightNoSettle height
  
  __commitHeight: (height) ->
    h = Math.max Math.round(height or 0), 0
    newBounds = new Rectangle @bounds.origin, new Point @bounds.corner.x, @bounds.origin.y + h
    return if @bounds.equals newBounds
    @bounds = newBounds
    @_assertBoundsWellFormed "__commitHeight"
    # cache-break under the did-anything-change guard, like __commitExtent (the D4/E1 discipline)
    @__breakMoveResizeCaches()
  
  #: pins and dataflow

  # The write half of the `corner radius` pin an appearance contributes (BoxyAppearance /
  # BubblyAppearance / MenuAppearance all declare it), and the target of that shape's
  # "Corner radius…" prompt. Both dispatch on the WIDGET — a pin's setter is called as
  # `consumer[pin.setterName]` and the prompt as `@widget[action]` — which is why this must live
  # where every wearer can answer it, not on the one subclass that happened to introduce it.
  #   The pin-setter contract (widget-authoring-guidelines §11): every delivery — wire, prompt OK,
  # controller — passes ONE argument, the value.
  setCornerRadius: (radius) ->
    if typeof radius is "number"
      @cornerRadius = Math.max radius, 0
    else
      newRadius = parseFloat radius
      if !isNaN newRadius
        @cornerRadius = Math.max newRadius, 0
    @_changed()

  #: accessing

  setColor: (aColor) ->
    if aColor
      if @color?.equals aColor
        return

      @color = aColor
      @_changed()

    return aColor

  setBackgroundColor: (aColor) ->
    if aColor

      if @backgroundColor?.equals aColor
        return

      @backgroundColor = aColor
      @_changed()

    return aColor

  #: pins and dataflow

  # The principal value this widget offers to a spreadsheet reference (dataflow spec §9.3): the value
  # of my PRINCIPAL PIN. Widgets that declare no principal pin answer undefined here; the reference
  # read then falls back to the widget itself (that fallback lives at the read site — see the
  # spreadsheet's widget-valued-cell path).
  #   The widget SAYS which pin is principal and the pin says how to read it. The alternative — probing
  # every widget for a few particular method names in a fixed priority order, falling through to a
  # FIELD — cannot tell "exports nothing" from "happens to carry a field of that name", and the
  # difference is real: on StringFieldWdgt `@text` holds a child WIDGET rather than a string, so a
  # `@text` fallback exports a TextWdgt. StringFieldWdgt's principal pin reads `getValue`
  # (`@text.text`); a widget that declares no pin exports nothing.
  exportedValue: ->
    pin = @principalPin()
    return undefined unless pin?.getterName?
    return @[pin.getterName]?()

  # The dataflow node-protocol value reader (spec §3; DataflowEngine header): a widget node's current value IS
  # its exported value, so when a ported wire delivers, the engine PULLS the producer widget's exportedValue,
  # and the equal-value cutoff compares it after each edge apply.
  # Plain widgets (slider, text) inherit this; computing patch nodes override it to return their @output.
  dataflowValue: -> @exportedValue()

  #: hit testing

  # There are three fundamental methods for rendering and displaying anything.
  # * updateBackBuffer: this one creates/updates the local canvas of this widget only
  #   i.e. not the children. For example: a ColorPickerWdgt is a Widget which
  #   contains three children Widgets (a color palette, a greyscale palette and
  #   a feedback). The updateBackBuffer method of ColorPickerWdgt only creates
  #   a canvas for the container Widget. So that's just a canvas with a
  #   solid color. As the
  #   ColorPickerWdgt constructor runs, the three childredn Widgets will
  #   run their own updateBackBuffer method, so each child will have its own
  #   canvas with their own contents.
  #   Note that updateBackBuffer should be called sparingly. A widget should repaint
  #   its buffer pretty much only *after* it's been added to its first parent and
  #   whenever it changes dimensions. Things like changing parent and updating
  #   the position shouldn't normally trigger an update of the buffer.
  #   Also note that before the buffer is painted for the first time, they
  #   might not know their extent. Typically text-related Widgets know their
  #   extensions after they painted the text for the first time...
  # * paintIntoAreaOrBlitFromBackBuffer: takes the local canvas and paints it to a specific area in a passed
  #   canvas. The local canvas doesn't contain any rendering of the children of
  #   this widget.
  # * fullPaintIntoAreaOrBlitFromBackBuffer: recursively draws all the local canvas of this widget and all
  #   its children into a specific area of a passed canvas.

  
  
  boundsContainPoint: (aPoint) ->
    @bounds.containsPoint aPoint

  #: drawing

  calculateKeyValues: (aContext, clippingRectangle) ->
    damageBox = clippingRectangle.intersect(@bounds).round()
    # test whether anything that we are going to be drawing
    # is visible (i.e. within the clippingRectangle)
    if damageBox.isNotEmpty()
      delta = @position().neg()
      src = damageBox.translateBy(delta).round()

      sl = src.left() * ceilPixelRatio
      st = src.top() * ceilPixelRatio
      al = damageBox.left() * ceilPixelRatio
      at = damageBox.top() * ceilPixelRatio
      w = Math.min(src.width() * ceilPixelRatio, @width() * ceilPixelRatio - sl)
      h = Math.min(src.height() * ceilPixelRatio, @height() * ceilPixelRatio - st)

    return [damageBox,sl,st,al,at,w,h]

  #: testing

  # EPHEMERAL capability (owner's term). An ephemeral is a transient overlay owned wholly by the
  # per-cycle reconciler (WorldWdgt.addDragAffordanceWidgets / PinoutsOverlay.reconcile): it is
  # hit-test-excluded (never steals hoverEntered / clicks / drops — ActivePointerWdgt.topWdgtUnderPointer),
  # casts no shadow (castsShadow below), and is left out of every copy and save, at any depth
  # (isLeftOutOfCopiesAndSaves below). Capability, not a type test (type-test-elimination convention): reads
  # the _ephemeralOverlay flag, so dedicated overlay classes AND ad-hoc reconciler-marked instances qualify.
  isEphemeral: -> @_ephemeralOverlay is true

  #: copying and serialization

  # LEFT OUT OF EVERY COPY AND SAVE: a widget the WORLD keeps in a tree — an ephemeral overlay (its reconciler's)
  # and the text caret (the world's one edit) — stands under a parent for its place, its plane and its clip, and
  # is no part of that parent. A copy or a save of anything it stands in leaves it out, at whatever depth it
  # stands: a copied or restored one would be a second overlay or caret that nothing owns. Both walkers read it
  # through TreeNode.childrenCarriedByCopiesAndSaves — the copy closure (allWidgetsInStructureForCopy) and the
  # world snapshot's roots (Serializer.serializeWorld) take each subtree as it carries it, and the Duplicator and
  # the Serializer walk a widget's children as it carries them. CaretWdgt answers true for itself.
  isLeftOutOfCopiesAndSaves: -> @isEphemeral()

  #: drawing

  # DO I EVER CAST A SHADOW: asked wherever one would be given me — standing on the desktop, carried by the
  # hand, turned by an island (all through addShadow), and imaged with a forced one (fullImage: a drop on a
  # drawing). An ephemeral casts none, being nothing material, unless it is a plate (ToolTipWdgt.castsShadow), nor
  # does an eraser's mark, which leaves no trace (MarkWdgt.castsShadow).
  castsShadow: -> !@isEphemeral()

  turnOnHighlight: ->
    if !@highlighted
      @highlighted = true
      # declare into the highlight style channel (target -> style descriptor): I am the widget a hovered
      # menu row names, which is washed (Highlight's header says why a ring is not used here)
      world.widgetsToBeHighlighted.set @, Highlight.namedByARowStyle()
      @_changed()

  turnOffHighlight: ->
    if @highlighted
      @highlighted = false
      world.widgetsToBeHighlighted.delete @
      @_changed()


  preliminaryCheckNothingToDraw: (clippingRectangle, aContext) ->

    if !@isVisible
      return true

    if clippingRectangle.isEmpty()
      return true

    if aContext == world.worldCanvasContext and @isOrphan()
      return true

    # A picture of a surface for its marks (WorldWdgt.paintingAPictureForMarksOf) holds what a person sees of the
    # surface's plane, never what only stands over it: a widget left out of every copy and save (an open stroke's
    # mark, the tool's feedback, the caret, a grip, a drag affordance) is painted nowhere in it, nor its subtree.
    if world.paintingAPictureForMarksOf? and @isLeftOutOfCopiesAndSaves()
      return true

    # The two LIVE-TREE visibility gates apply when painting the world canvas,
    # a TransformFrameWdgt island buffer (a live-tree render through a
    # transform island -- same idiom as the damage-rects recording below) or a
    # picture of a surface for its marks (the live tree as it shows): a
    # hidden or collapsed widget must not appear just because its ancestors are
    # tilted, or because the picture is painted off the screen. Conditioned (not
    # unconditional) because SCRATCH renders -- icon/thumbnail canvases painting
    # detached widgets -- legitimately paint regardless of live-tree visibility.
    # The orphan gate above stays world-canvas-only for the same reason (an
    # island cannot contain orphans, a thumbnail render IS one).
    if (aContext == world.worldCanvasContext or world.paintingIntoIslandBuffer? or world.paintingAPictureForMarksOf?) and !@visibleBasedOnIsVisibleProperty()
      return true

    if (aContext == world.worldCanvasContext or world.paintingIntoIslandBuffer? or world.paintingAPictureForMarksOf?) and @isInCollapsedSubtree()
      return true

    return false

  # WHERE I AM PAINTED, remembered ON THE SURFACE THAT HOLDS MY PIXELS, so that the next flush erases the place
  # I leave (the lanes' "source" rect, WorldWdgt._fleshOut(Full)Damage). Painted on the world canvas, the
  # records are screen rects, mapped through any scrolled pane above me. Painted into an island's buffer, they
  # are places on that buffer, relative to its slot origin, with the island beside them: the coordinates that
  # stay true while the island moves, turns, scales or is scrolled, and whatever happens above it, none of
  # which re-rasters the buffer and so none of which re-records me. At flush the island carries the place to
  # the screen as it stands then, and marks it on its buffer and on every buffer above
  # (WorldWdgt._screenRectOfLastPaintedRecord). The island is remembered, so a widget detached between paint
  # and flush (a close or a destroy severs @parent after its _fullChanged) still erases its turned place.
  # The records cover what this paint ACTUALLY painted, shadow included, so the erase never reconstructs
  # shadow history: a removed or shrunk shadow erases with the shadow that PAINTED, not with today's
  # shadowInfo -- and so does whatever else is drawn at my place for me (drawnAreaAround: a selected kept mark's
  # ring, as its holder paints it this frame). The shadow is applied in MY OWN plane, before any mapping
  # (drawnAreaAround: a map composes an island's scale and rotation over it). Off any mapped plane every rect is
  # the raw one, unchanged.
  _recordDrawnAreaForNextDamageRects: ->
    if @childrenBoundsUpdatedAt < WorldWdgt.frameCount
      @childrenBoundsUpdatedAt = WorldWdgt.frameCount
      ownRect = @drawnAreaAround @clippedThroughBounds()
      fullRect = @drawnAreaAround @fullClippedBounds()
      island = world.paintingIntoIslandBuffer
      if island?
        @clippedBoundsWhenLastPainted = @_rectOnBufferOf island, ownRect
        @fullClippedBoundsWhenLastPainted = @_rectOnBufferOf island, fullRect
        @_islandBufferSourceIsland = island
      else
        @clippedBoundsWhenLastPainted = @mapRectToScreen ownRect
        @fullClippedBoundsWhenLastPainted = @mapRectToScreen fullRect
        @_islandBufferSourceIsland = undefined if @_islandBufferSourceIsland?

  # Occlusion culling (docs/plans/occlusion-culling-plan.md P1): the axis-aligned rectangle this widget
  # provably paints FULLY OPAQUE, in LOGICAL px world coordinates, or undefined. It is the geometry both
  # avenues of the plan share (Avenue A scans it per damage rect; Avenue B would cache it).
  # CONSERVATIVE BY DESIGN: any uncertainty MUST yield undefined -- a wrong (too-big) rect silently drops
  # pixels of whatever is painted beneath the coverer, caught only by the pixel-exact SystemTests.
  # Every gate is evaluated at RUNTIME (never baked per class): appearances are swapped live
  # (e.g. FrameWdgt._deriveAndSetBodyAppearance flips a pop-up's menu box to a window's rounded box
  # when it is pinned, and re-rounds a frame on every re-parenting).
  # ⓘ The world itself is never asked — its readers ask the desktop's widgets, what the hand carries, a
  # shadow caster itself, and an island its one content (TransformFrameWdgt.opaqueCoveredRect, the rect
  # then in the island's virtual plane) — which is why DesktopAppearance may simply inherit the
  # rectangular claim.
  # These three gates are WIDGET facts — how the widget's own paint is modulated — so they live
  # here; the GEOMETRY of the claim belongs to the shape and lives on the appearance
  # (Appearance.opaqueCoveredRect), beside the paint that creates it. Nothing here needs to test
  # HOW a widget's paint is routed: a widget that blits its BackBuffer paints pixels of unknown
  # opacity, and its appearance declines the claim (CanvasAppearance, PaletteAppearance) — a text,
  # wearing none, makes none.
  opaqueCoveredRect: ->
    # ephemeral overlays (drag affordances, pin-out labels) are translucent screen-toppers, never coverers
    return undefined if @isEphemeral()
    # the fill runs at globalAlpha = @alpha, and the colour it fills with must be a solid opaque one
    # (else fillStyle emits rgba(...) -- Color.toString gates on _a == 1). That colour is the one my
    # appearance FILLS with (its _fillColor: my own colour, or, while I hold none, the role I answer
    # -- a panel's) -- an appearance that does not say fills with my own @color.
    return undefined if @alpha != 1
    fill = @appearance?._fillColor?() ? @color
    return undefined if !fill? or fill._a != 1
    @appearance?.opaqueCoveredRect()

  # The parts of `clippingRectangle` where the shadow I am about to paint under it can still show
  # (occlusion culling's SELF-occlusion, docs/architecture/occlusion-culling.md §2c). My full paint
  # paints the shadow and then my content over the same rect, in the same context and under the same
  # clip, and the content fills my opaque covered rect solid -- so every shadow pixel inside that rect
  # is painted over, and for a large window that is nearly its whole shadow pass. Only on the live
  # screen and only while WorldWdgt.occlusionCullingEnabled, like the culling it belongs to; anywhere
  # else, the whole rect.
  _partsWhereMyShadowCanShow: (aContext, clippingRectangle) ->
    return [clippingRectangle] if !WorldWdgt.occlusionCullingEnabled or aContext != world.worldCanvasContext
    coveredRect = @opaqueCoveredRect()
    return [clippingRectangle] if !coveredRect?
    clippingRectangle.areasOutside coveredRect

  # in general, the children of a Widget could be outside the
  # bounds of the parent (they could also be much larger
  # then the parent). This means that we have to traverse
  # all the children to find out whether any of those overlap
  # the clipping rectangle. Note that we can be smarter with
  # PanelWdgts, as their children are actually all contained
  # within the parent's boundary.
  #
  # Note that if we could dynamically and cheaply keep an updated
  # fullBounds property, then we could be smarter
  # in discarding whole sections of the scene graph.
  # (see https://github.com/davidedc/Fizzygum/issues/150 )
  #
  # To draw a widget, basically you first have to draw its shadow
  # and then you draw the contents. See methods below.
  #
  # How the shadow painting works -----------------
  # IMPORTANT: a widget NEVER bakes its own shadow into its back-buffer. The ONLY
  # shadow mechanism is this unified recursive re-paint: a widget that has a shadow
  # (@shadowInfo) re-paints its WHOLE subtree once more, faintly and offset, BEHIND
  # the normal paint. The offset is an arbitrary integer-px VECTOR — any direction,
  # asymmetric is fine: the pass is two vector operations (cull rect translated by
  # −offset, ctx translated by +offset), with no directional assumption anywhere.
  # THE SHADOW-PASS PAINT CONTRACT: a shadow is the caster's per-pixel COVERAGE,
  # chroma always the one shadow colour (Theme.shadowColor, black) — a shadow
  # occludes light, so it may only darken, never carry the caster's own colours
  # (a caster lighter than the background would otherwise cast a GLOW — the
  # tilted-window faint-shadow bug, fixed 2026-08-02).
  # Coverage means per-pixel OPACITY, not a hard mask: a translucent widget casts a
  # proportionally fainter shadow (appliedShadow.alpha × its alpha), glyph AA edges
  # shade proportionally, a hole casts nothing. Every paint leaf honours the
  # contract by the cheapest correct means: appearances that control their fills
  # swap them to Theme.shadowColor under appliedShadow; buffer blits (BackBuffer.blitInto,
  # the island composite) blit a cached black-silhouette twin
  # (HTMLCanvasElement.blackSilhouetteOf); arbitrary-coloured art (icons, the
  # clock) renders to a scratch and blits its silhouette
  # (Appearance._paintDamagedAreaAsBlackSilhouette). In that scratch the
  # size-aware icons' PAPER role (their light interiors) ERASES coverage
  # (SizeAwareIconAppearance._usePaper, destination-out): an interior is visually
  # background, not ink, so an icon's shadow is its ink line-work — never a
  # solid blob of the whole shape. Hover/selection overlays are
  # not part of the caster's ink and are skipped in the shadow pass. (There is no
  # per-glyph / per-widget baked shadow: a per-glyph shadowOffset/shadowColor
  # route is deliberately not reintroduced; a COLOURED shadow, if ever wanted,
  # would be an explicit ShadowInfo field, not a paint-path accident.)
  # If appliedShadow is defined, it means that we are painting the whole
  # of the widget recursively AS SHADOW. Since there are no shadows of a shadow
  # so we can skip the "just shadow" part, and we paint the widget as shadow.
  # If appliedShadow is NOT defined, then it means that we just have to paint the widget,
  # which might have a shadow. If it does have a shadow, then we first paint it
  # as shadow, then we paint it as non-shadow. If it doesn't have a shadow, then
  # we just paint it as non-shadow.

  fullPaintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->

    # THE BLAME for a paint that throws (world.paintingWidget, the widget the world's paint catch bans and
    # hides): mine while my full paint runs, my caller's again once it returns -- so what my content paint
    # draws after my children (the selection overlay) is blamed on me, never on my last child. An override of
    # this full paint that paints after super has, by then, had the blame given back to ITS caller, and takes
    # it for that paint itself, as ClippingWdgt does around its stroke and overlay. A throw leaves the
    # blame where it was, on the widget whose paint threw.
    blameBefore = world.paintingWidget
    world.paintingWidget = @

    # if there is a shadow "property" object
    # then first draw the shadow of the tree
    # If appliedShadow is defined, then we just want to paint the
    # content as shadow, so we skip this paragraph because we don't have
    # to paint a shadow for a shadow.
    # The shadow is painted only over the parts of the rect where it can still show: the content
    # pass below fills my opaque covered rect solid over it (_partsWhereMyShadowCanShow). None in my
    # own picture for my marks (WorldWdgt.paintingAPictureForMarksOf): that picture is my plane, and my
    # shadow lies outside it.
    if !appliedShadow? and @shadowInfo? and world.paintingAPictureForMarksOf isnt @
      for eachPart in @_partsWhereMyShadowCanShow aContext, clippingRectangle
        @_fullPaintIntoAreaOrBlitFromBackBufferJustShadow aContext, eachPart, @shadowInfo

    # draw the proper contents of the tree. Potentially, draw them faintly as shadow.
    if !@preliminaryCheckNothingToDraw clippingRectangle, aContext
      # Record last-painted bounds when drawing to the world canvas OR into a
      # TransformFrameWdgt island buffer (docs/plans/affine-transforms-plan.md §4.5): a
      # widget inside a non-identity island paints into the island's buffer (not the
      # world canvas), so without this its virtual last-painted snapshot would never
      # update and the flesh-out "source" (cleanup-of-old-position) rect would be
      # missing. world.paintingIntoIslandBuffer is undefined on every ordinary paint, so
      # this is byte-identical when the feature is dormant.
      if aContext == world.worldCanvasContext or world.paintingIntoIslandBuffer?
        @_recordDrawnAreaForNextDamageRects()
      @_fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow aContext, clippingRectangle, appliedShadow

    world.paintingWidget = blameBefore
    return


  # to draw the shadow, most of the times you have to draw the whole
  # of the contents, but with a darker/fainter color, and with
  # transparency.
  #
  # The only variant is that if a Panel if fully opaque, then the shadow is just
  # a rectangle, we don't need to draw anything inside the panel to
  # contribute to the shadow of the panel
  #
  # In this function the parameter "appliedShadow" MUST contain a shadow info.
  # This parameter will cause the whole widget to be painted recursively as shadow.
  _fullPaintIntoAreaOrBlitFromBackBufferJustShadow: (aContext, clippingRectangle, appliedShadow) ->
    # the culling rect moves OPPOSITE the paint (a pixel at P shows the shadow of content
    # at P − offset), as a VECTOR — any direction, any asymmetry. Rectangle.translateBy
    # takes ONE argument (Point or scalar): passing -x, -y here would silently degrade
    # the translate to a scalar of the x component, mis-culling asymmetric offsets.
    clippingRectangle = clippingRectangle.translateBy appliedShadow.offset.neg()

    if !@preliminaryCheckNothingToDraw clippingRectangle, aContext
      aContext.save()
      aContext.translate appliedShadow.offset.x * ceilPixelRatio, appliedShadow.offset.y * ceilPixelRatio

      @_fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow aContext, clippingRectangle, appliedShadow

      aContext.restore()
  

  # this just draws the tree of the widgets recursively, potentially "normally" or
  # potentially more faintly to draw a shadow.
  # The only variant is that the Panel
  # draws its background, then its contents AND THEN its stroke
  # (because otherwise its content would paint over its stroke)
  #   ⚠ LOCKSTEP: GlassBoxBottomWdgt overrides this body with a hand-copied one that paints its
  # children inside its rounded outline (the unrounded path is this body exactly). An edit here must
  # be mirrored there.
  _fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow: (aContext, clippingRectangle, appliedShadow) ->
    @paintIntoAreaOrBlitFromBackBuffer aContext, clippingRectangle, appliedShadow
    @children.forEach (child) ->
      child.fullPaintIntoAreaOrBlitFromBackBuffer aContext, clippingRectangle, appliedShadow
    @_paintOverlaysOverMySubtree aContext, clippingRectangle, appliedShadow

  # THE OVERLAYS I PAINT OVER MY WHOLE SUBTREE, as my last paint step and never in the shadow pass (an
  # overlay is no part of a silhouette): the editor-focus selection ring, when it is mine to draw
  # (_paintEditorSelectionOverlayIfSelected), then the highlights the world files under me as their painter
  # (_paintMyHighlights). Called at the tail of the base content-paint
  # (_fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow, and GlassBoxBottomWdgt's lockstep
  # copy of it), and by a clipping panel at the tail of its fullPaintIntoAreaOrBlitFromBackBuffer, after its
  # border re-draw, which itself runs after the children. A widget inside a turned island paints into the
  # island's buffer, so its overlays turn with it. None in a picture of a surface for its marks
  # (WorldWdgt.paintingAPictureForMarksOf): an overlay stands over the plane, no part of it.
  _paintOverlaysOverMySubtree: (aContext, clippingRectangle, appliedShadow) ->
    return if appliedShadow? or world.paintingAPictureForMarksOf?
    @_paintEditorSelectionOverlayIfSelected aContext, clippingRectangle
    @_paintMyHighlights aContext, clippingRectangle

  # The editor-focus SELECTION overlay, drawn AFTER my whole subtree so a CONTAINER's frame sits on top of
  # its children (at own-content level the children would hide it, leaving only a partial frame): the first
  # of the overlays I paint over my subtree (_paintOverlaysOverMySubtree). TransformFrameWdgt's non-identity
  # island renders children into its buffer where each draws its own, so a rotated island's selected
  # content warps for free. Only for the ONE selected widget (an O(1) check), so calculateKeyValues costs
  # nothing on the common path. Not for the selected widget whose ring a host paints either
  # (WorldWdgt.editorSelectionRingHost: a window in its page gutter, a viewport around its plane, a
  # panel round a mark on it): that ring lies outside my box, and drawing mine too would ring it twice.
  _paintEditorSelectionOverlayIfSelected: (aContext, clippingRectangle) ->
    return if !@_showsSelectionOverlay()
    return if world?.editorSelectionRingHost()? and world.isEditorSelected @
    [damageBox, sl, st, al, at, w, h] = @calculateKeyValues aContext, clippingRectangle
    return unless damageBox? and damageBox.isNotEmpty() and w >= 1 and h >= 1
    @_drawSelectionOverlay aContext, al, at, w, h

  # THE HIGHLIGHTS I PAINT (Highlight): the records the world files under me as their painter
  # (WorldWdgt.highlightRecordsPaintedBy), each over its box in my plane, in the order they were declared.
  # A highlight never leaves me: it is cut to what can show of me -- my box when I clip my children
  # (clipsAtRectangularBounds), my full bounds otherwise --, since my own repaint is the only damage that
  # clears it (noteHighlightsChanged) and it reaches no further. Within that, cut to the damage, at its
  # style's alpha, laid out the way the selection outline is (_drawSelectionOverlay): clipped in device
  # pixels, then in logical pixels with the origin moved to the record's box, in whatever context I am
  # painted into -- the world canvas, or the buffer of the transform island I stand in. One map read on the
  # common path, where I paint none.
  _paintMyHighlights: (aContext, clippingRectangle) ->
    records = world?.highlightRecordsPaintedBy @
    return unless records?
    whatCanShowOfMe = if @clipsAtRectangularBounds then @boundingBox() else @fullBounds()
    for record in records
      part = record.box.intersect(whatCanShowOfMe).intersect(clippingRectangle).round()
      continue if part.isEmpty()
      aContext.save()
      aContext.clipToRectangle part.left() * ceilPixelRatio, part.top() * ceilPixelRatio,
        part.width() * ceilPixelRatio, part.height() * ceilPixelRatio
      aContext.globalAlpha = record.style.alpha ? 1
      aContext.useLogicalPixelsUntilRestore()
      aContext.translate record.box.left(), record.box.top()
      Highlight.paintRecord aContext, record
      aContext.restore()
    return

  # PUBLIC notification -- the highlights the world files under me as their painter came, went or changed
  # (WorldWdgt._deriveHighlightRecords). They lie anywhere over my subtree, up to my full bounds, so I
  # invalidate my whole paint, here, in the method the world invokes on me (widget-citizenship point 2):
  # the world never reaches into my _fullChanged().
  noteHighlightsChanged: ->
    @_fullChanged()

  # ===== painting my children inside my ROUNDED outline =====
  # The shared paint of a widget that cuts its children to its rounded outline -- it answers
  # _roundedChildClipRadii: a rounded frame (FrameWdgt, its look's clip knob on), a tool cell
  # (GlassBoxBottomWdgt) -- so content laid flush into it cannot paint in the notches outside its
  # corners, where the pointer falls through to whatever lies behind it (Widget.isPointerTargetAt,
  # AM-I-UNCUT). Its outline is its appearance's (a BoxyAppearance: clipToOutline). Every caller has
  # checked that the damage meets its box.

  # Paint my children over the damaged part of me so that nothing of theirs shows outside my
  # rounded outline, paying for the rounded clip only where it can matter: away from my corner
  # squares my outline IS my box, so damage that reaches no square is painted exactly as the
  # rectangular clip paints it. Damage that reaches one is cut at the rows my corner squares end:
  # the rows between them -- for a large window, nearly all of it -- reach no square and are painted
  # the rectangular way too, and only the bands above and below them under the rounded clip. (On
  # SWCanvas the rounded clip is a canvas-sized bit mask that every fill and blit under it reads; the
  # engine builds it, and an opaque fill reads it, a byte at a time, so in one piece over a 1600x1000
  # window it costs the window's drag ~3% of its frame at dpr 1 and ~7% at dpr 2:
  # occlusion-culling.md §5b.)
  _paintChildrenInsideMyRoundedOutline: (aContext, damagedPartOfMe, appliedShadow, radii) ->
    area = damagedPartOfMe.round()
    if !@_areaReachesACornerSquare area, radii
      @_paintChildrenOver aContext, damagedPartOfMe, appliedShadow
      return
    clearOfMyCornersPart = area.intersect @_rowsClearOfMyCornerSquares radii
    # the guard is the same question again: rows clear of the squares reach none of them, unless the
    # squares overlap (a box too small for its own rounding), where every area clips
    if clearOfMyCornersPart.isEmpty() or @_areaReachesACornerSquare clearOfMyCornersPart, radii
      @_paintChildrenUnderMyOutlineClip aContext, area, appliedShadow
      return
    @_paintChildrenOver aContext, clearOfMyCornersPart, appliedShadow
    for eachBand in area.areasOutside clearOfMyCornersPart
      @_paintChildrenUnderMyOutlineClip aContext, eachBand, appliedShadow

  # The rows of my (rounded) box that no corner square reaches into, my whole width: below the top
  # squares, above the bottom ones. Empty when the squares leave no such row.
  _rowsClearOfMyCornerSquares: (radii) ->
    [topLeft, topRight, bottomRight, bottomLeft] = (Math.ceil radius for radius in radii)
    box = @boundingBox().round()
    new Rectangle box.left(), box.top() + Math.max(topLeft, topRight), box.right(), box.bottom() - Math.max(bottomRight, bottomLeft)

  # Does `area` (an integer rectangle inside my box) reach one of my corner SQUARES (r×r at a corner
  # of radius r, the only places my outline leaves my box)? Also true when two squares would overlap
  # (a box too small for its own rounding), so such a box always clips.
  _areaReachesACornerSquare: (area, radii) ->
    [topLeft, topRight, bottomRight, bottomLeft] = (Math.ceil radius for radius in radii)
    box = @boundingBox().round()
    left = box.left()
    top = box.top()
    right = box.right()
    bottom = box.bottom()
    squaresOverlap = (topLeft + topRight > box.width()) or (bottomLeft + bottomRight > box.width()) or
      (topLeft + bottomLeft > box.height()) or (topRight + bottomRight > box.height())
    return true if squaresOverlap
    squares = [
      new Rectangle left, top, left + topLeft, top + topLeft
      new Rectangle right - topRight, top, right, top + topRight
      new Rectangle right - bottomRight, bottom - bottomRight, right, bottom
      new Rectangle left, bottom - bottomLeft, left + bottomLeft, bottom
    ]
    squares.some (square) -> area.intersect(square).isNotEmpty()

  # Paint my children over `rectangle`, which goes down as the clipping rectangle each child honours,
  # cut to the clip that child shows through where I answer it (ClippingWdgt._clipThroughForChild, the
  # question the clip-through walk asks too: a window's content paints only inside the box the window
  # gives it). A panel paints the selection ring it hosts for a mark on it among them too (PanelWdgt).
  _paintChildrenOver: (aContext, rectangle, appliedShadow) ->
    @children.forEach (child) =>
      child.fullPaintIntoAreaOrBlitFromBackBuffer aContext, (@_clipThroughForChild?(rectangle, child) ? rectangle), appliedShadow

  # Paint my children over `rectangle` with the context clipped to it AND to my outline: the
  # rectangle in the context's device pixels (the space every appearance scope clips in), my outline
  # traced by my appearance under the same matrix its own fill is traced under.
  _paintChildrenUnderMyOutlineClip: (aContext, rectangle, appliedShadow) ->
    aContext.save()
    aContext.clipToRectangle rectangle.left() * ceilPixelRatio, rectangle.top() * ceilPixelRatio, rectangle.width() * ceilPixelRatio, rectangle.height() * ceilPixelRatio
    @appearance.clipToOutline aContext
    @_paintChildrenOver aContext, rectangle, appliedShadow
    aContext.restore()

  # ===== the box an overlay laid over me frames, and the corners it follows =====
  # THE BOX I PRESENT TO AN OVERLAY laid over me -- the hover wash a menu row standing for me lays
  # (WorldWdgt._deriveHighlightRecords), the drag's outline round me as a target or as one that declines the
  # drop, the lock badge at that outline's corner (WorldWdgt.addDragAffordanceWidgets), the outline
  # round a window its grip would resize (FrameGripWdgt), and the dev label naming my output pins
  # (PinoutsOverlay.reconcile): what shows of me, in my bounds' coordinates. A viewport keeping a
  # margin presents its plane box (ViewportWdgt).
  boxPresentedToOverlays: ->
    @clippedThroughBounds()

  # The per-corner radii [topLeft, topRight, bottomRight, bottomLeft] of the rounded outline my BODY
  # is painted in, or undefined when it is square: my appearance's outlineCornerRadii (a rounded
  # box's -- a window's, a card's, a menu's, a button's --, a text field's well, a magnet's, a
  # stadium's). A widget that paints its own rounded body answers it itself (a text dressed as a
  # document item, StringWdgt). Only cornerRadiiFollowingMyOutline below reads it, for a ring or a
  # wash laid over me; it clips nothing (a widget cutting its children to a rounded outline says so
  # with _roundedChildClipRadii, a separate answer).
  _outlineCornerRadii: ->
    @appearance?.outlineCornerRadii?()

  # The per-corner radii [topLeft, topRight, bottomRight, bottomLeft] a box `aBox` laid over me (in my
  # plane, inside my bounds) takes to follow the rounded corners I SHOW: my own outline's
  # (_outlineCornerRadii, above) and those of each ancestor that cuts its children to a rounded
  # outline (_roundedChildClipRadii -- a window's contents show the window's corners). A rounded
  # corner of radius r reaches the box's matching corner when that corner lies dx, dy in from it with
  # both under r, and the box's corner then takes the concentric radius r - max(dx, dy), the way a
  # frame's strip rounds at the body radius less the border (visual-design-system §4.7); a corner
  # nothing rounded reaches is square (0). An ancestor is read in my plane, carried across the scroll
  # translations between us; the walk stops at my innermost non-identity island, past which a rounded
  # corner is turned or scaled, so it is none of my box's. Three surfaces ask it, so each follows
  # the corners its target shows: the drag's drop outline and the dock band (WorldWdgt._deriveHighlightRecords),
  # the hover wash (the same derive), and the
  # editor-focus selection outline a selected widget draws over itself (_drawSelectionOverlay).
  cornerRadiiFollowingMyOutline: (aBox) ->
    radii = [0, 0, 0, 0]
    island = @_enclosingNonIdentityIsland()
    # the offset that carries a point of the plane `shape`'s box lies in into my plane
    shapePlaneToMine = Point.ZERO
    previous = undefined
    shape = @
    while shape? and shape isnt island
      if previous? and (translation = shape.scrollTranslationOfChild?(previous))?
        shapePlaneToMine = shapePlaneToMine.subtract translation
      shapeRadii = if shape is @ then @_outlineCornerRadii() else shape._roundedChildClipRadii?()
      if shapeRadii?
        # the box in the shape's own frame (its origin at the shape's top-left), carried out of my
        # plane into the shape's ...
        boxInShape = aBox.translateBy shape.position().add(shapePlaneToMine).neg()
        # ... where how far in from each of the shape's corners the box's matching corner lies,
        # along x and y, reads straight off it
        rightInset = shape.width() - boxInShape.right()
        bottomInset = shape.height() - boxInShape.bottom()
        insets = [
          [boxInShape.left(), boxInShape.top()]
          [rightInset, boxInShape.top()]
          [rightInset, bottomInset]
          [boxInShape.left(), bottomInset]
        ]
        for [dx, dy], corner in insets
          inset = Math.max dx, dy
          if Math.min(dx, dy) >= 0 and inset < shapeRadii[corner]
            radii[corner] = Math.max radii[corner], shapeRadii[corner] - inset
      previous = shape
      shape = shape.parent
    radii

  #: visibility

  # ... when you want to hide something
  # but you don't want to generate any
  # damage rectangles
  __hide: ->
    if !@isVisible
      return
    @isVisible = false
    WorldWdgt.noteVisibilityOrCollapseChange()

  # I stop showing and keep my place: the dev menu's "Hide". Read back by isVisible. My holder hears it
  # (_reactToChildShownOrHidden, asked through ?()): what it keeps beside me may follow my showing (an
  # item's grip on a document's page, DocumentViewportWdgt), and a hide moves no layout that would tell it.
  # scripting API
  hide: ->
    if !@isVisible
      return

    @__hide()

    @_fullChangedIncludingShadowOwner()
    @parent?._reactToChildShownOrHidden? @


  # I show again: a hidden widget's way back, which no product menu offers (only the dev tools). Read back by
  # isVisible. My holder hears it, as it hears my hide.
  # scripting API
  show: ->
    if @isVisible
      return
    if @visibleBasedOnIsVisibleProperty() == true
      return
    @isVisible = true
    WorldWdgt.noteVisibilityOrCollapseChange()

    @_fullChangedIncludingShadowOwner()
    @parent?._reactToChildShownOrHidden? @
  
  toggleVisibility: ->
    @isVisible = not @isVisible
    WorldWdgt.noteVisibilityOrCollapseChange()
    @_fullChangedIncludingShadowOwner()

  # SELF-SETTLE (single-mutation tier). _beforeChildCollapsed now tears down the bar buttons through the
  # NON-settling core (_destroyNoSettle), and _reactToChildCollapsed re-fits via immediate mutators + _reFitContainer, so
  # _collapseNoSettle reaches no public setter. Anchored on (@parent ? @) (the container that re-lays-out).
  # THIN wrapper: the already-collapsed guard lives in the core (check-layering [H]), not before the settle.
  collapse: ->
    @_settleLayoutsAfter => @_collapseNoSettle()

  _collapseNoSettle: ->
    # IDEMPOTENT -- the SOLE collapse guard (the public collapse() is a thin settle wrapper). A direct caller --
    # a layout pass that decides collapse by width (FrameWdgt._positionAndResizeChildren)
    # -- may collapse a NOT-yet-collapsed child MID-PASS (e.g. the FIRST
    # layout of an under-construction window, now that orphan construction settles -- see
    # docs/archive/orphan-settledness-plan.md), so the re-layout the collapse schedules goes through the PHASE-VALVE
    # (in-pass -> the no-climb __markForRelayout; off-pass -> _invalidateLayout), exactly like the re-fit seam
    # _reFitContainer -- never a bare _invalidateLayout, which THROWS mid-pass. The no-op-when-already-collapsed
    # guard still short-circuits the common repeat call.
    return if @collapsed
    @parent?._beforeChildCollapsed? @
    @collapsed = true
    WorldWdgt.noteVisibilityOrCollapseChange()
    @_scheduleRelayoutRespectingPhase()
    @_fullChangedIncludingShadowOwner()
    @parent?._reactToChildCollapsed? @

  # SELF-SETTLE (single-mutation tier). _beforeChildUnCollapsed re-creates the bar buttons through the
  # NON-settling core (createAndAdd* -> @_addNoSettle; the button constructors add their innards on ORPHANS,
  # exempt from the flush-throw), and _reactToChildUnCollapsed re-fits via immediate mutators, so _unCollapseNoSettle reaches
  # no public setter. Anchored on @ (the canonical wrap; the global flush re-lays-out the container).
  # THIN wrapper: the guard lives in the core (check-layering [H]), not before the settle.
  unCollapse: ->
    @_settleLayoutsAfter => @_unCollapseNoSettle()

  _unCollapseNoSettle: ->
    # IDEMPOTENT -- the SOLE unCollapse guard (the public unCollapse() is a thin settle wrapper). See
    # _collapseNoSettle for why a direct layout-pass caller needs the no-op (avoid re-running the hooks
    # mid-pass) AND why the re-layout goes through the PHASE-VALVE (in-pass -> the no-climb
    # __markForRelayout; off-pass -> _invalidateLayout): a bare _invalidateLayout THROWS mid-pass, which a
    # width-driven uncollapse during the FIRST layout of an under-construction window now hits (orphan
    # construction settles -- see docs/archive/orphan-settledness-plan.md), exactly symmetric to _collapseNoSettle.
    # Guard on @collapsed -- this widget's OWN collapse flag. The redundant `return if !@isInCollapsedSubtree()`
    # was REMOVED: isInCollapsedSubtree() is the RECURSIVE self-or-ancestor query, and once @collapsed is true
    # it necessarily returns true, so that second guard was DEAD code.
    return if !@collapsed
    @parent?._beforeChildUnCollapsed? @
    @collapsed = false
    WorldWdgt.noteVisibilityOrCollapseChange()
    @_scheduleRelayoutRespectingPhase()
    @_fullChangedIncludingShadowOwner()
    @parent?._reactToChildUnCollapsed? @

  
  SLOWisInCollapsedSubtree: ->
    if @collapsed
      return true
    if @parent?
      return @parent.SLOWisInCollapsedSubtree()
    return false

  # Cached on visibilityVersion, exactly like visibleBasedOnIsVisibleProperty: the only
  # two @collapsed writes (collapse/unCollapse cores) bump it, and a reparent bumps it
  # via noteStructureChange -- so the stamp invalidates in exactly the situations the
  # walk's inputs can change, and moves never touch it (no empty-hand interaction).
  # Measured before caching (2026-07-03): 310k node-visits / ~149 ms in one menu-hover
  # test -- an uncached O(depth) walk on every hit-test / damage-rect guard.
  isInCollapsedSubtree: ->
    if @checkIsInCollapsedSubtreeCache == WorldWdgt.visibilityVersion
      result = @cachedIsInCollapsedSubtree
    else
      if @collapsed
        result = true
      else if @parent?
        result = @parent.isInCollapsedSubtree()
      else
        result = false
      @checkIsInCollapsedSubtreeCache = WorldWdgt.visibilityVersion
      @cachedIsInCollapsedSubtree = result

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "isInCollapsedSubtree", result, @SLOWisInCollapsedSubtree()

    return result
  
  #: structure

  # Take me off my parent, settled: the removal marks my parent's layout while I am still attached, so
  # the one settle round it re-lays my parent out now rather than at the end of the cycle.
  removeFromTree: ->
    @_settleLayoutsAfter => @_removeFromTreeNoSettle()

  _removeFromTreeNoSettle: ->
    # FREEFLOATING-skip centralized in _invalidateLayout(triggeringChild): pass @ so the parent skips
    # when I'm freefloating -- removing a freefloating child doesn't change the parent's layout.
    @parent?._invalidateLayout(@)
    @__breakMoveResizeCaches()
    WorldWdgt.noteStructureChange()
    # invalidate BEFORE the detach (same order as the destroy path): the shadow-owner walk
    # needs the parent chain, which removeChild severs.
    @_fullChangedIncludingShadowOwner()
    @parent.removeChild @

  #: printing

  # My name in the product's own words: window titles, inspector and console titles, the drag-embed
  # hint, the shortcut auto-namer, the name a saved file gets, the rows that name me (rowName).
  #   DERIVED from my class name, because a name every class has to REMEMBER to write is a name most
  # of them do not write — 200 of 267 widget classes carry no override, and the flat `"generic
  # widget"` this replaces was what all 200 of them called themselves, in title bars and file names
  # alike. Deriving makes the default TRUE instead of merely present, and an override an editorial
  # improvement rather than the only way to avoid a lie.
  #   Lowercase words, because that is what every consumer wants: they drop it into a sentence ("drop
  # it into the …?"), or follow a dash with it ("Inspector — analog clock", "Console —
  # rectangle"); a title that STARTS with it capitalises it at display, never here. Override when the
  # derivation reads wrong — a programmer's word ("string", "viewport"), an inherited name that is
  # not mine ("circle-box" on a slider's knob), an acronym or a proper name lowercased ("usa",
  # "fizzygum") — or when the thing has a NAME of its own rather than a description — "Desktop",
  # "Bin", "Fizzytiles", "Docs Maker" — which keeps its capitals.
  # The BASE answer, derived from the class name; ~50 classes override this to state their own
  # (and some to ask a collaborator — a transform frame answers its sole content's name). The
  # derivation itself lives in Utils because it is not a widget question: an inspector is
  # handed values that are not widgets at all, and a number cannot carry a method to ask. Widgets
  # answer through THIS method, arbitrary values through `Utils.colloquialNameOf`.
  colloquialName: ->
    Utils.derivedColloquialName @

  # ── MY NAME ON A ROW THAT NAMES ME ───────────────────────────────────────────────────────────
  # The rows that stand for a widget — a hierarchy menu's, the "new parent", "target" and "bind
  # with" choosers', a controller's wire rows — read its HUMAN name: my colloquialName, its first
  # character capitalised for the row ("Rectangle", "Window", "Desktop"), on one line. Never my
  # class name, never my instance number. The stored colloquialName keeps the lowercase words a
  # sentence uses.
  #   Two rows of one menu that would read alike are told apart by the menu that builds them, all
  # its rows at once (CommandPanelWdgt.rowLabelsNaming): first by distinguishedRowName, then, where
  # they still read alike, by a number in row order ("Rectangle", "Rectangle 2"). So the common row
  # is the bare name, and a detail shows only where it tells two rows apart.
  rowName: ->
    StringWdgt.inDisplayCase (@_oneLineStartOf @colloquialName(), 50), "sentence"

  # My row name with the DETAIL that tells me from another widget of my kind, when my kind has
  # one (_rowNameDistinction) — a text by its start, a window by its title, quoted in STRAIGHT
  # quotes (the font atlases carry no curly ones): 'Text "Hello world"', 'Window "Docs Maker"'.
  # The detail is cut to its first 20 characters. My plain rowName when my kind has no detail.
  distinguishedRowName: ->
    detail = @_rowNameDistinction()
    return @rowName() unless detail?
    @rowName() + " \"" + (@_oneLineStartOf detail, 20) + "\""

  # What tells me from another widget of my kind on a row, as plain text, or undefined when my kind
  # has nothing to tell (the common case). A text answers what it shows, a window its title
  # (StringWdgt, FrameWdgt).
  _rowNameDistinction: ->
    undefined

  # A text as one line of at most maxLength characters: every run of newlines, tabs and spaces
  # becomes ONE space (a row never draws a "↵", which no font atlas carries), the ends are trimmed,
  # and a longer text is cut and ends in "…".
  _oneLineStartOf: (text, maxLength) ->
    oneLine = text.replace(/\s+/g, " ").trim()
    return oneLine if oneLine.length <= maxLength
    oneLine.slice(0, maxLength).trimEnd() + "…"

  #: shortcuts

  representativeIcon: ->
    new WidgetIconWdgt

  # THE PICTURE ON A SHORTCUT TO ME (ShortcutWdgt._defaultInnerIcon), before the arrow an alias wears over it:
  # my representative icon on the document page. A folder's and a script's window answer their own icon bare.
  artOfMyShortcut: ->
    new GenericObjectIconWdgt @representativeIcon()

  # A PRESS ON A SHORTCUT TO ME (ShortcutWdgt._activateMyTile): I come up beside it. A script's window runs its
  # script instead.
  shortcutPressed: (shortcut) ->
    shortcut.bringUpReferencedWidget()

  # Swap me for a PointerWdgt pointing at me. PointerWdgt is an experimental family that ships
  # only in the full build, so this is inert without it — the two entry points (the "make
  # pointer" demo menu item and PointerWdgt's own restore) are absent there too.
  createPointerWdgt: ->
    return unless PointerWdgt?
    # a widget with no parent has nowhere to BE replaced, and the add below would throw on it
    return unless @parent?
    myPosition = @positionAmongSiblings()
    widgetToAdd = new PointerWdgt @
    @parent.add widgetToAdd, atIndex: myPosition
    # where it stands free it takes my place and a pointer's size; where my holder lays out what it holds (a window's
    # content, a stack's element) it takes the place the layout gives it, which a program cannot set
    # (_whyAProgramCannotPlaceMe: the geometry setters refuse there)
    widgetToAdd.setBounds @position(), new Point 150, 20  if widgetToAdd.isFreeFloating()
    # ⚠ A container may EVICT me as part of accepting my replacement, in which case the add above
    # has ALREADY done the removal half of this swap and I am parentless: a FrameWdgt holds exactly
    # ONE content widget and swaps it (FrameWdgt._addNoSettle -- `@removeChild @contents`), so a
    # receiver that IS a window's content reaches this line already detached. Adding is NOT
    # universally additive, and a caller that swaps has to say which half of the swap it still owes.
    #   Asking the container to do the whole swap (`@parent.replaceChild @, widgetToAdd`) is the
    # tidier shape and deliberately NOT built: it would be a container protocol with exactly one
    # caller. Introduce it with the SECOND one.
    @removeFromTree() if @parent?

  # THE MENU ADAPTER for the "Create shortcut" item — the shape shared with
  # PanelWdgt.makeFolderFromMenu and CommandCatalog.performFromMenu. ButtonWdgt dispatches a FIXED
  # 4-slot convention (`@target[@action].call @target, theButton, subject, arg1, arg2`), so a menu item
  # carrying no arguments of its own still arrives with WIDGETS in the leading slots. Keeping the
  # adapter separate from the verb is what lets createReference take the parameters IT wants: a menu
  # click means "a shortcut to me, on the desktop, auto-named", which is exactly the no-argument call.
  # ⚠ Point menu items and triggers at THIS, never at createReference: the verb has no defence of its
  # own, and the three overrides of it that would each need one are the reason to have an adapter here.
  createReferenceFromMenu: ->
    @createReference()

  # PUBLIC self-settling entry (double-clicks, the menu adapter above, macro/user code). The
  # NON-settling core _createReferenceNoSettle is what a drop recipient calls (it runs inside the
  # drop's settle, so a public add/setExtent would re-enter the flush guard and throw under the
  # single-mutation tier).
  # ⚠ ORDER — the place leads because every caller supplies one while the name is usually left to
  # untitledNamingService; with the name in front, the two drop recipients have to skip a slot to
  # reach the place they care about (R3's hole test, whose remedy for a two-slot list is this
  # reorder rather than an options bag). The whole family shares the one order.
  # opts.representsContents — THE ARROW CONTRACT declaration (reference-widgets plan §4.4),
  # threaded to the shortcut's constructor: the FILING paths (createReferenceAndClose,
  # PanelWdgt.makeFolder) pass true (the icon left behind IS the widget's primary
  # representation — bare art, deep copy), while this default — the deliberate
  # "Create shortcut" alias — stays a reference (arrow badge, shallow copy).
  # A program's "Create shortcut": ANSWERS THE SHORTCUT, the one made, or the one to me already standing in
  # `placeToDropItIn` (a second is never made there). A folder's window answers its own (FolderWindowWdgt).
  # scripting API
  createReference: (placeToDropItIn = world, referenceName, opts = {}) ->
    @_settleLayoutsAfter => @_createReferenceNoSettle placeToDropItIn, referenceName, opts

  # The COMPLETE createReference minus the settle. add -> _addNoSettle and setExtent -> _applyExtent
  # (the shortcut is freshly added freefloating, so the immediate raw size is byte-identical to the
  # deferred desired-extent path). Into an ICON GRID -- the desktop, a folder's panel -- the
  # shortcut then takes the grid's next free slot (IconGridPanelWdgt._placeIconInNextFreeSlotNoSettle),
  # at the standard desktop-icon extent: the slot the public add gives the icons of the other
  # creation paths (FolderWindowWdgt.createReference, PanelWdgt.makeFolder). That holds
  # for every caller of this core: "Create shortcut", a filing (_createReferenceAndCloseNoSettle --
  # a window closed to the desktop or into a folder, the save prompt's OK) and a widget dropped onto
  # a folder's icon or into its open window. Anywhere else the shortcut stays where the add put it.
  _createReferenceNoSettle: (placeToDropItIn = world, referenceName, opts = {}) ->
    # don't create new reference if it exists already: that one is the answer
    for w in placeToDropItIn.children
      if w.isShortcutTo?(@)
        return w

    widgetToAdd = @_buildShortcutWidget referenceName, opts
    placeToDropItIn._addNoSettle widgetToAdd
    widgetToAdd._applyExtent WidgetHolderWithCaptionWdgt.standardDesktopIconExtent()
    # an icon grid's own capability: only the desktop and a folder's panel answer it
    placeToDropItIn._placeIconInNextFreeSlotNoSettle? widgetToAdd
    # public-call-sanctioned: bringToForeground is the heavily-public z-order verb (macros/user
    # code drive it) — settle-free, consciously reused by this core.
    @bringToForeground()
    widgetToAdd

  # THE ONE BUILDER of a shortcut to me, on every creation path: the menu's "Create shortcut", a
  # folder-drop filing, the save-close prompt and a new folder (PanelWdgt.makeFolder). What the shortcut shows
  # and does it asks me (artOfMyShortcut, shortcutPressed and the rest: ShortcutWdgt's header). The callers
  # place and size what this returns.
  _buildShortcutWidget: (referenceName, opts) ->
    new ShortcutWdgt @, referenceName, representsContents: opts.representsContents

  # PUBLIC self-settling entry; _createReferenceAndCloseNoSettle is the core a drop recipient calls
  # (FolderPanelWdgt._reactToChildDropped and FolderWindowWdgt._fileDropOnMyShortcutNoSettle, inside the
  # drop's settle).
  # This is a FILING ritual (the SaveShortcutPromptWdgt "OK" path routes here too), so the icon
  # left behind declares content — no arrow, deep copy — per the arrow contract (plan §4.4).
  createReferenceAndClose: (placeToDropItIn = world, referenceName) ->
    @_settleLayoutsAfter => @_createReferenceAndCloseNoSettle placeToDropItIn, referenceName

  _createReferenceAndCloseNoSettle: (placeToDropItIn = world, referenceName) ->
    shortcut = @_createReferenceNoSettle placeToDropItIn, referenceName, representsContents: true
    # the reference just created (or already existing -- the create dedups)
    # keeps me reachable, so file straight to the SHELF
    @_closeNoSettle world.shelfWdgt
    shortcut

  #: drawing
  # Fixes https://github.com/jmoenig/morphic.js/issues/7
  # and https://github.com/davidedc/Fizzygum/issues/160
  #
  # EVERY parameter is optional and no caller supplies them all, so there is no positional head
  # and they all ride opts (R3, docs/architecture/constructor-and-parameter-conventions.md):
  #   bounds      the region to image; absent means my own fullBounds, grown to cover any shadow
  #   noShadow    image me with my shadow suppressed — wins over forceShadow if both are set
  #   forceShadow give me the standard float-drag shadow for the shot if I have none of my own and cast one (castsShadow)
  fullImage: (opts = {}) ->
    bounds = opts.bounds
    noShadow = opts.noShadow ? false
    forceShadow = opts.forceShadow ? false

    shadowHadBeenReplacedOrAdded = false

    if noShadow
      originalShadow = @shadowInfo
      @shadowInfo = ShadowInfo.noShadow()
      shadowHadBeenReplacedOrAdded = true
    else if forceShadow and !@hasShadow() and @castsShadow()
      # in this case originalShadow is undefined
      # because the widget has no shadow
      # and the widget will get undefined shadow back
      # again at the end of this method
      originalShadow = undefined
      @shadowInfo = new ShadowInfo WorldWdgt.theme.desktopShadowOffset, WorldWdgt.theme.desktopShadowAlpha
      shadowHadBeenReplacedOrAdded = true


    if !bounds?
      bounds = @fullBounds()
      # if we do want the shadow, and there is one, then
      # we have to consider bigger bounds for the full widget — the union of the
      # content and the content translated by the offset (the imaging twin of
      # drawnAreaAround's union, deliberately WITHOUT its expandBy(1) AA margin:
      # fullImage never included one, which keeps positive-offset images byte-identical).
      # A corner-ward growBy would SHRINK the canvas for a negative offset component
      # and clip the widget; the union covers any offset direction, and the
      # -bounds.origin ctx translate below places an up-left extension correctly.
      if !noShadow and @hasShadow()
        bounds = bounds.merge bounds.translateBy @shadowInfo.offset


    img = HTMLCanvasElement.createOfPhysicalDimensions bounds.extent().scaleBy ceilPixelRatio
    ctx = img.getContext "2d"
    # ctx.useLogicalPixelsUntilRestore()
    # we are going to draw this widget and its children into "img".
    # note that the children are not necessarily geometrically
    # contained in the widget (in which case it would be ok to
    # translate the context so that the origin of *this* widget is
    # at the top-left of the "img" canvas).
    # Hence we have to translate the context
    # so that the origin of the entire bounds is at the
    # very top-left of the "img" canvas.
    ctx.translate -bounds.origin.x * ceilPixelRatio , -bounds.origin.y * ceilPixelRatio
    # A paint that throws leaves me as I was: the shadow I wore for the shot goes back either way, so the
    # throw reaches my caller (its catch reports it as a paint error: ActivePointerWdgt._wouldBakeColdText)
    # with nothing of the shot left on me. The blame for it stays where the throw left it, on the widget whose
    # paint threw (Widget.fullPaintIntoAreaOrBlitFromBackBuffer), which is what that report bans.
    try
      @fullPaintIntoAreaOrBlitFromBackBuffer ctx, bounds
    finally
      @shadowInfo = originalShadow  if shadowHadBeenReplacedOrAdded

    img

  # THE SHADOW I CAST, given me as I am added to the world, and by the hand as it carries me; none for a
  # widget that never casts one (castsShadow)
  addShadow: (offset = WorldWdgt.theme.desktopShadowOffset, alpha = WorldWdgt.theme.desktopShadowAlpha) ->
    return unless @castsShadow()
    @__addShadow offset, alpha
    @_fullChanged()

  __addShadow: (offset, alpha) ->
    @shadowInfo = new ShadowInfo offset, alpha
  
  hasShadow: ->
    @shadowInfo?
  
  removeShadow: ->
    if @hasShadow()
      @shadowInfo = undefined
      @_fullChanged()

  # The rect my paint touches, in MY OWN plane, when my content occupies aRect: the content,
  # its shadow (exactly the content translated by the offset — a union, not a scalar growth,
  # so ANY offset direction is covered and an asymmetric offset costs no overdraw on its
  # short axis), and 1 px of AA fringe. Without a shadow: aRect itself, and an empty aRect,
  # which shows nothing, casts no shadow. A widget that paints, or has painted for it, more
  # at its place adds it here (MarkWdgt: the selection ring its holder paints round it). The
  # damage machinery applies this IN MY OWN PLANE, BEFORE mapping to screen — my plane is
  # where the shadow paints, so an ancestor island's map then composes scale AND rotation
  # over it exactly (a post-map grow cannot: rotation turns the offset's screen direction,
  # scale multiplies it). Consumed by the flesh-out DESTINATION lanes and my own
  # painted-footprint record (_recordDrawnAreaForNextDamageRects); the flesh-out SOURCE lanes
  # need no shadow term because that record is already shadow-inclusive — adding one there
  # would double-cover and hide a record-time regression from the fixtures. (The shadow
  # PAINTER is equally direction-agnostic — the cull and ctx translates are vectors — so this
  # rect is exact for any offset.)
  drawnAreaAround: (aRect) ->
    return aRect if !@shadowInfo? or aRect.isEmpty()
    (aRect.merge aRect.translateBy @shadowInfo.offset).expandBy 1



  #: drawing
  _changed: ->
    # dropped while a _repaintAsOneUnit block is open: the unit's owner issues
    # the one covering mark at close, so per-child marks inside it would only
    # proliferate redundant damage rects. Each drop is COUNTED (monotonic, on
    # the world) so the closing unit can tell a vacuous body from one that
    # tried to mark — see _repaintAsOneUnit's skip condition.
    if world._damageSuppressionDepth > 0
      world._suppressedMarkAttempts++
      return

    # you could check directly if it's in the array
    # but we use a flag because it's faster.
    if !@paintBoundsMaybeChanged
      # if we already issued a fullChanged on this widget
      # then there is no point issuing a change too.
      if !@fullPaintBoundsMaybeChanged
        world.widgetsWithMaybeChangedPaintBounds.push @
        @paintBoundsMaybeChanged = true

  # to actually make sure if a widget has changed
  # position, you need to check it and all its
  # parents.
  # See comment on the fullPaintBoundsMaybeChanged
  # property above for more info.
  hasMaybeChangedPaintBounds: ->
    if @fullPaintBoundsMaybeChanged or @paintBoundsMaybeChanged
      return true
    else
      if @parent?
        return @parent.hasMaybeChangedPaintBounds()
      else
        return false
  
  # See comment on the fullPaintBoundsMaybeChanged
  # property above for more info.
  _fullChanged: ->
    # (on the suppression depth and the attempt count see the note in `_changed` above)
    if world._damageSuppressionDepth > 0
      world._suppressedMarkAttempts++
      return
    # check if we already issued a fullChanged on this widget
    if !@fullPaintBoundsMaybeChanged
      world.widgetsWithMaybeChangedFullPaintBounds.push @
      @fullPaintBoundsMaybeChanged = true

  # fullChanged, but shadow-aware: if I contribute to an ancestor's shadow, the repaint
  # must start from the first parent OWNING that shadow (breaking only my own rect would
  # leave its stale shadow on screen), so walk up to it. A bare @_fullChanged needs this
  # walk iff the operation changes what the subtree CONTRIBUTES to an ancestor-owned
  # silhouette (appear/disappear/shape) — a move erases via the recorded shadow-inclusive
  # footprint, z-order cannot change the opacity union, and add/removeShadow's receiver
  # IS the owner, so those stay bare. Used by the appear/disappear structural verbs
  # (destroy/hide/show/toggleVisibility/removeFromTree/collapse/uncollapse/add).
  _fullChangedIncludingShadowOwner: ->
    firstParentOwningMyShadow = @_firstParentOwningMyShadow()
    if firstParentOwningMyShadow?
      # cross-invalidation-sanctioned: shadow plumbing — the repaint must start from the
      # ancestor OWNING my shadow, or its stale shadow stays on screen
      firstParentOwningMyShadow._fullChanged()
    else
      @_fullChanged()

  # Run fn (a bulk child-positioning pass) with per-widget damage recording
  # suspended, then mark ME as the one damage unit covering everything fn did:
  # my box bounds every child the pass placed, so ONE owner rect replaces N
  # child rects at flush. Suspension nests: an inner unit's cover fires under
  # the outer depth and is dropped, and the outer owner's box covers it. The
  # restore AND the cover sit in `finally` — neither an early return nor a
  # throwing _reLayout can leak the depth or lose the covering repaint.
  # The cover is SKIPPED when provably vacuous: fn completed and not one
  # suppressed mark was attempted inside the unit — nothing the marking tiers
  # (_apply*/_reLayout) can see changed (an unchanged-bounds re-lay is all
  # identity no-ops), so the cover would only repaint identical pixels.
  # Nesting stays sound: an inner unit that saw attempts fires its cover
  # SUPPRESSED, which itself counts as an attempt, so the outer unit sees the
  # advancement; an inner unit with zero attempts contributes none. On an
  # exception the work fn did is unknown — cover unconditionally.
  _repaintAsOneUnit: (fn) ->
    attemptsAtOpen = world._suppressedMarkAttempts
    completed = false
    world._damageSuppressionDepth++
    try
      fn()
      completed = true
    finally
      world._damageSuppressionDepth--
      if !completed or world._suppressedMarkAttempts isnt attemptsAtOpen
        @_fullChanged()

  #: structure

  # Hierarchy/bounds change methods come in tiers (see
  # docs/architecture/layering-naming-convention.md): public self-settling setters at the top,
  # then the `_<name>NoSettle` cores and the `_apply*`/`_apply*Base` corners the
  # re-layout routines use, down to the `__commit*` leaves that trigger no
  # orchestration. (The old "silent"/"raw" method families were renamed away
  # 2026-07-02.)
  #
  # It's important that lower-level functions don't ever call the higher-level
  # functions, as that's architecturally incorrect and can cause infinite loops in
  # the invocations.

  _reactToBeingAdded: (whereTo, beingDropped) ->
    @_reLayoutSelf()

  # THE DATAFLOW EDGES I BRING AS I JOIN THE WORLD, asked of every widget of a joining subtree
  # (_addNoSettle): my wires', where I hold any (Wiring.declareEdges: the forward edges and a tracking
  # wire's opposite one). A widget whose edges come from more than its wires adds its own
  # (CalculatingPatchNodeWdgt: its formula's).
  _declareDataflowEdges: ->
    @wiring().declareEdges()  if @wires?
    return

  # _addNoSettle (NOT add): these run from _addOrRemoveAdders during a layout pass, so a
  # self-settle would re-enter the flush guard; for the other caller
  # (showResizeAndMoveHandlesAndLayoutAdjusters, a menu action) it is byte-identical
  # because the frame settles anyway.
  # The index is the whole point of these two -- they compute it from MY own slot -- so they take
  # only the add family's other option, spelled the same way it is spelled on add().
  addAsSiblingAfterMe: (aWdgt, opts = {}) ->
    myPosition = @positionAmongSiblings()
    @parent._addNoSettle aWdgt, atIndex: (myPosition + 1), layoutSpec: opts.layoutSpec

  addAsSiblingBeforeMe: (aWdgt, opts = {}) ->
    myPosition = @positionAmongSiblings()
    @parent._addNoSettle aWdgt, atIndex: myPosition, layoutSpec: opts.layoutSpec

  #: layout

  # The layoutSpec a widget takes when added with NO explicit one -- the default for add() / _addNoSettle()'s
  # layoutSpec option. Plain widgets are free-floating; a widget with an intrinsic placement overrides this
  # so a caller can write the uniform `parent.add child` (no spec at the call site) and still get the right
  # attachment. The destination is passed so the placement can depend on it (e.g. a HandleWdgt corner-attaches
  # only to the very widget it resizes -- its @target -- and is free-floating on the world / hand otherwise).
  defaultLayoutSpecWhenAddedTo: (destination) ->
    undefined

  #: structure

  # ===== structural add =====
  # add() is the PUBLIC self-settling entry: it links the widget in through the private,
  # NON-settling _addNoSettle and then flushes layouts once (_settleLayoutsAfter), so a
  # top-level caller (app / macro / event handler) is left with a consistent world -- no manual
  # settle/yield. _addNoSettle is the COMPLETE add minus the settle (shadow management + structural
  # link-in + the fractional-record seed enqueue); add() is just the settle-wrap over it. Callers that
  # run INSIDE a layout pass (_reLayout / _reLayoutSelf), build their own innards during
  # construction, or tear down / re-home from a private chain call _addNoSettle DIRECTLY (it does not
  # settle, so it neither re-enters the flush guard nor triggers a redundant relayout). They are
  # byte-identical to going through add(): for a fresh non-world child the shadow step is a no-op
  # removeShadow. See docs/archive/deferred-layout-refit-and-add-design.md (D3).
  # No default for layoutSpec here on purpose: _addNoSettle is the ONE resolver
  # (`opts.layoutSpec ? aWdgt.defaultLayoutSpecWhenAddedTo(@)`). A default here too would state the
  # fallback twice — and since the base answer IS undefined, it also called the resolver twice per
  # add: once here, then again in the core because `?` saw the undefined it had just produced.
  # The options bag is handed to the core UNCHANGED, so the two faces of the same operation share
  # one vocabulary; the overrides below add keys (notContent, positionInPlane) that only their own
  # cores read, and a key its receiver does not read is simply ignored -- which is what lets one
  # caller write the same add against any container in the family.
  # opts.atIndex -- WHERE AMONG THE SIBLINGS, an integer index into @children (it reaches
  #   TreeNode._addChild as `@children.splice atIndex, 0, node`), NOT a screen position: a
  #   container that wants the latter takes opts.positionInPlane.
  # opts.layoutSpec -- the attachment; absent means ask the widget (see the core).
  # opts.beingDropped -- true only on the drop path, so a receiver can tell a user gesture from a
  #   programmatic add.
  add: (aWdgt, opts = {}) ->
    @_settleLayoutsAfter => @_addNoSettle aWdgt, opts

  # _addNoSettle -- the COMPLETE add minus the settle. The single NON-settling core behind add() and
  # every internal layout-time / construction-time / teardown adder (it must NOT
  # flush layouts: it runs inside another mutation's settle, during construction, or from a
  # private teardown chain). Full semantics: shadow management + invalidate + __add (which
  # enqueues the fractional-record seed) + _reactToBeingAdded / _reactToChildAdded /
  # _reactToChildRemoved callbacks, but never recalculateLayouts. (The shadow step folds in
  # what add() used to do in its settle-wrap; it is a no-op for the fresh non-world
  # children the internal adders pass.)
  _addNoSettle: (aWdgt, opts = {}) ->
    atIndex = opts.atIndex
    layoutSpec = opts.layoutSpec ? aWdgt.defaultLayoutSpecWhenAddedTo(@)
    beingDropped = opts.beingDropped

    # let's check if we are trying to add
    # an ancestor of me below me.
    # That would be impossible to do,
    # so we return undefined to signal the error.
    if aWdgt.isAncestorOf @
      return undefined

    # shadow management (folded in from add()'s old settle-wrap): added to the world a widget
    # gains a drop-shadow, if it casts one (castsShadow); added anywhere else it loses one. For a
    # fresh non-world child removeShadow is a no-op, so the internal adders that call _addNoSettle
    # directly stay byte-identical.
    if @ == world
      aWdgt.addShadow()
    else
      aWdgt.removeShadow()

    previousParent = aWdgt.parent
    # FREEFLOATING-skip via _invalidateLayout(triggeringChild): pass aWdgt so its OLD parent skips
    # when aWdgt is freefloating (removing it only changes that parent's layout if it laid it out).
    # This runs BEFORE _setLayoutSpec below, so the param reads aWdgt's OLD spec -- correct. (The NEW
    # container is invalidated AFTER _setLayoutSpec, further down, also via the param.)
    aWdgt.parent?._invalidateLayout(aWdgt)

    # cross-invalidation-sanctioned: structural-move dispatcher — damages the OLD footprint of the
    # widget being re-homed (from the ancestor owning its shadow) before it moves; the mark below
    # damages the new one
    aWdgt._fullChangedIncludingShadowOwner()

    aWdgt._setLayoutSpec layoutSpec
    # NEW-container invalidate via the param: _setLayoutSpec above set aWdgt.layoutSpec to the NEW
    # spec, so passing aWdgt makes me (the new container) skip iff aWdgt is now freefloating -- same
    # as the old `if layoutSpec != FREEFLOATING` guard, now centralized in _invalidateLayout.
    @_invalidateLayout(aWdgt)

    # cross-invalidation-sanctioned: structural-move dispatcher — the add orchestration
    # invalidates the widget being re-homed (its own tiers run non-notifying here)
    aWdgt._fullChanged()
    @__add aWdgt, atIndex: atIndex, skipExtentCalculation: true
    aWdgt._reactToBeingAdded @, beingDropped
    # A subtree JOINING the live world brings every widget's wire RECORDS and formula TEXT and
    # none of its dataflow EDGES: the index is derived, never duplicated or serialized, and each
    # client re-declares its own (dataflow spec §2). Only the add ROOT hears _reactToBeingAdded,
    # so the declaration is the add's to make, for the whole subtree: every widget in it declares
    # the edges it brings (_declareDataflowEdges), its wires' and, for a calculating node, its
    # formula's. Without it a copied or loaded circuit delivers nothing, the scrollbar of a
    # duplicated or snapshot-loaded viewport does not follow its content and a copied node whose
    # formula names a time source does not tick: no fire derives an edge (Wiring.fire). It moves
    # no value: a copy arrives saying what its original says. Idempotent.
    unless aWdgt.isOrphan()
      aWdgt.forAllChildrenBottomToTop (each) -> each._declareDataflowEdges()
    if previousParent?._reactToChildRemoved?
      previousParent._reactToChildRemoved aWdgt

    if @_reactToChildAdded?
      @_reactToChildAdded aWdgt

    # (The old synchronous world-add HALF-record died with the spec fold: it half-planted
    # POSITION so the drain's either-missing condition would complete the pair at
    # builder-final geometry -- an atomic StretchLayoutSpec cannot represent a half-record,
    # and the __add seed's drain alone IS the last-write-wins record.)
    return aWdgt

  #: notifications

  # What the code I hold of my OWN -- functions I hold beside my class's: a person's (an
  # inspector's Save of a text's _drawTextLine, of a palette's fillPaletteBuffer), or plumbing's (a
  # patch node's compiled formula, which no key of its reads) -- adds to the keys of the shared caches
  # that read it, keyed by what I show: the immutable back buffers (StringWdgt and PaletteWdgt
  # createBufferCacheKey), and every shared cache whose work runs a text's code, since my own code
  # can be any step of that work -- TextWdgt's wrap and line-break caches, its paragraph wrapping
  # (through @measureText) and StringWdgt's measureText (through @eliminateInvisibleCharacter); a
  # cache whose work runs none of my code (the paragraph and word splits, the font-box static) is
  # keyed without it. Nothing while I hold none, so I key
  # my entries exactly as my class's code does; a hash of that code once I hold some, so a widget running
  # other code never shares an entry with me, and an edit of my own code never meets the entries of the
  # code it replaced. Set by the gesture that edits me (_sourceChangedNoSettle); a plain field, saved and
  # copied with the code it describes, so a load or a copy keeps it without working it out again.
  _ownCodeKeySuffix: ""

  # PUBLIC notification: a person edited code or state under me, through no setter of mine -- an
  # inspector's save, add, duplicate, rename and remove, or a run of their code (_runningAPersonsCode: a
  # text's run rows, which a console's buttons and a script window's "Try it" run through, and a script
  # shortcut's press, whose receiver is the world). The person's GESTURE tells me, once, after its edit.
  # The edit verbs it drives -- injectProperty and its add, duplicate, rename and remove twins, evaluateString --
  # tell no one, as a class's meta-object tells no one (Class.applyMemberEdit): the product calls
  # them too, as plumbing (a load re-injects each {"$src"}), where there is no edit of a person's to
  # show. What layout and paint derive from my code follows on the next frame; what my code already
  # STORED does not, until its next
  # trigger (an edit changes code, not state). And the edit may be what mends a widget whose paint or step
  # threw -- a run reaches whatever it names, not only me -- so every banned widget gets another chance
  # (WorldWdgt.noteCodeStepped).
  sourceChanged: ->
    @_settleLayoutsAfter => @_sourceChangedNoSettle()

  # sourceChanged's core: first noting the code the edit left me holding of my own (_ownCodeKeySuffix:
  # each own function by name, with the source it keeps (keptSourceOf) or, for one a run assigned, its
  # compiled text; the field stays my class's "" until I hold some), then the step every code change
  # runs on me (_codeChangedNoSettle), the code stepped before it (WorldWdgt.noteCodeStepped), so what my step
  # reads is computed by the code as it now stands.
  _sourceChangedNoSettle: ->
    ownFunctionNames = (eachKey for eachKey in Object.keys(@).sort() when Utils.isFunction @[eachKey])
    ownCode = (eachName + ":" + (Widget.keptSourceOf(@[eachName]) ? @[eachName].toString()) for eachName in ownFunctionNames).join "\n"
    if ownCode is ""
      # back to my class's "": a field of my own would only travel with my saves and copies
      delete @_ownCodeKeySuffix if Object::hasOwnProperty.call @, "_ownCodeKeySuffix"
    else
      ownCodeKeySuffix = "-ownCode" + hashOfString(ownCode)
      @_ownCodeKeySuffix = ownCodeKeySuffix unless ownCodeKeySuffix is @_ownCodeKeySuffix
    world.noteCodeStepped()
    @_codeChangedNoSettle()

  # What ONE widget does when code it runs may have changed: my re-layout hook heals me (_reLayoutSelf:
  # a text re-measures its lines, a menu row re-fits its label), my layout is invalidated
  # (_invalidateLayout, which climbs to the containers that arrange me), and my style is noted, which
  # the editor's tools mirror while I am the widget being edited (WorldWdgt.noteStyleChanged).
  # Callers: sourceChanged's core, for an edit made under me, and WorldWdgt.noteCodeChanged, for code
  # changed under every widget (a class edit, a snapshot's replay).
  _codeChangedNoSettle: ->
    @_reLayoutSelf?()
    @_invalidateLayout()
    world.noteStyleChanged @

  #: layout

  # this is done before the updating of the
  # backing store in some widgets that
  # need to figure out their whole
  # layout (which depends on the children)
  # before painting themselves
  # e.g. the MenuWdgt
  _reLayoutSelf: ->

  calculateAndUpdateExtent: ->

  # Does this container CONSUME this child's proportional placement record (a
  # StretchLayoutSpec on the child)? ONE membership rule per consumer, asked by the __add
  # seed below, both world drain stations, AND the consumer's own reflow -- so the seed's
  # exclusions and the arrange's read exclusions cannot drift. True only for the two
  # consumers -- WorldWdgt (desktop reflow on browser resize, position-only) and
  # StretchablePanelWdgt (full proportional re-lay) -- each stating its COMPLETE child
  # rule. Only FREE-FLOATING children (isFreeFloating) are consumed: a spec that owns its
  # placement places its carrier by its own strategy. Class-level query
  # (type-test-elimination idiom -- no instanceof at the ask site).
  consumesFractionalGeometryOf: (child) ->
    false

  #: structure

  # The structural link-in, one level below _addNoSettle: it shares that family's option
  # vocabulary so the same key means the same thing at every layer of the add chain.
  # opts.atIndex -- WHERE AMONG THE SIBLINGS (an index into @children; absent means append), NOT a
  #   screen position. See TreeNode._addChild, which is where the confusion this name retires cost
  #   two callers a silently dropped placement.
  # opts.skipExtentCalculation -- the entrant's extent is about to be set by the caller, so do not
  #   compute it here. Named rather than positional because the one caller that passes it was
  #   writing a bare `true` at the call site (R1 names that a smell) and the two that wanted only
  #   atIndex had to write `undefined` past it (R3).
  __add: (aWdgt, opts = {}) ->
    # the widget that is being
    # attached might be attached to
    # a clipping widget. So we
    # need to do a "changed" here
    # to make sure that anything that
    # is outside the clipping Widget gets
    # painted over.
    owner = aWdgt.parent
    if owner?
      owner.removeChild aWdgt
    if aWdgt.isPopUpMarkedForClosure?
      aWdgt.isPopUpMarkedForClosure = false
    @_addChild aWdgt, opts.atIndex
    if !opts.skipExtentCalculation
      aWdgt.calculateAndUpdateExtent()
    # FRACTIONAL-RECORD SEED (framework-owned; stretch-fractional auto-bookkeeping arc):
    # entering a holder that consumes this child's fractional geometry REQUESTS a
    # proportional record (a StretchLayoutSpec); the world's drain station derives it
    # once, AFTER the current JS turn's builder code finished placing things -- "last
    # write wins", the semantics the historical per-call-site
    # _rememberFractionalSituationInHoldingPanel() protocol implemented by hand at every
    # placement endpoint. The membership exclusions (layout-inert chrome, the hand,
    # desktop icons) live in each consumer's consumesFractionalGeometryOf -- the ONE rule
    # the seed, the drains, and the consumer's reflow all ask. NOT recorded synchronously
    # here: many builders place AFTER adding, so an add-time record would pin
    # pre-placement geometry (the deferred-seed reasoning).
    if world? and @consumesFractionalGeometryOf aWdgt
      world.pendingFractionalBookkeepingSeeds.add aWdgt
    

  #: copying and serialization


  # The widget menu's Duplicate, the person's gesture: my copy (duplicate), a refusal said beside the hand
  # (Refusal.saidBy) rather than thrown.
  duplicateMenuAction: ->
    Refusal.saidBy @, => @duplicate()
    return

  # A COPY OF ME, the menu's Duplicate as a step a program takes: a copy of my whole FIGURE — the widget
  # PLUS any enclosing transform-island plumbing — not just the content widget, standing free on the DESKTOP
  # (_standCopyFreeIn: on top, 10 px right of and below my figure). A widget's rotation/scale does not live
  # on the widget: it lives on an enclosing TransformFrameWdgt island of which the widget is the sole
  # content (materialized by the setRotationDegrees/setScaleFactor sugar). @fullCopy's scope is my own
  # subtree (subtreeCarriedByCopiesAndSaves) — so copying the CONTENT leaves the island out and the copy
  # "resets" its transform. _enclosingIslandFigure() resolves that island (or returns me off any island —
  # the entire un-transformed population). The island's fullCopy deep-copies the transform for free (§1a:
  # TransformSpec rides the Duplicator walk). Answers the copy (my figure's: the island, where I have one).
  # A step that will not act: a widget that is the only one of its kind (refusesDuplication: the bin's
  # opener, whose menu offers no Duplicate) throws a Refusal, in the words an inspector's Children list says
  # of it (ObjectListWdgt._whyAChildVerbDoesNotApply), naming me as a row does (rowName); and so does a copy
  # refused (fullCopy). Nothing is added either way.
  # scripting API
  duplicate: ->
    if @refusesDuplication?()
      throw new Refusal @rowName() + " is the only\none of its kind: it\ncannot be duplicated"
    figure = @_enclosingIslandFigure()
    aFullCopy = figure.fullCopy()
    @_standCopyFreeIn aFullCopy, figure, world
    aFullCopy

  # `aFullCopy`, a fresh copy of `original` (a figure), STANDING FREE IN `container`, ON TOP of what stands
  # there: the one statement of a copy's treatment, for the widget menu's Duplicate (duplicateMenuAction,
  # on the desktop) and for a copy made beside me in a parent whose children stand where they are put
  # (duplicateBesideMe, its "free" place). The copy is unlocked from panels and added with no spec of its
  # own, so it stands free whatever placed the original (a corner-anchored desktop widget's copy is a free
  # one), then offset 10 px right of and below the original's position; an island's _applyMoveTo rides a
  # pinned anchor along (Bug-G), so a plain offset move of a copied figure is anchor-safe. Called at event
  # time, outside any settle: the add settles itself.
  _standCopyFreeIn: (aFullCopy, original, container) ->
    aFullCopy._unlockFromPanels()
    container.add aFullCopy
    aFullCopy._applyMoveTo original.position().add new Point 10, 10
    # RECORD AT ONCE (the F6 family), as a drop records (_reactToBeingDropped): the add cleared the record
    # the copy carried from the original and asked the fill drain for one at the cycle. Recorded here, at
    # the offset place, the copy's place is FIRM at once, so a holder a program reflows before that drain
    # (a stretch panel's setExtent after duplicateBesideMe) grants it, never a provisional guess the drain
    # re-derives from imposed integers (a pixel of drift, measured).
    aFullCopy._rememberFractionalSituationInHoldingPanel()
    return

  # WHERE A COPY OF MY FIGURE GOES BESIDE IT, in the parent that holds it -- the question the widget
  # menu's Duplicate never asks (its copy stands on the desktop), which a copy made where I stand must:
  #   "next" where a spec PLACES my figure among its parent's cells -- an element of a division stack, an
  #   active element of a content stack -- the copy taking the next place, by its own copy of that spec;
  #   "free" where my figure's parent is a surface whose children stand where they are put: one that
  #   answers childrenCanLockToMe, the question the menu's "Lock to desktop"/"Lock to panel" row asks of
  #   it (the desktop, a panel), the copy then treated as the menu's own (_standCopyFreeIn: on top,
  #   unlocked, 10 px right of and below my figure);
  #   undefined anywhere else -- a window's content slot or a band docked on it, a viewport's bars and
  #   plane, a parent whose add would put the copy somewhere other than beside me (a frame takes an add as
  #   its new content, detaching the content it holds; a viewport sends it into its plane) -- and there no
  #   copy is made beside me.
  # Asked by my copy beside me (duplicateBesideMe) and by an inspector's Children list, which offers its
  # Duplicate exactly where this answers a place (ObjectListWdgt.verbApplies).
  copyPlaceBesideMe: ->
    figure = @_enclosingIslandFigure()
    spec = figure.layoutSpec
    return "next"  if spec?.isDivisionElement?() or spec?.isStackElementActive?()
    return "free"  if figure.parent?.childrenCanLockToMe?() is true
    undefined

  # A COPY OF MY FIGURE BESIDE IT, in the parent that holds it: the widget menu's Duplicate made where I
  # stand rather than on the desktop -- an inspector's Children list's Duplicate
  # (ObjectListWdgt.duplicateChosenChild) -- at the place copyPlaceBesideMe answers. The copy is my
  # figure's fullCopy, as the menu's is (duplicateMenuAction says why the figure). At the NEXT place it is
  # inserted right after my figure by the house's sibling insert (addAsSiblingAfterMe, in a settle of its
  # own: a core add, so no public add's redirect sends the copy elsewhere), its own copy of my spec
  # carrying my sizes; FREE, it stands in my figure's parent as the menu's copy stands on the desktop
  # (_standCopyFreeIn). Where no place stands beside me, nothing is copied. Answers the copy, or
  # undefined where no place stands; a copy refused throws its refusal (fullCopy), which the list's
  # gesture says.
  duplicateBesideMe: ->
    place = @copyPlaceBesideMe()
    figure = @_enclosingIslandFigure()
    aFullCopy = figure.fullCopy()  if place?
    if aFullCopy? and place is "free"
      @_standCopyFreeIn aFullCopy, figure, figure.parent
    else if aFullCopy?
      @_settleLayoutsAfter => figure.addAsSiblingAfterMe aFullCopy, layoutSpec: aFullCopy.layoutSpec
    aFullCopy

  # The OTHER duplication verb: same figure resolution as duplicateMenuAction (see its comment above for
  # why the copy must be the FIGURE and not the bare content), but the copy goes ONTO THE HAND instead of
  # standing where the original is. Normalize a possibly-pinned anchor first, matching the Bug-G pick-up
  # seam — the whole hand-carry pipeline assumes a slot-centre pivot. Only islands define
  # _normalizePinnedAnchorNoSettle (the `?.` no-ops off any island); the copy is a detached root, so no
  # settle is needed here — the grab's own settles, through pickUp, cover it.
  # A PUBLIC METHOD WITH NO MENU ITEM, deliberately: arc 3 phase 7 unified the two entry pages onto ONE
  # "Duplicate" item meaning copy-in-place (the less surprising end-user behaviour), so this variant is
  # reachable only programmatically, and a copy refused throws its refusal to the program (fullCopy).
  # Do not re-add it to a context menu without an owner decision.
  duplicateAndPickItUp: ->
    figure = @_enclosingIslandFigure()
    aFullCopy = figure.fullCopy()
    aFullCopy._normalizePinnedAnchorNoSettle?()
    aFullCopy.pickUp()

  # in case we copy a widget, if the original was in some
  # data structures related to damaged widgets, then
  # we have to add the copy too.
  alignCopiedWidgetToDamageInfoDataStructures: (copiedWidget) ->
    # the world owns its damage-bookkeeping lists — it inherits the mark onto the
    # copy itself in this public notification (widget-citizenship point 2); this
    # deep-copy hook used to push onto world.widgetsWithMaybeChanged* directly
    world.noteWidgetCopied @, copiedWidget
    # my records are places on an island's buffer: the copy carries no island (isDerivedStateField), and
    # read without one they would pass for screen rects. It has never been painted, so it needs none.
    if @_islandBufferSourceIsland?
      copiedWidget.clippedBoundsWhenLastPainted = undefined
      copiedWidget.fullClippedBoundsWhenLastPainted = undefined

  # in case we copy a widget, if the original was in some
  # stepping structures, then we have to add the copy too.
  alignCopiedWidgetToSteppingStructures: (copiedWidget) ->
    if world.steppingWdgts.has @
      world.steppingWdgts.add copiedWidget

  # THE ARROW CONTRACT's copy closure (reference-widgets plan §4.4): the set of widgets that
  # count as IN-STRUCTURE for a copy or a save of me — my own subtree, PLUS, through every
  # in-structure icon that presents as content (ShortcutWdgt.representsContents), the referent's
  # whole FIGURE (island included, the same resolution close/trash use), recursively. The
  # visited-set fixpoint matters: folder-in-folder filings make reference-through-containment
  # cycles constructible, and the Duplicator's identity map only handles cycles INSIDE the walk,
  # not in this set computation before it. An ARROW'D in-structure shortcut contributes nothing —
  # its referent stays outside the set, so a copy shares it, per its own glyph. Each subtree is taken as a copy or
  # a save carries it (subtreeCarriedByCopiesAndSaves): the widgets the world keeps under it — the caret, the
  # ephemeral overlays (isLeftOutOfCopiesAndSaves) — are left out.
  # Returns {structure, referentFigures}: `structure` feeds the Duplicator's in-structure set and
  # the Serializer's object table (Serializer.buildEnvelope is the second consumer — one closure,
  # so copy and save cannot disagree about what a content icon carries); `referentFigures` are
  # the contributed figures, which the copy path files to the SHELF (fullCopy below) and the save
  # path encodes as detached embedded roots (their restore homing lives in
  # ShortcutWdgt._afterDeserialization).
  allWidgetsInStructureForCopy: ->
    structure = @subtreeCarriedByCopiesAndSaves()
    inStructure = new Set structure
    referentFigures = []
    i = 0
    while i < structure.length
      w = structure[i]
      i++
      continue unless w.representsContents and w.referencedWidget? and !w.referencedWidget.destroyed
      figure = w.referencedWidget._enclosingIslandFigure()
      continue if inStructure.has figure
      referentFigures.push figure
      for member in figure.subtreeCarriedByCopiesAndSaves()
        continue if inStructure.has member
        inStructure.add member
        structure.push member
    {structure, referentFigures}

  # note that the entire copying mechanism
  # should also take care of inserting the copied
  # widget in whatever other data structures where the
  # original widget was.
  # For example, if the Widget appeared in a data
  # structure related to the damage rectangles mechanism,
  # we should place the copied widget there.
  # A step that will not act: a widget already destroyed throws a Refusal, and a value of a type the copier
  # does not carry throws its SerializationError (Duplicator._copyFizzygumObject, a Refusal too), no
  # half-built widget of the refused copy reaching the world -- as a save throws its own (serialize). A
  # person's gesture says either beside the hand (Refusal.saidBy: the menu's Duplicate, a template's lift,
  # a lid's hand-out, a toolbar row's picture); a program reads it.
  fullCopy: ->
    throw new Refusal "The item you are\ntrying to copy\nis dead!"  if @destroyed
    {structure, referentFigures} = @allWidgetsInStructureForCopy()
    duplicator = new Duplicator structure
    copiedWidget = duplicator.duplicate @
    if referentFigures.length > 0
      @_settleLayoutsAfter => @_fileCopiedReferentFiguresToShelfNoSettle duplicator, referentFigures
    return copiedWidget

  # The copy-side placement rule (plan §4.4): each contributed referent's fresh copy is
  # explicitly FILED to the shelf — the drain cannot home it (a reachable orphan is homeless,
  # not misfiled), and the copy must not appear open on the desktop even when the original's
  # window is open. The icon copy itself lands wherever the gesture puts it, as today. The
  # copied shortcuts' tracker enrollment is the Duplicator's own
  # alignCopiedWidgetToReferenceTracker hook, which also marks the storage sort.
  _fileCopiedReferentFiguresToShelfNoSettle: (duplicator, referentFigures) ->
    for figure in referentFigures
      world.shelfWdgt._addRestingWidgetNoSettle duplicator.cloneOf figure
    world.noteStorageMembershipMayHaveChanged()
    return

  # Serialization — delegates to the src/serialization/ Serializer. serialize/deserialize SHIP in
  # every build, production included: they are a product feature. The dev "Test menu" rows that
  # drive them through memory (serialiseToMemory etc.) are the test harness's (WidgetTestSupport),
  # and DemoMenus.testMenu offers them only where the harness ships. See
  # docs/architecture/serialization-duplication-reference.md. What is saved is my whole FIGURE (widget +
  # transform-island plumbing), the same figure resolution as the menu's Duplicate (duplicate), so a
  # rotated/scaled widget saves WITH its transform. Saving the bare CONTENT would lose it: the Serializer
  # clears the ROOT's parent by policy (the island is the parent), and because the content also keeps a
  # non-parent reference to its island the walk would THROW ("… is outside the serialized structure").
  # Off any island the figure IS me. A step that will not act: a value it cannot encode throws its
  # SerializationError (a Refusal), which the save's gesture says (saveToFile). A program's save of a widget:
  # answers the file's text, which world.loadWidget reads back.
  # scripting API
  serialize: (opts) ->
    Serializer.serializeWidget @_enclosingIslandFigure(), opts


  #: copying and serialization


  # Returns the restored, DETACHED widget (the caller attaches it). Callers that need the
  # async-decode readiness promise (SWCanvas image/canvas decode) should call
  # Deserializer.deserialize directly and await its .whenReady; the widget returned here
  # fills its canvases in within a frame.
  deserialize: (serializationString) ->
    Deserializer.deserialize(serializationString).widget

  # Save this widget subtree to a downloaded *.fzw.json file over file:// (a product
  # feature — ships in all builds), the person's gesture: my figure saved (serialize says why the
  # figure), a SerializationError (an external pointer that can't be encoded, ...) said beside the hand
  # as a friendly, path-carrying bubble (Refusal.saidBy) rather than an uncaught throw. The filename stays
  # derived from the CONTENT — the thing the user believes they are saving — not the invisible frame.
  # Restore needs no change: FileLoading attaches whatever the envelope's root is, and a restored
  # TransformFrameWdgt root is proven live (§1a).
  saveToFile: ->
    envelope = Refusal.saidBy world, => @serialize prettyPrint: true
    FileSaving.saveStringAsFile envelope, @colloquialName() + ".fzw.json"  if envelope?

  #: injecting code

  # The program that injects ONE property: the typed value behind its assignment, which the
  # injection's one body runs (injectPropertyInto). The typed text begins at its length minus the
  # value's (compileFGCode's typedFrom), so a compile error is placed in the value as typed. The
  # member is named by KEY (`@["…"] = `, the name's code
  # form, Utils.codeFormOf: JSON's escapes and its `#` escaped, so no name interpolates), so any name a
  # Rename… gives it assigns that very field: written bare, `@my method = …` would read as a call,
  # `@my(method = …)`, and `@a.b = …` as a path.
  @propertyAssignmentSource: (propertyName, txt) ->
    "@[" + Utils.codeFormOf(propertyName) + "] = " + txt

  # Give `holder` the member `propertyName`, the value txt evaluates to (a function's txt holds its
  # parameters, its arrow and its body): THE ONE BODY of an injection, for every holder that services
  # the instance edit protocol (MemberRef's header states it) -- a widget's injectProperty, below. The
  # edit alone: it tells no one and records
  # nothing, as a class's meta-object does not (Class.applyMemberEdit) -- an inspector's Save, the
  # person's gesture, records the edit and tells the holder (its member reference's step,
  # MemberRef.save), while the product's own injections (a load's {"$src"}) are plumbing with nothing
  # to tell. `evaluate` is the HOLDER's own evaluation of the assignment against itself, called
  # `evaluate assignment, typedFrom: …`, handed in so a holder whose evaluation is private to it (a
  # private method is called by its own class alone) can still use this one body. A widget hands its
  # public evaluateString (injectProperty, below), so its injection evaluates in the very method its
  # runs go through.
  # A function the injection MAKES -- txt spells a function literal -- is kept with its source
  # (Widget.keptSourceOf), so it stays editable as CoffeeScript and rides serialization as {"$src"}. A
  # txt that names a function (`@f`, a class member, `Math.max`) makes none: what it names keeps the
  # source it has, or none. A txt with a statement after its function is refused before anything
  # changes (refuseCodeAfterAFunction), and a txt that does not compile throws the compiler's error,
  # placed in txt as typed (typedFrom), before anything changes.
  @injectPropertyInto: (holder, propertyName, txt, evaluate) ->
    Widget.refuseCodeAfterAFunction txt
    assignment = Widget.propertyAssignmentSource propertyName, txt
    evaluate assignment, typedFrom: assignment.length - txt.length
    injected = holder[propertyName]
    Widget.keepSourceWith injected, txt  if Utils.isFunction(injected) and Widget.spellsAFunctionLiteral txt
    return

  # Give me the member `propertyName`, the value txt evaluates to: the injection's one body
  # (injectPropertyInto), with me as its holder, evaluated by my own evaluateString.
  injectProperty: (propertyName, txt) ->
    Widget.injectPropertyInto @, propertyName, txt, (assignment, opts) => @evaluateString assignment, opts

  # How txt reads as a member's code, read from the lexer's tokens -- the reading the compiler makes of
  # this very text (as Class reads a member's supers), never from the text, so the comments and blank
  # lines a person types around a function are passed over (the lexer hands a comment over as a
  # GENERATED token, and a one-line body sits inside a generated INDENT ... OUTDENT pair). Undefined when
  # txt does not open with a function literal (a parameter list, or the arrow itself) -- a value, or a
  # text NAMING a function made elsewhere. Else an object whose `after` is the 0-based line of the first
  # statement that follows the function's body, and absent when nothing does (only line ends and
  # generated tokens). The walk goes past a parameter list, whose default values may be functions of
  # their own, to the function's own arrow, then counts its body's INDENT ... OUTDENT.
  @functionLiteralReading: (txt) ->
    try
      tokens = CoffeeScript.tokens txt
    catch
      return undefined
    i = 0
    i++ while i < tokens.length and (tokens[i].generated or tokens[i][0] is "TERMINATOR")
    return undefined unless tokens[i]?[0] in ["PARAM_START", "->", "=>"]
    if tokens[i][0] is "PARAM_START"
      paramDepth = 0
      while i < tokens.length
        paramDepth++ if tokens[i][0] is "PARAM_START"
        paramDepth-- if tokens[i][0] is "PARAM_END"
        i++
        break if paramDepth is 0
    return undefined unless tokens[i]?[0] in ["->", "=>"]
    depth = 0
    for token in tokens[i + 1..]
      switch token[0]
        when "INDENT" then depth++
        when "OUTDENT" then depth--
        else
          return {after: token[2]?.first_line ? 0} if depth is 0 and token[0] isnt "TERMINATOR" and !token.generated
    {}

  # Does txt SPELL a function literal, and nothing else? Only then is txt the source of the function its
  # injection gives me: a txt NAMING a function hands over a function made elsewhere, whose code it is
  # not -- `@f` is a field's name, and kept as f's source it would load as `@f = @f`. (A txt with a
  # statement after its function never reaches an injection: refuseCodeAfterAFunction.)
  @spellsAFunctionLiteral: (txt) ->
    reading = Widget.functionLiteralReading txt
    reading? and !reading.after?

  # A member's code that opens with a function IS that function: a statement after it is no part of the
  # function, yet every load and copy compiling the code back (an injection, a replayed class edit)
  # would run it again. So every funnel that stores a member's code -- an object's (injectPropertyInto),
  # a class's (Class.applyMemberEdit) -- refuses such code before it changes
  # anything, as code that does not compile is refused: the refusal reads like a compile error
  # (`isCompileError`), placed on the statement's line as typed (`typedLocation`, a line and no column),
  # which the saving gesture tells the person (Widget._savingTypedCode). The load holds a file to the
  # same (Deserializer: a {"$src"}, a source-edit record).
  @refuseCodeAfterAFunction: (txt) ->
    after = Widget.functionLiteralReading(txt)?.after
    return unless after?
    refusal = new Error "line #{after + 1} of the code follows the method's function",
      cause: new Error "a method's code is one function, and nothing may follow it"
    refusal.isCompileError = true
    refusal.typedLocation = line: after
    throw refusal

  # THE COFFEESCRIPT A FUNCTION WAS INJECTED FROM (injectPropertyInto), kept BY THE FUNCTION, never by the
  # field that holds it: whatever replaces or deletes a member takes the member's function, and its
  # source with it, so no reader is handed one function's source for another (a run's `@m = -> …`
  # leaves a function with none, which shows as compiled text and which a save refuses). A copy
  # compiles its own function from that source, as a load does (Duplicator._compileInjectedMethods), so
  # a fat arrow binds the copy; an alias of it (`@g = @f`) holds the same function, and so has it too.
  # undefined for any function no injection made -- a class member keeps its source on its
  # meta-object (Class.applyMemberEdit). Read by an inspector (MemberRef.shownText), the own-code key
  # (_sourceChangedNoSettle) and the save's {"$src"} (Serializer). The store is weak: it writes to no
  # function and keeps none alive.
  @_keptSources: new WeakMap
  @keptSourceOf: (aFunction) ->
    Widget._keptSources.get aFunction if Utils.isFunction aFunction

  # txt KEPT AS aFunction's SOURCE (keptSourceOf answers it): the store's one writer, for the
  # injection's write of a function it makes from a function literal (injectPropertyInto).
  @keepSourceWith: (aFunction, txt) ->
    Widget._keptSources.set aFunction, txt
    return

  # The add, remove, rename and duplicate twins of injectProperty, edits alone as it is: the gesture
  # that drives one tells me (an inspector's add, duplicate, rename and remove go through MemberRef's
  # steps, which end in sourceChanged). Each makes its edit and answers true; a holder that keeps only
  # some members may refuse one, throwing a Refusal, the protocol's way (MemberRef's
  # header), and a refused step then tells no one. Mine never refuse.
  # the add twin: a new own member, undefined until a save gives it a value
  addOwnProperty: (propertyName) ->
    @[propertyName] = undefined
    true

  # the remove twin ("Own" keeps these clear of MemberListWdgt's
  # same-named button actions, which would otherwise shadow them on
  # member lists -- member lists are Widgets too): drops the member, and with its function the source the
  # function keeps (keptSourceOf).
  removeOwnProperty: (propertyName) ->
    delete @[propertyName]
    true

  # the rename twin: re-keys the member; its function carries its kept source to the new name.
  renameOwnProperty: (oldName, newName) ->
    @[newName] = @[oldName]
    delete @[oldName]
    true

  # the duplicate twin: the member oldName, kept, and a copy of it under newName. A field's copy holds
  # the SAME value -- the slot copied, not the thing it holds. A function injected with its source
  # (keptSourceOf) is injected again under the new name from that source, so the copy is a function of
  # its own keeping its own source, as a load or a copy of me compiles one from its {"$src"}; a function
  # with no kept source (a run's) is copied as the slot, as the rename twin moves it. I have no guard on
  # newName, as the rename twin has none: a member of mine already under it is overwritten, and one I
  # inherit under it gets an own member standing over it. The guard is my caller's gesture: an
  # inspector's Duplicate… step refuses a new name its subject already answers, owned or inherited,
  # before it gets here (MemberRef.duplicate, whyNameCannotBeTaken).
  duplicateOwnProperty: (oldName, newName) ->
    keptSource = Widget.keptSourceOf @[oldName]
    if keptSource?
      @injectProperty newName, keptSource
    else
      @[newName] = @[oldName]
    true

  #: drag and drop
  
  # (In this comment section "non-float" dragging and "dragging" are
  # interchangeable unless made explicit)
  #
  # Usually when you "stick" a Widget A onto another B, it
  # remains "solid" to its parent, so A grabs to B when dragged.
  #
  # On the other hand, a SliderButton doesn't grab to the parent when
  # dragged, rather it's loose, as expected. (The fact that it
  # stays within the bounds of the parent when dragged is another matter).
  #
  # So via this method the system can determine what the
  # "top of the drag" is starting from any Widget.
  # The process of finding the top of the drag involves going up
  # the chain and finding the first Widget that is loose. Then that
  # will be the top of the drag, and the whole TREE under that widget
  # will be dragged.
  #
  # If the widgets grab each other up to the WorldWdgt, then the World
  # can't be dragged, so there is no drag happening.
  #
  # Usually though at some point up the chain a widget won't
  # grab to its parent, so a dragging top is indeed found.
  #
  # Example chain: A grabs to parent B doesn't grab to parent C.
  # So A can be dragged: the whole tree under B is dragged (i.e. A B in
  # this case).
  #
  # If going up the chain of "grabbing" Widgets a Widget rejects being
  # dragged then the drag will be prevented. This rejection happens
  # via the "rejectDrags" method. In that way, for example
  # for the ColorPaletteWdgt, you can avoid grabs (because drags on
  # a ColorPaletteWdgt are expected to pick colors).
  #
  # So in the case above if B returns true in rejectDrags, then B
  # can be dragged and none of the children of B can be dragged either
  # (so: nor A nor B can't be dragged).
  #
  # Note that there is no away to prevent users from "picking up"
  # a Widget and then do a drag (which in that case would be a FLOATING drag).

  grabsToParentWhenDragged: ->
    # Affine transforms (§6 Phase 4D-2a): the Phase-1-symmetric escalation guard that USED to force a
    # widget inside a non-identity island to grab-to-parent (so a float-drag lifted the whole island) is
    # REMOVED — the loose unit is now resolved by the normal rules below, and ActivePointerWdgt's grab
    # dispatch maps it to the on-hand figure via _resolvePickUpFigure (reuse the existing island
    # when the grabbed widget is its sole content — the Phase-1 whole-figure grab, no jump — or extract +
    # re-wrap a genuine sub-part). This is what lets you pick a SUB-widget OUT of an island. (Non-float
    # drags — sliders/handles — are unaffected: findFirstLooseWidget checks nonFloatDragging FIRST.)
    #
    # Content in view mode gives up nothing: the drop funnel's mirror (wantsDropOfChild asks the holder I
    # would land in, I ask the holder I would leave, sitsInViewModeContent), so the hand climbs as from a
    # child the flip locked, up to the window the content stands in, which takes no drag through its
    # content (FrameWdgt.takesNoDragThrough): the drag lifts nothing. The HOLDER is asked, not I, so a widget
    # that answers edit mode itself (a folder link standing in that content) is held too; folders, the
    # bin and their links bound the walk (alwaysInEditMode), so what they hold still lifts out. An
    # editable text standing there opens its edit at the click, not at the press.
    return true if @parent?.sitsInViewModeContent()
    if @parent?

      if @parent == world
        return @isLockingToPanels

      if @_amIDirectlyInsideViewport()
        if @parent.parent.canScrollByDraggingForeground and @parent.parent.isScrollableNow()
          return true
        else
          return @isLockingToPanels

      if @parent instanceof PanelWdgt
        return @isLockingToPanels

      # not attached to desktop, not inside a scrollable Panel
      # and not inside a Panel.
      # So, for example, when this widget is attached to another widget
      # attached to the world (because then it should remain solid
      # with the parent) — UNLESS the parent DECLARES this child detachable
      # (wantsDetachOfChild, a parent-side opt-in query like wantsDropOfChild): a
      # non-panel HOST whose child is a payload, not a part. First client: the spreadsheet
      # widget-entry cell (F4) — its hosted payload must float-drag back out exactly as it
      # would out of a panel, and without this the grab climbs to the window and the payload
      # is ungrabbable. A window's docked bands and a pinned pop-up's command rows are payloads
      # too (FrameWdgt, CommandPanelWdgt); everywhere else the query is inert.
      if @parent.wantsDetachOfChild? @
        return false
      return true

    # doesn't have a parent
    return false

  rejectDrags: ->
    @defaultRejectDrags

  # finds the first widget (including this one)
  # that doesn't grab to its parent
  # returns undefined if going up the grabbing chain
  # a widget rejects the drag
  findFirstLooseWidget: ->
    if @rejectDrags()
      return undefined

    # a widget that takes drag steps in place (it defines nonFloatDragging: a handle, a slider's button, a
    # divider, a palette) is what a drag from it grabs, here and where the climb below reaches one: the climb
    # never passes it, so it is never asked grabsToParentWhenDragged and states none of its own
    if @nonFloatDragging?
      return @

    # my holder is asked first, as every holder the climb reaches is (takesNoDragThrough, below): a
    # document's page lifts none of the paragraphs it places, which a grip lifts instead
    # (DocumentViewportWdgt), so a drag that starts on one is the paragraph's own to use
    if @parent?.takesNoDragThrough? @
      return undefined

    if !@grabsToParentWhenDragged()
      return @

    scanningWidgets = @
    while scanningWidgets.parent?
      cameThrough = scanningWidgets
      scanningWidgets = scanningWidgets.parent

      if scanningWidgets.rejectDrags()
        return undefined

      # a widget that moves by its chrome alone takes no drag that reaches it through its content
      # (takesNoDragThrough, a parent-side query like wantsDetachOfChild: a window, which its strip
      # moves): the climb ends there with nothing to lift, and the drag is the content's own to
      # use -- a pane's scroll, a text's selection
      if scanningWidgets.takesNoDragThrough? cameThrough
        return undefined

      if scanningWidgets.nonFloatDragging?
        return scanningWidgets

      if !scanningWidgets.grabsToParentWhenDragged()
        return scanningWidgets

    return undefined

  findRootForGrab: ->
    return @findFirstLooseWidget()

  #: shortcuts

  # Asked by ShortcutWdgt.bringUpReferencedWidget before I am shown: do I owe myself any
  # CONTENT first? Almost nothing does — a widget resting in storage is already whole — so the
  # default runs the callback INLINE. That is correctness rather than economy: going through a
  # promise regardless would defer every shortcut click by a microtask, moving the open a whole
  # world cycle later, and the SystemTest suite measures cycles (../Fizzygum-tests/DETERMINISM.md).
  # ExamplesFolderWindowWdgt is the one overrider: its contents are five openers whose art is a LAZY
  # part, so it fetches them here, the first time it is opened.
  # ⚠ This DOES add a public member to Widget.prototype, which every inspector lists, so it churns
  # the inspector reference set — recaptured deliberately. The alternative (defining it only on the
  # folder and dispatching with ?()) would have been chosen to dodge a screenshot rather than on
  # merits: "is this widget ready to be shown?" is a question any bring-up target can be asked, and
  # a hook with a sensible default is what that is.
  whenReadyToBeBroughtUp: (callback) ->
    callback()

  #: structure

  # Am I loose content living directly on a viewport's plane? Two role queries on the
  # grandparent (scroll-frame role plan P3): isMyContentsPanel — is my parent the panel that
  # the viewport clips and scrolls (any plane class: the default ScrolledPaneWdgt, a folder/tool
  # panel, a stack) — and contentsPanelHoldsLooseContent, which a ListWdgt answers false to
  # (its pane holds rows machinery, not loose content).
  _amIDirectlyInsideViewport: ->
    if @parent?.parent?.isMyContentsPanel? @parent
      return @parent.parent.contentsPanelHoldsLooseContent()
    return false

  _amIDirectlyInsideNonTextWrappingViewport: ->
    if @_amIDirectlyInsideViewport()
      if !@parent.parent.isTextLineWrapping
        return true
    return false

  #: drawing

  # the only trick here is that we stop at the first
  # clipping widget, because if a widget is inside a clipping
  # widget, it doesn't contribute to any shadow.
  _firstParentOwningMyShadow: ->
    if @hasShadow()
      return @

    scanningWidgets = @
    while scanningWidgets.parent?
      scanningWidgets = scanningWidgets.parent
      if scanningWidgets.clipsAtRectangularBounds
        return undefined
      if scanningWidgets.hasShadow()
        return scanningWidgets

    return undefined

  #: drag and drop

  # if true, then the drag will be a float drag
  # otherwise it will be a nonfloating drag
  detachesWhenDragged: ->
    true
  
  isBeingFloatDragged: ->

    if !world.hand?
      return false

    # first check if the hand is floatdragging
    # anything, in that case if it's floatdragging
    # it can't be non-floatdragging
    if world.hand.nonFloatDraggedWdgt?
      return false

    # then check if my root is the hand
    if @root() == world.hand
      return true

    # if we are here it means we are not being
    # nonfloatdragged
    return false

  #: structure

  # The innermost enclosing frame, self included — a frame marked for closure (on its way out)
  # is transparent to the climb, so it passes through to whatever holds it (FrameWdgt's
  # override). The root when no frame encloses: this base answer just climbs to the top.
  # A program's way to the window a widget stands in (the one an inspector or a browser opened in, say).
  # scripting API
  enclosingFrame: ->
    if !@parent? then return @
    return @parent.enclosingFrame()

  anyParentPopUpMarkedForClosure: ->
    if @isPopUpMarkedForClosure
      return true
    else if @parent?
      return @parent.anyParentPopUpMarkedForClosure()
    return false

  rootForFocus: ->
    if !@parent? or
      @parent == world
        return @
    @parent.rootForFocus()

  _moveInFrontOfSiblings: ->
    @moveAsLastChild()
    @_fullChanged()

  # THE BAND: my siblings above me that float over the furniture, TRANSIENT pop-ups and EPHEMERAL
  # overlays alike. Mid-gesture UI floats over the furniture (frame-lifetime ruling C9 — a menu is a
  # world child so that it shows on top of the window it was opened from), and an overlay shows
  # something about what is under it (a drag's label and badge, a pin-out label), so the band is
  # neither something a raise has to climb past nor something a raise may bury: a click on a window's
  # own control opens a menu and then escalates into that window's raise, and a raise to the very top
  # would put the window over the menu the click just opened.
  _bandAboveMe: ->
    return [] unless @parent?
    siblings = @parent.children
    (each for each in siblings.slice((siblings.indexOf @) + 1) when each.isTransientPopUp?() or each.isEphemeral())

  # Am I at the top of the FURNITURE? Nothing above my focus root, or nothing but the band.
  isInForeground: ->
    root = @rootForFocus()
    return false unless root?
    return true if root.isLastChild()
    return false unless root.parent?
    siblings = root.parent.children
    (root._bandAboveMe().length) is (siblings.length - (siblings.indexOf root) - 1)

  bringToForeground: ->
    # No-op guards: a focus root already atop the furniture cannot be raised further, and a
    # PARENTLESS root (the world itself — every empty-desktop click routes here via pressBegan —
    # or an orphan) has nothing to be raised within. In both cases the raise is structural
    # no-op and the invalidation below a gratuitous full repaint of the root — the
    # overwhelmingly common case, since every left-click press routes here. Suppressing
    # it is pixel-identical: repaint is byte-idempotent.
    root = @rootForFocus()
    return if @isInForeground() or !root?.parent?
    bandAbove = root._bandAboveMe()
    root.moveAsLastChild()
    # and the band goes back over me, in the order it had: I am raised above the FURNITURE, never
    # above what floats over it. Their pixels are unchanged — they were over me before and are
    # over me after — so the one invalidation below, of the widget that actually moved, covers it.
    each.moveAsLastChild() for each in bandAbove
    # cross-invalidation-sanctioned: z-order structural verb — invalidates the focus-root
    # it just raised (the moved widget), same dispatcher shape as _addNoSettle's
    root._fullChanged()


  #: menus

  # note that "propagateKillPopUps" doesn't necessarily
  # go up the "parent" trail, for pop ups this method goes up
  # another trail of pop up ownership named via the
  # "widgetOpeningThePopUp" property, that is
  # independent of the parent trail
  propagateKillPopUps: ->
    if @parent?
      @parent.propagateKillPopUps()

  #: event handling

  # A PRIMARY PRESS REACHED ME, `pos` the pointer in my plane. The hand climbs a press from the widget
  # it hit up the chain, and every receiver STATES whether the press goes on: answer true to pass it
  # to my parent, false to keep it here (a handle, a selecting text, a plot starting a spin, a slider
  # jumping its button, the world). An override states it on its last line, or ends in `super`, which
  # passes it on as any widget does. Every receiver then belongs to the press's audience and is told
  # exactly one ending — pressEnded at the release, or pressCancelled once the stroke scrolls, lifts
  # or is aborted — both through ?(), so a widget with nothing to do when its press ends declares
  # neither (a press LOOK is no ending's: it is asked of the hand as it paints). The
  # contract lives with the hand's press bookkeeping (ActivePointerWdgt, the press's AUDIENCE).
  #   Mine: a press raises my focus root, and goes on.
  pressBegan: (ignored_pos) ->
    @bringToForeground()
    true

  # DO I TAKE MARKS: does a primary press on me, with a paint tool in reach, lay that tool's stroke on me as a
  # mark of the tool's class, which a drawing takes into its painting at the release and every other surface
  # keeps, standing where it is drawn? The climb from a widget to the surface under it asks it of each widget on
  # the way, the widget itself first (surfaceTakingMarksOnMe), and the first to answer true is that surface.
  # Mine: no -- a widget is no surface unless it says so (a drawing, the desktop, a plain panel, a page being
  # edited).
  takesMarks: ->
    false

  # THE SURFACE A MARK DRAWN ON ME IS LAID ON: the first of me and my holders that takes marks (takesMarks), or
  # undefined where a window's edge comes first (isFrame) or nothing above me takes any: what stands in a window is
  # on the window's own paper, never on the desktop behind it. Two ask it, and must agree: the hand, for the
  # surface a press's stroke lays on (ActivePointerWdgt.strokeHostOf), and a history, for the page I stand on, whose
  # steps an undo reaches with me selected (UndoHistory.keepersInReachOf). PUBLIC query, and it changes nothing.
  surfaceTakingMarksOnMe: ->
    each = @
    while each?
      return each  if each.takesMarks()
      return undefined  if each.isFrame?()
      each = each.parent
    undefined

  activated: (pos, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9) ->
    @escalateEvent "activated", pos, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9

  onClickOutsideMeOrAnyOfMyChildren: (functionName, arg1, arg2, arg3)->
    if functionName?
      @clickOutsideMeOrAnyOfMeChildrenCallback = [functionName, arg1, arg2, arg3]
      world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren.add @
    else
      world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren.delete @

  #: drag and drop

  _reactToBeingDropped: (whereIn) ->
    # RECORD AT ONCE (the F6 family, auto-bookkeeping arc): the drop's add cleared any record I carried
    # (an add arms the spec its caller gives, none for a plain widget) and asked the fill drain for a fresh
    # one at the cycle. Recorded here instead, my landed place is FIRM at once, so a holder reflowed before
    # that drain -- a program's next call, a stretch panel's setExtent after an embed -- grants the place I
    # landed at, never a provisional guess the drain then re-derives from imposed integers (a pixel of
    # rounding drift at a later size, measured). A person's drop meets the drain first: for it this records
    # what the drain would.
    @_rememberFractionalSituationInHoldingPanel()

  # A NEST BY PROGRAM: I take `aWdgt` in as a person's drop into me takes it, from wherever it stands -- the
  # desktop, another container, a turned or scrolled one, nowhere yet -- through the steps the hand's grab and
  # drop take (ActivePointerWdgt.grab, drop), the way in shared with the drop (_takeInAsDropped), so the drop's
  # rules are the program's: an empty window takes it as its content, a stack slots it among its elements, a
  # sheet's cell takes it as its entry and wires it, a turned container wraps it so it keeps the look it had,
  # the desktop records where it lands; and the holder it leaves hears it go (a cell un-wires its entry, a
  # viewport re-fits, a pop-up becomes furniture). `opts.at` is where it lands: its figure's top-left in MY
  # plane -- the coordinates my children's positions are in, as a child's `moveTo` takes them -- and, for a
  # stack, the point its slot is picked by (before the first element whose middle is below it); with no `at`
  # it lands where it shows now, as a drop where it stands would. What a drop takes from the gesture is no
  # program's to give: no dwell (a program's nest is deliberate), no dock (a frame docks by its own public
  # method), no gutter, and the focus stays where it was. An edit open in what moves ends first, as a grab ends
  # it: its caret stands beside its text and would stay behind. ANSWERS THE WIDGET THAT LANDED: the figure the
  # pick-up resolved (`aWdgt`, or the window a menu's "Pick up" lifts with its title), never the island a turned
  # container wraps it in, which a program never holds (the world's lists see a turned widget as itself:
  # WorldWdgt.desktopWidgets).
  #   Refused, with words a person reads (a Refusal), before anything moves (the pick-up's resolution may wrap
  # what it lifts), each asked of what moves with `aWdgt` (_enclosingIslandFigure: its island where it turns):
  # into itself or into something inside it; a part of another widget that no person moves as itself -- one
  # whose own menu no developer's right-click reaches (developerMenuReachesMe: a window's strip, a viewport's
  # plane, a band's spaces), while what a menu's "Pick up" lifts, a window's title or a stack's element among
  # it, a program moves too; and into a container that takes no such drop (wantsDropOfChild: an occupied
  # window, a cell offered a window, content in view mode).
  #   The settles are the grab's and the drop's, in their order, since every hook here is a notification that
  # declares no settle of its own (layering rule [J]): the release from the holder's layout settles BEFORE the
  # figure moves (a document flows it back to its slot in that pass); the re-expression for my plane settles
  # too, where the hand's drop only declares one -- the figure still stands in its holder, which hears it leave
  # when a turned plane wraps it and may answer by building (Widget._deferredSettleDeclare); the way in settles
  # its add and its unwrap; the figure and the holder it left hear it go, each in a settle (a pop-up's new
  # lifetime marks its title strip, a holder's re-fit marks the holder); and the reactions that end a drop run
  # in one last settle, after the add's, since they read the figure's settled geometry.
  # scripting API
  embed: (aWdgt, opts = {}) ->
    whole = aWdgt._enclosingIslandFigure()
    throw new Refusal "A widget cannot go\ninside itself"  if whole.isAncestorOf @
    throw new Refusal "This is a part of\nanother widget"  unless whole.developerMenuReachesMe()
    throw new Refusal "This takes in\nno such widget"  unless @wantsDropOfChild aWdgt._dropPolicyProxy()
    figure = aWdgt._resolvePickUpFigure()
    world.stopEditing()  if world.caret? and figure.isAncestorOf world.caret.target
    oldParent = figure.parent
    # double-settle-sanctioned: the grab's and the drop's deliberate sequential flushes, each a step of one
    # nest, in their order (above).
    @_settleLayoutsAfter => figure._beforeBeingGrabbed()
    landing = @_settleLayoutsAfter => figure._reExpressFigureForPlaneOfNoSettle @
    landed = @_takeInAsDropped landing, at: opts.at, positionInPlane: opts.at
    @_settleLayoutsAfter => figure._reactToBeingGrabbed? oldParent
    @_settleLayoutsAfter => oldParent?._reactToChildGrabbed? figure
    @_settleLayoutsAfter =>
      @_reactToChildDropped? landed
      landed._reactToBeingDropped? @
    figure

  # THE WAY INTO ME, the steps a person's drop (ActivePointerWdgt.drop) and a program's nest (embed) share:
  # `figure` -- released from its holder, and already re-expressed for my plane by its caller (the payload
  # itself, or the island a turned plane wraps it in to keep its look: _reExpressFigureForPlaneOfNoSettle) --
  # is taken in as my child, and the figure that stands in me for it answered. In order:
  #   - I hear it is coming (_beforeChildDropped: an empty window lets its placeholder go, an open folder
  #     brings it inside), unless it comes to an edge slot (`opts.dockSide`): a dock is no content drop;
  #   - it is placed: at `opts.at`, its figure's top-left in my plane, where the caller states one; else where
  #     it shows -- its visual centre mapped into my plane where that plane is mapped (Affine transforms 4D-1:
  #     the figure arrives in SCREEN space, and as my child renders THROUGH my plane's mapping, so its bounds
  #     are re-expressed or the mapping double-applies; centre-preserving, not a corner-bbox map, which would
  #     inflate and mis-centre a turned box; extent left native), and left as it is where it is not;
  #   - kept inside my visible box when `opts.keptInside` asks: a payload released BESIDE me -- in a window's
  #     gutter, a letterboxed page's margin, a viewport's margin, a window's own body beside a document
  #     (ActivePointerWdgt._targetReachedThroughAGutter) -- moves by the least offset that brings its box inside
  #     my visible box (clippedThroughBounds; a box larger than that on an axis aligned to its top/left edge,
  #     _clampedPositionWithin), since a receiver that keeps what it is given where it is given it (a slide's
  #     panel places it, a drawing's canvas stamps it) would keep it, or stamp it, out of sight; when nothing
  #     of me shows there is no box to keep it in;
  #   - added `beingDropped`, with `opts.positionInPlane` (the point a stack or a tool panel picks its slot by,
  #     in my plane: a receiver that reads none ignores it) and `opts.dockSide` (my edge slot, else my content),
  #     by my own `add` (a viewport forwards it to its contents), which settles it;
  #   - an identity wrapper the re-expression left dissolved (a round trip back to the plane it came from
  #     leaves no island behind), in a settle of its own: the dematerialize's re-home runs after the add's
  #     settle has closed, so with no settle it would be a careless end-of-cycle push.
  # The placement is a NoSettle mutator -- the add's settle carries it. The reactions that end a drop are my
  # caller's, once its own bookkeeping is done.
  _takeInAsDropped: (figure, opts = {}) ->
    @_beforeChildDropped? figure  unless opts.dockSide?
    if opts.at?
      figure._applyMoveTo opts.at.round()
    else if @_isInsideMappedPlane()
      # §7.5 Bug-D interplay: an undefined anchor makes center() the rotation fixed point, so it IS the on-screen
      # visual centre -- but a figure picked up after a resize can carry a PINNED anchor (anchor-stability),
      # and then its bounds center() is spun about the pinned anchor and is NOT the visual centre: map the
      # bounds centre through the figure's OWN spec to get the true visual centre first (a plain widget has no
      # transformSpec: bare center()).
      visualCentre = if figure.transformSpec? then figure.transformSpec.mapPoint(figure.center(), figure.bounds) else figure.center()
      figure._applyMoveTo (@screenPointToMyPlane visualCentre).subtract figure.extent().floorDivideBy 2
    if opts.keptInside
      visibleBox = @clippedThroughBounds()
      figure._applyMoveTo figure._clampedPositionWithin visibleBox, figure.position(), figure.extent()  unless visibleBox.isEmpty()
    # settling-call-sanctioned: the drop's add is MINE, whichever class I am -- a viewport or a stretchable
    # container forwards it to its contents, an icon grid places by it -- so no core serves; reached by the
    # hand's drop and by embed, each outside any settle or pass, and it settles its own re-home.
    # public-call-sanctioned: the add above, for the same reason: _addNoSettle skips every override of add.
    # double-settle-sanctioned: the add's flush, then the unwrap's, two deliberate sequential steps of one drop.
    @add figure, beingDropped: true, positionInPlane: opts.positionInPlane, dockSide: opts.dockSide
    if figure._materializedBySugar
      figure = @_settleLayoutsAfter => figure._unwrapIfIdentitySugarNoSettle()
    # cross-invalidation-sanctioned: the way in -- it invalidates the widget being dropped (structural-move
    # orchestration, like _addNoSettle's)
    figure._fullChanged()
    figure

  # Do I take `aWdgt`? While my drops are on (@_acceptsDrops, which a mode flip writes on the holder it
  # flips) and I sit in no view-mode content (sitsInViewModeContent: a holder nested in a view-mode
  # document keeps its own flag on, and content in view mode takes no drop). Every override that can
  # take a drop asks through super (a viewport, a sheet's cell; a sheet's cells panel never takes one),
  # so this one funnel reaches every receiver: the hand's two drop climbs (ActivePointerWdgt) and a
  # viewport's edge auto-scroll. A folder, the bin and the links to them
  # hold a fixed edit mode (alwaysInEditMode), so they keep taking drops in view-mode content.
  wantsDropOfChild: (aWdgt) ->
    @_acceptsDrops and not @sitsInViewModeContent()

  # the SELF drop gate (public, pure, positive — layering/naming convention §3): the base default is
  # "yes, droppable"; BinOpenerWdgt overrides to refuse (the old FrameWdgt internal/external override
  # was replaced by ActivePointerWdgt's drag-embed dwell-to-arm state machine —
  # docs/specs/drag-embed-interaction-spec.md §6). (ex-rejectsBeingDropped,
  # polarity-flipped; a base default is required so a widget with no override still defaults droppable.)
  wantsToBeDropped: ->
    return true

  # Drag-embed PAYLOAD CLASS (docs/specs/drag-embed-interaction-spec.md §4). A payload that
  # requiresDeliberateEmbedding must be ARMED by a dwell (spec §6) before a release embeds it into a
  # receptive container; plain payloads embed instantly, as today. Base = plain (false); FrameWdgt
  # overrides true. (Capability, not `isFrame` at call sites — type-test-elimination convention.)
  requiresDeliberateEmbedding: ->
    return false

  enableDrops: ->
    @_acceptsDrops = true

  disableDrops: ->
    @_acceptsDrops = false
  
  # PUT ME ON THE HAND, centred under it: a grab (ActivePointerWdgt.grab owns every settle of the
  # gesture, and its add tells the holder I leave), then the centring. A window whose contents I am
  # hears me leave there, as every holder does (_reactToChildRemoved).
  pickUp: ->
    world.hand.grab @
    # if one uses the "deferred" methods then we need to look
    # into the "desiredExtent" as the true extent has yet
    # to be settled
    if @desiredExtent?
      @_applyMoveTo world.hand.position().subtract @desiredExtent.floorDivideBy 2
    else
      @_applyMoveTo world.hand.position().subtract @fullBounds().extent().floorDivideBy 2

  # The menu "Pick up" item (buildBaseWidgetClassContextMenu). Bare `pickUp` grabs the CONTENT widget the
  # menu opened on — which, for a rotated/scaled widget, rips the content off the hand un-transformed AND
  # strands the now-empty sugar island in the tree (nothing dissolves a contentless island). Resolve the
  # pick-up FIGURE first (the SAME resolution the drag path uses — reuse the sole-content island, so the
  # transform rides the hand and no island is stranded), then grab it via pickUp. Off any island the figure
  # IS me ⇒ identical to the old behaviour. Left as a distinct entry point (not a change to bare `pickUp`)
  # because pickUp has programmatic callers on DETACHED widgets (deserialiseFromMemoryAndAttachToHand,
  # test helpers) for which figure resolution is a no-op anyway. The hand is told where I stand before the figure
  # is resolved (ActivePointerWdgt.noteAboutToLift), so the surface I stand on hears of it if I am put down on it.
  pickUpMenuAction: ->
    world.hand.noteAboutToLift @
    @_resolvePickUpFigure().pickUp()

  grabbedWidgetSwitcheroo: ->
    @
  
  situation: ->
    # answer a dictionary specifying where I am right now, so
    # I can slide back to it if I'm dropped somewhere else
    if @parent
      return (
        origin: @parent
        position: @position().subtract @parent.position()
      )
    undefined
  
  #: handles
  
  # Create a resize/move HandleWdgt of `type` and corner-attach it to myself (I become its @target), tracking
  # it in the temporary-adjusters set so it is torn down when handles are hidden. _addNoSettle (not add): a
  # hover-shown handle rides the showResize caller's frame, byte-identical to the old in-constructor corner-
  # attach. The explicit defaultLayoutSpecWhenAddedTo(@) is needed because a DIRECT _addNoSettle bypasses add()'s
  # default-arg resolution (and an intermediate container _addNoSettle, e.g. a windowed target, would otherwise
  # re-default the unset spec to FREEFLOATING before it reaches the handle).
  _addAndTrackHandle: (type) ->
    handle = new HandleWdgt type
    @_addNoSettle handle, layoutSpec: handle.defaultLayoutSpecWhenAddedTo(@)
    world.temporaryHandlesAndLayoutAdjusters.add handle

  # CONVERT (end-of-cycle-flush-drawdown): showing the resize/move handles is a DISCRETE menu/click action, so it
  # SELF-SETTLES (one flush per outermost public mutation). The handles attach via _addNoSettle (_addAndTrackHandle /
  # addAsSibling*), which only RIDE a settle; the trigger chain (activated -> trigger) provided none, so the
  # _addNoSettle invalidate rode the per-frame end-of-cycle flush. The recursion to @parent goes through the
  # NON-settling core so the whole show-handles tree flushes ONCE. (ViewportWdgt overrides the core, not this.)
  showResizeAndMoveHandlesAndLayoutAdjusters: ->
    @_settleLayoutsAfter => @_showResizeAndMoveHandlesAndLayoutAdjustersNoSettle()

  _showResizeAndMoveHandlesAndLayoutAdjustersNoSettle: ->
    # Affine transforms (§6 4A-2): resize/move handles now work on a widget INSIDE a non-identity
    # island — the hand hands a handle's drag its pointer and its anchor in the handle's own plane
    # (ActivePointerWdgt._pointInDragPlane, _anchorOfADragBeginningAt), so the dragged edge follows the
    # island's rotated/scaled axes. The Phase-1 refusal guard that used to `return` here is therefore lifted. (Float-
    # drag of island content resolves the on-hand figure via ActivePointerWdgt.determineGrabs →
    # _resolvePickUpFigure — reuse the island when I am its sole content, else pick-out;
    # the old Phase-1 grabsToParentWhenDragged island-escalation was removed by 4D-2a.)
    #   The handles go on me while I am free-floating, unless my holder places me all the same,
    # though no spec of mine says so (_placedByMyHolder?: an inspector browser's set, which its
    # viewport commits whole at every arrange). Handles there would move and size what my holder
    # places, so the climb goes on past me as it does past a widget a spec places.
    if @isFreeFloating() and !@_placedByMyHolder?()
      # idempotent: this is reachable while my handles are already up (the
      # public method is callable without the menu-open teardown running in
      # between), and a repeat invocation must not stack a second identical
      # handle set on top of the first — the duplicates are invisible (same
      # positions) but double-paint the plates' shadows
      return if @children.some (c) -> world.temporaryHandlesAndLayoutAdjusters.has c
      @_addAndTrackHandle "resizeHorizontalHandle"
      @_addAndTrackHandle "resizeVerticalHandle"
      @_addAndTrackHandle "moveHandle"
      # Affine transforms (§6 Phase 4B-universal): EVERY free-floating widget gets a rotate handle at
      # the top-right of its halo. Dragging it rotates the widget via the halo rotation protocol
      # (rotationHalo_apply → the 4C sugar materialises an island on demand; an explicit island drives
      # its own spec). Requires 4A-2 (drag-delta mapping) so the sibling resize/move handles stay
      # correct once a rotation is in play.
      @_addAndTrackHandle "rotateHandle"
      # THE CORNER RESIZER GOES ON LAST, and the order is load-bearing: each handle
      # _moveInFrontOfSiblings as it is added, so the last one added is painted on top and is the
      # one a pointer reaches first. A halo smaller than twice the handle size has its five plates
      # OVERLAPPING (every handle reacts on its whole box), and there z-order decides everything:
      # the corner resizer is on top, whole, so on such a halo the plate you press is the plate you
      # see (redesign plan §4 G, the halo: the overlap is accepted, its crowding the owner's G2
      # feel-check).
      @_addAndTrackHandle "resizeBothDimensionsHandle"
    else
      stackSiblingBefore = @lastSiblingBeforeMeSuchThat (m) -> m.layoutSpec?.isDivisionElement?()
      if stackSiblingBefore? and !@siblingBeforeMeIsA(StackElementsSizeAdjustingWdgt)
        newAdjuster = new StackElementsSizeAdjustingWdgt
        newAdjuster._divisionBox.axis = stackSiblingBefore.layoutSpec.axis
        world.temporaryHandlesAndLayoutAdjusters.add \
          @addAsSiblingBeforeMe newAdjuster, layoutSpec: newAdjuster._divisionBox


      stackSiblingAfter = @firstSiblingAfterMeSuchThat (m) -> m.layoutSpec?.isDivisionElement?()
      if stackSiblingAfter? and !@siblingAfterMeIsA(StackElementsSizeAdjustingWdgt)
        newAdjuster = new StackElementsSizeAdjustingWdgt
        newAdjuster._divisionBox.axis = stackSiblingAfter.layoutSpec.axis
        world.temporaryHandlesAndLayoutAdjusters.add \
          @addAsSiblingAfterMe newAdjuster, layoutSpec: newAdjuster._divisionBox
      if @parent?
        @parent._showResizeAndMoveHandlesAndLayoutAdjustersNoSettle()

  
  #: dialogs

  # Pop a one-line bubble telling a MESSAGE: what a gesture has to say ("There is nothing here for
  # this code to run against", a refusal, a compile error's words). A VALUE somebody asked to see has
  # its own funnel, _informOfValue. ⚠ The empty case is ABSENCE, not falsiness: code a person runs
  # can hand this `0`, `""` or `false` as its message, so this tests `msg?`, never `msg`, and an
  # absent message reads "undefined". The `toString?` arm is not defensiveness about ordinary
  # messages: an object built with a null prototype has no `toString` at all, and `String x` THROWS on
  # it rather than answering.
  inform: (msg) ->
    text =
      if not msg?           then "undefined"
      else if msg.toString? then msg.toString()
      else Object.prototype.toString.call msg
    # the bubble's title IS the message, so it reads as a sentence, never in a name header's capitals
    m = new MenuWdgt @, target: @, title: text, titleKind: "message"
    m.addMenuItem "OK"
    # the pointer comes to rest on the "OK" row (see popUpCenteredAtHand), so the click that
    # dismisses this bubble needs no aiming.
    m.popUpCenteredAtHand world

  # Pop a one-line bubble showing a VALUE (a text's "Show selection", a slider's "Show value"): its
  # code form where it has one, else its printed form (Utils.printedFormOf) -- `"color"`, `true`,
  # `new Point 3, 4`, `undefined`, a widget's `a RectangleWdgt`. Its title is DATA, shown as it is in
  # either lifetime, never re-cased (the "value" title kind, FrameWdgt._titleDisplayCase): a string
  # keeps its quotes and `true` its lower case. Every value has a text to show, absence included.
  _informOfValue: (value) ->
    m = new MenuWdgt @, target: @, title: Utils.printedFormOf(value), titleKind: "value"
    m.addMenuItem "OK"
    # the pointer comes to rest on the "OK" row, as an inform's does
    m.popUpCenteredAtHand world

  # The funnel to the Text/Number prompts. msg/callback are operands HERE — every
  # caller of this method supplies all three — but options on the constructors,
  # where SaveShortcutPromptWdgt supplies neither; this is the one place that
  # translates. opts: defaultContents, intendedWidth, floorNum, ceilingNum, isRounded, and
  # continuesTyping. The prompt opens by the hand with its default selected, so typing replaces it --
  # unless it takes over typing in progress (continuesTyping, said by the one caller that hands typing
  # over: StringWdgt.handOffToPopoutEditorIfOverflowing): then its caret stands at the end, nothing
  # selected (PromptWdgt.editMyFieldAsIOpen).
  prompt: (msg, target, callback, opts = {}) ->

    promptOpts = Object.assign {}, opts, msg: msg, callback: callback

    # dispatch on the numeric ceiling (the old slider condition): a numeric
    # prompt gets the slider, a plain one is text-only.
    if opts.ceilingNum? or WorldWdgt.preferencesAndSettings.useSliderForInput
      prompt = new NumberPromptWdgt @, target, promptOpts
    else
      prompt = new TextPromptWdgt @, target, promptOpts

    prompt.popUpAtHand()
    prompt.editMyFieldAsIOpen continuesTyping: opts.continuesTyping


  # E5-exempt: three operands, no hole — no caller skips one to reach a later one.
  pickColor: (msg, callback, defaultContents) ->
    colorPrompt = new ColorPromptWdgt @, @, msg: msg, callback: callback, defaultContents: defaultContents
    colorPrompt.popUpAtHand()

  #: inspecting

  # MY INSPECTOR, opened as the menus' Inspect row opens it: spawnInspector on me, a promise of the browser, refused
  # where I am destroyed.
  # scripting API
  inspect: ->
    @spawnInspector @

  # THE CODE A PERSON EDITS OF ME, opened: the inspector on what _memberToEdit names, the member chosen
  # (spawnInspector's opener). The action of my "Edit code" row (_addEditCodeMenuEntry). A widget that
  # names no code opens nothing.
  #   _memberToEdit is the ONE declaration a widget makes to be edited this way -- what code of mine a
  # person edits, and where: `{subject, member}`, the opener's own operands, or undefined. A capability
  # question, asked with `?()` and only by my own verbs: nothing on Widget answers it, so no widget's
  # member list grows a row for it (PaintToolButtonWdgt answers it: the tool class
  # made here that its name names, through its prototype, on its lead member).
  inspectMemberToEdit: ->
    edit = @_memberToEdit?()
    @spawnInspector edit.subject, member: edit.member  if edit?

  # the single inspector entry point. Every inspect path routes here:
  # the world menu and widget context-menu "Inspect" items, the "Dev -> Inspect"
  # item (MenusHelper), and a text editor's "Inspect selection". It opens the
  # inspector as a TOOL: a BROWSER of inspectors (InspectorBrowserWdgt), its first on
  # the inspectee, in a window of the browser's own extent, which supplies the chrome
  # and the resizer (InspectorBrowserWdgt.openInAWindowOn). Whatever the inspectee is,
  # the browser is the one thing opened: its inspector asks the member reference how its
  # subject is edited (MemberRef.of: a class's prototype is edited as its class,
  # through the class's meta-object), so no opener picks a kind of inspector. A browser
  # stands with no window too (`world.add new InspectorBrowserWdgt target`), and is
  # then resized by the halo, as any widget.
  # The inspector is the LAZY `meta-tools` part, and these two methods and the code browser's door
  # (MenusHelper.openCodeBrowser, under the same law) are the only places core reaches it. Two
  # consequences, both deliberate:
  #
  # ⚠⚠ 1. `if InspectorBrowserWdgt?` must never stand here. For an eager part that guard reads
  # "this artifact does not have it, do nothing"; for a lazy one the class is equally undefined
  # merely because nobody has fetched it yet, so the guard would silently swallow the user's click
  # forever. The two cases need opposite responses, and only a PART-level question separates them:
  # `world.parts.isAvailable` asks "did this artifact ship it at all" (a `lean` build did not, and
  # there is genuinely nothing to open), and the await handles "here, but not yet".
  #
  # ⚠⚠ 2. The class is named inside the whenAllLoaded callback. buildSystem/check-part-edges.js
  # requires a guard wherever core names a part-owned class, and for a lazy part the await IS the
  # guard: the gate reads every line indented under `whenAllLoaded [...]` as guarded by it. It reads
  # one line at a time, so a closure built ABOVE the await and called from inside it reads as
  # unguarded -- which is why each door builds its widget under the await.
  #
  # An inspector also reads class MEMBER MAPS, which exist only once the class source text has been
  # ingested -- and on a `sources: "lazy"` build that has deliberately not happened yet: the part says
  # so (parts.json `requiresSources`), so its load brings that text in first, and the await on the part
  # is the await on the text. And a subject can name PARTS it needs in before it is shown: a package of the code browser its own, whose classes
  # the source vault holds only once that part is in (InspectorWdgt.partsNeededToShow: a value of the
  # tool's partsNeededToShowMe, the parts this artifact ships) -- "Open in a new inspector" on a package
  # not loaded yet, as a press on its row loads it (ObjectListWdgt.chooseRow, decision D15). So the
  # part (with the text) and then the subject's parts are awaited here, in that order.
  # ⚠ Every already-loaded case stays SYNCHRONOUS (whenAllLoaded runs its callback inline): every build
  # the suite runs has all of them
  # long before anything asks, and deferring the open by even a microtask would move the inspector's
  # appearance a world cycle later -- which the SystemTest suite measures (it drives the world cycle
  # by cycle, ../Fizzygum-tests/DETERMINISM.md), across the ~15 tests that open one.
  #   opts.member names a member to open the inspector ON: once the window stands, that member is
  # chosen in it as a person's click on its row chooses it (InspectorBrowserWdgt.chooseMember), in
  # the same call as the open and under the same guard. A member the inspectee does not answer
  # chooses nothing, and the window stands with nothing chosen.
  #   opts.beside names a widget the inspector is opened APART from (ButtonWdgt.openInANewInspector):
  # the window lands beside the one that widget stands in rather than by the hand
  # (InspectorBrowserWdgt.openInAWindowOn says where, and what it does when that widget stands on no
  # desktop any more by the time the window opens).
  #   ANSWERS A PROMISE OF THE BROWSER it opened, once it stands (its member chosen where opts.member names
  # one), whether the opening ran inline or waited, so a program takes what it opened (a macro: `yield`); the
  # opening itself is never deferred by the answer. Undefined in it where nothing opened: a build shipping no
  # meta-tools, an inspectee destroyed during the waits. An inspectee destroyed before the call is REFUSED, by an
  # answer rejected with a Refusal, as a copy of a dead widget is refused (fullCopy).
  # scripting API
  spawnInspector: (inspectee, opts = {}) ->
    return Promise.reject new Refusal "The item you are\ntrying to inspect\nis dead!"  if inspectee?.destroyed
    return Promise.resolve undefined unless world.parts.isAvailable "meta-tools"
    Promise.resolve world.parts.whenAllLoaded ["meta-tools"], ->
      world.parts.whenAllLoaded (InspectorWdgt.partsNeededToShow inspectee), ->
        # door-callback law (PartsRegistry's header), guarding here rather than at each
        # whenAllLoaded hop because this runs after one more await (the subject's parts) — one
        # guard at the acting site covers every wait
        return if inspectee.destroyed
        browser = InspectorBrowserWdgt.openInAWindowOn inspectee, beside: opts.beside
        browser.chooseMember opts.member  if opts.member?
        browser

  # The console reads no class source text, so it is a part of its own, `console` (parts.json), and
  # opening one fetches that one class, never the text meta-tools brings. See spawnInspector above
  # for why the guard is part-level and the console is built under the await.
  createConsole: ->
    return unless world.parts.isAvailable "console"
    world.parts.whenAllLoaded ["console"], =>
      # door-callback law (PartsRegistry's header): I can die while the part is in flight
      return if @destroyed
      consoleWdgt = new ConsoleWdgt @
      world.openFrameWith consoleWdgt, (new Point 285, 290), world.hand.position().subtract(new Point 50, 100)

  #: structure

  # I COME TO `place` ON `whereToAddIt` (the desktop unless said) AS MY WHOLE FIGURE, kept within it: the one way a
  # widget that rests somewhere else -- in the bin, on the shelf, on another surface -- is brought back (a
  # shortcut's bring-up and the bin's opener, each at the centre of what was pressed; an app's one window launched
  # again, by the hand: WindowedApp). A widget turned or scaled lives on an island (_enclosingIslandFigure), and a
  # re-home never takes it out of one: the island would stay behind, empty, and the widget would come back
  # upright. So my figure takes the act when it is not me. Answers what came: the figure.
  spawnAt: (place, whereToAddIt = world) ->
    figure = @_enclosingIslandFigure()
    return figure.spawnAt place, whereToAddIt  unless figure is @
    whereToAddIt.add @
    @_applyMoveTo place
    @_moveWithin whereToAddIt
    @
    
  
  #: menus
  
  # context Menus are whatever appears when one right-clicks
  # on something. It could be a custom menu, or the standard
  # menu on the desktop, or a menu to disambiguate which
  # widget it's being selected...
  buildContextMenu: ->

    # a parent may take over my menu (and merge some of my entries): then it opens the menu
    # (_widgetToAskMenuTo)
    widgetToAskMenuTo = @_widgetToAskMenuTo()

    if world.isDevMode
      hierarchyMenuWidgets = widgetToAskMenuTo.getHierarchyMenuWidgets()
      # if the widget is attached to the world then there is no
      # disambiguation to do, just build the context menu.
      # Same if there would be one only entry in the hierarchyMenu
      # then again just build the context menu for that entry.
      # Otherwise we actually have to build the spacial
      # demultiplexing menu.
      if widgetToAskMenuTo.parent is world
        return widgetToAskMenuTo.buildWidgetContextMenu()
      else if hierarchyMenuWidgets.length < 2
        return hierarchyMenuWidgets[0].buildWidgetContextMenu()
      else
        return widgetToAskMenuTo.buildHierarchyMenu hierarchyMenuWidgets

    # USER MODE builds no widget's menu, so a right-click or a press-and-hold climbs on to the desktop's
    # (ActivePointerWdgt.openContextMenuAtPointer) -- unless I name code a person edits (_memberToEdit):
    # then I build a menu of my own holding that row, titled by my name, the way a person reaches
    # that code in user mode (_addEditCodeMenuEntry), and after it the rows I offer a person in user mode,
    # when I offer any (_addUserModeMenuEntries, asked through ?(): a paint tool's cell offers "Make my
    # own" and "Paint verbs" there, and a tool made here its Remove). Or unless I name a thing to open in a new
    # inspector (ButtonWdgt.toOpenInANewInspector: a row of an inspector's list, its class button, a step
    # of its trail; asked where I offer the rows it builds, the method sent): then a menu of my own
    # holding my rows for that thing (ButtonWdgt.addMenuEntriesForWhatIName: "Open in a new inspector",
    # and a class's method's "Move to category"), titled by the thing's name AS IT IS WRITTEN, the words
    # I show -- data, never re-cased (titleKind "value": a member's name, a class's, shown as the list
    # and the trail show them, FrameWdgt._titleDisplayCase). The climb from my label reaches me first.
    # Or unless I offer rows a person uses in user mode (_addUserModeMenuEntries, asked through ?()):
    # while I offer them I answer my menu's title (_userModeMenuTitle: the person's word for what they
    # pressed -- a drawing's canvas offers its "Canvas size…" there, titled by the pane showing it), and
    # I get a menu of my own holding them; while I offer none I answer no title, and the climb goes on.
    else if (edit = @_memberToEdit?())?
      menu = new MenuWdgt @, target: @, title: @colloquialName()
      @_addEditCodeMenuEntry menu, edit
      @_addUserModeMenuEntries? menu
      menu
    else if @addMenuEntriesForWhatIName? and (thing = @toOpenInANewInspector())?
      menu = new MenuWdgt @, target: @, title: thing.name, titleKind: "value"
      @addMenuEntriesForWhatIName menu
      menu
    else if @_addUserModeMenuEntries? and (title = @_userModeMenuTitle())?
      menu = new MenuWdgt @, target: @, title: title
      @_addUserModeMenuEntries menu
      menu

  # THE WIDGET A RIGHT-CLICK ON ME ASKS FOR ITS MENU: the innermost of me and my parents that takes over
  # and merges its children's menus, else me -- scrollable text, text inside a ViewportWdgt, opens its
  # viewport's menu, which merges the text's entries. The FIELD is the single truth
  # (takesOverAndMergesChildrensMenus: Widget's default false, TextAreaWdgt sets it true); old saved
  # documents are normalized at load (SimpleTextPanelWdgt._afterDeserialization). Asked by my menu's build
  # (buildContextMenu) and by whether a developer's right-click reaches my own menu (developerMenuReachesMe).
  _widgetToAskMenuTo: ->
    (@allParentsTopToBottomSuchThat (m) -> m.takesOverAndMergesChildrensMenus)[0] ? @

  # DOES A DEVELOPER'S RIGHT-CLICK REACH MY OWN MENU, its rows acting on ME? My menu is reached while no
  # container above me takes it over (_widgetToAskMenuTo answers me, as my menu's build asks it) and I
  # stand on the desktop or among the widgets the hierarchy menu lists for me (getHierarchyMenuWidgets,
  # which leaves out a construct's internal structure: a viewport's plane, a window's strip, a band's
  # spaces); and its Duplicate and its Delete both act on my FIGURE (_enclosingIslandFigure: the copy
  # duplicateMenuAction makes, the widget _closeNoSettle files), which must be me: the sole content of a
  # transform island is copied and filed WITH its island, never on its own. This is all the two rows
  # share; each has a guard of its own, which the asker asks beside this: the Duplicate row's opt-out
  # (refusesDuplication), and where a copy made beside me can go (copyPlaceBesideMe); the Delete's
  # redirect to my window (windowClosedInMyPlace). In developer mode only does the menu stand
  # (buildContextMenu); the mode is the asker's to read. Asked by an inspector's Children list
  # (ObjectListWdgt.verbApplies), and by a program's nest (embed), which moves what a menu's "Pick up" lifts and
  # refuses a part no right-click reaches.
  developerMenuReachesMe: ->
    return false  unless @_widgetToAskMenuTo() is @
    return false  unless @parent is world or @ in @getHierarchyMenuWidgets()
    @_enclosingIslandFigure() is @

  getHierarchyMenuWidgets: ->
    hierarchyMenuWidgets = []
    # Spacial multiplexing
    # (search "multiplexing" for the other parts of
    # code where this matters)
    # There are two interpretations of what this
    # list should be:
    #   1) all widgets "pierced through" by the pointer
    #   2) all widgets parents of the topmost widget under the pointer
    # 2 is what is used in Cuis
    parents = @allParentsTopToBottom()
    parents.forEach (each) ->
      # only add widgets that have a menu, and
      # leave out the world itself and the widgets that are about
      # to be destroyed
      if (each.buildWidgetContextMenu) and (each isnt world) and (!each.anyParentPopUpMarkedForClosure())
        # leave out a construct's internal structure — there is no need for the user to know
        # or have access to it. Two declarations decide (scroll-frame role plan P3):
        # * the PARENT hides a contained widget (a viewport hides its contents panel —
        #   plain pane or stack alike — and a folder window hides its viewport): the
        #   hidesContainedWidgetFromHierarchyMenu ?() query;
        # * the widget hides ITSELF (a CommandPanelWdgt, the internal body of a menu /
        #   prompt / list): the hiddenFromHierarchyMenu ?() query.
        if (!(each.parent?.hidesContainedWidgetFromHierarchyMenu? each)) and
         (!each.hiddenFromHierarchyMenu?())
          hierarchyMenuWidgets.push each

    hierarchyMenuWidgets
  
  # When user right-clicks on a widget that is a child of other widgets,
  # then it's ambiguous which of the widgets she wants to operate on.
  # An example is right-clicking on a ToolTipWdgt: did she
  # mean to operate on the speech bubble or did she mean to operate on
  # the text widget contained in it?
  # This menu lets her disambiguate.
  # One row per widget, innermost first, each reading the widget's row name, told apart from the
  # other rows' (CommandPanelWdgt.rowLabelsNaming). Led, while a widget of the hierarchy names a thing
  # to open in a new inspector (the first that does, innermost first, asked where it offers the rows
  # it builds, the method sent: ButtonWdgt.toOpenInANewInspector), by that thing's rows and a line
  # (ButtonWdgt.addMenuEntriesForWhatIName: "Open in a new inspector", and a class's method's "Move to
  # category"): the rows, first, of the menu a developer's right-click on it already opens.
  buildHierarchyMenu: (widgetsHierarchy) ->
    if !widgetsHierarchy?
      widgetsHierarchy = @getHierarchyMenuWidgets()
    menu = new MenuWdgt @, target: @
    opener = widgetsHierarchy.find (each) -> each.addMenuEntriesForWhatIName? and each.toOpenInANewInspector()?
    if opener?
      opener.addMenuEntriesForWhatIName menu
      menu.addLine()
    labels = CommandPanelWdgt.rowLabelsNaming widgetsHierarchy
    widgetsHierarchy.forEach (each, i) ->
      menu.addMenuItem labels[i], each, "popupDeveloperMenu", closesUnpinnedPopUps: false, opensSubmenu: true, representsAWidget: true

    menu

  popupDeveloperMenu: (widgetOpeningThePopUp)->
    @buildWidgetContextMenu(widgetOpeningThePopUp).popUpAtHand()

  popUpColorSetter: ->
    @pickColor "color:", "setColor", Color.BLACK


  transparencyPopout: (menuItem)->
    @prompt menuItem.parent.promptTitleAsking("alpha\nvalue:"), @, "setAlphaScaled",
      defaultContents: (@alpha * 100).toString()
      floorNum: 1
      ceilingNum: 100
      isRounded: true

  # the pinout debug overlay lives in its own dev-only collaborator (src/PinoutsOverlay.coffee),
  # reached through a soak so a build without it simply has no pinouts. These two stay here
  # because they are the widget's own context-menu ACTIONS (MenusHelper wires the menu items
  # to these names on the target widget).
  # ⚠ They take NOTHING: the menu wires them onto the very widget being pinouted, so the subject is
  # the RECEIVER. Four dispatcher slots here would only route `@` back in as an argument — and did,
  # which is what made the one macro caller write `w.showOutputPins undefined, w`.
  showOutputPins: ->
    world.pinouts?.show @

  removeOutputPins: ->
    world.pinouts?.remove @

  buildBaseWidgetClassContextMenu: (widgetOpeningThePopUp) ->

    # what code of mine a person edits (_memberToEdit), asked ONCE and FIRST, before my menu exists, its
    # answer handed to my "Edit code" row (_addEditCodeMenuEntry): the question is a widget's own code,
    # which may throw, and a menu built before it would be left behind, never shown and never
    # destroyed
    edit = @_memberToEdit?()

    # titled with my HUMAN name, the one a sentence would use ("rectangle"), which my header shows in
    # capitals; never my class name
    menu = new MenuWdgt widgetOpeningThePopUp, target: @, title: @colloquialName()

    # ONE widget context menu — no isIndexPage fork; "Duplicate" is copy-IN-PLACE everywhere (D2).
    # See docs/archive/build-arc-3-phase-7-menu-topology.md.
    menu.addMenuItem "Color…", @, "popUpColorSetter", toolTip: "choose another color \nfor this widget"
    menu.addMenuItem "Transparency…", @, "transparencyPopout", toolTip: "set this widget's\nalpha value"
    menu.addMenuItem "Resize/move…", @, "showResizeAndMoveHandlesAndLayoutAdjusters", toolTip: ("show a handle\nwhich can be floatDragged\nto change this widget's" + " extent")
    menu.addLine()
    # opt-out capability (?-dispatched, nothing on Widget): the bin opener refuses duplication —
    # the bin is one singleton, so a second opener could only alias it while its arrow-less icon
    # promises the thing itself (the arrow contract, reference-widgets plan §4.4). An inspector's
    # Children list asks the same capability before it offers its Duplicate (ObjectListWdgt.verbApplies).
    if !@refusesDuplication?()
      menu.addMenuItem "Duplicate", @, "duplicateMenuAction", toolTip: "make a copy"
    menu.addMenuItem "Save to file…", @, "saveToFile", toolTip: "save this widget\nto a *.fzw.json file"
    menu.addMenuItem "Create shortcut", @, "createReferenceFromMenu", toolTip: "creates a reference to this wdgt and leaves it on the desktop"
    menu.addMenuItem "Pick up", @, "pickUpMenuAction", toolTip: "disattach and put \ninto the hand"
    menu.addMenuItem "Attach", @, "attach", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "stick this widget\nto another one"
    menu.addMenuItem "Inspect", @, "inspect", toolTip: "open a window\non all properties"
    @_addEditCodeMenuEntry menu, edit
    menu.addLine()

    # capability, instead of `(parent instanceof PanelWdgt) and !(parent instanceof ViewportWdgt)`
    # (type-test-elimination ε) — see PanelWdgt.childrenCanLockToMe
    if @parent?.childrenCanLockToMe?()
      if @parent == world
        whereToOrFrom = "desktop"
      else
        whereToOrFrom = "panel"
      if @isLockingToPanels
        menu.addMenuItem "Unlock from " + whereToOrFrom, @, "toggleIsLockingToPanels", toolTip: "make this widget\nunmovable"
      else
        menu.addMenuItem "Lock to " + whereToOrFrom, @, "toggleIsLockingToPanels", toolTip: "make this widget\nmovable"

    # "Hide" leaves a widget with no product way back (only the dev tools can bring it round), so
    # it is dev-gated rather than page-gated. Same for the unrecoverable "Destroy".
    if world.isDevMode
      menu.addMenuItem "Hide", @, "hide"

    if @isFrame?()
      menu.addMenuItem "Close", @, "closeAsAStep"
    else
      menu.addMenuItem "Delete", @, "closeAsAStep"

    # only when it DIFFERS from the row above: with no inbound liveness edge, close/delete
    # already files binward and the drain keeps it there — the row would be a synonym paying
    # menu rent (reference-widgets plan §4.3; the P2 bind-row lesson).
    if @_wouldTrashSeverAnything()
      menu.addMenuItem "Move to trash", @, "moveToTrash", toolTip: "sever every shortcut and wire\npointing at this widget,\nthen file it in the bin"

    # The dev/test tail. Each entry is gated on what makes it MEANINGFUL rather than on which page
    # we are: "Dev" and "Destroy" on dev mode, "Test menu" on the demo family actually shipping
    # (a production build has no `demoMenus` at all).
    if world.isDevMode
      menu.addLine()
      menu.addMenuItem "Dev", menusHelper, "popUpDevToolsMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "dev tools"
      # ⚠ target is `world`, NOT `@`. The action has to live on ONE class, and putting it on Widget
      # adds a public member to every widget's prototype -- which the inspector faithfully lists, so
      # it churns the inspector-list reference screenshots for a method that has nothing to do with
      # the widget being inspected. The menu machinery passes the widget through the ARGUMENTS
      # (`@target[@action].call @target, @, @subjectOfAction`) rather than
      # through the target, so the action receives the same widget whatever the target is.
      menu.addMenuItem "Test menu", world, "popUpDemoTestMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "debugging and testing operations"  if world.parts.isAvailable "demos"
      menu.addMenuItem "Destroy", @, "fullDestroy"

    menu

  # MY "Edit code" ROW, while I name code a person edits: it opens the inspector on that code
  # (inspectMemberToEdit), the one way in, for a finger and a mouse both. The one statement of the row,
  # in the two menus that offer it: my base menu (dev mode) and, in user mode, the one-row menu I then
  # build (buildContextMenu). `edit` is my _memberToEdit's answer, handed to me by the menu that asks it
  # before it exists (the question may throw: buildBaseWidgetClassContextMenu says why), so I ask
  # nothing myself; while it is undefined I add no row.
  # No "…": opening a window asks nothing more.
  _addEditCodeMenuEntry: (menu, edit) ->
    menu.addMenuItem "Edit code", @, "inspectMemberToEdit", toolTip: "edit this code\nin an inspector"  if edit?

  # Widget-specific menu entries are basically the ones
  # beyond the generic entries above.
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    if @layoutSpec?.isStackElementActive?()
      # it could be possible to figure out layouts when the vertical
      # stack doesn't contrain the content widths but it's rather
      # more complicated so we are not doing it for the time
      # being
      if @parent?.constrainContentWidth
        @layoutSpec.addWidgetSpecificMenuEntries widgetOpeningThePopUp, menu
    # a DIVISION cell gets its spec's own submenu ("Layout in row" / "Layout in column" — desired/max
    # size + cross-alignment), through the one step a cell whose box is no user knob overrides
    else if @layoutSpec?.isDivisionElement?()
      @_addMyDivisionCellMenuEntries widgetOpeningThePopUp, menu
    # a DIVISION container — or a drop-slot-hosting CONTENT stack (a document's inner
    # stack) — gets the layout-scaffold toggle: "Edit layout" shows the drop-slot adders
    # between the cells (fetching the lazy authoring part that carries them), "Done
    # editing layout" removes them
    if @_divisionChildrenAxis()? or @hostsContentStackDropSlots?()
      @addLayoutEditingMenuEntries menu

  # MY DIVISION CELL'S SUBMENU, offered while a division places me: my spec's own entries
  # (DivisionStackLayoutSpec.addWidgetSpecificMenuEntries). The layout chrome offers none
  # (LayoutChromeWdgt): its division box is machinery working state, not a user knob.
  _addMyDivisionCellMenuEntries: (widgetOpeningThePopUp, menu) ->
    @layoutSpec.addWidgetSpecificMenuEntries widgetOpeningThePopUp, menu

  # The edit-layout toggle pair, on whatever widget OWNS the scaffold — called on self by
  # the gate above, and by a VIEWPORT on its contained stack (a document surfaces the
  # toggle on its own menu while the entries TARGET the inner stack, which is what the
  # user means by "the document's layout" — VerticalStackViewportWdgt).
  addLayoutEditingMenuEntries: (menu) ->
    menu.addLine()
    if @_showsAdders
      menu.addMenuItem "Done editing layout", @, "removeAdders", toolTip: ""
    else
      menu.addMenuItem "Edit layout", @, "editLayout", toolTip: "show drop-slots between the cells, to add or drop in new ones"

  buildWidgetContextMenu: (widgetOpeningThePopUp) ->
    menu = @buildBaseWidgetClassContextMenu widgetOpeningThePopUp
    @addWidgetSpecificMenuEntries widgetOpeningThePopUp, menu

    if @addShapeSpecificMenuItems?
      menu = @addShapeSpecificMenuItems menu
    menu

  #: pins and dataflow
  calculateAlphaScaled: (alpha) ->
    if typeof alpha is "number"
      unscaled = alpha / 100
      return Math.min Math.max(unscaled, 0.1), 1
    else
      newAlpha = parseFloat alpha
      unless isNaN newAlpha
        unscaled = newAlpha / 100
        return Math.min Math.max(unscaled, 0.1), 1

  setPadding: (padding) ->
    if @paddingTop != padding or @paddingBottom != padding or @paddingLeft != padding or @paddingRight != padding
      @paddingTop = padding
      @paddingBottom = padding
      @paddingLeft = padding
      @paddingRight = padding
      @_changed()

    return padding

  setPaddingTop: (padding) ->
    if padding
      unless @paddingTop == padding
        @paddingTop = padding
        @_changed()

    return padding

  setPaddingBottom: (padding) ->
    if padding
      unless @paddingBottom == padding
        @paddingBottom = padding
        @_changed()

    return padding

  setPaddingLeft: (padding) ->
    if padding
      unless @paddingLeft == padding
        @paddingLeft = padding
        @_changed()

    return padding

  setPaddingRight: (padding) ->
    if padding
      unless @paddingRight == padding
        @paddingRight = padding
        @_changed()

    return padding

  setAlphaScaled: (alpha) ->
    if alpha
      alpha = @calculateAlphaScaled alpha
      unless @alpha == alpha
        @alpha = alpha
        @_changed()

    return alpha

  #: menus

  newParentChoice: (ignored, theWidgetToBeAttached) ->
    # this is what happens when "each" is
    # selected: we attach the selected widget
    # double-settle-sanctioned: deliberate SEQUENTIAL pair — @add self-settles the attach, then the
    # trailing settle flushes the Viewport re-fit once; one extra flush, idempotent with @add's
    # (see the long CONVERT comment below).
    @add theWidgetToBeAttached
    # I just attached the selected widget; if I am a viewport my contents changed, so re-fit my contents +
    # scrollbars. SELF-SETTLE it (CONVERT, end-of-cycle-flush-drawdown): this menu action is a DISCRETE public
    # mutation, so the re-fit must flush at the action, not ride the per-frame end-of-cycle flush. @add already
    # self-settled the attach; the _reFitContainer re-fit (NEEDED when the widget attaches directly, so @add took
    # the no-re-fit `super` path) now self-settles too -- one extra flush, idempotent with @add's. The
    # _reLayoutChildrenAndScrollbars? pre-guard keeps this Viewport-only -- only ViewportWdgt + subclasses
    # (incl. ListWdgt) define it; any other widget is a no-op (replacing `if @ instanceof ViewportWdgt`). NB it
    # is intentionally narrower than _reFitContainer's own _reLayoutChildren? gate (which also matches Window/Stack).
    @_settleLayoutsAfter(=> @_reFitContainer()) if @_reLayoutChildrenAndScrollbars?

  newParentChoiceWithHorizLayout: (ignored, theWidgetToBeAttached) ->
    # this is what happens when "each" is
    # selected: we attach the selected widget
    # double-settle-sanctioned: deliberate SEQUENTIAL pair, exactly as newParentChoice above.
    # It joins me as a DIVISION CELL, along the axis my cells already run: a division stack has ONE
    # axis (_divisionChildrenAxis reports a mix on every pass), so a widget attached into a column --
    # a border scaffold's, an inspector's bands -- becomes one more cell down it, whatever axis its
    # own box last had. With no cell of mine yet it starts a horizontal row, as this row's name says.
    @add theWidgetToBeAttached, layoutSpec: theWidgetToBeAttached.divisionBox(@_divisionChildrenAxis() ? 'x')
    # SELF-SETTLE my contents/scrollbar re-fit exactly as newParentChoice above (CONVERT, discrete menu action;
    # Viewport-only pre-guard; @add already self-settled the attach).
    @_settleLayoutsAfter(=> @_reFitContainer()) if @_reLayoutChildrenAndScrollbars?

  # Shared body of attach / attachWithHorizLayout: a menu of the plausible new parents (minus the current
  # parent); each item invokes `newParentActionName` on the chosen widget. The two entry points differ ONLY
  # in that action name. Ordinary widget behaviour, so a Widget method (not a global). attachWithHorizLayout
  # keeps its homepage-exclusion markers -- this shared helper is included (attach ships), the excluded caller
  # is stripped. `menuItem` is the row that asked (slot 1 of its dispatch), the menu's opener, so the menu
  # stands beside that row (MenuWdgt.popUpAtHand).
  _attachToChosenParent: (menuItem, newParentActionName) ->
    choices = world.plausibleTargetAndDestinationWidgets @

    # my direct parent might be in the
    # options which is silly, leave that one out
    choicesExcludingParent = []
    choices.forEach (each) =>
      if each != @parent
        choicesExcludingParent.push each

    if choicesExcludingParent.length > 0
      # a chooser's header NAMES what its rows offer; each row names its widget
      menu = new MenuWdgt menuItem, target: @, title: "new parent"
      labels = CommandPanelWdgt.rowLabelsNaming choicesExcludingParent
      choicesExcludingParent.forEach (each, i) =>
        menu.addMenuItem labels[i], each, newParentActionName, representsAWidget: true
    else
      # the ideal would be to not show the
      # "attach" menu entry at all but for the
      # time being it's quite costly to
      # find the eligible widgets to attach
      # to, so for now let's just calculate
      # this list if the user invokes the
      # command, and if there are no good
      # widgets then show some kind of message.
      menu = new MenuWdgt menuItem, target: @, title: "no widgets to attach to", titleKind: "message"
    menu.popUpAtHand()

  attach: (menuItem) ->
    @_attachToChosenParent menuItem, "newParentChoice"

  attachWithHorizLayout: (menuItem) ->
    @_attachToChosenParent menuItem, "newParentChoiceWithHorizLayout"
  
  #: drag and drop

  toggleIsLockingToPanels: ->
    @isLockingToPanels = not @isLockingToPanels

  lockToPanels: ->
    @isLockingToPanels = true

  _unlockFromPanels: ->
    @isLockingToPanels = false

  #: edit mode

  # ---------------------------------------------------------------------
  # locking of contents

  # The "Enable editing" / "Disable editing" rows name these verbs themselves: a menu row dispatches
  # ButtonWdgt's fixed 4-slot call (`@target[@action].call @target, theButton, subject, arg1, arg2`),
  # and no verb of this family, nor any override of it, takes a parameter.

  # SELF-SETTLE (single-mutation tier): unlock the contents settle-free, then flush ONCE (mirror of
  # disableDragsDropsAndEditing). Any entry point self-settles, so ordering vs world.add no longer matters;
  # the idempotency guard + per-child work live in the core.
  # A program's "Enable editing", the row's and a window's pencil's: what I hold can be dragged in and out and
  # edited in place. Read back by isInEditMode.
  # scripting API
  enableDragsDropsAndEditing: ->
    @_settleLayoutsAfter => @_enableDragsDropsAndEditingNoSettle()

  _enableDragsDropsAndEditingNoSettle: ->

    if @dragsDropsAndEditingEnabled
      return
    @dragsDropsAndEditingEnabled = true
    # MY MODE FLIPPED (past the guard above), so I tell the world I stand in, which announces it to
    # whatever reads a mode: its editing tools, and a text's editing rows in a menu left open
    # (WorldWdgt.noteEditModeChanged). Every core that writes this flag tells it, the disable core
    # below and ViewportWdgt's two included; the flag written on my @contents further down needs no
    # telling of its own, since it flips with me. The world asked is the root I stand under, never
    # the global one: a widget can flip while detached (a toolbar locks itself as it is built) or
    # while the world it stands in is being built, and a root that is no world answers nothing (?).
    @root().noteEditModeChanged?()
    # ... and I repaint whole: a look inside me may read my mode (a payload button's grip asks the view
    # mode around it, then its holder: LabelButtonAppearance._paintLiftableGrip), and a flip moves
    # nothing that would repaint it
    @_fullChanged()

    if @contents?
      whereToAct = @contents
      if whereToAct.dragsDropsAndEditingEnabled
        return
      whereToAct.dragsDropsAndEditingEnabled = true
    else
      whereToAct = @


    @parent?.showEditModeInBar?()
    whereToAct.dragsDropsAndEditingEnabled = true

    whereToAct.enableDrops()

    childrenInLayout = @childrenInLayout whereToAct

    # THE EDIT-MODE GRANT: every text item of what I flip is made editable, a label built without it
    # included. Taking it back is no flip's business: in view mode a text refuses typing by asking
    # where it stands (StringWdgt.isTextEntryField), so the flip to view mode writes nothing on it.
    if childrenInLayout?
      for each in childrenInLayout
        each._unlockFromPanels()
        each.contrastOutFromPanelColor?()
        if each.isEditable?
          each.isEditable = true


  # SELF-SETTLE (single-mutation tier): lock the contents settle-free, then flush ONCE. Any entry point (the edit
  # button, the "Disable editing" menu, or a construction-time call) self-settles -- so calling this before or after
  # world.add is equally legal (an orphan defers in-flush, orphan-settledness). Idempotency guard + per-child work
  # live in the core; world.stopEditing routes to the NON-settling _stopEditingNoSettle (a caret teardown re-fits its
  # text, so the public stopEditing self-settles -- reaching it inside this flush would throw).
  # A program's "Disable editing", the row's and a window's pencil's: a program's way to lock a widget for
  # viewing. A mode held FIXED -- mine or, for a window, my content's (alwaysInEditMode: a folder window, the
  # bin, the links to them) -- is never given up, and no row or pencil offers to: a program's call is refused
  # before anything changes. Read back by isInEditMode.
  # thin-wrap-exempt: the refusal is the program's alone -- the core is also the step a container's own lock
  # runs on what it holds (a viewport's, a page's, a window's content), where a fixed mode stays on and says nothing
  # scripting API
  disableDragsDropsAndEditing: ->
    throw new Refusal "This is always\nin edit mode"  if @alwaysInEditMode or @contents?.alwaysInEditMode
    @_settleLayoutsAfter => @_disableDragsDropsAndEditingNoSettle()

  _disableDragsDropsAndEditingNoSettle: ->
    # a mode held FIXED stays on: a folder, the bin and the links to them (alwaysInEditMode) take widgets
    # and give them up by their job, so my flag stays true and I answer edit mode by it (isInEditMode).
    # A program's call is refused before it reaches me (disableDragsDropsAndEditing); a core reached
    # another way leaves the mode on
    return if @alwaysInEditMode
    if !@dragsDropsAndEditingEnabled
      return
    @dragsDropsAndEditingEnabled = false
    # (told, and repainted whole, as in the enable core above)
    @root().noteEditModeChanged?()
    @_fullChanged()

    if @contents?
      whereToAct = @contents
      if !whereToAct.dragsDropsAndEditingEnabled
        return
      whereToAct.dragsDropsAndEditingEnabled = false
    else
      whereToAct = @


    @parent?.showViewModeInBar?()
    whereToAct.disableDrops()

    whereToAct.dragsDropsAndEditingEnabled = false

    childrenInLayout = @childrenInLayout whereToAct

    if childrenInLayout?
      for each in childrenInLayout
        each.lockToPanels()
        each.blendInWithPanelColor?()

    # AN EDIT OPEN INSIDE WHAT I FLIPPED ends here, at any depth, when its text takes no typing in view
    # mode. I write nothing on the text: it refuses typing by asking where it stands
    # (StringWdgt.isTextEntryField), so an input its author declares live (takesTypingInViewMode) keeps
    # its edit, and an edit outside what I flipped is not mine to end. isAncestorOf answers yes for the
    # widget itself too, so an edit of whereToAct itself is asked the same question.
    caret = world.caret
    if caret? and whereToAct.isAncestorOf(caret.target) and not caret.target.isTextEntryField()
      world._stopEditingNoSettle()


  #: drag and drop

  # ---------------------------------------------------------------------

  _beforeBeingGrabbed: ->
    @_unlockFromPanels()
    @_setLayoutSpec undefined

  #: pins and dataflow

  # ── the PIN protocol ─────────────────────────────────────────────────────────────────────────
  # A PIN is a named property the dataflow can write, read, or both (PinSpec). `pins` is the whole
  # declaration: what I offer as a SINK. One list, whatever the kind -- so a pin that accepts any
  # value is declared once, and a pin that can be READ says so (both impossible to state while the
  # declaration was one write-only `[labels], [setterMethodNames]` table per kind).
  #
  # A subclass declares its own pins by concatenating onto `super`:
  #     pins: -> super().concat [ new PinSpec "value", "numerical", set: "setValue", get: "getValue" ]
  #
  # ⚠ Most of the pins below are WRITE-ONLY, and that is the honest state of the tree, not an
  # oversight: `@color` / `@alphaScaled` / the paddings are all readable FIELDS, but no reader
  # METHOD exists for them, and a pin's `get` is a promise the dataflow will dispatch by name.
  # Declaring a reader that isn't there would fabricate a contract (PinSpec's header).
  #
  # ⚠ `width` / `height` are write-only ON PURPOSE even though `width()` and `height()` are right
  # there. A readable pin is a licence to BIND, and nothing binds these: no consumer has ever wanted
  # to track a widget's width.
  #   ⭐ That is a positive choice, not a restriction. The one-way layout↔dataflow law permits a
  # readable geometry pin: connector §P8 measured and narrowed it to "layout may never markStale, but
  # it MAY markNonValueChange", and the feared one-frame shear does not occur on any path a gesture
  # drives (doOneCycle plays input BEFORE the dataflow station). ViewportWdgt's `scroll x` /
  # `scroll y` are readable on exactly that licence. So the bar for a readable geometry pin is a real
  # CONSUMER, not the law -- add the reader when something needs to track it.
  pins: ->
    declared = [
      new PinSpec "color",            "color",     set: "setColor"
      new PinSpec "background color", "color",     set: "setBackgroundColor"
      new PinSpec "width",            "numerical", set: "_applyWidth"
      new PinSpec "height",           "numerical", set: "_applyHeight"
      new PinSpec "alpha 0-100",      "numerical", set: "setAlphaScaled"
      new PinSpec "padding",          "numerical", set: "setPadding"
      new PinSpec "padding top",      "numerical", set: "setPaddingTop"
      new PinSpec "padding bottom",   "numerical", set: "setPaddingBottom"
      new PinSpec "padding left",     "numerical", set: "setPaddingLeft"
      new PinSpec "padding right",    "numerical", set: "setPaddingRight"
    ]
    # my appearance contributes its shape's own pins (BoxyAppearance's corner radius) -- the shape is
    # a collaborator, so its pins are declared where the shape is, not repeated on every widget that
    # can wear it.
    return declared.concat (@appearance?.pins?() ? [])

  # The pins a source of `kind` can actually DRIVE: read-only pins are dropped (nothing can drive
  # them), duplicates are resolved by SETTER NAME keeping the first (so an inherited declaration
  # wins over a subclass re-declaration of the same pin), and the result is sorted by label because
  # that is the order the "target property" chooser presents.
  #   Passing no kind (or "any") asks for every drivable pin.
  # ⚠ Dedup is by setter name ON THE RECORD. The array version deduped its two arrays INDEPENDENTLY
  # with two separate Sets, so a label repeated against a different setter (or the reverse) shifted
  # one array and not the other and silently paired every later label with the wrong setter. That
  # whole failure mode is gone by construction: a pin is one object.
  pinsOfKind: (kind) ->
    seenSetterNames = new Set()
    matching = []
    for pin in @pins()
      continue if pin.isReadOnly()
      continue unless pin.acceptsKind kind
      continue if seenSetterNames.has pin.setterName
      seenSetterNames.add pin.setterName
      matching.push pin
    matching.sort (a, b) ->
      if a.label < b.label then -1 else if a.label == b.label then 0 else 1
    return matching

  # Find one of my pins by its LABEL -- the pin's identity. Every pin has one (a read-only pin has
  # no setter to be named by), it is unique within a widget's pin set, and it is what the menu
  # shows. This is how a class points at its own principal pin.
  pinLabelled: (label) ->
    for pin in @pins()
      return pin if pin.label is label
    return undefined

  # The OTHER lookup, by setter name: "a wire wrote this action; which pin did it write?" -- since a
  # wire stores its `@action` as the setter's name. It is what lets a control BOUND to me re-read the
  # very property it drives, with no second field naming that property: SliderWdgt.reflectTarget, the
  # reverse half of a scrollbar's wire (connector plan §P8).
  pinDrivenBy: (setterName) ->
    for pin in @pins()
      return pin if pin.setterName is setterName
    return undefined

  # The one pin whose value this widget offers when asked for its value with no pin named -- to a
  # spreadsheet reference, or to the dataflow drain. Declared per class as `principalPinLabel`;
  # a widget that declares none simply has no exported value.
  principalPin: ->
    return undefined unless @principalPinLabel?
    return @pinLabelled @principalPinLabel

  # MY WIRES, AS WHOEVER WANTS THEM ASKS FOR THEM (Wiring: its verbs make and cut them, its fire tells
  # the dataflow my value moved, its rows offer them in my menu). Answered only by a widget that
  # produces a value (producesPinKind); any other answers nothing, which is the capability test itself:
  # `aWidget.wiring()?.wireTo …` wires what can drive and passes over what cannot. One is made at each
  # ask: it keeps nothing but me, the wires being my own (wires).
  # scripting API
  wiring: ->
    new Wiring @ if @producesPinKind?

  #: storage

  # The GRAPH EDGES I hold OUT of myself, as [{kind, to}] with kind one of 'flow' | 'command' |
  # 'reference' and `to` another WIDGET (docs/archive/graph-edges-and-lifecycle-plan.md §4.2, the
  # three-edge model). DERIVED on demand from the fields that already persist -- my wire list, a
  # button's target, a shortcut's referent -- and deliberately backed by NO standing
  # edge index (decision G4 there: `@target` has no write funnel to hook one to, menu chrome would
  # churn it, and no reverse-query consumer exists). A contributor concatenates onto `super`
  # exactly as `pins` does. Containment is NOT enumerated here: the tree is read through its own, richer methods
  # (children/parent), and every consumer of this protocol treats the subtree specially anyway.
  #   What every widget holds, enumerated here: its WIRES, as FLOW edges. The SERIALIZED truth (wires),
  # not the engine's derived records: the index also carries consumer-declared firesOnAnyChange
  # subscriptions (a menu tracking a text) that are nobody's declared relationship and confer nothing
  # (decision G5 there).
  #   ⚠ Enumeration is honest; POLICY is not decided here. An ephemeral holder (a menu row is a
  # ButtonWdgt) truthfully reports its command edge -- which kinds confer liveness from which
  # holders is the consumers' question, not this protocol's. The two consumers agree on the
  # answer (decisions G5/G8 there): the storage classifier (StorageSorter._runClassifier) and
  # the close paths' park-vs-destroy query (WorldWdgt.anyReferenceOrWireIntoWdgt) both follow
  # flow + reference and let command confer nothing.
  graphEdgesOut: ->
    return [] unless @wires?
    ({kind: 'flow', to: wire.target} for wire in @wires)

  #: event handling
  
  allEntryFields: ->
    # an entry field is a text that takes a person's typing here, now (StringWdgt.isTextEntryField:
    # editable, and in no view-mode content unless declared an input), so Tab never lands in a text
    # a click could not edit. The funnel lives on the StringWdgt family; any other widget lacks it,
    # and ?() answers it no.
    @collectAllChildrenBottomToTopSuchThat (each) ->
      each.isTextEntryField?()
  
  
  nextEntryField: (current) ->
    fields = @allEntryFields()
    idx = fields.indexOf current
    if idx isnt -1
      if fields.length > (idx + 1)
        return fields[idx + 1]
    return fields[0]
  
  previousEntryField: (current) ->
    fields = @allEntryFields()
    idx = fields.indexOf current
    if idx isnt -1
      if idx > 0
        return fields[idx - 1]
      return fields[fields.length - 1]
    return fields[0]
  
  tab: (editField) ->
    #
    #	the <tab> key was pressed in one of my edit fields.
    #	invoke my "nextTab()" function if it exists, else
    #	propagate it up my owner chain.
    #
    if @nextTab
      @nextTab editField
    else @parent.tab editField  if @parent
  
  backTab: (editField) ->
    #
    #	the <back tab> key was pressed in one of my edit fields.
    #	invoke my "previousTab()" function if it exists, else
    #	propagate it up my owner chain.
    #
    if @previousTab
      @previousTab editField
    else @parent.backTab editField  if @parent
  
  
  
  #: event handling

  escalateEvent: (functionName, args...) ->
    handler = @parent
    if handler?
      handler = handler.parent  while not handler[functionName] and handler.parent?
      handler[functionName] args...  if handler[functionName]
  
  
  #: evaluating code

  # Widget eval: codeSource compiled (compileFGCode) and run with me as `this`, its value answered.
  # The evaluation alone: like injectProperty, it tells no one -- the person's run gesture tells me
  # once it has run (_runningAPersonsCode, through _runningTypedCodeAgainst: a text's run rows,
  # which a console's buttons and a script window's "Try it" run through, and a script's press), while the patch node that
  # compiles its formula through me on every recompute is plumbing. A run edits my STATE, not any
  # code: the SourceEditsRegistry does not hear it, and a world snapshot carries what it left in my
  # fields -- what a file can carry: a function it left has no source, so the save refuses it and
  # names where it is (Serializer, encodeFunction), until an inspector's Remove of the field holding
  # it (or, for a function held directly in a field, a Save of it as CoffeeScript) clears it. Two callers read
  # the value: a text's "Show selection" and "Inspect selection" (TextWdgt), which `fg menusweep`'s
  # text roots and `SystemTest_macroEvaluateStringReturnsItsValue` hold to it. opts.typedFrom: where
  # in codeSource the text a person typed begins, for a caller that wraps it (an injection's
  # assignment: injectProperty hands me to Widget.injectPropertyInto); it only places a compile error.
  #   I am the RUN verb: answering me is what makes an object a receiver typed code runs against
  # (MemberRef.codeReceiverOf), a capability apart from being edited as an object.
  evaluateString: (codeSource, opts = {}) ->
    eval compileFGCode codeSource, true, typedFrom: opts.typedFrom

  # The RUN gestures -- a row or button that runs text a person typed ("Run contents", "Run
  # selection", "Show selection", "Run all", "Try it", …) or a script's press -- run it through me.
  # Text that is not code is an ordinary answer to that gesture, not a fault: I say so beside the
  # hand, in the compiler's words and at the line and column it names (or in the engine's, which name
  # no place, when the JavaScript it compiled to does not parse), and answer undefined, having run
  # nothing.
  # Thrown on, it would reach the world's crash path (WorldWdgt's input-event catch), which
  # soft-resets the world, shows the Error log a stack of the framework's own calls, and leaves the
  # clicked menu open. compileFGCode's failure is told apart by the mark it puts on it
  # (_informOfCompileErrorOrRethrow). Anything else -- code that compiled and then
  # threw -- goes on to the Error log as any thrown error does, where the stack it shows is the
  # person's own code. ⚠ I answer what the gesture answers: "Inspect selection" reads the value of the
  # code it ran through me, and "Show selection" is handed it (_runningTypedCodeAgainst).
  _reportingCompileErrors: (runTypedCode) ->
    try
      return runTypedCode()
    catch error
      @_informOfCompileErrorOrRethrow error, "run"
      return undefined

  # A run gesture over code a person wrote, against `receiver` -- a text's run rows
  # (TextWdgt._runningTypedCode: a console's buttons and a script window's "Try it" too) and a script's
  # press, which runs its saved text exactly as its "Try it" runs the typed one (ScriptWdgt.doAll). The
  # text is compiled FIRST, under _reportingCompileErrors: text that is not code ran nothing, is said
  # beside the hand and tells no one; code that compiled runs through _runningAPersonsCode. Answers what
  # the code answers, and hands it to withTheValue, when given, once the code has run (a text's "Show
  # selection" shows it): text that did not compile ran nothing and has no value to hand on, not even
  # undefined, so only the compiler's word is shown.
  _runningTypedCodeAgainst: (receiver, code, withTheValue) ->
    @_reportingCompileErrors =>
      compileFGCode code, true
      value = @_runningAPersonsCode receiver, => receiver.evaluateString code
      withTheValue? value
      value

  # The ONE seam a person's code runs through against its receiver -- a run gesture's
  # (_runningTypedCodeAgainst: a text's run rows, a script's press). `run` runs code that has COMPILED --
  # the caller compiles the person's text first, so text that is not code, which runs nothing, never
  # reaches me, while a compile error the running code meets (an edit verb it calls, injectProperty) is the run's
  # own -- and the receiver is told once it has run (sourceChanged), whether it returned or threw part-way:
  # the lines before a throw took effect, so what they changed shows and a widget they mended gets another
  # chance. Unless the run destroyed it. Answers what the run answers; anything the run throws goes on
  # after the receiver was told (should the telling itself throw, that throw goes on instead).
  _runningAPersonsCode: (receiver, run) ->
    try
      run()
    finally
      # settling-call-sanctioned: reached from a person's run gesture at event time, never inside a settle --
      # the receiver's notification is the run's own settle
      receiver.sourceChanged() unless receiver.destroyed

  # The SAVE gestures -- a button that STORES code a person typed (a script window's "Save + close",
  # an inspector's "Save", a paint tool class's member included) -- run their apply through
  # me, and I answer whether it applied. A save refuses text that is not CoffeeScript AS A WHOLE:
  # every apply compiles before it stores anything, so nothing has changed when I say so beside the
  # hand ("Cannot save this as code …") and answer false -- and the gesture then neither marks the
  # text saved nor closes, leaving the person's text in its editor, still modified, to fix and save
  # again. Anything else thrown goes on to the Error log as any thrown error does.
  _savingTypedCode: (applyTypedCode) ->
    try
      applyTypedCode()
      return true
    catch error
      @_informOfCompileErrorOrRethrow error, "save"
      return false

  # The one reading of a compile error, for both kinds of gesture. compileFGCode marks every error it
  # throws (`isCompileError`) and carries the compiler's own as its `cause` (or the engine's, when the
  # JavaScript the compiler wrote does not parse); its place in the text the
  # person typed is `typedLocation`, absent when that place is not in it or the compiler gave none
  # (a refusal that names no place in the text), and a line
  # with no column when the fault is the whole line (a statement after a method's function:
  # refuseCodeAfterAFunction). What the text was to be is "code", unless the refusal names another kind
  # of text as `typedAs` (a class's comment saved that is no lines of comment: ClassCommentRef.save,
  # "a comment"), so the words follow what was saved.
  _informOfCompileErrorOrRethrow: (error, verb) ->
    throw error unless error?.isCompileError
    compilerError = error.cause
    where = error.typedLocation
    place = []
    if where?
      place.push "line #{where.line + 1}" + (if where.column? then ", column #{where.column + 1}" else "")
    placeText = if place.length then " (" + place.join(", ") + ")" else ""
    textKind = error.typedAs ? "code"
    @inform "Cannot #{verb} this as #{textKind}" + placeText + ": " + compilerError.message
    return




  #: layout

  # ------------------------------------------------------------------------------------
  # Layouts
  # ------------------------------------------------------------------------------------
  # So layouts in Fizzygum work the following way:
  #  1) Any Widget can contain a number of other widgets
  #     according to a number of layouts *simultaneously*
  #     e.g. you can have two widgets being horizontally stacked
  #     and two other widgets being inset for example
  #  2) There is no need for an explicit special container. Any
  #     Widget can be a container when needed.
  #  3) The default attaching of Widgets to a Widget puts them
  #     under the effect of the most basic layout: the FREEFLOATING
  #     layout.
  #  3) A user can only do a high-level resize or move to a FREEFLOATING
  #     Widget. All other Widgets are under the effect of more complex
  #     layout strategies so they can't be moved willy nilly
  #     directly by the user via some high-level "resize" or "move"
  #     Control of size and placement can be done, but indirectly via other
  #     means below.
  #  4) You CAN control the size and location of Widgets under the
  #     effect of complex layouts, but only indirectly: by programmatically
  #     changing their layout spec properties.
  #  5) You CAN also manually control the size and location of Widgets
  #     under the effect of complex layouts by using special Adjusting
  #     Widgets, which are provided by the container, and give handles
  #     to manually control the content. These manual controls
  #     under the courtains go and programmatically modify the layout
  #     spec properties of the content.


  # The division constraint box (min/desired/max, both axes) — a per-widget KNOB retained
  # for the widget's whole life (see DivisionStackLayoutSpec). Writers materialize a
  # private box; a widget without one reads through the shared immutable defaults.
  # The element back-ref binds HERE — the one place a private box is materialized — so the
  # spec's public setters can settle on their widget; the box never changes owner.
  _ensureDivisionBox: ->
    @_divisionBox ?= new DivisionStackLayoutSpec
    @_divisionBox.element ?= @
    @_divisionBox

  # PUBLIC face of the box (macros / demos / in-world scripting): the box doubles as the
  # ATTACHMENT value for adding a widget as a division element — `holder.add w, layoutSpec:
  # w.divisionBox()` for a horizontal row, `w.divisionBox('y')` for a vertical division
  # stack. Internal private callers use the _ensureDivisionBox core.
  divisionBox: (axis) ->
    box = @_ensureDivisionBox()
    box.axis = axis if axis?
    box

  _divisionBoxOrDefaults: ->
    @_divisionBox ? DivisionStackLayoutSpec.defaults()

  # The widget's content-stack spec (VerticalStackLayoutSpec / FrameContentLayoutSpec) as
  # currently relevant — SLOT-FIRST: the ACTIVE spec when it is content-stack-capable,
  # else the kept knob field. While armed the two are the same object, so this answers
  # byte-what a field read answers; the divergence is the sugar ISLAND, where the spec
  # rides ONLY the slot (the materialize's layoutSpec: add-arg — the kept field stays on
  # the wrapped content, one home per carrier). Slot-first is CORRECTNESS, not style: a
  # field read on an island answers undefined, the stack's init guard is skipped (the active
  # spec already matches), and _childWidthInStack falls back to raw available width
  # instead of proportional tracking — the historical failure the retired island
  # hand-carry (_moveKeptStackSpecTo) existed to paper over. Container-side reads go
  # through HERE; the field stays the home for the widget's OWN knob (initialisers and
  # class-default writers address it directly).
  contentStackSpec: ->
    if @layoutSpec?.isContentStackCapable?()
      @layoutSpec
    else
      @_contentStackSpec

  # THE LAYOUT MENUS' FUNNEL. Menu-dispatched (slot 1 is the row, slot 2 the dispatcher's subject): a row
  # of a layout spec's menu ("Layout in stack", "Layout in row", and every row of the submenus they open)
  # targets ME and names my KNOB by its reader (contentStackSpec, divisionBox) and the verb to send it,
  # never holding the spec itself. A menu is a widget a person can copy, and a copy deep-copies a spec its
  # rows hold, so a copied row would act on a clone while I re-lay out with the real one
  # (widget-authoring-guidelines.md §10); a copy shares ME instead, and the knob is read here at the
  # press. The verb gets the two slots the spec's menu verbs read: the row (a prompt opener titles its
  # prompt from the row's menu) and me (a submenu opener opens its submenu about me).
  actOnLayoutKnobFromMenu: (menuItem, ignored, knobReader, verb) ->
    @[knobReader]()?[verb] menuItem, @

  # PUBLIC: I stand aligned `alignment` ("LEFT", "CENTER" or "RIGHT": AlignmentSpecHorizontal.isAlignmentName) in
  # the column of the vertical stack I am an element of -- a document's, where a widget dropped in it stands --
  # as the alignment tools set it on a widget in a document (their rows' orInAStack: CoreCommands) and as my "Layout in stack" menu's
  # rows set it (VerticalStackLayoutSpec.setAlignment). Refused in words while I stand in no stack (no
  # stack-element layout spec is active on me: on the desktop, or as a window's content); a name no alignment has
  # is a mistake in the call, an Error. Answers nothing: alignmentInStack reads it back.
  # scripting API
  alignInStack: (alignment) ->
    unless AlignmentSpecHorizontal.isAlignmentName alignment
      throw new Error "alignInStack: an alignment is LEFT, CENTER or RIGHT, not #{alignment}"
    throw new Refusal "This stands in\nno stack"  unless @layoutSpec?.isStackElementActive?()
    @layoutSpec.setAlignment alignment.toLowerCase()
    return

  # PUBLIC: how I stand aligned in the vertical stack I am an element of ("LEFT", "CENTER" or "RIGHT", as
  # alignInStack names it), or undefined while I stand in no stack
  # scripting API
  alignmentInStack: ->
    @layoutSpec.alignment.toUpperCase()  if @layoutSpec?.isStackElementActive?()

  # The bare layout-enqueue ATOM: put me into the recalculateLayouts until-loop and mark my layout invalid, WITHOUT
  # climbing to ancestors and WITHOUT the flow-rule throw / careless-push audit that _invalidateLayout wraps around it
  # for the climbing content-widget case. This is the ONE primitive under all three enqueue paths: _invalidateLayout
  # (calls it, THEN climbs), _reFitContainer's in-pass arm (enqueue one directly-affected container, no climb --
  # up-propagation is restored by that container's own seam re-firing if its geometry moves), and the caret's
  # scroll-follow (an inert free-floating overlay, reached via _invalidateLayout's inert-receiver branch). NO CLIMB
  # (the ex-"NoClimb" suffix, dropped in the __ rename): this alone does NOT tell my container I changed -- a CONTENT widget must use
  # _invalidateLayout, which climbs. Only framework layout machinery calls this (the two methods above); feature code
  # schedules via _invalidateLayout. (docs/archive/unify-layout-enqueue-primitives-plan.md.)
  __markForRelayout: ->
    if @layoutIsValid then world.widgetsThatMaybeChangedLayout.push @
    @layoutIsValid = false

  # (ordered down-walk Stage B2) Flag me AND my ancestors as lying on a dirty path, stopping at the
  # first already-flagged node — above it the chain is already flagged, so a derivation batch over
  # the whole work-list costs O(total distinct chain nodes), the same order as the old drain's
  # climbs. Called ONLY by the settle engine's per-round derivation
  # (WorldWdgt._recalculateLayoutsBody), never at enqueue/attach time: the flags are FLUSH-LOCAL
  # scratch (parent pointers cannot change mid-flush, so a derived chain stays true for the whole
  # flush; outside a flush every flag is false). Every node flagged here is recorded on
  # world._widgetsFlaggedHasDirtyDescendant so recalculateLayouts' finally can clear exactly the flagged set.
  # Pure bookkeeping: never schedules layout.
  __flagHasDirtyDescendantUpwards: ->
    return unless world?
    ancestor = @
    while ancestor? and not ancestor.hasDirtyDescendant
      ancestor.hasDirtyDescendant = true
      world._widgetsFlaggedHasDirtyDescendant.push ancestor
      ancestor = ancestor.parent
    return

  _invalidateLayout: (triggeringChild) ->
    # FREEFLOATING-skip -- THE single home of the rule: a freefloating child's add/remove/resize
    # cannot change its parent's layout (it's positioned absolutely, not laid out by the parent).
    # The climb and every teardown/move site pass the child whose change triggered this invalidate;
    # an undefined triggeringChild is a direct self-invalidate from feature code. This return MUST stay
    # BEFORE the _recalculatingLayouts throw below: a freefloating teardown is a silent no-op today
    # (the inline `unless …isFreeFloating()` guard meant _invalidateLayout wasn't even called for it),
    # so it has to keep being a silent no-op even if it happens mid-pass -- it must never throw.
    if triggeringChild?.isFreeFloating()
      # (proper-layouts, PROPERTY sub-seam deletion 2026-07-01) A freefloating child normally can't change its
      # parent's layout (positioned absolutely), so its invalidate does NOT climb. EXCEPTION: if I (the parent) am
      # a size-TRACKING container (scroll / stack / window -- I define _reLayoutChildren) then the child's SIZE
      # genuinely IS tracked, so OFF-PASS let the invalidate CLIMB THROUGH (fall past this return) so I re-fit.
      # This is the uniform dirty-tree replacement for the deleted _announceLayoutPropertyChangeToContainer seam.
      # IN-PASS this stays skipped: in-pass container re-fits are handled by the settle loop's ORDERED settle-time
      # re-fit (_reFitMyTrackingContainerAfterSettle, §4.3), and climbing in-pass would hit the FLOWRULE throw below.
      return unless (@_reLayoutChildren? and not world?._recalculatingLayouts)
    # INERT-RECEIVER branch: a free-floating + inert overlay (caret / resize handle) has no parent layout to climb
    # into, and is excluded from every container's content-bounds (childrenInLayout), so re-running its
    # _reLayout re-fits NOTHING above it. The climb, the flow-rule throw, and the careless-push audit below are
    # therefore all structurally INAPPLICABLE -- they PASS here, they are not silenced (the worry this resolves:
    # docs/archive/unify-layout-enqueue-primitives-plan.md §2). So enqueue just me, no climb. Gated on BOTH predicates so no
    # content widget can slip onto the no-climb path -- a content widget's container genuinely needs the climb. (This
    # is the single home of the caret's self-schedule, reached via CaretWdgt._requestScrollFollow -> here; today only
    # the caret exercises it -- handles are moved by drag machinery through immediate mutators, never self-invalidate.)
    if @isFreeFloating() and @isLayoutInert?()
      @__markForRelayout()
      return
    # PARENTLESS-RECEIVER branch, the same structural argument from the other side: a widget with NO
    # parent has no container layout to climb into, so the climb below is already a no-op and re-running
    # its own _reLayout re-fits nothing above it -- which makes the flow-rule throw and the careless-push
    # audit (which excludes orphans anyway) inapplicable too, exactly as they are for the inert receiver.
    # Outside a pass this is byte-what the fall-through does; INSIDE one it is what makes "a widget built
    # inside a flush is layout-neutral because it is an orphan" true of the ENQUEUE as well as of the
    # settle -- a build core that marks its own fresh layout (ButtonWdgt's face, SwitchButtonWdgt's pair)
    # is legal wherever a widget may be built, including a chrome strip gaining a piece as its roster is
    # re-derived at the top of its own arrange.
    if !@parent?
      @__markForRelayout()
      return
    # FLOW-RULE INVARIANT (fail fast): the immediate geometry mutators (the _apply*/_commit* corners, __commit* leaves, _move*/_set*/_resize* convenience)
    # must not SCHEDULE layout -- they only mutate; scheduling a (re-)layout is the public
    # self-settling tier's job. If an invalidate reaches here while recalculateLayouts is running,
    # an immediate mutator is (re-)scheduling layout mid-pass -- the Phase 3b Slice 2 app-freeze (a
    # container resizing its children climbed an invalidate back into itself, so the until-loop
    # never converged). The immediate mutators were migrated to honour this and a build-time lint (rule
    # [E]) enforces it statically; this throw is the RUNTIME tripwire for anything that slips past
    # the lint (e.g. a dynamic/duck-typed call it can't see). The throw is safe to be hard now
    # (task #18): the recalculateLayouts catch is strictly non-flushing and defers recovery outside
    # the flush, so this throw is caught there, reported via the layout-error path (loud
    # console.error + in-world console), and the world keeps running -- never a freeze.
    if world?._recalculatingLayouts
      throw new Error "FLOWRULE_VIOLATION: _invalidateLayout() during a layout pass by " + (@constructor?.name) + " -- an immediate geometry mutator (an _apply*/_commit*/__commit* corner or _move*/_set* convenience) must not schedule layout (task #17)"
    # DEBUG (WorldWdgt.auditPaintTimeLayoutScheduling, default off): PAINT must be READ-ONLY. healingRectangles-
    # Phase is true only inside _repaintDamagedRects's paint pass; reaching here then means a widget SCHEDULED layout while
    # being painted -- crossing the render/layout boundary. Record its ctor for the per-frame paint-schedules log.
    # (The caret's paint-time scroll-follow, the original such offender, was moved to a post-flush pre-paint step.)
    if world?.healingRectanglesPhase and world.auditPaintTimeLayoutScheduling and not @isOrphan()
      (world._paintTimeLayoutSchedules ?= []).push @constructor?.name
    # DEBUG (WorldWdgt.auditUndeclaredEndOfCycle, default off): an OFF-SETTLE push (not @_inLayoutMutation) on
    # an ATTACHED widget made OUTSIDE a *DeferredSettle declaration (_deferredSettleDeclarationDepth == 0) is the
    # "careless" set the eventual declared-deferred-settling gate will reject -- record its ctor for the end-of-cycle
    # log. ORPHAN pushes are excluded: an off-world (under-construction) widget legitimately defers and settles
    # when attached (the _reactToChildRemoved lesson) -- it is not careless, and is the bulk of the macro-driver noise.
    # Recorded BEFORE __markForRelayout flips @layoutIsValid, and only on an ACTUAL push (@layoutIsValid still
    # true) -- an already-invalid widget is not re-pushed, so it must not be re-counted.
    if @layoutIsValid and world.auditUndeclaredEndOfCycle and world._deferredSettleDeclarationDepth == 0 and not world._inLayoutMutation and not @isOrphan()
      (world._undeclaredEndOfCyclePushes ?= []).push @constructor?.name
    # the bare enqueue (+ mark invalid): the shared primitive. The climb is this method's OWN extra responsibility,
    # added explicitly below -- __markForRelayout deliberately does not climb (see its comment).
    @__markForRelayout()
    # CLIMB: tell my parent that a child (me) changed. Pass @ so the parent short-circuits via the
    # return at the top iff I'm freefloating -- this replaces the old inline `unless @isFreeFloating()
    # and @parent?` climb-guard (the freefloating rule now lives in ONE place, the param check above).
    @parent?._invalidateLayout(@)

  setMinAndMaxBoundsAndSpreadability: (minBounds, desiredBounds, spreadability = DivisionStackLayoutSpec.SPREADABILITY_MEDIUM) ->
    box = @_ensureDivisionBox()
    box.minWidth = minBounds.x
    box.minHeight = minBounds.y

    box.desiredWidth = desiredBounds.x
    box.desiredHeight = desiredBounds.y

    box.maxWidth = DivisionStackLayoutSpec.maxFor desiredBounds.x, spreadability
    box.maxHeight = DivisionStackLayoutSpec.maxFor desiredBounds.y, spreadability

    # ELIMINATE (end-of-cycle-flush-drawdown): every caller is a CONSTRUCTOR, so @ is an ORPHAN here -- the
    # widget is just sized now and re-fit TOP-DOWN when it is later added to the world (a self-settling add
    # re-lays-out its subtree). So scheduling a re-layout DURING construction is WASTED work: it only rode the
    # per-frame end-of-cycle flush (~12 records -- the resize HandleWdgt sizing itself, plus the new-HandleWdgt
    # cell/button construction in the layout/resize tests). Skip it for the orphan. An ATTACHED caller (there is
    # none today, but the method is public) still schedules via _invalidateLayout, so the public contract holds.
    # The skip is SAFE specifically at THIS sizing-then-add seam -- NOT as a blanket _invalidateLayout
    # orphan-skip, which broke 63 tests because orphan invalidates are generally load-bearing (cf.
    # PanelWdgt._reactToChildRemoved). A disable-probe confirmed the orphan re-layout changes nothing (byte-identical).
    # (Writes the box's max pair inline rather than via _setMaxDimNoSettle, which would re-introduce the very
    # construction invalidate this skips; setMaxDim's own callers are unaffected.)
    @_invalidateLayout() unless @isOrphan()


  # CONVERT (end-of-cycle-flush-drawdown): setMaxDim is the public "set the max dimension" mutator, so it must
  # SELF-SETTLE (one flush per outermost public mutation) like every other public geometry setter. Its only
  # high-frequency caller -- the stack-divider drag (StackElementsSizeAdjustingWdgt.nonFloatDragging) -- and the
  # construction-time setMinAndMaxBoundsAndSpreadability call the NON-settling _setMaxDimNoSettle core instead, so
  # the drag-move STREAM still defers into the one end-of-cycle flush (a core rides the cycle by design; the
  # goal is deferred settling WITHOUT a PUBLIC method skipping its settle).
  setMaxDim: (overridingMaxDim) ->
    @_settleLayoutsAfter => @_setMaxDimNoSettle overridingMaxDim

  # PRIVATE DEFERRED-SETTLE entrypoint -- the first of the *DeferredSettle family. THIS is the family's canonical comment
  # -- the four geometry entrypoints (_setExtentDeferredSettle / _moveToDeferredSettle / _setWidthDeferredSettle /
  # _setHeightDeferredSettle) reference it. Same EFFECT as the private
  # _setMaxDimNoSettle core, but INTENTION-REVEALING: it DECLARES that this is an intentional per-event-stream
  # mutation (a drag / scroll / key burst) whose layout flush should ride the ONE end-of-cycle settle instead of
  # self-settling per call -- so a stream draining many mutations per frame collapses N flushes into 1. RESTRICTED
  # to those stream handlers, NOT for discrete/programmatic callers (which must use the self-settling setMaxDim so
  # their settled layout is available in-cycle); the restriction is enforced statically by check-layering rule [O]
  # (DEFERRED_SETTLE_CALLER_ALLOWLIST), which is also why the whole *DeferredSettle family is _-private. Because the deferred settling
  # is DECLARED here, the end-of-cycle audit can tell an intentional deferred-settle mutation from a public method that
  # carelessly forgot to self-settle. world.deferredSettlingEnabled is the A/B switch: ON (default) defers via the core;
  # OFF self-settles per call (like the plain setMaxDim), so we can MEASURE whether deferred settling is warranted for a
  # given stream (docs/tooling/coalescing-measurement.md -- e.g. key-repeat rarely bursts enough to matter). Default ON =>
  # byte-identical to calling the _NoSettle core directly. BOTH branches reach the _setMaxDimNoSettle core directly
  # -- a _-private entrypoint must not call the public setMaxDim (it would reach UP into the self-flushing layer;
  # rules [A]/[G]).
  _setMaxDimDeferredSettle: (overridingMaxDim) ->
    if world?.deferredSettlingEnabled
      @_deferredSettleDeclare => @_setMaxDimNoSettle overridingMaxDim
    else
      @_settleLayoutsAfter => @_setMaxDimNoSettle overridingMaxDim

  # Run a deferred-settle-mutation core inside a DECLARATION window: while it runs, world._deferredSettleDeclarationDepth
  # is > 0, so the off-settle invalidates the core schedules are marked INTENTIONAL and the end-of-cycle debug
  # check (WorldWdgt.auditUndeclaredEndOfCycle) does NOT flag them as "careless". Every *DeferredSettle entrypoint
  # wraps its core through here. Nestable; returns the core's value. (Default-off audit => ~zero overhead.)
  #   A declaration only MARKS: it is no settle, so a constructor reached inside it (an orphan's settle defers
  # only to an OPEN one) lays the whole world out there and then. So a core that takes a widget out of a holder
  # that ANSWERS its removal (_reactToChildRemoved, a notification the holder may answer by building) runs inside
  # a settle, never in a declaration window (Widget._resolvePickUpFigure's extraction). The drop's re-expression
  # (ActivePointerWdgt.drop) may stay declared: it re-homes the payload out of the hand, which answers no removal;
  # a program's nest (embed) re-expresses inside a settle, its payload still standing in its holder.
  _deferredSettleDeclare: (coreThunk) ->
    return coreThunk() unless world?
    world._deferredSettleDeclarationDepth += 1
    try
      return coreThunk()
    finally
      world._deferredSettleDeclarationDepth -= 1

  _setMaxDimNoSettle: (overridingMaxDim) ->
    # (a proportional rescale of the division-stack children was once sketched
    # here — see git history — but never enabled)
    box = @_ensureDivisionBox()
    box.maxWidth = overridingMaxDim.x
    box.maxHeight = overridingMaxDim.y

    @_invalidateLayout()

  # These bind the container's minimum to the sum of its contents' minimums. (A
  # discarded alternative — see git history — read the plain @desired*/@min* fields
  # instead, NOT binding a container's minimum to its contents, for maximum resize
  # flexibility.)
  getDesiredDim: ->
    if @isInCollapsedSubtree() then return new Point 0,0
    @getRecursiveDesiredDim()
  getMinDim: ->
    if @isInCollapsedSubtree() then return new Point 0,0
    @getRecursiveMinDim()
  getMaxDim: ->
    if @isInCollapsedSubtree() then return new Point 0,0
    box = @_divisionBoxOrDefaults()
    maxDim = new Point box.maxWidth, box.maxHeight
    return maxDim.max @getDesiredDim()


  # ONE recursive walker for the three min/desired/max queries below. They differ only
  # in WHICH per-child query recurses and WHICH own-box pair backstops a widget with no
  # division children (plus the desired/min clamp, applied by the wrappers below).
  # The children's DIVISION AXIS is SUMMED and the cross axis takes the MAX — an 'x' row
  # sums widths / maxes heights, a 'y' division stack sums heights / maxes widths.
  _getRecursiveStackDim: (childQueryName, ownWidth, ownHeight) ->
    axis = @_divisionChildrenAxis() ? 'x'
    horizontal = axis == 'x'
    sumDim = 0
    maxDim = 0
    gotASum = false
    gotAMax = false
    for C in @children
      if C.layoutSpec?.isDivisionElement?()
        childSize = C[childQueryName]()
        gotASum = true
        sumDim += if horizontal then childSize.width() else childSize.height()
        childCross = if horizontal then childSize.height() else childSize.width()
        if maxDim < childCross
          gotAMax = true
          maxDim = childCross
    if horizontal
      width = if gotASum then sumDim else ownWidth
      height = if gotAMax then maxDim else ownHeight
    else
      height = if gotASum then sumDim else ownHeight
      width = if gotAMax then maxDim else ownWidth
    new Point width, height

  getRecursiveDesiredDim: ->
    if @isInCollapsedSubtree() then return new Point 0,0
    box = @_divisionBoxOrDefaults()
    (@_getRecursiveStackDim "getDesiredDim", box.desiredWidth, box.desiredHeight).min @getRecursiveMaxDim()

  getRecursiveMinDim: ->
    if @isInCollapsedSubtree() then return new Point 0,0
    # the user might have forced the "desired" to be smaller than the widget's standard minimum
    box = @_divisionBoxOrDefaults()
    (@_getRecursiveStackDim "getMinDim", box.minWidth, box.minHeight).min @getRecursiveMaxDim()

  getRecursiveMaxDim: ->
    if @isInCollapsedSubtree() then return new Point 0,0
    box = @_divisionBoxOrDefaults()
    @_getRecursiveStackDim "getMaxDim", box.maxWidth, box.maxHeight

  # WHICH axis my division children divide — undefined when I have none (the base _reLayout's
  # dispatch predicate). Mixed axes under one parent are a configuration error: the first
  # child's axis wins, loudly, and the layout stays deterministic.
  _divisionChildrenAxis: ->
    if @isInCollapsedSubtree() then return undefined
    axis = undefined
    for C in @children
      if C.layoutSpec?.isDivisionElement?() and
      !C.isInCollapsedSubtree()
        childAxis = C.layoutSpec.axis
        axis ?= childAxis
        if childAxis != axis
          console.error "MIXED_DIVISION_AXES under one container (" + @constructor?.name + ") — first child's axis '" + axis + "' wins"
    return axis

  # it's useful to know when a widget defers its layout
  # because it means that its current size is indicative
  # (particularly the children's sizes and position)
  implementsDeferredLayout: ->
    @_reLayout != Widget::_reLayout

  __calculateNewBoundsWhenDoingLayout: (newBoundsForThisLayout) ->
    if !newBoundsForThisLayout?
      if @desiredExtent?
        newBoundsForThisLayout = @desiredExtent
        @desiredExtent = undefined
      else
        newBoundsForThisLayout = @extent()

      # stuff that is being floatDragged ignores any @desiredPosition,
      # the relationship between the Active Pointer and its "dragged" widgets
      # is not quite a layout relationship
      if !@isBeingFloatDragged() and @desiredPosition?
        newBoundsForThisLayout = (new Rectangle @desiredPosition).setBoundsWidthAndHeight newBoundsForThisLayout
        @desiredPosition = undefined
      else
        newBoundsForThisLayout = (new Rectangle @position()).setBoundsWidthAndHeight newBoundsForThisLayout

    return newBoundsForThisLayout

  _handleCollapsedStateShouldWeReturn: ->
    if @isInCollapsedSubtree()
      @_markLayoutAsFixed()
      return true
    return false

  _markLayoutAsFixed: ->
    @layoutIsValid = true
    # laid out, so not among the composites an arrange left waiting (WorldWdgt.__noteCompositeResizedByAnArrange)
    world?.__strikeArrangeResizeNote @

  _reLayout: (newBoundsForThisLayout) ->

    newBoundsForThisLayout = @__calculateNewBoundsWhenDoingLayout newBoundsForThisLayout

    if @_handleCollapsedStateShouldWeReturn() then return

    # freefloating layouts never need
    # adjusting. We marked the @layoutIsValid
    # to false because it's an important breadcrumb
    # for finding the widgets that actually have a
    # layout to be recalculated but this Widget
    # now needs to do nothing.

    # the _applyMoveTo makes sure that all children
    # that are float-attached move together with the
    # widget.
    @_applyMoveTo newBoundsForThisLayout.origin
    
    # bad kludge here but I think there will be more
    # of these as we move over to the new layouts, we'll
    # probably have split Widgets for the new layouts mechanism.
    # FIT_BOX_TO_TEXT content re-sizes its OWN height to its text, so hand it the
    # full bounds (origin + extent) in one shot; everything else just takes the
    # new extent (its origin was already set by the _applyMoveTo above). ANY
    # contained TextWdgt qualifies (a non-text widget has no fittingSpec, so it
    # falls through to the else).
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      @_applyGrantedBounds newBoundsForThisLayout
    else
      @_applyExtent newBoundsForThisLayout.extent()

    if @layoutSpec?.isCornerInternal?()
      if @parent
        spec = @layoutSpec
        # the box whose corner I stand in: my parent's bounds, or the room it keeps for what stands on it
        # where it says what that is (PanelWdgt.workArea) -- the desktop's furniture stands in the corners
        # of what its bands leave of it, so a band at a screen edge moves the clock and the bin opener in
        holder = @parent.workArea?() ? @parent.bounds
        if spec.proportionOfParent == 0 and spec.fixedSize == 0
          # a spec that declares NO size (both terms zero) does not size its carrier: the
          # anchor formulas place me by my OWN per-axis extent instead (the desktop
          # furniture -- bin opener / clock -- whose extent is their own business, and
          # need not be square).
          wDim = @width()
          hDim = @height()
        else
          xDim = holder.width()
          yDim = holder.height()
          # Integer placement (Layer A): minDim is a proportional (fractional) size used for BOTH this widget's
          # extent AND its right/bottom-anchored position below (parent.right() - minDim); round it once so both
          # commit integer @bounds. docs/archive/fractional-widget-bounds-investigation-plan.md (Path 2).
          minDim = Math.round Math.min(xDim, yDim) * spec.proportionOfParent + spec.fixedSize
          @__commitExtent new Point minDim, minDim
          wDim = hDim = minDim

        inset = spec.inset

        if spec.anchor == 'topLeft'
          @_applyMoveTo new Point holder.left() + inset.x, holder.top() + inset.y
        else if spec.anchor == 'topRight'
          @_applyMoveTo new Point holder.right() - wDim - inset.x, holder.top() + inset.y
        else if spec.anchor == 'bottomRight'
          @_applyMoveTo new Point holder.right() - wDim - inset.x, holder.bottom() - hDim - inset.y
        else if spec.anchor == 'rightMiddle'
          @_applyMoveTo new Point holder.right() - wDim - inset.x, Math.floor(holder.top() + (holder.height() - hDim)/2)
        else if spec.anchor == 'bottomMiddle'
          @_applyMoveTo new Point Math.floor(holder.left() + (holder.width() - wDim)/2), holder.bottom() - hDim - inset.y

    else if (divisionAxis = @_divisionChildrenAxis())?
      # my division children jointly divide my main axis — the three-regime solve + the
      # placement loop live in StackLayoutEngine ('x' = a row dividing my width, 'y' = a
      # vertical division stack dividing my height)
      StackLayoutEngine.arrange @, newBoundsForThisLayout, divisionAxis

    @_markLayoutAsFixed()

    # if I just did my layout, also do the layout
    # of all children that have position/size depending on mine
    @_reLayoutCornerInternalChildren()

  # The house shape for a widget that lays out its OWN CONTENTS -- a fixed internal arrangement it
  # builds and places itself (a prompt's field + buttons, an icon's art, a plot's axes) -- as opposed
  # to a CONTAINER, which lays out whatever children it is given and instead overrides
  # _reLayoutChildren and keeps the `super` + `@_reLayoutChildren()` shape.
  #
  # Override _layOutOwnContents, never this. The ORDER here is the whole point and is why the shape
  # is worth having in one place at all:
  #   - the granted box is applied FIRST, so the contents pass reads @width()/@height()/@topLeft()
  #     at the NEW box rather than the previous pass's (children lagging one layout cadence on a
  #     resize was a real dpr2 flake -- buildSystem/check-relayout-bounds-first.js is the gate);
  #   - the contents pass runs as ONE damage unit, so N child rects collapse to my one box;
  #   - the base pass runs AFTER the contents, because its trailing corner-internal placement and its
  #     own _applyMoveTo/_applyExtent must see the finished arrangement. Moving the hook one line
  #     either way changes the frame the children see.
  # Widget::_reLayout is reached explicitly rather than through `super` because this method IS on
  # Widget: `@_reLayout` would dispatch straight back to the caller's own override. (The same
  # explicit form LabelButtonWdgt already uses to skip its parent's override.)
  #
  # NOTE the overriders keep a two-line `_reLayout` that delegates here rather than dropping the
  # override: `implementsDeferredLayout` is literally `@_reLayout != Widget::_reLayout`, and four
  # call sites read it to decide whether a widget settles itself.
  #
  # There is deliberately NO trailing @_markLayoutAsFixed() -- the base pass above already marks, and
  # its own tail (_reLayoutCornerInternalChildren) does not re-invalidate the widget it was called on.
  # All sixteen copies of this shape carried that extra mark; it was measured redundant when they were
  # folded together (suite green AND the settle re-visit profile still empty -- no added iterations).
  _reLayoutWithOwnContents: (newBoundsForThisLayout) ->
    newBoundsForThisLayout = @__calculateNewBoundsWhenDoingLayout newBoundsForThisLayout
    if @_handleCollapsedStateShouldWeReturn() then return
    @_applyGrantedBounds newBoundsForThisLayout
    @_repaintAsOneUnit => @_layOutOwnContents()
    Widget::_reLayout.call @, newBoundsForThisLayout

  # Place my own contents against my CURRENT frame (already committed by the caller above, so
  # @width()/@height()/@topLeft() read the frame this layout grants me). A widget with no contents
  # of its own places nothing.
  _layOutOwnContents: ->

  # Re-place my corner/edge-internal children (the handle overlays) against my CURRENT frame --
  # they live-read my bounds. Base _reLayout's tail (above) runs this after the main placement;
  # an arrange that re-commits its OWN frame AFTER that tail (the vertical stack's tight-hug,
  # which runs in the stack's _reLayout tail after super) must run it AGAIN at the final frame,
  # else the overlays sit placed for the pre-hug frame (schedule-valve arc V3, 2026-07-16: the
  # retired synchronous hook masked exactly this by running the arrange inside super's own
  # self-extent-apply, so the hug landed BEFORE this loop). Idempotent when the frame is stable.
  _reLayoutCornerInternalChildren: ->
    allCornerLayoutedChildren = @children.filter (m) -> m.layoutSpec?.isCornerInternal?()
    for w in allCornerLayoutedChildren
      w._reLayout()
    return


  #: layout editing

  # The layout-editing chrome (the spacers and the adder/droplet placeholders the three methods
  # below insert) lives in the LAZY 'authoring' part: a profile may omit it entirely (lean),
  # and even a shipping profile has not necessarily LOADED it when a division arrange runs.
  # Each method that NAMES the class therefore carries its own existence guard, so absent --
  # or not yet arrived -- is a no-op rather than a ReferenceError; the one USER entry point
  # (editLayout below) instead awaits ensureLoaded, because a guard there would swallow the
  # click. Deliberately not relying on "my callers are all part-side": a caller's guard is not
  # a property of the callee, and the next caller will not know to repeat it.
  # buildSystem/check-part-edges.js is what insists, and it has no allowlist on purpose.
  # canonical public wrapper / _NoSettle-core split (rule [H]: all logic in the core)
  removeAdders: ->
    @_settleLayoutsAfter => @_removeAddersNoSettle()

  _removeAddersNoSettle: ->
    @_showsAdders = false
    @_invalidateLayout()

  # PRODUCT entry for the layout scaffold ("Edit layout" in a division container's context
  # menu): fetch the LAZY authoring part that carries the adder/droplet chrome, THEN show
  # the drop-slots. An existence guard here would silently swallow the click — inclusion
  # guards are for the arranges, ensureLoaded is for user entry points.
  # ⚠ The destroyed-check is the door-callback law (PartsRegistry's header): the wait is
  # exactly when I can die (close/destroy while the part is in flight), and showAdders on a
  # corpse silently BUILDS chrome on it — an escaped widget no destroy cascade can reach,
  # pinning the corpse (measured: docs/archive/world-vm-truth-riders-plan.md §5 S3).
  editLayout: ->
    world.parts.ensureLoaded('authoring').then =>
      return if @destroyed
      @showAdders(@_divisionChildrenAxis() ? 'x')

  # canonical public wrapper / _NoSettle-core split (rule [H]: all logic in the core) —
  # like removeAdders below; a menu-driven discrete mutation must self-settle, not ride
  # the end-of-cycle flush (the capstone gate holds the careless set at zero)
  showAdders: (axis = 'x') ->
    @_settleLayoutsAfter => @_showAddersNoSettle axis

  _showAddersNoSettle: (axis = 'x') ->
    return unless LayoutElementAdderOrDropletWdgt?
    @_showsAdders = true
    # the seed adder of an EMPTY container joins the DIVISION layout it starts; a content
    # stack instead seeds through its own reconciler (the arrange runs it regardless of
    # division children, so the empty case needs no help here)
    if @children.length == 0 and !@hostsContentStackDropSlots?()
      newAdder = new LayoutElementAdderOrDropletWdgt
      newAdder._divisionBox.axis = axis
      @_addNoSettle newAdder, layoutSpec: newAdder._divisionBox
    @_invalidateLayout()

  _addOrRemoveAdders: (axis = 'x') ->
    return unless LayoutElementAdderOrDropletWdgt?

    if !@_showsAdders
      # DIRECT children only: an adder is always a direct child of the container whose
      # layout it edits, and a nested container's adders are its OWN toggle's business —
      # a deep sweep here would destroy a nested content stack's slots on every
      # not-showing division arrange.
      allAddersToBeDestroyed = @children.filter (m) -> m.isLayoutAdderOrDroplet?()
      for C in allAddersToBeDestroyed
        # non-settling core: this runs from inside the arrange (a layout pass) — the public
        # self-settling fullDestroy would re-enter the flush (rule [G]). Detach the spec
        # FIRST (non-scheduling): the teardown's parent-invalidate is the sanctioned silent
        # no-op for a free-floating child, but would be a mid-pass FLOWRULE throw for a
        # spec-carrying one — the mirror of the spec-less insert in _insertAddersSuchThat.
        C._setLayoutSpec undefined
        C._fullDestroyNoSettle()
      return

    if @children.length == 0
      @_addNoSettle new LayoutElementAdderOrDropletWdgt

    @_insertAddersSuchThat "lastSiblingBeforeMeSuchThat", "addAsSiblingBeforeMe", axis: axis
    # the second call scans the OTHER direction -- only needed to add the LAST adder/droplet.
    @_insertAddersSuchThat "firstSiblingAfterMeSuchThat", "addAsSiblingAfterMe", axis: axis

  # ONE direction-parameterized scan for the two reconciler passes (was two ~20-line while-loops
  # identical bar the scan/insert verbs): repeatedly find the first stack child still needing an adder on
  # the given side (skipping adders/droplets themselves) and insert one there, until none remain.
  # TWO flavours share it, and they want DISJOINT tails — which is why the knobs ride an options
  # bag (R3) rather than two positional slots: the DIVISION reconciler (_addOrRemoveAdders — member
  # = division element, adders join the division on the given `axis`, default membership) and the
  # content-stack reconciler (VerticalStackPanelWdgt._reconcileContentDropSlots — its own
  # `isMember` predicate, and no axis at all, so the adder stays spec-less for the stack's arrange
  # to adopt). ⚠ NO default for the axis: its ABSENCE is meaningful (content mode).
  #
  # BOTH flavours run MID-PASS (from inside the container's own arrange), so the insert must not
  # schedule layout: the adder is added SPEC-LESS — a free-floating child's add-invalidate is the
  # sanctioned silent no-op — and the division attachment is then ACTIVATED via the non-scheduling
  # _setLayoutSpec, exactly the stack-adoption idiom. (Passing the box as the add's layoutSpec made
  # Widget._addNoSettle's new-container invalidate reach a NON-freefloating child mid-pass ⇒ the
  # FLOWRULE throw — latent in the division flavour until the first edit-layout-driving test.)
  _insertAddersSuchThat: (scanVerbName, insertVerbName, opts = {}) ->
    return unless LayoutElementAdderOrDropletWdgt?
    axis = opts.axis
    isMember = opts.isMember
    isMember ?= (m) -> m.layoutSpec?.isDivisionElement?()
    while true
      leftToDo = @firstChildSuchThat (m) ->
          if !isMember m
            return false
          if m.isLayoutAdderOrDroplet?()
            return false
          kkk = m[scanVerbName](
              (mm) ->
                isMember mm
            )
          if !kkk?
            return true
          if kkk.isLayoutAdderOrDroplet?()
            return false
          return true
      if !leftToDo?
        break
      newAdder = new LayoutElementAdderOrDropletWdgt
      leftToDo[insertVerbName] newAdder
      if axis?
        newAdder._divisionBox.axis = axis
        newAdder._setLayoutSpec newAdder._divisionBox
