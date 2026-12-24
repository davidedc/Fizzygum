# Undo takes back a widget newly made on a surface

> **ARCHIVED 2026-12-24 — COMPLETE, final gauntlet 34/34 (54 min).** U0 to U6 in one `/loop` on Opus, 2026-12-24:
> U1 (Fizzygum `5e3b0d65`, tests `43aa4deb63`), U2 (`265eac65`, `c86fa51171`), U3 (`3caa6769`, `9427d0cf18`), U4
> (`b73936a3`, `d06f614123`), U5 (`0991e7a9`, `cea865432e`), then this close. D1 to D7 as recommended. The living
> rules are `docs/architecture/paint.md` §3, `toolbars.md` §5.4 and `input-and-gestures.md`; the open items are
> BACKLOG lines under this plan. What the plan did not foresee is under "As built", after §12.

> **PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
> Authored 2026-12-22. It takes up STEP 1 of §1 of the unification survey
> (`docs/plans/unification-survey-plan.md`, "Undo takes back any widget that arrives on a
> surface"). Steps 2 and 3 of that item (a move, a resize and a delete as steps; one history
> class behind the three stores) stay in the survey and are NOT in this plan.
>
> **STATUS (2026-12-22).** Authored and prototyped with no source change; not started. The
> decisions D1 to D7 (§5) each carry a recommendation, and the plan is written on the
> recommendations. They are the owner's: a start prompt that carries a different ruling wins,
> and §5 says what each one changes.
>
> **Mandate.** Complete transformation of the mark-only meaning of a surface's history: after
> this plan a surface's history is of EVERYTHING a person newly makes on it (a paint mark, a
> widget out of a tool cell, a creator's product, the text tool's note), and the undo keys and
> cells reach that history from wherever the person's selection stands on that surface. No
> second store is added and none is left with the old meaning. What the plan stops short of
> (§11) it says, with the reason.
>
> **Baseline.** Fizzygum `3ddefa81`, Fizzygum-tests `91ea8bdd26`, both clean; 660 SystemTests;
> the last gauntlet green at 34 of 34 legs on 2026-12-22 (on the parent of `3ddefa81`, which
> adds documents only). Line numbers drift: the METHOD NAME or the QUOTED CODE is the
> authority; grep it fresh before trusting a number. Statements are labelled **MEASURED** (the
> authoring session ran it on that tree), **READ** (it read the code or the document) or
> **UNVERIFIED** (a hypothesis a unit must test).

---

## 0. Orientation

### 0.1 The project, in ten lines

Fizzygum is a CoffeeScript "web operating system" (windows, a desktop, drag and drop, tools to
edit the system from inside) drawn on one HTML canvas. Three sibling git repositories under
one folder, `Fizzygum-all/`: `Fizzygum/` (the source, the only place behaviour is edited),
`Fizzygum-tests/` (660 SystemTests: each drives the running world from a macro and compares
screenshots byte for byte) and `Fizzygum-builds/` (generated; never edited). One class per
file, the file named as the class; every class a global; no imports. Read
`Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` before anything
else: they hold the commands and the rules this plan relies on. Build and test only through
the wrapper `/Users/davidedellacasa/code/Fizzygum-all/fg`, by that absolute path.

### 0.2 The arc this follows

