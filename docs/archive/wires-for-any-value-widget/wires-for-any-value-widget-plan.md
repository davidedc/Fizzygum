# Every widget with a value can drive a wire

> **ARCHIVED 2026-12-31 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U1 to U3 in one unattended session
> (Opus), by Appendix D's prompt: this plan committed (Fizzygum `aabcc988`), U1 (Fizzygum `ba9ae29a`, Fizzygum-tests
> `e4299df77b`), U2 (Fizzygum `d6151d9a`, Fizzygum-tests `a885dc9486`), then this close, which is U3. The living rules are
> the header of `src/basic-widgets/Wiring.coffee`, `docs/architecture/widget-authoring-guidelines.md` ("To drive others")
> and `src/dataflow/CLAUDE.md`. What the plan did not foresee is under "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(96s) dpr1:PASS(527s) script:PASS(459s) apihold:PASS(457s) dpr2:PASS(531s) webkit:PASS(545s) apps:PASS(185s) parts:PASS(180s) menusweep:PASS(95s) pinsweep:PASS(8s) graph:PASS(35s) selftests:PASS(1894s) paint:PASS(497s) tiernaming:PASS(504s) settle:PASS(936s) capstone:PASS(444s) refs:PASS(349s) revisits:PASS(509s) census:PASS(14s) serialization:PASS(282s) storage:PASS(478s) islandtruth:PASS(529s) vmtruth:PASS(491s) finger:PASS(768s) dpr2-script:PASS(410s) webkit-script:PASS(590s) paint-script:PASS(373s) tiernaming-script:PASS(379s) settle-script:PASS(886s) capstone-script:PASS(408s) revisits-script:PASS(400s) storage-script:PASS(375s) islandtruth-script:PASS(359s) vmtruth-script:PASS(379s) total=3714s (2026-12-31 11:33:26)`

> **STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior
> context.** Authored 2026-12-30 on Fable (investigated, prototyped with no source change,
> shown to the owner as pictures of today beside the proposal, then built and proven on a
> scratch copy of both repositories, and rehearsed from its own patches on a second copy); to
> be executed by an Opus session from the start prompt in Appendix D.
> Everything needed is in this file, in the folder beside it (`patches/`, `messages/`,
> `prototype/`, `review/`), or one named document away.
>
> **RULED by the owner, 2026-12-30** (§6.1): all three of the author's recommendations. A
> widget drives because it has a value, not because of its parent class; the switch button is
> the one widget that gains the ability now; a program says `slider.wiring().wireTo(...)`.
> Nothing is left for the owner to decide before the run. §6.3 lists what the author settled
> inside those rulings. No old saved world is supported (the owner's standing word), and none
> needs to be: a wire's saved form does not change.
>
> **Mandate: move the wires out of the base class, do not copy them.** Everything a widget
> does to DRIVE another through a wire (the list of its wires' verbs, the questions about them,
> the menus that offer them, the fire that tells the engine its value moved) stands in one
> base class today, `ControllerWdgt`, so a widget drives only if it inherits from it. After
> this plan those members are ONE plain object, a `Wiring`, that a widget answers when it says
> what kind of value it produces. The base class is deleted, not wrapped; the seven classes
> that extended it extend `Widget`; no widget gains a second copy of any wire verb.

**The survey item.** `docs/plans/unification-survey-plan.md` §13, "Every widget with a value
can drive a wire", with the `docs/BACKLOG.md` line it owns (the one that begins "§13 (Medium)": "every widget
with a value can drive a wire, not only a `ControllerWdgt`").

**The door this walks through.** The plan that removed the mixins chose the base class and
said of the alternative: "a per-widget wiring collaborator … is the right design only if ANY
widget should be able to drive another (the target half of the wire protocol, `pins()` and
`principalPin()`, is already on `Widget`). That is its own arc if ever wanted; moving a base
class to a collaborator then is no harder than moving a mixin to one now"
(`docs/archive/mixin-removal-plan.md` §5.4), and listed as its risk R2 "a capability dressed
as an identity. `ControllerWdgt` says "is a controller" of a text. Accepted as the removal
step (D2); not accepted as the reason to pile a second capability onto the same slot later."
This is that arc. Nothing a closed plan rejected is reopened.

---

## What a person can meet change

Two units change code. The first changes nothing a person can meet; the second gives one
widget one ability.

**After U1 (the wires move to a `Wiring`): nothing a person does or sees on a page changes.**
A slider, a text, a palette, a colour picker, a patch node and a fanout's pin drive what they
drove, through the same menus, with the same rows and ticks. What does change is what the
system's own tools show of the code:

- An inspector's or the code browser's class header for a text or a slider names `Widget` as
  its superclass, where it named `ControllerWdgt`; the class list holds `Wiring` and no
  `ControllerWdgt`.
- A member list of a widget that drives no longer lists the wire verbs (`wireTo`,
  `unwireFrom`, …): they are members of `Wiring`. Every widget's list holds two members more
  (`wires`, `wiring`) and two fewer (`openTargetPropertySelector`,
  `_popUpTargetPropertyMenu`).
- So fifteen tests' pictures of inspectors and of the code browser move: a list stands a few
  pixels or a row higher or lower, one header button reads `Widget`. §7.1 lists each.

**After U2 (the switch button drives):**

- In developer mode, a switch button's own menu ends with **Connect**, and with one row for
  each wire it drives, as a slider's menu does. (A widget's own menu is built in developer
  mode only; nothing is added in user mode.)
- A switch wired to another widget's pin drives it: the pin takes the switch's value when the
  wire is made, and again at every press. The value is the index of the button the switch
  shows: 0 and 1 for a two-button switch.
- **A switch in a spreadsheet cell is live.** A formula that reads the cell follows a press.
  Today the switch shows its new button and the formula keeps the old value.
- A copy of a wired switch (Duplicate) drives what the first one drives, as a copied slider
  does.

**For a program:** the wire verbs are asked of a widget's wiring.
`slider.wiring().wireTo text, "setText"` where it was `slider.wireTo text, "setText"`; and
`aWidget.wiring()?` is how a program asks whether a widget can drive another at all.

**What does not change:** which widgets "Connect to" offers as targets and which of their
pins; the engine (`DataflowEngine`); how a wire is saved, copied, cut at a trash or at its
target's death; the text field, a scrolling view and a sheet, which do not drive (§11).

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

Fizzygum is a GUI framework in CoffeeScript: windows, a desktop, drag and drop and live
editing tools, drawn on one `<canvas>`. Three sibling git repositories under
`/Users/davidedellacasa/code/Fizzygum-all`: `Fizzygum` (the source and the build),
`Fizzygum-tests` (the suite of SystemTests and the test harness), `Fizzygum-builds`
(generated). There is no module system: every class is a global, one class a file, the file
named as the class; the browser compiles the sources at boot, in an order found by scanning
their text for `extends X`. A SystemTest is a macro that drives the running world and
compares canvas pictures, pixel for pixel, with committed references; a test may also assert
values. `fg` (`/Users/davidedellacasa/code/Fizzygum-all/fg`) is the one command that builds
and runs everything, from any directory. Each repository's `CLAUDE.md` is the reference; read
the three before anything else (§0.5).

### 0.2 The arcs this one stands on

- **The connector campaign** (closed 2026-08-18; `docs/specs/dataflow-engine-spec.md`,
  `src/dataflow/CLAUDE.md`). A wire is one record (`WireSpec`: a target and the name of the
  action it drives there) in the list its driving widget keeps (`wires`). The engine
  (`DataflowEngine`, `world.dataflow`) keeps an index of edges derived from those lists, marks
  a node stale when its value moves, and at each cycle's drain pulls each stale node's value
  and delivers it along its edges. A widget says what it can be driven at as PINS
  (`Widget.pins`, each a `PinSpec`: a label, a kind, the setter's name, a getter).
- **The mixin removal** (`docs/archive/mixin-removal-plan.md`). The wire verbs were a
  mixin; its decision D2 (the owner, 2026-11-10) made them a base class, `ControllerWdgt`, and its §5.4
  and R2 (quoted at the top of this plan) left the collaborator for the day any widget should
  drive.
- **Docks at the screen's edge** (closed 2026-12-30; `docs/archive/screen-edge-docks/`). It
  moved docking out of the window class into `EdgeDocks`, an object a host answers
  (`edgeDocks()`), made at each ask, holding nothing but its host. This plan's `Wiring` is the
  same shape, and this plan's own shape (units proven on a scratch copy, shipped as patches,
  a list of the pictures that move, a plant for every rule) is that plan's.

### 0.3 What stands today (READ at Fizzygum `5fa02b88`, Fizzygum-tests `68f30a0794`)

- `src/basic-widgets/ControllerWdgt.coffee`, 648 lines, 33 methods and the field `wires`:
  the wire verbs (`wireTo`, `wirePinTo`, `trackTarget`, `declareWireTo`, `bindTo`,
  `unwireFrom`), the questions (`isWiredTo`, `isWireTracking`, …), the fire
  (`_fireConnection`), the storage graph's edges (`graphEdgesOut`) and the menus ("Connect",
  one row a wire, a wire's own menu).
- Seven classes extend it directly: `SliderWdgt`, `StringWdgt`, `PaletteWdgt`,
  `ColorPickerWdgt`, `PatchNodeWdgt`, `FanoutPinWdgt`, `FanoutWdgt`. Six of them say what kind
  of value they produce (`producesPinKind`: "numerical", "string", "color", "any");
  `FanoutWdgt` says none and uses no wire of its own.
- The half of the protocol a TARGET needs is on `Widget` already: `pins`, `principalPin`,
  `exportedValue`, `dataflowValue`, `producesPinKind` (declared `undefined`), `graphEdgesOut`
  (answering no edge), and the chooser of a target's pins (`openTargetPropertySelector`).
- Whoever must know whether a widget can drive asks whether it HAS A VERB:
  `widget.wireTo? this, "cellInput"` (a sheet's cell, of the widget it hosts),
  `producer.unwireFrom? node, rec.action` (the engine, cutting the wires into a widget that
  dies), `other.isWiredTo?(@)` (a scroll host, of its bars). No `instanceof ControllerWdgt`
  stands anywhere.
- `SwitchButtonWdgt extends Widget`. It has a pin on its value ("shown button", numerical,
  read and written, announcing) and tells the engine when its button changes
  (`world.dataflow.markStale @`), so it can be DRIVEN and FOLLOWED. It has no wire verb, so
  it cannot drive, and a sheet's cell that hosts one wires nothing.

### 0.4 The reframes (read these before the design)

1. **Driving is a capability, and the class already says who has it.** `producesPinKind` is
   one field, read by the "Connect to" chooser (which pins of a target to offer) and by its
   tooltip. A widget that names a kind HAS a value to hand over. That field, not a base
   class, is the fact; `wiring()` answers from it.
2. **The wires are the widget's; the verbs are not.** The list `wires` is what is saved with
   a widget, copied with it and read by the storage graph. It stays the widget's own field,
   on `Widget`. What moves out of the inheritance chain is everything that ACTS on the list.
   So the saved form of a world does not change, and the object that holds the verbs holds
   nothing but its widget: it is made at each ask and never saved or copied.
3. **The capability test becomes one question.** Three callers asked "do you have this
   verb?" of three different verbs. They ask `aWidget.wiring()?` instead, and call the verb
   on the answer.
4. **One value a widget.** The engine delivers a node's ONE value (`Widget.dataflowValue`,
   its principal pin's). A switch has one (the index it shows). A scrolling view has two
   (scroll x, scroll y) and a sheet has a grid: neither is "a widget with a value", and
   neither drives after this plan (§11).

### The words this plan uses

- **Drive**: to hold a wire onto another widget's pin, so that widget takes my value.
- **Wire**: one `WireSpec` in the driving widget's `wires` list (target, action; flags
  `tracks`, `firesPerEvent`).
- **Wiring**: the object a widget answers `wiring()` with: the verbs, questions and menus
  over its `wires`. A widget that names no kind answers nothing.
- **Fire**: what a widget says where its value is written (`@wiring().fire()`): derive the
  engine's edges from the wire list, mark the widget stale. The drain then delivers.
- **The offer on connect**: what a wire just made is told. By default the value, by a fire.
- **Plant**: a small script on the runners' plant rail (`--prelude=`) that breaks one rule
  in the running page, to see a named test fail by a named claim.
- **MEASURED / READ / UNVERIFIED**: a figure a run printed; a fact read in the source; a
  claim neither run nor read.

---

## 0.5 Cold-execution protocol (how to run this plan)

`ROOT` stands for `/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/wires-for-any-value-widget`. Write each path out in a command: a
shell variable does not outlive one command here, and the working directory is not kept
between commands. Use `git -C <absolute repository>` for every git command, and `ROOT/fg` by
its absolute path, never piped.

1. **Read first**, in this order: `ROOT/CLAUDE.md`, `ROOT/Fizzygum/CLAUDE.md`,
   `ROOT/Fizzygum-tests/CLAUDE.md`; this plan, whole (§3 is the design, §7 the steps, Appendix
   B the patches file by file); `Fizzygum/src/dataflow/CLAUDE.md` (what a wire is to the
   engine); `Fizzygum/src/macros/CLAUDE.md` (how a macro test is written and driven).
2. **Where things stand**: `ROOT/fg status`. Expect:
   - Fizzygum with nothing under `src/` or `buildSystem/` changed since `5fa02b88`:
     `git -C ROOT/Fizzygum diff --stat 5fa02b88 HEAD -- src buildSystem` prints nothing, and
     `git -C ROOT/Fizzygum status --short` shows this plan's own files at most
     (`?? docs/plans/wires-for-any-value-widget/`, and ` M` on the two notes its authoring
     edited to file it, `docs/BACKLOG.md` and `docs/plans/unification-survey-plan.md`), or
     nothing if they are committed already;
   - Fizzygum-tests at `68f30a0794` (`git -C ROOT/Fizzygum-tests rev-parse --short=10 HEAD`),
     clean; 693 tests; no leftover test browser (`ROOT/fg killz` if there is one).
   If source or tests moved since, the patches may still apply: §7 says what to do when one
   does not.
