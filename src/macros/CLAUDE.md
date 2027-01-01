# CLAUDE.md — `src/macros/` (the "macro" SystemTest subsystem)

The **framework side of the high-level "macro" SystemTests**. Four classes, and the whole directory
belongs to the **`harness` part** (`buildSystem/parts.json`), which no production profile ships — nor
`dev-notests`: the harness is the only thing that starts a macro, and the toolkit reaches back into it,
so the two ship as one unit:

- **`Macro.coffee`** — the engine (L0): parses a generator-from-a-string, rewrites verb calls into `yield`s,
  links subroutines, installs the per-cycle pump.
- **`MacroToolkit.coffee`** — the toolkit (L1–L4): input primitives, tree locators, the reusable macro-verb
  library, and the macro-step driver/state. The world HAS-A one, as **`world.macroToolkit`**.
- **`AimCheckInputEvent.coffee`** — a queued event no user produces: the toolkit queues it right before
  a press whose aim it must verify, and draining it asks the toolkit whether the press meets its widget.
- **`ScriptActionInputEvent.coffee`** — the other one: in script mode a verb queues its public-method call as one
  (`_queueScriptAction`), behind the pointer's arrival, and draining it runs the call (Drive mode, below) — or holds
  the queue first where the gesture's own event would (`waitsWhile`: a drop, as a release, waits for cold letters).

This file is the **router**: architecture + the rules you must get right. Two companion docs hold the detail —
**`MACRO-PATTERNS.md`** (the per-mechanic reuse-pattern catalogue, one entry per test) and the verb
**doc-comments in `MacroToolkit.coffee`** (full signatures + behaviour). The L5 *harness* (`Automator*`)
lives in the sibling **`Fizzygum-tests`** repo (see
`../../../Fizzygum-tests/CLAUDE.md` and the `/author-macro-test` skill).

## Why macros exist

The old recorded tests (now removed) replayed a frozen stream of raw mouse/keyboard coordinates and diffed
screenshots — fragile, they broke the moment layout or a class changed. A **macro** describes the test as a generator ("find the clock,
open its inspector, edit a method, screenshot") that asks the **live world** where things are *now* and
synthesises the real input events. Resilient to layout change.

## How a macro test runs, end to end

1. `tests/SystemTest_<name>/<name>_automationCommands.js` holds the test's macro as a string (`mainMacroSource`,
   plus optional `extraSubroutineSources`) and nothing else. How a test STARTS is the harness's, stated once
   (`AutomatorPlayer.TEST_START_STEPS`, taken by `AutomatorPlayer.advanceTestPlaying`): the world's reset, then the
   macro, `START_MACRO_AFTER_MS` of wall clock after the reset. Screenshot reference names are **not** listed —
   the loader extracts them from the `takeScreenshot_InputEvents_Macro "name"` calls in the source. The four
   **mandatory** self-doc strings — `intent`, `scenario`, `assertions`, `provenance` — live in the metadata
   `SystemTest_<name>.js` and are validated at replay (a missing/empty one throws, by name). The doc-comment
   above `AutomatorPlayer._startTheTestsMacro` is the single source of truth for the format.
2. `AutomatorPlayer._startTheTestsMacro` (harness) calls
   **`world.macroToolkit.standardMacroSubroutines()`** for the reusable verb library, adds any per-test
   `extraSubroutineSources`, `linkTo`s the `mainMacroSource`, and `start()`s it.
3. **`Macro`** parses the generator and rewrites verb calls `fooMacro args` → `yield from fooMacro.call this,
   args`; `linkTo` concatenates the subroutine sources + prepends the pump header; `start` evals the linked code
   via **`world.macroToolkit.evaluateString`** — so the whole macro runs with **`@` = the MacroToolkit instance**.
4. Each `WorldWdgt.doOneCycle` calls `@macroToolkit?.progressOnMacroSteps()` — the pump — which first queues a
   translated wheel's next HELD swipe once the queue has drained (finger mode; `MacroToolkit._deliverHeldSwipe`,
   holding the macro while swipes remain), then advances the generator whenever the previous `yield` is satisfied: `"waitNoInputsOngoing"` (the input queue drained),
   `"waitForScreenshotReady"` (SWCanvas settled + warm), `"waitForScreenshotHash"` (the ASYNC SWCanvas
   screenshot digest has resolved and its verdict is recorded, so a later `assertScreenshotsIdentical` sees the
   fingerprint — emitted by the `takeScreenshot` verb itself), `<number>` (ms), or a PROMISE — a scripting-API
   call's answer, `win = yield world.parts.launchApp "SpreadsheetApp"`: the macro holds until it settles and takes
   its value as the yield's, a rejection recorded as a failed assertion under its reason
   (`MacroToolkit._awaitTheAnswerOf`, `_takeTheAnswer`). Each step pushes timed synthetic
   events onto `world.inputEventsQueue`; `playQueuedEvents` (also in `doOneCycle`) executes them.
5. **Harness bridge:** while a macro runs `world.macroToolkit.aMacroIsRunning` is true and
   `AutomatorPlayer.advanceTestPlaying` waits until the generator reports done, then ends the test. Screenshots:
   the macro calls `world.automator.player.compareScreenshots` in-flow (the `takeScreenshot_InputEvents_Macro`
   verb); `AutomatorLoader.loadImagesOfTest` preloads the references whose names it extracts from the source.

The registered example (the regression anchor) is `Fizzygum-tests/tests/SystemTest_macroAnalogClockInspectEdit/`.

## The layers

| Layer | What | Naming signal | Home |
|---|---|---|---|
| **L0** engine | `Macro.fromString` / `linkTo` / `_addHeaderCode` pump | `class Macro` | `Macro.coffee` |
| **L1** input primitives | push timed raw events onto `world.inputEventsQueue` | `syntheticEvents…_InputEvents` | `MacroToolkit` |
| **L2** locators & one-shot actions | read the live tree, compose L1 | `…_InputEvents` (+ bare locator names) | `MacroToolkit` |
| **L3** macro verbs (generators) | reusable `…_InputEvents_Macro` SOURCE strings from `standardMacroSubroutines()` | `…_InputEvents_Macro` | `MacroToolkit` |
| **L4** driver + state | the pump stub, the `wait*` gates, the macro-step fields | (state / predicates) | `MacroToolkit` |
| **L5** test runner (harness) | `Automator*` | `Automator…` | `Fizzygum-tests/` |

All of L0–L4 is absent from a production build (the part is not in its profile).

## The rules to get right

