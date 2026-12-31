# A wire has its edge from the moment its list changes

**A copied or loaded circuit works past its first driven widget.**

> **ARCHIVED 2026-12-31 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U1 to U3 in one unattended session
> (Opus), by Appendix D's prompt: this plan committed (Fizzygum `37ce70c9`), U1 (Fizzygum `3fd3f67d`, Fizzygum-tests
> `1409aeac5d`), U2 (Fizzygum `bf8f470d`, Fizzygum-tests `2a9525dc18`), then this close, which is U3. The living rules are
> `Wiring.declareEdges`'s comment (`src/basic-widgets/Wiring.coffee`), `DataflowEngine.ensureWireEdges`'s and
> `src/dataflow/CLAUDE.md` ("Edges derive from the wire list"). What the plan did not foresee is under "As built", before
> the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(94s) dpr1:PASS(470s) script:PASS(412s) apihold:PASS(718s) dpr2:PASS(485s) webkit:PASS(540s) apps:PASS(173s) parts:PASS(159s) menusweep:PASS(70s) pinsweep:PASS(8s) graph:PASS(17s) selftests:PASS(1868s) paint:PASS(535s) tiernaming:PASS(504s) settle:PASS(890s) capstone:PASS(483s) refs:PASS(283s) revisits:PASS(473s) census:PASS(11s) serialization:PASS(234s) storage:PASS(545s) islandtruth:PASS(462s) vmtruth:PASS(536s) finger:PASS(772s) dpr2-script:PASS(343s) webkit-script:PASS(345s) paint-script:PASS(376s) tiernaming-script:PASS(354s) settle-script:PASS(846s) capstone-script:PASS(337s) revisits-script:PASS(331s) storage-script:PASS(372s) islandtruth-script:PASS(325s) vmtruth-script:PASS(370s) total=3597s (2026-12-31 21:52:41)`

> **PLAN ONLY. Written to be executed COLD by an LLM or an engineer with ZERO prior context.**
> Nothing in the working trees has been changed by the writing of it. Everything an executing session
> needs is in this file, in the folders beside it (`patches/`, `messages/`, `prototype/`), or one named
> file away. Start at §0.5.
>
> **Base:** Fizzygum `2e996acf`, Fizzygum-tests `a885dc9486` (both `master`, both level with `origin`,
> both clean, 2026-12-31). The patches apply to exactly these trees.
>
> **Proven:** each patch on a scratch copy of both repositories; then the whole plan rehearsed on fresh
> clones by its own steps, from the patches as shipped, ending on one green gauntlet, 34 legs of 34
> (§5.8).
>
> **Every claim below is marked** MEASURED (a run, its numbers and where its output is kept), READ (the
> code, by name; line numbers drift, the name is the authority) or UNVERIFIED.

## The mandate

**Remove the second mechanism; do not soften it.** Today an edge of the dataflow engine comes to be in
two ways: a wire verb declares it as it makes the wire, and a fire derives it later, lazily, from the
wire list. The second way works only for a widget a person changes directly, so every wire that reached
its widget with no verb (by a copy, by a load) and every wire made while the engine was draining is dead
until its own widget is changed by hand, and dead for good where that widget is only ever driven.

After this plan there is ONE rule: **a wire list is given to the engine at the moment it changes**. A
verb changes it and declares it. A widget that joins the world with a list it was copied or loaded with
declares it then. A list that changes while the engine walks a pass is held by the engine and declared
as that walk ends. A fire marks its widget stale and derives nothing. The lazy derivation and the
mid-drain skip are deleted, not kept as a fallback.

## What a person can meet change

| | today (MEASURED on `2e996acf`) | after the plan (MEASURED on the proving clone) |
|---|---|---|
| The Degrees converter (Examples folder), **duplicated** from its window's menu; drag the copy's °C slider | the copy's °C text follows; the formula, the °F text and the °F slider never move (`26 \| 26 \| 46 \| 46`) | the whole copy follows (`26 \| 26 \| 79 \| 79`) |
| The converter **opened from its saved widget file**, or standing in a **saved and loaded desktop** | the same: dead past the first text | the whole converter follows |
| Any copied or loaded circuit of your own making: slider > text > text, slider > node > text, a fanout, a ring | dead past its first driven widget in 8 of 9 shapes probed (all but a single wire) | all nine follow |
| A slider a formula put in a **spreadsheet cell** (`A1 = new SliderWdgt`), driven by a wire from a slider outside the sheet; `B1 = A1 * 2` | the cell's slider moves, `B1` stays (set the outside slider to 20: `B1` reads 100) until you drag the cell's own slider once | `B1` follows at once (40) |
| What a copy says as it arrives | what its original says | the same: a copy is told nothing on arrival (ruled, §6.1) |
| Any picture of the suite | | none moves (§5) |

Nothing else a person can see changes. No menu, no gesture, no file format.

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

Fizzygum is a CoffeeScript GUI framework: a desktop of windows and widgets drawn on one HTML canvas.
Three sibling git repositories live under one folder that MUST be named `Fizzygum-all`:
`Fizzygum/` (the framework's source and its build; the only place behaviour is edited),
`Fizzygum-tests/` (the SystemTest suite: each test is a macro that drives the running world and
compares screenshots and values; plus the Node scripts that run it) and `Fizzygum-builds/` (generated;
never edited). There is no module system: every class is a global in a file of its own name. One
command builds and tests: `fg` (`Fizzygum/fg`; `Fizzygum-all/fg` is a shim), always invoked by ABSOLUTE
path. `fg presuite` (build, the static gates, the whole suite at dpr 1, its script twin, the paint
audit, the one-browser rigs; about 6 minutes) closes a commit; `fg gauntlet` (34 legs, about an hour)
closes an arc and precedes a push. Read `Fizzygum-all/CLAUDE.md` first, then `Fizzygum/CLAUDE.md` and
`Fizzygum-tests/CLAUDE.md`; for this plan also `Fizzygum/src/dataflow/CLAUDE.md` (the engine in one
page) and `Fizzygum/src/macros/CLAUDE.md` (how a macro test is written).

### 0.2 The arc this one stands on

`docs/archive/wires-for-any-value-widget/wires-for-any-value-widget-plan.md` (closed 2026-12-31, the
base of this plan) made a widget's wires an object the widget answers: `aWidget.wiring()` answers a
`Wiring` (`src/basic-widgets/Wiring.coffee`) for any widget that produces a value, and nothing for one
that does not. The wires themselves stayed where they were: `Widget.wires`, a list of `WireSpec`
records on the driving widget, saved with it and copied with it. While it was proven, a probe met a
copied circuit that did not work, on the build BEFORE that plan too (its §5.6), and filed it in
`docs/BACKLOG.md`:

> **A copied or loaded circuit is dead past its calculating node** — a node marks itself stale and never
> derives the engine's edges from its wires (`PatchNodeWdgt.updateTarget`); only a fire or a new wire
> does. Measured: slider, node, text copied whole or saved and loaded, the text never follows —
> reachable, medium.

This plan is that item. **The filed line names the wrong place** (§0.4, reframe 1): the node is one
case of a rule that fails for every driven widget.

### 0.3 What stands today (READ at Fizzygum `2e996acf`)

- **Wires are local.** A driving widget holds `wires`, one `WireSpec` (target, action, policy) each.
  They are serialized with the widget and deep-copied with it (`fullCopy`), so a copy or a loaded
  structure arrives with every record.
- **The engine's index is derived.** `world.dataflow` (`src/dataflow/DataflowEngine.coffee`) keeps
  `edgesFrom` (producer to a Set of edge records) and `edgesTo` (consumer to a Set of producers). It is
  never saved and never copied; "the client re-declares its edges" (the class header).
- **`ensureWireEdges producer, wires`** makes the index say what a wire list says (it rebuilds the
  producer's wire edges on any mismatch). Its callers are `Wiring._addWire`, `unwireFrom`,
  `toggleFiresPerEventOfWire` and `fire`. Its first line is `return if @_recalculatingDataflow`: asked
  inside a drain, it does nothing.
- **`Wiring.fire`** is what a widget calls where its value is written. It prunes wires onto destroyed
  targets, then, if the widget has wires, calls `ensureWireEdges`, `ensureTrackingEdges` and
  `markStale`.
- **The drain** (`recalculateDataflow`, once a cycle) runs passes until nothing is stale. A pass
  snapshots the stale pool, computes what is downstream and in what order, then WALKS that order
  (`_walkOrderedPass`): for each node it delivers each changed producer's value into it by the wire's
  action (`_deliverIncomingWireValues`), which calls the target's setter, which fires the target's own
  wiring.
- **A subtree that joins the world** is walked once by `Widget._addNoSettle`:
  `aWdgt.forAllChildrenBottomToTop (each) -> each.wiring().ensureTrackingEdges() if each.wires?`. It
  declares the OPPOSITE edge of a tracking wire (a scrollbar following what it scrolls) and no forward
  edge.

### 0.4 The reframes (read these before the design)

1. **The defect is not the node's.** A widget DRIVEN by a wire has its setter called inside the walk of
   a pass. Its setter fires its wiring there, and inside a drain `ensureWireEdges` returns at once. So
   the fire of a driven widget never derives anything. A slider a person drags fires at event time and
   derives its own first hop; everything past the first driven widget (a text, a node, a second slider,
   a fanout's pin) has no edge and hears nothing. MEASURED on nine shapes (§5.2): eight are dead past
   their first driven widget; the ninth is a single wire, which has no "past".
2. **The same root has a second victim that is not a copy.** A wire MADE inside the walk gets no edge
   either. A cell whose formula makes a widget wires it to itself while the cell recomputes
   (`CellWdgt.wireValueWidget`, from `SimpleSpreadsheetWdgt._presentCellNoSettle`). A person's drag on
   that slider fires at event time and heals it, which is why it went unseen; a wire from outside that
   DRIVES the slider never does. MEASURED (§5.2).
3. **And a third: a wire CUT inside the walk keeps its edge.** `unwireFrom` drops the record and asks
   `ensureWireEdges`, which returns at once. Once the list is empty, the widget's next fire takes its
   no-wires branch and never reaches the derivation, so the edge stays, and delivers whenever the
   widget is itself driven. MEASURED by the rig check of U2 on today's build (§5.2); no shipped code
   path was found that cuts a wire inside a walk and leaves its widget alive, so this one is a latent
   fault the plan closes, not one a person meets today.
4. **So the fault is the rule "a fire derives", not a missing call.** Adding a derivation to the node
   (the filed line's suggestion) repairs one of the eight dead shapes, and not the filed one: a node
   driven by a slider recomputes inside the walk, where the derivation is skipped (MEASURED, §10). The
   rule that holds for every shape is the one the verbs already follow: the edge exists from the moment
   the list changes.
5. **A copy must not be told its driver's value as it arrives.** A wire a person has just made is
   offered the driver's value at once (`Wiring.wireTo`). Doing the same for a wire that came by copy
   would write a driver's value over whatever its target was given since: planted on the whole suite it
   fails 89 tests (scroll bars pushing their value into the panes they follow), and even narrowed to
   plain wires it changes what a copy says (§5.5, §10). Ruled: declare, move nothing (§6.1).

### The words this plan uses

- **wire list**: a widget's `wires`. **record**: one `WireSpec` in it.
- **edge**: the engine's record that a producer changing must reach a consumer. **the index**: the two
  maps of edges.
- **declare** (a list): make the index say what the list says, the forward edges and a tracking wire's
  opposite one.
- **drain**: one `recalculateDataflow`. **pass**: one `_drainOnePass`. **the walk**: the part of a pass
  that visits the ordered nodes and delivers into them (`_walkOrderedPass`).
- **driven widget**: one whose value is written by a wire's delivery, inside a walk.
- **join**: a subtree is added (`_addNoSettle`) under something that stands in the world.
- **the offer**: what `wireTo` does after making a wire: it fires the driver so the new target is told
  its value.

---

## 0.5 Cold-execution protocol (how to run this plan)

`ROOT` stands for `/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/copied-circuit-edges`. Write each path out in a command: a shell variable
does not outlive one command here, and the working directory is not kept between commands. Use
`git -C <absolute repository>` for every git command, and `ROOT/fg` by its absolute path, never piped.

1. **Read first**, in this order: `ROOT/CLAUDE.md`, `ROOT/Fizzygum/CLAUDE.md`,
   `ROOT/Fizzygum-tests/CLAUDE.md`; this plan from its head to the end of §9 (§3 is the design, §7 the
   steps; read an appendix when a step names it); `Fizzygum/src/dataflow/CLAUDE.md` (the engine in one
   page); `Fizzygum/src/basic-widgets/Wiring.coffee`, whole; `Fizzygum/src/dataflow/DataflowEngine.coffee`
   from `ensureWireEdges` to `severWiresIntoDyingNode` and from `recalculateDataflow` to `_processNode`.
2. **Where things stand**: `ROOT/fg status`. Expect Fizzygum at `2e996acf` and Fizzygum-tests at
   `a885dc9486`, both level with `origin`; the build FRESH; 695 tests; no leftover test browser
   (`ROOT/fg killz` if there is one). `git -C ROOT/Fizzygum status --short` shows this plan's folder at
   most (`?? docs/plans/copied-circuit-edges/`), or nothing if it is committed already;
   `git -C ROOT/Fizzygum-tests status --short` prints nothing. If source or tests moved since, the
   patches may still apply: §7 says what to do when one does not.
3. **Commit the plan first**, if step 2 showed it uncommitted: one docs commit in Fizzygum of exactly
   that folder (`git -C ROOT/Fizzygum add docs/plans/copied-circuit-edges`), message
   `Docs: a wire has its edge from the moment its list changes, the plan` with your attribution lines,
   by `git commit -F <file>` (a backtick in a `-m` string is run by the shell). Run
   `ROOT/fg doc-narration` before it: its first line begins `OK — `. The units commit with
   `git add -A`, so the folder must not be left to ride into U1's commit.
4. **Then the units, in order: U1, U2, U3** (§7). U1 and U2 are one loop each, the same eleven steps
   (U2 has one more, 9b); U3 is one line out of the backlog, the production tree, four audits, the
   filed probe, the ONE gauntlet and the close. A unit is committed only on its green gate, the tests
   repository first.
5. **Long operations** (the build, a capture, the axis matrix, the plant check, the presuite, the
   suite by finger, the gauntlet) are started ONCE in the background with their output redirected to a
   log, and waited for: the harness tells you when one ends. No polling loop. `fg` runs one long
   operation at a time, and nothing else heavy runs beside a suite whose verdict you quote. Before each,
   `pkill -f legacyScreenSaver` (`fg` refuses a long operation while it runs). Expected, from the
   rehearsal on this machine: the build 50 s; U1's captures 90 s,
   U2's 60 s; the axis matrix, the followers and the plant check side by side 90 s (U1) and 170 s (U2);
   U2's suite under the fire observer 4 min; a presuite 6 min 30 s; the suite by finger 1 min 45 s;
   `fg homepage` 2 min; the four audits 1 min 30 s in all; the gauntlet 62 min.
6. **Never**: push; `git stash`; edit a patch's design to pass a gate; capture over a picture this plan
   does not list (no picture of the existing suite moves in this plan: a moved one is a fault to find);
   raise a ceiling or edit a baseline; touch anything under `Fizzygum-builds/` by hand, or
   `Fizzygum-builds/latest/js/tests` at all (a symlink to the suite); pipe an `fg` call whose exit code
   you act on; write a backtick inside a macro's source (the macro is a JavaScript template literal: a
   backtick in a comment ends it).
7. **When this plan and the tree disagree**: names are the authority, line numbers are not (grep the
   method name). A number here that the run does not reproduce is a finding, not noise. A step that
   fails as this plan did not foresee is reported, not worked around: say what failed, with its log,
   and stop. §9 has the risks this plan knows.
8. **No backward compatibility is owed** (owner, standing): no old saved world, no legacy path, no
   compatibility shim.

---

## 1. The mechanism as it stands (READ at Fizzygum `2e996acf`; names are the authority)

### 1.1 Where an edge comes to be

`src/basic-widgets/Wiring.coffee` (609 lines):

- `wireTo` (l. 48) = `_addWire` + the offer (`duringWireConnection => fire()`, or the widget's own
  `reactToTargetConnection`). `trackTarget` (l. 77) and `declareWireTo` (l. 91) make a wire with no
  offer.
- `_addWire` (l. 100) finds or makes the record, then `world.dataflow.ensureWireEdges @widget,
  @widget.wires`: **a wire made by a verb has its edge at once**, unless a drain is running.
- `unwireFrom` (l. 122) drops the record, `delete`s an empty list, then `ensureWireEdges` again (the
  edge goes because nothing derives it), drops a tracking wire's opposite edge, announces the widget.
- `fire` (l. 281):

  ```coffee
  fire: ->
    @_pruneWiresOntoDestroyedTargets()
    unless @widget.wires?.length
      world.dataflow.markNonValueChange @widget
      return
    world.dataflow.ensureWireEdges @widget, @widget.wires   # the LAZY derivation
    @ensureTrackingEdges()
    world.dataflow.markStale @widget
  ```

- `ensureTrackingEdges` (l. 334) adds, for each tracking wire, the opposite edge target to widget.

`src/dataflow/DataflowEngine.coffee` (796 lines):

- `ensureWireEdges` (l. 251):

  ```coffee
  ensureWireEdges: (producer, wires) ->
    return if @_recalculatingDataflow                      # the MID-DRAIN SKIP
    return if @_wireEdgesMatch producer, wires
    @_removeOutgoingWireEdgesOf producer
    return unless wires?
    @addEdge producer, wire.target, wire.edgeOpts() for wire in wires
  ```

  Its comment gives the reason for the skip: "the initiating fire runs at EVENT time, before the
  cycle's drain, so the edges are already declared by the time the drain walks the index; a mid-drain
  echo-fire … is for already-declared edges, so the drain never mutates the index it is walking". The
  premise ("already declared") is what fails for a list that came by copy or load and for a wire made
  inside the walk.
- `removeAllEdgesOf node` (l. 300) is node death: both maps, the four pools, the cached value.
  `severWiresIntoDyingNode node` (l. 330) asks every producer the reverse index knows to
  `unwireFrom` the dying node. `Widget._destroyNoSettle` (l. 968) calls both, and leaves the dying
  widget's own `wires` in place.
- `recalculateDataflow` (l. 480) raises `@_recalculatingDataflow`, loops `_drainOnePass` (l. 504)
  while the stale pool is not empty, lowers the flag in a `finally`. `_drainOnePass` snapshots and
  clears the pools, computes the closure and the order FROM THE INDEX, then
  `world._settleLayoutsAfter => @_walkOrderedPass …`. Staleness raised during the walk pools for the
  next pass of the same drain.

### 1.2 What joins the world

- `Widget._addNoSettle` (l. 4300) ends with the walk quoted in §0.3 (l. 4353). It runs for every add
  under something in the world: a drop, a `world.add`, a duplicate standing on the desktop
  (`Widget.duplicate`, l. 4515, = `fullCopy` + stand free), a widget file opened
  (`FileLoading.loadWidgetEnvelope` adds the widget to the world), each saved child of a loaded world
  (`WorldWdgt._attachSnapshotChildrenNoSettle`, l. 3561, adds each with `_addNoSettle`).
- So there is already ONE place every arriving wire list passes, and it already asks each widget that
  holds wires a question. Today the question is the tracking half only.

### 1.3 What is made inside a walk

- `SimpleSpreadsheetWdgt._presentCellNoSettle` (l. 1529) runs as a cell record recomputes, inside the
  walk; where the value is a widget it hosts it and calls `cellWdgt.wireValueWidget value` (l. 1562),
  which is `widget.wiring()?.wireTo this, "cellInput"` (`CellWdgt`, l. 295). The wire is made inside
  the walk: `_addWire`'s declaration is skipped, and the offer's fire is skipped too.
- Hosting adds the widget under the cell, so `_addNoSettle`'s walk runs there as well, inside the
  engine's walk.

### 1.4 The gates and rigs that read this shape

- `scripts/graph-liveness-headless.js` (the `graph` leg, presuite and gauntlet), section 1 "wire death
  hygiene": a target's death prunes the producer's record; no edge is re-declared onto the corpse "on
  fire"; no tracking subscription FROM it; nothing is delivered into it. Its self-test
  (`graph-liveness-selftest-headless.js`) plants each section and matches section 1 by the words
  `target death prunes the living producer wire record`.
- `SystemTest_macroDuplicatedViewportScrollbarFollowsContent` and the serialization rig's
  `spreadsheet.roundtrip.scrollBarsFollow` hold the join walk's tracking half.
- `SystemTest_macroASwitchDrivesWhatItIsWiredTo` duplicates a wired switch; its comment and its
  metadata say the copy's wire delivers because "the fire derives the engine's edge from the wire
  list". The copy's own first hop is the one shape that works today.
- The build's static gates that read these files: call separation (`check-call-separation.js`: a public
  method called only by `@`-self must be private; 95 of 95 today), layering, dead methods, unresolved
  sends, the stinks. None needs a ceiling raised (§5.3, §5.4: every gate passes on both units).

---

## 2. Why it is shaped this way

The engine arrived after the wires did. Wires were first delivered by the widgets themselves, each
calling its target; the engine then took delivery over (the dataflow plan, phase 6), and the cheapest
way to give it edges for wires that already existed everywhere (set by direct assignment in a dozen
classes) was to derive them where every driving widget already passed: its fire. That made the
derivation TOTAL for the widgets of that day, which were all changed by a person's hand at event time
before anything downstream needed them.

The mid-drain skip came with it, for a sound reason: a rebuild of a producer's edges inside the walk
deletes and re-adds entries of the Sets the walk is iterating, under an order computed before. The
skip's comment states its premise, that a fire inside a drain is only ever an echo "for
already-declared edges".

Two later arcs made the premise false without touching the code. Duplication and file loading came to
carry whole wired structures, so lists began to arrive that no verb and no event-time fire had ever
declared. And the spreadsheet came to host a widget its formula makes, wiring it inside a recompute.
The join walk in `_addNoSettle` was added for the first visible symptom (a duplicated viewport's
scrollbar did not follow) and declared only what that symptom needed, the tracking half.

So nothing here was a mistake at the time it was written. The plan removes a rule whose premise has
gone.

---

## 3. The design, by unit

Three units, each a commit in each repository that it touches. U1 and U2 each stand alone and green.

### 3.1 U1: a joining widget declares its wire list

**One new public method on `Wiring`, asked by the walk that already exists.**

```coffee
  # THE DECLARATION … (the full comment is in the patch)
  declareEdges: ->
    @_pruneWiresOntoDestroyedTargets()
    world.dataflow.ensureWireEdges @widget, @widget.wires
    @_ensureTrackingEdges()
    return
