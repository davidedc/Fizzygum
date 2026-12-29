# A command is a row of a command table

> **ARCHIVED 2026-12-29 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U1 to U5 in one unattended session
> (Opus), by Appendix D's prompt with D1 = B (U4 ran: the menu's eight alignment and fitting rows read in plain words)
> and D2 = A (a window saved by an older build is refused in words, no loader map): this plan committed (Fizzygum
> `faf3930e`), U1 (Fizzygum `e00d0206`, Fizzygum-tests `8b885534b4`), U2 (Fizzygum `56b8815c`, Fizzygum-tests
> `f8dfd6e9a2`), U3 (Fizzygum `da92b63d`, Fizzygum-tests `8b9c65ff5f`), U4 (Fizzygum `da42d18f`, Fizzygum-tests
> `b78bd2a8b6`), then this close. The living rules are `docs/architecture/toolbars.md` (its property-tool rows, §8 for
> writing one). What the plan did not foresee is under "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(100s) dpr1:PASS(486s) script:PASS(380s) apihold:PASS(672s) dpr2:PASS(510s) webkit:PASS(601s) apps:PASS(117s) parts:PASS(93s) menusweep:PASS(31s) pinsweep:PASS(9s) graph:PASS(16s) selftests:PASS(1802s) paint:PASS(468s) tiernaming:PASS(549s) settle:PASS(861s) capstone:PASS(540s) refs:PASS(120s) revisits:PASS(496s) census:PASS(13s) serialization:PASS(146s) storage:PASS(536s) islandtruth:PASS(471s) vmtruth:PASS(537s) finger:PASS(793s) dpr2-script:PASS(347s) webkit-script:PASS(414s) paint-script:PASS(391s) tiernaming-script:PASS(389s) settle-script:PASS(790s) capstone-script:PASS(371s) revisits-script:PASS(377s) storage-script:PASS(327s) islandtruth-script:PASS(357s) vmtruth-script:PASS(340s) total=3609s (2026-12-29 11:09:24)`

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-28 on Fizzygum `6384c0c0` and Fizzygum-tests `91c4678d07` (682 SystemTests).
No source, test or gate of the working trees was changed to write it. What it claims was
measured twice: first on today's build, through a page plant that stood a command table in
front of the seventeen tool classes; then on the plan's own edits, applied to a scratch copy
of both repositories and taken, unit by unit, through the build, every static gate, a presuite
per unit, each new test on every axis a leg plays, a plant for every row and fact, and one
gauntlet on the last unit with nothing running beside it (§5, Appendix A). Those edits are
beside this file as patches (`patches/`), with the two new tests (`new-test/`). Every claim
below is marked MEASURED (a run or a probe of this authoring, its log named), READ (the code,
at the line cited) or UNVERIFIED.

**WHAT THIS IS.** The first slice of the unification survey's §6, "a command is declared once"
(`docs/plans/unification-survey-plan.md`): the text's commands and the toolbars' property
tools. The owner picked it on 2026-12-28 with the code's architecture as the reason, and ruled
its shape the same day (§6, R1 to R6). Two questions are still the owner's (§6.2: D1 and D2).

**MANDATE.** Remove the second declaration, do not soften it. Today "Bold" is written in two
places that must agree: a class of its own for the toolbar's cell (`BoldButtonWdgt`: its hover
words, what its subject must offer, its toggle, when it is lit) and a row of the text's menu
with an action of its own on the text class (`StringWdgt.toggleWeight`, and a tick reading a
third thing). The same holds for italic, the three alignments and the font. After this arc
what a command IS stands once, in one row of a command table, and each of the two surfaces
reads it its own way: a toolbar's cell through the one cell class, a text's menu through one
builder. It reuses what exists and adds no second of anything: the table shape and its one
reader are the creators' (`ProductCatalog` and the product tables, the arc before this one),
a menu's row is still the menu's one record (`CommandSpec`), and the toolbar cell, its
dimming, its overflow row and the subject funnel are untouched. Seventeen tool classes and
four methods of the text class go, the tools' base becomes the one cell class, and three
small classes arrive (a reader and two tables).

**WHAT A PERSON CAN MEET CHANGE** (each is in §6 as a ruling or a decision, or in §5 as a
measurement):

1. Units 1 and 2 change nothing on a toolbar or in a menu (MEASURED: no toolbar or menu
   picture of the suite moves, §5.3 and §5.5).
2. Unit 3 gives each command ONE wording (ruled, R5). In a text's menu the font row reads
   "Change font" where today "Font", and loses its hover words "pick a font"; the three
   horizontal alignment rows read "Align left", "Align center", "Align right" where today
   each starts with a typed arrow.
3. Unit 4, only if the owner answers D1 so: the five other rows of that menu that start with
   a typed arrow (the three vertical alignments, "Expand to fill", "Shrink to fit") lose
   theirs too, so the menu's rows read alike.
4. In the developer's menus a property tool is named by its command: "bold button" as today,
   and "useful snippets button" where today "templates button" (the cell's hover words were
   already "useful snippets").
5. In an inspector and in the code browser the seventeen tool classes and their base are no
   longer listed, and `CommandCatalog`, `CoreCommands`, `AuthoringCommands` and
   `CommandButtonWdgt` are. An inspector on a text lists four fewer methods.
6. A window with a property toolbar (a Docs Maker, a sheet's window, a paint window) saved
   to a file by a build before unit 1, and a saved world showing one, is refused in words by
   the build after it and nothing lands (MEASURED, §5.10): the file names tool classes that
   are gone. Whether a loader should map the old names is the owner's (D2).

**WHAT THE SURVEY'S §6 ALSO NAMED, AND THIS PLAN DOES NOT DO** (each with its reason, §10):

- "A widget lists its commands." The rows stand in a TABLE, not on the subject's class (ruled,
  R1): one command acts on several kinds of subject (bold: a text, and the style of a sheet's
  selected cell), which are told apart by what each offers.
- "The existing `CommandSpec` grows into that record." A command's row is a plain object in a
  table and holds no subject; a menu's row for a command is still a `CommandSpec`, made from
  the command's row for one subject (§4.2).
- The keyboard. The chord table (`CaretWdgt.chordVerbs`) maps a chord to a verb of the CARET
  and is already data; no text command has a chord today (READ, §1.5). It is left alone
  (ruled, R6).
- The other menus. `addMenuItem` is called on 297 code lines in 34 files today (MEASURED,
  the survey's own command); this slice converts the six rows of the text's menu that have a
  toolbar cell and removes the Fonts menu's loop, and leaves 293 lines in 35 files, three of
  them the catalog's own. §11 files what a second slice would be.
- The overflow menu's picture of a cell (a photograph of a throwaway copy). It works unchanged
  with the one cell class and is filed (§11).

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

Fizzygum is a CoffeeScript GUI framework: windows, a desktop, drag and drop and live editing
tools, all painted on one canvas. There are three sibling repositories under
`/Users/davidedellacasa/code/Fizzygum-all`: `Fizzygum` (the source and the build),
`Fizzygum-tests` (the SystemTest suite and its harness) and `Fizzygum-builds` (generated,
never edited). There is no module system: every class is a global in a file of its own name,
its source shipped as text and compiled in the browser. Sources are partitioned into PARTS
(`Fizzygum/buildSystem/parts.json`): `core` is in every build; `authoring` (the Makers, their
toolbars, the icons) is a part that production loads only on demand, and core may not name a
class of a part without an existence test. A test is a macro that drives the running world
and compares screenshots byte for byte, or asserts values. Everything is run through the
wrapper `/Users/davidedellacasa/code/Fizzygum-all/fg` (`fg` alone prints its commands). Read
the three `CLAUDE.md` files first: the workspace's, `Fizzygum/CLAUDE.md`,
`Fizzygum-tests/CLAUDE.md`.

### 0.2 The arcs this one stands on

- **Toolbar rosters as data** (survey §5a, closed 2026-12-27,
  `docs/archive/toolbar-rosters-as-data/`) and **every stock toolbar cell is a row of the
  product table** (§5b, closed 2026-12-27, `docs/archive/stock-cells-as-product-rows/`). A
  CREATOR (a cell that hands out a widget) is a row of a product table, read by
  `ProductCatalog`, shown by one class, `CreatorButtonWdgt`. This plan does for the toolbars'
  OTHER kind of cell, the property tool, what those did for creators, in the same shape. Read
  `docs/architecture/toolbars.md` §5 (property tools) and §6 (creators) before the design.
- **The command panel unification** (`docs/archive/command-panel-unification-plan.md`, its
  §8). Its rulings bound this design: no second record class beside a menu row's record; no
  icons on every menu row; no overflow menu that tracks its toolbar live. §10 (its items 2, 9 and 10) says how each
  is respected.
- **The two-mode tests** (`docs/archive/two-mode-tests-plan.md`) and the scripting API. A
  press reaches the content's public SETTER, which names the result (`setBold true`), so a
  program has one path too. This plan keeps that: a row names the setter, and the toggle (the
  setter called with the opposite of what the subject holds) is the row's, stated once.

### 0.3 What stands today (READ at Fizzygum `6384c0c0`; MEASURED where a run is named)

- A text toolbar shows ten cells, a sheet toolbar twelve, the paint toolbox an undo and a redo
  cell, and the Docs Maker's info page one more (`TextToolbarWdgt.coffee:28`,
  `SheetToolbarWdgt.coffee:12`, `PaintToolbarWdgt.coffee:53`, `InfoDocs.coffee:85`). Each is
  an instance of one of sixteen classes, `new BoldButtonWdgt`, under one base,
  `EditorContentPropertyChangerButtonWdgt`, with `AlignButtonWdgt` between the base and the
  three alignments: seventeen files, 476 lines beside the base's 172.
- A text's own menu (a right-click in developer mode) shows, among its rows, "Font" (which
  opens a menu of nine fonts), "Bold", "Italic", "← Align left", "∸ Align center" and
  "→ Align right", the last five ticked while the text has that state
  (`StringWdgt.coffee:1681` to `:1715`).
- A press on the Bold cell and a press on the Bold row both end in `StringWdgt.setBold`, by
  two routes that share nothing: the cell's `_actOn` calls `subject.setBold not subject.isBold`
  (`BoldButtonWdgt.coffee`), the row calls `StringWdgt.toggleWeight` (`:1785`), which does the
  same flip in its own words. The cell is lit by `isBold is true`; the row is ticked by
  `drawsBold`.

### 0.4 The reframes (read these before the design)

1. **A command is not a widget's member.** The survey wrote "a widget lists its commands".
   But "bold" is asked of a text and of a `SheetCellStyle`, "align left" of a text, of a
   sheet's cell and of a widget standing in a document's column, "undo" of whatever the world
   says an undo acts on. What makes something a subject is what it OFFERS (a `setBold`, an
   `alignLeft`), never its class. So a command's row stands in a table of commands, and the
   table lives in the PART of what its rows name, exactly as a product's row does.
2. **A row is not a menu row's record.** A menu's row (`CommandSpec`) is bound: one menu, one
   target, one label. A command's row is unbound: what the command is, whoever is asked. The
   ruling "no parallel record class beside the one record" is about a second CLASS of bound
   records; here a plain table row is the SOURCE a bound record is made from, for a subject,
   by one builder (`CommandCatalog.addRowTo`). Nothing is stated twice, and no class is added
   beside `CommandSpec`.
3. **One class for sixteen tools makes "is it there" the wrong question.** Today a reader can
   tell a tool that shows a state from one that shows none by asking whether its class has the
   method (`tool.isActiveTool?`). With one class every cell has every method, so a reader that
   told tools apart that way needs a second answer (`showsAState`). The toolbar's overflow
   menu was the one such reader (MEASURED, §5.2: with the answer left out, every overflow row
   reserved a tick, and NOT ONE test of the suite noticed).
4. **A table that replaces classes owes a test per row.** Sixteen classes were each "tested"
   by existing. A row with another row's setter in it is wrong in a way no gate reads. A
   reach instrument over the whole suite (§5.4) showed that no test pressed the italic, the
   format-as-code, either font-size or the fewer-decimals cell, and none pressed the menu's
   "Align left" row: on TODAY's tree too. The two new tests are where a plant in any row
   fails, and the plan's proof is one plant per row and fact (Appendix A.3).
5. **The menu's rows point at a class.** A menu row made from a command dispatches to
   `CommandCatalog`, a class, with the text as an argument, so that the text class gains no
   member. A pinned menu is a widget a person can duplicate and a world file can hold, so the
   copy and the saved file were probed (§5.6) and are now held by a test and by a check of
   the serialization rig.

### The words this plan uses

- **Command**: one thing a person asks of what they are working on ("bold", "align left",
  "undo"). Its NAME is what a person reads: a cell's hover words, a menu row's label.
- **Row**: a command's one entry in a command table, a plain object keyed by the name.
- **Cell**: a toolbar's button for a command, an instance of `CommandButtonWdgt`.
- **Subject**: what a command would act on now (a text, the style of a sheet's selected cell,
  a stack element's layout spec, what an undo acts on). A cell finds it at each press; a
  menu's row has it bound.
- **Face**: the icon a cell is drawn by. A menu's row shows the command's words, never a face.
- **State**: what a cell is lit for and a menu row ticked for ("this text is bold").
- **Plant**: a small script injected into the built page (`--prelude=`) that breaks one fact,
  to see which test notices.

---

## 0.5 Cold-execution protocol

1. Read the three `CLAUDE.md` files and this plan to the end of §9 (an appendix when a step
   names it). Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`: the three
   repositories must be clean EXCEPT this plan's own files (the plan's folder, and the edits
   of `docs/BACKLOG.md` and `docs/plans/unification-survey-plan.md`, all under
   `Fizzygum/docs/`), Fizzygum at `6384c0c0` (one commit ahead of origin: docs, the owner's to
   push), Fizzygum-tests at `91c4678d07`, 682 SystemTests. If either repository has moved,
   stop and report: the patches are cut against those two commits.
2. Two things are asked of the owner before the run: §6's D1 and D2. The start prompt
   (Appendix D) carries both answers. With no answer to D1 in the prompt, run U1 to U3 and
   U5, and leave U4 out. D1 = C or D2 = B is not something this plan runs: stop and report,
   since each sends the plan back to its author (§6.2).
3. Commit the plan first, as its own commit of Fizzygum (docs only: `git add docs/plans
   docs/BACKLOG.md`), so the units' commits hold only their own changes.
4. Take the units in order: U1, U2, U3, (U4), U5 (§7). For each code unit: apply the unit's
   patches from each repository's ROOT (`git -C <repo> apply --check <patch>` first, then
   without `--check`; `git apply` run from inside another repository's tree skips every path
   and exits 0), read `git -C <repo> status --short` against the counts §7 states, build,
   capture the references §7 lists for the unit, run
   `node <the plan's folder>/prototype/check-moved-references.js --unit=uN` (every moved
   picture is one the plan measured, with its hash, and no other), LOOK at each new picture,
   run the unit's plants and its other checks, then `fg presuite`. §7 writes every command
   out whole, with its paths. A unit closes on a green presuite and is ONE commit per
   repository.
5. A picture that moves and is not in the unit's list is a FINDING, never something to
   capture over: stop, look at it (`fg diffpage <test>`), find the cause. The same for a gate
   number that is not the one §7 states.
6. After the last unit, one `fg gauntlet` with nothing running beside it closes the run and
   precedes the push. NEVER PUSH: the push is the owner's.
7. Names are the authority; line numbers drift. Grep a method's name before trusting a line
   number cited here.

---

## 1. The mechanism as it stands (READ at Fizzygum `6384c0c0`; names are the authority)

### 1.1 A property tool: a class per tool under one base

`src/authoring/EditorContentPropertyChangerButtonWdgt.coffee` (an `IconWdgt`) is the base of
"the little icon buttons of the text and sheet toolbars". Its header states THE FAMILY
CONTRACT, "a SUBJECT, a VERB, ONE REFUSAL":

- `verb: undefined` on the base, named once by each subclass, as data: "the name of the one
  method or field a subject must offer for me to act on it" (`BoldButtonWdgt`:
  `verb: "setBold"`; `DecreaseFontSizeButtonWdgt`: `verb: "originallySetFontSize"`, the size
  it steps from).
- `_styleSubject: -> world.editorStyleSubject ToolbarWdgt.hostWindowOf @`: the style the
  editor focus hands over, within the window the toolbar works for.
- `_subjectOfferingMyVerb`: that style when it offers the verb (`subject?[@verb]?`), else
  undefined.
- `hasSomethingToActOn: -> not @destroyed and @_subjectOfferingMyVerb()?`, read by the cell
  the tool stands in for its dimming.
- `activated`: `Refusal.saidBy @, (=> @_actOn subject) if subject?`. THE ONE REFUSAL: a tap on
  the cell and a toolbar overflow row both arrive here.
- `_actOn: (subject) -> subject[@verb]()`, overridden where the act is more than calling the
  verb.

Each of the sixteen instantiated subclasses then says, in code, four or five things:

```coffee
class BoldButtonWdgt extends EditorContentPropertyChangerButtonWdgt
  toolTipMessage: "bold"
  verb: "setBold"
  _actOn: (subject) ->
    subject.setBold not subject.isBold
    return
  createAppearance: -> new BoldIconAppearance @
  isActiveTool: ->
    @_subjectOfferingMyVerb()?.isBold is true
```

Its hover words, what a subject must offer, its act, its face, the state it is lit for. The
font-size pair each hold a ladder of nine `if`s (`IncreaseFontSizeButtonWdgt`,
`DecreaseFontSizeButtonWdgt`); the decimals pair add or take one; `FormatAsCodeButtonWdgt`
flips the font between the mono stack and Arial; `ChangeFontButtonWdgt` opens a menu of the
nine fonts and ticks the current one; `SliderInCellButtonWdgt` enters a slider as a sheet
cell's source; `FillColorButtonWdgt` asks the cell's style to pick a fill;
`TemplatesButtonWdgt` launches the snippets window and has no subject.

Three of them resolve another subject:

- `AlignButtonWdgt` (the base of the three alignments): `_subjectOfferingMyVerb` answers
  `super() ? @_activeStackSpecOfMyFocus()`. A text and a sheet cell's style align
  themselves (`alignLeft`); a widget standing in a document's column is aligned through its
  layout spec (`subject.element.alignInStack @horizontalAlignmentName`).
- `UndoButtonWdgt` and `RedoButtonWdgt`: `world.undoSubject ToolbarWdgt.hostWindowOf @`,
  while its can-reader (`canUndo`, `canRedo`) answers true.

