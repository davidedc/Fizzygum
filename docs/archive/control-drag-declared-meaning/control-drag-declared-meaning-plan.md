# A control's drag is the hand's fifth declared meaning

> **ARCHIVED 2026-12-25 — COMPLETE, closed on one green gauntlet, 34 legs of 34.** U0 to U3 in one unattended
> session on Opus: this plan committed (Fizzygum `f735b730`), U1 (`ddf6335d`, Fizzygum-tests `2b88e31081`), U2
> (`cf213acf`), then this close. The living rules are `docs/architecture/input-and-gestures.md` ("A control's drag"),
> `transforms.md` §7 and the gate index, `lint-and-static-checks.md` (rows 27 and 28, [O]). What the plan did not
> foresee is under "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(91s) dpr1:PASS(470s) script:PASS(371s) apihold:PASS(423s) dpr2:PASS(465s) webkit:PASS(504s) apps:PASS(160s) parts:PASS(149s) menusweep:PASS(27s) pinsweep:PASS(9s) graph:PASS(16s) selftests:PASS(1547s) paint:PASS(478s) tiernaming:PASS(491s) settle:PASS(855s) capstone:PASS(499s) refs:PASS(221s) revisits:PASS(497s) census:PASS(13s) serialization:PASS(202s) storage:PASS(494s) islandtruth:PASS(470s) vmtruth:PASS(490s) finger:PASS(681s) dpr2-script:PASS(333s) webkit-script:PASS(499s) paint-script:PASS(349s) tiernaming-script:PASS(322s) settle-script:PASS(805s) capstone-script:PASS(357s) revisits-script:PASS(320s) storage-script:PASS(338s) islandtruth-script:PASS(331s) vmtruth-script:PASS(338s) total=3325s (2026-12-25 11:20:17)`

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-24 and 25 on Fizzygum `478650b1` and Fizzygum-tests `3de8fbfde3` (three clean
repositories, the build fresh, 670 SystemTests, the last gauntlet green at 34 of 34 legs). No
source, test or gate of the working trees was changed to write it. What it claims was measured
twice: first on a prototype that patches the running page (`prototype/`), then on the plan's own
edits, applied to a scratch copy of both repositories and taken through the build, every static
gate, the suite four ways, a green presuite and a gauntlet whose 34 legs each passed: 33 in the
run and one, `apihold`, only alone, so that run's verdict line reads FAILED. The cause is a
collision between two legs' audit directories, the harness's and not these edits' (§5,
Appendix A.4). Those edits are beside this file as patches
(`patches/`), with the one new test (`new-test/`).

**NO DECISION IS OPEN.** §6 is an empty table on purpose: every choice this plan makes is settled
by a measurement, by the code as read, or by a standing ruling of the owner's, and §6 names
which. The owner asked for an arc that runs unattended.

**MANDATE.** Remove the second mechanism, do not soften it. Today the hand decides four of the
things a drag can mean (a lift, a scroll, a selection, a tool's stroke) and hands the fifth, a
control's own drag, over raw: the pointer as a SCREEN point, which each of seven handlers maps
into a plane in its own words, with where the drag began kept by the hand for some controls and
by the control for others. After this arc the hand measures a control's drag as it decides the
other four: it maps the pointer into the plane the control names, keeps the drag's anchor, and
hands every step the same three things. No handler maps a pointer. No control keeps an anchor. No
handler anywhere is handed a raw screen point, so the gate rule that existed only to police that
(plane-discipline C2) goes, and a widget that stands in for another's drag (the inspector's split
button) is three one-line relays where it was a copy of the other's body. One defect the split
hid is fixed by construction and pinned by a test: a press on a scroll bar's track, in a holder
that is turned or scrolled, lands the bar's button away from the pointer (§0.3).

What is NOT built, each with its reason in §10: the press a control keeps, the capability a
control declares for a finger, and the three scripted drags of the macro toolkit stay as they
are.

Every claim below is marked **MEASURED** (a run named in Appendix A), **READ** (in the source, by
the method named) or **UNVERIFIED** (neither: the unit that depends on it proves it first).

---

## 0. Orientation

### 0.1 The project, in ten lines

Fizzygum is a CoffeeScript GUI framework: a desktop of windows and widgets drawn on one
`<canvas>`. The workspace `/Users/davidedellacasa/code/Fizzygum-all/` holds three sibling git
repositories: `Fizzygum/` (the source, the build, these docs), `Fizzygum-tests/` (the SystemTests
and their harness) and `Fizzygum-builds/` (generated, never edited). Every class is a global, one
per file, compiled in the browser; there is no module system. All work goes through the wrapper
`/Users/davidedellacasa/code/Fizzygum-all/fg` (always by that absolute path): `fg status` to
orient, `fg presuite` (~5 min) to close a commit, `fg gauntlet` (~55 min) to close the arc. Read
`Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` before anything
else: their rules bind this plan.

### 0.2 The arcs this follows

- **The survey.** `docs/plans/unification-survey-plan.md` §9 proposed this arc on 2026-12-22 and
  listed what it REPORTED could go. This plan is §9 investigated: part of that list goes, part is
  measured to be something else and stays (§10).
- **Drag meanings** (`docs/archive/drag-meanings-plan.md`, closed 2026-12-16) made the hand the
  one place that decides what a drag means; its living truth is
  `docs/architecture/input-and-gestures.md`, "What a drag means". That section's table has a row
  "a control (a slider, a button, a scroll bar, a divider) | its own gesture": the one row the
  hand hands over whole. This arc is that row.
- **The inspector overhaul** (`docs/plans/inspector-overhaul-plan.md`, its §5.10 and its risk
  R12) built the divider
  of an inspector browser and the split button joined to it. It wanted the button to hand its
  drag to the divider and found two gates in the way, so it wrote the divider's drag as a seam of
  three queries (`dragPlane`, `dragAnchorAt`, `sizeDraggedTo`) and the handler body twice. That
  seam is the shape this plan gives the hand; the two gates are §1.5.
- **Affine transforms** (`docs/plans/affine-transforms-plan.md`, its 4A-2) is where the mapping
  came from: a handle inside a turned island resized along the wrong axes, and the fix was written
  into `HandleWdgt.nonFloatDragging`. The same fix was then written into the slider's button, the
  palette and the stack's divider, one owner report or audit at a time (§2).

### 0.3 What a person sees today, and after (MEASURED, `prototype/results/teleport-*.txt`)

For a person nothing changes but one defect, which goes. A press on a scroll bar's TRACK (beside
its button) jumps the button under the pointer and drags it from there. Measured on three copies
of one overflowing document, each pressed on its vertical bar's track at the same place:

| the document stands | today: the button's centre lands | today: the document is paged to | after U1 |
|---|---|---|---|
| upright on the desktop | under the pointer | 880 | under the pointer, 880 |
| turned 30° (on an island) | **75 px** from the pointer along the bar | **395** | under the pointer, 880 |
| inside a document scrolled by 180 | **65 px** from the pointer, held at the track's end | **1132** | under the pointer, 699 |

No SystemTest presses a track off the desktop's plane (MEASURED: four tests reach this path, §1.6,
and none changes by a pixel when the second mapping goes, §5: each presses where mapping again
changes nothing), which is why the suite is green on it. §1.1 has the cause: the
point is mapped twice.

