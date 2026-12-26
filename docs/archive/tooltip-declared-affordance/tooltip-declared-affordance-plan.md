# The tooltip is a declared, reconciled affordance

> **ARCHIVED 2026-12-26 — COMPLETE, closed on one green gauntlet, 34 legs of 34.** UA to U3 in one unattended
> session on Opus: this plan committed (Fizzygum `5000d7f4`), UA (Fizzygum-tests `c8d638f819`), U1 (Fizzygum
> `f3bafb6a`, Fizzygum-tests `bb8a436cb1`), U2 (Fizzygum `520e39a6`, Fizzygum-tests `ab7ebce6cf`), then this close.
> The living rules are `docs/architecture/input-and-gestures.md` ("The tooltip: what a rest earns"), `layout.md` (the
> cycle's reconcilers) and, for UA, Fizzygum-tests `DETERMINISM.md` §3r. What the plan did not foresee is under
> "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(112s) dpr1:PASS(455s) script:PASS(411s) apihold:PASS(450s) dpr2:PASS(536s) webkit:PASS(582s) apps:PASS(129s) parts:PASS(108s) menusweep:PASS(36s) pinsweep:PASS(13s) graph:PASS(18s) selftests:PASS(1897s) paint:PASS(527s) tiernaming:PASS(538s) settle:PASS(1015s) capstone:PASS(532s) refs:PASS(166s) revisits:PASS(530s) census:PASS(15s) serialization:PASS(172s) storage:PASS(528s) islandtruth:PASS(467s) vmtruth:PASS(501s) finger:PASS(711s) dpr2-script:PASS(379s) webkit-script:PASS(575s) paint-script:PASS(405s) tiernaming-script:PASS(393s) settle-script:PASS(977s) capstone-script:PASS(330s) revisits-script:PASS(367s) storage-script:PASS(402s) islandtruth-script:PASS(368s) vmtruth-script:PASS(357s) total=3722s (2026-12-26 02:00:34)`

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-25 on Fizzygum `4acde8a8` and Fizzygum-tests `d59fbabca9` (three clean
repositories, the build fresh, 672 SystemTests, the last gauntlet green at 34 of 34 legs). No
source, test or gate of the working trees was changed to write it. What it claims was measured
twice: first on today's build, through page plants and a probe of the product page
(`prototype/`), then on the plan's own edits, applied to a scratch copy of both repositories and
taken through the build, every static gate, the suite on every axis a leg plays and at normal
speed, a green presuite and two gauntlets (§5, Appendix A): the first met a fault of the paint audit
that is not this arc's, which the plan mends as its first unit (§5.9); the second, with that unit
in, ended green at 34 legs of 34. Those edits are beside this file as patches
(`patches/`), with the one new test (`new-test/`).

**NO DECISION IS OPEN**, on purpose: every choice this plan makes is settled by a measurement,
by the code as read, or by a standing ruling of the owner's, and §6 lists each choice with what
settles it. The owner asked for an arc that runs unattended.

**MANDATE.** Remove the second mechanism, do not soften it. Everything else that floats by the
pointer (the charging ring, the drag's label, the lock badge, a tool's preview) is DECLARED by the
hand from what it holds and RECONCILED by the world once a cycle. The tooltip alone is called up
and taken down: a countdown started as the pointer enters a widget, a browser timer kept in a
class-level set, a list of open tips the world destroys on request from ten call sites, a type
test in the one place a widget joins the world, and a fork on "a test is playing" that hands the
suite a different path from a person's. After this arc a widget states its words
(`toolTipMessage`, as today) and nothing else is said anywhere: the hand declares the tip its
rest has earned, the world shows what is declared. The timer, the set, the list, the ten calls,
the type test and the fork go. Three things a person can meet are fixed by construction and
pinned by a test: a tooltip that comes up after a finger's tap with no finger there, a window
raised over a showing tooltip, and a tooltip left behind by a widget that moves under a still
pointer (§0.3).

The unit after it is the unification survey's §2, a rider: a surface is asked "do you keep what
arrives, or take its picture" under two names, and a drawing answers both the same. One name
stays (25 small edits in 14 files, no picture moved).

The FIRST unit, UA, is of neither section. The proving of this plan met a fault of the test
harness: the paint audit read a test's end before its letters were in (§5.9). The fault is
today's, and by chance it fails the one gauntlet this arc closes on. UA mends it in the tests
repository alone, and nothing in the other units depends on it.

ONE THING A PERSON CAN FEEL CHANGES ON PURPOSE (§0.3, §3.5): the half second is counted from the
pointer's last MOVE on the widget, not from its arrival. A pointer that stops as it arrives, which
is what a person does to read a tip, meets no difference. One that keeps moving about within a
large widget is shown the tip half a second after it stops, where today it comes while the
pointer is still moving. A measurement settles it: counted from arrival, a tip depends on how long
a walk lasts, and one suite test then shows a tip at normal playback speed and none at the speed
the suite runs at (§5.4), which the suite's standing rule forbids (Fizzygum-tests `DETERMINISM.md`:
a reference passes at every speed).

