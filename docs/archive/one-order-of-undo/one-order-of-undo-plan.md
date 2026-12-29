# One order of undo

> **ARCHIVED 2026-12-29 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U1 to U4 in one unattended session
> (Opus), by Appendix D's prompt: this plan committed (Fizzygum `d34abce8`), U1 (Fizzygum `1d2811c0`, Fizzygum-tests
> `3650caa671`), U2 (Fizzygum `305cf11b`, Fizzygum-tests `f7bf52249b`), U3 (Fizzygum `16c71af9`, Fizzygum-tests
> `200597ec65`), then this close. The living rules are `docs/architecture/paint.md` §3, `toolbars.md` §5.4 and
> `input-and-gestures.md`. What the plan did not foresee is under "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(93s) dpr1:PASS(542s) script:PASS(416s) apihold:PASS(464s) dpr2:PASS(527s) webkit:PASS(535s) apps:PASS(175s) parts:PASS(169s) menusweep:PASS(48s) pinsweep:PASS(13s) graph:PASS(20s) selftests:PASS(1776s) paint:PASS(489s) tiernaming:PASS(439s) settle:PASS(855s) capstone:PASS(470s) refs:PASS(267s) revisits:PASS(541s) census:PASS(17s) serialization:PASS(235s) storage:PASS(476s) islandtruth:PASS(539s) vmtruth:PASS(488s) finger:PASS(773s) dpr2-script:PASS(369s) webkit-script:PASS(559s) paint-script:PASS(329s) tiernaming-script:PASS(349s) settle-script:PASS(795s) capstone-script:PASS(368s) revisits-script:PASS(348s) storage-script:PASS(364s) islandtruth-script:PASS(396s) vmtruth-script:PASS(376s) total=3557s (2026-12-29 22:39:26)`

