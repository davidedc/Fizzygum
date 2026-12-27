# Toolbar rosters as data: a creator is a row of a product table

> **ARCHIVED 2026-12-27 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U0 to U4 in one unattended session,
> the one that authored this plan (on Fable, on the owner's word, the night of 2026-12-26): this plan committed (Fizzygum
> `cc6b0fd6`), U0 (Fizzygum `69940c7b`, Fizzygum-tests `2baef71f13`), U1 (Fizzygum-tests `d787b88d81`), U2 (Fizzygum
> `37448ba2`, Fizzygum-tests `4c2ce0f130`), U3 (Fizzygum `bcfc2055`, Fizzygum-tests `f69d341392`), then this close. The
> living rules are `docs/architecture/toolbars.md` §6 (creators) and §8 (writing a tool) and
> `docs/architecture/build-and-packaging.md` (which part holds a product table). What the plan did not foresee is under
> "As built", before the ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(91s) dpr1:PASS(537s) script:PASS(390s) apihold:PASS(703s) dpr2:PASS(523s) webkit:PASS(574s) apps:PASS(122s) parts:PASS(102s) menusweep:PASS(35s) pinsweep:PASS(13s) graph:PASS(20s) selftests:PASS(1884s) paint:PASS(459s) tiernaming:PASS(532s) settle:PASS(890s) capstone:PASS(480s) refs:PASS(133s) revisits:PASS(531s) census:PASS(17s) serialization:PASS(155s) storage:PASS(464s) islandtruth:PASS(455s) vmtruth:PASS(457s) finger:PASS(722s) dpr2-script:PASS(354s) webkit-script:PASS(464s) paint-script:PASS(397s) tiernaming-script:PASS(344s) settle-script:PASS(856s) capstone-script:PASS(389s) revisits-script:PASS(363s) storage-script:PASS(338s) islandtruth-script:PASS(391s) vmtruth-script:PASS(390s) total=3628s (2026-12-27 01:32:24)`

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-26 on Fizzygum `64c67779` and Fizzygum-tests `45f8af7274` (three clean
repositories, the build fresh, 676 SystemTests, the last gauntlet green at 34 of 34 legs). No
source, test or gate of the working trees was changed to write it. What it claims was measured
twice: first on today's build, through probes of the built pages and page plants
(`prototype/`), then on the plan's own edits, applied to a scratch copy of both repositories and
taken, unit by unit, through the build, every static gate, a presuite (U0 and U1 in one, then
U2, then U3), the new tests on every axis a leg plays, and the gauntlet on the last unit: green
in one run of three, the two red runs failing one leg on fg's own self-test, which this arc
does not reach: a fault of fg's supervisor, placed and fixed since (§5.7; §5, Appendix A).
Those edits are beside this file as patches (`patches/`), with the two new tests
(`new-test/`).

**FIVE DECISIONS ARE THE OWNER'S** (§6: D0 to D4), each with a recommendation. The patches and
the start prompt (Appendix D) are written for the five recommended answers; §6 says, per
decision, what another answer changes in the run. A question this plan does not answer is the
owner's all the same: stop and report, do not pick.

**MANDATE.** Remove the second way of saying what a creator is, do not soften it. A toolbar cell
that hands out a fresh thing (a text box, a plot in its window, a map, a toolbar in a window of
its own) is today a CLASS PER PRODUCT: 25 leaf classes under two bases, each stating three facts
(a face, hover words, a recipe of one to four lines), listed on 34 roster lines of which nine
carry a guard spelled with a creator class's name. After this arc a product is ONE ROW of a
table that stands in the part of what the row makes; one class reads the tables
(`ProductCatalog`); one creator class makes every product (`CreatorButtonWdgt`, the base that was
abstract in all but name); a roster names its products; and the five rows of the demo menus
that make the same things read the same rows, so a product has one recipe and one size. The 25
leaf classes and their second base, `ToolbarCreatorButtonWdgt`, go. This is the first run of the
unification survey's §5 ("5a, rosters as data"). Its second run, 5b (a creator a person picks,
then presses where the thing goes), is NOT this plan and needs a creator that is data first.

The units, in order: **U0** an art widget's shadow is one picture under any repaint (an old
paint fault the products test met: decision D0); **U1** the products test, written and captured
on today's creators, which U2 must leave passing unchanged; **U2** the swap: a creator is a row;
**U3** the demo menus read the rows (decisions D1 and D3); **U4** closes the arc in the docs.

WHAT A PERSON CAN MEET CHANGE, ALL OF IT (§0.3):
1. A file saved before this arc that holds a toolbar with creators in it (a world saved with a
   Slides, Dashboards or Patch programming window open, or with a floating toolbar) is REFUSED,
   in words, the desktop left as it was (decision D4: no shim; measured,
   `prototype/results/old-file-on-the-new-build.txt`).
2. Ten of the 25 creators read differently in a menu: the name comes from the product, where it
   came from the class ("video play creator button" becomes "link to video creator button").
3. From the developer's demo menus, a link, a video link, a calculating node and an empty window
   come at the toolbar's size, and the row "Empty internal window", a second "Empty window", goes
   (decisions D1 and D3).
4. The shadow of a map, an icon or the clock no longer keeps a wrong pixel after something is
   carried across it (U0).

Nothing else a person does with a toolbar changes, and that is what is measured: 25 creators, 16
facts each, read off the built page before and after (§5.3).

What is NOT built, each with its reason in §10 or §11: 5b and "Make my own" for a product; keyed
creator rosters; a Template's cell (its lid is a creator of another kind and is not touched); a
shim for old files; the demo menus' bare plots and the icon gallery's maps, which are other
things than the creators' products.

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
  concept is answered by two mechanisms. This plan is the first run of its §5, "5a, rosters as
  data". Its §3, §4 and §9 are done and archived; §3's plan,
  `docs/archive/keys-to-the-focus/keys-to-the-focus-plan.md`, is this plan's model in shape and
  in method.
- **Parts fetched on demand** (`docs/architecture/build-and-packaging.md`; the arc,
  `docs/archive/build-arc-4-dynamic-parts-plan.md`). The source is partitioned into named PARTS
  (`buildSystem/parts.json`); the production page ships most of them LAZY, fetched when first
  asked for. A class may be named across a part boundary only behind a guard on the same line
  (`X?`), an await, or a `requires` between the parts, and `buildSystem/check-part-edges.js`
  fails the build otherwise. The plots (`src/graphs-plots-charts`) and the maps (`src/maps`) are
  lazy parts; `app-kit` is the lazy base layer the app parts are built from; `authoring` holds the
  Makers and their toolbars.
- **A table read by one class.** `AppCatalog.entries` (the desktop's apps) and
  `PaintToolbarWdgt._toolFaces` (the paint toolbox's roster) are the two tables this plan's are
  modelled on (§2).
- **A creator's click is a step** (`docs/archive/undo-of-made-widgets/`): `CreatorWdgt` notes what
  its click placed in the surface's history and makes it the editor focus. This plan moves no
  line of that; it only names the desktop landing so two callers share it.
- **Toolbars** (`docs/architecture/toolbars.md`): what a toolbar is, its two homes (docked in a
  Maker's window, floating in a window of its own), a tool cell, a Template. Read §1, §3 and §6.

### 0.3 What a person sees today, and after

Nothing a person does with a toolbar changes. That is the claim of U1's test and of the
fingerprint (§5.3): 25 creators, 16 facts each, read off the built page before and after, the
same but for a creator's menu name. What a person can meet changing is this table, all of it.

| | today | after |
|---|---|---|
| A creator's name in its menu and in a hierarchy menu | the class's: "video play creator button", "scatter plot with axes creator button", "window with panel creator button" | the product's: "link to video creator button", "scatter plot creator button", "panel creator button" (10 of the 25 read differently, §5.3; no picture shows one) |
| A shadow pixel of a map, after something is carried across it | right or wrong, from run to run | right (U0) |
| "Link", "Video link", "Calculating node", "Empty window" from the demo menus (developer mode) | a second size: 405 × 50, 460 × 400, 300 × 300 | the toolbar's size: 330 × 65, 260 × 265, 200 × 200 (U3, decision D1) |
| A file saved BEFORE this arc that holds a toolbar | opens | is refused, in words ("Cannot load this file: it uses TextBoxCreatorButtonWdgt, … which this build does not have"), nothing landing and the desktop left as it was (decision D4) |
| The code browser's class lists | 25 creator classes and their second base | the reader, three tables, one creator class |

### 0.4 Six reframes (each is where a first reading goes wrong)

1. **A creator is three facts and a behaviour, and the behaviour is already one class.** The 25
   classes add no behaviour: each states a face, hover words and a recipe (§1.1). So nothing is
   being generalised. The facts move to a row; the class that was abstract in all but name
   becomes the one that is instantiated.
2. **The table cannot be ONE table.** A row names classes bare (its face, what its recipe
   builds), a plot's row names plots classes, and a creator has no seam to await a part. So a row
   lives in the part of what it makes, and there are three tables, one per part that has
   products. What is ONE is the reader, the creator class and the row's shape. A single table in
   `authoring` with guarded rows was tried on paper and rejected (§10): every plot and map line
   would carry a guard again, which is the thing being removed.
3. **A creator holds its table, not only its product's name.** While the page is up a name
   would do. In a saved file the product's part must be in before its creator lands, and the
   loader brings a part in for the CLASSES a file names. With the table held, the file names the
   table (a class key), and the table is in the product's part by the build's own rule, so the
   part is in BY CONSTRUCTION. With the name alone it would be in only because a creator's face
   is saved as a record of an appearance class, and all seven lazy rows' faces live today in
   their product's part: true by where seven files happen to stand, required by nothing (§3.3,
   both MEASURED in §5.5).
4. **"Rosters as data" is not "every toolbar keyed by name".** A roster already is a list. The
   paint toolbox's is KEYED because a person adds and removes its tools at run time
   (`ToolbarWdgt._reconcileRosterNoSettle`). Nobody adds a creator at run time, so the six rosters
   stay lists built once; a creator is listed by its product's name where it was listed by its
   class. Keyed creator rosters, and "Make my own" for a product, are the survey's 5b.
5. **"One size" is a smaller claim than the survey's.** The survey gives the scatter plot as the
   example (200 × 200 from its creator, 300 × 300 from the demo menu). MEASURED (§1.4): those are
   two different things, a plot with axes in a window and a bare plot. The demo menus and the
   creators make the SAME thing in five rows, four at another size. U3 is those five; the bare
   plots and the icon gallery's maps stay what they are.
6. **The shadow fault is not this arc's subject, and is this arc's first unit.** U1's test drags
   maps across each other, as no test did, and met a shadow pixel that depends on the order of
   repaints (§1.5). MEASURED (§5.1): without U0 the products test is a FLAKE: at single density
   on the real clock it fails some runs and passes others, on one differing pixel. So either the
   fault is fixed first (decision D0, recommended) or the products test never carries a thing
   across an art widget's shadow, and then it does not test the maps as a person uses them.

### 0.5 Vocabulary (used the same way throughout)

- **Creator**: a toolbar cell that hands out a fresh thing, by click and by drag. Here always a
  `CreatorButtonWdgt`; the lid of a Template's cell is a creator too and is not touched.
- **Product**: what a creator hands out. Sixteen are things (a text box, a plot in its window);
  nine are TOOL WINDOWS, a toolbar in a window of its own.
- **Row**: the one statement of a product: its face, its recipe, its size. Its key is the
  product's NAME ("text box").
- **Product table**: a class whose `rows` answers a part's rows. **The reader**: `ProductCatalog`.
- **Roster**: what a toolbar lists in `_toolbarItems`.
- **Part**, **lazy**, **guard**: §0.2. **Maker**: an app whose window docks a toolbar (Slides,
  Dashboards, …). **Super toolbar**: the toolbar whose nine creators open the tool windows.
- **The fingerprint**: `prototype/products-fingerprint.js`, a probe that reads 16 facts of each
  of the 25 creators off the built page (§5.3).

---

## 0.5 Cold-execution protocol

1. Read the three CLAUDE.md files, then this plan whole, then `docs/architecture/toolbars.md`
   (§1, §3, §6 and §8), `docs/architecture/build-and-packaging.md` (the partition, "A lazy part
   needs an entry point that CAN await") and `docs/architecture/widget-authoring-guidelines.md`
   §5 (the `createAppearance` factory).
2. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. Expect Fizzygum at `64c67779` and
   Fizzygum-tests at `45f8af7274`, or later, and clean but for this plan's own files in Fizzygum
   (its directory, `docs/BACKLOG.md`, `docs/plans/unification-survey-plan.md`), which the start
   prompt has you commit first. If either repository moved, the patches may not apply: §7 says
   what to do then. **Names are the authority, line numbers drift.**
3. §6 holds the owner's decisions. The start prompt says which were taken; a unit that waits on
   one that was not is skipped as §6 says. A question this plan does not answer is the owner's
   all the same: stop and report, do not pick.
4. Execute the units of §7 in order: U0, U1, U2, U3, U4. One unit is one commit in each
   repository it touches. U0 to U3 each close on a green `fg presuite`, run in the background
   with its log, never piped; U4, which changes docs only, closes on the arc's one green
   `fg gauntlet` and a green `fg doc-narration`. **This plan's start prompt grants each commit on
   that green gate without asking; it grants no push** (Appendix D). `git commit -F <file>`;
   never `git stash`.
5. LOOK at every new or changed picture, a passing test's too. U0 and U1 each add one test
   (Appendix C: its references' hashes); U2 recaptures three inspector pictures, named in §5.6
   with the hash each must come out with. `prototype/check-moved-references.js --unit=uN` holds
   each unit's pictures to the plan's measurement. No other picture is expected to move. One
   that does is a finding: stop and report it, capture nothing.
6. Stop and report, without a third attempt, when two fix shapes for the same fault have failed:
   the model is wrong, not the fix.

---

## 1. The mechanism today (READ in `64c67779` / `45f8af7274`, by the names below)

### 1.1 A creator is a class per product

A CREATOR is a toolbar cell that hands out a fresh thing: a click places one where the person
works, a drag carries one out. `CreatorWdgt` (`src/app-kit/CreatorWdgt.coffee`) is the whole of
that behaviour, and asks its subclass one question, `_createWidgetToBeHandled()`: "what do you
make?".

```coffee
# CreatorWdgt, the code lines
grabbedWidgetSwitcheroo: ->
  @_createWidgetToBeHandled()
activated: (ignored, ignored2, ignored3, ignored4, ignored5, ignored6, ignored7, partOfDoubleClick) ->
  return if partOfDoubleClick
  host = ToolbarWdgt.hostWindowOf @
  if host? then @_placeIntoMyHost host else @_placeForThePerson()
```

`_placeIntoMyHost` smart-places the product into the window the toolbar is docked in;
`_placeForThePerson` into the topmost window that takes one (`acceptsSmartPlacedWidgets`), else
on the desktop beside the creator; both end in `_noteMadeByMyClick`, which makes the product a
step of its surface's history and the editor focus.

Two kinds of cell answer the question:

- `GlassBoxTopWdgt`, the lid over a TEMPLATE's cell: its product is a copy of the tool in the
  cell (a rectangle, an arrow). No class per product. This plan leaves it alone (it is the
  survey's 5b).
- `CreatorButtonWdgt` (`src/app-kit/CreatorButtonWdgt.coffee`), a creator with a face of its own.
  It is ABSTRACT in all but name: its constructor ends `@appearance = @createAppearance()` and its
  comment says "subclasses supply createAppearance (the icon, in the toolbarGlyph ink) +
  toolTipMessage". **25 leaf classes** supply them, one per product, each a file:

```coffee
class TextBoxCreatorButtonWdgt extends CreatorButtonWdgt

  toolTipMessage: "text box"

  createAppearance: -> new TextIconAppearance @, WorldWdgt.theme.toolbarGlyph

  _createWidgetToBeHandled: ->
    switcheroo = TextWdgt.textBox "insert text here"
    switcheroo._applyBounds @position(), new Point 150, 75
    return switcheroo