Who makes them: `TextToolbarWdgt._toolbarItems` (ten `new …ButtonWdgt` lines),
`SheetToolbarWdgt._toolbarItems` (twelve), `PaintToolbarWdgt._toolbarItems`
(`[new UndoButtonWdgt, new RedoButtonWdgt, …]`), `InfoDocs` (`new TemplatesButtonWdgt`).

### 1.2 The text's menu: six rows, four methods of the text class

`StringWdgt._addTextMenuEntries` and `_addAlignmentAndFittingMenuEntries`
(`src/basic-widgets/StringWdgt.coffee`):

```coffee
menu.addMenuItem "Font", @, "fontsMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "pick a font", enablement: editable
menu.addMenuItem "Bold", @, "toggleWeight",
  reflection: MenuRowReflectionSpec.tickWhen @, "drawsBold", true, "Bold"
menu.addMenuItem "Italic", @, "toggleItalic",
  reflection: MenuRowReflectionSpec.tickWhen @, "drawsItalic", true, "Italic"
…
menu.addMenuItem "← Align left", @, "alignLeft",
  reflection: MenuRowReflectionSpec.tickWhen @, "currentHorizontalAlignment", AlignmentSpecHorizontal.LEFT, "← Align left"
```

and the methods those rows name, which nothing else in the sources calls:

- `toggleWeight: -> @setBold not @isBold` and `toggleItalic: -> @setItalic not @isItalic`:
  the cell's toggle, written a second time.
- `fontsMenu: (menuItem, targetWidget) ->`: builds a `MenuWdgt` titled "Fonts" with a row per
  entry of `StringWdgt.fontStackMenuEntries()`, each ticked by `currentFontName`. The font
  CELL builds the same menu from the same list in `ChangeFontButtonWdgt`.
- `setFontNameFromMenu: (ignored, ignored2, theNewFontName) -> @setFontName theNewFontName`:
  "THE MENU ADAPTER", whose comment is the tree's one statement of why a menu action has
  ignored slots. Six comments in `src`, one in a gate and one doc point at it by name.

A menu row is dispatched as `target[action].call target, menuItem, subjectOfAction, arg1,
arg2` (`ButtonWdgt`), and ticked by a `MenuRowReflectionSpec`: `tickWhen(source, readerName,
value, label, {readerArguments, announcedBy})`, whose `holds()` is
`@source[@readerName]((@readerArguments ? [])...) is @whenValue`.

### 1.3 The readers that tell tools apart by their class

- `OverflowChevronButtonWdgt` (the menu a too-narrow toolbar opens for its hidden cells)
  gives a row a tick only for a tool that shows a state, and asks by existence:
  `reflection = if tool.isActiveTool? and cell.holdsActiveTool?`. A font or font-size tool's
  class has no `isActiveTool`, so its row reserves no tick.
- The tests find or make a tool by its class (`w instanceof BoldButtonWdgt`,
  `new AlignLeftButtonWdgt`), and the menu sweep finds the font cell so (§5.2 counts them).

### 1.4 The gates that read this shape

- `buildSystem/check-scripting-api-statements.js`: a class that states a `verb:` must also
  state the program's call for it (its `VERB_UNSTATED` rule). Only the tool classes state one.
- `buildSystem/check-layering.js`: a settling call made from a private method needs a
  `settling-call-sanctioned:` marker, and their count has a ceiling, 36. Six of the markers
  are the tools' `_actOn`s.
- `buildSystem/check-menu-actions.js`: every `addMenuItem` names an action its target has,
  with parameters the dispatch fills.
- `fg menusweep` fires every reachable menu row and fails on a throw.

### 1.5 The keyboard (left alone)

`CaretWdgt.chordVerbs` is a table already: per keyboard family, a chord and the verb of the
CARET it runs (`"Meta+z": "undo"`, `"Meta+a": "selectAll"`, the word and line jumps and
deletes). No chord names bold, italic, an alignment or the font. Undo's chord reaches the
caret's `undo`, or `WorldWdgt.focusVerbForKey` when no caret is live; the undo CELL reaches
`world.undoSubject`. They agree on the subject, and the keys' route was settled by its own arc
(`docs/archive/keys-to-the-focus/`).

---

## 2. Why it is shaped this way

- **A cell holds a widget, and a widget is an instance of a class.** A toolbar's roster is a
  list of widgets it constructs (`_toolbarItems`), so each tool was written as a small class,
  and what the tools share was lifted into their base: the subject funnel, the one refusal,
  and `verb`, the first fact of a tool to be stated as DATA (READ: the base's header, "which a
  subclass names once, as data"). The other facts of a tool (its act, its face, its state, its
  words) stayed code, a method or a field per class. This arc finishes the move `verb` began.
- **A menu row's target is the widget the menu is about.** The text's menu calls methods of
  the text (`toggleWeight`, `fontsMenu`) because that is what a row dispatches to, and ticks
  by readers on that same widget. A toolbar's tool acts on a subject it FINDS at each press.
  The two were written against different ends of the same setter and share nothing above it.
- **They are made to agree by tests, not by construction.** `macroMenuRowKeepsTheSelection`
  presses the menu's Bold and reads both Bold tools as lit. That holds Bold. Nothing held
  italic, or an alignment, the same way (MEASURED, §5.4).
- **The creators showed the shape.** A toolbar's creators were a class per product too
  (`docs/archive/toolbar-rosters-as-data/`, its §1.1), until 2026-12-27: they became rows of
  a product table read by one catalog and shown by one class, the table living in the part of
  what its rows name. The property tools are the same problem one seat to the right.

---

## 3. The design, by unit (the code is in `patches/`; Appendix B walks each patch)

### 3.1 U1: a property tool is a row of a command table

**Three classes arrive.**

`src/CommandCatalog.coffee` (core): THE ONE READER OF THE COMMAND TABLES, as `ProductCatalog`
is of the product tables. All statics:

| Static | What it answers |
|---|---|
| `tables()` | `[CoreCommands]`, plus `AuthoringCommands` when that class is in the page |
| `rowOf(name)` | the command's row, from the first table that has an own row of that name |
| `needOf(row)` | what a subject must offer: the method called, the setter of a flag or a choice, the field a step is taken from |
| `canBeAskedOf(name, subject)` | the subject offers that, and answers true to the row's `onlyWhile` |
| `perform(name, subject)` | the row's act done on the subject (public: a press calls it at event time) |
| `showsAState(name)` | whether the command shows a state at all (a `flag`, or a `lit`) |
| `isOnFor(name, subject)` | whether that state is on for the subject |
| `choicesOf(name)`, `chosenFor(name, subject)`, `choose(name, subject, value)` | a `choice`'s list of `[value, label]`, the current value, a value set |

`src/CoreCommands.coffee` (core), the whole table:

```coffee
@rows: ->
  "change font": {choice: {title: "Fonts", of: (-> StringWdgt.fontStackMenuEntries()), field: "fontName", set: "setFontName"}}
  "bold": {flag: {field: "isBold", set: "setBold"}}
  "italic": {flag: {field: "isItalic", set: "setItalic"}}
  "format as code": {flag: {field: "fontName", set: "setFontName", onValue: "monoFontStack", offValue: "justArialFontStack"}}
  "increase font size": {steps: {from: "originallySetFontSize", by: ((size) -> CoreCommands.fontSizeAbove size), to: "setFontSize"}}
  "decrease font size": {steps: {from: "originallySetFontSize", by: ((size) -> CoreCommands.fontSizeBelow size), to: "setFontSize"}}
  "align left": {does: "alignLeft", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.LEFT}, orInAStack: "LEFT"}
  "align center": {does: "alignCenter", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.CENTER}, orInAStack: "CENTER"}
  "align right": {does: "alignRight", lit: {field: "horizontalAlignment", is: AlignmentSpecHorizontal.RIGHT}, orInAStack: "RIGHT"}
  "undo": {does: "undo", subject: "undoSubject", onlyWhile: "canUndo"}
  "redo": {does: "redo", subject: "undoSubject", onlyWhile: "canRedo"}
```

with the two font-size ladders as statics below it (`fontSizeAbove`, `fontSizeBelow`: the two
classes' `if` chains, moved whole).

`src/authoring/AuthoringCommands.coffee` (the authoring part):

```coffee
@rows: ->
  "fill color": {does: "pickFillColor"}
  "fewer decimals": {steps: {from: "decimalsShown", by: ((places) -> places - 1), to: "setDecimals"}}
  "more decimals": {steps: {from: "decimalsShown", by: ((places) -> places + 1), to: "setDecimals"}}
  "slider in cell": {does: "enterSource", with: ["new SliderWdgt 1, 100, 50, 1"]}
  "useful snippets": {launches: TemplatesApp}
```

**A row states ONE ACT**, of five kinds, which between them are every tool's `_actOn`:

| Key | The act | Was |
|---|---|---|
| `does` (+ `with`) | the subject's method called, with these arguments | the default `_actOn`; an alignment; undo; the fill; the slider |
| `flag` `{field, set, onValue, offValue}` | the field flipped between two values through its setter | bold, italic, format as code |
| `steps` `{from, by, to}` | a field read, the next value computed, a setter handed it | the font-size pair, the decimals pair |
| `choice` `{title, of, field, set}` | one value of a list | the font |
| `launches` | an app's class: a command with no subject | the snippets window |

and beside the act: `lit` (the state a `does` shows), `subject` (whose the subject is where
it is not the style the focus hands over), `onlyWhile` (a query of the subject that must
answer true) and `orInAStack` (an alignment's second kind of subject).

**Two rules of the meta-system the tables obey** (READ: `AppCatalog.entries` says why, and the
product tables obey the same): `rows` is a METHOD, and each row is written on ONE LINE. The
meta-system compiles each class member's body alone, and a continuation line or a field
starting on the next line does not survive that. A recipe that is more than one expression is
a static of its table, named by the row through the class (`CoreCommands.fontSizeAbove`).

**Why two tables, and where each lives.** Core may not name a class of a part.
"useful snippets" names `TemplatesApp`, an authoring class, so its row cannot stand in core;
the sheet cell's four commands are offered only by the authoring part's toolbars. The text's
commands and the undo pair must be core's, because unit 2 has the text's menu read them and
a text is core. `CommandCatalog.tables` asks for the part's table behind an existence test,
so on a page where the authoring part is absent or not fetched yet its commands are simply
not on offer (MEASURED on the production and the appliance trees, §5.7).

**The one class left.** `EditorContentPropertyChangerButtonWdgt.coffee` is renamed
`CommandButtonWdgt.coffee` (`git mv`: ruled, R2). It is made for ONE command:

```coffee
constructor: (@commandName) ->
  throw new Error "CommandButtonWdgt: no command is named " + @commandName  unless @_row()? and @_faceRow()?
  super()
  @toolTipMessage = @commandName
  @drawsFaceInToolMarkBox = true if @_faceRow().inTheMarkBox
```

(the `@commandName` parameter is assigned before `super()` runs, which is what lets the icon
base ask for the appearance, the command's face, as it constructs). It keeps the funnel, the
refusal, the dimming and the look exactly as the base had them, and asks the catalog where a
subclass used to answer: `hasSomethingToActOn`, `activated`, `isActiveTool`, and for a
`choice` the menu it opens. It holds the FACES, a static table keyed by the command's name
(ruled, R3):

```coffee
@faces: ->
  "change font": {face: ChangeFontIconAppearance}
  "bold": {face: BoldIconAppearance}
  …
  "fill color": {face: PaintBucketIconAppearance, inTheMarkBox: true}
```

A face is an icon class of the authoring part, which core's table cannot name, and only a
cell draws it. `CommandButtonWdgt.cellsFor ["bold", "italic", …]` makes a toolbar's cells, so
a toolbar's roster is a list of names:

```coffee
# TextToolbarWdgt
CommandButtonWdgt.cellsFor ["change font", "bold", "italic", "format as code", "increase font size", "decrease font size"]
```

**The one reader that asked by existence** gets the second answer (reframe 3):
`OverflowChevronButtonWdgt` reads
`reflection = if tool.isActiveTool? and (tool.showsAState?() ? true) and cell.holdsActiveTool?`,
so a tool of another family that has `isActiveTool` and no `showsAState` (a paint tool's
cell) is treated as today.

**What goes:** the seventeen class files; `verb`, `_actOn`, `_offersMyVerb`,
`_subjectOfferingMyVerb` and the three subclasses' own subject code, folded into one
`_subjectNow` that reads the row.

**The gates** (each a consequence, none shaping the design):

- `check-scripting-api-statements.js` loses its `verb:` clause and its `VERB_UNSTATED` rule:
  no class states a verb any more, and the one cell class states the calls of all its
  commands' acts in its header (`# scripting API calls: …`). Its unstated-classes budget goes
  41 to 40.
- `check-layering.js`: the settling-call marker ceiling goes 36 to 30. Six `_actOn`s are gone,
  and the act is `CommandCatalog.perform`, a public method called at event time, which needs
  no marker. Its self-test's plant is re-pointed at a method that still exists.
- `docs/architecture/lint-and-static-checks.md`, `toolbars.md` §5.2 and §8,
  `visual-design-system.md` and `widget-authoring-guidelines.md` say the new shape in the
  present tense.

**The tests** (§5.2): every test that named a tool's class names its command; the
menu sweep finds the font cell by `commandName`; three tests' pictures of the code browser and
of a find's listing are recaptured (the class lists changed); one test gains an assertion
(the overflow tick, reframe 3); one test is new (`macroEachCommandCellDoesItsOwnAct`, Appendix
C.1).

### 3.2 U2: the text's menu builds its command rows from the table

`CommandCatalog` gains the menu half:

```coffee
@addRowTo: (menu, commandName, subject, opts = {}) ->
  label = opts.label ? CommandPanelWdgt.rowLabelOfValue commandName
  if @rowOf(commandName).choice?
    menu.addMenuItem label, CommandCatalog, "openChoiceFromMenu", arg1: commandName, arg2: subject, closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: opts.toolTip, enablement: opts.enablement
  else
    reflection = if @showsAState commandName then MenuRowReflectionSpec.tickWhen CommandCatalog, "isOnFor", true, label, readerArguments: [commandName, subject], announcedBy: subject
    menu.addMenuItem label, CommandCatalog, "performFromMenu", arg1: commandName, arg2: subject, toolTip: opts.toolTip, reflection: reflection, enablement: opts.enablement

@performFromMenu: (ignored, ignored2, commandName, subject) -> @perform commandName, subject
@openChoiceFromMenu: (menuItem, ignored, commandName, subject) ->   # the values, each ticked by chosenFor, opened beside the row
@chooseFromMenu: (ignored, subject, value, commandName) -> @choose commandName, subject, value
```

and the text's menu reads:

```coffee
CommandCatalog.addRowTo menu, "change font", @, label: "Font", toolTip: "pick a font", enablement: editable
CommandCatalog.addRowTo menu, "bold", @, enablement: editable
CommandCatalog.addRowTo menu, "italic", @, enablement: editable
…
CommandCatalog.addRowTo menu, "align left", @, label: "← Align left", enablement: editable
```

- The row's TARGET is the class `CommandCatalog` and its subject an argument, so the text
  class gains no member for a command (reframe 5). `check-menu-actions.js` accepts a class as
  a target as it stands (MEASURED: the build's gate passes with no edit).
- The TICK reads the catalog (`isOnFor`, `chosenFor`) with the command and the subject as the
  reader's arguments, announced by the subject: the same reading the cell's light makes.
- The ENABLEMENT stays the menu's own answer (`StringWdgt._editingRowEnablement`: an edit, so
  greyed in view-mode content). The catalog does not decide it.
- `opts.label` and `opts.toolTip` keep today's words in this unit, so no menu pixel moves
  (ruled, R5: nothing visible changes until the last small unit).
- **What goes from `StringWdgt`:** `toggleWeight`, `toggleItalic`, `fontsMenu`,
  `setFontNameFromMenu`. "THE MENU ADAPTER" note moves to `CommandCatalog.performFromMenu`,
  and the comments and the doc that pointed at the old method follow it.
- A cell's own Fonts menu (the font cell opens one too) stays the cell's: it is late-bound to
  whatever the subject is when a row is pressed, where a text menu's is bound to its text. The
  two are two small loops over the ONE list (`CommandCatalog.choicesOf`).
- **The tests:** three tests call `setBold`/`setItalic` where they called the menu's toggles
  by code; ten inspector tests' pictures are recaptured (an inspector on a text lists four
  fewer methods); one test is new (`macroTextMenuRowsAreTheToolbarsCommands`, Appendix C.2);
  the serialization rig gains one check
  (`world.pinnedTextMenu.commandRowsActAfterSnapshot`).

### 3.3 U3: one wording per command

`StringWdgt` stops handing its rows words of its own, and `addRowTo` loses `opts.label` and
`opts.toolTip`, which nothing then passes:

```coffee
CommandCatalog.addRowTo menu, "change font", @, enablement: editable
CommandCatalog.addRowTo menu, "align left", @, enablement: editable
```

A menu's row says the command's name as a row words it (`CommandPanelWdgt.rowLabelOfValue`:
"Change font", "Align left"), the words its cell says on hover. The tests that find those
rows by their words name the new ones, and their pictures of the menu are recaptured (§5.8
lists both).

### 3.4 U4 (only on D1 = "all plain"): the menu's other arrowed rows

The three vertical alignments and the two fitting rows are not commands of the table (no
toolbar shows them) and stay hand-written rows of the text class. Their labels lose the typed
arrow: "Align top", "Align middle", "Align bottom", "Expand to fill", "Shrink to fit". A
label is data a test finds its row by and a paragraph leaves rows out by
(`SimpleTextWdgt.addWidgetSpecificMenuEntries`), so every mention goes at once (§5.9).

### 3.5 U5: close

Docs only: this plan's folder to `docs/archive/`, the ledger, the survey's §6, then the one
gauntlet.

---

## 4. The argument

### 4.1 Why a table, and not members of the subject's class

The owner ruled it (R1). The reasons, for whoever reads this later: a command has several
kinds of subject and one name; a table is the shape the creators already took, so a person
who has read one catalog has read both; and a row on the text class would make core's text
the owner of what a sheet's cell is asked. The cost is one indirection: "what does Bold do?"
is answered by reading a row and the catalog's five-armed `perform`, not a five-line method.
`toolbars.md` §5.2 is where that reading is taught.

### 4.2 Why this is not a second record class

`CommandSpec` is the record of one menu row. The rulings of the command-panel arc refuse a
second class of such records. A command's row is not one: it has no label of its own beyond
its key, no target, no subject, and it is not a class. `addRowTo` makes the ONE record from
it. If rows were to grow per-surface facts (a menu-only label, a chord), that would be the
moment to ask whether the one record should grow instead; U3 removes the only per-surface
fact this slice had (`opts.label`).

### 4.3 Why the catalog is the menu row's target

Three shapes were weighed. (a) The text keeps one generic action,
`performCommandFromMenu`: a member on the text class for what is not the text's business,
and the same again on every future subject. (b) The row's target is the subject and its
action the row's setter: a `flag` is a toggle, which no setter is, so the toggles would stay
on the text. (c) The catalog is the target and the subject an argument: nothing is added to
any subject, and the toggle is stated once. (c) is what the patches are. Its one new risk, a
class as a menu row's target in a copied or saved menu, was measured and is now held (§5.6).

### 4.4 Why the faces are not in the rows

A face is an icon class of the authoring part. Core's table cannot name it, and a second
"faces of core commands" table in the part would be keyed by the same names anyway. One table
of faces on the one class that draws them is the smallest true statement (ruled, R3). A
command with a row and no face cannot be made into a cell, and says so by name.

### 4.5 Why the wording waits for its own unit

"Nothing visible changes until the last small unit" (ruled, R5) lets units 1 and 2 be judged
by the strongest check there is: NO picture of a toolbar or a menu may move. Had the words
changed in unit 2, its ten inspector pictures and the menu pictures would have moved
together, and a wrong tick would have hidden among right words.

### 4.6 Why now

The creators' arc left the toolbars with one kind of cell as data and the other as classes,
side by side in the same roster method. The 5a and 5b plans, their gates and their tests are
fresh, and this plan reuses their shape, their scripts and their proof method unchanged.

---

## 5. What was measured

Every number here is a run of this authoring, its log or its program named. The proving
workspace was a scratch copy of both repositories at `6384c0c0` / `91c4678d07` (real git
clones under `Fizzygum-tests/.scratch/`, their own build, their own `fg` with its own temp
directory), each unit committed and tagged there (`u1` to `u4`). Appendix A.2 has every
run's line.

### 5.1 The premise, on today's build: one class and sixteen rows do what seventeen classes do

Before any edit, a page plant (`prototype/first-prototype/rows-plant.js`, riding
`--prelude=`) EMPTIED the seventeen tool classes on today's build (it deleted every member
each declares, 81 members) and answered for all of them from a table of sixteen rows through
one generic implementation on their base. The classes kept their names, so that the tests
that find a cell by its class still found it.

- The whole suite on that page: **682 tests, 1 failed**, the plant installed in 8 of 8
  shards (`COMMAND_ROWS installed 16 rows; 81 members removed from 17 classes`).
- The one failure is a picture: `macroFindInCodeFromASelectedName` `image_5`, a bubble that
  counts the classes declaring `createAppearance`, a member the plant had deleted from the
  tool classes. No behaviour differed.

So what the seventeen classes say is data. What the prototype could NOT say, and the proof
then found, is §5.2 and §5.4.

### 5.2 Who reads a tool by its class

- **Tests.** At the base commit 41 tests (69 of their files) name a tool's class, and one
  script, the menu sweep. After U1 none does (MEASURED:
  `git grep -l -E '(Bold|Italic|…|Templates|Align)ButtonWdgt|EditorContentPropertyChanger'`
  over the tests repository at each tag). With U1's source alone and the tests untouched, 45
  of 682 tests fail (`u1-suite-0`); with the tests' edits, 3 fail, each by a picture of a
  class list (§5.3).
- **Product code.** Four readers ask a tool what it can do by whether it HAS a method
  (READ, each at the tag `u2`): `GlassBoxBottomWdgt` (`isActiveTool?() ? false`,
  `hasSomethingToActOn?() is false`), `ToolVariantNumberWdgt`
  (`tool?.isActiveTool? and tool.lightsAToolCell?()`), and `OverflowChevronButtonWdgt` twice
  (`tool.isActiveTool? and … cell.holdsActiveTool?`,
  `tool.hasSomethingToActOn? and cell.holdsToolWithNothingToActOn?`). Three of them call the
  method they tested for and act on its ANSWER, so one class for every tool changes nothing
  for them. The overflow menu's tick is the one that acted on the method's EXISTENCE: with
  one class, every overflow row would reserve a tick.
- **That fault, and that nothing saw it.** A plant making every command say it shows a state
  (`plants/every-command-shows-a-state.js`): the whole suite, **682 tests, 0 failed**. So U1
  gives the cell its answer (`showsAState`), the overflow reader asks it, and
  `macroOverflowRowOfADimmedToolIsDisabled` gains the claim "a row carries a tick only where
  its command shows a state", which that plant fails (expected the six state commands, found
  the font sizes among them).

