# Undo takes back a move and a resize within one surface

> **ARCHIVED 2026-12-24 — COMPLETE, final gauntlet 34/34 (57 min).** U0 to U4 in one session on Opus, 2026-12-24:
> this plan committed (Fizzygum `523c5728`), U1 (`12689cf0`, tests `003336c0b6`), U2 (`c111ab7d`, `841c254625`), U3
> (`0f5feb1b`, `5e8cdae2ca`), then this close. D1 to D10 as recommended. The living rules are
> `docs/architecture/paint.md` §3, `toolbars.md` §5.4 and `input-and-gestures.md`; the open items are BACKLOG lines
> under this plan. What the plan did not foresee is under "As built", after §12.

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-24 on Fizzygum `56da9803` and Fizzygum-tests `5c9bd1ba82` (three clean
repositories, the build fresh). No source, test or gate was changed to write it: every
behaviour it claims was measured on a prototype that patches the running page, kept beside
this file in `prototype/` with its transcripts in `prototype/results/`.

**RULED 2026-12-24: the owner took every recommendation of §7, rows D1 to D10.** The plan is
written on those rulings. The choice not taken stays in each row of §7 as the record of what
was declined and why; none of it is built.

**MANDATE.** Remove the limit, do not soften it: after a person moves, resizes or turns a
widget that stays on its surface, Undo puts that widget back, and Redo moves it again, in
one order with the widgets made there. One history per surface, one order, one resolver:
the mechanism the last arc built, given a second kind of step. Nothing is built for a move
between two surfaces, a delete, or a container that arranges what it holds; §4.10 and §12
say what a person meets there. One case where the step is recorded and the keys do not
reach it is measured and named, not hidden: a dragged widget that is itself a surface
holding steps (§4.11; filed). A dragged text box that holds typing was a second; row D10's
ruling removes it.

Every claim below is marked **MEASURED** (a run named in Appendix A), **READ** (in the
source, by the method named) or **UNVERIFIED** (neither: the unit that depends on it proves
it first).

---

## 0. Orientation

### 0.1 The project, in ten lines

Fizzygum is a CoffeeScript GUI framework: a desktop of windows and widgets drawn on one
`<canvas>`. The workspace `/Users/davidedellacasa/code/Fizzygum-all/` holds three sibling
git repositories: `Fizzygum/` (the source, the build, these docs), `Fizzygum-tests/` (the
SystemTests and their harness) and `Fizzygum-builds/` (generated, never edited). Every class
is a global, one per file, compiled in the browser; there is no module system. All work goes
through the wrapper `/Users/davidedellacasa/code/Fizzygum-all/fg` (always by that absolute
path): `fg status` to orient, `fg presuite` (~5 min) to close a commit, `fg gauntlet`
(~50 min) to close the arc. Read `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and
`Fizzygum-tests/CLAUDE.md` before anything else: their rules bind this plan.

### 0.2 The arc this follows

`docs/archive/undo-of-made-widgets/undo-of-made-widgets-plan.md` (closed 2026-12-24) made a
slide's page, a plain panel and the desktop undo what a person newly MAKES on them. Its
class is `SurfaceHistory`; the surface is told by `PanelWdgt.noteWidgetMadeOnMe`; one
resolver, `WorldWdgt.undoSubject`, says what Cmd+Z and the Undo cell act on. Its §4.7 states
the limit this plan removes: *a move is no step*.

### 0.3 What a person sees today (MEASURED, `results/scenarios1-baseline.txt`)

On a slide, two rectangles R1 then R2 are dragged out of the toolbar. R1 is dragged across
the page. Cmd+Z: **R2 goes to the bin**, the other rectangle, the newest one made. R1 stays
where it was dragged. The same on the desktop: move a window by its bar with a loose shape
selected, press Cmd+Z, and the shape goes to the bin (`results/scenarios4-baseline.txt`).

### 0.4 Eight reframes (each is where a first reading goes wrong)

1. **A step keeps what its gesture CHANGED, never the whole place.** A place has four
   aspects: where, size, turn, order. A drag changes where (and on a page the order); a
   resize handle changes size. A step that kept the whole place would, undone, also put back
   every aspect something ELSE changed since. MEASURED (`scenarios6-whole.txt` against
   `scenarios6-changed.txt`): a pencil mark is moved, then its pen made thicker by a size
   dot (no step, its box grows), then Cmd+Z. Whole place: the mark is squeezed back into its
   old box at the new pen (161 by 108). Changed aspects: it goes back to its place and keeps
   its new size (169 by 116).
2. **On a slide's page, pixels are not the place.** A page scales what it holds: each child
   carries a record of its box as four fractions of the page (`StretchLayoutSpec`), and the
   page grants boxes from the records. A step that kept pixels puts the widget at the wrong
   place once the window was resized (MEASURED, `scenarios2-pixels.txt`: 97@81 on a page
   that grew from 628 to 888 wide, where the record says 137@115), and leaves a record
   re-derived from those pixels, so it drifts again at the next resize. The step keeps the
   record's fractions, and the put-back writes them.
3. **Today's Redo of a made widget already has that fault.** MEASURED
   (`scenarios2-made.txt`): make a rectangle, Cmd+Z, resize the window, Shift+Cmd+Z: it
   comes back at its old pixel offset and old pixel size on the bigger page. The put-back
   this plan builds fixes it as a by-product (`scenarios2-made-proto.txt`: 137@116,
   283 by 187, its record exactly as first taken).
4. **Where a widget stood must be read BEFORE the lift resolves what the hand carries.** A
   part of a turned holder is picked OUT into a fresh, parentless island by
   `Widget._resolvePickUpFigure`; after it, nothing says which surface the widget stood on.
   (The closed plan's §10 records the same trap for "is it new".)
5. **A place read at event time must not depend on what the cycle has settled.** A handle's
   writes are deferred (`_setExtentDeferredSettle`), and its target's record is re-taken
   only after the flush (`world.pendingFractionalReRecords`). The suite drains several
   events per frame at `speed=fastest`, so a read of applied geometry at the drag's end sees
   a different thing under load. A place is therefore read as *desired, else applied*, and a
   record about to be re-taken is derived from that box (§4.3). The same holds for the
   write: an undo in the very frame of the drag it undoes meets a write still waiting, and
   must supersede it (§4.4; MEASURED both ways, `scenarios9-*.txt`).
6. **A press raises on the desktop; a drop raises on a page.** `bringToForeground` raises
   the FOCUS ROOT, the top-level widget under the world, at every primary press. So a
   widget on the desktop is already in front when the drag begins, and its order is no part
   of the step. A widget on a page is raised by the drop, which re-adds it as the last
   child: there the order IS part of the step, and the undo puts it back behind what it
   stood behind (MEASURED, `scenarios8-order-in.txt`, by the colour of a pixel both cover).
7. **All four method ceilings are full, not two.** MEASURED 2026-12-24
   (`node buildSystem/check-complexity-ratchets.js`): `Widget` 423 of 423, `WorldWdgt` 163
   of 163, `ActivePointerWdgt` 97 of 97, `FrameWdgt` 194 of 194. The design adds ONE method
   to one of them (`ActivePointerWdgt.noteAboutToLift`, §4.5), a dated raise; everything
   else lives in `SurfaceHistory`, `PanelWdgt`, `StretchLayoutSpec`, `TreeNode` and
   `HandleWdgt`, which have no ceiling.

8. **The keys ask the selected widget before its surface, and a drop selects what it
   drops.** `WorldWdgt.undoSubject` answers the focus where the focus keeps a step of its
   own, and a text box that was ever typed in keeps its letters. So after a person drags
   such a text box, Cmd+Z takes back a LETTER, not the move, though the page recorded the
   move (MEASURED, `scenarios10-text-focus-first.txt`; today's product answers the keys the
   same way, `scenarios10-text-baseline.txt`). A recorded step the keys do not reach is not
   the mandate met. Row D10, as ruled, asks the surface first (§4.11), and the box goes
   back. **A widget that is itself a surface with steps has the same fault, and that order
   does not remove it**: a plain panel standing on a page, a
   rectangle made on it, the panel dragged; Cmd+Z sends the rectangle to the bin and the
   panel stays where it was dragged (MEASURED, `scenarios11-panel-*.txt`, the same under
   today's product and both orders of the resolver). A selected panel is its own surface, so the keys
   are its; a drawing with paint steps answers the same way (READ: the climb of
   `Widget.surfaceTakingMarksOnMe` ends at it). Only one order across histories removes
   that (§4.11, the fuller fix).

### 0.5 Vocabulary (used the same way throughout)

- **Surface**: a `PanelWdgt` that takes marks and keeps them as widgets
  (`takesMarks() and not keepsMarksAsPaint()`): a slide's page in edit mode
  (`StretchablePanelWdgt`), a plain panel, the desktop (`WorldWdgt`, a `PanelWdgt` through
  `IconGridPanelWdgt`). A drawing (`StretchableCanvasWdgt`) keeps marks as paint and has
  its own history; it is no surface here.
- **Figure**: what stands among the surface's children for a widget: the widget itself, or
  the island that turns it (`Widget._enclosingIslandFigure`). **Stands on**: alive, and
  `_parentThroughIslands()` is the surface.
- **Place**: where a widget stands on a surface, as the surface keeps it (§4.2).
- **Step**: one entry of a surface's history: a widget MADE there, or a widget PLACED again
  there (moved, resized, turned).

---

## 0.5 Cold-execution protocol

1. Read the three CLAUDE.md files, then this plan whole, then the closed plan's §4 and
   "As built" (`docs/archive/undo-of-made-widgets/undo-of-made-widgets-plan.md`), then
   `docs/architecture/paint.md` §3 ("THE UNDO OF WHAT IS MADE ON A SURFACE"),
   `docs/architecture/toolbars.md` §5.4 and `docs/architecture/layout.md` §4.2 (the layout
   spec family).
2. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. Expect three clean
   repositories at or after the two revisions above. If the source has moved, re-read every
   method this plan names before trusting a quoted body: **names are the authority, line
   numbers drift**.
3. §7's rows are all ruled (2026-12-24, each as recommended): build the first option of
   each and nothing of the other. A question §7 does not answer is the owner's: stop and
   ask; do not pick.
4. Replay the prototype's first scenario to see the behaviour you are about to build
   (Appendix A says how). It needs a fresh dev build and no source change.
5. Execute the units of §8 in order. One unit is one commit in each repository it touches.
   A unit closes on a green `fg presuite`, run in the background with its log, never piped.
   Ask the owner before every commit (present the summary and the message, wait) and before
   every push. `git commit -F <file>`; never `git stash`.
6. LOOK at every new or changed picture, a passing test's too (`fg diffpage <test>`, or the
   reference PNG itself for a new test). The last arc found a fault this way that no
   assertion asked about.
7. Stop and report, without a third attempt, when two fix shapes for the same fault have
   failed: the model is wrong, not the fix.

---

## 1. The mechanism today (exact state; grep each name fresh)

### 1.1 The history: `src/SurfaceHistory.coffee` (core, 103 lines)

Two lists of WIDGETS, not steps: `undoWidgets` (the oldest first) and `redoWidgets`, each
entry `{widget, offset}`, the widget's top left from the surface's at its undo. Cap
`@MAXIMUM_WIDGETS: 100`. `canUndo(surface)`: some widget of the undo list still STANDS
(`_stands`: alive and `_parentThroughIslands() is surface`). `canRedo()`: some widget of the
redo list still RESTS (`_rests`: alive and held by the bin or the shelf). `record(aWdgt)`
drops the destroyed, clears the redo list, pushes, trims. `forget(aWdgt)` removes it from
both. `takeForUndo(surface)` and `takeForRedo()` move the newest applicable entry across
and answer it; an entry passed over that is alive stays where it is. `remembers(aWdgt)`.

### 1.2 The surface: `src/basic-widgets/PanelWdgt.coffee`, section `#: undo`

Field `_surfaceHistory`, in `@serializationTransients` and `@copyTransients`. Public
`canUndo`, `canRedo`, `undo`, `redo`, each marked `# scripting API`; `undo` and `redo` are
`@_settleLayoutsAfter => @_undoNoSettle()` and its twin. `_undoNoSettle` takes the widget,
closes it to the bin (`_closeNoSettle`) and makes the surface the editor focus if the widget
held it. `_redoNoSettle` is:

```coffee
    taken = @_surfaceHistory.takeForRedo()
    figure = taken.widget._enclosingIslandFigure()
    topLeft = @position().add taken.offset
    figure._applyMoveTo topLeft
    @_addNoSettle figure
    figure._moveToNoSettle topLeft
```

`noteWidgetMadeOnMe(aWdgt)` records, guarded by
`return unless @takesMarks() and not @keepsMarksAsPaint()`. `_reactToChildRemoved` forgets a
child that leaves DESTROYED. `StretchableCanvasWdgt` (a drawing) overrides `canUndo`,
`canRedo` and the two cores for its own history and is not touched by this plan.

### 1.3 The hand: `src/ActivePointerWdgt.coffee`

- `liftAsADragLifts(aWdgt, displacement)`: a template is copied and grabbed; otherwise
  `switched = aWdgt.grabbedWidgetSwitcheroo()` (undefined ends the lift),
  `figure = switched._resolvePickUpFigure()`,
  `@grab figure, displacement, (switched isnt aWdgt)`. The one lift of a drag, by gesture
  (`determineGrabs`) and by script (`MacroToolkit`, script mode).
- `grab(aWdgt, …, origin)`: on a first grab sets `@grabOrigin = origin ? aWdgt.situation()`
  and `@carryingANewWidget = not aWdgt._dropPolicyProxy().parent?`. A second `grab` while
  carrying (the re-centre in `determineGrabs`) changes neither.
- `drop(forcedTarget)`: names `newWidget` if `@carryingANewWidget`, clears both facts, hands
  the figure to the target (`_takeInAsDropped`), makes it the focus
  (`_focusAsAClickOnNoSettle`), runs the two drop reactions in one settle, then tells:
  `newWidget._parentThroughIslands()?.noteWidgetMadeOnMe? newWidget`.
- `_forgetGestureBookkeepingNoSettle` clears `grabOrigin` and `carryingANewWidget` at a world
  teardown. `processPointerCancel` forces `@drop world` on a carried widget and calls
  `endOfNonFloatDrag` on a dragged handle.
