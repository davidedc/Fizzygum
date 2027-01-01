# One `ShortcutWdgt`: a referent says what its shortcut does

> **COMPLETE 2027-01-01.** Executed the same day it was authored, as one unit, §3 only; §12 stays a
> follow-up on the owner's word. What follows is the plan as written; **As built** says where the
> code answered differently. It took up item 3 of the unification survey's small tidy-ups
> (`docs/plans/unification-survey-plan.md`, §14).
>
> **Mandate.** Complete removal of the three per-kind shortcut classes and of the seam that
> picks one of them. Nothing a person sees changes, but for the two small consequences §3.4
> names, which the owner has been shown.
>
> **As built.**
> - The shape of §3 held; every count of §1 measured the same again.
> - Besides the budget §4.9 foresaw (unstated scripting-API classes, 39 to 38), two method ceilings
>   rose, each with its dated reason: `Widget` 423 to 425 (`artOfMyShortcut`, `shortcutPressed`) and
>   `FrameWdgt` 178 to 179 (three questions in, two overrides out).
> - `ShortcutWdgt` declares `alwaysInEditMode: false` at class level, which a field written at
>   construction owes and `Widget` does not declare.
> - A script's press answer (`shortcutToMyWindowPressed`) takes no argument: the gate on call
>   arguments refuses one nobody reads.
> - Of §7's four pictures ONE moved (`macroCodeBrowserWalksPackageClassCategoryMethod`, 7 px of the
>   class list), and one test §7 did not foresee: two pictures of
>   `macroDuplicatedInspectorDrivesCopiedTargetOnly`, the scroll thumb of a member list 1 px higher,
>   because every widget inherits two members more. Proven by a plant: with the two members hidden
>   from the lists, the old pictures pass. The owner approved its recapture.
> - The menu sweep's distinct pairs went from 1107 to 1106: three class names became one, and the
>   "attach to" rows, one per widget standing in the world, shifted. Every other pair is the same.
>
> **Baseline.** Authored on Fizzygum `6e5e14f0` and Fizzygum-tests `378afb1648`.
>
> **Labels.** MEASURED: the authoring session ran a command on that tree. READ: it read the
> code. UNVERIFIED: a hypothesis this plan's first steps must test. Line numbers drift: the
> method name or the quoted code is the authority; grep it before trusting a number.

---

## 0. Orientation

Fizzygum is a CoffeeScript GUI framework drawn on one canvas. The workspace holds three sibling
repositories: `Fizzygum/` (sources and the build), `Fizzygum-tests/` (the SystemTests and the
rigs), `Fizzygum-builds/` (generated). Read `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md`
before anything else; every command goes through the workspace's `fg` wrapper, called by its
absolute path.

**The arc before this one.** The survey's fourteen small tidy-ups closed on 2027-01-01: eight
done, two needing nothing, four not taken (its §14 has the table). Item 3 was among the four,
judged real but small. The owner then asked for it.

**The item in one sentence.** A desktop icon that stands for another widget (a shortcut) is one
of three classes, picked by the widget it stands for; this plan makes it one class, which asks
that widget what its icon shows and does.

**The reframe.** The three classes do not differ in what a shortcut IS. They differ in three
facts about the REFERENT: what picture stands for it, what a press on its icon does, and
whether its icon takes a drop. The referent already answers the first (`representativeIcon`)
and already picks the class. So the classes are a second place those facts are written.

---

## 0.5 Cold-execution protocol

1. Read the two `CLAUDE.md` files, then this plan whole.
2. Run `<umbrella>/fg status`: both repositories clean, the build fresh or rebuilt.
3. Re-measure §1 with its commands. If a count differs, read the code again before going on.
4. Do §4 to §9 as ONE unit (one commit in each repository), closed on `fg presuite`.
5. Then the legs §8 names that the presuite does not hold, then `fg homepage`, then one
   `fg gauntlet`.
6. **Commit only on the owner's word, and never push without it.** Present the summary and the
   commit messages, and wait.
7. Stop and report, changing nothing further, in the cases §10 lists.