### 5.3 U1 on the scratch copy

- The build and every static gate pass. Two gate numbers move, both DOWN, each with its dated
  reason in the gate's file: the layering gate's sanctioned settling calls 36 to 30; the
  scripting-API statements gate's unstated-classes budget 41 to 40, with its `verb:` clause
  removed (no class declares a `verb:` any more). Each gate's self-test was edited with it
  and passes (the build's first gate runs every self-test).
- Pictures: 3 tests, 5 shots, 20 reference pictures replaced, none added (5 shots, two
  pointers, two densities). Each is a list of classes or a count of them (§7, U1, step 6). No
  picture of a toolbar or of a menu moves: the cells' pixels are the same.
- The presuite, 13 legs: `PRESUITE OK — static:PASS(216s) dpr1:PASS(114s) script:PASS(139s) apps:PASS(119s) parts:PASS(96s) menusweep:PASS(23s) pinsweep:PASS(13s) graph:PASS(25s) paint:PASS(128s) refs:PASS(1s) census:PASS(18s) serialization:PASS(179s) fracplane:PASS(9s) — total 5m51s`.

### 5.4 What no test pressed: the reach instrument

A table that replaces classes is only as good as the tests that press its rows. An
instrument (`plants/reach-instrument.js`: no fault, it wraps the catalog's statics and
prints which test reaches which row, and how) rode the whole suite on the tree of U2:
683 tests, 0 failed, 0 gate lines, installed in 16 of 16 shards. Counting the tests that
PERFORM each command, and leaving out the new test that U1 adds:

| Command | Tests that perform it | Of them, by the menu's row |
|---|---|---|
| bold | 11 | 3 |
| italic | 2 | 2 |
| format as code | 0 | |
| increase font size | 0 | |
| decrease font size | 0 | |
| align left | 1 | 0 |
| align center | 4 | 3 |
| align right | 3 | 2 |
| change font (a value chosen) | 4 | 1 |
| undo | 15 | |
| redo | 6 | |
| fill color | 1 | |
| fewer decimals | 0 | |
| more decimals | 1 | |
| slider in cell | 1 | |
| useful snippets | 1 | |

So, on TODAY's tree: no test presses the italic cell (its two are the menu's row), the
format-as-code cell, either font-size cell or the fewer-decimals cell, and no test presses
the menu's "Align left" row. The same instrument on the tree of U1, where only a cell reads
the catalog (`logs/u1-reach.log`: 682 tests, 0 failed; its two gate lines are the
instrument's own, on the probe page and at boot, in no test), adds: no test reads an italic
or a format-as-code cell as LIT. A class per tool hid this: each class "worked" by existing.
With rows, a wrong setter in the italic row would pass the whole suite.

The first plant runs said the same from the other side, before the new tests existed
(`logs/u1-row-plants.log`, `logs/u2-menu-row-plants.log`): of 53 row plants, 45 were seen by
some test, 1 was reached and NOT noticed, and 7 were reached by no test at all; of the menu's
11 row plants, 1 was reached by no test (align left). The two new tests (Appendix C) are
where those plants now fail, and with them every one of the 81 plants is seen failing by a
named test (§5.11, Appendix A.3).

### 5.5 U2 on the scratch copy, and the two new tests on every axis

- The build and every static gate pass with no number moved. `check-menu-actions` reads a
  row whose target is a class as it stands.
- With U2's source and before any capture: 683 tests, 10 failed, each by a picture of an
  inspector opened on a text (`u2-suite-1`). Pictures: 10 tests, 29 shots, 116 reference
  pictures replaced, none added; in every one what moves lies within the inspector's member
  list, three rows tall (MEASURED: the changed box of each of the 29 shots). No picture of a
  menu or of a toolbar moves: the menu's rows read as before, by `opts.label`.
- The presuite, 13 legs: `PRESUITE EXIT=0 OK — static:PASS(193s) dpr1:PASS(151s) script:PASS(125s) apps:PASS(116s) parts:PASS(97s) menusweep:PASS(24s) pinsweep:PASS(8s) graph:PASS(14s) paint:PASS(148s) refs:PASS(1s) census:PASS(10s) serialization:PASS(169s) fracplane:PASS(15s) total=351s (2026-12-28 21:11:51)`.
- Each new test alone on each of the thirteen axes a leg plays (mouse and finger at dpr 1 and
  2, by script, on the virtual clock, WebKit, WebKit under a finger at dpr 2, at
  `--speed=normal`), three times: `AXIS MATRIX OK: 78 plays, 2 test(s) × 13 axes × 3`.
- Each new test leaves the world as it found it: followed by
  `SystemTest_macroAnalogClockInspectEdit` under the mouse, a finger, by script and both,
  exit 0 and no `WORLD_INVENTORY_` line, eight runs of eight.

### 5.6 A menu row whose target is a class: a copy, and a saved world

A row made from a command dispatches to `CommandCatalog`, a CLASS, with the text as an
argument, and its tick reads the class. A pinned menu can be duplicated and saved, so
(`prototype/probe-pinned-text-menu-copy-and-snapshot.js`, on the all-eager page):

- a pinned text menu's COPY has rows that still act on the text and tick with it;
- a world snapshot holding the pinned menu and its pinned Fonts menu loads back, and the
  loaded menus' rows act on the LOADED text and tick with it. A file writes the class as
  `{"$wk": "class:CommandCatalog"}` and the text by reference.

MEASURED again on the last unit's tree: the probe's 12 lines, every one ok
(`prototype/results/u4-pinned-menu-copy-and-snapshot.txt`). It is now held twice: the new test presses a row of a copy, and the
serialization rig's `world.pinnedTextMenu.commandRowsActAfterSnapshot` saves and loads
(Appendix C.3). That check's own plant (a file that does not name the catalog by its class
key) makes the rig exit 1 with that one mismatch and no other: MEASURED on the last unit's tree, the rig's world section alone (`--sections=world`): exit 0 and
no `MISMATCH]` line; under the plant, exit 1 and 1 such line, `world.pinnedTextMenu.commandRowsActAfterSnapshot`.

### 5.7 The trees the suite never plays: production and the appliance

Core's `StringWdgt` now builds menu rows from a catalog that asks for a table of the
AUTHORING part, which production loads only on demand and the appliance does not ship. So
each tree was built directly (`--profile homepage`, `--profile lean`), its own boot smoke run
(`--production`, `--lean`), and a text's menu built and pressed on it
(`prototype/probe-text-menu-without-authoring.js`): `AuthoringCommands` is undefined in the
page; the menu has its six command rows; Bold, Italic and Align right act and tick; the
font's row opens nine fonts, and Georgia sets and ticks; nothing fetched the authoring part.

MEASURED again on the last unit's tree (`prototype/apply/profiles-probe.sh`, a direct build of each
profile): the production tree (`--profile homepage`) builds, its boot smoke (`smoke-boot-headless.js --production`) exits 0 with 55 `[PASS]` lines and no `[FAIL]`, and the text-menu probe's 10 lines are all ok;
the appliance tree (`--profile lean`) builds, its boot smoke (`smoke-boot-headless.js --lean`) exits 0 with 10 `[PASS]` lines and no `[FAIL]`, and the text-menu probe's 10 lines are all ok.

`fg homepage` is NOT that probe's tree: it puts the dev build back when it ends. It is the
executor's check (U5, step 1) because its boot smoke is what a production tree must pass.

### 5.8 U3 on the scratch copy

- Source: 4 files. Tests: ten tests name the rows by the new words (16 files).
- With the edits and before any capture: 684 tests, 12 failed, 0 gate lines, 16 of 16 shards, each by a picture of a text's
  menu; eight of the twelve hold a menu the test opens on the way to something else (a find's
  row, a run row, an attach target), which is why they are not among the ten whose words
  changed.
- Pictures: 12 tests, 20 shots, 80 reference pictures replaced, none
  added. In each, only the four rows' words move, inside the menu (MEASURED: the changed box
  of each shot at dpr 1 is at most 92 pixels wide and lies within the menu); one shot also
  loses the font row's hover words.
- After the captures: under the mouse, 684 tests, 0 failed, 0 gate lines, 16 of 16 shards; under a finger, 665 tests, 0 failed, 0 gate lines, 16 of 16 shards. The edited tests on every axis:
  `AXIS MATRIX OK: 130 plays, 10 test(s) × 13 axes × 1`.
- The presuite, 13 legs: `PRESUITE EXIT=0 OK — static:PASS(232s) dpr1:PASS(109s) script:PASS(123s) apps:PASS(120s) parts:PASS(99s) menusweep:PASS(27s) pinsweep:PASS(12s) graph:PASS(25s) paint:PASS(123s) refs:PASS(1s) census:PASS(17s) serialization:PASS(178s) fracplane:PASS(18s) total=362s (2026-12-28 22:25:41)`.

### 5.9 U4 on the scratch copy (D1 = B)

- Source: 3 files (`StringWdgt`, `SimpleTextWdgt`, `MACRO-PATTERNS.md`), five labels.
  Tests: 11 tests name the rows by the new words.
- With the edits and before any capture: 684 tests, 7 failed, 0 gate lines, 16 of 16 shards, each by a picture of a text
  box's menu (eleven shots under the mouse).
- Pictures: 7 tests, 11 shots, 44 reference
  pictures replaced, none added. LOOKED at, all eleven at dpr 1: the five rows' words move;
  and the menu is 2 or 3 pixels narrower along its whole height (its right edge at x = 824
  before and 822 after in one test, 1259 and 1256 in another), its widest row having been an
  arrowed one, so its scroll thumb, its chevrons and a menu opened beside it sit that much
  to the left. Six of the eleven show the menu's top with none of the five rows in view, and
  move by that shift alone.
- After the captures: under the mouse, 684 tests, 0 failed, 0 gate lines, 16 of 16 shards; under a finger, 665 tests, 0 failed, 0 gate lines, 16 of 16 shards. The edited tests on every axis: `AXIS MATRIX OK: 143 plays, 11 test(s) × 13 axes × 1`.
- The presuite, 13 legs: `PRESUITE EXIT=0 OK — static:PASS(218s) dpr1:PASS(112s) script:PASS(139s) apps:PASS(120s) parts:PASS(94s) menusweep:PASS(25s) pinsweep:PASS(13s) graph:PASS(15s) paint:PASS(115s) refs:PASS(0s) census:PASS(18s) serialization:PASS(175s) fracplane:PASS(9s) total=336s (2026-12-28 22:59:41)`.

D1's option C (every arrow stays, a row stating a `mark`) was built on the scratch copy only
far enough to photograph it (`review/`): it is NOT proven, and choosing it sends this plan
back to its author.

### 5.10 A file saved before, opened after (D2)

A Docs Maker (ten property tools on its docked text bar), a sheet's window (twelve) and a
paint window (an undo and a redo cell) were each saved as a widget file, and a world showing
the three as a snapshot, by the build of the base commit; then opened on the build of the
last unit (`prototype/probe-old-file.js`, `prototype/results/old-file-*.txt`).

- Each widget file is REFUSED IN WORDS and lands nothing: "Cannot load this file: it uses
  BoldButtonWdgt, … which this build does not have" (the paint window's: "UndoButtonWdgt,
  RedoButtonWdgt"). The desktop holds the same thirteen widgets before and after; no error.
- The world snapshot is refused the same way: "This world snapshot cannot be loaded here: it
  uses … which this build does not have. Your desktop has been left as it was."

That is the loader's standing answer to a file naming a class the build lacks
(`Deserializer`), and the owner's standing rule is that a saved file owes no compatibility.
It is still a thing a person can meet, so it is D2 (§6.2).

### 5.11 The last tree: every plant, the audits, the patches, the rehearsal, the gauntlet

- **Every plant.** `plant-check.js` on the tree of the last unit:
  `PLANT CHECK OK: 81 plants, each seen failing by its claim`.
- **The audits on the touched tests** (`prototype/results/touched-tests.txt`,
  60 tests): each exits 0. Tier naming: `✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 60 tests; [K]-positive coverage reported above.`. Settle: `✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 60 tests.`. Capstone: `✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout schedules during paint across 60 tests.`.
- **The patches reproduce the tags.** `patches/` was cut from the proving clones' tags; each
  unit's two patches, applied to a fresh worktree of the unit before, give the tag's tree in
  every file outside the reference pictures: `PATCHES PROVED: u1 u2 u3 u4 reproduce the proving clones' trees`.
- **The rehearsal.** A second workspace of fresh clones at the two base commits, with this
  plan's folder committed first as the run will have it, took §7's steps unit by unit from
  the patches alone, by the plan's own programs at the plan's own paths: apply, build,
  capture, `check-moved-references`, the plants, the followers, the axis matrix, the finger
  suite, the presuite. After each unit's captures its tree equalled the proving clone's tag
  in every source, every test's text and every reference's name:
  YES for each of the four (Appendix A.2 has every line whole). Then, on the tree of each unit:
  - U1: `PLANT CHECK OK: 62 plants, each seen failing by its claim`; `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3`; the finger suite at dpr 1, 664 tests, 0 failed;
    `PRESUITE EXIT=0 OK`, its 13 legs PASS in 396 s
  - U2: `PLANT CHECK OK: 81 plants, each seen failing by its claim`; `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3`; the finger suite at dpr 1, 665 tests, 0 failed;
    `PRESUITE EXIT=0 OK`, its 13 legs PASS in 386 s
  - U3: `PLANT CHECK OK: 81 plants, each seen failing by its claim`; `AXIS MATRIX OK: 130 plays, 10 test(s) × 13 axes × 1`; the finger suite at dpr 1, 665 tests, 0 failed;
    `PRESUITE EXIT=0 OK`, its 13 legs PASS in 413 s
  - U4: `PLANT CHECK OK: 81 plants, each seen failing by its claim`; `AXIS MATRIX OK: 143 plays, 11 test(s) × 13 axes × 1`; the finger suite at dpr 1, 665 tests, 0 failed;
    `PRESUITE EXIT=0 OK`, its 13 legs PASS in 410 s
  - U5, before the gauntlet: `HOMEPAGE EXIT=0 OK`, the three audit gates exit 0 on the touched
    tests, `fg doc-narration` OK.
- **The gauntlet**, once, on the rehearsal's last tree with nothing running beside it:
  `GAUNTLET EXIT=0 OK`, its 34 legs PASS, none run twice, in 3712 s (62 minutes; Appendix A.2 has
  the line whole).

