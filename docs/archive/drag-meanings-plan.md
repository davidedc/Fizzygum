# Drag meanings — a window moves by its strip, and a drag on text selects — PLAN

> **ARCHIVED 2026-12-16 — COMPLETE, close gauntlet 34/34 (49 min).** Run 1 (U0–U5) landed 2026-12-15 (Fizzygum
> `04f18c9f`, tests `c57c1e027e`); Run 2 (D1 = B, then a grip beside every paragraph, then every item) landed
> 2026-12-16 (Fizzygum `ace2a60c`, tests `69ccb4707f`), after the first close gauntlet caught two faults its §6 Run 2
> records (a hide's careless push, a copy's missing grips). The living rules are `docs/architecture/
> input-and-gestures.md` ("What a drag means", "A document's items and their grips"); the open items are BACKLOG
> lines under this plan.

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.** Everything needed is in this
file or one named hop away. Read §0 whole before touching anything.

**AUTHORED 2026-12-15 on Fable, to be executed by an Opus session** under the protocol of §0.6 and §0.7, from a
start prompt of Appendix A. **STATUS: Run 1 (U0 to U5) DONE 2026-12-15, gauntlet 34/34, pushed (Fizzygum `04f18c9f`,
Fizzygum-tests `c57c1e027e`); Run 2 (the owner ruled D1 = B, 2026-12-15) designed, dry-run and in execution, §6 "Run 2".**
The design was prototyped as a page patch and run under the
whole suite; then every source edit of §4 was applied, built, gated, run under the whole suite four ways (mouse and
finger, by events and by script) with the two new tests of §6, and REVERTED (§5). The probes, the prototype, that
dry run's patch and the two tests are in `Fizzygum-tests/.scratch/drag-meanings/` and
`Fizzygum-tests/.scratch/drag-census/` (gitignored, on the authoring machine only).

**MANDATE: complete transformation, not a survey.** When this plan's first run (U0 to U5) is done:

1. **No window moves by a drag that starts in its content.** A window moves by its strip (its bar, a band's grip) and
   its border. The drag is the content's own: a pane with something to scroll pans by it, a text selects by it, and
   where neither does, it does nothing.
2. **A drag on text selects**, by a mouse at once and by a finger after its hold where a plain finger drag scrolls,
   in view mode and while editing, and the selection can be copied where the text takes no typing. The mechanism it
   replaces (selecting armed by a declaration and switched off for good by the first pointer that passes) is
   DELETED, not kept beside the new one.
3. **A finger held still gets its menu on the product page**, where today it never does.

The look of nothing changes, for either pointer. One piece is deliberately left for a second run, behind an owner
decision this run prepares (U4): in a document being edited, a drag on a paragraph that holds no caret still LIFTS
the paragraph. Making that drag select too needs another way to lift a paragraph, and that is new chrome the owner
must see first (§6 U4, §9 D1).

Lines cited as `file:line` were current at Fizzygum `6dcf3d26` and Fizzygum-tests `7dc1e044c0`. **Lines drift: the
method name and the quoted code are authoritative. Grep them fresh before trusting a number.** Paths are relative to
`Fizzygum/src/` unless they start with another directory.

---

## 0. Orientation

### 0.1 The project, in five lines

- Fizzygum is a CoffeeScript GUI framework drawn on one HTML5 canvas: windows, a desktop, drag and drop, apps
  ("Makers" for documents, slides, sheets, dashboards, drawings). Every class is a global, one class per file, the
  file named after the class; classes ship as text and compile in the browser at boot.
- Three sibling repos under `/Users/davidedellacasa/code/Fizzygum-all/`: `Fizzygum/` (source, the build, this plan),
  `Fizzygum-tests/` (the SystemTest suite and its rigs), `Fizzygum-builds/` (generated; never edited by hand).
- Every build and test command goes through the wrapper, by absolute path:
  `/Users/davidedellacasa/code/Fizzygum-all/fg <cmd>` (bare `fg` prints its usage). Never `./fg`, never a gating `fg`
  call piped through `| tail` or `| grep`.
- The tests are macro SystemTests (`Fizzygum-tests/tests/SystemTest_<name>/`): a generator drives the live world with
  real input events and compares screenshots byte for byte, or asserts values. The whole suite plays four ways that
  matter here: by a mouse and by a finger (`--pointer=finger`), each by events and by script (`--drive=script`).
- Read first: `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md`, `Fizzygum-tests/CLAUDE.md`, then
  `Fizzygum/docs/architecture/input-and-gestures.md` (the hand's per-stroke model, the press lifecycle, the
  press-and-hold recognizer) and `Fizzygum/src/macros/CLAUDE.md` (how a test is written, "Drive mode").

### 0.2 The problem

The owner's brief (2026-12-15), in their words:

- "all apps apart from the drawing app can be dragged by dragging the empty background";
- "Docs Maker ... in read mode dragging should either scroll the text or select text but it does neither... it drags
  the window. In edit mode dragging either drags a content-'tile' out, or moves the window";
- "moving a window by dragging the content is not a very useful pattern, because there is already a very practical
  way to move a window by dragging the title bar";
- "in touch mode the only way to scroll is to drag. ... how do I select text or (in the future) a content area if
  dragging is already taken in that way?";
- "IDEALLY we don't want to splinter the UI LOOK based on tablet vs laptop because the modes of input are at this
  point mixed and I don't want to get bogged in clever heuristics to dynamically change the looks of UI (although we
  can do different things based on the type of input of course)".

What the product does today, measured (§5):

- A mouse drag that starts on a window's content moves the window on 67 of the 103 content surfaces probed across
  the apps, and selects text on none.
- No real stroke selects text by dragging. A text's author declares it selectable (`enableSelecting`), the first
  pointer that passes over it switches the declaration off for good, and even while it stands the paragraph is
  lifted by the same drag. The suite holds no test that selects by a drag (0 of 615).
- A finger's plain drag scrolls. A finger held still should open the pressed widget's menu and arm the stroke for
  what a mouse's drag means; on the product page it never fires (a bug in the input queue, §1.5).