```

MEASURED (`find Fizzygum/src -name '*CreatorButtonWdgt.coffee'`): 27 files, 367 lines: 2 in
`src/app-kit` (the two bases), 18 in `src/authoring`, 5 in `src/graphs-plots-charts`, 2 in
`src/maps`. A leaf is three facts: the hover words, the icon appearance, and a recipe of one to
four lines. Two leaves also state a menu name (`colloquialName`), because the name the class
would give them reads badly ("plot 3D creator button", "USA map creator button").

### 1.2 A roster is a list of `new` lines, each guarded by its class

A toolbar states what it holds in `_toolbarItems`. Six toolbars hold creators:

```coffee
# DashboardsToolbarWdgt._toolbarItems
items = [
  new TextBoxCreatorButtonWdgt
  new ExternalLinkCreatorButtonWdgt

  (new ScatterPlotWithAxesCreatorButtonWdgt  if ScatterPlotWithAxesCreatorButtonWdgt?)
  (new FunctionPlotWithAxesCreatorButtonWdgt if FunctionPlotWithAxesCreatorButtonWdgt?)
  (new BarPlotWithAxesCreatorButtonWdgt      if BarPlotWithAxesCreatorButtonWdgt?)
  (new Plot3DCreatorButtonWdgt               if Plot3DCreatorButtonWdgt?)

  (new WorldMapCreatorButtonWdgt if WorldMapCreatorButtonWdgt?)
  (new USAMapCreatorButtonWdgt   if USAMapCreatorButtonWdgt?)
  new MapPinIconWdgt
  …
]
(eachItem for eachItem in items when eachItem?)
```

The `if X?` on a line is not style. The plots and the maps are LAZY parts (their code is fetched
when first asked for), a creator cannot wait for a part (its click and its drag use what its
recipe returns at once), so the creator class lives IN the part it makes from, and the class's
existence is the proof that the part is in. `buildSystem/check-part-edges.js` fails the build on
a core or cross-part class name with no such guard on its line. The rosters, in full:

| toolbar | creators | of which guarded |
|---|---|---|
| `DashboardsToolbarWdgt` | text box, external link, scatter plot, function plot, bar plot, 3D plot, world map, USA map | the 4 plots, the 2 maps |
| `SlidesToolbarWdgt` | text box, external link, link to video, world map, USA map | the 2 maps |
| `PatchProgrammingToolbarWdgt` | text box, slider node, color palette, grayscale palette, calculating node | none |
| `WindowsToolbarWdgt` | empty window, panel, elastic panel | none |
| `PlotsToolbarWdgt` (in the plots part) | the 4 plots | none (its own part) |
| `SuperToolbarWdgt` | the nine tool windows: text, snippets, slides, sheet, dashboards, plots, paint, patch programming, windows | the plots toolbar's |

34 `new` lines for 25 products: the text box is listed three times, the links and the maps twice,
the plots twice.

### 1.3 A creator that opens a tool window is a second base

Nine of the 25 make a TOOL WINDOW (a toolbar in a window of its own) and derive from
`ToolbarCreatorButtonWdgt`, which overrides the click whole:

```coffee
activated: (…, partOfDoubleClick) ->
  if partOfDoubleClick
    return
  windowToBePlaced = @_createWidgetToBeHandled()
  windowToBePlaced._applyMoveTo (@localPointToScreen @topRight()).round().add new Point 20, -40
  world.add windowToBePlaced
  windowToBePlaced._moveWithin world
```

So a tool window always opens on the desktop beside its creator: never inside a slide or a
document that happens to be open, never as a step of a surface's history, never as the editor
focus. Its recipes go through `_buildToolWindow`, which wraps a toolbar in a window that hugs it,
ADDS IT TO THE WORLD at the left edge, and returns it: the click then moves it. That method is
low-level by name and calls a public settling method, so it carries one of the layering gate's
38 markers (`# settling-call-sanctioned`); `ElasticWindowCreatorButtonWdgt`'s recipe carries
another (it titles the panel it makes).

### 1.4 The same product from the demo menus

`DemoMenus` (`src/demos/DemoMenus.coffee`, the `demos` part, not in production) has "new X" rows
of its own. MEASURED (`prototype/two-sizes.js`, `prototype/results/two-sizes-today.txt`): five of them
make what a creator makes, each with its own recipe and four of them at another size.

| demo menu row | makes | a creator makes | 
|---|---|---|
| Link (`createSimpleLinkWdgt`) | `SimpleLinkWdgt` 405 × 50, in the hand | 330 × 65 |
| Video link (`createSimpleVideoLinkWdgt`) | `SimpleVideoLinkWdgt` 405 × 50, in the hand | 330 × 65 |
| Calculating node (`createCalculatingPatchNode`) | a window 460 × 400, on the desktop | 260 × 265 |
| Empty window, Empty internal window (`createEmptyWindow`, `createEmptyInternalWindow`, the same body twice) | a window 300 × 300, on the desktop | 200 × 200 |
| Slider (`createSliderWithSmallestValueAtBottomEnd`) | `SliderWdgt` 20 × 100, in the hand | the same |

MEASURED (`fg whoruns DemoMenus.<each>`, the coverage index of 676 tests): no SystemTest runs
any of the six methods; `fg menusweep` fires their rows.

Two things the survey counted here are NOT the same product, and this plan leaves them (§0.4,
reframe 5): the demo menu's plots are bare plots at 300 × 300 where a creator's is a plot with
axes in a window at 200 × 200; and the icon gallery's "World map" and "USA map" rows hand out the
icon at the gallery's size, 50 × 40 in the icon ink, as every row of that gallery does, where the
creators make a map 240 × 125 (230 × 145) in grey.

### 1.5 The shadow of an art widget (U0's subject)

A widget whose appearance paints art in its own colours (an icon, a map, the clock) casts its
shadow through `Appearance._paintDamagedAreaAsBlackSilhouette`: the art is painted into a scratch
canvas, blackened, and blitted at the shadow's alpha. The scratch is the size of the DAMAGED
area, and the art is drawn into it under a translation that brings the damage's corner to the
scratch's origin:

```coffee
scratch = HTMLCanvasElement.createOfPhysicalDimensions new Point w, h
sctx = scratch.getContext "2d"
sctx.translate -al, -at
paintColoredArt sctx
```

Art is laid out in fractions of a pixel. Where one of its edges runs through a pixel's centre,
whether the pixel is covered turns on the last bits of the sum that places the edge, and that sum
includes the translation. So the same shadow pixel can come out covered under one damage
rectangle and bare under another, and the screen keeps whichever repaint came last: a picture no
whole repaint would paint. Three appearances call the routine (`IconAppearance`,
`SizeAwareIconAppearance`, `AnalogClockAppearance`).

---

## 2. Why it is shaped this way

- **A class per creator is the oldest shape here.** READ (`git log --follow
  src/app-kit/ToolbarCreatorButtonWdgt.coffee`, its first commit `bdfcf0b8`): the creators began as
  the "switcheroo" on grab, "a widget to be grabbed can switch itself with another (new) widget of
  choice", used first for the text box, the link and the video link of the Slide Maker. Each was a
  button class, and each product since has been one more. Nothing needed a creator that was not a
  class, so nothing asked what a creator IS: READ, it is three facts (§1.1).
- **The lazy parts then leaned on the classes.** When the plots and the maps became parts fetched
  on demand (`docs/archive/build-arc-4-dynamic-parts-plan.md`), "is the part in?" had to be
  answered at each roster line with no wait. The creator classes were already there, one per
  product, so each lives in the part it makes from and its existence is the test
  (`buildSystem/parts.json`, the `//buttons` notes of the plots and the maps parts). The rule is
  sound: a thing that cannot await must live with what it needs. It is carried by the wrong
  object: what must live in the part is the RECIPE, and a recipe needs no widget class to live in.
- **The tool windows' base is a second answer to "where does it land".** READ:
  `CreatorWdgt.activated` has three landings (the host window, the topmost window that takes one,
  the desktop) and a note for undo and for the focus; `ToolbarCreatorButtonWdgt.activated`
  overrides it whole with one landing and no note (§1.3). That is real behaviour today, and this
  plan keeps it, as one stated fact of a row, not as a base class.
- **Two tables here already went the other way.** `PaintToolbarWdgt._toolFaces` is a roster as
  data: a table of faces, each naming its tool class, read by one button class
  (`docs/archive/paint-tools-as-classes-plan.md`). `AppCatalog.entries` is the table of the
  desktop's apps, ONE LINE PER ENTRY, read by one launcher class (`AppLauncherWdgt.forApp`, which
  takes its hover words from the entry: `launcher.toolTipMessage = entry.toolTip`). A creator is
  the last "one of these per row" still spelled as a class per row.
- **The shadow routine's scratch follows the damage for cost.** READ, its comment: "a scratch
  canvas of just the DAMAGED area (w×h device px — cost tracks damage, not widget size)". No test
  carried one art widget across another's shadow until this plan's: MEASURED, the suite at
  `64c67779` passes with either routine (§5.1).

---

## 3. The design

The full code of every unit is in Appendix B and, exactly, in `patches/`. This section says what
each unit IS and why its code has the shape it has.

### 3.1 U0: an art widget's shadow is one picture under any repaint

The scratch starts at the WIDGET's corner, never at the damage's, and the damaged part of it is
blitted:

```coffee
# Appearance
_paintDamagedAreaAsBlackSilhouette: (aContext, al, at, w, h, appliedShadow, paintColoredArt) ->
  cornerX = @widget.left() * ceilPixelRatio
  cornerY = @widget.top() * ceilPixelRatio
  scratch = HTMLCanvasElement.createOfPhysicalDimensions new Point @widget.width() * ceilPixelRatio, @widget.height() * ceilPixelRatio
  sctx = scratch.getContext "2d"
  sctx.translate -cornerX, -cornerY
  paintColoredArt sctx
  HTMLCanvasElement.blackenIntoSilhouetteInPlace scratch, WorldWdgt.theme.shadowColor
  aContext.save()
  aContext.globalAlpha = appliedShadow.alpha
  aContext.drawImage scratch, al - cornerX, at - cornerY, w, h, al, at, w, h
  aContext.restore()
```

The art is always drawn under the same translation, so the silhouette is one picture, whichever
part of it a repaint asks for. The three callers are unchanged: each still hands the damage and a
function that paints its art clipped to it. What the scratch costs is in §5.1.

Its test, `SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt` (Appendix C.1): a world map
stands on the desktop, a USA map is carried across it in five awaited steps and dropped clear of
it, and the paint-truthfulness capstone (`assertPaintTruthfulAfterFullRepaint`) compares the
screen with a whole repaint.

### 3.2 U1: the products test

`SystemTest_macroEveryCreatorMakesItsProduct` (Appendix C.2) is written and captured BEFORE the
swap, on the creators as classes, and is not edited by the swap: its lines and its sixteen
pictures are the claim "every creator makes what it made". It finds a creator as "a cell whose
tool is a `CreatorButtonWdgt`" and tells creators apart by their hover words, the two facts the
swap keeps, never by a leaf class.

Four sheets. On each, a toolbar stands in a window of its own on the desktop and each of its
creators' products is dragged out to a place of its own, then the sheet is asserted (a line naming
every product with its class and its extent) and pictured:

1. the Dashboards toolbar's eight;
2. the Slides toolbar's five;
3. the Patch programming toolbar's five, then the Windows toolbar's three;
4. the Super toolbar's nine tool windows, each opened by a CLICK on its creator (so the click's
   own landing is what is asserted and pictured), then the first one dragged out too.

MEASURED before this test (the coverage index of 676 tests, §5.2): the recipes of 21 of the 25
creator classes were run by NO test.

### 3.3 U2: a creator is a row

**Three tables and one reader.** A PRODUCT TABLE is a class with one static method, `rows`,
answering an object keyed by product name. There are three, each in the part of what its rows
make: `AuthoringProducts` (`src/authoring`, 18 rows), `PlotProducts` (`src/graphs-plots-charts`,
5 rows), `MapProducts` (`src/maps`, 2 rows). `ProductCatalog` (`src/app-kit`) is their one
reader:

```coffee
class ProductCatalog
  @tables: ->
    tables = []
    tables.push AuthoringProducts if AuthoringProducts?
    tables.push PlotProducts if PlotProducts?
    tables.push MapProducts if MapProducts?
    tables
  @tableOffering: (productName) ->
    for table in @tables()
      return table if @rowOf(table, productName)?
    undefined
  @rowOf: (table, productName) ->
    rows = table.rows()
    if Object::hasOwnProperty.call(rows, productName) then rows[productName] else undefined
  @make: (table, productName) ->
    row = @rowOf table, productName
    product = row.make()
    product._applyExtent row.extent if row.extent?
    product
```

Those three guarded lines are the only place in the tree that asks whether the plots or the maps
are in for a creator's sake; the nine guarded roster lines of §1.2 go.

**A row** is a plain object on one line:

```coffee
# AuthoringProducts.rows, three of its eighteen
"text box": {face: TextIconAppearance, extent: (new Point 150, 75), make: (-> TextWdgt.textBox "insert text here")}
"slider node": {face: SliderNodeIconAppearance, make: (-> new SliderWdgt 1, 100, 50, 10, {smallestValueIsAtBottomEnd: true})}
"text toolbar": {face: TextToolbarIconAppearance, toolTip: "Text tools", opensOnTheDesktop: true, make: (-> (new TextToolbarWdgt).inAWindowOfMyOwn())}
```