```

```coffee
    # Widget._addNoSettle
    unless aWdgt.isOrphan()
      aWdgt.forAllChildrenBottomToTop (each) -> each.wiring().declareEdges() if each.wires?
```

- **It declares and moves nothing.** No fire, no mark. A copy arrives saying what its original says
  (ruled, §6.1). A widget whose own value changes as it joins says so itself, as before (a duplicated
  switch going back to its first button fires from `_reactToBeingAdded`, which runs just before the
  walk; the walk then gives its wire the edge that fire needs).
- **The prune comes first.** A copy made and not yet added holds records the index has never seen, so
  the death of a target cannot sever them (`severWiresIntoDyingNode` reads the reverse index). The
  copy prunes them itself as it declares. This is the prune that `fire` does today, at the place where
  such a list now becomes known.
- **`ensureTrackingEdges` becomes private `_ensureTrackingEdges`.** Its only callers are now inside
  `Wiring` (`trackTarget`, `fire`, `declareEdges`), and the call-separation gate requires a method
  called only by `@`-self to be private (MEASURED: left public, the gate fails 96 against 95).
- **`fire` does in U1 what it did** (its call of the tracking helper takes the new name, no more). It
  still derives lazily, and now that derivation serves only a wire made inside a walk. U1's comments
  say so. U1 alone makes every copied and loaded circuit work.
- **Idempotent**, so a subtree that joins again (a drop, a move to another parent) costs one comparison
  a wire.
- **Why the join and not the copy.** A list declared as the copy is MADE would put a widget that may
  never be added to anything into the engine's strong maps, for good. The join is also the one place a
  copy, an opened file and a loaded world all pass (§1.2).

Files: `Wiring.coffee` (the method, the rename, comments), `Widget.coffee` (the walk and its comment),
`WireSpec.coffee` and `DataflowEngine.coffee` (comments), `src/dataflow/CLAUDE.md`,
`docs/specs/dataflow-engine-spec.md`, `docs/architecture/widget-authoring-guidelines.md`. Tests
repository: two new tests (§C.1, §C.2) and five checks in the graph rig's section 1.

### 3.2 U2: the engine holds a list that changes inside a walk; a fire only marks

**The index stands still while a walk reads it, and catches up as the walk ends.**

```coffee
    # DataflowEngine constructor
    @_walkingAPass = false
    @_producersWithAHeldWireList = new Set

  ensureWireEdges: (producer, wires) ->
    if @_walkingAPass
      @_producersWithAHeldWireList.add producer
      return
    return if @_wireEdgesMatch producer, wires
    …

  _declareHeldWireLists: ->
    return if @_producersWithAHeldWireList.size is 0
    held = Array.from @_producersWithAHeldWireList
    @_producersWithAHeldWireList.clear()
    producer.wiring().declareEdges() for producer in held
    return

    # _drainOnePass, around the walk it already makes
    @_walkingAPass = true
    try
      world._settleLayoutsAfter => @_walkOrderedPass ordered, snapshotSet, forcedSet, valuelessSet
    finally
      @_walkingAPass = false
      @_declareHeldWireLists()

    # removeAllEdgesOf
    @_producersWithAHeldWireList.delete node
