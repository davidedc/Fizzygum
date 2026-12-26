# The inspector as a browser: a set of columns that scrolls, the body below, packages, method categories and comments

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
**STATUS: AUTHORED 2026-11-26, NOTHING BUILT.** The shape was chosen by the owner over five prototype rounds on the
real build patched at page load (no source change), and the parts no prototype could reach were spiked the same day
(§4). Every fact in §1 and §7 was read off the tree at Fizzygum `6c1f379e` / Fizzygum-tests `701606ae9` (486
SystemTests, gauntlet 20 of 20 legs green on 2026-11-26 03:28). Line numbers drift: the quoted method or symbol name
is authoritative, so grep it fresh before trusting a number. What a prototype or a spike measured is stated as
measured; what it did not reach is stated as a step to verify.

## Mandate

**Turn** the inspector into the one browser the owner chose, and leave nothing of the shape it replaces behind:

- **one tool, a general SET OF COLUMNS** (a choice in one column shows in the next) that **scrolls sideways and
  stops on a whole column** when its columns do not fit. The window's size is the person's: **nothing widens
  itself**, in any holder, at any width;
- the set's **last column, the BODY** (a member's editor, a class's comment), stands where a **setting of the
  browser** puts it. This browser's setting is **below the lists, at the window's full width**, with a divider a
  person drags. The setting is the browser's, never a rule inside the set;
- for code, **four full lists above**: packages, classes, **method categories**, methods and fields;
- a **where-you-are band**, the class named by a **plain button**, **every list its own footer of drawn icon
  buttons**, and **"Open in a new inspector"** by a menu row and by Cmd-click;
- underneath, what the lists need and the product lacks: the meta-object **keeps a class's comments and its
  methods' categories**, read from marker comments in the ordinary source and held to them by a build gate.

This is a transformation, not a second mode beside the first. The window widening itself, the trading of width
between columns that existed to serve it, and the class chip's "toggle that is on" look are **deleted** in the unit
that makes each redundant. Test churn, reference recapture and saved-world compatibility are not constraints (owner,
2026-11-24, standing).

---

## 0. Orientation

### 0.1 What Fizzygum is (one paragraph, then read the CLAUDE.md files)

