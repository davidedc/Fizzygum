# Keys go to the focus, and undo takes back a delete

> **ARCHIVED 2026-12-26 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U0 to U5 in one unattended session
> on Opus: this plan committed (Fizzygum `b462291c`), U1 (Fizzygum `5e4ed7fc`, Fizzygum-tests `675f45ea1c`), U2 (Fizzygum
> `d5b6a301`, Fizzygum-tests `c3f014916e`), U3 (Fizzygum `42477502`, Fizzygum-tests `115f7f7a9e`), U4 (Fizzygum `42a36ea5`,
> Fizzygum-tests `45f8af7274`), then this close. The living rules are `docs/architecture/input-and-gestures.md` (the keyboard,
> the editor focus, a selecting stroke) and `paint.md` §3 (a surface's undo). What the plan did not foresee is under
> "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(92s) dpr1:PASS(491s) script:PASS(356s) apihold:PASS(522s) dpr2:PASS(507s) webkit:PASS(577s) apps:PASS(164s) parts:PASS(161s) menusweep:PASS(31s) pinsweep:PASS(8s) graph:PASS(16s) selftests:PASS(1661s) paint:PASS(449s) tiernaming:PASS(473s) settle:PASS(840s) capstone:PASS(506s) refs:PASS(258s) revisits:PASS(487s) census:PASS(13s) serialization:PASS(221s) storage:PASS(451s) islandtruth:PASS(455s) vmtruth:PASS(462s) finger:PASS(732s) dpr2-script:PASS(371s) webkit-script:PASS(486s) paint-script:PASS(319s) tiernaming-script:PASS(399s) settle-script:PASS(800s) capstone-script:PASS(333s) revisits-script:PASS(361s) storage-script:PASS(341s) islandtruth-script:PASS(317s) vmtruth-script:PASS(369s) total=3409s (2026-12-26 13:00:36)`

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-26 on Fizzygum `9f5fe643` and Fizzygum-tests `c66ad9f51b` (three clean
repositories, the build fresh, 673 SystemTests, the last gauntlet green at 34 of 34 legs). No
source, test or gate of the working trees was changed to write it. What it claims was measured
twice: first on today's build, through a page plant that makes the new keys with no source
change and through probes of the product page (`prototype/`), then on the plan's own edits,
applied to a scratch copy of both repositories and taken, unit by unit, through the build, every
static gate, a presuite per unit, the new tests on every axis a leg plays, and one gauntlet on
the last unit (§5, Appendix A). Those edits are beside this file as patches (`patches/`), with
the three new tests (`new-test/`).

**THE OWNER HAS RULED** on the eight questions this arc raises (2026-12-26, §6.1). What this
plan chose beyond those rulings is listed in §6.2, each choice with what settles it; the owner
reads §6.2 before the session starts, and the start prompt (Appendix D) treats it as settled.
A question this plan does not answer is the owner's all the same: stop and report, do not pick.

**MANDATE.** Remove the second mechanism, do not soften it. A key reaches the product by two
routes today. The older one is a SET: every widget that signed up for keys hears every key, and
each then checks whether the key is its own (the text cursor, and every spreadsheet on the
desktop). The newer one is a QUESTION: with no cursor live the world asks what the person
works on for the key's verb, and answers two verbs, undo and redo. After this arc there is the
question alone: a key has ONE taker, decided as it arrives, the live caret, else the editor
focus where it takes keys, else the world's own verbs. The set, its marker in a saved file, its
copy hook and its destroy line go. On that one route the keys every desktop program has fall
out as answers, not as new machinery: Delete and Backspace send the selected item to the bin,
the arrows nudge it, and Shift with a movement key extends a selection that stands in a text
with no cursor. And because a key that deletes must be a key that Undo takes back, the surface's
history, which already keeps a widget made and a widget placed again, keeps a widget removed:
the unification survey's §1, the delete half of its step 2, folded in here.

The four code units, in order: **U1** a key goes to one taker (the set goes); **U2** undo takes
back a delete; **U3** Delete, Backspace and the arrows act on the selected item; **U4** Shift
with a movement key extends a selection standing with no caret. U5 closes the arc in the docs.

THREE THINGS A PERSON CAN MEET CHANGE ON PURPOSE (§0.3):
1. A file saved before this arc with a spreadsheet in it is REFUSED, in words, the desktop left
   as it was (ruling R8: no shim; measured, `prototype/results/old-file-on-the-new-build.txt`).
2. After a delete the surface the item stood on is what the person works on (the editor focus),
   so the undo keys act there next (ruling R7).
3. A widget a person deletes from its menu, and a window nested on a page closed by its bar's
   button, come back with Cmd+Z; today nothing brings them back but a walk to the bin.

What is NOT built, each with its reason in §10 and §11 and its line on the BACKLOG: any key on an
item of a document's flow (ruling R4: it waits for the documents' own undo), Enter to edit a
selected text box, Escape to deselect, typing to start an edit, copy and paste of a widget (the
standing ruling of 2026-12-11 on the clipboard), "Move to trash" as a step, and a caret-less
selection's scroll-follow, column memory and Cmd+A.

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
orient, `fg presuite` (~6 min) to close a commit, `fg gauntlet` (~50 min) to close the arc. Read
`Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` before anything
else: their rules bind this plan.

### 0.2 The arcs this follows

- **The unification survey** (`docs/plans/unification-survey-plan.md`, 2026-12-22) asks where one
  concept is answered by two mechanisms. This plan is its §3, with the delete half of its §1,
  step 2. Its §4 (the tooltip) and §9 (a control's drag) are done and archived; §4's plan,
  `docs/archive/tooltip-declared-affordance/tooltip-declared-affordance-plan.md`, is this plan's
  model in shape and in method.
- **A surface's history.** `SurfaceHistory` (the arcs archived under
  `docs/archive/undo-of-made-widgets/` and `docs/archive/undo-of-moves-and-resizes/`) is the list
  of steps a person took on a surface, a slide's page, a plain panel, the desktop: a widget MADE
  there and a widget PLACED AGAIN there. `PanelWdgt` owns it and answers `canUndo`, `canRedo`,
  `undo` and `redo` from it. Living description: `docs/architecture/paint.md` §3 and
  `docs/architecture/toolbars.md` §5.4. This plan adds the third kind, a widget REMOVED, and a
  placing that joins the one before it (an arrow key's run).
- **The one route for the undo keys.** `WorldWdgt.focusVerbForKey` and `undoSubject` (the paint
  arc, `docs/plans/paint-app-plan.md`, which rejected a keyboard receiver per widget for undo):
  with no caret live the world reads a key as "undo" or "redo" and sends it to what an undo acts
  on. This plan makes that route the only one and gives it its next verbs.
- **A drag on text selects** (`docs/archive/drag-meanings-plan.md`): a drag across a text that
  takes no typing where it stands, content in view mode, leaves a selection STANDING with no
  caret, which a copy takes (`WorldWdgt.textHoldingSelection`). U4 lets the keyboard extend it.
- **The ring** is the selection a person sees: `WorldWdgt._widgetBeingEdited` answers the widget
  that wears it, the one a toolbar's tools act on. This plan asks it one more question: which
  widget do Delete and the arrows act on.

### 0.3 What a person sees today, and after

MEASURED on today's build and on the scratch copy's, by real key events on the product page
(`prototype/person-keys.js`, results in `prototype/results/person-today.txt` and
`person-planned.txt`) for rows 1 to 6 and 9, by the three new tests on the plan's edits and with
today's behaviour planted for rows 7, 8, 10 and 11 (§5.5), and by
`prototype/old-file-probe.js` for row 12:

| # | a person does | today | after this arc |
|---|---|---|---|
| 1 | clicks a shape on a slide being edited (it wears the ring), presses Right three times | nothing | it moves 3 px right |
| 2 | then Shift+Down | nothing | 10 px down |
| 3 | then Cmd+Z, once | nothing (the page has nothing to undo) | the four nudges go back together: one step |
| 4 | Delete, or Backspace | nothing | the shape goes to the bin; the page is what the person works on |
| 5 | then Cmd+Z | nothing | it stands where it stood, at its size, its turn and its depth among the others |
| 6 | then Shift+Cmd+Z | nothing | it goes to the bin again |
| 7 | a shape's own menu, "Delete", then Cmd+Z | it rests in the bin; Cmd+Z takes back whatever step came before, or nothing | Cmd+Z puts it back |
| 8 | a window nested on a slide, closed by its bar's button (or its menu's "Close"), then Cmd+Z | it rests in the bin | Cmd+Z puts it back |
| 9 | a shape clicked on the desktop (the focus, but no ring there), Delete, an arrow | nothing | nothing: no ring, no key |
| 10 | a panel on the desktop, selected (it wears the ring), an arrow, Delete | nothing | nudged; to the bin; Cmd+Z puts it back |
| 11 | a drag across a paragraph of a document in view mode (a selection, no cursor), then Shift+Right, Shift+Option+Right, Shift+End, Shift+Down | nothing | its far end moves a character, a word, to the line's end, a line down; a copy takes what shows |
| 12 | opens a file saved before this arc that holds a spreadsheet | it loads | "This world snapshot cannot be loaded here: its object table is malformed (entry N records a membership of "keyboardReceiver", a world set this build does not have). Your desktop has been left as it was." |

What does not change: every key while a cursor is live (the cursor takes them all, as today);
a spreadsheet's keys (the arrows, Tab, Enter, F2, Delete, typing to edit); the undo keys on a
drawing, a page and the desktop; a click away from everything; and every key on an item of a
document (rulings R4 and R5: nothing, as today). No picture of the suite moves but inspector
member lists (§5.3): a class that gains or loses a method shifts the rows of an inspector open
on it.

### 0.4 Eleven reframes (each is where a first reading goes wrong)

1. **Nothing REGISTERS for keys.** After U1 no widget adds itself anywhere to hear the keyboard.
   A widget takes keys by BEING the editor focus and answering `processKeyDown` with `true` for
   a key that was its own. If you find yourself adding a widget to a set, a list or a listener
   so it hears keys, the design has been left.
2. **One taker, decided as the key arrives.** `WorldWdgt.pressKey` hands the key to the live
   caret and to no one else; with no caret, to the editor focus, and only if the focus answers
   anything but `true`, to the world's own verbs. A caret built WHILE the key is handled (a
   Tab hop, a sheet starting a cell edit on a printable key) is not handed that key by the
   world: the snapshot of the set did that job before, and the order does it now.
3. **The question "is this key a command" goes the same way as the key.** The browser's own
   default must stay off a key the product acts on (an arrow scrolls the page). The bridge asked
   every receiver; now it asks the world (`WorldWdgt.keyIsACommand`), which asks the caret, else
   the focus, else itself: one order, stated once, in the class that owns it.
4. **A person's close and a program's close are two verbs.** `Widget.close` stays what a program
   calls: to the bin, no step, the focus untouched. `Widget.closeAsAStep` is what a person's
   gesture calls: the menu's Delete and Close, an inspector's Remove, a window's bar's close
   button where it ends in a close, and the Delete key. Only the second is a step of the surface
   and moves the focus to it. Do not make `close` record: its callers left in `src` are
   programs (READ, listed in §3.2), and the plant `u2-program-close-is-a-step` shows the claim
   that fails if it does.
5. **A removed step is a made step seen from the other side.** Its undo is a made step's redo
   (the widget comes back from the bin as the surface kept it) and its redo is a made step's
   undo. `PanelWdgt._takeOffNoSettle` and `_putBackOnNoSettle` are those two acts, each written
   once, and `SurfaceHistory._canBeTaken` is the one test of whether a step's widget is where
   the act finds it.
6. **The keys act on the RING, never on the focus alone.** A shape clicked on the desktop is the
   editor focus and wears no ring; Delete must not send it to the bin. `_itemTakingKeys` answers
   the ringed widget, and only where the surface it stands on keeps steps, so a key acts only
   where an undo takes it back. A page ringed while nothing on it is selected is its window's
   content: the window is the item, the page is not.
7. **A person's act that calls public, self-settling verbs stands in a PUBLIC method called from
   outside its class.** The Delete and nudge acts stand in `pressKey`'s own switch, not in a
   private helper: the layering gate refuses a `_`-tier method that calls `closeAsAStep` or
   `moveTo` (rules [A] and [G]), and the call-separation gate refuses a public method only its
   own class calls (rule [U]). Two shapes were refused by those gates while this plan was proven
   (§10); the one in the patches passes them unbent.
8. **A run of nudges is one step by a fact the history keeps, not by a clock.** `openRun` names
   the placed step still open; a nudge of the same widget joins it; any other step recorded, an
   undo, or the widget's death closes it. No timer, no "within 500 ms".
9. **Where a movement key lands is said ONCE.** `CaretWdgt.slotAMoveLandsOn` is a table beside
   the table that turns a key into a verb (`CaretWdgt.verbFor`). The caret's eleven moves and its
   four delete chords read it, and so does a text extending a selection with no caret. It is a
   class-level method of `CaretWdgt`, not a method of the text: on the text it made three of the
   text's line queries public methods only the text calls, which the call-separation gate refuses.
10. **A text with a selection and no caret answers from its own marks.** It takes Shift with a
    movement key while it holds a selection (`currentlySelecting`). It does not ask the world
    whether a caret is live (it is asked only when none is) nor the hand whether it still names
    the text: the hand goes on naming a text after a click on it ended its selection, and the
    test passes whole without either question (§5.4, §10).
11. **Inspector pictures move, and that is the member list, not the keys.** U1 and U2 each move
    four pictures of three inspector tests (`Widget` loses a method, then gains two); U4 moves
    twenty-nine pictures of ten (the text class gains three members). Each is an inspector's
    member list resting a row, or a few pixels, from where it rested, or its scroll thumb a
    pixel longer or shorter. They are listed with their hashes (§5.3) and no other picture may
    move.

### 0.5 Vocabulary (used the same way throughout)

- **caret**: `world.caret`, the one live `CaretWdgt`, or none. While one is live a text is being
  edited and every key is the caret's.
- **editor focus**: `world.editorFocusWdgt`, what the person works on: the widget a click, a
  drop or a stroke named last. The toolbars' tools act on it.
- **the ring**: the selection a person sees around a widget. **The selected item** is the widget
  wearing it, `WorldWdgt._widgetBeingEdited()`.
- **a surface that keeps steps**: a `PanelWdgt` that keeps as steps what a person does on it, a
  slide's page being edited, a plain panel, the desktop (`PanelWdgt.keepsStepsOf`). A document's
  flow and a folder keep none.
- **step**: a record `{widget, kind, kept}` of a `SurfaceHistory`; `kind` is `"made"`,
  `"removed"` or `"placed"`.
- **a person's close**: `Widget.closeAsAStep`. **A program's close**: `Widget.close`.
- **item verb**: `"delete"` or `"nudge"`, what the world reads in Delete, Backspace and the
  arrows while an item takes keys (`WorldWdgt.focusVerbForKey`). **History verb**: `"undo"` or
  `"redo"`.
- **taker**: who a key is handed to: the caret, the editor focus, or the world.
- **a command**: a key the product acts on, so the browser's default is kept off it
  (`WorldWdgt.keyIsACommand`).
- **standing selection**: a selection in a text with no caret, left by a drag where the text
  takes no typing. Its **moving end** is `endMark`; the end the drag began at is `startMark`.
- **movement verb**: one of the caret's eleven: `goLeft`, `goRight`, `goUp`, `goDown`, `goHome`,
  `goEnd`, `goDocumentStart`, `goDocumentEnd`, `goWordStart`, `goWordEnd`, `goNextWordStart`.

---

## 0.5 Cold-execution protocol