```

```coffee
  # Wiring
  fire: ->
    unless @widget.wires?.length
      world.dataflow.markNonValueChange @widget
      return
    world.dataflow.markStale @widget
    return
```

- **The hold replaces the skip.** The reason for the skip stands (a rebuild inside the walk mutates
  the Sets being iterated, under an order already computed). What goes is its consequence: a request
  made inside a walk was DROPPED; now it is KEPT, by its producer, and made as that walk ends.
- **One call site, at the end of each pass's walk.** A wire made in pass N has its edge before pass
  N+1 orders itself, and pass N+1 is the one that walks the offer the new wire pooled. So a wire made
  inside a walk behaves as one made by a person: its target is told the value, one pass later, in the
  same drain, the same cycle.
- **Held by producer, declared by the list as it then stands.** The engine asks the producer's wiring
  (`declareEdges`), the same question the join asks. So a wire made and cut in the same walk leaves
  nothing, and one whose target died in the walk is pruned first.
- **Death forgets a held list.** A destroyed widget keeps its `wires` (`_destroyNoSettle` does not
  clear them). Without the `delete` in `removeAllEdgesOf`, a widget wired and destroyed in one walk
  would be declared as the walk ends and stand in the index as a corpse.
- **In the `finally`**, so a walk a sink threw out of leaves no list held into a later cycle. (The
  drain's own flag is lowered the same way, two frames up.)
- **`fire` derives nothing and prunes nothing.** Every list is the engine's from the moment it changed
  (the verbs; the join; the walk's end), so there is nothing left for a fire to derive, and no list
  unknown to the index stands in the world for a fire to prune. The two calls and the prune are deleted.
- **A tracking wire's opposite edge is not held.** `trackTarget` and the join add it where they are
  asked, as today (`addEdge`, an addition to a Set the walk is not iterating at that moment unless the
  target is the node being delivered into, which adds an entry the running `forEach` then visits; the
  record carries the `reflectTarget` action, the same delivery a later pass would make). The plan does
  not change it and no test or probe met a fault in it. It is filed in §11, not folded in.

Files: `DataflowEngine.coffee`, `Wiring.coffee`, `Widget.coffee` and `WorldWdgt.coffee` (comments),
`src/dataflow/CLAUDE.md`, the spec. Tests repository: one new test (§C.3), five checks in the graph
rig and two of its labels reworded, the switch test's comment and one sentence of its metadata.

### 3.3 U3: the ledger and the close

The BACKLOG line goes to this plan's ledger; `docs/archive/INDEX.md` gains the arc's line; the plan
folder moves to `docs/archive/copied-circuit-edges/`; the ONE `fg gauntlet`. §7.3.

---

## 4. The argument

### 4.1 Why at the join, and not where a node recomputes

The filed line suggests the node derive its edges where it marks itself (`PatchNodeWdgt.updateTarget`).
MEASURED as a stand-in on the nine shapes (§10): it repairs ONE, a node whose input a program sets at
event time, and leaves slider > node > text itself dead, because a node driven by a slider recomputes
inside the walk, where `ensureWireEdges` returns at once. The widget that fails to derive is whichever
one is DRIVEN: a node, a text, a second slider, a fanout's pin. Letting the derivation run inside the
walk as well (the skip removed) repairs one more and makes four others deliver ONE CHANGE LATE: the
edge is derived during the pass that needed it. The join asks once, before any value moves, for every
widget whatever its class.

### 4.2 Why the engine holds, rather than letting `fire` keep deriving

After U1 the lazy derivation serves one case: a wire made inside a walk. Keeping it means keeping two
ways for an edge to come to be, one of which works only at event time, and the second victim (§0.4,
reframe 2) stays: a widget wired inside a walk and then only ever driven never gets its edge. The hold
closes that case at the engine, where the reason for it lives, and lets the lazy path be deleted
outright. That is the mandate.

### 4.3 Why the walk's end, and not the drain's end

Declared only when the whole drain ends, a wire made in pass N would have no edge in pass N+1, where
its own offer is walked: the target would not be told the value at its making. MEASURED by a plant
(§A.3, `u2-held-wire-lists-wait-for-the-drains-end.js`): the rig's check "a wire made while a pass
walks has its edge as the drain ends, and its target was told" fails.

### 4.4 Why a copy is told nothing

A wire is a standing instruction, not a pending message. The original's wire has delivered; the copy's
targets were copied WITH what they were last told, and with whatever they were given since (a text
typed over, a slider dragged). An offer on arrival would replace that with the driver's value. Both new
tests hold it with a note typed over before the copy and before the save (§C.1, §C.2), and a plant
that offers on arrival fails both.

### 4.5 Why now

The previous arc made `Wiring` the one place the wire verbs live, and it is one day old: the join's
question and the engine's question are one new method there. Every later feature that copies or loads
wired things (the notebook, single-file save) would otherwise meet the same dead circuit.

---

## 5. Measured

Everything here was run on 2026-12-31, on this machine (16 cores), from the base of the status block.
Outputs are kept under `prototype/results/` where a file is named. "The proving clone" and "the
rehearsal" are Appendix A.2's.

### 5.1 The tree the plan starts from

- MEASURED (`fg status`): Fizzygum `2e996acf`, Fizzygum-tests `a885dc9486`, both clean and level with
  `origin`; build FRESH; 695 SystemTests (676 play under a finger); the last gauntlet green, 34 legs of
  34.
- MEASURED (grep): every wire in `src/` is made by one method, `Wiring._addWire` (the only
  `new WireSpec`); no class assigns a `wires` list directly. So "the verbs declare" covers every wire
  made at run time, and the lazy derivation serves nothing else there.
- MEASURED (grep): `ensureTrackingEdges` is named in no test, script or harness source of
  `Fizzygum-tests`; in `Fizzygum` it is named in `Wiring.coffee`, `Widget.coffee` (the walk),
  `WireSpec.coffee` and `DataflowEngine.coffee` (comments) and `src/dataflow/CLAUDE.md`. No live doc
  outside those names it.
- MEASURED (whole suite under an observer, `prototype/wire-census-observer.js`, 695 tests, all
  passing): on the tree before the plan a fire derives edges 12 times (never for a widget outside the
  world), a needed derivation is skipped inside a drain 24 times, and 60 joins bring a subtree holding a
  wire list the index does not mirror. No fire prunes anything.

### 5.2 The defect (the build of the base)

- **Nine shapes** (`probes/circuits.js`, `results/circuits-today.json`): each built on a panel, then
  copied whole (`fullCopy` + `world.add`) and saved and loaded (`serialize` / `deserialize` +
  `world.add`), then its head driven.

  | the shape | the original | copied | loaded |
  |---|---|---|---|
  | slider > text | follows | follows | follows |
  | slider > node > text | follows | **dead** | **dead** |
  | slider > node > node > text | follows | **dead** | **dead** |
  | node (input set by a program) > text | follows | **dead** | **dead** |
  | slider > slider > text | follows | **dead** | **dead** |
  | slider > text > text | follows | **dead** | **dead** |
  | slider > fanout > its pin > text | follows | **dead** | **dead** |
  | slider > the bang of a slider > text | follows | **dead** | **dead** |
  | palette > colour picker > a rectangle's colour | follows | **dead** | **dead** |

  After the plan (`results/circuits-after-the-plan.json`): all 27 cells follow, and every copy and
  loaded structure says on arrival what its original said.
- **The Degrees converter** (`probes/converter.js`, `results/converter-today.json`): as built it follows
  (°C set to 20: `20 | 20 | 68 | 68`). Duplicated, opened from its widget file and standing in a loaded
  world, the °C slider and °C text move and the °F text and slider stay (`30 | 30 | 68 | 68`). After
  the plan all four arrivals follow (`results/converter-after-the-plan.json`).
- **A slider in a cell** (`probes/sheet-cell.js`, `results/sheet-cell-today.json`): `A1 = new
  SliderWdgt`, `B1 = A1 * 2`. As entered the cell's slider holds one wire and NO edge. An outside slider
  wired onto it and set to 20: the cell's slider reads 20, `B1` reads 100 (wanted 40). Set to 21: `B1`
  100. The cell's slider set directly to 30: `B1` 60, and the edge now stands; the outside slider set
  to 10 afterwards: `B1` 20. After the plan the edge stands as entered and `B1` reads 40, 42, 60, 20
  (`results/sheet-cell-after-the-plan.json`).
- **The filed probe** (`probes/copied-circuit.js`; before the plan:
  `docs/archive/wires-for-any-value-widget/prototype/results/copied-circuit-before-the-plan.json`): the
  copy's node computes 66 and its text stays "20". After the plan the text reads "66", and "88" for the
  loaded one (`results/copied-circuit-after-the-plan.json`).
- **The three new tests, as they stand in the patches, on the build of the base**
  (`results/seen-failing/*-on-the-base.log`): each fails by its own claims (Appendix C lists them): the
  copied test by four assertion lines and both pictures, the loaded test by seven and both pictures,
  the sheet test by four and its picture. The sheet test fails the same way on U1 alone
  (`…-on-unit-1.log`), where the copied and the loaded test pass.
- **The rig as U2 leaves it, on the build of the base** (`seen-failing/rig-on-the-base.log`): five
  checks fail: "a copy joining after its target died keeps no wire record onto it", "nor a tracking
  subscription FROM it", "a wire made while a pass walks has its edge as the drain ends, and its target
  was told", "a wire whose target is destroyed in the pass that made it leaves no record and no edge",
  "a wire cut while a pass walks leaves no edge". On U1 alone the last three fail
  (`rig-on-unit-1.log`).

### 5.3 U1 (the proving clone)

- Build: `BUILD EXIT=0 OK`, every static gate. With `ensureTrackingEdges` left public the
  call-separation gate fails (96 self-only public methods against 95); private, it reads 95 of 95.
  `check-doc-narration`: OK, both root notes at their byte ceilings, unchanged.
- The two new tests pass every claim. Their pictures were LOOKED at (dpr 1): `image_1` shows the first
  converter cool (8, 46) and the copy or the opened one warm (26, 79), the active window's title dark;
  the copied test's `image_2` shows 8/46 and 10/50, the first board's note "mine" with its dial at the
  middle, the copy's note "84" with its dial to the right; the loaded test's `image_2` shows the left
  converter warm, the right cool, the board's note "84".
- The graph rig: `OK — 64 check(s)` (five new).
- Plants: `PLANT CHECK OK: 8 rows, 6 plants, each seen failing by its claim`.
- Axes: `AXIS MATRIX OK: 78 plays, 2 test(s) × 13 axes × 3`.
- Followers: each new test followed by `SystemTest_macroAnalogClockInspectEdit`, by mouse and by
  finger: exit 0, no `WORLD_INVENTORY_` line.
- `PRESUITE EXIT=0 OK`, thirteen legs PASS, 372 s; `dpr1`: 697 tests, failed 0, gate-violations 0.
  The suite by finger: 678 tests, failed 0. **No picture of the suite moved.**

### 5.4 U2 (the proving clone)

- Build: `BUILD EXIT=0 OK`; call separation 95 of 95; dead methods: 0 new.
- The new test passes every claim; its picture LOOKED at (dpr 1): the sheet with A1's slider near its
  left end and B1 reading 36, the outside slider at the right with its button near its top.
- The graph rig: `OK — 69 check(s)` (five more); its self-test: `SELFTEST PASS — 12 cases`, every rule
  planted (8 of 8).
- Plants: `PLANT CHECK OK: 14 rows, 9 plants, each seen failing by its claim` (U1's eight rows replayed
  on U2's tree: with no fire deriving, the "tracking edges only" plant now kills a copy's FIRST hop too).
- Axes: `AXIS MATRIX OK: 156 plays, 4 test(s) × 13 axes × 3` (the new test, U1's two, the switch test).
- Followers: the new test, then the switch test, then `SystemTest_macroAnalogClockInspectEdit`, on both
  pointers and both drives: four runs, exit 0, no `WORLD_INVENTORY_` line.
- **The whole suite under an observer** (`prototype/fire-census-observer.js`, 698 tests, all passing,
  165,018 cycles sampled): 42,602 fires, 9,872 of them by a widget holding wires, 546 inside a walk.
  At 13 of those the widget's list was held at that moment (the hold at work). **At no cycle's end did a
  widget standing in the world hold a wire list the index did not mirror. No fire met a wire onto a
  destroyed target.** One fire outside a walk met an unmirrored list: the duplicated switch of
  `SystemTest_macroASwitchDrivesWhatItIsWiredTo`, which fires from `_reactToBeingAdded` one line before
  the join walk declares it; the edge stands before the cycle's drain, and the test's claim that the
  copy tells its text holds.
- Four audit gates on the 23 tests that wire a widget in a cell or that this plan touches
  (`results/audit-tests.txt`): tier naming, notification settle, capstone, revisit: each PASSED.

### 5.5 Told on arrival (the alternative of §6.1, ruling 2)

- Broad (every joining widget that holds wires also fires; `probes/tell-on-arrival-plant.js`, the whole
  suite on a build with the join declaration): 89 of 695 tests fail, 9 gate violations. Scroll bars push
  their value into the panes they follow.
- Narrow (only a widget whose list the index did not mirror, and only for wires that are not tracking
  ones; `probes/arriving-wire-offers-plant.js`): the suite passes, 695 of 695: no test holds the case.
  `probes/arrival.js` does: a text set "by hand" after its wire last delivered reads "by hand" in the
  copy and the loaded structure when wires are declared (`results/arrival-after-the-plan.json`) and "30"
  when they offer; a slider whose bang is wired, set to 70 by hand, makes its text read "70" on arrival
  where the original reads "by hand" (`results/arrival-offered-on-arrival.json`).

### 5.6 What U2 changes that no person meets

- **A copy fired before it joins** (`probes/orphan-fire.js`). A slider wired to a text, copied
  (`fullCopy`), the copy set to 77 while it stands nowhere. Before the plan: the text reads 77 (the
  orphan derived its edge at that fire) (`results/orphan-fire-today.json`). After: the text stays 50;
  the copy added, its edge stands; the copy set to 78: the text reads 78
  (`results/orphan-fire-after-the-plan.json`). A chain copied whole and fired as an orphan: before, its
  first hop moves and the second never does, even after it is added (`61 > 50`, then `62 > 50`); after,
  nothing moves until it is added, then the whole chain follows (`62 > 62`).
- **Passes** (`probes/pass-count.js`; passes/recomputes of each drain a step caused):

  | the step | before | after |
  |---|---|---|
  | `A1 = new SliderWdgt` | 2/1 | 3/2 |
  | `B1 = A1 * 2` | 2/1 | 2/1 |
  | an outside slider wired onto the cell's slider | 1/0 | 2/1 |
  | the outside slider set to 20 | 1/0 (`B1` stays 100) | 2/2 (`B1` = 40) |
  | the cell's slider set to 30 | 2/2 | 2/2 |
  | the outside slider set to 10 | 2/2 | 2/2 |

  The one cost is a pass at the making of a cell that hosts a value widget: the wire the cell makes now
  delivers its offer, which marks the cell's record (`CellWdgt.cellInput`). The rows that read 1/0
  before are the dead circuit.

### 5.7 The cost of the join walk (`probes/join-cost.js`)

A panel of 1000 sliders, each wired to a text of its own (3001 widgets, 1000 holding wires), copied
and added; the walk alone timed, mean of 7:

| | the walk, the first add | the walk again (a re-add) | undeclared after it |
|---|---|---|---|
| before the plan (`results/join-cost-today.json`) | 0.06 ms | 0.06 ms | 1000 |
| after (`results/join-cost-after-the-plan.json`) | 0.25 ms | 0.16 ms | 0 |
| a structure of 2001 widgets and no wire, before and after | 0.02 ms | 0.02 ms | 0 |

The copy itself (`fullCopy`) takes about 520 ms for that structure. The walk is not a cost a person
can meet.

### 5.8 The rehearsal (fresh clones, the patches as shipped, this plan's own steps)

Taken 2026-12-31, 17:41 to 19:30, on fresh clones of both repositories at the base commits, under a
second scratch folder shaped like the workspace (the fonts and the `node_modules` linked in). This
plan's folder was placed in the clone and committed as the plan's own commit; then every step of §7 was
run as written, `fg` on its test rails, the patches applied as shipped. Each line below is the run's
own.

- **U1.** Step 1: Fizzygum 7 ` M`; tests 1 ` M` and 2 `??`. Step 3: `BUILD EXIT=0 OK` (under a
  minute). Step 4: 2 of 2 tests `mouse rc=0 finger rc=0` (about 90 s). Step 5:
  `OK — unit u1: 16 pictures of 2 test(s), each with the hash the plan records; no other reference changed`.
  Steps 7, 8 and 9, side by side (87 s): `AXIS MATRIX OK: 78 plays, 2 test(s) × 13 axes × 3`; the four
  follower runs exit 0, no `WORLD_INVENTORY_` line;
  `PLANT CHECK OK: 8 rows, 6 plants, each seen failing by its claim`. Step 10:
  `PRESUITE EXIT=0 OK — static:PASS(246s) dpr1:PASS(124s) script:PASS(160s) apps:PASS(124s) parts:PASS(105s) menusweep:PASS(60s) pinsweep:PASS(13s) graph:PASS(21s) paint:PASS(130s) refs:PASS(1s) census:PASS(13s) serialization:PASS(193s) fracplane:PASS(7s) total=380s`;
  `tests: 697 | failed: 0 | gate-violations: 0 | shards complete: 5/5`; by finger
  `tests: 678 | failed: 0 | gate-violations: 0 | shards complete: 8/8` (103 s). Step 11: tests staged
  as 36 `A`, 1 `M`; Fizzygum as 7 `M`.
- **U2.** Step 1: Fizzygum 6 ` M`; tests 3 ` M` and 1 `??`. Step 3: `BUILD EXIT=0 OK` (48 s). Step 4:
  1 of 1 test `mouse rc=0 finger rc=0` (57 s). Step 5:
  `OK — unit u2: 4 pictures of 1 test(s), each with the hash the plan records; no other reference changed`.
  Steps 7, 8 and 9, side by side (169 s): `AXIS MATRIX OK: 156 plays, 4 test(s) × 13 axes × 3`; the
  four follower runs exit 0, no `WORLD_INVENTORY_` line;
  `PLANT CHECK OK: 14 rows, 9 plants, each seen failing by its claim`. Step 9b (233 s):
  `tests: 698 | failed: 0 | gate-violations: 0 | shards complete: 8/8`; the grep printed the one line,
  `1 FIRE-UNMIRRORED class=ToggleButtonWdgt where=event held=false orphan=false`, and 8 install lines.
  (Its counts: 42,527 fires, 9,847 by a widget holding wires, 521 inside a walk, 13 with a held list,
  164,137 cycles. They differ a little from §5.4's: a run on the real clock plays as many frames as
  its machine gives it.) Step 10:
  `PRESUITE EXIT=0 OK — static:PASS(219s) dpr1:PASS(166s) script:PASS(150s) apps:PASS(123s) parts:PASS(105s) menusweep:PASS(67s) pinsweep:PASS(8s) graph:PASS(16s) paint:PASS(181s) refs:PASS(0s) census:PASS(11s) serialization:PASS(188s) fracplane:PASS(19s) total=390s`;
  `tests: 698 | failed: 0 | gate-violations: 0 | shards complete: 5/5`;
  `124 marked call(s), 124 made straight by 21 scriptingApi test(s)`;
  `MENU CLICK SWEEP OK (9729 items + 167 prompt OKs across 1285 menus; 24/24 menu contributors reached; …)`;
  `[graph-liveness] OK — 69 check(s)`; by finger
  `tests: 679 | failed: 0 | gate-violations: 0 | shards complete: 8/8` (102 s). Step 11: tests staged
  as 10 `A`, 3 `M`; Fizzygum as 6 `M`.
- **The rehearsal's trees are the proving clone's.** After U2's commits, the tests repository's
  `tests`, `scripts`, `Automator-and-test-harness-src` and `CLAUDE.md` are the proving clone's object
  for object (`git rev-parse HEAD:tests` prints one tree in both, every picture and record in it), and
  so are Fizzygum's `src`, `buildSystem`, `docs/architecture`, `docs/specs` and `CLAUDE.md`.
- **U3.** Step 1: 1 ` M`, `docs/BACKLOG.md`. Step 2: `fg doc-narration` printed one line, beginning
  `OK — `, with `Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-tests/CLAUDE.md 69206 of 69206 bytes`.
  Step 3: `HOMEPAGE EXIT=0 OK` (113 s). Step 4 (81 s in all):
  `✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 23 tests; …`,
  `✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 23 tests.`,
  `✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout schedules during paint across 23 tests.`
  and
  `revisit-gate: OK — re-visit profile matches the baseline (0 tests with allowed up-edge re-visits, 0 flushes; 23/23 test buckets observed a layout visit).`
  Step 5: the probe printed `"copyAfterDrive"` with `"nodeOutput": 66` and `"text": "66"`, and
  `"loadedAfterDrive"` with `"nodeOutput": 88` and `"text": "88"`. Step 6, the gauntlet, alone on the
  machine, on the tree of all three units (62 min):
  `GAUNTLET EXIT=0 OK — static:PASS(192s) dpr1:PASS(451s) script:PASS(331s) apihold:PASS(504s) dpr2:PASS(490s) webkit:PASS(566s) apps:PASS(122s) parts:PASS(96s) menusweep:PASS(73s) pinsweep:PASS(9s) graph:PASS(16s) selftests:PASS(2558s) paint:PASS(478s) tiernaming:PASS(477s) settle:PASS(1038s) capstone:PASS(502s) refs:PASS(171s) revisits:PASS(502s) census:PASS(12s) serialization:PASS(161s) storage:PASS(482s) islandtruth:PASS(484s) vmtruth:PASS(484s) finger:PASS(748s) dpr2-script:PASS(320s) webkit-script:PASS(346s) paint-script:PASS(268s) tiernaming-script:PASS(290s) settle-script:PASS(950s) capstone-script:PASS(318s) revisits-script:PASS(353s) storage-script:PASS(388s) islandtruth-script:PASS(404s) vmtruth-script:PASS(344s) total=3740s`:
  34 legs of 34, none run a second time; `dpr1`, `dpr2` and `webkit` each
  `tests: 698 | failed: 0 | gate-violations: 0`, `finger` `tests: 679 | failed: 0`;
  `[selftests] OK — 31 self-test(s), 969 cases`. Step 7: the folder moved; the old path is named
  nowhere outside it in either repository; `fg doc-narration` printed its `OK — ` line again; the
  commit took `messages/u3-fizzygum.txt` from the moved folder. Not run in the rehearsal: the words of
  step 7 that are the executor's (the archive stamp, the "As built" section, the index line, the memory
  note).
- **What the rehearsal changed in this plan**: no patch, no tool, no list. Its first capture did not
  start, because the fresh clone had no font bundles (they stand outside git, in the real checkout):
  scaffolding of the clone, nothing an executing session in the real checkouts meets.

---

## 6. Decisions

### 6.1 Ruled by the owner, 2026-12-31 (each was the author's recommendation)

| # | The question | The ruling |
|---|---|---|
| 1 | Where the edges of an arriving list are declared | **As the widget joins the world**: the walk in `Widget._addNoSettle` asks each widget that holds wires one public `Wiring.declareEdges`. Not where a node recomputes. |
| 2 | Whether a copy is told its driver's value on arrival | **No. Declare, move nothing.** A copy stays a copy: it says what its original says, and follows the next change. |
| 3 | How far | **(b): the join as unit 1, then the engine holds a wire-list request made while a pass walks and makes it as the walk ends; `Wiring.fire` then only marks, its lazy derivation and its prune deleted.** Not the join alone. |
| 4 | The tests | Copied: the Degrees converter duplicated from its window's menu. Loaded: the converter opened from its widget file, and in a saved and loaded desktop. With (b): a slider a formula put in a sheet cell follows a wire from outside at once. A planted fault for each, each seen failing. The comment in `SystemTest_macroASwitchDrivesWhatItIsWiredTo` is rewritten; its claims and pictures stand. |

### 6.2 Still the owner's

Nothing blocks the plan. One consequence was settled by the author inside ruling 3 and is the owner's
to overrule: §6.3, item 1.

### 6.3 Settled by the author inside those rulings (say if any should be otherwise)

1. **A copy that a PROGRAM fires before adding it to the world delivers nothing.** Today such an
   orphan copy derives its own first hop at that fire: a program that copies a wired slider and sets the
   copy's value, without ever adding the copy, moves the ORIGINAL's target (MEASURED, §5.6: the text
   reads 77). After U2 it moves nothing until it has joined; added, it is declared and works. No person
   can do this (a duplicate stands on the desktop at once), and no test of the suite does it (MEASURED:
   across the 695 tests, on three builds, no orphan widget's fire derives an edge). The alternative,
   declaring a list as the copy is MADE, would keep every copy that is never added in the engine's
   strong maps for good.
2. **The declaration is asked of the producer's `Wiring` by the engine** (`producer.wiring()
   .declareEdges()`), not re-implemented in the engine from `producer.wires`. The engine already asks a
   producer's wiring to un-wire (`severWiresIntoDyingNode`); the prune and the tracking half then cannot
   be forgotten by a second copy of the declaration.
3. **The hold is at ONE engine entry, `ensureWireEdges`, and is by producer.** A Set of producers, no
   list of requests: what is declared is the list as it stands when the walk ends.
4. **`ensureTrackingEdges` becomes private** (`_ensureTrackingEdges`), as the call-separation gate
   requires once its last outside caller (the join walk) asks `declareEdges` instead.
5. **The graph rig's two labels that name "re-declared … on fire" are reworded in U2**, where a fire
   stops declaring; the label its self-test matches by is not touched.
6. **The two new circuit tests carry a second, small circuit (a dial and a note on a board)** for the
   "told nothing" claim: the converter is a ring, where every target is rewritten by its own driver and
   an offer on arrival cannot be seen.
7. **The copied test duplicates by the window's own menu, the loaded test by the scripting calls**
   (`world.loadWidget`, `world.loadWorld`): the file dialog is the browser's and cannot be driven; the
   calls are the step the file gesture itself makes.
8. **A tracking wire's opposite edge is left as it is** (added where asked, inside a walk too): §3.2's
   last point, filed in §11.

---

## 7. The units

In this section `ROOT` is `/Users/davidedellacasa/code/Fizzygum-all` and `PLAN` is
`ROOT/Fizzygum/docs/plans/copied-circuit-edges`. Write both out in full in every command.

U1 and U2 each close on a green presuite and a green suite by finger; U3 closes on the one gauntlet.
A unit is two commits, the tests repository first, each with the message file this plan ships
(`PLAN/messages/`), ended by your attribution lines. (U3 has no tests commit.)

**Before U1 the plan's folder is committed, alone** (§0.5, step 3): each unit commits with
`git add -A`. `git -C ROOT/Fizzygum status --short` prints nothing when U1 starts.

**If a patch does not apply**, the tree moved since this plan was cut. Do not force it (`--3way`,
`--reject`) and do not edit it. Appendix B says, file by file, what each patch does; where a hunk's
context moved but the method it changes stands, make the same edit by hand, then go on. Where what the
patch changes is no longer there, stop and report.

**No ceiling, baseline or allowlist changes in this plan.** Call separation stays at 95 of 95, the two
root notes stay at their byte ceilings (neither is edited), dead methods gains nothing. A gate that
prints another number is a finding: stop and report.

**The counts.** 695 tests before U1; 697 after it; 698 after U2. By finger: 676, 678, 679.

**A command's working directory.** A script of the tests repository is run as
`cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests && node scripts/…` in ONE command (the guard
hook refuses a tests script run from another repository). Give `--prelude=`, `--tests-repo=` and
`--from=` absolute paths. The plan's own programs (`PLAN/prototype/*.js`, `*.sh`) are run by absolute
path from anywhere.

### The loop of U1 and U2 (eleven steps; `uN` is `u1` or `u2`)

1. **Apply.** `git -C ROOT/Fizzygum apply --check PLAN/patches/uN-fizzygum.patch`, then the same
   without `--check`; then both for `git -C ROOT/Fizzygum-tests` with `PLAN/patches/uN-tests.patch`.
   `git status --short` of each repository shows what the unit's section says.
2. **Read** the unit's source diff against Appendix B: every file listed is changed, and no other.
3. **Build.** `ROOT/fg build > /tmp/fg-build-run.log 2>&1`, in the background;
   `/tmp/fg-build.verdict` reads `BUILD EXIT=0 OK`. The build runs every static gate.
4. **Capture** the new tests' pictures, on both pointers:
   `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=PLAN/prototype/results/uN-pictures.txt > /tmp/uN-capture.log 2>&1`,
   in the background. The log holds one line a test, each `<name> mouse rc=0 finger rc=0`. (A capture
   that did not start says why in `/tmp/cap-<test>-<pointer>.log`.)
5. **Check what was captured.**
   `node PLAN/prototype/check-new-references.js --tests-repo=ROOT/Fizzygum-tests --unit=uN`: its last
   line begins `OK — unit uN:` and is the one the unit's section quotes. It holds each new picture to the
   hash this plan was proven with (a reference's name carries the hash of its raw pixels), and requires
   that no reference outside the unit's new tests changed. A picture with another hash, or a moved
   picture of another test, is a FINDING: stop and report. Never capture over it.
6. **LOOK.** Open each new test's pictures at dpr 1
   (`ROOT/Fizzygum-tests/tests/<name>/automation-assets/…/SWCanvas/ceilPixRatio_1/*.png`; the finger's,
   under `finger/`, carry the same hashes) and read them against the test's own words in Appendix C.
7. **Every axis.**
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 --from=PLAN/prototype/results/uN-axis-tests.txt > /tmp/uN-axis.log 2>&1`,
   in the background. Its last line is the unit's `AXIS MATRIX OK: …`.
8. **Followers.** Four runs from `Fizzygum-tests`, the unit's sequence (its section names it) with no
   flag, with `--pointer=finger`, with `--drive=script`, and with both, each appending to
   `/tmp/uN-followers.log`. Each exits 0, and `grep -c WORLD_INVENTORY_ /tmp/uN-followers.log` prints 0.
9. **Plants.**
   `node PLAN/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN > /tmp/uN-plants.log 2>&1`,
   in the background. Its last line is the unit's `PLANT CHECK OK: …`. A plant that leaves its test
   passing means a rule nothing holds: stop and report. Steps 7, 8 and 9 may run side by side, as the
   rehearsal ran them (8 browsers, 1 and 6); step 10's two runs each run alone.
10. **The gate.** `pgrep -lf legacyScreenSaver` prints nothing (else `pkill -f legacyScreenSaver`).
    `ROOT/fg presuite > /tmp/fg-presuite-run.log 2>&1`, in the background: `/tmp/fg-presuite.verdict`
    reads `PRESUITE EXIT=0 OK`, every leg `PASS`, and `/tmp/fg-dpr1.log` holds the unit's test count
    with `failed: 0`. Then, from `Fizzygum-tests`:
    `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/uN-finger.log 2>&1`, in
    the background: exit 0, the unit's finger count, `failed: 0`.
11. **Commit**, the tests repository first. Copy `PLAN/messages/uN-tests.txt` to `/tmp/msg.txt`, append
    a blank line and your attribution lines, `git -C ROOT/Fizzygum-tests add -A`, read
    `git status --short` against the unit's section, `git -C ROOT/Fizzygum-tests commit -F /tmp/msg.txt`.
    Then the same for `ROOT/Fizzygum` with `PLAN/messages/uN-fizzygum.txt`.

### 7.1 U1: a joining widget declares its wire list

- **After step 1.** Fizzygum: 7 ` M` (`src/basic-widgets/Wiring.coffee`, `Widget.coffee`,
  `WireSpec.coffee`, `src/dataflow/DataflowEngine.coffee`, `src/dataflow/CLAUDE.md`,
  `docs/specs/dataflow-engine-spec.md`, `docs/architecture/widget-authoring-guidelines.md`). Tests:
  1 ` M` (`scripts/graph-liveness-headless.js`) and 2 `??` (the two new test directories).
- **Step 5 prints** `OK — unit u1: 16 pictures of 2 test(s), each with the hash the plan records; no other reference changed`.
- **Step 6, what the pictures must show**: Appendix C.1 and C.2. In short: `image_1` of both tests (the
  same pixels) has the first converter cool (8 and 46) on the left and the second warm (26 and 79) on
  the right; the copied test's `image_2` has 8/46 and 10/50, and under them two boards, the left note
  reading "mine", the right "84"; the loaded test's `image_2` has the left converter warm, the right
  cool, and one board whose note reads "84". No focus ring stands on any board.
- **Step 7 prints** `AXIS MATRIX OK: 78 plays, 2 test(s) × 13 axes × 3`.
- **Step 8's sequence:**
  `node scripts/run-sequence-headless.js SystemTest_macroACopiedCircuitWorksPastItsFirstWidget SystemTest_macroALoadedCircuitWorksPastItsFirstWidget SystemTest_macroAnalogClockInspectEdit >> /tmp/u1-followers.log 2>&1`
  (flags, where there are any, go before the names).
- **Step 9 prints** `PLANT CHECK OK: 8 rows, 6 plants, each seen failing by its claim`.
- **Step 10:** 697 tests, `failed: 0`; by finger 678, `failed: 0`.
- **Step 11.** Tests: 37 files staged (1 `M`, 36 `A`: each test's two files and its sixteen reference
  files). Fizzygum: 7 `M`.
- `Wiring.fire` still derives after this unit (the patch only renames the helper it calls); U2
  removes that. Do not anticipate it here: U1 must stand green alone.

### 7.2 U2: the engine holds a list that changes inside a walk; a fire only marks

- **After step 1.** Fizzygum: 6 ` M` (`src/dataflow/DataflowEngine.coffee`,
  `src/basic-widgets/Wiring.coffee`, `Widget.coffee`, `src/WorldWdgt.coffee`, `src/dataflow/CLAUDE.md`,
  `docs/specs/dataflow-engine-spec.md`). Tests: 3 ` M` (the graph rig; the switch test's two files) and
  1 `??` (the new test's directory).
- **Step 5 prints** `OK — unit u2: 4 pictures of 1 test(s), each with the hash the plan records; no other reference changed`.
- **Step 6, what the picture must show**: Appendix C.3: the sheet, A1 a slider with its button near the
  left end, B1 reading 36, B2 selected; a tall slider on the desktop at the right, its button near the
  top.
- **Step 7 prints** `AXIS MATRIX OK: 156 plays, 4 test(s) × 13 axes × 3`.
- **Step 8's sequence:**
  `node scripts/run-sequence-headless.js SystemTest_macroASliderInACellFollowsAWireFromOutside SystemTest_macroASwitchDrivesWhatItIsWiredTo SystemTest_macroAnalogClockInspectEdit >> /tmp/u2-followers.log 2>&1`.
- **Step 9 prints** `PLANT CHECK OK: 14 rows, 9 plants, each seen failing by its claim`.
- **Step 9b, U2 only: no fire had anything left to derive.** From `Fizzygum-tests`, in the background,
  alone:
  `node scripts/run-all-headless.js --audit-prelude=$(node scripts/lib/audit-head.js /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/copied-circuit-edges/prototype/fire-census-observer.js) --audit-dir=/tmp/u2-fire-census > /tmp/u2-fire-census.log 2>&1`.
  It exits 0 with 698 tests, `failed: 0`. Then
  `grep -h 'FIRE-UNMIRRORED\|FIRE-PRUNABLE\|UNMIRRORED-AT-CYCLE-END\|OBSERVER-ERROR' /tmp/u2-fire-census/* | sed 's/^.*FIRECENSUS //' | sort | uniq -c`
  prints exactly one line:
  `1 FIRE-UNMIRRORED class=ToggleButtonWdgt where=event held=false orphan=false`
  (the duplicated switch of `SystemTest_macroASwitchDrivesWhatItIsWiredTo`, firing from
  `_reactToBeingAdded` one line before the join walk declares it: §5.4). Any other line is a wire list
  the engine did not know when its widget fired: a FINDING, stop and report. And
  `grep -c 'installed fireCensus=1' /tmp/u2-fire-census.log` prints 8 (the observer ran in every shard).
- **Step 10:** 698 tests, `failed: 0`; by finger 679, `failed: 0`.
- **Step 11.** Tests: 13 files staged (3 `M`, 10 `A`). Fizzygum: 6 `M`.

### 7.3 U3: the ledger, the closing checks, the close

Fizzygum only.

1. **Apply** `git -C ROOT/Fizzygum apply --check PLAN/patches/u3-fizzygum.patch`, then without
   `--check`: 1 ` M`, `docs/BACKLOG.md` (the item this plan closes leaves the queue; this plan's ledger,
   below, already holds it).
2. `ROOT/fg doc-narration`: its first line begins `OK — `.
3. **The production tree.** `ROOT/fg homepage > /tmp/fg-homepage-run.log 2>&1`, in the background:
   `/tmp/fg-homepage.verdict` reads `HOMEPAGE EXIT=0 OK`. (It builds the production profile, runs its
   smoke, and puts the dev build back. `Wiring` and the engine are core, so both are in the production
   image; the smoke's snapshot round trip is the one check that loads a world on that tree, and a loaded
   world's widgets now declare as they join.)
4. **Four audits on the tests that wire a widget in a cell and the tests this plan touches**, from
   `Fizzygum-tests`, one at a time, each in the background:
   `L="$(paste -sd, /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/copied-circuit-edges/prototype/results/audit-tests.txt)"; node scripts/tier-naming-audit/tier-naming-gate.js --tests=$L > /tmp/u3-tiernaming.log 2>&1`,
   then the same with `node scripts/notification-settle-audit/settle-gate.js`, with
   `node scripts/end-of-cycle-audit/capstone-gate.js` and with `node scripts/revisit-gate.js` (each
   command starts with the `L=…;` assignment: a shell variable does not outlive one command). The first
   three exit 0 and print a line beginning `✓` that says `GATE PASSED`; the fourth exits 0 and prints
   `revisit-gate: OK`. Exit 2 means the run measured nothing: report it, it is no pass. (The gauntlet
   runs all four on the whole suite; these find a fault in minutes, with the test named. U2 adds a pass
   to a drain in which a cell hosts a value widget: these are the gates that would see a settle it
   disturbed.)
5. **The filed probe, for the record:**
   `cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests && mkdir -p .scratch/circuit-probes && cp /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/copied-circuit-edges/prototype/probes/*.js .scratch/circuit-probes/ && node .scratch/circuit-probes/copied-circuit.js`.
   It prints `"copyAfterDrive"` with `"nodeOutput": 66` and `"text": "66"`, and `"loadedAfterDrive"` with
   `"text": "88"`: the defect as filed is gone. (`.scratch/` is gitignored.)
6. **The ONE gauntlet**, alone on the machine. `pgrep -lf legacyScreenSaver` prints nothing.
   `ROOT/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`, in the background (about an hour: 62 minutes in
   the rehearsal); `/tmp/fg-gauntlet.verdict` reads `GAUNTLET EXIT=0 OK`. If it is not green: stop and report, naming
   the leg, its tally (`FAIL` or `FAIL(passed-alone)`) and its kept log
   (`/tmp/fg-<leg>.parallel-fail.log`). Do not run it again in the hope that it passes.
7. **The close**, as `ROOT/.claude/skills/close-arc/SKILL.md` says, with this run's grant in place of
   its wait:
   - `git -C ROOT/Fizzygum mv docs/plans/copied-circuit-edges docs/archive/copied-circuit-edges`;
   - in the moved plan: an archive stamp ABOVE the status block, which stays, in the form of the first
     block of `docs/archive/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`
     (`> **ARCHIVED <date> — CLOSED, COMPLETE, on one green gauntlet, <n> legs of <n>.**`, then each
     commit's sha, where the living rules stand, and the gauntlet's verdict line); a section
     `## As built (<date>): what the plan did not foresee` before `## BACKLOG ledger`, saying everything
     that differed from this plan, or that nothing did; and the date of the close in the ledger's
     `CLOSED` line;
   - in `docs/BACKLOG.md`, the heading of the residual section
     `archive/wires-for-any-value-widget/…` stays as it is (two of its items remain);
   - one line in `docs/archive/INDEX.md`, above the line of `wires-for-any-value-widget/` and in its
     form (`- **`copied-circuit-edges/copied-circuit-edges-plan.md`** — COMPLETE <date> (…). …`: how it
     was authored, then what stands now, in the present tense);
   - `git -C ROOT/Fizzygum grep -n 'plans/copied-circuit-edges'` and the same in `ROOT/Fizzygum-tests`
     print nothing outside the plan's own folder (the new tests' `provenance` names the plan by its
     name, not its path);
   - the memory note `copied-circuit-edges-arc.md` and its `MEMORY.md` line: done, the shas, and what
     the run learned;
   - `ROOT/fg doc-narration` again: `OK — `;
   - one commit of Fizzygum with `PLAN/messages/u3-fizzygum.txt` (now under
     `docs/archive/copied-circuit-edges/messages/`) and your attribution lines.
8. **NEVER PUSH.** Report: the commits of both repositories, the gauntlet's verdict line, everything
   that differed from this plan, and what §11 files. Your final report IS the end-of-arc review.

---

## 8. Verification, in one place

| when | what | green means |
|---|---|---|
| every build | the static gates (`ROOT/fg build`) | `BUILD EXIT=0 OK` |
| U1, U2 | the captured pictures against the recorded hashes | `OK — unit uN: …` |
| U1, U2 | the axis matrix | `AXIS MATRIX OK: …` |
| U1, U2 | followers on both pointers and both drives | exit 0, no `WORLD_INVENTORY_` line |
| U1, U2 | the plant check | `PLANT CHECK OK: …` |
| U2 | the suite under the fire observer | one known line, no other |
| U1, U2 | `ROOT/fg presuite` (about 6 min) | `PRESUITE EXIT=0 OK`, the unit's count, `failed: 0` |
| U1, U2 | the suite by finger, virtual clock (about 2 min) | exit 0, the unit's finger count, `failed: 0` |
| U3 | `ROOT/fg homepage`; four audits on 23 tests; the filed probe | `HOMEPAGE EXIT=0 OK`; passed four times; "66" and "88" |
| U3 | ONE `ROOT/fg gauntlet` (about an hour) | `GAUNTLET EXIT=0 OK` |

The gauntlet is run once, at the close. Legs of it that hold this plan's risk and are not in the
presuite: the audits' whole-suite runs (`tiernaming`, `settle`, `capstone`, `revisits`: a drain in
which a cell hosts a value widget has one more pass), `selftests` (the graph rig's own proof replays
its section 1 with the new checks in it), `vmtruth` (the engine now holds producers in a Set between a
request and its walk's end: it must hold none past the walk), `storage` and `islandtruth`, `dpr2`,
`webkit` and `finger` (the new pictures at the other density and engine: the captures write both
densities, the axis matrix plays both engines), and the script twins.

---

## 9. Risks, and what bounds each

| The risk | What bounds it |
|---|---|
| The join walk now rebuilds forward edges for every joining widget that holds wires: cost on a large add | MEASURED (§5.7): 3001 widgets holding 1000 wires, the walk is 0.25 ms at the first add and 0.16 ms again, against 0.06 ms today; a structure with no wire is unchanged (0.02 ms). The copy itself is 520 ms. |
| A widget that joins INSIDE a walk (a cell hosting a widget its formula made) declares there | U1: `ensureWireEdges` is skipped inside a drain, as today, so nothing changes. U2: it is held to the walk's end. The index is never rebuilt under a walk in either unit. |
| A held producer dies before the walk ends | `removeAllEdgesOf` forgets it. Rig check + plant (§A.3). |
| A wire's target dies before the walk ends | `declareEdges` prunes first. Rig check + plant. |
| The walk throws (a sink's setter throws; only `dataflowRecompute` errors are caught) | The flag is lowered and the held lists declared in the `finally`. READ, not planted: no shipped sink throws, and the engine's own drain flag relies on the same construct. |
| A fire no longer prunes: could a record onto a destroyed target stand in the world? | Only on a list the index does not know, and after U2 no such list stands in the world: death severs every known one, the join and the walk's end prune the rest. Rig checks: "no edge stands onto the destroyed target once the producer fires", "nothing was delivered into the destroyed widget across a drain". |
| One more pass in a drain where a wire is made inside a walk | MEASURED (§5.6): a slider cell's making goes from 2 passes to 3, once, at the cell's making; every later change is unchanged. The suite's revisit and capstone audits are the gauntlet's. |
| A picture of the suite moves | MEASURED: none, on either unit (§5.3, §5.4: presuite and the finger suite green with no recapture). A copy says what its original says; a wire made in a cell tells a cell that already holds that value. |
| Tests or scripts that name `ensureTrackingEdges` | MEASURED (§5.1): none in `Fizzygum-tests`; in `Fizzygum`, comments in `WireSpec.coffee`, `DataflowEngine.coffee` and `src/dataflow/CLAUDE.md`, each edited by U1's patch. |

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

Each was measured on today's build by a run-time stand-in (`prototype/probes/circuits.js`,
`CIRCUIT_PATCH=<letters>`; results under `prototype/results/`), nine shapes, each copied and each saved
and loaded.

| The alternative | What was measured | Why it is refused |
|---|---|---|
| **The node derives its edges where it marks itself** (`PatchNodeWdgt.updateTarget`: the filed line) — stand-in `U` | 2 of 9 deliver (today: 1). The one it adds is a node whose input a PROGRAM sets at event time. `slider > node > text`, the filed shape, stays dead. | A node driven by a wire recomputes inside the walk, where the derivation is skipped. And the node is one driven class of many. |
| **The same, with the mid-drain skip removed** — stand-in `UM` | 3 of 9 deliver at the first change, 4 deliver ONE CHANGE LATE, 2 stay dead. | The edge is derived during the pass that needed it: the first value is lost. And it rebuilds a producer's edges under the walk that is iterating them. |
| **Tell a copy its driver's value as it arrives, for every wire** (an offer at the join) | Planted on the whole suite: 89 of 695 tests fail (scroll bars push their own value, 50, into the panes they follow). | A tracking control must never push on arrival; and see the next row. |
| **The same, for plain wires only** | The suite passes (no test has the case). Probe `arrival.js`: a target typed over since its wire last delivered reads the driver's value in the copy ("30", "70") where the original reads "by hand". | A copy would not say what its original says. Ruled (§6.1, 2). |
| **Declare a list as the copy is made** (in `fullCopy` or the deserializer) | READ: the engine's maps are strong; a copy never added would stay in them, with every target it names. | A leak by construction, for a case (a program firing an orphan copy) no person can reach. |
| **The join alone (U1 with no U2)** | U1 is green on its own (§5.3) and repairs every copied and loaded circuit. A slider in a cell driven from outside stays dead (§5.2), a wire cut in a walk keeps its edge, and `fire` keeps a derivation that serves one case. | Leaves the second mechanism in place. Ruled (§6.1, 3). |
| **Declare the held lists when the drain ends, not each walk** | Plant `u2-held-wire-lists-wait-for-the-drains-end.js`: the rig's "…and its target was told" fails. | A wire made in a walk would not offer its value. |

---

## 11. Out of scope, filed, and the limits that stay

- **A tracking wire's opposite edge is added where it is asked, inside a walk too** (`trackTarget`,
  the join's `_ensureTrackingEdges`). Unchanged by this plan; no probe or test met a fault. Low,
  unreached: a LEDGER line in §"BACKLOG ledger", not a queue item.
- **The per-event lane** (`firesPerEvent`) still pools (the engine's own note in `markStale`). Not
  touched.
- **A copy fired by a program before it joins** delivers nothing after U2 (§6.3, 1). Not a defect:
  stated in `Wiring.declareEdges`'s comment and in `src/dataflow/CLAUDE.md`.
- **`Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` are not edited.** Neither states the rule this
  plan changes, and both stand AT their byte ceilings (35632 of 35632, 69206 of 69206).
- **No change to what is saved.** Wires were always saved; edges never are. A file written before the
  plan loads the same (and no compatibility is owed in any case).
- **The spreadsheet's reference edges** (a cell reading a cell) are declared at formula commit, by the
  sheet, and were never in this defect.

---

## As built (2026-12-31): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited, with the file counts §7 states, and every figure a unit
asks to compare was the one given: the pictures by their hashes (16, then 4), the plants, each failing by its claim (8
rows, 14), the axis matrices (78 plays, 156), the four followers of each unit with no `WORLD_INVENTORY_` line, the
presuites (697 tests, 698) and the suites by finger (678, 679) with no failure, call separation at 95 of 95, the graph
rig's checks (64, 69), the menu sweep's 9729 items, the scripting API's 124 calls, the commits' file counts, the
production tree, the four audits across the 23 tests, the filed probe ("66" and "88"). The fire observer printed its one
known line and no other (42,602 fires, 9,842 by a widget holding wires, 516 inside a walk, 13 with a held list, 164,628
cycles). No picture of the existing suite moved, and nothing was stopped on. What follows is the rest.

**One living line the patches left stating the retired rule.** `NOMENCLATURE.md`'s row for `Wiring.fire` said the fire's
wiring "derives its edges from its `wires`, then `markStale`". No patch touches that file, and a grep of the living text
for the retired rule found it after U2. This close rewords the clause: a fire marks its widget stale and derives no edge.

**The kept rig logs of `seen-failing/` are the same size** (`rig-on-the-base.log`, `rig-on-unit-1.log`), which reads like
one file copied twice. They are two runs: `PASS` and `FAIL` are words of one length, and the logs differ in the two
checks U1 repairs and in the count (five failing, three).

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3597 s, none run a second time; `dpr1`, `dpr2` and `webkit`
each played 698 tests and `finger` 679, none failed; the self-tests 31 files, 969 cases. No known CPU hog ran. Nothing
under `src/`, `buildSystem/`, the tests or the harness changed after it. The presuites closed U1 in 359 s and U2 in 387.
Beside the gauntlet there was one short look at its logs about every five minutes.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

- [x] **A copied or loaded circuit is dead past its calculating node** — a node marks itself stale and never derives the engine's edges from its wires (`PatchNodeWdgt.updateTarget`); only a fire or a new wire does. Measured: slider, node, text copied whole or saved and loaded, the text never follows — reachable, medium.
  CLOSED 2026-12-31: the owner's rulings 1 to 4 (2026-12-31), U1 and U2. The fault was not the node's: no widget driven by a wire derived its edges, so every copied or loaded circuit was dead past its first driven widget. A wire list is now declared as its widget joins the world (`Wiring.declareEdges`, asked by the walk in `Widget._addNoSettle`), and one that changes while the engine walks a pass is held and declared as that walk ends; a fire only marks. Held by `SystemTest_macroACopiedCircuitWorksPastItsFirstWidget`, `SystemTest_macroALoadedCircuitWorksPastItsFirstWidget`, `SystemTest_macroASliderInACellFollowsAWireFromOutside` and the graph rig's section 1.

Noted, not queued (a limit by design, or one nobody reaches through the product):

- A tracking wire's opposite edge is added where it is asked, inside a walk too (`Wiring.trackTarget`,
  `_ensureTrackingEdges`); a wire list's forward edges are held to the walk's end and that edge is not.
  No probe or test met a fault in it (§3.2, §11).
- A copy that a program fires before adding it to the world delivers nothing; added, it is declared and
  works (§5.6, §6.3 item 1). No person can do this.
- A duplicated switch fires from `_reactToBeingAdded` one line before the join walk declares its list
  (§5.4); the edge stands before the cycle's drain, so its wire delivers.

---

## 12. References

- `docs/archive/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`: the arc this one stands
  on; its §5.6 (the defect as first met) and §11 (as filed); this plan's model for its form, its tools
  and its close.
- `src/dataflow/CLAUDE.md`: the engine in one page (after U2 it states the one rule);
  `docs/specs/dataflow-engine-spec.md` §2: the index is derived, every client declares its own.
- `src/basic-widgets/Wiring.coffee`: its header and `declareEdges`'s comment are the living statement
  of §3.1; `src/dataflow/DataflowEngine.coffee`, `ensureWireEdges`'s comment, of §3.2.
- `docs/architecture/widget-authoring-guidelines.md`: the wire verbs' table.
- `src/spreadsheet/CLAUDE.md`: a widget in a cell (`CellWdgt.wireValueWidget`).
- `docs/architecture/lint-and-static-checks.md`: every gate of §1.4.
- `Fizzygum-tests/CLAUDE.md`: the runners, the rigs, the axes, the plant rail (`--prelude=`) and the
  instrument rail (`--audit-prelude=`); `Fizzygum-tests/DETERMINISM.md`; `src/macros/CLAUDE.md`: macro
  tests.
- `docs/plans/wire-vocabulary-extensions-plan.md` (owner-gated) and
  `docs/plans/dataflow-engine-implementation-plan.md`: left as written.
- Memory: `copied-circuit-edges-arc.md`; `wires-for-any-value-widget-arc.md`; `gauntlet-cadence.md`;
  `ask-before-commit-push.md`.

---

## Appendix A. What stands beside this plan, how it was proven, the plants

### A.1 What stands beside it

```
PLAN/
  copied-circuit-edges-plan.md     this file
  patches/     u1-fizzygum.patch  u1-tests.patch  u2-fizzygum.patch  u2-tests.patch  u3-fizzygum.patch
               (git diffs between the proving clone's unit branches; no picture is in any)
  messages/    u1-fizzygum.txt  u1-tests.txt  u2-fizzygum.txt  u2-tests.txt  u3-fizzygum.txt
  prototype/
    capture-both.sh  capture-one.sh        step 4: a unit's captures on both pointers
    check-new-references.js                step 5: the captured pictures against results/references.json
    axis-matrix.js                         step 7: each test on each of the thirteen axes
    plant-check.js  plant-table.json  plants/    step 9
    fire-census-observer.js                step 9b of U2: no fire had anything left to derive
    wire-census-observer.js                §5.1: the same question asked of the tree before the plan (not run by the plan)
    probes/
      lib.js                               boots a page of the build beside it (CIRCUIT_BUILD=<dir> names another)
      copied-circuit.js                    the probe as filed (U3, step 5)
      circuits.js                          the nine shapes, copied and loaded (§5.2); CIRCUIT_PATCH=U|UM|J are §10's stand-ins
      converter.js  sheet-cell.js          §5.2
      arrival.js  tell-on-arrival-plant.js  arriving-wire-offers-plant.js    §5.5
      orphan-fire.js  pass-count.js        §5.6
      join-cost.js                         §5.7
    results/
      u1-pictures.txt  u2-pictures.txt     the tests each unit captures
      u1-axis-tests.txt  u2-axis-tests.txt the tests each unit replays on every axis
      audit-tests.txt                      the 23 tests of U3's four audits
      references.json                      every picture a unit adds, by its hash
      *-today.json  *-after-the-plan.json  each probe's output on the base and on U2
      circuits-today-node-derives*.json  arrival-offered-on-arrival.json    §10's stand-ins, §5.5
      seen-failing/                        each new test and the rig, as U2 leaves them, on the build of the base;
                                           the sheet test and the rig on U1's
```

The probes are run from a folder two levels under the tests repository (U3, step 5, copies them to
`Fizzygum-tests/.scratch/circuit-probes/`): Node finds puppeteer and the headless driver from there.

### A.2 How it was proven

1. **Probes with no source change** (2026-12-31): on a page of the day's build, nine circuits, the
   converter and a sheet, each copied and loaded and driven; and three run-time stand-ins for the
   candidate fixes (§10). The owner ruled from their table.
2. **The proving clone**: clones of both repositories at the base commits, under a scratch folder
   shaped like the workspace (the fonts, the vendored canvas and the `node_modules` linked in), with its
   own build output; `fg` run from the clone on its test rails (`FG_TEST_RAILS=1 FG_TMP=<dir>`), which
   keeps its verdicts and logs out of `/tmp`. Each unit was built, its tests seen failing on the build
   before it, captured, looked at, replayed on every axis, planted, and committed on a branch (`u1`,
   `u2`, `u3`); U1 was presuited and played by finger there. The patches are the diffs between those
   branches.
3. **The rehearsal**: fresh clones at the same base commits, this plan's folder placed in the clone,
   then the units executed by this plan's own steps, from the patches as shipped: both presuites, both
   suites by finger, U3's checks and the gauntlet. §7's quoted lines are the rehearsal's (§5.8).

### A.3 The plants

A plant is a few lines of JavaScript that ride a runner's `--prelude=` and remove ONE rule of this plan
from the running page (no build). `plant-check.js` plays, for each row of `plant-table.json`, the
test the row names under the row's plant, and requires the plant's own `PLANT installed:` line, the
test's failure, and a failing line that starts with the recorded words. Where a rule is held by the
graph rig, the checker runs the rig with the plant on its rail and requires exit 1 and a failing line
holding the recorded words. `--unit=u1` plays U1's rows; `--unit=u2` plays all fourteen (U1's rules
must still be held once a fire derives nothing).

| unit | the plant (`prototype/plants/`) | what it removes | seen by | failing by |
|---|---|---|---|---|
| U1 | `u1-a-joining-widget-declares-its-tracking-edges-only.js` | the join declares a tracking wire's opposite edge and no forward edge: the walk as it stood | the copied test | the copy holds sixteen wires of its own |
| U1 | the same | | the loaded test | it holds sixteen wires of its own |
| U1 | `u1-a-joining-widget-declares-no-tracking-edge.js` | the join declares forward edges and no tracking wire's opposite one | `macroDuplicatedViewportScrollbarFollowsContent` | the copy's bar FOLLOWS its content |
| U1 | `u1-a-joining-widget-is-told-its-drivers-value.js` | a widget joining with wires the engine did not know offers its value down them | the copied test | the copy's note says the typed word |
| U1 | the same | | the loaded test | its note says the typed word |
| U1 | `u1-a-joining-widget-prunes-no-dead-wire.js` | the join declares without first dropping a wire onto a destroyed target | the rig | 1. a copy joining after its target died keeps no wire record onto it |
| U1 | `u1-a-loaded-desktops-widgets-declare-no-wire-edge.js` | the widgets of a loaded desktop join declaring tracking edges only (`WorldWdgt._attachSnapshotChildrenNoSettle`) | the loaded test | each holds its sixteen wires |
| U1 | `u1-an-opened-widget-file-declares-no-wire-edge.js` | a widget opened from its file joins declaring tracking edges only (`FileLoading.loadWidgetEnvelope`) | the loaded test | it holds sixteen wires of its own |
| U2 | `u2-a-wire-list-changed-in-a-pass-is-dropped.js` | a wire list asked to be mirrored while a pass walks is dropped, not held: the engine as it stood | the sheet test | the cell wired the slider to itself, and the engine has that wire's edge as the cell stands |
| U2 | the same | | the rig | 1. a wire made while a pass walks has its edge as the drain ends, and its target was told |
| U2 | the same | | the rig | 1. a wire cut while a pass walks leaves no edge |
| U2 | `u2-a-held-wire-list-outlives-its-widget.js` | a widget that dies in a pass keeps the list the engine held for it | the rig | 1. a widget wired while a pass walks and destroyed in it leaves no edge |
| U2 | `u2-held-wire-lists-wait-for-the-drains-end.js` | the held lists are declared when the whole drain ends, not as each walk ends | the rig | 1. a wire made while a pass walks has its edge as the drain ends, and its target was told |
| U2 | `u1-a-joining-widget-prunes-no-dead-wire.js` | (the prune of `declareEdges`, asked this time by the engine as a walk ends) | the rig | 1. a wire whose target is destroyed in the pass that made it leaves no record and no edge |

"The copied test", "the loaded test" and "the sheet test" are Appendix C's three; "the rig" is
`scripts/graph-liveness-headless.js`. The two plants that stand for the base (`…-tracking-edges-only`,
`…-is-dropped`) are the planted fault of each new test: with one in place the test fails as it fails on
the build of the base.

---

## Appendix B. What each patch changes, file by file

A patch is the authority for its text. This says what each hunk is for, so that a hunk whose context
moved can be made by hand, and so that a diff can be read against it.

### B.1 `u1-fizzygum.patch` (7 files) and `u1-tests.patch` (5 files)

| file | what changes |
|---|---|
| `src/basic-widgets/Wiring.coffee` | NEW public method `declareEdges` (prune wires onto destroyed targets; `world.dataflow.ensureWireEdges @widget, @widget.wires`; `@_ensureTrackingEdges()`; `return`), with its comment, placed after `fire` and before the tracking section. `ensureTrackingEdges` renamed `_ensureTrackingEdges` at its definition and its callers (`trackTarget`, `fire`), and its comment no longer says "Public". The header and the comments of `_addWire`, `_pruneWiresOntoDestroyedTargets` and `fire` say where a list is declared; `fire`'s code changes by that rename only. |
| `src/basic-widgets/Widget.coffee` | in `_addNoSettle`, the walk after `aWdgt._reactToBeingAdded` says `each.wiring().declareEdges() if each.wires?` (it said `ensureTrackingEdges()`), and its comment says what a joining subtree brings and what the walk declares. |
| `src/basic-widgets/WireSpec.coffee` | one comment names `Wiring.trackTarget` where it named `ensureTrackingEdges`. |
| `src/dataflow/DataflowEngine.coffee` | comments only: `ensureWireEdges`'s names its callers as they now are (the verbs, the join, the fire for a wire made inside a drain); `severWiresIntoDyingNode`'s and `hasEdge`'s name `Wiring.declareEdges` where they named `ensureTrackingEdges`, and say when the reverse index knows a wire. |
| `src/dataflow/CLAUDE.md` | five places: "Edges derive from the wire list" (the verbs and a joining widget declare; the fire still derives lazily); "A wire carries no value"; the patch-node paragraph (the sentence that filed the dead copied circuit is replaced: a node derives no edge and needs none); the paragraph on a copied or restored subtree; node death. |
| `docs/specs/dataflow-engine-spec.md` | §2's bullet on the derived index: a joining subtree's widgets declare their wires (`Wiring.declareEdges`), forward edges and a tracking control's reverse one. |
| `docs/architecture/widget-authoring-guidelines.md` | one line: "the self-heal where a wire list is declared" where it said "the fire-time self-heal". |
| `scripts/graph-liveness-headless.js` (tests) | its header's point 1 and section 1: a copy of a wired slider and a copy of a tracking one, made and not yet added, their targets destroyed, the copies then added; five checks (two fixture checks, "a copy joining after its target died keeps no wire record onto it", "and declares no edge onto the destroyed target as it joins", "nor a tracking subscription FROM it"). |
| `tests/SystemTest_macroACopiedCircuitWorksPastItsFirstWidget/` (tests) | NEW, its two files (Appendix C.1). |
| `tests/SystemTest_macroALoadedCircuitWorksPastItsFirstWidget/` (tests) | NEW, its two files (Appendix C.2). |

### B.2 `u2-fizzygum.patch` (6 files) and `u2-tests.patch` (5 files)

| file | what changes |
|---|---|
| `src/dataflow/DataflowEngine.coffee` | constructor: two fields, `@_walkingAPass = false` and `@_producersWithAHeldWireList = new Set`, with their comment. `ensureWireEdges`: its first line `return if @_recalculatingDataflow` is replaced by `if @_walkingAPass` / add the producer to the Set / `return`; its comment is rewritten (the hold). NEW private `_declareHeldWireLists` after it. `removeAllEdgesOf`: `@_producersWithAHeldWireList.delete node`. `_drainOnePass`: the walk it already makes is wrapped (`@_walkingAPass = true`, `try`, `finally` lowering the flag and calling `@_declareHeldWireLists()`). The comments of `removeAllEdgesOf` and `severWiresIntoDyingNode`. |
| `src/basic-widgets/Wiring.coffee` | `fire` loses its first line (the prune) and its two derivations (`ensureWireEdges`, `_ensureTrackingEdges`): the no-wires branch, then `markStale`, then `return`. Its comment, `declareEdges`'s, `_pruneWiresOntoDestroyedTargets`'s and the header say the one rule. |
| `src/basic-widgets/Widget.coffee` | comments only: the join walk's ("no fire derives an edge") and `_destroyNoSettle`'s (a record left in place would be re-declared at "the next declaration of the producer's list", where it said "the producer's next fire"). |
| `src/WorldWdgt.coffee` | one comment, over `anyReferenceOrWireIntoWdgt`: the index mirrors a list only once its widget has joined the world (it said "derived lazily"). |
| `src/dataflow/CLAUDE.md` | four places: "Edges derive from the wire list" states the hold (the index stands still while a pass walks it); "A wire carries no value" (`fire` is a mark; it derives no edge); the paragraph on a copied or restored subtree; node death (the held lists are forgotten too). |
| `docs/specs/dataflow-engine-spec.md` | §2, the same bullet: no fire derives an edge; a list that changes while a pass walks is held and mirrored as that walk ends. |
| `scripts/graph-liveness-headless.js` (tests) | two labels reworded ("no edge stands onto the destroyed target once the producer fires", "no tracking subscription stands FROM the destroyed target"); a new stage in section 1: a sink whose setter, called inside a walk, makes a wire, wires and destroys a widget, makes a wire and destroys its target, and cuts a wire; five checks (Appendix A.3 names four; the fifth is the fixture's). |
| `tests/SystemTest_macroASliderInACellFollowsAWireFromOutside/` (tests) | NEW, its two files (Appendix C.3). |
| `tests/SystemTest_macroASwitchDrivesWhatItIsWiredTo/` (tests) | the comment over its Duplicate step and one clause of its metadata's `intent` say the copy's wire is declared to the engine as the copy joins (`Wiring.declareEdges`), where they said the fire derives the edge. No claim and no picture changes. |

### B.3 `u3-fizzygum.patch` (1 file)

| file | what changes |
|---|---|
| `docs/BACKLOG.md` | the open line "A copied or loaded circuit is dead past its calculating node" leaves the section `archive/wires-for-any-value-widget/…` (its heading and its two other items stay). |

---

## Appendix C. The tests

Each is a macro test in the house style (`Fizzygum/src/macros/CLAUDE.md`): its files come whole in the
unit's tests patch; its pictures are captured by the executing session (step 4 of the loop) and must
carry the hashes below. A macro source is a JavaScript template literal holding CoffeeScript: no
backtick stands inside it, comments included.

### C.1 `SystemTest_macroACopiedCircuitWorksPastItsFirstWidget` (U1; 17 claims, 2 pictures)

**The fixture.** `(new DegreesConverterApp).buildWindow()`, moved to 60, 80: the Examples folder's
converter, a ring of six wires (°C slider > °C text > formula > °F text > °F slider > formula > °C
slider) and ten tracking wires of scroll bars. Its four wired widgets are read as
`C slider | C text | F text | F slider`; its wires as `how many | tracking | onto a widget of the same
window | with an engine edge`.

**What it does and claims.**

1. The first converter holds `16|10|16|16`. Its °C slider dragged to two places says
   `26 | 26 | 79 | 79` (warm) and `8 | 8 | 46 | 46` (cool).
2. **Duplicate**, by the window's own menu (`clickMenuItemOfWindow_InputEvents_Macro first,
   "Duplicate"`). One copy, a window; moved to 760, 80 by call.
3. **The copy holds `16|10|16|16` as it stands, before anything in it moved.** (Today: `16|10|16|0`.)
4. The copy says what the first says (`8 | 8 | 46 | 46`): it was told nothing.
5. **The copy's °C slider dragged warm: the copy says `26 | 26 | 79 | 79`** (today:
   `26 | 26 | 46 | 46`), and the first still says cool. `image_1`.
6. **50 typed into the copy's °F text** (`world.edit`, select all, real keys) **goes round:**
   `10 | 10 | 50 | 50` (today: `26 | 26 | 50 | 50`); the first unchanged.
7. **Told nothing.** A board (a `PanelWdgt`) holding a dial (a slider) wired by the pin's label to a
   note (an editable text): the wire just made tells the note `50`. The note is typed over with
   `mine`. The board is duplicated from its own menu; the copy's dial holds a wire of its own onto the
   copy's note, with its edge (`true|true`; today `true|false`); **the copy's note says `mine`**; the
   copy's dial dragged makes its note say `84`; the first note still says `mine`. `image_2`.
8. Everything the test made is destroyed.

**Seen failing on the build of the base** (MEASURED, `prototype/results/seen-failing/`): claims 3, 5 and 6
and the edge half of 7 fail (`16|10|16|0`; `26 | 26 | 46 | 46`; `26 | 26 | 50 | 50`; `true|false`), with
both pictures: four `FAIL (assertion)` lines. Its planted fault is
`u1-a-joining-widget-declares-its-tracking-edges-only.js` (the walk as it stood): under it the test
fails by claim 3 (Appendix A.3).

**Pictures** (dpr 1 / dpr 2; the mouse's and the finger's are the same pixels):
`image_1` `29f0dd2e…05e6d` / `2e4e5a18…024ae`; `image_2` `bc3d4163…5b21` / `e461fccd…9276`.

### C.2 `SystemTest_macroALoadedCircuitWorksPastItsFirstWidget` (U1; 18 claims, 2 pictures)

**The fixture** is C.1's. The world as the test finds it is kept as a file
(`world.serializeWorldSnapshot()`) and loaded last, so the test leaves the world as it found it.

**What it does and claims.**

1. **A widget file.** `world.loadWidget first.serialize(), at: new Point 760, 80` (the step the file
   gesture makes: `FileLoading.loadWidgetEnvelope` adds the widget to the world). The opened converter
   is a second window; **it holds `16|10|16|16` as it stands**; it says what the saved one said; **its
   °C slider dragged warm, it says `26 | 26 | 79 | 79`**, the first stays cool. `image_1` (the same
   pixels as C.1's `image_1`).
2. The board of C.1 is built and its note typed over (`mine | 50`).
3. **A whole desktop.** `world.serializeWorldSnapshot()`, then `world.loadWorld` of it
   (`WorldWdgt._attachSnapshotChildrenNoSettle` adds each saved child). Two converters, both new
   windows, the test's own destroyed; **each holds `16|10|16|16`**; each says what it said when saved;
   **the left one dragged warm goes round while the right stays; the right one dragged cool goes round
   while the left stays.**
4. The loaded desktop holds one board, a new one; its dial's wire has its edge; **its note says
   `mine`**; its dial dragged makes the note say `84`. `image_2`.
5. The bare world's file is loaded; no window and no board stand.

**Seen failing on the build of the base** (MEASURED): the edge counts read
`16|10|16|0` (the opened converter's, and each of the loaded desktop's), every "dragged" claim reads
`… | 46 | 46`, the loaded desktop's right converter says `26 | 26 | 46 | 46` where it should say what it
was saved with, the loaded board's edge reads `true|false`: seven `FAIL (assertion)` lines, with both
pictures. Its planted faults are one for each way in: `u1-an-opened-widget-file-declares-no-wire-edge.js`
(fails by step 1's edge count) and `u1-a-loaded-desktops-widgets-declare-no-wire-edge.js` (fails by
step 3's), beside the walk as it stood (Appendix A.3).

**Pictures:** `image_1` `29f0dd2e…05e6d` / `2e4e5a18…024ae`; `image_2` `2b349fe1…da3c` / `b6a1fa9d…bdb1`.

### C.3 `SystemTest_macroASliderInACellFollowsAWireFromOutside` (U2; 11 claims, 1 picture)

**The fixture.** `(new SpreadsheetApp).launch()`: the sheet's window. `A1` is typed as
`new SliderWdgt 0, 100, 30, 10` and `B1` as `A1 * 2`, by real keys (the way
`SystemTest_macroSpreadsheetSliderCell` types a cell).

**What it does and claims.**

1. `A1` hosts a slider. **It holds one wire, onto its cell, and the engine has that wire's edge as the
   cell stands** (`1|true|true`; on the base `1|true|false`). It says 30 and `B1` 60.
2. A slider is built on the desktop to the right of the sheet (at 1300, 200; 24 by 220) and wired by
   call to the cell's slider by its pin's label (`outside.wiring().wirePinTo inCell, "value"`). **The
   wire just made tells the cell's slider 50 and `B1` reads 100** (`50 | 100`; on the base `50 | 60`).
3. **The outside slider dragged up: the cell's slider says what it says and `B1` twice that**
   (`18 | 36`; on the base `18 | 60`); the cell still holds the same slider. `image_1`.
4. **Dragged down: `84 | 168`** (on the base `84 | 60`).
5. The cell's own slider dragged: it moves off where the outside one left it (a claim of its own, so
   that the next cannot pass by a drag that missed), `B1` reads twice its number (42), and the outside
   slider stays at 84.
6. Everything the test made is destroyed (`fullDestroy`).

**Seen failing on the build of the base, and on U1 alone** (MEASURED,
`seen-failing/…-on-the-base.log`, `…-on-unit-1.log`): claims 1 to 4 fail, with the picture; four
`FAIL (assertion)` lines each. Its planted fault is `u2-a-wire-list-changed-in-a-pass-is-dropped.js`
(the engine as it stood): under it the test fails by claim 1, and `B1` stays at 60 even after the
cell's own slider is dragged, since no fire derives the edge any more.

**Picture** (dpr 1 / dpr 2): `image_1` `9d53e151…b076d` / `e102efa1…0edee`.

The full hashes of every picture are in `prototype/results/references.json`, which step 5 reads.

---

## Appendix D. Start prompt for the executing session

Paste this as the first message of a fresh session (Opus) whose working directory is
`/Users/davidedellacasa/code/Fizzygum-all`.

```
Execute, cold, the plan at
Fizzygum/docs/plans/copied-circuit-edges/copied-circuit-edges-plan.md
("A wire has its edge from the moment its list changes"). Use the
execute-plan-tier skill.

Every decision in it I ruled before it was written (its §6.1), and I accept
what its author settled inside those rulings (its §6.3). Nothing is left to
ask me before you start.

Read first, in this order: the workspace CLAUDE.md, Fizzygum/CLAUDE.md,
Fizzygum-tests/CLAUDE.md, then the plan from its head to the end of its §9.
Read an appendix when a step names it. Then run
/Users/davidedellacasa/code/Fizzygum-all/fg status and check it against the
plan's §0.5 step 2: Fizzygum at 2e996acf, Fizzygum-tests at a885dc9486, both
level with origin and clean but for the plan's own folder
(Fizzygum/docs/plans/copied-circuit-edges/, untracked). If either repository
has moved, or anything else is uncommitted, stop and tell me.

What the plan is: a copied or loaded circuit was dead past its first driven
widget, because the engine's edges were derived by a fire, and a widget driven
by a wire fires inside a drain, where nothing is derived. A wire list is now
declared as its widget joins the world (U1); a list that changes while the
engine walks a pass is held by the engine and declared as that walk ends, and
a fire only marks (U2); the backlog line, the closing checks and the archive
(U3). Every edit is a patch in the plan's folder, proven on a scratch copy and
rehearsed from the patches on a second one; each unit captures its own new
pictures and checks them hash by hash against the plan's list. No picture of
the existing suite moves.

Grants for this run:
- Commit the plan's own folder first (docs only), as one commit of Fizzygum.
- Commit each unit, one commit per repository, the tests repository first,
  when its gate is green: U1 and U2 on fg presuite and the suite by finger,
  U3 on fg gauntlet and fg doc-narration. Use the plan's message files
  (git commit -F <file>, never a message with backticks on the command
  line), each ending with your attribution lines.
- Capture the reference pictures the plan lists for a unit, and no other.
- Archive the plan and update the notes as U3 says, and update the memory
  note.
- NEVER push. NEVER raise a ceiling, edit a baseline or a gate, or capture a
  picture the plan does not list: each of those is a finding. Stop and tell
  me.

How to work: run straight through the three units without asking. Tell me the
expected time at the start (the plan's §0.5 has it). Every long operation
goes in the background with its output in a log; wait for its completion
notice; tell me in a line every five minutes or so where you are. Invoke fg
by its absolute path, never piped. Before each long run, kill the legacy
screensaver if it runs. Run nothing beside the presuite or the gauntlet.

Stop and report, without working around it, if: a patch does not apply and
Appendix B does not settle it; a picture of the existing suite moves, or a new
picture's hash differs from the plan's; a plant leaves its test passing; the
fire observer of U2 prints a line the plan does not state; a gate prints a
number the plan does not state; the gauntlet is not green (name the leg and
its kept log; do not run it again in the hope that it passes).

When done: the commits of both repositories, the gauntlet's verdict line,
everything that differed from the plan, and what the plan files for later.
Do not push.
```
