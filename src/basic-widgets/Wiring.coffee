# THE WIRES A WIDGET DRIVES OTHERS BY: the verbs that make and cut them (wireTo, wirePinTo, trackTarget,
# declareWireTo, bindTo, unwireFrom), the questions asked about them, the menus that offer them, the FIRE that
# tells the dataflow engine my widget's value moved (fire), and the DECLARATION that gives the engine the edges of
# wires that reached my widget with no verb, by a copy or a load (declareEdges). The engine keeps the wires as
# its edges: src/dataflow/CLAUDE.md.
#   A widget DRIVES because it PRODUCES A VALUE, never because of what it extends: it says what kind of value
# (Widget.producesPinKind), and from then on whoever wants its wires asks it for me (its wiring()). A widget that
# produces no value answers nothing there, and that is the whole capability test: `aWidget.wiring()?.wireTo …`
# wires what can drive and passes over what cannot. The widget makes one of me at each ask, since I hold nothing
# but the widget: its wires are ITS OWN records (Widget.wires, one WireSpec each), saved with it, copied with it
# and read by the storage graph where they stand (Widget.graphEdgesOut), so there is nothing of me to keep, to
# save or to copy.
#   WHAT A WIDGET THAT DRIVES DOES, beside naming its kind:
#     fires me when its value moves     `@wiring().fire()`, at the one place the value is written
#     ends its own menu rows with mine  `@wiring().addMenuEntriesTo menu`, last in its addWidgetSpecificMenuEntries
#   WHAT I ASK OF IT, each a capability it answers only where it differs from the plain case:
#     reactToTargetConnection()     what it offers a wire just made, where that is not its value at once (wireTo):
#                                   a palette offers nothing until a colour is picked, a fanout's pin has its fanout
#                                   fan again
#     reflectTarget()               re-read what its tracking wire drives: the action of the reverse edge
#                                   (_ensureTrackingEdges), so only a widget that can follow has it (the slider)
#     canReflectPin(target, pin)    whether it could show that pin of that target (_canTrackWire); no answer means
#                                   it follows nothing
#   And what every widget answers: its pins (principalPin, pinLabelled, pinDrivenBy, pinsOfKind) and its name in a
# row (rowName).