3. **Commit the plan first**, if step 2 showed it uncommitted: one docs commit in Fizzygum of
   exactly those three paths (`git -C ROOT/Fizzygum add docs/plans/wires-for-any-value-widget docs/BACKLOG.md docs/plans/unification-survey-plan.md`),
   message `Docs: every widget with a value can drive a wire, the plan` with your attribution
   lines, by `git commit -F <file>` (a backtick in a `-m` string is run by the shell). Run
   `ROOT/fg doc-narration` before it: its first line begins `OK — `.
4. **Then the units, in order: U1, U2, U3** (§7). U1 and U2 are one loop each, the same
   eleven steps; U3 is four small edits, the production tree, three audits, the
   notes, the ONE gauntlet and the close. A unit is committed only on its green gate, the
   tests repository first.
5. **Long operations** (the build, a capture, the axis matrix, the plant check, the presuite,
   the suite by finger, the gauntlet) are started ONCE in the background with their output
   redirected to a log, and waited for: the harness tells you when one ends. No polling loop.
   `fg` runs one long operation at a time, and nothing else heavy runs beside a suite whose
   verdict you quote. Expected, from the rehearsal on this machine: a build one minute; U1's
   captures 7 minutes, its axis matrix and plant check 13 side by side; U2's captures 3
   minutes, its axis matrix, followers and plant check 3 side by side; a presuite 7 minutes;
   the suite by finger 2; `fg homepage` 2; the three audits 3 in all; the gauntlet about an
   hour. The whole run, with the reading and the looking: about two and a half hours.
6. **Never**: push; `git stash`; edit a patch's design to pass a gate; capture over a picture
   this plan does not list; touch anything under `Fizzygum-builds/` by hand; pipe an `fg`
   call whose exit code you act on; write a backtick inside a macro's source (the macro is a
   JavaScript template literal: a backtick in a comment ends it).
7. **When this plan and the tree disagree**: names are the authority, line numbers are not
   (grep the method name). A step that fails as this plan did not foresee is reported, not
   worked around: say what failed, with its log, and stop. §9 has the risks this plan knows
   and what each looks like.

---

## 1. The mechanism as it stands (READ at Fizzygum `5fa02b88`; names are the authority, line numbers drift)

### 1.1 The wires live in a base class

`src/basic-widgets/ControllerWdgt.coffee` (`class ControllerWdgt extends Widget`) holds:

| what | members |
|---|---|
| the list | `wires` (a field, `undefined` until the first wire) |
| the verbs | `wireTo`, `wirePinTo`, `trackTarget`, `declareWireTo`, `bindTo`, `unwireFrom`, with `_addWire`, `_pruneWiresOntoDestroyedTargets` |
| the questions | `isWiredTo`, `isWiredToActionOf`, `isWireFiringPerEvent`, `isWireTracking`, `canBind`, `_canBindTo`, `_isTwoWayWire`, `_wireFor`, `_trackingWire`, `_canTrackWire` |
| the fire | `_fireConnection (value)`: prune dead targets; with no wire, `markNonValueChange`; else derive the engine's edges from the list (`ensureWireEdges`, `_ensureTrackingEdges`) and `markStale` |
| the storage graph | `graphEdgesOut`: `super()` plus one `{kind: 'flow', to: wire.target}` a wire |
| the menus | `_addTargetConnectionMenuEntries` (a line, "Connect", one row a wire), `openConnectionGestureMenu`, `openTargetSelector`, `openBindSelector`, `_bindableTargets`, `_addWireMenuEntries`, `openWireMenu`, and the rows' actions `setTargetAndActionWithOnesPickedFromMenu`, `bindToOnePickedFromMenu`, `toggleFiresPerEventOfWire`, `toggleTrackingOfWire`, `disconnectWire` |

Its menu rows name the WIDGET as their target (`menu.addMenuItem "Connect", @, …`), and the
rows that show a tick (a wire's "Fires per event" and its follow row) reflect a question asked
of the widget.

### 1.2 What a driving class says

Each of the six classes that drive says four things:

1. `producesPinKind: "numerical"` (or "string", "color", "any").
2. `updateTarget: -> @_fireConnection @value`, a one-line forwarder, called where its value
   is written. (The argument is not read: under the engine a wire carries no value, the drain
   pulls it.)
3. `reactToTargetConnection: -> @updateTarget()`, what a wire just made is told. `wireTo`
   calls it inside `world.dataflow.duringWireConnection`, which tells the engine the marks it
   makes are the offer on connect and no edit. Three classes forward to their
   `updateTarget`; a patch node calls the fire itself (`@_fireConnection @output`: its own
   `updateTarget` marks it stale and derives no edge, §5.6); a palette's is empty (nothing
   until a colour is picked); a fanout's pin has its fanout fan again
   (`@parent.updateTarget()`).
4. `@_addTargetConnectionMenuEntries menu`, last in its `addWidgetSpecificMenuEntries`.

`Example3DPlotWdgt` (which extends `Widget`) also defines `reactToTargetConnection`; nothing
can call it, since only a `ControllerWdgt`'s `wireTo` does and the plot is none.

### 1.3 Who asks whether a widget can drive

| caller | asks | to |
|---|---|---|
| `CellWdgt.wireValueWidget` | `widget.wireTo? this, "cellInput"` | wire the widget a cell hosts to the cell, so its change marks the cell stale |
| `CellWdgt._reactToChildGrabbed` | `grabbedWdgt.unwireFrom? this, "cellInput"` | cut that wire when the widget is dragged out |
| `DataflowEngine.severWiresIntoDyingNode` | `producer.unwireFrom? node, rec.action` | cut every wire into a widget being destroyed |
| `ScrollIndicatorHostWdgt` (two places) | `other.isWiredTo?(@)`, `bar.isWiredTo? @` | know its own scroll bars among its children |
| `Widget._addNoSettle` | `each._ensureTrackingEdges?()` | have every widget of a subtree joining the world declare its tracking edges again |

Others call a verb on a widget they KNOW drives: a scroll host its bars
(`@hBar.trackTarget @, hAction`), the number prompt its slider
(`slider.declareWireTo @, "takeSliderValue"`), the desktop's trash walk
(`holder.unwireFrom wire.target, wire.action`), and three sample apps' circuits
(`x.wireTo y, "setInput1"`).

### 1.4 The switch button stops one step short

`SwitchButtonWdgt` (`src/SwitchButtonWdgt.coffee`, `extends Widget`; `ToggleButtonWdgt` is
its two-button subclass) holds an index, `buttonShown`, and declares it a pin:

```coffeescript
  pins: -> super().concat [
    new PinSpec "shown button", "numerical", set: "setToggleState", get: "getToggleState", announces: true
  ]
  principalPinLabel: "shown button"
```

Every path that moves `buttonShown` goes through `_setToggleStateNoSettle`, which ends
`world.dataflow.markStale @`. So a slider can drive a switch, and whatever re-reads a
switch learns of a press. But the switch has no `wireTo`: its menu offers no "Connect", and
`CellWdgt.wireValueWidget`'s `widget.wireTo?` answers nothing for it. MEASURED on today's
build (§5.1): a formula `A1` beside a cell holding a switch reads 0 before and after a press.

### 1.5 The gates that read this shape

- **Call separation** (`buildSystem/check-call-separation.js`): a private method that calls
  a public, effectful method of its own class needs the gate's marker
  (`# public-call-sanctioned: <reason>`). `_pruneWiresOntoDestroyedTargets` calls
  `unwireFrom` under one; the marker moves with the method. Its list of public names kept
  for a protocol (`buildSystem/kept-public-allowlist.txt`) holds `reactToTargetConnection`.
- **Complexity ratchets** (`buildSystem/check-complexity-ratchets.js`): `Widget` has a
  ceiling on its number of methods, 423, and its own self-test wants a ceiling a class does
  not stand under.
- **Method categories** (`buildSystem/check-method-categories.js`): a class with any
  `#: <category>` marker must have every method in one; a class with none stays with none
  (`SwitchButtonWdgt` has none).
- **The scripting API gate** (`Fizzygum-tests/scripts/scripting-api-gate.js`, the `script`
  leg): a call a `scriptingApi` test makes straight must be marked `# scripting API` above
  its definition (the budget of unmarked calls is 0), and every marked call must be made
  straight by such a test. `wireTo`, `wirePinTo` and others are marked.
- **The menu sweep** (`fg menusweep`): every class whose prototype owns
  `addWidgetSpecificMenuEntries` must have one of its rows dispatched; its `REPRESENTATIVES`
  table holds a recipe for each class it builds.
- **The pin sweep** (`fg pinsweep`): every `announces` pin has a fixture that drives its
  setter and watches for a mark (`markStale` or `markNonValueChange`) on the widget.
- **The graph rig** (`fg graph`) and **the serialization rigs** (`fg`'s `serialization` leg)
  call the wire verbs from their own pages, and hold two rules no SystemTest holds alone: a
  dying target's wires are cut, and a widget that joins the world (loaded, copied) declares
  its tracking edges.

---

## 2. Why it is shaped this way

The wire verbs were a mixin applied to the classes that drove. When the mixins were removed
(`docs/archive/mixin-removal-plan.md`), the cheapest sound home for them was a base class:
the classes that drove had `Widget` as their real parent, so one class between them and
`Widget` took the members with "zero call-site changes, zero snapshot-format change". That
plan weighed the collaborator and did not choose it, for a stated reason: it "would touch
about 19 lines in 10 `src/` files and 42 in 23 tests-repo files … for a benefit unrelated to
mixins". The benefit is this plan's subject.

What the base class costs shows the moment a widget with another parent, or with no reason
to be "a controller", has a value: `SwitchButtonWdgt` did the engine's half by hand
(`markStale @`) and could go no further; `StringFieldWdgt` extends `PanelWdgt` and could
never extend a second class. The guidelines told authors "To drive others, extend
`ControllerWdgt`", which reads a capability as an identity.

The callers of §1.3 already treat driving as a capability: they probe for a verb. Only the
definition says otherwise.

---

## 3. The design, by unit

Three units. U1 moves the wires and changes nothing a person can meet. U2 gives the switch
button the ability, in three lines of its class. U3 is the docs' ledger, the one gauntlet and
the close. The patches (`PLAN/patches/`) ARE the design's text; this section says what they
do and why, and Appendix B lists them file by file.

### 3.1 U1: a widget's wires are an object it answers

**`Wiring`, a plain class** (`src/basic-widgets/Wiring.coffee`, new, in the core part beside
`WireSpec` and `PinSpec`; it extends nothing). It holds one field, `widget`, given at
construction, and every member §1.1's table lists except the list itself and the storage
graph's edges, each reading and writing `@widget.wires` where it read `@wires`, and naming
`@widget` where it handed itself to the engine (`world.dataflow.markStale @widget`).

**`Widget` answers it** (its comments left out here):

```coffeescript
  wires: undefined

  # scripting API
  wiring: ->
    new Wiring @ if @producesPinKind?

  graphEdgesOut: ->
    return [] unless @wires?
    ({kind: 'flow', to: wire.target} for wire in @wires)
```

The list `wires` is the widget's own field: saved with it, copied with it, read where it
stands by the storage graph. It is no part of the `Wiring`.

A widget that names the kind of value it produces answers a `Wiring`; any other answers
`undefined`. One is made at each ask: it keeps nothing but the widget, so there is nothing
of it to save, to copy or to keep in step. `Widget` loses the two members that only the wire
menus used (`openTargetPropertySelector`, `_popUpTargetPropertyMenu`, folded into
`Wiring.openTargetPropertySelector`).

**`ControllerWdgt.coffee` is deleted.** `SliderWdgt`, `StringWdgt`, `PaletteWdgt`,
`ColorPickerWdgt`, `PatchNodeWdgt`, `FanoutPinWdgt` and `FanoutWdgt` say `extends Widget`.

**What a driving class says is three things, where it said four** (§1.2):

1. `producesPinKind: "…"`, as today.
2. `@wiring().fire()` at the place its value is written. The one-line `updateTarget`
   forwarders are gone from the slider, the text, the colour picker, the palette and the
   fanout's pin; their callers call the fire. (`PatchNodeWdgt` and `FanoutWdgt` keep an
   `updateTarget` with a body of its own.)
3. `@wiring().addMenuEntriesTo menu`, last in its `addWidgetSpecificMenuEntries`.

**The offer on connect defaults to a fire.** `Wiring.wireTo` ends:

```coffeescript
    world.dataflow.duringWireConnection =>
      if @widget.reactToTargetConnection? then @widget.reactToTargetConnection() else @fire()
```

so the four classes whose hook only forwarded to their fire lose the hook, and a class that
drives says nothing about connecting unless it differs: `PaletteWdgt` keeps its empty one,
`FanoutPinWdgt` keeps `@parent.updateTarget()`. `Example3DPlotWdgt`'s uncallable hook is
deleted.

**Members renamed as they move** (each is called from outside the class now, or lost the
argument nobody read):

| in `ControllerWdgt` | in `Wiring` |
|---|---|
| `_fireConnection (value)` | `fire ()` |
| `_addTargetConnectionMenuEntries (menu)` | `addMenuEntriesTo (menu)` |
| `_ensureTrackingEdges ()` | `ensureTrackingEdges ()` |
| `_trackingWire ()` | `trackingWire ()` |

and on `SliderWdgt`, `_canReflectPin` becomes `canReflectPin` (the `Wiring` asks it of its
widget). Every other member keeps its name, so a caller's change is one word:
`x.wireTo y, a` becomes `x.wiring().wireTo y, a`.

