# "Find in code": from a name selected in a code text box to the class or member it names

**Written to be executed COLD by an LLM/engineer with ZERO prior context.**
**STATUS: AUTHORED 2026-12-03 — ✅ COMPLETE 2026-12-06**, executed from Fizzygum `ec14b3b2` / Fizzygum-tests
`e63e0b3b5d` (574 SystemTests, 576 after it). U0 predicted that no existing picture would move, and none did; U1 the
row, its door and the find; U2 two tests and thirteen plants; UT nothing to build (a finger's double tap and hold
already reach the row: only finger references); U3 three menu-sweep roots and the parts rig's
`FIND_IN_CODE_LOADS_THE_TOOL`; U4 the docs, the owner's review page, the gauntlet. §11 is the ledger; the §9 limits
are `BACKLOG.md` lines under this plan.
AUTHORED 2026-12-03 while another session held the tree (the paint-app loop, mid-recapture), with no source edit, no
build and no suite run: every fact in §1 was READ off the tree at Fizzygum `8e4e78ff` / Fizzygum-tests `ba64debae9`,
and three were MEASURED by a read-only headless probe (§1.8). U0 re-read §1 against the tree it executes from; what
had moved since (the code-in-colours arc landed `_codeAreaIStandIn` and `holdsCode`, the paint-app arc
`openCodeBrowserAt` and `standOnTheCategory`) is corrected where each fact stands, and §11 is the execution's ledger.
Line numbers drift: the quoted method or symbol name is authoritative, so grep it fresh before trusting a number.
Whatever is marked "read, not run" is a step to verify, never a result.

## Mandate

**Make a name read in code lead to the code it names.** A person reading a method sees `@dot pos, @ink(), 1` and has
no way from that text to the method `dot`. After this plan: they select the name, open the text's menu, choose
**Find in code**, and a code browser opens beside them on the class or member of that name; several classes
declaring it give a menu of them; none gives a bubble that says so. One mechanism, for every code text box, in
developer mode and in user mode, by mouse and by finger.

This closes the gap; it does not paper over it. Nothing tool-specific is added (no "Verbs" button on a paint tool),
and no second find is written: the walk is the code browser's own find, reached through its public seat.

**What is out, by decision, and filed instead (§9):** a finger's RANGE selection, selecting in read-only code,
finding class-side (static) members, and preferring the code's own class among several.

---

## Decisions for the owner (each has a default the plan is written for)

**RULED 2026-12-03 (owner): the defaults stand, all four.** The alternatives stay in the table as what was weighed;
§4.9 is not built.

| # | Question | Default (this plan) | Alternative |
|---|---|---|---|
| D1 | The row's words and manner | **"Find in code"**, no "…": it acts at once, and is offered only while ONE name is selected | **"Find in code…"**, always present in a code text box: it opens the find's prompt holding the selection, and OK finds. Delta: §4.9 |
| D2 | Which text boxes are "code" | The code area family (`CodeAreaWdgt`): a member's editor, a script, the console, the error log | Every text that offers run rows, which today is every text in the world (§1.2). Delta: drop `holdsCode` and its climb |
| D3 | More than 40 classes declare the name (8 names today, §1.8) | The code browser opens beside, with a bubble saying how many and to type the class in its Find… | A bubble by the hand only, no window |
| D4 | How far the touch unit goes | A finger can select ONE WORD and reach the row; if it cannot today, UT builds what is missing | Also build a finger's range selection here (sketch in §9.1) |

The row has no "…" by the house's own rule: an ellipsis says a row asks first (`Widget._addEditCodeMenuEntry`'s
comment: `No "…": opening a window asks nothing more`).

---

## 0. Orientation

### 0.1 What Fizzygum is

A CoffeeScript "web operating system" drawn on one HTML5 canvas. Every class's source ships as text and is compiled
in the browser; there is no module system (every class is a global). Three sibling repos under `Fizzygum-all/`:
`Fizzygum/` (source and build), `Fizzygum-tests/` (the SystemTest suite and its rigs), `Fizzygum-builds/`
(generated). **Read `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` first**; they
hold the commands and the rules this plan assumes. Everything runs through the wrapper
`/Users/davidedellacasa/code/Fizzygum-all/fg` (absolute path, never `./fg`).

### 0.2 The arcs this stands on

- **The inspector as a browser** (loop DONE 2026-11-30; plan `docs/plans/inspector-browser-plan.md`, or
  `docs/archive/` if it has moved). It built the code browser (packages, classes, method categories, members), the
  trail's **Find…** button and the find behind it (`InspectorBrowserWdgt.findByName`), and "Open in a new
  inspector", which opens a window BESIDE the one asked from.
- **The paint app revamp** (loop running on 2026-12-03 from `Fizzygum-tests/.scratch/paint-app/LEDGER.md`; plan
  `docs/plans/paint-app-plan.md`). Its unit U2 made a paint tool an object of recipes a person edits ("Edit code"
  on a tool cell), each recipe running with `@` the paint surface.
- **This plan's origin** (owner, 2026-12-03): "Edit code" on the pencil opens `strokeBegan`, which reads
  `(pos) -> @dot pos, @ink(), 1`, and `dot` is nowhere in the pencil tool. It is `CanvasGlassTopWdgt.dot`. The
  owner proposed selecting the name and finding it from the text's menu, as the most general answer.

### 0.3 The critical reframes

1. **The find already exists and already lands on the right method.** Measured (§1.8): the code browser's Find…,
   given `dot`, walks to `authoring › CanvasGlassTopWdgt › paint verbs › dot`. What is missing is a way to ASK it
   from the text, and an asking that does not depend on which browser the text stands in: the Find… of the tool's
   own inspector searches the tool's members alone and answers `no member of Pencil tool begins "dot"`.
2. **A selected name is a WHOLE name, so it is matched exactly and by case.** The typed find matches by prefix and
   sets case aside, because a name is typed a letter at a time. Handed a selection, that would send `color` to the
   class `Color` (23 member names equal a class name once case is set aside; none does in the same case, §1.8) and
   `pos` to every member beginning `pos`.
3. **No knowledge of `@` is needed.** The find is by NAME among all classes (Smalltalk's "implementors"), so a tool
   recipe, whose `@` is another object, is served like any other code.
4. **In user mode a text builds no menu at all** (§1.3). The row needs the user-mode menu seat too, or the feature
   exists only for a developer.

### 0.5 Cold-execution protocol

1. Read the three CLAUDE.md files, then this whole file. Do not start from a section.
2. **Check the tree is free.** `fg status`: no RUNNING verdict, both repos clean or holding only what the owner says
   is theirs. This plan edits `src/` and `tests/`; a running long op OWNS its inputs.
3. Run **U0** in full before any source edit: the anchors of §1 re-verified, a green baseline, the stand-in run.
4. Units in order: **U0, U1, U2, UT, U3, U4**. One unit at a time; each ends with the gate named in it.
5. **Never commit or push without asking**: present the summary and the message, and wait. Commit messages go
   through `git commit -F <file>`; `git -C <abs-repo>` for every git command.
6. A gate finding is answered by its CLASS (`Fizzygum/docs/architecture/lint-and-static-checks.md` §3b): an
   invariant is fixed at its cause or the work stops and reports; a convention is met or takes its gate's marker
   with a real reason; a budget may be raised with a dated reason. A shape is never bent to fit a count.
7. **Stop after two falsified fixes** of one failure: the model is wrong; write down what was measured and ask.
8. Look at every picture a change moves before recapturing it. A changed picture nobody looked at is not a pass.
9. Comments are a deliverable: every new method carries a comment in the house's form (the files this plan cites
   are the examples; the rubric is `Fizzygum-all/.claude/comment-rubric.md`). Present tense, no history.