**1. `@` vs `world.`** A running macro has **`@` = the `MacroToolkit` instance**, not the world. So inside
MacroToolkit methods AND macro source strings: `@x` = a toolkit helper/field (`@syntheticEventsMouseMove_InputEvents`,
`@findWidgetByTextDescription`, `@aMacroIsRunning`); `world.x` = the live world (`world.add`,
`world.inputEventsQueue`, `world.hand`, `world.topWdgtSuchThat`, `world.freshlyCreatedPopUps`, `world.automator…`).
**Watch default arguments:** `orig = world.hand.position()` in a signature is world state — a `@`-form there
silently becomes `undefined` (the syntax gate won't catch it). This was the #1 trap when the toolkit split out of
WorldWdgt.

```coffee
theTest_InputEvents_Macro = ->
  clock = new AnalogClockWdgt
  world.add clock                                 # world-tree op → world.
  yield "waitNoInputsOngoing"
  bringUpInspectorAndSelectListItem_InputEvents_Macro clock, "drawSecondsHand"  # bare verb call
  @syntheticEventsStringKeys_InputEvents "-"      # toolkit helper → @
  takeScreenshot_InputEvents_Macro "…_image_0"    # bare verb call
```

**2. Drive INPUT through the event queue, never poke the hand.** Every user input — moves, clicks, keys, the
wheel, double/triple-clicks, clipboard — must be SYNTHESISED AS A REAL `*InputEvent` pushed onto
`world.inputEventsQueue` and consumed by the normal pipeline, NOT by reaching into `world.hand`/`world.caret` and
calling `process…` directly. The queue is the whole point: it drives hit-testing, hover/`hoverEntered`, and the
playback fake-pointer overlay. Every input-synthesising verb carries the **`_InputEvents`** suffix
and ends by pushing events; callers `yield "waitNoInputsOngoing"` to drain. Double/triple-clicks just work at
every speed (recognition is proximity + the hand's 300ms EVENT-TIME window — deterministic, not a wall-clock
timer; the verb spaces its clicks inside it) — see
"Playback speed" below; tests carry NO speed metadata. *Legitimately NOT input* (keep direct): building a fixture (`new …; world.add`,
positioning) and a behaviour whose UI trigger is genuinely blocked / is an escape hatch (`widget.hide()/show()`,
`textBox.toggleSoftWrap()`). Never use a direct call to STAND IN for a real input.
⛔ **And write that direct call as CODE, never as a string for `world.evaluateString`.** A macro body is already
CoffeeScript, so the statement form keeps a real binding for the widget, is covered by the syntax gate, and carries a
name a cross-repo rename sweep can find — a string does none of the three and fails at RUN time instead.
(`Widget.evaluateString` is the evaluation alone: it tells no one, as every edit verb does — the person's run gesture
tells the receiver, `TextWdgt._runningTypedCode`.) A test may call it only where the eval is genuinely its SUBJECT, and declares that by carrying the
`evaluateString` tag in its metadata — enforced on the build by `check-macro-source-discipline`
([`docs/architecture/lint-and-static-checks.md`](../../docs/architecture/lint-and-static-checks.md)), which also
holds the harder rule that `@evaluateString` is ALWAYS wrong (it is `MacroToolkit`'s own, a different method).

**3. "Macro" only as a trailing suffix** in any verb/subroutine name (or token in macro source). A *mid-name*
"Macro" (`takeScreenshotForMacro_…`, or `recordMacroAssertion` written in macro source) is mangled by
`Macro._replaceMacroInvocationWithYieldingInvocations`, whose regex rewrites every `…Macro` not immediately followed
by `(` into a `yield from`. (So the assertion sink is reachable only from inside a toolkit `@assert…` method, never the source.)

**4. Every press a test means for a widget is VERIFIED — aim by meaning, and say what a press must meet.** A
geometry change (a taller strip, a bigger font, a wider padding) must break PIXELS, never DELIVERY: a click that
silently lands on something else changes the pixels, and a recapture would then bake the misdelivery in. So:
- Every verb that knows the WIDGET it aims at (`moveToAndClick` given a widget, every `…AtFractionOf` verb,
  the slot, title, list, handle and resize verbs, and everything built on them — menu rows, `openMenuOf`,
  `closeWindow`, …) runs its gesture inside `_aimingAt`; the first press it queues goes through `_queuePress`,
  which puts an `AimCheckInputEvent` right in front of it. That check drains immediately BEFORE the press, so it
  reads the world the press meets (`verifyPressLanding`): the press must land on the widget or on something
  inside it, or the test fails with **"AIM MISSED"** (recorded like a failed assertion, so the macro runs on).
  A finger press is judged as the finger meets it: its own arrival fattens a thin scroll indicator before it
  presses, which `_widgetAPressMeets` accounts for by asking the host what part of a bar the arrival meets there
  (`ScrollIndicatorHostWdgt.barPartMetOnArrivalAt`, which maps the point into the host's own plane, so a tilted
  host answers for its bars' true footprint).
  One aim is refused outright, at queue time, before anything is queued: an aim at a widget a pop-up's rows CLIP —
  one that does not show WHOLE, a row past or across the fold of an over-tall menu, which the locators find in the tree
  — throws **"MENU ROW OUT OF VIEW"** (`_refuseAnAimAtAClippedMenuRow`, the first line of `_aimingAt`), naming the row
  and how far past which edge of the shown rows it reaches. WHOLE is the rule a list row is held to too
  (`assertListItemInView`): a person's press is aimed at the row's centre, and a clipped row shows only part of itself —
  a row wholly past the fold, not its centre at all. Nothing scrolls a menu behind the macro's back: the step brings the
  row into view first, `bringMenuRowIntoView_InputEvents_Macro row`, as a person scrolls to it (handed no row, it
  throws MENU ROW MISSING).
  A wheel named for a SCROLLER (`wheelOn_InputEvents` on a widget that takes a scroll itself — under a mouse one
  answering `scrolledBy`, under a finger one claiming plain drags for scrolling) must also start a scroll the
  dispatch hands to THAT widget: the check asks the dispatch's own decision (`_scrollTakerAbove` →
  `ActivePointerWdgt.wheelTakerAbove` for a notch, the innermost `scrolledBy` above what the press meets;
  `ViewportWdgt.strokeScrollPaneFor` for a finger's drag, the pane the direction latch gives the stroke's
  direction), so landing on a scroller nested inside the named one — a menu's rows, a document in a stack — or
  a finger drag the latch hands to a pane around it is AIM MISSED. Neither follows the wheel's at-edge
  escalation, so aim a wheel where the named pane takes it outright.
- A press aimed at a raw Point is checked only when the macro DECLARES what it must meet, on the line before:
  `@pressMustLandOn widget`. Use it for a literal or computed aim, and for a deliberate click-THROUGH (aim at a
  pointer-transparent widget — a caret, a rounded corner — and name what lies behind). It overrides a verb's own
  target for that one press.
- The literal kinds that are legitimate say so: `@clickOnDesktopAt_InputEvents point, button` (the press must
  meet bare desktop — the world is its declared receiver; the desktop takes marks, so a LEFT click there with a
  paint tool in reach fails by name, `CLICK LAYS A STROKE`, before anything is queued: a click away from everything
  is a click with an empty hand, and a stroke is a stroke verb's) and `@dropCarriedWidgetAt_InputEvents point` (the drop
  of what the hand carries: any receiver is a placement, so it is deliberately unchecked; follow a drop INTO a
  container with a value assertion that it landed there).
- Aim BY MEANING wherever a verb exists: a window by its title strip (`dragWindowByTitleTo/By_InputEvents`,
  `dwellDragWindowByTitleToEmbed_InputEvents_Macro`, `titleGrabPoint`), its content (`contentPointOf`), its
  extent (`resizeWindowBy/To_InputEvents`, `resizeWidgetBy_InputEvents`), text by SLOT
  (`clickOnTextSlot_InputEvents` and the double/triple/shift twins — name the slot from the text's content and
  assert the caret or selection it produces), list rows by their label (`clickOnListItem_InputEvents`), an
  auto-scroll band (`autoScrollBandPointOf`). A fraction into text, a fraction of a title strip, an offset from a
  widget's edge into its chrome are exactly the aims a redesign moves.
`Fizzygum-tests/scripts/aim-census.js` measures what is left (a census, not a gate — the runtime check is the gate). Its own
tables, which classify every verb here, ARE held to this directory on every build (`--tables-only`): a verb deleted or
renamed here must leave its row there in the same change.

## Playback speed (one global level — tests say NOTHING about it)

A single global level — **`MacroToolkit.currentSpeed()` ∈ `{normal, fast, fastest}`**, resolved lazily against
`@defaultSpeed` — controls how fast the event generators
play. It is set once at boot from **`?speed=`** (parsed in `src/boot/globalFunctions.coffee` alongside `?dpr`/`?intro`;
the rendering backend is NOT a query param — it is baked into the entry page at build time):
a browser run defaults to **`normal`** (watchable); the headless runner requests **`fastest`**. `fastest` alone
brings a single-process full-suite sweep from ~33 min to ~15 min; the headless runner then ALSO drops the per-test
intro slide (`?intro=0`, ~−2.5 s/test) and the per-test fixed image-load wait (AutomatorLoader now proceeds on the
reference scripts' onload, ~−1 s/test) → ~5 min single-process, and shards across parallel browsers
(`scripts/run-all-headless.js` → ~1 min). `?intro` is ORTHOGONAL to speed (speed compresses the gestures; intro
drops the human-only preamble).
There is **no per-test speed metadata** — the old `supportsTurboPlayback` /
`requiresSlowPlayback` / `skipInbetweenMouseMoves` flags and the turbo/force-slow plumbing were removed; references
are **speed-INVARIANT** (the SAME committed images pass at all three levels), so they are captured once (at fastest).

Two independent axes the generators honour (`MacroToolkit.spanFactor` + the single push chokepoint `queueInputEvent`):
- **SPAN** = each gesture's time-offsets × `spanFactor` → wall-clock speed (the only real lever; events drain over
  ~their timestamp span of real wall-clock: the drain's due time, `WorldWdgt.inputClockNow`, runs with real time
  between a macro's steps). `normal` = 1.0 (byte-identical to the old timing), `fast` ≈ 0.3, `fastest` ≈ 0.03.
- **COUNT** = events-per-millisecond → path sampling. **Deliberately NOT thinned**: it stays full at every level, so
  a gesture emits the SAME deduped pixel path (and final pixel) at every speed — only the timestamps move.

**Non-scaled timings (the real-time SETTLE channel) live OUTSIDE the span axis** — never scaled, so a settle keeps
its real duration at every speed: a numeric **`yield N`** in a macro waits at least N ms of REAL wall-clock (the pump
accrues real cycle deltas) AND advances the macro's event time by exactly N, and `readyForMacroScreenshot` waits for
atlas/momentum/toggle-knob settle. Use `yield N` for a load-bearing real-time settle (hold a drag in an auto-scroll edge
band until the framework's `Date.now` timer clamps; wait for a hover bubble) and for a hold the test means (`yield 600`
past the drag-embed dwell). Use the verb's gesture `milliseconds` (scaled) for cosmetic gesture duration; a DRAG's
`milliseconds` say only how finely its path is sampled, since a drag plays in one span at every speed (below).

**THE MACRO INPUT CLOCK: an event's time is the macro's SCHEDULE, never how long its waits took.** Every event a step
queues is stamped from the step's time, `@stepTimeNow()` (every verb's default `startTime`; a macro source stamps an
explicit time from it too, `t = @stepTimeNow() + 50`): a `yield N` moves it on by exactly N, a drain, a screenshot or a
bare `yield` by nothing, and each step stands `MacroToolkit.stepGapMs` (16) past every event queued before it. So a
hold an event-time recognizer measures across two steps (the drag-embed dwell, a finger's press-and-hold) is what the
macro wrote, under any load — a carry, a drain, a screenshot and a release hold 16 ms. The clock starts at a fixed
epoch at the pump's first tick and ends with the macro, once its queue has drained; a wall-clock stamp is refused by
name (`WALL_CLOCK_STAMP`: at the chokepoint, and by the build's macro-source gate). The design, its measurements and
the alternatives it rejects: `docs/archive/macro-input-clock-plan.md`.

**A drag plays in ONE span at every speed** (`@dragFloorMs` of real time, its sample count the asked span's; the
verbs apply it, tests need do nothing), under both pointers: long enough that a per-frame sampler (`ViewportWdgt`
scroll-on-drag; drag-enter/leave) sees several frames at `fastest`, and short enough that the creeping end of its
eased path is never a rest the drag-embed dwell arms on at `normal` (a window's plain drag would nest or dock at
that speed alone). A test that carries a window by a move of its own (`pickUp()`, then a buttonless move) and looks
at it before the drop writes a sweep shorter than one segment of the charging ring (`dwellToArmMs /
dwellRingSteps`), so the ring is empty at every speed. A single click floors its down→up HOLD
(`@clickHoldFloorMs`) so a held-button frame is sampled (a slider track-click's hover resolves on it).
Multi-click recognition is purely proximity + the hand's 300ms EVENT-TIME window: each click candidate is
forgotten when the next click's `event.time` is > the window past it (deterministic — `ActivePointerWdgt`
keys off `WorldWdgt.timeOfEventBeingProcessed`, NOT a wall-clock `setTimeout` that can fire late under
heavy-cycle load). A non-scaled minimum gap between distinct same-spot click gestures (`MacroToolkit`,
> the window) keeps separate gestures from folding; a gesture's own ~120ms-spaced clicks (< the window) fold.

## Pointer kind (mouse vs finger — a second global axis, tests say NOTHING about it)

A second global axis beside speed: **`MacroToolkit.currentPointerKind()`** ∈ `{mouse, finger}`,
resolved LAZILY against `@defaultPointerKind` ("mouse") from `window.FIZZYGUM_POINTER_KIND` — set
once at boot from **`?pointer=`** (`src/boot/globalFunctions.coffee`, the exact `?speed=`/`?dpr=`
pattern) — and read via `fingerMode()`. No macro source ever mentions it and no test declares it:
the same 300+ committed macros replay under either device unedited, because the kind changes only
the BODY a verb's L1/L2 primitives emit, never a verb's name or a test's source. A `'mouse'` run
is byte-identical to today; a `'finger'` run's pixels legitimately differ (no hover highlights,
hold menus where right-click menus were), so finger runs match references on their OWN directory
axis — see `../../../Fizzygum-tests/CLAUDE.md`.

The design rule every translated verb follows: **the verb's NAME states the user's intent, and the
translation preserves that intent, never the raw events** — a click becomes a tap (a click with keys
held, a tap with them held: a modifier is the keyboard's state, not the pointer's), a right-click
becomes a press-and-hold (the touch grammar's own context-menu trigger,
[`../../docs/architecture/input-and-gestures.md`](../../docs/architecture/input-and-gestures.md)),
a wheel becomes a drag over the part of the resolved pane that shows (delivered as successive swipes, each an even share
of what remains rather than the reach with a sliver left over, each latching
afresh, each queued once the one before it has drained and aimed at the pane as it shows then — a wheel's reach is
unlimited, a finger's is one pane wide), and a press-drag-release becomes a hold-then-drag
except where the calling verb already knows it presses CHROME (a handle, a slider, a scrollbar
thumb), which needs no hold on either device. A no-button move emits nothing under finger mode
UNLESS the hand already carries a payload, in which case it is the buttonless CARRY stream a
float-drag still needs to travel. Full catalogue of these rules + the touch L1 verbs
(`syntheticEventsTouchTap_InputEvents`/`…TouchHold…`/`…TouchDrag…`/`…TouchDragFromHeldPress…`) +
the finger witness tests: **`MACRO-PATTERNS.md`**'s "Touch and the finger run mode" section.

A test that cannot translate by MEANING (a wheel-mechanics test, a hover-assertion test) declares
itself mouse-only in its metadata (`pointerKinds: ["mouse"]` + a `mouseOnlyReason` string, read on
the `Fizzygum-tests` side) rather than silently failing under `--pointer=finger`.

## Drive mode (events vs script — a third global axis, held to the SAME pictures)

A third axis beside speed and pointer kind: **`MacroToolkit.currentDriveMode()`** ∈ `{events, script}`, resolved
LAZILY against `@defaultDriveMode` ("events") from `window.FIZZYGUM_DRIVE_MODE` — set once at boot from
**`?drive=`** (`src/boot/globalFunctions.coffee`); the runners take `--drive=script`.
"events" is every path the suite has always taken. "script" plays the same tests by PUBLIC METHOD wherever a step or
a verb has a script body: the screen driven by its widgets' own methods (a control's activation, a window's `moveTo`,
a key through the keyboard's funnel) instead of by the pointer, every test proving it still drives the same screen.
Unlike the pointer kind there is **ONE reference set**: a script body must leave the world its gesture leaves, and a
capture refuses `--drive=script`. That is also its limit: held to the gestures' pictures, script mode proves the
screen a script body leaves, not the product's scripting API at the level of intent (a method changed by a call, not
typed and saved) — that API has tests of its own, paired with none of these and judged by values, not pictures:
`SystemTest_script<Intent>`, tagged `scriptingApi` (the plan's Phase 9; the word's one meaning:
`../../docs/architecture/words.md`). The API is written in the code, not here: each call promised carries the line
`# scripting API` as the last line of its own comment, which `Class` keeps beside the member and reads by one method
(`Class.marksAScriptingApiCall`), a person sees a class's in the code browser's "scripting API" row
(`../../docs/architecture/method-categories.md` §1), and what follows names them by what they do; the `script` leg's
second step (`Fizzygum-tests/scripts/scripting-api-gate.js`) fails a marked call that no
`scriptingApi` test makes straight from its own macro, and a TWO-MODE step's script body (one beside an `events:` body)
that does its act through any method but a marked call or a toolkit verb (a verb's own script branch is the screen's:
a menu opened, a row chosen, a control activated), and holds the `scriptingApi` tests' own other calls (set-up, reads,
clean-up) to the API too, under a budget that only falls: a test whose CHECK the API cannot express (a size or a place
stated by a call, checked against the layout's own measures or records) lists the calls that check makes, with the
reason, in its metadata (`"scriptingApiInternals": {"reason": …, "calls": ["<Class>.<member>", …]}`), excused for it
alone, and a listed call it no longer makes fails; set-up and clean-up are never listed; in the gauntlet it then makes each marked call a no-op in turn, and one of the tests
making it must fail (`SCRIPTING_API_UNNOTICED`); a class with gestures of its own names its calls in its comment
(`Fizzygum/buildSystem/check-scripting-api-statements.js`). There a scripting-API call answers a promise of
what it opened, taken by `yield`: `world.parts.launchApp` the app's window, a widget's `inspect` / `spawnInspector` and
`menusHelper.openCodeBrowserAt` their browser, each rejecting with a `Refusal` what no person could open (a name that is
no app's, a class this build cannot have, a destroyed widget, a class or a category the code browser does not list);
a browser's `chooseMember` answers at once the inspector showing the
member; a window answers what its app works on, its workpiece (`workpiece()`: a sheet, a document, a drawing, a panel,
the widget a plain window was opened with; `../../docs/architecture/words.md`), never read as its `contents`, which is
a different kind of thing in each app and a removed widget once a Maker has rebuilt it; the tree is read by the world's
lists (`world.windows()`, `world.desktopWidgets()`, each widget seen through an island that turns it) and a widget's
`enclosingFrame`, `isAncestorOf` and `isOrphan`, never by a raw `.parent` or `.children`, which hold handles and carets
(the scripting-API gate holds a `scriptingApi` test to that); and anything loaded on demand is asked for by the classes a test means to use, `world.parts.whenAvailable
[names]`, which answers them once whatever parts they need are in (the class source text with them, where a part reads
it), and rejects with a `Refusal` the names this build can never provide. Code is changed by a call: `world.changeMethod className, name, source` awaits the code tools and answers the member
(its reference) as it now exists, and the code tools' steps (`MemberRef`, `CategoryRef`, `PackageRef`) answer what
they made — the member or category as it now exists (a copy, a renamed one), the class `addClassNamed` made; a
removal answers nothing and a rename onto its own name `false` — and THROW a `Refusal` where they
will not act, its words the bubble a person's gesture shows — a rejection of the call's promise, which a macro's `yield`
records as a failed assertion, so a test expecting one yields the promise's own `then` with both handlers, and a step
called directly is caught (`SystemTest_scriptCodeChangesByACall`). A copy and a load answer what they made in the
same shape: `widget.duplicate()` answers the copy (standing 10 px beside it on the desktop, where the menu's Duplicate
puts it), `world.loadWidget text, at: point` a promise of the widget placed, `world.loadWorld text` a promise that
resolves once the world is the file's, asking no confirm; each refuses by throwing a `Refusal` or rejecting with one —
a `SerializationError` (a save, a load or a copy that will not go) is a `Refusal` too
(`SystemTest_scriptLoadAndDuplicateAnswerTheirResult`). A text is edited with no caret: `text.replaceRange start, end,
newText` is typing over a selection (whole characters, its undo states, a caret on the text kept beside the text
around it, a numeric text's refusal thrown, and a text in view-mode content refused), answering the slot after the
new text; `text.editAt slot` answers the caret placed there, refused where no click puts a caret (view-mode content, a
text that takes no typing); a text area and a string field are set and read by `setText`/`getText` and `setValue`/`getValue`
(`SystemTest_scriptTextEditsWithNoCaret`). A sheet's cell is entered as typing and a key ending the edit enter it,
`sheet.enterSourceAndMove address, source, how` ("Enter", "Shift+Enter", "Tab", "Shift+Tab", or none: the selection
moved as that key moves it), refused in view mode as typing is, and read back by `sourceAt` (what it says) and
`valueAt` (what a reference to it reads, as of the last dataflow drain: read it after a yield)
(`SystemTest_scriptSheetEntryAndReaders`), and set in the style the sheet toolbar's tools set by
`sheet.setCellStyle address, style` (bold, italic, fontName, fontSize, align, fill, decimals; a value no cell is set
in refused in words), read back as stated by `cellStyleAt` (`SystemTest_scriptCellStyleStatedByACall`); a text set
in the style the text toolbar's tools set by `setBold`, `setItalic`, `setFontName`, `setFontSize` and the three
aligns, read back by `drawsBold`, `drawsItalic`, `currentFontName`, `currentFontSize` and
`currentHorizontalAlignment`, and a widget standing in a document's column aligned in it by `alignInStack`, read
back by `alignmentInStack` (`SystemTest_scriptTextStyleStatedByACall`); a controller is wired to a pin named by the label the "Connect to" menu shows,
`controller.wiring().wirePinTo target, label`, answering the wire (its `WireSpec`), refused where that menu would offer no
such row (`SystemTest_scriptWirePinByItsLabel`). An inspector browser's split is stated by a call, a column's width by
`column.setStatedSize width` and the strip of lists' height by `browser.viewport.setStatedSize height`, through the
clamp a drag on their divider states by (`InspectorDividerWdgt.statableSize`: whole px, never below the cell's least,
never above the most its browser leaves it), answering the size stated
(`SystemTest_scriptSplitSizesStatedByACall`). A place a program states is kept: `moveTo`, `setExtent`, `setBounds`,
`setWidth` and `setHeight` re-record a widget's place where its holder keeps proportional records (the desktop, a
stretch panel), as the end of a handle's drag does, so the holder's next reflow scales that place instead of the one
before the call (`Widget._reRecordStatedPlace`; `SystemTest_scriptPlaceStatedIsKept`). What a name names in code is
a query, `PackagesRef.codeNamed text` (each class or member named, `{className, packageName, memberName}`; the query
a code text's Find in code asks before it opens anything; a text that is no name an Error)
(`SystemTest_scriptCodeNamedAsAQuery`). The bin and the shelf are data: `world.binContents()` / `shelfContents()`
(the pending storage sort run first; a turned widget listed as itself, as the desktop's lists list it),
`widget.restoreFromStorage at: aPoint` (a window's content brings its window; a turned widget comes back turned, and
is answered as itself),
`world.openBin()` (the call the bin's icon makes) and `window.closeWindow saveAs: aName` (the bar's close, the save
prompt answered by the program, answering the shortcut it leaves on the desktop; `FrameWdgt.asksToBeSavedAtClose`
says whether it asks)
(`SystemTest_scriptBinAndShelfByData`). The desktop's windows are data too, `world.windows()` (the front one
first) and `world.windowTitled title`, and so is a drawing: its `clear color` (one undoable step, refused in view
mode), `setDrawingExtent extent` (a `Refusal` for a size it cannot take) — each answering nothing, its step undo's to
take back — and `drawingPixels()` (the whole drawing, at
drawing pixels) (`SystemTest_scriptWindowsAndADrawingByData`). A widget is nested by a call, `container.embed
widget, at: aPoint` (the figure's top-left in the container's plane; with none, where it shows), as a person's drop
nests it (a window's content, a stack's slot, a sheet's cell, a turned container keeping its look), with no dwell
and no focus moved, answering the widget that landed (never the island a turned container wraps it in), a
`Refusal` where no drop would land it (`SystemTest_scriptNestByData`); it is a program's one
way to put a widget anywhere, the desktop included (`world.embed widget`), and where the holder keeps records it
records the place at once, as a drop does (`SystemTest_scriptPlaceStatedIsKept`). The design and the conversion's phases: [`docs/archive/two-mode-tests-plan.md`](../../docs/archive/two-mode-tests-plan.md).

- **A test's step: `step_Macro what, bodies`** (L3). `bodies` holds `events: ->` (the intent by gesture), `script: ->`
  (by public method), or one of them and `why:` — the reason the other mode cannot do it, refused by name otherwise
  (STEP WITHOUT WHY; STEP WITHOUT A BODY). The mode's body runs, else the only one. The queue drains before the body
  and after it; a body returns what the step hands on (`[sheet] = step_Macro …`), and a body that yields is a
  generator, run through — so a body calls an L3 verb by its bare name as any macro does (the engine's rewrite reaches
  inside it and makes it a generator): `openApp_InputEvents_Macro "SpreadsheetApp"` in an events body, a shared
  fixture verb in a script body. A step whose gesture IS the test's subject (what a drag on a window's content does,
  what a press outside a pinned menu leaves) keeps it, `why:` naming that subject; a FIXTURE no menu builds is a step
  with a script body alone, `why:` saying so. A pointer rest between steps (`@syntheticEventsMouseMove_InputEvents`)
  stays outside any step: it is no act, and both modes take it. So does a rest long enough for a tooltip
  (`@restPointer_InputEvents`, a move in place, as the pointer is, stamped past `toolTipDelayMs`; a finger off the
  glass queues nothing, resting nowhere): a tooltip is in a picture only where the test rests the pointer for one.
- **The four rules** that hold the pictures (each learned from a failure in the plan's prototype): a script body
  leaves everything visible its gesture leaves, values and UI state alike (Enter in a sheet moves the selection down);
  the pointer RESTS where the hand would, a buttonless move, since hover looks are in the pictures and a later rest
  earns the tooltip of what stands under it; a
  script action that runs inside a verb runs in the input QUEUE, behind the pointer's arrival, so what opens "at the
  hand" opens in the same place; and a press's AMBIENT effects (it closes open pop-ups, ends a text edit, keeps a
  grabbed pop-up, makes the pressed window the active one) are reproduced by the script body, or the step keeps its
  gesture and says why.
- **A verb can carry a script branch too** — the same intent by public method, taken in script mode wherever the
  verb is called outside a kept gesture (`_drivesByScript`), so every test that calls it converts at once. A click by
  script, `_clickByScript target, setBy, act`: the pointer comes to rest where the gesture's press lands, then ONE
  queued action does what the click does there, through the pointer's own methods — the press's effects
  (`_whatAPressDoesAt`: the place the press was made noted, `ActivePointerWdgt.notePressMadeAt`, so the resting
  pointer tells what comes under it of no hover move, as after its own click; the tooltip gone and its stay spent
  (`ActivePointerWdgt.spendToolTipStay`), unused handles put away, an edit elsewhere ended, menus it lands outside of closed) and its climb's raise, the release's
  (`_whatAReleaseDoesFirst`: the tooltip's stay spent, the fresh pop-ups no longer fresh; then the focus the click names,
  `ActivePointerWdgt.focusAsAClickOn`, the same funnel the release, a drop and a hold use), then `act`, then the menus
  the click leaves put away (`cleanupMenuWdgts`). The action consumes the aim the verb set (or a `pressMustLandOn`),
  its check queued right before it, so a script click is verified like a press. It serves the clicks whose press
  climb only raises:
  - a window's chrome (`closeWindow`, `collapseOrUncollapseWindow`: act = the frame's own `closeButtonInBarPressed`
    / `(un)collapseButtonInBarPressed`);
  - every CONTROL — a button, a toggle, a menu's or a list's row, a pop-up's title — through
    `clickOnControl_InputEvents control` (L2; `_clickOnAControl`, act = the click handed to what the press meets,
    `activated`, climbing as the release's does), which the verbs on controls call
    (`moveToItemOf{Menu,TopMenu}AndClick`, `moveToRowOf{Menu,TopMenu}StandingForAndClick`, `clickMenuHeaderToPin`,
    `clickPromptButton`, `clickViewToggle`, `clickListVerb`, `findByName`'s Find…, `answerFindMenu`'s row, `openApp`'s
    tile; `clickOnListItem` and
    `clickOnSaveButtonFromTopInspector` share its script branch beside their own gestures);
  - every RIGHT click, whatever it presses: `moveToAndClick` with the right button (`openMenuOf`, `openOwnMenuOf`,
    `openOwnMenuAtFractionOf`, a test's own) plays as `_rightClickByScript` — `secondary: true`, since a secondary
    press makes no climb and nothing rises; act = `contextMenuRequested` on what the press meets, the release's own
    dispatch, which builds the menu and opens it at the hand;
  - a plain LEFT click (`moveToAndClick`, and the fraction verbs riding it) whose press only RAISES
    (`_aPressOnlyRaisesAt`: the hand carries nothing, and every receiver its climb reaches below the world — as the
    pointer's arrival meets them, a thin bar fattened — keeps `Widget.pressBegan` and declares no press ending, or
    has one of the three presses that leave a click nothing, `_aPressLeavesNothingForAClick`: a scroll pane's, a
    toolbar's among them, while no glide runs on it — a click is a stroke that never travels —, the inspector's
    strip's, whose press's ending rests only a stroke that moved it and comes before the click, and a row's, which
    hides its list's shown selection only while it lasts; a text has no press of its own): the activation of what it
    presses, as a control's (`_clickOnAControl`). So are a
    double or a triple click whose clicks hold the same keys (`doubleClickAtFractionOf`, `tripleClickAtFractionOf`,
    `multiClickOnHolding`) and a Cmd-click (`cmdClickOn`) there: the clicks handed to what the press meets with
    their keys (`clicks:`, `keys:`), except a Cmd click of several, which keeps its gesture — a click that acts with
    Cmd held consumes its gesture's later clicks by the hand's own record of it, which no public method reads. A
    click on a PALETTE is its pick, by the palette's own funnel: the click by script whose press, in place of the raise
    (`pressDoes:` — a palette's press stops the climb), is `PaletteWdgt.pickColorAt` at the pointer. A press on a
    SURFACE with a tool in its reach (a drawing, the desktop, a plain panel, a Maker's page being edited) is that
    tool's stroke, which the hand lays: a test says so with
    `strokeOnDrawing` (a press-drag-release; under a finger a plain touch drag, the hand arming a stroke's press at
    once) or `clickOnDrawing` (a left click, a stroke of one point; another button is `moveToAndClick`'s
    own), and under a mouse each plays as the stroke by script, `_strokeByScript`: the pointer comes to rest where the
    gesture leaves it (the release point, off the place the press is noted at, so a tool's preview stands there
    after, as the gesture's does), then one action does the press's effects and the surface's raise, lays the stroke
    by the general call (`strokeThrough`, asked of the tool class in reach) through the surface's plane points the gesture's events hand the stroke (the press point,
    each point of the drag's own sampled path, `_sampleMovePath` with the primitive's count, the release point last),
    then the release's effects, the focus the stroke's release names, and the menus it leaves put away (a stroke's
    release is no click: nothing is `activated`). It waits as the press waits where the pending stamp it commits
    holds cold text, and it lays a stroke only where the world says the gesture is one a call lays
    (`_surfaceAStrokeLaysOn`: the hand's own climb, `ActivePointerWdgt.strokeHostOf`, finds the same surface with a
    tool in its reach from what the press meets and from what every later point meets), asked as the verb is called
    and again as the action runs, a change between the two failing by name; any other press, and a stroke whose
    points leave its surface (the pointer walking over what stands off it, which hears it come and go), keeps its
    gesture, with that reason, and so does a finger. Any other click whose
    press does something of its own (a slider's track, a drop) plays its gesture, unconverted, for its test to say
    what it means by a step.
  A wheel (`wheelOn`, and so every verb that brings a row, a column or a menu row into view by one) is the scroll the
  notch makes, `_wheelByScript`: the pointer comes to rest where the notch would, then the action hands the delta to
  the scroller the dispatch picks there (`ActivePointerWdgt.wheelTakerAbove` over what the pointer meets) by its
  public `scrolledBy`, which escalates at its travel limit as it does for a notch; the aim, a scroller's own included,
  is checked at the point as the notch's is. A resize by a corner grip (`resizeWindowBy`/`To`, `resizeWidgetBy`;
  `_resizeByGrip`) is the press's effects and the grip's raise of its target, then the extent the grip's drag asks
  (`HandleWdgt.extentMyDragAsksOfMyTarget`, a frame's floor) by the target's public `setExtent`, between the drag's
  beginning (`HandleWdgt.noteDragOfMyTargetBegins`, where the target stands) and its end (`endOfNonFloatDrag`, the
  target's proportions re-recorded and its surface told of the step), and the release's focus where it lands on the grip; a
  halo's resize or move handle dragged (`dragResizeMoveHandleTo`; `_dragHandleByScript`, the grip's branch too) is
  the same, what the handle's drag asks of its target for the displacement in the handle's plane set by the
  target's public `setExtent`, `moveTo`, `setWidth` or `setHeight` (a rotation by the halo's handle turns by the
  pointer's angle, read in the screen plane, which no public method takes: it keeps its gesture, with that reason). A slider's button dragged (`dragSliderButtonToFraction`; `_slideByScript`) is the button raised, then slid by the
  pointer's travel in its plane by its public `slideTo` — each step of its drag —, then the drag's end
  (`endOfNonFloatDrag`), which puts the button on its value's own spot, as every drag of it ends. A
  scroll bar's thumb that a verb drags to bring a row into view (`bringListItemInView`'s reach,
  `nudgeListTowardItem`; `_dragSliderButtonFromTo`) is the same slide. A drag on an inspector's divider or its tab
  (`dragSplitControlBy`; `_splitByScript`) is the press's effects and the control's raise, then the size the drag
  states for its travel — the control's own solve, `sizeADragStates`, its anchor taken at the press — stated by the
  cell's public `setStatedSize`, and, where the release lands on the widget the press met, the focus
  its click names and the click (a split's control is owed nothing at its drag's end: the cursor it declares is the
  hand's to show, from where the pointer rests).
  A drag by the strip (`dragWindowByTitleBy`/`To`, `_dragWindowByScript`) adds the pick-up's effects — the edit in
  progress ends (`ActivePointerWdgt.grab`), a transient pop-up picked up stays — and moves the frame by `moveTo`;
  its release, a drop's, puts no menu away. A float-drag (`dragWidgetTo`, `_carryByScript`) is the gesture's
  moments, each where the gesture has it: the pointer at rest on the press point, then on to where the drag's lift
  begins (`_whereTheDragLifts`: the first point of the drag's own sampled path that has travelled the hand's
  `ActivePointerWdgt.travelBeforeALiftOf` — a creator's product comes onto the hand centred there, kept on the
  desktop, so the place is in the picture); one action that lifts there — the press's effects, the raise, and
  `ActivePointerWdgt.liftAsADragLifts` (a template's copy, a switcheroo's stand-in, an island's figure), carried by
  the point the press went down on; a buttonless carry to the drop point; and a second action, the release's effects
  and the hand's `drop`, which WAITS as a release waits where landing would stamp text whose letters are not in yet.
  It keeps its gesture where a drag would not lift: a stroke that never travels that far (a click), a press on what
  no float-drag lifts (a non-float drag), a world with events still queued. The press that drops what the hand
  carries (`dropCarriedWidgetAt`, `_dropByScript`) is the carry to the point, then the press's action: the tooltip's stay is spent, the
  hand's `drop` — waiting as that press waits for cold letters —, and a click's hold later the release's, its effects
  (what the drop put under the pointer hovered between them, as the gesture's floored hold leaves a frame); where the pointer already
  rests, after a linger (`dropCarriedWidgetHere`), the same action with no walk, and after a hold the test times in the
  carry's own step (`dropAfterHoldingStill holdMs`), that action standing the hold after the carry's last event. A dwell-embed
  (`dwellDragWindowByGrabToEmbed`, and the title-strip verb riding it) is the carry by script with its drop
  standing the linger's 600 ms later in event time (`dwellEmbed_InputEvents`): the hand reads its dwell from event
  times and its `drop` runs the dwell once more, so the drop arms it and nests the window, as the release does; under
  a finger, and where the press lifts nothing, it keeps its gesture, each with its reason (a kept gesture that yields
  is kept while it runs: `_keepingTheGesture` answers a generator). A left click on bare desktop
  (`clickOnDesktopAt`) is the click by script aimed at the world (`_clickOnAControl`, at the spot): the world's own
  activation does nothing, so it is the press's and the release's effects alone. A click on a text's slot
  (`clickOnTextSlot` and its double, triple and Shift twins; `clickOnCodeBoxFromTopInspectorAtCodeString`, into a
  member editor's code) is the click handed to what the press meets
  (`_clickOnAControl` with `clicks:` and `shiftKey:`): the text's own `activated`, then `doubleActivated` or
  `tripleActivated` to the first widget up the chain that takes it, as the hand's dispatch sends them — a text has
  no press of its own (a drag from the press may select in it, which a click never is), so the press itself only
  raises. A KEY goes down through the keyboard's own funnel, `WorldWdgt.pressKey` (the one a keydown event takes:
  to the live caret, else to the editor focus where it takes keys, else to the world's own verbs, the undo chords
  and Delete and the arrows on the selected item): a typed string is ONE action pressing each
  character's key in turn (Shift first where the events hold it), a combination or a special key one action
  pressing it — so what each keystroke does (the character inserted, the target told, the scroll following the
  caret) is done as the keystroke does it, to whatever takes typing then; a key's release changes nothing and is not
  sent, but F2's opens the test menu, so F2 keeps its gesture. Keys are the keyboard's, whatever the pointer: they
  convert under a finger too. A cut and a paste (`cutSelection`, `pasteText`) are one action each through the
  caret's own funnel, the one their events take (`CaretWdgt.processCut`, `processPaste`); a copy queues nothing, its
  event changing nothing in the world (the browser's clipboard is written as the browser's event is read). A key a
  rule reads by its physical CODE (a PC's AltGr character, a chord on a non-Latin layout, a digit with no Shift before
  it) goes the same way, `syntheticEventsKeystrokeWithCode_InputEvents key, code, keysHeld`. A verb
  KEEPS its gesture, counted as kept with its reason
  (`_keepingTheGesture`), where no call does what the gesture does: a window dragged out of a container (that ejects
  it), and, under a finger, a click on a control or a right click (a finger places the hand only by touching, and
  what they open may stand at the hand) and a drag on an inspector's divider or its tab (`dragSplitControlBy`, for
  that first reason).
- **The account, and its gate.** In script mode every ACT a test queues is counted at the one funnel every event a
  macro queues goes through (`_queueInputEvent` → `_noteActQueued`), by the event's own answer
  (`InputEvent.asAnAct`: a press, a wheel notch, a key going down, a cut, a copy, a paste; a move or a release is no
  act — a buttonless move is the pointer coming to rest, the rest belong to their press): KEPT when queued while a
  gesture is kept (a step running its events body, a verb keeping its gesture — a translated wheel's later swipes
  keep the reason its first one had), UNCONVERTED otherwise; a verb's script branch counts the call it queues as an
  ACTION. The harness prints one `DRIVE_ACCOUNT <test> …` line per test (`driveAccountSummary`; summed by
  `Fizzygum-tests/scripts/drive-census.js <log>`), and FAILS a test with an unconverted act by a gate token,
  `DRIVE_UNCONVERTED <test>: …`, naming the first (`driveUnconvertedSummary`: which act of the test, what it was, the
  step it came in or after). A gesture kept without a reason is refused by name (`KEPT GESTURE WITHOUT WHY`, beside a
  step's STEP WITHOUT WHY). The `script` leg of `fg presuite` and the gauntlet runs the suite so.

## The verb library (index)

Full signatures + behaviour are the **doc-comments in `MacroToolkit.coffee`**; usage patterns are in
**`MACRO-PATTERNS.md`** (a test's STEPS among them: "Steps"). Which of these verbs play by public method in script
mode, and which keep their gesture there and why, is "Drive mode" above. The families:

- **L1 primitives** (`syntheticEvents…_InputEvents`): `MouseMove`, `MouseClickHolding keysHeld`,
  `MouseMovePressDragRelease`, `MouseMoveWhileDragging`, `MouseDown`, `MouseUp`, `PointerCancel`, `Wheel`,
  `ConsecutiveLeftClicks`, `StringKeys`,
  `ShortcutsAndSpecialKeys` ("Shift+ArrowRight" | "Meta+a" | "Enter" | …), `KeystrokeWithCode key, code, keysHeld` (one
  keystroke with the physical code a rule reads: "KeyQ", "Digit1"); plus `repeatSpecialKey`, `moveToAndMouseDown`.
  `MouseClickHolding` is the ONE modifier click: the toolkit's own left click (`_syntheticEventsMouseClick_InputEvents`,
  private: a plain click is said by meaning, rule 4 — guarded, its hold floored) with the keys
  `keysHeld` names held through its press and its release ("Shift", "Meta", "Shift+Meta"), a TAP with them held
  under a finger, since a modifier is the keyboard's, whatever the pointer. `MouseDown` and `MouseUp` take the same
  `keysHeld` (default `""`, none); `ConsecutiveLeftClicks` takes `keysOfEachClick`, the keys CLICK BY CLICK (default
  `[]`, none held; an entry it lacks holds none): `["Meta", "Meta"]` Cmd held through both clicks of a double,
  `["Meta", ""]` and `["", "Meta"]` the key let go of, or pressed, between them. ONE reader turns the names into the
  four flags an event carries, `_keysHeldNamed`, for these and for the key names before a combination's key: "Shift",
  "Ctrl" (or "Control"), "Alt", "Meta" (or "Cmd"), "+"-joined, each looked up among its table's OWN names
  (`MacroToolkit.modifierFlagsByName`); a name that is no modifier THROWS, naming it ("constructor" and "toString"
  among them).
  The four **touch primitives** — `TouchTap`, `TouchHold` (`alsoRelease:`), `TouchDrag`,
  `TouchDragFromHeldPress` — are the finger's own gestures, used directly by finger witness tests
  and composed by finger-mode translation inside the mouse-named verbs above (see "Pointer kind" above).
  ⚠ `PointerCancel` is the odd one out: every other primitive replays something a USER does, while a cancel
  is the BROWSER confiscating the stroke (a system gesture, palm rejection, the tab going away). The hand
  aborts on it — no click, no menu dismissal, a carried payload landed on the world — so it is the verb for
  testing what a half-finished gesture leaves behind (`ActivePointerWdgt.processPointerCancel`).
- **L2 locators**: `findWidgetByTextDescription([desc,occ,total])` (the recorded-identity bridge — wraps
  `world.getWidgetViaTextLabel`), `findTopWidgetByClassNameOrClass`, `pointAtFractionOf`, `getMostRecentlyOpenedMenu`,
  `getTextMenuItemFromMenu` (a row by its EXACT label; it throws a named error on no row or several) and its query twin
  `getTextMenuItemsFromMenu` (every such row, in order; never throws), `rowOfMenuStandingFor menu, widget` (a row that NAMES a widget —
  a hierarchy menu's, a chooser's, a wire's — found by that widget, `MenuItemWdgt.representedWidget`; it throws a named
  error on no row or several) and its query twin `rowsOfMenuStandingFor` (every such row, in order; never throws, so a
  step can ask whether a menu offers a widget at all) — all four answer rows WHERE THEY ARE and scroll nothing, so a row
  past the fold of an over-tall menu is answered past the fold, and a step brings it into view before pressing it
  (`bringMenuRowIntoView`, L3; a press at it otherwise throws MENU ROW OUT OF VIEW, rule 4); plus the SCREEN-family pair for widgets on any MAPPED
  plane — inside an affine island OR a resident of a SCROLLED pane (paint-time scroll: a plane's widgets
  never move when it scrolls, so their plane-local geometry sits offset-pixels away from the pixels) —
  `screenPointAtFractionOf` and its action twin `moveToAndClickAtScreenFractionOf_InputEvents` (the plane-local
  `pointAtFractionOf` would aim at the un-mapped box). ⚠ AIMING vs VALUES: map only what feeds an input
  event (`localPointToScreen`/`screenPointAtFractionOf` at the aim site); `pointAtFractionOf` stays a
  plane-local VALUE by contract — macros consume it in plane arithmetic, and mapping it wholesale broke
  a caret-slot test (the arc's falsified shape). And `sliderButtonPressPoint slider[, preferred]` — the
  screen point where a press TAKES a slider's button, which every thumb-pressing verb aims through: a
  thin scroll indicator's thumb is not where a press meets it (the pointer's arrival fattens the bar
  first), so its box is asked of `ScrollIndicatorHostWdgt.buttonScreenBoxOnArrival`; a plain slider's centre is
  checked with the product's hit test. The caller's own point is kept whenever a press there already
  takes the button, so no working aim moves. The same keep-the-working-point idiom answers the other
  meaning locators: `titleGrabPoint frame[, preferred]` (where a press takes hold of a window by its title
  strip — the title or the strip background, never a button — answering `{point, piece}`), `contentPointOf
  frame`, `pressPointOf widget` (where a press meets the widget: its centre, or its first exposed point
  when something covers that — a sheet's corner cell under its window's grip), `textSlotScreenPoint text, slot` (where a press picks exactly that caret slot, checked with the
  text's own `slotAt`), `autoScrollBandPointOf viewport, side, depth`, `screenTopLeftOf widget`.
- **L2 actions**: clicks (`moveToAndClick`, `clickOnControl` — a left click on a control, a button, a toggle or a
  row, by its activation in script mode (Drive mode above) —, `moveToAndClickAtFractionOf`, `doubleClickAtFractionOf`,
  `tripleClickAtFractionOf`, `clickOnDesktopAt` — bare desktop, verified; `dropCarriedWidgetAt` — the drop of what
  the hand carries, `dropCarriedWidgetHere` where the pointer rests, `dropAfterHoldingStill holdMs` after the explicit
  hold, its press exactly holdMs of EVENT time after the queue's last event, in the carry's own step); text by slot (`clickOnTextSlot`, `doubleClickOnTextSlot`, `tripleClickOnTextSlot`,
  `shiftClickOnTextSlot`); a Cmd-click (`cmdClickOn widget` — a move to the widget's centre, then ONE left click with
  Meta held, `MouseClickHolding "Meta"`, a Cmd-tap under a finger, its press verified on the widget) and its
  many-click twin, `multiClickOnHolding positionOrWidget, keysOfEachClick` — ONE gesture of as many clicks as entries,
  each with its own keys held (`ConsecutiveLeftClicks`' words: `["Meta", "Meta"]` a Cmd-DOUBLE-click), spaced as the
  double-click verbs space theirs so the hand folds them into one double or triple click; aimed at a widget's centre
  (its first press verified on it) or at a screen point (a part of a widget its centre does not stand in, the first
  press checked against the `pressMustLandOn` declared before it), its later presses pressing the same spot, whatever
  stands there by then, unchecked: the inspector entry below); the aim declaration `pressMustLandOn widget` (rule 4);
  `pressToCarry` — the press that
  starts carrying something away, continued by "left button" moves and a mouse-up (a mouse's `moveToAndMouseDown`; a
  finger's press-and-HOLD, since a plain finger drag over a scrolling pane SCROLLS it — use it whenever a split
  press-then-carry means "lift this"); drag/resize (`dragWidgetTo` — by the widget's centre, or `grabbedAt:` a
  fraction of it, a slider by its track, a part of a composite;
  `dragResizeMoveHandleTo`, `resizeWidgetBy`, `wheelOn`, `clickOnSliderTrackAtFraction`, `dragSliderButtonToFraction`);
  windows by meaning (`dragWindowByTitleTo` — its top-left to a point, `dragWindowByTitleBy`, `resizeWindowBy`,
  `resizeWindowTo`); menus (`openMenuOf`, `openOwnMenuOf` — the
  widget's OWN menu even where children cover its centre: it right-clicks a point where the widget itself is what a press
  hits, so "the panel's menu" is said by meaning rather than by a background fraction the next layout moves onto a child,
  `moveToItemOf{Menu,TopMenu}AndClick` — a row by its exact label, `moveToRowOf{Menu,TopMenu}StandingForAndClick` — a
  row by the widget it stands for, `clickMenuHeaderToPin`);
  a prompt's buttons (`clickPromptButton(prompt, label)`, `clickTopPromptButton(label)`: a prompt ends in a row of real
  buttons — [Close] [OK], or [Don't save] [Cancel] [OK] — that carry no `labelString`, so the row verbs cannot see them;
  the label is the button's face text, a missing label throws naming the labels the prompt has, and the press is verified
  like every widget-aimed press; an `inform` is a MENU, and its "OK" stays a row; so is a value's bubble ("Show
  selection", a slider's "Show value": `Widget._informOfValue`), its title kind "value", shown as it is);
  clipboard (`cutSelection`/`copySelection`/`pasteText`); window chrome (`closeWindow`, `collapseOrUncollapseWindow`;
  its resize is `resizeWindowBy`/`To` above); assertions (`assertValuesEqual` — the general expected-vs-found verb every non-pixel
  claim goes through, `assertTopMenuItemCount`, `assertTopMenuItemStrings` — both on a SHOWN menu only,
  `popUpIsShown menu` being the query they share,
  `assertHandleCountOn` — the resize/move-chrome count on a widget, for claims screenshots cannot see
  (stacked duplicate handles paint near-identically), `assertListItemInView` — a list's named row shows whole in
  its pane (recorded like a failed press check: the macro runs on), `assertMenuRowInView` — its menu twin, a row (or
  a prompt's button) shows whole in the rows its pop-up shows, `assertScreenshotsIdentical` — MANDATORY for every
  within-test byte-equality claim: call it right after the
  later shot with both full image names, earlier first). Menu READERS: `tickedRowLabelOfMenu` — the
  plain label of a menu's one ticked row, read from the rows' tick STATE (the tick is drawn, never
  typed into a label), so a test asserts what a ticked menu SHOWS by meaning; for the ticked-menu
  family (wallpapers, fonts, any row carrying a `MenuRowReflectionSpec`), where exactly one row is
  ticked and "which one" is the whole state. "This row leads on" is read off the ROW: its
  `opensSubmenu` flag, the one its drawn chevron shows — `(@rowOfMenuStandingFor menu, widget).opensSubmenu`
  for a row naming a widget, `(@getTextMenuItemFromMenu menu, "Attach").opensSubmenu` for a wording row —
  asserted through `assertValuesEqual`. All `…_InputEvents`.
- **L3 verbs** (generators, `…_InputEvents_Macro`): `takeScreenshot`, `openApp appClassName` (the app's tile put on the
  harness desktop by the call index.html's desktop makes, `AppLauncherWdgt.addToDesktop`, pressed once, verified, and
  taken away: an app opened as a person opens it; its script twin is `world.parts.launchApp appClassName`, which
  answers a promise of the window it opened, taken in a macro by `yield`),
  `clickMenuItemOfWidget`, `clickMenuItemOfWindow
  win, item` (its twin for a window, whose content answers a press on it: a right-click on its title, the hierarchy
  menu's row standing for the window, then its own row), `bringUpInspector`, `bringUpCodeBrowser widget` (its
  twin: the widget's menu's "Dev", then the Dev tools menu's "Code browser", each row brought into view and each press
  verified — a browser on the PACKAGES, whatever widget the menu opened on; the desktop's own menu has no "Dev" row,
  and in developer mode its own "Code browser" row runs the same action, `MenusHelper.openCodeBrowser`),
  `bringUpInspectorAndSelectListItem`, `bringInViewAndClickOnListItemFromTopInspector`,
  `bringListItemInView` (a list's named row brought in view WHOLE: the bar's thumb for reach, then one wheel for
  precision only if the row does not show whole, then `assertListItemInView` — a fault, never a retry),
  `bringInViewAndClickOnListItem` (that, then the click, on a list you NAME — a test holding two member lists passes
  the one it means; the top-inspector verb is this one applied to `topInspectorList()`, the `list` of the
  `topMemberList()` locator: the inspector entry below has both locators),
  `chooseRowOfColumn column, label` (a row of a browser's column chosen wherever the column stands: the column
  brought into view, `bringColumnIntoView`, then its view's list's row by label, `bringInViewAndClickOnListItem` — one
  verb for every level of the code browser, a package, a class, a category, a member; NO LIST IN COLUMN where no list
  stands in the column's view, a press never placed elsewhere),
  `clickViewToggle inspector, face` (the inspector's chooser toggle that shows `face`, found by what it shows and
  answers, never through `viewToggles`/`shownViewTitle`, clicked and verified; NO VIEW TOGGLE, naming the faces
  shown, where none shows it), `clickListVerb listView, verb` and `answerListVerbPrompt listView, verb, typed,
  options` (a list's verb button pressed by the verb it answers, and that press with its prompt answered: the
  inspector entry below), `answerPrompt prompt, typed, options` (a prompt held from right after it opened, answered
  as a person answers it: `typed` in place of the text it opens selected, or after it with `appending: true`, then its
  OK, or Enter in its field with `pressingEnter: true`; NO PROMPT for what is no prompt — the prompt half of every verb
  that answers one), `findByName browser, typed, options` and `answerFindMenu menu, words` (a browser's find made
  through its Find… button and prompt, answering the pop-up the find opened, and a row of its menu chosen: the
  inspector entry below), `dragSplitControlBy control, delta` (a drag on an inspector browser's divider or the
  split button joined to it, by `delta`, a Point read along the divider's axis — a column divider's x, the body's
  divider's y — in legs: a verified press, a held move, a release — a plain touch stroke under a finger, both
  controls owning the drags that start on them; by script under a mouse in script mode),
  `bringMenuRowIntoView row` (a menu row the locators answered, brought into view through the input queue: ONE wheel
  over the pop-up's rows by the delta that CENTRES the row — the list wheel's rule, `_centringDelta`; a finger run
  swipes the rows — then `assertMenuRowInView`, never a retry; a row already showing takes no wheel and no cycle. Hold
  the menu from BEFORE it: a finger's swipes end in pointer-ups, which clear `getMostRecentlyOpenedMenu`'s fresh set.
  The shared verbs below that press rows say it before each press),
  `openOwnMenuAtFractionOf` (right-click a widget at a fraction and land in its OWN menu, stepping through the
  hierarchy menu by the widget's own row where one opens instead), `pickUpAndDropAt widget, dropPoint[,
  menuFraction]` (that menu's "Pick up", then the drop at the point, the widget centred on it: lifts a part no
  float-drag lifts, a view, an inspector, a split button, a paragraph of a tight stack, a page; the drop is
  unchecked, so assert what received it),
  `dragItemByItsGripTo item, dropPoint` (an item of a document being edited — a paragraph, which a drag on itself
  selects in, or any other: the grip standing beside it — `itemGripOf`, undefined where none stands — dragged there
  by `dragItemGripTo`, a finger's drag a plain one, the grip owning the drags that start on it; NO ITEM GRIP where
  none stands, in view mode, beside a hidden item or a template; the drop is unchecked),
  `setControllerTargetToWidgetProperty` (controller, target WIDGET, pin label — "Connect" → "Connect to" → the
  target's row in the "target" chooser, found by the widget → the property row),
  `bindControllerTo` (its TWO-WAY sibling — "Bind ⇄", which takes no
  property argument because a bind's pins are forced to be the two widgets' principal ones),
  `disconnectControllerWire` (the inverse of both — the controller's wire row standing for the target widget, then
  "Disconnect"); all three take the target widget, never a label, and reach a controller nested in a container through
  `openOwnMenuAtFractionOf`; the window-in-window fixture pair, `dwellDragWindowByTitleToEmbed`
  (float-drag a WINDOW by its title strip and DWELL-ARM-embed it — press, drag, non-scaled linger past
  `dwellToArmMs`, release; use wherever a window must NEST after the drag-embed rule flip; give `topLeft` when the
  host keeps the carried bounds, else the release point picks the host's slot) over `dwellDragWindowByGrabToEmbed`
  (the same gesture from a raw grab point),
  `buildOverflowingViewportWithText` (the shared overflowing-`ViewportWdgt` fixture, returned for the
  caller to drive — the DRY form for the drag-vs-scroll family; it asserts that its text overflows).

## Adding to the toolkit

- **L1 primitive** — a method that pushes `*InputEvent`s with scheduled times onto `world.inputEventsQueue`, through the
  chokepoint (`queueInputEvent`; a private method of the toolkit, its private twin `_queueInputEvent`). Default the
  start time to `@stepTimeNow()` and stagger with an interval.
- **L2 locator/action** — a method that reads the live tree (`world.topWdgtSuchThat`, `world.freshlyCreatedPopUps`, a
  widget's children) and composes L1. No `yield`, no `world.automator` (that's the harness's job).
- **L2 assertion** (non-screenshot) — locate by meaning, then call `world.automator.player.recordMacroAssertion(passed,
  desc, expected, found)` (fails the test like a screenshot mismatch but does NOT stop the macro). MUST be a toolkit
  `@assert…` method (the sink's name has "Macro" mid-token — see rule 3).
- **L3 verb** — append a `macroSubroutines.add Macro.fromString """ …Macro = -> … """` block to
  `standardMacroSubroutines`. A generator SOURCE string: it may `yield` a sentinel, call toolkit helpers as `@…`, and
  call other verbs by bare name (the engine rewrites those into `yield from`).
- Document the new verb's **doc-comment in `MacroToolkit.coffee`**. Reuse existing primitives — most "new" behaviours are pure composition (see MACRO-PATTERNS.md).

## Authoring gotchas (fixture + menu)

- **A press on a drawing with a tool in reach is the hand's stroke.** A Draw window opens through
  `DrawingWdgt.openInWindowAt`; a primary press on its drawing while a tool is in reach is that tool's stroke, booked on
  no widget (its release is no click, a finger's hold opens no menu) and arming a finger at once, so a stroke is a
  plain press-drag on the drawing under both pointers, and its painting is read in device pixels — `MACRO-PATTERNS.md`,
  "Paint".
- **Direct construction differs from the demo path.** A directly-built `StringWdgt`/`TextWdgt` has `isEditable =
  false` (`StringWdgt.coffee:50`) — set `txt.isEditable = true` before clicking it. A `SliderWdgt` defaults to `alpha 0.1`; a
  `CanvasWdgt` ships no default extent. A morph made via the demo menu (`world.create`, floats on the hand) is
  initialised differently from `new …; world.add` and can inspect differently — reproduce the menu path when it's load-bearing.
- **Always `moveTo`/`setExtent`, never the `_apply*` cores.** A macro drives the world through PUBLIC methods:
  `buildSystem/check-layering.js` rule [D] FAILS THE BUILD on any `._x()`/`.raw*()` call in macro source (a test's
  `_automationCommands.js` and the `Macro.fromString` heredocs in `MacroToolkit.coffee` alike) unless the line carries
  `# macro-private-call-sanctioned: <reason>`, which is for test ORACLES only. Public setters self-settle, so
  sizing/positioning before OR after `world.add` both work; for measure-then-size, attach first and let `setWidth`
  settle so the wrapped height is readable.
- **`getMostRecentlyOpenedMenu()` is fresh-only** — every mouseUp clears `world.freshlyCreatedPopUps`, and so does a
  finger's swipe, which `bringMenuRowIntoView` makes of its wheel; a key clears nothing (after an Enter the set still
  holds the prompt it closed, so `findByName` answers only a pop-up built once its answer began). Capture a popup
  reference right after it opens and drive its later items via `@moveToItemOfMenuAndClick_InputEvents` (a prompt's
  buttons via `@clickPromptButton_InputEvents prompt, "OK"`). And "fresh" means BUILT, not shown: a pop-up joins that set
  in its constructor, so the menu assertions hold the menu to `popUpIsShown`, and a step reading it directly asserts
  `@popUpIsShown menu` first (`MACRO-PATTERNS.md`, the same entry).
- **Right-clicking a non-world child opens the ANCESTOR hierarchy menu** (one row per ancestor that has a menu, each a
  submenu row) — step into the ancestor you mean by the WIDGET, `@moveToRowOfTopMenuStandingForAndClick_InputEvents
  ancestor` (or `openOwnMenuAtFractionOf_InputEvents_Macro widget, fraction`, which right-clicks and steps in when a
  hierarchy menu is what opened); note "Pick up" lives in a widget's own submenu, not top-level.
- **A row that NAMES a widget reads its HUMAN name, never its class name** — the hierarchy menu's rows, the "new
  parent", "target" and "bind with" choosers' rows, a handle's "Attach" rows and a controller's wire rows all read
  `Widget.rowName` (the capitalised `colloquialName`: a `RectangleWdgt` reads "Rectangle", a `FrameWdgt` "Window" or
  "Internal window", a `StringWdgt`/`TextWdgt` "Text", the world "Desktop"), told apart within ONE menu by
  `CommandPanelWdgt.rowLabelsNaming` — a text by its start and a window by its title in straight quotes
  (`'Text "Hello"'`), else a number in row order ("Rectangle", "Rectangle 2"); a wire row adds " · ", the pin's label and
  its arrow ("Slider · value ⇄"). That wording moves whenever the menu lists something else, so a test finds such a row
  by the widget it STANDS FOR (`rowOfMenuStandingFor` and the `moveToRowOf…StandingForAndClick` pair) and asserts the
  wording itself (`assertTopMenuItemStrings ["Desktop"]`) only where the wording is the point. A label carries no mark
  of where its row leads either: a row that opens a submenu states it (`opensSubmenu: true`) and DRAWS a chevron, so a
  test reads the row's `opensSubmenu`, never a typed arrow. Such a row keeps its menu open, and the submenu it opens
  stands BESIDE it, not at the pointer (`MenuWdgt.popUpAtHand`): against the menu's right side, its first row level
  with the row — against the left side where the right has no room for it, the side with more room where neither
  does, kept on the desktop; no other pop-up is read, so a submenu flipped left can stand over a menu further up the
  chain. `findTopWidgetByClassNameOrClass` and `instanceof`, by
  contrast, use the REAL class name (`"TextWdgt"`); and an inspector's class button shows the real name too.
- **Menu items and magnets are label buttons** — their base is **`LabelButtonWdgt`** (a flat label-bearing button):
  `Widget → ButtonWdgt → LabelButtonWdgt → {MenuItemWdgt, MagnetWdgt}`. `LabelButtonWdgt` inherits the
  `target`/`action`/`trigger` machinery and the pointer look `_shownState` reads off the hand from `ButtonWdgt` but paints its own
  state fill from fields its builder sets (`LabelButtonAppearance`): menu rows a `desk` hover / `chrome` press plate of radius 6
  on a paper box, plain list rows a 40 px `desk` hover plate (a flag of their own: their highlighted state is their
  selection) and an `accentTint` plate while selected, on no fill, and a member row (a member list's,
  `MemberRowWdgt`) a 40 px `accentTint` plate while selected; a magnet wears the button look (its own `MagnetAppearance`), its `label` a cropping
  `StringWdgt`.
  Use `instanceof MenuItemWdgt`, and reach a
  menu item's own menu through its hierarchy menu by the ITEM (`@moveToRowOfTopMenuStandingForAndClick_InputEvents
  item`; its row reads "Menu item", or 'Menu item "Demo"' beside another). For a STANDALONE button fixture use
  `SimpleButtonWdgt` (the design's button: radius 6, its look derived from the theme by state, its one-line
  `StringWdgt` face centred in its box and cropped on `setText`) — but for an editable-label or flat-centred-label button use `MenuItemWdgt` (its `TextWdgt` label re-measures
  on `setText`); see `macroBareButtonFloatDragsWithoutTriggering` / `macroEditButtonLabelText`.
- **One inspector tool — a BROWSER of inspectors, in a window by default, and a widget like any other with none:** "Dev →
  Inspect" (`inspect` → `Widget.spawnInspector`, the opener on a subject; `spawnInspector subject, member: name` opens it
  with that member chosen as a click on its row chooses it, its row scrolled whole into view and Inherited turned on where
  only that hid it — `InspectorBrowserWdgt.chooseMember`; on a class's prototype the member's CATEGORY is chosen first in
  the class's categories list, a method's own, "all" for a method in none and for a field, then the member in the list
  that opens — which is what an "Edit code" row opens, and the one path the browser's find walks to a
  member by too (`_chooseMemberThrough`, "Find by name" below); `beside: widget` lands the window beside the one
  holding that widget instead of by the hand, "Open in a new inspector" below), and "Dev → Code browser" — and, in
  developer mode, the desktop menu's own "Code browser" row, right after its "Inspect"
  (`MenusHelper.openCodeBrowser`, the CODE BROWSER: the same browser on the PACKAGES, `PackagesRef`, whatever widget the
  menu opened on) each open a window at `InspectorBrowserWdgt.defaultExtent subject`, `(new Point 1000, 808).min
  world.extent()` — in the test world 1000 × 808, its browser 998 × 719 — whose content is an `InspectorBrowserWdgt` (a
  `ClippingWdgt`), titled by its first inspector ("Inspector — analog clock"). The CODE BROWSER (a browser whose first
  step is on the packages, `InspectorBrowserWdgt._isTheCodeBrowsersRoot`) opens as wide as its four columns need
  instead (`_codePathWidth`: two lists of values, a widget class's column, a member list under "all", the three
  dividers and the window's border, every width asked of the class that builds it; 1139 in the test world, its browser
  1137 wide, clamped to the desktop like every browser), its strip 362 tall (five whole member rows, its body 293),
  and is titled "Code browser" until a choice names a level, then "Code browser — " and its trail's LAST level ("Code
  browser — add"), re-titled as that level changes. Its cells, top to bottom: the TRAIL `browser.trail` (a `BandWdgt`,
  52 tall); the STRIP OF LISTS `browser.viewport` (`InspectorRowViewportWdgt`, 998 × 312 as built), which scrolls
  sideways its plane, the SET `browser.row` (`InspectorRowWdgt`, `row.columns()`); a divider (`InspectorDividerWdgt`,
  12); and the BODY, every pixel left (343), at the browser's full width — the setting `bodyPlace: "below"`, the default (`new
  InspectorBrowserWdgt target, bodyPlace: "beside"` keeps the body as the set's last column, with no divider below the
  set). While its set holds NO column — a browser opened straight on a member (a choice in a list standing in no
  browser), one whose last column a person took out — its strip HIDES (`InspectorBrowserWdgt._reconcileMyStripNoSettle`:
  `browser.viewport`, still the browser's child, collapsed, `isInCollapsedSubtree()`; no divider, so no tab on the body),
  and the body stands right under the trail down to the browser's foot; once a column stands the strip shows again, at
  the height it had. `browser.inspectors()` is its SEQUENCE: the set's columns left to right (a divider, `InspectorDividerWdgt`,
  between two), then the body while it shows a member (or a class's comment); while none is chosen the body is an EMPTY one ("(nothing
  chosen)", an inspector on no subject), no step of the sequence. Each step has its `inspectedObject`,
  a `header` (`headerTitle`, and a `classButton`, a plain `SimpleButtonWdgt` whose face is the name of the class its
  subject is made by), a `chooser` band when its
  subject offers more than one VIEW (`viewToggles`, one `LabelledToggleWdgt` per view, the shown one ON: a widget
  offers Members and Children; a class's prototype Categories, Comment, Instances where instances register, and
  Subclasses — Comment a CHOICE, not a view: its press shows the class's comment in the BODY, `ClassCommentRef`, the
  columns after the class's going and Categories staying lit, and it is lit exactly while the body shows that comment;
  a value of the code browser offers one view and stands no chooser and no class button: the packages their list, a
  package its classes, a category its members), and ONE `view`. An OBJECT's first view is its **member list**
  (`MemberListWdgt`: `.list`, the four `show…Toggle`s,
  `cutNoticeBand`, and `verbsBand`, its BAND OF VERBS, a `ListVerbsBandWdgt` of drawn icon buttons — add, duplicate,
  rename, remove, always in that order, each button's words its tooltip, `toolTipMessage` ("Add…", "Duplicate…",
  "Rename…", "Remove") — its FIRST line: while a verb does not apply, the reason its view gives
  (`whyVerbDoesNotApply`, every list's ONE statement of its verbs' state, which `verbApplies` derives from and
  `ListVerbsBandWdgt.reflectVerbs` reads) stands below as a SECOND PARAGRAPH, so a button's words are
  `toolTipMessage.split("\n")[0]` and the whole is "<words>\n\n<reason>" (the tooltip sets a text of two paragraphs
  left-aligned, half a line apart, kept inside the list's column: `ToolTipWdgt`); a PRESS on a disabled verb runs
  nothing and says that reason, asked afresh, in a bubble beside the hand (`SimpleButtonWdgt._answerMyDisabledPress`,
  through the button's `whyDisabledQuery`; a press finding no reason — the band stale — has the band reflect, so the
  button wakes up for the next press; a double click's later clicks say nothing) — built only while its subject's members are edited, `MemberRef.canEdit`: a value's list has
  none), so `inspectors()[0].view` read right after a build on an object is a member list; on a
  subject with a chooser it stands 48 px lower (header 44, chooser 48, then its toggles 48, its list 120, its band of
  verbs 52 in the strip's 312: two whole member rows). A CLASS'S PROTOTYPE's first view is its **categories list** (an
  `ObjectListWdgt` of `CategoryRef`s: "all" first, unchosen, then each category the class names, as its
  `categories()` gives them), so `inspectors()[0].view` right after a build on a class's prototype is that list, never a
  member list; a class that names NO category lists "all" alone, chosen as the list opens (the browser's choice, made
  at each opening: its build, a re-read by the lit toggle, the class chosen again; never after a departure, nor in a
  copy or a restore until a press reads it), so its member list stands in the SECOND column, `inspectors()[1].view`.
  A categories list ends in a BAND OF VERBS in every mode, `verbsBand` (`ObjectListWdgt.verbsOffered`: header 44,
  chooser 48, its list 168, its band 52 in the strip's 312): add, rename, remove, their words "Add…", "Rename…",
  "Remove" — add always; rename while a category the class names is chosen, never "all"; remove while that category
  is also EMPTY, no METHOD standing in it as its member list shows them (`Class.isAListedMethod`, `methodsFiledUnder`:
  a field filed there neither keeps it from a removal nor keeps it listed, nor does a constructor no list shows), a
  press on its disabled button saying why (`CategoryRef.whyItCannotBeRenamed`, `whyItCannotBeRemoved`: '"accessing"
  holds 1 method:\nonly an empty category\ncan be removed'). Each is a step of a `CategoryRef` (Add… of a fresh "all" of the class, which the
  step reads alone; Rename… and Remove of the chosen row's), one record and one `WorldWdgt.noteCodeChanged`; Add… and
  Rename… refuse beside the hand, changing nothing, a name the class's categories hold already and a name that is no
  category's: a capital, a word opening with "extends", or "all" (`Class.isACategoryName`); a verb that acted reads
  the list again, nothing chosen, what followed it gone. Every categories list on the class asks its verbs again at
  every code change (`ObjectListWdgt._codeChangedNoSettle`: a method added in a category turns its Remove off at once,
  a method moved out of it on), and what stands on a category ANOTHER list changed follows it — a choice of a renamed
  category stays chosen under the new name, its column's header and member list with it, and the row it stays chosen
  on (and the member chosen there) is brought whole into its list's view once the change's settle is done
  (`WorldWdgt.noteCodeChanged` → `noteCodeChangeSettled`); a removed one is a departed choice, its column gone
  (`CategoryRef.asItStandsNow`); a category's member list follows its category's rename
  (`MemberListWdgt._followMyCategoryNoSettle`), its Add… turned off on a category gone; and at every code change
  (`WorldWdgt.noteCodeChanged`) EVERY member list re-filters where what it lists changed, wherever the step was taken
  — the methods in its category (a move in another browser), or a row's kind and dimming (a class member's Save that
  makes a field a method reads "fn" at once; an object's own member's Save tells only its holder, so its row reads
  as it was until the list re-filters) — a chosen member that left departing (`_followMyMembersNoSettle`). Reach the band as a member list's, by the
  toolkit's list-verb locators and verbs below.
  The class's members are a CATEGORY's member list, in the column after the class's (`MemberListWdgt` with `category`: under "all" every member, as an object's list lists them; under a named category
  only the METHODS each one's own class files there, its toggles Methods and Inherited, no Fields, its "Add…" adding a
  method stub `->` in that category). **Reach a verb by the toolkit, never by a field or a place**:
  `@listVerbButtonOf memberList, verb` is the LOCATOR (the band's button that performs `verb`, found by what it answers,
  `ListVerbsBandWdgt.buttonFor`; undefined where the list offers no such verb — absence is a fact a test asserts), its
  `isEnabled` the verb's state (`MemberListWdgt.verbApplies`: add always, in a category's list while that category
  stands; duplicate, rename and remove while a member
  the subject OWNS, not `constructor`, is chosen — asked again at once in EVERY member list on the subject after any
  member step changes what it owns, an add, duplicate, rename or remove in any list, a Save or a method's move to a
  category, since the steps' one
  tail, `_notifyOfEdit`, tells them all, `MemberListWdgt.noteMembersMayHaveChanged`; a run in an editor and a
  product write show at the list's next choice; the reason otherwise, `MemberListWdgt.whyVerbDoesNotApply`: "nothing
  is chosen", '"constructor" is the class itself', '"<name>" is inherited from <Class>', a category gone);
  `@listVerbsOf memberList` reads the verbs the band offers, as the
  band answers them in its one order (`ListVerbsBandWdgt.verbs()`; `[]` with no band);
  `clickListVerb_InputEvents_Macro memberList, verb` presses one (the press verified on its button; a disabled one is
  pressed all the same, runs nothing and raises its reason's bubble, a message pop-up dismissed by its "OK"; NO LIST
  VERB, naming the verbs offered, where the band offers none); and
  `answerListVerbPrompt_InputEvents_Macro memberList, verb, typed, options = {}` presses one and answers the prompt it
  opens (Add…, Duplicate…, Rename…): `typed` in place of the name the prompt holds (a prompt opens with its default
  selected, `PromptWdgt.editMyFieldAsIOpen`), or, with `appending: true`, after it (an ArrowRight first, ending the
  selection at the name's end), then its OK, or, with `pressingEnter: true`, Enter in its field, which presses that OK
  as a click on it does (`PromptWdgt.accept`, the prompt gone at once); NO PROMPT where the press opens none (a
  disabled button's bubble is no prompt). Its prompt half is `answerPrompt_InputEvents_Macro prompt, typed, options =
  {}`, for any prompt held from right after it opened. A press on another toggle (`clickViewToggle_InputEvents_Macro inspector, face`) shows that view in the same inspector (an `ObjectListWdgt`
  for Children, Instances, Subclasses, a class's Categories: rows of objects, a press on one opens THAT object in the
  column after it, on the view of the same title when the object offers one that lists something: a walk keeps its
  view), a press on the lit toggle has the view read its list again, and either closes what followed it. The code
  browser's lists are object lists too — the packages, a package's classes, a class's categories, each row its value
  as DATA ("core", "Point", "arithmetic", "all"), stating no relation, so no walk keeps a view there (a class chosen
  among a package's classes opens on its Categories); a package not loaded yet loads on its choice, nothing following
  it until the part is in (only on a lazy tree: on the harness page every part is eager, so the choice is
  immediate). A CHILDREN list in DEVELOPER mode
  (every harness world's: `finishWorldSetup`) ends in a band of verbs too, `verbsBand`, the widget menu's own two,
  duplicate then remove (`ObjectListWdgt.verbsOffered`), their words "Duplicate" and "Remove" (no "…": neither asks
  anything), reached by the same locators and verbs as a member list's; in user mode, and on an Instances or a
  code browser's list of packages, there is none (a list of CLASSES has its own, below). Both act on the child the chosen row stands for, enabled only where the widget menu acts on that child as itself
  (`ObjectListWdgt.verbApplies`, through `Widget.developerMenuReachesMe`; each reason names the child by its row's
  label, `_whyAChildVerbDoesNotApply`), so never on a window's part (its Delete closes
  the window in its place, `Widget.windowClosedInMyPlace`, and a window holds no place for a copy); Duplicate only on a
  child that refuses no copy (`refusesDuplication`: the bin's opener) whose parent has a place for one beside it
  (`Widget.copyPlaceBesideMe`: the NEXT place in a division or content stack, by the copy's own copy of
  the spec; FREE in a parent whose children stand where they are put — the desktop, a panel — where the copy is the
  menu's own, on top, 10 px right of and below the child; none in a window's content slot, a docked band or a
  viewport's bars, so a free child of a plain rectangle offers none either); Remove is the menu's Delete (`closeAsAStep`: into the
  bin, or onto the shelf when a shortcut or a wire points at the child, a step of the surface the child stood on where
  that surface keeps steps). After either the list is read again and
  chooses nothing. The desktop's "Switch to user mode" takes the band away at once and "Switch to dev mode" builds it
  back (`WorldWdgt.toggleDevMode` tells every widget that answers `_devModeChangedNoSettle`); a write of
  `world.isDevMode` itself tells no list. A list of CLASSES — a package's Classes list, a class's Subclasses list —
  ends in a band of verbs in EVERY mode (`ObjectListWdgt.verbsOffered`), add then remove, "Add…" and "Remove", each a
  step of a package (`PackageRef`), reached by the same locators and verbs. Add… applies where a class added there has
  a package (`_packageOfANewClass`: a package's list, its own; a Subclasses list, its class's, the part the vault tags
  that class's text with — none for a class of a test's own, which the vault holds no text of); its prompt offers the
  first of NewClass1, NewClass2, … the rule takes (`PackageRef.aNameANewClassCanTake`), and it makes a class with no
  superclass in a package's list, a subclass of the list's class in a Subclasses list (`addClassNamed`: one record of
  its definition, one `noteCodeChanged`), refusing beside the hand, changing nothing, a name that is no class's (a
  capital, then letters and digits) or one that is taken (`SourceEditsRegistry.nameIsTaken`), in words that say what
  takes it: '"RectangleWdgt" is a\nclass already' for a CLASS (`isTakenByAClass`: a class the page has, a class of the
  build's partition, a text the vault holds), '"Audio" is a name\nof the page already' for anything else `window`
  answers. A class made here lists no `constructor` row for the constructor the page generates for it
  (`Class.isAListedMethod`, `MemberListWdgt._showsTheConstructorOf`); one its record holds the source of shows. Remove
  applies on a chosen class
  `PackageRef.whyClassCannotBeRemoved` gives no reason against — made here, no instance where its instances register,
  no subclass, no other class's current code naming it — and its disabled button's tooltip carries that reason, as
  its press's bubble does; a
  class with no superclass registers no instances, so its Remove may stand enabled and its PRESS refuse, beside the
  hand, while a save of the world would write an object of it. A Remove destroys every tool on the class first (a
  browser's columns from its first step on it, a window on it, one in the bin), then forgets the class and its records.
  After either the list is read again, nothing chosen, and every list of classes the class belongs in follows at the
  step's one notification (`ObjectListWdgt._followTheCodeNoSettle`). A
  CHOICE in an inspector replaces whatever follows it in the sequence: a click on a member row (`selectionFromList`)
  puts an inspector on THAT member in the BODY, below the lists, its view a **member editor** (`MemberEditorWdgt`:
  `.memberRef`, the code area `.tempPromptEntryField`, its `.textWidget`, `.saveButton`; an editor's inspector offers
  one view and stands no chooser, and its header no class button); a double-click on a row whose value has members to
  show -- an object, or a Fizzygum class (a function
  carrying the class marker, a `constructor` row's) -- (`inspectMemberValue`) puts one on the value, a column on the
  value's member list, while a plain method's row keeps its editor; the class button puts one on the class it names
  (its prototype), a column on its categories.
  Nothing widens the window: every column stands at its NATURAL width (what its cells desire: a widget's member list
  365, its band of filter toggles, least 364; a widget class's column 383, its chooser band of four, least 382, a
  non-widget class's 296, no Instances, least 295; a category's column, its member list on the class, 246 under "all"
  (its toggles band, Fields among it) and 225 under a named category (no Fields: its band of verbs, four 44 × 36
  buttons 8 apart, 225, least 224, the widest there and nowhere else); a list of VALUES, the packages or a package's
  classes, `theme.inspectorValueListWidth`, 236, whatever its labels, a longer one cut off with "…")
  until a drag on the divider at its right, or on the split button joined to it, or a call (`setStatedSize`), STATES
  its width;
  the set's last column takes the spare room, and a set wider than its viewport SCROLLS — never squeezes a column —,
  its scroll resting on a column's left edge (a sideways wheel notch moves one column; a stroke rests at its end). A
  choice brings the inspector it SHOWS whole into view, the least way, when that is a column
  (`InspectorRowViewportWdgt.revealColumn`): a member shown in the body moves nothing, so the list chosen in stands
  still under the pointer for a second click. A choice that REMOVES columns HOLDS the set's scroll where it found it
  (`row._heldScrollOffset`: the set stays at least that offset plus its viewport's width, its last column taking the
  room, while its viewport keeps the width it had then), and the set's next scroll lets go of it — a stroke where it
  comes to rest. The strip's height is STATED: a drag on the divider above the body,
  or on its tab, the split button turned a quarter (44 × 32) at the left end of the body's header, states it, as a
  call does, `browser.viewport.setStatedSize` (the strip's least 190, or the tallest least of its columns where that is more, 236 under a chooser; its most what leaves
  every other cell its desired height), and a window resized after keeps it. The trail names the sequence, one plain button per
  step (`action` `"revealTrailLevel"`, `argumentToAction1` the step's index, `faceWidget.text` its words), a drawn
  chevron (`MenuRowIndicatorWdgt`) between two: each step named as the step before it names the choice made in it
  ("Class RectangleWdgt", "Child Rectangle 2", "Instance Rectangle"), else by its own subject's name ("Rectangle",
  "color", "RectangleWdgt"; a value of the code browser by its name as DATA, never re-cased: "core › Point ›
  arithmetic › add", a class's comment "Comment"); a first step on the PACKAGES names no level (nobody chose it), so
  a code browser's trail names NO level at its open; a press on a step brings the column it was chosen in whole into
  view and the row chosen there into its list's view. **Find by name**: after the trail's spring stands its FIND…
  button wherever the browser's first step lists names (`InspectorBrowserWdgt._offersFind`; none on a step showing
  one text — a member or a class's comment opened alone — nor on a browser showing nothing), a plain button faced
  "Find…" pressing `findByNamePopout` at the browser — so read the trail's LEVELS off its buttons pressing
  `revealTrailLevel`, never off every button it holds, and find Find… by what it presses, `@findButtonOf browser`
  (undefined where none: a fact a test asserts). Its press opens a one-line prompt, EMPTY; its OK, or Enter in its
  field, hands the name to the browser's find (`findByName`): case set aside, the names the text IS first and only
  where none every name it BEGINS — in the code browser (and a browser on a package) one word a class's exact name,
  else a member of the class stood on, else the classes it begins, else the members classes declare, each its own,
  and "Class member" (a space, "." or ">>" between) that class's member; in any other browser a member of the first
  step's subject its list shows with Inherited on. ONE thing found, and the browser walks there through the funnels a
  person's clicks go through — a level chosen and followed is not pressed again (an editor keeps its typing), one
  whose following step was taken out is pressed again, Inherited is turned on only where the standing list shows the
  name with it on (another toggle hiding it: nothing taken away, a bubble says so), a Children view switches to
  Members only to walk — and its last level is revealed; SEVERAL, up to `InspectorBrowserWdgt.MOST_FOUND_LISTED`: a
  menu by the hand titled "Which class?" or "Which member?", one row per thing, its words AS WRITTEN ("Point3D",
  "Point.add", "color"); more, or none: a bubble that says so. A lazy part's class is walked to once its part is in
  (only on a lazy tree: on the harness page the walk is immediate). `findByName_InputEvents_Macro browser, typed,
  options = {}` makes a find as a person does (the press verified on Find…, the prompt answered by `answerPrompt`,
  Enter with `pressingEnter: true`) and ANSWERS the pop-up the find opened — the menu or bubble it BUILT once the
  answer began, shown — or undefined where it opened none (a walk, an empty name); NO FIND BUTTON where the trail
  offers none. `answerFindMenu_InputEvents_Macro menu, words` presses the row reading `words`, brought into view
  first; NO FIND MENU for a menu not shown. **"Open in a new inspector"**: each thing a press adds a column for names what it opens
  apart, `thing.toOpenInANewInspector()` (`{subject, member, name}`, or undefined; asked of the button's TARGET: the
  list for its row, the inspector for its class button, the browser for a trail step) — a row of an object list its
  object; a member row its member's VALUE when that is worth a list of its own (what a double click adds as a column,
  `MemberListWdgt._valueWithMembersToShow`), else the MEMBER as the opener on a member opens it (its holder, the member
  chosen in it, through its category on a class's prototype); the class button its class; a trail step its subject
  (the body's step the member it shows, in its holder; a class's comment's step that comment alone, a browser whose
  one step is its body). Three ways open it in a browser of its OWN and leave the original EXACTLY as it was: in USER mode a
  right-click on it (a hold under a finger) builds a menu of its own, `target` the thing, `title` the words it
  shows (a row's label, a button's face) AS WRITTEN, data and never re-cased (`titleKind: "value"`: the menu over a member
  row named `color` shows "color", not "COLOR"), its row "Open in a new inspector"; in DEVELOPER mode that row LEADS the
  hierarchy menu, then a line, standing for no widget and opening no submenu (both menus build those rows by ONE
  statement, `ButtonWdgt.addMenuEntriesForWhatIName`: that row, then the rows the button's TARGET adds for the thing,
  `ListWdgt.addMenuEntriesForRow` — over a row of a member list on a class's prototype naming a METHOD the class itself
  holds with its recorded source, while the class has another category, "Move to category", no "…", `opensSubmenu:
  true`, opening a menu titled by the method's name as written whose rows are the class's OTHER categories in its
  order, each name as written, never capitalised; a row pressed there moves the method,
  `MemberListWdgt.moveMemberToCategory`, its list re-filtered with nothing chosen, every other member list on its
  old or new category re-filtered and every categories list on the class reflecting the move in its Remove); and a
  Cmd-click, `@cmdClickOn_InputEvents
  thing` (a Cmd-tap under a finger), opens it INSTEAD of choosing it — nothing chosen, selected or scrolled in the
  original. ONE GESTURE OPENS ONE WINDOW: a gesture whose FIRST click opened apart consumes its later clicks, press
  and release, wherever they land — on the new window too, which a default-size original's cascade lays over the row
  pressed — and whatever keys they carry (`@multiClickOnHolding_InputEvents thing, ["Meta", "Meta"]`, a
  Cmd-double-click, and `["Meta", ""]` each open ONE window), its later presses taking no audience, so nothing is
  raised over the new window (`ActivePointerWdgt.noteClickActsForItsGesture`, matched by event time and distance,
  never by the widget under the pointer); a gesture whose first click was PLAIN stays plain (`["", "Meta"]` does the
  plain double: on a member row the member chosen and its value opened as the next column, no window). The opening
  click climbs to no holder, so the new window stands on top of a panel holding the original too
  (`Widget.isInForeground` reads it). A button that names nothing keeps its plain
  click, and in user mode its right-click climbs on to the desktop's menu, as any widget's does that names no code to
  edit either (`_memberToEdit`). Each way opens ONE window, titled by its first inspector
  as the opener titles one (a widget by its colloquial name, a value by its class's, "Inspector — point",
  a class's prototype by the class's name), at the default extent, landing BESIDE the top widget on the desktop that
  holds the thing, its window (`rootForFocus`; `InspectorBrowserWdgt._landingBeside`: right of it, else left of it,
  tops level, else below it, lefts level, `APART_GAP` 16 between — the first where the whole window lies inside the
  desktop —, else cascaded `CASCADE_STEP` 48 right and down from its corner; no other window is read; a thing held by
  nothing on the desktop opens it by the hand). The 1920 × 880 test world leaves a default-size original no room on
  any side — one at (0, 40) cascades its new window to (48, 88), which opening keeps inside the desktop at (48, 72) —
  so a test reading a side states a narrower original (880 wide leaves its right: 880 + 16 + 1000 = 1896) or a
  desktop of its own (`testScreenExtent`).
  Read what opened as the desktop's children not there before that are no ephemeral overlay (`isEphemeral()` left out),
  and destroy each new window after its checks (MACRO-PATTERNS.md, "Open a thing in a new inspector"). A press
  at a column the set scrolled out misses (AIM MISSED): bring it in first, as a person does,
  `bringColumnIntoView_InputEvents_Macro column` (a notch, or a swipe under a finger). "Add…", "Duplicate…" and "Rename…" refuse a new name the
  subject already answers, its own or inherited, with an inform (a rename to the member's own name does nothing and
  says nothing); an own version of an inherited member is made by choosing it and pressing Save. ⚠ An editor exists only once a member is
  chosen; ANOTHER member REPLACES its inspector with a new one holding a new editor (the same member chosen again
  reloads the editor in place: its text put back, as one step of its undo history), and a filter toggle, an edit
  by a list's verb or the class button takes it away (the body is an empty one again) — re-locate the editor after EVERY choice,
  never keep one from before it. The
  list's placeholder row "(empty)" names no member and chooses nothing. **Find the parts with the toolkit's two
  locators**, not a search of the world (one for "an editor" also meets a script's, a console's or another window's):
  `@topMemberList()` — the frontmost widget answering `selectionFromList` with a `list`: the rightmost member list of
  the frontmost window holding one — and `@memberEditorFedBy memberList` — STRUCTURAL: the view of the inspector
  standing next after that list's own in its browser's sequence (`browser.inspectors()`: the body, once a member
  is chosen in that list), while it holds a `memberRef` on a member of the list's subject (else
  undefined) — with
  `@topMemberEditor()` that of `topMemberList()`. The `*FromTopInspector*` verbs ride them: `topInspectorList()` is
  `topMemberList()`'s `list`, and the three code-pane verbs act on `topMemberEditor()`, throwing NO MEMBER EDITOR when
  no member is chosen (NO SAVE BUTTON for a member no Save edits). ⚠ A class's categories list is never a member list
  (it answers `chooseRow`), so on a class that NAMES categories no member list stands in its browser until a category
  is chosen: until then `topMemberList()` answers ANOTHER window's list, or none, and the `*FromTopInspector*` verbs act
  there or throw NO MEMBER EDITOR — choose the category first (`chooseRowOfColumn_InputEvents_Macro classColumn,
  "all"`); a class naming none opens with its lone "all" chosen, its member list already beside it.
  `memberEditorFedBy` reads a category's list as any (its subject is the class's prototype, the holder the editor
  names). A test holding a list of its own (a copied window's, the second of two) hands THAT list to
  `memberEditorFedBy`. A column's `parent` is its set, the set's its
  viewport, the viewport's its browser, and the body's `parent` is the browser itself, the browser's the window: find
  the window by `enclosingFrame()`, never a `.parent` chain, and move the WINDOW, never an inspector (a cell of a
  division). A part picked out of its
  browser stands alone, on a body it paints itself: an inspector whose view is picked out of it shows no subject (it keeps
  its header and its chooser, and its column falls to their width), a choice in a list in no browser opens a window of
  its own (its browser on what was chosen; a MEMBER chosen stands there as its body alone, its set holding no column,
  so its strip hidden),
  and a split button anywhere but at the lead of its inspector's header moves nothing. When the body leaves
  the browser (a choice that removes it, a person's "Pick up" or "Destroy" of it), the browser rebuilds what is
  missing: an empty body and, while its strip shows, exactly one divider right before it, and its tab.
  **With no window** (`world.add new InspectorBrowserWdgt target`) the browser paints its own body (`inspectorBodyFill`)
  and chooses, scrolls and edits the same way, found by the same locators; it has NO resizer of its own. Resize it as
  any widget, by the halo its "Resize/move…" gives it (`@resizeWidgetBy_InputEvents browser, delta`). Two gotchas (learned in
  `SystemTest_macroNakedInspectorRendersResizesAndEdits`): (1) a drag pressed where a FITTING code area's vBar would be
  lands on the code area itself and float-drags what holds it — the window, or the browser with none — instead of
  scrolling, so only drag a bar that SHOWS (`@bringcodeStringFromTopInspectorInView` checks this itself: on a code area
  with no vertical overflow it presses nothing); (2) shrinking the HEIGHT so a code area newly overflows makes its
  alpha-blended scroll thumb + re-scroll render nondeterministically at dpr 2, so shrink the WIDTH (keep the code
  fitting) for a deterministic resize shot.
  Gotchas for re-authoring its tests: it has NO "work"/eval pane — eval is via each widget's **"Dev → Console"** menu,
  which opens a `ConsoleWdgt` (an editable code area + "Run selection"/"Run all" buttons → its text's
  `runSelection`/`runContents`, run with `@`=the console's target); the editor's text is a `SimpleTextWdgt` (a
  `TextWdgt`) in a text area nested in the editor, so a press in it — synthetic or a person's — opens dev mode's
  HIERARCHY menu, whose row standing for the text area opens the area's own menu with the text's rows, its run rows
  among them (none for a class's member: `MemberEditorWdgt.codeReceiver`; MACRO-PATTERNS.md, "An inspector's code pane
  runs against its subject"); it defaults to NON-wrapping (`textWidget.toggleSoftWrap()` wraps it — on each editor, a
  new member being a new editor); an editor's text takes typing exactly while a Save can apply it (`MemberRef.canEdit` of
  its holder, and the member is not `constructor`): a member of a number, a string, a Point or a class function is shown,
  never typed into, and so is `constructor`'s code; a value shows as CODE wherever it has a code form
  (`Utils.printedFormOf`: `Color.create 80, 80, 80`, `new Point 12, 68.5`, a string escaped, a class by its name), a
  widget by its printed name, still editable, and a Save of a value reads back what it stored (MACRO-PATTERNS.md, "A
  member editor shows a value as CODE"); where the text IS a class's recorded source (a method a class's prototype
  holds, on a class or inherited by an object; a class's field shown by its record) the member's COMMENT stands above
  it, `Class.withLeadingComment comment, source` (`MemberRef.shownText`), so expect those lines first in
  `textWidget.text`; a Save splits the two (`Class.splitLeadingComment`), hands the comment only when it changed, and
  places a compile error on the line as TYPED, comment lines counted; an object's own field shows its value and no
  comment. A class's COMMENT in the body (its Comment toggle) is edited the same way, and its Save refuses a line that
  is neither blank nor `#`, beside the hand ("Cannot save this as a comment (line N): …"), keeps nothing then, and is
  recorded otherwise (`SourceEditsRegistry.recordClassComment`). The list HIDES inherited members by
  default (toggle `showInheritedToggle`, and scroll the list to a row by name since e.g. `alpha` sorts below the first
  rows); members are edited by the list's band of verbs (add, duplicate, rename, remove: "Add…"/"Duplicate…"/"Rename…"
  /"Remove", its buttons' tooltips) and the editor's "Save" (`save` → `MemberRef.save`: an object's member through
  `injectProperty`, a class's through its meta-object; a subject no step edits, `MemberRef.canEdit`, gets no band of
  verbs, and its members' editors no Save and no footer band); and to nest
  the window into a document/panel, drag it by its title and linger past `dwellToArmMs` (the dwell-to-arm embed — there
  is no internal/external gate; a window's skin is derived from its parentage, `FrameWdgt.isInternal`).

## Composing macros (args, return values, DRY for code AND assets)

A macro calls another by **bare name**; the engine rewrites `someMacro args` → `yield from someMacro.call this, args`,
so the callee runs inline and its `yield`s propagate up. **Arguments** pass positionally. **Return values** work because
`yield from` evaluates to the delegated generator's return value (`[a,b] = build_Macro()`) — write an explicit `return`
(don't rely on CoffeeScript's implicit return in a generator). **No-arg calls** (`someMacro()`) work. **DRY across two
tests:** put a shared fixture in `standardMacroSubroutines` as verb(s) that **return** the built widgets (NOT per-test
`extraSubroutineSources`, which can't be shared); a shared verb must take **no screenshots** (only a test's own sources
are scanned for reference names). References are stored **per test** with no aliasing, so when two tests reach the SAME
state, have only ONE screenshot it; the other reuses the fixture and skips the shot. (Worked example: the window-in-window
pair, `buildExternalAndFreeInternalWindow_Macro` + `dropInternalWindowIntoExternalWindow_InputEvents_Macro`.)

## The delegation model (the first in the codebase)

A behaviour shared across unrelated classes lives in a plain collaborator object; `MacroToolkit` is the first example. `world.macroToolkit` is
created in the `WorldWdgt` ctor: `if MacroToolkit? then @macroToolkit = new MacroToolkit` (the guard self-disables under
a production build, where the part is absent). `world` keeps only the two per-cycle hooks (`doOneCycle` →
`@macroToolkit?.progressOnMacroSteps()`; `updateTimeReferences` → bookkeeping). There is **no** `world.progressOnMacroSteps`
/ `world.aMacroIsRunning` any more — all `world.macroToolkit.*`. The pump `progressOnMacroSteps` starts as an empty stub and
is overwritten at macro start by the string `Macro._addHeaderCode` emits (eval'd via `world.macroToolkit.evaluateString`),
then reset to `noOperation` when done.

## Framework-vs-harness rule

Anything that touches `world.automator` is a **harness** (assertion) concern, not framework. Today
`takeScreenshot_InputEvents_Macro` lives in the framework verb set as a pragmatic stripped source string that calls
`world.automator.player.compareScreenshots`; the sanctioned future move is for the harness
(`AutomatorPlayer._startTheTestsMacro`) to contribute that verb via the `extraSubroutineSources` merge-seam.

## Build-exclusion contract (part membership)

- This directory belongs to the **`harness` part** (`harness.dirs` lists `src/macros` beside the tests
  repo's harness directories). No production profile ships the harness, so every class here is absent
  there. A new file added here is covered automatically (the part owns the directory, not a file list).
  ⛔ It used to work the other way round: each file's first line carried
  `# this file is only needed for Macros` and `build.py` matched it with a regex. That whole-file
  marker mechanism is **retired (arc 4)** and gated at zero by
  `buildSystem/check-whole-file-markers.js` — do not re-add a marker here or invent a new one.
- Every core call site copes with the part's absence through the class-existence guard idiom: the
  `macroToolkit: undefined` field stays `undefined` and `if MacroToolkit?` is simply false. `buildSystem/check-part-edges.js`
  fails the build on an *unguarded* core reference to `Macro`/`MacroToolkit`, and on an unguarded call of a
  member the harness installs onto a core class (`testItems`, `getWidgetViaTextLabel`, …), so this cannot rot.

## History: the recorded→macro migration (closed)

Every old recorded test was migrated to a macro and the recorder + migration tooling have been removed; this
section is kept only as background. The conversion was almost mechanical: every recorded click had stored WHAT it hit —
`morphIdentifierViaTextLabel = [getTextDescription(), occurrence, total]` + a fractional position — which is exactly what
`findWidgetByTextDescription` / `moveToAndClickAtFractionOf_InputEvents` consume, so a migrated macro re-finds the very same
widget and follows it if it moved. New tests are authored as macros directly (`/author-macro-test` skill); reuse patterns
are in **`MACRO-PATTERNS.md`**.

## Run / capture (from `../../../Fizzygum-tests`)

- One-time: `npm i` (Puppeteer).
- Run one headless: `node scripts/run-macro-test-headless.js SystemTest_<name> [--dpr=N]` (boots
  `worldWithSystemTestHarness.html?dpr=N` — that page IS the SWCanvas page, the backend is baked in
  at build time — prints `TEST PASSED` / `failureImages`). Add
  `--browser=webkit` to run the same test under Safari's engine (Playwright) as a scripted cross-engine
  determinism check — it reuses the existing references unchanged (SWCanvas + the build's deterministic-trig
  shim make pixels V8≡JSC identical); capture stays chrome-only. See `../../../Fizzygum-tests/CLAUDE.md`.
- (Re)capture SWCanvas references: `node scripts/capture-macro-test-references.js <name> [--clean] [--dprs=1,2]`.
  The flow runs no build: the world reads the tests through the `js/tests` link, so a cleaned reference is
  gone at once and a captured one is live at once. A verify `FAIL - no screenshots like this one` is therefore a
  real disagreement about the pixels, to root-cause — SWCanvas + the event queue are deterministic and matching
  is on the raw-pixel `dataHash` (the filename's `automatorV<M>_<m>_<r>` token groups references that must
  agree; it plays no part in matching).
- In a browser: open the built `worldWithSystemTestHarness.html`, then
  `world.automator.loader.loadAndRunSingleTestFromName('SystemTest_<name>')`.
