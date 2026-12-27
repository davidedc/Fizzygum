# Every stock toolbar cell is a row of the product table

> **ARCHIVED 2026-12-27 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U1 to U3 in one unattended session
> (Opus), by Appendix D's prompt: this plan committed (Fizzygum `e3045b13`), U1 (Fizzygum `71e3428b`, Fizzygum-tests
> `3bf69c8593`), U2 (Fizzygum `56f6937c`, Fizzygum-tests `13a8013a49`), then this close. The living rules are
> `docs/architecture/toolbars.md` §1 (a cell and its lid), §6 (creators) and §8 (writing a tool). What the plan did not
> foresee is under "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(103s) dpr1:PASS(470s) script:PASS(465s) apihold:PASS(451s) dpr2:PASS(543s) webkit:PASS(570s) apps:PASS(172s) parts:PASS(171s) menusweep:PASS(40s) pinsweep:PASS(9s) graph:PASS(22s) selftests:PASS(1765s) paint:PASS(519s) tiernaming:PASS(492s) settle:PASS(955s) capstone:PASS(515s) refs:PASS(294s) revisits:PASS(506s) census:PASS(15s) serialization:PASS(250s) storage:PASS(515s) islandtruth:PASS(542s) vmtruth:PASS(538s) finger:PASS(774s) dpr2-script:PASS(387s) webkit-script:PASS(529s) paint-script:PASS(383s) tiernaming-script:PASS(366s) settle-script:PASS(880s) capstone-script:PASS(414s) revisits-script:PASS(405s) storage-script:PASS(344s) islandtruth-script:PASS(391s) vmtruth-script:PASS(390s) total=3682s (2026-12-27 22:28:22)`

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-27 on Fizzygum `31ef8ea4` and Fizzygum-tests `f69d341392` (the build fresh,
678 SystemTests, the last gauntlet green at 34 of 34 legs). No source, test or gate of the
working trees was changed to write it. What it claims was measured twice: first on today's
build, through probes and page plants of the built pages (`prototype/`), then on the plan's own
edits, applied to a scratch copy of both repositories and taken, unit by unit, through the
build, every static gate, a presuite per unit, each new test on every axis a leg plays, a plant
for every piece, and one gauntlet on the last unit with nothing running beside it (§5,
Appendix A). Those edits are beside this file as patches (`patches/`), with the two new tests
(`new-test/`). Every claim below is marked MEASURED (a run or a probe of this authoring, its log
named), READ (the code, at the line cited) or UNVERIFIED.

**TODAY'S BEHAVIOUR STAYS.** A click on a toolbar cell gives the finished widget (into the
window the toolbar is docked on; from a floating toolbar into the topmost window that takes it,
else beside the toolbar), and a drag out of the cell carries the finished widget. The owner
ruled this on 2026-12-27, after declining the survey's first answer for this item ("pick the
cell, then press on a surface": not discoverable, §10.1), and asked for what unifies WITHIN
today's behaviour. This plan is that.

**THE OWNER RULED ITS FOUR DECISIONS ON 2026-12-27** (§6: D1 to D4), each as recommended: a
stock art cell gives what its row makes (D1); its overflow row is named as its cell is (D2); a
click keeps its own way into a window (D3); the declined plan's folder is deleted (D4, done).
The patches and the start prompt (Appendix D) are those answers, so nothing is asked before
the run. §6 keeps, per decision, what each answer changes for a person and what another answer
would change in the run. A question this plan does not answer is the owner's all the same:
stop and report, do not pick.

**MANDATE.** Remove the second mechanism from the toolbars' own rosters, do not soften it. A
cell that a toolbar builds for itself hands out its widget in one of two ways today. A PRODUCT
(a text box, a plot, a map) is a row of a product table, made by the one creator class from the
row's recipe, at the row's size, named by the row. A PIECE OF ART (a rectangle, a heart, an
arrow: twenty of them on the Slides and Dashboards toolbars) is a widget the roster constructs
itself, sized by a field on its own class and a pass of the toolbar, kept under a transparent
lid that hands out COPIES of it, and named by a field on its class where it has one (four of
the twenty do). After this arc there is one way: every cell a toolbar builds for itself is a row
of the product table, made by the one creator class. It reuses what exists and adds no second
of anything: the product table and its one reader (`ProductCatalog`), the one creator class
(`CreatorButtonWdgt`), the tool cell and its two seats (a tool and a lid over it,
`GlassBoxBottomWdgt`). The per-class size field (`toolExtent`, twenty of them) and the
toolbar's pass that applied it (`ToolbarWdgt._rosterAtToolExtents`) go. The copying lid
(`GlassBoxTopWdgt`) stays over ONE thing, with its evidence (§4.3): a widget a person dropped
into a toolbar, which has no row. This is the second run of the unification survey's §5
("5b"); its first run, 5a (a creator is a row of a product table), is closed and is what makes
this one small.

**WHAT THE SURVEY'S §5 ALSO NAMED, AND THIS PLAN DOES NOT DO** (measured; the owner ruled so, D3):
"a click lands by the drop's own way in". Within today's behaviour there is no second way in to
remove. A click and a drop both end in the receiving surface's own `add`; what the drop's way
in does besides is for what a drop carries, a figure seen on screen and a holder it leaves.
Sent in by the drop's way, a click-made widget in a window that is turned would stand upright
where today it turns with its page (§5.4, with the two pictures). §10.2 and §10.3 hold the
evidence.

**WHAT A PERSON CAN MEET CHANGE** (each is in §6 as a decision or in §5 as a measurement):

1. Sixteen pieces of art gain a name on hover: scratch area, flora, scooter, heart, Fizzygum
   logo, Fizzygum logo with text, vaporwave background, vaporwave sun, and the eight arrows
   (arrow N, S, W, E, NW, NE, SW, SE). The other four (rectangle, map pin, speech bubble,
   explosion) keep the names they have.
2. In a toolbar's overflow menu (the chevron of a toolbar too long for its window) the rows of
   those sixteen read the same names: "Heart" where today "Heart icon", "Arrow N" where today
   "Arrow N icon" (unit U2, D2).
3. A click on a piece of art, and a drag out of its cell, give what they give today, at today's
   size, landing where they land today. The cell looks as it does today (MEASURED: no toolbar
   picture of the suite moves, §5.2).
4. One corner (D1). A developer who reaches the PICTURE inside a stock art cell through a menu
   and restyles it (the cells are locked: a person's drag or click never does this) changes
   today what the cell hands out, since the cell hands out copies of its picture. After this arc
   the cell makes its row's product, so the restyled picture no longer restyles what comes out.
   A widget a person put into a toolbar is as today: its cell hands out copies of it.
5. In an inspector, the twenty art classes no longer list a member `toolExtent`.

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

Fizzygum is a CoffeeScript GUI framework, a "web operating system" drawn on one HTML canvas.
Three sibling git repositories live under `/Users/davidedellacasa/code/Fizzygum-all/`:
`Fizzygum/` (the source, `src/**/*.coffee`, one class per file, every class a global, no
imports; the build; the `fg` wrapper), `Fizzygum-tests/` (the SystemTests: each drives the
running world by a macro and compares screenshots by hash; and the test harness) and
`Fizzygum-builds/` (generated, never edited). Sources ship as text and compile in the browser;
`buildSystem/parts.json` groups them into PARTS (`core`, `app-kit`, `authoring`, `plots`,
`maps`, …), some loaded lazily on the product page. Read `Fizzygum-all/CLAUDE.md`,
`Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` before the first command. Every build and
test command goes through `/Users/davidedellacasa/code/Fizzygum-all/fg` by ABSOLUTE path.

### 0.2 The arcs this one stands on

- **Toolbar rosters as data** (`docs/archive/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md`,
  closed 2026-12-27: "5a"). A creator is ONE ROW of a product table (`AuthoringProducts`,
  `PlotProducts`, `MapProducts`: a face, a recipe `make`, a size `extent`), read by one class
  (`ProductCatalog`), made by one creator class (`CreatorButtonWdgt`); a toolbar lists its
  creators by product name (`ToolbarWdgt._creatorsOf`). It left a Template's cell and its lid
  untouched, by its scope. This plan is its second half and follows its shape.
- **The toolbar's one size** (`docs/archive/toolbar-template-one-size-plan.md`). A lidded cell
  hands out ONE thing however it is taken (`GlassBoxBottomWdgt.copyOfToolToHandOut`), and the
  lid is a creator. Its §8 rejected turning Templates into creator CLASSES, one class per
  piece, as boilerplate that removes the classless way to make a tool. This plan agrees: it
  adds no class, a piece of art becomes a ROW, and a person's own tool stays classless under
  the lid.
- **The survey** (`docs/plans/unification-survey-plan.md` §5) names this run 5b. Its first
  answer, "a product is a tool in the hand: pick the cell, then press on a surface", was
  planned in full and proven on a scratch copy, then DECLINED by the owner on 2026-12-27
  before any execution (§10.1 keeps the reason and the evidence). The older note
  `docs/plans/creation-and-templates-plan.md` is weighed in §10.7.

### 0.3 What a person sees today (MEASURED on the build of `31ef8ea4`, `prototype/`)

The Slides toolbar has 25 cells with every part loaded: five PRODUCTS (text box, external
link, link to video, world map, USA map), each a glyph, and twenty PIECES OF ART, each a small
picture of the thing itself. The Dashboards toolbar has eight products and ten of the same
pieces of art. A click on any of the 25 gives the finished widget: into the window the toolbar
is docked on, or, from a floating toolbar, into the topmost window that takes one, else beside
the toolbar on the desktop. A drag out of any of the 25 carries the finished widget on the
pointer. A person cannot tell the two kinds apart by what they do. They differ in three things
a person can meet:

- **Hover.** Every product says its name. Of the twenty pieces of art four do (rectangle, map
  pin, speech bubble, explosion) and sixteen say nothing (`prototype/probe-art-names.js`).
- **The overflow menu.** The rows of those sixteen read the names of their classes: "Heart
  icon", "Arrow N icon", "Fizzygum logo with text icon".
- **A restyled picture.** A piece of art's cell hands out COPIES of the picture in it, so a
  developer who restyles that picture through a menu gets restyled copies
  (`prototype/probe-way-in-2.js`, N3: the picture made red, the click gives a red rectangle).
  A product's cell makes its product from its recipe.

### 0.4 The reframes (read these before the design)

1. **"Click gives, drag carries" is ONE mechanism already.** The lid over a piece of art
   (`GlassBoxTopWdgt`) is a subclass of `CreatorWdgt`, the same base a product's creator has.
   The placement on a click, the carrying on a drag, the undo step and the focus are all
   `CreatorWdgt`'s, written once (§1.2). What is double is not the gesture. It is WHERE THE
   THING COMES FROM (a row's recipe, or a copy of the cell's picture), WHERE ITS SIZE IS
   STATED (the row's `extent`, or a `toolExtent` field on the class plus a pass of the toolbar
   that applies it), WHERE ITS NAME IS STATED (the row's key, or a `toolName` field on four of
   twenty classes) and HOW THE ROSTER LISTS IT (a product name, or `new HeartIconWdgt`).
2. **A piece of art needs no glyph: it is its own best picture.** So its row states no `face`,
   and its cell shows the product itself. The tool cell has two seats already, a tool and a lid
   over it (`GlassBoxBottomWdgt`): the product stands in the tool's seat as the cell's
   picture, at the size the cell lays every pictured tool at, and the product's CREATOR lies
   in the lid's seat. A lid is then always a creator, of one of two kinds: the product's
   (`CreatorButtonWdgt`, which makes its row's product afresh) or the copying one
   (`GlassBoxTopWdgt`, over a widget a person put into a toolbar). No cell's picture moves by a
   pixel (MEASURED, §5.2).
3. **The click has no second way into a window to remove.** The survey read the creator's
   `smartPlace` as a second route beside the drop's. Measured (§5.4): both end in the
   receiving surface's own `add`. The drop's way in (`Widget.embed`,
   `Widget._takeInAsDropped`) does more only for what a drop carries: it keeps the look a
   figure had on screen, tells the holder it left, and takes a place from the pointer. A widget
   a click has just made has no look to keep, no holder and no pointer place; `smartPlace` is
   the surface's answer to "where does an arrival with no place go" (the centre of a slide, the
   end of a document). So this plan leaves it, and the owner ruled so (D3) on the one picture
   that would change.

### The words this plan uses

| Word | Meaning here |
|---|---|
| product | a thing a toolbar cell makes, named by its row's key in a product table ("text box", "heart") |
| product table | a class whose `@rows()` answers the rows of one part (`AuthoringProducts`, `PlotProducts`, `MapProducts`); `ProductCatalog` is their one reader |
| row | a plain object: `make` (a recipe), `extent` (a size), and optionally `face`, `toolTip`, `faceFillsTheCell`, `opensOnTheDesktop` |
| piece of art | one of the twenty products whose picture is the thing itself: a row with NO `face` |
| creator | a toolbar tool whose click places what it makes and whose drag carries it (`CreatorWdgt`); a product's creator is a `CreatorButtonWdgt` |
| tool cell | the square a tool stands in on a toolbar (`GlassBoxBottomWdgt`), with a seat for the tool and a seat for a lid |
| lid | a transparent creator over a cell's tool that takes the press; `cell.lid` |
| Template | a widget in a tool cell that is there to be copied (`isTemplate`), under a `GlassBoxTopWdgt` lid |
| roster | the list of tools a toolbar class builds for itself (`_toolbarItems`) |
| a person's own tool | a widget a person dropped into a toolbar; it has no row |
| stock cell | a cell of a toolbar's own roster |
| overflow menu | the menu of the chevron a toolbar shows when it is too long for its window |

## 0.5 Cold-execution protocol

1. Read the three `CLAUDE.md` files and this plan to the end of §9 (an appendix when a step
   names it). Run
   `/Users/davidedellacasa/code/Fizzygum-all/fg status`: the three repositories must be clean
   and level with origin EXCEPT this plan's own files (the plan's folder, and the edits of
   `docs/BACKLOG.md`, `docs/plans/unification-survey-plan.md` and
   `docs/plans/creation-and-templates-plan.md`, all under `Fizzygum/docs/`), Fizzygum at
   `31ef8ea4`, Fizzygum-tests at `f69d341392`, 678 SystemTests. If either repository has moved,
   stop and report: the patches are cut against those two commits.