> **STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior
> context.** Authored 2026-12-29 on Fable (investigated, prototyped with no source change,
> shown to the owner as a page to try, then built and proven on a scratch copy of both
> repositories, and rehearsed from its own patches on a second copy); to be executed by an Opus
> session from the start prompt in Appendix D.
> Everything needed is in this file, in the folder beside it (`patches/`, `prototype/`,
> `review/`), or one named document away.
>
> **RULED by the owner, 2026-12-29** (§6.1): all four of the author's recommendations. Nothing
> is left for the owner to decide before the run. §6.3 lists what the author settled inside
> those rulings and told the owner.
>
> **Mandate: remove the second mechanism, do not soften it.** Three stores stand behind one undo
> protocol today (a surface's, a drawing's, a text's), each with its own two lists, its own
> bound and its own way of telling the world; and the keys reach only ONE of them at a time,
> picked by a fixed order. After this plan there is one history class behind every undo, one
> stamp that orders the steps of every keeper, and one rule for what the keys reach: the newest
> step on the page a person works on, whoever keeps it. The two stack classes, the text's two
> arrays and both flip wrappers are gone, not wrapped.

**The survey item.** `docs/plans/unification-survey-plan.md` §1, what is left of it: its step 3
("one `History` class behind the three stores"), the part of its step 2 still open (a move
between surfaces), and the "fuller fix" the plan of moves and resizes left out of scope
(`docs/archive/undo-of-moves-and-resizes/undo-of-moves-and-resizes-plan.md` §4.11: "only one
order across them ... can undo typed, then moved, then typed in the order it happened").

## What a person can meet change

Each line: what they do, what happens after this plan, what happens today. All MEASURED on the
proving copy by a test that plays the real mouse and keys (§5), unless marked READ.

1. **A widget selected on a slide or on the desktop, Cmd+Z.** It takes back the newest thing
   done on that page, whoever kept it: a text box's typing if that came last, a step made
   inside a plain panel standing on the page, the page's own step. Today: the page's steps
   first, all of them, then the selected text's letters; a panel's steps only with the panel
   selected.
2. **Typing taken back from outside the text** (the box selected, no caret in it). One press
   takes back one whole edit, from the click that put the caret in to the click that took it
   out. Today: one press, one letter-step. Inside the text (a caret live) nothing changes: one
   press, a letter or so.
3. **Redo.** Shift+Cmd+Z brings again what was taken back last on that page, whoever keeps it.
   A new step on the page ends what could be redone there, for every keeper on the page (type
   in one text box, undo it, move a rectangle: the typing cannot be redone). Today each store
   dropped only its own redo.
4. **A widget carried from one surface to another** (a slide to the desktop, a panel to the
   page under it). Cmd+Z takes it back where it stood, from either side, and Shift+Cmd+Z
   brings it over again; the selection goes with it. Today: a step of neither, and nothing
   happens.
5. **A widget dragged to the bin.** Cmd+Z on the page it left puts it back where it stood, as
   after Delete (its wires, which the bin's drop cuts, are not rebuilt: §11). Today: no step.
6. **A widget dragged out of the bin onto a page.** Cmd+Z sends it back to the bin. Today
   neither key reaches it (backlog: "A widget an undo took back, dragged out of the bin by
   hand, is stuck").
7. **A copy of a text box, and a text box loaded from a file.** Nothing to undo. Today the copy
   can undo the original's typing, and a loaded text keeps its history (backlog,
   owner-pending: "A text's typing history rides a save and a copy; a drawing's does not").
8. **A very long editing session in one text.** Its history is bounded at 32 MB of letters, the
   oldest steps dropped first. Today it has no bound.
9. **The Undo and Redo cells** (Draw's toolbox, docked or floating) follow the same two
   subjects as the keys, so one can light for a step another keeper holds.

**What does not change.** Inside a text the keys are the text's. A note made with the text
tool goes away with its letters on Undo, never leaving an empty note. A Draw window's undo
(its drawing is its own page). Moving or closing a top-level window is no step. A document's
flow and a folder keep no steps. Undo is not global: its reach is one window's page, or the
desktop; the one crossing is a carried widget (4).

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

- A CoffeeScript GUI framework, a "web operating system" drawn on one `<canvas>`. Three
  sibling repositories under `/Users/davidedellacasa/code/Fizzygum-all`: `Fizzygum` (source,
  the build, the docs, this plan), `Fizzygum-tests` (the SystemTests and the harness),
  `Fizzygum-builds` (generated, never edited). Read the three `CLAUDE.md` files first.
- No modules: every class is a global, one class per file, the file named as the class. A new
  file under `src/` is picked up by the build with no list to edit; a file under
  `src/authoring/` belongs to the lazy `authoring` part, a file directly under `src/` or
  `src/basic-widgets/` to core (`buildSystem/parts.json`).
- A widget changes through SETTLING public methods; a method named `…NoSettle` is a core that
  runs inside someone's settle (`docs/architecture/layout.md`). Gates hold the naming.
- The tests are macros that play real input and compare pictures, byte for byte. Everything is
  run through `/Users/davidedellacasa/code/Fizzygum-all/fg` (absolute path, never piped).
- The build runs its static gates (the rows of `buildSystem/gates.js`). Read
  `docs/architecture/lint-and-static-checks.md` before judging a gate's line.

### 0.2 The arcs this one stands on

- **Undo of made widgets** and **undo of moves, resizes and turns** (both 2026-12-24;
  `docs/archive/undo-of-made-widgets/`, `docs/archive/undo-of-moves-and-resizes/`): a
  surface keeps as steps the widgets made on it and placed again on it. They gave the surface
  its history class (`SurfaceHistory`) and the resolver its order (row D10 of the second plan:
  the surface before a selected text). **This plan replaces that order** (§6.1, ruling 1).
- **Keys go to the focus** (2026-12-26; `docs/archive/keys-to-the-focus/`): the undo keys go
  through `WorldWdgt.focusVerbForKey` and `pressKey`; a person's close of a widget is a
  "removed" step.
- **A command is a row of a command table** (2026-12-29; `docs/archive/commands-as-rows/`): the
  Undo and Redo cells are rows of `src/CoreCommands.coffee`, each naming the world's query that
  answers its subject. This plan gives the redo row a subject of its own.
- **Paint** (`docs/architecture/paint.md`): a drawing keeps its own steps (pixels), in
  `DrawingHistory`.

### 0.3 What stands today (READ at Fizzygum `edcf0ee9`, Fizzygum-tests `b78bd2a8b6`)

- ONE protocol: `canUndo`, `canRedo`, `undo`, `redo`. Three classes answer it: `PanelWdgt` (a
  surface; `StretchableCanvasWdgt`, a drawing, overrides its cores), `StringWdgt` (a text) and
  `CaretWdgt` (for the text it edits).
- ONE resolver, `WorldWdgt.undoSubject(hostWindow)`, asked by the keys
  (`focusVerbForKey`, `pressKey`), by the Undo and Redo cells (their rows' `subject`), and once
  a cycle by `_keepEditingOnScreenNoSettle`, which announces a flip of the two answers.
- THREE stores: `src/SurfaceHistory.coffee` (181 lines), `src/authoring/DrawingHistory.coffee`
  (85 lines), and `StringWdgt.undoHistory`, one array of `TextEditingState`s the text walks
  with five writers.
- The order of the resolver: the live caret; else the surface under the focus while it has a
  step; else the focus while it has one. One store at a time.
- 684 SystemTests; both repositories level with their origin, and clean but for this plan's
  own files.

### 0.4 The reframes (read these before the design)

1. **The protocol was already one. The stores and the ORDER were not.** No work is needed on
   the keys, the cells or the verbs. The work is behind them: one class for the lists, and one
   way to say which of several histories holds the newest step.
2. **A stamp is the whole of "one order".** Each step carries the world's count of steps at the
   moment it last changed sides (recorded, taken back, taken again). The newest step among
   several histories is the one with the greatest stamp. No list is merged, no step is told to
   a second place, and each keeper still takes its own steps its own way.
3. **Undo and redo have different subjects.** With several keepers in reach, the keeper of the
   newest step to undo is in general not the keeper of the step taken back last. So the world
   answers two queries, `undoSubject` and `redoSubject`, from one core.
4. **The reach is a page, not the world.** A page is the outermost surface that takes marks at
   or above the focus, short of a window's edge: a slide's page, a plain panel in a window of
   its own, the desktop. The keepers in reach are that page and every surface and text standing
   on it, short of the windows nested there. Undo is not global, by the owner's word.
5. **A text is asked two ways.** Its caret takes a letter-step, as today. Asked from outside it
   takes a whole edit, because a person outside the text thinks of "what I typed there", not of
   letters.
6. **A carried widget is one step with two keepers.** The step is one record. Each of the two
   surfaces holds it in its own list, and when one takes it the other hears, so it has the same
   side on both.
7. **`History` is a browser global.** A class of that name replaces `window.History`, and a
   test plant that waits for "the class `History`" finds the browser's and patches the wrong
   object (MEASURED: four plants passed for that reason). The class is `UndoHistory`.

### The words this plan uses

- **Keeper**: a widget that keeps steps in a history of its own: a surface, a drawing, a text.
  A keeper answers `undoStamp`, `redoStamp` and `forgetRedo`.
- **Step**: a plain record a keeper makes and reads. The history writes two fields on it:
  `at` (its stamp) and `weight`.
- **Stamp**: the world's count of steps (`WorldWdgt.stampForAStep`) when a step last changed
  sides.
- **Page**: §0.4, 4. **Reach** of a widget: the keepers on its page (`UndoHistory.keepersInReachOf`).
- **Subject**: what a verb is sent to. The undo's subject and the redo's subject.
- **Edit** (of a text): the typing between a caret's arrival in the text and its leaving.
- **Plant**: a small file that rides a test runner's `--prelude=` rail and breaks ONE rule in
  the page, to see a named test fail by a named claim. A plant that leaves its test passing
  means the rule is held by nothing.
- **MEASURED** (a run named in §5 or Appendix A showed it), **READ** (the code says so; no run),
  **UNVERIFIED** (neither; none is load-bearing).

---

## 0.5 Cold-execution protocol (how to run this plan)

`ROOT` stands for `/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/one-order-of-undo`. Write each path out in a command: a shell
variable does not outlive one command here, and the working directory is not kept between
commands. Use `git -C <absolute repository>` for every git command, and `ROOT/fg` by its
absolute path, never piped.

1. **Read first**, in this order: `ROOT/CLAUDE.md`, `ROOT/Fizzygum/CLAUDE.md`,
   `ROOT/Fizzygum-tests/CLAUDE.md`; this plan, whole (§3 is the design, §7 the steps, Appendix
   B the patches file by file); `Fizzygum/src/macros/CLAUDE.md` (how a macro test is written
   and driven).
2. **Where things stand**: `ROOT/fg status`. Expect:
   - Fizzygum with nothing under `src/` or `buildSystem/` changed since `edcf0ee9`:
     `git -C ROOT/Fizzygum diff --stat edcf0ee9 HEAD -- src buildSystem` prints nothing, and
     `git -C ROOT/Fizzygum status --short` shows this plan's folder and two notes at most
     (` M docs/BACKLOG.md`, ` M docs/plans/unification-survey-plan.md`,
     `?? docs/plans/one-order-of-undo/`), or nothing if they are committed already;
   - Fizzygum-tests at `b78bd2a8b6` (`git -C ROOT/Fizzygum-tests rev-parse --short=10 HEAD`),
     clean; 684 tests; no leftover test browser (`ROOT/fg killz` if there is one).
   If source or tests moved since, the patches may still apply: §7 says what to do when one
   does not.
3. **Commit the plan first**, if step 2 showed it uncommitted: one docs commit in Fizzygum of
   exactly those three paths (`git -C ROOT/Fizzygum add docs/plans/one-order-of-undo docs/BACKLOG.md docs/plans/unification-survey-plan.md`),
   message `Docs: one order of undo, the plan` with your attribution lines, by
   `git commit -F <file>` (a backtick in a `-m` string is run by the shell). Run
   `ROOT/fg doc-narration` before it: its last line begins `OK — `.
4. **Then the units, in order: U1, U2, U3, U4** (§7). U1 to U3 are one loop each, the same
   eleven steps; U4 is the docs, the production tree, three audits, the notes, the ONE
   gauntlet and the close. A unit is committed only on its green gate, the tests repository
   first.
5. **Long operations** (the build, a capture, the presuite, the suite by finger, the
   gauntlet) are started ONCE in the background with their output redirected to a log, and
   waited for: the harness tells you when one ends. No polling loop. `fg` runs one long
   operation at a time, and nothing else heavy runs beside a suite whose verdict you quote.
   Expected: the build about two minutes, a unit's captures about six, the presuite about
   six, the suite by finger about two, the gauntlet about sixty. The whole run is about three
   hours and a half.
6. **Never**: push; `git stash`; edit a patch's design to pass a gate; capture over a picture
   this plan does not list; touch anything under `Fizzygum-builds/` by hand; pipe an `fg`
   call whose exit code you act on.
7. **When this plan and the tree disagree**: names are the authority, line numbers are not
   (grep the method name). A step that fails as this plan did not foresee is reported, not
   worked around: say what failed, with its log, and stop. §9 has the risks this plan knows
   and what each looks like.

---

## 1. The mechanism as it stands (READ at Fizzygum `edcf0ee9`; names are the authority, line numbers drift)

### 1.1 The protocol and its one resolver

Four methods make the protocol: `canUndo`, `canRedo`, `undo`, `redo`. `WorldWdgt.undoSubject
(hostWindow)` (`src/WorldWdgt.coffee`, about line 4179) answers who they are sent to:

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

Its readers: the keys (`focusVerbForKey` asks whether a subject answers the verb; `pressKey`
sends it, behind `canUndo` / `canRedo`); the Undo and Redo cells, whose rows in
`src/CoreCommands.coffee` both name `subject: "undoSubject"`; and
`_keepEditingOnScreenNoSettle`, which once a cycle reads the subject's two answers into
`_undoAnswersSeen` and announces a flip, so a cell's look follows a surface whose answers move
without anyone telling (a widget dragged off it, a widget destroyed).

### 1.2 Three stores

| | A surface | A drawing | A text |
|---|---|---|---|
| Class | `SurfaceHistory` (`src/SurfaceHistory.coffee`, 181 lines), field `PanelWdgt._surfaceHistory` | `DrawingHistory` (`src/authoring/DrawingHistory.coffee`, 85 lines), field `StretchableCanvasWdgt._history` | none: `StringWdgt.undoHistory`, an array of `TextEditingState`, and a redo array |
| A step | `{widget, kind, kept}`: made, removed or placed | a pixel rectangle or a whole painting, a self-inverse swap | a whole state of the text (letters, selection, caret slot) |
| Bound | 100 steps | 32 MB over both lists | none |
| Which step is taken | the newest whose widget is where the act finds it | the newest | the newest |
| A flip of the answers | derived by the world each cycle | told: `StretchableCanvasWdgt._changingMyHistory` | told: `StringWdgt._changingUndoHistory` |
| Saved, copied | no (transient) | no (transient) | YES: it rides both |

`SurfaceHistory` also holds three statics that are about a gesture, not about a history:
`standingOf` (where a widget stands before a gesture moves it), `notePlacedAgain` (the gesture
is over) and `surfaceKeepingStepsOf`.

### 1.3 What the order costs a person

MEASURED on today's build (§5.1, the scene `typed`): type in a text box, drag it, type in it
again, press Escape, then press Cmd+Z. The drag goes back first, and every later press does
nothing: the page has only a redo left and stays the subject, so the letters are out of
reach until the person clicks into the text. With a rectangle selected on the same page
the letters of the text box are never reached at all. A rectangle moved inside a plain panel
that stands on the page is reached only with the panel itself selected.

### 1.4 A gesture's end

`ActivePointerWdgt.drop` and `HandleWdgt.endOfNonFloatDrag` end in
`SurfaceHistory.notePlacedAgain stood`: if the widget stands again on the surface it was lifted
from, that surface records a "placed" step. A widget that came to stand anywhere else is no
step of anyone: carried to another surface, dropped on the bin, taken out of the bin.

### 1.5 The gates that read this shape

- `buildSystem/check-complexity-ratchets.js`: `METHOD_CEILINGS` holds `WorldWdgt` at 165
  methods, and a function's cognitive complexity at 15.
- `buildSystem/check-method-categories.js`: a `#: <category>` marker must have an INSTANCE
  method under it (a category holding only statics is `EMPTY_CATEGORY`).
- The dead-method and unresolved-send gates read both repositories: a method no one calls, or
  a send no class answers, fails the build.
- The `comment-narration` stink: a source comment says what IS (no "used to", "no longer",
  "previously").
- At run time, `WORLD_INVENTORY` holds every numeric class static to its value across a world
  reset: a counter of steps cannot be a class static.

---

## 2. Why it is shaped this way

Each store was built by the arc that needed it, on its own discipline: the text's with the
caret (snapshots, because a text's state is small), the drawing's with the paint app (a swap
of pixels, because a snapshot of a painting is not small, and a byte budget for the same
reason), the surface's with the marks (the widget itself, and a rule for which step can be
taken, because a widget can leave). The protocol in front of them was unified early, which is
why the keys and the cells never had to change.

The order of the resolver was chosen twice, each time between two stores: first the focus
before its surface (a text keeps the keys once it holds typing), then, when a move became a
step, the surface before a selected text (row D10), because the newest step of a page could
now be the move of that very text. The plan that chose D10 said what it could not do, and
filed it: one order ACROSS the stores needs something that says which store recorded last.

So the shape is not an accident to be cleaned up. It is two honest stages, and the survey's §1
names the third.

---

## 3. The design, by unit

The code is in `patches/`; Appendix B walks each patch. What follows is the shape and the
reason for each piece.

### 3.1 U1: one class behind every undo

**`src/UndoHistory.coffee`** (core), owned by its keeper. Two lists (`undoSteps`, the oldest
first; `redoSteps`, the step taken back last at its end), a `budget`, and the step still open
(`openStep`: a keeper may go on joining acts to its newest step, as a surface joins the nudges
of one widget).

```coffee
  record: (step, weight, staysOpen) ->      # the newest step; drops the redo list; then the oldest steps while
                                            # the undo list weighs more than the budget, never `step` itself
  stepToUndo: (canBeTaken) ->               # the newest step of the undo list the keeper's test accepts
  stepToRedo: (canBeTaken) ->
  takeForUndo: (canBeTaken) ->              # that step, moved to the redo list, stamped, answered
  takeForRedo: (canBeTaken) ->
  forgetWhere: (isIt) ->                    # let go of steps, in either list
  forgetRedo: ->
```

Three things are the history's and no keeper's:

- **The stamp.** `step.at = world.stampForAStep()` when a step is recorded and whenever it
  changes sides. The count is a field of the world instance (`WorldWdgt._stepsStamped`), not
  a class static, because the inventory audit holds class statics across a reset (§1.5).
- **The weight budget.** A keeper states its budget when it makes its history and what each
  step weighs as it records it: a surface, one a step and a hundred steps; a drawing and a
  text, the bytes a step holds and 32 MB. One loop serves the three bounds.
- **The flip.** `_changing` runs a change of the lists and tells the world
  (`noteUndoAnswersChanged`) when either list came to hold a step or to hold none. Both keepers'
  flip wrappers go.

**A step SWAPS.** Taking a step puts back what it holds and leaves in it what it replaced, so
an undo and a redo of a step are one act of its keeper. The drawing already worked so; the
surface's placed steps too. The text is moved onto it: it holds the state it stands at
(`_stateKept`), each step holds the state before it, and `_swapStateWith` exchanges the two.
The text's two arrays and its pop methods go.

**What each keeper keeps of its own** (hooks on `PanelWdgt`, which the drawing overrides):
`_historyBudget`, `_weightOfStep`, `_stepCanBeTaken(step, back)`, and the funnel `_recordStep`.
The three statics about a gesture move from `SurfaceHistory` to `PanelWdgt`, the class of the
surface they speak of.

**Ruling 4 lands here.** `StringWdgt._history` and `_stateKept` are transient for a save and
for a copy, as the surface's and the drawing's histories already were: a copied or a loaded
text starts with nothing to undo. One rule for the three keepers, and the backlog's question
is closed.

Nothing a person does changes in U1 but ruling 4 and the text's bound.

### 3.2 U2: the keys reach the newest step on the page

**The reach** (two statics of `UndoHistory`):

```coffee
  @pageOf: (aWdgt) ->
    page = aWdgt.surfaceTakingMarksOnMe()
    page = outer  while (outer = page?.parent?.surfaceTakingMarksOnMe())?
    page

  @keepersInReachOf: (aWdgt) ->
    page = UndoHistory.pageOf aWdgt
    return (if aWdgt.undoStamp? then [aWdgt] else [])  unless page?
    keepers = [page]
    holders = [page]
    while (holder = holders.pop())?
      for child in holder.children when child isnt world.hand and not child.isFrame?()
        keepers.push child  if child.undoStamp?
        holders.push child
    keepers
```

`Widget.surfaceTakingMarksOnMe` already stops at a window's edge (it is the climb a stroke's
press makes); `pageOf` repeats it to the outermost. The walk down skips windows nested on the
page and what the hand carries. Where the focus stands on no page (in a document's flow, in a
folder), the reach is the focus alone, if it keeps steps: a text in a document undoes its own
typing, as today.

**The keeper protocol**, three methods on `PanelWdgt` and `StringWdgt`: `undoStamp` (the stamp
of the step its undo would take, or undefined), `redoStamp`, `forgetRedo`. `canUndo` and
`canRedo` become `@undoStamp()?` and `@redoStamp()?`.

**The two subjects**, one core:

```coffee
  undoSubject: (hostWindow) -> @_historySubject hostWindow, true
  redoSubject: (hostWindow) -> @_historySubject hostWindow, false

  _historySubject: (hostWindow, back) ->
    return @caret if @caret? and (!hostWindow? or hostWindow.contents?.isAncestorOf @caret.target)
    focus = @editableEditorFocus hostWindow
    return undefined  unless focus?
    keepers = UndoHistory.keepersInReachOf focus
    subject = keepers[0]
    newest = 0
    for keeper in keepers
      stamp = (if back then keeper.undoStamp() else keeper.redoStamp()) ? 0
      [subject, newest] = [keeper, stamp]  if stamp > newest
    subject
```

With no step in reach the page answers (the first keeper), with nothing to undo, as today. The
redo row of `CoreCommands` names `subject: "redoSubject"`; the keys ask the subject of their
own verb; the per-cycle look reads `undoSubject().canUndo()` and `redoSubject().canRedo()`.

**One line in a reach.** A step recorded by one keeper drops what every OTHER keeper in its
reach kept for redo (`UndoHistory.endRedosAround`, called by the two funnels that record:
`PanelWdgt._recordStep` and `StringWdgt.pushUndoState`). Without it a redo could bring back
typing over a page that has moved on.

**A text from outside, an edit at a time** (ruling 2). Each step of a text carries the number
of the edit it was recorded in (`StringWdgt._edit`, raised when a caret arrives:
`noteEditBegins`, which is `clearUndoHistoryIfOnlyFirstClickPositioning` renamed for what it
now does; and at each step recorded with no caret in the text, so a program's push is an edit
of its own). `StringWdgt.undo` with no caret takes `_takeAnEdit(true)`: every step of the
newest edit, and on through edits beyond it while the letters still read the same (an edit
that only moved the caret shows nothing from outside).

**A note's first typing belongs to its making.** With the newest step taken first, a note made
with the text tool would lose its letters before it went, and stand empty. The rule, stated
once and with no flag: a text that goes when left empty (`TextWdgt.goesWhenLeftEmpty`: the
text tool's note on a page, and a drawing's pending text) forgets its history as an edit of it
ends, if that history leads back to no letters (`StringWdgt.undoLeadsBackToNoLetters`). The
page's "made" step is then the newest, and its undo takes the note with its letters. This
keeps today's behaviour for a person, on a page and in a Draw window.

`WorldWdgt` gains two methods (`redoSubject`, `_historySubject`): its ceiling goes 166 to 168
with a dated reason beside the number (U1 took it 165 to 166 for `stampForAStep`).

### 3.3 U3: a carried widget is one step of both surfaces

`PanelWdgt.standingOf` reads two more facts at the lift, because the gesture's end cannot ask
them: `keepsSteps` (does the surface it stands on keep its steps: a window on the desktop is no
step, and is no such window once it stands on a page) and `rested` (does it rest in the bin or
on the shelf). `PanelWdgt.notePlacedAgain` becomes **`PanelWdgt.noteGestureEnded(stood)`**,
which reads where the widget came to stand:

| It came to stand | The step | Told to |
|---|---|---|
| on the surface it stood on | placed (as today) | that surface: `noteWidgetPlacedOnMe` |
| in the bin or on the shelf | removed, with the place it stood at | the surface it left, where it kept the widget's steps: `noteWidgetCarriedOffToStorage` (which also takes the focus, as a close does) |
| on a holder, having rested in the bin | made | the holder: `noteWidgetMadeOnMe` |
| on another holder that keeps places | ONE moved step `{widget, kind: "moved", on, kept: {surface, place}}` | each of the two that keeps steps: `noteWidgetMovedBetween` |
| on a holder that keeps no place (a document's flow, a window taking it as its content) | none, as today | no one |

**A moved step's undo and redo are one act** (`PanelWdgt._swapHolderOfNoSettle`): the widget
goes from the holder it stands on (`step.on`) to the one the step keeps, stood there as kept
(`_standAsKeptNoSettle`, factored out of the put-back a removed step already used); the step
then names that holder as `on` and keeps the one it left. The OTHER holder hears
(`noteStepTakenElsewhere`, `UndoHistory.noteTakenElsewhere`), and the step changes sides in its
history too. A moved step can be taken while its widget stands on `step.on` and the other
holder shows on a screen: a step whose other surface is collapsed away waits until it shows.

**The focus goes with the widget.** A widget that crosses from one plane to another (out of a
turned window, or into one) gets or loses the island that turns it, and the editor focus is
that island's figure, not the widget. So the swap moves the focus to the widget's figure where
it lands, when the focus was its figure where it stood. Without it the focus is left on
nothing, and the next press has no subject (MEASURED: §5.6).

**A lift the browser cancels** (the pointer leaves the window with a widget in hand) ends in
the hand's same drop, wherever the widget comes to stand. It is a carry like any other, and a
step by the same table.

Both holders can be in ONE reach (a panel on a page, and the page): the step is one record
with one stamp, the first keeper asked takes it, the other hears, and one press does it.

### 3.4 U4: the docs

Five architecture documents and the macro patterns' list name what U1 to U3 replace, and are
brought to the present tense in one unit, with the backlog and the survey's §1. Between U1 and
U4 those documents lag the code: that is stated here so no one reads it as a finding. (U3's
patch changes four of them by two test names only: a test it renames is renamed where a
document cites it. READ: no gate holds those names.)

---

## 4. The argument

### 4.1 Why a stamp, and not one list

One list for a page would need every keeper to tell its steps to a second place, and that
place to know how to take each kind back or to call the keeper again. The keeper's own list
would still be needed (a text's caret undoes within the text; a drawing's budget is its own).
That is two mechanisms where there was one. A stamp adds one number to a step and one loop to
the resolver, and every keeper goes on taking its own steps its own way. The earlier plan
named this as the cheapest form of the fix (§4.11 of the moves plan: "a stamp saying which
history recorded last").

### 4.2 Why one class, and not three stacks with a shared stamp

The three stacks were the same two lists with three bounds and two flip wrappers. The parts
that differed are a keeper's to say: what a step holds, what it weighs, whether it can be taken
now. Those are four hooks. The class takes the rest, so a new keeper (the sheet has two
funnels, by the survey's count) writes its step and its hooks and nothing about lists, bounds,
stamps or announcements.

### 4.3 Why the reach is a page

MEASURED on the prototype (§5.1): with the reach as the surface under the focus alone
(the smallest change to today), a rectangle moved inside a panel is still out of reach from
the page, and a text's typing from the next widget. With the reach as the whole world, Cmd+Z in
one window takes back work in another, out of sight. The page is what a person looks at while
they work; the window's edge is the line they already know (a stroke's press stops there too).
The owner chose it from a page to try, both reaches side by side (ruling 1).

### 4.4 Why a text takes a whole edit from outside

Inside a text a person watches the caret and undoes letters. Outside it, with a rectangle
selected, twenty presses to take back one sentence would make the one order worse than today's
separate orders. An edit (caret in to caret out) is the step a person sees from there. The
nudges of one widget are already one step for the same reason.

### 4.5 Why a carried widget is one step kept twice

If only the surface left kept it, Cmd+Z right after the drop (the focus is the widget, now on
the other surface) would do nothing: today's complaint. If only the surface reached kept it,
the page a person carried a widget off could not get it back with the page selected. Two
separate steps would let one be taken and the other stay, a step whose widget is elsewhere.
One record held by both, each hearing when the other takes it, has none of these.

### 4.6 Why now

The command table made the Undo and Redo cells rows that name their subject, so a second
subject is one word in one row. The moves plan filed this as its fuller fix, and its row D10
is the one rule a person trips on. The next app to gain undo (a sheet's entry and style) should
record into one class, not copy a fourth stack.

---

## 5. What was measured

Four places, in the order the work went. Appendix A.2 has every run's line and where its
log's facts are kept.

- **Today's build** (`edcf0ee9` / `b78bd2a8b6`), driven by the real mouse and keys.
- **The prototype**: one file injected into a built page (`prototype/first-prototype/one-order-plant.js`),
  no source changed. It stood the three stores behind one order to see what a person and the
  suite would meet, before any design was fixed.
- **The proving clones**: real git clones of both repositories under
  `Fizzygum-tests/.scratch/`, with their own build and their own `fg`
  (`FG_TEST_RAILS=1 FG_TMP=<dir> <clone>/Fizzygum/fg <cmd>`), where each unit was written,
  committed and tagged.
- **The rehearsal**: a second pair of fresh clones at the same two commits, where the plan's
  PATCHES were applied and every step of §7 was played as written, the pictures CAPTURED
  there, never copied. The hashes in `prototype/results/moved-references-uN.json` are the
  rehearsal's.

### 5.1 The premise, on today's build and on the prototype

`prototype/first-prototype/scenarios.js <scene> [baseline|plant]`; the outputs are
`prototype/first-prototype/results/run-*.txt`. Each scene is the real mouse and keys on a
Slides window.

| Scene | Today | With the prototype (the reach a page) |
|---|---|---|
| `typed`: a text box typed in, dragged, typed in again, Escape, then Cmd+Z five times | The first press takes back the drag. The other four do nothing: the page has only a redo left and stays the subject, so the letters are out of reach | The presses take back the second typing, the drag, the first typing, in the order they happened; Shift+Cmd+Z brings them again in order |
| `left`: a rectangle dragged from the page to the desktop, Cmd+Z right after | Nothing: the desktop is the subject and has no step. From the page, an undo takes back an earlier step and leaves the rectangle on the desktop | Cmd+Z takes the rectangle back to its place on the page, from the desktop and from the page; Shift+Cmd+Z brings it over again |
| `nested`: a rectangle made in a plain panel on a page, the panel then dragged, Cmd+Z right after | The rectangle goes to the bin: the panel is the focus and a surface itself, asked before the page | The panel goes back first (the newest step), then the rectangle |
| `bin`: a rectangle dragged from the page onto the bin, Cmd+Z | Nothing, with nothing as the subject | The page takes the focus and Cmd+Z puts the rectangle back where it stood |
| `copy`: a text typed in, copied; the copy's undo | The copy undoes the ORIGINAL's typing (its text goes from "start one" to "start on") | (not the prototype's: ruling 4, U1) |
| `away`: a rectangle dragged from the page into a document's flow, Cmd+Z right after | Nothing | Nothing right after (a flow keeps no steps); the prototype's page kept a step. **The plan as built keeps none** (§5.10): a flow keeps no place a redo could use |

### 5.2 The prototype in the suite: seven tests notice, and they are the seven the units restate

The whole suite at dpr 1 with the prototype riding the runner's `--prelude=` rail, once for
each reach then on the table (A: what is selected and its page's surface; B: everything on
the page): `tests: 684 | failed: 7` both times, the SAME seven tests
(`SystemTest_macroAMadeWidgetIsAStepOnlyWhereItIsKept`, `…AMoveIsAStepOnlyWhereItsWidgetStays`,
`…RedoPutsAWidgetBackAsItsSurfaceKeptIt`, `…UndoKeysReachTheSurfaceUnderASelectedWidget`,
`…UndoPutsBackAWidgetAHandleChanged`, `…UndoSkipsAMarkThePersonMoved`,
`…UndoTakesBackAWidgetMadeOnASurface`). Each states the rule this plan replaces: the order of
the resolver (one test), or "a carried widget is a step of neither" (six).

An earlier version of the prototype made nine fail. Two were faults of the prototype, and one
of them is why the note rule exists: with the newest step taken first, a note made with the
text tool lost its letters before it went and stood empty on the page
(`SystemTest_macroATextToolsNoteIsAStepOfItsSurface`, which the suite found and the scenes had
not). The count quoted above is from the final prototype.

When the real units were built, the suite after U1 failed only tests whose pictures list a
class's members (§5.4); after U2 only the ten of U2's list and the one restated; after U3,
before any test was touched, exactly the six tests restated in U3. No test outside the seven
changed what it asserts.

### 5.3 What the owner tried and saw

`review/index.html` (pictures of the four scenes, today beside the prototype) and three pages
to try by hand (today; reach A; reach B), made by `prototype/first-prototype/make-try.js`.
The owner ruled from them (§6.1), and asked whether undo becomes global; §3.2's reach and
claim 5 of U2's test are the answer.

### 5.4 U1 on the proving clones

The build passed every gate with one number moved (`WorldWdgt`'s methods, 165 to 166). The
suite then failed thirteen tests, each by a picture that lists a text's members or the core
classes; captured again and LOOKED at, each shows only those rows. Presuite green. One class
name was changed on the way: a class named `History` replaced `window.History`, and four
plants that waited for "the class" patched the browser's object and PASSED (§0.4, 7). Under
its final name the class stands lower in the code browser's list of core classes than the
rows two of the thirteen show, so those two keep today's pictures: U1 moves the pictures of
eleven tests (MEASURED on the rehearsal, whose captures are the plan's table).

### 5.5 U2 on the proving clones

Two gates failed the first build and each was answered at its cause: a function's cognitive
complexity (17 against 15: `pageOf` was split out of `keepersInReachOf`), and
`EMPTY_CATEGORY` (the statics stand under categories that hold instance methods). Ten
tests' pictures moved (the same kind of rows). Presuite green (13 legs).

### 5.6 U3 on the proving clones

Presuite: `PRESUITE EXIT=0 OK — static:PASS(197s) dpr1:PASS(140s) script:PASS(124s)
apps:PASS(117s) parts:PASS(94s) menusweep:PASS(40s) pinsweep:PASS(12s) graph:PASS(13s)
paint:PASS(136s) refs:PASS(2s) census:PASS(17s) serialization:PASS(170s) fracplane:PASS(16s)
total=342s`, 687 tests.

Two things no presuite leg plays were found here, and each shaped a step of §7:

- **The suite by finger at dpr 1 failed eleven tests** on stale finger pictures:
  `fg recapture --auto` captures under the mouse only. Captured under the finger and LOOKED
  at (the same rows), the suite by finger read `668 tests, failed: 0`. So a unit captures both
  pointers (`capture-both.sh`) and plays the suite by finger before its commit.
- **A probe on a turned window found a gap in the product**: Cmd+Z took a rectangle back from
  the desktop into a page turned 20 degrees, and Shift+Cmd+Z then did nothing. The focus had
  been the island that wrapped the rectangle on the desktop, which went with it, leaving no
  focus and so no subject. `_swapHolderOfNoSettle` now moves the focus with the widget; claim
  7 of U3's test holds it, and a plant proves the claim.

### 5.7 The reach walk's cost

`prototype/first-prototype/walk-cost.js` on the last unit's build: a slide's page holding N
widgets, one in ten a text box and one in ten a plain panel, one selected; the time of
`world.undoSubject()` plus `world.redoSubject()`, which the world reads once a cycle.

| Widgets on the page | Keepers in reach | The two reads, a cycle | A whole idle cycle |
|---|---|---|---|
| 0 | 1 | 0.0008 ms | under 0.1 ms |
| 100 | 21 | 0.0023 ms | under 0.1 ms |
| 1,000 | 201 | 0.0175 ms | 0.1 ms |
| 5,000 | 1,001 | 0.093 ms | 0.5 ms |

Output: `prototype/first-prototype/results/walk-cost.txt`. The two reads are a
mean over 200 to 2,000 rounds; a cycle's time is the median of thirty, read on a clock that
ticks in tenths of a millisecond. On a page far past what a person builds the walk is about a
fifth of an idle cycle: no cache is needed, and none is kept.

### 5.8 Every axis a leg plays

`prototype/axis-matrix.js` on the last unit's tree: the three new tests on thirteen axes
(mouse and finger at both densities; the script drive, alone, by finger and at dpr 2; the
virtual clock, alone and by script; WebKit at both densities and by finger at dpr 2; normal
speed), five plays each: `AXIS MATRIX OK: 195 plays, 3 test(s) × 13 axes × 5`. The seven
restated tests, two plays each: `AXIS MATRIX OK: 182 plays, 7 test(s) × 13 axes × 2`.

### 5.9 Today fails each new test by its claim; every rule has a plant

On a build of today's two commits with the three new tests' folders beside it:
`…ACopiedOrLoadedTextHasNothingToUndo` fails (a) and (b); `…UndoTakesTheNewestStepOnThePage`
fails at the premise of (1); `…ACarriedWidgetIsOneStepOfBothItsSurfaces` fails (1) (Appendix
C has each).

Eighteen plants, each breaking ONE rule in the page, each seen failing a named claim of a
named test on the last unit's tree (`prototype/plant-table.json`; Appendix A.3). Two were
written because a claim passed on today's code too, so nothing held it: claim (c) of U1's
test, and the backlog's "a panel holding steps of its own, dragged" (claim 4b of U2's test).

### 5.10 Where a carry is no step

`prototype/first-prototype/carry-limits.js` on the last unit's build, the real mouse and keys:
a page holding two rectangles, one nudged (a step of the page), then the other dragged off
the page. Its output is `prototype/first-prototype/results/carry-limits-<case>.txt`.

| The rectangle is dropped | Where it stands | The page | Cmd+Z right after | Cmd+Z after a click on the bare page |
|---|---|---|---|---|
| into a document's flow | in the flow | no new step | nothing (the focus stands on no page, and keeps no steps) | takes back the nudge; the rectangle stays in the document |
| into a folder window | on the shelf, the folder holding an icon of it | a removed step, and the focus | puts the rectangle back on the page; the folder keeps its icon | takes back the nudge |
| into an empty window, as its content | in the window | no new step | nothing | takes back the nudge; the rectangle stays in the window |

The first and the third are today's behaviour, kept: neither holder keeps a place (§3.3's
table, its last row). The second is new, by the table's second row: a folder files what is
dropped on it, so the gesture's end finds the widget resting in storage. §11 files each.

### 5.11 The rehearsal, the audits, the production tree, the gauntlet

Each unit was then played on the rehearsal clones from this plan's own patches, by §7's steps
as written. Appendix A.2 has every line; in short:

- **U1, U2, U3.** Both patches applied with `git apply`; the build green with only the stated
  number moved; the pictures captured there, under both pointers at both densities, and the
  set that moved DERIVED from those captures (120, 108 and 4 pictures), which is the table
  `check-moved-references.js` reads; every crop looked at; each new test on thirteen axes,
  three plays each, and the restated tests two; four followers a unit with no inventory
  line; 3, 11 and 18 plants, each biting; the presuite green, thirteen legs (358, 349 and 364
  seconds); the suite by finger with no failure (666, 667 and 668 tests).
- **The tree the rehearsal reached at U3 is the proving clones' tree**: `src/`,
  `buildSystem/` and `docs/architecture/` file for file, every picture byte for byte. Ten
  test files differ by one line each, the words that name this plan (its path there, its
  file's name here, since the path moves at the close).
- **U3's rehearsal stopped once**, at the restated tests' axis step: the list
  `u3-restated-tests.txt` had not been copied into the rehearsal's copy of this folder. Put
  there, the unit went on from that step with the tree untouched. A run reads this folder
  itself.
- **U4.** The docs patch (six lines `M`), the build, `fg homepage` (`HOMEPAGE EXIT=0 OK`), the
  three audits on the 24 touched tests (each `GATE PASSED`), `close-notes.py` with the line
  §7 quotes, `fg doc-narration`. The six documents then stand as the proving clones' do.
- **The gauntlet**, alone on the machine, on that tree: `GAUNTLET EXIT=0 OK`, 34 legs, every
  one `PASS`, 61 minutes. Then the move to the archive, no pointer left to the old path in
  either repository, `fg doc-narration` again, and the commit.

The gauntlet's verdict line, whole:

```
GAUNTLET EXIT=0 OK — static:PASS(172s) dpr1:PASS(440s) script:PASS(301s) apihold:PASS(479s)
dpr2:PASS(484s) webkit:PASS(569s) apps:PASS(126s) parts:PASS(100s) menusweep:PASS(56s)
pinsweep:PASS(9s) graph:PASS(17s) selftests:PASS(2436s) paint:PASS(482s) tiernaming:PASS(485s)
settle:PASS(978s) capstone:PASS(504s) refs:PASS(170s) revisits:PASS(508s) census:PASS(13s)
serialization:PASS(171s) storage:PASS(478s) islandtruth:PASS(485s) vmtruth:PASS(486s)
finger:PASS(733s) dpr2-script:PASS(307s) webkit-script:PASS(346s) paint-script:PASS(261s)
tiernaming-script:PASS(282s) settle-script:PASS(883s) capstone-script:PASS(324s)
revisits-script:PASS(354s) storage-script:PASS(386s) islandtruth-script:PASS(371s)
vmtruth-script:PASS(320s) total=3639s (2026-12-29 18:09:28)
```

---

## 6. Decisions

### 6.1 Ruled by the owner, 2026-12-29 (each was the author's recommendation)

| | The question | Ruled | What it means for a person |
|---|---|---|---|
| 1 | What does Cmd+Z reach with a widget selected? | **The whole page** (a slide's page, or the desktop), whoever keeps the step; it takes the newest. | Undo goes back through what you did on the page in the order you did it. **This replaces the ruling of 2026-12-24** (row D10 of the moves plan: a selected text box yields to the page's steps before its letters). |
| 2 | From outside a text, how much does one press take back? | **One whole edit** (click in to click out). Inside the text, a letter or so, as today. | One press per thing you typed, not per letter. |
| 3 | A widget carried from one surface to another, and to the bin? | **One step kept by both surfaces**; a drag to the bin is the step Delete makes. | Cmd+Z right after the drop takes it back, from either side. |
| 4 | Does a text's typing history ride a copy and a save? | **No.** A copy and a loaded text start with nothing to undo. | A copy cannot undo the original's typing. Settles the backlog's owner-pending line. |

The owner also asked whether this makes undo global. It does not, and the plan holds it so:
the reach ends at a window's edge from both sides (§3.2; `SystemTest_macroUndoTakesTheNewestStepOnThePage`,
its claim 5, with a plant for each side).

### 6.2 Still the owner's

Nothing. The start prompt carries no answer to wait for.

### 6.3 Settled by the author inside those rulings, and told to the owner (say if any should be otherwise)

1. **Redo ends when a new step is recorded on the page**, for every keeper on the page (§3.2,
   "one line in a reach"). Other apps behave so. Today each store dropped only its own redo.
2. **A text's history is bounded**, 32 MB of letters, as a drawing's is of pixels. It had no
   bound.
3. **A note's first typing belongs to its making** (§3.2): Undo after a note's edit takes the
   note with its letters, as today. Stated as a rule of any text that goes when left empty, so
   a Draw window's pending text follows it too and its undo is unchanged.
4. **A widget dragged out of the bin counts as made where it lands** (§3.3), which closes the
   backlog's "A widget an undo took back, dragged out of the bin by hand, is stuck".
5. **The class is `UndoHistory`**, not `History` (§0.4, 7).
6. **One ceiling rises, twice**, each time with its dated reason beside the number:
   `WorldWdgt`'s methods, 165 to 166 (U1: `stampForAStep`) and 166 to 168 (U2: `redoSubject`,
   `_historySubject`). A ceiling does not shape the design (the owner's rule of 2026-11-16).
7. **A step whose other surface does not show waits** (§3.3): with a Slides window collapsed,
   Cmd+Z on the desktop does not pull a widget back into a page nobody sees.
8. **The selection goes with a widget an undo moves between surfaces** (§3.3), through a
   turned window too.
9. **A lift the browser cancels is a carry** (§3.3): where the widget comes to stand is what
   the step says.
10. **An undo of a drag to the bin does not rebuild the widget's wires** (§11): the bin's
    drop cuts them, as "Move to trash" does, and the step keeps the widget and its place. Filed.
11. **Seven tests are restated and two of them renamed** (Appendix C.4): each held the rule a
    ruling replaces.
12. **The docs are one last unit** (§3.4).

---

## 7. The units

One unit is one commit in each repository it touches. U1 to U3 each close on a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite` and a green suite by finger; U4, docs
only, on the run's one green `fg gauntlet`. The start prompt grants each commit on that green
gate, and no push. The order is U1, U2, U3, U4, and each needs the one before.

`ROOT` stands for `/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/one-order-of-undo`. Write each path out in a command.

**If a patch does not apply** (`git apply --check` fails: the tree moved since `edcf0ee9` /
`b78bd2a8b6`): do not force it. Read Appendix B, which says for each file what changes and
why, re-read each method it names in the tree you have, and make the same change by hand.
Then diff your result against the patch's intent hunk by hunk. If Appendix B does not settle
it, stop and report.

**One number of one gate moves, twice, and no other in the run.** `WorldWdgt`'s method ceiling
in `buildSystem/check-complexity-ratchets.js` goes 165 to 166 in U1 and 166 to 168 in U2; each
patch carries the number with its dated reason. Every other gate passes with no number
adjusted (MEASURED on the proving clones and again on the rehearsal). Two gates print a NOTE
that invites a tighter number (`method-categories`, `call-separation`): they print it today
too, and neither is this run's to act on. If a gate asks for anything else, stop and report.

**A command's working directory.** "From `Fizzygum-tests`" means: change to
`/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests` in the same command, as the
command's first word (`cd /Users/…/Fizzygum-tests && node scripts/…`). Give `--prelude=` and
`--tests-repo=` absolute paths, written out. The plan's own programs are run by their
absolute path: each finds the tests repository beside the `Fizzygum` folder above it and loads
its Puppeteer from there.

**The loop of U1, U2 and U3** (the steps of each unit below name only what is its own):

1. **Apply** the unit's two patches, checking each first:
   `git -C ROOT/Fizzygum apply --check PLAN/patches/uN-fizzygum.patch`, then the same without
   `--check`; `git -C ROOT/Fizzygum-tests apply --check PLAN/patches/uN-tests.patch`, then the
   same without. Then `git -C <repo> status --short` for each: the unit says what it shows.
2. **Read** what you applied against Appendix B's section for the unit.
3. **Build**: `ROOT/fg build > /tmp/fg-build-run.log 2>&1` in the background. Expect
   `/tmp/fg-build.verdict` to read `BUILD EXIT=0 OK`. The build runs every static gate.
4. **Capture** the unit's pictures, both pointers, both densities (about five minutes for
   eleven tests; in the background):
   `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=PLAN/prototype/results/uN-pictures.txt > /tmp/uN-capture.log 2>&1`.
   It prints one line a test, `<name> mouse rc=0 finger rc=0`. Every line must read so. (A
   test declared mouse-only would read `finger rc=2`; none of this plan's is.) A capture
   refuses a stale build: build first. A capture also rewrites the `.js` record beside each
   picture of the test, pixels and names unchanged: commit those as they come.
5. **Check what moved** against the plan's measurement, hash by hash:
   `node PLAN/prototype/check-moved-references.js --unit=uN`. Its last line begins `OK — `.
   **A picture that moved and is not listed, or a listed one with another hash, is a FINDING:
   stop and report. Never capture over it.**
6. **LOOK** at what moved, before the commit:
   `node PLAN/prototype/crop-replaced-references.js --out=/tmp/uN-crops`, then the same with
   `--out=/tmp/uN-crops-finger --pointer=finger`. Each writes one picture a replaced shot, the
   old on the left of a magenta bar and the new on the right, cropped to what differs. Open
   them (the Read tool shows a PNG). The unit says what they must show, and nothing else.
7. **The unit's new test on every axis**, and the tests the unit restates:
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 <the new test>`
   ends `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3`; the unit gives the second command
   where it restates tests.
8. **The new test leaves the world as it found it.** From `Fizzygum-tests`, four runs, one
   after another, all into one log:
   `node scripts/run-sequence-headless.js <the new test> SystemTest_macroAnalogClockInspectEdit >> /tmp/uN-followers.log 2>&1`,
   then with `--pointer=finger`, then with `--drive=script`, then with both. Each exits 0, and
   `grep -c WORLD_INVENTORY_ /tmp/uN-followers.log` prints 0.
9. **The plants** of the units so far:
   `node PLAN/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN`. It ends
   `PLANT CHECK OK: <n> plants, each seen failing by its claim`; the unit gives `<n>`. A plant
   that leaves its test PASSING means the piece is not in your tree, or is held by nothing:
   stop and report.
10. **The unit's gate**: `ROOT/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the background;
    `/tmp/fg-presuite.verdict` reads `PRESUITE EXIT=0 OK` with every leg PASS. Then the suite
    by finger at dpr 1, which no presuite leg plays; from `Fizzygum-tests`:
    `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/uN-finger.log 2>&1`
    in the background; exit 0, and its summary line reads `failed: 0`.
11. **Commit**, the tests repository first, then Fizzygum. The messages are files beside the
    plan: copy `PLAN/messages/uN-tests.txt` to `/tmp/msg.txt`, append your attribution lines,
    `git -C ROOT/Fizzygum-tests add -A`, read `git -C ROOT/Fizzygum-tests status --short`
    (only what the unit says), then `git -C ROOT/Fizzygum-tests commit -F /tmp/msg.txt`. The
    same for Fizzygum with `PLAN/messages/uN-fizzygum.txt`.

### U1. One class behind every undo; a copied or loaded text has nothing to undo

Both repositories. What a person can meet change: lines 7 and 8 of "What a person can meet
change", and nothing else.

1. Apply `u1-fizzygum.patch` (12 files) and `u1-tests.patch` (27 files). `git status --short`
   after it: Fizzygum, 2 lines `D` (`src/SurfaceHistory.coffee`,
   `src/authoring/DrawingHistory.coffee`), 9 lines `M`, 1 line `??` (`src/UndoHistory.coffee`);
   Fizzygum-tests, 25 lines `M`, 1 line `??` (the new test's folder).
2. Read Appendix B.1, and the header of `src/UndoHistory.coffee`, which is the reference for
   what a keeper states and what the class does for it.
3. Build. The patch raises `WorldWdgt`'s method ceiling 165 to 166, with its reason.
4. Capture `PLAN/prototype/results/u1-pictures.txt` (eleven tests).
5. `check-moved-references.js --unit=u1` prints
   `unit u1, expected: 120 pictures added (0 a new test's), 120 replaced; 0 test(s) removed whole (0 pictures gone with them)`
   and then its `OK — ` line: thirty shots of eleven tests, each under two pointers at two
   densities. The new test takes no picture.
6. The crops (thirty a pointer) must show, and only show, an inspector's list of a text's
   members, old beside new: the same rows one row lower or a few pixels off, or the list's
   scroll thumb a pixel off. The list is as long as the text's members, which this unit
   changes (its two arrays of states give way to one history and the state kept, and the
   methods that took a state have other names), and each of these tests scrolls it by a
   fixed amount. No crop is taller than 180 pixels, and none shows anything but a member
   list and its scrollbar. (MEASURED and LOOKED at on the
   rehearsal, both pointers.)
7. The new test: `SystemTest_macroACopiedOrLoadedTextHasNothingToUndo` (Appendix C.1). No test
   is restated in U1: the other 25 edited files (24 files of twenty tests, and one rig) change
   the NAMES their words and probes use (the history's class and its keeper's field), which
   the presuite plays.
8. The followers, with the new test.
9. `plant-check.js --unit=u1` ends `PLANT CHECK OK: 3 plants, each seen failing by its claim`.
10. The presuite (685 tests), then the suite by finger. The presuite's `serialization` leg
    plays the rig the patch edits (`scripts/serialization-roundtrip-headless.js`: a text's
    transients by their new names).
11. Commit: `messages/u1-tests.txt`, then `messages/u1-fizzygum.txt`.

### U2. The undo keys take the newest step on the page

Both repositories. Lines 1, 2, 3 and 9 of "What a person can meet change".

1. Apply `u2-fizzygum.patch` (11 files) and `u2-tests.patch` (4 files). `git status --short`:
   Fizzygum, 11 lines `M`; Fizzygum-tests, 2 lines `M` (the restated test's two files) and 1
   line `??` (the new test's folder).
2. Read Appendix B.2, then `WorldWdgt._historySubject` and the two statics
   `UndoHistory.pageOf` and `UndoHistory.keepersInReachOf` in the tree.
3. Build. The patch raises `WorldWdgt`'s method ceiling 166 to 168, with its reason.
4. Capture `PLAN/prototype/results/u2-pictures.txt` (ten tests).
5. `check-moved-references.js --unit=u2` prints
   `unit u2, expected: 108 pictures added (0 a new test's), 108 replaced; 0 test(s) removed whole (0 pictures gone with them)`
   and then its `OK — ` line: twenty-seven shots of ten tests. The new test takes no picture.
6. The crops (twenty-seven a pointer) must show, and only show, the same member lists as
   U1's, the rows most of a row the other way (a text gains the members of §3.2), none
   taller than 180 pixels. (MEASURED and LOOKED at on the rehearsal, both pointers.)
7. The new test: `SystemTest_macroUndoTakesTheNewestStepOnThePage` (Appendix C.2). One test is
   restated, `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget` (its claims 5 and 6
   state the new order: the newest step on the page can be a text's typing):
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=2 --at-once=8 SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget`
   ends `AXIS MATRIX OK: 26 plays, 1 test(s) × 13 axes × 2`.
8. The followers, with the new test.
9. `plant-check.js --unit=u2` ends `PLANT CHECK OK: 11 plants, each seen failing by its claim`.
10. The presuite (686 tests), then the suite by finger.
11. Commit: `messages/u2-tests.txt`, then `messages/u2-fizzygum.txt`.

### U3. A carried widget is one step of both its surfaces

Both repositories. Lines 4, 5 and 6 of "What a person can meet change".

1. Apply `u3-fizzygum.patch` (8 files) and `u3-tests.patch` (19 files). The tests patch
   renames two tests (it deletes each old source and adds it under the new name):
   `SystemTest_macroUndoSkipsAMarkThePersonMoved` becomes
   `SystemTest_macroUndoSkipsAMarkThatStandsElsewhere`, and
   `SystemTest_macroAMoveIsAStepOnlyWhereItsWidgetStays` becomes
   `SystemTest_macroAMoveIsAStepOnlyWhereStepsAreKept`. `git status --short` right after the
   two patches: Fizzygum, 8 lines `M`; Fizzygum-tests, 4 lines `D` (the two old names' source
   files), 9 lines `M`, 3 lines `??` (the new test's folder and the two new names').
   A patch carries no picture, so the second test's old folder still holds its old pictures,
   and a `visualisation.html` git does not track. **Remove that folder whole, in two
   commands, by its real path and with no trailing slash:**
   `git -C ROOT/Fizzygum-tests rm -r -q tests/SystemTest_macroAMoveIsAStepOnlyWhereItsWidgetStays`,
   then
   `rm -rf /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests/tests/SystemTest_macroAMoveIsAStepOnlyWhereItsWidgetStays`.
   (Never through `Fizzygum-builds/latest/js/tests`, which is a link to the suite.) Then
   neither old folder stands: `ls -d ROOT/Fizzygum-tests/tests/SystemTest_macroAMoveIsAStepOnlyWhereItsWidgetStays ROOT/Fizzygum-tests/tests/SystemTest_macroUndoSkipsAMarkThePersonMoved`
   prints two "No such file" lines. A folder left with no test source in it stops every runner
   (`TESTS_DIRECTORY_MALFORMED`).
2. Read Appendix B.3, then `PanelWdgt.noteGestureEnded` and `PanelWdgt._swapHolderOfNoSettle`
   in the tree.
3. Build. No number of any gate moves.
4. Capture `PLAN/prototype/results/u3-pictures.txt` (one test, the second renamed one: its one
   picture is captured under its new name).
5. `check-moved-references.js --unit=u3` prints
   `unit u3, expected: 4 pictures added (4 a new test's), 0 replaced; 1 test(s) removed whole (4 pictures gone with them)`
   and then its `OK — ` line.
6. Nothing is replaced, so the crop program writes no picture. LOOK at the one new picture at
   dpr 1 under the mouse (the `.png` under
   `tests/SystemTest_macroAMoveIsAStepOnlyWhereStepsAreKept/automation-assets/…/ceilPixRatio_1/`):
   it is the picture the test had under its old name, pixel for pixel (its hash begins
   `a59294d0` at dpr 1 and `3c53b5a5` at dpr 2, under both pointers, as before the rename).
7. The new test: `SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces` (Appendix C.3).
   Six tests are restated (Appendix C.4 says how each reads now):
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=2 --at-once=8 --from=PLAN/prototype/results/u3-restated-tests.txt`
   ends `AXIS MATRIX OK: 156 plays, 6 test(s) × 13 axes × 2`.
8. The followers, with the new test.
9. `plant-check.js --unit=u3` ends `PLANT CHECK OK: 18 plants, each seen failing by its claim`.
10. The presuite (687 tests), then the suite by finger.
11. Commit: `messages/u3-tests.txt`, then `messages/u3-fizzygum.txt`.

### U4. The docs, the trees the suite never plays, the audits, the one gauntlet, the close

Fizzygum only, and docs only (one of the six files is `src/macros/MACRO-PATTERNS.md`, a
document that lives beside the macros): after this unit's gauntlet NOTHING under `src/`,
`buildSystem/`, the tests or the harness may change. If something there must, the gauntlet is
owed again.

1. `git -C ROOT/Fizzygum apply --check PLAN/patches/u4-fizzygum.patch`, then without
   `--check`: six documents brought to the present tense (Appendix B.4). `git status --short`:
   6 lines `M`. Then build (`ROOT/fg build`, as in the loop): `MACRO-PATTERNS.md` stands
   under `src/`, and the runners of the next steps refuse a build older than a file there.
2. The production tree, which the suite never plays:
   `ROOT/fg homepage > /tmp/fg-homepage-run.log 2>&1` in the background. Expect
   `/tmp/fg-homepage.verdict` to read `HOMEPAGE EXIT=0 OK` (it builds `--profile homepage`,
   boots it, and puts the dev build back). `UndoHistory` is a core class and the drawing's
   hooks stand in the lazy `authoring` part: this is the tree where a core line naming a class
   of that part with no existence test would show.
3. Three audited-suite gates the presuite does not play, on every test the run added or
   edited (`PLAN/prototype/results/touched-tests.txt`, one name a line). From
   `Fizzygum-tests`, one after another, each in the background with its own log; the list is
   one comma-separated word, built in the same command:
   `L="$(paste -sd, /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/one-order-of-undo/prototype/results/touched-tests.txt)"; node scripts/tier-naming-audit/tier-naming-gate.js --tests=$L`,
   then the same with `node scripts/notification-settle-audit/settle-gate.js` and
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exits 0 and prints, just above its
   closing rule, a line that begins `✓` and says `GATE PASSED` across 24 tests (Appendix A.2
   has the three lines the rehearsal printed); exit 2 means it measured nothing. They are run
   here so that a fault of theirs is met before the hour-long run, not in it. A finding is a
   product fault of U1 to U3: stop and report it, never a baseline.
4. The notes, by one script, checked before its first write:
   `python3 PLAN/prototype/apply/close-notes.py /Users/davidedellacasa/code/Fizzygum-all/Fizzygum <today as YYYY-MM-DD>`.
   It prints `close-notes: BACKLOG.md (6 items out, 4 lines reworded, 3 filed), the survey (3 edits), the plan's ledger (6 items)`.
   What it does, so that you can read its result and, if an anchor of its is gone, do it by
   hand (`docs/README.md` has the filing rules):
   - `docs/BACKLOG.md` holds open items only. Six leave it, each moved VERBATIM, as `- [x]`
     beside how it closed, into a new section of THIS plan placed just before
     "## 12. References" and titled `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`:
     "A text's typing history rides a save and a copy; a drawing's does not"; "Typing and a
     surface's steps are two orders"; "After a panel or a drawing holding steps of its own is
     dragged, Undo takes back its own newest step"; "After a move between two surfaces, Undo
     takes back another step"; "A widget an undo took back, dragged out of the bin by hand, is
     stuck"; and this plan's own "Execute it, U1 to U4 …", whose section (head line and
     paragraph) goes with it.
   - Four lines are reworded: the survey section's paragraph says what §1 left is done, with
     the archive path and the date; the survey's `§1` line says what is left of its step 2 (a
     container that places its children, a binned widget's wires) and stays open; "Only a
     text and a drawing undo every change made to them" loses its clause about a move to
     another surface; "An undo subject whose canUndo or canRedo throws freezes the world" says
     the per-cycle look reads the undo's and the redo's subjects.
   - Three lines are filed, this plan's §11, under a section of their own at the head of
     "Residual / parked items", named by the path this plan has once archived.
   - `docs/plans/unification-survey-plan.md`: its header and its §1 STATUS say DONE, with the
     date and the archive path.
5. `ROOT/fg doc-narration`, never piped: its last line begins `OK — `.
6. The ONE gauntlet, with nothing else running on the machine (`pgrep -lf legacyScreenSaver`
   prints nothing: kill it if it does):
   `ROOT/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in the background (about an hour: the
   authoring's ran 61 minutes; peek at `/tmp/fg-gauntlet.verdict` every five minutes,
   no more). Expect `GAUNTLET EXIT=0 OK` and every leg PASS. If it is not green, stop
   and report: name each failing leg, its tally (`FAIL` or `FAIL(passed-alone)`, which is a
   fault to find and never a pass) and its kept log (`/tmp/fg-<leg>.parallel-fail.log`). Do
   not run the gauntlet again hoping it passes, and do not commit this unit.
7. The close, which the workspace's `.claude/skills/close-arc/SKILL.md` describes; read it,
   and where it differs from this step, this step stands (the run is unattended):
   - `git -C ROOT/Fizzygum mv docs/plans/one-order-of-undo docs/archive/one-order-of-undo`;
     the status stamp at the top of this file (CLOSED, the date, each unit's commits in each
     repository, the gauntlet's verdict line); the `docs/archive/INDEX.md` line, shaped as its
     neighbours; an "As built" section of what this plan did not foresee, placed before the
     ledger (write "nothing" if nothing).
   - The pointers to this plan's old path, outside its own folder: in both repositories,
     `git grep -n 'plans/one-order-of-undo'` must print nothing outside the plan's own folder
     (the script of step 4 wrote the archive path in `BACKLOG.md` and the survey; the new
     tests' notes name the plan by its file's name, not its path). Point any line it prints at
     the archive path.
   - The memory note: the session's memory directory holds `one-order-of-undo-arc.md` and its
     line in `MEMORY.md`. Update both: this plan is DONE, the commits, what it learnt that a
     later session would otherwise learn again.
   - `ROOT/fg doc-narration` again (the moves changed docs): the same `OK — ` line.
   - Where the ritual asks for an END-OF-ARC REVIEW and to WAIT for approval: your final
     report IS the review, and this run's grant stands in place of the wait. Commit Fizzygum
     (one commit: the six documents, the ledger, BACKLOG, the survey, the move, the stamp, the
     INDEX line), on the green gauntlet and the green `fg doc-narration`, with
     `PLAN/messages/u4-fizzygum.txt` (at its archive path by then) and your attribution lines.
8. NEVER PUSH. Report: the commits of both repositories, the gauntlet's verdict line,
   anything that differed from this plan, and what the plan files for later (§11).

---

## 8. Verification protocol (the commands)

`FG` stands for `/Users/davidedellacasa/code/Fizzygum-all/fg`, `ROOT` for
`/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/one-order-of-undo`. Write each path out in a command: a shell
variable does not outlive one command, and the working directory is not kept between
commands.

| What | Command | A pass reads |
|---|---|---|
| Where things stand | `FG status` | three repositories, the build FRESH or STALE, the test count |
| Build + every static gate | `FG build > /tmp/fg-build-run.log 2>&1` (background) | `/tmp/fg-build.verdict`: `BUILD EXIT=0 OK` |
| One test, one axis | from `Fizzygum-tests`: `node scripts/run-macro-test-headless.js SystemTest_<name>` with any of `--dpr=2`, `--pointer=finger`, `--drive=script`, `--browser=webkit`, `--clock=virtual`, `--speed=normal` | `TEST PASSED`, exit 0 |
| A unit's pictures | `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=PLAN/prototype/results/uN-pictures.txt`. It runs, per test, from `Fizzygum-tests`: `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with `--pointer=finger`, four tests at once | one line a test: `<name> mouse rc=0 finger rc=0` |
| The pictures that moved are the plan's | `node PLAN/prototype/check-moved-references.js --unit=uN` | last line begins `OK — ` |
| What moved, to look at | `node PLAN/prototype/crop-replaced-references.js --out=/tmp/uN-crops`, and with `--out=/tmp/uN-crops-finger --pointer=finger` | one line and one picture a replaced shot |
| Every axis a leg plays, many times | `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 <names>` | `AXIS MATRIX OK: <n> plays, <n> test(s) × 13 axes × 3` |
| A unit's plants | `node PLAN/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN` (the plants of the units up to it) | `PLANT CHECK OK: <n> plants, each seen failing by its claim` |
| A test leaves the world as it found it | from `Fizzygum-tests`: `node scripts/run-sequence-headless.js <the new test> SystemTest_macroAnalogClockInspectEdit >> /tmp/uN-followers.log 2>&1`, then with `--pointer=finger`, then with `--drive=script`, then with both | each exits 0, and `grep -c WORLD_INVENTORY_ /tmp/uN-followers.log` prints 0 |
| A unit | `FG presuite > /tmp/fg-presuite-run.log 2>&1` (background) | `/tmp/fg-presuite.verdict`: `PRESUITE EXIT=0 OK` |
| The finger at dpr 1 (no presuite leg plays it) | from `Fizzygum-tests`: `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/uN-finger.log 2>&1` (background) | exit 0; its summary: `failed: 0` |
| The trees the suite never plays | `FG homepage > /tmp/fg-homepage-run.log 2>&1` (background: the production build, its boot smoke, and the dev build put back) | `/tmp/fg-homepage.verdict`: `HOMEPAGE EXIT=0 OK` |
| Three audits on the touched tests | U4, step 3 | each exits 0 and prints its `✓ … GATE PASSED …` line |
| The docs gate | `FG doc-narration` | last line begins `OK — ` |
| The run | `FG gauntlet > /tmp/fg-gauntlet-run.log 2>&1` (background, nothing beside it) | `/tmp/fg-gauntlet.verdict`: `GAUNTLET EXIT=0 OK`, every leg PASS |

Rules of the road (each is in the workspace `CLAUDE.md`; these are the ones a run of this plan
trips over):

- A long operation is launched ONCE in the background with its output in a log, and waited
  for by its completion notice; peek at `/tmp/fg-<cmd>.verdict` at most every five minutes.
  Never pipe `fg` through `tail` or `grep`. `fg` runs one long operation at a time.
- While a build, a suite, a capture or a plant check runs, do not edit a source, a test or
  the build's inputs: the runners refuse a stale build (exit 2).
- A capture needs a FRESH build: build first, capture second.
- A command that runs a script of `Fizzygum-tests` starts with `cd` to that repository (the
  workspace's guard hook refuses one whose `cd` goes elsewhere first).
- LOOK at every replaced picture, on both pointers, a passing test's too.
- A plant that leaves its test passing is a finding: the fact is not in the tree, or nothing
  holds it.
- A new test that makes a widget destroys it. One left behind fails no line of its own test:
  it fails the tests that FOLLOW it in a suite run, each of which passes alone
  (`WORLD_INVENTORY_ESCAPED`). The follower proof (the table's row) is what sees it: run it
  before the first whole-suite run.
- Never aim a recursive delete at a path under `Fizzygum-builds/latest/js/tests`: it is a link
  to the suite. U3's one `rm -rf` names a folder of `Fizzygum-tests/tests` by its real path,
  with no trailing slash.
- Before a gauntlet: `pgrep -lf legacyScreenSaver` must print nothing (kill it if it does),
  and nothing else runs on the machine until its verdict.
- Never `git stash`; never push.

What the presuite cannot see, and where this run could meet it: the real clock's cadence, dpr
2 past the rider, WebKit, the finger under WebKit, the seven audits, the script twins past dpr
1, the scripting API's hold. The axis matrix covers the first four for each new and restated
test; the finger suite at dpr 1 is a row of the table; three of the audits are run on the
touched tests in U4; the rest are the gauntlet's, which the authoring ran on the rehearsal's
last tree (§5.11) and the run repeats as its close.

---

## 9. Risks, and what bounds each

| Risk | What bounds it |
|---|---|
| The subject of the keys is wrong in a way no gate reads (a keeper left out of the reach, a stamp not written at a change of sides, the redo asking the undo's subject) | One plant per rule, each seen failing by a named claim of a named test (`prototype/plant-check.js`, Appendix A.3): eighteen plants. The three new tests play the real mouse and keys and assert the subject and what the press did |
| A step recorded on every cycle, or a reach walked at a cost that shows | The reach is walked once a cycle for the focus and once a step recorded. MEASURED (§5.7): 0.0008 ms on an empty page, 0.093 ms on a page of 5,000 widgets with 1,001 keepers |
| A text's undo from inside changes (the swap in place of two arrays) | The suite's text tests pass unchanged on the swap (§5.4: every test that was green before U1 is green after it, the pictured ones on their new pictures); no plant passes |
| Members gained and lost are in pictures (an inspector's lists, the code browser's class list) | Every picture that moves is listed per unit with its hash (`prototype/results/moved-references-uN.json`), on both pointers and both densities, and `check-moved-references.js` fails on any other |
| A carried widget's step taken on one surface leaves the other out of step | `noteStepTakenElsewhere` and plant `u3-the-other-surface-does-not-hear-the-taking`; claims 1 to 3 of U3's test assert both histories after every press |
| A widget taken back across planes (out of, or into, a turned or scaled window) lands elsewhere, or leaves the focus on an island that is gone | Claim 7 of U3's test (a window turned 20 degrees: the corners on the screen, before and after) and plant `u3-the-focus-does-not-follow-the-widget` |
| A step whose other surface is hidden (a collapsed window) is taken blind | `_stepCanBeTaken` asks whether that surface shows; claim 6 and plant `u3-a-step-is-taken-though-its-other-surface-does-not-show` |
| Core names a class of the lazy authoring part | `UndoHistory` is core and names no authoring class; the drawing's hooks are overrides in its own part. `fg homepage` (U4, step 2) boots the tree where that part is not in the page |
| A world reset keeps a count (`WORLD_INVENTORY`, `WORLD_CONSTRUCTION_DRIFT`) | The stamp count is a field of the world instance, made anew with each world; the followers (both pointers, both drives) and the suite print no inventory line |
| A test left a widget behind (seven claims make and move widgets across windows, the bin and the desktop) | The follower proof on four axes per new test; the gauntlet's `vmtruth` leg |
| What only the gauntlet plays (WebKit, the finger under WebKit, dpr 2, the real clock, the audits, the script twins) | Each new test was played on every axis a leg plays, five times, and each restated test twice (§5.8); the authoring's gauntlet ran on the rehearsal's last tree (§5.11); the run's own gauntlet closes it |
| The rename of two tests leaves a folder with no test in it | U3's step 1 removes it by two written commands and checks; `check-moved-references.js --unit=u3` fails while it stands |

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

1. **A keeper tells its steps to the page, which keeps one list.** Two mechanisms where there
   was one (§4.1): the keeper's own list stays (the caret's undo, the drawing's budget), and
   the page's list must be kept in step with it at every forget, every budget drop and every
   destroy. The stamp needs none of that.
2. **A world-wide list** (the paint plan's "Undo C"). Deferred there, and refused here by the
   owner's word: undo is not global. MEASURED on the prototype: with the reach widened to the
   desktop, Cmd+Z in one window took back a step in another.
3. **Only the surface reached keeps a carried widget's step** (or only the surface left).
   §4.5. MEASURED by plants on the proving copy: with only the surface left told
   (`u3-only-the-surface-left-keeps-the-move.js`), Cmd+Z right after the drop does nothing.
4. **A "reach" object that answers the protocol** in place of the keepers (one subject for both
   verbs, forwarding to whoever holds the newest step). It adds a class whose every method is a
   loop over the keepers plus a forward, and the cells would read their look from an object
   made per query. Two queries on the world say the same with no new class.
5. **The stamp counter as a class static of the history.** The inventory audit holds every
   numeric class static to its value across a world reset (`WORLD_INVENTORY`); the count is a
   fact of one world and is a field of it.
6. **Redo liveness derived instead of dropped**: keep every keeper's redo list and call a redo
   step "dead" when a newer undo stamp stands in its reach. It makes `redoStamp` a function of
   every other keeper (a walk per keeper per query), and a redo that comes back to life when
   the newer step is itself undone, which no other app does and no one could predict.
7. **The note rule keyed on the box following its letters** (`boxFollowsItsLetters`). That
   field says how a box is sized, and a slide's text box sets it too. The fact that matters is
   "this text goes when left empty", which the text tool already states
   (`goesWhenLeftEmpty`).
8. **A flag on the note saying "my first edit is over"**. State that a rule can derive: the
   history itself says whether it leads back to no letters.
9. **Leaving a drawing's children out of the walk** (so a Draw window's pending text is no
   keeper). A special case in the reach for one widget class; the note rule already covers the
   pending text, by the same fact as the page's note.
10. **Asking the surface a focus STANDS ON instead of the one it IS** (so a selected panel's
    own steps hide behind the outer surface's). Refused by the moves plan (§4.11) and not
    needed now: the panel and the page are keepers in one reach, and the newest step wins
    whichever is selected.
11. **Keeping the class name `History`.** §0.4, 7: it replaces a browser global, and a plant
    that waits for the class finds the browser's. MEASURED: four plants passed for that reason
    until the rename.
12. **Taking a text's typing a letter-step at a time from outside.** Ruling 2. MEASURED on the
    prototype: a sentence typed, then twenty presses with a rectangle selected.

Closed plans' refusals that this plan leaves standing: a per-verb fall-through from one
subject to the next when the first has nothing (the made-widgets plan, its §10: here each verb
has ONE subject, chosen by a stamp); a climb to the first holder that answers the protocol
(same section: the reach is a page, found by what takes marks, not by who answers).

---

## 11. Out of scope, filed, and the limits that stay

**The limits a person can meet, each stated in `docs/BACKLOG.md` by U4 where it is reachable:**

- **Wires cut by a drag to the bin are not rebuilt by Undo** (READ). The bin's own drop cuts
  the wires into the widget and out of it (`BinOpenerWdgt`'s drop, by
  `Widget._moveToTrashNoSettle`); the step puts the widget back where it stood, not its wires.
  The menu's "Move to trash" is no step at all for the same reason, and its backlog line
  stays. FILED by U4.
- **A moved step's redo, dropped on one page, can still be taken from the other** (READ). A
  new step on page A drops A's redo list; the desktop, or a page in another window, keeps the
  moved step in its own redo list and can bring the widget over again. Each page is one line;
  two pages are not one line (undo is not global). By design: noted in the ledger, not queued.
- **A window that takes a widget as its content keeps no place** (MEASURED, §5.10;
  `PanelWdgt.noteGestureEnded` asks the holder reached for `placeOf`), so a widget dropped
  into an empty window as its content is no step, as today.
- **A widget carried from a page into a document's flow is no step, as today** (MEASURED on
  the last unit's build, §5.10): the flow orders what it holds and keeps no place, so there is
  nowhere a redo could put the widget back to. Cmd+Z right after the drop does nothing, and
  with the page clicked it takes back what the page did before. This is the survey's open
  question of a container that places its children, which stays in the survey. FILED by U4,
  in one line with the next.
- **A drag that files a widget into a folder is a removed step of the page it left**
  (MEASURED, §5.10): the folder keeps an icon and the widget rests on the shelf, so the
  gesture's end reads it as carried to storage. Cmd+Z puts the widget back on its page, and
  the folder keeps its icon of it. FILED by U4.
- **A top-level window moved or closed is no step**, as today.

**Not this plan's:**

- Undo for a sheet's entry and style, for a wire, for a text's style set from a toolbar (the
  survey's §1, "no undo at all for..."). Each is "record a step at the funnel" into
  `UndoHistory` now; each needs its own plan for what a step holds.
- Undo and Redo cells in the other Makers' toolbars (backlog, under the paint plan).
- "An undo subject whose canUndo or canRedo throws freezes the world" (backlog). The per-cycle
  read now asks two subjects; the fault and its fix are unchanged, and the line stays.
- The two owner-pending lines about a Draw window's margin and a drawing read as painted.

---

## As built (2026-12-29): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited, with the file counts §7 states, and every figure a unit
asks to compare was the one given: the pictures by their hashes (120, 108 and 4 of them), the plants, each failing by
its claim (3, then 11, then 18), the axis matrices (39 plays; 39 and 26; 39 and 156), four followers a unit with no
`WORLD_INVENTORY_` line, the finger suite of each unit (666 tests, 667, 668, no failure), the one ceiling raised twice
(`WorldWdgt`'s methods, 166 and 168), the three audits of U4 across the 24 touched tests, the production tree. No
other picture moved. Every replaced picture was looked at, at density 1; the finger's were the mouse's, byte for byte.
Nothing was stopped on. What follows is the rest.

**Two suggested commit messages said more than the run did**, and were corrected in the commits; the files under
`messages/` stand as they were written. `u1-tests.txt` says thirteen tests' pictures move: eleven do, the number §7
and the hash list have. `u2-tests.txt` says the two tests that list the classes were captured again: none was, U2
adding no class; the ten captured are those that list a text's members.

**One picture of U1 is not a member list.** `macroFindInCodeInUserModeAndWithNoReceiver`'s fourth is the thumb of the
code browser's list of the authoring part's classes, one class shorter without `DrawingHistory`. Its hash is the one
listed.

**Which way a list moves in U2** depends on where it stands: most member lists shift up by the names added above the
ones in view, while the shots that show the underscore-named end of the list shift down.

**Side by side, where §7 plays one after another.** The new test's axis matrix ran beside the four followers. The
presuites and the gauntlet ran with nothing beside them.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3557 s. Nothing under `src/`, `buildSystem/`, the tests
or the harness changed after it. The presuites closed U1 in 371 s, U2 in 347 and U3 in 343.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

- [x] **A text's typing history rides a save and a copy; a drawing's does not** — a drawing's history is kept in memory only (U4, the plan's §4.6) — OWNER-PENDING: keep the two apart, or make them agree? — reachable, low.
  CLOSED 2026-12-29: the owner's ruling 4 (2026-12-29), U1: no keeper's history rides a save or a copy (`SystemTest_macroACopiedOrLoadedTextHasNothingToUndo`).
- [x] **Typing and a surface's steps are two orders** — "typed, moved, typed" does not undo in the order it happened: the keys reach the text while it is edited and the page's steps once its edit ends; the survey's §1, step 3 — reachable, low.
  CLOSED 2026-12-29: ruling 1, U2: one order on a page, by each step's stamp (`SystemTest_macroUndoTakesTheNewestStepOnThePage`, its claims 1 to 3).
- [x] **After a panel or a drawing holding steps of its own is dragged, Undo takes back its own newest step** — the thing dragged comes to be the focus and is a surface itself, asked before the one it stands on; one order across histories is the survey's §1, step 3 — reachable, low.
  CLOSED 2026-12-29: U2: the keys take the newest step in the reach, whichever keeper is the focus (the same test, its claim 4b, asserted on a panel).
- [x] **After a move between two surfaces, Undo takes back another step** — a widget dragged from a slide to the desktop is a step of neither, so an undo on either takes back what came before; a step that names two surfaces, whose owner the survey's §1, step 2, leaves to the owner — reachable, medium.
  CLOSED 2026-12-29: ruling 3, U3: the move is ONE step kept by both surfaces (`SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces`, its claims 1 to 3).
- [x] **A widget an undo took back, dragged out of the bin by hand, is stuck** — a mark or any widget made on a surface: it no longer rests, so it is no redo, and the undo moved it off the undo list: neither key reaches it until the next one made there. Low
  CLOSED 2026-12-29: U3: a widget dragged out of the bin is MADE where it lands, a step of that surface (the same test, its claim 5).
- [x] Execute it, U1 to U4: one class keeps a surface's, a drawing's and a text's steps, and a text's history stays out of a save and a copy; the undo keys take the newest step on the page, whoever keeps it; a widget carried between two surfaces, into the bin or out of it is a step.
  CLOSED 2026-12-29: this run.

Noted, not queued (a limit by design, or one nobody reaches through the product):

- A moved step's redo, dropped on one page by a new step there, can still be taken from the other page's
  side: each page is one line of undo and the two are not one line (§11).

---

## 12. References

- `docs/plans/unification-survey-plan.md` §1: the item this plan takes what is left of (its
  step 3, the cross-surface move of its step 2), with its evidence table of the three stores.
- `docs/archive/undo-of-made-widgets/undo-of-made-widgets-plan.md`: a surface's history, what
  counts as newly made, the three rules about the focus. Its §10 holds the two refusals §10
  of this plan leaves standing.
- `docs/archive/undo-of-moves-and-resizes/undo-of-moves-and-resizes-plan.md`: the placed
  step, the run of nudges as one open step, row D10 (replaced here by ruling 1) and §4.11
  (the "fuller fix" this plan is).
- `docs/archive/keys-to-the-focus/keys-to-the-focus-plan.md`: the one key route
  (`WorldWdgt.focusVerbForKey`, `pressKey`), and a person's close as a "removed" step.
- `docs/archive/commands-as-rows/commands-as-rows-plan.md`: the Undo and Redo cells as rows
  of `src/CoreCommands.coffee`, each naming its subject. The shape of this plan follows it.
- `docs/architecture/paint.md` §3 (a surface's and a drawing's undo), `toolbars.md` §5.4 (what
  the undo keys and cells act on), `input-and-gestures.md` (the key route, a gesture's end),
  `serialization-duplication-reference.md` (transients), `widget-authoring-guidelines.md`
  (an undo for a new keeper), `layout.md` (settle tiers, the `NoSettle` cores),
  `lint-and-static-checks.md` (every gate, and §3b: how a finding is answered),
  `world-lifetime-and-inventory.md` (what a world reset must leave).
- `Fizzygum/src/macros/CLAUDE.md` and `MACRO-PATTERNS.md`: how a macro test is written.
- `Fizzygum-tests/CLAUDE.md`: the runners, the pointer and drive axes, capturing references.
- The workspace's `.claude/skills/execute-plan-tier/SKILL.md` and `close-arc/SKILL.md`.
- Memory: `one-order-of-undo-arc.md` (this arc), `undo-of-made-widgets-arc.md`,
  `keys-to-the-focus-arc.md`, `commands-declared-once-arc.md`, `gauntlet-cadence.md`.

---

## Appendix A. The prototype, the proof and their runs

### A.1 What stands beside this plan

```
one-order-of-undo/
  one-order-of-undo-plan.md               this file
  patches/
    u1-fizzygum.patch  u1-tests.patch     unit 1, one patch per repository (a tests patch holds no picture)
    u2-…  u3-…                            units 2 and 3
    u4-fizzygum.patch                     unit 4: six documents
  messages/                               each unit's commit message, one file per repository
  review/                                 the owner's page: four scenes, today beside the prototype (index.html)
  prototype/
    capture-both.sh  capture-one.sh       a unit's pictures: each test under a mouse, then a finger, both densities
    check-moved-references.js             the pictures that moved are the plan's, hash by hash (--unit=u1…u3)
    crop-replaced-references.js           what a capture replaced, old beside new, cropped to what differs
    derive-moved-references.js            how results/moved-references-*.json was written, from the rehearsal
    axis-matrix.js                        a test on each of the thirteen axes a leg plays, many times
    plant-check.js  plant-table.json      every plant played on the test that fails under it, by its claim
    plants/                               eighteen plants, named u1-…, u2-…, u3-… (Appendix A.3)
    apply/close-notes.py                  U4's edits of BACKLOG.md, of the survey and of this plan's ledger
    apply/file-as-planned.py              what the authoring did to those notes (for the record; not run again)
    first-prototype/                      the prototype that came before any source change (§5.1 to §5.3):
      one-order-plant.js                    the page plant: one order over the three stores as they stand today
      scenarios.js  lib.js                  the scenes, by the real mouse and keys
      make-try.js  try-scene.js             the pages the owner tried by hand
      walk-cost.js                          §5.7: what a cycle pays to read the two subjects (the last unit's build)
      carry-limits.js                       §5.10: the carries that stay no step (the last unit's build)
      results/                              each scene's output, today and with the plant (run-*.txt);
                                            carry-limits-<case>.txt; walk-cost.txt
    results/
      uN-pictures.txt                     the tests whose pictures a unit captures
      moved-references-uN.json            every picture a unit adds or replaces, with its hash
      removed-tests-u3.json               the one pictured test U3 removes under its old name
      u3-restated-tests.txt               the six tests U3 restates
      touched-tests.txt                   every test the run adds or edits (U4's audits)
```

Every program of `prototype/` finds the tests repository beside the `Fizzygum` folder above it
and loads its Puppeteer from there. None changes a source: a probe drives a built page, a
plant rides `--prelude=`. The programs of `first-prototype/` are kept for reading: they ran
from a folder under `Fizzygum-tests/.scratch/` (they resolve the tests repository two folders
above them, and read the build `ONE_HISTORY_BUILD` names, else `Fizzygum-builds/latest`). The
page plant patches the three stores U1 removes, so it has nothing to stand on after U1; the
two probes of the last unit's build run on any build from U3 on.

### A.2 How the edits were proven, and every run's line

The proving workspace was a scratch copy of both repositories at `edcf0ee9` / `b78bd2a8b6`
(real git clones under `Fizzygum-tests/.scratch/`, their own build, their own `fg` with its
own temp directory: `FG_TEST_RAILS=1 FG_TMP=<dir> <clone>/Fizzygum/fg <cmd>`), each unit
committed and tagged there. The REHEARSAL was a second such workspace, cloned fresh from the
working repositories with this plan's folder and notes committed first, as the run's first
step commits them. On it each unit was played by §7's own steps: the patches applied with
`git apply`, the build, the captures on both pointers, the moved pictures derived from the
unit's own captures and then checked, the crops looked at, the followers, the plants, the
presuite, the suite by finger, the two commits.

| Where | What | The line it printed |
|---|---|---|
| today's build | the six scenes (§5.1) | `prototype/first-prototype/results/run-<scene>-today.txt` |
| the prototype | the six scenes | `…/run-<scene>-plant-page.txt` |
| the prototype | the suite, reach A | `tests: 684 \| failed: 7 \| gate-violations: 1` (the one token is in one of the seven) |
| the prototype | the suite, reach B | `tests: 684 \| failed: 7 \| gate-violations: 1`, the same seven tests |
| proving clones, U1 | the suite, then `fg recapture --auto` | thirteen tests failed by a picture (eleven under the class's final name, §5.4); `RECAPTURE COMPLETE` |
| proving clones, U2 | the suite before any capture | `tests: 686 \| failed: 11`: ten by a picture, and the one test U2 restates |
| proving clones, U3 | the suite before any test was restated | `tests: 687 \| failed: 6`, the six tests U3 restates |
| proving clones, U3 | `fg presuite` | `PRESUITE EXIT=0 OK`, 13 legs, `total=342s` (§5.6 has the legs) |
| proving clones, U3 | the suite by finger, before the finger captures | 11 failed, each by a stale finger picture |
| proving clones, U3 | the suite by finger, after them | `tests: 668 \| failed: 0 \| gate-violations: 0` |
| proving clones, U3 | the axis matrix, the three new tests | `AXIS MATRIX OK: 195 plays, 3 test(s) × 13 axes × 5` |
| proving clones, U3 | the axis matrix, the seven restated tests | `AXIS MATRIX OK: 182 plays, 7 test(s) × 13 axes × 2` |
| proving clones, U3 | `plant-check.js --record` | eighteen rows, each `bites` |
| proving clones, U4 | `fg build`, `fg doc-narration` | `BUILD EXIT=0 OK`; `OK — 27 docs …` |
| a build of today's commits | each new test alone | FAILS by its claim (§5.9) |
| the rehearsal, U1 | the two patches, the build, the captures | both applied; `BUILD EXIT=0 OK`; 13 tests, each `mouse rc=0 finger rc=0` (two of them moved no picture and left the list: §5.4) |
| the rehearsal, U1 | `check-moved-references.js` | `unit u1, expected: 120 pictures added (0 a new test's), 120 replaced; 0 test(s) removed whole (0 pictures gone with them)`, then its `OK — ` line |
| the rehearsal, U1 | the axis matrix | `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3` |
| the rehearsal, U1 | four followers; the plants | each exit 0, no `WORLD_INVENTORY_` line; `PLANT CHECK OK: 3 plants, each seen failing by its claim` |
| the rehearsal, U1 | `fg presuite`; the suite by finger | `PRESUITE EXIT=0 OK`, 13 legs, `total=358s`; `tests: 666 \| failed: 0 \| gate-violations: 0` |
| the rehearsal, U2 | the two patches, the build, the captures | both applied; `BUILD EXIT=0 OK`; 10 tests, each `mouse rc=0 finger rc=0` |
| the rehearsal, U2 | `check-moved-references.js` | `unit u2, expected: 108 pictures added (0 a new test's), 108 replaced; 0 test(s) removed whole (0 pictures gone with them)`, then its `OK — ` line |
| the rehearsal, U2 | the axis matrix | `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3`; the restated: `AXIS MATRIX OK: 26 plays, 1 test(s) × 13 axes × 2` |
| the rehearsal, U2 | four followers; the plants | each exit 0, no `WORLD_INVENTORY_` line; `PLANT CHECK OK: 11 plants, each seen failing by its claim` |
| the rehearsal, U2 | `fg presuite`; the suite by finger | `PRESUITE EXIT=0 OK`, 13 legs, `total=349s`; `tests: 667 \| failed: 0 \| gate-violations: 0` |
| the rehearsal, U3 | the two patches, the build, the captures | both applied; `BUILD EXIT=0 OK`; the one test, each `mouse rc=0 finger rc=0` |
| the rehearsal, U3 | `check-moved-references.js` | `unit u3, expected: 4 pictures added (4 a new test's), 0 replaced; 1 test(s) removed whole (4 pictures gone with them)`, then its `OK — ` line |
| the rehearsal, U3 | the axis matrix | `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3`; the restated: `AXIS MATRIX OK: 156 plays, 6 test(s) × 13 axes × 2` |
| the rehearsal, U3 | four followers; the plants | each exit 0, no `WORLD_INVENTORY_` line; `PLANT CHECK OK: 18 plants, each seen failing by its claim` |
| the rehearsal, U3 | `fg presuite`; the suite by finger | `PRESUITE EXIT=0 OK`, 13 legs, `total=364s`; `tests: 668 \| failed: 0 \| gate-violations: 0` |
| the rehearsal, U4 | the docs patch, the build, `fg homepage` | applied (six lines `M`); `BUILD EXIT=0 OK`; `HOMEPAGE EXIT=0 OK` |
| the rehearsal, U4 | an audit on the 24 touched tests | `✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 24 tests; [K]-positive coverage reported above.` |
| the rehearsal, U4 | an audit on the 24 touched tests | `✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 24 tests.` |
| the rehearsal, U4 | an audit on the 24 touched tests | `✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout schedules during paint across 24 tests.` |
| the rehearsal, U4 | `close-notes.py`; `fg doc-narration` | `close-notes: BACKLOG.md (6 items out, 4 lines reworded, 3 filed), the survey (3 edits), the plan's ledger (6 items)`; `OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0 …` |
| the rehearsal, U4 | `fg gauntlet`, alone on the machine | `GAUNTLET EXIT=0 OK`, 34 legs, every one `PASS`, `total=3639s` (61 min) |
| the rehearsal, U4 | the move to the archive; no pointer to the old path; `fg doc-narration`; the commit | each exit 0; `OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0 …` |

The first scratch build failed for a reason that is the copy's and not the plan's: a git clone
lacks the ignored `font-assets/` folder and `node_modules/`, so each clone links to the working
tree's. Nothing a run of this plan meets.

### A.3 The plants: one per rule, each with the claim it fails

`prototype/plants/`, one file a plant; `prototype/plant-table.json` is the table `plant-check.js`
reads, recorded on the last unit's tree (`--record`). A plant rides a runner's `--prelude=` rail
and breaks ONE rule in the page once the classes it patches are there. "The claim" is the first
assertion of the named test that fails under it (its words, cut short here).

| Unit | Plant | What it breaks | The test | The claim it fails |
|---|---|---|---|---|
| U1 | `u1-a-copys-typing-lands-in-the-originals-history` | a copied text starts with nothing to undo, yet the first state it keeps makes the ORIGINAL's history its own, so what is typed in the copy and taken back there is a step of the original too (a history shared by reference, where a copy must start one of its own) | `…ACopiedOrLoadedTextHasNothingToUndo` | (c) the copy's history is its own: '!' typed in the copy and taken back there, the copy reads as before and the … |
| U1 | `u1-text-history-rides-the-copy` | a text's history rides its copy again (the absence of ruling 4's copy half) | `…ACopiedOrLoadedTextHasNothingToUndo` | (b) a copied text carries no history: the copy reads the same and has nothing to undo nor to redo, while the … |
| U1 | `u1-text-history-rides-the-save` | a text's history rides its save again (the absence of ruling 4's save half) | `…ACopiedOrLoadedTextHasNothingToUndo` | (a) a saved text carries no history: it saves, the text loaded from the save reads the same and has nothing to undo … |
| U2 | `u2-a-keeper-in-focus-is-asked-first` | a focus that keeps steps of its own (a panel selected on a page) is asked before the page it stands on, so its own newest step is taken in place of the newest step in its reach | `…UndoTakesTheNewestStepOnThePage` | the premise of (4b): Q dragged stands elsewhere on P; P dragged stands elsewhere on the page with Q on it as it was, … |
| U2 | `u2-a-notes-first-typing-is-kept` | a text that goes when left empty keeps the typing of its first edit (the absence of the note rule) | `…ATextToolsNoteIsAStepOfItsSurface` | (3) the edit ended by a click on the bare page, the page is the focus and has the note to take back |
| U2 | `u2-a-record-ends-no-other-redo` | a step recorded leaves what the other keepers in its reach kept for redo | `…UndoTakesTheNewestStepOnThePage` | (3) T had its typing to redo, the redo's subject; R nudged a pixel right is a step of the page, and then T has … |
| U2 | `u2-a-text-takes-one-step-from-outside` | a text asked from outside takes one step, as before the arc (the absence of ruling 2) | `…UndoTakesTheNewestStepOnThePage` | (1) Cmd+Z with R selected takes back the typing, the whole edit at once, and leaves R where it was dragged, still … |
| U2 | `u2-reach-is-the-surface-under-the-focus` | the reach is the focus and the surface under it alone, as before the arc (the absence of ruling 1) | `…UndoTakesTheNewestStepOnThePage` | the premise of (1): R dragged stands elsewhere on the page, T reads Hello!?, no caret is live, the focus is R, both … |
| U2 | `u2-the-reach-climbs-past-the-windows-edge` | the page of every widget is the desktop, whatever window it stands in (the reach climbs past the window's edge) | `…UndoTakesTheNewestStepOnThePage` | the premise of (1): R dragged stands elsewhere on the page, T reads Hello!?, no caret is live, the focus is R, both … |
| U2 | `u2-the-reach-walks-into-nested-windows` | the walk of a page's keepers goes on into the windows standing on it | `…UndoTakesTheNewestStepOnThePage` | (5) with C selected the page in the window has a step to redo, yet the redo's subject is the desktop, which has … |
| U2 | `u2-the-redo-asks-the-undos-subject` | the redo asks the undo's subject, as before the arc | `…UndoTakesTheNewestStepOnThePage` | (1) Cmd+Z with R selected takes back the typing, the whole edit at once, and leaves R where it was dragged, still … |
| U3 | `u3-a-carry-between-surfaces-is-no-step` | a widget carried from one surface to another is a step of neither, as before the arc (the absence of ruling 3's first half) | `…ACarriedWidgetIsOneStepOfBothItsSurfaces` | (1) R carried from the page to the desktop stands there, the focus; the page and the desktop each have a step to … |
| U3 | `u3-a-drag-to-the-bin-is-no-step` | a widget carried into the bin is no step of the surface it left, as before the arc (the absence of ruling 3's second half) | `…ACarriedWidgetIsOneStepOfBothItsSurfaces` | (4) R dragged from the page onto the bin's link rests in the bin; the page has a step to undo and is the focus, and … |
| U3 | `u3-a-step-is-taken-though-its-other-surface-does-not-show` | a moved step can be taken though the other of its two surfaces shows nowhere | `…ACarriedWidgetIsOneStepOfBothItsSurfaces` | (6) with the window collapsed the desktop cannot take the step back, and Cmd+Z leaves R on the desktop |
| U3 | `u3-a-widget-out-of-the-bin-is-not-made` | a widget carried out of the bin is no step of the surface it lands on | `…ACarriedWidgetIsOneStepOfBothItsSurfaces` | (5) R dragged out of the bin onto the page stands on the page, the focus, and the undo's subject is the page |
| U3 | `u3-only-the-surface-left-keeps-the-move` | a move between two surfaces is told to the surface left alone | `…ACarriedWidgetIsOneStepOfBothItsSurfaces` | (1) R carried from the page to the desktop stands there, the focus; the page and the desktop each have a step to … |
| U3 | `u3-the-focus-does-not-follow-the-widget` | an undo that takes a widget to its other surface leaves the focus where it was (on the island that turned it, which went with the change of plane), so the next undo or redo key reaches nothing | `…ACarriedWidgetIsOneStepOfBothItsSurfaces` | (7) Shift+Cmd+Z brings it to the desktop again, its corners where the drop left them |
| U3 | `u3-the-other-surface-does-not-hear-the-taking` | a moved step taken on one surface stays on its side on the other | `…ACarriedWidgetIsOneStepOfBothItsSurfaces` | (1) Cmd+Z takes R back to the page, in its first box, still the focus; the step changed sides on both: each has it … |

---

## Appendix B. What each patch changes, file by file

For whoever must redo an edit by hand on a tree that moved. Paths are relative to each
repository's root. A tests patch holds no picture: a unit's pictures are captured (§7).

### B.1 `u1-fizzygum.patch` (12 files, 408 lines added, 445 removed) and `u1-tests.patch` (27 files, 163 lines added, 41 removed)

- `src/UndoHistory.coffee` (NEW, core): the class of §3.1. Its header is the reference. At
  U1 it holds the two lists, the budget, the open step, `stepToUndo`, `stepToRedo`, `record`,
  `forgetWhere`, `forgetRedo`, `takeForUndo`, `takeForRedo`, and the private `_take`,
  `_changing`, `_newestOf`. Categories `#: initialization`, `testing`, `recording`, `undoing`.
- `src/SurfaceHistory.coffee` and `src/authoring/DrawingHistory.coffee`: DELETED.
- `src/basic-widgets/PanelWdgt.coffee`: the field `_surfaceHistory` becomes `_history` (in
  both transient lists). What `SurfaceHistory` did with a surface's steps moves here as the
  keeper's side: `MAXIMUM_STEPS` (100), `_historyBudget`, `_weightOfStep` (one a step),
  `_stepCanBeTaken(step, back)` (the rule `SurfaceHistory._canBeTaken` held: a step whose
  widget is where the act finds it), the funnel `_recordStep(step, staysOpen)`,
  `_recordStepOf(aWdgt, kind, kept, staysOpen)` and `_forgetStepsOfDestroyedWidgets`. The
  three statics about a gesture come over with their bodies: `standingOf`, `notePlacedAgain`,
  `surfaceKeepingStepsOf`. `canUndo`, `canRedo` and the two `…NoSettle` cores ask the history
  with the keeper's test.
- `src/authoring/StretchableCanvasWdgt.coffee`: a drawing overrides the keeper's hooks:
  `MAXIMUM_STEP_BYTES` (32 MB, the number `DrawingHistory.MAXIMUM_BYTES` held),
  `_historyBudget`, `_weightOfStep` (the bytes a step holds), `_stepCanBeTaken` (every step).
  Its own `canUndo`, `canRedo`, `_recordStep` and the flip wrapper `_changingMyHistory` go:
  it inherits the first three, and the history tells the world. `_history` leaves its own
  transient lists (the base class's lists name it).
- `src/basic-widgets/StringWdgt.coffee`: the arrays `undoHistory` and `redoHistory`, their
  pop methods (`popUndoState`, `popRedoState`) and the flip wrapper `_changingUndoHistory`
  go. In: `_history` and `_stateKept` (the state the text stands at), both in
  `serializationTransients` and `copyTransients` (ruling 4); `MAXIMUM_STEP_BYTES` (32 MB; a
  step weighs two bytes a letter of the state it holds); `_swapStateWith(step)`;
  `takeStateBack` and `takeStateAgain` (what the caret asks, each answering the state to
  show); `keepsNoUndoState` (the caret's question at a first click). `pushUndoState`,
  `forgetUndoHistory`, `undo`, `redo`, `canUndo`, `canRedo` keep their names and callers.
- `src/basic-widgets/CaretWdgt.coffee`: its undo and redo ask `takeStateBack` /
  `takeStateAgain` in place of reading the text's array; the first-click check asks
  `keepsNoUndoState`.
- `src/WorldWdgt.coffee`: the field `_stepsStamped` and `stampForAStep` (`++@_stepsStamped`);
  the teardown core sets `_history = undefined` (was `_surfaceHistory`) and the count to 0;
  three call sites name `PanelWdgt.surfaceKeepingStepsOf`; comments.
- `src/ActivePointerWdgt.coffee`, `src/HandleWdgt.coffee`: `PanelWdgt.standingOf` and
  `PanelWdgt.notePlacedAgain` in place of `SurfaceHistory`'s. `src/basic-widgets/Widget.coffee`:
  `PanelWdgt.surfaceKeepingStepsOf`, in `closeAsAStep`'s comment and call.
- `buildSystem/check-complexity-ratchets.js`: `WorldWdgt`'s ceiling 165 to 166, with its
  reason.
- Tests: `tests/SystemTest_macroACopiedOrLoadedTextHasNothingToUndo/` (NEW: Appendix C.1);
  `scripts/serialization-roundtrip-headless.js` (the text's transients by their new names);
  24 files of twenty tests whose words or probes name the history's class, field or lists.

### B.2 `u2-fizzygum.patch` (11 files, 204 lines added, 74 removed) and `u2-tests.patch` (4 files, 262 lines added, 29 removed)

- `src/UndoHistory.coffee`: the three statics of §3.2, `pageOf`, `keepersInReachOf`
  (category `testing`) and `endRedosAround` (category `recording`), and the header's paragraph
  "ONE ORDER IN A REACH".
- `src/WorldWdgt.coffee`: `undoSubject` and the new `redoSubject` over the new
  `_historySubject(hostWindow, back)` (§3.2 has the code); `focusVerbForKey` and `pressKey` ask
  the subject of their own verb; the per-cycle look in `_keepEditingOnScreenNoSettle` reads
  `"#{@undoSubject()?.canUndo() is true} #{@redoSubject()?.canRedo() is true}"`.
- `src/CoreCommands.coffee`: the `redo` row's `subject: "redoSubject"`.
- `src/basic-widgets/PanelWdgt.coffee`: the keeper protocol, `undoStamp`, `redoStamp`,
  `forgetRedo`; `canUndo` is `@undoStamp()?`, `canRedo` is `@redoStamp()?`; `_recordStep` ends
  in `UndoHistory.endRedosAround @`.
- `src/basic-widgets/StringWdgt.coffee`: the same three; `_edit`, the number of the edit under
  way (transient both ways); `noteEditBegins` (was
  `clearUndoHistoryIfOnlyFirstClickPositioning`: it still clears a history holding only the
  first click's positioning, and raises `_edit`); `_takeAnEdit(back)`; `undo` and `redo`
  with no caret take an edit; `undoLeadsBackToNoLetters`; `pushUndoState` stamps the step
  with its edit and ends in `UndoHistory.endRedosAround @`.
- `src/basic-widgets/TextWdgt.coffee`: `noteEditEnded` begins with
  `@forgetUndoHistory()  if @goesWhenLeftEmpty and @undoLeadsBackToNoLetters()` (the note rule).
- `src/basic-widgets/CaretWdgt.coffee`: it calls `noteEditBegins`.
- `src/authoring/CommandButtonWdgt.coffee`, `src/authoring/PaintToolbarWdgt.coffee`,
  `src/basic-widgets/Widget.coffee`: comments only (the cells follow two subjects).
- `buildSystem/check-complexity-ratchets.js`: `WorldWdgt`'s ceiling 166 to 168, with its
  reason.
- Tests: `tests/SystemTest_macroUndoTakesTheNewestStepOnThePage/` (NEW: Appendix C.2);
  `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget` (both its files: C.4).

### B.3 `u3-fizzygum.patch` (8 files, 161 lines added, 54 removed) and `u3-tests.patch` (19 files, 816 lines added, 554 removed)

- `src/basic-widgets/PanelWdgt.coffee`: `standingOf` reads two more facts at the lift
  (`keepsSteps`, `rested`); the static `restsInStorage`; `notePlacedAgain` becomes
  `noteGestureEnded(stood)` (the table of §3.3); the notifications
  `noteWidgetCarriedOffToStorage`, `noteWidgetMovedBetween`, `noteStepTakenElsewhere`;
  `_stepCanBeTaken` answers for a moved step; the two cores take a moved step through
  `_swapHolderOfNoSettle(step, back)`, which moves the editor focus with the widget when the
  focus was the widget's figure; `_standAsKeptNoSettle(aWdgt, place, aspects)`, factored out
  of the put-back a removed step used; `_forgetStepsOfDestroyedWidgets` lets go of a moved
  step whose other holder was destroyed.
- `src/UndoHistory.coffee`: `noteTakenElsewhere(step, back)`.
- `src/ActivePointerWdgt.coffee`, `src/HandleWdgt.coffee`: each calls
  `PanelWdgt.noteGestureEnded` where it called `notePlacedAgain` (the call and its comment).
  A lift the browser cancels ends in the hand's same drop, so it is a carry like any other.
- `src/macros/MACRO-PATTERNS.md`, `docs/architecture/input-and-gestures.md`, `paint.md`,
  `toolbars.md`: the two renamed tests by their new names, and nothing else (U4 brings the
  documents' text up to date).
- Tests: `tests/SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces/` (NEW: C.3); two
  tests renamed (each deleted under its old name and added under its new one) and restated,
  four more restated (C.4); `SystemTest_macroUndoPutsBackAWidgetMovedOnASlide` (a name in its
  words).

### B.4 `u4-fizzygum.patch` (6 files, 215 lines added, 117 removed)

Documents only, each brought to the present tense:

- `docs/architecture/paint.md` §3: one history class and what a keeper states; the table
  "where the widget came to stand, the step, who hears"; the moved step; the note rule.
- `docs/architecture/toolbars.md` §5.4: the two subjects, the reach, the stamps.
- `docs/architecture/input-and-gestures.md`: the key route asks the subject of its verb; a
  gesture's end (`PanelWdgt.noteGestureEnded`).
- `docs/architecture/serialization-duplication-reference.md`: every keeper's history is
  transient, a text's included.
- `docs/architecture/widget-authoring-guidelines.md`: undo for a new keeper is "make a
  history, record a step at the funnel, answer the three keeper questions".
- `src/macros/MACRO-PATTERNS.md`: two pattern entries ("A widget carried from one surface to
  another", "One order of undo on a page").

---

## Appendix C. The tests

### C.1 `SystemTest_macroACopiedOrLoadedTextHasNothingToUndo` (U1, new, no picture)

A text box typed in by the real keys, then:

- (a) saved and loaded (`serialize()`, `Deserializer.deserialize`): the loaded text reads the
  same and has nothing to undo nor to redo; the original still has its typing to undo.
- (b) copied (`fullCopy`): the copy reads the same and has nothing to undo nor to redo.
- (c) "!" typed in the copy and taken back there: the copy reads as before, and the original
  is as it stood, with its own typing to undo and nothing to redo.

On today's build (a) and (b) FAIL (the history rides both) and (c) passes; a plant per claim
fails each on the plan's tree (Appendix A.3).

### C.2 `SystemTest_macroUndoTakesTheNewestStepOnThePage` (U2, new, no picture)

A Slides window whose page holds a rectangle R, a text box T, and a plain panel P with a
rectangle Q on it; a rectangle C on the desktop. Every act is the real mouse and keys.

- Premise of (1): R dragged, then "!?" typed at the end of T and the edit ended by a click on
  R. The page and the text each have a step; the undo's subject is the TEXT (the newest).
- (1) Cmd+Z with R selected takes back the typing, the whole edit at once, and leaves R where
  it was dragged; the undo's subject is then the page, and the redo's the text. A second
  Cmd+Z puts R back. Shift+Cmd+Z moves R again; a second brings the typing back.
- (2) With the caret in T the subject is the caret and Cmd+Z takes one letter-step; from
  outside, Cmd+Z takes what is left of that edit.
- (3) T has its typing to redo; R nudged one pixel is a new step of the page; T then has
  nothing to redo, and Shift+Cmd+Z changes nothing.
- (4) Q dragged inside P, then R dragged: Cmd+Z with R selected puts R back, and the next puts
  Q back where it stood on P, R still the focus.
- (4b) Q dragged inside P, then P itself dragged by a bare spot: P is the focus and holds a
  step of its own, yet the page's step is the newest. Cmd+Z puts P back; the next puts Q back.
- (5) The window's edge, from both sides: with C dragged on the desktop and R selected on the
  page, the subject is the page and Cmd+Z leaves C where it was dragged; with C selected, the
  page has a step to redo, yet the redo's subject is the desktop, which has none.

On today's build it fails at the premise of (1) (the subject is the page, by the order this
plan replaces) and then stops on `world.redoSubject is not a function`.

### C.3 `SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces` (U3, new, no picture)

A Slides window whose page holds a rectangle R and a plain panel with a rectangle Q; a
rectangle C on the desktop.

- (1) R dragged from the page to the desktop: both have a step to undo, the subject is the
  desktop. Cmd+Z takes R back to its first box on the page, still the focus; the step changed
  sides on BOTH. Shift+Cmd+Z with R selected on the page takes it to the desktop again.
- (2) The same step from the other side: the bare page clicked, Cmd+Z takes R back; C selected
  on the desktop, Shift+Cmd+Z takes R to the desktop again.
- (3) Both holders in one reach: Q dragged from the panel to the page under it. ONE Cmd+Z
  takes Q back to the panel; the next takes the step before it (R's).
- (4) R dragged onto the bin's link: a step of the page, which takes the focus. Cmd+Z puts R
  back in its first box; Shift+Cmd+Z sends it to the bin again.
- (5) R dragged out of the bin's window onto the page: made there. Cmd+Z sends it back to the
  bin; Shift+Cmd+Z puts it where the person dropped it.
- (6) R on the desktop, the Slides window collapsed: the desktop cannot take the step back,
  and Cmd+Z leaves R where it is. The window shown again, Cmd+Z takes R back to the page.
- (7) The window turned 20 degrees: R dragged off the turned page to the desktop, Cmd+Z takes
  it back INTO the turned page with its four corners on the screen where they showed, and
  Shift+Cmd+Z brings it out again with its corners where the drop left them.

On today's build it fails at (1) (neither surface has a step) and then stops on
`world.redoSubject is not a function`.

### C.4 The tests restated

- U2, `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget`: its claims 5 and 6 said
  the page's steps come before a selected text's letters. They now say the newest step on the
  page comes first, which can be the text's typing.
- U3, six tests that held "a widget carried to another surface is a step of neither":
  - `SystemTest_macroAMadeWidgetIsAStepOnlyWhereItIsKept` and
    `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface`: a made widget carried off its
    surface is now a moved step too. Each asks the surface for the KINDS of the steps it keeps
    of that widget (a sanctioned read of `_history.undoSteps`, stated in the test), so that
    "made" and "moved" are told apart.
  - `SystemTest_macroRedoPutsAWidgetBackAsItsSurfaceKeptIt`, its claim 3: the widget is taken
    off its page and put back by a program's `embed`, which is no person's carry and so no
    step, where it used a drag. Its picture is UNCHANGED.
  - `SystemTest_macroUndoPutsBackAWidgetAHandleChanged`, its claim 10: a rectangle lifted off
    the page and cancelled comes to stand on the desktop. That is a carry: a step of both,
    which drops the page's redo, and Cmd+Z takes the rectangle back to the page.
  - `SystemTest_macroUndoSkipsAMarkThatStandsElsewhere` (was `…AMarkThePersonMoved`): a mark
    moved off its surface by a program is skipped by that surface's undo; a person's carry is
    a step now, so the test moves it by a program and its name says what it holds.
  - `SystemTest_macroAMoveIsAStepOnlyWhereStepsAreKept` (was `…WhereItsWidgetStays`): a
    rectangle carried from a slide to the desktop is one step of both, where it was a step of
    neither; a window dragged by its bar, and a widget moved within a document or a folder,
    are still no step. Its one picture is the same pixels under the new name.
- U1 edits 24 files of twenty tests for names only: the history's class (`UndoHistory`), its keeper's
  field (`_history`) and its lists (`undoSteps`, `redoSteps`), where a test's probe or words
  read them.

---

## Appendix D. Start prompt for the executing session

Paste this as the first message of a fresh session (Opus) whose working directory is
`/Users/davidedellacasa/code/Fizzygum-all`.

```
Execute, cold, the plan at
  Fizzygum/docs/plans/one-order-of-undo/one-order-of-undo-plan.md
("One order of undo"). Use the execute-plan-tier skill.

Every decision in it I ruled before it was written (its §6.1), and I accept what its author
settled inside those rulings (its §6.3). Nothing is left to ask me before you start.

Read first, in this order: the workspace CLAUDE.md, Fizzygum/CLAUDE.md,
Fizzygum-tests/CLAUDE.md, then the plan from its head to the end of its §9. Read an appendix
when a step names it. Then run /Users/davidedellacasa/code/Fizzygum-all/fg status and check
it against the plan's §0.5 step 2: Fizzygum at edcf0ee9, Fizzygum-tests at b78bd2a8b6, both
level with origin and clean but for the plan's own files (the plan's folder, and two notes
under Fizzygum/docs that its authoring edited: BACKLOG.md and
plans/unification-survey-plan.md). If either repository has moved, or anything else is
uncommitted, stop and tell me.

What the plan is: three stores stand behind the undo keys today (a surface's steps, a
drawing's, a text's), and the keys reach one of them at a time by a fixed order. The plan
puts one history class behind every undo, and a text's history stays out of a save and a copy
(U1); gives every step a stamp, so the keys take the newest step on the page a person works
on, whoever keeps it, with a text taken back a whole edit at a time from outside it (U2);
makes a widget carried from one surface to another one step kept by both, a drag to the bin
the step a Delete makes, and a drag out of the bin a making (U3); then the docs, the
production tree, the audits, the notes and one gauntlet (U4). The edits are PATCHES beside
the plan, proven to reproduce a tree that passed every gate. You apply them, build, capture
the pictures the plan lists, check each against the plan's hashes, look at them, run the
axes, the followers and the plants, then the unit's gate.

Grants for this run:
- Commit the plan's own files first (docs only), as one commit of Fizzygum.
- Commit each unit, one commit per repository, when its gate is green: U1 to U3 on
  `fg presuite` and the suite by finger, U4 on `fg gauntlet` and `fg doc-narration`. Use the
  plan's message files (git commit -F <file>, never a message with backticks on the command
  line), each ending with your attribution lines.
- Capture the reference pictures the plan lists for a unit, and no other.
- Remove the one test folder U3's step 1 names, by the two commands written there.
- Archive the plan and update the notes as U4 says, and update the memory note.
- NEVER push. NEVER raise a ceiling, edit a baseline or a gate beyond what a patch holds, or
  capture a picture the plan does not list: each of those is a finding. Stop and tell me.

How to work: run straight through the four units without asking. Tell me the expected time
at the start (the plan's §0.5 has it). Every long operation goes in the background with its
output in a log; wait for its completion notice; tell me in a line every five minutes or so
where you are. Invoke fg by its absolute path, never piped. Before each long run, kill the
legacy screensaver if it runs. Run nothing beside the gauntlet.

Stop and report, without working around it, if: a patch does not apply and Appendix B does
not settle it; a picture moves that the plan does not list, or a listed hash differs; a plant
leaves its test passing; a gate prints a number the plan does not state; the gauntlet is not
green (name the leg and its kept log; do not run it again in the hope that it passes).

When done: the commits of both repositories, the gauntlet's verdict line, everything that
differed from the plan, and what the plan files for later. Do not push.
```
