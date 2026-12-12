# Paint tools as ordinary classes, and a swatch that colours the selection — PLAN

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**

**✅ COMPLETE 2026-12-12 — U0 to U5 and U2b (the owner's More colors ruling) executed 2026-12-11/12 by a `/loop`
under §11.2's grants, each unit committed on its gates, U1 pushed after its gauntlet and `fg homepage`, the rest
after U5's (32 of 32 legs, 2026-12-12 00:32) and a last `fg homepage`; archived on the owner's word (2026-12-12 00:41).**
A paint tool is an ordinary class under `PaintTool`, edited by the ordinary inspector and saved by the ordinary
registry; a swatch, and More colors' pick, colour the text in reach; a program lays a stroke by a call. Its open
items stand in `docs/BACKLOG.md` under `plans/paint-app-plan.md`; its closed ones are in the ledger at its end. The
run's ledger is `Fizzygum-tests/.scratch/tool-as-class/LEDGER.md` (gitignored, local), its pictures in `review/` there.
AUTHORED 2026-12-08 on Fable, to be executed by an Opus session under the protocol of §0.5 and §0.6, from a start
prompt of §11. The owner reopened the paint plan's rejection of "tools as real classes" on 2026-12-08, saw a
no-source-change prototype pass (§6.1) and agreed the three rulings of §0.3. REVISED
2026-12-11: a unit added, U4, a stroke by a call (the owner's ruling that the two-mode tests arc's stroke door is
built here, on the tool classes, so it is built once); the close became U5. RE-VERIFIED 2026-12-11 against the
tree as the two-mode tests arc left it (§0.2's last paragraph): every citation, the code of §4.5, the tests' count,
both drive modes, the times of the long operations; the prototype run again, 41 of 41 (§6.1).

**MANDATE: complete elimination.** After this plan the drawing app has NO tool mechanism of its own. A paint tool
is an ordinary class, edited by the ordinary inspector, saved with the world by the ordinary registry, and its code
runs where it is written: nothing copies code onto the paint surface. Everything that existed only to serve the
copy is DELETED, not kept beside the new shape (§4.9 lists it). A second, small unit lets a colour swatch act on
the selection, so the colour band is a toolbar a text can use.

Lines cited as `file:line` were current at Fizzygum `7474f6b1` and Fizzygum-tests `6f823a630f`. They drift. The
method name or the quoted code is authoritative: grep it fresh before trusting a line number. Paths are relative to
`Fizzygum/src/` unless they start with another directory.

---

## 0. Orientation

### 0.1 The project, in five lines

Fizzygum is a CoffeeScript GUI framework drawn on one `<canvas>`. Three sibling git repos live under
`/Users/davidedellacasa/code/Fizzygum-all/`: `Fizzygum/` (source, the build, this plan), `Fizzygum-tests/` (the
SystemTest suite and its rigs), `Fizzygum-builds/` (generated; never edit). There is no module system: every class
is a global, one class per file, the file named after the class, compiled in the browser from its source text. Read
`Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md` before anything else: they hold the
commands and the rules this plan relies on (the `fg` wrapper, never commit without the owner's word, never
`git stash`, one long `fg` operation at a time).

### 0.2 The arc before this one, and why this plan exists

The paint app revamp (`docs/plans/paint-app-plan.md`, units U1 to U8, landed 2026-12-02 to 12-04, then the pencil
and toothpaste merge of 2026-12-07) made Draw a proper paint app: a drawing at its own size, a paint surface whose
"paint verbs" lay whole pixels, twelve stock tools written as short recipes over those verbs, a colour band, undo,
a text tool, and the person's own tools ("variants", such as "spray 2").

That arc chose, in its §8, to keep a tool as a special object whose code is copied onto each paint surface, and
REJECTED "tools as real classes". On 2026-12-08 the owner asked whether that mechanism is needed, whether it is
uniform with the rest of Fizzygum, and whether it is why the paint toolbars cannot be used elsewhere. The
investigation found: the mechanism is paint's alone (code in four forms, §1.1); the rejection's two reasons do not
hold (§3.2); and toolbar reuse is a separate, smaller matter (§3.4). The owner reopened the rejection.

**The tree this plan runs on** is the one the two-mode tests arc left (`docs/archive/two-mode-tests-plan.md`,
closed 2026-12-11). Four things of it bear on every unit here:

- **Every SystemTest runs in two DRIVE MODES against one set of pictures**: by gesture (`events`), and by public
  method wherever a verb has a script body (`script`: `--drive=script`). In script mode an act a test queues with
  no script path and no stated reason FAILS the test (`DRIVE_UNCONVERTED`). So a test ported or written here passes
  in both modes, and reaches the screen through the toolkit's verbs. `src/macros/CLAUDE.md`, "Drive mode", has it
  whole.
- **A step that will not act THROWS a `Refusal`** (`src/Refusal.coffee`), where it once said a bubble and answered
  false: the code tools' steps (`PackageRef`, `MemberRef`, `CategoryRef`), a copy, a load. A person's gesture says
  the refusal beside the hand through one seat, `Refusal.saidBy widget, step`; a script catches it.
- **A door answers what it opened or made**: `PackageRef.addClassNamed` the class, `Widget.spawnInspector` and
  `menusHelper.openCodeBrowserAt` a promise of their browser, `world.changeMethod className, name, source` a
  promise of true once the member runs the new code.
- **A drawing is data to a program**: `clear color`, `setDrawingExtent extent`, `drawingPixels()`,
  `paintingColorAt at`, `undo` / `redo` on the drawing (`authoring/StretchableCanvasWdgt.coffee`). What it still
  lacks is a tool's stroke by a call: unit U4.

### 0.3 The three rulings (owner, 2026-12-08)

1. **A paint tool is an ordinary class.** The paint plan's §8 rejection of "P3, tools as real classes" is
   reopened and reversed.
2. **"Duplicate first."** A stock tool's cell does not edit the stock tool. Its row ("Make my own") makes a
   subclass, arms it, and opens the ordinary inspector on it. A tool the person made offers "Edit code".
3. **A swatch also colours the selection**, through a verb a subject opts into, with Bold's reach rule.

### 0.4 Critical reframes (read these twice)

- **R-A. The code a person edits should be the code that runs.** Today it is not: the person edits a
  `DrawingTool` object whose functions are never called; each paint surface compiles its own copy from the text.
  Every special case in §1.3 exists to keep those copies in step. Make the edited code the running code and they
  have nothing left to do.
- **R-B. Nothing needs to be told when a tool changes.** A class's methods live on its prototype. An edit
  replaces the function on the prototype, and the next call runs the new one. "Take up at use" (compare, remove,
  re-inject) becomes "look the class up by name".
- **R-C. A tool the person made is a class made at run time, and that machinery already exists.** The code
  browser's "Add class" makes a class from one line of text, records it for the world's save, and a load makes it
  again before it restores the widgets (`PackageRef.addClassNamed`, `Class.makeAtRunTime`,
  `SourceEditsRegistry.recordClassDefinition`). Variants need no storage of their own.
- **R-D. "A class edit changes the tool for everyone" described a world that has many people. It has one**
  (`WorldWdgt`: `@users = [new User]`). A variant was saved in the world's file under its one person; a class made
  here is saved in the same file by the registry. The reach is the same; the mechanism is the ordinary one.
- **R-E. The tool instance IS the stroke.** A press makes `new PencilTool surface`; that object holds the
  stroke's state (its start, its last point, its length, its trail, its random source) and is dropped at the
  release. The surface keeps no stroke state and no tool state.
- **R-F. Toolbar reuse was never blocked by the copy mechanism.** A swatch is a MODE cell (it sets the ink a
  holder holds); Bold is a PROPERTY cell (it acts on the selection). No colour property cell exists. Unit U2 gives
  the swatch both roles. It is independent of U1.

---

## 0.5 Cold-execution protocol (how a fresh session runs this document)

1. **Orient.** Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos must be clean. Read the
   three `CLAUDE.md` files, then `docs/architecture/paint.md` (whole), `docs/architecture/toolbars.md` §3 to §5,
   `docs/architecture/lint-and-static-checks.md` §3b (how a gate finding is answered by its class), and
   `src/macros/CLAUDE.md` from "Drive mode" to the end of "The account, and its gate" (how a test plays by script).
2. **Read this plan whole** before editing anything. §4 is the target, §5 the units, §6 the risks.
3. **Keep a ledger** at `Fizzygum-tests/.scratch/tool-as-class/LEDGER.md` (the directory exists, gitignored; it
   holds the prototype). One dated line per step done, per decision taken, per picture changed, per question for
   the owner. After a context compaction, the ledger and `fg status` are the state; do not trust a summary.
4. **Baseline first.** Before the first edit, run `fg presuite` (about 8 minutes: the suite by gesture and by
   script, the paint audit, a dpr-2 rider) and record its verdict in the ledger. A failure that exists before your
   first edit is not yours: report it and stop.
5. **Units run in order: U0 (spikes), U1, U2, U3, U4, U5.** A unit is done when its own gates pass (§7). U1 is one
   landing: its build cannot be green half-way (§5, U1, "Why one landing").
6. **Long operations:** launch each `fg presuite` or `fg gauntlet` ONCE with `run_in_background: true`,
   redirected to a log; wait for the notification; peek at `/tmp/fg-<cmd>.verdict` at most every five minutes.
   Never pipe a gating `fg` call through `| tail` or `| grep`. While one runs, source and tests are read-only.
   `fg` runs ONE long operation at a time and refuses a second (exit 2): never set `FG_ALLOW_CONCURRENT`. The
   gauntlet is 32 legs and about 70 minutes (`fg gauntlet` prints the live list), so it runs at a commit point only.
7. **Never commit or push on your own.** At the end of each unit, write the summary and the proposed commit
   message (as a file, used with `git commit -F`) into the ledger, show them to the owner, and WAIT. The owner has
   said "fewer gauntlets": one full `fg gauntlet` closes U1, one closes U2, U3 and U4 together (U5). A starting
   prompt may GRANT the commit (§0.6 step 3); with no grant, this step holds as written.
8. **Stop rules.** Stop and report, do not improvise, when: (a) a reference picture of a DRAWING differs (§7.2:
   no drawing may be recaptured in U1); (b) a gate finding of the invariant class cannot be fixed at its cause;
   (c) two fix shapes for one problem have been tried and falsified; (d) a step asks for a change outside §4 that
   is not plainly a consequence of it.
9. **Look at every changed picture.** `fg diffpage <test>` shows reference, render and difference. A picture is
   recaptured only after it has been looked at and its change explained in the ledger in one line.
10. **Plants.** Every new test is proven by a plant: break the rule it guards (a `--prelude=` file under
    `.scratch/`, or a temporary source edit you revert), watch that test fail with a line naming the rule, undo,
    watch it pass. Re-run every plant on the FINAL build of its unit.

## 0.6 A run of several sessions

This plan is longer than one session: U1 alone ports about seventy-five tests and ends in a gauntlet of about
seventy minutes. It is run either one session at a time, each started with §11's first prompt, or as a loop that
schedules its own wake-ups (§11's second prompt). Either way:

1. **Every start, and every wake-up:** `fg status`, then the ledger's `## For the owner` digest and its last
   entry. A unit in flight is CONTINUED from the step the ledger records, never restarted. If a long operation of
   yours is still running (a RUNNING verdict), wait for its notification; never start a second beside it.
2. **The ledger's shape:** `## Start` (both heads, the test count, the build's state, the time from `date`, the
   grants as the prompt states them, word for word); `## For the owner` (a digest rewritten at each unit's end:
   what is asked of the owner first, then one line per unit, CLOSED with its commits, or in flight, or stopped and
   why); then one `## U<N>` section of timed entries per unit (each build, each plant, each verdict with its
   failing set, each picture changed and why). Nothing in it is guessed: a thing not run is said not run, a count
   is measured.
3. **Grants.** What may be done without asking is what the starting prompt grants, and nothing more; with no
   grant, §0.5 step 7 holds (stop at each commit point and wait). No grant covers: a recapture of a picture of
   paint on a drawing in U1 (stop rule (a)); a change to what an existing gate's rule judges, beyond the one
   this plan states (§4.9: the stock-recipe rule goes with its subject); a new product decision; the plan's move
   to `docs/archive/`.
4. **A question only the owner can answer does not stop the rest:** take the plan's default where it states one
   (§9.2), write the question in the digest, and go on with what does not depend on the answer.
5. **A stop rule (§0.5 step 8) stops the run, not just the unit:** U3 and U4 stand on U1, and a tree left in the
   middle of U1 carries nothing else. Leave the tree as it stands, write in the ledger exactly where (the step, the
   command, its output's file), and tell the owner. Never `git stash`; never revert a half-done unit to get on.
6. **In a loop:** before ending any turn while work remains, schedule a wake-up 20 to 30 minutes on; a background
   operation's notification comes sooner. No foreground polling. The loop ends when U5 is closed or a stop rule
   fires, its last entry the digest and the review page (§7 step 5).

---

## 1. Today's mechanism, exactly

### 1.1 A tool's code exists in four forms

1. **Text.** For a stock tool, a table of strings on a class side: `DrawingTool.stockRecipes`
   (`authoring/DrawingTool.coffee:30`), tool key to a record of member name to CoffeeScript source. Twelve keys:
   `pencil`, `toothpaste`, `spray`, `eraser`, `fill`, `"color picker"`, `line`, `text`, `rectangle`, `ellipse`,
   `"filled rectangle"`, `"filled ellipse"`. For a tool the person made, a record on the person:
   `User.drawingToolVariants` (`User.coffee:95`), a list of `{key, basedOn, number, members}` ("spray 2").
2. **The person's tool object.** `DrawingTool.of key` (`DrawingTool.coffee:234`) makes one `DrawingTool` per key,
   kept in `User.drawingTools` (`User.coffee:102`), its members compiled from the text. The inspector edits THIS
   object, through the instance edit protocol that `DrawingToolBase` (`authoring/DrawingToolBase.coffee`, 286
   lines) services without being a widget. Its functions are never called.
3. **Each paint surface's copy.** At every press and every hover, `CanvasGlassTopWdgt._takeUpToolInReach`
   (`authoring/CanvasGlassTopWdgt.coffee:769`) asks the tool for its member code as one JSON text
   (`DrawingToolBase.memberCode`), compares it with the text it took up last (`_takenUpToolCode`, line 37), and on
   a change removes the members it put on itself (`_takenUpMemberNames`, line 41) and compiles each member anew ON
   ITSELF (`@injectProperty name, source`). So a recipe runs with `@` the surface:

   ```coffee
   _takeUpToolInReach: ->
     wanted = @_toolInReach()?.memberCode()
     return if wanted is @_takenUpToolCode
     @removeOwnProperty name for name in @_takenUpMemberNames ? []
     @_takenUpToolCode = wanted
     @_takenUpMemberNames = made = []
     firstFailure = undefined
     for own name, source of (if wanted? then JSON.parse wanted else {}) when !DrawingToolBase.nameTheSurfaceAnswers name
       try
         @injectProperty name, source
         made.push name
       catch error
         firstFailure ?= error
     throw firstFailure if firstFailure?
     return
   ```

   The surface's pointer handlers then call the hooks on themselves: `@strokeBegan? point` (in `pressBegan`, line
   153), `@strokeMoved? point` (`pressMoved`, 184), `@strokeEnded? …` (`pressEnded`, 200), `@hovered? …`
   (`hoverMoved`, 222).
4. **The saved drawing.** Both fields of form 3 are saved, and the injected members are saved with the surface as
   `{"$src"}` instance members, so a loaded drawing carries its own copy of the tool it last used.

### 1.2 What a recipe is, and what it speaks

A recipe is a few lines over the surface's PAINT VERBS (the category `#: paint verbs`, `CanvasGlassTopWdgt.coffee`
lines 270 to 491: `ink`, `penSize`, `paper`, `previousPoint`, `setInk`, `armPreviousTool`, `strokeStart`,
`strokeLength`, `strokePointAt`, `drawingExtent`, `random`, `pixelAt`, `paintContext`, `dot`, `dots`, `segment`,
`sprayAt`, `fillAt`, `shape`, `polygon`, `stamp`, `openPendingText`, `previewDot`, `previewShape`,
`previewPolygon`, `clearPreview`), which lay whole pixels through the rasterizers of the category `#: drawing`
(lines 533 to 733, `_wholeSize` to `_rowCrossings`). The pencil, whole:

```coffee
pencil:
  strokeBegan: '''
    # verbs: dot, segment, previousPoint, ink, penSize, previewDot
    (pos) -> @dot pos, @ink(), @penSize()
    '''
  strokeMoved: '''
    (pos) -> @segment @previousPoint(), pos, @ink(), @penSize()
    '''
  hovered: '''
    (pos) -> @previewDot pos, @penSize()
    '''
  sizes: '''
    [1, 4, 12]
    '''
```

The stroke's state lives on the surface as transient fields (`_strokeOpen`, `_previousPoint`, `_strokeStart`,
`_strokeLength`, `_strokeTrail`, `_random`, lines 45 to 74), written by the handlers and read by the verbs.

