# The mouse cursor. Note that it's not a child of the WorldWdgt, this widget
# is never added to any other widget. [TODO] Find out why and write explanation.
# Not to be confused with the HandleWdgt

class ActivePointerWdgt extends Widget

  # The kind of pointer the stroke in progress belongs to ('mouse' | 'pen' | 'touch'), taken from
  # every down and every move. It is per-STROKE, not a device setting: a hybrid machine mixes a
  # trackpad, a pen and a finger in one session and each stroke answers for itself.
  pointerType: undefined
  mouseButton: undefined
  # used for example to check that
  # mouseDown and mouseUp happen on the
  # same Widget (otherwise clicks happen for
  # example when resizing a button via the
  # handle)
  mouseDownWdgt: undefined
  mouseDownPosition: undefined
  wdgtToGrab: undefined
  grabOrigin: undefined
  # Is what I carry a NEW widget, one that stood nowhere when I lifted it? Set by the grab, read and cleared by the
  # drop, which tells the surface the widget comes to stand on, so that surface's undo can take it back.
  carryingANewWidget: false
  # WHERE WHAT I CARRY STOOD when a person lifted it (PanelWdgt.standingOf: its surface, the widget, its place
  # there, and two facts of its standing there), or undefined: read before the lift resolves the figure that comes
  # onto me (noteAboutToLift), kept by the grab only if it is of the very widget grabbed, read and cleared by the
  # drop, which says where the widget came to stand (PanelWdgt.noteGestureEnded: a step of that surface, of the one
  # reached, or of both), and tells that surface the lift is over wherever that is. Until then the surface may ask
  # whether a child leaving it is the one being lifted (isLiftingOff).
  liftedFrom: undefined
  # --- drag-embed dwell-to-arm state (docs/specs/drag-embed-interaction-spec.md §6) -------------
  # Live only while float-dragging a payload; all cleared by _endDragEmbedInteraction on release.
  dragEmbedCandidate: undefined              # innermost receptive widget under the cursor (undefined = none / world)
  dragEmbedReluctant: undefined              # innermost view-mode editing-amenity widget, when NO candidate
  dragEmbedDockBand: undefined               # {host, side} when the candidate is a host's EDGE BAND, not its body
  dragEmbedLingerOriginPoint: undefined      # pointer position where the current linger began
  dragEmbedLingerOriginEventTime: undefined  # EVENT.time (never wall-clock) at that origin — the arm clock
  dragEmbedLingerOriginWallTime: undefined   # world.inputClockNow() at that origin, in ms: the wall time with no macro playing (ring animation off a test only, never the decision)
  dragEmbedArmed: false                # window payload: has the dwell elapsed?
  _dragEmbedOutlinedWdgt: undefined          # which widget we currently declare into the highlight style channel
  # --- press-and-hold recognizer (the touch grammar, ruling I2) ----------------------------------
  # Per STROKE, not per device: every field here is re-established at the press and answers for
  # that one press. Plain scalars and booleans, but for the pop-up the hold opened: a WIDGET
  # reference, so a pop-up that dies or is put away is also forgotten from it
  # (_forgetBookingsLeavingWith), and a teardown owes the rest nothing beyond the shared press clear
  # (_forgetPressBookkeeping) that a cancel also reaches. The
  # last one is kept for EVERY pointer: with the stroke's pane below, it is what decides whether the
  # stroke is a scroll (_strokeScrolls) — which cancels part of the press's audience, and makes the
  # release owe no click.
  pressOriginPoint: undefined                # pointer position where the press began
  pressOriginEventTime: undefined            # EVENT.time at that press — the hold's ONE clock
  _pressArmedForMouseSemantics: false        # do this stroke's drags mean what a mouse's would?
  _pressHoldFired: false                     # the hold opened its menu, so this stroke owes no click
  _pressHoldMenu: undefined                  # the pop-up that hold opened, while it stands: a move that lifts puts it away, and no other
  _pressTravelledPastDragThreshold: false    # the press went past grabDragThreshold of its origin
  # --- the stroke's SCROLL (ViewportWdgt's direction latch) ---------------------------------------
  # Per stroke too, and cleared with the recognizer above — at the next press, a cancel, a teardown
  # — but WIDGET references, so a dying widget, or one put away, is also forgotten from them
  # (noteWidgetDestroyed / noteWidgetClosed).
  # The owner is told at the press, by the pane itself; the stroke's pane is fixed once, at the
  # drained event where the press crossed grabDragThreshold, and is undefined until then — and for
  # the whole stroke when it lifted what it pressed instead, or no pane took its press.
  _pressScrollOwner: undefined               # the innermost pane with something to scroll that the press reached: it took the press
  _strokeScrollPane: undefined               # the pane that took this stroke's scroll — the owner's latch chose it
  # --- the stroke's SELECTION (StringWdgt.selectsWhenDragged) -------------------------------------
  # A drag can mean a third thing besides a lift and a scroll: a selection in the text the press
  # landed on. The text is booked at the press, as what a drag would lift is (wdgtToGrab; a press
  # books at most one of the two, since a text selects only where nothing lifts); whether the stroke
  # selects is fixed once, at the drained event where the press crossed grabDragThreshold, where its
  # scroll is fixed too. Both are per stroke and cleared with the press's other bookings. What a
  # selecting stroke LEAVES outlives it: a selection in a text that holds no caret stands, and is
  # remembered here, until a press elsewhere ends it (_endStandingSelectionUnlessPressedOn). Widget
  # references, so a dying widget, or one put away, is forgotten from them too.
  textToSelectIn: undefined                  # the text a drag from this press selects in
  _strokeSelects: false                      # this stroke's drag is a selection in that text
  textWithStandingSelection: undefined       # the text holding a selection a drag left with no caret in it
  # --- the press's AUDIENCE: THE PRESS LIFECYCLE ---------------------------------------------------
  # A primary press is told to the widget it hit, then on up the chain for as long as each receiver
  # passes it on (each one's pressBegan answers that: true hands it to the parent, false keeps it —
  # Widget.pressBegan). I drive that climb and RECORD who heard it, leaf first; the record is the
  # press's audience, and it is never re-walked: a lift re-parents what it picks up, so the chain at
  # the release is not the chain the press climbed.
  #   Every member is told EXACTLY ONE ending, through ?() — a widget with nothing to do when its press
  # ends declares neither verb:
  #  - pressCancelled(), the moment the stroke becomes something that is not a press on that content:
  #     · a SCROLL (_strokeScrolls, decided once, at the drained event where the press leaves the
  #       grab radius): the members inside the pane that took the stroke are cancelled — the pane
  #       carries them along with the pointer and scrolls, it does not press them — while that pane
  #       and the members above it keep the press;
  #     · a LIFT (grab starting a float-drag): every member, since what the press landed on is
  #       carried from there on, and the drop that ends the stroke owes no ending of its own;
  #     · an ABORT (processPointerCancel): whatever is still owed;
  #     · a CLOSE (noteWidgetClosed): the members inside a widget put away mid-stroke.
  #  - pressEnded(pos, button, buttons, ctrlKey, shiftKey, altKey, metaKey), at the RELEASE, to every
  #    member still owed one, leaf first, each with the pointer in its own plane — wherever the
  #    release lands, on every release (a hold-consumed one and a scroll's included). Whether the
  #    release is also a CLICK is a separate decision, made after the endings (_strokeOwesNoClick).
  # Neither ending says where the pointer is, and no look is picked at either: a widget's pointer look
  # is asked of me as it paints (restsOn, pressesOn, holdsPressOn), and I tell it when my answers about
  # it may have moved (_tellPointerStateChanged). A member that dies mid-stroke leaves the audience with
  # its subtree (noteWidgetDestroyed), so no ending ever reaches a corpse.
  _pressAudience: undefined                  # the members still owed an ending, leaf first
  # THE MARK WHOSE STROKE I AM LAYING (an instance of the tool class in reach of the surface a primary press
  # landed on: _beginHostedStroke), undefined while I lay none: each drained move of the press takes the stroke
  # on (MarkWdgt.goTo), the release ends it (_finishHostedStroke), and a cancel, a forget of the press, or the
  # mark leaving -- alone or with its surface, on which it stands as the front child while its stroke is open --
  # abandons it (_letMarksGo). A moment of one gesture, never saved or copied: I am neither.
  _strokeMark: undefined
  # THE MARK I ASK WHERE THE TOOL IN REACH WOULD LAND (its hovered hook: MarkWdgt.hoverAt), undefined while I
  # keep none: made at the first hover that asks (_hoverMarkOf), asked again while its class and its surface stay
  # the ones in reach, and destroyed (_letHoverMarkGo) when the tool's feedback is cleared (_showTheToolInReach:
  # no surface or no hovered hook in reach, another surface, a carry, an absent pointer), at a stroke's press,
  # when its surface leaves, when I forget the hover or the press, and when its class is removed
  # (letGoTheHoverMarkOf). Never in a tree, and never one per move or per cycle: a widget takes its class's next
  # number when it is made, and I hover once a cycle while the pointer rests.
  _hoverMark: undefined
  # NO POINTER IS ON THE GLASS: none rests anywhere, and while that is true nothing is under one.
  # It is my state when I am born (a fresh page), after a world is replaced under me (a file's load:
  # _forgetGestureBookkeepingNoSettle), and between a finger's strokes (its lift:
  # _dissolveHoverStateOfTouchStroke). A mouse or a pen ends it by moving (processPointerMove), any
  # pointer by pressing (processPointerDown); nothing a mouse or a pen does brings it back — they
  # stop, they do not leave.
  _pointerIsAbsent: true
  # THE STAY THE POINTER IS IN, of the widget whose tooltip its rest would show: {host, restingAt, restingSince,
  # rested, spent}, or undefined while it is over no widget carrying a toolTipMessage (_declareToolTip, which
  # keeps it and reads it: the one seat of when a tip shows). `restingAt` is where the pointer stands and
  # `restingSince` the decision time (_holdDecisionTime) it came to stand there: its last move, or the stay's
  # beginning; `rested` is set once it has stood there, free, for the tip's delay, and stays set wherever in its
  # widget the pointer then moves; `spent` is set by a press and by a release (spendToolTipStay), and a spent
  # stay shows no tip again: the pointer leaves its widget and comes back for a new one. A moment of the
  # pointer, never saved or copied: I am neither.
  _toolTipStay: undefined
  # whether I was dragging something (isThisPointerDraggingSomething) when I last dispatched the
  # pointer's position: a look may ask that too (a slider thumb shows no hover while I drag), so when it
  # flips, every widget the pointer is over is told (_dispatchEventsFollowingMouseMove)
  _draggingAtLastDispatch: false
  mouseOverList: undefined
  # One multi-click candidate each — widget + position + EVENT-TIME armed; see
  # MultiClickRecognizer. Replaces the six hand-mirrored double/triple fields. Instantiated
  # per-instance in the constructor (mutable state — must not be shared prototype objects).
  doubleClick: undefined
  tripleClick: undefined
  # ONE GESTURE, ONE ACT: the record of a gesture one click of which acted for the whole of it
  # (noteClickActsForItsGesture: a button opened what it names apart), a MultiClickRecognizer armed at
  # that click's release and carried on to each later click of the gesture, whose press and release
  # it consumes (_pointerContinuesAnActedGesture); empty otherwise. Matched by the gesture's own
  # measures alone -- the multi-click window in EVENT time, the grab radius -- never by the widget a
  # later click lands on. Instantiated per-instance in the constructor, as the two candidates are.
  _actedGesture: undefined
  # The multi-click recognition window: two same-spot left clicks fold into a double-
  # / triple-click only if they land within this many ms of each other. Enforced by the
  # EVENT-TIME forget gate in processPointerUp (deterministic, load-immune).
  doubleClickWindowMs: 300
  nonFloatDraggedWdgt: undefined
  # THE ANCHOR OF THE DRAG I HOLD of a widget in place (nonFloatDraggedWdgt), taken once, at the drag's first sample
  # (_anchorOfADragBeginningAt): what that widget says a drag beginning there is measured from (dragAnchorAt), or,
  # where it says nothing, where in it the pointer took hold. Handed back to it at every step.
  nonFloatDragAnchor: undefined
  # where the pointer was at that drag's step before, in the plane the drag is measured in (_pointInDragPlane), so
  # each step is told the pointer's travel since; undefined before a drag's first step
  previousNonFloatDragPoint: undefined

  constructor: ->
    @mouseOverList = new Set
    @_pressAudience = []
    @doubleClick = new MultiClickRecognizer 2
    @tripleClick = new MultiClickRecognizer 3
    @_actedGesture = new MultiClickRecognizer()
    super()
    @minimumExtent = new Point 0,0
    @_commitBounds Rectangle.EMPTY

  # Forget every widget-referencing piece of gesture bookkeeping. The hand OUTLIVES a
  # world teardown, so anything here would otherwise keep DEAD references to widgets the
  # teardown just destroyed -- and the armed multi-click records could even RECOGNIZE
  # across worlds once the event clock rewinds. Called from the shared teardown core
  # (WorldWdgt._teardownWorldStructureNoSettle), which BOTH teardown callers reach; the
  # error-recovery _softResetWorld asks for a narrower forget (forgetHoverAndNonFloatDrag).
  # Plain scalars (mouseButton, positions) are left alone: they hold no references and every
  # gesture start re-establishes them.
  _forgetGestureBookkeepingNoSettle: ->
    @_forgetPressBookkeeping()
    # ...and the text a drag left a selection standing in: it outlives its press, so the press clear
    # above does not reach it
    @textWithStandingSelection = undefined
    @grabOrigin = undefined
    @carryingANewWidget = false
    @liftedFrom = undefined
    # the drag-embed half through the verb a release uses, so the two cannot drift: it clears every
    # drag-embed field — the edge-band record ({host, side}, a widget reference) and the armed flag
    # included — and also undeclares the world's drag affordances and drops the outlined widget from
    # the highlight map, both of which the shared core has already emptied, so here those writes find
    # nothing left to do.
    @_endDragEmbedInteraction()
    forgottenOverList = Array.from @mouseOverList
    @mouseOverList.clear()
    # told like every other write of my answers: what the over-list held is the destroyed tree (told
    # nothing, a corpse is owed nothing) and, on a file's load, the world that stays
    @_tellPointerStateChanged forgottenOverList
    # the stay names a widget of the destroyed tree; the tip it declared the shared core has already let go of
    @_forgetToolTipStay()
    # a replacement world has been walked over by nobody, so no pointer rests on it until one comes,
    # as on a fresh page: where the last pointer stood is not a fact about this world
    @_pointerIsAbsent = true
    return

  # Destroy whatever I am carrying (a picked-up widget, or one mid float-drag). It belongs to the
  # OUTGOING world: the snapshot roots never include the hand, so a file being loaded restores
  # nothing into it, and the cargo dies with that world — dropped neither onto it (it is about to
  # die) nor onto the restored one (where it would land a widget the file does not have). Called
  # from the shared teardown core right after its tree destroy; on the resetWorld path
  # _softResetWorld has already dropped the cargo, so there this finds nothing.
  _discardCarriedWidgetNoSettle: ->
    until @children.length == 0
      @children[0]._fullDestroyNoSettle()
    return

  # The widget-referencing bookkeeping of a PRESS: which widget the button went down on, what a
  # drag would pick up, what is being non-float-dragged, the press's audience, the armed
  # multi-click candidates and an acted gesture's record (a later tap neither folds with nor is
  # consumed by a gesture a press ended so) — and, through the recognizer's own clear, the pane that
  # took the press and the one its stroke latched. Shared by the two occasions a press ends without a
  # release — a world teardown (above) and a cancelled stroke (processPointerCancel) — each of which
  # then clears what only it owns. The audience is forgotten, not told an ending: a cancelled stroke
  # has told it already, and a teardown's audience died with its world. Whoever loses a press answer here is told
  # that my answers moved (the widget a cancelled stroke was non-float dragging, a slider's thumb). The marks I
  # hold go too (_letMarksGo): a stroke still open is abandoned, as a cancel abandons it -- its mark destroyed once,
  # here or already as its surface's child -- and the mark I keep for hovers, which stands in no tree a teardown
  # would reach, is destroyed.
  _forgetPressBookkeeping: ->
    forgottenPress = @_pressAudience.concat [@nonFloatDraggedWdgt]
    @mouseDownWdgt = undefined
    @wdgtToGrab = undefined
    @textToSelectIn = undefined
    @nonFloatDraggedWdgt = undefined
    @_pressAudience = []
    @_tellPointerStateChanged forgottenPress
    @doubleClick.forget()
    @tripleClick.forget()
    @_actedGesture.forget()
    @_forgetPressAndHoldRecognition()
    @_letMarksGo -> true
    return

  # THE MARKS I HOLD GO where `leaves` answers true (-> true: every one, as a press is forgotten; a widget
  # leaving mid-stroke, dead or put away: _forgetBookingsLeavingWith): asked of the stroke's mark ITSELF, which
  # stands on its surface as its child, so it goes whether it leaves alone or its surface, or anything round it,
  # takes it along; asked of the surface the mark I keep for hovers stands for, which stands in no tree. An open
  # stroke there is abandoned through the mark's core (MarkWdgt._abandonNoSettle: its feedback gone, the mark
  # destroyed with what it laid, which never reached its surface -- once: a mark dying as its surface's child,
  # children first, tells me of its own death before its surface's, and is not destroyed again), and the mark I
  # keep for hovers is let go (_letHoverMarkGo). Each field is cleared before its mark
  # goes, so the death the mark tells me of (noteWidgetDestroyed) finds nothing of mine naming it. A class is not
  # removed while a stroke's mark of it stands, and its removal has me let the mark I keep for hovers of it go
  # before the class is forgotten (PackageRef.removeClass, letGoTheHoverMarkOf), so no mark outlives what it
  # stands for.
  _letMarksGo: (leaves) ->
    if @_strokeMark? and leaves @_strokeMark
      mark = @_strokeMark
      @_strokeMark = undefined
      mark._abandonNoSettle()
    @_letHoverMarkGo()  if @_hoverMark? and leaves @_hoverMark.surfaceBegunOn()
    return

  # THE MARK I KEEP FOR HOVERS GOES (_hoverMark), destroyed through its core: it stands in no tree, so nothing
  # else would take it down, and it is never anywhere a settle has work to do. Its feedback's declaration is
  # left as it stands; whoever clears the feedback clears that too (_showTheToolInReach).
  _letHoverMarkGo: ->
    mark = @_hoverMark
    @_hoverMark = undefined
    mark?._fullDestroyNoSettle()
    return

  # PUBLIC — WHETHER I KEEP A MARK FOR HOVERS (_hoverMark) that `klass` registers among its instances (one of
  # `klass` or of a subclass of it: Widget.registerThisInstance): true or false, never the mark, which is mine
  # and handed to no one. Asked by a removal of a class (PackageRef.whyClassCannotBeRemoved), which counts the
  # instances standing without it: the mark I keep for hovers is no person's work, only my question of where
  # the tool in reach would land, and the next hover that asks makes one again. A query: it changes nothing,
  # so a list's band asks it at every reflect.
  keepsAHoverMarkOf: (klass) ->
    @_hoverMark? and !!klass.instances?.has @_hoverMark

  # PUBLIC — THE MARK I KEEP FOR HOVERS GOES where it is one of `klass` (keepsAHoverMarkOf), as every let-go of
  # it goes (_letHoverMarkGo). Asked by a removal of `klass` once its refusal passes (PackageRef.removeClass),
  # before the class is forgotten, so no instance of a class gone stands in my keeping. The feedback it declared
  # stands until the next hover, which finds in reach the tool the class was made from, its holders handed it by
  # the same removal (MarkWdgt.beforeBeingRemoved), and declares that tool's feedback and keeps a mark of it where
  # the tool has a `hovered`, clearing it where it has none.
  letGoTheHoverMarkOf: (klass) ->
    @_letHoverMarkGo()  if @keepsAHoverMarkOf klass
    return

  # PUBLIC — the world's recovery after a thrown error (WorldWdgt._softResetWorld) asks me to forget
  # where the pointer is and what it non-float drags, without telling anybody an exit or the end of a
  # drag: the world may be in no state to run them. The press's audience stays. Whoever thereby loses a
  # rest or a press answer is told my answers moved (_tellPointerStateChanged), so no look stays lit by
  # a fact I do not hold; the next hover re-sync enters whatever the pointer is over again. The mark I keep
  # for hovers goes with the hover (_letHoverMarkGo), so no instance of a tool class outlives a hover I no
  # longer hold; the next hover that asks makes one again. The stay goes with it too, and the tip it declared
  # (_forgetToolTipStay): the next re-sync begins a new one where the pointer still rests.
  forgetHoverAndNonFloatDrag: ->
    forgotten = Array.from @mouseOverList
    forgotten.push @nonFloatDraggedWdgt
    @mouseOverList.clear()
    @nonFloatDraggedWdgt = undefined
    @_tellPointerStateChanged forgotten
    @_letHoverMarkGo()
    @_forgetToolTipStay()
    return

  # PUBLIC notification — a widget is dying. Widget._destroyNoSettle, the one funnel every death
  # passes through, tells me, as it tells the world's other registries of live widgets. A corpse is
  # owed nothing — no ending, no end of a drag — so all it takes is the bookings it leaves with
  # (_forgetBookingsLeavingWith). Containment counts because a single-widget destroy orphans the
  # subtree under it rather than destroying it (the editor-focus register's rule).
  noteWidgetDestroyed: (deadWdgt) ->
    @_forgetBookingsLeavingWith deadWdgt
    return

  # PUBLIC notification — a widget is being PUT AWAY: it goes into storage alive (the bin, or the
  # shelf when something still reaches it), or the storage it rests in leaves the world. Every close
  # passes through Widget._closeNoSettle, which tells me (a close button, a menu's Close or Move to
  # trash, a filing, a drop on the bin's icon); the storage sorter tells me when it files a resident
  # of the bin, which an open bin window shows, away to the shelf; and the bin tells me when its
  # window closes and takes it off the desktop. It is the death funnel's twin, because a widget put
  # away leaves the world the stroke acts on as surely as a dead one, and a booking left naming it is
  # acted on the same way: a pressed move lifts it back out of storage onto me and the release drops
  # it on the desktop. I am told the FIGURE that leaves (the island a tilted widget rides in, when
  # there is one) before it leaves its parent, so I can still see that it is the payload I carry.
  #   Unlike a corpse, a widget put away can come back, so it is owed what the stroke owes it before
  # it goes: the members of the press's audience inside it are told the press is CANCELLED — the
  # stroke stopped being a press on that content, as when a pane takes it for a scroll — and the
  # widget a non-float drag steps is told that drag is over, as a release would tell it; either
  # look left standing would come back out of storage with it. Then it takes the same bookings a
  # death takes.
  noteWidgetClosed: (closedFigure) ->
    leavesWithIt = (booking) -> booking? and closedFigure.isAncestorOf booking
    @_cancelPressOf leavesWithIt
    @nonFloatDraggedWdgt.endOfNonFloatDrag?()  if leavesWithIt @nonFloatDraggedWdgt
    @_forgetBookingsLeavingWith closedFigure
    return

  # THE BOOKINGS A WIDGET LEAVING MID-STROKE TAKES WITH IT, dead or put away. A press books widgets
  # the rest of its stroke acts on — what a drag picks up, the widget the release's click and a
  # finger's hold are about, the widget a non-float drag steps, the pane that took the press and the
  # one its latch chose to scroll, the text a drag selects in and the one a drag left a selection
  # standing in, the pop-up a finger's hold opened, the audience still owed an ending — and a
  # booking left naming a
  # widget that has left is acted on at a later event of the stroke: a pressed move lifts it onto me,
  # the release drops it back on the desktop, and an ending tells it its press is over. So every
  # booking the leaving widget is or contains is forgotten, and the stroke goes on without it. The
  # payload I carry leaves me by itself (its death detaches it, its close re-homes it), and its
  # leaving also spends the pick-up the press booked, which can be the template it was copied from
  # rather than the payload itself.
  #   Not forgotten here: the over-list, which the next dispatch re-derives from the tree and which
  # owes the leaving widget its last hoverExited (a menu row takes down the highlight on the widget it
  # stands for), and the stay that same dispatch ends once its widget is off the list, the tip it declared
  # with it (_declareToolTip); the multi-click
  # candidates, which recognize only the widget a release lands on; the acted gesture's record
  # (_actedGesture), which names no widget — only the time and place its later clicks are measured
  # from; and the drag-embed state, which the next dispatch takes down once nothing rides me
  # (_dispatchEventsFollowingMouseMove).
  #   What leaves the press's audience or stops being non-float dragged here loses a press answer, so
  # it is told my answers moved (_tellPointerStateChanged), once both bookings are forgotten: a widget
  # put away comes back showing no press. A corpse is told nothing.
  #   The marks that leave, or whose surface leaves, go as well (_letMarksGo): a stroke whose mark
  # leaves is abandoned -- what it laid goes with its mark, its surface, put away or dead, never having
  # held it -- and the mark I keep for hovers over a surface that leaves is destroyed.
  _forgetBookingsLeavingWith: (leavingWdgt) ->
    leavesWithIt = (booking) -> booking? and leavingWdgt.isAncestorOf booking
    @wdgtToGrab = undefined  if (leavingWdgt.parent is @) or leavesWithIt @wdgtToGrab
    @mouseDownWdgt = undefined  if leavesWithIt @mouseDownWdgt
    forgottenPress = (member for member in @_pressAudience when leavesWithIt member)
    forgottenPress.push @nonFloatDraggedWdgt  if leavesWithIt @nonFloatDraggedWdgt
    @nonFloatDraggedWdgt = undefined  if leavesWithIt @nonFloatDraggedWdgt
    @_pressScrollOwner = undefined  if leavesWithIt @_pressScrollOwner
    @_strokeScrollPane = undefined  if leavesWithIt @_strokeScrollPane
    @textToSelectIn = undefined  if leavesWithIt @textToSelectIn
    @textWithStandingSelection = undefined  if leavesWithIt @textWithStandingSelection
    @_pressHoldMenu = undefined  if leavesWithIt @_pressHoldMenu
    @_pressAudience = (member for member in @_pressAudience when not leavesWithIt member)
    @_tellPointerStateChanged forgottenPress
    @_letMarksGo leavesWithIt
    return

  # Forget the press-and-hold recognizer's whole per-stroke state, and the stroke's scroll facts
  # with it. An ordinary release does NOT come through here: the up still has to know whether the
  # stroke owes a click, and the next press re-establishes every field anyway.
  _forgetPressAndHoldRecognition: ->
    @pressOriginPoint = undefined
    @pressOriginEventTime = undefined
    @_pressArmedForMouseSemantics = false
    @_pressHoldFired = false
    @_pressHoldMenu = undefined
    @_pressTravelledPastDragThreshold = false
    @_pressScrollOwner = undefined
    @_strokeScrollPane = undefined
    @_strokeSelects = false
    return

  # Capability query (with CanvasWdgt; replaces `whereTo instanceof ActivePointerWdgt or ... CanvasWdgt`
  # in PenWdgt._reactToBeingAdded): "can a pen draw onto me?" -- the hand counts because a pen mid-drag
  # lives on it. Dispatched via ?() (nothing on Widget). (type-test-elimination campaign)
  acceptsPenDrawing: ->
    true

  clippedThroughBounds: ->
    # always recompute -- the empty-hand carve-out means the version key can be stale for the hand; the compute is trivial
    return @boundingBox()

  clipThrough: ->
    # always recompute -- the empty-hand carve-out means the version key can be stale for the hand; the compute is trivial
    return @boundingBox()

  # SLOW-oracle mirrors of the two overrides above (Tier J2): the hand is painted on top of everything,
  # unclipped, so its clipped / clip-through bounds ARE its (possibly inside-out / empty) boundingBox --
  # exactly what the cached overrides return. The generic clip-through-world SLOW computation would
  # intersect that boundingBox with the world and normalize an inside-out hand boundingBox to EMPTY, so it
  # would diverge from the cached override; mirror the override explicitly instead.
  SLOWclippedThroughBounds: ->
    return @boundingBox()

  SLOWclipThrough: ->
    return @boundingBox()

  # The hand does not participate in the version-keyed caches: the empty-hand carve-out
  # (__breakMoveResizeCaches) skips the geometryVersion bump for a bare pointer move, so
  # a version-stamped cache on the hand itself would serve STALE bounds mid-hover.
  # Recompute fresh, like clippedThroughBounds/clipThrough above. With children (mid
  # float-drag) every move bumps the version anyway, so nothing is lost -- the children's
  # own caches below stay exact.
  fullBounds: ->
    result = @boundingBox()
    @children.forEach (child) ->
      if child.visibleBasedOnIsVisibleProperty() and !child.isInCollapsedSubtree()
        result = result.merge child.fullBounds()
    result

  fullClippedBounds: ->
    result = @clippedThroughBounds()
    @children.forEach (child) ->
      if child.visibleBasedOnIsVisibleProperty() and !child.isInCollapsedSubtree()
        result = result.merge child.fullClippedBounds()
    result

  # ActivePointerWdgt navigation:
  # The widget the pointer is on -- where it is now, or at `screenPoint`, a place an event states that I
  # have not been moved to yet (landingWouldBakeColdText asks it of a queued release, pressWouldBakeColdText
  # of a queued press).
  #   It is the frontmost widget whose claim there is FIRM (isPointerTargetAt, and not yieldsPointerAt)
  # -- unless the frontmost widget whose claim there is LOOSE stands in that widget's own subtree, and
  # then it is the loose one. So a text's empty part, or an icon's, is the text's or the icon's over
  # the bare desktop and inside its own container, and is another widget's where another widget shows.
  topWdgtUnderPointer: (screenPoint = @position()) ->
    loose = undefined
    solid = world.topWdgtSuchThat (m) =>
      # Affine transforms (§4.6): test each candidate against the pointer mapped INTO
      # that candidate's plane. For a widget inside a non-identity island this is the
      # inverse-mapped (virtual) point — where the candidate's virtual bounds/pixels
      # live; the exact rotated-quad / per-pixel test then falls out for free. For any
      # widget NOT inside an island (⇒ always, when dormant) mappedPointerPosition IS
      # screenPoint, so this is byte-identical.
      mappedPointerPosition = m.screenPointToMyPlane screenPoint
      return false unless m.isPointerTargetAt mappedPointerPosition
      return true unless m.yieldsPointerAt mappedPointerPosition
      loose ?= m
      false
    solid ?= world
    if loose? and solid.isAncestorOf loose then loose else solid

  openContextMenuAtPointer: (wdgtTheMenuIsAbout) ->
    # note that the widgets that the menu
    # belongs to might not be under the mouse.
    # It usually is, but in cases
    # where a system test is playing against
    # a world setup that has varied since the
    # recording, this could be the case.

    # these three are checks and actions that normally
    # would happen on MouseDown event, but we
    # removed that event as we collapsed the down and up
    # into this combined higher-level event,
    # but we still need to make these checks and actions
    @destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem wdgtTheMenuIsAbout
    @stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere wdgtTheMenuIsAbout

    # the harness page's right-button indicator (ActivePointerTestSupport)
    @_flashRightButtonIndicator?() if aTestIsPlaying()

    contextMenu = wdgtTheMenuIsAbout.buildContextMenu()
    while !contextMenu and wdgtTheMenuIsAbout.parent
      wdgtTheMenuIsAbout = wdgtTheMenuIsAbout.parent
      contextMenu = wdgtTheMenuIsAbout.buildContextMenu()

    if contextMenu
      contextMenu.popUpAtHand()

  # ActivePointerWdgt floatDragging and dropping:
  #
  # floatDrag 'n' drop events, method(arg) -> receiver:
  #
  #   _beforeBeingGrabbed() -> grabTarget
  #   _reactToBeingGrabbed(oldParent) -> grabbedWdgt
  #   _reactToChildGrabbed(grabbedWdgt) -> oldParent
  #   wantsDropOfChild(wdgtToDrop) ->  newParent
  #   _beforeChildDropped(wdgtToDrop) -> newParent
  #   _reactToBeingDropped(whereIn) -> droppedWdgt
  #   _reactToChildDropped(droppedWdgt) -> newParent
  #
  # The drop's way into its target is the one a program's nest (Widget.embed) takes too: Widget._takeInAsDropped.
  #
  dropTargetFor: (aWdgt, screenPoint = @position()) ->
    # §6 4D-2b: a container decides acceptance by the payload's real class, not the transient sugar wrapper's
    # (a tilted window must still resolve to a window-accepting container). Climb by the payload-policy proxy;
    # the returned target is used by the caller for GEOMETRY on the figure itself (off any sugar figure the
    # proxy is the widget unchanged ⇒ byte-identical dormant). Asked where I am, or where a queued release
    # states it happens (landingWouldBakeColdText).
    payloadPolicy = aWdgt._dropPolicyProxy()
    target = @_dropClimbStart screenPoint
    until target.wantsDropOfChild payloadPolicy
      target = target.parent
    target

  # WHERE BOTH DROP CLIMBS START (dropTargetFor's above, resolveDragEmbedCandidates' below, so the
  # preview and the outcome start at the same widget): the top widget under the pointer -- unless
  # that widget hands the points of its own body to a widget inside it that receives drops there
  # (dropReceiverForPointsOnMyBody, asked through ?()): a window keeping a gutter around its PAGE
  # names the page's receiver for that gutter, a letterboxed stretchable page names its content
  # for its own margin, a viewport keeping a margin around its plane names the plane for that
  # margin, and a window around a pane that keeps a margin (a document) names what that margin
  # names for its own body, so a payload released in the gutter, the margin or the window's body
  # beside a document goes to the page's receiver, or to the plane, by that receiver's own drop
  # rules. The top widget is under the pointer exactly where none of its children is, so the
  # hand-off covers its own body alone. The dock offer (_dockBandUnderPointerFor) climbs from the
  # top widget itself, so a host's edge bands stay ahead of the hand-off; and a press never asks
  # this (the grab resolves its own root), so a press-drag in a window's gutter still moves the
  # window. A release that states its own place starts the same climb from there
  # (landingWouldBakeColdText asks before the release has moved me).
  _dropClimbStart: (screenPoint = @position()) ->
    top = @topWdgtUnderPointer screenPoint
    top.dropReceiverForPointsOnMyBody?() ? top

  # WOULD LANDING WHAT I CARRY NOW KEEP TEXT THAT IS NOT IN YET? Asked by an event that would drop it (a
  # release, a press while I carry: PointerupInputEvent / PointerdownInputEvent.waitsBeforeProcessing)
  # before the world processes it. A widget that keeps what arrives on it AS PAINT (a drawing:
  # StretchableCanvasWdgt.keepsArrivalsAsPaint) keeps a dropped widget's picture as pixels for good, and on a SWCanvas
  # page a text's letters come from glyph atlases loaded on first use: a picture taken before they arrive
  # keeps placeholder boxes where the letters should be, and no repaint mends a stamp. So when the drop
  # this event makes would land my payload ON such a widget (_releaseTargetFor, the drop's own question,
  # asked with the dwell's verdicts as they stand and the event's own time and place), the event waits,
  # and every input after it with it, in order, until my payload's own text is in (_wouldBakeColdText);
  # then the drop happens as it would have, once, with the letters.
  landingWouldBakeColdText: (pointerEvent) ->
    return false unless window.FIZZYGUM_USE_SWCANVAS and @isThisPointerFloatDraggingSomething()
    payload = @children[0]
    at = if pointerEvent.worldX? then new Point pointerEvent.worldX, pointerEvent.worldY else @position()
    armed = @dragEmbedArmed or (@dragEmbedCandidate? and @_dwellHasArmedBy pointerEvent.time)
    {target} = @_releaseTargetFor payload, armed, @dragEmbedReluctant?, @dragEmbedDockBand, at
    return false unless target.keepsArrivalsAsPaint?()
    @_wouldBakeColdText payload

  # WOULD THIS PRESS STAMP TEXT THAT IS NOT IN YET? The press's twin of the landing's question above,
  # asked by a press before the world processes it (PointerdownInputEvent.waitsBeforeProcessing). A
  # drawing holding a PENDING STAMP -- a text typed in over it -- commits it at the next press on it with a
  # tool in its reach, off the stamp itself (the stroke that press opens: StretchableCanvasWdgt.aStrokeOpens),
  # and a commit keeps the stamp's picture for good, as a drop does. So a press that would commit one waits, and
  # every input after it with it, until the stamp's own text is in (_wouldBakeColdText): typing a letter
  # and pressing at once stamps the letter, never its placeholder box. Asked only on a SWCanvas page, of a
  # primary press (processPointerDown's own test: neither the right button nor Ctrl) while I carry nothing
  # (a press while I carry drops instead: the landing's question), from the widget at the event's own place
  # (topWdgtUnderPointer: the press has not moved me there yet), by the climb the press itself will take
  # (strokeHostOf): the pending stamp of the surface it would lay a stroke on, wherever on that surface it
  # lands -- on what stands there too -- and none for a press on the stamp itself, which is the stamp's.
  #   The same press waits, too, where the stroke it opens READS its surface -- its tool class says so,
  # readsItsSurface (the fill's and the picker's; a person's own tool that reads sets it too) -- while letters are
  # not in yet, asked of a trial of the read the stroke begins with (MarkWdgt.pressWouldReadColdText): what such a
  # stroke reads it keeps for good (MarkWdgt._reads, a kept fill's region), so it reads the surface with the
  # letters, never their placeholder boxes, a text made in the cycle of the press included.
  pressWouldBakeColdText: (pointerEvent) ->
    return false unless window.FIZZYGUM_USE_SWCANVAS and not @isThisPointerFloatDraggingSomething()
    return false if pointerEvent.button is 2 or pointerEvent.ctrlKey
    at = if pointerEvent.worldX? then new Point pointerEvent.worldX, pointerEvent.worldY else @position()
    host = @strokeHostOf @topWdgtUnderPointer at
    return false  unless host?
    {surface, toolClass} = host
    pending = surface.pendingStamp
    return true  if pending? and @_wouldBakeColdText pending
    toolClass.pressWouldReadColdText surface, surface.screenPointToMyPlane at

  # WOULD A STAMP OF `widget`'S PICTURE, TAKEN NOW, KEEP TEXT THAT IS NOT IN YET? The one trial both of an
  # event's questions above ask (a landing's payload, a press's pending stamp). A widget not shown is not
  # stamped (StretchableCanvasWdgt.pictureToStampOf), so it has nothing to wait for.
  #   "Its own text is in" is asked of a TRIAL picture of the widget, so a widget never painted yet (a
  # whole drag drained in one cycle, a letter typed in the cycle of the press) is asked truthfully: drawing
  # its text asks for any atlas it lacks, and its cold draws -- or its blits of a cached picture of them --
  # are recorded against it (swCanvasAnyDrewColdGlyphs), which the warm-up repaints where it shows
  # (WorldWdgt.noteColdGlyphRegionsWarm). A widget with no text records nothing and never waits. The
  # record is joined with the screenshot gate's readiness (world.anyTextDirty: an atlas in flight, or one
  # landed whose repaint is not applied), so a wait ends when every requested atlas has SETTLED: one that
  # fails to load settles too, and the stamp then keeps what every text of that size shows on this page,
  # since no atlas will ever come.
  #   The trial is a paint, and a paint may throw: its throw is a paint error like any other
  # (WorldWdgt.notePaintError: reported, the widget whose paint threw banned and hidden), and the event
  # looks again next cycle -- a widget now hidden has no picture to wait for, and is not stamped.
  _wouldBakeColdText: (widget) ->
    return false unless widget.visibleBasedOnIsVisibleProperty()
    try
      widget.fullImage noShadow: true
    catch err
      world.notePaintError err
      return true
    world.anyTextDirty() and window.swCanvasAnyDrewColdGlyphs widget.allChildrenBottomToTop()

  # Did the climb that resolved `target` start at the receiver the top widget under the pointer
  # names for its own body (_dropClimbStart) and stop BELOW that widget? Then the release fell on
  # that widget's own body beside the receiver -- a window's gutter beside its page, a letterboxed
  # page's margin beside its content, a viewport's margin beside its plane, a window's own body
  # beside a document -- and `target` is the receiver or a widget between it and the top widget: a
  # destination the release did not lie over. A target at or above the top widget (the receiver
  # refused the payload and the climb went on past it -- past the window, the page, a dock band's
  # host, to the world) is the one a climb from the top widget itself would reach, so it is not.
  _targetReachedThroughAGutter: (target) ->
    top = @topWdgtUnderPointer()
    return false unless top.dropReceiverForPointsOnMyBody?()?
    target isnt top and top.isAncestorOf target

  # === drag-embed dwell-to-arm state machine (docs/specs/drag-embed-interaction-spec.md §6) =======
  # Runs once per pointer dispatch while float-dragging a payload (from _dispatchEventsFollowingMouseMove,
  # which fires per move AND per cycle on the hover re-sync). The ARM DECISION is pure elapsed EVENT-time
  # (never wall-clock — the doubleClickWindowMs template, NOT the autoscroll anomaly). It only mutates
  # declarative state (candidate / linger origin / armed) and declares ephemeral visuals; it does NOT
  # touch drop() — Phase 2 PREVIEWS the interaction, Phase 3 makes the release obey it.

  # THE EDGE BAND under the pointer, if a host offers one there for THIS payload — the dock offer,
  # consulted BEFORE the ordinary drop climb below. Only a FRAME is ever offered a band (a band
  # holds chrome, not loose content), and a host never offers one to something it lives inside.
  # The point is handed to each host in ITS OWN plane, so a host inside a rotated island answers
  # about the band the user is actually pointing at. The climb ends at the DESKTOP, a host too
  # (WorldWdgt.edgeDocks), asked last: a window's own edge under the pointer wins over the
  # screen's, and a frame held at a screen edge is offered that edge whatever lies there.
  _dockBandUnderPointerFor: (payload) ->
    payloadPolicy = payload._dropPolicyProxy()
    return undefined unless payloadPolicy.isFrame?()
    wdgt = @topWdgtUnderPointer()
    while wdgt?
      if wdgt.edgeDocks? and not payloadPolicy.isAncestorOf wdgt
        side = wdgt.edgeDocks().sideOfferedAt wdgt.screenPointToMyPlane @position()
        return {host: wdgt, side: side} if side?
      wdgt = wdgt.parent
    undefined

  # Resolve the candidates on the parent-climb from the climb start (spec §5; _dropClimbStart: the
  # cursor hit, or the receiver the hit names for its own body -- a page's, when the cursor is in its
  # window's gutter or its letterbox margin; a viewport's plane, when the cursor is in the
  # viewport's margin or on the body of a window holding that viewport as its pane): the innermost
  # widget that wantsDropOfChild wins (world is never a candidate); else the innermost view-mode
  # editing-amenity widget is the reluctant cue. Same climb dropTargetFor uses, from the same start,
  # so preview and outcome cannot disagree.
  resolveDragEmbedCandidates: (payload) ->
    # §6 4D-2b: match candidates by the payload's real class (see dropTargetFor) so the dwell preview and the
    # drop outcome agree for a tilted window too.
    payloadPolicy = payload._dropPolicyProxy()
    # the DOCK OFFER wins where it applies: a band is a strip of a host's own body that the host
    # has declared means "place me here", so a frame released over one docks instead of landing in
    # the content underneath. Everything else — every plain payload, and a frame anywhere but a
    # band — resolves by the climb below.
    band = @_dockBandUnderPointerFor payload
    return {candidate: band.host, reluctant: undefined, dockBand: band} if band?
    wdgt = @_dropClimbStart()
    reluctant = undefined
    while wdgt? and wdgt isnt world
      if wdgt.wantsDropOfChild payloadPolicy
        return {candidate: wdgt, reluctant: undefined}
      if !reluctant? and wdgt.providesAmenitiesForEditing and not wdgt.isInEditMode()
        reluctant = wdgt
      wdgt = wdgt.parent
    {candidate: undefined, reluctant: reluctant}

  _reAnchorDragEmbedLinger: (eventTime) ->
    @dragEmbedLingerOriginPoint = @position()
    @dragEmbedLingerOriginEventTime = eventTime
    @dragEmbedLingerOriginWallTime = world.inputClockNow()

  # Has the dwell lingered long enough to ARM by `eventTime` (elapsed EVENT time since the linger's origin)?
  # The state machine's one arm test, and the one a queued release is judged by before it is processed
  # (landingWouldBakeColdText).
  _dwellHasArmedBy: (eventTime) ->
    eventTime? and @dragEmbedLingerOriginEventTime? and
      (eventTime - @dragEmbedLingerOriginEventTime >= WorldWdgt.preferencesAndSettings.dwellToArmMs)

  _updateDragEmbedStateMachine: ->
    payload = @children[0]
    return unless payload?
    {candidate, reluctant, dockBand} = @resolveDragEmbedCandidates payload
    eventTime = WorldWdgt.timeOfEventBeingProcessed

    # candidate change => reset the linger + disarm (spec §5: per-candidate dwell, full reset).
    # Moving between two BANDS of the same host is a candidate change too — they are different
    # offers, so each earns its own dwell.
    if candidate isnt @dragEmbedCandidate or dockBand?.side isnt @dragEmbedDockBand?.side
      @dragEmbedCandidate = candidate
      @_reAnchorDragEmbedLinger eventTime
      @dragEmbedArmed = false
    @dragEmbedDockBand = dockBand
    @dragEmbedReluctant = if candidate? then undefined else reluctant

    if candidate? and payload._dropPolicyProxy().requiresDeliberateEmbedding()   # §6 4D-2b: a tilted WINDOW still needs the dwell
      unless @dragEmbedArmed
        # a >radius pointer move RE-ANCHORS the origin — a slow transit never arms (spec §6). After
        # arming this guard is skipped, so the user may move to aim within the SAME candidate.
        if @dragEmbedLingerOriginPoint? and
         (@dragEmbedLingerOriginPoint.distanceTo(@position()) > WorldWdgt.preferencesAndSettings.grabDragThreshold)
          @_reAnchorDragEmbedLinger eventTime
        # ARM = elapsed EVENT-time >= dwellToArmMs, evaluated at THIS event (incl. the release)
        @dragEmbedArmed = true  if @_dwellHasArmedBy eventTime
    else
      @dragEmbedArmed = false          # plain payloads have no armed state; free/reluctant never arm

    @_declareDragEmbedEphemerals payload

  # Turn the state into declarative ephemeral requests (the reconcilers turn these into pixels
  # pre-paint). Candidate/reluctant OUTLINE rides the Phase-1 highlight style channel; the ring / label /
  # lock badge ride WorldWdgt.addDragAffordanceWidgets. Non-interactable visuals only — the §8 pill is Phase 4.
  _declareDragEmbedEphemerals: (payload) ->
    isFrame = payload._dropPolicyProxy().requiresDeliberateEmbedding()   # §6 4D-2b: window affordances for a tilted window too

    # 0. the DOCK BAND, previewed as the dock would MAKE it: over a band the offer is a slot of the
    # host, not the host, so the host's own ring stands down and the box of the band this payload
    # would be there takes its place -- its place and its size once docked, the host's answer
    # (EdgeDocks.boxIfDocked, asked of the payload's real frame as the offer was), never the strip
    # the offer is made from. Declared in the host's plane, where the painter of the host's highlights
    # washes it, a place nothing stands in yet (Highlight.landingAreaStyle, WorldWdgt._deriveHighlightRecords).
    if @dragEmbedDockBand?
      world.dragEmbedDockBandDeclared =
        host: @dragEmbedDockBand.host
        box: @dragEmbedDockBand.host.edgeDocks().boxIfDocked payload._dropPolicyProxy(), @dragEmbedDockBand.side
    else
      world.dragEmbedDockBandDeclared = undefined

    # 1. candidate (accent) or reluctant (neutral) ring via the highlight style channel: each a thing
    outlineTarget = if @dragEmbedDockBand? then undefined else (@dragEmbedCandidate ? @dragEmbedReluctant)
    if outlineTarget isnt @_dragEmbedOutlinedWdgt
      world.widgetsToBeHighlighted.delete @_dragEmbedOutlinedWdgt if @_dragEmbedOutlinedWdgt?
      @_dragEmbedOutlinedWdgt = outlineTarget
    if outlineTarget?
      style = if @dragEmbedCandidate? then Highlight.candidateOutlineStyle() else Highlight.reluctantOutlineStyle()
      world.widgetsToBeHighlighted.set outlineTarget, style

    # Affordance anchor: WHAT I CARRY. The payload hangs from / around the cursor, and the hand paints OVER
    # the world's ephemeral overlays, so a cursor-anchored ring/label would be hidden behind it: the ring and
    # the label each declare the payload's box, and stand by it where the world says they show
    # (WorldWdgt.dragAffordancePlaceBy: just below it, and on the screen), following the drag.
    carriedBox = payload.bounds

    # 2. charging ring — window payload, over a candidate, not yet armed
    if isFrame and @dragEmbedCandidate? and not @dragEmbedArmed
      world.dragEmbedChargeRingDeclared =
        carriedBox: carriedBox
        lingerOriginEventTime: @dragEmbedLingerOriginEventTime
        lingerOriginWallTime: @dragEmbedLingerOriginWallTime
    else
      world.dragEmbedChargeRingDeclared = undefined

    # 3. armed label — window payload, armed
    if isFrame and @dragEmbedArmed and @dragEmbedCandidate?
      candidateTitle = @_dragEmbedCandidateTitle()   # hoisted out of the string so the ref is visible
      bandSide = @dragEmbedDockBand?.side            # ditto
      world.dragEmbedLabelDeclared =
        carriedBox: carriedBox
        text: if bandSide? then "Drop to dock at the #{bandSide} of '#{candidateTitle}'" else "Drop to insert into '#{candidateTitle}'"
    else
      world.dragEmbedLabelDeclared = undefined

    # 4. lock badge — reluctant (view-mode) target, no candidate
    if @dragEmbedReluctant?
      world.dragEmbedLockBadgeDeclared = target: @dragEmbedReluctant
    else
      world.dragEmbedLockBadgeDeclared = undefined

  _dragEmbedCandidateTitle: ->
    name = @dragEmbedCandidate?.colloquialName?() ? "here"
    if name.length > 24 then name.substr(0, 23) + "…" else name

  # Clear ALL drag-embed state + undeclare every ephemeral (on release, or if a drag ends without a
  # drop). The reconcilers destroy the overlays on the next pre-paint pass.
  _endDragEmbedInteraction: ->
    world.widgetsToBeHighlighted.delete @_dragEmbedOutlinedWdgt if @_dragEmbedOutlinedWdgt?
    @_dragEmbedOutlinedWdgt = undefined
    world.dragEmbedChargeRingDeclared = undefined
    world.dragEmbedLabelDeclared = undefined
    world.dragEmbedLockBadgeDeclared = undefined
    world.dragEmbedDockBandDeclared = undefined
    @dragEmbedDockBand = undefined
    @dragEmbedCandidate = undefined
    @dragEmbedReluctant = undefined
    @dragEmbedLingerOriginPoint = undefined
    @dragEmbedLingerOriginEventTime = undefined
    @dragEmbedLingerOriginWallTime = undefined
    @dragEmbedArmed = false

  grab: (aWdgt, displacementDueToGrabDragThreshold,  switcherooHappened, origin) ->
    return undefined  if aWdgt == world
    oldParent = aWdgt.parent
    if !@isThisPointerFloatDraggingSomething()

      world.stopEditing()

      # WHERE THE PICK-UP STARTED, for the drop's sticky re-embed, which compares its target with
      # @grabOrigin.origin, the PRE-GRAB parent. Read before the
      # release below takes the widget out of its host's layout. A widget made to be carried away
      # stands nowhere yet (a template's fresh copy is a detached root), so its caller states where the
      # pick-up starts (`origin`: the template's situation, determineGrabs).
      @grabOrigin = origin ? aWdgt.situation()
      # WHAT I LIFT IS A NEW WIDGET when, seen through any island it rides, it stood in nothing: a tool cell's copy, a
      # template's copy, a creator's product, a widget a menu made. Its own parent would not tell: a part picked out of
      # a turned holder comes to me in a fresh island that stands nowhere either (Widget._pickOutRotatedFigureNoSettle).
      @carryingANewWidget = not aWdgt._dropPolicyProxy().parent?
      # where it stood is kept only if a person's lift of this very widget read it (noteAboutToLift)
      @liftedFrom = undefined  unless @liftedFrom?.widget is aWdgt._dropPolicyProxy()
      # I OWN the settle around this callback: _beforeBeingGrabbed releases the widget from its
      # host's layout (it unlocks from panels and drops its layout spec), which marks the widget
      # AND the holder chain it is leaving. A notification callback declares no settle of its own
      # (layering rule [J]), so without this the marks are an undeclared end-of-cycle push — the
      # dispatcher is the one that knows the gesture is one discrete mutation.
      @_settleLayoutsAfter => aWdgt._beforeBeingGrabbed?()

      # WHERE THE WIDGET RIDES THE HAND, decided only once the release above has settled. The release
      # re-lays the host the widget is leaving, and that pass can place the widget itself again (a
      # document flows it back to its slot in the flow), so a placement decided before it is undone by
      # it: the widget would ride the hand as far from the press point as the threshold travel.
      if switcherooHappened
        # in this case the widget being grabbed is created on the fly (a creator's product, a tool cell's
        # copy among them), at its own size: nothing the person saw stood where it now appears, so there
        # is no visual reference to keep. Centre it under the pointer, and fit it within the desktop
        # (useful when it is made near the screen's edges)
        aWdgt.moveTo @position().subtract aWdgt.extent().floorDivideBy 2
        aWdgt._moveWithin world # raw flush+clamp here; a deferred moveWithin now exists, but switching this real-time grab to it is a Path-A determinism call
      else if displacementDueToGrabDragThreshold?
        # keep visual consistency: move the widget by the travel the threshold let pass before the lift
        # (checkDraggingThreshold), so the hand carries it by the point the press went down on. Don't
        # fit within the world -- a widget picked up partially off-screen should stay there, not jump
        # into view.
        aWdgt._applyMoveTo aWdgt.position().add displacementDueToGrabDragThreshold

      # double-settle-sanctioned: the grab gesture hand-rolls FOUR deliberate sequential flushes —
      # the release above, then @add self-settling the re-home into the hand, then the grabbed
      # widget's own reaction below, then the trailing @_settleLayoutsAfter flushing the old parent's
      # _reactToChildGrabbed re-fit once (the drop's symmetric twin — see the comment there).
      @add aWdgt
      # I OWN this callback's settle too, for the same reason as the release above: a TRANSIENT frame
      # becomes furniture at the grab (program ruling C8), which re-derives its skin and marks its
      # title strip. A notification callback declares no settle of its own (layering rule [J]), so
      # the dispatcher declares it — the mark is part of this one discrete mutation, not an
      # undeclared end-of-cycle push.
      @_settleLayoutsAfter => aWdgt._reactToBeingGrabbed? oldParent
      # The shadow must be added after @add -- it needs the widget's painted image, which @add may
      # produce for the first time. This grab shadow uses its own "floaty" look (the theme's drag
      # lift offset/alpha), distinct from the one desktop shadow every widget casts at rest.

      aWdgt.addShadow WorldWdgt.theme.dragLiftShadowOffset, WorldWdgt.theme.dragLiftShadowAlpha
      
      @_fullChanged()
      # Notify the old parent so it can re-fit itself (e.g. a ViewportWdgt re-snugs its contents +
      # scrollbars when you take a widget out of it). A grab is one discrete re-parent gesture, so settle it
      # HERE -- consistent on return, not on the next doOneCycle. This is the SYMMETRIC twin of the drop
      # (see ActivePointerWdgt.drop): @add above already self-settled the re-home (its _addNoSettle captured
      # the OLD container's _reactToChildRemoved re-fit inside add's settle), and this SINGLE settle flushes the
      # _reactToChildGrabbed re-fit once. Every _reactToChildGrabbed override re-fits through NON-settling paths -- Panel
      # Wdgt / ViewportWdgt via _reFitContainer (a raw invalidate, no public setter), FridgeWdgt via
      # compileTiles -> FizzytilesCodeWdgt.showCompiledCode -> _setTextNoSettle (core) -- so nothing re-enters
      # the flush guard mid-pass; the single tier flushes ONCE and THROWS if a future override sneaks in a
      # public setter (the wanted cores-call-cores discipline).
      @_settleLayoutsAfter => oldParent?._reactToChildGrabbed? aWdgt
      # THE STROKE BECOMES A LIFT: what the press landed on is being carried, not pressed, so its
      # whole audience is cancelled here, and the drop that ends the stroke owes it nothing (the press
      # lifecycle, above). A float-drag started by a click (a menu's "pick up") finds the audience
      # already ended by its release.
      @_cancelPressOf -> true

  isThisPointerDraggingSomething: ->
    @isThisPointerFloatDraggingSomething() or @isThisPointerNonFloatDraggingSomething()

  isThisPointerFloatDraggingSomething: ->
    if @children.length > 0 then true else false

  isThisPointerNonFloatDraggingSomething: ->
    return @nonFloatDraggedWdgt?

  # WHERE A RELEASE LANDS what I carry, given the release's dwell verdicts -- whether it armed, whether it
  # was over a view-mode destination only, the dock band it was over -- and where it happens: the
  # destination and, for a dock, the side. drop() asks it with the verdicts it has just re-evaluated at the
  # release; landingWouldBakeColdText asks it of a release still queued, so the question a held release is
  # judged by is the drop's own. Reads nothing it changes.
  _releaseTargetFor: (wdgtToDrop, armed, overReluctantOnly, releasedOverBand, screenPoint = @position()) ->
    # §6 4D-2b: the window-vs-plain drop decision keys off the payload's real class -- a tilted window rides
    # the hand as a sugar TransformFrameWdgt, so look THROUGH it (dropPolicy) for requiresDeliberateEmbedding /
    # wantsToBeDropped. Geometry + add still use wdgtToDrop (the figure); the @grabOrigin.origin sticky check
    # below compares the figure's pre-grab parent, which composes for a sole-content window figure (§7.5 brief).
    dropPolicy = wdgtToDrop._dropPolicyProxy()
    if overReluctantOnly
      # LOCKED_CUE (spec §7): the destination is in view mode — it never accepts a mid-drag drop, so the
      # payload lands on the WORLD at the release point (a plain move-over, NO offset). Applies to BOTH
      # window and plain payloads.
      return {target: world}
    if dropPolicy.requiresDeliberateEmbedding()
      # WINDOW payload over an eager/willing candidate (or nothing): the internal/external gate is GONE
      # — the dwell alone decides (spec §7). Armed → embed at the resolved candidate (the SAME climb
      # the preview used, so preview and outcome cannot disagree); not armed → plain move-over, lands
      # on the world at the release point (this IS the common gesture — no bounce, no scold).
      if armed and releasedOverBand?
        # DOCK: the armed release was over an edge band, so the frame takes that slot. The side
        # is the DROP's, never the payload's own default — you docked it there.
        return {target: releasedOverBand.host, dockSide: releasedOverBand.side}
      return {target: (@dropTargetFor wdgtToDrop, screenPoint)}  if armed
      # STICKY RE-EMBED (spec §7, Phase 3.5): an unarmed window normally lands on the world, but
      # merely REPOSITIONING a window within its OWN container must not require a dwell. If the
      # release resolves (the SAME climb dropTargetFor uses) to the very container the window was
      # grabbed from, keep it nested there — no dwell, no offset. Embedding into a DIFFERENT
      # container still needs arming; a release over the world / a non-container still lands on the
      # world. @grabOrigin.origin is the PRE-GRAB parent (situation() recorded it at grab time,
      # before @add reparented the payload to the hand — so it is NOT wdgtToDrop.parent, which is
      # the hand while float-dragging).
      stickyTarget = @dropTargetFor wdgtToDrop, screenPoint
      return {target: (if stickyTarget isnt world and stickyTarget is @grabOrigin?.origin then stickyTarget else world)}
    # Plain payload, not over a view-mode-only target: unchanged accept behavior. Base
    # wantsToBeDropped is true (instant embed over an eager/willing target via the climb);
    # BinOpenerWdgt keeps its override that forces itself onto the world. (dropPolicy = the payload's
    # real class through any sugar wrapper, §6 4D-2b.)
    return {target: world}  unless dropPolicy.wantsToBeDropped()
    {target: (@dropTargetFor wdgtToDrop, screenPoint)}


  # `forcedTarget`, when given, IS the destination and the release's own verdict is not consulted
  # at all — not the dwell, not the dock band, not the sticky re-embed. Its one caller is
  # processPointerCancel: a confiscated stroke states no intent, so the payload lands on the world
  # where it visibly is. An ordinary release passes nothing and the dwell state machine decides.
  drop: (forcedTarget) ->
    if @isThisPointerFloatDraggingSomething()

      wdgtToDrop = @children[0]

      # The NEW widget this drop puts down, if what I carry is one (grab), named now: the plane it lands in may wrap it
      # in an island, and the surface is told of the widget, never of an island.
      newWidget = wdgtToDrop._dropPolicyProxy()  if @carryingANewWidget
      @carryingANewWidget = false
      # where what I carry stood when a person lifted it, read and let go of now (liftedFrom)
      stood = @liftedFrom
      @liftedFrom = undefined

      dockSide = undefined

      if forcedTarget?
        target = forcedTarget
      else
        # THE RULE FLIP (spec §6/§7). The release is itself an evaluation point for the dwell (§6: the
        # arm decision is evaluated at EVERY event over the candidate, INCLUDING the release), so re-run
        # the state machine once more here: a frozen hold that has already reached DWELL_ARM_MS of elapsed
        # event-time then ARMS exactly on release, with no final micro-move needed — the S2-validated
        # still-hold case. Capture the verdict, THEN tear the affordances down (teardown clears the state
        # we just read).
        @_updateDragEmbedStateMachine()
        wasArmed = @dragEmbedArmed
        overReluctantOnly = @dragEmbedReluctant?
        # the band the release resolved to, captured beside the arm verdict for the same reason: the
        # teardown below clears the state both are read from
        releasedOverBand = @dragEmbedDockBand
        @_endDragEmbedInteraction()

        {target, dockSide} = @_releaseTargetFor wdgtToDrop, wasArmed, overReluctantOnly, releasedOverBand

      # read while the tree under the pointer is still the one the release resolved against: the
      # steps below re-parent (_beforeChildDropped, the add). A forced target is taken as it is.
      releasedInAGutter = !forcedTarget? and @_targetReachedThroughAGutter target

      # The grab's origin has answered the one question it was kept for (the sticky re-embed, _releaseTargetFor).
      # Kept past here it would hold the window the grab came from until the next grab — a widget
      # the user may destroy meanwhile. Cleared before the steps below, any of which may begin a grab
      # of its own.
      @grabOrigin = undefined

      @_fullChanged()

      # Affine transforms 4D-2b (§6): a dropped SUGAR FIGURE is re-spec'd RELATIVE to the destination plane, so
      # a rotated/scaled figure dropped INTO a rotated container composites to its original absolute look
      # instead of double-applying the plane transform on top of its own spec; a bare payload dropped into a
      # turned plane is wrapped so it keeps its upright look. Off any sugar figure, or into an identity plane
      # (target == world, or a plain container), it returns wdgtToDrop unchanged ⇒ byte-identical dormant.
      # DECLARED deferred settle (claimsSpace arc S2): the re-spec's _set*NoSettle cores fire the
      # island's claim reflow (_invalidateLayout) now that sugar figures default to 'footprint' --
      # an off-settle push whose settle the target's add carries (_takeInAsDropped). A declaration, not a
      # settle, because the payload is re-homed out of ME, and I answer no removal (Widget._deferredSettleDeclare;
      # a program's embed re-expresses inside a settle, its payload still standing in a holder that may).
      # A DOCK keeps no look from the hand: its band stands in the host's plane, laid out along the
      # host's edge, so the frame sheds the figure it rides in and the dock takes the frame itself
      # (Widget._shedFigureForDockNoSettle). Every other drop keeps the look the payload had on the hand.
      wdgtToDrop = wdgtToDrop._deferredSettleDeclare =>
        if dockSide? then wdgtToDrop._shedFigureForDockNoSettle() else wdgtToDrop._reExpressFigureForPlaneOfNoSettle target

      # Into the target by the way a program's embed puts a widget in too (Widget._takeInAsDropped: the target's
      # pre-hook, the placement, the add and the unwrap, each settling as the add and the unwrap settle). It is placed where it shows on me -- the call states no
      # place, so a payload over a mapped plane keeps its on-screen centre -- and, released in a gutter beside the
      # target, kept inside its visible box. positionInPlane is the POINTER's place in the target's plane, which
      # the stack and menu panels pick an insert slot by (Affine transforms §7.13: always mapped, the identity
      # off any mapped plane). dockSide (undefined on every ordinary drop) routes the add into the target's
      # EDGE SLOT instead of its content slot.
      wdgtToDrop = target._takeInAsDropped wdgtToDrop,
        positionInPlane: target.screenPointToMyPlane @position()
        dockSide: dockSide
        keptInside: releasedInAGutter

      # when you click the buttons, sometimes you end up
      # clicking between the buttons, and so the "proper"
      # widget "loses focus" so to speak. So avoiding that here.
      # (By ANCESTRY, §5.D: a drop into an excluded subtree must not steal
      # focus either -- same rule as the click site.) A person's drop alone moves the focus: a program's
      # embed leaves it where it was.
      @_focusAsAClickOnNoSettle wdgtToDrop

      @children = []
      @_applyExtent new Point

      # Notify the recipient (it may initialise the dropped widget's layout spec) and then the dropped
      # widget (it may tweak its OWN spec -- e.g. _constrainToRatio when dropped into a ratio container).
      # Both run AFTER the add's self-settle ON PURPOSE -- _reactToBeingDropped reads the dropped widget's SETTLED
      # geometry (_rememberFractionalSituationInHoldingPanel, _constrainToRatio's @width()/@height()), so we
      # must NOT absorb the add's settle. A drop is one discrete re-parent gesture, so settle them HERE:
      # consistent on return, not on the next doOneCycle. SINGLE settle (_settleLayoutsAfter): every
      # _reactToChildDropped / _reactToBeingDropped override re-homes / rebuilds / re-fits through the NON-settling cores
      # (FrameWdgt._buildAndConnectChildrenNoSettle, _fullDestroyNoSettle, _addNoSettle / _addInPseudoRandom
      # PositionNoSettle, _createReferenceAndCloseNoSettle, and immediate
      # mutators), so nothing re-enters the flush guard mid-pass; the single tier flushes ONCE at the end and
      # THROWS if a future override sneaks in a public setter (the wanted cores-call-cores discipline).
      # A program's nest (Widget.embed) ends with the same settle.
      #   Last in that settle, THE LIFT IS OVER for the surface a person lifted the widget off, which hears it
      # wherever the widget came to stand, the reactions having decided where that is: what it kept for the widget's
      # return it lets go of now (a page the proportions it kept for its last widget, StretchablePanelWdgt).
      @_settleLayoutsAfter =>
        target._reactToChildDropped? wdgtToDrop
        wdgtToDrop._reactToBeingDropped? target
        stood?.surface._reactToChildLiftEnded? stood.widget

      # A NEW WIDGET WAS MADE ON THE SURFACE IT NOW STANDS ON, which hears of it so that its undo can take it back
      # (PanelWdgt.noteWidgetMadeOnMe says which surfaces keep it; any other holder answers nothing). Asked once the
      # reactions above are over, since they decide where it stands: a drawing stamps what is dropped on it and hands it
      # on to the desktop, whose step it then is; one a reaction destroyed is no step at all.
      if newWidget? and not newWidget.destroyed
        newWidget._parentThroughIslands()?.noteWidgetMadeOnMe? newWidget

      # A WIDGET THAT STOOD ON A SURFACE WHEN A PERSON LIFTED IT has been put down: on that surface again, on another,
      # or in the bin. Where it came to stand says which step the lift and the drop were, and whose, and each surface
      # that keeps it hears of it so that its undo can take it back (PanelWdgt.noteGestureEnded). Asked once the
      # reactions above are over, as the made tell is, since they decide where it stands: one that died is no step.
      PanelWdgt.noteGestureEnded stood
      return


  # ActivePointerWdgt event dispatching:
  #
  #    the entry points — processPointerDown, processPointerMove, processPointerUp,
  #    processPointerCancel and processWheel — each take ONE immutable input event and turn it
  #    into the widget-facing dispatches below:
  #
  #   pressBegan          (climbs while each receiver passes it on — the press's audience, above)
  #   pressEnded          (to that audience, at the release)
  #   pressCancelled      (to that audience, when the stroke scrolls, lifts or is aborted)
  #   activated
  #   contextMenuRequested
  #   doubleActivated
  #   tripleActivated
  #   hoverEntered
  #   hoverExited
  #   hoverMoved
  #   pressMoved
  #   scrolledBy
  #
  # Note that some handlers don't want the event but the
  # interesting parameters of the event. This is because
  # the testing harness only stores the interesting parameters
  # rather than a multifaceted and sometimes browser-specific
  # event object.

  destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem: (actionedWdgt) ->
    if world.temporaryHandlesAndLayoutAdjusters.size > 0
      unless world.temporaryHandlesAndLayoutAdjusters.has actionedWdgt
        world.temporaryHandlesAndLayoutAdjusters.forEach (eachTemporaryHandlesAndLayoutAdjusters) =>
          eachTemporaryHandlesAndLayoutAdjusters.fullDestroy()
        world.temporaryHandlesAndLayoutAdjusters.clear()

  stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere: (actionedWdgt) ->
    # a selection a drag left standing in a text with no caret ends the way an edit does, by acting elsewhere
    @_endStandingSelectionUnlessPressedOn actionedWdgt
    if world.caret?

      # editor CHROME keeps the caret alive (§5.D D2a): interacting with the
      # editing apparatus (a text button, any menu's row -- the edited text's own
      # "Run selection" READS the current selection --, a toolbar, the Console's
      # run-selection) is not leaving the edit. ONE ancestry-walked capability
      # covers them all, including a click that lands on a button's LABEL/icon
      # face (the former self + hand-rolled parent-of check the field needed).
      if @_excludedFromEditorFocusTrackingByAncestry actionedWdgt
        return

      # There is a caret on the screen: depending on what the user clicked, we may need to close the
      # ongoing edit (delete the caret, un-select). Don't interrupt editing if the click is inside the
      # most-recently-created pop-up that is no menu (a menu is chrome, above): a prompt.
      if actionedWdgt isnt world.caret.target
        # user clicked on something other than what the
        # caret is attached to: ending an edit by acting elsewhere ACCEPTS it (caret.accept =
        # stopEditing + an "accept" escalation from the target). For an ordinary text field
        # this is byte-identical to the old bare stopEditing (its text is already live and
        # nothing on its chain acts on an accept no key ended: a prompt presses its OK for a
        # key only, PromptWdgt.accept); for an editor whose accept COMMITS — the
        # spreadsheet cell editor — this is what makes click-away-commits reach outside the
        # sheet too.
        mostRecentlyCreatedPopUp = world.mostRecentlyCreatedPopUp()
        if mostRecentlyCreatedPopUp?
          unless mostRecentlyCreatedPopUp.isAncestorOf actionedWdgt
            # only dismiss editing if the actionedWdgt the user
            # clicked on is not part of a menu.
            world.caret.accept()
        # there is no menu at all, in which case
        # we know there was an editing operation going
        # on that we need to stop
        else
          world.caret.accept()


  # Affine transforms (§4.6, Phase 4A): the pointer position expressed in the RECEIVER
  # widget's own plane, for handlers that consume it as in-widget geometry (caret slot via
  # StringWdgt.slotAt, position-dependent clicks). `screenPointToMyPlane` walks w's parent
  # chain and inverse-maps through each non-identity island; for ANY widget not inside a
  # non-identity island (⇒ always, when the feature is dormant) it returns @position()
  # UNCHANGED (same object), so click dispatch is byte-identical. Only the position PASSED to
  # a handler is mapped — the double/triple-click proximity recognition and @mouseDownPosition
  # stay in SCREEN space (they compare successive @position()s and must share one plane). NB
  # a handler that RE-EMITS the received position as SCREEN coords (open-a-menu-at-point) would
  # misplace for island-inner content; none do in the current suite (menus open at the hand) —
  # audit as such a case arises. The RECEIVER side of this convention is ENFORCED by the
  # build-time raw-pointer gate (buildSystem/check-raw-pointer-reads.js, 2026-07-17): a handler
  # body must consume this mapped argument — or map its own per-frame samples at the read site
  # — never the raw world.hand.position() (the tilted-selection bug class: correct aligned,
  # wrong-cell tilted).
  _pointerPositionInPlaneOf: (w) ->
    w.screenPointToMyPlane @position()

  # === press-and-hold recognizer (the touch grammar, ruling I2) ==================================
  # The dwell machine's sibling, built to the same law: the decision is ELAPSED EVENT-TIME from the
  # press origin while the pointer stays within grabDragThreshold of it — one notion of
  # "stationary", and never a wall-clock timer (Fizzygum-tests/DETERMINISM.md). It answers ONE
  # question for the whole grammar — do this stroke's drags mean what a mouse's would? — and, on a
  # finger that holds still, fires the right-click's own consequence: the pressed widget's context
  # menu, at the press point.
  #   A 'mouse' or 'pen' stroke arms at the press and consults no clock at all: all the recognizer
  # keeps for it is whether it travelled, which the scroll decision reads (_strokeScrolls).

  # Start the recognizer for a press on `pressedWdgt` (the widget the press hit).
  _beginPressAndHoldRecognition: (e, pressedWdgt) ->
    @_forgetPressAndHoldRecognition()
    @pressOriginPoint = @position()
    @pressOriginEventTime = WorldWdgt.timeOfEventBeingProcessed
    @_pressArmedForMouseSemantics = (e.pointerType isnt 'touch') or @_touchPressArmsAtOnce pressedWdgt

  # Does a TOUCH press here mean mouse semantics right away, with no hold? Two ways, both DERIVED
  # from what surfaces already declare rather than from a per-class "needs hold" flag:
  #  - a CHROME surface owns the press (ownsDragsStartingOnMe) — a window's title strip, a
  #    resize/move/rotate handle, a slider or a fattened scroll indicator, a stack's size adjuster,
  #    a palette: a drag there is that surface's own gesture and nothing competes for the finger;
  #  - or nothing here would take a plain drag for a SCROLL (claimsPlainDragsForScrolling) — the
  #    open desktop, a pane with nothing to scroll: a hold is demanded ONLY where a plain drag
  #    already means scroll (ruling I2).
  # Asked by ANCESTRY, like the editor-focus policy below: the top widget at a press on composed
  # chrome is a LEAF of it (a bar's close button, a slider's thumb), and the viewport that would
  # take the drag is an ancestor of whatever the press hit. Chrome answers first on the way up, so
  # a slider inside a scrolling pane still value-drags at once.
  _touchPressArmsAtOnce: (pressedWdgt) ->
    aScrollSurfaceWouldClaimIt = false
    ancestorOrHit = pressedWdgt
    while ancestorOrHit?
      return true if ancestorOrHit.ownsDragsStartingOnMe?()
      aScrollSurfaceWouldClaimIt ||= (ancestorOrHit.claimsPlainDragsForScrolling?() is true)
      ancestorOrHit = ancestorOrHit.parent
    not aScrollSurfaceWouldClaimIt

  # The time the hold decides against. At a drained event it is that EVENT's own time, and that is the
  # whole decision there: an event processed late (behind a release the world held: WorldWdgt._playQueuedEvents,
  # InputEvent.waitsBeforeProcessing) still says when the finger did what it did, so a tap replayed a second
  # late is still a tap. Under the harness it is the whole decision everywhere: while a test plays the
  # between-events consultation below is suppressed — the viewport momentum glide's own idiom — so a
  # replayed stroke is purely event-determined and its screenshots reproduce. Off the harness the per-cycle
  # re-entry (`atDrainedEvent` false) also consults the clock the queue drains by (world.inputClockNow:
  # the cycle clock, or a playing macro's own, the one "now" an event time may be compared with), so a
  # real finger holding PERFECTLY still, emitting no events at all, still gets its menu on time -- but
  # never past input already received and still queued: that is news from the finger (its release,
  # waiting behind a held drop), which the clock may not overrule.
  _holdDecisionTime: (atDrainedEvent) ->
    eventTime = WorldWdgt.timeOfEventBeingProcessed
    betweenEventsCheckSuppressed = atDrainedEvent or aTestIsPlaying()
    return eventTime if betweenEventsCheckSuppressed
    cycleTime = world.inputClockNow()
    return eventTime unless cycleTime? and eventTime?
    queued = world.inputEventsQueue[0]
    cycleTime = Math.min cycleTime, queued.time  if queued?
    Math.max eventTime, cycleTime

  # Advance the recognizer. Runs at every drained pointer event of a live press AND at the per-cycle
  # re-entry (the hover re-sync), exactly as the dwell machine does — a moving finger and a
  # motionless one both reach it. The travel fact is the same comparison on every pointer, read
  # where the pointer stands; the pointer only moves at a drained event, so the per-cycle re-entry
  # re-reads the position the last event left and the fact stays a function of the event stream.
  # `atDrainedEvent` names the seat, as _dispatchEventsFollowingMouseMove's does: it decides which time
  # the hold is measured against (_holdDecisionTime).
  _advancePressAndHoldRecognition: (atDrainedEvent = true) ->
    return unless @mouseButton? and @pressOriginPoint?
    pressTravelled = @pressOriginPoint.distanceTo(@position()) > WorldWdgt.preferencesAndSettings.grabDragThreshold

    # A MOUSE OR A PEN keeps the travel fact and nothing else: there is no hold to time for them, and
    # their drags already mean what a mouse's do.
    if @pointerType isnt 'touch'
      @_notePressTravelledPastDragThreshold()  if pressTravelled
      return

    return unless @pressOriginEventTime?

    if pressTravelled
      # THE TRAVELLING PRESS. Unlike the dwell, a move past the radius does NOT re-anchor: a finger
      # that has begun sliding must not arm mid-flick, so the stroke is a plain drag for the rest of
      # its life. And if the hold already opened a menu, this move IS the lift: the menu goes and
      # the drag proceeds with the mouse semantics the hold armed.
      @_notePressTravelledPastDragThreshold()
      if @_pressHoldMenu?
        holdMenu = @_pressHoldMenu
        @_pressHoldMenu = undefined
        if @mouseDownWdgt?
          # public-call-sanctioned: cleanupMenuWdgts IS my own dismissal sweep — the press path calls
          # it the same way. The hold's menu is FRESH, so the sweep is asked to take it by name, and
          # no other fresh pop-up: a pop-up the drag's own lift raises (determineGrabs) is fresh too --
          # the message a refused copy shows -- and the person must still read it. A move puts the
          # menu away before its lift (processPointerMove), a release before its hit test.
          @cleanupMenuWdgts @mouseDownWdgt, alsoKillTheseFreshMenus: [holdMenu]
      return

    return if @_pressHoldFired or @_pressTravelledPastDragThreshold
    # A press that has become a REAL drag belongs to what it is dragging — the dwell machine owns a
    # float-drag, a value control owns its own — so a hold never fires on top of one. The non-float
    # side asks whether the booked widget actually TAKES drag steps, and that precision is
    # load-bearing: a press on bare desktop books the WORLD as the non-float target and nothing
    # whatever follows from it (the world has no nonFloatDragging to receive), so reading that as a
    # drag would silence exactly the hold that opens the desktop's own menu.
    return if @isThisPointerFloatDraggingSomething()
    # ...but a BOOKED non-float target that has not MOVED is not being dragged either. A press books
    # its non-float target at the down, before a single step has been taken, so a finger resting on a
    # slider, a palette or a scrollbar would find its hold silenced by a drag that never happened —
    # and those are exactly the widgets whose own menu the hold exists to open. The booking suppresses
    # the hold only once the press has left the point it started from; a float-drag in progress
    # suppresses it unconditionally, because that one IS already carrying something.
    return if @nonFloatDraggedWdgt?.nonFloatDragging? and not @pressOriginPoint.equals @position()

    decisionTime = @_holdDecisionTime atDrainedEvent
    return unless decisionTime?
    return if (decisionTime - @pressOriginEventTime) < WorldWdgt.preferencesAndSettings.pressAndHoldMs

    @_pressHoldFired = true
    # from the hold on, this stroke's drags mean what a mouse's would
    @_pressArmedForMouseSemantics = true
    if @mouseDownWdgt?
      # public-call-sanctioned: the hold is an alternate TRIGGER for the context gesture's own verb,
      # not a parallel path — it dispatches contextMenuRequested on the pressed widget, the very verb
      # a secondary press's release dispatches, climbing to its implementor the same way. So the
      # titled menu, the dev-mode disambiguation, the world's own menu AND any override a widget
      # declares are inherited whole: the two triggers meet AT the widget, not one level below it.
      #   ...and the hold SELECTS as the right-click release does, so a finger sees which widget the
      # menu acts on: the pressed widget becomes the editor focus, then its menu opens — the release's
      # order. The same LEAF the release focuses (the widget the press hit, not the implementor the
      # climb below reaches) under the same ancestry opt-out (a leaf of chrome selects nothing),
      # through the one write, which settles nothing and so is safe at either seat the recognizer
      # runs from: a drained event, or the per-cycle hover re-sync after the geometry flush (the
      # selection's look is pulled later in that same cycle). A plain finger drag never gets here: it
      # leaves the hold radius first, and it scrolls.
      @_focusAsAClickOnNoSettle @mouseDownWdgt
      w = @mouseDownWdgt
      until w.contextMenuRequested
        w = w.parent
        if not w?
          break
      if w?
        freshBefore = world.freshlyCreatedPopUps.size
        w.contextMenuRequested @_pointerPositionInPlaneOf(w)
        # the pop-up the request opened is the hold's own, the one a move that lifts puts away: the newest
        # fresh one, when the request added one (a Set keeps the order its members came in)
        @_pressHoldMenu = Array.from(world.freshlyCreatedPopUps).pop()  if world.freshlyCreatedPopUps.size > freshBefore

  # THE PRESS LEAVES THE GRAB RADIUS — once per stroke, at the drained event that carries it past
  # grabDragThreshold of its origin (a move, or a release that states its place). That event is also
  # where the stroke's SCROLL is decided: the press's scroll owner latches the one pane that takes it
  # (ViewportWdgt.latchStrokeScroll) from the press point and this event's point. Deciding here, and
  # not in whichever frame's step first sees the hand past the radius, keeps the choice a function of
  # the event stream (Fizzygum-tests/DETERMINISM.md §1–§2).
  #   And it is where the stroke COMMITS to that scroll, or never does (_strokeScrolls): a scroll
  # cancels the press of every audience member inside the pane that took it — the pane carries them
  # along with the pointer, it does not press them — and the whole audience when no pane took it (a
  # finger's plain drag that nothing scrolls). The pane and the members above it keep the press, and
  # are told it ended at the release (the press lifecycle, above).
  _notePressTravelledPastDragThreshold: ->
    return if @_pressTravelledPastDragThreshold
    @_pressTravelledPastDragThreshold = true
    @_strokeScrollPane = @_pressScrollOwner?.latchStrokeScroll @pressOriginPoint, @position()
    if @_strokeScrolls()
      pane = @_strokeScrollPane
      @_cancelPressOf (member) -> not pane? or (member isnt pane and pane.isAncestorOf member)
    else if @textToSelectIn? and @mouseButton is "left" and @strokeMeansMouseDrag()
      # THE STROKE SELECTS, from the slot the press went down on: fixed here, once, as its scroll is.
      # The press point is mapped into the text's plane now, before anything of the stroke has moved
      # the text (a caret following the selection can scroll the pane the text stands in).
      #   And the text becomes the editor focus, as a click on it, or a finger's hold on it, makes it:
      # what the stroke selects is what the text tools are to act on, and a drag ends in no click.
      @_strokeSelects = true
      @_focusAsAClickOnNoSettle @textToSelectIn
      @textToSelectIn.beginDragSelection @textToSelectIn.screenPointToMyPlane @pressOriginPoint
      @textWithStandingSelection = if world.caret?.target is @textToSelectIn then undefined else @textToSelectIn
    return

  # Do this stroke's drags mean what a MOUSE drag means — lift what detaches, value-drag a control —
  # or is it a plain finger drag the surface under it may take for a scroll? The grammar's two
  # consumers (my own grab arms below, a viewport's scroll-drag step) ask this and nothing else. A
  # 'mouse' or 'pen' stroke answers yes without consulting any state, so their paths are exactly
  # what they were.
  strokeMeansMouseDrag: ->
    @pointerType isnt 'touch' or @_pressArmedForMouseSemantics

  # A SELECTION A DRAG LEFT STANDING ENDS AT A PRESS ELSEWHERE, as an edit does (asked from the funnel
  # that ends an edit, stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere, so a press, a script's
  # press and a menu opened about a widget all reach it). A press on the text itself keeps it -- a
  # click there ends it (StringWdgt.activated), a drag there starts another, a hold or a secondary
  # press opens the menu whose rows read it -- and so does a press on editor chrome, the same
  # ancestry opt-out that keeps a caret (a menu's row reads the selection it acts on).
  _endStandingSelectionUnlessPressedOn: (pressedWdgt) ->
    standing = @textWithStandingSelection
    return unless standing?
    return if pressedWdgt is standing or @_excludedFromEditorFocusTrackingByAncestry pressedWdgt
    @textWithStandingSelection = undefined
    standing.clearSelection()
    return

  # PUBLIC notification — `scrollOwner` took this press for its drag-scroll: it is the innermost pane
  # the press reached with something to scroll, so it is the one that latches the stroke's pane once
  # the stroke leaves the grab radius (_notePressTravelledPastDragThreshold). It is TOLD, at the press,
  # by the one widget that knows it (ViewportWdgt.pressBegan), rather than derived here from the
  # pressed widget's ancestry: a widget between the pressed leaf and the viewport can take the press
  # for itself and never pass it on (a plot starting a rotation), and then no scroll surface took
  # anything, however many scrollable panes enclose the leaf. With no owner a mouse or pen stroke
  # latches no pane, and so is never a scroll (_strokeScrolls).
  notePressTakenForScrolling: (scrollOwner) ->
    @_pressScrollOwner = scrollOwner
    return

  # Has a pane already taken this press for its drag-scroll? Asked by each pane the press climbs
  # through, so only the first — the innermost — becomes the stroke's owner.
  isPressTakenForScrolling: ->
    @_pressScrollOwner?

  # Does this stroke's RELEASE owe a click? A stroke selects what it acts on, and a scroll acts on
  # the pane alone, so on any pointer three strokes do not:
  #  - the HOLD consumed it: its menu already happened, and a right press fires no activated
  #    either;
  #  - it was a SCROLL (_strokeScrolls): its release means "the scroll is over", not "click whatever
  #    travelled under the pointer". This one is load-bearing rather than tidy: a pane carries what
  #    the press landed on ALONG with the pointer, so a drag-scroll's release lands on the very
  #    widget its press landed on, and the `w == @mouseDownWdgt` test below cannot tell the two
  #    apart. Without this, every scroll ends in a click on the row, cell or paragraph it scrolled
  #    past — firing menu actions and taking editor focus mid-scroll.
  #  - it was a SELECTION (_strokeSelects): it acted on the text it pressed, and its release lands
  #    on that text as a click would.
  # A TAP or a CLICK never answers true: neither travels, and neither holds. (A click whose release
  # owes none all the same, a later click of a gesture that acted, is told so by its GESTURE, not by its
  # stroke: _releaseGoesOnWithAnActedGesture.)
  _strokeOwesNoClick: ->
    @_pressHoldFired or @_strokeScrolls() or @_strokeSelects

  # IS THIS STROKE A SCROLL? The ONE answer two decisions share, so they cannot drift: the press's
  # audience is cancelled where the stroke commits to scrolling (_notePressTravelledPastDragThreshold,
  # which asks the moment the press leaves the grab radius), and the release owes no click
  # (_strokeOwesNoClick). Every fact read here is fixed by the time the press leaves the radius —
  # the travel itself, the touch stroke's arming (a hold cannot fire once the press has travelled),
  # the pane the latch chose there, and the non-float target the stroke's first pressed move booked
  # — so the commit and the release read the same answer, unless a booked widget dies or is put away
  # in between.
  # Who took the drag is read per kind of stroke:
  #  - a FINGER's drag is decided by the grammar (§2.2's plain-drag row, the two facts the recognizer
  #    keeps): an un-armed touch press that travels is a scroll for the rest of its life — whether or
  #    not a pane took it — while an armed one belongs to the chrome that armed it at the press or the
  #    lift its hold armed;
  #  - a MOUSE or PEN stroke always means a mouse drag, so it is a scroll when a pane took it — the
  #    press's scroll owner latched one (_strokeScrollPane), which it does not for a stroke that is
  #    lifting what it pressed — and no value control is dragging its value.
  _strokeScrolls: ->
    return false unless @_pressTravelledPastDragThreshold
    return not @_pressArmedForMouseSemantics  if @pointerType is 'touch'
    @_strokeScrollPane? and not @nonFloatDraggedWdgt?.nonFloatDragging?

  # PUBLIC notification — the click I am handing out, `actor`'s, ACTED FOR ITS WHOLE GESTURE: a button
  # opened what it names in a window of its own (ButtonWdgt._actOnClick). ONE GESTURE, ONE ACT: the
  # gesture's later clicks are consumed, press and release, wherever they land — on the window that
  # click just opened over the pointer too — and whatever keys they carry
  # (_pointerContinuesAnActedGesture: processPointerDown, _releaseGoesOnWithAnActedGesture). So the
  # gesture's record is armed at this release (its position, its EVENT time; `actor` is kept as a
  # candidate keeps its widget, and never compared), and the double and triple candidates this release
  # armed are forgotten: no click of the gesture folds with this one into a double or a triple click.
  # Told by the one widget that knows its click acted, at the click, rather than guessed here from what
  # the click left: a widget's act is its own business.
  noteClickActsForItsGesture: (actor) ->
    @doubleClick.forget()
    @tripleClick.forget()
    @_actedGesture.arm actor, @position(), WorldWdgt.timeOfEventBeingProcessed
    return

  # DOES THE POINTER, AS THIS EVENT FINDS IT, CONTINUE THE GESTURE THAT ACTED
  # (noteClickActsForItsGesture)? A PRIMARY press or release (`primary`: the left button, no Ctrl —
  # the only kind a multi-click gesture is made of, as the double and triple candidates fold none
  # other) within doubleClickWindowMs of EVENT time and grabDragThreshold of the gesture's click before
  # it (MultiClickRecognizer.continuedBy: the measures a double click is folded by, never the widget
  # under the pointer, which the gesture's act may have just covered with a window of its own). The
  # ONE statement of that measure, read at a press (processPointerDown: a later press takes no
  # audience) and at a release (_releaseGoesOnWithAnActedGesture: a later click owes no click), so a
  # later click is judged alike at both of its ends. Read from the event stream alone (event times,
  # positions, the button), never from a clock: a pure function of what happened
  # (Fizzygum-tests/DETERMINISM.md §3).
  _pointerContinuesAnActedGesture: (primary) ->
    primary and
      @_actedGesture.continuedBy @position(), WorldWdgt.timeOfEventBeingProcessed, @doubleClickWindowMs, WorldWdgt.preferencesAndSettings.grabDragThreshold

  # A RELEASE MEETS THE GESTURE THAT ACTED, and answers whether it is a LATER CLICK of it
  # (_pointerContinuesAnActedGesture, for a release of the left button). One that is GOES ON with the
  # gesture: its record moves to this release, landed on `w`, so the click after it is measured from
  # it, as a triple click's third from its second. Any other release ENDS the gesture — its record is
  # forgotten, so no press or click after it is taken for one of the gesture's. Asked once per
  # release, before processPointerUp picks its branch: a later click owes no click.
  _releaseGoesOnWithAnActedGesture: (w) ->
    goesOn = @_pointerContinuesAnActedGesture @mouseButton is "left"
    if goesOn
      @_actedGesture.arm w, @position(), WorldWdgt.timeOfEventBeingProcessed
    else
      @_actedGesture.forget()
    goesOn

  # THE FINGER LEFT THE GLASS. A touch stroke has no between-strokes position — nothing rests under
  # a lifted finger — so at its end every widget the stroke walked over is told the pointer left,
  # and the over-list empties. Without it the last-tapped widget keeps the highlight its click lit,
  # and a viewport a fattened indicator, with no pointer anywhere near them. A mouse or a pen DOES rest
  # where it stopped, so their strokes keep the over-list they built, untouched.
  #   This is the stroke's LAST act: both callers clear the press and the drag BEFORE it, so the
  # exits it sends, and the answers it tells (_tellPointerStateChanged), are final: from here no
  # widget is rested on or pressed.
  _dissolveHoverStateOfTouchStroke: ->
    return unless @pointerType is 'touch'
    @mouseOverList.forEach (old) =>
      old.hoverExited?()
    leftBehind = Array.from @mouseOverList
    @mouseOverList.clear()
    @_tellPointerStateChanged leftBehind
    # ...and the glass STAYS empty until a pointer comes back. Emptying the list alone would not
    # last: the per-cycle hover re-sync re-derives the set from where the hand happens to stand, so
    # a cycle later it would enter every widget the finger just left, highlight and all.
    @_pointerIsAbsent = true
    return

  # === the press lifecycle: the climb, and the endings (the contract is the audience's, above) ===

  # PUBLIC query — can the pointer REST at all? A mouse or a pen rests on whatever it stopped over; a
  # FINGER never rests anywhere — its stroke ends with the finger leaving the glass
  # (_dissolveHoverStateOfTouchStroke). So a finger is shown no HOVER look: restsOn asks this, and
  # every hover look is restsOn's answer, read as it paints, so a widget under a finger shows no hover
  # whatever route the stroke took. Were a finger lit on arrival and left unlit when its press ends, a
  # widget under it would show either look depending on whether, within one cycle, the finger got
  # ahead of content its drag-scroll had not moved yet and came back over it at the next re-sync
  # (Fizzygum-tests DETERMINISM.md §3n).
  pointerCanRest: ->
    @pointerType isnt 'touch'

  # PUBLIC query — does the pointer REST on `aWdgt`? The HOVER look's one question, asked by every
  # widget with one as it paints: yes while the pointer is over it, no when it is not — and never for
  # a finger, even while the over-list still holds what it walked over.
  restsOn: (aWdgt) ->
    @pointerCanRest() and @mouseOverList.has aWdgt

  # THE TOOLTIP THE POINTER'S REST HAS EARNED, declared for the world to reconcile (world.toolTipDeclared:
  # {host, contents}, or undefined for none; WorldWdgt.reconcileToolTip shows it, once a cycle, before paint).
  # The one seat of when a tip shows, run from every dispatch of the pointer's position (a drained move and the
  # per-cycle re-sync), so the tip is a function of what I hold and of time, never of a call somebody made:
  #  - THE WIDGET is the innermost one the pointer is over that carries a toolTipMessage (_toolTipHostInReach);
  #  - THE STAY (_toolTipStay) begins when that widget becomes another, at this dispatch's decision time, and
  #    ends when it becomes another again or none. A press does not end it: it spends it (below);
  #  - THE TIP COMES OF A REST: the stay has RESTED once the pointer, free, has stood at ONE PLACE of it for
  #    toolTipDelayMs, counted from its last move (or from the stay's beginning, where the widget came under a
  #    pointer that stood still). A pointer that keeps moving within its widget is shown none, however long: a
  #    walk's span, which the playback speed of a test compresses, never raises a tip, so a picture holds one
  #    at every speed or at none (Fizzygum-tests DETERMINISM.md, speed-invariant references). A stay that has
  #    rested keeps its tip wherever in its widget the pointer then moves: a person reads a tip with a hand
  #    that is never quite still;
  #  - THAT TIME is measured as the hold and the dwell are (_holdDecisionTime: an event's own time at a drained
  #    event and, off the harness, the queue's clock at the re-sync, so a pointer resting PERFECTLY still gets
  #    its tip on time; while a test plays, event time alone, so a replay shows a tip exactly where its macro
  #    rests the pointer, MacroToolkit.restPointer_InputEvents: a move to the place the pointer stands);
  #  - ONLY WHILE THE POINTER IS FREE: no button held and nothing carried. A tip names what a press here would
  #    do, and a pointer already pressing, or carrying a payload to its drop, is told nothing. So a finger is
  #    shown none: its stroke is a press, and once it lifts nothing is under it (_pointerIsAbsent);
  #  - A SPENT STAY declares none (spendToolTipStay: a press or a release ended it), whatever its age.
  # The contents are read as the tip is declared, so a widget that rewords its message while its tip shows
  # shows the new words (the reconciler makes another tip).
  _declareToolTip: (atDrainedEvent) ->
    host = @_toolTipHostInReach()
    now = @_holdDecisionTime atDrainedEvent
    place = @position()
    stay = @_toolTipStay
    if host isnt stay?.host
      stay = @_toolTipStay = if host? then {host, restingAt: place, restingSince: now, rested: false, spent: false} else undefined
    else if stay? and not place.equals stay.restingAt
      stay.restingAt = place
      stay.restingSince = now
    pointerIsFree = not (@mouseButton? or @isThisPointerFloatDraggingSomething())
    if stay? and pointerIsFree and now - stay.restingSince >= WorldWdgt.preferencesAndSettings.toolTipDelayMs
      stay.rested = true
    earned = stay? and pointerIsFree and stay.rested and not stay.spent
    world.toolTipDeclared = if earned then {host: stay.host, contents: stay.host.toolTipMessage} else undefined
    return

  # THE WIDGET WHOSE TOOLTIP A REST HERE WOULD SHOW: the innermost one the pointer is over that carries a
  # toolTipMessage (the over-list climbs from the root to the widget hit, so the last carrier in it), or none.
  # An absent pointer is over nothing, so its list is empty.
  _toolTipHostInReach: ->
    host = undefined
    @mouseOverList.forEach (each) -> host = each  if each.toolTipMessage
    host

  # PUBLIC — THE STAY IS SPENT: the tip goes now and none comes back until the pointer leaves its widget and
  # returns (_declareToolTip). What a press and a release do to a tip -- mine say it as they are processed
  # (processPointerDown, processPointerUp), and so does a program standing in for either (the macro toolkit's
  # script mode: src/macros/CLAUDE.md, "Drive mode"). A click on a control thereby never raises the control's
  # tip over what the click opened, and a control clicked shows no tip while the pointer stays on it.
  spendToolTipStay: ->
    @_toolTipStay?.spent = true
    world.toolTipDeclared = undefined
    return

  # the stay forgotten outright, and the tip it declared: a forget of the hover it was a fact of
  # (forgetHoverAndNonFloatDrag, _forgetGestureBookkeepingNoSettle)
  _forgetToolTipStay: ->
    @_toolTipStay = undefined
    world.toolTipDeclared = undefined
    return

  # PUBLIC query — does the press in progress HOLD `aWdgt`: is it in the press's audience, wherever the
  # pointer is now? A LIST row's press look asks this (MenuItemWdgt._shownState), and so does its rows
  # panel about each row (CommandPanelWdgt.showsAsItsSelection): a list row shows its press for as long
  # as the press is held, slid off it or not, and its list's selection stands aside meanwhile.
  holdsPressOn: (aWdgt) ->
    aWdgt in @_pressAudience

  # PUBLIC query — does the pointer PRESS `aWdgt`? The PRESS look's one question, asked by every widget
  # with one as it paints: yes while I non-float drag it, wherever the pointer is (a slider's thumb, a
  # handle), and while the press holds it with the pointer over it — a press slid off its widget shows
  # no press there, and shows it again when it slides back.
  pressesOn: (aWdgt) ->
    @nonFloatDraggedWdgt is aWdgt or (@holdsPressOn(aWdgt) and @mouseOverList.has aWdgt)

  # PUBLIC — THE PAGE'S CURSOR, reconciled to what I press or rest on: the one seat of the cursor, and
  # the one write of it there is. It is what the widget I press or rest on says the pointer wears on it
  # (pointerCursor, a CSS cursor name, answered by a widget that has one: a split's piece its axis, a
  # frame's grip its resize, a link's button a link's hand), else the page's own (''). The widget I
  # non-float drag answers first, wherever the pointer is, so a drag keeps its cursor while the pointer
  # outruns a thin strip; then the innermost widget the pointer is over that answers one while I rest
  # on it or press it (the over-list climbs from the root to the widget hit, so the last answer in it).
  # The world has me do this once a cycle, before paint, as it reconciles the tooltip I declare
  # (WorldWdgt.doOneCycle), so the cursor is a function of what I hold and of what the widget answers
  # then: no widget puts a cursor up or takes one down, and none is left up by a widget that went away
  # under the pointer.
  reconcilePageCursor: ->
    cursor = @nonFloatDraggedWdgt?.pointerCursor?()
    unless cursor?
      @mouseOverList.forEach (each) =>
        cursor = (each.pointerCursor?() ? cursor)  if @restsOn(each) or @pressesOn(each)
    cursor ?= ''
    world.worldCanvas.style.cursor = cursor  unless world.worldCanvas.style.cursor is cursor
    return

  # THE ONE NOTIFICATION of my answers (restsOn, pressesOn, holdsPressOn). Right after I write a fact
  # they read -- the over-list, the press's audience, the widget I non-float drag, the kind of pointer
  # -- I tell each widget whose answers that write may have moved: each one once, in the order given,
  # through ?(). A widget with a pointer look answers notePointerStateChanged (it repaints, or a toolbar
  # tool tells the cell it stands in); every other ignores it. It carries no answer -- no widget keeps
  # one: a look asks me again as it paints -- and it moves no existing send of mine, every one of which
  # keeps its place. A corpse is told nothing: it is owed nothing (noteWidgetDestroyed).
  _tellPointerStateChanged: (widgets) ->
    told = new Set
    for each in widgets when each? and !each.destroyed and !told.has each
      told.add each
      each.notePointerStateChanged?()
    return

  # The widgets in exactly ONE of two over-lists -- those that left (in `before`'s order), then those
  # that joined (in `after`'s): whose rest answer, and press answer, replacing the over-list may move.
  # Empty when the two hold the same widgets, as the per-cycle re-sync's fresh list mostly does.
  _membersOfOnlyOneOf: (before, after) ->
    changed = []
    before.forEach (each) -> changed.push each  unless after.has each
    after.forEach (each) -> changed.push each  unless before.has each
    changed

  # THE KIND OF POINTER the stroke in progress belongs to, taken from its event (every down and every
  # move). A switch between a finger and a pointer that rests moves restsOn for everything the pointer
  # is over, so all of it is told.
  _takePointerTypeOf: (e) ->
    pointerCouldRest = @pointerCanRest()
    @pointerType = e.pointerType
    @_tellPointerStateChanged Array.from @mouseOverList  unless @pointerCanRest() is pointerCouldRest
    return

  # THE PRESS CLIMB, from `pressedWdgt` (the widget the primary press hit): each receiver joins the
  # audience and is told pressBegan with the pointer in its own plane, and the climb goes on to its
  # parent for as long as it answers that it passes the press on. Joining moves its press answer, so it
  # is told so between the two, as every write of mine is told the moment it is made.
  _climbPressFrom: (pressedWdgt) ->
    forgottenAudience = @_pressAudience
    @_pressAudience = []
    @_tellPointerStateChanged forgottenAudience
    receiver = pressedWdgt
    while receiver?
      @_pressAudience.push receiver
      @_tellPointerStateChanged [receiver]
      passesThePressOn = receiver.pressBegan @_pointerPositionInPlaneOf receiver
      return unless passesThePressOn is true
      receiver = receiver.parent
    return

  # THE ENDINGS. A member is struck off the audience before it is told, so an ending that sets off
  # another one cannot tell anybody twice; and members are taken one at a time from the live record,
  # so one that dies or is put away under an earlier member's ending has left it before its turn
  # (noteWidgetDestroyed / noteWidgetClosed). Being struck off moves a member's press answer, so it
  # is told so (_tellPointerStateChanged) before its ending.
  #   pressCancelled to each member `isCancelled` answers true for, in audience order.
  _cancelPressOf: (isCancelled) ->
    while (member = @_pressAudience.find isCancelled)?
      @_pressAudience.splice (@_pressAudience.indexOf member), 1
      @_tellPointerStateChanged [member]
      member.pressCancelled?()
    return

  #   pressEnded to every member still owed one, leaf first: the release `e` ends the press.
  _endPressAt: (e) ->
    until @_pressAudience.length is 0
      member = @_pressAudience.shift()
      @_tellPointerStateChanged [member]
      member.pressEnded? @_pointerPositionInPlaneOf(member), e.button, e.buttons, e.ctrlKey, e.shiftKey, e.altKey, e.metaKey
    return

  # === the stroke I lay: a press with a tool in reach of a surface that takes marks ===============
  # Such a press is the tool's stroke and nothing else, laid by me through a MARK, an instance of the tool
  # class in reach (_strokeMark): it opens at the press (_beginHostedStroke), every drained move of the press
  # takes it on (processPointerMove), and the release ends it (_finishHostedStroke); a cancel, a forget of
  # the press, or the surface leaving abandons it (processPointerCancel, _letMarksGo). The press books no
  # widget -- nothing to grab, select in, hold or click, and no audience -- so no other widget hears the
  # stroke, and no pressed move of it is handed on (_dispatchEventsFollowingMouseMove). Between strokes the
  # same reach shows where the tool would land (_showTheToolInReach).

  # PUBLIC — THE SURFACE A STROKE BEGUN ON `pressed` LAYS ITS MARK ON, with the tool class in its reach, as
  # {surface, toolClass}; undefined where a press there is an ordinary press. Asked at a primary press and at
  # every hover, by a press before it is processed (pressWouldBakeColdText: the pending stamp the stroke would
  # commit, the surface its tool would read), and by a program laying a pointer's stroke by call where the pointer
  # would lay it (MacroToolkit._surfaceAStrokeLaysOn): one answer, so what a press lays, what it waits for and where a
  # program lays it never disagree. The surface is the one a mark drawn on the pressed widget is laid on
  # (Widget.surfaceTakingMarksOnMe: the first widget up from it that takes marks, a window's edge ending a tool's
  # reach). From the pressed widget up to that surface, the surface included, two kinds of widget keep their press:
  # editor chrome (the ancestry opt-out a click's focus asks, excludedFromEditorFocusTracking), and a widget a tool
  # is still making (isStillBeingMadeByATool: a drawing's pending text, whose press puts the caret back in it). The
  # tool is the class the surface's holder of the tool holds (User.toolClassHeldFor), none for a holder holding
  # none. Then the tool is asked whether it leaves the press to the pressed widget (leavesThePressTo, of its
  # class's prototype, where the class answers it: the text tool does, on a widget that takes typing, so a press
  # there puts the caret in it), and a tool that does lays no stroke there. Capabilities are asked, never a class:
  # no paint class is named here.
  strokeHostOf: (pressed) ->
    surface = pressed.surfaceTakingMarksOnMe()
    return undefined  unless surface?
    each = pressed
    loop
      return undefined  if each.excludedFromEditorFocusTracking?()
      return undefined  if each.isStillBeingMadeByATool?()
      break  if each is surface
      each = each.parent
    toolClass = User.toolClassHeldFor surface
    return undefined  unless toolClass?
    return undefined  if toolClass.prototype.leavesThePressTo? pressed
    {surface, toolClass}

  # A STROKE OPENS on `host` ({surface, toolClass}: strokeHostOf) at the press. The press is a primary one,
  # booked on no widget (mouseDownWdgt): its release is no click and a finger's hold opens no menu. Its
  # origin is noted for the hold recognizer, whose travel fact still runs, and it means a mouse drag at once
  # -- a finger draws with no hold first, which is what a tool in reach is for. Then the tool's feedback goes
  # (its declaration cleared: WorldWdgt.toolFeedbackDeclared) and so does the mark I keep for hovers, the
  # surface's window is raised as any press raises it, and an instance of the tool class -- the one in reach
  # AT THE PRESS -- opens its stroke at the press point in the surface's plane (MarkWdgt.beginOn: the
  # drawing's pending stamp committed first, the mark standing on the surface as its front child, the hook's
  # strokeBegan run). The press is fully
  # booked before the mark is made, so a strokeBegan that throws does so with the stroke open: a release
  # drained in a later cycle closes it, keeping what was laid; the events queued behind the throw
  # are dropped by the world's recovery from an input error, and a release among them leaves the stroke open
  # until the next press abandons it.
  _beginHostedStroke: (host) ->
    surface = host.surface
    @mouseButton = "left"
    @mouseDownWdgt = undefined
    @pressOriginPoint = @position()
    @pressOriginEventTime = WorldWdgt.timeOfEventBeingProcessed
    @_pressArmedForMouseSemantics = true
    world.toolFeedbackDeclared = undefined
    @_letHoverMarkGo()
    surface.bringToForeground()
    @_strokeMark = new host.toolClass
    @_strokeMark.beginOn surface, surface.screenPointToMyPlane @position()
    return

  # THE STROKE I LAY ENDS at the release: the mark ends it where the pointer is, in its surface's plane
  # (MarkWdgt.finishAt: its feedback gone, its strokeEnded run, then, whatever the hook did, one of three
  # endings: on a drawing the mark taken into the painting as paint, one step of its history; on any other
  # surface the mark KEPT, cut to what it laid and made content of its surface; where it laid nothing,
  # destroyed). It is let go of first, so nothing of mine names it as it dies or stays. Then what a click on
  # the surface does: the surface becomes the editor focus (a drawing is focused as a whole, so the undo keys
  # and the Undo and Redo cells find it), and the menus a click there leaves put away -- where the surface
  # still stands in the world: a tool's strokeEnded may have destroyed or closed its own surface.
  _finishHostedStroke: ->
    mark = @_strokeMark
    surface = mark.surfaceBegunOn()
    @_strokeMark = undefined
    mark.finishAt mark.surfacePlanePointOf @position()
    return if surface.destroyed or surface.isOrphan()
    @_focusAsAClickOnNoSettle surface
    # public-call-sanctioned: cleanupMenuWdgts IS my own dismissal sweep, and the release's click arm calls
    # it the same way (processPointerUp): the stroke's release puts away what a click on its surface would
    @cleanupMenuWdgts surface
    return

  # WHERE THE TOOL IN REACH WOULD LAND, shown or cleared once per dispatch of the pointer's position
  # (_dispatchEventsFollowingMouseMove, after the over-list is replaced), so on a surface it shows and clears
  # exactly when a hover over it does: the pen's outline stands where a stroke ended, and none stands after a
  # click that never moved. `pressedMovesFlow` says whether a pressed move would be handed on now; `under`
  # is the widget the pointer is over, as the dispatch's caller hit-tested it (no second hit test a cycle).
  #  - while I lay a stroke nothing is asked: the stroke's own verbs show and clear its feedback;
  #  - CLEARED -- the declaration (WorldWdgt.toolFeedbackDeclared) and the mark I keep for hovers -- while I
  #    carry or drag something (whose drop is what a person aims then), while the pointer is absent, where no
  #    surface is in reach of what the pointer is on (strokeHostOf) or its tool has no hovered hook, and
  #    where the mark I keep stands on another surface than the one in reach;
  #  - ASKED (MarkWdgt.hoverAt, of the mark I keep: _hoverMarkOf) where a widget there would be told of a
  #    move: the pointer stands off its last press, with no button down or the pressed channel open;
  #  - else the feedback stands as it is.
  _showTheToolInReach: (pressedMovesFlow, under) ->
    return if @_strokeMark?
    host = @strokeHostOf under  unless @isThisPointerDraggingSomething() or @_pointerIsAbsent
    if host?.toolClass.prototype.hovered?
      surface = host.surface
      pointerMovedOffItsPress = !@mouseDownPosition? or !@mouseDownPosition.equals @position()
      if pointerMovedOffItsPress and (not @mouseButton? or pressedMovesFlow)
        world.toolFeedbackDeclared = undefined
        @_hoverMarkOf(host).hoverAt surface, surface.screenPointToMyPlane @position()
        return
      return unless @_hoverMark? and @_hoverMark.surfaceBegunOn() isnt surface
    world.toolFeedbackDeclared = undefined
    @_letHoverMarkGo()
    return

  # THE MARK I ASK WHERE `host`'S TOOL WOULD LAND ({surface, toolClass}: strokeHostOf): the one I keep while
  # its class is the tool class in reach and its surface the one in reach, else a fresh instance of that class
  # in place of the one I kept (_letHoverMarkGo). A class remade under its name is another class; an edit of a
  # class's code reaches the kept mark through the class.
  _hoverMarkOf: (host) ->
    unless @_hoverMark?.constructor is host.toolClass and @_hoverMark.surfaceBegunOn() is host.surface
      @_letHoverMarkGo()
      @_hoverMark = new host.toolClass
    @_hoverMark

  processPointerDown: (e) ->
    @_takePointerTypeOf e
    # a press begins: whatever the previous stroke recognized is spent (the press below re-establishes
    # it), and the position head right after must not advance a recognizer belonging to a dead stroke.
    # A previous press still owed an ending was never released (a down with no up between), so it is
    # cancelled — exactly one ending holds for it too — and so is a stroke it opened, which leaves no trace.
    @_cancelPressOf -> true
    stroke = @_strokeMark
    @_strokeMark = undefined
    stroke?.abandon()
    @_forgetPressAndHoldRecognition()
    # ...and so is where the previous stroke went DOWN. The hover dispatch measures "has the pointer
    # moved" against it, so a finger landing exactly where the last stroke began would arrive with no
    # hover move at all — and the arrival is what fattens a thin scroll indicator under it (its press
    # would fall through the bar onto the content). The press below records its own.
    @mouseDownPosition = undefined
    # THE POINTER IS HERE — a down states where it is, whether no pointer had come yet or a finger
    # lifted before it. The position head below then rebuilds the over-list at the press point, which
    # is the truth from here on.
    pointerWasAbsent = @_pointerIsAbsent
    @_pointerIsAbsent = false
    # A pointer down states its own position, and for a finger or a pen it is the FIRST event that
    # states one — there is no hover to have walked the pointer there. So take the position from
    # the down itself, by running the move pipeline for it before the press. Skipped when the event
    # states no place (every synthesised down: see PointerInputEvent.worldX) or the pointer already
    # stands there, so a mouse stroke — where a move always precedes — is untouched. An ABSENT
    # pointer stands nowhere, even on the pixel I hold (where a finger lifted, or the corner I am born
    # at): a finger landing exactly there still needs the head, or its press meets the over-list the
    # absence keeps empty (a thin scroll indicator stays thin, and the press falls through it onto the
    # row beneath).
    if e.worldX?
      pointerPosition = @position()
      if pointerWasAbsent or e.worldX isnt pointerPosition.x or e.worldY isnt pointerPosition.y
        @processPointerMove e

    @spendToolTipStay()
    @wdgtToGrab = undefined
    @textToSelectIn = undefined

    # the harness page's button indicators (ActivePointerTestSupport)
    @_showButtonIndicatorPressed? e if aTestIsPlaying()


    @mouseDownPosition = @position()

    # check whether we are in the middle
    # of a floatDrag/drop operation
    # A PRESS THAT DROPS what I carry is the drop and nothing else: it lands on no widget
    # (mouseDownWdgt), so its release is no click and asks for no menu -- the widget an EARLIER press
    # met may stand under the drop (a widget whose own press picked up what I carry, the drop put back
    # on it), and its release would otherwise match it as a press of its own.
    if @isThisPointerFloatDraggingSomething()
      @drop()
      @mouseButton = undefined
      @mouseDownWdgt = undefined
    else if @_pointerContinuesAnActedGesture not (e.button is 2 or e.ctrlKey)
      # A LATER PRESS OF A GESTURE THAT ACTED (noteClickActsForItsGesture): one gesture, one act, so
      # it takes NO audience, wherever it lands -- on the window the gesture's act just opened, or on
      # the original where that window leaves it uncovered, which a press would raise over it
      # (Widget.pressBegan) -- as its release, a later click of the same gesture, owes no click
      # (_releaseGoesOnWithAnActedGesture). So nothing is pressed or raised, no edit is ended, no
      # menu or handle is put away, nothing is booked to grab, drag or hold, and the press lands on
      # no widget (mouseDownWdgt): no release of it can be a click, a release past the gesture's
      # measures included. It is a primary press still, which its release reads.
      @mouseButton = "left"
      @mouseDownWdgt = undefined
    else
      w = @topWdgtUnderPointer()

      # A PRIMARY PRESS WITH A TOOL IN REACH OF A SURFACE THAT TAKES MARKS (strokeHostOf) is that tool's
      # stroke, which I lay, and nothing else (_beginHostedStroke); any other press is booked on the widget
      # it landed on (_bookThePressOn). Asked once, here, before anything is put away: a stroke acts on its
      # surface, never on the widget it was pressed on, so an edit standing in its way -- the text being typed,
      # pressed with a pencil -- ends as a press on the surface ends it, and an empty text the text tool
      # opened goes with its edit (WorldWdgt._editOfTextEnded)
      host = @strokeHostOf w  unless e.button is 2 or e.ctrlKey

      @destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem w
      @stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere host?.surface ? w

      # if we are doing a mousedown on anything outside a menu
      # then all the menus must go, whether or not they have
      # been freshly created or not. This came about because
      # small movements of the mouse while clicking on the
      # desktop would not dismiss menus.
      if !(w.enclosingFrame()?.isMenu?())
        @cleanupMenuWdgts w, alsoKillFreshMenus: true

      if host? then @_beginHostedStroke host else @_bookThePressOn w, e

  # THE PRESS `e` IS BOOKED ON `w`, the widget it landed on (processPointerDown's ordinary press, every put-away
  # done): what a drag from it would pick up, the text it would select in, the hold recognizer, the button and
  # the click it expects, the widget that click is about, and -- a primary press only -- its audience.
  _bookThePressOn: (w, e) ->
    @wdgtToGrab = w.findRootForGrab()
    # ...and the text a drag from this press selects in, where it landed on one that selects
    # (StringWdgt.selectsWhenDragged). Asked after the edit in progress ended or stayed (processPointerDown):
    # a caret in the text is one of the two things that make it select.
    @textToSelectIn = w  if w.selectsWhenDragged?()
    # the press-and-hold recognizer starts here, on the widget the press hit: it is that widget's
    # own surroundings that decide whether a finger must hold before its drag means what a mouse
    # drag means, and that widget whose context menu a hold opens
    @_beginPressAndHoldRecognition e, w
    if e.button is 2 or e.ctrlKey
      @mouseButton = "right"
      expectedClick = "contextMenuRequested"
    else
      @mouseButton = "left"
      expectedClick = "activated"

    @mouseDownWdgt = w
    @mouseDownWdgt = @mouseDownWdgt.parent  until @mouseDownWdgt[expectedClick]

    # only a PRIMARY press carries a down fact, and so an audience: what a secondary press means is
    # the context gesture, whose receiver the climb above books and whose release dispatches it
    @_climbPressFrom w  if @mouseButton is "left"
    return

  processPointerUp: (e) ->
    # the same position head as the down (a browser pointerup states where it happened; a
    # synthesised one states no place, and then the pointer keeps the position it holds)
    if e.worldX?
      pointerPosition = @position()
      if e.worldX isnt pointerPosition.x or e.worldY isnt pointerPosition.y
        @processPointerMove e

    # the release is an evaluation point for the hold too (the dwell's rule, applied to the press):
    # a finger that held still and let go without ever emitting a move still gets its menu, at the
    # event time of the release
    @_advancePressAndHoldRecognition()

    # the harness page's button indicators (ActivePointerTestSupport)
    @_showButtonIndicatorReleased? e if aTestIsPlaying()

    w = @topWdgtUnderPointer()

    @spendToolTipStay()
    world.freshlyCreatedPopUps.clear()

    # every release meets the gesture that acted, if one did: it is a later click of it or it ends it
    # (_releaseGoesOnWithAnActedGesture), decided here, before any branch, from this release alone
    laterClickOfAnActedGesture = @_releaseGoesOnWithAnActedGesture w

    # Each branch below ENDS the press for whatever of its audience is still owed an ending (the press
    # lifecycle, above), wherever the release lands: once its drag is over, and before any click. A stroke I
    # lay has no audience, and its release is its own (_finishHostedStroke).
    if @_strokeMark?
      @_finishHostedStroke()
    else if @isThisPointerFloatDraggingSomething()
      @drop()
      # the lift that began this float-drag cancelled the whole audience, so nobody is owed here; the
      # seat keeps "every release ends what is still owed" true on this branch as on the others
      @_endPressAt e
    else if laterClickOfAnActedGesture or @_strokeOwesNoClick()
      # THE STROKE OWES NO CLICK — it is a later click of a gesture one click of which acted for the
      # whole of it (above: one gesture, one act, wherever this click landed and whatever keys it
      # carries), or the hold consumed it, or it was a scroll (see the query).
      # Its release dispatches no click and dismisses nothing — the same shape a right press has,
      # which never fires activated either. A hold menu still standing (the finger let go without
      # moving) stays: it is an ordinary transient menu from here on, and the next tap outside it
      # takes it away; so does a menu whose rows the stroke scrolled.
      #   The non-float contract still holds: the hold can be followed by a value-drag, and whatever
      # the press booked as its non-float target must be told the drag is over (see the arm below).
      # And the press still ENDS: for a hold, its whole audience; for a scroll, the pane that took
      # it and the members above that pane — the ones inside it were cancelled as it committed.
      if @isThisPointerNonFloatDraggingSomething()
        @nonFloatDraggedWdgt.endOfNonFloatDrag?()
      @previousNonFloatDragPoint = undefined
      @_endPressAt e
    else

      # the drag is likely to end with the pointer outside
      # what it dragged, which is told all the same that the
      # drag is over (a slider's button comes to rest on its
      # value's spot, a piece of chrome restores the cursor)
      if @isThisPointerNonFloatDraggingSomething()
        @nonFloatDraggedWdgt.endOfNonFloatDrag?()

      @previousNonFloatDragPoint = undefined

      # the press ends for its whole audience BEFORE the click is decided: the click below is a
      # separate verdict about the widget the release landed on, and it does not gate the endings
      @_endPressAt e

      if @mouseButton is "left"
        expectedClick = "activated"
      else
        expectedClick = "contextMenuRequested"

      # trigger the action
      until w[expectedClick]
        w = w.parent
        if not w?
          break
      if w?
        if w == @mouseDownWdgt

          # also send doubleclick if the
          # two clicks happen on the same widget
          doubleClickInvocation = false

          # Forget a STALE candidate on an EVENT-TIME gap BEFORE matching: if the
          # remembered double-click candidate was armed more than doubleClickWindowMs
          # of EVENT time ago it belongs to a PREVIOUS gesture, so drop it now and let
          # this click start fresh. This is the sole, authoritative, deterministic
          # recognition forget — load-immune because event times are the macro's
          # deterministic schedule (and real browser timestamps for users), unlike a
          # wall-clock timer that starves under heavy-cycle load (a dpr-2 SWCanvas render
          # under parallel test shards), the race this replaced. So two distinct same-spot
          # gestures — spaced > the window apart — never fold, while a gesture's own clicks
          # (~120ms apart, < the window) still do.
          if @doubleClick.isStale WorldWdgt.timeOfEventBeingProcessed, @doubleClickWindowMs
            @doubleClick.forget()

          if @doubleClick.wdgt?
            # three conditions:
            #  - both clicks are left-button clicks
            #  - both clicks on same widget
            #  - both clicks nearby
            if @mouseButton == "left" and
             @doubleClick.recognizes w, @position(), WorldWdgt.preferencesAndSettings.grabDragThreshold
              @doubleClick.forget()
              # remember we are going to send a double click
              # but let's do it after. That's because we first
              # want to send the normal click AND we want to tell
              # in the normal click that that normal click is part
              # of a double click. Recognition is proximity + a doubleClickWindowMs
              # EVENT-TIME window (the forget gate above; deterministic, NOT wall-clock):
              # synthetic macro clicks deliberately space their two clicks ~120ms apart
              # (inside the window) and keep a non-scaled minimum gap between DISTINCT
              # click gestures (MacroToolkit).
              doubleClickInvocation = true
              # triple-click detection starts here, it's just
              # like chaining a second double-click detection
              # once this double-click has just been detected
              # right here.
              @tripleClick.arm w, @position(), WorldWdgt.timeOfEventBeingProcessed
            else
              # This click does NOT complete a double-click with the remembered widget
              # (different widget/position — a SAME-spot stale candidate from a previous
              # gesture is already cleared by the event-time gate above). Treat a LEFT click
              # as the START of a fresh double-click sequence rather than discarding it,
              # otherwise a deliberate double/triple-click on a freshly-targeted widget would
              # silently degrade (its first click eaten). A non-left click just clears the
              # (left) candidate.
              if @mouseButton == "left"
                @doubleClick.arm w, @position(), WorldWdgt.timeOfEventBeingProcessed
              else
                @doubleClick.forget()
          else
            @doubleClick.arm w, @position(), WorldWdgt.timeOfEventBeingProcessed

          tripleClickInvocation = false

          # event-time forget for the triple-click candidate (same rationale as the
          # double-click gate above): a triple candidate armed more than doubleClickWindowMs
          # of event time ago belongs to a previous gesture — drop it before matching.
          if @tripleClick.isStale WorldWdgt.timeOfEventBeingProcessed, @doubleClickWindowMs
            @tripleClick.forget()

          # also send tripleclick if the three clicks happen on the same widget. Don't fire it if a
          # double-click was just invoked (same three-condition check as the double-click branch above).
          if !doubleClickInvocation
            # same three conditions as double click.
            if @mouseButton == "left" and
             @tripleClick.recognizes w, @position(), WorldWdgt.preferencesAndSettings.grabDragThreshold
              @tripleClick.forget()
              # remember we are going to send a triple click
              # but let's do it after. That's because we first
              # want to send the normal click AND we want to tell
              # in the normal click that that normal click is part
              # of a triple click. (Recognition is proximity + the doubleClickWindowMs
              # EVENT-TIME window — see the double-click branch above.)
              tripleClickInvocation = true

          # fire the click, sending info on whether this was part
          # of a double/triple click
          # ANCESTRY-aware (§5.D): the top widget at a click on composed chrome
          # is a LEAF of it (a tool button's icon face, a toolbar scrollbar, a
          # text button, a font-menu item), so the ONE editor-chrome capability
          # is honored over the whole opted-out subtree (D2a folded the former
          # editorContentPropertyChangerButton field into this same walk).
          @_focusAsAClickOnNoSettle w
          w[expectedClick] @_pointerPositionInPlaneOf(w), e.button, e.buttons, e.ctrlKey, e.shiftKey, e.altKey, e.metaKey, doubleClickInvocation, tripleClickInvocation

          # now send the double/triple clicks, each with the facts of the same release
          if doubleClickInvocation
            @processDoubleClick w, e
          if tripleClickInvocation
            @processTripleClick w, e


      # some pop-overs can contain horizontal sliders
      # and when the user interacts with them, it's easy
      # that she can "drag" them outside the range and
      # do the mouse-up outside the boundaries
      # of the pop-over. So we avoid that here, if there
      # is a non-float drag ongoing then we avoid
      # cleaning-up the pop-overs
      if !@nonFloatDraggedWdgt?
        @cleanupMenuWdgts w

    @mouseButton = undefined
    noLongerDragged = @nonFloatDraggedWdgt
    @nonFloatDraggedWdgt = undefined
    @_tellPointerStateChanged [noLongerDragged]
    @_dissolveHoverStateOfTouchStroke()


  # An ABORT: the browser confiscated the stroke (a system gesture took it over, a palm was
  # rejected, the tab went away). The user never released deliberately, so nothing that means "the
  # user chose this spot / this target" may happen — no click dispatch, no menu dismissal (nothing
  # was clicked outside anything), no embed and no dock. Its OWN method rather than a flag on
  # processPointerUp: an up means exactly the thing a cancel does not.
  #
  # What the abort still owes is the payload of a float-drag — it may be the only copy of an object
  # the user made — so it lands on the world where it visibly is; and the press's audience, whose
  # members still owed an ending are told the press is CANCELLED, never that it ended (the press
  # lifecycle, above). Every decision here is state and EVENT time only; a cancel reads no clock.
  processPointerCancel: (e) ->
    if @isThisPointerFloatDraggingSomething()
      # the dwell is a statement of INTENT and a confiscated stroke has none, so tear the
      # interaction down BEFORE the release — that also keeps drop() from re-evaluating the arm
      # clock at the cancel instant — and then force the landing.
      @_endDragEmbedInteraction()
      @drop world
    else if @isThisPointerNonFloatDraggingSomething()
      # the same contract processPointerUp honours: the slider button must repaint un-pressed even
      # though the release happened outside its bounds — or, here, never happened at all.
      @nonFloatDraggedWdgt.endOfNonFloatDrag?()

    # the stroke is dead: no phantom pressed state may linger — every member of the audience still owed
    # an ending is told the press is cancelled — and a later tap must not fold with this cancelled press
    # into a double-click. The shared clear takes the press-and-hold recognizer with it — a confiscated
    # press states no intent, so it can neither arm nor open a menu. One that ALREADY opened stays open:
    # the cancel is not a click outside it. It takes the marks I hold too (_letMarksGo): a stroke I was
    # laying leaves no trace (its feedback gone, no hook run, its mark destroyed with what it laid, which
    # never reached its surface).
    @_cancelPressOf -> true
    @_forgetPressBookkeeping()
    @mouseButton = undefined
    @previousNonFloatDragPoint = undefined
    @_dissolveHoverStateOfTouchStroke()


  # Dismiss the open pop-up cascade around a click on `clickedWdgt`: everything that asked to be
  # told about a click outside itself, and is not in that widget's ancestry, gets its callback.
  # A pop-up FRESH in this gesture (built since its press, world.freshlyCreatedPopUps) is spared,
  # unless opts name it: `alsoKillFreshMenus` takes every fresh one (the mouse-DOWN path), and
  # `alsoKillTheseFreshMenus` takes just the ones it lists (a finger's lift takes its hold's menus,
  # sparing a pop-up the lift itself raised). Both ride opts (a bare boolean is never a head operand,
  # R1) — the mouse-UP path passes the widget alone.
  cleanupMenuWdgts: (clickedWdgt, opts = {}) ->
    alsoKillFreshMenus = opts.alsoKillFreshMenus
    alsoKillTheseFreshMenus = opts.alsoKillTheseFreshMenus ? []

    world.hierarchyOfClickedWdgts.clear()
    world.hierarchyOfClickedMenus.clear()

    # note that all the actions due to the clicked
    # widgets have been performed, now we can destroy
    # widgets queued up for closure
    # which might include menus...
    # if we destroyed menus earlier, the
    # actions that come from the click
    # might be mangled, e.g. adding a menu
    # to a destroyed menu, etc.
    world.closePopUpsMarkedForClosure()

    # remove menus that have requested to be removed when a click happens outside of their bounds OR
    # the bounds of their children: collect all widgets up the hierarchy of the one the user clicked on
    # (including the one the user clicked on).
    ascendingWdgts = clickedWdgt
    world.hierarchyOfClickedWdgts.clear()
    world.hierarchyOfClickedWdgts.add ascendingWdgts
    while ascendingWdgts.parent?
      ascendingWdgts = ascendingWdgts.parent
      world.hierarchyOfClickedWdgts.add ascendingWdgts

    # remove menus that have requested to be removed when a click happens outside of their bounds OR
    # the bounds of their children: collect all the menus up the hierarchy of the one the user clicked
    # on (including the one the user clicked on) -- note that the hierarchy of the menus is actually
    # via the getParentPopUp method.
    enclosingFrame = clickedWdgt.enclosingFrame()
    if enclosingFrame?.hierarchyOfPopUps?
      world.hierarchyOfClickedMenus = enclosingFrame.hierarchyOfPopUps()
    
    # go through the widgets that wanted a notification
    # in case there is a click outside of them or any
    # of their children.
    # i.e. check from the notification list which ones are not
    # in the hierarchy of the clicked widgets
    # and call their callback.
    

    # because we might remove elements of the set while we
    # iterate on it (as we destroy menus that want to be destroyed
    # when the user clicks outside of them or their children)
    world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren.forEach (eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren) =>
      if (!world.hierarchyOfClickedMenus.has eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren) and
         (!world.hierarchyOfClickedWdgts.has eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren)
        # skip the freshly created menus as otherwise we might
        # destroy them immediately
        if alsoKillFreshMenus or (eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren in alsoKillTheseFreshMenus) or !world.freshlyCreatedPopUps.has eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren
          if eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren.clickOutsideMeOrAnyOfMeChildrenCallback[0]?
            eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren[eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren.clickOutsideMeOrAnyOfMeChildrenCallback[0]].call eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren, eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren.clickOutsideMeOrAnyOfMeChildrenCallback[1], eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren.clickOutsideMeOrAnyOfMeChildrenCallback[2], eachWdgtWantingToBeNotifiedIfClickOutsideThemOrTheirChildren.clickOutsideMeOrAnyOfMeChildrenCallback[3]

  # A DOUBLE (a TRIPLE) CLICK on `w`, the widget the release's click was handed to, told to the first
  # widget from it up that takes one -- with the same facts of the RELEASE `e` the click was handed: the
  # pointer in that widget's plane, the button, the buttons and the four modifiers, so a gesture made
  # with a key held is known as one at every verb it reaches, as its click is. A gesture one click of
  # which ACTED for the whole of it folds into no double or triple click: its later clicks are
  # consumed before any is handed out (noteClickActsForItsGesture). While a payload is carried, the
  # payload is dropped instead.
  processDoubleClick: (w, e) ->
    if @isThisPointerFloatDraggingSomething()
      @drop()
    else
      w = w.parent  while w and not w.doubleActivated
      w.doubleActivated @_pointerPositionInPlaneOf(w), e.button, e.buttons, e.ctrlKey, e.shiftKey, e.altKey, e.metaKey if w
    @mouseButton = undefined

  processTripleClick: (w, e) ->
    if @isThisPointerFloatDraggingSomething()
      @drop()
    else
      w = w.parent  while w and not w.tripleActivated
      w.tripleActivated @_pointerPositionInPlaneOf(w), e.button, e.buttons, e.ctrlKey, e.shiftKey, e.altKey, e.metaKey if w
    @mouseButton = undefined
  
  # see https://developer.mozilla.org/en-US/docs/Web/Events/wheel
  processWheel: (deltaX, deltaY, deltaZ, altKey, button, buttons) ->
    w = ActivePointerWdgt.wheelTakerAbove @topWdgtUnderPointer()
    if w?
      w.scrolledBy deltaX, deltaY, deltaZ, altKey, button, buttons

  # WHO TAKES A WHEEL NOTCH over `hit`: the nearest widget at or above it that takes scrolls
  # (answers scrolledBy) — processWheel's one decision, and the one the macro toolkit's aim check
  # asks, so the check cannot drift from the dispatch. Where the notch ends up from there is the
  # taker's own business (ViewportWdgt.scrolledBy passes it on when it is at its edge that way).
  @wheelTakerAbove: (hit) ->
    w = hit
    w = w.parent  while w and not w.scrolledBy
    w
  
  


  
  # ActivePointerWdgt tools

  processPointerMove: (e) ->
    @_takePointerTypeOf e
    # A HOVER-CAPABLE POINTER HAS COME: a mouse or a pen moving states that something rests on the
    # glass, wherever it goes — its first move on a fresh page or on a world just loaded, as any later
    # one. A finger's own moves say nothing of the sort — they belong to a press, which ended the
    # absence at its down.
    @_pointerIsAbsent = false  if e.pointerType isnt 'touch'

    # the event already speaks WORLD coordinates: the page → world conversion happens once, at the
    # browser boundary (PointerInputEvent.fromBrowserEvent)
    pos = new Point e.worldX, e.worldY
    @_applyMoveTo pos

    # the harness page's pointer indicator (ActivePointerTestSupport)
    @_movePointerIndicatorTo? e if aTestIsPlaying()

    # A HOLD'S MENU GOES BEFORE THE MOVE THAT TAKES IT AWAY IS HIT-TESTED. A finger's hold opens the pressed
    # widget's menu by the finger; the move that carries the press past the hold radius puts it away and the
    # drag goes on (_advancePressAndHoldRecognition, the travelling press). That move is the drag's, not the
    # menu's: hit-tested with the menu still standing, it would go to the menu, and the widget the press is
    # about would lose it and be told the pointer had left. The release advances
    # the recognizer before its hit test for the same reason (processPointerUp). Only while the hold's menu
    # stands: the hold armed the stroke, so it scrolls nothing, and noting its travel here instead of after
    # the dispatch changes nothing else.
    @_advancePressAndHoldRecognition()  if @_pressHoldMenu?

    # determine the new mouse-over-list.
    # Spacial multiplexing
    # (search "multiplexing" for the other parts of
    # code where this matters)
    # There are two interpretations of what this
    # list should be:
    #   1) all widgets "pierced through" by the pointer
    #   2) all widgets parents of the topmost widgets under the pointer
    # 2 is what is used in Cuis
    
    topWdgt = @topWdgtUnderPointer()
    # allParentsTopToBottom makes more logical sense but
    # allParentsBottomToTop is cheaper and it all ends up in a set anyways
    mouseOverNew = new Set topWdgt.allParentsBottomToTop()

    @determineGrabs pos, topWdgt, mouseOverNew

    @_dispatchEventsFollowingMouseMove topWdgt, mouseOverNew

    # THE STROKE I LAY REACHES THE POINTER, wherever it has gone, on or off its surface: its next point, in
    # the surface's plane (MarkWdgt.goTo, which ignores a point equal to its last). At each drained move and at
    # no cycle between two, so a replayed stroke is a function of its events.
    @_strokeMark?.goTo @_strokeMark.surfacePlanePointOf @position()

    @_stepStrokeSelection()

  # THE STROKE'S SELECTION FOLLOWS THE POINTER wherever it has gone: its text selects up to the slot
  # nearest the pointer whether or not the pointer is still over it, so a drag past the text's last
  # line selects to its end. Stepped at each drained move of the stroke and at no cycle between two
  # (processPointerMove, which a release that states a new place goes through too): a selection is a
  # fact of the event stream. Only while the press is live: the stroke's facts stand until the next
  # press begins, as its scroll's do, and a pointer moving with no button down extends nothing.
  _stepStrokeSelection: ->
    return unless @mouseButton? and @_strokeSelects and @textToSelectIn?
    @textToSelectIn.extendDragSelection @textToSelectIn.screenPointToMyPlane @position()

  # THE GRAB/DRAG THRESHOLD: has the pressed widget's lift begun, and how far must it be corrected.
  # A pointer is noisy, and a press meant to select or to place a caret must not turn into a drag, so
  # a press lifts nothing until the pointer has travelled grabDragThreshold from where it went down —
  # and what lifts then is the widget under the PRESS, wherever the pointer is by now. The lift is
  # corrected by that travel (the displacement answered here, which grab applies), so the hand
  # carries the widget by the very point the press went down on, not by a point a threshold later.
  #   Answers [waiting, displacement]: waiting is true while nothing may lift yet.
  checkDraggingThreshold: ->
    # A TOUCH PRESS THAT HAS NOT MOVED IS NOT A DRAG, ahead of the carve-out below. A zero-delta
    # move event advances the clocks a live press runs on — the drag-embed dwell, the press-and-hold
    # recognizer — and must not float anything while doing it: a finger holding perfectly still
    # emits exactly such an event to cross its hold window, and picking the pressed widget up there
    # would end the gesture before it was recognised.
    #   Keyed on the STROKE's kind, like every other branch of the grammar. A mouse's zero-delta
    # pressed move CAN still lift — under the instant-grab carve-out below — because for a mouse that
    # move is the first sample of a gesture the pointer walked to its origin before pressing: its grab
    # point and the displacement correction are measured from there, and moving that decision one
    # sample later moves every dragged widget by the sample's own offset (measured: 41 references).
    return [true, undefined] if @pointerType is 'touch' and @mouseDownPosition? and @mouseDownPosition.equals @position()

    if (@mouseDownPosition.distanceTo @position()) < @travelBeforeALiftOf @wdgtToGrab, @pointerType
      return [true,undefined]

    return [false, @position().subtract @mouseDownPosition]

  # HOW FAR A PRESS ON `aWdgt` TRAVELS BEFORE IT LIFTS, in a stroke of `pointerType`: the grab threshold
  # (grabDragThreshold), or nothing at all under the instant-grab carve-out — a mouse's press on a non-editable
  # widget sitting directly on the desktop. The carve-out is a MOUSE-FEEL rule: a mouse is steady, and a desktop
  # widget that lifts on the first pixel of travel feels immediate. A FINGER is noisy by nature, so a touch stroke
  # always takes the threshold: 7 px before a lift begins is imperceptible on glass, while without it a trembling
  # finger could never hold long enough to open anything. Asked for the press in flight (checkDraggingThreshold),
  # and by a program that lifts as a drag lifts, since where the lift begins is where a stand-in comes onto the hand
  # (grab: centred under it; the macro toolkit's script mode, src/macros/CLAUDE.md, "Drive mode").
  travelBeforeALiftOf: (aWdgt, pointerType) ->
    return 0  unless pointerType is 'touch' or aWdgt.parent != world or (!aWdgt.isEditable? or aWdgt.isEditable)
    WorldWdgt.preferencesAndSettings.grabDragThreshold

  # A PERSON IS ABOUT TO LIFT `aWdgt` onto me: I keep where it stands (liftedFrom) now, since the lift may pick it
  # out of a turned holder into a fresh island that stands nowhere (Widget._resolvePickUpFigure), and nothing then
  # says which surface it stood on. Told by a person's two lifts, each before it resolves the figure: a drag's
  # (liftAsADragLifts) and the menu's "Pick up" (Widget.pickUpMenuAction). A program's pickUp tells nothing, and its
  # move is no step. PUBLIC notification.
  noteAboutToLift: (aWdgt) ->
    @liftedFrom = PanelWdgt.standingOf aWdgt  unless @isThisPointerFloatDraggingSomething()
    return

  # IS A PERSON'S LIFT TAKING `aWdgt` OFF `surface`, the lift not over: from the moment it reads where the widget
  # stands (noteAboutToLift) to the drop that ends it? `aWdgt` is the widget or the island turning it. Asked by a
  # surface of a child leaving it, since a widget on me may be put down on it again: a page keeps its proportions
  # while its last widget is on me (StretchablePanelWdgt._reactToChildRemoved), and my drop tells it when the lift is
  # over (_reactToChildLiftEnded). A program's pickUp says nothing of where its widget stood, and is no such lift.
  isLiftingOff: (aWdgt, surface) ->
    @liftedFrom? and @liftedFrom.surface is surface and @liftedFrom.widget is aWdgt._dropPolicyProxy()

  # THE LIFT A FLOAT-DRAG MAKES of `aWdgt` (the root a press met, findRootForGrab), moved by `displacement` (screen)
  # as it comes onto me: a TEMPLATE lifts a copy of itself, picked up from where the template stands (the grab's
  # origin); a widget that detaches when dragged lifts what its switcheroo gives (grabbedWidgetSwitcheroo: itself,
  # or a stand-in, which comes onto me centred), resolved to the figure that comes onto me. Answers what I now carry,
  # or undefined where nothing lifts (a copy refused, the person told why). The drag's own lift, once its stroke
  # means a mouse drag (determineGrabs), and so what a program does to lift a widget as a drag lifts it, keeping where
  # on it the press was made (the macro toolkit's script mode: src/macros/CLAUDE.md, "Drive mode"); the menu's
  # pickUp centres what it lifts instead.
  liftAsADragLifts: (aWdgt, displacement) ->
    if aWdgt.isTemplate
      # a copy refused throws why (Widget.fullCopy), and the template says it beside the hand
      copy = Refusal.saidBy aWdgt, => aWdgt.fullCopy()
      return undefined  unless copy?
      copy.isTemplate = false
      @grab copy, displacement, false, aWdgt.situation()
      return copy
    switched = aWdgt.grabbedWidgetSwitcheroo()
    return undefined  unless switched?
    @noteAboutToLift switched
    # Affine transforms (§6 Phase 4D-2a): PICK-OUT + Bug-F identity-wrapper dissolve. Resolve the FIGURE that comes
    # onto me — reuse the sole-content island, extract a genuine sub-part into a fresh island, or (off any island)
    # the widget UNCHANGED ⇒ byte-identical dormant — then dissolve an identity compensating sugar wrapper so the BARE
    # content grabs. All three steps are _resolvePickUpFigure, SHARED with the menu "Pick up" entry point
    # (pickUpMenuAction) so the two cannot drift; its doc comment carries the full pick-out / dissolve reasoning. The
    # figure is no switcheroo of its own (it is already placed to stay put, then follows the pointer by the
    # displacement — no centre-under-pointer snap): only a stand-in from the switcheroo comes onto me centred.
    figure = switched._resolvePickUpFigure()
    @grab figure, displacement, (switched isnt aWdgt)
    figure

  determineGrabs: (pos, topWdgt, mouseOverNew) ->
    if !@isThisPointerDraggingSomething() and (@mouseButton is "left")
      w = topWdgt.findRootForGrab()

      # if a widget is marked for grabbing, grab it
      if @wdgtToGrab
        
        # Grab/drag threshold, computed ONCE for all three arms below (was duplicated in the
        # two float-drag arms). checkDraggingThreshold is a pure read; the non-float else-arm
        # ignores the result, exactly as before (it never gated on the threshold).
        [skipDragging, displacementDueToGrabDragThreshold] = @checkDraggingThreshold()

        # these first two cases are for float dragging
        # the third case is non-float drag.
        # THE GRAMMAR'S FIRST CONSUMER: the two FLOAT arms are what a mouse drag means — pick the
        # thing up — so they run only while the stroke means a mouse drag. An un-armed finger drag
        # falls through to nothing here and the scroll surface under it takes the gesture instead
        # (ruling I2). The non-float arm below is untouched: reaching it means the press landed on a
        # value control or a handle, which is chrome and arms at the press.
        if @wdgtToGrab.isTemplate or @wdgtToGrab.detachesWhenDragged()
          if skipDragging or !@strokeMeansMouseDrag() then return

          w = @liftAsADragLifts @wdgtToGrab, displacementDueToGrabDragThreshold
          # nothing lifted (a copy refused, and the person told why): nothing to carry, and with nothing left to
          # grab the next move of this press tries nothing again
          unless w?
            @wdgtToGrab = undefined
            return
          # the figure on the hand is the press's grab from now on (the "pointer left its bounds, re-centre"
          # re-grab below reads it); a template's copy leaves the press's grab the template
          @wdgtToGrab = w  unless @wdgtToGrab.isTemplate

        else
          # non-float drags are for things such as sliders
          # and resize handles.
          # you could have the concept of de-noising, but
          # actually it seems nicer to have a "springy"
          # reaction to a slider with some noise.
          # Users don't seem to click on a slider for any other
          # reason than to move it (as opposed to selecting them
          # or picking a position for a cursor), so it's OK.
          previouslyDragged = @nonFloatDraggedWdgt
          @nonFloatDraggedWdgt = @wdgtToGrab
          @_tellPointerStateChanged [previouslyDragged, @nonFloatDraggedWdgt]
          # the drag's anchor, taken once, at this its first sample, in the plane the drag is measured in: every
          # step hands it back (_stepNonFloatDragTo).
          # if we ever will need to compensate for the grab/drag
          # threshold here, just add .subtract displacementDueToGrabDragThreshold
          @nonFloatDragAnchor = @_anchorOfADragBeginningAt pos


        # if the mouse has left its fullBounds, center it
        if w
          fb = w.fullBounds()
          # Affine transforms (§6 4A-2): w.fullBounds() is in w's OWN (virtual) plane, so test it
          # against the pointer mapped INTO that plane — otherwise, for a widget inside a non-identity
          # island, the on-screen pointer sits ON w yet lies outside w's virtual bounds, so this
          # mis-fires and @grabs w onto the hand (yanking it — and its handle — out of the island, which
          # then breaks the plane-mapped resize below). screenPointToMyPlane is identity off any island
          # ⇒ byte-identical (dormant).
          unless fb.containsPoint w.screenPointToMyPlane(pos)
            @_applyExtent @extent().subtract fb.extent().floorDivideBy 2
            @grab w
            @_applyMoveTo pos


    if @isThisPointerNonFloatDraggingSomething()

      # OK so this is an interesting choice. You can avoid
      # this next line and have Fizzygum to behave like OSX where you
      # can scroll on a panel without bringing its window in the
      # foreground. OR you can have the window to automatically
      # pop into the foreground. I'm liking the OSX style
      # so I'm leaving this commented-out, but it's there.
      # TODO this could be a setting somewhere in Fizzygum.
      # @nonFloatDraggedWdgt.bringToForeground()

      @_stepNonFloatDragTo @_pointInDragPlane pos
    

  # A CONTROL'S DRAG IS MINE TO MEASURE (docs/architecture/input-and-gestures.md, "What a drag means"). The widget a
  # press books that does not detach (nonFloatDraggedWdgt) and takes drag steps -- it defines nonFloatDragging: a
  # slider's button, a handle, a divider, a palette -- is handed three things at every step, and reads the pointer
  # nowhere else:
  #   `point`, the pointer in the plane its drag is measured in (_pointInDragPlane);
  #   `anchor`, what a drag beginning where this one began is measured from (_anchorOfADragBeginningAt);
  #   `travel`, the pointer's travel in that plane since the step before, undefined at the drag's first step.
  # So no control maps a pointer or keeps where its drag began, and one that stands in for another (a split button
  # for its divider) names that other's plane and anchor and hands its steps on.

  # THE POINTER, at `screenPoint`, IN THE PLANE THE DRAG I HOLD IS MEASURED IN: the plane the dragged widget names
  # (dragPlane: a divider of an inspector browser names the plane its holder's scroll leaves still, since its own
  # slides under its drag), its own where it names none. Undefined where it names one and stands in none.
  _pointInDragPlane: (screenPoint) ->
    control = @nonFloatDraggedWdgt
    plane = if control.dragPlane? then control.dragPlane() else control
    plane?.screenPointToMyPlane screenPoint

  # THE ANCHOR OF THE DRAG I HOLD, which begins with the pointer at `screenPoint`: what the dragged widget says a
  # drag beginning at that point of its drag plane is measured from (dragAnchorAt), or, where it says nothing, where
  # in it the pointer took hold -- the point less its position, which a step turns back into where the widget would
  # stand following the pointer (`point.subtract anchor`). Undefined where the drag has no plane.
  _anchorOfADragBeginningAt: (screenPoint) ->
    point = @_pointInDragPlane screenPoint
    return undefined  unless point?
    control = @nonFloatDraggedWdgt
    if control.dragAnchorAt? then control.dragAnchorAt point else point.subtract control.position()

  # ONE STEP OF THE DRAG I HOLD, the pointer at `point` in the drag's plane: the dragged widget is handed the point,
  # the drag's anchor and the pointer's travel since the step before. Only while a button is down, only where the
  # drag has a plane, and only a widget that takes drag steps: a press on the bare desktop books the world, which
  # takes none.
  _stepNonFloatDragTo: (point) ->
    return unless point? and @mouseButton
    travel = point.subtract @previousNonFloatDragPoint  if @previousNonFloatDragPoint?
    @previousNonFloatDragPoint = point
    @nonFloatDraggedWdgt.nonFloatDragging?(point, @nonFloatDragAnchor, travel)

  # A DRAG OF `wdgtFarAway` BEGINS AWAY FROM THE POINTER, as if the pointer, at `point` in that widget's drag plane,
  # had taken hold of it by its centre: the widget comes under the pointer at this first step, and follows it from
  # there. A slider asks it for its button at a press on its track (SliderWdgt.pressBegan), handing on the press
  # point it was itself handed, which is in its plane and so in its button's: the point is mapped nowhere here.
  nonFloatDragWdgtFarAwayToHere: (wdgtFarAway, point) ->
    # allParentsTopToBottom makes more logical sense but
    # allParentsBottomToTop is cheaper and it all ends up in a set anyways
    mouseOverNew = new Set wdgtFarAway.allParentsBottomToTop()
    @previousNonFloatDragPoint = wdgtFarAway.center()
    @nonFloatDragAnchor = (new Point wdgtFarAway.width()/2, wdgtFarAway.height()/2).round()
    previouslyDragged = @nonFloatDraggedWdgt
    @nonFloatDraggedWdgt = wdgtFarAway
    @_tellPointerStateChanged [previouslyDragged, wdgtFarAway]
    # the drag's first step: the widget's own nonFloatDragging brings it under the pointer -- a slider's button
    # moves, its slider's value follows, and whatever that value drives (a viewport scrolls)
    @_stepNonFloatDragTo point

    # The teleported widget is now under the (stationary) pointer. Resolve the
    # hoverEntered/hoverExited consequence of that geometry change NOW, while the
    # non-float drag is active, so the widget is recorded in @mouseOverList at the
    # cause: its hover look is my restsOn, read off the over-list as it paints, so
    # the drag's release finds it there and it shows its hover in the cycle that
    # release drains in. Left to the next per-cycle
    # reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges (WorldWdgt.doOneCycle),
    # whether the hover shows at the release or a cycle later would depend on whether
    # a heavy SWCanvas cycle drained the down+up together -- the dpr-2-only flake
    # SystemTest_macroSliderTrackClickMovesButton showed when this was deferred.
    # Resolving it here is cadence/density-independent.
    @_dispatchEventsFollowingMouseMove wdgtFarAway, mouseOverNew

  # The focus-tracking exclusion policy (§5.D): a click/drop must not move the
  # editor focus pointer (world.editorFocusWdgt)
  # when the hit widget OR ANY ANCESTOR opted out via
  # excludedFromEditorFocusTracking. Ancestry matters because the top widget at a
  # click on composed chrome is a LEAF of it -- a paint tool click lands on the
  # button's icon FACE, a toolbar scroll on the scrollbar -- and a self-only
  # check let every such leaf silently steal the focus the press then needed
  # (probed, not assumed). Lives HERE, not on Widget: the pointer owns the
  # focus-tracking policy (widgets declare only the per-class opt-out), and a
  # Widget-level helper would churn the inherited-members inspector list.
  # THE FOCUS A CLICK NAMES: a click on `aWdgt`, a drop of it, a finger's hold on it, or a stroke that selects in
  # it makes it the editor focus -- unless it or an ancestor is editor chrome (_excludedFromEditorFocusTrackingByAncestry
  # below), which names none and leaves the focus where it was. The one seat of that rule, for my four sites (the
  # release's click, a drop, a hold, a selecting stroke) and for a script doing what a click does (the macro toolkit's script
  # mode: src/macros/CLAUDE.md, "Drive mode"). The write itself is the world's one write of the focus,
  # which settles nothing.
  # A PRESS A PROGRAM STANDS IN FOR, made at `place` (the macro toolkit's script mode: src/macros/CLAUDE.md, "Drive
  # mode"): I note where it was made as my own press notes where it lands (processPointerDown), so resting there I
  # tell the widgets under me of no hover move until I move -- the same as after my own click there
  # (_dispatchEventsFollowingMouseMove: a move is sent only where I stand off my last press).
  notePressMadeAt: (place) ->
    @mouseDownPosition = place

  focusAsAClickOn: (aWdgt) ->
    @_settleLayoutsAfter => @_focusAsAClickOnNoSettle aWdgt

  _focusAsAClickOnNoSettle: (aWdgt) ->
    world._setEditorFocusNoSettle aWdgt  unless @_excludedFromEditorFocusTrackingByAncestry aWdgt

  _excludedFromEditorFocusTrackingByAncestry: (aWdgt) ->
    ancestorOrHit = aWdgt
    while ancestorOrHit?
      if ancestorOrHit.excludedFromEditorFocusTracking?()
        return true
      ancestorOrHit = ancestorOrHit.parent
    false

  # Per-cycle hover re-sync for widgets that MOVED under a STATIONARY pointer (pointer MOTION is handled
  # per-event inside _playQueuedEvents; this catches stepping animations, event-driven relayouts, teleports,
  # opens/closes). It runs AFTER @recalculateLayouts() in WorldWdgt.doOneCycle, so it re-derives the
  # widgets-under-pointer set against SETTLED geometry (the same fixed point paint reads). Hover handlers
  # must not make a careless (off-settle) layout push -- self-settling mutations are fine; the end-of-cycle
  # capstone gate enforces this. See docs/archive/hover-resync-after-flush-plan.md.
  reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges: ->
    topWdgt = @topWdgtUnderPointer()
    # allParentsTopToBottom makes more logical sense but
    # allParentsBottomToTop is cheaper and it all ends up in a set anyways
    mouseOverNew = new Set topWdgt.allParentsBottomToTop()
    @_dispatchEventsFollowingMouseMove topWdgt, mouseOverNew, false

  # `topWdgt` is the widget the over-list `mouseOverNew` climbs from, the one its caller hit-tested, so
  # what the tool in reach would land on is read from it with no second hit test. `atDrainedEvent` names
  # the SEAT this dispatch runs from: true at a drained pointer event (the move pipeline and the teleport
  # above), false at the per-cycle re-entry. Only the pressed-move channel reads it — see the note beside
  # the withhold below.
  _dispatchEventsFollowingMouseMove: (topWdgt, mouseOverNew, atDrainedEvent = true) ->

    # NOTHING IS UNDER A POINTER THAT IS NOT THERE. While the glass is empty (no pointer has come to
    # a fresh page or a world just loaded, or a touch stroke ended and none has begun), nothing is
    # entered or moved over and the over-list stays empty: what the hand's corner holds at birth is
    # never hovered, and the per-cycle re-sync cannot undo, a cycle later, the sweep a touch stroke's
    # own end performed. The press machinery at the tail runs either way: a live press cleared the
    # absence at its down, so this can never starve one.
    mouseOverNew = new Set  if @_pointerIsAbsent

    # A LEAVER is told it was left, a JOINER (below) that it was entered. The tooltip of a widget carrying a
    # toolTipMessage is no part of either: it is declared from the list as it stands once replaced
    # (_declareToolTip, below).
    @mouseOverList.forEach (old) =>
      unless mouseOverNew.has old
        old.hoverExited?()

    # THE GRAMMAR'S THIRD CONSUMER (ruling I2): while a touch stroke is UN-ARMED its moves mean
    # scroll and nothing else, so no widget is handed a PRESSED move — this is the site a plot
    # rotation would otherwise consume (a selectable text has armed no selection to extend:
    # its pressBegan asks the same fact and passes such a press on). HOVER moves (no button down)
    # are not this stroke's business and pass through untouched; a mouse or pen stroke always means a
    # mouse drag, so this reads false for them and every dispatch below is exactly what it was. And while I
    # lay a stroke (_strokeMark) its moves are the stroke's: no widget is handed one (processPointerMove
    # hands each to the stroke).
    pressedMovesAreWithheld = @_strokeMark? or (@mouseButton? and not @strokeMeansMouseDrag())

    # A PRESSED MOVE IS AN EVENT'S FACT, NOT A CYCLE'S. The per-cycle re-entry re-dispatches one at
    # whatever position the hand currently holds, so how many a widget receives between two drained
    # events is a count of CYCLES — wall clock, not event time. Every consumer is idempotent at a
    # standing position, so off the harness that costs nothing and a finger holding perfectly still
    # keeps getting its pressed moves. Under a REPLAY it is the difference between two renderings:
    # a cycle landing between the event that ARMS a touch stroke and the next queued move turns one
    # withheld move into a delivered one, and a paint tool lays a dab that another run does not
    # (measured: one 4x4 dab, 1 run in 5). So while a test plays, pressed moves are
    # delivered only at drained events — the same suppression, and the same reason, that
    # _holdDecisionTime applies to the recognizer's between-events check.
    pressedMovesAreEventOnly = (not atDrainedEvent) and aTestIsPlaying()
    pressedMovesFlow = not (pressedMovesAreWithheld or pressedMovesAreEventOnly)

    mouseOverNew.forEach (newWdgt) =>

      # send a move only if the pointer actually moved,
      # otherwise it will fire also when the user
      # simply clicks
      if (!@mouseDownPosition? or !@mouseDownPosition.equals @position())
        # THE TWO MOVE CHANNELS. A move with no button down is a HOVER move and one under a live
        # press is a PRESSED move — two different facts, so two different verbs, and a widget takes
        # only the one it has business with. The button rides the pressed channel as a plain FACT,
        # not as a discriminator between meanings: a paint tool lays paint down under the primary
        # button and previews under any other.
        #   R1 (§6 affine): map per-receiver into newWdgt's plane so a position-reading handler
        # inside a rotated/scaled island lands on the cursor (dormant-safe: identity off any island).
        if not @mouseButton?
          newWdgt.hoverMoved?(newWdgt.screenPointToMyPlane(@position()))
        else if pressedMovesFlow
          newWdgt.pressMoved?(newWdgt.screenPointToMyPlane(@position()), @mouseButton)

      unless @mouseOverList.has newWdgt
        newWdgt.hoverEntered?()

      # autoScrolling support:
      if @isThisPointerFloatDraggingSomething()
        widgetBeingFloatDragged = @children[0]
        # Window payloads never edge-auto-scroll a viewport (spec §12): dragging a window across a
        # big panel must not scroll it — the mouse wheel is the explicit, first-class way to reach an
        # off-view insertion point mid-drag (§6.1). Plain payloads keep edge-auto-scroll. (Was
        # `wantsToBeDropped()` — the old internal/external gate; the flip to the payload-class capability
        # is the drag-embed rule change, and it also drops the BinOpenerWdgt special-case here.)
        # §6 4D-2b: a tilted WINDOW rides the hand as a sugar wrapper, so classify through the payload-policy
        # proxy — a rotated window must not edge-auto-scroll either. The GEOMETRY arg below keeps the figure.
        if not widgetBeingFloatDragged._dropPolicyProxy().requiresDeliberateEmbedding()
          # a viewport decides whether to auto-scroll for the dragged widget near its edge
          # (instead of an inline `newWdgt instanceof ViewportWdgt` check + the
          # wantsDropOfChild / edge / start logic here). (type-test-elimination campaign)
          newWdgt.maybeStartAutoScrollForDraggedWidget? widgetBeingFloatDragged, @position()

    # the hover hooks above read the OLD list (restsOn answers as it stood); once it is replaced, only
    # the widgets that left or joined have answers that moved -- none at all when the per-cycle re-sync
    # finds the same widgets in its fresh list -- unless whether I drag something flipped since my last
    # dispatch (a drop, a grab, a non-float drag begun or ended), which every widget I am over may read:
    # then all of them are told. This runs at least once a cycle (the per-cycle re-sync), before paint.
    overListBefore = @mouseOverList
    @mouseOverList = mouseOverNew
    draggingNow = @isThisPointerDraggingSomething()
    toTell = @_membersOfOnlyOneOf overListBefore, mouseOverNew
    toTell = toTell.concat Array.from mouseOverNew  unless draggingNow is @_draggingAtLastDispatch
    @_draggingAtLastDispatch = draggingNow
    @_tellPointerStateChanged toTell

    # where the tool in reach would land, shown or cleared from the widget the list climbs from, before paint
    @_showTheToolInReach pressedMovesFlow, topWdgt

    # the tooltip the pointer's rest has earned, declared or not from the list as it now stands, on this seat for
    # the hold's reason below: a pointer that travels and one that rests perfectly still are both seen here
    @_declareToolTip atDrainedEvent

    # drag-embed dwell state machine (spec §6): resolve candidate + arm, declare the visuals. Runs per
    # move AND per cycle (via the hover re-sync), so a moving drag and a stationary hold both update.
    if @isThisPointerFloatDraggingSomething()
      @_updateDragEmbedStateMachine()
    else if @_dragEmbedOutlinedWdgt? or @dragEmbedDockBand? or world.dragEmbedDockBandDeclared? or
     world.dragEmbedChargeRingDeclared? or world.dragEmbedLabelDeclared? or world.dragEmbedLockBadgeDeclared?
      # a drag ended some other way than drop() — clean up. The test names every record that can
      # stand after a drag: the outlined widget, the dock band (my record and the world's
      # declaration), and the world's charging ring, armed label and lock badge. The candidate, the
      # reluctant cue and the armed flag never stand without one of them, and the linger clock is
      # re-anchored by the next drag's first candidate.
      @_endDragEmbedInteraction()

    # press-and-hold recognizer, on the same seat and for the same reason: a finger that travels and
    # one that holds perfectly still must both be advanced, and only this method sees both.
    @_advancePressAndHoldRecognition atDrainedEvent