Everything else a person does with a control (drag a slider, a resize handle, a window's grip, a
divider, a colour palette, an inspector's split) lands on the same pixels before and after:
MEASURED, the whole suite passes on the plan's edits with no reference changed (§5).

### 0.4 Ten reframes (each is where a first reading goes wrong)

1. **"A control" is not a class and not a flag.** It is any widget that DEFINES
   `nonFloatDragging` (READ: `Widget.findFirstLooseWidget` tests `@nonFloatDragging?`; the hand
   tests `@nonFloatDraggedWdgt?.nonFloatDragging?` in two places). Method existence is the
   declaration. Add no flag, no base class, no registry.
2. **Today the step is handed the RAW SCREEN pointer, and it is the only handler that is.** Every
   other handler the hand dispatches (`pressBegan`, `pressMoved`, `hoverMoved`, `activated`…) gets
   the pointer already mapped into the receiver's plane. The step's anchor, though, IS in the
   control's plane. So each handler subtracts a plane point from a screen point unless it maps
   first, and each of the seven maps, in its own words (§1.2).
3. **The track press maps twice.** `SliderWdgt.pressBegan` hands the hand its own `pos`, which is
   already in the slider's plane; the hand passes it to the button's handler as if it were a
   screen point; the handler maps it again. On the desktop a second mapping changes nothing,
   which is the whole reason nobody saw it (§0.3).
4. **`travel` becomes a vector in the drag's plane, where it was a screen vector.** Only the
   palette reads its VALUE, and for a mapping that is affine (every plane mapping here is) the
   point it computes is the same (§3.4). Two controls read only whether it is defined. Nothing
   else reads it.
5. **A control's drag plane is not always its own.** An inspector browser's divider stands on a
   plane that slides under its own drag, so it names the plane its holder's scroll leaves still
   (`InspectorDividerWdgt.dragPlane`). Its anchor is not a point either: it is ONE NUMBER along its
   axis (`dragAnchorAt`). So the hand keeps "whatever the control says its drag is measured from"
   and never looks inside it.
6. **The split button becomes a relay, and that is exactly what two gates refused before.** One
   refusal goes with the raw point (a relay no longer reads a raw `pos`). The other still holds
   and is still met: the deferred write stays inside a method named `nonFloatDragging`, the
   divider's (§1.5).
7. **A drag's first step has no travel; a track press's first step has.** The hand sets the
   "previous point" to the button's centre before the jump, so the jump's own step carries a
   travel. Both are kept exactly (§3.6).
8. **The names stay; the parameter ORDER changes.** `nonFloatDragging` and `endOfNonFloatDrag`
   keep their names (the docs, two gates and many comments name them, and a rename would be
   taste). The handler goes from `(anchor, screenPos, delta)` to `(point, anchor, travel)`: the
   position first, as in every other handler. The one dispatcher and all seven definers change
   in ONE commit, or the build is broken in between.
9. **The rotate handle reads the raw hand on purpose, in a helper.** Its angle is the pointer's
   about its target's anchor ON THE SCREEN (`HandleWdgt._pointerAngleToTargetAnchorDegrees`). It
   reads neither `point` nor `anchor`. Leave it alone.
10. **Four overrides of `grabsToParentWhenDragged` on controls are never asked** (§1.4). They read
    as policy ("a handle does not grab to its parent") and are dead code. U2 deletes them; nothing
    else about how a control is grabbed changes.

### 0.5 Vocabulary (used the same way throughout)

- **A drag in place** (the source's "non-float drag"): a drag that leaves the widget where it
  stands and tells it each move, as against a LIFT, which carries the widget on the hand.
- **A control**: a widget that takes a drag in place, by defining `nonFloatDragging`.
- **A step**: one call of a control's `nonFloatDragging`, one per pointer move while the button
  is down.
- **The point**: the pointer at a step, in the drag's plane.
- **The drag's plane**: the plane the control names (`dragPlane()`), its own where it names none.
- **The anchor**: what the drag is measured from, taken once as the drag begins: what the control
  answers (`dragAnchorAt(point)`), or, where it answers nothing, where in the control the pointer
  took hold (the point less the control's position).
- **The travel**: the point less the point of the step before; undefined at a drag's first step.
- **A drag begun away from the pointer** (the source's "far away to here", this plan's "track
  press"): the hand starts dragging a widget the pointer is not on, as if it had taken hold of it
  by its centre.
- **A remote**: a widget whose drag is another widget's drag (the split button for its divider).

---

## 0.5 Cold-execution protocol

1. Read the three CLAUDE.md files, then this plan whole, then
   `docs/architecture/input-and-gestures.md` ("The widget-facing dispatch surface, named by TIER"
   and "What a drag means"), `docs/architecture/transforms.md` §7 ("Input under transform") and
   `docs/architecture/lint-and-static-checks.md` §3b (how a gate finding is answered by its
   class).
2. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. Expect Fizzygum at `478650b1` and
   Fizzygum-tests at `3de8fbfde3`, or later, and clean but for this plan's own files in Fizzygum
   (its directory, `docs/BACKLOG.md`, `docs/plans/unification-survey-plan.md`), which the start
   prompt has you commit first. If either repository moved, the patches may not apply: §7 says
   what to do then. **Names are the authority, line numbers drift.**
3. §6 is empty: nothing waits for the owner. A question this plan does not answer is the owner's
   all the same: stop and report, do not pick.
4. Execute the units of §7 in order: U0 (no commit), U1, U2, U3. One unit is one commit in each
   repository it touches. U1 and U2 each close on a green `fg presuite`, run in the background
   with its log, never piped; U3, which changes docs only, closes on the arc's one green
   `fg gauntlet` and a green `fg doc-narration`. **This plan's start prompt grants each commit on
   that green gate without asking; it grants no push** (Appendix D). `git commit -F <file>`;
   never `git stash`.
5. LOOK at every new or changed picture, a passing test's too. U1 adds one test with four
   pictures; no other picture is expected to move (§5). One that does is a finding: stop and
   report it, capture nothing.
6. Stop and report, without a third attempt, when two fix shapes for the same fault have failed:
   the model is wrong, not the fix.

---

## 1. The mechanism today (exact state; grep each name fresh)

Line numbers are those of Fizzygum `478650b1`.

### 1.1 The hand: `src/ActivePointerWdgt.coffee`

**Two fields** (lines 144 and 147): `nonFloatDragPositionWithinWdgtAtStart`, the anchor, and
`previousNonFloatDraggingPos`, the pointer at the step before. Beside them (143)
`nonFloatDraggedWdgt`, the widget being dragged in place, which this plan leaves alone.

**Booking and stepping**, both in `determineGrabs: (pos, topWdgt, mouseOverNew)` (line 2257),
which `processPointerMove` calls at every pointer move with `pos` the raw screen pointer. READ,
its non-float arm (the `else` of `if @wdgtToGrab.isTemplate or @wdgtToGrab.detachesWhenDragged()`):

```coffee
          previouslyDragged = @nonFloatDraggedWdgt
          @nonFloatDraggedWdgt = @wdgtToGrab
          @_tellPointerStateChanged [previouslyDragged, @nonFloatDraggedWdgt]
          # … a comment on affine transforms 4A-2 …
          @nonFloatDragPositionWithinWdgtAtStart =
            # if we ever will need to compensate for the grab/drag
            # threshold here, just add .subtract displacementDueToGrabDragThreshold
            (@nonFloatDraggedWdgt.screenPointToMyPlane(pos).subtract @nonFloatDraggedWdgt.position())
```

and, at the method's end, the step:

```coffee
    if @isThisPointerNonFloatDraggingSomething()
      # … a comment about bringToForeground, kept …
      if @mouseButton
        if @previousNonFloatDraggingPos?
          deltaDragFromPreviousCall = pos.subtract @previousNonFloatDraggingPos
        else
          deltaDragFromPreviousCall = undefined
        @previousNonFloatDraggingPos = pos
        @nonFloatDraggedWdgt.nonFloatDragging?(@nonFloatDragPositionWithinWdgtAtStart, pos, deltaDragFromPreviousCall)
```

So the anchor is taken in the control's own plane (mapped), and the step is handed `pos` RAW and
a delta of two raw points. The booking and the first step happen in the same call, at the same
`pos`: the stroke's first pointer move, however short (this arm ignores the drag threshold the
two lifting arms wait for).

**The ends.** `previousNonFloatDraggingPos` is set back to `undefined` in three places: the two
release branches of `processPointerUp` (lines 1833 and 1844) and `processPointerCancel` (2007).
The anchor is never cleared (it is overwritten at the next booking); it holds a `Point` or a
number, never a widget.

**The drag begun away from the pointer** (line 2351), whose one caller is
`SliderWdgt.pressBegan` (`src/basic-widgets/SliderWdgt.coffee:486`, when
`@parent?.sliderTrackPressJumpsButton?()`: `world.hand.nonFloatDragWdgtFarAwayToHere @button, pos`):

```coffee
  nonFloatDragWdgtFarAwayToHere: (wdgtFarAway, pos) ->
    mouseOverNew = new Set wdgtFarAway.allParentsBottomToTop()
    @previousNonFloatDraggingPos = wdgtFarAway.center()
    @nonFloatDragPositionWithinWdgtAtStart = (new Point wdgtFarAway.width()/2, wdgtFarAway.height()/2).round()
    previouslyDragged = @nonFloatDraggedWdgt
    @nonFloatDraggedWdgt = wdgtFarAway
    @_tellPointerStateChanged [previouslyDragged, wdgtFarAway]
    # …
    @determineGrabs pos, wdgtFarAway, mouseOverNew
    # … a long comment on resolving the hover now …
    @_dispatchEventsFollowingMouseMove wdgtFarAway, mouseOverNew
```

READ: inside that `determineGrabs` call the first block does not run
(`!@isThisPointerDraggingSomething()` is false: a widget is being dragged in place since two
lines above), so the call is the step and nothing else. And `pos` here is the slider's
`pressBegan` parameter, already in the slider's plane (which is its button's). The step hands it
to `SliderButtonWdgt.nonFloatDragging`, which maps it AGAIN
(`(@screenPointToMyPlane pos).subtract …`). That is §0.3's defect. `previousNonFloatDraggingPos`
is set to `wdgtFarAway.center()`, a point of the button's plane, and differenced with that `pos`:
the two happen to be in one plane, by accident of the same mistake.

**Two other readers of the capability**, untouched by this plan: `_advancePressAndHoldRecognition`
(line 1229, a booked control silences a finger's hold only once the press has left the point it
began at) and
`_strokeScrolls` (1371, no pane scrolls while a control is dragged). Both read only
`@nonFloatDraggedWdgt?.nonFloatDragging?`.

### 1.2 The seven handlers

READ, each `nonFloatDragging: (…)` today. Below, `anchor`, `pos` and `delta` stand for today's
three parameters, in that order: `nonFloatDragPositionWithinWdgtAtStart`, `pos`,
`deltaDragFromPreviousCall`.

| class (file, line) | what it does with the three | its mapping |
|---|---|---|
| `HandleWdgt` (`src/HandleWdgt.coffee:243`) | after noting that its target's drag begins (`noteDragOfMyTargetBegins`, untouched by this plan): `newPos = (@screenPointToMyPlane pos).subtract anchor`, then a `switch @type` that moves or sizes its target | its own plane |
| `FrameGripWdgt` (`src/FrameGripWdgt.coffee:89`), a `HandleWdgt` | a tap threshold first: `travelled = (@screenPointToMyPlane pos).distanceTo @_tapPressOrigin`; then `super` | its own plane; `_tapPressOrigin` is its `pressBegan`'s `pos`, in its plane already |
| `SliderButtonWdgt` (`src/basic-widgets/SliderButtonWdgt.coffee:162`) | `@dragTargetPosition = (@screenPointToMyPlane pos).subtract anchor` | its own plane |
| `PaletteWdgt` (`src/PaletteWdgt.coffee:103`) | `@_rememberColorPickedAt @screenPointToMyPlane (pos.add (delta or new Point 0, 0))`: the colour one step AHEAD of the pointer; the anchor is not read | its own plane, of a screen point moved by a screen delta |
| `StackElementsSizeAdjustingWdgt` (`src/StackElementsSizeAdjustingWdgt.coffee:89`) | `if !delta? then return`; `targetLeft = mainOf(@screenPointToMyPlane pos) - mainOf(anchor)` | its own plane |
| `InspectorDividerWdgt` (`src/meta-tools/InspectorDividerWdgt.coffee:156`), a kind of the one above | `plane = @dragPlane()`; `point = plane.screenPointToMyPlane pos`; first move (no delta) or no anchor yet: `@_dragAnchor = @dragAnchorAt point`, return; else `sized = @sizeDraggedTo @_dragAnchor, point`; `sized?.cell._setStatedSizeDeferredSettle sized.size`. The hand's anchor is ignored (`ignored_grabPointInMe`) | the plane its holder's scroll leaves still |
| `SplitGripWdgt` (`src/meta-tools/SplitGripWdgt.coffee:166`) | the same body, asking `divider = @_mySplitter()` for the plane, the anchor and the solve, and making the same write itself | the divider's drag plane |

The last two each declare `_dragAnchor: undefined` with `@serializationTransients: ["_dragAnchor"]`
and `@copyTransients: ["_dragAnchor"]` (lines 49 to 51 and 41 to 43), and each overrides
`endOfNonFloatDrag` to clear it and call `super` (169 and 186).

`endOfNonFloatDrag` has five definers: `HandleWdgt` (293), `SliderButtonWdgt` (215),
`LayoutChromeWdgt` (192, restores the cursor) and those two overrides. The first three are
untouched.

### 1.3 The seam that already exists

READ, `InspectorDividerWdgt`: `dragPlane: -> @parent?.planeItsScrollLeavesStill?()` (line 98);
`dragAnchorAt: (point)` (116) answers one number, the pointer's place along the divider's axis
less the size the cell it sizes lies at, or `undefined` while it sizes no cell;
`sizeDraggedTo: (anchor, point)` (134) answers `{cell, size}` or `undefined`;
`sizeADragStates: (from, to)` (145) composes the three for two SCREEN points, for a script
(`MacroToolkit._splitByScript`) and for the split button's relay of the same name. Its class
comment says why the handler is written twice: "as the house's two rules on a drag handler
require (check-plane-discipline C2, check-layering [O]): one solve, two handlers, never one
handler relayed to the other".

### 1.4 The grab funnel: why four overrides are dead

READ, `Widget.findFirstLooseWidget` (`src/basic-widgets/Widget.coffee:4965`), the only caller of
`grabsToParentWhenDragged` (its two call sites are the only two in `src` and the harness):

```coffee
    if @rejectDrags()
      return undefined

    if @nonFloatDragging?
      return @
    …
    if !@grabsToParentWhenDragged()
      return @

    scanningWidgets = @
    while scanningWidgets.parent?
      …
      if scanningWidgets.nonFloatDragging?
        return scanningWidgets

      if !scanningWidgets.grabsToParentWhenDragged()
        return scanningWidgets
```

At both sites a widget that defines `nonFloatDragging` is returned BEFORE it is asked
`grabsToParentWhenDragged`. Four classes that define `nonFloatDragging` also override
`grabsToParentWhenDragged`: `HandleWdgt` (line 131), `StackElementsSizeAdjustingWdgt` (63),
`SliderButtonWdgt` (157, with an `instanceof SliderWdgt`) and `SplitGripWdgt` (86). MEASURED: over
the whole suite at dpr 2 under a mouse and again under a finger, with each of the four wrapped to
print when asked, none was asked once (Appendix A, run 3). `PanelWdgt` and `CreatorWdgt` override
it too, are no controls, and are asked: untouched.

### 1.5 The gates this plan meets

All in `Fizzygum/buildSystem/`. Read `docs/architecture/lint-and-static-checks.md` rows 27 and 28
and its [O] row before editing any.

- **The handler table**, `lib/pointer-handlers.js`: one row per handler the hand dispatches, with
  what position it is handed. Today `nonFloatDragging: { pos: 'screen', screenPosParam: 1 }`, the
  only `'screen'` row, exported as `RAW_SCREEN_POS_HANDLERS`. Its `dispatchProblems` holds the
  table against `ActivePointerWdgt` both ways by reading three dispatch shapes in the hand's
  text.
- **`check-plane-discipline.js` rule C2**: every line of a `nonFloatDragging` body that reads its
  second parameter must contain `screenPointToMyPlane`. Rule id `C2_RAW_SCREEN_POS`, sharing an
  advice row with `C1_ESCALATED_POS` in `lib/gate-advice.js`, planted by
  `check-plane-discipline-selftest.js` (`BiteProofRawScreenPosWdgt`).
- **`check-raw-pointer-reads.js`**: no handler body may read `world.hand.position()` unmapped.
  Untouched as a rule; its self-test gains one plant (§3.7).
- **`check-layering.js` rule [O]**: a `*DeferredSettle` call is allowed only inside a method named
  `nonFloatDragging`. Untouched as a rule. Its self-test plants a stale call in four files, one of
  them `meta-tools/SplitGripWdgt.coffee`, which after U1 holds no such call: that plant must go or
  the self-test fails with "every plant applies" (MEASURED, §5).
- **`check-complexity-ratchets.js`**: `ActivePointerWdgt: { …, ceiling: 98 }` (line 273), used in
  full (98 methods), and the record `'ActivePointerWdgt#determineGrabs': 41` (line 374). U1 adds
  three methods to the hand (101) and takes `determineGrabs` to 30.
- **`check-stinks.js`**: `instanceof-type-test` at baseline 59 (line 161). U2 removes one (58).

### 1.6 Which tests reach each control's drag (MEASURED, `prototype/results/ran-*.txt`)

The prototype printed one line per (control class, test) as each handler ran, over the whole
suite at dpr 2 under a mouse, and again under a finger:

| what ran | tests, mouse | tests, finger |
|---|---|---|
| `SliderButtonWdgt` | 79 | 75 |
| `FrameGripWdgt` | 58 | 57 |
| `HandleWdgt` | 30 | 30 |
| `StackElementsSizeAdjustingWdgt` | 6 | 7 |
| the track press | 4 | 3 |
| `SplitGripWdgt` | 3 | 3 |
| `InspectorDividerWdgt` | 3 | 4 |
| `ColorPaletteWdgt` / `GrayPaletteWdgt` | 1 / 1 | 9 / 2 |
| distinct tests | 160 | 162 |

167 tests in all (`prototype/results/drag-tests.txt`). The thin ones by name, to run alone when
one of these controls misbehaves: the stack's divider,
`SystemTest_macroStackAdjusterInTiltedIslandMapsPointerToPlane`,
`…macroStackDividerFollowsPointerExactly`, `…Vertical`, `…macroStackDividerReproportionsCells`,
`…macroVerticalDivisionBorderSkeleton`,
`…macroWidgetDestroyedOrClosedMidStrokeIsNotPickedUpAgain`; the inspector's divider and split
button, `…macroInspectorDividerSizesOneColumn`, `…macroInspectorBodyStandsBelowItsLists`,
`…macroInspectorViewSwitchDropsWhatWasChosen`, `…macroInspectorTakenOutLeavesNoStraySplitter`;
the palette, `…macroPaletteDragPicksCorrectColourInRotatedIsland`,
`…macroScrollPanelNotMovedViaNonFloatDragChild`; the track press,
`…macroBoxTransparencyAndColorChanging`, `…macroSheetScrollIndicators`,
`…macroSliderTrackClickMovesButton`, `…macroTrackPressInTheFatteningCycleStillPages` (mouse
only), every one in a plane where a second mapping changes nothing (§0.3).

---

## 2. Why it is shaped this way

The hand comes from Morphic.js, where every widget lives in one plane and the pointer IS the
point: a drag in place was handed the pointer and where it took hold, and that was the whole
contract. Affine transforms (2026) broke the premise: a widget on a turned island has a plane of
its own. The dispatch of every OTHER handler was fixed at the hand (`_pointerPositionInPlaneOf`),
once. The drag in place was fixed at its receivers, one at a time, as each was found broken (READ,
in the comments this plan removes): the handle first ("map the drag pointer into MY plane"), then
the slider's button after an owner's report of a converter's sliders pinned near 45° ("the SAME
fix HandleWdgt.nonFloatDragging has"), then the palette ("the same 4A-2 gap the slider had"), then
the stack's divider (its test's provenance: "the fourth position/delta-consuming drag handler").
Four findings of one fault.

A gate then made the pattern a rule so a fifth would not ship unmapped: C2, "map it on the same
line". That rule is correct for a handler handed a raw point, and it is also what stopped the
inspector overhaul from handing one widget's drag to another: a relay passes `pos` on without
mapping it, which C2 reads as a raw read. So the body was written twice, with two kept anchors.

Nobody ever made the hand's step map the point because each fix was local and urgent, and because
the divider of an inspector needed a plane that is not its own, which looked like a reason for
each control to do its own mapping. It is instead the one thing a control has to SAY.

---

## 3. The design

Appendix B has the code; `patches/` has it as the patches a unit applies. This section says what
it is.

### 3.1 A step is handed three things

```coffee
nonFloatDragging: (point, anchor, travel) ->
```

- `point`: the pointer in the drag's plane.
- `anchor`: what the drag is measured from, taken once as it began.
- `travel`: `point` less the step before's, in that plane; `undefined` at the drag's first step.

A control reads the pointer nowhere else and maps nothing.

### 3.2 The hand's part: three private members, two fields renamed

In `ActivePointerWdgt` (all READ from the scratch copy, where they ran):

- `_pointInDragPlane: (screenPoint)`: the plane is `control.dragPlane()` where the control
  defines `dragPlane`, else the control itself; the answer is
  `plane?.screenPointToMyPlane screenPoint`, so `undefined` where the control names a plane and
  stands in none.
- `_anchorOfADragBeginningAt: (screenPoint)`: `point = @_pointInDragPlane screenPoint`;
  `undefined` without one; else `control.dragAnchorAt point` where the control defines
  `dragAnchorAt`, else `point.subtract control.position()` (today's anchor, to the letter).
- `_stepNonFloatDragTo: (point)`: nothing unless `point?` and a button is down; computes the
  travel from `@previousNonFloatDragPoint`, stores the point there, and calls
  `@nonFloatDraggedWdgt.nonFloatDragging?(point, @nonFloatDragAnchor, travel)`.

`determineGrabs` books with `@nonFloatDragAnchor = @_anchorOfADragBeginningAt pos` and steps with
`@_stepNonFloatDragTo @_pointInDragPlane pos`. The fields are renamed to say what they now hold:
`nonFloatDragPositionWithinWdgtAtStart` → `nonFloatDragAnchor` (it is no longer always a
position within the widget: a divider's is a number), `previousNonFloatDraggingPos` →
`previousNonFloatDragPoint` (it is now a point of the drag's plane, no longer a screen
position). MEASURED: neither old name is read anywhere outside `ActivePointerWdgt` in `src`, the
harness, the scripts or any macro's code; four tests name the first in PROSE: two in a macro's
comment, which U1 corrects, and two in their `provenance`, which is history and stays (§7, U1
step 4).

### 3.3 What a control may say: two optional answers

Both are asked by existence, as the capability itself is, and both already exist, by these
names, on `InspectorDividerWdgt`:

- `dragPlane()`: the widget whose plane the drag is measured in. Absent: the control's own.
- `dragAnchorAt(point)`: what a drag beginning with the pointer at `point` (of that plane) is
  measured from. Absent: where in the control the pointer took hold.

No other class defines either name (MEASURED: `grep -rn '^  dragPlane:\|^  dragAnchorAt:'
Fizzygum/src --include='*.coffee'` finds `InspectorDividerWdgt` alone). After U1 `SplitGripWdgt`
does too, as relays.

### 3.4 Each control, after

| class | its step after | what went |
|---|---|---|
| `HandleWdgt` | `newPos = point.subtract anchor`, the rest unchanged | the mapping |
| `FrameGripWdgt` | `travelled = point.distanceTo @_tapPressOrigin`, then `super` | the mapping |
| `SliderButtonWdgt` | `@dragTargetPosition = point.subtract anchor`, the rest unchanged | the mapping |
| `PaletteWdgt` | `return unless @_rememberColorPickedAt point.add (travel or new Point 0, 0)` | the mapping |
| `StackElementsSizeAdjustingWdgt` | `if !travel? then return`; `targetLeft = mainOf(point) - mainOf(anchor)` | the mapping |
| `InspectorDividerWdgt` | `return unless travel?`; `sized = @sizeDraggedTo anchor, point`; the same one write | the mapping, `_dragAnchor`, both transients lists, the `endOfNonFloatDrag` override |
| `SplitGripWdgt` | three relays (§3.5) | the body, `_dragAnchor`, both transients lists, the `endOfNonFloatDrag` override |

**The palette, exactly.** Before: `M(pos + d)` where `M` maps the screen to the palette's plane
and `d = pos − prev` is a screen delta. After: `M(pos) + (M(pos) − M(prev))`. For an affine `M`
(`M(x) = Lx + t`) both are `2·L·pos − L·prev + t`: the same point, up to floating-point order of
operations, and the palette then reads a whole pixel. MEASURED: the one test that drags a
palette on a turned island (`SystemTest_macroPaletteDragPicksCorrectColourInRotatedIsland`) and
the nine that drag one under a finger pass unchanged.

**The inspector's divider, exactly.** Before: at the first move (no delta) or with no anchor it
TOOK the anchor and returned. After: the hand took the anchor at the booking, at the same pointer
position (the booking and the first step are one `determineGrabs` call, §1.1), and the first step
(no travel) returns. One difference, which no person can produce: a divider with no anchor at
its drag's first sample (it names no plane, or sizes no cell, at that moment) used to ask again
at every move and take one when it could; now that stroke drags nothing (its anchor stays
`undefined`, and `sizeDraggedTo` answers nothing without one). A divider stands in its holder,
before the cell it sizes, for as long as a pointer can press it, so the case is a statement about
the code, not about the product.

### 3.5 A remote is three relays

```coffee
  dragPlane: ->
    @_mySplitter()?.dragPlane()

  dragAnchorAt: (point) ->
    @_mySplitter()?.dragAnchorAt point

  nonFloatDragging: (point, anchor, travel) ->
    @_mySplitter()?.nonFloatDragging point, anchor, travel
```

The hand asks the button for its plane and its anchor and gets the divider's; each step the
button is handed, it hands on; the divider's one handler makes the one write. While the button
moves no divider it names no plane, `_pointInDragPlane` answers `undefined`, and no step is
taken. `SplitGripWdgt.sizeADragStates` (a script's question) stays the relay it is.

`endOfNonFloatDrag` is NOT relayed: the button's own, inherited from `LayoutChromeWdgt`, restores
the cursor for the widget the drag was on, which is the button.

### 3.6 A drag begun away from the pointer

`nonFloatDragWdgtFarAwayToHere: (wdgtFarAway, point)` keeps its name, its caller and its
parameters' meaning, now stated: `point` is in `wdgtFarAway`'s drag plane. It sets
`@previousNonFloatDragPoint = wdgtFarAway.center()` and
`@nonFloatDragAnchor = (new Point wdgtFarAway.width()/2, wdgtFarAway.height()/2).round()` as
today, books the widget and tells it its pointer state as today, and then calls
`@_stepNonFloatDragTo point` where it called `@determineGrabs pos, wdgtFarAway, mouseOverNew`.
That call was the step and nothing else (§1.1), so the only change is that the point is no
longer mapped a second time. The hover resolution after it
(`@_dispatchEventsFollowingMouseMove wdgtFarAway, mouseOverNew`) is untouched, with its comment.
`SliderWdgt.pressBegan` changes by one comment.

The anchor here is the hand's own (the centre), never the control's `dragAnchorAt`: its one
caller drags a slider's button, which has none. A future caller with a control that has one is
out of scope (§11).

### 3.7 The gates, after

- **The table**: `nonFloatDragging: { pos: 'plane' }`. The `'screen'` kind, its
  `screenPosParam` and the export `RAW_SCREEN_POS_HANDLERS` go; the header says "No handler is
  handed the raw SCREEN pointer". `'plane'` is restated: "the pointer mapped into the plane the
  receiver reads it in: its own, and for a drag's step the plane the receiver names for its
  drag".
- **`dispatchProblems` reads a fourth shape**, or the table would claim a plane position no
  dispatch is seen to hand: in the body of `_stepNonFloatDragTo: (<p>) ->`, every
  `.m?(<p>, …)`. Its stated blind spot: what `_stepNonFloatDragTo` is HANDED is not read (a
  caller passing a raw screen point is seen by the suite's drags on a turned island, §5's `raw`
  fault, not by the gate).
- **`check-raw-pointer-reads-selftest.js`** plants that shape's failure: the dispatch rewritten
  to hand the anchor first must print "the table says 'nonFloatDragging' is handed a
  plane-mapped position, but no dispatch of it".
- **`check-plane-discipline.js`**: rule C2 goes from the header, the code and the report; rule
  C1 is rule C, its id `C_ESCALATED_POS`; `lib/gate-advice.js`'s row is keyed so and loses its
  raw-screen sentence; the self-test loses its C2 plant and its control's accepted form becomes a
  step reading what it is handed.
- **`check-layering.js`**: [O]'s rule is unchanged (the allowlist is still `{nonFloatDragging}`);
  its comment says three callers and that the split button writes nothing;
  `check-layering-selftest.js` loses the stale-call plant on `SplitGripWdgt`.
- **`check-complexity-ratchets.js`**: the hand's ceiling 98 → 101 with its dated reason;
  `determineGrabs`'s record 41 → 30.

### 3.8 What stays exactly as it is

- The names `nonFloatDragging`, `endOfNonFloatDrag`, `nonFloatDraggedWdgt`,
  `nonFloatDragWdgtFarAwayToHere`.
- How a control is found and booked (`findFirstLooseWidget`, `detachesWhenDragged`), when a
  finger's drag on it arms (`ownsDragsStartingOnMe`, `_touchPressArmsAtOnce`), what its press does
  (each control's `pressBegan`), how its drag ends.
- The three scripted drags of `MacroToolkit` and the public methods they call.
- `InspectorDividerWdgt.dragPlane`, `dragAnchorAt`, `sizeDraggedTo`, `sizeADragStates`: bodies
  unchanged.
- Every pixel of every existing reference.

---

## 4. The argument

1. **One fault was fixed four times in four handlers and then turned into a rule that every
   future handler must repeat the fix.** The hand already maps the pointer for every other
   handler it dispatches. Mapping it for this one removes the class of fault, not its fifth
   instance.
2. **The rule had a cost nobody chose.** C2 made "hand my drag to that widget" unwritable, so one
   body exists twice with two kept anchors. With the point mapped by the hand the relay is three
   lines, and the next remote (a touch-sized grip for any split is filed, §11) is three lines
   too.
3. **The shape is not invented.** `dragPlane` / `dragAnchorAt` are the inspector divider's own
   seam, by those names, already asked by two handlers. The hand becomes their third caller and
   the two handlers stop being callers.
4. **It finds a real defect by construction.** A point that is mapped in one place cannot be
   mapped twice. The track press is wrong today wherever a scroll bar stands in a turned or
   scrolled holder (§0.3), and no review of seven correct-looking handlers would have shown it.
5. **It is proven, not argued.** The edits ran: the suite four ways, every static gate, a
   presuite and every leg of a gauntlet, on a copy (§5). The executor applies patches whose
   result is known.
6. **Why prior passes did not do this.** Each was a local repair under a failing case, and the
   divider's foreign plane looked like evidence that mapping belongs to the control. It is
   evidence that the PLANE is the control's to name and the mapping is not.

---

## 5. What was measured

Appendix A says how each was run and where its transcript is.

**The prototype** (the design as patches of the running page, on the unchanged build):

| run | result |
|---|---|
| whole suite, dpr 1 | 670 of 670 pass |
| whole suite, dpr 2, printing which control ran in which test | 670 of 670 pass; §1.6's left column; 0 asks of the four `grabsToParentWhenDragged` overrides |
| whole suite, `--drive=script` | 670 of 670 pass |
| whole suite, `--pointer=finger`, printing the same | 651 played, 0 failed; §1.6's right column; 0 asks |

**The prototype with one fault planted**, over the 167 tests that reach a control's drag (how
many tests NOTICE that control's drag going wrong; a wrong anchor is 3 px off):

| the fault planted | tests that fail, of 167 |
|---|---|
| `HandleWdgt`'s anchor (its kind `FrameGripWdgt`'s too) | 70 |
| `FrameGripWdgt`'s anchor | 47 |
| `SliderButtonWdgt`'s anchor | 32 |
| `StackElementsSizeAdjustingWdgt`'s anchor (its kind the inspector's divider too) | 6 |
| `InspectorDividerWdgt`'s anchor | 3 |
| `SplitGripWdgt`'s anchor | 3 |
| `PaletteWdgt`'s anchor | 0: a palette reads no anchor |
| the anchor of a drag begun away from the pointer | 4, the four tests that press a track |
| the hand hands the screen point unmapped (`raw`) | 4: `…macroSliderDragTracksAxisInRotatedIsland`, `…macroTransformFrameResizeInsideScaledIsland`, `…macroStackAdjusterInTiltedIslandMapsPointerToPlane`, `…macroPaletteDragPicksCorrectColourInRotatedIsland` |

Every shard of every run printed that its plant was installed; `prototype/results/faults.txt` names
the tests. Two readings. A wrong anchor on any control that reads one is seen by at least three
tests. And the one mistake left to make after U1, at its one site (the hand handing a point it
did not map), is seen by one test per family of control: a slider, a handle, a stack's divider, a
palette, each on an island. No test drags an inspector browser's divider or its split button
on an island or in a scrolled holder, today or after: there the plane a control NAMES
(`dragPlane`) is watched by no test, as today's two hand-written mappings are not (§11).

**The plan's own edits** (both patches of each unit applied to a scratch copy of the two
repositories, built there):

| run, on the scratch copy with U1 and U2 applied | result |
|---|---|
| its build | exit 0 |
| every static gate (`buildSystem/run-gates.js`), every checker's self-test first | "the build's gates passed" |
| whole suite, dpr 1 | 671 tests, 0 failed |
| whole suite, dpr 2 | 671 tests, 0 failed |
| whole suite, `--drive=script` | 671 tests, 0 failed |
| whole suite, `--pointer=finger` | 652 tests, 0 failed |
| the four gauntlet-only audits by name (island truth, tier naming, notification settle, end-of-cycle capstone), over the 167 drag tests and the new test | each exit 0, 168 tests |
| its `fg presuite` | `PRESUITE EXIT=0 OK`: static, dpr1, script, apps, parts, menusweep, pinsweep, graph, paint, refs, census, serialization and fracplane each PASS, 334 s |
| its `fg gauntlet` | 34 legs, 3670 s. 33 PASS in the run: static, dpr1, script, dpr2, webkit, apps, parts, menusweep, pinsweep, graph, selftests, paint, tiernaming, settle, capstone, refs, revisits, census, serialization, storage, islandtruth, vmtruth, finger and the ten script twins. `apihold` read INVALID in the run (exit 2 after 46 s: it measured nothing) and PASSED when the gauntlet re-ran it alone (`every held call's no-op fails one of its scriptingApi tests (125 call(s), 258 replay(s))`), so the verdict line is `GAUNTLET EXIT=1 FAILED … apihold:FAIL(passed-alone)`. The cause is a collision of two legs' audit directories, placed by timestamps and not these edits' (Appendix A.4) |

The suite on U1 alone (the four overrides still in place) was run too, before U2 was applied to
the copy: dpr 1 and dpr 2 with the 670 tests of the tree, by script with the new test added, 0
failed in each. No existing reference was recaptured in any run, and none moved.

**The new test** `SystemTest_macroTrackPressPagesTheSameInAnyPlane` (in the scratch copy):

| run | result |
|---|---|
| on TODAY's build, the test copied into the real tests for the two runs: mouse, then finger | the four premises PASS; exactly two claims FAIL on both pointers ("the turned document is paged to where the upright one is…": expected true, found false; "the inner document of the scrolled one is paged exactly where the other is": expected 3271, found 4226); the other three PASS; the picture has no reference yet (`new-test-on-todays-build-*.txt`) |
| on the planned build: mouse at dpr 1 and 2, finger | every premise and claim PASS, the picture matches its reference, TEST PASSED (`new-test-planned-*.txt`) |
| on the planned build, `--drive=script` | TEST PASSED; `DRIVE_ACCOUNT … steps=4 script=0 kept=4 keptActs=4 unconvertedActs=0` (a track press is a kept gesture: no public method does it) |
| its references, captured on the planned build on both pointers at dpr 1 and 2 | `DONE — references captured + verified`, twice; the hashes are in Appendix C; both dpr 1 pictures LOOKED AT |
| on the planned build with the fix's absence planted (`plant-double-map.js`), mouse then finger | `DOUBLE_MAP_PLANT installed`; the same two claims FAIL with the same found values, and the picture; the rest PASS (`new-test-double-map-*.txt`) |
| with a follower (`SystemTest_macroAnalogClockInspectEdit`), mouse then finger | exit 0, zero `WORLD_INVENTORY_` lines (`new-test-follower-*.txt`) |

So the test fails on today's product for the reason it exists, passes on the plan's edits, and
fails again when exactly the fixed fault is put back.

**What the first full gate run on the edits found, which the patches carry:**
`check-plane-discipline` failed C2 on five handlers and `check-complexity-ratchets` failed the
hand's method count (101 over 98), both as designed; every other gate passed unedited. Then
`check-layering-selftest.js` failed "every plant applies — meta-tools/SplitGripWdgt.coffee
/DeferredSettle\b/g": the split button no longer holds a deferred write to plant on. And U2
takes `instanceof-type-test` one under its baseline, which the stink gate asks to be locked in.

---

## 6. Decisions

| # | decision | options | recommendation |
|---|---|---|---|
| | (none) | | |

Nothing here waits for the owner. The choices the plan makes, and what settles each:

- **The hand's method ceiling rises 98 → 101.** The owner's standing ruling of 2026-11-16 (the
  right shape over the count: a budget may be raised in the same change, its dated reason beside
  the number; `Fizzygum/CLAUDE.md`, "A gate finding is answered by its CLASS"). Three members
  replace a mapping written seven times and an anchor kept twice.
- **Gate rule C2 is deleted, not kept dormant.** A rule about a raw point handed to a handler
  cannot fire once no handler is handed one; the owner's standing principle is to delete what a
  fix makes redundant, and the survey's §9 names this rule as going. What holds the new contract:
  the handler table's row and `dispatchProblems`' fourth shape (planted), the new test, and the
  suite's drags on turned islands (§5, the `raw` fault).
- **The names are kept and the parameter order changes.** Renaming the pair is taste and moves
  docs, gates and tests for no behaviour; the order puts the position first, as in every other
  handler, which is what lets one table row say `'plane'`.
- **`instanceof-type-test` 59 → 58, `determineGrabs` 41 → 30.** Gains locked in, as each gate
  asks.
- **Scope**: what the survey's §9 REPORTED could go and this plan leaves, each with the evidence
  that it is something else (§10).

---

## 7. The units

One unit is one commit in each repository it touches. U1 and U2 each close on a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite`; U3, docs only, on the arc's one green
`fg gauntlet`. The start prompt grants each commit on that green gate, and no push.

Where a step gives a `grep` or a path that starts with `Fizzygum/` or `Fizzygum-tests/`, it is
relative to the workspace root, `/Users/davidedellacasa/code/Fizzygum-all`.

**If a patch does not apply** (`git apply --check` fails: the tree moved since `478650b1`):
do not force it. Read Appendix B, which says for each file what changes and gives the new code,
re-read each method it names in the tree you have, and make the same change by hand. Then diff
your result against the patch's intent hunk by hunk.

### U0. Orient, and see the defect (no commit)

1. §0.5's protocol, steps 1 to 3. If `fg status` says the build is STALE:
   `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` in the
   background.
2. Copy the two prototype files the units use to where Node can run them (it resolves `require`
   from the script's own directory): `mkdir -p Fizzygum-tests/.scratch/control-drag-run`, then
   copy this plan's `prototype/teleport-scenario.js` and `prototype/plant-double-map.js` into it.
   `.scratch/` is gitignored. (The rest of `prototype/` re-runs the authoring's own measurements
   and no unit needs it: Appendix A.)
3. See the defect on today's build. From `Fizzygum-tests`:
   `node .scratch/control-drag-run/teleport-scenario.js`. Expect `offAxis` 0 for `upright`, −75 for
   `turned`, 65 for `inner`, and `page errors: 0` (`prototype/results/teleport-today.txt`).
4. Put the new test in place, uncommitted: copy the directory
   `new-test/SystemTest_macroTrackPressPagesTheSameInAnyPlane/` (two files) into
   `Fizzygum-tests/tests/`. Play it on today's build, from `Fizzygum-tests`:
   `node scripts/run-macro-test-headless.js SystemTest_macroTrackPressPagesTheSameInAnyPlane`,
   then with `--pointer=finger`. Expect on both: every premise PASS; **FAIL** "the turned document
   is paged to where the upright one is (within a hundredth of its range)" and **FAIL** "the
   inner document of the scrolled one is paged exactly where the other is"; the other three
   claims PASS; and a FAIL for the picture, which has no reference yet
   (`prototype/results/new-test-on-todays-build-mouse.txt` and `…-finger.txt`). That is the test biting on today's
   product. Capture nothing yet.
5. `fg whoruns ActivePointerWdgt.determineGrabs`, `fg whoruns
   ActivePointerWdgt.nonFloatDragWdgtFarAwayToHere`, `fg whoruns HandleWdgt.nonFloatDragging`:
   predictions to compare with §1.6 (needs the coverage index; skip if `fg whoruns` says it has
   none, §1.6 is the measured list).

### U1. The hand measures a control's drag

Both repositories. Everything in this unit is ONE commit per repository: the dispatcher and its
seven receivers cannot change apart.

1. From the Fizzygum repository root:
   `git apply --check docs/plans/control-drag-declared-meaning/patches/u1-src.patch`, then the
   same for `u1-buildSystem.patch` and `u1-docs.patch`; then `git apply` each of the three. From
   the Fizzygum-tests root:
   `git apply --check ../Fizzygum/docs/plans/control-drag-declared-meaning/patches/u1-tests.patch`,
   then `git apply` it. `git apply` prints nothing when it succeeds.
2. Read what you applied against Appendix B, file by file. In particular confirm by grep that
   nothing is left of the old contract:
   `grep -rnE 'nonFloatDragPositionWithinWdgtAtStart|previousNonFloatDraggingPos|deltaDragFromPreviousCall|_dragAnchor\b|RAW_SCREEN_POS_HANDLERS|C2_RAW_SCREEN_POS|C1_ESCALATED_POS' Fizzygum/src Fizzygum/buildSystem Fizzygum-tests/Automator-and-test-harness-src Fizzygum-tests/scripts`
   prints exactly ONE line, a comment of `Fizzygum/src/StackElementsSizeAdjustingWdgt.coffee`
   on what the code before this arc's did ("WHY ABSOLUTE, NOT INCREMENTAL. The old code
   integrated deltaDragFromPreviousCall…"): history, left as it is. And
   `grep -rn 'screenPointToMyPlane' Fizzygum/src/HandleWdgt.coffee Fizzygum/src/FrameGripWdgt.coffee Fizzygum/src/basic-widgets/SliderButtonWdgt.coffee Fizzygum/src/PaletteWdgt.coffee Fizzygum/src/StackElementsSizeAdjustingWdgt.coffee Fizzygum/src/meta-tools/SplitGripWdgt.coffee`
   prints nothing: none of the six maps a point any more. (`InspectorDividerWdgt` keeps the call
   in `sizeADragStates`, a script's question handed two SCREEN points; `HandleWdgt`'s rotate arm
   reads the raw hand on purpose, through a helper that maps nothing.)
3. The docs, in this commit: `u1-docs.patch` carries them, woven in and in the present tense, and
   Appendix B.6 says what each edit is. Read what you applied in
   `docs/architecture/input-and-gestures.md` (the Facts bullet; "What a drag means", its opening
   sentence and its new paragraph "A control's drag."), `docs/architecture/transforms.md` §7,
   `docs/architecture/widget-authoring-guidelines.md` §9,
   `docs/architecture/lint-and-static-checks.md` (rows 27 and 28, the class table's line, the [O]
   row, "rule C holds it"), `docs/architecture/layering-naming-convention.md` (its [O] row) and
   `docs/tooling/coalescing-measurement.md`. Then
   `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: expect one line
   beginning `OK — `. Do NOT edit `docs/plans/inspector-overhaul-plan.md` or
   `docs/plans/inspector-browser-plan.md`, which record why the divider's body was once written
   twice: they are those arcs' records.
4. What `u1-tests.patch` rewrites in six existing tests is PROSE: the `description` or `intent`
   of four (`…macroSliderDragTracksAxisInRotatedIsland`,
   `…macroPaletteDragPicksCorrectColourInRotatedIsland`,
   `…macroTransformFrameResizeInsideScaledIsland`,
   `…macroStackAdjusterInTiltedIslandMapsPointerToPlane`), which said in the present tense that
   the control's handler maps the pointer, and four comments in macro sources, two of them naming
   the hand's old field (`…macroStackDividerFollowsPointerExactly`, `…Vertical`). No macro
   statement, no claim and no reference changes. The comments that tell how each fault was FOUND
   (in the past tense) and every `provenance` stay as they are: they are history.
5. Build: `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` in the
   background. Expect `BUILD EXIT=0`. The complexity gate must print no NOTE or UNDER line about
   `ActivePointerWdgt#determineGrabs`; if it does (the tree moved), set that record to the number
   the line names. Its NOTE lines about other functions (`_advancePressAndHoldRecognition`,
   `processPointerUp`, `ViewportWdgt#takeStrokeScrollFrom`, `boot`) were there before this arc
   and are not its business.
6. The new test's references, from `Fizzygum-tests`:
   `node scripts/capture-macro-test-references.js SystemTest_macroTrackPressPagesTheSameInAnyPlane --dprs=1,2`,
   then the same with `--pointer=finger`. Expect `DONE — references captured + verified` twice.
   The data hashes the scratch copy captured are in Appendix C; equal hashes mean your build
   draws what the scratch one drew. Different hashes are a reason to look harder, not a failure
   by themselves.
7. **LOOK at all four PNGs** (Appendix C says what each must show).
8. The same test three more ways, from `Fizzygum-tests`:
   by script, `node scripts/run-macro-test-headless.js <name> --drive=script` (expect
   `TEST PASSED` and `DRIVE_ACCOUNT … steps=4 script=0 kept=4 keptActs=4 unconvertedActs=0`);
   with a follower on both pointers,
   `node scripts/run-sequence-headless.js <name> SystemTest_macroAnalogClockInspectEdit` and the
   same with `--pointer=finger` first among the arguments (expect zero `WORLD_INVENTORY_` lines);
   and on the planted absence of the fix,
   `node scripts/run-macro-test-headless.js <name> --prelude=$PWD/.scratch/control-drag-run/plant-double-map.js`
   and the same with `--pointer=finger` (expect `DOUBLE_MAP_PLANT installed` and U0 step 4's two
   claims failing again, the others passing).
9. See the defect gone: `node .scratch/control-drag-run/teleport-scenario.js` prints `offAxis` 0
   three times and values 880, 880, 699 (`prototype/results/teleport-planned.txt`).
10. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
    background. Expect every leg PASS and 671 tests. **Any existing test that fails, and any
    picture that moves, is a finding: stop and report it.** None did in the scratch copy.
    Then the one leg this unit's risk lies in that the presuite does not hold, a finger's drags
    on controls: `/Users/davidedellacasa/code/Fizzygum-all/fg suite --pointer=finger > /tmp/fg-suite-run.log 2>&1`
    in the background (~5 min). Expect 652 tests, 0 failed (the finger run passes over the
    mouse-only tests).
11. `/Users/davidedellacasa/code/Fizzygum-all/fg homepage > /tmp/fg-homepage-run.log 2>&1` in the
    background (the hand is core: it is in the production image). Expect `HOMEPAGE EXIT=0`. It
    restores the normal build when it ends.
12. Commit, Fizzygum then Fizzygum-tests. Suggested messages (through `git commit -F <file>`,
    with your own trailers):

    ```
    The hand measures a control's drag: its point, its anchor and its travel

    A widget dragged in place (a slider's button, a handle, a window's grip, a
    divider, a palette) is handed three things at every step by the hand
    (ActivePointerWdgt._stepNonFloatDragTo): the pointer in the plane its drag
    is measured in, what the drag is measured from, and the pointer's travel
    since the step before. The plane is the one the widget names (dragPlane),
    its own where it names none; the anchor is what it answers for the drag's
    first point (dragAnchorAt), or where in it the pointer took hold. Both
    names are the inspector divider's seam, which the hand now asks.

    So no handler maps a pointer (seven did, each in its own words) and none
    keeps where its drag began (two did). The split button of an inspector
    names its divider's plane and anchor and hands its steps on: three relays
    where it was a copy of the divider's body.

    Fixed: a press on a scroll bar's track, in a holder that is turned or
    scrolled, landed the bar's button away from the pointer (75px on a document
    turned 30 degrees, 65px inside a scrolled one): its point, already in the
    bar's plane, was mapped a second time.

    Gates: no handler is handed the raw screen pointer, so plane-discipline's
    rule C2 goes and its C1 is rule C; the handler table says 'plane' for a
    drag's step and holds the hand to it by a fourth dispatch shape.
    Ratchets: ActivePointerWdgt's method ceiling 98 -> 101 (the three members
    above); determineGrabs' record 41 -> 30.

    Docs: input-and-gestures gains "A control's drag"; transforms, the
    authoring guidelines, the gate index (rows 27 and 28, [O]) and the
    coalescing note say the same contract.

    Unit U1 of the control-drag-declared-meaning plan.
    ```

    ```
    Test: a press on a scroll bar's track pages the same in any plane

    Four copies of one document, in two pairs: upright and turned 30 degrees;
    inside a document at rest and inside a scrolled one. The same press on
    each one's track pages both of a pair to the same place. Before the hand
    measured a control's drag the turned and the nested ones went elsewhere.
    Six tests' prose says who maps a drag's pointer now: the hand.
    ```

### U2. Four overrides no drag asks go

Fizzygum only.

1. `git apply --check docs/plans/control-drag-declared-meaning/patches/u2-src.patch` and
   `u2-buildSystem.patch`, then `git apply` each. They delete `grabsToParentWhenDragged` from
   `HandleWdgt`, `StackElementsSizeAdjustingWdgt`, `SliderButtonWdgt` and `SplitGripWdgt` with
   their comments, put the fact where it is decided (a comment on the `nonFloatDragging?` test in
   `Widget.findFirstLooseWidget`), and take `instanceof-type-test` from 59 to 58 in
   `buildSystem/check-stinks.js` with its dated note.
2. Confirm: `grep -rn 'grabsToParentWhenDragged:' Fizzygum/src --include='*.coffee'` names
   `Widget`, `PanelWdgt` and `CreatorWdgt` only.
3. `fg presuite` as in U1. Expect green, no picture moved (MEASURED in the scratch copy: the
   suite passes on U1 and U2 together at dpr 1, dpr 2, by script and under a finger).
4. Commit. Suggested message:

    ```
    A control states no grabsToParentWhenDragged: no drag asks it

    Widget.findFirstLooseWidget hands back a widget that takes drag steps in
    place before it asks whether that widget grabs to its parent, where it
    starts and where its climb reaches one. So the four overrides on such
    widgets (a handle, a stack's divider, a slider's button, a split button)
    were never asked, measured over the suite on both pointers; they go, and
    the funnel says so where it decides. One instanceof goes with them
    (the stink's baseline 59 -> 58).

    Unit U2 of the control-drag-declared-meaning plan.
    ```

### U3. The audits, the ledger, the gauntlet, the close

Fizzygum only, and docs only: after this unit's gauntlet NOTHING under `src/`, `buildSystem/`,
the tests or the harness may change. If something there must, the gauntlet is owed again.

1. The four gauntlet-only audits, by name, on the new test and the 167 tests that reach a
   control's drag (§1.6), from `Fizzygum-tests`, one at a time. The list is one comma-separated
   word, built in the same command (a shell variable does not outlive a command):
   `L="$(paste -sd, ../Fizzygum/docs/plans/control-drag-declared-meaning/prototype/results/drag-tests.txt),SystemTest_macroTrackPressPagesTheSameInAnyPlane"; node scripts/island-truth-gate.js --tests=$L`,
   then the same with `node scripts/tier-naming-audit/tier-naming-gate.js`,
   `node scripts/notification-settle-audit/settle-gate.js` and
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exit 0 (about 2 to 4 minutes each;
   MEASURED on the scratch copy: all four exit 0 over those 168 tests); exit 2 means it measured
   nothing. A test of the list that no longer exists is refused by name: drop it from the word.
2. `docs/BACKLOG.md`, by `docs/README.md`'s rules 2 and 5:
   - This plan's one item and the survey's §9 line move VERBATIM into a new section of this
     plan, placed just before "## 12. References" and titled
     `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`, each beside how it closed
     (the commit of the unit that did), the survey's line marked as filed under the survey's
     section. This plan's BACKLOG section then has no open item: remove it from BACKLOG.md
     entire, heading and AUTHORED paragraph too, the paragraph going to that ledger.
   - §11's three "noted, not queued" lines go to that ledger, never to BACKLOG.md.
   - The survey section's status paragraph in BACKLOG.md: "§9 has its plan" becomes "§9 is
     done".
   - The inspector overhaul's item that begins "§11: a touch-sized way to move every division
     stack's split" is replaced by this line, whole (317 characters of the 325 an item may
     have):

     ```
     - [ ] §11: a touch-sized way to move every division stack's split (the halo's layout adjusters, "Edit layout"), not only an inspector row's — a grip is three relays to its divider (`SplitGripWdgt`'s); a general stack has no header band to stand one in, so its look and place are still to design — reachable by finger.
     ```

   - Leave every other line as it is, the tooling line "Two gauntlet legs write one audit
     directory" among them (Appendix A.4 is its evidence; it stays open).
3. `docs/plans/unification-survey-plan.md`: §9's STATUS paragraph says DONE, with the date and
   the path this plan has once archived,
   `docs/archive/control-drag-declared-meaning/control-drag-declared-meaning-plan.md` (see how
   §1's STATUS reads); the header's STATUS paragraph counts it.
4. `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: expect one line
   beginning `OK — `, with `0 closed` in it.
5. ONE `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in
   the background (~55 min). Kill the legacy screensaver first if `fg status` names it. Expect
   `GAUNTLET EXIT=0 OK` in `/tmp/fg-gauntlet.verdict`, every leg PASS. A leg that fails names
   itself; run that leg alone to place the fault. One known leg fault is not this arc's: §9,
   trap 9.
6. The close, which the workspace's `.claude/skills/close-arc/SKILL.md` describes; read it, and
   where it differs from this step, this step stands (the run is unattended):
   - `git mv docs/plans/control-drag-declared-meaning docs/archive/control-drag-declared-meaning`;
     the status stamp at the top of this file (CLOSED, the date, U1's and U2's commits in each
     repository, the gauntlet's verdict line); the `docs/archive/INDEX.md` line, shaped as its neighbours; an "As built"
     section of what this plan did not foresee, before the ledger.
   - The pointers to this plan's old path, outside the plan's own directory (whose text is the
     record and keeps the paths it was written with):
     `grep -rn 'plans/control-drag-declared-meaning' Fizzygum/docs Fizzygum/src Fizzygum/buildSystem Fizzygum-tests/tests Fizzygum-tests/scripts Fizzygum-tests/Automator-and-test-harness-src | grep -v 'archive/control-drag-declared-meaning/'`
     should print nothing after steps 2 and 3; a doc line it does print is pointed at the archive
     path. The new test's `provenance` names the archive path already and the ratchets' comments
     name no path, so no test and no gate is edited here.
   - The memory note: the session's memory directory holds
     `control-drag-declared-meaning-arc.md` and its line in `MEMORY.md`. Update both: the arc is
     DONE, the commits, what it learnt that a later session would otherwise learn again.
   - `fg doc-narration` again (the moves changed docs): the same `OK — ` line.
   - Where the ritual asks for an END-OF-ARC REVIEW and to WAIT for approval: your final report
     IS the review, and this run's grant stands in place of the wait. Commit Fizzygum (one
     commit: the ledger, BACKLOG, the survey, the move, the stamp, the INDEX line), on the green
     gauntlet and the green `fg doc-narration`. Suggested message:

    ```
    Docs: a control's drag is the hand's to measure; the plan archived

    BACKLOG: the plan's item and the survey's §9 closed into the plan's ledger;
    the touch-sized grip's item says what is left of it (a grip is three
    relays). The survey's §9 is done. The plan moves to the archive with what
    it did not foresee.

    Unit U3 of the control-drag-declared-meaning plan. Gauntlet: <its verdict line>.
    ```

   **Do not push.** Report the commits of each repository and stop.

---

## 8. Verification protocol (the commands)

- Orient: `/Users/davidedellacasa/code/Fizzygum-all/fg status`.
- A unit: `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1`
  with the Bash tool's `run_in_background: true`; wait for the notification; read
  `/tmp/fg-presuite.verdict`. Never pipe the call; never poll in a foreground loop.
- One test: from `Fizzygum-tests`, `node scripts/run-macro-test-headless.js SystemTest_<name>`
  (add `--dpr=2`, `--pointer=finger`, `--drive=script`, `--prelude=/abs/plant.js`).
- The tests that reach a control's drag, alone (~2 min), from `Fizzygum-tests`:
  `node scripts/run-all-headless.js --tests=$(paste -sd, ../Fizzygum/docs/plans/control-drag-declared-meaning/prototype/results/drag-tests.txt)`.
- Look at a failure: `fg diffpage SystemTest_<name>`.
- The production image: `fg homepage` (U1, step 11).
- The docs: `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, a few seconds, never
  piped. Green is one line beginning `OK — `; anything else names the doc and the line.
- The arc: `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`,
  once, at the end.
- A build is needed after any edit under `Fizzygum/src`, `Fizzygum/buildSystem` or the harness;
  tests and references are served through a link and need none. `fg presuite` builds.
- The guard hook refuses a shell command that changes directory to anything but `Fizzygum-tests`
  and then names one of its scripts: change directory to `Fizzygum-tests` for those, in the same
  command.
- **Never edit a source, a test or a gate while a build, a suite or a gauntlet is running**: a
  running operation owns its inputs. (Writing this plan, a test directory renamed under a
  running suite cost that run: three shards never started.)

---

## 9. Central risks and traps

1. **A half-applied contract.** A handler still on the old order receives the point where it
   expects the anchor and silently subtracts the wrong way: on the desktop a slider jumps, on an
   island it drifts. U1 step 2's greps are the check; the suite is the proof (79 tests drag a
   slider's button).
2. **`travel` read as a screen vector.** After U1 it is a plane vector. A new reader that adds it
   to a screen point is wrong on a turned island and right on the desktop. Only the palette reads
   its value today.
3. **Mapping again "to be safe".** Any `screenPointToMyPlane point` inside a `nonFloatDragging`
   body is now the track press's defect, generalised. No gate rule forbids it after C2 goes (C2
   demanded the opposite); §10's ninth entry says why no replacement rule is added, and the
   tilted-island tests are what see it.
4. **The first step.** `StackElementsSizeAdjustingWdgt` and `InspectorDividerWdgt` return on a
   step with no travel; the track press's first step has a travel on purpose. Do not "tidy" the
   hand to always pass a zero travel: a plain click on a divider would then state a size
   (the divider's comment says what that breaks).
5. **`dragPlane` answering `undefined`.** The hand then takes no step (`_stepNonFloatDragTo`
   returns on no point). That is the split button moving no divider, and it is right. Do not turn
   it into a fallback to the control's own plane: the divider's own plane slides under its drag.
6. **The complexity ratchet's exact numbers.** They are measured on `478650b1`. If the tree
   moved, the gate's own line names the right number; set the record to it, with no restructuring
   to hit a figure.
7. **A picture that moves.** None should (§5). The likely innocent cause would be an inspector's
   member list showing a class this plan adds a member to or takes one from (`ActivePointerWdgt`,
   `SplitGripWdgt`, `InspectorDividerWdgt`, and in U2 the four classes): none is pictured in the
   suite today (MEASURED: it is green). If one appears, it is still a finding to report, not to
   recapture.
8. **The finger.** A control arms a finger's drag at once (`ownsDragsStartingOnMe`); this plan
   does not touch that, and the finger suite passes on the edits. The new test's first version
   asserted where the button STANDS after the press and failed under a finger on every document,
   the upright one too: after a finger's lift the button's centre is not at the press point (the
   cause is UNVERIFIED; the bar is drawn thin again once no pointer rests on it). The test asserts
   what is paged instead. Do not add a button-position claim back.
9. **The gauntlet's `apihold` leg reading INVALID with "played with no audit bucket".** Not this
   arc's: two legs of the gauntlet write one audit directory
   (`Fizzygum-tests/.scratch/scripting-api-gate`: the `script` leg's last step and the `apihold`
   leg's first half, each emptying it as it starts), and when the two overlap the hold finds its
   buckets gone and measures nothing (exit 2). MEASURED once, on the scratch copy's gauntlet
   (Appendix A.4), whose hint file was fresh: `script` started at once and `apihold` 3 min 44 s
   later. READ: with the hints a machine keeps from its last gauntlet (`/tmp/fg-leg-work.json`)
   legs start longest first, and there `apihold` is the longer of the two (2197 against 1486
   browser-seconds), so it starts no later than `script` and its first minute is over long
   before `script`'s suite, five minutes of it, reaches that step; the last real gauntlet was
   green. If it happens: the gauntlet's own diagnostic
   runs the leg again alone and tallies it `FAIL(passed-alone)`; that verdict is not a green
   gauntlet, so run the gauntlet once more as the start prompt's LIMITS say. READ
   (`buildSystem/fg-commit-point.js`, `runPacked`): a leg keeps a hint only from a run it
   passed, and a leg with no hint is taken as the longest, so after such a run `apihold` starts
   with the first legs and its first minute is over minutes before `script`'s suite ends. Do not change the legs: the fault is filed (`docs/BACKLOG.md`, the tooling
   residue) and is not this arc's to fix.

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

Each was in the survey's §9 as REPORTED, or was a shape considered here.

1. **Derive `ownsDragsStartingOnMe` from "is a control".** READ: widgets that are no controls
   declare it too (`SliderWdgt`, `FrameBarWdgt`, `ItemGripWdgt`, `StretchableCanvasWdgt`); a
   handle on the desktop DETACHES when dragged and still arms at once; `LayoutChromeWdgt.pressBegan`
   asks it of itself to decide whether to keep a press. It is a different fact (who owns a
   finger's drag from here) with a wider set of holders. Deriving it would need a new member on
   `Widget`, whose method ceiling (423) was raised for a single member as late as 2026-12-24.
2. **Fold the four press-keeps into the hand.** READ: `HandleWdgt.pressBegan` raises its target
   and notes the frame a rotation starts from; `SliderButtonWdgt.pressBegan` brings itself to the
   foreground; `PaletteWdgt.pressBegan` picks the colour under the press; `LayoutChromeWdgt.pressBegan`
   raises and keeps only where it owns the drag. Four different acts; what they share is the
   press protocol's `false`, which is already one mechanism. `MacroToolkit` also reads whether a
   receiver's `pressBegan` is `Widget`'s own.
3. **One scripted-drag verb for `_splitByScript`, `_slideByScript`, `_dragHandleByScript`.** Each
   drives a PUBLIC method of the scripting API (`setStatedSize`, `slideTo`, the target's own
   setters), which is what script mode exists to prove. One verb calling the handlers would be a
   second event path that proves nothing the event path does not.
4. **A `valueDraggedTo(anchor, point)` answer on every control, the hand making the write.** The
   seven do seven different things with a step (move or size a target by handle type, slide,
   pick a colour, re-apportion a split, state a cell's size); a common "value" would be a name
   over nothing, and the hand would have to make deferred-settle writes, which [O] rightly keeps
   to the stream handler. The control keeps its step.
5. **Rename `nonFloatDragging` / `endOfNonFloatDrag`.** Taste; it moves two gates' tables, the
   docs and every comment for no behaviour.
6. **Remove the palette's one-step lookahead.** It is what the product does and what its tests
   pin; this arc preserves it exactly (§3.4). A separate question.
7. **Have the track press read where the button stands instead of being handed a point.** In
   script mode the hand may rest elsewhere than the press; the point parameter is what makes the
   caller say where. Kept.
8. **Split U1 into "map" then "anchor" commits.** The intermediate would be code written to be
   rewritten in the next commit (handlers taking a mapped point and a kept anchor of their own),
   and the whole final state is already proven.
9. **Keep C2, inverted ("a step must NOT map its point").** The fault is mapping the point one
   was HANDED; mapping some other point in a handler is right, and asked for (row 27's
   drag-scroll idiom maps the hand's own position on the line that reads it). A line scanner
   cannot tell which point a call maps, so the rule would either miss the fault or need a table
   of excuses on its first day. The handler table and the turned-island tests hold the
   contract.
10. **A flag or base class for "control".** Method existence already is the declaration (§0.4,
    reframe 1), read by three callers.

---

## 11. Out of scope, and what to file

- **A touch-sized way to move every division stack's split** (`docs/BACKLOG.md`, under the
  inspector overhaul): after U1 a grip for any split is a `LayoutChromeWdgt` with `SplitGripWdgt`'s
  three relays. What is still to design is where it stands and how it looks (a general stack has
  no header band). U3 updates that item; nothing is built.
- **A test that drags an inspector browser's divider where its drag plane is not the screen's**
  (the inspector on a turned island, or in a scrolled holder). None exists (§5); the mapping
  itself is the hand's one line after U1 and is watched by four tests, the plane the divider
  names is not. One line in this plan's ledger at the close, "noted, not queued": low, and no
  person reaches a fault there today.
- **A drag begun away from the pointer for a control with its own `dragAnchorAt`.** No caller
  exists. One line in this plan's ledger at the close, "noted, not queued" (nobody reaches it).
- **The cause of the button's place after a finger's track press** (§9, trap 8): UNVERIFIED and
  not a defect a person meets (the document is paged to the right place). One line in this
  plan's ledger at the close, "noted, not queued".
- **Two gauntlet legs write one audit directory** (§9, trap 9; Appendix A.4): found writing this
  plan, not caused by it. FILED already, one line under BACKLOG's "Tooling arc 2026-10-29 —
  residue", with its fix shape (the `apihold` leg an `--out=` of its own, as the script twins
  have). Nothing of it is built here.

---

## As built (2026-12-25): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited to the commits it was written on, the four references of
the new test came out with Appendix C's hashes, every number the units ask to compare was the one given, and no existing
picture moved in any run. What follows is the rest.

**One comment more (U1).** `HandleWdgt._pointerAngleToTargetAnchorDegrees` still spoke of "4A-2 mapping the `pos` passed
to nonFloatDragging", a parameter the unit removes, and neither the patches nor Appendix B.3 named it. It says now that
the `point` the hand passes is in the handle's plane, where the angle's pointer is raw. Found by reading every comment
that names the handler, which the greps of U1's step 2, written for the old parameters' names, do not do.

**U1's first presuite failed, on a self-test of the harness.** `static:FAIL(passed-alone)`: `legs-selftest.js`, 1 of its
81 cases, with every other leg green, 671 tests and no picture moved. The run was taken once more, as the start prompt's
LIMITS say, and was green. The cause is a window of time in the self-test, not these edits. The leg's log keeps only a
failed self-test's last lines and cut the case's name off, so the case was found by planting: with the simulated leg
`k0` made 600 ms slow to start, exactly one case fails, "a leg holding no browser starts at once". It asks that `k0`
start before the first leg ends, and that leg, `k6`, holds for 300 ms and not until `k0` has started, so a process slow
to launch on a loaded machine fails it. That it was this case in the failed run is INFERRED: it is one of those the log
cut off, and the one whose claim a slow launch breaks. With `k6` given `--after=k0:start` and the same plant, all 81
pass. Not built: a harness fault, FILED as one line under BACKLOG's "Tooling arc 2026-10-29 — residue".

**U3's four audits ran side by side**, not one at a time as its step 1 says: four browsers each, which is how the gauntlet
plays them (a quarter of the width a leg), each writing a directory of its own. All four exit 0 over the 168 tests, in
the time of the longest, 5.85 min.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3325 s, 671 tests in every suite leg (652 under the finger), no
failure and no picture moved. `apihold`, the leg that read INVALID in the scratch copy's run (§9, trap 9), passed in the
run. Nothing under `src/`, `buildSystem/`, the tests or the harness changed after it.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The section's own paragraph, as it stood there: AUTHORED 2026-12-25, the unification survey's §9, with a prototype that changes no source (`prototype/` beside it) and the plan's own edits proven on a copy of both repositories (`patches/` beside it). No handler maps a pointer or keeps an anchor, and a press on a scroll bar's track lands its button under the pointer in a turned or scrolled holder, where today it lands away. No decision is open (its §6).

- [x] §7's units U1 to U3 (Medium), by the start prompt of its Appendix D: the hand measures a control's drag, four overrides no drag asks go, docs and close — CLOSED 2026-12-25: U1 is Fizzygum `ddf6335d` with Fizzygum-tests `2b88e31081`, U2 is Fizzygum `cf213acf`, and U3 is the commit that archives this plan.
- [x] §9 (Medium): a control's drag as the hand's fifth declared meaning; it has its plan (`plans/control-drag-declared-meaning/`), which builds the hand's part and says why the rest of the item's list stays (Filed under the survey's section, `plans/unification-survey-plan.md`.) — CLOSED 2026-12-25 by U1 (Fizzygum `ddf6335d`, Fizzygum-tests `2b88e31081`) and U2 (Fizzygum `cf213acf`): the hand maps the pointer into the plane the control names, keeps the drag's anchor and hands every step both with the pointer's travel; what stays of the item's list is this plan's §10.

Noted, not queued (this plan's §11):

- No test drags an inspector browser's divider, or its split button, where its drag plane is not the screen's (the
  inspector on a turned island, or in a scrolled holder). The mapping is the hand's one line and four tests watch it;
  the plane the divider names, none does. Low: no person reaches a fault there today.
- A drag begun away from the pointer takes the widget's centre for its anchor, never the widget's own `dragAnchorAt`:
  its one caller drags a slider's button, which has none. Nobody reaches it.
- After a finger's press on a track the button's centre is not at the press point, on an upright document too; the
  cause is UNVERIFIED (the bar is drawn thin again once no pointer rests on it). No defect a person meets: the document
  is paged to the right place.

---

## 12. References

- `docs/plans/unification-survey-plan.md` §9: the proposal.
- `docs/architecture/input-and-gestures.md`: the dispatch tiers; "What a drag means".
- `docs/architecture/transforms.md` §7: plane-mapped input.
- `docs/architecture/lint-and-static-checks.md`: rows 27 and 28, [O], §3b.
- `docs/architecture/viewports-and-planes.md`: a viewport and the plane it scrolls. (The plane
  a scroll leaves STILL is stated in the source only: `planeItsScrollLeavesStill` on
  `InspectorRowWdgt` and `InspectorBrowserWdgt`, asked by `InspectorDividerWdgt.dragPlane`.)
- `docs/archive/drag-meanings-plan.md`: the four meanings.
- `docs/plans/inspector-overhaul-plan.md` §5.10 and risk R12,
  `docs/plans/inspector-browser-plan.md`: the seam and why the body was written twice.
- `docs/plans/affine-transforms-plan.md` 4A-2: the four repairs.
- `Fizzygum-tests/DETERMINISM.md` §3b (the track press's hover resolution: the case law behind
  the `_dispatchEventsFollowingMouseMove` line this plan leaves untouched in
  `nonFloatDragWdgtFarAwayToHere`).
- `Fizzygum/src/macros/CLAUDE.md`: drive mode, the scripted drags.

---

## Appendix A. The prototype, the scratch copy, and what each measured

Everything here was run on 2026-12-24 and 25 on a 16-core Mac, on Fizzygum `478650b1` and
Fizzygum-tests `3de8fbfde3`. The transcripts are in `prototype/results/`.

### A.1 The files

| file | what it is |
|---|---|
| `prototype/proto-page.js` | the design as patches of the running page (`window.DragProto`): it rebuilds the hand's booking, step and drag-begun-away, and the seven handlers, from the product's own compiled methods. `DragProto.opts.fault` plants one fault: a class name (that control's anchor 3 px off), `teleport` (the anchor of a drag begun away from the pointer 3 px off), `raw` (the hand hands every control the screen point unmapped) |
| `prototype/make-plants.sh` | writes `plant.js` and `plant-fault-<X>.js`: the prototype followed by an installer that waits for the classes it rebuilds, then prints `DRAG_PROTO installed {…}` once per page. A run without that line from every shard measured nothing |
| `prototype/teleport-scenario.js` | builds three copies of one overflowing document (upright, turned 30°, inside a document scrolled by 180), presses each one's vertical bar on its track and prints where the button's centre landed. `--build=/abs/Fizzygum-builds/latest` picks the build, `--shots=DIR` writes pictures |
| `prototype/plant-double-map.js` | for the tree AFTER U1: makes a drag begun away from the pointer map its point a second time, as the product did before. The new test's bite-proof |
| `prototype/run-faults.sh` | one suite run per fault over `out/drag-tests.txt` |

The units use two of them, `teleport-scenario.js` and `plant-double-map.js` (U0 step 2 copies
them). To re-run the authoring's own measurements, which no unit asks for, copy all of them into
`Fizzygum-tests/.scratch/control-drag-run/` (any directory under `.scratch/`: Node resolves
`require` from the script's own directory, and the scripts find the tests repository two levels
up), put `prototype/results/drag-tests.txt` there as `out/drag-tests.txt`, and run
`sh make-plants.sh` once. The prototype patches the product as it
stands at `478650b1`: after U1 it has nothing left to rebuild and is of no use, except
`plant-double-map.js` and `teleport-scenario.js`, which are for the tree after U1 too.

### A.2 The runs

1. **The defect** (`results/teleport-today.txt`, `results/teleport-planned.txt`):
   `node teleport-scenario.js` on today's build, then with `--build=` naming the scratch copy's
   build. §0.3's table. `offAxis` is the button's centre less the press, along the bar, both in
   the bar's plane; `reachable` is the range the centre can stand in. 0 page errors in both.
2. **The design changes no pixel** (the prototype, unchanged build): from `Fizzygum-tests`,
   `node scripts/run-all-headless.js --prelude=$PWD/.scratch/…/plant.js`, then with `--dpr=2`,
   `--drive=script`, `--pointer=finger`. 670/670, 670/670, 670/670, 651 played and 0 failed,
   every shard of each printing `DRAG_PROTO installed` (`results/prototype-suites.txt`).
3. **Who reaches what** (`results/ran-dpr2.txt`, `results/ran-finger.txt`): the dpr 2 and finger
   runs of (2) with `--verbose`; the prototype prints `DRAG_PROTO_RAN <class> <test>` the first
   time each class's step runs in each test, `DRAG_PROTO_RAN teleport <test>` for a drag begun
   away, and would print
   `DRAG_PROTO_RAN ASKED_grabsToParentWhenDragged_of_<class> <test>` at any ask of the four
   `grabsToParentWhenDragged` overrides, each wrapped (none printed, in either run). §1.6's table;
   `results/drag-tests.txt` is the union, 167 tests.
4. **Who notices a fault** (`results/faults.txt`): `sh run-faults.sh`. §5's second table.
5. **The plan's edits** (`results/scratch-validation.txt`): a second copy of both repositories
   under `Fizzygum-tests/.scratch/` (a directory named `Fizzygum-all` holding `Fizzygum`,
   `Fizzygum-tests` and its own `Fizzygum-builds`), the edits of `patches/` made in it, built
   with its own `build_it_please.sh`, its suites run with its own runners, its presuite and
   gauntlet with its own `fg` under the test rail that keeps verdicts out of `/tmp`
   (`FG_TEST_RAILS=1 FG_TMP=<dir>`). §5's third table. The copy was removed after its runs: the
   patches reproduce it, and its logs are kept under
   `Fizzygum-tests/.scratch/control-drag/out/` (gitignored, on the authoring machine only). The patches are the diff of that copy
   against the real trees, and were proven to reproduce it: applied to a fresh copy of the real
   `src`, `buildSystem` and `tests`, U1's then U2's, the result is byte-identical to the scratch
   copy (`diff -r`, no output). `u1-docs.patch` is the diff of six docs edited in a staging copy:
   applied to a fresh copy of the real six it reproduces them (`diff -r`, no output). The docs
   gate (`buildSystem/check-doc-narration.js`), run on a throwaway copy of the real
   `buildSystem/` and `docs/`, prints its `OK — 27 docs…, 0 narration line(s)` line on the
   unedited docs (the control), on the six edited ones, and again with U3's BACKLOG edits made
   (the touch-sized item replaced by U3's 317-character line, this plan's section and the §9
   line removed: `422 open item(s), 0 closed`).
6. **The new test** (`results/new-test-*.txt`; its captures and their four data hashes in
   `results/new-test-capture.txt`): §5's fourth table.

### A.3 What the prototype cannot show, and what did instead

A page patch cannot move a gate, a ratchet or a class comment, and it rebuilds methods from
compiled text, so a mistake in the real edit (a parameter order, a lost line) is invisible to it.
That is why (5) exists: every number the executor is asked to reproduce comes from the real
edits, not from the prototype.

### A.4 One thing the scratch copy's gauntlet showed that is not this plan's

The scratch copy's gauntlet ran its 34 legs in 3670 s. 33 passed in the run. `apihold` ended
after 46 s with exit 2, its 30 tests all passed and then
`✗ SCRIPTING-API GATE INVALID — 23 test(s) played with no audit bucket (their TESTSTART marker never arrived), so nothing about them was measured`.
The gauntlet then ran the leg again alone, as it does for any leg that fails in the run: exit 0
in 168 s, `scripting-api-gate: OK — every held call's no-op fails one of its scriptingApi tests
(125 call(s), 258 replay(s), 148 s)`. Its verdict line is therefore
`GAUNTLET EXIT=1 FAILED — … apihold:FAIL(passed-alone) …` with every other leg `PASS`
(`results/scratch-validation.txt` has the line whole).

**The cause, READ and placed by timestamps.** `Fizzygum-tests/scripts/scripting-api-gate.js`
writes its per-test buckets to `<out>/scripting-api-gate`, `<out>` being `Fizzygum-tests/.scratch`
unless `--out=` says otherwise, and `scripts/lib/audited-suite.js` (`runAuditedSuite`) empties
that directory as a run starts (`fs.rmSync(auditDir, …)`, then `fs.mkdirSync`). Two legs of the
gauntlet launch that gate with no `--out=` (`Fizzygum/buildSystem/legs.js`): `script`, as its
last step, and `apihold`, as its first half. In this run `apihold` played from 00:25:10 to
00:25:56 (its log's last write, less its 46 s); the directory's birth time is 00:25:54; and the
`script` leg ended at 00:26:46 after a gate run of 0.84 min, which puts its gate's start at
that birth. The `script` leg's gate emptied the directory two seconds before the hold read it,
and the hold found 23 of its 30 buckets gone.

**Why here.** READ (`buildSystem/fg-commit-point.js`, `runPacked`): legs start longest first by
a hint file, and a leg with no hint is taken as the longest, ties in the order `legs.js` lists
them. The scratch `fg` ran under `FG_TMP`, whose hint file held no gauntlet line, so the order
was the list's: `static` (8 browsers), `dpr1` and `script` at once, `apihold` when `static`
ended, 3 min 44 s after the run began and 44 s before the `script` leg's gate step did. On a machine whose hint file
has a gauntlet in it `apihold` is ahead of `script` (2197 against 1486 browser-seconds in
`/tmp/fg-leg-work.json` on 2026-12-25), so it starts no later, and the two halves cannot meet.
So the collision needs a hint file with no gauntlet in it (the first gauntlet after `/tmp` is
cleared) and a `static` leg that ends within about a minute before the `script` leg's suite.

**What it says about this plan's edits.** Nothing: the gate, its directory and the legs' order
are untouched by them, the 30 tests the hold plays all passed in the run, and the hold itself
passed alone over all 125 calls. It is a fault of the harness, FILED as one line under
BACKLOG's "Tooling arc 2026-10-29 — residue" with its fix shape (give `apihold` an `--out=` of
its own, as the script twins have), and §9's trap 9 tells the executor how to read it if it
meets it.

---

## Appendix B. The code

`patches/u1-src.patch`, `u1-buildSystem.patch`, `u1-docs.patch`, `u1-tests.patch`,
`u2-src.patch` and `u2-buildSystem.patch` are the authority: unified diffs against `478650b1` /
`3de8fbfde3`, readable as text. This appendix says what each file's change IS, so a hunk that will not apply
can be made by hand, and gives the hand's members whole.

### B.1 `src/ActivePointerWdgt.coffee` (U1)

- The two fields (after `nonFloatDraggedWdgt: undefined`) become `nonFloatDragAnchor` and
  `previousNonFloatDragPoint`, each with the comment the patch gives it.
- `previousNonFloatDraggingPos = undefined` → `previousNonFloatDragPoint = undefined` in the two
  release branches of `processPointerUp` and in `processPointerCancel`.
- In `determineGrabs`, the booking: the 4A-2 comment and the mapped subtraction go;
  `@nonFloatDragAnchor = @_anchorOfADragBeginningAt pos` stays in their place, the old
  "if we ever will need to compensate for the grab/drag threshold" note kept above it.
- In `determineGrabs`, the step: the seven lines from `if @mouseButton` to the
  `nonFloatDragging?(…)` call become `@_stepNonFloatDragTo @_pointInDragPlane pos`. The comment
  about `bringToForeground` above them stays.
- After `determineGrabs`, before `nonFloatDragWdgtFarAwayToHere`, a banner comment and three
  members:

```coffee
  _pointInDragPlane: (screenPoint) ->
    control = @nonFloatDraggedWdgt
    plane = if control.dragPlane? then control.dragPlane() else control
    plane?.screenPointToMyPlane screenPoint

  _anchorOfADragBeginningAt: (screenPoint) ->
    point = @_pointInDragPlane screenPoint
    return undefined  unless point?
    control = @nonFloatDraggedWdgt
    if control.dragAnchorAt? then control.dragAnchorAt point else point.subtract control.position()

  _stepNonFloatDragTo: (point) ->
    return unless point? and @mouseButton
    travel = point.subtract @previousNonFloatDragPoint  if @previousNonFloatDragPoint?
    @previousNonFloatDragPoint = point
    @nonFloatDraggedWdgt.nonFloatDragging?(point, @nonFloatDragAnchor, travel)
```

- `nonFloatDragWdgtFarAwayToHere: (wdgtFarAway, point)`: its header comment rewritten; the two
  field names; `@determineGrabs pos, wdgtFarAway, mouseOverNew` and the comment above it become
  `@_stepNonFloatDragTo point` with a two-line comment. `mouseOverNew` is still built at the top:
  the `_dispatchEventsFollowingMouseMove` call at the end reads it. Nothing after the step
  changes.

`determineGrabs` keeps its three parameters and every other line.

### B.2 The seven handlers (U1)

Every one takes `(point, anchor, travel)`; a parameter a handler does not read is still named
so (the gates read a handler's parameters by position).

- **`src/HandleWdgt.coffee`**: a comment block above `nonFloatDragging` says the hand measures
  the drag and what `point.subtract anchor` is; in the body the first line stays
  (`@noteDragOfMyTargetBegins()  unless @_dragUnderWay`), and the 4A-2 comment and the
  `newPos = (@screenPointToMyPlane pos).subtract nonFloatDragPositionWithinWdgtAtStart` line after
  it become `newPos = point.subtract anchor`. The `switch @type` is untouched, the rotate arm with
  its raw-hand helper included.
- **`src/FrameGripWdgt.coffee`**: the head, and `travelled = point.distanceTo @_tapPressOrigin`;
  `super` is bare, so it passes the three on.
- **`src/basic-widgets/SliderButtonWdgt.coffee`**: the head; the 4A-2 comment goes;
  `@dragTargetPosition = point.subtract anchor`.
- **`src/PaletteWdgt.coffee`**: the head; the comment says the colour is the one a step ahead of
  the pointer; `return unless @_rememberColorPickedAt point.add (travel or new Point 0, 0)`.
- **`src/StackElementsSizeAdjustingWdgt.coffee`**: the head; `if !travel? then return`;
  `targetLeft = mainOf(point) - mainOf(anchor)` (the patch has the exact line; the mapping call
  inside it goes, nothing else).
- **`src/meta-tools/InspectorDividerWdgt.coffee`**: the class comment's paragraph on "one solve,
  two handlers" says one handler, asked by the hand and relayed to by the split button; the
  `_dragAnchor` field with its two transients lists goes; `nonFloatDragging` becomes

```coffee
  nonFloatDragging: (point, anchor, travel) ->
    return unless travel?
    sized = @sizeDraggedTo anchor, point
    sized?.cell._setStatedSizeDeferredSettle sized.size
```

  and the `endOfNonFloatDrag` override goes (the inherited one runs). `dragPlane`,
  `dragAnchorAt`, `sizeDraggedTo` and `sizeADragStates` keep their bodies; their comments say
  the hand asks the first two.
- **`src/meta-tools/SplitGripWdgt.coffee`**: the class comment says the button's drag IS the
  divider's; `_dragAnchor` and both transients lists go; `nonFloatDragging`'s body and the
  `endOfNonFloatDrag` override go; §3.5's three relays stand in their place.
  `sizeADragStates` stays.
- **`src/basic-widgets/SliderWdgt.coffee`**: one comment in `pressBegan` (the point it hands on
  is in its plane, which is its button's).

### B.3 Comments elsewhere that name the old contract (U1)

`src/basic-widgets/Widget.coffee` (the handles-on-an-island comment, which said the handler
maps the pointer), `src/meta-tools/InspectorRowViewportWdgt.coffee` and
`src/meta-tools/InspectorWdgt.coffee` (which named two handlers), `src/macros/MacroToolkit.coffee`
(one line near `_dragHandleByScript`). Comment text only.

### B.4 The gates (U1)

- **`buildSystem/lib/pointer-handlers.js`**: the header; the row
  `nonFloatDragging: { pos: 'plane' }`; `RAW_SCREEN_POS_HANDLERS` and its export gone; in
  `dispatchProblems`, a fourth read: the body of `_stepNonFloatDragTo: (<p>) ->` (to the next
  member at the same indent), every `.<m>?(<p>` in it, added to the set of handlers seen handed
  a plane position.
- **`buildSystem/check-plane-discipline.js`**: C2's header paragraph, its scan and its report
  lines gone; `C1_ESCALATED_POS` → `C_ESCALATED_POS` everywhere; the summary line counts
  escalated bodies only.
- **`buildSystem/lib/gate-advice.js`**: the row's key, and its sentence about a raw screen `pos`
  gone.
- **`buildSystem/check-plane-discipline-selftest.js`**: the C2 plant and its expectation gone;
  the control file's `nonFloatDragging` is `(point, anchor, travel) -> @bpAt = point.subtract anchor`.
- **`buildSystem/check-raw-pointer-reads-selftest.js`**: one more plant (the step dispatching the
  anchor first) with its expected line.
- **`buildSystem/check-layering.js`**: [O]'s comment only.
- **`buildSystem/check-layering-selftest.js`**: the plant line for
  `meta-tools/SplitGripWdgt.coffee` gone.
- **`buildSystem/check-complexity-ratchets.js`**: `ActivePointerWdgt`'s `ceiling: 101` with its
  dated reason appended to the comment that carries the earlier raises;
  `'ActivePointerWdgt#determineGrabs': 30`.

### B.5 U2

- The four `grabsToParentWhenDragged` overrides go, each with the comment that was only about
  it: `src/HandleWdgt.coffee`, `src/StackElementsSizeAdjustingWdgt.coffee`,
  `src/basic-widgets/SliderButtonWdgt.coffee`, `src/meta-tools/SplitGripWdgt.coffee`.
- `src/basic-widgets/Widget.coffee`, in `findFirstLooseWidget`, above `if @nonFloatDragging?`:

```coffee
    # a widget that takes drag steps in place (it defines nonFloatDragging: a handle, a slider's button, a
    # divider, a palette) is what a drag from it grabs, here and where the climb below reaches one: the climb
    # never passes it, so it is never asked grabsToParentWhenDragged and states none of its own
```

- `buildSystem/check-stinks.js`: `instanceof-type-test`'s `baseline: 58`, its dated note.

### B.6 The docs (U1, `u1-docs.patch`)

Six files, each edit woven into the sentence that was there:

- **`docs/architecture/input-and-gestures.md`**. The Facts bullet of "The widget-facing dispatch
  surface" names the pair with its contract, `nonFloatDragging(point, anchor, travel)` /
  `endOfNonFloatDrag()`, "a control's drag as the hand measures it"; nothing else of the bullet
  changes (a step is still a fact). "What a drag means": the opening sentence gains "as the
  measuring of a control's own is (a control's drag, below)"; after the table's "Pinned by"
  paragraph, one new paragraph, **"A control's drag."**: what a control is (it defines
  `nonFloatDragging` and does not detach when dragged), that the grab funnel hands it back
  before any holder is asked, the step and its three things, the two answers a control may give
  and who gives them, the drag begun away from the pointer, and the six tests that pin it.
- **`docs/architecture/transforms.md`** §7: after "hands every handler a plane-mapped `pos`
  **parameter**", a parenthesis: a drag's step is handed its point in the plane the dragged
  widget names for its drag.
- **`docs/architecture/widget-authoring-guidelines.md`** §9: the pair's signature, and that a
  control maps no pointer, keeps no anchor and may name `dragPlane` and `dragAnchorAt`.
- **`docs/architecture/lint-and-static-checks.md`**: row 27 says a drag's step is handed its
  point in the plane the dragged widget names, that the dispatch shapes read include the hand's
  step method, and the new blind spot (what that method is HANDED); row 28's "**C1)**" is
  "**C)**" and its "**C2)** …" clause is gone; the class table's "A, C1, C2" is "A, C"; "rule C1
  holds it" is "rule C holds it"; the [O] row names `HandleWdgt` and
  `StackElementsSizeAdjustingWdgt` (with its kind `InspectorDividerWdgt`) and says the split
  button hands its steps on and writes nothing.
- **`docs/architecture/layering-naming-convention.md`**: its [O] row, the same correction.
- **`docs/tooling/coalescing-measurement.md`**: the divider's handler alone takes the deferred
  path; its split button hands its drag's steps on to it.

---

## Appendix C. The new test

`new-test/SystemTest_macroTrackPressPagesTheSameInAnyPlane/` holds its two files, ready to copy
into `Fizzygum-tests/tests/`. Its references are captured by the executor (U1, step 6), on the
tree with U1 applied. Its `provenance` names this plan by the path it has once archived
(`docs/archive/control-drag-declared-meaning/…`), as the last arc's tests do, so the close edits
no test.

**What it does.** Four copies of one overflowing document (300×240, eight paragraphs), in two
pairs. Pair one: upright at (40,60), and the same turned 30° (so on an island). Pair two: each
inside an outer document (420×420), one outer at rest, the other scrolled by 40. It presses each
vertical bar's track at the same place (half across, 60% along), with the suite's own verb
`clickOnSliderTrackAtFraction_InputEvents`, and compares where the documents are PAGED to.

**Its premises and claims** (each printed PASS or FAIL):

| | text | on today's product | after U1 |
|---|---|---|---|
| premise | the turned document stands on an island | PASS | PASS |
| premise | one outer document is at rest and the other scrolled | PASS | PASS |
| premise | no document is paged before its press | PASS | PASS |
| premise | the documents of each pair scroll over the same range | PASS | PASS |
| claim | the upright press paged its document | PASS | PASS |
| claim | the turned document is paged to where the upright one is (within a hundredth of its range) | **FAIL** | PASS |
| claim | the press inside the document at rest paged its inner document | PASS | PASS |
| claim | the inner document of the scrolled one is paged exactly where the other is | **FAIL** | PASS |
| claim | the presses left the outer documents where they were | PASS | PASS |

The turned pair is compared within a hundredth of the range, not exactly: the turned press
point has fractional screen coordinates. The nested pair is compared exactly: its planes differ
by a whole-pixel translation.

**The references the scratch copy captured** (raw-pixel data hashes, from
`prototype/results/new-test-capture.txt`; U1 step 6 compares):

| pointer | dpr | data hash |
|---|---|---|
| mouse | 1 | `2a8828f53f841f02ad6b5e246155a13042ca64de22b25da5297a5db246fa1991` |
| mouse | 2 | `537c18d7d4b059bbb10fa0dc9278e5988e5817953252ecde94baf5f4e894ea23` |
| finger | 1 | `d6da75cae957bebf710d8f87fc775ced3af6195b2a6a0580285bf289b79de592` |
| finger | 2 | `27fb2bf33545658d88f62660a25b4223eb01b120b31324ea54a90cd1d877baba` |

**What each picture must show** (LOOKED AT in the scratch copy, both pointers at dpr 1): four
documents; the turned one paged to the same paragraph as the upright one beside it; the two
nested ones paged to the same paragraph as each other; each bar's button about 60% down its
track. Under the mouse the bar pressed last is drawn fat (the pointer rests on it) and the
others thin; under the finger all four are thin. Any document left at its top, or a button at
the track's end, is the defect.

**It leaves the world as it found it**: everything it builds stands in the world's tree and it
orphans nothing, so the next reset takes it all. Proven with a follower on both pointers (U1,
step 8): zero `WORLD_INVENTORY_` lines.

---

## Appendix D. Start prompt for the executing session

```
Execute the plan
Fizzygum/docs/plans/control-drag-declared-meaning/control-drag-declared-meaning-plan.md,
cold and unattended. Workspace: /Users/davidedellacasa/code/Fizzygum-all (three sibling git
repositories: Fizzygum, Fizzygum-tests, Fizzygum-builds). You have no context but the files.
Nobody is there to answer a question: where the plan says stop and report, write the report
and stop.

FIRST
1. Read /Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md, Fizzygum/CLAUDE.md and
   Fizzygum-tests/CLAUDE.md. Their rules bind you.
2. Read the plan whole. Its §0.5 is your protocol. Its §6 is empty on purpose: no decision
   waits for the owner, and the choices the plan made are listed under the table.
3. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. Expect clean repositories at or
   after Fizzygum 478650b1 and Fizzygum-tests 3de8fbfde3 (the plan's own directory and its
   lines in docs/BACKLOG.md and docs/plans/unification-survey-plan.md may be uncommitted in
   Fizzygum: commit exactly those first, alone, as
   "Docs: the plan for a control's drag as the hand's fifth declared meaning"). If the source
   moved since, a patch may not apply: the plan's §7 says what to do, and names are the
   authority, not line numbers.

THEN execute §7's units U0 to U3 in order. One unit is one commit in each repository it
touches. U1 and U2 each close on a green `fg presuite`; U3, docs only, on the arc's one
green `fg gauntlet` and a green `fg doc-narration`. Launch each long run in the background
with a log, never piped, never polled in a loop. Apply the patches in the plan's `patches/`
directory (`git apply --check` first), then READ what you applied against Appendix B. LOOK
at every new picture.

GRANTS (the owner's, for this run)
1. COMMIT each unit when its gate is green, without asking (U1 and U2: `fg presuite`; U3:
   `fg gauntlet` and `fg doc-narration`): `git commit -F <file>`, on master, the plan's
   suggested message or a truer one, your own trailers. NEVER PUSH.
2. One dated raise of ActivePointerWdgt's method ceiling, 98 to 101, in
   buildSystem/check-complexity-ratchets.js, its reason beside the number as the patch
   words it (the standing ruling of 2026-11-16). The record of determineGrabs goes to the
   number the gate measures (30 on 478650b1). The instanceof-type-test baseline goes 59 to
   58 in U2. No other ceiling, record or baseline moves; if a gate asks for one, stop and
   report.
3. Gate rule C2 of check-plane-discipline is deleted and C1 becomes C, as the patch does.
   No other gate rule is weakened, exempted or marker-silenced.
4. References: capture the new test's, on both pointers at dpr 1 and 2, and compare their
   data hashes with Appendix C. NO existing reference is recaptured: an existing picture
   that moves, or an existing test that fails, is a finding. Stop and report it.
5. Six existing tests' PROSE is corrected as u1-tests.patch does. No existing test's
   macro or claim changes.
6. Docs are part of the units: the comments the patches carry, U1's docs patch, U3's
   BACKLOG, ledger and survey edits, the archive move, and the memory note the close
   updates.

LIMITS
- Never push. Never `git stash`. Never edit Fizzygum-builds. Never aim a recursive delete
  at Fizzygum-builds/latest/js/tests. Never edit a source, a test or a gate while a build,
  a suite or a gauntlet runs.
- Build what the plan designs and nothing of its §10 (rejected) or §11 (filed).
- Two fix shapes failing for one fault: stop and report, do not try a third.
- A `fg presuite` or `fg gauntlet` that fails on something this plan did not touch (a
  machine hog, a browser that did not launch, a leg failing alone on an unrelated test):
  read CLAUDE.md's "Long ops" section, run `fg killz`, run it once more. A second failure of
  the same thing is a finding: stop and report.

AT THE END (U3): the four audits by test name, BACKLOG and the survey, `fg doc-narration`,
ONE `fg gauntlet`, then the close as U3's step 6 words it (the archive move, the memory
note, its commit), and no push. Your final report is the arc's review: the commits of each
repository, the gauntlet's verdict line, what the plan did not foresee (also written as the
plan's "As built" section), and anything you stopped on.
```