2. Nothing is asked of the owner before the run: §6's four decisions are ruled (2026-12-27),
   each the answer the patches are. Should the owner change one, §6 says what changes; where
   it says "stop and report", do that.
3. Commit the plan first, as its own commit of Fizzygum (docs only: `git add docs/plans
   docs/BACKLOG.md`), so the units' commits hold only their own changes.
4. Take the units in order: U1, U2, U3 (§7). For U1 and U2: apply the unit's patches from each
   repository's ROOT (`git -C <repo> apply --check <patch>` first, then without `--check`;
   `git apply` run from inside another repository's tree skips every path and exits 0), read
   `git -C <repo> status --short` against the counts §7 states, build, capture the references
   §7 lists for the unit, run
   `node <the plan's folder>/prototype/check-moved-references.js --unit=uN` (every moved
   picture is one the plan measured, with its hash, and no other), LOOK at each new picture,
   run the unit's plants and its other checks, then `fg presuite`. §7 writes every command out
   whole, with its paths. A unit closes on a green presuite and is ONE commit per repository.
5. A picture that moves and is not in the unit's list is a FINDING, never something to capture
   over: stop, look at it (`fg diffpage <test>`), find the cause. The same for a gate number
   that is not the one §7 states.
6. After U3, one `fg gauntlet` with nothing running beside it closes the run and precedes the
   push. NEVER PUSH: the push is the owner's.
7. Names are the authority; line numbers drift. Grep a method's name before trusting a line
   number cited here.

---

## 1. The mechanism as it stands (READ at Fizzygum `31ef8ea4`; names are the authority)

### 1.1 A product is a row (5a)

- `src/app-kit/ProductCatalog.coffee`: the one reader of the product tables. `@tableOffering
  name` (line 43) answers the table in the page that has a row by that name, `@rowOf table,
  name` (50) the row (an own key only), `@make table, name` (55) the product: `row.make()`,
  then `product._applyExtent row.extent if row.extent?`. Its header says what a row holds:
  `face`, `make`, `extent`, `toolTip`, `faceFillsTheCell`, `opensOnTheDesktop`.
- `src/authoring/AuthoringProducts.coffee`: `@rows` (12) answers 18 rows, ONE LINE PER ROW.
  Every row has a `face` (an `IconAppearance` class).
- `src/app-kit/CreatorButtonWdgt.coffee` (71 lines): the one class of a product's creator. It
  holds `productTable` and `productName` (27, 28). Its constructor (39) sets `@toolTipMessage =
  row.toolTip ? @productName`; `createAppearance` (47) is `new Face @,
  WorldWdgt.theme.toolbarGlyph` with `Face = @_row().face`; `_createWidgetToBeHandled` (59) is
  `ProductCatalog.make @productTable, @productName`. It states `actionableAsThumbnail: true`
  (12): a tap on its cell reaches it, so its cell gives it no lid.
- `src/app-kit/ToolbarWdgt.coffee`: `_creatorsOf productNames` (184) answers a
  `CreatorButtonWdgt` per name that some table in the page offers, in the order given.

### 1.2 A creator: a click places, a drag carries

`src/app-kit/CreatorWdgt.coffee` (97 lines), the base of both kinds of creator.

- `activated` (39): `return if partOfDoubleClick`; `host = ToolbarWdgt.hostWindowOf @`; docked,
  `_placeIntoMyHost host`; floating, `_placeForThePerson()`.
- `_placeIntoMyHost` (46): `return unless host.contents?.acceptsSmartPlacedWidgets?()`, and
  only then makes (`_createWidgetToBeHandled`), places (`host.contents.smartPlace made, @`) and
  notes. Its comment states the rule: "Decided BEFORE anything is made -- a copy that is
  refused tells the person why, so a widget that cannot be placed must never be made."
- `_placeForThePerson` (55): makes first, then `where = world.topmostChildSuchThat (w) ->
  w.isFrame?() and w.contents?.acceptsSmartPlacedWidgets?()`; `where.contents.smartPlace made,
  @`, else `_standBesideMeOnTheDesktop made` (84).
- `_noteMadeByMyClick` (93): the surface hears of it (`noteWidgetMadeOnMe`, one undo step) and
  it becomes the editor focus (`world.hand.focusAsAClickOn made`).
- `grabbedWidgetSwitcheroo` (30): `@_createWidgetToBeHandled()`. A drag out carries what a
  click would place, made by the same method.
- The two answers to "which window takes a click-placed widget" are
  `StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets` and `.smartPlace`
  (`src/authoring/StretchableWidgetContainerWdgt.coffee:190`, `:193`: the centre of a slide)
  and `DocumentViewportWdgt`'s (`src/authoring/DocumentViewportWdgt.coffee:32`, `:35`: the end
  of a document, then `scrollToBottom`). Each ends in the class's own `@add`.

### 1.3 A piece of art: a Template under a copying lid

- The rosters construct the art themselves. `src/authoring/SlidesToolbarWdgt.coffee`
  `_toolbarItems` (11) is `(@_creatorsOf [five names]).concat [new RectangleWdgt, new
  MapPinIconWdgt, new SpeechBubbleWdgt, new DestroyIconWdgt, …]`, twenty of them;
  `DashboardsToolbarWdgt._toolbarItems` (11) the same with eight names and ten pieces.
- Each of the twenty classes states its size as a tool at class level: `toolExtent: new Point
  w, h` (twenty lines; `grep -rn '^  toolExtent: new Point' src`). `ToolbarWdgt._rosterAtToolExtents` (196)
  applies it to each item of the roster before its cell takes it in, and
  `_addRosterCellNoSettle` (348) does the same for a cell built later (line 350).
- `src/app-kit/ToolPanelWdgt.coffee` `_addNoSettle` (61) wraps a tool in its cell. A tool whose
  `grabbedWidgetSwitcheroo` is `Widget`'s own is a Template (`aWdgt.isTemplate = true`, 75).
  Unless the tool `standsAsAToolCell`, it goes into a new `GlassBoxBottomWdgt`, whose
  `toolOwnExtent` records the size the tool came in at. A tool that is not
  `actionableAsThumbnail` gets a lid, `new GlassBoxTopWdgt` (84), whose tooltip is
  `aWdgt.toolName ? aWdgt.toolTipMessage`, and the cell records it (`glassBoxBottom.lid`).
- `src/app-kit/GlassBoxTopWdgt.coffee` (21 lines) `extends CreatorWdgt`. Its one method,
  `_createWidgetToBeHandled` (20), is `@parent?.copyOfToolToHandOut?()`.
- `src/GlassBoxBottomWdgt.coffee`: `copyOfToolToHandOut` (91) is a `fullCopy` of the cell's
  tool at `toolOwnExtent`, no Template; `thumbnailClickReceiver` (105) is `@lid ?
  @glassBoxItem()`; `_reLayoutSelf` (207) seats the click receiver at the cell's whole side and
  a tool under a lid at the mark box.