**The callers of §1.3 ask one question:**

| was | is |
|---|---|
| `widget.wireTo? this, "cellInput"` | `widget.wiring()?.wireTo this, "cellInput"` |
| `grabbedWdgt.unwireFrom? this, "cellInput"` | `grabbedWdgt.wiring()?.unwireFrom this, "cellInput"` |
| `producer.unwireFrom? node, rec.action` | `producer.wiring?()?.unwireFrom node, rec.action` |
| `other.isWiredTo?(@)`, `bar.isWiredTo? @` | `other.wiring?()?.isWiredTo(@)`, `bar.wiring?()?.isWiredTo @` |
| `each._ensureTrackingEdges?()` | `each.wiring().ensureTrackingEdges() if each.wires?` |
| `@hBar.trackTarget @, hAction` | `@hBar.wiring().trackTarget @, hAction` |
| `slider.declareWireTo @, "takeSliderValue"` | `slider.wiring().declareWireTo @, "takeSliderValue"` |
| `holder.unwireFrom wire.target, wire.action` | `holder.wiring().unwireFrom wire.target, wire.action` |

(`wiring?()` where the receiver may be no widget: an engine node, a scroll host's child.)

**The menu rows name the `Wiring` as their target**, and a row with a tick reflects a
question asked of it, announced by the widget
(`MenuRowReflectionSpec.tickWhen @, "isWireFiringPerEvent", true, label, readerArguments: wireNamed, announcedBy: @widget`;
`announcedBy` is an option the reflection already has). A row holds no part of the wire, so
a copied menu's rows still act on the real wire
(`SystemTest_macroCopiedWireMenuDrivesTheRealWire` holds it).

**The gates' answers, each inside the patch:** the sanction comment moves with
`_pruneWiresOntoDestroyedTargets`; the `reactToTargetConnection` entry leaves
`kept-public-allowlist.txt` with its heading; `Widget`'s method ceiling goes 423 to 422 with
its dated reason (two methods out, one in); `Widget.wiring` carries `# scripting API`, being
the call a program makes (ruling 3), and `SystemTest_scriptWirePinByItsLabel` gains the three
claims that say what answers one.

**The tests repository** says `.wiring().` at every call of a wire verb (nine tests' macros
and two rigs), and names `Wiring`, `Widget.wires`, `Wiring.fire` and
the rest where a comment, a metadata sentence or a class tag named the old members.

### 3.2 U2: the switch button drives

`src/SwitchButtonWdgt.coffee` gains what §3.1 says a driving class says:

```coffeescript
  producesPinKind: "numerical"
```

in `_setToggleStateNoSettle`, `@wiring().fire()` where it said `world.dataflow.markStale @`
(a fire marks stale too, and first derives the engine's edges from the wire list, which is
what makes a wire that came with a copied or loaded switch deliver); and

```coffeescript
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @wiring().addMenuEntriesTo menu
```

`ToggleButtonWdgt` inherits all three. Nothing else changes for the switch to be live in a
sheet's cell: `CellWdgt.wireValueWidget` asks `widget.wiring()?`, and now gets an answer.

The menu sweep gains a recipe for `SwitchButtonWdgt` (it owns menu rows now, so the sweep
demands one be dispatched). Two tests are new (Appendix C): a switch drives what it is wired
to, through its menu, by a press, by a copy, until its wire is cut; and a switch in a cell
feeds a formula.

### 3.3 U3: the ledger and the close

Nothing that runs changes. Its patch rewords two comments in `src/` that the backlog asks
of the next arc that edits `src/` (the drag's charging ring "cursor-anchored"), makes two
sentences of `src/dataflow/CLAUDE.md` true of the code as it then stands, and banks a byte
ceiling. Then the notes: `docs/BACKLOG.md`'s §13 line leaves (closed items are moved to this
plan's ledger); its line about the offer on connect keeps standing with its pointer
corrected (`ControllerWdgt.coffee:53` is `Wiring.wireTo`); the survey marks §13 done; §11's
items are filed; the gauntlet; the archive.

---

## 4. The argument

### 4.1 Why an object the widget answers

The house has one rule for a behaviour shared across unrelated branches: "a base class, an
appearance, a plain collaborator class … or a question asked of the object that owns the
fact" (`Fizzygum/CLAUDE.md`; `docs/architecture/widget-authoring-guidelines.md` §16). There
are no mixins. A base class fits when the sharers are one branch; the widgets that have a
value are not (a switch is a `Widget`, a text field a `PanelWdgt`). Putting the thirty-odd
members on `Widget` itself would give every widget in the system the wire verbs and their
menus, most of which could never use them, on a class of some seven thousand lines already.
A collaborator gives the members ONE home and gives `Widget` one method.

### 4.2 Why the object keeps nothing

If the `Wiring` held the list, a widget would hold a `Wiring`, and the list would be saved
and copied THROUGH it: the saved form of every wire would change, the duplicator and the
serializer would each need to know the new object, and the storage graph would reach the
wires by a second hop. With the list on the widget, the `Wiring` is a view: made at each
ask, never saved, never copied, never out of step. This is `EdgeDocks`' shape exactly, and
it is why the mixin plan's cost for the collaborator ("change the snapshot format") is not
paid here.

### 4.3 Why `producesPinKind` is the test

The alternative tests were: an explicit `canDrive: true`; the presence of a principal pin;
answering for every widget. The first is a second declaration that can disagree with the
kind. The second is wrong: a principal pin says a widget HAS a value to read, not that it
tells anyone when the value moves (a class must fire where the value is written, and only
its author can add that line). The third offers "Connect" on widgets that never fire, a row
that does nothing forever. The kind is already what the "Connect to" chooser needs to filter
a target's pins, so a class that drives must name it anyway; nothing new is declared.

### 4.4 Why the offer on connect defaults to a fire

Four of six classes wrote the same hook to say "tell the new wire my value". That is the
plain case, and a plain case stated four times is a rule waiting to be forgotten the fifth
time (the switch would have been the fifth). The two that differ keep the hook, which now
reads as what it is: the exception.

### 4.5 Why the switch only

The owner ruled it. The reasons under the recommendation: the switch is the one widget
outside the family that already has a single value, a pin on it and a funnel that tells the
engine, so it needs three lines and no new idea; the text field's inner text drives already
(a person connects the text); a scrolling view and a sheet have no single value (§0.4, 4).

### 4.6 Why now

The last arc made the pattern cheap: `EdgeDocks` proved the shape (an object answered at
each ask, holding only its owner) end to end, tests and gates included, the day this plan
was written; and the base class is at its smallest, seven subclasses and no type test on it
anywhere. Each
further widget that gets a value in the meantime would do what the switch did: half of it by
hand.

---

## 5. Measured

Taken 2026-12-30 on this machine. MEASURED means the authoring session ran the command and
read its kept line; READ means it read the code. Where a line is quoted, it is the run's own.

### 5.1 The tree the plan starts from

- Fizzygum `5fa02b88`, Fizzygum-tests `68f30a0794`, both clean and level with origin; 693
  SystemTests (`fg status`).
- MEASURED: seven classes extend `ControllerWdgt` directly
  (`grep -rl 'extends ControllerWdgt' Fizzygum/src --include='*.coffee'`); the file is 648
  lines; nothing in either repository tests a widget's type against it.
- MEASURED: a switch does not drive, and is not live in a cell. The two new tests, played on
  the tree of U1 (where the switch is as it is today), fail by
  `a switch answers its wiring — expected: true found: false`,
  `a MenuWdgt has no row labelled "Connect" (its rows: "Color…", "Transparency…", "Resize/move…", "Duplicate", …)`,
  `the cell wired the switch to itself — expected: 1 found: 0`,
  `B1 follows the press — expected: 1 found: 0` and
  `C1 follows the press — expected: on found: off`.

### 5.2 Where it was proven

Appendix A.2 has the method. Proving clones: Fizzygum `base` = `5fa02b88`, tags `u1`, `u2`,
`u3`; Fizzygum-tests `base` = `68f30a0794`, tags `u1`, `u2`. The rehearsal: §5.7.

### 5.3 U1 (the proving clones)

- **What a class answers** (`prototype/probes/members.js`, the member names reachable from an
  instance, on the build before the plan and on the plan's; `results/members-diff.txt`):

  | an instance of | names before | after | gone | joined |
  |---|---|---|---|---|
  | `StringWdgt` | 758 | 723 | 36: the wire members, `updateTarget`, `reactToTargetConnection`, and `Widget`'s two | `wiring` |
  | `SimpleTextWdgt` | 808 | 773 | the same 36 | `wiring` |
  | `SliderWdgt` | 612 | 577 | the same 36, and `_canReflectPin` | `wiring`, `canReflectPin` |
  | `RectangleWdgt` | 532 | 532 | `openTargetPropertySelector`, `_popUpTargetPropertyMenu` | `wires`, `wiring` |
  | `ToggleButtonWdgt` | 544 | 544 | the same two | the same two |

  The switch's row is the same on the build of U2: `producesPinKind` and
  `addWidgetSpecificMenuEntries` are names every widget answers already, so U2 adds none, and
  no inspector picture of a switch could move by it.
- **Pictures.** Fifteen tests' pictures of an inspector's or the code browser's lists move
  (the rehearsal's step 5 and its green presuite hold the list exact: §5.7); captured on
  both pointers at both densities: 36 pictures replaced, 144 references. Every one LOOKED at
  cropped to its changed box, old beside new (§7.1 step 6 says what they show); under a
  finger the same boxes and the same counts of differing pixels.
- **The presuite**:
  `PRESUITE EXIT=0 OK — static:PASS(205s) dpr1:PASS(155s) script:PASS(125s) apps:PASS(117s) parts:PASS(90s) menusweep:PASS(23s) pinsweep:PASS(8s) graph:PASS(14s) paint:PASS(151s) refs:PASS(1s) census:PASS(9s) serialization:PASS(170s) fracplane:PASS(7s) total=367s`;
  `tests: 693 | failed: 0 | gate-violations: 0 | shards complete: 5/5`;
  `scripting-api-gate: OK … (124 marked call(s), 124 made straight by 21 scriptingApi test(s) …)`.
  (A first run failed at `lint`: a backtick in a comment added to a macro ended its template
  literal. §0.5's "Never" list has the rule.)
- **By finger**: `tests: 674 | failed: 0 | gate-violations: 0 | shards complete: 8/8`.
- **Plants**: `PLANT CHECK OK: 11 plants, each seen failing by its claim`. Two were first
  recorded NOT HELD by any candidate test; each is held by a rig (the graph rig's
  "1. target death prunes the living producer wire record (sever-at-death)"; the
  serialization rig's `spreadsheet.roundtrip.scrollBarsFollow`), which the checker now runs.
- **Every axis**: 24 tests on 13 axes, twice each: every play passed, or was skipped by the
  test's own declaration, but the four plays of two tests at `--speed=normal`, which fail
  the same way on the tree before the plan (§5.6).

### 5.4 U2 (the proving clones)

- The two new tests fail before the source change by their own claims (§5.1) and pass after
  it; with no reference yet, each then fails only by `FAIL - no screenshots like this one`.
- Their eight dpr-1 pictures LOOKED at (§7.2 step 6). The first capture of the switch test
  showed no text: the readout stood under the switch. It stands to the switch's left now, and
  the pictures show `0` beside `OFF`, then `1` beside `ON`.
- **Followers**: the two tests ahead of `SystemTest_macroAnalogClockInspectEdit`, on both
  pointers and both drives: four runs, exit 0, no `WORLD_INVENTORY_` line.
- **Every axis**: `AXIS MATRIX OK: 117 plays, 3 test(s) × 13 axes × 3`.
- **Plants**: `PLANT CHECK OK: 4 plants, each seen failing by its claim` (U2's alone; the
  rehearsal plays all fifteen).
- **The presuite**:
  `PRESUITE EXIT=0 OK — static:PASS(274s) dpr1:PASS(113s) script:PASS(129s) apps:PASS(120s) parts:PASS(101s) menusweep:PASS(69s) pinsweep:PASS(15s) graph:PASS(18s) paint:PASS(141s) refs:PASS(1s) census:PASS(25s) serialization:PASS(190s) fracplane:PASS(12s) total=387s`;
  `tests: 695 | failed: 0 | gate-violations: 0 | shards complete: 5/5`: no picture of another
  test moved;
  `MENU CLICK SWEEP OK (9729 items + 167 prompt OKs across 1285 menus; 24/24 menu contributors reached; …)`.
- **By finger**: `tests: 676 | failed: 0 | gate-violations: 0 | shards complete: 8/8`.

### 5.5 U3 (the proving clones)

- The three audits on the 42 touched tests:
  `✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 42 tests`,
  `✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 42 tests`,
  `✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout schedules during paint across 42 tests`.
- The production tree: `HOMEPAGE EXIT=0 OK`.
- `close-notes.py` on the clone printed the line §7.3 step 6 quotes; `fg doc-narration` then:
  `OK — … BACKLOG.md 423 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-tests/CLAUDE.md 69206 of 69206 bytes.`
- **The gauntlet**, on the proving clones at `u3`, alone on the machine, 34 legs of 34 in 63
  minutes:
  `GAUNTLET EXIT=0 OK — static:PASS(111s) dpr1:PASS(501s) script:PASS(444s) apihold:PASS(462s) dpr2:PASS(519s) webkit:PASS(531s) apps:PASS(149s) parts:PASS(139s) menusweep:PASS(69s) pinsweep:PASS(15s) graph:PASS(22s) selftests:PASS(2313s) paint:PASS(488s) tiernaming:PASS(482s) settle:PASS(960s) capstone:PASS(444s) refs:PASS(179s) revisits:PASS(488s) census:PASS(19s) serialization:PASS(185s) storage:PASS(476s) islandtruth:PASS(510s) vmtruth:PASS(486s) finger:PASS(773s) dpr2-script:PASS(390s) webkit-script:PASS(543s) paint-script:PASS(404s) tiernaming-script:PASS(379s) settle-script:PASS(881s) capstone-script:PASS(399s) revisits-script:PASS(398s) storage-script:PASS(349s) islandtruth-script:PASS(410s) vmtruth-script:PASS(410s) total=3773s`.
  Every replay of the suite in it reads `tests: 695 | failed: 0` (the finger leg 676). Its
  `apihold` leg holds the new call: `[108/124] Widget.wiring: noticed by SystemTest_scriptWirePinByItsLabel`.
  Its `vmtruth` legs: `no destroyed widget has a retaining heap edge, post-GC heap floor flat`
  (a `Wiring` made at each ask keeps no widget alive).

### 5.6 Found beside the plan (each on the tree BEFORE it; none is caused or cured by it)

- **A copied or loaded circuit is dead past its calculating node.** MEASURED
  (`prototype/probes/copied-circuit.js`, `results/copied-circuit-before-the-plan.json`): a
  slider wired to a calculating node (twice its input) wired to a text, in one panel. The
  slider at 10: the node's output 20, the text `20`. The panel copied whole, the copy's
  slider set to 33: the copy's node computes 66, and the copy's text still reads `20`. The
  panel saved and loaded, the loaded slider set to 44: the node computes 88, the text reads
  `20`. A wire made afresh on the copy's node, then its slider set to 55: both of the node's
  texts read `110`. READ: the engine's edges are derived from a widget's wire list when a
  wire is made and at a fire (`DataflowEngine.ensureWireEdges`, called by `Wiring` alone); a
  calculating node tells the engine by `markStale` directly (`PatchNodeWdgt.updateTarget`),
  so the wires that came with it are never in the engine's index. The same on the build of
  U2 (the plan moves that code and changes none of it). Filed by U3 (§11). The switch does
  not share it: its funnel fires its wiring, and
  `SystemTest_macroASwitchDrivesWhatItIsWiredTo` holds a copied switch's wire delivering.
- **`SystemTest_macroSheetScrollIndicators` fails played alone at `--speed=normal`**, by
  `no sampled point of a FrameGripWdgt meets a press — something else covers every one`, on
  the tree before the plan (one play) and on U1's (two of two). Green at the suite's speed
  on every other axis. What covers the grip was not identified. Filed by U3.
- **`SystemTest_macroWrappingTextFieldResizesOK` reads TEST FAILED played alone at
  `--speed=normal`**, with no failing line: READ, the single runner waits 120 s for a test to
  finish (`scripts/run-macro-test-headless.js`), and this test at that speed plays longer.
  On the tree before the plan too. Noted in the plan's ledger, not queued: no leg plays that
  speed.

### 5.7 The rehearsal (fresh clones, the patches as shipped, this plan's own steps)

Taken 2026-12-31, 00:08 to 01:01, on fresh clones of both repositories at the base commits,
under a second scratch folder shaped like the workspace (what the real checkouts hold outside
git, the fonts, the vendored canvas and the `node_modules`, linked in). This plan's folder
was placed in the clone and its notes filed (`file-notes: BACKLOG.md (3 edits), the survey (3 edits)`),
committed as the plan's own commit; then every step of §7 was run as written, `fg` on its
test rails, the patches applied as shipped. Each line below is the run's own.

- **U1.** Step 1: Fizzygum 39 ` M`, 1 ` D`, 1 `??`; tests 45 ` M`. Step 2: the grep printed
  nothing; the ceiling read 422. Step 3: `BUILD EXIT=0 OK` (50 s). Step 4: 15 of 15 tests
  `mouse rc=0 finger rc=0` (435 s); the tests repository then showed 288 `??`, 288 ` D` and
  the 45 ` M` of the patch: no record of an unchanged picture changed. Step 5:
  `results/moved-references-u1.json` was derived from THESE captures (144 entries, each
  replacing one), and the check printed
  `unit u1, expected: 144 pictures added (0 a new test's), 144 replaced; 0 test(s) removed whole (0 pictures gone with them)`
  and `OK — the references that moved are the ones measured, each with its hash, and no other`.
  Step 6: 36 crops a pointer, the same boxes and the same counts of differing pixels under
  the mouse and under a finger. Steps 7 and 9, side by side (787 s):
  `AXIS MATRIX OK: 620 plays, 24 test(s) × 13 axes × 2, 2 known before the plan and not played`
  (four rows SKIP: `SystemTest_macroTwoEditsOnOneRingInOneCycle` is mouse-only by its own
  declaration, on the four finger axes) and
  `PLANT CHECK OK: 11 plants, each seen failing by its claim`. Step 10:
  `PRESUITE EXIT=0 OK — static:PASS(265s) dpr1:PASS(149s) script:PASS(155s) apps:PASS(130s) parts:PASS(110s) menusweep:PASS(31s) pinsweep:PASS(15s) graph:PASS(21s) paint:PASS(131s) refs:PASS(2s) census:PASS(16s) serialization:PASS(205s) fracplane:PASS(17s) total=404s`;
  `tests: 693 | failed: 0 | gate-violations: 0 | shards complete: 5/5`;
  `124 marked call(s), 124 made straight by 21 scriptingApi test(s)`;
  `MENU CLICK SWEEP OK (9279 items + 165 prompt OKs across 1276 menus; 23/23 menu contributors reached; …)`;
  by finger `tests: 674 | failed: 0 | gate-violations: 0 | shards complete: 8/8` (102 s).
  Step 11: tests staged as 279 `A`, 279 `D`, 9 `R`, 45 `M`; Fizzygum as 39 `M`, 1 `D`, 1 `A`.
- **U2.** Step 0, on the tree of U1: the first test `FAIL (assertion) … a switch answers its wiring — expected: true found: false`;
  the second `… the cell wired the switch to itself — expected: 1 found: 0`,
  `… B1 follows the press — expected: 1 found: 0` and
  `… C1 follows the press — expected: on found: off`. Step 1: Fizzygum 3 ` M`; tests 1 ` M`
  and 2 `??`. Step 3: `BUILD EXIT=0 OK` (49 s). Step 4: 2 of 2 tests
  `mouse rc=0 finger rc=0` (168 s). Step 5: `results/moved-references-u2.json` derived from
  these captures (16 entries, none replacing), and the check printed
  `unit u2, expected: 16 pictures added (16 a new test's), 0 replaced; 0 test(s) removed whole (0 pictures gone with them)`
  and its `OK — ` line. Each of the four shots has ONE hash under the mouse and under a
  finger. Steps 7, 8 and 9, side by side (142 s):
  `AXIS MATRIX OK: 117 plays, 3 test(s) × 13 axes × 3`; the four follower runs exit 0, no
  `WORLD_INVENTORY_` line; `PLANT CHECK OK: 15 plants, each seen failing by its claim`.
  Step 10:
  `PRESUITE EXIT=0 OK — static:PASS(256s) dpr1:PASS(150s) script:PASS(145s) apps:PASS(126s) parts:PASS(108s) menusweep:PASS(73s) pinsweep:PASS(9s) graph:PASS(15s) paint:PASS(136s) refs:PASS(1s) census:PASS(23s) serialization:PASS(195s) fracplane:PASS(7s) total=395s`;
  `tests: 695 | failed: 0 | gate-violations: 0 | shards complete: 5/5`;
  `MENU CLICK SWEEP OK (9729 items + 167 prompt OKs across 1285 menus; 24/24 menu contributors reached; …)`;
  by finger `tests: 676 | failed: 0 | gate-violations: 0 | shards complete: 8/8` (107 s).
  Step 11: tests staged as 36 `A`, 1 `M`; Fizzygum as 3 `M`.
- **U3.** Step 1: 4 ` M`. Step 2: `BUILD EXIT=0 OK` (57 s). Step 3: `HOMEPAGE EXIT=0 OK`
  (125 s). Step 4: the three `GATE PASSED` lines of §5.5, each `across 42 tests` (171 s in
  all). Step 5: the probe printed `"copyAfterDrive"` with `"nodeOutput": 66` and
  `"text": "20"`, and `"loadedAfterDrive"` with `"nodeOutput": 88` and `"text": "20"`. Step
  6: `close-notes: BACKLOG.md (3 items out, 2 lines reworded, 3 filed), the survey (4 edits), the plan's ledger (3 items)`.
  Step 7: `fg doc-narration` printed one line, beginning `OK — `, with
  `Fizzygum-tests/CLAUDE.md 69206 of 69206 bytes`. Step 9: the folder moved; the old path
  is named nowhere outside it in either repository; staged as 6 `M` and 57 `R`. Not run in
  the rehearsal: step 8, the gauntlet, and the words of step 9 that are the executor's (the
  archive stamp, the index line, the memory note).
- **The gauntlet's trees are the rehearsal's.** The gauntlet ran on the proving clones
  (§5.5). At the rehearsal's `u2` the tests repository's `tests`, `scripts`,
  `Automator-and-test-harness-src` and `CLAUDE.md` are the proving clones' object for object
  (`git rev-parse u2:tests` prints one tree in both, every picture and record in it), and at
  `u3` so are Fizzygum's `src`, `buildSystem`, `NOMENCLATURE.md`, `docs/architecture`,
  `docs/specs` and `docs/BACKLOG.md`.
- **What the rehearsal changed in this plan**: no patch, no tool, no list. One sentence of
  §7 (step 11: git shows some staged picture pairs as renames).

---

## 6. Decisions

### 6.1 Ruled by the owner, 2026-12-30 (each was the author's recommendation)

| # | the question | the ruling |
|---|---|---|
| 1 | What makes a widget able to drive another? | **Its having a value, not its parent class.** `ControllerWdgt` goes; a widget that says what kind of value it produces can drive. |
| 2 | Which widgets gain the ability now? | **The switch button only.** In developer mode its menu ends with "Connect", as a slider's does, and in a spreadsheet cell it becomes live. The text field waits (the text inside it already drives). A scroll position and a sheet stay out. |
| 3 | How does a program say it? | **`slider.wiring().wireTo(text, "setText")`** (today `slider.wireTo(text, "setText")`): the wire verbs live on one helper that a widget with a value answers, the same shape as a host's docks. |

The owner's standing word, the same day and before: no support for old saved worlds, no
legacy path, no backwards compatibility.

### 6.2 Still the owner's

Nothing. §11 lists what is filed for a later word.

### 6.3 Settled by the author inside those rulings (say if any should be otherwise)

1. **The test is the declared kind.** `Widget.wiring` answers when `producesPinKind` is set
   (§4.3). No new declaration.
2. **A wire just made is told the value by a fire, unless the widget has its own offer**
   (§4.4). Four classes lose a one-line hook; behaviour is the same for each of the six.
3. **The one-line `updateTarget` forwarders are gone** from the five classes that had one;
   their callers say `@wiring().fire()`. `PatchNodeWdgt` and `FanoutWdgt` keep theirs, which
   do more.
4. **Four members are renamed as they move**: `fire`, `addMenuEntriesTo`,
   `ensureTrackingEdges`, `trackingWire`; and the slider's `canReflectPin` loses its
   underscore. Every verb a program or a test calls keeps its name.
5. **`Widget.wiring` is a scripting-API call** (marked `# scripting API`): it is the call
   ruling 3 has a program make. Its test says what answers one and what answers none.
6. **`Example3DPlotWdgt.reactToTargetConnection` is deleted**: nothing could call it.
7. **In the tests' metadata the class tag `"ControllerWdgt"` becomes `"Wiring"`** (twelve
   tests).
8. **The switch's value on the wire is the index it shows** (0, 1, … ), a number, as its pin
   already says. No boolean kind is introduced (the pin's own comment argues it: a switch is
   n-way).
9. **A switch tells a wire at every change of its button, by any path**: a press, a value
   driven into it, the reset to its first button when it is added somewhere. This is what its
   pin already promised (`announces: true`); the wire now carries it.
10. **A copy of a wired switch drives what the first one drives**, as a copied slider does:
    a wire is its widget's own record and is copied with it. A copy shows its first button
    when it lands and says so down its wire.
11. **U3 rewords two comments about the drag's charging ring**: `docs/BACKLOG.md` asks it of
    the next arc that edits `src/`, and this is that arc.
12. **A defect found beside the plan is filed, not fixed**: a copied or loaded circuit is
    dead past its calculating node (§5.6). It predates the plan, the plan neither causes nor
    cures it, and its fix is a change of behaviour outside the three rulings. §11 says where
    the fix would stand.


---

## 7. The units

U1 and U2 each close on a green presuite and a green suite by finger; U3 closes on the one
gauntlet. A unit is two commits, the tests repository first, each with the message file this
plan ships (`PLAN/messages/`), ended by your attribution lines. (U3 has no tests commit.)

**If a patch does not apply**, the tree moved since this plan was cut. Do not force it
(`--3way`, `--reject`) and do not edit it. Appendix B says, file by file, what each patch
does; where a hunk's context moved but the method it changes stands, make the same edit by
hand, then go on. Where what the patch changes is no longer there, stop and report.

**The numbers that move.** `Widget`'s method ceiling, 423 to 422
(`buildSystem/check-complexity-ratchets.js`, U1, down, its dated reason beside it); one entry
out of `buildSystem/kept-public-allowlist.txt` (U1); the byte ceiling of
`Fizzygum-tests/CLAUDE.md`, 69207 to 69206 (`buildSystem/check-doc-narration-baseline.json`,
U3, banking the byte U1's edit of that file gave back: between U1 and U3
`ROOT/fg doc-narration` prints, under its `OK — ` line, `IMPROVED — bank it …`, and exits 0).
No other ceiling, baseline or gate changes in this plan. A gate that prints any other number
is a finding: stop and report.

**The counts.** 693 tests before U1 and after it; 695 after U2 (two new). By finger: 674,
then 676.

**A command's working directory.** A script of the tests repository is run as
`cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests && node scripts/…` in ONE
command (the guard hook refuses a tests script run from another repository, and refuses a
command whose text holds `node scripts/…` after a `cd` elsewhere, a here-document's text
included). Give `--prelude=` and `--tests-repo=` absolute paths. The plan's own programs
(`PLAN/prototype/*.js`, `*.sh`) are run by absolute path from anywhere.

### The loop of U1 and U2 (eleven steps; `uN` is `u1` or `u2`)

1. **Apply.** `git -C ROOT/Fizzygum apply --check PLAN/patches/uN-fizzygum.patch`, then the
   same without `--check`; then both for `git -C ROOT/Fizzygum-tests` with
   `PLAN/patches/uN-tests.patch`. `git status --short` of each repository shows what the
   unit's section says.
2. **Read** the unit's source diff against Appendix B: every file listed is changed, and no
   other.
3. **Build.** `ROOT/fg build > /tmp/fg-build-run.log 2>&1`, in the background;
   `/tmp/fg-build.verdict` reads `BUILD EXIT=0 OK`. The build runs every static gate.
4. **Capture** the pictures the unit lists, on both pointers:
   `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=PLAN/prototype/results/uN-pictures.txt > /tmp/uN-capture.log 2>&1`,
   in the background. The log holds one line a test, each `<name> mouse rc=0 finger rc=0`.
   A capture cleans and writes again EVERY reference of the test it captures. A picture that
   did not change keeps its name (the name carries the pixels' hash) and its `.png`; its
   `.js` record also holds the capturing machine's display (provenance, no part of a
   picture's identity), so it shows ` M` where the record was last captured on another
   display. Commit such records as they come (the rehearsal saw none).
5. **Check what moved.** `node PLAN/prototype/check-moved-references.js --unit=uN`: its line
   beginning `unit uN, expected:` is the one the unit's section quotes, and its last line
   begins `OK — `. A picture that moved and is not listed, or a listed one with another hash,
   is a FINDING: stop and report. Never capture over it.
6. **LOOK.** U1: `node PLAN/prototype/crop-replaced-references.js --out=/tmp/u1-crops`, then
   `--out=/tmp/u1-crops-finger --pointer=finger`: one PNG a replaced picture, the old crop
   left, the new right. Read each; §7.1 says what it must show. U2 replaces no picture: open
   each new test's four pictures
   (`ROOT/Fizzygum-tests/tests/<name>/automation-assets/…/ceilPixRatio_1/*.png` and its
   `finger/` folder), and read them against the test's own words (Appendix C).
7. **Every axis.**
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 --known=PLAN/prototype/results/axis-known.txt --from=PLAN/prototype/results/uN-axis-tests.txt > /tmp/uN-axis.log 2>&1`,
   in the background (in U1 say `--times=2`: its 24 tests change no step, and two plays an
   axis take a quarter of an hour). Its last line is the unit's `AXIS MATRIX OK: …`.
   (`axis-known.txt` names two plays that fail on the tree before this plan, each with why:
   §5.6. They are not played, and are printed as `KNOWN`.)
8. **Followers** (U2 only: U1 adds no test). Four runs from `Fizzygum-tests`:
   `node scripts/run-sequence-headless.js SystemTest_macroASwitchDrivesWhatItIsWiredTo SystemTest_macroASwitchInACellFeedsAFormula SystemTest_macroAnalogClockInspectEdit >> /tmp/u2-followers.log 2>&1`,
   then with `--pointer=finger`, with `--drive=script`, and with both. Each exits 0, and
   `grep -c WORLD_INVENTORY_ /tmp/u2-followers.log` prints 0.
9. **Plants.**
   `node PLAN/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN > /tmp/uN-plants.log 2>&1`,
   in the background. Its last line is the unit's `PLANT CHECK OK: <n> plants, each seen failing by its claim`.
   A plant that leaves its test passing means a rule nothing holds: stop and report.
   Steps 7, 8 and 9 may run side by side, as the rehearsal ran them (8 browsers, 1 and 6);
   step 10's two runs each run alone.
10. **The gate.** `pgrep -lf legacyScreenSaver` prints nothing (else `pkill -f legacyScreenSaver`).
    `ROOT/fg presuite > /tmp/fg-presuite-run.log 2>&1`, in the background:
    `/tmp/fg-presuite.verdict` reads `PRESUITE EXIT=0 OK`, every leg `PASS`, and
    `/tmp/fg-dpr1.log` holds the unit's test count with `failed: 0`. Then, from
    `Fizzygum-tests`:
    `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/uN-finger.log 2>&1`,
    in the background: exit 0, the unit's finger count, `failed: 0`.
11. **Commit**, the tests repository first. Copy `PLAN/messages/uN-tests.txt` to
    `/tmp/msg.txt`, append a blank line and your attribution lines,
    `git -C ROOT/Fizzygum-tests add -A`, read `git status --short` against the unit's
    section, `git -C ROOT/Fizzygum-tests commit -F /tmp/msg.txt`. Then the same for
    `ROOT/Fizzygum` with `PLAN/messages/uN-fizzygum.txt`. (Once staged, git shows some of a
    replaced picture's two files as a rename, `R`, where it showed a ` D` and a `??`: the
    rehearsal's U1 staged as 279 `A`, 279 `D`, 9 `R` and 45 `M`.)

### 7.1 U1: a widget's wires are an object it answers

Both repositories. What a person can meet change: nothing.

1. Apply `u1-fizzygum.patch` and `u1-tests.patch`. Fizzygum: 39 ` M`, 1 ` D`
   (`src/basic-widgets/ControllerWdgt.coffee`) and 1 `??` (`src/basic-widgets/Wiring.coffee`).
   Tests: 45 ` M` (`CLAUDE.md`, two rigs, and 42 files of 26 tests).
2. Read against Appendix B.1. `src/basic-widgets/Wiring.coffee` whole: its header is the
   reference for §3.1. Then
   `grep -rn 'ControllerWdgt\|_fireConnection\|_addTargetConnectionMenuEntries' ROOT/Fizzygum/src ROOT/Fizzygum-tests/tests ROOT/Fizzygum-tests/scripts ROOT/Fizzygum-tests/Automator-and-test-harness-src --include='*.coffee' --include='*.js' --include='*.md'`
   prints nothing, and in `buildSystem/check-complexity-ratchets.js` `Widget`'s ceiling reads
   422.
3. Build: `BUILD EXIT=0 OK`.
4. Capture the fifteen tests of `u1-pictures.txt` (about 7 minutes).
5. `check-moved-references.js --unit=u1`:
   `unit u1, expected: 144 pictures added (0 a new test's), 144 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
   Tests: 288 ` D` and 288 `??` more (144 references, each a `.js` and a `.png`: 36 pictures
   on two pointers at two densities).
6. LOOK. Every one of the 36 is a picture of an inspector's or the code browser's list, and
   what differs is where a list's rows stand or which rows it shows; no widget outside those
   lists differs. What each must show:
   - **A text's member list** (`macroInspectorScrollbarUnplugged` 2 to 4,
     `macroInspectorGreyedVerbsSayWhy`, `macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways` 3,
     `macroDuplicatedInspectorDrivesCopiedTargetOnly` 2 and 3,
     `macroFindInCodeFromASelectedName` 2 and 3, and the others of the fifteen): the same
     rows a few pixels to one row away from where they stood, a scrollbar's thumb a few
     pixels shorter or moved. A text answers 35 fewer members (§5.3), so its list is
     shorter and a row reached by scrolling lands elsewhere.
   - **`macroInspectorCodePaneRunsAgainstItsSubject` image_3**: besides the member list's
     rows, the class header's superclass button reads `Widget` where it read
     `ControllerWdgt`.
   - **`macroCodeBrowserWalksPackageClassCategoryMethod` image_1**: the class list's rows
     2 px higher.
   - **`macroInspectorResizingOKEvenWhenTakenApart` 3 and 4**: in the short list the
     selected `selectAll` row stands about 25 px lower, so most of it is below the list's
     lower edge. The test resizes a taken-apart inspector and holds that its parts follow;
     it holds nothing about which row shows, and the row is selected as before.
   A picture that shows anything else (a row missing from a wire menu, a text unrendered, a
   widget moved) is a FINDING.
7. Axis matrix (`--times=2`) over the 24 tests of `u1-axis-tests.txt` (the fifteen whose
   pictures move and the nine whose calls are respelled): `AXIS MATRIX OK: 620 plays, 24 test(s) × 13 axes × 2, 2 known before the plan and not played`.
8. No followers: U1 adds no test.
9. Plants: `PLANT CHECK OK: 11 plants, each seen failing by its claim` (Appendix A.3 lists
   them; two are held by a rig, which the checker runs with the plant on its rail).
10. Presuite: `PRESUITE EXIT=0 OK`, 693 tests, `failed: 0`; in `/tmp/fg-script.log`,
    `scripting-api-gate: OK` with `124 marked call(s), 124 made straight by 21 scriptingApi test(s)`;
    `/tmp/fg-menusweep.log` ends `MENU CLICK SWEEP OK (… 23/23 menu contributors reached; …)`.
    By finger: 674, `failed: 0`.
11. Commit (`u1-tests.txt`, then `u1-fizzygum.txt`).

### 7.2 U2: the switch button drives

Both repositories. What a person can meet change: items 1 and 2 of the head's list.

0. **Before applying the source patch, see the new tests fail.** Apply `u2-tests.patch`
   alone, then from `Fizzygum-tests`:
   `node scripts/run-macro-test-headless.js SystemTest_macroASwitchDrivesWhatItIsWiredTo`
   prints `FAIL (assertion) … a switch answers its wiring — expected: true found: false`,
   and `node scripts/run-macro-test-headless.js SystemTest_macroASwitchInACellFeedsAFormula`
   prints `FAIL (assertion) … the cell wired the switch to itself — expected: 1 found: 0`
   and `… B1 follows the press — expected: 1 found: 0`. (They also lack their pictures
   until step 4.) A new test that passes before its change proves nothing: if either does,
   stop and report.
1. Apply `u2-fizzygum.patch`. Fizzygum: 3 ` M` (`src/SwitchButtonWdgt.coffee`,
   `src/spreadsheet/CLAUDE.md`, `docs/architecture/widget-authoring-guidelines.md`). Tests
   (applied in step 0): 1 ` M` (`scripts/menu-click-sweep-headless.js`) and 2 `??` (the two
   test folders).
2. Read against Appendix B.2.
3. Build: `BUILD EXIT=0 OK`.
4. Capture the two tests of `u2-pictures.txt` (about 3 minutes).
5. `check-moved-references.js --unit=u2`:
   `unit u2, expected: 16 pictures added (16 a new test's), 0 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
   No picture of another test moves: a switch answers the same member names before and
   after (§5.3).
6. LOOK at the eight dpr-1 pictures (four a pointer):
   - `macroASwitchDrivesWhatItIsWiredTo` image_1: on the bare desktop, a `0`, and to its
     right a white button reading `OFF`; image_2: a `1`, and the button reads `ON`.
   - `macroASwitchInACellFeedsAFormula` image_1: the sheet's window, cell A1 holding a
     button reading `Off`, B1 `0`, C1 `off`; image_2: `On`, `1`, `on`, cell A1 selected and
     the formula bar showing the switch's source.
7. Axis matrix over the three tests of `u2-axis-tests.txt`:
   `AXIS MATRIX OK: 117 plays, 3 test(s) × 13 axes × 3`.
8. Followers: four runs, each exit 0, no `WORLD_INVENTORY_` line.
9. Plants (`--unit=u2` plays U1's too):
   `PLANT CHECK OK: 15 plants, each seen failing by its claim`.
10. Presuite: `PRESUITE EXIT=0 OK`, 695 tests, `failed: 0`; `/tmp/fg-menusweep.log` ends
    `MENU CLICK SWEEP OK (… 24/24 menu contributors reached; …)`. By finger: 676,
    `failed: 0`.
11. Commit (`u2-tests.txt`, then `u2-fizzygum.txt`).

### 7.3 U3: the ledger, the closing checks, the close

Fizzygum only.

1. **Apply** `git -C ROOT/Fizzygum apply --check PLAN/patches/u3-fizzygum.patch`, then
   without `--check`: 4 ` M` (Appendix B.3: two comments about the charging ring, which
   `docs/BACKLOG.md` asks of the next arc that edits `src/`; two sentences of
   `src/dataflow/CLAUDE.md`; the banked byte ceiling).
2. **Build**: `BUILD EXIT=0 OK`.
3. **The production tree.** `ROOT/fg homepage > /tmp/fg-homepage-run.log 2>&1`, in the
   background: `/tmp/fg-homepage.verdict` reads `HOMEPAGE EXIT=0 OK`. (It builds the
   production profile, runs its smoke, and puts the dev build back. `Wiring` is core, so it
   is in the production image; the smoke's snapshot round trip is the one check that loads a
   world on that tree.)
4. **Three audits on the tests this plan touched**, from `Fizzygum-tests`, one at a time,
   each in the background:
   `L="$(paste -sd, /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/wires-for-any-value-widget/prototype/results/touched-tests.txt)"; node scripts/tier-naming-audit/tier-naming-gate.js --tests=$L > /tmp/u3-tiernaming.log 2>&1`,
   then the same with `node scripts/notification-settle-audit/settle-gate.js` and with
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exits 0 and prints a line
   beginning `✓` that says `GATE PASSED`. Exit 2 means the run measured nothing: report it,
   it is no pass. (The gauntlet runs all three on the whole suite; these find a fault in
   minutes, with the test named.)
5. **The copied-circuit probe**, for the record of §5.6 (it changes nothing):
   `cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests && mkdir -p .scratch/wires-probe && cp /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/wires-for-any-value-widget/prototype/probes/*.js .scratch/wires-probe/ && node .scratch/wires-probe/copied-circuit.js`.
   It prints `"copyAfterDrive"` with `"nodeOutput": 66` and `"text": "20"`: the defect §11
   files stands as measured. If the text reads `66`, something fixed it since: leave the
   item out of step 6's filing (delete its line from `RESIDUE` in the script) and say so.
6. **The notes**, by one script:
   `python3 PLAN/prototype/apply/close-notes.py /Users/davidedellacasa/code/Fizzygum-all/Fizzygum <today as YYYY-MM-DD>`.
   It prints
   `close-notes: BACKLOG.md (3 items out, 2 lines reworded, 3 filed), the survey (4 edits), the plan's ledger (3 items)`.
   It moves the three `docs/BACKLOG.md` items this run closes into this plan's ledger
   (verbatim, each with how it closed: the survey's §13 line, this plan's "Execute it", and
   the charging ring's two comments), files §11's three items under the archived plan's
   name, rewords the two lines that name `ControllerWdgt.coffee:53` or the plan's old place,
   and stamps the survey's §13 done. It stops, changing nothing, if a line it expects is not
   there exactly once: then report.
7. `ROOT/fg doc-narration`: its first line begins `OK — `, and no `IMPROVED` line follows.
8. **The ONE gauntlet**, alone on the machine. `pgrep -lf legacyScreenSaver` prints nothing.
   `ROOT/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`, in the background (about 50 to 60
   minutes); `/tmp/fg-gauntlet.verdict` reads `GAUNTLET EXIT=0 OK`. If it is not green: stop
   and report, naming the leg, its tally (`FAIL` or `FAIL(passed-alone)`) and its kept log
   (`/tmp/fg-<leg>.parallel-fail.log`). Do not run it again in the hope that it passes.
9. **The close**, as `ROOT/.claude/skills/close-arc/SKILL.md` says, with this run's grant in
   place of its wait:
   - `git -C ROOT/Fizzygum mv docs/plans/wires-for-any-value-widget docs/archive/wires-for-any-value-widget`;
   - in the moved plan: an archive stamp ABOVE the status block, which stays, in the form of
     the first block of `docs/archive/screen-edge-docks/screen-edge-docks-plan.md`
     (`> **ARCHIVED <date> — CLOSED, COMPLETE, on one green gauntlet, <n> legs of <n>.**`,
     then each commit's sha, where the living rules stand, and the gauntlet's verdict
     line), and a section `## As built (<date>): what the plan did not foresee` before
     `## BACKLOG ledger`, saying everything that differed from this plan, or that nothing
     did;
   - one line in `docs/archive/INDEX.md`, above the line of `screen-edge-docks/` and in its
     form (`- **`wires-for-any-value-widget/wires-for-any-value-widget-plan.md`** — COMPLETE <date> (…). …`:
     how it was authored, then what stands now, in the present tense);
   - `git -C ROOT/Fizzygum grep -n 'plans/wires-for-any-value-widget'` and the same in
     `ROOT/Fizzygum-tests` print nothing outside the plan's own folder (the new tests'
     `provenance` names the plan by its name, not its path; the two U-messages of Fizzygum
     name the plan's path as it was when they were written, inside the plan's folder);
   - the memory note `wires-for-any-value-widget-arc.md` and its `MEMORY.md` line: done, the
     shas, and what the run learned;
   - `ROOT/fg doc-narration` again: `OK — `;
   - one commit of Fizzygum with `PLAN/messages/u3-fizzygum.txt` (now under
     `docs/archive/wires-for-any-value-widget/messages/`) and your attribution lines.
10. **NEVER PUSH.** Report: the commits of both repositories, the gauntlet's verdict line,
    everything that differed from this plan, and what §11 files. Your final report IS the
    end-of-arc review.

---

## 8. Verification, in one place

| when | what | green means |
|---|---|---|
| every build | the static gates (`ROOT/fg build`) | `BUILD EXIT=0 OK` |
| U1, U2 | `ROOT/fg presuite` (~6 min) | `PRESUITE EXIT=0 OK`, the unit's count, `failed: 0` |
| U1, U2 | the suite by finger, virtual clock (~2 min) | exit 0, the unit's finger count, `failed: 0` |
| U1, U2 | the plant check | `PLANT CHECK OK: <n> plants, each seen failing by its claim` |
| U1, U2 | the axis matrix | `AXIS MATRIX OK: …` |
| U2 | followers on both pointers and both drives | exit 0, no `WORLD_INVENTORY_` line |
| U3 | `ROOT/fg homepage`; three audits on the touched tests | `HOMEPAGE EXIT=0 OK`; `GATE PASSED` three times |
| U3 | ONE `ROOT/fg gauntlet` (~50 to 60 min) | `GAUNTLET EXIT=0 OK` |

The gauntlet is run once, at the close. Legs of it that hold this plan's risk and are not in
the presuite: `dpr2` and `webkit` (the 36 moved pictures at the other density and engine: the
captures write both densities, the axis matrix plays both engines), `finger` (WebKit, dpr 2),
`apihold` (the new `# scripting API` call `Widget.wiring` held by its no-op: one of
`SystemTest_scriptWirePinByItsLabel`'s claims fails), `vmtruth` and `storage` (a `Wiring` is
made at each ask and holds its widget: it must hold nothing past the call), and the audits'
whole-suite runs.

---

## 9. Risks, and what bounds each

| risk | what it would look like | what bounds it |
|---|---|---|
| A caller of a wire verb is missed | a `TypeError: x.wireTo is not a function` in a test, a rig or an app | the patch was made from a search of both repositories for every verb's name; the presuite's `apps`, `graph`, `serialization`, `menusweep` and `pinsweep` legs each call them from their own pages; all green on the proving clones and in the rehearsal (§5) |
| A picture moves that this plan does not list | step 5 of a unit's loop prints `NOT EXPECTED` | stop and report (§0.5, 7); never capture over it. The fifteen listed are inspectors' and the code browser's lists (§7.1) |
| The tree moved since the plan was cut and a patch does not apply | `git apply --check` fails | §7: Appendix B says what each hunk does; make it by hand where its method stands, stop where it does not |
| A class added since extends `ControllerWdgt`, or calls a moved member | the build's syntax gate or boot smoke fails, or `fg presuite`'s `static` leg prints an unresolved send | make that class say the three things of §3.1; after U1, `grep -rn 'ControllerWdgt\|_fireConnection\|_addTargetConnectionMenuEntries' ROOT/Fizzygum/src ROOT/Fizzygum-tests/tests ROOT/Fizzygum-tests/scripts ROOT/Fizzygum-tests/Automator-and-test-harness-src --include='*.coffee' --include='*.js' --include='*.md'` prints nothing |
| `Widget`'s method count differs from 422 | the complexity gate prints another count | another change touched `Widget`: set the ceiling to the count the gate prints, keep the dated reason, say so in the unit's report |
| A switch somewhere in chrome behaves differently | a test of a window's collapse switch or a toolbar's toggle fails | a fire with no wire is `markNonValueChange`, which wakes exactly whom `markStale` woke for an unwired widget (§1.1's fire); the whole suite passed on both pointers after U2 (§5) |
| The new tests are sensitive to load | `FAIL(passed-alone)` in the gauntlet | each was played on every axis three times and beside a follower (§5); each waits on `waitNoInputsOngoing` and reads a text's layout only after `waitForScreenshotReady` |

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

- **The wire members on `Widget`.** The survey's first wording ("wires on `Widget`"). It
  gives every widget thirty-odd members and a "Connect" block it cannot use, and lengthens
  the member list of every widget an inspector shows, where this plan shortens a text's and
  a slider's. The `wires` field alone is on
  `Widget`, where the saver, the duplicator and the storage graph read it.
- **The `Wiring` holding the list** (`widget.wiring.wires`). Changes the saved form of every
  wire and makes the collaborator something to save, copy and keep (§4.2). It was the mixin
  plan's stated cost of the idea; the view shape does not pay it.
- **Keeping `ControllerWdgt` and adding the collaborator beside it.** Two mechanisms. The
  mandate is to remove the second, not to soften it.
- **Forwarders on `Widget`** (`wireTo: -> @wiring().wireTo …`) so that no call site changes.
  They would be the thirty members again under another name, and the owner ruled the call a
  program makes (ruling 3).
- **A `canDrive` flag, or the principal pin, as the test** (§4.3).
- **The menu builder appending the "Connect" block for any widget with a wiring**, so that no
  class calls `addMenuEntriesTo`. A viewport merges its text's rows by calling the text's own
  hook; a block appended by the builder of the OUTER widget's menu would be lost there, and a
  class would no longer decide that its own rows come first. Each source appends the block,
  last, as today.
- **A boolean kind for the switch.** Its pin is a number by a recorded decision (the pin's
  comment; connector plan §P10(d)).
- **Giving the text field, the scrolling view and the sheet the ability in this plan.** The
  owner ruled the scope (ruling 2); §11 files them with the reason each waits.

---

## 11. Out of scope, filed, and the limits that stay

Filed in `docs/BACKLOG.md` by U3 (`close-notes.py`, one line each), noted in this plan's
ledger, or left to a line that stands:

- **The text field as a source.** `StringFieldWdgt` (a `PanelWdgt` around a text) has a value
  and cannot drive; its inner text can, and a person connects that. With `Wiring`, making the
  field itself drive is the three lines of §3.1 plus a decision about which of the two a
  person should meet in the menu. Filed.
- **A scrolling view's position and a sheet as sources.** Neither has ONE value: the engine
  delivers a node's single `dataflowValue`. Driving from a named PIN of a widget (scroll y)
  is a change to what a wire is, and belongs with the wire vocabulary
  (`docs/plans/wire-vocabulary-extensions-plan.md`, owner-gated). Not filed anew.
- **The offer on connect is a non-forced mark** (`docs/BACKLOG.md`, "A driven or computing
  controller wired to a new target delivers nothing on connect"): stands as filed; this plan
  moves the code it points at and corrects the pointer, and changes nothing of the behaviour.
- **`FanoutWdgt`** extended the base class and used none of it; it extends `Widget` now. The
  backlog's note that it "is now a visual affordance over a capability every citizen has"
  stands.
- **A wire laid by a stroke, and drawn** (the survey's "related idea, new and UNVERIFIED"):
  untouched.
- **A copied or loaded circuit is dead past its calculating node** (§5.6, MEASURED). Filed by
  U3, medium. Where the fix would stand, READ and not built: the walk in `Widget._addNoSettle`
  that already has every widget of a joining subtree declare its TRACKING edges
  (`each.wiring().ensureTrackingEdges() if each.wires?`) could have it declare its wire
  edges too, which is what `src/dataflow/CLAUDE.md` says of a copied or restored structure
  ("the client re-declares its edges"); or the node's `updateTarget` could derive them as a
  fire does. Either wants a test of a copied and of a loaded circuit, and a plant.
- **`SystemTest_macroSheetScrollIndicators` fails played alone at `--speed=normal`** (§5.6).
  Filed by U3.
- **Two open plans name `ControllerWdgt`** as of their dates
  (`docs/plans/wire-vocabulary-extensions-plan.md`, `docs/plans/dataflow-engine-implementation-plan.md`).
  They are dated records and are left as written; the members they name are `Wiring`'s. The
  archive's documents likewise.

Limits that stay: "Connect to" offers the widgets whose boxes meet the driving widget's; a
widget's own menu is built in developer mode only; a widget drives ONE value.

---

## As built (2026-12-31): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited, with the file counts §7 states, and every figure a unit
asks to compare was the one given: the pictures by their hashes (144 added and 144 replaced, then 16 and none), the
plants, each failing by its claim (11, 15), the axis matrices (620 plays, 117), the four followers with no
`WORLD_INVENTORY_` line, the presuites (693 tests, 695) and the suites by finger (674, 676) with no failure, the scripting
API's 124 calls, the menu sweep's contributors (23, 24), the commits' file counts, the production tree, the three audits
across the 42 touched tests. The two new tests failed on U1's tree by the claims §7.2 quotes. No other picture moved, and
nothing was stopped on. What follows is the rest.

**Some checks ran side by side that the plan runs in turn**, within the machine's width of 16 browsers. The three audits of
§7.3 step 4 ran together at 5 shards each (the plan: one at a time, at the default 6), with step 5's probe beside them;
U2's four followers ran two at a time, each into a log of its own, the four joined for the count. The builds, the
captures, the presuites and the suites by finger each ran alone. Beside the gauntlet there was a look at its logs every
five minutes and, in its first minutes, about a second's measuring of two crops (the next paragraph's figures).

**One phrase of §7.1 step 6 is a few pixels out**, and nothing turned on it. It says the member rows stand "a few
pixels to one row away": in two pictures (`SystemTest_macroInspectorScrollbarUnplugged` image_2, 51 px, and
`SystemTest_macroInspectorShowsAValueAsCode` image_1, 47 px) they stand a little more than a row away, a row being 42 px.
Both pictures have the listed hash.

**`/tmp/u1-crops` was not empty.** It held one crop an earlier plan's run had left there (29 December), beside the 36 of
this one: `crop-replaced-references.js` writes into its folder and never empties it. Its printed list is the authority.

**The copied circuit is dead past its calculating node, as filed.** The probe read `66` and `"20"` for the copy and `88`
and `"20"` for the loaded one, so §11's three items were filed whole.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3714 s. Its pre-flight named a one-minute load average of
16.40, the tail of the audits that had just ended; no known CPU hog ran. Nothing under `src/`, `buildSystem/`, the tests
or the harness changed after it. The presuites closed U1 in 404 s and U2 in 407.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

- [x] §13 (Medium): every widget with a value can drive a wire, not only a `ControllerWdgt`; ruled 2026-12-30, planned (section below)
  CLOSED 2026-12-31: the owner's rulings 1 to 3 (2026-12-30), U1 and U2: the wire verbs stand on `Wiring`, the object a widget that produces a value answers; `ControllerWdgt` is deleted; the switch button drives (`SystemTest_macroASwitchDrivesWhatItIsWiredTo`, `SystemTest_macroASwitchInACellFeedsAFormula`); the text field, a scroll position and a sheet do not, by ruling 2.
- [x] Execute it, U1 to U3: the wire verbs, their menus and the fire stand on `Wiring`, the object a widget that produces a value answers; `ControllerWdgt` is deleted; a switch button drives, on a page and in a sheet's cell.
  CLOSED 2026-12-31: this run.
- [x] **Two comments still call the charging ring "cursor-anchored"** — line 2 of `DragChargingRingWdgt.coffee` and of `DragChargingRingAppearance.coffee`; it stands by what the hand carries (`WorldWdgt.dragAffordancePlaceBy`); reword both in the next arc that edits `src/` — comments only, low.
  CLOSED 2026-12-31: U3: both reworded (the ring stands by what the hand carries).

Noted, not queued (a limit by design, or one nobody reaches through the product):

- A scrolling view's position and a sheet as sources: neither has ONE value, and a wire carries a widget's
  single value; driving from a named pin belongs with `docs/plans/wire-vocabulary-extensions-plan.md` (§11).
- The single runner waits 120 s for a test to finish: `SystemTest_macroWrappingTextFieldResizesOK` played alone
  at `--speed=normal` runs longer and reads TEST FAILED, on the tree before this plan too; no leg plays that
  speed (§5.6).
- Two open plans name `ControllerWdgt` as of their dates and are left as written
  (`docs/plans/wire-vocabulary-extensions-plan.md`, `docs/plans/dataflow-engine-implementation-plan.md`): the
  members they name are `Wiring`'s (§11).
- A wire laid by a stroke, and drawn (the survey's related idea): untouched (§11).

---

## 12. References

- `docs/plans/unification-survey-plan.md` §13: the item as surveyed.
- `docs/archive/mixin-removal-plan.md` §5.4 and R2: why the wire verbs became a base class,
  and the collaborator as weighed then.
- `docs/archive/screen-edge-docks/screen-edge-docks-plan.md`: `EdgeDocks`, the same shape (an
  object a widget answers, made at each ask, holding only its owner), and this plan's model
  for its form, its tools and its close.
- `src/basic-widgets/Wiring.coffee` (after U1): its header is the living statement of §3.1.
- `src/dataflow/CLAUDE.md`: what a wire is to the engine; `docs/specs/dataflow-engine-spec.md`.
- `docs/architecture/widget-authoring-guidelines.md`: "To drive others" and the wire verbs'
  table; `docs/architecture/widget-citizenship.md`.
- `src/spreadsheet/CLAUDE.md`: a widget in a cell (`CellWdgt.wireValueWidget`).
- `docs/architecture/lint-and-static-checks.md`: every gate of §1.5.
- `Fizzygum-tests/CLAUDE.md`: the runners, the rigs, the axes; `src/macros/CLAUDE.md`: macro
  tests and the toolkit's connect and disconnect verbs.
- `docs/plans/wire-vocabulary-extensions-plan.md` (owner-gated): where driving from a named
  pin would belong.
- Memory: `wires-for-any-value-widget-arc.md`; `gauntlet-cadence.md`;
  `ask-before-commit-push.md`.

---

## Appendix A. What stands beside this plan, how it was proven, the plants

### A.1 What stands beside it

```
PLAN/
  wires-for-any-value-widget-plan.md   this file
  patches/     u1-fizzygum.patch  u1-tests.patch  u2-fizzygum.patch  u2-tests.patch  u3-fizzygum.patch
               (git diffs between the proving clones' unit tags; no picture is in any)
  messages/    u1-fizzygum.txt  u1-tests.txt  u2-fizzygum.txt  u2-tests.txt  u3-fizzygum.txt
  review/      index.html and six pictures: the page the owner ruled from (today beside the proposal)
  prototype/
    capture-both.sh  capture-one.sh        step 4: a unit's captures on both pointers
    check-moved-references.js              step 5: what moved against results/moved-references-uN.json
    crop-replaced-references.js            step 6: old beside new, cropped to what differs
    axis-matrix.js                         step 7: each test on each of the thirteen axes
    plant-check.js  plant-table.json  plants/    step 9
    apply/file-notes.py                    the notes as filed with the plan (already run by the author)
    apply/close-notes.py                   U3, step 6
    probes/lib.js  members.js  copied-circuit.js     §5.3 and §5.6 (U3, step 5)
    make-plants.py                         how plants/ was written (not run by the plan)
    derive-moved-references.js             how results/moved-references-uN.json were derived (not run by the plan)
    results/
      u1-pictures.txt  u2-pictures.txt     the tests each unit captures
      u1-axis-tests.txt  u2-axis-tests.txt the tests each unit replays on every axis
      axis-known.txt                       two plays that fail before the plan, each with why
      touched-tests.txt                    the 42 tests the plan edits, moves or adds (U3's audits)
      moved-references-u1.json  moved-references-u2.json   every picture a unit adds, with its hash and the one it replaces
      members-diff.txt                     §5.3
      copied-circuit-before-the-plan.json  §5.6
```

### A.2 How it was proven

1. **A prototype with no source change** (2026-12-30): on a page of the day's build, the base
   class's members grafted at run time onto the switch button, to show the owner a switch
   driving a text and a switch in a cell beside today's behaviour (`review/`). The owner ruled
   from that page.
2. **The proving clones**: clones of both repositories at the base commits, under a scratch
   folder shaped like the workspace, with their own build output; `fg` run from the clone with
   its test rails (`FG_TEST_RAILS=1 FG_TMP=<dir>`), which keeps its verdicts and logs out of
   `/tmp`. Each unit was built, captured, looked at, replayed on every axis, planted,
   presuited and played by finger there, committed and tagged (`base`, `u1`, `u2`, `u3`); the
   gauntlet ran on `u3`. The patches are the diffs between those tags.
3. **The rehearsal**: fresh clones at the same base commits, this plan's folder placed in the
   clone and its notes filed (`file-notes.py`), then the units executed by this plan's own
   steps, from the patches as shipped. `results/moved-references-uN.json` are derived from the
   rehearsal's captures, never from the proving clones', and §7's quoted lines are the
   rehearsal's (§5.7).

### A.3 The plants

A plant is a few lines of JavaScript that ride a runner's `--prelude=` and remove ONE rule of
this plan from the running page (no build). `plant-check.js` plays, for each plant, the test
`plant-table.json` names for it, and requires the plant's own `PLANT installed:` line, the
test's failure, and a failing line that starts with the recorded words. Three of U1's rules
are held by a rig and no test; the checker runs the rig with the plant on its rail, and
requires exit 1 and a failing line holding the recorded words.

| unit | the plant (`prototype/plants/`) | what it removes | seen by | failing by |
|---|---|---|---|---|
| U1 | `u1-a-cell-wires-no-widget.js` | a cell wires no widget it hosts | `macroSpreadsheetSliderCell` | B1 tracks A1 exported value |
| U1 | `u1-a-dying-target-keeps-the-wires-into-it.js` | the engine cuts no wire into a widget being destroyed | the rig `scripts/graph-liveness-headless.js` | 1. target death prunes the living producer wire record (sever-at-death) |
| U1 | `u1-a-fire-derives-no-edge.js` | a fire marks its widget stale and derives no edge from the wire list | `macroSlidersControlTextWidget` | the right font slider changed the RIGHT text's size |
| U1 | `u1-a-fire-tells-the-engine-nothing.js` | a fire neither derives an edge nor marks its widget | `scriptWirePinByItsLabel` | the slider's value reaches the pin |
| U1 | `u1-a-joining-widget-is-not-asked-for-its-tracking-edges.js` | a widget joining the world is not asked to declare its tracking edges | the rig `scripts/serialization-roundtrip-headless.js` | spreadsheet.roundtrip.scrollBarsFollow |
| U1 | `u1-a-tracking-wire-declares-no-edge-back.js` | a tracking wire declares no edge from its target back to its widget | `macroSliderPromotedToFollowAScrollPanel` | no screenshots like this one: SystemTest_macroSliderPromotedToFollowAScrollPanel_image_1 |
| U1 | `u1-a-widget-lists-no-flow-edge.js` | a widget enumerates no flow edge for its wires | `macroBindTwoSlidersAndUnbind` | no screenshots like this one: SystemTest_macroBindTwoSlidersAndUnbind_image_4 |
| U1 | `u1-a-wire-just-made-is-told-nothing.js` | every widget has its own offer for a wire just made, an empty one, so none tells its value at once | `macroTextMenuOffersOneConnectionBlock` | wiring pushed the string's text into the sink |
| U1 | `u1-a-wiring-adds-no-menu-row.js` | a wiring adds no row to its widget's menu | `macroTextMenuOffersOneConnectionBlock` | UNCAUGHT ERROR during test |
| U1 | `u1-every-widget-answers-a-wiring.js` | a widget answers its wiring whether or not it produces a value | `scriptWirePinByItsLabel` | a rectangle, which produces no value, answers none |
| U1 | `u1-no-widget-answers-a-wiring.js` | no widget answers a wiring | `scriptWirePinByItsLabel` | ResetWorld threw: TypeError: Cannot read properties of undefined (reading 'trackTarget') |
| U2 | `u2-a-switch-names-no-kind.js` | a switch button says no kind of value it produces | `macroASwitchDrivesWhatItIsWiredTo` | a switch answers its wiring |
| U2 | `u2-a-switch-only-marks-itself-stale.js` | a switch whose button changes marks itself stale and fires no wiring | `macroASwitchDrivesWhatItIsWiredTo` | the copy told the text its value down the wire that came with it |
| U2 | `u2-a-switch-tells-nothing-of-its-button.js` | a switch whose button changes tells the dataflow nothing | `macroASwitchDrivesWhatItIsWiredTo` | and the text reads the switch's value |
| U2 | `u2-a-switchs-menu-gains-no-connection-rows.js` | a switch's menu does not end with its wiring's rows | `macroASwitchDrivesWhatItIsWiredTo` | UNCAUGHT ERROR during test |

`UNCAUGHT ERROR during test` is the test dying of a thrown error (a menu row it looks for is
not there); `ResetWorld threw` is the world's own reset failing (a scroll host asks its bar
for a wiring). Both are failures by the plant, and the table's words say which.

---

## Appendix B. What each patch changes, file by file

A patch is the authority for its text. This says what each hunk is for, so that a hunk whose
context moved can be made by hand, and so that a diff can be read against it.

### B.1 `u1-fizzygum.patch` (41 files) and `u1-tests.patch` (45 files)

**The move.**

| file | what changes |
|---|---|
| `src/basic-widgets/Wiring.coffee` | NEW. `class Wiring` (extends nothing): the field `widget`, the constructor, and every wire member the base class held but the list and the storage graph's edges: the verbs (`wireTo`, `wirePinTo`, `trackTarget`, `declareWireTo`, `bindTo`, `unwireFrom`, `_addWire`, `_pruneWiresOntoDestroyedTargets`), the questions (`isWiredTo`, `isWiredToActionOf`, `isWireFiringPerEvent`, `isWireTracking`, `canBind`, `_canBindTo`, `_isTwoWayWire`, `_wireFor`, `trackingWire`, `_canTrackWire`), the fire (`fire`, `ensureTrackingEdges`), the menus (`addMenuEntriesTo`, `openConnectionGestureMenu`, `openTargetSelector`, `openTargetPropertySelector`, `_bindableTargets`, `openBindSelector`, `_addWireMenuEntries`, `openWireMenu`) and the rows' actions (`setTargetAndActionWithOnesPickedFromMenu`, `bindToOnePickedFromMenu`, `toggleFiresPerEventOfWire`, `toggleTrackingOfWire`, `disconnectWire`). Each reads `@widget.wires` and hands `@widget` to the engine. `wireTo` ends with the offer on connect (§3.1). The `# public-call-sanctioned:` marker stands above `_pruneWiresOntoDestroyedTargets`' call of `unwireFrom`. Its header says what a driving class does. Its `#:` category markers are `initialization`, `pins and dataflow`, `testing`, `accessing` and `menus`. |
| `src/basic-widgets/ControllerWdgt.coffee` | DELETED. |
| `src/basic-widgets/Widget.coffee` | gains the field `wires: undefined` with its comment, `wiring` (marked `# scripting API`) and a `graphEdgesOut` that answers one flow edge a wire (it answered `[]`); loses `openTargetPropertySelector` and `_popUpTargetPropertyMenu`; in `_addNoSettle` the walk says `each.wiring().ensureTrackingEdges() if each.wires?`; comments that named the base class name `Wiring`. |

**The seven classes that extended the base class** say `extends Widget`, and:

| file | what changes |
|---|---|
| `src/basic-widgets/SliderWdgt.coffee` | `updateTarget` and `reactToTargetConnection` go; where its value is written it says `@wiring().fire()`; its menu rows end `@wiring().addMenuEntriesTo menu`; `_canReflectPin` is `canReflectPin`. |
| `src/basic-widgets/StringWdgt.coffee` | the same three (`_setTextNoSettle` fires; `_addTextMenuEntries` is unchanged, the block is added after it). |
| `src/SimpleTextWdgt.coffee` | comments only: what it inherits from `StringWdgt` is said without the base class. |
| `src/ColorPickerWdgt.coffee` | the same three; and it wires its two palettes to itself through their wiring (`palette.wiring().wireTo @, "setPickedColor"`). |
| `src/PaletteWdgt.coffee` | the same; its EMPTY `reactToTargetConnection` stays, with a comment saying it is the exception (a palette offers nothing until a colour is picked). |
| `src/patch-programming/PatchNodeWdgt.coffee` | `extends Widget`; its `reactToTargetConnection` goes (it forwarded to its fire); `updateTarget` keeps its body; its menu rows end `@wiring().addMenuEntriesTo menu`. |
| `src/patch-programming-experimental/FanoutPinWdgt.coffee` | `extends Widget`; `updateTarget` goes, its setter fires its wiring, its menu rows end with its wiring's; `reactToTargetConnection` stays (`@parent.updateTarget()`), with its reason. |
| `src/patch-programming-experimental/FanoutWdgt.coffee` | `extends Widget` (it used none of the base class); comment. |

**The callers.**

| file | what changes |
|---|---|
| `src/spreadsheet/CellWdgt.coffee` | `wireValueWidget` and `_reactToChildGrabbed` ask `wiring()?` (§3.1's table). |
| `src/dataflow/DataflowEngine.coffee` | `severWiresIntoDyingNode` says `producer.wiring?()?.unwireFrom node, rec.action`; comments name `Wiring`. |
| `src/basic-widgets/ScrollIndicatorHostWdgt.coffee` | `@hBar.wiring().trackTarget`, `@vBar.wiring().trackTarget`, and the two `isWiredTo` questions through `wiring?()?`. |
| `src/NumberPromptWdgt.coffee` | `slider.wiring().declareWireTo @, "takeSliderValue"`. |
| `src/WorldWdgt.coffee` | the trash walk says `holder.wiring().unwireFrom wire.target, wire.action`; the marker above it goes (the call is no longer one of its own class's public methods). |
| `src/examples/degrees-converter/DegreesConverterApp.coffee`, `src/examples/dashboard/SampleDashboardApp.coffee`, `src/examples/doc/SampleDocApp.coffee` | each `x.wireTo y, …` is `x.wiring().wireTo y, …`. |
| `src/graphs-plots-charts/Example3DPlotWdgt.coffee` | its `reactToTargetConnection`, which nothing could call, goes. |
| `src/basic-widgets/menu-system/MenuRowReflectionSpec.coffee`, `src/basic-widgets/WireSpec.coffee`, `src/basic-widgets/PinSpec.coffee`, `src/macros/MacroToolkit.coffee` | comments only: `Wiring.<member>` where they named `ControllerWdgt.<member>`. |

**The gates.**

| file | what changes |
|---|---|
| `buildSystem/check-complexity-ratchets.js` | `Widget`'s method ceiling 423 to 422, its dated reason above it. |
| `buildSystem/kept-public-allowlist.txt` | the `reactToTargetConnection` entry and its heading go (the call-separation gate fails on an entry nothing needs). |
| `buildSystem/check-layering.js`, `buildSystem/check-menu-actions.js` | comments only. |
| `buildSystem/parts.json` | comments only (two `//` notes that named the base class). `Wiring.coffee` needs no entry: `src/basic-widgets` is core. |

**The docs.** `docs/architecture/widget-authoring-guidelines.md` ("To drive others" is the
three things; the wire verbs' table is `Wiring`'s), `docs/architecture/widget-citizenship.md`,
`docs/architecture/build-and-packaging.md`, `docs/architecture/layering-naming-convention.md`,
`docs/architecture/lint-and-static-checks.md`, `docs/architecture/method-categories.md`,
`docs/specs/dataflow-engine-spec.md`, `NOMENCLATURE.md` (the rows "fire" and "echo"),
`src/dataflow/CLAUDE.md`, `src/spreadsheet/CLAUDE.md`, `src/macros/CLAUDE.md`,
`src/macros/MACRO-PATTERNS.md`: each names `Wiring` and `wiring()` where it named the base
class or a verb on the widget.

**`u1-tests.patch`.**

| file | what changes |
|---|---|
| `scripts/graph-liveness-headless.js`, `scripts/serialization-roundtrip-headless.js` | every wire verb through `.wiring().`; the graph rig's check that a wired text enumerates its flow edge says what it inherits it from (`Widget`). |
| nine tests' `_automationCommands.js` (`macroANonValueAnnouncementDeliversNothing`, `macroConnectionFiresPerEventToggle`, `macroCopiedWireMenuDrivesTheRealWire`, `macroFontsMenuFollowsAChangeByACall`, `macroSheetScrollIndicators`, `macroSheetScrollPins`, `macroSliderPromotedToFollowAScrollPanel`, `macroTwoEditsOnOneRingInOneCycle`, `scriptWirePinByItsLabel`) | the same respelling of each call. |
| `tests/SystemTest_scriptWirePinByItsLabel/*` | also three new claims (a slider and a text answer their wiring, a rectangle none) and the metadata's sentences for them. |
| the other test files of the 26 tests: the metadata of the nine above where it named the old members, and of seventeen more, a comment in the macro source too where marked * (`macroAttachTargetExcludesClippedWidget`*, `macroBindTwoSlidersAndUnbind`, `macroDegreesConverterFourWayDrive`, `macroHandleAttachShowsNoTargetsMessage`, `macroInspectorScrollbarUnplugged`*, `macroLonelySliderCantBeAttachedToAnything`*, `macroLonelySliderTargetsWorldOnly`*, `macroPaletteFansOutAndDisconnects`*, `macroPaletteSetTargetRecolorsPanel`, `macroSliderDrivesAToggleButton`, `macroSliderTextSliderPatchCycle`*, `macroSliderTextTwoWayPatchCycle`*, `macroSlidersControlTextWidget`, `macroTargetingHighlightsCandidateWidget`*, `macroTextMenuOffersOneConnectionBlock`*, `macroTwoPalettesShareOneTarget`, `macroUniqueTargetAndPropertyAreStillPresented`*) | comments and metadata sentences name `Wiring`, `Widget.wires`, `Wiring.fire`, `Wiring.addMenuEntriesTo`; the class tag `"ControllerWdgt"` is `"Wiring"`. No step of a macro changes. |
| `CLAUDE.md` | one line (the graph rig's): a wired text enumerates its flow edge "through what it inherits from `Widget`". One byte shorter than it was. |

The pictures of fifteen tests are captured by the unit's step 4, and are in no patch.

### B.2 `u2-fizzygum.patch` (3 files) and `u2-tests.patch` (5 files)

| file | what changes |
|---|---|
| `src/SwitchButtonWdgt.coffee` | `producesPinKind: "numerical"` after `principalPinLabel`; in `_setToggleStateNoSettle`, `@wiring().fire()` where `world.dataflow.markStale @` stood, with its comment; a new `addWidgetSpecificMenuEntries` (`super`, then `@wiring().addMenuEntriesTo menu`); one comment reworded. |
| `docs/architecture/widget-authoring-guidelines.md` | one sentence: the switch as the example of a plain `Widget` that drives. |
| `src/spreadsheet/CLAUDE.md` | one sentence: any widget that answers a wiring, a slider and a switch button alike, is live in a cell. |
| `scripts/menu-click-sweep-headless.js` | a `REPRESENTATIVES` recipe for `SwitchButtonWdgt` (two `SimpleButtonWdgt`s). |
| `tests/SystemTest_macroASwitchDrivesWhatItIsWiredTo/*`, `tests/SystemTest_macroASwitchInACellFeedsAFormula/*` | NEW (Appendix C). |

### B.3 `u3-fizzygum.patch` (4 files)

| file | what changes |
|---|---|
| `src/DragChargingRingWdgt.coffee`, `src/DragChargingRingAppearance.coffee` | the header comment of each: the ring is "by what the hand carries" where it said "cursor-anchored" (`docs/BACKLOG.md` asks it of the next arc that edits `src/`). |
| `src/dataflow/CLAUDE.md` | the echo rule names both kinds of onward-fire tail; the calc-node bullet says that `updateTarget` derives no edge, and names the filed defect. |
| `buildSystem/check-doc-narration-baseline.json` | `Fizzygum-tests/CLAUDE.md`'s byte ceiling 69207 to 69206. |

---

## Appendix C. The tests

Each new test is a macro: it builds its scene as a program does, plays the gesture with real
input on both pointers, states its claims by value, and pictures what a person sees. Its
`intent`, `scenario` and `assertions` fields say the rest. The claims below are each test's
own words, in order; `[image_n]` marks a picture.

### C.1 `SystemTest_macroASwitchDrivesWhatItIsWiredTo` (U2; 25 claims, 2 pictures)

What it holds: a switch drives as a slider does: its wiring, the wire made through its own menu and told the value at once, a press, the menu's last two rows, a copy whose wire delivers, the wire cut by its own row.

Its description: Macro test: a switch button drives what it is wired to. Its menu ends with the connection block; a wire made there is told the switch's value at once, every press tells it again, a copy of the switch comes with a wire that works, and the wire's own row cuts it.

1. a switch answers its wiring
2. an unwired switch holds no wire
3. the switch starts on its first button
4. the switch drives one wire
5. the wire is onto the text's setter
6. a wire just made is told the switch's value
   - `[image_1]`
7. a press shows the second button
8. and the text reads the switch's value
   - `[image_2]`
9. the switch's menu: Connect rows
10. the switch's menu: rows standing for the text
11. the switch's menu: next-to-last row
12. the switch's menu: last row stands for the text
13. Duplicate made one copy of the switch
14. the copy holds a wire of its own
15. which is no record of the first switch's
16. onto the same text
17. the copy shows its first button
18. the first switch still shows its second
19. the copy told the text its value down the wire that came with it
20. a press on the copy shows its second button
21. and the text reads the copy's value
22. the cut switch holds no wire
23. the copy's wire stands
24. a press still moves the first switch
25. and the text no longer follows it

### C.2 `SystemTest_macroASwitchInACellFeedsAFormula` (U2; 11 claims, 2 pictures)

What it holds: a sheet's cell wires any widget that answers a wiring: a switch made in a cell, and two formulas reading the cell before and after a press.

Its description: Macro test: a switch button standing in a spreadsheet cell is live. A press on it marks its cell stale, and the formulas that read the cell follow, as they follow a slider's drag.

1. A1 hosts a switch
2. the cell wired the switch to itself
3. B1 reads the switch's first button
4. C1 says so
   - `[image_1]`
5. the press shows the second button
6. the cell kept the same live switch
7. B1 follows the press
8. C1 follows the press
   - `[image_2]`
9. a second press shows the first button again
10. B1 follows it back
11. C1 follows it back

### C.3 `SystemTest_scriptWirePinByItsLabel` (U1; three claims added)

What they hold: `Widget.wiring` is the capability test, and a call a program makes (`# scripting API`).

1. a slider, which produces a number, answers its wiring
2. a text, which produces a string, answers its wiring
3. a rectangle, which produces no value, answers none

The other tests U1 edits change no step and no claim: a call respelled, or a comment, a metadata
sentence or a class tag reworded (Appendix B.1).

---

## Appendix D. Start prompt for the executing session

Paste this as the first message of a fresh session (Opus) whose working directory is
`/Users/davidedellacasa/code/Fizzygum-all`.

```
Execute, cold, the plan at
Fizzygum/docs/plans/wires-for-any-value-widget/wires-for-any-value-widget-plan.md
("Every widget with a value can drive a wire"). Use the execute-plan-tier skill.

Every decision in it I ruled before it was written (its §6.1), and I accept
what its author settled inside those rulings (its §6.3). Nothing is left to
ask me before you start.

Read first, in this order: the workspace CLAUDE.md, Fizzygum/CLAUDE.md,
Fizzygum-tests/CLAUDE.md, then the plan from its head to the end of its §9.
Read an appendix when a step names it. Then run
/Users/davidedellacasa/code/Fizzygum-all/fg status and check it against the
plan's §0.5 step 2: Fizzygum at 5fa02b88, Fizzygum-tests at 68f30a0794, both
level with origin and clean but for the plan's own files (the plan's folder,
and two notes under Fizzygum/docs that its authoring edited: BACKLOG.md and
plans/unification-survey-plan.md). If either repository has moved, or
anything else is uncommitted, stop and tell me.

What the plan is: the wire verbs, their menus and the fire move out of the
ControllerWdgt base class into an object a widget with a value answers
(Wiring; the base class is deleted; nothing a person can meet changes) (U1);
the switch button drives a wire, on a page and in a spreadsheet cell (U2);
the notes and the closing checks (U3). Every edit is a patch in the plan's
folder, proven on a scratch copy and rehearsed from the patches on a second
one; each unit captures its own pictures and checks them hash by hash against
the plan's lists.

Grants for this run:
- Commit the plan's own files first (docs only), as one commit of Fizzygum.
- Commit each unit, one commit per repository, the tests repository first,
  when its gate is green: U1 and U2 on fg presuite and the suite by finger,
  U3 on fg gauntlet and fg doc-narration. Use the plan's message files
  (git commit -F <file>, never a message with backticks on the command
  line), each ending with your attribution lines.
- Capture the reference pictures the plan lists for a unit, and no other.
- Archive the plan and update the notes as U3 says, and update the memory
  note.
- NEVER push. NEVER raise a ceiling, edit a baseline or a gate beyond what a
  patch holds, or capture a picture the plan does not list: each of those is
  a finding. Stop and tell me.

How to work: run straight through the three units without asking. Tell me the
expected time at the start (the plan's §0.5 has it). Every long operation
goes in the background with its output in a log; wait for its completion
notice; tell me in a line every five minutes or so where you are. Invoke fg
by its absolute path, never piped. Before each long run, kill the legacy
screensaver if it runs. Run nothing beside the gauntlet.

Stop and report, without working around it, if: a patch does not apply and
Appendix B does not settle it; a picture moves that the plan does not list,
or a listed hash differs; a plant leaves its test passing; a gate prints a
number the plan does not state; the gauntlet is not green (name the leg and
its kept log; do not run it again in the hope that it passes).

When done: the commits of both repositories, the gauntlet's verdict line,
everything that differed from the plan, and what the plan files for later.
Do not push.
```