- `Widget.pickUpMenuAction` (the menu's "Pick up") is `@_resolvePickUpFigure().pickUp()`,
  and `pickUp` is `world.hand.grab @` plus a centring move. `pickUp` is also what programs
  call (`WorldWdgt.create`, `Widget.duplicateAndPickItUp`, a macro).

### 1.4 The handles: `src/HandleWdgt.coffee`, `src/FrameGripWdgt.coffee`

One class, five types: `resizeBothDimensionsHandle`, `moveHandle`,
`resizeHorizontalHandle`, `resizeVerticalHandle`, `rotateHandle`. A person reaches the
halo's five through the "Resize/move…" row of a widget's context menu
(`Widget.showResizeAndMoveHandlesAndLayoutAdjusters`).
`FrameGripWdgt extends HandleWdgt` is a window's corner grip. `pressBegan` raises the
target's focus root and, for a rotation, notes the reference angle. `nonFloatDragging`
writes the target by DEFERRED setters (`_setExtentDeferredSettle`, `_moveToDeferredSettle`,
`_setWidthDeferredSettle`, `_setHeightDeferredSettle`; a rotation through
`rotationHalo_apply`). `endOfNonFloatDrag`, reached by every drag, an aborted one included
(and by no press that never dragged), is
`world.pendingFractionalReRecords.add @target if @target?`.

The script twin, `MacroToolkit._dragHandleByScript` (`src/macros/MacroToolkit.coffee`),
does NOT run `pressBegan` or `nonFloatDragging`: it calls `target.bringToForeground()`,
then `change target` (the target's PUBLIC setters), then `handle.endOfNonFloatDrag()`. A
rotation keeps its gesture in script mode. So anything the handle must do at the START of a
drag needs a public method that both paths call (§4.5).

### 1.5 How a surface keeps a place

- **The record.** `StretchLayoutSpec` (`src/StretchLayoutSpec.coffee`): `leftFraction`,
  `topFraction`, `rightFraction`, `bottomFraction`, `wasPositionedSlightlyOutsidePanel`,
  `provisional`; `recordFor(fig, provisional)` derives them from the figure's box;
  `grantedBoundsWithin(holderBounds)` gives the integer box, each edge rounded alone. Its
  header: a record is written only at the framework's record moments, never by feature code.
- **Who keeps one**: a holder that answers `consumesFractionalGeometryOf(child)` true. Two
  do. `StretchablePanelWdgt` (a slide's page): its `_reLayout` grants every consumed child
  its WHOLE box from its record and clears the child's pending desires. `WorldWdgt` (the
  desktop): position only, and only at a browser resize
  (`_reLayoutDesktop` through `Widget._moveInDesktopToFractionalPosition`: along an axis
  only where its fraction is positive); desktop icons, the hand and layout-inert chrome are
  not consumed. A plain `PanelWdgt` keeps none.
- **When a record is taken.** At an add, the figure is queued
  (`world.pendingFractionalBookkeepingSeeds`) and the cycle's fill drain records it, never
  overwriting a recorded spec. A handle's drag and a public geometry setter queue a
  RE-record (`world.pendingFractionalReRecords`), drained after the flush.
- **A turn.** A turned widget is the sole content of an island
  (`TrackingTransformFrameWdgt`); the island is the figure, carries the record, and keeps
  its content's box. `Widget.rotationDegrees()` reads the turn;
  `_setRotationDegreesNoSettle` writes it (to 0, the island goes).
- **The order.** `TreeNode.moveAsLastChild` (splice, push,
  `@parent._reactToChildMovedToFront? @`; the caller marks the damage).
  `Widget.bringToForeground` raises the focus root and invalidates it under a
  `# cross-invalidation-sanctioned:` marker. No verb moves a child to a given place among
  its siblings; `_addNoSettle(aWdgt, atIndex: n)` only adds there.

### 1.6 What an undo acts on: `WorldWdgt.undoSubject(hostWindow)`

The live caret while a text is edited; else the editable editor focus if it answers the
protocol with something to undo or redo; else `focus.surfaceTakingMarksOnMe()`; else the
focus. The Undo and Redo cells and the keys ask it. Once per cycle
`WorldWdgt._keepEditingOnScreenNoSettle` asks the subject `canUndo()` and `canRedo()`,
outside any catch, to tell the toolbars when an answer flips. **So both must stay cheap and
must never throw** (an open BACKLOG line records what a throw there does: the world
freezes).

### 1.7 Ceilings and gates this plan meets

- Method counts (`buildSystem/check-complexity-ratchets.js`, `METHOD_CEILINGS`): all four
  held classes are at their ceiling (§0.4, 7). A raise is made in the same change with a
  dated reason beside the number.
- Cognitive complexity, same file: no function above 15 unless recorded. None of the
  functions this plan edits has a record, so each must stay at 15 or under. MEASURED
  (`fg cc src/ActivePointerWdgt.coffee`): **`drop` scores 14**, `grab` 5. The design adds no
  branch to `drop` (§4.5, B.5).
- Sanctioned settling calls (`buildSystem/check-layering.js`,
  `SETTLING_CALL_MARKER_CEILING = 38`, 38 used): the design adds none.
- Invalidation receivers (`buildSystem/check-invalidation-receivers.js`): a line that
  invalidates ANOTHER widget needs `# cross-invalidation-sanctioned: <reason>`; the
  structural dispatchers are a named case. The design adds one such line (§4.4).
- Call separation (`buildSystem/check-call-separation.js`): a public method only its own
  class calls must be `_`-tier; a private method must not self-call a public settling one.

---

## 2. Every way a person moves or resizes a widget (each READ in the code)

"Step" is what this plan builds. "No step" rows say what Cmd+Z does right after: it takes
back the newest step of the undo subject, as today.

| # | Gesture or menu row | Read in | Becomes |
|---|---|---|---|
| 1 | Drag a widget by its body, dropped on the surface it stood on | `ActivePointerWdgt.determineGrabs` → `liftAsADragLifts` → `drop` | **Step** (where; on a page also order) |
| 2 | The same drag, dropped on another surface, a window, a folder, the bin | same | No step (§4.10) |
| 3 | Context menu "Pick up", then a click to put it down | `Widget.pickUpMenuAction` → `pickUp` → `drop` | **Step** if it lands on the surface it stood on |
| 4 | Halo handles: move, resize both, resize width, resize height ("Resize/move…") | `HandleWdgt.nonFloatDragging` | **Step** (where or size) |
| 5 | Halo handle: rotate | `HandleWdgt.nonFloatDragging` → `rotationHalo_apply` | **Step** (turn), row D3 |
| 6 | A window dragged by its title strip (the bar hands the drag to its window: `grabsToParentWhenDragged`) | `FrameBarWdgt` → `liftAsADragLifts` | Row D1: no step for a top-level window; a step for a window nested on a page |
| 7 | A window's corner grip | `FrameGripWdgt` (a `HandleWdgt`) | Row D1, as 6 |
| 8 | A desktop icon dragged within the desktop | as 1 | **Step** (where), row D2 |
| 9 | Collapse and uncollapse a window (bar button, a tap on a collapsed bar) | `Widget.collapse` / `unCollapse`, `FrameGripWdgt.activated` | No step |
| 10 | Dock, float, make a toolbar; "Attach…"; "Move all inside" | `FrameWdgt` and `Widget` menu rows | No step (the widget changes holder or its spec owns its place) |
| 11 | Layout rows: "Desired size…", "Max size…", the "Cross: …" rows, a stack's "Base width…", "Elasticity…"; "Edit layout" | menu rows of the layout specs | No step (a knob of an arranging container, out of scope) |
| 12 | "Canvas size…" of a drawing | `StretchableCanvasWdgt` | No step (the drawing's own history) |
| 13 | Dividers and adjusters: a stack adjuster, the inspector's divider, a split grip | `LayoutChromeWdgt`, `InspectorDividerWdgt`, `SplitGripWdgt` (each its own `endOfNonFloatDrag`) | No step (they reproportion an arranging container) |
| 14 | A size dot on a kept mark | `MarkWdgt.setPenSizeAtStep` | No step, row D8 |
| 15 | Typing in a text box whose box follows its letters; font size; soft wrap | `TextWdgt._followMyLettersNoSettle` | No step of the surface (the text's own history undoes the typing) |
| 16 | A wire into a "width" or "height" pin | `Widget._applyWidth` / `_applyHeight` through the dataflow | No step, and not recorded by a page (§6, Q7) |
| 17 | A launcher re-placing its open window; "Fit whole page"; a browser resize | programs and the desktop's reflow | No step (not a person's move of that widget) |
| 18 | A press that raises a widget | `Widget.bringToForeground` | No step |
| 19 | Close, Delete, "Move to trash", a drop on the bin or a folder | `Widget.close` and the filing paths | No step (a delete as a step is the survey's step 2, later) |

There is no keyboard nudge, no pinch and no prompt that moves, sizes, scales or turns a
free widget (READ: a sweep of every `addMenuItem` row naming a geometry verb, and of the
key handlers of `WorldWdgt` and `ActivePointerWdgt`).

---

## 3. Why it is shaped this way

- **The history holds widgets because its first job was marks.** `MarkHistory` kept the
  marks a paint tool laid on a slide; the last arc widened it to every widget a person
  makes and renamed it. A made widget needs no "before": undone, it goes to the bin, which
  keeps the widget whole. A move has a before, so the entry must become a step.
- **The redo restores an offset because that was enough for a mark just undone.** Nothing
  could resize the page between an undo and its redo in the cases that arc looked at; §0.4
  (3) is the case it missed.
- **The hand tells after the reactions** so the surface hears of a widget that already
  stands where it will stay. The same moment serves a placed step.
- **A handle re-records after the flush** because its writes are deferred: only the settled
  box is the gesture's outcome. That is why the step cannot simply read the record at the
  drag's end (§0.4, 5).
- **The undo subject is the surface under the selection**, never the selected widget's
  holder chain in general: the closed plan's §10 rejects the climb to the first holder
  that answers. This plan keeps the resolver untouched.

---

## 4. The design

Names are those of row D7, as ruled. The code of every new member is in Appendix B,
whole; this section says what each piece is for.

### 4.1 A step

A surface's history holds STEPS, in the order taken. A step is a plain record
`{widget, made, kept}`:

- `made: true`: the widget was newly made on the surface (today's entry).
- `made: false`: the widget was PLACED again on the surface: moved, resized or turned by the
  hand or by a handle, while it stayed on that surface.
- `kept` is **what the step's next undo or redo puts back**, a record `{place, aspects}`:
  a place (§4.2) and the names of the aspects of it that count.

| The step is | in the undo list, `kept` is | in the redo list, `kept` is |
|---|---|---|
| made | undefined (an undo sends the widget to the bin) | the whole place it stood at when undone, all four aspects |
| placed | the place BEFORE the gesture, in the aspects the gesture changed | the place the undo found, in the same aspects |

So the undo and the redo of a placed step are ONE act: read where the widget stands in the
step's aspects, put back what the step keeps, keep what was read. No step is a class: a
plain record, as today's `{widget, offset}` is (a new core class would move the code
browser's core list pictures for nothing).

`SurfaceHistory` keeps its shape: two lists (`undoSteps`, `redoSteps`), the cap
(`MAXIMUM_STEPS`, 100, now counting moves too: row D7), linear (a step recorded drops every
step kept for redo), the destroyed dropped when met, a step passed over kept where it is.
What is applicable:

- to UNDO: a step whose widget STANDS on the surface (both kinds; today's `_stands`);
- to REDO: a made step whose widget RESTS in the bin or on the shelf (today's `_rests`); a
  placed step whose widget STANDS on the surface. So `canRedo` and `takeForRedo` take the
  surface, as `canUndo` and `takeForUndo` already do.

### 4.2 A place: four aspects

`PanelWdgt.placeOf(aWdgt)` answers where a widget stands on a panel, as the panel keeps it.
Any panel answers it (the undo and the redo ask it too, whatever mode the surface is in);
whether the panel keeps STEPS is asked where a step is recorded (`noteWidgetPlacedOnMe`,
guarded as `noteWidgetMadeOnMe` is):

| Aspect | Fields of the place | What it is |
|---|---|---|
| `where` | `offset`; `edges.left`, `edges.top` | the figure's top left from the surface's, in pixels, and as the record's fractions where the surface keeps a record of it |
| `size` | `extent`, `inner`; the spans of `edges` | the figure's extent; the widget's own extent (the same unless an island turns it, where the resize is written to the widget and the island follows); the record's width and height fractions |
| `turn` | `degrees` | `aWdgt.rotationDegrees()` |
| `order` | `behind` | the sibling standing right behind the figure among the surface's children, undefined at the very back |

`edges` is `{left, top, right, bottom}`, undefined where the surface keeps no record of that
figure (a plain panel; a desktop icon).

A gesture's step keeps the aspects in which the place before it and the place after it
DIFFER. None differs: no step (row D5). This is what makes a drag back to the very place,
a handle press with no travel and a resize handle pushed against a widget's least size
record nothing (MEASURED: `scenarios1-proto.txt` step 15, `scenarios3-turn-in.txt` step 9,
`scenarios7-least.txt` steps 2 and 3).

### 4.3 Reading a place (the determinism rule)

A place is read at event time: at a lift, at a drop, at a handle drag's first sample and at
its end. Two rules make the read a function of the events so far, whatever the cycle has
settled:

1. **The box is desired, else applied**: `figure.desiredPosition ? figure.position()` and
   `figure.desiredExtent ? figure.extent()` (the house's own idiom, e.g. `Widget.pickUp`).
2. **The record is the one that STANDS, read as it is**, never re-derived from the box it
   granted (that drifts: `WorldWdgt._drainPendingFractionalBookkeepingSeeds`' comment). But
   where none stands yet (a provisional spec, or none: the fill drain has not run), or one
   is about to be re-taken (the widget or its figure is in
   `world.pendingFractionalReRecords`, or a desire waits), the record is DERIVED from the
   box of rule 1 in the surface's box: exactly what the next drain will take.

MEASURED: with this rule every handle scenario records and restores exact boxes and exact
records (`scenarios3-turn-in.txt`: each "it now stands … derived" line is read at the
drag's end, before the flush).

### 4.4 Putting a place back

`PanelWdgt._putBackAtNoSettle(aWdgt, place, aspects)`, inside the undo's or the redo's own
settle. Only the named aspects are written; every other aspect stays as it stands.

1. **turn**: `aWdgt._setRotationDegreesNoSettle place.degrees` if it differs. The figure is
   read again after it (an island comes or goes with a turn).
2. **where and size**: the box asked is the kept offset or extent where the aspect is
   named, the current one otherwise. Under an island a kept size is first written to the
   widget itself (`_setExtentNoSettle place.inner`).
   - Where the surface keeps a record of the figure (the current place and the kept place
     both carry `edges`): the record is stated again through `StretchLayoutSpec.restate`,
     the kept near edges where `where` is named and the kept spans (right minus left,
     bottom minus top) where `size` is, the current ones for the rest, and the kept record
     whole, untouched by arithmetic, where both are named. The box is then the one THE
     SURFACE grants from that record at its size now (`_boxMyRecordGrants`): a page grants
     the whole box (`spec.grantedBoundsWithin @bounds`); the desktop moves to the recorded
     place and never sizes, along an axis only where its fraction is positive (its own
     reflow's rule).
   - Elsewhere: the pixel box (and where the surface keeps a record now but the kept place
     has none, a re-record is asked for, as after a handle's drag).
   - Then `figure._setBoundsNoSettle box`. A record written first means a re-lay of the
     surface during the settle grants the same box, so the two cannot disagree.
   - **The put-back supersedes what a gesture left waiting.** The non-settling geometry
     cores compare with the APPLIED box (`Widget._setBoundsNoSettle`: "unless
     `@extent().equals newExtent`"). When an undo runs in the frame of the drag it undoes,
     nothing has flushed: the applied box is still the one before the drag, equal to the
     kept one, so the core writes nothing and the drag's waiting write wins at the flush;
     the post-flush re-record then overwrites the restored record. MEASURED
     (`scenarios9-same-frame-not-superseded.txt`): the undo does nothing and still consumes
     its step. So the put-back first drops the figure's waiting writes (`desiredPosition`,
     `desiredExtent`), as a holder does where it grants a child's box
     (`StretchablePanelWdgt._reLayout`), and takes the widget out of
     `world.pendingFractionalReRecords`. MEASURED with it (`scenarios9-same-frame.txt`):
     the first box and the first record, exactly.
3. **order**: `figure.moveToStandInFrontOf place.behind`, a new `TreeNode` verb (the tree
   has `moveAsLastChild` and no verb for any other place). It answers false, and nothing
   moves, where the figure stands there already or where the kept sibling is no child of
   the surface any more. Where it moved, the surface marks the figure's damage on one line
   under `# cross-invalidation-sanctioned:` (the z-order dispatcher's shape, as in
   `Widget.bringToForeground`).

The surface is NOT invalidated as a whole. A page re-laid for the put-back would grant
every child from its record, and that moves more than the step.

A made step's redo becomes: re-add the figure as today, then put back its whole kept place
(all four aspects). That is the fix of §0.4 (3), and it brings the widget back at its depth
instead of in front (row D4).

### 4.5 The two tellers

Both use the same pair, class-side on `SurfaceHistory` (the one place both ask; no method
is added to `Widget` for it):

- `SurfaceHistory.standingOf(aWdgt)` → `{surface, widget, place}` or undefined: the widget
  proper (`_dropPolicyProxy()`), the surface it stands on (`_parentThroughIslands()`), its
  place there (`surface.placeOf? widget`).
- `SurfaceHistory.notePlacedAgain(stood)`: if `stood` is given, its widget is alive and
  still stands on `stood.surface`, tell that surface:
  `stood.surface.noteWidgetPlacedOnMe stood.widget, stood.place`.

`PanelWdgt.noteWidgetPlacedOnMe(aWdgt, placeBefore)` reads the place now, finds the aspects
that differ, and records a placed step unless none does. It is a notification with no
structural effect: it reads and records (the capstone audit fails a notification that
grows one).

**The hand.** One field, `liftedFrom`, beside `grabOrigin` and `carryingANewWidget`.

- A person's lift says so BEFORE the figure is resolved (§0.4, 4), through one new public
  method, `ActivePointerWdgt.noteAboutToLift(aWdgt)`
  (`@liftedFrom = SurfaceHistory.standingOf aWdgt`, unless the hand already carries
  something). Two callers: `liftAsADragLifts` (its non-template arm, with `switched`) and
  `Widget.pickUpMenuAction` (with itself). A program's `pickUp` says nothing, so a
  program's move is no step.
- `grab`, on a first grab, keeps `liftedFrom` only if it is of the very widget grabbed.
- `drop` reads and clears it, and after the reactions' settle and the made tell, calls
  `SurfaceHistory.notePlacedAgain`. A widget that left for another surface, was filed, or
  died in the drop fails the "still stands on it" test: no step. Every test is inside
  `notePlacedAgain`: `drop` gains no branch (§1.7).
- `_forgetGestureBookkeepingNoSettle` clears it with the other two (the teardown's
  obligation A: a reference to what was just destroyed).

This is the plan's ONE method on a full class (97 → 98). The alternatives are worse shapes:
a field of the hand written from `Widget`, a fifth positional parameter of `grab` (a hole
at every call), or a side effect hidden inside `_resolvePickUpFigure` (which `Widget.embed`,
a program's nest, also calls).

**A handle.** Two fields (`_dragUnderWay`, `_targetStoodAtDragStart`) and one new public
method, `HandleWdgt.noteDragOfMyTargetBegins()`, which reads
`SurfaceHistory.standingOf @target`.

- `nonFloatDragging` calls it at the drag's FIRST sample (`unless @_dragUnderWay`), before
  any write. Not at the press: a press that never drags reaches no `endOfNonFloatDrag`, and
  would leave the handle naming a place, and through it a sibling, for as long as the
  handle lives (a window's grip lives as long as its window). The press's raise has
  happened by then, so the order read is the one the press left (§0.4, 6).
- `MacroToolkit._dragHandleByScript` calls it after `target.bringToForeground()` and before
  `change target`: the script twin of the first sample.
- `endOfNonFloatDrag` reads and clears both fields and calls
  `SurfaceHistory.notePlacedAgain`. It runs before the flush, which is why §4.3 matters.
- `FrameGripWdgt` needs no edit: its `nonFloatDragging` returns before `super` while a tap
  on a collapsed bar has not yet travelled, so the read happens at the first real sample.

### 4.6 The undo and the redo

`PanelWdgt._undoNoSettle`, after today's two refusals: take the step.

- made: keep the widget's whole place in the step (`kept = {place: @placeOf(widget),
  aspects: all four}`), then today's close to the bin and today's hand-over of the focus.
- placed: `now = @placeOf widget`; put back `step.kept`; then
  `step.kept = {place: now, aspects: <the same>}`.

`_redoNoSettle`: take the step (with the surface).

- made: re-add the figure as today (`_applyMoveTo` to the kept offset, `@_addNoSettle`),
  then `_putBackAtNoSettle` its whole kept place; `step.kept = undefined`.
- placed: the same swap as the undo.

### 4.7 The focus (Q5)

An undo or a redo of a placed step writes no focus. MEASURED (`scenarios1-proto.txt` steps
1 to 4, 11 to 16): the dragged widget is the focus after its drop (the drop's own rule),
stays the focus through the undo and the redo, and the undo subject stays the page. If the
person clicked elsewhere on the surface first, the focus stays there and the widget moves
back unselected (row D9). That the widget keeps the focus is also why the keys can miss the
step: a focus with a history of its own takes them (§0.4, 8; row D10).

### 4.8 Cost of the per-cycle questions

`canUndo` and `canRedo` stay one pass over at most 100 steps, each test two field reads and
one short climb (`_stands`) or two `holds` (`_rests`); no place is read, nothing is
allocated, nothing can throw on a live or a destroyed widget (the same calls as today,
MEASURED not to throw across the suite: Appendix A's census, no error line).

### 4.9 What stays exactly as it is

`WorldWdgt.undoSubject` (but for its order: row D10, §4.11), `_keepEditingOnScreenNoSettle`, the
Undo and Redo cells, the keys, `noteWidgetMadeOnMe` and its three other tellers,
`aStrokeIsOpenOnMe`, the drawing's own history, a text's own history, the bin, and every
public name of the protocol.

### 4.10 After a move between two surfaces (not built; what a person meets)

MEASURED (`scenarios5-left-proto.txt`; the outcome a person sees is the same as today's,
`scenarios5-left-baseline.txt`):

- R1 is dragged from a page out to the desktop. No step is recorded anywhere. The focus is
  R1, now on the desktop, so the undo subject is the DESKTOP. Cmd+Z right after takes back
  the desktop's newest step. With none, nothing happens (steps 1 to 3). With one, the
  widget made on the desktop last goes to the bin, or (this plan) the widget moved on it
  last goes back: **today's surprise remains here.**
- A click on the page, then Cmd+Z: the page's newest step whose widget still stands on it
  is taken back. R1's own steps on the page are passed over while it is away (step 5).
- R1 dragged back onto the page: no step. Its earlier steps on the page count again (the
  closed arc's rule: "stands again once moved back"). Cmd+Z right after takes the page's
  newest applicable step, which may be another widget's (step 8: R2 goes to the bin). A
  later undo reaches R1's old placed step and moves it to where it stood before that old
  move. Row D6 is whether to keep this.

The honest fix is a step that names two surfaces, and the survey's §1 leaves "who owns it"
to the owner. It is filed, not built (§12).

### 4.11 The resolver asks the surface first (row D10)

Today (§1.6) the focus is asked before the surface it stands on. The other order, an edit
of the one existing method and no new member:

```coffee
  undoSubject: (hostWindow) ->
    return @caret if @caret? and (!hostWindow? or hostWindow.contents?.isAncestorOf @caret.target)
    focus = @editableEditorFocus hostWindow
    return undefined  unless focus?
    surface = focus.surfaceTakingMarksOnMe()
    return surface  if surface?.undo? and (surface.canUndo() or surface.canRedo())
    return focus  if focus.undo? and (focus.canUndo() or focus.canRedo())
    return surface  if surface?.undo?
    focus if focus.undo?
```

Its comment's order becomes: the live caret; else the surface a mark drawn on the focus is
laid on, WHILE IT KEEPS A STEP to take back or put back; else the focus while it keeps one
(a text's typing with no caret live, where no surface under it has a step); else that
surface; else the focus. The rule a person meets: **inside a text the keys are the
text's; anywhere else on a surface they are the surface's, in its one order.**

MEASURED (`scenarios10-text-surface-first.txt`): a text box with typing to undo is dragged,
Cmd+Z puts it back with its letters whole; two more Cmd+Z do nothing (the page has only a
redo left, and stays the subject); opened for editing, Cmd+Z takes a letter. A drawing
selected is its own surface, and a text in a document stands on no surface that keeps
steps: both answer as today (READ: `Widget.surfaceTakingMarksOnMe`). A text WIDGET standing
on a drawing would give the keys to the drawing's paint steps first (READ; the paint tools
flatten what they make, so none stands there by a tool).

**This reverses a rule the closed arc chose and tests.** Its plan's §4.3 says "once it
holds typing, it is its own subject, as today", and claim (5) of
`SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget` states it: "a text on the
page holding typing, its edit ended, is what an undo acts on, though the page has a step
too". The new evidence is reframe 8: that rule was chosen when a text box's move was no
step, so nothing of the page's concerned the selected text; now the newest step of the page
can be the move of that very text. The closed plan's §10 does not reject this order (it
rejects a per-verb fall-through and a climb to the first holder that answers the protocol;
here one subject still answers both verbs). MEASURED on the whole suite (Appendix A, the
third run): with the surface asked first, that one test fails, at claim (5), and no other
test and no picture notices beyond the three the prototype already moves.

**What this order does not reach** (MEASURED for a plain panel with a widget made on it,
`scenarios11-panel-*.txt`; READ for a drawing with paint steps): a selected widget that
itself takes marks and holds steps is what the climb finds first, under today's order and
under this one. After such a widget is dragged on the page it stands on, Cmd+Z takes back ITS newest
step, and its move is undone only after a click on the bare page. Asking the surface a
focus STANDS ON instead would hide a nested panel's own history whenever the outer surface
holds any step: a person who clicks a panel to work in it and one who has just dragged it
have the same focus. The limit is filed (§12), not built around.

**The fuller fix is out of scope.** A text's typing, a nested surface's steps and the outer
surface's steps are separate histories; only one order across them (the survey's §1,
step 3; at its cheapest, a stamp saying which history recorded last) can undo "typed, then
moved, then typed" in the order it happened. D10 only chooses which of two histories the
keys reach while a text box is selected and not being edited.

What it costs a person: a text box SELECTED but not being edited no longer gives up its
letters to Cmd+Z while its surface has a step; they enter the text to undo typing. On the
desktop that includes a loose text box: the keys act on the desktop's steps, as they do
today with any other loose widget selected.

---

## 5. The argument

**Why this approach.** The last arc left one history per surface, one order and one
resolver. A move needs only what a history entry lacked: a before. Making the entry a step
with a `kept` part adds that without a second list, a second class or a second question to
the resolver; the tellers are the two moments that already exist (the hand's drop, which
already tells the surface of a made widget, and a handle drag's end, which already asks for
the re-record).

**Why now.** The made-widget undo closed on 2026-12-24, and its commonest follow-up
gesture, a drag, makes Cmd+Z delete something else. It is the first line of that arc's own
residue.

**Why it is small.** MEASURED on the whole suite, three times (Appendix A): of 666 tests,
three notice the prototype, all three by assertions that state today's limit in words
("dragged within it, has moved and is no step"), and no picture moves in any test. With
the surface asked first (row D10), a fourth notices, at the one claim that states the rule
it reverses.

**What is different from a naive version**, each found by measuring: the step keeps changed
aspects, not the place (§0.4, 1); the record's fractions, not pixels (2); the read is
before the resolve (4) and independent of the flush (5); the handle reads at the first
sample, not the press; the order is restored by the sibling behind, so a widget goes back
under what covered it.

---

## 6. The seven questions

**Q1. Are a window's move and resize on the desktop steps of the desktop? And desktop
icons?** Row D1 and row D2; the measurements:

- MEASURED (`scenarios4-proto-windows-in.txt`): built, a window's bar drag and grip drag
  record steps of the desktop and undo exactly. But Cmd+Z reaches them only while the undo
  subject is the desktop, which needs the focus on the bare desktop, a loose desktop widget
  or an icon. READ: a window's bar and grip are excluded from focus tracking
  (`excludedFromEditorFocusTracking`), and `WorldWdgt._setEditorFocusNoSettle` never selects
  a top-level window, so moving a window leaves the focus wherever it was, most often
  inside a window, whose own subject then takes the keys. So with windows in, Cmd+Z after
  moving a window sometimes moves it back and usually undoes something inside a window.
- MEASURED (`scenarios7-collapsed.txt`): a window resized by its grip, collapsed, then the
  resize undone: the step is consumed and nothing a person can see changes, then or after
  the window is expanded.
- MEASURED (census, Appendix A): with windows in, two more claims of one existing test
  fail, because moving a window now makes "the desktop can undo" true.
- MEASURED, windows out (`scenarios4-proto-windows-out.txt`): after a window is moved,
  Cmd+Z with a desktop focus takes back the desktop's newest step, as today.
- Icons, MEASURED (same files, steps 11 to 13): an icon's drag makes the icon the focus and
  the desktop the subject, so Cmd+Z right after puts it back; today the same keys send the
  newest widget made on the desktop to the bin. The desktop keeps no record of an icon, so
  the step keeps its pixel place.

**Q2. What does a step keep, so it survives a page rescale, a turned page, and a widget
that left, was binned or destroyed?**

- A rescale: the record's fractions (§4.2). MEASURED (`scenarios2-record.txt`): moved,
  the window resized from 700 by 520 to 960 by 700, Cmd+Z: the widget stands at the
  proportional place, its record exactly the first one; resized back, its first pixel box.
- A turned page: everything is kept in the surface's own plane (offsets from the surface's
  top left, the surface's record), so the turn of the window does not enter. MEASURED
  (`scenarios5-turned.txt`): on a window turned 20 degrees a drag and a handle resize are
  steps, undone and redone, also after the window is straightened in between. Picture
  looked at.
- A widget that left: its steps are passed over and kept (§4.10). Binned by the person
  (Close, Delete): passed over, since it no longer stands; its made step is not offered for
  redo either (a redo takes only what an UNDO took). Destroyed: dropped (MEASURED,
  `scenarios5-left-proto.txt` steps 10 to 17).
- The widget itself, never a copy or its pixels: the tree or the bin keeps it.

**Q3. Is a rotation by the handle in or out?** Row D3. MEASURED both ways
(`scenarios3-turn-in.txt`, `scenarios3-turn-out.txt`, steps 11 to 13). In: the step keeps
the turn alone; Cmd+Z straightens the widget (its island goes), Shift+Cmd+Z turns it again.
Out: the rotation records nothing, and Cmd+Z right after it takes back the PREVIOUS step
(there, an earlier move: the widget jumps while staying turned).

**Q4. What is one step?** One finished gesture that changed something.

- A drag back to the same place within one stroke: no step (MEASURED, §4.2).
- Two drags in a row: two steps, undone one at a time (`scenarios1-proto.txt` steps 11
  to 14).
- A handle press that does not travel: no step. A handle dragged away and nearly back
  records the small difference (step 10 there: 10 pixels).
- An aborted drag. READ, not run: `processPointerCancel` forces `drop world` on a carried
  widget, so a widget lifted from a page leaves it (no step), and one lifted from the
  desktop lands where it was let go (a step if it moved); a cancelled handle drag reaches
  `endOfNonFloatDrag` and is a step if it changed anything. **UNVERIFIED** by a run: no
  headless driver here sends a pointer cancel; unit U3 states it as a claim only if the
  toolkit has a cancel verb, and otherwise files it.
- Coalescing of several drags into one step: none. Nothing in the house coalesces by time
  (a rule against wall clocks in input code).

**Q5. What holds the focus after an undo or redo of a move?** The widget keeps it if it
had it (§4.7, MEASURED). Row D9 records the alternative.

**Q6. A move that also raises a widget: does the undo restore the order?** Row D4; built,
MEASURED (`scenarios8-order-in.txt`): a blue rectangle half under a red one is dragged (it
comes to the front), Cmd+Z: it is back in place AND under the red one (the pixel both cover
shows red); with the order left out (`scenarios8-order-out.txt`) it is back in place but
over the red one, a picture the person never had. On the desktop the order is no part of
the step (§0.4, 6).

**Q7. A resized mark, a text box that follows its letters, a wired widget.** MEASURED
(`scenarios6-changed.txt`; pictures looked at):

- A kept pencil mark resized by its corner handle: a step; undone, the same box, and its
  ink the same pixels as before the resize.
- A size dot on a kept mark changes its pen and grows its box; it records nothing (row D8).
  An undo of an EARLIER move of that mark puts the place back and keeps the new size.
- A text box: while it is edited the undo subject is the caret, and Cmd+Z undoes typing by
  the text's own history; the surface records nothing for the box that grows with the
  letters. After the edit ends (`boxFollowsItsLetters` false), a corner handle scales the
  letters with the box; that is a step, undone to the same box and the same shown size
  (the focus was the page in that run; with the text box itself selected, the next bullet's
  rule decides which undo the keys reach).
- **A text box with typing to undo, dragged by its body** (`scenarios10-*.txt`): the drop
  makes it the focus, the page records the move, and the keys go to the TEXT, which keeps
  steps of its own: Cmd+Z takes back a letter, and again, and again, the box staying where
  it was dragged. To take the move back a person must first click the bare page. Row D10;
  with the surface asked first, Cmd+Z puts the box back (§4.11).
- **A panel or a drawing that keeps steps of its own, dragged on its page** (MEASURED for
  a panel, `scenarios11-panel-*.txt`; READ for a drawing): the page records the move, and Cmd+Z takes back what was
  last made on the panel, the panel staying where it was dragged, under the old order of
  the resolver and the new. Filed (§12).
- A widget whose width a wire sets: the wire's resizes are no steps. They are also not
  recorded by a page: its record still says the old width, and the page's next re-lay
  grants it (MEASURED on today's product, `scenarios7-wire.txt`: a slider sets a
  rectangle's width to 60, the window is made 2 pixels wider, the rectangle is 200 wide
  again and the slider still says 60). An undo of a move is one more moment a page grants
  from that record (`scenarios6-changed.txt`, C4). A fault of today's product, filed
  (§12), not this plan's to fix.

---

## 7. Decisions (RULED 2026-12-24: every row as recommended)

The owner ruled all ten rows on 2026-12-24, each as its first option, and the plan is
written on them. The declined choice stays in its row as the record of what was weighed;
none of it is built. "For a person" says what each choice changes on screen.

| # | The question | Ruled | Declined | For a person |
|---|---|---|---|---|
| D1 | Is a top-level WINDOW's move or resize on the desktop a step? | **No.** A window nested as content on a page is content, and its move there is a step. | Yes | No: Cmd+Z never moves a window; after moving one, the keys act as if the move had not happened (with a desktop focus they take back the desktop's newest step). Yes: Cmd+Z moves a window back only when nothing inside a window is selected, and otherwise undoes something in a window, so the same keys after the same gesture do two different things; a resize undone on a collapsed window changes nothing visible (Q1). |
| D2 | Is a desktop ICON's move a step? | **Yes** | No | Yes: drag an icon, Cmd+Z, it goes back to its slot. No: the same keys send the newest thing made on the desktop to the bin, as today. |
| D3 | Is a ROTATION by the halo's handle a step? | **Yes** | No | Yes: Cmd+Z straightens it, Redo turns it again. No: Cmd+Z right after a rotation undoes whatever was done before it, and the widget stays turned (Q3). |
| D4 | Does undoing a move put the ORDER back, and does a redo of a made widget bring it back at its depth? | **Yes** | No | Yes: a shape dragged from under another goes back under it. No: it goes back to its place but stays on top; a redone widget comes back in front of things made before it, as today. |
| D5 | Does a gesture that changes nothing record a step? | **No** | Yes | No: a drag dropped back exactly, a handle pressed and released, cost no Cmd+Z. Yes: the next Cmd+Z visibly does nothing. |
| D6 | A widget's steps on a surface, after it is carried OFF it. | **Passed over while it is away, counted again once back** (today's rule for made steps, kept for placed ones). | The surface forgets a widget's PLACED steps when it is carried off. | Kept: bring a shape back and a later Cmd+Z may move it to where it stood before a move made long ago. Forgotten: bringing it back leaves only "it was made here", so a Cmd+Z can still bin it but never moves it; one more teller (the hand tells the surface it left). Either way, Cmd+Z right after a move between surfaces is today's (§4.10). |
| D7 | The names, and the cap. | `noteWidgetPlacedOnMe`, `placeOf`, "place", "step"; `undoSteps`, `redoSteps` (the names a drawing's history, `DrawingHistory`, already gives its two lists), `MAXIMUM_STEPS` 100, one count for made and moved. | Other names; a larger cap now that moves count. | Names: none. The cap: after 100 steps on one surface the oldest can no longer be undone; with moves counted that comes sooner. |
| D8 | Is a SIZE DOT on a kept mark (its pen made thicker or thinner) a step? | **No; filed.** | Yes, in this arc | No: Cmd+Z after a size dot undoes whatever came before. Yes: one more teller and a fifth aspect (the pen), which the mark must keep and restore: a second plan's worth for one control. |
| D9 | The focus after an undo or redo of a move. | **Left where it is** (the widget keeps it if it had it). | The undo selects the widget it moved. | Left: after clicking elsewhere and pressing Cmd+Z, the shape moves back with no ring. Selected: the ring jumps to what the undo touched, and the toolbars switch to that widget's tools. |
| D10 | With a text box selected and not being edited, do the keys take the SURFACE's newest step before the text's letters? | **Yes: the surface first** (§4.11) | No: leave the resolver as the last arc built it; file the fault. | Yes: drag a text box, Cmd+Z, it goes back; letters are undone inside the text (open it for editing, then Cmd+Z). A selected text box no longer gives up letters to Cmd+Z while its page, or the desktop, has a step. No: after dragging a text box that was ever typed in, Cmd+Z removes a letter and the box stays where it was dragged; the move is undone only after a click on the bare page. Under either choice a dragged PANEL or drawing that holds steps of its own keeps the keys (Cmd+Z undoes what was last made in it, not its move): filed. This changes a rule of the closed arc on new evidence (reframe 8), which is why it was the owner's to rule. MEASURED on the whole suite: one more test notices, at the claim that states the old rule, and no picture (Appendix A). |

---

## 8. The units

One unit is one commit in each repository it touches, closed by a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite`. The order matters: U1 changes what
the history holds and how a made widget comes back, with no new teller; U2 adds the hand;
U3 adds the handles; U4 closes. Appendix B holds the code; a unit lists what goes where.

**For every new test** (use the `/author-macro-test` skill in `Fizzygum-tests`; a macro,
never a recording): numbered claims by `@assertValuesEqual`, each saying in its text what
is read; pictures only where a picture is the claim; references captured at dpr 1 and 2 for
the mouse AND the finger
(`node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with
`--pointer=finger`, from `Fizzygum-tests`); played by script too
(`node scripts/run-macro-test-headless.js <name> --drive=script`); a FOLLOWER proof on both
pointers (`node scripts/run-sequence-headless.js <name> SystemTest_macroAnalogClockInspectEdit`,
then with `--pointer=finger`: zero `WORLD_INVENTORY_` lines); the island-truth gate on it
(`node scripts/island-truth-gate.js --tests=<name>`: a widget in the bin is still in the
picture its island keeps); and every reference PNG opened and looked at. **Each claim must
be one today's product answers differently**; the plan gives today's answer beside each,
and the executor proves it by playing the new test once on the commit before the unit
(`git worktree`, never a stash) or by reading the measured transcript named. A claim today
already satisfies is a GUARD: allowed, and named as one in the test's `assertions` field.

### U0. Orient (no commit)

§0.5's protocol, steps 1 to 4. Then `fg whoruns SurfaceHistory`,
`fg whoruns PanelWdgt.noteWidgetMadeOnMe`, `fg whoruns HandleWdgt.endOfNonFloatDrag` and
`fg whoruns ActivePointerWdgt.drop`: predictions of which tests reach the code, to compare
with what each presuite shows.

### U1. The history holds steps; a made widget comes back as its surface kept it

Behaviour: nothing a person does is recorded differently. What changes: a redo of a made
widget puts back its record, its turn and its order (row D4; §0.4, 3).

**Fizzygum edits**
1. `src/SurfaceHistory.coffee`: replace whole (B.1), WITHOUT the two class-side methods
   `standingOf` and `notePlacedAgain` and without `recordPlaced` (U2 adds them: a method
   nothing calls fails the dead-methods gate).
2. `src/StretchLayoutSpec.coffee`: add `edges` and `restate` (B.2), and one sentence to the
   header's list of record moments.
3. `src/basic-data-structures/TreeNode.coffee`: add `moveToStandInFrontOf` (B.3), after
   `moveAsLastChild`.
4. `src/basic-widgets/PanelWdgt.coffee`: add `placeOf`, `_edgesIKeepOf`, `_placeAspects`,
   `_putBackAtNoSettle`, `_boxToPutBack`, `_boxMyRecordGrants`; rewrite `canRedo`,
   `_undoNoSettle`, `_redoNoSettle` for a made step (B.4, without the placed branches and
   without `noteWidgetPlacedOnMe`, `_placesDifferIn`, `_swapPlaceOfNoSettle`);
   `noteWidgetMadeOnMe` calls `recordMade`. Rewrite the section's header comment: it says
   "the undo of the widgets made on me" and "in front of what stands on me at the redo".
5. `src/authoring/StretchablePanelWdgt.coffee`: add its `_boxMyRecordGrants` (B.4).

**Fizzygum-tests edits**
1. `scripts/serialization-roundtrip-headless.js`: `widgetsNamedBy` reads
   `history.undoWidgets.concat(history.redoWidgets.map((taken) => taken.widget))`; it
   becomes `history.undoSteps.concat(history.redoSteps).map((step) => step.widget)`. Grep
   the whole tests repository for `undoWidgets`, `redoWidgets`, `MAXIMUM_WIDGETS`,
   `takeForRedo` and `.record(`: `scripts/` reads core internals inside `page.evaluate`
   bodies no CoffeeScript search finds. (MEASURED 2026-12-24: that rig is the only reader
   of the two lists outside `src`; `SystemTest_macroUndoSkipsAMarkThePersonMoved` calls
   `remembers`, which keeps its name.)
2. New test `SystemTest_macroRedoPutsAWidgetBackAsItsSurfaceKeptIt`. On a Slides window in
   edit mode:
   - (1) a rectangle dragged out of its tool cell onto the page; Cmd+Z; the window resized
     by its grip to about 1.4 times its size; Shift+Cmd+Z. Claim: the rectangle's record
     (`page.placeOf(rectangle).edges`, four fractions to 6 places) equals the one read
     before the undo, and its box is the one that record grants on the page now. **Today:
     the box is the old pixel offset and extent, and the record another**
     (`scenarios2-made.txt`). Picture 1: the page after the redo. Read the record through
     `placeOf` in this test: it is a public query, and the call-separation gate's rule [U]
     fails a public method only its own class calls; from U2 on `SurfaceHistory.standingOf`
     asks it too.
   - (2) two overlapping rectangles of two colours, A then B over A's corner; a click on
     the bare page; Cmd+Z twice (B, then A, to the bin); Shift+Cmd+Z twice. Claim: back to
     front the page holds A then B. Guard (today answers the same: A is redone first).
     Then Cmd+Z once (B to the bin), a third rectangle made, and `canRedo` is false.
   - (3) a rectangle behind another is undone out of order: A made, B made over it, B
     carried to the desktop, a click on the page, Cmd+Z (A to the bin), B carried back over
     A's place, a click on the page, Shift+Cmd+Z. Claim: A stands BEHIND B. **Today: A
     comes back in front of B** (READ: `_redoNoSettle` adds it last). **UNVERIFIED by a
     run**: play it on today's product first.
   - (4) a rectangle made, turned 30 degrees by a program (`setRotationDegrees`), Cmd+Z,
     Shift+Cmd+Z: it stands turned 30 with its corners where they showed. Guard.
   - (5) on the DESKTOP: a rectangle made by a drop, Cmd+Z, Shift+Cmd+Z: its box as before
     (the desktop's put-back moves and never sizes). Guard.
   Leave the world as found: destroy what was built, empty the bin of it.

**Predicted pictures.** None of an existing test moves (MEASURED: the census ran with the
made redo putting the whole place back, and no picture mismatched). New members on
`PanelWdgt`, `StretchablePanelWdgt`, `TreeNode` and `StretchLayoutSpec` can move a picture
of an INSPECTOR listing one of those classes' members: **UNVERIFIED** which (the prototype
patches the page and cannot show it). If the presuite fails only on pictures, run
`fg diffpage <test>` for each, look, and recapture those whose only difference is the list
shifted by the new rows (`fg recapture-inspector`, then
`SystemTest_macroInspectorGreyedVerbsSayWhy` by name if it is among them: the churn set
does not name it). A picture that moved for any other reason is a finding: stop.

**Gate.** `fg presuite` green. The `serialization` rig is in it: its history premise reads
the renamed lists.

### U2. The hand tells: a widget dragged within its surface is a step

**Fizzygum edits**
1. `src/SurfaceHistory.coffee`: add `recordPlaced`, `standingOf`, `notePlacedAgain` (B.1);
   the header comment in full.
2. `src/basic-widgets/PanelWdgt.coffee`: add `noteWidgetPlacedOnMe`, `_placesDifferIn`,
   `_swapPlaceOfNoSettle`; the placed branch of `_undoNoSettle` and `_redoNoSettle` (B.4).
   Row D1: the first line of `noteWidgetPlacedOnMe` is the window test. Row D3: `"turn"`
   is among `_placeAspects`.
3. `src/ActivePointerWdgt.coffee`: the field `liftedFrom`; `noteAboutToLift`; the line in
   `liftAsADragLifts`; the guard in `grab`; the read, the clear and the tell in `drop`; the
   clear in `_forgetGestureBookkeepingNoSettle` (B.5).
4. `src/basic-widgets/Widget.coffee`: one line in `pickUpMenuAction` (B.5). No new member.
5. `buildSystem/check-complexity-ratchets.js`: `ActivePointerWdgt` 97 → 98, the dated
   reason beside it, in the form of the entries there: *"Raised 97 -> 98 on <date> (the
   undo-of-moves-and-resizes plan's U2, grant 1): noteAboutToLift, the one place a person's
   lift says where its widget stands before the figure is resolved, asked by the drag's
   lift and by the menu's Pick up."*
6. Row D10: `src/WorldWdgt.coffee`, `undoSubject` as §4.11 has it, and its comment's order
   rewritten to match (the comment above it lists the order in words). An edit of one
   method: no new member (`WorldWdgt`'s method ceiling is full), no new settling call.

**Fizzygum-tests edits**
1. Rewrite the claims that state the old limit (each MEASURED to fail on the prototype):
   - `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface`, claim (1): "dragged within it,
     has moved and is no step of the page", expected `true|false|false`. It becomes "… has
     moved and is a step of the page", `true|false|true`. The assertion after it (carried
     to the desktop: a step of neither) stays: the page's step of that rectangle is passed
     over while it is away. Update the test's `assertions` and `scenario` fields to match.
   - `SystemTest_macroAMadeWidgetIsAStepOnlyWhereItIsKept`, claim (1), the same change on
     the turned page (`true|false|true|false`). Its claims (4) and (5) stand: their fixture
     moves a window, and a window's move is no step (row D1).
   - `SystemTest_macroUndoSkipsAMarkThePersonMoved`, claim (3) "A MARK MOVED WITHIN STILL
     STANDS": the first Cmd+Z after D's drag now puts D back where it was drawn, D still on
     the page; a second takes D back. Rewrite (3) to assert both, then re-derive the
     premises of (4), (5) and (6) by reading the sequence (each counts undos). On the
     prototype the old sequence ends in an uncaught
     `restoreFromStorage: this pencil mark rests neither in the bin nor on the shelf` and a
     30 s stall: that is the old script running on the new product, not a product fault.
   - Row D10: `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget`,
     claim (5), "A TEXT HOLDING TYPING IS ITS OWN SUBJECT" (MEASURED to fail, at both of
     its assertions). It becomes: with the text selected, its edit ended, and the page
     holding a step, the undo subject is the page, and Cmd+Z takes back A, the text reading
     as it did; then, the text opened for editing, Cmd+Z takes back its last letter.
     Re-derive (6), which counts on A still standing. Update `assertions` and `scenario`.
2. New test `SystemTest_macroUndoPutsBackAWidgetMovedOnASlide` (Slides window, edit mode;
   two rectangles of two colours, R1 then R2 over R1's corner, each dragged out of the tool
   cell):
   - (1) R1 dragged across the page; Cmd+Z. Claim: R1's box is its first box; back to front
     the page holds R1 then R2; the bin holds neither; the page can redo. **Today: R2 is in
     the bin and R1 where it was dragged** (`scenarios1-baseline.txt` step 2). Picture 1:
     R1 back under R2.
   - (2) Shift+Cmd+Z: R1 at its dragged box, in front. Picture 2.
   - (3) through (1) and (2) the focus is R1 and the undo subject the page (row D9).
   - (4) R2 dragged twice in a row; Cmd+Z: R2 at the place between; Cmd+Z: at its first.
     **Today: the first Cmd+Z bins a rectangle.**
   - (5) R2 dragged away and back to its exact place in one stroke (the pointer returns to
     the press point): `page.canUndo()` and the step the next Cmd+Z takes are what they
     were before the stroke (row D5).
   - (6) one order: R3 made, R1 dragged, Cmd+Z (R1 back), Cmd+Z (R3 to the bin).
   - (7) R1 dragged; the window resized by its grip; Cmd+Z: R1's record equals the one it
     had at its first place, and its box is what that record grants now.
   - (8) the menu's "Pick up" on R1, a click on the page to put it down, Cmd+Z: back.
   - (9) R1 dragged; a click on the bare page; Cmd+Z: R1 is back and the focus is still the
     page (row D9).
   - (10) row D10: a text box typed in, its edit ended, dragged by its body; Cmd+Z: its
     first box, every letter still there, the undo subject the page; opened for editing,
     Cmd+Z: one letter fewer. **Today: the first Cmd+Z takes a letter and the box stays**
     (`scenarios10-text-baseline.txt`).
3. New test `SystemTest_macroAMoveIsAStepOnlyWhereItsWidgetStays`:
   - a plain panel in a window (as the closed arc's test builds one): a rectangle dragged
     within it, Cmd+Z: its first pixel box.
   - the desktop: a loose rectangle dragged, Cmd+Z: back, and still in front (the press
     raised it). An icon dragged, Cmd+Z: back at its slot (row D2). A window dragged by its
     bar with the focus on the loose rectangle: `world.canUndo()` and `world.canRedo()` are
     what they were (row D1).
   - a rectangle dragged from the page to the desktop: neither can undo more than before;
     a click on the page, Cmd+Z: the page's newest OTHER step (§4.10).
   - a window turned 20 degrees: a rectangle dragged on its page, Cmd+Z: its four corners
     on screen where they showed at first. Picture.
   - a document's flow and a folder: a widget dragged within records nothing
     (`canUndo` unchanged).

**Predicted pictures.** No existing picture moves (MEASURED, the census). The new hand
method can move an inspector picture of the hand: as in U1.

**Gate.** `fg presuite` green. Then, from `Fizzygum-tests`, the finger inner loop on the
tests touched or added: `node scripts/run-all-headless.js --pointer=finger --tests=…`.

### U3. The handles tell: a resize, a handle's move and a rotation are steps

**Fizzygum edits**
1. `src/HandleWdgt.coffee`: the two fields; `noteDragOfMyTargetBegins`; the first line of
   `nonFloatDragging`; the read, the clears and the tell in `endOfNonFloatDrag` (B.6).
2. `src/macros/MacroToolkit.coffee`, `_dragHandleByScript`: one line,
   `handle.noteDragOfMyTargetBegins()`, after `target.bringToForeground()`; its comment
   gains the clause. `src/macros/CLAUDE.md`, "Drive mode": the same clause.

**Fizzygum-tests edits.** New test
`SystemTest_macroUndoPutsBackAWidgetAHandleChanged` (Slides window; handles through the
context menu's "Resize/move…" and `dragResizeMoveHandleTo_InputEvents`):
- (1) corner handle dragged: Cmd+Z: the first box; Shift+Cmd+Z: the resized box. **Today:
  Cmd+Z bins the rectangle** (it is the newest made).
- (2) move handle dragged, then the width handle: two steps, undone in order, redone in
  order.
- (3) a press on a handle that does not travel: no step.
- (4) the rotate handle (row D3): Cmd+Z: turned 0 and no island around it; Shift+Cmd+Z:
  turned as dragged. Picture. Then the turned rectangle resized by its corner handle,
  undone and redone (MEASURED, `scenarios3-turn-in.txt` steps 17 to 19).
- (5) a kept pencil mark resized by its corner handle and undone: the page shows the same
  pixels as before the resize (one reference name taken before the resize and again after
  the undo: the second take fails unless the pixels agree).
- (6) a text box, its edit ended, resized by its corner handle and undone: its box and its
  shown font size as before.
- (7) the window resized between a handle's step and its undo: the record as first.
- (8) a window nested on a page resized by its grip: a step of the page. A top-level
  window resized by its grip: `world.canUndo()` unchanged (row D1).
- (9) a drag and its undo with no flush between, in ONE step of the macro (no `yield`
  inside it), as `prototype/scenarios9.js` does it: `handle.noteDragOfMyTargetBegins()`,
  `rectangle._setExtentDeferredSettle(<a larger extent>)`, `handle.endOfNonFloatDrag()`,
  `page.undo()`; then, after the next cycle: the first box, and the first record to 6
  places. This is the claim that fails if the superseding write of §4.4 is left out
  (MEASURED). Then the same for the move handle (`_moveToDeferredSettle`).

**Predicted pictures.** None of an existing test moves (MEASURED). **Play the new test
under `--drive=script` before capturing anything**: the twin must give the same steps as
the events. If a claim differs between the two drives, the first sample's read and the
twin's read disagree: fix the read, never the reference.

**Gate.** `fg presuite` green.

### U4. Close

1. The four gauntlet-only audits on every test this arc added or rewrote, by name, from
   `Fizzygum-tests`: `node scripts/island-truth-gate.js --tests=…`,
   `node scripts/tier-naming-audit/tier-naming-gate.js --tests=…`,
   `node scripts/notification-settle-audit/settle-gate.js --tests=…`,
   `node scripts/end-of-cycle-audit/capstone-gate.js --tests=…`. Each exit 0; exit 2 means
   it measured nothing.
2. Docs, woven in, present tense: `docs/architecture/paint.md` §3 (the paragraph "THE UNDO
   OF WHAT IS MADE ON A SURFACE", the sentence "No step is made of a widget that stood
   somewhere before (it was moved)", and its list of tests); `docs/architecture/toolbars.md`
   §5.4 (and the order of what an undo acts on, row D10, in both docs); `docs/architecture/input-and-gestures.md` (where it says the hand knows whether
   what it carries is new: `liftedFrom`; the handles' drag end); `docs/architecture/layout.md`
   §4.2 (a record's new moment, `restate`); the class comments themselves.
3. `docs/BACKLOG.md`: close this plan's section into the plan's own ledger, and file §12's
   lines. `docs/plans/unification-survey-plan.md` §1: step 2's move and resize are done.
4. `fg doc-narration` (never piped), then ONE `fg gauntlet` in the background with its log.
   A leg that fails names itself; run that leg alone to place the fault.
5. The close-arc ritual: `git mv` this directory to `docs/archive/`, the status stamp, the
   `docs/archive/INDEX.md` line, an "As built" section of what the plan did not foresee.
   Ask before each commit and before the push.

---

## 9. Verification protocol (the commands)

- Orient: `/Users/davidedellacasa/code/Fizzygum-all/fg status`.
- A unit: `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1`
  with the Bash tool's `run_in_background: true`; wait for the notification; read
  `/tmp/fg-presuite.verdict`. Never pipe the call; never poll in a foreground loop.
- One test: from `Fizzygum-tests`, `node scripts/run-macro-test-headless.js SystemTest_<name>`
  (add `--dpr=2`, `--pointer=finger`, `--drive=script`).
- Look at a failure: `fg diffpage SystemTest_<name>`.
- The four audits by name: U4, step 1.
- The arc: `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`,
  once, at the end. Kill the legacy screensaver first if `fg status` names it.
- A build is needed after any edit under `Fizzygum/src` or the harness; tests and
  references are served through a link and need none. `fg presuite` builds.
- The guard hook refuses a shell command that changes directory to anything but
  `Fizzygum-tests` and then names one of its scripts: change directory to `Fizzygum-tests`
  for those, in the same command.

---

## 10. Central risks and traps

1. **A read that depends on the flush.** The symptom is a test that passes alone and fails
   in the suite or at dpr 2, with a record a hair off. §4.3 is the rule; the prototype's
   `placeOf` is its reference. Never "fix" it by settling inside a teller.
2. **A widget in the bin is still in the picture its island keeps.** An undone made widget
   on a TURNED page: run `island-truth-gate.js --tests=` on every new test (the last arc's
   lesson).
3. **A step keeps references.** `kept.place.behind` names a SIBLING, and a hand or a handle
   holds a whole `{surface, widget, place}` between a lift and its drop, or between a
   drag's first sample and its end. The hand's and the handle's are cleared on every path
   that ends the gesture (B.5, B.6). A history's kept place may go on naming a sibling that
   died until its step is dropped: the same bounded class as the history's own widget
   names, and the put-back passes over a sibling that is no child any more. If a follower
   run or the `vmtruth` leg names `kept.place.behind` as a retainer, make
   `SurfaceHistory.forget` and the destroyed filter also strip `"order"` from the aspects
   of a step whose `behind` is destroyed, and clear the field.
4. **`canUndo` and `canRedo` run every cycle outside any catch.** They read no place and
   call nothing new. Do not add a call to them.
5. **Inspector pictures.** A new member of a class an inspector test lists moves that
   test's picture; the churn set misses at least one. Look, then recapture only those.
6. **The made redo's new put-back** runs where today two position writes ran. If an
   existing redo picture moves in U1, diff it before anything: the census says none does.
7. **Complexity.** `grab` gains one guard. If `check-complexity-ratchets.js` reports it
   above 15, record it with a dated reason there; do not restructure `grab`.
8. **A turned widget's size** is written twice on purpose (the widget's own extent, then
   the figure's box): MEASURED for a handle's resize of a turned rectangle on a page; any
   other island kind is UNVERIFIED and is claim (4) of U3's test.
9. **A write that waits.** §4.4's last point. A put-back that "does nothing" in a test
   that passes alone is this: a write still waiting on the figure. Never answer it with a
   settle before the put-back; the put-back supersedes.
10. **A new `#:` category.** A category is a row of an inspector's list. Every new member
   goes under a category its class already has (B.1, B.4).
11. **A surface with no area.** `_edgesIKeepOf` divides by the surface's width and height;
   B.4 answers no record for a surface of zero area, so no fraction is ever not finite.
12. **The resolver is asked every cycle** (`_keepEditingOnScreenNoSettle`), outside any
   catch. With the surface asked first (row D10) it asks `canUndo` and `canRedo` of the surface
   and then of the focus: the same two questions as today, of one more subject, each
   bounded and not throwing (§4.8). Add nothing else to it.
13. **A recorded step the keys do not reach.** Every claim of a new test presses the real
   keys after the real gesture and reads what moved; none may read the history alone. The
   text box (row D10) and the panel with steps of its own (§4.11) were found this way,
   late, after every transcript that read `page.canUndo()` had passed.

---

## 11. Rejected alternatives (do not re-attempt without new evidence)

| Alternative | Why not |
|---|---|
| A step keeps the pixel box | MEASURED (`scenarios2-pixels.txt`): after a window resize the undo puts the widget at the old pixel offset on the rescaled page and leaves a record re-derived from it; the widget then drifts at each later resize. |
| A step keeps, and an undo restores, the whole place | MEASURED (`scenarios6-whole.txt`): undoing a MOVE also reverts a size the person changed since (a mark squeezed to 161 by 108 at its new pen). |
| Read where the widget stood inside `grab` | READ, and MEASURED by the closed arc (its §10, `scenarios4 parent`): after `_resolvePickUpFigure` a part picked out of a turned holder has a fresh parentless island; its surface is gone. |
| Capture inside `_resolvePickUpFigure` | A resolver that writes the hand's state; and `Widget.embed`, a program's nest, calls it too. The prototype does this only because it may not edit source. |
| Capture a handle's place at `pressBegan` | A press that never drags reaches no `endOfNonFloatDrag`; the handle would name a place and a sibling until its next press. And the script twin never runs `pressBegan`. |
| Read the applied box and the standing record at a handle drag's end | The handle's writes are deferred and its re-record waits for the flush: the read would depend on how many events the frame drained. |
| Put back through the cores alone, leaving a waiting write in place | MEASURED (`scenarios9-same-frame-not-superseded.txt`): an undo in the frame of its drag does nothing and consumes its step. |
| Invalidate the surface so its own re-lay grants the restored record | A page's re-lay grants EVERY child from its record; a put-back moves one widget. |
| Put back by the public setters (`setBounds`, `moveTo`) | They settle, and re-derive the record from pixels (`_reRecordStatedPlace`): the drift of row 1, inside an undo that is already a settle. |
| A re-add at an index to restore the order (`_addNoSettle … atIndex:`) | A re-add runs every add reaction and queues a fresh record seed for a widget that never left. |
| Keep the order as an index among the children | Handles and carets come and go among the children; an index read while a halo shows is another index once it is gone. |
| A window's move as a step (row D1's declined choice) | MEASURED (Q1): reachable only with a desktop focus, so the same keys after the same gesture do two things. Declined by the owner, 2026-12-24. |
| A step class, or a place class | A new core class moves the code browser's core list pictures and buys nothing over two plain records. |
| A second list, or a second history, for moves | Two orders to interleave. One list, a `made` flag. |
| The surface diffs its children at undo time, with no teller | It cannot tell a person's move from a program's, a wire's or a re-lay's. |
| Ask the surface a focus STANDS ON before the focus's own steps, to reach a dragged panel's move (§4.11) | It hides a nested panel's own history whenever the outer surface holds any step: a click on a panel to work in it and a drag of it leave the same focus. MEASURED limit, filed. |
| The surface first only when its newest step is of the selected widget | One subject must answer both verbs: after the move is undone the subject would turn to the text, and the move's redo would be out of the keys' reach. |
| The surface as the focus after a drop, so the keys find it | The closed plan's §10, first row: it changes what a drop selects for every tool. |
| Re-opening the closed plan's §10 | Nothing measured here bears on its rows. Row D10 changes the ORDER of the resolver on new evidence, which §10 does not reject (§4.11); what a drop selects is untouched. |

---

## 12. Out of scope, and what to file

Out, by the owner's scope: a delete as a step; one history class for text, drawing and
surface (the survey's §1, step 3); containers that arrange what they hold; program calls.

To file in `docs/BACKLOG.md` at U4, one line each, with reach and size as the ledger has
them:

- **After a move between two surfaces, Cmd+Z takes back another step** (§4.10): a step
  that names two surfaces; the owner rules who owns it (the survey's §1). Reachable, medium.
- **A size dot on a kept mark is no step** (row D8): Cmd+Z after it undoes what came
  before. Reachable, low.
- **After a panel or a drawing holding steps of its own is dragged, Cmd+Z takes back its
  own newest step, not the move** (§4.11, MEASURED): one order across histories, the
  survey's §1, step 3. Reachable, low.
- **Typing and a surface's steps are two orders** (row D10 chose which the keys reach, it
  did not merge them): "typed, moved, typed" does not undo in the order it happened; the
  survey's §1, step 3. Reachable, low.
- **A wire's resize of a widget on a slide is not recorded by the page**: the next re-lay
  (a window resize, an undo of a move) puts the old size back while the wire's source says
  another (MEASURED, `scenarios7-wire.txt`). Reachable, low; a fault of the page's records,
  older than this plan. Filed with this plan's section already: it stands on
  today's product.
- **An aborted drag** (a pointer cancel): what it records is READ, not run (Q4), unless U3
  found a cancel verb and stated the claim.
- Whatever a unit finds and does not fix.

Already filed and left as they are: an undo subject whose `canUndo` throws freezes the
world; a widget an undo took back, dragged out of the bin by hand, is stuck; the menu's
Duplicate is no step; a window a launcher opens is no step of the desktop.

---

## As built (2026-12-24): what the plan did not foresee

**The part of a record a gesture did not change (U3; a fault of U2 too, fixed).** §4.4 and B.4 take an aspect the step
does not name from the record as it stands at the undo. But a gesture's end (a handle's re-record, a drop's fill)
re-takes the WHOLE record from the pixels, the other aspect with it, and on a surface resized since the record was made
that rounds it: the undo stated the rounded half again and the widget came back up to a pixel off. MEASURED: 171 x 111
for 171 x 112, a left edge of 0.247396 for 0.247934, after a corner handle's drag, a move handle's and the hand's. The
prototype could not see it, its page standing at its first size. Claim (9) met it, and the second half of claim (7)
states it in ordinary time. `_boxToPutBack` now takes an aspect from the kept record where the step names it OR where the
widget stands, in pixels, as it was kept. What is left: on a surface resized both before and after the gesture, the
aspect the gesture did not change is taken as it stands, up to a pixel from the first.

**A slide's only widget (found in U3, older than the plan, not fixed; filed).** Lifting it empties the page, which gives
up its proportions (`StretchablePanelWdgt._reactToChildRemoved`), fills its window and takes new ones at the drop. The
undo then grants the widget's record on that other page. MEASURED (`prototype/probe-only-widget.js`), the window made
smaller first: the page 653 x 422 comes to be 653 x 500 at the drag, and the widget 158 x 102 comes back 158 x 121. With
a second widget on the page it comes back exactly. RULED at the close, 2026-12-24: a page keeps its proportions while its
last widget is on the hand. Not built here; a BACKLOG line under this plan (closed 2026-12-25: the BACKLOG ledger at
this plan's end).

**An aborted drag (Q4) is run, not read.** The toolkit has a cancel verb (`syntheticEventsPointerCancel_InputEvents`),
so U3's test has a claim (10): a handle's drag the browser cancels keeps what it did and is a step; a widget lifted off
a page as the browser cancels lands on the desktop and is a step of neither surface.

**The order of what an undo acts on was stated in two more places (U4)** than U2 and §8's list name: the undo cell's
class comment (`UndoButtonWdgt`) and `widget-authoring-guidelines.md`.

**Gates and pictures (U1).** `check-plane-discipline.js` counts the two lines of `_boxMyRecordGrants` (its baseline 38 to
40, by the owner's word). `check-hand-lists.js` read the four words of `_placeAspects` as member names; its marker names
the test that holds them. The one picture that moved is `SystemTest_macroInspectorShowsAValueAsCode` image_1, its scroll
thumb a pixel higher for `TreeNode`'s new member: no test of the churn set. Proven by deleting the member at run time.
U1's claim (3), UNVERIFIED here, was seen on the old product: "B A" where "A B" is right.

**The tests.** A slide's page keeps its proportions, so a window 200 narrower does not make its page 200 narrower: a
premise asks for "narrower". A document's flow answers no `canUndo`, so its claim is what Cmd+Z leaves.
`dragResizeMoveHandleTo_InputEvents` takes the topmost handle of a type, inside a window the window's own grip: a corner
is dragged by `resizeWidgetBy_InputEvents`. A press on a handle has no script twin and stands in a `step_Macro` with its
reason. Each rule of U2 (four plants) and of U3 (seven) was broken on purpose and its claim seen failing. Of the four
aspects U1's redo puts back, dropping the turn fails nothing in U1's test, since the island goes to the bin with its
widget: U3's rotation claim holds it.

---

## 13. References

- The closed arc: `docs/archive/undo-of-made-widgets/undo-of-made-widgets-plan.md` (§4 the
  design, §4.7 the limit, §10 rejected, "As built", `prototype/`).
- The survey: `docs/plans/unification-survey-plan.md` §1 (this is part of its step 2), §17.
- `docs/architecture/paint.md` §3; `toolbars.md` §5.4; `input-and-gestures.md`;
  `layout.md` §4.2 (the layout specs, knob against record); `transforms.md` (islands);
  `lint-and-static-checks.md` (every gate, what it cannot see, its markers);
  `world-lifetime-and-inventory.md` (what a kept reference owes at a teardown).
- `docs/archive/marks-as-widgets/marks-as-widgets-plan.md`, P11: what an undo skips.
- `Fizzygum-tests/DETERMINISM.md`: why a read must be a function of the event stream.
- `Fizzygum/src/macros/CLAUDE.md`, "Drive mode": the script twin's rules.

---

## Appendix A. The prototype and what it measured

`prototype/` beside this file holds the rig that produced every MEASURED claim. It changes
no source: it patches the running page.

| File | What it is |
|---|---|
| `proto-page.js` | The in-page prototype: the history holding steps, `placeOf`, the put-back, the hand's and a handle's tellers. `Proto.opts` switches each reading the decisions table lists (`keep`, `order`, `turn`, `windows`, `icons`, `restore`, `madeRedo`, `unchanged`, `supersede`, `subject`). |
| `proto-lib.js` | Boots `index-sw.html` of the build under Puppeteer, loads the authoring part, injects the prototype; real mouse and key events. |
| `scenarios1.js` … `scenarios11.js` | One scenario each: 1 a slide; 2 a page rescale; 3 the handles and the rotation; 4 the desktop, windows and icons; 5 a turned page, and a widget that leaves; 6 a mark, a text box, a wire; 7 a wire on today's product, a least size, a collapsed window; 8 the order, by the colour of a pixel; 9 an undo in the same frame as its drag; 10 a text box with typing to undo, dragged (today's product, and each reading of row D10); 11 a panel holding a step of its own, dragged (the same three). |
| `run-all-scenarios.sh` | Replays every scenario into `results/`. |
| `make-plants.sh` → `plant.js`, `plant-windows-out.js`, `plant-surface-first.js` | The prototype as a PLANT for the suite's `--prelude=` rail: all in; a window's and an icon's gestures left out; and the ruled rows (a window's gestures out, an icon's in) with the surface asked first (row D10). |
| `results/*.txt` | The 31 transcripts this plan cites, each ending `errors: 0`; `results/census.txt`, the suite on each plant. |

**To replay** (a fresh dev build; nothing else needed): copy the directory to
`Fizzygum-tests/.scratch/undo-of-moves-and-resizes/` (Node resolves `require` from the
script's own directory, so it must sit inside the tests repository; `.scratch/` is
gitignored), then, in one shell command that first changes directory to `Fizzygum-tests`:
`sh .scratch/undo-of-moves-and-resizes/run-all-scenarios.sh` (about 4 minutes), or one
scenario, e.g. `node .scratch/undo-of-moves-and-resizes/scenarios1.js proto` (each
script's header gives its arguments). The suite on
a plant: `sh .scratch/undo-of-moves-and-resizes/make-plants.sh`, then
`node scripts/run-all-headless.js --prelude=$PWD/.scratch/undo-of-moves-and-resizes/plant.js`
(about 4 minutes; every shard must print `MOVE_PROTO installed`, or the run measured
nothing).

**The census** (`results/census.txt`; Fizzygum `56da9803`, tests `5c9bd1ba82`, dpr 1, the
mouse, the event drive, the real clock):

Three runs of the whole suite, each on a plant. Every shard of every run printed
`MOVE_PROTO installed` with its options (8 lines, and a ninth from the fresh page shard 0
opens after the stall below), none printed `MOVE_PROTO_FAILED`, and each RESULT block reads
666 tests, 8 of 8 shards.

| Plant | Readings on | Tests that notice | Pictures that differ |
|---|---|---|---|
| `plant.js` | all; a window's and an icon's gestures are steps | 3 | 0 |
| `plant-windows-out.js` | a window's and an icon's gestures are no steps | the same 3 | 0 |
| `plant-surface-first.js` | the ruled rows (a window's gestures no steps, an icon's steps) and the surface asked first (row D10): the plan as ruled | the same 3, and 1 more | 0 |

No run has a line `no screenshots like this one`: every failure is an assertion whose text
states today's limit. The claims that fail:

- `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface`, claim (1): "a rectangle that stood
  on the page, dragged within it, has moved and is no step".
- `SystemTest_macroAMadeWidgetIsAStepOnlyWhereItIsKept`, claim (1), the same on a turned
  page; and with a window's gestures in (`plant.js` only), claims (4) and (5), whose
  fixture moves a window ("the desktop can undo" turns true).
- `SystemTest_macroUndoSkipsAMarkThePersonMoved`, claims (3), (4), its fixture and (5):
  each counts undos after a mark was moved within the page. Its old script then asks for a
  mark the new order has not binned: an uncaught
  `restoreFromStorage: this pencil mark rests neither in the bin nor on the shelf` and a
  30 s stall, the one gate violation of each run (rules `ASSERTION_FAILED`,
  `UNCAUGHT_PAGE_ERROR`, `STALLED`). The old script on the new product, not a product fault.
- With the surface asked first only:
  `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget`, claim (5), both its
  assertions: "a text on the page holding typing, its edit ended, is what an undo acts on,
  though the page has a step too".

What the census did not play: dpr 2, the finger, the script drive, WebKit, the virtual
clock. The units' presuites and the closing gauntlet do.

**Where the product design differs from the prototype** (each difference is READ, not
measured, and each is proven by the unit that builds it):

| The prototype | The product (§4, Appendix B) | Why |
|---|---|---|
| Reads where a lifted widget stood by patching `Widget._resolvePickUpFigure`, and again in `grab` for a grab that came through no resolve, so a PROGRAM's `pickUp` followed by a drop on the same surface is a step too. | `ActivePointerWdgt.noteAboutToLift`, called by a person's two lifts only. | A program's move is out of scope. The census is therefore an upper bound for the hand: the product records a subset of what the plant did. |
| Reads a handle's target at `pressBegan`, before the press's raise. | At the drag's first sample (`noteDragOfMyTargetBegins`), after the raise. | §4.5. On a page the press raises the window, never the widget on the page, so the two reads agree there; on the desktop the product keeps no order for a handle's drag, as for the hand's. |
| Does not patch the script twin of a handle drag, so under `--drive=script` it would record no handle step. | `MacroToolkit._dragHandleByScript` calls `noteDragOfMyTargetBegins`. | The census ran the event drive only. Script-drive parity is U3's first check. |
| Windows out leaves out EVERY window's gestures. | Row D1 leaves out a top-level window only. | The product lies between the plants; all noticed the same three tests. |
| The surface-first reading wraps `WorldWdgt.undoSubject` on the page. | The method itself is edited (§4.11). | The same lines; the wrapper hands every call to the product's resolver under any other reading. |
| Moves a child among its siblings by two splices and `WorldWdgt.noteStructureChange()`. | `TreeNode.moveToStandInFrontOf`, with no structure-version bump, as `moveAsLastChild` has none. | The order of siblings is no input of the root or clip caches that version guards (READ: `TreeNode.moveAsLastChild`). |
| Asks whether a restored box sticks out of its surface from the box. | `StretchLayoutSpec.restate` asks it of the edges (a fraction below 0 or above 1). | The same answer but at a rounding edge; the record's own truth. |
| Steps are `{widget, before, after}` holding parts of places. | Steps are `{widget, made, kept}`, `kept` a whole place and the names of its aspects that count. | One shape for both kinds; nothing measured depends on it. |

---

## Appendix B. The code

Sketches against the tree at `56da9803`, written to compile as the meta-system compiles a
class body. Each parses under the project's CoffeeScript as a whole file
(`node_modules/.bin/coffee -c -b -p`); the build's fragmented syntax gate, and the suite,
are the real checks. They are the measured algorithm of `prototype/proto-page.js` in the product's
shape, on §7 as ruled. Comments are part of the deliverable: keep them, in the present
tense. Before pasting a method, re-read the one it
replaces: the names are the authority.

### B.1 `src/SurfaceHistory.coffee` (replaces the whole file)

```coffee
# A SURFACE'S HISTORY, owned by the surface it is of (PanelWdgt: a slide's page, a plain panel, the desktop): the
# STEPS a person took on it that an undo takes back and a redo takes again, in the order taken. Two kinds, one list:
#   A WIDGET MADE on the surface (PanelWdgt.noteWidgetMadeOnMe: a paint tool's mark kept there as a widget at its
# release, a new widget the hand dropped, a creator's product, the text tool's note). Its undo sends the widget to
# the bin; its redo puts it back as the surface kept it.
#   A WIDGET PLACED AGAIN on the surface (PanelWdgt.noteWidgetPlacedOnMe: moved, resized or turned by the hand or by
# a handle, staying on the surface). Its undo puts it back as it stood before the gesture; its redo, as the gesture
# left it.
# A step is a record {widget, made, kept}. `kept` is what its next undo or redo puts back, a record {place, aspects}:
# a place as the surface keeps one (PanelWdgt.placeOf) and the names of the aspects of it that count. A made step
# waiting to be undone keeps nothing; taken back, it keeps the whole place its widget stood at. A placed step keeps,
# of the place its gesture changed, the aspects the gesture changed; each undo or redo of it puts those back and
# keeps what it found in their place (PanelWdgt._swapPlaceOfNoSettle), so the two are one act.
#   I hold the widgets themselves, never their pixels: the tree or the bin keeps them. I ask nothing of them that any
# widget does not answer, so no class of widget is named here. Two lists: the undo list, the oldest step first, and
# the redo list, the step taken back last at its end.
#   LINEAR: a step recorded drops every step kept for redo.
#   CAPPED BY COUNT, at each step recorded (_record): the undo list holds at most MAXIMUM_STEPS, the oldest dropped
# first.
#   WHAT AN UNDO TAKES is the newest step whose widget still STANDS on the surface: alive, and its home seen through
# any island that turns it (Widget._parentThroughIslands) the surface itself. A step of a widget the person moved off
# the surface is passed over and kept, and counts again once the widget is moved back; a step of a destroyed widget
# (deleted, stamped into a drawing) is dropped.
#   WHAT A REDO TAKES is the newest step taken back that can be taken again: a made one whose widget still RESTS in
# the bin or on the shelf (alive, the test a program's way back out of storage makes, Widget.restoreFromStorage), a
# placed one whose widget still stands on the surface. Any other is passed over and kept, a destroyed widget's dropped.
#   In memory only: the surface leaves me out of every copy and every save (its transient lists), so a copied or
# a loaded surface has nothing to undo.

class SurfaceHistory

  # the most steps my undo list holds once a step is recorded (_record)
  @MAXIMUM_STEPS: 100

  # each a step {widget, made, kept} (my header)
  undoSteps: undefined
  redoSteps: undefined

  #: initialization

  constructor: ->
    @undoSteps = []
    @redoSteps = []

  #: testing

  # Have I a step to undo on `surface`, the surface I am of: does the widget of a step of my undo list still stand
  # on it? Asked every cycle (WorldWdgt._keepEditingOnScreenNoSettle): it reads no place and cannot throw.
  canUndo: (surface) ->
    @undoSteps.some (step) => @_stands step.widget, surface

  # Have I a step to redo on `surface`? Asked every cycle, as canUndo is.
  canRedo: (surface) ->
    @redoSteps.some (step) => @_canBeRedone step, surface

  # Is `aWdgt` the widget of a step of mine, to undo or to redo?
  remembers: (aWdgt) ->
    (@undoSteps.some (step) -> step.widget is aWdgt) or @redoSteps.some (step) -> step.widget is aWdgt

  # Does `aWdgt` STAND on `surface`: alive, and its home seen through any island that turns it the surface itself?
  _stands: (aWdgt, surface) ->
    not aWdgt.destroyed and aWdgt._parentThroughIslands() is surface

  # Does `aWdgt` REST in the bin or on the shelf: alive, and held by either (their holds looks through an island)?
  _rests: (aWdgt) ->
    not aWdgt.destroyed and (world.binWdgt?.holds(aWdgt) or world.shelfWdgt?.holds(aWdgt))

  # Can `step`, taken back, be taken again on `surface`: a made one while its widget rests, a placed one while its
  # widget stands on the surface?
  _canBeRedone: (step, surface) ->
    if step.made then @_rests step.widget else @_stands step.widget, surface

  #: recording

  # WHERE `aWdgt` STANDS, for a gesture about to move it: a record {surface, widget, place} of the widget proper (the
  # content of an island that turns it), the holder it stands on seen through that island, and its place there as
  # that holder keeps one (PanelWdgt.placeOf); undefined where it stands on nothing that keeps a place. Asked by the
  # two gestures that place a widget again, each before its first write: the hand as a person lifts
  # (ActivePointerWdgt.noteAboutToLift), a handle at its drag's first sample (HandleWdgt.noteDragOfMyTargetBegins).
  @standingOf: (aWdgt) ->
    widget = aWdgt._dropPolicyProxy()
    surface = widget._parentThroughIslands()
    place = surface?.placeOf? widget
    return undefined  unless place?
    {surface, widget, place}

  # THE GESTURE THAT READ `stood` (standingOf) IS OVER: its widget, if it is alive and stands on that surface still,
  # was placed again there, and the surface hears of it with the place it stood at before
  # (PanelWdgt.noteWidgetPlacedOnMe). One that left for another holder, or died, is no step of the surface.
  @notePlacedAgain: (stood) ->
    return  unless stood? and not stood.widget.destroyed
    return  unless stood.widget._parentThroughIslands() is stood.surface
    stood.surface.noteWidgetPlacedOnMe stood.widget, stood.place
    return

  # `aWdgt` WAS MADE on my surface: the newest step
  recordMade: (aWdgt) ->
    @_record widget: aWdgt, made: true

  # `aWdgt` WAS PLACED AGAIN on my surface, the newest step; `kept` is the record {place, aspects} of where it stood
  # before, in the aspects the gesture changed
  recordPlaced: (aWdgt, kept) ->
    @_record widget: aWdgt, made: false, kept: kept

  # KEEP `step`, the newest: the steps of destroyed widgets go, then every step kept for redo, then the oldest steps
  # while my undo list holds more than MAXIMUM_STEPS.
  _record: (step) ->
    @undoSteps = @undoSteps.filter (each) -> not each.widget.destroyed
    @redoSteps = []
    @undoSteps.push step
    @undoSteps.shift()  while @undoSteps.length > SurfaceHistory.MAXIMUM_STEPS
    return

  # LET GO OF every step of `aWdgt`, in either list: the surface tells me at its death on it
  # (PanelWdgt._reactToChildRemoved)
  forget: (aWdgt) ->
    @undoSteps = @undoSteps.filter (step) -> step.widget isnt aWdgt
    @redoSteps = @redoSteps.filter (step) -> step.widget isnt aWdgt
    return

  #: undoing

  # THE STEP TO UNDO on `surface`, the surface I am of: my newest step whose widget still stands on it, moved to my
  # redo list and answered, for the surface to take back; undefined with none. The steps of destroyed widgets go; a
  # step passed over whose widget is alive stays where it is in my list.
  takeForUndo: (surface) ->
    @undoSteps = @undoSteps.filter (each) -> not each.widget.destroyed
    step = @_newestOf @undoSteps, (each) => @_stands each.widget, surface
    return undefined  unless step?
    @undoSteps.splice @undoSteps.indexOf(step), 1
    @redoSteps.push step
    step

  # THE STEP TO REDO on `surface`: the newest one taken back that can be taken again (_canBeRedone), moved back to my
  # undo list and answered, for the surface to take again; undefined with none. The steps of destroyed widgets go; a
  # step passed over whose widget is alive stays where it is.
  takeForRedo: (surface) ->
    @redoSteps = @redoSteps.filter (each) -> not each.widget.destroyed
    step = @_newestOf @redoSteps, (each) => @_canBeRedone each, surface
    return undefined  unless step?
    @redoSteps.splice @redoSteps.indexOf(step), 1
    @undoSteps.push step
    step

  # the newest entry of `list` (its last) that `isIt` answers true of, or undefined
  _newestOf: (list, isIt) ->
    for index in [list.length - 1..0] by -1
      return list[index]  if isIt list[index]
    undefined
```

U1 lands this file without `standingOf`, `notePlacedAgain` and `recordPlaced` (nothing
calls them yet); U2 adds them.

### B.2 `src/StretchLayoutSpec.coffee` (two members, after `reTakePlaceFor`)

```coffee
  # MY FOUR EDGES as one record {left, top, right, bottom}: what a surface keeps of a widget's place where it keeps
  # a record of it (PanelWdgt.placeOf), read as recorded, never re-derived from the box I granted.
  edges: ->
    {left: @leftFraction, top: @topFraction, right: @rightFraction, bottom: @bottomFraction}

  # A SURFACE'S UNDO OR REDO STATES MY EDGES AGAIN (PanelWdgt._boxToPutBack): the four as given, edges read from a
  # record at an earlier moment (edges) or derived then from the box about to stand, so nothing here is re-derived
  # from a box I granted. A record stated again is recorded, never provisional. Whether the box sticks out of its
  # holder is asked of the edges themselves: one below the holder's near side or beyond its far side.
  restate: (edges) ->
    @leftFraction = edges.left
    @topFraction = edges.top
    @rightFraction = edges.right
    @bottomFraction = edges.bottom
    @wasPositionedSlightlyOutsidePanel = edges.left < 0 or edges.top < 0 or edges.right > 1 or edges.bottom > 1
    @provisional = false
    return
```

The header's "record LAW" paragraph gains one intent moment: a surface's undo or redo
states the edges it kept (`restate`).

### B.3 `src/basic-data-structures/TreeNode.coffee` (after `moveAsLastChild`)

```coffee
  # I MOVE AMONG MY SIBLINGS TO STAND RIGHT IN FRONT OF `sibling`, or behind them all with none given: the place a
  # surface's undo puts a widget back at (PanelWdgt._putBackAtNoSettle). Answers whether I moved: not where I stand
  # there already, where I have no parent, or where `sibling` is no child of my parent (it left since: the order it
  # named is gone). As moveAsLastChild, I leave the repaint to my caller; no raise is told (_reactToChildMovedToFront
  # is a raise's), since this puts back an order, it brings nothing forward.
  moveToStandInFrontOf: (sibling) ->
    return false  unless @parent?
    siblings = @parent.children
    from = siblings.indexOf @
    behindIndex = if sibling? then siblings.indexOf sibling else -1
    return false  if from is -1 or (sibling? and behindIndex is -1)
    to = if behindIndex < from then behindIndex + 1 else behindIndex
    return false  if to is from
    siblings.splice from, 1
    siblings.splice to, 0, @
    true
```

### B.4 `src/basic-widgets/PanelWdgt.coffee`

Every new member goes in the existing `#: undo` section (the place helpers after
`_redoNoSettle`), and in `SurfaceHistory` under its existing categories: no new `#:`
category anywhere, since a category is a row of an inspector's list and a new one moves a
picture a new member alone would not.

The section header's last sentences become: *Mine is the undo of the steps a person took
on me (a slide's page, a plain panel, the desktop; SurfaceHistory): a widget made on me,
and a widget placed again on me (moved, resized or turned, staying on me). An undo takes
back the newest step whose widget still stands on me: a made widget goes to the bin as a
close sends it, a placed one goes back as it stood. A redo takes again the newest step
taken back: a made widget comes back as I kept it (its place, its size, its turn, its
depth among my children), a placed one as its gesture left it. A step recorded after an
undo drops the redo. Neither acts while a stroke is open on me.*

```coffee
  # Have I a step to redo?
  # scripting API
  canRedo: ->
    !!@_surfaceHistory?.canRedo @

  _undoNoSettle: ->
    throw new Refusal "Nothing\nto undo"  unless @canUndo()
    throw new Refusal "A stroke is\nunder way"  if @aStrokeIsOpenOnMe()
    step = @_surfaceHistory.takeForUndo @
    return @_swapPlaceOfNoSettle step  unless step.made
    taken = step.widget
    # the whole place it stands at, kept for its redo: read before the close takes it off me
    step.kept = place: @placeOf(taken), aspects: @_placeAspects()
    focus = world.editorFocusWdgt
    heldTheFocus = focus? and taken._enclosingIslandFigure().isAncestorOf focus
    taken._closeNoSettle()
    world._setEditorFocusNoSettle @  if heldTheFocus
    return

  # A made widget's figure (the island turning it, if one does) is placed while it is no child of mine yet, so a
  # holder that records its children's places at the add records this one; once it is mine, its whole kept place is
  # put back (_putBackAtNoSettle): the box as I kept it, its record where I keep one, its turn, and its depth among
  # my children.
  _redoNoSettle: ->
    throw new Refusal "Nothing\nto redo"  unless @canRedo()
    throw new Refusal "A stroke is\nunder way"  if @aStrokeIsOpenOnMe()
    step = @_surfaceHistory.takeForRedo @
    return @_swapPlaceOfNoSettle step  unless step.made
    figure = step.widget._enclosingIslandFigure()
    figure._applyMoveTo @position().add step.kept.place.offset
    @_addNoSettle figure
    @_putBackAtNoSettle step.widget, step.kept.place, step.kept.aspects
    step.kept = undefined
    return

  # THE UNDO AND THE REDO OF A PLACED STEP are one act: its widget is put back as the step keeps it, in the aspects
  # the step names, and the step then keeps what the widget had in those aspects, for the next time. The focus stays
  # where it is: on the widget, if its gesture left it there.
  _swapPlaceOfNoSettle: (step) ->
    found = @placeOf step.widget
    @_putBackAtNoSettle step.widget, step.kept.place, step.kept.aspects
    step.kept = place: found, aspects: step.kept.aspects
    return

  # THE ASPECTS OF A PLACE, in the order a put-back writes them: where (the top left), size, turn, and order (the
  # depth among my children).
  _placeAspects: ->
    ["where", "size", "turn", "order"]

  # WHERE `aWdgt`, a widget standing on me, STANDS, as I keep it: its PLACE, a record
  #   offset   its figure's top left from mine (the figure: the island turning it, if one does)
  #   extent   its figure's extent
  #   inner    its own extent (the figure's, but under an island, where a resize is written to the widget)
  #   edges    the record I keep of its box, {left, top, right, bottom} in fractions of mine, where I keep one
  #            (_edgesIKeepOf); undefined elsewhere
  #   degrees  its turn
  #   behind   the child of mine standing right behind its figure; undefined at the very back
  # A place is read at event time, by a gesture before and after it writes and by my undo, so it must not depend on
  # what the cycle has settled: the box is the one ASKED FOR where a write still waits (a handle's writes are
  # deferred), the one applied elsewhere. Any panel answers; whether I keep steps is asked where one is recorded.
  # PUBLIC query: a gesture that moves a widget asks it of the surface the widget stands on (SurfaceHistory.standingOf).
  placeOf: (aWdgt) ->
    figure = aWdgt._enclosingIslandFigure()
    position = figure.desiredPosition ? figure.position()
    extent = figure.desiredExtent ? figure.extent()
    offset: position.subtract @position()
    extent: extent
    inner: aWdgt.desiredExtent ? aWdgt.extent()
    edges: @_edgesIKeepOf aWdgt, figure, position, extent
    degrees: aWdgt.rotationDegrees()
    behind: @children[@children.indexOf(figure) - 1]

  # THE RECORD I KEEP OF `figure`'s BOX, as its four edges, or undefined where I keep none (I consume no record of
  # it: Widget.consumesFractionalGeometryOf; or I have no area to take fractions of). The record that STANDS is read
  # as it is (StretchLayoutSpec.edges), never re-derived from the box it granted, which would drift. Where none
  # stands yet (a provisional one, or none: the fill drain has not recorded it), or one is about to be re-taken (a
  # write waits on the figure, or a re-record was asked for: a handle's drag, WorldWdgt.pendingFractionalReRecords),
  # the edges are the ones the next drain will take: the box about to stand, in my box, by the arithmetic of
  # StretchLayoutSpec.recordFor.
  _edgesIKeepOf: (aWdgt, figure, position, extent) ->
    return undefined  unless @consumesFractionalGeometryOf(figure) and @width() > 0 and @height() > 0
    spec = figure.layoutSpec
    reRecords = world.pendingFractionalReRecords
    waiting = figure.desiredPosition? or figure.desiredExtent? or reRecords.has(aWdgt) or reRecords.has(figure)
    return spec.edges()  if spec?.isStretchElement?() and not spec.provisional and not waiting
    left: (position.x - @left()) / @width()
    top: (position.y - @top()) / @height()
    right: (position.x + extent.x - @left()) / @width()
    bottom: (position.y + extent.y - @top()) / @height()

  # Do places `a` and `b` of one widget differ in `aspect`?
  _placesDifferIn: (aspect, a, b) ->
    switch aspect
      when "where" then not a.offset.equals b.offset
      when "size" then not (a.extent.equals(b.extent) and a.inner.equals(b.inner))
      when "turn" then a.degrees isnt b.degrees
      when "order" then a.behind isnt b.behind

  # PUT `aWdgt` BACK AT `place` IN THE ASPECTS NAMED, inside my undo's or my redo's settle; every other aspect of
  # where it stands stays as it is. Its turn first (an island comes or goes with it, so the figure is read after).
  # Under an island a kept size is written to the widget itself, the island following it. Then the box
  # (_boxToPutBack), which SUPERSEDES what a gesture left waiting on the figure: a write not yet applied (the
  # non-settling cores compare with the applied box, so a kept box equal to it would leave a waiting write to win at
  # the flush) is dropped first, as a holder drops them where it grants a child's box (StretchablePanelWdgt._reLayout).
  # Last the order: its figure back in front of the sibling it stood in front of, where that one is a child of mine
  # still.
  _putBackAtNoSettle: (aWdgt, place, aspects) ->
    if aspects.includes("turn") and aWdgt.rotationDegrees() isnt place.degrees
      aWdgt._setRotationDegreesNoSettle place.degrees
    figure = aWdgt._enclosingIslandFigure()
    if aspects.includes("where") or aspects.includes("size")
      if aspects.includes("size") and figure isnt aWdgt
        aWdgt.desiredExtent = undefined
        aWdgt._setExtentNoSettle place.inner
      box = @_boxToPutBack aWdgt, figure, place, aspects
      figure.desiredPosition = undefined
      figure.desiredExtent = undefined
      figure._setBoundsNoSettle box
    if aspects.includes("order") and figure.moveToStandInFrontOf place.behind
      # cross-invalidation-sanctioned: z-order structural verb -- I moved this child among my children, and the
      # repaint of what moved is the child's own to ask (the shape of Widget.bringToForeground's)
      figure._fullChanged()
    return

  # THE BOX TO PUT `figure` BACK AT: the kept offset and extent for the aspects named, the ones it stands at for the
  # others. Where I keep a record of it now and kept one then, the record is stated again from the same mix (the
  # kept near edges, the kept spans; the kept record whole where both are named) and the box is the one I grant from
  # it at my size now (_boxMyRecordGrants), so a widget goes back to its place on me however I was resized since; the
  # re-record a gesture asked for is answered by it. Where I keep a record now and kept none then, the record is
  # re-taken from the box after the flush, as after a handle's drag.
  _boxToPutBack: (aWdgt, figure, place, aspects) ->
    now = @placeOf aWdgt
    offset = if aspects.includes("where") then place.offset else now.offset
    extent = if aspects.includes("size") then place.extent else now.extent
    box = @position().add(offset).extent extent
    unless now.edges? and place.edges?
      world.pendingFractionalReRecords.add aWdgt  if now.edges?
      return box
    near = if aspects.includes("where") then place.edges else now.edges
    span = if aspects.includes("size") then place.edges else now.edges
    edges = near
    unless near is span
      edges =
        left: near.left
        top: near.top
        right: near.left + (span.right - span.left)
        bottom: near.top + (span.bottom - span.top)
    spec = figure.layoutSpec
    unless spec?.isStretchElement?()
      spec = new StretchLayoutSpec
      figure._setLayoutSpec spec
    spec.restate edges
    world.pendingFractionalReRecords.delete aWdgt
    world.pendingFractionalReRecords.delete figure
    @_boxMyRecordGrants spec, box

  # THE BOX MY RECORD `spec` GRANTS a child about to stand at `box`: its PLACE alone, along each axis whose near
  # edge is recorded inside me (a positive fraction), its extent kept -- what the desktop grants from a record
  # (Widget._moveInDesktopToFractionalPosition says why an edge recorded outside is left alone). A surface that
  # scales what it holds grants the whole box (StretchablePanelWdgt).
  _boxMyRecordGrants: (spec, box) ->
    x = if spec.leftFraction > 0 then @left() + Math.round(spec.leftFraction * @width()) else box.left()
    y = if spec.topFraction > 0 then @top() + Math.round(spec.topFraction * @height()) else box.top()
    new Point(x, y).extent box.extent()
```

`noteWidgetMadeOnMe`'s last statement becomes
`(@_surfaceHistory ?= new SurfaceHistory).recordMade aWdgt`, and its comment's
"(SurfaceHistory.record)" becomes "(SurfaceHistory.recordMade)". Beside it (U2):

```coffee
  # A WIDGET WAS PLACED AGAIN ON ME by a person's gesture, `aWdgt`, which stood on me at `placeBefore` (placeOf) when
  # the gesture began and stands on me still: the hand dropped it back on me (ActivePointerWdgt.drop), or a handle's
  # drag moved, resized or turned it (HandleWdgt.endOfNonFloatDrag); both tell me through
  # SurfaceHistory.notePlacedAgain. The step keeps, of where it stood, the aspects the gesture changed, so an undo
  # puts those back and leaves alone what something else changed since. A gesture that changed none (a drag dropped
  # back in place, a handle at its target's least size) is no step. Kept where noteWidgetMadeOnMe keeps a made
  # widget, and no step is made of a window standing on the desktop (FrameWdgt.isTopLevelWindow): a window is moved
  # and sized all the time, and the keys after it act on what the person works in. A window nested on a page is
  # content there, and its move is a step. PUBLIC notification with no effect but the record.
  noteWidgetPlacedOnMe: (aWdgt, placeBefore) ->
    return  if aWdgt.isTopLevelWindow?()
    return  unless @takesMarks() and not @keepsMarksAsPaint()
    placeNow = @placeOf aWdgt
    aspects = @_placeAspects().filter (aspect) => @_placesDifferIn aspect, placeBefore, placeNow
    return  if aspects.length is 0
    (@_surfaceHistory ?= new SurfaceHistory).recordPlaced aWdgt, place: placeBefore, aspects: aspects
    return
```

`src/authoring/StretchablePanelWdgt.coffee`:

```coffee
  # I scale what I hold: my record of a child grants its whole box (my _reLayout's own grant)
  _boxMyRecordGrants: (spec, box) ->
    spec.grantedBoundsWithin @bounds
```

Where §7's rulings live in this code: D1 is the first line of `noteWidgetPlacedOnMe`; D2
is the absence of any icon test there; D3 and D4 are `"turn"` and `"order"` among
`_placeAspects` (and B.3 serves D4); D5 is the `aspects.length is 0` line.

### B.5 The hand: `src/ActivePointerWdgt.coffee`, and one line of `Widget`

`drop` scores 14 on the cognitive-complexity ratchet, whose ceiling is 15 (MEASURED,
`fg cc src/ActivePointerWdgt.coffee`; `grab` scores 5). **Add no branch to `drop`**: that is
why every test of the tell lives in `SurfaceHistory.notePlacedAgain`.

The field, beside `carryingANewWidget`:

```coffee
  # WHERE WHAT I CARRY STOOD when a person lifted it (SurfaceHistory.standingOf: its surface, the widget, its place
  # there), or undefined: read before the lift resolves the figure that comes onto me (noteAboutToLift), kept by the
  # grab only if it is of the very widget grabbed, read and cleared by the drop, which tells that surface if the
  # widget stands on it again, so its undo can put the widget back.
  liftedFrom: undefined
```

The method, before `liftAsADragLifts`:

```coffee
  # A PERSON IS ABOUT TO LIFT `aWdgt` onto me: I keep where it stands (liftedFrom) now, since the lift may pick it
  # out of a turned holder into a fresh island that stands nowhere (Widget._resolvePickUpFigure), and nothing then
  # says which surface it stood on. Told by a person's two lifts, each before it resolves the figure: a drag's
  # (liftAsADragLifts) and the menu's "Pick up" (Widget.pickUpMenuAction). A program's pickUp tells nothing, and its
  # move is no step. PUBLIC notification.
  noteAboutToLift: (aWdgt) ->
    @liftedFrom = SurfaceHistory.standingOf aWdgt  unless @isThisPointerFloatDraggingSomething()
    return
```

In `liftAsADragLifts`, between `return undefined  unless switched?` and the comment above
`figure = switched._resolvePickUpFigure()`:

```coffee
    @noteAboutToLift switched
```

In `grab`, right after `@carryingANewWidget = not aWdgt._dropPolicyProxy().parent?`:

```coffee
      # where it stood is kept only if a person's lift of this very widget read it (noteAboutToLift)
      @liftedFrom = undefined  unless @liftedFrom?.widget is aWdgt._dropPolicyProxy()
```

In `drop`, right after `@carryingANewWidget = false`:

```coffee
      # where what I carry stood when a person lifted it, read and let go of now (liftedFrom)
      stood = @liftedFrom
      @liftedFrom = undefined
```

and at its end, after the made tell and before the final `return`:

```coffee
      # A WIDGET THAT STOOD ON A SURFACE WHEN A PERSON LIFTED IT, AND STANDS ON THAT SURFACE AGAIN, was placed again
      # there, which hears of it so that its undo can put it back (PanelWdgt.noteWidgetPlacedOnMe). Asked once the
      # reactions above are over, as the made tell is: one that landed elsewhere, or died, is no step.
      SurfaceHistory.notePlacedAgain stood
```

In `_forgetGestureBookkeepingNoSettle`, beside the two it already clears:

```coffee
    @liftedFrom = undefined
```

`buildSystem/check-complexity-ratchets.js`, `METHOD_CEILINGS`: `ActivePointerWdgt` 97 → 98
with the dated reason of U2.

`src/basic-widgets/Widget.coffee`, `pickUpMenuAction` (no new member; its comment gains one
sentence: the hand is told where I stand before the figure is resolved):

```coffee
  pickUpMenuAction: ->
    world.hand.noteAboutToLift @
    @_resolvePickUpFigure().pickUp()
```

### B.6 The handles: `src/HandleWdgt.coffee`, and one line of the toolkit

Fields, beside the rotate gesture's two:

```coffee
  # A DRAG OF MINE IS UNDER WAY, from its first sample to its end, and WHERE MY TARGET STOOD as it began
  # (SurfaceHistory.standingOf). Both at rest between drags (false, undefined), so nothing to serialize, and no
  # reference outlives the drag: every drag that begins reaches its end (endOfNonFloatDrag).
  _dragUnderWay: false
  _targetStoodAtDragStart: undefined
```

The method, before `nonFloatDragging`:

```coffee
  # A DRAG OF MY TARGET BEGINS: where it stands is read now, before the drag's first write, so the surface it stands
  # on can be told at the drag's end what the drag changed (endOfNonFloatDrag). Read at the drag's first sample,
  # never at the press: a press that drags nothing reaches no end, and the read would outlive it. The press's raise
  # has happened by then, so the order read is the one the press left. PUBLIC: a program that changes my target as
  # my drag does says it too, before its change (the macro toolkit's script mode, src/macros/CLAUDE.md "Drive mode").
  noteDragOfMyTargetBegins: ->
    @_dragUnderWay = true
    @_targetStoodAtDragStart = SurfaceHistory.standingOf @target  if @target?
    return
```

First line of `nonFloatDragging`:

```coffee
    @noteDragOfMyTargetBegins()  unless @_dragUnderWay
```

`endOfNonFloatDrag` (its comment gains: *and the surface my target stands on hears what
the drag changed, so its undo can put it back; told after the re-record is asked for, so
the place read is the one about to stand*):

```coffee
  endOfNonFloatDrag: ->
    stood = @_targetStoodAtDragStart
    @_targetStoodAtDragStart = undefined
    @_dragUnderWay = false
    world.pendingFractionalReRecords.add @target  if @target?
    SurfaceHistory.notePlacedAgain stood
```

`src/macros/MacroToolkit.coffee`, `_dragHandleByScript`, in its queued action:

```coffee
      target = handle.target
      target.bringToForeground()
      # the drag's first sample: where the target stands, read before the change (HandleWdgt.noteDragOfMyTargetBegins)
      handle.noteDragOfMyTargetBegins()
      # what the drag asks of the target, by its public setters, at event time
      change target
      handle.endOfNonFloatDrag()
```

---

## Appendix C. Start prompt for the executing session

```
Execute the plan Fizzygum/docs/plans/undo-of-moves-and-resizes/undo-of-moves-and-resizes-plan.md,
cold. Workspace: /Users/davidedellacasa/code/Fizzygum-all (three sibling git repositories:
Fizzygum, Fizzygum-tests, Fizzygum-builds). You have no context but the files.

FIRST
1. Read /Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md, Fizzygum/CLAUDE.md and
   Fizzygum-tests/CLAUDE.md. Their rules bind you.
2. Read the plan whole. Its §0.5 is your protocol; its §7 is the owner's rulings.
3. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. Expect clean repositories at or
   after Fizzygum 56da9803 and Fizzygum-tests 5c9bd1ba82. If the source moved since, re-read
   every method the plan names before trusting a quoted body: names are the authority.
4. §7 is RULED: on 2026-12-24 the owner took every recommendation, rows D1 to D10. Build
   the first option of each row and nothing of the declined one. A question §7 does not
   answer stops you: ask, do not pick.

THEN execute §8's units U0 to U4 in order. One unit is one commit in each repository it
touches. Each unit closes on a green `fg presuite`, launched in the background with a log,
never piped, never polled in a loop. LOOK at every new or changed picture, a passing
test's too.

GRANTS
1. One dated raise of ActivePointerWdgt's method ceiling, 97 to 98, in
   buildSystem/check-complexity-ratchets.js, for noteAboutToLift (U2), its reason beside the
   number as the plan words it. No other ceiling moves: no new member on Widget, WorldWdgt
   or FrameWdgt, and no new sanctioned settling call (38 of 38 are used).
2. A dated cognitive-complexity record only if a function the plan edits passes 15, with its
   reason; never a restructuring of grab or drop to avoid one. drop stands at 14: add no
   branch to it.
3. The claims of the three existing tests the plan names may be rewritten as it says
   (SystemTest_macroUndoTakesBackAWidgetMadeOnASurface,
   SystemTest_macroAMadeWidgetIsAStepOnlyWhereItIsKept,
   SystemTest_macroUndoSkipsAMarkThePersonMoved), and the serialization rig's two list names
   renamed. And a fourth, for row D10: claim (5) of
   SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget, and its (6) re-derived, as
   U2 says. Any other existing test that fails is a finding: stop and report it.
4. References: capture those of the new tests (dpr 1 and 2, mouse and finger), and
   recapture an inspector picture only where its sole difference is the member list shifted
   by a member this plan adds, each looked at first with `fg diffpage`. Any other picture
   that moves is a finding. No mass recapture.
5. Docs are part of each unit: the class comments as the plan words them, and at U4 the
   architecture docs, BACKLOG and the survey it lists.

LIMITS
- Ask before EVERY commit (show the summary and the message, wait) and before any push.
  Commit messages through `git commit -F <file>`. Never `git stash`. Never edit
  Fizzygum-builds. Never aim a recursive delete at Fizzygum-builds/latest/js/tests.
- Reuse what exists: one history per surface, one order, one resolver
  (WorldWdgt.undoSubject: one edit, its order, as §4.11 has it; nothing else of it). Do
  not reopen the plan's §11 or the closed plan's §10 without new evidence.
- Two fix shapes failing for one fault: stop and report, do not try a third.
- Out of scope, file and do not build: a move between two surfaces, a delete as a step, one
  history class, arranging containers, program calls, a size dot on a mark.

AT THE END (U4): the four audits by test name, the docs, `fg doc-narration`, ONE
`fg gauntlet`, the close-arc ritual. Report what the plan did not foresee in an "As built"
section.
```

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The closed items, moved VERBATIM from `docs/BACKLOG.md`, ticked, with what closed each after it.

- [x] **A slide's only widget, dragged after the window was resized, comes back another size** — the lift empties the page, which gives up its proportions (plan, "As built") — RULED 2026-12-24: a page keeps them while its last widget is on the hand, a small unit — reachable, medium.
  Filed under this plan's residue. CLOSED 2026-12-25, as ruled: a page asks the hand whether a child leaving it is the
  one a person is lifting (`ActivePointerWdgt.isLiftingOff`, read from the lift's own record, `liftedFrom`) and keeps
  its proportions then; the hand's drop tells the page the lift is over (`_reactToChildLiftEnded`), and the page gives
  them up if it still holds no widget (`StretchablePanelWdgt._giveUpProportionsIfEmpty`). MEASURED on a scene like
  "As built"'s (a rectangle 200 x 130 on the page, the window then made 200 narrower and 40 shorter): the page stays
  653 x 422 under the lift, and the widget comes back 158 x 103 where it stood (158 x 122 before); carried off to the
  desktop, the page fills its room at the drop, not at the lift. A program's `pickUp`
  tells the hand nothing, and the page it empties takes its room at once, as before. No existing test noticed; pinned
  by `SystemTest_macroAPageKeepsItsProportionsWhileItsLastWidgetIsCarried`, each half of the rule planted away and
  its claim seen failing. `ActivePointerWdgt`'s method ceiling 101 to 102, for the one question.