| a row's fact | what it is | which rows state it |
|---|---|---|
| its key | the product's NAME: what a roster lists, and the creator's hover words unless `toolTip` says other | all 25 |
| `face` | the icon appearance class of the creator's face | all 25 |
| `make` | a function answering the product, fresh and in no world yet | all 25 |
| `extent` | the size it comes at; none: the size it makes itself at | 15 (not the slider, not the tool windows) |
| `toolTip` | hover words that are not the name | the 9 tool windows |
| `opensOnTheDesktop` | a click stands it on the desktop beside the creator (§1.3's behaviour) | the 9 tool windows |
| `faceFillsTheCell` | the face is a glyph drawn for the whole cell | the text snippets' |

**One creator class.** `CreatorButtonWdgt` becomes concrete. It holds its TABLE (the class) and
its product's NAME, and asks the reader for the rest:

```coffee
class CreatorButtonWdgt extends CreatorWdgt
  productTable: undefined
  productName: undefined
  constructor: (@productTable, @productName) ->
    super()
    row = @_row()
    @toolTipMessage = row.toolTip ? @productName
    @drawsFaceInToolMarkBox = false if row.faceFillsTheCell
    @appearance = @createAppearance()
  createAppearance: ->
    Face = @_row().face
    new Face @, WorldWdgt.theme.toolbarGlyph
  colloquialName: ->
    @productName + " creator button"
  _row: ->
    ProductCatalog.rowOf @productTable, @productName
  _createWidgetToBeHandled: ->
    ProductCatalog.make @productTable, @productName
  activated: (ignored, ignored2, ignored3, ignored4, ignored5, ignored6, ignored7, partOfDoubleClick) ->
    unless @_row().opensOnTheDesktop
      return super
    return if partOfDoubleClick
    @_standBesideMeOnTheDesktop @_createWidgetToBeHandled()
```

It holds the table CLASS, not just the name, so that a creator opened from a file can make its
product by construction. A saved creator writes its table as a class key
(`"class:MapProducts"`); the loader's scan of a file for lazy classes reads class keys; and a
table stands in its product's part because its rows name that part's classes bare
(`check-part-edges.js` would fail it anywhere else). So a file holding a map's creator brings
the maps part in before the creator lands, whatever else the file names. MEASURED (§5.5): a
Slides toolbar saved and opened on the page where the maps are fetched on demand brings them in,
and its world map creator makes a map. The name alone would rest on the creator's FACE, which is
saved as a record of its appearance class: MEASURED (§5.5), with every key naming `MapProducts`
rewritten the same file still brings the maps in, through `LittleWorldIconAppearance`, which
lives in `src/maps`. That holds for the seven lazy rows today and nothing requires it: a row
whose face stands in a part its table `requires` would open from a file as a creator that throws
at its first click.

**A roster lists products by name.** `ToolbarWdgt` gains one method, and each of the six rosters
calls it:

```coffee
# ToolbarWdgt
_creatorsOf: (productNames) ->
  creators = []
  for productName in productNames
    table = ProductCatalog.tableOffering productName
    creators.push new CreatorButtonWdgt table, productName if table?
  creators

# DashboardsToolbarWdgt._toolbarItems
(@_creatorsOf ["text box", "external link", "scatter plot", "function plot", "bar plot", "3D plot", "world map", "USA map"]).concat [
  new MapPinIconWdgt
  …
```

A product no table in the page offers is passed over and the roster keeps its order, which is
what the guarded lines and the `when eachItem?` filter did.

**A tool window is made in no world.** A recipe answers its product "fresh and in no world yet",
and the tool windows' recipes now do too: `ToolbarWdgt.inAWindowOfMyOwn` wraps a toolbar in a
window that hugs it and returns it, and `CreatorWdgt._standBesideMeOnTheDesktop` (the desktop
landing, which `_placeForThePerson` now calls too) is the one place a made thing is stood beside
its creator. `_buildToolWindow`, which added the window to the world at a place the click then
overwrote, goes with its base class, and with it one of the layering gate's markers; the elastic
panel's recipe becomes a public static of its table and its marker goes too (38 → 36).

**What goes.** 26 files: the 25 leaf classes and `ToolbarCreatorButtonWdgt`. **What arrives.** 4
files: the reader and the three tables. MEASURED (`git diff --shortstat` of U2's source patch):
47 files of `src/`, 259 lines added and 440 removed; of code (no comment, no blank line), 104 added
and 232 removed.

### 3.4 U3: the demo menus make a product by its row (decision D1)

The five rows of §1.4 name their product, and one method makes it by its row:

```coffee
# DemoMenus
createProduct: (ignored, ignored2, productName) ->
  product = ProductCatalog.make (ProductCatalog.tableOffering productName), productName
  if product.isFrame?()
    world.openFrameWith product, product.extent(), world.hand.position().subtract(new Point 50, 100)
  else
    world.create product

menu.addMenuItem "Link", demoMenus, "createProduct", arg1: "external link"
```

The six `create…` methods of §1.4 go. A window stands on the desktop by the pointer, as every
window those menus open does; anything else comes in the hand, as it did. This unit is the
owner's decision D1 (§6): it is written for the recommended answer (the toolbar's size is the
product's size) and is one patch, so another answer changes or drops only this unit.

---

## 4. The argument

**Why this shape.** A creator's class adds no behaviour (§1.1): it is three facts. The house
already has the shape for "one of these per row": a table read by one class (`AppCatalog` and
its launcher, the paint toolbox's faces and its tool cell, §2). Using it here removes 26 classes
and adds no mechanism: `ProductCatalog` is 19 code lines of lookups, and the creator class that
is left is the one that was already the base.

**Why three tables and one reader.** The lazy parts force where a row lives (§0.4, reframe 2). The
guard that says "is the part in?" has to exist somewhere. Today it is on nine roster lines, in
three files, each spelled with a creator class's name. After, it is on three lines of one method,
each spelled with its table's name, and a roster is a plain list of names.

**Why now.** Three things hang off the creators as classes and each gets harder the longer they
stay: the survey's 5b (a product a person makes their own needs a creator that is data, since a
person cannot be asked for a class per product); the demo menus' second recipes (§1.4), which
drift because nothing ties them to the creators'; and the count itself, 25 names in the code
browser's lists that say nothing a row does not.

**Why it is safe.** The claim is "every creator makes what it made", and it is held three ways,
each measured before and after (§5):
1. U1's test drags every product out of its toolbar, or clicks it out, and asserts its class and
   size in words and in sixteen pictures. It is written before the swap and passes unchanged
   after it.
2. The fingerprint reads sixteen facts of each of the 25 creators off the built page (its hover
   words, its face's class and ink, its cell, what it makes, at what size, with what children,
   where a click lands it): 400 facts, 0 differences beyond the change itself (§5.3 names its
   three kinds).
3. Every fact of every row is planted wrong, one at a time, and U1's test must fail on each
   (§5.4): a row no test holds would be a recipe free to drift, which is where the arc started.

**Why U0 is here.** §0.4, reframe 6: the products test is the first to carry art across art, and
without the fix it is a flake (§5.1). The fix is three changed lines and two new ones in one
method, with its own test and its own commit, first, so that if it is declined the rest stands on
a smaller products test.

**What it costs.** Three inspector pictures move (two class lists and a count), and one
assertion's number with them (§5.6). A creator's
menu name changes for ten products. A file saved before with a creator in it is refused, in
words, the desktop left as it was (§5.5, decision D4).

---

## 5. What was measured

Everything here ran on 2026-12-26: on today's build (`64c67779` / `45f8af7274`) through probes and
page plants that change no source, and on the plan's own edits in a scratch copy of both
repositories with its own build (Appendix A lists every run with its log). A result file named
below is under `prototype/results/`.

### 5.1 The shadow fault, its fix and what the fix costs (U0)

- **The fault is there today and no test meets it.** MEASURED: the new shadow test, played with
  the routine as it stands today (on the scratch copy through the plant
  `prototype/plants/silhouette-from-the-damage-corner.js`, which puts today's routine back in the
  page), fails at single density every time, 3 runs of 3 under the mouse and 1 of 1 under a
  finger, on two claims: its picture is one pixel away from the reference, and the screen is not
  what a whole repaint paints,
  `canvas byte-identical after world._fullChanged()+_repaintDamagedRects() (paint truthful: no stale/ghost region) — expected: no pixel differs found: 1 pixels differ, the first at device pixel (833, 492)`.
  With the fix it passes on every axis (§5.7). **At double density the plant leaves it passing**
  (1 run of 1): the map's edges that run through a pixel's centre at dpr 1 fall between pixels at
  dpr 2, so at the sizes the creators give there is no doubtful pixel there. The test holds the
  fault at dpr 1, on both pointers; its dpr 2 runs hold only that the carry paints truthfully.
- **The fix moves no picture.** MEASURED: the whole suite at `64c67779`, with the fix installed as
  a page plant (`prototype/plants/silhouette-canonical-origin.js`): 676 tests, 0 failed
  (`suite-with-the-fix-planted.txt`). And on the scratch copy with the fix in the source, the
  whole suite is green on both pointers at dpr 1 and dpr 2 with no reference of U0's recaptured
  (the gates of U2's recaptures, §5.6, and U0's presuite, §5.7). Every reference already shows
  what a whole repaint paints; the fix makes a partial repaint paint the same.
- **Without the fix the products test is a FLAKE.** MEASURED on the scratch copy before the swap,
  the fix planted away, the real clock (`products-test-without-the-fix.txt`): at dpr 1 it FAILED 13
  runs of 15 (10 of 12 under the mouse, 3 of 3 under a finger) and passed 2; at dpr 2 it passed
  6 runs of 6. Each failure whose picture was kept (six) is ONE pixel away from its reference:
  device pixel (792, 492) of picture 1 or (1487, 202) of picture 2, in a map's shadow. With the
  fix: 6 runs of 6 pass on the real clock, and every other axis (§5.7). A drag is a train of
  repaints whose rectangles follow the frames the machine delivers, so which damage rectangle
  last covers a doubtful pixel changes from run to run: the one thing a reference picture
  cannot live with.
- **What the fix costs.** MEASURED (`prototype/shadow-cost.js`, `shadow-cost.txt`): one shadow
  repaint of a world map by today's routine (a scratch the size of the damage) and by the plan's
  (a scratch the size of the widget's box), the mean of 30 repeats after three warm-up runs, in
  milliseconds:

  | backend, density | the map | the repaint | today | the plan |
  |---|---|---|---|---|
  | SWCanvas, dpr 1 | 240 × 125 (its creator's) | a 24 × 24 damage | 0.15 | 0.12 |
  | SWCanvas, dpr 1 | 240 × 125 | the whole widget | 0.23 | 0.22 |
  | SWCanvas, dpr 2 | 240 × 125 | a 24 × 24 damage | 0.12 | 0.23 |
  | SWCanvas, dpr 2 | 240 × 125 | the whole widget | 0.60 | 0.63 |
  | SWCanvas, dpr 1 | 1200 × 625 (stretched five times) | a 24 × 24 damage | 0.09 | 0.76 |
  | SWCanvas, dpr 1 | 1200 × 625 | the whole widget | 3.24 | 3.39 |
  | SWCanvas, dpr 2 | 1200 × 625 | a 24 × 24 damage | 0.09 | 2.80 |
  | SWCanvas, dpr 2 | 1200 × 625 | the whole widget | 12.10 | 11.80 |
  | native, dpr 1 and 2 | either | either | 0.03 to 0.27 | 0.04 to 0.32 |

  A whole repaint costs what it costs today. A small repaint over a large art widget costs more,
  because the box is blackened where the damage was: at worst 2.8 ms, for a map stretched to
  1200 pixels wide on the software canvas at double density. At the sizes the creators give,
  nothing measurable. Production runs the native canvas, where every figure is under a third of
  a millisecond.

### 5.2 Today: who runs a creator's recipe

MEASURED (`fg whoruns <Leaf>._createWidgetToBeHandled`, the coverage index of 676 tests measured
at `64c67779`; `who-runs-the-recipes.txt`): the recipes of **21 of the 25** creator classes are run
by no test. The four that are: the text box's (7 tests), the paint toolbar's (2), the dashboards
toolbar's and the sheet toolbar's (1 each). And none of the six demo-menu makers of §1.4, nor any
of the three menus that list them, is run by a test (the `menusweep` rig fires their rows).

So before U1's test a row could have been written wrong for 21 products with the suite green. U1
is why U2 is safe, and it is written first for that reason.

### 5.3 The fingerprint: 400 facts, before and after

`prototype/products-fingerprint.js` reads, for each of the 25 creators on the built product page,
16 facts: its hover words, its face's class and ink, its two cell flags, its menu name, and what
it makes taken five ways: the recipe alone (what a drag carries), a click with the desktop bare,
a click with a slide open, a click with a document open, and a real press, drag and release. Each
product is written as the tree of its widgets (class, box, colour, words).

MEASURED (`before-64c67779.json` on today's build; `after.json` on the scratch copy, taken at U2
and again at the last unit, byte for byte the same; `fingerprint-compare.txt`):
`25 creators, 400 facts compared: 0 DIFFERENCE(S) beyond the change itself.` The change itself
is three kinds, each excused by name in the probe and printed:

- **the menu name, for 10 creators**, which now comes from the product:

  | product | its creator's menu name today | after |
  |---|---|---|
  | link to video | video play creator button | link to video creator button |
  | color palette | color palette node creator button | color palette creator button |
  | grayscale palette | grayscale palette node creator button | grayscale palette creator button |
  | panel | window with panel creator button | panel creator button |
  | elastic panel | elastic window creator button | elastic panel creator button |
  | scatter plot | scatter plot with axes creator button | scatter plot creator button |
  | function plot | function plot with axes creator button | function plot creator button |
  | bar plot | bar plot with axes creator button | bar plot creator button |
  | text snippets | useful text snippets toolbar creator button | text snippets creator button |
  | patch programming toolbar | patch programming components toolbar creator button | patch programming toolbar creator button |

- **a tool window's recipe answers it in no world, for 8** (today `_buildToolWindow` adds it to
  the world and the click then moves it, §1.3). Where it stands after a click, a drag or a click
  with a slide or a document open is among the 400 facts and is the same;
- **the link to video's face is handed the toolbar's ink** (today its class has no constructor
  argument for it). `VideoPlayIconAppearance` paints its own colours and reads none: no pixel
  moves (U1's picture 2 shows it, unchanged).

### 5.4 Every fact of every row, and every name of every roster, is held by U1's test

`prototype/run-row-plants.js` reads the tables and the rosters off the page, then plays U1's test
once bare and once under each of 118 page plants, each spoiling ONE thing: a row's `make` (it
answers another product), its `extent` (10 wider), its `face` (another's), its `toolTip` (a mark
added), its `opensOnTheDesktop` or its `faceFillsTheCell` (no longer said), or one name of one
roster (a name no table offers).

MEASURED (`row-plants.txt`): `25 rows of 3 tables, 84 facts; 34 roster names of 6 toolbars: 118
plants`; the control passes; **all 118 fail the test**, each with the first claim it fails:

| the fact spoiled | plants | first fails |
|---|---|---|
| `face` | 25 | a picture |
| `make` | 25 | a line for 16; a picture for the 9 whose stand-in has the same class and size (the plots, the palettes, the calculating node, the empty window, the panel: a window around other contents) |
| `extent` | 15 | a line |
| `toolTip` | 9 | a line |
| `opensOnTheDesktop` | 9 | a line: the tool window is placed into the document that stands open, and is missing from the desktop |
| `faceFillsTheCell` | 1 | a picture |
| a roster's name | 34 | a line for 30; a picture for the plots toolbar's 4 (its window is in picture 4) |

Two findings of the first runs shaped the test, and are why it reads as it does. A tool window's
hover words were read to their first line only, so "many types of\npre-made windows" was held
for half its words: the test reads the whole words. And with nothing open on the desktop that
takes a placed widget, a tool window lands on the desktop whether or not its row says
`opensOnTheDesktop`, so two of those nine rows were held by nothing: a document now stands open
through the fourth sheet.

### 5.5 Lazy parts, and files

- **A roster offers a lazy part's products exactly when the part is in.** MEASURED
  (`prototype/lazy-rosters.js` on the page where parts load on demand; `lazy-rosters.txt`): with
  the authoring part alone the Slides toolbar offers 3 creators, the Dashboards 2, the Super 8;
  with the maps brought in 5, 4 and 8; with the plots 5, 8 and 9. The lines are THE SAME on
  today's build and on the scratch copy (`diff` prints nothing); page errors none.
- **An unguarded table fails the build.** MEASURED on the scratch copy: with the guard of one
  line of `ProductCatalog.tables` removed, `check-part-edges.js` exits 1 naming the line,
  `UNGUARDED_CLASS_REF` (`part-edges-unguarded-table.txt`); as written it passes.
- **A creator saved and opened again makes its product, where the maps are fetched on demand
  too.** MEASURED (`prototype/old-file-probe.js --roundtrip`, and with `--page=index.html`;
  `roundtrip.txt`, `roundtrip-lazy.txt`): a Slides toolbar's window saved as a widget file, and
  the world as a snapshot, name `AuthoringProducts, CreatorButtonWdgt, MapProducts`. Opened on
  the page with neither part in: both parts are in after the load, the five creators stand with
  their rows, and the world map's creator makes `SimpleWorldMapIconWdgt 240x125`. A copy of a
  creator holds the same table and a face of its own.
- **Why the table, and not the name alone.** MEASURED, two counterfactual files on the lazy page
  (`name-only-counterfactual.txt`, `name-only-face-elsewhere-counterfactual.txt`): with every
  class key that names `MapProducts` rewritten, the maps STILL come in, because the file also
  names `LittleWorldIconAppearance` and `LittleUSAIconAppearance`, the two faces, which live in
  the maps part; with those rewritten too, the maps stay ABSENT after the load, and the creators
  land all the same. (In both files the world map's creator then throws when asked for a map,
  `Cannot read properties of undefined (reading 'make')`: its key names a table with no such
  row. In the first file that is the rewriting's own doing; in the second it is what a creator
  holding only a name would meet, no table in the page offering its product.) So a creator that
  held only a name would open from a file correctly for as long as every lazy row's face lives
  in its product's part, and would throw at its first click the day one does not (§0.4,
  reframe 3; §10, 1).
- **A file saved before the arc that holds a toolbar is refused, whole and in words.** MEASURED
  (`old-file-saved-today.txt`: saved on today's build; `old-file-on-the-new-build.txt` and
  `-lazy.txt`: opened on the scratch copy, on each page): the widget file says to the person
  `Cannot load this file: it uses TextBoxCreatorButtonWdgt, ExternalLinkCreatorButtonWdgt,
  VideoPlayCreatorButtonWdgt, WorldMapCreatorButtonWdgt, USAMapCreatorButtonWdgt, which this build
  does not have`; the world snapshot is refused with the same names and `Your desktop has been
  left as it was.` Nothing lands, no part is fetched, page errors none. Which files: any world
  saved with a Slides, a Dashboards or a Patch programming window open (each docks a toolbar
  with creators), or with a Super, Windows or Plots toolbar floating. Decision D4.

### 5.6 The pictures that move: three, all of the code browser

U2 removes 26 classes and adds 4, and three tests picture a list or a count of classes. MEASURED
on the scratch copy (recaptured on both pointers at dpr 1 and 2, each recapture's gate the whole
suite, green; `moved-references-u2.json` has each hash before and after):

| test, picture | what it shows | what moves |
|---|---|---|
| `SystemTest_macroInspectorFindsByName`, image_1 | the code browser walked to `Point3D`, the plots package's classes listed | the list holds `PlotProducts` where five creator classes stood, and is four rows shorter |
| `SystemTest_macroFindInCodeFromASelectedName`, image_5 | the bubble that says how many classes declare `createAppearance` | "121 classes" where it read "145" (25 leaf classes gone, `CreatorButtonWdgt` now declares it) |
| `SystemTest_macroFindInCodeInUserModeAndWithNoReceiver`, image_3 | the authoring package's classes around `MarkWdgt` | the list is 17 classes shorter, so its thumb and the rows in view move |

One assertion's number moves with them, in the first test's text: the classes that declare
`colloquialName`, 82 to 81 (two leaf classes declared it, `CreatorButtonWdgt` now does).
MEASURED (`grep -rlE '^  createAppearance:'` over `src`): 145 files at `64c67779`, 121 on the
scratch copy. No other picture of the suite moves (the recaptures' gates; U2's presuite, §5.7).

Ten tests find a creator by its leaf class today (`w instanceof TextBoxCreatorButtonWdgt`), and
an eleventh names one in its prose; U2's tests patch rewrites each finder to the product's name
(`w.productName is "text box"`), and their pictures do not move (Appendix B.3 lists them).

### 5.7 The new tests on every axis; the gates, the presuites, the gauntlet

- **U1's test on the tree before the swap** (a clone at U0 and U1, the 25 creator classes in
  place; `products-test-before-the-swap.txt`): 6 runs of 6 pass on the real clock; then dpr 2, a
  finger at dpr 1 and 2, by script under both pointers, the virtual clock and three irregular
  schedules of it, `--speed=normal`, and WebKit under a finger at dpr 2: 17 runs, all pass. Its
  follower proof is clean on both pointers (zero `WORLD_INVENTORY_` lines).
- **U1's test after the swap**, not a byte of it changed (the final tree; `new-tests-axes.txt`):
  it passes on the nine axes a leg plays (dpr 1 and 2, each pointer, by script under each
  pointer, the virtual clock, `--speed=normal`, WebKit under a finger at dpr 2), and its follower
  proof is clean on both pointers.
- **U0's test** (the same file): it passes with the fix on those nine axes, its follower proof
  clean on both pointers, and fails without the fix at dpr 1 (§5.1).
- **The static gates**: every one passes on the build of each unit that changes the build's
  inputs (U0, U2, U3: the `static` leg of the presuites below). One number moves, by the patch:
  the layering gate's marker ceiling, 38 to 36 (two sanctioned calls go with the classes that
  carried them, §3.3). A second number moves by the same patch, also
  down: the docs ratchet's size of `Fizzygum/CLAUDE.md`, 35643 bytes to 35632 (a sentence of it
  is shorter).
- **The presuites** on the scratch copies: green, every one of its 13 legs PASS, three times: U0 and U1
  in one run, on the clone before the swap at U1 (U1 adds a test and no source; 321 s); U2
  (386 s); U3 (341 s). `scratch-validation.txt` has each verdict line.
- **The four gauntlet-only audits** on the tests this arc adds and touches: each exit 0 over the
  17 tests of `touched-tests.txt`, on the final tree: island truth (76 kept buffers and 28 whole
  repaints compared), tier naming (no leak), settle (no settle in a callback), capstone (no
  careless push, no layout scheduled during paint).