---

## 1. The mechanism today (read at the commits above)

### 1.1 The code text boxes

`CodeAreaWdgt` (`src/CodeAreaWdgt.coffee`, core) is the base of "a code area on top, a footer band of buttons
below". Four classes derive from it: `MemberEditorWdgt` (meta-tools: an inspector's view of one member),
`ScriptWdgt` (core: a script window), `ConsoleWdgt` (meta-tools), `ErrorsLogViewerWdgt` (core). Each builds its code
area with `_newCodeArea`: a `TextAreaWdgt` (`src/TextAreaWdgt.coffee`, a `ViewportWdgt`) whose `textWdgt` is a
`SimpleTextWdgt` (`extends TextWdgt extends StringWdgt`). `CodeAreaWdgt.textWidget` is that text.

Editability differs: `_buildEditableCodeAreaNoSettle` (script, member editor) sets `isEditable = true` and calls
`enableSelecting()`; `MemberEditorWdgt._buildAndConnectChildrenNoSettle` then narrows it to
`(MemberRef.canEdit @memberRef.holder) and @memberRef.name isnt "constructor"`. `_buildMonoCodeAreaNoSettle`
(console, error log) is editable too.

### 1.2 A text's menu, and its run rows

- `TextAreaWdgt` sets `takesOverAndMergesChildrensMenus = true`, so a right-click on its text asks the TEXT AREA for
  the menu (`Widget._widgetToAskMenuTo`), and `ViewportWdgt.addWidgetSpecificMenuEntries` hands the build to its lone
  text child's `addWidgetSpecificMenuEntries`.
- `StringWdgt.addWidgetSpecificMenuEntries` is `super`, then `@_addTextMenuEntries menu`, then the connection block.
  A subclass adds rows by extending `_addTextMenuEntries` (its comment: rows appended after would land below the
  connection block).
- `TextWdgt._addTextMenuEntries` (`src/basic-widgets/TextWdgt.coffee`): `super`, the "Soft wrap" row unless in view
  mode, then **the run rows**, guarded by `return unless @_codeReceiver()?`:

  ```coffee
      return unless @_codeReceiver()?
      menu.addLine()
      if @selection().trim() != ''
        menu.addMenuItem "Run selection", @, "runSelection"
        menu.addMenuItem "Show selection", @, "showSelection", toolTip: "run the\nselected code\nand show its value"
        menu.addMenuItem "Inspect selection", @, "inspectSelection", toolTip: "run the\nselected code\nand inspect its value"
      menu.addMenuItem "Run contents", @, "runContents"
  ```

  These are this plan's precedent: selection rows offered only while something is selected, their action a public
  method of the text that reads the selection AT THE CLICK (`runSelection: -> @_runningTypedCode @selection()`).
- `TextWdgt._codeReceiver` climbs the text's parents to the nearest container DEFINING `codeReceiver`. `WorldWdgt`
  defines it, so every text in the world has a receiver and offers run rows; `MemberEditorWdgt.codeReceiver`
  answers nothing for a class's member or a paint tool's (`MemberRef.codeReceiverOf`), so those editors offer no
  run rows. **So "has a code receiver" is not "is a code box"**: it is true of a label on the desktop and false of
  a tool's recipe.
- In developer mode a right-click on a widget nested in others opens the HIERARCHY menu first
  (`Widget.buildContextMenu`: `getHierarchyMenuWidgets`), and the text area's own menu from its row there.
  `SystemTest_macroInspectorCodePaneRunsAgainstItsSubject` is the worked example of reaching a member editor's run
  rows; `SystemTest_macroTextRunRowsReflectSelection` of a lone text's.

### 1.3 Developer mode, user mode

