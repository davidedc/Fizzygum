# Unification opportunities — a survey of candidate arcs, by win and effort

> **PLAN ONLY. Written to be read and executed COLD by an LLM/engineer with ZERO prior context.**
> This is a SURVEY of thirteen candidate arcs and a list of small tidy-ups, authored 2026-12-22
> on the owner's request and ordered by win against effort. Each item is a proposal with its
> evidence. Nine of the thirteen are done or closed (§2 to §7, §9, §12 and §13), one the owner
> declined (§8), and the small tidy-ups are closed; the last part of §1, §10 and §11 each wait
> on a ruling (STATUS, below).
>
> **Relation to the earlier surveys.** The four cleanup surveys
> (`docs/archive/top-10-cleanups-plan.md` and its rounds 2 to 4, 2026-11-11 to 2026-11-15) asked
> what is duplicated, dead or unmeasured. This one asks a different question, on the model of
> the marks-as-widgets arc (`docs/archive/marks-as-widgets/marks-as-widgets-plan.md`, closed
> 2026-12-22): where is one concept answered by two mechanisms, and where is a behaviour that
> could reach every widget kept inside one class or one app. Nothing here repeats an item of the
> four. Nine items take up, or bear on, something already filed in `docs/BACKLOG.md` or in an
> open plan, and each says which (§1, §5, §6, §7, §8, §9, §10, §11, §12).
>
> **STATUS (2027-01-01).** Authored and filed 2026-12-22. §1's step 1 is done, and of its
> step 2 a move, a resize and a turn within one surface, and a delete; §2, §3, §4 and §9 are
> done, and §5's first run (5a), by
> `docs/archive/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md`; of its second run
> (5b) the owner declined pick-then-press on 2026-12-27, and what remained within today's click
> and drag is done (2026-12-27), by
> `docs/archive/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md`;
> §8 the owner declined on 2026-12-28, from pictures of it and before any plan (its section has
> what was measured);
> §6 the owner ruled on 2026-12-28 as a table of commands, and its first slice (the text's
> commands and the toolbars' property tools) is done (2026-12-29), by
> `docs/archive/commands-as-rows/commands-as-rows-plan.md`;
> what §1 left (a move between surfaces, one history class) the owner ruled on 2026-12-29, and
> it is done (2026-12-29), by `docs/archive/one-order-of-undo/one-order-of-undo-plan.md`;
> §7 the owner ruled on 2026-12-30 (the screen's edges take docks, the desktop makes room, any
> window docks there, 8 px in from the edge), and it is done (2026-12-30), by
> `docs/archive/screen-edge-docks/screen-edge-docks-plan.md`;
> §13 the owner ruled on 2026-12-30 (a widget drives another because it has a value, not
> because of its parent class; the switch button gains it; a program asks a widget for its
> wiring), and it is done (2026-12-31), by
> `docs/archive/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`;
> §12 the owner ruled on 2026-12-31 (a node's formula is the expression alone; the shared
> formula code is core), and it is done (2027-01-01), by
> `docs/archive/node-as-cell/node-as-cell-plan.md`;
> the rest of §6 (the other menus) the owner closed on 2027-01-01, a census having found almost
> no menu command stated twice (its section has the numbers);
> §14's small tidy-ups are closed (2027-01-01): nine done, two found to need nothing, three not
> taken (its table says why);
> what is left waits on the owner: the last part of §1's step 2, §10 and §11. The owner asked for a survey of opportunities "organised by win / effort"; which items are taken, and in
> what order, is the owner's to say. §19 has the order this survey suggests.
>
> **Mandate.** This is a survey, so it changes no code. Each item aims at REMOVING a second
> mechanism or a class-shaped special case, so that one behaviour reaches every widget, surface
> or tool; where an item stops short of that, it says why. Fewer lines is not the aim: §0 has
> the measurement that says why not.
>
> **Baseline.** Every number below was taken on 2026-12-22 on the tree of Fizzygum `0fae6afa`
> and Fizzygum-tests `91ea8bdd26` (both clean; 660 SystemTests; the last gauntlet green at 34 of
> 34 legs the same day). Line numbers drift: the method name or the quoted code is the
> authority, and every item carries the command that re-measures it. Statements are labelled
> **MEASURED** (the authoring session ran a command on that tree), **READ** (the authoring
> session read the code or the document), **REPORTED** (one of the eight read-only
> investigations of §0 read it, and the authoring session did not read it again: a strong lead,
> to be read before anything is built on it) or **UNVERIFIED** (a hypothesis the item's first
> step must test). A count of tests is a count of test DIRECTORIES, of the 660, that name a
> word, taken with the command in §18.

---

## 0. Orientation

**The project.** Fizzygum is a CoffeeScript GUI framework drawn on one `<canvas>`. Three sibling
git repos sit under an umbrella directory `Fizzygum-all/` (itself a small private repo of
workspace tooling): `Fizzygum/` (source, build, and the `fg` workflow wrapper), `Fizzygum-tests/`
(the SystemTest suite, the Automator harness and the headless rigs) and `Fizzygum-builds/`
(generated output). Read `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` before touching
anything. Every class is one file and a global; there are no imports and no mixins.

**The arc this survey takes as its model.** Until 2026-12-19 a paint tool was a recipe object,
a drawing wore a transparent "glass" child that took the pointer, and painting worked on a
drawing only. The marks-as-widgets arc made three moves:

1. **A tool became a widget class** (`MarkWdgt` and its twelve subclasses), and a stroke an
   instance of it.
2. **The hand lays the stroke** (`ActivePointerWdgt.strokeHostOf` and the hosted stroke) on any
   surface that answers `takesMarks`, so no surface needs a layer of its own to catch the
   pointer.
3. **The surface says what becomes of the finished mark** (`keepsMarksAsPaint`): a drawing
   takes it as paint, every other surface keeps it as a widget.

What went: the glass (`CanvasGlassTopWdgt`) and the recipe classes. What multiplied: painting on
the desktop, a slide, a dashboard and a plain panel; a kept mark that is moved, resized,
recoloured and saved as any widget is; undo off a drawing.

**What it cost, measured.** The owner's recollection was that the arc also left less code. It
did not. MEASURED, on `src` without `src/macros`, from `f3a5ddc6` (the commit before the arc's
plan) to `0e540c23` (its last code commit): non-blank non-comment lines went from 39,635 to
40,651 (1,016 more, 2.6%), all lines from 90,780 to 93,518, and `.coffee` files from 602 to
607; `git diff --shortstat` over `src` reads 76 files, 4,964 insertions, 2,128 deletions. So the
win of such an arc is counted in mechanisms removed and in the places a behaviour reaches, and
this survey ranks by those two, never by lines. Re-measure: §18.

**Three reframes the findings share.**

1. **A behaviour answered by a class or a registration, where the hand, the surface or the
   focus could be asked.** Undo off a drawing takes back marks, though its history names no
   mark (§1). Keys go to whoever registered (§3). A fresh widget comes from one of 25 classes
   through a lid (§5). A Maker's kind is a class (§8). Driving a wire is inherited (§13).
2. **A second mechanism beside one that already does the job.** Two names for one surface
   answer (§2), the tooltip's own timer (§4), each control's own drag (§9), the sheet's own
   scrolling (§10), the drawing's own scaling (§11), the node's own formula evaluator (§12).
3. **One thing declared once per place it shows.** A command is a menu row, a tool cell and a
   chord (§6); a product and its size are stated up to four times (§5); a widget made without
   its constructor is finished by two hooks with one body (§14).

**How the list was made.** A read of the month's 291 commits and of its arcs; the marks plan;
`docs/architecture/design-principles.md`, `regularity-principles.md`, `input-and-gestures.md`
and `toolbars.md`; `docs/BACKLOG.md`; `docs/archive/INDEX.md` for case law. Then eight
read-only investigations, one area each, each asked for an inventory of the mechanisms, the
duplicates and the trapped behaviours, candidate shapes, and the archive's rulings on them:

| # | Area | Items that draw on it |
|---|---|---|
| I1 | Undo and history | §1 |
| I2 | Creation: creators, templates, tool cells, apps, dev menus | §2, §5 |
| I3 | Buttons and commands; lists of rows | §6, §14 |
| I4 | Content that scales; widgets that hold a raster | §11, §15 |
| I5 | In-place drags; decorations; bubbles and tips | §4, §9, §14, §15 |
| I6 | Scrolling; the text family; containers | §10, §14, §16 |
| I7 | References; copy against save; pins, nodes and cells | §12, §13, §14 |
| I8 | Behaviours trapped in one app | §1, §3, §8, §15, §16 |

The authoring session then re-checked, by command, the countable claims behind every ranked
item. A candidate was dropped if a ruling bounds it (§17) or if its area turned out to be one
mechanism already (§16).

**Order.** Win against effort, the high wins at small effort first. **Win:** High means a
behaviour reaches a whole new set of widgets or surfaces, or a layer goes; Medium means a second
mechanism goes and something is gained by it; Low means a name or a duplicate goes. **Effort**
is an ESTIMATE in working days for the whole item, its verification runs included, and none is
measured: Small is up to a day, Medium two to four days, Large an arc of its own (a week or
more, with its own plan and a prototype first).

---

## 0.5 Cold-execution protocol

1. **This document is a menu, not a script.** Pick ONE item. Items are independent except
   where one names a dependency: §2 is the first unit of §5; §1's third step serves its first
   two; §15's "one raster holder" needs §11.
2. **Re-measure first.** Run the item's re-measure command and compare with the numbers here.
   If they differ materially, the tree moved: read the code again before trusting the shape.
3. **Items marked "owner ruling first" stop at the ruling.** Present the evidence and the
   options; do not start the code.
4. **A Small item is done from this file as one unit. A Medium or Large item becomes its own
   plan** in `docs/plans/` (the `author-plan` skill, `docs/README.md`'s filing rules), after an
   investigation and a prototype that changes NO source, as the marks plan had (its §0.4 and
   Appendix A): a probe under `Fizzygum-tests/.scratch/` that drives the built harness page and
   proves the shape before any class moves. The item's line in `docs/BACKLOG.md` then points at
   the new plan, and this survey's line for it is removed.
5. **Read the case law the item names, and §17, before designing.** An archived rejection is
   reopened by the owner only.
6. **Verify with the shared protocol in §18**, plus whatever the item adds.
7. **Never commit or push without the owner's approval.** Present a summary and the proposed
   commit message and wait.
8. **`fg` runs one long operation at a time.** If `fg status` shows a RUNNING verdict, do not
   edit sources or run a build.

---

## The list at a glance

| # | Unification | Win | Effort (estimate) | What goes | What multiplies | Owner ruling first | Already filed |
|---|---|---|---|---|---|---|---|
| 1 | Undo takes back any widget that arrives on a surface | High | Small (step 1); Medium (step 2) | The mark-only meaning of a surface's history; later, three stack classes become one | Undo and redo on the desktop, a slide, a dashboard, for every widget class | Step 2 (who owns a move's step) | "Undo in the other apps" |
| 2 | One surface answer for "keep it, or take its picture" | Low | Small | One of two names | The one question a drop, a stroke and (§5) a creation all ask | No | No |
| 3 | Keys and the clipboard go to the focus | High | Medium | The set of registered key receivers and its three bookkeeping lines | Delete, arrows, copy and paste on a selected widget, a document item, a closed cell | Yes (the clipboard line on the BACKLOG) | No |
| 4 | The tooltip is a declared, reconciled affordance | Medium | Small to Medium | The only wall-clock timer among the widgets, its registry, ten teardown calls, a fork that keeps tests off the product path | One way to float a label by a thing | No | No |
| 5 | Creators and templates are tools in the hand | Very high | Large (5a alone: Medium) | The tool cell's lid, the creator's own placement search, the hand's Template arm, 25 declaration classes | Any widget class drawn out by its box, at a chosen size, on every surface that takes marks | Yes (pick-then-press) | "Any widget class drawn out by its box"; `plans/creation-and-templates-plan.md` |
| 6 | A command is declared once | High | Large | Three declarations of each command; most of 17 property-tool classes | Any widget's command on any toolbar; chords shown in menus; a program runs one by its words | Yes (an arc of its own) | "Menus as data" |
| 7 | Docking is a host's ability, not the window's | Medium to High | Medium to Large | 515 lines of docking inside the window class become a seam | A toolbox docked at a screen edge; any container as a dock host | Yes (the world's arrange precedence) | "T5 — desktop-edge docking"; the docking family line |
| 8 | A Maker kind is data; its bands follow its surface | Medium to High | Medium | Three 20-line classes and the hand-written band lists | A slide and a dashboard dock the toolbox, the colour band and the text bar | Yes (which bands a kind wears) | "Toolbars for the Slides and Dashboards apps" |
| 9 | A control's drag is the hand's fifth declared meaning | Medium | Medium | Seven handler preambles, two anchor copies, three differently named script twins | A remote handle for any control; one scripted drag for all | No | Partly (a touch grip for every split) |
| 10 | The sheet is a plane in a viewport | Medium to High | Large | The sheet's own wheel, limits, pins and follow | Finger scroll on the sheet; rest points and a virtual plane for lists and the notebook | Yes (a "do not re-attempt" to lift) | "finger scrolling for the spreadsheet" |
| 11 | A scaled drawing is a 1:1 drawing in a scale-to-fit island | Medium | Large | The "grid is not the plane" concept and its four spellings | Any widget shown fitted to a box by one policy | Yes (a new island policy) | "Pinch-to-zoom…"; "A widget dropped on a scaled drawing lands resampled" |
| 12 | A calculating node is a cell outside a sheet | Medium | Medium | A second formula evaluator and a second editor | Helpers, time, error values and live widget outputs in a free-standing node | Yes (the notebook's D1 to D4) | The notebook proposal |
| 13 | Every widget with a value can drive a wire | Medium | Medium | "To drive, extend `ControllerWdgt`" | A toggle, a scroll position, a field or a sheet drives others | Yes (wires on `Widget`) | No |

§14 lists fourteen small tidy-ups, §15 the larger candidates the investigations found and this
survey does not rank.

---

## §1. Undo takes back any widget that arrives on a surface

**Win** High. **Effort** Small for step 1, Medium for step 2, Medium for step 3.
**Owner ruling first:** step 2.
**STATUS: step 1 is DONE (2026-12-24), by its own plan,**
`docs/archive/undo-of-made-widgets/undo-of-made-widgets-plan.md`, the authority for step 1
where the two differ (what counts as newly made, the three rules about the focus).
**Of step 2, a move, a resize and a turn within one surface are DONE (2026-12-24), by their own
plan,** `docs/archive/undo-of-moves-and-resizes/undo-of-moves-and-resizes-plan.md`, the
authority for that part: there a step keeps what its gesture changed of a widget's place on its
surface, not a `situation()`. **A delete is a step too (2026-12-26), by §3's plan,**
`docs/archive/keys-to-the-focus/keys-to-the-focus-plan.md` (its unit U2: a person's
close is a step of the surface, and Undo puts the widget back). **A move between surfaces and
step 3 are DONE (2026-12-29), by their own plan,**
`docs/archive/one-order-of-undo/one-order-of-undo-plan.md`, the authority where the two differ
(past step 3's one class it gives a page ONE ORDER of undo across its keepers, and a move
between surfaces is one step kept by both). A container that places its children is open, and
stays here. What follows is the item as surveyed, before step 1.

**In plain words.** On a slide or the desktop, Undo takes back the last mark a paint tool left.
It does not take back a widget a person has just added there from a toolbar, though the record
it keeps would serve for any widget. Let every arrival be told to that record.

**What a person sees.** Today: drag a text box or a rectangle out of a toolbar onto a slide and
press Undo, and nothing happens; click the empty page and press it again, and the last painted
mark goes instead, the new widget staying. After step 1: the same Undo takes the new widget
back (to the bin, as an undone mark goes), Redo puts it back where it stood, and marks and
added widgets are taken back in the order they were made, on the desktop, a dashboard and a
plain panel as on a slide. Typing and a drawing's paint steps undo as they do now. A move, a
resize, a recolour and a delete still do not undo until step 2.

**Evidence.**
- MEASURED: `src/MarkHistory.coffee` is 103 lines, and no code line of it names a mark class or
  makes an `instanceof` test.
- READ: of a kept widget it uses only whether it is destroyed, whether it still stands on the
  surface (`_parentThroughIslands`), whether it rests in the bin or on the shelf, and its
  offset on the surface. Undo closes the widget to the bin; redo adds it again at the kept
  offset. It keeps the last 100, the undo list only (REPORTED).
- MEASURED: it has one teller. `MarkWdgt.finishAt` ends in `surface.add @` and
  `surface.noteMarkKept @`; `PanelWdgt.noteMarkKept` is the only definition.
- REPORTED (I1): the PROTOCOL is one already: `canUndo`, `canRedo`, `undo`, `redo`; one
  resolver, `WorldWdgt.undoSubject`; one key route, `focusVerbForKey` and
  `processKeyDownAsFocusVerb`, the chord read once in `CaretWdgt.historyVerbFor`; one pair of
  cells, `UndoButtonWdgt` and `RedoButtonWdgt`, shipped in Draw's toolbox only. The STORES
  behind it are three:

  | | Text | Drawing | Marks on a surface |
  |---|---|---|---|
  | Where | `StringWdgt` (its undo methods), `CaretWdgt`, `TextEditingState` | `DrawingHistory` (85 lines), `StretchableCanvasWdgt` | `MarkHistory`, `PanelWdgt` |
  | A step | a whole-state snapshot (text, slot, selection) | a self-inverse swap: a pixel rectangle, or a whole painting with its grid and extent | the mark widget itself |
  | Bound | none | 32 MB across both lists | 100 marks |
  | Linear | yes | yes | no: it skips a mark moved off and drops a destroyed one |
  | Saved or copied | yes | no | no |
  | A flip of the answers | told (`_changingUndoHistory`) | told (`_changingMyHistory`) | derived by the world each cycle |

- REPORTED (I1): duplicated between them: the flip wrapper twice, near identical (`StringWdgt`
  and `StretchableCanvasWdgt`); a two-list stack three times; the words `"Nothing\nto undo"` at
  three sites and `"A stroke is\nunder way"` at four.
- REPORTED (I1, I8): no undo at all for a sheet's entry (`_writeSourceNoSettle`) or style
  (`setCellStyle`), a move, a drop, a resize, a delete, a widget a creator placed, a wire, a
  text's style set from a toolbar.

**Already filed.** `docs/BACKLOG.md`, "Undo in the other apps 2026-12-12 — a plan to write"
("Only a text and a drawing keep an undo history"), and under the paint plan "Undo and Redo
cells in the other Makers' toolbars". This item is the first, cheap part of that plan and
suggests its shape.

**Unified shape.**
- **Step 1, arrivals.** A surface's history is of the widgets newly MADE on it and kept: a
  mark, and a widget that comes out of a tool cell by a drag or a click. The funnel a drop ends
  in, and a creator's placement, tell it as `MarkWdgt.finishAt` does. A drop of a widget that
  stood somewhere before is a move, and waits for step 2: taken back as an arrival it would go
  to the bin, where a person expects it back where it was. The class takes a name that says so
  (the owner's wording decides it).
- **Step 2, the other step kinds.** A move, a resize and a delete become steps that carry a
  `situation()` (parent and offset).
- **Step 3, one `History` class behind the three stores**, on the drawing's discipline: a step
  holds what it replaced, and undo and redo are the same act. Each keeper contributes its step
  kind and its own rule for when to record.

**What goes.** Step 1: the mark-only meaning, and little else; it mostly adds reach. Step 3:
`DrawingHistory` and `MarkHistory` as separate stack classes, the text's two arrays and three
writers, both flip wrappers, two of the three refusal sites; I1's estimate is about 200 lines
out and 90 in.

**What multiplies.** Undo and redo, by key and by cell, on the desktop, a slide, a dashboard, a
patch panel and a plain panel, for every widget class. The Undo cells in the other Makers'
toolbars gain something to undo. After step 3 a new app's undo is "record a step at the
funnel"; the sheet has exactly two funnels (REPORTED).

**Obstacles and rulings to respect.**
- Step 1 must tell a fresh widget from one that stood somewhere before. UNVERIFIED: the hand
  can tell at the drop that its payload came out of a tool cell; the first step reads it.
- READ: a stroke's release makes the SURFACE the editor focus
  (`ActivePointerWdgt._finishHostedStroke`), which is why Undo finds a mark's history. A drop
  makes the DROPPED WIDGET the focus (`_focusAsAClickOnNoSettle wdgtToDrop`), and
  `WorldWdgt.undoSubject` answers the focus only where it has an `undo` of its own, so right
  after a drop the undo keys do nothing. For step 1 to be felt, an undo must reach the surface
  a focused widget stands on when that widget keeps no history: a change to the one resolver,
  and the owner's to confirm.
- Step 2 needs the owner on a cross-surface move (the step belongs to the source or to the
  target), on a container that places its children (undo restores an index, not a position),
  and on a binned widget's wires (`moveToTrash` severs them and a restore does not rebuild
  them, REPORTED).
- `docs/plans/paint-app-plan.md` D6 chose "Undo A: one history per drawing"; its rejected
  alternatives turned down Undo B (one history per holder) and DEFERRED Undo C (a world-wide
  undo), and D7 ruled out steps that replay a command, since tools are editable code.
- Step 3: text history rides saves and copies and the other two are transient, so one class
  needs a ruling on what a save keeps; `serialization-roundtrip-headless.js` asserts that a
  loaded or copied surface has no history.
- The marks plan's P11 (its "Run C") holds twelve rulings on what an undo skips.
- Two open faults sit in the same code: "An undone mark dragged back by hand out of the bin is
  stuck" and "An undo subject whose canUndo or canRedo throws freezes the world".

**Effort signals.** Step 1 touches `PanelWdgt`, `MarkHistory`, the hand's drop and
`CreatorWdgt`. MEASURED: one test names `MarkHistory`. REPORTED: 16 reach an undo store's
internals and 64 mention undo. A new core class, or a renamed one, moves the code browser's
core list pictures.

**First step.** A prototype with no source change: in the built harness page, drop a widget on
a slide, call the slide's `noteMarkKept` with it by hand, then `undo()` and `redo()`, and see it
go to the bin and come back where it stood.

**Re-measure.** `grep -rn 'noteMarkKept' Fizzygum/src --include='*.coffee'` and
`grep -n 'MarkWdgt\|instanceof' Fizzygum/src/MarkHistory.coffee | grep -v ':\s*#'`.

---

## §2. One surface answer for "keep it, or take its picture"

**Win** Low. **Effort** Small. No owner ruling.
**STATUS: DONE (2026-12-26), by the tooltip's plan,**
`docs/archive/tooltip-declared-affordance/tooltip-declared-affordance-plan.md` (its unit U2), the
authority where the two differ. One name stays, `keepsArrivalsAsPaint`, answered where the
marks' answer was and asked by all five askers; no picture moved. What follows is the item as
surveyed.

**In plain words.** A drawing is asked the same thing under two names: at a drop, "do you
stamp what is dropped on you"; at a stroke's end, "do you keep a mark as paint". Ask it once.

**Evidence.**
- MEASURED: `stampsDroppedWidgets` is answered by `StretchableCanvasWdgt` alone (`-> true`) and
  asked by `ActivePointerWdgt.landingWouldBakeColdText` and by
  `StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets`.
- MEASURED: `keepsMarksAsPaint` is answered by `PanelWdgt` (`false`) and `StretchableCanvasWdgt`
  (`true`) and asked by `MarkWdgt` at three places, `finishAt` among them.
- READ: both ask whether the surface keeps what arrives as a widget or takes its picture into
  its painting, and the same single class says "its picture" to both.

**Unified shape.** One question on a surface, asked at a drop, at a stroke's release and (§5)
at a creation. **What goes:** one name and its answer.

**Risk.** A surface that would answer the two differently. None exists today (MEASURED); the
first step reads the drop's own stamping path in `StretchableCanvasWdgt` to confirm it needs no
second answer.

**Re-measure.**
`grep -rn 'stampsDroppedWidgets\|keepsMarksAsPaint' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`.

---

## §3. Keys and the clipboard go to the focus

**Win** High. **Effort** Medium. **Owner ruling first:** on the clipboard (below).
**STATUS: DONE (2026-12-26), by its own plan,**
`docs/archive/keys-to-the-focus/keys-to-the-focus-plan.md`, the authority where the two differ
(the owner's rulings are its §6.1). A key has one taker: the live caret, else the editor focus
where it takes keys, else the world's own verbs; the set, its serializer membership, its copy
hook and its destroy line are gone. On that route Delete and Backspace send the selected item to
the bin, the arrows nudge it, and Shift with a movement key extends a selection standing in a
text with no caret. The delete of §1's step 2 went with it, since a key that deletes must be one
Undo takes back. The keys act only on an item wearing the selection ring, and on no item of a
document (ruled: that waits for the documents' own undo). Left, each a BACKLOG line under that
plan (its §11): the clipboard, which waits on the product clipboard, as below, and Enter, Escape
and typing on a selected item. What follows is the item as surveyed.

**In plain words.** A key reaches whoever signed up for keys: the text cursor, and every
spreadsheet (each then checks whether it is the one in focus). A selected widget on a slide
hears no key, so Delete, the arrows and copy and paste do nothing there. Send a key to the
thing in focus and let it say what the key does.

**Evidence.**
- MEASURED: `WorldWdgt.pressKey` loops over `keyboardEventsReceivers`, a `Set`. Its members are
  the caret (`@keyboardEventsReceivers.add @caret`) and each sheet
  (`SimpleSpreadsheetWdgt`: `world.keyboardEventsReceivers.add @`). The set is also read by
  `KeyupInputEvent` and `BrowserInputBridge`, kept by a destroy line and a copy hook in
  `Widget`, and named in the `Serializer`'s table of world sets.
- REPORTED (I8): each sheet then filters by `world.editorFocusWdgt is @`.
- READ: a second, newer route exists beside it. `WorldWdgt.focusVerbForKey` asks the undo
  subject for the key's verb, and it answers undo and redo only:
  `verb if verb? and @undoSubject()?[verb]?`.
- MEASURED: cut is `world.caret?.processCut`, paste `world.caret?.processPaste`, and copy reads
  `world.textHoldingSelection()`.

**Unified shape.** One route: the caret if one is live, else the editor focus is asked for the
key's verb (delete, move, copy, paste, undo), as `focusVerbForKey` asks today for two verbs.
The sheet's table of arrows, Tab, Enter and Delete becomes its answer.

**What goes.** The set, its serializer membership, its copy hook and its destroy line.

**What multiplies.** Every selectable thing gains keys: a ringed widget on a slide, an item of
a document, a sheet cell with no edit open. It is also the route a multi-selection would need
(§15).

**Obstacles and rulings to respect.**
- `docs/BACKLOG.md`, "One clipboard a script can write, which also feeds the browser's": copy
  and cut stay gesture-only until a product clipboard exists (owner 2026-12-11). Delete and the
  arrows on a selected widget do not wait on it; copy and paste of a widget do.
- REPORTED: a sheet's "an edit left open resumes" ordering must survive.
- `docs/plans/paint-app-plan.md` rejected a per-widget keyboard receiver for undo in favour of
  the one route (REPORTED); this item goes the same way.

**Effort signals.** About 10 source files (REPORTED). MEASURED: 2 tests name the set.
REPORTED: about 114 press keys.

**First step.** List what each present receiver does with each key, and what a selected widget
should do with Delete and the arrows; the second list is the owner's to rule.

**Re-measure.**
`grep -rn 'keyboardEventsReceivers' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`.

---

## §4. The tooltip is a declared, reconciled affordance

**Win** Medium. **Effort** Small to Medium. No owner ruling.
**STATUS: DONE (2026-12-26), by its own plan but for the labels' plate, done after it,**
`docs/archive/tooltip-declared-affordance/tooltip-declared-affordance-plan.md`, the
authority where the two differ. The hand declares the tip the pointer's rest has earned, the
world shows what is declared, and the timer, its registry, the list of open tips, the ten
calls, the type test and the tests' fork are gone. Both defects named below are fixed, and a
third (a tip left behind by a widget that moves under a still pointer). The half second
is counted from the pointer's last move, not from its arrival: counted from the arrival, a
tip depends on a walk's span, which a test's playback speed compresses (that plan's §5.4).
The plate under the drag's label, its view-only badge and the pin-out labels was left to the owner
as a change of look (that plan's §11), ruled yes the same day from before and after pictures, and
built with no plan of its own (the BACKLOG ledger below). What follows is the item as surveyed.

**In plain words.** Everything else that floats by the pointer (the charging ring, the drag
label, the lock badge, a tool's preview) is worked out fresh each cycle from what the hand is
doing. The tooltip alone runs on a browser timer, and while a test plays it takes a different
path, so no test runs the path a person gets.

**Evidence.**
- MEASURED: `ToolTipWdgt` holds the one `setTimeout` among the widgets (the other four in `src`
  are boot, the SWCanvas refresh and a file save's clean-up).
- READ: `ToolTipWdgt.createInAWhileIfHandStillContainedInWidget` forks on `aTestIsPlaying()`
  and keeps a class-level `ongoingTimeouts`.
- MEASURED: `world.destroyToolTips()` is called at ten sites (`ActivePointerWdgt` six,
  `MacroToolkit` three, `ToolTipWdgt` one); the world keeps a `toolTipsList`;
  `Widget.coffee` holds an `instanceof ToolTipWdgt`.
- READ: the other mechanism is a world child marked `_ephemeralOverlay` and reconciled each
  cycle from a declaration, at the stations `addDragAffordanceWidgets` and
  `reconcileToolFeedback` of `WorldWdgt.doOneCycle`. MEASURED: its users are
  `DragChargingRingWdgt`, `ToolFeedbackWdgt`, the drag label and lock badge in `WorldWdgt`, and
  the pin-out labels of `dev-tools/PinoutsOverlay`.
- REPORTED (I5): those three labels are bare `StringWdgt`s with a hand-set colour and width
  each, a second way to float a label by a thing.

**Unified shape.** The tip is a declaration reconciled per cycle, its wait counted on event
time as `DragChargingRingWdgt` counts its own. The three labels wear the same plate.

**What goes.** `toolTipsList`, `ongoingTimeouts`, `cancelAllScheduledToolTips`, the ten
`destroyToolTips` calls, the `instanceof`, the tests fork.

**Fixed on the way (REPORTED, to verify).** "raising a window puts it over a tooltip that is
showing" (`Widget._bandAboveMe` counts ephemeral overlays, not tooltips), and probably "Under a
finger a tooltip comes up after a tap", if the tip derives from the hand's `restsOn`.

**Obstacles.** A tip's contents may be any widget or canvas (REPORTED). A plate under the drag
label and the pin-out labels moves their pictures. Stale names to take with it:
`createBubbleHelpIfHandStillOnWidget`, `startCountdownForBubbleHelp` (REPORTED).

**Effort signals.** MEASURED: 9 tests name `ToolTipWdgt`.

**Re-measure.** `grep -rn 'setTimeout' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`
and `grep -rn 'destroyToolTips' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`.

---

## §5. Creators and templates are tools in the hand

**Win** Very high. **Effort** Large; its first run (5a) alone is Medium.
**Owner ruling:** pick-then-press DECLINED (2026-12-27); today's click and drag stay.
**STATUS: 5a is DONE (2026-12-27), by its own plan,**
`docs/archive/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md`, the authority where the two
differ. A creator is a row of a product table, and a roster names its products. Where it differs
from the shape below: there are THREE product tables and one reader (`ProductCatalog`), since a
row can stand only in the part of what it makes; `CreatorButtonWdgt` stays, as the one creator
class, and the 25 leaves and `ToolbarCreatorButtonWdgt` are gone; a Template's cell is not
touched; and the demo menus' rows that make a creator's product, five, read the same rows. An
old shadow fault the plan's new test met was fixed first. **5b: PICK-THEN-PRESS IS DECLINED
(the owner, 2026-12-27),** after it was planned in full and before any of it ran: a person who
clicks a cell and sees it only light up does not know a press on a page is owed, and for a
finger no way was found to show what waits. Today's behaviour stays: a click on a cell places
its product, a drag out of it carries one. **What remained of 5b within that is DONE
(2026-12-27), by its own plan,** `docs/archive/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md`,
the authority where the two differ. The twenty pieces of art become rows of the product table,
each made by its row's creator; the lid that copies stays over a widget a person put into a
toolbar; the creator's placement (where a click lands) stays, being today's behaviour; and
that plan's §10 records what was measured of "a click lands by the drop's way in" and why it
is not taken. What follows is the item as surveyed, and its shape (a product as a tool in the
hand, the lid gone, the placement search gone) is the declined one.

**In plain words.** A toolbar cell that gives a text box, a plot or a rectangle works by a
transparent lid over the cell that catches the press and hands out a copy. That lid is a second
glass. The marks arc already taught the hand to draw a widget out on any surface. Let a product
cell choose a tool as a pencil cell does, and let the hand draw the product out by its box.

**Evidence.**
- READ: `src/app-kit/GlassBoxTopWdgt.coffee` (21 lines) is a transparent `CreatorWdgt` laid
  over the tool in a cell (`src/GlassBoxBottomWdgt.coffee`, 239 lines); its product is the
  cell's copy of the tool.
- REPORTED (I2), with the measured parts marked: "a fresh one" has three makers and "where it
  lands" three resolvers.
  - Makers: a creator's recipe (`_createWidgetToBeHandled`); the cell's copy
    (`GlassBoxBottomWdgt.copyOfToolToHandOut`: `fullCopy`, `isTemplate = false`, the tool's own
    extent); the hand's Template arm (MEASURED: `ActivePointerWdgt.liftAsADragLifts`,
    `if aWdgt.isTemplate` … `copy.isTemplate = false`).
  - Resolvers: the drop dispatcher; the creator's own search (MEASURED: `CreatorWdgt` asks
    `acceptsSmartPlacedWidgets` and calls `smartPlace`, which two classes answer,
    `DocumentViewportWdgt` and `StretchableWidgetContainerWdgt`); the mark's climb to a surface
    that answers `takesMarks`.
- MEASURED: 25 creator leaves under `CreatorButtonWdgt` and `ToolbarCreatorButtonWdgt` (27
  files, 367 lines with the two bases); each is a tooltip, an icon appearance and a recipe of
  one to four lines (READ: `TextBoxCreatorButtonWdgt`, `ScatterPlotWithAxesCreatorButtonWdgt`).
- MEASURED: one roster mixes the two kinds. `SlidesToolbarWdgt` lists
  `new TextBoxCreatorButtonWdgt` beside `new RectangleWdgt`.
- MEASURED (2026-12-26, by 5a's plan, its §1.4): a product's size is stated per place. A link
  and a link to a video are 330 × 65 from their creators and 405 × 50 from the demo menus, a
  calculating node's window 260 × 265 and 460 × 400, an empty window 200 × 200 and 300 × 300.
  (The demo menu's scatter plot, 300 × 300, is a bare plot: another thing than its creator's,
  a plot with axes in a window.) REPORTED: a Docs window 370 × 395 from its app and 368 × 335
  from the menu.
- REPORTED (I2): a slide has two filled rectangles, the `RectangleWdgt` template and the kept
  `FilledRectangleMarkWdgt`; the marks plan's §2 names the pair "two mechanisms with nothing in
  common".
- REPORTED (I8): only the paint toolbox keeps its roster as data (`PaintToolbarWdgt._toolFaces`)
  and only it offers "Make my own" and "Remove this tool" (`PaintToolButtonWdgt`, hard-wired to
  mark classes), though the roster's reconcile is on the base, `ToolbarWdgt`.

**Already filed.** `docs/BACKLOG.md`, under the marks plan: "Any widget class drawn out by its
box" (the plan's §11). `docs/plans/creation-and-templates-plan.md` (2026-07-18, design-stage,
owner-gated) owns "the creator zoo"; READ in full, it is partly stale: a class it names is gone,
it counts 14 apps where there are 16, and its two new classes (`FactoryWdgt`,
`ScriptRunnerWdgt`) would stand beside a path the marks arc has since made one. This item is a
better fit, and that plan should be re-validated or retired when this one is taken.

**Unified shape.**
- **5a, rosters as data (the first run, worth taking alone).** A cell is a face and a product
  maker. A template is the plain row (the face is the thing, the product its copy); a creator
  is a row (icon appearance, name, recipe). One product table is read by the toolbars and by
  the "new X" rows of the dev menus, so a product has one size.
- **5b, the product as a tool in the hand.** A product cell is a choice cell, as
  `PaintToolButtonWdgt` is. Press, drag and release draw the product out by its box; a press
  with no travel gives it at its own extent. The surface's one question (§2) says whether it is
  kept or stamped.

**What goes.** 5a: the 25 leaf classes and the two bases as classes. 5b: `GlassBoxTopWdgt`, the
cell's `lid`, `thumbnailClickReceiver` and `actionableAsThumbnail`; `CreatorWdgt`'s placement
search with `acceptsSmartPlacedWidgets` and `smartPlace`; the hand's Template arm, if snippets
and magnets follow; one of the two rectangles.

**What multiplies.** Any widget at a chosen place and size on every surface that takes marks,
and on a drawing as a stamp; a docked toolbox holding the product tool per window; a finger
that draws at once; "Make my own" for a clock, a slider or a plot; the arrivals undo of §1;
scripted strokes of any product.

**Obstacles and rulings to respect.**
- READ: `User.toolClassHeldFor` accepts only a class whose prototype and whose superclass's
  both have `beginOn`, and a holder holds a NAME. REPORTED: about 10 of the 16 widget products
  are compositions with no class of their own, so a name must resolve to a recipe.
- REPORTED: the stroke protocol (`beginOn`, `goTo`, `finishAt`) is fused with paint inside
  `MarkWdgt` (1,816 lines); a product tool needs the protocol without the raster.
- REPORTED: a Docs page is a flow (`DocumentViewportWdgt.smartPlace` appends and scrolls) and
  takes no marks.
- REPORTED: the toolbar creators open a toolbar on the desktop; they are launches, not strokes.
- One click today becomes pick, then press. A tool that stays in the hand needs the owner's
  ruling, as the colour picker's did. Drag-out-of-cell must go with it, or two ways remain.
- `docs/archive/toolbar-template-one-size-plan.md` §8 rejected turning templates into creator
  CLASSES, as boilerplate that removes the classless way to make a tool; 5a goes the other way
  and agrees with it. It deferred, and did not reject, joining the hand's two float arms.
- The marks plan's §10 rejected, inside that arc only, the filled rectangle tool making a
  `RectangleWdgt` ("Its pixels are not the tool's"), a glass over every surface, and a fresh
  instance per hover move.
- 5a: rosters filter lazy-part tools by class existence, and `check-part-edges.js` reads one
  line at a time, so a row that names a plots or maps class lives in its part or is guarded.

**Effort signals.** REPORTED: 5a about 35 source files, 5b about 45 to 50. MEASURED: tests
naming `glassBoxItem` 64, `GlassBoxBottomWdgt` 29, `PaintToolButtonWdgt` 23, a
`…CreatorButtonWdgt` 10, `smartPlace` 7. 5b changes pictures.

**First step.** For 5a, write the product table for one toolbar by hand and compare its rows
with the classes it replaces. For 5b, a prototype with no source change: a probe class with
`beginOn`, `goTo` and `finishAt` that lays a `RectangleWdgt` by its box on a slide, held
through the existing holder.

**Re-measure.** `find Fizzygum/src -name '*CreatorButtonWdgt.coffee' | wc -l`,
`grep -rn 'smartPlace\b\|acceptsSmartPlacedWidgets' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`
and `grep -n 'isTemplate' Fizzygum/src/ActivePointerWdgt.coffee`.

---

## §6. A command is declared once

**Win** High. **Effort** Large. **Owner ruling first:** it is an arc of its own.
**Owner ruling:** a TABLE of commands (2026-12-28), taken as an arc of its own, slice by slice.
**STATUS: the first slice is DONE (2026-12-29), by its own plan,**
`docs/archive/commands-as-rows/commands-as-rows-plan.md`, the authority where the two differ.
Where the ruling differs from the shape below: a command's row stands in a table of commands
(the shape of the creators' product table), not on its subject's class, since one command acts
on several kinds of subject; and `CommandSpec` stays a menu row's bundle, made from a command's
row for one subject. The slice is the text's commands and the toolbars' property tools: the
property-tool classes become rows read by one cell class, and a text's menu builds its command
rows from the same rows. The keyboard's chord table is already data and is left as it is; the
other menus are not touched (the plan's §11 has what a second slice would start from).
**STATUS: the rest is CLOSED (2027-01-01, owner), not taken up: a census found almost no menu
command stated twice.** MEASURED on `43cb3154`, by the menu sweep under an instrument that says
every row a menu is given (22,868 rows of 1,285 menus): 253 distinct actions, 165 of them
offered only by the demo and test menus. Of the other 88, 7 are written in two menus (the
desktop's and a widget's: Inspect, Color…, Test menu, Move all inside, New folder, Code browser,
Dev tools), and about 7 have a surface that is no menu (undo and redo, delete, close, edit mode,
pin, an alignment in a stack, run contents and run selection: a key, a window bar's button or a
table row beside the menu row); each double is one line naming the same public method. User
mode builds no widget's menu, so nearly all 88 are the developer's rows. A row with one surface
gains nothing from a table (the first slice's plan, §11). What the full arc would add is an
ability, not a unification: a program running any command by its words, and any command
placeable on a toolbar (an icon each). It is an arc to take as a feature, on the owner's word.

**In plain words.** "Bold" is written three times: as a row of the text's menu, as a toolbar
button class, and (for the commands that have one) as a keyboard chord. Each is a separate
declaration that must agree with the others. Let a widget list its commands once, and let the
menu, the toolbar and the keyboard each show that list their own way.

**Evidence.**
- MEASURED: `addMenuItem` is called on 298 code lines in 34 files.
- MEASURED: `new CommandSpec` has one site, `CommandPanelWdgt`; READ and REPORTED: it is a menu
  row's bundle of arguments, and no cell, chord or script holds one.
- MEASURED: Bold is `menu.addMenuItem "Bold", @, "toggleWeight", …` in `StringWdgt` and
  `verb: "setBold"` with its own toggle in `BoldButtonWdgt`. REPORTED: the same holds for
  italic, the three alignments, the font and undo, whose chord is a fourth declaration
  (`CaretWdgt.chordVerbs`).
- MEASURED: the property tools are 17 classes under `EditorContentPropertyChangerButtonWdgt`,
  476 lines.
- REPORTED (I3): "a press that acts" has five unrelated roots (`ButtonWdgt`;
  `SwitchButtonWdgt`; `EditorContentPropertyChangerButtonWdgt`, an `IconWdgt`; `CreatorWdgt`;
  `ExternalLinkButtonWdgt`) and eight shapes of dispatch. The overflow menu builds a row for a
  cell by reflection at pop time, its icon a photograph of a throwaway copy
  (`OverflowChevronButtonWdgt.actOnClick`).

**Already filed.** `docs/BACKLOG.md`, under the two-mode-tests plan: "Menus as data" (owner
2026-12-11; "About 300 rows in 34 files, an arc of its own"). This item is that one, widened
from menus to tool cells and chords.

**Unified shape.** A widget lists its commands as records: the words, the model step it runs,
the reader of its state, the reader of whether it applies and why not, an icon appearance, a
chord. The existing `CommandSpec` grows into that record.

**What goes.** Most of the 17 property-tool classes, which become records and one generic tool
class; the hand-written toggles that repeat `toggleWeight` and `toggleItalic`; the overflow
menu's photographing.

**What multiplies.** Any widget's command on any toolbar; chords shown in menus; a program
lists a widget's commands and runs one by its words; `fg menusweep` gains a census of data.

**Obstacles and rulings to respect.**
- `docs/archive/command-panel-unification-plan.md` §8: NO parallel record class beside the one
  record; a one-class merge of `CommandPanelWdgt` and `ToolPanelWdgt` was falsified by
  measurement and is not to be retried; no icons on every row "for consistency"; no
  live-tracking overflow menu.
- REPORTED: a row's action is the gesture's adapter (a refusal shows a bubble), while a
  program's call must throw (`docs/archive/two-mode-tests-plan.md`), so a record names the
  model step.
- REPORTED: a tool finds its subject by reach (`WorldWdgt.editableEditorFocus`); a menu row has
  it bound.
- `check-menu-actions.js` keys on today's call shape.
- `docs/BACKLOG.md`, "P10(a) recorded refusal: ButtonWdgt.trigger stays off the drain":
  commands are not pins.

**Effort signals.** 34 files of rows; class additions and deletions move the inspector's and
the code browser's list pictures.

**First step.** Convert one subject, the text, end to end as a prototype: its menu rows, its
toolbar classes and its chords from one list.

**Re-measure.** `grep -rn 'addMenuItem' Fizzygum/src --include='*.coffee' | grep -v ':\s*#' | wc -l`
and `grep -rn 'new CommandSpec' Fizzygum/src --include='*.coffee'`.

---

## §7. Docking is a host's ability, not the window's

**Win** Medium to High. **Effort** Medium to Large.
**Owner ruling first:** the world's arrange precedence.
**Owner ruling:** RULED (2026-12-30), from pictures and three pages to try. The screen's edges take
docks; the desktop makes room for a band, and gives the room back; any window docks there, as on a
window's edge; a band stands 8 px in from the screen's edge.
**STATUS: DONE (2026-12-30), by its own plan,**
`docs/archive/screen-edge-docks/screen-edge-docks-plan.md`, the authority where the two differ (the
seam is an object a host answers, its bands derived from the host's children; and a docked window
comes back out as the window it was, at a window's edge too). What follows is the item as surveyed.

**In plain words.** A toolbar can dock on the side of a window, and all the code that makes
that work lives inside the window class. The layout rule a docked toolbar carries already says
it does not care who its host is. Lift the docking out as an ability, and the desktop's edges
can host docks too.

**Evidence.**
- MEASURED: the members under `#: docking` in `src/FrameWdgt.coffee` are 515 of its 3,282
  lines, the class's second largest category after layout (605).
- MEASURED: `src/EdgeDockLayoutSpec.coffee`'s header says "I name no host type. Any container
  whose arrange drives its slots can hold docked frames; today FrameWdgt is the one that does."

**Already filed.** Two lines of `docs/BACKLOG.md` that this item joins: "T5 — desktop-edge
docking" ("needs a dock loop in the world's arrange, a fill gesture and a precedence against
its `StretchLayoutSpec`s, all unruled") and, from the first cleanup survey, "§5's second
candidate (unexamined): `FrameWdgt`'s docking family (`dockSideAt` to `floatOutOfDock`) as a
seam of its own — assess before assuming it".

**Unified shape.** A dock host is any container that answers the dock slots; the family moves
behind that seam, and `FrameWdgt` and the world both use it.

**What multiplies.** A toolbox docked at a screen edge, a taskbar strip, a plain panel that
hosts docks.

**Obstacles.** UNVERIFIED how much of the 515 lines is tied to a window's title bar, grip and
edit mode: the BACKLOG line says "assess before assuming it", and that assessment is this
item's first step. `docs/archive/god-class-decomposition-plan.md` split `Widget`, `WorldWdgt`
and `MenusHelper` and left their determinism core alone (§17); it says nothing of `FrameWdgt`'s
docking.

**Re-measure.**
`awk '/^  #: /{c=$0; sub(/^  #: /,"",c)} {n[c]++} END{for(k in n) print n[k], k}' Fizzygum/src/FrameWdgt.coffee | sort -rn | head -4`.

---

## §8. A Maker kind is data; its bands follow its surface

**Win** Medium to High. **Effort** Medium. **Owner ruling first:** which bands a kind wears.
**Owner ruling:** DECLINED (2026-12-28). Only the Drawings Maker wears the paint toolbox and the
colour band; every other Maker keeps the bands it has; a Maker kind stays a small class.
**STATUS: CLOSED with no change to the product (2026-12-28).** The item was put to the owner as
pictures and two pages to try before any plan: today's build, with the extra bands docked by a
script through the product's own dock (the one a drop of a toolbar window on a window's edge
reaches). The ruling: the Slides, Dashboards, Patch programming and Generic panel
Makers stay as they are. A person paints or styles a text there from a toolbar they open,
floating or docked on the window by hand, and a test that needs a tool on a slide brings it
itself, by hand or by script, as the tests do (READ: `world.user.holdDrawingChoice`, or a
floating `PaintToolbarWdgt` docked by a drag). What the first look measured (MEASURED
2026-12-28 on Fizzygum `da666760` and Fizzygum-tests `91c4678d07`, unless labelled):
- The bands work as they are when docked on a Slides window: a pencil stroke from the docked
  toolbox, its Undo, a text box made bold by a docked text bar and coloured by a docked swatch.
  Wearing them would have been a change of each kind's `_toolbarClasses` and of the size its
  app opens at, nothing more.
- Room: under the creators, the toolbox, the colour band and the text bar, a Slides window of
  today's 460 × 400 leaves its page 284 × 137 (today 388 × 295); one of 680 × 666, the Drawings
  Maker's size, leaves it 504 × 403.
- A window that wears a toolbox holds the tool its page's strokes lay
  (`docs/architecture/toolbars.md` §4.2), so the pencil of a toolbox floating on the desktop
  lays no mark on a slide whose window wears its own: 0 marks, and 1 by the window's own pencil.
- With the toolbox, the colour band and the text bar declared on the four panel Makers at
  today's window sizes, 47 of the 682 tests fail: 8 by a picture alone, the other 39 by an
  assertion, an aim or a stall (READ from their failure lines: their fixtures ask a page wider
  and taller than the banded one leaves, or hold by script a tool the window's own toolbox then
  answers for).

**The kinds stay classes** (the owner, the same day). The three classes are a name, an icon and
a list each, and the Drawings, Docs and Sheets Makers hold behaviour of their own and stay
classes whatever is done, so a table of three rows beside them would be a second way to declare
a kind. Whether Docs wears a colour band stays with its own filed line ("A swatch reaches a
text from a colour band only"); this ruling does not settle it. **Noted, not taken up** (READ):
a Maker's name and icon are stated on its document class and again in its row of `AppCatalog`,
and three of the names differ ("Dashboards Maker" and "Dashboards", "Drawings Maker" and "Draw",
"generic panel" and "Generic panel"). What follows is the item as surveyed; its shape is the
declined one.

**In plain words.** A Slides Maker, a Dashboards Maker and a Patch programming window are the
same class three times, differing in a name, an icon and one list of toolbars. And a slide's
page takes paint and text, yet its window docks no toolbox, no colour band and no text bar.
Make a kind a row of data, and let its bands follow from what its page takes.

**Evidence.**
- MEASURED: `SlideWdgt`, `DashboardWdgt` and `PatchProgrammingWdgt` each extend
  `GenericPanelWdgt` and hold exactly three members: `colloquialName`, `representativeIcon`
  and `_toolbarClasses` (one toolbar class each).
- MEASURED: `_toolbarClasses` is written on six classes (those three, `ImageWdgt`,
  `DocumentWdgt`, `SpreadsheetWdgt`) and read at one place, in `FrameWdgt`.
- MEASURED: `takesMarks` is answered by `Widget`, `PanelWdgt`, `StretchablePanelWdgt` (a slide's
  page), `StretchableCanvasWdgt` and `WorldWdgt`.
- REPORTED (I8): their four apps share one `buildWindow` shape; the Slides and Dashboards
  rosters repeat 12 items; the sheet's toolbar lists 8 text tools again, though a side holds a
  list of bands.

**Already filed.** `docs/BACKLOG.md`, under the marks plan: "Toolbars for the Slides and
Dashboards apps"; under the paint plan: "A swatch reaches a text from a colour band only"
(OWNER-PENDING).

**Unified shape.** A Maker is a row (title, icon, starting page, bands). Bands derive from the
KIND's surface: a page that takes marks wears the toolbox and the colour band, a page that
takes text the text bar.

**What goes.** The three classes, their thin apps (§15, apps as rows), the repeated rosters.

**Obstacles and rulings to respect.**
- `docs/architecture/toolbars.md` §2: "A window docks only the toolbars its own KIND declares",
  so the derivation is per kind and never from the live content.
- The marks plan's D14 left Slides' toolbars to be "finessed later"; the spreadsheet plan's R9
  fixes the order of the sheet's bar (REPORTED).
- `docs/archive/app-descriptor-unification-plan.md` §4 and §8 bound what may move off an app
  class (§17).

**Effort signals.** MEASURED: 39 tests name one of the three classes or their apps. Drawn
titles and new bands mean recaptures.

**Re-measure.** `grep -rn '_toolbarClasses' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`.

---

## §9. A control's drag is the hand's fifth declared meaning

**Win** Medium. **Effort** Medium. No owner ruling.
**STATUS: DONE (2026-12-25), by its own plan,**
`docs/archive/control-drag-declared-meaning/control-drag-declared-meaning-plan.md`, the
authority where the two differ. The hand maps the pointer into the plane the control names,
keeps the drag's anchor and hands every step both with the pointer's travel, so no handler
maps and none keeps an anchor, a remote is three relays, and gate rule C2 is gone. Of what
this item REPORTED could go, the press a control keeps, `ownsDragsStartingOnMe` and the three
scripted drags stay, each read in the source to be another thing (that plan's §10). What
follows is the item as surveyed.

**In plain words.** The hand knows four things a drag can mean: lift, scroll, select text, lay
a tool's stroke. A fifth, "a control's own gesture" (a slider's knob, a resize handle, a split
bar), is left to each control, and each one maps the pointer, remembers where the drag began
and keeps the press in its own words. Let the hand do that part once.

**Evidence.**
- READ: `docs/architecture/input-and-gestures.md`, "What a drag means", lists the control's
  drag as a row the hand hands over whole (`nonFloatDragging`).
- MEASURED: seven classes define `nonFloatDragging`: `HandleWdgt`, `FrameGripWdgt`,
  `SliderButtonWdgt`, `PaletteWdgt`, `StackElementsSizeAdjustingWdgt`, `InspectorDividerWdgt`,
  `SplitGripWdgt`. Five define `endOfNonFloatDrag`; `ownsDragsStartingOnMe` has eight
  definitions.
- MEASURED: `InspectorDividerWdgt` and `SplitGripWdgt` each declare `_dragAnchor` with both
  transients lists and write the same body (map the point into the plane, take the anchor at
  the first move, ask `sizeDraggedTo`, write the stated size).
- MEASURED: `MacroToolkit` drives the three kinds by three script twins, `_splitByScript`,
  `_slideByScript` and `_dragHandleByScript`. REPORTED: each asks its control a differently
  named question.
- REPORTED (I5): `InspectorDividerWdgt`'s header says why the body is written twice: the plane
  discipline gate's C2 and the gate [O] forbid one widget relaying a raw drag to another.

**Unified shape.** The hand maps the pointer into the control's declared plane, keeps the
stroke's anchor and the press, and arms a finger. The control answers `dragAnchorAt(point)` and
`valueDraggedTo(anchor, point)` and makes one write. `InspectorDividerWdgt`'s seam
(`dragPlane`, `dragAnchorAt`, `sizeDraggedTo`) is that shape already.

**What goes.** Seven preambles, both `_dragAnchor` copies, four press-keeps, about 22 one-line
capability overrides, probably two of the three script twins, and gate C2's raw-position rule,
since no raw point reaches a widget (all REPORTED).

**What multiplies.** A remote handle, as `SplitGripWdgt` is, for any control; scripted drags
of every control through one verb; a touch-sized grip for any split (`docs/BACKLOG.md`: "a
touch-sized way to move every division stack's split").

**Obstacles.** REPORTED: the two gates key on the name `nonFloatDragging`; `SliderWdgt`
teleports the thumb on a press off it; `FrameGripWdgt` has a tap threshold; the palette picks
at the press too; the split's trade solve reads the grab offset, not the travel; the rotate
handle reads the raw hand on purpose. The hand's input recognition is under the determinism
contract (`Fizzygum-tests/DETERMINISM.md`): this item adds one declared meaning beside four,
and is no refactor of the hand for its own sake.

**Effort signals.** REPORTED: about 12 source files, 2 gates and `MacroToolkit`. MEASURED:
tests naming `HandleWdgt` 40, `StackElementsSizeAdjustingWdgt` 20, `SliderButtonWdgt` 16.

**Re-measure.** `grep -rl '^  nonFloatDragging:' Fizzygum/src --include='*.coffee'` and
`grep -rn '_dragAnchor' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`.

---

## §10. The sheet is a plane in a viewport

**Win** Medium to High. **Effort** Large.
**Owner ruling first:** a recorded "do not re-attempt" must be lifted.

**In plain words.** Every scrolling thing is a viewport over a plane, except the spreadsheet,
which scrolls by its own code: its own wheel handling, its own limits, its own scroll pins. So
a finger cannot drag-scroll a sheet. Part of the reason it was built apart no longer holds.

**Evidence.**
- MEASURED: `scrolledBy` has two implementors, `ViewportWdgt` and `SimpleSpreadsheetWdgt`.
- REPORTED (I6): the sheet repeats the viewport's wheel skeleton, its limits
  (`_clampedViewOrigin`), its two pins with their setters, the thumb's scale and the follow
  (`_scrollToShowSelectionNoSettle`); it has no finger drag-scroll, no stroke latch and no edge
  auto-scroll. Only the indicators are shared (`ScrollIndicatorHostWdgt`).
- MEASURED: the class header gives three reasons: "Deliberately NOT a ViewportWdgt: frozen
  headers, the origin-0 byte-identity constraint …, and cell-quantized steps don't fit its
  pixel model."
- MEASURED: `docs/archive/scroll-indicators-plan.md` §7, "Rejected alternatives (do not
  re-attempt)", 2026-11-21: "**The sheet as a `ViewportWdgt`**: F1's decision stands (frozen
  headers, whole-cell steps, the virtualised cells)."
- What has changed since. The byte-identity reason is void: the sheet has shown scroll
  indicators since that same plan, and recaptures are allowed. The whole-cell reason is
  weakened: MEASURED, `InspectorRowViewportWdgt` overrides `ViewportWdgt._wheelTravelX`, and
  REPORTED, it scrolls a real viewport by rest points with finger drag working, landed
  2026-11-26, five days after the ruling. MEASURED: the hook is X only; there is no
  `_wheelTravelY`. Frozen headers and virtualised cells still stand: no plane today makes its
  children from the visible window (REPORTED).

**Already filed.** `docs/BACKLOG.md`: "finger scrolling for the spreadsheet".

**Unified shape.** The cells panel becomes the plane, at the logical sheet's extent, making
its cells from the viewport's visible window, with rest points at cell edges. The headers
become two strips slaved to the viewport's scroll pins, or a new frozen-band ability of a
viewport.

**What goes.** The sheet's `scrolledBy`, its clamp, its two pins and five setters, its follow.
`ScrollIndicatorHostWdgt` could then fold back into `ViewportWdgt`, its only other client.

**What multiplies.** Finger scroll and edge auto-scroll on the sheet; rest points in Y, a
virtual plane and frozen bands for `ListWdgt`, the inspector's lists and the notebook proposal
(`docs/plans/notebook/`).

**Obstacles.** Zoom must rescale the offset; the hidden rich-cell exemption must survive;
`viewOrigin` is document state; a thumb derived from pixels may move scrolled-sheet pictures by
rounding (all REPORTED).

**Effort signals.** MEASURED: 15 tests name `viewOrigin`, 45 `SimpleSpreadsheetWdgt`.

**Worth it mainly if** the notebook goes ahead, since the notebook needs the same plane.

**Re-measure.** `grep -rn '^  scrolledBy:' Fizzygum/src --include='*.coffee'` and
`grep -rn '_wheelTravel[XY]' Fizzygum/src --include='*.coffee' | grep -v ':\s*#'`.

---

## §11. A scaled drawing is a 1:1 drawing in a scale-to-fit island

**Win** Medium. **Effort** Large. **Owner ruling first:** a new island policy.

**In plain words.** A drawing embedded in a slide is shown at another size than it is painted
at, and it does that with its own second buffer and its own point arithmetic. That is what an
island (a transform frame) does for any widget. A scaled drawing could be a plain drawing
inside one.

**Evidence.**
- MEASURED: "the grid's pixels shown at the surface's size" is spelled four times:
  `StretchableCanvasWdgt` (`canvasContext.scale @width()/…x, @height()/…y` then `drawImage`),
  `MarkWdgt` (`context.setTransform scaleX, 0, 0, scaleY, …` then `drawImage @_raster`),
  `ToolFeedbackWdgt` (`context.setTransform(ceilPixelRatio * surface.width() / grid.x, …`) and
  `TransformFrameWdgt` (`aContext.drawImage buffer, 0, 0, buffer.width, buffer.height, …`).
- REPORTED (I4): the inverse is spelled twice (`drawingPointAt` against
  `TransformSpec.inverseMapPoint`); a drawing is a third plane mapper that does not speak the
  plane protocol.
- RULED APART, and staying apart: a stretchable PAGE (a slide's fractional re-layout) is a
  different mechanism on purpose. Picture zoom of a page is soft on SWCanvas where re-layout is
  crisp (`docs/archive/spreadsheet-ux-plan.md`, measured 2026-11-04), and
  `docs/plans/affine-transforms-plan.md` §7.4 holds that layout never changes with zoom. This
  item is about the DRAWING only.

**Already filed.** `docs/BACKLOG.md`: "Pinch-to-zoom as a world-wide gesture any zoomable
widget answers" and "A widget dropped on a scaled drawing lands resampled".

**What goes.** The front and behind buffer pair with its staleness flags; `drawingPointAt`,
`planePointOf`, `planePointAtCentreOf`; the stamp's scale; the mark's stretched raster draw and
its scaled branch; the feedback's grid mapping. I4's estimate is about 200 code lines and the
whole "the grid is not the plane" concept.

**What multiplies.** Any widget shown fitted to a box by one policy (thumbnails, the pinch
zoom); integer-scale crisp zoom reaches drawings; the defect "letters typed while the page
shows it at another size may come back a size smaller" (`docs/architecture/paint.md`) goes.

**Obstacles.**
- REPORTED: `TransformSpec` is a similitude, one `scale`; a drawing scales x and y apart to an
  exact integer box, so an island would leave a fractional far edge.
- It needs a policy the affine plan does not have: a scale derived from the granted box. Its
  §4.9 says "The width constraint always binds the untransformed content width in every mode".
- REPORTED: `inverseMapPoint` is float where `drawingPointAt` is floor-exact, and
  `SystemTest_macroAStrokeOnAScaledDrawingLandsOnItsPixels` guards the difference.
- `docs/plans/paint-app-plan.md`: a Draw window never scales, so the visible gain is in
  embedded drawings only.

**Effort signals.** MEASURED: 79 tests name `StretchableCanvasWdgt`, 60 read
`behindTheScenesBackBuffer`.

**Re-measure.**
`grep -rn 'drawingPointAt' Fizzygum/src --include='*.coffee' | grep -v ':\s*#' | wc -l` and
`grep -n 'canvasContext.scale' Fizzygum/src/authoring/StretchableCanvasWdgt.coffee`.

---

## §12. A calculating node is a cell outside a sheet

**Win** Medium. **Effort** Medium. **Owner ruling first:** the notebook's D1 to D4.
**Owner ruling:** RULED (2026-12-31), from before and after pictures. Of the notebook's four only D3
was needed, and it is ruled: the shared formula code is core. A node's formula is the expression
alone, in force as its edit ends; a broken one shows `#SYNTAX` or `#ERR` in the node's output box.
**STATUS: DONE (2027-01-01), by its own plan,**
`docs/archive/node-as-cell/node-as-cell-plan.md`, the authority where the two differ (what a cell and a
node share is a `Formula` each holds, not a record; `FormulaCompiler` is gone; the four numbered
inputs and the text output stay, each filed). What follows is the item as surveyed.

**In plain words.** A spreadsheet cell and a patch-programming "calculating node" both hold a
small formula and show its result. They use two evaluators and two editors. The node's is the
poorer one: four fixed number inputs, compiled again at every recompute, a text for output.

**Evidence.**
- MEASURED: `CalculatingPatchNodeWdgt` (111 lines) has `setInput1` to `setInput4`, each
  `Number(newvalue)`, and its recompute runs
  `@evaluateString "@functionFromCompiledCode = " + @textWidget.text`.
- REPORTED (I7): a cell's formula is compiled once per commit by `FormulaCompiler` (137 lines)
  into a `SheetCellRecord` (160), reads any cell, helpers and time, answers error values, and
  shows any value live, a widget included. `docs/specs/dataflow-engine-spec.md` calls a cell
  "the patch node's formula/output split, collapsed into one cell".

**Already filed.** `docs/plans/notebook/notebook-design-proposal.md` proposes the record
addressed by name with a binding rule per client ("One compiler, one record, not copies") and
names two clients, the sheet and the notebook. The node would be the third.

**What goes.** The compile per recompute, the `functionFromCompiledCode` transient,
`setInput1..4`, the fixed arity, the text-only output.

**What multiplies.** Helpers, time bindings, error values and live widget outputs in a
free-standing node; the node's bound names are its pins' labels.

**Obstacles.** The notebook's D1 to D4 are owner-pending. `FormulaCompiler` is in the lazy
`spreadsheet` part and the node in `authoring` (the notebook's D3). The node's source syntax
changes (`DegreesConverterApp` holds two). MEASURED: 5 tests name the node.

**Re-measure.** `grep -n 'evaluateString\|setInput[1-4]:' Fizzygum/src/authoring/CalculatingPatchNodeWdgt.coffee`.

---

## §13. Every widget with a value can drive a wire

**Win** Medium. **Effort** Medium. **Owner ruling first:** wires on `Widget`.
**Owner ruling:** RULED (2026-12-30), from a page of pictures. A widget drives another because it
has a value, not because of its parent class; the switch button gains the ability now; a program
asks a widget for its wiring (`slider.wiring().wireTo text, "setText"`).
**STATUS: DONE (2026-12-31), by its own plan,**
`docs/archive/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`, the authority where the two differ
(the wire verbs stand on an object a widget answers, and the list alone is `Widget`'s; of the four
widgets named below the switch button alone gains the ability). What follows is the item as surveyed.

**In plain words.** A slider can drive another widget through a wire because it inherits from
the controller class. A toggle, a text field, a scrolling view and a spreadsheet have pins
too, and can be driven, but cannot drive, only because of what they inherit from.

**Evidence.**
- MEASURED: seven classes extend `ControllerWdgt` directly (`ColorPickerWdgt`, `FanoutPinWdgt`,
  `FanoutWdgt`, `PaletteWdgt`, `PatchNodeWdgt`, `SliderWdgt`, `StringWdgt`), seventeen with
  their subclasses.
- MEASURED: `pins:` is defined outside that family by `SwitchButtonWdgt`, `ViewportWdgt`,
  `StringFieldWdgt`, `SimpleSpreadsheetWdgt` and `Example3DPlotWdgt`.
- MEASURED: `docs/architecture/widget-authoring-guidelines.md`: "**To drive others**, extend
  `ControllerWdgt`".
- REPORTED (I7): wires themselves are one mechanism since the connector campaign (closed
  2026-08-18); the `@wires` list, its verbs, its menus and the firing all live on
  `ControllerWdgt` (648 lines). No document rules on lifting them.

**Unified shape.** The `@wires` list and its verbs sit where pins are declared, so a pin holder
drives.

**A related idea, new and UNVERIFIED.** READ: "Connect to" offers as targets only the widgets
whose screen boxes intersect the controller's (`Widget.plausibleTargetAndDestinationWidgets`),
wires are made through menus, and a wire is not drawn. A wire laid by a tool's stroke, from the
controller to the target, would need no overlap; it is the marks arc's move applied to wiring.
`docs/plans/wire-vocabulary-extensions-plan.md` is owner-gated and owns the vocabulary.

**Obstacles.** `Widget` is 7,160 lines; this adds members to every widget, which moves every
inspector member picture, so the gain must be worth that. `docs/BACKLOG.md`: "`FanoutWdgt` is
now a visual affordance over a capability every citizen has".

**Re-measure.** `grep -rl 'extends ControllerWdgt' Fizzygum/src --include='*.coffee'` and
`grep -rl '^  pins:' Fizzygum/src --include='*.coffee'`.

---

## 14. Small tidy-ups

Each is a unit of a day or less, with no owner ruling unless it says so.

**STATUS: CLOSED (2027-01-01).** Each item was measured again against that day's code before any
was taken, and the owner agreed the pick and the two names. The items below read as they were
filed, old names included; what became of each:

| # | Outcome |
|---|---|
| 1 | Nothing to do. §5 and §6 took most of it; two one-line methods remain, in three classes of three families. |
| 2 | DONE. A rebuilt field is stated once, in `@copyTransients`, which a save reads too (`Serializer.transientsForClass`); a rebuild both walkers share is one hook, `_afterCopyOrRestore`. |
| 3 | DONE, on the owner's word after the closing. One class, `ShortcutWdgt`, asks its referent what its icon shows and does; `docs/archive/one-shortcut-class-plan.md`. Any container taking a drop through its icon stays a follow-up for the owner (that plan's §12). |
| 4 | DONE, and it was a fault, measured by probe: a shortcut brought a turned window back upright and left its island empty. One verb, `Widget.spawnAt`, moves the whole figure. |
| 5 | Not taken. The verbatim twins are 21 code lines, not the 60 to 90 estimated: wait for a third list. |
| 6 | Not taken. Not small: 70 tests show a prompt. |
| 7 | DONE. The method is `childrenInLayout`. |
| 8 | DONE. A launcher holds its app's class name and nothing of the app. The `app:` key is kept for a field a program sets (the ledger below). |
| 9 | DONE. The class is `DrawingWdgt`, beside `DocumentWdgt`, `SlideWdgt` and `DashboardWdgt`. |
| 10 | DONE. The four leftovers are gone, and `ToggleButtonWdgt` with them: a `SwitchButtonWdgt` of two buttons is the same widget. |
| 11 | Not taken. `revealColumn` snaps to rest places, a different job; the other two share six lines. |
| 12 | DONE. A widget declares `pointerCursor`; the hand derives the page's cursor once a cycle and makes the one write of it (`ActivePointerWdgt.reconcilePageCursor`). |
| 13 | Nothing to do. `Widget.fullImage` is already the one verb. |
| 14 | DONE. The pair stands on `ClippingWdgt`, and a test holds both kinds of plane to it. |

1. **One "tool in a cell" base.** MEASURED: `CreatorWdgt` (with `CreatorButtonWdgt`),
   `HolderChoiceButtonWdgt` and `EditorContentPropertyChangerButtonWdgt` share no base and each
   declares `lightsAToolCell`, `notePointerStateChanged`, `actionableAsThumbnail`,
   `drawsFaceInToolMarkBox` and `glyphSize`. Catch (REPORTED): the three sit in different parts
   (`app-kit`, `authoring`), and the cell, `GlassBoxBottomWdgt`, is core. §5 and §6 each remove
   part of this by another road.
2. **One finishing hook for a widget made without its constructor.** MEASURED: `ToolbarWdgt`,
   `MenuItemWdgt`, `InspectorWdgt` and `SimpleSpreadsheetWdgt` write `_afterDeserialization`
   and `_reactToBeingCopied` with the same one-line body; 12 classes declare `@copyTransients`,
   each identical to the same class's `@serializationTransients`. Catch (READ): the
   `Duplicator`'s note 5 refuses "a copy leaves out what a save leaves out" on purpose, because
   the two walkers run different rebuild hooks; the reason goes only if the hooks merge.
   `docs/archive/INDEX.md` records "needs both hooks" as a trap.
3. **One `ShortcutWdgt`.** MEASURED: `DocumentShortcutWdgt`, `FolderShortcutWdgt` and
   `ScriptShortcutWdgt` are 87 lines in all, and each press ends in `_bringUpReferencedWidget`.
   REPORTED: the referent already picks the class (`_buildShortcutWidget`); it could answer
   what its icon does instead (press; a drop on the icon), and any container referent would
   take a drop through its icon.
4. **One "bring a parked thing back".** REPORTED: three sites
   (`ShortcutWdgt._bringUpReferencedWidgetNow`, `WindowedApp`, `WorldWdgt`'s `openBin`), of
   which only the second handles a tilted figure. `docs/BACKLOG.md` files the fault: "A tilted
   window content that leaves its island (… a shortcut's bring-up) leaves its window an empty
   island".
5. **The list owns its change.** MEASURED: `MemberListWdgt` (967 lines) and `ObjectListWdgt`
   (907) each wrap one `ListWdgt` and are its only constructors. REPORTED: a `ListWdgt`'s
   elements are fixed at construction, so both views destroy it, build a fresh one at the same
   index and find the chosen row again by hand; several members are verbatim twins
   (`noteCodeChangeSettled` among them). `ListWdgt.showElements(newElements)` plus a shared
   base for an inspector's list view removes 60 to 90 code lines (an estimate) and gives the
   planned senders and implementors lists the behaviour for nothing. MEASURED: tests naming
   `MemberListWdgt` 40, `ObjectListWdgt` 21. No list or menu has keyboard navigation; it could
   then be written once.
6. **A text field is a viewport over one text.** MEASURED: `StringFieldWdgt` keeps its own
   `textScrollX`, `keepsTheScrollOf` (its only implementor) and `scrollTextByNoSettle`, and is
   built at two places, `PromptWdgt` and `SaveShortcutPromptWdgt`. REPORTED: a line of text
   that is too long behaves four ways (the field slides it; a cell's editor and the formula
   bar show an ellipsis; a bare cropped text hands off to a prompt; a text area follows the
   caret), and `CaretWdgt` carries two follows for them. Catch: each field would build two
   scroll indicators, and prompt pictures move if one shows. MEASURED: 4 tests name the class.
7. **`childrenNotHandlesNorCarets` says what it means.** MEASURED: its one definition
   (`TreeNode`) is `whereToAct.children.filter (w) -> !w.isLayoutInert?()`, and five classes
   answer `isLayoutInert` (`HandleWdgt`, `CaretWdgt`, `ToolFeedbackWdgt`, `ItemGripWdgt`,
   `MarkWdgt`), not the two its name gives. It is on 58 code lines in 21 files and in 95 tests.
   A rename (to what it is: the content children) is mechanical and moves no pixel.
8. **The launcher keeps the name only.** MEASURED: `AppLauncherWdgt.forApp` is reached through
   `WindowedApp.createOpener` from three rows of `DemoMenus` and nowhere else. REPORTED: the
   desktop, folders and the test toolkit launch by name. Whether the `app:` well-known key
   then loses its last holder is UNVERIFIED.
9. **`ImageWdgt` is the Draw window.** MEASURED: its `colloquialName` is "Drawings Maker",
   its header says "There is no bitmap loader", and 107 tests name it. The class name is a
   misnomer, and the rename is wide. Owner ruling first: the name.
10. **Residue with no reader.** MEASURED: `radioButtonWasSwitched` and
    `wantsButtonsToBehaveLikeRadioButtons` are asked (`SwitchButtonWdgt`, `ToggleButtonWdgt`)
    and answered by no class; `ToggleButtonWdgt` is constructed nowhere in `src` and named by
    one test. REPORTED: `BinOpenerWdgt.target` and `SpeechBubbleWdgt`'s `widgetInvokingThis`
    are written and never read.
11. **One "bring this box into view".** REPORTED: `ListWdgt.scrollRowIntoView`,
    `ViewportWdgt.scrollCaretIntoView` and `InspectorRowViewportWdgt.revealColumn` each work
    out the least scroll that shows a box.
12. **The page cursor is a fact the hand derives.** REPORTED: it is set and restored by hand
    in three places (`LayoutChromeWdgt`, `FrameGripWdgt`, `ExternalLinkButtonWdgt`); about 35
    lines and one world-state flag go if it is derived as `pressesOn` and `restsOn` are.
13. **One "picture of a widget" verb.** REPORTED: `StretchableCanvasWdgt.pictureToStampOf` and
    `InertIconHolderWdgt._takePictureOf` both call `fullImage` without a shadow.
14. **A stack's colour relays.** REPORTED: `VerticalStackPanelWdgt` declares `PanelWdgt`'s
    colour and alpha relays again, word for word; a lift to `ClippingWdgt` removes about ten
    lines.

---

## 15. Other candidates the investigations found, not ranked

Larger than a tidy-up, and either bounded by a ruling or of modest gain. Each is here so that
a later reader does not rediscover it cold.

- **A selection is a holder and a range of its parts (multi-selection).** REPORTED (I8): the
  focus is one widget, a sheet has one selected cell, a text one range, and no multi-selection
  exists in `src`; rings paint by three paths. Large. Filed in three separate places (the
  sheet's ranges, "A drag selects in one text only", none for slides). §3's route is what its
  keys would use.
- **Value tools as views of the focus's pins.** REPORTED (I8): what a tool may set on the
  focus is declared twice, as `PinSpec`s and as the property tools' `verb` strings; a swatch
  calls `setTextColor` only, and the fill tool's verb exists on `SheetCellStyle` only. Bounded
  by `docs/architecture/toolbars.md` §5.5 (the verb is deliberately not `setColor`), by the
  connector plan's P10(a) (commands are not pins) and by the owner-gated wire-vocabulary plan.
- **Item grips belong to the stack, not to the document's viewport.** REPORTED (I8):
  `VerticalStackPanelWdgt` asks its parent five things that only `DocumentViewportWdgt`
  answers. Bounded by the drag-meanings plan's D1 (grips for an edited document) and R8
  (always-shown grips rejected).
- **Click-to-place follows the drop's rule.** REPORTED (I8): only two payloads answer
  `smartPlace`; a sheet gets a bespoke `SliderInCellButtonWdgt` instead. §5b removes the
  question.
- **Apps as catalog rows.** REPORTED (I2): 9 of the 16 `WindowedApp` subclasses are a parts
  list and one `world.openFrameWith`. Bounded by
  `docs/archive/app-descriptor-unification-plan.md` §4 ("behaviour, not identity" stays on the
  class) and §8, and by `check-part-edges.js` rule 7.
- **One split bar, two policies.** REPORTED (I5): `InspectorDividerWdgt` extends
  `StackElementsSizeAdjustingWdgt` and overrides its whole drag, so the inherited solve never
  runs on it; trade and state could be peers behind one seam (about 60 lines).
- **Non-interactive affordances as paint-time records.** REPORTED (I5): six ways to attach an
  affordance exist. The caret's bar could be a record as a highlight is; the caret's case law
  is heavy (scroll-follow plans, "caret must NOT coalesce"), and handles must stay in their
  target's plane, so they cannot.
- **`CanvasWdgt` as the one holder of a content raster.** REPORTED (I4): three classes hold a
  content raster (`CanvasWdgt`, `StretchableCanvasWdgt`, `InertIconHolderWdgt`) and repeat
  grow-or-crop. Needs §11 first; the core against lazy-part layering is in the way.
- **`StringWdgt` always keeps a line model.** REPORTED (I6): `TextWdgt` writes eleven of
  `StringWdgt`'s methods again as their many-line case. Large, pixels at risk broadly, modest
  gain.
- **One walk, two emitters for copy and save.** REPORTED (I7): no principled objection is
  recorded, only the risk argument of `docs/archive/serialization-deserialization-plan.md`
  ("share knowledge, not the walker"), which "keeps that door open".
- **A world-wide undo timeline.** The paint plan's Undo C: deferred, not rejected. §1's step 3
  is its prerequisite.

---

## 16. Looked at and found to be one already — do not re-investigate

- **Containers.** Layout, drops, marks, scroll and page are separate declarations; the 20-line
  container classes are pure declarations (REPORTED, I6; settled by the Frame model arc).
- **Split adjusters.** One class chain with two solves and one remote handle, not three
  mechanisms (REPORTED, I5).
- **A knob on a track.** A scroll bar is a `SliderWdgt` (REPORTED, I5).
- **Rows.** A menu's rows and a list's rows are one implementation, `CommandPanelWdgt`
  (REPORTED, I3).
- **Wires.** One mechanism since the connector campaign (REPORTED, I7).
- **The undo protocol, its keys and its cells.** One resolver, `WorldWdgt.undoSubject` (§1).
- **The text toolbar's reach.** One funnel, `WorldWdgt.editableEditorFocus`: any text that is
  the focus, a cell, a drawing's pending text (REPORTED, I8).
- **Edit and view mode; toolbar docking on any window; `isTemplate` drag-copy; save, close and
  shortcut; untitled naming; the text box's one construction** (REPORTED, I8).
- **A tooltip and a speech bubble.** Not two bubbles: the tip has no tail and they share no
  geometry (REPORTED, I5).

---

## 17. Bounded by rulings — reopened by the owner only

| Idea | Ruling | Where |
|---|---|---|
| A slide's page as a scale-to-fit island | Picture zoom is soft on SWCanvas; re-layout is crisp. Layout never changes with zoom. | `docs/archive/spreadsheet-ux-plan.md`; `docs/plans/affine-transforms-plan.md` §7.4, §4.9 |
| The launcher and the bin opener as references (five icon classes into one with a target) | A launcher is not a reference; the bin opener is deliberately no tracked edge. | `docs/plans/reference-widgets-plan.md` §4.1 |
| One class for `CommandPanelWdgt` and `ToolPanelWdgt` | Falsified by measurement (17 friction members). No parallel record class either. | `docs/archive/command-panel-unification-plan.md` §8 |
| Duplicate is save then load in memory | Blocked in the code: a saved canvas decodes asynchronously, a copy is synchronous and carries functions and outside widgets. | `docs/archive/serialization-deserialization-plan.md`; `Duplicator` notes |
| Templates as creator classes | Boilerplate that removes the classless way to make a tool. | `docs/archive/toolbar-template-one-size-plan.md` §8 |
| Descriptor fields on the app class | "Behaviour, not identity" stays on the class; no gate that two copies agree. | `docs/archive/app-descriptor-unification-plan.md` §4, §8 |
| One ratio protocol for the classes that keep a ratio | Deliberate pinned-`@ratio` variants: "do not re-attempt the conversion or unify the two ratio protocols". | `docs/archive/INDEX.md`, the mixin removal's entry |
| Marks on a document or a sheet | They place their children: "saying no once beats saying it thirteen times". | the marks plan, D7 |
| The paint toolbox, the colour band or the text bar on a Slides, Dashboards, Patch programming or Generic panel window; a Maker kind as a row of a table | Declined from pictures: only the Drawings Maker wears the paint bands, and a kind stays a small class. | §8 (the owner, 2026-12-28) |
| A drawing's history per holder; steps that replay a command | Undo B rejected; D7 (tools are editable code). | `docs/plans/paint-app-plan.md` |
| A split of the determinism core of `Widget` or `WorldWdgt` (and, by the same reasoning, of the hand's recognition into "meaning objects") | Assessed and left: "no clean determinism-safe seam". | `docs/archive/god-class-decomposition-plan.md`, Tier 4 |
| `ButtonWdgt.trigger` through the dataflow drain | A recorded refusal: commands are not pins. | `docs/BACKLOG.md`, P10(a) |
| The sheet as a `ViewportWdgt` | "Do not re-attempt"; §10 says which of its reasons still stand. | `docs/archive/scroll-indicators-plan.md` §7 |

Owner-gated items this survey does not list again: the icon shells (the first cleanup
survey's §9), `docs/plans/pixel-icons-plan.md`, `docs/plans/wire-vocabulary-extensions-plan.md`.

---

## 18. Verification protocol

- **A unit (a commit) closes on** `/Users/davidedellacasa/code/Fizzygum-all/fg presuite`
  (about 5 minutes: the build, the static gates, the dpr 1 suite and its script twin, the paint
  audit, the dpr 2 rider and the one-browser rigs). **An arc closes, and every push is
  preceded, by** `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet` (34 legs, about 50
  minutes), never one per unit. Never pipe a gating `fg` call through `tail` or `grep`.
- **A new or removed class moves pictures.** A core class changes the code browser's core list
  pictures; a member added to or removed from a widely inherited class changes the inspector's
  member pictures. Predict them before the run, and LOOK at every changed picture before
  recapturing (`fg recapture --auto`, after a build).
- **A behaviour that newly reaches a surface gets a test on each pointer and on both drives**
  (by gesture and by script).
- **Counting tests that name a word** (the counts in this file):
  `grep -rl '<word>' Fizzygum-tests/tests --include='*.js' | xargs -n1 dirname | sort -u | wc -l`.
- **How an arc changed the size of the source** (the marks arc's numbers in §0), from the
  `Fizzygum` repo, for a revision `<rev>`: `git archive <rev> src | tar -x -C <dir>`, then
  `find <dir>/src -name '*.coffee' -not -path '*/macros/*' -print0 | xargs -0 cat | grep -v '^[[:space:]]*$' | grep -v '^[[:space:]]*#' | wc -l`.
- **The docs.** `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration` holds
  `docs/BACKLOG.md`'s item length and the present-tense buckets.

---

## 19. A suggested order

1. **§1 step 1 and §2**, as two single units: the cheapest way to see a trapped behaviour
   multiply, and §2 is the first unit of §5.
2. **§4**, a clean unit at any time; it also removes the one path tests do not run.
3. **§3**, once the owner has ruled what a selected widget does with Delete and the arrows
   (ruled and done 2026-12-26).
4. **§5** as the next arc of the marks arc's size: investigate and prototype with no source
   change, author its plan, run 5a first (5a done 2026-12-27; of 5b, pick-then-press declined
   2026-12-27, and what remained done the same day).
5. **§8** rides well behind §5, since a slide's bands then include the product tools (declined
   by the owner 2026-12-28).
6. **§6, §7, §9 to §13** each wait on the ruling named in its header; §10 and §12 are best
   decided together with the notebook (§6, §7, §9, §12 and §13 are done or closed; §10 and
   §11 wait).

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

- [x] ⛔ §4, the other half (Small; owner: a change of look): the tooltip's plate as the one look of every label by the pointer, under the drag's label and the pin-out labels; it moves their pictures — CLOSED 2026-12-26: the owner ruled yes from before and after pictures. The drag's armed label, its view-only badge and a pin-out's name are each a `ToolTipWdgt` its own reconciler opens (`openOnTheWorld`) and places; their three inks left the theme, and the badge stands `dragBadgeInset` in from its target's corner.
- [x] ⛔ §8 (Medium; owner: which bands a kind wears): a Maker kind as data, its bands following its surface — CLOSED 2026-12-28, DECLINED: the owner ruled from pictures that only the Drawings Maker wears the paint toolbox and the colour band and that a Maker kind stays a small class; no change to the product (§8 has what was measured).
- [x] **Toolbars for the Slides and Dashboards apps** (filed under the marks plan, its §11) — CLOSED 2026-12-28, DECLINED by the same ruling: a person paints on a slide or a dashboard from a toolbox they open, floating or docked on the window by hand.
- [x] §6, the other menus (Large; an arc of its own) — CLOSED 2027-01-01 by census, the owner agreeing: almost no menu command is stated twice (§6's status has the numbers), so the rest unifies nothing; as a feature (a program runs a command by its words) it waits on the owner's word.
- [x] **Menus as data** (filed under the two-mode tests plan, its §9) — CLOSED 2027-01-01 by the same census: a command with one surface gains nothing from a list of commands, and the text's commands and the property tools, which had several, are rows of the command tables.
- [x] §14, the fourteen small tidy-ups — CLOSED 2027-01-01: items 2, 3, 4, 7, 8, 9, 10, 12 and 14 done, 1 and 13 found to need nothing, 5, 6 and 11 not taken (§14's table says why).
- Noted, not queued (below the 2026-11-11 bar: no person reaches it through the product): since §14's item 8 no stock widget holds an app object, so a save writes an `app:` key only for a field a program set; the key, `WellKnownObjects.resolveApp` and the file openers' app-key refusals stay for that case, held by the parts-snapshot rig and the serialization rig's load guards.

---

## 20. References

- The exemplar: `docs/archive/marks-as-widgets/marks-as-widgets-plan.md` (its §0.3, §2, §4.4,
  §4.5, §10 and §11).
- House values: `docs/architecture/design-principles.md`,
  `docs/architecture/regularity-principles.md`.
- The hand: `docs/architecture/input-and-gestures.md` ("What a drag means").
- Tools and bands: `docs/architecture/toolbars.md`; painting: `docs/architecture/paint.md`.
- Case law: `docs/archive/INDEX.md`, and the plans §17 names.
- Open plans this survey touches: `docs/plans/creation-and-templates-plan.md`,
  `docs/plans/paint-app-plan.md`, `docs/plans/affine-transforms-plan.md`,
  `docs/plans/notebook/notebook-design-proposal.md`,
  `docs/plans/wire-vocabulary-extensions-plan.md`, `docs/plans/reference-widgets-plan.md`.
- The earlier surveys: `docs/archive/top-10-cleanups-plan.md` and rounds 2 to 4.
- The open-work index: `docs/BACKLOG.md`, the section under this file's name.

---

## Appendix. Start prompt for a session that takes up one item

> Read `Fizzygum/CLAUDE.md`, then `Fizzygum/docs/plans/unification-survey-plan.md` (its header,
> §0, §0.5 and §<N>). Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. Take up §<N>
> only. First run its re-measure command and compare with the survey's numbers; then read the
> case law it names and §17. If the item is marked "owner ruling first", present the evidence
> and the options and stop. If it is Small, do it as one unit and close it on `fg presuite`. If
> it is Medium or Large, do not change source: investigate, prototype under
> `Fizzygum-tests/.scratch/` against the built harness page, and author its own plan in
> `docs/plans/` with the `author-plan` skill. Never commit or push without the owner's
> approval.