- **The gauntlet** on the scratch copy at the last unit: three runs, two red on one leg and one green
  (`scratch-validation.txt` has the three verdict lines and what follows).
  - **The first two: 33 of 34 legs PASS, and `selftests` FAIL(passed-alone).** Each time 30 of that
    leg's 31 files passed in the run, and ONE failed in the run and passed alone: fg's own
    `Fizzygum/buildSystem/fg-gauntlet-selftest-headless.js`, which plays `fg gauntlet` over fake
    legs in a temp workspace. It failed 1 of its 46 cases in the first run and 2 in the second.
    Beside the first run as it started stood another run of the author's, holding a browser;
    beside the second, nothing.
  - **The third: `GAUNTLET EXIT=0 OK`, its 34 legs PASS, in 57 min**, on the same tree, with one
    line added to the scratch copy's `run-selftests.js` to keep a failed file's whole output (it
    acts only when a file fails; taken out again afterwards).
  - **What is known of the failure.**
    - MEASURED: every file that self-test reads is the same, byte for byte, in the scratch copy
      and at `64c67779` (`cmp` of fg, its five modules, `legs.js`, the self-test and the verdict
      helper), and it starts its inner `fg` with an environment of its own (PATH, HOME and its
      rails): this arc's edits do not reach it.
    - MEASURED: replayed with its whole output kept, it passed 7 runs of 7 under load (one
      beside 40 processes each burning a core, six beside the suite at 16 shards, three copies
      at once).
    - MEASURED: the two red runs were the slow ones, their `selftests` leg 2250 s and 1864 s against
      1660 s green, the file itself 222 s and 206 s against 105 s.
    - MEASURED: both times the failing cases were among the file's first seven (the leg's log
      keeps a failed file's last 40 lines: 39 cases ok, from the eighth on).
    - MEASURED, by two plants: every fake step runs under a quiet bound of 2 seconds counted from
      its start (`FG_QUIET_SECS: '2'`), and ONE step that waits 2.6 s before its first line
      gives each run's signature. The first `gate` step late: `SELFTEST FAIL — 1 of 46 cases`,
      the first case, `fg: quiet for 2 s (its log did not grow) — leg gate`. The fifth case's
      failing step late: `SELFTEST FAIL — 2 of 46 cases`, the fifth and the sixth.
    - PLACED AND FIXED the same day, after this plan was written (the commit "fg: a bound judges
      a program still running", which follows this plan's own). MEASURED: the self-test's first
      seven cases, replayed 160 times beside the suite at dpr 2 on 16 shards, failed 4 runs, and 7
      of a second 160, the same way; and every one of the 19 steps the quiet rule had "killed" in
      the workspaces kept had already ENDED by itself, the kernel showing it ended and its own
      exit code 0. fg had been away 2 to 9 s in its own synchronous `ps` snapshots, and ran the
      bound's timer before its event loop handed it the exit. `lib/fg-supervisor.js` now takes
      a bound's verdict past the loop's look at what ended: 0 runs of 160 failed under the same
      load, and the whole self-test, three copies at once beside suites at dpr 2, failed 15
      runs of 18 as it was and passed 9 of 9 as it is. A step starting late (the two plants
      above) is a second way to the same lines, not what happened: the self-test now sets its
      bound of seconds only in the two cases about the quiet rule, and both plants pass.
  - **What follows for this plan.** The red leg was not this arc's doing (the first point above),
    and its cause is fixed in the tree the executor starts from: a `selftests` leg failing on
    fg's own self-test is not expected. One met is a failure of something the plan did not
    touch, under the start prompt's rule (§9, Appendix D).
- **The patches reproduce the scratch copy.** Each unit's patches, applied in order to fresh
  clones of both repositories at `64c67779` / `45f8af7274`, give the scratch copy's tree at that
  unit: the Fizzygum tree the same, no path of the tests differing (pictures aside: a tests patch
  carries none, the unit captures them). No patch touches `docs/BACKLOG.md`, `docs/plans` or
  `docs/archive` (`scratch-validation.txt`).

### 5.8 Two sizes for one thing (decision D1)

MEASURED on today's build (`prototype/two-sizes.js --mode=classes`, `two-sizes-today.txt`, the
pairs pictured in `prototype/results/two-sizes-today/`, and after U3 in `two-sizes-after/`):

| the thing | from the demo menu | from its toolbar creator |
|---|---|---|
| a link | 405 × 50, in the hand | 330 × 65 |
| a link to a video | 405 × 50, in the hand | 330 × 65 |
| a calculating node | a window 460 × 400, on the desktop | 260 × 265 |
| an empty window | a window 300 × 300, on the desktop | 200 × 200 |
| a slider | 20 × 100, in the hand | 20 × 100 |

and after U3 on the scratch copy (`--mode=rows`, `two-sizes-after.txt`): each of the five pairs
reads `THE SAME THING AT THE SAME SIZE`. The menu's link and link to a video come at 330 × 65, its
calculating node at 260 × 265, its empty window at 200 × 200, the slider as before. The two
windows still open on the desktop, each with its corner 50 to the left of the pointer and 100
above it: the calculating node's did before, the empty window's opened AT the pointer (its maker
gave no place).
The same probe shows the two things that are NOT a creator's product and that no unit changes:
the icon gallery's "World map" and "USA map" hand out the icon at the gallery's size (50 × 40, in
the icon ink) where the creators make a map of 240 × 125 and 230 × 145 in grey.

---

## 6. Decisions

Five, the owner's. **TAKEN 2026-12-26: the recommended answer, (a), for each** (the owner's
go-ahead on this plan as presented with these recommendations). The patches and the start
prompt (Appendix D) are written for those answers. The table stays as the record of what was
asked; its last column says what another answer would have changed in the run.

| # | the question, simply | the choices | recommended | another answer changes |
|---|---|---|---|---|
| **D0** | The new products test met an old paint fault: the shadow of a map (or of any icon, or of the clock) can keep one wrong pixel after something is carried across it, and which pixel depends on how the machine paced the drag. Fix it here, first? | **(a)** Fix it in this arc, as U0: five lines of one method, its own test, its own commit. **(b)** Leave it, and have the products test never carry a thing across an art widget's shadow. | **(a)**. Without the fix the products test is a flake: at single density it failed 13 runs of 15 and passed 2, each time on one pixel of a map's shadow (§5.1), which no reference picture can live with. The fix moves no picture and costs nothing where it matters (a whole repaint is as fast as today); it costs up to 3 ms in one rare case, a small repaint over a map stretched to 1200 pixels wide on the software canvas at double density (§5.1). | (b): skip U0; U1's test then needs its drags laid out again so that nothing crosses a map or its shadow, and new pictures: that test is not written, so stop and ask. |
| **D1** | Five rows of the developer's demo menus make the same thing as a toolbar creator, four of them at another size (a link 405 × 50 against 330 × 65, an empty window 300 × 300 against 200 × 200, a calculating node 460 × 400 against 260 × 265). Which size is the product's? | **(a)** The toolbar's: the menus read the product table (U3), the six menu recipes go. Seen (§5.8's pictures): the menu's link then shows its words larger, as the toolbar's does (a link fits its words to its box), and the menu's calculating node, narrower, shows no title in its bar, as the toolbar's shows none today. **(b)** The menu's: the table takes the menu's sizes, every creator's product changes size, the products test's pictures are taken again. **(c)** Leave both. | **(a)**. The toolbar's sizes are what every test and every person off the developer menus has seen; no test runs the menu rows (§1.4). | (b): U2's table rows carry the menu's sizes and U1's test is recaptured after U2: stop and ask, that is another plan. (c): skip U3. |
| **D2** | An older design note, `creation-and-templates-plan.md` (July), proposes folding "the creator zoo" among other things. This plan does that one part of it. What happens to the note? | **(a)** It stays open, with a dated line at its head saying its §4.3's creator buttons are done here; its fate is decided when 5b is planned. **(b)** Archive it now as superseded. | **(a)**. Its other three ideas overlap 5b, which is not planned yet. | (b): U4 moves it to `docs/archive/` with a status stamp and an INDEX line instead of adding the pointer. |
| **D3** | The demo menu "Windows" has two rows, "Empty window" and "Empty internal window", that do exactly the same thing (the same four lines, twice). Keep both? | **(a)** Remove the second row. **(b)** Keep both rows, both making the table's empty window. | **(a)**. No test opens that menu (§1.4). | (b): one line of U3's source patch stays (Appendix B.4 says which). |
| **D4** | A file saved BEFORE this arc that holds a toolbar with creators (a world saved with a Slides, Dashboards or Patch programming window open, or a floating toolbar) names creator classes that no longer exist. After this arc it is refused, in words, the desktop left as it was (§5.5). Accept that? | **(a)** Yes: no shim, as ruled for old sheets in the keys arc (R8) and under the standing rule that saved files carry no compatibility obligation. **(b)** A loader table that maps the 25 old class names to rows. | **(a)**. A shim is about 40 lines that stay for ever, for files nobody is known to have. | (b): stop and ask: the shim is not designed here. |

Not decisions, stated so nothing is a surprise:

- **Ten creators read differently in a menu** ("video play creator button" becomes "link to
  video creator button", §5.3). The name now comes from the product, where it came from the
  class. No picture shows one.
- **Pick-then-press.** The owner agreed on 2026-12-26 that the survey's 5b should make a creator
  pick-then-press. Nothing here depends on it and nothing here builds it.
- **The empty window from the demo menu opens 50 px left of and 100 px above where it opened**
  (U3): it now stands by the pointer as every other window those menus open does.

---

## 7. The units

One unit is one commit in each repository it touches. U0, U1, U2 and U3 each close on a green
`/Users/davidedellacasa/code/Fizzygum-all/fg presuite`; U4, docs only, on the arc's one green
`fg gauntlet`. The start prompt grants each commit on that green gate, and no push. The order is
U0, U1, U2, U3, U4. U0 stands alone. U1 is written to stand before U2: it is the claim U2 must
not change. U3 needs U2.

Where a step gives a path that starts with `Fizzygum/` or `Fizzygum-tests/`, it is relative to the
workspace root, `/Users/davidedellacasa/code/Fizzygum-all`. `PLAN` stands for
`Fizzygum/docs/plans/toolbar-rosters-as-data` (write the path out in a command: a shell variable
does not outlive one).

**If a patch does not apply** (`git apply --check` fails: the tree moved since `64c67779` /
`45f8af7274`): do not force it. Read Appendix B, which says for each file what changes and gives
the new code, re-read each method it names in the tree you have, and make the same change by
hand. Then diff your result against the patch's intent hunk by hunk.

**The dated notes.** One note in the patches carries the date `2026-12-26`, the day this plan was
written to run: in `Fizzygum/buildSystem/check-layering.js`, U2's, beside the settling-call
marker ceiling it LOWERS from 38 to 36 (two marked methods go with their classes). If you commit
U2 on another day, write that day in it. U2's same patch banks the eleven bytes
`Fizzygum/CLAUDE.md` loses, in `buildSystem/check-doc-narration-baseline.json` (35643 to 35632).
No other ceiling, record or baseline moves in this arc; if a gate asks for one, stop and report.

**A command's working directory.** A step that says "from `Fizzygum-tests`" means: change to
`/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests` in the same command. Give `--prelude=`
an absolute path, written out. The plan's own probes are run from the workspace root, by their
path: each finds the tests repository beside the `Fizzygum` folder above it and loads its
Puppeteer from there.

**A unit's pictures.** Three kinds of step name pictures, and each has its check:
- a NEW test's references are captured with
  `node scripts/capture-macro-test-references.js <name> --dprs=1,2`, then the same with
  `--pointer=finger`; each ends `DONE — references captured + verified`;
- the three inspector tests whose pictures move in U2 are recaptured with
  `node scripts/recapture.js --dprs=1,2 <names>`, then the same with `--pointer=finger` after
  `--dprs=1,2`, each in the background with a log (each recaptures, then plays the whole suite at
  both densities as its gate: about 12 minutes); each must end
  `VERDICT: ✅ RECAPTURE COMPLETE — the full suite is GREEN at every recaptured density`.
  **If a gate names any other failing test, stop: that is a picture this plan did not measure
  moving (§0.5 step 5). Capture nothing more and report it.**
- then, from the workspace root,
  `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/check-moved-references.js --unit=uN`
  holds what moved to the plan's measurement: expect its last line to begin `OK — `. A capture
  also rewrites the `.js` record of a test's other shots, pixels and names unchanged: commit
  those as they come.

**A unit's plants.** U0 proves its rule with one plant and U2 its rows with 118, on the tree you
built (the steps name them). A plant that leaves its test PASSING where the step says it fails
means the rule is not in your tree, or is held by nothing: stop and report.

### U0. An art widget's shadow is one picture under any repaint (decision D0)

Both repositories. Skip this unit only if the start prompt says the owner answered D0 otherwise
(§6 says what follows then).

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`: three clean repositories, the build
   FRESH. If it reads STALE, build first (step 3 has the command).
2. From the Fizzygum repository root: `git apply --check` then `git apply` of
   `docs/plans/toolbar-rosters-as-data/patches/u0-src.patch`. From the Fizzygum-tests root: the
   same for `../Fizzygum/docs/plans/toolbar-rosters-as-data/patches/u0-tests.patch`. `git apply`
   prints nothing when it succeeds, and nothing when it is run from another directory than the
   repository's root and skips every path: so read `git status --short` in each repository after
   it. Fizzygum shows one modified file, `src/Appearance.coffee`; Fizzygum-tests shows one
   untracked directory, `tests/SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt/`, with its
   two files. Read the source against Appendix B.1.
3. Build: `/Users/davidedellacasa/code/Fizzygum-all/fg build > /tmp/fg-build-run.log 2>&1` (in
   the background; about a minute and a half). Expect `BUILD OK` at the log's end.
4. Capture the test's references on both pointers ("A unit's pictures"), then
   `check-moved-references.js --unit=u0`: 4 pictures, none replaced, their hashes those of
   Appendix C.1. LOOK at the dpr 1 mouse picture beside Appendix C.1.
5. The test on every axis a leg plays. From `Fizzygum-tests`, each ending `TEST PASSED`:
   `node scripts/run-macro-test-headless.js SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt`,
   then the same with `--dpr=2`, with `--pointer=finger`, with `--pointer=finger --dpr=2`, with
   `--drive=script` and with `--drive=script --pointer=finger`. Then its follower proof, on both
   pointers:
   `node scripts/run-sequence-headless.js SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt SystemTest_macroAnalogClockInspectEdit`
   and the same with `--pointer=finger` before the names: zero `WORLD_INVENTORY_` lines.
6. The plant, on the tree you built. The same single run with
   `--prelude=/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/plants/silhouette-from-the-damage-corner.js`,
   which puts the old routine back in the page. Expect its line
   `PLANT installed: silhouette from the damage corner (the fix absent)` and `TEST FAILED`, on
   the picture and on
   `canvas byte-identical after world._fullChanged()+_repaintDamagedRects() (paint truthful: no stale/ghost region) — expected: no pixel differs found: 1 pixels differ, the first at device pixel (833, 492)`.
   The same with `--pointer=finger`: `TEST FAILED` too. With `--dpr=2` the plant leaves the test
   PASSING, and that is as measured (§5.1: at dpr 2 no edge of the map runs through a pixel's
   centre at this size): it is no finding.
7. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
   background. Expect `PRESUITE EXIT=0 OK` in `/tmp/fg-presuite.verdict`. **No reference of the
   suite moves** (MEASURED, §5.1). A test that fails on a picture here is a finding: stop and
   report.
8. Commit both repositories. Suggested messages:

    ```
    An art widget's shadow is one picture under any repaint

    Appearance._paintDamagedAreaAsBlackSilhouette draws the art into a
    scratch that starts at the widget's corner, never at the damage's, and
    blits the damaged part of it. Art is laid out in fractions of a pixel:
    under a translation that followed the damage, a pixel an edge ran
    through came out covered under one damage rectangle and bare under the
    next, and the screen kept whichever repaint came last.

    Unit U0 of docs/plans/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md.
    ```

    ```
    Tests: an icon's shadow is whole after a carry across it

    A USA map is carried across a world map's shadow in awaited steps and
    the screen is held to a whole repaint.

    Unit U0 of the toolbar-rosters-as-data plan (Fizzygum).
    ```

### U1. The products test (Fizzygum-tests only)

The test is written for today's creators and must pass BEFORE the swap: that it then passes
unchanged AFTER it is the arc's first claim. It needs U0 (§5.1: without the fix it flakes).

1. From the Fizzygum-tests root: `git apply --check` then `git apply` of
   `../Fizzygum/docs/plans/toolbar-rosters-as-data/patches/u1-tests.patch`. `git status --short`
   shows one untracked directory, `tests/SystemTest_macroEveryCreatorMakesItsProduct/`, with its
   two files. No build: a test is served where it lives.
2. Capture its references on both pointers ("A unit's pictures"), then
   `check-moved-references.js --unit=u1`: 16 pictures, none replaced, their hashes those of
   Appendix C.2. LOOK at its four dpr 1 mouse pictures beside Appendix C.2, which says what each
   shows: every product named there must be on its sheet, whole, and nothing else.
3. From `Fizzygum-tests`, each ending `TEST PASSED`:
   `node scripts/run-macro-test-headless.js SystemTest_macroEveryCreatorMakesItsProduct`, then
   the same with `--dpr=2`, with `--pointer=finger`, with `--pointer=finger --dpr=2`, with
   `--drive=script` and with `--drive=script --pointer=finger`. Then the follower proof on both
   pointers, as in U0's step 5, with this test's name first.
4. Keep what today's creators are, for U2. From the workspace root:
   - `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/products-fingerprint.js --mode=classes --out=/tmp/rosters-before.json`,
     then the same script with
     `--compare=Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/results/before-64c67779.json,/tmp/rosters-before.json`:
     its three `the change itself` lines each count `(0)` and its last line reads
     `25 creators, 400 facts compared: 0 DIFFERENCE(S) beyond the change itself.` (your tree's
     creators are the ones the plan measured).
     If it does not, the creators changed since `64c67779`: stop and report, the tables' rows
     were written from the measured ones.
   - `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/old-file-probe.js --save=/tmp/rosters-old-toolbar.json`.
     Expect the lines of `PLAN/prototype/results/old-file-saved-today.txt`. Keep the file: U2
     opens it.
   - `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/lazy-rosters.js > /tmp/rosters-lazy-before.txt`,
     then `diff /tmp/rosters-lazy-before.txt Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/results/lazy-rosters.txt`
     prints nothing.
5. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
   background. Expect `PRESUITE EXIT=0 OK`.
6. Commit Fizzygum-tests. Suggested message:

    ```
    Tests: every creator makes its product

    Each of the 25 products a toolbar's creator hands out is taken out of
    its toolbar by a click and by a drag, and held by its class and its
    size in words and in four pictures. The recipes of 21 of the 25 were
    run by no test.

    Unit U1 of the toolbar-rosters-as-data plan (Fizzygum).
    ```

### U2. A creator is a row

Both repositories. One commit each: the tables, the one creator class, the six rosters and the
removal of the 26 classes cannot land apart, and the tests that find a creator by its leaf class
fail between them.

1. From the Fizzygum repository root: `git apply --check` then `git apply`, for each of
   `docs/plans/toolbar-rosters-as-data/patches/u2-src.patch`, `u2-buildSystem.patch` and
   `u2-docs.patch`. From the Fizzygum-tests root: the same for
   `../Fizzygum/docs/plans/toolbar-rosters-as-data/patches/u2-tests.patch`. Read
   `git status --short` in each repository after it. Fizzygum: 27 files modified (17 under
   `src/`, 6 under `buildSystem/`, 3 under `docs/architecture/`, and `CLAUDE.md`), 26 deleted
   (the 25 creator classes and `ToolbarCreatorButtonWdgt`), and 4 untracked
   (`src/app-kit/ProductCatalog.coffee`, `src/authoring/AuthoringProducts.coffee`,
   `src/graphs-plots-charts/PlotProducts.coffee`, `src/maps/MapProducts.coffee`).
   Fizzygum-tests: 19 files modified, of 12 tests (the list is Appendix B.3's), no file added
   or deleted.
2. Read what you applied against Appendix B.3. Then confirm the classes are gone:
   `git -C Fizzygum grep -nE '[A-Za-z0-9]+CreatorButtonWdgt' -- src buildSystem docs/architecture CLAUDE.md | grep -vE '(^|[^A-Za-z0-9])CreatorButtonWdgt'`
   prints four lines, all of `buildSystem/check-layering.js`: its dated notes, which name
   `ElasticWindowCreatorButtonWdgt` and `ToolbarCreatorButtonWdgt` as history and stay; and
   `git -C Fizzygum-tests grep -lE '[A-Za-z0-9]+CreatorButtonWdgt' -- scripts Automator-and-test-harness-src tests ':(exclude,glob)tests/*/automation-assets/**'`
   prints nothing.
3. Build, as in U0's step 3. Expect `BUILD OK`. Three gates are the ones this unit could trip,
   and each must pass with no number adjusted beyond the patch's own: `check-part-edges` (a table
   named with no guard: MEASURED, removing one guard of `ProductCatalog.tables` fails it with
   `UNGUARDED_CLASS_REF`, `prototype/results/part-edges-unguarded-table.txt`), `check-layering`
   (its marker ceiling reads 36, down from 38, by the patch), and the syntax gate (a row is ONE
   line: a row broken over two lines does not survive the meta-system's member-by-member
   compile). A finding from a gate means a patch did not land as written: go back to step 2.
4. **The products test passes UNCHANGED.** `git -C Fizzygum-tests status --short -- tests/SystemTest_macroEveryCreatorMakesItsProduct`
   prints nothing (the swap's patch does not touch it), and from `Fizzygum-tests` the six runs of
   U1's step 3 each end `TEST PASSED`.
5. The fingerprint. From the workspace root:
   `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/products-fingerprint.js --mode=rows --out=/tmp/rosters-after.json`,
   then `--compare=/tmp/rosters-before.json,/tmp/rosters-after.json`. Its last line reads
   `25 creators, 400 facts compared: 0 DIFFERENCE(S) beyond the change itself.`, and its lines
   are those of `PLAN/prototype/results/fingerprint-compare.txt`.
   Any other difference is a row that does not say what its class said: fix the row from the
   class at `64c67779` (`git -C Fizzygum show 64c67779:src/…`), never the probe.
6. The rows, each held. From the workspace root:
   `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/run-row-plants.js` (about 6
   minutes; six browsers). Its last line reads
   `OK -- the control passes; every plant applied and failed the test`, and its lines are those
   of `PLAN/prototype/results/row-plants.txt`, each plant with the first claim it fails.
7. The rosters where parts load on demand:
   `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/lazy-rosters.js > /tmp/rosters-lazy-after.txt`,
   then `diff /tmp/rosters-lazy-before.txt /tmp/rosters-lazy-after.txt` prints nothing.
8. Files. From the workspace root:
   - `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/old-file-probe.js --load=/tmp/rosters-old-toolbar.json`:
     the lines of `PLAN/prototype/results/old-file-on-the-new-build.txt`: the widget file is
     answered `Cannot load this file: it uses TextBoxCreatorButtonWdgt, … which this build does not have`
     and nothing lands; the world snapshot is refused with
     `This world snapshot cannot be loaded here: … Your desktop has been left as it was.`; no
     page error either time (decision D4: this is the accepted cost, seen);
   - `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/old-file-probe.js --roundtrip`,
     then the same with `--page=index.html`: the lines of `PLAN/prototype/results/roundtrip.txt`
     and `roundtrip-lazy.txt` (on the lazy page: the maps absent before the load, in after it,
     and the world map's creator makes a map).
9. The three inspector pictures that move (§5.6): recapture
   `SystemTest_macroInspectorFindsByName SystemTest_macroFindInCodeFromASelectedName SystemTest_macroFindInCodeInUserModeAndWithNoReceiver`
   on both pointers ("A unit's pictures", above), then `check-moved-references.js --unit=u2`
   (12 pictures replaced, none added). LOOK at the dpr 1 mouse picture of each beside §5.6.
10. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
    background. Expect `PRESUITE EXIT=0 OK`.
11. Commit both repositories. Suggested messages:

    ```
    A creator is a row of a product table

    What a toolbar's creator shows and makes is one row of a table in the
    part of what the row makes (AuthoringProducts, PlotProducts,
    MapProducts), read by ProductCatalog. CreatorButtonWdgt is the one
    creator class: it holds its table and its product's name. A roster
    names its products (ToolbarWdgt._creatorsOf), and whether a lazy part's
    products are on offer is asked in one method, not on nine roster lines.
    The 25 creator classes and ToolbarCreatorButtonWdgt go.
    A file saved before with a toolbar's creators in it is refused (owner
    decision D4).

    Unit U2 of docs/plans/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md.
    ```

    ```
    Tests: a creator is found by its product's name

    Ten tests find a creator by the product it makes, where they named its
    class, and an eleventh's prose names the row; the count of classes that
    state a colloquial name is 81; three inspector pictures follow the
    shorter class lists.

    Unit U2 of the toolbar-rosters-as-data plan (Fizzygum).
    ```

### U3. The demo menus make a product by its row (decisions D1 and D3)

Skip this unit only if the start prompt says the owner answered D1 with (c) (§6).

1. From the Fizzygum repository root: `git apply --check` then `git apply` of
   `docs/plans/toolbar-rosters-as-data/patches/u3-src.patch`; from the Fizzygum-tests root, the
   same for `../Fizzygum/docs/plans/toolbar-rosters-as-data/patches/u3-tests.patch`.
   `git status --short`: one file modified in each, `src/demos/DemoMenus.coffee` and
   `tests/SystemTest_macroWindowsEmptyClosing/SystemTest_macroWindowsEmptyClosing_automationCommands.js`
   (one comment). Read it against Appendix B.4. If the owner answered D3 with (b), Appendix B.4
   says which one line stays.
2. Build, as in U0's step 3.
3. The five rows, each beside its creator's product. From the workspace root:
   `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/two-sizes.js --mode=rows --out=/tmp/rosters-two-sizes`.
   Expect the lines of `PLAN/prototype/results/two-sizes-after.txt`: in each of the five pairs
   the menu's and the creator's are the same class at the same extent.
4. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the
   background. Expect `PRESUITE EXIT=0 OK`. Its `menusweep` leg is this unit's test: it fires
   every row of the demo menus, the five among them (no SystemTest opens those menus, §1.4).
5. Each of the five rows, held. The sweep counts distinct actions, and the five rows share one,
   so its count cannot say each was fired. From the workspace root:
   `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/menu-rows-fire.js` (about half
   a minute; five browsers, each the sweep under a plant that makes `createProduct` throw for one
   product). Its last line reads
   `OK -- each of the 5 rows is fired by the sweep, which fails on its throw`.
6. Commit both repositories. Suggested messages (the second for Fizzygum-tests):

    ```
    The demo menus make a product by its row

    "Link", "Video link", "Calculating node", "Slider" and "Empty window"
    make the product its toolbar creator makes, by its row
    (DemoMenus.createProduct), at the one size the row states; their six
    recipes go, and with them the row "Empty internal window", a second
    "Empty window".

    Unit U3 of docs/plans/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md.
    ```

    ```
    Tests: a comment names what the empty-windows test builds

    It named two demo-menu methods that are gone.

    Unit U3 of the toolbar-rosters-as-data plan (Fizzygum).
    ```

### U4. The audits, the ledger, the gauntlet, the close

Fizzygum only, and docs only: after this unit's gauntlet NOTHING under `src/`, `buildSystem/`,
the tests or the harness may change. If something there must, the gauntlet is owed again.

1. The gauntlet-only audits, by name, on the tests this arc added or touched
   (`PLAN/prototype/results/touched-tests.txt`, one name a line), from `Fizzygum-tests`, one at
   a time. The list is one comma-separated word, built in the same command:
   `L="$(paste -sd, ../Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/results/touched-tests.txt)"; node scripts/island-truth-gate.js --tests=$L`,
   then the same with `node scripts/tier-naming-audit/tier-naming-gate.js`,
   `node scripts/notification-settle-audit/settle-gate.js` and
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exit 0 (MEASURED on the scratch copy,
   §5.7); exit 2 means it measured nothing. They are run here so that a fault of theirs is met
   before the 50-minute run, not in it.
2. `docs/plans/creation-and-templates-plan.md` (decision D2, the recommended answer): one dated
   line under its title, saying that its §4.3's creator buttons were folded by this plan
   (2026-12-26: a creator is a row of a product table, `docs/architecture/toolbars.md` §6) and
   that the rest of the note is weighed when the unification survey's 5b is planned. Change
   nothing else in it. Its §4.3 line of `docs/BACKLOG.md` is replaced as §11 words it, and stays
   open for the rest.
3. `docs/BACKLOG.md`, by `docs/README.md`'s filing rules 2 and 5 (read them):
   - This plan's own section (`### \`plans/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md\` — …`)
     leaves the index: its one item moves VERBATIM into a new section of this plan, placed just
     before "## 12. References" and titled
     `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`, as `- [x]` beside how it
     closed (the commits of the units that did).
     The same ledger takes §11's two "noted, not queued" lines.
   - Under `### plans/unification-survey-plan.md`: the status paragraph says §5's first run is
     done (where it says 5a has its plan); the §5 line is replaced by §11's line for 5b.
   - Leave every other line of BACKLOG.md as it is.
4. `docs/plans/unification-survey-plan.md`: §5's STATUS paragraph, which says 5a has its plan,
   says 5a is DONE, with the date and the path this plan has once archived,
   `docs/archive/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md` (see how §3's and §9's
   read). It keeps what differs from the survey's shape, and what stays: 5b, the owner's
   agreement of 2026-12-26 on pick-then-press, and its open question (does the tool stay picked
   after one use). The header's two STATUS sentences and §19's item 4 say 5a is done.
5. `/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration`, never piped: expect one line
   beginning `OK — `.
6. ONE `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in
   the background (~50 min). Kill the legacy screensaver first if `fg status` names it. Expect
   `GAUNTLET EXIT=0 OK` in `/tmp/fg-gauntlet.verdict`, every leg PASS. A leg that fails names
   itself; run that leg alone to place the fault.
7. The close, which the workspace's `.claude/skills/close-arc/SKILL.md` describes; read it, and
   where it differs from this step, this step stands (the run is unattended):
   - `git mv docs/plans/toolbar-rosters-as-data docs/archive/toolbar-rosters-as-data`; the status
     stamp at the top of this file (CLOSED, the date, each unit's commits in each repository, the
     gauntlet's verdict line); the `docs/archive/INDEX.md` line, shaped as its neighbours; an
     "As built" section of what this plan did not foresee, before the ledger.
   - The pointers to this plan's old path, outside the plan's own directory:
     `grep -rn 'plans/toolbar-rosters-as-data' Fizzygum/docs Fizzygum/src Fizzygum/buildSystem Fizzygum-tests/tests Fizzygum-tests/scripts Fizzygum-tests/Automator-and-test-harness-src | grep -v 'archive/toolbar-rosters-as-data/' | grep -v automation-assets`
     prints the BACKLOG and survey lines that name this plan: point each at the archive path,
     and any other doc line it prints. It also prints ONE test's line, the `provenance` of
     `SystemTest_macroInspectorFindsByName`, a dated note of history that names this plan by
     the path it had on 2026-12-26, as the same string names two older plans by theirs: leave
     it. The two new tests' `provenance` and the gate's note name the plan by its name, so no
     test and no gate is edited here.
   - The memory note: the session's memory directory holds `toolbar-rosters-as-data-arc.md` and
     its line in `MEMORY.md`. Update both: the arc is DONE, the commits, what it learnt that a
     later session would otherwise learn again.
   - `fg doc-narration` again (the moves changed docs): the same `OK — ` line.
   - Where the ritual asks for an END-OF-ARC REVIEW and to WAIT for approval: your final report
     IS the review, and this run's grant stands in place of the wait. Commit Fizzygum (one
     commit: the ledger, BACKLOG, the survey, the older note's line, the move, the stamp, the
     INDEX line), on the green gauntlet and the green `fg doc-narration`. Suggested message:

    ```
    Docs: a creator is a row of a product table; the plan archived

    BACKLOG: the plan's item is closed into the plan's ledger; the survey's
    §5 keeps its second run, the product as a tool in the hand. The older
    creation-and-templates note says which part of it is done. The plan
    moves to the archive with what it did not foresee.

    Unit U4 of the toolbar-rosters-as-data plan. Gauntlet: <its verdict line>.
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
  (add `--dpr=2`, `--pointer=finger`, `--drive=script`, `--prelude=/abs/plant.js`; `--all-logs`
  prints every console line of the page).
- A follower proof: from `Fizzygum-tests`,
  `node scripts/run-sequence-headless.js SystemTest_<new> SystemTest_macroAnalogClockInspectEdit`,
  and with `--pointer=finger`; zero `WORLD_INVENTORY_` lines.
- The fingerprint (U2): from the workspace root,
  `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/products-fingerprint.js --mode=rows --out=/tmp/rosters-after.json`,
  then the same script with
  `--compare=Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/results/before-64c67779.json,/tmp/rosters-after.json`.
  Its last line must read `0 DIFFERENCE(S) beyond the change itself`.
- The rows (U2): from the workspace root,
  `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/run-row-plants.js`. About six
  minutes, six browsers. Its last line must begin
  `OK -- the control passes; every plant applied and failed`.
- The rosters where parts load on demand (U2):
  `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/lazy-rosters.js`, its lines the
  same as `prototype/results/lazy-rosters.txt`.
- A saved toolbar (U2):
  `node Fizzygum/docs/plans/toolbar-rosters-as-data/prototype/old-file-probe.js --roundtrip`, and
  the same with `--page=index.html`.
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
  command. The plan's own probes are run from the workspace root, by their path.
- zsh does not split an unquoted variable into words: write a command's flags out, never keep
  several in one variable.
- **Never edit a source, a test or a gate while a build, a suite or a gauntlet is running**: a
  running operation owns its inputs.

---

## 9. Risks

| risk | how likely | what holds it |
|---|---|---|
| A row's recipe, size, face or hover words differ from the class it replaces | low | The fingerprint: 400 facts, before and after, 0 differences beyond the change itself (§5.3). U1's test, unchanged by the swap. The 118 plants: every fact of every row, and every name of every roster, wrong one at a time, fails U1's test (§5.4). |
| A product of a lazy part is offered where its part is not in, or missing where it is | low | `prototype/lazy-rosters.js`: the Slides, Dashboards and Super toolbars on the page where parts load on demand, with authoring alone, then the maps, then the plots: the same lines before and after (§5.5). `check-part-edges.js` fails the build on a table line with no guard. |
| A creator opened from a file cannot make its product | low | It holds its table as a class key, and the table is in its product's part (§3.3). `old-file-probe.js --roundtrip --page=index.html` (§5.5). |
| A file saved before the arc holds a toolbar | certain, where such a file exists | Decision D4. The refusal is whole and in words; nothing half-loads (§5.5). |
| The shadow fix moves a picture | none seen | The whole suite passes with the fix planted on today's build, and with it in the source on both pointers at dpr 1 and 2, no reference recaptured for it (§5.1). The fix makes the screen equal to a whole repaint, which is what every reference already shows. |
| The shadow fix costs time | measured | §5.1: equal to today on a whole repaint; up to 3 ms more on a small repaint over art stretched to 1200 px on the software canvas at double density; nothing measurable at a creator's sizes. |
| The patches no longer apply (the repositories moved) | depends on the day | §7, "If a patch does not apply": the names and Appendix B are the authority; apply by hand. |
| The three inspector pictures come out with other hashes | low | They are a function of the class lists and of two counts (§5.6). A different hash means a class was added or removed since: find which, do not capture over it. |
| A gate's count moves | measured | Two numbers move, both down, by U2's patch: the layering gate's marker ceiling, 38 to 36, with its dated note, and the docs ratchet's size of `Fizzygum/CLAUDE.md`, by 11 bytes. `WorldWdgt` stays at its method ceiling of 165 (§10, 13). No other ceiling, record or baseline moves; if a gate asks for one, stop and report. |
| The gauntlet's `selftests` leg fails on fg's own self-test, the machine loaded | seen in two of the scratch copy's three gauntlets, before its cause was fixed | §5.7: `fg-gauntlet-selftest-headless.js` failed in the run (one case of 46, then two) and passed alone, both times; it reads no file this arc changes; fg's supervisor judged a step that had ended, and is fixed in the tree the executor starts from. Met again, it is new: the start prompt's rule for a failure of something this plan did not touch (`fg killz`, the gauntlet once more; a second failure of the same thing is a finding to report, with the leg's kept log). |
| A demo menu row breaks | low | `fg menusweep` fires every row (U3, in the presuite), and `prototype/menu-rows-fire.js` shows each of the five fired: the sweep fails on a throw planted in each. No SystemTest runs them (§1.4). |

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