- Text that takes no typing (a document in view mode, read-only code) cannot be selected at all, so it cannot be
  copied (`docs/BACKLOG.md`, the two lines under `archive/find-in-code-plan.md`: "A finger selects a word, not a
  range" and "Read-only code takes no selection").

### 0.3 What the owner asked for

After a census and a brainstorm the owner asked for recommendations, then for this plan. The four recommendations,
which this plan builds (none was overruled; what is still the owner's to rule is §9):

- **R1. Chrome moves, content does not.** A window moves by its bar. A thing with no bar still moves by its body.
- **R2. A drag on text selects**, in view mode and in edit mode, where the text is declared selectable or is being
  edited. A finger selects by hold, then slide; its plain drag stays the scroll.
- **R3. Text items in edit mode split by who places them.** In a document (the document places its paragraphs) a
  drag on text selects, and a grip lifts the paragraph. On a free canvas (a slide, the desktop) the caret decides: a
  drag on a text with no caret in it moves it, a drag on the text being edited selects in it.
- **R4. Fix the still finger's hold first**, on its own: R2's finger gesture stands on it.

This run builds R4, R1, R2 and the "caret decides" half of R3 for EVERY text, a document's paragraphs included. The
other half of R3 (a paragraph selects with no caret, a grip lifts it) is the second run (§6, "Run 2").

### 0.4 ⚠ THE CRITICAL REFRAMES — read these twice

1. **The text gets NO press handler. The HAND owns the stroke's selection.** The obvious build, "the text keeps the
   press and selects on its pressed moves", is what exists today and is WRONG three ways: a press the text keeps
   stops climbing, and the climb is what raises the window (`Widget.pressBegan` is `@bringToForeground(); true`);
   pressed moves are delivered to whatever is under the pointer, so the selection stops when the pointer leaves the
   text; and the pane above never hears the press, so it cannot tell a scroll from a selection. In this plan a
   stroke has ONE meaning out of three, a lift, a scroll or a selection, and the hand decides all three in the same
   place, at the same moment (§4.3). `StringWdgt.pressBegan`, `hoverMoved`, `pressMoved`, `_stepSelectionAt` and
   `_disableSelecting` are DELETED.
2. **The window rule is seated in the grab funnel**, the one climb that answers "what would a drag from this press
   lift" (`Widget.findFirstLooseWidget`), as a question the climb asks each widget it reaches. It is not a check in
   the hand, not an event handler on the frame, and not a flag per app. A program that lifts as a drag lifts
   (script drive) asks the same funnel, so it honours the rule with no change (§4.2).
3. **`isSelectable` becomes a standing declaration.** Nothing switches it off: the hover expiry is deleted. It says
   "my author wants this text selectable where it takes no typing", and it is read by one query
   (`StringWdgt.selectsWhenDragged`).
4. **Nothing is added to the screen.** No handle, no mode switch, no look that differs by pointer. The two pointers
   differ only in the gesture that means "a mouse's drag": a mouse drags, a finger holds and then slides, which the
   press-and-hold recognizer already decides for lifting (`ActivePointerWdgt.strokeMeansMouseDrag()`).
5. **This run leaves a caret-less paragraph of an edit-mode document LIFTING on a drag.** Do not "finish" R3 in
   this run by making it select: the way to lift a paragraph must exist first, and its look is the owner's (U4).
6. **Six tests assert the old behaviour as designed** (a drag on content "takes the content as a whole", the window
   moving; a text keeping the press). Five are REWRITTEN to state the rule, by reading what they now measure; the
   sixth, whose whole subject and whose name are the retired behaviour, is RETIRED, its seam covered by U2's new test
   (§6 U2, U3). No reference is recaptured to bank a picture nobody looked at, and no assertion is weakened or
   deleted to get green.

### 0.5 What exists already

- **The census and the brainstorm of 2026-12-15** (this plan's author, with the owner): what a drag on content does
  on every app's surfaces, by both pointers; what other systems do (a desktop window never moves by its content, a
  drag on text selects; on touch a drag scrolls and a long press starts a selection); the owner's constraint that
  the look must not differ by pointer.
- **The hit-shapes arc** closed the same day (`docs/archive/hit-shapes-plan.md`): a text's or an icon's empty part
  lets a press through to another widget showing there. Unrelated mechanism (which widget a press MEETS); this plan
  is about what a drag from that press MEANS.
- **The scratch directories.** `Fizzygum-tests/.scratch/drag-census/` holds the as-shipped measurements (the app
  census, the suite observer `drag-observer-prelude.js` with its summaries, `hold-check.js`).
  `Fizzygum-tests/.scratch/drag-meanings/` holds: `dry-run-source.patch` (every source edit of U1 to U3 as ONE
  patch, which passed every static gate and the runs of §5.4; its ratchet comments are placeholders, and it lacks
  the one line §4.3 marks); `tests-draft/` (the two new tests of U2 and U3,
  which passed on that build in six configurations each); `hold-probe-draft.js` (U1's probe, run standalone);
  `select-check.js`, `extras-check.js`, `hold-margin-check.js` (gesture probes with real browser input); the
  prototype `drag-rules-prototype.js` with its plants; the suite logs `suite-final-*.log`.
  Write the units from §4 and compare with the patch; do not apply the patch whole, the units have their own
  gates. **If those directories are absent** (another machine, a cleaned tree), nothing is lost: §4 is the complete
  design, §6 builds it in source, and Appendix B and C hold the two tests and the probe in full; skip the steps
  marked "(scratch)".

### 0.6 How to run this plan cold

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos must be clean (this plan file itself may
   be the one untracked or uncommitted file of `Fizzygum/`) and the build FRESH. If the SHAs differ from the
   header's, re-grep every citation of the unit you are about to do.
2. Kill the legacy screensaver if `fg status` names it (`fg` refuses long runs beside it).
3. Do the units of §6 IN ORDER. Each ends with its own gate; do not start a unit while the previous gate is red
   for any reason other than the tests §6 names for that unit and the member-list pictures of §7.3.
4. Edit only: `Fizzygum/src/**/*.coffee`; `Fizzygum/buildSystem/check-complexity-ratchets.js` and
   `Fizzygum/buildSystem/lib/pointer-handlers.js` (the entries §4.8 states); `Fizzygum/docs/**`;
   `Fizzygum-tests/scripts/smoke-boot-headless.js` and `smoke-boot-selftest-headless.js` (U1's probe and its
   plant); the test directories §6 names, and the two new ones, under `Fizzygum-tests/tests/`. Use the Edit tool for
   `.coffee` (never `perl -pi` or `sed -i`: they de-indent CoffeeScript).
5. Long runs: launch ONCE in the background with the output redirected to a log, wait for the completion notice,
   then read the log. Never write a foreground `until`/`while … sleep` poller. One rig at a time: every headless
   runner kills all test browsers when it starts. While a long operation runs, its inputs are read-only (no source
   or test edit, no build); docs and the ledger are safe to write.
6. **Never commit or push on your own** unless the start prompt grants it (§0.7). With no grant: run straight
   through U0 to U5 with nothing committed; at the close show the owner the review and the proposed commit
   messages, one per repo, and wait. Commit through `git commit -F <file>` (backticks in a `-m` string get
   mangled). Never `git stash`.
7. **Stop and report** when: a gate fails for a reason this plan does not predict; a fix for it has been falsified
   twice (the model is wrong: re-frame, do not try a third shape); a picture changes outside the set §7.3 names;
   a step would need a file outside item 4; or a test other than those §6 lists for the unit fails.
8. Comments are a deliverable: present tense, say what the code is and why, no history ("now", "used to", "new",
   "no longer"). The build's stink ratchets fail narration in comments. The comments in §4's code are written to
   that rule: keep them.
9. Never hand-edit anything under `Fizzygum-builds/`. Never aim a recursive delete at
   `Fizzygum-builds/latest/js/tests`: it is a symlink to the real suite.

### 0.7 A run of several sessions

This plan is longer than one session: five units, each closed by a presuite of about five minutes, and one gauntlet
of about fifty at the close. It is run either one session at a time, each started with Appendix A's first prompt, or
as a loop that schedules its own wake-ups (the second prompt). Either way:

1. **Every start, and every wake-up:** `fg status`, then the ledger's `## For the owner` digest and its last entry.
   A unit in flight is CONTINUED from the step the ledger records, never restarted. If a long operation of yours is
   still running (a RUNNING verdict), wait for its notification; never start a second beside it.
2. **The ledger** is `Fizzygum-tests/.scratch/drag-meanings/LEDGER.md` (gitignored; create the directory if it is
   absent). Its shape: `## Start` (both heads, the test count, the build's state, the time from `date`, the grants as
   the prompt states them, word for word); `## For the owner` (a digest rewritten at each unit's end: what is asked
   of the owner first, then one line per unit, CLOSED, or in flight, or stopped and why); then one `## U<N>`
   section of timed entries per unit (each build, each plant, each verdict with its failing set, each picture
   changed and why). Nothing in it is guessed: a thing not run is said not run, a count is measured.
3. **Grants.** What may be done without asking is what the starting prompt grants, and nothing more. No grant
   covers: a recapture of a picture outside §7.3's set; a change to what an existing gate's rule
   judges; a new product decision (§9's are the owner's); the build of Run 2; the plan's move to `docs/archive/`.
4. **A question only the owner can answer does not stop the rest:** take the plan's default where it states one
   (§9), write the question in the digest, and go on with what does not depend on the answer.
5. **A stop rule (§0.6 item 7) stops the run, not just the unit:** each unit stands on the one before. Leave the
   tree as it stands, write in the ledger exactly where (the step, the command, its output's file), and tell the
   owner. Never `git stash`; never revert a half-done unit to get on.
6. **In a loop:** before ending any turn while work remains, schedule a wake-up 20 to 30 minutes on; a background
   operation's notification comes sooner. No foreground polling. The loop ends when U5 is closed or a stop rule
   fires, its last entry the digest and the review page (§7.5).

---

## 1. The mechanism today

### 1.1 What a drag from a press would lift: the grab funnel

At every press the hand books what a drag from it would lift (`ActivePointerWdgt.processPointerDown`,
ActivePointerWdgt.coffee:1374):

```coffee
      @wdgtToGrab = w.findRootForGrab()
```

`w` is the widget the press met. `Widget.findRootForGrab` (basic-widgets/Widget.coffee:4984) starts from
`findFirstLooseWidget` (4959), the climb this plan changes:

```coffee
  findFirstLooseWidget: ->
    if @rejectDrags()
      return undefined

    if !@grabsToParentWhenDragged()
      return @

    scanningWidgets = @
    while scanningWidgets.parent?
      scanningWidgets = scanningWidgets.parent

      if scanningWidgets.rejectDrags()
        return undefined

      if scanningWidgets.nonFloatDragging?
        return scanningWidgets

      if !scanningWidgets.grabsToParentWhenDragged()
        return scanningWidgets

    return scanningWidgets
```

A widget is "loose" when `grabsToParentWhenDragged()` (4903) answers false: a window on the desktop, a paragraph of
a document being edited, a rectangle dropped on a slide. A widget that is part of something (a window's content, a
label in a row, anything in view-mode content) answers true and the climb goes on to its parent. `rejectDrags()`
(4952) ends the climb with nothing. So from any point of a window's content that is not itself loose, the climb
reaches the WINDOW, which is loose: the window is booked, and the drag moves it. That is the whole reason a window
moves by its content; no code says "content moves the window".

Parent-side queries already shape this climb, each asked of the holder about one child:
`wantsDetachOfChild` (a docked band, FrameWdgt.coffee:1829), `ownsDragsOfMyChildren`, `ownsDragsStartingOnMe` (a
bar, a handle, a slider), `claimsPlainDragsForScrolling` (a pane).

Once the pointer has travelled `grabDragThreshold` from the press, `determineGrabs` (1909) lifts `wdgtToGrab` if
it `detachesWhenDragged()` (Widget.coffee:5045) and the stroke means a mouse drag.

### 1.2 What a stroke means today: lift, scroll, value drag

`ActivePointerWdgt` keeps the stroke's facts beside each other (fields near lines 19 and 53):

- `wdgtToGrab`: what a drag would lift, booked at the press (§1.1).
- `_pressScrollOwner`, `_strokeScrollPane`: a pane that scrolls told the hand it took the press
  (`notePressTakenForScrolling`, 1158); when the press leaves the grab radius the hand asks it to latch the stroke
  (`_notePressTravelledPastDragThreshold`, 1132), and `_strokeScrolls()` (1199) answers whether this stroke is a
  scroll.
- `strokeMeansMouseDrag()` (1146): `@pointerType isnt 'touch' or @_pressArmedForMouseSemantics`. A mouse or pen
  stroke always means a mouse drag. A finger's does when its press armed at once (chrome, or nothing above it
  scrolls: `_touchPressArmsAtOnce`, 1004) or after a hold of `pressAndHoldMs` (500 ms).
- `_strokeOwesNoClick()` (1180): `@_pressHoldFired or @_strokeScrolls()`. Such a stroke's release is no click.

These fields are per stroke: they are cleared when the NEXT press begins (`_forgetPressAndHoldRecognition`, 265,
called from `_beginPressAndHoldRecognition`; `@wdgtToGrab = undefined` at the top of `processPointerDown`), and by a
cancel (`_forgetPressBookkeeping`, 169). **A release does not clear them.** Every consumer therefore asks them only
while a press is live (`@mouseButton?`). This matters in §4.3.

### 1.3 The pane's side: the detach gate

`ViewportWdgt.pressBegan` (basic-widgets/ViewportWdgt.coffee:1163) tells the hand it took the press and passes the
press on. Three places then hold the pane steady when the stroke is about to lift what it pressed, all through one
query (1276; the doc calls it the DETACH GATE, `docs/architecture/viewports-and-planes.md:336`):

```coffee
  _strokeWouldLiftWhatItPressed: ->
    world.hand.wdgtToGrab?.detachesWhenDragged() and world.hand.strokeMeansMouseDrag()
```

Its callers: `latchStrokeScroll` (1214) and two arms of the per-frame scroll step (near 1322 and 1348). A mouse
drag on a pane's own empty content, with nothing to lift, PANS the pane: that is the existing rule for a pane on
the desktop, and this plan makes it the rule inside a window too (nothing new is built for it).

### 1.4 Text selecting today

`StringWdgt` (basic-widgets/StringWdgt.coffee) keeps a selection as two slots, `startMark` and `endMark`
(`selection()` 2236, `currentlySelecting()` 2251, `clearSelection()` 2256, `_setEndMark` 2263, `selectBetween`
2267; `drawSelection` 1391 paints from the marks alone, caret or no caret). With a caret in the text a selection is
made by Shift with a click or an arrow, a double click (a word), a triple click (all).

Selecting by drag is `isSelectable` (132), set by `enableSelecting()` (2370), and four handlers:

- `pressBegan` (2386): if `isSelectable` and the stroke means a mouse drag, clear the selection, open the edit
  when the text takes typing, set both marks at the press, and STOP the press (`false`).
- `hoverMoved` (2405) and `pressMoved` (2408), both `_stepSelectionAt` (2417): extend the selection while one is
  live on an editable text; otherwise `_disableSelecting()` (2428), which sets `isSelectable = false`.

So the declaration is an arming with an expiry: the first pointer move over the text that is not extending a live
selection, a bare hover included, ends it for good. Measured, no real stroke selects: a mouse reaches the text by
hovering, a finger's arrival is delivered as a hover move, and the per-cycle hover re-sync disarms a text built
under a resting pointer. Where the armed state is reached at all, the text is still lifted by the same drag
(`wdgtToGrab` stays booked), and a release over the same text fires `activated` (2339), which clears the selection.

`enableSelecting()` is called by: `CodeAreaWdgt`, `TextAreaWdgt`, `StringFieldWdgt`, `TitleWdgt`,
`VerticalStackViewportWdgt`, `DocumentViewportWdgt` (its paragraphs), `TemplatesWindowWdgt`, `FridgeMagnetsWdgt`,
`demos/SimpleTextPanelWdgt`. `grep -rn "enableSelecting()" Fizzygum/src` lists them.

`isTextEntryField()` (2122) answers whether the text takes typing where it stands (editable, and not in view-mode
content). `edit()` (2129) opens the inline edit when the text fits its box, and its prompt otherwise.

### 1.5 The press-and-hold recognizer and the queue it reads

A finger held still must open the pressed widget's menu after 500 ms and arm the stroke
(`_advancePressAndHoldRecognition`, 1041). With no event arriving, the decision is timed by the cycle clock, but
never past an event already queued (`_holdDecisionTime`, 1024):

```coffee
    queued = world.inputEventsQueue[0]
    cycleTime = Math.min cycleTime, queued.time  if queued?
```

`world.inputEventsQueue` is an `InputEventsQueue` (events-input/InputEventsQueue.coffee), the whole of which is:

```coffee
class InputEventsQueue extends Array

  isEmpty: ->
    @length == 0

  removeUpToIndex: (i) ->
    @splice 0, i

  removeEventsUpTo: (theEvent) ->
    @removeUpToIndex @indexOf(theEvent)

  clear: ->
    @length = 0
```

Under this compiler a class that extends `Array` is an ordinary object wearing Array's methods:
`Array.isArray(world.inputEventsQueue)` is false, and assigning `length` removes no element. The world drains the
queue and calls `clear()` (`WorldWdgt._playQueuedEvents`, WorldWdgt.coffee:2434), which leaves the events where
they were, so `queue[0]` goes on answering the finger's own press. `Math.min` then holds the decision time at the
press's time for ever, and the hold never fires. Under the harness the decision takes the other branch
(`aTestIsPlaying()`), which is why every test of the hold passes.

### 1.6 Copy

`ClipboardInputEvent.fromBrowserEvent` (events-input/ClipboardInputEvent.coffee:36) reads
`world.caret?.target.selection()`: a copy takes the selection of the text being edited and of no other. The macro
toolkit's copy and cut read the same (`MacroToolkit._selectionToClipboardEvent_InputEvents`).

### 1.7 The tests' two ways to drag

`MacroToolkit.syntheticEventsMouseMovePressDragRelease_InputEvents` (macros/MacroToolkit.coffee:944) is "press a
thing and put it somewhere else": a mouse's press-drag-release on the mouse axis, and on the finger axis a press
HELD past `pressAndHoldMs`, then the slide and the release. It plays, per pointer, exactly the stroke that means a
mouse drag. `syntheticEventsTouchDrag_InputEvents` (1459) is a finger's plain drag. Under `--drive=script` a step
whose subject is the gesture itself is kept as events by wrapping it in
`step_Macro "<what>", why: "<why only events witness it>", events: -> …` (`src/macros/CLAUDE.md`, "Drive mode").
A lift by script (`MacroToolkit._carryByScript`, 2684) asks `findRootForGrab()`, the same funnel as the hand.

---

## 2. Why it is shaped this way

- **The window moving by its content is inherited, not chosen.** Fizzygum descends from Morphic, where a morph is
  moved by dragging any part of it that does not take the drag for itself; a window was a morph like any other.
  The title bar and its drag came on top, and the climb never learned to stop at a window. One test says so in its
  own words (`SystemTest_macroScrollPanelInWindowMovesWindowWhenDragged`): "this behaviour is arguably a little
  SILLY -- a window is normally moved by its TOP BAR ... it may warrant revision in the future".
- **View mode leaned on it.** When content in view mode stopped giving up its widgets (the grab funnel's mirror of
  the drop funnel, `docs/specs/drag-embed-interaction-spec.md`, the "Grab mirror" row), a drag on such a widget
  climbed "and takes the content as a whole": the window moved. Six tests assert that as the designed fallback
  (§6 U2). The rule they protect, that view-mode content gives up nothing, stays whole under this plan; only what
  the climb finds at its top changes.
- **Selecting by drag is a relic of installed closures.** `enableSelecting` once assigned `pressBegan` and
  `pressMoved` functions onto the instance, which removed themselves; the serialization work of 2026-07-23 turned
  them into the `isSelectable` flag (`docs/architecture/serialization-duplication-reference.md`, "Instance-assigned
  handler functions are BANNED") and kept the behaviour, expiry included. The touch grammar (ruling I2) then taught
  the text to pass an un-armed finger's press on. Each step was right locally; the sum is a selection no stroke
  can make.
- **The queue's `clear` was right for a real Array.** It became wrong unnoticed because every reader but one uses
  `length`, `push`, `splice` or iteration, which stay consistent, and the one that reads `[0]` runs only off the
  harness.

---

## 3. The argument, distilled

- **One stroke, one meaning, decided where it starts.** A stroke that starts on chrome moves or resizes; on a
  control, drives it; on a loose thing, lifts it; on text that selects, selects; on a pane's own ground, pans. The
  hand already decides the first four in one place at one moment (the press books, the threshold commits). The
  selection joins them there instead of living in the text as a second, competing decision.
- **It is what people's hands already know.** On every desktop a window moves by its title bar and never by its
  content, and a drag across text selects it. On every touch system a drag over content scrolls, and a held press
  starts a selection. The two pointers get the same meanings by different gestures, and the screen looks the same
  to both, which is the owner's constraint.
- **Nothing new is built for the finger.** "A finger's drag means a mouse's drag after a hold" is the standing
  grammar for lifting. A selection is one more thing a mouse's drag means, so the finger selects by hold, then
  slide, through the same recognizer, once the recognizer works off the harness (U1).
- **Each rule sits beside its siblings.** The window's answer is a parent-side query on the climb, like
  `wantsDetachOfChild`. The text's answer is a query the hand asks at the press, like `detachesWhenDragged`. The
  pane's gate keeps its one predicate and reads one more booking. No rule needs a table of classes, a per-app flag
  or a pointer-type switch.
- **Why now.** The hit-shapes arc made a press meet the right widget; the content-drag fallback is the largest
  remaining place where a gesture does something nobody asked for, and it blocks selecting (a selection on content
  cannot coexist with "content moves the window").

---

## 4. The design

Three source changes, one per unit, each small. Every block below is the code as it passed the static gates and
the runs of §5.4, but for the one line §4.3 marks; the comments are part of the deliverable.

### 4.1 U1: the queue empties (`events-input/InputEventsQueue.coffee`)

The file's header comment, and `clear`:

```coffee
# The world's queue of input events: the browser's listeners and a playing macro push onto it, and the
# world drains it once a cycle (WorldWdgt._playQueuedEvents).
#   ⚠ I extend Array, and under this compiler that makes me an ordinary object wearing Array's methods:
# `push`, `splice` and `indexOf` keep my `length` and my elements together, but ASSIGNING `length` removes
# nothing -- the elements stay where they were, and `queue[0]` goes on answering an event that was
# played long ago. So I am emptied by taking my elements out (clear), and whoever reads my head reads
# an event that is really waiting (ActivePointerWdgt._holdDecisionTime: a still finger's hold is timed
# against the event queued next, when one is).
class InputEventsQueue extends Array
```

```coffee
  clear: ->
    @splice 0, @length
```

Nothing else changes: `_holdDecisionTime` is right once the queue's head is true.

### 4.2 U2: a window takes no drag through its content

`Widget.findFirstLooseWidget` (basic-widgets/Widget.coffee): the climb remembers the child it came through and asks
the parent one more parent-side question. The loop becomes:

```coffee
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

    return scanningWidgets
```

`FrameWdgt` (FrameWdgt.coffee), right after `wantsDetachOfChild`:

```coffee
  # MY STRIP MOVES ME, MY CONTENT DOES NOT. A drag that starts in my content and climbs to me finds
  # nothing to lift (Widget.findFirstLooseWidget asks me this of the child the climb came through), so
  # it is my content's to use: a pane scrolls by it, a text selects by it, and where neither does, it
  # does nothing. Taking hold of me is my strip's gesture -- my bar, a band's grip -- and my border's,
  # which reach me by another child or by none. Only while I have a strip to take hold of: a pop-up
  # with no title has none (_transientBarSpec, thickness 0), and still moves by its body.
  takesNoDragThrough: (aWdgt) ->
    aWdgt is @contents and @_barSpec().thickness > 0
```

What this does and does not touch:

- A press on the bar, a band's grip, the border or the resizer reaches the frame through another child, or lands on
  the frame itself (the climb's first line, `@rejectDrags()` then `!@grabsToParentWhenDragged()`, is asked of the
  pressed widget and never reaches the new question), so the window moves as before.
- A loose widget inside the content (a paragraph of a document being edited, a shape on a slide) is found by the
  climb BEFORE it reaches the frame, so it lifts as before.
- A docked band's content is another child of the host (`@contents` is the host's own content), so
  `wantsDetachOfChild` goes on deciding docks.
- A nested window (a window that is an item of another window's content): a press in the inner window's content
  stops at the inner window; it no longer reaches the outer one.
- `Widget.pressBegan` is untouched: the press still climbs and raises the window.
- With nothing booked to lift, the pane's detach gate is open, so a mouse's drag on an overflowing pane's own
  ground pans it (§1.3), in a window as on the desktop.

`FrameWdgt` stands at 192 methods of a ceiling of 193 (`buildSystem/check-complexity-ratchets.js`,
`METHOD_CEILINGS`); this member takes it to 193. No ceiling moves in U2.

### 4.3 U3: the hand's third meaning (`ActivePointerWdgt.coffee`)

**Fields**, after `_strokeScrollPane`:

```coffee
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
```

**Where the bookings are cleared.** Four one-line additions beside the existing ones:

- `_forgetPressBookkeeping`: `@textToSelectIn = undefined` right after `@wdgtToGrab = undefined`.
- `_forgetBookingsLeavingWith`: after the `_strokeScrollPane` line,
  `@textToSelectIn = undefined  if leavesWithIt @textToSelectIn` and
  `@textWithStandingSelection = undefined  if leavesWithIt @textWithStandingSelection`.
- `_forgetPressAndHoldRecognition`: `@_strokeSelects = false` after `@_strokeScrollPane = undefined`.
- `processPointerDown`, at its top: `@textToSelectIn = undefined` right after `@wdgtToGrab = undefined`.

And one line the dry run did NOT carry (§8 risk 4), in `_forgetGestureBookkeepingNoSettle`, the teardown's forget,
right after its `@_forgetPressBookkeeping()`: a standing selection outlives its press, so the press clear does not
reach it, and the hand outlives the world it was made in.

```coffee
    # ...and the text a drag left a selection standing in: it outlives its press, so the press clear
    # above does not reach it
    @textWithStandingSelection = undefined
```

**The booking**, in `processPointerDown`, right after `@wdgtToGrab = w.findRootForGrab()`:

```coffee
      # ...and the text a drag from this press selects in, where it landed on one that selects
      # (StringWdgt.selectsWhenDragged). Asked after the edit in progress ended or stayed (above): a
      # caret in the text is one of the two things that make it select.
      @textToSelectIn = w  if w.selectsWhenDragged?()
```

**The commit**, in `_notePressTravelledPastDragThreshold`: an `else if` on the existing `if @_strokeScrolls()`:

```coffee
    if @_strokeScrolls()
      pane = @_strokeScrollPane
      @_cancelPressOf (member) -> not pane? or (member isnt pane and pane.isAncestorOf member)
    else if @textToSelectIn? and @mouseButton is "left" and @strokeMeansMouseDrag()
      # THE STROKE SELECTS, from the slot the press went down on: fixed here, once, as its scroll is.
      # The press point is mapped into the text's plane now, before anything of the stroke has moved
      # the text (a caret following the selection can scroll the pane the text stands in).
      @_strokeSelects = true
      @textToSelectIn.beginDragSelection @textToSelectIn.screenPointToMyPlane @pressOriginPoint
      @textWithStandingSelection = if world.caret?.target is @textToSelectIn then undefined else @textToSelectIn
    return
```

**The standing selection's end**, a method placed after `strokeMeansMouseDrag`, and its one call as the first line
of `stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere`:

```coffee
  stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere: (actionedWdgt) ->
    # a selection a drag left standing in a text with no caret ends the way an edit does, by acting elsewhere
    @_endStandingSelectionUnlessPressedOn actionedWdgt
    if world.caret?
```

```coffee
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
```

**The click a selecting stroke owes**: none.

```coffee
  _strokeOwesNoClick: ->
    @_pressHoldFired or @_strokeScrolls() or @_strokeSelects
```

**The step.** `processPointerMove` ends with `@_dispatchEventsFollowingMouseMove mouseOverNew`; add one call after
it, and the method after `processPointerMove`:

```coffee
    @_dispatchEventsFollowingMouseMove mouseOverNew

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
```

⚠ **The `@mouseButton?` guard is load-bearing.** `_strokeSelects` and `textToSelectIn` are cleared when the next
press begins, not at the release (§1.2). Without the guard a pointer that moves after the release goes on
extending the selection: the dry run's first version had exactly this fault, found by the U3 test under script
drive, and the test parks the pointer after each drag so it stays caught (§5.4).

⚠ **Do not move the step into `_dispatchEventsFollowingMouseMove`.** That method is at its recorded complexity
(30); the step is its own method for that reason and because it is not a dispatch to what is under the pointer.

### 4.4 U3: the text (`basic-widgets/StringWdgt.coffee`)

**The declaration's comment**, on `isSelectable`:

```coffee
  # MY AUTHOR DECLARES MY TEXT SELECTABLE WHERE I TAKE NO TYPING (enableSelecting): a paragraph of a
  # document read in view mode, read-only code, an output. A standing declaration, written by my
  # author and by nothing else, which selectsWhenDragged reads; a text holding the caret selects
  # without it. A serializable MODE, never a pair of instance-assigned handler functions: an own
  # function property has no editable source, so a text carrying one in a snapshot's graph crashes
```

(the comment's remaining lines, about the serializer, stay as they are; only the head is rewritten, and its
"selection long was" history goes.)

**DELETE** `pressBegan`, `hoverMoved`, `pressMoved`, `_stepSelectionAt`, `_disableSelecting` and their comments
(the `#: event handling` heading goes with them if nothing is left under it; `enableSelecting` stays).

**ADD**, after `enableSelecting`:

```coffee
  # DOES A DRAG THAT STARTS ON ME SELECT MY TEXT? The hand asks it at the press (ActivePointerWdgt:
  # the stroke's selection), and from then on the stroke is a selection once it means a mouse drag --
  # a mouse's or a pen's at once, a finger's after its hold where a plain finger drag scrolls. Two
  # ways:
  #  - I HOLD THE CARET: an edit is under way in me, so a drag across my text selects in it and lifts
  #    nothing (rejectDrags), wherever I stand -- a paragraph of a document, a text box on a slide,
  #    a text on the desktop. With no caret in me the same drag lifts me where I am loose: the click
  #    that puts the caret in is what turns the drag from moving me to selecting in me.
  #  - MY AUTHOR DECLARED MY TEXT SELECTABLE (enableSelecting) AND NOTHING WOULD LIFT from a press on
  #    me (findRootForGrab answers nothing): content in view mode, a field or a code pane in a window,
  #    which its strip moves. No caret is needed, so text that takes no typing is selected, and
  #    copied, all the same.
  selectsWhenDragged: ->
    return true  if world.caret?.target is @
    @isSelectable and not @findRootForGrab()?

  # While I hold the caret no drag lifts me, or anything through me: the drag is a selection in my
  # text (selectsWhenDragged).
  rejectDrags: ->
    return true  if world.caret?.target is @
    super()

  # A DRAG'S SELECTION, driven by the hand (ActivePointerWdgt: the stroke's selection), with the
  # pointer in my plane: it begins at the slot the press went down on, and extends to the slot
  # nearest the pointer at each of the stroke's events, in either direction (startMark stays where it
  # began, endMark moves). A caret in me follows the moving end, as it follows a word a double click
  # selects, so what is typed next replaces the selection and Shift with an arrow extends it from
  # there.
  #   Where I take typing the drag opens my edit, as a click on me does, so what is typed next
  # replaces what the drag selects; only an edit that opens in my own text (_editsInline), since a
  # prompt opening under a drag would take the stroke from the hand. Where I take none, or my edit is a
  # prompt's, the selection stands with no caret (ActivePointerWdgt.textWithStandingSelection).
  beginDragSelection: (pos) ->
    @edit()  if @isTextEntryField() and world.caret?.target isnt @ and @_editsInline()
    slot = @slotAt pos
    @startMark = slot
    @endMark = slot
    world.caret.gotoSlot slot  if world.caret?.target is @
    @_changed()

  extendDragSelection: (pos) ->
    slot = @slotAt pos
    return if slot is @endMark
    @_setEndMark slot
    world.caret.gotoSlot slot  if world.caret?.target is @
```

**One query for "an edit of me opens in my own text"**, placed before `handOffToPopoutEditorIfOverflowing`, and
read by `edit` and `_editNoSettle` in place of the condition both spell out today:

```coffee
  # DOES AN EDIT OF ME OPEN IN MY OWN TEXT, a caret in me, and not in a prompt? Yes where my author says
  # so (alwaysEditsInline), or where the whole of my text shows in my box: a text cropped to fit is
  # edited in its prompt (editPopout), where all of it can be seen. A query.
  _editsInline: ->
    @alwaysEditsInline or @textPossiblyCroppedToFit == @transformTextOneToOne @text
```

```coffee
  edit: ->
    if @_editsInline()
      world.edit @
      return true
    else
      @editPopout()
      return undefined
```

(`_editNoSettle` the same, with `world._editNoSettle @`.)

**`activated`: a selection with no caret is a state, not an edit under way.** Two changes in its body:

```coffee
      previousCaretSlot = world.caret?.slot
      # a selection is carried through a click only in the text the caret is in (Shift with a click
      # extends it there). One standing with no caret -- a drag left it while I took no typing, or while
      # my edit opens in a prompt -- is no edit under way: the click opens the edit as on any text.
      unless @currentlySelecting() and world.caret?.target is @
        editResult = @edit()
      slotUserClickedOn = @slotAt pos
```

(it reads `if !@currentlySelecting()` today, which assumes a selecting text already holds the caret; with a
selection standing and no caret the next line that touches `world.caret` throws.) And in its `else` branch, where
the text takes no typing:

```coffee
    else
      # a click on me where I take no typing ends a selection a drag left in me, as a click in a
      # text being edited ends the one there
      @clearSelection()
      @escalateEvent "activated", pos, arg2, arg3, arg4, shiftKey, arg6, arg7, arg8, arg9
```

Also true-up the comment above `isTextEntryField`: its list of edit starts names "a press (pressBegan)"; that
entry goes, and "a drag that selects (beginDragSelection)" takes its place.

### 4.5 U3: the pane's gate reads the second booking (`basic-widgets/ViewportWdgt.coffee`)

`_strokeWouldLiftWhatItPressed` is RENAMED (its definition and its three callers: `latchStrokeScroll` and the two
arms of the scroll step) and reads one more booking:

```coffee
  # Is the stroke in flight about to ACT ON WHAT IT PRESSED -- lift it, or select in it -- rather than
  # scroll me? A widget under the press that detaches is about to be lifted, and a text that selects
  # (StringWdgt.selectsWhenDragged, booked by the hand at the press) is about to be selected in, so I
  # hold steady instead of scrolling: scrolling now would give the wrong cue right before the stroke
  # leaves the grab radius. A FINGER whose stroke does not mean a mouse drag is the other way round
  # (ruling I2): over my content a plain finger drag is a scroll whatever it is over, and the thing
  # under it is lifted, or selected in, only once a hold has armed the stroke. A mouse or pen stroke
  # always means a mouse drag, so for them this reads exactly as the two bookings.
  _strokeActsOnWhatItPressed: ->
    world.hand.strokeMeansMouseDrag() and (world.hand.wdgtToGrab?.detachesWhenDragged() or world.hand.textToSelectIn?)
```

⚠ **Keep this predicate on the pane.** Moving it to the hand leaves `strokeMeansMouseDrag` with no caller outside
its own class, which the call-separation gate fails (`[U]`, a public query only its own class asks; measured, §5.3).

### 4.6 U3: a copy takes the standing selection

`WorldWdgt.coffee`, first member under its `#: editing` heading:

```coffee
  # THE TEXT WHOSE SELECTION A COPY TAKES: the text being edited, or, with no edit under way, the text a
  # drag left a selection standing in (ActivePointerWdgt.textWithStandingSelection: a text that takes no
  # typing where it stands -- content in view mode, read-only code -- is selected with no caret in it).
  # undefined where neither stands. Asked by the clipboard's funnel (ClipboardInputEvent.fromBrowserEvent)
  # and by a macro's copy (MacroToolkit).
  textHoldingSelection: ->
    @caret?.target ? @hand.textWithStandingSelection
```

`events-input/ClipboardInputEvent.coffee`, in `fromBrowserEvent`:

```coffee
    selectedText = world.textHoldingSelection()?.selection() ? ""
```

and in the comment above it, the sentence "only when the text being edited has something selected. With nothing
selected, or no caret, it is left to the browser" becomes:

```coffee
  #   The event is claimed -- its default kept off and the selected text written
  # to the clipboard -- only when the text holding the selection has something
  # selected (WorldWdgt.textHoldingSelection: the text being edited, or, with no
  # edit under way, the text a drag left a selection standing in with no caret --
  # content in view mode, read-only code -- which a cut copies and leaves as it
  # is, since CaretWdgt.processCut deletes only through a caret).
  # With nothing selected, or no such text, it is left to the browser, whose default
```

`macros/MacroToolkit.coffee`, `_selectionToClipboardEvent_InputEvents`: `text = world.textHoldingSelection()?.selection()`
(it reads `world.caret?.target?.selection()` today), and the head of the comment block above the clipboard verbs
becomes "Clipboard CUT / COPY / PASTE for the text holding the selection (WorldWdgt.textHoldingSelection: the
active editing caret's, or one a drag selected in with no caret, which a copy reads and a cut leaves as it is),
driven through the INPUT-EVENT QUEUE like".

### 4.7 U3: what the deletions leave dead

- `CaretWdgt.gotoPos` (basic-widgets/CaretWdgt.coffee) had one caller, the deleted `StringWdgt.pressBegan`.
  DELETE it (the dead-methods gate fails the build otherwise).
- `MacroToolkit._aPressLeavesNothingForAClick`: delete the branch
  `if receiver.pressBegan is StringWdgt::pressBegan` (two lines) and, in the comment above it, the bullet "a TEXT's
  (StringWdgt.pressBegan) …"; in the comment of `_aPressOnlyRaisesAt` "Four presses of their own … a scroll pane's,
  the inspector's strip's, a text's and a row's" becomes "Three presses of their own … a scroll pane's, the
  inspector's strip's and a row's".
- `MacroToolkit.clickOnTextSlot_InputEvents`, its comment's last sentence becomes: "A text has no press of its own
  (a drag from the press may select in it, which a click never is), so the press itself only raises, as a control's
  does."

### 4.8 U3: the two build tables

`buildSystem/lib/pointer-handlers.js`, in `POINTER_HANDLERS`, after `pressMoved` (the raw-pointer gate fails a
method the hand hands a plane position that is not listed):

```js
  // the stroke's selection (a drag that selects in the text its press landed on): where it began,
  // then where the pointer is at each of the stroke's moves, over the text or not
  beginDragSelection:   { pos: 'plane' },
  extendDragSelection:  { pos: 'plane' },
```

`buildSystem/check-complexity-ratchets.js`. These are BUDGETS (the lint doc's §3b: a budget may be raised in the
same change, its dated reason beside the number; the owner's standing ruling of 2026-11-16, the right shape over
the count). Write each reason in the style of its neighbours, dated with the day you make the change:

| entry | from | to | the reason to state |
|---|---|---|---|
| `METHOD_CEILINGS.ActivePointerWdgt` | 85 | 87 | a stroke's third meaning, a selection, is decided where its lift and its scroll are: `_endStandingSelectionUnlessPressedOn`, `_stepStrokeSelection` |
| `METHOD_CEILINGS.WorldWdgt` | 157 | 158 | `textHoldingSelection`, the one answer the clipboard's funnel and a macro's copy share |
| `RECORDED['ActivePointerWdgt#processPointerDown']` | 19 | 21 | the press books the text a drag selects in, beside what a drag lifts |
| `RECORDED['ActivePointerWdgt#_forgetBookingsLeavingWith']` | (none, at the general ceiling of 15) | 17 | two more bookings a leaving widget is forgotten from |
| `RECORDED['StringWdgt#activated']` | 17 | 18 | a selection standing with no caret opens the edit |

`FrameWdgt` (193 of 193 after U2) and `Widget` (421 of 421) do not move. `StringWdgt` loses five methods and gains
five. If the gate reports a different number than this table, the code differs from §4: find the difference
before touching the table.

### 4.9 What every drag means afterwards

| the press lands on | a mouse's drag | a finger's plain drag | a finger's hold, then slide |
|---|---|---|---|
| a window's strip: its bar, a band's grip, its border | moves the window | moves the window | (the same; a bar arms at once) |
| a pane's own ground, something to scroll | pans the pane | scrolls it | opens the menu, then pans |
| a pane's own ground, nothing to scroll; any other content that is not loose | nothing | nothing | opens the menu |
| text declared selectable where nothing lifts (view-mode content, a field or code pane in a window), and any text holding the caret | selects | scrolls the pane; selects at once where nothing scrolls | opens the menu, then selects |
| a loose item with no caret in it (a paragraph of a document being edited, a text or shape on a slide or the desktop) | lifts it | scrolls the pane where one scrolls, else lifts it | opens the menu, then lifts it |
| a control (a slider, a button, a scroll bar, a divider) | its own gesture | its own gesture | its own gesture |
| a thing with no strip (an untitled pop-up, a desktop icon, a bare widget on the desktop) | moves it by its body | moves it | moves it |

The first column is also what a pen does. No row differs in what is DRAWN between the pointers.

### 4.10 Known limits, to be filed (`## BACKLOG detail`), not built

- A selection lives in ONE text: a drag does not select across paragraphs.
- A finger gets no selection handles: its selection is made in one hold-then-slide and adjusted by making it again.
- While a selecting drag is held at a pane's edge the pane does not keep scrolling; it follows the caret where
  there is one.
- With an edit under way in one text and a selection left standing in another, a copy takes the edited text's
  (`textHoldingSelection` prefers the caret); a press ends the edit or the standing selection first in every case
  a person reaches by pointer.
- A double click in view-mode text selects no word (`doubleActivated` escalates there, as before).
- Text that is editable but not declared selectable (a slide's or a dashboard's text) does not select in view mode
  (§9 D2).

---

## 5. What was measured (2026-12-15, at the heads in the header)

Nothing in this section is a prediction unless it says so. §5.5 lists what was NOT measured.

### 5.1 As shipped

- **App census** (`.scratch/drag-census/drag-census.js`, real browser mouse and touch input on the SWCanvas product
  page): 103 content surfaces over 15 app windows, in edit and in view mode. A mouse's drag moves the window on 67,
  lifts an item on 27, selects text on 0, scrolls on 0. A finger's drag moves the window on 50 (wherever nothing
  scrolls) and scrolls on 21.
- **Suite observer** (`drag-observer-prelude.js` on the audit-prelude rail, the suite staying green): by mouse, 615
  tests; a window is lifted by a press in its content in 6 tests and by its chrome in 66; a text is lifted in 20;
  no test selects by a drag. By finger, 598 tests, all passing.
- **The still finger** (`hold-probe-draft.js`, on `index.html` and `index-sw.html`): the press lands on the probe's
  box, the queue reports empty, and after ten times the hold time: `holdFired false, menuOpened false`, with
  `typeof queue[0]` reading `"object"` on the "empty" queue. With `clear` replaced in the page by §4.1's:
  `holdFired true, menuOpened true`, `typeof queue[0]` `"undefined"`, in about 0.7 s.

### 5.2 The prototype (a page patch, no source changed; `drag-rules-prototype.js`, `plant-U*.js`)

The whole suite by mouse, on the virtual clock, one unit at a time: U1's rule alone, 615 tests, 0 failed. U2's rule
alone, 5 failed, exactly the five content-drag tests of §6 U2. All three: 16 by mouse, 16 by finger, among them two
finger-only failures (`macroTextRunRowsReflectSelection`, `macroTextWdgtCaretKeepsCorrectAlignment`) that were
artefacts of the prototype, which stopped the press in the text; they do not fail with the real source (§10 R1).

### 5.3 The dry run: the static gates

Every edit of §4 was applied to the source and built. The build's gates failed twice before passing, and each
failure shaped §4:

1. `check-call-separation`, `[U]`: with the pane's predicate moved to the hand, `strokeMeansMouseDrag` had no caller
   outside `ActivePointerWdgt` (98 against a baseline of 97). `check-dead-methods`: `CaretWdgt.gotoPos`. Hence §4.5's
   warning and §4.7's deletion.
2. `check-complexity-ratchets`: the hand's method count, `_forgetBookingsLeavingWith` (17 against 15),
   `processPointerDown` (22 against 19) and `_dispatchEventsFollowingMouseMove` (32 against 30), with the step
   written inside the dispatch and the button test inside the press. `check-raw-pointer-reads`: the two new
   handlers unlisted. Hence `_stepStrokeSelection` as its own method, the button test in the travel branch, and
   §4.8's two tables.

With §4 as written: `fg build` exit 0, 0 violations; method counts Widget 421 of 421, WorldWdgt 158 of 158,
ActivePointerWdgt 87 of 87, FrameWdgt 193 of 193.

### 5.4 The dry run: the suite, the two new tests, the gestures

**The whole suite on the dry-run build** (the suite runner of §7.1 on the virtual clock), the two new tests in it,
gate-violations 0 and 8 of 8 shards complete in all four:

| run | tests | failed | the failing set |
|---|---|---|---|
| mouse | 617 | 15 | the 5 content-drag tests, `macroFingerSwipeOverSelectableTextScrolls`, 9 inspector picture tests |
| finger (`--pointer=finger`) | 600 | 13 | the same, less `macroFingerSwipeOverSelectableTextScrolls` and `macroInspectorSidewaysDragScrollsTheSet` (their failing halves are a mouse's) |
| script (`--drive=script`) | 617 | 15 | the mouse set |
| script and finger | 600 | 13 | the finger set |

- The 5 content-drag tests: `macroDocumentKeepsItsMargin`, `macroScrollPanelInWindowMovesWindowWhenDragged`,
  `macroInspectorSidewaysDragScrollsTheSet`, `macroViewModeContentGivesUpNothing`, `macroWindowGripStrip`. Their
  failing lines are quoted in §6 U2.
- `macroFingerSwipeOverSelectableTextScrolls`, mouse half: "(a) mouse, at the press: the paragraph kept the press"
  expected false, found true; "the paragraph opened its edit at the press" expected true, found false.
- The 9 inspector picture tests, every one in the churn set (§7.3): `macroAddEditSaveRenameRemoveProperty`,
  `macroDuplicatedInspectorsCloseIndependently`, `macroInspectorCodePaneRunsAgainstItsSubject`,
  `macroInspectorRejectsDrops`, `macroInspectorResizingOKEvenWhenTakenApart`, `macroInspectorScrollbarUnplugged`,
  `macroMultilineTextInputScrollsWell`, `macroPickingUpPartsFromInspector`, `macroWrappingTextFieldResizesOK`. A
  version of the same design with one member fewer on `StringWdgt` also failed a tenth,
  `macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways`: which churn-set tests fail follows the member
  counts, so any of the set may.
- `fg diffpage` on those inspector tests at dpr 1: every changed region lies in the member-list band; one was
  looked at pixel by pixel (`macroAddEditSaveRenameRemoveProperty` image 1: the member rows shifted by a few
  pixels, nothing else).
- No other test failed in any of the four runs.

**The two new tests** (Appendix B), on the dry-run build, each alone: PASS at dpr 1, dpr 2, by finger, by finger at
dpr 2, by script, by script and finger. What they were seen catching:

- With `_stepStrokeSelection` lacking its `@mouseButton?` guard, `macroDragOnTextSelects` FAILS five assertions (the
  selection runs on to where the pointer is parked: found "ond paragraph: words to select among, and enou…" for
  "ond paragraph").
- With `StringWdgt.activated` as it is today (`if !@currentlySelecting()`), the same test under `--drive=script`
  dies with `INPUT_ERROR: … TypeError: Cannot read properties of undefined (reading 'gotoSlot')` at the click on a
  paragraph holding a selection and no caret.
- On the as-shipped build both tests fail at their first new query (`docs.takesNoDragThrough is not a function`,
  `paragraph.selectsWhenDragged is not a function`): a failure, but not a behavioural one. Their behavioural proof
  is §7.2's plants.

**Gestures with real browser input** (`select-check.js`, `extras-check.js`, `hold-margin-check.js`; on the dry-run
build before its last two refinements, §5.5):

- A mouse's drag along a view-mode paragraph selects `"agraph 1 of a"`; it stands after the release; a click
  elsewhere clears it; nothing scrolls; the window does not move.
- A finger's swipe over the same text scrolls the document by 80. A finger's hold opens the menu; the slide
  dismisses it and selects.
- Edit mode, no caret: the drag lifts the paragraph. After a click in it: the drag selects, the caret following
  (slot 16); dragged far below the text, the selection runs to the text's end (caret at 92).
- A text free on the desktop: with no caret the drag moves it, with the caret in it the drag selects.
- A slide's title in view mode (editable, not declared selectable): nothing happens.
- A finger's hold on an edit-mode paragraph, then a slide: lifts it.
- A mouse's drag up in the margin of an overflowing view-mode document pans it (scroll 0 to 90), the window
  staying; on a document that fits, nothing. A finger's hold of 900 ms there opens the menu, and the slide pans.
- A copy through `CopyInputEvent.fromBrowserEvent` with a selection and no caret: the event claimed, the clipboard
  written `"agraph 1 of a"`; a cut copies and leaves the text.
- A drag on text in the window BEHIND raises that window and selects.
- No console error in any of them.

### 5.5 Not measured

- **The dry run's last two refinements** (a drag on a text that takes typing opens its edit, §4.4
  `beginDragSelection`; a click on a selection with no caret opens the edit, §4.4 `activated`) were measured by the
  four suite runs and the U3 test's scenes 5 and 7 only, not by the real-browser probes.
- **U2 alone and U3 alone with real source**: only all three units together were built. U2's and U3's own failing
  sets in §6 are derived from §5.2 and §5.4.
- **`fg presuite` and `fg gauntlet`** on the dry run: the paint audit, the dpr-2 suite, WebKit, the object-lifetime,
  storage and island gates, the menu and pin sweeps, and the scripting-API legs were not run on it.
- **U1's probe inside the smoke rig**, on the harness page, and its plant in the smoke's self-test: the probe was
  run standalone on the two product pages only.
- **§7.2's plants**: stated with predicted outcomes.
- **A finger's way to "Pick up"** a paragraph through the menu: a hold on a paragraph of a document being edited
  opens a menu whose rows are "Text", "Document", "Docs Maker"; the row that lifts is one level down and was not
  followed (U4 measures it).
- **Read-only code** (`docs/BACKLOG.md`, "Read-only code takes no selection"): not probed (U3 step 9).

---

## 6. The units

Run 1 is U0 to U5, in order. Each unit ends with its GATE. Commit points, where the start prompt grants commits:
after U1, after U3 (U2 and U3 together: both move the same inspector pictures, and one recapture serves both),
after U5. Run 2 follows only on the owner's word.

### U0 — orient and baseline

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`; kill the legacy screensaver if named. Start the ledger
   (§0.7 item 2).
2. Read the docs §0.1 names. Grep each method name of §1 and confirm the quoted code still reads as quoted; where
   it does not, stop and re-derive §4 for that site before editing (the design is §4's shape, not its line numbers).
3. `fg presuite`, in the background with a log. **Gate: PASS.** A red baseline is not this plan's to fix: stop and
   report.

### U1 — the queue empties

1. Edit `events-input/InputEventsQueue.coffee` as §4.1.
2. Add the still-finger probe to `Fizzygum-tests/scripts/smoke-boot-headless.js` (Appendix C: the page function
   `inPageHoldProbe`, its seat before the rotation probe, its verdict under a rule `HOLD_FIRES`, a "WHY THE
   STILL-FINGER PROBE EXISTS" paragraph in the header beside the rotation probe's).
3. Add its plant to `Fizzygum-tests/scripts/smoke-boot-selftest-headless.js` (Appendix C): the build refuses a gate
   whose rule no proof plants.
4. `fg build`. Then the boot smoke and its self-test, each alone (§7.1 gives the commands): the smoke must print
   `BOOT OK` and a `[PASS] a still finger's hold fires` line under every page; the self-test must pass with
   `HOLD_FIRES` among the rules seen failing under their plant.
   - If the probe fails on the harness page only (`pressLanded` false): something else stands at the box's place
     there. Read what (`world.topWdgtSuchThat`), move the box to a free place on all pages, and say so in the
     ledger. Do not drop a page silently.
   - **Bite proof by hand, once:** restore `@length = 0` in the source, build, run the smoke: it must print the
     `HOLD_FIRES` failure. Put §4.1 back, build.
5. **Gate:** `fg presuite` PASS (predicted: no test changes, §5.2).

### U2 — a window moves by its strip alone

1. Edit `Widget.findFirstLooseWidget` and add `FrameWdgt.takesNoDragThrough` as §4.2. True up the comment of
   `Widget.grabsToParentWhenDragged` ("so the hand climbs as from a child the flip locked and takes the content as
   a whole" becomes: the climb ends at the window, which takes no drag through its content, so the drag lifts
   nothing).
2. `fg build`. Predicted: no gate moves (FrameWdgt 193 of 193).
3. Add `Fizzygum-tests/tests/SystemTest_macroWindowMovesByItsStripAlone/` (Appendix B.1; from
   `.scratch/drag-meanings/tests-draft/` if present). Prove it (§7.2).
4. Rewrite four tests. Each fails today's expectation by the lines quoted; change what the test STATES (the
   assertion, its label, the comments around it, and the test's metadata fields that describe it), not only the
   expected value:
   - **`macroDocumentKeepsItsMargin`**, leg L5. Mouse: "L5 mouse: a press-drag in the margin moves the window by
     the drag, and scrolls nothing — expected: 30,20,0 found: 0,0,0". Finger: "L5 finger: on a document that fits,
     a plain drag in the margin moves the window by the drag — expected: 30,20,0 found: 0,0,0". The rule now: a
     drag in the margin is the document's. Mouse half: make the drag the one the finger half makes on the
     overflowing document (up, 40 past the range) and assert the same pair, the scroll at its range and the window
     where it was. Finger half on the fitting document: the window stays and nothing scrolls ("0,0,0").
   - **`macroViewModeContentGivesUpNothing`**, scenes 2 and 3: "... and moves D by the drag on R — expected: 330@40
     found: 300@20", the same on L. R and L still stay in P's panel (that is the test's subject and it still
     passes); D now stays where it is: expect `docsPosition.toString()`, drop the two put-backs
     (`docs.moveTo docsPosition`), and rewrite the head comment's "a drag on it takes the content as a whole -- its
     window moves, by the drag".
   - **`macroWindowGripStrip`**: "it moves the window Q3 stands in — expected: 40@20 found: 60@40". The press
     there is in Q3's content: nothing moves. Expect `salesPosition.toString()`, relabel ("it moves nothing: the
     press is in Q3's content"), drop the put-back, rewrite the comment above it.
   - **`macroInspectorSidewaysDragScrollsTheSet`**, mouse half: "a MOUSE's drag on a column's HEADER moves the
     WINDOW by the drag and lifts NO column … — expected: 60,-40,450x808,true,377,false found:
     0,0,450x808,true,377,false". The window stays: expect `"0,0"` in the first place, relabel, and rewrite the
     section's comment and the step's `why` ("takes the window instead").
5. Retire **`macroScrollPanelInWindowMovesWindowWhenDragged`** (`git rm -r` its directory under
   `Fizzygum-tests/tests/`; never through the builds symlink). Its whole subject, stated in its name and its own
   comment as "arguably a little SILLY", is the behaviour §4.2 removes; what stands at that seam now (a pane in a
   window pans by a drag on its ground and the window stays) is asserted by step 3's test. Record the retirement in
   the ledger's digest, and grep both repos for its name (a sibling test's metadata mentions it:
   `SystemTest_macroLockedScrollPanelScrollsWhenDragged.js`; reword that mention).
6. In `macroViewModeSheetRefusesEditing` (it passes): the comment "a drag on it takes the content as a whole (here,
   the Docs Maker)" and the put-back under "the drag moved the Docs Maker" state the old rule; rewrite the comment
   and delete the put-back.