What is NOT built, each with its reason in §10 and §11: a plate under the drag's label and the
pin-out labels (a change of LOOK, the owner's to rule), and any tooltip for a finger.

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
orient, `fg presuite` (~6 min) to close a commit, `fg gauntlet` (~55 min) to close the arc. Read
`Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` before anything
else: their rules bind this plan.

### 0.2 The arcs this follows

- **The unification survey** (`docs/plans/unification-survey-plan.md`, 2026-12-22) asks where one
  concept is answered by two mechanisms. This plan is its §4, with its §2 as the last unit. Its
  §1 (undo of made widgets, of moves and resizes) and §9 (a control's drag) are done and
  archived; §9's plan, `docs/archive/control-drag-declared-meaning/control-drag-declared-meaning-plan.md`,
  is this plan's model in shape and in method.
- **The affordances the tooltip joins.** The drag's ring, label and badge
  (`WorldWdgt.addDragAffordanceWidgets`, `docs/archive/` drag-embed plans), the pin-out labels
  (`PinoutsOverlay.reconcile`) and a held tool's feedback (`WorldWdgt.reconcileToolFeedback`, the
  marks-as-widgets arc, `docs/archive/marks-as-widgets/`) are each a world child marked
  `_ephemeralOverlay`, made, placed and destroyed by one reconciler from one declaration, once a
  cycle, before paint. `docs/architecture/layout.md` (the cycle's phase (d)) and
  `docs/architecture/serialization-duplication-reference.md` (what an ephemeral is left out of)
  are their living description.
- **The hand's clock.** A press-and-hold and a drag's dwell are decided on EVENT time through
  `ActivePointerWdgt._holdDecisionTime` (`docs/architecture/input-and-gestures.md`), so a replay
  decides at the same event however its cycles fall. The tooltip's wait joins them.
- **No pointer rests before the first touch** (`ActivePointerWdgt._pointerIsAbsent`,
  Fizzygum-tests `DETERMINISM.md` §3n and after): a finger that lifted is over nothing. This plan
  leans on it: it is why a finger needs no rule of its own here.

### 0.3 What a person sees today, and after (MEASURED, `prototype/results/person-*.txt`)

`prototype/person-scenario.js` boots the product page (`index-sw.html`: no harness, the real
clock, the browser's own pointer events), builds a window and then a rectangle that carries a
`toolTipMessage`, and reads the tips on the desktop after each act. On today's build and on the
scratch copy's:

| # | a person does | today | after this arc |
|---|---|---|---|
| 1 | a mouse comes onto the widget; read 150 ms later | none | none |
| 2 | ...and stays, never moving again; read at 1 s | the tip, 8 px left of the widget's top right corner, its bottom on the widget's top | the same tip in the same place |
| 3 | a program moves the widget 20,−10 under the still pointer | the tip stays where it opened, now 28 px left of the corner and 10 below it | the tip follows: 8 px left, on the top |
| 4 | a window is raised while the tip shows | the window comes OVER the tip | the tip stays over the window |
| 5 | a click on the widget, the pointer staying; read 1 s later | none | none |
| 6 | a button pressed beside the widget and held 1 s over it | the tip shows | none |
| 7 | that button released over the widget; read 1 s later | none | none |
| 8 | a finger taps the widget; read 1.15 s later, the finger gone | **the tip shows, with no finger there**, until the next press | none |
| 9 | a mouse keeps moving about within the widget for 0.9 s, never 0.1 s at one place | the tip (it came half a second after the pointer came on) | none |
| 10 | ...then stops; read 0.7 s later | the tip | the tip |
| 11 | the tip showing, the pointer moves again within the widget | the tip stays | the tip stays |
| 12 | a carrier inside a carrier: the pointer walks off the inner one, still on the outer; read 1 s later | none | the outer one's tip |

Rows 3, 4 and 8 are defects. Row 4 is filed (`docs/BACKLOG.md`: "raising a window puts it over a
tooltip that is showing"), and so is row 8 ("Under a finger a tooltip comes up after a tap").
Row 6 is a change of behaviour this plan makes on purpose (§3.2, §4): a tip names what a press
here would do, and a pointer that is already pressing, or carrying something to its drop, is
told nothing. It is also what moves four of the six pictures this arc recaptures (§5.3).
Row 9 is the other change made on purpose (§3.5): the half second is counted from the pointer's
last move, so a pointer that never stops is shown nothing, and rows 10 and 11 are what stays of
today around it. Row 12 follows from the host being the innermost carrier under the pointer at
every dispatch (§3.2): today a tip is started only for a widget the pointer ENTERS, and walking
off an inner carrier enters nothing. No test of the suite ever holds a pointer over two nested
carriers (§5.8, measured).

What does not change: where a tip stands, how it looks, the half second it waits, that it stays
while the pointer moves within its widget, and that a click is never followed by the tip of what
was clicked. 25 pictures in 15 tests hold a tooltip today and hold the same one, byte for byte,
after (§5.2).

### 0.4 Ten reframes (each is where a first reading goes wrong)

1. **A tooltip is not raised by a call.** After this arc no code anywhere says "show a tip" or
   "take the tips down". A test that wants one RESTS the pointer; a program that wants none does
   nothing. If you find yourself adding a call that makes or destroys a `ToolTipWdgt` outside
   `WorldWdgt.reconcileToolTip`, the design has been left.
2. **Today the suite does not run the path a person gets.** While a test plays, a tip is made at
   the instant the pointer ENTERS a widget (`ToolTipWdgt.createInAWhileIfHandStillContainedInWidget`
   forks on `aTestIsPlaying()`); a person gets it 500 ms later from a `setTimeout`. So every
   tooltip in a reference picture today is there because a pointer passed, not because it
   rested. After this arc one path serves both, and a test asks for a tip as a person does.
3. **So 15 tests gain a rest, and that is the plan working, not churn.** Where a picture holds a
   tip today, its macro now says so: `@restPointer_InputEvents()` before the shot. The pictures
   do not move (§5.2). Where a tip was incidental and the pointer was carrying something, the
   picture loses it (four pictures, §5.3).
4. **The wait is on EVENT time, and while a test plays only an event decides.** A `yield 600`
   raises nothing: no event, no decision (`_holdDecisionTime`). That is the hold's rule, reused,
   and it is why a replay shows a tip at the same event however its cycles fall. Off the harness
   the per-cycle check reads the clock too, so a pointer resting perfectly still is served
   (§0.3 row 2 is that path, measured).
5. **A press does not end the stay: it SPENDS it.** The stay is kept through a press, marked
   spent, so that a button released where it was pressed shows no tip 500 ms later. A stay ends
   only when the pointer is over another carrier, or none.
6. **A finger needs no rule.** Its stroke is a press (no tip while a button is held) and when it
   lifts the hand's over-list is emptied and stays empty (`_dissolveHoverStateOfTouchStroke`,
   `_pointerIsAbsent`). There is no `pointerCanRest` test in the tooltip's code and none is
   wanted.
7. **The tip is the world's overlay, and it still casts a shadow.** Overlays cast none
   (`Widget.castsShadow: -> !@isEphemeral()`); the tip is the one overlay that is a thing lying
   on the desktop, and says so (`ToolTipWdgt.castsShadow: -> true`). Without that line every
   picture holding a tip moves.
8. **`isEphemeral()` excuses the tip from the hit test, not its children.** A pointer over the
   tip's WORDS met the text inside it until the tip said its children are a picture
   (`_showsChildAsAPicture`, the answer a desktop icon gives for its glyph). The new test found
   this; it is in the patch.
9. **Two inspector pictures move for a reason that has nothing to do with tooltips.**
   `Widget` loses one method (`startCountdownForBubbleHelp`), so a rectangle's inherited member
   list is one row shorter, and a row the toolkit scrolls into view by dragging the list's thumb
   comes to rest one row away (§5.3). Expected, listed, and no other picture may move.
10. **The wait runs from the pointer's last MOVE, and a walk's first sample is a move at the place
   the pointer stands.** No walk raises a tip, at any playback speed: every sample of it is at
   another pixel (`MacroToolkit._sampleMovePath` drops a sample that is not), so each restarts
   the wait. But `yield 600` on a carrier followed by a walk IS a rest: the walk's first sample
   proves the pointer stood there 600 ms of event time, and the tip it earns stands until the
   walk leaves the widget. That is the rule working, the same at every speed (a `yield N` is
   never scaled), and `src/macros/MACRO-PATTERNS.md` says so to a test's author.

### 0.5 Vocabulary (used the same way throughout)

- **carrier**: a widget whose `toolTipMessage` is set (58 files of `src` name the field).
- **host**: the carrier a rest here would show the tip of: the innermost carrier under the
  pointer (`ActivePointerWdgt._toolTipHostInReach`).
- **stay**: the pointer's time on one host, `{host, restingAt, restingSince, rested, spent}`
  (`_toolTipStay`).
- **rested**: the pointer, free, has stood at one place of its host for the tip's delay, counted
  from its last move. A stay that has rested keeps its tip wherever in the host the pointer then
  moves.
- **spent**: a press or a release happened during the stay; it shows no tip again.
- **free**: the pointer holds no button and carries nothing.
- **declared**: `world.toolTipDeclared`, `{host, contents}` or `undefined`: what the hand says
  should show, rewritten at every dispatch of the pointer's position.
- **the tip**: `world.toolTipWdgt`, the one `ToolTipWdgt` the world's reconciler keeps equal to
  what is declared.
- **a rest**: in a macro, `@restPointer_InputEvents()`: a move to the place the pointer already
  stands, stamped past the tip's delay.
- **dispatch**: `ActivePointerWdgt._dispatchEventsFollowingMouseMove`, run for every drained
  move and once a cycle by the hover re-sync
  (`reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges`).

---

## 0.5 Cold-execution protocol

1. Read the three CLAUDE.md files, then this plan whole, then
   `docs/architecture/input-and-gestures.md` ("Touch hover dissolution and the pointer-absence
   state", and the press-and-hold's clock), `docs/architecture/layout.md` (the cycle's phases)
   and `Fizzygum/src/macros/CLAUDE.md` ("Drive mode").
2. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. Expect Fizzygum at `4acde8a8` and
   Fizzygum-tests at `d59fbabca9`, or later, and clean but for this plan's own files in Fizzygum
   (its directory, `docs/BACKLOG.md`, `docs/plans/unification-survey-plan.md`), which the start
   prompt has you commit first. If either repository moved, the patches may not apply: §7 says
   what to do then. **Names are the authority, line numbers drift.**
3. §6 holds no open decision: nothing waits for the owner. A question this plan does not answer is the owner's
   all the same: stop and report, do not pick.
4. Execute the units of §7 in order: UA, U0 (no commit), U1, U2, U3. One unit is one commit in
   each repository it touches. UA, U1 and U2 each close on a green `fg presuite`, run in the
   background with its log, never piped; U3, which changes docs only, closes on the arc's one
   green `fg gauntlet` and a green `fg doc-narration`. **This plan's start prompt grants each
   commit on that green gate without asking; it grants no push** (Appendix D).
   `git commit -F <file>`; never `git stash`.
5. LOOK at every new or changed picture, a passing test's too. U1 recaptures six pictures, named
   in §5.3 with the hash each must come out with, and adds one test with one picture (§5.5, its
   four references' hashes). No other picture is expected to move. One that does is a finding: stop and report it, capture nothing.
6. Stop and report, without a third attempt, when two fix shapes for the same fault have failed:
   the model is wrong, not the fix.

---

## 1. The mechanism today (exact state; grep each name fresh)

Line numbers are of Fizzygum `4acde8a8`. They drift; the names do not.

### 1.1 What a widget states: `toolTipMessage`

READ: `Widget.toolTipMessage` (`src/basic-widgets/Widget.coffee:261`, `undefined` by default) is
the whole of what a widget says: the words. A subclass declares a value, or a constructor reads
one (`ButtonWdgt` reads `opts.toolTip`, guarded). MEASURED: 58 files of `src` name the field, in
57 assignments outside comments, every one a string
(`grep -rn 'toolTipMessage\s*[=:]' Fizzygum/src --include='*.coffee'`). This plan changes none of
them. It is already a declaration; what surrounds it is not.

### 1.2 How a tip comes up: a countdown at the pointer's entry

READ, in `src/ActivePointerWdgt.coffee` and `src/ToolTipWdgt.coffee`:

- `ActivePointerWdgt._dispatchEventsFollowingMouseMove` (`:2476`) replaces the hand's over-list
  (`mouseOverList`: every widget from the root to the one the pointer is on). For each JOINER
  that carries a message it calls `newWdgt.startCountdownForBubbleHelp newWdgt.toolTipMessage`
  (`:2538`).
- `Widget.startCountdownForBubbleHelp` (`Widget.coffee:434`) is one line:
  `ToolTipWdgt.createInAWhileIfHandStillContainedInWidget @, contents`.
- `ToolTipWdgt.createInAWhileIfHandStillContainedInWidget` (`ToolTipWdgt.coffee:68`) **forks on
  `aTestIsPlaying()`**. While a test plays it makes the tip at once. Otherwise it starts
  `setTimeout … 500` and keeps the timer's id in the class-level set `ToolTipWdgt.ongoingTimeouts`
  (`:25`).
- Either way `createBubbleHelpIfHandStillOnWidget` (`:50`) makes the tip only if the widget is
  still in the world and its box contains the hand's position, and opens it with `openAt`
  (`:81`): the tip builds its children, stands 8 px left of the point and its own height above
  it, is kept across its raiser's parent where the parent asks
  (`_keepWithinTheSpanOfMyInvokersParent`, `:100`) and within the world, is added to the world,
  given a shadow, and then calls `world.destroyToolTips()` and adds itself to
  `world.toolTipsList`.

So the wait runs from the pointer's ENTRY, whatever the pointer does next inside the widget; no
button and no carried payload stops it; and nothing but the box test at the timer's end ties the
tip to the pointer.

### 1.3 How a tip goes down: ten calls

MEASURED (`grep -rn 'destroyToolTips' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`):
`world.destroyToolTips()` (`WorldWdgt.coffee:3092`: it destroys every member of `toolTipsList`)
is called from ten sites.

| site | when |
|---|---|
| `ActivePointerWdgt._dispatchEventsFollowingMouseMove` `:2493` | a LEAVER of the over-list carries a message |
| `ActivePointerWdgt._dissolveHoverStateOfTouchStroke` `:1438` | a finger lifted off a carrier |
| `ActivePointerWdgt.processPointerDown` `:1709` | every press |
| `ActivePointerWdgt.processPointerUp` `:1810` | every release |
| `ActivePointerWdgt.processDoubleClick` `:2089`, `processTripleClick` `:2098` | reached only from `processPointerUp`, after its own call |
| `MacroToolkit._whatAPressDoesAt` `:454`, `_whatAReleaseDoesFirst` `:463`, `_dropByScript` `:1891` | script drive mode, standing in for a press and a release |
| `ToolTipWdgt.openAt` `:90` | a tip opening takes every other down |

And the tips not yet born are cancelled from one more place: READ, `Widget._addNoSettle`
(`Widget.coffee:4290`) cancels every pending timer whenever anything that is not a `ToolTipWdgt`
and not an ephemeral joins the world, "so a tooltip doesn't pop over what the button just
opened". That is the tree's one `instanceof ToolTipWdgt`.

### 1.4 What a teardown owes it

READ: `WorldWdgt._teardownWorldStructureNoSettle` (`WorldWdgt.coffee:3680`) clears `toolTipsList`
(`:3763`) and calls `ToolTipWdgt.cancelAllScheduledToolTips()` (`:3771`). The second is the
teardown's one line of obligation (B) that exists for a widget class: the timers live in a
class-level set that outlives every world the page builds (`Fizzygum/CLAUDE.md`, "ONE world
teardown, two callers, TWO obligations").

### 1.5 The mechanism the tip does not use

READ, `WorldWdgt.doOneCycle` (`WorldWdgt.coffee:2673`): after `recalculateLayouts()` the world
re-syncs the hover against settled geometry
(`@hand.reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges()`, `:2755`), then runs
five reconcilers (`:2772` to `:2776`) and paints (`:2779`):

```
@pinouts?.reconcile()                 # the pin-out labels
@_deriveHighlightRecords()
@_updateEditorSelectionOverlay()
@addDragAffordanceWidgets()           # the charging ring, the drag's label, the lock badge
@reconcileToolFeedback()              # a held tool's outline, cursor or slot
```

The last is the nearest precedent. READ: the hand writes `world.toolFeedbackDeclared` at every
dispatch (`ActivePointerWdgt._showTheToolInReach`, `:1649`: the last thing
`_dispatchEventsFollowingMouseMove` does before the drag-embed dwell), and
`WorldWdgt.reconcileToolFeedback` (`:2039`) makes, places and destroys the one
`toolFeedbackWdgt` from it. Nothing else touches either slot but the teardown, which clears both.

Each of these overlays is an EPHEMERAL (`Widget.isEphemeral`, `Widget.coffee:3200`: it reads the
flag `_ephemeralOverlay`, a class-level `true` on `ToolFeedbackWdgt` and `DragChargingRingWdgt`,
set on the instance by its reconciler for the drag's label and badge, `WorldWdgt.coffee:1999` and
`:2012`, and for a pin-out label). An ephemeral is, in one place each:

| what | where |
|---|---|
| no pointer lands on it | `Widget.isPointerTargetAt` (`:519`), the conjunct `not @isEphemeral()` |
| it casts no shadow | `Widget.castsShadow: -> !@isEphemeral()` (`:3219`) |
| no copy and no save holds it | `Widget.isLeftOutOfCopiesAndSaves: -> @isEphemeral()` (`:3211`) |
| a raised window stays under it | `Widget._bandAboveMe` (`:5125`) counts ephemerals and transient pop-ups above |

A tooltip is none of these today, which is the whole of BACKLOG's "raising a window puts it over
a tooltip that is showing", and of row 4 of §0.3.

### 1.6 The hand's clock

READ, `ActivePointerWdgt._holdDecisionTime` (`:1176`): the time a hold is decided against. At a
drained event, or whenever a test plays, it is `WorldWdgt.timeOfEventBeingProcessed`, the time of
the last event processed, and nothing else. Off the harness, at the per-cycle check, it is the
world's input clock (`world.inputClockNow()`), bounded below by that event time and above by the
next event still queued. So a replay decides at the same event however its cycles fall, and a
person holding perfectly still is still served. `PreferencesAndSettings` holds the windows
(`pressAndHoldMs: 500`, `dwellToArmMs: 450`).

READ, `MacroToolkit.syntheticEventsTouchHold_InputEvents` (`src/macros/MacroToolkit.coffee:1448`):
a test's hold is a press followed by an event stamped `pressAndHoldMs +
MacroToolkit.holdWindowMarginMs` (60, `:198`) later in NON-scaled time
(`_queueInputEvent event, true`, `:598`): a recognition window the speed lever must not compress.

### 1.7 The gates this plan meets

Each is named with what it will say of the plan's edits and how the patch answers it. All were
MEASURED green on the scratch copy (§5.4).

| gate | meets | answer in the patch |
|---|---|---|
| complexity ratchets (`buildSystem/check-complexity-ratchets.js`), methods per class | `ActivePointerWdgt` gains four members: 102 → 106. `Widget` loses one: 423 → 422 | the ceiling raised with its dated reason (the standing ruling of 2026-11-16), the other lowered |
| stinks (`buildSystem/check-stinks.js`) | `timer` 4 → 3; `instanceof-type-test` 58 → 57 | both baselines tightened, each with its dated note |
| call separation (public and private) | `spendToolTipStay` is called by the toolkit, `reconcileToolTip` and `showsWhatIsDeclared`, `openByMyRaiser`, `standByMyRaiser` across objects | those five are public by name; every other new member is `_`-private and called on `@` only |
| dead methods, unresolved sends | ten removed names | no caller is left in `src`, the harness, the rigs or a macro (§7 U1 step 2's grep) |
| aim census (`Fizzygum-tests/scripts/aim-census.js`, run by the build) | a new toolkit verb must be classified | `restPointer_InputEvents: 'rest'`, a new at-pointer kind |
| the serialization rig's teardown hygiene (`serialization-roundtrip-headless.js`) | its fixture opened a tip with `openAt` to fill `toolTipsList` | the fixture declares a tip and runs the real reconciler; `world.toolTipWdgt` is then a slot the teardown must clear |
| the boot smoke's round trip (`smoke-boot-headless.js`) and its bite-proof | its fixture opened a tip with `openAt` so that the scan had a collection to find | the fixture pops the desktop's context menu instead (the world keeps open pop-ups in sets), and the proof plants `WorldWdgt.prototype.buildContextMenu`, the desktop's menu alone (a plant on a menu's `popUpAtHand` would also stop the menu the still finger's hold opens) |
| doc narration (`fg doc-narration`) | `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` stand AT their byte ceilings | the one edit to `Fizzygum/CLAUDE.md` shortens it, 35692 → 35643 bytes, and the patch banks that as its ceiling (`buildSystem/check-doc-narration-baseline.json`), which is what the gate asks for when a file shrinks; `Fizzygum-tests/CLAUDE.md` is not touched |

### 1.8 Which tests hold a tooltip today (MEASURED, `prototype/results/census-no-tips-*.txt`)

`prototype/plant-no-tips.js` turns `ToolTipWdgt.createInAWhileIfHandStillContainedInWidget` into
a no-op on today's build, so the tests that fail under it are exactly the tests in which a tip is
in a picture or is read by a claim.

- **Mouse, dpr 1: 21 of 672 fail.** 19 hold a tip in a picture (29 pictures), 2 read one by a
  claim alone (`macroNoPointerRestsBeforeTheFirstTouch`,
  `macroDimmedToolCellStaysDarkUnderThePointer`).
- **Finger, dpr 1: 4 of 653 fail**: `macroADockPreviewLiesInItsHost`,
  `macroDockPreviewIsTheBandItMakes`, `macroSecondBandJoinsItsSide`,
  `macroToolbarDocksAtTheDepthItFloatsAt`. In each the hand CARRIES a toolbar with no button
  held (a carry begun by a program), and the tip is of a control the carried toolbar passes
  over. These are the four pictures §5.3 recaptures.

The 19, by what this plan does to them (§5.2, §5.3): 15 gain a rest and keep every picture;
4 (the finger's four) lose a tip that was never their subject.

---

## 2. Why it is shaped this way

READ, in the code and its comments:

- **The tip predates the reconcilers.** It is Morphic's "bubble help": a morph that pops up
  after a timer and is swept away by the next click. `toolTipsList`'s own comment still says
  "the widgets to be deleted upon the next mouse click, or whenever another temporary Widget
  decides that it needs to remove them". The per-cycle reconcilers came later, one arc at a time
  (the pin-outs, the drag-embed affordances, a tool's feedback), each for a new thing; nothing
  sent them back for the old one.
- **The timer is why the tests fork.** A `setTimeout` is real time, and the suite's pictures may
  not depend on real time (`Fizzygum-tests/DETERMINISM.md`, bug-class B). The fork made a
  playing test deterministic by removing the wait altogether, which also removed the thing a
  test could have checked: that a tip comes of a REST. The hold and the dwell solved the same
  problem the other way, by counting on event time; they are newer than the tip.
- **Each of the ten calls answers one way a tip went wrong.** The press and the release: a tip
  must not survive a click. The leaver: a tip must not outlive the hover. The finger's lift: a
  finger does not hover. The opening tip: there is one tip. The add-to-world hook: a tip must
  not come up over what the click opened. The teardown's two lines: a tip, born or pending, must
  not outlive its world. Each is right, and each is a place to forget the next time a tip can go
  wrong, which is how the two filed defects got through: nothing told the raise about the tip,
  and nothing cancels a countdown whose finger left without its press opening anything.

So the shape is a history, not a design, and nothing in it resists the move: the declaration
(`toolTipMessage`), the reconcilers' station and the hand's clock all exist.

---

## 3. The design

The code is Appendix B and the patches; this section is what it does and why each piece is the
size it is.

### 3.1 A widget states its words, and that is all it does

`toolTipMessage` stays exactly as it is, on every carrier. `Widget.startCountdownForBubbleHelp`
goes: a widget no longer starts anything.

### 3.2 The hand declares: one seat, six rules

The hand keeps one new fact, the STAY (`_toolTipStay`:
`{host, restingAt, restingSince, rested, spent}` or `undefined`), and
one new private method, `_declareToolTip atDrainedEvent`, called as the last-but-one act of every
dispatch (`_dispatchEventsFollowingMouseMove`, right after `_showTheToolInReach`, which declares
a held tool's feedback from the same seat for the same reason). It writes
`world.toolTipDeclared`, and it is the only place that decides when a tip shows.

| rule | in the code | why |
|---|---|---|
| **The host** is the innermost carrier in the over-list | `_toolTipHostInReach`: the last carrier of `mouseOverList`, which climbs from the root to the widget hit | what today's last-opened tip was: a tip opening takes the others down, and the innermost joiner opens last |
| **A new host is a new stay**, begun at this dispatch's decision time | `unless host is @_toolTipStay?.host` | a tip is of one widget; walking onto another starts the wait again. So does another carrier coming under a pointer that stands still (a switch's other face after its click, a window dropped under the pointer): the per-cycle re-sync is a dispatch too |
| **A tip comes of a REST**: the stay has rested once the pointer, free, has stood at ONE PLACE of its host for `toolTipDelayMs`, counted from its last move | `restingAt` and `restingSince` are rewritten when `@position()` is another place; `stay.rested = true` once `now - stay.restingSince >= …toolTipDelayMs` with the pointer free; `now` from `_holdDecisionTime` | the hold's clock: event time, and off the harness the input clock at the per-cycle check (§3.5). From the last move and not from the arrival, so that no walk raises a tip whatever its span (§3.5) |
| **A stay that has rested keeps its tip** wherever in its host the pointer then moves | the latch `stay.rested` | a person reads a tip with a hand that is never quite still, and it is what today does (§0.3 row 11) |
| **Only while the pointer is FREE**: no button held, nothing carried | `not (@mouseButton? or @isThisPointerFloatDraggingSomething())` | a tip names what a press here would do. A pointer already pressing, or carrying a payload to its drop, is told nothing. The stay is KEPT meanwhile: it is the declaration that waits |
| **A spent stay declares nothing**, whatever its age | `stay.spent`, set by `spendToolTipStay` | a click is never followed by the tip of what was clicked, however long the pointer stays |

`spendToolTipStay` is public and is called from four kinds of place: the hand's own
`processPointerDown` (after the press's position head, so a press that walks the pointer onto a
widget spends the stay it begins there) and `processPointerUp`; and the macro toolkit's three
script-mode sites, which stand in for a press and a release where a script makes neither
(`_whatAPressDoesAt`, `_whatAReleaseDoesFirst`, `_dropByScript`). Those five are the sites that
call `world.destroyToolTips()` today, less the two the release already covers
(`processDoubleClick`, `processTripleClick`).

Why BOTH a press and a release spend, when a held button already suppresses the declaration:
each covers a case the other cannot, and each is planted and seen failing (§5.5).

- The **release** spends the stay the pointer is in when the button comes up, which may have
  begun DURING the press (the button went down elsewhere and slid here). Without it, a button
  released over a widget is followed by that widget's tip.
- The **press** spends the stay whatever ends the press. A stroke the browser takes away (a
  `pointercancel`: `processPointerCancel`) has no release, and a mouse's over-list survives it.
  Without the press's spend, a cancelled press on a widget is followed by its tip at once.

`_forgetToolTipStay` drops the stay and the declaration outright, where the hand forgets the
hover the stay is a fact of: `forgetHoverAndNonFloatDrag` and
`_forgetGestureBookkeepingNoSettle` (a world teardown).

A FINGER needs no rule here. Its stroke is a press, so nothing is declared during it; and when it
lifts, `_dissolveHoverStateOfTouchStroke` empties the over-list and sets `_pointerIsAbsent`, so
the next dispatch finds no host and the stay ends. The call that method made to
`world.destroyToolTips()` goes with the rest.

### 3.3 The world reconciles: two slots, one station

`WorldWdgt` gains two fields beside the tool feedback's pair, and one method:

- `toolTipDeclared`: `{host, contents}` or `undefined`. Written by the hand alone.
- `toolTipWdgt`: the one `ToolTipWdgt` showing, or `undefined`. Written by the reconciler alone.
- `reconcileToolTip()`, a sixth line of `doOneCycle`'s reconcilers, after
  `@reconcileToolFeedback()` and before paint. A tip that shows anything but what is declared
  (nothing declared, another host, other words: `ToolTipWdgt.showsWhatIsDeclared`) is destroyed.
  Where one is declared and none stands, one is made, marked `_ephemeralOverlay = true` (on the
  instance, as the drag's label and badge are) and opened (`openByMyRaiser`). Where one stands
  and still shows what is declared, it is stood by its raiser again (`standByMyRaiser`), which
  moves it only if the raiser moved.

So a tip lives from the first cycle its declaration stands to the first that finds it gone or
changed. It is never made per cycle (a widget takes its class's next instance number when it is
constructed, and a tip made every cycle would move every inspector picture that numbers one),
and there is never a second.

The declaration is always this cycle's: the hover re-sync runs right after the geometry settle
and ends in `_declareToolTip`, so by the reconciler's station the declared host is in the tree
and its geometry is final. That is what makes following the host free: no notification, no
listener, one read per cycle.

### 3.4 The tip itself: an overlay that is a plate

`ToolTipWdgt` keeps its constructor, its look and its contents builder untouched (the 25
pictures of §5.2 are the proof). What changes:

- **It is opened by the reconciler, not by a caller**: `openByMyRaiser` (build the children,
  stand by the raiser, join the world) replaces `openAt pos`. The four class-level members go
  (`ongoingTimeouts`, `createBubbleHelpIfHandStillOnWidget`, `cancelAllScheduledToolTips`,
  `createInAWhileIfHandStillContainedInWidget`).
- **Where it stands is one pure read**, `_placeByMyRaiser`: the raiser's top right corner ON THE
  SCREEN, rounded; 8 px left of it, the tip's height above it; kept across the raiser's parent
  where the parent asks (`keepsMyPiecesToolTipsAcrossMe`, a list's verbs band); then clamped
  within the world. Today's `openAt` does the same three things as three moves; one read can be
  asked again every cycle and applied only when its answer changed.
- **It casts the desktop shadow**: `castsShadow: -> true`. An overlay casts none by default, and
  the tip is the one overlay that is a thing lying on the desktop. The world gives a shadow to
  every child that casts one as it joins (`Widget._addNoSettle`), so the explicit `@addShadow()`
  of `openAt` goes too.
- **Its words are a picture**: `_showsChildAsAPicture: (child) -> true`. `isEphemeral()` takes
  the TIP out of the hit test; the hit test asks children first, so a pointer over the tip's
  text met the `TextWdgt` inside it. The answer a desktop icon gives for its glyph
  (`DesktopLinkWdgt._showsChildAsAPicture`, read by `Widget.isPointerTargetAt`'s ancestor walk)
  says "nothing in my subtree is a pointer target", and then the tip's own ephemerality lets the
  pointer through to what stands under it. A tip never takes the pointer from the widget it is
  the tip of, nor from its neighbours.

A `ToolTipWdgt` made by the bare constructor and added like any widget (the world menu's "Tool
tip", `dev-tools/WidgetFactory.coffee`) is an ordinary widget: nobody marks it an overlay, it is
hit, saved and copied like any other, and with `_showsChildAsAPicture` a press on its words is a
press on it. MEASURED: the suite does not notice (§5.4).

### 3.5 Time: the hold's clock, and one new number

`PreferencesAndSettings.toolTipDelayMs: 500`, beside `pressAndHoldMs` and `dwellToArmMs`: the
number `ToolTipWdgt` had as a default argument.

`_declareToolTip` reads `_holdDecisionTime atDrainedEvent`, unchanged (§1.6). What follows from
that, and each is measured:

- **A person resting perfectly still gets the tip on time.** Off the harness the per-cycle check
  reads the world's input clock, so no event is needed (§0.3 row 2, on the product page).
- **While a test plays, only an event decides.** A wait raises nothing (the new test's claim 1).
  A test asks for a tip by RESTING (§3.6). So a replay shows a tip at the same event however its
  cycles fall, on the real clock and the virtual one alike, and the fork on `aTestIsPlaying()`
  that the tooltip had of its own is gone: the one fork left is the hold's, inside
  `_holdDecisionTime`, where it already was and for the reason it already had.
- **The wait is counted from the pointer's last MOVE on the host**, where today's countdown runs
  from its arrival. Counted from the arrival, whether a tip shows depends on how long a walk
  lasts inside its target, and a walk's span is exactly what a test's playback speed compresses:
  MEASURED on the plan's first prototype, which counted from the arrival, one test
  (`macroDimmedToolCellStaysDarkUnderThePointer`) showed a tip at `--speed=normal`, declared
  542 ms after the pointer came onto a toolbar cell and still inside the one-second walk that
  brought it there, and none at the suite's speed, where that walk lasts 30 ms (§5.4). A
  reference that passes at one speed only is a determinism bug by the suite's standing rule
  (Fizzygum-tests `DETERMINISM.md`, "Speed-invariant references"). Counted from
  the last move, no walk can raise a tip: every sample a walk emits is at another pixel
  (`MacroToolkit._sampleMovePath` drops one that is not), and each restarts the wait. What
  earns a tip in a test is then only what is written in non-scaled time: the rest verb, or a
  `yield N` past the delay followed by a move at the same place (§0.4, reframe 10). For a
  person it is the common rule elsewhere, and the difference is §0.3 rows 9 and 10.
- **A stay that has rested keeps its tip while the pointer moves within the host.** The other
  reading (the tip goes at the next move and comes back after another rest) passes the suite
  just the same, MEASURED (§10); it is not taken because today keeps the tip (§0.3 row 11)
  and because a tip of several lines would blink off under a hand that is never quite still.

### 3.6 The toolkit: a test rests the pointer

One new verb, `MacroToolkit.restPointer_InputEvents (startTime = @stepTimeNow())`: a move to the
place the pointer already stands, stamped `toolTipDelayMs + holdWindowMarginMs` past the step
time in NON-scaled time (the hold's idiom, its slack reused). The pointer stays AS IT IS:

| the pointer | the event queued |
|---|---|
| a mouse, no button held | a buttonless move |
| a mouse, a button held | that button's move (the press held still) |
| a finger on the glass | a touch move (`_queueTouchMove`) |
| a finger off the glass, the hand carrying | the carry's move (`_queueTouchCarryMove`) |
| a finger off the glass, nothing carried | nothing: a finger rests nowhere |

It refuses, by name, while events are still queued: the pointer has not arrived where it will
rest, so the move would go to the wrong place (`yield "waitNoInputsOngoing"` first). It is no
act, so it stands outside any `step_Macro` and both drive modes take it as it is. The build's
aim census classifies it as a new at-pointer kind, `'rest'`.

The same three lines serve a mouse run and a finger run, so a test that rests the pointer needs
no fork on the pointer's kind:

```coffee
  # the pointer rests where it stands, long enough for the tooltip of what is under it (a mouse; a finger rests nowhere)
  @restPointer_InputEvents()
  yield "waitNoInputsOngoing"
```

### 3.7 What a teardown owes now

`_teardownWorldStructureNoSettle` clears the two slots, `toolTipDeclared` and `toolTipWdgt`,
beside the tool feedback's two and for their reason: obligation (A), a world that survives its
teardown (a file's load) must hold no reference to what was just destroyed. The hand's own
forget drops the stay.

Obligation (B) loses its one widget-class line: there is no class-level timer registry any more,
so nothing of the tooltip outlives a world. (`Fizzygum/CLAUDE.md` names
`ToolTipWdgt.ongoingTimeouts` as its example of (B); the patch takes the name out and shortens
the file.)

### 3.8 What goes

| gone | was |
|---|---|
| `WorldWdgt.toolTipsList`, `WorldWdgt.destroyToolTips` | the list of open tips and its sweep |
| the ten `destroyToolTips()` calls (§1.3) | each a way a tip must go, said at its site |
| `ToolTipWdgt.ongoingTimeouts`, `cancelAllScheduledToolTips` | the pending timers and their cancel |
| `ToolTipWdgt.createInAWhileIfHandStillContainedInWidget`, `createBubbleHelpIfHandStillOnWidget` | the countdown, its fork on a playing test, the box test at its end |
| `ToolTipWdgt.openAt`, `_keepWithinTheSpanOfMyInvokersParent` | the opening by a caller, placed in three moves |
| `Widget.startCountdownForBubbleHelp` | the widget's hook that started the countdown |
| the add-to-world hook in `Widget._addNoSettle` and its `instanceof ToolTipWdgt` | the cancel of pending tips when anything joins the world |
| two lines of `_teardownWorldStructureNoSettle` | the list's clear, the timers' cancel |
| the one `setTimeout` among the widgets | the `timer` stink's fourth |

What a click opened is no longer protected by a cancel, because nothing is pending: the click
spent the stay.

### 3.9 What stays exactly as it is

`toolTipMessage` and every carrier. `ToolTipWdgt`'s constructor, appearance, padding, contents
builder and placement arithmetic. `keepsMyPiecesToolTipsAcrossMe`. `_holdDecisionTime`.
`pointerCanRest` and `restsOn` (the hover LOOK's questions, not asked here).
`_pointerIsAbsent`. The other five reconcilers. `Widget._bandAboveMe` (it already counts
ephemerals: the tip joins what it counts). Every hover hook (`hoverEntered`, `hoverExited`).

### 3.10 The rider: one surface answer (the survey's §2)

READ: a surface is asked the same thing under two names.

- `stampsDroppedWidgets` is answered by `StretchableCanvasWdgt` alone (`-> true`,
  `src/authoring/StretchableCanvasWdgt.coffee:423`) and asked, through `?()`, by
  `ActivePointerWdgt.landingWouldBakeColdText` (`:544`: would this drop keep text whose letters
  are not in yet) and `StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets` (`:191`: does a
  creator's click place a widget here).
- `keepsMarksAsPaint` is answered by `PanelWdgt` (`false`, `src/basic-widgets/PanelWdgt.coffee:141`)
  and `StretchableCanvasWdgt` (`true`, `:574`) and asked by `PanelWdgt.noteWidgetMadeOnMe` and
  `noteWidgetPlacedOnMe`, and by `MarkWdgt` at three places.
- READ, `StretchableCanvasWdgt._reactToChildDropped`: a drop paints the dropped widget's picture
  into the drawing's image and hands the widget back to the world; `takeAsPaint` lays a mark's
  raster into the same image and the mark is gone. Both are one answer: what ARRIVES here is
  kept as paint, not as a widget. MEASURED: no class answers the two differently
  (`grep -rn 'stampsDroppedWidgets\|keepsMarksAsPaint' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`:
  nine lines, the two answers of one class agreeing).

After: ONE name, `keepsArrivalsAsPaint`, answered where `keepsMarksAsPaint` is today (`PanelWdgt`
false, `StretchableCanvasWdgt` true) and asked by all five askers; `stampsDroppedWidgets` is
deleted. The two askers that reach a widget that may not be a panel keep their `?()`. "Arrivals"
is the survey's word for what its §5 adds a third of (a creation); the name is ready for it and
this plan builds none of it. No behaviour changes and no picture moves (§5.6).

---

## 4. The argument

**Why this shape.** The question "when does a tip show" has one honest answer: it is a function
of what the pointer is over, what the pointer is doing, and how long that has been so. All three
are the hand's own facts, read at one seat that already runs for every move and once a cycle.
Today the answer is instead assembled from eleven writes (one countdown, ten destroys) spread
over three classes, plus a timer nobody can replay, plus a hook in the tree's most-travelled
method. Every defect the tooltip has had is a twelfth write somebody did not make: the raise
that did not know about tips, the finger's lift that could not reach a timer. A declaration
cannot have that defect, because nothing has to remember to take it back: it is recomputed.

**Why now.** Every piece it needs landed in the last two months, each for something else: the
ephemeral capability and its reconciler station (the drag affordances, then a tool's feedback),
the hand's event-time clock (the hold, the dwell), the pointer's absence (a finger rests
nowhere), and the toolkit's non-scaled recognition window (the hold's verb). The tooltip is the
last thing by the pointer that uses none of them.

**Why it is safe.** The look and the place of a tip are untouched, and that is measured rather
than argued: 25 pictures that hold a tip match their references byte for byte once their macros
rest the pointer (§5.2). The six pictures that move are each explained to the pixel (§5.3). The
path a person takes is measured on the product page with the real clock (§0.3). Each rule is
planted absent and seen failing on its own claim (§5.5).

**What it buys beyond the removal.** The suite now runs the path a person gets. Until today a
tip in a picture proved that a pointer passed; it could not prove that a rest raises a tip, that
a wait alone does not, or that a click spends it, because under a playing test none of that code
ran.

---

## 5. What was measured

Everything here was run while writing this plan: §5.1 and §5.8 on today's build through page
plants, the rest on the plan's own edits in a scratch copy of both repositories (Appendix A says
where each log is and how to run each again). No number below is carried from another document.

### 5.1 The tests that hold a tooltip today

§1.8: with tooltips turned off on today's build, 21 of 672 tests fail under the mouse and 4 of
653 under a finger; every other test never has a tip in a picture or a claim. Those 21, the two
inspector tests of §5.3 and the new test are the 24 names of
`prototype/results/tooltip-tests.txt`.

### 5.2 Fifteen tests gain a rest and keep every picture

In 15 tests a picture holds a tooltip that the test means (a control's name, a greyed verb's
reason, the tip of a switch that toggled into view). Each gains `@restPointer_InputEvents()` and
its drain before the shot: 25 rests for 25 pictures (`u1-tests.patch`; the count per test is in
Appendix B.6). MEASURED: with those rests and the plan's source edits, every one of the 25
pictures matches its committed reference byte for byte, under both pointers at both densities
(the suite green with only §5.3's pictures recaptured). So the look of a tip, its place, its
shadow and its words are unchanged, and that is a measurement over 25 scenes, not a reading of
the code.

Two more tests read a tip by a claim alone and gain two rests each
(`macroNoPointerRestsBeforeTheFirstTouch`, `macroDimmedToolCellStaysDarkUnderThePointer`): 29
rests in 17 tests. Eight more tests only stop naming what is gone (`world.toolTipsList.size`
becomes a read of `world.toolTipWdgt`; a `world.destroyToolTips()` a test called to clear the
scene before a shot goes, since nothing is up to clear), and one has its prose corrected
(§5.3). 26 tests are edited in all, in 30 files.

### 5.3 Six pictures move, each explained to the pixel

`prototype/results/recaptured-references.txt` has, for each, the data hash today and after, the
count of changed pixels and the box that holds them, under each pointer at each density (24
references); `prototype/results/moved-references.json` is the same as data, and
`prototype/check-moved-references.js` checks a tree against it.

| test, picture | what differs (dpr 1) | why |
|---|---|---|
| `macroADockPreviewLiesInItsHost` image_1 | 2061 px in (699,117)–(810,136) | a small tooltip ("increase font size") is gone |
| `macroDockPreviewIsTheBandItMakes` image_1 | 1850 px in (328,82)–(423,101) | the same |
| `macroSecondBandJoinsItsSide` image_0 | 2250 px in (389,77)–(504,96) | the same |
| `macroToolbarDocksAtTheDepthItFloatsAt` image_0 | 1550 px in (206,225)–(286,244) | the same |
| `macroInspectorShowsAValueAsCode` image_1 | 8 px in (1094,366)–(1097,370) | a member list's scroll thumb is 1 px shorter |
| `macroInspectorGreyedVerbsSayWhy` image_1 | 66773 px in (105,315)–(1094,424) | that member list rests one row away |

- **The four.** In each the hand carries a toolbar to a dock, the carry begun by a program with
  no button held, and the picture is taken mid-carry. Today the pointer, passing over a control
  of the band below, raises that control's tip at once (a test is playing), and it shows behind
  the carried toolbar. After, a carrying pointer is told nothing (§3.2), and a pointer that is
  walking earns no tip anyway. No test's subject is that tip: no claim of the four reads it,
  and three never mention it. The fourth, `macroToolbarDocksAtTheDepthItFloatsAt`, DESCRIBED
  it, in a comment and in its metadata, as part of what its picture shows; `u1-tests.patch`
  corrects both to say a carrying pointer is shown none. LOOKED AT: an enlarged crop of each
  old and new picture (`prototype/crop.js` cuts one) shows the tip gone and nothing else
  moved.
- **The two.** `Widget` loses `startCountdownForBubbleHelp`, so the inspector's list of a
  rectangle's inherited members is one row shorter. In the first the list's thumb is a pixel
  shorter; in the second a row the toolkit brings into view by dragging the thumb comes to rest
  one row from where it did. The owner's standing ruling covers this class ("byte-identical is
  not sacred for a benign inspector recapture").
- **Under a finger** the same six move, by the same pixels: the four because the carry is a
  program's under both pointers, the two because the member list is the same list.
- **Nothing else moves.** Between today's tree and the scratch copy's, 24 references are
  replaced and 4 are added (the new test's), and no other file under `tests/` that is a picture
  differs (`check-moved-references.js` on the scratch copy: its OK line).

### 5.4 The gates and the runs, on the scratch copy

| run | result |
|---|---|
| the build, every static gate | `BUILD OK`, 0 violations (aim census: 113 toolkit verbs, 673 tests' calls; call separation: 95 public queries asked only by their own class, banked from 96, B.6) |
| `fg presuite` | `PRESUITE EXIT=0 OK`, all 13 legs, 434 s, on the three units; before UA, on U1 and U2 (399 s) and on the tooltip unit alone, U2's patches reversed (418 s), with the same references; and on UA alone on today's trees (380 s, §5.9) |
| the suite under a finger, dpr 1 and dpr 2 | 654 tests, 0 failed, at each density |
| the suite at `--speed=normal` | 673 tests, 3 failed: the three that today's build fails there, and no other (below) |
| the suite at `--speed=fast` | 673 tests, 0 failed |
| the four gauntlet-only audits over `tooltip-tests.txt` | each exit 0: island truth 40 s, tier naming 41 s, settle 70 s, capstone 40 s |
| the boot smoke's bite-proof (`smoke-boot-selftest-headless.js`) | `[smoke-boot] SELFTEST PASS — 56 cases`, exit 0 (6.5 min) |
| `fg homepage` (the production image and its smoke) | `HOMEPAGE EXIT=0 OK` (on the tooltip unit alone) |
| the appliance image (`--profile lean`, `smoke --lean`) | the build exit 0; the smoke `BOOT OK`, exit 0 (on the tooltip unit alone) |
| `fg doc-narration` | `OK`, `Fizzygum/CLAUDE.md` 35643 of 35643 bytes (banked from 35692) |
| `fg gauntlet` | the first, on U1 and U2 before UA: 33 legs of 34, `paint-script: FAIL(passed-alone)`, 3966 s (§5.9). The second, with UA in: `GAUNTLET EXIT=0 OK`, 34 legs of 34, 3776 s |

**Which tree each row saw.** The build, `fg presuite`, `fg doc-narration` and `fg gauntlet` rows
are the scratch copy as it ends: UA, U1 and U2, with the call-separation baseline banked. The rows
between were run on U1 and U2 before UA and that baseline were added. UA changes nothing a run sees
unless the run is the paint audit's (its member answers at once when `FIZZYGUM_PAINT_AUDIT` is
unset), and the baseline is a number in a gate; the gauntlet then plays again, on the final tree,
the suite under a finger, the four audits whole and the boot smoke's bite-proof. The two speeds and
the two images were not run again.

**Speed.** Today's build fails three tests at `--speed=normal`
(`macroDragEmbedWindowTransitNeverArms`, `macroDragEmbedRepositionNestedWindowStaysWithoutDwell`,
`macroAScreenshotMidGestureHoldsNoTime`), for reasons that are not a tooltip's (three pictures
and two claims about a drag's dwell), and each fails alone on the real clock too
(`prototype/results/normal-speed-today.txt`); at `--speed=fast` it fails none. The plan's first
prototype, which counted the wait from the pointer's arrival, failed those three and a fourth,
`macroDimmedToolCellStaysDarkUnderThePointer`: "the pointer rests on the live Bold … and no
tooltip is up yet — expected: true,false,0 found: true,false,1"
(`prototype/results/normal-speed-arrival-rule.txt`). A trace of that test alone, through
`prototype/plant-log-tips.js`, shows why: `TIP_MADE host=BoldButtonWdgt … at=1004521
since=1003979`, a tip declared 542 ms after the pointer came onto the cell, at a move of the
one-second walk that brought it there. With the wait counted from the last move (§3.5) the suite
at normal speed fails the same three as today and no other. That is why the design is what it
is, and it is the one finding of this plan that the presuite could not have made: the presuite
was green on the first prototype.

### 5.5 The new test: on today's build, on the edits, and on the edits with each rule gone

`SystemTest_macroATooltipComesOfARest` (Appendix C) reads each rule as a value and takes one
picture.

- **On the edits** it passes under the mouse and under a finger, at dpr 1 and 2, by script
  (`--drive=script`) and at `--speed=normal`. Its four references:
  mouse dpr 1 `6d83359a236ca440c8f65dc51f3700ba6df5a72035311181b8eb19968f926d17`,
  mouse dpr 2 `b32c0f406fdcb61d1307c7bb096b9f783f726cc984df90bb7045ea8138428871`,
  finger dpr 1 `32d99b32e4a915f38ad778918045d5098274c9e5a97fd2cf7f89ff798325befc`,
  finger dpr 2 `ac340320a3c258842b8684c35286bf4a55a18a756da280db03a01cefa458f8b0`.
  LOOKED AT (mouse, dpr 1): the blue carrier, the brown one touching its bottom edge, the
  raised window covering the carrier's right part, the tip "what a rest shows" standing over the
  window, the green rectangle below.
- **On today's build**, lent the rest verb through a plant
  (`prototype/today-with-the-rest-verb.js`; without it the run stops on
  `this.restPointer_InputEvents is not a function`), it FAILS, on exactly the claims whose
  behaviour this arc changes: under the mouse eleven claims and the picture, under a finger claim (8) and the picture. U0's step 4 lists them, and the transcripts are `prototype/results/new-test-on-today-mouse.txt` and `…-finger.txt`.
- **On the edits with one rule taken out** (`prototype/make-plants.js` writes 17 page plants;
  `prototype/run-plants.js` plays the test under each, on both pointers;
  `prototype/results/plants.txt`): the control `faithful`, which restates the hand's declaration
  whole, PASSES on both pointers; each of the other 16 FAILS under the mouse, on the claim
  Appendix C names for it and on none before it. Under a finger only
  `held-button-does-not-suppress` fails: a finger is shown no tip by that one rule's work, and
  the others have nothing to show.
- **The follower** (a test's leak shows only at the next test's reset): the new test followed by
  `macroBasicWorldMenuAndBubble` under the mouse and by
  `macroNoPointerRestsBeforeTheFirstTouch` under a finger: exit 0, no `WORLD_INVENTORY_` line.

### 5.6 The rider moves no picture

MEASURED both ways round: `fg presuite` is green on the tooltip unit alone and on both units, with the same references (§5.4), so the rider moves no picture; the build's gates are green on both. The two classes whose member lists change (`PanelWdgt`: one row renamed;
`StretchableCanvasWdgt`: one renamed, one gone) are in no inspector picture.

### 5.7 What a person is shown

§0.3's table, measured on the product page with the real clock and the browser's own pointer
events (`prototype/person-scenario.js`; `prototype/results/person-today.txt` and
`person-planned.txt`), `page errors: 0` on both builds.

### 5.8 No test holds a pointer over two nested carriers

`prototype/plant-nested-carriers.js` says `TIP_NESTED_CARRIERS` whenever the hand's over-list
holds two widgets that carry a `toolTipMessage`. On today's build: 672 tests, 0 failed, 0 such
lines (`prototype/results/census-nested.txt`). The control: on the person probe's nested scene
the plant speaks. So §0.3's row 12 changes nothing a test sees, and nothing pins today's
behaviour there.

### 5.9 What the first gauntlet met: the paint audit read a test's end before its letters were in

The first gauntlet on the scratch copy (U1 and U2, no UA yet) ended 33 legs of 34 green and
`paint-script: FAIL(passed-alone)`: in the run, the paint audit driven by script named
`SystemTest_macroIconYieldsOffItsPicture` an offender; alone, the leg passed
(`prototype/results/scratch-validation.txt`, "the first gauntlet"). It was not waved through.
What it is, each step MEASURED:

- **The stale pixels are a letter, and no tooltip.** An instrument wrapping the audit's check
  (`prototype/plant-audit-detail.js`) read a failure reproduced under load (the test's shard
  up to it, 16 pages at once, three rounds: 1 run in 48 failed): 204 pixels in the box
  (741,521)-(760,541), the middle of the bold tool button the test stands at 700,500 sized
  100×60. No tooltip was standing or declared, and the hand's stay was spent. The screen
  showed the placeholder box of a "B" typed before its glyph atlas was in; the audit's own
  repaint typed the letter.
- **The fault is today's.** A prelude that places the landing of this test's atlases in the
  frame before its stop (`prototype/plant-atlas-lands-before-stop.js`) gives the same 204 pixels
  in the same box on TODAY's build, `4acde8a8` with no edit of this plan, and on the scratch
  copy alike; without the prelude both pass.
- **Why.** The audit reads the canvas at `stopTestPlaying` with the frame completed and the
  text not: nothing held that read while `world.anyTextDirty()`
  (Fizzygum-tests `DETERMINISM.md` §3e states the rule the read broke: anything that reads raw
  pixels must finish the frame first and, under SWCanvas, must also wait for the text to be
  settled). An atlas that lands between two cycles asks for its repaint through a
  `requestAnimationFrame` (`swCanvasScheduleTextRefresh`), which runs after the world's cycle
  of the next frame. A test that stops in that very cycle is read with the boxes still up.
  This test types a letter at a size no other test types, takes no screenshot (so no wait of
  its own asks the text gate), and by script stops in cycle 38, the cycle after its last
  click repaints the button; on an idle machine its atlas is asked for in cycle 26 and lands
  in cycle 28. Only an atlas that lands ten cycles late opens the gap, which is why the leg
  passes alone and failed once under a gauntlet's load.
- **Why the presuite cannot meet it.** Its `paint` leg plays on the virtual clock, where page
  time stands still while an atlas loads. The gauntlet's `paint` and `paint-script` legs play
  on the real clock.

The fix is unit UA (§7, Appendix B.9): under the audit, a test whose macro is done stops only
once `MacroToolkit.readyForMacroScreenshot()` lets a read through, the wait every other pixel
read makes. What was run on it:

| run (the paint audit, by script unless said) | today's build | the scratch copy before UA | with UA |
|---|---|---|---|
| the one test, the landing placed in the frame before its stop | OFFENDER, 204 px, stop in cycle 38 | OFFENDER, the same 204 px | truthful, stop in cycle 39 |
| the same, the landing placed one cycle later | truthful (the test had stopped before the atlases were sent for) | | truthful, stop in cycle 40 (the stop waited for them) |
| the one test, no prelude | truthful | truthful | truthful |
| the one test driven by events, the landing placed | truthful (the test stops 12 cycles after the repaint) | | truthful |
| the whole suite at the gauntlet's 4 shards, EVERY test's late atlases placed in the frame before its stop (`prototype/plant-gap-and-boxes.js`) | 1 offender of 672: this test, the same 204 px | | 0 offenders of 673, exit 0 |
| the same at 8 shards | 1 offender of 672: this test, the same 204 px | | 0 offenders of 673, exit 0 |
| the whole suite, 8 shards, `fg fuzz`'s atlas-delay prelude riding the audit | 0 of 672 | | 0 of 673 |
| `fg presuite`, then `fg gauntlet` | | 33 of 34 (above) | `PRESUITE EXIT=0 OK`; `GAUNTLET EXIT=0 OK`, 34 of 34, `paint` and `paint-script` among them |

The `fg fuzz` row says what the house's own fuzz cannot see: its prelude delays when the
framework is TOLD of an atlas, and this gap opens only when the atlas itself lands late. The
two whole-suite rows say how far the fault reaches. At 4 shards 43 tests of today's 672 still
wait for an atlas when they would stop (59 at 8 shards, where a page has typed less before
each test); with every one of those landings placed where it hurts, one test is exposed, the
one the gauntlet met. (The others pass with their landings so placed, which leaves one reading:
what typed the cold text is no longer on their screen when they stop. Not checked test by
test.) With UA none is exposed, of 45 and 64 so placed, and no placement was given up on
(`prototype/results/paint-audit-read.txt`).

**UA alone, on today's trees.** The unit closes before U1 exists, so it was built and run apart, in
a second scratch copy holding today's trees and `ua-tests.patch`: the build green; the placed
landing truthful, the test stopping in cycle 39; the audit's own bite-proof `[run-paint-audit]
SELFTEST PASS — 17 cases` (its planted dropped invalidation still an OFFENDER); `PRESUITE EXIT=0
OK`; the paint leg on the real clock at 4 shards, by events and by script, each 0 offenders of 672
(416 s and 228 s). Those are the numbers UA's steps expect
(`prototype/results/paint-audit-read.txt`, part 6).

---

## 6. Decisions

**None is open.** The owner asked for an arc that needs none. Each choice the plan makes, and what
settles it:

| the choice | settled by |
|---|---|
| A tip is declared only while the pointer is free (no button held, nothing carried) | The meaning of the affordance (it says what a press here would do), and MEASURED: no test's subject is a tip under a held button or a carry. Four pictures held one by accident, behind a carried toolbar (§5.3). §0.3 row 6 is what a person sees of it |
| Six pictures are recaptured (24 references), and no other | The owner's rules: a mass recapture is asked for, six pictures each explained to the pixel is not one; "recapture churn must not dictate design"; "byte-identical is not sacred for a benign inspector recapture" (the two inspector pictures are that class). §5.3 lists each with its hash |
| `ActivePointerWdgt`'s method ceiling rises 102 → 106 | The owner's standing ruling of 2026-11-16 (a ratchet does not dictate a design; a ceiling is raised with a dated reason) and `Fizzygum/CLAUDE.md`, "a budget may be raised in the same change". The four members are the declaration, its host query, the spend and the forget; folding them into the dispatch to save a count would hide the one seat this plan exists to make. `Widget`'s ceiling falls 423 → 422 |
| A finger is shown no tooltip | BACKLOG files today's as a defect ("Under a finger a tooltip comes up after a tap"). What a finger gets INSTEAD is a design not asked for here (§11) |
| The half second is counted from the pointer's last move on the widget, not from its arrival | MEASURED (§5.4): counted from the arrival, one test shows a tip at normal playback speed and none at the suite's, and the suite's standing rule decides (Fizzygum-tests `DETERMINISM.md`, "Speed-invariant references": a reference that passes at one speed only is a determinism bug). §0.3 rows 9 and 10 are what a person meets of it |
| A stay that has rested keeps its tip while the pointer moves within the widget | Today's behaviour, kept (§0.3 row 11). The other reading passes the suite alike (§10, alternative 2), so nothing else decides |
| `Fizzygum/CLAUDE.md`'s byte ceiling goes 35692 → 35643 | The docs gate's own advice when a file shrinks ("IMPROVED: bank it"); the file loses the teardown's timer registry |
| The delay is `PreferencesAndSettings.toolTipDelayMs`, 500 | The number `ToolTipWdgt` had as a default argument, moved beside `pressAndHoldMs` and `dwellToArmMs` |
| The toolkit's verb is `restPointer_InputEvents` | `src/macros/CLAUDE.md`'s naming: a verb that queues input ends `_InputEvents`; "rest" is the word `pointerCanRest` and `restsOn` already use |
| One surface answer is named `keepsArrivalsAsPaint` | The survey's §2 and §5 call what lands on a surface an ARRIVAL (a mark, a drop, later a creation) |
| The paint audit's read waits for the letters (unit UA), and it is in this arc | Fizzygum-tests `DETERMINISM.md` §3e, the rule the read broke. MEASURED to be today's fault and not this arc's (§5.9). It is here because the arc's one gauntlet meets it by chance (the first one did), and a run nobody attends cannot tell that chance from a fault of its own. No product code and no test changes, nothing in U0 to U3 depends on it, and U1's and U2's patches apply without it |
| The call-separation gate's baseline of self-only public queries goes 96 → 95 | The gate's own NOTE when a count falls ("tighten BASELINE_U_QUERY to lock the gain") and the practice its baseline's comment records. The new test asks `Widget.isInForeground` from outside its class, so that query is no longer one only its own class asks |
| A pointer that walks off an inner carrier and stays on the outer one that holds it is shown the outer's tip after a rest (today: none) | It is what the six rules give (the outer is the host now, a new stay). MEASURED: no test holds a pointer over two nested carriers (0 of 672, §5.8), so nothing pins today's behaviour, which is an accident of the ten calls (the inner's leave destroys every tip and nothing starts the outer's countdown) |

If the executing session meets a choice that is not in this table, it is the owner's: stop and
report (§0.5 step 3).

---

## 7. The units

One unit is one commit in each repository it touches. UA, U1 and U2 each close on a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite`; U3, docs only, on the arc's one green
`fg gauntlet`. The start prompt grants each commit on that green gate, and no push. The order is
UA, U0, U1, U2, U3: UA is a harness fix the proving of this plan asked for (§5.9), lettered
because it is not of the survey, and first because every later run is safer for it.

Where a step gives a `grep` or a path that starts with `Fizzygum/` or `Fizzygum-tests/`, it is
relative to the workspace root, `/Users/davidedellacasa/code/Fizzygum-all`. `PLAN` stands for
`Fizzygum/docs/plans/tooltip-declared-affordance` (write the path out in a command: a shell
variable does not outlive one).

**If a patch does not apply** (`git apply --check` fails: the tree moved since `4acde8a8` /
`d59fbabca9`): do not force it. Read Appendix B, which says for each file what changes and gives
the new code, re-read each method it names in the tree you have, and make the same change by
hand. Then diff your result against the patch's intent hunk by hunk.

**The dated notes.** Five notes in U1's patches carry the date `2026-12-26`, the night this plan
was written to run (`grep -n '2026-12-26' Fizzygum/buildSystem/check-stinks.js Fizzygum/buildSystem/check-complexity-ratchets.js Fizzygum/buildSystem/check-call-separation.js`
after U1's patches: five lines, two, two and one). If you commit U1 on another day, write that
day in those five. (UA's case in `DETERMINISM.md`, §3r, is dated `2026-12-25`: the day the fault
was met, which stays.)

**A command's working directory.** A step that says "from `Fizzygum-tests`" means: change to
`/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests` in the same command. Give `--prelude=`
an absolute path, written out.

### UA. The paint audit's read waits for the letters

Fizzygum-tests only, and FIRST, before U0. This unit is lettered, not numbered, because it is not
of the survey's §4 or §2: it mends a fault of the HARNESS that the proving of this plan met
(§5.9), and it comes first so that no later run of this arc can meet it, the closing gauntlet
least of all. It changes no product code and no test, and nothing in U0 to U3 reads what it
adds. It runs before U0 puts the new test in `tests/`: the suite this unit closes on is today's
672 tests. (The patches were cut in the units' order: `u1-tests.patch` is the diff from the tree
this unit leaves. MEASURED on a fresh clone: it and `u2-tests.patch` apply to a tree without this unit
too.)

1. §0.5's protocol, steps 1 to 3. If
   `fg status` says the build is STALE:
   `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` in the
   background.
2. See the fault on today's build. From `Fizzygum-tests`:
   `node scripts/run-paint-audit.js --shards=1 --drive=script --tests=SystemTest_macroIconYieldsOffItsPicture --prelude=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/tooltip-declared-affordance/prototype/plant-atlas-lands-before-stop.js`.
   The prelude places the landing of the test's glyph atlases in the one gap before its stop
   (§5.9); it is a file plant and needs no copy. Expect exit 1,
   `✗ PAINT-TRUTHFULNESS GATE FAILED: 1 offender(s) of 1 checked`, and one line beginning
   `PAINT-AUDIT OFFENDER-OR-NOT DETAIL` whose JSON says `"truthful":false,"differing":204`,
   `"box":"(741,521)-(760,541)"`, `"textDirty":true`, and whose `plant` list ends
   `the test stops in cycle 38` (`prototype/results/paint-audit-read.txt`). Without
   `--prelude=` the same command passes: the fault needs the landing placed.
3. From the Fizzygum-tests root:
   `git apply --check ../Fizzygum/docs/plans/tooltip-declared-affordance/patches/ua-tests.patch`,
   then `git apply` it. `git status --short` shows three modified files:
   `Automator-and-test-harness-src/AutomatorPlayer.coffee`, `DETERMINISM.md`,
   `scripts/run-paint-audit.js`. Read them against Appendix B.9.
4. `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` in the
   background (the harness source is one of the build's inputs). Expect `BUILD EXIT=0 OK`.
5. Step 2's command again. Expect exit 0,
   `✓ PAINT-TRUTHFULNESS GATE PASSED — 0 offenders of 1 checked`, the DETAIL line saying
   `"truthful":true` and `"textDirty":false`, its `plant` list ending
   `the test stops in cycle 39`: the stop waited one cycle, for the repaint the atlas asked for.
6. The audit's own bite-proof, from `Fizzygum-tests`:
   `node scripts/run-paint-audit-selftest-headless.js > /tmp/paint-audit-proof.log 2>&1` in the
   background (about two minutes). Expect its last line `[run-paint-audit] SELFTEST PASS — 17 cases`, exit 0: every rule the
   audit fires still fires, and the control still passes.
7. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
   background. Expect `PRESUITE EXIT=0 OK`. Its `paint` leg plays on the virtual clock, where a
   page's time stands still while an atlas loads, so it cannot open this gap. This unit's risk
   lies in the two gauntlet legs that play the audit on the real clock, and the workspace's
   cadence has such legs run alone at the unit's close, not a gauntlet. From `Fizzygum-tests`,
   one after the other, each in the background with a log: `node scripts/run-paint-audit.js --shards=4`, then the same with
   `--drive=script`. Expect, of each,
   `✓ PAINT-TRUTHFULNESS GATE PASSED — 0 offenders of 672 checked` and exit 0 (about 7 minutes by events and 4 by script).
8. Commit Fizzygum-tests. Suggested message:

    ```
    The paint audit's read waits for the letters

    The audit read the canvas at a test's stop with the frame completed and
    the text not. A test that types letters no earlier test of its page
    typed, and takes no screenshot after, could stop in the frame between its
    glyph atlas landing and the repaint the atlas asks for: placeholder boxes
    on the screen, letters in the audit's full repaint, an offender that
    dropped no invalidation. A gauntlet's paint-script leg met it once in
    macroIconYieldsOffItsPicture, clean alone.

    Under the audit a test whose macro is done now stops only once the
    screenshot gate lets a read through (readyForMacroScreenshot), as every
    other pixel read waits. Off the audit a stop reads no pixels and nothing
    waits. DETERMINISM.md: §3e states the wait, §3r is the case and its proof.

    Unit UA of Fizzygum's docs/plans/tooltip-declared-affordance.
    Presuite: <its verdict line>.
    ```

### U0. See today's tooltip (no commit)

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`: both repositories clean (UA is
   committed), the build FRESH (UA's presuite built it).
2. Copy the prototype files the units use to where Node can run them (it resolves `require` from
   the script's own directory): `mkdir -p Fizzygum-tests/.scratch/tooltip-run`, then copy into it
   this plan's `prototype/person-scenario.js`, `prototype/today-with-the-rest-verb.js`,
   `prototype/make-plants.js` and `prototype/run-plants.js`. `.scratch/` is gitignored. (The
   rest of `prototype/` re-runs the authoring's own measurements, or runs in place:
   Appendix A.)
3. See today's tooltip as a person gets it. From `Fizzygum-tests`:
   `node .scratch/tooltip-run/person-scenario.js`. It boots the product page, so it needs no
   test. Expect the "today" column of §0.3, line for line as
   `prototype/results/person-today.txt`, and `page errors: 0`. The three defects are its lines
   "the widget moved by a program…" (`@ -28,10`), "a window raised…" (`false`) and "finger:
   1.15 s after the tap…" (the tip showing).
4. Put the new test in place, uncommitted: copy the directory
   `new-test/SystemTest_macroATooltipComesOfARest/` (two files) into `Fizzygum-tests/tests/`.
   It cannot play on today's build as it is (today's toolkit has no `restPointer_InputEvents`:
   the run stops on `this.restPointer_InputEvents is not a function`), so lend today's build
   the verb through the plant rail and play it. From `Fizzygum-tests`:
   `node scripts/run-macro-test-headless.js SystemTest_macroATooltipComesOfARest --prelude=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests/.scratch/tooltip-run/today-with-the-rest-verb.js`,
   then the same with `--pointer=finger`. Expect `TOOLTIP_PLANT installed: today-with-the-rest-verb`
   and `TEST FAILED` on both, with exactly these claims failing
   (`prototype/results/new-test-on-today-mouse.txt`, `…-finger.txt`):
   - mouse: (1) and both its riders (a tip at once on arrival, kept while the pointer moves
     about, there with time alone); the second claim of (2) (`-8,0,false,false`: placed the
     same, but no overlay, and a pointer at its centre lands on it); (3) (left behind:
     `-28,-10`, travelled `0,0`); (4) (the window over the tip); the picture (it has no
     reference yet, and would not match); (5) (the old words); both halves of (7) (a tip at
     once on the other carrier); (8) (a tip under a held button); (9) (a tip under a carry).
     Every other claim PASSES: the premise, (2)'s first and third claims, (6) and its two
     riders, the premise of (7), (8)'s release, (10), the close.
   - finger: (8) (a tip under a finger's stroke that slid onto the carrier), and the picture.

   That is the test biting on today's product, claim by claim. Capture nothing yet, and leave the
   test where it is: U1 captures it.

### U1. The tooltip is declared and reconciled

Both repositories. Everything in this unit is ONE commit per repository: the hand's declaration,
the world's reconciler, the toolkit's verb, the two rigs' fixtures and the tests' rests cannot
land apart (a static gate or a rig fails between any two of them).

1. From the Fizzygum repository root:
   `git apply --check docs/plans/tooltip-declared-affordance/patches/u1-src.patch`, then the same
   for `u1-buildSystem.patch` and `u1-docs.patch`; then `git apply` each of the three. From the
   Fizzygum-tests root:
   `git apply --check ../Fizzygum/docs/plans/tooltip-declared-affordance/patches/u1-tests.patch`,
   then `git apply` it. `git apply` prints nothing when it succeeds, and nothing when it is
   run from another directory than the repository's root and skips every path: so read
   `git status --short` in each repository after it. Fizzygum shows 17 modified files (8 of
   `u1-src.patch`, 4 of `u1-buildSystem.patch`, 5 of `u1-docs.patch`) beside this plan's
   own; Fizzygum-tests shows 35 modified files and the new test's untracked directory.
2. Read what you applied against Appendix B, file by file. Then confirm by grep that nothing is
   left of the old mechanism:
   `grep -rnE 'destroyToolTips|toolTipsList|ongoingTimeouts|cancelAllScheduledToolTips|createInAWhileIfHandStillContainedInWidget|createBubbleHelpIfHandStillOnWidget|startCountdownForBubbleHelp|_keepWithinTheSpanOfMyInvokersParent' Fizzygum/src Fizzygum/buildSystem Fizzygum/CLAUDE.md Fizzygum/docs/architecture Fizzygum-tests/Automator-and-test-harness-src Fizzygum-tests/scripts Fizzygum-tests/tests Fizzygum-tests/DETERMINISM.md Fizzygum-tests/CLAUDE.md --include='*.coffee' --include='*.js' --include='*.md'`
   prints exactly ONE line, the dated note of `Fizzygum/buildSystem/check-complexity-ratchets.js`
   that says `startCountdownForBubbleHelp` went. And
   `grep -rnE '\bopenAt\b' Fizzygum/src Fizzygum-tests/Automator-and-test-harness-src Fizzygum-tests/scripts Fizzygum-tests/tests --include='*.coffee' --include='*.js' --include='*.md'`
   prints nothing. (`docs/plans/inspector-browser-plan.md`, `docs/plans/unification-survey-plan.md`
   and `docs/measurements/widget-practices-survey-2026-08-14.md` still name the old members:
   the first two are records U3 points at this plan, the third is a dated snapshot. Leave all
   three.)
3. Build: `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` (in
   the background; about a minute). Expect `BUILD OK` and `0 violations` at the log's end. The
   gates this unit meets are §1.7's; a finding from any of them means a patch did not land as
   written: go back to step 2, do not adjust a number.
4. The person's path, on the edits. From `Fizzygum-tests`:
   `node .scratch/tooltip-run/person-scenario.js`. Expect the "after" column of §0.3, line for
   line as `prototype/results/person-planned.txt`, `page errors: 0`.
5. The new test. From `Fizzygum-tests`:
   `node scripts/run-macro-test-headless.js SystemTest_macroATooltipComesOfARest`, then with
   `--pointer=finger`. Expect on both: every claim PASS, and one FAIL, "no screenshots like this
   one", for the picture it has no reference of. Then capture it, on both pointers:
   `node scripts/capture-macro-test-references.js SystemTest_macroATooltipComesOfARest --dprs=1,2`
   and the same with `--pointer=finger`. Each ends `DONE — references captured + verified`. The
   four data hashes are §5.5's (they are in the file names it writes); one that differs is a
   finding. LOOK at the dpr 1 picture of each pointer (Appendix C says what it must show).
6. The six pictures that move (§5.3). From `Fizzygum-tests`, in the background with a log, one
   after the other (each recaptures, then runs the whole suite at both densities as its gate:
   about 12 minutes each):
   `node scripts/recapture.js --dprs=1,2 SystemTest_macroADockPreviewLiesInItsHost SystemTest_macroDockPreviewIsTheBandItMakes SystemTest_macroSecondBandJoinsItsSide SystemTest_macroToolbarDocksAtTheDepthItFloatsAt SystemTest_macroInspectorShowsAValueAsCode SystemTest_macroInspectorGreyedVerbsSayWhy > /tmp/tooltip-recapture-mouse.log 2>&1`,
   then the same command with `--pointer=finger` after `--dprs=1,2`, to
   `/tmp/tooltip-recapture-finger.log`. Each must end
   `VERDICT: ✅ RECAPTURE COMPLETE — the full suite is GREEN at every recaptured density`.
   **If a gate names any other failing test, stop: that is a picture this plan did not measure
   moving (§0.5 step 5). Capture nothing more and report it.**
7. Are the moved references the measured ones? From the workspace root:
   `node Fizzygum/docs/plans/tooltip-declared-affordance/prototype/check-moved-references.js`.
   Expect its last line `OK — the references that moved are the ones measured, each with its
   hash, and no other` (28 pictures added, 24 replaced). Then LOOK at the dpr 1 mouse picture of
   each of the six, beside §5.3's description: in four a small tooltip is gone and nothing else
   differs; in two the inspector's member list rests one row away.
8. Each rule bites. From `Fizzygum-tests`:
   `node .scratch/tooltip-run/make-plants.js`, then `node .scratch/tooltip-run/run-plants.js`
   in the background with a log (about 8 minutes: 17 plants, both pointers). Expect its last
   line `every plant applied, and the control passed`, `faithful` PASSED on both pointers, and
   under the mouse every other plant FAILED on the claim Appendix C names for it, as
   `prototype/results/plants.txt`. Under the finger only `held-button-does-not-suppress` fails
   (a finger is shown no tip by that rule's work, and the others have nothing to show).
9. The follower proof (a test's leak is seen only at the next test's reset). From
   `Fizzygum-tests`:
   `node scripts/run-sequence-headless.js SystemTest_macroATooltipComesOfARest SystemTest_macroBasicWorldMenuAndBubble`,
   then
   `node scripts/run-sequence-headless.js --pointer=finger SystemTest_macroATooltipComesOfARest SystemTest_macroNoPointerRestsBeforeTheFirstTouch`.
   Both exit 0 and print no line holding `WORLD_INVENTORY_`.
10. The speed axis (§9, trap 1): the tooltip's wait is real time, and a gesture at normal speed
    is 33 times longer than at the suite's. From `Fizzygum-tests`, in the background:
    `node scripts/run-all-headless.js --speed=normal --clock=virtual --shards=6 > /tmp/tooltip-normal-speed.log 2>&1`
    (about 3 minutes). Its summary's `failed tests` line must name exactly the three tests
    today's build fails at that speed, none of them a tooltip's
    (`macroDragEmbedWindowTransitNeverArms`,
    `macroDragEmbedRepositionNestedWindowStaysWithoutDwell`,
    `macroAScreenshotMidGestureHoldsNoTime`: §5.4), and no other. The run exits 1 for those
    three: read the line, not the exit code.
11. The two checks the presuite does not hold. The boot smoke's fixture changed (§1.7), and its
    bite-proof runs only in the gauntlet's `selftests` leg: from `Fizzygum-tests`,
    `node scripts/smoke-boot-selftest-headless.js > /tmp/tooltip-smoke-proof.log 2>&1` in the
    background (about 7 minutes: 56 cases, each a boot or several; exit 0, its last line
    `[smoke-boot] SELFTEST PASS — 56 cases`). Then the production image:
    `/Users/davidedellacasa/code/Fizzygum-all/fg homepage > /tmp/fg-homepage-run.log 2>&1` in the
    background (about 2 minutes; `HOMEPAGE EXIT=0 OK` in `/tmp/fg-homepage.verdict`). It leaves a
    production tree in `Fizzygum-builds/latest`; step 13's presuite builds the dev tree again.
12. The docs, in this commit: `u1-docs.patch` carries them, woven in and in the present tense;
    Appendix B.7 says what each edit is. Read what you applied in
    `docs/architecture/input-and-gestures.md` (the section "The tooltip: what a rest earns"),
    `docs/architecture/layout.md` (the cycle's reconcilers),
    `docs/architecture/serialization-duplication-reference.md` (the ephemerals) and
    `docs/architecture/widget-authoring-guidelines.md`, and in `Fizzygum/CLAUDE.md` (the
    teardown's obligation (B) no longer names a timer registry: the file is SHORTER than it was,
    and `u1-buildSystem.patch` banks the new size as its ceiling, 35643). Then
    `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: expect one line
    beginning `OK — `.
13. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
    background (~6 min). Expect `PRESUITE EXIT=0 OK` in `/tmp/fg-presuite.verdict`, every leg
    PASS.
14. Commit both repositories (`git add -A` in each after reading `git status`: Fizzygum must show
    only the files of the three patches; Fizzygum-tests the files of `u1-tests.patch`, the new
    test's directory, and the references of step 7: 28 new pictures and the 24 they replace,
    each a `.png` with its `.js` twin). Fizzygum-tests may show up to 36 more `.js` files
    modified, the RECORDS of the six tests' other shots: a recapture rewrites the record of
    every shot of the tests it names, and a record carries the capture machine's display as
    provenance (Appendix A.4). Their pictures and names are unchanged, which step 7's check
    has already held (it fails on any `.png` git sees changed): commit them as they come.
    Suggested messages, each to a file and committed with `git commit -F`:

    ```
    The tooltip is declared by the hand and reconciled by the world

    A widget states its words (toolTipMessage) and nothing calls its tooltip
    up or takes it down. The hand keeps the pointer's stay on the innermost
    carrier under it and declares the tip once the pointer has stood still
    there for toolTipDelayMs on the hold's clock, counted from its last move,
    while it is free and no press has spent the stay;
    WorldWdgt.reconcileToolTip keeps one ToolTipWdgt equal to what is
    declared, an ephemeral overlay that follows its widget and stays over a
    raised window. Gone: the browser timer and its registry, the list of
    open tips and its ten destroys, the type test in Widget._addNoSettle,
    and the fork that gave a playing test a path a person never took. A test
    asks for a tip by resting the pointer
    (MacroToolkit.restPointer_InputEvents).

    Unit U1 of docs/plans/tooltip-declared-affordance. Presuite: <its verdict line>.
    ```

    ```
    Tests: a tooltip comes of a rest

    The fifteen tests whose pictures hold a tooltip rest the pointer before
    the shot, and every such picture is unchanged; two more rest it before a
    claim. Ten tests no longer read or call the list of open tips. Six
    pictures are recaptured: four lose a tooltip that showed behind a
    carried toolbar, two show an inspector's member list one row shorter
    (Widget lost a method). New: SystemTest_macroATooltipComesOfARest, each
    rule read as a value and proven by a plant. The two rigs' fixtures open
    what the world keeps now.

    Unit U1 of Fizzygum's docs/plans/tooltip-declared-affordance. Presuite: <its verdict line>.
    ```

### U2. One surface answer: `keepsArrivalsAsPaint`

Both repositories; no behaviour changes and no picture moves (§5.6).

1. From the Fizzygum repository root: `git apply --check` then `git apply`, for
   `docs/plans/tooltip-declared-affordance/patches/u2-src.patch` and `u2-docs.patch`. From the
   Fizzygum-tests root, the same for
   `../Fizzygum/docs/plans/tooltip-declared-affordance/patches/u2-tests.patch`. Then
   `git status --short` in each: Fizzygum shows 10 modified files (6 of `u2-src.patch`, 4 of
   `u2-docs.patch`), Fizzygum-tests 4.
2. Confirm:
   `grep -rnE 'stampsDroppedWidgets|keepsMarksAsPaint' Fizzygum/src Fizzygum/buildSystem Fizzygum/docs/architecture Fizzygum/docs/plans/paint-app-plan.md Fizzygum-tests/tests Fizzygum-tests/scripts Fizzygum-tests/Automator-and-test-harness-src --include='*.coffee' --include='*.js' --include='*.md'`
   prints nothing, and
   `grep -rn 'keepsArrivalsAsPaint' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'` prints
   nine lines: two answers (`PanelWdgt` false, `StretchableCanvasWdgt` true) and seven askers
   (`PanelWdgt` twice, `MarkWdgt` three times, `ActivePointerWdgt.landingWouldBakeColdText` and
   `StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets`, those two through `?()`).
   Appendix B.8 has each edit. (The survey and BACKLOG still name the two old names: U3.)
3. `fg doc-narration`, never piped: `OK — `.
4. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
   background. Expect `PRESUITE EXIT=0 OK`. **No reference is captured in this unit.** A picture
   that moves is a finding: stop and report (the member lists of `PanelWdgt` and
   `StretchableCanvasWdgt` change by one renamed row and one row gone; MEASURED, no test shows
   either row).
5. Commit both repositories. Suggested messages:

    ```
    A surface is asked once whether it keeps what arrives as paint

    stampsDroppedWidgets and keepsMarksAsPaint were one answer under two
    names, and no class answered them differently: a drawing takes a finished
    mark and a dropped widget into its painting, every other surface keeps
    both as widgets. One name stays, keepsArrivalsAsPaint, answered where the
    marks' answer was and asked by all five askers.

    Unit U2 of docs/plans/tooltip-declared-affordance (the unification
    survey's section 2). Presuite: <its verdict line>.
    ```

    ```
    Tests: three tests name the one surface answer

    Prose only: the metadata of three tests and one macro comment named
    stampsDroppedWidgets or keepsMarksAsPaint.

    Unit U2 of Fizzygum's docs/plans/tooltip-declared-affordance.
    ```

### U3. The audits, the ledger, the gauntlet, the close

Fizzygum only, and docs only: after this unit's gauntlet NOTHING under `src/`, `buildSystem/`,
the tests or the harness may change. If something there must, the gauntlet is owed again.

1. The four gauntlet-only audits, by name, on the tests that hold or read a tooltip (the 21 of
   §1.8, the six of §5.3 and the new one: `prototype/results/tooltip-tests.txt`, one name a
   line), from `Fizzygum-tests`, one at a time. The list is one comma-separated word, built in
   the same command:
   `L="$(paste -sd, ../Fizzygum/docs/plans/tooltip-declared-affordance/prototype/results/tooltip-tests.txt)"; node scripts/island-truth-gate.js --tests=$L`,
   then the same with `node scripts/tier-naming-audit/tier-naming-gate.js`,
   `node scripts/notification-settle-audit/settle-gate.js` and
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exit 0 (about three minutes in all for the 24 tests;
   MEASURED on the scratch copy, §5.4); exit 2 means it measured nothing. They are run here so
   that a fault of theirs is met before the 55-minute run, not in it.
2. `docs/BACKLOG.md`, by `docs/README.md`'s rules 2 and 5:
   - This plan's one item, the survey's §4 and §2 lines, and the two defects this arc fixes
     (the inspector browser's "Filed by the inspector browser's U4: raising a window puts it
     over a tooltip that is showing…" and "**Under a finger a tooltip comes up after a tap**…")
     move VERBATIM into a new section of this plan, placed just before "## 12. References" and
     titled `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`, each beside how it
     closed (the commit of the unit that did), the survey's lines marked as filed under the
     survey's section and the two defects as filed under the inspector browser's. This plan's
     BACKLOG section then has no open item: remove it from BACKLOG.md entire, heading and
     AUTHORED paragraph too, the paragraph going to that ledger.
   - The survey section's status paragraph in BACKLOG.md: "§4 and §2 have their plan" becomes
     "§4 (but for its labels' plate) and §2 are done".
   - The survey's line "§4, the other half…" (the labels' plate, ⛔ the owner's) STAYS: it is
     open. So does the line under "One line each" on the three tests that fail at normal
     speed (§11): it is not this arc's to close.
   - `docs/plans/inspector-browser-plan.md` has a section "### Under a finger a tooltip comes up
     after a tap", the second defect's detail. Add ONE line at its top, in that plan's voice:
     `CLOSED 2026-12-26 by docs/archive/tooltip-declared-affordance/tooltip-declared-affordance-plan.md (U1): a finger is shown no tooltip.`
     (with the day of U1's commit) and leave its text, which is that arc's record.
   - Leave every other line of BACKLOG.md as it is.
3. `docs/plans/unification-survey-plan.md`: §4's STATUS paragraph says DONE but for the labels'
   plate, with the date and the path this plan has once archived,
   `docs/archive/tooltip-declared-affordance/tooltip-declared-affordance-plan.md`; §2's says
   DONE the same way (see how §9's STATUS reads); the header's STATUS paragraph counts both.
   In §2's and §4's own text the old member names stay: they are what the survey measured.
4. `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: expect one line
   beginning `OK — `.
5. ONE `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in
   the background (~55 min). Kill the legacy screensaver first if `fg status` names it. Expect
   `GAUNTLET EXIT=0 OK` in `/tmp/fg-gauntlet.verdict`, every leg PASS. A leg that fails names
   itself; run that leg alone to place the fault.
6. The close, which the workspace's `.claude/skills/close-arc/SKILL.md` describes; read it, and
   where it differs from this step, this step stands (the run is unattended):
   - `git mv docs/plans/tooltip-declared-affordance docs/archive/tooltip-declared-affordance`;
     the status stamp at the top of this file (CLOSED, the date, UA's, U1's and U2's commits in each
     repository, the gauntlet's verdict line); the `docs/archive/INDEX.md` line, shaped as its
     neighbours; an "As built" section of what this plan did not foresee, before the ledger.
   - The pointers to this plan's old path, outside the plan's own directory (whose text is the
     record and keeps the paths it was written with):
     `grep -rn 'plans/tooltip-declared-affordance' Fizzygum/docs Fizzygum/src Fizzygum/buildSystem Fizzygum-tests/tests Fizzygum-tests/scripts Fizzygum-tests/Automator-and-test-harness-src | grep -v 'archive/tooltip-declared-affordance/'`
     prints, after steps 2 and 3, the one BACKLOG line that stays open and names this plan
     (the three tests at normal speed, under "One line each"): point it at the archive path, and
     any other doc line it prints. The new test's `provenance` names the archive path already
     and the ratchets' notes name no path, so no test and no gate is edited here.
   - The memory note: the session's memory directory holds `tooltip-declared-affordance-arc.md`
     and its line in `MEMORY.md`. Update both: the arc is DONE, the commits, what it learnt that
     a later session would otherwise learn again.
   - `fg doc-narration` again (the moves changed docs): the same `OK — ` line.
   - Where the ritual asks for an END-OF-ARC REVIEW and to WAIT for approval: your final report
     IS the review, and this run's grant stands in place of the wait. Commit Fizzygum (one
     commit: the ledger, BACKLOG, the survey, the inspector browser plan's one line, the move,
     the stamp, the INDEX line), on the green gauntlet and the green `fg doc-narration`.
     Suggested message:

    ```
    Docs: the tooltip is declared and reconciled; the plan archived

    BACKLOG: the plan's item, the survey's §4 and §2 and the two tooltip
    defects the inspector browser filed are closed into the plan's ledger.
    The survey's §4 is done but for its labels' plate (the owner's), §2 is
    done. The plan moves to the archive with what it did not foresee.

    Unit U3 of the tooltip-declared-affordance plan. Gauntlet: <its verdict line>.
    ```

   **Do not push.** Report the commits of each repository and stop.

---

## 8. Verification protocol (the commands)

- Orient: `/Users/davidedellacasa/code/Fizzygum-all/fg status`.
- A unit: `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1`
  with the Bash tool's `run_in_background: true`; wait for the notification; read
  `/tmp/fg-presuite.verdict`. Never pipe the call; never poll in a foreground loop. A long run
  that `fg` REFUSES at once (exit 2) because the legacy screensaver is running is no failure:
  run the kill the refusal prints, and launch it again.
- One test: from `Fizzygum-tests`, `node scripts/run-macro-test-headless.js SystemTest_<name>`
  (add `--dpr=2`, `--pointer=finger`, `--drive=script`, `--speed=normal`,
  `--prelude=/abs/plant.js`).
- The tests that hold or read a tooltip, alone (~1 min), from `Fizzygum-tests`:
  `node scripts/run-all-headless.js --tests=$(paste -sd, ../Fizzygum/docs/plans/tooltip-declared-affordance/prototype/results/tooltip-tests.txt)`,
  and the same with `--pointer=finger`.
- The suite at a person's speed (~3 min), from `Fizzygum-tests`:
  `node scripts/run-all-headless.js --speed=normal --clock=virtual --shards=6`. Three tests fail
  there today for reasons that are not a tooltip's (§5.4); the arc must add none.
- What a person is shown, on the product page with the real clock: from `Fizzygum-tests`,
  `node .scratch/tooltip-run/person-scenario.js` (U0 copies it there).
- Look at a failure: `/Users/davidedellacasa/code/Fizzygum-all/fg diffpage SystemTest_<name>`.
- Recapture: `node scripts/recapture.js --dprs=1,2 <names>` from `Fizzygum-tests`, then the same
  with `--pointer=finger`; only the six tests of §5.3, only in U1. A new test's references:
  `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, and with `--pointer=finger`.
- The production image: `/Users/davidedellacasa/code/Fizzygum-all/fg homepage` (U1, step 11),
  and the boot smoke's bite-proof beside it: from `Fizzygum-tests`,
  `node scripts/smoke-boot-selftest-headless.js`.
- The paint audit on the real clock, as the gauntlet's two legs play it (UA, step 7): from
  `Fizzygum-tests`, `node scripts/run-paint-audit.js --shards=4`, and the same with
  `--drive=script`. One test under it: `--shards=1 --tests=SystemTest_<name>`. What a failure
  of it is made of: add
  `--prelude=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/tooltip-declared-affordance/prototype/plant-audit-offender-boxes.js`,
  which prints, for each offender, how many pixels the full repaint changed, the box they lie
  in and whether text was still settling at the read.
- The docs: `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, a few seconds, never
  piped. Green is one line beginning `OK — `; anything else names the doc and the line.
- The arc: `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`,
  once, at the end.
- A build is needed after any edit under `Fizzygum/src`, `Fizzygum/buildSystem` or the harness;
  tests and references are served through a link and need none. `fg presuite` builds.
- The guard hook refuses a shell command that changes directory to anything but `Fizzygum-tests`
  and then names one of its scripts: change directory to `Fizzygum-tests` for those, in the same
  command.
- zsh does not split an unquoted variable into words: write a command's flags out, never keep
  several in one variable.
- **Never edit a source, a test or a gate while a build, a suite or a gauntlet is running**: a
  running operation owns its inputs.

---

## 9. Central risks and traps

1. **Speed, the trap this plan fell into once.** The tip's wait is real (non-scaled) event time,
   and a gesture's span is scaled: at normal speed a walk lasts 33 times what it lasts in the
   suite. The plan's first prototype counted the wait from the pointer's ARRIVAL on the host;
   it passed the presuite and failed one test at `--speed=normal`, where a one-second walk onto
   a toolbar cell was still delivering moves 542 ms after it entered the cell (§5.4). The
   design counts from the last move for that reason (§3.5), and U1's step 10 runs the suite at
   normal speed to hold it. If you change how the wait is counted, run that step again before
   anything else.
2. **A wait and then a move is a rest.** `yield 600` on a carrier raises nothing; the next
   pointer event at that same place does (a walk's first sample, or a walk to where the pointer
   already stands, which is one event). The tip then stands until the pointer leaves the widget.
   MEASURED: no existing test's picture or claim depends on it (the suite is green on both
   pointers with only §5.3's pictures moved), but a test you write or touch may. The fix is
   never a longer or shorter wait: it is to say what the test means, a rest
   (`@restPointer_InputEvents()`) or a walk away first.
3. **A tip can be declared and withdrawn inside one cycle**, and then no `ToolTipWdgt` is ever
   made: the world reconciles the cycle's last word. So a test reads the tip only once the
   queue has drained (`yield "waitNoInputsOngoing"`), and nothing may count how many tips were
   made. The new test reads what stands on the desktop, never a counter.
4. **Both spends are needed** (§3.2): the press's for a stroke that is taken away, the
   release's for a stay that began under a held button. Removing either passes every existing
   test and fails only the new one (plants `press-does-not-spend`, `release-does-not-spend`).
5. **`ToolTipWdgt.castsShadow: -> true` holds 25 pictures.** An overlay casts no shadow
   (`Widget.castsShadow`), and the tip became one. Without that line every picture with a tip
   in it moves, all in the same way: a recapture would bake a tip with no shadow.
6. **`ToolTipWdgt._showsChildAsAPicture`** keeps a pointer over the tip's words from landing on
   the text inside it. `isEphemeral()` excuses the tip from the hit test, not its children.
   Plant `tip-words-take-the-pointer`.
7. **Two pictures depend on how many methods `Widget` has** (§5.3: the inspector's member list
   of a rectangle). If the tree you run on has gained or lost a `Widget` member since
   `4acde8a8`, those two come out with other hashes than §5.3's and
   `check-moved-references.js` says so. That is the tree having moved, not this arc: LOOK at the
   two pictures (the list one row from where it was, nothing else), record the hashes you got
   in "As built", and go on. Any OTHER picture off its hash is a finding.
8. **The dated notes** in the two ratchet files carry `2026-12-26` (§7's preamble).
9. **Two rigs staged a tip by hand**, with `new ToolTipWdgt(...).openAt(...)`, inside
   `page.evaluate` bodies that no CoffeeScript-aware search finds. U1's tests patch carries
   both: `serialization-roundtrip-headless.js` declares a tip raw and drives the real
   reconciler once (so `world.toolTipWdgt` is a slot its teardown check then sees let go), and
   `smoke-boot-headless.js` pops the desktop's context menu instead, with its bite-proof
   planting `WorldWdgt.prototype.buildContextMenu` (the desktop's menu alone: a plant on a
   menu's `popUpAtHand` also stops the menu the still finger's hold opens, and the proof then
   fails on a rule it did not plant, which the authoring met). Neither runs in the presuite's suites: the first
   is the `serialization` leg, the second is `fg homepage` and the gauntlet's `selftests` leg,
   which is why U1's step 11 runs them. A rename of `toolTipDeclared` or `toolTipWdgt` must
   reach the tests repository's `scripts/` too.
10. **The plants take about 8 minutes** for 17 rules on two pointers: run them in the background
   with a log. A plant that says `PLANT_NOT_APPLIED` measured nothing (exit 2).
11. **A finger run shows no tip anywhere**, by rules that are not about fingers. A finger test
   that starts failing with a tip in its picture means one of those rules broke (most likely
   the held button's), not that fingers need a rule.
12. **A paint leg that fails in the gauntlet and passes alone** is the family UA mends (§5.9),
   and the first gauntlet of this plan's proving met it in a test the arc does not touch. With
   UA in, a `paint` or `paint-script` `FAIL(passed-alone)` is a finding to REPORT, also when
   the one more run the start prompt allows comes out green: copy
   `/tmp/fg-<leg>.parallel-fail.log` into this plan's `prototype/results/`, name the test it
   names in "As built" and in your final report, and say whether the test types text and
   takes no screenshot after it (this family) or not (a dropped invalidation, which is what
   the audit exists to find).
13. **UA's wait must not outlive a test.** Under the audit a test whose macro is done stops
   only once the screenshot gate lets a read through. A test that ended with text that never
   settles would never stop, and the runner would name it `STALLED`. MEASURED: none does (the
   audit by script and by events over the whole suite, §5.9). If one ever does, the fault is
   the text that never settles, not the wait.
14. **The call-separation baseline needs the new test in place.** U1 banks 96 → 95 because the
   new test asks `Widget.isInForeground` (B.6), and that gate's census reads the tests. With
   U1's buildSystem patch applied and the new test's directory missing from `tests/`, the
   build fails on `[U] QUERY … EXCEEDS the baseline`: put the directory back (U0's step 4),
   do not move the baseline.

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

1. **The wait counted from the pointer's arrival on the widget** (today's countdown, and this
   plan's first prototype). FALSIFIED by measurement: at `--speed=normal` the suite on that
   prototype failed four tests where today's build fails three; the fourth,
   `macroDimmedToolCellStaysDarkUnderThePointer`, claimed "no tooltip is up yet" after a
   one-second walk onto a cell and found one, declared 542 ms after the pointer entered the
   cell (`prototype/results/normal-speed-arrival-rule.txt`). At the suite's speed the same walk
   lasts 30 ms and the test passes. Shortening that one test's walk would fix one test and
   leave every later walk onto a carrier with the same fault.
2. **A tip that goes at the pointer's next move and comes back after another rest.** It passes
   the whole suite on both pointers and at normal speed (MEASURED, the plan's second prototype:
   `prototype/results/suite-tip-goes-at-a-move.txt`), so nothing but feel decides, and today
   decides it: a tip stays while the pointer moves within its widget (§0.3 row 11). The new
   test holds that (plant `tip-goes-at-a-move`).
3. **While a test plays, let time alone raise the tip** (the per-cycle check reading the
   macro's due clock, as it reads the cycle clock for a person). Then the cycle a tip appears
   in depends on how the cycles fall, which is the fault the hold's rule exists to exclude
   (Fizzygum-tests `DETERMINISM.md`). Plant `time-alone-decides` shows the claim it breaks.
4. **Keep the tooltip's own fork on "a test is playing"** (a tip at once under the harness). It
   is why the finger's tip-after-a-tap and the tip left behind were never seen by a test:
   under a playing test none of the code a person runs ran (§0.4, reframe 2).
5. **Keep declaring a tip while a button is held or a payload is carried**, to keep four
   pictures as they are. The four held a tip by accident, behind a toolbar being carried to
   its dock (§5.3), and no test's subject is such a tip. A tip says what a press here would
   do; a pointer mid-press or mid-carry cannot press.
6. **Keep every picture by NOT adding rests**, recapturing the 25 pictures without their tips.
   A mass recapture for no gain: the tips in those pictures are what the tests show (a
   greyed verb's reason, a control's name), and a rest keeps each byte for byte (§5.2).
7. **End the stay at a press** (no `spent` flag: a press ends the stay, the next dispatch
   begins a new one). Then a click on a button is followed by the button's tip half a second
   later, the pointer never having left. Today's ten calls exist to prevent exactly that.
8. **Only the release spends.** A press whose stroke is taken away (`pointercancel`) has no
   release, and a mouse's over-list survives it: the tip comes back at once. Plant
   `press-does-not-spend`.
9. **A `pointerCanRest()` test in the declaration**, to say outright that a finger gets no
   tip. It would be a second statement of what three rules already give (a stroke is a press;
   a lifted finger is over nothing), and MEASURED: with the declaration as it is, the suite
   under a finger shows no tip in any picture and the new test's finger run reads "none" at
   every claim. A rule that nothing can violate is not written twice.
10. **Several tips at once** (keep a list). Today a tip that opens takes the others down
   (`ToolTipWdgt.openAt` calls `destroyToolTips`), so there is never more than one; the list
   was the mechanism's, not the product's.
11. **A reconciler per carrier** (each widget keeps its own tip). 58 files would each grow a
   lifecycle; the hand already knows the one widget the pointer rests on.

---

## 11. Out of scope, and what to file

- **A plate under the drag's label and the pin-out labels** (the survey's §4, second half:
  the tooltip's plate as the one look of every label by the pointer). It changes what a person
  sees in pictures the owner has ruled on before, so it is the owner's: filed in
  `docs/BACKLOG.md` under the survey's section as a ⛔ line, and untouched here.
- **What a finger gets instead of a tooltip.** Today's (a tip after a tap, with no finger
  there) is a defect and goes. A design for touch (a tip on press-and-hold, a caption, nothing)
  is not asked for; `docs/BACKLOG.md`'s line on it closes with this arc and no new one is
  filed, since nothing is known to be wanted.
- **The delay as a person's preference.** `toolTipDelayMs` sits in `PreferencesAndSettings`
  beside the other recognition windows; no menu sets it and none is added.
- **The three tests that fail at normal speed today** (`macroDragEmbedWindowTransitNeverArms`,
  `macroDragEmbedRepositionNestedWindowStaysWithoutDwell`,
  `macroAScreenshotMidGestureHoldsNoTime`) fail for reasons of their own, before and after this
  arc alike (§5.4). Nothing in `docs/BACKLOG.md` named them, so this plan's own BACKLOG edit
  files one line for them under "One line each"; U3 leaves it open and re-points it at the
  archived plan.

---

## As built (2026-12-26): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited, no gate asked for a number the grants do not name, and
every figure a unit asks to compare was the one given but the cycle counts below: the new test's four references and the
24 replaced pictures by their hashes, the 34 plant runs, the person's scenario line for line, and the three tests that
fail at normal speed. No other picture moved. What follows is the rest.

**A cycle count is the boot's, not the test's (UA).** Step 2 met the fault with its box, its 204 pixels and its
`textDirty` as written, but the test stopped in cycle 37 where the plan says 38, and every count of that run was one
lower. A macro starts after 200 ms of wall clock, so the cycle it starts in depends on how fast the page booted. What
holds is the relation: the stop one cycle after the repaint was asked for before UA (36, 37), two after it (37, 39).

**Checks ran side by side**, where the steps say one after another, within the machine's 16 browsers: the plants of
step 8 in groups, the followers of step 9, the two recaptures' gates, the smoke's bite-proof and the suite at normal
speed (U1), and U3's four audits at four browsers each, the quarter of the width the gauntlet gives a leg. Each wrote a
directory or a log of its own, and none failed for the company. What rebuilds `latest` (`fg homepage`, a presuite) ran
alone.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3722 s, 673 tests in every whole-suite leg (654 under the
finger), no failure and no picture moved. `paint` and `paint-script`, the family UA mends (§9, risk 12), each read 0
offenders of 673, in the run and not alone. Nothing under `src/`, `buildSystem/`, the tests or the harness changed after
it. The presuites closed UA in 376 s, U1 in 409 s and U2 in 424 s.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The section's own paragraph, as it stood there: AUTHORED 2026-12-25, the unification survey's §4 with its §2 as a rider, with a prototype that changes no source (`prototype/` beside it) and the plan's own edits proven on a copy of both repositories (`patches/` beside it). A widget states its words and the hand decides when they show: the browser timer, the list of open tips and the fork that kept tests off a person's path go; a tip follows its widget and stays over a raised window, and a finger is shown none. The half second is counted from the pointer's last move. Its first unit, UA, is not of the survey: the proving met a fault of the paint audit (it read a test's end before its letters were in, the plan's §5.9), and UA makes that read wait. No decision is open (its §6).

- [x] §7's units UA and U1 to U3 (Small to Medium), by the start prompt of its Appendix D: the paint audit's read waits for a test's letters, the tooltip declared and reconciled, one surface answer, docs and close — CLOSED 2026-12-26: UA is Fizzygum-tests `c8d638f819`, U1 is Fizzygum `f3bafb6a` with Fizzygum-tests `bb8a436cb1`, U2 is Fizzygum `520e39a6` with Fizzygum-tests `ab7ebce6cf`, and U3 is the commit that archives this plan.
- [x] §4 (Small to Medium): the tooltip joins the affordances declared and reconciled each cycle; its browser timer and its tests fork go; it has its plan (`plans/tooltip-declared-affordance/`), which builds all of it but the labels' plate (Filed under the survey's section, `plans/unification-survey-plan.md`.) — CLOSED 2026-12-26 by U1 (Fizzygum `f3bafb6a`, Fizzygum-tests `bb8a436cb1`): the hand declares the tip the pointer's rest has earned and the world reconciles one to it. The labels' plate stays open in BACKLOG, the owner's.
- [x] §2 (Small): `stampsDroppedWidgets` and `keepsMarksAsPaint` are one surface answer under two names; it has its plan (`plans/tooltip-declared-affordance/`, its U2) (Filed under the survey's section, `plans/unification-survey-plan.md`.) — CLOSED 2026-12-26 by U2 (Fizzygum `520e39a6`, Fizzygum-tests `ab7ebce6cf`): one name, `keepsArrivalsAsPaint`, asked by all five askers.
- [x] Filed by the inspector browser's U4: raising a window puts it over a tooltip that is showing (`Widget._bandAboveMe` counts pop-ups and ephemeral overlays above a window, not tooltips) — low, reachable (§5.8, As built in U4). (Filed under the inspector browser's section, `plans/inspector-browser-plan.md`.) — CLOSED 2026-12-26 by U1 (Fizzygum `f3bafb6a`): the tip is one of the ephemeral overlays `Widget._bandAboveMe` counts, so a raised window stays under it (`SystemTest_macroATooltipComesOfARest`, claim 4 and its picture).
- [x] **Under a finger a tooltip comes up after a tap** — a tap whose press opens nothing (a list's Remove; a disabled button that has no reason to say) leaves the tip's countdown running, so the tip shows ~500 ms later with no finger there and stays until the next press; a greyed verb's bubble cancels it — reachable, low. (Filed under the inspector browser's section, `plans/inspector-browser-plan.md`, whose section of that title has the detail.) — CLOSED 2026-12-26 by U1 (Fizzygum `f3bafb6a`): no countdown is left to run; a finger's stroke is a press, during which no tip is declared, and once it lifts nothing is under it.

---

## 12. References

- `docs/plans/unification-survey-plan.md` §4 and §2: the two proposals this plan builds.
- `docs/architecture/input-and-gestures.md`: the hand's dispatch, the hold's clock, a finger's
  absence; after U1, "The tooltip: what a rest earns".
- `docs/architecture/layout.md`: the world cycle and its reconcilers before paint.
- `docs/architecture/serialization-duplication-reference.md`: the ephemerals a save and a copy
  leave out; the teardown's two obligations.
- `docs/architecture/widget-authoring-guidelines.md`: `toolTipMessage` as a declaration.
- `docs/architecture/lint-and-static-checks.md` §3b: a gate finding is answered by its class
  (a budget may be raised in the same change, with its dated reason).
- `docs/archive/marks-as-widgets/marks-as-widgets-plan.md`: the tool's feedback as a declared,
  reconciled overlay, the model for the tip (`toolFeedbackDeclared`, `reconcileToolFeedback`).
- `docs/archive/control-drag-declared-meaning/control-drag-declared-meaning-plan.md`: the arc
  before this one, and this plan's shape.
- `docs/plans/inspector-browser-plan.md`, "Under a finger a tooltip comes up after a tap" and its
  U4's "As built": the two defects this arc closes.
- `Fizzygum-tests/DETERMINISM.md`: "Speed-invariant references" (the rule that settled how the
  wait is counted); bug-class B (timers); the hover look's case law, which the tooltip joins;
  §3e, the rule a pixel read keeps (the frame finished and the text settled), which UA makes
  the paint audit keep, and after UA §3r, its case.
- `Fizzygum/src/macros/CLAUDE.md` ("Playback speed", "Drive mode") and
  `Fizzygum/src/macros/MACRO-PATTERNS.md`: what a test's speed scales and what it does not; the
  rest.
- `Fizzygum-tests/CLAUDE.md`: the runners, the plant rail (`--prelude=`), the finger and drive
  axes, the reference set.

---

## Appendix A. The prototype, the scratch copy, and what each measured

Everything here was run on 2026-12-25 on a 16-core Mac, on Fizzygum `4acde8a8` and Fizzygum-tests
`d59fbabca9`. The transcripts are in `prototype/results/`.

### A.1 The files

| file | what it is |
|---|---|
| `prototype/person-scenario.js` | boots the PRODUCT page (`index-sw.html`), builds a window and a rectangle that carries a tooltip, and prints what a person is shown after each act (§0.3). `--build=/abs/Fizzygum-builds/latest` picks the build, `--prelude=` installs a page script. It runs on today's tree and on the planned one alike |
| `prototype/today-with-the-rest-verb.js` | a page plant for TODAY's build: lends its toolkit `restPointer_InputEvents` and its preferences `toolTipDelayMs`, so the new test can play on today's tooltip (U0 step 4) |
| `prototype/make-plants.js` | writes 17 page plants beside itself (`plant-<rule>.js`), each taking one rule out of a build that carries the plan's edits; `faithful` takes none (the control) |
| `prototype/run-plants.js` | plays the new test under each plant on each pointer and prints every claim that failed. Exit 2 when a plant did not apply or the control failed |
| `prototype/check-moved-references.js` | after U1's captures: are the reference pictures git sees added and deleted exactly the measured ones, each with its hash (`results/moved-references.json`)? PROVEN to bite: on a clone holding the scratch copy's references it says OK; with one stray picture added, with another shot's picture changed, and with a moved picture under another hash, it says NOT AS MEASURED and names the file |
| `prototype/plant-no-tips.js` | census plant for TODAY's build: no hover raises a tip. The tests that fail under it are the tests that hold or read a tooltip (§1.8) |
| `prototype/plant-nested-carriers.js` | census plant for TODAY's build: says `TIP_NESTED_CARRIERS` when the over-list holds two carriers (§5.8) |
| `prototype/plant-log-tips.js` | an instrument for the PLANNED build: prints every tip the reconciler makes, with the event time and the time the pointer came to stand where it stands. It found the speed fault (§5.4) |
| `prototype/plant-atlas-lands-before-stop.js` | a page plant for the paint audit's runner, on any build: it places the landing of the glyph atlases `SystemTest_macroIconYieldsOffItsPicture` asks for in the frame before the test's stop, and prints what the audit's check then read (pixels, box, whether text was settling, its own log). UA's steps 2 and 5 run it |
| `prototype/plant-audit-detail.js` | the instrument alone, for `SystemTest_macroIconYieldsOffItsPicture`: what the audit's check read, what stood on the world, the pointer, the tooltip's state, the test's events. It read the failure met under load (§5.9); the plant above carries a copy, the `--prelude=` rail taking one file |
| `prototype/plant-audit-offender-boxes.js` | an instrument for the same runner, whole suite: for each offender, the count and box of the pixels a full repaint changed and whether text was settling at the read (§8, §9 risk 12) |
| `prototype/plant-gap-and-boxes.js` | the census of §5.9: for EVERY test, the atlases it still waits for at its stop are placed in the frame before it; with the instrument above, and one line for each test that asked for an atlas while it played |
| `prototype/pngdiff.js`, `prototype/crop.js` | where two pictures differ (count, box, clusters), and an enlarged crop to look at; used for §5.3 |

The units use the first five (U0 step 2 copies four of them; the checker runs in place) and
`plant-atlas-lands-before-stop.js` (UA, in place: a `--prelude=` file is read, not required). The
others re-run the authoring's own measurements, which no unit asks for: copy them into a
directory of their own two levels under `Fizzygum-tests`
(`Fizzygum-tests/.scratch/tooltip-authoring/`), since `pngdiff.js` and `crop.js` reach the
tests repository's PNG decoder by a relative path. NOT into `.scratch/tooltip-run/`:
`run-plants.js` plays every `plant-*.js` it finds beside it as a rule taken out.

### A.2 The runs

1. **What a person is shown** (`results/person-today.txt`, `results/person-planned.txt`):
   `node person-scenario.js` on today's build, then with `--build=` naming the scratch copy's.
   §0.3's table. `page errors: 0` in both.
2. **Which tests hold a tooltip today** (`results/census-no-tips-mouse.txt`,
   `…-finger.txt`): from `Fizzygum-tests`, on today's build,
   `node scripts/run-all-headless.js --clock=virtual --shards=6 --prelude=/abs/plant-no-tips.js`,
   then with `--pointer=finger`. 21 of 672 fail under the mouse, 4 of 653 under a finger, every
   shard printing `TOOLTIP_PLANT installed: no-tips`. §1.8.
3. **Nested carriers** (`results/census-nested.txt`, `results/census-nested-control.txt`): the
   same run with `plant-nested-carriers.js`: 672 tests, 0 failed, no `TIP_NESTED_CARRIERS` line.
   The control is `node person-scenario.js --prelude=/abs/plant-nested-carriers.js`, whose
   nested scene makes the plant speak (`page errors: 1`, the plant's line). §5.8.
4. **The plan's edits** (`results/scratch-validation.txt`): a second copy of both repositories
   under `Fizzygum-tests/.scratch/` (a directory named `Fizzygum-all` holding `Fizzygum`,
   `Fizzygum-tests` and its own `Fizzygum-builds`), the edits made in it, built with its own
   `build_it_please.sh`, its suites run with its own runners, its presuite and gauntlet with its
   own `fg` under the test rail that keeps verdicts out of `/tmp`
   (`FG_TEST_RAILS=1 FG_TMP=<dir>`). §5.4's table. The copy is not kept: the patches reproduce
   it.
5. **The patches reproduce the copy** (in `results/scratch-validation.txt`): `patches/` is the
   diff of that copy against the real trees, cut in three units (UA, U1, U2) through a
   throwaway clone of each repository. Applied with `git apply` to a FRESH clone of each (UA's,
   then U1's and the new test's directory, then U2's), the result is the scratch copy's
   sources, `diff -r` printing nothing. The docs gate (`fg doc-narration`) is green on that
   clone after U1 and after U2. U1's and U2's tests patches also apply to a clone that has no
   UA. UA ALONE was built and run in a copy of its own: today's trees and `ua-tests.patch`
   (run 9).
6. **The speed axis** (`results/normal-speed-today.txt`, `results/normal-speed-arrival-rule.txt`,
   `results/suite-tip-goes-at-a-move.txt`): the suite at `--speed=normal --clock=virtual` on
   today's build (three failures, each also failing alone on the real clock), on the plan's
   first prototype (those three and a fourth, traced), on its second (those three), and on the
   edits as they are (those three: `results/scratch-validation.txt`). §5.4.
7. **The six pictures** (`results/recaptured-references.txt`, `results/moved-references.json`):
   `node scripts/recapture.js --dprs=1,2 <the six>` in the scratch copy, then with
   `--pointer=finger`; both ended `RECAPTURE COMPLETE`. Each old and new reference compared
   with `pngdiff.js`. §5.3.
8. **The new test** (`results/new-test-on-today-mouse.txt`, `…-finger.txt`, `…-bare.txt`;
   `results/plants.txt`): on today's build with the verb lent, and without; on the edits under
   each of the 17 plants on both pointers. §5.5 and Appendix C.

9. **The paint audit's read** (`results/paint-audit-read.txt`): the first gauntlet's verdict
   and its failing leg's line; the failure met again under load, with what the check read; the
   placed landing on today's build, on today's build with UA alone, and on the scratch copy
   before and after UA; the census over the whole suite at 4 and at 8 shards on today's build
   and on the scratch copy; `fg fuzz`'s prelude riding the audit on both. §5.9.

### A.3 What a page plant cannot show, and what did instead

A page plant cannot move a gate, a ratchet, a rig's fixture or a class comment, and the plan
removes members that three static gates and two rigs know by name. That is why (4) and (5)
exist: every number the executor is asked to reproduce comes from the real edits in a real
build, and the patches are proven to be those edits.

### A.4 Three things the authoring met that are not this plan's

- **Three tests fail at `--speed=normal`** on today's build (§5.4, A.2 run 6). Filed in
  `docs/BACKLOG.md` under "One line each" by this plan's own BACKLOG edit (§11).
- **A recapture rewrites the RECORD of every shot of the tests it names**, the ones whose
  pixels did not move too: 36 `.js` records of the six tests' other shots come out modified,
  their `.png` and their names the same. The record carries the capture machine's display as
  provenance (`Fizzygum-tests/CLAUDE.md`, "The filename names the AUTOMATOR VERSION"), and the
  committed ones were captured on another display. They are committed as they come; whether a
  given run rewrites them depends on the display it runs on (U1 step 14).
- **`git apply` run anywhere but a repository's root applies nothing and exits 0** (it skips
  every path outside the directory it stands in, printing nothing without `-v`). U1's step 1
  therefore checks `git status --short` after applying.

---

## Appendix B. The code

The patches are the authority (`patches/`): this appendix says, file by file, what each changes
and why, and gives the new members whole, so that a patch which does not apply can be made by
hand (§7's preamble). Line numbers drift; every member is named.

### B.1 `src/ActivePointerWdgt.coffee` (U1)

- A field `_toolTipStay: undefined`, beside `_pointerIsAbsent`, with its comment.
- Four members, placed after `restsOn`:

  ```coffee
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

  _toolTipHostInReach: ->
    host = undefined
    @mouseOverList.forEach (each) -> host = each  if each.toolTipMessage
    host

  spendToolTipStay: ->
    @_toolTipStay?.spent = true
    world.toolTipDeclared = undefined
    return

  _forgetToolTipStay: ->
    @_toolTipStay = undefined
    world.toolTipDeclared = undefined
    return
  ```

  The patch carries each one's comment; `_declareToolTip`'s states the six rules of §3.2.
- `_dispatchEventsFollowingMouseMove`: the leaver's `world.destroyToolTips()  if
  old.toolTipMessage` and the joiner's `newWdgt.startCountdownForBubbleHelp …` go, with the
  comment that announced them; `@_declareToolTip atDrainedEvent` is added right after
  `@_showTheToolInReach pressedMovesFlow, topWdgt`, before the drag-embed state machine.
- `processPointerDown` and `processPointerUp`: `world.destroyToolTips()` becomes
  `@spendToolTipStay()`. `processDoubleClick` and `processTripleClick`: the call goes (the
  click's own press and release have spent the stay).
- `_dissolveHoverStateOfTouchStroke` (a finger's lift, which empties the over-list): the
  `world.destroyToolTips()  if old.toolTipMessage` line goes (an absent pointer's list is
  empty, so the next dispatch declares none).
- `forgetHoverAndNonFloatDrag` and `_forgetGestureBookkeepingNoSettle`: each gains
  `@_forgetToolTipStay()`.
- The comments that named the old mechanism are reworded (five places; the patch has them).

### B.2 `src/WorldWdgt.coffee` (U1)

- Fields: `toolTipsList` goes (the field and its `new Set` in the constructor);
  `toolTipDeclared: undefined` and `toolTipWdgt: undefined` are added after `toolFeedbackWdgt`,
  under a heading comment "the tooltip".
- The reconciler, placed after `reconcileToolFeedback`:

  ```coffee
  reconcileToolTip: ->
    @toolTipWdgt = undefined  if @toolTipWdgt?.destroyed
    declared = @toolTipDeclared
    if @toolTipWdgt? and not (declared? and @toolTipWdgt.showsWhatIsDeclared declared)
      @toolTipWdgt.fullDestroy()
      @toolTipWdgt = undefined
    return  unless declared?
    if @toolTipWdgt?
      @toolTipWdgt.standByMyRaiser()
    else
      @toolTipWdgt = new ToolTipWdgt declared.contents, widgetInvokingThis: declared.host
      @toolTipWdgt._ephemeralOverlay = true
      @toolTipWdgt.openByMyRaiser()
    return
  ```

- `doOneCycle`: `@reconcileToolTip()` right after `@reconcileToolFeedback()`, before
  `@_repaintDamagedRects()`.
- `destroyToolTips` goes, with the `#: pop ups` category line that held it alone.
- `_teardownWorldStructureNoSettle`: `@toolTipsList.clear()` and
  `ToolTipWdgt.cancelAllScheduledToolTips()` go with their comments; `@toolTipDeclared =
  undefined` and `@toolTipWdgt = undefined` are added after the tool feedback's two clears.

### B.3 `src/ToolTipWdgt.coffee` (U1)

The class keeps its constructor, its plate, its text layout (`_buildAndConnectChildren`,
`_buildAndConnectChildrenNoSettle`, `_buildLinesOfTextNoSettle`) and its fields. It loses the
class-level `ongoingTimeouts`, `cancelAllScheduledToolTips`,
`createInAWhileIfHandStillContainedInWidget`, `createBubbleHelpIfHandStillOnWidget`, `openAt`
and `_keepWithinTheSpanOfMyInvokersParent`, and gains:

```coffee
castsShadow: -> true

_showsChildAsAPicture: (child) -> true

showsWhatIsDeclared: (declared) ->
  @widgetInvokingThis is declared.host and @contents is declared.contents

openByMyRaiser: ->
  @_buildAndConnectChildren()
  @standByMyRaiser()
  world.add @
  return

standByMyRaiser: ->
  @_applyMoveTo @_placeByMyRaiser()
  return

_placeByMyRaiser: ->
  raiser = @widgetInvokingThis
  corner = (raiser.localPointToScreen raiser.topRight()).round()
  place = new Point (@_leftKeptAcrossMyRaisersParent corner.x - 8), corner.y - @height()
  @_clampedPositionWithin world, place, @extent()

_leftKeptAcrossMyRaisersParent: (left) ->
  holder = @widgetInvokingThis.parent
  return left  unless holder?.keepsMyPiecesToolTipsAcrossMe?()
  left = Math.min left, Math.round(holder.screenBounds().right()) - @width()
  Math.max left, Math.round holder.screenBounds().left()
```

`_placeByMyRaiser` computes the place `openAt` and its caller computed between them (the
corner, 8 px, the span across the raiser's parent, the clamp to the world), as one pure read:
25 pictures hold it byte for byte (§5.2). The class header is rewritten for what the class is
now.

### B.4 `src/basic-widgets/Widget.coffee`, `src/PreferencesAndSettings.coffee` (U1)

- `Widget`: `startCountdownForBubbleHelp` goes with the `#: event handling` category line that
  held it alone; in `_addNoSettle`, the `unless (aWdgt instanceof ToolTipWdgt) or
  aWdgt.isEphemeral()` / `ToolTipWdgt.cancelAllScheduledToolTips()` pair goes with its comment
  (`aWdgt.addShadow()` stays); `toolTipMessage`'s comment names the hand's seat.
- `PreferencesAndSettings`: `toolTipDelayMs: 500` after `pressAndHoldMs`, with its comment.

### B.5 `src/macros/MacroToolkit.coffee` and the two macro docs (U1)

- The verb, placed after `_syntheticEventsMousePlace_InputEvents` (the buttonless move to a
  place):

  ```coffee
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
  ```

- Script mode's three stand-ins for a press and a release (`_whatAPressDoesAt`,
  `_whatAReleaseDoesFirst`, `_dropByScript`): `world.destroyToolTips()` becomes
  `world.hand.spendToolTipStay()`, their comments with it.
- `src/macros/CLAUDE.md` (four passages) and `src/macros/MACRO-PATTERNS.md` (four passages and
  one new paragraph, "A tooltip is asked for the same way, by resting"): what a rest is, when a
  tooltip is in a picture, that a wait followed by a walk is a rest too.

### B.6 The gates and the tests repository (U1)

`u1-buildSystem.patch`, four files:

- `check-complexity-ratchets.js`: `ActivePointerWdgt` 102 → 106 and `Widget` 423 → 422, each
  with its dated note.
- `check-stinks.js`: `timer` 4 → 3 and `instanceof-type-test` 58 → 57, each with its dated
  note.
- `check-doc-narration-baseline.json`: `Fizzygum/CLAUDE.md` 35692 → 35643.
- `check-call-separation.js`: `BASELINE_U_QUERY` 96 → 95, with its dated note. The gate counts
  the public queries that only their own class asks (each a candidate for the private tier);
  `Widget.isInForeground` was one, and the new test asks it ("the window stands in front"),
  so the census is 95 and the gate, green, says to bank it. MEASURED: the census on today's
  tree and on the edits differs by that one name. The census reads the tests too: the
  baseline holds only with the new test in `tests/` (U0's step 4 puts it there before U1's
  first build). A build of U1's sources without it counts 96 and fails this gate.

`u1-tests.patch`, 35 files:

- `scripts/aim-census.js`: the verb classified, `restPointer_InputEvents: 'rest'`, and `'rest'`
  among the at-pointer kinds.
- `scripts/serialization-roundtrip-headless.js`: the teardown fixture's `new
  ToolTipWdgt('hygiene').openAt(…)` goes; after the tool feedback's stanza it declares a tip
  raw (`world.toolTipDeclared = { host: panel, contents: 'hygiene' }`), runs
  `world.reconcileToolTip()` and throws if no tip stands.
- `scripts/smoke-boot-headless.js`: the round trip's fixture pops the desktop's context menu
  (`world.buildContextMenu().popUpAtHand()`) where it opened a tip;
  `scripts/smoke-boot-selftest-headless.js`: its `ROUND_TRIP_VACUOUS` plant hooks and blanks
  `WorldWdgt.prototype.buildContextMenu` (the desktop's own menu, answered by a stand-in whose
  `popUpAtHand` does nothing) where it blanked `ToolTipWdgt.prototype.openAt`. NOT
  `MenuWdgt.prototype.popUpAtHand`: the still finger's hold opens the pressed widget's menu
  by that method, so the broad plant fires `HOLD_FIRES` too (MEASURED: 1 of 56 cases failed
  with it, "also fired: HOLD_FIRES").
- `DETERMINISM.md`: one sentence of the hover look's case law (a finger is shown no tooltip,
  and why).
- 29 rests in 17 tests, each `@restPointer_InputEvents()` followed by
  `yield "waitNoInputsOngoing"` before the shot or the claim:

  | rests | tests |
  |---|---|
  | 1 each | `macroBasicWorldMenuAndBubble`, `macroButtonTriggersOnlyOnSameWidgetMouseUp`, `macroEditModeSlidingToggle`, `macroFindInCodeFromASelectedName`, `macroFindInCodeInUserModeAndWithNoReceiver`, `macroInspectorCodePaneRunsAgainstItsSubject`, `macroMenuRepositionsToStayOnScreen`, `macroMenuShadowCorrectWhileAndAfterDrag`, `macroMenusAndSubMenusRemainOpenWhileDraggingMenusOnly`, `macroPromptShadowFollowsOnDrag`, `macroSubMenuDroppedIntoPanelPinsItself`, `macroToolbarBandIsAsDeepAsAStrip` |
  | 2 | `macroWindowsEmptyCollapsingUncollapsing` |
  | 3 | `macroScrollPanelUpdatesCorrectlyOnCollapsingAndUncollapsingAndClosingWindow` |
  | 8 | `macroWindowsNestedCollapsingUncollapsing` |
  | 2 each, before a claim | `macroDimmedToolCellStaysDarkUnderThePointer`, `macroNoPointerRestsBeforeTheFirstTouch` |

- Eight tests stop naming what is gone, with no rest:
  `macroAMarkRunOffItsPageFollowsAResize`, `macroASelectedMarkIsRingedByWhatHoldsIt`,
  `macroASwatchColoursTheTextInItsReach`, `macroASwatchRecoloursASelectedMark` and
  `macroBoldActsOnAPendingText` drop a closing `world.destroyToolTips()` (a tip goes with its
  widget); `macroCodeBrowserCategoryVerbs` and `macroInspectorOpensAThingInANewInspector` read
  `world.toolTipWdgt` where they read `world.toolTipsList`;
  `macroInspectorNewInspectorLandsBesideItsOriginal` drops its filter on that list (a tip is
  the world's overlay now, which the `isEphemeral()` filter beside it already leaves out).
- One test's PROSE: `macroToolbarDocksAtTheDepthItFloatsAt` described the tooltip its `image_0`
  loses (§5.3); its comment and its metadata say there is none.

### B.7 The docs (U1, `u1-docs.patch`)

| doc | the edit |
|---|---|
| `docs/architecture/input-and-gestures.md` | a new subsection, "The tooltip: what a rest earns" (the stay, the six rules, the clock, the teardown); one sentence of the finger's absence no longer names a tooltip countdown |
| `docs/architecture/layout.md` | the cycle's reconcilers before paint gain `reconcileToolTip()` |
| `docs/architecture/serialization-duplication-reference.md` | the ephemerals left out of a save and a copy gain the tooltip; the teardown's list names "the tooltip's two slots" |
| `docs/architecture/widget-authoring-guidelines.md` | setting `toolTipMessage` is all a widget does |
| `Fizzygum/CLAUDE.md` | the teardown's obligation (B) names a class static and a module-level store, and no timer registry; (A)'s list names the tooltip's slots. 49 bytes shorter |

### B.8 U2 (`u2-src.patch`, `u2-docs.patch`, `u2-tests.patch`)

- `PanelWdgt`: `keepsMarksAsPaint` is renamed `keepsArrivalsAsPaint` (answering false), its
  comment saying what arrives; its two askers in the class follow.
- `StretchableCanvasWdgt`: `stampsDroppedWidgets: -> true` goes; `keepsMarksAsPaint` is renamed
  `keepsArrivalsAsPaint` (answering as it did), one comment standing for the two.
- `MarkWdgt`: three askers and two comments.
- `ActivePointerWdgt.landingWouldBakeColdText` and
  `StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets`: each asked
  `stampsDroppedWidgets?()` and asks `keepsArrivalsAsPaint?()`. Before, the answer came from
  the one class that defined the method and was absent everywhere else; now `PanelWdgt` and its
  subclasses answer false and every other class still has no such member, so both askers get
  the answers they got.
- `CreatorWdgt`: one comment.
- Docs: `architecture/input-and-gestures.md` (one phrase), `architecture/paint.md` (three),
  `architecture/toolbars.md` (one passage), `plans/paint-app-plan.md` (two).
- Tests: the `intent` of `macroAVariantWithMarksCannotBeRemoved`,
  `macroColdTextDroppedOnADrawingStampsItsLetters` and
  `macroDrawingTakesNoClickPlacedWidget`, and one comment of the last one's macro. Prose only.

---

### B.9 UA (`ua-tests.patch`)

Three files of Fizzygum-tests, no other.

- `Automator-and-test-harness-src/AutomatorPlayer.coffee`. A new member, asked by
  `advanceTestPlaying` at both places it stops a test (a test whose macro ended on an earlier
  cycle, and one whose macro ends in this cycle):

    ```coffee
    advanceTestPlaying: ->
      return if world.macroToolkit?.aMacroIsRunning
      steps = AutomatorPlayer.TEST_START_STEPS
      if @automator.testStartStep >= steps.length
        @stopTestPlaying()  unless @_thePaintAuditsReadMustWait()
        return
      …
      if @automator.testStartStep == steps.length and not world.macroToolkit?.aMacroIsRunning and not @_thePaintAuditsReadMustWait()
        console.log "stopping the test player"
        @stopTestPlaying()

    _thePaintAuditsReadMustWait: ->
      window.FIZZYGUM_PAINT_AUDIT and world.macroToolkit? and not world.macroToolkit.readyForMacroScreenshot()
    ```

  A test held this way is asked again by the next cycle's `advanceTestPlaying` (its first
  branch: the steps are all taken and no macro runs), so the wait costs cycles and no timer.
  `readyForMacroScreenshot` is the gate a screenshot waits on (no scroll glide and no knob
  slide under way and, under SWCanvas, no text still settling); it is asked, never changed.
  With `FIZZYGUM_PAINT_AUDIT` unset the member answers a falsy value at once and both stops
  are taken as before: no run but the audit's waits. The member's comment says why a stop is where the wait has to stand (a stop
  cannot wait, and `stopTestPlaying` reads pixels under the audit), and names `DETERMINISM.md`
  §3e and §3r. The comments of `_checkPaintTruthfulness`, of `TEST_START_STEPS` and of
  `advanceTestPlaying` each gain the one sentence that keeps them true.
- `scripts/run-paint-audit.js`: its header names the wait beside the hook it installs. No code.
- `DETERMINISM.md`: §3e's rule gains the sentence that the audit keeps the TEXT half by
  waiting; a new case, §3r, after §3q: the case, the mechanism, the proof, the fix and the
  tell, with the numbers of §5.9.

## Appendix C. The new test

`new-test/SystemTest_macroATooltipComesOfARest/` (two files: the metadata and the macro). U0 puts
it in `Fizzygum-tests/tests/` uncommitted, U1 captures its picture and commits it.

**The fixture**, built by a program (no menu builds a rectangle that carries a tooltip): a window
at 430,150 (220 × 140), added first so that it stands under what follows; a blue rectangle, the
CARRIER, at 300,200 (120 × 60) with `toolTipMessage` "what a rest shows"; a brown one, the OTHER,
at 300,270 with "what another shows", its top edge the carrier's bottom edge once (3) has moved
the carrier, so a walk between the two crosses no bare desktop; a green one that carries nothing,
to be carried in (9). The pointer comes by a click on the bare desktop, a gesture both pointers
make.

**What it reads.** The tip is read off the desktop as a person sees it (the world's `ToolTipWdgt`
children), never off a slot of the mechanism, so the test plays on today's build too (U0). Every
expected value is derived from `world.hand.pointerCanRest()`, never from which pointer drives the
run: under a finger each "the tip showing" expects "none". A tip is read only after
`yield "waitNoInputsOngoing"` (§9, trap 3).

**The claims, in order, and the plant each fails under** (`prototype/make-plants.js` writes the
plants; `prototype/results/plants.txt` is the run; under the mouse unless said):

| claim | what it holds | the plants that fail it |
|---|---|---|
| the premise | no tip before the pointer walks anywhere; the window under the furniture | |
| (1) a pointer that has just come onto the carrier is shown none | the delay | `no-delay` |
| ...and none while it keeps moving about within the widget (three walks 250 ms apart, the event time since before it walked on past the delay) | the wait runs from the last move | `wait-from-arrival`, `no-delay` |
| ...nor of time alone while a test plays (`yield 600`) | only an event decides | `time-alone-decides`, `wait-from-arrival`, `no-delay` |
| (2) once the pointer has rested, the carrier's tip shows | the rest verb and the declaration | (every later claim needs it) |
| ...standing 8 px left of the carrier's top right corner, its bottom on the carrier's top, an overlay, a pointer at its centre landing elsewhere, the only tip | the placement; the overlay; the words are a picture | `tip-not-an-overlay`, `tip-words-take-the-pointer` |
| ...and a stay that has rested keeps its tip while the pointer moves within the widget, the same tip | the `rested` latch | `tip-goes-at-a-move` |
| (3) the same tip follows the carrier where a program moves it (20,10) | `standByMyRaiser` every cycle | `tip-does-not-follow` |
| (4) the window, raised by a program, comes atop the furniture and stays under the tip | the overlay band | `tip-not-an-overlay` |
| the picture, `image_1` | the tip over the raised window | `tip-does-not-follow`, `tip-not-an-overlay`, `tip-goes-at-a-move` |
| (5) the carrier's words changed by a program: the new words, in one tip | the words read as the tip is declared, at the per-cycle re-sync | `words-read-once`, `declared-at-events-only` |
| (6) a click on the carrier takes the tip down, and a rest there brings none back | the press's and the release's spend; the reconciler taking down what is no longer declared | `stale-tip-kept` |
| ...until the pointer has left and come back | a new host is a new stay | |
| ...and a press whose stroke is taken away (`pointercancel`), with no release, has spent the stay | the PRESS's spend | `press-does-not-spend` |
| the premise of (7): the other's top is the carrier's bottom | | |
| (7) walking straight from the spent carrier onto the other: none on arrival, its tip after a rest | a new host begins unspent and unrested | `new-host-keeps-the-spend`, `new-host-keeps-the-wait`, `no-delay` |
| ...and straight back while that tip shows: none until rested on the carrier again | the same, the other way | `new-host-keeps-the-wait`, `new-host-keeps-the-spend`, `no-delay` |
| (8) a button pressed on the bare desktop, slid onto the carrier and held there through a rest: none | no tip while a button is held | `held-button-does-not-suppress` (under a finger too: its stroke is this press) |
| ...and none after its release there and another rest | the RELEASE's spend, of a stay begun under the button | `release-does-not-spend` |
| (9) the green rectangle on the hand, carried over the carrier, a rest: none | no tip while the hand carries | `carry-does-not-suppress` |
| (10) the carrier destroyed under its tip: the tip goes with it | the declaration re-made every cycle from what is under the pointer | `declared-at-events-only` |
| the close | nothing the test built stands on the desktop, and no tip | `stale-tip-kept` |

`faithful`, the control, restates the hand's declaration whole and takes nothing out: the test
PASSES under it on both pointers, which is what makes the other sixteen failures the rules' own.
A plant's first failing claim is the one in its row; `stale-tip-kept` fails every claim from (6)
on that reads a tip gone, since the tip it keeps is then on the desktop for good.

**The picture** (`image_1`, taken after (4)). LOOKED AT, mouse, dpr 1: the blue carrier at
320,210 after its move, the brown one touching its bottom edge, the raised window covering the
carrier's right part, the tip "what a rest shows" standing over the window with its shadow, the
green rectangle below. Under a finger: the same scene with no tip.

**Its four references** (the data hash is in each file's name):

| pointer | dpr | data hash |
|---|---|---|
| mouse | 1 | `6d83359a236ca440c8f65dc51f3700ba6df5a72035311181b8eb19968f926d17` |
| mouse | 2 | `b32c0f406fdcb61d1307c7bb096b9f783f726cc984df90bb7045ea8138428871` |
| finger | 1 | `32d99b32e4a915f38ad778918045d5098274c9e5a97fd2cf7f89ff798325befc` |
| finger | 2 | `ac340320a3c258842b8684c35286bf4a55a18a756da280db03a01cefa458f8b0` |

**On today's build** (U0, the rest verb and the delay preference lent by
`prototype/today-with-the-rest-verb.js`; `prototype/results/new-test-on-today-*.txt`): under the
mouse it fails (1) and both its riders (a tip at once, and with time alone), (2)'s second claim
(`-8,0,false,false`: placed the same, but no overlay, and a pointer at its centre lands on it),
(3) (`-28,-10`, travelled `0,0`: left behind), (4) (the window over the tip), the picture, (5)
(the old words), both halves of (7) (a tip on arrival), (8) and (9); it passes the premise, (2)'s
first and third claims, (6) and its two riders, the premise of (7), (8)'s release, (10) and the
close. Under a finger it fails (8) and the picture. Without the plant it stops at its first rest:
`this.restPointer_InputEvents is not a function`.

**It leaves the world as it found it** (the follower proof, U1 step 9).

---

## Appendix D. Start prompt for the executing session

```
Execute the plan
Fizzygum/docs/plans/tooltip-declared-affordance/tooltip-declared-affordance-plan.md,
cold and unattended. Workspace: /Users/davidedellacasa/code/Fizzygum-all (three sibling git
repositories: Fizzygum, Fizzygum-tests, Fizzygum-builds). You have no context but the files.
Nobody is there to answer a question: where the plan says stop and report, write the report
and stop.

FIRST
1. Read /Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md, Fizzygum/CLAUDE.md and
   Fizzygum-tests/CLAUDE.md. Their rules bind you.
2. Read the plan whole. Its §0.5 is your protocol. Its §6 has no open decision on purpose:
   the choices the plan made are listed there with what settles each.
3. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. Expect clean repositories at or
   after Fizzygum 4acde8a8 and Fizzygum-tests d59fbabca9 (the plan's own directory and its
   lines in docs/BACKLOG.md and docs/plans/unification-survey-plan.md may be uncommitted in
   Fizzygum: commit exactly those first, alone, as
   "Docs: the plan for the tooltip as a declared, reconciled affordance"). If the source
   moved since, a patch may not apply: the plan's §7 says what to do, and names are the
   authority, not line numbers.

THEN execute §7's units in order: UA, U0, U1, U2, U3. One unit is one commit in each
repository it touches (U0 commits nothing). UA, U1 and U2 each close on a green
`fg presuite`; U3, docs only, on the arc's one green `fg gauntlet` and a green
`fg doc-narration`. Launch each long run in the background
with a log, never piped, never polled in a loop. Apply the patches in the plan's `patches/`
directory from each repository's ROOT (`git apply --check` first, `git status --short`
after: run elsewhere, git apply skips every path and says nothing), then READ what you
applied against Appendix B. LOOK at every new and every recaptured picture.

GRANTS (the owner's, for this run)
1. COMMIT each unit when its gate is green, without asking (UA, U1 and U2: `fg presuite`; U3:
   `fg gauntlet` and `fg doc-narration`): `git commit -F <file>`, on master, the plan's
   suggested message or a truer one, your own trailers. NEVER PUSH.
2. The numbers the patches move, each with its dated reason beside it as the patch words
   it: ActivePointerWdgt's method ceiling 102 to 106 (the standing ruling of 2026-11-16)
   and Widget's 423 to 422, in buildSystem/check-complexity-ratchets.js; the `timer`
   baseline 4 to 3 and the `instanceof-type-test` baseline 58 to 57, in
   buildSystem/check-stinks.js; Fizzygum/CLAUDE.md's byte ceiling 35692 to 35643, in
   buildSystem/check-doc-narration-baseline.json; the self-only public queries' baseline
   96 to 95, in buildSystem/check-call-separation.js. No other ceiling, record or baseline
   moves; if a gate asks for one, stop and report.
3. No gate rule is weakened, exempted or marker-silenced.
4. References. Capture the new test's, on both pointers at dpr 1 and 2, and compare their
   data hashes with Appendix C. Recapture the six tests of §5.3, on both pointers at dpr 1
   and 2, and hold the result to the plan's measurement with
   prototype/check-moved-references.js (24 pictures replaced, each with its hash). A
   recapture also rewrites the `.js` record of those six tests' other shots, pixels and
   names unchanged: commit those as they come. NO other reference is captured: any other
   picture that moves, and any other test that fails, is a finding. Stop and report it.
5. The harness is edited as ua-tests.patch does, and no further: the paint audit's read
   waits for a test's letters. Existing tests are edited as u1-tests.patch and
   u2-tests.patch do, and no further: rests before the shots and claims that mean a
   tooltip, the reads of the removed list, prose.
6. Docs are part of the units: the comments the patches carry, U1's and U2's docs patches,
   U3's BACKLOG, ledger and survey edits, the archive move, and the memory note the close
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
  the same thing is a finding: stop and report. A `paint` or `paint-script` leg that fails
  in the gauntlet and passes alone is REPORTED even when the second run is green (§9,
  risk 12): it is the family UA mends, and one more of it is news.
- A long run that `fg` refuses at once (exit 2) because the legacy screensaver is running
  is no failure and no finding: run the kill its refusal prints, and launch the run again.
  The owner's standing word, every time it happens.
- The suite at `--speed=normal` fails three tests before and after this arc (§5.4). They
  are filed and are not yours to fix.

AT THE END (U3): the four audits by test name, BACKLOG and the survey, `fg doc-narration`,
ONE `fg gauntlet`, then the close as U3's step 6 words it (the archive move, the memory
note, its commit), and no push. Your final report is the arc's review: the commits of each
repository, the gauntlet's verdict line, what the plan did not foresee (also written as the
plan's "As built" section), and anything you stopped on.
```