1. Read the three CLAUDE.md files, then this plan whole, then
   `docs/architecture/input-and-gestures.md` (the keyboard's sections, and "The editor focus"),
   `docs/architecture/paint.md` §3 (a surface's undo) and `Fizzygum/src/macros/CLAUDE.md`
   ("Drive mode": how a key goes down in a test).
2. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. Expect Fizzygum at `9f5fe643` and
   Fizzygum-tests at `c66ad9f51b`, or later, and clean but for this plan's own files in Fizzygum
   (its directory, `docs/BACKLOG.md`, `docs/plans/unification-survey-plan.md`), which the start
   prompt has you commit first. If either repository moved, the patches may not apply: §7 says
   what to do then. **Names are the authority, line numbers drift.**
3. §6.1 holds the owner's rulings and §6.2 what this plan chose under them: nothing waits for
   the owner. A question this plan does not answer is the owner's all the same: stop and report,
   do not pick.
4. Execute the units of §7 in order: U0 (no commit), U1, U2, U3, U4, U5. One unit is one commit
   in each repository it touches. U1 to U4 each close on a green `fg presuite`, run in the
   background with its log, never piped; U5, which changes docs only, closes on the arc's one
   green `fg gauntlet` and a green `fg doc-narration`. **This plan's start prompt grants each
   commit on that green gate without asking; it grants no push** (Appendix D).
   `git commit -F <file>`; never `git stash`.
5. LOOK at every new or changed picture, a passing test's too. U1, U2 and U4 recapture inspector
   pictures, named in §5.3 with the hash each must come out with, and U2, U3 and U4 each add one
   test (§5.5, Appendix C: its references' hashes). `prototype/check-moved-references.js
   --unit=uN` holds each unit's pictures to the plan's measurement. No other picture is expected
   to move. One that does is a finding: stop and report it, capture nothing.
6. Stop and report, without a third attempt, when two fix shapes for the same fault have failed:
   the model is wrong, not the fix.

---

## 1. The mechanism today (READ in `9f5fe643` / `c66ad9f51b`, by the names below)

### 1.1 A key reaches the product by two routes

`WorldWdgt.pressKey key, code, shiftKey, ctrlKey, altKey, metaKey` is the keyboard's one funnel:
a keydown event (`KeydownInputEvent.processEvent`) and a program typing (the macro toolkit's
script mode) both call it. Its body today:

```coffee
pressKey: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
  for eachKeyboardEventsReceiver in Array.from @keyboardEventsReceivers
    eachKeyboardEventsReceiver.processKeyDown key, code, shiftKey, ctrlKey, altKey, metaKey
  @processKeyDownAsFocusVerb key, code, shiftKey, ctrlKey, altKey, metaKey
  return
```

**Route one, the set.** `world.keyboardEventsReceivers` is a `Set`. Two kinds of widget are ever in
it: the caret (added in `WorldWdgt._editTearingAndAddingCaretWith`, "the only place where the caret
is added") and every `SimpleSpreadsheetWdgt` (its constructor adds itself, for its whole life).
Every member hears every key. The caret acts on all of them. A sheet first asks whether the key is
its own:

```coffee
_keysAreMine: ->
  world.editorFocusWdgt is @ and not world.caret? and
    not @surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()
```

So a sheet's membership in the set decides nothing: what decides is that the sheet IS the editor
focus and no caret is live. Ten sheets on a desktop are ten receivers that each ask that question
at each key.

**Route two, the question.** `processKeyDownAsFocusVerb` asks `focusVerbForKey` for the key's verb
(none while a caret is live; else `"undo"` or `"redo"`, read by `CaretWdgt.historyVerbFor`, when
`undoSubject()` answers that verb) and sends it to `undoSubject()`: the drawing, the surface or the
desktop the editor focus names.

**What the set costs.** Eight places exist only to keep it true:

| where | what |
|---|---|
| `WorldWdgt` (field, constructor) | the set declared and made |
| `WorldWdgt._editTearingAndAddingCaretWith` | the caret added |
| `SimpleSpreadsheetWdgt` constructor | each sheet added |
| `Widget._destroyNoSettle` | `world.keyboardEventsReceivers.delete @`, for every widget that dies |
| `Widget.alignCopiedWidgetToKeyboardEventsReceiversSet`, called by `Duplicator` | a copy of a member made a member |
| `Serializer.WORLD_SET_MEMBERSHIPS` (`keyboardReceiver: "keyboardEventsReceivers"`) | membership written into every saved sheet, and restored |
| `pressKey`'s `Array.from` snapshot, and the comment that explains it | a receiver added WHILE a key is handled (a Tab hop's new caret, a sheet starting a cell edit) must not hear that key: iterating the live set once made one Tab hop through every field |
| `BrowserInputBridge._aKeyboardReceiverActsOnAsCommand` | "is this key a command" asked of every member, then of the world |

and `KeyupInputEvent.processEvent` walks the set calling `processKeyUp?`, which no class defines
(MEASURED: `grep -rn "processKeyUp" src` finds the call and two comments, one of them the loop's
own "currently a no-op").

In Fizzygum-tests the set is named by `scripts/serialization-roundtrip-headless.js` and
`scripts/lib/serialization-expectations.js` (the check `memberships.receiverAndStepperTravel`), by
one test that reads it (`SystemTest_macroMidEditCopyAndSaveCarryNoCaret`) and by the prose of
another (`SystemTest_macroSpreadsheetSelection`). Five more tests name the bridge's question,
`_aKeyboardReceiverActsOnAsCommand`, and four of them ask it.

### 1.2 What the world does with a key no caret and no sheet takes: nothing

With no caret live and the focus on anything but a sheet, the only keys the product acts on are
the undo chords. Delete, Backspace and the arrows on a selected shape do nothing (MEASURED,
`prototype/results/person-today.txt`: after every key on the product page no widget moved, none
went to the bin, no history changed). `prototype/plant-focus-keys.js`, the page plant that adds those
keys with no source change, ran over the whole suite at dpr 1: installed in all eight shards, 673
tests, 0 failed, and it acted 0 times (§5.1). No test of the suite presses Delete or an arrow on a
ringed item with no caret: the behaviour is new ground, and its tests are this plan's.

### 1.3 A surface's history keeps two kinds of step

`SurfaceHistory` holds `undoSteps` and `redoSteps`, each step `{widget, made, kept}`:

- **made** (`recordMade`): a widget arrived on the surface. Undo closes it to the bin, keeping its
  place (`kept`); redo brings it back from the bin to that place.
- **placed** (`recordPlaced`): a widget was moved, resized or turned within the surface. `kept`
  holds the place it had; undo and redo swap the kept place and the present one
  (`PanelWdgt._swapPlaceOfNoSettle`).

`PanelWdgt.noteWidgetPlacedOnMe aWdgt, placeBefore` is how every gesture that places a widget
again tells the surface (a float-drag's drop, a handle's drag, a turn; `SurfaceHistory.standingOf`
and `notePlacedAgain` are the two calls a gesture makes, before and after). Whether a surface keeps
steps is written inline, twice: `noteWidgetMadeOnMe` and `noteWidgetPlacedOnMe` each begin
`return unless @takesMarks() and not @keepsArrivalsAsPaint()`, and the second has one exclusion
before it, `return if aWdgt.isTopLevelWindow?()` (a window standing on the desktop is moved and
sized all the time).

A widget REMOVED is no step. `Widget.close` (`_closeNoSettle`: to the bin, or the shelf where a
shortcut or a wire points at it) is one verb for a program and a person alike, and nine call
sites that are a person's gesture reach it: the menu's "Delete" and "Close" rows (`menu.addMenuItem "Delete", @,
"close"`), `Widget.closeFromContainerFrame`, `FrameWdgt.closeFromFrameBar`'s `'close'` policy and
`closeButtonInBarPressed`, the save-or-ask closes of `FolderWindowWdgt` and `MakerDocumentWdgt`,
`ScriptWdgt`'s close, and an inspector's children list's Remove
(`ObjectListWdgt.removeChosenChild`). `docs/BACKLOG.md` says so in its "Undo in the other apps"
entry: "a slide, a panel and the desktop undo no delete".

### 1.4 A selection with no caret takes no key

A drag across a text that takes no typing where it stands leaves a selection standing
(`ActivePointerWdgt._notePressTravelledPastDragThreshold` makes the text the editor focus,
`StringWdgt.beginDragSelection` sets `startMark` and `endMark`, and the hand names the text in
`textWithStandingSelection`). A copy takes it (`WorldWdgt.textHoldingSelection`). No key reaches
it: the text is not in the set and the world's verbs are undo and redo.

The caret, where one is live, extends a selection with Shift and a movement key through eleven
methods (`goLeft`, `goRight`, `goUp`/`goDown`, `goHome`, `goEnd`, …), each of which computes where
the move lands inline (`TextSlots.slotBefore @target.text, @slot`, `@target.startOfLine @slot`, …),
and four delete chords compute the same landings again (`deleteToWordStart` reads
`TextSlots.wordStartBefore`, `deleteToLineStart` reads `startOfLine`, …). `CaretWdgt.verbFor key,
code, ctrlKey, altKey, metaKey, keyboardFamily` is the ONE table that turns a key into a movement
verb, per keyboard family (a Mac's Option+arrow and a PC's Ctrl+arrow are both a word).

---

## 2. Why it is shaped this way

- **The set is the original design, from Morphic.js**: a world keeps the widgets that listen to
  the keyboard, and the keyboard event walks them. With one caret it was a set of one.
- **The spreadsheet joined it** (the spreadsheet's caret-editing arc) because a sheet in selection
  mode has no caret and needed keys. The set was the mechanism that existed. It brought the guard
  (`_keysAreMine`), the snapshot (a sheet's key starts a cell edit, whose new caret must not hear
  that key), the serializer marker and the copy hook: each one the price of a second member.
- **The undo keys did NOT join it** (the paint arc, `docs/plans/paint-app-plan.md`): a receiver
  per drawing, per page and for the desktop was rejected in favour of one question asked of the
  focus, `focusVerbForKey`. That is the mechanism this plan generalises, and the reason there are
  two today: the newer one was added beside the older and the older was never retired.
- **`close` records nothing** because a surface's history is two arcs old and each arc took one
  kind of step: a widget made, then a widget placed again (both closed 2026-12-24). The delete
  was left as the next step of the survey's §1 ("The rest of step 2 … open").
- **A standing selection takes no key** because it is ten days old (the drag-meanings arc) and was
  built for one consumer, the copy.

Nothing here was a mistake when made. The two routes are what a growing design leaves behind, and
the survey's question is exactly this one: one concept, "who takes this key", answered twice.

---

## 3. The design

### 3.1 U1: a key has one taker

```coffee
pressKey: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
  if @caret?
    @caret.processKeyDown key, code, shiftKey, ctrlKey, altKey, metaKey
  else unless @editorFocusWdgt?.processKeyDown?(key, code, shiftKey, ctrlKey, altKey, metaKey) is true
    # the world's own verbs (U1: undo and redo; U3 adds delete and nudge)
  return
```

- **The caret, and no one else, while one is live.** As today in effect: a sheet's guard already
  stood down while a caret was live, and the world's verbs already answered none.
- **Else the editor focus, where it takes keys.** A widget takes keys by defining
  `processKeyDown` and answering `true` for a key that was its own. `SimpleSpreadsheetWdgt` is the
  one such class after U1 (`return false unless @_keysAreMine()`, and
  `_processKeyWhileSelectingNoSettle` answers whether the key was one of its keys); U4 adds a text
  with a standing selection.
- **Else the world's verbs**, for a key the focus did not take: the old
  `processKeyDownAsFocusVerb`, now the tail of the one route. A sheet that answers `false` for
  Cmd+Z leaves it to the world, which sends the undo where it went before.
- **A caret built while the key is handled takes nothing of it.** The taker is decided before
  anything runs and exactly one `processKeyDown` is called, so the snapshot has nothing left to
  protect. The two cases its comment names are played by tests that exist: a Tab hop between
  fields (`SystemTest_macroViewModeTakesTypingOnlyInItsInputs`) and a sheet's key that starts a
  cell edit (`SystemTest_macroSpreadsheetEnterTabDeleteMoves`, `SystemTest_macroSpreadsheetSelection`).
  Both pass on U1 with the whole suite (§5.2).
- **"Is this key a command"** is `WorldWdgt.keyIsACommand`, a public query the bridge calls
  (`BrowserInputBridge._theWorldActsOnAsCommand`), in the same order as the key:

```coffee
keyIsACommand: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
  return (@caret.actsOnKeyAsCommand key, code, shiftKey, ctrlKey, altKey, metaKey) is true  if @caret?
  (@editorFocusWdgt?.actsOnKeyAsCommand?(key, code, shiftKey, ctrlKey, altKey, metaKey) is true) or
    (@focusVerbForKey key, code, shiftKey, ctrlKey, altKey, metaKey)?
```

  (U1 ships it without `shiftKey` in the two `actsOnKeyAsCommand` calls, as those methods read
  none then; U4 gives every `actsOnKeyAsCommand` the one signature above.)
- **Gone**: the set and its field, `_editTearingAndAddingCaretWith`'s add, the sheet
  constructor's add, `Widget._destroyNoSettle`'s delete,
  `alignCopiedWidgetToKeyboardEventsReceiversSet` and `Duplicator`'s call of it, the
  `keyboardReceiver` row of `Serializer.WORLD_SET_MEMBERSHIPS`, `KeyupInputEvent`'s walk (the event
  stays: it is an act of the stream; its `processEvent` does nothing), and
  `_aKeyboardReceiverActsOnAsCommand`.
- **A saved file.** A record's `memberships` list named `keyboardReceiver` for every sheet.
  `Deserializer._membershipsProblem` refuses a marker that is no key of `WORLD_SET_MEMBERSHIPS`,
  so a file saved before U1 with a sheet in it is refused whole, in words, the desktop untouched
  (MEASURED, §0.3 row 12; ruling R8). A file saved after U1 carries no such marker.

### 3.2 U2: a widget removed is a step

A step becomes `{widget, kind, kept}`, `kind` one of `"made"`, `"removed"`, `"placed"`.

```coffee
# SurfaceHistory
_canBeTaken: (step, surface, back) ->
  if step.kind is (if back then "removed" else "made") then @_rests step.widget else @_stands step.widget, surface
recordRemoved: (aWdgt) ->
  @_record widget: aWdgt, kind: "removed"
@surfaceKeepingStepsOf: (aWdgt) ->
  stood = @standingOf aWdgt
  stood.surface  if stood?.surface.keepsStepsOf stood.widget
```

```coffee
# PanelWdgt
keepsStepsOf: (aWdgt) ->
  @takesMarks() and not @keepsArrivalsAsPaint() and not aWdgt.isTopLevelWindow?() and not aWdgt.isTransientPopUp?()

_removeAsAStepNoSettle: (aWdgt) ->
  @_takeOffNoSettle (@_surfaceHistory ?= new SurfaceHistory).recordRemoved aWdgt
  world._setEditorFocusNoSettle @
  return

_undoNoSettle: ->
  …
  switch step.kind
    when "made" then @_takeOffNoSettle step
    when "removed" then @_putBackOnNoSettle step
    else @_swapPlaceOfNoSettle step
```

`_takeOffNoSettle step` is today's undo of a made step, lifted out whole: keep the place, close
the widget to the bin, hand the focus to the surface if the widget held it. `_putBackOnNoSettle
step` is today's redo of one. A removed step runs the same two the other way round, and
`_redoNoSettle` mirrors `_undoNoSettle`. `_canBeTaken` replaces `_canBeRedone` and the bare
`_stands` test of `canUndo`/`takeForUndo`: a step can be taken when its widget is where the act
will find it, in the bin for the two acts that bring one back, on the surface for the rest.

```coffee
# Widget
closeAsAStep: ->
  @_settleLayoutsAfter => @_closeAsAStepNoSettle()

_closeAsAStepNoSettle: ->
  leaving = @windowClosedInMyPlace() ? @
  surface = SurfaceHistory.surfaceKeepingStepsOf leaving
  if surface? then surface._removeAsAStepNoSettle leaving else @_closeNoSettle()
  return
```

- **What leaves** is the widget, or the window closed in its place (`windowClosedInMyPlace`: a
  window's content asked to close closes its window, as today).
- **Where no surface keeps its steps** (a document's flow, a folder, a top-level window on the
  desktop, a pop-up) a person's close is a program's close: nothing recorded, the focus untouched.
  One verb, and the surface answers whether it is a step.
- **`keepsStepsOf` is the placed step's condition, said once, with one exclusion more.**
  `noteWidgetPlacedOnMe` asks it where it had its two inline tests. The pop-up exclusion
  (`FrameWdgt.isTransientPopUp`: a menu or a prompt still mid-gesture) is new: a person's close
  reaches one, and its close DESTROYS it, so a removed step of one could never be taken back (the
  U2 test's claim 6; the plant `u2-transient-popup-is-a-step`). It changes no placed step: a
  pop-up a person takes hold of becomes persistent at the grab (READ,
  `FrameWdgt._reactToBeingGrabbed`: `@_setLifetimeNoSettle 'persistent' if @isTransientPopUp()`),
  so one that was placed again is no longer transient when the surface is told.
- **A person's gestures move to it**: the menu's "Delete" and "Close" rows,
  `Widget.closeFromContainerFrame`, `FrameWdgt.closeFromFrameBar` (`'close'` policy) and
  `closeButtonInBarPressed`, `FolderWindowWdgt` and `MakerDocumentWdgt`'s save-or-ask close,
  `ScriptWdgt`'s, `ObjectListWdgt.removeChosenChild`. `Widget.close` is untouched and its callers
  left in `src` are programs (READ, `grep -rnE "[.@]close\b|\"close\"" src`): a prompt's own Close
  and Cancel and its close after it acted, the world's sweep of pop-ups marked for closure
  (`closePopUpsMarkedForClosure`), a new folder's filing (`PanelWdgt.makeFolder`), a pop-up's
  click-outside, and the experimental demo family `PointerWdgt` with the demo close icon where it
  stands in a container that is no window (`CloseIconButtonWdgt.actOnClick`'s else branch; §6.2
  row 9).
- **After a delete the surface is the focus** (R7), set by `_removeAsAStepNoSettle` and by no undo
  or redo: taking a made step back moves the focus only if the widget held it, as today.

### 3.3 U3: Delete, Backspace and the arrows act on the selected item

```coffee
# WorldWdgt
@arrowDirectionOf: (key) ->
  switch key
    when "ArrowRight" then [1, 0]
    when "ArrowLeft" then [-1, 0]
    when "ArrowDown" then [0, 1]
    when "ArrowUp" then [0, -1]

focusVerbForKey: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
  return undefined if @caret?
  verb = CaretWdgt.historyVerbFor key, code, shiftKey, ctrlKey, altKey, metaKey, @user.keyboardFamily
  return (verb if @undoSubject()?[verb]?)  if verb?
  return undefined  if ctrlKey or altKey or metaKey
  item = @_itemTakingKeys()
  return undefined  unless item?
  return "delete"  if key is "Delete" or key is "Backspace"
  "nudge"  if WorldWdgt.arrowDirectionOf(key)? and item._enclosingIslandFigure().isFreeFloating()

_itemTakingKeys: ->
  ringed = @_widgetBeingEdited()
  ringed  if ringed? and SurfaceHistory.surfaceKeepingStepsOf(ringed)?
```

and the tail of `pressKey`, the world's verbs, in full:

```coffee
      verb = @focusVerbForKey key, code, shiftKey, ctrlKey, altKey, metaKey
      switch verb
        when "undo", "redo"
          subject = @undoSubject()
          Refusal.saidBy subject, (=> subject[verb]())  if subject[if verb is "undo" then "canUndo" else "canRedo"]()
        when "delete" then @_itemTakingKeys().closeAsAStep()
        when "nudge"
          item = @_itemTakingKeys()
          [dx, dy] = WorldWdgt.arrowDirectionOf key
          reach = if shiftKey then 10 else 1
          SurfaceHistory.surfaceKeepingStepsOf(item).nudgeAsAStep item, new Point dx * reach, dy * reach
```

- **The item** is the widget wearing the ring, and only where its surface keeps steps: a key acts
  only where Cmd+Z takes it back. That one condition answers every "where not": an item of a
  document's flow (R4, R5), a window's content, a page ringed with nothing on it selected, a shape
  on the desktop that is the focus but wears no ring.
- **A nudge needs a free place** (`isFreeFloating`): a widget a layout places has no position of
  its own to move.
- **Ctrl, Alt or Meta held** leaves the key alone: Cmd+Backspace and Option+arrow are other
  programs' chords, and the browser's.
- **The nudge is the surface's verb**, `PanelWdgt.nudgeAsAStep aWdgt, delta`: it moves the FIGURE
  (the island that shows a turned widget, else the widget) by `delta` in the surface's plane, by
  the public `moveTo`, and tells itself as every gesture does, with one more word:

```coffee
nudgeAsAStep: (aWdgt, delta) ->
  placeBefore = @placeOf aWdgt
  figure = aWdgt._enclosingIslandFigure()
  figure.moveTo figure.position().add delta
  @noteWidgetPlacedOnMe aWdgt, placeBefore, true
  return
```

- **A run is one step.** `noteWidgetPlacedOnMe aWdgt, placeBefore, inARun` hands `inARun` to
  `SurfaceHistory.recordPlaced aWdgt, kept, inARun`, which joins the step still open on the same
  widget instead of recording another:

```coffee
recordPlaced: (aWdgt, kept, inARun) ->
  return @openRun  if inARun and @openRun?.widget is aWdgt
  step = @_record widget: aWdgt, kind: "placed", kept: kept
  @openRun = step  if inARun
  step
```

  `openRun` is closed by `_record` (any other step), by `takeForUndo` and by `forget`. The kept
  place of the open step is the place before the run's FIRST nudge, so one undo takes the run back
  whole.
- **The spreadsheet reads the same arrow table**: its `@arrowMoves` goes and it asks
  `WorldWdgt.arrowDirectionOf`. One table of what an arrow key means as a direction.
- `processKeyDownAsFocusVerb` goes: the acts stand in `pressKey` (reframe 7).

### 3.4 U4: Shift and a movement key extend a standing selection

```coffee
# CaretWdgt, beside verbFor
@slotAMoveLandsOn: (verb, text, slot, columnSlot) ->
  switch verb
    when "goLeft" then TextSlots.slotBefore text.text, slot
    when "goRight" then TextSlots.slotAfter text.text, slot
    when "goUp" then text.upFrom slot, columnSlot
    when "goDown" then text.downFrom slot, columnSlot
    when "goHome" then text.startOfLine slot
    when "goEnd" then text.endOfLine slot
    when "goDocumentStart" then 0
    when "goDocumentEnd" then text.text.length
    when "goWordStart" then TextSlots.wordStartBefore text.text, slot
    when "goWordEnd" then TextSlots.wordEndAfter text.text, slot
    when "goNextWordStart" then TextSlots.wordStartAfter text.text, slot
```

The caret's eleven moves and four delete chords read it (`@_gotoSlotNoSettle
CaretWdgt.slotAMoveLandsOn "goLeft", @target, @slot`), computing nothing themselves. And a text:

```coffee
# StringWdgt
_moveExtendingMyStandingSelection: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
  return undefined  unless shiftKey and @currentlySelecting()
  verb = CaretWdgt.verbFor key, code, ctrlKey, altKey, metaKey, world.user.keyboardFamily
  verb  if (CaretWdgt.slotAMoveLandsOn verb, @, @endMark, @endMark)?

processKeyDown: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
  verb = @_moveExtendingMyStandingSelection key, code, shiftKey, ctrlKey, altKey, metaKey
  return false  unless verb?
  @_setEndMark CaretWdgt.slotAMoveLandsOn verb, @, @endMark, @endMark
  true

actsOnKeyAsCommand: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
  (@_moveExtendingMyStandingSelection key, code, shiftKey, ctrlKey, altKey, metaKey)?
```

- The text is the editor focus (the drag made it so) and no caret is live, so U1's route hands it
  the key with nothing added to the route.
- It takes a key only with Shift held, only while it holds a selection, and only a key the
  caret's own table reads as a movement on the person's keyboard. Every other key it answers
  `false` for, so the world's verbs still get Cmd+Z.
- The moving end is `endMark`; `startMark`, where the drag began, stays. The selection can
  collapse and cross over.
- `actsOnKeyAsCommand` takes `shiftKey` in every class that defines it (`CaretWdgt`,
  `SimpleSpreadsheetWdgt`, `StringWdgt`), second after the code as in `processKeyDown`: one
  signature for the two questions a taker answers.
- Not in U4, each filed (§11): Up and Down keep no column across consecutive presses (each goes
  by the moving end's own column), the pane does not scroll to follow the moving end, and Cmd+A
  is not taken.

---

## 4. The argument

**Why one route.** Every member of the set already asked "am I the focus, and is no caret live"
before acting. The set therefore held no fact the focus did not hold, and cost eight places to keep
equal to it, one of them in every saved file and one in every widget's death. A route that asks
the focus directly states the rule once and needs no bookkeeping, and it is the route the undo keys
have taken since the paint arc, with no fault filed against it.

**Why the keys are the proof of the route, not a second feature.** Delete, the arrows and
Shift+arrow could each have been built on the set: three more members (a ringed shape, a surface, a
text with a selection), three more guards, three more serializer questions. On the one route each
is an ANSWER: two more verbs in the world's own `focusVerbForKey`, and one `processKeyDown` on the
text. The measure of the unification is that U3 adds no registration anywhere and U4 touches the
route by one argument.

**Why the delete comes first.** A key that removes a widget with no way back is a trap; the owner
ruled (R1) that Delete exists only with Undo. So the history's third kind precedes the key, and
the key acts only where a surface keeps steps. The same condition gives the documents their
ruling (R4) for free: a flow keeps no steps, so no key acts there, and the day documents get undo
the key appears with no change here.

**Why now.** The surface history is two days old and has had two arcs' worth of plants thrown at
it; the drag-select is ten days old; the survey that names this as its §3 is four days old, and
its §2, §4, §9 and the first step of its §1 are closed. Everything this plan stands on was
proven this month.

**What is different from the earlier attempts.** There were none at the route. The paint arc
rejected "a receiver per undo subject" and built the question instead; this plan is the second
half of that decision.

---

## 5. What was measured

Two kinds of run. ON TODAY'S BUILD: the working trees as they stand (`9f5fe643` / `c66ad9f51b`),
with a page plant or a probe and no source change. ON THE PLAN'S EDITS: a scratch copy of both
repositories with the four units applied in order, its own build, its own runners and its own
`fg` (under `FG_TEST_RAILS=1` and a private `FG_TMP`, so no verdict or lock of the working trees
was touched). Every file named here is under `prototype/`; Appendix A.2 lists the runs.

### 5.1 Today: no key acts on a selected item, and no test presses one

- **A person's keys** (`person-keys.js`, the product page `index-sw.html`, the real clock, real
  pointer and key events). On today's build (`results/person-today.txt`): after a click that
  selects a shape on a slide, three Rights, Shift+Down, two undos, Delete, an undo, Backspace,
  an undo, a redo, an undo and, on a desktop shape, Delete and Right, every line reads
  `slide item at 200@150 | desktop item at 900@500 | page undo/redo false/false | desk undo/redo
  false/false`. Nothing moved, nothing went to the bin, no history changed, no page error.
- **The same keys under the prototype** (`plant-focus-keys.js`, a page plant that adds the keys
  with no source change; `results/person-prototype.txt`): the item moves 3 px, then 10 px down;
  Delete and Backspace send it to the bin, the page then the focus; undo and redo bring it back
  and send it again; and the desktop shape with no ring takes nothing. The plant said it acted
  six times (four nudges, two deletes). One thing a page plant cannot make: under it each nudge
  is a step of its own, so an undo takes back ONE nudge (203@160, 203@150, 202@150). A run as one
  step needs the history to keep a step open (`openRun`), which is U3's own code.
- **The whole suite under the prototype** (`run-all-headless.js --clock=virtual --verbose
  --prelude=…/plant-focus-keys.js`, dpr 1, eight shards): installed in all eight shards, 673
  tests, 0 failed, and the plant acted **0 times**. No test of the suite presses Delete,
  Backspace or an arrow on a ringed item with no caret live. The keys are new ground: nothing
  that exists changes when they arrive, and their tests are this plan's.
- **The same keys on the plan's edits** (`results/person-planned.txt`): §0.3's "after" column,
  line by line, and `page errors: none`.

### 5.2 U1: the set goes and nothing that took keys notices

- **The fourteen tests that play the keyboard's routes** (`results/u1-keyboard-tests.txt`: the
  caret's jumps by keyboard family, the history chords and their stay off the browser, a sheet's
  selection keys, its scroll-follow, its edit left open by a put-away, a sheet put away taking
  no keys, a copy and a save mid-edit, a button's label edit, the undo keys on a drawing, on a
  surface under a selected widget and while a text is edited): 14 of 14 pass on U1's tree as a
  named subset by events, and by script within U1's presuite (its `script` leg plays the suite
  that way). The command of U1's step 4 was run both ways on the final tree: 14 of 14 each
  (`results/scratch-validation.txt`).
- **The two cases the snapshot protected** pass with the suite: a Tab hop between fields
  (`SystemTest_macroViewModeTakesTypingOnlyInItsInputs`) and a sheet's key that starts a cell
  edit (`SystemTest_macroSpreadsheetEnterTabDeleteMoves`, `SystemTest_macroSpreadsheetSelection`).
- **The serialization rig** (the presuite's `serialization` leg) passes with its membership check
  reading the one world set left that a saved widget names (the stepping set).
- **An old file** (`old-file-probe.js`): a sheet saved by today's build as a widget file and
  today's world saved as a snapshot each name `"keyboardReceiver"` once
  (`results/old-file-saved-today.txt`). On U1's build both are refused, the widget file with
  `SerializationError: its object table is malformed (entry 0 records a membership of
  "keyboardReceiver", a world set this build does not have)`, the snapshot with `This world
  snapshot cannot be loaded here: … Your desktop has been left as it was.`, and no sheet is on
  the desktop after either (`results/old-file-on-the-new-build.txt`).
- **Ten tests and two scripts named the set or the methods that go** and are edited by
  `u1-tests.patch` (Appendix B.1). No claim of theirs is weakened: the claims that counted
  carets in both world sets count them among the stepping widgets; the tests that asked the
  bridge's question ask it by its new name, `_theWorldActsOnAsCommand`, under the same sanction
  marker; the rest is prose.
- Presuite on U1: green, 673 tests, every leg PASS.

### 5.3 The pictures that move, all of them inspector member lists

A class that gains or loses a member shifts the rows of an inspector open on it. Nothing else
moves in any unit. `results/moved-references-<unit>.json` holds every picture a unit adds, under
each pointer at each density, with the hash it replaces; `check-moved-references.js --unit=uN`
holds a tree to it (proven both ways on the authoring's clones: OK on each unit's own tree, 238
differences reported when unit 4's check is run on unit 3's tree).

**U1** (`Widget` loses `alignCopiedWidgetToKeyboardEventsReceiversSet`): 4 pictures in 3 tests,
16 reference files. The data hashes at dpr 1 under the mouse, first twelve characters:

| test | shot | before | after U1 | after U2 |
|---|---|---|---|---|
| `SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly` | image_2 | `4fb2b26896ea` | `a9bb9b27699c` | `4fb2b26896ea` |
| `SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly` | image_3 | `9b5feca2b2c7` | `7f465712d6db` | `9b5feca2b2c7` |
| `SystemTest_macroInspectorGreyedVerbsSayWhy` | image_1 | `c53190d98fdf` | `2a3f6595d55a` | `1dd569b4a340` |
| `SystemTest_macroInspectorShowsAValueAsCode` | image_1 | `ba27f2b3ad32` | `b317ab9a7948` | `ba27f2b3ad32` |

LOOKED at, old beside new: in the greyed-verbs picture the member list rests 10 px higher (its
chosen row, `paddingTop`, whole, the tooltip over it where it was); in the other three the only
change is the list's scroll thumb, a pixel shorter (8 or 16 pixels differ, in a box 28 px wide
at the scrollbar).

**U2** (`Widget` gains `closeAsAStep` and `_closeAsAStepNoSettle`): the same 4 pictures, 16
files. The three thumbs return to the picture they had before U1 (12 of the 16 files carry the
old hash again: the list is one member shorter, then one longer); the greyed-verbs one gets a
third picture, its list 10 px lower than before U1.

**U3**: none.

**U4** (the text class gains `_moveExtendingMyStandingSelection`, `processKeyDown` and
`actsOnKeyAsCommand`): 29 pictures in 10 tests, 116 reference files, every one an inspector open
on a text:

| test | shots that move |
|---|---|
| `SystemTest_macroAddEditSaveRenameRemoveProperty` | image_1 to image_5 |
| `SystemTest_macroDuplicatedInspectorsCloseIndependently` | image_1, image_2 |
| `SystemTest_macroInspectorCodePaneRunsAgainstItsSubject` | image_1 to image_3 |
| `SystemTest_macroInspectorRejectsDrops` | image_1 to image_3 |
| `SystemTest_macroInspectorResizingOKEvenWhenTakenApart` | image_1 to image_4 |
| `SystemTest_macroInspectorScrollbarUnplugged` | image_2 to image_4 |
| `SystemTest_macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways` | image_3 |
| `SystemTest_macroMultilineTextInputScrollsWell` | image_1, image_2 |
| `SystemTest_macroPickingUpPartsFromInspector` | image_1 to image_3 |
| `SystemTest_macroWrappingTextFieldResizesOK` | image_1 to image_3 |

All ten are in the declared churn set (`Fizzygum-tests/scripts/inspector-churn-set.json`). Every
one of the 29 was LOOKED at, old beside new, at dpr 1 under the mouse and under the finger (the
dpr 2 pictures differ in the same boxes, doubled): in each the only change is a band 119 to 178
px tall over the member list, the list standing at another scroll offset. In 21 of them the row
the test chose (`selectAll`, or `autoSizeBoxToText`) was the list's second row and is now its
first, with the top of its 40 px plate cut by the list's edge (7 px where measured) and its
label whole; in the other 8 the rows stand a few pixels or a row away. The row is whole by the
harness's own rule (`bringListItemInView` and `assertListItemInView` judge a row by its label's
box), which is filed (§11 item 6), not changed here.

### 5.4 Each rule, planted away, fails the claim that holds it

A plant is a page prelude that removes ONE rule of a unit on the unit's own build. `run-plants.js
--unit=uN` plays the unit's new test bare (the control) and under each plant; the control passes
and every plant fails the test, at the claim shown (`results/plants-uN.txt`, one line a run).

**U2**, `SystemTest_macroUndoPutsBackAWidgetAPersonDeleted`, 7 plants:

| plant | the rule it removes | the first claim that fails |
|---|---|---|
| `u2-bar-close-is-no-step` | a window bar close button ends in a program close | (4) the window on the page closed by its menu's Close, by its content's Delete and by its bar's button: each time it rests in the bin with the page the focus, and Cmd+Z puts it back in its box in front of all |
| `u2-close-is-no-step` | a person's close is a program's close, as before the unit: no step, the focus where it was | (1) Delete, from A's own menu, sends A to the bin and leaves B; the page is the focus and what an undo acts on |
| `u2-desktop-keeps-windows` | the desktop keeps steps of the windows standing on it | (5) a window standing on the desktop, closed by its menu, rests in the bin and is no step of the desktop, which is not the focus |
| `u2-no-focus-to-the-surface` | the surface that takes a widget off does not become the focus | (4) the window on the page closed by its menu's Close, by its content's Delete and by its bar's button: each time it rests in the bin with the page the focus, and Cmd+Z puts it back in its box in front of all |
| `u2-program-close-is-a-step` | a program close records a step, as a person close does | (5) a program's close of B sends it to the bin and records no step: the page's step to redo stands |
| `u2-removed-step-acts-as-made` | a removed step is taken back and again as a made one is | (1) Cmd+Z puts A back behind B, in the box and with the record it had; B never left |
| `u2-transient-popup-is-a-step` | a pop-up still mid-gesture is kept as a step | (6) the desktop's menu, mid-gesture, closed as a person's close, is destroyed and is no step: the desktop's step to redo stands |

**U3**, `SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem`, 13 plants:

| plant | the rule it removes | the first claim that fails |
|---|---|---|
| `u3-a-run-joins-any-widget` | a nudge joins the run still open, whatever widget it is of | (3) a click selects B; three runs are three steps, each taken back alone |
| `u3-a-turned-item-moves-along-its-own-axes` | an arrow moves a turned item along the item's own turned axes, not the surface's | the picture `image_1` |
| `u3-acts-on-the-focus-without-the-ring` | the keys act on the editor focus, ringed or not | (6) a shape on the desktop is the focus but wears no ring; the keys are no command and it stays |
| `u3-acts-where-no-step-is-kept` | the keys act on the ringed widget, whatever it stands on | (4) with the page itself in the ring, Backspace, Delete and an arrow are no command and do nothing: the window stands, A stands where it was |
| `u3-acts-with-cmd-or-alt-held` | Ctrl, Alt and Meta do not keep an item verb off | (6) with Cmd or Alt held the keys are no command and B, in the ring, stays |
| `u3-an-undo-leaves-the-run-open` | an undo does not close the run still open | (3) a click selects B; three runs are three steps, each taken back alone |
| `u3-another-step-leaves-the-run-open` | a step recorded does not close the run still open | (3) a nudge after an undo, a drag by the hand and a nudge after the drag are three steps, each taken back alone |
| `u3-arrows-always-kept-off-the-browser` | an arrow is always a command of the world | (4) with the page itself in the ring, Backspace, Delete and an arrow are no command and do nothing: the window stands, A stands where it was |
| `u3-each-nudge-its-own-step` | a nudge never joins a run: each is a step | (2) one Cmd+Z takes the whole run back, the next B's making; the two redos bring B back and then to where the run left it |
| `u3-item-keys-left-to-the-browser` | a key the world acts on an item for is no command: the browser default stays on it | (1) each arrow is a command of the world, kept off the browser |
| `u3-no-delete-key` | Delete and Backspace are no verb of the world (today's behaviour) | (4) Backspace, with B in the ring, is a command of the world and sends B to the bin: a step of the page, which is the focus and what an undo acts on |
| `u3-no-nudge` | the arrows are no verb of the world (today's behaviour) | (1) each arrow is a command of the world, kept off the browser |
| `u3-shift-is-one-pixel` | a nudge with Shift held reaches one pixel | (1) each arrow moves B one pixel its way, ten with Shift held |

**U4**, `SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection`, 8 plants:

| plant | the rule it removes | the first claim that fails |
|---|---|---|
| `u4-a-standing-selection-takes-no-key` | a text takes no key (today's behaviour): the selection a drag left is not extended | (2) Shift+Right twice extends the selection by two characters, from the end the drag left |
| `u4-a-word-right-lands-on-the-next-words-start` | the one landing table sends a Mac's word jump right to the next word's start | (3) Shift+Option+Right takes the moving end to the end of 'Second' |
| `u4-reads-the-keys-as-a-mac-always` | a standing selection's keys are read by a Mac's chords whatever the person's keyboard family | (7) on a PC's keyboard Shift+Ctrl+Right and Shift+Ctrl+End are commands, and a Mac's Shift+Cmd+Down is none |
| `u4-selection-keys-left-to-the-browser` | the keys a standing selection takes are not said to be commands: the browser's default stays on them | (1) Shift with a movement key is a command then, on a Mac's keyboard: the arrows, Home and End, Option+arrow, Cmd+arrow |
| `u4-takes-keys-holding-no-selection` | a text the hand still names takes the keys though it holds no selection any more | (8) a click on P ends the selection; P is the focus, with no caret, the text the hand still names until a press elsewhere, and Shift+Right is no command |
| `u4-takes-movement-keys-without-shift` | a standing selection takes a movement key with no Shift held too | (1) and no other key is: a movement key with no Shift, typing, Backspace, Enter, a PC's chord, Cmd+A |
| `u4-the-end-the-drag-began-at-moves` | the keys keep the two marks in order, so the selection cannot cross the end the drag began at | (2) Shift+Left seventeen times takes the moving end back past the end the drag began at, which stays: 'ec' is selected, from slot 3 back to slot 1 |
| `u4-up-and-down-go-by-the-other-ends-column` | an Up or a Down lands under the column of the end the drag began at, not the moving end's | (4) Shift+Down takes it to the line below, under where it stood: the end of the shorter second line, the text's end; no caret, nothing scrolled, the window where it was |

Three plants PASSED while the plan was proven, and each changed the plan (a plant that passes
means a claim nobody holds, or code that does nothing):
- *a redo closes the open run* removed: passed. A redo only follows an undo, which closed the run
  already. The line was deleted (§10 item 6).
- *a nudge moves the widget, not its figure*: passes
  (`plants-set-aside/passes-u3-a-turned-widget-moved-itself-not-its-figure.js`, kept as the
  record). For an island with one content the two are one act. The claim a plant can fail is the
  axes one (`u3-a-turned-item-moves-along-its-own-axes`), and that is the claim the test makes.
- *the text also asks the hand whether it still names it*: with that third condition in the
  source, a plant removing it passed the whole test. The text's own marks say it
  (`currentlySelecting`); the condition was deleted, and the plant that asks the hand INSTEAD of
  the marks (`u4-takes-keys-holding-no-selection`) fails, at the claim made for it (§10 item 11).

### 5.5 The three new tests, on every axis a leg plays

Each plays by events and by script (26, 20 and 21 value claims in U4's, U2's and U3's; 1, 2 and
2 pictures). On the final scratch tree (`results/new-tests-axes.txt`, 24 runs, 24 `TEST PASSED`,
no failure image):

| | dpr 1 mouse | dpr 2 | finger | finger dpr 2 | script | script finger | `--speed=normal` | WebKit dpr 2 finger |
|---|---|---|---|---|---|---|---|---|
| `…UndoPutsBackAWidgetAPersonDeleted` | pass | pass | pass | pass | pass | pass | pass | pass |
| `…DeleteAndArrowKeysActOnTheSelectedItem` | pass | pass | pass | pass | pass | pass | pass | pass |
| `…ShiftAndAMovementKeyExtendAStandingSelection` | pass | pass | pass | pass | pass | pass | pass | pass |

- **Follower** (`run-sequence-headless.js <new> SystemTest_macroAnalogClockInspectEdit`, mouse
  and finger): six runs pass, zero `WORLD_INVENTORY_` lines. Each test leaves the world as it
  found it.
- **On today's behaviour** each fails, by the plants that ARE today's behaviour for its subject:
  `u2-close-is-no-step` (a person's close records nothing), `u3-no-delete-key` and `u3-no-nudge`
  (the keys are no verb), `u4-a-standing-selection-takes-no-key`. So each test sees the change
  it was written for, not only its absence planted piecemeal.
- The references' data hashes are in Appendix C. U4's one picture has the same hash under the
  mouse and the finger at each density (the picture holds no pointer-sized thing).

### 5.6 The landing table: every verb the suite plays, and each row held by a test

`CaretWdgt.slotAMoveLandsOn` replaces eleven inline landings of the caret's moves and four of its
delete chords, so the question is whether a row could be wrong unnoticed.
- **Census** (`census-u4-landings.js` over the whole suite, six shards, 676 tests, 0 failed;
  `results/census-landings.txt`, 84 lines of (asker, verb, test)): a caret's move lands through
  all eleven verbs somewhere in the suite (`goRight` in 18 tests, `goLeft` in 13, `goDown` and
  `goEnd` in 9, `goUp` in 5, `goHome` in 4, the five others in one each), a delete chord through
  its four (`goHome`, `goWordStart`, `goWordEnd`, `goNextWordStart`, two tests each), and a
  standing selection's key through all eleven (the new test).
- **A plant per row** (`landing-bites.js`: "a move of this verb lands where it began", for one
  verb at a time, played on a test of the census that is NOT the new one;
  `results/landing-bites.txt`): 15 runs, the eleven verbs by a caret's move and the four by a
  delete chord. Every plant applied and every test failed. No row of the table is unheld, and
  the caret's own tests, not this plan's, are what hold it.

### 5.7 The gates, the presuites, the gauntlet

- **Static gates**: the build's gates pass on each unit with the two ceilings moved as §6.2 row
  10 says and no other number touched. Three shapes were refused by a gate on the way and are in
  §10 (items 2 and 9) with the rule that refused each.
- **A presuite per unit** on the scratch copy, each green with every leg PASS (static, dpr1,
  script, apps, parts, menusweep, pinsweep, graph, paint, refs, census, serialization,
  fracplane): U1 673 tests (6m13s), U2 674 (6m28s), U3 675 (6m23s), U4 676 (7m21s).
- **The gauntlet** on the final scratch tree: `GAUNTLET EXIT=0 OK`, 34 of 34 legs PASS,
  no leg `FAIL(passed-alone)` and none INVALID, total 64m18s (the line is in
  `results/scratch-validation.txt`). Nineteen replays of the suite played 676 tests with 0 failed
  (dpr 1, dpr 2, WebKit, the paint audit, the seven audits, and each of those by script); the
  finger leg played 657 (the nineteen tests declared mouse-only are passed over) with 0 failed.
- **The four gauntlet-only audits by name** on the 36 tests this arc touches
  (`results/touched-tests.txt`), as U5's step 1 runs them: each exit 0 over 36 test
  buckets: island truth (707 kept buffers and 64 whole repaints compared with a fresh raster),
  tier naming (0 leaks), notification settle (every callback settle-neutral), the end-of-cycle
  capstone (zero careless pushes). Their lines are in `results/scratch-validation.txt`.
- **The patches reproduce the scratch copy.** Each unit's patches were applied, with `git apply`
  from each repository's root, to fresh clones at `9f5fe643` / `c66ad9f51b`, unit after unit;
  after each unit the Fizzygum tree is the same git tree as the authoring's commit of that unit,
  and the tests repository differs from it in no path but the reference pictures (which a patch
  does not carry: the units capture them). `git status --short` after each apply gave the counts
  §7 states.
- **What two late edits were NOT separately run on**: a comment in `BrowserInputBridge.coffee`
  (U1) and the `provenance` path of the three new tests were corrected after the units'
  presuites. They are in the patches and in the tree the gauntlet ran on.

---

## 6. Decisions

### 6.1 The owner's rulings (2026-12-26). Settled: do not re-ask.

| # | question | ruling | what it means for a person |
|---|---|---|---|
| R1 | Do Delete and Backspace remove the selected item? | Yes, to the bin, and Undo puts it back. | A shape selected on a slide goes with one key and returns with Cmd+Z. |
| R2 | On which widget do the keys act? | Only on an item wearing the ring. And a selection standing in a text with no caret takes Shift with a movement key (U4). | No key ever acts on something not visibly selected. A selection in a read-only text extends from the keyboard, as on a web page. |
| R3 | What do the arrows do? | Nudge the selected item 1 px, 10 px with Shift. A run of nudges on one item is one Undo step. | Fine placement from the keyboard; one Cmd+Z undoes the whole run. |
| R4 | Delete on an item of a document? | Nothing, until documents have undo. Filed under the documents' undo. | A paragraph or a picture in a document's flow is not removed by a key. Its menu's Delete works as today. |
| R5 | Arrows on an item of a document? | Nothing. | A layout places those items; there is no position to nudge. |
| R6 | Which closes are steps? | The menu's Delete and Close. A top-level window closed on the desktop is not undoable. A program's `close()` records nothing. | Cmd+Z brings back what a person deleted from a surface; closing an app window is not an edit. |
| R7 | Where does the focus go after a delete? | To the surface the item stood on. | The next Cmd+Z acts where the delete happened. |
| R8 | Files saved before, holding a spreadsheet? | Refused; no shim. | Such a file does not open after this arc; the refusal says why and the desktop is untouched. |

### 6.2 What this plan chose under those rulings

Each row is a choice the rulings did not spell out. The owner reads this table before the session
starts; the start prompt treats it as settled. Each has the evidence that would change it.

| # | choice | why | what a person sees | the other way |
|---|---|---|---|---|
| 1 | R6 reaches every close a person's GESTURE makes where a surface keeps steps: also the bar's close button of a window nested on a surface (with its save-or-ask close), a script window's close, and an inspector's children list's Remove. | One verb for a person's close; a rule with a list of gestures it skips is a second rule. | A nested window closed by its button comes back with Cmd+Z. | Leave those four a program's close: to the bin, no step. Then the same window closes undoably from its menu and not from its button. |
| 2 | The keys act on anything ringed whose surface keeps steps: so also a plain panel or a kept mark selected on the DESKTOP. | R2 says "the ring"; the desktop is a surface that keeps steps. | A panel selected on the desktop nudges and deletes by key, and Cmd+Z takes it back. | Limit the keys to a Maker's page: one more condition, and the desktop's own undo already takes such a step. |
| 3 | Never on a window's content, nor on a page ringed with nothing selected on it. | Their surface keeps no step of them (`keepsStepsOf`: a top-level window is excluded; a page is its window's content). | Delete with a slide's page "selected" does nothing: the window does not vanish. | None proposed. |
| 4 | With Ctrl, Alt or Cmd held, Delete, Backspace and the arrows do nothing. | Those are other chords (word delete, the browser's back, a window manager's). | Cmd+Backspace removes nothing. | None proposed. |
| 5 | A turned item moves along the SURFACE's axes: Right is right on the page. | The nudge is the surface's verb, in its plane. | A shape turned 30° moves straight right, not along its tilt. | Along the item's own axes (planted, fails the test: `u3-a-turned-item-moves-along-its-own-axes`). |
| 6 | The spreadsheet reads the world's arrow table; its own goes. | One table of what an arrow means as a direction. | Nothing. | Keep two tables. |
| 7 | U4 leaves out, each filed: column memory across consecutive Shift+Up/Down, scroll-follow of the moving end, Cmd+A. | Each needs state the caret keeps and a caret-less text has no home for yet. | Shift+Down twice goes by the moving end's column each time; a selection extended past the pane's edge is not scrolled to. | Build them now: a second unit's worth, none asked for. |
| 8 | U4 moves 29 inspector pictures in 10 tests (116 reference files), U1 and U2 four pictures of three tests each (16 files each). | A class that gains or loses a method shifts an inspector's member list; all ten tests are in the declared churn set (`scripts/inspector-churn-set.json`). In 21 of U4's 29 the chosen row now rests at the list's top edge, its 40 px plate cut at the top (by 7 px where measured), its label whole (the rule `assertListItemInView` holds). | Nothing in the product. | Keep the three members off the text class: there is no other home for what the text itself answers. |
| 9 | The demo menu's "Close icon" standing in a container that is no window, and the experimental `PointerWdgt` family's own closes, stay a program's close. | Reached only from the demo menu; no test plays them. | A panel closed by a demo close icon dropped into it is not a step. | Move `CloseIconButtonWdgt.actOnClick`'s else branch to `closeAsAStep` (one line) when a product surface uses it. Ledger line, §11. |
| 10 | Two method-count ceilings move, each with its dated note beside the number: `WorldWdgt` 163 → 164 (U1) → 165 (U3); `Widget` 422 → 421 (U1) → 423 (U2). | The ceilings track the count exactly; the classes gain `keyIsACommand`, `_itemTakingKeys`, `arrowDirectionOf`, `closeAsAStep`, `_closeAsAStepNoSettle` and lose the copy hook and `processKeyDownAsFocusVerb`. | Nothing. | None: a budget follows the shape (the gates' own rule, `lint-and-static-checks.md` §3b). |

---

## 7. The units

One unit is one commit in each repository it touches. U1, U2, U3 and U4 each close on a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite`; U5, docs only, on the arc's one green
`fg gauntlet`. The start prompt grants each commit on that green gate, and no push. The order is
U0, U1, U2, U3, U4, U5. U2 does not need U1 and could stand alone; U3 needs both; U4 needs U1.

Where a step gives a path that starts with `Fizzygum/` or `Fizzygum-tests/`, it is relative to the
workspace root, `/Users/davidedellacasa/code/Fizzygum-all`. `PLAN` stands for
`Fizzygum/docs/plans/keys-to-the-focus` (write the path out in a command: a shell variable does
not outlive one).

**If a patch does not apply** (`git apply --check` fails: the tree moved since `9f5fe643` /
`c66ad9f51b`): do not force it. Read Appendix B, which says for each file what changes and gives
the new code, re-read each method it names in the tree you have, and make the same change by
hand. Then diff your result against the patch's intent hunk by hunk.

**The dated notes.** Four notes in the patches carry the date `2026-12-26`, the day this plan was
written to run: in `Fizzygum/buildSystem/check-complexity-ratchets.js`, U1's two (Widget 422 →
421, WorldWdgt 163 → 164), U2's one (Widget 421 → 423) and U3's one (WorldWdgt 164 → 165). If you
commit a unit on another day, write that day in its notes.

**A command's working directory.** A step that says "from `Fizzygum-tests`" means: change to
`/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests` in the same command. Give `--prelude=`
an absolute path, written out.

**A unit's pictures.** Three kinds of step name pictures, and each has its check:
- a NEW test's references are captured with
  `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with
  `--pointer=finger`; each ends `DONE — references captured + verified`;
- an inspector test whose member list moved is recaptured with
  `node scripts/recapture.js --dprs=1,2 <names>`, then the same with `--pointer=finger` after
  `--dprs=1,2`, each in the background with a log (each recaptures, then plays the whole suite at
  both densities as its gate: about 12 minutes); each must end
  `VERDICT: ✅ RECAPTURE COMPLETE — the full suite is GREEN at every recaptured density`.
  **If a gate names any other failing test, stop: that is a picture this plan did not measure
  moving (§0.5 step 5). Capture nothing more and report it.**
- then, from the workspace root,
  `node Fizzygum/docs/plans/keys-to-the-focus/prototype/check-moved-references.js --unit=uN`
  holds what moved to the plan's measurement: expect its last line to begin `OK — `. A capture
  also rewrites the `.js` record of a test's other shots, pixels and names unchanged: commit
  those as they come.

**A unit's plants.** U2, U3 and U4 each prove their rules on the tree you built: from the
workspace root, `node Fizzygum/docs/plans/keys-to-the-focus/prototype/run-plants.js --unit=uN`
plays the unit's new test bare, then under each plant that removes one rule. Expect its last line
`OK -- the control passes; every plant applied and failed the test`, and its lines the same as
`prototype/results/plants-uN.txt`, each plant with the first claim it fails.
A plant that leaves the test PASSING means its rule is not in your tree, or is held by nothing:
stop and report.

### U0. See today's keys (no commit)

The two probes run from the plan's folder as it stands: each finds the tests repository beside
the `Fizzygum` folder above it and loads its Puppeteer from there. Run them from the workspace
root.

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`: the build must read FRESH. If it reads
   STALE, `fg build` first (U1's step 3 has the command).
2. `node Fizzygum/docs/plans/keys-to-the-focus/prototype/person-keys.js`. Expect the lines of
   `PLAN/prototype/results/person-today.txt`: after every key the line reads
   `slide item at 200@150 | desktop item at 900@500 | page undo/redo false/false | desk undo/redo
   false/false` (then the focus and the ring, which a click moves): no key did anything. This is
   §0.3's "today" column.
3. `node Fizzygum/docs/plans/keys-to-the-focus/prototype/old-file-probe.js --save=/tmp/keys-old-sheet.json`.
   Expect the lines of `PLAN/prototype/results/old-file-saved-today.txt`:
   `the world keeps a set of key receivers: true`, and both files naming `"keyboardReceiver"`
   once. Keep the file: U1 opens it.

### U1. A key goes to one taker

Both repositories. One commit each: the route, the removal of the set and the tests that named
the set cannot land apart (the serialization rig fails between them).

1. From the Fizzygum repository root: `git apply --check` then `git apply`, for each of
   `docs/plans/keys-to-the-focus/patches/u1-src.patch`, `u1-buildSystem.patch` and
   `u1-docs.patch`. From the Fizzygum-tests root: the same for
   `../Fizzygum/docs/plans/keys-to-the-focus/patches/u1-tests.patch`. `git apply` prints nothing
   when it succeeds, and nothing when it is run from another directory than the repository's
   root and skips every path: so read `git status --short` in each repository after it. Fizzygum
   shows 14 modified files (8 of `u1-src.patch`, 1 of `u1-buildSystem.patch`, 5 of
   `u1-docs.patch`); Fizzygum-tests shows 19 modified files (2 under `scripts/`, 17 files of 10
   tests).
2. Read what you applied against Appendix B.1. Then confirm the set is gone:
   `git -C Fizzygum grep -nE 'keyboardEventsReceivers|keyboardReceiver|alignCopiedWidgetToKeyboardEventsReceiversSet|_aKeyboardReceiverActsOnAsCommand|processKeyUp' -- src buildSystem docs/architecture`
   prints exactly ONE line, the dated note of `buildSystem/check-complexity-ratchets.js` that
   says the copy hook went; and
   `git -C Fizzygum-tests grep -lE 'keyboardEventsReceivers|keyboardReceiver|receiverAndStepperTravel' -- scripts Automator-and-test-harness-src tests ':(exclude,glob)tests/*/automation-assets/**'`
   prints nothing.
3. Build: `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` (in
   the background; about a minute). Expect `BUILD OK` and `0 violations` at the log's end. A
   finding from a gate means a patch did not land as written: go back to step 2, do not adjust a
   number.
4. The keyboard's tests, alone (~20 s). From `Fizzygum-tests`:
   `node scripts/run-all-headless.js --tests=$(paste -sd, ../Fizzygum/docs/plans/keys-to-the-focus/prototype/results/u1-keyboard-tests.txt)`,
   then the same with `--drive=script`. Expect `tests: 14  |  failed: 0` on both.
5. The old file. From the workspace root:
   `node Fizzygum/docs/plans/keys-to-the-focus/prototype/old-file-probe.js --load=/tmp/keys-old-sheet.json`. Expect
   `the world keeps a set of key receivers: false`, and both loads `REFUSED`, each saying
   `records a membership of "keyboardReceiver", a world set this build does not have`, and
   `sheets on the desktop after both: 0` (as `PLAN/prototype/results/old-file-on-the-new-build.txt`).
6. The four inspector pictures that move (§5.3): recapture
   `SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly SystemTest_macroInspectorGreyedVerbsSayWhy SystemTest_macroInspectorShowsAValueAsCode`
   on both pointers ("A unit's pictures", above), then `check-moved-references.js --unit=u1`
   (16 pictures replaced). LOOK at the dpr 1 mouse picture of each of the four beside §5.3: the
   greyed-verbs one's member list a few pixels away, the other three's scroll thumb a pixel
   shorter, nothing else.
7. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
   background. Expect `PRESUITE EXIT=0 OK` in `/tmp/fg-presuite.verdict`.
8. Commit both repositories. Suggested messages:

    ```
    A key goes to one taker: the caret, else the focus, else the world

    WorldWdgt.pressKey hands a key to the live caret and to no one else;
    with none, to the editor focus where it takes keys (a spreadsheet),
    and only a key the focus leaves is read as a verb of the world's own.
    The set of keyboard receivers goes, with its marker in a saved file,
    its copy hook, its line in every widget's death and the snapshot that
    kept a caret built for a key from hearing it. WorldWdgt.keyIsACommand
    is the one question the browser bridge asks, in the key's own order.
    A file saved before with a spreadsheet in it is refused (owner ruling).

    Unit U1 of docs/plans/keys-to-the-focus/keys-to-the-focus-plan.md.
    ```

    ```
    Tests: a key goes to one taker

    The serialization rig and ten tests no longer name the set of keyboard
    receivers; four inspector pictures follow Widget's shorter member list.

    Unit U1 of the keys-to-the-focus plan (Fizzygum).
    ```

### U2. Undo takes back a delete

Both repositories.

1. Apply `u2-src.patch`, `u2-buildSystem.patch`, `u2-docs.patch` from the Fizzygum root and
   `u2-tests.patch` from the Fizzygum-tests root, each after its `--check`. `git status --short`:
   Fizzygum shows 17 modified files (9, 1 and 7); Fizzygum-tests shows one untracked directory,
   `tests/SystemTest_macroUndoPutsBackAWidgetAPersonDeleted/` (two files).
2. Read against Appendix B.2. Then:
   `git -C Fizzygum grep -nE '"(Close|Delete)", @, "close"|_canBeRedone|step\.made|made: (true|false)' -- src`
   prints nothing, and
   `git -C Fizzygum grep -nE 'closeAsAStep|_closeAsAStepNoSettle' -- ':(glob)src/**/*.coffee' | grep -vcE ':[0-9]+:\s*#'`
   prints 12 (the two definitions, the public one's call of the private one, and nine callers:
   Appendix B.2 names them).
3. Build, as U1's step 3.
4. The new test. From `Fizzygum-tests`:
   `node scripts/run-macro-test-headless.js SystemTest_macroUndoPutsBackAWidgetAPersonDeleted`,
   then with `--pointer=finger`. Expect on both: every claim PASS, and two FAILs, "no
   screenshots like this one", for the two pictures it has no reference of. Capture them on both
   pointers ("A unit's pictures"). The eight data hashes are Appendix C's; one that differs is a
   finding. LOOK at both dpr 1 pictures (Appendix C says what each must show).
5. The plants: `run-plants.js --unit=u2` ("A unit's plants"): seven plants, seven failures.
6. The follower. From `Fizzygum-tests`:
   `node scripts/run-sequence-headless.js SystemTest_macroUndoPutsBackAWidgetAPersonDeleted SystemTest_macroAnalogClockInspectEdit`,
   then with `--pointer=finger` first. Both pass, and neither log holds a `WORLD_INVENTORY_` line.
7. The inspector pictures (§5.3): recapture the same three tests as U1's step 6, on both
   pointers; `check-moved-references.js --unit=u2` (24 pictures added, 16 of them replacing one).
   LOOK: three of the four are back to the picture they had before U1.
8. `fg presuite`, as U1's step 7. Then commit both. Suggested messages:

    ```
    Undo takes back a delete

    A surface's history keeps a third kind of step, a widget removed:
    its undo puts the widget back as the surface kept it, its redo sends
    it to the bin again (PanelWdgt._takeOffNoSettle and _putBackOnNoSettle,
    the two acts a made step already ran, each written once). A person's
    close is Widget.closeAsAStep: the menu's Delete and Close, a window's
    bar, a script window's close and an inspector's Remove call it, and it
    is a step where the surface keeps steps (PanelWdgt.keepsStepsOf), the
    surface then the focus. A program's close records nothing, as before.

    Unit U2 of docs/plans/keys-to-the-focus/keys-to-the-focus-plan.md.
    ```

    ```
    Tests: undo takes back a delete

    SystemTest_macroUndoPutsBackAWidgetAPersonDeleted; four inspector
    pictures follow Widget's member list.

    Unit U2 of the keys-to-the-focus plan (Fizzygum).
    ```

### U3. Delete, Backspace and the arrows act on the selected item

Both repositories.

1. Apply `u3-src.patch`, `u3-buildSystem.patch`, `u3-docs.patch` (Fizzygum root) and
   `u3-tests.patch` (Fizzygum-tests root). `git status --short`: Fizzygum 11 modified files (5,
   1 and 5); Fizzygum-tests 7 modified files and the untracked directory
   `tests/SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem/`.
2. Read against Appendix B.3. Then
   `git -C Fizzygum grep -nE 'processKeyDownAsFocusVerb|arrowMoves' -- src docs/architecture`
   prints nothing (two dated notes of `buildSystem/check-complexity-ratchets.js` name the first:
   they are history and stay), and
   `git -C Fizzygum-tests grep -lE 'processKeyDownAsFocusVerb|arrowMoves' -- scripts Automator-and-test-harness-src tests ':(exclude,glob)tests/*/automation-assets/**'`
   prints nothing.
3. Build.
4. A person's keys, on the edits. From the workspace root:
   `node Fizzygum/docs/plans/keys-to-the-focus/prototype/person-keys.js`. Expect the lines of
   `PLAN/prototype/results/person-planned.txt`: §0.3's "after" column, and `page errors: none`.
5. The new test, `SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem`: run, capture on both
   pointers, compare the eight hashes with Appendix C, LOOK (as U2's step 4).
6. The plants: `run-plants.js --unit=u3`: thirteen plants, thirteen failures.
7. The follower, on both pointers (as U2's step 6, with this test's name).
8. No inspector picture moves in this unit (`check-moved-references.js --unit=u3`: 8 pictures
   added, the new test's, none replaced).
9. `fg presuite`. Commit both. Suggested messages:

    ```
    Delete, Backspace and the arrows act on the selected item

    With no caret live and a key the focus leaves, the world reads two
    more verbs (WorldWdgt.focusVerbForKey): "delete" for Delete and
    Backspace, "nudge" for an arrow, on the widget wearing the ring where
    its surface keeps steps (_itemTakingKeys), with none of Ctrl, Alt or
    Cmd held. Delete is the person's close; a nudge is the surface's
    PanelWdgt.nudgeAsAStep, one pixel, ten with Shift, and a run of them
    on one widget is one step (SurfaceHistory.openRun). The acts stand in
    pressKey. The spreadsheet reads the world's one arrow table.

    Unit U3 of docs/plans/keys-to-the-focus/keys-to-the-focus-plan.md.
    ```

    ```
    Tests: Delete, Backspace and the arrows act on the selected item

    SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem; the tests that
    named the world's old key method name pressKey.

    Unit U3 of the keys-to-the-focus plan (Fizzygum).
    ```

### U4. Shift and a movement key extend a standing selection

Both repositories. No gate number moves in this unit.

1. Apply `u4-src.patch` and `u4-docs.patch` (Fizzygum root) and `u4-tests.patch` (Fizzygum-tests
   root). `git status --short`: Fizzygum 6 modified files (4 of `u4-src.patch`, 2 of
   `u4-docs.patch`); Fizzygum-tests 3 modified files and the untracked directory `tests/SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection/`.
2. Read against Appendix B.4. Then
   `git -C Fizzygum grep -cE 'CaretWdgt\.slotAMoveLandsOn' -- src/basic-widgets/CaretWdgt.coffee src/basic-widgets/StringWdgt.coffee`
   prints `src/basic-widgets/CaretWdgt.coffee:14` and `src/basic-widgets/StringWdgt.coffee:3`, and
   `git -C Fizzygum grep -nE '^  actsOnKeyAsCommand: ' -- src` prints three definitions
   (`CaretWdgt`, `StringWdgt`, `SimpleSpreadsheetWdgt`), each
   `(key, code, shiftKey, ctrlKey, altKey, metaKey) ->`.
3. Build.
4. The new test, `SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection`: run, capture on
   both pointers, compare the four hashes with Appendix C, LOOK.
5. The plants: `run-plants.js --unit=u4`: eight plants, eight failures.
6. The follower, on both pointers.
7. The inspector pictures (§5.3): ten tests, 29 pictures. Recapture, on both pointers,
   `SystemTest_macroAddEditSaveRenameRemoveProperty SystemTest_macroInspectorCodePaneRunsAgainstItsSubject SystemTest_macroInspectorResizingOKEvenWhenTakenApart SystemTest_macroPickingUpPartsFromInspector SystemTest_macroInspectorScrollbarUnplugged SystemTest_macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways SystemTest_macroDuplicatedInspectorsCloseIndependently SystemTest_macroInspectorRejectsDrops SystemTest_macroMultilineTextInputScrollsWell SystemTest_macroWrappingTextFieldResizesOK`
   then `check-moved-references.js --unit=u4` (120 pictures added, 116 of them replacing one:
   the four others are the new test's). LOOK at the dpr 1 mouse
   picture of each of the 29 beside §5.3: the text's member list a row or a few pixels away, in
   21 of them the chosen row now the list's first, and nothing else. These ten are in
   `scripts/inspector-churn-set.json`; `fg recapture-inspector` would recapture all of that set,
   which this unit does not need: name the ten.
8. `fg presuite`. Commit both. Suggested messages:

    ```
    Shift and a movement key extend a selection standing with no caret

    A text that is the editor focus and holds a selection with no caret
    (a drag's, where it takes no typing) takes Shift with a key the caret
    reads as a movement: its moving end goes where a caret's move of that
    verb lands, the end the drag began at stays (StringWdgt.processKeyDown,
    actsOnKeyAsCommand). Where a movement lands is said once, in
    CaretWdgt.slotAMoveLandsOn, which the caret's eleven moves and four
    delete chords read too. actsOnKeyAsCommand takes Shift everywhere.

    Unit U4 of docs/plans/keys-to-the-focus/keys-to-the-focus-plan.md.
    ```

    ```
    Tests: Shift and a movement key extend a standing selection

    SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection; ten
    inspector tests follow the text class's three new members.

    Unit U4 of the keys-to-the-focus plan (Fizzygum).
    ```

### U5. The audits, the ledger, the gauntlet, the close

Fizzygum only, and docs only: after this unit's gauntlet NOTHING under `src/`, `buildSystem/`,
the tests or the harness may change. If something there must, the gauntlet is owed again.

1. The four gauntlet-only audits, by name, on the tests this arc touched
   (`PLAN/prototype/results/touched-tests.txt`, one name a line), from `Fizzygum-tests`, one at
   a time. The list is one comma-separated word, built in the same command:
   `L="$(paste -sd, ../Fizzygum/docs/plans/keys-to-the-focus/prototype/results/touched-tests.txt)"; node scripts/island-truth-gate.js --tests=$L`,
   then the same with `node scripts/tier-naming-audit/tier-naming-gate.js`,
   `node scripts/notification-settle-audit/settle-gate.js` and
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exit 0 (MEASURED on the scratch copy,
   §5.7); exit 2 means it measured nothing. They are run here so that a fault of theirs is met
   before the 50-minute run, not in it.
2. `docs/BACKLOG.md`, by `docs/README.md`'s filing rules 2 and 5 (read them):
   - This plan's own section (`### \`plans/keys-to-the-focus/keys-to-the-focus-plan.md\` — …`)
     leaves the index: its one item, and the survey's §3 item under
     `### plans/unification-survey-plan.md`, move VERBATIM into a new section of this plan,
     placed just before "## 12. References" and titled
     `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`, each as `- [x]` beside how it
     closed (the commits of the units that did), the §3 item naming the section it was filed
     under. The same ledger takes §11's "noted, not queued" line.
   - Under `### plans/unification-survey-plan.md`: the status paragraph counts §3 done ("§9, §4,
     §2 and §3 are done", and drop "§3 has its plan, which also takes §1's delete"); the §1 line
     is replaced by §11's item 8.
   - `### Undo in the other apps 2026-12-12`: its one line is replaced by §11's item 7.
   - §11's new section with its five lines, and its item 6 under `### One line each`.
   - Leave every other line of BACKLOG.md as it is.
3. `docs/plans/unification-survey-plan.md`: §3's STATUS paragraph says DONE, with the date and
   the path this plan has once archived,
   `docs/archive/keys-to-the-focus/keys-to-the-focus-plan.md` (see how §4's and §9's STATUS
   read), and what it left: the clipboard, and the keys of §11. §1's STATUS says a delete is a
   step now, by this plan, and that a move between surfaces, a container that places its
   children and step 3 stay open. The header's STATUS paragraph counts §3 among the done; §19's
   item 3 says it is done.
4. `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: expect one line
   beginning `OK — `.
5. ONE `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in
   the background (~50 min). Kill the legacy screensaver first if `fg status` names it. Expect
   `GAUNTLET EXIT=0 OK` in `/tmp/fg-gauntlet.verdict`, every leg PASS. A leg that fails names
   itself; run that leg alone to place the fault.
6. The close, which the workspace's `.claude/skills/close-arc/SKILL.md` describes; read it, and
   where it differs from this step, this step stands (the run is unattended):
   - `git mv docs/plans/keys-to-the-focus docs/archive/keys-to-the-focus`; the status stamp at
     the top of this file (CLOSED, the date, each unit's commits in each repository, the
     gauntlet's verdict line); the `docs/archive/INDEX.md` line, shaped as its neighbours; an
     "As built" section of what this plan did not foresee, before the ledger.
   - The pointers to this plan's old path, outside the plan's own directory:
     `grep -rn 'plans/keys-to-the-focus' Fizzygum/docs Fizzygum/src Fizzygum/buildSystem Fizzygum-tests/tests Fizzygum-tests/scripts Fizzygum-tests/Automator-and-test-harness-src | grep -v 'archive/keys-to-the-focus/' | grep -v automation-assets`
     prints the BACKLOG lines step 2 added that name this plan: point each at the archive path,
     and any other doc line it prints. The three new tests' `provenance` names the archive path
     from the start and the ratchets' notes name the plan by its name, so no test and no gate is
     edited here.
   - The memory note: the session's memory directory holds `keys-to-the-focus-arc.md` and its
     line in `MEMORY.md`. Update both: the arc is DONE, the commits, what it learnt that a later
     session would otherwise learn again.
   - `fg doc-narration` again (the moves changed docs): the same `OK — ` line.
   - Where the ritual asks for an END-OF-ARC REVIEW and to WAIT for approval: your final report
     IS the review, and this run's grant stands in place of the wait. Commit Fizzygum (one
     commit: the ledger, BACKLOG, the survey, the move, the stamp, the INDEX line), on the green
     gauntlet and the green `fg doc-narration`. Suggested message:

    ```
    Docs: keys go to the focus, and undo takes back a delete; the plan archived

    BACKLOG: the plan's item and the survey's §3 are closed into the plan's
    ledger; the survey's §1 keeps a move between surfaces and its step 3.
    What the arc left out is filed, one line each. The plan moves to the
    archive with what it did not foresee.

    Unit U5 of the keys-to-the-focus plan. Gauntlet: <its verdict line>.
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
  `--prelude=/abs/plant.js`; `--all-logs` prints every console line of the page).
- A follower proof: from `Fizzygum-tests`,
  `node scripts/run-sequence-headless.js SystemTest_<new> SystemTest_macroAnalogClockInspectEdit`,
  and with `--pointer=finger`; zero `WORLD_INVENTORY_` lines.
- A unit's plants: `node Fizzygum/docs/plans/keys-to-the-focus/prototype/run-plants.js --unit=uN`
  from the workspace root.
- What a person's keys do, on the product page with real events: from the workspace root,
  `node Fizzygum/docs/plans/keys-to-the-focus/prototype/person-keys.js`.
- Look at a failure: `/Users/davidedellacasa/code/Fizzygum-all/fg diffpage SystemTest_<name>`.
- Pictures: "A unit's pictures" in §7. Only the tests §7 names, only in the unit that names them.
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

## 9. Risks

| risk | how likely | what holds it |
|---|---|---|
| A key reaches two takers, or none, on a path the set used to cover | low | The route is ten lines with one `if`/`else`. The fourteen keyboard tests named in §5.2 and the whole suite pass on U1, by events and by script (in script mode every key a test presses goes through `pressKey`). |
| A caret built while a key is handled gets that key | low | One `processKeyDown` call per key, decided before it runs. The Tab-hop and edit-start tests (§3.1) pass. |
| A person's close that should not be a step becomes one (a pop-up, a top-level window, a document's item) | medium | `keepsStepsOf` is the one condition; the U2 test's claims 5 and 6 and three plants (`u2-desktop-keeps-windows`, `u2-transient-popup-is-a-step`, `u2-program-close-is-a-step`) each fail when it is wrong. |
| Delete removes something a person did not select | medium, and the costly one | `_itemTakingKeys` needs the RING and a step-keeping surface. The U3 test's claims 4 and 6 and the plants `u3-acts-on-the-focus-without-the-ring`, `u3-acts-where-no-step-is-kept`, `u3-acts-with-cmd-or-alt-held` fail when either goes. And every such delete is one Cmd+Z from back. |
| An arrow stops scrolling the page or moving a caret where it should | low | The world claims an arrow as a command only while an item takes keys (`u3-arrows-always-kept-off-the-browser` fails otherwise); a caret's keys never reach the world's verbs. |
| The patches no longer apply (the repositories moved) | depends on the day | §7, "If a patch does not apply": the names and Appendix B are the authority; apply by hand. |
| The inspector pictures come out with other hashes | low | They are a function of the member lists. A different hash means a class has another member count than the plan's: find which, do not capture over it (§7, each unit's step on pictures). |
| An old world file with a sheet is someone's only copy | the owner's call, made (R8) | The refusal is whole and in words; nothing half-loads. |
| The landing table changes where a caret's move lands | low | It is the same eleven expressions, moved. The census (§5.6) counts every verb the suite plays through it, and the per-verb plants (§5.6) show the caret's tests fail when a row is wrong. |

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

1. **Keep the set and add the new takers to it** (a ringed item, a surface, a text with a
   selection). Three more members, each with a guard, a serializer row to consider and a copy
   hook. It is the shape §1.1's table prices. Rejected on design, not on a run.
2. **The key acts in a private helper of the world** (`_actOnItemKeyNoSettle`, then
   `_deleteOrNudgeTheItem`). REFUSED BY THE BUILD, twice: the layering gate's rules [A] and [G]
   refuse a `_`-tier or `NoSettle` method that calls the public self-settling `closeAsAStep` and
   `moveTo`, and with the helper made public the call-separation gate's rule [U] refuses a public
   effectful method only its own class calls. The acts stand in `pressKey`, which the events and
   the toolkit call.
3. **A query per verb** (`canBeDeletedByKey`, `canBeNudged`) **or a "citizen" test on the widget.**
   Every panel is a citizen by default, so the citizen test left plain panels undeletable; the
   per-verb queries repeated one fact. One condition answers both: does the item stand on a surface
   that keeps its steps (`SurfaceHistory.surfaceKeepingStepsOf`).
4. **`closeIsAStep` as a flag on `close`**, or `close` itself recording. A program's close would
   record, or every program caller would pass a flag. Two verbs with two names say who is acting.
5. **Joining a run by "the newest step is a placed step of the same widget".** FAILED the new
   test (U3, claim 3): after an undo and a redo the run's step is newest again and the next nudge
   joined a step the person had already taken back and forth. The run is OPEN by an explicit
   field, closed at any other step and at an undo.
6. **A redo closing the open run.** A plant removing that line PASSED the whole test: a redo
   only follows an undo, which already closed it. Redundant code, deleted.
7. **Nudging the widget itself rather than its figure.** For a sole-content island the two are
   the same act (a plant doing so passes: `prototype/plants-set-aside/`), but the figure is what
   stands on the surface and what `placeOf` reads. The claim a plant can fail is the axes one
   (§6.2 row 5).
8. **A timer for a run** ("nudges within 500 ms are one step"). Wall-clock time in a rule: the
   suite's determinism contract forbids it (`Fizzygum-tests/DETERMINISM.md`), and a person who
   pauses mid-run would get two steps for no reason they can see.
9. **The landing table as methods of the text** (`StringWdgt.slotAMoveLandsOn`). REFUSED BY THE
   BUILD: it made `upFrom`, `downFrom` and the line queries public methods only the text calls
   (call-separation [U], 97 > 95). Beside `CaretWdgt.verbFor` it has two callers in two classes.
10. **`shiftKey` as a trailing argument of `actsOnKeyAsCommand`.** It left two orders for the same
    six facts (`processKeyDown` has Shift third). One order.
11. **The text asking `not world.caret?` and `world.textHoldingSelection() is @`.** The first is
    asked by the route before the text is (a caret takes the key and the text is never reached).
    The second asks the hand for a fact the text holds: the hand goes on naming a text after a
    click ended its selection, which is why the test's claim 8 exists, and with `currentlySelecting`
    in place the test passes whole without the second question. Both removed.
12. **The world handling a text's Shift keys itself** (a third verb, `"extendSelection"`, in
    `focusVerbForKey`). The world would reach into a text's marks; the text is the focus and can
    answer. The route already hands it the key.
13. **A compatibility shim for old files** (dropping an unknown `keyboardReceiver` marker at
    load). Ruled out by R8 and by the standing rule that the format carries no compatibility
    obligations.

---

## 11. Out of scope, and what to file

U5 (§7) files these in `docs/BACKLOG.md`. Each line is given whole, as it is to stand (the index
holds an open item to 325 characters, and each of these was measured under it); the archive
path in them is this plan's path after U5's move.

**In a new section** under `## Residual / parked items (owning doc archived)`, placed first there,
headed as its neighbours are:

`### \`archive/keys-to-the-focus/keys-to-the-focus-plan.md\` — a key has one taker; Delete and the arrows act on the selected item; undo takes back a delete (✅ CLOSED <the date>: U0–U5; living truth \`architecture/input-and-gestures.md\`, \`paint.md\` §3; the items below are its §11's)`

1. Enter, Escape and typing on a selected item. Each is one more answer on the same route, and
   each needs a ruling on what it does:

   `- [ ] **A selected item takes no Enter, no Escape and no typing** — Enter to edit a selected text box, Escape to deselect, a letter to start an edit: each an answer on the one key route (`WorldWdgt.focusVerbForKey`), each waiting on a ruling of what it does — a feature, low.`
2. Copy and paste of a widget. It waits on the clipboard item the paint plan's section already
   holds (owner 2026-12-11):

   `- [ ] **The keys do not copy or paste a selected widget** — Cmd+C, Cmd+X and Cmd+V on a ringed item do nothing; it waits on "One clipboard a script can write, which also feeds the browser's" above — a feature.`
3. "Move to trash" as a step:

   `- [ ] **"Move to trash" is no step of an undo** — it severs the widget's wires and shortcuts before it files it, and an undo would have to put those back: its own design — reachable, low.`
4. What U4 leaves out (§6.2 row 7):

   `- [ ] **A selection with no caret, extended by the keys, is not scrolled into view, keeps no column across Shift+Up and Down, and takes no Cmd+A** — each needs state a caret keeps and a text with no caret has no home for — reachable, low.`
5. A nested window and the ring. MEASURED on the plan's build, real pointer and key events on
   the product page (`prototype/nested-window-keys.js`,
   `prototype/results/nested-window-on-the-plan.txt`): a click on the title of a window nested
   on a page being edited leaves nothing in the ring, and a click on its content rings the
   content, on which no key acts (§6.2 row 3). Today's build selects the same two ways
   (`results/nested-window-today.txt`, the same lines):

   `- [ ] **A window nested on a page takes no Delete key and no arrow** — a click on its title does not select it as an item (its menu's Close and its bar's button are steps); whether a nested window wears the ring is the selection model's to say — reachable, low.`

**Under `### One line each`** (it is the macro toolkit's, and its detail is this plan's §5.3):

6. `- [ ] `MacroToolkit.assertListItemInView` judges a list's row by its label, so a chosen row can rest with its plate cut at the list's top edge (21 inspector pictures show one); judge the plate, and recapture what moves — the toolkit, low. → `archive/keys-to-the-focus/keys-to-the-focus-plan.md`, §5.3`

**Two lines that exist are reworded, not added:**

7. Ruling R4 (a document's item takes no Delete key until documents have undo) goes INTO the
   entry that will give documents their undo, `### Undo in the other apps 2026-12-12`, which also
   loses the delete this arc built. Its one line becomes:

   `- [ ] **Only a text and a drawing undo every change made to them** — a slide, a panel and the desktop undo no move to another surface; a sheet's entries and styles, a document's structure (so no Delete key on its items) and patch wiring have no undo; a plan to write: what a step is in each app — a feature.`
8. The survey's §1 line (under `### plans/unification-survey-plan.md`) loses its delete and names
   where it went:

   `- [ ] ⛔ §1, the rest of step 2, and step 3 (Medium each; owner: who owns a move between surfaces): that move as a step, then one history class; done: step 1 (`archive/undo-of-made-widgets/`), a move, a resize and a turn within one surface (`archive/undo-of-moves-and-resizes/`), a delete (`archive/keys-to-the-focus/`)`

**LEDGER only, no open line** (a low finding nobody reaches through the product): the demo
menu's close icon standing in a container that is no window stays a program's close (§6.2 row
9). U5 writes it as one "noted, not queued" line in this plan's ledger section.

Not this plan's and not filed by it: the survey's §5 and the rest of its §1 (a move between
surfaces, a container that places its children, one history class) stay as the survey has them.

---

## As built (2026-12-26): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited from its repository's root with the file counts §7 states,
and no gate asked for a number the grants do not name. Every figure a unit asks to compare was the one given: a person's
keys before and after, line for line; a spreadsheet's file saved before, refused in the same words; the three new tests'
20 references and the 148 replaced pictures by their hashes; the 28 plants, each failing at the claim recorded. No other
picture moved and no other test failed. Nothing was stopped on. What follows is the rest.

**Two sentences of §5.3 were off, the pictures were not.** Each picture carries the hash the plan measured. (U1) In the
greyed-verbs picture the chosen row `paddingTop` has its LABEL whole, not the row: the top 5 px of its 40 px plate are
cut by the list's edge; after U2 the row is whole. (U4) Of the 21 pictures whose chosen row is now its list's first, 19
show the plate cut, by 7 px; the two of `autoSizeBoxToText` (`SystemTest_macroAddEditSaveRenameRemoveProperty` image_1
and image_5) show it whole. Measured on every one of the 29 at dpr 1, under both pointers. §11's item 6 is filed in
BACKLOG with 19.

**The plan's own BACKLOG section had cut a line off its list.** It was filed between the survey's §13 and §14 items, so
"§14 (a day or less each)" read as this plan's. Taking the section out put it back with the survey's.

**Checks ran side by side**, where the steps say one after another, within the machine's 16 browsers: each new test's
runs and captures under the two pointers, its followers beside its plants (the runner unchanged, over disjoint groups of
plants, each group with the control), a unit's two recaptures (the finger's started once the mouse's was in its gate),
and U5's four audits at four browsers each. Each wrote files of its own, and none failed for the company. The presuites
and the gauntlet ran alone.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3409 s, 676 tests in the dpr 1, dpr 2 and WebKit suites and
657 under the finger, no failure and no picture moved. Nothing under `src/`, `buildSystem/`, the tests or the harness
changed after it. The presuites closed U1 in 331 s, U2 in 337 s, U3 in 323 s and U4 in 333 s.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The section's own paragraph, as it stood there: AUTHORED 2026-12-26, the unification survey's §3 with the delete of its §1 (step 2) folded in, with a prototype that changes no source (`prototype/` beside it) and the plan's own edits proven on a copy of both repositories (`patches/` beside it). The set of keyboard receivers goes, with its marker in a saved file: a key is handed to the live caret, else to what the person works on, else read as a verb of the world's own. On that route Delete and Backspace send the selected item to the bin and the arrows nudge it (a run of nudges is one undo step), a surface's history keeps a widget removed (the menu's Delete and Close, a nested window's bar), and Shift with a movement key extends a selection standing in a text with no caret. A file saved before with a spreadsheet in it is refused (ruled). The owner's eight rulings are its §6.1, what it chose under them its §6.2. It leaves the clipboard, and the keys its §11 lists.

- [x] §7's units U0 to U5 (Medium), by the start prompt of its Appendix D: a key goes to one taker, undo takes back a delete, Delete and the arrows act on the selected item, Shift with a movement key extends a standing selection, docs and close — CLOSED 2026-12-26: U1 is Fizzygum `5e4ed7fc` with Fizzygum-tests `675f45ea1c`, U2 is Fizzygum `d5b6a301` with Fizzygum-tests `c3f014916e`, U3 is Fizzygum `42477502` with Fizzygum-tests `115f7f7a9e`, U4 is Fizzygum `42a36ea5` with Fizzygum-tests `45f8af7274`, and U5 is the commit that archives this plan.
- [x] §3 (Medium): keys and the clipboard go to the focus, not to a set of registered receivers; ruled 2026-12-26; it has its plan (`plans/keys-to-the-focus/`), which builds the keys, takes §1's delete, and leaves the clipboard (Filed under the survey's section, `plans/unification-survey-plan.md`.) — CLOSED 2026-12-26 by U1 (Fizzygum `5e4ed7fc`, Fizzygum-tests `675f45ea1c`), one taker for a key, and by U3 (Fizzygum `42477502`, Fizzygum-tests `115f7f7a9e`) and U4 (Fizzygum `42a36ea5`, Fizzygum-tests `45f8af7274`), the keys built on that route. The delete of the survey's §1 is a step since U2 (Fizzygum `d5b6a301`, Fizzygum-tests `c3f014916e`). The clipboard waits on the product clipboard, as ruled.
- Noted, not queued (§6.2 row 9): the demo menu's close icon, standing in a container that is no window, stays a program's close and makes no step; nobody reaches one through the product.

---

## 12. References

- `docs/plans/unification-survey-plan.md` §3 (this plan), §1 (the history this extends).
- `docs/archive/tooltip-declared-affordance/tooltip-declared-affordance-plan.md`: the model for
  this plan's shape and method.
- `docs/archive/undo-of-made-widgets/`, `docs/archive/undo-of-moves-and-resizes/`: the two arcs
  that built `SurfaceHistory`.
- `docs/archive/drag-meanings-plan.md`: the drag that leaves a standing selection.
- `docs/plans/paint-app-plan.md`: where `focusVerbForKey` was chosen over a receiver per subject.
- `docs/architecture/input-and-gestures.md` (the keyboard; the editor focus; a selecting stroke),
  `docs/architecture/paint.md` §3 (a surface's undo), `docs/architecture/toolbars.md` §5.4,
  `docs/architecture/serialization-duplication-reference.md` (world-set memberships),
  `docs/architecture/widget-authoring-guidelines.md` (how a widget takes keys),
  `docs/architecture/lint-and-static-checks.md` (§3b: answering a gate finding by its class).
- `src/macros/CLAUDE.md` ("Drive mode": a key through `WorldWdgt.pressKey`), `src/macros/MACRO-PATTERNS.md`.
- `Fizzygum-tests/CLAUDE.md` (the plant rail, the follower proof, capture and recapture),
  `Fizzygum-tests/DETERMINISM.md`.

---

## Appendix A. The prototype, the scratch copy, and what each measured

Everything here is under `docs/plans/keys-to-the-focus/`. Nothing in it is loaded by the build,
a gate or a leg; the scripts read and write nothing but what each header says.

### A.1 The files

| file | what it is |
|---|---|
| `patches/u1-src.patch`, `u1-buildSystem.patch`, `u1-docs.patch`, `u1-tests.patch` | U1's edits: 8 source files, the ratchets file, 5 docs; 2 scripts and 17 files of 10 tests |
| `patches/u2-src.patch`, `u2-buildSystem.patch`, `u2-docs.patch`, `u2-tests.patch` | U2's: 9 source files, the ratchets file, 7 docs; the new test's two files |
| `patches/u3-src.patch`, `u3-buildSystem.patch`, `u3-docs.patch`, `u3-tests.patch` | U3's: 5 source files, the ratchets file, 5 docs; 7 files of 5 tests and the new test's two |
| `patches/u4-src.patch`, `u4-docs.patch`, `u4-tests.patch` | U4's: 4 source files, 2 docs; 3 files of 3 tests and the new test's two |
| `new-test/SystemTest_macro…/` (three) | the three new tests' two source files each, as the tests patches add them (for reading; the patches are what you apply) |
| `prototype/plant-focus-keys.js` | THE PROTOTYPE: a page plant that gives today's build Delete, Backspace and the arrows on the ringed item and a removed step, with no source change (§5.1) |
| `prototype/person-keys.js` | a person's keys on the product page, real events (§5.1, U0, U3) |
| `prototype/old-file-probe.js` | saves a sheet and a world on one build, opens them on another (§5.2, U0, U1) |
| `prototype/nested-window-keys.js` | a window nested on a page: what a click on its title and on its content selects, and whether a key then acts (§11 item 5) |
| `prototype/plants/u2-*.js` (7), `u3-*.js` (13), `u4-*.js` (8) | one rule of a unit removed, each a page prelude (§5.4) |
| `prototype/plants-set-aside/` | the one plant kept that PASSES, as the record of a claim nobody can hold (§5.4) |
| `prototype/run-plants.js` | plays a unit's new test bare and under each of its plants (§7, "A unit's plants") |
| `prototype/census-u4-landings.js`, `landing-bites.js` | which movement verbs the suite lands through the one table, and a plant per row (§5.6) |
| `prototype/derive-moved-references.js`, `check-moved-references.js` | what pictures a commit moves; a tree held to a unit's measurement (§5.3, §7) |
| `prototype/crop.js` | a crop of a picture, enlarged, to look at |
| `prototype/results/` | what each of the above printed when the plan was written |

`prototype/results/`: `person-today.txt`, `person-prototype.txt`, `person-planned.txt`,
`nested-window-today.txt`, `nested-window-on-the-plan.txt`;
`prototype-suite-census.txt` (the suite under the prototype plant: its counts);
`old-file-saved-today.txt`, `old-file-on-the-new-build.txt`; `u1-keyboard-tests.txt` (14 names),
`touched-tests.txt` (36 names); `moved-references-u1.json` to `-u4.json`; `plants-u2.txt`,
`plants-u3.txt`, `plants-u4.txt`; `new-tests-axes.txt`; `census-landings.txt`,
`landing-bites.txt`; `scratch-validation.txt` (the presuites' and the gauntlet's verdict lines,
the patch proof's lines).

### A.2 The runs

On today's build (the working trees, nothing changed):

| run | result |
|---|---|
| `person-keys.js` | no key acts (`person-today.txt`) |
| `person-keys.js --prelude=…/plant-focus-keys.js` | the keys act, six times; each nudge its own step (`person-prototype.txt`, §5.1) |
| the whole suite under `plant-focus-keys.js`, dpr 1, 8 shards | 673 tests, 0 failed, the plant installed 8 times and acted 0 times |
| `old-file-probe.js --save=` | both files name `keyboardReceiver` once |

On the plan's edits (the scratch copy):

| run | result |
|---|---|
| build and static gates, each unit | green; the three shapes a gate refused on the way are §10's items 2 and 9 |
| `fg presuite`, each unit | green, every leg PASS (§5.7) |
| U1: the fourteen keyboard tests, by events (U1's tree) and by events and by script (the final tree) | 14 of 14 each |
| U1: `old-file-probe.js --load=` | both files refused, in words |
| each new test: 8 axes and 2 follower runs | 24 of 24 pass, 6 followers clean (`new-tests-axes.txt`) |
| `run-plants.js --unit=u2`, `u3`, `u4` | every control passes, all 28 plants fail (`plants-uN.txt`) |
| the suite under `census-u4-landings.js` | 676 tests, 0 failed, 84 census lines |
| `landing-bites.js` | 15 of 15 plants fail a test that is not the new one, each at the first test tried |
| `nested-window-keys.js` | a click on a nested window's title rings nothing; on its content, the content; no key acts |
| `person-keys.js` on the final build | §0.3's "after" column (`person-planned.txt`) |
| the four audits by name on the 36 touched tests | §5.7 |
| `fg gauntlet`, the final tree | §5.7 |
| the patches, on fresh clones of both repositories | each unit IDENTICAL to the scratch copy's, pictures aside (§5.7) |
| `check-moved-references.js`, each unit | OK on its own tree; 238 differences on another unit's |

### A.3 What a page plant could not show, and what did instead

The prototype patches classes in the page, so it can add verbs to `focusVerbForKey` and a kind of
step to a history, and it did. It cannot remove the set from the serializer's table as the build
reads it, nor show a gate's verdict on a shape. Those two were shown by the scratch copy: the
old-file refusal (§5.2) and the three refusals by a gate (§10 items 2 and 9). U4 was not
prototyped by plant at all: its rule lives in one method of one class, so it was written on the
scratch copy directly and proven by plants there.

---

## Appendix B. The code

For each unit, what changes in each file. The patches are the authority for the text and its
comments; this appendix is for reading what you applied, and for applying by hand if a patch
does not. §3 holds the new methods' code in full.

### B.1 U1 (`u1-src.patch`, `u1-buildSystem.patch`, `u1-docs.patch`, `u1-tests.patch`)

**`src/WorldWdgt.coffee`**
- The field `keyboardEventsReceivers` goes (its declaration and comment line), and its
  `new Set` in the constructor. The teardown's comment no longer lists it.
- `pressKey`: the body of §3.1 (the caret; else the focus's `processKeyDown?` unless it answers
  `true`; else `@processKeyDownAsFocusVerb …`, which U1 keeps and U3 removes). Its comment is
  rewritten: who takes a key, decided as it arrives, and why a caret built meanwhile takes
  nothing of it.
- NEW `keyIsACommand: (key, code, shiftKey, ctrlKey, altKey, metaKey)`, after `pressKey`, a
  PUBLIC query, with its comment. In U1 its two `actsOnKeyAsCommand` calls pass `key, code,
  ctrlKey, altKey, metaKey`.
- `_editTearingAndAddingCaretWith`: the two lines that add the caret to the set go.
- Comments of `focusVerbForKey`, `processKeyDownAsFocusVerb` and the caret's teardown name the
  route, not the receivers.

**`src/basic-widgets/Widget.coffee`**: `_destroyNoSettle` loses
`world.keyboardEventsReceivers.delete @`; `alignCopiedWidgetToKeyboardEventsReceiversSet` goes
with its comment (7 lines in all).

**`src/duplication/Duplicator.coffee`**: the call
`obj.alignCopiedWidgetToKeyboardEventsReceiversSet? cloneOfMe` goes; two header comments stop
naming the keyboard receivers.

**`src/serialization/Serializer.coffee`**: the row `keyboardReceiver: "keyboardEventsReceivers"`
of `WORLD_SET_MEMBERSHIPS` goes, with the two comment lines above the table that explain it.

**`src/events-input/KeyupInputEvent.coffee`**: `processEvent`'s loop over the set goes; its
comment says a release goes to no one; the F2 line stays.

**`src/events-input/BrowserInputBridge.coffee`**: `_aKeyboardReceiverActsOnAsCommand` becomes
`_theWorldActsOnAsCommand: (event) -> @world.keyIsACommand event.key, event.code,
event.shiftKey, event.ctrlKey, event.altKey, event.metaKey`; its two callers and three comments
follow the name; the soft keyboard's key-release comment no longer names `processKeyUp`.

**`src/basic-widgets/CaretWdgt.coffee`**: comments only (who asks `actsOnKeyAsCommand`; why a
caret is left out of copies and saves).

**`src/spreadsheet/SimpleSpreadsheetWdgt.coffee`**
- The constructor's `world.keyboardEventsReceivers.add @` goes, with its comment.
- `processKeyDown` ANSWERS: `return false unless @_keysAreMine()`; `return true` where an edit
  left open resumes; `wasMine = false` before the settle, `wasMine =
  @_processKeyWhileSelectingNoSettle …` inside it, `wasMine` as the answer.
- `_processKeyWhileSelectingNoSettle` answers whether the key was one of the sheet's: `true`
  after an arrow's move and at its end; `return false unless @_isPrintable …` before
  `@_startEditNoSettle key` in the default branch.
- The class comment, `actsOnKeyAsCommand`'s and the destroy's comments name the route.

**`buildSystem/check-complexity-ratchets.js`**: `METHOD_CEILINGS`: `Widget` 422 → 421,
`WorldWdgt` 163 → 164, each with a dated note.

**Docs** (`u1-docs.patch`): `docs/architecture/input-and-gestures.md` (the keyboard's route; the
bridge's question), `serialization-duplication-reference.md` (the world sets a record names),
`widget-authoring-guidelines.md` (how a widget takes keys), `words.md`, and
`src/spreadsheet/CLAUDE.md`.

**Tests repository** (`u1-tests.patch`)
- `scripts/serialization-roundtrip-headless.js`, `scripts/lib/serialization-expectations.js`: the
  checks that counted carets in both world sets count them among the stepping widgets;
  `memberships.receiverAndStepperTravel` becomes `memberships.stepperTravels` (a blinker's
  record names its set, a restore and a copy join it).
- `SystemTest_macroMidEditCopyAndSaveCarryNoCaret` (both files): its claims read the stepping
  widgets alone, and the file check no longer counts records naming `keyboardReceiver`.
- `SystemTest_macroHistoryChordsStayOffTheBrowser`, `…SheetSelectionKeepsCmdLeftFromBack`,
  `…CaretJumpsFollowTheKeyboardFamily`, `…UndoKeysActOnTheFocusedDrawing` (both files of each)
  and `…PCChordsGoByPositionOnANonLatinLayout` (its metadata): the bridge's question is asked,
  and named, by its new name (`_theWorldActsOnAsCommand`, under the same sanction marker), and
  prose follows.
- `…UndoKeysStayTheCaretsWhileATextIsEdited`, `…SpreadsheetScrollKeyboardFollow` (both files of
  each), `…SpreadsheetSelection`, `…EditButtonLabelText` (metadata): prose and comments only.

### B.2 U2 (`u2-src.patch`, `u2-buildSystem.patch`, `u2-docs.patch`, `u2-tests.patch`)

**`src/SurfaceHistory.coffee`**
- A step is `{widget, kind, kept}`: `recordMade` records `kind: "made"`, `recordPlaced`
  `kind: "placed"` and ANSWERS the step; NEW `recordRemoved: (aWdgt) -> @_record widget: aWdgt,
  kind: "removed"`.
- `_canBeRedone` becomes `_canBeTaken: (step, surface, back)` (§3.2); `canUndo` and
  `takeForUndo` ask it with `true`, `canRedo` and `takeForRedo` with `false`.
- NEW class-level `@surfaceKeepingStepsOf: (aWdgt)` (§3.2).
- The header comment names the three kinds.

**`src/basic-widgets/PanelWdgt.coffee`**
- NEW `keepsStepsOf: (aWdgt)` (§3.2), a PUBLIC query; `noteWidgetPlacedOnMe` asks it in place of
  its two inline tests.
- `_undoNoSettle` and `_redoNoSettle` switch on `step.kind` (§3.2).
- NEW `_takeOffNoSettle: (step)`: the six lines that were `_undoNoSettle`'s made branch (keep
  the place, note whether the widget held the focus, `_closeNoSettle`, hand the focus to the
  surface if it did). NEW `_putBackOnNoSettle: (step)`: the lines that were `_redoNoSettle`'s
  made branch, unchanged.
- NEW `_removeAsAStepNoSettle: (aWdgt)` (§3.2).

**`src/basic-widgets/Widget.coffee`**: NEW `closeAsAStep` and `_closeAsAStepNoSettle` (§3.2),
after `close`; `closeFromContainerFrame` ends in `containerWindow.closeAsAStep()`; the menu rows
are `menu.addMenuItem "Close", @, "closeAsAStep"` and `"Delete", @, "closeAsAStep"`.

**`src/FrameWdgt.coffee`**: `closeFromFrameBar`'s `'close'` policy and `closeButtonInBarPressed`'s
else arm call `@closeAsAStep()`.
**`src/FolderWindowWdgt.coffee`**, **`src/authoring/MakerDocumentWdgt.coffee`**: the save-or-ask
close ends in `@_settleLayoutsAfter => @_closeAsAStepNoSettle()`.
**`src/ScriptWdgt.coffee`**: `containerWindow.closeAsAStep()`.
**`src/meta-tools/ObjectListWdgt.coffee`**: `removeChosenChild` calls
`@_chosenObject().closeAsAStep()`.
**`src/WorldWdgt.coffee`**: comments only (`undoSubject` names the third kind).

**`buildSystem/check-complexity-ratchets.js`**: `Widget` 421 → 423, with its dated note.

**Docs**: `docs/architecture/paint.md` §3 (the three kinds; a person's close), `toolbars.md`
§5.4, `input-and-gestures.md`, `serialization-duplication-reference.md`,
`widget-authoring-guidelines.md`, `src/macros/CLAUDE.md`, `src/macros/MACRO-PATTERNS.md` (a new
entry: a person's delete in a test).

**Tests**: the new test's two files (Appendix C).

### B.3 U3 (`u3-src.patch`, `u3-buildSystem.patch`, `u3-docs.patch`, `u3-tests.patch`)

**`src/WorldWdgt.coffee`**
- NEW class-level `@arrowDirectionOf: (key)` and NEW `_itemTakingKeys` (§3.3).
- `focusVerbForKey` reads four verbs (§3.3).
- `pressKey`'s last arm is the switch of §3.3; `processKeyDownAsFocusVerb` goes.
- `keyIsACommand` is unchanged in code: it asks `focusVerbForKey`, which now answers the two
  item verbs, so the browser's default stays off Delete and the arrows exactly while an item
  takes them.

**`src/basic-widgets/PanelWdgt.coffee`**: `noteWidgetPlacedOnMe: (aWdgt, placeBefore, inARun)`
hands `inARun` on (`recordPlaced aWdgt, {place: placeBefore, aspects: aspects}, inARun`); NEW
`nudgeAsAStep: (aWdgt, delta)` (§3.3).

**`src/SurfaceHistory.coffee`**: NEW field `openRun: undefined`; `recordPlaced: (aWdgt, kept,
inARun)` (§3.3); `_record` sets `@openRun = undefined` before it records; `takeForUndo` sets it
`undefined`; `forget` clears it when it names the forgotten widget.

**`src/spreadsheet/SimpleSpreadsheetWdgt.coffee`**: the class-level table `@arrowMoves` goes; its
two readers ask `WorldWdgt.arrowDirectionOf key`.
**`src/authoring/StretchableCanvasWdgt.coffee`**: one comment line.

**`buildSystem/check-complexity-ratchets.js`**: `WorldWdgt` 164 → 165, with its dated note.

**Docs**: `input-and-gestures.md` (the selected item takes Delete and the arrows), `paint.md` §3
(a run is one step), `widget-authoring-guidelines.md`, `src/macros/CLAUDE.md`,
`src/macros/MACRO-PATTERNS.md`.

**Tests**: five tests' prose names `pressKey` where it named `processKeyDownAsFocusVerb` (7
files); the new test's two files.

### B.4 U4 (`u4-src.patch`, `u4-docs.patch`, `u4-tests.patch`)

**`src/basic-widgets/CaretWdgt.coffee`**
- NEW class-level `@slotAMoveLandsOn: (verb, text, slot, columnSlot)`, beside `verbFor` (§3.4).
- The ten methods of the eleven moves read it: `goLeft`, `goRight`, the shared core of `goUp`
  and `goDown` (`CaretWdgt.slotAMoveLandsOn (if up then "goUp" else "goDown"), @target, @slot,
  column`), `goHome`, `goEnd`, `goDocumentStart`, `goDocumentEnd`, `goWordStart`, `goWordEnd`,
  `goNextWordStart`. So do the four delete chords: `deleteToWordStart` (`"goWordStart"`),
  `deleteToLineStart` (`"goHome"`), `deleteToWordEnd` (`"goWordEnd"`), `deleteToNextWordStart`
  (`"goNextWordStart"`).
- `actsOnKeyAsCommand: (key, code, shiftKey, ctrlKey, altKey, metaKey)`.

**`src/basic-widgets/StringWdgt.coffee`**: NEW `_moveExtendingMyStandingSelection`,
`processKeyDown` and `actsOnKeyAsCommand` (§3.4), 28 lines with their comments, after the
selection's own methods.

**`src/WorldWdgt.coffee`**: `keyIsACommand` passes `shiftKey` in its two `actsOnKeyAsCommand`
calls; its comment names the text.
**`src/spreadsheet/SimpleSpreadsheetWdgt.coffee`**: `actsOnKeyAsCommand` takes `shiftKey`.

**Docs**: `input-and-gestures.md` (`textWithStandingSelection`: Shift with a movement key extends
it), `src/macros/MACRO-PATTERNS.md` (a new entry).

**Tests**: three tests that call `actsOnKeyAsCommand` directly pass the Shift argument
(`…PCChordsGoByPositionOnANonLatinLayout`, `…SheetPutAwayTakesNoKeys`,
`…SheetSelectionKeepsCmdLeftFromBack`); the new test's two files.

---

## Appendix C. The three new tests

Each is in `new-test/` as its patch adds it. Each destroys what it builds and was proven with a
follower on both pointers. A reference's data hash is the SHA-256 of its raw pixels; the capture
prints it and it is in the file's name. One that differs from these is a finding.

### C.1 `SystemTest_macroUndoPutsBackAWidgetAPersonDeleted` (U2)

287 lines of macro, 20 value claims, 2 pictures. On a slide's page in edit mode, with two
rectangles A and B made from the toolbar, B over A's corner:
1. Delete from A's menu sends A to the bin; the page is the focus and what an undo acts on.
   Cmd+Z puts A back behind B, in its box, with the record it had (picture `image_0`: the Slides
   window, its page in the focus ring, A, blue, behind B, red, as before the delete).
   Shift+Cmd+Z sends it again, Cmd+Z brings it back.
2. With A in the bin the page is made 200 wider: Cmd+Z puts A back with the proportions it had,
   in the box those grant on the page as it is now. B deleted on the resized page comes back in
   front of A.
3. C, turned, deleted and put back, shows its corners where they showed.
4. A window on the page, closed by its menu's Close, by its content's Delete and by its bar's
   button: each time it rests in the bin, the page the focus, and Cmd+Z puts it back in front
   of all (picture `image_1`: the page, wider, in the focus ring; A behind B, C, green, turned;
   the small window back at the page's lower left).
5. What is NOT a step: a program's close; a window standing on the desktop closed by its menu;
   a rectangle deleted from a document's flow.
6. On the desktop: D deleted by its menu is a step of the desktop, and Cmd+Z puts it back; the
   desktop's own menu, mid-gesture, closed as a person's close, is destroyed and is no step;
   D deleted and then destroyed is a step no more.

| shot | dpr 1 mouse | dpr 1 finger | dpr 2 mouse | dpr 2 finger |
|---|---|---|---|---|
| image_0 | `77404e5db6e06583869eff4f359f69cfc1fdacea3dc3cdf3c9d8992376437f4e` | `50c5f9fc02cbc88b8c9fe3708b1563562b936ff5fb0c31aee4db4a755f16ee1a` | `f17ca734985b9720ed3af288fd523953e6f1ae96bb413111d35f042edd0447dd` | `553b53a6b506733d00433a55c258d53b3f9fbf5d64dc77c441a8d162db7162be` |
| image_1 | `91d1786f1377b839622e300a83a927a190bab4ae8019b8a651636a411f7e4f71` | `413e85a95a49ea31383ded58385956c7b72826f20420e18fd3c50787512549d8` | `bbc8aa71ec7f275344aaa5d2f329d1a8a80f51f771514b7863fc852c2ee8b300` | `511f52fa70eebd1df484eb18c696aea93d6cba9ceb7f4d75111f0d8783b37b98` |

### C.2 `SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem` (U3)

328 lines of macro, 21 value claims, 2 pictures. On a slide's page in edit mode, with A and B:
1. Each arrow is a command of the world and moves B, the ringed item, one pixel its way, ten
   with Shift (picture `image_0`: A, blue, where it was dropped; B, red, in the selection ring,
   one pixel right of and ten below where it was dropped).
2. One Cmd+Z takes the whole run back, the next B's making; two redos bring B back and then to
   where the run left it.
3. Three runs on two widgets are three steps. A nudge after an undo, a drag by the hand and a
   nudge after the drag are three steps.
4. Backspace sends B to the bin, a step of the page, which becomes the focus. With the page
   itself in the ring no key is a command and nothing happens. Cmd+Z puts B back. Delete sends
   A, selected, and Cmd+Z puts it back behind B.
5. B, turned 20 degrees and selected, is nudged as it shows: each corner moves one pixel right
   and ten down on the screen (picture `image_1`: A, and B turned in its ring, which turns with
   it). One Cmd+Z puts the corners back.
6. Where the keys do NOT act: with Cmd or Alt held; while a caret is live (the keys are the
   caret's; after Escape the text is the item and an arrow nudges it); on a window's content;
   in view mode; on a desktop shape that is the focus with no ring; on an item of a document's
   flow. And where they do: a panel on the desktop, ringed.

| shot | dpr 1 mouse | dpr 1 finger | dpr 2 mouse | dpr 2 finger |
|---|---|---|---|---|
| image_0 | `dc405b91c5745451944149a7b377fdabb5395f3876ba6753a0bdc5c54d325dc6` | `efbecada7ea15df6cee45ff426e7ae410e7b693cf5e7a2c28df1eb41f8c64ffa` | `f32b6c17ee7ea69a9c3e9b81874800876b28091110b720bbcf5a19f32a61a8a4` | `71477fa925acab265e722e39ebf7b8229b7931789103f758b848573d1e4e39f3` |
| image_1 | `fca6f5c20ad82bd14a44d44945bca8f6a564241277e12aff5ba2979dfed6a5d8` | `de7e09280ec074432952a180d7d66f3168eb8e683ae09f23197040232e782a45` | `0d0cb6ca43586a00836b00c6363baac50215afb4308e973fb95757f865e9aabd` | `a929fbf33edd9321961174dd9623b18beb86e51963697ff86e699cd580739b63` |

### C.3 `SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection` (U4)

169 lines of macro, 26 value claims, 1 picture. A document in view mode, a paragraph P that lays
out as two lines:
1. A drag leaves "ond paragraph" selected in P with no caret, P the focus. Shift with each
   movement key of a Mac's keyboard is a command then, and no other key is.
2. Shift+Right twice extends by two characters; Shift+Left seventeen times takes the moving end
   past the end the drag began at, which stays.
3. Shift+Option+Right and Left go by word.
4. Shift+End, Shift+Down (picture `image_0`: the Docs window in view mode; P's two lines
   selected from "ond paragraph" to the text's end, no caret anywhere), a copy takes what the
   keys left, Shift+Home, Shift+Up.
5. Shift+Cmd+Down, Up, Right go to the text's end, its start, the line's end.
6. A movement key with no Shift, Backspace, Cmd+A and typing change nothing.
7. On a PC's keyboard the chords are a PC's (Shift+Ctrl+Right, Shift+Ctrl+End) and a Mac's are
   none.
8. A click on P ends the selection: P is the focus still, the hand still names it, and
   Shift+Right is no command and selects nothing.
9. In edit mode a caret's Shift+Right selects from the caret, as before.

| shot | dpr 1, mouse and finger | dpr 2, mouse and finger |
|---|---|---|
| image_0 | `36ed2abdeeb6d3883ab3a7028afbd1fc2cedca36a6065a1645f388d59572f9ab` | `91503eee5b640af67236aa4fadb85e4c57aaed638441bfbc9bd78ffea709f039` |

---

## Appendix D. Start prompt for the executing session

```
Execute the plan
Fizzygum/docs/plans/keys-to-the-focus/keys-to-the-focus-plan.md,
cold and unattended. Workspace: /Users/davidedellacasa/code/Fizzygum-all (three sibling git
repositories: Fizzygum, Fizzygum-tests, Fizzygum-builds). You have no context but the files.
Nobody is there to answer a question: where the plan says stop and report, write the report
and stop.

FIRST
1. Read /Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md, Fizzygum/CLAUDE.md and
   Fizzygum-tests/CLAUDE.md. Their rules bind you.
2. Read the plan whole. Its §0.5 is your protocol. Its §6.1 holds the owner's eight rulings
   and its §6.2 what the plan chose under them, which the owner has read: nothing waits for
   the owner.
3. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. Expect clean repositories at or
   after Fizzygum 9f5fe643 and Fizzygum-tests c66ad9f51b (the plan's own directory and its
   lines in docs/BACKLOG.md and docs/plans/unification-survey-plan.md may be uncommitted in
   Fizzygum: commit exactly those first, alone, as
   "Docs: the plan for keys going to the focus, and undo taking back a delete"). If the
   source moved since, a patch may not apply: the plan's §7 says what to do, and names are
   the authority, not line numbers.

THEN execute §7's units in order: U0, U1, U2, U3, U4, U5. One unit is one commit in each
repository it touches (U0 commits nothing). U1 to U4 each close on a green `fg presuite`;
U5, docs only, on the arc's one green `fg gauntlet` and a green `fg doc-narration`. Launch
each long run in the background with a log, never piped, never polled in a loop. Apply the
patches in the plan's `patches/` directory from each repository's ROOT (`git apply --check`
first, `git status --short` after: run elsewhere, git apply skips every path and says
nothing), then READ what you applied against Appendix B. LOOK at every new and every
recaptured picture.

GRANTS (the owner's, for this run)
1. COMMIT each unit when its gate is green, without asking (U1 to U4: `fg presuite`; U5:
   `fg gauntlet` and `fg doc-narration`): `git commit -F <file>`, on master, the plan's
   suggested message or a truer one, your own trailers. NEVER PUSH.
2. The numbers the patches move, each with its dated reason beside it as the patch words
   it, all in buildSystem/check-complexity-ratchets.js: WorldWdgt's method ceiling 163 to
   164 (U1) and 164 to 165 (U3), Widget's 422 to 421 (U1) and 421 to 423 (U2), the raises
   under the standing ruling of 2026-11-16. No other ceiling, record or baseline moves; if
   a gate asks for one, stop and report.
3. No gate rule is weakened, exempted or marker-silenced.
4. References. Capture the three new tests', each in its unit, on both pointers at dpr 1
   and 2, and compare their data hashes with Appendix C. Recapture the inspector tests the
   plan names, on both pointers at dpr 1 and 2: three tests in U1 and the same three in U2
   (4 pictures each time), ten tests in U4 (29 pictures); hold each unit's result to the
   plan's measurement with prototype/check-moved-references.js --unit=uN. A recapture also
   rewrites the `.js` record of those tests' other shots, pixels and names unchanged:
   commit those as they come. NO other reference is captured: any other picture that
   moves, and any other test that fails, is a finding. Stop and report it.
5. Existing tests and the two serialization scripts are edited as the four tests patches
   do, and no further: the reads of the removed set, the names of the removed methods, a
   Shift argument, prose. The harness is not edited.
6. Docs are part of the units: the comments the patches carry, each unit's docs patch,
   U5's BACKLOG, ledger and survey edits, the archive move, and the memory note the close
   updates.

LIMITS
- Never push. Never `git stash`. Never edit Fizzygum-builds. Never aim a recursive delete
  at Fizzygum-builds/latest/js/tests. Never edit a source, a test or a gate while a build,
  a suite or a gauntlet runs.
- Build what the plan designs and nothing of its §10 (rejected) or §11 (filed): no key on
  a document's item, no Enter, Escape or typing on a selected item, no copy or paste of a
  widget, no compatibility shim for an old file.
- Two fix shapes failing for one fault: stop and report, do not try a third.
- A `fg presuite` or `fg gauntlet` that fails on something this plan did not touch (a
  machine hog, a browser that did not launch, a leg failing alone on an unrelated test):
  read CLAUDE.md's "Long ops" section, run `fg killz`, run it once more. A second failure
  of the same thing is a finding: stop and report.
- A long run that `fg` refuses at once (exit 2) because the legacy screensaver is running
  is no failure and no finding: run the kill its refusal prints, and launch the run again.
  The owner's standing word, every time it happens.
- The suite at `--speed=normal` fails three tests before and after this arc (filed in
  docs/BACKLOG.md under "One line each"). They are not yours to fix.

AT THE END (U5): the four audits by test name, BACKLOG and the survey, `fg doc-narration`,
ONE `fg gauntlet`, then the close as U5's step 6 words it (the archive move, the memory
note, its commit), and no push. Your final report is the arc's review: the commits of each
repository, the gauntlet's verdict line, what the plan did not foresee (also written as the
plan's "As built" section), and anything you stopped on.
```