7. Run each rewritten test alone, by mouse and by finger (§7.1).
8. **Gate:** `fg presuite` fails by NOTHING but churn-set tests, each by pictures alone (§7.3). Any other failure:
   stop rule.

### U3 — a drag on text selects

1. Edit the hand (§4.3), the text (§4.4), the pane (§4.5), the copy path (§4.6), the deletions (§4.7), the two
   tables (§4.8). True up two comments that name `StringWdgt.pressBegan`: in `Widget.grabsToParentWhenDragged`
   ("An editable text standing there opens its edit at the click, not at the press (StringWdgt.pressBegan reads
   this funnel)": a text has no press of its own, so the sentence ends at "at the click") and in
   `authoring/CanvasGlassTopWdgt.pressBegan` ("that the text passes on to me (StringWdgt.pressBegan: a text that
   starts no selection there)": a text passes every press on).
2. `fg build`. The gates of §5.3 are the ones this unit meets; with §4 as written they pass.
3. Grep both repos, `.coffee`, `.js` and `.md`, for `_stepSelectionAt`, `_disableSelecting`,
   `_strokeWouldLiftWhatItPressed`, `gotoPos`, `StringWdgt.pressBegan`, `StringWdgt::pressBegan`,
   `StringWdgt.hoverMoved`: outside `docs/archive/` and this plan, none may remain (§12 lists the doc sites; a test's
   metadata `provenance` that tells history may keep the old names).