### 1.3 Who holds the tool, and what serves the mechanism outside its own classes

A drawing choice has three pieces (`tool`, `ink`, `sizeStep`: `User.DRAWING_CHOICE_FIELDS`, `User.coffee:43`), each
held by a HOLDER: the nearest window whose content the drawing stands in and that wears a toolbar choosing that
piece, else the person (`ToolbarWdgt.holderOfDrawingPieceFor`, `app-kit/ToolbarWdgt.coffee:232`). A holder holds
the tool as a KEY, a string (`armedDrawingTool`: `User.coffee:61`, `FrameWdgt.coffee:90`). This part is sound and
STAYS: only what the key names changes (§4.1).

What exists only to serve forms 2 to 4:

| Where | What |
|---|---|
| `authoring/DrawingToolBase.coffee` (whole file) | the non-widget holder: `injectProperty`, add / duplicate / rename / remove of own members, `nameTheSurfaceAnswers` (a member may not take a name the surface answers: a `Refusal` thrown, `_refuseAsAToolMemberName`), `sourceChanged` and `_writeMyselfToThePersonNoSettle` (the first edit of a stock tool makes a variant and re-keys the object), `noteEditDoorOpenedFor` (which holder to arm then), `memberSources`, `memberCode`, `_takeMembersFrom`, `_standInFor` (a member whose text does not compile) |
| `authoring/DrawingTool.coffee` (whole file) | `stockRecipes`, `stockMembers`, `takesASize`, `of` |
| `User.coffee` lines 84 to 102 and 161 to 254 | `drawingToolVariants`, `drawingTools`, `drawingToolVariantFor`, `addDrawingToolVariant`, `_nextDrawingToolVariantNumber`, `rewriteDrawingToolVariant`, `removeDrawingToolVariant`, `replaceDrawingToolVariants`, `_sameMembers` |
| `CanvasGlassTopWdgt.coffee` | `_takenUpToolCode`, `_takenUpMemberNames`, `_takeUpToolInReach`, `_toolInReach` |
| `serialization/Serializer.coffee` `_userRecord` (255) | writes the person's variants; near line 350, a save refusal for a tool's stand-in |
| `serialization/Deserializer.coffee` | `_toolVariantsProblem` (607), `_toolMembersProblem` (617), called from the user record's vetting (near 589) |
| `WorldWdgt.coffee` | `_restoreSnapshotToolVariants` (3250), the load's step 2c (called near 3179) |
| `basic-widgets/Widget.coffee` `spawnInspector` (5471) | the `holder:` option and the line `inspectee.noteEditDoorOpenedFor? opts.holder`; `inspectMemberToEdit` (5407) passes `holder: edit.holder` |
| `meta-tools/InspectorBrowserWdgt.coffee` `showChoice` (near 434) | `subject?.noteEditDoorOpenedFor? undefined` |
| `meta-tools/MemberRef.coffee` | its header and `canEdit` / `codeReceiverOf` comments name the paint tool as "the worked case of a holder that is no widget" |
| `Fizzygum/buildSystem/check-coffee-syntax.js` | a third check and its rule `STOCK_RECIPE_UNCOMPILABLE` (the table is strings no other gate reads), with its plants in `check-coffee-syntax-selftest.js` and its advice in `lib/gate-advice.js:197` |
| `Fizzygum/buildSystem/census-widget-conformance.js:61` | a special case: an `@field =` in a recipe is the surface's field |
| `authoring/CodeInjectingSimpleRectangularButtonWdgt.coffee` | the paint tool cell: `_memberToEdit` (the tool object), "Duplicate tool", "Remove this tool" |
| `authoring/PaintToolbarWdgt.coffee` | `_rosterKeys` (stock keys, then the person's variants), `_toolbarItemFor`, `_toolFaces` (key to icon class) |

### 1.4 The uniform mechanisms the rest of Fizzygum uses

- **A class's member** is edited through `ClassMemberRef` (`meta-tools/ClassMemberRef.coffee`: `add` 79, a
  person's `save` 156, a program's `changeSource` 104) → `Class.applyMemberEdit` (`meta/Class.coffee:310`),
  recorded by `SourceEditsRegistry.recordClassEdit` (`serialization/SourceEditsRegistry.coffee:75`), and every
  widget hears `WorldWdgt.noteCodeChanged` (`WorldWdgt.coffee:267`). `MemberRef.of holder, name` answers a
  `ClassMemberRef` when `holder` is a class's prototype, so an inspector opened on a prototype edits the class. A
  program changes a member by one call, `world.changeMethod className, name, source` (`WorldWdgt.coffee:232`: it
  awaits the code tools, then `changeSource`, which makes an inherited member the class's own), answering a
  promise.
- **A class made at run time**: `PackageRef.addClassNamed(name, {extending})` (`meta-tools/PackageRef.coffee:94`)
  → `Class.makeAtRunTime(source, part)` (`Class.coffee:1135`) from the one-line text
  `SourceEditsRegistry.definingText` gives (`class Spray2Tool extends SprayTool`), stored in the `SourceVault`
  marked as made here (`SourceVault.isMadeHere`, `boot/source-vault.coffee:68`), recorded by
  `recordClassDefinition` (137). It ANSWERS THE CLASS it made, and a name no new class can take is refused by a
  thrown `Refusal`. A class that writes no constructor forwards every argument to its superclass's
  (`Class.coffee`, the generated `constructor: -> super`, near line 841). `PackageRef.removeClass` (203) removes
  one, refusing (a `Refusal` thrown, nothing changed) a class with instances a save holds, with a subclass, or
  named by another class's code (`whyClassCannotBeRemoved`, 145), and destroys every inspector standing on it. A
  person's gesture that takes such a step runs it through `Refusal.saidBy widget, step` (`src/Refusal.coffee`),
  which says a refusal beside the hand and answers undefined. A world load brings in the parts
  a file's definitions name, then makes the classes still absent, before it tears the world down
  (`Deserializer.loadWhatItNeeds`, 271; `SourceEditsRegistry.defineTheClassesStillAbsent`, 431); a class made
  here that the loaded file does not define is forgotten.
- **A name that is data becomes a class** through boot's `classNamed name` (`boot/globalFunctions.coffee`).
- **An inherited member's own version** is made in the inspector "by choosing that member and pressing Save"
  (`meta-tools/MemberListWdgt.coffee`, the last sentence of its header).

---

## 2. Why it is shaped this way

- The first Draw (a demo) injected a tool's code into the canvas when its button was pressed: the button was
  `CodeInjectingSimpleRectangularButtonWdgt`, and the name survives.
- The inspector work of November 2026 wanted "Edit code" on a tool to open a real inspector. An inspector edits
  an object's members, so the tool became an object servicing the instance edit protocol (`DrawingToolBase`).
- The toolbar arc replaced "the button pushes code onto the canvas" with "the surface takes its tool up when it
  is used", which removed every notification, at the price of the compare-and-re-inject of §1.1 form 3.
- The paint revamp thinned recipes over the paint verbs and added variants. Its §8 then rejected classes for two
  reasons: "undoes the November tool-as-object work", and "a class edit changes the tool for everyone in the
  world, which is the 'system' edit scope rejected below". A sibling idea (recipes as methods of a recipe class)
  was set aside because "whether a class's member text is at hand synchronously in a page booted from a
  pre-compiled image with lazy sources was not verified".

Each step was reasonable where it stood. Together they left one subsystem with its own code store, its own edit
target, its own save format, its own load step, its own vetting and its own build gate.

---

## 3. The distilled argument

### 3.1 What a class gives for nothing

| Need | Today (paint only) | With a class (the ordinary mechanism) |
|---|---|---|
| Edit a tool's code | an object nobody calls, `DrawingToolBase` | the class inspector, `ClassMemberRef` |
| An edit reaches every drawing | compare a JSON text at every press and hover, re-inject | the prototype chain |
| A tool of the person's own | `User.drawingToolVariants` and seven methods | a class made at run time |
| It is saved with the world | the user record, a vetter, a load step | `SourceEditsRegistry`, already saved and loaded |
| It derives from a stock tool | a full copy of every member | `extends`, with `super` |
| A recipe that does not compile | a "stand-in", an error thrown once at the first stroke, a build rule for the stock table | Save refuses it, as for any class; the stock tools are source files every gate reads |
| A misspelt verb in a stock tool | found at the first stroke (the paint plan's O9) | found by the build (the unresolved-sends gate reads class code) |

### 3.2 Why the two reasons for the rejection do not hold

- "Undoes the tool-as-object work": that work exists to make an inspector edit a tool. A class is edited by the
  same inspector with no special holder. What is undone is only the special holder.
- "Changes the tool for everyone": the world has one person (R-D). And "duplicate first" (ruling 2) keeps the
  property the paint plan wanted from variants: a stock tool always means its stock code, because its cell offers
  no edit of it.
- "Member text at hand synchronously": a class's members are FUNCTIONS on its prototype. Running a tool reads no
  text at all. The prototype proved it on a page with the authoring part and the reflective layer absent (§6.1).

### 3.3 Why now

The paint mechanism has just been made thin (recipes of one to six lines over 26 verbs), so the recipes move into
class bodies unchanged, and the suite's paint pictures are a byte-exact oracle for the move (§7.2). Every later
paint feature (selection, a movable stamp: the paint plan's phase 2) would otherwise be built on the copy.

### 3.4 Toolbar reuse, the separate axis

`docs/architecture/toolbars.md` §3 names the kinds of tool. A swatch is a mode cell: it writes the ink to its
holder (`HolderChoiceButtonWdgt.activated`). Bold is a property cell: it calls a verb on what the editor focus
hands over (`EditorContentPropertyChangerButtonWdgt`, through the one door `WorldWdgt.editorStyleSubject`,
`WorldWdgt.coffee:2117`). The other direction already works: Bold acts on a text being typed on a drawing, Undo
and Redo act on a text and on a drawing, a paint toolbox docked on a Docs window paints the drawings in it. What
is missing is a colour that acts on a selection. U2 adds it to the swatch, through the same door.

---

## 4. The target

### 4.1 The shape in one paragraph

`PaintTool` is a plain class (no widget) in `src/authoring/`. It holds the paint surface it works on, the stroke's
state, the 26 paint verbs and the rasterizers. Each stock tool is a subclass in its own file whose members are
today's recipe text, unchanged. A holder still holds the tool as a string, and that string is now the tool
class's NAME (`"PencilTool"`, `"Spray2Tool"`). The surface turns the name into a class (`PaintTool.named`), makes
an instance at a press, and calls the instance's hooks. A tool the person made is a class made at run time,
extending the tool it was made from.

### 4.2 `src/authoring/PaintTool.coffee` (new)

Write the header comment in the house style (what the class is, who makes it, what a subclass writes). The
members, in this order. Bodies marked MOVED are cut from `CanvasGlassTopWdgt` with their comments, under the two
substitutions of §4.4.

```coffee
class PaintTool

  # THE PAINT SURFACE I work on (CanvasGlassTopWdgt), given as I am made
  surface: undefined
  # the stroke's state: MOVED from CanvasGlassTopWdgt with their comments (lines 46 to 74 there), each
  # comment re-worded to say "my stroke"
  _previousPoint: undefined
  _strokeStart: undefined
  _strokeLength: 0
  _strokeTrail: undefined
  _random: undefined

  #: initialization

  constructor: (@surface) ->

  #: the tools that stand

  # THE TOOL CLASS `name` NAMES, or undefined. A name is DATA (a holder's field, a loaded file's), so it
  # is asked of boot's classNamed and answered only for a subclass of mine: never me (I paint nothing),
  # never another class, never a name that names none.
  @named: (name) ->
    toolClass = classNamed name  if typeof name is "string"
    toolClass  if toolClass? and toolClass.prototype instanceof PaintTool

  # DOES THE TOOL `name` NAMES TAKE A SIZE: does it answer `sizes`, its own or inherited?
  @takesASize: (name) ->
    PaintTool.named(name)?.prototype.sizes?

  # WHAT A PERSON CALLS the tool a class named `name` is: the name less a closing "Tool", its humps and
  # its number apart, in lower case ("PencilTool": "pencil"; "FilledRectangleTool": "filled rectangle";
  # "Spray2Tool": "spray 2")
  @wordsFor: (name) ->
    name.replace(/Tool$/, "").replace(/([a-z])([A-Z0-9])/g, "$1 $2").replace(/([0-9])([A-Z])/g, "$1 $2").toLowerCase()

  # THE NUMBER in that name ("Spray2Tool": 2), undefined where it carries none
  @numberIn: (name) ->
    digits = name.replace(/Tool$/, "").match /[0-9]+$/
    Number digits[0]  if digits?

  # THE NAMES OF THE TOOL CLASSES MADE HERE, in the order made: each class the source vault marks as made
  # here (SourceVault.isMadeHere; its names stand in insertion order) that is a tool (named)
  @namesMadeHere: ->
    (each for each in SourceVault.names() when SourceVault.isMadeHere(each) and PaintTool.named(each)?)

  # A NAME A TOOL MADE FROM the tool class `original` CAN TAKE: its name's stem (less "Tool" and a closing
  # number) with the first number from 2 that names nothing yet ("SprayTool": "Spray2Tool";
  # "Spray2Tool": "Spray3Tool"), asked as a new class's name is asked (SourceEditsRegistry.nameIsTaken)
  @aNameAToolMadeFromCanTake: (original) ->
    stem = original.name.replace(/Tool$/, "").replace /[0-9]+$/, ""
    n = 2
    n++  while SourceEditsRegistry.nameIsTaken stem + n + "Tool"
    stem + n + "Tool"

  #: the stroke

  # MY STROKE OPENS at the drawing pixel `point` (the surface's pressBegan, the drawing's step already
  # open): my state, then my strokeBegan, where I have one
  strokeOpensAt: (point, seed) ->
    @_previousPoint = point
    @_strokeStart = point
    @_strokeLength = 0
    @_strokeTrail = [{point, run: 0}]
    @_random = new SeededRandom seed
    @strokeBegan? point
    return

  # MY STROKE REACHES `point` (the surface's pressMoved): MOVED from pressMoved, its body after the first
  # two lines, with the part of its comment that says why (told when the point CHANGES; the trail; the length)
  strokeReaches: (point) ->
    return if @_previousPoint?.equals point
    @_previousPoint ?= point
    step = @_previousPoint.distanceTo point
    @_strokeTrail.push {point, run: @_strokeLength + step}
    @surface.clearPreview()
    @strokeMoved? point
    @_strokeLength += step
    @_previousPoint = point
    return

  # MY STROKE'S RUN BREAKS (the pointer left the surface, hoverExited): my next point is joined to none
  strokeRunBreaks: ->
    @_previousPoint = undefined
    return

  #: paint verbs
  #   every verb of CanvasGlassTopWdgt's category of this name, MOVED (§4.4), in the same order

  #: drawing
  #   every rasterizer of CanvasGlassTopWdgt's category of this name from _wholeSize to _rowCrossings,
  #   MOVED unchanged (none names the surface)
```

Notes for the executor:

- `strokeBegan`, `strokeMoved`, `strokeEnded` and `hovered` are NOT defined on `PaintTool`: each is a hook a tool
  may leave out, called through `?`.
- `PaintTool` writes its constructor; a subclass writes none and inherits it (§1.4). `Class.applyMemberEdit`
  refuses an edit of a constructor, which is right: a person's tool never needs one.
- `Tool$` and the digits are read off a NAME, never off code. The three regexes in `wordsFor` give exactly the
  words drawn today ("pencil", "color picker", "filled rectangle", "spray 2"), so no tooltip, menu title or
  overflow row moves. Assert this in a test (§5, U1, step 9).

### 4.3 The twelve stock tools (new files in `src/authoring/`)

One file per class, named after it. The class name per today's key:

| Key today | Class | Key today | Class |
|---|---|---|---|
| `pencil` | `PencilTool` | `line` | `LineTool` |
| `toothpaste` | `ToothpasteTool` | `text` | `TextTool` |
| `spray` | `SprayTool` | `rectangle` | `RectangleTool` |
| `eraser` | `EraserTool` | `ellipse` | `EllipseTool` |
| `fill` | `FillTool` | `filled rectangle` | `FilledRectangleTool` |
| `color picker` | `ColorPickerTool` | `filled ellipse` | `FilledEllipseTool` |

None of these thirteen names (with `PaintTool`) is a class today (checked 2026-12-08; check again:
`grep -rnE "^class (PaintTool|PencilTool|…)\b" src ../Fizzygum-tests/Automator-and-test-harness-src`).

**The conversion rule, applied to each record of `DrawingTool.stockRecipes`** (`DrawingTool.coffee:30` to 208):
each member `name: '''<comment lines>⏎<code>'''` becomes a class member `name: <code>` with the comment lines
above it; the code text is NOT changed, not even its quotes. A header comment says what the tool is in one or two
lines. Example, whole:

```coffee
# THE PENCIL: a dot at the press, then a line of the ink from each point to the next, at the pen's size
class PencilTool extends PaintTool

  # verbs: dot, segment, previousPoint, ink, penSize, previewDot
  strokeBegan: (pos) -> @dot pos, @ink(), @penSize()

  strokeMoved: (pos) -> @segment @previousPoint(), pos, @ink(), @penSize()

  hovered: (pos) -> @previewDot pos, @penSize()

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [1, 4, 12]
```

A multi-line recipe keeps its lines, indented as a method body:

```coffee
  strokeMoved: (pos) ->
    @segment @previousPoint(), pos, @ink(), @penSize()
    @shineAlong @strokeLength(), @strokeLength() + @previousPoint().distanceTo(pos)
```

`ToothpasteTool` has eight members (`strokeBegan`, `strokeMoved`, `strokeEnded`, `hovered`, `shineAlong`,
`shineAt`, `speckle`, `sizes`); copy each body character for character. The member ORDER of each record is kept:
a class's first member is what "Edit code" opens on.

### 4.4 `CanvasGlassTopWdgt` after the move

**The two substitutions for a MOVED verb body** (nothing else in a body changes):

1. `@underlyingCanvasWdgt` → `@surface.underlyingCanvasWdgt`
2. `@_showPreview` → `@surface.showPreview`

**The verbs whose body is not a plain move:**

| Verb (on `PaintTool`) | Body |
|---|---|
| `ink` | `@_choiceToPaintWith "ink"` (unchanged text; `_choiceToPaintWith` moves too, below) |
| `penSize` | `@sizes?[@_choiceToPaintWith("sizeStep") - 1] ? 1` (unchanged text: `@sizes` is now the tool's own) |
| `setInk` | `return unless color?` then `@_holderOf("ink").holdDrawingChoice "ink", color` (unchanged text) |
| `armPreviousTool` | unchanged text (`@_holderOf "tool"`) |
| `previousPoint`, `strokeStart`, `strokeLength`, `strokePointAt` | unchanged text: they read my own fields now |
| `random` | `@_random ?= new SeededRandom @surface.underlyingCanvasWdgt.strokesBegun` then `@_random.next()` |
| `openPendingText` | `(at) -> @surface.openPendingText at, @penSize(), @ink()` (the surface keeps the body) |
| `clearPreview` | `-> @surface.clearPreview()` (the raster is the surface's) |
| `_holderOf` (private, new on `PaintTool`) | `(piece) -> ToolbarWdgt.holderOfDrawingPieceFor @surface, piece` |
| `_choiceToPaintWith` (private, MOVED) | `(piece) -> @_holderOf(piece).heldDrawingChoice(piece) ? world.user.heldDrawingChoice piece` with its comment |

**What the surface keeps, and how it changes:**

- Fields: delete `_takenUpToolCode`, `_takenUpMemberNames`, `_strokeOpen`, `_previousPoint`, `_strokeStart`,
  `_strokeLength`, `_strokeTrail`, `_random`. Add one:

  ```coffee
  # THE TOOL WHOSE STROKE IS OPEN ON ME (a PaintTool, made at the press that opened it), undefined while
  # none is: the stroke's state is the tool's. A moment of one gesture, which neither a copy nor a save
  # carries.
  _strokeTool: undefined
  @serializationTransients: ["_strokeTool", "_previewShown"]
  @copyTransients: ["_strokeTool"]
  ```

- The handlers, whole (keep each one's comment, re-worded where it names a deleted thing; the comment of
  `pressBegan` loses its sentences about a take-up that throws):

  ```coffee
  ownsDragsStartingOnMe: ->
    @_toolClassInReach()?

  pressBegan: (pos) ->
    toolClass = @_toolClassInReach()
    if toolClass?
      return false if @pendingStamp?.isPointerTargetAt pos
      @bringToForeground()
      @clearPreview()
      @_commitPendingStamp()  if @pendingStamp?
      point = @underlyingCanvasWdgt.drawingPointAt pos
      @underlyingCanvasWdgt.beginStep()
      @_strokeTool = new toolClass @
      @_strokeTool.strokeOpensAt point, @underlyingCanvasWdgt.nextStrokeSeed()
      return false
    super

  pressMoved: (pos) ->
    return @hoverMoved pos  unless @_strokeTool?
    @_strokeTool.strokeReaches @underlyingCanvasWdgt.drawingPointAt pos

  pressEnded: (pos) ->
    return unless @_strokeTool?
    try
      @clearPreview()
      @_strokeTool.strokeEnded? @underlyingCanvasWdgt.drawingPointAt pos
    finally
      @_strokeTool = undefined
      @underlyingCanvasWdgt.endStep()

  pressCancelled: ->
    @clearPreview()
    return unless @_strokeTool?
    @_strokeTool = undefined
    @underlyingCanvasWdgt.cancelStep()

  hoverMoved: (pos) ->
    @clearPreview()
    return if world.hand.isThisPointerDraggingSomething() or @pendingStamp?.isPointerTargetAt pos
    toolClass = @_toolClassInReach()
    (new toolClass @).hovered? @underlyingCanvasWdgt.drawingPointAt pos  if toolClass?

  hoverExited: ->
    @clearPreview()
    @_strokeTool?.strokeRunBreaks()
  ```

  `_closeStroke` is deleted (its two callers assign `undefined`). The order inside `pressBegan` is today's: the
  step opens before the seed is asked, and `_strokeTool` is set before the hook runs, so a `strokeBegan` that
  throws leaves the stroke and its step open and its release closes both, as today.
  THE TOOL OF A STROKE IS THE ONE IN REACH AT ITS PRESS: the colour picker changes its holder's tool inside its
  `strokeBegan`, and the rest of that press still belongs to the picker, as today.

- Replace the whole category `#: the tool` (lines 751 to 815) by:

  ```coffee
  #: the tool

  # THE TOOL CLASS IN MY REACH NOW, or undefined for none: none while my drawing sits in view-mode content
  # (keep today's explanation of _toolInReach here), else the class my holder of the tool names
  # (PaintTool.named: a holder holding nothing, or a name that names no tool, gives none). Asked at every
  # use, so nothing has to tell me when the answer changes, and never kept: an edit of a tool's code
  # reaches my next stroke through the class itself.
  _toolClassInReach: ->
    return undefined if @sitsInViewModeContent()
    PaintTool.named ToolbarWdgt.holderOfDrawingPieceFor(@, "tool").heldDrawingChoice "tool"
  ```

- `_showPreview` becomes PUBLIC `showPreview` (a tool calls it): rename it and its callers; its comment says who
  calls it. `clearPreview` stays, public, in a category of the surface's own (name it `#: feedback`, with
  `showPreview` and `_previewContext`).
- `openPendingText` stays on the surface with two more parameters, its body otherwise unchanged:
  `openPendingText: (at, fontSize, color) ->` and `text = new TextWdgt "", fontSize: fontSize, color: color`. It
  moves to the category `#: the pending stamp`.
- The surface has no category `#: paint verbs` and no `#: drawing` rasterizer left (only `_previewContext`).
- The header comment (lines 1 to 25) is rewritten: the surface maps the pointer to drawing pixels, opens and
  closes the drawing's step, shows feedback, holds the pending stamp, and hands each press to a tool it makes.

### 4.5 The cell, the toolbox, the size cell

**`PaintToolbarWdgt`** (`authoring/PaintToolbarWdgt.coffee`):

```coffee
  # MY ROSTER: the names of the tool classes I show a cell for, in strip order: my one table's
  # (_toolFaces), then each tool class made here (PaintTool.namesMadeHere, in the order made) that
  # descends from one of them, so it has a face (_faceClassFor)
  _rosterKeys: ->
    Object.keys(@_toolFaces()).concat (each for each in PaintTool.namesMadeHere() when @_faceClassFor(each)?)

  _toolbarItemFor: (key) ->
    new CodeInjectingSimpleRectangularButtonWdgt (new (@_faceClassFor key) WorldWdgt.theme.toolbarGlyph), key

  # THE FACE of the tool class `name` names: my table's for it, else for the nearest superclass my table
  # holds (a tool made from the spray wears the spray can); undefined for a name of no tool or a tool
  # descending from none of mine
  _faceClassFor: (name) ->
    faces = @_toolFaces()
    toolClass = PaintTool.named name
    while toolClass?
      return faces[toolClass.name]  if Object::hasOwnProperty.call faces, toolClass.name
      toolClass = toolClass.__super__?.constructor
    undefined

  _toolFaces: ->
    PencilTool: Pencil2IconWdgt
    ToothpasteTool: ToothpasteIconWdgt
    SprayTool: SprayCanIconWdgt
    EraserTool: EraserIconWdgt
    FillTool: PaintBucketIconWdgt
    ColorPickerTool: ColorPickerIconWdgt
    LineTool: LineIconWdgt
    TextTool: TextIconWdgt
    RectangleTool: RectangleIconWdgt
    EllipseTool: EllipseIconWdgt
    FilledRectangleTool: FilledRectangleIconWdgt
    FilledEllipseTool: FilledEllipseIconWdgt
```

(`__super__` is the superclass's PROTOTYPE, CoffeeScript's convention, so the superclass is its `constructor`.)

**`CodeInjectingSimpleRectangularButtonWdgt`** (renamed in U3; the name is used here as it stands):

- constructor: `super toolKey, face: face, toolName: PaintTool.wordsFor toolKey`
- `colloquialName: -> PaintTool.wordsFor(@drawingChoice) + " tool"`
- its number child: `number = PaintTool.numberIn @drawingChoice`, the rest as today.
- `_memberToEdit`: only a tool MADE HERE is edited from its cell:

  ```coffee
  _memberToEdit: ->
    toolClass = PaintTool.named @drawingChoice
    return undefined unless toolClass? and SourceVault.isMadeHere toolClass.name
    {subject: toolClass.prototype, member: @_leadMemberOf toolClass}
  ```

  `_leadMemberOf toolClass`: the class's first own member, else the first of `strokeBegan`, `strokeMoved`,
  `strokeEnded`, `hovered` it answers (spike S1 decides whether an inherited member can be chosen as the
  inspector opens: §6.2).
- its rows, in both menus (`_addPaintToolMenuEntries`):

  ```coffee
  _addPaintToolMenuEntries: (menu) ->
    if world.parts.isAvailable "meta-tools"
      menu.addMenuItem "Make my own", @, "makeMyOwn", toolTip: "a tool of your own,\nmade from this one"
    menu.addMenuItem "Paint verbs", @, "openPaintVerbs", toolTip: "the verbs a tool's\ncode can use"
    return unless SourceVault.isMadeHere @drawingChoice
    menu.addMenuItem "Remove this tool", @, "removeThisTool", toolTip: "remove this tool\nfrom every toolbox"
    return
  ```

  "Edit code" stays where `Widget` adds it, and now shows only on a tool made here (`_memberToEdit` answers
  nothing on a stock cell; `Widget.buildContextMenu` then builds the cell's user-mode menu through
  `_userModeMenuTitle`, which the cell already answers). "Duplicate tool" is gone: "Make my own" on a tool made
  here is the same verb.
- `openPaintVerbs`: `menusHelper.openCodeBrowserAt "PaintTool", "paint verbs"`.
- `makeMyOwn`, the ruling's "duplicate first", ONE gesture: a subclass of my tool, in its package, under the
  next free name; my holder takes it in hand; the inspector opens on it. Through the door every reach into the
  lazy `meta-tools` part takes (`Widget.spawnInspector`, `basic-widgets/Widget.coffee:5471`, is the model and its
  comment has the law; `MenusHelper.openCodeBrowserAt`, `basic-widgets/menu-system/MenusHelper.coffee:52`, is its
  sibling). As they do, it ANSWERS A PROMISE of the browser it opened, undefined in it where nothing opened:

  ```coffee
  makeMyOwn: ->
    return Promise.resolve undefined unless world.parts.isAvailable "meta-tools"
    Promise.resolve world.parts.whenAllLoaded ["meta-tools"], =>
      # door-callback law (PartsRegistry's header): I can die while the part is in flight
      return if @destroyed
      original = PaintTool.named @drawingChoice
      return unless original?
      made = Refusal.saidBy @, => (new PackageRef SourceVault.partOf original.name).addClassNamed (PaintTool.aNameAToolMadeFromCanTake original), extending: original
      return unless made?
      @_holder().holdDrawingChoice "tool", made.name
      @spawnInspector made.prototype, member: @_leadMemberOf made
  ```

  `PackageRef` is named UNDER the `whenAllLoaded` line on purpose: `buildSystem/check-part-edges.js` reads a line
  indented under it as guarded. The part's load brings the class source text the code tools read (its
  `requiresSources`), so the door awaits nothing else; where the part is in already, the callback runs INLINE, so
  the class, the cell and the inspector stand in the cycle of the press (`spawnInspector`'s comment says why that
  matters to the suite). `Refusal.saidBy` is the seat a step's refusal is said from (§1.4): the name asked is a
  free one, so none is expected, and one that comes is said beside the hand instead of reaching the Error log.
- `removeThisTool`: the ordinary class removal (`PackageRef.removeClass`, which refuses by a thrown `Refusal`,
  destroys every inspector on the class, forgets it and tells the world), then every holder that held it holds the
  tool it was made from:

  ```coffee
  removeThisTool: ->
    return unless world.parts.isAvailable "meta-tools"
    world.parts.whenAllLoaded ["meta-tools"], =>
      return if @destroyed
      toolClass = PaintTool.named @drawingChoice
      return unless toolClass? and SourceVault.isMadeHere toolClass.name
      name = toolClass.name
      original = toolClass.__super__.constructor.name
      return unless Refusal.saidBy @, => PackageRef.removeClass toolClass
      User.everyHolderOfTheToolHolds name, original
      return
    return
  ```

  The removal's own notification destroys this very cell (§4.6), so everything read of the cell is read before
  the removal; a refusal (the tool has a tool made from it) leaves the cell standing to say it.

**`User`** keeps the holders' half and loses the variants' half (§4.9). One static replaces
`removeDrawingToolVariant`, its loop unchanged:

```coffee
  # EVERY HOLDER HOLDING THE TOOL `name` HOLDS `instead` from now on -- each window (FrameWdgt.instances:
  # the bin's and the shelf's among them) and each person, through its own write (holdDrawingChoice) --,
  # and in each a tool held before (previousDrawingTool) that names it names `instead`. Asked by what
  # removes a tool (the paint tool cell's "Remove this tool"), so no hand is left holding a name of nothing.
  @everyHolderOfTheToolHolds: (name, instead) ->
    holders = (each for each in Array.from(FrameWdgt.instances) when !each.destroyed).concat world.users
    for holder in holders
      holder.holdDrawingChoice "tool", instead  if holder.heldDrawingChoice("tool") is name
      holder.previousDrawingTool = instead  if holder.previousDrawingTool is name
    return
```

and `armedDrawingTool: 'pencil'` (`User.coffee:61`) becomes `'PencilTool'`.

**`DrawingSizeButtonWdgt.hasSomethingToActOn`** (`authoring/DrawingSizeButtonWdgt.coffee:59`): its last line
becomes `PaintTool.takesASize holder.heldDrawingChoice "tool"`.

### 4.6 The toolbox follows the classes that stand

Today a toolbox's cells are reconciled when the PERSON announces (their variants changed). A tool now comes and
goes as a class does, and every widget already hears that (`WorldWdgt.noteCodeChanged` runs each widget's
`_codeChangedNoSettle` inside one settle). In `app-kit/ToolbarWdgt.coffee`:

- rename `notePersonsDrawingChoicesOrToolsChanged` (270) to `noteDrawingChoicesOrToolsChanged`, its body
  unchanged (reconcile the keyed roster, then refresh every look), in its three mentions (270, 377, 388) and its
  comments;
- add:

  ```coffee
  # CODE CHANGED UNDER ME (WorldWdgt.noteCodeChanged, inside its one settle): a tool class may have come
  # or gone, or a tool's `sizes` changed, so my keyed roster is reconciled and every look re-derived, as
  # when the person's choices change.
  _codeChangedNoSettle: ->
    super
    # public-call-sanctioned: <the reason the same call carries in _subscribeToWhatMyToolsShow>
    @noteDrawingChoicesOrToolsChanged()
    return
  ```

- rewrite the header's paragraph on keys (lines 30 to 35) and the comments of `_reconcileRosterNoSettle` and
  `_subscribeToWhatMyToolsShow`: a key is a tool class's name; the classes that stand change the roster.

### 4.7 Saving and loading

Nothing new is written. A holder's tool is a string, saved as today. A tool class made here and every member a
person gave it are records of the world's `SourceEditsRegistry`, which a world save already writes and a load
already replays (§1.4). The paint-specific save and load code is deleted (§4.9).

Files written before this plan (no compatibility is owed: the owner's standing rule): a holder holding
`"pencil"` names no tool class, which is an empty hand, the existing meaning of a key that names nothing; a
drawing saved with injected members loads them as inert instance members; a user record carrying
`drawingToolVariants` is handled as spike S3 finds (§6.2). The load must not throw.

### 4.8 The swatch's second role (U2)

- **The verb** a subject opts into: `setTextColor(color)`. `StringWdgt` gains it (so `TextWdgt` has it):

  ```coffee
  # THE COLOUR I AM WRITTEN IN becomes `color` (a Color; none changes nothing): the verb a colour swatch
  # calls on the text in its reach (DrawingInkButtonWdgt). My colour is my style, as my font and my
  # weight are, but nothing mirrors it, so no one is told.
  setTextColor: (color) ->
    @setColor color  if color?
    return
  ```

  It is a verb of its own, not `Widget.setColor`, because every widget answers `setColor`: with no pending text
  the style a drawing hands over is its canvas (`WorldWdgt.editorStyleSubject`), and a swatch must not repaint
  that. A subject that wants a swatch to act on it answers `setTextColor` its own way (a sheet cell's style can
  later).
- **The door**: `world.editorStyleSubject ToolbarWdgt.hostWindowOf @`, the one every property tool uses. So the
  reach is Bold's: a band docked on a window acts on a focus in that window's reach, a floating band on the
  focus anywhere, and content in view mode hands over nothing. A text being typed on a drawing is the style its
  drawing hands over (`StretchableCanvasWdgt.textStyleSubject`), so it takes the swatch's colour too.
- **The cells**: `DrawingInkButtonWdgt` gains

  ```coffee
  # A PRESS ON ME: my colour becomes the ink my holder holds (HolderChoiceButtonWdgt.activated), and the
  # colour of the text in my reach, where there is one (_inkTheTextInReach)
  activated: ->
    super
    @_inkTheTextInReach @drawingChoice
    return

  # THE TEXT IN MY REACH IS WRITTEN IN `ink` from now on: what the editor focus hands the tools of the
  # window I work for (WorldWdgt.editorStyleSubject), where it answers setTextColor. Nothing in reach,
  # or a subject that takes no text colour (a drawing with no text pending), and only the ink changes.
  _inkTheTextInReach: (ink) ->
    subject = world.editorStyleSubject ToolbarWdgt.hostWindowOf @
    subject.setTextColor ink  if subject?.setTextColor?
    return
  ```

  and `MoreColorsButtonWdgt` becomes a subclass of `DrawingInkButtonWdgt` (it is the ink cell whose colour is
  asked at the press; it drops its own `drawingPiece` line), its `holdInkFromPrompt` ending with
  `@_inkTheTextInReach ink`.
  AS BUILT (U2b, after the owner's ruling (A)): the verb lives on the ink cells' common base instead,
  `HolderChoiceButtonWdgt._inkTheTextInReach`, and More colors stays its own class, its `holdInkFromPrompt` ending
  with that call: U2 measured six tests reading `instanceof DrawingInkButtonWdgt` as "a swatch holding a colour",
  which a More colors cell holding none would break; and a colour prompt answers editor chrome
  (`ColorPromptWdgt.excludedFromEditorFocusTracking`), so the text is still in reach when it answers.
- A swatch stays lit by its HOLDER's ink, never by the text's colour: one meaning of "active".

### 4.9 What is deleted (the mandate's list)

- Files: `authoring/DrawingTool.coffee`, `authoring/DrawingToolBase.coffee`.
- `User`: `drawingToolVariants`, `drawingTools` (fields and comments), `drawingToolVariantFor`,
  `addDrawingToolVariant`, `_nextDrawingToolVariantNumber`, `rewriteDrawingToolVariant`,
  `removeDrawingToolVariant` (replaced, §4.5), `replaceDrawingToolVariants`, `_sameMembers`.
- `CanvasGlassTopWdgt`: the two take-up fields, the six stroke fields, `_takeUpToolInReach`, `_toolInReach`,
  `_holderOf`, `_choiceToPaintWith`, `_closeStroke`, and (moved, not lost) the verbs and rasterizers.
- `Serializer._userRecord`: the variants' lines and comment. Near `Serializer.coffee:350`: the clause about a
  paint tool's stand-in (read the surrounding refusal; keep whatever serves a widget's own injected members).
- `Deserializer`: `_toolVariantsProblem`, `_toolMembersProblem` and their call (confirm by grep that nothing
  else calls them; a helper only they used goes too).
- `WorldWdgt`: `_restoreSnapshotToolVariants` and its call; the comments near 3279 that name it.
- `Widget.spawnInspector`: the `opts.holder` paragraph of its comment and the line
  `inspectee.noteEditDoorOpenedFor? opts.holder`; `inspectMemberToEdit` passes no `holder`, and its comment states
  the declaration as `{subject, member}`.
  `InspectorBrowserWdgt.showChoice`: the line `subject?.noteEditDoorOpenedFor? undefined` and its comment.
- Comments that name `DrawingToolBase` / `DrawingTool` as a case: `MemberRef.coffee` (header, `canEdit`,
  `codeReceiverOf`, `_notifyOfEdit`), `InspectorWdgt.coffee` (near 694 and 703), `Widget.coffee` (near 4610 to
  4727, 5398, 5676, 6276, 6352), `Serializer.coffee:56`, `SourceEditsRegistry.coffee:58`, `MemberListWdgt.coffee`
  (header), `MenusHelper.coffee` (`openCodeBrowserAt`'s comment), `ToolVariantNumberWdgt.coffee`,
  `src/macros/MacroToolkit.coffee` (`strokeKeptReason`'s words, until U4 deletes it). The sweep of U1's step 6
  finds every one. Rule: re-word each to what is true now. `MemberRef.canEdit` stays a
  capability query. KEEP the call `InspectorWdgt.noteSubjectsNameMayHaveChanged` in `MemberRef._notifyOfEdit`:
  an edit of a widget's own `colloquialName` still renames it; its comments take that example. Delete a
  PARAMETER or a BRANCH only where it served the paint tool alone and nothing else can reach it (say so in the
  ledger); when unsure, re-word the comment and leave the code.
- Build: in `buildSystem/check-coffee-syntax.js` the third check (the stock recipes) and its rule
  `STOCK_RECIPE_UNCOMPILABLE`, its header paragraphs, its summary clause; the matching plants and expectations of
  `check-coffee-syntax-selftest.js`; the entry at `lib/gate-advice.js:197`; the special case at
  `census-widget-conformance.js:61`; the rule's rows in `docs/architecture/lint-and-static-checks.md`. The stock
  tools are class members now, which the gate's first check compiles as it compiles every member.

---

## 5. Units

### U0 — Spikes (no source change; scripts under `Fizzygum-tests/.scratch/tool-as-class/`)

Run S1 to S4 of §6.2 and write each answer in the ledger before U1's first edit. Each has a decision rule; none
can stop the plan, they only settle a detail §4 leaves open.

### U1 — A paint tool is a class (one landing)

**Why one landing.** The stock tools and the person's tools flip together (a variant is a record of member text,
which only the old mechanism can run), and the build's dead-method and unresolved-send gates refuse a
half-moved tree (a `PaintTool` nothing makes, or a surface calling verbs it no longer has). So the source steps 1
to 7 are done without building, then the build is made green, then the tests are ported.

**Source steps, in order:**

1. `PaintTool.coffee` (§4.2) with the moved verbs and rasterizers (§4.4). Move by CUT and PASTE, then apply the
   two substitutions by hand, verb by verb; do not retype a rasterizer. Diff the moved region against the
   original afterwards: every changed line must be one of the substitutions or a row of §4.4's table.
2. The twelve tool classes (§4.3).
3. `CanvasGlassTopWdgt` (§4.4).
4. The cell, the toolbox, `User`, the size cell (§4.5); `ToolbarWdgt` (§4.6).
5. The deletions of §4.9 in `src/` (serializer, deserializer, world, inspector door, comments).
6. Sweep: `grep -rnE "DrawingTool|drawingToolVariant|drawingTools\b|_takenUp|memberCode|stockRecipes|stockMembers|noteEditDoorOpenedFor|nameTheSurfaceAnswers|colloquialNameForKey|_toolInReach|_strokeOpen|_closeStroke|_showPreview|notePersonsDrawingChoicesOrToolsChanged" src buildSystem ../Fizzygum-tests/Automator-and-test-harness-src`
   must print nothing but lines you can defend (the word "variant" survives in `ToolVariantNumberWdgt`, its
   appearance and the theme's role names: leave them, §9 Q6). Also
   `grep -rnE "[\"']pencil[\"']|[\"']spray[\"']|[\"']eraser[\"']|[\"']color picker[\"']" src` for a key written
   as a literal (an app's first tool, a demo).
7. The build's own files (§4.9, "Build").
8. `fg build`. Answer each gate finding by its class (`lint-and-static-checks.md` §3b). Expected, with the
   answer to give:
   - *unresolved send* in a tool class: a recipe names a verb that did not move, or a typo: fix the move.
   - *dead method*: a verb no stock tool calls (`polygon`, `previewPolygon`, `stamp`, `paintContext`,
     `drawingExtent`, `pixelAt`…). Spike S2 says how these pass today on the surface; give `PaintTool` the same
     standing, never delete a verb of the vocabulary.
   - *call separation / tier naming*: `showPreview` is public now; a `# public-call-sanctioned:` marker that sat
     in `_showPreview` may be stale (remove it if its gate says so); `ToolbarWdgt._codeChangedNoSettle` calls a
     public method and carries the marker. Run the tier-naming self-test before the gauntlet when a method is
     renamed (`Fizzygum-tests/scripts/tier-naming-audit/tier-naming-gate-selftest-headless.js`, also in the
     gauntlet's `selftests` leg; the static half runs at the build).
   - *complexity / stink ratchets*: a count that FELL is lowered in its baseline; a per-class budget `PaintTool`
     exceeds is raised in the same change with a dated one-line reason beside the number (the owner's rule:
     ratchets do not dictate design). Never split `PaintTool` to fit a count.
   - *part edges*: `PackageRef` named outside the `whenAllLoaded` indentation: move the line under it.
   - *syntax gate, helper strip*: a tool member whose compiled head declares a helper: report it (stop rule b).

**Rigs** (`Fizzygum-tests/scripts/`; a rig reads core internals inside `page.evaluate` bodies no CoffeeScript
search finds):

- `staleness-census.js` (near 164): `spawnInspector(PencilTool.prototype, { member: 'strokeBegan' })`.
- `menu-click-sweep-headless.js` (near 828 to 933): the "variant" recipe builds the cell of a class made here
  (`new PackageRef('authoring').addClassNamed('Pencil2Tool', { extending: PencilTool })`); the restore after each
  root forgets every tool class the root made (`PaintTool.namesMadeHere()` → `Class.forgetMadeAtRunTime(name)`,
  then `world.noteCodeChanged()`) and destroys the inspector windows "Make my own" opened. The sweep fires EVERY
  row, so "Make my own" runs on each root: a root that leaves a class behind changes the next root's menu.
  Its self-test `menu-click-sweep-selftest-headless.js` (near 176 and 374) plants on this cell's
  `_memberToEdit`: re-prove that plant on the final build and re-aim it if it no longer bites.
- `serialization-roundtrip-headless.js` and `lib/serialization-expectations.js`. The rig names the mechanism in
  about ten blocks between its lines 2600 and 6110 (list them:
  `grep -nE "DrawingTool|drawingToolVariant|drawingTools\b|armedDrawingTool|previousDrawingTool" scripts/serialization-roundtrip-headless.js`).
  Remove the expectations whose subject is gone, each with its check
  (`world.loadGuard.toolVariantMembersAsOneTextRefused`, `…toolMemberNotASourceRefused`,
  `…toolMemberWithASecondStatementRefused`, `world.users.toolVariantsBecomeTheFiles`,
  `world.users.aToolStandInRefusesTheSave`); re-aim `world.users.aToolSurvivesASnapshot` and
  `world.inspector.onAToolSurvivesSnapshot` at a tool class made here (the class, its edited member, a window
  holding its name, and the same stroke painting the same pixels after the round trip); in
  `userPreviousToolNotAKeyRefused`, `world.users.previousToolSurvivesASnapshot` and
  `world.users.inkAndStepSurviveASnapshot` only the keys become class names; edit the fixtures of
  `wellFormedEdgeShapesAccepted` and `serialize2.aStatementAfterAFunctionIsRefused` that name a paint tool. ⚠ An `EXPECTATIONS` name no
  backend reports is itself a MISMATCH: remove a name and its check together.

**Tests** (`Fizzygum-tests/tests/`, 600 at the stamp). Seventy-five name a tool key or the tool mechanism;
regenerate the list (run in `Fizzygum-tests/`, then reduce the paths to test names) with
`grep -rlE 'DrawingTool|drawingToolVariant|_takenUp|memberCode|memberSources|stockMembers|CodeInjecting|ToolVariantNumber|PaintToolbar|takesASize|DrawingChoice[ (]+"tool"|drawingChoice is|drawingPiece is "tool"|armedDrawingTool|previousDrawingTool' tests --include='SystemTest_*.js'`
Macro source is CoffeeScript inside a JavaScript template literal, in each test's
`<name>_automationCommands.js`; its four descriptive fields are in `<name>.js`. Three classes:

- **K, key only** (about fifty-five): the test arms a tool or states one as a premise, most through a helper of its
  own (`toolCellOf "pencil"`: the cell whose `drawingChoice` is the key). Apply the idiom table and nothing else;
  its pictures must not change.
- **G, reads the surface's private state** (about sixteen files name `_strokeOpen`, `_previousPoint`, `_strokeTrail`,
  `_toolInReach`, `_takeUpToolInReach`, `_holderOf`…): re-aim each read at where the fact lives now
  (`glass._strokeTool?` for "a stroke is open", `glass._toolClassInReach()` for the tool in reach, a tool
  instance's own fields for the stroke's state).
- **M, its subject is the old mechanism** (the table below): the INTENT is kept and re-aimed at the class
  mechanism, or the test is retired with its reason written in the ledger. Rewrite its four descriptive fields
  (`intent`, `scenario`, `assertions`, `provenance`) to match.

| Idiom today | Becomes |
|---|---|
| a tool key `"pencil"`, `"color picker"`, `"spray 2"` (armed, held, expected) | the class's name: `"PencilTool"`, `"ColorPickerTool"`, `"Spray2Tool"` (§4.3) |
| `DrawingTool.stockMembers("pencil").sizes.trim()` expecting `"[1, 4, 12]"` | `PencilTool::sizes.join(", ")` expecting `"1, 4, 12"` |
| `DrawingTool.of "spray"` (the object an inspector edits) | `SprayTool.prototype` (a class is edited through its prototype) |
| `tool.memberSources()` | `SprayTool.class.nonStaticPropertiesSources` (the class's own members' texts) |
| `person.drawingToolVariants` (what the person made) | `PaintTool.namesMadeHere()` |
| `person.addDrawingToolVariant "spray", members` (setup) | `made = (new PackageRef "authoring").addClassNamed "Spray2Tool", extending: SprayTool` (it answers the class), then per member `yield world.changeMethod "Spray2Tool", name, source` (a promise, taken by `yield`; `source` the code alone, no comment line) |
| `person.removeDrawingToolVariant key` (cleanup) | `PackageRef.removeClass classNamed name` (a subclass first; it THROWS a `Refusal` where it will not remove), holders put back |
| a refusal read off `world.inform`'s bubble after a direct call | the call inside `try` / `catch`, the caught `Refusal`'s `message` compared; a refusal through a menu row is still the bubble (`Refusal.saidBy`) |
| `DrawingTool.takesASize key` | `PaintTool.takesASize name` |
| the cell's "Edit code" on a STOCK cell | the row "Make my own" (then the inspector on the class it made) |
| an inspector titled "spray 2 tool" | titled by the class, `Spray2Tool` (the ordinary class inspector) |
| `"paint verbs"` of `CanvasGlassTopWdgt` | of `PaintTool` |

| Test (`SystemTest_macro…`) | Class | What it becomes |
|---|---|---|
| `FirstSaveOfAStandardToolMakesAVariant` | M | RETIRED, replaced by a new `MakeMyOwnMakesAToolAndOpensIt`: the row makes `Spray2Tool extends SprayTool` with no member, arms it on the cell's holder (a docked toolbox: its window; a floating one: the person), every toolbox gains its cell, the inspector opens on it; a Save of `sizes` there changes the next stroke and leaves `SprayTool` as it was |
| `EditCodeRowOpensTheToolsFirstMember` | M | on a tool made here the row opens the class inspector on its lead member; a stock cell offers no "Edit code" |
| `DuplicateAndRemoveAVariant` | M | "Make my own" on a tool made here makes `Spray3Tool extends Spray2Tool`; "Remove this tool" on `Spray2Tool` is then REFUSED (it has a subclass) and says so; removing `Spray3Tool` then `Spray2Tool` succeeds |
| `RemovedVariantFallsBackToItsOriginal` | M | every holder holding the removed class's name holds its superclass's (`User.everyHolderOfTheToolHolds`), `previousDrawingTool` included |
| `VariantsAreSavedWithTheWorld` | M | a tool class made here, its members and the holders naming it survive a world save and load; a load of a world without it forgets it |
| `VariantsReachEveryToolboxOfThePerson` | M | a class made (by the row, and by the code browser's Add) gains a cell in every toolbox, docked and floating, inside the same cycle; removed, every cell goes |
| `AVariantCellShowsItsNumber` | M | the cell of `Spray2Tool` wears the spray can and "2"; pictures unchanged if the words and number are derived right |
| `SixVariantsInAFewLinesEach` | M | six subclasses, each a few lines; at least one calls `super` (a thing a variant could not do) |
| `ToolCodeSaveRefusesCodeThatDoesNotCompile` | M | reduce to the paint half that remains true: a Save of code that does not compile in a tool class's member is refused and the tool paints as before. The door-by-door refusals of the old holder go (the ordinary class Save has its own tests) |
| `ToolMemberThatCannotBeMadeErrsOnce` | M | RETIRED: no member is made at use any more. Write in the ledger what a world file carrying a class member that does not compile does at load (the registry's replay), and whether a test already holds it |
| `PaintVocabularyReachesEveryVerb` | M | the vocabulary is `PaintTool`'s category `paint verbs`; a tool made here reaches every verb |
| `PaintVerbsRowOpensTheVocabulary` | M | the row opens the code browser on `PaintTool` at `paint verbs` |
| `DrawingToolReachesEveryDrawingOfItsHolder`, `TwoDrawingsKeepTheirOwnTools`, `PaletteDockUndockKeepsTheTool`, `ColorBandUndockedWorksForThePerson` | K+G | the holder rules are unchanged; an EDIT of a tool's class reaches every drawing's next stroke with nothing told (assert it where the test asserted the take-up) |
| `ACancelledStrokeLeavesNoPaint`, `PencilAndEraserPaintAtTheirSizes`, `OverflowRowPicturesTheWholeTool`, `ToolbarBandIsAsDeepAsAStrip`, `FindInCodeInUserModeAndWithNoReceiver` | K (they make or name a variant in passing) | the idiom table |

**Both drive modes.** Every test ported or written here passes by gesture and by script:
`fg test SystemTest_<name>` and `fg test SystemTest_<name> --drive=script`, each also with `--pointer=finger`
unless the test is mouse-only by its metadata. A test reaches the screen through the toolkit's verbs (a menu row
by `moveToItemOfMenuAndClick_InputEvents` and its siblings, a stroke by `strokeOnDrawing_InputEvents`, a click on a drawing
by `clickOnDrawing_InputEvents`): each carries its script body or its stated reason, and an act queued any other
way fails the script run with `DRIVE_UNCONVERTED`. Port an act as it is written today; do not replace a verb by
raw events. Pictures are captured by gesture only (a capture refuses `--drive=script`), and there is one set.

Rules for every test that makes a tool class: it removes the class and puts every holder back before it ends, and
its LAST assertion is `PaintTool.namesMadeHere().length is 0`. ⚠ A world reset between tests does NOT forget a
class made at run time (only a world load does: `SourceEditsRegistry.returnThePageToBootSources`), so a class
left behind adds a cell to every toolbox of every later test on that page. Prove each such test with a FOLLOWER
that pictures a toolbox, on both pointers:
`node scripts/run-sequence-headless.js SystemTest_<new> SystemTest_macroDrawWindowShowsEveryCellAtItsDefaultSize`,
then `… --pointer=finger`, then `… --drive=script`.

**New tests** (one plant per rule, §0.5 step 10):

- `MakeMyOwnMakesAToolAndOpensIt` (above).
- `AnEditOfAToolClassReachesTheNextStroke`: with a drawing open and one stroke made, an edit of the tool's class
  (its `sizes`) changes the second stroke; the surface holds no member of the tool and no tool between strokes
  (`Object.keys` of the surface names no hook; `glass._strokeTool` is undefined); the picker's press keeps the
  press for the picker and hands the hand back. Plant: cache the tool class on the surface at the first press.
- `AToolNamesItselfFromItsClass`: `PaintTool.wordsFor` and `numberIn` over the twelve stock names and
  `Spray2Tool`, `Pencil10Tool`, each expected written out; a name that names no class gives no tool
  (`PaintTool.named "pencil"`, `"Object"`, `"PaintTool"`, `"constructor"`, `undefined`).

**Docs, in this unit** (present tense, woven into the existing text, no dated notes):
`docs/architecture/paint.md` §2 (a stroke: the tool is made at the press and holds the stroke), §3 (the verbs
are `PaintTool`'s; what stays the surface's), §5 (a tool is a class), §6 (a tool of the person's own is a class
made here; "Make my own"), §7 (the random source is the stroke's tool's), §9 (writing a paint tool: a subclass,
`@surface` for what no verb says, `super`), §10 (what guards it); `docs/architecture/toolbars.md` §3's table row
for the paint tool cell, §4.2 (the surface asks for the class at use), §4.3 (a key is a class's name; the roster
follows the classes that stand), §8; `docs/architecture/serialization-duplication-reference.md` where it
describes the user record; `docs/architecture/lint-and-static-checks.md` (the retired rule);
`docs/architecture/widget-authoring-guidelines.md` and `src/macros/MACRO-PATTERNS.md` where they name the mechanism
(grep `DrawingTool`, `CodeInjecting` and a tool key in each); the three
`CLAUDE.md` files only if a sentence in them became false (each has a byte ceiling: `fg doc-narration`).
`docs/plans/paint-app-plan.md` §8: at "P3, tools as real classes" and at "Stock recipes as methods of a recipe
class", and §9 O9: one sentence each, "superseded 2026-12-08: `paint-tools-as-classes-plan.md`".

**Closes when:** §7.1 to §7.4 pass and the commit pair (Fizzygum, Fizzygum-tests) is made, on the owner's word
or the starting prompt's grant (§0.6 step 3).

### U2 — A swatch colours the text in its reach

1. Spike S4 first (which inspector pictures a new `StringWdgt` member moves).
2. Source: §4.8.
3. `fg build`; then the inspector member-list churn: `node scripts/derive-inspector-churn-set.js --check` (in
   `Fizzygum-tests/`), then `fg recapture-inspector`, looking at each picture (a new row `setTextColor` in a
   text's member list is the only change allowed).
4. New test `ASwatchColoursTheTextInItsReach`, on both pointers and in both drive modes (a swatch's press is a
   control's click, which plays by script as its activation), with these assertions and a plant for each:
   a floating colour band and a text in focus in a Docs window: a swatch's press makes the text that colour AND
   the person's ink that colour; a band docked on window A leaves a text in focus in window B as it was and
   colours one in A; a text in view-mode content is left as it was while the ink still changes; a text being
   typed on a drawing takes the swatch's colour and is stamped in it; a drawing with no text pending keeps its
   paper (the canvas's `color` unchanged); "More colors…" does the same with the colour picked.
5. Docs: `toolbars.md` §3 (the swatch's row: a mode cell that also acts on the selection) and a short §5.5 "A
   swatch's second role"; `paint.md` §4 (a pending text follows the swatches).
6. BACKLOG: re-word the item "A pending text keeps the size and ink it opened with" (the ink now follows; the
   size does not).

### U3 — The cell's name says what it is

`CodeInjectingSimpleRectangularButtonWdgt` injects nothing after U1. Rename the class and its file to
`PaintToolButtonWdgt`, in both repos (source, tests, rigs: the menu sweep names it in strings and in its
self-test), in one commit pair of its own. A class name is written in saved worlds; no compatibility is owed.
Check its drawn name first: the cell answers its own `colloquialName`, so no menu title moves; if a picture
moves, look at it before recapturing. The owner may strike this unit; nothing depends on it.

### U4 — A stroke by a call (added 2026-12-11)

**Why it is here.** Every SystemTest also runs in SCRIPT mode, which plays each act by a public method wherever one
exists, against the same reference pictures (`docs/archive/two-mode-tests-plan.md`, that arc closed 2026-12-11;
`src/macros/CLAUDE.md`, "Drive mode"). A tool's stroke has no public method: the toolkit's
`strokeOnDrawing_InputEvents` and `clickOnDrawing_InputEvents` (`src/macros/MacroToolkit.coffee`) keep their gesture
in script mode, giving `strokeKeptReason`, in 50 tests. The scripting API survey's gap 3
(`docs/archive/two-mode-tests-scripting-api-survey.md`) names the door. The owner ruled on 2026-12-11 that it is
built HERE, after U1, because U1 deletes and rewrites exactly what it would call (`_takeUpToolInReach`, the stroke
fields, the three handlers' bodies: §4.4), so it is built once. Clearing a drawing is NOT part of this unit: the
two-mode arc built it, as `StretchableCanvasWdgt.clear color` (one undoable step), with `setDrawingExtent` and
`drawingPixels()` beside it (`SystemTest_scriptWindowsAndADrawingByData`).

1. **Spike first (no source change; a script under `Fizzygum-tests/.scratch/tool-as-class/`).** Can the toolkit
   know, without playing the gesture, the drawing pixels the gesture's events deliver, in order: the press point,
   each move the primitive's schedule makes (`syntheticEventsMouseMovePressDragRelease_InputEvents` for a mouse,
   `syntheticEventsTouchDrag_InputEvents` for a finger, at the run's speed), the release point? Record a stroke's
   points from the handlers (a `--prelude=` plant logging each `pressMoved` point) and compare them with the
   schedule computed from the primitive's arguments. Decision rule: equal at both pointers and both densities on
   five paint tests → step 4 converts the verbs; not equal → the verbs keep their gesture (the door and its test
   still land), and the ledger says why.
2. **Source, `CanvasGlassTopWdgt`: one path for a press and a call.** Split the three handlers of §4.4 into private
   cores both the handlers and the door call: `_openStrokeAt point, toolClass` (from `@clearPreview()` to the
   tool's `strokeOpensAt`: the pending stamp committed, the drawing's step opened, the tool made, its seed asked),
   `_strokeReaches point`, `_closeStrokeAt point` (the release's `try`/`finally`). The handlers keep what is the
   pointer's (the pending stamp's target test, `bringToForeground`, `pos` mapped to drawing pixels) and call the
   cores, so a press and a call run one path. Then the door:

   ```coffee
   # A STROKE BY A CALL: the stroke of the tool in my reach through `points` (drawing pixels, one or more), as a
   # press at the first, moves through the rest and a release at the last lay it -- one undo step, the same seed
   # a press asks. Refused, by a thrown Refusal, where a press would lay nothing (no tool in my reach: my drawing
   # in view-mode content, or a holder holding none); a list with no point is an Error.
   strokeThrough: (points) ->
   ```

   Refusals follow the two-mode arc's contract: the model THROWS a `Refusal`, and the screen shows it as today's
   bubble (`src/Refusal.coffee`'s header).
3. **Tool choice by a call.** `CanvasGlassTopWdgt.holdTool name` and `holdPenSizeStep n`, each writing through
   `ToolbarWdgt.holderOfDrawingPieceFor @, piece`, the holder my window wears: `world.user.holdDrawingChoice`
   silently changes nothing for a drawing in a Draw window, which wears its own (the survey's §2, "a trap"). A name
   `PaintTool.named` does not answer is an Error.
   **Reaching the surface.** A program holds the DRAWING (`win.contents.drawingCanvas()`), and the drawing keeps no
   name for its surface: it finds it inline where it needs it (`StretchableCanvasWdgt.textStyleSubject`:
   `for each in @children when each.underlyingCanvasWdgt is @`), as forty tests do by hand. Give the drawing ONE
   query, `paintSurface()`, answering that child, and have `textStyleSubject` ask it, so the find is stated once;
   step 5's test reaches the surface through it. This is the default taken for §9.2's Q8 (whether the drawing
   should answer the stroke's doors itself, beside `clear` and `drawingPixels`).
4. **The toolkit (if the spike said so):** `strokeOnDrawing_InputEvents` and `clickOnDrawing_InputEvents` get a
   script body handing the spike's points to `strokeThrough` (a left click is a stroke of one point; another
   button keeps its gesture); `strokeKeptReason` is deleted. Measure first: the suite in script mode
   (`fg suite --drive=script`, then `--pointer=finger`, and at dpr 2), whose account then counts the strokes as
   actions where it counted them kept (`node scripts/drive-census.js <log>` in `Fizzygum-tests/`). A picture of paint that differs is a stop
   (§0.5 step 8 (a)): fix the points, never recapture.
5. **Test** `SystemTest_scriptStrokeByACall` (tagged `scriptingApi`, as its family is), values only, by call: a stroke paints its ink at its points
   (`paintingColorAt`) and the paper beside them; it is one undo step (`undo` brings the paper back); a drawing
   in view-mode content refuses (a `Refusal`, the paper unchanged); `holdTool` in a Draw window changes that
   drawing's next stroke and not `world.user`'s choice; an empty list is an Error. A plant for each (§0.5 step
   10); the follower on both pointers.
6. **Docs:** `paint.md` (a stroke by a call; the one path), the survey's item 3 (BUILT), `src/macros/CLAUDE.md`
   ("Drive mode": the stroke verbs' script body) and `src/macros/MACRO-PATTERNS.md` ("Paint").
7. **Gates:** `fg presuite`; the plants on the final build; the gauntlet is U5's.

### U5 — Close

One `fg gauntlet` over U2, U3 and U4 together. Then: every BACKLOG line of §9.2 handled as written there; the closed
ones moved VERBATIM into this file's "BACKLOG ledger" section (`docs/README.md`, rule 3); the memory note and
this plan's status updated; the final summary and the commit messages shown to the owner. The plan moves to
`docs/archive/` (with its `archive/INDEX.md` line) only when the owner says the arc is closed.

---

## 6. Risks, and what was measured

### 6.1 The prototype (run 2026-12-08, no source change): 41 checks of 41 passed

`Fizzygum-tests/.scratch/tool-as-class/probe.js` (with `result.json`, `run1.log`, `inspector-on-variant.png`)
made `PaintTool` and tool classes in the page through the real `PackageRef.addClassNamed` and `MemberRef`, and
pointed the surface's hooks at an instance of the class the holder names. Measured on `index.html` at dpr 1 and on
`index-sw.html` at dpr 1 and 2:

- the pencil, the toothpaste (helpers) and the spray (seeded random) as classes paint drawings BYTE-IDENTICAL to
  the stock tools' (dpr-1 hashes `76fbb625`, `4cc1b195`, `1cd12915`);
- an edit of the class equals the stock variant with the same edit (`8a7ffe5d`), reaches an open drawing's next
  stroke with nothing taken up, and undone gives the stock drawing again;
- `Pencil2Tool extends PencilTool` with ONE member calling `super` equals the stock variant (`d0a1689d`);
- nothing paint-specific is kept: no variant on the person, no function on the surface;
- a saved world loads on two fresh `index.html` pages with the authoring part ABSENT at boot (asserted:
  `ImageWdgt`, `DrawingTool`, `PaintTool`, `PackageRef` all undefined before the load): every class stands under
  its superclass, a run-time subclass of a lazy part's class stands, the restored window holds `"Pencil2Tool"`
  and paints on, no console error.

Run again on 2026-12-11, on the tree of this plan's stamp: 41 of 41, every hash above unchanged
(`run2-2026-12-11.log` beside it). Its one change since: a member a class does not record yet is made its own by
`changeSource`, where `add()` now throws a `Refusal` for a name the subject already answers (an inherited member).

It does not run on a tree where U1 has landed (it drives the stock mechanism as its control). What it did NOT
cover is this plan's work: the verbs really moved (it forwarded them), strokes through the real pointer, the
cells and rows, the test ports, the production profile.

### 6.2 Spikes (U0), each with its decision rule

- **S1. Can an inspector open on a fresh subclass with an INHERITED member chosen?** In a page probe: make
  `Spray2Tool extends SprayTool`, call `world.spawnInspector Spray2Tool.prototype, member: "strokeBegan"`, read
  whether the member list shows and chooses it (`InspectorBrowserWdgt.chooseMember`, 560; the list's Inherited
  toggle, `MemberListWdgt.showingInherited`). *Rule:* if yes, `_leadMemberOf` is "first own member, else first
  hook answered". If no, find the smallest honest way for the door to open with Inherited showing (an option of
  the door that sets the list's own toggle, the field being its one truth), and if that needs more than a few
  lines, open the inspector with nothing chosen and file one BACKLOG line (§9.2). Take a picture for the owner
  either way.
- **S2. How do the surface's verbs that no stock tool calls pass the dead-method gate today?** Read the gate's
  row in `lint-and-static-checks.md` and its script; find the marker or the reader that keeps `polygon`,
  `stamp`, `paintContext` alive. *Rule:* `PaintTool` takes the same standing; if they pass because recipe
  STRINGS are read as references, the class bodies now are the references for the verbs in use and the others
  need the gate's stated marker with a true reason ("a verb of the paint vocabulary, called by a person's tool").
- **S3. What does a load do with a file written before this plan?** Save a world today (before U1) with a
  variant, a window holding it and a stroke; after U1's source steps, load it. *Rule:* it must load without a
  throw and without a console error; a hand holding an old key is empty. If the user record's unknown field is
  refused by the vetter, that is acceptable only if it is refused in words, up front, with the world untouched.
  Write the outcome in `paint.md` §6 in one sentence.
- **S4. Which pictures does a new `StringWdgt` member move (U2)?** In a `--prelude=` file, add the member
  through the meta-object (`MemberRef.of(StringWdgt.prototype, "setTextColor").changeSource source`, as the
  prototype's `p.setMember` does) and run the suite once: the failing set is the prediction. Compare it with
  `scripts/inspector-churn-set.json`. *Rule:* a failing test outside the churn set is looked at before U2 starts.

### 6.3 Central risks

| # | Risk | Guard |
|---|---|---|
| R1 | A moved verb or rasterizer changes a pixel | §7.2: no drawing reference is recaptured in U1; the move is cut-and-paste under two substitutions, diffed |
| R2 | The stroke's order of events changes (trail, feedback, hook, length) | the handlers and the three stroke methods are given whole in §4.2 and §4.4; the tests of a stroke held still, a cancelled stroke, the fast pencil and the toothpaste read that order |
| R3 | A gate refuses the new shape and the shape gets bent to fit | answer by class (§5 U1 step 8); budgets are raised with a reason; stop rule (b) |
| R4 | A test leaves a tool class behind and every later toolbox on its page grows a cell | the last assertion and the follower proof (§5); a class is page state, a reset does not forget it |
| R5 | The menu sweep's "Make my own" on every root leaves classes and inspector windows | the rig's per-root restore (§5, Rigs) |
| R6 | The tool instance keeps the surface alive after a stroke | `_strokeTool` is cleared at the release and the cancel and is in both transient lists; a hover's instance is never stored. `fg vmtruth` (gauntlet wave C) is the check |
| R7 | A save in the middle of a stroke writes a `PaintTool` | `_strokeTool` in `@serializationTransients` and `@copyTransients` |
| R8 | Member lists move inspector pictures | U1 adds no member to a class an inspector test pictures (check `inspector-churn-set.json` for `User`, `FrameWdgt`, `ToolbarWdgt`: `_codeChangedNoSettle` is an override, a new own member of `ToolbarWdgt`); U2's is predicted by S4 |
| R9 | The production tree differs from the dev tree | `fg homepage` after U1 (§7.4); the authoring part is lazy there and the tool classes arrive with it |
| R10 | "Make my own" lands a cycle late and a test measures it | every already-loaded case of the door is synchronous, as `spawnInspector`'s is; the harness page ships every part eagerly |
| R11 | A removal is refused for a reason the row's words do not prepare a person for | the refusal is the ordinary one, said beside the hand (`PackageRef.whyClassCannotBeRemoved`); the test of §5 asserts its words for a tool with a subclass |
| R12 | A drawn name moves (a tooltip, a menu title, an overflow row) | `PaintTool.wordsFor` gives today's words exactly; the test `AToolNamesItselfFromItsClass` writes them out |
| R13 | A ported test passes by gesture and fails by script (an act with no script path, a refusal read off a bubble a direct call no longer shows) | each ported test run in both modes before the presuite (§5, "Both drive modes"); the presuite's `script` leg; `DRIVE_UNCONVERTED` names the act |
| R14 | A step now throws where the plan's reader expects an answer of false (`addClassNamed`, `removeClass`, a member's `add`) | §1.4 states the contract; the cell's two doors take their step through `Refusal.saidBy`; a test calling a step directly catches |
| R15 | A commit point costs about seventy minutes, so a failure found there costs a second run | everything the gauntlet runs that the unit touches is run alone first, one at a time: `fg menusweep`, `fg lazyprobe` (the gauntlet's `parts` leg), the two serialization rigs (`node scripts/serialization-roundtrip-headless.js`, then `node scripts/serialization-file-roundtrip-headless.js`, in `Fizzygum-tests/`), `fg finger`, `fg suite --dpr=2` |

---

## 7. Verification protocol

All commands by absolute path; `fg` prints its own usage when run bare.

1. **Inner loop:** `/Users/davidedellacasa/code/Fizzygum-all/fg build`, then one test:
   `/Users/davidedellacasa/code/Fizzygum-all/fg test SystemTest_<name>`, and again with `--drive=script` (one run
   at a time: `fg` refuses a second beside it). Then `/Users/davidedellacasa/code/Fizzygum-all/fg presuite` (about
   8 minutes: the suite at dpr 1 by gesture and by script, the paint audit, the dpr-2 rider).
2. **The pixel oracle of U1.** After U1 the suite passes with NO drawing recaptured. The only pictures U1 may
   change are of (a) an inspector on a tool (its title and member list are a class's now), (b) a paint cell's
   menu (its rows changed). List each changed picture in the ledger with its one-line reason, after looking at it
   (`fg diffpage <test>`). A changed picture of paint on a drawing is a bug in the move: stop rule (a).
   Recapture through `fg recapture <names> --dprs=1,2` and again with `--pointer=finger`; build first; restore
   any record a recapture rewrote without changing.
3. **Plants and followers** (§0.5 step 10, §5): every new test's plants, re-run on the unit's final build; the
   follower sequences on both pointers, zero `WORLD_INVENTORY_` lines.
4. **Commit point:** `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in
   the background (32 legs, about 70 minutes: every suite replay has a `-script` twin); then
   `/Users/davidedellacasa/code/Fizzygum-all/fg homepage` (the production tree boots, round-trips a world and
   loads worlds that define classes). A leg that fails is run once more alone, as a diagnostic, and the run fails
   either way: `FAIL(passed-alone)` points at load, `FAIL` at the change. Read the leg's log
   (`/tmp/fg-<leg>.log`) before running anything again.
5. **By hand, once, for the owner** (pictures into `Fizzygum-tests/.scratch/tool-as-class/review/`, a local HTML
   page, opened): a Draw window; "Make my own" on the spray; the inspector that opens; an edit of `sizes`; the
   next stroke; the toolbox with its new cell; U2's swatch colouring a paragraph in a Docs window and a text
   being typed on a drawing. Real pictures BEFORE the last gauntlet.

---

## 8. Rejected alternatives (do not re-attempt)

- **Keep the tool object, pass the surface to each hook** (`strokeBegan: (surface, pos) -> surface.dot …`): the
  copy goes, but the special holder, the variants' records, their save, load, vetting and gate all stay, and
  every recipe's text changes. It removes one form of four.
- **Forward the verbs** (`PaintTool.dot: -> @surface.dot arguments...`, the prototype's shortcut): 26 methods
  that say nothing, two homes for one vocabulary, and the inspector on a tool lists forwards instead of the code
  that paints.
- **Keep the stroke's state on the surface, with the tool reading it**: either the tool reads another object's
  private fields, or the five stroke verbs exist twice. The instance is the stroke (R-E) and the surface forgets
  nothing because it holds nothing.
- **Cache the tool instance on the surface between strokes**: a second thing to keep true (which class, whose
  random source). An instance is one small object per press or hover.
- **A key table beside the classes** (holders keep holding `"pencil"`, a table maps keys to classes): a second
  name for every tool, and a registry a class made at run time must join. The class's name is the key, asked of
  `classNamed`, the house rule for a name that is data.
- **Copy at the first Save** (today's rule: editing a stock tool silently makes a variant): an edit that lands
  somewhere other than where it was typed. It is what needed `sourceChanged`, the re-keyed object and the
  remembered holder. "Duplicate first" makes the copy the person's stated act (ruling 2).
- **Edit a stock tool in place, with a "back to standard" row**: rejected by the paint plan (it loses having
  both) and still rejected. A person who wants it can edit `PencilTool` in the code browser, the ordinary act.
- **"Duplicate tool" as a sibling holding copies of the members**: a second verb beside "Make my own", and
  copied code where inheritance says the same thing. Its cost, stated: a tool with a tool made from it cannot be
  removed first (§9.2).
- **`Widget.setColor` as the swatch's verb**: every widget answers it; a swatch would repaint a drawing's paper
  or a window's body. The verb is one a subject opts into.
- **A type test in the swatch** (`subject instanceof StringWdgt`): the family asks a verb, never a type.
- **A colour cell in the property family beside Bold, separate from the swatch**: two colour controls, one for
  ink and one for text, in one band. The owner chose one swatch with both roles.
- **Tools outside paint as classes a person duplicates** (a "Make my own" on Bold): out of scope; property tools
  are already ordinary classes edited in the code browser. A roster that grows is the paint toolbox's alone.

---

## 9. Questions

### 9.1 Ruled

- Tools are classes; "duplicate first"; a swatch colours the selection (§0.3, owner, 2026-12-08).
- A holder's key is the class's name (§8, "a key table").
- "Make my own" arms the new tool on the holder its cell works for (the paint plan's open questions on which
  hand a first Save arms dissolve: the make and the arm are one gesture, at the cell).
- A tool made from a tool made here is its subclass (§8).
- More colors colours the text in reach too, as a swatch does: a colour prompt is editor chrome (it has no field a
  person types into), so the editor focus survives a press inside it and its answer asks the reach a swatch's press
  asks; More colors does not keep the text its press found (owner, 2026-12-11, choosing (A) of the BACKLOG item
  "A colour picked in More colors reaches the ink only", which U2 measured and asked).

### 9.2 Open, each with the default this plan takes, and the BACKLOG

Execute the default; file each as written (a BACKLOG item is one line of at most 325 characters:
`fg doc-narration` checks). Lines are quoted by their opening words as they stand in `docs/BACKLOG.md` under
`plans/paint-app-plan.md`.

| | Question | Default taken | BACKLOG |
|---|---|---|---|
| Q1 | A tool with a tool made from it cannot be removed first (the ordinary class rule). Keep, or copy members instead of subclassing? | keep | new line, owner-pending, reachable, low |
| Q2 | A tool class removed through the code browser's own Remove leaves hands that held it empty; the cell's row falls back. One outcome for both? | as is | new line, reachable, low |
| Q3 | A tool class named by hand with no number shows no badge; one extending `PaintTool` directly has no face and no cell | as is | noted in this plan's ledger only (a developer's reach) |
| Q4 | Should a text toolbar carry ink cells, or Docs wear the colour band? Today a swatch reaches a text from a floating or docked colour band only | no change | new line, owner-pending |
| Q5 | Should a size cell restyle a pending text? | no | the re-worded "A pending text keeps the size…" |
| Q6 | The word "variant" in `ToolVariantNumberWdgt`, its appearance and the theme's roles | keep the names | noted in this plan's ledger only |
| Q7 | A guard at every test reset for a class made here and left behind (R4) | not in this arc | new line, low |
| Q8 | The stroke's doors sit on the paint surface (the survey's gap 3). Should a program reach them through the drawing's query (`drawing.paintSurface().strokeThrough points`), or should the drawing answer `strokeThrough`, `holdTool` and `holdPenSizeStep` itself, beside `clear` and `drawingPixels`? | the query (U4 step 3) | new line, owner-pending |

Existing lines under `plans/paint-app-plan.md`:

- CLOSED by this plan, moved verbatim to the ledger below: "The holder a cell's "Edit code" came from takes the
  new variant…", "A tool edited from no cell arms its new variant nowhere", "Two cells opening one tool: the last
  door opened is armed", "Add…, Duplicate…, Rename… and Remove on a standard tool each make a variant",
  ""Duplicate tool" arms nothing", "A Save in an inspector left open on a removed variant makes a new one", "A
  Save in an inspector restored from a file makes a new variant".
- RE-WORDED to the class mechanism, kept open: "Variants grow a floating toolbox…", "A removed variant's number
  is given again" (the next name is the first free one), "A window file holding a variant its reader lacks
  paints nothing" (check what a widget file carries of a class made here, then state it), "A variant's number
  shows on the colour behind it", ""Paint verbs" is offered in user mode too", "A variant that paints its own
  colour leaves the band's ink lit", "Tools outside paint are not recipes" (every tool is class code now; only a
  paint cell offers "Make my own").

---

## 10. References

- `docs/architecture/paint.md` — the paint subsystem as it stands (this plan rewrites §2, §3, §5, §6, §7, §9).
- `docs/architecture/toolbars.md` — kinds of tool (§3), holders and the surface (§4), the property door (§5).
- `docs/plans/paint-app-plan.md` — §1 (the mechanism it built), §8 (the rejection this plan reverses), §9 O4, O9,
  O21.
- `docs/architecture/lint-and-static-checks.md` — every gate, its blind spot, and §3b (answering a finding).
- `docs/architecture/widget-authoring-guidelines.md`, `constructor-and-parameter-conventions.md`.
- `src/macros/CLAUDE.md`, "Drive mode" (a test by gesture and by script; the account and its gate), and
  `docs/archive/two-mode-tests-plan.md` with its survey, `two-mode-tests-scripting-api-survey.md` (§2 and gap 3:
  the stroke's door, U4). `src/Refusal.coffee` (how a step refuses, and the seat that says it).
- `docs/architecture/serialization-duplication-reference.md`; `docs/architecture/build-and-packaging.md`
  (parts, lazy parts, the reflective layer).
- `Fizzygum-tests/CLAUDE.md` (macro tests, plants, followers, recapture), `Fizzygum-tests/DETERMINISM.md`.
- The prototype: `Fizzygum-tests/.scratch/tool-as-class/` (§6.1).
- Lessons this plan leans on (the owner's memory notes, restated where used): run the stock mechanism before
  patching hook names onto the surface's prototype; a unit adding members moves inspector pictures; look at
  every changed picture; re-run plants on the final build; build once after adding a test (the build's gates
  read macro sources); a macro helper must not reuse an outer name; never compare a tool as a JSON string.

---

## 11. Start prompts

The run is longer than one session (§0.6). Two ways to start it; in both, the LEDGER carries the state from one
session, or one wake-up, to the next.

### 11.1 One session at a time (the owner approves each commit)

Paste into a fresh session; paste it again, unchanged, into each later one.

```
Execute the plan /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/paint-tools-as-classes-plan.md,
cold, continuing from where its LEDGER says.

1. Orient: run /Users/davidedellacasa/code/Fizzygum-all/fg status; read Fizzygum-all/CLAUDE.md,
   Fizzygum/CLAUDE.md, Fizzygum-tests/CLAUDE.md; then the plan WHOLE before any edit (a later session:
   its §0.5, §0.6, the unit in flight, and the LEDGER).
2. Follow its §0.5 and §0.6 exactly: the LEDGER at Fizzygum-tests/.scratch/tool-as-class/LEDGER.md, a
   green `fg presuite` baseline before the first edit, units in order U0 (spikes), U1, U2, U3, U4, U5.
3. U1 is one landing: source steps 1-7 without building, then `fg build` and the gates, then the rigs
   and the tests by the plan's tables, each test in both drive modes, then `fg presuite`, plants,
   followers, one `fg gauntlet`, `fg homepage`.
4. The pixel oracle: no picture of paint on a drawing may be recaptured in U1. If one differs, stop
   and report.
5. Never commit or push without my word: at the end of each unit show me the summary, the changed
   pictures (a local HTML review page) and the commit message, and wait.
6. Stop and report on any of the plan's stop rules (§0.5 step 8).
```

### 11.2 As a loop (unattended, under stated grants)

Paste into a fresh session, once. Strike a unit from "Units:" to leave it out (U3 is the one nothing depends on;
U4 needs U1). Strike a grant not given: without grant 1 the loop stops at each unit's commit and waits. To rule a
question of §9.2 yourself, replace "take the defaults" with the rulings.

```
/loop Execute the plan
/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/paint-tools-as-classes-plan.md. Read it whole
at the first firing; at every firing re-orient as its §0.6 says (fg status, then
/Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests/.scratch/tool-as-class/LEDGER.md) and continue from
where the LEDGER says.

Units: U0, U1, U2, U3, U4, U5.
Attended: no, schedule your own wake-ups. I read the LEDGER's digest and the review page when you stop.
Open questions of the plan's §9.2 (Q1 to Q8): take the defaults.

Grants for this loop:
1. commit each unit when its gates pass as the plan's §7 states them, one commit per repo, Fizzygum first,
   each message written to a file and copied into the LEDGER; push U1 after its green gauntlet and
   `fg homepage`; push U2, U3 and U4 together after U5's green gauntlet;
2. recapture the pictures the plan allows to change (U1: a tool's inspector and a paint cell's menu; U2: the
   inspector member lists a new text member moves; U3: what the rename moves), each looked at first and
   explained in the LEDGER, mouse then finger; never a picture of paint on a drawing in U1;
3. ratchet moves as the plan's U1 step 8 states them (a budget raised with a dated reason beside the
   number; an invariant fixed at its cause, or the loop stops);
4. the rigs and expectations ported as the plan's U1 lists them, and the syntax gate's stock-recipe rule
   retired with its plants.
Anything needing a new product decision, or a change to what another gate's rule judges, is asked in the
digest and does not stop the rest. A stop rule of the plan's §0.5 step 8 stops the loop.
```

---

## BACKLOG detail (open items, moved from docs/BACKLOG.md)

(none yet)

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

(the executing session moves the lines §9.2 closes here, verbatim, as it closes them)

- [x] **U0, the spikes** — four questions settled on the real build before the first edit: the inspector on a fresh subclass, the verbs no stock tool calls, a file written before the plan, a new text member's pictures (§6.2).
  CLOSED by U0 (2026-12-11): S1 to S4 answered on the real build before the first edit; their results in the
  arc's ledger (`Fizzygum-tests/.scratch/tool-as-class/LEDGER.md`).
- [x] **U1, a paint tool is a class** — `PaintTool` holds the verbs and the stroke, twelve stock tool classes, a person's tool is a class made here, "Make my own" on a cell; the recipe table, the tool object, the variants and their save, load and build rule go (§4, §5).
  CLOSED by U1 (2026-12-11): `docs/architecture/paint.md` §2, §3, §5, §6, §9 and `toolbars.md` §4 state the
  mechanism as it stands.
- [x] **U2, a swatch colours the text in its reach** — a press holds the ink and calls `setTextColor` on what the editor focus hands the tools, with Bold's reach; a text being typed on a drawing follows the swatches (§4.8).
  CLOSED by U2 (2026-12-11): `docs/architecture/toolbars.md` §5.5 and `paint.md` §4 state it. More colors is
  left as it was: a press inside its prompt makes the prompt the editor focus, so its answer cannot ask the reach
  (the BACKLOG asks the owner, "A colour picked in More colors reaches the ink only").
- [x] **U3, the paint cell's class named for what it is** — `CodeInjectingSimpleRectangularButtonWdgt` injects nothing after U1: `PaintToolButtonWdgt` (§5); the owner may strike it.
  CLOSED by U3 (2026-12-11): the class and its file are `PaintToolButtonWdgt` in both repos; `docs/archive` and
  the plans keep the old name, each a record of its own time.
- [x] **U4, a stroke by a call** — `CanvasGlassTopWdgt.strokeThrough points`, one path with a press's; `holdTool` / `holdPenSizeStep` through the window's holder; the toolkit's stroke verbs a script body if a spike says the points can be known; the two-mode arc's gap 3, built once on the tool classes (owner 2026-12-11; §5).
  CLOSED by U4 (2026-12-11): `docs/architecture/paint.md` §2 states the one path and the doors
  (`strokeThrough`, `holdTool`, `holdPenSizeStep`, the drawing's `paintSurface()`), tested by
  `SystemTest_scriptStrokeByACall`; the spike said the points can be known, so in script mode the stroke verbs lay
  their strokes through `strokeThrough` under a mouse (`src/macros/CLAUDE.md`, "Drive mode"), a finger keeping its
  gesture as every converted drag verb's does, and `strokeKeptReason` is gone.
- [x] **A colour picked in More colors reaches the ink only** — a press inside a prompt makes what it lands on the editor focus (a prompt is no editor chrome, `MenuWdgt.excludedFromEditorFocusTracking`), so More colors' answer cannot ask the text in reach as a swatch's press does: it would find the prompt's own OK (measured in U2; `MoreColorsButtonWdgt.holdInkFromPrompt`), so the plan's §4.8 for More colors waits: its answer inking the text, and its class becoming a `DrawingInkButtonWdgt` to share that verb (six tests read that class as "a swatch holding a colour") — RULED (owner, 2026-12-11): (A), a colour prompt is editor chrome (`ColorPromptWdgt.excludedFromEditorFocusTracking`: it has no field a person types into, the reason `MenuWdgt` gives a prompt the focus), so the focus survives it and the answer colours the text a swatch's press would; not (B), More colors keeping the text its press found (a widget held from press to answer, which a Close would leave held). To land before U5's gauntlet, with a test of its own — reachable, low.
  CLOSED by U2b (2026-12-11, the owner's ruling (A)): `ColorPromptWdgt` answers editor chrome, and More colors'
  answer colours the text in reach through the ink cells' one verb (`HolderChoiceButtonWdgt._inkTheTextInReach`,
  moved up from the swatch's class; More colors stays its own class); `toolbars.md` §5.5 states it, and
  `SystemTest_macroASwatchColoursTheTextInItsReach` gains its check (f).
- [x] **The holder a cell's "Edit code" came from takes the new variant, whatever it held** — opened from a palette's pencil cell while its window held the eraser, the first Save leaves the window holding "pencil 2" (U7, the plan's §4.8) — OWNER-PENDING: keep, or arm only a holder holding the original? — reachable, low.
  CLOSED by U1 (2026-12-11, filed at U5): an edit writes the class it was opened on and makes no new tool, so no holder is armed by a Save; "Make my own" makes the class and arms the holder a press on its cell arms (`PaintToolButtonWdgt.makeMyOwn`, `paint.md` §6).
- [x] **A tool edited from no cell arms its new variant nowhere** — an inspector restored from a file, opened by "Open in a new inspector" or reached by a browser's step names no holder, so its first Save makes a variant no hand holds (U7) — OWNER-PENDING: arm the person's hand then? — reachable, low.
  CLOSED by U1 (2026-12-11, filed at U5): a Save makes no tool, from any door: it writes the class's member, and only "Make my own" arms a holder.
- [x] **Two cells opening one tool: the last door opened is armed** — the tool remembers one holder, the one whose "Edit code" opened it last (U7) — OWNER-PENDING: keep? — reachable, low.
  CLOSED by U1 (2026-12-11, filed at U5): a tool remembers no holder: "Make my own" arms its own cell's holder as it makes the class, and an edit arms none.
- [x] **Add…, Duplicate…, Rename… and Remove on a standard tool each make a variant** — a standard tool is never edited, whatever the member gesture (U7) — OWNER-PENDING: keep, or have some gestures refuse on a standard tool? — reachable, low.
  CLOSED by U1 (2026-12-11, filed at U5): a stock tool is a shipped class, edited as one, never by making a tool; a person's own is a subclass made by "Make my own".
- [x] **"Duplicate tool" arms nothing** — the copy ("spray 3") gets a cell in every toolbox, and every hand keeps what it held (U7) — OWNER-PENDING: arm the copy where its menu was opened? — reachable, low.
  CLOSED by U1 (2026-12-11, filed at U5): the row is gone; "Make my own" makes a subclass and arms the holder a press on its cell arms.
- [x] **A Save in an inspector left open on a removed variant makes a new one** — the tool is no longer the person's own, so its edit makes its family's next variant (U7) — OWNER-PENDING: keep, or refuse the Save? — reachable, low.
  CLOSED by U1 (2026-12-11, filed at U5): "Remove this tool" destroys every inspector on the class it removes (`PackageRef.removeClass`).
- [x] **A Save in an inspector restored from a file makes a new variant** — the restored tool is a copy, so its edit makes "spray 3" and never writes over the person's "spray 2" (U7) — OWNER-PENDING: keep? — reachable, low.
  CLOSED by U1 (2026-12-11, filed at U5): a Save writes the class the inspector names, as any member edit does; a class the file defines rides its `sourceEdits` and is made again before the inspector comes back.
- [x] **U5, close** — the lines above under `plans/paint-app-plan.md` that this plan closes or re-words, and eight questions with the default each takes (§9.2).
  CLOSED by U5 (2026-12-11): the seven lines this plan closes are above, each with its note; the seven it re-words
  and Q1, Q2, Q4, Q7 and Q8's new lines stand in `docs/BACKLOG.md`; Q5's line was re-worded by U2.
- The BACKLOG section's note, moved here when the section left the index with no open item (2026-12-12):
  AUTHORED 2026-12-08; the owner reopened the paint plan's §8 rejection of tools as classes the same day, after a prototype with no source change passed (the plan's §6.1); landed: U0, the spikes, U1, a paint tool is a class, U2, a swatch colours the text in its reach, U3, the cell's class named for what it is, U4, a stroke by a call, U2b, More colors colours the text too, and U5, the close, 2026-12-11; the plan stays in plans/ until the owner closes it.
- Noted here only (§9.2): Q3, a tool class named by hand with no number shows no badge, and one extending
  `PaintTool` directly has no face and no cell (a developer's reach; as is); Q6, the word "variant" stays in
  `ToolVariantNumberWdgt`, its appearance and the theme's `toolVariantNumber` role (the names kept).