1. **A creator that holds only its product's name.** `new CreatorButtonWdgt "world map"`, the
   table found at each use. One argument and one field fewer. It works today, and by an accident:
   the loader brings a lazy part in for the classes a file names, a string names none, and what
   would bring the maps in is the creator's face, saved as a record of an appearance class that
   happens to live in `src/maps` (MEASURED, §5.5: the counterfactual file still brings the maps
   in, through the face). All seven lazy rows' faces live in their product's part today (READ);
   no gate requires it. With the table held the part comes in by the build's own rule (§3.3).
   Do not re-attempt for brevity alone.
2. **One table, in `authoring`, with the plots' and the maps' rows guarded.** A row names its
   face and its product's classes bare, so each of those six rows would need its guard on its
   line (`check-part-edges.js` reads a line at a time), and the plots toolbar's row too. That is
   the nine guarded roster lines of §1.2 moved, not removed, and it puts the plots' recipes in
   a part that does not have the plots.
3. **The rows on the rosters** (each toolbar states face, recipe and size inline). The text box
   is on three rosters, the links, the maps and the plots on two: three recipes and three sizes
   for one product, which is the fault of §1.4 multiplied.
4. **A product declared on its own class** (`TextWdgt.asProduct`, read by a scan of every class).
   READ (the 16 rows that make a thing): eight are compositions with no class of their own, a
   window around a plot (four), around a palette (two), around a calculating node, around a
   panel. There is no class to declare them on.
5. **A registry the parts fill as they load** (`ProductCatalog.register` called by each part).
   A second mechanism where an existence test is enough, and a page-lifetime store: it would owe
   a line to the world teardown's contract (B) (`Fizzygum/CLAUDE.md`, "ONE world teardown") and a
   test that it is forgotten. Three guarded lines owe nothing.
6. **Keeping `ToolbarCreatorButtonWdgt` as the class of the nine.** Then a roster picks a class
   per name, and "is this product a tool window" is stated twice, by the row's recipe and by the
   class chosen for it. It is one fact of the row.
7. **Letting a tool window take the common landing** (dropping `opensOnTheDesktop`). It is a
   behaviour change: a tool window would be placed INTO a slide or a document that is open, and
   would become a step of that surface's history. MEASURED (§5.4, the nine `opensOnTheDesktop`
   plants): each of the nine fails the products test on its line of what a click added to the
   desktop, the tool window having been placed into the document that stood open. Out of this
   arc, which changes no behaviour; the survey's 5b decides what a tool window's creator is.