4. Add `Fizzygum-tests/tests/SystemTest_macroDragOnTextSelects/` (Appendix B.2). Prove it (§7.2).
5. Rewrite **`macroFingerSwipeOverSelectableTextScrolls`**, mouse half of scene (a): the paragraph has no press of
   its own, so at the press the pane took it (`isPressTakenForScrolling()` true) and no edit is open; after the
   release, which never travelled, the click opened the edit and nothing scrolled. Keep the setup click: it still
   makes the press arrive with no move before it, which is the finger half's subject (a finger landing where a
   mouse last stood). Rewrite the head comment, the setup step's `why` and the two "still armed for selecting"
   labels (the text is DECLARED selectable; nothing arms or disarms it), and the metadata's `intent` and
   `assertions`.
6. Run U3's two tests and every test of U2 again, each alone, on both pointers.
7. `fg presuite`: predicted to fail by churn-set tests alone. Look at them (§7.3), then ONE
   `fg recapture-inspector` (about 25 minutes, in the background).
8. **Gate:** `fg presuite` PASS.
9. `docs/BACKLOG.md`, under `archive/find-in-code-plan.md`: "A finger selects a word, not a range" is answered by
   hold, then slide; "Read-only code takes no selection" is to be CHECKED, not assumed: open an inspector on a
   widget in a probe (or by hand in the built page), drag across read-only code, copy. Where both hold, move the
   two lines to this plan's `## BACKLOG ledger` as closed; where one does not, leave its line and say why in
   the ledger.

### U4 — the grip study (prepares the owner's decision D1; builds nothing)

The question: in a document being edited, a drag on a paragraph should select (R3), so the paragraph needs another
way to be lifted. Three candidates; the study MEASURES each and shows them to the owner. No source changes.

- **A. No new chrome.** The paragraph's menu already lifts it ("Pick up"; `Widget.pickUpMenuAction`). Measure the
  path by mouse (right click) and by finger (hold): how many rows, how many taps, where "Pick up" is (§5.5).
