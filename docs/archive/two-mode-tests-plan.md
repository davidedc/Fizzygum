# Tests in two modes: by gesture and by script — PLAN

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**

**STATUS: AUTHORED 2026-12-10 (night) on Opus, after the owner said "go" on the design (2026-12-09 evening), on
running every gauntlet replay in both modes ("all"), on the commits, on writing this plan and on executing it, the
mass conversion of the suite included. Push and any mass recapture of reference pictures were NOT granted.**
**✅ COMPLETE 2026-12-11 — Phases 0–9 executed 2026-12-10/11, archived on the owner's word (2026-12-11 16:08).**
Every test plays in both modes against one set of pictures, the `DRIVE_UNCONVERTED` gate at zero; Phase 9's survey
gaps are each built with its `SystemTest_script*` test, or ruled by the owner to a later home (§9: gap 7's menus as
data, a product clipboard and a class's statics are BACKLOG lines; gap 3's stroke door is the paint-tools plan's U4).
Its open items stay in `docs/BACKLOG.md` under this file; its closed ones are in the ledger at its end.
Execution state lives in the arc's ledger, `Fizzygum-tests/.scratch/test-review/LEDGER.md` (gitignored, local);
this document is the design and the protocol, written so a session without the ledger can still run it.

**MANDATE: complete transformation.** At the end of this plan every SystemTest runs in two modes against ONE set of
reference pictures: by gesture (events, as a person does it, today's only mode) and by script (the same steps done
through the widgets' own public methods, no synthesized input: the screen driven by its own methods). In script mode
no input event is queued that is not accounted for: each one is the pointer resting where a person's hand would be,
or a gesture a step keeps and SAYS WHY, and those are as few as possible. Every step a script cannot do names a gap,
closed by a public method, not by a private reach. End-to-end tests call no private member. A gate holds all of this
at zero once the conversion is done, so it cannot drift back. And the product's scripting API at the level of INTENT
(a method changed by a call, not typed and saved) is proven by tests of its own, paired with none of these (§5.9).

Lines cited as `file:line` were current at Fizzygum `acb25023` and Fizzygum-tests `f341228a34`. They drift: the
method name or the quoted code is authoritative, grep it fresh before trusting a line number. Paths are relative to
`Fizzygum-all/` unless they say otherwise.

---

## 0. Orientation

### 0.1 The project, in five lines

Fizzygum is a CoffeeScript GUI framework drawn on one `<canvas>`. Three sibling git repos live under
`/Users/davidedellacasa/code/Fizzygum-all/`: `Fizzygum/` (source, the build, this plan), `Fizzygum-tests/` (the 585
SystemTests, the harness, the runners), `Fizzygum-builds/` (generated; never edit). No module system: every class
is a global, one class per file, compiled in the browser. Read `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md`,
`Fizzygum-tests/CLAUDE.md` and `Fizzygum/src/macros/CLAUDE.md` first: they hold the commands and rules this plan
relies on (the `fg` wrapper by absolute path, never commit without the owner's word — granted for this arc —, never
push, never `git stash`, one long `fg` operation at a time).

### 0.2 What a test is today

A SystemTest is a **macro**: a CoffeeScript generator (`mainMacroSource` in
`tests/SystemTest_<name>/SystemTest_<name>_automationCommands.js`) that asks the live world where things are and
synthesizes real input events through the toolkit (`Fizzygum/src/macros/MacroToolkit.coffee`, reached as `@`
inside a macro), then compares canvas screenshots byte-exact against committed references, and asserts values.
Measured over the 585 tests (2026-12-09): 5,804 calls to 155 distinct input verbs; the 20 most used are 70% of
the calls (`takeScreenshot` 1,164, `moveToAndClick` 493, `syntheticEventsMouseMove` 484, `moveToItemOfMenuAndClick`
204, keys 185 + 167, `clickOnDesktopAt` 164, `clickOnTextSlot` 141, `openMenuOf` 125, …). Stages (fixtures) are
built by code — `new X`, `world.add`, `moveTo`, `setExtent`, `setColor` are 73% of 1,608 stage calls — which the
macro rules already allow ("Legitimately NOT input: building a fixture", `src/macros/CLAUDE.md` rule 2). 39 tests
reach a private member of a product object (113 uses: `_fullChanged` 26, `_islandBuffer` 11,
`_keydownDefaultIsPrevented` 10, …); 141 write a public field directly (`isEditable` in 86, which the product's own
code writes the same way in 44 places: a public field, not a reach).

### 0.3 The investigation before this plan (2026-12-09)

The owner asked for a review of the suite: its pyramid, its duplication, tests mixing input events with direct
world meddling and private calls; the ideal being each test runnable "in an entirely event-driven way AND an
entirely public-methods-only way", end-to-end tests using no private method. The purpose of the script mode, in
the owner's words: "the product is scriptable and well organised in terms of architecture and also that
potentially one day one could have a headless version of Fizzygum that doesn't need manual interaction".

Measured (scratch data under `Fizzygum-tests/.scratch/test-review/`, gitignored):
- **Exact per-test coverage** (Chrome's call counts, read with the optimizing compilers off — with them on a
  method's counts vanish from later readings once it is optimized, measured): 87% of members run by some test; 244
  tests reach a block no other test reaches, 341 add none; 33 tests are contained in one other test. Now a tool:
  `fg coverage` measures, `fg whoruns <Class|Class.method|method>` answers (Fizzygum-tests `scripts/who-runs.js`).
- **A fault sample**: 200 one-token faults planted one at a time in methods the suite runs, each played against every
  test that runs it. 80% are noticed by some test (81% of the evenly spread ones); a picture alone shows 60% of what
  is noticed, an asserted value alone 16%, both 12%, an error 10%. **39 faults are noticed by exactly one test, and
  in 15 of them that test adds no coverage of its own** — so coverage is not a safe reason to delete a test, and this
  plan deletes none.
- **The class tags in a test's metadata find a median 7% of the tests that run their class** — ask `fg whoruns`,
  not the tags. (The owner asked to check how tags are used before collapsing them: they are untouched here.)

### 0.4 The owner's rulings this plan rests on

1. "go" on the design of §3 (one test source of steps, each step with an events body and a script body, the stage a
   step like any other, the same assertions and the same reference pictures in both modes).
2. "ideally we really want script mode to be able to do everything possible via events, elegantly, but there might be
   true exceptions … they should be the least number possible."
3. Which gauntlet runs get which mode: "all" (finger has no script twin: a finger is a gesture).
4. Commits granted for this arc; push not; a mass recapture not.
5. (2026-12-10 08:10, asked whether the script bodies are events under another name — largely yes, below) "I think
   you should finish what you started, I think what you are doing still makes sense, we'll just need to make sure we
   have some proper high-level scripting tests TOO, possibly not paired to existing tests directly, which don't
   reference the existing screenshots for the reasons you mentioned, and cover the existence and functionality of a
   proper scripted API." So script mode is what the conversion built, the UI driven by its widgets' own methods, and
   the intent-level scripting API is a phase of its own (§5.9).

### 0.5 Critical reframes (read these twice)

- **R-A. A mode is how an intent is carried out — the finger axis one level up.** The finger axis already replays
  every test as a finger with no edit to any test: a verb's NAME states the person's intent, and under a finger its
  BODY makes the touch gesture carrying the same intent (`src/macros/CLAUDE.md`, "Pointer kind"). Script mode is the
  same move: under `?drive=script` an intent verb's body does the intent by public method. So **most of the
  conversion lives in the toolkit, once per verb, not in 585 tests.** Measured: three window verbs given a script
  body once (§5.4) → 78 of the 79 tests that call them pass in script mode, unedited, against the same pictures.
- **R-B. Only a raw gesture needs the test to say what it means.** `moveToAndClick` a point, a press-drag-release,
  typed keys: the toolkit cannot know the intent, only the test can. Those become STEPS in the test (`step_Macro`,
  §4.3) with two bodies. A buttonless move is not an action at all: it is the pointer coming to rest (§3.2 rule 2).
  As built (Phase 5), the toolkit took several of them at their primitives instead, where a screen-level door does
  what the gesture does without knowing why: a typed key through the keyboard's own door (`WorldWdgt.pressKey`), a
  left click whose press only raises as the activation of what it presses. That is UI automation, the screen driven
  by its widgets' methods, not the intent ("change this method", not "type it and press Save"); the owner ruled
  (§0.4, 5) that it stands, and that the intent-level API is proven by tests of its own (§5.9), where what R-B asks
  for — the test saying what it means — is the whole test.
- **R-C. The same pictures hold only if a script body leaves the SAME WORLD a gesture leaves — including what a
  person's hand leaves behind.** Four rules (§3.2), each learned from a measured failure. They are what makes one
  reference set possible; without them script mode needs a second set of pictures, which the owner has not granted.
- **R-D. Script mode is an audit of the UI's own methods that runs on every gauntlet** (the intent-level scripting
  API is audited by §5.9's tests: held to the gestures' pictures, a script body must leave the screen the hand
  leaves, so its doors are the screen's). Every step that cannot be done
  by public method is either a true gesture subject (it says why) or a missing public method. The prototype found
  three missing methods and one product bug in five tests (§6.3). The count of unaccounted events in script mode is
  the conversion's progress, measured at the toolkit's one queueing door (§4.5), and its end state is a gate at zero.

---

## 1. The mechanism as it stands today

- **Boot reads the run's axes from the URL**: `Fizzygum/src/boot/globalFunctions.coffee` ~444–460 sets
  `window.FIZZYGUM_MACRO_SPEED` from `?speed=` and `window.FIZZYGUM_POINTER_KIND` from `?pointer=` (absent ⇒
  "mouse"). `MacroToolkit.currentPointerKind()` (`MacroToolkit.coffee` ~239) reads it lazily; `fingerMode()` (~244)
  is the one predicate every translating verb asks.
- **The runners compose the URL**: `Fizzygum-tests/scripts/run-all-headless.js` ~237 (`&pointer=finger` only when
  finger — absence is the default, never `&pointer=mouse`), the same in `run-sequence-headless.js` ~117,
  `run-macro-test-headless.js` and `capture-macro-test-references.js` (`--pointer=` in each `KNOWN_FLAGS`).
- **References**: one directory axis per environment fact a picture legitimately depends on
  (`…/SWCanvas/ceilPixRatio_<N>/[finger/]`, `scripts/lib/refpaths.js` is the one parser). A finger run has its own
  axis because its pixels legitimately differ. Script mode must NOT need one (R-C).
- **The verb library**: `MacroToolkit.standardMacroSubroutines()` (~3054) returns the L3 macro-verb sources (a
  Set of `Macro.fromString` sources); `AutomatorPlayer._startTheTestsMacro` (harness, ~434) links them with the
  test's source. L1/L2 verbs are plain methods that queue events through ONE door, `_queueInputEvent` (~360), which
  stamps them on the macro input clock; `_queuePress` puts an `AimCheckInputEvent` (`src/macros/AimCheckInputEvent.coffee`,
  the queue's one non-user event) right before a press.
- **The world drains the queue** in `WorldWdgt._playQueuedEvents` (~2410): every due event's `processEvent()`, at
  `WorldWdgt.timeOfEventBeingProcessed = event.time`.
- **A press does more than reach its receiver** (`ActivePointerWdgt.coffee`): it closes the transient pop-ups it
  lands outside (`world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren`, ~1810; transient pop-ups are in
  `world.openPopUps`, a `Set`, `FrameWdgt._setLifetimeNoSettle` ~2270), ends an edit the action is elsewhere from
  (`stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere`, ~988), moves the editor focus
  (`world.editorFocusWdgt`, which is what draws a window's title bar dark — the "active" window), and a grab of a
  transient pop-up keeps it. These are the AMBIENT effects of §3.2 rule 4.
- **The gauntlet's legs** are one table, `Fizzygum/buildSystem/legs.js`; a suite leg is
  `{ name, in: ['presuite'|'gauntlet'], steps: [{ suite: [flags…] }], headline: SUITE }` (the `finger` leg ~177
  is the model).

## 2. Why it is shaped this way

Macros replaced recorded tests (raw coordinates, broken by every layout change): a macro asks the live world where
things are and drives REAL input through the queue, because the queue is the point — hit-testing, hover, focus,
the playback pointer (`src/macros/CLAUDE.md` rule 2). That made the suite an end-to-end suite of gestures, and it is
why it catches what it catches (§0.3: pictures notice 72% of the faults). Nothing in it asks whether the same
outcomes are reachable WITHOUT gestures, which is what a scriptable product, and one day a headless one, needs. The
finger axis (2026-08) proved the suite can be replayed under a second input model with no per-test edit; this plan
uses the same lever for the script model.

## 3. The design (owner "go", 2026-12-09)

### 3.1 The shape

One test source, written as steps. A step names an intent and has up to two bodies: **events** (the gesture, as a
person does it) and **script** (the same intent by public method). The suite runs in two modes, a URL axis like the
pointer kind: `?drive=events` (default, today) and `?drive=script`. In script mode a step runs its script body; a
step with only an events body runs that and states why (`why:`), and such steps are the fewest possible. The stage
is a step like any other (usually a script body only: a fixture made by code, which needs a `why` naming that no
gesture builds it — the reverse exception). The SAME assertions and the SAME reference pictures hold in both modes.
Every gauntlet replay runs in both modes (finger has no script twin).

```coffee
# (from the prototype; both pass against the existing reference pictures)
step_Macro "type the string \"hello\" into B2 and commit",
  events: ->
    @pressMustLandOn @spreadsheetCellAt sheet, "B2"
    @moveToAndClick_InputEvents (@spreadsheetCellAt sheet, "B2").center()
    yield "waitNoInputsOngoing"
    @syntheticEventsStringKeys_InputEvents '"hello"'
    @syntheticEventsShortcutsAndSpecialKeys_InputEvents "Enter"
    yield "waitNoInputsOngoing"
  script: ->
    sheet.enterSource "B2", '"hello"'
    sheet.select "B3"                       # Enter moves the selection down: rule 1 (§5.2.2 adds `select`)
step_Macro "rest the pointer on the Demo row, so its help bubble pops up",
  why: "the subject is the hover help bubble: it appears for a pointer resting on a row, and a script has no pointer"
  events: ->
    @syntheticEventsMouseMove_InputEvents demoItem, "no button", 200
    yield "waitNoInputsOngoing"
```

### 3.2 The four rules that make one set of pictures hold (each from a measured failure, §6.3)

1. **A script body leaves everything visible that its gesture leaves** — values AND the UI state a person's gesture
   produces on the way. Measured: a sheet's "type 42, Enter" moves the selection down; `enterSource` alone does not,
   so the picture differed until the script body also selected the next cell.
2. **The pointer rests where the person's hand would.** A buttonless move to where the gesture leaves the hand is
   queued in script mode too: the pointer is part of the scene (a hover look, a tooltip), not an action on the
   product. Measured: collapsing by script left no hover on the bar's "+" and no "un-collapse window" tooltip; the
   reference has both.
3. **The script call runs in the input queue, at event time, behind the pointer's arrival.** What opens "at the hand"
   (a save-as prompt placed at the pointer) opens in the same place, and nothing races a queued event. Measured: a
   close by script before the pointer arrived put the save prompt elsewhere. Mechanism: a `ScriptActionInputEvent`
   (§4.4), built like `AimCheckInputEvent`.
4. **A press's ambient effects are the script's to state.** A press closes transient pop-ups, ends an edit it is
   elsewhere from, keeps a grabbed pop-up, and moves the editor focus (the active window). A script body reproduces
   them through ONE public method (§5.1, `world.focusOn widget`), or the step keeps its gesture and says why.
   Measured: a window drag by script while a menu was open left the menu open; a collapse by script left the wrong
   window active.

### 3.3 What is NOT in this design

- No second reference axis for script mode (the owner has not granted one; R-C makes it unnecessary — if a test
  proves otherwise, it is a question for the owner, §9).
- No mass recapture. A reference changes only where a product fix (§5.1) legitimately changes a picture in events
  mode too, and every changed picture is LOOKED at (owner rule).
- No test is deleted or merged (§0.3: coverage cannot tell which are safe).
- Finger mode is unchanged and gets no script twin.

## 4. The mechanism (Phase 1 builds it)

### 4.1 The axis

- `Fizzygum/src/boot/globalFunctions.coffee`, beside `?pointer=`: `window.FIZZYGUM_DRIVE_MODE = "events"`, then
  `bootQueryParams.get("drive")` if present. A comment in the house style of the `?pointer=` one (what the axis is,
  why absence is the default, that it is a RUN axis).
- `MacroToolkit`: `@driveModes: ["events", "script"]`, `@defaultDriveMode: "events"`, `@currentDriveMode()` (lazy,
  validated, like `currentPointerKind`). The verbs' predicate arrived with the first verb that asks it (Phase 4) and,
  as built, is PRIVATE, `_drivesByScript` (the call-separation gate refuses a public query only its own class asks):
  true in script mode outside a kept gesture, so a verb called inside a kept step (or a verb's kept gesture) keeps
  its gesture too.
- `src/macros/CLAUDE.md`: a section "Drive mode (events vs script — a third global axis, tests say little about
  it)" beside "Pointer kind": the four rules, the step verb, the accounting, the verb catalogue.

### 4.2 The runners

`--drive=events|script` (default events) on `run-all-headless.js`, `run-macro-test-headless.js`,
`run-sequence-headless.js` — composed into the harness URL as `&drive=script` ONLY when script (absence = events,
never `&drive=events`), printed in the run's header line like `pointer=finger`. `capture-macro-test-references.js`
REFUSES `--drive=script` (exit 2, "references are captured by gesture; script mode is judged against them") — one
reference set is the design. Each runner's `KNOWN_FLAGS` gains it; `lib/cli.js`'s `flagValue` reads it. A runner
self-test case (in the runner's existing `*-selftest*`) pins the URL composition.

### 4.3 The step verb

`step_Macro what, bodies` in `standardMacroSubroutines()` (an L3 macro verb, so it can `yield`). Its contract, as the
prototype ran it (`Fizzygum-tests/.scratch/test-review/two-modes/step.coffee`), plus what the prototype taught:

```coffee
step_Macro = (what, bodies) ->
  ran = @beginStep what, bodies                  # this mode's body, else the only one; throws STEP WITHOUT WHY for
                                                  # a one-body step with no why, STEP WITHOUT A BODY for none
  yield "waitNoInputsOngoing"                     # nothing queued before the body (rule 3)
  result = bodies[ran].call this
  if result? and typeof result.next is "function"   # a body may be a generator
    result = yield from result
  yield "waitNoInputsOngoing"
  @endStep()
  return result
```

(As built in Phase 1: `MacroToolkit.beginStep` validates the bodies, counts the step in the account and, while a
step runs its gesture in script mode, holds its `why` so the acts it queues count as KEPT; `endStep` lets go of it.)

- Return values carry a stage's widgets out: `[win, panel] = step_Macro …` (prototype-proven).
- A body calls an L3 verb by its bare name, as any macro does (settled by the Phase 3 pilots): the engine's rewrite
  is textual, so it reaches inside the body, which becomes a generator, and the step runs a generator through. The
  prototype's note that a fixture verb had to stay outside the step was wrong; the scroll-panel pilot calls
  `buildOverflowingViewportWithText_Macro` in its script body, the sheet pilot `openApp_InputEvents_Macro` in its
  events body. The rule is in `src/macros/CLAUDE.md`, "Drive mode".
- A script body that needs the pointer to rest somewhere declares it: `restsAt: <widget or Point>` — the step queues
  the buttonless move AFTER the body (rule 2). A body whose gesture leaves the hand somewhere that matters says so;
  the measured default (no rest) held for all five pilot tests.

### 4.4 The queued script action

**Lands with the first verb that uses it (Phase 4), not in Phase 1**: the dead-methods gate refuses a method no one
calls, and in Phase 1 no verb queues an action yet (a step's script body runs in the macro, after the queue drained,
and needs none). `ScriptActionInputEvent` (`src/macros/`, harness part, beside `AimCheckInputEvent`): as built,
`constructor: (@scriptAction, time)`, `processEvent: -> @scriptAction()` — the field named for what it holds, and
allowlisted in `buildSystem/unresolved-sends-allowlist.txt` (a property that HOLDS a closure is no definition, so
the send gate resolves a call of one only through its entry). `MacroToolkit._queueScriptAction action` stamps it at
`max(@inputClockLastQueued, @stepTimeNow())` and queues it through `_queueInputEvent` (nonScaled), so it drains in
order behind the pointer's arrival (rule 3) at event time, like any press. It is what an L2 verb's script branch uses
(an L2 verb cannot yield). The prototype's stand-in: `.scratch/test-review/two-modes/plant-verbs-script.js`,
`queueAction`.

### 4.5 The accounting (the conversion's progress, and later its gate)

In script mode the toolkit counts every ACT it queues — what a person does to the world through input — at the act's
own door (`MacroToolkit._noteActQueued`, as built in Phase 1: `_queuePress` for every press and wheel notch, the two
key primitives for every key, the clipboard verbs). Counting at the doors needs no type test of the queued event (the
`instanceof-type-test` stink refused the first draft, which sorted events at `_queueInputEvent`). A move is no act: a
buttonless one is the pointer coming to rest (rule 2, needing no conversion), a pressed one belongs to its press.
- **kept act** — queued while a step runs its events body with a `why` (Phase 4 adds: inside a verb's script branch
  that kept its gesture for a stated ambient reason);
- **action** — a `ScriptActionInputEvent` (Phase 4 adds the count with the class);
- **unconverted act** — any other act: a raw gesture no step and no verb has translated yet.

At the test's end the harness prints one line, `DRIVE_ACCOUNT <test> steps=<n> script=<n> kept=<n> keptActs=<n>
unconvertedActs=<n> actions=<n>` (a `console.log`, not a gate token; `AutomatorPlayer.stopTestPlaying`), the suite
runner relays it as it is, and `Fizzygum-tests/scripts/drive-census.js <log>` sums a run's lines and lists the tests
queueing the most unconverted acts (exit 2 when the log holds fewer accounts than the run played tests). The kept
steps' reasons are read where they are written, beside each step. **Phase 6 turns `unconverted` into a gate at zero** (a gate token,
`DRIVE_UNCONVERTED`, failing the test in script mode, with its bite-proof in the suite runner's self-test, per
`Fizzygum/docs/architecture/lint-and-static-checks.md` §3); until then the count is measured, not gated.

### 4.6 The legs

`Fizzygum/buildSystem/legs.js`: a `script` leg, `{ name: 'script', in: ['presuite', 'gauntlet'], steps: [{ suite:
['--drive=script', '--shards={SHARDS}'] }], headline: SUITE }` — from Phase 1 on, so script mode can never rot.
Phase 7 adds the script twins of the other suite replays (§5.7) after measuring their cost.

## 5. The phases

Every phase ends with `fg presuite` green (events AND, from Phase 1, the script leg) and is closed by `fg gauntlet`
green. Commit per unit of work (`git -C <repo> commit -F <file>`, attribution lines last); never push.

### 5.0 Phase 0 — measurements and the prototype (DONE 2026-12-10, no source change)

§0.3 and §6. The prototype's plug-ins (`--prelude=` plants: they carry the mechanism into the page with no build) are
the reference implementation of §4.3–4.4 and of four verb translations.

### 5.1 Phase 1 — the mechanism, inert

Build §4.1–4.6. With no step and no verb translated, script mode plays every test exactly as events mode does
(every event `unconverted`), so the `script` leg must be green on the first try: that proves the axis is harmless.
Then the first census: `unconverted` per test = the whole gesture count (the baseline the phases below drive down).
**`world.focusOn widget`** (product, `WorldWdgt`): the press's ambient effects as one public method — close the
transient pop-ups `widget` is outside of, end an edit it is elsewhere from, move the editor focus to it, raise its
window. **Moved to Phase 4, with its first caller** (as built, 2026-12-10) — **and, read at Phase 4, not built
as one method**: a press's effects past the generic ones are the CLIMB's (`pressBegan` from the widget pressed up
its parents: `Widget.pressBegan` raises, `StringWdgt.pressBegan` starts an edit, `PaletteWdgt.pressBegan` picks a
colour, a slider's button takes the drag), so no one method can stand for "a press on this widget"; each verb family
reproduces what a press on ITS control does (§5.4, as built). Was: the dead-methods gate refuses a method no
one calls, and the press path cannot simply call it — a press raises the window at the press, but the editor focus
moves only at the RELEASE (`ActivePointerWdgt`, the two `world._setEditorFocusNoSettle` calls in the mouse-up
paths), so "one seat for the rule" means the press and the release each call their half. Read the press and
release paths first (§1); the events suite must stay byte-green, which proves the extraction faithful.

### 5.2 Phase 2 — the product fixes and API gaps the prototype found

**As built (2026-12-10):** 1, 3 and 4 landed (Fizzygum `dd63852e`, `596fd17d`, `3c9a14c3`); 2 lands with its first
caller, the spreadsheet pilot test (Phase 3). Fix 1's first shape — the frame setting the face of a switch that
flips itself — FAILED (20 tests: the collapse icon's action runs before its click reaches the switch, so the switch
flipped twice); the shape that holds gives `SwitchButtonWdgt` a construction option, `showsAStateHeldElsewhere`:
its click runs the button's action and leaves the face to the state's holder, and being added resets nothing. One
picture changed, the one that had recorded the bug (`CollapsingTiltedWindowKeepsTitleBarStill` image_2). Fix 3's
name is `world.parts.launchApp name` (`PartsRegistry`, beside `launch`, which constructs any class and launches
nothing); fix 4's form is `pinPopUp()`, its argument now the row of ANOTHER pop-up that asked, when there is one.

One small commit each, events suite green before and after (if a reference changes, LOOK at it and say why):
1. **A window's collapse toggle follows its content's state.** `Widget.collapse`/`unCollapse` called from anywhere
   but the bar's own toggle (a script; the developer "Test" menu's Collapse, `DemoMenus.coffee` ~721) leaves the
   bar's `SwitchButtonWdgt` showing "−" on a collapsed window. Fix at the cause: the frame tells its bar when its
   content collapses (the bar already reads `@frame.contents?.collapsed` when it builds the toggle,
   `FrameBarWdgt.coffee` ~362), so the face follows the state whoever collapses it. A person cannot reach it today
   (the bin opener builds a fresh bar).
2. **A sheet can be told which cell is selected**: a public `SimpleSpreadsheetWdgt.selectCell address` (as built:
   `select` would share its name with `ListWdgt.select`, a plain method of another kind, which the layering gate's
   settling-wrapper check reads as one; the private
   moves exist: `_moveSelectionNoSettle` ~1034, `_noteSelectionMovedNoSettle`), and, if Phase 4 shows tests need it,
   "enter source in the selected cell and move as Enter/Tab does" (the accept path exists:
   `acceptCellEdit how` ~1182).
3. **An app opens by name, by public method**: the body of `AppLauncherWdgt._activateMyTile` (await the class's part,
   `world.parts.whenClassAvailable`, check `WellKnownObjects.isAppClass`, `(new appClass).launch()`) becomes ONE
   public method (e.g. `world.parts.launchApp name` — name it with the owner's vocabulary, check
   `PartsRegistry`) that the tile calls. Tests that open an app: 41 launch one directly today, and
   `ImageWdgt.openInWindowAt` is called 72 times in paint tests. Their events body puts the opener on the desktop by
   the very call index.html's desktop makes (`AppLauncherWdgt.addToDesktop`), presses it once as a person does,
   drags the window by its title if the test wants it elsewhere, and takes the opener away — one toolkit verb,
   `openApp_InputEvents_Macro name, at`. Measured: Sheets Maker opened this way matched the existing picture.
4. **Pinning a menu needs no argument**: `FrameWdgt.pinPopUp(pinMenuItem)` needs the row or strip that pins it
   (`FrameBarWdgt` calls `@frame.pinPopUp @`); a script has neither. Give it a no-argument public form.

### 5.3 Phase 3 — the pilot tests

**As built (2026-12-10):** the five prototype tests plus `SystemTest_macroDrawingKeepsItsPixelsWhenItsWindowResizes`
(paint: the two window resizes by `setExtent`, the stroke kept — no public method strokes a drawing, the paint
batch's API gap) and `SystemTest_macroWindowResizesToTextContent` (text: the drop into the window by `add`). All seven
pass in events and script, under a mouse and a finger, at dpr 1, and at dpr 2 in both modes, against their existing
pictures, each with 0 unconverted acts; three steps keep their gesture, each naming its subject or gap. The sheet
test (it adds and destroys a desktop tile) leaves no inventory drift in a follower, both pointers, both modes. Two changes from the
prototype's forms: the sheet opens by `openApp_InputEvents_Macro` / `world.parts.launchApp`, and a body that calls a
verb calls it in place (§4.3). The prototype's scroll-panel script body (`win.moveTo` for the drag) was dropped:
the drag on a window's content IS that test's subject, so its step keeps the gesture.

The five prototype tests (`.scratch/test-review/two-modes/tests/*.coffee`, already in step form) land as real
tests, plus one paint test and one text-editing test chosen by the census. Each passes in both modes against its
existing references. This fixes the step verb's rules (§4.3's open points) on real cases before the mass work.

### 5.4 Phase 4 — the intent verbs (the bulk of the conversion, once per verb)

For each intent verb, in order of use (Phase 1's census gives the live order; on 2026-12-09:
`moveToItemOfMenuAndClick` 204 calls in 93 tests, `openMenuOf` 125/79, `bringInViewAndClickOnListItem` 124/35,
`dragWidgetTo` 120/60, `moveToItemOfTopMenuAndClick` 118/64, `bringMenuRowIntoView` 110/53,
`moveToRowOfMenuStandingForAndClick` 90/57, `collapseOrUncollapseWindow` 75/19, `dragWindowByTitleTo` 65/44,
`resizeWindowBy` 54/31, `clickViewToggle` 52/14, `chooseRowOfColumn` 50/11, `closeWindow` 49/22, `resizeWindowTo`
42/24, `dragSliderButtonToFraction` 40/21, `answerListVerbPrompt` 35/9, `clickMenuHeaderToPin` 31/21,
`openOwnMenuAtFractionOf` 31/18, `clickMenuItemOfWidget` 29/23, `clickListVerb` 28/10, `resizeWidgetBy` 28/18,
`wheelOn` 66/34):
1. Find the public method the control's action ends in (the button's `actOnClick` → the bar's `…Pressed` → the
   frame's method; read the chain, do not guess). If only a private one exists, add the public method (a product
   change, its own commit).
2. Give the verb a script branch: `if @scriptMode()` → rest the pointer where the gesture would leave it (rule 2),
   `@_queueScriptAction` the public call behind it (rule 3), `world.focusOn` the widget the press would land on
   (rule 4). Where the press's effect cannot be stated (a grabbed transient pop-up is KEPT by a grab — measured), the
   branch keeps the gesture and says why (counted `kept`).
3. Run the tests that call the verb in script mode (`fg whoruns` does not apply here — grep the verb in `tests/`),
   with the same references. Every failure is diagnosed against the four rules; a picture is looked at, never
   recaptured. A failure the rules do not explain stops that verb: write what was learned in the ledger, go on.
4. `fg presuite`, commit (one verb or a family per commit).

**As built — the window chrome family, then the menus (2026-12-10).** A click by script is ONE helper,
`MacroToolkit._clickByScript target, setBy, act[, secondary: true]`, read off the press and release paths: the pointer
rests where the gesture's press lands (rule 2), then one queued action (rule 3) does what the click does there,
through the pointer's own public methods (rule 4) — the press's (`_whatAPressDoesAt`: `world.destroyToolTips`,
`destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem`, `stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere`,
`cleanupMenuWdgts …, alsoKillFreshMenus: true` unless in a menu) and the left press's climb's raise, the release's
(tooltips, `freshlyCreatedPopUps` cleared, then `focusAsAClickOn`), `act`, and the release's last step
(`cleanupMenuWdgts`), the press's place noted on the pointer (`ActivePointerWdgt.notePressMadeAt`: the hover pass
sends no move where the pointer stands on its last press, so without it a menu closing over a scroller's band fattened
the band — `ResizingScrollFrameThenImmediatelyScrolling…` image 2 — where the gesture leaves it thin). The action
consumes the aim its verb set, its `AimCheckInputEvent` queued right before it with a
stand-in press at the gesture's place (`_queueTheWaitingAimCheckBefore`, shared with `_queuePress`), so a
`pressMustLandOn` declaration is honoured and a script click is checked as a press is. Because the action replays the
press's own cleanup, the first unit's reasons to keep a chrome press (a transient pop-up open, handles standing, a
declaration waiting) are gone. Acts: the frame's `closeButtonInBarPressed` / `(un)collapseButtonInBarPressed`; for a
CONTROL — a menu's or a list's row, a button, a toggle, a pop-up's title, one public verb `clickOnControl_InputEvents`
(`_clickOnAControl`) that the verbs on controls call (the menu rows, `clickMenuHeaderToPin`, `clickPromptButton`,
`clickViewToggle`, `clickListVerb`; `clickOnListItem` and `clickOnSaveButtonFromTopInspector` share its script branch,
the list row's press point stated, `at:`) — the click handed to the widget the press meets (`activated`, which a row's label escalates to
the row — §9's default); for every RIGHT click, `contextMenuRequested` on what the press meets (no raise: a secondary press makes no
climb), played from `moveToAndClick` itself (`_rightClickByScript`), so `openMenuOf`, `openOwnMenuOf`,
`openOwnMenuAtFractionOf` and a test's own right clicks all convert at that one seat; for a WHEEL notch
(`wheelOn`, under every bring-into-view verb), `scrolledBy` on the scroller the dispatch picks where the pointer rests
(`_wheelByScript`, through `ActivePointerWdgt.wheelTakerAbove`, the notch's own choice); for a corner GRIP's drag
(`resizeWindowBy`/`To`, `resizeWidgetBy`: `_resizeByGrip`), the target raised as the grip's press raises it, the
extent the drag asks by its public `setExtent` — asked of the grip, `HandleWdgt.extentMyDragAsksOfMyTarget`, made
public for it (a frame's grip floors the frame, `FrameGripWdgt`) —, the drag's end (`endOfNonFloatDrag`, the
target's proportions re-recorded) and the release's focus where the release lands on the grip; for a SLIDER's
button dragged (`dragSliderButtonToFraction`: `_slideByScript`), the button raised and slid by the pointer's travel
in its plane by `SliderButtonWdgt.slideTo`, the drag's own step made a public door, TWICE as a drag ends: the step
that takes the value snaps the button to that value's spot (`setValue`), and the last steps, within the value, bring
it back under the pointer (`BindTwoSlidersAndUnbind` image 6 measured the one-step body a pixel off). A drag whose
very last step crosses a value ends snapped instead: path-dependent, so the body is the common ending, and §9 asks
whether a drag's end should snap. A float-drag (`dragWidgetTo`, `_carryByScript`) is the gesture's moments: rest at
the press point, a short buttonless travel to where the drag's lift begins, one action that lifts there (the press's
effects, the raise, `ActivePointerWdgt.liftAsADragLifts`, taken out of `determineGrabs` as the one door a drag and a
program lifting as a drag does both go through), a buttonless carry over the gesture's span, and a second action
that drops (`ActivePointerWdgt.drop`). Three tests shaped it, each read from its failure: `ColdTextDroppedOnADrawing
StampsItsLetters` (whose subject is the release's WAIT for a carried text's cold letters) failed its wait assertions
with a lift and a drop in one action, so the drop is its own queued action and waits as the release does
(`ScriptActionInputEvent.waitsWhile`, the release's `landingWouldBakeColdText`); `DrawingTakesNoClickPlacedWidget`'s
dragged-out text stood 7 px right of its reference, because a creator's product comes onto the hand CENTRED under
it and kept on the desktop, so where the lift begins is in the picture: the script lifts where the gesture's lift
begins, the first point of the drag's own sampled path (`_sampleMovePath`, its span and count) that has travelled the
hand's `travelBeforeALiftOf` (the grab threshold, or none under the instant-grab carve-out: taken out of
`checkDraggingThreshold`, which asks it); and `TransformFramePickOutStaysRotated` image 2 failed with the first body's
fractional points (a rotated widget's centre mapped to the screen), and passes on the body with whole-pixel points
and a separate drop. Kept, counted, with the reason: a stroke whose path never travels as far as a lift needs (a
click), a press on what no float-drag lifts, a world with events still queued. A drag
by the strip (`_dragWindowByScript`) adds the pick-up's effects — `world.stopEditing()` (`ActivePointerWdgt.grab`:
found when `PinnedMenuTicksFollowTheirState` showed a paragraph still edited after a pinned menu's drag) and a picked-up
transient pop-up made persistent (`FrameWdgt._reactToBeingGrabbed`) — then `moveTo` (an unarmed release lands a frame
on the world, `_releaseTargetFor`) and the drop's focus, and NO menu cleanup (a float-drag's release has none:
`MenusAndSubMenusRemainOpenWhileDraggingMenusOnly` caught an action that had one). Kept, counted, with the reason: a frame dragged out of a
container (its drag ejects it); and under a FINGER the menu clicks and `openMenuOf`, since a finger places the hand
only by touching and what they open may stand at the hand (finger has no script twin in the gauntlet; §9 asks).
Product: `ActivePointerWdgt.focusAsAClickOn` (+ its core), the one seat of "a click, a drop or a hold names the editor
focus unless it lands on chrome", which its three sites now share; `notePressMadeAt` above; and a latent bug fixed —
a press that DROPS what the pointer carries left `mouseDownWdgt` as the press before it left it, while its release
(`mouseButton` cleared) looks for `contextMenuRequested`: a drop back onto the widget the previous press met opened
that widget's context menu at the release. Found when script mode's "Pick up" (no press of its own) left the
right-click's pane as `mouseDownWdgt` and the drop landed on it (`PickingUpPartsFromInspector` image 2, a stray
hierarchy menu); the drop press now clears it, as the acted-gesture press does. Gates: the helpers' event-time calls into public
settling doors carry the layering gate's `settling-call-sanctioned` marker (ceiling raised 19 -> 24, then 25 for the
wheel, 27 for the grips, 29 for the slider and 30 for the float-drag's drop, dated), and
`ActivePointerWdgt`'s method ceiling rose 81 -> 84, then 86 for the lift and its threshold (dated). Measured, unit 1 (window chrome): the 79 tests calling
the four verbs, script mode, 79/79 at dpr 1 and 2, 78/78 under a finger, every picture unchanged; 212 actions.
Then the whole suite in script mode after each later unit, 585/585 at dpr 1 and 2 and 568/568 under a finger every
time, every picture unchanged, with the census's unconverted acts / actions: the menus 8,616 / 1,400; the controls
8,066 / 1,950; the right clicks 7,831 / 2,185; the wheel 7,646 / 2,370; the grips 7,524 / 2,492; the slider
7,484 / 2,532; the float-drag 7,366 / 2,766 (178 tests with no unconverted act).

Measured on the prototype (2026-12-10, `.scratch/test-review/two-modes/verbs-script-*.log`): `dragWindowByTitleBy`
(+To), `closeWindow`, `collapseOrUncollapseWindow` translated → 60/79 tests passed; + rule 4 as "keep the gesture
while a transient pop-up is open or an edit is live" and the collapse fix simulated → 74/79; + rule 2 → 77/79; +
rule 3 → 78/79. The 79th (`BandStripOffersCollapseOnlyWhereItGivesRoom`) is rule 4's focus half: the collapse by
script left another window active — what `world.focusOn` closes.

### 5.5 Phase 5 — the tests, by family (the raw gestures)

What no verb can translate: `moveToAndClick` a point or widget (493 calls), `clickOnDesktopAt` (164), typed keys
(185 + 167), `clickOnTextSlot` (141), press-drag-release (96), mouse up/down (74 + 54), touch verbs (finger tests:
they are gesture subjects, `why`). Buttonless moves (484) are rests and need nothing. Convert in batches by family
(paint, spreadsheet, text and caret, menus, windows and docking, inspector, serialization, layout), each batch one
commit after `fg presuite` green in both modes. Per test: read it; wrap each raw gesture run in a `step_Macro` whose
script body calls the public method that does the intent (adding it where missing — a product change, its own
commit, named in the batch's ledger line as an API gap); keep a gesture only with a `why` that names a true gesture
subject (hover, a drag's in-between frames, a key's own handling, a wheel's edge escalation, timing). Also replace
every private reach (§0.2's 39 tests) with a public method, or, where the test's subject IS an internal (a white-box
check), keep it and declare it on its own line, `# macro-private-call-sanctioned: <reason>` — the declaration
`Fizzygum/buildSystem/check-layering.js` rule [D] already demands of every private reach in a macro source, failing
the BUILD on one without it (§5.6 says why no per-test tag is added beside it).

Each batch's ledger line: tests converted, steps by kind (script / kept with reasons / rests), API gaps found,
time per mode.

**As built (2026-12-10), the verb seats first.** Three of the verbs this phase lists still state their meaning, so
they convert at one seat each, as Phase 4's did (R-A): `clickOnDesktopAt`'s left click (117 calls) is the click by
script aimed at the world (`_clickOnAControl`: the world's `activated` does nothing, so it is the press's and the
release's effects alone); `dropCarriedWidgetAt` (34) is the carry, then one action doing what the press that drops
does (`_dropByScript`: the tooltips, the hand's `drop`, the release's effects, waiting as that press waits for cold
letters); the text-slot clicks (`clickOnTextSlot` and its double, triple and Shift twins, 174) are the click handed
to the text (`_clickOnAControl` with `clicks:` and `shiftKey:`: its `activated`, then `doubleActivated` or
`tripleActivated` up the chain, as `ActivePointerWdgt.processDoubleClick`/`processTripleClick` send them). A
click's approach crosses the text and ends its selecting for good (`StringWdgt._stepSelectionAt`), so the press on a
text only raises, as a control's does. One test's subject was the gesture itself, so it keeps it in a step:
`PointerCancelAbortsDragWithoutClick` asserts that a completed click ARMS the hand's double-click recognizer, which a
script click does not touch. Measured, those seats: the whole suite in script mode, 585/585 at dpr 1 and 2, 568/568
under a finger, every picture unchanged; the census's unconverted acts / actions 7,366 / 2,766 -> 6,852 / 3,242, tests
with none 178 -> 207. The KEYS convert at their two primitives (`syntheticEventsStringKeys`,
`syntheticEventsShortcutsAndSpecialKeys`): a key goes down through `WorldWdgt.pressKey`, the keyboard's one door,
taken out of `KeydownInputEvent.processEvent` (which now calls it), every keyboard receiver hearing the key as it
arrives — a caret, a sheet that has the keyboard, the pop-out a field hands typing to — then the world's undo keys.
Why the keyboard's door and not a field's text door (`setText`): a keystroke does more than change the text — the
target is told of it (`reactToKeystroke`), the caret's dimension and the scroll that follows it are kept, the undo
history steps — and the pictures show it (`WrappingTextFieldResizesOK`'s code area stands scrolled to the caret it
typed to). A key's release changes nothing a receiver keeps and is not sent; F2's opens the test menu, so F2 keeps its
gesture. Keys convert under a finger too. Measured, the keys: the whole suite in script mode, 585/585 at dpr 1 and 2,
568/568 under a finger, every picture unchanged; the census's unconverted acts / actions 6,852 / 3,242 -> 1,371 /
4,540, tests with none 207 -> 230. Then the controls the tests NAME: 167 calls in 79 tests that clicked a button or
a toggle by `moveToAndClick` (an edit-mode button, a Save, a class button, a member list's toggle, Run all, zoom,
close) now say what they mean, `clickOnControl` — a sweep of the test sources, every one-argument call on a target
named `…Button` or `…Toggle`, the gesture unchanged in events mode; the toolkit's own clicks on controls
(`findByName`'s Find…, `answerFindMenu`'s row, `openApp`'s tile) and its click into a member editor's code
(`clickOnCodeBoxFromTopInspectorAtCodeString`) take the click by script; and the clipboard verbs go through the
caret's own doors (a cut `CaretWdgt.processCut`, a paste `processPaste`; a copy changes nothing in the world, its
event having no `processEvent`, so it queues nothing). Measured, this batch: the whole suite in script mode, 585/585 at dpr 1 and 2, 568/568 under a finger, every picture unchanged; the census's unconverted acts / actions 1,371 / 4,540 -> 1,090 / 4,817, tests with none 230 -> 259.
Then two more verbs: a scroll bar's thumb dragged to bring a row into view (`_dragSliderButtonFromTo`, the
`bringListItemInView` reach and its one-pixel nudge: 178 acts in 48 tests) is the slider's slide (`_slideByScript`);
and a plain left click (`moveToAndClick` and the fraction verbs riding it) whose press only raises is the activation
of what it presses (`_aPressOnlyRaisesAt`: every receiver its climb reaches keeps `Widget.pressBegan` and declares no
press ending, judged as the pointer's arrival meets them, the hand carrying nothing). Its first form judged the press
as the world stood before the arrival and missed two (a thin bar's track the arrival fattens; a press that drops what
the hand carries). Measured: unconverted acts / actions 1,090 / 4,817 -> 822 / 5,085, tests with none 259 -> 314.
Then a probe naming, for each click still kept, the first receiver whose press kept it: a scroll pane's press (every
toolbar inherits it; ~200), a text's (101), the drawing glass's (35), palettes (20), list rows (13). Two of those
leave a click nothing, each for a reason its class states (`_aPressLeavesNothingForAClick`): a pane's press installs
a scroll step a click flushes with nothing travelled, unless a glide of an earlier gesture is running; a text's starts
a selection only while selecting is armed, which the click's own approach ends. Measured: 822 / 5,085 -> 549 / 5,358,
tests with none 314 -> 376.
Then a row's press (it hides its list's shown selection only while it lasts), a single Cmd-click and the double and
triple clicks whose clicks hold the same keys, all where the press only raises (`_clickOnAControl` with `clicks:` and
`keys:`); a Cmd click of several keeps its gesture, counted (the hand consumes its later clicks by a record no public
method reads). Measured: 549 / 5,358 -> 505 / 5,394, kept 30 -> 32, tests with none 376 -> 385.
Then the dwell-embed drag (the carry by script, its drop standing the linger later in EVENT time: the hand's dwell is
read from event times and its drop runs the dwell once more, so the drop arms it; and the drop where the pointer rests
after a fixture's pick-up, `dropCarriedWidgetHere`), and a halo handle's drag (what the handle asks of its target for
the displacement, by the target's public setters; the grip's script branch generalised to any handle). Measured:
505 -> 468 after the dwell, tests with none 385 -> 399; the handles 468 -> 467 (most halo-handle drags the suite
makes are rotations, which keep their gesture), tests with none 400.
Then the per-test batches, each test read and its acts said by meaning. A test whose gesture IS its subject (a press's
endings, a cancel, the finger grammar, a drag mapped into an island, a dock armed while the hand holds still over an
offer) keeps it in a step whose `why:` names that subject; a float-drag by hand becomes `dragWidgetTo` (its options:
`grabbedAt:` a fraction of the widget); a click that ends a carry says it is a drop (`dropCarriedWidgetHere`, and
`dropAfterHoldingStill` for a hold timed in the carry's step); a click on a palette is its pick, by the palette's own
door, `PaletteWdgt.pickColorAt`; a press on a drawing's glass says it is a stroke (`strokeOnDrawing`, `clickOnDrawing`),
kept with the missing stroke door named (`strokeKeptReason`, a Phase 9 question); the inspector's strip is a fourth
press that leaves a click nothing (its press's ending comes before the click is decided). Two faults the script path
had, each found by a test it broke: a Cmd click by script must be remembered by the click guard, which keeps it beside
the gesture's record, not in its place (the hand's multi-click recognizers see no click by script, so the gesture
before it stays the one to stand clear of — recording it in its place folded a door's two taps into a double tap); and
a drop by script is two actions, the press's and the release's a click's hold later, as the gesture leaves a frame
between them for what the drop put under the pointer to be hovered (a tooltip it raised is then taken away). Measured:
467 -> 371 (kept 99), then 371 -> 133 (kept 250), script actions 5,703, tests with none 400 -> 439 -> 521.


### 5.6 Phase 6 — the gate

When the census reads `unconverted=0` for the whole suite, the account becomes a gate: at a script-mode test's end
the harness writes `DRIVE_UNCONVERTED <test>: <n> …` as a `console.error` (`AutomatorPlayer`, beside the
`DRIVE_ACCOUNT` line), naming the first unconverted act — which act of the test it was, what it was, the step it
came in or after (`MacroToolkit.driveUnconvertedSummary`). For the gate to be whole the count is taken at the ONE door
every event a macro queues goes through (`MacroToolkit._queueInputEvent`), by the event's own answer
(`InputEvent.asAnAct`), not at the toolkit's verbs: an act a test queues by the public `@queueInputEvent` is counted
too. It is a token of `Fizzygum-tests/scripts/lib/gate-tokens.js`, so
every runner fails the test on it, the `script` leg of the presuite and the gauntlet among them. Its bite-proof is
the suite-gate self-tests' (`scripts/lib/suite-gate-proof.js`): the token's line planted with every other token's,
and a REAL plant — one test played with `--drive=script` and its verbs' script branches switched off
(`_drivesByScript` answering false), which must fail by the harness's own line.

The two other failures this phase was to add stand already, and no second mechanism is built beside either: a step
with one body and no `why` is refused by name in either mode (STEP WITHOUT WHY, since Phase 1), and so is a verb's
kept gesture with no reason (KEPT GESTURE WITHOUT WHY, `_keepingTheGesture`); a private reach in a macro source fails
the BUILD (`check-layering.js` rule [D]) unless its line carries `# macro-private-call-sanctioned: <reason>`, a
declaration per reach rather than per test. Every reach the suite makes (36 tests, 106 reaches, 2026-12-10) carries
one, and each reads or wraps an internal as an oracle or a spy — what a `whiteBox` tag in the metadata was to
declare, so the tag is not built: one mechanism, not two. The stage's script-only steps are counted, not gated.

### 5.7 Phase 7 — the gauntlet's twins (cost measured first) — DONE 2026-12-10

Script twins of the suite replays: `dpr2`, `webkit`, the audit legs that replay the suite (`paint`, `tiernaming`,
`settle`, `capstone`, `revisits`, `storage`, `islandtruth`, `vmtruth`). Measure the gauntlet's time with them (it
is ~43 min today, 2026-12-09 18:52: total=2550s). The owner said "all"; if the gauntlet grows past what a night
loop can run twice (~90 min), that is a question for the owner (§9), not a cut made alone.
Built as ten `<leg>-script` rows of `buildSystem/legs.js`: `--drive=` joins the audited-suite gates' one argument
grammar (`Fizzygum-tests/scripts/lib/audited-suite.js`) and the paint audit's flags, and an audit twin writes under
its own `--out=.scratch/drive-script` so the twins run beside their events legs. Measured 2026-12-10: 32 legs, the
twins ~385–400 s each but `dpr2-script` 571, `webkit-script` 596 and `settle-script` 1053, the legs' run ~66 min at
width 12 — under the 90-min line.

### 5.8 Phase 8 — the docs — DONE 2026-12-10

`src/macros/CLAUDE.md` (the drive mode section, the step verb, the four rules, the verb catalogue's script column),
`Fizzygum-tests/CLAUDE.md` (the `--drive=` flag, one paragraph beside "The finger axis"; the file is at its byte
ceiling — 66,791 of 66,850 on 2026-12-09 — so raise the ceiling in
`Fizzygum/buildSystem/check-doc-narration-baseline.json` with a dated reason, owner rule: a ratchet never dictates
the design), `MACRO-PATTERNS.md` (the step pattern), and `/author-macro-test` skill (new tests are written in steps).

### 5.9 Phase 9 — the scripting API's own tests (owner, 2026-12-10)

Script mode drives the screen by its widgets' methods and holds the gestures' pictures; it cannot show that the
product has a scripting API at the level of INTENT, because an intent-level call leaves a different screen (a method
changed by a call shows no typed text, no scrolled code area, no pressed Save). So this phase adds tests of that API
of their own, paired with no existing test and judged by none of their pictures (§0.4, 5):
1. **The survey — DONE 2026-12-10**, in this plan's companion
   [`two-mode-tests-scripting-api-survey.md`](two-mode-tests-scripting-api-survey.md): for each of nine families (apps
   and windows, paint, spreadsheet and dataflow, text and caret, menus, inspector and code browser, layout,
   serialization, bin and shelf), what a program would want to do, the public method that does it today (`path:line`,
   read at the body), its LEVEL (intent, gesture-shaped, or none), and the trap where there is one; then the
   method-change question at four levels, and the gaps ranked. What it found, in short:
   - **Three kinds of entry point**, and only the first is reachable by a program today: core and synchronous
     (`Widget.close`, `WorldWdgt.openFrameWith`, which answers the window); a method in a LAZY part (`meta-tools`,
     `authoring`, `spreadsheet`); a method behind the reflective layer (`Klass.class`). Every door that awaits the
     second and third answers NOTHING (`PartsRegistry.launchApp`, `Widget.spawnInspector`,
     `MenusHelper.openCodeBrowserAt`: undefined, or a promise of undefined), and the macro engine cannot wait on a
     promise (a yielded thenable falls to the pump's number branch and the macro hangs).
   - **Intent methods that exist but carry a trap**: `moveTo`/`setExtent` do nothing on a widget that is not
     free-floating, and re-record no proportional place, so the next desktop reflow undoes a scripted move;
     `world.user.holdDrawingChoice` changes nothing for a drawing in a Draw window (it follows its window's holder);
     `ClassMemberRef.save` is shaped for the editor and CLEARS a method's comment when handed code alone;
     `SimpleSpreadsheetWdgt.enterSource` takes an entry in view mode where typing would not; the refs' refusals are
     bubbles at the hand, not errors a script can catch.
   - **No door at all**: a tool's stroke on a drawing (the glass's three press handlers hold the whole stroke
     inline), clearing a drawing (`StretchableCanvasWdgt.clear` throws "not implemented yet"), nesting a window in a
     container (the hand's drop, `ActivePointerWdgt.drop`, holds every step of it privately), running a menu command
     by its label, restoring from the bin, listing the windows.
   - `Klass.class.applyMemberEdit` edits and tells no one, by design (a load replays many edits and tells once): it
     must never be the scripting API.
2. **The gaps closed** by public methods, each its own product commit, named for the intent, never an event handler
   under another name (§10), in the survey's ranked order — (1) code edited by intent: `MemberRef.changeSource source,
   opts` (the edit and its telling, the comment KEPT unless the call names one), the name rules lifted from the list
   widget to the model (`MemberRef.whyNameCannotBeTaken`) so `add`/`rename`/`duplicate` refuse by themselves, refusals
   thrown by the model and shown by the gestures, `PackageRef.addClassNamed` answering the class, and ONE door that
   awaits what code editing needs, replacing the three hand-rolled copies of it; (2) every door answers what it
   opened (`launchApp` its window, `spawnInspector` and `openCodeBrowserAt` their browser, `chooseMember` the
   inspector showing the member) and the engine waits on a promise; (3) a tool's stroke by data
   (`CanvasGlassTopWdgt.strokeThrough points`, the press handlers' bodies factored into cores both call), with
   `clearDrawing` and a holder-true tool choice; (4) load and duplicate answering their result; (5) text edits with
   no caret; (6) sheet readers and Enter-like entry; (7) a menu command by label; (8) a stated split; (9) a placement
   that stays, and a nest by data; (10) find in code as a query; (11) bin and shelf by data; (12) the small ones. The
   survey gives each its owner class, signature and the internal it calls.
3. **The tests**: `SystemTest_script<Intent>` tests (the stage built by script, the intent done by its call, the
   outcome asserted by VALUE; a picture only where the outcome is a picture, captured fresh as any new test's are),
   one or more per family, each proving the call exists and does what it says; tagged `scriptingApi`.
   **The first unit — DONE 2026-12-10**, needing no ruling: the engine's hold on a yielded promise
   (`MacroToolkit._awaitTheAnswerOf`, `_takeTheAnswer`, the pump's branch), `launchApp` answering a promise of its
   window (`WindowedApp.launch` and `_launchNow` answer it, the launch still inline), and its test,
   `SystemTest_scriptLaunchAppAnswersItsWindow` (by value: the window opened, a one-window app's same window twice,
   a name that is no app's answering undefined; three plants seen failing it — the door answering nothing, no hold,
   a rejection). **The second unit — DONE 2026-12-10**: the code tools' doors of gap 2 answer too —
   `Widget.spawnInspector` (and `inspect`) and `MenusHelper.openCodeBrowserAt` (and `openCodeBrowser`) a promise of the
   browser, `InspectorBrowserWdgt.chooseMember` the inspector showing the member —, proven by
   `SystemTest_scriptInspectorDoorsAnswerWhatTheyOpened` (three plants, one per door, each seen failing it). On
   `index.html`, where the spreadsheet and meta-tools parts are lazy, a probe saw `launchApp` and `openCodeBrowserAt`
   answer what they opened once the part arrived. Gap 2 is closed. Each gap after it meets a case its call must
   refuse (gap 1's names taken; gap 4's file naming a class the build lacks, a widget refusing a copy; gap 5's text
   no one may edit; gap 7's label no row has) and so waits on the refusal contract (ruling 2 below), gap 1 on the
   door's name (ruling 1) too, gap 3 on the paint-tools plan, whose tool-as-class rework seats the stroke's door
   (owner 2026-12-11: the stroke door and the tool choice are that plan's U4, built once, on the tool classes;
   clearing a drawing moved to gap 12).
4. **The map**: a present-tense architecture section (`Fizzygum/docs/architecture/scripting-api.md`): the API by
   family, each call's contract, and the test that proves it.

**At which level "change a method" acts (the owner's question, 2026-12-10).** Four levels, the first named only to
be refused:
- **0. The class's meta-object alone** (`Klass.class.applyMemberEdit`): compiles and stores, records nothing and tells
  no one, so a save of the world loses the edit and every cache stays stale. Plumbing. Not the API.
- **1. The model, no tool** (`MemberRef` / `ClassMemberRef` steps): level 0, then the record a snapshot carries and
  replays, then `WorldWdgt.noteCodeChanged` (caches reset, every widget's `_codeChangedNoSettle` in one settle, every
  list and editor told). Exactly the code below an inspector's Save, so its test guards the inspector's model too; a
  browser already open on the class follows the change. It works with nothing drawn — a scriptable product, a
  headless Fizzygum — and its outcome is a VALUE. What it lacks is the survey's gap 1.
- **2. A tool built but not in the world** (an orphan `MemberEditorWdgt`, its text set, `save()`): adds only the
  editor's scaffolding, pops its refusals as bubbles from a widget nobody sees, settles as an orphan, and is a state no
  person reaches. Avoided.
- **3. A tool opened through its door, in the world** (`spawnInspector subject, member: name` → the editor →
  `setText` → `save()`): everything a person's path does but the keystrokes — and so the SCREEN's API, which script
  mode already drives; it proves no intent-level API. Its door answers nothing (gap 2).
**The plan's default, unchanged by the survey and to be ruled on: level 1 is the API; level 3 only in the tests whose
subject is the tool** — the best of them makes the edit by the level-1 call while a browser stands on the class and
asserts that the browser's list and editor followed, proving `noteCodeChanged`'s reach where a person sees it. A
one-call sugar (`world.changeMethod "Point", "add", source`-kind) would be the door's await and the level-1 call and
nothing else. The macro engine's first piece of machinery for this phase: a yielded thenable holds the macro until it
settles and hands back its value (`x = yield world.parts.launchApp "…"`), a rejection recorded as a failed
assertion, never swallowed — beside the pump's three sentinels and its number (`Macro._addHeaderCode`'s stepper);
its hold while code loads (`noCodeLoading()`) covers a part a door fetches, the promise the door's answer.

**The owner's rulings (2026-12-10)**, each the recommendation the survey's last section gives with its evidence:
- **Level 1 is the API**; level 3 only in tests whose subject is the tool.
- **One door for anything loaded on demand**, not one for code editing: `world.parts.whenAvailable <class names>`, a
  promise once every class named is usable — the reflective layer loaded by the registry as something a part requires
  (`meta-tools` requires it), so "code is editable" is "the code tools' classes are in", and the code tools'
  hand-rolled "the part, then the layer" waits fold into it; checked first that the layer CAN load that way (it is boot
  code, `ensureReflectiveLayerLoaded`). On it, a one-call `world.changeMethod className, name, source`. The check
  found one cost: the console, then in `meta-tools`, would have fetched the layer for a text box. Ruled the same day:
  **the console is a part of its own** (`console`, one class, lazy, beside `meta-tools` wherever it ships). BUILT
  2026-12-10: `parts.json` `requiresSources` (on `meta-tools`; lazy parts only, refused under `sources: "none"`),
  `PartsRegistry.whenAvailable classNames, thenDo` (`whenClassAvailable` folded into it), the three code tools' waits
  and the Deserializer's `readsClassMemberMaps` gone into the part's load; its test
  `SystemTest_scriptWhenAvailableAnswersTheClasses`.
- **Refusals are thrown by the model**, an error carrying the reason, and the gestures catch them and show today's
  bubble. BUILT 2026-12-10 with gap 1: a `Refusal` (a plain class carrying the bubble's words, `Refusal.throwIfAny`)
  thrown by every step of `MemberRef`, `ClassMemberRef`, `CategoryRef` and `PackageRef` that will not act (a step with
  nothing to do, a rename to its own name, answers false), the name rules on the model
  (`MemberRef.whyNameCannotBeTaken`, `CategoryRef.whyNameCannotBeTaken`), the list gestures saying a thrown one
  through `Refusal.saidBy` (anything else goes on up), `ClassMemberRef.changeSource` keeping the comment unless the
  call names one (`""` clears it), `PackageRef.addClassNamed` answering the class, and `world.changeMethod className,
  name, source, opts`, the door's await and the level-1 call; its test `SystemTest_scriptCodeChangesByACall` (five
  plants, each seen failing it: the door's inline throw escaping, the comment cleared, a refusal informed and not
  thrown, the call answering nothing, the class not answered). EXTENDED 2026-12-11 with gap 4 (the owner's ruling of
  2026-12-10, 21:57): a `SerializationError` is a `Refusal` (`extends Refusal`), so a save, a load and a copy that will
  not go refuse in the one way; `Refusal.saidBy` says a refusal's `toString`, answers undefined, and says a waiting
  step's rejection too (FileLoading's own reporter gone into it); `fullCopy` THROWS (a destroyed widget's words, the
  copier's error), its five gestures saying it; `Widget.duplicate` answers the copy (the menu's Duplicate calls it),
  refusing the only one of its kind (`refusesDuplication`) in the Children list's words; `serialize` saves the figure,
  as `saveToFile` did; the world's load (`loadWorldSnapshot`) and the widget file's (`FileLoading.loadWidgetEnvelope`,
  public) are steps that THROW their refusals, the file's gesture (`loadEnvelopeString`) saying them; and a program's
  doors `world.loadWidget text, at:` and `world.loadWorld text` answer a promise of the widget placed / the world
  loaded, asking no confirm, rejecting with the refusal; its test `SystemTest_scriptLoadAndDuplicateAnswerTheirResult`
  (five plants, each seen failing it: duplicate answering nothing, fullCopy informing, the widget step answering
  nothing, the world's load saying its refusals, a SerializationError no Refusal). EXTENDED 2026-12-11 with gap 5:
  a program edits a text with no caret — `StringWdgt.replaceRange start, end, text` is typing over a selection (the
  slots snapped to whole characters, the undo states pushed as typing pushes them, a caret editing the text kept
  beside the text around it, a numeric text refusing letters by a thrown `Refusal`), answering the slot after the new
  text; `editAt slot` puts the caret there, answering it; a text area's `setText` / `getText` and a string field's
  `setValue` set and read them by their own doors; its test `SystemTest_scriptTextEditsWithNoCaret` (eight plants,
  each seen failing it). The clipboard's copy and cut are left out: a clipboard of the product's own is the owner's
  question. EXTENDED 2026-12-11 with gap 6: a program enters a sheet's cell as typing and a key ending the edit do —
  `SimpleSpreadsheetWdgt.enterSourceAndMove address, source, how` selects the cell (an open edit committed first),
  writes the source by the one path a typed commit takes (`_writeSourceNoSettle`, shared with the edit's commit and
  `enterSource`), and moves the selection as the key moves it (`entryMoves`, the table the caret's accept reads too) —,
  refusing by a thrown `Refusal` in view mode (ruled below) and off the sheet; `sourceAt` and `valueAt` read what a
  cell says and what a reference to it reads; `ControllerWdgt.wirePinTo target, label` wires a pin by the label the
  "Connect to" menu shows, refusing a pin that menu would not offer. Its tests `SystemTest_scriptSheetEntryAndReaders`
  (nine plants) and `SystemTest_scriptWirePinByItsLabel` (four plants), each plant seen failing its test. EXTENDED
  2026-12-11 with gap 8: an inspector browser's split is stated by a call — `setStatedSize` on a column
  (`InspectorWdgt`, its width) and on the strip of lists (`InspectorRowViewportWdgt`, its height), each through the
  clamp the divider's drag states by, factored out of its solve (`InspectorDividerWdgt.statableSize`: whole px, never
  below the cell's least, never above the most its browser leaves it), settled, answering the size stated; a width
  that is no number is an Error, a program's mistake. Both split controls answer what a drag on them from one screen
  point to another states (`sizeADragStates`), so `dragSplitControlBy` has a script body (`_splitByScript`: the
  press's effects and the raise, that size stated by the call, the drag's end, the release's focus and click where it
  lands on the widget the press met) and keeps its gesture only under a finger; three of its four tests then play by
  script whole, under the same pictures. Its test `SystemTest_scriptSplitSizesStatedByACall` (seven plants, each seen
  failing it). EXTENDED 2026-12-11 with gap 9's first half (the ruling below): `moveTo`, `setExtent`, `setBounds`,
  `setWidth` and `setHeight` re-record a widget's place where its holder keeps proportional records (the desktop, a
  stretch panel) through one helper, `Widget._reRecordStatedPlace`, so the holder's next reflow scales the stated place
  instead of the one before the call. Only a firmly recorded widget is re-recorded (a widget its builder has just added
  and placed is the seed drain's, at the cycle, as before), at the door's return, once its own settle has applied the
  change (the post-flush drain takes it only where that settle was deferred: a program's next call may reflow the
  holder before the cycle ends); the doors' cores record nothing, since a holder's reflow reaches them. Measured
  first, as ruled: no picture moved (presuite; the suite under a finger). Its test
  `SystemTest_scriptPlaceStatedIsKept` (eight plants, each seen failing it). A nest by data (`embed`) is the gap's
  second half. EXTENDED 2026-12-11 with gap 10: what a name names in code is a query a program asks,
  `PackagesRef.codeNamed text` — each class or member named, `{className, packageName, memberName}`, matched whole
  and in its case, a text that is no name as code writes one an Error — and a code text's Find in code asks the same
  query before it opens anything (the browser's private matcher moved to the model, with the two queries it stands
  on: `PackagesRef.classesIn`, the classes packages hold, and `PackagesRef.membersOf`, a class's members, which the
  browser's typed find asks too). No picture moved. Its test `SystemTest_scriptCodeNamedAsAQuery` (six plants, each
  seen failing it). EXTENDED 2026-12-11 with gap 11, the bin and the shelf by data: `world.binContents()` and
  `world.shelfContents()` read what rests there, each figure as it rests, the pending storage sort run first (as
  emptying the bin runs it); `widget.restoreFromStorage at: aPoint` brings a widget back to the desktop at a place
  stated and kept (close's twin, with close's redirect: a window's content brings its window, a turned widget its
  island), a widget resting nowhere or a place not stated an Error; `world.openBin beside: aWidget` opens the bin's
  window as its icon's press does (the icon now calls it); and `window.closeWindow saveAs: aName` closes a window as
  its bar's button does, the program answering the save prompt a person is asked, over one query the prompt's sites
  ask too (`FrameWdgt.asksToBeSavedAtClose`), a window that asks closed with no name, or a name where nothing asks,
  an Error. Its test `SystemTest_scriptBinAndShelfByData` (ten plants, each seen failing it; two more, planted as
  faults, were none: a widget closed off the desktop holds no desktop record, so the cycle's seed records the place
  it comes back to and no re-record is owed). EXTENDED 2026-12-11 with gap 12, the small ones: `world.windows()`
  lists the desktop's windows the front one first (a hidden or turned window included, seen through its island),
  the list the focused frame now reads too, and `world.windowTitled title` finds the front one by the title it
  keeps; a drawing's `clear color` lays its paper, or a colour, as one undoable step (joining a step already open; a
  drawing never painted cleared to its paper changes nothing), in place of the `clear` that threw; its
  `setDrawingExtent extent` is the size door the "Canvas size…" prompt's answer now goes through, a size it cannot
  take a `Refusal` (off 1 to 2000 a side, or wherever it takes no size), which the prompt's answer says in a
  bubble; and its `drawingPixels()` reads it whole at drawing pixels. Not built, with the reasons in the survey's
  item 12: `world.focusOn`, `world.undo` / `redo`, and a class's static members (a BACKLOG line). Its test
  `SystemTest_scriptWindowsAndADrawingByData` (fifteen plants, each seen failing it). EXTENDED 2026-12-11 with gap
  9's second half, the nest by data, measured first as ruled (where a program's point lands in a turned container:
  the drop wraps a bare payload in an island that keeps its upright look, the island's top-left in the container's
  plane): `container.embed widget, at: aPoint` takes a widget in as a person's drop takes it, through the way in the
  hand's drop now shares, `Widget._takeInAsDropped` (the target's pre-hook, the placement at `at` or where it shows,
  the gutter's keep-inside, the receiver's own `add` with the point a stack slots by, the identity unwrap), and the
  grab's and the drop's hooks in their order, each in the settle the gestures give it; it re-expresses inside a
  settle where the hand only declares one, its payload still standing in a holder that hears it leave. `at` is the
  figure's top-left in the container's plane; with none it lands where it shows. No dwell, dock, gutter or focus.
  Refused, a `Refusal`: into itself or inside itself, a part no right-click reaches as itself
  (`developerMenuReachesMe`, asked of what moves with it: a window's strip, a viewport's plane, while a window's title
  or a stack's element, which a menu's "Pick up" lifts, is moved), a container that takes no such drop
  (`wantsDropOfChild`); an edit open in what moves ends first. Its test `SystemTest_scriptNestByData` (eleven plants,
  each seen failing it).
- **A scripted Maker launch opens no info doc**: the desktop icon asks for it.
- **A scripted `moveTo`/`setExtent` on a free-floating widget re-records its place**, as a drop does (the pictures it
  moves measured first).
- **`enterSource` keeps working in view mode** (view mode guards a person's accidental typing, not a program); the
  Enter-like call that imitates typing respects it.

## 6. The measurements this plan rests on

### 6.1 Coverage (exact readings)

`fg coverage` (2026-12-09 23:57, 585 tests, 353 s): 592 classes, 5,842 members, 5,062 run by a test (87%), 28 only
at boot, 752 by none. Its index: `Fizzygum-tests/.scratch/who-runs/index.json`.

### 6.2 The fault sample

200 faults + 3 controls (each control fails nothing). 3 faults stop every test. Of 197: 157 noticed (80%), 40 by
none (listed, `.scratch/test-review/mutants/analysis.out`; some only change work done — `DataflowEngine`'s ordering
falls back to a walk giving the same values — others may be real gaps, not read one by one). What notices: a
picture alone 60%, a value alone 16%, both 12%, an error 10%, an aim check 3%. Faults noticed by one test only: 39;
that test adds no coverage of its own in 15.

### 6.3 The prototype (no source change; `.scratch/test-review/two-modes/`)

- Five tests in step form, both modes, existing references: 5/5 pass (the sheet after rule 1 and a stand-in for the
  missing `select`).
- Three verbs translated in the toolkit: 78/79 unedited tests pass in script mode (the progression in §5.4).
- Found: the collapse toggle bug (§5.2.1); API gaps: sheet select, app launch by name, `pinPopUp`'s argument.
- Time: no slower in script mode (single runs 3.6–5.1 s against 3.9–5.2 s; boot dominates).

## 7. Central risks

- **A picture that depends on the path, not the outcome** (a drag's in-between frames, an animation started by a
  press). Such a step keeps its gesture with a `why`; if a whole family needs it, the census shows it.
- **A script body that passes for the wrong reason** — the same pictures reached by a body that does something
  else. Every script body calls the method the control's action ends in (§5.4 step 1), never a lookalike; a review
  reads each verb's branch against the chain.
- **Determinism.** Script actions run at event time in the queue (rule 3), so they meet the same cycle discipline
  as input. Watch `NON_INTEGER_GEOMETRY`, settle re-visits and the audit legs in script mode (Phase 7).
- **Ambient-effect drift.** `world.focusOn` is extracted FROM the press path and called BY it (§5.1), so the two
  cannot drift apart.
- **Scale.** 585 tests. The verbs (Phase 4) convert most steps in every test at once; Phase 5 is long, mechanical and
  reviewable batch by batch, and resumable from the census at any point.

## 8. Cold-execution protocol and verification

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status` — clean trees, build FRESH, no zombie browsers.
2. Read this plan, then `Fizzygum/src/macros/CLAUDE.md` ("The rules to get right", "Pointer kind"), then the
   prototype files in `Fizzygum-tests/.scratch/test-review/two-modes/` if they exist (they are gitignored: if absent,
   §4.3–4.4 and §5.4 carry everything they showed).
3. Do the phases in order. Within a phase: one unit, `fg build`, the tests it touches by
   `node scripts/run-all-headless.js --tests=… [--drive=script]` (from `Fizzygum-tests/`), then `fg presuite`
   (never piped), commit. Close the phase with `fg gauntlet` (background, logged, ~45 min).
4. Every changed reference picture is looked at; a recapture is done only for a product fix that legitimately
   changes events-mode pixels, with `fg recapture <names>` (build first), never `--auto` across the suite.
5. Two falsified fixes for one problem: stop it, write what was learned, ask (§9).
6. The census after every batch: `node scripts/drive-census.js <script-mode run log>`.

## 9. Questions for the owner (asked when they arise, the work moving on meanwhile)

**Ruled 2026-12-10 (21:57), every recommendation agreed:** a slider's drag ENDS SNAPPED to its value (the last
question below: built after gap 4 — `SliderButtonWdgt.endOfNonFloatDrag` puts the button on its value's spot, the value
untouched, and the script body `_slideByScript` ends with that call; it moved one picture, `macroBindTwoSlidersAndUnbind`
image 6, its knob one pixel lower, the same picture in both modes, recaptured for both pointers at both densities); finger + script stays as it is
(no "the pointer is here" for a finger); a menu row chosen by its label is script mode's public activation, and a test
whose subject is the row's action calls the action; `world.parts.launchApp` keeps its name (`world.focusOn` was never
built: a click's focus is the pointer's own `ActivePointerWdgt.focusAsAClickOn`); Phase 9 was ruled earlier the same
day (§5.9, the owner's rulings). The two contingent questions never arose: every test held its pictures in both modes,
and the gauntlet with Phase 7's twins plays in about 70 minutes.

**Ruled 2026-12-11, every recommendation agreed:**
- **A menu command by its label (gap 7): neither shape now.** The cheap door (build a widget's menu unshown, run the
  row whose words match) would run the GESTURE's adapter: a row like Duplicate's wraps the model's step in
  `Refusal.saidBy`, which SHOWS a refusal as a bubble and answers nothing, where a program's call throws. The right
  shape is menus as DATA (each widget lists its commands, each naming the model step it runs; the menu builds its rows
  from that list; a program lists and runs one by its words): about 300 rows in 34 files, an arc of its own, a
  BACKLOG line. Every row's action is a public method a program already calls.
- **Copy and cut by script: the clipboard stays the browser's.** It is also how Fizzygum trades text with other
  programs, and a browser takes no clipboard write without a person's keypress, so copy and cut stay gesture-only.
  If a scriptable product needs them: ONE clipboard of the product's own that also feeds the browser's, never a
  second one that can disagree with it (a BACKLOG line).
- **A nest by data (gap 9's second half): its own step after gaps 10–12, measured first** (where a program's `at`
  lands inside a turned container), the grab's and the drop's halves made shared, the hand and the door calling them.
  Built 2026-12-11 (§5.9's last extension): the way in is shared; the way out stays each caller's own sequence of
  hooks, since the layering gate sees a gesture settle only where its body settles.
- **A tool's stroke by data (gap 3): split.** The stroke door and the tool choice are the paint-tools plan's U4
  (`paint-tools-as-classes-plan.md`), built once, on the tool classes: its U1 deletes and rewrites exactly what they
  would call. Clearing a drawing, which that plan does not touch, is gap 12's.
- **Two choices of gap 11 kept:** `restoreFromStorage` requires its place (`at`; a nest `into` is gap 9's second
  half), and an open bin opened with nothing beside stays where it stands.
- **Gap 12, on what it built (ruled the same day, later):** a class's static members are not made editable now, a
  BACKLOG line (an edit path writes a class's prototype and a static lives on the class: a static edit would need
  recording, a replay at load and a place in the inspector and the code browser); `world.undo` / `redo` stay unbuilt
  (after a click on the desktop the world is the editor focus, so a world answering `undo` would be its own undo
  subject; `world.undoSubject()` is the door); the names `drawingPixels` and `clear` are kept; and the "Canvas
  size…" prompt's answer says a refused size in a bubble, where it said nothing.

The questions as asked:

- If a test cannot hold the same picture in both modes under the four rules: a second reference axis for script mode,
  or an exception list? (Neither is granted.)
- Phase 7's cost, if the gauntlet would grow past ~90 min.
- The name of the public launch-by-name (§5.2.3) and of `world.focusOn` if the owner prefers other words.
- Under a FINGER a script cannot place the hand without touching, so verbs whose act opens something at the hand (a
  menu's click, a context menu) keep their gesture there (Phase 4, as built). A public "the pointer is here" for a
  finger, or leave finger+script as it is (no gauntlet leg runs it)?
- Whether choosing a menu row by its label (`row` activation) counts as script mode, or whether a test whose subject
  is the row's ACTION should call the action's method (domain-level). This plan's default: a verb translation may
  activate the row (it is the public activation, as a DOM `click()` is), and test-level conversion prefers the
  domain method where the test's subject is the action.
- Where a slider's button rests after a drag depends on the drag's PATH: each step moves the button under the
  pointer, and a step that changes the value snaps it to that value's spot, so a drag whose last step crosses a value
  ends snapped and one whose last steps stay within it ends up to a pixel off the spot. The script body plays the
  common ending (two `slideTo` steps). Should a drag's end snap the button to its value (`endOfNonFloatDrag`), making
  the rest path-independent and the body exact? It moves the pictures of the slider drags that end unsnapped (a
  recapture, so asked, not done).

- Phase 9 (§5.9): at which level the scripting API's tests act — the model with no tool (this plan's default), or
  tools opened through their doors — and whether every entry point that may need a lazy part answers a promise.

## 10. Rejected alternatives (do not re-attempt)

- **Two test files per test, one per mode.** Duplicates every assertion and picture name; drifts. One source with two
  bodies per step is the owner's design.
- **The real desktop on the test page** (so apps open from icons). Every picture would change, tests press "empty
  desktop" spots where icons would sit, and the desktop clock is a known source of nondeterminism. The real desktop's
  icons are exercised on `index.html` by the `apps` and `parts` legs already.
- **Calling event handlers as "script"** (`mouseClickLeft`, `processMouseDown`). That is the gesture by another name:
  it proves nothing about the scripting API. ⚠ The conversion's keys stand at that line: `WorldWdgt.pressKey` is the
  keydown's own body made one door, so typing by script is the keystroke, renamed — kept by the owner's ruling (§0.4,
  5) as what script mode is, the screen driven by its own methods; the scripting API is §5.9's to prove.
- **A script body that skips rule 2 or 3 and asks for a second picture set instead.** Measured: the rules close the
  gaps; a second set would hide them.
- **Deleting tests the coverage says add nothing.** 15 of 39 single-noticer faults are noticed only by such a test.

## 11. References

- `Fizzygum/src/macros/CLAUDE.md` — the macro engine, the rules, the pointer axis (the precedent).
- `Fizzygum-tests/CLAUDE.md` — runners, references, the finger axis, gates.
- `Fizzygum/docs/architecture/lint-and-static-checks.md` §3 — how a new gate rule is proven to bite.
- `Fizzygum/docs/architecture/input-and-gestures.md` — the touch grammar; the press path.
- Scratch (local, gitignored): `Fizzygum-tests/.scratch/test-review/` — `LEDGER.md` (the night's state),
  `coverage-analyze2.out`, `mutants/analysis.out`, `two-modes/`.

## BACKLOG (items this plan opens; each also gets a `docs/BACKLOG.md` line when the plan lands)

- The 40 faults no test noticed (`mutants/analysis.out`): read each; a real gap gets a test.
- Tags: the owner asked to check how tags are used before collapsing them; class tags find a median 7% of the tests
  that run their class. A tag-retirement proposal waits for that check.
- A `fg whoruns`-driven pre-run (run only the tests a change can reach) — a prediction, never a verdict; the full
  suite stays the gate.

## Start prompt (paste into a fresh Opus session)

> Execute the plan `Fizzygum/docs/plans/two-mode-tests-plan.md` (Fizzygum-all workspace). Read it whole first, then
> the four CLAUDE.md files it names. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`; if the arc's ledger
> `Fizzygum-tests/.scratch/test-review/LEDGER.md` exists, read it and trust it over the plan for what is done. Then do
> the first phase not done, under the plan's §8 protocol: one unit at a time, `fg presuite` green (events and script)
> before each commit, `fg gauntlet` to close a phase, every changed picture looked at, never push, never a mass
> recapture. Keep the ledger: a line per unit (what changed, what was measured, API gaps found), the census after each
> batch, and every question for the owner in its digest.

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The closed items this plan owned, relocated VERBATIM from `docs/BACKLOG.md` (`docs/README.md` filing rule 2; they
left it 2026-12-11 in Fizzygum `9af256f7`, and land here with the archive). Its items still OPEN stay in
`docs/BACKLOG.md`, under `archive/two-mode-tests-plan.md`.

- [x] **Phase 9, one door for anything loaded on demand** — `world.parts.whenAvailable <class names>`, the reflective layer loaded by the registry as a part's requirement, the code tools' hand-rolled waits folded into it (§5.9; owner "yes" 2026-12-10).
  — DONE 2026-12-10 (Fizzygum `6db39d93`, with the console's one-class part, the owner's option A; §5.9).
- [x] **Phase 9, the gaps after gap 2** — code edited by a call, a stroke by data, load and copy answering their result, text with no caret, sheet readers, a menu command by label, and the rest of the survey's ranking (§5.9).
  — DONE 2026-12-11: each gap built with its `SystemTest_script*` test (§5.9's EXTENDED paragraphs, the last gap 9's
  second half, Fizzygum `49145dfc`), or ruled by the owner to a later home (§9: menus as data, a product clipboard and
  a class's statics as BACKLOG lines; the stroke door as the paint-tools plan's U4).

Two of this plan's own BACKLOG items never had a `docs/BACKLOG.md` line, and stay without one:
- **Tags: check how they are used before collapsing them** (this plan's BACKLOG, second item) — a caution on a future
  proposal, not work.
  — noted, not queued (below the 2026-11-11 bar: no person reaches it through the product).
- **A `fg whoruns`-driven pre-run** (this plan's BACKLOG, third item) — a tooling idea; the full suite stays the gate.
  — noted, not queued (below the 2026-11-11 bar: no person reaches it through the product).