Fizzygum is a CoffeeScript "web operating system" drawn on one HTML5 canvas. Every class's source text ships in the
page and is compiled in the browser by the meta-system (`src/meta/Class.coffee`), each member alone; there is no
module system (every class is a global; load order is found by scanning source text for `extends X` anywhere on a
line, a comment's included). The **inspector** is its live editing tool: it lists an object's or a class's members,
shows a member's CoffeeScript source, and saves an edit into the running object or class.

Workspace routing: the umbrella `CLAUDE.md` at `/Users/davidedellacasa/code/Fizzygum-all/`, then
`Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md`. Always use the `fg` wrapper by absolute path:
`/Users/davidedellacasa/code/Fizzygum-all/fg`. Never `./fg`, never a hand-chained build, never piped.

### 0.2 Series history, and why this plan exists now

- **`docs/plans/inspector-overhaul-plan.md`** (every unit closed 2026-11-25, its three follow-ups landed
  2026-11-26; the owner has not closed the arc, so it stays in `docs/plans/`). It replaced the two old inspectors
  with ONE tool: a **row of inspectors** in a window (`InspectorRowWdgt`), each inspector one subject and one view
  of it at a time (`InspectorWdgt`), its views small composed widgets (`MemberListWdgt`, `MemberEditorWdgt`,
  `ObjectListWdgt`), the object-versus-class difference held in a member reference (`MemberRef`,
  `ClassMemberRef`). **§5 of that plan is the tool as it stands today; read it.** Its D4 made a drill that does not
  fit WIDEN the window; its §10 rejected a scrolling row; its D16 and §11 named packages, categories and comments
  as "a plan of its own". **This is that plan**, and it overturns D4 and that §10 row (§12 here lists every
  statement it overturns).
- **The owner's doubt, 2026-11-25 evening**: "I'm perplexed because currently it works by expanding the content,
  and the columns _as a whole_ cannot be scrolled. […] And also typically widgets don't expand on their own." A
  scrolling set was agreed, then stopped by a second doubt on 2026-11-26 ("I'm not sure it's going to work well when
  we'll introduce packages and method categories and comments"), which proved right.
- **Five prototype rounds, 2026-11-26** (`Fizzygum-tests/.scratch/inspector-columns/`: the handoff `DECISIONS.md`,
  the dated `LEDGER.md`, the prototype's own record `compare/REPORT.txt`, the pages the owner looked at
  `compare/index.html` and `round2.html` … `round5.html`, the patches `compare/probes/patches/`). Round 1 compared
  five shapes (today's widening; full columns scrolling; light columns; lists above with code below; a fixed
  inspector whose drill opens a window) and refused both the widening and the plain scrolling of full columns at
  every size. Rounds 2 to 5 converged, each on the owner's words, on the shape in §0.4.

### 0.3 ⭐ Critical reframes: read these before anything else

1. **The body's place is a SETTING, and the set does not know it.** The owner, after round 3: "although I want the
   editing window to always be below the columns, don't bake this i.e. don't ruin the general concept of multiple
   columns with one that might be under. I just happen to always have it under, but other generic browsers might do
   otherwise." So the tool is two things: a **sequence of inspectors** with the one rule of choice (what stands
   after the chooser goes; the chosen subject comes), and a **browser** that says where each inspector of that
   sequence stands. Round 4 ran the same code with the setting at "below" and at "beside"
   (`compare/img4/r4ibeside-laptop-mouse-A-end.png`): 10 lines of body below, 28 beside, the row's own logic
   untouched.
2. **The shape is the easy half. Categories and kept comments do not exist in the product.** The prototypes stood
   them in: packages were the build's parts, method categories came from a name rule corrected by hand, comments
   were read from the `.coffee` files in Node. The meta-object reads every member's preceding comment and throws it
   away. Half of this plan's units build what the lists show, not the lists.
3. **A scrolling row settles. The fear that rejected it was not measured.** The earlier plan's §10 rejected a
   scrolling row citing the viewport family's history of livelocks. Run for the first time in round 1, it settled
   at the first attempt at every size, because the row declares its measure to be its whole frame
   (`scrolledContentMeasureIsMyFrame`, `docs/architecture/viewports-and-planes.md`, "The scrolled-content
   contract"): the two writers of the plane's box then write the same box.
4. **A rule that reads a size its own effect changes flip-flops.** Round 2 placed the body by the room left beside
   the lists; one drag of a window's corner moved it 23 times. Every rule here reads a FIELD (a column's stated
   width, a division box), never a laid-out pixel its own outcome moves (`docs/architecture/layout.md` §8 rule 1).
5. **The extra level LOWERED the cost.** With method categories as a list of their own, reaching a method at a
   laptop went from 8 gestures to 3: short lists need no scrolling. The level is no tax to minimise.
6. **Icon footers are what lets four full lists stand whole.** Text footers force about 372 px a list and push the
   package list off a 1366 px screen; drawn icon buttons keep the lists at 236 / 236 / 383 px with the last taking
   the rest, all four whole (`compare/img5/c5-icons-laptop.png`).
7. **Nothing may hold a closure or an off-tree widget** (the earlier plan's reframe 6, unchanged): a widget field
   holding a function makes the world unsaveable, and an owner keeps no widget off its tree
   (`docs/architecture/serialization-duplication-reference.md` §2). Every connection here is a method NAME on a
   target; every inspector of the sequence is a child of the browser's tree; a subject that is no widget is a small
   VALUE an inspector holds and a save carries (`MemberRef` is the worked case).
8. **A table keyed by member names meets `constructor`.** Three prototype bugs were one bug: a lookup in a plain
   object keyed by `"constructor"` answers `Object`. Every store here keyed by member names is made with
   `Object.create null` (as `Class.getSourceOfAllProperties` makes its two), or asked with an own-key test.

### 0.4 The owner's rulings, and the open decisions

**LOCKED** (the owner, 2026-11-25 and 2026-11-26; the words are quoted in
`Fizzygum-tests/.scratch/inspector-columns/DECISIONS.md` §1, and a prototype page and these words disagreeing, the
words win):

| # | Ruling |
|---|---|
| L1 | One tool, a general SET OF COLUMNS. The window's size is the person's: nothing widens itself. The set scrolls sideways and stops on a whole column |
| L2 | The body is the set's LAST column, and where it stands is a SETTING of the browser that uses the set ("don't bake this"). This browser's setting: below the lists, at the window's full width, always, a draggable divider between them |
| L3 | For code, FOUR FULL lists: packages, classes, method categories, methods and fields. "Full": the class's list shows its views as toggles (Categories, Comment, Instances, Subclasses); the member list keeps Methods, Fields, Inherited (and "Own props only" where the product shows it). Nothing folded away |
| L4 | Categories are Smalltalk-style METHOD categories ("initialization", "accessing", "testing"…), a list of their own; the first row "all", not chosen at the start; no "fields" category |
| L5 | Every list its OWN footer of DRAWN ICON buttons, the marks placeholders: the same verbs in the same order; a verb that can never apply to a kind of list is ABSENT, one that cannot apply now is DISABLED |
| L6 | A where-you-are band under the title: each level a finger-sized button that brings its level into view, drawn chevrons centred between them |
| L7 | The class is named by something that does not look like a toggle that is on |
| L8 | "Open in a new inspector" by a menu row (right-click or a hold) AND by Cmd-click, on every thing whose press would add a column; the original stays as it was. No pop-out button in a header |
| L9 | The object flows (a widget, its class, Instances, Subclasses, Children, a field holding an object) run in the same tool and shape |
| L10 | Test churn, reference recapture and saved-world compatibility are not constraints (2026-11-24, standing) |
| L11 | A choice that REMOVES columns leaves the set's scroll where the choice found it; a gap it leaves at the right closes at the next scroll or choice (2026-11-26, over the double-click a removal's clamp would break: §5.3; built in U2) |
| L12 | The where-you-are band's labels are in SENTENCE case ("Class RectangleWdgt", "Child Rectangle 2"), data never re-cased; its buttons are the house's 36 px button in a 52 px band (2026-11-26) |
| L13 | The strip of lists stands 312 px tall over the body below (a member list's three whole rows and most of a fourth; an object column's about two); a divider's drag sets it and it stays (2026-11-26) |
| L14 | The marker gate's budget counts CLASSES holding an unmarked method, not methods (2026-11-26; §5.10) |
| L15 | A Children list offers Duplicate (the copy beside the original, in the same parent) and Remove (the widget menu's Delete: into the bin, so it can be undone), where the widget menu offers them — in developer mode; an Instances list offers no verb (it spans the whole world) (2026-11-27; §5.7, U3.2) |
| L16 | A browser whose set holds no column hides its strip of lists (no empty 312 px strip above a member opened straight in the browser) (2026-11-27; §5.4) |
| L17 | A trail longer than its browser shows its LAST levels, the earlier ones folded behind a leading "…" button that opens them as a menu — low priority, a later pass (2026-11-27; §5.5) |
| L18 | No second shortcut for "Open in a new inspector" on PC keyboards (Ctrl+click opens the context menu, which carries the row); revisit if PC users ask (2026-11-27; §5.8) |
| L19 | The build's shared method-header matcher is fixed in its OWN change (it misses 7 real methods: a header with no space after the colon, one continued by a backslash; ten gates never read those bodies) — before U5, its own gauntlet and commit (2026-11-27). **Built** the same day: both matchers read `: *`, the guard four shapes on either side, a self-test judged by the product's parse, the continued header joined, the six steps it revealed `_`-tiered (lint §6b) |
| L20 | The production smoke gains ONE rule: a world file whose class record carries a malformed category is refused on a production tree at the load's re-entry (after the reflective layer arrives, before anything changes) — GRANTED (a change to an existing check), with its plant; lands with U7 or the next unit (2026-11-28) |
| L21 | The production smoke gains a rule: on a production tree, a world file that DEFINES a class (and holds an instance of it) loads — the layer arrives, the class is made before anything changes, the instance stands, nothing is said; on lean it is refused by name — GRANTED (a change to an existing check), with its plant (2026-11-29; UR1) |
| L22 | The object-lifetime check gains a rule: a class added in the page (a made-here vault text) must not outlive the test that added it — GRANTED (a change to what that check judges), narrowly, with its plant (2026-11-29; UR1) |
| L23 | Pressing a greyed band button shows its reason in a bubble, for mouse and finger alike (every control works by touch) — reverses U8's silent greyed press (M5) (2026-11-29; UR1) |
| L24 | A class added here shows no constructor row for the constructor the page generates; a constructor the person writes shows (2026-11-29; UR1) |
| L25 | A refused new class name says "is a class already" when it is a class, and the sentence is the bubble's main text, not its faint title (2026-11-29; UR1) |
| L26 | A greyed button's tooltip shows its words on top and the reason below, kept inside its column — low priority (2026-11-29; UR1) |
| L27 | The code browser opens as wide as its columns need, when the desktop allows (2026-11-29; UR2) |
| L28 | The code browser's title reads "Code browser — <where you are>" (2026-11-29; UR2) |
| L29 | The code browser's lists get more height by default than L13's 312 px; a dragged height still sticks (2026-11-29; UR2) |
| L30 | The empty where-you-are band stays before any choice (hiding it would make the layout jump at the first click) (2026-11-29; no change) |
| L31 | A standing check for the fixed categories-list bug: a third file under the production smoke's existing "a restored inspector waits for the code it reads" rule — GRANTED (a change to what that rule checks), with its plant (2026-11-29; UR2) |
| L32 | The production page's desktop gains a Code browser row, as §5.12 intended (2026-11-29; UR2) |
| L33 | Every submenu opens beside its row, not at the pointer over its parent (general behaviour, 2026-11-29; UR3) |
| L34 | A text prompt opens with its default selected, so typing replaces it (general behaviour, 2026-11-29; UR3) |
| L35 | The category name "colour roles" is KEPT as written (the house's prose spells "colour"); the comment rubric's marker line is pushed (2026-11-28) |
| L36 | Finding by name (D7, U10's choice): build B, the "Find…" prompt — a button at the end of a browser's where-you-are band, a prompt for a name, the browser walking to the class or the member; names matched by PREFIX, case-insensitive, a menu where several match; and Enter presses OK in every ONE-LINE prompt. The filter line (A) is not built (2026-11-29; U12) |

**OPEN: ask the owner at the start. On "use the defaults", run on the default of each row.** D1 and D2 decide the
arc's size; the rest are a pass of yes or no.

| # | Decision | Default the loop runs on, and why |
|---|---|---|
| **D1** | **Where real categories come from, and how much of the tree gets them in this arc** | The source says them, as marker comments (`  #: accessing`, §5.10), the meta-object keeps them, a build gate holds them, as a budget that falls. **This arc marks the 64 classes a person opens first**: the `meta-tools` part, `Widget`, `FrameWdgt`, `StringWdgt`, `TextWdgt`, `WorldWdgt`, `ListWdgt`, `PanelWdgt`, `RectangleWdgt`, `Point`, `Rectangle`, `Color`, the desktop's and the Examples folder's apps and what their windows hold, and every superclass of those (so Inherited inside a category finds its methods): 1594 of the tree's 4764 methods (AS BUILT in U6: 87 classes, 1843 of the tree's 4630 instance methods, in 716 marker lines — the recipe gives 74 classes and 1728 methods on U6's tree, the inspector package having grown in U1–U5, and "what their windows hold" brings the Examples folder's windows, 13 classes and 115 methods more; §6 U6). No method is moved in its file (markers are inserted; a category may open more than once in a file). A class with no marker shows "all" alone. Options and their cost: below |
| **D2** | **Which verbs work on CLASSES at first landing** | **Add** (a new class in a package; a new subclass of a class) and **remove of a class made at run time** (no instance, no subclass, named by no other class's code). Duplicate and rename are ABSENT and filed. For a class the build ships, rename and remove are not honourable without writing files out (§4.4). It is its own unit, U9, the last to build, so everything else lands whatever becomes of it. Options and their cost: below |
| D3 | Comments | Shown and EDITABLE: a member's comment stands above its code and Save keeps both; a class's comment is its "Comment" view, with a Save. §4.2 measured that the edit path already takes a comment typed above a function; what U5 adds is that it is kept as the member's comment and survives a snapshot |
| D4 | Writing an edit back to a `.coffee` file | NOT in this arc. Edits live in the running classes and in the world's change list, as today. Filed (§11) |
| D5 | The default window | 1000 × 808, clamped to the desktop (§5.13). 760 × 528 (the ruling of 2026-11-24, for the earlier shape) shows one line of body here. The review page shows it at a desk, a laptop, a tablet and a phone |
| D6 | How a person opens the code browser | A row "Code browser" in the "Dev tools" menu, beside "Inspect" and "Console" (§5.12). No desktop icon: the desktop's icons are the owner's curation |
| D7 | Finding by name (a class in another package costs about a hundred wheel notches; a widget's `color` about 250 rows) | NOT built unseen. U10 builds two candidates on the real build patched at load (a filter line over a long list; a "Find…" prompt that jumps to a class or a member by name), puts them on the review page with counted gestures, and PARKS for the owner's choice |
| D8 | The Fields toggle inside a category | ABSENT there (a category lists methods); under "all" the list is today's. Round 5 pictured both (`compare/img5/b5-alt-laptop-category.png` is this one). The Methods toggle stays, as pictured, though a category holds only methods: say if it should go too |
| D9 | The object flows' rough edges (§4.1's last bullet): which are fixed here | FIXED: the trail's wording (a level made through the class button or a list of objects says its relation: "class RectangleWdgt", "instance Rectangle", "child Rectangle 2", §5.5); a walk keeps its view (a subject chosen in a list of objects opens on the view of the same title when it offers one that is not empty: a subclass chosen in Subclasses opens on its Subclasses, a child on its Children, a leaf on its first view). FILED, each a BACKLOG line: an instance named "Rectangle" in a list and "rectangle" in its header; a drilled value leaving the body empty (it is the model: the body is the set's last column); a class's view toggle closing what stands right of the class; a separately opened window that looks like its original |
| D10 | The table of which buttons, and when (§5.7) | As §5.7: the product's rule for members unchanged; children and instances duplicate and remove (never a window's content) — ruled 2026-11-27 (L15): Children Duplicate beside the original and Remove into the bin, in developer mode; Instances none; categories add, rename, remove-when-empty, never duplicate, nothing on "all"; packages no button; classes by D2 |
| D11 | The icons | The arc ships four simple drawn marks. Final icons are the owner's (the umbrella's `/convert-icon-size-aware` way), filed |
| D12 | Where a separately opened inspector lands, and its title | Beside the original where the desktop has room (right, then left, then below), else cascaded 48 px; inside the desktop always. Its title names the thing alone ("Inspector — color") |
| D13 | A class with no category | Its list shows "all" alone, and that row is chosen as the list opens (L4's "not chosen" is about a list with more than one row) |
| D14 | Moving a method to another category | A row "Move to category" in the member row's menu, opening the class's categories as a menu (§5.14). Not prototyped: the review page shows it, and it is one row to take out |
| D15 | A package whose part is not loaded yet | Listed; choosing it loads it, then lists its classes (§5.11) |
| D16 | The finger's control for the split between the lists and the body (the prototypes drew a 12 px divider alone, which no finger's rule allows) | A tab joined to the divider, at the left end of the body's header: the split button of today turned a quarter (§5.4). NOT seen by the owner: on the review page before U2's gauntlet |

**D1, the options.** All share the mechanism (U5: the marker, the meta-object's stores, the gate). They differ in
U6, the comment-only edits:

| Option | Classes, methods | What the browser shows | Cost of U6 | Risk |
|---|---|---|---|---|
| a. The inspector's own classes only | 12 classes, 186 methods | Categories in the `meta-tools` package; "all" alone everywhere else | half a day | The level looks empty wherever a person looks first |
| **b. The classes a person opens first, with their superclasses (default)** | **64 classes, 1594 methods** (a third of the tree; `Widget`, `FrameWdgt`, `StringWdgt` and `WorldWdgt` hold 858 of them; AS BUILT in U6: 87 classes, 1843 instance methods, 716 marker lines) | Categories on every widget's inherited members and on the classes the desktop leads to | 1 to 2 days: one careful agent pass per big class, small classes in batches, a sampled review; about 900 marker lines | The four big classes are where a name rule did worst (a quarter to a third right): they are read, not ruled |
| c. The whole tree | 560 classes, 4764 methods | Categories everywhere | 4 to 6 days; 1600 to 2500 marker lines in about 370 files; about 3100 placements by judgment | Too many judgments to review in one arc; the budget lets the rest fall over time instead |

Whatever the option, the gate's budget is set at what is left, and falls as classes are marked.

**D2, the options** (costs from spike S3's run, in lines of product code, tests apart):

| Option | What the classes list offers | Cost | What it risks |
|---|---|---|---|
| a. Nothing yet | No footer on a package's classes or on Subclasses; filed | 0 | The browser cannot make a class |
| b. Add only | Add | about 90 lines, one new snapshot record replayed before a load's teardown | A class made by mistake stays until the page reloads, and rides every snapshot |
| **c. Add, and remove of a class made at run time (default)** | Add; Remove, enabled only for such a class with no instance, no subclass and no code naming it | about 135 lines, the same record | The load path changes (its first step); an inspector left open on a removed class is the worst outcome found, and remove closes them first |
| d. All four, for classes made at run time | Add, Duplicate, Rename, Remove | about 250 lines | Rename breaks every other class's code that names the old class, changes every instance's id and leaves subclasses' texts stale; duplicate copies references to its own name as references to the original |

### 0.5 Cold-execution protocol (read and run in this order)

1. **Orient:** `/Users/davidedellacasa/code/Fizzygum-all/fg status`. If `Fizzygum` or `Fizzygum-tests` is dirty with
   another arc's work, **stop and ask**: this plan touches `src/meta-tools/`, `src/meta/`, `src/serialization/`,
   `src/basic-widgets/`, `src/macros/`, `buildSystem/`, both repos' docs and about fifty tests.
2. **Read**, in this order: the three CLAUDE.md files; `docs/plans/inspector-overhaul-plan.md` §0.3, §5 whole (the
   tool as it stands) and §8 (what its risks turned out to be); then in `Fizzygum/docs/architecture/`:
   - `widget-authoring-guidelines.md` (whole: every new class here is a widget class or a value an inspector holds);
   - `layout.md` §2 (settle tiers), §4.2 (the layout-spec family), §8 (the rulebook);
   - `viewports-and-planes.md` whole ("The scrolled-content contract" and "Drag-to-scroll" twice);
   - `input-and-gestures.md` (who keeps a press; the direction latch; a hold by finger);
   - `lint-and-static-checks.md` §3 (the gate table), §3b (what a finding means), §8 ("Add a new gate");
   - `serialization-duplication-reference.md` §2, §4a, §5, §9, §12 (the world's change list);
   - `visual-design-system.md` §4.1 (seams), §4.2 (the 44 rule), §4.3 (toggle, chip, footer band), §5;
   - `build-and-packaging.md` §2 and §5 (the lazy doors; when the reflective layer arrives);
   - `constructor-and-parameter-conventions.md`; `immutable-value-classes.md` (for the new values).
   Then `Fizzygum/src/macros/CLAUDE.md` and, in the tests repo, `DETERMINISM.md` §1–§2.
3. **Read the code this plan builds on**, whole: every file in `src/meta-tools/`, `src/meta/Class.coffee`,
   `src/serialization/SourceEditsRegistry.coffee`, `src/basic-widgets/ViewportWdgt.coffee` (its arrange and its
   scroll step), `src/VerticalStackViewportWdgt.coffee` and
   `src/basic-widgets/menu-system/PopUpRowsViewportWdgt.coffee` (the two models of a role-named viewport),
   `src/ListWdgt.coffee`, `src/StackLayoutEngine.coffee`, `src/StackElementsSizeAdjustingWdgt.coffee`,
   `src/LayoutChromeWdgt.coffee`, `src/PartsRegistry.coffee`, and the block "THE INSPECTOR'S TWO LOCATORS" of
   `src/macros/MacroToolkit.coffee`.
4. **Look at what the owner saw**: `Fizzygum-tests/.scratch/inspector-columns/DECISIONS.md`, then the pictures
   `compare/img5/c5-icons-laptop.png`, `compare/img5/a5-code-menu-laptop-s2.png`, and the object flows of
   `compare/round4.html`. The patches that made them are no model for the code (they hang functions on widgets and
   lay a holder out by hand).
5. **Ask the owner** the OPEN decisions of §0.4.
6. **Run the units of §6 in order.** Each ends with its gate, then the commit (ask before every commit and push,
   unless the owner has granted otherwise), then a tick in §6's table.
7. **A failing reference is never "benign churn" unseen.** U2 and U3 change nearly every inspector screenshot on
   purpose (§7.1 names which); every changed shot is looked at before it is re-taken (`fg diffpage <test>`), and a
   test outside the predicted set is a finding.
8. **Long operations** (`fg presuite`, `fg gauntlet`, `fg recapture`) run in the background with a log; peek at
   `/tmp/fg-<cmd>.verdict` every ~5 minutes, never in a polling loop. Never pipe a gating `fg` call.
9. **A gate finding is answered by its class** (`lint-and-static-checks.md` §3b). A shape is never bent to fit a
   count: where the right shape needs a budget moved, move it in the same change with a dated reason beside the
   number.

---

## 1. What stands today (verified 2026-11-26)

The tool as built is §5 of `docs/plans/inspector-overhaul-plan.md`, class by class with its code; this section
states only what this plan changes or leans on. Files are in `Fizzygum/src/meta-tools/` unless a path says
otherwise. The research that read all of it, every fact with its line, is
`Fizzygum-tests/.scratch/inspector-columns/RESEARCH.txt` (written before the follow-ups landed: grep the names).

### 1.1 The row, its columns and what the widening needs

- **`InspectorRowWdgt`** (a `ClippingWdgt`) is the tool: the content of the window "Inspect" opens
  (`Widget.spawnInspector`, `src/basic-widgets/Widget.coffee`), 760 × 528 (`InspectorRowWdgt.defaultExtent`). Its
  children are its inspectors and the splitters between them, the elements of ONE horizontal division row
  (`StackLayoutEngine`): the row is always DIVIDED, so its cells share exactly the width it is given.
- **The rule of choice** is the row's: `InspectorRowWdgt.showChoice chooser, subject` (a static: it climbs from the
  chooser to the inspector, then asks that inspector's PARENT, one level up, for `showNextTo`), `showNextTo`,
  `_showNextToNoSettle`. A subject the next inspector already shows is RELOADED there (a member's editor takes its
  saved text back as one step of its undo history); any other replaces everything right of the chooser. A chooser
  in no row opens the subject in a window of its own.
- **The widening.** A choice that leaves the row narrower than its cells' least widths widens its WINDOW
  (`_widenMyWindowToFitNoSettle`, toward `_normalWidthOf` the added inspector), only when that window stands on the
  desktop, only rightward, only as far as the desktop's right edge. In any other holder (a panel, a document, a
  dock, a transform island) and past that edge the inspectors NARROW and the row cuts them. One click therefore
  behaves differently by where the window stands, what holds it and the screen.
- **What exists only because the row trades width** (a drag on a splitter raises the most width of the cell on one
  side and lowers the other's, `StackElementsSizeAdjustingWdgt.maxDimsPuttingMyLeadingEdgeAt`):
  `InspectorWdgt._defaultBox`, `mostWidthGivenAway`, `_giveUpMostWidthNoSettle`; `rowSlackWeight` on
  `MemberEditorWdgt` (100), `MemberListWdgt` (0.01) and `ObjectListWdgt` (0.01); the HEIR rule and `sameKind` in
  `InspectorRowWdgt._showNextToNoSettle` / `_removeInspectorsNoSettle`; the widths an object list keeps across a
  view switch (`ObjectListWdgt.leastWidthKept` / `desiredWidthKept`, `InspectorWdgt._showViewNoSettle`'s `kept`);
  the width a view's PLACE desires (`InspectorWdgt.viewsPlace`).
- **The splitters are derived** (`_reconcileSplittersNoSettle`: exactly one between two inspectors side by side),
  each a `StackElementsSizeAdjustingWdgt`, the class the halo's layout adjusters and "Edit layout" use for every
  division stack. The split button (`SplitGripWdgt`, a tab joined to the splitter in the header of the inspector on
  its right) finds its splitter by asking its inspector, which asks ITS PARENT (`InspectorWdgt._splitterBeforeMe`:
  `@parent?.splitterBefore? @`).
- **Neither the splitter nor the split button keeps the press** (no `pressBegan` of their own; the handle that
  does: `HandleWdgt.pressBegan`), so inside a pane that scrolls by a plain drag the pane scrolls under their drag.
- **The body the inspectors stand on** is painted by the row (`laysTheInspectorBodyUnderItsParts`,
  `InspectorBodyAppearance`, which asks the widget's PARENT).
- **Who assumes "an inspector's parent is the row, and the editor is the row's next inspector"**: `showChoice`
  and `_splitterBeforeMe` above; the macro toolkit's `memberEditorFedBy` (`src/macros/MacroToolkit.coffee`, the
  block "THE INSPECTOR'S TWO LOCATORS": `inspector = memberList?.parent; row = inspector?.parent;
  row.inspectors()`), `topMemberList` (the RIGHTMOST member list of the front window); the rigs of §7.3.

### 1.2 The header, the chooser, the lists, the editor

- **`InspectorWdgt`**: a vertical division stack of its header band (its subject's name; a `ChipWdgt` built
  `current: true` naming the class above the subject, whose press chooses that class: `chooseMyClass`), its chooser
  band when its subject offers more than one view (`_views`, a hand-kept table by what the subject holds or
  answers: "Source" for a member; else "Members", then "Children" for a widget, "Instances" and "Subclasses" for a
  class's prototype), and its view. `ChipWdgt` has no other user in `src/`; its `current` look is the theme's
  `chipCurrentFill` / `chipCurrentStroke` / `chipCurrentText`, the values of a toggle that is on.
- **`MemberListWdgt`**: a toggles band (Methods, Fields, Inherited, and "Own props only" on an object), the list,
  a footer band of four TEXT buttons (Add… Duplicate… Rename… Remove) built only where the subject's members can be
  edited (`MemberRef.canEdit`). Add… is never disabled; the other three are enabled exactly while the chosen
  member is one the subject owns and is not `constructor` (`_reflectMemberSelection`,
  `MemberRef.canBeRenamedOrRemoved`). With the footer its desired width is about 372 px.
- **`ObjectListWdgt`**: one list of objects by a named derivation (`_childrenOfMySubject`,
  `_instancesOfMySubject`, `_subclassesOfMySubject`), no footer; the objects are derived, never carried by a copy or
  a file.
- **`MemberEditorWdgt`** (the code-area family): the text its member reference shows (`MemberRef.shownText`) and a
  Save that hands the text to `MemberRef.save`. Everything the editor asks of its subject is five things:
  `holder`, `name`, `shownText()`, `save(text)`, and the class question `MemberRef.canEdit holder`.
- **The opener on a member**: `Widget.spawnInspector inspectee, member: name` opens the row and calls
  `InspectorRowWdgt.chooseMember`, which asks the FIRST inspector's view to choose it
  (`MemberListWdgt.chooseMember`). The paint tools are edited through it (`_memberToEdit`, "Edit code").
- **A click already carries its modifiers**: `ActivePointerWdgt` hands `activated` the event's `ctrlKey`,
  `shiftKey`, `altKey` and `metaKey`. No widget reads `metaKey` at a click.
- **User mode builds no widget's menu** unless the widget names code a person edits (`Widget.buildContextMenu`'s
  branch for `_memberToEdit`: a one-row menu titled with the widget's name). Developer mode builds the hierarchy
  menu.
- **The widget menu's "Duplicate" is a copy in place** (`duplicateMenuAction`), its "Close" / "Delete" is `close`.
  (Corrected by U3's research: the copy stands on the DESKTOP, whatever holds the original, §5.7 "As built in U3".)

### 1.3 The model: what the meta-object keeps, and what it throws away

- **A class's text is parsed by lines** (`src/meta/Class.coffee`: `_parsedSource`, `getSourceOfAllProperties`,
  `findUpTo`). A member starts at a line `  name: …` (two spaces; `@name:` is a static). Its BODY runs to the next
  line that is a comment at exactly two spaces (`topLevelCommentRegex`) or another member's line. What stands
  between one member's body and the next member's line is that member's STASH (`propertyComment = returned[1]`),
  read and DROPPED; so is everything before the `class` line (`[name, ignored, sourceLines] = …`), and everything
  after the last member's body.
- **What it keeps**: two stores, name to source, both made with `Object.create null`:
  `nonStaticPropertiesSources` and `staticPropertiesSources`, each in the order written. With each function it
  makes it keeps the source that made it (`Class.memberRecordOf`), and with each prototype the value each field's
  source made (`Class.fieldRecordHolds`).
- **An edit** is `Class.applyMemberEdit memberName, source` (compiles first, changes nothing on an error) or
  `removeMember`; a rename is an edit under the new name and a removal of the old. Only
  `ClassMemberRef._editClassMember` / `_removeClassMember` call them from a gesture, each then recording
  (`SourceEditsRegistry.recordClassEdit`: `{scope: "class", className, propertyName, source}`;
  `recordClassMemberRemoval`: `{…, deleted: true}`) and telling the world once (`WorldWdgt.noteCodeChanged`).
- **A world snapshot** carries those records (`section.sourceEdits`) and replays them at load, before any widget
  is restored: the page's classes are first returned to their boot sources
  (`SourceEditsRegistry.returnThePageToBootSources`, by `Class.membersAwayFrom store, boot`, which compares SOURCE
  strings only), then the file's records are applied in order (`replayClassEdits`). A record with extra fields is
  not refused (`SourceEditsRegistry.isARecord`).
- **Where a meta-object exists**: on the compile-at-boot pages (every dev page, the harness page) for every class
  at boot; on a pre-compiled tree (`homepage`) only once the reflective layer is loaded, which opening an inspector
  already awaits (`new Class text, false, false`: a parse only); on a lazy part's classes when the part loads; on
  `lean` never (it ships no inspector either). `Class` itself has no meta-object.
- **A class's statics** show only in an inspector on the class FUNCTION (reached by a double press on a prototype's
  `constructor` row), read-only, never recorded. A prototype's member list never lists them.
- **A package** is a build part. The page knows a class's part two ways that agree: the build manifest
  (`window.FIZZYGUM_PARTS[part].classes`, present from boot for every part but `core`, a lazy part's included) and
  the vault's tag (`SourceVault.store name, text, part`, for every source the page holds, `core` included;
  `SourceVault.namesForPart`). No API lists the parts. On a tree whose sources are lazy the vault is empty until the
  reflective layer loads.
- **A class can be made at run time today**, by the boot's own path (`new Class text, false, true`); two SystemTests
  do it, no product code does. Nothing records it: a snapshot holding its instance is refused in a fresh page
  ("it uses SpikeFooWdgt, which this build does not have"), before anything changes.

---

## 2. Why things are shaped this way

- **Why the window widens today.** The earlier plan measured, in its spike, that a row made a viewport's content
  "kept its own height when the window grew", and read the viewport family's history of two-writer livelocks as the
  cost of fixing it. So it kept the row DIVIDED (the stack engine hands out exactly the width it is given) and let a
  drill that did not fit widen the window instead (its D4), "nothing ever dropped from the left". The measurement
  was of a plane that had declared nothing: the five declarations of §5.3 are what that spike lacked.
- **Why columns trade width.** A divided row moves a split by trading the most widths of the two cells beside it,
  their sum unchanged. Everything in §1.1's fourth bullet exists to keep a person's split standing across a choice
  in a row that trades. A row whose columns each have a width of their own has no trade to remember.
- **Why the class is a chip that looks ON.** The chip was the one survivor of the old breadcrumb, whose current
  class wore the accent; alone in a header it reads as a toggle that is on (owner, after round 3).
- **Why the meta-object drops comments.** `Class` was written to turn a class's text into its members' code; an
  inspector that showed a member's source came later and read the same stores. Nothing has needed a comment at
  run time until now (§1.3).
- **Why there are no method categories.** The source has never had them: a handful of files carry hand-drawn
  banners, most carry nothing (§4.3).

---

## 3. The distilled argument

1. **Widening is the wrong mechanism, by the owner's own test** ("typically widgets don't expand on their own"),
   and by measurement: at every size round 1 tried, the widening columns and the plain scrolling of FULL columns
   were both refused once a fourth and fifth level existed (about 1900 px of lists and editor).
2. **What a level COSTS decides the shape, not how the row overflows.** Two levers made four levels fit: the body
   out of the row (below, at full width, where code wants to be), and footers that do not set a list's width
   (icons). With both, a laptop shows all four lists whole and ten lines of code.
3. **The set stays general because the body's place is the browser's setting.** The same sequence, the same rule
   of choice and the same set serve "below" and "beside"; another browser sets the other. Nothing in the set
   knows.
4. **A scrolling set is uniform where the widening forked**: one behaviour in every holder and at every width, down
   to one column in view. The one place where the holder decided behaviour is deleted, not guarded.
5. **The model is small where it touches the meta-object** (§4.2): the parse already walks every comment line it
   drops; keeping them is two stores beside the two it fills, and a category is one more read of the same lines.
6. **What failed before, and what is different**: the scrolling row was rejected unmeasured (reframe 3); the first
   scrolling design of this arc kept the lists full and the editor in the row, and the owner's doubt stopped it
   before it was built; the shape here was compared on the real build, five times, before a line of plan.

---

## 4. What was measured (2026-11-26): the prototypes, then four spikes

Nothing in this section changed a source file. The prototypes are patches applied to the running page
(`Fizzygum-tests/.scratch/inspector-columns/compare/probes/patches/`); the spikes are read-only probes and their
reports (`Fizzygum-tests/.scratch/inspector-browser-loop/spikes/S1-REPORT.md` … `S4-REPORT.md`, each fact with its
file and line, each number with how it was measured).

### 4.1 The shape (prototype rounds 4 and 5; `compare/COUNTS-4.md`, `COUNTS-5.md`, `REPORT.txt` from line 505)

- **The scrolling set settles** at every size tried (760 × 720, 1366 × 768, 1440 × 800, a tablet, a phone both
  ways), mouse and finger, with the five declarations of §5.3. The two hazards (§5.3) were each reproduced and each
  fixed, with a control run.
- **Rows and lines.** With full lists and the body below, the strip of lists was 312 px at every size and the
  lists showed 6 / 6 / 5 / 4 rows (packages, classes, categories, members); with a footer on every list 6 / 5 / 4 /
  4 (the package list has none). The body: 10 lines × 191 characters at 1366 × 768, 7 × 104 at 760 × 720, 11 × 202
  at 1440 × 800, 10 × 142 on the tablet, 14 × 52 on the upright phone.
- **The least window for five rows a list and ten lines of body is 807 px tall**, at any width: the member list's
  own bands (144 px) decide it. A 1366 × 768 screen is 39 px short. Today's default window is 760 × 528.
- **Widths, icon footers**: 236 / 236 / 383 px and the last list the rest. The class's list is 383 px because of
  its four view toggles, in every footer variant.
- **Gestures** (presses plus wheel notches) at a laptop, code tasks: reach a method from a package 5; a sibling
  method 2; a method in another category 7; a sibling class 4; a class's comment 2; edit and save and save back 13.
- **The object flows** cost far more, for a reason that is the product's and not the shape's: a widget's own
  `color` is not in its member list until Inherited is pressed, and then stands about 250 rows down (137 gestures
  to change a rectangle's colour, 107 of them reaching the row). "Own props only" with Inherited leaves 33 rows,
  `color` the 20th.
- **Opening separately**: the menu row costs 2 gestures, Cmd-click 1, and each left the original identical in every
  run. At a laptop a browser fills the screen, so the new window cascaded every time.
- **What confused**, seen in the pictures: the trail reading "rectangle › RectangleWdgt" and "rectangle › rectangle
  › rectangle"; an instance named "Rectangle" in a list and "rectangle" in its header; each Subclasses level needing
  a second press; a drilled value emptying the body; a class's view toggle closing everything right of the class; a
  separately opened window looking exactly like its original; developer mode's menu putting the new row above eight
  rows naming the widgets under the pointer.

### 4.2 The meta-object: comments, the edit path, the cost (spike S1)

- **The parse drops about 47 % of the shipped class text**: 1.77 MB of stashes before members (3756 of 6833
  members have a comment there) and 354 KB of class headers (330 of 560 classes have one). It is lossless at the
  line level (all 560 files regenerate byte for byte from the lines it walks); the strings it KEEPS are not (a body
  that is one blank line joins to the empty string).
- **A stash is not simply "this member's comment"**: about 240 section banners in four hand-drawn styles stand in
  stashes; 137 stashes hold two or more comment groups; 76 end in a blank line (a note detached from the member);
  229 classes have a comment in their FIRST member's stash, 79 of them with no header before `class` (their class
  description is written inside the body). Four classes lose real notes written after their last member. No member
  body anywhere holds a two-space `#` line that would end it early. Store order is source order in every class; no
  member name is integer-like.
- **A comment typed above a class member's function in the editor is accepted today**: compiled, kept word for
  word in the store and with the function, shown back, recorded and replayed. The BOOT path cannot take a comment
  glued to a member's text (the compiled function loses its parse-time name, and a member that needs a helper trips
  `HELPER_VAR_NOT_STRIPPED`). So a member's comment lives in a store of its own, never in its source string.
- **`Class.membersAwayFrom` and `replayClassEdits` compare and apply source strings only**: a comment or a category
  kept beside the source and changed by an edit would not be returned to boot at a load, counted in the load's
  confirm, or replayed, unless both are taught. Duplicate and rename copy the source string only.
- **Keeping every stash costs** (`index-sw.html`, Chrome, medians of 5): the parse 26.2 ms to 39.8 ms; the boot
  1916 ms to 1920 ms (within noise); the heap after a collection 63.65 MB to 68.00 MB. The vault already holds every
  byte for the page's lifetime: the kept comments are copies.
- **Who else reads what this touches**: the `null-literal` stink's sanction for `getSourceOfAllProperties` pins
  exactly two `Object.create null` there; `buildSystem/lib/call-sites.js` maps a member's lines back onto its file
  verbatim (a source string must never gain its stash's lines); the serialization rig's `bootOfClass` reads the two
  parse functions' results BY POSITION (`[2]`, `[1]`: elements may be appended, never reordered); seven SystemTests
  read the stores (S1's Q3 names them), one of which opens an inspector ON a meta-object and lists its fields.
- NOT RUN: a pre-compiled tree and `lean` (none on disk; a spike may not build). `fg homepage` after U5 is their
  first run.

### 4.3 The tree's methods, and what organisation exists (spike S2)

- **4485 instance methods and 279 static ones in 560 classes** (1793 instance fields, 276 static). Per class: median
  2, ninth decile 17, largest `Widget` with 396; 367 classes have five or fewer; seven have more than a hundred.
- **Existing banners are not categories**: 83 classes carry a decorated or titled comment line at the member column
  (about 290 lines in six forms), 477 carry none. They name topics and cite plans; read as "applies until the next
  marker" they over-apply (`TextWdgt`'s one banner would file 24 members under "text widget measuring", `edit` and
  `tripleActivated` among them). Only 44 lines of Morphic heritage (`# Point comparison:`) are category-shaped.
- **The prototype's name rule does not scale**: over the whole tree 50.7 % of instance methods land in a fallback
  ("as yet unclassified" 28.4 %, "private" 22.3 %). Judged by hand on six classes (290 methods), 63 % needed a move.
  Assigning the whole tree is therefore about 4760 methods to read, about 3100 of them placed by hand, and 1600 to
  2500 marker lines in about 370 files if no method is moved in its file.
- **A vocabulary** the data supports (S2's Q3, "Vocabulary"): sixteen names that recur across the tree's kinds of
  class, most of them already implied by a house convention, with the classic value-class names beside them. The
  prototype's "choosing", "filtering", "member editing" are the inspector's own verbs: right there, wrong elsewhere.
  A few big classes want a name or two of their own.

### 4.4 Class-level verbs, run in a live page (spike S3)

- **Add works today with no product change to make the class**: `new Class text, false, true` on a one-line text
  (`class X extends Y`) gives a class that the member list, the class button, Instances and the parent's Subclasses
  all show at once, whose members are edited and recorded as any class's.
- **A snapshot does not carry it**: saved, and loaded in the same page, fine; in a fresh page the load is refused
  before anything changes. ONE more record in the same ordered log, carrying the class's whole text and its part,
  applied by hand before the load, made the fresh-page load work (the instance back, the member edits replayed, the
  inspectors on its prototype restored). It must be replayed at the load's first step
  (`Deserializer.loadWhatItNeeds`), not after the teardown: the checks that run before the teardown leave a class
  that is still to arrive unjudged.
- **A new class's name must be checked first**: an existing class's name silently redefines it and leaves the world
  unsaveable; `Audio` overwrites the browser's own constructor; `toString` becomes a class. One test refuses them
  all: a capitalised identifier, not a reserved word, and no `name of window`.
- **Remove works for a class made at run time** with no instance and no subclass (the global, the vault's entry and
  its line count go; its records must be pruned or a fresh page makes it again). **Rename works for one too**, at
  the highest cost: every other class's code naming the old global throws, every instance's id changes, a subclass's
  text still says the old name.
- **For a class the build ships, rename and remove are not honourable**: a fresh page boots the old name;
  `RectangleWdgt` is named in the code of 5 other classes and in 171 test files, `Point` in 241 classes.
- **Duplicate** from the current stores compiles to a working class; it loses every comment (until U5 keeps them)
  and its references to its own name still name the original.
- **The worst outcome found**: an inspector left open on a removed or renamed class's prototype still takes edits;
  its Save writes a record for a class that is gone, throws in layout (`LAYOUT_ERROR`), and the world cannot be
  saved while it stays open.
- **Packages**: nineteen parts on the page tried, their classes 242 (`core`) down to 1; no verb on a package has an
  honest meaning at run time (a part is build data: a fresh page has it as the build made it).
- NOT RUN: `index.html` (a lazy part not yet loaded), any pre-compiled tree, anything about categories (nothing
  exists to run).

### 4.5 The prediction: the suite under the whole shape (spike S4, then two suite runs)

The prototype's chosen shape (round 5: the set in a viewport, the body below with its divider, the trail, the plain
class button, icon footers, the menu row) was assembled as ONE prelude that installs itself in the harness page for
every test and opens it through the product's own openers (`spikes/s4-shape-prelude.js`, built by
`s4-build-prelude.js` from the seven patch files copied unchanged; a second file, `s4-shape-prelude-locator.js`, is
the same with the macro toolkit's `memberEditorFedBy` taught to find a body that stands below). Proved on single
tests first (a test that opens no inspector passes byte for byte with the prelude installed; the picture
`spikes/s4-proof-inspect.png` shows the shape on screen through "Inspect"), then the whole dpr-1 suite, mouse, was
run under each (`node scripts/run-all-headless.js --prelude=<file> --max-stalls=60`, from `Fizzygum-tests/`; logs
`spikes/suite-under-locator-prelude.log` and `suite-under-base-prelude.log`; the reading `spikes/PREDICTION.md`).

- **Under the shape with the toolkit's locator taught: 486 played, all 8 shards complete, 43 FAILED, 443 passed.**
  Every one of the 43 is among the 48 tests that touch the inspector by code (§7.1). **No test outside them failed:**
  the shape reaches nothing that does not open an inspector.
- The 5 that touch the inspector and still pass: `macroAStepThatThrowsStopsStepping`,
  `macroInspectorOnAClassShowsItsStaticsSource`, `macroInspectorOnNonWidgetIsReadOnly`,
  `macroInspectorSaveRefusesCodeThatDoesNotCompile`, `macroInspectorShowsAnUndefinedFieldAsUndefined`.
- All 21 tests of the churn set fail, as they must (their pictures show a member list).
- **Most of the 43 do not fail on pixels alone**: three do (`macroAnalogClockInspectEdit`,
  `macroInspectorCutListSaysSo`, `macroInspectorShowsAValueAsCode`); the others break a macro's step or an
  assertion first, by the mechanisms §7.1 tabulates (a window read from a list by a `.parent` chain; a row index;
  a class opening on its categories; asserted widths of a widened window; a target scrolled out sideways, which the
  toolkit reports as an aim missed). The ports are the larger half of U1 and U2, not the recapture.
- **Under the shape with the toolkit untouched: 47 failed**, the same 43 and four more that fail ONLY on the
  toolkit's locator (the editor read as "the row's next inspector"): `macroAStepThatThrowsStopsStepping`,
  `macroInspectorOnAClassShowsItsStaticsSource`, `macroInspectorSaveRefusesCodeThatDoesNotCompile`,
  `macroInspectorShowsAnUndefinedFieldAsUndefined`. One touching test passes under both:
  `macroInspectorOnNonWidgetIsReadOnly`. So the port of the locator alone (U1.6) clears four tests, and no more.
- **What the picture says of the default window**: opened at today's 760 × 528, an object's column (header,
  chooser, toggles, footer) shows ONE row and the body two lines of code (`spikes/s4-proof-inspect.png`). Decision
  D5 is not a nicety.
- **What this run cannot see**: it is the WHOLE shape at once, so each unit still predicts its own set (U1 claims
  far fewer); the prelude stands in no packages and no comments (an opener on a class opens on that class's stood-in
  categories); a row built with no window keeps its body beside; Cmd-click is inert (the toolkit queues world
  events, never DOM ones); finger, dpr 2 and WebKit were not run.
- **A run under a prelude that makes macros throw needs `--max-stalls=60`**: a macro that throws never ends its
  test, the runner waits 30 s for each and abandons a shard after 12, and the 27 `macroInspector*` tests sort into
  one shard.

---

## 5. The target

§5.1 to §5.8 are the SHELL (units U1 to U4): the shape, on the subjects the tool has today. §5.9 to §5.13 are the
MODEL and the levels it feeds (units U5 to U8). Code here is a sketch checked against the tree on 2026-11-26, not
text to paste: every member is checked against the file as it stands, `docs/architecture/widget-authoring-guidelines.md`
and the gates. A header comment given here is the class's contract: the unit that builds the class writes it true.

### 5.1 The classes

| Class | Kind | What it is |
|---|---|---|
| `InspectorBrowserWdgt` | NEW, the tool | What "Inspect" opens and a window holds. It owns the SEQUENCE of inspectors and the rule of choice, and says where each inspector stands: its lists in the set, its body where its setting says (`bodyPlace`: `"below"` or `"beside"`). Top to bottom the cells of one vertical division stack: the trail band, the set's viewport, and, when the body stands below, a divider and the body's place |
| `InspectorRowViewportWdgt` | NEW, the set's viewport | A `ViewportWdgt` of the house's role-named family (`VerticalStackViewportWdgt`, `PopUpRowsViewportWdgt` are the models): content-sizing, its plane holding no loose content, no drops, no scroll-policy toggle, no editing amenities. It scrolls sideways only, rests on column edges, and reveals a column |
| `InspectorRowWdgt` | CHANGED, the set | The ROW of inspectors and the dividers between them, the plane of that viewport. It keeps its structure (its cells, its derived dividers, each inspector's split button) and gains its measure. It LOSES the rule of choice (to the browser), the widening and the trading |
| `InspectorColumnDividerWdgt` | NEW | The divider between two columns of the set: the look and the joined split button of today's splitter, a drag that sizes the ONE column on its left. It keeps the press |
| `InspectorWdgt` | CHANGED | One column: unchanged in what it is. Its class is named by a plain button; it holds its stated column width; the trading members go |
| `MemberListWdgt`, `ObjectListWdgt` | CHANGED | Each ends in the one icon footer (§5.7); the object list gains derivations (§5.11) |
| `ListVerbsBandWdgt` | NEW | The ONE footer of every list: a band of drawn icon buttons, one per verb its list's kind offers, each enabled by the list's own rule |
| `PackagesRef`, `PackageRef`, `CategoryRef`, `ClassCommentRef` | NEW, values | The subjects of the new levels (§5.11), small values an inspector holds and a save carries, as `MemberRef` is |
| `ChipWdgt` and the theme's `chip*` roles | DELETED | Their one user, the class chip, becomes a plain button (U2) |

All of it stays in the lazy `meta-tools` part (`buildSystem/parts.json`), reached from core through the doors of
§5.12 only, each under `world.parts.whenAllLoaded` (the two existing doors' comments in `Widget.spawnInspector` say
why a class-existence guard is wrong for a lazy part).

### 5.2 The picture

The owner looked at `Fizzygum-tests/.scratch/inspector-columns/compare/img5/c5-icons-laptop.png` (the code path)
and `compare/round4.html`'s object flows. In words, top to bottom, a 1366 × 768 window on the code path:

```
┌ Inspector — Packages ─────────────────────────────────────────────────────────────────────────────┐  title bar
│ [meta-tools] › [InspectorRowWdgt] › [choosing] › [showNextTo]                                       │  trail band, 52
├───────────┬─┬────────────────┬─┬───────────────────────────────┬─┬────────────────────────────────┤
│ Packages  │⋮│▒ meta-tools     │⋮│▒ InspectorRowWdgt [ClippingWdgt]│⋮│▒ choosing                       │  headers, 44
│           │⋮│                │⋮│ Categories Comment Inst… Subcl…│⋮│ Methods  Fields  Inherited     │  toggles, 48
│ fizzytiles│⋮│ InspectorBody… │⋮│ accessing                      │⋮│ _removeInspectorsNoSettle      │
│ harness   │⋮│▓InspectorRowW… │⋮│ testing                        │⋮│ _showNextToNoSettle            │  rows, 42 each
│ maps      │⋮│ InspectorWdgt  │⋮│▓choosing                       │⋮│ chooseMember                   │
│▓meta-tools│⋮│ MemberEditorW… │⋮│ layout                         │⋮│▓showNextTo                     │
│           │⋮│ [+][⧉][✎][🗑]   │⋮│ [+][✎][🗑]                      │⋮│ [+][⧉][✎][🗑]                   │  icon footers, 52
├───────────┴─┴────────────────┴─┴───────────────────────────────┴─┴────────────────────────────────┤
│ ⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯  the divider (dragged)  ⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯⋯ │  12
│ showNextTo                                                                                         │  the body's header
│ # `subject` shown right of `inspector`, mine, as one settle (showChoice says what that means).     │
│ (inspector, subject) ->                                                                            │  the body: comment,
│     @_settleLayoutsAfter => @_showNextToNoSettle inspector, subject                                │  then code
│                                                                                            [Save]  │
└────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

Measured in round 5 at that size: the lists 236 / 236 / 383 px wide and the last taking the rest (473), all four
whole; 6 / 5 / 4 / 4 rows in view; the body 10 lines of 191 characters. At 760 × 720 the first two lists are
scrolled out and the last two stand whole, the body 7 lines. On a phone held upright one list stands whole and the
body has 14 lines; held sideways this shape gives the body no room (known, and chosen: the owner ruled "always
below" after seeing it).

As built in UR2 the code browser's title bar reads "Code browser — showNextTo" there (the trail's last level, L28), and
its window opens as wide as its four columns, within the desktop (L27; §5.13).

### 5.3 The set that scrolls (U1)

**The measure.** A column's width is a FIELD: its NATURAL width (what its cells desire: its header's, its
chooser's, its view's) until a divider sizes it, then its STATED width (`InspectorWdgt.statedWidth`, never below
the column's least width). Only the set's LAST column may take more than that. The set's width is the larger of its
columns' and dividers' widths together and its viewport's width, then widened, when it overflows, so that its END
is a column's left edge (the last column takes that slack too). Its height is its viewport's. That box is the
row's measure, the row's own layout pass lands on it, and the row declares the measure to be its whole frame:

```coffee
  # (InspectorRowWdgt, as its viewport's plane: what it declares, as built)
  scrolledContentMeasure: (viewWidth) ->        # read from fields and the viewport's size only
  scrolledContentMeasureIsMyFrame: -> true      # my measure is committed verbatim: no window floor, no grow-to-fill
  implementsDeferredLayout: -> true             # my division row's own pass places my cells: a committed frame owes it
  columnLefts: ->                               # where my columns stand, from fields: the measure, the rest points
  takesMySlack: (column) ->                     # only my last column takes the spare room
  # (InspectorRowViewportWdgt)
  _isContentSizing: -> true                     # without it the measure is never asked
```

As built, the set is the ONE writer of its frame: it declares neither `arrangesOwnScrolledChildren` (the viewport
would then call an arrange the row lacks: it throws) nor `viewportConstrainsMyWidth` nor `managesOwnScrollPinning`
(inert on this plane); it declares `implementsDeferredLayout`, without which a frame the viewport commits silently,
while the browser's own arrange sizes the viewport, leaves the columns placed for an old width. The column ANSWERS its
own width (`InspectorWdgt.getDesiredDim` from `statedWidth`; `getMaxDim` asking its set `takesMySlack`), not its
division box (the engine ignores a container cell's own least and desired). Measured over 865 window sizes and
choices: the set's box always its measure, every column where `columnLefts` says, no re-visit. The prototype's
two-writer patch (`compare/probes/patches/scroll.js`, `shape6.js`) proved the behaviour; it is no model for the code.

**Scrolling.** Sideways only (the set's height is its viewport's, so there is no travel down). The REST POINTS are
0, the columns' left edges short of the scroll's end, and the end itself (`InspectorRowViewportWdgt._restOffsets`;
the end is a column's left edge whenever the last column is no wider than the view). A notch's travel enters by ONE
branch-free seam of the base, `ViewportWdgt._wheelTravelX` (`scrolledBy` stands at the complexity ceiling), and the
scroll bar's own write, a wire's delivery onto the "scroll x" pin, rests too (`setScrollX`, the sheet's whole-cell
precedent). A sideways wheel notch moves one rest point and, at the end, passes
to the pane outside (the house's wheel rule). A drag comes to rest on the nearest rest point at the stroke's END
event, never in a later frame (`ViewportWdgt._stopScrollStep` is where every scroll step ends; the momentum glide
is already suppressed while a test plays). By touch a plain sideways drag anywhere on the columns scrolls the set
(the direction latch: a list takes a vertical stroke, the set a sideways one). The scroll bar is no finger control.

**A choice reveals its column** (`InspectorRowViewportWdgt.revealColumn inspector`, read from fields): after the
choice's settle the set scrolls the least way, to a rest point, that shows the column whole (its start, when it is
wider than the view). As built (U2), `InspectorBrowserWdgt.showChoice` reveals the inspector the choice SHOWS, which
`showNextTo` answers (the fresh or reloaded one; the chooser after a choice of no subject), once `showNextTo` has
returned: the thin-wraps convention keeps `showNextTo` the plain settle wrapper; a body below is no column, and its
reveal moves nothing. **A choice that removes columns HOLDS the scroll where it found it** (the owner's ruling L11,
which overturned U1's "scrolls back by the arrange's clamp alone": the clamp slid the chooser under a double-click's
pointer): the set keeps a held offset (`InspectorRowWdgt._heldScrollOffset`, transient) and is at least that offset
plus its viewport's width, its last column taking the rest; the next SCROLL by any path drops it (they all meet in
`ViewportWdgt._scrollX`), and the gap closes by the clamp at a rest point. A choice that changes no column (a reload,
another member shown in the body below) keeps it, so nothing slides under a person's pointer.

**The two hazards, each fixed where it lives and each with a control run** (`compare/probes/hazards.js` reproduces
both):
- a divider, or the split button joined to it, pressed inside a pane that scrolls by drag, lets the pane scroll
  under its own drag. Both KEEP the press (`pressBegan` answers false after `bringToForeground`, as
  `SliderButtonWdgt.pressBegan` does). As built the home is `LayoutChromeWdgt.pressBegan`, for a piece that owns
  its drags (`ownsDragsStartingOnMe`: a splitter, a split button), so every division stack's splitter in a
  scrolling pane is safe; a spacer and an adder own no drag and pass the press on as before (no reader of the kept
  press was found);
- on an ordinary viewport plane each inspector would be LOOSE content, and a mouse drag on a column's header would
  lift the column out of the set (`Widget._amIDirectlyInsideViewport`). The set's viewport answers
  `contentsPanelHoldsLooseContent` false, as `ListWdgt` does, so that drag moves the window as it does today.

**The column divider** (built in U1 as `InspectorColumnDividerWdgt`; generalised by axis in U2 as `InspectorDividerWdgt`,
whose seam reads `dragPlane` / `dragAnchorAt` / `sizeDraggedTo` and writes `_setStatedSizeDeferredSettle`, the same
divider sizing the strip of lists below the set; a kind of `StackElementsSizeAdjustingWdgt`: the halo's
"Resize/move…" tests a neighbour for that class, and a sibling class would get a trading adjuster inserted beside
it; its box exactly its thickness, spreadability 0). A drag sizes the column on its LEFT: that column's stated
width follows the pointer's travel since the drag began, from the width it had then, floored at its least width;
the columns right of it shift. The ONE seam is three queries on the divider (`dragPlane`, `columnDragAnchorAt`,
`columnWidthDraggedTo`) that both handlers ask, each mapping its own pointer and writing the column
(`_setColumnWidthDeferredSettle`) itself. The solve reads two things fixed at the drag's start (the pointer's place in the
VIEWPORT's plane, the column's width), never the row's place under the pointer, so a drag at the scroll's far end
cannot run away as the clamp slides the plane (RESEARCH Q3b's inferred hazard; the unit proves it by a run at the
far end). The split button moves the same split through ONE seam on the divider that both drags use (the earlier
plan's R12 says which two gates, `check-plane-discipline` C2 and `check-layering` [O], refused a relay from one
widget's handler to the other's: the seam is a query both ask, or a core both call, never a relay).
`InspectorRowWdgt._isMySplitter` asks the capability that seam gives. `StackElementsSizeAdjustingWdgt` is not
changed in what it does for any other stack.

**What is deleted in U1**, each with its comments and every reader: `_widenMyWindowToFitNoSettle`,
`_normalWidthOf`; `InspectorWdgt._defaultBox`, `mostWidthGivenAway`, `_giveUpMostWidthNoSettle`; `rowSlackWeight`
on the three views; the heir rule and `sameKind`; `ObjectListWdgt.leastWidthKept` / `desiredWidthKept` and the
`kept` a view switch hands (a switch keeps the column's own width field); the width a view's place desires (the
place stays: it still takes the column's spare height); `dressAsAViewsList`'s two width parameters; the split
button's trading drag (the splitter's own solve, now `_maxDimsPuttingMyLeadingEdgeAt`, has its own handler as its
one caller). The row stops being a `ClippingWdgt`: its viewport clips, and the browser clips the tool.

**What must still hold, and where it moves**: the body under the inspectors (as built the BROWSER paints it, once,
and the row, the inspectors' parent, answers `laysTheInspectorBodyUnderItsParts` and paints nothing); the derived dividers and split buttons (the row's
reconcile, unchanged in rule, building the divider); the window's title (the browser's
`colloquialName` is its first inspector's; the reconcile's re-title asks the browser's window).

### 5.4 The browser, and the body's place (U1 builds the browser with the body beside; U2 puts it below)

```coffee
# THE BROWSER: the inspector as a tool. "Inspect" opens me (Widget.spawnInspector), in a window or with none.
#   I hold a SEQUENCE of inspectors (InspectorWdgt): the first on the subject a person asked for, each next one
# on a subject chosen in the one before it. A CHOICE replaces whatever follows the inspector it was made in, in
# ONE settle (showNextTo): the subject the next inspector already shows is reloaded there, any other subject gets
# a new inspector, and no subject only removes what follows the chooser. Nothing else ever removes an inspector.
#   WHERE each inspector stands is mine to say, never the sequence's. My LISTS stand in my set, a row that scrolls
# sideways (InspectorRowWdgt in its viewport). My BODY -- the inspector of my sequence that shows one thing as
# text (its subject answers editsAsText: a member, a class's comment), always my last -- stands where my setting
# says: bodyPlace "below" puts it under my set, at my full width, a divider between them that a person drags;
# "beside" leaves it my set's last column. The setting is fixed as I am built.
#   Top to bottom, the cells of one vertical DIVISION stack (StackLayoutEngine), so I have no layout of my own:
# my TRAIL band; my set's viewport; and, with my body below, my divider (InspectorDividerWdgt, a kind of the
# stack's splitter whose drag STATES the strip's height, never a trade) and my body.
# The place is never empty: while my sequence ends on a list it holds a body that shows nothing.
class InspectorBrowserWdgt extends ClippingWdgt
  bodyPlace: "below"
  constructor: (subject, opts = {}) ->          # opts.bodyPlace
  inspectors: ->                                # my sequence, in order: my set's, then my body when it stands below
  @holding: (widget) ->                         # the browser a widget stands in: the nearest ancestor answering showNextTo
  @openInAWindowOn: (subject) ->                # a browser in a window by the hand: the opener's and a lone chooser's one statement
  @showChoice: (chooser, subject) ->            # from the chooser up to its inspector, then up to its browser
  showNextTo: (inspector, subject) ->
  chooseMember: (name) ->                       # the opener on a member (§5.12)
  revealTrailLevel: (ignored, ignored2, index) ->
  colloquialName: ->                            # my first inspector's
  @defaultExtent: ->                            # §5.13
```

- **As built in U1** (the body beside): the browser is a `ClippingWdgt` (it takes over the row's reason to clip) and
  paints the body once; its cell is the set's viewport (`viewport`), whose plane is the set (`row`, its columns
  `columns()`); U1 has no `bodyPlace` field (one value and no reader would be a knob with nothing behind it: U2 adds it
  with its second branch); the row takes no subject, and the browser places every inspector (`_placeNoSettle`); the
  window's re-title is the browser's, told by the row's reconcile (a "Pick up" of a column reaches only the row).
- **The climb.** `showChoice` climbs from the chooser to the nearest ancestor that answers `showsSubject` (the
  inspector), then to the nearest ancestor that answers `showNextTo` (the browser). The second climb is more than
  one level now (inspector, row, viewport, browser; or the body's place, browser). A chooser under no browser opens
  the subject in a browser of its own, in a window, as today.
- **`_showNextToNoSettle`** is the row's of today (§1.1) over `@inspectors()`, minus the heir rule and the
  widening: reload when the next inspector shows the subject, else destroy what follows and place a fresh inspector
  (`_placeNoSettle`: the body's place when `bodyPlace` is `"below"` and the fresh inspector shows a body, else the
  row's end); then the row's reconcile; then the trail rebuilt; then, after the settle, the reveal.
- **What "a body" is** is asked of the subject, never of a view's class: the question `editsAsText`, answered by
  `MemberRef` (which answers `editsAsAMember` today: `InspectorWdgt._views` builds an editor by it) and by
  `ClassCommentRef` (§5.11). As built (U2): ONE question, `editsAsText` (`editsAsAMember` deleted), asked through the
  inspector (`InspectorWdgt.showsOneText`); `MemberRef.sameMemberAs` guards on its own capability.
- **The split between lists and body** is the division stack's own arithmetic, read from fields. The viewport's
  cell states its height (desired = most, no margin): 312 px as built (header 44 + toggles 48 + footer 52 + 4 × 42,
  the strip the owner saw at every size; with the list pane's 4-px padding that is THREE whole member rows and most of
  a fourth, and in a column with a chooser — every widget's and every class's — about two: the owner's ruling L13); the
  body's cell takes the stack's spare. The divider's drag STATES that height (the strip's division box), the size it
  had plus the pointer's travel, floored at the strip's least and capped so the stack stays at every cell's desired
  size; a window resized after a drag keeps the person's split. **As built, NOT the splitter's own trade**: a trade
  clamps each neighbour at its desired size, so the strip could only grow, and a traded split is a share of the spare
  that moves with every resize (U2's research; the prototype the owner saw stated it too). The strip's LEAST is
  derived, the tallest least among the set's columns (190 for a member list, 236 for a column with a chooser), so the
  divider never squeezes a column's bands. Dragged in round 4: the strip 312 to 440 (9 / 9 / 8 / 7 rows, 3 lines of
  body) and to 202 (3 / 3 / 2 / 1 rows, 16 lines).
- **That split has both controls, as every split of this tool has** (the owner's rule of 2026-11-24: a split must
  work by touch, and both controls stay on screen): the 12 px divider for a mouse, and, joined to it as one flat
  piece, a TAB at the left end of the body's header band for a finger: the split button turned a quarter (a chrome
  target's side wide, `splitButtonWidth` tall, so divider and tab together are 44 px down). `SplitGripWdgt` asks
  the inspector it stands in which splitter it moves; the body's inspector answers the browser's divider. The
  prototypes drew the divider alone, so the owner has NOT seen this tab: decision D16, shown on the review page
  before U2's gauntlet, measured by a finger's drag.
- **The empty body** is an inspector on no subject showing a header that reads "(nothing chosen)" over an empty
  pane, so the lists never change height when a member is chosen. As built (U2): its subject is `undefined`, the
  house's one absence value (no new value class: nothing a person inspects is ever undefined), its one view "Nothing"
  a `BandSpaceWdgt` spring of an editor's least size; it is no step of the sequence and names no trail level.
- **With no window** the browser stands on the desktop as any widget and is resized by the halo; a column picked
  out of the set keeps today's rule (its choice opens a window of its own); the plane picked out of its viewport, or
  the body picked out of its place, must leave nothing that throws (U1 and U2 each probe their own).
- **As built in U3.2** (the owner's ruling L16): with the body below, a browser whose set holds NO column — one opened
  straight on a member (a choice in a member list standing in no browser: `showChoice` opens it, its first inspector
  the body), one whose last column a person took out — HIDES its strip of lists. ONE rule,
  `InspectorBrowserWdgt._reconcileMyStripNoSettle`, run from the sequence's one seat
  (`_noteMySequenceMayHaveChangedNoSettle`, which the reconcile of the structure, the set's reconcile and a child's
  departure all reach), inside the settle of what changed the set, so a strip a choice hides or brings back is never laid
  out on the way: the set's viewport SHOWS exactly while the set holds a column (`InspectorRowWdgt.columns`) and is
  otherwise COLLAPSED (`Widget._collapseNoSettle`: still the browser's child, it draws nothing and takes no room, its
  stated height kept, so it comes back at the height it had); while it shows exactly one divider stands, right before
  the body, and while it hides none does, so the body's header has no tab (`InspectorWdgt._reconcileSplitGripNoSettle`).
  A viewport a person took out of the browser is theirs. The divider's rule moved here from
  `_reconcileMyStructureNoSettle`, which now builds only the empty body (`_dropStrayDividersNoSettle` folded in). The
  browser's least with no column is its trail's 52 and its body's 96, 148 (with columns, 396 while a member list stands
  under a chooser and 350 while none does).

### 5.5 The where-you-are band (U2)

A `BandWdgt` 52 px tall, first cell of the browser, rebuilt inside the settle of every choice from the sequence:
one plain button (`SimpleButtonWdgt`, 44 px tall, never narrower than 44) per CHOSEN subject, in order, each
pressing `revealTrailLevel` with its level as its argument (a method name and an argument: no closure); between two
buttons the product's drawn chevron (`MenuRowIndicatorWdgt` with `ChevronRightIconAppearance`, the menu row's
submenu mark, in `menuRowSubmenuChevron`), its glyph square 12 px so its ink (about 10 px) stands at the buttons'
capital height, centred on the buttons' centre line, with `toggleBandGap` of clear space from each button to the
chevron's INK (`ChevronRightIconAppearance.inkSpanX` gives the ink's span; `compare/probes/patches/round4.js`,
`rebuildPathNoSettle`, has the arithmetic, and `compare/probes/crops4.js` measured the result: 10 px tall, centred,
8 px each side). A press brings into view the column in which that subject was chosen, and that list's chosen row.

- A subject that was not chosen names no level: the browser's first subject when it is the packages root
  (§5.11). An object a person asked to inspect is the first level.
- **The level's wording** (decision D9): the subject's name; and, where the choice was made by the class button or
  in a list of objects, the relation first, in words: "class RectangleWdgt", "instance Rectangle", "subclass
  BlinkerWdgt", "child Rectangle 2" (the singular of the view's title; "class" for the class button). Round 4's
  trails read "rectangle › RectangleWdgt" and "rectangle › rectangle › rectangle".
- **As built in U2** (the owner's ruling L12 and the unit's rulings): the buttons are the house's 36-px button in the
  52-px band (the 44 rule met by the band), at the footer band's metrics (inset 12, gap 8); the chevron in a role of
  its own, `inspectorTrailChevron` (the menu row's role names the menu row's surface), at `inspectorTrailChevronSize`
  12, its ink ([4, 9] of its square) `footerGap` clear of each button; the wording in SENTENCE case where the words are
  ours — "Class RectangleWdgt", "Instance Rectangle", "Subclass BlinkerWdgt", "Child Rectangle 2", a widget's level its
  row name ("Rectangle") — and data never re-cased (a member's name, a class's name); the words DERIVED when the band
  is built, from how the chooser's column made the choice (`InspectorWdgt.nameOfMyChoice`), nothing stored; the band
  rebuilt only when its faces would change; a press reveals level k's column (the one it was chosen in, k − 1; level
  0 its own) and that column's chosen row. A trail longer than its browser squeezes its buttons (filed).
- **As built in U12** (L36): after the band's spring, a `footerGap` from it, stands a FIND… button, the house's plain button faced "Find…"
  (wording, its "…" saying a prompt follows), wherever the browser's first step lists names
  (`InspectorBrowserWdgt._offersFind`: none on a step showing one text, none on a browser showing nothing). It names
  no level, so the band holds the levels' buttons and, at its right end, Find…, and the band's reconcile reads its
  presence beside the levels' names (`_trailNames`). A long trail squeezes Find… with the levels until L17's fold,
  which folds levels only (§6 U12).
- A level's button offers "Open in a new inspector" as every such thing does (§5.8).
- The window's title stays the first inspector's ("Inspector — rectangle"); the code browser's, by the owner's
  ruling L28 (UR2), names where a person stands in it: "Code browser" before any choice, then "Code browser — " and the
  trail's last level (§5.13).

### 5.6 The header and the class button (U2)

`InspectorWdgt._buildHeaderNoSettle` builds `classChip` (the field keeps its meaning; the unit renames it
`classButton` everywhere it is read, tests and rigs included) as a plain `SimpleButtonWdgt` with the class's name
as its face and `chooseMyClass` as its action: the house's "a bordered rounded rectangle means press me", the look
of "Add…". `ChipWdgt`, and every theme role only it reads, is deleted in the same unit (grep both repos first: a
role another widget reads stays).

### 5.7 Every list its own footer of drawn icon buttons (U3)

**One mechanism.** `ListVerbsBandWdgt` is a `BandWdgt` standing last in a list view: `footerInset`, then one
44 × 44 `SimpleButtonWdgt` per verb with a drawn icon as its face and `footerGap` between them, a spring,
`footerInset`; its rule along its top. The verbs are always in ONE order: add, duplicate, rename, remove. Each
button carries a tooltip naming its verb ("Add…", "Duplicate…", "Rename…", "Remove"), since an icon alone does not.

**Absent, disabled, enabled.** The list's KIND says which verbs it can ever offer: one that can never apply is not
built (no gap left for it), and a kind that offers none builds no band. A verb that cannot apply NOW is disabled
(the button's own disabled look: no fill, the disabled stroke). Both are asked of the list view by method name, as
a list asks its row facts today (`memberFactsQuery`): the view answers `verbsOffered()` (a subset of the four
names, in order) and `verbApplies(verb)` (asked after every choice, every re-filter and every edit:
`MemberListWdgt._reflectMemberSelection` is the existing seat). The view performs a verb through the reference of
what is chosen, as a member list does through `MemberRef` today.

| List | add | duplicate | rename | remove |
|---|---|---|---|---|
| methods and fields (a class, or an object that takes the instance edit protocol) | always | a member the subject itself holds, not `constructor` | as duplicate | as duplicate |
| methods and fields of a value no edit reaches (a Point, a Color) | — | — | — | — |
| children of a widget | — | a child chosen | — | a child chosen, not a window's content |
| instances of a class | — | an instance chosen | — | an instance chosen, not a window's content |
| packages | — | — | — | — |
| classes of a package; subclasses of a class (every mode; §5.14) | where a class added there has a package: a package's list always; a Subclasses list while its class's text has one (none for a test's own class) | — | — | a class chosen that was made here, with no instance, no subclass, and no other class's current code naming it; disabled, its tooltip says why |
| method categories | always | — | a category chosen, not "all" | an EMPTY category chosen, not "all" |

"—" is absent. The first row is the product's rule today, unchanged. Children and instances follow the widget
menu's own verbs: duplicate is `duplicateMenuAction` (a copy in place), remove is `close`; the list is read again
afterwards. The last two rows land with their levels (U7, U8).

**The four icons are PLACEHOLDERS** (owner: "DRAWN ICON buttons (placeholders)"): simple size-aware marks drawn
with standard drawing commands. A plus and a bin exist (`PlusIconAppearance`, `BinIconAppearance`); the unit draws
a "two overlapping sheets" mark and a "pencil" mark (`compare/probes/patches/round5.js`, `R5DupMark` and
`R5PencilMark`, are the prototype's). Final icons are the owner's, the umbrella's `/convert-icon-size-aware` way,
filed (D11).

The member list's four text buttons, their `…Button` fields and `_buildAndConnectEditRow` go; the prompts they
open and their refusals (`addPropertyPopout` and its twins) stay as they are.

- **As built in U3** (the loop's rulings, `u3/PREP.md` §2, on the research's findings, `u3/research/R3-A-…`, `R3-B-…`):
  - **Only the MEMBER lists have a band.** The table's children and instances rows are PARKED as U3.2 and asked of the
    owner (decision D10): their premise does not hold. The widget menu's Duplicate (`duplicateMenuAction`) stands the
    copy on the DESKTOP (`world.add`, 10 px right and down), so a Children list shows nothing new; its remove is
    `close`, into the bin, so an Instances list keeps listing what it removed; the menu offers both in developer mode
    only, the inspector in every mode; and an Instances list reaches the world, the hand, the bin and shelf, menus and
    the inspector's own parts, which neither verb refuses. What the two verbs mean there is a product decision; until it
    is ruled, a Children, Instances or Subclasses list offers no verb and builds no band (the table's own rule for a list
    that offers none). Ruled 2026-11-27 (L15) and built in U3.2: "As built in U3.2", after this list.
  - **The buttons are 44 × 36, not 44 × 44**: the house's rule for every button. `SimpleButtonWdgt.preferredExtent` holds
    every text button to `max(minimumTargetSize, …)` wide and the house's one button height (`buttonHeight`, 36) tall, and a
    mark-faced one is (`max(minimumTargetSize, buttonHeight)`, `buttonHeight`): the button meets the 44 rule across by
    itself, and the 52 band it stands in meets it down — L12's reasoning, the trail's. PREP (§2) had said 36 × 36, a
    `buttonHeight` square that skipped the width every text button keeps; the orchestrator found it while checking a
    review-page claim, and the house's rule, applied as it stands, settled it with no product question. The table above
    predates both. A `SimpleButtonWdgt` whose face is a drawn MARK (`MenuRowIndicatorWdgt`, `glyphSize` the new metric
    `inspectorVerbMarkSize`, 16) sizes itself so, centres the mark's square in it (14 px in from its sides, 10 from its
    top and bottom) and inks it as a text face is (`SimpleButtonWdgt._faceIsAMark`): no icon-faced button existed.
  - **The words are each button's TOOLTIP**: the words its text button bore ("Add…", "Duplicate…", "Rename…",
    "Remove"), which the menu sweep's "…" and sentence-case rules judge. They belong to the VIEW: `verbsOffered()` is a
    TABLE keyed by verb, each entry its action's method name and its words (a verb's words depend on what its press
    does), never a list literal of names; the ONE order and each verb's mark are the band's (`ListVerbsBandWdgt._verbsInOrder`),
    and the band answers both of a reader's questions itself, its verbs in that order (`verbs()`) and a verb's button
    (`buttonFor(verb)`), so no reader outside it (the toolkit, the menu sweep) reads its pieces.
  - **The seats, and ONE seat for what a member step changes.** `_reflectMemberSelection` is gone: its four callers (the
    build, a re-filter, a row's choice, a reload) ask the band (`ListVerbsBandWdgt.reflectVerbs`), which asks the view's
    `verbApplies(verb)` for each button. "Every edit" needs what the subject OWNS seen as it moves, and that has ONE
    seat: the tail every member step ends in (`MemberRef._notifyOfEdit`, which `ClassMemberRef` inherits, overriding only
    `_tellWhatTheEditReaches`: the holder's `sourceChanged` for an object, `world.noteCodeChanged` for a class) tells
    `MemberListWdgt.noteMembersMayHaveChanged` the step's holder, and every member list on it reflects its verbs again.
    So an add, duplicate, rename or remove through ANY list on that holder (a second browser on the same widget) and a
    SAVE in the body (a Save is a step, and ends in the same tail) show in every list at once: an inherited member saved into
    an own one has duplicate, rename and remove at once. What no step makes is not seen there — a run in an editor
    (`Widget._runningAPersonsCode`, which tells the holder's `sourceChanged` itself) and a product write (a menu's
    `setColor`) — and the next choice asks again. CP1 had the Save call it directly (`MemberEditorWdgt.save`), which
    saw a Save and missed another list's step (Review A, A1); the call moved to the tail, and the Save's own went.
  - **The marks are placeholders** (D11): the plus reused (`PlusIconAppearance`), and three new size-aware marks drawn as
    fills on the control glyph's line, named by their picture — two overlapping sheets (`TwoSheetsIconAppearance`), a text
    cursor in a field (`TextCursorIconAppearance`: never a pencil, which means "edit" in this house, the mark that opens
    the inspector on a member), a bin in outline (`BinOutlineIconAppearance`: the desktop's `BinIconAppearance` misfits a
    button face, its paper interiors showing on the hover and pressed fills, its lines a hairline beside a control glyph).
  - **The member list's natural width falls** to its widest remaining cell: 365 on a widget (its band of filter toggles;
    least 364), a class prototype's own list 246 in a column of 286 (its chooser band; least 285); the band of verbs
    desires 12 + 4 × 44 + 3 × 8 + 1 + 12 = 225 (its spring's 1; least 224), never the widest. The width was the four text buttons' (372) before,
    so every number derived from it moved, and five tests lost the overflow their premise needed, each now stating a
    narrower window: ColumnsScroll, BehavesTheSame, BodyStands' second part and BodyBeside at 900, ChildrenView at 700.
    Four GESTURES changed length too, each for a reason the narrower columns gave (Review B, A3 and A7): ColumnsScroll's
    sideways wheel 300 → 200 (a finger's swipe stays inside the list it starts on, and a class column's list shows
    262 px, so 300 arrived as two 150 px swipes, each resting back on 377, and a later wheel aimed at a column still
    scrolled out: AIM MISSED under the finger; 200 is one swipe, reach 258, with the same rest points), and BodyStands'
    wheel over a class column the same 300 → 200 for the same reason (at 300 its expected value held, but for another
    reason than its comment gave); SidewaysDrag's mouse drag 300 → 200 (at the offset 377 the second column stands
    0..286 in the view and the press about 243 in, so 300 ends past the view's edge, off the set; 200 ends inside and
    still carries the set past the midpoint, 577, nearer 675); DividerSizes' drag 200 → 300 (200 would leave the set
    644 + 12 + 286 = 942 inside the 998 viewport, so the no-squeeze line would see no overflow; 300 makes it 1042).
- **As built in U3.2** (the owner's ruling L15, which un-parked the table's children and instances rows; §6 U3.2):
  - **A CHILDREN list offers the widget menu's own two verbs, in developer mode only** (`ObjectListWdgt.verbsOffered`: the
    table `duplicate` → `duplicateChosenChild`, "Duplicate", and `remove` → `removeChosenChild`, "Remove"; user mode builds
    no widget's menu, so there the list offers none and has no band). Neither asks anything, so neither's words end in
    "…" (the member list's "Duplicate…" opens a prompt). The band is the member list's `ListVerbsBandWdgt`, two buttons,
    desiring 121; it stands as the list's last cell exactly while the list offers a verb, built or taken away by ONE rule
    (`ObjectListWdgt._reconcileMyVerbsBandNoSettle`) at every read of the list and when the mode switches. An INSTANCES
    list offers none (it spans the whole world: the hand, the bin and the shelf, menus, this tool's own parts), and a
    SUBCLASSES list none (classes; D2 decides their verbs). So, against the table above: its instances row is "—"
    throughout, and its children row holds in developer mode only, duplicate further asking a place beside the child
    (below), remove refused on any part of a window (its content, its title bar, its grip), not on its content alone.
  - **Where: exactly where the widget menu offers its Duplicate and its Delete, asking the menu's own guards**, each now
    ONE statement on `Widget` that the menu and the list both ask (`ObjectListWdgt.verbApplies`, on the child the chosen
    row stands for, `_chosenObject`). What the two rows share is `Widget.developerMenuReachesMe`: no container above the
    child takes its menu over (`_widgetToAskMenuTo`, the innermost parent with `takesOverAndMergesChildrensMenus`, else the
    child, extracted from `buildContextMenu`); the child stands on the desktop or among the widgets the hierarchy menu lists
    for it (`getHierarchyMenuWidgets`, which leaves out a viewport's plane, a window's strip, a band's spaces); and it IS
    its own figure (`_enclosingIslandFigure`), since both rows act on the figure. Then each verb's own guard: Duplicate, a
    child that refuses no copy (`refusesDuplication`, the bin's opener; public now, since the list asks it from outside)
    and whose parent has a place for one beside it (below); Remove, a child the menu's Delete closes as itself
    (`windowClosedInMyPlace`: undefined for a frame, which closes alone, and for any widget that is no window's part —
    the content-to-frame redirect `_closeNoSettle`, `_moveToTrashNoSettle` and `_wouldTrashSeverAnything` each spelled
    inline, made one statement).
  - **Duplicate asks its OWN question, `Widget.copyPlaceBesideMe`** (the orchestrator's ruling within L15's words, "beside
    the original, in the same parent", after Review A): "next" where a spec places the figure among its parent's cells (a
    division element, an active content-stack element), and the copy (`duplicateBesideMe`) is inserted right after the
    figure by the house's sibling insert, `addAsSiblingAfterMe`, in a settle of its own, by its own copy of the spec;
    "free" where the parent answers `childrenCanLockToMe` (the desktop, a panel), and the copy is treated as the widget
    menu's own, ONE statement the two share (`_standCopyFreeIn`: on top, unlocked from panels, added with no spec of its
    own, 10 px right of and below the original, its fractional situation re-recorded); and no place anywhere else — a
    window's content slot, a band docked on it, a nested window, a viewport's bars and plane, a free child of a plain
    rectangle — so no Duplicate there. The widget menu's Duplicate is unchanged: `duplicateMenuAction` stands its copy on
    the desktop through the same `_standCopyFreeIn`.
  - **Remove is the menu's Delete exactly** (`Widget.close`: into the bin, or onto the shelf when a shortcut or a wire
    points at the child, as the storage drain files what is closed), so it can be undone from there.
  - **After either verb** the list is read again from its subject in one settle (`_rereadNoSettle`: it shows the copy, or
    holds the removed child no more, and chooses nothing), and what followed the old choice goes (`showChoice` with no
    subject). Each action asks `verbApplies` again when pressed, so a button showing a stale state never acts. The seats
    the band reflects at: every read of the list, a row's choice (`chooseRow`), a choice dropped (`clearChoice`), and the
    mode's switch: `WorldWdgt.toggleDevMode` tells every widget that answers `_devModeChangedNoSettle`, in ONE settle, as
    `noteCodeChanged` tells every widget; a write of the flag itself (boot's, a world snapshot's, a test's) tells no
    one. A change to the child that no seat sees (moved, closed or wrapped by another gesture) shows at the next seat.
    The switch tells the widgets standing as it begins (`Array.from Widget.instances`, the destroyed passed over), never
    the live set an answer changes.
- **As built in UR1** (the owner's rulings L23 and L26):
  - **ONE statement per list of why a verb does not apply.** Every list view answers `whyVerbDoesNotApply(verb)` for
    every verb it offers — words placed for a tooltip and a bubble, undefined EXACTLY while the verb applies — and its
    `verbApplies` is DERIVED (`offered and no reason`), so a button's state, its tooltip and its bubble cannot disagree.
    The band asks only the reason (`ListVerbsBandWdgt.reflectVerbs`). The reasons, each what blocks the verb and then
    the rule: a member list's (`MemberListWdgt`; `MemberRef.whyItCannotBe`: `constructor`, an inherited member, naming
    the class whose prototype holds it), a Children list's (`ObjectListWdgt._whyAChildVerbDoesNotApply`, naming the
    child by its row's label: no menu of its own, the only one of its kind, no place beside it, a window's part), a
    categories list's (`CategoryRef.whyItCannotBeRenamed`, `whyItCannotBeRemoved`: "all", a category
    holding methods, counted by `Class.methodsFiledUnder`; "a category gone" guards only the steps themselves — a row
    standing for a category that is gone counts as no choice, so its band says "nothing is chosen"), a list of classes' (`_whyAClassVerbDoesNotApply`: no
    package for a subclass; `PackageRef.whyClassCannotBeRemoved`), and one "nothing is chosen" sentence shared by them
    all (`ListVerbsBandWdgt.nothingChosenWords`). `CategoryRef.canBeRenamed`/`canBeRemoved`, the member list's
    `_selectedMemberCanBeRenamedOrRemoved` and its three "select a property first" informs are gone (an action called
    while its verb does not apply is silent; the BUTTON says why); `MemberRef.canBeRenamedOrRemoved` is the private
    `_canBeRenamedOrRemoved`, derived from `whyItCannotBe`, for `ClassMemberRef`'s move to a category.
  - **A press on a greyed button says why** (L23, reversing U8's silent press): `SimpleButtonWdgt` takes a
    `whyDisabledQuery` option, the NAME of its target's method that answers why it is disabled; a press while disabled
    runs no action, dismisses no pop-up, escalates nothing, and asks that question afresh, saying the answer with
    `world.inform` (`_answerMyDisabledPress`), for the mouse and the finger alike. A press finding NO reason — the band
    stale, what the verb acts on changed at no seat its view knows of (an instance destroyed) — has the button's holder
    reflect (`reflectVerbs`, through `?()`), so the button wakes and the next press acts. A click that continues a
    double or a triple says nothing. Every verbs band's buttons name `whyVerbDoesNotApply`; the member editor's Save
    names `MemberEditorWdgt.whySaveDoesNotApply` ("nothing is edited:\nedit the text to\nsave it"; `constructor`'s,
    MemberRef's words). The menu sweep dispatches actions directly, and is unchanged by it.
  - **The tooltip** (L26): a greyed verb's tooltip is "<words>\n\n<reason>", the reason a SECOND PARAGRAPH;
    `ToolTipWdgt` centres a one-paragraph text as before and sets a text of several paragraphs LEFT, each a block of
    its own half a line box (rounded) below the one before, and keeps a tip within the screen span of its raiser's
    parent where that parent asks it (`keepsMyPiecesToolTipsAcrossMe`: a verbs band), so a verb's tip stands over its
    list's column (moved left to the band's right edge, never left of its left edge).

### 5.8 "Open in a new inspector" (U4)

**What.** On every thing whose press would add a column: a row of an object list (the object), a row of a member
list (the value, when it holds an object worth a list; else the member, opened as the opener on a member opens it),
the class button (the class), a trail level (its subject). The thing opens in a NEW browser in a window of its own;
the original stays exactly as it was (round 5 compared its trail, columns, chosen rows and body before and after,
in every run: identical).

**Two asks, both always there.**
- **A menu row**, by right-click or a hold. In user mode a one-row menu titled with the thing's name, the
  precedent being `Widget.buildContextMenu`'s branch for `_memberToEdit` and its "Edit code" row; in developer mode
  one more row, first, of the menu that is already there. The widget under the pointer is a generic list row, a
  button: it cannot know what an inspector is. The thing is named by a capability the menu's climb reaches, a
  method that answers the opener's own two operands or nothing (`{subject, member}`, exactly what `_memberToEdit`
  answers), asked of the list view through its list by a method NAME (`ListWdgt`'s `memberFactsQuery` is the
  precedent for a list asking its target about a row). The unit's research reads
  `ActivePointerWdgt.openContextMenuAtPointer` and the two menu builders and chooses the seat.
- **Cmd-click**, the mouse's shortcut: `metaKey` reaches `activated` already (§1.2), and no click reads it today.
  A Cmd-click on such a thing opens it separately INSTEAD of choosing it. The macro toolkit gains the verb a test
  needs to click with a modifier, if it has none.

**Where it lands, what it is called** (decision D12): beside the original where the desktop has room for a window
of the default extent (its right, then its left, then below it, 16 px apart), else cascaded 48 px right and down
from it; always inside the desktop (`WorldWdgt.openFrameWith` already keeps a window within the world). Its title
names the thing alone, as any inspector's does.

No pop-out button stands in a column's header (owner, 2026-11-26).

- **As built in U4** (the loop's rulings, `u4/PREP.md` §2, on the research's findings, `u4/research/R4-A-product.md`,
  `R4-B-tests-rigs.md`, and on the two reviews' findings, `u4/REVIEWS-FINDINGS.md`, fixed in the unit's fix pass):
  - **FIVE cases, not four.** A row of an object list opens its OBJECT; a member row whose member holds an object worth
    a list of its own opens that VALUE; any other member row opens the MEMBER as the opener on a member opens it, its
    holder with the member chosen in it (`Widget.spawnInspector`'s `member:`); the class button opens the CLASS (the
    prototype its press chooses, `InspectorWdgt._classAbove`); a trail level opens its step's subject, and the body's
    level the member it shows, in its holder. "Worth a list" is the double press's own test, which stood inline in
    `inspectMemberValue`, extracted into ONE query both read (`MemberListWdgt._valueWithMembersToShow`: an object, or a
    Fizzygum class function, the `constructor` row included, as the double press takes it).
  - **The capability answers `{subject, member, name}`, not the opener's two operands alone**: the user-mode menu's title
    is the thing's name, the words it shows (a row's label, a button's face), and core cannot restate the inspector's
    naming rule. It is ONE question on `ButtonWdgt`, `toOpenInANewInspector()`, asked of the button's TARGET by a method
    name, `toOpenInANewInspectorBy button` (never a closure, never a type test on an inspector in a generic row):
    `ListWdgt`'s, for a row whose action is its `select`, forwards to its view through a query NAME, `newInspectorQuery`
    (the `memberFactsQuery` precedent): `ObjectListWdgt.objectToOpenInANewInspector` and
    `MemberListWdgt.memberToOpenInANewInspector`; `InspectorWdgt`'s answers for its class button alone,
    `InspectorBrowserWdgt`'s for a trail button (`revealTrailLevel`, the step its index names as the sequence stands).
    Every other button names nothing and keeps its plain click. **A menu build runs nothing of a person's** (Review A's
    A5: building a menu now runs this query, and an object list holding no objects — a copy, a restore — derived its
    rows again, labelling every listed object, which runs a widget's injected `colloquialName` and can throw): the
    object list answers from the objects it HOLDS, by `chooseRow`'s second and third rules extracted into the query
    `_objectOfRow` (the list's label at the row's place still the row's, the object still in the derivation: a check
    that labels none), so a list holding none names nothing until its first press, a Cmd-click on its row being a plain
    press; the trail names a step by its button's FACE, read off the button rather than derived again (`_trailLevels`).
    Neither ask rebuilds a list or holds objects, as a press does.
  - **The row**, "Open in a new inspector" (no "…": it asks nothing; no submenu; standing for no widget, since a second
    row standing for the thing would meet every step that finds a hierarchy row by its widget, `rowOfMenuStandingFor`,
    with two), one statement, `ButtonWdgt.addMenuEntriesForWhatIName`, its tooltip "open it in a window of its
    own", asking nothing again (both callers have just asked, and each probes the method it sends). In USER mode, a
    branch of `Widget.buildContextMenu` beside `_memberToEdit`'s: a one-row menu of the thing's own, targeting it,
    titled with its name AS WRITTEN (`titleKind: "value"`: data, never re-cased, `visual-design-system.md` §4.9 — PREP
    §2's "capitals included" was Review A's A6, the member "aProbePoint" shown "APROBEPOINT"; `MenuWdgt`'s and
    `FrameWdgt._titleDisplayCase`'s comments widened: a "value" title is DATA, a value or a thing's name as the thing
    shows it). In DEVELOPER mode the row goes FIRST in the HIERARCHY menu, then a line — the innermost widget of the
    hierarchy that names a thing supplies it (`Widget.buildHierarchyMenu`), a press on a row meeting the row's label
    first — and not in the thing's own widget menu: round 5's shape, one more row first of the menu a developer's
    right-click already opens. A finger's hold reaches the same menus.
  - **Cmd-click**: ONE seat, `ButtonWdgt._actOnClick`, called by both clicks of the button family
    (`ButtonWdgt.activated`, `LabelButtonWdgt.activated`, the only two places a click triggers a button's action) BEFORE
    any action runs: with `metaKey`, on a gesture's FIRST click, and a thing named (`_opensApartOnClick`), the thing
    opens apart INSTEAD (`openInANewInspector`, through the opener with `beside:`), so nothing is chosen, selected or
    scrolled in the original. That click is CONSUMED (Review A's A4: `activated` escalated after the act, and inside a
    panel-based holder the climb reached `PanelWdgt.activated`, which raised the holder over the new window):
    `ButtonWdgt.activated` escalates only a click `_actOnClick` answers goes on. §1.2's "no widget reads `metaKey` at a
    click" held until this unit; Ctrl, though, is read at the PRESS (below).
  - **ONE GESTURE, ONE ACT** (the research's hazard, then Review A's A1–A3). The hazard: the second click of a
    Cmd-double-click fired `doubleActivated` with no modifiers, a member row's double action (`openRow` →
    `inspectMemberValue`) added the value's column, and the original changed after all. CP1 guarded it per CLICK — the
    hand handing `doubleActivated` / `tripleActivated` the same release's facts it hands `activated`
    (`processDoubleClick w, e` / `processTripleClick w, e`, a text escalating its double handing them on,
    `StringWdgt.doubleActivated`), `ButtonWdgt.doubleActivated` skipping its double while Cmd opened apart,
    `_actOnClick` opening nothing more on a click that continues a double or a triple. Review A found the per-click
    guard wrong in three ways: in the CASCADE a default-size original's new window lands over the row pressed, so the
    double's second click landed on the NEW window, and the recognizer, matching widget identity
    (`MultiClickRecognizer.recognizes`), took it for a fresh Cmd-click there (a second window, or a toggle flipped in
    it: A1, reached on the suite's desktop and any laptop); a plain click then a Cmd click did neither the open nor the
    double (A2); a Cmd click then a plain one chose the row and added the column in the original (A3). As built, the
    rule lives where gestures are known, the HAND: a click that opened apart tells it so
    (`ActivePointerWdgt.noteClickActsForItsGesture`, from `_actOnClick`), which arms the gesture's record
    (`_actedGesture`, a third `MultiClickRecognizer`) and forgets the double and triple candidates; every later press
    and release of the gesture — a primary one within `doubleClickWindowMs` of EVENT time and the grab radius of the
    gesture's click before it, `MultiClickRecognizer.continuedBy`, never the widget under the pointer — is read through
    ONE query, `_pointerContinuesAnActedGesture`, and consumed: the PRESS takes no audience (`processPointerDown`'s own
    branch: no `pressBegan`, no raise, no focus change, no grab or hold booked, `mouseDownWdgt` cleared), the RELEASE
    owes no click (`_releaseGoesOnWithAnActedGesture`, asked once per release before `processPointerUp` picks its
    branch: a later click carries the record on, any other release ends it), so no click, no double and no triple. The
    press half was the orchestrator's ruling, after CP4a's first return named a gap and the trace of its worst outcome
    refused it: in the cascade, a Cmd-double on the original's first trail level lands its second press on the strip of
    the button the new window leaves uncovered, and a press with an audience raises the original over the window just
    opened, which vanishes behind it. A gesture whose first click was PLAIN stays plain: `_opensApartOnClick` opens only
    on a gesture's first click, and a Cmd second click on a plain gesture does the plain double (A2's ruling). Deleted
    with the seat: `doubleActivated`'s `metaKey` skip and `_actOnClick`'s own skip of a continuing click (the
    continuing-click test stands once, in `_opensApartOnClick`); the hand still hands the double and the triple the
    release's facts (uniform plumbing; nothing reads a key there now). A Cmd-double-click, a Cmd-click then a plain
    click, and a Cmd-double whose later press lands on the original or on the new window each open ONE window and leave
    the original as it was.
  - **D12's alignment**: RIGHT of the original, else LEFT of it, their TOPS level, else BELOW it, their LEFTS level,
    `InspectorBrowserWdgt.APART_GAP` (16) between — the first where the whole window lies inside the desktop — else
    CASCADED `CASCADE_STEP` (48) right and down from the original's top-left, a place `openFrameWith` then keeps inside
    the desktop by moving the window, never shrinking it (a default-size original at (0, 40) on the suite's 1920 × 880:
    (48, 88), kept at (48, 72)). One static reads three values alone, `InspectorBrowserWdgt._landingBeside original,
    desktop, extent` (no other window is read, so where a window lands never hangs on what else stands there), reached
    through `opts.beside` on `Widget.spawnInspector` and `InspectorBrowserWdgt.openInAWindowOn(subject, opts)`: the box
    of the top widget on the desktop holding the pressed thing (`rootForFocus`), read once as the window opens; a thing
    held by nothing on the desktop opens it by the hand.
  - **The title, by the opener's rule**: the new window is titled by its first inspector, as every window the opener
    opens is (`InspectorBrowserWdgt.colloquialName`). D12's "Inspector — color" is the VALUE case; a member opened apart
    is titled by its HOLDER ("Inspector — apart probe"), as the opener on a member titles one. The new browser opens as
    the opener opens one, at its default extent and its class's `bodyPlace`, whatever the original's.
  - **PC keyboards**: Ctrl+click opens the context menu at the press (`ActivePointerWdgt.processPointerDown`, `e.button
    is 2 or e.ctrlKey`), so a PC has no Ctrl+click to give, and that menu carries the row: on a PC the row IS the way,
    one click more. No other shortcut (a note for the owner on the review page, PREP §0).
  - **`pointerKinds` is per TEST**, so "`pointerKinds: ["mouse"]` only for the Cmd-click half" (§6 U4) cannot be
    written, and the Cmd-click is no mouse mechanism anyway: a modifier is the keyboard's, the product reads `metaKey`
    whatever the pointer, and the toolkit's modifier click is a tap with the key held under a finger. So
    `macroInspectorOpensAThingInANewInspector` is ONE test, run under both pointers, with no `pointerKinds`. The
    toolkit's modifier click is Shift's generalised (`syntheticEventsMouseClickHolding_InputEvents keysHeld`, the keys
    named by the caller and read by one reader, `_keysHeldNamed`, which looks a name up among its table's OWN names,
    `modifierFlagsByName`: Review B 7), with ONE widget-aimed verb on it, `cmdClickOn_InputEvents widget` — one click;
    CP2's `numberOfClicks` went in the fix pass (Review B 6 had found the docs saying its two-click form rode the one
    modifier click, which it did not), so a Cmd-double is made one way: the multi-click takes the keys CLICK BY CLICK
    (`keysOfEachClick` on `_syntheticEventsConsecutiveLeftClicks_InputEvents` and `_nLeftClicksAt_InputEvents`), through
    the L2 verb `multiClickOnHolding_InputEvents positionOrWidget, keysOfEachClick` (`["Meta", "Meta"]` a Cmd-double,
    `["Meta", ""]` and `["", "Meta"]` the mixed ones), aimed at a widget's centre or at a point — not a new mechanism.
  - **The second test's desktop**: on the suite's 1920 × 880 a default-size original leaves no room on any side, and
    BELOW needs 808 + 16 + 808 of height, so `macroInspectorNewInspectorLandsBesideItsOriginal` declares a desktop of
    its own (`testScreenExtent`), 2600 × 1400 — CP2's 1600 × 1400 read only one of the three orders, right before below
    (Review B 4) — on which a 560 × 500 original at (1020, 40) has room right, left and below (it lands right), one at
    (1030, 40) left and below, not right (it lands left), a 600 × 500 one at (1000, 40) below alone, and a default-size
    one at (800, 300) none (the cascade). The first test's first original stands 880 wide so its right has room on the
    suite's desktop (880 + 16 + 1000 = 1896), and every opening from it lands right; its default-size original reads the
    cascade there.
  - **The menu sweep**: the row is no contributor's (`addWidgetSpecificMenuEntries` adds it nowhere), so the sweep's
    derivation demands no root for it: seven roots of its own, each in a fresh window — six in user mode (an object
    list's row, a member list's row on a value worth a list and on any other member, the class button, the body's step
    of the trail and a PLAIN step: Review B's nearby note, no root dispatched the trail's plain branch) and one in
    developer mode (the hierarchy menu over a member row's name). Each builder checks the menu's shape AND what the
    thing names (in developer mode, what the row the menu leads with names: Review B 5, the docs having claimed it for a
    builder that checked the shape only; the "Edit code" root's builder checks the shape only), else `ROOT_UNBUILT`; the
    window the row's dispatch opens goes with the root's teardown. The developer-mode root drives two more prompt OKs
    (the hierarchy's later rows reach a list row label's developer menu, its Color… and Transparency…): a full run 128.

### 5.9 The meta-object keeps comments and categories (U5)

**What a class's record gains**, beside its two stores of sources (every store keyed by member names made with
`Object.create null`, reframe 8):

| Kept | From | Asked as |
|---|---|---|
| the class's comment | the lines before the `class` line, as written, blank lines trimmed at its ends | `classComment` |
| a member's comment | its stash (§1.3) with the marker lines taken out, each line less the two spaces of the member column, blank lines trimmed at its ends; several groups stay several groups | `commentOf name` |
| a member's category | the last marker above it in the class's text; none before the first marker | `categoryOf name` |
| the class's categories | the marker names in the order first met, each once, and any a person added that holds no method yet | `categories()` |

- **One pass, the one the parse already makes.** `getSourceOfAllProperties` walks every stash line today and drops
  it. It keeps what the table says, for static members as for instance members (the loop is one), and returns its
  two source stores at the positions they have today, anything new AFTER them (the serialization rig reads the
  result by position, §4.2). A member's SOURCE string is unchanged, byte for byte: `lib/call-sites.js` maps it back
  onto the file line by line.
- **A marker gives its category to every member after it; which of them are METHODS is asked where it is used.**
  The browser lists a category's methods by the member list's own rule (a member whose value is a function); a
  field under a marker shows under "all" only. The parse tokenises nothing to decide it (6833 lexer runs at every
  boot would be a cost with no reader); the build gate, which has the time, uses the lexer (§5.10).
- **The limits, stated.** The comment a class writes INSIDE its body before its first member (229 classes) is its
  first member's comment, as the parse reads it; text after a class's last member is dropped as today (four classes);
  the order of statics among instance members is not kept. None is needed here; the vault holds the whole text.
- **An edit keeps them.** `applyMemberEdit: (memberName, source, opts = {})`: `opts.comment` and `opts.category`,
  each KEPT as the member has it when its key is absent, set (or cleared, by `undefined`) when present.
  `removeMember` drops both with the source. The class's own: `setClassComment text`, `addCategory name`,
  `renameCategory oldName, newName` (every member in it follows), `removeCategory name` (refused while a method is
  in it). Each compiles nothing and tells no one, as `removeMember` does: telling is the caller's.
- **Boot, and away from boot.** `bootMemberSources` becomes the class's whole boot record (sources, comments,
  categories, the class's comment, its category list), re-read from the vault's text by the same parse.
  `Class.membersAwayFrom` lists a member whose source, comment or category differs;
  `SourceEditsRegistry.returnThePageToBootSources` returns all three, and the class's comment and category list;
  the load's confirm counts them.
- **A snapshot's records** (`SourceEditsRegistry`; a record with fields it does not know is already accepted):
  a member's edit record carries `comment` and `category` when the edit set them
  (`{scope: "class", className, propertyName, source, comment, category}`), and `replayClassEdits` hands them on;
  two record kinds more, each validated by `isARecord` and replayed in the log's order:
  `{scope: "class", className, classComment: text}` and `{scope: "class", className, categories: [names]}`.
- **What the editor shows and saves.** Wherever the text an editor shows is a class member's recorded source (a
  class's own member, or a member an object inherits), the member's comment stands above it, as the file has it:
  `shownText` answers the comment, a line break, the source. `ClassMemberRef.save` splits the typed text at the end
  of its leading block of blank and `#` lines: that block is the comment, the rest the source
  (`Class.splitLeadingComment`, the one place that rule lives, pure), and hands both to `applyMemberEdit`. So a
  comment typed above a method is the method's comment from then on, and joining the two gives back exactly the
  text typed, which is what lets the editor keep its caret and undo history across a Save. An OBJECT's Save hands
  the text on as typed, as it does today (measured: accepted, kept, replayed). `ClassMemberRef`'s duplicate and
  rename carry the comment and the category with the source (`_editCopyUnder`).
- **Cost, measured**: about 14 ms more parse and 4.4 MB more heap on a page that builds every meta-object at boot
  (§4.2). On a production tree nothing is paid until the reflective layer loads.
- **Out of scope, said**: a class's STATICS stay where they are (shown read-only on the class function, never
  recorded); their comments and categories are kept by the same pass and shown by nothing yet. No file is written
  out (decision D4).
- **As built in U5** (the loop's rulings, `u5/PREP.md` §2, on the research's findings, `u5/research/R5-A-meta-object.md`,
  `R5-B-gate-tests-docs.md`; PREP §1's corrections of this section folded in; the present-tense reference is
  `docs/architecture/method-categories.md` §3 and `serialization-duplication-reference.md` §12):
  - **The stores and the accessors** (`src/meta/Class.coffee`): `nonStaticPropertiesComments`,
    `staticPropertiesComments`, `nonStaticPropertiesCategories`, `staticPropertiesCategories` (each a record store,
    `Class._newRecordStore`, holding a member only where its text or an edit gives it something, `Class._keepIn`),
    `classComment` (`""` for none) and `categoryNames` (the list); `commentOf name` and `categoryOf name` answer `""` for
    none; `categories()` is the list, then any other category an instance member stands in, in the store's order.
    No accessor reads the static stores.
  - **The parse**: `getSourceOfAllProperties` keeps each member's stash beside its name and answers
    `[statics, instance, notes]`, the first two positions as they were; the second pass is `_notesOf` over
    `_commentAndMarkersOf` and `Class._commentOfLines`. A `#:` line whose name is no category's stays a line of the
    comment, and nothing throws (the syntax gate drives this parse over every file). The comment and its source are
    split at the LAST leading `#` line (`Class.splitLeadingComment`, PREP §1.4; this section's "the end of its leading
    block of blank and `#` lines" would take a blank line a source opens on), joined by `Class.withLeadingComment`;
    `Class.isAComment` is the one comment rule (a `###` block is none: a stated limit, none in the tree).
  - **The edits**: a cleared note is `""`, never `undefined` (PREP §1.8: JSON drops an `undefined` key, which reads
    "keep", so a cleared comment came back after a save and a load); a HANDED note (a person's, a file's) that is none
    is refused before the compile (`Class._refuseNotes`), and one the member already has is never judged again — nor
    one a copy carries: `opts.notesOf` names the member whose notes the edit carries, as the stores hold them,
    unjudged (the fix pass, Review A's (3): a duplicate or a rename of a run-time class's member whose text holds a
    `###` block or code above it threw). The class's own: TWO whole-value
    verbs, `setClassComment text` and `setCategories names` — `addCategory`, `renameCategory` and `removeCategory` are
    U8's (PREP §2). `bootMemberSources` is `bootRecord` (the whole `_parsedSource`); `Class.membersAwayFrom current,
    boot` takes a meta-object and a record; `Class.classNotesAwayFrom` names the class's two notes away;
    `membersAwayFromBoot` / `membersAwayFromBootCount` are `editsAwayFromBoot` / `editsAwayFromBootCount`; the return
    is `SourceEditsRegistry._returnMember` (an edit handed boot's notes, `""` where none) and `_returnClassNotes`; the
    load's confirm says "returns N class edits to how they stood at boot" (a member once, a class's comment and its
    category list one each: R5-A's default).
  - **The records**: a member's record carries `comment` / `category` only where its edit set them
    (`recordClassEdit(proto, name, source, opts)`); the two class-level kinds `{classComment}` and `{categories}`,
    which a registry holds only from a file (no gesture records either before U7/U8); `isARecord` by SHAPE, naming no
    `Class` (`_isAClassRecordsBody`: one of three kinds, by the field carried); a malformed category refused before
    anything changes where `Class` is (`SourceEditsRegistry.malformedCategoryIn`, asked by
    `Deserializer._sourceEditsCategoryProblem`, the last rule of `_sectionSourceEditsProblem`: dev at once, a
    production tree at the load's re-entry after the layer, lean applying no class record and saying how many); a
    comment that is no comment, or a list naming one twice, refused by the meta-object at the replay, logged and
    counted as unapplied (`_replayClassRecord`); `recordMembersStillRunning` writes the member's notes with its source.
  - **U5.4 HELD for U7** (PREP §2): `shownText` and the Save's split are not built; `ClassMemberRef._editClassMember`
    takes `opts` for edit and record alike, and `_editCopyUnder` carries a member's comment and category through a
    duplicate and a rename (`notesOf: @name`; the copy's record gets the carried notes, each only where there is one).
    No product caller of `splitLeadingComment` / `withLeadingComment` yet: the SystemTest
    reaches them.
  - **Measured** (`u5/cp2b/parse-proof.txt`, HEAD's `Class` and the working one each on the working text of every
    file, 566 class files, 551 src + 15 harness): every member's source string and every class's compiled output
    identical (0 differ each); kept 336 class comments, 3620 instance and 329 static member comments; the class rebuilt
    from what is kept explained in 566 of 566 (byte-exact 1; blank lines set aside in 563 classes, 1965 lines; the
    spacing around a member's colon in 10, 152 member lines — PREP §1.5's "other 10"; a tail after the last member in
    4, 14 lines; statics' places in 66, 241 statics after an instance member); split of the join and the text laid back
    differing for 0 of 7053 members (PREP §1.4's one exception, `LCLProgramRunner.constructor`, passing once its five
    dead lines went); markers planted in six classes, every member in its planted category; four plants biting.

### 5.10 The marker, the vocabulary and the gate (U5)

**The marker's form** (spike S2 planted six candidates in copies of the tree and ran the real parse, the real
compile, the boot's dependency scan and thirty gates over each):

```coffee
  #: accessing

  # my inspectors, left to right
  inspectors: ->
```

A line that is exactly two spaces, `#:`, one space and the category's name, `/^  #: ([a-z][a-z ]*[a-z])$/`, a blank
line above it and below it. No line of the tree begins `#:` at any indent today, so nothing existing reads as a
category and no banner must be decided first (the dashed, ruled and slashed banner forms would each claim 10 to 89
existing lines); dropping the `#` by mistake is a compile error the syntax gate already reports (where
`# category: x` would silently make a field); compiled output, dependency edges and every gate were identical with
410 markers planted. **It excludes nothing and changes no shipped byte of code**: it is no successor of the two
retired exclusion markers (`check-region-markers.js`, `check-whole-file-markers.js`), whose lesson was that
invisible text-level EXCLUSION is the wrong tool. A category's name is lower-case words; no word of it may open
with `extends` (the boot scanner reads `extends` and the word glued to it or after it anywhere on a line, so
`extendsfoo` makes an edge to `foo` as `extends foo` does).

**The vocabulary is recommended, not closed**: a class may name a category of its own where none fits (the
inspector's "choosing", "filtering", "member editing", which the owner saw and liked). The standard names, each
with what belongs there, live in a new `docs/architecture/method-categories.md` (with the marker's form and the
gate), drawn from what recurs across the tree (§4.3):

> initialization · accessing · testing · geometry · layout · drawing · event handling · drag and drop ·
> notifications · structure · lifecycle · menus · pins and dataflow · copying and serialization · printing ·
> private — and, on value classes, comparing · converting · arithmetic

"private" is for a helper with no topical home, not for every underscored name: the underscore already says
private, and a `_setXNoSettle` core sits with the `setX` it serves.

**The gate**: `buildSystem/check-method-categories.js`, a row of `buildSystem/gates.js`, with its rule registry
(`lib/gate-rules.js`), its advice rows (`lib/gate-advice.js`), its bite-proof (`check-method-categories-selftest.js`
through `lib/planted-src.js` `proveGate`, every rule planted and seen failing by its own line) and its line in
`lint-and-static-checks.md` §3 and §3b. `check-complexity-ratchets.js` is the model for its shape,
`check-stinks.js`'s inline baseline with a dated comment for its one number. It reads members by the REAL
meta-compiler's boundaries (as `check-coffee-syntax.js` loads it), never by `lib/coffee-method-header.js`'s spans,
which do not end at a member-column comment. Its rules:

| Rule | Class | Fails on |
|---|---|---|
| `MARKER_MISINDENTED` | B, zero | a line shaped like a marker that is not at exactly two spaces (it silently becomes method text) |
| `STASH_HOLDS_CODE` | B, zero | a line of code between two members (a marker written inside a body truncates the method; today five dead lines of `src/fizzytiles/LCLProgramRunner.coffee`, which U5 deletes after proving the compiled output identical without them) |
| `CATEGORY_NAME_MALFORMED` | B, zero | a `#:` line whose name is not lower-case words, or holds a word opening with `extends` |
| `EMPTY_CATEGORY` | B, zero | a marker with no method under it before the next marker or the class's end |
| `MARKED_CLASS_UNMARKED_METHOD` | B, zero | in a class that has a marker, an instance method above the first one |
| `UNMARKED_METHODS_ABOVE_BUDGET` | C, falls | the tree's instance methods with no category are more than the number recorded (4485 on 2026-11-26, before U6) |

A method is decided by the lexer (the member's first token is `->`, or a parameter list and then `->`), which is
right on all 4764 of the tree where a regex on the first line is wrong on five. Fields and statics are not counted.

**The comment rubric** (the umbrella's `.claude/comment-rubric.md`) gains `#:` in its list of machine-read markers
that no audit edits, counts or reflows, and one hard rule: an audit never moves a member across a marker.

- **As built in U5** (PREP §1 and §2; the present-tense reference is `docs/architecture/method-categories.md`, and the
  gate's lines in `lint-and-static-checks.md` §3, §3b, §5 and §6b):
  - **The form**: `Class::categoryMarkerRegex` `/^  #: (.*)$/` and the name rule `Class.isACategoryName`,
    `/^[a-z]+(?: [a-z]+)*$/` with no word OPENING with `extends` (none of `/(?:^| )extends/`; the fix pass's, below)
    — not this section's `/^  #: ([a-z][a-z ]*[a-z])$/`, which admits a
    double space (a second spelling of one category) and refuses a one-letter name. ONE definition: the parse owns it
    and the gate reads it off the loaded `Class`.
  - **The marker stands only BETWEEN members** (PREP §1.2): a `#:` line at the member column always ENDS the method
    above it (`topLevelCommentRegex`), so one typed inside a body cuts the method short; the blank lines around it are
    the house's layout, not a rule (no reader depends on them).
  - **The rules as built** (`buildSystem/check-method-categories.js`, row 35 of `gates.js`): `MARKER_MISPLACED`
    (B; this table's `MARKER_MISINDENTED` widened: a `#:` comment at any indent but two spaces, a well-formed one ABOVE
    the `class` line, which the parse reads as class-comment text, and one in a compiled file that holds no class);
    `CATEGORY_NAME_MALFORMED` (B; also no single space after `#:`); `STASH_HOLDS_CODE` (**class A**, not B: PREP §1.3 —
    code the meta-system never compiles is the product wrong; today zero, the five `LCLProgramRunner` lines deleted);
    `EMPTY_CATEGORY` (B, each marker judged); `MARKED_CLASS_UNMARKED_METHOD` (B); `UNMARKED_CLASSES_ABOVE_BUDGET` (C;
    this table's `UNMARKED_METHODS_ABOVE_BUDGET` re-unitised by L14). **The budget counts CLASSES, ONE NUMBER PER REPO**
    (PREP §1.1; `UNMARKED_CLASSES_BUDGET` `{fizzygum: 520, tests: 13}`, recorded 2026-11-28 at the gate's own count,
    "579 compiled files (566 classes), 4630 instance methods, 0 marker(s)"; `meta/Class.coffee` counted like every
    class) — not "4485 methods", which counted methods against L14 and was stale besides.
  - **What a method is**: the product's own `Widget.functionLiteralReading`, compiled from Widget's record (the
    lexer's tokens, as this section asks) — never the shared header matcher, which L19 fixed before U5 but which ends
    a span at no member-column comment (lint §6b). Members are placed on their lines by `placesOfMember`, lifted from
    `lib/call-sites.js` into `lib/meta-compiler.js` and shared by both (the same regex and test, moved).
  - **Exit 2** where it measures nothing (a reading gone, a parse keeping no categories, a member placed nowhere, the
    lines' category and the parse's disagreeing). Its bite-proof `check-method-categories-selftest.js` (55 cases after
    the fix pass): the control passing at its budget or under it (`-- UNDER` and its NOTE — the first build had
    demanded `-- OK`, so U6's first marked class would have failed every build: Review A's (6)), every rule planted and
    seen by its own lines (`#: extendsfoo` among them), the budget per repo, three INVALID runs, and a tree one under
    its budget passing; five advice rows in `lib/gate-advice.js`, the budget's naming what a split, a move between the
    repos and a rename each do to a count.
  - **U6 must compare SOURCE strings** (PREP §1.7): a marker written with a NEW blank line above it lengthens the
    source of the member above (a marker ends that body, its blank lines included) — 5148 member sources moved while
    the compiled output stayed identical — so U6's proof holds every member's source string as well as the compiled
    output, and markers go into the blank lines a class already has. **D1's recipe now gives 74 classes / 1714
    instance methods** (PREP §1.7; this plan's 64 / 1594: the inspector package grew in U1–U4), all holding an
    instance method, so U6 marking them all lowers the Fizzygum budget by 74.
  - **The prefix rule, from the docs pass**: the rule as first built refused the WORD `extends` only, while the boot
    scanner (`src/boot/dependencies-finding.coffee` `EXTENDS`, `\sextends\s*(\w+)`) also reads a word that only BEGINS
    with it: `  #: extendsfoo` passed `Class.isACategoryName` and the gate, and made an edge to `foo` (unreached: no
    marker in the tree). The fix pass made it the rule that no word may OPEN with `extends` (the scanner reads one
    line at a time, so no edge crosses a line's end), stated in both refusal messages, the advice row and the gate's
    header, and planted as `#: extendsfoo` in the gate's self-test.

### 5.11 The new subjects and their views (U7)

Each is a small VALUE of `meta-tools`, as `MemberRef` is: an inspector holds it, a copy and a save carry it, and it
answers by what it is, never by a type test. All answer `colloquialName` (how a header, a row and a trail level
name it) and `sameSubjectAs other` (two values made at two presses for one thing are one subject: what
`MemberRef.sameMemberAs` is today, renamed, so `InspectorWdgt.showsSubject` and an object list's "is it still
there" ask one question of every value).

| Subject | Fields | Its views (`InspectorWdgt._views` asks what it answers) |
|---|---|---|
| `PackagesRef` | none | "Packages": an object list of every part this artifact ships (`_packagesOfMySubject`), by name. Its header reads "Packages". It names no trail level |
| `PackageRef` | `name` | "Classes": an object list of the class prototypes whose source the vault tags with that part (`SourceVault.namesForPart`), by name (`_classesOfMySubject`) |
| a class's prototype (as today) | — | **"Categories"** first (an object list of `CategoryRef`s, `_categoriesOfMySubject`: "all", then `categories()` in order), **"Comment"**, then "Instances" where instances register, "Subclasses". Its "Members" view of today is what "all" opens |
| `CategoryRef` | `holder` (the class's prototype), `name` (none for "all") | a `MemberListWdgt` on `holder` showing that category's methods: `new MemberListWdgt holder, category: name` |
| `ClassCommentRef` | `holder` | answers `editsAsText`: a member editor on the class's comment (`shownText`, `save` through `setClassComment` and its record) |

- **The class's column**, the widest list (383 px in every prototype: its four toggles decide it). Pressing
  "Comment" shows the class's comment in the BODY (a choice of the `ClassCommentRef`, so the lists right of the
  class go, as after any choice in the class's column) and leaves the toggle of the list still shown lit; the
  unit's research settles how the chooser tells "a view of this column" from "a subject shown in the body" without
  a second mechanism (the prototype special-cased the title "Comment": `compare/probes/patches/round4.js`).
- **"all" is the first row and is not chosen as the list opens** (owner). A class with NO category lists "all"
  alone, and that one row is chosen as the list opens: a list of one needs no choice (decision D13).
- **A category's member list** lists the methods whose category, as their own class gives it, is that name; with
  Inherited on, the superclasses' methods of the same name's category too. Fields belong to no category: in a
  category's list the Fields toggle is ABSENT, under "all" the list is today's (decision D8).
  Add… in a category's list adds the member IN that category.
- **A package not loaded yet** (a lazy part on `index.html`, on a production tree) shows in the list; choosing it
  loads it first (`world.parts.whenAllLoaded [name]`, inline when it is loaded, as every door into a lazy part
  does) and the choice is made when it has arrived. `PartsRegistry` gains the one public answer the list needs (the
  parts this artifact ships, by name); the class-to-part answer is the vault's tag.
- **As built in U12**: a package's classes are its own ONE statement (`PackageRef.namesOfMyClasses`): the vault's for
  its part that the page defines as classes, and, while the part is not in, the classes the build's manifest names for
  it (`PartsRegistry.classNamesOfPart`, the manifest's one reader, which `_partOf` reads through too). The Classes list
  shows the ones defined; the browser's find searches them all, and walks to a lazy part's class once its part is in,
  through the tool's one wait for a part (`InspectorBrowserWdgt.whenPartsAreIn`), which a package's row goes through too
  (§6 U12).
- **A member's comment above its code** (§5.9) shows in every editor from this unit on.

### 5.12 The openers (U7)

- **"Inspect"** (every existing row, `Widget.spawnInspector`) opens the browser on the thing, as today.
- **"Code browser"**, a new row of the "Dev tools" menu (`MenusHelper.popUpDevToolsMenu`, beside "Inspect" and
  "Console", so it is on every widget's Dev menu and the desktop's) opens the browser on the packages. It is a
  third site where core reaches `meta-tools`, under the same two awaits and the same guard law as the other two
  (the part, then the reflective layer; the class named inside the `whenAllLoaded` callback:
  `buildSystem/check-part-edges.js` reads line by line). No desktop icon (decision D6).
- **As built in UR2** (the owner's ruling L32): the DESKTOP menu has a "Code browser" row of its own, right after
  "Inspect", in developer mode and only where the inspector's part ships (`world.parts.isAvailable "meta-tools"`: a
  `lean` build shows none), running the Dev tools row's own action (`menusHelper`, `openCodeBrowser`), so a production
  desktop, which ships no demos part to reach Dev tools through, reaches the code browser.
- **The opener on a member** (`spawnInspector subject, member: name`, the paint tools' "Edit code", a trail level
  that names a member opened separately): `InspectorBrowserWdgt.chooseMember name`. Where the first inspector's
  view lists members, as today. Where it lists a class's CATEGORIES, the member's own category is chosen first
  ("all" when it has none), then the member in the list that opens.
- **As built in U12**: the opener and the browser's find walk ONE path to a member (`_chooseMemberThrough`), which shows
  the step's first view where another stands in it (`InspectorWdgt.showMyFirstView`: a widget's Children, a class's
  Instances or Subclasses), presses no row its list has chosen that the next step follows
  (`InspectorBrowserWdgt.showsAfter`), and turns Inherited on only where the standing list shows the name with it on (a
  member another toggle hides is not chosen, and a bubble says so); on the fresh browser the opener opens nothing is
  chosen and its first view stands, so every level is pressed as before (§6 U12).

### 5.13 The default window (U2, decision D5)

`InspectorBrowserWdgt.defaultExtent()` states it once: **1000 × 808** — under the 312-px strip the body shows twelve
lines of code (the round-4 prototype's 808 was the least height for five rows a list at a taller strip; with the strip
the owner ruled, ten lines need only 765) — **clamped to the desktop's extent** when the desktop is smaller. The window
opens where it does today (at the hand, less 50 and 100 px) and `WorldWdgt.openFrameWith` keeps it within the
world. On a 1366 × 768 screen the window is 768 tall: ten lines.

- **As built in UR2** (the owner's rulings L27, L28, L29): the extent is asked BY SUBJECT
  (`InspectorBrowserWdgt.defaultExtent subject`), and THE CODE BROWSER — a browser whose first step is on the packages,
  one named predicate, `_isTheCodeBrowsersRoot` (what `_trailSteps` asks too) — differs from every other browser in
  three things:
  - **Its width** is what its four columns need (`_codePathWidth`): two lists of values at `inspectorValueListWidth`,
    a widget class's column at its chooser band's desired width, a member list under "all" at its toggles band's, three
    column dividers and the window's border across; 1139 on the SWCanvas harness, clamped to the desktop as before.
    Nothing is built to measure it: each band's toggles are the ones their builder's class says it shows
    (`InspectorWdgt.viewsOfAClass`, `MemberListWdgt.filterTogglesFor`, read by the builders too), each toggle as wide
    as its class says a toggle on that label is (`LabelledToggleWdgt.widthForLabel`, over the one text measure
    `StringWdgt.widthOfTextIn`), the band's items written by the one statement (`BandWdgt.toggleBandItems`) and summed
    by the one statement a band's own desired size asks (`BandWdgt.desiredWidthOf`). Every other browser stays 1000.
  - **Its title** names where a person stands: "Code browser" while the trail names no level, then "Code browser — "
    and the trail's LAST level ("Code browser — add"); the window re-titles whenever the browser's name differs from
    the one it last gave (`_retitleMyWindowWhenMyNameChangedNoSettle`, the last step of the sequence's note and of a
    step's rename, comparing NAMES: `_nameGiven`).
  - **Its strip** stands 362 tall as built: the bands, the rows panel's padding above and below, FIVE whole member rows
    (L13's 312 stays for every other browser); a dragged height still sticks. The default height stays 808, so its body
    shows fewer lines under the taller strip (293 px in a window 808 tall).

### 5.14 The verbs of categories and of classes (U8, U9)

- **Categories** (U8), through `CategoryRef` and the class's record (§5.9), each recorded and told once
  (`WorldWdgt.noteCodeChanged`): **add** (a prompt for a name: lower-case words, not one the class has; the
  category stands empty until a method is added in it), **rename** (the prompt; every method follows), **remove**
  (only an empty one). **A method moves to another category** by a row of the member row's menu, "Move to
  category", opening a menu of the class's categories (decision D14): the same right-click or hold that offers
  "Open in a new inspector", finger-sized rows, no drag needed.
- **Classes** (U9, decision D2), through one new step in `meta-tools` (`PackageRef.addClassNamed`, its other half
  `removeClass`) and one new record, pressed on the band of add and remove a package's Classes list and a class's
  Subclasses list end in, in every mode:
  - **add** in a package's class list (a class with no superclass named, in that package) and in a class's
    Subclasses list (a subclass of it, in its package, the part the vault tags its text with: none, and no Add, for a
    class the vault holds no text of): a prompt offering the first of NewClass1, NewClass2, … the rule takes, and the
    name refused, beside the hand, unless it is a class's name (a capital, then letters and digits: every reserved
    word opens lower-case) and is not taken (`SourceEditsRegistry.nameIsTaken`): nothing `window` answers, no class
    of the build's PARTITION — every part of it, shipped by this profile or not (`PartsRegistry.canEverProvideClass`,
    `isAClassOfAPartNotShipped`, reading the build data `window.FIZZYGUM_CLASSES_NOT_SHIPPED`: core's existence
    guards name such classes) — and no name the vault holds a text under. The rule is build data and the page
    alone, never what any code names, so a person writes `new Foo` into a method first and then adds Foo. The class
    made from its one-line text (`class X` / `class X extends K`) by the boot's own path (`Class.makeAtRunTime`);
    its text stored in the vault in its package's part, MARKED as made here; **one record**, `{scope: "class",
    className, defines: {source, part}}`, written before any edit of its members, held by `isARecord` to the one
    grammar (a file's text is untrusted: nothing else is ever compiled from it); after it nothing is chosen;
  - **a world's load** of such a file vets its definitions before the confirm (a class defined twice; a name taken
    otherwise, the page's own class made here excepted where its text AND package are the file's; a package this
    build lacks; a superclass that will not stand), and makes the ones the page lacks at its THIRD trip
    (`Deserializer.loadWhatItNeeds`, after the parts and the reflective layer), all or none, BEFORE the teardown,
    then re-enters (§4.4); a refusal there, or a later trip that fails, forgets what it made. A page that made
    classes and loads a world that does not define them FORGETS them at the return to boot, and the confirm says so
    ("forgets N classes made in this page");
  - **remove**, enabled only for a class made here that has no instance (where its instances register: a class with
    no superclass registers none, so its PRESS asks a save of the world instead, and refuses while one would write an
    object of it), no subclass, and that no other class's CURRENT code names (`Class.aClassWhoseCurrentCodeNames`:
    as an identifier, or as a string literal that is its name whole, read by the lexer — never a word of a longer
    string or a comment); disabled, its button's tooltip says why. It DESTROYS every tool on the class first —
    the desktop's, the bin's, the shelf's, a browser's columns from its first step on it — (§4.4's worst
    outcome), then forgets the global, the vault's entry, its app singleton and its records, in the one forget
    (`Class.forgetMadeAtRunTime`), and tells once; no confirm;
  - **duplicate and rename are ABSENT**: neither can be honoured yet (§4.4), and each is filed with what it needs (§11).
  - A class the build ships offers add only (remove is disabled there, with its reason as the button's tooltip).
- **As built in UR1** (the owner's rulings L23, L24, L25):
  - Every disabled verb of both lists says its reason in its tooltip's second paragraph and in a bubble at a press
    (§5.7, "As built in UR1"); a categories list's Remove of a category holding methods names how many
    ('"accessing" holds 1 method:\nonly an empty category\ncan be removed').
  - **A class made here lists no constructor row for the constructor the page generates** (L24): its prototype's own
    enumerable `constructor`, which no person wrote and no step lets a person edit, is no listed method
    (`Class.isAListedMethod`, `_myConstructorIsGenerated`: made here, `SourceVault.isMadeHere`, and its record holding
    no constructor source), and a member list shows a `constructor` row only where the prototype link holding it lists
    it (`MemberListWdgt._showsTheConstructorOf`), so the class and its instances show none, while every class the build
    ships, and a test's own `new Class`, keep theirs; a constructor whose source the record holds would show.
  - **The refusal says what takes the name** (L25): '"RectangleWdgt" is a\nclass already' where a CLASS takes it
    (`SourceEditsRegistry.isTakenByAClass`: a class the page has, a class of the build's partition, shipped or not, a
    name the vault holds a text under), '"Audio" is a name\nof the page already' for any other name `window` answers;
    `nameIsTaken` is `name of window or isTakenByAClass`. The make's own thrown words and a load's vetting words are
    unchanged. And a refusal's bubble — every MESSAGE pop-up (`titleKind: "message"`) — wears the rows' type, its words
    the pop-up's main text, no longer the header's small faint title (`FrameWdgt._popUpTitleType`); a message whose
    longest line would run past the desktop wraps at the desktop's width less the pop-up's chrome
    (`FrameBarWdgt.widthMyHuggingTextWrapsAt`), so it stands whole on any screen.

---

## 6. Work units

Each unit lands on its own: green on its own gauntlet, its pictures looked at and re-taken, its docs true, one commit
per repo. Each is cut so that ONE Opus agent can implement one of its checkpoints from a written brief. What a unit
makes redundant is deleted in that unit. A unit's tests are named here; its research names every existing test,
rig and doc it touches before any edit (§7 is the starting list).

| Unit | What lands | Needs | Days | Done |
|---|---|---|---|---|
| U0 | Orient: read, verify, ask the open decisions | — | 0.5 | |
| U1 | The set scrolls, and the tool is a browser (the body still beside); the widening and the trading deleted | — | 2–3 | ✓ 2026-11-26 |
| U2 | The body below, the where-you-are band, the default window, the class button | U1 | 2–3 | ✓ 2026-11-27 |
| U3 | Every list its own footer of drawn icon buttons, each verb absent, disabled or enabled by one rule | U2 | 1–1.5 | ✓ 2026-11-27 (U3.2 parked, then ruled: ✓ 2026-11-27, its own section below) |
| U4 | "Open in a new inspector": the menu row and Cmd-click | U2 | 1–1.5 | ✓ 2026-11-27 |
| U5 | The meta-object keeps comments and method categories; edits and snapshots keep them; the marker gate | — | 2 | ✓ 2026-11-28 |
| U6 | The first classes get their categories (comment-only edits, D1) | U5 | 1–2 | ✓ 2026-11-28 |
| U7 | The code browser: packages, classes, categories, a class's comment, comments above code, its opener | U2, U3, U5, U6 | 2–3 | ✓ 2026-11-28 |
| U8 | The verbs of categories; a method moved to a category | U7 | 1.5 | ✓ 2026-11-29 |
| U9 | The verbs of classes: add, and remove of a class made at run time (D2) | U7 | 2–3 | ✓ 2026-11-29 |
| UR1 | The owner's rulings on the class verbs: the smoke and lifetime rules, a greyed press says why, the generated constructor hidden, the refusal's words, the tooltip (L21–L26) | U9 | 1–1.5 | ✓ 2026-11-29 (one landing) |
| UR2 | The owner's rulings on the code browser: its width, its title, its lists' height, the categories-list check, the desktop opener (L27–L32) | UR1 | 1–1.5 | ✓ 2026-11-29 (one landing) |
| UR3 | The owner's general rulings: submenus beside their row, prompts with their default selected (L33, L34) | UR2 | 1–2 | ✓ 2026-11-29 (one landing) |
| U10 | Finding by name: candidates on a review page, parked for the owner (D7) | U7 | 0.5 | PARKED 2026-11-29 (by design) |
| U11 | Close: docs, BACKLOG, the churn set, the review page | all CLOSED or PARKED | 0.5 | ✓ 2026-11-29 (with UR1–UR3) |
| U12 | Finding by name: the "Find…" prompt, prefix matching, Enter on one-line prompts (L36) | U10 PARKED → ruled | 1–1.5 | ✓ 2026-11-30 |

U5 and U6 touch no file the shell units touch (`src/meta/`, `src/serialization/`, `buildSystem/`, comment lines),
so their RESEARCH may run beside U1 to U4's; their edits take their turn like any unit's.

### U0. Orient (0.5 day)

§0.5 steps 1 to 4. Verify §1 against the tree (the plan was read at `6c1f379e` / `701606ae9`). Re-run nothing of §4
unless a fact of §1 has moved.

### U1. The set scrolls, and the tool is a browser (2–3 days)

**Goal.** §5.3 and §5.4 with `bodyPlace` at `"beside"` as the built default for this unit only: the tool looks as it
does today in its default window on a widget with a member chosen (a list at its natural width, the editor taking
the rest), and differs exactly where it should: a drill that does not fit SCROLLS the set to its new column and
the window keeps its size; a divider sizes the column on its left; in a document, a panel or a dock the tool
behaves as it does on the desktop.

**Checkpoints** (each one agent brief; `fg build` between; the suite is red between U1.1 and U1.5 by design).
1. **U1.1 The browser owns the sequence.** `InspectorBrowserWdgt` built around today's row with no viewport yet:
   the rule of choice moves to it (`showChoice`, `showNextTo`, `_showNextToNoSettle`, `chooseMember`,
   `colloquialName`, `defaultExtent`, the window's re-title), the two climbs of §5.4. `Widget.spawnInspector` and
   `InspectorBrowserWdgt.showChoice`'s "window of its own" open the browser. Every `InspectorRowWdgt.showChoice`
   caller (`InspectorWdgt.showViewNamed` and `chooseMyClass`, `MemberListWdgt`, `ObjectListWdgt`) asks the browser.
2. **U1.2 The row is a plane.** `InspectorRowViewportWdgt`; the five declarations and `_wantedExtent`; the column's
   width field; the row no longer a `ClippingWdgt`; the body under the inspectors still painted once. Probe first
   (the agent writes it, you run it): a window dragged by its corner through 400 widths and heights, zero
   `RECALC_NONCONVERGENCE`, zero re-visits, the row's box equal to its measure at every step.
3. **U1.3 The deletions**: everything §5.3 lists, with its comments and readers, in both repos.
4. **U1.4 The column divider and the two hazards**: `InspectorColumnDividerWdgt`, the ONE seam the split button
   shares, the kept press, the plane that holds no loose content. Probes: a drag of the divider and of the tab, in
   the middle and with the set at its far end, mouse and finger, the left column's width moving by exactly the
   travel and the set's offset not at all; a mouse drag on a header moving the window.
5. **U1.5 Scrolling, rest points, the reveal**: the wheel's one column a notch and its pass outward at the end, the
   stroke's rest at its end event, `revealColumn` after a choice, the clamp after a removal.
6. **U1.6 The toolkit and the tests.** `src/macros/MacroToolkit.coffee`'s inspector block: `memberEditorFedBy` and
   `topMemberList` ask the browser's sequence (`browser.inspectors()`), never a parent chain; a verb that brings a
   column into view the way a person does (a sideways notch, a swipe) where a test must press something scrolled
   out. Every `new InspectorRowWdgt` in a test or rig becomes `new InspectorBrowserWdgt`; every
   `row.inspectors()` asks the browser.
7. **U1.7 The rigs** of §7.3, one by one, what each judges unchanged.

**Tests.** New, each with one plant per rule, both pointers:
- `macroInspectorColumnsScrollAndStopOnAColumn`: a drill past the window's width leaves the window's extent as it
  was and the new column whole in view; a sideways notch moves exactly one column; at the end it passes to the pane
  outside; a removal scrolls back. It REPLACES `macroInspectorDrillWidensItsWindow`, which is deleted.
- `macroInspectorDividerSizesOneColumn`: the divider and its tab, in the middle and at the far end, mouse and
  finger: the left column by exactly the travel, floored at its least width, the set not scrolling under the drag.
  `macroInspectorSplitMovesByDividerAndByButton` is ported into it or beside it (its research decides which of its
  assertions still state a truth).
- `macroInspectorSidewaysDragScrollsTheSet` (named in this plan first `…SetScrollsByDragOnlyByFinger`; renamed in U1,
  since a mouse's sideways drag on a list row scrolls the set too): a finger's sideways drag on a list row scrolls the
  set and chooses nothing, its vertical drag scrolls the list, its tap chooses; a mouse's drag on a column's header
  moves the window and lifts no column.
- `macroInspectorBehavesTheSameInEveryHolder`: the same drill in a window on the desktop, in a document and with no
  window: no window resized, no column narrowed below its natural width.

**Predicted failing set** (written into `u1/PREP.md` before the suite, test by test): the tests about the widening,
the trading and the divider (RESEARCH Q6 counted 11), the tests with a picture of more than two columns or of a
widened window (3), the ports of U1.6. **Every other inspector picture is predicted UNCHANGED**: the default window
looks as it does today. A changed picture outside the named set is a finding about the measure, never churn.

**Stop conditions.** `RECALC_NONCONVERGENCE`, a re-visit (`fg revisits`), or a wobble in U1.2's probe that two fix
shapes do not remove: PARK, the patches kept (§8 R1). A second reader of a splitter's press that the kept press
would starve: PARK U1.4's general home and keep the press in the column divider and its tab only.

**Docs.** `viewports-and-planes.md` (the family gains a member; the contract's fifth declaration gains a second
user), `layout.md` where it describes the row, `src/macros/CLAUDE.md` and `MACRO-PATTERNS.md` (the locators),
`build-and-packaging.md` §2 and `parts.json`'s note for `meta-tools` (the opener's class), the three CLAUDE.md files
where they name the row as the tool.

**Landed 2026-11-26** (inspector-browser loop; one commit per repo, this unit's). **Built**: `InspectorBrowserWdgt` (a
`ClippingWdgt`, the tool: the sequence, the rule of choice, the two climbs, `@openInAWindowOn`, the body painted once,
the re-title); `InspectorRowViewportWdgt` (the set's role-named viewport: content-sizing, no loose content, no drops,
no glide, hidden from the hierarchy menu, no look of its own; rest points, the wheel's one-rest-point notch through the
base's one seam `ViewportWdgt._wheelTravelX`, the rest at a SCROLLING stroke's end, the scroll bar's write resting,
`revealColumn`); `InspectorRowWdgt` as the set (no subject, `columns()`, the measure, `implementsDeferredLayout`,
`columnLefts`, `takesMySlack`, `_placedByMyHolder` so a column's "Resize/move…" goes past it to the window);
`InspectorColumnDividerWdgt` (a kind of the splitter; the seam `dragPlane` / `columnDragAnchorAt` /
`columnWidthDraggedTo` both handlers ask); the column's `statedWidth`; the kept press in
`LayoutChromeWdgt.pressBegan`; the toolkit's column verbs (`bringColumnIntoView_InputEvents_Macro`,
`wheelSetTowardColumn_InputEvents`, `assertColumnInView`). **Deleted**: everything §5.3 lists, the split button's
trading drag, `dressAsAViewsList`'s widths; `macroInspectorDrillWidensItsWindow` (successor
`macroInspectorColumnsScrollAndStopOnAColumn`); `macroInspectorSplitMovesByDividerAndByButton` (rewritten as
`macroInspectorDividerSizesOneColumn`). **Ruled in the loop** (PREP §2): the field `statedWidth`; R1, a column's natural
width is its cells' (a gutted or switched column falls to its bands' width); no `bodyPlace` field yet; the row's
`columns()` and the browser's `inspectors()` two names; the browser paints the body once; the divider a kind of the
splitter (the halo's type test); the reveal asked by `showChoice` (thin wraps); the test renamed
`macroInspectorSidewaysDragScrollsTheSet` (a mouse's sideways drag on a row scrolls the set too). **Evidence**: a plane
probe (865 window sizes and choices: the set's box always its measure, every column where `columnLefts` says, 0
re-visits, 0 errors); a divider probe and a scroll probe by real mouse and finger; a fixes probe with a control per fix;
four new tests passing at their first run with every expected value derived from the code, 40 plants each seen failing
its own line under its own pointer on the final build, followers clean; every rig green; the dpr-1 and finger suites
failing exactly the predicted pictures; two independent reviews, every (A) finding fixed or ruled. **Ratchets moved**:
`check-complexity-ratchets.js` re-keys `StackElementsSizeAdjustingWdgt#_maxDimsPuttingMyLeadingEdgeAt` (score 18
unchanged: the query lost its one outside caller and became private); `Fizzygum-tests/CLAUDE.md`'s byte ceiling 66361
→ 66368 (the menu sweep's roots renamed to what is true). **Filed**: three BACKLOG items (the set resting off a column
edge after its edges move; a trackpad swipe a column per event; a double-click on a member in the set's rightmost
column, for U2 to close).

### U2. The body below, the where-you-are band, the default window, the class button (2–3 days)

**Goal.** §5.4's `"below"` as the browser's default, §5.5, §5.6, and decision D5's default window. After this unit
the object flows look as round 4 pictured them.

**Checkpoints.**
1. **U2.1 The body's place**: the browser's vertical stack with its divider and the place; `_placeNoSettle`; the
   empty body; `inspectors()` across both places; the reload of a member chosen again proved to keep its undo step
   (the body is no longer the row's next inspector); the finger's tab on the divider (D16: the body's inspector
   asks the browser which splitter stands before it, and the split button's look and drag turn a quarter). Probes:
   the divider dragged from 312 px to its two ends by mouse, and by a finger on its tab, the rows and lines counted
   against §5.4's numbers; a window resized through 400 heights with no wobble.
2. **U2.2 The trail** (§5.5), rebuilt inside each choice's settle; its level wording (D9).
3. **U2.3 The class button** and the deletion of `ChipWdgt` with its theme roles.
4. **U2.4 The default window** (D5) and where it opens.
5. **U2.5 The toolkit, the tests, the rigs** again where the body's place moves what they read.

**Tests.** New:
- `macroInspectorBodyStandsBelowItsLists`: a member chosen shows below at the window's full width; chosen again it
  is reloaded and one undo brings the typing back; before any choice the place shows "(nothing chosen)"; the divider
  moves the split by exactly its travel, by mouse and by finger.
- `macroInspectorBodyBesideIsTheSetsLastColumn`: a browser built with `bodyPlace: "beside"` keeps the body as the
  set's last column and scrolls to it. This is the test that keeps the setting from being baked in.
- `macroInspectorTrailNamesAndRevealsEachLevel`: the levels' names and wording on the object flows of round 4
  (a widget, its class, an instance, a subclass, a child), a press revealing the column scrolled out.
- `macroInspectorOpensInsideTheDesktop`: on a tablet's and a phone's extent (a test's own `testScreenExtent`) the
  window opens within the desktop at the clamped extent. As built: TWO tests, `macroInspectorOpensInsideATabletDesktop`
  and `macroInspectorOpensInsideAPhoneDesktop` (a test declares one `testScreenExtent`).

**Predicted failing set**: EVERY test whose pictures show an inspector (§7.1's list, re-derived by
`node scripts/derive-inspector-churn-set.js --check` and by §4.5's run), every shot of each; the assertion-only
tests that read the editor through a locator pass once ported.

**Pictures for the owner before the gauntlet**: the seven object flows of round 4 and the default window, at a
desk, a tablet and a phone extent, on the review page beside round 4's own pictures.

**Docs.** `visual-design-system.md` §4.3 (the chip is gone; the trail band; the chevron's metrics),
`src/macros/CLAUDE.md` (the tool's shape, the default extent), the three CLAUDE.md files.

**Landed 2026-11-27** (inspector-browser loop; one commit per repo, this unit's). **Built**: the browser's division
stack [trail · the set's viewport · divider · body] with `bodyPlace` "below" (the default) or "beside"; the body derived
from the children, the EMPTY body an inspector on `undefined` ("(nothing chosen)", no step); `_reconcileMyStructureNoSettle`
and `_reactToChildRemoved` rebuilding the body, its divider, its tab and the trail; `InspectorDividerWdgt` (U1's column
divider by axis: a drag STATES the cell before it, a column's width or the strip's height; the seam `dragPlane` /
`dragAnchorAt` / `sizeDraggedTo`; in regime 1 a drag states nothing); the strip's stated height and DERIVED least (the
tallest least of the set's columns); the turned tab (`SplitGripWdgt` by axis, `BandWdgt.crossAlignInABand`); the reveal
of what a choice shows (`revealLastColumn` deleted; the reveal settles itself); the held scroll (L11, kept by a choice
that changes no column, honoured at the width it was written at, released by the next scroll, a stroke where it rests);
the trail (§5.5 as built); the walk keeping its view through the toggle path; `classButton` (`ChipWdgt` deleted with
its twelve roles); `defaultExtent` clamped to the desktop (D5); the toolkit's Point delta and list-scroll lead.
**Ruled in the loop** (PREP §2 and the LEDGER): the divider states, never trades (§5.4 corrected); the strip's least
derived; the anchor `min(desired, most)`; the empty body's subject `undefined`; one question `editsAsText`; the
derived wording; a walk switching after the choice (no constructor option); a level's name never throws; the trail
rebuilt only when out of place; two Opens tests. **Evidence**: probes on real mouse and finger input (the divider and
tab to both ends, 400 heights against the engine re-derived for every cell, picks, copies and a snapshot, U1's probes
on a beside browser, the double-click cases with controls, the default window at three desktops, the trail on every
object flow, a stroke keeping the hold); five new tests, ~35 ported; 36 plants each seen failing its own line under
both pointers; followers clean; every rig green; the dpr-1 mouse and finger suites failing exactly the predicted 26
pictures; two independent reviews, every (A) finding fixed. **Found on the way**: the gauntlet's tier-naming leg missed
one picture of the new body test; a virtual clock reproduced it exactly: `ListWdgt._applyExtent` moved a growing list's
rows inside its pinned plane by whichever extent a frame applied (a render the cadence chose) — deleted, with a
cadence-free regression line; a ported test's 2200 characters typed unwrapped crashed a back buffer at dpr 2 (soft
wrap now on first; the product's limit filed). **Ratchets moved**: `PROMPTS_DRIVEN_FLOOR` 87 → 99 (the
menu sweep's new roots); `METHOD_CEILINGS.Widget` 396 → 395 (lowered: a mover gone with its one caller); `Fizzygum-tests/CLAUDE.md`'s byte ceiling 66368 → 66319 (lowered). **Filed**: a trail longer
than its browser squeezes; a class reached by its `constructor` row is named "Function"; beside keeps U1's
double-click miss.

### U3. Every list its own footer of drawn icon buttons (1–1.5 days)

**Goal.** §5.7 for the lists that exist: methods and fields, children, instances; subclasses stays without a band
until U9 gives classes their verbs.

**Checkpoints.** U3.1 `ListVerbsBandWdgt`, the two placeholder marks, `verbsOffered` / `verbApplies` on
`MemberListWdgt` (its rule unchanged) with the text buttons deleted. U3.2 `ObjectListWdgt`'s band for children and
instances, their two verbs through the widget's own, the list read again afterwards. U3.3 the tests and the rigs
(`menu-click-sweep-headless.js` drives the member list's buttons by name and presses their prompts' OK: its fixture
section and `PROMPTS_DRIVEN_FLOOR` follow, what it judges unchanged).

**Tests.** New: `macroInspectorListFootersOfferOnlyTheirVerbs` (per kind of list: which buttons exist; disabled with
nothing chosen, on `constructor`, on an inherited member; a value's list with no band; duplicate and remove of a
child and of an instance; remove disabled for a window's content), under both pointers (a finger's 44 px).
Ported: every test that presses "Add…", "Duplicate…", "Rename…" or "Remove" by its label
(`macroAddEditSaveRenameRemoveProperty`, `macroInspectorDuplicateCopiesAMember` and the others the research names)
presses the button by its verb through one toolkit verb.

**Predicted failing set**: every picture showing a member list's footer or an object list (all of U2's set that
shows a list), plus the ports.

**Docs.** `visual-design-system.md` §4.3 (the footer of icon buttons; absent versus disabled), the icon inventory
if one lists drawn marks.

**Landed 2026-11-27** (inspector-browser loop; one commit per repo, this unit's: U3.1 and U3.3; U3.2 PARKED). **Built**:
`ListVerbsBandWdgt` (a kind of `BandWdgt`, `src/meta-tools`: built from its view's `verbsOffered()`, one button per verb
offered in the ONE order add, duplicate, rename, remove, at the footer band's metrics, its rule along its top, no field
of its own; `reflectVerbs` sets each button enabled from the view's `verbApplies(verb)`; `verbs()` and `buttonFor(verb)`
answer the toolkit and the sweep, so neither reads the band's pieces); the mark-faced `SimpleButtonWdgt` (`_faceIsAMark`:
44 × 36, `max(minimumTargetSize, buttonHeight)` by `buttonHeight` as every button is held to 44 across, the mark's square
centred, inked as a text face); `MenuRowIndicatorWdgt`'s third holder, the button; three placeholder marks
(`TwoSheetsIconAppearance`, `TextCursorIconAppearance`, `BinOutlineIconAppearance`) beside the reused plus, at the new
metric `inspectorVerbMarkSize` (16); `MemberListWdgt.verbsOffered` (a table: none unless `MemberRef.canEdit`, its rule
unchanged), `verbApplies`, `verbsBand`, and `MemberListWdgt.noteMembersMayHaveChanged`, which the tail every member step
ends in (`_notifyOfEdit`) calls, so every member list on the holder follows a step made through any of them, a Save
included; the toolkit's locator `listVerbButtonOf`, its reader `listVerbsOf` (the band's `verbs()`), and the verbs
`clickListVerb_InputEvents_Macro` and `answerListVerbPrompt_InputEvents_Macro (listView, verb, typed, options = {})`
(`options.replacing`; one of each: the three test-local prompt answerers replaced), with their two aim-census rows.
**Deleted**: the four text buttons, their fields (`addPropertyButton` and its three twins), `footerBand`,
`_buildAndConnectEditRow`, `_reflectMemberSelection`. **Ruled in the loop** (PREP §2 and the LEDGER): §5.7 as built (the
member lists only, the object lists' band PARKED as U3.2 and asked; 44 × 36 buttons, the house's rule for every button,
where PREP had said 36 × 36; the words as tooltips, the view's; ONE seat for what a member step changes, the steps' tail,
where CP1 had the Save tell the lists itself; the marks named by picture, the rename mark no pencil; the verbs a table,
never a list literal of names); the menu sweep finds the band's buttons by verb (`buttonFor`) and judges their tooltip
words, its rule `BUTTON_FACE_MISSING` renamed `BUTTON_WORDS_MISSING` (a verb button's words are its tooltip, the bin's its
face), and drives the same six prompts (`PROMPTS_DRIVEN_FLOOR` 99 unchanged); its self-test's UNBUILT plant builds a
fifth band button through the product's own table, its EMPTIED plant strips "…" from the tooltips; the serialization rig
reads `verbsBand` and `verbApplies("rename")`. **Tests**: new `macroInspectorListFootersOfferOnlyTheirVerbs` (both
pointers, its own two classes deleted in its `finally`; 18 assertions and 15 plants across it and the three tests that
would have passed vacuously as CP2 built it; the fix pass made its add line tell add from duplicate and rename, added a
line of two member lists on one holder, and planted the press lines no plant had bitten and the one seat); 35 tests
ported (presses by verb, enabled states through the locator, the three vacuous reads now reading the band both ways it
can stand, every width re-derived from 365 / 364 / 286 / 285 / 246, five windows restated where the set no longer
overflowed, four gestures re-lengthened, §5.7). **Evidence**: a footer probe on real mouse and finger input
(`u3/cp1/probe-footer.js`, VERDICT OK: the band's order, sizes, actions, tooltips and measured ink, the states at every
seat with a control for the Save seat, real presses opening the same prompts, no band on a Point's list or on a
Children, Instances or Subclasses list, the widths 365, 246 and 286 as predicted); the marks' geometry at 16, 32, 24 and
13 px (`u3/cp1/marks-ascii.js`: every rect integral, inside its square, no pixel painted twice); the footer looked at, at
dpr 1 and 2; the new test passing under both pointers. Then, on CP1–CP3's build (before the reviews' fix pass): the dpr-1
presuite (paint audit and fracplane rider PASS) and the finger suite each failing exactly PREP §4's predicted set, 25
picture tests (U2's 26 less CutListSaysSo, matched by name), the finger run with one ASSERTION more, ColumnsScroll's AIM
MISSED (traced, `u3/cs-finger/trace-swipes.js`: its wheel 300 → 200, §5.7), both pointers' assertions passing after;
followers clean under both pointers (no `WORLD_INVENTORY_` line); the menu sweep OK (8192 items, 126 prompt OKs, U2's
count, 20 of 20 contributors) and its self-test 24 of 24 rules planted; the serialization rig OK (198 expectations) and
its self-test 7 of 7; 104 + 18 plant runs (`u3/plants/`, `u3/plants-ported/RESULTS.txt`), no rule unbitten once the
stale ones were ported: the 15 new plants first on their headers' lines under both pointers; the 74 U1 and U2 plants of
the re-numbered tests (mouse), 59 on the same line as in their units, 7 on the same line reworded or re-numbered,
ColumnsScroll's notch plant tripping the toolkit's aim check first, its latch plant failing no line under the mouse as
in U1 (its rule is the finger's), and SIX found STALE since U2 (`PLANT_NOT_APPLIED`: they hooked
`InspectorColumnDividerWdgt.columnWidthDraggedTo` and `revealLastColumn`, which U2 reworked and deleted without
re-running them, a hole in U2's evidence) — five ported (`u3/plants-ported/`, DividerSizes', each failing first on its
own line under both pointers), the sixth (ColumnsScroll's removal leaving the offset past the end) not ported, its rule
REVERSED by U2's ruling (a removal holds the scroll) and U2's own plants covering the hold and its release; and
ColumnsScroll's 8 U1 plants re-run under the finger once its wheel changed, each as in U1, its stroke plant now on its
own line. The difference page (`fg diffpage`, the 25 tests at dpr 1 and 2: 50 changed groups, 114 changed shots,
0 unchanged, 0 INVALID), every shot looked at on contact sheets (`u3/look1`, `u3/look2`): the four text buttons become
the four icon buttons, the list 7 px narrower, the windows the ported tests state; ONE state change, correct
(NakedInspector's two shots after its Save: duplicate, rename and remove enabled where the reference kept them disabled,
the Save seat); every dpr-2 change region exactly twice its dpr-1 one (57 of 57); no paint error. **Reviews**: two,
independent and read-only. Review A (the source) found nothing bent for a number, and: the verbs missing a step made
through ANOTHER list on the same holder, with comments claiming every seat (→ the ONE seat at the steps' tail, the
comments saying what is seen and what is not); `listVerbsOf` reading the band's pieces' order (→ `verbs()`); the text
cursor's geometry overlapping below about 14 device px, in the button's shrink branch only (→ made to hold, CP4a); the
button's header claiming its row meets the 44 rule (→ the 44 × 36 button); `answerListVerbPrompt`'s bare boolean
(→ `options.replacing`, every caller ported); a tooltip appearing after a finger's tap, and a band a dev-mode Destroy
destroyed kept by its list (→ BACKLOG); `popUpIdWhenHoldScheduled` never cleared (unreached) and
`_selectedMemberCanBeRenamedOrRemoved` naming two of the three verbs it gates (→ LEDGER lines). Review B (the tests,
plants, rigs and docs) found: the new test's add line unable to tell add from duplicate or rename, and three press lines
no plant had bitten (→ the line made to tell them, a plant each); ColumnsScroll's finger plants not run after its wheel
changed (→ run, above); BodyStands still wheeling 300 over a class column (→ 200); MACRO-PATTERNS' 300 and its notch
plant, ColumnsScroll's provenance, EditTellsOnce's scenario, this plan's silence on the changed gestures (→ made true);
the claims that the 44 rule is met (→ the 44 × 36 button); the serialization rig's comment and two stories naming the
old footer's add button as the band's (→ made true); the sweep's renamed rule's verb branch never planted, and the
verbs' ORDER in EditsAClassPrototypeAsAClass's and OnNonWidgetIsReadOnly's positive lines unplanted (→ a plant each).
**After the fix pass**: the footer probe VERDICT OK again (44 × 36, the band's least 224 and desired 225, and a new
flow: two browsers on one rectangle, a stubbed-seat control, then one list's real Remove and Add… followed at once by
the other's buttons and ink, both pointers); `marks-ascii.js` over 8..48 px, every claim of every mark's header holding
at all 41 sizes (the text cursor 25 of 41 before its fix, pixel-identical after at 16, 32 and 48); the new test (19
assertions) passing under both pointers; the presuite and the finger suite each failing exactly the same 25 picture
tests, with no assertion failure; followers clean; the menu sweep OK (126 prompt OKs) and its self-test 44 cases, 24
of 24 rules, the verb branch planted; the serialization rig and its self-test OK; 63 plant runs, every one applied and
none passing — each of the 22 plants of this unit failing first on the line its header names under both pointers,
BodyStands' U2 plants under the finger failing as in U2. The difference page again (the same 50 groups, 114 shots),
looked at: between the two rounds every render changed only inside the band's 36 px row (the buttons 44 wide), every
dpr-2 region twice its dpr-1 one. Recaptured by name, mouse then finger, dpr 1 and 2: exactly the 25 tests, each run COMPLETE (the full
suite green); `fg gauntlet` OK, 20 legs, clean; `fg homepage` OK. **Ratchets moved**: the tests' CLAUDE.md byte ceiling
66319 → 66313 (lowered).

### U3.2. The Children list's verbs; no empty strip over a member (the owner's rulings L15, L16)

**Goal.** L15 and L16 (§0.4), as a unit of its own after U4, with its own gauntlet and commit, before U5's
implementation: a Children list offers Duplicate (the copy beside the original, in the same parent) and Remove (the
widget menu's Delete, into the bin) where the widget menu offers them, in developer mode, and an Instances list offers
no verb (§5.7, "As built in U3.2"); a browser whose set holds no column hides its strip of lists (§5.4, "As built in
U3.2").

**Landed 2026-11-27** (inspector-browser loop; one commit per repo, this unit's: CP1 the product and its probe, CP2 the
tests, the sweep's root and the plants). **Built**: `ObjectListWdgt`'s verbs — `verbsOffered` (a table: a Children list in
developer mode offers `duplicate` "Duplicate" and `remove` "Remove", any other list none), `verbApplies` (on the child
its chosen row stands for, `_chosenObject`: the menu's shared guard, then each verb's own), `verbsBand` and ONE rule
for it, `_reconcileMyVerbsBandNoSettle` (the list's last cell exactly while it offers a verb; `_indexOfMyVerbsBand` keeps
a re-read list and a cut-notice band before it), `_devModeChangedNoSettle`, the two actions `duplicateChosenChild` and
`removeChosenChild` (each only while its verb applies, through the widget's own verb, then the list read again in one
settle and the old choice's column gone), and the seats in `chooseRow` and `_reloadNoSettle`; on `Widget`, the menu's
guards as statements both ask — `_widgetToAskMenuTo` (out of `buildContextMenu`), `developerMenuReachesMe`,
`windowClosedInMyPlace` (the content-to-frame redirect of `_closeNoSettle`, `_moveToTrashNoSettle` and
`_wouldTrashSeverAnything`, three inline copies made one) — and Duplicate's own question and act, `copyPlaceBesideMe`,
`duplicateBesideMe` and `_standCopyFreeIn` (the free copy's one treatment, which `duplicateMenuAction` now stands on);
`BinOpenerWdgt.refusesDuplication` (public: the list asks it from outside); `WorldWdgt.toggleDevMode` telling every widget
that answers `_devModeChangedNoSettle`, in one settle; `InspectorBrowserWdgt._reconcileMyStripNoSettle` (L16, from the
sequence's one seat; the divider's rule moved into it out of `_reconcileMyStructureNoSettle`, which builds the empty
body and tells that seat); the comments of
`InspectorRowViewportWdgt.getMinDim` and `ListVerbsBandWdgt` (a Children list's verbs are the mode's too; `reflectVerbs`
names both views' `verbApplies`); the toolkit's `bringListItemInView` comment made true (where a row comes to rest
depends on the row AND the list); the menu sweep's root `ObjectListWdgt[a children list in developer mode]` (a panel
holding two rectangles, so both verbs act: every button of the band pressed, its words judged for sentence case, ASCII
"..." and "…", a missing one `BUTTON_WORDS_MISSING`) and its self-test's UNBUILT plant seen on that band's duplicate
button by a line of its own. **Deleted**: `_dropStrayDividersNoSettle` (folded into the strip's rule); the three inline
redirects and `buildContextMenu`'s inline take-over search (each now one statement); the name `_refusesDuplication`.
**Ruled in the loop** (the LEDGER): L15's "where the widget menu offers them" read as the menu's own guards, ONE
statement each; what both verbs share is `developerMenuReachesMe` alone, each verb's own guard asked beside it (Review A's
Q1: CP1's single predicate answered both, Duplicate's half borrowed from the close redirect); THE DUPLICATE RULE, within
L15's words "beside the original, in the same parent", after Review A — (a) a division or active stack element: the NEXT
place, through the house's `addAsSiblingAfterMe` in a settle, by the copy's own copy of the spec; (b) a parent placing
its children freely (`childrenCanLockToMe`: the desktop, a panel): the widget menu's own copy treatment in that parent,
one statement with `duplicateMenuAction` (on top, unlocked, +10, +10, re-recorded); (c) anywhere else NOT offered;
Remove is `close` exactly; no "…" on either word; the mode followed by a broadcast at the switch only (a write of the flag
itself tells no one); L16 as a collapse of the set's viewport (still the browser's child, its stated height kept), the
divider destroyed and rebuilt, a viewport a person took out theirs; the new test's free parent a PANEL (a free child of a
plain rectangle offers no Duplicate now); the toolkit change the investigation offered (always end a bring with the
centring wheel) NOT taken — it amends a prior ruling and nothing needs it. **Reviews**: Review A (the source, read-only)
found the budgets honest (exactly the members named; the U-query's lowering strict, the rename and the divider rule's
move on their merits), the one bent shape above, and: **A1** (high) Duplicate on a frame inside a frame — a docked band
(the Sheets Maker's toolbar), a nested window — went through `FrameWdgt._addNoSettle`, which takes an add as its new
CONTENT, orphaning the host's content with no bin and no undo (→ the Duplicate rule: a frame's slot is neither a stack
cell nor a free surface, so no place; the probe's docked-band and nested-window flows, the test's docked-band line);
**A2** the desktop clock's copy stood exactly on the clock, its corner-anchoring spec cloned with it (→ a free copy is added
with no spec of its own, 10 px right and down; the probe's clock flow); **A3** a scroll bar's copy went into the scrolled
contents, since `ViewportWdgt.add` sends an add into its plane (→ no place among a viewport's bars and plane; the probe's
scroll-panel flow); **A4** comments untrue (→ made true); **A8** the free copy inserted at z + 1, under the windows
overlapping its original, its lock to its panel kept (→ the menu's own treatment, `_standCopyFreeIn`: on top, unlocked,
re-recorded; the test's on-top line); **A9** Remove's shelf case unsaid (→ said: the bin, or the shelf when a shortcut or a
wire points at the child); **A5** (a verb's re-read runs a person's throwing `colloquialName` with the list already
destroyed), **A6** (a band taken out outlives its view, U3's shape) and **A7** (a widget file loaded in the other mode keeps
a stale band), each low → BACKLOG at close. Checked clean: every menu guard, the other placements, the broadcast, the
lazy-part law, L16 whole.
Review B (the tests, the plants, the rigs, read-only) found every line right, able to fail and clean, the 34 plant runs each on its line, the sweep's new root leaving every existing root's counts as they were, and the failing set wholly explained — and gaps of COVERAGE: **B-A1** (medium) `developerMenuReachesMe` decided no line (a plant making it always true left everything green; it is what keeps Remove off a scroll panel's plane, whose close would bin the pane's contents) (→ a line where it alone refuses both verbs: a scroll panel's plane and a transform island's content); **B-A2** the clock's free copy, a viewport's bars, a nested window, a content stack's next place, the bin's opener and a plain parent's child held by the probe alone (→ a line each, the clock LOCKED with its corner knob armed so the free treatment is what the line reads); **B-A3** L16's last column taken out untested (→ a line, by a real "Pick up"); B-A4 and B-A5 two nits (→ fixed); B a retired plant still in the glob (→ moved to `superseded/`). Each new line has its plant.
**Tests**: new `macroInspectorChildrenListDuplicatesAndRemoves` (assertion-only, both pointers, no `pointerKinds`, 20
assertions, every expected value derived from the code before any run): the band (duplicate then remove, their words,
the list's last cell), nothing chosen, a plain child, Duplicate in a panel (one copy, its last child, free, 10, 10 from
the original) and in a division row (the next place, three cells of 120: 30 + (360 − 3 × 30) × 300 / 900), Remove into the
bin, the list read again each time, the desktop's Switch to user mode and Switch to dev mode by real input (the band
gone, then back), an Instances list with no band, a window's parts (both disabled) and its docked band (Remove alone), and
L16 (a browser opened by a click in a member list moved to the desktop: no column, the viewport collapsed, no divider, no
tab, the body from the trail's foot to the browser's); after Review B, a content stack's next place, a plain parent's
child and a nested window (no Duplicate), a scroll panel's bars, its plane and a transform island's content (neither
verb), the clock's free copy, the bin's opener, and L16's last column taken out by a real "Pick up"; 24 plants. Ported: `macroInspectorListFootersOfferOnlyTheirVerbs`
line 14 (a Children list in developer mode offers duplicate and remove, `true|true|Rectangle|duplicate remove`), its
object-list plant re-pointed at the Instances list and one for line 14 (2 plants); comments re-derived in
`macroInspectorChildrenViewWalksTheWidgetTree` (the Children band desires 121, the column still its chooser band's 182)
and `macroInspectorTrailNamesAndRevealsEachLevel` (the Children list's pane 312 − 44 − 48 − 52 = 168). **Evidence** (so
far): CP1's probe (`u3b/cp1/probe-children-verbs.js`, real mouse and finger input, eight flows under each pointer: a
panel, a division row, a window's parts and its docked band, a nested window, a scroll panel's plane and bars, the
desktop's children — the bin's opener, a corner-anchored clock, a rectangle —, and L16's two, a member opened straight in
a browser and the last column taken out, the strip hidden and restored at its height) VERDICT OK, and again after the fix
pass with its frame, nested-window, scroll-bar and clock flows, no console, page or paint error. On CP2's build: the new
test and ListFooters passing under both pointers; the presuite (dpr 1; paint audit and fracplane rider PASS) and the
finger suite each failing the SAME four tests, with no assertion failure — ChildrenView and OpensAThingInANewInspector as
predicted (the Children band in developer mode in their pictures), DuplicatedInspectorDrivesCopiedTargetOnly and
ShowsAValueAsCode NOT predicted; followers clean under both pointers (no `WORLD_INVENTORY_` line); the menu sweep OK
(8386 items, 128 prompt OKs, 20 of 20 contributors) and its self-test 59 cases, 24 of 24 rules; the serialization rig OK
(198 expectations); 34 plant runs (17 plants, both pointers), every one applied and failing first on the line its header
names. The difference page (`u3b/diffpage/`, the four tests at dpr 1 and 2: 8 groups, 12 shots): the predicted shots show
the Children band; the two unpredicted, a member list's scroll offset. Not benign until explained, so an investigation
(`u3b/investigate/`) PROVED the cause two ways, no regression: the unit's six new `Widget` members lengthen a rectangle's
member list with Inherited on, and the toolkit's `bringListItemInView` drags the thumb to the row's share of the list's
length, rounded to a thumb pixel (about 4.7 rows), centring by a wheel only when the row is not whole, so where it rests
depends on the list's length; the product scrolls nothing there. Control A (the six names hidden from member lists, the
unit otherwise whole) gave the committed pictures, control B (only the six names, inert, on the previous head) the new
ones, and the virtual clock at P = 4 and P = 33 the same pictures (no cadence); ShowsAValueAsCode had sat 0.002 thumb px
from a rounding edge. The prediction corrected with that evidence: the recapture set is the four tests.
On the final build (after Review B): the new test's 20 lines passing under both pointers; 52 plant runs (26 plants, both pointers), every one applied and failing first on its header's line; followers clean under both pointers; `fg recapture` by name of exactly the four tests, mouse then finger, dpr 1 and 2, each `RECAPTURE COMPLETE` (the full suite green at every recaptured density); `fg gauntlet` OK, 19 of 20 legs in-wave (vmtruth no suspect, the finger leg 483 tests, 0 failed) and `refs` killed by its 600-s alarm in wave B with nothing reported before the kill, at a load of 19 on 16 cores, then passing alone, every reference decoded and verified (a load flake: a time-out, no verdict on a file); `fg homepage` OK (the production tree booted, its snapshot round trip and source-edit loads clean).
**Ratchets moved**: `METHOD_CEILINGS.Widget` 395 → 401, one dated reason under the owner's standing ruling of 2026-11-16
(the right shape over the count), the six members named; `BASELINE_U_QUERY` lowered 101 → 100 inside the unit
(`TreeNode.positionAmongSiblings` gained an outside reader) and back to 101 once the next place went through
`addAsSiblingAfterMe`, so unchanged at the commit; `PROMPTS_DRIVEN_FLOOR` 101 unchanged (neither Children verb opens a
prompt); the tests' CLAUDE.md byte ceiling 66307 unchanged.

### U4. "Open in a new inspector" (1–1.5 days)

**Goal.** §5.8.

**Checkpoints.** U4.1 the capability and the menu row in both modes (research first: the menu's climb, the two
builders, `fg menusweep`'s derivation of menu contributors, which will require the new row to be dispatched). U4.2
Cmd-click on a list row, the class button and a trail level. U4.3 where the window lands (D12). U4.4 the tests and
the sweep's root for the new row.

**Tests.** New: `macroInspectorOpensAThingInANewInspector`: each of the four kinds of thing by the menu row in user
mode, one by the row in developer mode, each by Cmd-click; after each, the original's trail, columns, chosen rows
and body read as before; the new window's title, extent and place; a member opened this way stands chosen in its
holder. The menu row by a finger's hold. `pointerKinds: ["mouse"]` only for the Cmd-click half, with its reason.

**Predicted failing set**: none beyond the new test's first captures, unless a test opens a developer-mode menu
over an inspector's list row (the research greps for one).

**Landed 2026-11-27** (inspector-browser loop; one commit per repo, this unit's: U4.1–U4.4). **Built**: the capability
`ButtonWdgt.toOpenInANewInspector()` (`{subject, member, name}` or undefined, asked of the button's target by name,
`toOpenInANewInspectorBy button`) and its answerers — `ListWdgt` for a `select` row through its view's new
`newInspectorQuery` (`ObjectListWdgt.objectToOpenInANewInspector`, from the objects the list holds, on `chooseRow`'s
lookup extracted into the query `_objectOfRow`; `MemberListWdgt.memberToOpenInANewInspector`, on the double press's test
extracted into `_valueWithMembersToShow`, which `inspectMemberValue` reads too), `InspectorWdgt` for its class button,
`InspectorBrowserWdgt` for a trail button (the step named by its button's face); `openInANewInspector` (the opener,
`member:` and `beside:`) and the row's one statement `addMenuEntriesForWhatIName`, offered by
`Widget.buildContextMenu`'s user branch (a one-row menu titled with the thing's name as written, `titleKind: "value"`)
and led by `Widget.buildHierarchyMenu` (the row, then a line), each probing the method it sends; the Cmd core
`ButtonWdgt._actOnClick` / `_opensApartOnClick` in place of `@trigger()` in both `activated`s (a gesture's first click
only; `ButtonWdgt.activated` escalating only a click that goes on); the gesture's record in the hand —
`ActivePointerWdgt._actedGesture`, `noteClickActsForItsGesture`, `_pointerContinuesAnActedGesture`,
`_releaseGoesOnWithAnActedGesture`, `processPointerDown`'s branch for a later press and `processPointerUp`'s no-click
branch taking a later release, on `MultiClickRecognizer.continuedBy`; the release's facts handed to `processDoubleClick`
/ `processTripleClick` (`w, e`; their unused `w` defaults gone) and on to `doubleActivated` / `tripleActivated`,
escalated by `StringWdgt.doubleActivated`; `InspectorBrowserWdgt._landingBeside` with `APART_GAP` 16 and `CASCADE_STEP`
48, reached through `openInAWindowOn(subject, opts)`'s `beside` and `spawnInspector`'s; the comments of `MenuWdgt`'s
title kinds and `FrameWdgt._titleDisplayCase` (a "value" title is data); the toolkit's one modifier click
`syntheticEventsMouseClickHolding_InputEvents keysHeld` (Shift's click generalised, the keys riding each press and
release, a finger's touch down and up included, its hold floored as the plain click's is; the names read by ONE reader,
`_keysHeldNamed`, among `MacroToolkit.modifierFlagsByName`'s own names, which the key-combination verb reads too, and
which throws on a name that is no modifier), `keysHeld` on `syntheticEventsMouseDown_InputEvents` /
`…MouseUp_InputEvents`, `keysOfEachClick` on the consecutive clicks and `_nLeftClicksAt_InputEvents`, and the L2 verbs
`cmdClickOn_InputEvents widget` (one click) and `multiClickOnHolding_InputEvents positionOrWidget, keysOfEachClick` (one
gesture, keys per click, at a widget or a point), each with its aim-census row; the menu sweep's seven roots of the row
(§5.8 as built) and its self-test's plants (the row's action gone, an `UNRESOLVED_ACTION` line per root; each kind of
thing naming nothing in user mode, and the hierarchy menu asking no widget, a `ROOT_UNBUILT` line per root; the EMPTIED
plant's comment naming the developer-mode root among its knock-ons). **Deleted**:
`syntheticEventsMouseShiftClick_InputEvents` (its allowlist entry follows the rename); CP1's per-click guards of the
double never reach the commit (the gesture's record took their place in the fix pass, §5.8). **Ruled in the loop** (PREP
§2 and the LEDGER): §5.8 as built — five cases; `{subject, member, name}`; ONE extracted "worth a list"; the row's
words, no "…", no submenu, standing for no widget; the developer's row first in the hierarchy menu, then a line; ONE Cmd
seat before any action; ONE GESTURE, ONE ACT, kept by the hand by the gesture's event-time measures, its later presses
taking no audience; a plain first click keeping the gesture plain; the opening click consumed; a menu build running
nothing of a person's; the title as data; D12's alignment (tops level beside, lefts level below) and the static reading
three values alone; the window titled by the opener's rule; on a PC the menu row is the way; ONE test under both pointers,
no `pointerKinds`; a second test on a desktop of its own; the churn set re-derived in U11, not here. **Reviews**
(`u4/REVIEWS-FINDINGS.md`: A read the source, B the tests, plants, rigs and docs; nothing bent for a number, nothing
blocking), each finding and what it led to: A1 (medium-low, reached), A2 and A3 → one gesture, one act (§5.8); A4 → the
opening click consumed, test 1's panel-holder lines; A5 → the object list answering from the objects it holds, the trail
from its button's face; A6 → `titleKind: "value"`, the menu titled as written (image_3 with it); the nits → each menu
builder probing the method it sends, `memberToOpenInANewInspector`'s comment true of the "(empty)" exception, the row's
statement asking nothing again. B1 → the gesture rule's plants (the record removed, every later click delivered as a
fresh gesture, a later press given an audience, a later press raising the original), and CP2's
`the-double-click-hears-no-keys` plant moved to `plants/superseded/` (the gesture's record consumes the click before any
double is handed out); still, no line plays a triple click, so the `partOfTripleClick` half of `_opensApartOnClick`'s
continuing-click test is seen by none. B2 → the original's set read SCROLLED where a plain press on the step would move
it; B3 → plants for the class button's subject, a plain trail level's and the new window's extent; B4 → test 2 on 2600 ×
1400, all three orders read; B5 → the developer-mode root's builder checking what its row names, and the docs saying
which builder checks what; B6 → `cmdClickOn` one click, `multiClickOnHolding` for a gesture; B7 → `_keysHeldNamed`
reading own names only; B8 → the EMPTIED comment; B's nearby note → the plain-step root. Two more holes, found by the
loop's own runs: CP4a's named gap (a later press on the strip of the original the cascade leaves uncovered raising the
original over the new window), refused on its worst outcome and closed by the press half of the gesture rule; and the
probe's control 1 not biting on the cascade (the record removed, the second press flipped the NEW window's "Methods"
toggle, which neither the probe's cascade judge nor test 1's cascade lines read), closed by reading the new window as
ONE string, identical to the single Cmd-click's. **Tests**: new `macroInspectorOpensAThingInANewInspector` (both
pointers, no `pointerKinds`, 79 assertions, three shots: seventeen openings beside a first original 880 wide — the
developer's hierarchy row, six Cmd-clicks, a Cmd-double-click and a Cmd-click then a plain click on one row, six
user-mode one-row menus titled as written, two Cmd-clicks with the original's set scrolled — each read as the new
browser's subject and choice, one window titled by the thing at 1000 × 808 at (896, 40), and the original's one string
unchanged, its steps' lit toggles and rows among its facts; a plain click then a Cmd-click staying a plain double; a
button that names nothing still opening the desktop's menu; a panel holder 700 × 700 at (20, 40) whose class button and
trail level each open a window at (736, 40), on top; a default-size original whose new window cascades to (48, 72), a
Cmd-click and a Cmd-double-click on its column-1 row and on its first trail level — that double's second press aimed at
the strip the new window leaves uncovered — each ONE window on top, each double's new window read as one string
identical to the single click's; its own class, deleted in its `finally`) and
`macroInspectorNewInspectorLandsBesideItsOriginal` (both pointers, `testScreenExtent` 2600 × 1400, five assertions, no
shot: right (1596, 40) with room on all three sides, left (14, 40) with room left and below, below (1000, 556) alone,
the cascade (848, 348), each derived before any run); 29 plants (20 and 9: CP2's 16 still standing and the fix pass's
13), each naming the line it must fail first; `macroShiftClickExtendsSelection` on the generalised click (its provenance
names it). **Evidence** (so far): the CP1 probe on real mouse and finger input (`u4/cp1/probe-open-apart.js`, VERDICT
OK: every case by the user-mode menu and by Cmd-click, one by the developer's row, a Cmd-double-click, exactly one new
window each and the original's string identical, D12 on four stated desktops, and the double's control changing the
original without the fix); on CP2's build, the presuite and the finger suite failing exactly the predicted test 1 (no
references yet) with no assertion failure, followers clean for both new tests, the menu sweep at 128 prompt OKs and its
self-test passing, 34 plant runs each failing first on its header's line; on the fix pass's build, the probe again
VERDICT OK (the cascade Cmd-double and the uncovered-strip trail double each ONE window identical to the single
Cmd-click's, the mixed doubles, the panel holder, A5 by code) with its three controls each biting (the gesture's record
removed, the escalation put back, a later press given an audience), and both new tests with no assertion failure under
both pointers (test 1 then at 78 lines, before its two cascade lines came to read the new window whole; its three shots
awaiting their first captures; test 2 passing). Then: the presuite (dpr 1, paint audit and fracplane rider PASS) and the finger suite each failing exactly the predicted ONE test, test 1, for its first captures, with no assertion failure; followers clean for both new tests under both pointers; the menu sweep OK (128 prompt OKs) and its self-test, the serialization rig OK. A DETERMINISM defect found by looking at the first shots: run ALONE under the mouse, test 1 counted a TOOLTIP as a second new window (while a test plays a tooltip is created at once on hover, so whether one stands depended on where the previous test left the hand): every read of new desktop children and of "on top" now leaves out the world's tooltips, the pointer parked at a bare point at the start, a no-tooltip line before each picture; proved alone and after a predecessor, both pointers, the same three picture hashes either way. The first captures (dpr 1 and 2, mouse then finger, each verified). 60 plant runs on the final tests, every one failing first on its header's line under both pointers (the orchestrator added one: a plain gesture opening apart on its Cmd second click). `fg gauntlet` OK, 20 legs (the self-tests and refs legs passed only alone: in-wave, the parts snapshot rig's self-test timed out and one stall-timing case of the sequence runner's self-test failed, and the refs leg hit its 600 s alarm, under a load averaging ~300 on 16 cores from outside the loop — none touching what U4 changed); `fg homepage` OK. The tests' CLAUDE.md byte ceiling 66313 → 66307 (lowered). **Ratchets moved**, each with its dated reason beside the
number: `CROSS_PLANE_MIX_BASELINE` 30 → 31 (plane discipline B: `openInAWindowOn` hands `_landingBeside` the box of a
desktop child with the world's own, guarded `original.parent is world` — one plane by construction, the rule's own
answer); `METHOD_CEILINGS.ActivePointerWdgt` 74 → 77 (under the owner's standing ruling of 2026-11-16, the right shape
over the count: the gesture rule lives where presses and releases are decided, in three methods,
`noteClickActsForItsGesture`, `_pointerContinuesAnActedGesture`, `_releaseGoesOnWithAnActedGesture`);
`RECORDED['ActivePointerWdgt#processPointerDown']` 17 → 19 (the later press's own branch) and `#processPointerUp` 76 →
77 (the no-click branch also taking a later release); `PROMPTS_DRIVEN_FLOOR` 99 → 101 (a floor raised is a ratchet tightened: the
developer-mode root's two prompt OKs; a full run 128, the bounds measured under the self-test's plants, EMPTIED 37 below
it and UNBUILT 120 at or above it).

### U5. The meta-object keeps comments and categories; the marker gate (2 days)

**Goal.** §5.9 and §5.10. Nothing a person sees changes: no widget reads the new stores before U7. That is the
unit's check: **predicted failing set EMPTY, no picture moves.**

**Checkpoints.**
1. **U5.1 The parse keeps what it drops**, static and instance alike; the accessors; `Class.splitLeadingComment`.
   A Node proof first (the agent writes it under `u5/`, through `buildSystem/lib/meta-compiler.js`): over all 560
   class files, every member's SOURCE string identical to today's, byte for byte; the compiled output of every class
   identical; a class's text rebuilt from header, comments, markers and sources differing from the file only by
   what §5.9 says is not kept (state the count).
2. **U5.2 The edits**: `applyMemberEdit`'s two options, `removeMember`, the class's comment and category list, the
   boot record, `membersAwayFrom` over all three, `returnThePageToBootSources`.
3. **U5.3 The records**: a member's record carrying comment and category; the two new kinds; `isARecord`;
   `replayClassEdits`; `Deserializer`'s validation of the section (`_sectionSourceEditsProblem`).
4. **U5.4 `ClassMemberRef`**: `shownText` with the comment above, `save` through the split, duplicate and rename
   carrying both. (From here an editor on a class's member SHOWS its comment: that moves pictures, so U5.4 lands
   with U7 if the unit's prediction is to stay empty. Decide in PREP.md; the default is to hold U5.4 for U7.)
5. **U5.5 The gate**: `check-method-categories.js`, its registry, advice rows, bite-proof, its row in `gates.js`,
   its lines in `lint-and-static-checks.md` §3 and §3b; the five dead lines of `LCLProgramRunner.coffee` deleted
   (compiled output proved identical); the budget recorded at the measured count with its date.
6. **U5.6 The docs and the rubric**: `docs/architecture/method-categories.md` (new: the marker, the rule, the
   vocabulary, the gate); `serialization-duplication-reference.md` §12 (the records); the comment rubric's line
   (the grant decides who commits it).

**Tests.** The serialization rigs gain expectations (`serialization-roundtrip-headless.js`, the block that edits
class members over a page and loads): a member's comment and category set by an edit survive a save and a load in
the same page and in a fresh one; a load returns a changed comment to boot; a class's comment and an added, empty
category likewise; a file whose record carries a malformed category is refused before anything changes. One
SystemTest, assertion-only, `macroClassKeepsItsCommentsAndCategories`: on a class made in the test from a text with
a header, two markers and commented members, the record answers each; an edit with and without the options; the
split and its join. Each rule of the gate is planted by its bite-proof.

**Ratchets that move, each class C, dated**: the `null-literal` sanction for `getSourceOfAllProperties` (exactly
two today); `Class`'s method ceiling and complexity records where a method grows or moves; the new budget itself.

**Stop conditions.** Any member's source string or any class's compiled output differing in U5.1's proof: stop,
the parse changed what it must not. `fg homepage` failing after the gauntlet (the first run of the kept stores on a
pre-compiled tree, where meta-objects are built at the reflective layer's load): read it as a real break.

**Landed 2026-11-28** (inspector-browser loop; one commit per repo, this unit's: U5.1, U5.2, U5.3, U5.5, U5.6; U5.4
HELD for U7 by PREP §2, so no editor shows a comment: the predicted failing set EMPTY). **Built**: the meta-object's
six stores and its accessors (`classComment`, `commentOf`, `categoryOf`, `categories()`, `categoryNames`), the parse's second
pass (`_notesOf`, `_commentAndMarkersOf`, `Class._commentOfLines`, `Class._keepIn`, `Class._newRecordStore`), the
pure rules (`Class.isACategoryName`, `Class.isAComment`, `Class.splitLeadingComment`, `Class.withLeadingComment`),
`categoryMarkerRegex`; `applyMemberEdit`'s `comment` / `category` options (judged, `Class._refuseNotes`) and its
`notesOf` (a copy's carried notes, unjudged), `removeMember`
dropping both, `setClassComment`, `setCategories`, `bootRecord`, `Class.membersAwayFrom` over a meta-object and a
record, `Class.classNotesAwayFrom`, `editsAwayFromBoot` (§5.9 as built); `SourceEditsRegistry`'s header, the record's
two notes and its two class-level kinds, `recordClassEdit`'s `opts`, `serializableRecords` copying a category list,
`isARecord` by shape (`_isAName`, `_isAMembersEdit`, `_isAClassRecordsBody`), `malformedCategoryIn`, the return to
boot by `_returnMember` and `_returnClassNotes`, `recordMembersStillRunning` with the notes, `editsAwayFromBootCount`,
`replayClassEdits` through `_replayClassRecord` and `_whatItEdits`; `Deserializer._sourceEditsCategoryProblem`;
`ClassMemberRef._editClassMember`'s `opts` (a copy's record getting the carried notes) and `_editCopyUnder`'s
`notesOf: @name`; the load's confirm wording
(`WorldWdgt.loadWorldSnapshot`); the gate `buildSystem/check-method-categories.js` with its registry, its five advice
rows, its bite-proof and its row in `gates.js`, and `lib/meta-compiler.js` `placesOfMember` (shared with
`lib/call-sites.js`); the docs (NEW `docs/architecture/method-categories.md`; `lint-and-static-checks.md` §3, §3b, §5,
§6b and its appendix; `serialization-duplication-reference.md` §11 and §12; `build-and-packaging.md` §2's consumer
list; `src/macros/MACRO-PATTERNS.md`'s entry for the new test). **Deleted**: `LCLProgramRunner`'s five dead lines (five
class-body local assignments in a stash, never compiled: `doOnceOccurrencesLineNumbers`, `drawFunction`,
`consecutiveFramesWithoutRunTimeError`, `lastStableProgram`, `currentCodeString`), their comments kept as the
constructor's, worded for the three fields they describe; the LiveCodeLang plan's R14 (delete the class) stays that
plan's. **Ruled in the loop** (PREP §2): the parse keeps its first two result positions; `""` clears; TWO whole-value
class verbs; the records carry notes only where set; `isARecord` by shape, the category refused by the meta-system's
rule where it is; U5.4 held; the budget in classes, one number per repo, `meta/Class.coffee` counted; blank lines
around a marker documented, not a rule; the shared matcher not the gate's reading. **Tests**: new
`macroClassKeepsItsCommentsAndCategories` (assertion-only, no screenshots, no `pointerKinds`, seventeen assertions on
a class of its own made from a block string and deleted in its `finally` — the parse, the edits and the class's two
verbs, then (11)–(15) the meta-object's REFUSALS, each throwing and changing nothing: a category that is none, a
comment one of whose lines is code, a class comment that is code, a category list naming one twice, one naming
`extendsfoo`;
then the split and the join; eighteen plants under `u5/plants/`, each naming the line it must fail first — the fix
pass's Node run of the macro, `u5/fix-tests/run-test-in-node.txt`: the control 17/17, every plant BITES, CROSS-CHECK
OK); the serialization rig's new checks `sourceEdits.classMemberNotesReplayed`,
`sourceEdits.classCommentAndEmptyCategoryReplayed`, `sourceEdits.renameAndDuplicateCarryNotes` (a member whose text
gives it notes, in the rig's own warm-load class, duplicated and renamed: both carried into the new members and their
records, in A and replayed in B), `sourceEdits.clearedNotesReplayed` (a record handed `""` for both, through JSON,
clears them in A and B), `sourceEdits.notesAreTheFilesAfterALoad`, `sourceEdits.loadReturnsMemberNotesToBoot`,
`sourceEdits.loadReturnsClassNotesToBoot` (reading each class's `categoryNames`, the list alone) and
`world.loadGuard.malformedCategoryRefused`; `sourceEdits.unreturnedPageEditIsRecorded` widened to the member's
comment and category; the class-record clauses of `malformedWorldSectionRefused`, the notes' shapes among
`wellFormedEdgeShapesAccepted`'s, the confirm's pin moved to the product's words; `refusal()` restoring the page's
registry after its planted loads (a refused record no longer rides a later check's save); its self-test unchanged
(new checks add no rule); the production smoke's core edit carrying a comment and a category beside a class-comment
record (`CLASS_EDIT_FILE_LOADS`, no new rule); twelve rig plants and one smoke plant under `u5/plants/`.
**Reviews**: Review A (the source, `u5/REVIEW-BRIEF-A.md`; no blocker, seven low) and Review B (tests, plants, rig,
`u5/REVIEW-BRIEF-B.md`; no product defect), then ONE fix pass, two agents by repo (`u5/FIX-BRIEF-SRC.md`,
`u5/FIX-BRIEF-TESTS.md`; the LEDGER's U5 lines hold each finding and its answer): the source's (`u5/fix-src/`) — a
copy CARRIES its member's notes unjudged (`applyMemberEdit`'s `notesOf`; a run-time class whose text holds a `###`
block or code above a member threw on Duplicate… and Rename…, Review A's (3)), the `extends`-PREFIX rule (§5.10 as
built) in both messages, the Deserializer's wording exact, `WorldWdgt`'s three load comments made true, the gate's
self-test control accepting `-- UNDER` with a case one under its budget (Review A's (6): U6's first marked class
would have failed every build) and `#: extendsfoo` planted (55 cases), the headers and the advice row's wording;
the tests' (`u5/fix-tests/`) — the test's comparisons and wording, the refusals as assertions, the rig's two
over-failing plants explained and fixed (`categoryNames`; the registry restored in `refusal()`), the three new or
widened checks, the plant headers. Filed as LEDGER lines, low and unreached (the owner's bar): lean refusing no
malformed category; a refused record riding the loaded world's registry; the still-running notice judging sources
only; split-after-join for U7; a `###` block read as code; and, for U9, a run-time class's copied member recording a
carried note the replay refuses. PARKED and asked: a homepage load of a malformed-category file, driven by no rig.
No separate re-review of the fix pass was run: each finding's fix is held by a run that would fail without it — the test's five refusal assertions and their plants, the rig's three new checks and their plants, the two over-failing plants re-run and failing exactly their headers' checks, the gate self-test's under-budget case and `extendsfoo` plant (and its bite probe on temp copies), the notes probe reproducing the pre-fix throw.
**Evidence** (so far): the parse proof GREEN with its four plants biting (`u5/cp1/after.txt` on CP1's tree,
`u5/cp2b/parse-proof.txt` on CP2's, `u5/fix-src/parse-proof.txt` on the fix pass's); the fix pass's notes probe
(`u5/fix-src/notes-probe.txt`, PASS: a run-time class's member with a `###` or code stash edited, duplicated and
renamed, and the pre-fix copy reproducing the throw) and its self-test bite probe on temp copies
(`selftest-bite-probe.txt`, PASS: the self-test passes a tree one under its budget, and fails with the control's old
`-- OK` line, with the exact-word `extends` rule put back, and with a gate that fails a tree under its budget);
every gate the fix pass ran exit 0 (`u5/fix-src/*.log`: `run-selftests`
OK — 75 self-tests, 2791 cases; the method-category gate at its budget); CP2's Node probe of the edits, the return
to boot and the records through the real meta-compiler (`u5/cp2b/probe-output.txt`: 29 checks, 13 plants biting); the static gates exit 0 on
CP2's tree but `check-dead-methods` (`splitLeadingComment` and `withLeadingComment`, unreached until the SystemTest)
and every one CP4 ran on its tree, that one included (`u5/cp2b/checks/`, `u5/cp4/checks/`: `run-selftests` OK —
75 self-tests, 2789 cases; the macro compiled as the engine rewrites it, `COMPILE OK`), the new gate at its budget,
`check-doc-narration` OK. On the final tree: `fg presuite` OK (dpr 1 PASS, paint PASS, fracplane PASS — the predicted failing set EMPTY, met); the finger suite 484 tests, 0 failed; the new test passing under both pointers and its 18 plants each seen failing first on its own assertion under both (36 runs); its follower under both pointers, zero `WORLD_INVENTORY_` lines; the serialization rig OK ("all 206 expectations … SERIALIZATION RIG OK") and its 12 plants each failing exactly the checks its header names; the smoke on the dev tree read as production: its control firing only the tree's own two rules, its plant adding `CLASS_EDIT_FILE_LOADS`; `fg gauntlet` OK, all 20 legs in-wave; `fg homepage` OK ("the load fetched app-kit, then the reflective layer, replayed 3 class record(s) … the core edit's comment and category and its class's comment answered"); the lean smoke by hand OK ("loaded, and told once that the 2 class records cannot be re-applied").. **Ratchets moved**: the
`null-literal` stink's sanction from `getSourceOfAllProperties` (count 2) to the one-line `@_newRecordStore` (count 1),
the stink's baseline 6 unchanged; the new `UNMARKED_CLASSES_BUDGET` recorded (520 / 13, dated); `comment-narration`
lowered 79 → 78 with its dated reason beside it (`LCLProgramRunner`'s "used to keep track", a false hit of the
pattern, went with the dead lines). No `METHOD_CEILINGS` entry holds
`Class` (this unit's "`Class`'s method ceiling" names none) and no complexity record moved.

### U6. The first classes get their categories (1–2 days, D1)

**Goal.** Marker lines in the source of the classes D1 names, and nothing else: no code line touched, no method
moved, no comment reworded.

**How.** One Opus agent per big class (`Widget`, `FrameWdgt`, `StringWdgt`, `WorldWdgt`, `ViewportWdgt`), each
reading the WHOLE class before placing a marker; the rest in batches of about ten classes. Each brief gives the
vocabulary and what belongs in each name (`method-categories.md`), the form, and the rule that a category may open
more than once. Each agent returns, with its diff, a table of every method and its category, and the methods it
was least sure of. An existing banner that says what a marker would say is REPLACED by the marker (one line for
one line); a banner that names a topic stays, the marker beside it.

**Proof.** The build's compiled output for every touched class byte-identical to the last commit's (comment-only);
the gate green with its budget LOWERED to the new count, dated; `git diff --stat` showing insertions only, plus the
replaced banners. A sampled review (Review B): one method in ten, across every class, judged against the
vocabulary; a class whose sample is under four in five right goes back to its agent once.

**Predicted failing set: EMPTY** (no widget reads a category before U7).

**Landed 2026-11-28** (inspector-browser loop; from `329f6bcb` / `39285b2d7`; one commit, Fizzygum's; the research and
its tools in `u6/`, each agent's report `u6/<batch>/RETURN.md`). **Marked**: **87 classes, 1843 instance methods**, in
716 marker lines. Why 87: D1's recipe re-run on U6's tree gives 74 classes and 1728 instance methods (the inspector
package grew in U1–U5; `u6/classes.json`), and D1's own words, "what their windows hold", bring the 13 classes the
Examples folder's windows hold (115 methods) — ruled in the loop on the default. **The placement rule, as measured**
(`u6/placement.js` / `placement.json`: a marker written at every place above a member of the tree at once, through
the real parse and the real compile): AFTER the blank lines that stand there, above the member's whole comment block,
with one new blank line below it, it changes no source, no comment and no compiled byte at any of the 5697 such
places; where no blank line stands (1356 places), the marker alone, no blank line either side, changes none either;
ABOVE the standing blank lines it moves 4096 member sources, with a NEW blank line above it 5187 (the compiled output
the same in both — the reason U5 said U6's proof compares sources); BETWEEN a comment block and its member it is
harmless to the parse but cuts the header-block sanctions, four of them in D1's classes (`WorldWdgt.edit`,
`stopEditing`, `StringWdgt.edit`, `ViewportWdgt.addMany`), so it is FORBIDDEN. As placed: 668 markers inserted (666
after a blank line, 2 where none stood) and 48 banners REPLACED one for one, of the 125 banner lines found
(`u6/banners.json`; the 77 others STAY, a marker beside them where one is needed). **The work**: fifteen batches —
the five big classes alone (A1 `Widget`, A2 `FrameWdgt`, A3 `StringWdgt`, A4 `WorldWdgt`, A5 `ViewportWdgt`, each
read whole, `Widget` in parts) and ten of related classes (B1 the value classes and the tree, B2 the core superclasses, B3
chrome and small widgets, B4 the text and list subclasses, B5 the maker documents, B6 the apps and their openers, B7
the inspector browser, B8 the inspector's lists and references, B9 the appearances, B10 what the Examples windows
hold) — one Opus agent each, in FIVE WAVES of at most four agents, a batch after its superclasses' batches so an
override takes its superclass's category (the chain B1 → A1 → B2 → A3 → B4 is five long): W1 B1 B6 B9 · W2 A1 · W3 B2
B3 B8 · W4 A2 A3 A5 B10 · W5 A4 B4 B5 B7, the Fizzygum count after each 492, 491, 471, 455, 433. Each agent returned
its diff, a table of every method and its category (`u6/method-table.js`) and the methods it was least sure of; each
wave was checked whole (the proof over its files, the gate) before the next. **The proof** (`u6/proof.js`, HEAD's
text of every touched file against its working text through the real parse and the real compile; its self-test's
five plants — a marker with a new blank line above it, a moved code line, a reworded comment, a marker between a
comment and its member, a STAY banner made a marker — each failing by the checks it names): PROOF PASS over all 87
files — every member's source and every class's compiled output identical, every comment identical but the replaced
banners, 0 instance methods uncategorised, the diff mechanised (every added line a marker or a blank line, every
removed one a banner `banners.json` replaces: 716, 666 and 48), the placement walked line by line; the gate OK.
**Two slips the proof caught**: the Edit tool writes a whitespace-only line back EMPTY, so one banner edit in
`Widget` emptied HEAD's two-space line 4465 (the proof's byte comparison failed on it, the parse's records unchanged);
no Edit call can write the two spaces, so the A1 agent restored that ONE line with a guarded `node -e` (it checked the
marker line above, the empty line itself and the comment line below, wrote `"  "` and nothing else) — a breach of
"Edit tool only" in its letter, ACCEPTED for keeping its purpose (no blanket script edit; the proof checks every
byte), and the lesson went into every later brief (anchor an Edit on non-blank lines; report, never repair by
script). And in B10 an Edit anchor ending on a mid-line space dropped it, which the proof's SOURCE check failed and a
second Edit fixed. **The sampled review** (Review B, `u6/REVIEW-BRIEF-B.md`, `u6/review/`: seeded 20261128, one
instance method in each block of ten of every class, 238 picks): **225 RIGHT, 13 DEFENSIBLE, 0 WRONG**; every batch
over the four-in-five bar, no class sent back. Of its eight consistency findings across batches, six were applied as
marker-only edits: `FrameWdgt`'s child callbacks to notifications (one marker added above `_reactToChildRemoved`,
`_reactToChildDropped`'s and the collapse callbacks' markers renamed), `MemberEditorWdgt._reloadNoSettle` to choosing (one
marker added), `ListWdgt.toOpenInANewInspectorBy` to choosing, `SliderWdgt.getValue` to pins and dataflow, `Widget`'s
connection-menu builders to menus, and `FrameWdgt`'s "popping up" renamed "pop ups" (the world's name); the proof
PASSED again after them. KEPT: "colour roles" (the house's prose spells colour). FILED (BACKLOG, the docs'
stated limit): `Widget`'s `step: noOperation` is a FIELD standing among the layout methods, so it reads "layout"
while every `step` method is lifecycle — only moving the field fixes it, and a marker cannot (`EMPTY_CATEGORY`).
The review's vocabulary census went into `docs/architecture/method-categories.md` §4: the names used across
batches with one meaning (docking, scrolling, colour roles, edit mode, visibility — lifecycle no longer holds showing
and hiding —, shortcuts, evaluating code, storage, handles, hit testing), the four rules the batches followed (a
child's callback vs my own event's; a pin's getter or setter vs a field setter a pin also names; a `note…` method with
its class's topic; a menu builder in menus), and the class-own names. **Ratchet moved**:
`UNMARKED_CLASSES_BUDGET.fizzygum` lowered 520 → 433, its dated reason beside it (the tests repo's 13 unchanged);
the gate "716 marker(s) … Fizzygum 433 (budget 433), Fizzygum-tests 13 (budget 13) -- OK". **Evidence** (so far):
every wave's proof and the whole proof PASS (above); `fg presuite` EXIT=0 OK (dpr 1, paint audit and fracplane
rider PASS: the predicted failing set EMPTY, met), run before the review's six marker-only edits, the proof and the
gate green after them. `fg gauntlet` OK (3091 s): 17 legs in-wave; `selftests`, `capstone` and `refs` passing alone after failing in the parallel wave — `capstone` and `refs` killed by their alarms with nothing reported, `selftests` 3 self-tests (two past their 480 s budget, run-sequence's two INVALID cases reading NOT RUN) — U6 is comment-only, so a load effect (filed: a rig that flakes); `fg homepage` OK. The six consistency edits were checked by the proof and the gate (PROOF PASS over the 87 files, 716 markers); no
later review was run.

### U7. The code browser (2–3 days)

**Goal.** §5.11, §5.12, and U5.4 if it was held: the four lists of the owner's picture, on real packages, real
categories and real comments.

**Checkpoints.** U7.1 the four values and `sameSubjectAs`. U7.2 `ObjectListWdgt`'s three derivations and how a row
of values reads; `_views` for each subject. U7.3 a class's column: "Categories" first, "Comment" in the body. U7.4
a category's member list (the filter, the toggles, Add… in the category, D13's lone "all"). U7.5 the opener and the
"Code browser" row; `PartsRegistry`'s list of parts; a package loaded on its choice. U7.6 the opener on a member
through a class's categories (the paint tools' "Edit code" opens on an object, so it is unchanged: prove it).
U7.7 the footers of the new lists by §5.7's table (packages none; categories and classes built with the verbs U8
and U9 give them, so in this unit categories and classes have NO band yet). U7.8 the toolkit (a verb to choose a
row of each list by its label; `topMemberList` across a category's list), the tests, the rigs (the sweep's roots
gain the new parts of the tool in their places; `smoke-apps` and the parts rigs where the Dev tools menu is
walked).

**Tests.** New:
- `macroCodeBrowserWalksPackageClassCategoryMethod`: the opener; a package, a class, a category, a method; the trail
  at each step; the lists' widths and what stands whole at 1366 × 768 (the owner's picture, taken as a reference);
  the body showing the method's comment above its code.
- `macroCodeBrowserCategoriesListAndFilter`: "all" first and not chosen; a category's list shows its methods only,
  no Fields toggle; with Inherited the superclass's methods of that category; a class with no category opens on
  "all" chosen.
- `macroCodeBrowserClassCommentShowsAndSaves`: the Comment view in the body; an edit saved; the member's comment
  edited above its code and kept across a choice of another member and back.
- `macroCodeBrowserOpenedOnAMemberGoesThroughItsCategory`; and `macroInspectorOpensOnAMember` ported (an object:
  unchanged).
- `macroCodeBrowserLoadsAPackageOnItsChoice` cannot be a SystemTest (the harness page has every part eager):
  it is a section of `parts-lazy-load-headless.js` on `index.html`, its rule planted.
- A snapshot: an expectation in the serialization rig that a browser saved open on a package, a class, a category
  and a class's comment restores each (the four values in a file).

**Predicted failing set**: every picture of an inspector on a CLASS (its column gains Categories and Comment, its
members move one list right): named from U2's recaptured set before the suite; every picture of an editor on a
class's member that has a comment (if U5.4 lands here); the ports.

**Pictures for the owner before the gauntlet**: the code path at 1366 × 768, 760 × 720, a tablet and a phone,
beside round 5's `c5-icons-*` pictures.

**Docs.** `src/macros/CLAUDE.md` (the tool's levels, the opener), `build-and-packaging.md` §2 (the third door),
`visual-design-system.md` where it pictures the inspector, `method-categories.md` (how the browser reads them).

**Status: LANDED 2026-11-28.** As built (the loop's rulings N1–N12 on the plan's defaults): a value list stands at one
width, `Theme.inspectorValueListWidth` (236 px), a long name cropped; the Comment toggle is lit exactly while the body
shows the class's comment (N3), and a class comment's Save refuses anything but comment lines (N4), tells once and is
recorded (`SourceEditsRegistry.recordClassComment`, N12); a member's Save hands its comment only when it changed (N7);
a not-yet-loaded package's row is plain (N9); "Open in a new inspector" on a comment's trail level opens the comment
alone (N10). D13's lone "all" is chosen at the browser's one seat as the list opens — every read of the list re-arms
it, a departure (a column destroyed, a body picked up) never does — and its column is revealed as any choice's is. The
walk test's reference path runs through Point (N6). Three seats wait for a package's part, through one question,
`InspectorWdgt.partsNeededToShow`: a row press, the door (`Widget.spawnInspector`: meta-tools, then the subject's parts,
then the reflective layer), and a file load (`Deserializer._partNamesIn`: the parts a record names as data). One
predicate answers "is this subject one of the tool's values?" — `InspectorWdgt.isAValueOfTheTool`, which a class's
prototype never satisfies (Review A found the value classes' own prototypes answering the value protocol: choosing
MemberRef, ClassCommentRef, PackageRef … in the code browser threw or showed the wrong view). `ObjectListWdgt` declares
`readsClassMemberMaps` (a categories list saved apart from its inspector brings the layer). The suite's example inspector
lands 17 px right: the Dev tools menu is as wide as its widest row, "Code browser", and the click on "Inspect" lands in
its middle. **Not built**: no desktop row on the production page reaches the code browser (the desktop reaches Dev tools
only through the demo Test menu) — on the review page for the owner, with the window's default width, its title, the
lists' height and the empty trail on the packages. **Filed**: a long list's scroll handle shrinks to a dot; a multi-line
member's editor shows an empty last line (as before U5); the self-tests that flake under the gauntlet's parallel wave
(run-sequence reads a selection its 20-s wait never saw as "NOT RUN"; the smoke's and parts-snapshot's alarms); and the
gauntlet's settle leg failed one shot, `macroDrawingTakesNoClickPlacedWidget` image_1: the text a drawing STAMPED drawn
as solid block glyphs — SWCanvas bakes a stamped text into the canvas once, so an atlas still pending at the stamp is
kept for good (a hypothesis the loop's next investigation measures, the owner's instruction); its path is in none of
this unit's files, and the settle gate passed alone over the whole suite after it. **Evidence**: both suites after each
checkpoint failing exactly the predicted set (CP5: 11 tests, 22 shots a pointer, no assertion); the recapture of exactly
that set, mouse and finger, each gated GREEN; `fg gauntlet` 3666 s — every leg PASS but settle (selftests, paint, refs
passing alone); the settle gate alone PASSED (502 tests); `fg homepage` OK.

### U8. The verbs of categories; a method moved to a category (1.5 days)

**Goal.** §5.14's first half, and the categories list's band (add, rename, remove). Tests:
`macroCodeBrowserCategoryVerbs` (add an empty category, add a method in it, rename it and see the method follow,
refuse to remove it while it holds the method, move the method out by the menu row, remove it; "all" offers add
alone; every refusal's bubble), both pointers; the serialization rig's expectation that each survives a save and a
fresh-page load. The sweep presses the three buttons' prompts (its floor follows).
**Predicted failing set**: the pictures of a categories list (they gain a band).

**Status: LANDED 2026-11-29.** As built (the loop's rulings M1–M10 on the research's defaults): a category is alive
where a METHOD stands — one a list of the class's members shows (`Class.isAListedMethod`: own, enumerable, a function;
so a root class's default `constructor`, which no list shows, keeps no category from Remove) — or where the class's
list names it (M1). `Class.addCategory` / `renameCategory` / `removeCategory` (empty only) / `isAnEmptyCategory`; a
rename is STORE-ONLY (M2): every member filed under the old name, fields included, is refiled in place and nothing is
recompiled (a value a run wrote survives), recorded as ONE new record kind `{renamesCategory, to}`; an add or a remove
records the class's whole list. The steps live on the reference — `CategoryRef.addCategoryNamed` (of a fresh "all") /
`renameTo` / `remove`, `ClassMemberRef.moveToCategory` (a Save that changes only the category, on the class's OWN
methods, M6) — each one record and one `world.noteCodeChanged()` (M7). The categories list's band (§5.7): Add… on
everywhere, Rename… on a named category, Remove on an empty one (disabled with no bubble otherwise, M5); after a verb
nothing is chosen, and a Remove leaving "all" alone re-chooses it in the list it was pressed in (M4, D13); "all" is
never a category name (M10). "Move to category" on a method row's menu opens a submenu of the class's other categories
as written (M3: the menu sweep's one sentence-case exception). A list standing on a category another browser renamed
follows it (the rename read off the registry's last record, `SourceEditsRegistry.categoryJustRenamedTo`), its chosen
row brought into view once the change settles; one standing on a removed category departs; a category's member list
re-filters whenever its membership changes. The row menus' shared statement is `ButtonWdgt.addMenuEntriesForWhatIName`.
**Reviews**: Review A found seven defects (a root class's default constructor counted as a method; a step acting on a
list its own notice destroyed; a list on a gone category keeping Add; a member list not following a move elsewhere;
"all" accepted; an unguarded read of a deleted class; a comment) — all fixed and proved; Review B found the test runs
predating the last fixes and seven rules with no failing check — the test grown to 34 assertions, every plant re-run.
**Filed**: a rename's load confirm counts its member edits (M9); the return to boot recompiles a notes-only member; a
`StringWdgt` alert that freezes a headless page; carried to U9: a page that renames a category of a class made at run
time and loads its own save is told "cannot re-apply". **Evidence**: the suites after CP4 failed exactly the predicted
pictures plus three assertion ports (one R8 missed); the recapture of exactly that set, mouse and finger; the gauntlet
and `fg homepage` (the landing line names them).

### U9. The verbs of classes: add, and remove of a class made at run time (2–3 days, D2)

**Goal.** §5.14's second half as D2 rules it. If D2 is ruled "nothing yet", this unit does not run and its BACKLOG
line stands.

**Checkpoints.** U9.1 the name's check, the making of a class from its one-line text, the vault entry, the record,
`noteCodeChanged`, every open class list read again. U9.2 the load: `isARecord`, the pre-teardown checks' "can
still arrive", the replay at `Deserializer.loadWhatItNeeds`, a name that collides with a class the page has (refused
before the teardown). U9.3 remove: the guards, the inspectors on it closed first, the records pruned. U9.4 the
classes' and subclasses' bands. U9.5 tests and rigs.

**Tests.** `macroCodeBrowserMakesAndRemovesAClass` (add in a package and as a subclass; each refused name with its
bubble: an existing class's, `Audio`, `toString`, a lower-case one, a reserved word; the new class listed, opened,
given a method, instantiated; remove disabled while it has an instance, a subclass, or a class naming it, enabled
after; a class the build ships offers add alone), and it must leave the page as it found it (the classes it made
removed: its follower proves it). The serialization rigs: a world holding an instance of a class made at run time
loads in a FRESH page; a file defining a class the page already has under another text is refused before the
teardown; `parts-snapshot-load-headless.js` where a defined class's superclass is in a lazy part. `fg homepage`.

**Stop conditions.** A load that tears the desktop down and then fails on a define record: PARK the unit (a load
must refuse before it changes anything). A class whose removal leaves any registry of §4.4's table naming it: PARK
remove, land add.

**Status: LANDED 2026-11-29.** As built (the loop's rulings P1–P14 on the research's defaults, refined by Review A's
R1–R8): a class is made at run time by the boot's own path from its ONE-LINE text — `class X`, or `class X extends K`
in K's package — stored in the source vault MARKED made here (`Class.makeAtRunTime`; `SourceVault.storeMadeHere`,
`isMadeHere`, `partOf`); its one record `{scope: "class", className, defines: {source, part}}`. The name rule
(`SourceEditsRegistry.nameIsTaken`): a capitalised name of letters and digits, nothing `window` answers, no name the
vault holds, and no class of ANY part of the partition, shipped or not (`window.FIZZYGUM_CLASSES_NOT_SHIPPED`, read by
`PartsRegistry.isAClassOfAPartNotShipped`) — so a name core's existence guards test (`Automator`) is refused where its
part is not shipped; writing `new Foo` first and adding Foo after is accepted. A world file's define is UNTRUSTED: only
the one-line grammar is accepted, vetted before anything changes (a class defined twice, a taken name, the page's own
class under another text or package, a package the build lacks, a superclass that will not stand), made at the load's
THIRD trip — after the parts and the reflective layer, before the teardown, all or none — and the load re-enters; a
refusal after it forgets what it made (P5); a page loading a world that does not define its made classes forgets them,
its confirm says so (P1); a define counts as applied when its class stands as made. Remove (`PackageRef.removeClass`)
is refused, its reason a greyed button's tooltip (`whyVerbDoesNotApply`, "<words>\n<reason>"; as built in UR1,
"<words>\n\n<reason>", said in a bubble at a press too: §5.7), while the build ships
the class, while it has an instance (a widget class's `instances`; a root class's by a world save at the press),
a subclass, or while another class's code names it as an identifier or a whole string (`Class.codeNames`, the lexer's
tokens); otherwise every tool standing on it is destroyed first, bin and shelf included
(`InspectorBrowserWdgt.destroyEveryToolOn`), then the one forget drops the global, the vault entry, its records and an
app singleton. Both a package's Classes list and a class's Subclasses list carry Add… (a prompt whose default is the
first free `NewClassN`) and Remove; nothing is chosen after either (P8). A member list now reads its rows again at a
code change (a field saved as a method reads "fn"), and `WorldWdgt.noteCodeChanged` walks the widgets STANDING when it
begins, each once (a row a list makes in the walk is not told; one it destroys before its turn is skipped). A
prompt's text field keeps its text's sideways scroll (`StringFieldWdgt.textScrollX`, the caret's clamp asking it): a
code change re-laid a field a long name had scrolled back to its edge, and the caret was laid out twice in one flush
(the revisits gate, at U9's first gauntlet; older than U9, reached by its test).
**Reviews**: Review A found the first name rule judged by what had LOADED (a person's own save refused on a fresh page
once a lazy example loaded), a package named `constructor` passing a check, a load that threw after its teardown
keeping a forgotten class's records, the package uncompared — all fixed (R1–R8); Review B found the new test failing
the build's unresolved-sends gate and four rulings with no check in a page — each now has one, every plant re-run on
the final build. **Filed**: duplicate and rename of a class (§11); a widget field holding a removed class makes every
save refuse; a removed app class's `world.appWindows` entry; an object's own member saved as a method re-reads only
its holder's list. **Evidence**: the suites after the final build failed
exactly the predicted picture, the new test's missing references and one test the walk's fix ported
(`macroInspectorEditTellsOnce`, its plant restoring the live-set walk); the recapture of exactly that set, mouse and
finger; the gauntlet and `fg homepage` (the landing line names them).

### UR1. The owner's rulings on the class verbs (1–1.5 days; L21–L26)

The owner's rulings of 2026-11-29, on the review page's part 10. (1) L21: the production smoke's new rule and its
plant. (2) L22: the object-lifetime check's new rule (a made-here vault text outliving its test) and its plant; the
inventory's `sourceVault.entries` exemption made true. (3) L23: a greyed band button's press shows its reason in a
bubble (every band, mouse and finger); U8's "silent" lines (its test, the menu sweep's disabled presses) ported. (4)
L24: a class made here lists no generated constructor. (5) L25: the refusal's words and its bubble's main text. (6)
L26: the tooltip's layout. Its research names every test and rig each item moves; the recapture is the predicted set.

### UR2. The owner's rulings on the code browser (1–1.5 days; L27–L32)

(1) L27: the code browser's window opens as wide as its columns need, within the desktop. (2) L28: its title. (3) L29:
its lists' default height (L13's 312 px stays for every other browser). (4) L31: the production smoke's third file
under its existing restored-inspector rule, with its plant. (5) L32: a desktop row for the code browser on the
production page (the desktop menu's parts and dev-mode questions as §5.12 reads them). L30 changes nothing. Every code
browser picture moves: the research names them.

### UR3. The owner's general rulings (1–2 days; L33, L34)

(1) L33: a submenu opens beside the row that opened it (the menu's own placement, every submenu of the system). (2)
L34: a text prompt opens with its default text selected, so typing replaces it. Both are general: the research names
every test that pictures a submenu or types into a prompt, and the macro verbs that answer a prompt (`replacing:`) are
re-read against the new default. The recapture is the predicted set, the difference page looked at first.

**Status (UR1, UR2, UR3): LANDED 2026-11-29, as ONE landing with U11 (the owner asked for fewer full checks).** As
built, by the loop's rulings Q1–Q17 (`Fizzygum-tests/.scratch/inspector-browser-loop/ur/PREP.md`) on the research's
defaults: every list states its verbs' state ONCE (`whyVerbDoesNotApply`; `verbApplies` derived), a greyed band
button's press says its reason in a bubble and runs nothing (`SimpleButtonWdgt`'s `whyDisabledQuery`; a stale band
reflects instead), the member editor's greyed Save too, and a greyed button's tooltip carries the reason as a second
paragraph within its column; a made class lists no generated constructor; "is a class already"; a message's sentence in
the rows' type, wrapping past its screen less a margin. The code browser opens as wide as its columns (measured from the
classes that build them, one label list per class), titled "Code browser — <last level>", five member rows tall, with
a desktop row in developer mode; submenus beside their row (flipped without room; the chooser rows keep their menu
open, and a chooser never offers a transient pop-up — a regression the first build had); a prompt opens selected, a
hand-off mid-typing does not. The production smoke loads a class-defining file and a fourth restored-inspector page;
the object-lifetime inventory catches a made class outliving its test. **Reviews**: Review A bent no shape for a
number; its items fixed (a stale band, one width statement, a lazy measure, the Save's reason); Review B found the lone
"all" not reflecting its band (fixed) and the desktop row unpressed on a lazy page (now a rig rule). **Evidence**: the
suites after the fixes failed on pixels only (44 tests, every one its ruled cause on the difference page); the
recapture of exactly that set, mouse and finger; the gauntlet and `fg homepage` (the landing line names them).

### U10. Finding by name: candidates for the owner (0.5 day, D7)

Two candidates on the real build patched at load (no source change), on the tasks round 4 found costly (a class in
another package; a widget's own `color`), gestures counted, at a desk and on a phone, by mouse and by finger: a
filter line at the top of a long list; a "Find…" prompt that jumps to a class or a member by name. On the review
page, then PARKED: the owner chooses, and the build is a unit of its own afterwards. Nothing is committed.

**Status: RULED 2026-11-29 (L36): B, "Find…", with prefix matching and Enter on one-line prompts — built as U12.** Was PARKED for the owner, 2026-11-29: Both candidates built on the real page as load-time patches and
measured: "open the class Point from the packages" (its 148th of 240) and "open a widget's own `color`" (its 252nd of
510 with Inherited) take 62 / 107 gestures at a desk today (28 / 117 on a phone), 8 with a filter line over the list
(a band of 52 px on every list; an inspector's member list then shows a row and a half; the field 18 px tall, under
the touch rule), and 7 with a "Find…" button at the end of the where-you-are band (a prompt for a name: a class, a
class and a member, or a member of the inspected object; a name shared by several classes opens a menu). On the
review page, part 12, with the owner's question: which, if either — and, if the filter, where the strip's room comes
from; if Find…, whether Enter presses a prompt's OK. Nothing committed; the patches stay in the loop's scratch.

### U12. Finding by name: "Find…" (1–1.5 days; L36)

The owner's ruling of 2026-11-29 on U10's two candidates (`Fizzygum-tests/.scratch/inspector-browser-loop/u10/`:
RESULTS.md, the prelude `candidate-find-prelude.js`, its pictures): build B. (1) A "Find…" button at the right end of
every browser's where-you-are band (a finger-sized piece, the touch rule), opening a text prompt for a name: in the
code browser a class name walks to its package › class, "Class member" on to › all › member; a bare member name with
no class chosen offers the classes that have it; in an object's inspector the name chooses a member, Inherited turned on
where only that hid it. (2) Names matched by PREFIX, case-insensitive: one match walks there; several open a menu of
them (each row a class, or a class and its member); none says so in a bubble. (3) Enter presses OK in every ONE-LINE
prompt (a prompt whose field holds one line: `PromptWdgt` and the save-as prompt), never in a multi-line one. Its
research names every test the band's new piece moves (every browser picture), every prompt test Enter reaches, the
macro verbs that answer a prompt, and the menu sweep's new rows; one new test (both pointers) for the walks, the menu
and the refusal, and one for Enter; the recapture is the predicted set. L17's folding trail is NOT part of it (a later
pass): on a phone the band then shows about two levels of the trail beside the button.

**Status: LANDED 2026-11-30.** As built, by the loop's rulings F1–F14 (`Fizzygum-tests/.scratch/inspector-browser-loop/u12/PREP.md`)
on the research's defaults (`u12/research/R12-REPORT.md`). ENTER: Enter and Shift+Enter in a ONE-LINE prompt's field
press its OK as a click does, and a transient prompt closes at once (`PromptWdgt.accept`, answering the caret's "accept"
escalation for a key only: an edit ended by a click away presses nothing, and a field of several lines keeps Enter for
its line break; F6). FIND…: every browser's trail ends, after its spring, in a "Find…" button — wording, the house's
36-px button in the 52 band, squeezing with a long trail — wherever its first step lists names, none on one text or on
nothing (`InspectorBrowserWdgt._offersFind`, which the band's reconcile reads too; F7); its press opens the one-line
prompt EMPTY (F6). The find (`findByName`) reads one word, or a class and a member separated by a space, "." or ">>",
and matches with case set aside: the names it IS first, the one of its own case where two cases stand, and only where
none, those it BEGINS (F1, F2). In the code browser, and in a browser on a package, one word is a class by its exact
name, else a member of the class stood on, else the classes it begins, else the members each defined class declares
as its own (F9, the order the owner ruled on, in place of F2's); in any other browser it is a member of the first step's
subject, read with no switch of its view (F12), and Inherited is turned on only where the standing list shows the name
with it on, a bubble saying so otherwise (F11). ONE thing found is walked to through the lists' own choice calls
(`ObjectListWdgt.chooseRowLabelled`, `MemberListWdgt.chooseMember`, the opener on a member's path `_chooseMemberThrough`):
a row its list has chosen and the next step follows is not pressed again, one chosen that nothing follows is
(`InspectorBrowserWdgt.showsAfter`, the one rule of a row chosen already), and every walk ends with its last level
revealed (`_revealLevel`, which a level's press shares; F4, F14); SEVERAL, up to `MOST_FOUND_LISTED` (40), a menu by the
hand titled "Which class?" or "Which member?", its rows the names as written (F8); none, or more, a bubble in the ruled
words (F13); nothing once the browser is destroyed. A LAZY part's class is named by the build's manifest
(`PartsRegistry.classNamesOfPart`, its one reader; `PackageRef.namesOfMyClasses`, a package's one statement of its
classes, which its Classes list reads too) and walked to once its part is in, through the tool's ONE wait for a part
(`InspectorBrowserWdgt.whenPartsAreIn`, which an object list's lazy row goes through too), acting at the arrival only
while nothing has changed — no later find begun, each step on its subject (F3, F10) — and a failed load says so in a
bubble under the same conditions. The toolkit gains `answerPrompt_InputEvents_Macro` (`pressingEnter`), the prompt half
`answerListVerbPrompt` now shares, `findByName_InputEvents_Macro`, `answerFindMenu_InputEvents_Macro` and the locator
`findButtonOf`. One budget moved: the layering gate's settling-call marker ceiling 18 → 19, dated (the trail's reveal is
private once a walk ends through it, and its `revealColumn` call carries the marker). **Tests**: `macroInspectorFindsByName`
(one shot, the find's menu) and `macroPromptEnterPressesOK` (assertion-only), both pointers, a plant per rule; three
ports — `macroInspectorTrailNamesAndRevealsEachLevel` and `macroInspectorOpensAThingInANewInspector` read a level as a
button pressing `revealTrailLevel`, and `macroCodeBrowserWalksPackageClassCategoryMethod` parks its pointer by meaning,
off Find…. **Rigs**: the menu sweep's Find… section (a root on each kind of first step that offers it, every row of the
match menu fired; one `SENTENCE_CASE_EXCEPTIONS` entry, that menu's rows) and parts-lazy-load's
`FIND_WALKS_TO_A_LAZY_CLASS`, each with its plants. **Reviews**: Review A found a class merely begun beating a member of
the class stood on (standing on RectangleWdgt, "close" walked to CloseIconButtonWdgt and dropped an open editor), a
find that waited for a part acting after the person had moved on, Inherited turned on where another toggle hid the
name, the view switched before matching, "chosen but not followed" seen at two levels of four, the wrong advice past
40 members — each fixed (F9–F14); Review B found the ruled order, the cap and a find in a browser on a package, a class
or a category pinned by no line, and a line that could not fail — each now has its line or its fixture, the plants
re-run on the final text. **Left**: L17's folding trail (Find… squeezes with the steps until it lands); typing in an
editor during a lazy find's wait changes no step, so the walk at the arrival can replace that editor (a short wait,
reached only on a lazy tree; filed). The "edit:" prompt a cropped text hands its typing to presses its OK on Enter too,
which no test drives (filed). **Evidence**: on the final source the suites fail exactly the set the prototype measured
before any edit (`u12/cp0/`, the same tests under both pointers, on pictures only) and the new test's missing
reference (`u12/fixa/`); the recapture of exactly that set, the gauntlet and `fg homepage` are the landing's (its line
names them).

### U11. Close (0.5 day)

1. `node scripts/derive-inspector-churn-set.js --write` from `Fizzygum-tests/`, its diff read (the tool's own
   BACKLOG item, an INVALID end on a no-picture test, is the owner's: if it still ends so, say so and leave the
   file).
2. Every doc of §7.4 true; `check-doc-narration` green.
3. `docs/BACKLOG.md`: this plan's section holds what the arc leaves open (§11, the decisions' filed halves, what
   the units filed); every line of `inspector-overhaul-plan.md`'s section that the new shape settles or changes is
   re-read (the widening's two lines; "A window does not honour its content's least size"; "A member editor has no
   visible 'open the value' control"; "A double-click in a list standing in no row"; "An inspector attached into a
   row"; "A row whose only inspector was picked up") and closed, re-worded or left, each by what is true now.
4. The review page finished and opened; the memory note; the final digest.
5. The plan STAYS in `docs/plans/` with its units ticked: the owner closes the arc.

**Status: LANDED 2026-11-29, with UR1–UR3.** (1) The churn-set derivation ran on the final build and still ends
INVALID on its known no-picture test (`macroEditMarkAndMenuRowOpenTheSameMember`, which fails the plant by design — the
BACKLOG item the owner holds), so `scripts/inspector-churn-set.json` is LEFT as it was; the run confirmed four tests to
add (`macroInspectorBodyStandsBelowItsLists`, `macroInspectorGreyedVerbsSayWhy`, `macroInspectorOpensInsideAPhoneDesktop`,
`macroInspectorOpensInsideATabletDesktop`) and one to drop (`macroInspectorColumnsScrollAndStopOnAColumn`), for whoever
next writes the file. (2) The docs of §7.4 true; `check-doc-narration` green. (3) BACKLOG: this plan's lines closed or
re-worded true, the overhaul plan's six re-read (two left, four re-worded), three filed. (4) The review page finished,
the memory note, the digest. (5) The plan stays here: the owner closes the arc.

---

## 7. Touch-lists (as of 2026-11-26; each unit's research re-derives its own before it edits)

The lists were derived by scanning code lines (spike S4, `spikes/s4-static.js` and `s4-static.json`; the earlier
research's test-by-test reading is `Fizzygum-tests/.scratch/inspector-columns/RESEARCH.txt` Q6, which quotes the
line each assertion stands on) and checked against the suite run of §4.5.

### 7.1 The SystemTests that touch the inspector: 48, declaring 67 screenshots

**The 21 with pictures of a member list** (`Fizzygum-tests/scripts/inspector-churn-set.json`: every shot of each
changes in U2, most again in U3, those on a class again in U7): `macroAddEditSaveRenameRemoveProperty`,
`macroAnalogClockInspectEdit`, `macroDuplicateComplexWidgetPaintsCleanly`,
`macroDuplicatedInspectorDrivesCopiedTargetOnly`, `macroDuplicatedInspectorsCloseIndependently`,
`macroInspectorChildrenViewWalksTheWidgetTree`, `macroInspectorCodePaneRunsAgainstItsSubject`,
`macroInspectorOpensOnAMember`, `macroInspectorDrillWidensItsWindow`, `macroInspectorRejectsDrops`,
`macroInspectorResizingOKEvenWhenTakenApart`, `macroInspectorScrollbarUnplugged`,
`macroInspectorShowsAValueAsCode`, `macroInspectorSplitMovesByDividerAndByButton`,
`macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways`, `macroMultilineTextInputScrollsWell`,
`macroNakedInspectorRendersResizesAndEdits`, `macroPickingUpPartsFromInspector`,
`macroResizingPristineInspector`, `macroSimpleDocumentHandlesInspector`, `macroWrappingTextFieldResizesOK`.

**The 27 others** (24 take no screenshot and must PASS once ported; three take pictures that show an inspector
window without a member list's rows deciding them: `macroClassEditShowsOnTheNextFrame` 11 shots,
`macroDrawingToolReachesEveryDrawingOfItsHolder` 1, `macroInspectorCutListSaysSo` 1):
`macroAStepThatThrowsStopsStepping`, `macroClassEditShowsOnTheNextFrame`,
`macroDrawingToolReachesEveryDrawingOfItsHolder`, `macroEditMarkAndMenuRowOpenTheSameMember`,
`macroEveryCodeChangeGivesBannedWidgetsAnotherChance`, `macroFormulaBarUndoStaysInItsEdit`,
`macroInspectorClassButtonShowsTheClassBesideIt`, `macroInspectorClassViewsListInstancesAndSubclasses`,
`macroInspectorCutListSaysSo`, `macroInspectorDuplicateCopiesAMember`, `macroInspectorEditTellsOnce`,
`macroInspectorEditsAClassPrototypeAsAClass`, `macroInspectorMemberClickOpensItsEditorBelowTheLists`,
`macroInspectorOffersOnlyWhatItsSubjectOwns`, `macroInspectorOnAClassShowsItsStaticsSource`,
`macroInspectorOnNonWidgetIsReadOnly`, `macroInspectorSaveOfAClassMemberRefusesCodeThatDoesNotCompile`,
`macroInspectorSaveRefusesCodeThatDoesNotCompile`, `macroInspectorShowsAnUndefinedFieldAsUndefined`,
`macroInspectorShowsTheFunctionItsSubjectHolds`, `macroInspectorTakenOutLeavesNoStraySplitter`,
`macroInspectorViewSwitchDropsWhatWasChosen`, `macroInspectorViewThatCannotBeBuiltLeavesItWhole`,
`macroPaletteBufferKeyNamesItsOwnCode`, `macroTextOwnCodeKeysTheCachesItRunsIn`,
`macroToolCodeSaveRefusesCodeThatDoesNotCompile`, `macroToolMemberThatCannotBeMadeErrsOnce`.

**What breaks a test, by mechanism** (a test may carry several; counts by a scan of code lines, a starting point):

| Mechanism | Tests | Unit that meets it |
|---|---|---|
| The editor found as "the row's next inspector" (`memberEditorFedBy`, `topMemberEditor`, the three code-pane verbs) | 36 | U1.6 (the locator asks the browser's sequence), then U2 (the body leaves the row) |
| A window read from a list by a `.parent` chain (`memberList.parent.parent.parent`, `row.parent`) | 20 | U1.6: a toolkit verb answers a list's window; the chains go |
| A row index (`inspectors()[1]`, `inspectors().length`) | 12 | U1.6 (the browser's sequence) |
| A class's prototype as the subject: its first view becomes its categories | 9 | U7 |
| The split between a list and its editor (`dragSplitControlBy`, `SplitGripWdgt`, `splitterBefore`) | 5 | U1 (a column divider sizes one column), U2 (list and editor are split by the browser's divider) |
| Asserted widths of a widened window, of traded columns | 6 (RESEARCH Q6 A) | U1: rewritten or retired, test by test |
| Buttons pressed by their text ("Add…", "Rename…") | the unit's research counts them | U3 |

`macroInspectorDrillWidensItsWindow` is retired (U1). `macroInspectorMemberClickOpensItsEditorBesideTheList` and
`macroInspectorClassChipShowsTheClassBesideIt` are renamed when what their names say stops being true (U2):
`macroInspectorMemberClickOpensItsEditorBelowTheLists` and `macroInspectorClassButtonShowsTheClassBesideIt`.

### 7.2 Product code outside `src/meta-tools/`

- `src/basic-widgets/Widget.coffee`: `inspect`, `inspectMemberToEdit`, **`spawnInspector`** (the opener: the
  browser's construction, its opening extent, `chooseMember`); `buildContextMenu`'s user-mode branch (U4's
  precedent); `buildBaseWidgetClassContextMenu` ("Inspect"), `_addEditCodeMenuEntry` ("Edit code").
- `src/WorldWdgt.coffee`: the desktop's "Inspect" row; `openFrameWith`; `noteCodeChanged`; `loadWorldSnapshot`
  (U5, U9). `src/basic-widgets/menu-system/MenusHelper.coffee` `popUpDevToolsMenu` (U7's "Code browser" row).
- `src/basic-widgets/TextWdgt.coffee` `inspectSelection`; `src/authoring/EditableMarkWdgt.coffee` `activated`.
- `src/StackElementsSizeAdjustingWdgt.coffee`, `src/LayoutChromeWdgt.coffee` (the kept press, the joined piece),
  `src/basic-widgets/ViewportWdgt.coffee` (read, extended by a subclass, not changed in what it does for others),
  `src/ListWdgt.coffee` (a row's menu question, U4), `src/SimpleButtonWdgt.coffee` and `src/ChipWdgt.coffee` with
  `src/Theme.coffee`'s `chip*` roles (U2), the icon appearances (U3).
- `src/meta/Class.coffee`, `src/serialization/SourceEditsRegistry.coffee`, `Serializer.coffee`,
  `Deserializer.coffee` (`_needsTheReflectiveLayer`, `_sectionSourceEditsProblem`, `loadWhatItNeeds`,
  `whyItCanNeverBeRestored`), `src/PartsRegistry.coffee`, `src/boot/source-vault.coffee` (U5, U7, U9).
- `src/macros/MacroToolkit.coffee` (the block "THE INSPECTOR'S TWO LOCATORS" and the inspector verbs around it; the
  window verbs that take a frame).
- Comments that describe the row's shape and must stay true: `src/PartsRegistry.coffee`, `src/Theme.coffee`,
  `src/LayoutChromeWdgt.coffee`, `src/StackElementsSizeAdjustingWdgt.coffee`, `src/basic-widgets/BackBuffer.coffee`,
  `src/ListWdgt.coffee`, `src/BinWdgt.coffee`, `src/boot/globalFunctions.coffee`.
- `buildSystem/`: `parts.json` (the `meta-tools` note), `check-stinks.js` (the `null-literal` sanction),
  `check-complexity-ratchets.js` (method ceilings and records re-keyed), `gates.js` and the new gate's five files
  (U5), `lib/call-sites.js` and `check-coffee-syntax.js` (read: they must see no difference).

### 7.3 Rigs, tooling and gates (`Fizzygum-tests/scripts/`; what each JUDGES stays as it is)

- **`serialization-roundtrip-headless.js`**: its inspector helpers assume the row (`R.memberListOf row`: "its
  first inspector's view"; `R.inspectorBeside`; `R.memberEditorBeside`: "the member editor standing in the
  inspector right of"; `R.chooseMember`); `insp.parent instanceof InspectorRowWdgt`; rows opened on class
  prototypes; `bootOfClass`, which reads the parse's results by position (U5). New expectations: U5, U7, U8, U9.
- **`menu-click-sweep-headless.js`**: `INSPECTOR_FIXTURES` (`InspectorRowWdgt[widget]`, `[class]`),
  `memberListOf`, `codePaneOf` (`row.inspectors()[1]`), `inspectorWindowWithAMemberChosen` (it asserts the row is
  the window's content, two inspectors, a splitter and a split button: nine roots hang on it),
  `inspectorWindowShowingChildren`, the member list's buttons driven by name, `PROMPTS_DRIVEN_FLOOR`; its self-test
  `menu-click-sweep-selftest-headless.js` (plants on a row's inspectors). New roots: the trail band, the body's
  place, the browser's divider and its tab (U2); the footer band (U3); the row that opens a new inspector (U4);
  the lists of U7 with their bands (U8, U9); the "Code browser" row.
- **`smoke-boot-headless.js`** (`fg homepage`): `inPageMakeInspectorFiles`, `inPageOpenInspectorFile` (a restored
  inspector on a class's prototype, its first view a member list, the editor "beside, in the row").
- **`staleness-census.js`**: `inspector-window`, `tool-inspector-window` (opened, then resized by its battery).
- `smoke-apps-headless.js` (counts inspectors by name), `parts-snapshot-load-headless.js` (a class key
  `class:InspectorRowWdgt`; U9's lazy-part case), `parts-lazy-load-headless.js` (U7's package loaded on its
  choice), `derive-inspector-churn-set.js` and `scripts/inspector-churn-set.json` (U11), `aim-census.js` (the
  inspector verbs by name), `pin-sweep-headless.js` (new widget classes are swept: none advertises a pin).
- The audit preludes name the inspector in comments only.

### 7.4 Docs that describe the inspector, and what each unit makes untrue

- `Fizzygum/src/macros/CLAUDE.md`, the bullet "One inspector tool — a ROW of inspectors": the 760 × 528 window and
  its row, "The first view is always the member list", the editor "there" beside the list, the widening and its
  374, `memberEditorFedBy` as "the inspector standing next after that list's own in its row", "An inspector's
  `parent` is its row and the row's the window", the split between two inspectors. `MACRO-PATTERNS.md` beside it
  (about fifteen passages: the `.parent` chains, "760 × 528 … its row 758 × 439", the widening's arithmetic).
- `docs/architecture/layout.md` ("A TOOL is composition the same way. The inspector (`InspectorRowWdgt`) is an 'x'
  division row…"); `widget-citizenship.md` (the inspector as an assembly of ordinary widgets);
  `visual-design-system.md` §4.2 (the 44 rule's worked split), §4.3 and its widget table (the row, the header with
  its `ChipWdgt`, the footer); `input-and-gestures.md` (the split button as a press-keeping control: the divider
  joins it); `viewports-and-planes.md` (the family, the contract); `lint-and-static-checks.md` (the sweep's
  inspector roots; the new gate's row in §3 and its rules in §3b); `build-and-packaging.md` §2 (the doors);
  `serialization-duplication-reference.md` §12 (the records); NEW `method-categories.md` (U5).
- `Fizzygum-tests/CLAUDE.md`, the `menu-click-sweep-headless.js` bullet ("each PART of an inspector in its place").
  The umbrella's and `Fizzygum/CLAUDE.md` state nothing of the inspector's shape.
- `docs/BACKLOG.md`, the earlier plan's section: the lines U11 step 3 names.

---

## 8. Central risks

| # | Risk | Mitigation, and when to stop |
|---|---|---|
| R1 | The scrolling row does not settle in the PRODUCT though it did in the prototype (the prototype overrode two measure queries on the inspector; the product states the width some other way) | U1.2's probe before anything else is built on it: 400 widths and heights, zero `RECALC_NONCONVERGENCE`, zero re-visits, the row's box equal to its measure. `fg revisits` and the `settle` leg hold it after. Two fix shapes falsified: PARK U1 with its patches; the prototype's override is then the known-good fallback to re-frame from |
| R2 | The kept press starves something that listened to it (a splitter inside a pane that scrolls, the halo's adjusters, "Edit layout") | U1.4 greps every `pressBegan`, every division stack inside a viewport, and runs the two halo tests that drag a splitter. If a reader exists, the press is kept in the column divider and its tab only |
| R3 | U1 moves pictures it claimed it would not | That claim is the unit's regression net, not a hope: a moved picture outside the named set is first read as a defect in the measure (the last column's slack, the body under the inspectors, the viewport's indicators) and fixed at its cause. Only a difference that is the target's own consequence, said in the LEDGER with its pixels looked at, is re-taken |
| R4 | The body out of the row loses what "the row's next inspector" gave for free: the reload with its undo step, `showsSubject`, the split button, the body painted once | U2.1 moves the rule of choice over the whole sequence first and proves the reload by a test (`macroInspectorBodyStandsBelowItsLists`); the body's place paints its own body (`InspectorBodyAppearance` asks the parent: the place answers) |
| R5 | A rule that reads a size its own effect changes (reframe 4) creeps back in: the split between lists and body, the default extent's clamp, the reveal | Every such rule is written from fields; U2.1's probe drags a window's corner through 400 heights and counts the split's moves (0 expected beyond the stack's own arithmetic) |
| R6 | A value subject in a snapshot is refused, or a copy of a browser shares what it should not | `MemberRef` already rides copies and saves as an ordinary object (the earlier plan's R6, retired by a real save and load); each new value gets the same expectation in the serialization rig in the unit that makes it. A refusal is answered by a declaration the class makes, never by a transient that loses the subject |
| R7 | Changing the parse changes a compiled byte, or a member's source string, and with it boot | U5.1's proof over all 560 classes BEFORE the build: every source string and every compiled class identical. `fg homepage` after the gauntlet. A difference stops the unit |
| R8 | The kept comments cost boot time or memory a person feels | Measured: about 14 ms and 4.4 MB on a page that builds every meta-object at boot; nothing on a production tree until the reflective layer loads. Re-measured in U5 by the same probe (`spikes/s1-*`) |
| R9 | The new gate's budget is treated as a wall, or the marker spreads as a new exclusion syntax | §5.10 says it in the gate's own header: it excludes nothing; its one number falls; a class B rule is met, never suppressed. The rubric registers the marker so an audit does not reword it |
| R10 | Categories assigned by agents are wrong in bulk | They are metadata: wrong ones break nothing. One agent reads a whole big class; a one-in-ten sample is judged; the owner sees them in the browser, which is the point of the arc |
| R11 | Recapture hides a real break: a ported macro that passes for the wrong reason | Each ported test's `intent` re-read against the port (Review B); every new assertion planted; the failing set equal to the prediction under each pointer |
| R12 | A class made at run time corrupts a load (U9) | The define record is replayed before the teardown, and a file that cannot define its class is refused with the desktop untouched; the rigs load such a file in a fresh page. U9 is last and parks alone |
| R13 | The pictures no longer match what the owner chose | Each unit a person sees puts its real pictures beside the prototype's on the review page BEFORE its gauntlet |
| R14 | Another arc is uncommitted in the same trees | §0.5 step 1: stop and ask |
| R15 | A phone held sideways gets no body, and someone "fixes" it by placing the body by the window's shape | Known and chosen (§5.2). The body's place is a setting, fixed as the browser is built (L2); a rule that moves it is in §10 |

---

## 9. Verification protocol

- **Static gates:** `/Users/davidedellacasa/code/Fizzygum-all/fg build` (every gate of `buildSystem/gates.js`, each
  gate's own bite-proof first).
- **Inner loop:** `fg presuite > /tmp/fg-presuite-run.log 2>&1` in the background, then
  `cat /tmp/fg-presuite.verdict`. For a unit that changes pixels or input, also the finger suite at dpr 1, from
  `Fizzygum-tests/`: `node scripts/run-all-headless.js --pointer=finger` (in the background, with a log).
- **One test:** from `Fizzygum-tests/`, `node scripts/run-macro-test-headless.js SystemTest_<name>` (add
  `--pointer=finger`, `--dpr=2`, `--browser=webkit`, `--all-logs` to read every assertion). It kills leftover
  headless browsers at its start: never beside another browser op.
- **A prediction, before a unit's suite:** the unit's set is written down first (§7.1 is the starting list). Where
  a unit's change can be stood in by a patch at load, run the suite under it as a prelude first
  (`node scripts/run-all-headless.js --prelude=/abs/file.js`): §4.5 did this for the whole shape.
- **A leak:** `node scripts/run-sequence-headless.js --pointer=<p> SystemTest_<new> SystemTest_<any>` on both
  pointers; zero `WORLD_INVENTORY_` lines.
- **One rig:** `fg menusweep`, `fg pinsweep`, `fg census`, `fg revisits`, `fg vmtruth`, `fg storage`, `fg graph`;
  the serialization rigs from `Fizzygum-tests/`: `node scripts/serialization-roundtrip-headless.js`, then
  `node scripts/serialization-file-roundtrip-headless.js`.
- **The pictures:** `fg diffpage <tests> --dprs=1,2 --out=<abs dir>`, every changed shot LOOKED at, before any
  recapture. Then, a build first, `fg recapture --auto --dprs=1,2`, then
  `fg recapture --auto --pointer=finger --dprs=1,2`, each ending `✅ RECAPTURE COMPLETE` on exactly the predicted
  tests. Never `fg recapture-inspector`; never an Automator version bump.
- **A test bites:** `--prelude=/abs/plant.js` on the single runner, one plant per rule of the test, under both
  pointers; the test fails on its own line, then passes with the plant removed. Plants are re-copied and re-run on
  the FINAL build.
- **Commit point:** `fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in the background (about 15 to 30 minutes), a
  peek at `/tmp/fg-gauntlet.verdict` at most every ten minutes. A leg that fails in its wave and passes its serial
  retry is a load flake only once its log shows nothing the unit touches.
- **The production tree:** `fg homepage` after the gauntlet of every unit that touches `src/meta/`, `src/boot/`,
  the build or a door into `meta-tools` (U1, U5, U7, U8 at least), then `fg build` to return to the dev tree. It is
  the only gate that restores an inspector, and replays class edits, on a production tree.
- **The docs gate:** `node /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/buildSystem/check-doc-narration.js`.

---

## 10. Rejected alternatives (do not re-attempt)

Each row was built on the real build and looked at, unless it says "by reading". The pages:
`Fizzygum-tests/.scratch/inspector-columns/compare/`.

| Alternative | Why rejected |
|---|---|
| Today's columns, each level a full column, the window widening itself | Round 1: refused at every size once packages and categories exist; one click behaves differently by where the window stands. The owner: "typically widgets don't expand on their own" |
| The same full columns as a plain scrolling set, the editor in the row | Round 1: refused at every size (about 1900 px of content; names cut at rest; the code a sliver). It was about to be built when the owner's doubt stopped it |
| LIGHT columns (plain name lists, the filters and verbs folded behind "Filter…" and "Edit…") | Round 2 and round 3's V4. The owner after round 3: "I don't want the 'light' columns": the Methods / Fields / Inherited toggles stay fleshed out |
| Categories and method groups as HEADINGS inside a list instead of a list of their own | Round 2. The owner after it: packages "DISTINCT FROM CATEGORIES, then methods / fields, and the body (so basically one more column)". Measured in round 3: the extra list lowered the gesture counts |
| The body placed by the window's shape (beside when there is room, below otherwise) | Rounds 2 and 3 (V1). A rule that reads a size its own effect changes moved the body 23 times in one drag before it was made to read a fixed quantity; and the owner chose "always below" |
| The body's place baked into the set | The owner after round 3: "don't bake this". Round 4 proved the setting costs the set nothing |
| "all" chosen as a class's list opens (round 3's V3) | Reaching a method in another category cost 8 gestures where "not chosen" costs 3; the owner chose "all" first and NOT chosen |
| A "fields" category; categories "public", "private", "class side" | The owner after round 4: "'fields' might be redundant as it's a filter in the next column"; "I had in mind more smalltalk-like categories e.g. 'initialization' 'accessing'" |
| Text footers on every list | Round 5: 236 / 372 / 383 / 585 px, the package list off a laptop screen |
| One footer band for the whole set, acting on the list last pressed in | Round 5: all four lists whole, but it costs every list a row and must name in words the list it acts on. The owner: "for footers, go with 2", every list its own |
| A pop-out button in every column's header | Round 5: it cannot open anything the original has not first chosen, so it always changes the original first. The owner: "ignore the pop-out button in the column's header" |
| A fixed two-pane inspector whose drill opens another window | Round 1: refused on small screens (a phone holds one window), and the path is lost. It survives as an ASK ("Open in a new inspector"), never as the default |
| The typed ">" between trail buttons | Round 4 measured it: ink 5 px tall, 12.5 px above the buttons' centre line, 9 px of space on its left and 52 on its right. The owner: "wildy uncentered and I think they are too small" |
| The class as a chip wearing the accent | The owner after round 3: "it looks like some kind of toggle" |
| Dropping columns off the left when the set is full | An inspector with unsaved typing would vanish on its own (the earlier plan's §10, unchanged) |
| A hand-written `_reLayout` for the browser's four cells | The prototype's holder had one because a patch at load cannot make a stack of foreign widgets; the product composes division cells (the earlier plan's reframe 3). By reading |
| The trading splitter kept between the set's columns | A row at its content's width has no spare to trade (`maxDimsPuttingMyLeadingEdgeAt` answers nothing unless there is spare); a divider there sizes one column. By reading (RESEARCH Q3) |
| Package and source folder written into each class as a comment | A second copy of what the build's part and the file's folder already say, which can disagree (the earlier plan's §11). The part is read from the vault |
| A member's category held in a table beside the source | The owner's frame (2026-11-24): the metadata lives in the ordinary source as comments, a lint holds it, an edit in the inspector keeps it right. A side table drifts from the file it describes. By reading |

---

## 11. After this plan (not part of its done-ness)

- **Writing an edit back to a `.coffee` file** (D4). A class's record now keeps what a file needs but three things
  (§5.9's limits: a class's in-body description, the tail after its last member, the order of statics among
  members); a text regenerated from the record and a way out of the page (a downloaded file) is its own plan.
- **Duplicate and rename of a class; remove of a class the build ships** (D2, §4.4 says what each needs: a rewrite
  of the references to the class's own name; every other class's code that names it; the tests and the build that
  name it).
- **The class side**: a class's statics as a second face of its column, their comments and categories already
  kept (§5.9), edits of a static recorded.
- **The rest of the tree's categories**: the gate's budget, falling (D1).
- **One marker per category per class** (methods grouped in the file): a whole-tree reorder; 629 comment lines say
  "above" or "below" and would go stale (§4.3).
- **Finding by name**: the owner chose U10's "Find…" (L36), built as U12 (§6 U12); the filter line over a list is not
  built, and the trail's fold (L17) is a later pass.
- **The final icons** of the four verbs (D11).
- **Senders and implementors**, as lists of member references (the earlier plan's §11).
- **The earlier plan's §11 items this plan does not touch**: views declared by a subject's own class; one
  footer-band mechanism; a touch-sized way to move every division stack's split.

---

## 12. What this plan overturns in `docs/plans/inspector-overhaul-plan.md`

Each is marked in that file, where it stands, "OVERTURNED 2026-11-26", with a pointer here. Until U1 and U2 land,
that plan's §5 is still the tool as built; each unit corrects THIS plan's §5 to the tool as built, and U11 leaves
both true.

| Its statement | What stands instead |
|---|---|
| Reframe 5: "Horizontal scrolling of the row is NOT free, and is not built… The row instead widens its window" | The row scrolls (reframe 3 here, §5.3); nothing widens itself |
| D4: a drill that does not fit widens the window, the inspectors narrowing past the desktop's edge | L1; U1 deletes `_widenMyWindowToFitNoSettle`, `_normalWidthOf` and what the trading needed |
| D9: the default window 760 × 528 | D5 here: 1000 × 808, clamped to the desktop |
| §10's row rejecting "A horizontally scrolling row" | Built (U1); the measurement that rejected it was of a plane that declared nothing |
| D16 and §11's table: a category is the source folder, a "family" a heading inside a list, each level a column beside the editor | L3, L4: a METHOD category is a list of its own between a class and its members; the editor stands below |
| §5.4 `InspectorRowWdgt` as the tool, with the rule of choice | §5.4 here: `InspectorBrowserWdgt` is the tool; the row is the set |
| §5.5: the class chip, `current: true` | §5.6 here: a plain button; `ChipWdgt` deleted |
| §5.6 and D7: Add… Duplicate… Rename… Remove as four text buttons under the member list | §5.7 here: the same four verbs as drawn icon buttons, on every list that has verbs |
| §5.10 and D11: the split's two controls, between the editor and its list | Unchanged in what they are (a divider for a mouse, a tab for a finger, one piece); they stand between the SET's columns, and size one column instead of trading. The split between the lists and the body below has the same two controls, turned a quarter (§5.4, decision D16) |

---

## 13. References

**In-repo (Fizzygum):** `docs/plans/inspector-overhaul-plan.md` (§0.3, §5, §8, §10, §11: the tool this plan
rebuilds, and the plan it overturns in part); `docs/architecture/` — `viewports-and-planes.md`, `layout.md`,
`input-and-gestures.md`, `widget-authoring-guidelines.md`, `lint-and-static-checks.md`,
`serialization-duplication-reference.md`, `visual-design-system.md`, `build-and-packaging.md`,
`layering-naming-convention.md`, `immutable-value-classes.md`, `constructor-and-parameter-conventions.md`,
`widget-citizenship.md`; `docs/BACKLOG.md`; `src/macros/CLAUDE.md` and `MACRO-PATTERNS.md`.

**In-repo (Fizzygum-tests):** `CLAUDE.md`, `DETERMINISM.md`, `.claude/skills/author-macro-test/`,
`scripts/inspector-churn-set.json` and `scripts/derive-inspector-churn-set.js`.

**The prototypes and the handoff (gitignored, authoring machine):**
`Fizzygum-tests/.scratch/inspector-columns/` — `DECISIONS.md` (the owner's words, what was measured, what was stood
in), `LEDGER.md`, `RESEARCH.txt` (the product's facts with their lines, as of 2026-11-25),
`compare/REPORT.txt`, `compare/index.html` and `round2.html` … `round5.html` (the pages the owner looked at),
`compare/COUNTS.md` … `COUNTS-5.md`, `compare/COLD-READ.txt`, `compare/probes/patches/` (`scroll.js` the set as a
plane; `shape6.js` the rest points; `round4.js` the body's place, the trail, the class button; `round5.js` the
footers, the menu row, Cmd-click), `compare/probes/hazards.js`.

**The spikes of 2026-11-26 (gitignored, authoring machine):**
`Fizzygum-tests/.scratch/inspector-browser-loop/spikes/` — `S1-REPORT.md` (the meta-object), `S2-REPORT.md` (the
tree's methods, the marker), `S3-REPORT.md` (class-level verbs, run), `S4-REPORT.md` and `PREDICTION.md` (the whole
shape as a prelude, and the suite under it), each with its probes beside it.

**The loop:** `Fizzygum-tests/.scratch/inspector-browser-loop/BRIEF.md`, `LEDGER.md`, `LOOP-PROMPT.md`.

**Memory** (`~/.claude/projects/-Users-davidedellacasa-code-Fizzygum-all/memory/`): inspector-scrollable-columns,
inspector-followups-2026-11, inspector-overhaul-plan, ask-before-commit-push, plan-on-fable-execute-on-opus,
touch-workable-controls, local-html-for-visual-reviews, clean-minimal-uniform-architecture,
ratchets-must-not-dictate-design, dont-let-recapture-churn-dictate-design, plans-must-be-fully-self-contained,
no-conclusions-before-evidence, loaded-file-trust-and-backlog-bar.

---

## BACKLOG detail (open items)

(Each unit files here what it leaves open, under a heading equal to its BACKLOG line's bold title.)

### The set can rest off a column edge after its edges move

Filed by U1 (2026-11-26). The set's scroll rests on a column's left edge after every stroke, notch, bar write and reveal
(`InspectorRowViewportWdgt`), but a change that MOVES the edges under a still offset leaves the offset where it was: a window
narrowed while the set stands at an end no column edge marks (its last column wider than the view), a divider's drag of a
column left of the view or at the far end, a view picked out of a column left of the view (the column falls to its bands'
width). The view then starts mid-column until the next notch or stroke rests it. Resting the offset at every arrange would
also stop a stroke mid-drag; the shape is a rest after such a change, asked of the fields the rest points are read from.

### A double-click on a member in the set's rightmost column can miss

Filed by U1 (2026-11-26), to close with U2. A double-click is recognised only when both clicks meet one widget
(`ActivePointerWdgt`, its double-click recogniser). While the body stands beside the lists (U1), a member's first click
adds its editor as a column; when the set must scroll to show it, the reveal moves the set under the pointer, and the
second click meets another widget: the member's value is not opened (in the default window, inspecting a rectangle and
double-clicking `constructor`, then `__super__` in the second column). Only a member list has a double-click action
(`inspectMemberValue`). U2 puts the body below the lists, so a member's first click adds no column and nothing scrolls;
U2's test of the body below proves the double-click, and U2's research weighs the residue (a choice that removes columns
lets the clamp slide the chooser).

### A trackpad's sideways swipe moves the set a column per wheel event

Filed by U1 (2026-11-26). A sideways notch moves the set one rest point whatever its size (`InspectorRowViewportWdgt._wheelTravelX`,
the sheet's precedent: `SimpleSpreadsheetWdgt.scrolledBy`). A trackpad's swipe is many small wheel events, so a gentle swipe
moves a column per event and races across the set. No notch accumulator exists in the house; it would serve the sheet too.

### Under a finger a tooltip comes up after a tap

CLOSED 2026-12-26 by docs/archive/tooltip-declared-affordance/tooltip-declared-affordance-plan.md (U1): a finger is shown no tooltip.

Filed by U3 (2026-11-27; Review A's B2, verified in the code). A pointer entering a widget that carries a `toolTipMessage`
starts the tip's countdown (`ActivePointerWdgt._dispatchEventsFollowingMouseMove` → `Widget.startCountdownForBubbleHelp` →
`ToolTipWdgt.createInAWhileIfHandStillContainedInWidget`, a 500 ms timer), and a finger enters at its touch-down
(`processPointerDown` runs the move pipeline for the down's own position). The pending timer is cancelled only by a
widget added to the world (`Widget._addNoSettle` → `ToolTipWdgt.cancelAllScheduledToolTips`, which is why a press that
opens a prompt or a menu shows no tip) and by a world's reset; the touch-up's `_dissolveHoverStateOfTouchStroke` takes
down the tips SHOWN (`world.destroyToolTips`) and leaves the pending one. When it fires,
`ToolTipWdgt.createBubbleHelpIfHandStillOnWidget` asks only whether the widget is in the world and the hand's LAST
position inside it, which a lifted finger leaves there, so the tip opens over the control about 500 ms after the tap,
with no pointer on the glass, and stays until the next press. It is reached by a tap whose press adds nothing to the
world: a member list's Remove, a disabled button that names no `whyDisabledQuery` or whose press finds no reason (a
stale band, which it has reflect), and every other tooltipped control of that kind. The band of verbs says its words
only by tooltips (§5.7), so it shows there most.

Logged beside it by U9 (its ruling P3), and settled by UR1 (L23): a disabled verb's REASON was said only by its tooltip,
so a finger read it only by the late tip this item describes. As built in UR1 a press on a disabled verb says that
reason in a bubble beside the hand (`SimpleButtonWdgt._answerMyDisabledPress`, §5.7), so a finger's tap reads it, and
the bubble, a widget added to the world, cancels the pending tip (`Widget._addNoSettle` →
`ToolTipWdgt.cancelAllScheduledToolTips`): a tap on a greyed verb that says why raises no late tip. A fix of this item
takes nothing from a finger that the bubble does not give it.

### A member list keeps a band a dev-mode Destroy destroyed

Filed by U3 (2026-11-27; Review A's B3, verified in the code). In developer mode a click for a menu on a verb button
opens the hierarchy menu, which lists the band (`Widget.getHierarchyMenuWidgets`: nothing hides a `BandWdgt`), and every
widget's menu there ends in "Destroy" (`fullDestroy`). Destroyed, the band leaves the list and holds no buttons
(`Widget._destroyNoSettle` empties its children), but `MemberListWdgt.verbsBand` still names it: the list has no
`_reactToChildRemoved`. So a live list retains a destroyed widget, and every later choice, re-filter, reload or member
step asks it to reflect its verbs (`reflectVerbs` over no buttons, so nothing shows). `cutNoticeBand` is kept the same
way; the list's rebuild already reads both only while the list is their parent (`band?.parent is @`).

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

- [x] U1: the set of columns scrolls sideways and stops on a column, and the tool is a browser that owns the rule of choice; the window widening itself and the trading of width between columns deleted (§5.3, §5.4). — CLOSED 2026-11-26 (inspector-browser loop, U1): `InspectorBrowserWdgt`, `InspectorRowViewportWdgt`, `InspectorColumnDividerWdgt`, the set as a viewport's plane; the widening and the trade deleted (§6 U1, its Landed paragraph).
- [x] U2: the body below the lists as a setting of the browser, the where-you-are band, the default window, the class named by a plain button (§5.4 to §5.6, §5.13). — CLOSED 2026-11-27 (inspector-browser loop, U2): the body below, the trail, the class button, the clamped window, the held scroll (§6 U2, its Landed paragraph).
- [x] U3: every list its own footer of drawn icon buttons, each verb absent, disabled or enabled by one rule; the four marks are placeholders (§5.7). — CLOSED 2026-11-27 (inspector-browser loop, U3): the member lists' band of drawn icon buttons, one seat for what a member step changes; U3.2 (the object lists') PARKED (§6 U3, its Landed paragraph).
- [x] U4: "Open in a new inspector" by a menu row and by Cmd-click (§5.8). — CLOSED 2026-11-27 (inspector-browser loop, U4): the capability, the row in both modes, Cmd-click, one gesture opening apart once, D12's landing (§6 U4, its Landed paragraph).
- [x] U3.2: the Children list's verbs — RULED 2026-11-27 (L15): Duplicate beside the original in its parent, Remove the menu's Delete into the bin, in developer mode; the Instances list none. With L16 (a browser with no column hides its strip) (§5.7, §5.4) — CLOSED 2026-11-27 (inspector-browser loop, U3.2): a Children list's band in developer mode, Duplicate by the rule next place / free copy / none, Remove the menu's Delete, the strip hidden with no column (§6 U3.2, its Landed paragraph).
- [x] The build's shared method-header matcher misses 7 real methods (fizzytiles: `name:(…) ->` with no space; a header continued by a backslash): the ten gates grouping code into methods never read those bodies — RULED 2026-11-27 (L19): fixed in its own change, before U5 (plan §6 U5). — CLOSED 2026-11-27 (inspector-browser loop, UM): both matchers read `: *`, the guard four shapes, its self-test, the six steps it revealed `_`-tiered (§0.4 L19, lint §6b).
- [x] U5: the meta-object keeps a class's comments and its methods' categories, edits and snapshots keep them, and a build gate holds the `#:` marker (§5.9, §5.10). — CLOSED 2026-11-28 (inspector-browser loop, U5): the parse, the edits, the records, the marker gate (§6 U5, its Landed paragraph).
- [x] U6: the 64 classes a person opens first get their categories, as marker comments only (decision D1). — CLOSED 2026-11-28 (inspector-browser loop, U6): 87 classes by D1's own words, every instance method categorised, the budget 520 → 433 (§6 U6, its Landed paragraph).
- [x] U7: the code browser: packages, classes, method categories, a class's comment, a member's comment above its code, and its opener in the Dev tools menu (§5.11, §5.12). — CLOSED 2026-11-28 (inspector-browser loop, U7): Fizzygum 1aa3a706, Fizzygum-tests 9489689a4; as built in §6 U7's status paragraph.
- [x] L20 (granted 2026-11-28): the production smoke refuses a world file whose class record names a malformed category, at the load's re-entry on a production tree, with its plant. — CLOSED 2026-11-28 with U7: the smoke's `MALFORMED_CATEGORY_REFUSED`, planted by `CATEGORY_REFUSAL_OFF`.
- [x] Filed by U7's gauntlet: a text stamped into a drawing during a slow cycle can keep block glyphs for good (SWCanvas). — CLOSED 2026-11-28 (the loop's unit US, the owner's instruction "reproduce, investigate, root cause, fix"): the release that would stamp cold text waits for its letters (`Fizzygum-tests/DETERMINISM.md` §3q).
- [x] U8: the verbs of categories (add, rename, remove an empty one) and a method moved to another category (§5.14). — CLOSED 2026-11-29 (inspector-browser loop, U8); as built in §6 U8's status paragraph.
- [x] U9: the verbs of classes: add a class or a subclass, remove a class made at run time, and a world's load defining the classes its file made before anything is torn down (§5.14, decision D2). — CLOSED 2026-11-29 (inspector-browser loop, U9); as built in §6 U9's status paragraph.
- [x] UR1–UR3: the owner's rulings of 2026-11-29 (L21–L34) — the class verbs' follow-ups, the code browser, submenus beside their row and prompts selected. — CLOSED 2026-11-29 (inspector-browser loop, one landing with U11); as built in §6 UR3's status paragraph.
- [x] U11: close — the churn set re-derived, the docs true, this file's lines re-read, the review page. — CLOSED 2026-11-29 (inspector-browser loop, with UR1–UR3).
- [x] U12: finding by name, the "Find…" prompt (RULED 2026-11-29, L36, U10's choice): a button at the end of every browser's where-you-are band, names matched by prefix, a menu where several match; Enter presses OK in every one-line prompt (§6 U12). — CLOSED 2026-11-30 (inspector-browser loop, U12); as built in §6 U12's status paragraph.
- Noted, not queued (U5, low and reached by no gesture): a malformed category on a LEAN tree is not refused (no meta-system there) and rides the registry into a later save, which a dev page then refuses whole — reached only by a hand-made file.
- Noted, not queued (U5): a record the replay refuses stays in the loaded world's registry, so every later save carries it and every load says it "cannot re-apply", blaming the build — reached only by a hand-made or older file.
- Noted, not queued (U5): the notice for a member still running after a load (`pageMembersStillRunning`, `_lastRecordSays`) judges sources only, so it says the member "did not return to its source" when only its notes stayed away.
- Noted, not queued (U5, for U7): split-after-join is not the identity for a source that opens on an empty line then a `#` line, or whose first line is a comment (join-after-split is).
- Noted, not queued (U5): a `###` block between members reads as STASH_HOLDS_CODE (a stated limit; its advice row says so).
- [x] §11: packages, categories, families of members and comments in the inspector — a plan of its own, authored after U2 lands (owner, 2026-11-24) — CLOSED 2026-11-26: this plan is that plan (moved from the `plans/inspector-overhaul-plan.md` section; the work itself is this plan's units, each with its own line).