- **B. A tab on the paragraph holding the caret.** One 44 px target at the paragraph's corner, shown only while the
  caret is in it, dragged to lift (the handle a word processor shows at a table's corner). Measure the room: the
  page gutter is 8 (`windowPageGutter`), the space between items 8 (`documentItemSpacing`), an item's side padding
  10 (`documentItemHorizontalPadding`); a 44 px target (`minimumTargetSize`) fits in none of them, so the tab
  overlaps a neighbour or the paragraph's own first line. Show where it would sit, as a mock drawn over a real
  screenshot and labelled MOCK.
- **C. The halo's move handle.** The handles a widget's "resize/move" row shows already include a move handle, 44
  px (`handleSize`), at the top left (`HandleWdgt`). Measure what it takes to reach it from a paragraph by each
  pointer, and what else the halo shows.

Deliver `Fizzygum-tests/.scratch/drag-meanings/review/grip.html` (local; the owner opens it): per candidate, real
screenshots at dpr 2 of a Docs Maker in edit mode with the caret in a paragraph, the measured path for each
pointer, the 44 px rule checked against measured rectangles, what it adds to the screen, and what it collides
with; then a recommendation. Save each picture also as a JPEG about 780 px wide beside it (the owner may read on a
phone). Write the probe under `.scratch/drag-meanings/` on the pattern of Appendix C's standalone runner.
**Gate:** the page exists, every number on it was measured by the probe, and the digest asks D1.

### U5 — docs, backlog, the close

1. The docs of §12. Present tense; no "now", "used to", "no longer".
2. `docs/BACKLOG.md`: the section and the five lines `## BACKLOG detail` gives, each under the recorded length
   (`check-doc-narration` fails a longer one).
3. `fg gauntlet`, in the background (about 50 minutes; one ETA up front, a status line about every 5 minutes).
   **Gate: every leg PASS.** A leg that fails and passes alone is a load-sensitive fault to find, not a pass.
4. The review (§7.5), the proposed commit messages, the digest. STOP: Run 2, any push, and the plan's move to
   `docs/archive/` are the owner's.

### Run 2 — a document's paragraph selects on a drag, and every item moves by its grip (D1 = B, ruled 2026-12-15)

**What changes, for a person.** In a document being edited, a drag on one of its paragraphs selects in it, opening
its edit, as a drag on text everywhere else does; it no longer lifts the paragraph. Beside every item of the page (a
paragraph, a clock, a picture, a list) a GRIP (six dots, a 44 px target) stands level with a text's first line or
another item's top, in a room the page keeps on its left while it is edited; a drag from a grip lifts its item, by
either pointer (a finger needs no hold), and the drop places it in the flow. A drag on the item itself keeps the
item's meaning: a paragraph's selects, a clock's (meaning nothing else) still lifts.
View mode keeps no room and shows no grip. On a free canvas, where nothing places a text, the caret goes on deciding
(§4.4). And a stroke that scrolls a pane goes on scrolling it until its release wherever the pointer goes, as a
phone's scroller does (item 6).

**The owner's rulings, 2026-12-15:** D1 = B; then, seeing the dry run, a grip beside EVERY paragraph while edited
(the room is kept anyway; the dry run stood one only beside the caret's paragraph), and the scroll fix of item 6 in
this run (asked whether touch could not scroll a view-mode document: it could, until the finger left the document).
Then, 2026-12-16, seeing a dropped clock's room empty beside the paragraphs' grips: a grip beside EVERY item, so the
room means one thing on every row (the grip was `ParagraphGripWdgt`; it is `ItemGripWdgt`, the test
`macroDocumentItemMovesByItsGrip`). Asked whether a tall item scrolled past its first line should keep its grip in
view (a sticky grip, re-placed at every scroll step), the owner kept it at the first line (2026-12-16).

**The mechanism** (every name below exists on the Run 2 tree; grep it):

1. **The funnel asks the holder.** `Widget.findFirstLooseWidget`, after its `nonFloatDragging` check, returns
   undefined when `@parent?.takesNoDragThrough? @` says so. `VerticalStackPanelWdgt.takesNoDragThrough aWdgt` asks
   its viewport `takesNoDragThroughItemOnPlane @, aWdgt`; `DocumentViewportWdgt` answers yes for an item of its own
   contents panel (`isMyContentsPanel`) that is declared selectable (`isSelectable is true`) and is not a template.
   So `findRootForGrab` answers undefined on such a paragraph, `selectsWhenDragged` answers yes (§4.4: declared, and
   nothing would lift), and the hand's third meaning (§4.3) selects; `beginDragSelection` opens the edit where the
   text takes typing. The Templates window's items are templates: they still lift (copies), and none selects.
2. **The room.** `VerticalStackPanelWdgt._leftPadding` answers `@parent?.leftPaddingOfPlane?(@) ? @padding`, and every
   reader of the stack's left inset reads it: `availableWidthForContents`, `preferredExtentForWidth`,
   `subWidgetsMergedPreferredBounds`, the arrange's left position and `_childLeftInStack` (a centred item centres in
   the column right of the room). `DocumentViewportWdgt.leftPaddingOfPlane` answers `documentItemSpacing +
   minimumTargetSize` (8 + 44 = 52) while `_keepsTheGripsRoom`: the page is edited (`not sitsInViewModeContent`) and
   holds an item (`_isAnItemOfMyPage`: whatever the page lays out, never a drop slot, an adder or a template); else
   undefined, so the stack keeps its own padding (view mode, a page of templates). The room is 44 px, not the study's 36 (U4): the grip is a control a finger must hit (the 44 rule).
3. **The grip.** `ItemGripWdgt` (`authoring/`, the lazy `authoring` part) wearing `ItemGripIconAppearance`
   (`authoring-icons/`, a `SizeAwareIconAppearance`: six dots in `Theme.itemGripInk`, `itemGripActiveInk`
   while pressed or rested on). 44 × 44; `findRootForGrab` answers its `item`; `ownsDragsStartingOnMe` (a
   finger's press arms at once); `isLayoutInert` (no arrange counts it); `skipsAddShadowManagement`;
   `excludedFromEditorFocusTracking` (a press on it keeps the edit); `isLeftOutOfCopiesAndSaves`.
   `DocumentViewportWdgt._placeItemGrips` runs at the end of each `_positionAndResizeChildren`: while the page
   is edited, ONE grip on the plane beside each item of the page, standing (`standBeside`, from
   `_standGripBeside`) at `plane.left() + documentItemSpacing`, its middle level with the middle of a text's first
   line (`slotCoordinates 0` plus half a `linePitch`) or of any other item's top line (its top `minimumTargetSize`
   tall, the whole item when shorter); `_gripsToKeepOn` keeps one grip per such item and destroys every other (its
   item gone, a second for the same item); in view mode every grip goes. A grip SHOWS exactly while its item shows
   (`ItemGripWdgt.showAsMyItemShows`, asked as it is stood): a shown grip beside a hidden item would be six dots
   beside nothing, measured: `macroMenuRowKeepsTheSelection` compares a hidden paragraph's page with a binned one's.
   A hide moves no layout, so `Widget.hide` / `show` tell the holder (`_reactToChildShownOrHidden`, the callback
   scheme's name, as `_reactToChildCollapsed`), and `VerticalStackPanelWdgt` tells its viewport
   (`DocumentViewportWdgt.noteItemShownOrHidden`), which shows or hides the item's grip: pixels only. A first
   shape scheduled a re-layout there instead, and the gauntlet's capstone leg failed it: `hide` and `show` are
   public and do not self-settle (some 25 callers run inside layout passes, where a settle throws), so the re-layout
   was an end-of-cycle push (`CARELESS_PUSH`, the grip test and `macroMenuRowKeepsTheSelection`). Not
   `toggleVisibility` (the caret's blink) nor `__hide` (silent internal bans). A COPY of a document holds no grip
   (left out) and is made laid out, so no arrange would stand them: `DocumentViewportWdgt._reactToBeingCopied`
   schedules its re-layout, as a restored viewport does (`ViewportWdgt._afterDeserialization`). Measured: the
   gauntlet's script legs failed `macroSecondBandJoinsItsSide`, whose copied Docs Maker showed a grip only where a
   script drag happened to re-arrange it, and whose events-mode reference, recaptured, had none.
   The grips are layout-inert, and two hand counts of a page's children had to stop counting them:
   `SimpleTextWdgt._isMyViewportsLoneText` (a document's lone paragraph lost its "Soft wrap" row: measured, the
   pinned-menu test threw) and `DocumentWdgt.hasStartingContentBeenChangedByUser`; both read
   `childrenNotHandlesNorCarets`. Added during the arrange, a grip is free-floating and inert and moves no layout
   (`Widget._invalidateLayout`). The three methods are split along keep / make / place: the one-body version measured
   cognitive complexity 17 against the ratchet's 15. A press on a grip lifts its item, and
   `ActivePointerWdgt.grab` ends any edit.
4. **The focus.** A stroke that selects names its text the editor focus
   (`ActivePointerWdgt._notePressTravelledPastDragThreshold` → `_focusAsAClickOnNoSettle`), as a click, a drop and a
   finger's hold already did. Without it a MOUSE drag that selected (and opened the edit) left the text tools dim
   over its selection, where a finger's hold-then-slide lit them: a Run 1 gap, found by LOOKING at the new test's
   first picture, on the main path once every document paragraph selects on a drag.
5. **The toolkit** (`src/macros/MacroToolkit.coffee`, indexed in `src/macros/CLAUDE.md`): L2 `itemGripOf
   item` (the grip standing beside it, or undefined); L2 `dragItemGripTo grip, dropPoint` (a mouse's is
   `dragWidgetTo`'s float-drag, by script in script mode; a finger's a plain touch drag, `_dragChromeFromTo`, as the
   handle verbs: the grip owns its drags); L3 `dragItemByItsGripTo_InputEvents_Macro item, dropPoint` (the
   grip's drag; NO ITEM GRIP where none stands). Both verbs have a row in `Fizzygum-tests/scripts/aim-census.js`
   (the build's `--tables-only` gate).
6. **A stroke's scroll goes on past its pane's edge.** `ViewportWdgt.takeStrokeScrollFrom`: the per-frame step and the
   release's flush read no bounds, so the pane a stroke latched scrolls by the whole stroke until its release (the
   press-inside check of the one-cycle collapse stays). Measured before (`run2/viewmode-touch-probe.js`, real touch,
   dpr 2): a view-mode document's 120 px swipe up from 67 px below its top scrolled 60 and stopped as the finger
   crossed onto the toolbar; from lower down, 120. A swipe in the upper part of a document scrolled little.

**Measured (the dry run of the caret-only grip, 2026-12-15, `Fizzygum-tests/.scratch/drag-meanings/run2/run2-probe.js`,
dpr 2, SW page, both pointers).** No console error. A mouse drag on a caret-less paragraph opens its edit and selects; the grip
stands 44 × 44 beside it; a drag of the grip carries the paragraph and the drop reorders the flow; the grip follows
the caret to another paragraph and moves with the layout when a paragraph above grows; a click on bare desktop
removes it. A finger's plain swipe scrolls (67 px), a hold-then-slide selects and stands the grip, a tap stands it,
and a finger's drag of the grip with no hold lifts. View mode: no room, no edit, no grip. The room narrows every
edited document's column by 44 px (a Docs Maker's paragraph at the probe's window 486 → 442).
The presuite on the dry run (before items 4 and 5 and the Templates fix): 55 tests fail at dpr 1. Nine fail an
assertion: six whose fixture is sized to the old column (each expectation moved by the room, or the fixture
widened by 44 px so it holds what it held), and three that lift a declared-selectable paragraph by a drag on it or
read the old rule (lifted by the grip now; one of them, AllReflows, also widened). The other 45 differ in pictures only, the room moving every edited
document's paragraphs; two of them (the FindInCode tests) count classes and their declarers, which the two new
classes move.

#### R1 — the mechanism (DONE on the working tree)

Items 1 to 5 above. **Gate:** `fg build` OK (the method-categories budget is met by `#:` markers on the two new
classes, not by a raise); the probe as measured above.

#### R2 — the tests (DONE on the working tree)

- **Fixtures sized to the old column:** `macroDocumentKeepsItsMargin` (L1 reads the room: `spacing + gripRoom`),
  `macroCopiedLayoutMenuDrivesTheRealSpec` (the centre right of the room), `macroSimpleDocumentHandlesInspector`
  (the document 450 → 494, the drag-out point with it), `macroInspectorBehavesTheSameInEveryHolder` (800 → 844),
  `macroIconDroppedIntoDocumentFlows` (250 → 294), `macroWheelOverAPaneAtItsEndScrollsTheEnclosingPane` (300 → 344),
  `macroSimpleDocumentAllReflowsCorrectlyAsIChangeFontSize` (370 → 414).
- **Lifts by the grip:** `macroEditingFollowsAParagraphOffScreen` step 4 and `AllReflows`' reorder, by
  `dragItemByItsGripTo`. `macroDragOnTextSelects`: with no caret in edit mode P lifts nothing and selects.
- **The new test `macroDocumentItemMovesByItsGrip`** (values and two pictures; a Docs Maker of paragraphs and a
  clock): the room's insets; a grip beside every item, a paragraph's by its first line, the clock's by its top; the
  clock still lifts on a drag; a drag on P selects, opens the edit, names P the focus, lifts nothing; a click on a
  grip keeps the edit; the grips stay when the edit ends; a paragraph added gets one, one destroyed takes it, one
  hidden has none until shown (bite: `run2/plants/hide-tells-no-one.js`); P moves by its grip to the end of the flow
  and the clock by its grip between two paragraphs, each grip with its item; view mode has no room and no grip, and
  edit mode again has both; the Templates window keeps no room and its items lift and do not select. Captured at
  dpr 1 and 2 on both pointers (mouse and finger byte-identical).
- **The new test `macroScrollStrokeGoesOnPastThePanesEdge`** (values): a stroke from the gap near a view-mode
  document's top to 40 px above it scrolls by its whole travel, both pointers. Bite: a page plant refusing a pane's
  scroll while the pressed pointer stands outside it (`run2/plants/scroll-stops-at-edge.js`) fails it (32 / 43 of 86).
- Both new tests' follower sequence, on both pointers: no `WORLD_INVENTORY_` line (§7.2).
- **Gate:** every test above passes every assertion on mouse, finger and script (pictures aside, until R3).

#### R3 — the pictures (needs the owner's grant: a mass recapture)

`fg recapture --auto --dprs=1,2`, then `fg recapture --auto --pointer=finger --dprs=1,2`, after a build; the
inspector churn (`fg recapture-inspector`) if the new classes move an inspector picture. **Gate:** `✅ RECAPTURE
COMPLETE` on both pointers, and a LOOK at a sample of changed pictures: every change is the room (paragraphs 44 px
right and narrower in an edited document), a grip beside each of its items, a reorder by a grip, or a scroll
that went on past a pane's edge.

#### R4 — docs and backlog

`docs/architecture/input-and-gestures.md` "What a drag means": a document's paragraph selects, its grip lifts it, and
a selecting stroke names the focus ("The stroke's selection"). `visual-design-system.md`, the document's margin: the
room and the grips. `viewports-and-planes.md`, "Drag-to-scroll": a stroke scrolls its pane wherever it goes.
`docs/BACKLOG.md`: close "A paragraph of a document being edited lifts on a drag unless the caret is in it"; file
"A paragraph's Resize/move… shows its handles on the document's page, and its move handle moves nothing" (U4's
candidate C, measured: the halo climbs to the first holder that floats free, `Widget.
_showResizeAndMoveHandlesAndLayoutAdjustersNoSettle`; two of its five handles stand below the pane's visible edge).

#### R5 — the close

`fg gauntlet` (every leg PASS), the review page (§7.5, Run 2's changed pictures), the proposed commit messages.
STOP: commit, push and the plan's move to `docs/archive/` are the owner's.

---

## 7. Verification protocol

### 7.1 The commands

All `fg` calls by absolute path, `/Users/davidedellacasa/code/Fizzygum-all/fg`; never piped through a filter when
the exit code decides something. The node scripts run with `Fizzygum-tests/` as the working directory (a guard
hook blocks them from anywhere else).

| what | command | time |
|---|---|---|
| build, with every static gate | `fg build` | ~1 min |
| one test | `fg test SystemTest_<name>`, or `node scripts/run-macro-test-headless.js SystemTest_<name>` with any of `--pointer=finger`, `--dpr=2`, `--drive=script` | seconds |
| tests in order, one browser | `node scripts/run-sequence-headless.js [flags] SystemTest_A SystemTest_B` | seconds |
| the whole suite, one axis | `node scripts/run-all-headless.js --clock=virtual` with `--pointer=finger` and/or `--drive=script` | ~1 min |
| the boot smoke; its self-test | `node scripts/smoke-boot-headless.js`; `node scripts/smoke-boot-selftest-headless.js` | ~1 min; several |
| the inner gate | `fg presuite` (background, log) | ~5 min |
| the inspector pictures | `fg recapture-inspector` (background, log) | ~25 min |
| a picture review page | `fg diffpage <names…> --dprs=1` | ~1 min |
| the commit-point gate | `fg gauntlet` (background, log) | ~50 min |

A suite PASS is `failed: 0` AND every shard complete AND `gate-violations: 0`; a run whose shards did not complete
measured nothing. A stale-build refusal means a source changed after the last build: build, do not override.

### 7.2 A new test's proof

Each of the two new tests, before it counts:

1. Alone: dpr 1, dpr 2, `--pointer=finger`, `--pointer=finger --dpr=2`, `--drive=script`,
   `--drive=script --pointer=finger`. All PASS (measured on the dry run, §5.4).
2. **Seen failing under a plant**, through the plant rail (`--prelude=/abs/plant.js`, `Fizzygum-tests/CLAUDE.md`):
   write the plant file under `.scratch/drag-meanings/` with a few lines of node that write the text
   `whenPresent('<name>', ['<hook>'], function () { … })` returns (`scripts/lib/gate-bite-proof.js`; it waits for
   the class and gives up loudly if the hook is missing). The plants and what each must make fail (PREDICTED, not
   measured):
   - `macroWindowMovesByItsStripAlone`, hook `FrameWdgt.prototype.takesNoDragThrough`, replaced by
     `function () { return false; }`: the funnel's assertion (1) and the two content drags (the window moves).
   - `macroDragOnTextSelects`, hook `StringWdgt.prototype.selectsWhenDragged`, replaced by
     `function () { return false; }`: the view-mode premise and every selection assertion.
   - `macroDragOnTextSelects`, hook `ActivePointerWdgt.prototype._stepStrokeSelection`, replaced by the method
     without its `@mouseButton?` test: the five assertions of §5.4 (this outcome WAS measured, on a build lacking
     the guard).
   A plant that leaves its test green means the test does not hold that rule: fix the test, not the plant.
3. A follower clean: `run-sequence-headless.js` with the new test first and `SystemTest_macroDocumentKeepsItsMargin`
   after it, at dpr 1 by mouse and by finger. A follower that fails only there is a state leak from the new test.
4. Its metadata (`intent`, `scenario`, `assertions`, `provenance`, tags) says what the macro does; the test
   directory holds the two files and nothing else.

### 7.3 The inspector pictures

`Fizzygum-tests/scripts/inspector-churn-set.json` names the tests whose pictures show a live inspector member
list: adding or removing a member of a listed class moves their pixels and nothing else. U2 and U3 add and remove
members, so tests of that set fail by pictures from U2 on (§5.4 names the nine seen). The rule:

- A failing test is "churn" only if it is IN the set AND fails by pictures alone AND `fg diffpage` shows every
  changed region inside the member list. LOOK at the page for at least three of them, and at every one the
  classifier marks REVIEW; say in the ledger what was seen.
- ONE `fg recapture-inspector`, after U3's source is final (step 7). It recaptures the set on both pointers.
  The owner's standing word covers this recapture and no other.
- After it, `fg presuite` is green. A churn-set test still failing is not churn.

### 7.4 What may change in a test

- Value assertions of the six tests §6 names: the expected values, labels, comments and metadata, as §6 states.
- No picture outside §7.3's set is recaptured in this plan. One that changes is a stop rule.
- A test not named in §6 that fails is a stop rule, not a rewrite.

### 7.5 The end-of-arc review

At U5, one local page, `Fizzygum-tests/.scratch/drag-meanings/review/index.html`, opened for the owner: the table
of §4.9 as built; for each unit, what changed and the gate's verdict; the six tests, before and after, with the
retired one named; the inspector recapture's count and the pictures looked at; the gauntlet's verdict line; the
grip study's link and D1; every deviation from this plan and why; the proposed commit messages. The ledger's
digest carries the same in words.

---

## 8. Risks

1. **Something else relied on the window moving by its content.** The suite says five tests did (§5.4) and the
   census says 67 surfaces do. A person's habit is not in either: the owner ruled it (R1). Mitigation: none
   needed beyond the review; the rule is one method (`FrameWdgt.takesNoDragThrough`) and reverts in one line.
2. **A mouse's drag pans every overflowing pane in a window** (a list, a code pane's ground beside its text, an
   inspector column). That is the pane's standing rule on the desktop, now reached in windows. It was measured on
   a document (§5.4) and passed the suite; other panes were not probed one by one. If a pane should not pan by a
   mouse's drag, that is the pane's own answer (`claimsPlainDragsForScrolling` and its scroll policy), not an
   exception in the funnel. File what is found; do not special-case in U2.
3. **The legs the dry run did not run** (§5.5): the paint audit, dpr 2, WebKit, the object-lifetime gate. The
   hand's three fields are widget references; §4.3 clears them where a booked widget dies and at a teardown.
   `vmtruth` in the gauntlet judges that; a `WORLD_INVENTORY` or retention finding names the field.
4. **The teardown line of §4.3 was not in the measured dry run** (one assignment in
   `_forgetGestureBookkeepingNoSettle`). It is the one line of §4 that was not built before this plan was written.
5. **A selection that scrolls its own pane.** A caret following the moving end scrolls a pane to keep itself in
   view (`CaretWdgt.gotoSlot`); the press point is mapped once, before that (§4.3's comment), and each step maps
   the pointer afresh. Dragging past a short pane's edge was measured in one case (the selection ran to the text's
   end). A feedback loop there would show as a selection racing ahead of the pointer: report it, with the scene.
6. **A text that takes typing opens its edit from a drag** (§4.4). On a touch device that summons the on-screen
   keyboard, as a tap on the field does. Measured by the suite on the finger axis only through U3's test.
7. **Editor chrome keeps a standing selection alive** (a press on a window's bar, a toolbar, a menu). That is what
   lets a menu row act on it; it also means the selection survives a mode flip by the pencil, and a click on the
   text then opens the edit (§4.4 `activated`, U3's scene 5).
8. **The smoke probe on a slow machine.** It waits for the hold's EVENT, bounded at ten times the hold time, and
   reads no state after a fixed sleep. If it is seen flaking under gauntlet load, the bound is the thing to
   question first, then whether the cycle clock advanced; never add a retry.
9. **Docs drift.** Four architecture docs describe the mechanisms §4 changes (§12). A doc left stating the old
   press handler is a finding of the `refs` leg only where a name no longer resolves; the rest is on the executor.

---

## 9. Owner decisions

Each has a default the run takes without waiting.

- **D1. How a paragraph of a document being edited is lifted once a drag on it selects** (Run 2): the menu's "Pick
  up" alone (A), a tab on the paragraph holding the caret (B), the halo's move handle (C), or another. U4 shows
  them. **Ruled by the owner, 2026-12-15: B**, a grip for both pointers in a room the page keeps while edited, then,
  seeing the dry run, a grip beside EVERY paragraph (not only the caret's), then beside every ITEM (2026-12-16: a
  dropped clock's room stood empty); A stays as it is; C is filed (§6 Run 2, R4).
- **D2. Does text that is editable but not declared selectable select in view mode** (a slide's title, a
  dashboard's label)? **Default: no**, only declared text (`enableSelecting`); a document's paragraphs, fields and
  code panes are declared. Changing it is one call in the author's builder per kind of text.
- **D3. The retired test** (`macroScrollPanelInWindowMovesWindowWhenDragged`, §6 U2 step 5). **Default: retired**,
  reported in the review. The alternative is a renamed picture test of a pane panning inside a window.
- **D4. Commits.** With the start prompt's grant: local commits at the three commit points of §6, never a push.
  Without it: nothing committed, messages proposed at the close.

---

## 10. Rejected — do not re-attempt

- **R1. The text keeps the press and selects on its pressed moves** (today's shape, and the prototype's). The
  press stops climbing, so the window is not raised; the selection ends where the pointer leaves the text; the
  pane cannot tell a scroll from a selection. In the prototype it also broke two finger tests
  (`macroTextRunRowsReflectSelection`, `macroTextWdgtCaretKeepsCorrectAlignment`) that the real design passes.
- **R2. Selecting armed by a declaration with an expiry** (the hover move that disarms). It is why no stroke
  selects today (§1.4).
- **R3. A check in the hand, or a handler on the frame, for "a press in a window's content".** The funnel is the
  one place that answers what a drag lifts; a script's lift asks it too (§4.2).
- **R4. Moving the pane's predicate to the hand** (`strokeActsOnWhatItPressed` there). It leaves
  `strokeMeansMouseDrag` asked by its own class only; the call-separation gate fails (§5.3).
- **R5. Stepping the selection inside `_dispatchEventsFollowingMouseMove`.** Complexity 32 against a record of 30,
  and it is not a dispatch (§5.3).
- **R6. Making `InputEventsQueue` hold an array instead of extending one.** Right in the abstract; it touches every
  push site in both repos for a fault one line fixes. Not this arc.
- **R7. A look that differs by pointer, or a heuristic that changes the look at run time** (handles for touch,
  a mode switch, a "select" tool). The owner's constraint (§0.2).
- **R8. A grip on every paragraph, always shown.** No 44 px room beside a paragraph (gutter 8, spacing 8, padding
  10), and it is chrome on every item for a gesture made rarely.
- **R9. Recapturing a reference to get a rewritten test green.** The six tests are value tests or retired; the
  only recapture is §7.3's.

---

## 11. References

- `Fizzygum/docs/architecture/input-and-gestures.md` — the hand's per-stroke model, the press lifecycle, the
  press-and-hold recognizer, the four consumers of `strokeMeansMouseDrag()`.
- `Fizzygum/docs/architecture/viewports-and-planes.md` — the pane's scroll step and its detach gate.
- `Fizzygum/docs/architecture/lint-and-static-checks.md` — the gates of §5.3, their classes (§3b: invariant,
  convention, budget) and how each is answered.
- `Fizzygum/docs/architecture/widget-authoring-guidelines.md` — input (the section on pointer handlers), where a
  shared behaviour lives (§16).
- `Fizzygum/docs/specs/drag-embed-interaction-spec.md` — the "Grab mirror" row (content in view mode gives up
  nothing).
- `Fizzygum/src/macros/CLAUDE.md` — writing a macro test, "Drive mode", `step_Macro`.
- `Fizzygum-tests/CLAUDE.md` — the runners, the finger axis, the drive axis, the plant rail, recapture rules.
- `Fizzygum-tests/DETERMINISM.md` — why a selection is stepped at drained events and never per cycle.
- `Fizzygum/docs/archive/hit-shapes-plan.md` — the arc before this one, and this plan's format.
- `Fizzygum/docs/BACKLOG.md` — the two lines under `archive/find-in-code-plan.md` that U3 answers.

---

## 12. The docs U5 updates

Each is rewritten where it describes the mechanism, in the present tense, not annotated:

- `docs/architecture/input-and-gestures.md`: the hand's per-stroke model gains the stroke's selection (the three
  fields, where each is set and cleared); "The four consumers of `strokeMeansMouseDrag()`" loses "A selectable
  text's press (`StringWdgt.pressBegan`)" and gains the selection's commit (still four: the lift, the pane's gate,
  a value control's drag, the selection); the touch-hover section's "**Text:** `StringWdgt.hoverMoved` ends a
  stale selecting gesture on it" goes; the press-and-hold section says what the queue's head is
  (`InputEventsQueue`); a short section "What a drag means" carries §4.9's table.
- `docs/architecture/viewports-and-planes.md`: the DETACH GATE paragraph, renamed and widened
  (`_strokeActsOnWhatItPressed`).
- `docs/architecture/visual-design-system.md`: "A press in the room or the margin moves the window; a finger's
  drag in an overflowing document's margin scrolls it". What holds after U2: a press on the window's OWN body (its
  border, its grip strip, the surround of a docked band: the press lands on the frame itself) moves the window; a
  press in the content (a document's margin, the room a page's holder keeps around it) is the content's, so an
  overflowing document pans by it for both pointers and elsewhere it does nothing. Before writing the sentence,
  read which widget a press in a page's room meets (`world.topWdgtSuchThat`, as U2's test does for the margin):
  the sentence states what is measured.
- `docs/architecture/toolbars.md`: "climbs instead … and takes the content as a whole" (the climb ends at the
  window with nothing to lift).
- `docs/specs/drag-embed-interaction-spec.md`: the "Grab mirror" row, the same clause.
- `docs/architecture/widget-authoring-guidelines.md`, input: a text is declared selectable by `enableSelecting`;
  a holder that moves by its chrome alone answers `takesNoDragThrough`.
- `src/macros/CLAUDE.md`: the sentence naming `StringWdgt._stepSelectionAt`.
- `Fizzygum-tests/scripts/serialization-roundtrip-headless.js`: the comment "formerly assigned own
  pressBegan/pressMoved closures; now sets isSelectable" (say what the call is: it declares the text selectable).
- `Fizzygum-tests/tests/SystemTest_macroFingerTapEditSummonsVirtualKeyboard/…js`, `provenance`: it tells history
  and may keep it; add nothing.
- `Fizzygum-all/CLAUDE.md` and `Fizzygum/CLAUDE.md`: nothing (no command, rule or rig changes), unless the smoke's
  one-line gloss lists its probes.

---

## BACKLOG detail

U5 adds a section to `docs/BACKLOG.md`, headed

`### \`plans/drag-meanings-plan.md\` — a window moves by its strip, and a drag on text selects`

with these five lines (each item's bold title is a heading below, which is where its full text lives):

```
- [ ] **A drag selects in one text only** — a drag across two paragraphs selects to the end of the first; anyone reading a document meets it; needs a selection model above the text.
- [ ] **A finger's selection has no handles** — made by hold, then slide, in one stroke, and changed only by making it again; handles would be drawn for both pointers.
- [ ] **A selecting drag does not keep scrolling at a pane's edge** — with no caret the selection stops at what the pane shows; the edge auto-scroll of a carried widget is the mechanism to reuse.
- [ ] **A paragraph of a document being edited lifts on a drag unless the caret is in it** — the drag should select and a grip should lift; waits on the owner's D1, then Run 2.
- [ ] **A double click selects no word in text that takes no typing** — in view mode a double click on a word does nothing, where a drag across it selects.
```

### A drag selects in one text only

A selection starts and ends in the text the press landed on (`ActivePointerWdgt.textToSelectIn`); a drag across two
paragraphs selects to the end of the first. A person reading a document meets it at once. A selection across texts
needs a model above the text (the document's), a highlight each text paints from it, and a copy that joins them:
its own arc.

### A finger's selection has no handles

A finger selects by hold, then slide, in one stroke, and changes a selection only by making it again; it cannot
adjust an end. Handles are chrome on a selection, and the look must not differ by pointer (§0.2), so they would be
drawn for both, 44 px each.

### A selecting drag does not keep scrolling at a pane's edge

While a selecting drag is held at a pane's edge, the pane follows the caret where there is one
(`CaretWdgt.gotoSlot`); with no caret (text in view mode) the selection stops at what the pane shows, and the
person lets go, scrolls, and cannot go on. The edge auto-scroll a carried widget gets is the mechanism to reuse.

### A paragraph of a document being edited lifts on a drag unless the caret is in it

The owner's R3 (§0.3): in a document, which places its paragraphs, a drag on a paragraph should select, and a grip
should lift it. Run 1 builds "the caret decides" for every text; this is what is left. It waits on D1 (§9), which
U4's study prepares, then Run 2 (§6).

### A double click selects no word in text that takes no typing

`StringWdgt.doubleActivated` selects the word under the pointer only where the text takes typing, and escalates
elsewhere. In a document read in view mode a drag across a word selects it and a double click on it does nothing.
The word selection needs no caret (`TextSlots.wordAround` from the clicked slot); what it needs is the standing
selection's bookkeeping the hand keeps for a drag (`textWithStandingSelection`).

## BACKLOG ledger

- Noted, not queued: a copy prefers the text being edited over a selection standing in another text
  (`WorldWdgt.textHoldingSelection`). Reached only where an edit starts without a press while a selection stands
  elsewhere; every press ends one of the two first.
- Noted, not queued: text that is editable but not declared selectable (a slide's title, a dashboard's label) does
  not select in view mode. The owner's D2 (§9); one `enableSelecting()` per kind of text changes it.
- [x] **A paragraph of a document being edited lifts on a drag unless the caret is in it** (filed by U5) — closed by
  Run 2: a drag on it selects, and its grip lifts it (`SystemTest_macroDocumentItemMovesByItsGrip`).
- Filed by Run 2 (R4): **A paragraph's Resize/move… puts its handles on the document's page, and its move handle
  moves nothing** (U4's candidate C, measured).
- [x] **A finger selects a word, not a range, and summons the keyboard to do it** (from `docs/BACKLOG.md`, under
  `archive/find-in-code-plan.md`) — closed by U3: a finger's hold, then slide, along a paragraph in view mode selects
  the range it slid over and opens no edit, so no keyboard (measured 2026-12-15, `step9-probe.js`).
- [x] **Read-only code takes no selection, so nothing in it can be found (or copied)** (from `docs/BACKLOG.md`, under
  `archive/find-in-code-plan.md`) — closed by U3: in an inspector on a `constructor` (code no Save edits, declared
  selectable by its code area) a mouse drag and a finger's hold, then slide, select, a copy takes the selection, and
  with one name selected the text's menu offers "Find in code" (measured 2026-12-15, `step9-probe.js`).

---

## Appendix A — start prompts

### A.1 One session at a time

```
Execute the plan /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/drag-meanings-plan.md.
Read its §0 whole first, then follow §0.6 and §0.7: fg status, the ledger
(Fizzygum-tests/.scratch/drag-meanings/LEDGER.md), then the next unit of §6 not yet closed.
Units: U0 to U5, in order; stop after U5 (Run 2 is not yours to start).
Open questions: take the defaults of §9 and write each in the ledger's digest.
Grants: none beyond the plan's own (the one inspector recapture of §7.3; the ratchet moves of §4.8 with
dated reasons). Commit nothing: propose the messages at the close.
Stop and report on any stop rule of §0.6 item 7.
```

### A.2 A loop

```
/loop Execute the plan /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/drag-meanings-plan.md.
Read its §0 whole first; every start and every wake-up follow §0.7 (fg status, then the ledger
Fizzygum-tests/.scratch/drag-meanings/LEDGER.md: its digest and its last entry; continue the unit in
flight, never restart it; never start a long operation beside one still running).
Units: U0, U1, U2, U3, U4, U5 of §6, in order. The loop ends when U5 is closed or a stop rule of §0.6
item 7 fires. Run 2 is not part of this loop.
Attended: no. Open questions: take the defaults of §9; write each question in the ledger's digest and go
on with what does not depend on the answer.
Grants for this loop:
1. Commit locally, in each repo that changed, at the three commit points of §6 (after U1, after U3, after
   U5), each only on a green gate, with git commit -F <file>. Never push.
2. One fg recapture-inspector, at U3 step 7, under §7.3's rule. No other recapture.
3. The ratchet moves of §4.8, each with its dated reason beside the number.
Nothing else is granted: no push, no other picture recaptured, no test rewritten that §6 does not name,
no change to what a gate judges, no start of Run 2, no move of the plan to the archive.
Before ending any turn while work remains, schedule a wake-up 20 to 30 minutes on; never poll in the
foreground. At the close: the review page of §7.5 opened, the digest, and the commits listed for my push.
```

Strike grant 1 from the loop's prompt to have it commit nothing and propose the messages at the close.

---

## Appendix B — the two new tests, in full

Each test is a directory `Fizzygum-tests/tests/SystemTest_<name>/` holding two files: `SystemTest_<name>.js` (the
metadata) and `SystemTest_<name>_automationCommands.js` (the macro, CoffeeScript inside a JavaScript template
literal). Both files of both tests follow, byte for byte as they passed (§5.4). The manifests are generated; no
other file names a test.

### B.1 `SystemTest_macroWindowMovesByItsStripAlone`

`SystemTest_macroWindowMovesByItsStripAlone.js`:

```js
// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroWindowMovesByItsStripAlone;

SystemTest_macroWindowMovesByItsStripAlone = {
    "timeRecorded": "2026-12-15T00:00:00.000Z",
    "description": "Assertion-only macro test: a drag that starts in a window's content does not move the window (where the content scrolls it pans, where it does not nothing happens), and a drag on the window's title bar moves it.",
    "intent": "Verify THAT A WINDOW MOVES BY ITS STRIP AND NOT BY ITS CONTENT. The climb from a press to what a drag would lift (Widget.findFirstLooseWidget) asks each widget it reaches whether it takes a drag through the child the climb came through (takesNoDragThrough, a parent-side query like wantsDetachOfChild); a window with a strip answers that its content gives it none (FrameWdgt.takesNoDragThrough), so a press in the content that meets nothing loose books nothing to lift. The drag is then the content's own: a pane with something to scroll takes the stroke (a mouse's drag pans it, as it does a pane outside a window), and where nothing scrolls nothing happens. The window's bar reaches the window by another child and moves it, as before.",
    "scenario": "A Docs Maker (420x400 at 200,100) whose document holds twelve more lines, so it overflows, turned to view mode by its pencil. (1) the funnel's queries, no gesture; (2) the toolkit's press-drag-release (a mouse's drag, or a finger's hold then slide) of 30,20 from a point 4 px inside the document's left edge, where the unscrolled document cannot scroll further that way; (3) the same from that point up by the scroll range plus 40; (4) the same of 30,20 from the middle of the title bar; (5) the pencil again (edit mode), the query again.",
    "assertions": "No screenshots -- value assertions. The fixture: view mode, the document overflowing and unscrolled, the press point targeting the document itself, the long drag ending inside it. (1) the window takes no drag through its content and takes one through its bar; a press in the content would lift nothing and a press on the window itself would lift the window. (2) the window is where it was, the scroll is 0, nothing is carried. (3) the document is scrolled to its end and the window is where it was. (4) the window moved by 30,20. (5) in edit mode a press in the document's margin would lift nothing. No step opened the error console.",
    "provenance": "Written 2026-12-15 for the drag-meanings plan (docs/plans/drag-meanings-plan.md), U2: the owner's ruling that a window is moved by its strip and a drag on its content belongs to the content. Before it the climb reached the window from any content that was not loose, and six tests asserted the window's move as the content's fallback.",
    "tags": [
        "macro",
        "assertion-only",
        "drag",
        "window",
        "grab",
        "press",
        "touch",
        "finger",
        "drag-to-scroll",
        "view-mode",
        "FrameWdgt",
        "Widget",
        "DocumentViewportWdgt",
        "ActivePointerWdgt"
    ]
};
```

`SystemTest_macroWindowMovesByItsStripAlone_automationCommands.js`:

```js
// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroWindowMovesByItsStripAlone.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroWindowMovesByItsStripAlone_automationCommands;

SystemTest_macroWindowMovesByItsStripAlone_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # A WINDOW MOVES BY ITS STRIP ALONE. A drag that starts in a window's content and finds nothing loose on its way
  # up finds nothing to lift at the window either: the climb to what a press may lift (Widget.findFirstLooseWidget)
  # asks each widget it reaches whether it takes a drag through the child the climb came through, and a window with a
  # strip answers no for its content (FrameWdgt.takesNoDragThrough). So the drag is the content's own: a pane with
  # something to scroll pans by it (a mouse's drag, a finger's hold then slide: the toolkit's press-drag-release verb
  # plays that pair), and where nothing scrolls it does nothing. The strip still moves the window. Values only.
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  hitAt = (p) -> world.topWdgtSuchThat (w) -> w.isPointerTargetAt (w.screenPointToMyPlane p)
  drag = new Point 30, 20

  # FIXTURE: a Docs Maker D whose document overflows (twelve more lines), in view mode
  docs = world.openFrameWith (new DocumentWdgt), (new Point 420, 400), (new Point 200, 100)
  docs.contents.addNormalParagraph (("line " + n) for n in [1..12]).join "\\n"
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @clickOnControl_InputEvents docs.editButton
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  vp = docs.contents
  range = vp.contents.height() - vp.height()
  margin = new Point vp.left() + 4, vp.bottom() - 20
  @assertValuesEqual "the fixture: D in view mode, its document overflowing and unscrolled; a pointer 4 px inside the document's left edge targets the document itself; a drag up 40 past the range ends inside it",
    "false,true,0,true,true", [docs.isInEditMode(), range > 0, vp.getScrollY(), (hitAt margin) is vp, margin.y - (range + 40) > vp.top()].join()

  # 1) the funnel's answers: nothing lifts from the content, the window lifts from its bar and from itself
  @assertValuesEqual "a window takes no drag through its content, and takes one through its bar",
    "true,false", [docs.takesNoDragThrough(docs.contents), docs.takesNoDragThrough(docs.bar)].join()
  @assertValuesEqual "a press in the content would lift nothing; a press on the window itself would lift the window",
    "true,true", [(not vp.findRootForGrab()?), docs.findRootForGrab() is docs].join()

  # 2) a drag in the margin, down and right, where the document cannot scroll further: nothing moves
  docsAt = (@screenTopLeftOf docs).toString()
  step_Macro "a drag of 30, 20 from the document's margin",
    why: "the subject is what a drag that starts in a window's content means: no move of the window, which only the press's climb to what it may lift decides"
    events: ->
      @pressMustLandOn vp
      @syntheticEventsMouseMovePressDragRelease_InputEvents margin, (margin.add drag)
  @assertValuesEqual "a drag in the content, where nothing scrolls that way, moves nothing [the window where it was, the scroll, anything carried]",
    "true,0,false", [(@screenTopLeftOf docs).toString() is docsAt, vp.getScrollY(), world.hand.isThisPointerFloatDraggingSomething()].join()

  # 3) a drag up in the margin, 40 past the range: the pane's own pan, to its end; the window stays
  step_Macro "a drag up from the document's margin, 40 past its range",
    why: "the subject is what a drag that starts in a window's content means: the content's own use of it, here the pane's pan, and no move of the window, which only a stroke that travels makes"
    events: ->
      @pressMustLandOn vp
      @syntheticEventsMouseMovePressDragRelease_InputEvents margin, (margin.add new Point 0, -(range + 40))
  @assertValuesEqual "a drag up in the content pans the document to its end, and the window stays where it was",
    [range, true].join(), [vp.getScrollY(), (@screenTopLeftOf docs).toString() is docsAt].join()

  # 4) the strip moves the window, by the drag
  barPoint = @screenPointAtFractionOf docs.bar, [0.5, 0.5]
  before = @screenTopLeftOf docs
  step_Macro "a drag of 30, 20 on D's title bar",
    why: "the subject is the strip against the content above: a drag on it moves the window, which only a stroke that travels makes"
    events: ->
      @syntheticEventsMouseMovePressDragRelease_InputEvents barPoint, (barPoint.add drag)
  moved = (@screenTopLeftOf docs).subtract before
  @assertValuesEqual "a drag on the title bar moves the window by the drag", "30,20", [moved.x, moved.y].join()

  # 5) edit mode changes nothing of this: the content still lifts nothing that is not loose
  @clickOnControl_InputEvents docs.editButton
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "in edit mode too a press in the document's margin would lift nothing", "true,true", [docs.isInEditMode(), (not docs.contents.findRootForGrab()?)].join()
  @assertValuesEqual "no step opened the error console", false, world.errorConsole?.parent?
  docs.fullDestroy()
  yield "waitNoInputsOngoing"`
};
```

### B.2 `SystemTest_macroDragOnTextSelects`

`SystemTest_macroDragOnTextSelects.js`:

```js
// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroDragOnTextSelects;

SystemTest_macroDragOnTextSelects = {
    "timeRecorded": "2026-12-15T00:00:00.000Z",
    "description": "Assertion-only macro test: a drag that starts on text selects in it (a mouse's drag, a finger's hold then slide) in view mode with no caret and in edit mode with the caret in it, and on a text that takes typing it opens the edit; the selection made with no caret stands until a press elsewhere, a copy takes it, and a click on it opens the edit; a pointer passing after the release extends nothing; a finger's plain swipe over the same text scrolls.",
    "intent": "Verify WHAT A DRAG THAT STARTS ON TEXT MEANS. A stroke has one meaning: a lift, a scroll, or a selection. The hand books, at the press, the text a drag would select in (ActivePointerWdgt.textToSelectIn, beside wdgtToGrab) when the text says it selects when dragged (StringWdgt.selectsWhenDragged: its author declared it selectable and nothing would lift from a press on it, or it holds the caret), and once the stroke means a mouse drag and leaves the grab radius the stroke is a selection from the slot pressed to the slot nearest the pointer. The pane that took the press holds steady (ViewportWdgt._strokeActsOnWhatItPressed), the stroke owes no click, and a text holding the caret gives up no drag (StringWdgt.rejectDrags). The selection is the stroke's: a pointer that moves after the release extends nothing. A selection made with no caret is remembered by the hand (textWithStandingSelection), read by a copy (WorldWdgt.textHoldingSelection), kept by a press on editor chrome (the window's bar) and ended by a press elsewhere; a click on the text holding it opens the edit as on any text (StringWdgt.activated). On a text that takes typing the drag opens the edit (StringWdgt.beginDragSelection), so a key typed next replaces the selection. A finger's plain drag over a pane that scrolls stays the pane's scroll.",
    "scenario": "A Docs Maker (420x300 at 200,100) with eight added paragraphs, so its document overflows; P is the second. Beside it an editable text area in a window of its own (360x200 at 700,100). VIEW MODE (the pencil): (1) the toolkit's press-drag-release from slot 3 to slot 16 of P (a mouse's drag on the mouse axis, a finger's hold then slide on the finger axis), then the pointer moved away with no button down; (2) the clipboard funnel called as the browser's copy listener calls it, then the toolkit's cut; (3) a click in the document's margin; (4) on the finger axis only, a plain swipe of 60 up from slot 3 of P. EDIT MODE: the same press-drag-release once more in view mode, then the pencil, so the mode is entered with a selection standing in P; (5) a click on slot 5 of P, then the same press-drag-release from slot 3 to slot 16; (6) the key X typed. THE TEXT AREA, no caret anywhere: (7) the press-drag-release from slot 2 to slot 9 of its text, then the key Y typed.",
    "assertions": "No screenshots -- value assertions. The fixture: P an item of the page, declared selectable, the document overflowing and unscrolled, slots 3 and 16 on one line and each targeting P. View mode: P sits in view-mode content, a press on it would lift nothing, it selects when dragged. (1) the selection is the text from slot 3 to slot 16, no caret, the window where it was, the scroll 0, nothing carried, the hand remembers P. (2) the copy claims the browser event and writes the selected text; after the cut the text and its selection are as they were. (3) the selection is empty, the hand remembers no text, a copy claims nothing. (4, finger) the document scrolled, no selection, no caret. Edit mode: the selection still stands in P with no caret; with no caret a press on P would lift P and P does not select when dragged. (5) after the click the caret is in P at slot 5 and the selection is empty, P selects when dragged and would give up no drag; after the drag the selection is the text from slot 3 to slot 16, the caret in P at slot 16, P still an item of the page, nothing carried, no standing selection. (6) the text is the first three characters, X, then the rest from slot 16. The text area: its text takes typing, is declared selectable, a press on it would lift nothing, no caret stands. (7) after the drag the selection is the text from slot 2 to slot 9, the caret in that text at slot 9, no standing selection, the window where it was; after the key the text is its first two characters, Y, then the rest from slot 9. No step opened the error console.",
    "provenance": "Written 2026-12-15 for the drag-meanings plan (docs/plans/drag-meanings-plan.md), U3: the rule that a drag on text selects, replacing the armed-with-expiry selecting (StringWdgt.pressBegan, hoverMoved, pressMoved), under which no real stroke selected. The press-drag-release verb is used because it plays, per pointer, the stroke that means a mouse drag: a mouse's press-drag, or a finger's hold then slide. The paragraph's wording is authored so slots 3 to 16 lie on its first line. The pointer is parked after each drag because a stroke's facts stand until the next press: a selection that went on following a pointer with no button down was found by this test under script drive. The second view-mode drag is there for the same reason: a click by script reaches the text with the selection still standing, where a click's handler once assumed a selecting text already held the caret.",
    "tags": [
        "macro",
        "assertion-only",
        "text-selection",
        "drag",
        "press",
        "touch",
        "finger",
        "gesture-grammar",
        "caret",
        "clipboard",
        "view-mode",
        "StringWdgt",
        "DocumentViewportWdgt",
        "ActivePointerWdgt"
    ]
};
```

`SystemTest_macroDragOnTextSelects_automationCommands.js`:

```js
// A HIGH-LEVEL "macro" test: the test IS its macro, which the harness compiles and starts once the world is reset.
// What THIS test does is the mandatory `intent`, `scenario`, `assertions` and `provenance` string fields on its
// metadata file (SystemTest_macroDragOnTextSelects.js); HOW macro tests work in general is documented on
// AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroDragOnTextSelects_automationCommands;

SystemTest_macroDragOnTextSelects_automationCommands = {
    "mainMacroSource":
`theTest_InputEvents_Macro = ->
  # A DRAG ON TEXT SELECTS. A stroke that starts on a text and means a mouse drag (a mouse's at once, a finger's
  # after its hold where a plain finger drag scrolls: the toolkit's press-drag-release verb plays exactly that pair)
  # selects in the text, from the slot the press went down on to the slot nearest the pointer, where the text
  # selects when dragged (StringWdgt.selectsWhenDragged): its author declared it selectable and nothing would lift
  # from a press on it (content in view mode), or it holds the caret (an edit under way). The hand owns the stroke's
  # selection (ActivePointerWdgt: textToSelectIn), so the press still climbs and raises, the pane that took the press
  # holds steady, and the stroke owes no click. A selection made with no caret stands until a press elsewhere, and a
  # copy takes it (WorldWdgt.textHoldingSelection). A finger's plain swipe over the same text is the pane's scroll.
  # Values only.
  parkingSpot = new Point 1900, 860
  park = => @syntheticEventsMouseMove_InputEvents parkingSpot, "no button"
  hitAt = (p) -> world.topWdgtSuchThat (w) -> w.isPointerTargetAt (w.screenPointToMyPlane p)
  # the clipboard funnel as the browser's cut or copy listener calls it, on a stand-in for the browser's event:
  # whether it claimed the event, and what it wrote to the clipboard
  throughTheFunnel = (eventClass) =>
    claimed = false
    written = []
    browserEvent =
      clipboardData:
        setData: (type, data) -> written.push data
      preventDefault: -> claimed = true
    eventClass.fromBrowserEvent browserEvent, true, @stepTimeNow()
    [claimed, (JSON.stringify written)].join "|"
  wording = "Second paragraph: words to select among, and enough of them to wrap onto a second line."
  picked = wording.slice 3, 16

  # FIXTURE: a Docs Maker D holding three paragraphs after its own, so its document overflows; the second is P.
  docs = world.openFrameWith (new DocumentWdgt), (new Point 420, 300), (new Point 200, 100)
  docs.contents.addNormalParagraph "First paragraph: words to select among, and enough of them to wrap onto a second line."
  docs.contents.addNormalParagraph wording
  for n in [3..8]
    docs.contents.addNormalParagraph "Paragraph " + n + ": more words, so that the document is taller than its window and scrolls."
  # ...and beside it a text area, editable, in a window of its own
  areaWording = "An area's words to select among."
  area = new TextAreaWdgt areaWording, true, 10
  areaWindow = world.openFrameWith area, (new Point 360, 200), (new Point 700, 100)
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  areaWindowAt = (@screenTopLeftOf areaWindow).toString()
  vp = docs.contents
  page = vp.contents
  paragraph = (c for c in page.children when c instanceof StringWdgt and c.text is wording)[0]
  # where a press picks slot 3 and slot 16 of P, read where P stands at the time (a mode flip and a caret move it)
  ends = => [(@textSlotScreenPoint paragraph, 3), (@textSlotScreenPoint paragraph, 16)]
  @assertValuesEqual "the fixture: P is an item of D's page, declared selectable; D in edit mode, its document overflowing and unscrolled",
    "true,true,true,true,0", [paragraph.parent is page, paragraph.isSelectable, docs.isInEditMode(), vp.claimsPlainDragsForScrolling(), vp.getScrollY()].join()

  # ---- VIEW MODE ----
  @clickOnControl_InputEvents docs.editButton
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the pencil turns D to view mode: P sits in view-mode content, a press on it would lift nothing, and it selects when dragged",
    "false,true,true,true", [docs.isInEditMode(), paragraph.sitsInViewModeContent(), (not paragraph.findRootForGrab()?), paragraph.selectsWhenDragged()].join()
  docsAt = (@screenTopLeftOf docs).toString()
  [from, to] = ends()
  @assertValuesEqual "the premise: slots 3 and 16 of P lie on one line, and a pointer at each targets P", "true,true,true", [from.y is to.y, (hitAt from) is paragraph, (hitAt to) is paragraph].join()

  # 1) a drag along P's first line selects, with no caret; nothing moves, nothing scrolls, nothing is lifted
  step_Macro "a drag from slot 3 to slot 16 of P, in view mode",
    why: "the subject is what a drag that starts on text means: a selection in it, which only a stroke that travels makes"
    events: ->
      @pressMustLandOn paragraph
      @syntheticEventsMouseMovePressDragRelease_InputEvents from, to
  # the pointer then leaves, no button down: the selection is the stroke's, and a pointer passing later extends nothing
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "in view mode a drag along P selects from the slot pressed to the slot reached, with no caret [the selection, a caret, the window where it was, the scroll, anything carried, the text the hand remembers holding it]",
    [picked, false, true, 0, false, true].join(), [paragraph.selection(), world.caret?, (@screenTopLeftOf docs).toString() is docsAt, vp.getScrollY(), world.hand.isThisPointerFloatDraggingSomething(), world.hand.textWithStandingSelection is paragraph].join()

  # 2) a copy takes it, and a cut copies and leaves the text as it is (no caret deletes through)
  @assertValuesEqual "a copy takes the selection a drag left with no caret", 'true|["' + picked + '"]', throughTheFunnel CopyInputEvent
  @cutSelection_InputEvents()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "a cut there leaves the text and its selection as they are", [wording, picked].join("|"), [paragraph.text, paragraph.selection()].join("|")

  # 3) a click elsewhere ends it
  @moveToAndClick_InputEvents (new Point vp.left() + 4, vp.bottom() - 20)
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "a click elsewhere ends the selection, and the hand forgets it", ",true,false|[]", [paragraph.selection(), (not world.hand.textWithStandingSelection?), throughTheFunnel CopyInputEvent].join()

  # 4) a FINGER's plain swipe over P is the document's scroll, and selects nothing
  if @fingerMode()
    step_Macro "a finger's plain swipe up over P",
      why: "the subject is the plain finger drag against the held one above: over a pane that scrolls it is the pane's scroll and never a selection, which only a finger's stroke makes"
      events: ->
        @pressMustLandOn paragraph
        @syntheticEventsTouchDrag_InputEvents from, (from.add new Point 0, -60)
    @assertValuesEqual "a finger's plain swipe over P scrolls the document and selects nothing", "true,,false", [vp.getScrollY() > 0, paragraph.selection(), world.caret?].join()
    vp.scrollTo new Point 0, 0
    yield "waitNoInputsOngoing"

  # ---- EDIT MODE, entered with a selection standing in P ----
  [from, to] = ends()
  step_Macro "a second drag from slot 3 to slot 16 of P, in view mode",
    why: "it leaves a selection standing with no caret, which only a stroke that travels makes, for the flip to edit mode to find"
    events: ->
      @pressMustLandOn paragraph
      @syntheticEventsMouseMovePressDragRelease_InputEvents from, to
  park()
  yield "waitNoInputsOngoing"
  @clickOnControl_InputEvents docs.editButton
  yield "waitNoInputsOngoing"
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "the pencil turns D back to edit mode, the selection still standing in P with no caret (the window's bar is chrome: a press on it ends no selection); with no caret in it a drag on P lifts P, and selects nothing",
    [true, picked, false, true, false].join(), [docs.isInEditMode(), paragraph.selection(), world.caret?, paragraph.findRootForGrab() is paragraph, paragraph.selectsWhenDragged()].join()

  # 5) a click puts the caret in P, ending the selection that stood there; from then on a drag on P selects and lifts nothing
  @clickOnTextSlot_InputEvents paragraph, 5
  yield "waitNoInputsOngoing"
  [from, to] = ends()
  @assertValuesEqual "the premise, in edit mode: slots 3 and 16 of P lie on one line, and a pointer at each targets P", "true,true,true", [from.y is to.y, (hitAt from) is paragraph, (hitAt to) is paragraph].join()
  @assertValuesEqual "a click on P, a selection standing in it with no caret, opens its edit there and ends the selection; P then selects when dragged and gives up no drag", "true,5,,true,true", [world.caret?.target is paragraph, world.caret?.slot, paragraph.selection(), paragraph.selectsWhenDragged(), (not paragraph.findRootForGrab()?)].join()
  step_Macro "a drag from slot 3 to slot 16 of P, the caret in it",
    why: "the subject is what a drag on the text being edited means: a selection in it and no lift, which only a stroke that travels makes"
    events: ->
      @pressMustLandOn paragraph
      @syntheticEventsMouseMovePressDragRelease_InputEvents from, to
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "with the caret in P a drag along it selects, the caret following the moving end; P stays an item of the page [the selection, the caret's text and slot, P's holder, anything carried, a standing selection]",
    [picked, true, 16, true, false, false].join(), [paragraph.selection(), world.caret?.target is paragraph, world.caret?.slot, paragraph.parent is page, world.hand.isThisPointerFloatDraggingSomething(), world.hand.textWithStandingSelection?].join()

  # 6) what is typed next replaces the selection
  @syntheticEventsStringKeys_InputEvents "X"
  yield "waitNoInputsOngoing"
  @assertValuesEqual "a key typed next replaces the selection", (wording.slice 0, 3) + "X" + (wording.slice 16), paragraph.text
  world.stopEditing()
  yield "waitNoInputsOngoing"

  # ---- A TEXT THAT TAKES TYPING WHERE NOTHING LIFTS: a text area in a window of its own ----
  # 7) with no caret in it, a drag on its text opens its edit and selects; what is typed next replaces the selection
  areaText = area.textWdgt
  [from, to] = [(@textSlotScreenPoint areaText, 2), (@textSlotScreenPoint areaText, 9)]
  @assertValuesEqual "the premise: the area's text takes typing, is declared selectable, and a press on it would lift nothing; no caret stands; slots 2 and 9 lie on one line, a pointer at each on the text",
    "true,true,true,false,true,true,true", [areaText.isTextEntryField(), areaText.isSelectable, (not areaText.findRootForGrab()?), world.caret?, from.y is to.y, (hitAt from) is areaText, (hitAt to) is areaText].join()
  step_Macro "a drag from slot 2 to slot 9 of the area's text, no caret in it",
    why: "the subject is what a drag means on a text that takes typing: its edit opened and a selection in it, which only a stroke that travels makes"
    events: ->
      @pressMustLandOn areaText
      @syntheticEventsMouseMovePressDragRelease_InputEvents from, to
  park()
  yield "waitNoInputsOngoing"
  @assertValuesEqual "a drag on a text that takes typing opens its edit and selects, the caret at the moving end [the selection, the caret's text and slot, a standing selection, the window where it was]",
    [(areaWording.slice 2, 9), true, 9, false, true].join(), [areaText.selection(), world.caret?.target is areaText, world.caret?.slot, world.hand.textWithStandingSelection?, (@screenTopLeftOf areaWindow).toString() is areaWindowAt].join()
  @syntheticEventsStringKeys_InputEvents "Y"
  yield "waitNoInputsOngoing"
  @assertValuesEqual "a key typed next replaces that selection", (areaWording.slice 0, 2) + "Y" + (areaWording.slice 9), areaText.text
  @assertValuesEqual "no step opened the error console", false, world.errorConsole?.parent?
  world.stopEditing()
  areaWindow.fullDestroy()
  docs.fullDestroy()
  yield "waitNoInputsOngoing"`
};
```

---

## Appendix C — U1's probe, its seat and its plant

The page function ran standalone on `index.html` and `index-sw.html` (§5.1). Its seat in the smoke rig, its
verdict and its plant are written here and were NOT run (§5.5): read the rig around each seat before pasting.

### C.1 The page function (`Fizzygum-tests/scripts/smoke-boot-headless.js`, beside `inPageRotateProbe`)

```js
// Runs IN the page (every leg): a finger goes down on a widget of the open desktop and stays PERFECTLY still,
// emitting no further event. The hold must fire all the same (the press-and-hold recognizer's per-cycle re-entry,
// timed by the cycle clock but never past an event queued next: ActivePointerWdgt._holdDecisionTime), opening the
// pressed widget's menu. The probe waits for that EVENT, bounded; it never reads a state after a fixed time. See
// "WHY THE STILL-FINGER PROBE EXISTS" in the header.
function inPageHoldProbe() {
  const frame = () => new Promise((resolve) => requestAnimationFrame(resolve));
  return (async () => {
    const out = {};
    let box = null;
    const menusNow = () => world.children.filter((c) => c.isMenu && c.isMenu());
    try {
      box = new RectangleWdgt(new Point(120, 90), new Color(150, 170, 220));
      world.add(box);
      box.moveTo(new Point(520, 420));
      for (let i = 0; i < 3; i++) await frame();
      const at = box.screenBounds().center();
      const touch = (EventClass, buttons) => world.inputEventsQueue.push(
        EventClass.syntheticTouch(0, buttons, false, false, false, false, Date.now(), Math.round(at.x), Math.round(at.y)));
      const menusBefore = menusNow().length;
      touch(PointerdownInputEvent, 1);
      for (let i = 0; i < 3; i++) await frame();
      out.pressLanded = world.hand.mouseDownWdgt === box && world.hand.pointerType === 'touch';
      out.queueEmptyWhileHeld = world.inputEventsQueue.length === 0;
      // the event waited for: the hold firing. Bounded well past the hold's own time (pressAndHoldMs).
      const bound = performance.now() + 10 * WorldWdgt.preferencesAndSettings.pressAndHoldMs;
      while (!world.hand._pressHoldFired && performance.now() < bound) await frame();
      out.holdFired = world.hand._pressHoldFired === true;
      for (let i = 0; i < 3; i++) await frame();
      out.menuOpened = menusNow().length > menusBefore;
      out.headOfEmptyQueue = world.inputEventsQueue.length === 0 ? typeof world.inputEventsQueue[0] : 'not empty';
      touch(PointerupInputEvent, 0);
      for (let i = 0; i < 4; i++) await frame();
      out.gestureEnded = world.hand.mouseButton === undefined;
    } catch (e) {
      out.threw = String(e && e.stack || e);
    } finally {
      try { menusNow().forEach((m) => m.fullDestroy()); if (box) box.fullDestroy(); } catch (e) { out.cleanupThrew = String(e); }
    }
    return out;
  })();
}
```

Measured answers: as shipped `{pressLanded: true, queueEmptyWhileHeld: true, holdFired: false, menuOpened: false,
headOfEmptyQueue: "object"}` after about 5.2 s (the bound); with §4.1, `holdFired: true, menuOpened: true,
headOfEmptyQueue: "undefined"` in about 0.7 s.

### C.2 Its seat

In the function that boots one page, the rotation probe runs LAST ("the rotation probe mutates the world"). The
hold probe cleans up after itself and runs right BEFORE it, under the same guard and through the same wrappers:

```js
    if (!stuck && snap && snap.ready) {
      hold = await probe(() => answeredWithin(page.evaluate(inPageHoldProbe), FOLLOW_ON_MS, 'the still-finger hold probe'));
    }
```

`hold` joins the `let snap = null, …, rotate = null, …` declaration and the object the function returns
(`{ label, url, snap, …, rotate, hold, … }`).

### C.3 Its verdict (in `report`, beside the rotation block; the rule's id is read from this literal)

```js
  if (s.ready) {
    const h = r.hold;
    if (!h && r.stuck) { /* skipped behind the hang, said above */ }
    else if (!h) { console.log(rules.fired('HOLD_FIRES', '  [FAIL] the still-finger hold probe never ran')); pass = false; }
    else if (h.threw) { console.log(rules.fired('HOLD_FIRES', '  [FAIL] the still-finger hold probe threw: ' + h.threw)); pass = false; }
    else {
      const problems = [];
      if (!h.pressLanded) problems.push('the press did not land on the probe\'s box as a touch (the hold was never exercised)');
      if (h.pressLanded && !h.holdFired) {
        problems.push('the hold never fired within ten times pressAndHoldMs' +
          (h.queueEmptyWhileHeld ? ' (the queue reports empty and its head reads ' + h.headOfEmptyQueue + ')' : ''));
      }
      if (h.holdFired && !h.menuOpened) problems.push('the hold fired and opened no menu');
      if (!h.gestureEnded) problems.push('the release left the hand pressed');
      if (h.cleanupThrew) problems.push('the cleanup threw: ' + h.cleanupThrew);
      if (problems.length) { console.log(rules.fired('HOLD_FIRES', '  [FAIL] the still-finger hold probe: ' + problems.join('; '))); pass = false; }
      else console.log('  [PASS] a still finger\'s hold fires (the drained queue\'s head reads ' + h.headOfEmptyQueue + ')');
    }
  }
```

### C.4 The header paragraph

Beside "WHY THE ROTATION PROBE EXISTS", in the same voice: what the probe is for (off the harness the hold of a
finger that never moves is decided between events, by the cycle clock held back to the event queued next; a queue
that keeps a played event at its head holds that clock at the press for ever, and no SystemTest can see it,
because a playing test times the hold from its own events); what it does; that it waits for the hold and reads
nothing after a fixed time.

### C.5 Its plant (`Fizzygum-tests/scripts/smoke-boot-selftest-headless.js`)

`BROKEN_PAGE` is the plant of the first run. Add one more piece to it, between the rotation piece and the harness
piece:

```js
  whenPresent('smoke-boot', ['InputEventsQueue.prototype.clear'], function () {
    // emptied by assigning its length, which removes nothing from an Array subclass of this compiler's making
    InputEventsQueue.prototype.clear = function () { this.length = 0; };
  }) +
```

and to that run's `expect`:

```js
        HOLD_FIRES: /^ {2}\[FAIL\] the still-finger hold probe: [^\n]*the hold never fired/m,
```

Bring the run's `label`, the comment above `BROKEN_PAGE` and the header's list of what each run proves in step
("… a rotation that rotates nothing, a still finger's hold that never fires, an empty test manifest → NO_ERRORS,
ROTATION, HOLD_FIRES, HARNESS_INSTALLED").

### C.6 A standalone probe's shape (for U1's hand check and for U4's study)

A probe is a node script under `Fizzygum-tests/.scratch/drag-meanings/` (Node resolves `require` from the script's
own directory, so it must live inside `Fizzygum-tests/`):

```js
const path = require('path');
const { requirePuppeteerOrExit } = require('../../scripts/lib/headless-boot.js');
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require('../../scripts/lib/headless-driver.js');
const puppeteer = requirePuppeteerOrExit();

(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  for (const pageName of ['index.html', 'index-sw.html']) {
    const page = await browser.newPage();
    await page.setViewport({ width: 1400, height: 900, deviceScaleFactor: 1 });
    const errs = []; page.on('console', (m) => { if (m.type() === 'error') errs.push(m.text()); });
    await page.goto('file://' + path.resolve(__dirname, '../../../Fizzygum-builds/latest/' + pageName), { waitUntil: 'load', timeout: 120000 });
    const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { arg: { booted: true } });
    if (!boot.started) { console.log(notStartedLine(boot)); await browser.close(); process.exit(2); }
    const answer = await page.evaluate(inPageHoldProbe);   // or the study's own page function
    console.log(pageName + '  ' + JSON.stringify(answer) + (errs.length ? '  ERRORS: ' + errs.slice(0, 3).join(' | ') : ''));
    await page.close();
  }
  await browser.close();
})();
```

Real input for a study comes from the browser itself: `page.mouse.move/down/up` for a mouse, and for a finger a
page opened with touch emulation and `page.touchscreen`. A screenshot is `page.screenshot({ path })`; have every
probe print the configuration it ran with.