class Wiring

  # the widget whose wires I am
  widget: undefined

  #: initialization

  constructor: (@widget) ->

  #: pins and dataflow

  # THE WIRE VERB: bind my widget to drive `action` on `theTarget`. Two operands, no holes: this is what a caller
  # building a circuit in code means, and what the menu adapter below reduces to once the dispatcher's slots have
  # been unpacked.
  #   ⭐ It ADDS a wire; it does not replace the wires already there. A widget drives as many things as it is
  # connected to, which is why the menu row is "Connect to" and is partnered by "Disconnect". Wiring the same
  # target and action twice is a no-op rather than a second edge (WireSpec.describes).
  #   Then THE OFFER: a wire just made is handed my widget's current value at once (fire), unless the widget says
  # what it offers instead (reactToTargetConnection: see my header). Non-forced is sufficient (a fresh wire's
  # producer value differs from the target's, so it propagates). The marks it makes are that on-connect OFFER, not
  # an edit of the value, which is what the engine's one-edit-per-ring rule needs told apart
  # (DataflowEngine.duringWireConnection).
  wireTo: (theTarget, action) ->
    @_addWire theTarget, action
    world.dataflow.duringWireConnection =>
      if @widget.reactToTargetConnection? then @widget.reactToTargetConnection() else @fire()

  # THE WIRE VERB BY A PIN'S LABEL: what a program says where a person picks the "Connect to" menu's last row:
  # drive `theTarget`'s pin labelled `pinLabel`, as its pins() declare it and that menu shows it ("alpha 0-100"),
  # never the setter behind it. Only a pin the menu would offer is wired: one with a setter (a read-only pin is
  # never driven), of a kind my widget produces (PinSpec.acceptsKind, the filter of the menu's own list,
  # pinsOfKind). Any other REFUSES by a thrown Refusal, wiring nothing (the owner's ruling, 2026-12-10). Answers
  # the wire, its record (WireSpec): the one it made, or the one already driving that pin, since a pin is wired
  # once (_addWire).
  # scripting API
  wirePinTo: (theTarget, pinLabel) ->
    pin = theTarget.pinLabelled pinLabel
    throw new Refusal "#{theTarget.rowName()} has no\npin \"#{pinLabel}\"" unless pin?
    throw new Refusal "\"#{pinLabel}\" is only read,\nnever set" if pin.isReadOnly()
    throw new Refusal "\"#{pinLabel}\" takes no\n#{@widget.producesPinKind} value" unless pin.acceptsKind @widget.producesPinKind
    @wireTo theTarget, pin.setterName
    @_wireFor theTarget, pin.setterName

  # THE RECIPROCAL WIRE (connector plan §P8): my widget drives `action` on `theTarget` AND follows it, so the two
  # stay welded however the property changes. Same binding as wireTo, plus the reverse edge, and with the
  # on-connect push turned around.
  #   ⭐ A TRACKING control does NOT push on connect. That is what tracking MEANS: the target owns the value and
  # the control shows it, so the initial value flows target → control. Pushing instead is not a nuance, it is a
  # bug with teeth: a scrollbar's thumb starts wherever its constructor left it (a SliderWdgt is born at 50 of
  # 1..100), so a connect-time push scrolls the content to a position nobody asked for, and it lands on the NEXT
  # drain, by which time a panel that had nothing to scroll at construction may well have gained content.
  trackTarget: (theTarget, action) ->
    wire = @_addWire theTarget, action, tracks: true
    # opts only reach a record being CREATED, so say it again for a plain wire being promoted to a
    # tracking one: "also follow what you already drive" is a legitimate thing to ask twice.
    wire.tracks = true
    @_ensureTrackingEdges()
    @widget.reflectTarget()

  # THE THIRD BINDING VERB: declare a wire and move NOTHING. The direction of the on-connect push is part of what
  # a bind MEANS (trackTarget); this is the third answer, no push at all, and it is what a container wiring up
  # chrome it just BUILT means, since it built the two ends consistent and has nothing to announce.
  #   ⚠ Not a nuance for its caller. NumberPromptWdgt's slider drives `takeSliderValue`, whose connector rewrites
  # the entry field's text to the ROUNDED slider value and opens an edit on it. Firing that at construction would
  # round a fractional default away and pop a caret before the prompt is on screen.
  declareWireTo: (theTarget, action) ->
    @_addWire theTarget, action
    return

  # The shared body of the binding verbs: find or make the record, and mirror the list into the engine index.
  #   A wire IS a dataflow edge (spec §8): the index is derived/disposable (spec §2) and re-declared by the client
  # on load/copy; here the client is the wire list itself. A wire made by a verb is declared HERE, the moment it
  # is made; a wire the list brought with it (a widget copied or loaded with its wires) is declared as its widget
  # joins the world (declareEdges). fire re-derives LAZILY too, which covers what those two leave: a wire made
  # while the engine drains, where this declaration is skipped (DataflowEngine.ensureWireEdges).
  _addWire: (theTarget, action, opts = {}) ->
    @widget.wires ?= []
    wire = @_wireFor theTarget, action
    unless wire?
      wire = new WireSpec theTarget, action, opts
      @widget.wires.push wire
      # a new wire can make its target REACHABLE (storage liveness follows wires, graph-edges plan §4.3), so mark
      # the membership chokepoint. O(1), drains once per cycle.
      world.noteStorageMembershipMayHaveChanged()
    world.dataflow.ensureWireEdges @widget, @widget.wires
    return wire

  # THE UN-WIRE VERB: drop one relationship and leave the others alone: the "Disconnect" menu row, a cell letting
  # go of a value-widget grabbed out of it (CellWdgt._reactToChildGrabbed), the dataflow dropping a wire onto a
  # node it lost (DataflowEngine.severWiresIntoDyingNode), a wire onto a destroyed target pruned
  # (_pruneWiresOntoDestroyedTargets), and the world severing the liveness edges into a widget it trashes
  # (WorldWdgt).
  #   Both halves of a tracking wire go: the forward edge stops being derivable the moment the record leaves the
  # list (ensureWireEdges reconciles), but the reverse one is an edge OUT of the target that only its declarer can
  # revoke, so it is dropped explicitly. Then my widget is announced, so a wire menu's rows, which tick by asking
  # about the wire, untick it. `delete`, not an empty list left behind: an unwired widget carries no wires of its
  # own (Widget.wires).
  unwireFrom: (theTarget, action) ->
    wire = @_wireFor theTarget, action
    return unless wire?
    @widget.wires = (each for each in @widget.wires when each isnt wire)
    delete @widget.wires if @widget.wires.length is 0
    world.dataflow.ensureWireEdges @widget, @widget.wires
    world.dataflow.removeAnyChangeEdge theTarget, @widget if wire.tracks
    # a wire menu's rows tick by asking about the wire (isWireFiringPerEvent, isWireTracking): told,
    # a pinned one unticks the wire that is gone
    world.dataflow.markNonValueChange @widget
    # the cut wire may have been what kept its target reachable (storage liveness follows wires, graph-edges plan
    # §4.3), so mark the membership chokepoint.
    world.noteStorageMembershipMayHaveChanged()
    return

  # THE UN-WIRE VERB's death-driven sibling: drop every wire whose TARGET is destroyed, with unwireFrom's full
  # hygiene. Sever-at-death (DataflowEngine.severWiresIntoDyingNode) prunes these eagerly through the engine's
  # reverse index, but that index knows a wire only once it is declared: a copied or loaded widget's as it joins
  # the world, a wire made mid-drain at its widget's next fire. A target destroyed before then leaves a record
  # death could not see. Healing at the two funnels that declare such a list (declareEdges, fire) makes the
  # invariant total: no wire record outlives its target, so no derivation can re-declare an edge onto a corpse
  # and nothing can deliver into one.
  _pruneWiresOntoDestroyedTargets: ->
    return unless @widget.wires?
    for wire in @widget.wires.slice() when wire.target?.destroyed
      # public-call-sanctioned: unwireFrom is THE one un-wire verb and is settle-neutral
      # (pure list + engine-index bookkeeping, no geometry); duplicating its hygiene here
      # would state the un-wire protocol twice.
      @unwireFrom wire.target, wire.action
    return

  # ---- THE BIND GESTURE (connector plan §P2) --------------------------------------------
  # A BIND IS TWO ORDINARY WIRES, my widget's onto the other and the other's back, and nothing else. There is no
  # bind record, no bind edge and no bind flag: "these two are bound" is a QUESTION asked of the two wire lists
  # and answered fresh every time (_isTwoWayWire below). One consequence is worth stating, because it is the proof
  # the model is honest rather than a shortcut: a pair someone wires by hand in two separate "Connect to" gestures
  # IS bound, and reads as bound. The gesture saves clicks and picks the pins correctly; it does not create a
  # different kind of thing.
  #   ⭐ IT BINDS VALUE TO VALUE, and can bind nothing else. A wire delivers its producer's PRINCIPAL value
  # (DataflowEngine.pullValue → Widget.dataflowValue), so a return wire aimed at any other pin would carry a
  # quantity its producer does not own. That is not a restriction to lift later: the engine has exactly two
  # production granularities, and this is the NODE one ("a node has exactly ONE value"). The PIN one is the
  # tracking wire (trackTarget, §P8), whose reverse half asks its consumer to RE-READ rather than handing it a
  # value.
  #   ⭐ Which is also what makes the offer honest. A widget with a read/write principal pin that DRIVES is
  # precisely a widget that ANNOUNCES when its value changes, so both halves of the bind are live. Nothing on a
  # PinSpec declares "I announce", so binding an arbitrary pin could promise a reverse direction that silently
  # never fires.
  bindTo: (theTarget) ->
    # PRECEDENCE (plan §8 q3): the side whose menu opened the gesture is the source of truth, so my widget pushes
    # its value and the return wire moves nothing. declareWireTo is what makes that exact: with two pushes the
    # later one would simply win, which is an accident, not a rule.
    @wireTo theTarget, theTarget.principalPin().setterName
    theTarget.wiring().declareWireTo @widget, @widget.principalPin().setterName
    return

  #: testing

  # Can my widget be bound at all? Only if its own value is both readable and writable: the forward wire READS it
  # and the return wire WRITES it. A widget whose value is COMPUTED (a patch node's output, a fanout pin's input)
  # declares no principal pin and so never offers this, which is right: there is nothing to write back into.
  #   Public because it is asked of a candidate TARGET's wiring as well as of myself.
  canBind: ->
    pin = @widget.principalPin()
    return pin?.setterName? and pin?.getterName?

  # Can my widget bind to THIS one? Four conditions, one per thing that must be true for BOTH wires to be real:
  # neither is the other, each owns a read/write value, the other can hold a wire back (it answers a wiring: the
  # capability, not a class test, widget-citizenship), and each principal pin accepts the kind the other produces.
  # The kind is checked twice because a bind is two wires and each one has to be acceptable to the pin it writes.
  _canBindTo: (theTarget) ->
    return false if theTarget is @widget
    return false unless @canBind()
    return false unless theTarget.wiring()?.canBind()
    return false unless theTarget.principalPin().acceptsKind @widget.producesPinKind
    return false unless @widget.principalPin().acceptsKind theTarget.producesPinKind
    return true

  # Is this wire TWO-WAY: does the relationship it describes carry values in both directions? Two shapes answer
  # yes, and they are the engine's two production granularities:
  #   • a TRACKING wire (§P8): my widget drives its pin and re-reads that same pin. Its reverse half is a
  #     firesOnAnyChange edge I declared, not a record the target holds.
  #   • a BOUND pair (§P2): the target holds a wire back onto my widget's principal pin.
  # Derived, never stored. A fact stated twice will disagree (PinSpec's header), and here the drift is reachable
  # in one gesture: duplicate half of a bound pair and the copy drives the original while nothing drives the copy.
  # Asked fresh, its row says ➜ and tells the truth with no bookkeeping to duplicate, serialize or forget.
  _isTwoWayWire: (wire) ->
    return true if wire.tracks
    return false unless @canBind()
    return true if wire.target.wiring()?.isWiredToActionOf @widget, @widget.principalPin().setterName
    return false

  # Does my widget hold a wire driving `action` on `theTarget`? The PUBLIC sibling of _wireFor, and it exists
  # because this is a question one widget's wiring asks ANOTHER's ("do you drive mine back?"), which is how a bind
  # is recognised without either side recording that it is bound.
  isWiredToActionOf: (theTarget, action) ->
    return (@_wireFor theTarget, action)?

  #: accessing

  # The record for THIS relationship, if my widget holds it. The identity of a wire is the pair, so re-wiring the
  # same target and action finds the existing record instead of adding a twin.
  _wireFor: (theTarget, action) ->
    return undefined unless @widget.wires?
    for wire in @widget.wires
      return wire if wire.describes theTarget, action
    return undefined

  #: testing

  # Does THIS wire (its identity, the (target, action) pair) fire per event / also track its target? False for a
  # wire my widget does not hold (one cut since the row was built). What the wire menu's rows tick by: they name
  # the wire and ask, never hold the record, so a copy of a pinned wire menu asks about the real wire of the real
  # widget (openWireMenu).
  isWireFiringPerEvent: (theTarget, action) ->
    (@_wireFor theTarget, action)?.isFiringPerEvent() ? false

  isWireTracking: (theTarget, action) ->
    (@_wireFor theTarget, action)?.isTracking() ? false

  # Does my widget drive this one at all, by any of its wires? The membership question a container asks about the
  # chrome it holds: "is this scrollbar MINE, or one left pointing at another panel?"
  # (ScrollIndicatorHostWdgt._reLayoutBar). A SEARCH, not a field comparison, because the answer may live in any
  # of the wires.
  isWiredTo: (theTarget) ->
    return false unless @widget.wires?
    for wire in @widget.wires
      return true if wire.target is theTarget
    return false

  #: accessing

  # The wire my widget FOLLOWS, for a control that reflects what it drives (SliderWdgt.reflectTarget). The FIRST
  # one: a slider has one thumb and can only show one value, so tracking a second target would be a display with
  # no way to render it. Nothing builds such a control today.
  trackingWire: ->
    return undefined unless @widget.wires?
    for wire in @widget.wires
      return wire if wire.tracks
    return undefined

  #: pins and dataflow

  # THE MENU ADAPTER. Its first two parameters are not mine to choose: a menu/button action is dispatched as
  #   target[action].call target, theButton, subject, arg1, arg2   (ButtonWdgt)
  # so the picked target and property necessarily ride slots 3 and 4. That fixed foreign convention is the ONLY
  # reason this signature has leading ignored slots: a caller wiring a circuit in code wants wireTo above, because
  # passing `undefined, undefined` to reach past a dispatcher's slots is exactly the hole R3 names
  # (docs/architecture/constructor-and-parameter-conventions.md).
  setTargetAndActionWithOnesPickedFromMenu: (ignored, ignored2, theTarget, action) ->
    @wireTo theTarget, action

  # THE FIRE: my widget's value moved. The ONE onward tell, called by the widget where its value is written. It
  # derives the producer->target edges from the wire list (ensureWireEdges) and marks the widget stale; the
  # engine's drain then PULLS its dataflowValue and DELIVERS it along each edge
  # (DataflowEngine._deliverWireValue), routing to the target's dedicated _<action>Connector variant when it
  # defines one (the reactive settle lane that JOINS an enclosing settle: Widget._settleLayoutsAfterOrJoinEnclosingPass
  # / check-layering [P]) and to the public action otherwise (setValue / setInput1 / setColor / ... never open a
  # settle, so the public name is already sound: census, connection-cascade-settle-fix-plan.md fact 13). A wire's
  # action stays the menu-friendly public name everywhere (menus, hard-wired app circuits).
  fire: ->
    # heal before deriving: a wire whose target DIED must neither re-declare its edge nor
    # count as "there are wires" (see _pruneWiresOntoDestroyedTargets).
    @_pruneWiresOntoDestroyedTargets()
    # ⭐ TWO JOBS, and the wire check belongs to only ONE of them. DELIVERING needs wires; ANNOUNCING does not: a
    # widget can be WATCHED by something it does not drive (a firesOnAnyChange re-reader, §P8), which is exactly a
    # FOLLOWER's situation. Were the announcement a side effect of the delivery, an unwired widget would change
    # its value in total silence and nothing tracking it would ever learn.
    #   markNonValueChange rather than markStale, and here the two are behaviourally IDENTICAL: with no wires
    # there is no wire EDGE, so the only out-edges the widget can have are the re-reading ones, and both verbs
    # wake those. What differs is the cost of saying it to nobody: markNonValueChange returns before pooling
    # anything unless someone re-reads the widget, and the callers are plain setters that run on every keystroke
    # and are almost never watched.
    unless @widget.wires?.length
      world.dataflow.markNonValueChange @widget
      return
    # under the engine a wire carries NO value: the fire only marks the widget STALE, and the drain PULLS its
    # dataflowValue when it delivers along its edges (spec §3, notifications carry no values). ONE markStale
    # serves however many wires there are: the drain walks the out-edges. markStale is echo-suppressed while the
    # engine is applying the widget (DataflowEngine.markStale).
    #   Derive the edges from the wire list if they aren't declared yet. The verbs declare a wire as they make it
    # and a joining widget declares the wires it came with (declareEdges), so what is left for this is a wire made
    # while the engine drained, which the engine skips: it gets its edge here, the next time its widget fires at
    # event time. Idempotent when the index already matches; no-op mid-drain.
    world.dataflow.ensureWireEdges @widget, @widget.wires
    # ...and, for a TRACKING control, the opposite edges from the same local facts (see below).
    @_ensureTrackingEdges()
    world.dataflow.markStale @widget
    return

  # THE DECLARATION: give the engine the edges of every wire my widget holds: the forward ones (ensureWireEdges)
  # and, for a tracking wire, the opposite one (_ensureTrackingEdges). The verbs declare a wire as they make it,
  # so this is for a list that reached its widget with NO verb: the wires a widget was copied or loaded with.
  # The engine's index is derived, never copied or saved (dataflow spec §2), so such a widget arrives with its
  # records and none of its edges. A subtree joining the world asks this of every widget in it that holds wires
  # (Widget._addNoSettle).
  #   ⚠ Waiting for the widget's first fire instead does not do: a widget DRIVEN by a wire fires its own wires
  # inside the drain, where no edge is derived, so a copied or loaded circuit stopped at its first driven widget
  # (a slider drove a text, and what the text drove never heard).
  #   ⭐ It declares and moves NOTHING, as declareWireTo: a copy arrives saying what its original says, and an
  # offer on arrival would write over whatever a target was given since its wire last delivered. A widget whose
  # own value changes as it joins says so itself, by firing (a duplicated switch going back to its first button).
  #   The prune comes first: a target destroyed while the list was unknown to the index is a record death could
  # not sever (_pruneWiresOntoDestroyedTargets). Idempotent, so a subtree that joins again (a drop, a move to
  # another parent) costs one comparison a wire.
  declareEdges: ->
    @_pruneWiresOntoDestroyedTargets()
    world.dataflow.ensureWireEdges @widget, @widget.wires
    @_ensureTrackingEdges()
    return

  # ---- tracking: the REVERSE half of a wire (connector plan §P8) -----------------------
  # A wire is ONE-WAY: my widget drives its `action` on its `target`. A control that must stay WELDED to what it
  # drives (a scrollbar and its content) also has to FOLLOW it when the property changes by any other means.
  # `trackTarget` declares that second, opposite edge: target → control, `firesOnAnyChange`, so the target's
  # markNonValueChange wakes the control too. That announcement is the honest one for a property that is not the
  # target's VALUE (a viewport has no principal pin at all), and it is why the edge asks to re-read rather than to
  # be handed something.
  #   The control never reads the delivered value: its `reflectTarget` re-reads the pin the tracking wire's own
  # action writes. So a DUPLICATED control, which keeps its wire records and nothing else, tracks exactly what it
  # drives, with no field naming the property a second time.
  #   The flag lives on the WIRE (WireSpec.tracks), which is where it belongs: tracking is a property of the
  # RELATIONSHIP, so a widget can follow one target while merely driving another. As a prototype default on
  # WireSpec it costs an ordinary wire no own property.
  #
  # Derive the tracking edges from the wire list, exactly the way ensureWireEdges derives the forward ones: the
  # index is derived and disposable (dataflow spec §2) and the client re-declares it, and the client here is the
  # wire list. Idempotent, so it is cheap on every fire and on every re-add, which is what makes a duplicated or
  # re-parented control re-subscribe with no bookkeeping of its own to duplicate or serialize. The half of
  # declareEdges that a tracking wire adds; trackTarget asks it as it makes one.
  #   Dedup asks the index (hasEdge) rather than keeping a field. That reads "is there ANY edge target → my
  # widget", which is the right question here: a target that drove it back would be a two-wire ring, which no
  # caller builds and which §P2 addresses explicitly.
  _ensureTrackingEdges: ->
    return unless @widget.wires?
    for wire in @widget.wires when wire.tracks
      continue if world.dataflow.hasEdge wire.target, @widget
      world.dataflow.addEdge wire.target, @widget, action: "reflectTarget", firesOnAnyChange: true
    return

  #: testing

  # ---- THE FOLLOW GESTURE (connector plan §P2 residue) --------------------------------
  # PIN granularity's answer to "Bind ⇄", and it is not a second chooser: the wire the gesture needs ALREADY
  # EXISTS. "Connect to" offers every drivable pin, so a slider can already be wired onto a viewport's `scroll y`;
  # what it cannot do by that is FOLLOW it. So the gesture is a promotion of a wire you are already looking at,
  # and it lands in that wire's own menu beside "Fires per event", costing the enclosing menu no row at all.
  #   ⭐ `trackTarget` is its verb: its own note reads "say it again for a plain wire being promoted to a tracking
  # one". This is that caller.
  #   ⛔ What it is NOT is "Bind ⇄" with a wider filter. §P2 restricted itself to principal ⇄ principal because at
  # NODE granularity the precondition is equivalent to a checkable one; at PIN granularity that equivalence
  # breaks, so the precondition has to be ASKED, which is what the three conditions below do.
  #
  # Can this wire also carry values BACK? Three things must hold, and each is asked of the party that owns the
  # answer:
  #   • my widget can only SHOW one value, so a second tracking wire would be a display with no way to render it
  #     (trackingWire takes the first). One follow at a time.
  #   • the pin must be READABLE (there is nothing to re-read otherwise) and it must ANNOUNCE, or the re-read never
  #     happens and the follower goes quietly stale. Both are declared on the PinSpec, and `announces` exists for
  #     exactly this question.
  #   • my widget must be able to render THAT pin, which only it knows (SliderWdgt.canReflectPin). A widget that
  #     declares no answer follows nothing, which is why the row is absent from every wire but a slider's today.
  _canTrackWire: (wire) ->
    alreadyTracking = @trackingWire()
    return false if alreadyTracking? and alreadyTracking isnt wire
    pin = wire.target.pinDrivenBy? wire.action
    return false unless pin?.getterName? and pin.announces
    return false unless @widget.canReflectPin?
    return @widget.canReflectPin wire.target, pin

  #: menus

  # ---- the connection menu -------------------------------------------------------------
  # The "connect a target" block, appended identically by every widget that drives, after its own rows (my
  # header), so it closes the menu on every page: a divider, the "Connect" gesture submenu, then ONE ROW PER LIVE
  # WIRE. A class that adds rows puts them before it (StringWdgt._addTextMenuEntries); a second call would show
  # every wire twice. The widget makes the call inside its own rows hook, never the menu's builder for it: a
  # viewport builds its text's rows into its own menu by that hook (ViewportWdgt, takesOverAndMergesChildrensMenus),
  # and the block must come with them.
  #   ⭐ Those rows are the point of a LIST of wires. A widget that owns a list can SHOW what it drives, and each
  # row opens that wire's own little menu (policy + disconnect), so wiring is legible and reversible.
  #   ⛔ NO isIndexPage fork, of the label or of the block: `isIndexPage` is false only on the test harness, so a
  # fork on it splits "the product" from "the tests", and hides from the suite whatever the product shows (it hid
  # a text's doubled block).
  #   ⭐ The GESTURES are grouped behind one submenu row, and the live wires are not. That split is the meaning of
  # the two halves: "Connect" opens the things my widget can DO, while a wire row is a thing that IS: a status
  # line you read, and cut from where you read it.
  #   Grouping also costs the enclosing menu ZERO rows for the second gesture, and that thrift is worth keeping
  # even though an over-tall pop-up SCROLLS its rows rather than putting them out of reach: a `SimpleTextWdgt`
  # inside a viewport builds a merged menu of about full height, so every top-level row this block adds is one
  # the reader has to scroll past. Rows are affordable here; free they are not. (The third gesture, "Follows it
  # too", costs nothing at all: it lives in the wire's own menu, one level further down.)
  #   Every row of the block, and of the menus it leads to, is MINE: its action is one of my methods and its
  # target is me, a view made for that menu. A copied or saved menu keeps a copy of the view, which still names
  # the real widget, so its rows act on the real wires.
  addMenuEntriesTo: (menu) ->
    menu.addLine()
    menu.addMenuItem "Connect", @, "openConnectionGestureMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "connect this widget\nto another one"
    @_addWireMenuEntries menu

  # The two ways to relate my widget to another, one level down. They belong together: both answer "which
  # widget, and how", and they differ only in how many directions the relationship carries values.
  #   The kind of property my widget can drive is read from its `producesPinKind`, the SAME declaration
  # openTargetPropertySelector filters the target's pins by, so the tooltip cannot describe a menu other than the
  # one it opens. A widget that drives any kind names none: the sentence reads "whose property".
  #   ⭐ "Bind ⇄" appears only when there is something to bind to: the same rule `canBind` applies to the
  # SUBJECT, applied to the WORLD. The asymmetry with the always-offered "Connect to" is earned rather than
  # sloppy: almost anything has a drivable pin, so connecting is nearly always possible, whereas binding needs
  # the OTHER side to own a value of a matching kind, which is rare and rarer still among the widgets mine
  # overlaps. An item that is nearly always a dead end is worse than no item. Asking here rather than in the
  # enclosing menu also means the candidate walk runs on a CLICK, not on every context menu a driving widget
  # opens.
  #   Opened by the "Connect" row (slot 1), beside which it stands (MenuWdgt.popUpAtHand); its two rows keep it
  # open as their own menus open beside them, as every submenu row keeps its menu.
  openConnectionGestureMenu: (menuItem) ->
    menu = new MenuWdgt menuItem, target: @widget, title: "connect"
    kind = @widget.producesPinKind
    kindWord = if kind isnt "any" then kind + " " else ""
    menu.addMenuItem "Connect to", @, "openTargetSelector", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: ("choose another widget\nwhose " + kindWord + "property\n will be" + " controlled by this one")
    if @canBind() and @_bindableTargets().length > 0
      menu.addMenuItem "Bind ⇄", @, "openBindSelector", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "keep this widget's value\nand another's in step,\nboth ways"
    menu.popUpAtHand()

  # The "target" chooser, opened by the "Connect to" row (slot 1), beside which it stands (MenuWdgt.popUpAtHand),
  # as every menu of this gesture stands beside the row that opened it.
  openTargetSelector: (menuItem) ->
    choices = world.plausibleTargetAndDestinationWidgets @widget
    if choices.length > 0
      menu = new MenuWdgt menuItem, target: @widget, title: "target"
      # a connection pin is never a target; each row names its widget, told apart from the
      # other rows' (CommandPanelWdgt.rowLabelsNaming)
      targets = (each for each in choices when !(each.isConnectionPin?()))
      labels = CommandPanelWdgt.rowLabelsNaming targets
      targets.forEach (each, i) =>
        menu.addMenuItem labels[i], @, "openTargetPropertySelector", closesUnpinnedPopUps: false, opensSubmenu: true, arg1: each, representsAWidget: true
    else
      menu = new MenuWdgt menuItem, target: @widget, title: "no targets available", titleKind: "message"
    menu.popUpAtHand()

  # Menu-dispatched (slot 3 the widget picked in the "target" chooser): the "target property" chooser, one row
  # per drivable pin of that widget of the kind mine produces (Widget.pinsOfKind). Each row wires that pin's
  # setter (setTargetAndActionWithOnesPickedFromMenu).
  #   A row shows its pin's label capitalised ("Alpha 0-100"); the pin keeps its label as it is, its identity
  # (pinLabelled, principalPinLabel, a wire's describeConnection). `menuItem` is the target's row in the "target"
  # chooser, the menu's opener, so the menu stands beside it (MenuWdgt.popUpAtHand).
  openTargetPropertySelector: (menuItem, ignored2, theTarget) ->
    pins = theTarget.pinsOfKind @widget.producesPinKind
    menu = new MenuWdgt menuItem, target: @widget, title: "target property"
    for pin in pins
      menu.addMenuItem (CommandPanelWdgt.rowLabelOfValue pin.label), @, "setTargetAndActionWithOnesPickedFromMenu", arg1: theTarget, arg2: pin.setterName
    if pins.length == 0
      menu = new MenuWdgt menuItem, target: @widget, title: "no target properties available", titleKind: "message"
    menu.popUpAtHand()

  # The widgets mine could bind to right now: the same overlap-based candidate walk "Connect to" uses, narrowed
  # by _canBindTo's four conditions. "Connect to" lists every plausible widget and filters PROPERTIES in the menu
  # after it; a bind has no property step (both pins are forced), so the filtering has to happen HERE instead. A
  # widget that cannot be bound therefore never appears, rather than appearing and then having nothing to offer.
  #   Asked TWICE per gesture (once to decide whether to offer the item at all, once when the chooser opens)
  # deliberately, rather than caching the first answer: the world can change between building a menu and clicking
  # its row, and a stale list would offer a target that has moved away or died.
  _bindableTargets: ->
    each for each in world.plausibleTargetAndDestinationWidgets @widget when @_canBindTo each

  # Opened by the "Bind ⇄" row (slot 1), beside which it stands (MenuWdgt.popUpAtHand).
  openBindSelector: (menuItem) ->
    choices = @_bindableTargets()
    # the empty branch is not dead: the item is only offered when this list was non-empty, but
    # that was at menu-BUILD time, and a target can be dragged away or destroyed before the click.
    if choices.length > 0
      menu = new MenuWdgt menuItem, target: @widget, title: "bind with"
      # ⚠ TERMINAL, so it closes the pop-ups, unlike openTargetSelector's twin, which passes
      # closesUnpinnedPopUps: false because ITS click opens a second menu (the property chooser)
      # that has to stack on a chooser still standing underneath. Picking a bind target completes
      # the gesture, so leaving the cascade open would strand a menu with nothing left to do.
      #   A row names its widget and nothing more (CommandPanelWdgt.rowLabelsNaming): the header
      # ("bind with") already says what the pick does.
      labels = CommandPanelWdgt.rowLabelsNaming choices
      choices.forEach (each, i) =>
        menu.addMenuItem labels[i], @, "bindToOnePickedFromMenu", arg1: each, representsAWidget: true
    else
      menu = new MenuWdgt menuItem, target: @widget, title: "nothing to bind with", titleKind: "message"
    menu.popUpAtHand()

  # Menu-dispatched (slots 1-2 are the dispatcher's: see setTargetAndActionWithOnesPickedFromMenu).
  bindToOnePickedFromMenu: (ignored, ignored2, theTarget) ->
    @bindTo theTarget

  # One row per live wire, each naming what it drives ("Panel · color", WireSpec.descriptionsOf) and opening that
  # wire's own menu. Nothing at all for an unwired widget, whose menu then ends with the "Connect" row.
  #   The ARROW is the whole reading of the relationship's direction: ➜ for a wire that only drives, ⇄ for one
  # that also carries values back (a tracking wire or half of a bound pair). Derived per row at open time, so a
  # menu never shows a direction that has stopped being true. The arrow is the row's WORDING and says which way
  # values flow; that the row leads on to the wire's menu is a separate fact, drawn as its submenu chevron
  # (opensSubmenu).
  #   A row STANDS FOR the widget its wire drives, like every row that names a widget: hovering it highlights
  # that widget (MenuItemWdgt.representedWidget). So it carries the wire as its IDENTITY, the (target, action)
  # pair (WireSpec.describes), which openWireMenu resolves back to the wire at the click.
  _addWireMenuEntries: (menu) ->
    return unless @widget.wires?
    descriptions = WireSpec.descriptionsOf @widget.wires
    for wire, i in @widget.wires
      arrow = if @_isTwoWayWire wire then " ⇄" else " ➜"
      menu.addMenuItem descriptions[i] + arrow, @, "openWireMenu",
        closesUnpinnedPopUps: false
        opensSubmenu: true
        toolTip: "what this connection does,\nand how to remove it"
        arg1: wire.target
        arg2: wire.action
        representsAWidget: true
    return

  # Menu-dispatched (slot 1 the connection row, the menu's opener, beside which it stands: MenuWdgt.popUpAtHand;
  # slot 2 the dispatcher's, see setTargetAndActionWithOnesPickedFromMenu; slots 3-4 the wire's identity, see
  # _addWireMenuEntries): the per-wire menu behind a connection row, headed by the row's own description. Three
  # entries at most: change how it delivers, make it two-way, or cut it. The middle one appears only when the
  # relationship can really carry values back (_canTrackWire), the same rule "Bind ⇄" follows, and for the same
  # reason: an item that is nearly always a dead end is worse than no item.
  #   The row was built when its menu opened, so by the click the wire may be gone: then there is nothing to show.
  openWireMenu: (menuItem, ignored2, theTarget, theAction) ->
    wire = @_wireFor theTarget, theAction
    return unless wire?
    description = (WireSpec.descriptionsOf @widget.wires)[@widget.wires.indexOf wire]
    menu = new MenuWdgt menuItem, target: @widget, title: description
    # ⭐ every row carries the wire's IDENTITY, the (target, action) pair, as the connection rows do
    # (_addWireMenuEntries), never the record: a WireSpec is a part of my widget, and a copied menu would hold a
    # clone of it, ticking from the clone, toggling the clone, and (a tracking clone) cutting the real wire's back
    # edge. Each row resolves the wire at its press, and ticks by asking ME about it (isWireFiringPerEvent,
    # isWireTracking: the readerArguments name the wire), so two rows for two wires tick independently, and a copy
    # of this menu drives the real wire. A tick is re-read when my WIDGET announces (announcedBy): it is the
    # widget the engine knows, and I am only a view of it.
    wireNamed = [theTarget, theAction]
    label = "Fires per event"
    menu.addMenuItem label, @, "toggleFiresPerEventOfWire",
      toolTip: "deliver on every event (a synchronous mini-pass)\ninstead of once per cycle"
      arg1: theTarget
      arg2: theAction
      reflection: MenuRowReflectionSpec.tickWhen @, "isWireFiringPerEvent", true, label, readerArguments: wireNamed, announcedBy: @widget
    if @_canTrackWire wire
      followLabel = "Follows it too"
      menu.addMenuItem followLabel, @, "toggleTrackingOfWire",
        toolTip: "also FOLLOW this property,\nso the two stay in step\nhowever either one moves"
        arg1: theTarget
        arg2: theAction
        reflection: MenuRowReflectionSpec.tickWhen @, "isWireTracking", true, followLabel, readerArguments: wireNamed, announcedBy: @widget
    menu.addMenuItem "Disconnect", @, "disconnectWire",
      toolTip: "stop driving\n" + description
      arg1: theTarget
      arg2: theAction
    menu.popUpAtHand()

  # ---- firesPerEvent: per-wire delivery policy (dataflow; spec §4/§8) ------------------
  # false (default) = POOLED: ten drag events + a tick in one frame collapse to ONE recompute
  #   batch, drained once per cycle using final values.
  # true = PER-EVENT: a synchronous mini-pass inside each event (side-effects-per-event,
  #   read-your-writes within a frame), at N× the evaluation cost.
  # The flag rides the edge record's opts (WireSpec.edgeOpts). The PER-EVENT lane is still DEFERRED: delivery
  # POOLS regardless of the flag (the two are screen-indistinguishable, spec §13); the menu toggle stores it
  # against the day the mini-pass lands. It lives on the WIRE (WireSpec.firesPerEvent): "a per-wire delivery
  # policy", a fact stated once per relationship.
  #
  # Menu-dispatched (slots 3-4 name the wire, as openWireMenu's rows carry it; a wire cut since the row was built
  # is nothing to act on): flip THIS wire's policy. A plain boolean flip: no layout and no tree mutation, hence no
  # settle (check-layering-clean); nothing visual changes. Then re-declare, because the policy rides the edge
  # record and the index must not disagree with the wire. ANNOUNCE it on my WIDGET, whose announcements the rows
  # re-read on (openWireMenu), so every open menu showing that row re-ticks, a copied one included;
  # markNonValueChange, NOT markStale: what moved is not the widget's value, so nothing must be re-delivered.
  toggleFiresPerEventOfWire: (ignored, ignored2, theTarget, theAction) ->
    wire = @_wireFor theTarget, theAction
    return unless wire?
    wire.firesPerEvent = not wire.firesPerEvent
    world.dataflow.ensureWireEdges @widget, @widget.wires
    world.dataflow.markNonValueChange @widget

  # Menu-dispatched (slots 1-2 are the dispatcher's: see setTargetAndActionWithOnesPickedFromMenu): promote this
  # wire to a tracking one, or demote it back to one-way.
  #   Promotion goes through the PUBLIC verb, so it takes the initial value FROM the target the way every
  # tracking bind does: the thumb jumps to where the content already is rather than scrolling the content to
  # where the thumb happened to be.
  #   Demotion revokes the reverse edge explicitly, exactly as unwireFrom does: the forward edge is derived from
  # the wire list and reconciles itself, but the re-reading one is an edge OUT of the target that only its
  # declarer can revoke.
  # Slots 3-4 name the wire (its (target, action) identity, as openWireMenu's rows carry it); a wire cut since
  # the row was built is nothing to act on. ANNOUNCE on my WIDGET, as toggleFiresPerEventOfWire does and for its
  # reason.
  toggleTrackingOfWire: (ignored, ignored2, theTarget, theAction) ->
    wire = @_wireFor theTarget, theAction
    return unless wire?
    if wire.tracks
      wire.tracks = false
      world.dataflow.removeAnyChangeEdge wire.target, @widget
    else
      @trackTarget wire.target, wire.action
    world.dataflow.markNonValueChange @widget

  # Menu-dispatched: cut this wire.
  #   ⭐ A TWO-WAY relationship ends in BOTH directions, because that is the relationship the row named. Cutting
  # only one half would leave a wire that still reads as a connection from the OTHER widget's menu and cannot be
  # seen at all from this one. A tracking wire already behaves this way (unwireFrom revokes the reverse edge it
  # declared), so this is the same rule reaching the other kind of two-way wire, not a second rule.
  #   The reciprocal call needs no guard of its own: a target that drives nothing answers no wiring, and
  # unwireFrom returns at once when there is no such record, so a one-way wire simply loses its one half. It also
  # cannot recur: it is unwireFrom being called, not disconnectWire.
  # Slots 3-4 name the wire, as openWireMenu's rows carry it; one cut since is nothing to act on.
  disconnectWire: (ignored, ignored2, theTarget, theAction) ->
    return unless (@_wireFor theTarget, theAction)?
    myPin = @widget.principalPin()
    @unwireFrom theTarget, theAction
    theTarget.wiring()?.unwireFrom @widget, myPin.setterName if myPin?.setterName?