"Marks as widgets" (closed 2026-12-22, `docs/archive/marks-as-widgets/marks-as-widgets-plan.md`)
made a paint tool a widget class: a stroke off a drawing leaves a MARK, a widget standing on
the surface it was drawn on (a slide's page, a plain panel, the desktop). Its unit P11 gave
each such surface a small history of the marks made on it, `MarkHistory`, so that Undo takes
back the last mark and Redo puts it back. That history holds the mark widgets themselves and
asks nothing of them that any widget does not answer.

### 0.3 What a person sees

| | Today (MEASURED, Appendix A) | After this plan |
|---|---|---|
| Drag a rectangle out of the Slides toolbar onto the slide, press Cmd+Z | nothing happens | the rectangle goes to the bin; Shift+Cmd+Z puts it back where it stood |
| Draw a mark, then click any widget on the slide, press Cmd+Z | nothing happens (the mark can no longer be taken back by key) | the mark goes |
| Click a tool cell so its widget is placed on the slide, press Cmd+Z | nothing happens | the widget goes |
| Type a note with the text tool on a slide, end the edit, press Cmd+Z | nothing happens | the note goes |
| Marks and added widgets mixed | only marks are taken back | they are taken back in the order they were made |
| The same on the desktop, a dashboard, a plain panel | as above | as above |
| Typing in a text; a drawing's paint steps | undo as they do | unchanged |
| A move, a resize, a recolour, a delete | do not undo | still do not (the survey's step 2) |

### 0.4 Three reframes

1. **There is no new store.** `MarkHistory` (103 lines) names no mark class and makes no
   `instanceof` test: of what it keeps it reads only `destroyed`, `_parentThroughIslands()`,
   the bin's and the shelf's `holds`, and a position (MEASURED: §1.1). The work is a rename
   that tells the truth, three more TELLERS of the one notification, and nothing in the class.
2. **The feature is not felt without three small rules about the editor focus, and the
   prototype measured each one.** (a) A drop makes the DROPPED WIDGET the focus, and an undo
   acts on the focus only where it answers the protocol itself: so after a drop the keys are
   dead, and today that already kills the keys for a MARK once any widget is clicked. (b) An
   undo that sends the focused widget to the bin leaves the focus resting in the bin, so Redo
   and a second Undo are dead. (c) A creator's click placement leaves the focus wherever it
   was. The plan's three focus rules (§4.3, §4.4) are part of the feature, not extras.
3. **"The surface a widget stands on" already has one definition.** The hand's climb for a
   stroke (`ActivePointerWdgt.strokeHostOf`) finds the first holder that `takesMarks`, and a
   window's edge ends it. A surface that keeps this history is exactly a surface that takes
   marks and keeps them as widgets. So the undo's climb IS the stroke's climb, made one
   method, and no second rule for "which surface" is written.

### 0.5 What was measured before this plan was written

A prototype that changes no source patches the running page of the built tree and plays the
gestures with a real pointer (`prototype/` beside this file; how to run it: Appendix A).
- The scenarios of Appendix A on today's product and on the prototype: every row of §0.3.
- A turned Slides window: a new rectangle dropped on its page is wrapped in an island so that
  it shows upright; taken back and put back it stands in the same island at the same box.
- A redone widget still follows its page: after a redo the window was resized and resized
  back, and the redone rectangle kept its fractions of the page exactly as its neighbour did.
- **A trap found by reading and then measured:** a widget that already stands on a turned
  window's page, when dragged, reaches the hand inside a FRESH island that itself stands
  nowhere. "New" read off the lifted figure's own parent takes that move for a new widget and
  records it; read off the widget seen through the island, it does not (§4.2, T2).
- **The whole suite played on the prototype** (660 tests, dpr 1, the mouse, events, the real
  clock; the plant proven live in all 8 shards by its own line): **one test noticed**,
  `SystemTest_macroUndoKeysActOnTheFocusedDrawing`, by one assertion that states today's rule
  ("with the focus on a widget that answers no undo, Cmd+Z is left to the browser": found
  kept off the browser). **No picture moved.** That is a prediction for the units below, not a
  verdict: the census did not play a finger, a script drive or dpr 2, and it cannot rename a
  class or add a member (§9, T6).

---

## 0.5 Cold-execution protocol

1. Read the three `CLAUDE.md` files, then this file whole, then §1's code in the tree (each
   method named there, fresh).
2. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repositories clean, the
   build FRESH or rebuilt by the first gate, no RUNNING verdict. If the baseline revisions
   differ from the header's, re-read §1 against the tree before trusting any sketch.
3. Do the units of §6 in order, U0 to U6. Each unit is ONE commit per repository (Fizzygum
   first, then Fizzygum-tests), and closes on `fg presuite`. The arc closes on `fg gauntlet`.
4. **Never commit or push unless the start prompt grants it.** Without the grant, stop at each
   unit with a summary and the proposed commit message, and wait.
5. A gate finding is answered by its class (`docs/architecture/lint-and-static-checks.md`
   §3b): an invariant is fixed at its cause or the unit stops and reports; a convention is
   met; a budget may be raised in the same change with a dated reason. Never bend a shape to
   fit a count, and never recapture a picture you have not looked at.
6. **Stop and report, do not improvise,** when: a sketch here does not fit the code as it
   stands; a test other than those §6 predicts changes; a decision of §5 turns out not to fit;
   two attempts at one fix have failed (the model is wrong: re-read, do not try a third shape).
7. `fg` runs one long operation at a time. Launch a long one once, in the background, with a
   log; while it runs, sources and tests are read-only.
8. Every new SystemTest is written with the `author-macro-test` skill of `Fizzygum-tests`, is
   run on both pointers and by script, and is proven with a follower (§8).

---

## 1. The mechanism today (exact state)

### 1.1 The surface's history: `src/MarkHistory.coffee` (core, 103 lines)

READ, whole. Two lists: `undoMarks` (the marks made on the surface, oldest first) and
`redoMarks` (records `{mark, offset}` of marks taken back). `@MAXIMUM_MARKS: 100` caps the
undo list. Its members:

| Member | What it does |
|---|---|
| `record(mark)` | drops destroyed entries, EMPTIES the redo list, pushes, drops the oldest past the cap |
| `canUndo(surface)` | some entry of the undo list `_stands` on the surface |
| `canRedo()` | some entry of the redo list `_rests` (in the bin or on the shelf) |
| `takeForUndo(surface)` | the NEWEST entry that stands; moved to the redo list with its offset from the surface's top left |
| `takeForRedo()` | the newest redo entry that rests; moved back to the undo list |
| `remembers(mark)`, `forget(mark)` | membership; removal from both lists |
| `_stands(mark, surface)` | `not mark.destroyed and mark._parentThroughIslands() is surface` |
| `_rests(mark)` | the bin or the shelf `holds` it |

So it is NOT linear: an entry moved off the surface is passed over and counts again once
back; a destroyed one is dropped. It is in memory only (a transient of saves and copies).

MEASURED: `grep -n 'MarkWdgt\|instanceof' src/MarkHistory.coffee | grep -v ':\s*#'` prints
nothing.

### 1.2 The surface answers the protocol: `src/basic-widgets/PanelWdgt.coffee`

READ. The field `_markHistory: undefined` (≈:24), named in both `@serializationTransients`
and `@copyTransients`. Under `#: undo` (≈:241–298): `canUndo`, `canRedo`, `undo`, `redo` (all
four marked `# scripting API`), and the two cores:

```coffee
  _undoNoSettle: ->
    throw new Refusal "Nothing\nto undo"  unless @canUndo()
    throw new Refusal "A stroke is\nunder way"  if @aStrokeIsOpenOnMe()
    @_markHistory.takeForUndo(@)._closeNoSettle()
    return

  _redoNoSettle: ->
    throw new Refusal "Nothing\nto redo"  unless @canRedo()
    throw new Refusal "A stroke is\nunder way"  if @aStrokeIsOpenOnMe()
    taken = @_markHistory.takeForRedo()
    figure = taken.mark._enclosingIslandFigure()
    topLeft = @position().add taken.offset
    figure._applyMoveTo topLeft
    @_addNoSettle figure
    figure._moveToNoSettle topLeft
    return
```

`_closeNoSettle` (`Widget`, ≈:709) sends the widget's whole figure to the bin, as a close
does. EVERY `PanelWdgt` answers the four messages (one with no history answers "nothing to
undo"); a drawing (`StretchableCanvasWdgt`) overrides `canUndo`, `canRedo` and the two cores
for its own history of paint steps, and is not touched by this plan.

The notification (≈:353) and the forget (≈:373):

```coffee
  noteMarkKept: (mark) ->
    (@_markHistory ?= new MarkHistory).record mark
    return

  _reactToChildRemoved: (child) ->
    @_markHistory.forget child  if child.destroyed and @_markHistory?.remembers child
    ...
```

`WorldWdgt._teardownWorldStructureNoSettle` clears the desktop's (`@_markHistory = undefined`,
≈:3742, with its reason in the comment above it).

### 1.3 The one teller: `MarkWdgt.finishAt` (`src/authoring/MarkWdgt.coffee`, ≈:410)

READ. At a stroke's release, in its `finally`: a mark that laid nothing is destroyed; on a
drawing it is taken into the paint (`surface.takeAsPaint @`) and destroyed; elsewhere it is cut
to what it laid, and then `surface.add @` and `surface.noteMarkKept @`. MEASURED: that is the
only call of `noteMarkKept` in `src`.

### 1.4 What an undo acts on: `WorldWdgt.undoSubject` (≈:4157)

```coffee
  undoSubject: (hostWindow) ->
    return @caret if @caret? and (!hostWindow? or hostWindow.contents?.isAncestorOf @caret.target)
    focus = @editableEditorFocus hostWindow
    focus if focus?.undo?
```

READ. Its readers, all four:
- **The keys**: `focusVerbForKey` (≈:4169) answers a verb only while no caret is live and
  `@undoSubject()?[verb]?`; `processKeyDownAsFocusVerb` (≈:4202) then asks the subject
  `canUndo`/`canRedo` and calls the verb under `Refusal.saidBy`. A chord with a subject is
  kept off the browser; one with none is left to it.
- **The cells**: `UndoButtonWdgt._subjectOfferingMyVerb` (`src/authoring/UndoButtonWdgt.coffee`)
  asks `world.undoSubject ToolbarWdgt.hostWindowOf @` and hands it over only while its
  can-reader answers true; `RedoButtonWdgt` is the same with the other verb. Only
  `PaintToolbarWdgt` holds the two cells.
- **The world's look, once a cycle**: `_keepEditingOnScreenNoSettle` (≈:2244) reads
  `@undoSubject()` and its two answers every cycle and announces a flip
  (`@dataflow?.markNonValueChange @`), because a surface tells no one when its answers change
  (`noteUndoAnswersChanged`'s comment, ≈:2144, says why).

`editableEditorFocus(hostWindow)` (≈:2187) is the editor focus the tools may act on: within
the window a docked tool works for, else that window's own subject; never content in view
mode; never a focus on no screen. Its comment states a design this plan respects: *"a
paragraph filed to the bin … keeps the focus … once it shows again, the tools act on it
again"*.

### 1.5 The editor focus: who writes it

READ. One write, `WorldWdgt._setEditorFocusNoSettle` (≈:2087): a write naming a top-level
window changes nothing; a write naming any part of a widget focused as a whole (a sheet, a
drawing) names the whole. Its callers:
- the hand, through `ActivePointerWdgt._focusAsAClickOnNoSettle aWdgt` (≈:2358): a click, a
  hold, a selecting stroke, **a drop** (`drop`, `@_focusAsAClickOnNoSettle wdgtToDrop`), and
  **a stroke's release, which names the SURFACE** (`_finishHostedStroke`, ≈:1578). Its public,
  self-settling twin is `focusAsAClickOn aWdgt` (≈:2355), "for a script doing what a click
  does": the macro toolkit's script mode is its only caller today;
- a dying widget (`Widget._destroyNoSettle`, ≈:987: `world._setEditorFocusNoSettle undefined`
  when the focus is it or inside it);
- the world itself (`openFrameWith`, the error-recovery reset).

The selected widget wears a ring (`_updateEditorSelectionOverlay`); a widget focused as a
whole wears none.

### 1.6 How a person makes a widget

READ, with MEASURED results in Appendix A.
- **A drag out of a tool cell.** A toolbar's cell (`GlassBoxBottomWdgt`) holds a tool and, over
  a widget meant to be dragged out, a lid (`GlassBoxTopWdgt`, a `CreatorWdgt`). The hand's
  `liftAsADragLifts` (≈:2188) asks the pressed root's `grabbedWidgetSwitcheroo()`; a creator
  answers its product (`CreatorWdgt._createWidgetToBeHandled`; the lid's is
  `@parent?.copyOfToolToHandOut?()`, a `fullCopy` of the tool), and the hand grabs it:
  `@grab figure, displacement, (switched isnt aWdgt)`.
- **A drag of a template.** A widget with `isTemplate` lifts a copy of itself:
  `@grab copy, displacement, false, aWdgt.situation()`.
- **A click on a creator** (`CreatorWdgt.activated`, `src/app-kit/CreatorWdgt.coffee`):
  `_placeIntoMyHost host` when the creator stands in a toolbar docked on a window whose
  content `acceptsSmartPlacedWidgets` (`host.contents.smartPlace widgetToBePlaced, @`), else
  `_placeForThePerson` (the topmost window whose content accepts one, else `world.add` beside
  the creator). Two contents implement `smartPlace`: `StretchableWidgetContainerWdgt` (a
  slide: centred, added to the page) and `DocumentViewportWdgt` (a document: appended to its
  flow). A drawing takes no click-placed widget.
- **A tap with the text tool off a drawing.** `PanelWdgt.openPendingText` (≈:193) makes a text
  box (`goesWhenLeftEmpty`), adds it and opens an edit in it.
- By program or menu: `world.create aWdgt` (the developer and demo menus: `aWdgt.pickUp()`, so
  the widget comes onto the hand from nowhere), `Widget.embed`, `add`, the menu's Duplicate
  (`duplicateMenuAction`: the copy stands beside the original, with no hand), and
  `duplicateAndPickItUp` (no menu row: a copy of the whole FIGURE onto the hand).

### 1.7 The hand's grab and drop (`src/ActivePointerWdgt.coffee`)

READ. `grab: (aWdgt, displacementDueToGrabDragThreshold, switcherooHappened, origin)`
(≈:769) reads `oldParent = aWdgt.parent` first; when the hand carries nothing yet it sets
`@grabOrigin = origin ? aWdgt.situation()`. Every widget that comes onto the hand comes
through `grab` (four call sites: the two of `liftAsADragLifts`, a re-grab in `determineGrabs`,
`Widget.pickUp`).

**What `grab` is handed is a FIGURE, and a figure with no parent is not always new.** Both the
drag (`liftAsADragLifts`) and the menu's "Pick up" (`pickUpMenuAction`) first ask
`_resolvePickUpFigure` (`Widget`): off any island it answers the widget itself; for the sole
content of an island, that island; and for a widget standing as a PART of a turned or scaled
holder (a rectangle on the page of a turned Slides window), `_pickOutRotatedFigureNoSettle`
makes `new TrackingTransformFrameWdgt()`, marks it `_materializedBySugar`, adds the widget to
it and answers the island, which has NO parent. So at the grab:

| What is lifted | `aWdgt.parent` | `aWdgt._dropPolicyProxy().parent` |
|---|---|---|
| a tool cell's copy, a template's copy, a creator's product, `world.create`'s widget | none | none |
| a widget standing anywhere, lifted bare | its holder | its holder |
| a figure standing anywhere (an island and its sole content) | its holder | the island |
| a part picked out of a turned holder | **none** | the fresh island |

`_dropPolicyProxy` (`Widget`) is the drop's existing look through an island a figure rides:
the sole content of a `_materializedBySugar` island, else the widget itself.

`drop: (forcedTarget)` (≈:899): `wdgtToDrop = @children[0]`; resolves the target; clears
`@grabOrigin`; re-expresses the figure for the target's plane (a bare widget dropped into a
turned plane is WRAPPED in an island so it keeps its upright look);
`wdgtToDrop = target._takeInAsDropped wdgtToDrop, …`; `@_focusAsAClickOnNoSettle wdgtToDrop`;
then, in one settle, the two reactions:

```coffee
      @_settleLayoutsAfter =>
        target._reactToChildDropped? wdgtToDrop
        wdgtToDrop._reactToBeingDropped? target
```

A drawing's reaction (`StretchableCanvasWdgt._reactToChildDropped`, ≈:449) STAMPS the widget's
picture into the paint and hands the widget on to the desktop
(`world._addNoSettle droppedWidget, beingDropped: true`). So where a dropped widget stands is
known only AFTER the reactions.

`_forgetGestureBookkeepingNoSettle` (≈:158) clears the hand's widget-naming fields at a world
teardown; `grabOrigin` is among them.

### 1.8 The stroke's climb: `ActivePointerWdgt.strokeHostOf` (≈:1529)

```coffee
  strokeHostOf: (pressed) ->
    each = pressed
    while each?
      return undefined  if each.excludedFromEditorFocusTracking?()
      return undefined  if each.isStillBeingMadeByATool?()
      break  if each.takesMarks()
      return undefined  if each.isFrame?()
      each = each.parent
    return undefined  unless each?
    toolClass = User.toolClassHeldFor each
    return undefined  unless toolClass?
    return undefined  if toolClass.prototype.leavesThePressTo? pressed
    {surface: each, toolClass}
```

`takesMarks` (READ): `Widget` false; `PanelWdgt` (≈:127)
`@constructor is PanelWdgt and not @sitsInViewModeContent()`; `StretchablePanelWdgt` (a
Maker's page, ≈:167) `@isInEditMode() and not @sitsInViewModeContent()`; `WorldWdgt` true;
`StretchableCanvasWdgt` its own (a drawing, which also answers `keepsMarksAsPaint` true). A
panel that ARRANGES what it holds (a tool panel, a folder's icon grid) is a `PanelWdgt`
subclass and answers false; a document's flow (`VerticalStackPanelWdgt`) is no `PanelWdgt`.

### 1.9 Who names these things outside `src` (MEASURED)

`grep -rln 'MarkHistory\|_markHistory\|noteMarkKept\|undoMarks\|redoMarks\|MAXIMUM_MARKS'`
over both repositories and the docs:
- tests: `SystemTest_macroUndoTakesBackTheLastMarkOnASlide`,
  `SystemTest_macroUndoSkipsAMarkThePersonMoved` (each in its two files);
- a rig: `Fizzygum-tests/scripts/serialization-roundtrip-headless.js` (≈:4975–4993, ≈:5112:
  it reads `world._markHistory` and the history's two lists BY FIELD NAME);
- living docs: `docs/architecture/paint.md` (§3, ≈:342–350), `toolbars.md` (§5.4, ≈:503–520),
  `serialization-duplication-reference.md` (≈:455, ≈:1044),
  `widget-authoring-guidelines.md` (≈:638–654); `input-and-gestures.md` names `undoSubject`;
- the survey, and the archived marks plan (archives are verbatim: not edited).

---

## 2. Why it is shaped this way

READ, the marks plan's §4.10 and its P11 as built ("Run C"):
- The history is "a plain collaborator, `MarkHistory`, the `DrawingHistory` pattern", in CORE
  because `PanelWdgt`, a core class, makes it and the part-edges gate refuses a core class
  reaching into a part.
- "Undo sends the mark to the bin (a close)"; redo puts back the newest undone mark still
  resting in the bin or on the shelf, at its offset, in front; a mark kept after an undo
  drops the redo; capped at 100.
- "What counts: a mark moved within its surface stays undoable; one moved off is passed over
  and counts again once back; a destroyed one is dropped. **Not recorded: a text (the note is a
  text box, with its own history)**, a recolour or a resize of a mark, a copy or a load."
  (D5 reopens the sentence in bold, for the owner.)
- "Every `PanelWdgt` answers them … a panel that takes no marks, and a selected mark, answer
  that there is nothing to undo, so the Undo cell is dimmed and a key does nothing."
- A surface tells no one when its answers flip: marks leave and come back through generic
  writes no teller could list, so the world derives the answers once a cycle.
- The paint plan (`docs/plans/paint-app-plan.md`) D6 chose one history per drawing; its
  rejected alternatives turned down one history per holder ("undo can change a drawing you
  can't see") and set a world-wide undo aside as "a separate large project"; its D7 ruled out
  steps that replay a command. This plan keeps one history per surface and steps that hold
  the widget itself.

The history was written for marks because marks were what the arc made. Nothing in it was
shaped by a mark.

---

## 3. The argument

A person does not tell a painted mark from a dropped rectangle when they reach for Undo: both
are "the last thing I put here". The product keeps the record that serves both and tells it
of one. The fix is to tell it of the other, at the two funnels every such widget passes (the
hand's drop, a creator's click) and at the text tool's opener, and to let the undo keys find
the surface from the selection the way a stroke finds it from a press. Each piece reuses a
mechanism that stands: the notification, the history, the stroke's climb, the one write of
the focus. What multiplies: undo and redo for every widget class, on every surface that takes
marks, by key and by cell, with no code in any widget class.

Why now: the marks arc has just closed with the history in core and its rulings fresh, and
the prototype shows the whole of it working on today's tree with the suite all but silent.

---

## 4. The design

### 4.1 One rule for what is recorded

> A surface's history holds the widgets a person's gesture newly MADE on it, in the order
> made. It is kept by a surface that takes marks and keeps them as widgets (`takesMarks`, and
> not `keepsMarksAsPaint`): the surfaces where a thing stays where it is put.

- **Newly made** means the widget stood nowhere before the gesture. A drop of a widget that
  stood somewhere is a MOVE and is not recorded (taken back as an arrival it would go to the
  bin, where a person expects it back where it was: the survey's step 2).
- **A surface that takes marks and keeps them as widgets**: a Maker's page in edit mode
  (Slides, Dashboards, the Generic panel), a plain `PanelWdgt`, the desktop. A panel that
  arranges what it holds, a document's flow and a folder keep none: a redo puts a widget back
  at an OFFSET, which an arrangement does not keep. A drawing keeps none either: its undo is
  of its paint steps, a drop on it never leaves a widget standing on it (§1.7), and a list
  kept there would be read by no undo and would name widgets for nothing.
- The rule sits in ONE place, the surface's notification, so every teller is two words long.

### 4.2 The tellers

| Teller | When | What it tells |
|---|---|---|
| `MarkWdgt.finishAt` | a kept mark's release | as today |
| `ActivePointerWdgt.drop` | after the drop's reactions, when what it carried is a new widget (below) | the surface the widget now stands on (`_parentThroughIslands()`) |
| `CreatorWdgt` (both placements) | after the placement | the surface the product now stands on |
| `PanelWdgt.openPendingText` | after its add | itself |

**The hand's fact.** The hand keeps one boolean, "what I carry is a new widget", set at the
grab and read and cleared at the drop: **new means that what it lifts, seen through any island
it rides, stood in nothing** (`not aWdgt._dropPolicyProxy().parent?`; §1.7's table). That one
fact covers a tool cell's copy, a template's copy, a creator's product, a developer menu's
product and a widget loaded onto the hand, with no list of sources (D6). `switcherooHappened`
and the template arm's `origin` are parameters of `grab`, kept nowhere, and name two of the
sources only. The lifted figure's OWN parent does not serve: a part picked out of a turned
holder rides a fresh island that stands nowhere (MEASURED: `scenarios4`, Appendix A, where
that reading records a move within a turned page as a new widget, and again on the desktop).
The cost of seeing through the island: a new figure that reaches the hand ALREADY riding one
(a program's `duplicateAndPickItUp` of a turned widget) is not counted. No gesture of a person
makes one today.

**After the reactions, and the content, never the island.** A drawing hands a stamped widget
on to the desktop in its reaction, so the surface is read after the reactions' settle
(MEASURED: such a widget is then the DESKTOP's step, and the stamp the drawing's). A turned
plane wraps a dropped widget in an island, and an island can dissolve: the history is told
the widget itself, which its own reads see through any island (`_parentThroughIslands`,
`_enclosingIslandFigure`).

### 4.3 What an undo acts on

```coffee
  undoSubject: (hostWindow) ->
    return @caret if @caret? and (!hostWindow? or hostWindow.contents?.isAncestorOf @caret.target)
    focus = @editableEditorFocus hostWindow
    return undefined  unless focus?
    return focus  if focus.undo? and (focus.canUndo() or focus.canRedo())
    surface = focus.surfaceTakingMarksOnMe()
    return surface  if surface?.undo?
    focus if focus.undo?
```

In words: the live caret, as today; else the focus, **while it keeps a step of its own** to
take back or put back (a text with typing to undo, a drawing with paint steps, a surface with
a history); else **the surface a mark drawn on the focus would be kept on**; else the focus
where it answers the protocol, as today.

- A selected rectangle, mark or island: no protocol, so the surface under it.
- A text box just made (no step yet): the surface, so Cmd+Z takes the box back. Once it holds
  typing, it is its own subject, as today.
- A drawing: it takes marks itself, so the climb answers the drawing: as today.
- A focus in a window whose content takes no marks (a sheet, a paragraph of a document, a
  rectangle dropped in a document's flow): the climb ends at the window's edge, and the
  answer is today's.
- A focus in view mode or on no screen: `editableEditorFocus` answers nothing, as today.

`Widget.surfaceTakingMarksOnMe` is the stroke's climb made one method:

```coffee
  surfaceTakingMarksOnMe: ->
    each = @
    while each?
      return each  if each.takesMarks()
      return undefined  if each.isFrame?()
      each = each.parent
    undefined
```

and `strokeHostOf` asks it, then asks its two opt-outs of every widget from the pressed one
up to the surface, the surface included (§6, U2, with the argument that nothing changes).

### 4.4 The focus after an undo, and after a click placement

- **An undo that takes back the widget holding the focus leaves the SURFACE the focus**, as a
  stroke's release does. Otherwise the focus rests in the bin with the widget, no tool acts
  on what is on no screen, and Redo and the next Undo do nothing (MEASURED). A redo writes no
  focus.
- **A creator's click selects what it placed**, as its drag does at the drop. Otherwise the
  keys act on whatever was selected before, which may be another surface (D4).

### 4.5 Names (D1)

| Today | Recommended |
|---|---|
| class `MarkHistory`, `src/MarkHistory.coffee` | `SurfaceHistory`, `src/SurfaceHistory.coffee` |
| `PanelWdgt._markHistory` | `_surfaceHistory` |
| `PanelWdgt.noteMarkKept(mark)` | `noteWidgetMadeOnMe(aWdgt)` |
| `undoMarks`, `redoMarks`, records `{mark, offset}` | `undoWidgets`, `redoWidgets`, `{widget, offset}` |
| `@MAXIMUM_MARKS` | `@MAXIMUM_WIDGETS` |
| (new, the hand) | `carryingANewWidget` |
| (new, `Widget`) | `surfaceTakingMarksOnMe` |

`SurfaceHistory` is the name that still holds when the survey's step 2 adds a move and a
delete to the same class.

### 4.6 What stays exactly as it is

The four messages and their `# scripting API` marks; the keys' route; the two cells; the
world's once-a-cycle look; the cap of 100; the transient lists; the teardown line; the bin as
where an undone widget rests; the rule that a widget moved off is passed over and a destroyed
one dropped; a drawing's own history; a text's own history; `Widget.embed` and `add` (a
program's placing is not a person's making, and moves no focus).

### 4.7 Limits a person will meet (stated here, fixed elsewhere)

- **Undo takes back the newest thing MADE, whatever was done since that no history records.**
  MEASURED (Appendix A, 7c): make a rectangle on the desktop, carry another one there from a
  slide, press Cmd+Z: the first one goes. Marks behave so today. The survey's step 2.
- A widget made in a document's flow, a folder or a toolbar is no step. Part of "Undo in the
  other apps" (`docs/BACKLOG.md`).
- The menu's Duplicate and a window opened from a launcher are no steps (§11); nor is a new
  figure that reaches the hand already riding an island (§4.2).
- An undone widget dragged back out of the bin by hand cannot be taken back again (filed
  under the marks plan, for a mark; it now holds for every made widget).

---

## 5. Decisions (the owner's; the plan is written on the recommendations)

| # | Decision | Recommended | If ruled otherwise |
|---|---|---|---|
| D1 | The names of §4.5 | as listed | Use the owner's names throughout; nothing else changes. |
| D2 | An undo reaches the surface under the selection (§4.3) | yes | Without it the keys stay dead after every drop, and this plan does not stand as written: stop and report. |
| D3 | An undo that takes back the selected widget leaves the surface selected | yes | Drop that part of U3; Redo by key then does nothing after such an undo (MEASURED). Say so in the summary. |
| D4 | A creator's click selects what it placed | yes | Keep U4's tell, drop its focus line and the claims on it; the keys then reach a click-placed widget only when the selection already stands on that surface. |
| D5 | The text tool's note is a step of its surface (this reverses P11's "a text is not recorded") | yes | Drop U5; `paint.md` keeps its sentence. |
| D6 | "Newly made" is "stood in nothing when the hand lifted it" (seen through any island it rides), with no list of sources | yes | A list needs a fact kept per source; stop and report. |
| D7 | Only a surface that takes marks and keeps them as widgets keeps the history | yes | No alternative is designed here; stop and report. |

---

## 6. The units

Each unit: its edits, its tests, the pictures it may move, its gate. One commit per
repository per unit. Commit messages are written to a file and passed with `git commit -F`
(a backtick in a shell argument corrupts a message), on `master`, never pushed.

### U0 — Orientation (no commit)

1. §0.5 steps 1 and 2.
2. Re-measure §1.9's grep and §1.1's; read every method §1 names, in the tree.
3. Optional, ten minutes: run the prototype (Appendix A) and compare with `prototype/results/`.

### U1 — The history says what it holds (a rename; behaviour unchanged)

Fizzygum:
- `git mv src/MarkHistory.coffee src/SurfaceHistory.coffee`; the class, its members and its
  records take the names of §4.5; its parameters `mark` become `aWdgt`. Rewrite its header
  comment in the present tense for what it now is: the widgets made on a surface, a kept mark
  among them. Edit by hand, with the Edit tool (a scripted in-place edit has de-indented
  CoffeeScript here before).
- `PanelWdgt`: the field, both transients lists, every use; `noteMarkKept` becomes
  `noteWidgetMadeOnMe`; the comments of the field, of `#: undo` and of the notification.
  Do NOT add §4.1's guard yet: this unit changes no behaviour.
- `MarkWdgt.finishAt` (the call and its comment); `WorldWdgt` (the teardown line and its
  comment, `noteUndoAnswersChanged`'s comment).
- The four architecture docs of §1.9: the names only (their prose is U6's).

Fizzygum-tests:
- The two tests of §1.9 and `scripts/serialization-roundtrip-headless.js`: names only; what
  each judges is unchanged. In the rig, `marksNamedBy` (≈:4991) reads `history.undoMarks`,
  `history.redoMarks` and each record's `.mark` BY FIELD NAME, and two checks read
  `world._markHistory`: all five names follow §4.5. A read of a name that no longer exists
  answers nothing, and a check that finds nothing reads as green: after the rename, run the
  rig (`fg presuite` holds it, the `serialization` leg) and confirm in its log that the two
  checks near that helper still REPORT.

Gate: `fg presuite`. Then `grep -rn 'MarkHistory\|_markHistory\|noteMarkKept\|undoMarks\|redoMarks\|MAXIMUM_MARKS'`
over `Fizzygum/src`, `Fizzygum/docs/architecture`, `Fizzygum-tests/tests`,
`Fizzygum-tests/scripts` and `Fizzygum-tests/Automator-and-test-harness-src` prints nothing.

Pictures (a prediction): the code browser lists the core classes by name. When `MarkHistory`
was added, `SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod` and
`SystemTest_macroFindInCodeFromASelectedName` moved (READ, P11's record: 3 shots, both
ratios). Their shots show the core list scrolled to `Point`: the renamed class leaves the
rows above `Point` and joins those below, so expect the same shots to move again, in the list
alone (its rows, or its scroll thumb). If they fail: look at each difference page
(`fg diffpage <test>`), confirm that nothing but the core list moved, then
`fg recapture --auto --dprs=1,2` and the same with `--pointer=finger` (build first). Any
other picture moving in this unit is a finding: stop.

### U2 — An undo reaches the surface under the selection

Fizzygum:
1. `Widget` (beside `takesMarks`, ≈:5190): add `surfaceTakingMarksOnMe` (§4.3's code) with a
   comment that says what it answers and names its two askers. PUBLIC, pure.
2. `ActivePointerWdgt.strokeHostOf` becomes:

   ```coffee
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
   ```

   Why nothing changes: today's loop visits the pressed widget and its holders in order and
   stops at the first that takes marks (the surface) or at a window (nothing); it asks the two
   opt-outs of every widget it visits, the surface included, before it asks `takesMarks`. The
   new method finds the same surface or the same nothing by the same two tests in the same
   order, and the loop above asks the same two opt-outs of the same widgets. Where the old
   loop answered nothing at an opt-out BEFORE reaching a window, the new one answers nothing
   too (at the window, or at the opt-out). Update the comment above it (it describes the
   climb; the climb's home is now `Widget`).
3. `WorldWdgt.undoSubject`: §4.3's code; rewrite its comment, and the lines of
   `_keepEditingOnScreenNoSettle`'s and `noteUndoAnswersChanged`'s comments that say what the
   subject is.
4. `UndoButtonWdgt`'s header comment (the sentence that lists its subjects).

Fizzygum-tests:
- `SystemTest_macroUndoKeysActOnTheFocusedDrawing`, its claim "(e) with the focus on a widget
  that answers no undo, Cmd+Z is left to the browser": the plain rectangle stands on the
  DESKTOP, whose history is now what Cmd+Z acts on, so the chord is kept off the browser.
  Rewrite the claim to say that (expected `true|false|true`, with the reason in its text and
  the comment above it), and keep the "left to the browser" case alive beside it with a focus
  the climb cannot serve: a widget inside a window whose content takes no marks, so that no
  holder takes marks before the window's edge. MEASURED for a rectangle a person dragged into
  a Docs window's flow (a drag, not `embed`: a document refuses a program's `embed`, an open
  BACKLOG item); any such window serves. Assert the premise first
  (`plain.surfaceTakingMarksOnMe()` answers nothing). Do not loosen the old claim into passing.
- New test `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget` (§7.1).

Gate: `fg presuite`. Every test that draws a stroke plays `strokeHostOf`; a stroke test that
moves is a finding about step 2 above: stop.

Pictures: the new test's own. A member added to `Widget` may move an inspector's member list
(§9, T6).

### U3 — The hand tells the surface; the undo hands the focus to the surface

Fizzygum:
1. `PanelWdgt.noteWidgetMadeOnMe`: §4.1's rule moves in.

   ```coffee
   noteWidgetMadeOnMe: (aWdgt) ->
     return  unless @takesMarks() and not @keepsMarksAsPaint()
     (@_surfaceHistory ?= new SurfaceHistory).record aWdgt
     return
   ```

   This is the rule the prototype measured (`Proto.recordsOn`). Its comment says who tells it
   (§4.2), and why a panel that arranges and a drawing keep none (§4.1). For a mark the guard
   is true at its release in every case but one (READ, not measured): a surface a program
   puts in view mode while the stroke is open keeps the mark and no step for it. Say so in
   the comment.
2. `ActivePointerWdgt`:
   - the field, beside `grabOrigin: undefined`: `carryingANewWidget: false`, with a comment;
   - `grab`, inside `if !@isThisPointerFloatDraggingSomething()`, beside the write of
     `@grabOrigin`:

     ```coffee
     # WHAT I LIFT IS A NEW WIDGET when, seen through any island it rides, it stood in nothing:
     # a tool cell's copy, a template's copy, a creator's product, a widget a menu made. Its
     # own parent would not tell: a part picked out of a turned holder comes to me in a fresh
     # island that stands nowhere either (Widget._pickOutRotatedFigureNoSettle).
     @carryingANewWidget = not aWdgt._dropPolicyProxy().parent?
     ```

     NOT `not oldParent?`: §1.7's table, and T2;
   - `drop`, right after `wdgtToDrop = @children[0]`:

     ```coffee
     # the new widget this drop makes (grab), named now: the plane it lands in may wrap it in
     # an island, and the history is told the widget, never an island
     newWidget = wdgtToDrop._dropPolicyProxy()  if @carryingANewWidget
     @carryingANewWidget = false
     ```

     and after the reactions' settle, as the last statement of the dragging branch:

     ```coffee
     if newWidget? and not newWidget.destroyed
       newWidget._parentThroughIslands()?.noteWidgetMadeOnMe? newWidget
     ```

     with a comment that says why it comes after the reactions (§4.2). `drop`'s value is read
     by no caller (MEASURED: no `= … .drop` in `src` or the harness), so the added last
     statement changes nothing a caller sees; end the method with a bare `return` if a gate
     asks for one;
   - `_forgetGestureBookkeepingNoSettle`: `@carryingANewWidget = false`, beside
     `@grabOrigin = undefined`.
3. `PanelWdgt._undoNoSettle`:

   ```coffee
   _undoNoSettle: ->
     throw new Refusal "Nothing\nto undo"  unless @canUndo()
     throw new Refusal "A stroke is\nunder way"  if @aStrokeIsOpenOnMe()
     taken = @_surfaceHistory.takeForUndo @
     focus = world.editorFocusWdgt
     heldTheFocus = focus? and taken._enclosingIslandFigure().isAncestorOf focus
     taken._closeNoSettle()
     world._setEditorFocusNoSettle @  if heldTheFocus
     return
   ```

   (`isAncestorOf` counts a widget as its own ancestor.) The comment says §4.4's reason. The
   precedent for writing the world's focus from a widget is `Widget._destroyNoSettle`.

Fizzygum-tests: new test `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface` (§7.2).

Gate: `fg presuite`, then `fg vmtruth` ALONE (the leg the presuite does not hold where this
unit's risk lies: a history now names widgets of every class, and a widget carried off its
surface and destroyed elsewhere is named until the next record or undo drops it).

Pictures: the new test's own. The census predicts no other.

### U4 — A creator's click tells the surface and selects what it placed

Fizzygum, `src/app-kit/CreatorWdgt.coffee`: both `_placeIntoMyHost` and `_placeForThePerson`
end, on every path that placed a widget, in one private method:

```coffee
  # WHAT MY CLICK MADE STANDS WHERE I PLACED IT, and ends as what my drag makes ends at its
  # drop (ActivePointerWdgt.drop): the surface it stands on hears of it
  # (PanelWdgt.noteWidgetMadeOnMe), so an undo there takes it back, and it is the editor
  # focus, so the undo keys reach that surface at once and the editing tools act on it.
  _noteMadeByMyClick: (made) ->
    made._parentThroughIslands()?.noteWidgetMadeOnMe? made
    world.hand.focusAsAClickOn made
```

`focusAsAClickOn` is the hand's PUBLIC verb for exactly this (§1.5): it settles around the
one write and keeps the rule that editor chrome names no focus. (The prototype called the
`…NoSettle` core, which a class outside the hand must not.) `activated` runs at event time,
after each placement's own settle (`smartPlace`, `world.add`): if the layering gate asks for
another shape, follow its advice and the convention it cites; no marker without its real
reason.

Fizzygum-tests: new test `SystemTest_macroACreatorsClickIsAStepOfItsSurface` (§7.3).
`SystemTest_macroDockedCreatorPlacesOnlyIntoItsHost` and
`SystemTest_macroDrawingTakesNoClickPlacedWidget` click a creator and passed on the prototype
unchanged (MEASURED): each follows its click with a drop before its one shot.

Gate: `fg presuite`.

### U5 — The text tool's note is a step (D5)

Fizzygum, `PanelWdgt.openPendingText`: after the settle that adds the text and before
`world.edit text`, `@noteWidgetMadeOnMe text` (the prototype told it after the edit opened;
nothing the history reads lies between the two). A note left empty is destroyed by its own
rule (`goesWhenLeftEmpty`), and a destroyed widget is forgotten at its death
(`_reactToChildRemoved`): MEASURED. A drawing's opener is its own
(`StretchableCanvasWdgt.openPendingText`, a stamp held pending) and tells nothing. Update the
method's comment.

Fizzygum-tests: add to `SystemTest_macroTextToolLeavesATextOffADrawing` (or a new test, if
its macro is already long) the claims of §7.4. MEASURED: the 15 tests that name the text tool
pass on the prototype with this tell planted.

Gate: `fg presuite`.

### U6 — Close

1. Docs made true, in the present tense, woven into what is there (never a note on top):
   - `docs/architecture/paint.md` §3 "A mark off a drawing": the paragraph on the surface's
     history becomes the history of what is made on a surface, with its tellers and the rule
     of §4.1; the sentence that a text is not recorded goes (D5).
   - `docs/architecture/toolbars.md` §5.4: what an undo acts on (§4.3), and the climb's home.
   - `docs/architecture/widget-authoring-guidelines.md` (≈:638–654): the same; and that a
     widget class does nothing to be undoable when made on a surface.
   - `docs/architecture/input-and-gestures.md`: what a drop tells, the hand's fact, the two
     focus rules of §4.4.
   - `docs/architecture/serialization-duplication-reference.md`: the two mentions.
2. `docs/BACKLOG.md`: this plan's section goes; the survey's §1 line stays (it names steps 2
   and 3); "Undo in the other apps" is reworded so it stays true (a slide and the desktop now
   take back what is made on them; their moves, resizes and deletes have no undo); the marks
   plan's "An undone mark dragged back by hand out of the bin is stuck" is reworded for any
   made widget; new lines for §11's items. Each line one line, within the length ceiling
   (`fg doc-narration` holds it).
3. `docs/plans/unification-survey-plan.md` §1: step 1 is done; say so in its status line for
   the item and leave steps 2 and 3.
4. This directory moves to `docs/archive/` (`git mv`), its header stamped COMPLETE with the
   date and one line, a line added to `docs/archive/INDEX.md`, and a
   `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)` section near its end
   (`docs/README.md`, filing rule 2).
5. `fg gauntlet`. Then the end-of-arc review (the `close-arc` skill), the commit messages
   proposed for this unit, and a stop: U6 is committed on the owner's word.

---

## 7. The new tests

Rules for all of them (the house's, each one earned by a past miss):
- Every expected value is derived in the test from its own acts, never read off the product's
  rule. A premise is asserted before the claim that rests on it.
- **A claim the OLD product also satisfies proves nothing.** Each claim below says what the
  old product answers; the executor checks it by reading, or by running the test once on the
  tree before the unit's source change.
- The world is left as found: every widget built is destroyed whole, held choices given back.
- Both pointers, the script drive, a follower (§8). LOOK at each new picture on both pointers.
- The fixture of `SystemTest_macroUndoTakesBackTheLastMarkOnASlide` is the model: a Slides
  window opened by `world.openFrameWith (new SlideWdgt), …`, its page `slides.workpiece()`,
  `key "Meta+z"` through `@syntheticEventsShortcutsAndSpecialKeys_InputEvents`, the bin read by
  `world.binContents()`, a floating `PaintToolbarWdgt` for the two cells' look.

### 7.1 `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget` (U2)

Fixture: a Slides window; the person holds the pencil for one stroke and then nothing; a plain
rectangle put on the page by a program (`embed`, which moves no focus); a floating paint
toolbox.
1. A mark A drawn on the page, then a click on the rectangle: the focus is the rectangle, it
   answers no undo, and what an undo acts on is the page. (Old: nothing.)
2. Cmd+Z: A rests in the bin, the rectangle stands, the focus is still the rectangle. (Old:
   A stands.) Shift+Cmd+Z: A stands again.
3. The Undo cell shows lit with the rectangle selected and a mark to take back, read on the
   screen as the model test reads it. (Old: dimmed.)
4. A selected mark: with two marks, click the older one; Cmd+Z takes back the NEWER (the
   history's order, not the selection). (Old: nothing.)
5. A text keeps its own: a text box on the page holding typed text, its edit ended, selected:
   what an undo acts on is the text, Cmd+Z takes back typing, and the page's mark stands.
   (Same on old: this claim guards the rule's first line; pair it with 6.)
6. A text box with no step, selected: what an undo acts on is the page. (Old: the text.)
7. The window's edge ends the climb: a mark on the DESKTOP (so the desktop has a step), a Docs
   window, a rectangle dragged into its flow (a document refuses a program's `embed`) and
   clicked: what an undo acts on is nothing, the chord is left to the browser, the desktop's
   mark stands. (A climb past the window would take the desktop's mark.)
8. View mode: the Slides window switched to view mode with a widget on its page selected:
   nothing to act on. (Same on old; it guards `editableEditorFocus`'s refusal.)

### 7.2 `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface` (U3)

Fixture: a Slides window with its docked toolbar (it holds a rectangle cell: a
`GlassBoxBottomWdgt` whose `glassBoxItem()` is a `RectangleWdgt`); the person holds no tool.
1. A rectangle dragged out of its cell onto the page: it stands on the page, it is the focus,
   the page has a step, what an undo acts on is the page. (Old: no step.)
2. Cmd+Z: it rests in the bin, the page holds no rectangle, the focus is the page, there is a
   step to redo. (Old: it stands.)
3. Shift+Cmd+Z: it stands on the page at the box it had (position and extent, read before the
   undo), in front. A second Shift+Cmd+Z does nothing.
4. The order made: a mark M, then a second rectangle R2; Cmd+Z takes R2, Cmd+Z takes M; two
   redos put back M, then R2. (A history of marks only would take M first.)
5. A widget that stood before is no step: on a surface with no step, a rectangle put there by
   a program is dragged within it, and to the desktop: neither surface gains a step. (A
   history that recorded every drop would answer that it can undo.)
6. The desktop: a rectangle dragged out of the cell onto the bare desktop is the desktop's
   step; Cmd+Z sends it to the bin, the focus is the desktop, Shift+Cmd+Z puts it back.
7. A drawing: a new rectangle dropped on a Draw window's drawing is stamped; the DRAWING's undo
   takes the stamp back; the rectangle, handed on to the desktop, is the desktop's step.
8. A document: a new rectangle dropped in a Docs window's flow is no step anywhere, and the
   chord is left to the browser.
9. A turned Slides window (`setRotationDegrees`): a new rectangle dropped on its page, taken
   back and put back, stands in its island at the same box and the same angle. And a
   rectangle that ALREADY stood on that page (put there by a program before the turn), dragged
   within the turned page and then to the desktop, is a step of neither. (This is the one
   claim that tells §4.2's rule from "the lifted figure has no parent": MEASURED, the second
   reading fails it on both surfaces.)
10. A redone widget follows its page: two new rectangles, the second taken back and put back,
    the window resized: both keep their fractions of the page (derive each fraction before
    the resize; compare the two rectangles' changes with each other).
11. A made widget destroyed is forgotten: the page answers nothing to undo.

If the macro grows past what one test holds comfortably, split it after claim 6.

### 7.3 `SystemTest_macroACreatorsClickIsAStepOfItsSurface` (U4)

1. A click on the rectangle cell docked on a Slides window: the rectangle stands on the page,
   it is the focus (old: the focus is unchanged), the page has a step.
2. Cmd+Z takes it back; the focus is the page.
3. A click on the text box creator: the box stands on the page and is the focus; with no step
   of its own, what an undo acts on is the page, and Cmd+Z takes the box back.
4. A creator with no window that takes its product (a floating toolbar, no Maker window open):
   the product stands on the desktop beside the creator and is the desktop's step.
5. A creator docked on a Docs window: its product joins the flow, is the focus, and is no
   step.

### 7.4 The note (U5)

1. A tap with the text tool on a slide's page, two letters typed, the edit ended, the page the
   focus: the page has a step; Cmd+Z sends the note to the bin; Shift+Cmd+Z puts it back with
   its letters. (Old: no step.)
2. While the edit is live, the chord is the caret's: Cmd+Z takes back a letter, the note
   stands. (Same on old; it guards the caret's rule.)
3. A tap that types nothing: the note goes when the edit ends, and the page has no step for it.

---

## 8. Verification protocol

- **A unit closes on** `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1`,
  run ONCE in the background (about 5 minutes); read `/tmp/fg-presuite.verdict` and the log's
  tail. Never pipe a gating `fg` call through `tail` or `grep`: the pipe hides its exit code.
- **A new test**, from `Fizzygum-tests/`:
  - references: `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the
    same with `--pointer=finger`;
  - by script: `node scripts/run-macro-test-headless.js <name> --drive=script`, and with
    `--pointer=finger`;
  - the follower, on both pointers:
    `node scripts/run-sequence-headless.js <name> SystemTest_macroUndoTakesBackTheLastMarkOnASlide`
    prints no `WORLD_INVENTORY_` line (the audit fires at the NEXT reset, so a test run alone
    cannot show its own leak);
  - `fg visualise <name>` to read its pictures; look at every one, on both pointers.
- **A picture that moved**: `fg diffpage <test>`, look, and only then
  `fg recapture --auto --dprs=1,2` (build first; then `--pointer=finger`). An inspector's
  member list: `fg recapture-inspector`, after looking.
- **U3 alone adds** `fg vmtruth` (exit 2, INVALID, is not a pass).
- **The arc closes on** `fg gauntlet` (34 legs, about 50 minutes), in the background with a
  log. A failing leg names itself; run that leg alone on each unit's commit to place it.
- **The docs**: `fg doc-narration` after every edit under `docs/`.
- Before any long run: `fg status`; if its `machine:` line names the legacy screensaver, kill
  it as the line says.

---

## 9. Central risks and traps

- **T1. The tell before the reactions.** A drawing hands a stamped widget to the desktop in
  its reaction. Tell after the reactions' settle, or the wrong surface is asked (§4.2).
- **T2. Islands, twice.** (a) At a drop into a turned plane `wdgtToDrop` becomes an island:
  name the widget BEFORE the plane's re-expression (U3, step 2) and tell that. (b) At a grab,
  a part picked out of a turned holder arrives in a fresh island with no parent: "new" is read
  on the widget seen through the island, never on the lifted figure's own parent (§1.7,
  §4.2). §7.2's claim 9 holds (b); do not drop it to shorten the test.
- **T3. `canUndo` and `canRedo` now run inside `undoSubject`,** which the world calls every
  cycle. They must stay cheap and must not throw: a throw there freezes the world (an open
  BACKLOG fault, under the marks plan). Do not add work to either.
- **T4. `strokeHostOf` is on every press and hover.** U2's rewrite must change nothing. The
  proof is the suite; a moved stroke test is a finding, never a recapture.
- **T5. The hand outlives a world.** A fact kept on it is cleared in
  `_forgetGestureBookkeepingNoSettle`.
- **T6. Pictures the census could not predict.** A renamed core class moves the code
  browser's core list (U1). A member added to `Widget`, `PanelWdgt`, the hand or
  `CreatorWdgt` may move an inspector's member list: at P11 no inspector picture moved, since
  none of the tests showing an inspector inspects a panel, the desktop or a drawing, but
  `Widget` is under every widget. Look, then `fg recapture-inspector`.
- **T7. Gates that read names, tiers and sizes.** The layering gate reads a tier from a
  method's name; the complexity ratchet may count `drop`'s new branch (a budget moves with a
  dated reason beside the number; a shape is never bent to fit one). Three gauntlet legs the
  presuite does not hold judge what happens at event time: `tiernaming`, `settle` and
  `capstone` (the scripts `tier-naming-audit/tier-naming-gate.js`,
  `notification-settle-audit/settle-gate.js` and `end-of-cycle-audit/capstone-gate.js` of
  `Fizzygum-tests/scripts/`; each takes `--tests=A,B`, and its header says what a subset run
  proves). U3 and U4 add calls at event time: after U5, run each of the three over the new
  tests and the tests U2 to U5 touched, before the closing gauntlet meets them at full length.
- **T8. A green claim that judges nothing.** The serialization rig reads the history by field
  name (U1). A test's expected value equal to a default proves nothing: assert the premise.
- **T9. A finger lifts differently.** A finger's drag out of a cell begins with a hold. Use
  the toolkit's verbs, run each new test with `--pointer=finger`, and look at its pictures.
- **T10. The focus rule in view mode and under a docked cell.** `undoSubject(hostWindow)` is
  asked with a window by a docked cell; the climb starts from what `editableEditorFocus`
  hands over, so a docked cell never reaches outside its window's subject. Only Draw's
  toolbox holds the cells today.
- **T11. zsh and the working directory.** Quote globs; absolute paths; `git -C <repo>`; never
  aim a recursive delete at `Fizzygum-builds/latest/js/tests` (a link to the real suite).

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

| Alternative | Why not |
|---|---|
| Make the SURFACE the focus at a drop, so today's resolver finds it | The dropped widget is what the editing tools act on and what wears the ring after a drop (READ: `drop`'s own comment). It would change what a drop selects for every tool. |
| Climb from the focus to the first holder that ANSWERS the protocol | MEASURED in the prototype's first version: a text box just made answers the protocol with nothing to undo and stops the climb, so the keys were dead for the commonest widget on a slide. And a climb with no edge reaches the desktop from inside any window. |
| Fall through per verb (the text's undo, then the page's) | Two subjects for two verbs; a cell's look and its press would disagree with the other cell's. |
| Record every drop | A move taken back as an arrival goes to the bin. The survey's step 2 gives a move its own step. |
| "New" read off the lifted figure's own parent (`not oldParent?` in `grab`) | MEASURED (`scenarios4 parent`): a rectangle standing on a turned page, dragged within it, is recorded as made on the page, and again on the desktop when carried there: a pick-out's fresh island has no parent. The prototype's first version had this reading and the whole suite did not see it. |
| A fact per source (tool cell, template, creator) | Three sources today and a fourth already (a widget loaded onto the hand); `switcherooHappened` and `origin` are parameters, kept nowhere. One fact read at the grab covers all (MEASURED). |
| "A widget put away leaves the focus", in `_closeNoSettle` | Against a stated design: a widget filed to the bin keeps the focus so the tools act on it again once it shows (`editableEditorFocus`'s comment). The hand-over is the undo's own. |
| A second copy of the stroke's climb inside `undoSubject` | Two climbs that must agree. One method, two askers. |
| One `History` class behind text, drawing and surface now | The survey's step 3: it needs a ruling on what a save keeps (a text's history rides a save; the other two are transient). |
| A history for a document's flow or a folder | A redo restores an offset; an arrangement keeps an index. Part of "Undo in the other apps". |

---

## 11. Out of scope, and what to file

- A move, a resize, a recolour, a delete as steps: the survey's §1, step 2 (owner rulings
  first: who owns a cross-surface move's step; an arranged container; a binned widget's
  wires).
- One history class: the survey's §1, step 3.
- Undo and Redo cells in the other Makers' toolbars: filed under the paint plan; they gain
  something to act on with this plan and are not added by it.
- To file at U6, one line each in `docs/BACKLOG.md`, with reach and size as the ledger's
  lines have them:
  - the menu's Duplicate is no step of the surface its copy stands on;
  - a window a launcher opens is no step of the desktop;
  - after a move that no history records, Undo takes back an earlier made widget (pointing at
    the survey's step 2);
  - whatever a unit finds and does not fix.

---

## 12. References

- The survey: `docs/plans/unification-survey-plan.md` §1, §17 (rulings that bound it).
- The marks plan, archived: `docs/archive/marks-as-widgets/marks-as-widgets-plan.md` §4.10 and
  "P11. Undo off a drawing" as built.
- The paint plan: `docs/plans/paint-app-plan.md` D6, D7 and its rejected alternatives.
- Living truth: `docs/architecture/paint.md` §3 and §9, `toolbars.md` §5.4,
  `input-and-gestures.md`, `widget-authoring-guidelines.md`,
  `lint-and-static-checks.md` (§3b for a gate finding's class), `layout.md` (the cycle's
  stations and the settle tiers).
- Tests to read as models: `SystemTest_macroUndoTakesBackTheLastMarkOnASlide`,
  `SystemTest_macroUndoSkipsAMarkThePersonMoved`,
  `SystemTest_macroDockedCreatorPlacesOnlyIntoItsHost`,
  `SystemTest_macroUndoKeysActOnTheFocusedDrawing`.
- Macro authoring: `src/macros/CLAUDE.md`; `Fizzygum-tests/CLAUDE.md`; the `author-macro-test`
  skill; `Fizzygum-tests/DETERMINISM.md` before touching the hand.

### As built: what the plan did not foresee

- **A stale selection ring on a turned page (U3).** An undo that bins the selected widget moves the focus to the page.
  `WorldWdgt._updateEditorSelectionOverlay` told only a previously selected widget still ON the screen to repaint, so
  the island turning the binned one kept the ring in its own picture and showed it again at the redo. The fault stood
  before the plan; U3 made it an ordinary path. It was found by looking at a new test's picture, confirmed by the
  island-truth gate (12 findings) and fixed at its cause: any previous widget not destroyed is told. The icon's line
  beside it had the same guard, and the same fault: fixed the same day, after the close (the ledger below).
- **Two ceilings raised, each with its dated reason.** `Widget`'s methods 422 to 423 (U2, `surfaceTakingMarksOnMe`); the
  layering gate's sanctioned settling calls 37 to 38 (U4, the focus written at the end of a creator's click).
- **One picture beyond the code browser's (U2).** `SystemTest_macroInspectorGreyedVerbsSayWhy` image_1: its member list
  stands one row higher, `Widget` having one more member. The inspector churn set does not name that test; filed.
- **A driver self-test failed U4's first presuite** in its `static` leg and passed alone: its 150 ms bound met a starved
  gap on a loaded machine. The whole presuite was run again and passed; the self-test was mended after the close (the ledger below).

---

## Appendix A. The prototype, and what it measured

`prototype/` beside this file holds a prototype that changes NO source: `proto-page.js`
patches the running page (six pieces, numbered in its header), `proto-lib.js` boots the built
`index-sw.html` and plays real pointer gestures, and four drivers print what they see.
`plant.js` is the same patches with an installer, for the suite's plant rail.

To run it (Node resolves `require` from the script's own directory, so the files run from
the tests repository's scratch folder, which git ignores):

```
mkdir -p Fizzygum-tests/.scratch/undo-of-made-widgets
cp Fizzygum/docs/plans/undo-of-made-widgets/prototype/*.js Fizzygum-tests/.scratch/undo-of-made-widgets/
cd Fizzygum-tests
perl -e 'alarm shift; exec @ARGV' 300 node .scratch/undo-of-made-widgets/scenarios.js baseline
perl -e 'alarm shift; exec @ARGV' 300 node .scratch/undo-of-made-widgets/scenarios.js proto
perl -e 'alarm shift; exec @ARGV' 300 node .scratch/undo-of-made-widgets/scenarios2.js
perl -e 'alarm shift; exec @ARGV' 300 node .scratch/undo-of-made-widgets/scenarios3.js
perl -e 'alarm shift; exec @ARGV' 300 node .scratch/undo-of-made-widgets/scenarios4.js parent
perl -e 'alarm shift; exec @ARGV' 300 node .scratch/undo-of-made-widgets/scenarios4.js bare
node scripts/run-all-headless.js --prelude=$PWD/.scratch/undo-of-made-widgets/plant.js
```

The prototype tells the surface through today's `noteMarkKept`, so it stops working at U1,
which renames it: it is evidence for the design, not a harness for the units.

`prototype/results/` holds the transcripts as run on the baseline. What they show:

**`scenarios-baseline.txt`, today's product.** After a rectangle is dragged out of its cell
onto the page: `focus=RectangleWdgt | undoSubject=nothing`, `page: canUndo=false`; Cmd+Z and
Shift+Cmd+Z change nothing. After a pencil mark: `focus=StretchablePanelWdgt |
undoSubject=StretchablePanelWdgt`, `canUndo=true`. After a second rectangle is dropped:
`undoSubject=nothing` again, and three Cmd+Z leave the mark standing.

**`scenarios-proto.txt`, the prototype.**

| Step | What is read |
|---|---|
| 1. a rectangle dragged onto the page | recorded on the page; the focus the rectangle; what an undo acts on the page |
| 2. Cmd+Z | the rectangle in the bin; the focus and the subject the page |
| 3. Shift+Cmd+Z | the rectangle back at `300@235 200@130`, the box it had |
| 4. a mark, then a second rectangle; three Cmd+Z, three Shift+Cmd+Z | taken back newest first (rectangle, mark, rectangle) and put back in the reverse order, each at its box |
| 5. a click on the cell | placed, recorded, selected; Cmd+Z takes it back |
| 6. a rectangle dragged onto the bare desktop | the desktop's step; Cmd+Z, Shift+Cmd+Z as on the page |
| 7a, 7b. a rectangle that stood on the page, moved within it, then carried to the desktop | "not told", twice |
| 7c. Cmd+Z with that carried rectangle selected | the desktop takes back the rectangle MADE on it in step 6 (§4.7's limit) |
| 8. a click on the text box creator | the box selected, no step of its own: the subject is the page, and Cmd+Z takes the box back |
| 9. a new rectangle dropped on a drawing | the drawing has a step (the stamp); the rectangle, handed on, is the desktop's step |
| 10. a new rectangle dropped in a document | it stands on a `VerticalStackPanelWdgt`, which takes no marks: not recorded; nothing to act on |
| 11. a focus written on a document's viewport, on a tool panel | nothing to act on (the window's edge) |

**`scenarios2.txt`.** A click placement wears the selection ring. The text tool's note, told
as it opens: the caret is the subject while it is typed in; after the edit ends and the page
is clicked, Cmd+Z sends the note to the bin and Shift+Cmd+Z puts it back; an empty note
leaves the history holding the first note only. On a Slides window turned by 20 degrees, a
new rectangle stands in a `TrackingTransformFrameWdgt` at `[323@254 | 200@130]`, 340 degrees,
before the undo and after the redo.

**`scenarios3.txt`.** Two new rectangles at fractions `0.1545 0.1952 0.3185 0.3133` and
`0.5685 0.5325 0.3185 0.3133` of a `628@415` page; the second taken back and put back; the
window resized to a `888@587` page (`0.1543 0.1959 0.3187 0.3118` and
`0.5687 0.5332 0.3187 0.3118`) and back: both at their first fractions exactly.

**`scenarios4.txt`, "new" under two readings.** A rectangle a program put on a Slides page
(no step anywhere), the window then turned by 20 degrees, the rectangle dragged within the
page and then carried to the desktop.

| Reading | The grab's log | After the drag within the page | After the carry to the desktop |
|---|---|---|---|
| `parent` (the lifted figure has no parent) | `grab TrackingTransformFrameWdgt FRESH` | the page's history `[RectangleWdgt]` | the desktop's `[RectangleWdgt]` too |
| `bare` (the plan's: the widget seen through the island stood in nothing) | `grab TrackingTransformFrameWdgt (stood on a parent)` | none | none |

The other three transcripts are byte for byte the same under either reading: none of their
gestures moves a standing widget on a turned window.

**The census** (`census.txt`). `run-all-headless.js --prelude=…/plant.js`, the whole design
planted, the rule for "new" as §4.2 has it: every shard printed `UNDO_PROTO installed` (8 of
8), 660 tests played in 3.63 minutes, gate violations 0, **failed: 1**,
`SystemTest_macroUndoKeysActOnTheFocusedDrawing`: "(e) with the focus on a widget that answers
no undo, Cmd+Z is left to the browser … expected: true|false|false found: true|false|true".
No screenshot mismatch, no gate token.

---

## Appendix B. Start prompt for the executing session

Paste the lines below into a fresh session. Pasting them rules D1 to D7 as recommended; to
rule one otherwise, replace the "My decisions" sentence with the ruling (§5 says what each
one changes). Striking grant 1 makes the session stop at each unit with its proposed commit
message.

> Execute the plan
> `/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/undo-of-made-widgets/undo-of-made-widgets-plan.md`,
> cold. Read `/Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and
> `Fizzygum-tests/CLAUDE.md` first, then the plan whole, then the code its §1 names. Run
> `/Users/davidedellacasa/code/Fizzygum-all/fg status`: three clean repositories, no RUNNING
> verdict.
>
> Units: U0, U1, U2, U3, U4, U5, U6, in order, under the plan's §0.5 and §8.
> My decisions D1 to D7 (its §5) are made as recommended: do not reopen them. One the code
> contradicts is parked with the evidence, not re-decided.
>
> Grants:
> 1. commit each of U1 to U5 when its gate passes (`fg presuite`; U3 also `fg vmtruth` alone),
>    one commit per repository, Fizzygum first, the message written to a file and passed with
>    `git commit -F`. U6 (the docs, the ledger, the move to the archive) stays uncommitted for
>    my review. Never push;
> 2. the renames of the plan's §4.5;
> 3. capture the new tests' references on both pointers at both ratios, and recapture ONLY the
>    pictures a unit's "Pictures" line predicts, each difference page looked at first;
>    `fg recapture-inspector` where a member list moved and nothing else did;
> 4. rewrite the one claim of `SystemTest_macroUndoKeysActOnTheFocusedDrawing` the plan names;
> 5. a budget's number moved with a dated reason when the right shape needs it.
>
> Parked and asked, never decided by you: anything a person would see or feel that the plan
> does not cover; any test or picture changing that the plan does not predict; a change to
> what an existing gate judges; a mechanism the plan does not name. Not in this session: a
> push, and the survey's steps 2 and 3.
>
> Stop after U6's gauntlet with: what landed per unit (commits, tests added), every picture
> that moved and why, what was parked, the BACKLOG lines filed, and the proposed message for
> anything uncommitted.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The closed items, moved VERBATIM from `docs/BACKLOG.md`, ticked, with what closed each after it.

- [x] ⛔ U0 to U6 (Small; owner: D1 to D7, its §5): Undo takes back a widget newly made on a slide, a panel or the desktop, in the order made with the marks; a first part of "Undo in the other apps" below
  Filed under this plan's own section. CLOSED 2026-12-24 by U1 to U5 as committed above; D1 to D7 ruled as recommended.
- [x] **A turned icon binned while selected may keep its selected look** — the per-cycle look that clears it skips an icon off the screen, whose island keeps its own picture (`WorldWdgt._updateEditorSelectionOverlay`); the ring beside it had that fault, fixed (plan, "As built"); read, not demonstrated — low.
  Filed under this plan's residue. CLOSED 2026-12-24, on the owner's word: reproduced by
  `SystemTest_macroATurnedIconComesBackUnselected` (an undo of a turned, selected icon, then its redo) and fixed as the
  ring was: a previous icon not destroyed is told, on the screen or off it.
- [x] **A driver self-test judges the machine's load** — `headless-driver-selftest.js`'s slow but advancing run moves every 80 ms under a 150 ms bound, so one starved gap reads as stuck and fails a `static` leg (plan, "As built"); a clock the case drives would judge the rule — low.
  Filed under this plan's residue. CLOSED 2026-12-24, on the owner's word: the two cases of `finishedWithin` run on a
  clock of their own (`onItsOwnClock`), so each is judged at exact times; the driver and its rule are unchanged.