`world.isDevMode` is ON after boot (`window.finishWorldSetup` in `src/boot/globalFunctions.coffee`: "The constructor
declares dev mode OFF; boot turns it ON"); "Switch to user mode" flips it. In USER mode `Widget.buildContextMenu`
builds NO widget's menu, so the gesture climbs to the desktop's (`ActivePointerWdgt.openContextMenuAtPointer` climbs
parents until one builds a menu), with three exceptions, tried on each widget of the climb in this order:

```coffee
    else if (edit = @_memberToEdit?())?                                        # "Edit code"
    else if @addMenuEntriesForWhatIName? and (thing = @toOpenInANewInspector())?   # "Open in a new inspector"
    else if @_addUserModeMenuEntries? and (title = @_userModeMenuTitle())?
      menu = new MenuWdgt @, target: @, title: title
      @_addUserModeMenuEntries menu
      menu
```

The third is the seat this plan uses. Its users are `StretchableCanvasWdgt` ("Canvas size…"), which answers a title
only while it offers the row, so the climb goes on otherwise, and a paint tool's cell
(`CodeInjectingSimpleRectangularButtonWdgt`: "Paint verbs", reached by the first branch too, which adds the rows of
`_addUserModeMenuEntries` after "Edit code"). The title is "the person's word for what they
pressed" and is shown in capitals.

### 1.4 Selecting

All in `src/basic-widgets/StringWdgt.coffee`. `selection()` is the text between `startMark` and `endMark` (the empty
string while neither is set).

- **A double click selects the word** (`doubleActivated`, while `isTextEntryField()`):
  `TextSlots.wordAround @text, world.caret?.slot`, a word being letters, digits and underscores. So a double click
  on `dot` in `@dot` selects `dot`, without the `@`.
- A press and drag selects (`pressBegan`, `_stepSelectionAt`); shift-click extends (`activated`); Meta+a selects
  all.
- **Every one of them needs the text to take typing** (`isTextEntryField`: `isEditable`, and no view-mode content
  around it). A read-only code text (a class's `constructor`, a member of a holder no Save edits) takes no
  selection by any gesture. That is a limit this plan inherits and files (§9.2).

### 1.5 The find, and what of it is reused

`src/meta-tools/InspectorBrowserWdgt.coffee`, under `#: finding`.

- `findByNamePopout` opens the one-line prompt; its OK calls **`findByName(text)`**, the one PUBLIC seat of every
  find. It returns at once unless `@_offersFind()` (a first step that lists names: true of the code browser).
- `findByName` matches (`_whatANameFinds`) and answers: ONE thing, it walks (`_walkToWhatWasFound`); several, a menu
  by the hand (`_popUpWhatWasFound`, rows pressing `findChosen`, which calls `findByName` with the row's words); more
  than `MOST_FOUND_LISTED` (40), a bubble; none, a bubble.
- In the code browser `_foundAmongClasses(name, packages)` reads ONE word, or `Class.member` (also `Class member`,
  `Class>>member`). **Two words walk to that member of that class**: the members of every class the first word
  names (`_entriesNamed`: the exact name, the one of its own case where two cases stand), that the second names, as
  the class's list of every member shows with Inherited on. This plan drives the walk through exactly that form.
- `_classesIn(packages)` lists `{className, packageName}` for every class of the packages, a lazy part's not yet
  loaded included (the build's manifest names them). It is an instance method that reads no instance state; its callers are `_foundAmongClasses` and
  `standOnTheCategory` (the paint-app arc's walk to a class's category).
- `_membersNamed(word, classes, opts)` (class side) lists `{className, packageName, memberName}` over the classes
  the page DEFINES, through `MemberListWdgt.namesAFreshListShows klass.prototype, inherited: !opts.ownOnly`, then
  names them through `_entriesNamed`.
- `_wordsOfWhatWasFound(found)` (class side) answers `"Class"`, `"member"` or `"Class.member"`.
- `_walkToWhatWasFound` awaits the class's part first (`whenPartsAreIn`), so a class in a lazy part not loaded yet
  is walked to once it is in.
- **Class-side members are not listed by the inspector at all** (`ClassMemberRef` reads
  `nonStaticPropertiesSources`; `MemberListWdgt` carries a TODO for statics). The find cannot find `DrawingTool.of`.

### 1.6 The doors from core into the lazy `meta-tools` part

The inspector is a LAZY part: on `index.html` its classes are undefined until asked for. Core reaches it through
three doors of one shape (`Widget.spawnInspector`, whose comment states the law whole; `Widget.createConsole`;
`MenusHelper.openCodeBrowser`, whose body is `openCodeBrowserAt` asked for no class):

```coffee
  openCodeBrowserAt: (className, categoryName) ->
    return unless world.parts.isAvailable "meta-tools"
    world.parts.whenAllLoaded ["meta-tools"], ->
      openTheBrowser = ->
        browser = InspectorBrowserWdgt.openInAWindowOn new PackagesRef()
        browser.standOnTheCategory className, categoryName  if className?
        return
      if reflectiveLayerIsLoaded() then openTheBrowser() else ensureReflectiveLayerLoaded().then openTheBrowser
    return
```

The rules: ask at the PART level (`isAvailable`: a `lean` build ships none), never `if InspectorBrowserWdgt?`; name
the part's classes ONLY on lines indented under `whenAllLoaded [...]` (`buildSystem/check-part-edges.js` reads those
lines as guarded, one line at a time, so a closure built above the await reads as unguarded); keep the
already-loaded case synchronous; and a door that acts for a widget checks `return if <widget>.destroyed` inside the
callback (the door-callback law, `PartsRegistry`'s header).

`InspectorBrowserWdgt.openInAWindowOn(subject, opts)` opens a browser in a window; with `opts.beside` (a widget) it
lands beside the window holding that widget (`_landingBeside`), else by the hand. It answers the browser.

### 1.7 A menu row's dispatch, and a finger

- A row is dispatched `@target[@action].call @target, @, @subjectOfAction, @argumentToAction1, @argumentToAction2`
  (`src/ButtonWdgt.coffee`): slot 1 the row, slot 2 the menu's `target`, slots 3 and 4 `arg1`/`arg2`.
  `buildSystem/check-menu-actions.js` requires the action to be a string, a `@`-targeted one to resolve, and a
  parameter that is only skipped to be NAMED so (`ignored`, `ignored2`).
- A finger's press-and-hold is the context gesture's second trigger: it dispatches the pressed widget's
  `contextMenuRequested`, the very verb a right-click's release dispatches
  (`ActivePointerWdgt._advancePressAndHoldRecognition`), so every menu a right-click opens, a hold opens.
- A finger's tap on a text inside a scrolling pane is still the text's click (`StringWdgt.pressBegan`'s comment; a
  finger's DRAG there scrolls the pane, pinned by `SystemTest_macroFingerSwipeOverSelectableTextScrolls`), and
  double and triple clicks are folded by the hand for every pointer (`processDoubleClick`). **So by reading, a
  finger's double tap selects a word and its hold then opens the menu on it. This was not run** (UT measures it).
  A finger's tap that starts an edit summons the virtual keyboard
  (`SystemTest_macroFingerTapEditSummonsVirtualKeyboard`).
- `docs/architecture/input-and-gestures.md` is the reference for all of this.

### 1.8 Measured on 2026-12-03 (read-only probe; counts from source text)

- Code browser, Find… `dot`: `_whatANameFinds` answered one entry, `{className: "CanvasGlassTopWdgt", packageName:
  "authoring", memberName: "dot"}`, and the browser walked to `packages › authoring › CanvasGlassTopWdgt › paint
  verbs › dot`, its body showing `(at, ink, size) -> @segment at, at, ink, size`.
- The pencil tool's own browser ("Edit code"): steps `pencil tool`, then `strokeBegan`; it offers Find…; `dot`
  there answers the bubble `no member of\nPencil tool begins\n"dot"`.
- Over 603 class files (src and the harness sources), by a regex over class-level member lines: 4,464 declared
  member names; **3,845 (86%) are declared by exactly one class**, 611 by 2 to 40, and **8 by more than 40**:
  `constructor` (205), `createAppearance` (141), `colloquialName` (83), `preferredSize` (79), `paintFunction` (60),
  `toolTipMessage` (47), `specificationSize` (45), `_paintSizeAware` (44).
- No declared member name equals a class name in the SAME case; 23 do with case set aside (`color`/`Color`,
  `widget`/`Widget`, `rectangle`/`Rectangle`, `appearance`/`Appearance`, …).

---

## 2. Why it is shaped this way

- A text's rows live on the text, and act on what is selected at the click, because the menu of a text area IS its
  text's (§1.2); the run rows moved there when an overriding "evaluation menu" was deleted
  (`SystemTest_macroTextRunRowsReflectSelection`'s provenance).
- The find lives on a browser instance because it walks THAT browser's sequence. Its matching is prefix-based and
  case-blind because its input is typed.
- Member actions are kept off `Widget` on purpose: a public member on every widget shows in every inspector list
  and moves reference pictures (`MenusHelper`'s header; the comment at "Test menu" in
  `Widget.buildBaseWidgetClassContextMenu`). Hence `MenusHelper` as the home of the doors.
- The inspector is lazy so that production's first load does not pay for it; hence the door shape of §1.6.

## 3. The argument

- **One row, in the one menu a code text has, beside the three rows that already act on a selection.** A person
  who knows "Run selection" finds it.
- **By name, among all classes.** It serves every code text with one rule and needs nothing declared per tool.
  86% of names give a direct walk; the rest give the list of classes that declare the name, which is the true
  answer to "where is `width`?" when the text does not say whose.
- **Exact and by case**, because the input is a name that is already whole (§0.3, 2).
- **No new walk.** The class side works out WHICH `Class.member` is meant, then asks a fresh code browser's
  `findByName` for those words: the path a typed `Class.member` takes today, tested by
  `SystemTest_macroInspectorFindsByName`.
- **Nothing opens unless there is somewhere to go** (D3's one exception): matching runs before any window.

---

## 4. The design

### 4.1 Reading a name

One statement, in core, used by the text (to decide whether to offer the row) and by the find (to split it):

```coffee
  # (class side of TextWdgt)
  @_NAME_IN_CODE: /^(@?)([A-Za-z_$][\w$]*)$|^([A-Za-z_$][\w$]*)\.([A-Za-z_$][\w$]*)$/

  @nameReadInCode: (text) ->
    match = TextWdgt._NAME_IN_CODE.exec text.trim()
    return undefined  unless match?
    if match[2]? then {name: match[2], memberOnly: match[1] is "@"} else {className: match[3], name: match[4]}
```

Checked by running the expression: `dot` → `{name: "dot", memberOnly: false}`; `@dot` → `{name: "dot", memberOnly:
true}`; `Point.add` → `{className: "Point", name: "add"}`; `@dot pos`, `@ink()`, `a.b.c`, `9lives` and the empty
string → undefined. The `Class.member` form exists for the match menu's rows (§4.3); a person may select it too.

### 4.2 Matching (class side of `InspectorBrowserWdgt`, exact, by case)

- `{className, name}`: the members named exactly `name` of the class named exactly `className`, as its list of every
  member shows with Inherited on. At most one.
- `{name}` without `@`: the CLASS named exactly `name`, if there is one, and nothing else; otherwise as below. So a
  match menu never mixes a class with members, and a row's words read again find exactly that row.
- `{name}` with `@`, or no such class: the members named exactly `name` that a class DECLARES (each class's own),
  over every class the page defines.

```coffee
  @_whatCodeNames: (reading) ->
    classes = InspectorBrowserWdgt._classesIn world.parts.partNames()
    if reading.className?
      ofTheClass = (each for each in classes when each.className is reading.className)
      return (each for each in InspectorBrowserWdgt._membersOf(ofTheClass) when each.memberName is reading.name)
    unless reading.memberOnly
      named = (each for each in classes when each.className is reading.name)
      return named  if named.length > 0
    (each for each in InspectorBrowserWdgt._membersOf(classes, ownOnly: true) when each.memberName is reading.name)
```

Two small refactors make that possible, neither changing behaviour:

- `_classesIn` becomes class-side (`@_classesIn`); its one instance caller, in `_foundAmongClasses`, calls
  `InspectorBrowserWdgt._classesIn packages`.
- the list `_membersNamed` builds before it names is extracted as `@_membersOf: (classes, opts = {})`, and
  `_membersNamed` becomes `InspectorBrowserWdgt._entriesNamed word, InspectorBrowserWdgt._membersOf(classes, opts),
  "memberName"`.

### 4.3 Answering

```coffee
  @findInCode: (text, asker) ->
    reading = TextWdgt.nameReadInCode text
    return  unless reading?
    found = InspectorBrowserWdgt._whatCodeNames reading
    if found.length is 1
      browser = InspectorBrowserWdgt.openInAWindowOn new PackagesRef(), beside: asker
      browser.findByName InspectorBrowserWdgt._wordsOfWhatWasFound found[0]
    else if found.length > InspectorBrowserWdgt.MOST_FOUND_LISTED
      browser = InspectorBrowserWdgt.openInAWindowOn new PackagesRef(), beside: asker
      browser.inform InspectorBrowserWdgt._wordsOfTooManyInCode found.length, reading.name
    else if found.length > 1
      menu = new MenuWdgt asker, target: asker, title: "Which class?"
      for each in found
        words = InspectorBrowserWdgt._wordsOfWhatWasFound each
        menu.addMenuItem words, menusHelper, "findInCodeChosen", arg1: words
      menu.popUpAtHand()
    else
      asker.inform 'no class or member\nis named "' + text.trim() + '"'
    return
```

- `asker` is the widget the find was asked from: where the window lands beside, who says a bubble, and whose death
  cancels the door.
- ONE found: `findByName` is handed `"Class"` or `"Class.member"`, which the typed find reads as §1.5 says and walks
  to, awaiting a lazy part where it must.
- SEVERAL: the title and the rows follow `_popUpWhatWasFound` ("Which class?" where the rows name members of several
  classes; rows are data, never re-cased). A row pressed re-enters the same door with its words (§4.5), which then
  find exactly one.
- TOO MANY (D3): the code browser opens beside, and says, in ONE place so a ruling changes one line:

  ```coffee
  @_wordsOfTooManyInCode: (count, name) ->
    count + ' classes declare\n"' + name + '": type its\nclass too in Find…,\nas Class.' + name
  ```
- NONE: the bubble quotes what was selected, as data.

All four sketches above were compile-checked with the repo's CoffeeScript 2.7.0 as plain classes; they have not run
in a page.

### 4.4 The text's side (core, `TextWdgt`)

```coffee
  # THE NAME MY SELECTION READS AS, where I can find it in code: ...
  _nameToFindInCode: ->
    return undefined  unless world.parts.isAvailable("meta-tools") and @_codeAreaIStandIn()?
    selected = @selection().trim()
    selected  if TextWdgt.nameReadInCode(selected)?

  findSelectionInCode: ->
    name = @_nameToFindInCode()
    if name? then menusHelper.findInCode name, @ else @inform "select one name\nto find it in code"

  _addFindInCodeMenuEntry: (menu) ->
    menu.addMenuItem "Find in code", @, "findSelectionInCode", toolTip: "open a code browser\non what this name names"
```

- **The seam is shared with the "Code in colours" arc** (`docs/archive/code-in-colours-plan.md`), which landed first:
  `CodeAreaWdgt.holdsCode` (a capability query asked through `?()`, never a type test:
  `docs/architecture/widget-authoring-guidelines.md`, "type tests vs capability queries") and the climb that asks it,
  `TextWdgt._codeAreaIStandIn`, exist, so this plan writes no climb of its own. The text box is "code" by that one
  question; whether it draws in code's looks (`showsCoffeeScript`) is the other arc's and is not asked here, so the
  error log and a class comment's editor offer the row too (D2).
- **Developer mode**: in `TextWdgt._addTextMenuEntries`, BEFORE the `return unless @_codeReceiver()?` line, in a
  group of its own:

  ```coffee
      if @_nameToFindInCode()?
        menu.addLine()
        @_addFindInCodeMenuEntry menu
  ```
- **User mode**: the seat of §1.3, on `TextWdgt`:

  ```coffee
  _userModeMenuTitle: ->
    "code"  if @_nameToFindInCode()?

  _addUserModeMenuEntries: (menu) ->
    @_addFindInCodeMenuEntry menu
  ```

  So a right-click or a hold on a code text with one name selected opens a menu titled CODE holding the one row,
  and with nothing to find the climb goes on to the desktop's menu exactly as today.
- The action reads the selection at the click, as the run rows do; a pinned menu clicked after the selection
  changed says so instead of finding something stale.
- A `lean` build ships no `meta-tools`: `isAvailable` is false, so no row is ever offered there.

### 4.5 The door (core, `MenusHelper`)

```coffee
  findInCode: (text, asker) ->
    return unless world.parts.isAvailable "meta-tools"
    world.parts.whenAllLoaded ["meta-tools"], ->
      findIt = ->
        return if asker.destroyed
        InspectorBrowserWdgt.findInCode text, asker
        return
      if reflectiveLayerIsLoaded() then findIt() else ensureReflectiveLayerLoaded().then findIt
    return

  # a row of the menu a find in code opens, pressed: slot 2 is the widget the find was asked from
  # (the menu's target), slot 3 the row's words
  findInCodeChosen: (ignored, asker, words) ->
    @findInCode words, asker
```

The FOURTH door of §1.6, under the same law. `MenusHelper`'s header (its list of the actions that SHIP) and
`openCodeBrowser`'s comment ("The THIRD door") are brought up to date in the same edit.
`InspectorBrowserWdgt.findChosen` is the precedent for a one-line menu forwarder of this shape.

### 4.6 What is deliberately NOT built

No word-under-the-pointer reading (§8.2), no preference for the code's own class (§9.3), no reuse of an open code
browser: each find opens its own window, as "Open in a new inspector" does.

### 4.7 The members this adds (for the inspector-list prediction, §6.1)

`TextWdgt`: `findSelectionInCode` (public), `_nameToFindInCode`, `_addFindInCodeMenuEntry`, `_userModeMenuTitle`,
`_addUserModeMenuEntries`; class side `nameReadInCode`, `_NAME_IN_CODE`. `MenusHelper`: `findInCode`,
`findInCodeChosen`. `InspectorBrowserWdgt` class side: `findInCode`, `_whatCodeNames`, `_membersOf`,
`_wordsOfTooManyInCode`, and `_classesIn` moved to the class side (its two instance callers follow).

Every new method goes under a `#:` category of its class (`docs/architecture/method-categories.md`; the gate is
`buildSystem/check-method-categories.js`): the text's under `#: menus` and a `#: finding in code` of its own, the
browser's under its `#: finding`.

### 4.8 The words (each in ONE place)

| Where | Words |
|---|---|
| the row | `Find in code` |
| its tooltip | `open a code browser\non what this name names` |
| the user-mode menu's title | `code` (shown `CODE`) |
| the match menu's title | `Which class?` |
| nothing found | `no class or member\nis named "<selection>"` |
| too many | `<N> classes declare\n"<name>": type its\nclass too in Find…,\nas Class.<name>` |
| a pinned row, nothing to find by then | `select one name\nto find it in code` |

Line breaks are placed by hand, as every bubble's are. Look at each bubble's picture; move a break that reads badly.

### 4.9 If D1 is ruled the other way ("Find in code…", always present, a prompt)

`_nameToFindInCode` no longer gates the row, only what the prompt opens holding. The row is added whenever
`_standsInACodeArea()` and the part ships; its action opens `@prompt "find in code:", @, "findInCodeTyped",
defaultContents: (selection read as a name, else "")`; `findInCodeTyped: (text)` hands a text that reads as a name
to `menusHelper.findInCode`, and says `select one name…`'s twin for one that does not. The user-mode title is
answered whenever the row is, so EVERY right-click on a code text in user mode opens the CODE menu and stops
climbing to the desktop's: a change to user mode worth showing the owner in pictures before it lands. §4.2, §4.3
and §4.5 are unchanged.

---

## 5. Units

### U0. Preflight (no source edit)

1. `fg status`. The tree is free, both repos clean or holding only what the owner says is theirs.
2. **Move this file** (done 2026-12-06): from `Fizzygum-tests/.scratch/find-in-code/PLAN.md`, where it was
   authored, to `Fizzygum/docs/plans/find-in-code-plan.md`, its STATUS restamped with the commits it executes from,
   and a section in `docs/BACKLOG.md` headed by the plan.
3. **Re-verify §1.** Grep each quoted symbol. The ones that carry the design: `_addTextMenuEntries`,
   `_codeReceiver`, `takesOverAndMergesChildrensMenus`, `_userModeMenuTitle`, `_addUserModeMenuEntries`,
   `doubleActivated`, `wordAround`, `findByName`, `_foundAmongClasses`, `_classesIn`, `_membersNamed`,
   `_wordsOfWhatWasFound`, `MOST_FOUND_LISTED`, `openInAWindowOn`, `openCodeBrowser`, `whenAllLoaded`,
   `subjectOfAction`. If one moved or changed meaning, re-read its method and correct the plan before going on.
   The paint-app loop will have landed more units: read `git log` of both repos since the commits above.
4. Confirm the two reads this plan rests on and did not run: a row's slot 2 is its menu's `target`
   (`CommandPanelWdgt`: `subject: @target`), and `findByName "Class.member"` walks (the existing test's section on
   two words).
5. **Baseline**: `fg presuite > /tmp/fg-presuite-run.log 2>&1` in the background; it must be green before anything
   is changed. A red baseline is reported, not worked around.
6. **The stand-in run** (predict before editing). Write a prelude under `Fizzygum-tests/.scratch/find-in-code/`
   that, once the classes exist, puts every member of §4.7 on its prototype or class with the bodies of §4
   (plain JavaScript; an existing `scripts/audit-preludes/*-prelude.js` shows how a prelude waits for the world),
   and run the suite under it: `node scripts/run-all-headless.js --prelude=/abs/path/standin.js`, then again with
   `--pointer=finger`. The tests that fail are the predicted set. Expect, and look for: inspector member lists that
   show a text's or a code area's members (§6.1), and any picture of a code text's menu taken with exactly one name
   selected (the row would appear in it). Write the list into the plan's ledger section. A failure the list does
   not explain is investigated before U1.

### U1. The source (one build: nothing of it can land alone)

A method no one calls fails the dead-method gate, so the find, its door and its row land together.

1. `src/basic-widgets/TextWdgt.coffee`: §4.1 and §4.4.
2. `src/CodeAreaWdgt.coffee`: nothing (`holdsCode` landed with the code-in-colours arc).
3. `src/basic-widgets/menu-system/MenusHelper.coffee`: §4.5, and the two comments.
4. `src/meta-tools/InspectorBrowserWdgt.coffee`: §4.2 and §4.3; add to its header's FIND paragraph that a find can
   be asked from a code text, in the present tense.
5. Build: `fg build` (or `cd Fizzygum && ./build_and_smoke.sh`). Gates likely to speak, and the right answer:
   - **part edges** (`check-part-edges.js`): a meta-tools class named in core outside the await. Fix the door's
     indentation; never add an `if X?` guard.
   - **menu actions** (`check-menu-actions.js`): an unread slot must be named `ignored…`.
   - **call arguments** (`check-call-arguments.js`): no `undefined` passed to reach a later parameter.
   - **method categories**: a method under no `#:` marker in a marked class.
   - **call separation** `[U]`: a public method only ever self-called must be `_`-tier. `findSelectionInCode` is
     reached by a menu's string, which the gate reads; if it disagrees, read its header before renaming anything.
   - **thin wraps**, **cognitive complexity**, **comment** stinks: meet the convention, or take the marker with a
     true reason.
6. By hand, on the built `worldWithSystemTestHarness.html`, before any test is written: open a script window, type
   `Point`, double-click it, open the menu, choose Find in code. A code browser on `Point` stands beside. Then the
   same on the pencil's `strokeBegan` (a Draw window's toolbar, the pencil's menu, "Edit code") with the first verb
   its recipe names. Then `fg presuite`, compared with U0's prediction.

### U2. The tests

Use the `/author-macro-test` skill of `Fizzygum-tests`. Model the conventions on
`SystemTest_macroInspectorFindsByName` (every expected value derived from the listing the find searches and written
before any run; the words each said once at the top; classes this work leaves alone) and on
`SystemTest_macroTextRunRowsReflectSelection` (a selection made by gesture; rows read by label and target).
Toolkit verbs that exist: `@doubleClickOnTextSlot_InputEvents text, slot`, `@clickOnTextSlot_InputEvents`,
`@openMenuOf_InputEvents`, `@getMostRecentlyOpenedMenu`, `@moveToItemOfMenuAndClick_InputEvents`,
`bringMenuRowIntoView_InputEvents_Macro`, `bringUpCodeBrowser_InputEvents_Macro`,
`takeScreenshot_InputEvents_Macro`. Neither test may declare `pointerKinds`: both must replay under a finger.

**Test A, `SystemTest_macroFindInCodeFromASelectedName`** (developer mode). Fixture: a script window whose text the
test sets, holding names chosen from the listing at run time: a class's name; a member exactly one class declares; a
member 2 to 40 declare; a member more than 40 declare (`createAppearance`); a name nothing has; the first three
again inside an expression. Assert, each by what the page holds and then one picture per answer:

1. with nothing selected, and with a whole expression selected, the menu has NO "Find in code" row;
2. a class's name double-clicked: the row is there; pressed, ONE new window opens, a code browser whose trail ends
   at that class, standing beside the script's window and not over it;
3. the single-class member: the trail ends `…|<class>|<category>|<member>` and the body shows that member;
4. the several-class member: a menu titled "Which class?" whose rows are exactly `Class.member` for the declaring
   classes, in the listing's order; one pressed opens a browser on THAT class's member;
5. `createAppearance`: a browser opens and its bubble reads the too-many words with the derived count;
6. the name nothing has: the bubble's words, and no window;
7. **exactness**: a member name that is a class name in another case (`color`) finds members, never the class
   `Color`; and a prefix of a real name (`popUpAt`) finds nothing;
8. `@name` selected whole (by shift-click from the slot before `@`): members only.

**Test B, `SystemTest_macroFindInCodeInUserModeAndWithNoReceiver`**. (a) User mode (flip it as
`menu-click-sweep-headless.js`'s "Edit code" section does, restore it in a `finally`): a name selected in the script,
the gesture on the text opens a menu titled CODE with the ONE row, which finds; with nothing selected the same
gesture opens the desktop's menu. (b) A member editor with no code receiver, the owner's original case: the person's
pencil tool opened on its first member as `SystemTest_macroEditCodeRowOpensTheToolsFirstMember` opens it; READ the
then-current stock recipe (`DrawingTool.stockRecipes`) for its first verb, double-click that word; the menu offers
"Find in code" and NO run rows; pressed, the browser stands on that verb of `CanvasGlassTopWdgt`.

**For each rule a test asserts, one plant that breaks exactly that rule** (a prelude file under
`.scratch/find-in-code/plants/`, run with `node scripts/run-macro-test-headless.js SystemTest_<name>
--prelude=/abs/plant.js`): the row offered for any selection; matching with case set aside; matching by prefix; the
window opened by the hand instead of beside; the user-mode title answered always; the row gated on a code receiver.
Each plant must make its own assertion fail and no other. A rule no plant fails is not yet tested. Re-run every
plant on the FINAL build.

Then, per test: the follower proof on both pointers
(`node scripts/run-sequence-headless.js SystemTest_<new> SystemTest_macroAnalogClockInspectEdit`, zero
`WORLD_INVENTORY_` lines; every window, menu and bubble the test opens is destroyed in its `finally`), and the mouse
references (`node scripts/capture-macro-test-references.js <name> --dprs=1,2`). The finger references wait for UT.

### UT. A finger can find a name (conditional; a separate item by the owner's word)

**The question this unit answers first, by measuring: does a touch-friendly way to select a name exist?**

1. Run both new tests under a finger: `node scripts/run-macro-test-headless.js SystemTest_<name> --pointer=finger`,
   dpr 1 then `--dpr=2`. Under a finger the same macro's clicks are taps and its menu gesture is a hold.
2. **If they pass** (every assertion; only the pictures unmatched, there being no finger references yet): a finger's
   double tap selects the word and its hold reaches the row. The selection tool exists for what this feature needs.
   LOOK at the pictures (the virtual keyboard will be in them: check that it does not cover the row or the word),
   capture the finger references (`capture-macro-test-references.js <name> --pointer=finger --dprs=1,2`), and the
   unit is done.
3. **If a touch-friendly selection tool has been built by another arc by then**, use it in the tests' finger path
   in place of the double tap, and the unit is again only its references.
4. **If they fail, build what is missing, and only that.** Find which link broke, by asserting each in a scratch
   probe: (i) after the second tap, `text.selection()` is the word (else: `ActivePointerWdgt.processDoubleClick` did
   not reach `StringWdgt.doubleActivated`, or the first tap opened no caret: read `StringWdgt.activated` and
   `edit`); (ii) after the hold, the selection still stands (else: something in `openContextMenuAtPointer`, most
   likely `stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere`, ended the edit; a hold on the edited text itself
   must not); (iii) the menu that opened holds the row (developer mode: the hierarchy menu first; user mode: the
   CODE menu); (iv) the row's press finds. Fix the cause in the text or the hand, as a rule that holds for every
   text and not for code alone, with a test of its own under `--pointer=finger`, its plant, and
   `docs/architecture/input-and-gestures.md` updated in the present tense. The finger inner loop is
   `node scripts/run-all-headless.js --pointer=finger`; the full leg is `fg finger`.
5. The 44 rule (`docs/architecture/visual-design-system.md` §4.2) is the menu's to meet, and menus already meet it
   under a finger (`SystemTest_macroFingerHoldOpensTitledContextMenu`); this unit adds no control of its own.

What this unit does NOT build, unless D4 is ruled otherwise: a finger's range selection, and selection that does not
summon the keyboard. Both are filed (§9.1).

### U3. The rigs

1. **`Fizzygum-tests/scripts/menu-click-sweep-headless.js`**. The new row appears only on a code text with one name
   selected, which no existing root has, so nothing would dispatch it. Add a section beside the "Edit code" one: a
   script window with a class's name selected; in developer mode the text area's menu must hold a row
   `Find in code` → `findSelectionInCode` and its dispatch must not throw; in user mode the text builds exactly
   `['code', [['Find in code', 'findSelectionInCode', …]]]`; and a find of a several-class name opens the match
   menu, every row of which is fired (rows of data: the existing Find… section's handling,
   `SENTENCE_CASE_EXCEPTIONS`). Restore `isDevMode` as the other sections do. Its header's counts and floors move:
   update them from a real run, and read "That number is BREADTH, not a ratchet" in `Fizzygum-tests/CLAUDE.md`
   first. If the section adds a rule, the rig's self-test (`menu-click-sweep-selftest-headless.js`) must plant it
   (`Fizzygum/buildSystem/run-selftests.js` refuses a rule with no proof); prefer the rules that exist.
2. **`Fizzygum-tests/scripts/parts-lazy-load-headless.js`** (laziness shows only on `index.html`, which the suite
   never drives). After its code-browser checks, on a fresh page where `meta-tools` is NOT loaded: a script window
   (`ScriptWdgt` is core), a class's name selected, the row offered (the part ships) and pressed; the part loads
   and a code browser stands on the class. One new rule (say `FIND_IN_CODE_LOADS_THE_TOOL`), planted in
   `parts-lazy-load-selftest-headless.js` the way its `FIND_WALKS_TO_A_LAZY_CLASS` is.
3. `fg menusweep`, then `cd Fizzygum-tests && node scripts/parts-lazy-load-headless.js` and
   `node scripts/parts-lazy-load-selftest-headless.js` (the parts rigs are a gauntlet leg with no `fg` verb of
   their own); the whole `selftests` leg rides the gauntlet in U4.

### U4. Docs, pictures, close

1. Docs, present tense: the headers of the four source files; `Fizzygum-tests/CLAUDE.md`'s menusweep and parts
   lines, one clause each (it has a byte ceiling: `check-doc-narration`); `docs/architecture/input-and-gestures.md`
   only if UT changed behaviour; the limits of §9 as `docs/BACKLOG.md` lines under this plan's section.
2. **A review page for the owner, BEFORE the last gauntlet**: a LOCAL html file under
   `Fizzygum-tests/.scratch/find-in-code/review/` holding the new tests' pictures under both pointers (the row in
   the developer menu, the CODE menu, the browser beside, the match menu, each bubble), opened for them. Not a
   hosted page. Wait for their look; words and breaks are theirs to rule.
3. `fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in the background. All legs green; a "load-flake" warning is
   reported as one.
4. Use the `close-arc` skill: the end-of-arc review, the plan `git mv`'d to `docs/archive/` with its status stamp
   and its `archive/INDEX.md` line, the commit messages proposed, and the wait for the owner's word.

---

## 6. Central risks and predicted side effects

1. **Inspector member lists move.** §4.7 adds members to `TextWdgt`, `CodeAreaWdgt` and `MenusHelper`. Any test
   that pictures a member list of an instance of those (with Inherited on, for a subclass) shows new rows, or the
   same rows scrolled. This is the benign class the owner has ruled on (byte-identity is not sacred for an
   inspector list): expect it, name the tests from U0.6's run, look at each, and recapture ONCE at the end
   (`fg recapture --auto`, build first; then `--pointer=finger`). `scripts/derive-inspector-churn-set.js --check`
   says whether the churn set must be re-derived. Nothing is added to `Widget`, on purpose.
2. **A menu's picture gains a row** only where a code text has exactly one name selected as its menu is pictured.
   By reading, the existing tests select whole expressions (Meta+a). U0.6 measures it.
3. **User mode changes for one case**: a hold or right-click on a code text with a name selected now stops at the
   text. With nothing to find, the climb is untouched; Test B asserts both.
4. **The lazy door** is invisible to the suite (every part is eager on its pages). The part-edge gate holds its
   shape statically; U3.2 runs it on `index.html`.
5. **`findByName`'s meaning is this plan's dependency.** If a later arc changes how two words are read, the walk
   breaks; Test A's assertions 3 and 4 are what would say so.
6. **Names the paint-app loop may rename.** Test B reads the stock recipe at run time for that reason; Test A uses
   no paint name.
7. **The reflective layer on a `sources: "lazy"` tree** is awaited by the door, as `openCodeBrowser` awaits it; the
   production smoke (`fg homepage`) is the check that the door breaks nothing there.

## 7. Verification protocol

| When | Command | Passes when |
|---|---|---|
| before any edit | `fg presuite` | green (the baseline) |
| U0.6 | `run-all-headless.js --prelude=…standin.js`, both pointers | the failing set is written down and explained |
| after each source edit | `fg build`, then `fg presuite` | green but for the predicted set |
| each new test | `run-macro-test-headless.js <name>` at dpr 1 and 2, mouse and finger; `--browser=webkit` once | TEST PASSED |
| each rule | the same with `--prelude=<its plant>` | THAT assertion fails, and only it |
| each new test | `run-sequence-headless.js <new> <any>` on both pointers | no `WORLD_INVENTORY_` line |
| U3 | `fg menusweep`; `node scripts/parts-lazy-load-headless.js` and its `-selftest-headless.js` twin | green, the new section and rule reported |
| production tree | `fg homepage` | green |
| the commit point | `fg gauntlet` | every leg green |

Long runs go in the background with a log; never pipe a gating `fg` call through `tail` or `grep`.

## 8. Rejected alternatives (do not re-attempt blind)

1. **Hand the selection to the typed find as it is.** `@dot` matches nothing (the grammar splits on space, `.` and
   `>>`); `color` lands on the class `Color` (exact class first, case set aside); `pos` lists every member that
   begins so. The typed find's semantics are right for typing and wrong for a whole name (§0.3, 2).
2. **Read the word under the pointer, no selection needed.** The context gesture carries its point
   (`contextMenuRequested(pos)`), but the menu is built later with no point (`buildContextMenu()`), and in developer
   mode usually by a row of the hierarchy menu, when the pointer is on that menu. It would need the gesture's point
   kept by the hand across menus. A double click or a double tap already selects the word, and the highlight shows
   what will be found.
3. **A "Verbs" toggle on a paint tool's inspector.** Serves the seven paint verbs and nothing else; the owner chose
   the general mechanism (2026-12-03).
4. **Resolve `@name` through the receiver's class.** It needs every holder to declare what its members' `@` is (a
   paint tool's is another object), and gains precision only for the 14% of names several classes declare. Filed as
   a refinement (§9.3), not a prerequisite.
5. **Put the action on `Widget`, or the row in the base menu.** A public member on every widget moves every
   inspector list, and the row means nothing outside code.
6. **Gate the row on a code receiver, where the run rows are.** A paint tool's recipe has none, and it is the case
   this plan began with; a label on the desktop has one (§1.2).
7. **Search the browser the text stands in.** Its find covers its first step's subject alone.
8. **Open the code browser first and match inside it.** A window would stand open to say "nothing found".

## 9. Limits, each to be filed as a `docs/BACKLOG.md` line under this plan when it closes

1. **A finger selects a word, not a range, and summons the keyboard to do it.** A design that fits the touch
   grammar as it stands: the hold already makes the rest of a finger's stroke mean what a mouse's would
   (`_pressArmedForMouseSemantics`, ruling I2), and a mouse's drag on a text selects; so "hold, then slide" would
   select from the hold's point if the text armed its selection when the stroke arms, instead of only at the press
   (`StringWdgt.pressBegan` passes an unarmed finger's press on; `_stepSelectionAt` then finds no selection begun
   and disarms). It touches every text and the hold's menu (which a slide already puts away), so it is its own arc,
   with the owner's ruling on the gesture.
2. **Read-only code takes no selection**, so nothing in it can be found (or copied): `constructor`, and a member of
   a holder no Save edits. Selecting is tied to editing (§1.4).
3. **Among several classes the code's own is not preferred.** `@width` selected in a `RectangleWdgt` method offers
   the five classes that declare `width`. The typed find has the rule (the class its browser stands on); a text
   would have to learn its code's class from its place.
4. **Class-side members cannot be found**, because no list shows them (§1.5): `of` in `DrawingTool.of` finds
   nothing.
5. **Each find opens a new window.**

## 10. References

- `Fizzygum/docs/architecture/`: `input-and-gestures.md` (the touch grammar, the context gesture),
  `method-categories.md`, `lint-and-static-checks.md` (every gate, its blind spot, §3b on answering a finding),
  `build-and-packaging.md` (lazy parts), `widget-authoring-guidelines.md`, `visual-design-system.md` §4.2.
- `Fizzygum/docs/plans/inspector-browser-plan.md` (the browser, the find, "Open in a new inspector"),
  `Fizzygum/docs/plans/paint-app-plan.md` (tools as recipes).
- Tests to read before writing any: `SystemTest_macroInspectorFindsByName`,
  `SystemTest_macroTextRunRowsReflectSelection`, `SystemTest_macroInspectorCodePaneRunsAgainstItsSubject`,
  `SystemTest_macroEditCodeRowOpensTheToolsFirstMember`, `SystemTest_macroInspectorOpensAThingInANewInspector`,
  `SystemTest_macroFingerHoldOpensTitledContextMenu`, `SystemTest_macroFingerTapEditSummonsVirtualKeyboard`.
- `Fizzygum-tests/DETERMINISM.md` before touching input or the hand (UT.4).
- Skills in `Fizzygum-all/.claude/skills/`: `execute-plan-tier`, `author-macro-test` (in `Fizzygum-tests`),
  `monitor-long-op`, `close-arc`.

## 11. Ledger (the execution's record)

- **U0, 2026-12-06.** The tree free (Fizzygum `ec14b3b2`, Fizzygum-tests `e63e0b3b5d`, every verdict at rest). The
  plan moved here. §1 re-read: every symbol of U0.3 stands with the meaning quoted, but for what the two arcs that
  landed since added (STATUS). U0.4's two reads confirmed: a menu row's slot 2 is its menu's `target`
  (`CommandPanelWdgt`: `subject: @target`), and `findByName "Point.add"` walks (`SystemTest_macroInspectorFindsByName`,
  its sections 13 and 14).
- **U0.5–U0.6, 2026-12-06.** Baseline `fg presuite` green. The stand-in (`.scratch/find-in-code/standin.js`: every
  member of §4 on its prototype or class, `_addTextMenuEntries` rewritten as §4.4 has it), proven live by its
  `console.error` twin failing the first test it met, then run under the whole suite: mouse 574/574, finger
  558/558, dpr 1, ALL PASSED. **The predicted set is EMPTY**: no committed picture shows a member list of
  `TextWdgt`, `MenusHelper` or `InspectorBrowserWdgt`'s class side, nor a code text's menu with one name selected
  (the run-rows tests select an expression or nothing). So U1 moves no picture, and any picture that moves under
  it is a finding.
- **U1, 2026-12-06.** The source as §4 drafts it, with two answers to the build's gates: `_whatCodeNames` scored
  22 against the complexity ceiling of 15 with its filters written inline, so the whole-name match is ONE query,
  `@_entriesNamedInCase` (the exact twin of `_entriesNamedExactly`, case kept), and the function reads as four
  calls of it (under the ceiling, no record raised); and a comment of `findSelectionInCode` that said "no
  longer names" (the narration stink) now states the case in the present.
- **U2, 2026-12-06.** Both tests written (`SystemTest_macroFindInCodeFromASelectedName`, 6 pictures;
  `SystemTest_macroFindInCodeInUserModeAndWithNoReceiver`, 3), every assertion green on the first run but one
  premise: four classes DECLARE a member `scale`, so "a beginning of names" is `scaleB` (no class or member of that
  name; the test asserts it). Test B's verb is `dot`, which `CanvasGlassTopWdgt` (authoring) alone declares: the
  browser walks to authoring › CanvasGlassTopWdgt › paint verbs › dot, and, no side of the pencil's inspector having
  room, it cascades over it (`_landingBeside`'s stated rule). Every picture looked at; the two menu pictures rest the
  pointer on the row (its tooltip shown) instead of where the menu's wheel left it. Mouse references captured and
  verified at dpr 1 and 2. Thirteen plants (`.scratch/find-in-code/plants/`, one per rule: the row only on one
  name; a class's name a class; beside; one member walked to; several a menu; more than 40 a bubble; none a bubble;
  whole and in case, twice; "@" members only; the user-mode seat, both ways; the row where no receiver is named),
  each seen failing its own assertion. Followers (`run-sequence-headless.js <A> <B> SystemTest_macroAnalogClockInspectEdit`)
  on both pointers: zero `WORLD_INVENTORY_` lines.
- **UT, 2026-12-06: nothing to build (step 2).** Both tests under `--pointer=finger` pass every assertion; only their
  pictures failed, there being no finger references yet. A finger's double tap selects the word, its hold keeps the
  selection and reaches the row, in both modes. Looked at every finger picture: no keyboard shows, the word and the
  row stand clear; a finger's menu rows are taller (the 44 rule), so the text's long menu scrolls to its row; the
  bubbles and the match menu open where the finger lifted. Finger references captured and verified at dpr 1 and 2
  (one capture lost its page while booting under a load spike and passed on its retry, alone); ten of the 18
  finger pictures are byte-identical to the mouse ones (no pointer in them).
- **U3, 2026-12-06.** `menu-click-sweep-headless.js`: three roots (the script's text in developer mode, the same in
  user mode, the match menu its find opens); `fg menusweep` OK, 122 roots built, 165 prompt OKs (the header's count
  raised from 161: the script text's own "…" rows). `parts-lazy-load-headless.js`: section 8 on a third fresh page,
  rule `FIND_IN_CODE_LOADS_THE_TOOL` — green on the product (the row offered while `meta-tools` is absent, the press
  awaiting it, the browser then on core › Point); its self-test's plant (the door GUARDED on the tool's class where
  it awaits its part) fails that rule alone: SELFTEST PASS, 8 of 8 rules planted.
- **U4.1, 2026-12-06.** Docs: `visual-design-system.md` (the row beside Find…), `paint.md` (a verb in a recipe leads
  to its declaration), `lint-and-static-checks.md` (the three sweep roots), `build-and-packaging.md` (the parts row),
  the tests `CLAUDE.md` (one clause each for menusweep and parts; its byte ceiling raised 66215 → 66390 for them), the
  §9 limits as five BACKLOG lines.
- **The first presuite, 2026-12-06,** stopped at the build: `check-call-arguments` read Test A's local helper
  `findAt_InputEvents_Macro (slot, pressAt)` called as `undefined, <slot>` to find on a range already selected, a
  HOLE (the rule is the conventions doc's R3, and it reads a test's own helpers). Answered by its class: the helper
  that did two things is two, `findSelectionAt_InputEvents_Macro pressAt` and `findAt_InputEvents_Macro slot` (the
  word double-clicked, then the first); Test A passes again on both pointers, its pictures unchanged.
- **U4.3, 2026-12-06.** The presuite green (dpr1 576 tests, paint, fracplane); then ONE `fg gauntlet`, EXIT=0 with a
  load-flake warning, 20 of 20 legs: selftests, paint, settle and refs failed in their wave and passed alone. Each
  parallel failure was a clock, never a rule: two self-tests (`parts-snapshot-load`, `smoke-boot`) hit their 600 s
  alarm with every case they had run ok (this plan's two self-tests passed in the wave); settle and refs hit theirs;
  paint lost a shard that did not start within 90 s and one that did not finish, its 348 audited tests clean.
  Spotlight indexed throughout (15-minute load 25 at the end), and the run took 66m46s for its usual quarter hour.

---

## Start prompt (paste into a fresh session)

```
Execute the plan "Find in code" cold. It is at
Fizzygum-tests/.scratch/find-in-code/PLAN.md (or, once moved, Fizzygum/docs/plans/find-in-code-plan.md).

1. Read Fizzygum-all/CLAUDE.md, Fizzygum/CLAUDE.md, Fizzygum-tests/CLAUDE.md, then the WHOLE plan.
2. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. If any verdict is RUNNING, or either repo is dirty with
   work that is not yours, STOP and ask me whether the tree is free: another session may hold it.
3. The owner ruled on the plan's decisions D1 to D4 on 2026-12-03: the defaults stand, all four.
4. Follow the plan's §0.5 protocol exactly: U0 in full before any source edit (move the plan, re-verify §1's
   anchors against the current tree, a green fg presuite baseline, the stand-in prediction run), then U1, U2, UT,
   U3, U4 in order, each with its gate.
5. Never commit or push without showing me the summary and the message and waiting. Show me the review page of
   U4.2 before the last gauntlet.
6. Give an ETA up front for each long run and a status line about every five minutes while one runs.
```