- A name: four of the twenty classes state `toolName` ("rectangle", "map pin", "speech
  bubble", "explosion"), which the lid shows on hover. The other sixteen state none.
- `src/app-kit/OverflowChevronButtonWdgt.coffee` `actOnClick` (41) names a hidden cell's menu
  row `tool.toolName ? tool.toolTipMessage ? tool.colloquialName()` (53), with `tool =
  cell.glassBoxItem?() ? cell`: for the sixteen, the colloquial name of the class ("heart
  icon").

### 1.4 The drop's way in (for §5.4 and §10.2)

- `src/basic-widgets/Widget.coffee` `embed` (5264), marked `# scripting API`: a nest by
  program, "as a person's drop into me takes it". It refuses (`Refusal`) what
  `@wantsDropOfChild aWdgt._dropPolicyProxy()` refuses, releases the figure from its holder,
  re-expresses it for the receiver's plane (`_reExpressFigureForPlaneOfNoSettle`: "a turned
  container wraps it so it keeps the look it had"), and takes it in by `_takeInAsDropped`, the
  steps it shares with the hand's drop, which end in `@add figure, beingDropped: true`.
- `Widget.wantsDropOfChild` (5345): `@_acceptsDrops and not @sitsInViewModeContent()`,
  overridden by `ViewportWdgt`, `SheetCellsPanelWdgt` and `CellWdgt`. It is asked OF A PAYLOAD.
- `src/FrameWdgt.coffee` `dropReceiverForPointsOnMyBody` (536): which widget of a window takes
  a drop released on the window's body beside its content.

---

## 2. Why it is shaped this way

- **Templates came first.** A toolbar was a "parts bin": widgets lying in it, each to be
  dragged out as a copy. The glass box (a bottom the widget stands in, a transparent top that
  catches the press) is that mechanism, and it needs nothing of the widget: any widget dropped
  into a tool panel becomes a tool. That is still its worth, and why it stays for a person's
  own tool (§4.3).
- **Creators came with the apps.** A text box or a plot is a composition with a recipe, and its
  picture in a cell is a glyph, so each got a small class with a face and a recipe. The lid was
  then made a creator too (`docs/archive/toolbar-template-one-size-plan.md`), so that a click
  and a drag gave one thing at one size from either kind of cell; that plan added `toolExtent`
  to state the size a piece of art leaves its cell at.
- **5a made a creator a row.** The 25 creator classes became rows of three product tables
  read by one catalog. It left the Templates alone by its scope: "a Template's cell is not
  touched".
- **So the art is the last roster entry that is not data.** It has a recipe (`new
  HeartIconWdgt`), a size (`toolExtent`) and, for four, a name (`toolName`): the three things a
  row holds, each stated somewhere else. What it lacks is a glyph, which is why it stood under
  a lid as itself. §0.4's second reframe is that it needs none.

---

## 3. The design, by unit (the code is in `patches/`; Appendix B walks each patch)

Two code units, each one commit per repository, then a closing unit. Each code unit leaves a
tree every gate passes, so the run can stop after either.

### 3.1 U1: a piece of art is a product row

**The rows.** `AuthoringProducts.rows` gains twenty rows, one per piece, after the "elastic
panel" row. A row of art states its recipe and its size and NO face:

```coffee
    "rectangle": {extent: (new Point 200, 130), make: (-> new RectangleWdgt)}
    "map pin": {extent: (new Point 35, 50), make: (-> new MapPinIconWdgt)}
    "heart": {extent: (new Point 80, 80), make: (-> new HeartIconWdgt)}
```

The sizes are the twenty `toolExtent` values, unchanged. The names are the four `toolName`
values that exist ("rectangle", "map pin", "speech bubble", "explosion") and, for the sixteen
that have none, the class's own words without "icon" ("heart", "arrow N", "Fizzygum logo with
text"). `ProductCatalog`'s header gains one line: a row with no `face` is its own picture.

**The rosters.** Both are a list of names and nothing else:

```coffee
  _toolbarItems: ->
    @_creatorsOf [
      "text box", "external link", "link to video", "world map", "USA map"
      "rectangle", "map pin", "speech bubble"
      "explosion", "scratch area", "flora", "scooter", "heart"
      "Fizzygum logo", "Fizzygum logo with text", "vaporwave background", "vaporwave sun"
      "arrow N", "arrow S", "arrow W", "arrow E", "arrow NW", "arrow NE", "arrow SW", "arrow SE"
    ]
```

**The creator of a row with no face.** `CreatorButtonWdgt` paints nothing where its row has no
face (`createAppearance` answers a face only `if Face?`) and gains one method:

```coffee
  pictureForMyCell: ->
    @_createWidgetToBeHandled()  unless @_row().face?
```

The picture is the product itself, made as a click makes it, so what a person sees in the cell
is what the cell gives.

**The cell.** `ToolPanelWdgt._addNoSettle` asks the tool it is given for that picture
(`aWdgt.pictureForMyCell?()`). Where there is one, the picture takes the tool's seat in the
cell and the creator takes the lid's. The building of a cell moves to a method of its own,
`_cellFor tool, lid`, which lays `lid` over the tool where it is given one, and otherwise does
what the inline code did: a tool that is not `actionableAsThumbnail` gets a `GlassBoxTopWdgt`,
whose tooltip is the tool's `toolName ? toolTipMessage`.

```coffee
      lid = undefined
      if (picture = aWdgt.pictureForMyCell?())?
        lid = aWdgt
        aWdgt = picture

      if aWdgt.grabbedWidgetSwitcheroo == Widget::grabbedWidgetSwitcheroo
        aWdgt.isTemplate = true

      aWdgt = @_cellFor aWdgt, lid  unless aWdgt.standsAsAToolCell?()
```

Nothing else of the cell changes: `GlassBoxBottomWdgt` lays a tool under a lid at the mark box
and the lid at the cell's whole side, shows the lid's hover and press on its plate, and hands a
tap to `@lid ? @glassBoxItem()`. So an art cell looks and lights as it did, a tap on it reaches
the creator, and the creator's `activated` and `grabbedWidgetSwitcheroo` (both `CreatorWdgt`'s)
place or carry the row's product. The hover words are the creator's: the row's name.

**What goes.** `toolExtent` and its comment on the twenty classes; `ToolbarWdgt.
_rosterAtToolExtents` and the line of `_addRosterCellNoSettle` that applied a `toolExtent`;
the twenty `new XWdgt` of the two rosters. `GlassBoxTopWdgt` is untouched but for its header,
which says whose lid it is now.

**Docs.** `docs/architecture/toolbars.md` (§1 "a cell" and "one way out of a cell", §6 "which
product a creator makes is data", the recipes "a creator" and "a Template") and
`src/macros/MACRO-PATTERNS.md` (the pattern "drag a tool out of a toolbar", the note on
`RectangleWdgt`'s members).

**Tests.** One new test, `SystemTest_macroEveryPieceOfArtIsMadeByItsRow` (Appendix C). Nine
tests are edited in their words, fixtures or member names, and seven tests' pictures move, all
of them an inspector's list of a `RectangleWdgt`'s members a row shorter, but one (§7, U1).

### 3.2 U2: an overflow row is named as its cell is

`OverflowChevronButtonWdgt.actOnClick` names a hidden cell's row by the hover words of the
cell's lid first:

```coffee
      label = CommandPanelWdgt.rowLabelOfValue (cell.lid?.toolTipMessage ? tool.toolName ? tool.toolTipMessage ? tool.colloquialName())
```

A piece of art's lid is its creator, whose words are the row's name. A copying lid's words are
its tool's `toolName ? toolTipMessage`, the next two links of the same chain, so a person's own
tool is named as before; a cell with no lid falls through to its tool, as before. Without this
unit a piece of art would say "heart" under the pointer and "Heart icon" in the menu, where
before U1 the sixteen said nothing under the pointer. One new test,
`SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes` (Appendix C).

### 3.3 U3: close

The audits the presuite does not hold, on the new and touched tests alone; the one gauntlet;
the notes (this plan to the archive, the BACKLOG, the survey's §5). §7 has the steps.

### 3.4 What goes, named and counted (MEASURED on the proving clones, `git diff --stat`)

| What | At `31ef8ea4` | After U1 and U2 |
|---|---|---|
| A stock cell's ways to produce its widget | two: a row's recipe; a copy of a picture | one: a row's recipe |
| `toolExtent`, a class-level size "as a tool" | 20 lines in 20 classes | none (`git grep toolExtent -- src` prints nothing) |
| `ToolbarWdgt._rosterAtToolExtents` | a method and its two callers' lines | gone |
| `new <Art>Wdgt` in a roster | 30 (20 in `SlidesToolbarWdgt`, 10 in `DashboardsToolbarWdgt`) | none: each roster is one list of names |
| `SlidesToolbarWdgt.coffee`, `DashboardsToolbarWdgt.coffee` | 38 and 25 lines | 18 and 16 |
| Rows of `AuthoringProducts` | 18, each with a face | 38: 18 with a face, 20 without |
| Art cells with a hover name | 4 of 20 | 20 of 20 |
| The copying lid (`GlassBoxTopWdgt`) | over every Template: 20 stock pieces and a person's own tool | over a person's own tool only |

`src/` in U1: 30 files, 128 lines added, 186 removed. In U2: 1 file, 8 added, 5 removed. No
class is added and none removed; two methods are added (`CreatorButtonWdgt.pictureForMyCell`,
`ToolPanelWdgt._cellFor`, the cell's building taken out of `_addNoSettle`) and one removed.

---

## 4. The argument

### 4.1 Why a row with no face, and the product as its own picture

A row needs a recipe, a size and a name; the art has all three today, each stated in another
place (§2). The one thing a product row has that the art lacks is a glyph, and the art needs
none: a small heart is the best picture of a heart, and it is what its cell shows today. So
the absence of a face is the row's way of saying "show the product". No class is added (the
ruling of `toolbar-template-one-size-plan.md` §8 stands: no creator class per piece), no face
class is drawn for twenty pieces, and no cell's picture changes.

### 4.2 Why the creator lies in the lid's seat

The tool cell already knows how to show a widget that is only looked at and send its presses
elsewhere: a tool, and a lid over it. And the lid is already a creator (`GlassBoxTopWdgt
extends CreatorWdgt`). Seating the product's creator there reuses every line of the cell: the
mark box the picture is laid at, the plate that lights under the pointer, the tap that reaches
`thumbnailClickReceiver`, the tooltip of what the pointer rests on. The one new rule is small
and reads the same for both kinds of lid: a cell's lid is a creator, and what the cell gives
is what its lid makes.

### 4.3 Why the copying lid stays, over a person's own tool

A widget a person drops into a toolbar has no row, no recipe and no name: the only way to give
another of it is to copy it, at the size it came in at. That is what `GlassBoxTopWdgt` does,
and it is the classless way to make a tool that an earlier ruling keeps. Two tests hold it
(MEASURED: the plant that withholds the copying lid fails each, Appendix A.3):
`SystemTest_macroToolCellHandsOutOneSizeHoweverTaken` (a widget a person resized and put into a
toolbar comes out at that size, by a click and by a drag) and
`SystemTest_macroRefusedToolCopyIsNotCarried` (a copy that is refused is told and nothing is
carried). After U1 the copying lid stands in no toolbar's own roster.

### 4.4 Why the name is the row's key

A product's name is its row's key everywhere else (a creator's hover words, a demo menu's
row). The four `toolName` fields stay on their classes: they name a rectangle or a map pin a
person put into a toolbar of their own, under a copying lid.

### 4.5 Why the click's way into a window stays

§5.4 has the measurements and §10.2, §10.3 the two forms weighed. In short: there is one way
in already (the receiving surface's own `add`); the drop's steps around it serve what a drop
carries; taking them for a click changes what a person sees in a turned window and removes
nothing, since the rule for WHERE a click lands is today's behaviour and stays.

### 4.6 Why two code units and one pushed run

U1 is the unification. U2 is one line that keeps a name the same in two places, with a test
and a decision of its own (D2, ruled yes): apart, a failure names its unit.
Both are small and neither changes a gesture, so one gauntlet closes the run.

### 4.7 Why now

5a closed on 2026-12-27 and left the product table, its catalog and the one creator class in
place; the art is the last entry of a stock roster that is not a row. The survey's larger
answer for this item is declined (§10.1), so this is what remains of §5, and it is small while
5a is fresh.

---

## 5. What was measured

Every figure here is from a run or a probe of this authoring; its log or program is named.
"Today's build" is the build of `31ef8ea4` / `f69d341392`. "U1's tree" and "U2's tree" are the
proving clones at their tags (Appendix A.2).

### 5.1 A piece of art today and after (`prototype/probe-art-names.js`)

The probe opens each toolbar in a short window, so every cell is behind the chevron, clicks
the real chevron and reads the rows as it adds them, then clicks each cell.

| | Today's build (`results/art-names-today.txt`) | U1's tree (`art-names-u1.txt`) | U2's tree (`art-names-u2.txt`) |
|---|---|---|---|
| The lid of an art cell | `GlassBoxTopWdgt`, 20 of 20 | `CreatorButtonWdgt`, 20 of 20 | the same |
| Hover words | 4 have them (rectangle, map pin, speech bubble, explosion); 16 have none | 20 have them: the row's name | the same |
| Overflow row | "Rectangle", "Map pin", "Speech bubble", "Explosion"; the 16: "Heart icon", "Arrow N icon", … | unchanged, 30 of 30: the menu still asks the picture ("Heart icon") | the hover name, capitalised as a row is, 30 of 30: "Heart", "Arrow N", "Fizzygum logo with text" |
| A click gives | the piece at its size (200 x 130, 35 x 50, 130 x 100, 140 x 140, 320 x 320, 80 x 80) | the same class and size, 20 of 20 | the same |

The Dashboards toolbar's ten read the same way in each column.

### 5.2 How many tests notice, and that no toolbar picture moves

**The source edits of U1 alone, before any test was touched** (the whole suite, 678 tests,
16 shards, dpr 1, the mouse; `results/suite-u1-source-only.txt`): 10 tests fail, 668 pass.

- Nine inspect a `RectangleWdgt` and meet the member it lost: five by an assertion or a row
  they name (`toolExtent`), four by a picture alone (a member list one row shorter).
- One, `SystemTest_macroRefusedToolCopyIsNotCarried`, used the Slides toolbar's rectangle
  cell as its copying lid. The cell is now a creator's, so the test moved to a toolbar of a
  person's own (Appendix B.1).

No other test notices. In particular every picture of the suite that shows a Slides or a
Dashboards toolbar is unchanged, pixel for pixel: an art cell's picture is the product at the
mark box, as the Template was, under a lid that paints nothing, as the copying lid did.

**After the tests' edits and the captures**, the whole suite on U1's tree is green at dpr 1
and dpr 2 under the mouse and under a finger (the recapture's completeness runs,
`recapture.js`, `RECAPTURE COMPLETE` twice: under the mouse: dpr 1 in 243 s and dpr 2 in 253 s,
0 failures each; under a finger: dpr 1 in 328 s and dpr 2 in 338 s, 0 failures each).

**U2's source edit alone** (the whole suite on U2's tree before its test's capture,
`results/suite-u2-source-only.txt`): of 680 tests one fails, the new test, for its one picture,
which has no reference yet; no gate token. No kept test notices: none shows the overflow row of
a stock piece of art.

### 5.3 The ceilings and the gates (the build of each unit's tree)

Every static gate passes on U1's tree and on U2's, with no ceiling, record, budget or baseline
touched (READ in each unit's gates log):

- the layering gate reads `36/36 settling call(s) sanctioned` on both, as at `31ef8ea4`: this
  plan adds no settling call and takes none away, and the full table is not in its way;
- the complexity ratchet: `every held class at or under its method ceiling, every function at
  or under its record`. `ToolPanelWdgt#_addNoSettle` is why the cell's building is a method of
  its own (§10.8): inline it scored 20 against a ceiling of 15;
- `[part-edges] OK`, `[dead-methods] OK` (`_rosterAtToolExtents` went with its callers),
  `[method-categories] OK` (the two new methods stand under a `#:` marker), `[stinks] OK`;
- the gates print eight NOTE lines of advice (a record that could be lowered, a baseline that
  could be tightened). They are the same eight on today's tree, on U1's and on U2's
  (`results/gate-notes.txt`): none is this plan's, and the run touches none.

### 5.4 The click's way into a window (today's build, no source change)

Two probes of the built product page (`prototype/probe-way-in.js`, M1 to M4;
`prototype/probe-way-in-2.js`, N1 to N3; their output is `prototype/results/way-in-1.txt` and
`way-in-2.txt`), and one page plant for the whole suite (`prototype/way-in-by-embed.js`).

**M1 and N1: who takes a click-placed widget.** For each window, today's question
(`contents.acceptsSmartPlacedWidgets()`) against the drop's own (the window's
`dropReceiverForPointsOnMyBody()`, then `wantsDropOfChild` of a text box and
`keepsArrivalsAsPaint`):

| Window | Today's click | The drop's question |
|---|---|---|
| Slides, Dashboards, Patch programming, Generic panel, an elastic panel | takes | takes (`StretchablePanelWdgt`) |
| Docs | takes | takes (`VerticalStackPanelWdgt`) |
| Draw | refuses | refuses (`StretchableCanvasWdgt` keeps arrivals as paint) |
| Slides, Dashboards, Docs in view mode | refuses | refuses (`wantsDropOfChild` false) |
| Sheets, Fridge magnets | refuses | refuses (the receiver wants no text box) |
| an empty window, a plain panel, a calculating node, the two palettes, the four plots | refuses | no receiver |
| a window around a scroll panel with a margin (built by hand; no product makes one) | refuses | TAKES (`ScrolledPaneWdgt`), and the content has no `smartPlace` |

The two agree on every window a person can open. The last row is the one place a receiver of
drops exists with no place for an arrival that has no point.

**M2: a document.** A text box placed by today's click (`smartPlace`) and one handed to the
receiver by `embed` below the last element, then `scrollToBottom`: both are appended to the
flow in order, and their fields differ in `bounds` alone (the second stands one slot lower).

**M3: the desktop.** `world.add` at a point against `world.embed` at a point: the same but for
`layoutSpec`, which the drop records at once and an add receives at the cycle's drain (READ:
`WorldWdgt._drainPendingFractionalBookkeepingSeeds`).

**M4: a turned window.** A Slides window turned 30 degrees; a text box placed by today's click
and one by `embed` at the same place. Today's stands in the page's plane, its holders
`StretchablePanelWdgt < StretchableWidgetContainerWdgt < SlideWdgt <
TrackingTransformFrameWdgt` (the window's own island). The embedded one is wrapped in an island
of its own, `TrackingTransformFrameWdgt < StretchablePanelWdgt < …`, which keeps it upright on
the screen. The two pictures (`prototype/results/turned-today.png`, `turned-embed.png`, and
the review page): today the words "insert text here" and a heart lie along the turned slide;
by `embed` they stand level on a slide that is turned.

**N2: a window in view mode keeps its docked toolbar on screen**, and its content takes no
click-placed widget: a click on a docked cell there makes nothing, by `_placeIntoMyHost`'s
rule (asked before anything is made).

**N3: a restyled picture** (for D1). On a Slides toolbar the picture in the rectangle's cell
is made red by a program; a click on the cell gives a `RectangleWdgt` 200 x 130 coloured
`rgb(255,0,0)` (a fresh rectangle is `rgb(80,80,80)`): today a stock art cell hands out a copy
of its picture as it stands.

**The whole suite with a click sent in by `embed`** (the plant, on today's build):

```
wall-clock: 3.63 min  |  tests: 678  |  failed: 0  |  gate-violations: 0  |  shards complete: 8/8
```

The plant printed its `WAY_IN_BY_EMBED installed` line in each of the 8 shards. Eleven tests run
one of the two `smartPlace` it replaces (READ from the engine's coverage index, measured at this
commit: `fg whoruns StretchableWidgetContainerWdgt.smartPlace`,
`fg whoruns DocumentViewportWdgt.smartPlace`): five the slide's, eight the document's, two of
them both (`prototype/results/way-in-suite.txt` names them). Each passes, its pictures included,
which agrees with M2. None of them turns a window (READ in their sources), so no test holds M4's
difference.

### 5.5 The plan's own edits, unit by unit, on a scratch copy

MEASURED on the proving clones (Appendix A.2 has each run's own line).

| | U1 | U2 |
|---|---|---|
| Build, every static gate | `BUILD EXIT=0 OK` | `BUILD EXIT=0 OK` |
| The new test's follower, before any suite | 0 `WORLD_INVENTORY_` lines | 0 |
| The source edits alone, the whole suite | 10 of 678 fail (§5.2) | 1 of 680: the new test's picture |
| Captures (both pointers, dpr 1 and 2) | 8 tests: 48 pictures added (8 the new test's), 40 replaced | 1 test: 4 added, none replaced |
| The whole suite after the captures | green under the mouse and a finger at dpr 1 and 2 (the recapture's four runs) | green under a finger at dpr 1 (661 tests); the mouse is the presuite's |
| Plants | 8 rows, each fails by its claim | 1 |
| Axis matrix, the new test four times an axis | 52 plays, all pass | 52 plays, all pass |
| Axis matrix, the edited tests twice an axis | 338 plays (13 tests), all pass | no kept test edited |
| Followers, mouse and finger, events and script | exit 0, 0 `WORLD_INVENTORY_` lines, four of four | the same |
| `fg presuite` | `PRESUITE EXIT=0 OK` (679 tests) | `PRESUITE EXIT=0 OK` (680 tests) |
| The commit in the proving clones | Fizzygum `083065cb`, Fizzygum-tests `9f01102356` | `b8d26d02`, `836e10bd2b` |

On U2's tree, the last: three audits the presuite does not play (tier naming, notification
settle, end-of-cycle capstone) on the 15 tests the run added or touched, each exit 0 with no
finding. The fourth, island truth, measures nothing on those tests alone (none holds a turned
island; it says so and exits 2), so it is left to its gauntlet leg. Then ONE `fg gauntlet` with
nothing running beside it: `GAUNTLET EXIT=0 OK`, 34 of 34 legs PASS.

Last, the steps of §7 were played as an executor plays them, from the patches alone, on fresh
clones of the two base commits: after each unit's captures the tree is the proving clone's in
every file, and each unit's checks and presuite are green (Appendix A.2).

### 5.6 A file saved before, opened after

§9 risk 2 has it: a Slides toolbar saved by today's build opens on U1's tree with no error,
its art cells still a picture under a copying lid, and works.

---

## 6. The decisions (the owner's, ruled 2026-12-27)

Each row: what was asked, the answers, what each changes FOR A PERSON, and the ruling. The
owner took the recommended answer in all four, and the patches are those answers.

| | The question | The answers, and what each changes for a person | Ruled |
|---|---|---|---|
| **D1** | Who makes what a stock art cell gives? | **(a) Its row.** The cell makes the row's product afresh, as a text box's cell does. Sixteen pieces gain a hover name. One corner changes: a picture restyled inside a stock cell through a developer's menu no longer restyles what the cell gives (§5.4, N3; a person's click or drag cannot restyle it, the cells are locked). **(b) A copy of its picture, as today.** The row only builds the picture; the copying lid stays in the stock cells. Nothing a person can meet changes, the sixteen stay without a hover name, and a stock cell still produces its widget in one of two ways. | **(a)** |
| **D2** | With (a): is an overflow row named as its cell is? | **(a) Yes (U2).** The rows of the sixteen read "Heart", "Arrow N", "Fizzygum logo with text", the names their cells show on hover. **(b) No.** The rows stay "Heart icon", "Arrow N icon", beside a hover that says "heart"; U2 is not run. | **(a)** |
| **D3** | Does a click go into a window by the drop's way in? | **(a) No: it stays as it is.** Nothing changes. **(b) Yes, by `Widget.embed`.** Nothing changes on a slide or a document that is level. In a window that is TURNED, what a click makes would stand upright on the screen where today it turns with its page (§5.4, the two pictures). No method is removed by it. **(c) Only the question** (which window takes a click) is asked as a drop asks it. Nothing a person can meet changes; no method fewer (§10.3). | **(a)** |
| **D4** | What becomes of the declined plan (pick, then press)? | Its folder `docs/plans/products-as-tools-in-the-hand/` was never committed. **(a) Delete it;** §10.1 here keeps the ruling, the reason and what would reopen it. **(b) Keep its plan file in `docs/archive/`,** stamped DECLINED, without its patches and prototype (about 2,000 lines of measurements of a design not taken). Nothing changes for a person either way. | **(a)**, done when it was ruled: the folder is gone |

**What another answer would change in the run**, should the owner change one.

- **D1 (b):** a new, smaller U1 (the rows, the rosters, a catalog-made Template; no
  `pictureForMyCell`, no `_cellFor`), and no U2. The patches are not written for it: stop and
  report, and the planning session cuts and proves it (it is a subset of U1's patch).
- **D2 (b):** run U1 and U3 only. Skip U2 whole; in U3 skip the lines that name U2's test.
- **D3 (b) or (c):** not in this plan's patches. Stop and report: it is a unit of its own, to
  be designed and proven first (§10.2 and §10.3 say what was measured and what it must answer:
  the turned window for (b), the question with no payload for (c)).
- **D4:** nothing in the run. The folder was deleted at the ruling; it was never committed, so
  no repository holds it.

The plan's folder name (`stock-cells-as-product-rows`) and title are the author's; say so to
rename them before the first commit.

---

## 7. The units

One unit is one commit in each repository it touches. U1 and U2 each close on a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite`; U3, docs only, on the run's one green
`fg gauntlet`. The start prompt grants each commit on that green gate, and no push. The order
is U1, U2, U3, and each needs the one before.

Where a step gives a path that starts with `Fizzygum/` or `Fizzygum-tests/`, it is relative to
the workspace root, `/Users/davidedellacasa/code/Fizzygum-all` (`ROOT`). `PLAN` stands for
`Fizzygum/docs/plans/stock-cells-as-product-rows`. Write each path out in a command.

**If a patch does not apply** (`git apply --check` fails: the tree moved since `31ef8ea4` /
`f69d341392`): do not force it. Read Appendix B, which says for each file what changes and why,
re-read each method it names in the tree you have, and make the same change by hand. Then diff
your result against the patch's intent hunk by hunk.

**No ceiling, record or baseline moves in this run.** The layering gate reads
`36/36 settling call(s) sanctioned` before and after; the complexity ratchet, the stinks, the
dead-method and the docs gates pass with no number adjusted (MEASURED on the proving clones).
If a gate asks for one, stop and report.

**A command's working directory.** "From `Fizzygum-tests`" means: change to
`/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests` in the same command. Give `--prelude=`
and `--tests-repo=` absolute paths, written out. The plan's own programs are run from the
workspace root, by their path: each finds the tests repository beside the `Fizzygum` folder
above it and loads its Puppeteer from there.

**A unit's pictures.** Each unit names the tests whose pictures are new or move. For those
tests, from the workspace root:
`sh Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/capture-both.sh /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests /tmp <names>`
(it runs `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with
`--pointer=finger`, one test after another, each with a log under `/tmp`, and prints one line
a test: `<name> mouse rc=0 finger rc=0`). Build first: a capture refuses a stale build. Any
non-zero is a finding. Then
`node Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/check-moved-references.js --unit=uN`
holds what moved to the plan's measurement, hash by hash: expect its last line to begin
`OK — `. A capture also rewrites the `.js` record of a test's other shots, pixels and names
unchanged: commit those as they come. Then LOOK at each new and each replaced picture at dpr 1
under the mouse, and wherever the finger's hash differs from the mouse's (Appendix C says
where), beside what the step says it shows: the `.png` beside each reference's `.js`, or
`fg visualise SystemTest_<name>` for a page of a test's pictures.

**A unit's plants.** Each unit's pieces are held by plants (Appendix A.3 lists every one with
the claim it fails): `plant-check.js --unit=uN` plays that unit's rows. A plant that leaves
its test PASSING means the piece is not in your tree, or is held by nothing: stop and report.

### U1. A piece of art is a product row

Both repositories.

1. From the Fizzygum repository root: `git apply --check` then `git apply`, for
   `docs/plans/stock-cells-as-product-rows/patches/u1-fizzygum.patch`. From the Fizzygum-tests
   root: the same for
   `../Fizzygum/docs/plans/stock-cells-as-product-rows/patches/u1-tests.patch`.
   `git status --short` after it: Fizzygum, 31 lines `M`; Fizzygum-tests, 1 line `??`, 16 lines
   `M` (`??` is the new test's folder, one line).
2. Read what you applied against Appendix B.1.
3. Build: `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` in
   the background. Expect `BUILD EXIT=0 OK`. The gates this unit could trip, each of which must
   pass with no number adjusted: the complexity ratchet (`ToolPanelWdgt#_addNoSettle` stays
   under its ceiling of 15 because the cell's building is `_cellFor`), `check-part-edges` (no
   new edge: §9 risk 3), the dead-method gate (`_rosterAtToolExtents` is gone with its one
   caller), `check-method-categories` (`_cellFor` and `pictureForMyCell` each stand under a
   `#:` marker), the layering gate (`36/36 settling call(s) sanctioned`).
4. The follower of the new test, BEFORE any whole-suite run (§8): from `Fizzygum-tests`,
   `node scripts/run-sequence-headless.js SystemTest_macroEveryPieceOfArtIsMadeByItsRow SystemTest_macroAnalogClockInspectEdit > /tmp/followers.log 2>&1`.
   It exits 1 for the new test's two pictures, which have no reference yet; what it must show
   is `grep -c WORLD_INVENTORY_ /tmp/followers.log` printing 0.
5. The pictures. Capture ("A unit's pictures", above) the eight tests of
   `PLAN/prototype/results/u1-pictures.txt` (pass `--from=` and that file's absolute path in
   place of the names). Then `check-moved-references.js --unit=u1`: expect its last line to
   begin `OK — `, under a line that reads
   `expected: 48 pictures added (8 a new test's), 40 replaced` (8 tests).
6. LOOK at them. At dpr 1 under the mouse:
   - the new test's `image_1`: the Slides toolbar, two cells wide, and its twenty pieces laid
     out in three rows, each at its own size (a grey rectangle, a map pin, a speech bubble
     that says "hello", an explosion, a box, a plant, a scooter, a heart; the two logos, the
     vaporwave square and its sun; eight arrows);
   - its `image_2`: the rectangle's picture RED in its cell, the word "heart" beside the
     heart's lit cell, and two GREY rectangles, one beside the toolbar (the click) and one at
     (700, 400) (the drag);
   - the inspector pictures: a rectangle's member list with no `toolExtent` row, `toolName`
     right under `constructor` (in `…GreyedVerbsSayWhy` and `…ShowsAValueAsCode` the list
     stands one row higher around the same selected row);
   - `…RefusedToolCopyIsNotCarried` `image_1`: a toolbar of ONE cell, a rectangle in it, and
     the one rectangle the control drag carried out.
   Under a finger every hash is the mouse's but three: the new test's `image_2` (no name and
   no lit cell: a finger rests nowhere), its `image_1` (the three widest pieces of the second
   row stand a few pixels apart: a piece so wide that it would pass the desktop's left edge as
   it lifts beside the toolbar is carried by a point nearer its left side, which differs a
   little between the pointers) and `…DividerSizesOneColumn` `image_2`, which differed under a
   finger before this plan too.
7. Every axis: from the workspace root,
   `node Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/axis-matrix.js --tests-repo=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests --times=4 --at-once=6 SystemTest_macroEveryPieceOfArtIsMadeByItsRow > /tmp/u1-matrix.log 2>&1`
   in the background. Its last line: expect `AXIS MATRIX OK: 52 plays, 1 test(s) × 13 axes × 4`.
   Then the same program with
   `--times=2 --at-once=8` and
   `--from=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/results/u1-edited-tests.txt`
   (the kept tests this unit edits or whose picture it moves): expect
   `AXIS MATRIX OK: 338 plays, 13 test(s) × 13 axes × 2`.
8. The plants: `plant-check.js --unit=u1` (§8): expect
   `PLANT CHECK OK: 8 plants, each seen failing by its claim` (six plants; one of them is played
   on two tests, and the re-homed inspector plant makes eight rows).
9. The followers (§8), the new test then `SystemTest_macroAnalogClockInspectEdit`: under the
   mouse, under a finger, and each again with `--drive=script`. Exit 0 and no
   `WORLD_INVENTORY_` line each time. Then the whole suite under a finger at dpr 1, which no
   presuite leg plays (§8's row, about two minutes, in the background): `failed: 0`.
10. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in
    the background. Expect `PRESUITE EXIT=0 OK`.
11. Commit both repositories. Suggested messages:

    ```
    A toolbar's piece of art is a row of the product table

    The twenty pieces of art the Slides and Dashboards toolbars offer are
    rows of AuthoringProducts, as a text box is: a recipe and a size, and
    no face. A creator whose row has no face shows the product itself in
    its cell and lies over it as the cell's lid, so a click places the
    row's product and a drag carries one, and the cell's hover words are
    the row's name. The two rosters are lists of names. toolExtent leaves
    the twenty classes and the toolbar; the copying lid stands only over a
    widget a person put into a toolbar.

    Unit U1 of docs/plans/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md.
    ```

    ```
    Tests: every piece of art is made by its row

    A new test takes each piece of art of the Slides and Dashboards
    toolbars by a click and by a drag, holds that a cell gives its row's
    product whatever its picture shows, and shows the name a resting
    pointer is told. The tests that put a rectangle into a toolbar of
    their own say so; the inspector pictures of a rectangle's members
    follow the member it lost.

    Unit U1 of the stock-cells-as-product-rows plan (Fizzygum).
    ```

### U2. An overflow row is named as its cell is

Both repositories.

1. From the Fizzygum repository root: `git apply --check` then `git apply`, for
   `docs/plans/stock-cells-as-product-rows/patches/u2-fizzygum.patch`; from the Fizzygum-tests
   root, for `../Fizzygum/docs/plans/stock-cells-as-product-rows/patches/u2-tests.patch`.
   `git status --short` after it: Fizzygum, 2 lines `M`; Fizzygum-tests, 1 line `??` (`??` is
   the new test's folder, one line).
2. Read what you applied against Appendix B.2.
3. Build, as in U1. `BUILD EXIT=0 OK`.
4. The new test's follower before any suite run, as U1's step 4, with
   `SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes`: 0 `WORLD_INVENTORY_` lines.
5. The pictures: capture the one test of `PLAN/prototype/results/u2-pictures.txt`, the new one
   (pass `--from=` and the file's absolute path). `check-moved-references.js --unit=u2`: expect
   its last line to begin `OK — `, under a line that reads
   `expected: 4 pictures added (4 a new test's), 0 replaced` (1 test).
6. LOOK at them. At dpr 1 under the mouse, the new test's `image_1`: the Slides toolbar, one cell
   wide, at (300, 10), and over its lower half the menu "MORE TOOLS" of eleven rows, each with
   its tool's picture and then its name: "Fizzygum logo with text", "Vaporwave background",
   "Vaporwave sun", "Arrow N", "Arrow S", "Arrow W", "Arrow E", "Arrow NW", "Arrow NE",
   "Arrow SW", "Arrow SE". No row ends in "icon". The finger's hash is the mouse's at both
   densities.
7. Every axis, the new test, `--times=4 --at-once=6`: expect
   `AXIS MATRIX OK: 52 plays, 1 test(s) × 13 axes × 4`. This unit edits no kept test and moves
   no kept picture (§5.2), so it has no second matrix.
8. The plant: `plant-check.js --unit=u2`: expect
   `PLANT CHECK OK: 1 plants, each seen failing by its claim`.
9. The followers and the finger suite, as U1's step 9, with this unit's new test.
10. `fg presuite`, as U1's step 10: `PRESUITE EXIT=0 OK`.
11. Commit both repositories. Suggested messages:

    ```
    An overflow row is named as its cell is

    A toolbar's overflow menu names a hidden cell by the hover words of the
    cell's lid first, then by its tool's own. A piece of art's lid is its
    product's creator, so its row reads the product's name, the name its
    cell shows under the pointer.

    Unit U2 of docs/plans/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md.
    ```

    ```
    Tests: an overflow row names a piece of art as its cell does

    Unit U2 of the stock-cells-as-product-rows plan (Fizzygum).
    ```

### U3. Close: the audits, the notes, the one gauntlet

Fizzygum only, and docs only: after this unit's gauntlet NOTHING under `src/`, `buildSystem/`,
the tests or the harness may change. If something there must, the gauntlet is owed again.

1. Three audited-suite gates the presuite does not play, on every test the run added or
   touched (`PLAN/prototype/results/touched-tests.txt`, one name a line). From `Fizzygum-tests`,
   one after another, each in the background with its own log; the list is one
   comma-separated word, built in the same command:
   `L="$(paste -sd, ../Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/results/touched-tests.txt)"; node scripts/tier-naming-audit/tier-naming-gate.js --tests=$L`,
   then the same with `node scripts/notification-settle-audit/settle-gate.js` and
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exits 0 and ends on a line that
   begins `✓` and says `across 15 tests` (Appendix A.2 has the lines this authoring's runs
   printed); exit 2 means it measured nothing. They are run here so that a fault of theirs is
   met before the 50-minute run, not in it. A finding is a product fault of U1 or U2: stop and
   report it, never a baseline.
   The fourth such gate, `island-truth-gate.js`, is NOT run on this list: MEASURED, it exits 2
   on these fifteen tests alone (`INVALID — 15 test bucket(s) audited and not one kept buffer
   compared`), because none of them holds a turned island, which is what it compares. The
   gauntlet's `islandtruth` leg plays it over the whole suite.
2. D4: check that `docs/plans/products-as-tools-in-the-hand/` does not exist (the owner ruled
   the declined plan's folder deleted, and it was, before this run; it was never committed).
   If it is there, stop and report: do not delete it yourself.
3. `docs/BACKLOG.md`, by `docs/README.md`'s filing rules 2 and 5 (read them). Two open items
   close with this run, and a closed item is never ticked in that file (the docs gate fails a
   `- [x]` there): each moves VERBATIM into a new section of THIS plan, placed just before
   "## 12. References" and titled
   `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`, as `- [x]` beside how it
   closed (the commits of the units that did):
   - under this plan's own section, the line "Execute it, U1 to U3 …". The section's head line
     stays, with `archive/` for `plans/` and `✅ CLOSED <date>` for "AUTHORED … plan only", and
     so do the lines it files for later, as they are;
   - under `### plans/unification-survey-plan.md`, the `§5b` line; and that section's summary,
     where it says what of §5 has its plan, says §5 is done within today's behaviour (5a
     `archive/toolbar-rosters-as-data/`, 5b `archive/stock-cells-as-product-rows/`) and that
     pick-then-press is declined.
   Leave every other line of `BACKLOG.md` as it is.
4. `docs/plans/unification-survey-plan.md`, §5's STATUS paragraph: where it says 5b has its
   plan, not executed, it says 5b is DONE, with the date and the path this plan has once
   archived (see how §3's and §9's read). The header's STATUS sentence and §19's item 4 each
   say the same. `docs/plans/creation-and-templates-plan.md`: its head line and its row K4
   name this plan as "not executed": each says done, with the date and the archive path.
   Appendix B.3 has the words.
5. `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: its last line
   begins `OK — `.
6. The ONE gauntlet, with nothing else running on the machine (`pgrep -lf legacyScreenSaver`
   prints nothing: kill it if it does):
   `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in
   the background (about 50 minutes; peek at `/tmp/fg-gauntlet.verdict` every five minutes, no
   more). Expect `GAUNTLET EXIT=0 OK` and every leg PASS. If it is not green, stop and report:
   name each failing leg, its tally (`FAIL` or `FAIL(passed-alone)`, which is a fault to find
   and never a pass) and its kept log (`/tmp/fg-<leg>.parallel-fail.log`). Do not run the
   gauntlet again hoping it passes, and do not commit this unit.
7. The close, which the workspace's `.claude/skills/close-arc/SKILL.md` describes; read it,
   and where it differs from this step, this step stands (the run is unattended):
   - `git mv docs/plans/stock-cells-as-product-rows docs/archive/stock-cells-as-product-rows`;
     the status stamp at the top of this file (CLOSED, the date, each unit's commits in each
     repository, the gauntlet's verdict line); the `docs/archive/INDEX.md` line, shaped as its
     neighbours; an "As built" section of what this plan did not foresee, before the ledger.
   - The pointers to this plan's old path, outside its own folder: in both repositories,
     `git grep -n 'plans/stock-cells-as-product-rows'` prints the BACKLOG, survey and
     creation-note lines that name it: point each at the archive path, and any other doc line
     it prints. The new and the edited tests' `provenance` notes name the plan by its title,
     not its path: no test is edited here.
   - The memory note: the session's memory directory holds
     `products-as-tools-in-the-hand-arc.md` and its line in `MEMORY.md`. Update both: this
     plan is DONE, the commits, what it learnt that a later session would otherwise learn
     again.
   - `fg doc-narration` again (the moves changed docs): the same `OK — ` line.
   - Where the ritual asks for an END-OF-ARC REVIEW and to WAIT for approval: your final
     report IS the review, and this run's grant stands in place of the wait. Commit Fizzygum
     (one commit: the ledger, BACKLOG, the survey, the older note, the move, the stamp, the
     INDEX line), on the green gauntlet and the green `fg doc-narration`. Suggested message:

    ```
    Docs: every stock toolbar cell is a product row; the plan archived

    The audits are clean on every test the run touched and the gauntlet is
    green. The plan moves to the archive with its ledger; the backlog, the
    unification survey's section 5 and the creation note say what is done,
    what is declined and what is filed.
    ```
8. NEVER PUSH. Report: the commits of both repositories, the gauntlet's verdict line, anything
   that differed from this plan, and what the plan files for later.

---

## 8. Verification protocol (the commands)

`FG` stands for `/Users/davidedellacasa/code/Fizzygum-all/fg`, `ROOT` for
`/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/stock-cells-as-product-rows`. Write each path out in a command: a
shell variable does not outlive one command, and the working directory is not kept between
commands.

| What | Command | A pass reads |
|---|---|---|
| Where things stand | `FG status` | three repositories, the build FRESH or STALE, the test count |
| Build + every static gate | `FG build > /tmp/fg-build-run.log 2>&1` (background) | `/tmp/fg-build.verdict`: `BUILD EXIT=0 OK` |
| One test, one axis | from `Fizzygum-tests`: `node scripts/run-macro-test-headless.js SystemTest_<name>` with any of `--dpr=2`, `--pointer=finger`, `--drive=script`, `--browser=webkit`, `--clock=virtual`, `--speed=normal` | `TEST PASSED`, exit 0 |
| A unit's pictures, new and replaced | from `ROOT`: `sh Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp <names>`. It runs, per test, from `Fizzygum-tests`: `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with `--pointer=finger` | one line a test: `<name> mouse rc=0 finger rc=0` |
| The pictures that moved are the plan's | from `ROOT`: `node Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/check-moved-references.js --unit=uN` | last line begins `OK — ` |
| Every axis a leg plays, many times | from `ROOT`: `node Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=4 --at-once=6 <names>` for a unit's new test; `--times=2 --at-once=8 <names>` for the tests it edits | `AXIS MATRIX OK: <n> plays, <n> test(s) × 13 axes × <times>` |
| A unit's plants | from `ROOT`: `node Fizzygum/docs/plans/stock-cells-as-product-rows/prototype/unit-plants/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN` | `PLANT CHECK OK: <n> plants, each seen failing by its claim` |
| A test leaves the world as it found it | from `Fizzygum-tests`: `node scripts/run-sequence-headless.js <the new test> SystemTest_macroAnalogClockInspectEdit > /tmp/followers.log 2>&1`, then with `--pointer=finger`, then with `--drive=script`, then with both | exit 0, and `grep -c WORLD_INVENTORY_ /tmp/followers.log` prints 0 |
| A unit | `FG presuite > /tmp/fg-presuite-run.log 2>&1` (background) | `/tmp/fg-presuite.verdict`: `PRESUITE EXIT=0 OK` |
| The finger at dpr 1 (no presuite leg plays it) | from `Fizzygum-tests`: `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/finger.log 2>&1` (background) | its summary: `failed: 0  \|  gate-violations: 0` |
| The docs gate | `FG doc-narration` | last line begins `OK — ` |
| The run | `FG gauntlet > /tmp/fg-gauntlet-run.log 2>&1` (background, nothing beside it) | `/tmp/fg-gauntlet.verdict`: `GAUNTLET EXIT=0 OK`, 34 of 34 |

Rules of the road (each is in the workspace `CLAUDE.md`; these are the ones a run of this plan
trips over):

- A long operation is launched ONCE in the background with its output in a log, and waited for
  by its completion notice; peek at `/tmp/fg-<cmd>.verdict` at most every five minutes. Never
  pipe `fg` through `tail` or `grep`. `fg` runs one long operation at a time.
- While a build, a suite, a capture or a plant check runs, do not edit a source, a test or the
  build's inputs: the runners refuse a stale build (exit 2).
- A capture needs a FRESH build: build first, capture second.
- After any edit of a test, replay it on every axis (the axis matrix), not only the one that
  failed.
- LOOK at every new picture and every replaced one, on both pointers, a passing test's too
  (`fg visualise SystemTest_<name>` writes a page of a test's pictures; `fg diffpage <name>`
  shows a failing one against its reference).
- A plant that leaves its test passing is a finding: the rule is not in the tree, or nothing
  holds it.
- A new test that makes a widget destroys it. One left behind fails no line of its own test:
  it fails the tests that FOLLOW it in a suite run, each of which passes alone
  (`WORLD_INVENTORY_ESCAPED`), and a recapture's gate reads those as load. The follower proof
  (the table's row) is what sees it: run it before the first whole-suite run.
- Before a gauntlet: `pgrep -lf legacyScreenSaver` must print nothing (kill it if it does), and
  nothing else runs on the machine until its verdict.

What the presuite cannot see, and where this run could meet it: the real clock's cadence, dpr 2
past the rider, WebKit, the finger under WebKit, the seven audits, the script twins past dpr 1.
The axis matrix covers the first four for every new and edited test, unit by unit; U3 runs
three of the audits on the new and touched tests alone (`--tests=`; §7 says why not a fourth)
before the one gauntlet.

---

## 9. Risks

1. **A picture moves that no list names.** The likeliest place is an inspector's list of a
   widget's members: U1 takes one member (`toolExtent`) from twenty classes, and an inspector
   on a `RectangleWdgt` shows that list. Every such picture this authoring met is in §7's
   list, by hash. One that is not is a finding (§0.5 step 5): the tree differs from the one
   measured, or a member was added or removed that the patch does not touch. `ToolPanelWdgt`
   gains one member (`_cellFor`), `CreatorButtonWdgt` one (`pictureForMyCell`) and
   `ToolbarWdgt` loses one (`_rosterAtToolExtents`): no test's picture shows those lists
   (MEASURED, the whole suite on the unit's tree, §5.5).
2. **A file saved before this run with a Slides or a Dashboards toolbar in it.** Its art cells
   are saved as they were built: a picture under a copying lid. They load and work as they did
   (the copying lid stays in the tree), and hand out copies; a toolbar opened afresh has the
   new cells. No serialization obligation is taken (the owner's standing rule), and nothing is
   migrated. MEASURED (`prototype/probe-old-file.js`; a Slides toolbar saved by the build of
   `31ef8ea4` as a widget file and inside a world snapshot, opened on U1's build,
   `prototype/results/old-file-on-the-new-build.txt`): both open with no error and nothing
   said; the twenty art cells are a picture under a `GlassBoxTopWdgt`; a click on the saved
   heart gives a `HeartIconWdgt` 80 x 80, no template.
3. **A row names a class of another part.** READ (`buildSystem/parts.json`): the table is in
   the `authoring` part, which owns `src/authoring-icons` (eighteen of the twenty classes)
   and requires `app-kit` (`SpeechBubbleWdgt`); `RectangleWdgt` is core. The twenty `new`
   move from two roster methods of that part to its table's method, so no edge between parts
   is added, and `check-part-edges` passes unchanged. The `parts` and `apps` legs of the
   presuite hold the page where parts load on demand.
4. **A stock cell whose picture was restyled by a program** now hands out the row's product,
   not the restyled copy (D1, §5.4 N3). No test and no shipped code restyles one (READ: the
   only writers of a stock cell's tool are the toolbar's own layout).
5. **A capture on another machine or browser.** The reference pictures are the software
   canvas's, the same on every machine, and `check-moved-references.js` holds each capture to
   the hash this authoring measured. A hash that differs is a finding about the tree, not
   about the machine: stop and look.
6. **The owner changes an answer** after ruling. §6 says what each costs; D1 (b) and D3 (b),
   (c) say "stop and report".

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

### 10.1 Pick the cell, then press on a surface ("a product is a tool in the hand")

The survey's first answer for §5, agreed in principle on 2026-12-26, planned in full on
2026-12-27 (three code units, eight patches, nine new tests, proven on a scratch copy: units 1
and 2 with green presuites) and DECLINED by the owner the same day, before any execution, on
reading it in one sentence: "it has a discoverability issue. People don't understand that they
have to do that." A person who clicks "text box" and sees only the cell light up does not know
a second press is owed.

- For a MOUSE it can be made visible: the product itself on the pointer from the click on,
  following everywhere (a try page was built for it). For a FINGER nothing was found: a finger
  has no position between touches, so there is nowhere to show what waits, and a product shown
  at a place the system picks, waiting for a confirming tap, is today's click with one more
  step. One rule per pointer is two ways on devices that have both.
- What it would have removed that this plan does not: the creator's placement search
  (`_placeIntoMyHost`, `_placeForThePerson`, both `smartPlace`, both
  `acceptsSmartPlacedWidgets`). They are today's behaviour, which the owner keeps.
- Sizing a widget by drawing its box has a natural home where every cell is already picked and
  then drawn: the paint toolbox. That is filed under the marks plan ("any widget class drawn
  out by its box", `docs/BACKLOG.md`), and is not this plan's.
- To reopen: the owner's word, and an answer for the finger.

### 10.2 A click lands by the drop's own way in (`Widget.embed`)

The survey's §5 counted the creator's `smartPlace` as a second resolver of "where it lands"
beside the drop's, and this plan's authoring offered the owner "one route into a window".
Measured on today's build (§5.4), it does not hold within today's behaviour:

- On a slide and on a document, a text box placed by today's click and one handed to the
  window's receiver of drops by `embed`, at the place the click picks, are the same in every
  field but a timestamp (M2, and the slide's twin), and scale alike when the window is resized.
  Both end in the receiver's own `add`. So on the common surfaces there is nothing to see, and
  nothing to gain.
- In a window that is TURNED (30 degrees), `embed` wraps what arrives in an island that keeps
  it upright, which is right for a figure a person was holding and looking at. A widget a
  click has just made was never seen anywhere: today it stands in the page's plane and turns
  with it. By `embed` it would stand upright on a turned slide (M4, the two pictures of §5.4).
  That is a change a person can see, in the one place the two ways differ.
- It removes no method. The rule for WHERE a click lands (the centre of a slide; the end of a
  document, then scrolled into view) is today's behaviour, so both `smartPlace` stay as that
  rule whichever call they end in.
- MEASURED by the plant rail (`prototype/way-in-by-embed.js`, the whole suite on today's
  build): all 678 tests pass with the plant installed in each of the 8 shards, the 11 that run a
  `smartPlace` among them (5 the slide's, 8 the document's, 2 of them both, by the engine's
  coverage index, `fg whoruns`). None of those turns a window, so the suite cannot see the one
  difference: a unit that reopens this owes that test first.
- The owner ruled to leave the click's way in as it is (D3, 2026-12-27).

### 10.3 The click asks the drop's question

`acceptsSmartPlacedWidgets` (two one-line answers) restates what a drop is asked: is editing
on here, and is what arrives kept as a widget. The click could ask the drop's own
(`FrameWdgt.dropReceiverForPointsOnMyBody`, then `wantsDropOfChild` and
`keepsArrivalsAsPaint` of that receiver).

- MEASURED (§5.4, M1 and N1): on every window a person can open, about thirty kinds, the two
  questions give the same answer. Slides, Dashboards, Docs, Patch programming, a Generic panel
  and an elastic panel take a widget by either; a Draw window refuses by either (it keeps
  arrivals as paint); a window in view mode refuses by either; a plot, a palette, a calculating
  node, an empty window and a plain panel have no receiver; a Sheets window and a Fridge
  magnets window have a receiver that wants no text box.
- The docked click must ask BEFORE anything is made (`CreatorWdgt._placeIntoMyHost`, by its
  stated rule: a copy that is refused tells the person why, so nothing may be made that cannot
  be placed). The drop's question is asked of a payload. Asking it with no payload works for
  the receivers above only because their answers happen not to read it.
- A receiver of drops is not always a surface with a place for an arrival that has no point: a
  window around a scroll panel with a margin has a receiver that wants a text box and no
  `smartPlace` (N1, built by hand: no product has one). So "has a `smartPlace`" would stay as
  a second test, and the count of methods would not fall.
- The two answers already say they follow the drop ("a click ends in the same kind of result a
  drop would", `StretchableWidgetContainerWdgt`). They are short, measured equal, and local.
- The owner ruled to leave it (D3 (c), 2026-12-27).

### 10.4 A click drops the widget close to the hand

The owner's own variant of 2026-12-27 (a click gives the finished widget near the pointer,
unless the toolbar is docked), set aside by the owner on seeing today's rule beside it in one
table: "actually I like today's behaviour as is". Today's rule already places into the window
a person is working in, which near-the-pointer would not.

### 10.5 A glyph face for each piece of art

A creator with a face is the cell's tool and needs no lid, so twenty faces would make every
stock cell alike in structure too. READ, not built: eighteen of the twenty have an icon
appearance of their own (`HeartIconAppearance`, …) that a row could name as its `face`; a
`RectangleWdgt` and a `SpeechBubbleWdgt` have none. A creator's face is drawn in the toolbar's
glyph ink at the glyph size, so the cells would change their look, and two faces would be drawn
for this alone. The product as its own picture changes no pixel (§5.2).

### 10.6 The row only builds the Template; the copying lid still hands it out

The smallest form (D1's other answer): the roster lists names, the catalog makes each piece at
its row's size, and the toolbar seats it as a Template under a `GlassBoxTopWdgt` as today. It
removes `toolExtent` and the roster's `new`s and changes nothing a person can meet. It leaves
the stock cells with two ways to produce their widget (a recipe; a copy of a picture), and the
sixteen without a hover name unless a third place states one. The owner ruled for the row
(D1, 2026-12-27); the patches are not written for this form.

### 10.7 What earlier plans rejected, and this plan respects

- `docs/archive/toolbar-template-one-size-plan.md` §8: "Turn the Templates into creator
  classes" (twenty classes of boilerplate; removes the classless way to make a tool). This
  plan adds no class: a piece is a ROW, which 5a made possible after that ruling, and the
  classless way stays (§4.3). The same section's "state the sizes in the rosters" (ten sizes
  written twice): the sizes go to the TABLE, once, which both rosters name. "Make the size the
  class's birth size", "have the panel read the class's size" and "stop marking a cell's tool
  `isTemplate`": none is done here (the picture in an art cell is still marked a Template).
- The same section and the marks plan deferred joining the hand's two float arms (the
  Template arm, `ActivePointerWdgt.liftAsADragLifts`, which the snippets window and the
  magnets ride). No new evidence; out of this plan.
- `docs/plans/creation-and-templates-plan.md` (2026-07-18, design stage): its two creation
  primitives are "duplicate a template" and "run an assembler". After this plan a stock cell
  runs an assembler (its row's recipe) and a person's own tool duplicates a template: the two
  primitives, one per kind of cell. Its row K4 is updated to point here.

### 10.8 Smaller shapes tried or weighed

- **Write the product's name onto the picture** (so the overflow row needs no change): a field
  written on a product for its cell's sake, which a copy of the picture would carry out of the
  toolbar. The row's name is the creator's; the menu asks the lid (U2).
- **Give the faceless creator the cell's picture as a child of its own** (no lid): the cell's
  layout of a pictured tool (the mark box, the plate, the dimming) would be written a second
  time inside the creator.
- **Keep the cell-building inline in `_addNoSettle`**: MEASURED, the complexity ratchet fails
  (`ToolPanelWdgt#_addNoSettle: 20 (ceiling 15)`); the method had two jobs, so the cell's
  building is its own method (`_cellFor`), and no ceiling is raised.

---

## 11. Out of scope, and what is filed

**Filed in `docs/BACKLOG.md`, in this plan's section, when the plan was written** (U3 leaves
these two lines as they are; the section's head line follows the plan to the archive):

- **A person's own tool as a row.** A widget dropped into a toolbar would become a row its
  cell makes from, and the copying lid would go entirely: it needs a saved table of a
  person's rows, a name for each and a copy as the recipe. A follow-on, not started.
- **A recapture's gate reads a leak's victims as load.** `scripts/recapture.js` re-plays each
  failing test of its completeness suite alone and, when it passes, counts it "infra flake,
  ignored". A test that leaves a widget behind makes every later test of its shard fail its
  inventory check, and each of those passes alone: this authoring met dozens of them, read
  as load, until the suite's own `RULES fired: WORLD_INVENTORY_` line was read. The gate
  could name a `WORLD_INVENTORY_` token as what it is. Low to medium; reachable only by a
  test's author.

**Filed before, and kept:** a widget of any class drawn out by its box (the marks plan's
line in `docs/BACKLOG.md`), which now says that for a toolbar's products the owner declined
it (§10.1).

**Left as it is, nothing owed:**

- **`toolName` on four classes.** After U1 it names a rectangle, a map pin, a speech bubble or
  an explosion only where a person put one into a toolbar of their own. It is the copying
  lid's one source of a name.
- **The hand's two float arms** (§10.7): deferred by two earlier plans; no new evidence.

---

## As built (2026-12-27): what the plan did not foresee

**The code landed as planned.** Each of the four patches applied unedited from its repository's root, with the file
counts §7 states and the insertions and deletions of the proving clones' commits (A.2), and no gate asked for a
number. Every figure a unit asks to compare was the one given: the pictures by their hashes (48 added, 40 of them
replacing one, in U1; 4 added in U2), the nine plants, each failing by its claim, the three axis matrices (52, 338 and
52 plays), the eight followers with no `WORLD_INVENTORY_` line, the finger suite of each unit (660 and 661 tests, no
failure), the three audits of U3 on the 15 touched tests. No other picture moved and no test failed. Nothing was
stopped on. What follows is the rest.

**Side by side, where §7 plays one after another.** To shorten the waits, the eight captures of U1 ran at once, one `capture-both.sh` per test; the matrices, the plants, the followers and the finger suite of a unit
ran in three lanes of 15 browsers together; the three audits ran at once, 5 shards each. The commands, the tests and
the number of plays are §7's. The presuites and the gauntlet ran with nothing beside them.

**One sentence of §7 is looser than its picture.** U1's step 6 says that in `…GreyedVerbsSayWhy` and `…ShowsAValueAsCode`
the member list "stands one row higher around the same selected row". The same row is selected in both; in the second it
stands higher than before, in the first a little LOWER (one more row, `paddingRight`, shows above it). The hashes are
the measured ones.

**The new tests name the plan's folder.** §7's U3 says the tests' `provenance` notes name the plan by its title. The two
new tests' notes name `docs/plans/stock-cells-as-product-rows`, the path it had that day. They are dated notes
of history and no test changes after the gauntlet, so they are left as they are, as 5a's close left one.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3682 s. Nothing under `src/`, `buildSystem/`, the tests or
the harness changed after it. The presuites closed U1 in 403 s and U2 in 366 s.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The section's own paragraph, as it stood there: AUTHORED 2026-12-27, plan only, written to run cold; its edits are proven on a scratch copy of both repositories and stand beside it as patches. Today's behaviour stays: a click on a cell places its product, a drag out of it carries one. Pick-then-press, the survey's first answer for 5b, is DECLINED by the owner (its §10.1). Its four decisions (its §6) are RULED by the owner (2026-12-27), each the recommended answer, which is what the patches are.

- [x] Execute it, U1 to U3 (its decisions are ruled): the twenty art cells become product rows, each made by its row's creator, which lies over the product's picture as the cell's lid; an overflow row is named as its cell is; `toolExtent` goes; the copying lid stays over a person's own tool only. — CLOSED 2026-12-27: U1 is Fizzygum `71e3428b` with Fizzygum-tests `3bf69c8593`, U2 is Fizzygum `56f6937c` with Fizzygum-tests `13a8013a49`, and U3 is the commit that archives this plan.

Under `plans/unification-survey-plan.md`:

- [x] ⛔ §5b (owner 2026-12-27: pick-then-press DECLINED, today's click and drag stay): what remains, the art cells as product rows, has its plan, its decisions ruled (the section above); 5a done (`archive/toolbar-rosters-as-data/`) — CLOSED 2026-12-27 by the same commits, within today's click and drag; pick-then-press declined by the owner 2026-12-27 (§10.1).

---

## 12. References

- The survey: `docs/plans/unification-survey-plan.md` §5 (5a done; this plan is what remains
  of 5b within today's behaviour).
- 5a: `docs/archive/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md` (the product
  tables, `ProductCatalog`, the one `CreatorButtonWdgt`).
- `docs/archive/toolbar-template-one-size-plan.md` (the lid as a creator; `toolExtent`; its
  §8 rulings, weighed in §10.7).
- `docs/plans/creation-and-templates-plan.md` (the two creation primitives; its row K4).
- `docs/architecture/toolbars.md` (present tense: §1 a cell, §6 products as data; U1 and U2
  edit it).
- `docs/architecture/transforms.md` (islands; why `embed` wraps a figure for a turned
  receiver, §10.2).
- `Fizzygum-tests/CLAUDE.md` (the axes, the follower proof, the plant rail);
  `src/macros/MACRO-PATTERNS.md`.
- Source, all under `Fizzygum/src/`: `app-kit/ProductCatalog.coffee`,
  `app-kit/CreatorWdgt.coffee`, `app-kit/CreatorButtonWdgt.coffee`,
  `app-kit/GlassBoxTopWdgt.coffee`, `app-kit/ToolPanelWdgt.coffee`,
  `app-kit/ToolbarWdgt.coffee`, `app-kit/OverflowChevronButtonWdgt.coffee`,
  `GlassBoxBottomWdgt.coffee`, `authoring/AuthoringProducts.coffee`,
  `authoring/SlidesToolbarWdgt.coffee`, `authoring/DashboardsToolbarWdgt.coffee`,
  `authoring/StretchableWidgetContainerWdgt.coffee`, `authoring/DocumentViewportWdgt.coffee`,
  `basic-widgets/Widget.coffee` (`embed`, `wantsDropOfChild`).

---

## Appendix A. The prototype, the proof and their runs

### A.1 What stands beside this plan

```
stock-cells-as-product-rows/
  stock-cells-as-product-rows-plan.md     this file
  patches/
    u1-fizzygum.patch  u1-tests.patch     unit 1, one patch per repository
    u2-fizzygum.patch  u2-tests.patch     unit 2
  new-test/                               the two new tests' sources, for reading (the tests patches carry them)
  prototype/
    capture-both.sh                       a unit's pictures: each test under a mouse, then a finger, both densities
    check-moved-references.js             the pictures that moved are the plan's, hash by hash (--unit=u1|u2)
    derive-moved-references.js            how results/moved-references-*.json was written from the proving clones
    axis-matrix.js                        a test on each of the thirteen axes a leg plays, many times
    unit-plants/                          plant-check.js, plant-table.js, make-unit-plants.js and the plants
    probe-art-names.js                    each piece of art: its lid, its hover words, its overflow row, what a click gives
    probe-old-file.js                     a toolbar saved by one build, opened by another
    probe-pictures.js                     the overflow menu and a hover, as pictures (the review page's)
    probe-way-in.js  probe-way-in-2.js    §5.4: M1 to M4, N1 to N3 (today's build, no source change)
    probe-turned-picture.js               §5.4: the two pictures of a turned window
    way-in-by-embed.js                    §10.2's page plant: a click sent in by Widget.embed, for the whole suite
    results/                              every probe's output, the lists the steps name, the moved-reference tables
```

Every program finds the tests repository beside the `Fizzygum` folder above it. None changes a
source: a probe drives a built page, a plant rides `--prelude=`.

### A.2 How the edits were proven, and every run's line

The proving workspace was a scratch copy of both repositories at `31ef8ea4` / `f69d341392`
(real git clones under `Fizzygum-tests/.scratch/`, their own build, their own `fg` with its
own temp directory), each unit committed and tagged there (`u1`, `u2`).

**U1: the recapture's completeness runs (`recapture.js`, the mouse then a finger)**

```
gate: full suite dpr1 (parallel) ... (243 s) 0 failures — green
gate: full suite dpr2 (parallel) ... (253 s) 0 failures — green
VERDICT: ✅ RECAPTURE COMPLETE — the full suite is GREEN at every recaptured density.
gate: full suite dpr1 (parallel) ... (328 s) 0 failures — green
gate: full suite dpr2 (parallel) ... (338 s) 0 failures — green
VERDICT: ✅ RECAPTURE COMPLETE — the full suite is GREEN at every recaptured density.
```

**U1: plants**

```
PLANT CHECK OK: 8 plants, each seen failing by its claim
```

**U1: axes and followers**

```
axis matrix, new: rc=0 AXIS MATRIX OK: 52 plays, 1 test(s) × 13 axes × 4
axis matrix, edited: rc=0 AXIS MATRIX OK: 338 plays, 13 test(s) × 13 axes × 2
follower mouse-events: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-events: rc=0 WORLD_INVENTORY_ lines: 0
follower mouse-script: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-script: rc=0 WORLD_INVENTORY_ lines: 0
CHECKS u1 DONE
```

**U1: the docs gate, the presuite, the commit**

```
doc-narration rc=0 OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 423 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(204s) dpr1:PASS(123s) script:PASS(177s) apps:PASS(118s) p
committed and tagged u1: Fizzygum 083065cb ( 31 files changed, 157 insertions(+), 205 deletions(-)), Fizzygum-tests 9f01102356 ( 194 files changed, 321 insertions(+), 145 deletions(-)); status: 0 / 0
derive-moved-references rc=0 entries: 48 48 pictures added, 40 of them replacing one 
art names on the u1 build: rc=0 34 lines
CLOSE u1 DONE
```

**U2: apply, build, follower, the whole suite before the capture**

```
applied: Fizzygum  M docs/architecture/toolbars.md  M src/app-kit/OverflowChevronButtonWdgt.coffee  | Fizzygum-tests ?? tests/SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes/ 
build rc=0 BUILD EXIT=0 OK (2026-12-27 18:29:46) | layering: 36/36 settling call(s) sanctioned
the new test's follower before any capture: rc=1 WORLD_INVENTORY_ lines: 0
the whole suite on the source edit, no capture yet: rc=1
wall-clock: 2.47 min  |  tests: 680  |  failed: 1  |  gate-violations: 0  |  shards complete: 16/16   macroOverflowRowNamesAPieceOfArtAsItsCellDoes | picture 1 
U2 START DONE
```

**U2: plant**

```
PLANT CHECK OK: 1 plants, each seen failing by its claim
```

**U2: axes and followers**

```
axis matrix, new: rc=0 AXIS MATRIX OK: 52 plays, 1 test(s) × 13 axes × 4
follower mouse-events: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-events: rc=0 WORLD_INVENTORY_ lines: 0
follower mouse-script: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-script: rc=0 WORLD_INVENTORY_ lines: 0
CHECKS u2 DONE
```

**U2: the docs gate, the presuite, the commit**

```
doc-narration rc=0 OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 423 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(156s) dpr1:PASS(214s) script:PASS(134s) apps:PASS(117s) p
committed and tagged u2: Fizzygum b8d26d02 ( 2 files changed, 10 insertions(+), 6 deletions(-)), Fizzygum-tests 836e10bd2b ( 10 files changed, 80 insertions(+)); status: 0 / 0
derive-moved-references rc=0 entries: 4 4 pictures added, 0 of them replacing one 
art names on the u2 build: rc=0 34 lines
CLOSE u2 DONE
```

**On U2's tree: the patches, the finger suite, the audits**

```
patches rc=0 PATCHES PROVED: u1 u2 reproduce the proving clones' trees
after pictures rc=0 hover.png overflow.png 
the whole suite under a finger, dpr 1, on u2: rc=0 wall-clock: 1.62 min  |  tests: 661  |  failed: 0  |  gate-violations: 0  |  shards complete: 8/8
audits: 3 of 4 exit 0
POST U2 DONE
touched tests: 15
island-truth-gate rc=2 islandtruth-gate: INVALID — 15 test bucket(s) audited and not one kept buffer compared: the prelude asked nothing (no island held a current buffer, or the cache was off throughout).
✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 15 tests; [K]-positive coverage reported above.
✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 15 tests.
✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout schedules during paint across 15 tests.
```

**The one gauntlet (its verdict line, wrapped)**

```
GAUNTLET EXIT=0 OK — static:PASS(204s) dpr1:PASS(479s) script:PASS(349s) apihold:PASS(501s)
dpr2:PASS(525s) webkit:PASS(595s) apps:PASS(125s) parts:PASS(99s) menusweep:PASS(33s)
pinsweep:PASS(10s) graph:PASS(17s) selftests:PASS(2362s) paint:PASS(499s) tiernaming:PASS(504s)
settle:PASS(1094s) capstone:PASS(518s) refs:PASS(161s) revisits:PASS(527s) census:PASS(14s)
serialization:PASS(165s) storage:PASS(486s) islandtruth:PASS(491s) vmtruth:PASS(494s)
finger:PASS(713s) dpr2-script:PASS(325s) webkit-script:PASS(370s) paint-script:PASS(275s)
tiernaming-script:PASS(326s) settle-script:PASS(947s) capstone-script:PASS(360s)
revisits-script:PASS(405s) storage-script:PASS(401s) islandtruth-script:PASS(387s)
vmtruth-script:PASS(320s) total=3852s (2026-12-27 19:51:58)
```

**The patches reproduce those trees.** `patches/` was cut from the tags, applied to a fresh
checkout of the base commits and compared with each tag: after U1's two patches the checkout
differs from the tag `u1` in 0 files of Fizzygum and 0 of Fizzygum-tests outside the reference
pictures (176 reference files differ: the pictures and their records, which a patch does not
carry and the captures write); after U2's, 0 and 0 against `u2` (8 more reference files). Last
line: `PATCHES PROVED: u1 u2 reproduce the proving clones' trees`.

**The executor's steps were rehearsed from the patches** on a third copy, clones at the two base
commits, each unit in the order §7 gives: its two patches applied, the build, the new test's
follower before any capture (0 `WORLD_INVENTORY_` lines), the unit's pictures captured by
`capture-both.sh`, and then the tree compared with the proving clone's tag: the same in every
source, every test's text and every reference file, byte for byte. Then
`check-moved-references.js` (`OK`), the unit's plants, the four followers, the new test twice on
each of the thirteen axes, and `fg presuite`: green, both units. Not replayed there, the tree
being the tag's: the edited tests' matrix and the finger suite. Each stage's line:

```
[u1]
the tags held to: Fizzygum u1 083065cb, Fizzygum-tests u1 9f01102356
applied. git status --short, Fizzygum:   31 M  | Fizzygum-tests:    1 ??   16 M 
build rc=0 BUILD EXIT=0 OK (2026-12-27 19:53:10)
the new test's follower before any capture: rc=1 (1 = its pictures have no reference yet), WORLD_INVENTORY_ lines: 0
captures: 8 test(s); not 'mouse rc=0 finger rc=0': none
against the tag u1, Fizzygum: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
against the tag u1, Fizzygum-tests: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
the tree is the tag u1's in every source, test text and reference name: YES
check-moved-references rc=0 OK — the references that moved are the ones measured, each with its hash, and no other
plants rc=0 PLANT CHECK OK: 8 plants, each seen failing by its claim
follower mouse-events: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-events: rc=0 WORLD_INVENTORY_ lines: 0
follower mouse-script: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-script: rc=0 WORLD_INVENTORY_ lines: 0
axis matrix, the new test twice per axis: rc=0 AXIS MATRIX OK: 26 plays, 1 test(s) × 13 axes × 2
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(211s) dpr1:PASS(129s) script:PASS(190
committed: Fizzygum f919c1d3, Fizzygum-tests cbff06f2e7; REHEARSAL u1 DONE
[u2]
the tags held to: Fizzygum u2 b8d26d02, Fizzygum-tests u2 836e10bd2b
applied. git status --short, Fizzygum:    2 M  | Fizzygum-tests:    1 ?? 
build rc=0 BUILD EXIT=0 OK (2026-12-27 20:24:09)
the new test's follower before any capture: rc=1 (1 = its pictures have no reference yet), WORLD_INVENTORY_ lines: 0
captures: 1 test(s); not 'mouse rc=0 finger rc=0': none
against the tag u2, Fizzygum: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
against the tag u2, Fizzygum-tests: 0 file(s) differ in name or text, 0 reference file(s) of the same name differ in bytes
the tree is the tag u2's in every source, test text and reference name: YES
check-moved-references rc=0 OK — the references that moved are the ones measured, each with its hash, and no other
plants rc=0 PLANT CHECK OK: 1 plants, each seen failing by its claim
follower mouse-events: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-events: rc=0 WORLD_INVENTORY_ lines: 0
follower mouse-script: rc=0 WORLD_INVENTORY_ lines: 0
follower finger-script: rc=0 WORLD_INVENTORY_ lines: 0
axis matrix, the new test twice per axis: rc=0 AXIS MATRIX OK: 26 plays, 1 test(s) × 13 axes × 2
presuite rc=0 PRESUITE EXIT=0 OK — static:PASS(139s) dpr1:PASS(216s) script:PASS(134
committed: Fizzygum 0ba5ae40, Fizzygum-tests 45e619f3c9; REHEARSAL u2 DONE
```

### A.3 The plants: one per piece, each with the claim it fails

A plant is a page script that takes ONE piece of the design away; its test must then fail by a
line that names the piece (`plant-check.js` requires the plant's own "installed" line, exit 1,
and the claim's words in a FAIL line).

| Plant (`prototype/unit-plants/`) | What it takes away | The test | The claim that fails |
|---|---|---|---|
| `u1-art-is-copied-from-its-picture` | the creator of a piece of art hands out its cell's copy of the picture, as a Template's lid did | `…EveryPieceOfArtIsMadeByItsRow` | "with the picture in the cell made red, a click and a drag each give one rectangle in the colour its row makes it in" |
| `u1-art-row-at-another-size` | the "heart" row states 90 x 90 | the same | the Slides toolbar's line (a heart of 90 x 90) |
| `u1-art-has-no-hover-words` | a piece of art's lid is given no hover words | the same | the Slides toolbar's line (each cell reads "undefined") |
| `u1-art-cell-shows-no-picture` | `pictureForMyCell` answers nothing: the creator is the cell's tool and paints nothing | the same | the premise: twenty cells of art, twenty shown (found 0) |
| `u1-a-roster-name-dropped` | `_creatorsOf` leaves "heart" out | the same | the premise (found 19) |
| `u1-persons-tool-gets-no-lid` | a widget a person puts into a tool panel gets no copying lid | `…ToolCellHandsOutOneSizeHoweverTaken` | "a drag out of the second toolbar lands one more speech bubble" |
| the same plant | | `…RefusedToolCopyIsNotCarried` | "the person is told why, once" |
| `u1/inspector--a-growing-list-moves-its-rows` | the fault `…InspectorBodyStandsBelowItsLists` exists to catch (a member list that grows moves its rows), planted to show the test still sees it with its reworked steps | `…InspectorBodyStandsBelowItsLists` | "A LIST THAT GROWS KEEPS ITS ROWS WHERE THEY WERE BUILT" |
| `u2-overflow-row-named-by-the-tool` | the overflow menu names a row by its tool, as before U2 | `…OverflowRowNamesAPieceOfArtAsItsCellDoes` | "each row is named as a pointer resting on its cell is told" |

MEASURED (`plant-check.js`, each plant's "installed" line, exit 1 and the claim's words in a
FAIL line): `PLANT CHECK OK: 8 plants, each seen failing by its claim` on U1's tree and
`PLANT CHECK OK: 1 plants, each seen failing by its claim` on U2's.

---

## Appendix B. What each patch changes, file by file

For reading against what you applied, and for making the change by hand if a patch does not
apply. Paths are relative to each repository's root.

### B.1 `u1-fizzygum.patch` (31 files, 157 lines added, 205 removed) and `u1-tests.patch` (18 files, 273 lines added, 105 removed)

**Source.**

- `src/authoring/AuthoringProducts.coffee`: twenty rows after "elastic panel", one line each,
  `"<name>": {extent: (new Point w, h), make: (-> new <Class>)}`, in the Slides toolbar's
  order (rectangle 200 x 130; map pin 35 x 50; speech bubble 130 x 100; explosion, scratch
  area, flora, scooter, heart 80 x 80; Fizzygum logo, Fizzygum logo with text 140 x 140;
  vaporwave background 320 x 320; vaporwave sun 140 x 140; arrow N, S, W, E, NW, NE, SW, SE
  80 x 80). "explosion" makes a `DestroyIconWdgt`. The header says the table holds them.
- `src/app-kit/ProductCatalog.coffee`: one line in the header's list of what a row holds: a
  row with no `face` is pictured in its cell by the product itself.
- `src/app-kit/CreatorButtonWdgt.coffee`: `createAppearance` answers a face only where the row
  has one (`new Face @, WorldWdgt.theme.toolbarGlyph  if Face?`); new `pictureForMyCell`
  (`@_createWidgetToBeHandled()  unless @_row().face?`), under the class's `#:` marker for a
  cell's own facts; the header says the two kinds of row.
- `src/app-kit/ToolPanelWdgt.coffee`: in `_addNoSettle`, the tool is asked for its cell's
  picture; where it answers one, the picture is the cell's tool and the creator its lid. The
  cell's building moves out to `_cellFor tool, lid` (the code that stood inline, unchanged in
  what it does for a tool with no lid of its own: the bottom, its `toolOwnExtent`, the
  `GlassBoxTopWdgt` with the tool's `toolName ? toolTipMessage`, the cell's place and size).
  The comments above each say so.
- `src/app-kit/ToolbarWdgt.coffee`: `_rosterAtToolExtents` goes with its comment; the build
  adds `@_toolbarItems()` as they are; `_addRosterCellNoSettle` no longer applies a
  `toolExtent`, and its comment loses that clause.
- `src/authoring/SlidesToolbarWdgt.coffee`, `src/authoring/DashboardsToolbarWdgt.coffee`:
  `_toolbarItems` is `@_creatorsOf [...]`, the names in the old order; the comment about
  Templates at their class's size goes.
- The twenty classes: the `toolExtent: new Point …` line and its comment go
  (`src/basic-widgets/RectangleWdgt.coffee`, `src/app-kit/SpeechBubbleWdgt.coffee`, eighteen
  under `src/authoring-icons/`). On the four that state a `toolName`, its comment says whose
  lid shows it now.
- `src/GlassBoxBottomWdgt.coffee`, `src/app-kit/GlassBoxTopWdgt.coffee`: comments only (what a
  lid can be; whose lid the copying one is).

**Docs.**

- `docs/architecture/toolbars.md`: §1 (a cell; one way out of a cell: a stock cell gives its
  row's product, a person's own tool a copy), §6 (the art is rows; a row with no face), and
  the two recipes ("a creator", "a Template": the second is now "a widget a person puts into
  a toolbar", and loses its `toolExtent` sentence).
- `src/macros/MACRO-PATTERNS.md`: the pattern for dragging a tool out of a toolbar (the press
  lands on the cell's lid, a creator of either kind), and the note on `RectangleWdgt`'s own
  members (one fewer).

**Tests.**

- New: `SystemTest_macroEveryPieceOfArtIsMadeByItsRow` (Appendix C.1).
- `SystemTest_macroInspectorBodyStandsBelowItsLists`, `…DividerSizesOneColumn`,
  `…BodyBesideIsTheSetsLastColumn`, `…MemberClickOpensItsEditorBelowTheLists`,
  `…TakenOutLeavesNoStraySplitter`: each inspects a `RectangleWdgt` and named its member
  `toolExtent`; each now names `toolName` or counts one member fewer, in its steps, its
  expected values and its words. The first two also have pictures that move.
- `SystemTest_macroRefusedToolCopyIsNotCarried`: its subject is the COPYING lid (a copy that
  is refused is told and not carried), so its fixture is now a toolbar of a person's own with
  one rectangle in it, where it was the Slides toolbar's rectangle cell. The refused drag ends
  on the message it raises, with that premise asserted. One picture moves.
- `SystemTest_macroToolCellHandsOutOneSizeHoweverTaken`,
  `SystemTest_macroTemplateDraggedOutOfToolbarInflates`,
  `SystemTest_macroEveryCreatorMakesItsProduct`: words only (comments, `intent`, `assertions`,
  `provenance`): what a stock cell gives is made by its row. No step, no expected value.
- Pictures only: `SystemTest_macroInspectorGreyedVerbsSayWhy`, `…ShowsAValueAsCode`,
  `…OpensInsideAPhoneDesktop`, `…OpensInsideATabletDesktop` (an inspector on a rectangle, its
  member list one row shorter). The patch does not carry pictures: the captures write them.

### B.2 `u2-fizzygum.patch` (2 files, 10 lines added, 6 removed) and `u2-tests.patch` (2 files, 76 lines added, 0 removed)

- `src/app-kit/OverflowChevronButtonWdgt.coffee`, `actOnClick`: the label's chain starts with
  `cell.lid?.toolTipMessage`; the comment above it says why.
- `docs/architecture/toolbars.md`: one sentence in the paragraph on hidden tools.
- New test: `SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes` (Appendix C.2).
- No kept test is edited and no kept picture moves (§5.2).

### B.3 U3's words

**`docs/BACKLOG.md`** and **this plan's ledger**: §7 U3 step 3 says which two lines move and
where. The ledger section, as it is added to this file (fill the commits):

> ## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)
>
> - [x] (the "Execute it, U1 to U3 …" line, verbatim) — DONE <date>: U1 `<sha>` / `<sha>`, U2
>   `<sha>` / `<sha>`, U3 `<sha>` (Fizzygum / Fizzygum-tests).
> - [x] (the survey section's `§5b` line, verbatim) — DONE by the same units, within today's
>   click and drag; pick-then-press declined by the owner 2026-12-27 (§10.1).

In `docs/BACKLOG.md`, the section of `archive/toolbar-template-one-size-plan.md` says a copy
comes "at the size the tool came into the cell at (its class's `toolExtent`, the owner's
Candidate B)": that member is gone. The words in brackets become "(for a toolbar's own piece
of art, its product row's size, `archive/stock-cells-as-product-rows/`; the owner's Candidate
B)". With U3's step 3 done, `git grep -n toolExtent -- docs ':!docs/archive'` prints lines of
this plan's own folder only.

**`docs/plans/unification-survey-plan.md`, §5's STATUS**: "What remains of 5b within that HAS
ITS PLAN (not executed)" becomes "What remained of 5b within that is DONE (<date>), by its own
plan, `docs/archive/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md`"; the
rest of the paragraph stays. The header's STATUS sentence ("has its plan, not executed") and
§19's item 4 ("planned the same day, not executed") each say done, with the date.

**`docs/plans/creation-and-templates-plan.md`**: its head line's
"(`stock-cells-as-product-rows/`, not executed)" becomes
"(`archive/stock-cells-as-product-rows/`, done <date>)"; row K4's path gains `archive/`.

---

## Appendix C. The two new tests

Both are in the tests patches as text (two files each); their pictures are captured by the
executor and held to the hashes of `prototype/results/moved-references-uN.json`. Copies of
their sources stand in `new-test/` for reading.

### C.1 `SystemTest_macroEveryPieceOfArtIsMadeByItsRow` (U1)

**What it holds.** Every piece of art of the Slides toolbar (twenty) and of the Dashboards
toolbar (ten) comes out of its cell as its row makes it, by a click and by a drag, at the
row's size, no template; a cell gives its row's product whatever its picture shows; a pointer
resting on a cell is told the row's name.

**How.** A Slides toolbar in a floating window on a desktop with no other window, the window
made two cells wide (120 x 760) so that all twenty cells of art show (as a strip one cell
wide, the test screen's height leaves eleven behind the chevron). Its premise is asserted
first: twenty cells whose lid is a `CreatorButtonWdgt`, twenty shown. A subroutine
(`takeEachPieceOfArtOut_InputEvents_Macro`) clicks each cell, notes what landed on the desktop
(class, size, number of widgets inside, template or not) and destroys it; then drags each cell
to a place of its own, and answers one line: each cell by its hover words with the one thing
both gestures made, or what each made where they differ. Picture 1. Then the picture in the
rectangle's cell is made red by a program; a click on the cell and a drag out of it must each
give one rectangle in the colour the row makes one in (the test makes one by the catalog to
read that colour, and destroys it). The pointer then rests on the heart's cell: the tip's
words are "heart" and its raiser is the cell's lid (under a finger, which rests nowhere, no
tip: the assertion asks `world.hand.pointerCanRest()`). Picture 2. Then the Dashboards
toolbar, the same way.

**Its pictures.** Two, under each pointer at each density (eight references). `image_1`: the
Slides toolbar and its twenty pieces of art laid out by the drags, each at its own size.
`image_2`: the toolbar with its rectangle's picture red and the heart's name by the heart's
cell; the two grey rectangles the red cell gave. Under a finger `image_2` has no name and no
lit cell, and in `image_1` the three widest pieces of the second row stand a few pixels from
where the mouse leaves them (U1 step 6 says why); the hashes are in
`prototype/results/moved-references-u1.json`.

**Its plants** (Appendix A.3): five of the six `u1-*` plants each fail it by a claim of its
own. The sixth (a person's own tool gets no copying lid) is held by two kept tests,
`…ToolCellHandsOutOneSizeHoweverTaken` and `…RefusedToolCopyIsNotCarried`.

### C.2 `SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes` (U2)

**What it holds.** In a toolbar's overflow menu, the row of a piece of art reads the name its
cell shows on hover.

**How.** A Slides toolbar in a window that hugs it, one cell wide, at (300, 10): the cells
that do not fit the test screen's height stand behind the chevron. The premise is asserted
first: which cells are hidden, by their lids' hover words. A click on the chevron; the menu's
rows must read those same words, each capitalised as a row is
(`CommandPanelWdgt.rowLabelOfValue`). Picture 1. A click on the "Arrow SE" row places one
arrow, 80 x 80, and puts the menu away. The test destroys what it made.

**Its pictures.** One, under each pointer at each density (four references; a finger's hash is
the mouse's): `image_1`, the toolbar and its open overflow menu, eleven rows from "Fizzygum
logo with text" to "Arrow SE".

**Its plant:** `u2-overflow-row-named-by-the-tool` (the menu names a row by its tool, as
before U2) fails its rows' line.

---

## Appendix D. Start prompt for the executing session

Paste this as the first message of a fresh session (Opus) whose working directory is
`/Users/davidedellacasa/code/Fizzygum-all`.

```
Execute, cold, the plan at
  Fizzygum/docs/plans/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md
("Every stock toolbar cell is a row of the product table"). Use the execute-plan-tier skill.

I have ruled its four decisions (its §6): D1 (a), D2 (a), D3 (a), D4 (a). The patches are
those answers, and D4 is already done. Nothing is left to ask me before you start.

Read first, in this order: the workspace CLAUDE.md, Fizzygum/CLAUDE.md,
Fizzygum-tests/CLAUDE.md, then the plan from its head to the end of its §9. Read an appendix
when a step names it. Then run /Users/davidedellacasa/code/Fizzygum-all/fg status and check
it against the plan's §0.5 step 1: Fizzygum at 31ef8ea4, Fizzygum-tests at f69d341392, both
clean but for the plan's own files (the plan's folder, and three notes under Fizzygum/docs
that its authoring edited). If either repository has moved, or anything else is uncommitted,
stop and tell me.

What the plan is: the twenty pieces of art of the Slides and Dashboards toolbars become rows
of the product table, each made by its row's creator, which lies over the product's picture
as its cell's lid (U1); a toolbar's overflow menu names such a cell as its hover does (U2);
then the audits, the notes and one gauntlet (U3). Today's behaviour stays: a click on a cell
places its product, a drag out of it carries one. The edits are PATCHES beside the plan,
proven to reproduce a tree that passed every gate. You apply them, build, capture the
pictures the plan lists, check each against the plan's hashes, look at them, run the plants,
the axes and the followers, then the unit's gate.

Grants for this run:
- Commit the plan's own files first (docs only), as one commit of Fizzygum.
- Commit each unit, one commit per repository, when its gate is green: U1 and U2 on
  `fg presuite`, U3 on `fg gauntlet` and `fg doc-narration`. Use the plan's suggested
  messages (git commit -F <file>, never a message with backticks on the command line), each
  ending with your attribution lines.
- Capture the reference pictures the plan lists for a unit, and no other.
- Archive the plan and update the notes as U3 says, and update the memory note.
- NEVER push. NEVER raise a ceiling, edit a baseline or a gate, or capture a picture the plan
  does not list: each of those is a finding. Stop and tell me.

How to work: run straight through the three units without asking. Tell me the expected time
at the start. Every long operation goes in the background with its output in a log; wait for
its completion notice; tell me in a line every five minutes or so where you are. Invoke fg by
its absolute path, never piped. Before each long run, kill the legacy screensaver if it runs.
Run nothing beside the gauntlet.

Stop and report, without working around it, if: a patch does not apply and Appendix B does
not settle it; a picture moves that the plan does not list, or a listed hash differs; a plant
leaves its test passing; a gate asks for a number; the gauntlet is not green (name the leg
and its kept log; do not run it again in the hope that it passes).

When done: the commits of both repositories, the gauntlet's verdict line, everything that
differed from the plan, and what the plan files for later. Do not push.
```
