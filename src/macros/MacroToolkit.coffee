# MacroToolkit — the framework-side support for high-level "macro" SystemTests,
# lifted out of WorldWdgt so the macro machinery has a cohesive, documented home.
# A plain collaborator the world delegates to: the world HAS-A one, reachable as world.macroToolkit
# (created in the WorldWdgt constructor, guarded by `if MacroToolkit?` so a
# build that does not ship the `harness` part, which owns src/macros, simply has none).
#
# It hosts four layers, told apart by naming convention (see src/macros/CLAUDE.md):
#   L1 input primitives   — syntheticEvents…_InputEvents / expoOut: push timed raw
#                           events onto world.inputEventsQueue.
#   L2 locators & actions  — …_InputEvents: read the live widget tree, compose L1.
#   L3 macro verbs         — standardMacroSubroutines(): reusable …_InputEvents_Macro
#                           generator SOURCE strings a test's main macro calls by name.
#   L4 driver + state      — the per-cycle pump (progressOnMacroSteps, installed by
#                           Macro._addHeaderCode at start) + the macro-step gates/fields.
#
# Across L1 and L2 runs the AIM CHECK: every verb that knows the widget it aims at verifies that its
# press lands on that widget. The verb sets @pendingAimExpectation (_aimingAt); every press the
# toolkit queues goes through one funnel (_queuePress), which queues an AimCheckInputEvent right
# before the first press that finds an expectation pending; the check runs when the queue DRAINS,
# against the world the press meets, and fails the test on a miss (verifyPressLanding). A macro states
# the expectation itself with pressMustLandOn wherever no verb can.
#
# Authoring rule: a running macro has `@` = this MacroToolkit instance, so in these
# methods (and in macro source strings) `@x` is a MacroToolkit helper/field while
# `world.x` is the live world (world.add, world.inputEventsQueue, world.hand,
# world.topWdgtSuchThat, world.automator…). Full guide: src/macros/CLAUDE.md.

class MacroToolkit

  msSinceLastExecutedMacroStep: undefined
  aMacroIsRunning: undefined
  returnFromLastMacroStep: undefined
  # the answer a yielded promise holds the macro for, `{settled, value, rejected, reason}`, until the step after
  # it takes it (_awaitTheAnswerOf); undefined while no promise holds the macro
  heldAnswer: undefined
  # the running macro's generator; created at the macro's first pump by the pump header in
  # Macro._addHeaderCode, which clears it (undefined) once the generator is done — so between
  # macros it is undefined, and Macro.start clears it again for the one it starts.
  macroGenerator: undefined

  # False-double-click guard state (see guardedClickStart). The most recent scheduled
  # CLICK gesture's last-release ABSOLUTE virtual time + the pointer position it landed
  # on; and currentPointerTarget = the last scheduled move's destination (= where the
  # next click lands). Used so two distinct same-spot single clicks can be pushed past
  # the hand's 300ms EVENT-TIME double-click window, now that fast-test recognition is ungated.
  # undefined until the first move/click of a macro (fresh per test — ResetWorld rebuilds the
  # toolkit).
  lastClickGestureUpTime: undefined
  lastClickGesturePosition: undefined
  # The same, for the last Cmd click BY SCRIPT (_clickByScript): the hand sees no click of a script's (its multi-click
  # recognizers are told nothing), so a plain one leaves the record above as it was, but a Cmd click that acts arms the
  # hand's record of the gesture that acted (ActivePointerWdgt.noteClickActsForItsGesture), which consumes a later
  # click within its window at that spot. Kept beside the record above, never in its place: the hand holds both.
  lastCmdClickByScriptTime: undefined
  lastCmdClickByScriptPosition: undefined
  currentPointerTarget: undefined

  # FINGER MODE ONLY: the absolute time at which the press a right-button down translated into
  # (a press-and-hold) crosses pressAndHoldMs, so the matching up can wait for it. undefined
  # between such a press and its release, and again after it.
  pendingTouchHoldCrossedTime: undefined

  # FINGER MODE ONLY: the pop-up watermark taken when the last press-and-hold was SCHEDULED — what
  # tells the menu that hold opened from one that was already standing (see
  # getMostRecentlyOpenedMenu). undefined until a hold is scheduled.
  popUpIdWhenHoldScheduled: undefined

  # THE AIM THE NEXT PRESS MUST MEET: { receiver, setBy, receiverTakesTheScroll, strokeDirection } —
  # the widget the next press the toolkit queues must land on (on it, or on any widget inside it; the
  # world means the bare desktop), the verb or declaration that set it, for the failure message,
  # whether the press must also start a scroll the receiver takes ITSELF (a verb naming a scroller,
  # see verifyPressLanding), and the screen direction that press's stroke will travel where the verb
  # knows it (a wheel turned into a drag), which is what decides the pane a finger's drag latches.
  # Set by an aiming verb
  # (_aimingAt) or by a macro's own declaration (pressMustLandOn); consumed — cleared — by the first
  # press queued while it is pending (_queuePress). undefined whenever no press is expected to meet
  # anything in particular.
  pendingAimExpectation: undefined

  # FINGER MODE ONLY: THE REST OF A TRANSLATED WHEEL, still to be swiped — { pane, aim, park,
  # remaining, swipesLeft }: the pane the gesture means, the screen point the verb aimed at, where the
  # pointer stays parked, the drag vector not yet delivered, and how many more swipes the bound
  # allows. Each swipe is queued only once everything before it has DRAINED (_deliverHeldSwipe),
  # because the world a later swipe presses is the one the earlier swipes leave: one that scrolled an
  # enclosing pane moved this pane on the screen. undefined whenever no wheel is part-way through.
  heldSwipes: undefined

  # true while _queueNextSwipe queues a swipe's own events — the only pushes allowed while swipes are
  # held (queueInputEvent)
  queueingHeldSwipe: false

  # ─── THE MACRO INPUT CLOCK ──────────────────────────────────────────────────
  # While a macro plays, the time its events carry comes from the macro's own SCHEDULE, never from the
  # cycle a wait happened to end in: the gesture's own scheduled span, plus exactly N for a `yield N`,
  # plus @stepGapMs for "looked at the world, then acted" (a drain, a screenshot, a bare yield). So a hold
  # an event-time recognizer measures across two steps (the drag-embed dwell, a finger's press-and-hold)
  # is what the macro wrote, under any load (docs/archive/macro-input-clock-plan.md §4.1).
  # Two quantities. STEP TIME, B (stepTimeNow): every event a step queues is stamped from it, constant
  # within a step, moved only at a step boundary (_snapInputClockAfter). DUE TIME, D (inputClockNow):
  # the drain delivers an event once its time is ≤ D, and D = A + (wall now − W) from an anchor (A, W),
  # so between anchors it runs with real time and a gesture still drains over its own span of real
  # frames, as the per-verb floors need. The anchor moves only at a boundary that finds the queue EMPTY,
  # to D = B; with events still queued it stays, and B, past everything queued, keeps the new step
  # behind them. A cycle whose drain HELD a due event (InputEvent.waitsBeforeProcessing) does not move D
  # at all (noteInputHeld, _freezeDueClockOverAHeldCycle), so nothing behind a held release comes due in
  # a burst. The clock lives from the pump's first tick (_startInputClock) to the tick the macro ends, once
  # its queue has drained (_endMacroOnceDrained), and it never touches WorldWdgt.dateOfCurrentCycleStart:
  # stepping, the knob slide, the seconds source and the clock widget keep their wall clock.
  inputClockLive: false
  # B: the base every event of the current step is stamped from
  inputClockStepTime: undefined
  # A and W: the due time D was anchored at, and the wall time it was anchored at
  inputClockDueAnchor: undefined
  inputClockDueAnchorWall: undefined
  # the latest time put on the queue while the clock lives, after the speed compression; undefined
  # until the first
  inputClockLastQueued: undefined
  # the wall time of a cycle whose drain held a due event (noteInputHeld); undefined otherwise
  inputClockHeldAtWall: undefined

  # every macro's clock starts at this time: a FIXED epoch, so absolute event times are a pure function of
  # the schedule too, and a time a macro stamps from a wall clock (~1.8e12) is told apart at once
  @inputClockEpochMs: 1000000
  # the event time a step that only LOOKED at the world (a drain, a screenshot, a bare yield) puts between
  # the last event queued and its own first: one 60 Hz frame. At least 1, always: FrameBarWdgt tells one
  # click from the next by an EQUAL stamp, so two steps' events never share one
  @stepGapMs: 16
  # the farthest from the step's time a stamp may stand, a day: every schedule a macro writes lies within it
  # (the farthest back, a drag stamped a minute ago to be due at once), and a wall-clock stamp, ~1.8e12
  # against the epoch's 1e6, lies decades beyond it (_queueInputEvent refuses it)
  @wallClockStampToleranceMs: 86400000

  # ─── Global playback SPEED ──────────────────────────────────────────────────
  # ONE global, three-level speed control the macro EVENT GENERATORS honour.
  # Set once at boot from ?speed=normal|fast|fastest (parsed in
  # src/boot/globalFunctions.coffee → window.FIZZYGUM_MACRO_SPEED); browser
  # default "normal" (watchable), the headless runner requests "fastest".
  #
  # There are TWO independent axes (do not conflate — see src/macros/CLAUDE.md):
  #   • SPAN  = a verb's gesture `milliseconds` × spanFactor. Because synthetic
  #     events drain over ~their timestamp span of REAL wall-clock (the input clock's
  #     due time runs with real time between a macro's steps; see inputClockNow), span is the
  #     ONLY real speed lever — compressing it is what makes a headless sweep fast. A DRAG is outside it:
  #     it is played in one span at every speed (@dragFloorMs).
  #   • COUNT = events-per-millisecond → intra-gesture path smoothness / sampling
  #     fidelity. Thinning count is PATH-RISKY (a drag that must pass over a drop
  #     target, a hover-highlight along a path, the auto-scroll edge band can be
  #     skipped), so path-dependent verbs floor their own count.
  # Non-scaled timings (the real-time settle channel) live OUTSIDE this: a numeric
  # `yield N` in a macro waits at least N ms of real wall-clock, advances the macro's
  # event time by exactly N, and reads no speed level; readyForMacroScreenshot gates on
  # atlas/momentum settle — both unaffected.
  # The default level when ?speed= is absent/invalid. The EFFECTIVE level is
  # resolved lazily (see @currentSpeed) — deliberately NOT in a static value
  # initializer, so nothing but a plain literal runs at class-definition time.
  @defaultSpeed: "normal"

  # spanFactor per level — multiplies EVERY gesture's time-offset from the cycle
  # start (→ wall-clock speed; applied at the single push chokepoint queueInputEvent).
  # "normal" = 1.0 plays every gesture but a drag in the span its verb was asked for. COUNT
  # (intra-gesture path sampling) is deliberately NOT thinned: it stays full at
  # every level, so the deduped pixel SET a gesture emits is speed-INVARIANT and
  # only the timestamps (hence drain rate) change. That invariance is what lets ONE
  # set of committed references pass at all three speeds.
  @spanFactors:
    normal:  1.0
    fast:    0.3
    fastest: 0.03

  # NON-scaled guard window, comfortably wider than the hand's 300ms EVENT-TIME double-click
  # recognition window (the forget gate in ActivePointerWdgt.processPointerUp). Two distinct
  # same-spot click gestures are spaced at least this far apart so they never fold into a
  # false double-click.
  @clickGuardWindowMs: 350

  # THE SPAN OF A DRAG, NON-scaled: a press-drag-release's drag, a leg of a carry and a finger's translated
  # drag are each played in this much real time at EVERY speed, so the speed lever does not reach inside a
  # drag and its events stand the same distance apart at all three. Two readers need it.
  #   It is a FLOOR for the handlers that sample the hand once per FRAME (ViewportWdgt's scroll-on-drag;
  # drag-enter/leave on drop targets): a drag whose compressed span drained in under two frames would
  # mis-scroll or skip its target.
  #   It is a CEILING under a RECOGNITION window, the drag-embed dwell (ActivePointerWdgt.
  # _updateDragEmbedStateMachine: a frame held within grabDragThreshold of one point for dwellToArmMs of
  # EVENT time over a container or a dock band ARMS, and its release nests or docks it). A drag's eased
  # path creeps to its end, so the last pixels of a one-second drag are a rest longer than the dwell: a
  # window's plain drag armed at `normal` and at no faster speed. From its lift to its release a drag now
  # lasts this span and the release's gap (100 ms at most under a mouse, @holdWindowMarginMs under a
  # finger), under the dwell whatever its path. A carry that MEANS to arm holds by a step of its own
  # (dropAfterHoldingStill_InputEvents, dwellDragWindowByTitleToEmbed_InputEvents_Macro).
  #   What a verb's `milliseconds` still says of a mouse's drag is how finely its path is sampled (one
  # sample per millisecond asked: the event path and its dedup are that span's, so the gesture's RESULT is
  # the committed reference's at every speed); a finger's path is sampled over this span. Plain moves and
  # clicks are not held to it.
  @dragFloorMs: 300

  # NON-scaled FLOOR on a single click's HOLD (down→up). A click's down and up must land
  # in DIFFERENT world cycles so a per-cycle re-check runs WHILE the button is held — some
  # widgets read that mid-press frame (e.g. a SliderWdgt track-click jumps its button
  # under the pointer, and the hover highlight is resolved on a held-button frame; with no
  # such frame the button highlights spuriously after release). At normal a click already
  # holds 100ms; this only floors the COMPRESSED hold at fast/fastest. Timing only — the
  # click's effect is unchanged, so no reference moves.
  @clickHoldFloorMs: 100

  # NON-scaled SLACK a finger's press-and-hold schedules past pressAndHoldMs before it counts on
  # the hold having fired, and again before the release that follows it. The hold window is a
  # RECOGNITION window, exactly like the multi-click one @clickGuardWindowMs guards, so the speed
  # lever must not compress it: a window that shrank with the gesture would be recognised at one
  # speed and not another. The recognizer decides on each event's OWN time, so the slack only has
  # to make the crossing unambiguous.
  @holdWindowMarginMs: 60

  # A finger's scroll has a REACH a wheel notch does not: one swipe cannot travel further than the
  # pane it is inside. A translated wheel therefore delivers a long scroll in successive swipes, each
  # queued once the one before it has drained and aimed at the pane as it shows then,
  # `scrollSwipeMarginPx` clear of the pane's edges (so every sample is inside the box the pane
  # samples), and `maxScrollSwipes` bounds them — a request no number of swipes can satisfy has hit
  # the content's end, and each swipe past it latches whatever pane around can still move.
  @maxScrollSwipes: 12
  @scrollSwipeMarginPx: 2

  # THE MODIFIER KEYS BY THE NAMES A TEST WRITES, each the flag it sets on an input event (_keysHeldNamed,
  # the one reader). Two spellings name Ctrl and two name Meta, the key a Mac's keyboard calls Cmd.
  @modifierFlagsByName:
    Shift: "shiftKey"
    Ctrl: "ctrlKey"
    Control: "ctrlKey"
    Alt: "altKey"
    Meta: "metaKey"
    Cmd: "metaKey"

  # The active speed level (a key of @spanFactors). Read LAZILY from
  # window.FIZZYGUM_MACRO_SPEED (set at boot from ?speed=), validated against
  # @spanFactors, falling back to @defaultSpeed — so an absent/invalid value is
  # "normal" and a console tweak to the global also takes effect.
  @currentSpeed: ->
    requested = window.FIZZYGUM_MACRO_SPEED
    if requested? and MacroToolkit.spanFactors[requested]? then requested else MacroToolkit.defaultSpeed

  # The active spanFactor (falls back to normal=1.0 for an unknown level).
  spanFactor: ->
    MacroToolkit.spanFactors[MacroToolkit.currentSpeed()] ? 1.0

  # ─── The run's POINTER KIND ─────────────────────────────────────────────────
  # ONE global saying which DEVICE is driving this run's macros — set once at boot from
  # ?pointer=mouse|finger (src/boot/globalFunctions.coffee) and read LAZILY here, exactly as
  # @currentSpeed reads ?speed=, so an absent or unknown value is "mouse" and a console tweak
  # to the global takes effect.
  #   The kind does NOT change a single verb NAME, and no macro source mentions it: a verb's
  # name states the user's INTENT ("click this", "open this widget's menu", "drag this there",
  # "scroll this pane"), and under a finger the verb's BODY produces the touch gesture that
  # carries the same intent — a tap for a click, a press-and-hold for a right-click, a drag for
  # a wheel, nothing at all for a hover (a finger has none). That is why the whole committed
  # corpus replays under either device with no per-test edit.
  #   A finger run's pixels legitimately DIFFER from a mouse run's (no hover highlights, hold
  # menus where right-click menus were), so finger runs match references on their own directory
  # axis — see Fizzygum-tests/CLAUDE.md's reference-image layout.
  @pointerKinds: ["mouse", "finger"]
  @defaultPointerKind: "mouse"

  @currentPointerKind: ->
    requested = window.FIZZYGUM_POINTER_KIND
    if requested? and (requested in MacroToolkit.pointerKinds) then requested else MacroToolkit.defaultPointerKind

  # Is a FINGER driving this run? The one predicate every translating verb below asks.
  fingerMode: ->
    MacroToolkit.currentPointerKind() is "finger"

  # ─── The run's DRIVE MODE ───────────────────────────────────────────────────
  # ONE global saying HOW this run's macros act on the world — set once at boot from
  # ?drive=events|script (src/boot/globalFunctions.coffee) and read LAZILY here, as @currentPointerKind
  # reads ?pointer=, so an absent or unknown value is "events": every path the suite has always taken.
  # Asked by the step verb (beginStep) and the account (_openDriveAccount).
  #   "script" replays the same tests by PUBLIC METHOD: a test's steps (step_Macro) and the intent verbs
  # carry a script body beside their gesture, and under "script" that body runs. Unlike the pointer kind,
  # the mode is held to the SAME reference pictures, so a script body must leave the world its gesture
  # leaves (src/macros/CLAUDE.md, "Drive mode"; the design: docs/archive/two-mode-tests-plan.md).
  @driveModes: ["events", "script"]
  @defaultDriveMode: "events"

  @currentDriveMode: ->
    requested = window.FIZZYGUM_DRIVE_MODE
    if requested? and (requested in MacroToolkit.driveModes) then requested else MacroToolkit.defaultDriveMode

  # THE DRIVE ACCOUNT of the macro playing in script mode (undefined in events mode): what its steps ran,
  # and every ACT it queued as input (_noteActQueued) — the conversion's progress, read by the harness at the
  # test's end (driveAccountSummary).
  driveAccount: undefined
  # while a step runs the gesture it keeps in script mode, the reason it gives (beginStep): the funnel counts the
  # acts queued meanwhile as KEPT, not unconverted
  keptGestureReason: undefined

  # Opened at the macro's first tick, beside the input clock (Macro._addHeaderCode).
  _openDriveAccount: ->
    @keptGestureReason = undefined
    @driveAccount = undefined
    return unless MacroToolkit.currentDriveMode() is "script"
    @driveAccount = { steps: 0, scriptSteps: 0, keptSteps: 0, keptActs: 0, unconvertedActs: 0, actions: 0 }

  # AN ACT WAS QUEUED — what a person does to the world through input, `act` its words: counted at the one funnel
  # every event a macro queues goes through (_queueInputEvent), by the event's own answer (InputEvent.asAnAct): a
  # press (a mouse's, a finger's, a translated wheel's swipe), a wheel notch, a key going down (the Shift before a
  # capital too), a clipboard command. In script mode it is KEPT when queued while a gesture is kept (keptGestureReason:
  # a step running its events body, a verb keeping its gesture), UNCONVERTED otherwise: a raw gesture no step and no
  # verb has a script body for. The first unconverted act is named for the harness's DRIVE_UNCONVERTED
  # (driveUnconvertedSummary): which act of the test it was, what it was, the step it came in or after. Moves and
  # releases are not acts: a buttonless move is the pointer coming to rest, and the rest belong to their press.
  _noteActQueued: (act) ->
    account = @driveAccount
    return unless account?
    if @keptGestureReason?
      account.keptActs++
      return
    account.unconvertedActs++
    account.firstUnconverted ?= "act " + (account.keptActs + account.unconvertedActs) + " of the test, " + act + ", " +
      (if account.currentStep? then "in the step \"" + account.currentStep + "\"" else if account.lastStep? then "after the step \"" + account.lastStep + "\"" else "before any step")

  # A STEP BEGINS (the step verb, standardMacroSubroutines): a step has an events body, a script body, or both, and one with a single body
  # says why (`why:`) — refused by name otherwise (_refuseAStepWithoutItsBodies), so the reason is written where the
  # step is. Answers which body runs: this mode's, else the only one there is; in script mode a step running its
  # gesture holds its reason while that gesture queues.
  beginStep: (what, bodies) ->
    @_refuseAStepWithoutItsBodies what, bodies
    mode = MacroToolkit.currentDriveMode()
    ran = if bodies[mode]? then mode else (if bodies.events? then "events" else "script")
    if @driveAccount?
      @driveAccount.steps++
      @driveAccount.currentStep = what
      if ran is "script" then @driveAccount.scriptSteps++ else @driveAccount.keptSteps++
      @keptGestureReason = bodies.why  if ran is "events"
    ran

  # A step names at least one body, and a step with one body says why it has no other — both refused by name, in
  # either mode, so a step written wrong fails the run that plays it whatever its mode.
  _refuseAStepWithoutItsBodies: (what, bodies) ->
    unless bodies? and (bodies.events? or bodies.script?)
      throw new Error "STEP WITHOUT A BODY: the step \"" + what + "\" has neither an events body nor a script body"
    unless (bodies.events? and bodies.script?) or (typeof bodies.why is "string" and bodies.why.trim().length > 0)
      throw new Error "STEP WITHOUT WHY: the step \"" + what + "\" has one body and no why — say why the other mode cannot do it"

  # A STEP ENDS: the acts queued from here on are no longer its gesture's.
  endStep: ->
    @keptGestureReason = undefined
    if @driveAccount?
      @driveAccount.lastStep = @driveAccount.currentStep
      @driveAccount.currentStep = undefined

  # The account as one line for the harness to print at the test's end (undefined in events mode).
  driveAccountSummary: ->
    a = @driveAccount
    return undefined unless a?
    "steps=" + a.steps + " script=" + a.scriptSteps + " kept=" + a.keptSteps + " keptActs=" + a.keptActs + " unconvertedActs=" + a.unconvertedActs + " actions=" + a.actions

  # THE UNCONVERTED ACTS as one line, for the gate the harness makes of them at the test's end (DRIVE_UNCONVERTED):
  # how many, the first, and the two ways to say it. Undefined where there are none, and in events mode.
  driveUnconvertedSummary: ->
    a = @driveAccount
    return undefined unless a?.unconvertedActs > 0
    a.unconvertedActs + (if a.unconvertedActs is 1 then " act" else " acts") + " queued as input outside any kept " +
      "gesture and any verb with a script body; the first is " + a.firstUnconverted + ". Say it by a verb with a script " +
      "body, or keep it in a step whose why names what the test reads mid-gesture (src/macros/CLAUDE.md, \"Drive mode\")"

  # WHETHER THIS RUN DRIVES BY SCRIPT where a verb has a script branch (src/macros/CLAUDE.md, "Drive mode"): a verb
  # does its intent by public method then, as a step's script body does, under the same four rules. Not while a
  # gesture is being kept (a step's, or a verb's, keptGestureReason): a verb inside a kept gesture is part of it.
  _drivesByScript: ->
    MacroToolkit.currentDriveMode() is "script" and not @keptGestureReason?

  # QUEUE A SCRIPT'S ACTION behind everything queued so far — the pointer's arrival at the control its gesture would
  # press — at the time that press would land (the latest time queued, else the step's own), unscaled: it drains in
  # order, like any press, and runs at event time (ScriptActionInputEvent). Counted in the account as an ACTION. An
  # action that stands for the press its gesture makes at `opts.at` consumes an aim waiting for that press (a verb's
  # _aimingAt, the macro's own pressMustLandOn) as the press would consume it: its check is queued right before the
  # action and judges the world at that point as it finds it then; one standing for no press (a key's, a release's)
  # consumes none. `opts.waitsWhile`, where given, is the wait the gesture's own event would make
  # (ScriptActionInputEvent.waitsWhile): a drop's action waits as a release does. `opts.afterMs` stands the action that
  # much EVENT time later, unscaled, as a numeric `yield` stands the step after it: a gesture's linger before its
  # release (a dwell's), a click's hold before it. Answers the event time the action stands at.
  _queueScriptAction: (action, opts = {}) ->
    place = opts.at
    time = @stepTimeNow()
    time = Math.max time, @inputClockLastQueued  if @inputClockLastQueued?
    time += opts.afterMs ? 0
    if place?
      pressStandIn = { time: time, worldX: (Math.round place.x), worldY: (Math.round place.y), pointerType: (if @fingerMode() then "touch" else "mouse") }
      @_queueTheWaitingAimCheckBefore pressStandIn, true
    @driveAccount.actions++  if @driveAccount?
    @_queueInputEvent (new ScriptActionInputEvent action, time, opts.waitsWhile), true
    time

  # A VERB'S SCRIPT BRANCH KEEPING ITS GESTURE, for a reason it states (an effect of the press no call reproduces),
  # refused by name without one: the acts `gesture` queues count as KEPT, as a step's kept gesture's do, and the outer
  # reason (a step's own, or none) is back after. A gesture that YIELDS (an L3 verb's, a linger in it) answers a
  # generator, kept while it runs: each resumption plays under the reason, the outer back between them, so what the
  # pump queues while the gesture waits is never taken for its acts. Answers what the gesture answers, a generator
  # for the verb to run through (`yield from`).
  _keepingTheGesture: (why, gesture) ->
    unless typeof why is "string" and why.trim().length > 0
      throw new Error "KEPT GESTURE WITHOUT WHY: a verb keeps its gesture in script mode only for a reason it states"
    played = @_underTheKeptReason why, gesture
    return played  unless played? and typeof played.next is "function"
    kept =
      next: (value) => @_underTheKeptReason why, -> played.next value
      "throw": (error) => @_underTheKeptReason why, -> played.throw error
      "return": (value) -> played.return value
    kept[Symbol.iterator] = -> kept
    kept

  # `play` run with `why` as the reason a gesture is kept, the outer reason back after.
  _underTheKeptReason: (why, play) ->
    outerReason = @keptGestureReason
    @keptGestureReason = why
    try
      play()
    finally
      @keptGestureReason = outerReason

  # A LEFT CLICK BY SCRIPT on `target` (src/macros/CLAUDE.md, "Drive mode"): the pointer comes to rest where the
  # gesture's press lands (rule 2), then, in the queue behind it (rule 3), what the click does there, through the
  # pointer's own methods (rule 4): the press's effects (_whatAPressDoesAt) and its climb's raise, the release's
  # (_whatAReleaseDoesFirst, then the focus the click names, ActivePointerWdgt.focusAsAClickOn), then `act` — handed
  # the widget the press meets — and last the release's own last step, putting away the menus the click leaves
  # (cleanupMenuWdgts). Checked as the press is: the aim the verb sets is consumed by the action
  # (_queueScriptAction). Only for a click whose press climb does nothing but raise (a window's chrome, a menu's
  # rows and title): a press on a text starts an edit, one on a palette picks, and those are not this. With
  # `secondary: true` it is a right click: a secondary press makes no climb, so nothing rises. `pressDoes:` is what a
  # press that STOPS where it lands does in place of the raise, handed the widget it meets (a palette's pick: its
  # press is the pick, and the climb ends there). `at:` is the screen
  # point the gesture's press lands on where that is not `target`'s own press point (a list row aimed inside the
  # slice of it that shows). A Cmd click by script is remembered for the spacing guard (guardedClickStart): the hand
  # keeps a record of a click that acted with Cmd held (ActivePointerWdgt.noteClickActsForItsGesture), so a gesture
  # the macro means as a new one at that spot stands past the hand's window from it. A plain one is not: the hand's
  # multi-click recognizers see no click by script, so the gesture before it stays the one to stand clear of.
  _clickByScript: (target, setBy, act, opts = {}) ->
    # public-call-sanctioned: the pointer's rest is the L1 move primitive syntheticEventsMouseMove_InputEvents, a
    # buttonless move queued like a gesture's own (no core of its own: it IS the event synthesis).
    place = opts.at ? @_screenPointOfTarget target
    @_aimingAt target, setBy, =>
      @syntheticEventsMouseMove_InputEvents place
      clickedAt = @_queueScriptAction (=>
        pressed = @_whatAPressDoesAt place
        if opts.pressDoes?
          opts.pressDoes pressed
        else
          pressed.bringToForeground()  unless opts.secondary
        @_whatAReleaseDoesFirst()
        # settling-call-sanctioned: a script's click, drained as its own queued event (ScriptActionInputEvent) at
        # event time, outside any settle or pass: the focus the click names, through the pointer's own funnel
        world.hand.focusAsAClickOn pressed
        act pressed
        world.hand.cleanupMenuWdgts pressed
      ), at: place
      if (@_keysHeldNamed opts.keys ? "").metaKey
        @lastCmdClickByScriptTime = clickedAt
        @lastCmdClickByScriptPosition = place

  # WHAT A PRESS AT `place` DOES BEFORE ITS RECEIVER HEARS OF IT (ActivePointerWdgt.processPointerDown), answering the
  # widget it meets: the pointer notes where the press was made (so, resting there, it tells what comes under it of no
  # hover move, as after its own click: ActivePointerWdgt.notePressMadeAt), the tooltip goes and the stay it was the
  # tip of is spent (ActivePointerWdgt.spendToolTipStay), temporary handles it
  # does not act on are put away, an edit it is not part of ends, and pop-ups it lands outside of close (fresh ones
  # too) unless it lands in a menu. A stroke's press acts on the surface it lays on, `opts.strokeSurface`, never on
  # the widget it meets, so an edit ends unless it is of that surface, as the hand's press asks
  # (ActivePointerWdgt.processPointerDown, its climb's surface).
  _whatAPressDoesAt: (place, opts = {}) ->
    pressed = world.hand.topWdgtUnderPointer place
    world.hand.notePressMadeAt place.round()
    world.hand.spendToolTipStay()
    world.hand.destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem pressed
    world.hand.stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere opts.strokeSurface ? pressed
    world.hand.cleanupMenuWdgts pressed, alsoKillFreshMenus: true  unless pressed.enclosingFrame()?.isMenu?()
    pressed

  # WHAT A RELEASE DOES FIRST (ActivePointerWdgt.processPointerUp): the tooltip goes, the stay it was the tip of
  # spent (a stay begun since the press too), and the pop-ups built since the press stop being fresh, so what the
  # click opens is what getMostRecentlyOpenedMenu answers next.
  _whatAReleaseDoesFirst: ->
    world.hand.spendToolTipStay()
    world.freshlyCreatedPopUps.clear()

  # A CLICK ON A CONTROL BY SCRIPT (a button, a toggle, a menu's or a list's row, a pop-up's title): `gesture` in
  # events mode; in script mode _clickByScript, its act the click itself handed to the widget the press meets, which
  # climbs as the release's does (a row's label escalates it to the row: the plan's §9, a control's public
  # activation, as a DOM click() is). Kept under a finger, which places the hand only by touching: what a click opens
  # may stand at the hand. `opts.at` states where the press lands (_clickByScript); `opts.clicks` how many clicks the
  # gesture makes (a double, a triple); `opts.keys` the keys held through every one of them (_keysHeldNamed's words:
  # "Shift", "Meta"), handed with each click as its event carries them. A Cmd click of several keeps its gesture: a
  # click that acts with Cmd held (it opens what it names apart) consumes its gesture's later clicks by the hand's
  # own record of that gesture (ActivePointerWdgt.noteClickActsForItsGesture), which no public method reads.
  _clickOnAControl: (target, setBy, gesture, opts = {}) ->
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "a finger places the hand only by touching, and what a click opens may stand at the hand", gesture  if @fingerMode()
    clicks = opts.clicks ? 1
    held = @_keysHeldNamed opts.keys ? ""
    return @_keepingTheGesture "a Cmd click that acts consumes its gesture's later clicks by the hand's own record of it, which no public method reads", gesture  if held.metaKey and clicks > 1
    act = (pressed) ->
      for click in [1..clicks]
        # settling-call-sanctioned: a script's click on a control, drained as its own queued event at event time,
        # outside any settle or pass: the click handed to what the press meets, as the release hands it
        pressed.activated (pressed.screenPointToMyPlane world.hand.position()), 0, 0, held.ctrlKey, held.shiftKey, held.altKey, held.metaKey, (click is 2), (click is 3)
        # the click that completes a double or a triple click goes on to the first widget up the chain that takes
        # one, as the hand's dispatch sends it (ActivePointerWdgt.processDoubleClick / processTripleClick)
        multi = { 2: "doubleActivated", 3: "tripleActivated" }[click]
        continue  unless multi?
        taker = pressed
        taker = taker.parent  while taker? and not taker[multi]
        taker?[multi] (taker.screenPointToMyPlane world.hand.position()), 0, 0, held.ctrlKey, held.shiftKey, held.altKey, held.metaKey
      return
    @_clickByScript target, setBy, act, opts

  # THE STEP'S TIME: the base every event a macro step queues is stamped from — every verb's default
  # startTime, and the base the chokepoint compresses a gesture's offsets against. A PURE QUERY: while
  # a macro plays it is the input clock's step time, B (see "THE MACRO INPUT CLOCK" above), constant
  # within a step; with no macro playing (a verb run from a console) it is the start of the current
  # world cycle. A macro source stamps an explicit time from it too (`t = @stepTimeNow() + 50`), never
  # from a clock of its own.
  stepTimeNow: ->
    return @inputClockStepTime  if @inputClockLive
    WorldWdgt.dateOfCurrentCycleStart.getTime()

  # THE DUE TIME: a queued input event is delivered once its time is at most this
  # (WorldWdgt.inputClockNow, the world's one seam, asks it). A PURE QUERY: while a macro plays it is the
  # input clock's D, which runs with real time from its anchor; otherwise the start of the current world
  # cycle (undefined between two cycles, where there is no cycle start).
  inputClockNow: ->
    wallNow = WorldWdgt.dateOfCurrentCycleStart?.getTime()
    return wallNow  unless @inputClockLive and wallNow?
    @inputClockDueAnchor + (wallNow - @inputClockDueAnchorWall)

  # The world's drain HELD a due event this cycle (WorldWdgt._playQueuedEvents: an event whose
  # waitsBeforeProcessing said wait stays queued, with everything behind it). Recorded, and the next tick
  # of the pump keeps D where it stood (_freezeDueClockOverAHeldCycle). Nothing while no macro plays.
  noteInputHeld: ->
    return unless @inputClockLive
    @inputClockHeldAtWall = WorldWdgt.dateOfCurrentCycleStart.getTime()

  # The clock starts at the pump's FIRST tick, the one that builds the generator, never at Macro.start:
  # that tick runs a cycle later, and anchoring at the start would put that cycle's load-dependent length
  # into every absolute event time.
  _startInputClock: ->
    @inputClockLive = true
    @inputClockStepTime = MacroToolkit.inputClockEpochMs
    @inputClockDueAnchor = MacroToolkit.inputClockEpochMs
    @inputClockDueAnchorWall = WorldWdgt.dateOfCurrentCycleStart.getTime()
    @inputClockLastQueued = undefined
    @inputClockHeldAtWall = undefined

  # First thing at every tick after the first: when the previous cycle's drain held an event, its wall
  # time is taken back out of D (W moves on by it), so D in this cycle is what it was in that one. A hold
  # that lasts reports again each cycle; the first cycle with no report lets D run again from there.
  _freezeDueClockOverAHeldCycle: ->
    return unless @inputClockHeldAtWall?
    @inputClockDueAnchorWall += WorldWdgt.dateOfCurrentCycleStart.getTime() - @inputClockHeldAtWall
    @inputClockHeldAtWall = undefined

  # A STEP BOUNDARY, right before the generator steps on (or a held swipe is queued). `lastYield` is what
  # the step before it yielded: a number N waited at least N of real time and advances the step time by
  # exactly N; anything else (a drain, a screenshot's waits, a bare yield) only looked at the world and
  # advances it by nothing. Either way the new step time is past every event queued so far by
  # @stepGapMs. The due clock is re-anchored to it only when the queue is EMPTY: with events still queued
  # it keeps running, and the new step's events, stamped after all of them, are delivered in their turn.
  _snapInputClockAfter: (lastYield) ->
    return unless @inputClockLive
    stepTime = @inputClockStepTime
    stepTime += lastYield  if typeof lastYield is "number"
    stepTime = Math.max stepTime, @inputClockLastQueued + MacroToolkit.stepGapMs  if @inputClockLastQueued?
    @inputClockStepTime = stepTime
    if world.inputEventsQueue.isEmpty()
      @inputClockDueAnchor = stepTime
      @inputClockDueAnchorWall = WorldWdgt.dateOfCurrentCycleStart.getTime()

  # The clock ends with the macro, once its queue has drained (_endMacroOnceDrained): the player stops the
  # test in the same cycle, so neither an event judged after the test nor a real browser event re-attached
  # then ever meets a live clock.
  _endInputClock: ->
    @inputClockLive = false
    @inputClockStepTime = undefined
    @inputClockDueAnchor = undefined
    @inputClockDueAnchorWall = undefined
    @inputClockLastQueued = undefined
    @inputClockHeldAtWall = undefined

  # The SINGLE push chokepoint for every synthetic input event the toolkit queues.
  # It compresses the event's time-OFFSET from the step's time by the active
  # spanFactor (the wall-clock speed lever) and then enqueues it. WHY this works as a
  # single uniform point: every verb schedules relative to
  # @stepTimeNow() (its default startTime), and a whole
  # macro step runs synchronously inside ONE cycle — so that value is a stable BASE for
  # the step, and scaling (time − base) compresses the entire step's timeline at once
  # while preserving event ORDER and the final pointer position. Composite verbs that
  # chain with `startTime + milliseconds + 100` therefore need NO change: their
  # unscaled offsets are all compressed here, together, so the pieces stay adjacent in
  # scaled time. Only the timestamps move; the (deduped) pixel SET each gesture emits
  # is untouched — so references are speed-invariant. At "normal" (spanFactor 1) the
  # time is left exactly as-is, so playback stays byte-for-byte identical to before.
  #   While a translated wheel's swipes are HELD, no other event may join the queue: a later swipe is
  # queued when the queue drains, so anything queued in between would play before it, out of the
  # order the macro wrote. The guard names the fix — the wait every wheel call is followed by.
  #   The public funnel macro sources and the public verbs push through; the toolkit's own private
  # methods push through its private twin, which does the work.
  queueInputEvent: (event, nonScaled = false) ->
    @_queueInputEvent event, nonScaled

  # The chokepoint's work (queueInputEvent): the held-swipe guard, the refusal of a wall-clock stamp, the
  # speed compression, the input clock's record of the latest time queued, the act counted in script mode's account
  # (_noteActQueued, where the event is one: InputEvent.asAnAct), the push.
  #   THE REFUSAL: while the input clock lives, an event stamped more than @wallClockStampToleranceMs
  # away from the step's time was stamped from a clock of its own (Date.now(), the cycle start, an
  # InputEvent built with no time, which takes Date.now()): against the fixed epoch it would wait out a
  # lifetime in the queue, and against any wall-anchored clock its hold would be whatever the waits
  # before it took. It is said by name first — a gate token, so the runners fail the test at once —
  # then thrown, as the held-swipe guard throws.
  _queueInputEvent: (event, nonScaled = false) ->
    if @heldSwipes? and !@queueingHeldSwipe
      throw new Error "a translated wheel is still delivering its swipes: wait for them (yield \"waitNoInputsOngoing\") before queueing the next gesture"
    if @inputClockLive and event.time? and Math.abs(event.time - @inputClockStepTime) > MacroToolkit.wallClockStampToleranceMs
      console.error "WALL_CLOCK_STAMP: #{event.constructor.name} stamped #{event.time}, the macro's step time is #{@inputClockStepTime} — stamp from @stepTimeNow()"
      throw new Error "a wall-clock stamp refused (WALL_CLOCK_STAMP): stamp a macro's events from @stepTimeNow()"
    sf = @spanFactor()
    if (not nonScaled) and sf != 1 and event.time?
      base = @stepTimeNow()
      event.time = base + (event.time - base) * sf
    if @inputClockLive and event.time?
      @inputClockLastQueued = if @inputClockLastQueued? then Math.max(@inputClockLastQueued, event.time) else event.time
    act = event.asAnAct()
    @_noteActQueued act  if act?
    world.inputEventsQueue.push event

  # THE ONE FUNNEL EVERY PRESS THE TOOLKIT QUEUES GOES THROUGH: a mouse down, a finger's down, and a
  # wheel notch, which is the press of a scroll. The first press queued while an aim expectation is
  # pending CONSUMES it, and an AimCheckInputEvent is queued immediately before that press, at the
  # press's own time and with the same `nonScaled` choice — so queueInputEvent stamps both with the
  # identical time and the check drains right before the press. Every later press of the same
  # gesture (the second and third click of a double or triple click) finds nothing pending and goes
  # through unchecked. The check is built before the press is queued, because the chokepoint
  # rewrites a scaled event's time as it enqueues it.
  _queuePress: (pressEvent, nonScaled = false) ->
    @_queueTheWaitingAimCheckBefore pressEvent, nonScaled
    @_queueInputEvent pressEvent, nonScaled

  # The aim waiting for the next press, consumed by `press` (a press event, or what a script's action stands in
  # for: _queueScriptAction): its AimCheckInputEvent queued with the press's own time and `nonScaled` choice, so it
  # drains right before it. Nothing while no aim waits.
  _queueTheWaitingAimCheckBefore: (press, nonScaled) ->
    expectation = @pendingAimExpectation
    return unless expectation?
    @pendingAimExpectation = undefined
    @_queueInputEvent (new AimCheckInputEvent @, expectation.receiver, expectation.setBy, press, receiverTakesTheScroll: expectation.receiverTakesTheScroll, strokeDirection: expectation.strokeDirection), nonScaled

  # Absolute virtual time that a startTime OFFSET maps to under the active spanFactor —
  # i.e. the timestamp queueInputEvent would stamp it as. The click verbs use this to
  # compute their FINAL (scaled) absolute times up front, then push NON-scaled, so the
  # false-double-click guard can reason in real ms and delay a click by a non-scaled
  # amount. At normal (spanFactor 1) this returns t unchanged.
  scaledAbs: (t) ->
    base = @stepTimeNow()
    base + (t - base) * @spanFactor()

  # If a click scheduled at absolute time `downAbs` on `position` would land within the
  # hand's double-click window of the PREVIOUS distinct click gesture at the same
  # spot, push it out past @clickGuardWindowMs so the two never fold into a false
  # double-click. The absolute virtual time IS the event's `.time`, which is exactly what
  # the hand's 300ms event-time forget gate measures the gap against. Returns the (possibly
  # delayed) down time. Position-aware so distinct-spot clicks (the common case) are never
  # delayed; at normal, deliberate clicks are already far apart so this never fires.
  # A Cmd click by script at the same spot, which the hand also keeps a record of, holds it off the same way.
  guardedClickStart: (downAbs, position) ->
    for [upTime, at] in [[@lastClickGestureUpTime, @lastClickGesturePosition], [@lastCmdClickByScriptTime, @lastCmdClickByScriptPosition]]
      if upTime? and at? and position? and
         (position.distanceTo(at) < WorldWdgt.preferencesAndSettings.grabDragThreshold) and
         ((downAbs - upTime) < MacroToolkit.clickGuardWindowMs)
        downAbs = upTime + MacroToolkit.clickGuardWindowMs
    downAbs

  # Remember a just-scheduled LEFT click gesture's last-release time + position for the
  # guard above (only left clicks fold into double/triple-clicks).
  _rememberClickGesture: (upAbs, position) ->
    @lastClickGestureUpTime = upAbs
    @lastClickGesturePosition = position

  # THE MILLISECONDS A MOUSE'S DRAG IS QUEUED WITH: the span the chokepoint's compression (× spanFactor)
  # leaves at @dragFloorMs of real time, at every speed (see there). Its callers keep the COUNT of the span
  # they were asked for (events per ms by the inverse ratio), so the drag dedups to the same pixel path
  # whatever the speed: only when its samples are due changes, never its trajectory.
  queuedDragSpan: ->
    Math.ceil MacroToolkit.dragFloorMs / @spanFactor()

  # The scaled down→up hold for a single click, floored to @clickHoldFloorMs of REAL time
  # so the down and up land in different world cycles (a per-cycle re-check then runs while
  # the button is held — see @clickHoldFloorMs). Returns an absolute ms gap (already
  # scaled), so callers add it directly to the down's absolute time. Human is unchanged
  # (the hold is already ≥ the floor at spanFactor 1).
  clickHoldWithFloor: (requestedMs) ->
    sf = @spanFactor()
    scaled = requestedMs * sf
    return scaled if sf >= 1
    Math.max scaled, MacroToolkit.clickHoldFloorMs

  # Install the linked macro code (pump header + linked verbs) with `@` = this
  # MacroToolkit instance, so the generator and the verbs it calls resolve their
  # @helpers against this collaborator. Mirrors Widget.evaluateString, the
  # compile-then-eval alone: nothing is told of it (installing a macro paints nothing, and this
  # collaborator has no widget methods).
  evaluateString: (codeSource) ->
    eval compileFGCode codeSource, true

  progressOnMacroSteps: ->

  noCodeLoading: ->
    true

  # A YIELDED PROMISE holds the macro until it settles and hands its value back as the yield's value, as a
  # script takes a scripting-API call's answer: `win = yield world.parts.launchApp "SpreadsheetApp"`. The
  # pump (Macro._addHeaderCode) asks this of whatever the macro yields; anything that is no thenable holds
  # nothing here (a sentinel, a number of milliseconds). Its step advances the input clock by nothing, as a
  # drain's does. A rejection is a failed assertion, recorded under the reason it gives and never swallowed,
  # and the macro goes on with undefined (_takeTheAnswer).
  _awaitTheAnswerOf: (yielded) ->
    return unless yielded? and typeof yielded.then is "function"
    held = settled: false
    @heldAnswer = held
    yielded.then ((value) ->
      held.settled = true
      held.value = value
    ), ((reason) ->
      held.settled = true
      held.rejected = true
      held.reason = reason
    )
    return

  # The answer the step about to run takes as its yield's value, taken once: undefined where no promise held
  # the macro, and where the one that did was rejected, recorded as a failed assertion first.
  _takeTheAnswer: ->
    held = @heldAnswer
    return undefined unless held?
    @heldAnswer = undefined
    if held.rejected
      found = held.reason?.message ? String held.reason
      world.automator.player.recordMacroAssertion false, "a promise the macro waited on was rejected: " + found, "its answer", found
      return undefined
    held.value

  # "no inputs ongoing" = everything queued has been delivered (_queueDrained) AND no translated
  # wheel still holds swipes it has yet to queue (heldSwipes).
  noInputsOngoing: ->
    @_queueDrained() and !@heldSwipes?

  # The queue is drained AND no scroll-momentum glide is still settling: a ViewportWdgt's
  # post-release glide is frame-cadence driven and outlives the input queue, so without this gate a
  # screenshot races it (while a test plays the glide is suppressed at the source —
  # ViewportWdgt.takeStrokeScrollFrom — and no viewport is gliding; the gate is defense-in-depth for
  # any momentum that does run). An edit-mode toggle's knob, sliding after a press, holds it the same
  # way, but is not suppressed: its slide is the product's own path, and a landed knob is the same
  # pixels however many frames it took.
  _queueDrained: ->
    world.inputEventsQueue.isEmpty() and !world.anyScrollMomentumOngoing() and !world.anyKnobSlideOngoing()

  # THE PUMP'S FIRST DUTY, each cycle before any wait gate (Macro._addHeaderCode): a held swipe is
  # queued at the start of the first cycle after everything before it has drained, so its box is read
  # on the world the earlier swipes left. Answers true while swipes are held, so the macro does not
  # step on ahead of the gesture it is in the middle of. Waiting for the drain only LOOKED at the world,
  # so the swipe is a step boundary of its own, stamped a step gap after the swipe before it.
  _deliverHeldSwipe: ->
    return false unless @heldSwipes?
    if @_queueDrained()
      @_snapInputClockAfter()
      @_queueNextSwipe @stepTimeNow()
    true

  # The pump once the macro's generator is DONE (installed, and run, by the tick that finds it done):
  # a translated wheel's swipes still held are delivered, one per drain, and the macro ends — the
  # player moves on, and the input clock stops — only once the queue has DRAINED, so its test never
  # stops with input still queued (a macro whose last statement queues a gesture, or a wheel).
  _endMacroOnceDrained: ->
    @_freezeDueClockOverAHeldCycle()
    return if @_deliverHeldSwipe()
    return unless world.inputEventsQueue.isEmpty()
    @_endInputClock()
    @progressOnMacroSteps = noOperation
    @aMacroIsRunning = false

  # Used by a macro's screenshot step (the "waitForScreenshotReady" yield in
  # Macro's pump) and polled by the page-side rigs: decide, across cycles, when
  # the canvas is safe to capture deterministically. Native: capture immediately.
  # SWCanvas: wait until glyph atlases have loaded (no text dirty — that
  # predicate also covers a landed atlas whose placeholder-clearing refresh has
  # not been APPLIED yet). The refresh-APPLIED-but-repaint-not-yet-painted
  # window needs no gate term: every pixel read rides the end-of-cycle seam
  # (captureAtEndOfCycle below, delivered after _repaintDamagedRects), so any repaint
  # requested earlier in the read's cycle has landed by the read. Deliberately
  # NO forced pre-capture full repaint: the capture reads the INCREMENTAL
  # (damage-rect) canvas, keeping screenshots sensitive to repaint/staleness
  # defects a forced full repaint would erase. This is the single SWCanvas
  # screenshot settle gate.
  readyForMacroScreenshot: ->
    # never capture while a scroll-momentum glide or a toggle's knob is settling (matters
    # for native captures too, hence before the SWCanvas-only early return)
    return false if world.anyScrollMomentumOngoing()
    return false if world.anyKnobSlideOngoing()
    return true unless window.FIZZYGUM_USE_SWCANVAS
    if world.anyTextDirty()
      return false
    return true

  # The END-OF-CYCLE pixel-read seam: a caller registers a capture thunk and doOneCycle
  # delivers every pending one right after _repaintDamagedRects — so a delivered thunk reads a
  # fully-flushed, just-painted frame, with any repaint requested earlier in the SAME cycle
  # (e.g. a warm-atlas cache reset) already landed. Registered by the macro screenshot verb
  # (which routes compareScreenshots through it) and callable from page-side riggery as
  # world.macroToolkit.captureAtEndOfCycle(fn) — the serialization rigs wrap it in a Promise.
  # undefined when empty, so the per-cycle drain costs one existence check.
  endOfCycleCaptureRequests: undefined

  captureAtEndOfCycle: (fn) ->
    (@endOfCycleCaptureRequests ?= []).push fn
    return

  drainEndOfCycleCaptures: ->
    return unless @endOfCycleCaptureRequests?
    requests = @endOfCycleCaptureRequests
    @endOfCycleCaptureRequests = undefined
    fn() for fn in requests
    return

  # other useful tween functions here:
  # https://github.com/ashblue/simple-tween-js/blob/master/tween.js
  # easeOutExpo WITH its endpoint case: the formula only tends to the destination — at the end of the
  # span it is still 2^-10 of the distance short — so the end of the span IS the destination, exactly.
  expoOut: (i, origin, distance, numberOfEvents) ->
    return origin + distance  if i >= numberOfEvents
    distance * (-Math.pow(2, -10 * i/numberOfEvents) + 1) + origin

  bringUpTestMenu_InputEvents: (millisecondsBetweenKeys = 35, startTime = @stepTimeNow()) ->
      @syntheticEventsShortcutsAndSpecialKeys_InputEvents "F2", millisecondsBetweenKeys, startTime

  # Synthesize a special key or modifier-combo keypress. Accepts a key name or a
  # "+"-joined combo: "F2", "Enter", "Backspace", "Escape", "Tab",
  # "ArrowLeft/Right/Up/Down", "Shift+ArrowRight" (select one right), "Ctrl+S",
  # "Meta+a" (Cmd+A select-all), … The modifier state rides on the key event itself
  # (the framework's keyboard handlers read the event's shift/ctrl/alt/meta flags).
  # Plain typed text should go through syntheticEventsStringKeys_InputEvents instead.
  syntheticEventsShortcutsAndSpecialKeys_InputEvents: (whichShortcutOrSpecialKey, millisecondsBetweenKeys = 35, startTime = @stepTimeNow()) ->
    parts = whichShortcutOrSpecialKey.split "+"
    key = parts.pop()
    # the "code" is the physical key; a 1:1 key->code is fine for synthetic events
    # (Shift uses "ShiftLeft" to match syntheticEventsStringKeys_InputEvents) -- except where a
    # rule reads the code: CaretWdgt.keystrokeMayType tells a PC's AltGr character from a
    # Ctrl+Alt chord by it, and CaretWdgt.chordOf (_chordCharacterOf) reads a chord on a key that
    # is no ASCII letter or digit by the place its code names ("Meta+я" sent here carries the code
    # "я" and finds no verb), so a test of either sends the real code ("KeyA") by the verb below.
    code = if key == "Shift" then "ShiftLeft" else key
    @syntheticEventsKeystrokeWithCode_InputEvents key, code, (parts.join "+"), millisecondsBetweenKeys, startTime

  # ONE KEYSTROKE AS A BROWSER REPORTS IT: `key` (what it types or names: "@", "€", "Backspace"), the physical key's
  # `code` ("KeyQ", "Numpad1", "AltRight"), with the modifiers `keysHeld` names ("Ctrl+Alt", "Shift+Meta"; "" none,
  # read by _keysHeldNamed): the key down, and its release `millisecondsBetweenKeys` later. For a rule that reads the
  # code, which the shortcut verb above sends as the key itself — a PC's AltGr character told from a Ctrl+Alt chord
  # (CaretWdgt.keystrokeMayType), a chord read by the place its code names on a non-Latin layout (CaretWdgt.chordOf),
  # a digit pressed with no Shift before it. In script mode the key goes down through the keyboard's own funnel
  # (WorldWdgt.pressKey), in the queue: its release changes nothing, except F2's, which opens the test menu, so F2
  # keeps its gesture.
  syntheticEventsKeystrokeWithCode_InputEvents: (key, code, keysHeld = "", millisecondsBetweenKeys = 35, startTime = @stepTimeNow()) ->
    held = @_keysHeldNamed keysHeld
    gesture = =>
      @queueInputEvent new KeydownInputEvent key, code, held.shiftKey, held.ctrlKey, held.altKey, held.metaKey, true, startTime
      @queueInputEvent new KeyupInputEvent  key, code, held.shiftKey, held.ctrlKey, held.altKey, held.metaKey, true, startTime + millisecondsBetweenKeys
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "F2's release opens the test menu (KeyupInputEvent), which no call does", gesture  if key is "F2"
    # by script (src/macros/CLAUDE.md, "Drive mode"): the key goes down through the keyboard's own funnel, in the queue
    @_queueScriptAction => world.pressKey key, code, held.shiftKey, held.ctrlKey, held.altKey, held.metaKey

  # THE KEYS HELD DOWN THAT A TEST NAMES, as the four modifier flags an input event carries: `keysHeld`
  # is the names "+"-joined, in the key verb's own words -- "Shift", "Ctrl" (or "Control"), "Alt", "Meta"
  # (or "Cmd"): "Meta", "Shift+Meta" -- and "" holds none. The ONE reading of those names, for a key
  # combination (the names before its key, syntheticEventsShortcutsAndSpecialKeys_InputEvents) and for
  # every press and release a pointer verb queues with keys held (syntheticEventsMouseDown_InputEvents,
  # syntheticEventsMouseUp_InputEvents and the finger's pushes, _queueTouchDown and _queueTouchUp). A
  # name that is no modifier throws, naming it: a key the test means to hold that the event does not
  # carry would play as a plain press, and the test would pass or fail for another reason. A name is
  # looked up among the table's OWN names only (modifierFlagsByName): "constructor", "toString" or
  # "__proto__", which every plain object answers, are no modifier and throw like any other.
  _keysHeldNamed: (keysHeld) ->
    held = {shiftKey: false, ctrlKey: false, altKey: false, metaKey: false}
    return held  if keysHeld is ""
    for name in keysHeld.split "+"
      flag = if Object::hasOwnProperty.call(MacroToolkit.modifierFlagsByName, name) then MacroToolkit.modifierFlagsByName[name]
      unless flag?
        throw new Error "'#{name}' is no modifier key: a key held is named Shift, Ctrl (or Control), Alt or Meta (or Cmd), several joined by '+'"
      held[flag] = true
    held

  # Press a special key/combo `count` times, staggered in time so each press is a
  # distinct event (e.g. "ArrowLeft" ×8 to walk the caret). Composes
  # syntheticEventsShortcutsAndSpecialKeys_InputEvents.
  repeatSpecialKey_InputEvents: (keyName, count, millisecondsBetweenKeys = 70, startTime = @stepTimeNow()) ->
    t = startTime
    for i in [0...count]
      @syntheticEventsShortcutsAndSpecialKeys_InputEvents keyName, 35, t
      t += millisecondsBetweenKeys

  # Types theString one CHARACTER per key press, as a keyboard sends one: an emoji is ONE keydown whose
  # key is the emoji (TextSlots), never two keydowns of half a character each.
  #   In script mode the whole string is ONE queued action: each character's key goes down through the keyboard's
  # own funnel (WorldWdgt.pressKey), with Shift first where the events would hold it, to whatever takes typing as it
  # goes down (a caret, a sheet starting a cell edit, the pop-out a field hands typing to): what each keystroke does
  # (the character inserted, the target told, the caret's scroll following) is done as the keystroke does it. A
  # key's release changes nothing (no receiver handles one), so none is sent.
  syntheticEventsStringKeys_InputEvents: (theString, millisecondsBetweenKeys = 35, startTime = @stepTimeNow()) ->
    if @_drivesByScript()
      return @_queueScriptAction =>
        for character in TextSlots.characters theString
          isUpperCase = character == character.toUpperCase()
          world.pressKey "Shift", "ShiftLeft", true, false, false, false  if isUpperCase
          world.pressKey character, character, isUpperCase, false, false, false
        return
    scheduledTimeOfEvent = startTime

    for character in TextSlots.characters theString

      isUpperCase = character == character.toUpperCase()

      if isUpperCase
        @queueInputEvent new KeydownInputEvent "Shift", "ShiftLeft", true, false, false, false, true, scheduledTimeOfEvent
        scheduledTimeOfEvent += millisecondsBetweenKeys

      # note that the second parameter (code) we are making up, assuming a hypothetical "1:1" key->code layout
      @queueInputEvent new KeydownInputEvent character, character, isUpperCase, false, false, false, true, scheduledTimeOfEvent
      scheduledTimeOfEvent += millisecondsBetweenKeys

      # note that the second parameter (code) we are making up, assuming a hypothetical "1:1" key->code layout
      @queueInputEvent new KeyupInputEvent character, character, isUpperCase, false, false, false, true, scheduledTimeOfEvent
      scheduledTimeOfEvent += millisecondsBetweenKeys

      if isUpperCase
        @queueInputEvent new KeyupInputEvent "Shift", "ShiftLeft", false, false, false, false, true, scheduledTimeOfEvent
        scheduledTimeOfEvent += millisecondsBetweenKeys

  # PRESS A THING AND PUT IT SOMEWHERE ELSE — the verb's name states a MOVE, so a finger takes the
  # gesture the grammar gives a finger that wants to move something: press, HOLD past
  # pressAndHoldMs so the stroke arms, then carry and let go (ruling I2 — over a surface that
  # would take a plain finger drag for a scroll, only a held press means "take this with you").
  # The hold arms a stroke that is armed at the down anyway where nothing competes (the open
  # desktop) or where chrome owns the press, and there the L2 verbs that KNOW they press chrome —
  # a handle, a slider's button, a scrollbar's thumb — send a plain drag instead (see
  # dragResizeMoveHandleTo_InputEvents and its siblings): a hold on chrome would open that
  # surface's own menu for the split second before the move dismissed it again.
  syntheticEventsMouseMovePressDragRelease_InputEvents: (orig, dest, millisecondsForDrag = 1000, startTime = @stepTimeNow(), numberOfEventsPerMillisecond = 1) ->
    if @fingerMode()
      holdCrossedAbs = @syntheticEventsTouchHold_InputEvents orig, false, startTime
      return @_dragTouchFromHeldPress orig, dest, MacroToolkit.dragFloorMs,
        (holdCrossedAbs + MacroToolkit.holdWindowMarginMs), numberOfEventsPerMillisecond
    # The drag is played in a drag's one span (@dragFloorMs of real time, at every speed) with the event
    # COUNT of the span asked for (events per ms by the inverse ratio): it must follow the SAME deduped
    # pixel path and land on the SAME final pixel at every speed, or the dropped widget would shift ~1px
    # (macroPromptShadowFollowsOnDrag).
    dragSpan = @queuedDragSpan()
    dragEventsPerMs = numberOfEventsPerMillisecond * millisecondsForDrag / dragSpan
    @syntheticEventsMouseMove_InputEvents orig, "left button", 100, startTime, numberOfEventsPerMillisecond
    @syntheticEventsMouseDown_InputEvents "left button", startTime + 100
    @syntheticEventsMouseMove_InputEvents dest, "left button", dragSpan, startTime + 100 + 100, dragEventsPerMs, orig
    @syntheticEventsMouseUp_InputEvents "left button", startTime + 100 + 100 + dragSpan + 100

  # This should be used if you want to drag from point A to B to C ...
  # If rather you want to just drag from point A to point B,
  # then just use syntheticEventsMouseMovePressDragRelease_InputEvents
  # same optional-parameter ordering as syntheticEventsMouseMove_InputEvents, which this delegates to
  syntheticEventsMouseMoveWhileDragging_InputEvents: (dest, milliseconds = 1000, startTime = @stepTimeNow(), numberOfEventsPerMillisecond = 1, orig = world.hand.position()) ->
    # A finger CARRIES: this is one leg of a gesture already in flight, so it is the touch move
    # stream and nothing else — no release, because the stroke goes on (a released-and-re-pressed
    # pair would be a different gesture, and the arming the press earned would be gone with it).
    if @fingerMode()
      return @_queueTouchMovePath orig, dest, MacroToolkit.dragFloorMs, (@scaledAbs startTime), numberOfEventsPerMillisecond
    # a drag's one span, the count of the span asked for (see syntheticEventsMouseMovePressDragRelease)
    dragSpan = @queuedDragSpan()
    dragEventsPerMs = numberOfEventsPerMillisecond * milliseconds / dragSpan
    @syntheticEventsMouseMove_InputEvents dest, "left button", dragSpan, startTime, dragEventsPerMs, orig

  # mouse moves need an origin and a destination, so we
  # need to place the mouse in _some_ place to begin with
  # in order to do that.
  #   A hand is born with no pointer on the glass (ActivePointerWdgt._pointerIsAbsent), and this
  # placement is the mouse's first move: it ends that absence, so under a mouse every macro starts
  # with the pointer resting at the corner. A finger is never "placed": it is not on the glass
  # between strokes, so there is no pointer to park anywhere and the macro's opening placement emits
  # nothing — it only records where an unaimed first gesture would land, and no pointer rests until
  # the finger's first press.
  _syntheticEventsMousePlace_InputEvents: (place = new Point(0,0), scheduledTimeOfEvent = @stepTimeNow()) ->
    @currentPointerTarget = place
    return if @fingerMode()
    @_queueInputEvent PointermoveInputEvent.synthetic 0, 0, false, false, false, false, scheduledTimeOfEvent, place.x, place.y

  # THE POINTER STAYS WHERE IT IS, AS IT IS, long enough for the tooltip of what it is over: a SAME-POSITION
  # move scheduled past `toolTipDelayMs` of real time. A tip is declared at the hand's decision time
  # (ActivePointerWdgt._declareToolTip), which while a test plays is an EVENT's own time and nothing else, so a
  # pointer that only waits is shown none: the rest needs an event to be decided ON, at the place the pointer
  # stands (the tip's wait runs from its last move, so no walk raises one), as a finger's hold does
  # (syntheticEventsTouchHold_InputEvents, whose slack this reuses). The delay is a RECOGNITION window, so it is
  # never compressed by the speed lever. The move goes where the hand stands, so it is refused, by name, while
  # events are still queued: the hand has not arrived yet (wait for them first).
  #   AS IT IS: with no button held the move is buttonless, a pointer at rest; with one held it is that press's
  # move (a mouse's with its button, a finger's own), a press held still. A FINGER off the glass is nowhere, so
  # it queues nothing, unless the hand carries a payload, which stays with it (the carry's move). A rest outside
  # a press is no act: both drive modes take it as it is. Returns the absolute time of the move, or nothing
  # where none is queued.
  restPointer_InputEvents: (startTime = @stepTimeNow()) ->
    hand = world.hand
    return if @fingerMode() and not (hand.mouseButton? or hand.isThisPointerFloatDraggingSomething())
    if world.inputEventsQueue.length > 0
      throw new Error "restPointer_InputEvents: events are still queued, so the pointer has not arrived where it will rest (yield \"waitNoInputsOngoing\" first)"
    place = hand.position()
    restedAbs = (@scaledAbs startTime) + WorldWdgt.preferencesAndSettings.toolTipDelayMs + MacroToolkit.holdWindowMarginMs
    if @fingerMode()
      if hand.mouseButton? then @_queueTouchMove place, restedAbs else @_queueTouchCarryMove place, restedAbs
    else
      buttons = if hand.mouseButton is "right" then 2 else if hand.mouseButton? then 1 else 0
      @_queueInputEvent (PointermoveInputEvent.synthetic 0, buttons, false, false, false, false, restedAbs, place.x, place.y), true
    restedAbs

  # Optional parameters are ordered by how often a caller actually specifies one, most-specified
  # first, so no caller ever has to pass a hole to reach a later argument. `orig` is last because
  # it is almost always the default: the move starts wherever the hand currently is.
  syntheticEventsMouseMove_InputEvents: (dest, whichButton = "no button", milliseconds = 1000, startTime = @stepTimeNow(), numberOfEventsPerMillisecond = 1, orig = world.hand.position()) ->
    if whichButton == "left button"
      button = 0
      buttons = 1
    else if whichButton == "no button"
      button = 0
      buttons = 0
    else if whichButton == "right button"
      button = 0
      buttons = 2
    else
      throw "syntheticEventsMouseMove_InputEvents: whichButton is unknown"

    dest = @_screenPointOfTarget dest
    orig = @_screenPointOfTarget orig

    # where the pointer ends up — read by the click verbs as the click position for the
    # false-double-click guard (a click lands wherever the last move left the pointer)
    @currentPointerTarget = dest

    if @fingerMode()
      # A FINGER HAS NO HOVER. A no-button move is a mouse WALKING to where it will act; a finger
      # simply arrives, and every touch event states its own place — so the move emits nothing and
      # only records where the next gesture lands. A move made with the button DOWN is a different
      # thing: it is the carrying half of a stroke in flight, so it becomes the finger's own move
      # stream at the same sampled positions.
      #   ⚠ EXCEPT while the hand is CARRYING a payload. A widget picked up onto the hand rides it
      # whether or not anything is touching the glass, so the move that walks it to its destination
      # is the gesture itself and not a hover — it is emitted, buttonless, exactly as the mouse
      # emits it. Without this a carried window never travels and is dropped where it was picked up.
      # Such a move states no presence, so while no pointer is on the glass (none has come since
      # the page opened, a world's load or a finger's lift) the payload travels over nothing:
      # nothing is entered and no viewport auto-scrolls toward it. A carry meant to be OVER something
      # is a press's, carried by "left button" moves (pressToCarry_InputEvents).
      if whichButton is "no button"
        return unless world.hand.isThisPointerFloatDraggingSomething()
        return @_queueTouchMovePath orig, dest, MacroToolkit.dragFloorMs, (@scaledAbs startTime),
          numberOfEventsPerMillisecond, @_queueTouchCarryMove
      return @_queueTouchMovePath orig, dest, MacroToolkit.dragFloorMs, (@scaledAbs startTime), numberOfEventsPerMillisecond

    @_sampleMovePath orig, dest, milliseconds, startTime, numberOfEventsPerMillisecond, (scheduledTimeOfEvent, nextX, nextY) =>
      @queueInputEvent PointermoveInputEvent.synthetic button, buttons, false, false, false, false, scheduledTimeOfEvent, nextX, nextY

  # WHERE A GESTURE AIMS, resolved to a screen point. A WIDGET aims at its on-screen centre: the
  # plane centre mapped up through every mapping ancestor (island transforms AND scroll
  # translations) — identity (the same point) for the common unmapped widget, the on-screen pixel
  # for a scrolled or tilted one. A Point is taken as given. Every verb that accepts either kind of
  # target asks this, so a mouse gesture and a finger's aim at exactly the same pixel.
  _screenPointOfTarget: (positionOrWidget) ->
    if @_isWidgetTarget positionOrWidget
      positionOrWidget.localPointToScreen positionOrWidget.center()
    else
      positionOrWidget

  # IS THIS AIM A WIDGET, rather than a Point? Asked by every verb that accepts either kind of target
  # — to resolve where it aims (_screenPointOfTarget) and whether it knows what its press must meet
  # (_aimingAt, pressMustLandOn) — so the two questions can never disagree about the same target.
  _isWidgetTarget: (target) ->
    target instanceof Widget

  # WHICH WIDGET a verb was aimed at: a widget reference as given, or the one a recorded
  # text-description identifier names (the [description, occurrence, total] triple, or a bare
  # description string). Every verb that accepts either spelling asks this, so "which widget" is
  # decided in ONE place rather than re-spelled at each of them.
  _widgetOfTarget: (widgetOrIdentifier) ->
    if (typeof widgetOrIdentifier == "string") or (widgetOrIdentifier instanceof Array)
      @findWidgetByTextDescription widgetOrIdentifier
    else
      widgetOrIdentifier

  # ── THE AIM CHECK ───────────────────────────────────────────────────────────────────────────
  # A verb aiming at a widget's centre checks nothing by aiming: when a geometry change puts
  # something else there, the press lands on that instead, and the only symptom is changed pixels —
  # which a reference recapture would then bake in. So every verb that KNOWS the widget it aims at
  # states it, and the press it queues is checked against it when the queue drains, immediately
  # before the press is processed (AimCheckInputEvent).
  #   One aim is refused outright, at queue time, before anything is queued: an aim at a widget a
  # pop-up's rows CLIP — one that does not show WHOLE, a row past or across the fold of an over-tall
  # menu — throws MENU ROW OUT OF VIEW (_refuseAnAimAtAClippedMenuRow), and the macro brings the row
  # into view first (bringMenuRowIntoView_InputEvents_Macro), as a person scrolls to it. WHOLE is
  # the condition, the one assertListItemInView holds a list row to: a person's press is aimed at
  # the row's centre, and a row the rows clip shows only part of itself, often not its centre.

  # RUN AN AIMING GESTURE whose press must land on `target` (on it, or on any widget inside it).
  # The expectation is set only when `target` is a widget and none is pending already, so an
  # explicit pressMustLandOn, or the expectation of an OUTER verb this one serves, wins over this
  # verb's own. One set here that no press consumed is cleared afterwards — the gesture pressed
  # nothing (a zero-length scroll) or threw — so it can never land on a later, unrelated press.
  # Answers whatever the gesture answers, so a verb whose body runs inside this queues and returns
  # exactly what it would without it. `setBy` names the verb in the failure message; `opts` is
  # handed to the expectation (_expectNextPressOn). A widget target a pop-up's rows clip is refused
  # first, whatever is pending: no expectation brings the rest of it into view.
  _aimingAt: (target, setBy, gesture, opts = {}) ->
    @_refuseAnAimAtAClippedMenuRow target, setBy  if @_isWidgetTarget target
    return gesture() if @pendingAimExpectation? or not @_isWidgetTarget target
    expectation = @_expectNextPressOn target, setBy, opts
    try
      gesture()
    finally
      @pendingAimExpectation = undefined  if @pendingAimExpectation is expectation

  # REFUSE AN AIM AT A WIDGET A POP-UP'S ROWS CLIP (_menuRowOutOfView): a row past the fold is in
  # the tree, so every locator finds it, but the rows show it only in part or not at all — a row
  # wholly past the fold has its centre in a pixel the rows viewport clips away, where a press lands
  # on whatever lies behind the menu. The rule is WHOLE, as for a list row: an aim names the row, and
  # a row that shows only in part is brought into view before a press as a person brings it, never
  # pressed in the sliver that happens to show. Throws a named error saying which verb aimed, at
  # which row of which pop-up, and how far past which edge of the rows it shows it reaches; answers
  # nothing otherwise.
  _refuseAnAimAtAClippedMenuRow: (target, setBy) ->
    out = @_menuRowOutOfView target
    return  unless out?
    where =
      if out.dy isnt 0
        "#{Math.abs out.dy} px past the #{if out.dy > 0 then 'bottom' else 'top'} edge of the rows it shows (row #{out.rowTop}..#{out.rowBottom}, shown #{out.boxTop}..#{out.boxBottom}, on screen)"
      else
        "#{Math.abs out.dx} px past the #{if out.dx > 0 then 'right' else 'left'} edge of the rows it shows (row #{out.rowLeft}..#{out.rowRight}, shown #{out.boxLeft}..#{out.boxRight}, on screen)"
    throw new Error "MENU ROW OUT OF VIEW: the press set up by #{setBy} aims at '#{out.label}' of #{out.popUp}, which does not show whole: it reaches #{where} — bring it into view first (bringMenuRowIntoView_InputEvents_Macro)"

  # Set the expectation the next press consumes, replacing any pending one; answers it, so a caller
  # can tell later whether it is still the pending one. `opts.receiverTakesTheScroll` (default
  # false) asks that the press also start a scroll the receiver takes itself (verifyPressLanding);
  # `opts.strokeDirection` (a screen vector, default none) is where that press's stroke will travel.
  _expectNextPressOn: (receiver, setBy, opts = {}) ->
    @pendingAimExpectation = { receiver: receiver, setBy: setBy, receiverTakesTheScroll: opts.receiverTakesTheScroll ? false, strokeDirection: opts.strokeDirection }

  # DECLARE WHAT THE NEXT PRESS MUST LAND ON — the macro's own statement of an aim, for a press no
  # verb can verify by itself. It OVERRIDES whatever target an aiming verb would set for that press,
  # and stays pending until a press consumes it, so it goes right before the verb whose press it
  # describes. Three uses:
  #   - a click-THROUGH: the verb aims at a widget whose point is transparent to the pointer (a
  #     caret never takes it), and the declaration names what lies behind, which the press meets;
  #   - a LITERAL Point aim — `@pressMustLandOn panel` then `@moveToAndClick_InputEvents new Point
  #     300, 200` — which is then checked without being moved;
  #   - a press on widget B through a point computed from widget A (a spot beside A that is B's).
  # The world names the bare desktop (clickOnDesktopAt_InputEvents declares exactly that).
  pressMustLandOn: (receiver) ->
    unless @_isWidgetTarget receiver
      throw new Error "the macro's declaration of what the next press must land on names #{receiver}, which is not a widget (the world names the bare desktop)"
    @_expectNextPressOn receiver, "the macro's own declaration"
    return

  # DOES THE PRESS MEET WHAT ITS VERB AIMED AT? Asked by an AimCheckInputEvent as it drains, right
  # before the press it precedes, so the world read here is the world the press meets. The press
  # lands where it states (a finger's down) or, stating nothing, where the hand stands now (a mouse
  # down, a wheel notch: where the approach left it). It passes when what the press meets
  # (_widgetAPressMeets) is the receiver or lies inside it — except that a receiver that is the
  # WORLD passes only on the bare desktop (nothing hit, or the world itself), since every widget
  # lies inside the world. Only a MISS is recorded: a PASS line per press would flood the console.
  #   A press that must start a scroll the receiver takes ITSELF (receiverTakesTheScroll: a wheel
  # named for a scroller) must also be one the dispatch hands to the receiver. Landing inside it is
  # not enough there: a wheel over a scroller nested inside it (a menu's rows, a document in a
  # stack) goes to that one, a finger's drag goes to whichever pane its direction latches — a
  # scroller nested inside the receiver that can still move that way, or one around it when the
  # receiver cannot — and the only symptom is the wrong pane scrolling, which a recapture would bake
  # in. The taker is found by the dispatch's own decision (_scrollTakerAbove), from the very widget
  # the press meets.
  verifyPressLanding: (check) ->
    place = check.place ? world.hand.position()
    hit = @_widgetAPressMeets place, check.isTouch
    receiver = check.receiver
    landed =
      if receiver is world
        (not hit?) or (hit is world)
      else
        hit? and receiver.isAncestorOf hit
    if landed
      return unless check.receiverTakesTheScroll
      taker = @_scrollTakerAbove hit, check.isTouch, place, check.strokeDirection
      return if taker is receiver
    describe = (wdgt) -> if (not wdgt?) or (wdgt is world) then "the desktop" else wdgt.toString()
    kind = if check.isTouch then "touch" else "mouse"
    # what a miss asks, on the miss's one line (a runner reports a console line's first only)
    answer = ". Aim by meaning: bring the widget into reach and press it, or declare what the press must meet " +
      "(@pressMustLandOn, a widget named by meaning); re-aiming at a raw point, declaring whatever the press met, " +
      "or changing the example until the row happens to show hides the miss"
    if landed
      expected = "a scroll #{receiver.toString()} takes itself"
      # the taker and the receiver both lie on the hit's ancestry, so one encloses the other
      found =
        if not taker?
          "a scroll nothing takes"
        else if receiver.isAncestorOf taker
          "a scroll #{taker.toString()} takes, a scroller nested inside it"
        else
          "a scroll #{taker.toString()} takes, a scroller around it"
      description = "AIM MISSED: the #{kind} press set up by #{check.setBy} must start #{expected}, but at (#{place.x}, #{place.y}) it meets #{describe hit} and starts #{found}" + answer
    else
      expected = if receiver is world then "the bare desktop" else "#{receiver.toString()} or a widget inside it"
      found = describe hit
      description = "AIM MISSED: the #{kind} press set up by #{check.setBy} must land on #{expected}, but at (#{place.x}, #{place.y}) it meets #{found}" + answer
    world.automator.player.recordMacroAssertion false, description, expected, found
    return

  # WHICH WIDGET TAKES THE SCROLL a press meeting `hit` starts, asked of the dispatch's own decision
  # rather than re-derived here, so the check cannot drift from what the product does. undefined when
  # nothing there scrolls.
  #   A wheel notch goes to the nearest widget taking scrolls — processWheel's taker
  # (ActivePointerWdgt.wheelTakerAbove). Where it goes from there (a pane at its edge passes the
  # notch on) is not followed, so a scroll the receiver gets only second-hand reads as another pane's.
  #   A finger's drag goes to the pane its stroke LATCHES as it leaves the grab radius — the latch's
  # own chooser (ViewportWdgt.strokeScrollPaneFor), from the press point and the stroke's direction
  # (`strokeDirection`, a screen vector; with none stated the chooser names the innermost pane that
  # scrolls vertically, since a stroke that goes nowhere can move nothing).
  #   Neither models a widget that takes the press for itself between the hit and a pane (a selectable
  # text starting a selection): there the dispatch scrolls nothing, and this still names a pane.
  _scrollTakerAbove: (hit, isTouch, place, strokeDirection) ->
    return ActivePointerWdgt.wheelTakerAbove hit  unless isTouch
    ViewportWdgt.strokeScrollPaneFor place, (strokeDirection ? Point.ZERO), hit

  # DOES `wdgt` TAKE A SCROLL ITSELF, as the device delivering it asks: a wheel notch is taken by
  # whatever answers scrolledBy (the method ActivePointerWdgt.processWheel dispatches to), a
  # finger's plain drag by a pane claiming plain drags for scrolling
  # (ViewportWdgt.claimsPlainDragsForScrolling, which the hand asks of a touch press's ancestry).
  _takesScrollsItself: (wdgt, isTouch) ->
    return wdgt.claimsPlainDragsForScrolling?() is true  if isTouch
    wdgt.scrolledBy?

  # WHAT A PRESS AT THIS SCREEN POINT MEETS: the product's own hit test (_topWdgtAtScreenPoint),
  # corrected for the one thing a FINGER'S arrival changes before its press is dispatched.
  #   A mouse has arrived by the time its press drains — its approach move ran the hover pass — so
  # the hit test reads the world the press meets. A finger arrives WITH its press:
  # ActivePointerWdgt.processPointerDown's position head runs the move pipeline for the down's own
  # place before pressing, and that move's hover pass reaches every host of scroll indicators above
  # the widget under the point (ScrollIndicatorHostWdgt.hoverMoved → _updatePointerInScrollBand). A point within a fat bar's
  # width of a host's scroll edges (a viewport's right and bottom edges, a sheet's data region's)
  # FATTENS both its indicators. A thin indicator is
  # intangible (SliderWdgt.indicatorIsIntangible: its catchesPointerAt answers false, its thumb's
  # too), so a hit test asked before that arrival answers for whatever lies under the bar, while the
  # press meets the FAT bar.
  #   So for a touch press every host of scroll indicators above the hit is asked what of its bars
  # the press meets on arrival (ScrollIndicatorHostWdgt.barPartMetOnArrivalAt: a thin bar it
  # presents and shows, whose frame on arrival holds the point — its button when the point lies in
  # the button's box on arrival, the bar itself, its track, otherwise). The host asks it in its OWN
  # plane, so a tilted host answers for its bars' true footprint and not for the axis-aligned screen
  # box around it. When several hosts answer the OUTERMOST wins: a host paints its bars after its
  # contents, so its bar lies above everything inside it.
  _widgetAPressMeets: (place, isTouch) ->
    hit = @_topWdgtAtScreenPoint place
    return hit unless isTouch
    met = hit
    ancestor = hit
    while ancestor?
      met = (ancestor.barPartMetOnArrivalAt place) ? met  if ancestor.barPartMetOnArrivalAt?
      ancestor = ancestor.parent
    met

  # THE SAMPLED PATH of a pointer move, written once: expoOut-eased, rounded to whole pixels and
  # DEDUPED, one call to `queueOneSample (time, x, y)` per surviving sample. What differs between a
  # mouse's move and a finger's is only how a sample is queued — which KIND constructs it, and
  # whether its time is scaled — so the caller hands that one step in and both kinds follow the
  # identical trajectory, which is what lets a test contrast them.
  #   Math.round on the count so a drag's span-floored fractional events-per-ms still yields EXACTLY
  # the un-floored integer sample count (so expoOut samples the identical path). A no-op for the
  # ordinary whole-number cases.
  #   The samples run 0…n INCLUSIVE: sample n is the end of the span, where expoOut is the
  # destination itself, so a move ends ON the point it was aimed at — and when the rounded path is
  # already there, the dedupe drops it. A span too short for one sample emits nothing.
  _sampleMovePath: (orig, dest, milliseconds, startTime, numberOfEventsPerMillisecond, queueOneSample) ->
    numberOfEvents = Math.round(milliseconds * numberOfEventsPerMillisecond)
    return  if numberOfEvents < 1
    for i in [0..numberOfEvents]
      scheduledTimeOfEvent = startTime + i/numberOfEventsPerMillisecond
      nextX = Math.round @expoOut i, orig.x, (dest.x-orig.x), numberOfEvents
      nextY = Math.round @expoOut i, orig.y, (dest.y-orig.y), numberOfEvents
      if nextX != prevX or nextY != prevY
        prevX = nextX
        prevY = nextY
        queueOneSample scheduledTimeOfEvent, nextX, nextY
    return

  # Schedules the down/up in ABSOLUTE (already-spanFactor-scaled) time and pushes them
  # NON-scaled, so a LEFT click can be pushed past the hand's real double-click window
  # of a previous same-spot click (the false-double-click guard). Right clicks don't fold,
  # so they skip the guard. At normal (spanFactor 1) this is byte-identical to before.
  #   A FINGER: a left click is a TAP (the grammar's "a tap is a click" row) and a right click is a
  # PRESS-AND-HOLD — the grammar's context-menu trigger, since a finger has no second button and
  # a tablet no ctrl key, so the hold is how it reaches the very menu the right button reaches
  # (ruling I2; the hold dispatches contextMenuRequested, the exact verb a right-click's release does).
  #   Private: a test says a click by what it means (src/macros/CLAUDE.md rule 4) — the verbs that aim at a widget, a
  # text's slot, bare desktop or the drop of what the hand carries — and every one of them clicks through this.
  _syntheticEventsMouseClick_InputEvents: (whichButton = "left button", milliseconds = 100, startTime = @stepTimeNow()) ->
    # public-call-sanctioned: the touch tap and hold and syntheticEventsMouseDown/Up_InputEvents are L1 event-synthesis
    # primitives (they push queued presses and releases, not any settling/orchestration) — the click this spaces in time.
    isLeft = (whichButton == "left button")
    if @fingerMode()
      return @syntheticEventsTouchTap_InputEvents @currentPointerTarget, milliseconds, startTime if isLeft
      return @syntheticEventsTouchHold_InputEvents @currentPointerTarget, true, startTime
    downAbs = if isLeft then (@guardedClickStart (@scaledAbs startTime), @currentPointerTarget) else (@scaledAbs startTime)
    upAbs = downAbs + @clickHoldWithFloor milliseconds
    if isLeft then @_rememberClickGesture upAbs, @currentPointerTarget
    @syntheticEventsMouseDown_InputEvents whichButton, downAbs, true
    @syntheticEventsMouseUp_InputEvents whichButton, upAbs, true

  # A LEFT CLICK WITH KEYS HELD, at wherever the pointer stands: the left click
  # _syntheticEventsMouseClick_InputEvents queues -- its down guarded against folding into a false double
  # click with a prior same-spot click, its hold floored, the gesture remembered for the next guard --
  # with each key `keysHeld` names held through its press and its release ("Shift", "Meta", "Shift+Meta":
  # _keysHeldNamed reads the names), the flags riding each event, where the hand reads them (a click's
  # flags are its release's). A FINGER's is a TAP WITH THE KEYS HELD: a modifier is a keyboard state, not a
  # pointer one -- a tablet with a keyboard attached has both -- so the tap carries the flags the mouse's
  # click carries. Shift makes an editable text EXTEND its selection to the click point instead of moving
  # its caret (StringWdgt.activated); Meta makes a thing an inspector names open in a new inspector instead
  # of being chosen (ButtonWdgt._actOnClick). The press goes through _queuePress (a finger's through
  # _queueTouchDown), so it is verified when the verb that positioned it said what it must meet.
  syntheticEventsMouseClickHolding_InputEvents: (keysHeld, milliseconds = 100, startTime = @stepTimeNow()) ->
    downAbs = @guardedClickStart (@scaledAbs startTime), @currentPointerTarget
    upAbs = downAbs + @clickHoldWithFloor milliseconds
    @_rememberClickGesture upAbs, @currentPointerTarget
    @syntheticEventsMouseDown_InputEvents "left button", downAbs, true, keysHeld
    @syntheticEventsMouseUp_InputEvents "left button", upAbs, true, keysHeld

  # nonScaled (default false): when true the startTime is already an absolute, scaled
  # time (the click verbs pre-compute it so the false-double-click guard can shift it),
  # so queueInputEvent must NOT scale it again. keysHeld (default "", none) names the modifier keys
  # the press carries, as _keysHeldNamed reads them -- a finger's press carries them too.
  # The press goes through _queuePress (a finger's through _queueTouchDown), so it is verified when
  # the verb that aimed it said what it must land on, and checks nothing otherwise.
  syntheticEventsMouseDown_InputEvents: (whichButton = "left button", startTime = @stepTimeNow(), nonScaled = false, keysHeld = "") ->
    if whichButton == "left button"
      button = 0
      buttons = 1
    else if whichButton == "right button"
      button = 2
      buttons = 2
    else
      throw "syntheticEventsMouseDown_InputEvents: whichButton is unknown"

    # A FINGER'S PRESS states its own place (there is no hover to have walked it there), so it lands
    # where the last aiming verb pointed. A RIGHT-button press has no finger equivalent as an event
    # — it is the START of a press-and-hold, so the same-position move that crosses pressAndHoldMs
    # is scheduled with it and the matching up is held back past the crossing.
    if @fingerMode()
      pressAbs = if nonScaled then startTime else @scaledAbs startTime
      @_queueTouchDown @currentPointerTarget, pressAbs, keysHeld
      return if whichButton == "left button"
      @popUpIdWhenHoldScheduled = @_highestOpenPopUpId()
      @pendingTouchHoldCrossedTime = pressAbs + WorldWdgt.preferencesAndSettings.pressAndHoldMs + MacroToolkit.holdWindowMarginMs
      @_queueTouchMove @currentPointerTarget, @pendingTouchHoldCrossedTime
      return

    held = @_keysHeldNamed keysHeld
    @_queuePress (PointerdownInputEvent.synthetic button, buttons, held.ctrlKey, held.shiftKey, held.altKey, held.metaKey, startTime), nonScaled

  # The release twin of syntheticEventsMouseDown_InputEvents, its parameters the same: keysHeld names the
  # modifier keys the release carries (a click hands its widget the release's flags).
  syntheticEventsMouseUp_InputEvents: (whichButton = "left button", startTime = @stepTimeNow(), nonScaled = false, keysHeld = "") ->
    if whichButton == "left button"
      button = 0
      buttons = 0
    else if whichButton == "right button"
      button = 2
      buttons = 0
    else
      throw "syntheticEventsMouseUp_InputEvents: whichButton is unknown"

    # The finger lifts where it is standing. After a right-button press (a press-and-hold, see the
    # down above) the release must land AFTER the window the hold crosses, or the stroke would end
    # before it was ever recognised — so it waits for the crossing whatever time the caller asked
    # for. The pending crossing is consumed here: one press, one release.
    if @fingerMode()
      releaseAbs = if nonScaled then startTime else @scaledAbs startTime
      if @pendingTouchHoldCrossedTime?
        releaseAbs = Math.max releaseAbs, @pendingTouchHoldCrossedTime + MacroToolkit.holdWindowMarginMs
        @pendingTouchHoldCrossedTime = undefined
      @_queueTouchUp @currentPointerTarget, releaseAbs, keysHeld
      return

    held = @_keysHeldNamed keysHeld
    @queueInputEvent (PointerupInputEvent.synthetic button, buttons, held.ctrlKey, held.shiftKey, held.altKey, held.metaKey, startTime), nonScaled

  # The browser CONFISCATING the stroke in progress (a system gesture takes it over, a palm is
  # rejected, the tab goes away). It states no place — like a synthesised down/up, so the hand keeps
  # the position it holds (see PointerInputEvent.worldX) — and no button, because a cancelled stroke
  # presses nothing any more. The hand ABORTS on it: no click dispatch, no menu dismissal, a
  # non-float drag ended, a carried payload landed on the world where it visibly is
  # (ActivePointerWdgt.processPointerCancel). The only synthetic event with no user gesture behind
  # it — nothing a user does produces a cancel; the browser does.
  # A finger's stroke is confiscated the same way (a system edge-swipe, a palm rejected), and the
  # cancel must carry the stroke's OWN kind: the hand clears its press-and-hold state on a touch
  # cancel, which it has no reason to do for a mouse.
  syntheticEventsPointerCancel_InputEvents: (startTime = @stepTimeNow()) ->
    if @fingerMode()
      place = @currentPointerTarget ? world.hand.position()
      return @queueInputEvent PointercancelInputEvent.syntheticTouch 0, 0, false, false, false, false, startTime, place.x, place.y
    @queueInputEvent PointercancelInputEvent.synthetic 0, 0, false, false, false, false, startTime

  # ── THE FINGER'S PRIMITIVES ─────────────────────────────────────────────────────────────────
  # A finger's stroke is not a mouse's, in three ways these verbs reproduce faithfully:
  #  - EVERY event states its own place, and no positioning move precedes a press. There is no
  #    hover to have walked the pointer there, so the down carries the position (the position head
  #    in ActivePointerWdgt.processPointerDown is what consumes it).
  #  - The KIND rides each event (PointerInputEvent.syntheticTouch), so the hand answers per
  #    STROKE — which is the whole of the gesture grammar's key (ruling I2).
  #  - The whole stroke is scheduled in ABSOLUTE (already-scaled) time and pushed NON-SCALED, the
  #    click verbs' idiom one gesture wider: a finger's press-and-hold must cross
  #    `pressAndHoldMs` of REAL time, and a recognition window the speed lever compressed would be
  #    recognised at one speed and not another.

  # The three one-event pushes every touch verb below composes. Each states its place, and each
  # takes an ABSOLUTE time its caller has already scaled (hence the non-scaled push).
  #   ⚠ THE PLACE IS ROUNDED HERE, at the synthesis boundary, exactly as the browser boundary rounds
  # it (PointerInputEvent.fromBrowserEvent: "a pointer position can be fractional — a finger, a
  # scaled page — and the rest of the system has no use for fractional input positions"). A finger's
  # every event states its own place, and a place is very often a widget's `center()`, which is
  # fractional for any odd extent; the hand MOVES ITSELF to the position an event states, so an
  # unrounded one lands the hand on fractional bounds and NON_INTEGER_GEOMETRY fires. A mouse never
  # meets this: its down/up state no place at all, and its move samples are rounded as they are
  # eased. Rounding at these three pushes is the same rule in the same place for both devices.
  #   The down is a PRESS, so it is queued through _queuePress, which puts an aim check in front of
  # it whenever the verb that aimed it said what it must land on.
  #   The down and the up carry the modifier keys `keysHeld` names (default "", none: _keysHeldNamed), a
  # keyboard's state that rides a finger's press and release as it rides a mouse's.
  _queueTouchDown: (place, timeAbs, keysHeld = "") ->
    held = @_keysHeldNamed keysHeld
    @_queuePress (PointerdownInputEvent.syntheticTouch 0, 1, held.ctrlKey, held.shiftKey, held.altKey, held.metaKey, timeAbs, (Math.round place.x), (Math.round place.y)), true

  _queueTouchMove: (place, timeAbs) ->
    @_queueInputEvent (PointermoveInputEvent.syntheticTouch 0, 1, false, false, false, false, timeAbs, (Math.round place.x), (Math.round place.y)), true

  # A move with NOTHING pressed — what walks a payload already riding the hand to where it is
  # dropped. Same event, `buttons` 0, because no finger is on the glass during a carry.
  _queueTouchCarryMove: (place, timeAbs) ->
    @_queueInputEvent (PointermoveInputEvent.syntheticTouch 0, 0, false, false, false, false, timeAbs, (Math.round place.x), (Math.round place.y)), true

  _queueTouchUp: (place, timeAbs, keysHeld = "") ->
    held = @_keysHeldNamed keysHeld
    @_queueInputEvent (PointerupInputEvent.syntheticTouch 0, 0, held.ctrlKey, held.shiftKey, held.altKey, held.metaKey, timeAbs, (Math.round place.x), (Math.round place.y)), true

  # A TAP: a position-carrying down and up with nothing before either — the grammar's "a tap is a
  # click" row. Guarded and hold-floored exactly like a mouse click, so two taps in the same spot
  # never fold into a false double-click and the pressed frame is still sampled.
  # Returns the absolute time of the release (a caller sequencing a later gesture reads it).
  # Given a WIDGET, it verifies that the tap lands on that widget (or inside it); given a Point, it
  # checks nothing of its own (see _aimingAt).
  syntheticEventsTouchTap_InputEvents: (positionOrWidget, milliseconds = 100, startTime = @stepTimeNow()) ->
    @_aimingAt positionOrWidget, "syntheticEventsTouchTap", =>
      place = @_screenPointOfTarget positionOrWidget
      @currentPointerTarget = place
      downAbs = @guardedClickStart (@scaledAbs startTime), place
      upAbs = downAbs + @clickHoldWithFloor milliseconds
      @_rememberClickGesture upAbs, place
      @_queueTouchDown place, downAbs
      @_queueTouchUp place, upAbs
      upAbs

  # A PRESS-AND-HOLD: the down, then a SAME-POSITION move scheduled past `pressAndHoldMs` of real
  # time. That move is the drained event whose own time crosses the window, and crossing it is what
  # fires the hold — the recognizer decides at every drained event and at every cycle re-entry
  # (ActivePointerWdgt), so a stationary finger needs an event to decide ON.
  # `alsoRelease` (default true) ends the stroke with the up; pass false to keep the finger down —
  # the hold-then-drag verb below does. Returns the absolute time of the last event scheduled.
  # Given a WIDGET, it verifies that the press lands on that widget (or inside it); given a Point,
  # it checks nothing of its own (see _aimingAt).
  syntheticEventsTouchHold_InputEvents: (positionOrWidget, alsoRelease = true, startTime = @stepTimeNow()) ->
    @_aimingAt positionOrWidget, "syntheticEventsTouchHold", =>
      place = @_screenPointOfTarget positionOrWidget
      @currentPointerTarget = place
      # the watermark this hold's menu will be told apart by (see getMostRecentlyOpenedMenu)
      @popUpIdWhenHoldScheduled = @_highestOpenPopUpId()
      downAbs = @scaledAbs startTime
      holdCrossedAbs = downAbs + WorldWdgt.preferencesAndSettings.pressAndHoldMs + MacroToolkit.holdWindowMarginMs
      @_queueTouchDown place, downAbs
      @_queueTouchMove place, holdCrossedAbs
      return holdCrossedAbs unless alsoRelease
      upAbs = holdCrossedAbs + MacroToolkit.holdWindowMarginMs
      @_queueTouchUp place, upAbs
      upAbs

  # A DRAG: the down, the sampled path to the destination, the up there. The span is a finger's own,
  # NON-scaled (its stroke is scheduled in absolute time and never passes the speed lever), floored to
  # @dragFloorMs so the per-frame samplers a drag drives (a viewport's scroll step above all) see several
  # frames; a TRANSLATED mouse drag hands that span itself, a drag's at every speed.
  # Returns the absolute time of the release.
  syntheticEventsTouchDrag_InputEvents: (orig, dest, millisecondsForDrag = 600, startTime = @stepTimeNow(), numberOfEventsPerMillisecond = 1) ->
    downAbs = @scaledAbs startTime
    @_queueTouchDown (@_screenPointOfTarget orig), downAbs
    @_dragTouchFromHeldPress orig, dest, millisecondsForDrag, downAbs + MacroToolkit.holdWindowMarginMs, numberOfEventsPerMillisecond

  # CARRY A FINGER THAT IS ALREADY DOWN, then let go — the second half of the grammar's LIFT.
  # HOLD-THEN-DRAG is these two verbs in sequence and deliberately NOT one composed verb: hold with
  # `alsoRelease` false, drain the queue, assert or screenshot the open menu, then continue THE SAME
  # stroke with this (no release happens in between, which is the whole point — a released-and-
  # re-pressed pair would witness nothing). `orig` is where the press is standing (a Widget resolves
  # to its centre, as everywhere else).
  # Returns the absolute time of the release.
  syntheticEventsTouchDragFromHeldPress_InputEvents: (orig, dest, millisecondsForDrag = 600, startTime = @stepTimeNow(), numberOfEventsPerMillisecond = 1) ->
    @_dragTouchFromHeldPress orig, dest, millisecondsForDrag, (@scaledAbs startTime), numberOfEventsPerMillisecond

  # The move stream + release shared by the drag verbs above: the press is already down and
  # held at `orig` when this runs, so it only carries the finger and lets go.
  _dragTouchFromHeldPress: (orig, dest, millisecondsForDrag, moveStartAbs, numberOfEventsPerMillisecond) ->
    destPlace = @_screenPointOfTarget dest
    moveEndAbs = @_queueTouchMovePath orig, dest, millisecondsForDrag, moveStartAbs, numberOfEventsPerMillisecond
    upAbs = moveEndAbs + MacroToolkit.holdWindowMarginMs
    @_queueTouchUp destPlace, upAbs
    upAbs

  # JUST THE CARRYING, no release: the sampled touch-move stream from `orig` to `dest` of a finger
  # that is already down. Split out of _dragTouchFromHeldPress because a gesture built in several
  # LEGS (a mouse macro's move-while-dragging, translated) carries the finger without letting go,
  # and the finger must not be released between legs. Floors the span at @dragFloorMs (a non-scaled
  # span: nothing here passes the speed lever), so the per-frame samplers a drag drives — a viewport's
  # scroll step above all — see several frames whatever the speed.
  # Returns the absolute time of the last move.
  # `queueOneMove` says WHICH move each sample is — a pressed one (the default: a stroke in flight)
  # or a buttonless carry (_queueTouchCarryMove, a payload riding the hand). The path is the same
  # either way, which is what lets one sampler serve both.
  _queueTouchMovePath: (orig, dest, millisecondsForDrag, moveStartAbs, numberOfEventsPerMillisecond, queueOneMove = @_queueTouchMove) ->
    origPlace = @_screenPointOfTarget orig
    destPlace = @_screenPointOfTarget dest
    dragSpan = Math.max millisecondsForDrag, MacroToolkit.dragFloorMs
    @_sampleMovePath origPlace, destPlace, dragSpan, moveStartAbs, numberOfEventsPerMillisecond, (timeAbs, x, y) =>
      queueOneMove.call @, (new Point x, y), timeAbs
    @currentPointerTarget = destPlace
    moveStartAbs + dragSpan

  # Move to a point/widget, then click there. Given a WIDGET (aimed at its on-screen centre), it
  # verifies that the press lands on that widget or on something inside it; given a Point, it
  # checks nothing of its own — the caller states what the press must meet (pressMustLandOn), or
  # the verb that computed the point already has. A RIGHT click is the same intent for any widget, the menu of
  # what the press meets, so script mode plays every one by that widget's own request (_rightClickByScript). A LEFT
  # click whose press only raises (_aPressOnlyRaisesAt) is the click's own act, what it presses activated, as a
  # control's is (_clickOnAControl); a left click whose press does something of its own plays its gesture, for its
  # test to say what it means by a step.
  moveToAndClick_InputEvents: (positionOrWidget, whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    gesture = =>
      @_aimingAt positionOrWidget, "moveToAndClick", =>
        @syntheticEventsMouseMove_InputEvents positionOrWidget, "no button", milliseconds, startTime
        @_syntheticEventsMouseClick_InputEvents whichButton, 100, startTime + milliseconds + 100
    return gesture()  unless @_drivesByScript()
    return @_rightClickByScript positionOrWidget, gesture  if whichButton is "right button"
    return gesture()  unless whichButton is "left button"
    place = @_screenPointOfTarget positionOrWidget
    if @_aPressPicksAColorAt place
      # what a palette's press does is its pick (PaletteWdgt.pressBegan, which stops the climb): its own funnel, at the
      # pointer in its plane
      return @_clickOnAControl positionOrWidget, "moveToAndClick", gesture, pressDoes: (palette) ->
        palette.pickColorAt palette.screenPointToMyPlane world.hand.position()
    return gesture()  unless @_aPressOnlyRaisesAt place
    @_clickOnAControl positionOrWidget, "moveToAndClick", gesture

  # DOES A LEFT PRESS AT `place` (a screen point) ONLY RAISE, as the world stands with nothing queued before it to
  # change it? Every receiver its climb reaches below the world (ActivePointerWdgt._climbPressFrom) hears it as any
  # widget does (Widget.pressBegan: it raises, and passes the press on) and declares no ending for it (pressEnded,
  # pressCancelled): then the click is the act of what it presses, its activation, and nothing else of the press is
  # left to reproduce. Three presses of their own leave nothing for a click either, each for a reason its class
  # states (_aPressLeavesNothingForAClick): a scroll pane's, the inspector's strip's and a row's. Any other receiver
  # with a press of its own (a slider's track paging it, a drawing starting a stroke, a palette picking)
  # answers false: what its press does is its own, and a click there is not its activation alone. So does a press
  # while the hand carries something: it drops it (processPointerDown). The receiver is the one the press meets
  # once the pointer has ARRIVED, which can differ from what lies there now: a thin scroll bar the arrival fattens is
  # its own track or thumb by then (_widgetAPressMeets, asked as an arrival).
  _aPressOnlyRaisesAt: (place) ->
    return false  unless world.inputEventsQueue.isEmpty()
    return false  if world.hand.isThisPointerFloatDraggingSomething()
    receiver = @_widgetAPressMeets place, true
    while receiver? and receiver isnt world
      unless @_aPressLeavesNothingForAClick receiver, place
        return false  unless receiver.pressBegan is Widget::pressBegan
        return false  if receiver.pressEnded? or receiver.pressCancelled?
      receiver = receiver.parent
    true

  # DOES A LEFT PRESS AT `place` (a screen point) PICK A COLOUR, as the world stands with nothing queued before it to
  # change it? It does where the widget the press meets once the pointer has arrived is a palette: a palette's press
  # is its pick, and the climb stops there (PaletteWdgt.pressBegan). Not while the hand carries (that press drops).
  _aPressPicksAColorAt: (place) ->
    return false  unless world.inputEventsQueue.isEmpty()
    return false  if world.hand.isThisPointerFloatDraggingSomething()
    (@_widgetAPressMeets place, true)?.pressBegan is PaletteWdgt::pressBegan

  # A PRESS OF ITS OWN THAT LEAVES NOTHING FOR A CLICK at `place` (_aPressOnlyRaisesAt), where its class says why:
  #   - a SCROLL PANE's (ViewportWdgt.pressBegan, a toolbar's among them: it scrolls its tools) starts a stroke it may
  #     scroll, and a click is a stroke that never travels: the step it may install is flushed at the release with
  #     nothing travelled and stops (pressEnded), so what it leaves is only what it stops, a glide of an earlier
  #     gesture still running (isScrollGliding) — then it is not a click's alone;
  #   - a ROW's (MenuItemWdgt.pressBegan): a list row hides its panel's shown selection while the press lasts and
  #     shows it again at the press's end (pressEnded), the model untouched, so of a click it leaves only the
  #     activation, which is what chooses the row;
  #   - the inspector's STRIP's (InspectorRowViewportWdgt.pressBegan, asked by its capability, revealColumn: the class
  #     is the lazy part's): its scroll pane's press, and a record of where the press found it, by which the press's
  #     ending brings a stroke that moved it to rest and lets go of its set's held scroll. The release ends the press
  #     BEFORE it decides the click (ActivePointerWdgt.processPointerUp), so a click's press ends with nothing moved and
  #     rests nothing: what scrolls the strip, a choice's reveal, comes after the ending, as it does in a script click.
  _aPressLeavesNothingForAClick: (receiver, place) ->
    if receiver.pressBegan is ViewportWdgt::pressBegan
      return not receiver.isScrollGliding()
    return not receiver.isScrollGliding()  if receiver.revealColumn?
    return true  if receiver.pressBegan is MenuItemWdgt::pressBegan
    false

  # A RIGHT CLICK BY SCRIPT at a widget or a point (_clickByScript, `secondary: true`: a secondary press makes no
  # climb, so nothing rises; the aim, the verb's or a declaration, is checked at the place as a press is). Its act is
  # what the release hands the widget the press meets, contextMenuRequested: the hand's own dispatch of the gesture,
  # which builds the menu and opens it at the hand. Kept under a finger, whose hold places the hand only by touching.
  _rightClickByScript: (target, gesture) ->
    return @_keepingTheGesture "a finger places the hand only by touching, and a context menu opens at the hand", gesture  if @fingerMode()
    @_clickByScript target, "moveToAndClick", ((pressed) -> pressed.contextMenuRequested pressed.screenPointToMyPlane world.hand.position()), secondary: true

  # A LEFT CLICK ON A CONTROL — a button, a toggle, a menu's or a list's row, a pop-up's title: a widget whose press
  # only raises what holds it and whose click is its act. By gesture it is moveToAndClick at the control (its press
  # verified on it); in script mode the click's own act, the control's activation, with what the press and the
  # release do around it (_clickOnAControl); under a finger its gesture still, kept and counted.
  clickOnControl_InputEvents: (control) ->
    @_clickOnAControl control, "clickOnControl", => @moveToAndClick_InputEvents control

  # Move to a point/widget then MOUSE DOWN and HOLD — the press half of a click, scheduled AFTER the move
  # completes (like moveToAndClick_InputEvents, but with no release). Use it when the press ITSELF produces
  # the state to capture, so the screenshot must be taken before the release: a mouse-DOWN (not the full
  # click) dismisses an unpinned menu cascade (ActivePointerWdgt.cleanupMenuWdgts), and a mouse-DOWN drops a
  # float-dragged widget (processPointerDown -> drop). Pattern: `@moveToAndMouseDown_InputEvents target` ->
  # `yield "waitNoInputsOngoing"` -> `takeScreenshot_InputEvents_Macro "…"` (captures with the button still
  # held) -> `@syntheticEventsMouseUp_InputEvents()` -> `yield "waitNoInputsOngoing"`.
  # Given a WIDGET it verifies that the press lands on it (or inside it), like moveToAndClick_InputEvents;
  # given a Point it checks nothing of its own.
  moveToAndMouseDown_InputEvents: (positionOrWidget, whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_aimingAt positionOrWidget, "moveToAndMouseDown", =>
      @syntheticEventsMouseMove_InputEvents positionOrWidget, "no button", milliseconds, startTime
      @syntheticEventsMouseDown_InputEvents whichButton, startTime + milliseconds + 100

  # THE PRESS THAT PICKS SOMETHING UP TO CARRY IT AWAY — the first half of a lift built in legs: this
  # press, then `yield "waitNoInputsOngoing"`, then "left button" moves (syntheticEventsMouseMove_InputEvents,
  # each a leg of the same stroke, screenshots allowed in between) and syntheticEventsMouseUp_InputEvents,
  # which drops what the stroke carries.
  #   A mouse needs nothing more than its press, so for a mouse this queues exactly what
  # moveToAndMouseDown_InputEvents queues. A FINGER needs more wherever the pressed content sits inside a
  # surface that takes a plain finger drag for a SCROLL (ViewportWdgt.claimsPlainDragsForScrolling): there a
  # plain press-and-drag scrolls the surface and the content stays put. The touch grammar's "take this with
  # you" is a press-and-HOLD (ruling I2, ActivePointerWdgt._touchPressArmsAtOnce), so a finger presses at
  # once (it has no approach to walk) and holds past pressAndHoldMs and STAYS DOWN
  # (syntheticEventsTouchHold_InputEvents with alsoRelease false); the hold opens the pressed widget's menu,
  # and the first carrying move takes the menu away and lifts.
  # Where nothing competes for the drag (the open desktop) the hold arms a stroke that was armed anyway, so
  # one verb says "pick this up" wherever the widget sits.
  #   Use it whenever a test means LIFT what it presses. moveToAndMouseDown_InputEvents stays the verb when
  # the press ITSELF is the subject (it dismisses a menu, it drops a carried payload) and when the pressed
  # surface is chrome that owns its drags (a handle, a slider, a title strip) — a hold there opens that
  # surface's own menu for nothing.
  # Given a WIDGET it verifies that the press lands on it (or inside it); given a Point it checks nothing of
  # its own (say what the press must meet with pressMustLandOn).
  pressToCarry_InputEvents: (positionOrWidget, whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_aimingAt positionOrWidget, "pressToCarry", =>
      unless @fingerMode()
        return @moveToAndMouseDown_InputEvents positionOrWidget, whichButton, milliseconds, startTime
      @syntheticEventsTouchHold_InputEvents positionOrWidget, false, startTime

  # THE PRESS THAT STARTS A DRAG ON ONE OF A SPLIT'S CONTROLS (dragSplitControlBy_InputEvents_Macro, which continues it
  # with a held move and a release): a press on the control, verified (moveToAndMouseDown_InputEvents). Played where the
  # drag plays by its gesture; in script mode that is under a finger alone, which places the hand only by touching, so
  # it KEEPS its gesture there, counted with that reason (under a mouse the verb plays by script:
  # dragSplitControlByScript_InputEvents).
  pressSplitControl_InputEvents: (control) ->
    @_keepingTheGesture "a finger places the hand only by touching", =>
      @moveToAndMouseDown_InputEvents control

  # DOES A DRAG ON A SPLIT'S CONTROL PLAY BY SCRIPT here? In script mode, under a mouse (a finger places the hand only
  # by touching). Asked by dragSplitControlBy_InputEvents_Macro, whose gesture is in legs a script body replaces whole.
  splitControlDragsByScript: ->
    @_drivesByScript() and not @fingerMode()

  # A DRAG ON ONE OF A SPLIT'S CONTROLS BY `delta`, BY SCRIPT (dragSplitControlBy_InputEvents_Macro in script mode,
  # under a mouse): the press where the gesture's press lands, the control's centre, its aim verified there, and the
  # release `delta` from it, done by _splitByScript.
  dragSplitControlByScript_InputEvents: (control, delta, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_aimingAt control, "dragSplitControlBy", =>
      pressPoint = @_screenPointOfTarget control
      @_splitByScript control, pressPoint, (pressPoint.add delta), milliseconds, startTime

  # A SPLIT'S CONTROL DRAGGED, BY SCRIPT: the pointer comes to rest where the drag's release would (rule 2), then ONE
  # queued action (rule 3), its aim checked at the press point as the press's is: the press's effects
  # (_whatAPressDoesAt) and its raise (LayoutChromeWdgt.pressBegan: a control owning its drags brings itself to the
  # foreground and stops the climb); then the size the drag states for its travel, by the control's own solve
  # (sizeADragStates: the divider's, its anchor at the press, where the drag's first move takes it), stated by the
  # cell's public setStatedSize (a column's width, the strip's height); and the release's (a split's control is owed
  # nothing at its drag's end: the cursor it declares is the hand's to show, from where the pointer rests): tooltips, the fresh pop-ups, then -- where the release lands on the very widget the press met, as a
  # drag the control follows does -- the focus its click names and the click itself (ActivePointerWdgt.processPointerUp:
  # the click goes to the widget the press met when the release meets it again). A drag's release puts no menu away.
  _splitByScript: (control, pressPoint, dropPoint, milliseconds, startTime) ->
    # public-call-sanctioned: the pointer's rest is the L1 move primitive syntheticEventsMouseMove_InputEvents, a
    # buttonless move queued like a gesture's own (no core of its own: it IS the event synthesis).
    @syntheticEventsMouseMove_InputEvents dropPoint, "no button", milliseconds, startTime
    @_queueScriptAction (=>
      pressed = @_whatAPressDoesAt pressPoint
      control.bringToForeground()
      sized = control.sizeADragStates pressPoint, dropPoint
      # settling-call-sanctioned: a script's split drag, drained as its own queued event at event time, outside any
      # settle or pass: the size the drag states, by the cell's public setter
      sized?.cell.setStatedSize sized.size
      @_whatAReleaseDoesFirst()
      released = world.hand.topWdgtUnderPointer dropPoint
      return  unless released is pressed
      # settling-call-sanctioned: the release's focus, in the same queued event: its click names the widget it lands on
      world.hand.focusAsAClickOn released
      # settling-call-sanctioned: the release's click, in the same queued event, handed to that widget as the hand hands it
      released.activated (released.screenPointToMyPlane dropPoint), 0, 0, false, false, false, false, false, false
    ), at: pressPoint

  # A STROKE ON A DRAWING: a press on a drawing at `orig`, dragged to `dest`, released -- the press-drag-release of
  # syntheticEventsMouseMovePressDragRelease_InputEvents, said for what it is; a FINGER's is its plain touch drag
  # (syntheticEventsTouchDrag_InputEvents), never the hold-then-drag a press-drag-release becomes under a finger: a
  # press that lays a stroke arms a finger at once (ActivePointerWdgt._beginHostedStroke; MACRO-PATTERNS.md, "Paint"). Its
  # span `millisecondsForDrag` is by default each primitive's own, a mouse's 1000 ms, a finger's 600. In
  # script mode (under a mouse) the stroke by script (_strokeByScript) through the points the press-drag-release hands
  # the hand's stroke: its press point, then each point its drag's sampled path makes (_sampleMovePath, with the
  # press-drag-release's own count, a sample a millisecond of the span asked, whatever the speed), the release point
  # last.
  strokeOnDrawing_InputEvents: (orig, dest, millisecondsForDrag, startTime = @stepTimeNow()) ->
    gesture = =>
      if @fingerMode()
        return @syntheticEventsTouchDrag_InputEvents orig, dest, (millisecondsForDrag ? 600), startTime
      @syntheticEventsMouseMovePressDragRelease_InputEvents orig, dest, (millisecondsForDrag ? 1000), startTime
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
    from = @_screenPointOfTarget orig
    to = @_screenPointOfTarget dest
    screenPoints = [from.round()]
    @_sampleMovePath from, to, (millisecondsForDrag ? 1000), startTime, 1, (time, x, y) -> screenPoints.push new Point x, y
    @_strokeByScript screenPoints, screenPoints[0], "strokeOnDrawing", gesture, startTime,
      restAt: (if screenPoints.length > 1 then to else from), walkMs: 100

  # A CLICK ON A DRAWING: moveToAndClick_InputEvents on a drawing, or a point of it -- a stroke that never
  # travels (a dab, a fill, a pick of ink, a text placed). In script mode (under a mouse) a left click is the stroke by
  # script of one point (_strokeByScript), the pointer walking there as the click's does; another button is
  # moveToAndClick's own (a right click is the menu's request by script).
  clickOnDrawing_InputEvents: (positionOrWidget, whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    gesture = => @moveToAndClick_InputEvents positionOrWidget, whichButton, milliseconds, startTime
    return gesture()  unless @_drivesByScript() and whichButton is "left button"
    return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
    @_strokeByScript [(@_screenPointOfTarget positionOrWidget).round()], positionOrWidget, "clickOnDrawing", gesture, startTime,
      restAt: positionOrWidget, walkMs: milliseconds

  # A STROKE BY SCRIPT on a drawing (strokeOnDrawing_InputEvents and clickOnDrawing_InputEvents in script mode, under a
  # mouse) through `screenPoints`, the points the gesture's events hand the hand's stroke in order, its press point
  # first and its release point last. Where the world, as the verb is called, says the gesture is a stroke a call lays
  # (_surfaceAStrokeLaysOn), the pointer comes to rest where the gesture leaves it, `opts.restAt`, walking `opts.walkMs`
  # as the gesture walks (rule 2: resting off the place its press is noted at, it hovers there after as the gesture's
  # hand does, a tool's preview standing there); then, in the queue behind it (rule 3), one action does what the hand
  # does for the gesture's press and release, through public methods (rule 4): the press's effects at the press point
  # (_whatAPressDoesAt) and the raise of the surface the stroke lays on (ActivePointerWdgt._beginHostedStroke); the
  # stroke by a call through the points in the surface's plane (MarkWdgt.strokeThrough, asked of the tool class in
  # reach: the path the stroke the hand lays at a press runs, each point at its grid pixel, the surface told first that
  # a stroke opens, a drawing's pending stamp committed: StretchableCanvasWdgt.aStrokeOpens); the release's effects
  # (which the release runs before the stroke's ending: they touch tooltips and fresh pop-ups, which no stroke makes);
  # and what the stroke's release does past its ending (ActivePointerWdgt._finishHostedStroke): the surface made the
  # focus as a click on it makes it, and the menus a click there leaves put away. The release of a stroke dispatches
  # no click, so no `activated` is handed to anything. The action waits as the press does where the stamp it commits
  # holds text whose letters are not in yet, or where its tool reads its surface while any text's letters are not in
  # (ActivePointerWdgt.pressWouldBakeColdText), consumes the aim `aim` sets
  # (a widget's, as the gesture's) or a pressMustLandOn, and asks the world again, once the press's effects are done:
  # a stroke that by then lays on another surface than the one it was called for, or on none, fails by name. Any other
  # gesture keeps itself, for its reason.
  _strokeByScript: (screenPoints, aim, setBy, gesture, startTime, opts) ->
    surface = @_surfaceAStrokeLaysOn screenPoints
    unless surface?
      return @_keepingTheGesture "a press that meets no surface taking marks with a tool in its reach lays no stroke, and a stroke whose points leave the surface it opens on walks the pointer over what stands off it, which hears the pointer come and go: no call walks that path", gesture
    pressAt = screenPoints[0]
    releaseAt = screenPoints[screenPoints.length - 1]
    @_aimingAt aim, setBy, =>
      # public-call-sanctioned: the pointer's rest is the L1 move primitive syntheticEventsMouseMove_InputEvents, a
      # buttonless move queued like a gesture's own (no core of its own: it IS the event synthesis).
      @syntheticEventsMouseMove_InputEvents opts.restAt, "no button", opts.walkMs, startTime
      pressWaits = (event) -> world.hand.pressWouldBakeColdText { worldX: pressAt.x, worldY: pressAt.y, time: event.time }
      @_queueScriptAction (=>
        @_whatAPressDoesAt pressAt, strokeSurface: surface
        unless (@_surfaceAStrokeLaysOn screenPoints) is surface
          throw new Error "SCRIPT STROKE: the stroke from #{pressAt} to #{releaseAt} no longer lays on the surface it was called for: #{setBy} lays a stroke by a call only where its press meets a surface taking marks, with a tool in its reach, and every point of it meets that surface"
        surface.bringToForeground()
        # asked of the tool class in the surface's reach (the one the climb above found), which arrives as data
        # (User.toolClassHeldFor, by classNamed): every tool class carries MarkWdgt's statics (extend copies them
        # down to each subclass, a class a person makes among them), so the toolkit, present at boot, names no class
        # of the authoring part, a part loaded on demand
        (User.toolClassHeldFor surface).strokeThrough surface, (surface.screenPointToMyPlane each for each in screenPoints)
        @_whatAReleaseDoesFirst()
        # as the hand's release, where the drawing still stands in the world (a tool's strokeEnded may take it away)
        return if surface.destroyed or surface.isOrphan()
        # settling-call-sanctioned: a script's stroke, drained as its own queued event (ScriptActionInputEvent) at
        # event time, outside any settle or pass: the focus the stroke's release names, through the pointer's own funnel
        world.hand.focusAsAClickOn surface
        world.hand.cleanupMenuWdgts surface
      ), at: pressAt, waitsWhile: pressWaits

  # THE SURFACE A STROKE THROUGH `screenPoints` LAYS ON, as the world stands, or undefined: the one the hand's own climb
  # finds from the widget the press at the first point meets (ActivePointerWdgt.strokeHostOf: the first widget up from
  # it that takes marks, with a tool in its reach -- none from a widget a tool is still making, a drawing's pending
  # stamp, which a press puts the caret back in, nor from editor chrome, nor past a window's edge), and the one that
  # climb finds from what every later point meets too, so the stroke never leaves it.
  _surfaceAStrokeLaysOn: (screenPoints) ->
    surfaceAt = (point) -> world.hand.strokeHostOf(world.hand.topWdgtUnderPointer point)?.surface
    surface = surfaceAt screenPoints[0]
    return undefined  unless surface?
    for each in screenPoints[1..]
      return undefined  unless (surfaceAt each) is surface
    surface

  # CLICK THE BARE DESKTOP at an authored spot — typically a right-click that opens the world's own
  # menu, or a click away from everything. The spot is a literal, so no widget can say what is there;
  # this verb says it instead: the press must meet NOTHING but the desktop, and is verified to (the
  # world is its declared receiver, see pressMustLandOn). A window that grows over the spot then
  # fails the test where it happens, instead of silently opening that window's menu.
  #   In script mode a LEFT click is the click by script aimed at the world (_clickOnAControl, at the spot): the
  # press's effects (the pop-ups it lands outside of closed, an edit ended, handles put away), the release's, the
  # focus it names, and the world's own activation, which does nothing; a right click is moveToAndClick's own.
  #   A LEFT click whose press would lay a stroke -- the desktop takes marks, so with a tool in reach the hand's
  # climb finds a surface there (_surfaceAStrokeLaysOn, asked as the verb is called) -- is no click away from
  # everything: it fails by name before anything is queued, under either drive and either pointer, and the test
  # says what it means by a stroke verb (strokeOnDrawing, clickOnDrawing).
  clickOnDesktopAt_InputEvents: (point, whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    if whichButton is "left button" and (@_surfaceAStrokeLaysOn [point])?
      throw new Error "CLICK LAYS A STROKE: clickOnDesktopAt #{point}: the press lays a stroke: a click away from everything is a click with an empty hand; use a stroke verb"
    @_expectNextPressOn world, "clickOnDesktopAt"
    gesture = => @moveToAndClick_InputEvents point, whichButton, milliseconds, startTime
    return gesture()  unless whichButton is "left button"
    @_clickOnAControl world, "clickOnDesktopAt", gesture, at: point

  # THE PRESS THAT DROPS what the hand is carrying, at a placement point: a down while the hand
  # float-drags a payload lands the payload instead of pressing anything (ActivePointerWdgt.
  # processPointerDown → drop). Deliberately UNCHECKED — wherever the payload comes to rest is a
  # legitimate placement, so there is no receiver to verify — and it sets no expectation of its own.
  # It queues exactly what `moveToAndClick_InputEvents point` queues, under either pointer kind: the
  # walk there (a finger's buttonless carry), then the left click (a finger's tap) that drops.
  #   In script mode (under a mouse) the walk is the same buttonless carry, then ONE queued action does what the
  # press and its release do (_dropByScript).
  dropCarriedWidgetAt_InputEvents: (point, milliseconds = 1000, startTime = @stepTimeNow()) ->
    gesture = => @moveToAndClick_InputEvents point, "left button", milliseconds, startTime
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
    @_dropByScript point, milliseconds, startTime

  # THE PRESS THAT DROPS what the hand carries WHERE THE POINTER RESTS: a left click with no walk before it, where a
  # macro has brought the payload and held it there (a linger past the dwell that arms an embed, which a walk would
  # leave armed but add events to). In script mode (under a mouse) the drop by script at that point (_dropByScript),
  # with no walk. Unchecked, as every drop is.
  dropCarriedWidgetHere_InputEvents: (startTime = @stepTimeNow()) ->
    gesture = => @_syntheticEventsMouseClick_InputEvents "left button", 100, startTime
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
    @_dropByScript @currentPointerTarget, 0, startTime

  # THE PRESS THAT DROPS what the hand carries after HOLDING STILL for exactly `holdMs` of EVENT time — the EXPLICIT
  # HOLD: a left click whose press is stamped holdMs after the last event still queued, the moment the pointer comes
  # to rest, and its release the click's usual hold after that, all in the step that queued the carry. A hold a
  # recognizer measures (the dwell to arm a drag-embed, judged at the press that drops a carried window) reads EVENT
  # time, so this is a hold of exactly holdMs at every speed and every load. (A drop in a LATER step holds what the
  # schedule says too — the wait's `yield N`, or MacroToolkit.stepGapMs after a drain or a screenshot: the macro input
  # clock — so this verb is for a hold the test states inside one step; dropCarriedWidgetHere is the later one.) It is
  # called in the same step as the carry it ends, before anything drains — the queue's last event is where the hold
  # starts, so an empty queue throws. As a finger, the click is a tap. In script mode (under a mouse) the drop by
  # script where the carry leaves the pointer (_dropByScript), its action standing at that same time, so a drop the
  # dwell arms, or does not arm, reads the same hold. Unchecked, as every drop is.
  dropAfterHoldingStill_InputEvents: (holdMs) ->
    queue = world.inputEventsQueue
    throw new Error "dropAfterHoldingStill_InputEvents: nothing queued to hold still after — call it in the same step as the carry it ends"  if queue.isEmpty()
    pressAt = queue[queue.length - 1].time
    gesture = =>
      downAbs = pressAt + holdMs
      upAbs = downAbs + @clickHoldWithFloor 100
      @_rememberClickGesture upAbs, @currentPointerTarget
      @syntheticEventsMouseDown_InputEvents "left button", downAbs, true
      @syntheticEventsMouseUp_InputEvents "left button", upAbs, true
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
    @_dropByScript @currentPointerTarget, 0, pressAt, holdMs

  # A DWELL-EMBED in the run's drive mode, the body of dwellDragWindowByGrabToEmbed_InputEvents_Macro: by script
  # (under a mouse), what a press at `grabPoint` lifts, carried by script to `destPoint` (_carryByScript), its drop
  # standing `lingerMs` of event time after the carry ends, as the gesture holds still there before its release. The
  # hand's dwell is read from event times, and its drop runs the dwell once more (ActivePointerWdgt.drop), so the drop
  # ARMS it and nests the window, as the release does. Otherwise `gesture` plays — the verb's own press, carry,
  # linger and release, a generator — kept in script mode for its reason: a finger places the hand only by touching,
  # and a press that lifts nothing has no carry by script (_carryByScript). Answers true where it queued the carry by
  # script, else the gesture's generator, which the verb runs through.
  dwellEmbed_InputEvents: (grabPoint, destPoint, lingerMs, gesture) ->
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
    @_carryByScript grabPoint, destPoint, 400, @stepTimeNow(), lingerMs: lingerMs, gesture: gesture

  # THE PRESS THAT DROPS, BY SCRIPT (dropCarriedWidgetAt in script mode): the hand carries its payload to the point (a
  # buttonless move, the walk the gesture makes), then a queued action (rule 3) does what the press does while the
  # hand carries (ActivePointerWdgt.processPointerDown: the tooltip's stay is spent, the place it went down is noted, the hand
  # drops what it carries -- its receiver, its focus), WAITING as the press waits where landing would stamp text
  # whose letters are not in yet (PointerdownInputEvent.waitsBeforeProcessing), and a second, a click's hold later,
  # what its release does first (_whatAReleaseDoesFirst). The
  # drop's place is a placement, unchecked, as the gesture's is. What the hand carries is read when the action drains
  # (a pick-up queued before it has happened by then): carrying nothing there, the verb's meaning fails, by name.
  _dropByScript: (point, milliseconds, startTime, afterMs = 0) ->
    dropAt = point.round()
    # public-call-sanctioned: the carry is the L1 move primitive syntheticEventsMouseMove_InputEvents, a buttonless
    # move queued like the gesture's own walk (no core of its own: it IS the event synthesis).
    @syntheticEventsMouseMove_InputEvents dropAt, "no button", milliseconds, startTime
    # the press's wait while the hand carries is the landing's (its other question, a pending stamp's commit, is a
    # press that drops nothing's: ActivePointerWdgt.pressWouldBakeColdText answers no while the hand carries)
    pressWaits = (event) -> world.hand.landingWouldBakeColdText { worldX: dropAt.x, worldY: dropAt.y, time: event.time }
    @_queueScriptAction (=>
      throw new Error "SCRIPT DROP: the hand carries nothing at #{dropAt}: dropCarriedWidgetAt drops what the hand carries"  unless world.hand.isThisPointerFloatDraggingSomething()
      world.hand.spendToolTipStay()
      # the press notes where it went down before it drops (ActivePointerWdgt.processPointerDown), so the resting
      # pointer tells what the drop puts under it of no hover move
      world.hand.notePressMadeAt dropAt
      # settling-call-sanctioned: a script's drop, drained as its own queued event at event time, outside any settle
      # or pass: the drop the press makes, where the hand rests
      world.hand.drop()
    ), at: dropAt, waitsWhile: pressWaits, afterMs: afterMs
    # the release, a click's hold after the press, as the gesture's (its floor leaves a frame between them): what the
    # drop put under the resting pointer is hovered at that frame's re-check (a stay begins on a button carrying a
    # tooltip), and the release's effects then spend that stay, so the button dropped under the pointer shows no tip
    @_queueScriptAction (=> @_whatAReleaseDoesFirst()), afterMs: @clickHoldWithFloor 100

  # Resolve a [widget | text-description identifier | Point] + an [fx, fy] fraction to an absolute
  # world Point inside that widget: (left + round(width*fx), top + round(height*fy)) of the LIVE widget,
  # so it follows the widget if it has moved/resized. Shared by the fractional click/double/triple-click
  # verbs (and any other verb that needs to aim at a point inside a widget).
  pointAtFractionOf: (widgetOrIdentifier, fraction) ->
    widget = @_widgetOfTarget widgetOrIdentifier
    # PLANE-local by contract — macros consume this as a geometry VALUE (e.g. deriving an
    # expected caret slot from the same virtual point they click). AIMING always goes
    # through screenPointAtFractionOf / the Screen verbs, which map this up to the pixel.
    new Point (Math.round(widget.width() * fraction[0]) + widget.left()), (Math.round(widget.height() * fraction[1]) + widget.top())

  # Move to the point at fraction [fx, fy] of a widget (by reference or recorded identifier) and
  # click there; verifies that the press lands on that widget or on something inside it.
  moveToAndClickAtFractionOf_InputEvents: (widgetOrIdentifier, fraction, whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    widget = @_widgetOfTarget widgetOrIdentifier
    @_aimingAt widget, "moveToAndClickAtFractionOf", =>
      @moveToAndClick_InputEvents (@screenPointAtFractionOf widget, fraction), whichButton, milliseconds, startTime

  # Affine transforms (docs/plans/affine-transforms-plan.md §4.6): the SCREEN-plane point at
  # fractional position [fx,fy] inside a widget. pointAtFractionOf gives the point in the
  # widget's OWN plane; a widget inside a scaled/rotated TransformFrameWdgt ("island") lives in
  # that island's VIRTUAL plane, so its plane point must be mapped UP through each ancestor
  # island's forward transform (Widget::localPointToScreen) to reach the on-screen pixel a user
  # would actually click — an island-inner widget's screen position is NOT its bounds position.
  # For a widget not inside any non-identity island this returns exactly what pointAtFractionOf
  # does, so it is safe for any widget. The mapped screen point can lie OUTSIDE the widget's
  # un-mapped bounds — that is the whole point: only the inverse-mapped hit-test (§4.6) lands it
  # back on the widget, so a click here is a genuine click-THROUGH test.
  screenPointAtFractionOf: (widgetOrIdentifier, fraction) ->
    widget = @_widgetOfTarget widgetOrIdentifier
    widget.localPointToScreen (@pointAtFractionOf widget, fraction)

  # Move to a widget's SCREEN point at fraction [fx,fy] (default its centre) and click — the
  # island analogue of moveToAndClickAtFractionOf_InputEvents, whose point is in the widget's
  # own plane and would miss inside a scaled/rotated island. The pointer pipeline plane-maps the
  # dispatched position per-receiver (4A-1 click dispatch, R1 move channels, R4 drag consumers), so
  # island-inner sub-widget geometry that reads it (a caret slot, a slider fraction) is correct;
  # this verb's job is just to AIM the pointer at the right on-screen pixel — and to verify that the
  # press lands on that widget or on something inside it.
  moveToAndClickAtScreenFractionOf_InputEvents: (widgetOrIdentifier, fraction = [0.5, 0.5], whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    widget = @_widgetOfTarget widgetOrIdentifier
    @_aimingAt widget, "moveToAndClickAtScreenFractionOf", =>
      @moveToAndClick_InputEvents (@screenPointAtFractionOf widget, fraction), whichButton, milliseconds, startTime

  # Push N consecutive left click-pairs (down+up) at the CURRENT pointer position, spaced so the hand
  # recognises them as a double-/triple-click. The hand only counts a fresh click as a double/triple while
  # the previous one is still "remembered" — a 300ms EVENT-TIME window (the forget gate in
  # ActivePointerWdgt.processPointerUp) — so the click UPs must fall within that window of each other; we space them ~120ms apart. No move
  # between the clicks (same widget, same point) — recognition also requires the clicks be on the same
  # widget within grabDragThreshold.
  # The APPROACH (startTime) is scaled by the speed level (it follows the scaled positioning move), but the
  # inter-click 120ms / 50ms spacing is kept NON-scaled so the clicks always land inside the 300ms
  # event-time window at every speed. The false-double-click guard is applied ONCE to the first click (vs a prior
  # distinct gesture); clicks 2..N are the DELIBERATE repeats that MUST fold, so they skip it.
  # `keysOfEachClick` (default [], none held) names, click by click, the modifier keys held through that
  # click's press and release -- its entry i the keys of click i, in _keysHeldNamed's words, an entry it
  # lacks holding none: ["Meta", "Meta"] as a person holds Cmd through both clicks of a Cmd-double-click,
  # ["Meta", ""] or ["", "Meta"] as one presses or lets go of the key between the two.
  _syntheticEventsConsecutiveLeftClicks_InputEvents: (numberOfClicks = 2, startTime = @stepTimeNow(), keysOfEachClick = [], millisecondsBetweenClicks = 120, clickMilliseconds = 50) ->
    # public-call-sanctioned: syntheticEventsMouseDown/Up_InputEvents are L1 event-synthesis primitives (they
    # push queued presses and releases, not any settling/orchestration) — the clicks this helper spaces in time.
    firstDownAbs = @guardedClickStart (@scaledAbs startTime), @currentPointerTarget
    for i in [0...numberOfClicks]
      t = firstDownAbs + i * millisecondsBetweenClicks
      keysHeld = keysOfEachClick[i] ? ""
      @syntheticEventsMouseDown_InputEvents "left button", t, true, keysHeld
      @syntheticEventsMouseUp_InputEvents "left button", t + clickMilliseconds, true, keysHeld
    @_rememberClickGesture (firstDownAbs + (numberOfClicks - 1) * millisecondsBetweenClicks + clickMilliseconds), @currentPointerTarget

  # Double- / triple-click at a fractional point inside a located widget, driven through the INPUT-EVENT
  # QUEUE like a real user — a positioning move (so the fake pointer shows) then two/three consecutive
  # queued left clicks that the HAND recognises and turns into processDoubleClick/processTripleClick itself
  # (ActivePointerWdgt). Recognition is purely proximity + the hand's 300ms EVENT-TIME window: the
  # consecutive-click verb deliberately spaces its clicks ~120ms
  # apart (NON-scaled, inside that window) so the hand folds them at EVERY global speed level — the test
  # carries no speed metadata. (A non-scaled minimum gap between DISTINCT click gestures, plus the hand's
  # event-time forget gate, keep two separate clicks from folding into a false double-click.)
  # Queues input events — follow with `yield "waitNoInputsOngoing"`.
  doubleClickAtFractionOf_InputEvents: (widgetOrIdentifier, fraction = [0.5, 0.5], milliseconds = 600, startTime = @stepTimeNow()) ->
    @_nLeftClicksAtFractionOf_InputEvents 2, widgetOrIdentifier, fraction, milliseconds, startTime

  tripleClickAtFractionOf_InputEvents: (widgetOrIdentifier, fraction = [0.5, 0.5], milliseconds = 600, startTime = @stepTimeNow()) ->
    @_nLeftClicksAtFractionOf_InputEvents 3, widgetOrIdentifier, fraction, milliseconds, startTime

  # Shared body of double/tripleClickAtFractionOf_InputEvents: the multi-click gesture (_nLeftClicksAt_InputEvents)
  # aimed at the fractional point of the located widget.
  _nLeftClicksAtFractionOf_InputEvents: (numberOfClicks, widgetOrIdentifier, fraction = [0.5, 0.5], milliseconds = 600, startTime = @stepTimeNow()) ->
    widget = @_widgetOfTarget widgetOrIdentifier
    setBy = { 2: "doubleClickAtFractionOf", 3: "tripleClickAtFractionOf" }[numberOfClicks] ? "a #{numberOfClicks}-click at a fraction"
    @_nLeftClicksAt_InputEvents numberOfClicks, widget, (@screenPointAtFractionOf widget, fraction), setBy, milliseconds, startTime

  # THE MULTI-CLICK GESTURE every double/triple-click verb queues: position the pointer at `screenPoint` (so the
  # fake pointer shows), then fire `numberOfClicks` consecutive left clicks that the hand folds into a double/triple
  # click. The +100ms lead-in after the positioning move is non-scaled at every speed level (see the comment above
  # on the deterministic event-time recognition window). Verifies that the FIRST press lands on `widget` or on
  # something inside it (handed a point there instead, it checks that press against what the macro declared, as
  # _aimingAt does for every point aim); the repeats press the same spot and are not checked again. `setBy`
  # names the verb in the failure message; `keysOfEachClick` (default [], none held) the modifier keys each click
  # is made with, click by click (_syntheticEventsConsecutiveLeftClicks_InputEvents).
  #   In script mode, a gesture whose clicks all hold the same keys (none, Shift or Cmd; Ctrl makes a click a right
  # one) and whose press only raises (_aPressOnlyRaisesAt) is the clicks handed to what the press meets, as a
  # control's are (_clickOnAControl, `clicks:`).
  _nLeftClicksAt_InputEvents: (numberOfClicks, widget, screenPoint, setBy, milliseconds, startTime, keysOfEachClick = []) ->
    # public-call-sanctioned: syntheticEventsMouseMove_InputEvents is an L1 event-synthesis primitive (it
    # pushes a queued mouse-move, not any settling/orchestration) — the positioning move every multi-click
    # verb makes before its clicks.
    gesture = =>
      @_aimingAt widget, setBy, =>
        @syntheticEventsMouseMove_InputEvents screenPoint, "no button", milliseconds, startTime
        @_syntheticEventsConsecutiveLeftClicks_InputEvents numberOfClicks, startTime + milliseconds + 100, keysOfEachClick
    return gesture()  unless @_drivesByScript()
    keys = keysOfEachClick[0] ? ""
    sameKeys = [0...numberOfClicks].every (i) -> (keysOfEachClick[i] ? "") is keys
    return gesture()  unless sameKeys and not (@_keysHeldNamed keys).ctrlKey and @_aPressOnlyRaisesAt screenPoint
    @_clickOnAControl widget, setBy, gesture, at: screenPoint, clicks: numberOfClicks, keys: keys

  # ── CLICKS INTO TEXT, BY SLOT ───────────────────────────────────────────────────────────────
  # A fraction of a text widget's box picks whichever glyph the font happens to put there, so a font or a
  # wrap change silently moves the caret a click places. These verbs aim at a SLOT instead — the caret
  # position between two characters — and press where the product picks exactly that slot. They are the
  # by-meaning forms of the fraction verbs above, with the same timing, for a StringWdgt or a TextWdgt.
  #   THE RULE FOR TEST AUTHORS: name the slot by MEANING, from the text's own content —
  # `txt.text.indexOf("elit. I") + "elit. I".length` is the slot right after "elit. I" — and follow the
  # click with a value assertion of what it produced: the caret's slot (`world.caret.slot`) or the
  # selection (`txt.selection()`, or its startMark/endMark).

  # WHERE A PRESS PICKS EXACTLY `slot` OF A TEXT WIDGET, on the screen: at the slot's boundary on its line
  # (slotCoordinates — the boundary a caret stands just right of) and halfway down that line, as the whole
  # pixel a press lands on.
  # The point is VERIFIED with the product's own answer — `text.slotAt` of that pixel carried back into the
  # text's plane, the position a press there dispatches — and must lie inside the text's own box, so the
  # press meets the text. When a rounding edge tips the boundary onto a neighbouring slot (or just outside
  # the box), the nearest points either side of it are tried in turn. A slot that no point near its
  # boundary picks is a fault to raise, naming the text and the slot, never a press to place on a neighbour.
  # A side-effect-free locator — it reads the live tree and queues nothing — so a macro can aim a gesture of
  # its own from a slot: a press past a line's end, a drag that selects.
  textSlotScreenPoint: (text, slot) ->
    unless Number.isInteger(slot) and 0 <= slot <= text.text.length
      throw new Error "#{slot} is not a slot of #{text} — its slots run 0..#{text.text.length}"
    unless TextSlots.isSlot text.text, slot
      throw new Error "#{slot} stands inside a character of #{text} — a caret never stands there (TextSlots)"
    boundary = text.slotCoordinates slot
    lineMiddle = boundary.y + Math.floor (text.linePitch text.fittingFontSize) / 2
    for nudge in [0, -1, 1, -2, 2]
      screenPoint = @_screenPixelOf text, new Point boundary.x + nudge, lineMiddle
      planePoint = text.screenPointToMyPlane screenPoint
      return screenPoint  if (text.boundsContainPoint planePoint) and (text.slotAt planePoint) is slot
    throw new Error "no point at the boundary of slot #{slot} of #{text} picks that slot inside the text's box — slotAt answers a neighbouring slot at every one, or the point falls outside the box"

  # Move to where a press picks `slot` of a text widget (textSlotScreenPoint) and click there — the slot form
  # of moveToAndClickAtFractionOf_InputEvents. Verifies that the press lands on the text or on something
  # inside it. Name the slot by meaning and assert the caret it places (see the rule above).
  #   In script mode a LEFT click on a slot is the click handed to what the press meets (_clickOnAControl): the text's
  # own activation, which edits it with the caret at the slot the press picks, or, on a text that takes no typing,
  # climbs on (a sheet's cell starts its edit). A text has no press of its own (a drag from the press may select in
  # it, which a click never is), so the press itself only raises, as a control's does.
  clickOnTextSlot_InputEvents: (text, slot, whichButton = "left button", milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_aimingAt text, "clickOnTextSlot", =>
      place = @textSlotScreenPoint text, slot
      gesture = => @moveToAndClick_InputEvents place, whichButton, milliseconds, startTime
      return gesture()  unless whichButton is "left button"
      @_clickOnAControl text, "clickOnTextSlot", gesture, at: place

  # Double- / triple-click a text widget where a press picks `slot` — the slot forms of
  # double/tripleClickAtFractionOf_InputEvents, with their timing (_nLeftClicksAt_InputEvents). A double click
  # selects the word around the slot the first click placed, a triple click the line it sits on. Verifies that
  # the first press lands on the text or on something inside it. Name the slot by meaning and assert the
  # selection it produces (see the rule above). Queues input events — follow with `yield "waitNoInputsOngoing"`.
  #   In script mode each is the clicks handed to what the press meets, then the double or the triple click to the
  # first widget up the chain that takes one (_clickOnAControl with `clicks:`): the text's own doubleActivated
  # selects the word around the caret the clicks placed, its tripleActivated everything it shows.
  doubleClickOnTextSlot_InputEvents: (text, slot, milliseconds = 600, startTime = @stepTimeNow()) ->
    @_nClicksOnTextSlot 2, text, slot, "doubleClickOnTextSlot", milliseconds, startTime

  tripleClickOnTextSlot_InputEvents: (text, slot, milliseconds = 600, startTime = @stepTimeNow()) ->
    @_nClicksOnTextSlot 3, text, slot, "tripleClickOnTextSlot", milliseconds, startTime

  # the double and triple click on a slot, by gesture or by script (above)
  _nClicksOnTextSlot: (numberOfClicks, text, slot, setBy, milliseconds, startTime) ->
    place = @textSlotScreenPoint text, slot
    gesture = => @_nLeftClicksAt_InputEvents numberOfClicks, text, place, setBy, milliseconds, startTime
    @_aimingAt text, setBy, => @_clickOnAControl text, setBy, gesture, at: place, clicks: numberOfClicks

  # SHIFT+left-click a text widget where a press picks `slot` — a move there, then a left click with Shift held
  # (syntheticEventsMouseClickHolding_InputEvents "Shift"; a tap with Shift held under a finger): in editable
  # text a plain click sets the caret, while a shift-click EXTENDS the selection from the caret to that slot.
  # Verifies that the press lands on the text or on something inside it. Name the slot by meaning and assert
  # the selection it produces (see the rule above). Queues input events — follow with `yield "waitNoInputsOngoing"`.
  #   In script mode: the click handed to what the press meets with Shift held (_clickOnAControl, `shiftKey:`), the
  # text's own activation extending its selection to the slot.
  shiftClickOnTextSlot_InputEvents: (text, slot, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_aimingAt text, "shiftClickOnTextSlot", =>
      place = @textSlotScreenPoint text, slot
      gesture = =>
        @syntheticEventsMouseMove_InputEvents place, "no button", milliseconds, startTime
        @syntheticEventsMouseClickHolding_InputEvents "Shift", 100, startTime + milliseconds + 100
      @_clickOnAControl text, "shiftClickOnTextSlot", gesture, at: place, keys: "Shift"

  # CMD-CLICK A WIDGET, as a person clicks it with Cmd held (the key a Mac's keyboard calls Cmd, "Meta" in
  # the toolkit's words): a move to its centre, then a left click with Meta held through its press and its
  # release (syntheticEventsMouseClickHolding_InputEvents "Meta") -- under a finger a TAP with the key held,
  # the modifier being the keyboard's, whatever the pointer. A Cmd-click on a thing an inspector names (a row
  # of its lists, its class button, a step of its trail) opens it in a new inspector instead of choosing it
  # (ButtonWdgt._actOnClick). One click: a gesture of several clicks, Cmd held through all of them or some, is
  # multiClickOnHolding_InputEvents's. Verifies that the press lands on the widget or on something inside it. In
  # script mode, where the press only raises (_aPressOnlyRaisesAt), the click handed to what the press meets with
  # Cmd held, as a control's (_clickOnAControl, `keys: "Meta"`).
  # Queues input events — follow with `yield "waitNoInputsOngoing"`.
  cmdClickOn_InputEvents: (widget, milliseconds = 1000, startTime = @stepTimeNow()) ->
    gesture = =>
      @_aimingAt widget, "cmdClickOn", =>
        @syntheticEventsMouseMove_InputEvents widget, "no button", milliseconds, startTime
        @syntheticEventsMouseClickHolding_InputEvents "Meta", 100, startTime + milliseconds + 100
    return gesture()  unless @_drivesByScript() and @_aPressOnlyRaisesAt @_screenPointOfTarget widget
    @_clickOnAControl widget, "cmdClickOn", gesture, keys: "Meta"

  # ONE GESTURE OF SEVERAL CLICKS, each click with the keys its entry of `keysOfEachClick` names held through
  # its press and its release (_keysHeldNamed's words, "" none): as many clicks as entries, at a widget's
  # centre or at a screen point (`positionOrWidget`), spaced as the double-click verbs space theirs
  # (_nLeftClicksAt_InputEvents), so the hand folds them into one double (two entries) or triple (three) click.
  # ["Meta", "Meta"] is a Cmd-DOUBLE-click, the key held through both clicks; ["Meta", ""] a person letting go of
  # Cmd before the second click, ["", "Meta"] pressing it only for the second. Under a finger each click is a TAP
  # with its keys held, the modifier being the keyboard's, whatever the pointer. Aimed at a widget, it verifies
  # that the first press lands on the widget or on something inside it; aimed at a point -- a part of a widget
  # its centre does not stand in, where the gesture's later presses must land -- it checks the first press
  # against what the macro declares on the line before (`@pressMustLandOn widget`), as every point aim is. The
  # later presses press the same spot, whatever stands there by then, and are not checked again.
  # Queues input events — follow with `yield "waitNoInputsOngoing"`.
  multiClickOnHolding_InputEvents: (positionOrWidget, keysOfEachClick, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_nLeftClicksAt_InputEvents keysOfEachClick.length, positionOrWidget, (@_screenPointOfTarget positionOrWidget), "multiClickOnHolding", milliseconds, startTime, keysOfEachClick

  # Push ONE synthetic WheelInputEvent onto the input queue — the queued primitive behind
  # wheelOn_InputEvents. This is exactly how the browser delivers a real wheel: WorldWdgt's onwheel
  # handler does `@inputEventsQueue.push WheelInputEvent.fromBrowserEvent event`, and WheelInputEvent.
  # processEvent calls world.hand.processWheel. The wheel is dispatched to whatever scrollable is under
  # the pointer WHEN THE EVENT IS CONSUMED, so position the pointer first (a queued move). A POSITIVE
  # deltaY scrolls content DOWN. isSynthetic=true so it is not re-recorded.
  #   A FINGER HAS NO WHEEL, and needs none: the plain finger drag IS the scroll (ruling I2), so the
  # verb's intent — move this pane's content by this much — becomes a touch drag over the pane the
  # pointer is aimed at, carrying the content exactly as far as the wheel would have scrolled it.
  #   The notch is the PRESS of a scroll, so it goes through _queuePress (a finger's swipe downs
  # through _queueTouchDown): verified when the verb that aimed it (wheelOn_InputEvents) said what
  # it must land on, unchecked when called on its own.
  syntheticEventsWheel_InputEvents: (deltaX = 0, deltaY = 0, startTime = @stepTimeNow()) ->
    if @fingerMode()
      aim = @_screenPointOfTarget @currentPointerTarget
      return @_touchScrollBy aim, deltaX, deltaY, startTime, (@_scrollPaneAt aim)
    @_queuePress new WheelInputEvent deltaX, deltaY, 0, 0, 0, false, false, false, false, true, startTime

  # THE FINGER'S SCROLL, expressed as the wheel deltas a translated verb hands it (as a drag vector:
  # _dragVectorOfWheel).
  #   `pane` (the scrollable the gesture means, resolved by _scrollPaneAt) keeps the whole gesture
  # inside the box it is scrolling: a drag that wandered out of the box stops being sampled by the
  # latched pane's step, and one that RELEASES outside it scrolls nothing at all — ViewportWdgt's
  # per-frame arm and its collapse flush both gate on boundsContainPoint. The pair is SHIFTED, never
  # shortened, so the distance travelled — and therefore the scroll — is the one asked for; a delta
  # longer than the box itself is more than a single drag can carry, so it is split evenly across as
  # many swipes as carry it (_swipeLegWithin).
  # Each swipe is a stroke of its own, so each LATCHES afresh (ViewportWdgt's direction latch): the
  # travel one swipe carries past its pane's clamp is dropped, and the next swipe goes to a pane
  # around it once that one is at its clamp that way — the wheel's at-edge rule, swipe by swipe.
  #   Only the FIRST swipe is queued here; the rest are HELD (heldSwipes) and queued one at a time by
  # the pump, each once everything before it has drained (_deliverHeldSwipe). A swipe that scrolls
  # an enclosing pane moves this pane on the screen, so a later swipe aimed from the box as it showed
  # before would press whatever moved under it; each swipe reads the box as the pane shows when that
  # swipe is queued (_queueNextSwipe). So the macro must wait for the wheel — `yield
  # "waitNoInputsOngoing"` — before queueing anything else (queueInputEvent refuses to).
  #   The aim is CLAMPED into that box: a macro names the widget it means, and content that
  # overflows its pane has a centre outside it, which would otherwise start the swipe off-pane.
  # And the pointer is PARKED back on the aim after every swipe, because a wheel does not move the
  # pointer — the mouse path leaves it exactly where the verb aimed, and the finger's must agree.
  # Answers the absolute time the first swipe ends.
  _touchScrollBy: (aimPoint, deltaX, deltaY, startTime, pane) ->
    aim = @_screenPointOfTarget aimPoint
    @heldSwipes = { pane: pane, aim: aim, park: (@_aimInsideBox aim, (@_swipeBoxOf pane)), remaining: (@_dragVectorOfWheel deltaX, deltaY), swipesLeft: MacroToolkit.maxScrollSwipes, keptReason: @keptGestureReason }
    @_queueNextSwipe @scaledAbs startTime

  # ONE SWIPE of the held wheel, queued at `timeAbs` (absolute, already scaled) and read against the
  # pane AS IT SHOWS NOW: the first from _touchScrollBy, every later one from the pump once the swipe
  # before it has drained. A swipe after the first must press the pane, so its press is checked
  # against it (verifyPressLanding). Lets go of the held wheel once the delta is spent or the bound
  # reached, and answers the absolute time the swipe ends.
  _queueNextSwipe: (timeAbs) ->
    held = @heldSwipes
    box = @_swipeBoxOf held.pane
    aim = @_aimInsideBox held.aim, box
    leg = @_swipeLegWithin held.remaining, box, held.swipesLeft
    if (leg.x is 0 and leg.y is 0) or held.swipesLeft is 0
      @heldSwipes = undefined
      @currentPointerTarget = held.park
      return timeAbs
    from = aim
    if box?
      from = new Point (@_dragStartInsideSpan aim.x, leg.x, box[0].x, box[1].x),
        (@_dragStartInsideSpan aim.y, leg.y, box[0].y, box[1].y)
    # a later swipe is queued by the pump, after the verb that began the wheel has returned: it is an act of the same
    # gesture, kept (or not) for the reason the first swipe was (keptReason), whatever stands when the pump queues it
    @queueingHeldSwipe = true
    try
      endAbs = @_underTheKeptReason held.keptReason, =>
        @_expectNextPressOn held.pane, "a translated wheel's later swipe"  if held.pane? and held.swipesLeft < MacroToolkit.maxScrollSwipes
        @_queueTouchDown from, timeAbs
        MacroToolkit.holdWindowMarginMs + @_dragTouchFromHeldPress from, (from.add leg),
          MacroToolkit.dragFloorMs, (timeAbs + MacroToolkit.holdWindowMarginMs), 1
    finally
      @queueingHeldSwipe = false
    held.remaining = held.remaining.subtract leg
    held.swipesLeft--
    @heldSwipes = undefined  if (held.remaining.x is 0 and held.remaining.y is 0) or held.swipesLeft is 0
    # a wheel does not move the pointer: it stays PARKED where the verb aimed, swipe after swipe
    @currentPointerTarget = held.park
    endAbs

  # THE DRAG A WHEEL MEANS: the screen vector a finger travels to scroll what the wheel deltas would.
  # A drag moves the content WITH the finger — ViewportWdgt's scroll-drag step feeds its own
  # per-frame delta straight to _scrollY/_scrollX — while a wheel's delta reaches those same cores
  # through the wheel's minor-axis squelch, its invert preferences and its scale, so the drag vector
  # is exactly the normalized, scaled deltas the wheel would have applied. Asking
  # PreferencesAndSettings for the normalization rather than restating it keeps one statement of
  # what a wheel notch means.
  _dragVectorOfWheel: (deltaX, deltaY) ->
    prefs = WorldWdgt.preferencesAndSettings
    [normalizedX, normalizedY] = prefs.normalizedWheelDeltas deltaX, deltaY
    new Point (Math.round normalizedX * prefs.wheelScaleX), (Math.round normalizedY * prefs.wheelScaleY)

  # WHICH PANE a swipe aimed here is bounded by: the innermost pane at the aim that takes plain drags
  # for scrolling. It is the product's own question — ViewportWdgt.claimsPlainDragsForScrolling, the
  # one the hand asks of a touch press's ancestry (ActivePointerWdgt._touchPressArmsAtOnce) — asked at
  # the macro boundary. It is the smallest pane a swipe there can latch, so a swipe kept inside it
  # (where it shows) is kept inside whichever pane its direction latches as well.
  #   Asked of the aim POINT first, because a scrollable is very often a DESCENDANT of the widget a
  # macro names (a menu's rows live in its PopUpRowsViewportWdgt, so walking UP from the menu finds
  # nothing); of the NAMED widget second, because content that overflows its pane can have its
  # centre outside that pane, where the point answers for whatever lies behind. No claimer either
  # way means nothing here scrolls, and the swipe is left unbounded as it was.
  _scrollPaneAt: (aimPoint, namedWdgt) ->
    (@_nearestScrollClaimer @_topWdgtAtScreenPoint aimPoint) ? (@_nearestScrollClaimer namedWdgt)

  _nearestScrollClaimer: (wdgt) ->
    while wdgt?
      return wdgt if wdgt.claimsPlainDragsForScrolling?() is true
      wdgt = wdgt.parent
    undefined

  # The widget a press at this SCREEN point would hit: the hand's own answer
  # (ActivePointerWdgt.topWdgtUnderPointer) for a point that is not its position.
  _topWdgtAtScreenPoint: (aPoint) ->
    world.hand.topWdgtUnderPointer aPoint

  # The box a swipe must stay inside: the part of the pane that SHOWS, on the SCREEN, inset clear of
  # the chrome parked on its edges. What shows is the pane's box cut by every enclosing clip
  # (clippedThroughBounds, in the pane's own plane): a pane nested in a scrolled document can stand
  # partly outside the document's viewport, and a swipe started in that hidden part presses whatever
  # the screen shows there instead — the bare desktop, a neighbour — and scrolls nothing. It reaches
  # the screen by the two-corner mapping the menu-row scroller uses (the pane may sit on a scrolled
  # or tilted plane). A pane nothing of which shows keeps its whole box, so its swipe presses what
  # covers it and the press's aim check names the miss.
  #   A press that lands on chrome delivers NO scroll: chrome declares
  # ownsDragsStartingOnMe and answers BEFORE the pane on the way up, so the gesture becomes that
  # surface's own — a parked resize handle resizes the frame by the swipe's whole length instead of
  # scrolling it. The inset is the pane's bar band always (its bars are its own children, and a
  # swipe means to press CONTENT), widened to a handle's reach while temporary resize/move handles
  # are parked on this pane. A pane too small to take the inset keeps its middle third, so the box
  # can never invert.
  _swipeBoxOf: (pane) ->
    return undefined unless pane?
    shown = pane.clippedThroughBounds()
    shown = pane.boundingBox() if shown.isEmpty()
    topLeft = pane.localPointToScreen shown.topLeft()
    bottomRight = pane.localPointToScreen shown.bottomRight()
    inset = pane.scrollBarsThickness ? 0
    if pane.children.some((child) -> world.temporaryHandlesAndLayoutAdjusters.has child)
      inset = Math.max inset, WorldWdgt.theme.handleSize
    inset = Math.min inset, (Math.floor((bottomRight.x - topLeft.x) / 3)), (Math.floor((bottomRight.y - topLeft.y) / 3))
    inset = Math.max inset, 0
    [(new Point topLeft.x + inset, topLeft.y + inset), (new Point bottomRight.x - inset, bottomRight.y - inset)]

  # The aim a swipe actually starts from: the one the verb named while it lies inside the pane's
  # swipe box, else the nearest point that does.
  _aimInsideBox: (aim, box) ->
    return aim unless box?
    clamp = (value, low, high) -> Math.max low, (Math.min high, value)
    new Point (clamp aim.x, box[0].x, box[1].x), (clamp aim.y, box[0].y, box[1].y)

  # How much of `remaining` the NEXT swipe carries: all of it when no box bounds the gesture or one
  # swipe can carry it, else an EVEN share — `remaining` over the fewest swipes that carry it (the
  # most any axis needs: its |component| over the REACH, the whole pixels between the box's own
  # edges), rounded to a whole pixel. A wheel notch has no reach limit and a finger does — one swipe
  # cannot travel further than the pane it is inside — so a delta bigger than the pane is delivered
  # the way a person delivers it, in successive swipes.
  #   Even, never filled to the reach: a greedy split leaves a last leg of whatever is over, which can
  # be a few pixels, and a stroke that ends within grabDragThreshold of its press is not a swipe but a
  # TAP — a click on whatever it lands on (a caret placed in text, a list row selected, a button
  # fired). Split evenly, every leg of a split is at least half the reach, so none is a tap while the
  # reach exceeds twice the threshold (a box of 19 px or more on the scrolled axis); a pane smaller
  # than that cannot be swiped without taps. The reach is FLOORED because a pane on a scaled or tilted
  # plane has a fractional box, and a fractional reach rounds into extra swipes, short legs and taps.
  #   The share is recomputed from what remains at every swipe (_queueNextSwipe), so the legs sum to
  # the delta exactly, and a pane no clamp stops lands where any split would land it. That holds
  # within `swipesLeft` (the wheel's bound, maxScrollSwipes): a delta needing more swipes than are
  # left is divided by the swipes left instead, so every leg is the full reach — the most the bound
  # can carry.
  #   A wheel whose WHOLE delta is within grabDragThreshold has no swipe to give — a person's finger
  # cannot scroll that little in one stroke either. It goes out as the one short drag it is, which the
  # hand reads as a tap; a macro that means a scroll under a finger asks for more than the threshold.
  _swipeLegWithin: (remaining, box, swipesLeft) ->
    return remaining unless box?
    reachX = @_swipeReach box[1].x - box[0].x
    reachY = @_swipeReach box[1].y - box[0].y
    swipesNeeded = Math.max Math.ceil(Math.abs(remaining.x) / reachX), Math.ceil(Math.abs(remaining.y) / reachY)
    return remaining if swipesNeeded <= 1
    swipes = Math.max 1, (Math.min swipesNeeded, (swipesLeft ? swipesNeeded))
    share = (want, limit) -> Math.max (-limit), (Math.min limit, Math.round(want / swipes))
    new Point (share remaining.x, reachX), (share remaining.y, reachY)

  # THE REACH of one swipe across `span` px of a swipe box (_swipeBoxOf): the whole pixels between the
  # box's own edges, scrollSwipeMarginPx clear of each, at least 1. FLOORED, for a pane on a scaled or
  # tilted plane, whose box is fractional (_swipeLegWithin says what a fractional reach costs). The one
  # statement of how far a swipe carries: _swipeLegWithin splits a longer delta at it, and a wheel that
  # must stay ONE swipe keeps its travel within it (_oneSwipeOverRow).
  _swipeReach: (span) ->
    Math.max 1, Math.floor(span - (2 * MacroToolkit.scrollSwipeMarginPx))

  # Where a drag of `travel` must START on one axis for BOTH its ends to sit inside [spanStart,
  # spanEnd], given the caller aimed at `from`: `from` itself whenever the drag already fits, else
  # the nearest start that does. A travel longer than the span cannot fit at all — one drag then
  # carries as far as the span allows, and the next swipe latches anew — so it starts at the end the
  # drag runs away from.
  _dragStartInsideSpan: (from, travel, spanStart, spanEnd) ->
    lowest = spanStart + MacroToolkit.scrollSwipeMarginPx
    highest = spanEnd - MacroToolkit.scrollSwipeMarginPx
    return (if travel > 0 then lowest else highest) if (highest - lowest) < Math.abs travel
    earliest = Math.max lowest, lowest - travel
    latest = Math.min highest, highest - travel
    Math.max earliest, (Math.min latest, from)

  # Mouse-WHEEL scroll over a located widget (by widget reference or a recorded text-description
  # identifier), driven entirely through the INPUT-EVENT QUEUE like a real wheel — NOT by poking the
  # hand. First a no-button move positions the pointer over the widget (so the fake playback pointer
  # shows and hoverEntered/hover fire, exactly as for a user), then a queued WheelInputEvent scrolls the
  # nearest scrollable under the pointer (ActivePointerWdgt.processWheel walks up to the nearest `scrolledBy`
  # owner; ViewportWdgt.scrolledBy scrolls itself or escalates to its parent at the travel limit). A
  # POSITIVE deltaY scrolls content DOWN; deltaX scrolls horizontally. Queues input events — follow with
  # `yield "waitNoInputsOngoing"`, which a finger REQUIRES: its later swipes are held until the earlier
  # ones drain, and queueing anything else meanwhile throws (_touchScrollBy).
  #   A FINGER scrolls the pane by DRAGGING it, so the whole drag is kept inside the box of the pane
  # that would actually take the scroll (see _touchScrollBy). That pane is RESOLVED, never assumed to
  # be the widget the verb names: a macro names what it means — a menu whose rows scroll in a
  # viewport BELOW it, a text widget that OVERFLOWS the document scrolling it — and a swipe bounded
  # by the named widget's own box starts outside the pane, where it presses chrome or nothing and
  # delivers no scroll at all.
  #   Either way it verifies that the gesture's press — the wheel notch, or the finger's first swipe
  # down — lands on the named widget or on something inside it; and, when the named widget is itself
  # a SCROLLER, that the scroll is one the dispatch hands to it rather than to another pane: a
  # wheel can go to a scroller nested inside it, a finger's drag to whichever pane the swipe's
  # direction latches (verifyPressLanding, told that direction).
  #   In script mode (under a mouse) the scroll is the scroller's own: the pointer comes to rest where the notch
  # would, then, in the queue, the scroller the dispatch hands a notch there takes the delta by its public
  # scrolledBy (_wheelByScript), checked as the notch is. Kept under a finger, which scrolls by swiping.
  wheelOn_InputEvents: (widgetOrIdentifier, deltaY, deltaX = 0, fraction = [0.5, 0.5], milliseconds = 600, startTime = @stepTimeNow()) ->
    widget = @_widgetOfTarget widgetOrIdentifier
    gesture = =>
      aimPoint = @screenPointAtFractionOf widget, fraction
      if @fingerMode()
        return @_touchScrollBy aimPoint, deltaX, deltaY, startTime, (@_scrollPaneAt aimPoint, widget)
      @syntheticEventsMouseMove_InputEvents aimPoint, "no button", milliseconds, startTime
      @syntheticEventsWheel_InputEvents deltaX, deltaY, startTime + milliseconds + 100
    body = gesture
    if @_drivesByScript()
      body = =>
        return @_keepingTheGesture "a finger scrolls by swiping, a stroke whose every move is its own", gesture  if @fingerMode()
        @_wheelByScript (@screenPointAtFractionOf widget, fraction), deltaX, deltaY, milliseconds, startTime
    namesAScroller = widget? and @_takesScrollsItself widget, @fingerMode()
    # the first swipe of a translated wheel travels the wheel's own drag vector (its legs keep the
    # vector's signs, and the wheel's squelch leaves it on one axis), so that is the direction its latch
    # reads; a mouse's notch has none to state
    strokeDirection = if @fingerMode() then @_dragVectorOfWheel deltaX, deltaY else undefined
    @_aimingAt widget, "wheelOn", body, receiverTakesTheScroll: namesAScroller, strokeDirection: strokeDirection

  # A WHEEL NOTCH BY SCRIPT at `aimPoint` (screen): the pointer comes to rest there as the notch's move leaves it
  # (rule 2), then, in the queue (rule 3), what the notch does — the hand's dispatch hands it to the innermost
  # widget above what the pointer meets that answers scrolledBy (ActivePointerWdgt.wheelTakerAbove), and that
  # scroller takes the delta by its public scrolledBy, escalating at its travel limit as it does for a notch. The
  # aim the verb set is checked at the point as the notch's would be (_queueScriptAction).
  _wheelByScript: (aimPoint, deltaX, deltaY, milliseconds, startTime) ->
    # public-call-sanctioned: the pointer's rest is the L1 move primitive syntheticEventsMouseMove_InputEvents, a
    # buttonless move queued like a gesture's own (no core of its own: it IS the event synthesis).
    @syntheticEventsMouseMove_InputEvents aimPoint, "no button", milliseconds, startTime
    @_queueScriptAction (->
      taker = ActivePointerWdgt.wheelTakerAbove world.hand.topWdgtUnderPointer aimPoint
      # settling-call-sanctioned: a script's wheel notch, drained as its own queued event at event time, outside any
      # settle or pass: the delta handed to the scroller the dispatch picks, as processWheel hands it
      taker?.scrolledBy deltaX, deltaY, 0, false, 0, 0
    ), at: aimPoint

  # Click a SliderWdgt's TRACK (its background, OUTSIDE the button) at a point a fraction along its
  # length, to JUMP the slider button there. For a host's scroll bar — the @vBar / @hBar (both
  # SliderWdgts) of a host of scroll indicators, a viewport or a spreadsheet — this scrolls the host
  # to that position: SliderWdgt.pressBegan, when the slider's parent asks for the jump
  # (sliderTrackPressJumpsButton: every such host, and a prompt's rows panel), non-float-drags the
  # button to the click point (ActivePointerWdgt.nonFloatDragWdgtFarAwayToHere), and a click leaves it
  # there (a host's bar keeps the click itself, SliderWdgt.activated). `fraction`
  # is [fx, fy] of the slider's bounds — for a vertical scrollbar pass e.g. [0.5, 0.8] (80% down the
  # track); for a horizontal one [0.8, 0.5]. Queues input events — follow with `yield
  # "waitNoInputsOngoing"`. A slider whose parent asks for no jump ignores the track click (it escalates
  # the event) — that is the negative companion behaviour (sliderNotOnViewportBackground…). Composes
  # moveToAndClickAtFractionOf_InputEvents, so it verifies that the press lands on the slider or on
  # something inside it; sliderOrIdentifier may be a widget reference (e.g. doc.vBar) or a recorded
  # text-description identifier.
  clickOnSliderTrackAtFraction_InputEvents: (sliderOrIdentifier, fraction, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @moveToAndClickAtFractionOf_InputEvents sliderOrIdentifier, fraction, "left button", milliseconds, startTime

  # DRAG a SliderWdgt's button to a fractional position along its track — a press-drag-release ON THE
  # BUTTON (not the track). The button is a NON-float-drag child of the slider (SliderButtonWdgt.
  # detachesWhenDragged returns false while its parent is a SliderWdgt), so this moves the button within
  # the track via SliderButtonWdgt.nonFloatDragging, which calls SliderWdgt.updateValue -> setValue ->
  # the fire of its wiring every frame the value changes — so if the slider is wired to a target (via
  # "Connect to"), it drives target[setter](value) LIVE as it is dragged. This is the controller-DRAG
  # sibling of clickOnSliderTrackAtFraction_InputEvents (which only JUMPS the button via a track click, and
  # only when the slider's parent asks for the jump: a host of scroll indicators, a prompt's rows); a free-standing controller slider
  # responds to dragging its button, not to track clicks. The pointer goes from the centre of the THUMB A
  # PRESS MEETS to the `fraction` point, [fx, fy], of the FRAME A PRESS MEETS: the destination of the
  # drag along the track (for a vertical slider, vary fy; default sliders have smallestValueIsAtBottomEnd
  # false, so a larger fy = a larger value). For a slider that is a target where it is drawn (a plain
  # slider, a scroll indicator already fat) those are its button and its own bounds, read in its plane.
  # For a THIN scroll indicator they are the thumb and the frame its host gives it on the pointer's
  # arrival (_sliderFrameAndButtonAsPressed) -- flush with the host's scroll edge and the whole run long,
  # where the bar drawn at rest stands in from that edge and stops short of its side's ends -- so the
  # drag carries the thumb the same distance whatever the thin look on screen. The press itself is placed
  # by sliderButtonPressPoint, which keeps that centre wherever a press there takes the button. Queues
  # input events — follow
  # with `yield "waitNoInputsOngoing"`. sliderOrIdentifier may be a widget reference or a recorded
  # text-description identifier. Verifies that the press lands on the slider's BUTTON (a press on the
  # track beside it would page the bar instead of grabbing the thumb).
  dragSliderButtonToFraction_InputEvents: (sliderOrIdentifier, fraction, milliseconds = 1000, startTime = @stepTimeNow()) ->
    slider = @_widgetOfTarget sliderOrIdentifier
    @_aimingAt slider.button, "dragSliderButtonToFraction", =>
      if slider.indicatorIsIntangible?()
        {frame, button} = @_sliderFrameAndButtonAsPressed slider
        thumbCentre = new Point (button.left() + Math.round button.width() * 0.5), (button.top() + Math.round button.height() * 0.5)
        buttonCentre = @sliderButtonPressPoint slider, thumbCentre
        trackPoint = new Point (frame.left() + Math.round frame.width() * fraction[0]), (frame.top() + Math.round frame.height() * fraction[1])
      else
        buttonCentre = @sliderButtonPressPoint slider
        trackPoint = @screenPointAtFractionOf slider, fraction
      gesture = => @_dragChromeFromTo_InputEvents buttonCentre, trackPoint, milliseconds, startTime
      return gesture()  unless @_drivesByScript()
      return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
      @_slideByScript slider, buttonCentre, trackPoint, milliseconds, startTime

  # A SLIDER'S BUTTON DRAGGED, BY SCRIPT (dragSliderButtonToFraction in script mode, under a mouse): the pointer comes
  # to rest where the drag's release would (rule 2), then ONE queued action (rule 3), its aim checked at the press
  # point as the press's is: the press's effects (_whatAPressDoesAt) and its raise (SliderButtonWdgt.pressBegan, its
  # click the same), then the button slid by the pointer's travel, carried into its plane, by its public slideTo,
  # what each step of its drag does, then the drag's end (SliderButtonWdgt.endOfNonFloatDrag), which puts the
  # button on its value's own spot whatever path the drag took -- and the release's (tooltips, the fresh pop-ups; a
  # slider's button names no editor focus, and a drag's release puts no menu away). The travel is read in the thumb's geometry as the drag's press met it: a thin scroll indicator stands
  # fat by then, the pointer resting on it.
  _slideByScript: (slider, pressPoint, dropPoint, milliseconds, startTime) ->
    # public-call-sanctioned: the pointer's rest is the L1 move primitive syntheticEventsMouseMove_InputEvents, a
    # buttonless move queued like a gesture's own (no core of its own: it IS the event synthesis).
    @syntheticEventsMouseMove_InputEvents dropPoint, "no button", milliseconds, startTime
    @_queueScriptAction (=>
      @_whatAPressDoesAt pressPoint
      button = slider.button
      button.bringToForeground()
      travel = (button.screenPointToMyPlane dropPoint).subtract button.screenPointToMyPlane pressPoint
      target = button.position().add travel
      # settling-call-sanctioned: a script's slider drag, drained as its own queued event at event time, outside any
      # settle or pass: the drag's steps
      button.slideTo target
      button.endOfNonFloatDrag()
      @_whatAReleaseDoesFirst()
    ), at: pressPoint

  # WHERE A PRESS TAKES A SLIDER'S BUTTON (a scrollbar's thumb), on the screen. `preferred` is the
  # point a verb would aim at, the button's centre as it measures it; it is KEPT whenever a press
  # there takes the button, so no aim that already worked moves, and otherwise a point that does is
  # found:
  #   - a plain slider's button is where it is drawn, so the point is asked of the product's own hit
  #     test (_topWdgtAtScreenPoint), falling back to the button's first exposed point — the
  #     openOwnMenuOf idiom (_exposedScreenPointOf);
  #   - a THIN scroll indicator's button is not: at rest it is intangible, and the pointer's arrival
  #     (a finger's own down, a mouse's approach) fattens the bar before the press is dispatched, so
  #     the press meets the FAT thumb, wider and placed differently. Its box is the host's to
  #     answer (ScrollIndicatorHostWdgt.buttonScreenBoxOnArrival, the derivation its arrange commits). Aimed at
  #     the thin thumb's centre, a press can land on the track beside the fat one, where it pages the
  #     bar and drags a thumb teleported under it instead of the one the verb meant to grab.
  # A public locator so a macro can aim a press of its own at a thumb (`@moveToAndMouseDown_InputEvents`).
  sliderButtonPressPoint: (slider, preferred = @screenPointAtFractionOf slider.button, [0.5, 0.5]) ->
    if slider.indicatorIsIntangible?()
      box = slider.parent.buttonScreenBoxOnArrival slider
      return preferred if box.containsPoint preferred
      return new Point (box.left() + Math.round box.width() * 0.5), (box.top() + Math.round box.height() * 0.5)
    return preferred if (@_topWdgtAtScreenPoint preferred) is slider.button
    @_exposedScreenPointOf slider.button

  # Drag a slider's button by the displacement a verb measured between two screen points of it:
  # pressed where a press takes the button (sliderButtonPressPoint, preferring `seenFrom`), and
  # released that same displacement further on. Verifies that the press lands on the button. In script
  # mode, under a mouse, the button slid by that drag's travel (_slideByScript), as
  # dragSliderButtonToFraction's is: so a list's row brought into view by its bar's thumb
  # (bringListItemInView, nudgeListTowardItem) is brought by script.
  _dragSliderButtonFromTo_InputEvents: (slider, seenFrom, seenTo, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_aimingAt slider.button, "a slider-button drag", =>
      from = @sliderButtonPressPoint slider, seenFrom
      to = if from is seenFrom then seenTo else from.add seenTo.subtract seenFrom
      gesture = => @_dragChromeFromTo_InputEvents from, to, milliseconds, startTime
      return gesture()  unless @_drivesByScript()
      return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
      @_slideByScript slider, from, to, milliseconds, startTime

  # Clipboard CUT / COPY / PASTE for the text holding the selection (WorldWdgt.textHoldingSelection: the active
  # editing caret's, or one a drag selected in with no caret, which a copy reads and a cut leaves as it is), driven
  # through the INPUT-EVENT QUEUE like the browser's real clipboard events (oncut/oncopy/onpaste →
  # ClipboardInputEvent.fromBrowserEvent → queue → world.caret.process{Cut,Copy,Paste}). Fizzygum keeps NO internal
  # clipboard and synthetic Meta+x/c/v can't fire the OS clipboard, so the TEXT is carried in the event itself (a
  # macro-local variable): cutSelection_InputEvents / copySelection_InputEvents read the current selection, RETURN it
  # (so you can paste it back later), and enqueue a Cut/CopyInputEvent carrying it; pasteText_InputEvents enqueues a
  # PasteInputEvent. The selection is read SYNCHRONOUSLY (it still exists at call time); the cut/paste itself happens
  # when the event is consumed. Select first (e.g. Shift+Arrow) and `yield "waitNoInputsOngoing"`, then call these and
  # `yield "waitNoInputsOngoing"` again before a screenshot.
  cutSelection_InputEvents: (startTime = @stepTimeNow()) ->
    @_selectionToClipboardEvent_InputEvents CutInputEvent, startTime

  copySelection_InputEvents: (startTime = @stepTimeNow()) ->
    @_selectionToClipboardEvent_InputEvents CopyInputEvent, startTime

  # Shared body of cut/copySelection_InputEvents: read the current selection synchronously (it still exists
  # at call time), enqueue a Cut/Copy event CARRYING that text (Fizzygum keeps no internal clipboard — see the
  # comment above), and RETURN the text so the caller can paste it back. `eventClass` is CutInputEvent or
  # CopyInputEvent, passed as a value; both still load and are ordered correctly (build.js bundles every class;
  # the dependency finder orders by new/extends edges, and each carries its own `extends
  # ClipboardInputEvent` edge — so dropping the two literal `new`s here changes nothing).
  #   In script mode (src/macros/CLAUDE.md, "Drive mode") a cut is ONE queued action through the caret's own funnel,
  # the one its event takes (CaretWdgt.processCut); a copy changes nothing in the world (its event has no processEvent:
  # the browser's clipboard is written as the browser's event is read), so it queues nothing at all.
  _selectionToClipboardEvent_InputEvents: (eventClass, startTime = @stepTimeNow()) ->
    text = world.textHoldingSelection()?.selection()
    if @_drivesByScript()
      @_queueScriptAction (-> world.caret?.processCut text)  if eventClass is CutInputEvent
      return text
    @_queueInputEvent new eventClass text, true, startTime
    text

  # In script mode ONE queued action through the caret's own funnel, the one the paste event takes
  # (CaretWdgt.processPaste).
  pasteText_InputEvents: (text, startTime = @stepTimeNow()) ->
    return @_queueScriptAction (-> world.caret?.processPaste text)  if @_drivesByScript()
    @queueInputEvent new PasteInputEvent text, true, startTime

  # WHERE A SYNTHESISED PRESS GRABS A HANDLE, and where its drag must then end. Answers the
  # [pressPoint, dropPoint] pair both handle-drag verbs push, in SCREEN coordinates.
  #
  # A handle reacts on the shape its appearance answers, and every handle answers its whole box (a
  # halo's and a frame's grip alike), so the centre is deep inside the shape and
  # the centre IS the press point — including the rotate handle, whose gesture reads the RAW pointer's
  # angle about the target's anchor, so moving its press point would move the angle it measures.
  #
  # A corner resizer is pressed a quarter-box deeper into its corner than its centre: a point well
  # inside a plain handle's box and a frame grip's square alike, so one aim serves both, and one the
  # drag vector does not depend on (the destination shifts with it, below).
  #
  # Those are the PREFERRED points: the press goes where _handlePressPoint finds a press takes the
  # handle, which is the preferred point whenever a press there already meets it.
  #
  # The destination shifts by the SAME on-screen vector the press point sits off the centre, so the
  # drag vector — hence the extent the gesture produces — is the centre-to-destination one the caller
  # asks for, and the handle's CENTRE still lands on the destination. A press AT the centre shifts
  # nothing, and the destination is handed on exactly as given. localPointToScreen forward-maps
  # through any enclosing non-identity island (affine transforms §6 4A-2), so a handle inside a
  # scaled/rotated island is pressed where it actually renders and the shift is mapped with it; both
  # operands then carry the same vector through the hand's map into the handle's plane, which cancels it exactly.
  _handlePressAndDropPoints: (handle, destination) ->
    screenCentre = handle.localPointToScreen handle.center()
    preferred =
      if handle.type is "resizeBothDimensionsHandle"
        handle.localPointToScreen handle.center().add handle.extent().floorDivideBy 4
      else
        screenCentre
    pressPoint = @_handlePressPoint handle, preferred
    shift = pressPoint.subtract screenCentre
    return [pressPoint, destination]  if shift.isZero()
    [pressPoint, (destination.add shift)]

  # WHERE A PRESS TAKES A HANDLE, on the screen. `preferred` — the point the handle verbs aim at (see
  # _handlePressAndDropPoints) — is KEPT whenever a press there meets the handle, so no aim that
  # already works moves. Otherwise the handle's box is scanned from its ANCHORED corner (or edge
  # middle, HandleWdgt's cornerSpec) inward — an 8×8 grid, nearest first — for the first point a press
  # meets: where a handle overlaps others (a halo on a widget too small for five plates) the part of
  # it nothing covers lies toward the corner it is anchored to.
  #   A ROTATE handle's point is never moved: its gesture reads the raw pointer's angle about the
  # target's anchor (HandleWdgt._pointerAngleToTargetAnchorDegrees), so a different press point is a
  # different rotation. A rotate handle a press cannot meet where the verb aims is a fault to raise,
  # and so is a handle no sampled point of which a press meets.
  #   "Meets" is the aim check's own question for the run's pointer kind (_pressMeetsWidget), so the
  # answer holds for the press the run makes.
  _handlePressPoint: (handle, preferred) ->
    return preferred  if @_pressMeetsWidget preferred, handle
    if handle.type is "rotateHandle"
      throw new Error "a press at (#{preferred.x}, #{preferred.y}) does not meet #{handle}, and a rotate handle's press point is never moved — its gesture reads the pointer's angle about the target's anchor"
    anchor = switch handle.cornerSpec?.anchor
      when "topLeft" then handle.topLeft()
      when "rightMiddle" then handle.rightCenter()
      when "bottomMiddle" then handle.bottomCenter()
      else handle.bottomRight()
    candidates = []
    for row in [0...8]
      for column in [0...8]
        candidates.push new Point (handle.left() + Math.round((column + 0.5) * handle.width() / 8)), (handle.top() + Math.round((row + 0.5) * handle.height() / 8))
    candidates.sort (a, b) -> (a.distanceTo anchor) - (b.distanceTo anchor)
    for candidate in candidates
      screenPoint = @_screenPixelOf handle, candidate
      return screenPoint  if @_pressMeetsWidget screenPoint, handle
    throw new Error "no sampled point of #{handle} meets a press — something else covers every one"

  # A PRESS-DRAG-RELEASE THE CALLER KNOWS LANDS ON CHROME — a handle, a slider's button, a
  # scrollbar's thumb — where a drag is that surface's OWN gesture and nothing competes for it. That
  # is precisely what the hand's `ownsDragsStartingOnMe` answers when it decides whether a touch
  # press arms at once, so a FINGER needs no hold here (ruling I2: a hold is demanded only where a
  # plain drag would already mean scroll) and gets a plain touch drag. The verbs below reach this
  # instead of the plain press-drag-release because they LOCATE the chrome themselves and therefore
  # know what they press; a hold there would open that surface's own context menu for the moment
  # before the drag dismissed it again. For a mouse this IS the plain press-drag-release, unchanged.
  _dragChromeFromTo_InputEvents: (pressPoint, dropPoint, milliseconds = 1000, startTime = @stepTimeNow(), numberOfEventsPerMillisecond = 1) ->
    # public-call-sanctioned: both are L1 event-synthesis primitives (they push queued strokes, not
    # any settling/orchestration) — this helper only CHOOSES between the two by pointer kind, and is
    # the same call each chrome verb below made inline before the choice was factored here.
    if @fingerMode()
      return @syntheticEventsTouchDrag_InputEvents pressPoint, dropPoint, MacroToolkit.dragFloorMs, startTime, numberOfEventsPerMillisecond
    @syntheticEventsMouseMovePressDragRelease_InputEvents pressPoint, dropPoint, milliseconds, startTime, numberOfEventsPerMillisecond

  # AN ITEM'S GRIP DRAGGED TO A POINT (ItemGripWdgt: a press on it lifts the item of a document it stands beside, and
  # the release drops it there), the press verified on the grip. The grip owns the drags that start on it, so a
  # finger's press arms at once, and a finger's gesture is a plain touch drag, as on every chrome a verb knows it
  # presses (_dragChromeFromTo; a hold would be no part of it); a mouse's is dragWidgetTo's float-drag, by script in
  # script mode (the lift of what the grip answers, the item).
  dragItemGripTo_InputEvents: (grip, dropPoint, milliseconds = 1000, startTime = @stepTimeNow()) ->
    return @dragWidgetTo_InputEvents grip, dropPoint, milliseconds: milliseconds, startTime: startTime  unless @fingerMode()
    @_aimingAt grip, "dragItemGripTo", =>
      gesture = => @_dragChromeFromTo_InputEvents (@pressPointOf grip), dropPoint, milliseconds, startTime
      return gesture()  unless @_drivesByScript()
      @_keepingTheGesture "a finger places the hand only by touching", gesture

  # Drag a resize/move HANDLE (one of the handles shown after a widget's "Resize/move…" menu
  # item) to a destination Point (the handle's centre lands there). Handles resize/move the target
  # via NON-float dragging (HandleWdgt.nonFloatDragging → setExtent / moveTo), so this is a real
  # press-drag-release. handleType picks the handle: "resizeBothDimensionsHandle" (bottom-right
  # corner — resizes both dimensions), "moveHandle", "resizeHorizontalHandle", "resizeVerticalHandle".
  # Verifies that the press lands on that handle. In script mode (under a mouse) what the handle's drag asks of its
  # target for the drag's displacement in the handle's plane (HandleWdgt.nonFloatDragging), by the target's public
  # setters (_dragHandleByScript): its extent (by what the handle asks, extentMyDragAsksOfMyTarget), its position, its
  # width or its height. A rotation by the halo's handle turns by the pointer's angle about the island's anchor, read
  # in the screen plane, which no public method takes: it keeps its gesture, counted as kept with that reason.
  dragResizeMoveHandleTo_InputEvents: (handleType, destination, milliseconds = 1000, startTime = @stepTimeNow()) ->
    handle = world.topWdgtSuchThat (item) -> (item instanceof HandleWdgt) and (item.type == handleType)
    @_aimingAt handle, "dragResizeMoveHandleTo", =>
      [pressPoint, dropPoint] = @_handlePressAndDropPoints handle, destination
      delta = (handle.screenPointToMyPlane dropPoint).subtract handle.screenPointToMyPlane pressPoint
      change = switch handleType
        when "resizeBothDimensionsHandle" then (target) -> target.setExtent handle.extentMyDragAsksOfMyTarget target.extent().add delta
        when "moveHandle" then (target) -> target.moveTo target.position().add delta
        when "resizeHorizontalHandle" then (target) -> target.setWidth target.width() + delta.x
        when "resizeVerticalHandle" then (target) -> target.setHeight target.height() + delta.y
      if change?
        return @_dragHandleByScript handle, pressPoint, dropPoint, milliseconds, startTime, change
      rotation = => @_dragChromeFromTo_InputEvents pressPoint, dropPoint, milliseconds, startTime
      return rotation()  unless @_drivesByScript()
      @_keepingTheGesture "a rotation by the halo's handle turns by the pointer's angle about its target's anchor, which no public method takes", rotation

  # Float-DRAG a widget (by reference, or by a recorded text-description identifier) and drop it at a
  # destination — a Point, or another widget / identifier (dropped on that target's centre). Presses at
  # the widget's centre, or where `opts.grabbedAt` says, a fraction [fx, fy] of the widget (screenPointAtFractionOf:
  # a slider taken by its track, a part of a composite, a corner something else covers the centre of), and drags
  # past the grab threshold so the widget is picked up onto the hand, then releases over the destination. Use it to
  # drop a widget INTO a container that accepts drops — e.g. a DocumentViewport with editing enabled re-parents the
  # dropped widget as a flowing paragraph. `opts.milliseconds` is the drag's span (1000), `opts.startTime` its
  # start (the step's time).
  # Verifies that the press — the one that picks the widget up — lands on it or on something inside
  # it; where the drop lands is the destination's business, and is not checked.
  dragWidgetTo_InputEvents: (widgetOrIdentifier, destination, opts = {}) ->
    source = @_widgetOfTarget widgetOrIdentifier
    milliseconds = opts.milliseconds ? 1000
    startTime = opts.startTime ? @stepTimeNow()
    @_aimingAt source, "dragWidgetTo", =>
      dropPoint = if destination instanceof Point then destination else @screenPointAtFractionOf destination, [0.5, 0.5]
      pressPoint = if opts.grabbedAt? then @screenPointAtFractionOf source, opts.grabbedAt else source.localPointToScreen source.center()
      gesture = => @syntheticEventsMouseMovePressDragRelease_InputEvents pressPoint, dropPoint, milliseconds, startTime
      return gesture()  unless @_drivesByScript()
      return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
      @_carryByScript pressPoint, dropPoint, milliseconds, startTime, gesture: gesture

  # A FLOAT-DRAG, BY SCRIPT (dragWidgetTo in script mode, under a mouse), in the gesture's moments, each where the
  # gesture has it: the pointer comes to rest at the press point (rule 2), travels on to where the drag's lift begins
  # (_whereTheDragLifts: a creator's product comes onto the hand CENTRED under it and kept on the desktop, so that
  # place is in the picture -- measured: lifted at the press, DrawingTakesNoClickPlacedWidget's new text stood 7 px
  # off, kept further from the desktop's edge), and ONE queued action LIFTS there (rule 3), its aim checked at the
  # press point as the press's is -- the press's effects (_whatAPressDoesAt), its climb's raise, and the lift the drag
  # makes of the root the press meets, carried by the point the press went down on (ActivePointerWdgt.
  # liftAsADragLifts: a template's copy, a switcheroo's stand-in centred under the hand, an island's figure); then the
  # hand CARRIES it to the drop point, a buttonless move over the gesture's span, the cycles of the carry passing as a
  # drag's do; then a second action DROPS it, the release's effects (tooltips, the fresh pop-ups) and the hand's drop
  # (its receiver, its focus; a drop's release puts no menu away), WAITING as a release waits where landing would
  # stamp text whose letters are not in yet (measured: ColdTextDroppedOnADrawingStampsItsLetters, whose subject is
  # that wait, failed it with a lift and a drop in one action). Points are whole pixels, as the gesture's events carry
  # them. Whether the stroke LIFTS is decided as it is queued, so the gesture can still be queued where it would not:
  # a stroke whose path never travels as far as a lift needs (a click), a press on a widget no drag lifts (a
  # non-float drag: a slider's, a handle's, a pane's), or a world not standing yet, events still queued before this
  # one -- each kept, counted, with its reason: `opts.gesture`, the verb's gesture, answered as _keepingTheGesture
  # answers it (a generator where the gesture yields, a dwell's linger); true where it queued the carry. `opts.lingerMs`
  # is how long, in event time, the gesture holds still at the drop point before its release (a dwell's linger): the
  # drop stands that much later (_queueScriptAction's `afterMs:`).
  _carryByScript: (pressPoint, dropPoint, milliseconds, startTime, opts = {}) ->
    notByScript = (why) => @_keepingTheGesture why, opts.gesture
    return notByScript "the world its press meets is not standing yet: events are queued before it"  unless world.inputEventsQueue.isEmpty()
    root = (world.hand.topWdgtUnderPointer pressPoint).findRootForGrab()
    return notByScript "no drag lifts what its press meets: its drag is a non-float one"  unless root? and root isnt world and (root.isTemplate or root.detachesWhenDragged())
    liftAt = @_whereTheDragLifts pressPoint, dropPoint, milliseconds, (world.hand.travelBeforeALiftOf root, "mouse")
    return notByScript "a stroke within the grab threshold is a click, not a lift"  unless liftAt?
    pressAt = pressPoint.round()
    dropAt = dropPoint.round()
    hopMs = MacroToolkit.stepGapMs
    # public-call-sanctioned: the pointer's rest, its travel to the lift and the carry are the L1 move primitive
    # syntheticEventsMouseMove_InputEvents, buttonless moves queued like a gesture's own (no core of their own),
    # each starting where and when the one before it ends (unscaled times: the chokepoint scales them).
    @syntheticEventsMouseMove_InputEvents pressAt, "no button", milliseconds, startTime
    # public-call-sanctioned: as above
    @syntheticEventsMouseMove_InputEvents liftAt, "no button", hopMs, startTime + milliseconds, 1, pressAt  unless liftAt.equals pressAt
    @_queueScriptAction (=>
      pressed = @_whatAPressDoesAt pressAt
      pressed.bringToForeground()
      lifting = pressed.findRootForGrab()
      throw new Error "SCRIPT CARRY: the press at #{pressAt} meets #{lifting}, which no drag lifts, where it met a widget one lifts as the carry was queued"  unless lifting.isTemplate or lifting.detachesWhenDragged()
      world.hand.liftAsADragLifts lifting, liftAt.subtract pressAt
    ), at: pressAt
    # public-call-sanctioned: as above
    @syntheticEventsMouseMove_InputEvents dropAt, "no button", milliseconds, startTime + milliseconds + hopMs, 1, liftAt
    landingWaits = (event) -> world.hand.landingWouldBakeColdText { worldX: dropAt.x, worldY: dropAt.y, time: event.time }
    @_queueScriptAction (=>
      @_whatAReleaseDoesFirst()
      # settling-call-sanctioned: a script's carry, drained as its own queued event at event time, outside any settle
      # or pass: the drop the release makes, where the hand rests
      world.hand.drop()
    ), at: dropAt, waitsWhile: landingWaits, afterMs: opts.lingerMs ? 0
    true

  # WHERE THE GESTURE'S DRAG LIFTS what its press meets: the first point of the drag's sampled path (the
  # press-drag-release's own, syntheticEventsMouseMovePressDragRelease_InputEvents: the same span and count, so the
  # same points at every speed) that has travelled `travel` from the press (ActivePointerWdgt.travelBeforeALiftOf: the
  # grab threshold, or none), the hand's own test (checkDraggingThreshold). Undefined where the path never travels that
  # far: the stroke is a click.
  _whereTheDragLifts: (pressPoint, dropPoint, milliseconds, travel) ->
    pressAt = pressPoint.round()
    dragSpan = @queuedDragSpan()
    liftAt = undefined
    @_sampleMovePath pressPoint, dropPoint, dragSpan, 0, milliseconds / dragSpan, (time, x, y) ->
      at = new Point x, y
      liftAt ?= at  if (pressAt.distanceTo at) >= travel
    liftAt

  # A right click on the widget (moveToAndClick's, which a script mode plays as the widget's own request for its
  # context menu: _rightClickByScript).
  openMenuOf_InputEvents: (widget, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @moveToAndClick_InputEvents widget, "right button", milliseconds, startTime

  # Open a widget's OWN context menu even where its children cover its centre (a panel full of
  # windows): right-click a spot where the widget ITSELF is what a press would hit — its centre
  # when that is exposed (exactly what openMenuOf aims at), else the first exposed point of an 8×8
  # grid over it, row by row. A test then says "the panel's menu" instead of aiming at the panel's
  # background by a fraction that the next layout change moves onto a child. A widget with no
  # exposed point is a fault to raise, not a click to place on whatever covers it. Verifies, when the
  # press drains, that it still lands on the widget itself or on something inside it (the WORLD's own
  # menu: on the bare desktop).
  openOwnMenuOf_InputEvents: (widget, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @_aimingAt widget, "openOwnMenuOf", =>
      @moveToAndClick_InputEvents (@_exposedScreenPointOf widget), "right button", milliseconds, startTime

  _exposedScreenPointOf: (widget) ->
    centre = widget.localPointToScreen widget.center()
    return centre if (@_topWdgtAtScreenPoint centre) is widget
    for row in [0...8]
      for column in [0...8]
        candidate = widget.localPointToScreen new Point (widget.left() + Math.round((column + 0.5) * widget.width() / 8)), (widget.top() + Math.round((row + 0.5) * widget.height() / 8))
        return candidate if (@_topWdgtAtScreenPoint candidate) is widget
    throw new Error "no sampled point of #{widget} is exposed to a press — something else covers every one"

  # THE SCREEN PIXEL a press aimed at this point of a widget's plane lands on: the point carried up
  # through every mapping ancestor (localPointToScreen), rounded as both pointer kinds round a press.
  _screenPixelOf: (widget, pointInItsPlane) ->
    (widget.localPointToScreen pointInItsPlane).round()

  # Does a press at this screen point meet `widget` — the widget itself or one inside it? The aim
  # check's own question (_widgetAPressMeets) for the run's pointer kind, asked of the whole pixel the
  # press lands on, so a locator that asks it answers for the press the run makes.
  _pressMeetsWidget: (screenPoint, widget) ->
    hit = @_widgetAPressMeets screenPoint.round(), @fingerMode()
    hit? and widget.isAncestorOf hit

  # Close a FrameWdgt by clicking the close button (the X) in its window bar. Every FrameWdgt builds
  # a `.closeButton` (a CloseIconButtonWdgt at its top-left); clicking it runs the button's actOnClick
  # → the window's closeFromFrameBar()/close(). The reusable window-chrome pattern: get a window (by a
  # kept reference, or by class + its `internal` flag) and close it through its real control button, as
  # a user would. Queues input events — follow with `yield "waitNoInputsOngoing"`.
  # In script mode the window closes by the method its close button's click ends in, closeButtonInBarPressed
  # (_clickByScript).
  closeWindow_InputEvents: (windowWidget) ->
    return @moveToAndClick_InputEvents windowWidget.closeButton  unless @_drivesByScript()
    @_clickByScript windowWidget.closeButton, "closeWindow", -> windowWidget.closeButtonInBarPressed()

  # Collapse or uncollapse a FrameWdgt by clicking the collapse/uncollapse control in its window bar.
  # A frame whose strip offers collapsing builds a `.collapseUncollapseSwitchButton` (a SwitchButtonWdgt
  # that toggles between a CollapseIconButtonWdgt and an UncollapseIconButtonWdgt): clicking it when
  # expanded collapses the window to just its bar (contents.collapse()), and clicking it again — the
  # switch shows the uncollapse icon while the window is collapsed — restores it. So this one verb both
  # collapses and uncollapses, depending on the window's current state. Every frame offers it but a
  # pop-up (a menu's strip carries its title alone) and an expanded docked band no thicker than its
  # strip, which collapsing would free nothing of (FrameWdgt._offersCollapse): such a frame's
  # `.collapseUncollapseSwitchButton` is undefined, and the verb refuses it by name, NO COLLAPSE PIECE,
  # rather than aim a press at nothing. The window-chrome sibling of closeWindow_InputEvents. Queues
  # input events — follow with `yield "waitNoInputsOngoing"`.
  collapseOrUncollapseWindow_InputEvents: (windowWidget) ->
    piece = windowWidget.collapseUncollapseSwitchButton
    throw new Error "NO COLLAPSE PIECE: #{windowWidget}'s strip offers none to press — a pop-up offers none, nor does a docked band no thicker than its strip, which collapsing would free nothing of"  unless piece?
    return @moveToAndClick_InputEvents piece  unless @_drivesByScript()
    # in script mode by the method the switch's shown face ends in, read when the action drains (_clickByScript)
    @_clickByScript piece, "collapseOrUncollapseWindow", ->
      if windowWidget.contents.collapsed then windowWidget.uncollapseButtonInBarPressed() else windowWidget.collapseButtonInBarPressed()

  # RESIZE A FRAME BY ITS OWN GRIP so its EXTENT changes by exactly `extentDelta` (positive grows).
  # The grip's centre travels by the delta: a resize handle keeps the offset it was grabbed at
  # (HandleWdgt.nonFloatDragging places its top-left at the pointer less that offset) and sizes its
  # target out to its own far corner, so the target's extent changes by exactly the pointer's
  # displacement. Stated as the extent it produces, the gesture does not depend on the grip's size,
  # its inset from the corner, or where on it the press lands — all of which a destination for the
  # grip's centre bakes in. The delta is in the frame's own plane, carried to the screen through any
  # island or scrolled pane like every aim. The frame's layout keeps the last word on a dimension it
  # does not size freely: a content that dictates its own height (wrapping text) takes the width and
  # sets the height itself, a minimum extent stands, and a window stops at the smallest extent its titled
  # strip's pieces and its docked bars stay usable at (FrameWdgt.smallestExtentKeepingMyControlsUsable,
  # the grip's own floor). Verifies that the press lands on the grip.
  resizeWindowBy_InputEvents: (frame, extentDelta, milliseconds = 1000, startTime = @stepTimeNow()) ->
    resizer = frame.resizer
    @_aimingAt resizer, "resizeWindowBy", =>
      [pressPoint, dropPoint] = @_handlePressAndDropPoints resizer, (resizer.localPointToScreen resizer.center().add extentDelta)
      @_resizeByGrip resizer, extentDelta, pressPoint, dropPoint, milliseconds, startTime

  # RESIZE A FRAME BY ITS OWN GRIP to exactly `extent`: resizeWindowBy_InputEvents by the difference
  # from the extent it has now, so a resize round trip lands back on the extent it started from (from an
  # extent at or above the frame's grip floor: below it, the drag's first pixel takes the frame up to it).
  resizeWindowTo_InputEvents: (frame, extent, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @resizeWindowBy_InputEvents frame, (extent.subtract frame.extent()), milliseconds, startTime

  # RESIZE A WIDGET BY ITS OWN HALO GRIP so its EXTENT changes by exactly `extentDelta` (positive
  # grows): the halo twin of resizeWindowBy_InputEvents. The grip is the corner resizer the
  # "Resize/move…" menu item gives the widget (or one a handle's "Attach" put on it) — found
  # among the widget's OWN children by its type (the front-most, the one a press reaches), so the
  # test names the widget it resizes rather than whichever handle of that type is topmost in the
  # world. A widget showing no such grip is a fault to raise: the menu item puts the halo on the
  # nearest free-floating ancestor of an embedded widget, not on the widget itself. The grip's
  # centre travels by the delta: the handle keeps the offset it was grabbed at
  # (HandleWdgt.nonFloatDragging) and sizes its target out to its own far corner, so the extent
  # changes by exactly the pointer's displacement — whatever the grip's size, its inset from the
  # corner, or where on it the press lands. The delta is in the widget's own plane, carried to the
  # screen through any island or scrolled pane like every aim. The widget's layout keeps the last
  # word on a dimension it does not size freely (wrapping text sets its own height, a minimum
  # extent stands). Verifies that the press lands on the grip.
  resizeWidgetBy_InputEvents: (widget, extentDelta, milliseconds = 1000, startTime = @stepTimeNow()) ->
    grips = widget.children.filter (child) -> child.type is "resizeBothDimensionsHandle"
    if grips.length is 0
      throw new Error "#{widget} shows no corner resize handle — open its \"Resize/move…\" first"
    grip = grips[grips.length - 1]
    @_aimingAt grip, "resizeWidgetBy", =>
      [pressPoint, dropPoint] = @_handlePressAndDropPoints grip, (grip.localPointToScreen grip.center().add extentDelta)
      @_resizeByGrip grip, extentDelta, pressPoint, dropPoint, milliseconds, startTime

  # A RESIZE BY A CORNER GRIP (resizeWindowBy, resizeWidgetBy): the drag of the grip, by script the target's new
  # extent, the one the grip's drag asks of it for the displacement (HandleWdgt.extentMyDragAsksOfMyTarget: a frame's
  # floor), set by its public setExtent (_dragHandleByScript).
  _resizeByGrip: (grip, extentDelta, pressPoint, dropPoint, milliseconds, startTime) ->
    @_dragHandleByScript grip, pressPoint, dropPoint, milliseconds, startTime, (target) ->
      # settling-call-sanctioned: a script's grip drag, run inside its queued action at event time, outside any settle
      # or pass (_dragHandleByScript): the extent the drag asks, set by the target's public setter
      target.setExtent grip.extentMyDragAsksOfMyTarget target.extent().add extentDelta

  # A HANDLE'S DRAG (a corner grip's, a halo's resize or move handle's): by gesture, the handle dragged from
  # `pressPoint` to `dropPoint` (screen); in script mode, under a mouse, what that stroke does, by public calls. The
  # pointer comes to rest where the release would (rule 2), then ONE queued action (rule 3), its aim checked at the
  # press point as the press's is: the press's effects at the handle (_whatAPressDoesAt) and its climb's one raise,
  # the handle's target brought to the foreground (HandleWdgt.pressBegan: the climb stops at a handle); the drag's
  # beginning (HandleWdgt.noteDragOfMyTargetBegins: where the target stands); `change`, handed the target, what the
  # drag asks of it, by its public setters; the drag's end (HandleWdgt.endOfNonFloatDrag: the target's proportions
  # re-recorded, its surface told of the step); and the release's: tooltips, the fresh pop-ups, and the focus its click
  # names where it lands on the handle again (a grip's own click is a collapsed bar's tap, which a drag is not). No
  # menu is put away: a drag's release puts none away. Kept under a finger, which places the hand only by touching.
  _dragHandleByScript: (handle, pressPoint, dropPoint, milliseconds, startTime, change) ->
    gesture = => @_dragChromeFromTo_InputEvents pressPoint, dropPoint, milliseconds, startTime
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "a finger places the hand only by touching", gesture  if @fingerMode()
    # public-call-sanctioned: the pointer's rest is the L1 move primitive syntheticEventsMouseMove_InputEvents, a
    # buttonless move queued like a gesture's own (no core of its own: it IS the event synthesis).
    @syntheticEventsMouseMove_InputEvents dropPoint, "no button", milliseconds, startTime
    @_queueScriptAction (=>
      @_whatAPressDoesAt pressPoint
      target = handle.target
      target.bringToForeground()
      # the drag's first sample: where the target stands, read before the change (HandleWdgt.noteDragOfMyTargetBegins)
      handle.noteDragOfMyTargetBegins()
      # what the drag asks of the target, by its public setters, at event time
      change target
      handle.endOfNonFloatDrag()
      @_whatAReleaseDoesFirst()
      released = world.hand.topWdgtUnderPointer dropPoint
      released = released.parent  while released? and not released.activated?
      # settling-call-sanctioned: the release's focus, in the same queued event: the click names the handle it lands on
      world.hand.focusAsAClickOn handle  if released is handle
    ), at: pressPoint

  # WHERE A PRESS TAKES HOLD OF A FRAME BY ITS TITLE STRIP, on the screen — the point every title-drag
  # verb presses — answered with the strip PIECE a press there meets, as { point, piece }: the piece is
  # the receiver the verb's aim check holds that press to.
  #   The strip a user takes hold of is the title text and the strip background, exactly the two the
  # bar's own gesture counts as the strip rather than as a piece (FrameBarWdgt._clickIsAPiecePress):
  # the bar itself is never what a press meets (FrameBarWdgt.catchesPointerAt), and a button piece is
  # a control whose own gesture is a tap. A point counts only when the grab a press there starts lifts
  # THIS frame (findRootForGrab), so a frame inside another, or docked in a host's band, is taken by
  # its own strip and never by its holder's -- outside content in view mode: a frame standing in such
  # content gives itself up to no grab (Widget.grabsToParentWhenDragged), a press on its strip takes
  # hold of the content's window, and no point of its strip counts. Nor does a point of a band's
  # strip while its host, viewing, keeps it in place (FrameWdgt.wantsDetachOfChild): a press there
  # takes hold of the host.
  #   `preferred`, when given, is KEPT whenever it counts, so an aim that already works never moves.
  # Otherwise, in order: the title's centre, while the title SHOWS (_titleShowsOn) and a press there
  # meets it; the strip background's centre; the first of 32 points along the background's centre
  # line, down its LENGTH whichever way the strip runs, a press meets — a strip whose middle a
  # centred button covers (the grip of a band deeper than its strip, a toolbar window's bar down its
  # side) is still taken by its uncovered margin. A frame offering none of these has no strip to take
  # hold of, which is a fault to raise, naming the frame, never a press to place on whatever covers it.
  #   Each candidate is the whole pixel a press lands on (rounded, as both pointer kinds round a press)
  # and "meets" is the aim check's own question for the run's pointer kind (_widgetAPressMeets), so the
  # answer holds for the press the run actually makes. A side-effect-free locator — it reads the live
  # tree and queues nothing — so a macro can aim a press of its own at a strip: `@pressMustLandOn
  # grab.piece`, then press at `grab.point`.
  titleGrabPoint: (frame, preferred) ->
    if preferred?
      piece = @_stripPieceAPressGrabsBy frame, preferred
      return { point: preferred, piece: piece }  if piece?
    if @_titleShowsOn frame
      title = frame.bar.label
      titleCentre = @_screenPixelOf title, title.center()
      return { point: titleCentre, piece: title }  if (@_stripPieceAPressGrabsBy frame, titleCentre) is title
    background = frame.bar?.titlebarBackground
    if background?
      backgroundCentre = @_screenPixelOf background, background.center()
      return { point: backgroundCentre, piece: background }  if (@_stripPieceAPressGrabsBy frame, backgroundCentre) is background
      runsDown = background.height() > background.width()
      for step in [0...32]
        candidate = @_screenPixelOf background, (if runsDown
          new Point background.center().x, background.top() + Math.round((step + 0.5) * background.height() / 32)
        else
          new Point background.left() + Math.round((step + 0.5) * background.width() / 32), background.center().y)
        return { point: candidate, piece: background }  if (@_stripPieceAPressGrabsBy frame, candidate) is background
    throw new Error "no point of #{frame}'s title strip takes hold of it — its title does not show, and its strip background is absent or covered at every sampled point, or the frame stands in view-mode content, or its host, viewing, keeps it in place"

  # WHICH STRIP PIECE a press at this screen point takes hold of `frame` by: the title or the strip
  # background — the one the press meets, or the one holding what it meets — provided the grab that
  # press starts lifts `frame` itself. undefined for anything else: a button piece, a miss, a press
  # whose grab would lift a holder.
  _stripPieceAPressGrabsBy: (frame, screenPoint) ->
    hit = @_widgetAPressMeets screenPoint.round(), @fingerMode()
    return undefined  unless hit?
    for piece in [frame.bar?.label, frame.bar?.titlebarBackground]
      continue  unless piece?.isAncestorOf hit
      return (if hit.findRootForGrab() is frame then piece else undefined)
    undefined

  # Does `frame`'s title SHOW on its strip? The title piece is the bar's own, carries text, and is not
  # collapsed away: the strip collapses a title it has no room to show (a strip running down a band's
  # side, a span too short to read — FrameBarWdgt._layOutTitleInStrip), and a collapsed title keeps
  # the box it last held, so a press aimed at that box meets whatever lies there now.
  _titleShowsOn: (frame) ->
    title = frame.bar?.label
    title? and (title.parent is frame.bar) and (not title.isInCollapsedSubtree()) and (title.text?.length > 0)

  # A WIDGET'S TOP-LEFT CORNER ON THE SCREEN: its plane top-left carried up through every mapping
  # ancestor, so a tilted widget's is its rotated corner, not its bounding box's. A frame float-dragged
  # by its strip moves by exactly the pointer's displacement, so this corner moves by exactly that
  # too — which is what lets a title drag say where the frame lands rather than where the pointer lets
  # go (dragWindowByTitleTo_InputEvents, dwellDragWindowByTitleToEmbed_InputEvents_Macro).
  screenTopLeftOf: (widget) ->
    widget.localPointToScreen widget.topLeft()

  # DRAG A FRAME BY ITS TITLE STRIP so it moves by exactly `screenDelta`: pressed where a press takes
  # hold of the strip (titleGrabPoint), released that same displacement further on. A float-dragged
  # frame moves by exactly the pointer's displacement, so where it lands does not depend on WHERE on
  # the strip the press goes — the strip's geometry can change and the frame still lands where the
  # test means. A title strip is chrome that owns the drags starting on it
  # (FrameBarWdgt.ownsDragsStartingOnMe), so a finger takes it with a plain drag and no hold
  # (_dragChromeFromTo_InputEvents). Verifies that the press lands on the strip piece it aimed at.
  # A plain drag never ARMS an embed, at any speed (a drag's span and its release's gap are under the dwell:
  # @dragFloorMs), so it nests the frame in nothing new and docks it nowhere; arming is
  # dwellDragWindowByTitleToEmbed_InputEvents_Macro's gesture.
  #   In script mode a frame standing on the desktop moves by moveTo, with what the drag does around it
  # (_dragWindowByScript); a frame in a container keeps the gesture, since a drag out of a container EJECTS the
  # frame, another intent, and so does a band in a dock slot, the desktop's own included: a drag of its strip
  # LIFTS it out of the slot, and no moveTo moves what its host's docks place.
  dragWindowByTitleBy_InputEvents: (frame, screenDelta, milliseconds = 1000, startTime = @stepTimeNow()) ->
    grab = @titleGrabPoint frame
    gesture = =>
      @_aimingAt grab.piece, "dragWindowByTitleBy", =>
        @_dragChromeFromTo_InputEvents grab.point, (grab.point.add screenDelta), milliseconds, startTime
    return gesture()  unless @_drivesByScript()
    return @_keepingTheGesture "the window stands in a container: a drag out of it ejects the window", gesture  unless frame.parent is world
    return @_keepingTheGesture "the window stands in a dock slot: a drag of its strip lifts it out", gesture  if frame.dockHost()?
    @_dragWindowByScript frame, grab, screenDelta

  # A WINDOW'S DRAG BY ITS STRIP, BY SCRIPT, for a frame standing on the desktop: the pointer rests at the release
  # point, then in the queue what the drag does — the press's effects at the grab point and its raise, the pick-up's
  # (ActivePointerWdgt.grab: an edit in progress ends; a transient pop-up picked up stays, FrameWdgt's
  # _reactToBeingGrabbed), the move (an unarmed release lands a frame on the desktop where the drag took it:
  # _releaseTargetFor), then the release's effects (the focus the drop names; a drop's release puts no menu away,
  # ActivePointerWdgt.processPointerUp's float-drag branch). The press's aim is checked at the grab point.
  _dragWindowByScript: (frame, grab, screenDelta) ->
    # public-call-sanctioned: the pointer's rest is the L1 move primitive syntheticEventsMouseMove_InputEvents, a
    # buttonless move queued like a gesture's own (no core of its own: it IS the event synthesis).
    releasePoint = grab.point.add screenDelta
    @_aimingAt grab.piece, "dragWindowByTitleBy", =>
      @syntheticEventsMouseMove_InputEvents releasePoint
      @_queueScriptAction (=>
        pressed = @_whatAPressDoesAt grab.point
        pressed.bringToForeground()
        world.stopEditing()
        # settling-call-sanctioned: a script's drag, drained as its own queued event at event time, outside any settle
        # or pass: a transient pop-up picked up stays, through the frame's own lifetime setter
        frame.setLifetime 'persistent'  if frame.isTransientPopUp()
        # settling-call-sanctioned: the same drained drag: the frame moved where the drag takes it, by its own setter
        frame.moveTo frame.position().add screenDelta
        @_whatAReleaseDoesFirst()
        # settling-call-sanctioned: the same drained drag: the focus its drop names, through the pointer's own funnel
        world.hand.focusAsAClickOn frame
      ), at: grab.point

  # DRAG A FRAME BY ITS TITLE STRIP so its top-left comes to rest on `screenTopLeft` (the corner
  # screenTopLeftOf answers): dragWindowByTitleBy_InputEvents by the vector from where that corner is
  # now. Stated by the frame's corner, never by a release point, so the result does not depend on
  # where on the strip the press lands.
  dragWindowByTitleTo_InputEvents: (frame, screenTopLeft, milliseconds = 1000, startTime = @stepTimeNow()) ->
    @dragWindowByTitleBy_InputEvents frame, (screenTopLeft.subtract @screenTopLeftOf frame), milliseconds, startTime

  # WHERE A PRESS MEETS A FRAME'S CONTENT, on the screen — where a verb carries a payload when it means
  # "into this frame": the content's centre when a press there meets the content (or a widget inside
  # it), else the content's first exposed point (_exposedScreenPointOf). Every frame has content — an
  # empty one holds its placeholder (FrameWdgt.defaultContents). Stated by the content rather than by
  # a fraction of the frame, so it stays on the content whatever the strip's thickness or the body's
  # margin.
  contentPointOf: (frame) ->
    @pressPointOf frame.contents

  # WHERE A PRESS MEETS A WIDGET, on the screen: its centre when a press there meets it (or a widget
  # inside it), else its first exposed point (_exposedScreenPointOf). The aim for a widget something
  # else may partly cover -- a sheet's cell, under a window standing over the sheet -- stated by
  # the widget rather than by a point inside it that the next layout change covers.
  pressPointOf: (widget) ->
    centre = @_screenPixelOf widget, widget.center()
    return centre  if @_pressMeetsWidget centre, widget
    @_exposedScreenPointOf widget

  # THE GRIP THAT LIFTS AN ITEM OF A DOCUMENT, while one stands beside it (ItemGripWdgt: an edited document stands
  # one beside each item of its page that shows, DocumentViewportWdgt._placeItemGrips), found among the item's
  # siblings by the item it lifts; undefined where none stands, a fact a test may assert.
  itemGripOf: (item) ->
    (item.parent?.children ? []).find (each) -> each.isItemGrip?() and each.item is item

  # A POINT IN A VIEWPORT'S EDGE AUTO-SCROLL BAND, on the screen: `depth` px inside its `side` ("top",
  # "bottom", "left" or "right"), at the middle of that side — where a float-dragged widget the viewport
  # wants is HELD to make the viewport creep toward that side. Depth counts from the side's edge line, the
  # way the bounds are drawn: top() + depth, bottom() − depth, left() + depth, right() − depth (bounds are
  # half-open, so the deepest point inside a top or left edge is depth 0, inside a bottom or right edge
  # depth 1).
  #   The band is the viewport's own: inside its bounds but outside its box inset by three scroll-bar
  # thicknesses — the box ViewportWdgt.maybeStartAutoScrollForDraggedWidget arms the creep outside of,
  # and _autoScroll scrolls by how far into it the pointer is. A depth that leaves the point outside that
  # band is a fault to raise, naming the viewport and the side, never a hover that silently scrolls
  # nothing. The band test runs in the viewport's own plane, as the product's does, and the point is
  # then carried to the screen. A destination for a hover or a carried payload, not a press, so it sets
  # no aim check.
  autoScrollBandPointOf: (viewport, side, depth) ->
    middle = viewport.center()
    switch side
      when "top" then point = new Point middle.x, viewport.top() + depth
      when "bottom" then point = new Point middle.x, viewport.bottom() - depth
      when "left" then point = new Point viewport.left() + depth, middle.y
      when "right" then point = new Point viewport.right() - depth, middle.y
      else throw new Error "'#{side}' is not a side of #{viewport} — say 'top', 'bottom', 'left' or 'right'"
    bandDepth = WorldWdgt.theme.scrollBarsThickness * 3
    inBand = (viewport.boundsContainPoint point) and not (viewport.boundingBox().insetBy(bandDepth).containsPoint point)
    unless inBand
      throw new Error "#{depth} px inside the #{side} edge of #{viewport} is not in its auto-scroll band (#{bandDepth} px deep)"
    @_screenPixelOf viewport, point

  getMostRecentlyOpenedMenu: ->
    # gets the last element added to the "freshlyCreatedPopUps" set
    # (Sets keep order of insertion). A pop-up files itself there when it is CONSTRUCTED, so one
    # built and never popped is found too: the menu assertions hold it to popUpIsShown, and a test
    # reading the menu directly asserts that on its own.
    freshlyCreated = Array.from(world.freshlyCreatedPopUps).pop()
    return freshlyCreated if freshlyCreated?
    return undefined unless @fingerMode()

    # A FINGER'S MENU IS NEVER "FRESH" BY THE TIME A MACRO LOOKS AT IT, and that is a fact about
    # WHEN the two grammars build their menu, not about the menu. A right-click builds it DURING the
    # release (Widget.contextMenuRequested, dispatched from processPointerUp AFTER the up has cleared the
    # fresh set), so it is still in there; a press-and-hold builds it when the hold FIRES, one event
    # EARLIER, so the release that ends the same gesture wipes the marker straight off it. The menu
    # is standing there perfectly alive — the set simply cannot name it.
    #   So ask the WORLD which pop-up is the most recent (world.mostRecentlyCreatedPopUp, the query
    # the hand itself uses, pruned of orphans), and accept it ONLY if it was born after the hold was
    # scheduled: a menu left standing by an earlier step must never be handed back as the one THIS
    # gesture opened, or a hold that failed to open anything would drive the macro on into the wrong
    # menu instead of failing where it went wrong.
    return undefined unless @popUpIdWhenHoldScheduled?
    mostRecent = world.mostRecentlyCreatedPopUp()
    return undefined unless mostRecent?.instanceNumericID > @popUpIdWhenHoldScheduled
    mostRecent

  # The highest instance id among the pop-ups open right now — the watermark a press-and-hold takes
  # when it is SCHEDULED, so the menu it opens can be told from one that was already there.
  _highestOpenPopUpId: ->
    highest = -1
    world.openPopUps.forEach (eachPopUp) -> highest = Math.max highest, eachPopUp.instanceNumericID
    highest

  # WHERE A WIDGET OF A POP-UP'S ROWS LIES AGAINST THE ROWS THE POP-UP SHOWS — for a widget those rows
  # CLIP. A pop-up taller (or wider) than the world does not grow past it — its rows viewport caps
  # itself at the world less the frame's chrome (PopUpRowsViewportWdgt's measure) and scrolls the
  # remainder — so a row past the fold is fully present in the rows panel (the locators walk the TREE,
  # which scrolling never moves) yet lies wholly or partly OUTSIDE the viewport's visible box. A row
  # wholly past the fold has its centre in a screen pixel the viewport clips away, and a press aimed
  # there lands on whatever sits behind the menu: the submenu never opens and the macro unravels a
  # step later on the menu that isn't there; a row across the fold shows only part of itself.
  #   Answers undefined when the widget shows WHOLE — it lies in no pop-up's rows, or in rows that do
  # not scroll, or wholly inside their box (the rows viewport itself always does). Otherwise answers
  # { viewport, popUp, label, rowTop, rowBottom, rowLeft, rowRight, boxTop, boxBottom, boxLeft,
  # boxRight, dy, dx }: the rows viewport and its pop-up, the widget's label (a row's, or a prompt
  # button's face), the widget's and the rows' spans on the SCREEN, and how far each scroll offset must
  # move to bring the widget just inside (_scrollDeltaBringingIntoView: positive past the end). Both
  # boxes are carried to the screen, since the widget's plane is the scrolled one and the viewport's is
  # not — localPointToScreen is what carries the scroll translation between them. A pure read, which
  # moves nothing: the aim check's refusal, the wheel that brings a row into view and the assertion
  # that it did all ask it. Handed no widget at all (a row a step looked up and did not find), it
  # THROWS a named fault (MENU ROW MISSING) rather than answer "in view" for a row that is not there.
  _menuRowOutOfView: (widget) ->
    unless @_isWidgetTarget widget
      throw new Error "MENU ROW MISSING: a menu row to bring into view or to check is #{widget}, not a widget — find it with getTextMenuItemFromMenu or rowOfMenuStandingFor, which throw naming the rows the menu has"
    found = widget.parentThatIsA PopUpRowsViewportWdgt
    return undefined  unless found?
    viewport = found[0]
    return undefined  if viewport is widget or not viewport.isScrollableNow()
    rowTopLeft = widget.localPointToScreen new Point widget.left(), widget.top()
    rowBottomRight = widget.localPointToScreen new Point widget.right(), widget.bottom()
    boxTopLeft = viewport.localPointToScreen new Point viewport.left(), viewport.top()
    boxBottomRight = viewport.localPointToScreen new Point viewport.right(), viewport.bottom()
    dy = @_scrollDeltaBringingIntoView rowTopLeft.y, rowBottomRight.y, boxTopLeft.y, boxBottomRight.y
    dx = @_scrollDeltaBringingIntoView rowTopLeft.x, rowBottomRight.x, boxTopLeft.x, boxBottomRight.x
    return undefined  if dy is 0 and dx is 0
    viewport: viewport
    popUp: viewport.parent
    label: widget.labelString ? widget.faceWidget?.text ? widget.toString()
    rowTop: rowTopLeft.y
    rowBottom: rowBottomRight.y
    rowLeft: rowTopLeft.x
    rowRight: rowBottomRight.x
    boxTop: boxTopLeft.y
    boxBottom: boxBottomRight.y
    boxLeft: boxTopLeft.x
    boxRight: boxBottomRight.x
    dy: dy
    dx: dx

  # How far one axis' scroll offset must move so the span [rowStart, rowEnd] lies inside the window
  # [boxStart, boxEnd]: nothing when it already does; otherwise just enough to bring the overshooting
  # end back to the window's matching edge. A row LONGER than the window overshoots at BOTH ends and
  # takes the start arm, so it shows its beginning rather than its end. A positive offset scrolls the
  # content toward its end, which is why a row past the window's end yields a positive delta.
  _scrollDeltaBringingIntoView: (rowStart, rowEnd, boxStart, boxEnd) ->
    return rowStart - boxStart if rowStart < boxStart
    return rowEnd - boxEnd if rowEnd > boxEnd
    0

  # ── ROWS BY THEIR EXACT LABEL ─────────────────────────────────────────────────────────────────
  # The same pair, and the same rule, as the rows found by the widget they stand for (below): a
  # QUERY that never throws, and a finder that names what went wrong. Both answer rows WHERE THEY
  # ARE and move nothing: a row past the fold of an over-tall menu is answered past the fold, a press
  # aimed at it is refused (MENU ROW OUT OF VIEW, _refuseAnAimAtAClippedMenuRow), and a step says
  # bringMenuRowIntoView_InputEvents_Macro on it first, as a person scrolls to it.

  # Every row of theMenu labelled exactly theLabel, in row order — a QUERY: it never throws, so a
  # step can ask whether a menu offers a row at all, or how many it offers.
  getTextMenuItemsFromMenu: (theMenu, theLabel) ->
    return [] unless theMenu?
    theMenu.collectAllChildrenBottomToTopSuchThat (item) -> item.labelString? and item.labelString == theLabel

  # THE row of theMenu labelled exactly theLabel, where it is (scrolled into view or not).
  # THROWS a named error when no row has that label — listing the labels the menu does have — or
  # when several do: a click there would land on whichever one a search met first. A missing or
  # ambiguous row is a broken step, never one to skip.
  getTextMenuItemFromMenu: (theMenu, theLabel) ->
    unless theMenu?
      throw new Error "no menu to find the row labelled \"#{theLabel}\" in"
    rows = @getTextMenuItemsFromMenu theMenu, theLabel
    if rows.length isnt 1
      labelled = theMenu.collectAllChildrenBottomToTopSuchThat (item) -> item.labelString?
      labels = ("\"#{each.labelString}\"" for each in labelled)
      problem = if rows.length is 0 then "has no row labelled" else "has #{rows.length} rows labelled"
      throw new Error "#{theMenu} #{problem} \"#{theLabel}\" (its rows: #{if labels.length then labels.join ', ' else 'none'})"
    rows[0]

  # Move to and click a menu item by its label, in a SPECIFIC menu you already hold a reference
  # to. Prefer this over moveToItemOfTopMenuAndClick_InputEvents whenever you interact with a popup more
  # than once (e.g. click a submenu row, THEN a row of the menu you came from): getMostRecentlyOpenedMenu
  # reads world.freshlyCreatedPopUps, which EVERY pointer-up clears (ActivePointerWdgt.processPointerUp), so it
  # is only valid for the FIRST interaction after a popup opens. Capture the popup reference while it is
  # still fresh (right after it opens) and drive its later items through this method — bringing a row
  # into view counts as an interaction too: under a finger its wheel is swipes, each ending in a
  # pointer-up. ⚠ A PROMPT's OK, Close, Cancel and Don't save are BUTTONS, not rows: press them with
  # clickPromptButton_InputEvents.
  # A row the menu's rows clip is refused (MENU ROW OUT OF VIEW): bring it into view first
  # (bringMenuRowIntoView_InputEvents_Macro, on the row getTextMenuItemFromMenu answers).
  moveToItemOfMenuAndClick_InputEvents: (theMenu, theLabel) ->
    @clickOnControl_InputEvents @getTextMenuItemFromMenu theMenu, theLabel

  moveToItemOfTopMenuAndClick_InputEvents: (theLabel) ->
    @moveToItemOfMenuAndClick_InputEvents @getMostRecentlyOpenedMenu(), theLabel

  # ── ROWS THAT NAME A WIDGET, found by the widget ──────────────────────────────────────────────
  # A hierarchy menu's rows, the "new parent", "target" and "bind with" choosers' rows, a handle's
  # "Attach" rows and a controller's wire rows each STAND FOR a widget (MenuItemWdgt.representedWidget:
  # the widget hovering the row highlights, the wire's target for a wire row). Their wording is that
  # widget's human name told apart from its neighbours' ("Rectangle", "Rectangle 2",
  # 'Text "Hello"', "Slider · value ➜" — CommandPanelWdgt.rowLabelsNaming), so it moves whenever
  # the menu lists something else: a test names the WIDGET it means instead, the one it built or
  # holds. Assert the wording itself only where the wording is the point (assertTopMenuItemStrings).

  # Every row of theMenu standing for theWidget, in row order — a QUERY: it never throws, so a step
  # can ask whether a menu offers a widget at all (a hierarchy menu has a row for each ancestor; a
  # plain context menu has none), or assert that a chooser leaves one out.
  rowsOfMenuStandingFor: (theMenu, theWidget) ->
    return [] unless theMenu? and theWidget?
    theMenu.collectAllChildrenBottomToTopSuchThat (item) -> item.representedWidget?() is theWidget

  # THE row of theMenu standing for theWidget, where it is (as the label finder answers its row: a
  # press at a row the rows clip is refused, so bring it into view first). THROWS a named error when
  # no row stands for it — naming the widgets the menu's rows do name — or when several do (a
  # controller wired twice into one widget, on two pins: name such a wire row by its exact label
  # instead). A missing row is a broken step, never one to skip.
  rowOfMenuStandingFor: (theMenu, theWidget) ->
    unless theMenu?
      throw new Error "no menu to find the row standing for #{theWidget} in"
    rows = @rowsOfMenuStandingFor theMenu, theWidget
    if rows.length isnt 1
      named = theMenu.collectAllChildrenBottomToTopSuchThat (item) -> item.representedWidget?()?
      labels = ("\"#{each.labelString}\"" for each in named)
      problem = if rows.length is 0 then "has no row standing for" else "has #{rows.length} rows standing for"
      throw new Error "#{theMenu} #{problem} #{theWidget} (its rows naming a widget: #{if labels.length then labels.join ', ' else 'none'})"
    rows[0]

  # Move to and click the row of theMenu standing for theWidget (rowOfMenuStandingFor: it throws on
  # no row or several). The press is verified like every widget-aimed press, and a finger run taps
  # it, exactly as the label verbs' clicks. Hold the menu the way the label verbs do: capture it
  # right after it opens (getMostRecentlyOpenedMenu is cleared by every pointer-up).
  moveToRowOfMenuStandingForAndClick_InputEvents: (theMenu, theWidget) ->
    @clickOnControl_InputEvents @rowOfMenuStandingFor theMenu, theWidget

  # The same, on the most recently opened pop-up — valid only for the first interaction after it
  # opened (see moveToItemOfMenuAndClick_InputEvents on getMostRecentlyOpenedMenu).
  moveToRowOfTopMenuStandingForAndClick_InputEvents: (theWidget) ->
    @moveToRowOfMenuStandingForAndClick_InputEvents @getMostRecentlyOpenedMenu(), theWidget

  # ── A PROMPT's BUTTONS ──────────────────────────────────────────────────────────────────────────
  # A prompt (a PromptWdgt: the Text / Number / Color prompts and the save-shortcut one) ends in a
  # row of real BUTTONS, not menu rows — [Close] [OK], or [Don't save] [Cancel] [OK] — so the row
  # verbs above cannot name them (a button carries no labelString) and stay ROW verbs. These name a
  # prompt's button by its LABEL, the text on its face, which is a button's identity the way a row's
  # labelString is a row's.

  # The button of `prompt` labelled `theLabel` ("OK", "Close", "Cancel", "Don't save"), looked for
  # among the prompt's own buttons (PromptWdgt.buttonsRow) and nowhere else in it, and answered where
  # it is: a press at a button the prompt's rows clip is refused like one at a clipped menu row
  # (_menuRowOutOfView serves any widget of a pop-up's rows), and bringMenuRowIntoView_InputEvents_Macro
  # brings it in. THROWS when the prompt has no such button — naming the labels it does have — exactly
  # as a row verb fails on a label its menu lacks: a missing button is a broken step, never one to skip.
  # Queues nothing. A macro holds a prompt's button by its field instead (prompt.okButton,
  # prompt.dismissButton — never closeButton, which is the window strip's × on a pinned prompt; a
  # save-shortcut prompt's dontSaveButton, cancelButton, okButton).
  _promptButtonLabelled: (prompt, theLabel) ->
    buttons = prompt?.buttonsRow?.children ? []
    button = buttons.find (each) -> each.faceWidget?.text == theLabel
    unless button?
      labels = ("\"#{each.faceWidget?.text}\"" for each in buttons)
      throw new Error "#{prompt} has no button labelled \"#{theLabel}\" (its buttons: #{if labels.length then labels.join ', ' else 'none'})"
    button

  # Move to and click the button of `prompt` labelled `theLabel` — OK delivers the prompt's value and
  # closes the prompt unless it is pinned; Close / Cancel dismiss it. The press is verified
  # like every widget-aimed press (moveToAndClick_InputEvents: it must land on the button — AIM
  # MISSED otherwise). Hold the prompt the way the row verbs hold a menu: capture it right after it
  # opens (getMostRecentlyOpenedMenu is cleared by every pointer-up), then press its buttons through
  # this verb.
  clickPromptButton_InputEvents: (prompt, theLabel) ->
    @clickOnControl_InputEvents @_promptButtonLabelled prompt, theLabel

  # The same, on the most recently opened pop-up — valid only for the first interaction after the
  # prompt opened (see moveToItemOfMenuAndClick_InputEvents on getMostRecentlyOpenedMenu).
  clickTopPromptButton_InputEvents: (theLabel) ->
    @clickPromptButton_InputEvents @getMostRecentlyOpenedMenu(), theLabel

  # Click a menu's title bar (its frame bar's title piece, reachable as menu.label) to PIN the menu open.
  # The piece escalates its click to the strip, and FrameBarWdgt.activated -> frame.pinPopUp on a
  # transient frame: pinning takes the menu's lifetime
  # to 'persistent' and removes it from world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren,
  # so a subsequent click on the empty desktop no longer dismisses it (a still-transient menu would vanish);
  # the pinned menu is then furniture on the desktop and wears the WINDOW manifestation -- window strip with
  # close and collapse, boxy body, desktop shadow. Pass a menu reference (e.g. getMostRecentlyOpenedMenu()).
  clickMenuHeaderToPin_InputEvents: (theMenu) ->
    @clickOnControl_InputEvents theMenu.label

  # Assert the number of items in the most-recently-opened menu (separators counted too,
  # via testNumberOfItems). A macro-level ASSERTION: it pushes no
  # input events and does not yield, so call it once the menu is open (`yield
  # "waitNoInputsOngoing"` first). Locates the menu by MEANING (not by pointer position) and
  # records PASS/FAIL via recordMacroAssertion, so a mismatch fails the test exactly as a
  # screenshot mismatch would.
  # The menu must be SHOWN (popUpIsShown): the most recently opened menu is the one most recently BUILT,
  # and a menu built and never popped up has rows a user never sees.
  assertTopMenuItemCount: (expectedCount) ->
    theMenu = @getMostRecentlyOpenedMenu()
    shown = @popUpIsShown theMenu
    found = if shown then theMenu.testNumberOfItems() else @_whyNoShownMenu theMenu
    world.automator.player.recordMacroAssertion (shown and found == expectedCount), "top menu item count", expectedCount, found

  # Assert the item LABEL STRINGS of the most-recently-opened menu, in order.
  # Like assertTopMenuItemCount it pushes no input events and does
  # not yield — call it once the menu is open. Reads each item's `labelString` via the menu's testItems() and
  # records PASS/FAIL via recordMacroAssertion on the ordered comparison, logging the expected-vs-found strings.
  # NB: this is a TOOLKIT method (called as `@assertTopMenuItemStrings […]`) precisely so the assertion sink
  # `recordMacroAssertion` is NOT written in the macro source — a literal "Macro" mid-token there would be mangled
  # by the macro invocation rewriter (which only allows "Macro" as a trailing suffix).
  assertTopMenuItemStrings: (expectedLabels) ->
    theMenu = @getMostRecentlyOpenedMenu()
    found = if @popUpIsShown theMenu then theMenu.testItems().map (item) -> item.labelString
    passed = (found?) and (found.length == expectedLabels.length) and (expectedLabels.every (label, i) -> found[i] == label)
    world.automator.player.recordMacroAssertion passed, "top menu item strings", expectedLabels.join(" | "), (if found? then found.join(" | ") else @_whyNoShownMenu theMenu)

  # Is this pop-up SHOWN — in the world's tree, or riding the hand — the way the product itself means
  # it (the world's open-pop-up sweep prunes on the same isOrphan)? A query a test can assert on too.
  popUpIsShown: (aPopUp) ->
    aPopUp? and not aPopUp.isOrphan()

  # what a menu assertion reports as "found" when there is no shown menu to read
  _whyNoShownMenu: (aPopUp) ->
    if aPopUp? then "a menu built but not shown" else "no menu"

  # Assert how many resize/move HandleWdgts are currently attached to a widget
  # (the "Resize/move…" chrome). Pushes no input events and does not yield.
  # A toolkit method for the same reason as the menu assertions above: the
  # assertion sink's mid-name "Macro" must not appear in macro source.
  assertHandleCountOn: (aWdgt, expectedCount) ->
    found = (aWdgt.children.filter (c) -> c instanceof HandleWdgt).length
    world.automator.player.recordMacroAssertion (found == expectedCount), "handle count on " + aWdgt.toString(), expectedCount, found

  # Assert that the named row of `list` shows WHOLE in its pane: the promise bringListItemInView makes,
  # checked where it is made, so that it fails the same way whatever gesture presses the row next (a
  # double-click at the row's centre meets the row only where the row shows). It records only a FAULT,
  # as a failed press check does (verifyPressLanding), and the macro runs on, so a passing run's log does
  # not change. Pushes no input events and does not yield. A toolkit method for the same reason as the
  # menu assertions above.
  assertListItemInView: (list, listItemString) ->
    v = @_listRowVisibility list, listItemString
    return  if v? and @_listRowShowsWhole v
    found = if v? then "row #{v.label.top()}..#{v.label.bottom()}, pane #{v.paneTop}..#{v.paneBottom}" else "no such row"
    world.automator.player.recordMacroAssertion false, "LIST ROW NOT IN VIEW: row '#{listItemString}' of #{list} after its scroll", "whole in the pane", found

  # Assert that a menu row (any widget of a pop-up's rows: a prompt's button too) shows WHOLE in the
  # rows its pop-up shows: the promise bringMenuRowIntoView makes, checked where it is made. Like
  # assertListItemInView it records only a FAULT and the macro runs on — its next press at the row is
  # refused anyway (MENU ROW OUT OF VIEW). Pushes no input events and does not yield. A toolkit method
  # for the same reason as the menu assertions above.
  assertMenuRowInView: (row) ->
    out = @_menuRowOutOfView row
    return  unless out?
    world.automator.player.recordMacroAssertion false, "MENU ROW NOT IN VIEW: '#{out.label}' of #{out.popUp} after its scroll", "whole in the rows", "row #{out.rowTop}..#{out.rowBottom}, shown #{out.boxTop}..#{out.boxBottom} (x #{out.rowLeft}..#{out.rowRight}, shown #{out.boxLeft}..#{out.boxRight})"

  # Assert that `column`, a column of an inspector browser's set, shows WHOLE in its set's viewport
  # (_columnOutOfView; a column wider than the viewport as much of itself as it can, its left edge on
  # the viewport's): the promise bringColumnIntoView makes, checked where it is made. Like
  # assertListItemInView it records only a FAULT and the macro runs on -- a press aimed into the column
  # next is checked anyway (AIM MISSED). Pushes no input events and does not yield. A toolkit method for
  # the same reason as the menu assertions above.
  assertColumnInView: (column) ->
    out = @_columnOutOfView column
    return  unless out?
    world.automator.player.recordMacroAssertion false, "COLUMN NOT IN VIEW: #{column} of its browser's set after its scroll", "whole in the set's viewport", "column x #{out.columnLeft}..#{out.columnRight}, shown #{out.boxLeft}..#{out.boxRight}, on screen"

  # Assert that two screenshots ALREADY TAKEN in this test are byte-identical — the explicit
  # form of the no-op / round-trip idiom (undo restores the pre-edit pixels, collapse →
  # uncollapse restores the window, a cancelled prompt leaves zero residue, …). Pass the two
  # FULL image names exactly as given to takeScreenshot_InputEvents_Macro, earlier shot
  # first, and call it right AFTER the later shot. Compares the LIVE fingerprints the player
  # recorded when it took each shot (AutomatorPlayer.liveScreenshotFingerprints — SWCanvas:
  # the raw-pixel SHA-256; native: the PNG data-URL string), so the identity is checked
  # IN-RUN rather than enforced transitively by the two committed references happening to
  # share a dataHash — which also means a `--clean` recapture after a regression can no
  # longer silently dissolve the pair (the capture script's legs replay in PLAYING state,
  # so a broken identity fails them loudly). A missing fingerprint (typo'd name, or the
  # assertion placed before the shot) FAILS, never silently passes. Like the other @assert…
  # methods it pushes no input events and reports via recordMacroAssertion.
  assertScreenshotsIdentical: (earlierImageName, laterImageName) ->
    fingerprints = world.automator.player.liveScreenshotFingerprints ? {}
    earlier = fingerprints[earlierImageName]
    later = fingerprints[laterImageName]
    description = "screenshots " + earlierImageName + " and " + laterImageName + " are byte-identical"
    if not earlier? or not later?
      missing = (name for name in [earlierImageName, laterImageName] when not fingerprints[name]?)
      world.automator.player.recordMacroAssertion false, description, "a live fingerprint for both screenshots", "no screenshot taken under: " + missing.join(", ")
      return
    # native fingerprints are whole PNG data-URLs — don't dump megabytes into the console
    shorten = (fp) -> if fp.length > 70 then fp.slice(0, 64) + "… (" + fp.length + " chars)" else fp
    world.automator.player.recordMacroAssertion (earlier == later), description, (shorten earlier), (shorten later)

  # Generic VALUE assertion for a non-visual invariant (e.g. a computed count read from the live
  # world). Records PASS/FAIL via recordMacroAssertion, so a mismatch fails the test exactly as a
  # screenshot mismatch would — WITHOUT stopping the macro (a bare `throw` in macro source would
  # surface as an uncaught error / shard stall). Compared with `==`. Like the other @assert…
  # methods it pushes no input events and does not yield. It is a TOOLKIT method precisely so the
  # sink `recordMacroAssertion` is not written in the macro source (its "Macro" mid-token would be
  # mangled by the invocation rewriter). Used e.g. to assert `world.dataflow.lastDrainRecomputeCount`
  # (a diamond recomputes its bottom ONCE — dataflow §1.18).
  assertValuesEqual: (description, expected, found) ->
    world.automator.player.recordMacroAssertion (found == expected), description, expected, found

  # The label of the one ticked row of a menu -- read from the rows' tick STATE (MenuItemWdgt.isTicked,
  # what each row's drawn tick shows), and returned as the row's plain label, so a test says what the
  # menu currently SHOWS by meaning. For the ticked-menu family (wallpapers, fonts, and any row carrying
  # a MenuRowReflectionSpec built by tickWhen): those menus tick exactly one row, so "which one" is the
  # whole state. undefined when none is ticked.
  tickedRowLabelOfMenu: (menu) ->
    for row in menu.rowsPanel.children
      if row.isTicked?()
        return row.label.text
    return undefined

  # Topmost widget matching either a class-name string (compared via
  # widgetClassString) or a class object (compared via instanceof).
  findTopWidgetByClassNameOrClass: (widgetNameOrClass) ->
    if typeof widgetNameOrClass == "string"
      world.topWdgtSuchThat (item) -> item.widgetClassString() == widgetNameOrClass
    else
      world.topWdgtSuchThat (item) -> item instanceof widgetNameOrClass

  # Topmost widget whose getTextDescription() matches an identifier triple
  # [textDescription, occurrenceIndex, totalOccurrences] — a stable locator
  # (world.getWidgetViaTextLabel).
  # Accepts a bare string (treated as [string, 0, 1]).
  findWidgetByTextDescription: (identifier) ->
    identifier = [identifier, 0, 1] if typeof identifier == "string"
    world.getWidgetViaTextLabel identifier

  # THE CELL OF A SPREADSHEET AT AN ADDRESS: the cell widget `sheet` has built for the cell named
  # `address` ("A1") — the topmost one in the sheet's tree, as topWdgtSuchThat answers it — so a
  # macro names the cell a press means (`@pressMustLandOn @spreadsheetCellAt sheet, "A1"`) instead of
  # spelling the tree search at every site. A side-effect-free locator: it reads the tree and queues
  # nothing. Only a BUILT cell answers — one per address of the sheet's realised window, plus the
  # hidden one an off-window widget-valued cell keeps — so an address scrolled out of that window is
  # a fault to raise, naming the sheet and the address, never undefined handed on for a later check
  # to trip over.
  # A cell is recognised by what a cell answers, not by its class: its `address`, and `cellInput`,
  # the wire target a value-widget it hosts fires into — CellWdgt is the one class defining it, so
  # this finds exactly the widgets a CellWdgt type test would. Naming the class would be that type
  # test, and also an unguarded reference from this EAGER 'harness' part into the LAZY 'spreadsheet'
  # one, which a profile may not ship and a page may not yet have fetched.
  spreadsheetCellAt: (sheet, address) ->
    cell = sheet.topWdgtSuchThat (w) -> (w.address is address) and w.cellInput?
    unless cell?
      throw new Error "#{sheet} has no built cell at #{address} — is it scrolled out of the sheet's window?"
    cell

  # WHERE A PRESS MEETS A SLIDER, on the screen: the frame its button travels along and the button's
  # own box, as a press finds them. A plain slider is pressed as it is drawn. A THIN scroll indicator
  # is not: the pointer's arrival fattens it first (see sliderButtonPressPoint), so a press meets a
  # longer bar and a longer thumb than the ones drawn at rest — a 10px thumb where 4px show. For a
  # thumb at its minimum size the two looks give the same travel (the thin bar is the fat one less an
  # end inset at each end, and its thumb is shorter by the same 6px); a proportional thumb's thin
  # travel is a little shorter. The travel is measured on the look the press meets all the same, so a
  # drag carries the button as far as the verb means whatever either look becomes. Its viewport
  # answers for that look.
  _sliderFrameAndButtonAsPressed: (slider) ->
    if slider.indicatorIsIntangible?()
      frame: slider.parent.barScreenFrameOnArrival slider
      button: slider.parent.buttonScreenBoxOnArrival slider
    else
      frame: slider.screenBounds()
      button: slider.button.screenBounds()

  # Drag a vertical slider's button (a scrollbar's thumb) so it comes to rest `fraction` of the way
  # along its travel — 0 at the top, 1 at the bottom — the travel being the frame's length less the
  # button's, both as the press meets them. Pressed where a press takes the button.
  _dragVerticalSliderButtonToTravelFraction_InputEvents: (slider, fraction) ->
    {frame, button} = @_sliderFrameAndButtonAsPressed slider
    displacement = frame.top() + Math.round(fraction * (frame.height() - button.height())) - button.top()
    seenFrom = slider.button.localPointToScreen slider.button.center()
    @_dragSliderButtonFromTo_InputEvents slider, seenFrom, seenFrom.translateBy new Point 0, displacement

  # Scroll a `list` (a ListWdgt: a member list's, or any other) by its bar's thumb so `itemString`'s
  # row lands a LEAD of whole rows below the pane's top edge, to within one thumb pixel of the bar's
  # travel. It uses the REAL row pitch + visible pane height (not the plain index/(total-1) fraction,
  # which lands the target at the pane's BOTTOM edge for large indices; adding a single inherited
  # member then tips it out of view and a click on the clipped row chooses the wrong member). Number
  # of scroll positions = total - visibleRows (rows you can put at the top), so aiming (index - lead)
  # at the top puts the target `lead` rows down. The lead is 2 rows, never more than the rows above
  # the pane's middle row: min(2, floor((visibleRows - 1) / 2)), so a pane of five rows or more shows
  # the target two rows down, a pane of three or four one row down, and a pane of one or two at its
  # top, whole, never past its last row (a member list under a chooser shows two whole rows in the
  # browser's strip of lists, and a lead of 2 would put the target in a third slot the pane does not
  # show). That one thumb pixel is the drag's whole error, and on a long
  # list it can be worth more than the pane is tall, so the row may still land clipped or out of the
  # window: bringListItemInView corrects what is left with one wheel (wheelListTowardItem_InputEvents).
  # A list whose rows all fit shows no vertical bar and has nothing to bring into view, so nothing is
  # pressed (as bringcodeStringFromTopInspectorInView_InputEvents does for a member editor's code
  # area): a press where the bar would be lands on the pane beneath it.
  scrollInspectorListItemIntoView_InputEvents: (list, itemString) ->
    return  unless list.vBar.visibleBasedOnIsVisibleProperty()
    index = list.elements.indexOf itemString

    # The row PITCH is the distance from one row's top to the next one's, so it counts whatever gap
    # the rows panel leaves between rows — a row's own height does not. It is measured on ROWS (the
    # widgets carrying a labelString), never on the labels inside them: a label is only as tall as its
    # glyphs, which under-counts the pitch and over-counts how many rows the pane shows. A one-row list
    # has no second row to measure against, so its row's height stands in. Rows live on the list's
    # plane, so their tops do not move when it scrolls.
    rows = @_listRows list
    pitch =
      if rows.length > 1 then rows[1].top() - rows[0].top()
      else if rows.length is 1 then rows[0].height()
      else 0
    pitch = 1  unless pitch > 0
    # How many rows the pane shows: its height, less the rows panel's padding above the first row and
    # below the last, in pitches.
    padding = list.listContents.padding ? 0
    visibleRows = Math.max 1, Math.floor((list.height() - 2 * padding) / pitch)
    scrollPositions = Math.max 1, list.elements.length - visibleRows
    lead = Math.min 2, Math.floor((visibleRows - 1) / 2)
    topIndex = Math.max 0, Math.min(scrollPositions, index - lead)
    @_dragVerticalSliderButtonToTravelFraction_InputEvents list.vBar, topIndex / scrollPositions

  # THE ROWS OF `list`, top to bottom: the children of its rows panel that stand for an element — the
  # widgets carrying a labelString.
  _listRows: (list) ->
    list.listContents.children.filter (child) -> child.labelString?

  # THE ROW OF `list` THAT STANDS FOR `listItemString`, by IDENTITY: the row whose labelString is the
  # item's label — what ListWdgt.select hands the list's action — and never by the text the row renders,
  # which a narrow column may ellipsize. The topmost such row, as topWdgtSuchThat answers it; undefined
  # when the list has none.
  _listRowOf: (list, listItemString) ->
    list.topWdgtSuchThat (item) -> item.labelString is listItemString

  # ── THE INSPECTOR'S TWO LOCATORS ───────────────────────────────────────────────────────────────
  # "Inspect" opens a window whose content is an inspector BROWSER (InspectorBrowserWdgt), which
  # holds a SEQUENCE of inspectors: the first on the widget inspected, its view a MEMBER LIST
  # (MemberListWdgt: its `list`, its toggles and its band of verbs); a member chosen in a member list puts an
  # inspector on that member next after the list's own inspector in the sequence, its view a MEMBER
  # EDITOR (MemberEditorWdgt: its code area `tempPromptEntryField`, the `textWidget` in it, and its
  # `saveButton`). The `…FromTopInspector…` verbs find both parts through the two locators below,
  # which tests use too. Both ask what a part ANSWERS, never its class: those classes are the LAZY
  # 'meta-tools' part's and this toolkit the EAGER 'harness' part's, so a class named here would be an
  # unguarded reference into something a profile may not ship and a page may not yet have fetched.
  # With no part, nothing answers, and undefined is the true answer: no inspector can be open.

  # THE MEMBER LIST A PERSON WOULD PICK FROM: the frontmost widget that answers selectionFromList and
  # holds a `list`, or undefined when no member list shows. The search visits the last child first
  # and a widget's children before itself (topWdgtSuchThat), so this is the RIGHTMOST member list of
  # the frontmost window holding one (a browser with no window is found the same way), or a member
  # list picked out of its browser that stands in front of it.
  #   A class's CATEGORIES list is never one (an object list: it answers chooseRow), and it is the
  # first view of an inspector on a class's prototype, so ON A CLASS THAT CARRIES CATEGORIES NO MEMBER
  # LIST STANDS until a category is chosen in that list: the member list is the category's, in the
  # column after the class's. Until then this answers ANOTHER window's member list, or undefined, so
  # the `…FromTopInspector…` verbs act on that other window's list and editor, or, with none, fail
  # (the code-pane verbs with NO MEMBER EDITOR): choose the category first
  # (chooseRowOfColumn_InputEvents_Macro on the class's column; "all" lists every member). A class
  # that names no category opens with its lone "all" chosen, its member list already beside it.
  topMemberList: ->
    world.topWdgtSuchThat (w) -> w.selectionFromList? and w.list?

  # THE BROWSER `inspector` STANDS IN: its nearest ancestor that answers showNextTo, or undefined --
  # the climb InspectorBrowserWdgt.holding makes, asked here by capability (the class is the lazy
  # part's)
  _browserHolding: (inspector) ->
    holder = inspector?.parent
    holder = holder.parent  until !holder? or holder.showNextTo?
    holder

  # THE MEMBER EDITOR `memberList` FEEDS, read off its browser's SEQUENCE: a choice in a member list
  # goes to the inspector standing next after the list's own inspector in the sequence of the browser
  # it stands in (InspectorBrowserWdgt.showChoice), so the editor it feeds is that next inspector's
  # view, while the view is a member editor (it holds a memberRef) standing in it, on a member of the
  # list's own subject. undefined when there is none: no member is chosen (the list's inspector is
  # its sequence's last), what stands next shows a value or a class (a member list), the editor
  # stands outside its inspector (picked out of it), the editor shows another subject's member (an
  # inspector between the two is gone from the browser, picked out of it), or the list feeds no
  # browser (a list picked out of its inspector, or an inspector picked out of its browser, which is
  # in no sequence: a choice there opens a window of its own).
  # Structural on purpose: a search for a code area with a Save would also meet a script's or a
  # console's, and "the topmost editor" would type into another window's editor
  # whenever two are open. Public, so a test holding a list of its own (a copied window's, the second
  # of two in one browser) reaches the editor of THAT list.
  #   An editor exists only once a member is chosen, and a choice of ANOTHER member replaces its
  # inspector with a new one holding a new editor (the same member chosen again reloads the editor
  # in place): ask again after every choice rather than keep an editor from before it.
  #   On a class that carries categories the list that feeds an editor is a CATEGORY's member list,
  # in the column after the class's (the class's categories list is no member list and feeds none:
  # topMemberList says why), and this reads it as it reads any: that list's subject is the class's
  # prototype, the holder its editor's memberRef names, and the editor stands next after the
  # category's inspector in the sequence. Until a category is chosen no member list stands in that
  # browser, so there is no list to hand here and no editor is fed.
  memberEditorFedBy: (memberList) ->
    inspector = memberList?.parent
    return undefined  unless inspector?.showsSubject?
    sequence = @_browserHolding(inspector)?.inspectors?() ? []
    at = sequence.indexOf inspector
    return undefined  if at < 0
    next = sequence[at + 1]
    view = next?.view
    view  if view?.memberRef? and view.parent is next and view.memberRef.holder is memberList.inspectedObject

  # The member editor the top member list feeds (memberEditorFedBy of topMemberList), or undefined.
  topMemberEditor: ->
    @memberEditorFedBy @topMemberList()

  # The `list` (a ListWdgt) of the top member list — the list the `…FromTopInspector…` toolkit verbs act
  # on, named by a public locator so macro source can hand it to the toolkit verbs below, which press a
  # list's verbs; undefined when no member list shows.
  topInspectorList: ->
    @topMemberList()?.list

  # ── A LIST'S VERBS ───────────────────────────────────────────────────────────────────────────────
  # A list view of an inspector (a member list) that offers VERBS ends in a band of drawn icon buttons,
  # one per verb it offers -- "add", "duplicate", "rename", "remove" -- each pressed for its verb
  # (ListVerbsBandWdgt: its buttons' argument is the verb, its tooltip the words a person reads). A
  # view that offers none has no band at all. The band and its buttons are found by what they ANSWER,
  # never by class: the band is the lazy 'meta-tools' part's and this toolkit the eager 'harness'
  # part's (the reason the inspector's locators above give).

  # THE BAND OF VERBS `listView` ENDS IN: the one cell of the view that answers buttonFor (a band of
  # verbs is the one cell that does), or undefined when the view has none -- a view that offers no
  # verb, or a band taken out of it, which is not its band.
  _listVerbsBandOf: (listView) ->
    (listView?.children ? []).find (cell) -> cell.buttonFor?

  # THE BUTTON OF `listView`'s band THAT PERFORMS `verb` ("add", "duplicate", "rename", "remove"), as
  # its band answers it (buttonFor), or undefined when the view's band offers no such verb or the view
  # has no band. Absence is a fact a test asserts, so it is answered, never thrown; a press asked of
  # an absent verb throws instead (clickListVerb_InputEvents_Macro). Its enabled state is its
  # isEnabled: a disabled button still catches a press, runs nothing, and says why beside the hand
  # (its view's whyVerbDoesNotApply, the reason its tooltip's second paragraph shows too).
  listVerbButtonOf: (listView, verb) ->
    @_listVerbsBandOf(listView)?.buttonFor verb

  # THE VERBS `listView`'s band offers, in its order, as the band answers them (ListVerbsBandWdgt.verbs),
  # [] when the view has no band. Asked of the band, never read off its pieces: what it offers and in
  # what order is the band's to say, as which button performs a verb is (listVerbButtonOf). Where its
  # buttons STAND is a test's own reading, off their geometry.
  listVerbsOf: (listView) ->
    @_listVerbsBandOf(listView)?.verbs() ? []

  # ── A BROWSER'S FIND… ────────────────────────────────────────────────────────────────────────────
  # An inspector browser whose first step lists names ends its trail in a FIND… button: its press opens a
  # one-line prompt for a name, whose OK -- or Enter in its field -- hands the name to the browser's find,
  # which walks to the one thing the name finds, opens a menu of several, or says in a bubble that it found
  # none (InspectorBrowserWdgt.findByName). The button is found by what it PRESSES and at whom, as the
  # browser's own trail reconcile reads it (_trailNames), never by its face, its place or its class: the
  # browser is the lazy 'meta-tools' part's and this toolkit the eager 'harness' part's.

  # THE FIND… BUTTON OF `browser`: the piece of its trail (browser.trail, while that band stands in it:
  # a band taken out of it is not its trail) that presses findByNamePopout at the browser, or undefined
  # where the browser offers none -- a browser on one text, a member or a class's comment opened alone,
  # or one showing nothing. Absence is a fact a test asserts, so it is answered, never thrown; a find
  # asked of an absent button throws instead (findByName_InputEvents_Macro).
  findButtonOf: (browser) ->
    trail = browser?.trail
    return undefined  unless trail?.parent is browser
    trail.children.find (piece) -> piece.target is browser and piece.action is "findByNamePopout"

  # WHERE THE NAMED ROW SITS RELATIVE TO THE PANE'S VISIBLE WINDOW — the one place that geometry is
  # computed, shared by the wheel's correction, the in-view check, the nudge and the click itself. The row is
  # found by identity (_listRowOf) and measured by its LABEL, the part of the row a click aims into.
  # The pane's window is expressed in the label's plane (screenPointToMyPlane — identity when the list
  # is unscrolled) so label and window are comparable numbers. undefined when the list has no such row.
  _listRowVisibility: (list, listItemString) ->
    row = @_listRowOf list, listItemString
    return undefined  unless row?
    label = row.label ? row
    paneTop = (label.screenPointToMyPlane new Point list.left(), list.top()).y
    paneBottom = (label.screenPointToMyPlane new Point list.left(), list.bottom()).y
    list: list
    row: row
    label: label
    paneTop: paneTop
    paneBottom: paneBottom
    visibleTop: Math.max label.top(), paneTop
    visibleBottom: Math.min label.bottom(), paneBottom

  # Does the row a _listRowVisibility measured show WHOLE in the pane — its label's top and bottom
  # both inside the window, not merely a slice of it?
  _listRowShowsWhole: (v) ->
    v.label.top() >= v.paneTop and v.label.bottom() <= v.paneBottom

  # ONE THUMB PIXEL toward the named row: the smallest drag of the list's bar, up when the row sits
  # above the window, down when it sits below, nothing when the row overlaps the window. On a long
  # member list one thumb pixel is worth many content pixels (a 10px thumb on a 140px bar over a
  # 10,000px list moves ~80px per pixel — nearly two rows).
  nudgeListTowardItem_InputEvents: (list, listItemString) ->
    v = @_listRowVisibility list, listItemString
    return  unless v?
    direction =
      if v.label.bottom() <= v.paneTop then -1
      else if v.label.top() >= v.paneBottom then 1
      else 0
    return  if direction is 0
    thumb = v.list.vBar.children[0]
    from = thumb.center()
    @_dragSliderButtonFromTo_InputEvents v.list.vBar, (thumb.localPointToScreen from), (thumb.localPointToScreen new Point from.x, from.y + direction)

  # THE WHEEL'S CORRECTION toward the named row, for a row the thumb drag left not WHOLE in the pane.
  # The drag lands within one thumb pixel, and on a long enough list one thumb pixel carries the window
  # further than the pane is tall (measured: 228px of a 21,000px class-member list per pixel, under a
  # 141px pane), so the window can step right over a row that falls between two of its stops. A wheel
  # notch scrolls by CONTENT pixels, so it carries the window the distance that centres the row in the
  # pane (_centringDelta). A row already whole, or no such row, queues nothing.
  wheelListTowardItem_InputEvents: (list, listItemString) ->
    v = @_listRowVisibility list, listItemString
    return  unless v? and not @_listRowShowsWhole v
    delta = @_centringDelta v.label.top(), v.label.bottom(), v.paneTop, v.paneBottom
    return  if delta is 0
    @wheelOn_InputEvents v.list, delta

  # THE DELTA THAT CENTRES the span [start, end] in the window [boxStart, boxEnd] on one axis: how far
  # the window must move for its middle to sit on the span's middle, to the whole pixel — positive when
  # the span's middle lies past the window's. The one rule both wheels that bring a row into view
  # scroll by (a list's, wheelListTowardItem_InputEvents; a menu's, wheelMenuTowardRow_InputEvents), so
  # a row lands well inside its box even where a finger's swipes land a few pixels short of the wheel,
  # and the press after it aims well inside the row.
  _centringDelta: (start, end, boxStart, boxEnd) ->
    Math.round ((start + end) - (boxStart + boxEnd)) / 2

  # THE WHEEL THAT BRINGS A MENU ROW INTO VIEW, for a row its pop-up's rows clip (_menuRowOutOfView):
  # ONE wheel over the rows (wheelOn_InputEvents — so a finger run swipes them, and the wheel is checked
  # to be one those rows take themselves), by the delta that centres the row in their box
  # (_centringDelta, the list wheel's rule). Sideways, only as far as the row needs
  # (_scrollDeltaBringingIntoView): rows span the menu's width, so centring one across it means nothing.
  # Answers whether it queued anything — a row that shows whole, or a widget in no scrolling rows,
  # takes no wheel — so the macro verb waits only when there is something to wait for. Handed no row
  # (undefined: a lookup that found nothing), it throws MENU ROW MISSING (_menuRowOutOfView).
  wheelMenuTowardRow_InputEvents: (row) ->
    out = @_menuRowOutOfView row
    return false  unless out?
    deltaY = if out.dy is 0 then 0 else @_centringDelta out.rowTop, out.rowBottom, out.boxTop, out.boxBottom
    @wheelOn_InputEvents out.viewport, deltaY, out.dx
    true

  # CLICK THE ROW OF `list` THAT STANDS FOR `listItemString` — found by identity (_listRowOf), so a
  # row whose rendered name is ellipsized is still the row it names.
  clickOnListItem_InputEvents: (list, listItemString, milliseconds = 1000, startTime = @stepTimeNow()) ->
    v = @_listRowVisibility list, listItemString
    unless v?
      throw new Error "#{list} has no row for '#{listItemString}'"

    # AIM INTO THE ROW'S VISIBLE SLICE — the intersection of its label's box with the pane's
    # visible window. A list scrolled by a thumb drag alone is quantized to scrollbar pixels, so a
    # member-list length change can leave the found row EDGE-CLIPPED at the pane's top or
    # bottom, and the aim must stay inside what is actually showing: in a member list, a point
    # above the window lands on the TOGGLES band that sits directly above the list, which flips a
    # toggle (methods/fields/inherited) instead of selecting the row — a click that changes the
    # member list's filter and selects nothing, while looking like an ordinary settled state.
    # A slice too thin for the 2px insets is aimed at its middle; a row with NO visible slice
    # is not clicked blind — the scroll left it unreachable, which is a fault to raise, naming
    # the row, rather than a click to place somewhere arbitrary.
    # The arithmetic is done in the label's plane (_listRowVisibility), and the resulting point
    # is AIMED at its on-screen pixel; the click verifies that its press lands on the row.
    if v.visibleBottom <= v.visibleTop
      throw new Error "row '#{listItemString}' of #{v.list} has no visible slice in the pane (row #{v.label.top()}..#{v.label.bottom()}, pane #{v.paneTop}..#{v.paneBottom}) — scroll it into view before clicking"
    lowestAim = v.visibleTop + 2
    highestAim = v.visibleBottom - 2
    clickY =
      if highestAim < lowestAim
        (v.visibleTop + v.visibleBottom) / 2
      else
        Math.min (Math.max (v.label.top() + 2), lowestAim), highestAim
    clickY = Math.round clickY
    pressPoint = v.label.localPointToScreen new Point (v.label.left() + 10), clickY
    gesture = =>
      @_aimingAt v.row, "clickOnListItem", =>
        @moveToAndClick_InputEvents pressPoint, "left button", milliseconds, startTime
    @_clickOnAControl v.row, "clickOnListItem", gesture, at: pressPoint

  # ── A COLUMN OF A BROWSER'S SET, BROUGHT INTO VIEW ─────────────────────────────────────────────────
  # An inspector browser's inspectors are the COLUMNS of its set, which is the plane of the set's
  # viewport (InspectorRowViewportWdgt): a set wider than its viewport overflows it and scrolls
  # sideways, and after a choice the browser brings the column that choice shows into view, so a
  # column further left stands scrolled out of view. A press aimed into such a column meets whatever the
  # viewport shows there (AIM MISSED), so a step reaching back to it brings it into view first, as a
  # person does: bringColumnIntoView_InputEvents_Macro, one sideways wheel over the set at a time (a
  # swipe under a finger), each moving the set one of the rest points its scroll comes to rest at. The
  # set's viewport is the `viewport` of the browser a column stands in (_browserHolding), found by what
  # the browser answers, never by its class (the classes are the lazy part's).

  # WHERE `column` STANDS AGAINST ITS SET'S VIEWPORT, across: undefined while it shows whole there (a
  # column wider than the viewport, as much of itself as it can, its left edge on the viewport's, where
  # the browser itself reveals such a column: InspectorRowViewportWdgt.revealColumn), else the viewport,
  # the column's and the viewport's spans across the screen, and dx, how far the viewport's offset must
  # move to show it the least way (_scrollDeltaBringingIntoView, the menu row's rule; positive: toward
  # the set's end). Both boxes are carried to the screen, since the column's plane is the scrolled one
  # and the viewport's is not. A pure read, which moves nothing: the wheel and the assertion both ask
  # it. Handed no widget (a column a step looked up and did not find) or a widget that is no column of
  # a browser's set (one a person picked out), it THROWS a named fault rather than answer "in view".
  _columnOutOfView: (column) ->
    unless @_isWidgetTarget column
      throw new Error "COLUMN MISSING: a column to bring into view or to check is #{column}, not a widget — take it from its browser's inspectors()"
    viewport = @_browserHolding(column)?.viewport
    unless viewport? and column in (viewport.contents?.columns?() ? [])
      throw new Error "NOT A COLUMN: #{column} stands in no inspector browser's set, so no set's viewport shows it"
    columnLeft = (column.localPointToScreen new Point column.left(), column.top()).x
    columnRight = (column.localPointToScreen new Point column.right(), column.top()).x
    boxLeft = (viewport.localPointToScreen new Point viewport.left(), viewport.top()).x
    boxRight = (viewport.localPointToScreen new Point viewport.right(), viewport.top()).x
    dx =
      if columnRight - columnLeft > boxRight - boxLeft
        columnLeft - boxLeft
      else
        @_scrollDeltaBringingIntoView columnLeft, columnRight, boxLeft, boxRight
    return undefined  if dx is 0
    viewport: viewport
    columnLeft: columnLeft
    columnRight: columnRight
    boxLeft: boxLeft
    boxRight: boxRight
    dx: dx

  # THE TRAVEL ONE NOTCH MOVES `viewport`, a browser's set's viewport, toward dx's side (dx > 0: toward
  # the set's end), in its scroll offset's own sense: to the next of its REST POINTS that way -- the left
  # edges of its set's columns short of the end of its scroll (InspectorRowWdgt.columnLefts), and that
  # end, its plane's width less its own -- or nothing at the last of them. Read off the set as a person
  # reads the columns' edges off the screen; a notch moves there whatever its size, and a stroke rests on
  # the rest point nearest where it ends (InspectorRowViewportWdgt), so this is the travel a finger's
  # swipe carries to make the notch's move.
  _setTravelTowardSide: (viewport, dx) ->
    offset = viewport.getScrollX()
    end = Math.max 0, viewport.contents.width() - viewport.width()
    edges = (left for left in viewport.contents.columnLefts() when left < end).concat [end]
    next = if dx > 0 then (edge for edge in edges when edge > offset)[0] else (edge for edge in edges when edge < offset).pop()
    (next ? offset) - offset

  # THE LIST ROW a sideways wheel over `viewport`'s set is aimed at (wheelSetTowardColumn_InputEvents):
  # the first row showing whole in its list's pane (_firstRowShowingWholeIn), of the WIDEST LIST among
  # the columns of the set that show whole and whose view, standing in it, holds a list -- a member
  # list's, an object list's; an editor holds none (the first of two lists as wide) -- as {list, row},
  # or undefined when no column that shows holds one.
  # A ROW, and never the viewport: the wheel's check holds a wheel named for a scroller to the first
  # widget that takes it (wheelOn_InputEvents), which over a column is its list, while a row takes no
  # scroll itself -- its list, with no sideways travel, hands a sideways notch on
  # (ViewportWdgt.scrolledBy), and the set's viewport takes it. The widest, because a finger's swipe
  # stays inside the list it starts on, and the widest list carries the longest one.
  _listRowOfAColumnShowingIn: (viewport) ->
    best = undefined
    for column in viewport.contents.columns() when column.view?.list? and column.view.parent is column
      list = column.view.list
      continue  if (best? and list.width() <= best.list.width()) or (@_columnOutOfView column)?
      row = @_firstRowShowingWholeIn list
      best = {list: list, row: row}  if row?
    best

  # THE FIRST ROW OF `list` THAT SHOWS WHOLE in its pane, top to bottom (_listRowVisibility,
  # _listRowShowsWhole), or undefined
  _firstRowShowingWholeIn: (list) ->
    for row in @_listRows list
      v = @_listRowVisibility list, row.labelString
      return row  if v?.row is row and @_listRowShowsWhole v
    undefined

  # A FINGER'S WHEEL OVER `row` of `list` KEPT TO ONE SWIPE (wheelSetTowardColumn_InputEvents): the
  # travel `travel` asks, cut to what one swipe carries across the row where its list's swipe box shows
  # it (_swipeBoxOf, _swipeReach: a longer one would be split into swipes, each a stroke of its own,
  # each resting on its own end), and the fraction along the row the swipe starts from, so that, centred
  # on that span, it ends inside it too (the swipe runs against the offset's travel: the content follows
  # the finger). A swipe cut short still comes to rest on the rest point the travel reaches while it
  # carries more than half of it. Answers [the travel, the fraction].
  _oneSwipeOverRow: (row, list, travel) ->
    box = @_swipeBoxOf list
    rowLeft = (row.localPointToScreen new Point row.left(), row.top()).x
    rowRight = (row.localPointToScreen new Point row.right(), row.top()).x
    spanStart = Math.max box[0].x, rowLeft
    spanEnd = Math.min box[1].x, rowRight
    carried = (Math.sign travel) * (Math.min (Math.abs travel), (@_swipeReach spanEnd - spanStart))
    start = (spanStart + spanEnd + carried) / 2
    [carried, [(start - rowLeft) / (rowRight - rowLeft), 0.5]]

  # ONE SIDEWAYS WHEEL over a browser's set toward `column`, a column its set's viewport does not show
  # whole (_columnOutOfView). Under a mouse, one NOTCH: the set moves one rest point that way whatever the
  # notch's size (InspectorRowViewportWdgt._wheelTravelX). Under a finger, one SWIPE (wheelOn's
  # translation) of the travel to that same rest point (_setTravelTowardSide), kept to one swipe
  # (_oneSwipeOverRow). Either aims at a list ROW of a column that shows whole
  # (_listRowOfAColumnShowingIn), its press checked to land on that row (wheelOn_InputEvents). Answers
  # whether it queued anything -- a column that shows whole, or a set already at its last rest point that
  # way, takes no wheel -- so the macro verb waits only when there is something to wait for. Throws NO
  # LIST ROW IN VIEW where no column that shows holds a list row to aim at: a wheel over an editor's code
  # area is that area's own.
  wheelSetTowardColumn_InputEvents: (column) ->
    out = @_columnOutOfView column
    return false  unless out?
    aim = @_listRowOfAColumnShowingIn out.viewport
    unless aim?
      throw new Error "NO LIST ROW IN VIEW: wheelSetTowardColumn aims its wheel at a row of a list in a column of #{out.viewport}'s set that shows whole, and no column that shows holds one"
    travel = @_setTravelTowardSide out.viewport, out.dx
    return false  if travel is 0
    fraction = [0.5, 0.5]
    [travel, fraction] = @_oneSwipeOverRow aim.row, aim.list, travel  if @fingerMode()
    @wheelOn_InputEvents aim.row, 0, travel, fraction
    true


  # THE CODE-PANE VERBS act on the member editor the top member list feeds (topMemberEditor): the
  # view of the inspector right of that list's, on the member chosen in it. Each finds it afresh as it
  # is called, since a choice of another member replaces it with a new one; reached while there is
  # none -- no member chosen yet -- a verb throws NO MEMBER EDITOR, naming itself, rather than reading
  # a code area of undefined.
  _topMemberEditorFor: (verb) ->
    editor = @topMemberEditor()
    return editor  if editor?
    unless (memberList = @topMemberList())?
      throw new Error "NO MEMBER EDITOR: #{verb} acts on the editor the top member list feeds, and no member list shows — open an inspector first (bringUpInspector_InputEvents_Macro)"
    throw new Error "NO MEMBER EDITOR: #{verb} acts on the editor #{memberList} feeds, and none stands after it in its browser — choose a member in it first (bringInViewAndClickOnListItemFromTopInspector_InputEvents_Macro)"

  # Click into the top member editor's code text just before or after the Nth occurrence of
  # `codeString`; verifies that the press lands on that text.
  clickOnCodeBoxFromTopInspectorAtCodeString_InputEvents: (codeString, occurrenceNumber = 1, after = true,  milliseconds = 1000, startTime = @stepTimeNow()) ->
    textWidget = (@_topMemberEditorFor "clickOnCodeBoxFromTopInspectorAtCodeString").textWidget

    slotCoords = textWidget.text.getNthPositionInStringBeforeOrAfter codeString, occurrenceNumber, after

    # slotCoordinates is PLANE-local to the editor's text — aim at its on-screen pixel
    # (identity when its code area is unscrolled)
    clickPosition = textWidget.localPointToScreen textWidget.slotCoordinates(slotCoords).translateBy new Point 3,3

    gesture = =>
      @_aimingAt textWidget, "clickOnCodeBoxFromTopInspectorAtCodeString", =>
        @moveToAndClick_InputEvents clickPosition, "left button", milliseconds, startTime
    @_clickOnAControl textWidget, "clickOnCodeBoxFromTopInspectorAtCodeString", gesture, at: clickPosition

  # Press the top member editor's Save, at its footer band's right; verifies that the press lands on
  # it. A member whose holder no Save edits (MemberRef.canEdit: a number, a Point, a plain object, a
  # built-in class's prototype) gets an editor with no Save and no footer band, and a press asked of
  # one throws NO SAVE BUTTON, naming the editor and its member.
  clickOnSaveButtonFromTopInspector_InputEvents: (milliseconds = 1000, startTime = @stepTimeNow()) ->
    editor = @_topMemberEditorFor "clickOnSaveButtonFromTopInspector"
    unless editor.saveButton?
      throw new Error "NO SAVE BUTTON: clickOnSaveButtonFromTopInspector presses the Save of #{editor}, and its member '#{editor.memberRef.name}' is edited by no Save (MemberRef.canEdit)"
    @_clickOnAControl editor.saveButton, "clickOnSaveButtonFromTopInspector", => @moveToAndClick_InputEvents editor.saveButton, "left button", milliseconds, startTime

  # Scroll the top member editor's code area toward the Nth occurrence of `codeString`: drag its
  # vertical bar to the share of its travel that the string's line is of the text's lines. A code
  # area whose text fits it vertically shows no vertical bar and has nothing to bring into view, so
  # nothing is pressed: a drag pressed where that bar would be lands on the code area itself, and a
  # mouse drag there carries away what holds it, its window (or its browser, with no window).
  bringcodeStringFromTopInspectorInView_InputEvents: (codeString, occurrenceNumber = 1, after = true) ->
    editor = @_topMemberEditorFor "bringcodeStringFromTopInspectorInView"

    vBar = editor.tempPromptEntryField.vBar
    return  unless vBar.visibleBasedOnIsVisibleProperty()

    textWidget = editor.textWidget
    slotCoords = textWidget.text.getNthPositionInStringBeforeOrAfter codeString, occurrenceNumber, after
    index = textWidget.slotRowAndColumn(slotCoords)[0]
    total = textWidget.wrappedLines.length
    # a one-line content collapses the fraction to 0/0 — the top of the (zero) travel
    @_dragVerticalSliderButtonToTravelFraction_InputEvents vBar, (if total > 1 then index / (total-1) else 0)

  # The reusable "verb" library for high-level macro tests: returns a Set of
  # macro SUBROUTINES (bringUpInspector, clickMenuItemOfWidget, takeScreenshot,
  # …) that any test's main macro can call by name. A macro test ships only its
  # own main macro (as a string in its _automationCommands.js); the harness
  # (AutomatorPlayer._startTheTestsMacro) links the main macro against THIS shared set, so the common
  # navigation/assertion verbs aren't copied into every test. The verbs compose
  # the @..._InputEvents primitives defined above.
  standardMacroSubroutines: ->
    # Function vs macro: a function executes fully within the CURRENT cycle, so it can push future events
    # "blindly" but cannot observe how the world looks after they run; a macro is a generator that yields
    # across cycles, so it CAN check world state between steps (open a menu, confirm an item exists, then
    # click it). Implication: a macro may call functions, but a function cannot call a macro. A macro must
    # call another macro or `yield` itself — one that does neither runs one-shot in a single cycle and
    # should just be a function. A well-formed macro drains the input queue itself before returning, so
    # its caller never needs an extra wait after calling it.

    macroSubroutines = new Set

    macroSubroutines.add Macro.fromString """
      step_Macro = (what, bodies) ->
        # ONE STEP OF A TEST, written once with up to two bodies (src/macros/CLAUDE.md, "Drive mode"):
        # `events: ->` does the intent by gesture, as a person does, `script: ->` by public method, and the run's
        # drive mode picks one (beginStep: this mode's, else the only one, which then says `why:`). A body
        # returns what the step hands on (a stage returns the widgets it made, as an array the caller
        # destructures); a body that yields is a generator and is run through. The queue is drained before the body — a script call meets the world every gesture
        # before it left — and after it, so the next step starts from a settled world in both modes.
        ran = @beginStep what, bodies
        yield "waitNoInputsOngoing"
        result = bodies[ran].call this
        if result? and typeof result.next is "function"
          result = yield from result
        yield "waitNoInputsOngoing"
        @endStep()
        return result
    """

    # The verbs below that press menu rows bring each row into view before pressing it
    # (bringMenuRowIntoView_InputEvents_Macro, which takes no wheel and no cycle for a row that already
    # shows), on the menu captured BEFORE the wheel: under a finger the wheel is swipes, each ending in a
    # pointer-up, and every pointer-up clears the fresh pop-ups getMostRecentlyOpenedMenu reads.
    macroSubroutines.add Macro.fromString """
      bringMenuRowIntoView_InputEvents_Macro = (row) ->
        # BRING A MENU ROW INTO VIEW THROUGH THE INPUT QUEUE: one wheel over the pop-up's rows, by the
        # delta that centres the row (wheelMenuTowardRow_InputEvents; a finger run swipes the rows), then
        # the row must show whole (assertMenuRowInView), never a second try. A row that already shows
        # takes no wheel and no cycle. The locators find a row wherever it is and scroll nothing, and a
        # press aimed at a row the rows clip is refused (MENU ROW OUT OF VIEW), so a step reaching past
        # the fold says so with this first, on the row it is about to press, holding the menu from
        # before the wheel.
        if @wheelMenuTowardRow_InputEvents row
          yield "waitNoInputsOngoing"
        @assertMenuRowInView row
    """

    # THE INSPECTOR VERBS. bringUpInspector opens a widget's inspector as a person does, its menu's
    # "Dev" then "Inspect": a window whose content is an inspector browser, its one inspector on the
    # widget, its view a member list; bringUpCodeBrowser, its twin, opens the CODE BROWSER the same way,
    # "Dev" then "Code browser": a window whose browser's one inspector is on the packages, its view
    # their list. bringInViewAndClickOnListItemFromTopInspector chooses a member in the top member list
    # (topInspectorList), which puts an inspector on that member next in the browser's sequence (its
    # body, below the lists), its view the member editor the code-pane verbs act on (topMemberEditor);
    # bringUpInspectorAndSelectListItem is the two, one after the other. Further down,
    # bringColumnIntoView scrolls a browser's set to a column of it its viewport does not show whole,
    # chooseRowOfColumn chooses a row of a column's list wherever the column stands (a package, a
    # class, a category, a member: the column brought into view, then its row brought into view and
    # clicked), clickViewToggle shows another view of an inspector's subject (its chooser's toggle, by
    # the face it shows), clickListVerb presses one of a list's verbs (its band's button, by the verb) and
    # answerListVerbPrompt answers the prompt such a press opens (answerPrompt, the prompt half it shares),
    # findByName makes a find by name through a browser's Find… button and its prompt and answers what the
    # find opened, answerFindMenu chooses a row of the menu a find opens, and dragSplitControlBy sizes what
    # a divider sizes -- the column on its left, or the strip of lists above the body -- by the divider or
    # by the split button joined to it.
    macroSubroutines.add Macro.fromString """
      bringUpInspector_InputEvents_Macro = (whichWidget) ->
        clickMenuItemOfWidget_InputEvents_Macro whichWidget, "Dev"
        devMenu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu devMenu, "Inspect")
        @moveToItemOfMenuAndClick_InputEvents devMenu, "Inspect"
        yield "waitNoInputsOngoing"
    """

    # THE CODE BROWSER BROUGHT UP, as a person brings it up -- bringUpInspector's twin:
    # bringUpCodeBrowser_InputEvents_Macro(whichWidget) opens `whichWidget`'s menu (a right-click on
    # it, a hold under a finger, the press verified to meet it), presses its "Dev" row, then the "Code
    # browser" row of the Dev tools menu that opens (MenusHelper.popUpDevToolsMenu), each row brought
    # into view before its press (bringMenuRowIntoView, on the menu held from before it) and each press
    # verified to land on its row, and drains the queue. The row opens a browser on the PACKAGES
    # (MenusHelper.openCodeBrowser: a row per part the artifact ships) in a window of its own, whatever
    # widget the menu was opened on: the widget is where the menu opens, never the browser's subject.
    # `whichWidget` is one whose menu offers "Dev" (any widget's in dev mode, every harness world's:
    # finishWorldSetup); the desktop's own menu has no "Dev" row.
    macroSubroutines.add Macro.fromString """
      bringUpCodeBrowser_InputEvents_Macro = (whichWidget) ->
        clickMenuItemOfWidget_InputEvents_Macro whichWidget, "Dev"
        devMenu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu devMenu, "Code browser")
        @moveToItemOfMenuAndClick_InputEvents devMenu, "Code browser"
        yield "waitNoInputsOngoing"
    """

    macroSubroutines.add Macro.fromString """
      bringUpInspectorAndSelectListItem_InputEvents_Macro  = (whichWidget, whichItem) ->
        bringUpInspector_InputEvents_Macro whichWidget
        bringInViewAndClickOnListItemFromTopInspector_InputEvents_Macro whichItem
    """

    macroSubroutines.add Macro.fromString """
      bringInViewAndClickOnListItemFromTopInspector_InputEvents_Macro = (whichItem) ->
        bringInViewAndClickOnListItem_InputEvents_Macro @topInspectorList(), whichItem
    """

    macroSubroutines.add Macro.fromString """
      bringListItemInView_InputEvents_Macro = (list, whichItem) ->
        # BRING THE NAMED ROW INTO VIEW, WHOLE: the list's bar for REACH, one wheel for PRECISION. The
        # thumb drag carries the window to the row's share of the list in one gesture, however long the
        # list, which no wheel stands in for: a finger's wheel is a bounded number of swipes, each no
        # longer than the pane. The drag runs even when the row already shows, so where the list comes
        # to rest depends on the row and the list (its length and the row's index in it), never on how
        # the list was scrolled before. It lands within one thumb pixel, and on a long list that pixel is
        # worth whole rows — so a member added ANYWHERE in the list (a new method of a widely inherited
        # class, shown with Inherited on) can move where a row it leaves whole comes to rest; a row it
        # leaves not whole is centred by ONE wheel, which scrolls by content pixels
        # (wheelListTowardItem_InputEvents).
        # A row still not whole after that is a fault, recorded (assertListItemInView), never a scroll to
        # try again. It acts on the list it is GIVEN, so a test holding two member lists (two windows,
        # or two in one row) names the one it means instead of arranging which one is on top.
        @scrollInspectorListItemIntoView_InputEvents list, whichItem
        yield "waitNoInputsOngoing"
        @wheelListTowardItem_InputEvents list, whichItem
        yield "waitNoInputsOngoing"
        @assertListItemInView list, whichItem
    """

    macroSubroutines.add Macro.fromString """
      bringInViewAndClickOnListItem_InputEvents_Macro = (list, whichItem) ->
        # the row brought into view, whole, then clicked: the click verifies its press meets the row
        bringListItemInView_InputEvents_Macro list, whichItem
        @clickOnListItem_InputEvents list, whichItem
        yield "waitNoInputsOngoing"
    """

    macroSubroutines.add Macro.fromString """
      bringColumnIntoView_InputEvents_Macro = (column) ->
        # BRING A COLUMN OF A BROWSER'S SET INTO VIEW THROUGH THE INPUT QUEUE, as a person scrolls the set
        # to it: one sideways wheel over the set toward it at a time (wheelSetTowardColumn_InputEvents; a
        # finger run swipes), each moving the set one rest point, while the column does not show whole --
        # at most one wheel per column of the set (its rest points are its columns' left edges and the end
        # of its scroll, so no column stands more of them away) -- then the column must show whole
        # (assertColumnInView), never a try past that bound. A column that already shows takes no wheel
        # and no cycle. The locators find a column wherever it stands and scroll nothing, and a press
        # aimed into a column scrolled out meets what the set's viewport shows there instead (AIM
        # MISSED), so a step reaching back to one says so with this first, on the column it is about to
        # press in.
        wheelsLeft = column?.parent?.columns?().length ? 0
        while wheelsLeft > 0 and @wheelSetTowardColumn_InputEvents column
          yield "waitNoInputsOngoing"
          wheelsLeft--
        @assertColumnInView column
    """

    # A ROW OF A COLUMN CHOSEN, wherever the column stands, as a person chooses it, in two gestures:
    # chooseRowOfColumn_InputEvents_Macro(column, label) brings `column` -- a column of a
    # browser's set, an inspector of its sequence (browser.inspectors()) -- into view
    # (bringColumnIntoView: a sideways wheel at a time, a swipe under a finger; a column that shows
    # whole takes none), then brings the row of its view's list that stands for `label` into view,
    # whole, and clicks it (bringInViewAndClickOnListItem: the row found by its labelString, the press
    # verified to meet it), and drains the queue. ONE verb for every level of the code browser -- a
    # package, a class, a category, a member -- and for any list a column's view holds (a member
    # list's, an object list's), since a row is found by its label whatever the list; what the choice
    # opens is the list's to say (an object list's row its object in the column after it, a member
    # row its member in the body). Handed what is no column of a set, it raises bringColumnIntoView's
    # fault (COLUMN MISSING, NOT A COLUMN); a column whose view holds no list standing in it (an
    # editor's, a view picked out of its inspector) is a fault too, NO LIST IN COLUMN, raised naming
    # the column and the label: a press is never placed elsewhere.
    macroSubroutines.add Macro.fromString """
      chooseRowOfColumn_InputEvents_Macro = (column, label) ->
        bringColumnIntoView_InputEvents_Macro column
        list = column.view?.list  if column.view?.parent is column
        unless list?
          throw new Error "NO LIST IN COLUMN: chooseRowOfColumn chooses the row '" + label + "' of the list of " + column + "'s view, and no list stands in that view"
        bringInViewAndClickOnListItem_InputEvents_Macro list, label
    """

    # AN INSPECTOR'S VIEW TOGGLE CLICKED, as a person clicks it (a tap under a finger): the toggle of the
    # inspector's CHOOSER band -- one toggle per view its subject offers, the shown one ON
    # (InspectorWdgt._views) -- that shows `face` ("Members", "Children", "Instances", "Subclasses"); the
    # press is verified to land on it, and the queue drained. The toggle is found by what it SHOWS and
    # what it answers, never through the inspector's own record of its views (viewToggles,
    # shownViewTitle: the rule a test of the switch holds to account) and never by its class (the
    # inspector's are the lazy part's): a toggle is the one control that answers setOn
    # (LabelledToggleWdgt), met among the pieces of the inspector's OWN cells, which only its chooser's
    # are; a member list's filter toggles stand a cell deeper, in the member list, and are never met. An
    # inspector showing no such toggle (one view only, or other faces) is a fault, raised naming the
    # faces it shows: a press is never placed elsewhere.
    macroSubroutines.add Macro.fromString """
      clickViewToggle_InputEvents_Macro = (inspector, face) ->
        toggle = undefined
        faces = []
        for cell in (inspector?.children ? [])
          for piece in (cell.children ? []) when piece.setOn? and piece.faceWidget?
            faces.push piece.faceWidget.text
            toggle = piece  if piece.faceWidget.text is face
        unless toggle?
          throw new Error "NO VIEW TOGGLE: clickViewToggle clicks the toggle '" + face + "' of the chooser of " + inspector + ", which shows " + (if faces.length > 0 then faces.join(", ") else "no chooser")
        @clickOnControl_InputEvents toggle
        yield "waitNoInputsOngoing"
    """

    # A LIST'S VERB PRESSED, as a person presses it (a tap under a finger): the button of `listView`'s band
    # of verbs that performs `verb` ("add", "duplicate", "rename", "remove"), found by the verb it answers
    # (listVerbButtonOf), never by its mark, its place or its class; the press is verified to land on it,
    # and the queue drained. A disabled button is pressed all the same -- it acts on nothing and says its
    # reason in a bubble (SimpleButtonWdgt's whyDisabledQuery), as a person's press on it does; that bubble
    # stands until answered, so a macro answers it before its next aim. A view whose band offers no such verb, or that has no
    # band, is a fault, raised naming the verbs it offers (listVerbsOf): a press is never placed elsewhere.
    macroSubroutines.add Macro.fromString """
      clickListVerb_InputEvents_Macro = (listView, verb) ->
        button = @listVerbButtonOf listView, verb
        unless button?
          offered = @listVerbsOf listView
          throw new Error "NO LIST VERB: clickListVerb presses the '" + verb + "' button of the band of verbs of " + listView + ", which offers " + (if offered.length > 0 then offered.join(", ") else "no verb")
        @clickOnControl_InputEvents button
        yield "waitNoInputsOngoing"
    """

    # A PROMPT ANSWERED, as a person answers it: `prompt` -- a prompt held from right after it opened
    # (getMostRecentlyOpenedMenu is cleared by every pointer-up) -- gets `typed` typed into its field,
    # which opens editing with the text it holds SELECTED (PromptWdgt.editMyFieldAsIOpen), so the typing
    # REPLACES that text, or, with `appending: true`, is added after it (an ArrowRight first, which ends
    # the selection at the text's end, as a person's does); then its OK is pressed (a real button:
    # clickPromptButton, the press verified on it), or, with `pressingEnter: true`, Enter is pressed in
    # its field instead, which presses that OK as a click on it does (PromptWdgt.accept), with no
    # pointer moved. The queue is drained after each. How the typing meets the text and how the answer is
    # given are configuration, so they ride `options`, never a bare positional flag. Handed what is no
    # prompt -- the pop-up that ends in a row of buttons (buttonsRow), asked by what it answers, as
    # clickPromptButton finds its OK -- it is a fault, raised naming it: the typing is never sent
    # elsewhere. The one prompt half of every verb that answers a prompt its press opens
    # (answerListVerbPrompt, findByName).
    macroSubroutines.add Macro.fromString """
      answerPrompt_InputEvents_Macro = (prompt, typed, options = {}) ->
        unless prompt?.buttonsRow?
          throw new Error "NO PROMPT: answerPrompt types '" + typed + "' into the field of a prompt, and " + prompt + " is none"
        if options.appending
          @syntheticEventsShortcutsAndSpecialKeys_InputEvents "ArrowRight"
          yield "waitNoInputsOngoing"
        @syntheticEventsStringKeys_InputEvents typed
        yield "waitNoInputsOngoing"
        if options.pressingEnter
          @syntheticEventsShortcutsAndSpecialKeys_InputEvents "Enter"
        else
          @clickPromptButton_InputEvents prompt, "OK"
        yield "waitNoInputsOngoing"
    """

    # A LIST VERB'S PROMPT ANSWERED, as a person answers it: the verb pressed (clickListVerb; Add…,
    # Duplicate… and Rename… each open a prompt asking for a name), the prompt held from right after it
    # opens, then answered (answerPrompt: `typed` in place of the name it holds, or after it with
    # `appending: true`, then its OK, or Enter with `pressingEnter: true`). A press that opens no prompt
    # (a verb that asks for no name, a disabled button, a refusal said instead) is a fault, raised naming
    # the verb and the list: the typing is never sent elsewhere.
    macroSubroutines.add Macro.fromString """
      answerListVerbPrompt_InputEvents_Macro = (listView, verb, typed, options = {}) ->
        clickListVerb_InputEvents_Macro listView, verb
        prompt = @getMostRecentlyOpenedMenu()
        unless prompt?.buttonsRow?
          throw new Error "NO PROMPT: answerListVerbPrompt answers the prompt the '" + verb + "' button of " + listView + " opens, and its press opened none"
        answerPrompt_InputEvents_Macro prompt, typed, options
    """

    # A FIND BY NAME in an inspector browser, as a person makes it: `browser`'s Find… button
    # (findButtonOf, found by what it presses) pressed, the press verified on it, the prompt it opens held
    # and answered (answerPrompt: `typed` typed into its field, which opens empty, then its OK, or Enter
    # with `pressingEnter: true`), the queue drained. It ANSWERS the pop-up the find opened: the menu of
    # what it found where it found several (titled "Which class?" or "Which member?", one row per thing,
    # each reading its words as written: answerFindMenu chooses one), or the bubble that says it found
    # nothing or too many -- the pop-up most recently BUILT once the answer began, shown: one the find
    # built at the OK's release or at the Enter, both of which build it where it stays fresh
    # (world.freshlyCreatedPopUps), never one built before the answer --; undefined where the find
    # opened none (it walked to the one thing it found, or the name was empty). A browser whose trail
    # offers no Find… button, and a press that opens no prompt, are faults, raised naming the browser:
    # the typing is never sent elsewhere.
    macroSubroutines.add Macro.fromString """
      findByName_InputEvents_Macro = (browser, typed, options = {}) ->
        button = @findButtonOf browser
        unless button?
          throw new Error "NO FIND BUTTON: findByName presses the Find… button of the trail of " + browser + ", which offers none"
        @clickOnControl_InputEvents button
        yield "waitNoInputsOngoing"
        prompt = @getMostRecentlyOpenedMenu()
        unless prompt?.buttonsRow?
          throw new Error "NO PROMPT: findByName answers the prompt the Find… button of " + browser + " opens, and its press opened none"
        builtBefore = new Set world.freshlyCreatedPopUps
        answerPrompt_InputEvents_Macro prompt, typed, options
        opened = @getMostRecentlyOpenedMenu()
        return opened  if world.freshlyCreatedPopUps.has(opened) and not builtBefore.has(opened) and @popUpIsShown(opened)
        return undefined
    """

    # A ROW OF THE MENU A FIND OPENED, CHOSEN, as a person chooses it: the row of `menu` (the menu
    # findByName answered, held from right after it opened) that reads `words` -- the words naming what
    # the find found AS THEY ARE WRITTEN, data, never re-cased ("Point3D", "Point.add", "color") --
    # brought into view (bringMenuRowIntoView: a find's menu can reach past a short desktop's fold) and
    # pressed, the press verified on it, and the queue drained: the browser walks to what the row names,
    # as a find of those words does. A menu that is not shown is a fault, raised naming it; a menu with
    # no row reading `words`, or several, raises getTextMenuItemFromMenu's, naming the rows it has: a
    # press is never placed elsewhere.
    macroSubroutines.add Macro.fromString """
      answerFindMenu_InputEvents_Macro = (menu, words) ->
        unless @popUpIsShown menu
          throw new Error "NO FIND MENU: answerFindMenu chooses the row '" + words + "' of the menu a find opened, and " + menu + " is not shown"
        row = @getTextMenuItemFromMenu menu, words
        bringMenuRowIntoView_InputEvents_Macro row
        @clickOnControl_InputEvents row
        yield "waitNoInputsOngoing"
    """

    # A DRAG ON ONE OF A SPLIT'S CONTROLS by `delta`, a Point (a column divider's drag reads its x, the
    # body's divider's its y; the other is the pointer's own wander) -- a divider of an inspector browser
    # (InspectorDividerWdgt, the mouse's way: between two columns of its set, or between its set and its
    # body below) or the split button leading the header of the inspector after it (SplitGripWdgt, the
    # finger's way) -- in LEGS, as a person drags: the press on the control (its centre, the press
    # verified to land on it), drained, so the drag starts where it pressed; then a move with the button
    # held to delta from the press, and the release. Under a finger the press is a touch-down, the move
    # the finger's move stream and the release its lift: a plain touch stroke with NO hold, right for
    # both controls, which own the drags that start on them (ownsDragsStartingOnMe: a finger's press arms
    # at once), where syntheticEventsMouseMovePressDragRelease would hold first. The first move sample
    # lands on the press point, where the drag takes its anchor, so both pointers size what the divider
    # sizes by exactly delta along its axis, never below that cell's least size nor above the most its
    # holder allows. The control is chrome: it stays where it stands, keeps the press (no pane around it
    # scrolls), and its nonFloatDragging sizes the cell. In script mode, under a mouse, the drag is done by script
    # (dragSplitControlByScript_InputEvents: the size the drag states, by the cell's public setStatedSize); under a
    # finger it KEEPS its gesture, counted with its reason (pressSplitControl_InputEvents, its press).
    macroSubroutines.add Macro.fromString """
      dragSplitControlBy_InputEvents_Macro = (control, delta) ->
        if @splitControlDragsByScript()
          @dragSplitControlByScript_InputEvents control, delta
          yield "waitNoInputsOngoing"
          return
        @pressSplitControl_InputEvents control
        yield "waitNoInputsOngoing"
        pressedAt = world.hand.position()
        @syntheticEventsMouseMove_InputEvents (pressedAt.add delta), "left button"
        yield "waitNoInputsOngoing"
        @syntheticEventsMouseUp_InputEvents()
        yield "waitNoInputsOngoing"
    """

    macroSubroutines.add Macro.fromString """
      clickMenuItemOfWidget_InputEvents_Macro = (whichWidget, whichItem) ->
        @openMenuOf_InputEvents whichWidget
        yield "waitNoInputsOngoing"
        menu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu menu, whichItem)
        @moveToItemOfMenuAndClick_InputEvents menu, whichItem
        yield "waitNoInputsOngoing"
    """

    # A WINDOW'S OWN MENU ROW clicked -- clickMenuItemOfWidget's twin for a window, whose content answers
    # a press on the window with a menu of its own (an inspector's panes coalesce theirs). The press is
    # a right-click on the window's TITLE (FrameWdgt.label; a hold under a finger), which catches it over
    # its whole box, so it never meets the window itself nor its content; the title stands nested in the
    # window, so the hierarchy menu always opens, one row per widget under the pointer (the title's, the
    # window's), and the verb steps into the row standing for the window, found by the widget, into the
    # window's own menu, whose row `whichItem` it clicks ("Duplicate", "Pick up", …). Each row is brought
    # into view before its press, on the menu held from before it.
    macroSubroutines.add Macro.fromString """
      clickMenuItemOfWindow_InputEvents_Macro = (win, whichItem) ->
        @openMenuOf_InputEvents win.label
        yield "waitNoInputsOngoing"
        hierarchy = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@rowOfMenuStandingFor hierarchy, win)
        @moveToRowOfMenuStandingForAndClick_InputEvents hierarchy, win
        yield "waitNoInputsOngoing"
        menu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu menu, whichItem)
        @moveToItemOfMenuAndClick_InputEvents menu, whichItem
        yield "waitNoInputsOngoing"
    """

    # Right-click a widget at a fraction of it and land in its OWN context menu. Where the press meets
    # a widget nested in a container, or a part of the widget (a slider's knob), the right-click opens
    # the HIERARCHY menu instead — one row per widget under the pointer — and this steps into the
    # widget's own row of it, found by the widget (rowsOfMenuStandingFor: a widget's own menu has no
    # row standing for the widget itself, a hierarchy menu has one for each widget it lists). The
    # widget's own menu is then the most recently opened one.
    macroSubroutines.add Macro.fromString """
      openOwnMenuAtFractionOf_InputEvents_Macro = (theWidget, fraction = [0.5, 0.5]) ->
        @moveToAndClickAtFractionOf_InputEvents theWidget, fraction, "right button"
        yield "waitNoInputsOngoing"
        menu = @getMostRecentlyOpenedMenu()
        if (@rowsOfMenuStandingFor menu, theWidget).length > 0
          bringMenuRowIntoView_InputEvents_Macro (@rowOfMenuStandingFor menu, theWidget)
          @moveToRowOfMenuStandingForAndClick_InputEvents menu, theWidget
          yield "waitNoInputsOngoing"
    """

    # A WIDGET PICKED UP THROUGH ITS OWN MENU AND DROPPED AT A POINT, as a person lifts out a part that
    # no float-drag lifts on its own (a view or a whole inspector out of its row, a split button out of
    # its header, a paragraph out of a tight stack, a page out of its window): its own menu
    # (openOwnMenuAtFractionOf: a right-click at menuFraction of it, a hold under a finger, stepping into
    # its row of the hierarchy menu where the press meets a part of it), its "Pick up"
    # (Widget.pickUpMenuAction), brought into view first, which lifts the REAL widget onto the hand,
    # centred on the pointer; then the drop at dropPoint (dropCarriedWidgetAt: the walk, then the click --
    # under a finger the buttonless carry stream, then its tap), so it comes to rest centred on that
    # point. The drop is a placement, deliberately unchecked: what received it is the caller's to assert
    # (the bare desktop: `widget.parent is world`).
    macroSubroutines.add Macro.fromString """
      pickUpAndDropAt_InputEvents_Macro = (widget, dropPoint, menuFraction = [0.5, 0.5]) ->
        openOwnMenuAtFractionOf_InputEvents_Macro widget, menuFraction
        ownMenu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu ownMenu, "Pick up")
        @moveToItemOfMenuAndClick_InputEvents ownMenu, "Pick up"
        yield "waitNoInputsOngoing"
        @dropCarriedWidgetAt_InputEvents dropPoint
        yield "waitNoInputsOngoing"
    """

    # AN ITEM OF A DOCUMENT LIFTED BY ITS GRIP AND DROPPED AT A POINT, as a person moves an item of a document being
    # edited, a paragraph (a drag on which selects in it, DocumentViewportWdgt.takesNoDragThroughItemOnPlane) or any
    # other: the grip standing beside it (itemGripOf) dragged to dropPoint (dragItemGripTo: a press on the grip lifts
    # its item, ItemGripWdgt.findRootForGrab, and the lift ends any edit; a finger's drag is a plain one, the grip
    # owning the drags that start on it). NO ITEM GRIP where none stands (view mode, a hidden item, a template, a
    # widget no document places). The drop is a placement: what received the item, and where in its flow, is the
    # caller's to assert.
    macroSubroutines.add Macro.fromString """
      dragItemByItsGripTo_InputEvents_Macro = (item, dropPoint) ->
        grip = @itemGripOf item
        throw new Error "NO ITEM GRIP: none stands beside the item (view mode, a hidden item, a template, or a widget no document places)"  unless grip?
        @dragItemGripTo_InputEvents grip, dropPoint
        yield "waitNoInputsOngoing"
    """

    # Patch-programming "Connect to": wire a CONTROLLER widget (a ColorPaletteWdgt, GrayPaletteWdgt,
    # SliderWdgt, StringWdgt, … — any widget that produces a value) to drive a property of
    # another widget. Open the controller's own menu (openOwnMenuAtFractionOf: right-clicked at
    # controllerMenuFraction, stepping through the hierarchy menu where one opens) -> "Connect" ->
    # "Connect to" (Wiring.openTargetSelector): a "target" chooser of the widgets whose bounds INTERSECT the
    # controller (so the controller must OVERLAP the intended target), one row per widget; pick the
    # row standing for targetWidget, BY THE WIDGET (rowOfMenuStandingFor — the rows read human names
    # told apart from each other, "Rectangle", "Rectangle 2", "Desktop" for the world). That opens a
    # "target property" chooser of the target's pins; pick the property by its PIN LABEL as the pin
    # states it ("color", "alpha 0-100"): its row shows that label capitalised ("Color"), and this verb
    # finds the row the same way the chooser builds it (CommandPanelWdgt.rowLabelOfValue), so either
    # spelling names the same row. Afterwards, acting on the controller (clicking a palette, dragging a
    # slider) calls target[setter](value). Each menu is captured fresh from getMostRecentlyOpenedMenu()
    # right after it opens (every mouseUp clears world.freshlyCreatedPopUps), and each row brought into
    # view before its press — "Connect" lies past the fold of a slider's and a text's over-tall menu.
    macroSubroutines.add Macro.fromString """
      setControllerTargetToWidgetProperty_InputEvents_Macro = (controllerWidget, targetWidget, propertyLabel, controllerMenuFraction = [0.5, 0.5]) ->
        openOwnMenuAtFractionOf_InputEvents_Macro controllerWidget, controllerMenuFraction
        ownMenu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu ownMenu, "Connect")
        @moveToItemOfMenuAndClick_InputEvents ownMenu, "Connect"
        yield "waitNoInputsOngoing"
        gestures = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu gestures, "Connect to")
        @moveToItemOfMenuAndClick_InputEvents gestures, "Connect to"
        yield "waitNoInputsOngoing"
        targets = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@rowOfMenuStandingFor targets, targetWidget)
        @moveToRowOfMenuStandingForAndClick_InputEvents targets, targetWidget
        yield "waitNoInputsOngoing"
        properties = @getMostRecentlyOpenedMenu()
        propertyRow = CommandPanelWdgt.rowLabelOfValue propertyLabel
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu properties, propertyRow)
        @moveToItemOfMenuAndClick_InputEvents properties, propertyRow
        yield "waitNoInputsOngoing"
    """

    # The TWO-WAY gesture (connector plan §P2): bind this controller's value to another widget's, so
    # each drives the other. Shorter than the connect gesture above because a bind has NO property
    # step — both pins are forced to be the two widgets' principal ones — and the "bind with" chooser
    # lists only widgets that can actually be bound; its row is picked by targetWidget, as above. The
    # controller whose menu is opened is the one whose value wins at bind time.
    macroSubroutines.add Macro.fromString """
      bindControllerTo_InputEvents_Macro = (controllerWidget, targetWidget, controllerMenuFraction = [0.5, 0.5]) ->
        openOwnMenuAtFractionOf_InputEvents_Macro controllerWidget, controllerMenuFraction
        ownMenu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu ownMenu, "Connect")
        @moveToItemOfMenuAndClick_InputEvents ownMenu, "Connect"
        yield "waitNoInputsOngoing"
        gestures = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu gestures, "Bind ⇄")
        @moveToItemOfMenuAndClick_InputEvents gestures, "Bind ⇄"
        yield "waitNoInputsOngoing"
        targets = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@rowOfMenuStandingFor targets, targetWidget)
        @moveToRowOfMenuStandingForAndClick_InputEvents targets, targetWidget
        yield "waitNoInputsOngoing"
    """

    # The INVERSE gesture (connector plan §P4): cut one of a controller's connections and leave the rest
    # standing. A controller's own menu carries one row PER LIVE WIRE, reading what it drives —
    # WireSpec.descriptionsOf: the target's row name, " · ", the PIN's label (never the setter name),
    # then its direction arrow, "Panel · color ➜" — and STANDING FOR the wire's target, so this picks
    # the row by targetWidget. The row opens that wire's own little menu ("Fires per event",
    # "Disconnect"; the row wears a submenu chevron as well, drawn beside the label); this clicks
    # "Disconnect".
    # ⚠ Blind to the DIRECTION: a two-way wire's row ends " ⇄" rather than " ➜" (§P2), and cutting one
    # ends the relationship in both directions.
    # ⚠ A controller wired into targetWidget TWICE (two pins) has two rows standing for it, and the row
    # finder throws: drive such a menu with the rows' exact labels instead.
    macroSubroutines.add Macro.fromString """
      disconnectControllerWire_InputEvents_Macro = (controllerWidget, targetWidget, controllerMenuFraction = [0.5, 0.5]) ->
        openOwnMenuAtFractionOf_InputEvents_Macro controllerWidget, controllerMenuFraction
        ownMenu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@rowOfMenuStandingFor ownMenu, targetWidget)
        @moveToRowOfMenuStandingForAndClick_InputEvents ownMenu, targetWidget
        yield "waitNoInputsOngoing"
        wireMenu = @getMostRecentlyOpenedMenu()
        bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu wireMenu, "Disconnect")
        @moveToItemOfMenuAndClick_InputEvents wireMenu, "Disconnect"
        yield "waitNoInputsOngoing"
    """

    # Window-in-window fixture, SHARED by the window-content tests so the setup lives in ONE place (a fix is made
    # once; both tests build the identical composite). buildExternalAndFreeInternalWindow_Macro constructs an empty
    # EXTERNAL window (left) and a free INTERNAL window (right) at a canonical geometry and RETURNS both, so a caller
    # can screenshot the separate state first (a macro subroutine can return a value — `x = aMacro()` is rewritten to
    # `x = yield from aMacro.call this`, and yield-from propagates the generator's return value).
    # dropInternalWindowIntoExternalWindow_InputEvents_Macro then carries the internal window on the hand (pickUp +
    # a no-button move onto the external window's content, contentPointOf + a click to drop) so it becomes the external window's
    # fitted CONTENT, and RETURNS the (now composite) external window for the caller to screenshot/resize.
    # NB: these shared verbs deliberately take NO screenshots — only a test's own mainMacroSource/extraSubroutineSources
    # are scanned for reference-image names, so the per-test assertions stay in each test's main macro.
    macroSubroutines.add Macro.fromString """
      buildExternalAndFreeInternalWindow_Macro = ->
        extWin = new FrameWdgt()
        extWin.setBounds (new Point 75, 90), new Point 290, 240
        world.add extWin
        intWin = new FrameWdgt()
        intWin.setBounds (new Point 600, 200), new Point 250, 160
        world.add intWin
        yield "waitNoInputsOngoing"
        return [extWin, intWin]
    """

    macroSubroutines.add Macro.fromString """
      dropInternalWindowIntoExternalWindow_InputEvents_Macro = (extWin, intWin) ->
        intWin.pickUp()
        @syntheticEventsMouseMove_InputEvents (@contentPointOf extWin), "no button", 700
        yield "waitNoInputsOngoing"
        # Phase 3 (drag-embed dwell-to-arm, spec section 6): a WINDOW payload embeds only after the dwell.
        # The window is now held STILL over the external window's content, so a NON-SCALED linger past
        # dwellToArmMs of elapsed EVENT-time ARMS it (a numeric "yield N" advances event time by exactly N
        # and waits at least N of real time, while queueInputEvent scales a gesture's times by spanFactor, so
        # a scaled linger would arm at one speed but not another), and the release then nests it — the
        # pre-Phase-3 outcome. The affordances are torn down on release, so the
        # composite the callers screenshot AFTER the drop is byte-identical to before.
        yield 600
        @dropCarriedWidgetHere_InputEvents()
        yield "waitNoInputsOngoing"
        return extWin
    """

    # Phase 3 (drag-embed dwell-to-arm): float-drag a WINDOW by grabPoint (typically its title bar) and
    # DWELL-ARM-embed it at destPoint. After the rule flip a window payload nests ONLY after the dwell (spec
    # section 6/7: the internal/external gate is gone — the dwell alone decides), so this presses at grabPoint,
    # drags to destPoint (the window grabs past grabDragThreshold and rides the hand), LINGERS past dwellToArmMs
    # with a NON-SCALED numeric "yield" — exactly that much event time, and at least that much real time
    # (queueInputEvent scales a gesture's times by spanFactor, so a scaled linger would arm at one speed
    # only) — then releases: the release is an evaluation point (ActivePointer
    # Wdgt.drop re-runs the state machine), so it ARMS and the window embeds at destPoint. The grab point + dest are
    # the SAME as a plain syntheticEventsMouseMovePressDragRelease, so the nested result is byte-identical; only the
    # (torn-down-on-release) linger differs. Use THIS wherever a window must NEST — the plain press-drag-release
    # drops with no linger, which after the flip lands a window on the WORLD. Takes NO screenshots. In script mode
    # (under a mouse) the lift, the carry and the drop by script, the drop standing the linger later in event time,
    # where the press lifts what it meets; elsewhere the gesture, kept for its reason (dwellEmbed_InputEvents).
    macroSubroutines.add Macro.fromString """
      dwellDragWindowByGrabToEmbed_InputEvents_Macro = (grabPoint, destPoint) ->
        gesture = ->
          @moveToAndMouseDown_InputEvents grabPoint, "left button", 200
          yield "waitNoInputsOngoing"
          @syntheticEventsMouseMove_InputEvents destPoint, "left button", 400
          yield "waitNoInputsOngoing"
          yield 600
          @syntheticEventsMouseUp_InputEvents "left button"
          yield "waitNoInputsOngoing"
        played = @dwellEmbed_InputEvents grabPoint, destPoint, 600, (=> gesture.call this)
        if played is true
          yield "waitNoInputsOngoing"
        else
          yield from played
    """

    # DWELL-EMBED A FRAME TAKEN BY ITS TITLE STRIP: dwellDragWindowByGrabToEmbed_InputEvents_Macro's
    # press, carry, non-scaled linger and release, pressed where a press takes hold of the strip
    # (titleGrabPoint) and verified to land on the strip piece it aimed at. Where the frame comes to rest
    # is said one of two ways, by what its new host does with what it receives:
    #   - a host that LAYS OUT what it holds (a stack, a document, a dock band) picks the slot by the
    #     RELEASE point, so pass `dropPoint` alone: the frame is released there, wherever the strip is
    #     pressed;
    #   - a FREE host (a plain panel) keeps the bounds the frame is carried at, so also pass `topLeft`,
    #     the screen point the frame's top-left (screenTopLeftOf) must land on. The press is then chosen
    #     to keep the release on `dropPoint` — the strip point that far behind it, whenever a press there
    #     takes hold of the strip — and where it does not, the release moves with the press, so the
    #     top-left lands on `topLeft` either way.
    # Takes NO screenshots.
    macroSubroutines.add Macro.fromString """
      dwellDragWindowByTitleToEmbed_InputEvents_Macro = (frame, dropPoint, topLeft) ->
        if topLeft?
          carry = topLeft.subtract @screenTopLeftOf frame
          seenGrab = dropPoint.subtract carry
          grab = @titleGrabPoint frame, seenGrab
          release = if grab.point is seenGrab then dropPoint else grab.point.add carry
        else
          grab = @titleGrabPoint frame
          release = dropPoint
        @pressMustLandOn grab.piece
        dwellDragWindowByGrabToEmbed_InputEvents_Macro grab.point, release
    """

    # Overflowing-viewport fixture, SHARED by the viewport drag-behaviour tests (default → the panel MOVES;
    # locked-to-desktop → the contents SCROLL; in a window → the WINDOW moves) so the setup lives in ONE place. Builds a
    # ViewportWdgt with a tall wrapping TextWdgt so it OVERFLOWS (a vertical scrollbar shows), adds it to the world at
    # topLeftPoint, asserts the overflow, and RETURNS the panel. Takes NO screenshots (only a test's own sources are
    # scanned for reference names).
    macroSubroutines.add Macro.fromString """
      buildOverflowingViewportWithText_Macro = (topLeftPoint) ->
        # The fixture's INPUTS: the panel's extent, the width the text wraps at, and how far in from the panel's
        # top-left corner the text sits. They are AUTHORED, not derived — no product dimension decides them, and
        # every test that builds this fixture has its references captured at exactly this geometry. What they must
        # PRODUCE is checked once the fixture is built: text that overflows the panel vertically.
        panelExtent = new Point 270, 200
        textWrapWidth = 185
        textInset = 12
        # Build entirely through the widgets' PUBLIC methods (macros must not use the private / low-level _-prefixed ones):
        # attach first, so the public setExtent/setWidth/moveTo SELF-SETTLE and apply in place.
        panel = new ViewportWdgt
        world.add panel
        panel.setBounds topLeftPoint, panelExtent
        text = new TextWdgt "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer rhoncus pharetra nulla, vel maximus lectus posuere a. Phasellus finibus blandit ex vitae varius. Vestibulum blandit velit elementum, ornare ipsum sollicitudin, blandit nunc. Mauris a sapien nibh. Nulla nec bibendum quam, eu condimentum nisl. Cras consequat efficitur nisi sed ornare. Pellentesque vitae urna vitae libero malesuada pharetra. Pellentesque commodo, nulla mattis vulputate porttitor, elit augue vestibulum est, nec congue ex dui a velit. Nullam lectus leo, lobortis eget erat ac, lobortis dignissim magna. Morbi ac odio in purus blandit dignissim. Maecenas at sagittis odio."
        # a bare TextWdgt SELF-SIZES as contained text: put it in
        # FIT_BOX_TO_TEXT and it wraps to its own width and grows its HEIGHT to the
        # wrapped content (FLOAT/SCALEDOWN = render at the set font size, never
        # crop). Wrap it at textWrapWidth so the tall result OVERFLOWS the panel → a
        # vertical scrollbar shows. setWidth on the attached FIT_BOX_TO_TEXT text wraps it AND fits the height.
        text.fittingSpec = FittingSpecText.FIT_BOX_TO_TEXT
        text.fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.FLOAT
        text.fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.SCALEDOWN
        text.softWrap = true
        panel.add text
        text.setWidth textWrapWidth
        text.moveTo new Point (topLeftPoint.x + textInset), (topLeftPoint.y + textInset)
        yield "waitNoInputsOngoing"
        # THE FIXTURE'S GUARANTEE: the text, set textInset below the panel's top, reaches past the panel's bottom,
        # so the panel has content to scroll. A font, wrap or padding change that ends the overflow fails here,
        # by name, instead of leaving every test built on this fixture driving a pane with nothing to scroll.
        @assertValuesEqual "buildOverflowingViewportWithText: the text overflows its panel vertically", true, (textInset + text.height() > panel.height())
        return panel
    """

    # OPEN AN APP AS A PERSON DOES, by one press on its desktop tile. The harness desktop has no app tiles
    # (index.html's desktop has them): the tile goes there by the very call index.html's desktop makes
    # (AppLauncherWdgt.addToDesktop), is pressed once (its press verified on it), and is taken away again, so
    # the world is left as a script's open leaves it (world.parts.launchApp, the scripting-API call the tile's
    # press makes).
    macroSubroutines.add Macro.fromString """
      openApp_InputEvents_Macro = (appClassName) ->
        launcher = AppLauncherWdgt.addToDesktop appClassName
        @clickOnControl_InputEvents launcher
        yield "waitNoInputsOngoing"
        launcher.fullDestroy()
        yield "waitNoInputsOngoing"
        return
    """

    macroSubroutines.add Macro.fromString """
      takeScreenshot_InputEvents_Macro = (screenShotImageName) ->
        yield "waitNoInputsOngoing"
        yield "waitForScreenshotReady"
        # capture at the END of this cycle (right after _repaintDamagedRects) — the natural end of
        # a painted frame. The hash wait below cannot pass before the capture ran: the pump
        # re-checks it only next cycle, and the pending count increments synchronously
        # inside the delivered compareScreenshots.
        @captureAtEndOfCycle -> world.automator.player.compareScreenshots screenShotImageName
        yield "waitForScreenshotHash"
    """

    macroSubroutines