House rules that bind every step: `undefined` is the one absence value; one class per file,
the file named as the class; no mixins; a widget invalidates only itself; edit only
`src/**/*.coffee` and the tests repository's sources, never `Fizzygum-builds/`; never
`git stash`; a macro source is CoffeeScript inside a JavaScript template literal (no backtick
in it, backslashes doubled); LOOK at every picture that moves before recapturing it, cropped to
its changed box; a plant that PASSES means an unproven claim or redundant code; no saved file
of an older version needs to load (the owner's standing rule: no backward compatibility).

---

## 1. Today, exactly

**The classes** (READ; `wc -l src/*ShortcutWdgt.coffee`):

| Class | Lines | What it holds beyond its base |
|---|---|---|
| `ShortcutWdgt` (base, extends `DesktopLinkWdgt`) | 179 | the reference edge (`referencedWidget`), the arrow contract (`representsContents`), the icon assembly, the copy and restore halves, the sever, and the bring-up ritual (`_bringUpReferencedWidget`, `_bringUpReferencedWidgetNow`) |
| `DocumentShortcutWdgt` | 18 | `_activateMyTile`: a press brings the referent up. Nothing else. |
| `FolderShortcutWdgt` | 35 | the same `_activateMyTile`, word for word; `_defaultInnerIcon` (a bare `FolderIconWdgt`); `_acceptsDrops: true`; `alwaysInEditMode: true`; `_reactToChildDropped` (files the dropped widget into the folder) |
| `ScriptShortcutWdgt` | 34 | `_activateMyTile`: a press RUNS the script (`@referencedWidget.contents.doAll()`); `_defaultInnerIcon` (a bare `ScriptIconWdgt`); a menu row "Edit script" whose action `editScript` brings the window up |

**The seam that picks the class** (READ; `grep -rn "_buildShortcutWidget\|specialFrameReferenceShortcut" src`):

- `Widget._buildShortcutWidget` builds a `DocumentShortcutWdgt`.
- `FolderWindowWdgt._buildShortcutWidget` builds a `FolderShortcutWdgt`.
- `FrameWdgt._buildShortcutWidget` asks its content (`specialFrameReferenceShortcut`), which
  only `ScriptWdgt` answers, with a `ScriptShortcutWdgt`; else `super`.
- `FrameWdgt.createReference` (the menu's "Create shortcut" on a window) is overridden ONLY to
  ask the same question; for a script window it builds, adds and sizes the shortcut itself,
  and for any other content it calls `super`.
- `FolderWindowWdgt.createReference` is overridden too: it builds through its seam, adds by
  the public `add`, sizes, raises.
- The base path (`Widget.createReference` → `_createReferenceNoSettle`) first looks for a
  shortcut to the same referent already standing in that place and answers it
  (`isShortcutTo`), so it never makes a second one there.
- One source builds a subclass by name outside the seam: `DemoMenus`' "Welcome" icon
  (`new DocumentShortcutWdgt wm, "Welcome", icon: (new WelcomeIconWdgt), representsContents: true`).

**Facts the design rests on** (READ):

- The referent ALREADY answers its picture: `FolderWindowWdgt.representativeIcon` is a
  `FolderIconWdgt`, `ScriptWdgt.representativeIcon` a `ScriptIconWdgt`, and
  `FrameWdgt.representativeIcon` forwards to its content. The base shortcut wraps that picture
  in the document page (`new GenericObjectIconWdgt @referencedWidget.representativeIcon()`);
  the folder's and the script's subclasses show it bare.
- `_acceptsDrops` and `alwaysInEditMode` are plain fields read off the instance
  (`Widget.wantsDropOfChild` is `@_acceptsDrops and not @sitsInViewModeContent()`;
  `Widget.sitsInViewModeContent` and `FrameWdgt` read `alwaysInEditMode`). Neither reader asks
  whether the field is the instance's own. `Widget` declares `_acceptsDrops: false`, and
  `enableDrops` / `disableDrops` write it on the instance.
- A press reaches `_activateMyTile` through `WidgetHolderWithCaptionWdgt.activated`, which
  decides tile or plate.
- `ScriptShortcutWdgt.editScript` is reached by no SystemTest (MEASURED:
  `fg whoruns ScriptShortcutWdgt.editScript` answers 0); only the menu sweep fires it.

**Who names the subclasses** (MEASURED; whole-token greps, reference assets and scratch left out):

| Name | `src` | rigs (`Fizzygum-tests/scripts`) | test directories | living docs |
|---|---|---|---|---|
| `DocumentShortcutWdgt` | 3 mentions | 0 | 1 | 3 |
| `FolderShortcutWdgt` | 5 | 18, in 6 files | 8 | 4 |
| `ScriptShortcutWdgt` | 6 | 7, in 2 files | 2 | 2 |

Re-measure: `grep -rnw "DocumentShortcutWdgt\|FolderShortcutWdgt\|ScriptShortcutWdgt" <dir>`.
The harness sources name none.

**Pictures** (MEASURED 2027-01-01, a suite run under an instrument that lists, at every
screenshot, each text widget naming a subclass or its derived words "document shortcut",
"folder shortcut", "script shortcut"): no picture SHOWS any of them. Three tests hold the three
class names in rows of the code browser's list of core's classes, scrolled out of view:
`SystemTest_macroCodeBrowserMakesAndRemovesAClass` (one picture),
`SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod` (one),
`SystemTest_macroFindInCodeFromASelectedName` (two).

---

## 2. Why it is shaped this way

The three classes come from the icon desktop's first design, one class per kind of thing on
it (`docs/plans/reference-widgets-plan.md` has the table of their older names). A later
campaign removed the type tests from the creation paths by moving the CHOICE to the referent
(`_buildShortcutWidget`, `specialFrameReferenceShortcut`), and the arrow contract moved the
icon's assembly into the base. What was left in each subclass is what §1's table shows: a
press, a picture, and for the folder a drop.

---

## 3. The shape

### 3.1 The argument

A shortcut holds its referent for its whole life and can ask it. Three facts about the
referent decide what its icon shows and does, and each has one natural owner:

| Fact | Default (`Widget`) | A folder's window | A script's window |
|---|---|---|---|
| The picture on its shortcut | its representative icon on the document page | its representative icon, bare | its representative icon, bare |
| A press on its shortcut | it comes up beside the shortcut | the same | its script runs; a menu row on the shortcut brings the window up |
| A drop on its shortcut | not taken | filed into the folder | not taken |

So the shortcut asks, and the class per kind goes, with the seam that picked it. A new kind of
referent then says what its icon does by answering a question, where today it needs a class
and an override of the seam.

### 3.2 The protocol the shortcut asks of its referent

Names are proposals; §10 says when one may change. Defaults stand on `Widget`, in its
`#: shortcuts` category.

1. **The picture.** `Widget.artOfMyShortcut: -> new GenericObjectIconWdgt @representativeIcon()`.
   `FolderWindowWdgt` answers `@representativeIcon()`. `FrameWdgt` asks its content
   (`@contents?.artOfMyWindowsShortcut?()`), else `super`; `ScriptWdgt` answers
   `@representativeIcon()` there. `ShortcutWdgt._defaultInnerIcon` becomes
   `@referencedWidget.artOfMyShortcut()`; a caller's `opts.icon` still replaces it.
2. **The press.** `Widget.shortcutPressed: (shortcut) -> shortcut.bringUpReferencedWidget()`.
   `FrameWdgt` asks its content (`shortcutToMyWindowPressed`), else `super`; `ScriptWdgt`
   answers by running itself (`@doAll()`). `ShortcutWdgt._activateMyTile` returns on a double
   click, says "The referenced item\nis dead!" for a destroyed referent (both paths say it
   today), and otherwise calls `@referencedWidget.shortcutPressed @`.
3. **The drop.** Only a folder's window answers `_fileDropOnMyShortcutNoSettle: (dropped)`,
   holding today's body of `FolderShortcutWdgt._reactToChildDropped` with `@contents.contents`
   for `@referencedWidget.contents.contents`. `ShortcutWdgt._reactToChildDropped` calls it
   through `?`. A shortcut whose referent answers it is built with `_acceptsDrops` and
   `alwaysInEditMode` true, set once in the constructor as own fields (they ride a copy and a
   save, as `representsContents` does); any other shortcut leaves both as its base has them.
4. **The menu rows.** `ShortcutWdgt.addWidgetSpecificMenuEntries` calls `super`, then
   `@referencedWidget.addRowsToMyShortcutsMenu? @, menu`. `FrameWdgt` forwards to its content;
   `ScriptWdgt` adds the line and the row "Edit script", whose target is the shortcut and whose
   action is `bringUpReferencedWidget`.

`ShortcutWdgt.bringUpReferencedWidget` is today's `_bringUpReferencedWidget` made public: it is
then called from outside its class (the default press, the menu row), which is the shape the
settle-tier rules ask of a person's act.

### 3.3 What goes

- `DocumentShortcutWdgt.coffee`, `FolderShortcutWdgt.coffee`, `ScriptShortcutWdgt.coffee`.
- `FolderWindowWdgt._buildShortcutWidget`, `FrameWdgt._buildShortcutWidget`,
  `ScriptWdgt.specialFrameReferenceShortcut`, and `FrameWdgt.createReference` (its only job was
  to pick the class). `Widget._buildShortcutWidget` stays as the one builder
  (`new ShortcutWdgt @, referenceName, representsContents: opts.representsContents`).
- `FolderWindowWdgt.createReference` STAYS as it is (it differs from the base in more than the
  class: it adds by the public `add` and never reuses a shortcut); it now builds the one class.
- `ScriptShortcutWdgt.editScript`.

### 3.4 The two things a person could notice (shown to the owner)

1. **A developer's menus name every shortcut "Shortcut".** A row that stands for a widget reads
   its name from its class (`Utils.derivedColloquialName`): today "Document shortcut", "Folder
   shortcut", "Script shortcut". No picture of the suite shows one.
2. **"Create shortcut" twice on a script window.** Today the second makes a second icon; every
   other window answers the icon it already has in that place. With its override gone, a script
   window does as the others.

---

## 4. The source edits (Fizzygum)

Read each file before editing it; the Edit tool, never a blanket script.

1. `src/ShortcutWdgt.coffee`: `_defaultInnerIcon`, `_activateMyTile`, `_reactToChildDropped`,
   `addWidgetSpecificMenuEntries`, the two fields' setting in the constructor, and the public
   `bringUpReferencedWidget` (§3.2). Its header gains a paragraph saying that the referent
   answers the picture, the press, the drop and the extra rows. ⚠ The constructor takes
   `@referencedWidget` and `@title` as `@` parameters; set the two fields AFTER `super`, guarded,
   so a shortcut that takes no drop writes nothing over its base's default.
2. `src/basic-widgets/Widget.coffee`: the two defaults (§3.2, 1 and 2) beside
   `representativeIcon`; `_buildShortcutWidget` builds `ShortcutWdgt`; its comment and
   `createReferenceAndClose`'s no longer name subclasses.
3. `src/FolderWindowWdgt.coffee`: `artOfMyShortcut`, `_fileDropOnMyShortcutNoSettle`; its
   `_buildShortcutWidget` goes; `createReference` keeps its body.
4. `src/FrameWdgt.coffee`: the three forwards to its content (picture, press, rows);
   `createReference` and `_buildShortcutWidget` go, with their comments.
5. `src/ScriptWdgt.coffee`: the three answers; `specialFrameReferenceShortcut` goes; the
   comment over `doAll` names the press without a class.
6. `src/demos/DemoMenus.coffee`: the "Welcome" icon is a `ShortcutWdgt`.
7. `src/DesktopLinkWdgt.coffee`, `src/icons/ScriptIconAppearance.coffee` and
   `src/macros/MACRO-PATTERNS.md`: comments that name a subclass (grep §1's three names until
   the sources hold none; a comment naming `ShortcutWdgt._defaultInnerIcon` stays true).
8. `git rm` the three files.
9. `buildSystem/check-scripting-api-statements.js`: `FolderShortcutWdgt` is among the classes
   that own a gesture hook and state nothing (MEASURED: `--list` names it, with `ShortcutWdgt`
   and `BinOpenerWdgt`). It goes, so the gate's own self-test fails the build until
   `UNSTATED_CLASSES_BUDGET` is lowered by one, with a dated line as the two before it.

---

## 5. Tests (Fizzygum-tests)

**Eleven test directories name a subclass** (§1). In each, a finder by class becomes a finder
by referent: `c instanceof FolderShortcutWdgt and c.referencedWidget is X` loses only the class
name; `world.topWdgtSuchThat (w) -> w instanceof FolderShortcutWdgt` (three tests) becomes
`w instanceof ShortcutWdgt and w.referencedWidget instanceof FolderWindowWdgt`;
`new ScriptShortcutWdgt win, "..."` (two tests) becomes `new ShortcutWdgt win, "..."`; tags and
prose in the metadata follow. After each edit replay that test on every axis it has.

**One new test, assertion-only**, by the `/author-macro-test` skill:
`SystemTest_macroAShortcutDoesWhatItsReferentSays`. It holds what no test holds today and the
whole table of §3.1, one referent of each kind (a plain widget, a folder, a script's window):

- the picture on each kind's shortcut (the document page around the widget's icon; the folder's
  icon bare; the script's icon bare), for an alias and for a filed icon;
- the press: the plain widget and the folder come up beside the icon; the script runs and its
  window does not come up;
- the row "Edit script" stands on the script's shortcut only, and brings its window up;
- the drop: the folder's shortcut takes a widget and files it; the other two take none.

**Plants, each seen failing by the test's own lines** (the `--prelude=` rail): the folder's
drop answer away; the script's press answer away; the script's rows away; each kind's picture
answer swapped for the default. Then the plants that must NOT pass on the existing holders:
`fg whoruns FolderShortcutWdgt._reactToChildDropped` named 2 tests and
`fg whoruns ScriptShortcutWdgt` 4 on the old tree; with the drop answer and the press answer
planted away, at least one of each set must fail, or the new test is their only holder and
says so in its provenance.

The new test owes what every new test owes: both pointers, the script drive, WebKit at dpr 2,
`--speed=normal`, a follower proof on both pointers with no `WORLD_INVENTORY_` line, and a
world left as found.

---

## 6. Rigs (Fizzygum-tests/scripts)

Rigs read classes inside `page.evaluate` bodies, which no CoffeeScript search finds.

- **Finding the Examples folder's icon by `constructor.name === 'FolderShortcutWdgt'`**:
  `parts-lazy-icons-headless.js` (5 places), `smoke-apps-headless.js` (2),
  `serialization-roundtrip-headless.js` (2), `serialization-file-roundtrip-headless.js` (2),
  and the self-tests `parts-lazy-icons-selftest-headless.js`, `smoke-apps-selftest-headless.js`.
  Each becomes "a `ShortcutWdgt` whose `referencedWidget` is a `FolderWindowWdgt`".
- **`parts-lazy-icons-selftest-headless.js` plants `FolderShortcutWdgt.prototype.activated`**
  (two plants, one named in a `whenPresent` hook list). `activated` is inherited, so the plant
  writes it on the subclass to reach folder icons only. On one class it writes
  `ShortcutWdgt.prototype.activated`, and must still reach only what it means to: read each
  plant and keep its meaning (a wrapper that acts for a folder referent and calls the original
  otherwise).
- **`graph-liveness-headless.js`** checks the seam by class name twice ("a FILED script window
  yields a ScriptShortcutWdgt"; "Create shortcut ... stays the arrow'd ScriptShortcutWdgt
  alias"). Re-state both by behaviour: the icon's picture is a `ScriptIconWdgt` (it already
  checks that), and a press on it runs the script.
- **`menu-click-sweep-headless.js`** has a construction recipe `['ScriptShortcutWdgt', ...]`
  over a plain rectangle, and two comments. Its contributors are DERIVED (every class whose
  prototype owns `addWidgetSpecificMenuEntries`), and a contributor none of whose rows is
  dispatched fails. `ShortcutWdgt` becomes the contributor, so its recipe must build a shortcut
  whose referent adds a row: a script's window (`new FrameWdgt(new ScriptWdgt(''))`), added to
  the world. Its self-test may name the class.
- Run each rig and each rig's self-test alone after its edit.

---

## 7. What is predicted to move

- **Four pictures of three code-browser tests** (§1): core's list of classes is three rows
  shorter. On 2027-01-01 the removal of ONE core class moved three of these pictures (a row
  brought into view by a thumb drag lands by its share of the list, and the list's thumb stands
  lower). Play the three tests before the presuite, make a diff page, look at each change
  cropped, then recapture on both pointers and both densities
  (`fg recapture` as `Fizzygum-tests/CLAUDE.md` gives it; BUILD FIRST).
- **The menu sweep's "items fired"** moves whenever members move between classes (an
  inspector's lists change and the walk takes another path). It is breadth, not a ratchet:
  compare its DISTINCT pairs and its contributors reached, which must not go down.
- **No other picture.** If any other picture moves, that is a finding: diagnose it, do not
  recapture it.

---

## 8. Verification

1. `fg build` (every static gate; expect the budget line of §4.9).
2. The three code-browser tests; the eleven edited tests; the new test on every axis; the
   plants of §5.
3. Each rig of §6 and its self-test, alone.
4. `fg presuite` → commit-ready when it says `PRESUITE EXIT=0 OK`.
5. What the presuite does not hold: the gauntlet's `selftests` leg runs every rig's self-test
   (step 3 ran the four this plan touches); `fg homepage`, because the Examples folder's icon is
   built at production boot and no gauntlet leg builds that profile.
6. One `fg gauntlet` (about 65 minutes) before the push. Launch long operations in the
   background with their output in a log and wait for the notice; never pipe a gating `fg`
   call through a filter.

---

## 9. Docs, in the same unit

- `docs/architecture/toolbars.md` and `docs/architecture/widget-authoring-guidelines.md`: each
  lists `FolderShortcutWdgt` among the widgets holding a fixed edit mode; it becomes "a folder's
  shortcut".
- `docs/plans/reference-widgets-plan.md`: its table of class names and one sentence.
- `src/macros/MACRO-PATTERNS.md`: the Examples folder finder.
- `docs/plans/unification-survey-plan.md`: §14's row 3 becomes DONE with one sentence; the
  counts in its header status and its ledger line follow (nine done, three not taken).
- This plan moves to `docs/archive/` with a status stamp and an `archive/INDEX.md` line; it
  leaves no `docs/BACKLOG.md` line unless §12's follow-up is filed on the owner's word.
- Architecture docs stay present-tense: no "used to", no dates.

---

## 10. Risks, and when to stop

- **A gate refuses a spelling of §3.2** (call separation, layering, method categories, menu
  actions, a complexity ceiling). Meet it at its cause: rename, or move the member to the class
  the gate's rule points at. The SHAPE may not change to satisfy a count: a ceiling that the
  right shape exceeds is raised in the same change with a dated reason
  (`docs/architecture/lint-and-static-checks.md` §3b).
- **The two fields of §3.2 point 3 do not behave as own fields** (a drop on a copied or loaded
  folder icon is refused, or a non-folder icon takes one). Then derive them where they are read
  instead of storing them, and say so in the report.
- **A picture other than §7's four moves**, or a code-browser picture's change is more than the
  list's shift: stop, diagnose, report.
- **A behaviour of §1 turns out different from what this plan READ** (for instance a fourth
  place builds a subclass): re-measure, then go on only if the shape still holds.
- **Two fixes of one failure both fail**: stop; the model is wrong.

---

## 11. Rejected alternatives (do not re-attempt without new evidence)

- **Options at the seam** (`new ShortcutWdgt @, name, icon: ..., runsOnPress: true,
  takesDrops: true`). It removes the classes and keeps the seam, and it stores as per-icon
  flags what the referent can be asked at any time; a flag on a saved icon can then disagree
  with its referent.
- **Fold only `DocumentShortcutWdgt` into the base** (its whole body is the press the folder's
  repeats). An hour's work and no new question, but two classes per kind remain and the next
  kind still needs a class and a seam override.
- **One picture for all** (every shortcut shows its referent's icon on the document page, or
  all bare). It would drop a question, and it changes how a folder's or a document's icon looks.

---

## 12. Out of scope; a follow-up on the owner's word only

**Any container takes a drop through its icon** (the survey's "what multiplies"). With §3.2 in
place it is one answer per kind of container, but what a drop on a document's, a slide's or a
dashboard's icon should do (where the widget lands, whether the window opens) is a visible
behaviour for the owner to rule on, from pictures or a page to try, before any plan.
Folding `FolderWindowWdgt.createReference` into the base (its double-shortcut case) is the same
kind of question.

---

## 13. References

- `docs/plans/unification-survey-plan.md` §14 (item 3) and §0.5.
- `docs/plans/reference-widgets-plan.md` (the arrow contract, §4.4; the shortcut classes).
- `docs/architecture/widget-authoring-guidelines.md` (type tests against capability queries;
  where a shared behaviour lives), `docs/architecture/lint-and-static-checks.md` (every gate
  and its blind spot), `docs/architecture/serialization-duplication-reference.md`.
- `Fizzygum-tests/CLAUDE.md` (the rigs, the axes, the plant rail, recapture).