8. **Keyed rosters for every toolbar** (each cell keyed by product name, reconciled as the paint
   toolbox's is). Nobody adds a creator at run time today. It is 5b's, with "Make my own".
9. **For the shadow: a scratch the size of the damage, drawn under a fixed translation.** A
   canvas's origin is its corner: bringing the damaged part to it IS the translation that moves
   the sum (§1.5). There is no damage-sized scratch that draws the art where a whole repaint does.
10. **For the shadow: blacken only the damaged part** (the box's scratch, then
    `HTMLCanvasElement.blackSilhouetteOfRect` of the damage). MEASURED
    (`prototype/results/shadow-cost.txt`): it wins where the damage is small and the widget
    large (a map stretched to 1200 × 625, SWCanvas, dpr 2: 0.5 ms against 2.8) and LOSES on a
    whole repaint, the common one, by the copy it adds (17.8 ms against 11.8). The plain box
    scratch equals today's cost on a whole repaint.
11. **For the shadow: a silhouette kept per widget.** A new kept paint, with its invalidation on
    every change of the art, the ink, the extent and the alpha, and a world-teardown line. It
    would make a shadow repaint cheaper than today's. It is a design of its own, filed (§11).
12. **For the products test: an order of drags that never carries art across art.** It would
    pass on today's tree and hide the fault. A test of the maps must not depend on what it was
    carried across.
13. **A `WorldWdgt.frameHuggingPayload` that makes a tool window without adding it**, split out
    of `openFrameHuggingPayload`. Tried on the scratch copy: it is `WorldWdgt`'s 166th method
    against a ceiling of 165 (`check-complexity-ratchets.js`), and the world is the wrong home:
    the window is the toolbar's. `ToolbarWdgt.inAWindowOfMyOwn` is three lines where the fact
    lives, and `WorldWdgt` is untouched.
14. **`CreatorButtonWdgt` moved into `authoring`.** It is named by the plots toolbar's roster
    through `ToolbarWdgt._creatorsOf`, which is `app-kit`'s, and a class the base layer makes
    must be in the base layer.

---

## 11. Out of scope, and what to file

What this arc leaves, each with where it goes. The end of this section has the lines U4 writes,
word for word.

- **5b: a creator a person picks, then presses where the thing goes; "Make my own" for a
  product.** The survey's second half of §5, Large, a UX change. The owner agreed on 2026-12-26
  that a creator should be pick-then-press; whether the tool stays picked after one use is open.
  It needs a plan of its own, and it is why a creator had to become data first.
- **`docs/plans/creation-and-templates-plan.md`** (2026-07-18, design-stage, owner-gated). Its
  §4.3, "fold the creator zoo", is what this plan does for the creator buttons; its §4.1, §4.2
  and §4.4 (a factory widget, an app as a factory, templates) overlap 5b. U4 adds a dated pointer
  at its head; its fate is decided when 5b is planned (decision D2).
- **A tool window's creator is not a step and not the focus** (§1.3), and never places into an
  open slide. Kept as it is, as `opensOnTheDesktop`. Whether a tool window should be a step of
  the desktop is a question for 5b.
- **A silhouette kept per art widget** (§10, 11): a shadow repaint cheaper than today's. One line,
  low: nothing measured asks for it.
- **The demo menus' bare plots and the icon gallery's maps** (§1.4): other things than the
  creators' products, left as they are.
- **A check that no two tables offer one name.** `ProductCatalog.tableOffering` answers the first
  table that has the name; 25 names, all different today (MEASURED, the fingerprint's keys). A
  gate for a collision that three files could show is not worth its lines; say so in the reader's
  comment (the patch does).
- **Old files.** A file saved before this arc that holds a toolbar is refused in words (§5.5). No
  shim is built (decision D4, the standing ruling of the keys arc's R8).

**What U4 writes in `docs/BACKLOG.md`** (an open item is one `- [ ] ` line of 325 characters at
most; the docs ratchet measures it):

1. Under `### plans/unification-survey-plan.md`, the line that begins `- [ ] ⛔ §5 ` is replaced
   by:

   ```text
   - [ ] ⛔ §5b (Large; owner agreed 2026-12-26: pick, then press; open: does the tool stay picked after one use): creators and templates as tools in the hand, and the tool cell's lid goes; 5a done (`archive/toolbar-rosters-as-data/`); takes up "Any widget class drawn out by its box" above
   ```

2. Under `### plans/creation-and-templates-plan.md`, the line that begins `- [ ] §4.3: ` is
   replaced by (decision D2, answer (a)):

   ```text
   - [ ] §4.3: fold the creator zoo (WidgetFactory/MenusHelper "new X") onto the two primitives; the creator buttons are done (`archive/toolbar-rosters-as-data/`) — second wave
   ```

3. Nothing else is queued by U4. (The line filed when this plan was written, fg's own gauntlet
   self-test failing the scratch copy's `selftests` leg, was closed by its fix: §5.7.)

   Beyond those, two things are NOTED in this plan's ledger (U4's step 3), not queued, being
   low and reached by nobody today: a silhouette kept per art widget (§10, 11), and a check
   that no two product tables offer one name.

---

## As built (2026-12-27): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited from its repository's root, with the file counts §7 states,
and no gate asked for a number the grants do not name. Every figure a unit asks to compare was the one given: the 400
facts of the 25 creators, with no difference beyond the change itself, on today's classes (U1) and on the rows (U2);
the 118 row plants, each failing the products test; the lazy rosters, line for line; a file saved before, refused in
the same words; both round trips; the five demo-menu products at their creators' sizes, each row fired by the sweep;
the two new tests' 20 references and the 12 replaced pictures by their hashes; the four audits of U4 on the 17 touched
tests. No other picture moved and no other test failed. Nothing was stopped on. What follows is the rest.

**The base had moved.** The plan was authored on Fizzygum `64c67779` and Fizzygum-tests `45f8af7274`. Before U0 the
fault of fg's supervisor that §5.7 names was fixed and pushed (Fizzygum `e158f163`, Fizzygum-tests `d121740e67`). No
patch touches a file that fix changed, and each applied to the new base as written.

**The session.** Appendix D's prompt was written for a fresh session. The session that authored the plan ran it
instead, the same night, on the owner's word and under that prompt's grants and limits.

**The days.** U0 and U1 were committed on 2026-12-26; U2, U3 and this close on 2026-12-27. The dated reason beside the
layering gate's ceiling says the 27th, as U2's step asks of a commit made on another day, and the line at the head of
`creation-and-templates-plan.md` carries that day too, where U4's step 2 wrote the 26th.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3628 s, 678 tests in the dpr 1, dpr 2 and WebKit suites and 659 under the finger, no failure and no picture
moved. Nothing under `src/`, `buildSystem/`, the tests or the harness changed after it. The presuites closed U0 in
365 s, U1 in 355 s, U2 in 368 s and U3 in 367 s.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The section's own paragraph, as it stood there: AUTHORED 2026-12-26, plan only, written to run cold; its edits are proven on a scratch copy of both repositories and stand beside it as patches. Its five decisions (its §6) the owner took as recommended, 2026-12-26.

- [x] Execute it, U0 to U4: the 25 creator classes and their second base become rows of three product tables read by one class; five demo-menu rows read the same rows; an old shadow fault its new test met is fixed first. A file saved before that holds a toolbar is then refused, in words. — CLOSED 2026-12-27: U0 is Fizzygum `69940c7b` with Fizzygum-tests `2baef71f13`, U1 is Fizzygum-tests `d787b88d81`, U2 is Fizzygum `37448ba2` with Fizzygum-tests `4c2ce0f130`, U3 is Fizzygum `bcfc2055` with Fizzygum-tests `f69d341392`, and U4 is the commit that archives this plan.
- Noted, not queued (§10, 11): a silhouette kept per art widget, which would make a shadow repaint cheaper than today's; nothing measured asks for it.
- Noted, not queued (§11): a check that no two product tables offer one name; `ProductCatalog.tableOffering` answers the first table that has it, and the 25 names all differ.

---

## 12. References

- `docs/plans/unification-survey-plan.md` §5 (this item), §0.5 (the survey's protocol), §17 (the
  case law to read before designing).
- `docs/archive/keys-to-the-focus/keys-to-the-focus-plan.md`: the model of this plan's shape and
  method (a scratch copy of both repositories, patches proven on fresh clones, a plant per rule).
- `docs/architecture/toolbars.md`: §1 (a toolbar, a cell, a Template), §3 (who a tool works for),
  §6 (a creator's click and drag), §8 (writing a tool).
- `docs/architecture/build-and-packaging.md`: the partition, `requires`, "A lazy part needs an
  entry point that CAN await", the `app-kit` base layer.
- `docs/architecture/lint-and-static-checks.md`: the gates this plan meets (`check-part-edges.js`,
  `check-layering.js` and its marker ceiling, `check-complexity-ratchets.js` and its method
  ceilings, `check-menu-actions.js`, `check-call-separation.js`).
- `docs/architecture/serialization-duplication-reference.md`: class keys, and how a file's lazy
  classes are found before it loads.
- `docs/architecture/widget-authoring-guidelines.md` §5 (`createAppearance`), §10 (menus and
  `colloquialName`).
- `docs/archive/paint-tools-as-classes-plan.md` and `docs/architecture/paint.md` §6: the paint
  toolbox's table of faces, the first roster as data.
- `src/AppCatalog.coffee` (its header: why a table is a method with one line per row) and
  `src/AppLauncherWdgt.coffee` (`forApp`).
- `docs/archive/undo-of-made-widgets/`: a creator's click as a step of its surface.
- `docs/archive/build-arc-4-dynamic-parts-plan.md`: why the creators moved into the parts they
  make from.
- `docs/plans/creation-and-templates-plan.md`: the older design note (decision D2).
- `Fizzygum-tests/DETERMINISM.md`: the suite's byte-exact contract, which U0's fault broke
  without a test to say so.
- Memory notes of the workspace (for the session that has them): `keys-to-the-focus-arc.md`,
  `control-drag-declared-meaning-arc.md`, `gauntlet-cadence.md`.

---

## Appendix A. The prototype, the scratch copy, and what each measured

Everything here is under `docs/plans/toolbar-rosters-as-data/`. Nothing in it is loaded by the
build, a gate or a leg; the scripts read and write nothing but what each header says. Each probe
finds the tests repository beside the `Fizzygum` folder above it and takes `--build=` for another
build than the workspace's.

### A.1 The files

| file | what it is |
|---|---|
| `patches/u0-src.patch`, `u0-tests.patch` | U0's edits: one method of `src/Appearance.coffee`; the shadow test's two files |
| `patches/u1-tests.patch` | U1's: the products test's two files |
| `patches/u2-src.patch`, `u2-buildSystem.patch`, `u2-docs.patch`, `u2-tests.patch` | U2's: 47 source files (4 new, 26 deleted, 17 edited), 6 files of the build, 4 docs; 19 files of 12 tests |
| `patches/u3-src.patch`, `u3-tests.patch` | U3's: `src/demos/DemoMenus.coffee`; one comment of one test |
| `new-test/SystemTest_macro…/` (two) | the two new tests' two source files each, as the tests patches add them (for reading; the patches are what you apply) |
| `prototype/products-fingerprint.js` | what each of the 25 creators is and makes, 16 facts each, read off a built page; `--compare=` prints every difference (§5.3) |
| `prototype/run-row-plants.js` | plays the products test bare and under 118 plants, one per fact of a row and per name of a roster (§5.4) |
| `prototype/menu-rows-fire.js` | plays the menu sweep under five plants, one per product row of the demo menus (U3) |
| `prototype/lazy-rosters.js` | what the Slides, Dashboards and Super toolbars offer while the maps and the plots are absent, and once each is in (§5.5) |
| `prototype/old-file-probe.js` | saves a toolbar's window and a world on one build, opens them on another; a round trip on one build; the two counterfactual files (§5.5) |
| `prototype/two-sizes.js` | each thing a creator and a demo-menu row both make, the pair pictured side by side (§5.8) |
| `prototype/shadow-cost.js` | what one shadow repaint costs by today's routine and by U0's (§5.1) |
| `prototype/plants/silhouette-from-the-damage-corner.js` | U0's ABSENCE as a page plant: today's routine put back (U0's step 6) |
| `prototype/plants/silhouette-canonical-origin.js` | U0's FIX as a page plant, for today's build (§5.1: the whole suite under it) |
| `prototype/derive-moved-references.js`, `check-moved-references.js` | which pictures a commit moves; a tree held to a unit's measurement (§5.6, §7) |
| `prototype/diffbox.js` | the box of the pixels in which a picture differs from its reference, and a crop of the two side by side |
| `prototype/results/` | what each of the above printed when the plan was written |

`prototype/results/`: `who-runs-the-recipes.txt`; `suite-with-the-fix-planted.txt`,
`products-test-without-the-fix.txt`, `shadow-cost.txt`; `before-64c67779.json`, `after.json`,
`fingerprint-compare.txt`; `row-plants.txt`, `menu-rows-fire.txt`; `lazy-rosters.txt`,
`part-edges-unguarded-table.txt`, `roundtrip.txt`, `roundtrip-lazy.txt`,
`name-only-counterfactual.txt`, `name-only-face-elsewhere-counterfactual.txt`,
`old-file-saved-today.txt`, `old-file-on-the-new-build.txt`, `old-file-on-the-new-build-lazy.txt`;
`moved-references-u0.json`, `-u1.json`, `-u2.json`; `products-test-before-the-swap.txt`,
`new-tests-axes.txt`; `touched-tests.txt` (17 names); `two-sizes-today.txt`,
`two-sizes-after.txt` and the pairs' pictures in `two-sizes-today/` and `two-sizes-after/`;
`scratch-validation.txt` (the presuites' and the gauntlet's verdict lines, the audits' closing
lines, the patch proof's lines).

### A.2 The runs

On today's build (the working trees, nothing changed):

| run | result |
|---|---|
| `fg whoruns` on each creator class's recipe and each demo maker | 21 of 25 recipes run by no test; the six makers by none (`who-runs-the-recipes.txt`, §5.2) |
| `products-fingerprint.js --mode=classes` | `before-64c67779.json`: 25 creators, 16 facts each |
| the whole suite under `plants/silhouette-canonical-origin.js`, dpr 1, 8 shards | 676 tests, 0 failed, the plant installed in all 8 pages: the fix moves no picture (`suite-with-the-fix-planted.txt`) |
| `shadow-cost.js` | §5.1's table (`shadow-cost.txt`) |
| `lazy-rosters.js` | `lazy-rosters.txt` |
| `old-file-probe.js --save=` | a Slides toolbar's window and a world, each naming five creator classes (`old-file-saved-today.txt`) |
| `two-sizes.js --mode=classes` | §5.8's table (`two-sizes-today.txt`) |

On the plan's edits (the scratch copy):

| run | result |
|---|---|
| `fg presuite` (the build, the static gates, the suite twice, the paint audit, the rigs): U0 and U1 in one run on the clone before the swap, then U2, then U3 | green, every leg PASS (`scratch-validation.txt`, §5.7) |
| the shadow test under `plants/silhouette-from-the-damage-corner.js` | fails at dpr 1 on both pointers, 4 runs of 4; passes at dpr 2 (§5.1) |
| the products test under the same plant, before the swap | at dpr 1 fails 13 runs of 15; at dpr 2 passes 6 of 6 (`products-test-without-the-fix.txt`, §5.1) |
| the products test before the swap (the clone at U0 and U1): 17 runs and 2 follower runs | `products-test-before-the-swap.txt` (§5.7) |
| each new test on the final tree: 9 axes and 2 follower runs | `new-tests-axes.txt` (§5.7) |
| `products-fingerprint.js --mode=rows`, then `--compare=` | `0 DIFFERENCE(S) beyond the change itself` (`fingerprint-compare.txt`, §5.3) |
| `run-row-plants.js` | the control passes, all 118 plants fail (`row-plants.txt`, §5.4) |
| `check-part-edges.js` with one guard of `ProductCatalog.tables` removed | exit 1, `UNGUARDED_CLASS_REF` naming the line (`part-edges-unguarded-table.txt`) |
| `lazy-rosters.js` | the same lines as on today's build |
| `old-file-probe.js --load=`, on both pages | both files refused, in words |
| `old-file-probe.js --roundtrip`, on both pages; the two counterfactuals | §5.5 |
| the three inspector tests recaptured, both pointers, dpr 1 and 2 | each recapture's gate, the whole suite, green; 12 pictures replaced (`moved-references-u2.json`, §5.6) |
| `two-sizes.js --mode=rows` | the five pairs the same thing at the same size (`two-sizes-after.txt`) |
| `menu-rows-fire.js` | each of the five rows fired by the sweep, which fails on its planted throw (`menu-rows-fire.txt`) |
| the four audits by name on the 17 touched tests | each exit 0 (§5.7) |
| fg's gauntlet self-test replayed under load, its whole output kept: beside 40 core-burning processes, and six times beside the suite at 16 shards | 7 runs of 7 pass (`scratch-validation.txt`, §5.7) |
| the same self-test with ONE fake step planted to start 2.6 s late, twice (the first case's `gate` step; the fifth case's failing step) | each fails as one of the two red gauntlets did: 1 of 46 cases, the first, killed by its 2-second quiet bound; 2 of 46, the fifth and sixth (`scratch-validation.txt`, §5.7) |
| `fg gauntlet`, the final tree, three times | two runs 33 legs of 34, their `selftests` leg FAIL(passed-alone) on fg's own self-test; the third green, 34 of 34 (§5.7) |
| after this plan was written: that self-test's first seven cases, 160 runs beside the suite at dpr 2 on 16 shards, on fg as it was and as fixed | 4 and 7 runs of 160 fail before, each step "killed" having ended by itself with code 0; 0 of 160 after (§5.7) |
| the patches, on fresh clones of both repositories | each unit IDENTICAL to the scratch copy's, pictures aside (§5.7) |

### A.3 What a page plant could not show, and what did instead

A page plant can put a routine back (U0's absence), spoil a fact of a row or throw in a menu
action, and those are the plants above. It cannot remove 26 classes from the build, nor show a
gate's verdict on a table, nor what a saved file names. Those were shown by the scratch copy: the
swap itself under the products test and the fingerprint, the part-edges gate's refusal of an
unguarded table, and the old file's refusal. So this plan's "prototype that changes no source"
is in two halves: the probes and plants on today's build, which measured what the creators ARE
(the 400 facts, the coverage, the two sizes, the shadow fault and the fix's reach), and the scratch
copy, which measured that the rows say the same.

---

## Appendix B. The code

For each unit, what changes in each file. The patches are the authority for the text and its
comments; this appendix is for reading what you applied, and for applying by hand if a patch
does not. §3 says why each piece has its shape.

### B.1 U0 (`u0-src.patch`, `u0-tests.patch`)

**`src/Appearance.coffee`, `_paintDamagedAreaAsBlackSilhouette`.** One method; its signature and
its three callers are unchanged. Three lines change and two are new:

```coffee
  _paintDamagedAreaAsBlackSilhouette: (aContext, al, at, w, h, appliedShadow, paintColoredArt) ->
    cornerX = @widget.left() * ceilPixelRatio                                   # new
    cornerY = @widget.top() * ceilPixelRatio                                    # new
    scratch = HTMLCanvasElement.createOfPhysicalDimensions new Point @widget.width() * ceilPixelRatio, @widget.height() * ceilPixelRatio   # was: new Point w, h
    sctx = scratch.getContext "2d"
    sctx.translate -cornerX, -cornerY                                           # was: -al, -at
    paintColoredArt sctx
    HTMLCanvasElement.blackenIntoSilhouetteInPlace scratch, WorldWdgt.theme.shadowColor
    aContext.save()
    aContext.globalAlpha = appliedShadow.alpha
    aContext.drawImage scratch, al - cornerX, at - cornerY, w, h, al, at, w, h  # was: scratch, 0, 0, w, h, al, at, w, h
    aContext.restore()
```

(The trailing `# new` / `# was` notes are this appendix's, not the source's.) The comment above
the method says what the scratch is now and why it starts at the widget's corner; the patch has
its words.

**Tests.** `tests/SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt/`, two files, new
(Appendix C.1).

### B.2 U1 (`u1-tests.patch`)

`tests/SystemTest_macroEveryCreatorMakesItsProduct/`, two files, new (Appendix C.2). Nothing else.

### B.3 U2 (`u2-src.patch`, `u2-buildSystem.patch`, `u2-docs.patch`, `u2-tests.patch`)

**Four new source files.**

`src/app-kit/ProductCatalog.coffee`, the one reader (its header comment says what a row holds
and why a table stands in the part of what its rows make):

```coffee
class ProductCatalog

  # THE TABLES THAT ARE IN THE PAGE, in the order a product is looked for
  @tables: ->
    tables = []
    tables.push AuthoringProducts if AuthoringProducts?
    tables.push PlotProducts if PlotProducts?
    tables.push MapProducts if MapProducts?
    tables

  # THE TABLE THAT OFFERS A PRODUCT, by its name; undefined: none in the page does
  @tableOffering: (productName) ->
    for table in @tables()
      return table if @rowOf(table, productName)?
    undefined

  # A PRODUCT'S ROW in its table; undefined when the table has none by that name (an own row only: a name is data,
  # and `constructor` is no product)
  @rowOf: (table, productName) ->
    rows = table.rows()
    if Object::hasOwnProperty.call(rows, productName) then rows[productName] else undefined

  # THE PRODUCT, MADE: what its row's recipe answers, at its row's size
  @make: (table, productName) ->
    row = @rowOf table, productName
    product = row.make()
    product._applyExtent row.extent if row.extent?
    product
```

`src/authoring/AuthoringProducts.coffee`, 18 rows and two recipes that are more than one
expression. **Each row is ONE line** (a row over two lines does not survive the meta-system's
member-by-member compile; the syntax gate refuses it):

```coffee
class AuthoringProducts

  @rows: ->
    "text box": {face: TextIconAppearance, extent: (new Point 150, 75), make: (-> TextWdgt.textBox "insert text here")}
    "external link": {face: ExternalLinkIconAppearance, extent: (new Point 330, 65), make: (-> new SimpleLinkWdgt)}
    "link to video": {face: VideoPlayIconAppearance, extent: (new Point 330, 65), make: (-> new SimpleVideoLinkWdgt)}
    "slider node": {face: SliderNodeIconAppearance, make: (-> new SliderWdgt 1, 100, 50, 10, {smallestValueIsAtBottomEnd: true})}
    "color palette": {face: ColorPalettePatchProgrammingIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new ColorPaletteWdgt)}
    "grayscale palette": {face: GrayscalePalettePatchProgrammingIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new GrayPaletteWdgt)}
    "calculating node": {face: CalculatingNodeIconAppearance, extent: (new Point 260, 265), make: (-> new FrameWdgt new CalculatingPatchNodeWdgt)}
    "empty window": {face: EmptyWindowIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt())}
    "panel": {face: WindowWithScrollingPanelIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new ViewportWdgt)}
    "elastic panel": {face: ElasticWindowIconAppearance, extent: (new Point 200, 200), make: (-> AuthoringProducts.elasticPanel())}
    "text toolbar": {face: TextToolbarIconAppearance, toolTip: "Text tools", opensOnTheDesktop: true, make: (-> (new TextToolbarWdgt).inAWindowOfMyOwn())}
    "text snippets": {face: TemplatesIconAppearance, toolTip: "Useful text snippets", opensOnTheDesktop: true, faceFillsTheCell: true, make: (-> TemplatesWindowWdgt.create())}
    "slides toolbar": {face: SlidesToolbarIconAppearance, toolTip: "items for slides", opensOnTheDesktop: true, make: (-> (new SlidesToolbarWdgt).inAWindowOfMyOwn())}
    "sheet toolbar": {face: SpreadsheetIconAppearance, toolTip: "Sheet tools", opensOnTheDesktop: true, make: (-> (new SheetToolbarWdgt).inAWindowOfMyOwn())}
    "dashboards toolbar": {face: DashboardsIconAppearance, toolTip: "Dashboard tools", opensOnTheDesktop: true, make: (-> (new DashboardsToolbarWdgt).inAWindowOfMyOwn())}
    "paint toolbar": {face: SprayCanIconAppearance, toolTip: "Paint tools", opensOnTheDesktop: true, make: (-> (new PaintToolbarWdgt).inAWindowOfMyOwn())}
    "patch programming toolbar": {face: PatchProgrammingComponentsIconAppearance, toolTip: "components that can be connected", opensOnTheDesktop: true, make: (-> (new PatchProgrammingToolbarWdgt).inAWindowOfMyOwn())}
    "windows toolbar": {face: WindowsToolbarIconAppearance, toolTip: "many types of\npre-made windows", opensOnTheDesktop: true, make: (-> AuthoringProducts.windowsToolbarWithItsNote())}

  @elasticPanel: ->
    panel = new GenericPanelWdgt
    panel.setTitleWithoutPrependedContentName "elastic panel"
    panel

  @windowsToolbarWithItsNote: ->
    toolWindow = (new WindowsToolbarWdgt).inAWindowOfMyOwn()
    note = InfoDocs.createNextTo "windowsToolbar", toolWindow
    note?._applyMoveTo new Point 300, 200
    toolWindow
```

`src/graphs-plots-charts/PlotProducts.coffee`, 5 rows:

```coffee
class PlotProducts

  @rows: ->
    "scatter plot": {face: ScatterPlotIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new PlotWithAxesWdgt new ExampleScatterPlotWdgt)}
    "function plot": {face: FunctionPlotIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new PlotWithAxesWdgt new ExampleFunctionPlotWdgt)}
    "bar plot": {face: BarPlotIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new PlotWithAxesWdgt new ExampleBarPlotWdgt)}
    "3D plot": {face: Plot3DIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new Example3DPlotWdgt)}
    "plots toolbar": {face: AllPlotsIconAppearance, toolTip: "plots/graphs", opensOnTheDesktop: true, make: (-> (new PlotsToolbarWdgt).inAWindowOfMyOwn())}
```

`src/maps/MapProducts.coffee`, 2 rows:

```coffee
class MapProducts

  @rows: ->
    "world map": {face: LittleWorldIconAppearance, extent: (new Point 240, 125), make: (-> new SimpleWorldMapIconWdgt Color.create 183, 183, 183)}
    "USA map": {face: LittleUSAIconAppearance, extent: (new Point 230, 145), make: (-> new SimpleUSAMapIconWdgt Color.create 183, 183, 183)}
```

**`src/app-kit/CreatorButtonWdgt.coffee`** becomes the one concrete creator of a product. New
fields `productTable` and `productName` (both `undefined` at class level); the constructor and
five methods:

```coffee
  constructor: (@productTable, @productName) ->
    super()
    row = @_row()
    @toolTipMessage = row.toolTip ? @productName
    @drawsFaceInToolMarkBox = false if row.faceFillsTheCell
    @appearance = @createAppearance()

  createAppearance: ->
    Face = @_row().face
    new Face @, WorldWdgt.theme.toolbarGlyph

  colloquialName: ->
    @productName + " creator button"

  _row: ->
    ProductCatalog.rowOf @productTable, @productName

  _createWidgetToBeHandled: ->
    ProductCatalog.make @productTable, @productName

  activated: (ignored, ignored2, ignored3, ignored4, ignored5, ignored6, ignored7, partOfDoubleClick) ->
    unless @_row().opensOnTheDesktop
      return super
    return if partOfDoubleClick
    @_standBesideMeOnTheDesktop @_createWidgetToBeHandled()
```

`actionableAsThumbnail`, `drawsFaceInToolMarkBox`, `glyphSize` and
`excludedFromEditorFocusTracking` stay as they are.

**`src/app-kit/CreatorWdgt.coffee`.** The four lines of `_placeForThePerson`'s `else` branch
become a method of their own, called from there and from `CreatorButtonWdgt.activated`:

```coffee
  _standBesideMeOnTheDesktop: (made) ->
    made._applyMoveTo (@localPointToScreen @topRight()).round().add new Point 20, -40
    made._moveWithin world
    world.add made
```

**`src/app-kit/ToolbarWdgt.coffee`** gains two methods:

```coffee
  inAWindowOfMyOwn: ->
    toolWindow = new FrameWdgt @
    toolWindow.sizeToPayloadNaturalExtent()
    toolWindow

  _creatorsOf: (productNames) ->
    creators = []
    for productName in productNames
      table = ProductCatalog.tableOffering productName
      creators.push new CreatorButtonWdgt table, productName if table?
    creators
```

**The six rosters**, each `_toolbarItems`:

| class | its creators, now |
|---|---|
| `SuperToolbarWdgt` | `@_creatorsOf ["text toolbar", "text snippets", "slides toolbar", "sheet toolbar", "dashboards toolbar", "plots toolbar", "paint toolbar", "patch programming toolbar", "windows toolbar"]` |
| `DashboardsToolbarWdgt` | `(@_creatorsOf ["text box", "external link", "scatter plot", "function plot", "bar plot", "3D plot", "world map", "USA map"]).concat [` its other items, unchanged `]` |
| `SlidesToolbarWdgt` | `(@_creatorsOf ["text box", "external link", "link to video", "world map", "USA map"]).concat [` its other items, unchanged `]` |
| `PatchProgrammingToolbarWdgt` | `@_creatorsOf ["text box", "slider node", "color palette", "grayscale palette", "calculating node"]` |
| `WindowsToolbarWdgt` | `@_creatorsOf ["empty window", "panel", "elastic panel"]` |
| `PlotsToolbarWdgt` | `@_creatorsOf ["scatter plot", "function plot", "bar plot", "3D plot"]` |

The three that filtered their list for absent classes (`items = [ … ]` then
`(eachItem for eachItem in items when eachItem?)`) lose both the guards and the filter:
`_creatorsOf` gives no creator for a product no table in the page offers. `WindowsToolbarWdgt`'s
header comment takes over what `WindowWithPanelCreatorButtonWdgt`'s said of its product (one
window-with-panel product, not a crop-against-scroll fork).

**26 files deleted**: `src/app-kit/ToolbarCreatorButtonWdgt.coffee`; under `src/authoring/`, the
18 creators `CalculatingNode`, `ColorPaletteNode`, `DashboardsToolbar`, `ElasticWindow`,
`EmptyWindow`, `ExternalLink`, `GrayscalePaletteNode`, `PaintToolbar`,
`PatchProgrammingComponentsToolbar`, `SheetToolbar`, `SliderNode`, `SlidesToolbar`, `TextBox`,
`TextToolbar`, `UsefulTextSnippetsToolbar`, `VideoPlay`, `WindowWithPanel`, `WindowsToolbar`
(each `…CreatorButtonWdgt.coffee`); under `src/graphs-plots-charts/`, `BarPlotWithAxes`,
`FunctionPlotWithAxes`, `Plot3D`, `PlotsToolbar`, `ScatterPlotWithAxes`; under `src/maps/`,
`USAMap`, `WorldMap`.

**Comments only**, each naming what took a removed class's place: `src/FrameWdgt.coffee`,
`src/app-kit/ToolPanelWdgt.coffee`, `src/authoring-icons/TemplatesIconAppearance.coffee`,
`src/authoring/InfoDocs.coffee` (three), `src/authoring/TemplatesApp.coffee`,
`src/authoring/TextToolbarWdgt.coffee`, `src/authoring/ToolbarsApp.coffee`,
`src/basic-widgets/TextWdgt.coffee`.

**`buildSystem/` (6 files).**
- `parts.json`: the `maps` part loses `"requires": ["app-kit"]` (its table names only its own
  classes and core's; the creator that reads it is made by a toolbar, itself built out of
  `app-kit`); the notes of `app-kit`, `authoring`, `plots` and `maps` say tables where they said
  buttons. No part gains or loses a directory.
- `profiles/homepage.json`, `profiles/lean.json`: their notes on `app-kit`.
- `check-layering.js`: `SETTLING_CALL_MARKER_CEILING` 38 to 36, with its dated note.
- `check-doc-narration-baseline.json`: `Fizzygum/CLAUDE.md` 35643 to 35632.
- `census-hierarchy-duplication.js`: two comments that named a creator class as their example.

**Docs (4 files).** `docs/architecture/toolbars.md` (§1's floating home, §3's kinds table, §6's
new paragraph "Which product a creator makes is data", §8's "A creator" recipe),
`docs/architecture/build-and-packaging.md` (the base layer's ten classes and its counts; the
no-seam rule, restated for a row; one sentence of the pinning lesson),
`docs/architecture/widget-authoring-guidelines.md` (the example of a mangled acronym), and
`CLAUDE.md` (the base layer's list).

**Tests (19 files of 12 tests).** No test is weakened; each names a creator by what it makes,
where it named its class.
- Ten find a creator by its product: `w instanceof TextBoxCreatorButtonWdgt` becomes
  `w.productName is "text box"` (and so for the paint, sheet and dashboards toolbars' and the
  text snippets' creators), and a `tags` entry naming a leaf class names `CreatorButtonWdgt`:
  `macroACreatorsClickIsAStepOfItsSurface`, `macroAToolInHandMakesNoMarkOnChrome`,
  `macroAToolboxInTheWorldStartsOnThePointer`, `macroDockedCreatorPlacesOnlyIntoItsHost`,
  `macroDrawingPageHandsItsEditingToItsWindow`, `macroDrawingTakesNoClickPlacedWidget`,
  `macroPinnedTextMenuGreysItsEditingRowsInViewMode`, `macroSuperToolbarOpensEveryToolbar`,
  `macroTextMenuShowsItsStateAsTicks`, `macroToolbarBandIsAsDeepAsAStrip`.
- `macroTextToolLeavesATextOffADrawing`: prose only (its scenario and two comments named
  `TextBoxCreatorButtonWdgt._createWidgetToBeHandled`).
- `macroInspectorFindsByName`: the count of classes that state `colloquialName`, 82 to 81, in one
  comment, one claim's words and its expected value, and its metadata's prose (two leaf classes
  stated one, `Plot3DCreatorButtonWdgt` and `USAMapCreatorButtonWdgt`; `CreatorButtonWdgt` now
  does).

### B.4 U3 (`u3-src.patch`, `u3-tests.patch`)

**`src/demos/DemoMenus.coffee`.** One method arrives:

```coffee
  createProduct: (ignored, ignored2, productName) ->
    product = ProductCatalog.make (ProductCatalog.tableOffering productName), productName
    if product.isFrame?()
      world.openFrameWith product, product.extent(), world.hand.position().subtract(new Point 50, 100)
    else
      world.create product
```

Five rows call it, the product's name as the row's argument (`arg1:`, which a menu passes third):

| menu | row | was | now |
|---|---|---|---|
| Patch programming | "Calculating node" | `"createCalculatingPatchNode"` | `"createProduct", arg1: "calculating node"` |
| Patch programming | "Slider" | `"createSliderWithSmallestValueAtBottomEnd"` | `"createProduct", arg1: "slider node"` |
| Windows | "Empty window" | `"createEmptyWindow"` | `"createProduct", arg1: "empty window"` |
| the launchers' menu | "Link" | `"createSimpleLinkWdgt"` | `"createProduct", arg1: "external link"` |
| the launchers' menu | "Video link" | `"createSimpleVideoLinkWdgt"` | `"createProduct", arg1: "link to video"` |

Six methods go: `createCalculatingPatchNode`, `createSliderWithSmallestValueAtBottomEnd`,
`createSimpleLinkWdgt`, `createSimpleVideoLinkWdgt`, `createEmptyWindow`,
`createEmptyInternalWindow`. The Windows menu's row "Empty internal window" goes (decision D3).
**If the owner answered D3 with (b)**, keep that row as
`menu.addMenuItem "Empty internal window", demoMenus, "createProduct", arg1: "empty window"`;
`createEmptyInternalWindow` goes either way.

`demos` already `requires` `authoring` and `app-kit` (`parts.json`), and the five products are
all rows of `AuthoringProducts`, so no part edge is added.

**Tests.** `tests/SystemTest_macroWindowsEmptyClosing/…_automationCommands.js`: one comment, which
named the two removed methods, says what the test builds (two bare `FrameWdgt`s). No code of the
test changes.

---

## Appendix C. The two new tests

Each is in `new-test/` as its patch adds it (for reading; the patches are what you apply). Each
destroys what it builds and was proven with a follower on both pointers. A reference's data hash
is the SHA-256 of its raw pixels; the capture prints it and it is in the file's name. One that
differs from these is a finding.

### C.1 `SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt` (U0)

57 lines, 2 value claims, 1 picture, 1 paint-truthfulness claim. The Dashboards toolbar stands in
a window of its own on the desktop.
1. A world map is dragged out of the toolbar and stood at (623, 378), the place a mouse's drag
   lands it (a finger's drag lands it five pixels to the left, so the test stands it there: the
   steps below are places over THIS place). Claimed: it stands on the desktop, at that place,
   240 by 125.
2. The USA map's creator is pressed and the USA map carried across the world map in five steps,
   each awaited (x = 300, 890, 900, 910, 1500 at y = 440), so each step is one repaint of the
   part of the screen the carried map left; it is released clear of the world map. Claimed: it
   stands on the desktop and its box with its shadow does not meet the world map's.
3. The picture (`image_1`: the Dashboards toolbar, the world map and, to its right, the USA map,
   each over its shadow), then `assertPaintTruthfulAfterFullRepaint`: the screen as the carry's
   repaints left it is the screen a whole repaint paints. This last claim is the one the fault
   fails (§5.1), at dpr 1.

| shot | dpr 1 mouse | dpr 1 finger | dpr 2 mouse | dpr 2 finger |
|---|---|---|---|---|
| image_1 | `8404e0bd80911a30444aefaa59f18ddcab0b8a5d657ee7e5954d134a7140639a` | `9a8ace419d9a72c40475f086b37395ea204f38f5bcd1720c57f82796b9785179` | `1feaab7bcda30125e2049c6a0ff7123adb133afcbd13e36c497ad4431ef3ee44` | `fcd44cb5a9736359eac406293f4e39db50cb1197a11ae83aff74b9f2d80ae938` |

### C.2 `SystemTest_macroEveryCreatorMakesItsProduct` (U1)

162 lines, 6 value claims, 4 pictures. It finds a creator as a toolbar cell whose tool is a
`CreatorButtonWdgt` and names it by its hover words; it names no creator class. Its subroutine
`takeEachProductOut` takes each creator of a toolbar both ways: a click on each cell (what it
placed is noted and destroyed), then a drag out of each cell to a place of its own in a grid,
where what it landed stays. It answers one line: each creator by its hover words with the one
thing both gestures made, its class and its size, or what each made where the two differ (also
when either made a template, or a different count of widgets inside it).
1. The Dashboards toolbar's eight, with no other window open. Claimed, in one line:
   `text box: TextWdgt 150x75 | external link: SimpleLinkWdgt 330x65 | scatter plot: FrameWdgt 200x200 | function plot: FrameWdgt 200x200 | bar plot: FrameWdgt 200x200 | 3D plot: FrameWdgt 200x200 | world map: SimpleWorldMapIconWdgt 240x125 | USA map: SimpleUSAMapIconWdgt 230x145`.
   Picture `image_1`: the toolbar and, laid out by the drags, a text box, a link, the four plots
   in their windows (scatter, function, bar, 3D) and the two maps.
2. The Slides toolbar's five:
   `text box: TextWdgt 150x75 | external link: SimpleLinkWdgt 330x65 | link to video: SimpleVideoLinkWdgt 330x65 | world map: SimpleWorldMapIconWdgt 240x125 | USA map: SimpleUSAMapIconWdgt 230x145`.
   Picture `image_2`: the toolbar, a text box, a link, a link to a video and the two maps.
3. The Patch programming toolbar's five, then the Windows toolbar's three on the same desktop:
   `text box: TextWdgt 150x75 | slider node: SliderWdgt 20x100 | color palette: FrameWdgt 200x200 | grayscale palette: FrameWdgt 200x200 | calculating node: FrameWdgt 260x265`
   and
   `empty window: FrameWdgt 200x200 | panel: FrameWdgt 200x200 | elastic panel: GenericPanelWdgt 200x200`.
   Picture `image_3`: the Windows toolbar and, in the first row, a text box, a slider, the colour
   palette and the grey one in their windows and a calculating node in its window; in the
   second, an empty window, a window with a scrolling panel and an elastic panel.
4. The Super toolbar's nine, **a document standing open on the desktop all the while**. A click
   on each creator opens a tool window; the test reads what the click added to the DESKTOP and
   then stands it in a row. Claimed, in one line: each creator's hover words and the windows its
   click added, `Text tools: FrameWdgt of TextToolbarWdgt | Useful text snippets: FrameWdgt of DocumentViewportWdgt | …`
   to the windows toolbar's, which adds two (the note it brings, and its window in front). The
   open document is what makes this line hold the rows' `opensOnTheDesktop`: a product's creator
   places into the topmost window that takes a placed widget, so a tool window placed as any
   product would be in the document and missing from the line (§5.4). Then a drag out of the
   first creator: one tool window, a `TextToolbarWdgt`'s, as large as the one its click opened.
   Picture `image_4`: the Super toolbar; in a row, the eight toolbars in their windows; to the
   right the snippets window and, under it, the note; the second text toolbar, where the drag
   landed it; under the row, the open document, holding only its first line.

| shot | dpr 1 mouse | dpr 1 finger | dpr 2 mouse | dpr 2 finger |
|---|---|---|---|---|
| image_1 | `c4d9cf066060fb51627e2990884fcd405cbdc52474ec224a5761bf1a7b78bc88` | `f180b3c1bbf02b26b3c0f837ef35800503c5df9f6677392fd51d4221ad174290` | `2d05b0f20deb19d753571655ddb5048af6b5704420a90c93c8cd141c0c1f68fc` | `f34c65fbbac2392d0a36fae446ed7e2e4041ad4899b8b96f8a0cb89a81d646e8` |
| image_2 | `29d26256fa7a60ca518a3d02b5b75c3a6f39d11ba1f11d2b26240a307558f43d` | `694a252d1d501132e58a3a4f320f9cce73afac75a078e7483eef796242e899e3` | `a301ac8f397ad70a65a457ba56295a9d047cd860c6c36ab080f98f8eaf3eacde` | `90e5999ed90cf5cdb2c56e55ef305d2d1cb04ba14cc6a63bcba52fb2980689d5` |
| image_3 | `2d30f903aae89dde063ddff761b59fa23824524afedebe1dc65d401a14c156b3` | `ecafaf46f1bb5f250c40296d9f28f8a963d027dcf41c947fd0474d765392de3d` | `36c1e7f072533521265c5833302f5f02a104d9fced5ff88460e0d535d8f8bbb2` | `3d7ca613b5ba494e38d5e5caa841f49339bc328b17744687c93a006fcf3050ad` |
| image_4 | `959a44a3f3b2f9d4e82cc8fc8df3c650e14d064df6cc17ad36a09cf58759cf36` | `1d0f48daabae31f8201984955e586a34dc4daf7ffa49aae441e63587f7c33b3d` | `eb8814ec9bc6b4b8e2462798259fdcfb1665fab5ea3a68414bde2fba4f5b6962` | `cebd2e9ec80f69f1a77206321ac4dbe51978dbf2d8a9cdf2173fc3f4f19aab2c` |

---

## Appendix D. Start prompt for the executing session

Worded for the five recommended answers of §6, which the owner took on 2026-12-26.

```
Execute the plan
Fizzygum/docs/plans/toolbar-rosters-as-data/toolbar-rosters-as-data-plan.md,
cold and unattended. Workspace: /Users/davidedellacasa/code/Fizzygum-all (three sibling git
repositories: Fizzygum, Fizzygum-tests, Fizzygum-builds). You have no context but the files.
Nobody is there to answer a question: where the plan says stop and report, write the report
and stop.

FIRST
1. Read /Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md, Fizzygum/CLAUDE.md and
   Fizzygum-tests/CLAUDE.md. Their rules bind you.
2. Read the plan whole. Its §0.5 is your protocol. Its §6 holds five decisions, and the
   owner took each as the plan recommends: D0 (a) the shadow fix is this arc's first unit;
   D1 (a) the toolbar's size is the product's; D2 (a) the older note stays open with a
   dated line; D3 (a) the duplicate menu row goes; D4 (a) a file saved before with a
   toolbar's creators in it is refused, no shim. Nothing waits for the owner.
3. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. Expect clean repositories at or
   after Fizzygum 64c67779 and Fizzygum-tests 45f8af7274 (the plan's own directory and its
   lines in docs/BACKLOG.md and docs/plans/unification-survey-plan.md may be uncommitted in
   Fizzygum: commit exactly those first, alone, as
   "Docs: the plan for toolbar rosters as data"). If the source moved since, a patch may
   not apply: the plan's §7 says what to do, and names are the authority, not line numbers.

THEN execute §7's units in order: U0, U1, U2, U3, U4. One unit is one commit in each
repository it touches (U1 touches Fizzygum-tests only; U4 Fizzygum only). U0 to U3 each
close on a green `fg presuite`; U4, docs only, on the arc's one green `fg gauntlet` and a
green `fg doc-narration`. Launch each long run in the background with a log, never piped,
never polled in a loop. Apply the patches in the plan's `patches/` directory from each
repository's ROOT (`git apply --check` first, `git status --short` after: run elsewhere,
git apply skips every path and says nothing), then READ what you applied against
Appendix B. LOOK at every new and every recaptured picture.

GRANTS (the owner's, for this run)
1. COMMIT each unit when its gate is green, without asking (U0 to U3: `fg presuite`; U4:
   `fg gauntlet` and `fg doc-narration`): `git commit -F <file>`, on master, the plan's
   suggested message or a truer one, your own trailers. NEVER PUSH.
2. The two numbers the patches move, both LOWERED, both in U2's buildSystem patch:
   check-layering.js's settling-call marker ceiling 38 to 36, with its dated reason beside
   it as the patch words it, and check-doc-narration-baseline.json's size of
   Fizzygum/CLAUDE.md, 35643 to 35632. No other ceiling, record or baseline moves; if a
   gate asks for one, stop and report.
3. No gate rule is weakened, exempted or marker-silenced.
4. References. Capture the two new tests', each in its unit, on both pointers at dpr 1
   and 2 (U0: 4 pictures; U1: 16), and compare their data hashes with Appendix C.
   Recapture the three inspector tests the plan names in U2, on both pointers at dpr 1
   and 2 (12 pictures). Hold each unit's result to the plan's measurement with
   prototype/check-moved-references.js --unit=uN. A recapture also rewrites the `.js`
   record of those tests' other shots, pixels and names unchanged: commit those as they
   come. NO other reference is captured: any other picture that moves, and any other
   test that fails, is a finding. Stop and report it.
5. Existing tests are edited as the tests patches do, and no further: a creator found by
   its product's name where a test named its class, one count, prose. The products test
   is NOT edited by the swap: it passes unchanged or the swap is wrong. The harness is
   not edited.
6. Docs are part of the units: the comments the patches carry, U2's docs patch, U4's
   BACKLOG, ledger, survey and older-note edits, the archive move, and the memory note
   the close updates.

LIMITS
- Never push. Never `git stash`. Never edit Fizzygum-builds. Never aim a recursive delete
  at Fizzygum-builds/latest/js/tests. Never edit a source, a test or a gate while a build,
  a suite or a gauntlet runs.
- Build what the plan designs and nothing of its §10 (rejected) or §11 (filed): no creator
  a person picks and then presses (the survey's 5b), no "Make my own" for a product, no
  keyed creator rosters, no change to a Template's cell or its lid, no change to the icon
  gallery's maps or the demo menus' plots, no compatibility shim for an old file.
- A row of a product table is ONE line. A row broken over two lines does not survive the
  build's compile of a class member by member: if a line is long, it stays long.
- Two fix shapes failing for one fault: stop and report, do not try a third.
- U0's plant leaves the shadow test PASSING at dpr 2. That is as measured (the plan's
  §5.1) and no finding; at dpr 1 it must fail.
- A `fg presuite` or `fg gauntlet` that fails on something this plan did not touch (a
  machine hog, a browser that did not launch, a leg failing alone on an unrelated test):
  read CLAUDE.md's "Long ops" section, run `fg killz`, run it once more. A second failure
  of the same thing is a finding: stop and report, with the leg's kept log. (The one seen
  when the plan was written, its §5.7 — the `selftests` leg, FAIL(passed-alone), on fg's
  own `fg-gauntlet-selftest-headless.js` — had its cause fixed before this arc began, and
  is not expected again. Do not edit fg or its self-tests: they are not this arc's.)
- A long run that `fg` refuses at once (exit 2) because the legacy screensaver is running
  is no failure and no finding: run the kill its refusal prints, in a command of its own,
  and launch the run again. The owner's standing word, every time it happens.
- The suite at `--speed=normal` fails three tests before and after this arc (filed in
  docs/BACKLOG.md under "One line each"). They are not yours to fix.

AT THE END (U4): the four audits by test name, the older note's dated line, BACKLOG and
the survey, `fg doc-narration`, ONE `fg gauntlet`, then the close as U4's step 7 words it
(the archive move, the memory note, its commit), and no push. Your final report is the
arc's review: the commits of each repository, the gauntlet's verdict line, what the plan
did not foresee (also written as the plan's "As built" section), and anything you stopped
on.
```