---

## 6. Decisions

### 6.1 Ruled by the owner, 2026-12-28 (each was the author's recommendation)

| | The ruling | Where the plan does it |
|---|---|---|
| R1 | A command's row stands in a TABLE of commands, not on its subject's class | §3.1, §4.1 |
| R2 | All sixteen property tools become rows, the undo pair and "useful snippets" included; the one class left is renamed `CommandButtonWdgt` | U1 |
| R3 | A command's face is stated in a table of faces in the authoring part, keyed by the command's name; core's row holds no icon | U1, §4.4 |
| R4 | The text's menu builds Bold, Italic, the three alignments and the Fonts menu from the same rows | U2 |
| R5 | Nothing a person sees changes until the arc's last small unit, which gives each command ONE wording | U3, §4.5 |
| R6 | The keyboard's chord table stays as it is; the font-size steps and the decimals' one-more, one-fewer move into the command table | §1.5, U1 |

### 6.2 Still the owner's (the start prompt carries the answers)

**D1. A text box's menu after unit 3.** As ruled, the three horizontal alignment rows lose
their typed arrow. The same menu holds five more rows that start with one, which are not
commands of the table (no toolbar shows them): "↑ Align top", "⍿ Align middle",
"↓ Align bottom", "←→ Expand to fill", "→← Shrink to fit". The review page shows each choice
beside today (`review/index.html`; a paragraph's menu shows only the horizontal three, so it
reads the same under A and B).

| | The choice | What a person meets | What it costs |
|---|---|---|---|
| A | As ruled and no more (U3 only) | In a text box's menu: three plain rows ("Align left", …) above five that start with an arrow | Nothing more. The menu reads unevenly |
| **B** | **All eight rows plain (U3, then U4). Recommended** | The eight alignment and fitting rows read alike, in words only. The menu is 2 or 3 pixels narrower: its widest row was an arrowed one | U4: five labels, in three source files and eleven tests, proven on the scratch copy (§5.9). The three vertical alignments' arrows draw very small today (LOOKED, `review/`) |
| C | Every arrow stays; an alignment's arrow becomes a fact of its command's row (`mark`), which a menu's row starts with | Only "Font" changes, to "Change font" | A command then has two wordings again, one per surface, stated in one row. A prototype exists (`prototype/apply/u3-src.py marks`) and is NOT proven: about an hour of proof before U3 could run this way |

**D2. A window saved to a file before this arc.** A Docs Maker, a sheet's window or a paint
window saved before unit 1 holds its toolbar's property tools by their old class names, and
so does a saved world that shows one. The build after unit 1 refuses each such file in words
and lands nothing (MEASURED on all four, §5.10: "Cannot load this file: it uses
ChangeFontButtonWdgt, BoldButtonWdgt, … which this build does not have"; a world file adds
"Your desktop has been left as it was"). Today's build opens them. The arc that made the
creators rows (`docs/archive/toolbar-rosters-as-data/`, 2026-12-27) met the same case for the
creators' cells and the owner ruled it so (its D4), under the standing rule that a saved file
carries no compatibility obligation; this one reaches more files, since every Docs Maker,
sheet and paint window has such a toolbar.

| | The choice | What a person meets | What it costs |
|---|---|---|---|
| **A** | **Refused in words, as that arc's D4. Recommended** | A file with one of those windows, saved by an older build, does not open; the message names the classes | Nothing |
| B | The loader maps each old class to a `CommandButtonWdgt` of its command | Such a file opens | A table of sixteen dead names in shipped code and a loading rule that exists for them alone: the loader has no renaming of classes today (READ: `Deserializer`). Not designed or proven here |

### 6.3 Settled by the author, told to the owner (say if any should be otherwise)

- A property tool's name in the developer's menus is its command's ("bold button"), so the
  snippets cell reads "useful snippets button" where it read "templates button".
- The statements gate loses its rule about `verb:`, since no class states a verb any more
  (§3.1). The one cell class states every command's call in its header instead.
- Unit 3 drops the font row's hover words, "pick a font": the row now reads "Change font".
- The new test of unit 1 lists the commands the tables state, so a row added later fails it
  until someone has written what a press of it must do (§5.4).

---

## 7. The units

One unit is one commit in each repository it touches. U1 to U4 each close on a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite`; U5, docs only, on the run's one green
`fg gauntlet`. The start prompt grants each commit on that green gate, and no push. The order
is U1, U2, U3, (U4), U5, and each needs the one before. **U4 is run only if the start prompt
says D1 = B.**

Where a step gives a path that starts with `Fizzygum/` or `Fizzygum-tests/`, it is relative to
the workspace root, `/Users/davidedellacasa/code/Fizzygum-all` (`ROOT`). `PLAN` stands for
`Fizzygum/docs/plans/commands-as-rows`. Write each path out in a command.

**If a patch does not apply** (`git apply --check` fails: the tree moved since `6384c0c0` /
`91c4678d07`): do not force it. Read Appendix B, which says for each file what changes and
why, re-read each method it names in the tree you have, and make the same change by hand.
Then diff your result against the patch's intent hunk by hunk.

**Two numbers of two gates move in U1, and no other in the run** (the patch carries both,
each with its dated reason: Appendix B.1). The layering gate, run alone, reads
`36/36 settling call(s) sanctioned` before U1 and `30/30` after; the scripting-API statements
gate reads `budget 41` before and `budget 40` after. The complexity ratchet, the stinks, the
dead-method, the part-edges, the menu-actions and the docs gates pass with no number
adjusted (MEASURED on the proving clones). Two gates print a NOTE that invites a tighter
number (`method-categories`, `call-separation`): they print it today too, and neither is
this run's to act on (§11). If a gate asks for anything else, stop and report.

**A command's working directory.** "From `Fizzygum-tests`" means: change to
`/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests` in the same command. Give
`--prelude=` and `--tests-repo=` absolute paths, written out. The plan's own programs are run
from the workspace root, by their path: each finds the tests repository beside the `Fizzygum`
folder above it and loads its Puppeteer from there.

**A unit's pictures.** No unit adds a picture: every picture a unit touches is REPLACED, and
each unit names the tests. For those tests, from the workspace root:
`sh Fizzygum/docs/plans/commands-as-rows/prototype/capture-both.sh /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests /tmp --from=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/commands-as-rows/prototype/results/uN-pictures.txt`
(it runs `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with
`--pointer=finger`, one test after another, each with a log under `/tmp`, and prints one line
a test: `<name> mouse rc=0 finger rc=0`; about a minute and a half a test, so run it in the
background). Build first: a capture refuses a stale build. Any non-zero is a finding. Then
`node Fizzygum/docs/plans/commands-as-rows/prototype/check-moved-references.js --unit=uN`
holds what moved to the plan's measurement, hash by hash: expect its last line to begin
`OK — `. A capture also rewrites the `.js` record of a test's other shots, pixels and names
unchanged: commit those as they come. Then LOOK at each replaced picture at dpr 1 under the
mouse beside what the step says it shows: `fg diffpage <names> --dprs=1` BEFORE the capture
shows each against its old reference, and after it the `.png` beside each reference's `.js`
is the picture.

**A unit's plants.** Every row of the tables and every fact of the menu half is held by a
plant (Appendix A.3 lists each with the test and the claim it fails):
`plant-check.js --unit=u1` plays U1's; from U2 on, with no `--unit`, it plays every one. A
plant that leaves its test PASSING means the piece is not in your tree, or is held by
nothing: stop and report.

### U1. A property tool is a row of a command table

Both repositories.

1. From the Fizzygum repository root: `git apply --check` then `git apply`, for
   `docs/plans/commands-as-rows/patches/u1-fizzygum.patch`. From the Fizzygum-tests root: the
   same for `../Fizzygum/docs/plans/commands-as-rows/patches/u1-tests.patch`.
   `git status --short` after it: Fizzygum, 4 lines `??`, 18 lines `D`, 42 lines `M`; Fizzygum-tests,
   1 line `??`, 75 lines `M` (`??` is the new test's folder, one line).
2. Read what you applied against Appendix B.1, and `src/CommandCatalog.coffee`'s header, which
   is the reference for what a row may state.
3. Build: `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` in
   the background. Expect `BUILD EXIT=0 OK`. A green build prints no gate's own line, so read
   the two moved numbers by running each gate alone, from the Fizzygum repository root:
   `node buildSystem/check-layering.js` (its last line holds
   `30/30 settling call(s) sanctioned`) and
   `node buildSystem/check-scripting-api-statements.js` (it prints
   `48 classes own a gesture hook: 6 state their calls, 2 say why they have none, 40 state neither (budget 40) -- OK`).
   The gates this unit could trip, each of which must pass with no number adjusted beyond
   those two: `check-part-edges` (core names the authoring part's table only behind
   `AuthoringCommands?`), the dead-method gate (every static of the catalog has a caller),
   `check-menu-actions`, the syntax gate (each row of a table is ONE line: a row broken over
   two does not survive the meta-system's compile, and this gate is what says so).
4. The follower of the new test, BEFORE any whole-suite run (§8): from `Fizzygum-tests`,
   `node scripts/run-sequence-headless.js SystemTest_macroEachCommandCellDoesItsOwnAct SystemTest_macroAnalogClockInspectEdit > /tmp/followers.log 2>&1`.
   Exit 0 (the new test takes no picture), and `grep -c WORLD_INVENTORY_ /tmp/followers.log`
   prints 0.
5. The pictures. Capture ("A unit's pictures", above) the three tests of
   `PLAN/prototype/results/u1-pictures.txt`. Then `check-moved-references.js --unit=u1`:
   expect its last line to begin `OK — `, under a line that reads
   `unit u1, expected: 20 pictures added (0 a new test's), 20 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
6. LOOK at them. Five shots move, each by a list of classes that lost eighteen names (the
   seventeen tool classes and their base) and gained four (the catalog, the two tables, the
   one cell class). At dpr 1 under the mouse:
   - `macroCodeBrowserWalksPackageClassCategoryMethod` `image_1`: the code browser's list of
     core's classes around the selected "Point" stands six pixels higher (two classes joined
     core before it, `CommandCatalog` and `CoreCommands`);
   - `macroFindInCodeFromASelectedName` `image_2` and `image_3`, and
     `macroFindInCodeInUserModeAndWithNoReceiver` `image_3`: the grey thumb of one list's
     scroll bar stands three pixels from where it stood, and nothing else moves;
   - `macroFindInCodeFromASelectedName` `image_5`: the bubble reads "106 classes declare
     "createAppearance"" where it read 121.
   Under a finger every hash is the mouse's but that last shot's, which differed under a
   finger before this plan too.
7. Every axis, the new test: from the workspace root,
   `node Fizzygum/docs/plans/commands-as-rows/prototype/axis-matrix.js --tests-repo=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests --times=3 --at-once=8 SystemTest_macroEachCommandCellDoesItsOwnAct > /tmp/u1-matrix.log 2>&1`
   in the background. Its last line: expect `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3`.
8. The plants:
   `node Fizzygum/docs/plans/commands-as-rows/prototype/plant-check.js --tests-repo=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests --unit=u1 > /tmp/u1-plants.log 2>&1`
   in the background (about six minutes). Its last line: expect
   `PLANT CHECK OK: 62 plants, each seen failing by its claim`.
9. The followers (§8), the new test then `SystemTest_macroAnalogClockInspectEdit`: under the
   mouse, under a finger, and each again with `--drive=script`. Exit 0 and no
   `WORLD_INVENTORY_` line each time. Then the whole suite under a finger at dpr 1, which no
   presuite leg plays (§8's row, about three minutes, in the background): `failed: 0`.
10. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in
    the background. Expect `PRESUITE EXIT=0 OK`.
11. Commit both repositories. Suggested messages:

    Fizzygum:

    ```
    A property tool is a row of a command table, shown by one cell class

    The seventeen property-tool classes are gone. What each one said -- its hover
    words, what its subject must offer, its act, the state it shows -- is one row
    of a command table: CoreCommands (a text's style, the undo pair) in core,
    AuthoringCommands (a sheet cell's tools, the snippets window) in the authoring
    part. CommandCatalog is their one reader. The one cell class left,
    CommandButtonWdgt (was EditorContentPropertyChangerButtonWdgt), is made for a
    command by its name; its face stands in a table of faces of its own, in the
    authoring part, since core cannot name an icon of a part.

    A toolbar names its commands in a list; the font-size ladder, the code-font
    flip and decimals one fewer or one more are rows, not buttons.

    Nothing a person sees changes. A toolbar overflow row ticks only for a command
    that shows a state, as before: the cell says which its command is.

    Gates: the scripting-API statements gate loses its `verb:` clause (no class
    declares one any more; the cell states the calls of all its commands' acts),
    its unstated-classes budget 41 to 40; the layering gate's settling-call marker
    ceiling 36 to 30 (six `_actOn`s gone: the act is CommandCatalog.perform, public).
    ```

    Fizzygum-tests:

    ```
    Tests find a property tool by its command; each command's cell is pressed

    A property tool is found and made by its command's name
    (`w.commandName is "bold"`, `new CommandButtonWdgt "bold"`), not by a class
    per tool: the seventeen classes are one. The menu sweep finds the font cell
    the same way.

    New: macroEachCommandCellDoesItsOwnAct presses each text command's cell on a
    paragraph, on a sheet's selected cell and (an alignment) on a widget standing
    in a document's column, the expected style written out press by press. No
    test pressed the italic, format-as-code, font-size or fewer-decimals cells
    before, or read one of them as lit. It also writes out the tables' roster,
    so a row added later fails there until a test presses it.

    macroOverflowRowOfADimmedToolIsDisabled also holds that an overflow row
    carries a tick only where its command shows a state.

    Recaptured: three tests' pictures of the code browser and of a find's
    listing (the class lists lose the seventeen tool classes and gain the three
    tables' classes; fifteen fewer classes declare createAppearance), on both
    pointers and both densities.
    ```

### U2. The text's menu builds its command rows from the table

Both repositories.

1. Apply `patches/u2-fizzygum.patch` and `patches/u2-tests.patch` as in U1's step 1.
   `git status --short`: Fizzygum, 16 lines `M`; Fizzygum-tests, 1 line `??`, 6 lines `M`.
2. Read what you applied against Appendix B.2. In `StringWdgt.addWidgetSpecificMenuEntries`
   the six rows read `CommandCatalog.addRowTo menu, "<command>", @, …`, and the class holds no
   `toggleWeight`, `toggleItalic`, `fontsMenu` or `setFontNameFromMenu`:
   `git -C /Users/davidedellacasa/code/Fizzygum-all/Fizzygum grep -n -E 'toggleWeight|toggleItalic|setFontNameFromMenu' -- src buildSystem`
   prints nothing.
3. Build (as U1's step 3). Expect `BUILD EXIT=0 OK`, the two numbers as after U1.
   `check-menu-actions` accepts a class as a row's target as it stands (MEASURED).
4. The follower of the new test before any whole-suite run: as U1's step 4, with
   `SystemTest_macroTextMenuRowsAreTheToolbarsCommands`. Exit 0, no `WORLD_INVENTORY_` line.
5. The pictures. Capture the ten tests of `PLAN/prototype/results/u2-pictures.txt` (about
   fifteen minutes, in the background). Then `check-moved-references.js --unit=u2`: expect
   `OK — ` under `unit u2, expected: 116 pictures added (0 a new test's), 116 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
6. LOOK at them. Twenty-nine shots move, every one an inspector opened on a TEXT, whose
   member list is four names shorter (`toggleWeight`, `toggleItalic`, `fontsMenu`,
   `setFontNameFromMenu`). In each, the list's rows around the same selected member stand a
   few pixels from where they stood (a list scrolled to a member shows it at an offset that
   follows the list's length), the list's scroll thumb with them, and nothing outside the
   member list moves. Under a finger the hash is the mouse's but in three shots, which
   differed under a finger before this plan too
   (`macroInspectorCodePaneRunsAgainstItsSubject` `image_1` and `image_3`,
   `macroMultilineTextInputScrollsWell` `image_2`).
7. Every axis, the new test: as U1's step 7 with
   `SystemTest_macroTextMenuRowsAreTheToolbarsCommands`: expect
   `AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3`.
8. The plants, every one:
   `node Fizzygum/docs/plans/commands-as-rows/prototype/plant-check.js --tests-repo=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests > /tmp/u2-plants.log 2>&1`
   in the background (about eight minutes). Expect
   `PLANT CHECK OK: 81 plants, each seen failing by its claim`.
9. A saved menu's rows (§8's row): from `Fizzygum-tests`,
   `node scripts/serialization-roundtrip-headless.js --sections=world > /tmp/u2-rig.log 2>&1`:
   exit 0, last line `SERIALIZATION RIG OK (all expectations met)`. Then the same with
   `--prelude=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/commands-as-rows/prototype/plants/rig/a-file-does-not-name-the-catalog.js`:
   exit 1, and `grep -c 'MISMATCH\]' ` on its log prints 1, the line naming
   `world.pinnedTextMenu.commandRowsActAfterSnapshot`.
10. The followers on the four combinations, and the whole suite under a finger at dpr 1, as
    U1's step 9.
11. `fg presuite` in the background. Expect `PRESUITE EXIT=0 OK`.
12. Commit both repositories. Suggested messages:

    Fizzygum:

    ```
    A text's menu builds its command rows from the command tables

    A text's own menu showed bold, italic, the three horizontal alignments and
    the font by six rows of its own, each with its own action on the text class
    and its own tick. They are now the rows of the command tables that the
    toolbar's cells read: CommandCatalog.addRowTo builds a menu's row for a
    command over one subject. The row dispatches to the catalog (performFromMenu;
    the font's row opens its values beside it, openChoiceFromMenu, and a value's
    row is chooseFromMenu), ticks by the catalog's readers, announced by the
    subject, and is enabled by the menu's own answer.

    StringWdgt loses toggleWeight, toggleItalic, fontsMenu and
    setFontNameFromMenu: the toggle, the Fonts menu and its ticks are stated once,
    in the row. The menu adapter's note moves to CommandCatalog.performFromMenu,
    and the comments that pointed at StringWdgt.setFontNameFromMenu follow it.

    Nothing a person sees changes: the menu still says its own words where they
    differ from a command's name. An inspector on a text lists four fewer methods.
    ```

    Fizzygum-tests:

    ```
    A text menu's command rows are held to the toolbar's cells, and to a saved world

    New: macroTextMenuRowsAreTheToolbarsCommands presses each command row of a
    paragraph's pinned menu and holds, press by press, the paragraph's style, the
    menu's ticked rows and the toolbar's lit cells; then presses the cells and
    reads the menu's ticks; then presses a row of a copy of the menu. No test
    pressed the menu's Align left row before.

    The serialization rig gains world.pinnedTextMenu.commandRowsActAfterSnapshot:
    a pinned text menu's Bold row, saved ticked, is ticked in the loaded world,
    its target the command catalog, and its press unbolds the loaded text.

    Three tests call the text's setters where they called its menu's toggles
    (setBold where toggleWeight, setItalic where toggleItalic).

    Recaptured: ten tests' pictures of an inspector on a text (its method list
    is four names shorter), on both pointers and both densities.
    ```

### U3. One wording per command

Both repositories. This is the first unit a person can see: four rows of a text's menu
change their words (§6, R5).

1. Apply `patches/u3-fizzygum.patch` and `patches/u3-tests.patch`. `git status --short`:
   Fizzygum, 4 lines `M`; Fizzygum-tests, 16 lines `M`.
2. Read what you applied against Appendix B.3.
3. Build. Expect `BUILD EXIT=0 OK`.
4. The pictures. Capture the twelve tests of `PLAN/prototype/results/u3-pictures.txt` (about
   twenty minutes, in the background). Then `check-moved-references.js --unit=u3`: expect
   `OK — ` under `unit u3, expected: 80 pictures added (0 a new test's), 80 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
5. LOOK at them. 20 shots move, every one a text's own menu, and in each ONLY these
   words move: "Change font" where "Font" stood (the row's chevron stays at the menu's right
   edge), and "Align left", "Align center", "Align right" with no arrow before them, starting
   where the other rows' words start (the ticked one keeps its tick). The rows below and
   above are pixel for pixel where they were, and the menu is as wide as it was. In ONE shot
   something else goes: `macroInspectorCodePaneRunsAgainstItsSubject` `image_3` showed the
   hover words "pick a font" beside the font's row, and shows none (a menu row made from a
   command has no hover words of its own).
6. Every axis, the tests this unit edits: from the workspace root,
   `node Fizzygum/docs/plans/commands-as-rows/prototype/axis-matrix.js --tests-repo=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests --times=1 --at-once=8 --from=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/commands-as-rows/prototype/results/u3-edited-tests.txt > /tmp/u3-matrix.log 2>&1`
   in the background. Expect `AXIS MATRIX OK: 130 plays, 10 test(s) × 13 axes × 1`.
7. The plants, every one (U2's step 8): `PLANT CHECK OK: 81 plants, each seen failing by its claim`.
8. The whole suite under a finger at dpr 1 (§8's row): `failed: 0`.
9. `fg presuite` in the background. Expect `PRESUITE EXIT=0 OK`.
10. Commit both repositories. Suggested messages:

    Fizzygum:

    ```
    A text menu's command rows say the command's name

    A text's menu handed four of its command rows words of its own: "Font" (with
    the hover words "pick a font") for the command "change font", and a typed
    arrow before each horizontal alignment's name. A command now has one wording:
    its name, which its toolbar cell says on hover and its menu row says as a row
    words it (CommandPanelWdgt.rowLabelOfValue). The rows read "Change font",
    "Align left", "Align center" and "Align right".

    CommandCatalog.addRowTo loses opts.label and opts.toolTip, which nothing
    passes any more. The macro patterns' examples name the rows by their new
    words.
    ```

    Fizzygum-tests:

    ```
    Tests find a text menu's command rows by the command's name

    A text's menu words four of its command rows by the command's name: "Change
    font" where it read "Font", and "Align left", "Align center" and "Align
    right" with no typed arrow before them. Ten tests found those rows by the
    old words, in a press, a list of rows or a sentence of their metadata; they
    name them by the new ones.

    Recaptured: twelve tests' pictures of a text's menu holding those rows, on
    both pointers and both densities. In each the four rows' words are what
    moved, and in one the "pick a font" hover words over the font's row are
    gone with them (macroInspectorCodePaneRunsAgainstItsSubject, image_3).
    ```

### U4. The menu's other arrowed rows (ONLY on D1 = B)

Both repositories. Skip this unit unless the start prompt says D1 = B.

1. Apply `patches/u4-fizzygum.patch` and `patches/u4-tests.patch`. `git status --short`:
   Fizzygum, 3 lines `M`; Fizzygum-tests, 19 lines `M`.
2. Read what you applied against Appendix B.4. No label with a typed arrow is left in the
   two classes:
   `git -C /Users/davidedellacasa/code/Fizzygum-all/Fizzygum grep -n -E '"[←→↑↓⍿∸]' -- src/basic-widgets/StringWdgt.coffee src/SimpleTextWdgt.coffee`
   prints nothing.
3. Build. Expect `BUILD EXIT=0 OK`.
4. The pictures. Capture the tests of `PLAN/prototype/results/u4-pictures.txt`. Then
   `check-moved-references.js --unit=u4`: expect `OK — ` under `unit u4, expected: 44 pictures added (0 a new test's), 44 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
5. LOOK at them. 11 shots move, every one the menu of a text BOX (a paragraph's
   menu leaves these five rows out, so no picture of a paragraph's menu moves). In each only
   these words move: "Align top", "Align middle", "Align bottom", "Expand to fill" and
   "Shrink to fit" start where the other rows' words start, with no arrow before them.
   One thing more moves, along the menu's whole height: the menu is 2 or 3 pixels narrower
   at dpr 1, so its right edge, its scroll thumb, the chevrons of the rows that open a menu
   and a menu opened beside it (the Fonts menu; "No widgets to attach to") sit that much to
   the left. A menu is as wide as its widest row, and the widest was an arrowed one
   (MEASURED on the scratch copy: the right edge at x = 824 before and 822 after in
   `macroOverTallMenuScrollsToReachItsLastRow`, 1259 and 1256 in
   `macroTextMenuShowsItsStateAsTicks`). Six of the eleven shots under the mouse show the
   menu's top, none of the five rows in view: in those only that shift is seen
   (`macroFontsMenuFollowsAChangeByACall` 1 and 2, `macroFontsMenuTickTracksSelection` 1 and
   2, `macroOverTallMenuScrollsToReachItsLastRow` 2, `macroAttachTargetExcludesClippedWidget`
   1). In one the menu keeps its width, a wider row standing in it
   (`macroTextRunRowsReflectSelection` 2, "Inspect selection").
6. Every axis, the tests this unit edits: as U3's step 6 with
   `prototype/results/u4-edited-tests.txt`. Expect `AXIS MATRIX OK: 143 plays, 11 test(s) × 13 axes × 1`.
7. The plants, every one: `PLANT CHECK OK: 81 plants, each seen failing by its claim`.
8. The whole suite under a finger at dpr 1: `failed: 0`.
9. `fg presuite` in the background. Expect `PRESUITE EXIT=0 OK`.
10. Commit both repositories. Suggested messages:

    Fizzygum:

    ```
    A text menu's alignment and fitting rows read alike, with no typed arrow

    Five rows of a text's menu still started with a typed arrow after its command
    rows lost theirs: the three vertical alignments, "Expand to fill" and "Shrink
    to fit". They read "Align top", "Align middle", "Align bottom", "Expand to
    fill" and "Shrink to fit": the eight rows of that group now read alike. The
    rows a paragraph leaves out are found by the same words
    (SimpleTextWdgt.addWidgetSpecificMenuEntries), and the macro patterns'
    examples name them so.
    ```

    Fizzygum-tests:

    ```
    Tests find a text menu's alignment and fitting rows by their plain words

    Five rows of a text's menu lose the typed arrow they started with: they read
    "Align top", "Align middle", "Align bottom", "Expand to fill" and "Shrink to
    fit". Eleven tests found those rows by the old words, in a press, a list of
    rows or a sentence of their metadata; they name them by the new ones.

    Recaptured: seven tests' pictures of a text box's menu, on both pointers and
    both densities. In each the five rows' words are what moved, and the menu is
    two or three pixels narrower, its widest row having been an arrowed one: its
    right edge, its scroll thumb, its chevrons and a menu opened beside it sit
    that much to the left.
    ```

### U5. Close: the trees the suite never plays, the audits, the notes, the one gauntlet

Fizzygum only, and docs only: after this unit's gauntlet NOTHING under `src/`,
`buildSystem/`, the tests or the harness may change. If something there must, the gauntlet is
owed again.

1. The production tree, which the suite never plays:
   `/Users/davidedellacasa/code/Fizzygum-all/fg homepage > /tmp/fg-homepage-run.log 2>&1` in
   the background. Expect `HOMEPAGE EXIT=0 OK` (it builds `--profile homepage`, boots it, and
   puts the dev build back). This is where core naming a class of the authoring part with no
   existence test would show: on that tree the part is not in the page.
2. Three audited-suite gates the presuite does not play, on every test the run added or
   edited (`PLAN/prototype/results/touched-tests.txt`, one name a line). From
   `Fizzygum-tests`, one after another, each in the background with its own log; the list is
   one comma-separated word, built in the same command:
   `L="$(paste -sd, ../Fizzygum/docs/plans/commands-as-rows/prototype/results/touched-tests.txt)"; node scripts/tier-naming-audit/tier-naming-gate.js --tests=$L`,
   then the same with `node scripts/notification-settle-audit/settle-gate.js` and
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exits 0 and ends on a line that
   begins `✓` (Appendix A.2 has the lines this authoring's runs printed); exit 2 means it
   measured nothing. They are run here so that a fault of theirs is met before the hour-long
   run, not in it. A finding is a product fault of U1 to U4: stop and report it, never a
   baseline.
3. `docs/BACKLOG.md`, by `docs/README.md`'s filing rules (read them). The open items that
   close with this run move VERBATIM into a new section of THIS plan, placed just before
   "## 12. References" and titled
   `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`, each as `- [x]` beside how
   it closed (a closed item is never ticked in `BACKLOG.md`: the docs gate fails a `- [x]`
   there):
   - under this plan's own section, the line "Execute it, U1 to U5 …". It is the section's
     only item, and `BACKLOG.md` holds open items only: the section's head line and its
     paragraph go with it (the survey's `§6` line, next, carries the pointer to the archive);
   - under `### plans/unification-survey-plan.md`, the `§6` line: it does NOT close (the
     survey's §6 is larger than this slice). Reword it to say the first slice is done, with
     the archive path, and what is left (the other menus: this plan's §11).
   - one line names something U1 moved: "**Four shapes the static audit could not judge**"
     says "the content-property tools' verb dispatched by string". The dispatch by a string
     is now the catalog's (`CommandCatalog.perform` sends a row's `set`, `to` or `does`), so
     reword those words to "a command row's setter dispatched by string
     (`CommandCatalog.perform`)" and leave the rest of the line.
   Leave every other line of `BACKLOG.md` as it is.
   In the ledger, after the closed item, one line marked "noted, not queued" (a low finding
   nobody reaches through the product is filed there and not in `BACKLOG.md`): the two
   gates that print a NOTE inviting a tighter number, as §11's last bullet states them.
4. `docs/plans/unification-survey-plan.md`, §6's STATUS paragraph: where it says the first
   slice has its plan, not executed, it says the slice is DONE, with the date and the path
   this plan has once archived (see how §5's reads). The header's STATUS sentence the same.
5. `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: its last line
   begins `OK — `.
6. The ONE gauntlet, with nothing else running on the machine (`pgrep -lf legacyScreenSaver`
   prints nothing: kill it if it does):
   `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in
   the background (50 to 60 minutes: the authoring's ran 62; peek at
   `/tmp/fg-gauntlet.verdict` every five minutes, no more). Expect `GAUNTLET EXIT=0 OK` and every leg PASS. If it is not green, stop and
   report: name each failing leg, its tally (`FAIL` or `FAIL(passed-alone)`, which is a fault
   to find and never a pass) and its kept log (`/tmp/fg-<leg>.parallel-fail.log`). Do not run
   the gauntlet again hoping it passes, and do not commit this unit.
7. The close, which the workspace's `.claude/skills/close-arc/SKILL.md` describes; read it,
   and where it differs from this step, this step stands (the run is unattended):
   - `git mv docs/plans/commands-as-rows docs/archive/commands-as-rows`; the status stamp at
     the top of this file (CLOSED, the date, each unit's commits in each repository, the
     gauntlet's verdict line, and which answer D1 had); the `docs/archive/INDEX.md` line,
     shaped as its neighbours; an "As built" section of what this plan did not foresee,
     before the ledger.
   - The pointers to this plan's old path, outside its own folder: in both repositories,
     `git grep -n 'plans/commands-as-rows'` prints the BACKLOG and survey lines that name it:
     point each at the archive path, and any other doc line it prints. The new tests'
     `provenance` notes name the arc by its title, not its path: no test is edited here.
   - The memory note: the session's memory directory holds `commands-declared-once-arc.md`
     and its line in `MEMORY.md`. Update both: this plan is DONE, the commits, what it learnt
     that a later session would otherwise learn again.
   - `fg doc-narration` again (the moves changed docs): the same `OK — ` line.
   - Where the ritual asks for an END-OF-ARC REVIEW and to WAIT for approval: your final
     report IS the review, and this run's grant stands in place of the wait. Commit Fizzygum
     (one commit: the ledger, BACKLOG, the survey, the move, the stamp, the INDEX line), on
     the green gauntlet and the green `fg doc-narration`. Suggested message:

    ```
    Docs: a command is a row of a command table; the plan archived

    The production tree boots, the audits are clean on every test the run
    touched and the gauntlet is green. The plan moves to the archive with
    its ledger; the backlog and the unification survey's section 6 say
    what is done and what is left of it.
    ```
8. NEVER PUSH. Report: the commits of both repositories, the gauntlet's verdict line,
   anything that differed from this plan, and what the plan files for later.

---

## 8. Verification protocol (the commands)

`FG` stands for `/Users/davidedellacasa/code/Fizzygum-all/fg`, `ROOT` for
`/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/commands-as-rows`. Write each path out in a command: a shell
variable does not outlive one command, and the working directory is not kept between
commands.

| What | Command | A pass reads |
|---|---|---|
| Where things stand | `FG status` | three repositories, the build FRESH or STALE, the test count |
| Build + every static gate | `FG build > /tmp/fg-build-run.log 2>&1` (background) | `/tmp/fg-build.verdict`: `BUILD EXIT=0 OK` |
| One test, one axis | from `Fizzygum-tests`: `node scripts/run-macro-test-headless.js SystemTest_<name>` with any of `--dpr=2`, `--pointer=finger`, `--drive=script`, `--browser=webkit`, `--clock=virtual`, `--speed=normal` | `TEST PASSED`, exit 0 |
| A unit's pictures | from `ROOT`: `sh Fizzygum/docs/plans/commands-as-rows/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=ROOT/Fizzygum/docs/plans/commands-as-rows/prototype/results/uN-pictures.txt`. It runs, per test, from `Fizzygum-tests`: `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with `--pointer=finger` | one line a test: `<name> mouse rc=0 finger rc=0` |
| The pictures that moved are the plan's | from `ROOT`: `node Fizzygum/docs/plans/commands-as-rows/prototype/check-moved-references.js --unit=uN` | last line begins `OK — ` |
| Every axis a leg plays, many times | from `ROOT`: `node Fizzygum/docs/plans/commands-as-rows/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 <names>` | `AXIS MATRIX OK: <n> plays, <n> test(s) × 13 axes × 3` |
| A unit's plants | from `ROOT`: `node Fizzygum/docs/plans/commands-as-rows/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN` (no `--unit` from U2 on: every plant) | `PLANT CHECK OK: <n> plants, each seen failing by its claim` |
| A test leaves the world as it found it | from `Fizzygum-tests`: `node scripts/run-sequence-headless.js <the new test> SystemTest_macroAnalogClockInspectEdit > /tmp/followers.log 2>&1`, then with `--pointer=finger`, then with `--drive=script`, then with both | exit 0, and `grep -c WORLD_INVENTORY_ /tmp/followers.log` prints 0 |
| A saved menu's rows (U2) | from `Fizzygum-tests`: `node scripts/serialization-roundtrip-headless.js --sections=world`, then the same with `--prelude=ROOT/Fizzygum/docs/plans/commands-as-rows/prototype/plants/rig/a-file-does-not-name-the-catalog.js` | the first: `SERIALIZATION RIG OK`, exit 0. The second: exit 1 with ONE `[MISMATCH]` line, `world.pinnedTextMenu.commandRowsActAfterSnapshot` |
| A unit | `FG presuite > /tmp/fg-presuite-run.log 2>&1` (background) | `/tmp/fg-presuite.verdict`: `PRESUITE EXIT=0 OK` |
| The finger at dpr 1 (no presuite leg plays it) | from `Fizzygum-tests`: `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/finger.log 2>&1` (background) | its summary: `failed: 0  \|  gate-violations: 0` |
| The trees the suite never plays | `FG homepage > /tmp/fg-homepage-run.log 2>&1` (background: the production build, its boot smoke, and the dev build put back) | `/tmp/fg-homepage.verdict`: `HOMEPAGE EXIT=0 OK` |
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
- After any edit of a test, replay it on every axis (the axis matrix), not only the one that
  failed.
- LOOK at every replaced picture, on both pointers, a passing test's too
  (`fg visualise SystemTest_<name>` writes a page of a test's pictures; `fg diffpage <name>`
  shows a failing one against its reference).
- A plant that leaves its test passing is a finding: the fact is not in the tree, or nothing
  holds it.
- A new test that makes a widget destroys it. One left behind fails no line of its own test:
  it fails the tests that FOLLOW it in a suite run, each of which passes alone
  (`WORLD_INVENTORY_ESCAPED`). The follower proof (the table's row) is what sees it: run it
  before the first whole-suite run.
- Before a gauntlet: `pgrep -lf legacyScreenSaver` must print nothing (kill it if it does),
  and nothing else runs on the machine until its verdict.
- Never `git stash` in the tests repository; never push.

What the presuite cannot see, and where this run could meet it: the real clock's cadence, dpr
2 past the rider, WebKit, the finger under WebKit, the seven audits, the script twins past dpr
1, the scripting API's hold. The axis matrix covers the first four for each new test; the
finger suite at dpr 1 is a row of the table; the audits and the hold are the gauntlet's, which
the authoring ran on the last unit's tree (§5.11) and the run repeats as its close.

---

## 9. Risks, and what bounds each

| Risk | What bounds it |
|---|---|
| A row is wrong in a way no gate reads (another row's setter, a wrong step, a state read off the wrong field) | One plant per row and per fact, each seen failing by a named test (`prototype/plant-check.js`, Appendix A.3); the two new tests write out what each press must do, never reading it off the tables |
| A row is added later and nothing presses it | Unit 1's test asserts the roster of the tables; a seventeenth row fails it by name (plant `row-facts/a-row-nobody-presses`) |
| One class for every tool makes a capability question true for all | The four readers that ask a tool what it can do were each read (§5.2); the one that asked by existence has its second answer and a test |
| A command names its setter by a STRING; a misspelt one dims its cell for ever, silently | The same plants (`never-refused`, `no-act`) and unit 1's test, which presses every text command on every kind of subject; the cells of the other commands are pressed by the tests §5.4 names |
| Class lists are in pictures (the code browser, a find's results, an inspector on a text) | Every picture that moves is listed per unit with its hash (`prototype/results/moved-references-uN.json`), and `check-moved-references.js` fails on any other |
| A menu row whose target is a class, in a copied menu and in a saved world | Unit 2's test presses a row of a copy; the serialization rig's new check saves and loads a pinned text menu and presses its row; the menu sweep fires the rows (§5.6) |
| Core reads a table that the authoring part owns | The catalog asks behind an existence test; a text's menu was built and pressed on the production tree and on the appliance tree with no authoring class in the page (§5.7) |
| The meta-system's rules for a table (`rows` a method, one line a row; a `@param` assigned before `super()`) | The build's syntax gate compiles each member alone and fails a row split over lines; the constructor's rule is exercised by every cell of every toolbar the suite opens |
| A label is data: a test finds a row by it, and a paragraph leaves rows out by it | U3's and U4's scripts replace every mention and end on a search that must find none; a paragraph's menu is held by `macroTextMenuShowsItsStateAsTicks` and unit 2's test |
| What only the gauntlet plays (WebKit, the finger, dpr 2, the real clock, the scripting API's hold, the audits) | Each new test was played on every axis a leg plays, three times (§5.5); the scratch gauntlet ran on the last unit alone (§5.11); the run's own gauntlet closes it |

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

1. **Rows on the subject's class** ("a widget lists its commands", the survey's wording).
   Ruled out (R1). Bold is asked of a text and of a sheet cell's style; an alignment of a
   text, of a cell's style and of a stack element's layout spec; undo of whatever the world
   answers. A row per class would state each command two or three times, which is the
   problem this arc removes.
2. **`CommandSpec` grows into the command's record** (the survey's wording). A `CommandSpec`
   is bound to one menu, one target and one label, and is built at one site. A command's row
   has none of the three. Growing the bound record to carry an unbound command would put a
   subject finder, a face and a step function on every menu row of the system (§4.2).
3. **A class per tool that only states its command's name.** Sixteen files that each say one
   string, and a reader could again tell tools apart by class. It softens the second
   mechanism and keeps it.
4. **The text keeps one generic menu action, or the row's target is the subject and its
   action the setter.** The first adds a member to every subject for what is not its
   business; the second leaves the toggles on the text, since a toggle is not a setter
   (§4.3).
5. **The face named in core's row**, as a class or as a string. As a class, core would name
   a class of the authoring part (the part-edges gate fails it). As a string, a face would be
   resolved by name at run time: the hole the pin sweep exists to catch for pins.
6. **Chords in the command table.** No text command has a chord (READ, §1.5); the chord
   table's verbs are the caret's moves and deletes, which are no toolbar's commands; undo's
   keys were routed by their own arc (`docs/archive/keys-to-the-focus/`, closed 2026-12-26).
   Ruled (R6). A chord becomes a fact of a row on the day a command of the table has one.
7. **One table.** "useful snippets" names an authoring class and the sheet's four commands
   are the authoring part's; the text's must be core's for the menu. Two tables in two
   parts is the smallest split that obeys the part rule, and it is the creators' split.
8. **The wording changed in the same unit as the menu's rows.** It would have let a wrong
   tick hide among right words (§4.5). Ruled (R5).
9. **Icons on the text menu's command rows**, now that a row could find its command's face.
   Refused by the command-panel arc's ruling ("no icons on every menu row"), and a face is
   an authoring class a core menu could not draw on the appliance.
10. **The overflow menu reading the table instead of photographing a copy of the cell.** It
    would cover property tools only (creators, paint tools and a person's own tools are
    cells too), so the photograph would stay beside it: a second mechanism. Filed (§11).
11. **A static gate over the tables** (every `set` and `does` resolves on some class). What
    offers a method is decided at run time by what the focus hands over; a text scan would
    accuse rows that work, as the pin sweep's first, textual, version did. The plants and
    the roster assertion are the hold.

---

## 11. Out of scope, and filed

- **The other menus** (the survey's "Menus as data", `docs/BACKLOG.md`): the rest of the
  text's menu, and every other widget's. A second slice would start from a widget whose
  menu rows are also offered somewhere else (a window bar's buttons and the window's menu;
  the paint toolbox's verbs), since a row with one surface gains nothing from a table.
- **A program runs a command by its words** (`CommandCatalog.perform "bold", aText`). The
  call exists after unit 1 and is the model step, which throws where a press shows a bubble.
  It is not declared a scripting API here: no test of this plan drives one by it.
- **A chord shown in a menu's row.** Needs chords in the table (§10.6).
- **The overflow menu's photograph** (§10.10).
- **The five rows of the text's menu that are not commands** (the vertical alignments and
  the two fittings) stay hand-written rows of the text class, each with its own reader.
  Tabling them needs a toolbar cell that offers them, or a reason beyond symmetry.
- **Two gates print a NOTE inviting a tighter number, on today's tree and after this arc**
  (MEASURED, each gate run alone on both trees): `method-categories` (398 classes with no
  category under a budget of 424 today; 382 after unit 1, the tool classes having been among
  them) and `call-separation` (`[U] QUERY: 94 < baseline 95`, the same before and after).
  Neither is this arc's to lower: each is that gate's ratchet, in a commit of its own.

---

## As built (2026-12-29): what the plan did not foresee

**The code landed as planned.** Each unit's two patches applied unedited from its repository's root with the file counts
§7 states, and every figure a unit asks to compare was the one given: the pictures by their hashes (20, 116, 80 and 44
of them), the plants, each failing by its claim (62, then 81 on each later tree), the axis matrices (39, 39, 130 and 143
plays), the eight followers with no `WORLD_INVENTORY_` line, the serialization rig with and without its plant, the finger
suite of each unit (664 tests, then 665, no failure), the two gate numbers (30 settling calls sanctioned, a budget of 40),
the three audits of U5 on the 60 touched tests. No other picture moved and no test failed. Every shot that moved was
looked at, at density 1 under the mouse. Nothing was stopped on. What follows is the rest.

**Side by side, where §7 plays one after another.** To shorten the waits, a unit's captures ran in lanes, its axis matrix beside its plants, its finger suite beside what was left of them, its followers together, and
the three audits of U5 at once with 5 shards each. The commands, the tests and the number of plays are §7's. The
presuites and the gauntlet ran with nothing beside them.

**Two sentences of §7 are looser than their pictures.** U1's step 6 says the find shots' thumb stands three pixels away:
that is so in `macroFindInCodeInUserMode…`, and in `macroFindInCodeFromASelectedName` it moves by about one. U2's step 6
says the inspector's rows stand around the same selected member: where the test drags the list's own scrollbar
(`macroInspectorScrollbarUnplugged`, `macroMovingSlidersSideways…`) the names in view shift by up to a row instead. The
hashes are the measured ones.

**One wording U5 gives was too long for its line.** "a command row's setter dispatched by string
(`CommandCatalog.perform`)" took a BACKLOG item to 340 characters where `check-doc-narration` holds 325, so the item says
"`CommandCatalog.perform`'s setter dispatch by string".

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3609 s. Its PRE-FLIGHT warned of a load of 20.21 on 16 cores: the
tail of the three audits, which had ended just before. Nothing under `src/`, `buildSystem/`, the tests or the harness
changed after it. The presuites closed U1 in 338 s, U2 in 360, U3 in 377 and U4 in 410.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The section's own paragraph, as it stood there: AUTHORED 2026-12-28, plan only, written to run cold; its edits are proven on a scratch copy of both repositories and stand beside it as patches. It is the first slice of the survey's §6 (above), in the shape the owner ruled: the text's commands and the toolbars' property tools. Its open decisions are its §6.2; what it leaves of the survey's §6 is its §11.

- [x] Execute it, U1 to U5, once the owner has answered its two open decisions (§6.2: the menu's other arrowed rows; files saved before): the property-tool classes become rows of two command tables read by one cell class; a text's menu builds its command rows from the same rows; each command gets one wording. — CLOSED 2026-12-29, the owner having answered D1 = B and D2 = A: U1 is Fizzygum `e00d0206` with Fizzygum-tests `8b885534b4`, U2 is Fizzygum `56b8815c` with Fizzygum-tests `f8dfd6e9a2`, U3 is Fizzygum `da92b63d` with Fizzygum-tests `8b9c65ff5f`, U4 is Fizzygum `da42d18f` with Fizzygum-tests `b78bd2a8b6`, and U5 is the commit that archives this plan.

Under `plans/unification-survey-plan.md` the `§6` line stays open, reworded: this slice is done, and the other menus are left (§11).

Noted, not queued: two gates print a NOTE that invites a tighter number, on the tree before this arc and after it: `method-categories` (398 classes with no category under a budget of 424 before, 382 after unit 1, the tool classes having been among them) and `call-separation` (`[U] QUERY: 94 < baseline 95`, the same before and after). Each is that gate's own ratchet to lower, in a commit of its own.

---

## 12. References

- `docs/plans/unification-survey-plan.md` §6: the item this plan is the first slice of.
- `docs/architecture/toolbars.md` §5 (property tools), §6 (creators), §8 (the class map):
  rewritten in the present tense by U1 and U2.
- `docs/archive/stock-cells-as-product-rows/` and `docs/archive/toolbar-rosters-as-data/`:
  the creators' arcs; `ProductCatalog`, the product tables, `CreatorButtonWdgt`. This plan's
  shape, scripts and proof method are theirs.
- `docs/archive/command-panel-unification-plan.md` §8: the rulings that bound this design.
- `docs/archive/two-mode-tests-plan.md`: a press reaches the public setter; a program's call
  throws where a press refuses in a bubble.
- `docs/archive/keys-to-the-focus/`: why the undo chord is not this plan's.
- `docs/architecture/build-and-packaging.md`: parts, profiles, what core may name.
- `docs/architecture/lint-and-static-checks.md`: every gate named here, and what each sees.
- `docs/architecture/serialization-duplication-reference.md`: how a field holding a class is
  written to a file (`{"$wk": "class:<Name>"}`).
- `Fizzygum-tests/CLAUDE.md`: the plant rail (`--prelude=`), the axes, the follower proof,
  the capture and its `UNSTABLE` verdict.
- `src/AppCatalog.coffee`, `entries`: why a table is a method with one line a row.

---

## Appendix A. The prototype, the proof and their runs

### A.1 What stands beside this plan

```
commands-as-rows/
  commands-as-rows-plan.md                this file
  patches/
    u1-fizzygum.patch  u1-tests.patch     unit 1, one patch per repository (a tests patch holds no picture)
    u2-…  u3-…  u4-…                      units 2, 3 and 4 (u4 only on D1 = B)
  new-test/                               the two new tests' sources, for reading (the tests patches carry them)
  review/                                 the owner's page for D1 and D2: a text's menu today and under each answer (index.html)
  prototype/
    capture-both.sh                       a unit's pictures: each test under a mouse, then a finger, both densities
    check-moved-references.js             the pictures that moved are the plan's, hash by hash (--unit=u1…u4)
    derive-moved-references.js            how results/moved-references-*.json was written from the proving clones
    axis-matrix.js                        a test on each of the thirteen axes a leg plays, many times
    plant-check.js  plant-table.json      every plant played on the test that fails under it, by its claim
    plants/                               rows/ row-facts/ menu/ menu-rows/ rig/ and two single files (Appendix A.3)
    probe-pinned-text-menu-copy-and-snapshot.js   §5.6: a pinned text menu, copied and saved
    probe-text-menu-without-authoring.js  §5.7: a text's menu on a tree with no authoring class in the page
    probe-old-file.js                     §5.10: windows saved by one build, opened by another
    picture-text-menu.js                  a text's menu as a picture, on any build (the owner's review page was made with it)
    first-prototype/rows-plant.js         §5.1: the page plant that stood a table in front of the seventeen classes
    apply/                                the scripts that made the edits on the proving clones (the patches are
                                          their result; kept for whoever must redo an edit on a moved tree)
    results/                              every probe's output, the lists the steps name, the moved-reference tables
```

Not kept: the windows the old-file probe saved on the base build (0.6 MB of JSON);
`probe-old-file.js --save=<file>` on a build of `6384c0c0` writes them again.

Every program finds the tests repository beside the `Fizzygum` folder above it. None changes
a source: a probe drives a built page, a plant rides `--prelude=`.

### A.2 How the edits were proven, and every run's line

The proving workspace was a scratch copy of both repositories at `6384c0c0` / `91c4678d07`
(real git clones under `Fizzygum-tests/.scratch/`, their own build, their own `fg` with its
own temp directory: `FG_TEST_RAILS=1 FG_TMP=<dir> <clone>/Fizzygum/fg <cmd>`), each unit
committed and tagged there (`u1` to `u4`). The REHEARSAL was a second such workspace, cloned
fresh at the two base commits, with this plan's folder committed first. Each block below is a
verdict file of those workspaces as its script wrote it, one line a stage (long lines cut).

**The proving clones: each unit's close** (the docs gate, the presuite, the commit; U1's and
U2's presuites ran before their new tests were amended to fail by a claim of their own and to
hold the roster, so the tests commits their two blocks name are the ones before that amendment (the
tags the patches were cut from are in the rehearsal's `the tags held to` lines); the rehearsal's
presuites below ran on the tests as the patches have them)

U1:

```
doc-narration rc=0 OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 419 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(216s) dpr1:PASS(114s) script:PASS(139s) apps:PASS(119s) p
committed and tagged u1: Fizzygum 81c1ba25 ( 64 files changed, 673 insertions(+), 825 deletions(-)), Fizzygum-tests b68620b387 ( 145 files changed, 377 insertions(+), 234 deletions(-)); status: 0 / 0
CLOSE u1 DONE
```

U2:

```
doc-narration rc=0 OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 419 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(193s) dpr1:PASS(151s) script:PASS(125s) apps:PASS(116s) p
committed and tagged u2: Fizzygum c1fc5c2d ( 16 files changed, 95 insertions(+), 81 deletions(-)), Fizzygum-tests 75275c51f8 ( 466 files changed, 293 insertions(+), 124 deletions(-)); status: 0 / 0
CLOSE u2 DONE
```

U3:

```
doc-narration rc=0 OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 419 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(232s) dpr1:PASS(109s) script:PASS(123s) apps:PASS(120s) p
committed and tagged u3: Fizzygum a5f8d7da ( 4 files changed, 23 insertions(+), 23 deletions(-)), Fizzygum-tests f8336d3af5 ( 314 files changed, 157 insertions(+), 157 deletions(-)); status: 0 / 0
CLOSE u3 DONE
```

U4:

```
doc-narration rc=0 OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 419 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(218s) dpr1:PASS(112s) script:PASS(139s) apps:PASS(120s) p
committed and tagged u4: Fizzygum 18a0e013 ( 3 files changed, 19 insertions(+), 19 deletions(-)), Fizzygum-tests 9787cbc54a ( 195 files changed, 97 insertions(+), 97 deletions(-)); status: 0 / 0
CLOSE u4 DONE
```

**The patches, cut from the tags and proven to reproduce them** (`git apply` on a worktree of
the unit before; a tests patch holds no picture, so the proof tree never has one: the count a line
ends on is every reference file the captures have written up to that unit)

```
--- u1 applied. git status --short, Fizzygum:    4 ??   18 D   42 M   Fizzygum-tests:    1 ??   75 M
--- u1 proved: Fizzygum differs from the tag in 0 file(s); Fizzygum-tests in 0 outside the reference pictures, and in 68 reference file(s) the captures write
--- u2 applied. git status --short, Fizzygum:   16 M   Fizzygum-tests:    1 ??    6 M
--- u2 proved: Fizzygum differs from the tag in 0 file(s); Fizzygum-tests in 0 outside the reference pictures, and in 526 reference file(s) the captures write
--- u3 applied. git status --short, Fizzygum:    4 M   Fizzygum-tests:   16 M
--- u3 proved: Fizzygum differs from the tag in 0 file(s); Fizzygum-tests in 0 outside the reference pictures, and in 793 reference file(s) the captures write
--- u4 applied. git status --short, Fizzygum:    3 M   Fizzygum-tests:   19 M
--- u4 proved: Fizzygum differs from the tag in 0 file(s); Fizzygum-tests in 0 outside the reference pictures, and in 817 reference file(s) the captures write
PATCHES PROVED: u1 u2 u3 u4 reproduce the proving clones' trees
```

**The last unit's tree on the proving clone** (§5.6, §5.7, §5.10, §5.11)

```
pinned-menu probe rc=0 12 ok line(s), 0 WRONG
old-file probe rc=0 3 refusal(s) in words, 1 snapshot refusal(s)
the serialization rig's world section: rc=0 0 MISMATCH line(s)
... under the plant: rc=1 1 MISMATCH line(s): world.pinnedTextMenu.commandRowsActAfterSnapshot
plants (every one) rc=0 PLANT CHECK OK: 81 plants, each seen failing by its claim
profiles: homepage build rc=0;homepage boot smoke (--production) rc=0 55 PASS lines, 0 FAIL lines;homepage text-menu probe rc=0 10 ok lines, 0 WRONG lines; the tree: booted from the pre-compiled image = true; sources = "lazy"; ships a harness page = false;lean build rc=0;lean boot smoke (--lean) rc=0 10 PASS lines, 0 FAIL lines;lean text-menu probe rc=0 10 ok lines, 0 WRONG lines; the tree: booted from the pre-compiled image = true; sources = "none"; ships a harness page = false;dev build back rc=0;PROFILES u4 DONE;
FINAL CHECKS u4 DONE
```

**The rehearsal: §7's steps from the plan's folder alone, unit by unit**

U1:

```
the tags held to: Fizzygum u1 81c1ba25, Fizzygum-tests u1 f2e4f16fea
applied. git status --short, Fizzygum:    4 ??   18 D   42 M  | Fizzygum-tests:    1 ??   75 M
build rc=0 BUILD EXIT=0 OK (2026-12-28 23:13:23)
the two gate numbers, each gate run alone: 30/30 settling call(s) sanctioned | state neither (budget 40) -- OK
the new test's follower before any capture: rc=0 WORLD_INVENTORY_ lines: 0
captures: 3 test(s); not 'mouse rc=0 finger rc=0':
against the tag u1, Fizzygum: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
against the tag u1, Fizzygum-tests: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
the tree is the tag u1's in every source, test text and reference name: YES
check-moved-references rc=0 unit u1, expected: 20 pictures added (0 a new test's), 20 replaced; 0 test(s) removed whole (0 pictures gone with them) | OK — the references that moved are the ones measured, each with its hash, and no other
plants (u1's) rc=0 PLANT CHECK OK: 62 plants, each seen failing by its claim
follower mouse-events: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-events: rc=0 WORLD_INVENTORY_ lines: 0
follower mouse-script: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-script: rc=0 WORLD_INVENTORY_ lines: 0
axis matrix, the new test three times per axis: rc=0 AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3
the whole suite under a finger at dpr 1: rc=0 wall-clock: 1.37 min  |  tests: 664  |  failed: 0  |  gate-violations: 0  |  shards complete: 8/8
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(261s) dpr1:PASS(129s) script:PASS(166s) apps:PASS(127s) parts:PASS(106s) menusweep:PASS(25s) pinsweep:PASS(18s) graph:PASS(21s) paint:PASS(129s) refs:PASS(1s) census:PASS(21s) serialization:PASS(206s) fracplane:PASS(10s) total=396s (2026-12-28 23:32:40)
committed: Fizzygum 0e41e47f, Fizzygum-tests d0a3bfe556; REHEARSAL u1 DONE
```

U2:

```
the tags held to: Fizzygum u2 c1fc5c2d, Fizzygum-tests u2 3e6b42f8c4
applied. git status --short, Fizzygum:   16 M  | Fizzygum-tests:    1 ??    6 M
build rc=0 BUILD EXIT=0 OK (2026-12-28 23:33:38)
the two gate numbers, each gate run alone: 30/30 settling call(s) sanctioned | state neither (budget 40) -- OK
the new test's follower before any capture: rc=0 WORLD_INVENTORY_ lines: 0
captures: 10 test(s); not 'mouse rc=0 finger rc=0':
against the tag u2, Fizzygum: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
against the tag u2, Fizzygum-tests: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
the tree is the tag u2's in every source, test text and reference name: YES
check-moved-references rc=0 unit u2, expected: 116 pictures added (0 a new test's), 116 replaced; 0 test(s) removed whole (0 pictures gone with them | OK — the references that moved are the ones measured, each with its hash, and no other
plants (every one) rc=0 PLANT CHECK OK: 81 plants, each seen failing by its claim
follower mouse-events: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-events: rc=0 WORLD_INVENTORY_ lines: 0
follower mouse-script: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-script: rc=0 WORLD_INVENTORY_ lines: 0
axis matrix, the new test three times per axis: rc=0 AXIS MATRIX OK: 39 plays, 1 test(s) × 13 axes × 3
the serialization rig's world section: rc=0 0 MISMATCH line(s) | SERIALIZATION RIG OK (all expectations met)
... under the plant (a file does not name the catalog): rc=1 1 MISMATCH line(s): world.pinnedTextMenu.commandRowsActAfterSnapshot
the whole suite under a finger at dpr 1: rc=0 wall-clock: 1.37 min  |  tests: 665  |  failed: 0  |  gate-violations: 0  |  shards complete: 8/8
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(193s) dpr1:PASS(186s) script:PASS(140s) apps:PASS(118s) parts:PASS(98s) menusweep:PASS(26s) pinsweep:PASS(7s) graph:PASS(15s) paint:PASS(197s) refs:PASS(0s) census:PASS(11s) serialization:PASS(183s) fracplane:PASS(7s) total=386s (2026-12-29 00:03:12)
committed: Fizzygum 21c4d7ad, Fizzygum-tests e8f10ecdb8; REHEARSAL u2 DONE
```

U3:

```
the tags held to: Fizzygum u3 a5f8d7da, Fizzygum-tests u3 f8336d3af5
applied. git status --short, Fizzygum:    4 M  | Fizzygum-tests:   16 M
build rc=0 BUILD EXIT=0 OK (2026-12-29 00:04:10)
the two gate numbers, each gate run alone: 30/30 settling call(s) sanctioned | state neither (budget 40) -- OK
captures: 12 test(s); not 'mouse rc=0 finger rc=0':
against the tag u3, Fizzygum: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
against the tag u3, Fizzygum-tests: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
the tree is the tag u3's in every source, test text and reference name: YES
check-moved-references rc=0 unit u3, expected: 80 pictures added (0 a new test's), 80 replaced; 0 test(s) removed whole (0 pictures gone with them) | OK — the references that moved are the ones measured, each with its hash, and no other
plants (every one) rc=0 PLANT CHECK OK: 81 plants, each seen failing by its claim
axis matrix, the edited tests once per axis: rc=0 AXIS MATRIX OK: 130 plays, 10 test(s) × 13 axes × 1
the whole suite under a finger at dpr 1: rc=0 wall-clock: 1.37 min  |  tests: 665  |  failed: 0  |  gate-violations: 0  |  shards complete: 8/8
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(283s) dpr1:PASS(145s) script:PASS(123s) apps:PASS(130s) parts:PASS(111s) menusweep:PASS(35s) pinsweep:PASS(11s) graph:PASS(15s) paint:PASS(142s) refs:PASS(2s) census:PASS(13s) serialization:PASS(205s) fracplane:PASS(16s) total=413s (2026-12-29 00:36:44)
committed: Fizzygum 98246ea1, Fizzygum-tests 7f7650a05e; REHEARSAL u3 DONE
```

U4:

```
the tags held to: Fizzygum u4 18a0e013, Fizzygum-tests u4 9787cbc54a
applied. git status --short, Fizzygum:    3 M  | Fizzygum-tests:   19 M
build rc=0 BUILD EXIT=0 OK (2026-12-29 00:37:40)
the two gate numbers, each gate run alone: 30/30 settling call(s) sanctioned | state neither (budget 40) -- OK
captures: 7 test(s); not 'mouse rc=0 finger rc=0':
against the tag u4, Fizzygum: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
against the tag u4, Fizzygum-tests: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
the tree is the tag u4's in every source, test text and reference name: YES
check-moved-references rc=0 unit u4, expected: 44 pictures added (0 a new test's), 44 replaced; 0 test(s) removed whole (0 pictures gone with them) | OK — the references that moved are the ones measured, each with its hash, and no other
plants (every one) rc=0 PLANT CHECK OK: 81 plants, each seen failing by its claim
axis matrix, the edited tests once per axis: rc=0 AXIS MATRIX OK: 143 plays, 11 test(s) × 13 axes × 1
the whole suite under a finger at dpr 1: rc=0 wall-clock: 1.45 min  |  tests: 665  |  failed: 0  |  gate-violations: 0  |  shards complete: 8/8
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(280s) dpr1:PASS(138s) script:PASS(123s) apps:PASS(127s) parts:PASS(112s) menusweep:PASS(30s) pinsweep:PASS(19s) graph:PASS(16s) paint:PASS(146s) refs:PASS(3s) census:PASS(14s) serialization:PASS(206s) fracplane:PASS(8s) total=410s (2026-12-29 01:01:34)
committed: Fizzygum ad641b82, Fizzygum-tests 7551d33fba; REHEARSAL u4 DONE
```

U5:

```
homepage rc=0 HOMEPAGE EXIT=0 OK (2026-12-29 01:03:32)
tier-naming-gate on the touched tests: rc=0 ✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 60 tests; [K]-positive coverage reported above.
settle-gate on the touched tests: rc=0 ✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 60 tests.
capstone-gate on the touched tests: rc=0 ✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout schedules during paint across 60 tests.
doc-narration rc=0 OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 420 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-tests/CLAUDE.md 69207 of 69207 bytes.
REHEARSAL u5 (before the gauntlet) DONE
```

**The gauntlet, on the rehearsal's last tree, nothing running beside it**

```
GAUNTLET EXIT=0 OK — static:PASS(174s) dpr1:PASS(475s) script:PASS(331s) apihold:PASS(502s) dpr2:PASS(514s) webkit:PASS(599s) apps:PASS(124s) parts:PASS(97s) menusweep:PASS(33s) pinsweep:PASS(11s) graph:PASS(16s) selftests:PASS(2431s) paint:PASS(491s) tiernaming:PASS(492s) settle:PASS(971s) capstone:PASS(517s) refs:PASS(151s) revisits:PASS(520s) census:PASS(13s) serialization:PASS(163s) storage:PASS(492s) islandtruth:PASS(502s) vmtruth:PASS(494s) finger:PASS(749s) dpr2-script:PASS(305s) webkit-script:PASS(350s) paint-script:PASS(267s) tiernaming-script:PASS(280s) settle-script:PASS(877s) capstone-script:PASS(349s) revisits-script:PASS(379s) storage-script:PASS(391s) islandtruth-script:PASS(351s) vmtruth-script:PASS(305s) total=3712s (2026-12-29 02:09:16)
```

### A.3 The plants: one per row and per fact, each with the claim it fails

`prototype/plants/` holds 81 plants, and `prototype/plant-table.json` names for each the test that
fails under it and the words it fails by: `plant-check.js` plays that table and requires each
plant to APPLY (its `PLANT … installed` line) and its test to FAIL by those words. The table below
is written from that file. A claim that begins "no screenshots like this one" is a picture: the
plant is seen by a toolbar's pixels.

**The command's act does nothing (`CommandCatalog.perform`; for a choice, `choose`)** (U1, 16 plants: `plants/rows/no-act--…`)

| Of | Fails | By |
|---|---|---|
| align center | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 9 |
| align left | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 11 |
| align right | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 10 |
| bold | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 12 |
| change font | `macroCopiedFontToolOpensItsOwnFontsMenu` | Times sets the copy's paragraph, leaves A's in Arial, and the new menu's tick follows |
| decrease font size | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 6 |
| fewer decimals | `macroEachCommandCellDoesItsOwnAct` | the cell A1, press 10 |
| fill color | `macroSpreadsheetToolbarActsOnSelection` | UNCAUGHT ERROR during test |
| format as code | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 3 |
| increase font size | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 5 |
| italic | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 1 |
| more decimals | `macroEachCommandCellDoesItsOwnAct` | the cell A1, press 9 |
| redo | `macroACancelledStrokeIsNoUndoStep` | the fixture: a press on Redo brought the released stroke back [the drawing as after the released stroke] |
| slider in cell | `macroSpreadsheetToolbarActsOnSelection` | UNCAUGHT ERROR during test |
| undo | `macroACancelledStrokeIsNoUndoStep` | (a) a cancelled stroke records no step: the one press on Undo after it takes back the released stroke before it, giving back the drawing as it stood before that stroke, and leaves nothing to undo [the drawing as before the released stroke, Undo acts] |
| useful snippets | `macroOneWindowAppsKeepTheirWindowOnTheShelf` | useful snippets: the click opens one window |

**A command that shows a state reads OFF whatever its subject holds (`isOnFor`)** (U1, 6 plants: `plants/rows/never-on--…`)

| Of | Fails | By |
|---|---|---|
| align center | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 9 |
| align left | `macroEachCommandCellDoesItsOwnAct` | the paragraph as it is born, and the one cell lit for it |
| align right | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 10 |
| bold | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 12 |
| format as code | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 3 |
| italic | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 1 |

**The command can be asked of any subject it is handed, so its cell never dims and never refuses (`canBeAskedOf`)** (U1, 15 plants: `plants/rows/never-refused--…`)

| Of | Fails | By |
|---|---|---|
| align center | `macroEachCommandCellDoesItsOwnAct` | the box in the column, align center: where it stands in its stack / the cells lit |
| align left | `macroEachCommandCellDoesItsOwnAct` | the box in the column, align left: where it stands in its stack / the cells lit |
| align right | `macroEachCommandCellDoesItsOwnAct` | the box in the column, align right: where it stands in its stack / the cells lit |
| bold | `macroEachCommandCellDoesItsOwnAct` | of a box in a column only the alignments can be asked, and none is lit |
| change font | `macroEachCommandCellDoesItsOwnAct` | of a box in a column only the alignments can be asked, and none is lit |
| decrease font size | `macroEachCommandCellDoesItsOwnAct` | of a box in a column only the alignments can be asked, and none is lit |
| fewer decimals | `macroSpreadsheetColorCell` | no screenshots like this one: SystemTest_macroSpreadsheetColorCell_image_1 |
| fill color | `macroToolbarBandIsAsDeepAsAStrip` | no screenshots like this one: SystemTest_macroToolbarBandIsAsDeepAsAStrip_image_1 |
| format as code | `macroEachCommandCellDoesItsOwnAct` | of a box in a column only the alignments can be asked, and none is lit |
| increase font size | `macroEachCommandCellDoesItsOwnAct` | of a box in a column only the alignments can be asked, and none is lit |
| italic | `macroEachCommandCellDoesItsOwnAct` | of a box in a column only the alignments can be asked, and none is lit |
| more decimals | `macroSpreadsheetColorCell` | no screenshots like this one: SystemTest_macroSpreadsheetColorCell_image_1 |
| redo | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| slider in cell | `macroToolbarBandIsAsDeepAsAStrip` | no screenshots like this one: SystemTest_macroToolbarBandIsAsDeepAsAStrip_image_1 |
| undo | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |

**The command's cell wears another command's face (`CommandButtonWdgt.faces`)** (U1, 16 plants: `plants/rows/wrong-face--…`)

| Of | Fails | By |
|---|---|---|
| align center | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| align left | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| align right | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| bold | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| change font | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| decrease font size | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| fewer decimals | `macroSpreadsheetColorCell` | no screenshots like this one: SystemTest_macroSpreadsheetColorCell_image_1 |
| fill color | `macroSpreadsheetColorCell` | no screenshots like this one: SystemTest_macroSpreadsheetColorCell_image_1 |
| format as code | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| increase font size | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| italic | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| more decimals | `macroSpreadsheetColorCell` | no screenshots like this one: SystemTest_macroSpreadsheetColorCell_image_1 |
| redo | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| slider in cell | `macroSpreadsheetColorCell` | no screenshots like this one: SystemTest_macroSpreadsheetColorCell_image_1 |
| undo | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |
| useful snippets | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |

**One fact of one row, changed** (U1, 8 plants: `plants/row-facts/…`)

| Of | Fails | By |
|---|---|---|
| a seventeenth row stands in core's table | `macroEachCommandCellDoesItsOwnAct` | the commands the tables state / the commands that have a face |
| align center, asked of a widget in a column, stands it at the right | `macroEachCommandCellDoesItsOwnAct` | the box in the column, align center: where it stands in its stack / the cells lit |
| format as code, pressed off, sets Times where the row says Arial | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 4 |
| fewer decimals steps up | `macroEachCommandCellDoesItsOwnAct` | the cell A1, press 10 |
| italic's light reads the bold field | `macroEachCommandCellDoesItsOwnAct` | the paragraph, press 1 |
| slider in cell writes another formula | `macroSpreadsheetToolbarActsOnSelection` | the slider tool enters a slider formula in C1 |
| undo is asked of the cell's ordinary subject, not of what the world says an undo acts on | `macroUndoKeysReachTheSurfaceUnderASelectedWidget` | (3) with the rectangle selected and A to take back, the floating Undo cell shows lit and the Redo cell dimmed on the screen [Undo's look, Redo's look] |
| undo can be asked when there is no step to take back | `macroDockedTextBarActsOnlyInItsWindow` | no screenshots like this one: SystemTest_macroDockedTextBarActsOnlyInItsWindow_image_1 |

**Every command says it shows a state (`showsAState`)** (U1, 1 plant: `plants/every-command-shows-a-state…`)

| Of | Fails | By |
|---|---|---|
| a font size, the snippets window: each says it shows a state | `macroOverflowRowOfADimmedToolIsDisabled` | a row carries a tick only where its command shows a state |

**The menu half of the catalog, for every row at once** (U2, 8 plants: `plants/menu/…`)

| Of | Fails | By |
|---|---|---|
| the font's row opens no menu | `macroTextMenuRowsAreTheToolbarsCommands` | the font's row opens a Fonts menu of nine, Arial ticked |
| a row of the Fonts menu sets nothing | `macroTextMenuRowsAreTheToolbarsCommands` | its Georgia row sets the paragraph's font: the paragraph / the menu's ticked rows / the bar's lit cells |
| the Fonts menu's rows are enabled in view-mode content | `macroPinnedTextMenuGreysItsEditingRowsInViewMode` | in view mode every Fonts row is disabled |
| the Fonts menu ticks no font | `macroTextMenuRowsAreTheToolbarsCommands` | the font's row opens a Fonts menu of nine, Arial ticked |
| a command's menu row does nothing | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 1 |
| a command's menu row is enabled in view-mode content | `macroPinnedTextMenuGreysItsEditingRowsInViewMode` | in view mode every editing row is disabled |
| a command's menu row is built with no tick | `macroTextMenuRowsAreTheToolbarsCommands` | as born: the paragraph / the menu's ticked rows / the bar's lit cells |
| a tick is announced by no one, so a pinned menu goes stale | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 1 |

**One row of a text's menu** (U2, 11 plants: `plants/menu-rows/…`)

| Of | Fails | By |
|---|---|---|
| the row is never ticked: align center | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 3 |
| the row is never ticked: align left | `macroTextMenuRowsAreTheToolbarsCommands` | as born: the paragraph / the menu's ticked rows / the bar's lit cells |
| the row is never ticked: align right | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 4 |
| the row is never ticked: bold | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 6 |
| the row is never ticked: italic | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 1 |
| the row does nothing: align center | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 3 |
| the row does nothing: align left | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 5 |
| the row does nothing: align right | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 4 |
| the row does nothing: bold | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 6 |
| the row does nothing: change font | `macroTextMenuRowsAreTheToolbarsCommands` | the font's row opens a Fonts menu of nine, Arial ticked |
| the row does nothing: italic | `macroTextMenuRowsAreTheToolbarsCommands` | the menu, press 1 |

By test: `macroEachCommandCellDoesItsOwnAct` 30; `macroTextMenuRowsAreTheToolbarsCommands` 17; `macroDockedTextBarActsOnlyInItsWindow` 15; `macroSpreadsheetColorCell` 6; `macroSpreadsheetToolbarActsOnSelection` 3; `macroToolbarBandIsAsDeepAsAStrip` 2; `macroACancelledStrokeIsNoUndoStep` 2; `macroPinnedTextMenuGreysItsEditingRowsInViewMode` 2; `macroOverflowRowOfADimmedToolIsDisabled` 1; `macroUndoKeysReachTheSurfaceUnderASelectedWidget` 1; `macroCopiedFontToolOpensItsOwnFontsMenu` 1; `macroOneWindowAppsKeepTheirWindowOnTheShelf` 1.

---

## Appendix B. What each patch changes, file by file

For a tree that has moved and a patch that no longer applies: make these changes by hand,
then compare with the patch hunk by hunk. A patch of the tests repository holds a test's
TEXT only: its pictures are captured by the unit's step (the references' names carry their
pixels' hash, which `check-moved-references.js` holds to the plan's measurement).

### B.1 `u1-fizzygum.patch` (64 files, 673 lines added, 825 removed) and `u1-tests.patch` (77 files, 361 lines added, 214 removed, its pictures apart)

**New, core** (`src/`, top level):

- `CommandCatalog.coffee`: the tables' one reader, all statics. `tables` (core's, then the
  authoring part's behind `AuthoringCommands?`), `rowOf name` (an OWN row of the first table
  that has it), `needOf row` (what a subject must offer: `row.does ? row.flag?.set ?
  row.steps?.from ? row.choice?.set`), `canBeAskedOf name, subject`, `perform name, subject`,
  `showsAState name`, `isOnFor name, subject`, `choicesOf name`, `chosenFor name, subject`,
  `choose name, subject, value`. Its header is the reference for what a row may state.
- `CoreCommands.coffee`: eleven rows (the nine text commands in the text toolbar's order,
  undo, redo) and the two font-size ladders, `fontSizeAbove` and `fontSizeBelow`, which were
  the bodies of the two font-size tools.

**New, the authoring part** (`src/authoring/`):

- `AuthoringCommands.coffee`: five rows (fill color, fewer and more decimals, slider in cell,
  useful snippets).
- `CommandButtonWdgt.coffee`: the one cell class. It is the old base
  (`EditorContentPropertyChangerButtonWdgt`) with what the sixteen subclasses overrode read
  from the row instead: `constructor: (@commandName)` (refusing a name no table has),
  `@faces` (the table of faces, one line a command), `@cellsFor names` (a roster's cells),
  `colloquialName` (the command's name and "button"), `_row`, `_handedSubject` and
  `_subjectNow` (the editor's style subject, or the world's query the row names, or for an
  alignment the stack spec of a widget in a column), `hasSomethingToActOn`, `showsAState`,
  `isActiveTool`, `activated` (a choice opens its menu, anything else is `perform`), and the
  font tool's menu generalised to any choice (`_openChoiceMenu`, `_myOpenChoiceMenu`,
  `_newChoiceMenu`, `_choiceMenuAnnouncer`, `currentChoice`, `chooseFromMenu`).

**Removed** (`src/authoring/`, eighteen files: seventeen classes go, and the base is the one
that stays, under its new name and rewritten, which git shows as a file removed and a file
added): `EditorContentPropertyChangerButtonWdgt`, `AlignButtonWdgt`, and the sixteen tools (`AlignCenter…`, `AlignLeft…`, `AlignRight…`,
`Bold…`, `ChangeFont…`, `DecreaseFontSize…`, `FewerDecimals…`, `FillColor…`,
`FormatAsCode…`, `IncreaseFontSize…`, `Italic…`, `MoreDecimals…`, `Redo…`,
`SliderInCell…`, `Templates…`, `Undo…ButtonWdgt`).

**Changed, code:**

- `src/authoring/TextToolbarWdgt.coffee`, `SheetToolbarWdgt.coffee`: the roster is a list of
  command names handed to `CommandButtonWdgt.cellsFor`.
- `src/authoring/PaintToolbarWdgt.coffee`: `(new CommandButtonWdgt "undo")`, `(… "redo")`.
- `src/authoring/InfoDocs.coffee`: `new CommandButtonWdgt "useful snippets"`.
- `src/app-kit/OverflowChevronButtonWdgt.coffee`: an overflow row's tick asks
  `(tool.showsAState?() ? true)` beside the existence tests (reframe 3).

**Changed, words only** (a comment that named a removed class or member names what stands
there now): `src/FrameWdgt`, `GlassBoxBottomWdgt`, `Theme`, `WorldWdgt`,
`app-kit/ToolbarWdgt`, `authoring/DrawingSizeButtonWdgt`, `StretchableCanvasWdgt`,
`TemplatesApp`, `basic-widgets/StringWdgt`, `Widget`, `menu-system/MenuRowReflectionSpec`,
`icons/IconAppearance`, `serialization/Serializer`, `spreadsheet/SheetCellStyle`,
`SimpleSpreadsheetWdgt`, and the thirteen icon classes of `src/authoring-icons/` a cell
wears ("worn by the text toolbar's bold cell (`CommandButtonWdgt.faces`)").

**Changed, the gates:**

- `buildSystem/check-scripting-api-statements.js` and its self-test: the clause "a class
  declaring a `verb:` states its calls" goes with the fifteen classes that declared one (the
  rule now has no subject: the act is a row's, and a row's setter is held by the tests), and
  the unstated-classes budget goes from 41 to 40.
- `buildSystem/check-layering.js` and its self-test: the ceiling of sanctioned settling calls
  goes from 36 to 30, with its dated reason in the file (six low-level methods went with their
  classes, the `_actOn` of the bold, italic, format-as-code, two font-size and slider-in-cell
  tools; what they did is done by a public method, `CommandCatalog.perform`, called by a
  cell's press, which needs no marker).

**Changed, docs:** `docs/architecture/toolbars.md` (§5, the property tools, rewritten around
the row; §8's file list), `lint-and-static-checks.md`, `visual-design-system.md`,
`widget-authoring-guidelines.md`, `src/macros/MACRO-PATTERNS.md`.

**The tests repository:**

- New: `tests/SystemTest_macroEachCommandCellDoesItsOwnAct/` (Appendix C.1).
- Every test that named a tool's class names its command: `new BoldButtonWdgt` is
  `new CommandButtonWdgt "bold"`; `w instanceof ItalicButtonWdgt` is
  `w.commandName is "italic"`; a finder that took a class takes a name; a class tag naming a
  removed class names `CommandButtonWdgt`; a comment or a description that named a removed
  class or member says what stands there now.
- `SystemTest_macroOverflowRowOfADimmedToolIsDisabled` gains one claim: "a row carries a tick
  only where its command shows a state".
- `scripts/menu-click-sweep-headless.js`: it finds the font cell by its command.
- Pictures: three tests, five shots (§7, U1, step 6).

### B.2 `u2-fizzygum.patch` (16 files, 95 lines added, 81 removed) and `u2-tests.patch` (8 files, 181 lines added, 8 removed, its pictures apart)

- `src/CommandCatalog.coffee`: the menu half. `addRowTo menu, name, subject, opts`,
  `performFromMenu`, `openChoiceFromMenu`, `chooseFromMenu`, and "THE MENU ADAPTER" note,
  which moves here from `StringWdgt.setFontNameFromMenu`.
- `src/basic-widgets/StringWdgt.coffee`: `addWidgetSpecificMenuEntries` builds its six
  command rows with `CommandCatalog.addRowTo` (each with `label:` and, for the font,
  `toolTip:`, keeping today's words); `toggleWeight`, `toggleItalic`, `fontsMenu` and
  `setFontNameFromMenu` go.
- Words only: the eight places that pointed at `StringWdgt.setFontNameFromMenu` for the menu
  adapter's shape point at `CommandCatalog.performFromMenu` (`SaveShortcutPromptWdgt`,
  `Wallpaper`, `OverflowChevronButtonWdgt`, `PanelWdgt`, `ViewportWdgt`, `Widget`,
  `docs/architecture/constructor-and-parameter-conventions.md`,
  `buildSystem/check-menu-actions.js`); the places that listed `toggleWeight` and
  `toggleItalic` among a text's settling setters list `setBold` and `setItalic`
  (`SimpleTextWdgt`, `buildSystem/check-layering.js`, `buildSystem/lib/settling-setters.js`,
  `lint-and-static-checks.md`, `MACRO-PATTERNS.md`). No rule of a gate changes.
- `docs/architecture/toolbars.md` §5.2: one bullet, "a command's row in a widget's own menu".
- The tests repository: new, `tests/SystemTest_macroTextMenuRowsAreTheToolbarsCommands/`
  (Appendix C.2); `scripts/serialization-roundtrip-headless.js` and
  `scripts/lib/serialization-expectations.js` gain the check of Appendix C.3; three tests call
  `setBold` / `setItalic` where they called the toggles
  (`macroColdPendingTextStampsItsLetters`, `macroMixedToolbarKeepsEveryLookCurrent`,
  `macroTextWdgtFillModesWeightAndPasteOverSelection`).
- Pictures: ten tests, twenty-nine shots, each an inspector on a text whose member list is
  four names shorter (§7, U2, step 6).

### B.3 `u3-fizzygum.patch` (4 files, 23 lines added, 23 removed) and `u3-tests.patch` (16 files, 57 lines added, 57 removed, its pictures apart)

- `src/basic-widgets/StringWdgt.coffee`: the six `addRowTo` calls lose `label:` and
  `toolTip:`.
- `src/CommandCatalog.coffee`: `addRowTo` loses `opts.label` and `opts.toolTip`; its comment
  says the row words the command's name.
- `docs/architecture/toolbars.md` §5.2: the bullet's last sentence goes (no row has words of
  its own). `src/macros/MACRO-PATTERNS.md`: the examples name the rows by the new words.
- The tests repository: ten tests name the four rows by the new words, in a press, a list of
  rows or a sentence of their metadata; twelve tests' pictures of a text's menu
  (§7, U3, step 4).

### B.4 `u4-fizzygum.patch` (3 files, 19 lines added, 19 removed) and `u4-tests.patch` (19 files, 53 lines added, 53 removed, its pictures apart): only on D1 = B

- `src/basic-widgets/StringWdgt.coffee`: five labels lose their typed arrow, each where the
  row is added and where its tick's reflection names it ("Align top", "Align middle", "Align
  bottom", "Expand to fill", "Shrink to fit").
- `src/SimpleTextWdgt.coffee`: the five labels a paragraph leaves out of the menu are found
  by the same words (`addWidgetSpecificMenuEntries`).
- `src/macros/MACRO-PATTERNS.md`: the examples.
- The tests repository: 11 tests name the rows by the new words;
  7 tests' pictures of a text box's menu (§7, U4, step 4).

---

## Appendix C. The two new tests

Both are in `new-test/`, whole, as the unit that adds each has it (U3 rewords two press
tables of the second: its patch carries that). Both assert VALUES only and take no picture:
what a command does is a fact about the subject, and a picture of a lit cell would hold the
face's pixels, not the row. Each was written after a reach instrument said what no test
pressed (§5.4), and each failed, by a claim of its own, under every plant it is named for
(Appendix A.3).

### C.1 `SystemTest_macroEachCommandCellDoesItsOwnAct` (U1)

**What it holds.** Every row of the two command tables, on each kind of subject the command
has. One cell class shows every command, so what a press does is data; a row stating another
command's setter, field or value passes every test that presses only Bold.

**What it does.** It asks for a cell of a command no table has (refused, the Error naming
it), then reads the tables' ROSTER against a list written out in the test: the sixteen
commands the two tables state and the same sixteen in the table of faces. A row added later
fails there until someone has listed it, which is the moment to write what a press of it
must do. It opens a Docs Maker 700 wide and presses, on its paragraph: italic twice, format
as code twice, the two font sizes, the three alignments, bold twice. It embeds a rectangle
in the document's column and presses the three alignments on it. It launches the Sheets app,
types 1.5 into A1 and presses italic, the font sizes, the alignments and the decimals. After
each press it reads the subject's style and exactly which cells are lit, against values
written out in the test (never read off the tables).

**What it does not hold**, and what does: "fill color", "slider in cell", "useful snippets",
"undo" and "redo" are pressed by tests that were there before (`macroSpreadsheetColorCell`,
`macroSpreadsheetToolbarActsOnSelection`, `macroOneWindowAppsKeepTheirWindowOnTheShelf`,
`macroACancelledStrokeIsNoUndoStep`, `macroUndoKeysReachTheSurfaceUnderASelectedWidget`); a
cell's FACE is held by the toolbars' pictures (`macroDockedTextBarActsOnlyInItsWindow`,
`macroSpreadsheetColorCell`, `macroToolbarBandIsAsDeepAsAStrip`); "change font" by
`macroCopiedFontToolOpensItsOwnFontsMenu`. Appendix A.3 names, plant by plant, the test that
fails.

**Its way of finding a cell.** By its command: `bar.topWdgtSuchThat (w) -> w.commandName is
commandName`, never by a class (there is one) and never by a position in the bar.

**Notes for whoever edits it.** A press's expected value is a row of a small table at the top
of each of its three parts (`[command, the subject's style after it, the cells lit]`, the
style written `false|true|Arial|15|LEFT`): keep the values literal. The sheet's bar shows all twelve cells only in a window 900 wide,
which is why the test widens it and asserts that every cell is in view before the first
press: a cell in the overflow menu is not pressed by a click on the bar.

### C.2 `SystemTest_macroTextMenuRowsAreTheToolbarsCommands` (U2)

**What it holds.** The menu half: a text's menu builds its rows for bold, italic, the three
horizontal alignments and the font from the rows a toolbar's cells read, and those rows
dispatch to the catalog with the text as an argument.

**What it does.** It opens a Docs Maker, opens its paragraph's own menu, pins it and drags it
clear of the window. It presses, in the pinned menu: Italic twice, Align center, Align right,
Align left, Bold; then the font's row and, in the Fonts menu that opens, Georgia; then the
font's row again to read which font is ticked. Then the toolbar's bold cell and its align
center cell. Then it duplicates the pinned menu and presses the copy's Italic. After each
press it reads three things at once: the paragraph's style, exactly which of the menu's five
state rows are ticked, and exactly which of the bar's cells are lit.

**Why the copy.** A row made from a command has the class `CommandCatalog` as its target and
the text as an argument. A copied menu's row must still act on the SAME paragraph: the copy
is where a row that lost its argument, or a target that did not survive the copy, shows.

**It fails by its own claim.** The readings of the Fonts menu answer for a menu that is not
there (`rowsOfMenu`, `fontTickedIn`), and the test stops at a failed premise (`return unless
…`). Its first draft read the rows of a menu that had not opened and died of an uncaught
error two minutes later with no claim named: a plant must fail a test by a sentence.

**Notes for whoever edits it.** The claims name the font's row by what it is ("the font's
row"), never by its label, which U3 changes. A subroutine called with a `…Macro` name is
fine; a local helper may not be NAMED `…Macro` (the invocation rewriter mangles it), so the
helpers are `rowsOfMenu`, `fontTickedIn`, `cellOf`.

### C.3 The serialization rig's check (U2)

`scripts/serialization-roundtrip-headless.js`, section `world`:
`world.pinnedTextMenu.commandRowsActAfterSnapshot`. It pins a text's menu with its Bold row
ticked, saves the world, loads it, and requires in the loaded world: the Bold row ticked, its
target the command catalog (the class, by identity), and a press of it unbolding the loaded
text. It cleans up what it made and stands in its own `try` block, so a throw in it cannot
skip the checks after it. Its plant (`plants/rig/a-file-does-not-name-the-catalog.js`) makes
a file write the row's target as nothing: the rig then exits 1 with that ONE mismatch.

---

## Appendix D. Start prompt for the executing session

Paste this as the first message of a fresh session (Opus) whose working directory is
`/Users/davidedellacasa/code/Fizzygum-all`. Its second paragraph carries the owner's two
answers (§6.2); as written it holds the author's recommendations, D1 = B and D2 = A. For
D1 = A, change that paragraph's first sentence to say so: the run then leaves U4 out. D1 = C
or D2 = B is not a run of this plan: each sends it back to its author.

```
Execute, cold, the plan at
  Fizzygum/docs/plans/commands-as-rows/commands-as-rows-plan.md
("A command is a row of a command table"). Use the execute-plan-tier skill.

My answers to its two open decisions (its §6.2): D1 = B (all eight alignment and fitting rows
of a text box's menu read in plain words: run U4), D2 = A (a window saved by an older build
is refused in words; no loader map). Its other decisions I ruled before it was written (its
§6.1). Nothing is left to ask me before you start.

Read first, in this order: the workspace CLAUDE.md, Fizzygum/CLAUDE.md,
Fizzygum-tests/CLAUDE.md, then the plan from its head to the end of its §9. Read an appendix
when a step names it. Then run /Users/davidedellacasa/code/Fizzygum-all/fg status and check
it against the plan's §0.5 step 1: Fizzygum at 6384c0c0 (one commit ahead of origin, which is
mine to push), Fizzygum-tests at 91c4678d07, both clean but for the plan's own files (the
plan's folder, and two notes under Fizzygum/docs that its authoring edited: BACKLOG.md and
plans/unification-survey-plan.md). If either repository has moved, or anything else is
uncommitted, stop and tell me.

What the plan is: "Bold" is written today as a row of the text's menu and again as a toolbar
button class. The plan states each such command ONCE, as a row of a command table. The
sixteen property-tool classes of the toolbars become rows read by one cell class,
CommandButtonWdgt (U1); the text's menu builds Bold, Italic, the three alignments and the
Fonts menu from the same rows (U2); each command then gets one wording on both surfaces
(U3), and the menu's five other arrowed rows read in plain words too (U4, my D1); then the
production tree, the audits, the notes and one gauntlet (U5). Nothing a person sees changes
in U1 and U2. The edits are PATCHES beside the plan, proven to reproduce a tree that passed
every gate. You apply them, build, capture the pictures the plan lists, check each against
the plan's hashes, look at them, run the plants, the axes and the followers, then the unit's
gate.

Grants for this run:
- Commit the plan's own files first (docs only), as one commit of Fizzygum.
- Commit each unit, one commit per repository, when its gate is green: U1 to U4 on
  `fg presuite`, U5 on `fg gauntlet` and `fg doc-narration`. Use the plan's suggested
  messages (git commit -F <file>, never a message with backticks on the command line), each
  ending with your attribution lines.
- Capture the reference pictures the plan lists for a unit, and no other.
- Archive the plan and update the notes as U5 says, and update the memory note.
- NEVER push. NEVER raise a ceiling, edit a baseline or a gate beyond what a patch holds, or
  capture a picture the plan does not list: each of those is a finding. Stop and tell me.

How to work: run straight through the five units without asking. Tell me the expected time
at the start. Every long operation goes in the background with its output in a log; wait for
its completion notice; tell me in a line every five minutes or so where you are. Invoke fg by
its absolute path, never piped. Before each long run, kill the legacy screensaver if it runs.
Run nothing beside the gauntlet.

Stop and report, without working around it, if: a patch does not apply and Appendix B does
not settle it; a picture moves that the plan does not list, or a listed hash differs; a plant
leaves its test passing; a gate prints a number the plan does not state; the gauntlet is not
green (name the leg and its kept log; do not run it again in the hope that it passes).

When done: the commits of both repositories, the gauntlet's verdict line, everything that
differed from the plan, and what the plan files for later. Do not push.
```
