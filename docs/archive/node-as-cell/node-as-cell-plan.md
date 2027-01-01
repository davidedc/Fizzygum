# A calculating node is a cell outside a sheet

**One formula, compiled once, for a sheet's cell and for a patch node.**

> **ARCHIVED 2027-01-01 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U1 to U3 in one session
> (Opus), by Appendix D's prompt: this plan committed (Fizzygum `dbb0c25c`), U1 (Fizzygum `dde0d1b1`, Fizzygum-tests
> `97a28aa287`), U2 (Fizzygum `ab05f637`, Fizzygum-tests `150e13f62f`), then this close, which is U3. The living rules are
> `src/dataflow/CLAUDE.md` ("Formulas") and the headers of `Formula` (`src/dataflow/Formula.coffee`) and
> `CalculatingPatchNodeWdgt` (`src/authoring/`). What the plan did not foresee is under "As built", before the ledger. The
> verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(94s) dpr1:PASS(556s) script:PASS(441s) apihold:PASS(468s) dpr2:PASS(533s) webkit:PASS(553s) apps:PASS(122s) parts:PASS(100s) menusweep:PASS(71s) pinsweep:PASS(12s) graph:PASS(18s) selftests:PASS(1741s) paint:PASS(473s) tiernaming:PASS(508s) settle:PASS(885s) capstone:PASS(529s) refs:PASS(144s) revisits:PASS(537s) census:PASS(16s) serialization:PASS(156s) storage:PASS(439s) islandtruth:PASS(529s) vmtruth:PASS(475s) finger:PASS(763s) dpr2-script:PASS(356s) webkit-script:PASS(625s) paint-script:PASS(382s) tiernaming-script:PASS(353s) settle-script:PASS(820s) capstone-script:PASS(345s) revisits-script:PASS(344s) storage-script:PASS(361s) islandtruth-script:PASS(306s) vmtruth-script:PASS(353s) total=3575s (2027-01-01 09:30:28)`

> **PLAN ONLY. Written to be executed COLD by an LLM or an engineer with ZERO prior context.**
> Nothing in the working trees has been changed by the writing of it. Everything an executing session
> needs is in this file, in the folders beside it (`patches/`, `messages/`, `prototype/`), or one named
> file away. Start at §0.5.
>
> **Base:** Fizzygum `32edc833`, Fizzygum-tests `2a9525dc18` (both `master`, both level with `origin`,
> both clean, 2026-12-31). The patches apply to exactly these trees.
>
> **Proven:** each patch on a scratch copy of both repositories; then the whole plan rehearsed on fresh
> clones by its own steps, from the patches as shipped, ending on a green gauntlet, 34 legs of
> 34 (§5.9, which also says what the rehearsal's first gauntlet met, and what it changed here).
>
> **Every claim below is marked** MEASURED (a run, its numbers and where its output is kept), READ (the
> code, by name; line numbers drift, the name is the authority) or UNVERIFIED.

## The mandate

**Remove the second mechanism; do not soften it.** Fizzygum has two places where a person types a
small formula and sees its value: a cell of a sheet, and a calculating node of a patch circuit. Each has
its own evaluator. The cell's compiles its text once, reads names (other cells, helpers, time), and
answers an error as a value. The node's evaluates its text as a function at every recompute, reads four
positional arguments, and shows nothing when the text is wrong.

After this plan there is ONE: **a `Formula`**, a core class beside the dataflow engine. It is a text
compiled once into the function it means, with the names it reads. A cell holds one; a node holds one.
The node's own evaluator (the `evaluateString` per recompute, the `functionFromCompiledCode` transient)
and the sheet's `FormulaCompiler` are deleted, not kept as fallbacks. What differs between the two
holders is only what a holder must say: which names are its own, what each is worth, and when its text
is committed.

## What a person can meet change

| | today (MEASURED on `32edc833`, `prototype/results/node-today.json`) | after the plan (MEASURED on the proving clone, `prototype/results/node-as-built.json` and the three new tests) |
|---|---|---|
| What you type in a node's formula box | a function: `(in1) -> in1 * 2`. Its parameters may carry any names. | the expression alone, as in a cell: `in1 * 2`. The inputs are `in1` to `in4`, the names on the node's input pins. Comments and several lines work as before. |
| You change the formula | nothing happens until an input next moves (edited to `* 3` with the slider at 30: the node still says 60) | it takes effect as you leave the box: a click elsewhere, Escape, a drag of the node's window. No input need move. While you type, the node goes on computing with the formula it had. |
| A formula that does not compile | no sign on screen: the output box and what the node drives keep the old value (the console says why) | `#SYNTAX` in the node's output box; what the node drives keeps its last good value |
| A formula that throws as it runs | the same: no sign | `#ERR` in the output box; what the node drives keeps its last good value |
| A new node, as the "Calculating patch node" maker makes it | its hint reads `# function with formula here e.g.` / `# (in1) -> in1 * 2`; an empty output box; and a compile error in the console at every input it is given | its hint reads `# formula here e.g.` / `# in1 * 2`; an empty output box; no error |
| `@` inside a node's formula | the world | the node (`@input1`), as `@` in a cell's formula is the cell's sheet |
| `seconds`, `frame`, `mix` in a node's formula | unknown names (`seconds` throws) | what they are in a cell: the two time names make the node compute again at every tick, `mix` is the helper |
| The Degrees converter (Examples folder) | its two formula boxes read `(in1)->Math.round in1*9/5+32` and `(in1)->Math.round (in1-32)*5/9` | they read `Math.round in1*9/5+32` and `Math.round (in1-32)*5/9`; it converts as before (`30 \| 30 \| 86 \| 86`) |
| A sheet | | nothing: its cells compute as before, through the same class the node now uses |
| A saved world or widget file that holds a node with a function-style formula | | the text is now an expression whose value is a function: the node's output box shows the function itself (`function(in1) { return in1 * 2; }`) and the node hands that on (a text it drives shows it, a slider it drives reads `NaN`), until the formula is retyped as an expression. MEASURED on the plan's build (`prototype/results/function-style.json`). No compatibility is owed (owner, standing); none is built. |

The pictures that move: 2 tests' code-browser lists in U1 (three class names more in the core list),
5 tests' in U2 (the converter's two formula texts, the new node's hint, and one inspector list's scroll
thumb, a method more on `Widget`). §5 has each.

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

Fizzygum is a CoffeeScript GUI framework, a desktop of windows drawn on one `<canvas>`. Three sibling
git repositories under one folder, `Fizzygum-all/`: `Fizzygum/` (the framework's source and its build),
`Fizzygum-tests/` (the SystemTest suite and its harness; the tests are the product's proof),
`Fizzygum-builds/` (generated output, never edited). There is no module system: every class is a
global, one class per file, the file named as the class. The build runs dozens of static gates; a
behaviour is tested by a SystemTest, a macro that drives the running world with real input events and
compares screenshots by the hash of their pixels. `fg` (always by its absolute path,
`/Users/davidedellacasa/code/Fizzygum-all/fg`) wraps every workflow: `fg build`, `fg presuite` (the
build, the suite and the one-browser rigs; it closes a commit), `fg gauntlet` (every leg; it closes an
arc). Read the three `CLAUDE.md` files before anything else (§0.5).

### 0.2 The arcs this one stands on

- **The dataflow engine** (`Fizzygum/src/dataflow/CLAUDE.md`, one page): one engine for wires between
  widgets and for references between cells. A node is marked stale; the drain recomputes it and its
  consumers pull its value. An edge of the engine is derived, never saved.
- **A copied or loaded circuit works past its first driven widget**
  (`docs/archive/copied-circuit-edges/`, closed 2026-12-31): a widget that joins the world with wires
  it was copied or loaded with declares their edges then, in a walk `Widget._addNoSettle` makes over the
  joining subtree. This plan gives that walk one question to ask of each widget, so that a node with a
  formula of time can answer it too (§3.2).
- **The unification survey** (`docs/plans/unification-survey-plan.md`), whose §12 this plan carries
  out, and **the notebook proposal** (`docs/plans/notebook/notebook-design-proposal.md`), whose
  decision D3 (where the shared formula code lives) this plan settles: in core.

### 0.3 What stands today (READ at Fizzygum `32edc833`)

- `src/authoring/CalculatingPatchNodeWdgt.coffee` (111 lines; the lazy part `authoring`). Its
  `recalculateOutput` runs, at every recompute,
  `@evaluateString "@functionFromCompiledCode = " + @textWidget.text`, then
  `@functionFromCompiledCode?.call world, @input1, @input2, @input3, @input4`, and writes
  `@output + ""` into its output box. A throw of either is caught by the engine around the recompute
  and logged (`DATAFLOW_ERROR`); the node shows nothing. `functionFromCompiledCode` is a serialization
  transient. Its inputs come by four setters, `setInput1` to `setInput4`, each `Number(newvalue)`.
- `src/spreadsheet/FormulaCompiler.coffee` (137 lines; the lazy part `spreadsheet`), a class of
  statics. `commit(cell, newSource)` scans the source once for the names it reads (cell addresses, the
  `FormulaHelpers` names, the time names `seconds` and `frame`), compiles
  `"(boundNames) ->\n  <source>"` once, and writes four fields of the cell it is handed
  (`compiledFn`, `boundNames`, `value`, `errorFlag`); it drops the cell's old edges
  (`DataflowEngine.removeEdgesInto`) and declares the new ones.
- `src/spreadsheet/SheetCellRecord.coffee` (160 lines): the cell, a dataflow node. Its
  `dataflowRecompute` resolves each bound name and applies `compiledFn`.
- `src/spreadsheet/SheetError.coffee` (27 lines): an error that is a value (`#SYNTAX`, `#ERR`,
  `#LOOP`). `src/spreadsheet/FormulaHelpers.coffee` (20 lines): `mix`.
- The parts (`buildSystem/parts.json`): `src/dataflow` is core; `spreadsheet` requires `authoring`;
  `authoring` requires only `app-kit`. So the node cannot name a class of the `spreadsheet` part: the
  part may not be there when the node computes.

### 0.4 The reframes (read these before the design)

1. **The shared thing is the compiled formula, not the cell record.** The notebook proposal speaks of
   "one compiler, one record". A node is a widget with pins, a cell is a record of a model: they share
   no fields worth a common class. What they share is a text compiled once, with its names. That is a
   small immutable VALUE (`Formula`), and each holder keeps its own lifecycle. No base class, no mixin.
2. **A formula names no holder.** `FormulaCompiler` knows `SheetModel`, the cell's four fields and the
   engine. `Formula` knows none: a holder hands it a pattern for its own names and, as it computes, a
   function saying what each is worth. That is what lets it live in core (the notebook's D3) while a
   cell stays in a lazy part.
3. **The node needs no new edge for its inputs.** A cell's reference to `A1` is an edge the formula
   declares. A node's `in1` is a pin: the value arrives by a wire, which has its edge already. The node
   declares edges only for the time names.
4. **"When is it committed" has one rule for a node: whenever nobody is typing in it.** Not "at the
   end of an edit" alone: the box's text can change with no edit (a program sets it, an undo from
   outside reverts it, a wire drives it). The rule covers each with one line of logic (§3.2), and it is
   what a cell does too: a cell's edit is a text nobody has committed until it is accepted.
5. **An error is shown, not delivered.** A cell's value IS its error, so cells that read it show it
   too. A node drives widgets by wires: a slider handed `#SYNTAX` has nothing to do with it. So the
   node shows the badge in its own output box and delivers nothing; what it drives keeps the last good
   value (owner's ruling 3).

### The words this plan uses

- **formula**: a `Formula`, the compiled form of a text. **holder**: the dataflow node that computes
  with one (a `SheetCellRecord`, a `CalculatingPatchNodeWdgt`).
- **client names**: the names a holder states as its own (a cell: cell addresses; a node: `in1` to
  `in4`). **bound names**: every name a formula takes as a parameter (client names, helpers, time
  names).
- **commit**: a holder takes a text as its formula (compiles it, declares its edges).
- **formula box**, **output box**: the node's two text boxes (`textWidget`, `outputTextAreaText`).
- **joins the world**: a widget is added under a parent that the world holds (`Widget._addNoSettle`).
- **a plant**: a fault put into the running page by a prelude script, to see a named test fail by a
  named claim.

---

## 0.5 Cold-execution protocol (how to run this plan)

`ROOT` stands for `/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/node-as-cell`. Write each path out in a command: a shell variable does not
outlive one command here, and the working directory is not kept between commands. Use
`git -C <absolute repository>` for every git command, and `ROOT/fg` by its absolute path, never piped.

1. **Read first**, in this order: `ROOT/CLAUDE.md`, `ROOT/Fizzygum/CLAUDE.md`,
   `ROOT/Fizzygum-tests/CLAUDE.md`; this plan from its head to the end of §9 (§3 is the design, §7 the
   steps; read an appendix when a step names it); `Fizzygum/src/dataflow/CLAUDE.md` (the engine in one
   page) and `Fizzygum/src/spreadsheet/CLAUDE.md`; `Fizzygum/src/spreadsheet/FormulaCompiler.coffee`
   and `SheetCellRecord.coffee`, whole; `Fizzygum/src/authoring/CalculatingPatchNodeWdgt.coffee`,
   whole.
2. **Where things stand**: `ROOT/fg status`. Expect Fizzygum at `32edc833` and Fizzygum-tests at
   `2a9525dc18`, both level with `origin`; the build FRESH; 698 tests; no leftover test browser
   (`ROOT/fg killz` if there is one). `git -C ROOT/Fizzygum status --short` shows this plan's folder at
   most (`?? docs/plans/node-as-cell/`), or nothing if it is committed already;
   `git -C ROOT/Fizzygum-tests status --short` prints nothing. If source or tests moved since, the
   patches may still apply: §7 says what to do when one does not.
3. **Commit the plan first**, if step 2 showed it uncommitted: one docs commit in Fizzygum of exactly
   that folder (`git -C ROOT/Fizzygum add docs/plans/node-as-cell`), message
   `Docs: a calculating node is a cell outside a sheet, the plan` with your attribution lines, by
   `git commit -F <file>` (a backtick in a `-m` string is run by the shell). Run
   `ROOT/fg doc-narration` before it: its first line begins `OK — `. The units commit with
   `git add -A`, so the folder must not be left to ride into U1's commit.
4. **Then the units, in order: U1, U2, U3** (§7). U1 and U2 are one loop each, the same eleven steps;
   U3 is the ledger, the production tree, the filed probes, the ONE gauntlet and the close. A unit is
   committed only on its green gate, the tests repository first.
5. **Long operations** (the build, a capture, the axis matrix, the plant check, the presuite, the
   suite by finger, U2's tier-naming self-test, the gauntlet) are started ONCE in the background with their output redirected to a
   log, and waited for: the harness tells you when one ends. No polling loop. `fg` runs one long
   operation at a time, and nothing else heavy runs beside a suite whose verdict you quote. Before each,
   `pkill -f legacyScreenSaver` (`fg` refuses a long operation while it runs). Expected, from the
   rehearsal on this machine: a build about 1 minute; a unit's captures 2 minutes (U1) or 6 (U2); the axis
   matrix 8 to 11 minutes, the followers and the plant check inside that time when run beside it; a
   presuite 6 to 7 minutes; the suite by finger 2 minutes; U2's tier-naming self-test 2 minutes;
   `fg homepage` 2 minutes; the gauntlet about an hour (61 minutes, and 67 for the one that failed).
6. **Never**: push; `git stash`; edit a patch's design to pass a gate; capture over a picture this plan
   does not list (§7 names, for each unit, the tests whose pictures move: a moved picture of any other
   test is a fault to find); raise a ceiling or edit a baseline other than the three this plan's
   patches already carry (§7); touch anything under `Fizzygum-builds/` by hand, or
   `Fizzygum-builds/latest/js/tests` at all (a symlink to the suite); pipe an `fg` call whose exit code
   you act on; write a backtick inside a macro's source (the macro is a JavaScript template literal: a
   backtick in a comment ends it).
7. **When this plan and the tree disagree**: names are the authority, line numbers are not (grep the
   method name). A number here that the run does not reproduce is a finding, not noise. A step that
   fails as this plan did not foresee is reported, not worked around: say what failed, with its log,
   and stop. §9 has the risks this plan knows.
8. **No backward compatibility is owed** (owner, standing): no old saved world, no legacy path, no
   compatibility shim. A saved node whose formula is a function is not converted.

---

## 1. The mechanism as it stands (READ at Fizzygum `32edc833`; names are the authority)

### 1.1 A cell's formula

A person accepts an edit of a cell. The sheet calls `FormulaCompiler.commit cell, source`
(six call sites: three in `SimpleSpreadsheetWdgt`, a cleared cell, an accepted edit, and
`_recommitAllCells`, which a copied or loaded sheet runs over every cell; two in `CellWdgt`, a widget
dropped in or taken out; one in `SampleSheetApp`):

1. `FormulaCompiler.scanBoundNames source`: a scan copy with comments and strings stripped
   (`stripCommentsAndStrings`); every cell address in it (`SheetModel.cellRefScan()`), every own
   property name of `FormulaHelpers` standing as a bare identifier, and each key of
   `FormulaCompiler.TIME_SOURCES` standing so, in that order, each once.
2. `engine.removeEdgesInto cell` drops every edge into the cell.
3. `eval compileFGCode "(" + boundNames.join(", ") + ") ->\n" + indented, true`. A failure sets
   `cell.value = new SheetError "SYNTAX", <the compiler's message>` and returns.
4. A reference that would close a cycle sets `cell.value = new SheetError "LOOP"` and returns; else an
   edge from each named cell, and from each named time source.
5. `cell.compiledFn`, `cell.boundNames`, `cell.errorFlag` are written.

(A blank source is taken first: the cell's edges are dropped and it holds nothing.)

`SheetCellRecord.dataflowRecompute` then resolves each bound name (`_resolveBoundName`: a cell's
exported value, a helper, a time source's pulled value), answers the first that is a `SheetError`
without running, else `@compiledFn.apply @sheet.sheetWidget, values`. A throw is caught by the engine
(`DataflowEngine._processNode`), which asks the node (`dataflowNoteError`): a cell answers a
`SheetError "ERR"`.

### 1.2 A node's formula

`CalculatingPatchNodeWdgt.recalculateOutput`, called by `PatchNodeWdgt.dataflowRecompute` each time
the engine recomputes the node (an input moved, a bang):

```coffee
  recalculateOutput: ->
    if @textWidget.text != ""
      @evaluateString "@functionFromCompiledCode = " + @textWidget.text
      @output = @functionFromCompiledCode?.call world, @input1, @input2, @input3, @input4
      @outputTextAreaText._setTextConnector @output + ""
```

- The text is compiled at EVERY recompute (MEASURED: 300 recomputes take 34 ms, of which the 300
  compiles alone 18 ms; `prototype/results/node-today.json`).
- Nothing tells the node that its text changed: a new text is first read at the next recompute, which
  only an input brings (MEASURED: `formulaEditedNoInputYet` stays 60, then 93 when the slider moves).
- A text that does not compile throws out of `evaluateString`; one that throws, out of the call. Both
  land in the engine's catch; the node has no `dataflowNoteError`, so its old value stands and only the
  console says anything (MEASURED: `doesNotCompile` and `throws` both read 93 | 93 | 93).
- The default text is two comment lines. `"@functionFromCompiledCode = " + "# …"` is an assignment of
  nothing: it does not compile (MEASURED: two `DATAFLOW_ERROR` lines for a new node given two inputs).

### 1.3 What joins the world

`Widget._addNoSettle` walks the joining subtree and has each widget holding wires declare their edges:
`aWdgt.forAllChildrenBottomToTop (each) -> each.wiring().declareEdges() if each.wires?`. A node's
formula has no edge today, so the walk has nothing to ask a node about its formula.

### 1.4 How a text tells of a change

- `StringWdgt.checkIfTextContentWasModifiedFromTextAtStart` (a `TextWdgt` inherits it): called where
  a text's content changes (each keystroke of an edit, `setText`, an undo, a wire's delivery). It
  compares the text with a reference its listener may have set
  (`hashOfTextConsideredAsReference`) and calls its listener's `textContentModified?()` or
  `textContentUnmodified?()` (the listener: `widgetToBeNotifiedOfTextModificationChange`, when one is
  set). With no reference set it always says "modified". A script window and an
  inspector's code box are its listeners today (the "modified" mark on a code box).
- `TextWdgt.noteEditEnded`: called as an edit of the text ends (`WorldWdgt._editOfTextEnded`, the one
  place every end of an edit passes: a click elsewhere, Escape, Tab, a bare `stopEditing`, an edit
  moved to another text). It runs after the caret is torn down.
- `world.caret?.target is aText` is how the code asks "is this text being edited" (eleven sites in
  `StringWdgt`).

### 1.5 The gates and rigs that read this shape

- **call-separation** (`buildSystem/check-call-separation.js`): a public method called only from
  inside its own class must be private. `DataflowEngine.removeEdgesInto` becomes one (§3.1).
- **check-layering [Q]** (`buildSystem/check-layering.js`): a `_…Connector` call is legal only from a
  connector lane or from a method its allowlist names (`recalculateOutput` today), because the engine
  calls it mid-drain. The node's `dataflowNoteError` is a second such method (§3.2).
- **hand-lists** (`buildSystem/check-hand-lists.js`): a list of two or more names kept by hand needs a
  marker naming the guard that fails when the list goes stale. [Q]'s allowlist becomes such a list.
- **complexity ratchets** (`buildSystem/check-complexity-ratchets.js`): `Widget` may hold 422 methods;
  it holds 422.
- **tier naming** (a gauntlet leg, `Fizzygum-tests/scripts/tier-naming-audit/`; no presuite leg holds
  it): in a widget class, a private method named `_apply…` or `_commit…` must be a classified
  geometry corner; one that is none takes another word (`docs/architecture/words.md`). So the node's
  private act is `_takeTextAsFormula` (§3.2).
- **dead methods, unresolved sends, part edges, stinks** (`instanceof-type-test` at its baseline of
  57): none moves (§5).
- **The serialization rig** (`Fizzygum-tests/scripts/serialization-roundtrip-headless.js`) builds a
  node from a function-style formula and checks that the compiled function is not saved.
- **The inspector and code-browser tests** show lists of classes and of `Widget`'s members: a class
  or a member more moves a scroll thumb by pixels (§5.3, §5.5).

---

## 2. Why it is shaped this way

- **The node is the older of the two.** It predates the engine: a patch node was a widget that
  evaluated a string when a token reached it. When the engine came (`docs/specs/dataflow-engine-spec.md`,
  2026-07) the node kept its evaluator and only its delivery changed. The spec already says what a cell
  is: "the patch node's formula/output split, collapsed into one cell".
- **The sheet's compiler was written for the sheet alone**, in the sheet's part, writing the cell's own
  fields. Nothing else compiled formulas then, so nothing asked it to be general.
- **The two parts could not share.** `spreadsheet` may be absent when a node computes. Sharing meant
  moving the shared code to core, a packaging decision the notebook proposal left to the owner (D3).
  It is ruled now (§6.1).
- **The node recompiles because nothing tells it when its text changes.** The text's "content
  modified" notice existed for code boxes only, and the end of an edit told the text alone.

---

## 3. The design, by unit

Three units. U1 makes the shared class and moves the sheet onto it: no behaviour changes. U2 moves the
node onto it: everything in the table above. U3 is the ledger and the close.

### 3.1 U1: a formula is a core class a dataflow node holds

**New: `src/dataflow/Formula.coffee`** (149 lines as U1 leaves it; U2 adds two of comment).
Immutable; `keptByReferenceOnDeepCopy: true`.

```coffee
class Formula
  @TIME_SOURCES: {seconds: ((engine) -> engine.secondsSource()), frame: ((engine) -> engine.frameSource())}
  @timeSourceFor: (name, engine) -> …
  @stripCommentsAndStrings: (src) -> …
  @_standsIn: (name, scanCopy) -> …          # is `name` a bare identifier of the scan copy
  @_functionOf: (wrapperSource) -> eval compileFGCode wrapperSource, true

  constructor: (@source, clientNameScan) ->  # fields: clientNames, boundNames, compiledFn, error
  isBlank: -> …
  _compile: (clientNameScan) -> …
  valueFor: (scope, clientValueOf) -> …
  _valueOfBoundName: (name, clientValueOf) -> …
  declareTimeEdgesInto: (node, engine) -> …
```

- `new Formula source, clientNameScan` compiles at once. `clientNameScan` is a global regex matching
  each of the holder's own names where it stands as a bare identifier (a cell hands
  `SheetModel.cellRefScan()`). The scan, the wrapper and the compile are `FormulaCompiler`'s, moved.
- It holds `compiledFn` (undefined for a blank text or one that does not compile), `error` (a
  `"SYNTAX"` `FormulaError`, or undefined), `clientNames`, `boundNames`.
- `valueFor scope, clientValueOf`: without a function, its error (undefined for a blank text); else
  each bound name's value (a client name: `clientValueOf name`; a helper: the helper; a time name: its
  source's pulled value), the first that is a `FormulaError` answered without running, else
  `@compiledFn.apply scope, values`. A throw is not caught here: the engine catches it around the
  holder's recompute, as today.
- `declareTimeEdgesInto node, engine`: an edge from each time source the formula names into `node`,
  unless it stands (`engine.hasEdge`), so the declaration can be made again.
- `_functionOf` is a method of its own so that the `eval` sees no local of the method that compiles:
  a formula can read its parameters and the globals, nothing of the compiler.

**Deleted: `src/spreadsheet/FormulaCompiler.coffee`.** What it did to a cell is the cell's own method:

```coffee
  # SheetCellRecord
  commitSource: (newSource) ->
    @source = newSource
    engine = world?.dataflow
    engine?.removeReferenceEdgesInto this
    formula = new Formula newSource, SheetModel.cellRefScan()
    unless formula.compiledFn?
      @formula   = undefined
      @value     = formula.error          # undefined for a blank source
      @errorFlag = @value?
      return this
    refCells = []
    for name in formula.clientNames
      refCell = @sheet.getOrCreateCellAt name
      if engine?.wouldCloseCycle refCell, this
        @formula   = undefined
        @value     = new FormulaError "LOOP"
        @errorFlag = true
        return this
      refCells.push refCell
    refCells.forEach (refCell) => engine?.addEdge refCell, this
    formula.declareTimeEdgesInto this, engine  if engine?
    @formula   = formula
    @errorFlag = false
    this
```

(The patch is the authority for the exact text; this is its shape.) The cell's two fields
`compiledFn` and `boundNames` become one, `formula`, a serialization and copy transient as they were.
`dataflowRecompute` is `@_cacheValue @formula.valueFor @sheet.sheetWidget, (address) => @sheet.exportedValueAt address`.
The six call sites of `FormulaCompiler.commit cell, source` become `cell.commitSource source`.

**Renamed and moved: `SheetError` → `FormulaError`, with `FormulaHelpers`, from `src/spreadsheet/` to
`src/dataflow/`.** The error is the formula's, whoever holds it. Eleven tests and one rig say the
old names in words or call `FormulaCompiler.commit`; the tests patch renames each.

**The engine** (`DataflowEngine`): a new public verb and a private one.

```coffee
  # Drop the edges of the formula `consumer` held: the plain records into it, with no action and not
  # firesOnAnyChange. A wire into the node (a record with an action) and a re-reading subscription stay.
  removeReferenceEdgesInto: (consumer) -> …
  _removeEdgesInto: (consumer) -> …        # every record into it: node death only
```

A cell has only plain records into it, so for a cell the new verb drops what `removeEdgesInto`
dropped. A node has wires into it: its commit must not cut them (U2; planted, §A.3).
`removeEdgesInto` loses its last caller outside the engine and becomes `_removeEdgesInto`, which the
call-separation gate requires.

**Docs in the same unit** (comments and docs are a deliverable): `src/dataflow/CLAUDE.md` gains a
"Formulas" section; `src/spreadsheet/CLAUDE.md`, `NOMENCLATURE.md`, the spec, five architecture
docs and the `spreadsheet` part's description in `buildSystem/parts.json` name the classes as they now
are (Appendix B.1).

**What moves in the suite, and why** (§5.3): core's class list is three names longer (`Formula`,
`FormulaError`, `FormulaHelpers`), so two code-browser tests' list pictures move by a few pixels; and
one inspector test counted the classes whose names begin with `Sheet`, which are one fewer.

### 3.2 U2: the calculating node computes with a formula

**The node** (`src/authoring/CalculatingPatchNodeWdgt.coffee`), its dataflow half whole:

```coffee
  @serializationTransients: ["_formula"]
  @copyTransients: ["_formula"]
  _formula: undefined

  # the names a formula reads my inputs by: the pattern I hand my Formula
  @inputNameScan: ->
    /(?<![\w$.])in[1-4](?![\w$])/g

  constructor: (@defaultFormulaBoxContents = "# formula here e.g.\n# in1 * 2\n") ->
    super()
    @_buildAndConnectChildren()

  recalculateOutput: ->
    formula = @formulaInForce()
    value = formula.valueFor @, (inputName) => @["input" + inputName[2]]
    @outputTextAreaText._setTextConnector (if value? then value + "" else "")
    @output = value  if value? and not formula.error?
    return

  dataflowNoteError: (error) ->
    @outputTextAreaText._setTextConnector (new FormulaError "ERR").toString()
    @output

  # public: a program asks a node what it computes with, as it reads a cell's `formula`
  formulaInForce: ->
    @_formula ?= new Formula @textWidget.text, CalculatingPatchNodeWdgt.inputNameScan()

  textContentModified: ->
    return  if world.caret?.target is @textWidget
    return  if @_formula? and @_formula.source is @textWidget.text
    @_takeTextAsFormula()

  _takeTextAsFormula: ->
    @_formula = new Formula @textWidget.text, CalculatingPatchNodeWdgt.inputNameScan()
    unless @isOrphan()
      world.dataflow.removeReferenceEdgesInto @
      @_formula.declareTimeEdgesInto @, world.dataflow
    @updateTarget()
    return

  _declareDataflowEdges: ->
    super()
    # public-call-sanctioned: <the reason, in the patch>
    @formulaInForce().declareTimeEdgesInto @, world.dataflow
    return
```

and, where it builds its children, one line: `@textWidget.widgetToBeNotifiedOfTextModificationChange = @`.

- **The value.** `valueFor @, …`: `@` in the formula is the node; `in1`..`in4` read `@input1`..`@input4`
  (still `Number(...)` of what a wire delivered: the pins are unchanged). The output box shows the
  value's text, a `FormulaError`'s badge (`#SYNTAX`: its `toString`), or nothing for a text that says
  nothing. `@output`, what the node's wires deliver, is written only by a real value: an error or a
  blank leaves it, so `PatchNodeWdgt.dataflowRecompute` answers the old output, the engine's
  equal-value cutoff sees no change, and nothing downstream fires.
- **A throw.** The engine catches it and asks `dataflowNoteError`: the node shows `#ERR` and answers
  its output as it stands. The engine logs the throw (`DATAFLOW_ERROR`) outside the drain, as it does
  for a cell.
- **Compiled once.** `formulaInForce` compiles only when the node holds no formula: the first time a
  new, copied or loaded node is asked. `_formula` is left out of a save (it holds a function) and out
  of a copy: a copy made while a person types carries the typed text and no caret, so by the rule
  below its formula is that text, not the formula its original still computes with (MEASURED,
  `prototype/probes/mid-typing-copy.js`: the original committed `frame >= 0` and being retyped as
  `seconds > 1`, its copy is driven by the seconds source, the original still by the frame source).
  `formulaInForce` is the node's one public member here, a query: a program asks a node what it
  computes with, as it reads a cell's `formula` field, and the tests ask it (a macro may read no
  private member: check-layering [D]).
- **The commit rule.** The node registers with the text of its formula box. The text calls
  `textContentModified` at every change of its content, and, by ONE line added to
  `TextWdgt.noteEditEnded` (`@checkIfTextContentWasModifiedFromTextAtStart()`), as an edit of it ends.
  The node commits unless the caret stands in the box (a person is typing) or the text is the one its
  formula was compiled from (nothing to do). So: typing commits nothing; every way an edit ends commits
  (a text has no cancel: Escape keeps what was typed); a change made with no caret in the box (a
  program's `setText`, an undo from outside, a wire's delivery) commits at once. The node sets no
  reference hash on the text: the formula's own `source` is the one record of what is in force.
- **The edges.** A commit drops the old formula's time edges and declares the new one's, for a node
  the world holds; an orphan (a copy not yet added) declares nothing, so nothing of a node never added
  stays in the engine. A node that joins the world declares them then: the join walk of
  `Widget._addNoSettle` now asks each widget ONE question,

```coffee
  # Widget
  _declareDataflowEdges: ->
    @wiring().declareEdges()  if @wires?
    return
```

  (the walk's body, moved into a method, so `forAllChildrenBottomToTop (each) -> each._declareDataflowEdges()`),
  and the node's override adds its formula's. This is the one new method on `Widget`.
- **The name of the node's private act.** It is `_takeTextAsFormula`, not `_commit…`: in a widget's
  private method names `_apply…` and `_commit…` are kept for geometry corners
  (`docs/architecture/words.md`, "apply, commit"), and the gauntlet's tier-naming audit fails an
  unclassified one (MET by the rehearsal's first gauntlet, §5.9). "Commit" stays the word of the
  prose, and of the cell's public `commitSource`.
- **The converter** (`src/examples/degrees-converter/DegreesConverterApp.coffee`): its two formulas
  become `Math.round in1*9/5+32` and `Math.round (in1-32)*5/9` after their comment line.

**Gate answers carried by the patch** (each by its class, `docs/architecture/lint-and-static-checks.md`
§3b):

- call-separation [S]: the private `_declareDataflowEdges` calls the public `formulaInForce`, which
  writes (it keeps the formula it compiles). It carries the gate's marker, `# public-call-sanctioned:`,
  with its reason: a query whose one write is its own memo, settling and repainting nothing.
- check-layering [Q]: `dataflowNoteError` joins `recalculateOutput` in `CONNECTOR_CALLER_ALLOWLIST`,
  by the gate's own criterion (a method the engine calls mid-drain that renders the node's own text);
  the gate's stale-entry rule holds both.
- hand-lists: the two-name list takes its marker,
  `// hand-list-sanctioned: check-layering.js fails STALE_ALLOWLIST_ENTRY on an entry that excuses no connector call`.
- complexity ratchets: `Widget`'s method ceiling 422 → 423, with its dated reason beside the number
  (owner's standing ruling of 2026-11-16: a ceiling does not shape a design).

**The serialization rig** builds its node from an expression (`'2 * (in1 ? 0)'`) and checks that a
saved node carries no formula.

### 3.3 U3: the ledger and the close

`docs/BACKLOG.md` loses §12's line (this plan's ledger, below, holds it) and gains what §11 files; the
survey's §12 and the notebook proposal say what now stands (the proposal's D3 is settled, its text
names `Formula`); the production tree is built and smoked (`fg homepage`: `Formula` is core, so it is in
the production image); the ONE gauntlet; the archive.

---

## 4. The argument

### 4.1 Why a value class, and not a shared record or a base class

A cell is a record in a model, addressed by a grid position, holding a value of any kind and a widget
socket. A node is a widget with pins, two text boxes and an output. A common base would hold nothing
but the formula. The formula itself has a clean edge: a text in, a function and names out, no state
after. An immutable value that two unrelated classes each hold is the house's own shape for that
(`Point`, `Color`, `TransformSpec`), and it leaves the notebook free to add a third holder (a code cell
addressed by name) by stating its names, with no change to `Formula`.

### 4.2 Why core

The node is in `authoring`, the cell in `spreadsheet`, and `authoring` does not require
`spreadsheet`. Either the shared class is in a part both can reach, or `authoring` grows a
requirement on the whole sheet. The engine the formula serves is core already (`src/dataflow/`, a
ruled decision: the wiring substrate), the class is small (151 lines as the plan leaves it;
`FormulaError` 29; `FormulaHelpers` 20), and it names no client. The production image grows by those three classes
(MEASURED, §5.8).

### 4.3 Why "whenever nobody is typing in it"

The owner's ruling is that an edit takes effect when editing finishes. The narrow reading, "at the end
of an edit", leaves three holes, each reachable: a program sets the box's text (a script, the
console, a test: `node.textWidget.setText …`); an undo from outside the box reverts it; a wire drives
the box (it is a text, and a text takes a wire into its `setText`). In each the text changes with no
edit to end (MEASURED, each: `results/node-as-built.json`, rows B, K and L). "The formula in force is the text whenever nobody is typing in it" closes all three with the
two notices the text already gives and one comparison, and it needs no "dirty" state on the node: the
formula's `source` says what is in force, the box says what is typed.

### 4.4 Why an error is not the node's output

A cell's consumers are cells: they can show `#SYNTAX`. A node's consumers are widgets reached by a
setter: a slider's `setValue`, a text's `setText`. Handing them an error object would write
`#SYNTAX` into a text that a moment ago said 79, and `NaN` into a slider. The owner ruled that widgets
wired after the node keep their last good value. So the error stops at the node, which shows it where
its value would be.

### 4.5 Why the join asks a question, rather than the node declaring at its first recompute

A copied node's first recompute comes only when an input moves. A copied clock node (`frame`) has no
input: it would never tick. And an edge declared in a recompute is an edge declared inside a pass, the
case the copied-circuit arc removed. The join walk exists for exactly this; it asked one fixed thing
of each widget (its wires), and now asks each widget what it has. The cost is one method call per
widget of a joining subtree (MEASURED, §5.7).

### 4.6 Why now

The survey's §12 waited on the notebook's D1 to D4. Read closely, the node needs only D3 (where the
code lives); the owner ruled it with the five choices of this plan on 2026-12-31. The copied-circuit
arc, closed the same day, left the join walk in the shape this plan extends.

---

## 5. Measured

Every number here is from a run. The probes are `prototype/probes/*.js` (copy them under
`Fizzygum-tests/.scratch/<any name>/` to run them: `lib.js` says why), their kept outputs
`prototype/results/`. "The proving clone" is a scratch copy of both repositories at the base, with its
own build and its own `fg` (`FG_TEST_RAILS=1 FG_TMP=<its tmp>`), on which each unit was built up and
committed; "the rehearsal" (§5.9) is a second pair of fresh clones on which the plan's own steps were
run from the patches as shipped.

### 5.1 The tree the plan starts from

Fizzygum `32edc833`, Fizzygum-tests `2a9525dc18`, both level with `origin`, both clean; the build
fresh; 698 tests. `Widget` holds 422 methods against a ceiling of 422. `CalculatingPatchNodeWdgt` is
111 lines, `FormulaCompiler` 137, `SheetCellRecord` 160, `SheetError` 27, `FormulaHelpers` 20.

### 5.2 The node today (`probes/node-today.js` → `results/node-today.json`)

A slider wired to `in1` of a node whose formula is `(in1) -> in1 * 2`, its output wired to a text.
Each reading is output box | output | driven text.

| step | reads | |
|---|---|---|
| as built, slider at 50 | 100 \| 100 \| 100 | |
| slider to 30 | 60 \| 60 \| 60 | |
| formula edited to `(in1) -> in1 * 3`, no input moved | 60 \| 60 \| 60 | the edit has no effect |
| then slider to 31 | 93 \| 93 \| 93 | until an input moves |
| a text that does not compile (`(in1) -> in1 *`), an input moved | 93 \| 93 \| 93 | no sign; the console has one `DATAFLOW_ERROR` |
| a formula that throws, an input moved | 93 \| 93 \| 93 | no sign; one `DATAFLOW_ERROR` |
| a parameter of the person's own name (`(celsius) -> …`) | computes | what ruling 1 gives up |
| a new node (its hint), two inputs given | empty box, `undefined`, the text unchanged | two `DATAFLOW_ERROR` lines: the hint does not compile as an assignment |
| 300 recomputes | 34 ms, of which the 300 compiles alone 18 ms | |

### 5.3 U1 on the proving clone

- The build: `BUILD EXIT=0 OK`, every static gate. One gate asked for a change on the way: call
  separation refused `DataflowEngine.removeEdgesInto` as a public method only its class calls, so it is
  `_removeEdgesInto` (§3.1).
- The presuite, first run: 3 tests failed. `SystemTest_macroInspectorFindsByName` by a premise ("more
  than ten and at most forty" classes found by the word `Sheet`: with `SheetError` renamed there are
  ten), so it finds by the word `Simple`; and two code-browser tests by pictures alone (`image_1` of
  `…CodeBrowserWalksPackageClassCategoryMethod`; `image_2`, `image_3` of `…FindInCodeFromASelectedName`):
  core's class list is three names longer. Each was looked at, cropped to its changed box, before it
  was recaptured: the list a few pixels higher around `Point`, the thumb a pixel lower, nothing else.
- With those: the presuite green, 698 tests, `failed: 0`; the suite by finger green.
- `SystemTest_macroInspectorFindsByName` at `--speed=normal`, played alone, ends `completed: false`
  (it plays past the single runner's two-minute bound). MEASURED on the base too, before any edit of
  this plan: `results/known-before.txt`. Not this plan's, and not played by its axis matrix.
- `SystemTest_macroSpreadsheetResizeViewport` at `--speed=normal`, played alone, fails at its first
  claim (`the window repositions to the top-left … expected: 20@10 found: 8@8`), every play. Met by
  the rehearsal's axis matrix (3 failing plays of 387), then MEASURED twice on the base build with
  the same first line: the second line of `results/known-before.txt`, filed (§11.7).

### 5.4 U2 on the proving clone (`probes/node-as-built.js` → `results/node-as-built.json`)

The same circuit, each reading output box | output | driven text:

| step | reads |
|---|---|
| a new node, an input given | (empty) \| undefined \| ? ; no error logged |
| a program sets the text to `in1 * 2`, input 3 | 6 \| 6 \| 6, at once |
| `in1 + 100` typed, the caret still in the box | 6 \| 6 \| 6 |
| input 5 while typing | 10 \| 10 \| 10 (the formula it had) |
| a click elsewhere | 105 \| 105 \| 105, no input moved |
| `in1 + 1` typed, then Escape | the text `in1 + 1` stands; 6 \| 6 \| 6 |
| an undo of the text from outside the box | the text `in1 + 100` again; 105 \| 105 \| 105 |
| a text that does not compile | #SYNTAX \| 105 \| 105 ; the same with the input moved to 9 |
| a formula that throws | #ERR \| 105 \| 105 ; one `DATAFLOW_ERROR` in the console |
| `@input1 + 1`, input 9 | 10 \| 10 \| 10 |
| `(mix (new Color 0, 0, 0), (new Color 200, 100, 50)).toString()` | rgb(100,50,25) three times |
| a blank text | (empty) \| the last output \| the last text |
| `frame` | an edge from the frame source, the source ticking, the output moving on |
| a copy, not yet added | no edge; added: the edge, and it ticks |
| a loaded window, not yet added | no edge; added: the edge, and it ticks |
| the copy and the loaded one destroyed | their edges gone |
| `frame` replaced by `seconds` | the frame edge gone, the seconds edge and its ticking there |
| a formula of no time | no edge, neither source ticking |
| a text wired into the formula box | its words are the formula at the wire's offer (27); changed, the new one in the same pass (36); driven to a formula of time and back, the edges follow |
| a bare `stopEditing` (a grab, a put-away) | committed |
| the Degrees converter as built | 50 \| 50 \| 122 \| 122; its Celsius slider at 30: 30 \| 30 \| 86 \| 86 |
| everything destroyed | neither time source ticking |

The only error line of the whole run is the one `DATAFLOW_ERROR` the thrown formula is meant to log.

A node copied while a person types (`probes/mid-typing-copy.js`): the original, committed `frame >= 0`
and being retyped as `seconds > 1`, stays driven by the frame source and typing goes on in it; its
copy holds the typed text, no caret and no formula; added, it is driven by the seconds source.

### 5.5 What U2 moves in the suite

- **The presuite before the new tests and the recapture**: every rig green; in the two suite legs
  exactly 5 tests failed, by 11 picture lines and no claim. The same 5, by pictures alone, at dpr 2 and
  by finger. Each picture was looked at, cropped to its changed box, before it was recaptured (§7.2,
  step 6, says what each shows):
  `SystemTest_macroDegreesConverterFourWayDrive` (4 pictures),
  `SystemTest_macroACopiedCircuitWorksPastItsFirstWidget` (2),
  `SystemTest_macroALoadedCircuitWorksPastItsFirstWidget` (2),
  `SystemTest_macroEveryCreatorMakesItsProduct` (1),
  `SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly` (2).
- **The three new tests on the tree before U2** (U1's commit, the tests copied in;
  `results/new-tests-before-u2.txt`): each fails, by nearly every claim.
- **With them and the recapture**: `PRESUITE EXIT=0 OK`, every leg `PASS` (367 s); 701 tests, `failed: 0`.
- **Two gates asked for a change on the way.** hand-lists: the connector-caller allowlist became a list
  of two, which needs its marker naming a real guard. check-layering [D]: the new tests first read
  the node's private field `_formula`; a macro reads no private member, so the node answers a public
  query, `formulaInForce` (§6.3 item 6), and call separation's marker went on the one private method
  that calls it.

### 5.6 What neither unit changes

- **A sheet.** Every sheet test passes unchanged in U1 but for names in their words and the two-line
  call `cell.commitSource source`; no sheet picture moves.
- **The engine's passes.** `removeReferenceEdgesInto` on a cell drops what `removeEdgesInto` dropped
  (a cell has only plain records into it). The plant that makes it drop wires too is seen by the node's
  test, not by a sheet's (Appendix A.3).

### 5.7 The cost of the join walk (`probes/join-cost.js`)

A panel of 1000 slider-and-text pairs (3001 widgets, a slider holding its button; 1000 hold a wire)
and a panel of 2000 plain rectangles (2001 widgets); the walk alone over a structure whose edges stand, 300 walks timed together, the median of
five rounds; and `world.add` of a fresh copy of the panel, the median of seven.

| build | the walk's body | the wired panel (3001 widgets), ms a walk | the plain panel (2001 widgets), ms a walk |
|---|---|---|---|
| the base (`32edc833`) | `each.wiring().declareEdges() if each.wires?` | 0.145, 0.146 | 0.023, 0.023 |
| the plan's last unit | `each._declareDataflowEdges()` | 0.156, 0.157 | 0.027, 0.027 |

Each build was measured twice (`results/join-cost.txt`), on a quiet machine. The method call in place
of the field read adds about 0.004 ms to a walk over 2001 widgets that hold no wire and 0.011 ms to
one over the 3001 of the wired panel: 2 to 4 nanoseconds a widget. The whole `world.add` of a fresh
copy of the wired panel read 0.6 to 0.7 ms on both builds, at the page clock's step of 0.1 ms: the
change is below what that reading resolves.

### 5.8 The production tree

`fg homepage` on the plan's last unit: `HOMEPAGE EXIT=0 OK` (the production profile built, its smoke green: booted
from the pre-compiled image, the snapshot round trip clean, the lazy parts loading where the smoke asks
for them).

The image, built with `./build_it_please.sh --profile homepage` on the rehearsal's clones at the base
and again on U2 (`results/rehearsal/u3.txt`):

| | at the base | after U2 | |
|---|---|---|---|
| `js/pre-compiled.js` (core, compiled) | 1 067 748 bytes | 1 071 753 bytes | +4 005 bytes, 0.4% |
| the whole production tree | 6 492 KB | 6 508 KB | +16 KB |

Core takes `Formula`, `FormulaError` and `FormulaHelpers`; the lazy `spreadsheet` part loses
`FormulaCompiler`, `SheetError` and `FormulaHelpers`.

### 5.9 The rehearsal (fresh clones, the patches as shipped, this plan's own steps)

Fresh clones of both repositories at the base, with their own `Fizzygum-builds/`; this plan's folder
committed alone; then §7 followed step by step, from the patches, the lists and the message files as
shipped. Every line quoted here is kept, as printed, under `prototype/results/rehearsal/`.

| | step | printed |
|---|---|---|
| U1 | 1 | both patches applied after a silent `--check` |
| | 3 | `BUILD EXIT=0 OK` |
| | 4, 5 | two lines `<name> mouse rc=0 finger rc=0`; `OK — unit u1: 28 references of 2 test(s), each with the hash the plan records; no other reference changed` |
| | 7 | `AXIS MATRIX OK: 384 plays, 10 test(s) × 13 axes × 3, 2 known before the plan and not played` (its first run: below) |
| | 9 | `PLANT CHECK OK: 6 rows, 5 plants, each seen failing by its claim` |
| | 10 | `PRESUITE EXIT=0 OK`, every leg `PASS`, 385 s; 698 tests, `failed: 0`; by finger 679, `failed: 0` |
| U2 | 1 | both patches applied after a silent `--check` |
| | 3 | `BUILD EXIT=0 OK` |
| | 4, 5 | eight lines `<name> mouse rc=0 finger rc=0`; `OK — unit u2: 76 references of 8 test(s), each with the hash the plan records; no other reference changed` |
| | 7 | `AXIS MATRIX OK: 312 plays, 8 test(s) × 13 axes × 3` |
| | 8 | four sequences, each exit 0; no `WORLD_INVENTORY_` line |
| | 9 | `PLANT CHECK OK: 33 rows, 23 plants, each seen failing by its claim` |
| | 10 | `PRESUITE EXIT=0 OK`, every leg `PASS`, 357 s; 701 tests, `failed: 0`; by finger 682, `failed: 0` |
| | after 10 | the tier-naming gate's self-test, alone: exit 0, `[tier-naming-gate] SELFTEST PASS — 16 cases` |
| U3 | 1, 2 | the patch applied after a silent `--check`; `OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md 426 open item(s), 0 closed; …` |
| | 3 | `HOMEPAGE EXIT=0 OK` |
| | 4 | the as-built probe's readings equal the shipped ones (the `diff` prints nothing); the sheet probe's lines as §7.3 quotes them |
| | 5 | `GAUNTLET EXIT=0 OK`: 34 legs of 34 `PASS`, 3642 s (61 minutes). This is the rehearsal's second gauntlet (below) |
| | 6 | the mechanical parts, with a stand-in INDEX line: the folder moved to `docs/archive/node-as-cell/`; `DATE-OF-CLOSE` replaced, once in each of its two files; both greps print nothing outside the plan's own folder; `fg doc-narration`: `OK — ` |

The trees the rehearsal committed are, file for file, the proving clone's: one tree hash for
Fizzygum-tests at U2, and for Fizzygum too, this plan's folder apart.

**What the rehearsal met that the proving clone had not.** Two things, and each changed this plan.

- **A test that fails alone at `--speed=normal` on the base** (U1, step 7's first run, which ended
  `AXIS MATRIX FAILED: 3 failing play(s)`): `SystemTest_macroSpreadsheetResizeViewport`,
  `speed normal 0/3`. Played twice on the base's own build it fails the same way, at the same first
  line, so it is not this plan's: it is the second line of `known-before.txt`, §11 item 7 and a line of
  the backlog. The second run printed the line the table quotes.
- **The gauntlet's tier-naming audit** (U3, step 5's first run). The node's private method was first
  named `_commitFormula`, and in a widget class a private `_apply…` or `_commit…` method must be a
  classified geometry corner (`docs/architecture/words.md`). Three legs failed on that one name:
  `tiernaming`, its script twin, and `selftests`, whose tier-naming proof plays the real gate as its
  control; each failed alone too, and the other 31 legs passed
  (`results/rehearsal/first-gauntlet.txt`). No presuite leg holds that audit, so two green presuites
  had not met it. The method is `_takeTextAsFormula` (§3.2), `words.md` says what commit means for a
  formula, U2's two patches were cut again, and the rehearsal went back to its U1 commits and ran U2,
  U3 and the gauntlet again from them: U2's and U3's rows above are that second run's, and the trees
  were compared after it. U2 now runs the audit's own proof alone after its presuite (§7.2), two
  minutes that would have met the name an hour sooner.

---

## 6. Decisions

### 6.1 Ruled by the owner (2026-12-31, from before and after pictures: `prototype/review/review.html`)

| # | The choice | The ruling |
|---|---|---|
| 1 | What a person types in a node's formula box | The EXPRESSION alone (`in1 * 2`), as in a cell. The function form goes. Cost accepted: the inputs are named `in1` to `in4`, no longer by the person. |
| 2 | When a changed formula takes effect | When editing FINISHES (a click away), as a cell commits; not at every keystroke. |
| 3 | A broken formula | `#SYNTAX` or `#ERR` in the node's output box, as a cell shows it; widgets wired after the node keep their last good value. A new node is simply empty. |
| 4 | The inputs | The four numbered inputs stay. A pin per name used in the formula needs a wire that names a pin: filed (§11), not done. |
| 5 | The output | Stays text. Showing what a cell shows (a swatch, a live widget) is a later slice (§11). |
| 6 | Where the shared formula code lives (the notebook's D3) | In CORE, beside the dataflow engine. |

Also ruled then, as proposed: `@` in a node's formula is the node; the error value is renamed
(`SheetError` → `FormulaError`); the two experimental nodes (regex, diff) are untouched; no
compatibility for saved worlds that hold old-style formulas.

### 6.2 Still the owner's

None blocks the plan. One thing is the owner's to look at when it is built, because it is feel and not
logic: **the wait between typing a formula and seeing its value.** Until you click away, the node's
output box shows the value of the formula it had. A cell does the same (its value shows when the edit
is accepted), but a cell's edit ends with Enter; a node's box is a text of several lines where Enter
is a new line, so the end is a click elsewhere or Escape. If that reads as "nothing happened", the
cheapest answers are in §11 (a mark on the box while its text is not yet in force), none taken here.

### 6.3 Settled by the author (the owner may overrule any; each is small to change)

1. **Escape ends the edit and the typed text takes effect.** A text box has no cancel: Escape keeps
   what was typed (as it does today in every text). So the formula follows. (MEASURED: test T2,
   "Escape".)
2. **A change of the box's text made with no caret in it takes effect at once**: a program's
   `setText`, an undo from outside the box, a text wired into the box. Inside a dataflow pass too
   (a wire's delivery): the node commits and computes in the same pass (MEASURED: T2, "a text wired
   into the formula box"; the probe's `in1 * 3` → 27, then 36 in one pass).
3. **A formula that throws logs to the console**, as a cell's does (`DATAFLOW_ERROR`, the engine's
   line, outside the drain). The suite treats that token as by-design; the three new tests pass with
   it in their logs.
4. **A node asked to compute again under a broken formula (a `bang`) delivers its last good output
   again**, since that is its output.
5. **The node's inputs stay numbers** (`Number(...)` in the four setters). A formula over texts is a
   different pin kind: not this plan.
6. **`formulaInForce` is public; the node's field `_formula` is not.** A cell's `formula` is a public
   field; the node's is filled the first time it is asked, so what is public is the question.
7. **`DataflowEngine.removeEdgesInto` becomes private** (`_removeEdgesInto`). Its last outside caller
   was the sheet's compiler; the gate requires it.
8. **A formula's function sees no local of the compiler** (`Formula._functionOf`). Before, the `eval`
   sat inside `FormulaCompiler.commit`, so a formula could read `cell`, `engine`, `indented`. Nothing
   used it (the suite is green); a formula that did would now get a `#ERR`.
9. **The node sets no reference text on its formula box** (`hashOfTextConsideredAsReference`). That
   protocol exists to draw a "modified" mark on a code box; the node compares with its formula's
   `source` instead and draws no mark.
10. **A formula typed as a function (the form a node took before) gets no special answer.** It is an
    expression whose value is a function, so the output box shows the function's own text
    (`function(in1) { return in1 * 2; }`) and the node hands that on: a text it drives shows it, a
    slider it drives reads `NaN` (MEASURED: `prototype/probes/function-style.js`,
    `results/function-style.json`). A badge for "this formula's value is a function" would be a few
    lines in `recalculateOutput`; it is not built, since it would serve only texts in the old form
    and no compatibility is owed.

---

## 7. The units

In this section `ROOT` is `/Users/davidedellacasa/code/Fizzygum-all` and `PLAN` is
`ROOT/Fizzygum/docs/plans/node-as-cell`. Write both out in full in every command.

U1 and U2 each close on a green presuite and a green suite by finger; U3 closes on the one gauntlet.
A unit is two commits, the tests repository first, each with the message file this plan ships
(`PLAN/messages/`), ended by your attribution lines. (U3 has no tests commit.)

**Before U1 the plan's folder is committed, alone** (§0.5, step 3): each unit commits with
`git add -A`. `git -C ROOT/Fizzygum status --short` prints nothing when U1 starts.

**If a patch does not apply**, the tree moved since this plan was cut. Do not force it (`--3way`,
`--reject`) and do not edit it. Appendix B says, file by file, what each patch does; where a hunk's
context moved but the method it changes stands, make the same edit by hand, then go on. Where what the
patch changes is no longer there, stop and report.

**The three numbers this plan's patches change, and no other.** U2's Fizzygum patch raises `Widget`'s
method ceiling from 422 to 423 (`buildSystem/check-complexity-ratchets.js`, its dated reason beside
the number), adds one name to check-layering's connector-caller allowlist with the hand-list marker a
list of two needs, and adds one `# public-call-sanctioned:` marker. Call separation's query budget
stays where it stands, the two root notes stay under their byte ceilings (neither is edited), dead
methods gains nothing. A gate that prints another number, or asks for another marker, is a finding:
stop and report.

**The pictures this plan moves.** A patch carries no picture: step 4 captures them, and step 5 holds
each to the hash this plan was proven with. U1 moves the pictures of 2 tests of the suite; U2 adds 3
tests and moves the pictures of 5. Their names are in `PLAN/prototype/results/uN-pictures.txt`. A
moved picture of any OTHER test is a fault to find, never a picture to capture.

**The counts.** 698 tests before U1 and after it; 701 after U2. By finger: 679 before U1 (READ: the 698 less the 19 tests declared mouse-only), 679 after it (MEASURED),
682 after U2 (MEASURED: the three new tests play under both pointers).

**A command's working directory.** A script of the tests repository is run as
`cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests && node scripts/…` in ONE command (the guard
hook refuses a tests script run from another repository). Give `--prelude=`, `--tests-repo=`,
`--from=` and `--known=` absolute paths. The plan's own programs (`PLAN/prototype/*.js`, `*.sh`) are
run by absolute path from anywhere.

### The loop of U1 and U2 (eleven steps; `uN` is `u1` or `u2`)

1. **Apply.** `git -C ROOT/Fizzygum apply --check PLAN/patches/uN-fizzygum.patch`, then the same
   without `--check`; then both for `git -C ROOT/Fizzygum-tests` with `PLAN/patches/uN-tests.patch`.
   `git status --short` of each repository shows what the unit's section says.
2. **Read** the unit's source diff against Appendix B: every file listed is changed, and no other.
3. **Build.** `ROOT/fg build > /tmp/fg-build-run.log 2>&1`, in the background;
   `/tmp/fg-build.verdict` reads `BUILD EXIT=0 OK`. The build runs every static gate.
4. **Capture** the unit's pictures, on both pointers (the tests it adds, and the tests whose pictures
   it moves):
   `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=PLAN/prototype/results/uN-pictures.txt > /tmp/uN-capture.log 2>&1`,
   in the background. The log holds one line a test, each `<name> mouse rc=0 finger rc=0`. (A capture
   that did not start says why in `/tmp/cap-<test>-<pointer>.log`.)
5. **Check what was captured.**
   `node PLAN/prototype/check-new-references.js --tests-repo=ROOT/Fizzygum-tests --unit=uN`: its last
   line begins `OK — unit uN:` and is the one the unit's section quotes. It holds every reference of
   the unit's listed tests to the hash this plan was proven with (a reference's name carries the hash
   of its raw pixels), and requires that no reference outside those tests changed. A picture with
   another hash, or a moved picture of another test, is a FINDING: stop and report. Never capture
   over it.
6. **LOOK.** Open the pictures the unit's section names, at dpr 1
   (`ROOT/Fizzygum-tests/tests/<name>/automation-assets/…/SWCanvas/ceilPixRatio_1/*.png`), and read
   them against what the section says each must show.
7. **Every axis.**
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 --from=PLAN/prototype/results/uN-axis-tests.txt --known=PLAN/prototype/results/known-before.txt > /tmp/uN-axis.log 2>&1`,
   in the background. Its last line is the unit's `AXIS MATRIX OK: …`. (`known-before.txt` names two
   plays that fail on the tree before this plan too, each with its reason: they are not played.)
8. **Followers** (U2 only: U1 adds no test). Four runs from `Fizzygum-tests`, the unit's sequence (its
   section names it) with no flag, with `--pointer=finger`, with `--drive=script`, and with both, each
   appending to `/tmp/u2-followers.log`. Each exits 0, and
   `grep -c WORLD_INVENTORY_ /tmp/u2-followers.log` prints 0.
9. **Plants.**
   `node PLAN/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN > /tmp/uN-plants.log 2>&1`,
   in the background. Its last line is the unit's `PLANT CHECK OK: …`. A plant that leaves its test
   passing means a rule nothing holds: stop and report. Steps 7, 8 and 9 may run side by side, as the
   rehearsal ran them (8 browsers, 1 and 6); step 10's two runs each run alone.
10. **The gate.** `pgrep -lf legacyScreenSaver` prints nothing (else `pkill -f legacyScreenSaver`).
    `ROOT/fg presuite > /tmp/fg-presuite-run.log 2>&1`, in the background: `/tmp/fg-presuite.verdict`
    reads `PRESUITE EXIT=0 OK`, every leg `PASS`, and `/tmp/fg-dpr1.log` holds the unit's test count
    with `failed: 0`. Then, from `Fizzygum-tests`:
    `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/uN-finger.log 2>&1`, in
    the background: exit 0, the unit's finger count, `failed: 0`.
11. **Commit**, the tests repository first. Copy `PLAN/messages/uN-tests.txt` to `/tmp/msg.txt`, append
    a blank line and your attribution lines, `git -C ROOT/Fizzygum-tests add -A`, read
    `git status --short` against the unit's section, `git -C ROOT/Fizzygum-tests commit -F /tmp/msg.txt`.
    Then the same for `ROOT/Fizzygum` with `PLAN/messages/uN-fizzygum.txt`.

### 7.1 U1: a formula is a core class a dataflow node holds

- **After step 1.** Fizzygum: 23 ` M`, 3 ` D` (`src/spreadsheet/FormulaCompiler.coffee`, `FormulaHelpers.coffee`,
  `SheetError.coffee`) and 3 `??` (`src/dataflow/Formula.coffee`, `FormulaError.coffee`,
  `FormulaHelpers.coffee`). Fizzygum-tests: 18 ` M`.
- **Step 5 prints** `OK — unit u1: 28 references of 2 test(s), each with the hash the plan records; no other reference changed`.
- **Step 6, what the pictures must show.** Both tests show the code browser's list of core's classes
  around `Point`. Against the picture each replaces (`git -C ROOT/Fizzygum-tests show HEAD:<the old path>`
  if you want it beside), the list stands a few pixels higher and its scroll thumb a pixel lower: the
  list is three names longer (`Formula`, `FormulaError`, `FormulaHelpers`). Nothing else differs:
  the selected class, its categories and its methods are as they were.
  `SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod`: `image_1`.
  `SystemTest_macroFindInCodeFromASelectedName`: `image_2`, `image_3`.
- **Step 7 prints** `AXIS MATRIX OK: 384 plays, 10 test(s) × 13 axes × 3, 2 known before the plan and not played` (the 10 tests whose macro source or pictures U1 changes; the other
  three the patch touches change metadata words alone).
- **Step 9 prints** `PLANT CHECK OK: 6 rows, 5 plants, each seen failing by its claim`.
- **Step 10:** 698 tests, `failed: 0`; by finger 679, `failed: 0`.
- **Step 11.** Fizzygum-tests: 18 `M` (the patch's files) and the references of the three moved pictures, 12
  out and 12 in, a `.js` and a `.png` each (git pairs some as renames: 20 `A`, 20 `D`, 4 `R` in the
  rehearsal). Fizzygum: 23 `M`, 2 `A` (`Formula.coffee`, `FormulaError.coffee`), 2 `D`
  (`FormulaCompiler.coffee`, `SheetError.coffee`), 1 `R` (`FormulaHelpers.coffee`, moved).
- Nothing a person can see changes in this unit, and the node is untouched: it still evaluates its
  text as a function. Do not anticipate U2 here: U1 must stand green alone.

### 7.2 U2: the calculating node computes with a formula

- **After step 1.** Fizzygum: 17 ` M` (Appendix B.2 names each). Fizzygum-tests: 1 ` M`
  (`scripts/serialization-roundtrip-headless.js`) and 3 `??` (the three new tests' folders).
- **Step 5 prints** `OK — unit u2: 76 references of 8 test(s), each with the hash the plan records; no other reference changed`.
- **Step 6, what the pictures must show.** The three new tests: Appendix C, each picture's row. The
  five moved:
  - `SystemTest_macroDegreesConverterFourWayDrive` (`image_0` to `image_3`), and `image_1`, `image_2`
    of `SystemTest_macroACopiedCircuitWorksPastItsFirstWidget` and of
    `SystemTest_macroALoadedCircuitWorksPastItsFirstWidget`: each converter's two formula boxes read
    `# °C → °F formula` / `Math.round in1*9/5+32` and `# °F → °C formula` / `Math.round (in1-32)*5/9`,
    with no `(in1)->`; the second box has no horizontal scroll bar (its line is shorter than the box
    now). Every NUMBER in the picture is the one it was (the sliders, the two texts).
  - `SystemTest_macroEveryCreatorMakesItsProduct` (`image_3`): the new calculating node's formula box
    reads `# formula here e.g.` / `# in1 * 2`.
  - `SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly` (`image_2`, `image_3`): the
    inspector's member list scroll thumb is a few pixels shorter (`Widget` has one more method).
    Nothing else differs.
- **Step 7 prints** `AXIS MATRIX OK: 312 plays, 8 test(s) × 13 axes × 3`.
- **Step 8's sequence:**
  `node scripts/run-sequence-headless.js SystemTest_macroACalculatingNodeComputesAsACellDoes SystemTest_macroANodesFormulaTakesEffectAsItsEditEnds SystemTest_macroANodeTicksWhileItsFormulaNamesTime SystemTest_macroAnalogClockInspectEdit >> /tmp/u2-followers.log 2>&1`
  (flags, where there are any, go before the names).
- **Step 9 prints** `PLANT CHECK OK: 33 rows, 23 plants, each seen failing by its claim`.
- **Step 10:** 701 tests, `failed: 0`; by finger 682, `failed: 0`.
- **After step 10, the naming audit's own proof, alone** (two minutes). No presuite leg holds the
  tier-naming audit, and U2 adds private methods to a widget class. From `Fizzygum-tests`:
  `node scripts/tier-naming-audit/tier-naming-gate-selftest-headless.js > /tmp/u2-tiernaming.log 2>&1`,
  in the background: exit 0, its last line `[tier-naming-gate] SELFTEST PASS — 16 cases`. Its control plays the real gate on one test,
  and that gate fails on any private `_apply…` / `_commit…` method of a widget class that no family
  claims: the rehearsal's first gauntlet failed three legs on the name the node's private method first
  had (§5.9). A `FAMILY_OUT_OF_STEP` line here names a method to rename
  (`docs/architecture/words.md`, "apply, commit"), never a table to extend.
- **Step 11.** Fizzygum-tests: 1 `M` (`scripts/serialization-roundtrip-headless.js`), 126 `A` (the three new
  tests' six files, and 120 reference files, a `.js` and a `.png` each: the new tests' 16 references
  and the 44 the moved pictures take) and 88 `D` (the 44 references the moved pictures leave).
  Fizzygum: 17 `M`.
- The three new tests log one `DATAFLOW_ERROR` line each time a formula throws on purpose (T1's
  `#ERR` claim): the engine's own line for a throw in a recompute, by design, and no failure.

### 7.3 U3: the ledger, the closing checks, the close

Fizzygum only.

1. **Apply** `git -C ROOT/Fizzygum apply --check PLAN/patches/u3-fizzygum.patch`, then without
   `--check`: 3 ` M`, `docs/BACKLOG.md` (§12's line leaves the queue, what §11 files joins it),
   `docs/plans/unification-survey-plan.md` (its §12 says DONE) and
   `docs/plans/notebook/notebook-design-proposal.md` (its D3 is ruled; its formula paragraphs name the
   classes that stand). The patch writes the plan's path as it will be once archived
   (`docs/archive/node-as-cell/`), and the token `DATE-OF-CLOSE` twice, for step 6 to replace.
2. `ROOT/fg doc-narration`: its first line begins `OK — `.
3. **The production tree.** `ROOT/fg homepage > /tmp/fg-homepage-run.log 2>&1`, in the background:
   `/tmp/fg-homepage.verdict` reads `HOMEPAGE EXIT=0 OK`. (It builds the production profile, runs its
   smoke, and puts the dev build back. `Formula` is core, so it is in the production image, and the
   calculating node is in the lazy `authoring` part, which now reaches a core class where it reached
   none: the smoke's lazy-part checks are what load it there.)
4. **The probes, for the record:**
   `cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests && mkdir -p .scratch/node-cell-probes && cp /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/node-as-cell/prototype/probes/*.js .scratch/node-cell-probes/ && node .scratch/node-cell-probes/node-as-built.js > /tmp/u3-node-as-built.log 2>&1 && diff .scratch/node-cell-probes/results/node-as-built.json /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/node-as-cell/prototype/results/node-as-built.json && node .scratch/node-cell-probes/sheet-orphan-edges.js`.
   The first probe reads every claim of U2 off a page of the build and writes its readings beside
   itself; the `diff` against the readings this plan ships prints nothing. The second prints
   `"subscribersWithTheSheet": 1`, `"subscribersAfterACopyNeverAdded": 2`, `"theCopyIsAnOrphan": true`,
   `"subscribersAfterTheCopyIsDestroyed": 1`, `"subscribersAfterTheSheetIsDestroyed": 0`, `"errors": []` (the defect §11.1 files, still there: this plan does not fix it). (`.scratch/` is
   gitignored.)
5. **The ONE gauntlet**, alone on the machine. `pgrep -lf legacyScreenSaver` prints nothing.
   `ROOT/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`, in the background (about an hour: 61
   minutes in the rehearsal); `/tmp/fg-gauntlet.verdict` reads `GAUNTLET EXIT=0 OK`. If it is not
   green: stop and report, naming the leg, its tally (`FAIL` or `FAIL(passed-alone)`) and its kept log
   (`/tmp/fg-<leg>.parallel-fail.log`). Do not run it again in the hope that it passes.
6. **The close**, as `ROOT/.claude/skills/close-arc/SKILL.md` says, with this run's grant in place of
   its wait:
   - `git -C ROOT/Fizzygum mv docs/plans/node-as-cell docs/archive/node-as-cell`;
   - in the moved plan: an archive stamp ABOVE the status block, which stays, in the form of the first
     block of `docs/archive/copied-circuit-edges/copied-circuit-edges-plan.md`
     (`> **ARCHIVED <date> — CLOSED, COMPLETE, on one green gauntlet, <n> legs of <n>.**`, then each
     commit's sha, where the living rules stand, and the gauntlet's verdict line); a section
     `## As built (<date>): what the plan did not foresee` before `## The BACKLOG ledger`'s parent
     section (§11), saying everything that differed from this plan, or that nothing did;
   - replace `DATE-OF-CLOSE` by the date of the close, in `docs/BACKLOG.md` and in
     `docs/plans/unification-survey-plan.md`; then `git -C ROOT/Fizzygum grep -n 'DATE-OF-CLOSE'`
     prints nothing outside the plan's own folder;
   - one line in `docs/archive/INDEX.md`, above the line of `copied-circuit-edges/` and in its form
     (`- **`node-as-cell/node-as-cell-plan.md`** — COMPLETE <date> (…). …`: how it was authored, then
     what stands now, in the present tense);
   - `git -C ROOT/Fizzygum grep -n 'plans/node-as-cell'` and the same in `ROOT/Fizzygum-tests` print
     nothing outside the plan's own folder (the new tests' `provenance` names the plan by its name,
     not its path);
   - the memory note `node-as-cell-arc.md` and its `MEMORY.md` line: done, the shas, and what the run
     learned;
   - `ROOT/fg doc-narration` again: `OK — `;
   - one commit of Fizzygum with `PLAN/messages/u3-fizzygum.txt` (now under
     `docs/archive/node-as-cell/messages/`) and your attribution lines.
7. **NEVER PUSH.** Report: the commits of both repositories, the gauntlet's verdict line, everything
   that differed from this plan, and what §11 files. Your final report IS the end-of-arc review.

---

## 8. Verification, in one place

| When | What | Expected |
|---|---|---|
| each of U1, U2, step 3 | `fg build` | `BUILD EXIT=0 OK`: every static gate, U2's with the three numbers of §7 |
| step 5 | `check-new-references.js --unit=uN` | the unit's `OK — unit uN: …` line |
| step 7 | `axis-matrix.js`, the unit's list, 13 axes × 3 | the unit's `AXIS MATRIX OK: …` line |
| step 8 (U2) | four follower sequences | each exit 0; no `WORLD_INVENTORY_` line |
| step 9 | `plant-check.js --unit=uN` | the unit's `PLANT CHECK OK: …` line |
| step 10 | `fg presuite`, then the suite by finger | `PRESUITE EXIT=0 OK`; the unit's two counts, `failed: 0` |
| after step 10 (U2) | the tier-naming gate's self-test, alone | exit 0, `[tier-naming-gate] SELFTEST PASS — 16 cases` |
| U3 | `fg doc-narration`, `fg homepage`, the two probes | `OK — `; `HOMEPAGE EXIT=0 OK`; the probes' lines |
| U3 | ONE `fg gauntlet` | `GAUNTLET EXIT=0 OK` |

The cadence: a unit (a commit) closes on `fg presuite`, which holds the dpr-1 suite, its script twin,
the paint audit, a dpr-2 rider and the one-browser rigs (among them the serialization rig, which U1 and
U2 each edit, and the pin sweep, which resolves the node's four input pins and its output). The suite
by finger rides beside it because both units move pictures that exist per pointer. `fg gauntlet`
closes the arc, once: what it alone sees (the real clock, dpr 2 whole, WebKit, the seven audits) is met
there, and step 7's axis matrix has already played every changed test on each of those axes. One audit
judges names, not plays, so no axis of the matrix meets it: the tier-naming audit, whose own proof U2
runs alone for that reason.

**What no step of this plan can see**, said plainly: how the wait between typing and the value FEELS
(§6.2), which is the owner's to judge on the built thing.

---

## 9. Risks

| # | Risk | What holds it |
|---|---|---|
| R1 | A saved world or widget file holding a node with a function-style formula shows the function's own text in the node's output box after loading, and hands the function on (§6.3 item 10). | Ruled: no compatibility (§6.1). The two shipped circuits that had one (the converter's nodes) are rewritten in U2; no test loads an old file. Nothing to do. |
| R2 | The one line added to `TextWdgt.noteEditEnded` tells EVERY text's listener as an edit ends, not only a node's. | The listeners today are code boxes (`ScriptWdgt`, `MemberEditorWdgt`, through `TextAreaWdgt`), whose answer to the notice is to set a "modified" mark from a comparison they already make at every keystroke: asked once more with the same text, they answer the same. MEASURED: the suite's pictures of every code box are unmoved by U2 (§5.5: the only moved pictures are the five listed). |
| R3 | A formula box's notice arrives while the node is being torn down (an edit ended by the node's own destruction). | `_takeTextAsFormula` declares edges only `unless @isOrphan()`; `updateTarget` on a dying node marks a node the engine drops (`removeAllEdgesOf` clears the pools). MEASURED: the followers of the three tests are clean (no `WORLD_INVENTORY_` line), and T3 destroys two nodes whose formulas name time. |
| R4 | The join walk now makes a method call per widget of a joining subtree, where it read a field. | MEASURED, §5.7: about 0.004 ms more a walk over 2001 widgets that hold no wire, 0.011 ms over 3001 of which 1000 hold one: 2 to 4 nanoseconds a widget. The whole `world.add` of the wired panel's copy reads 0.6 to 0.7 ms on both builds. |
| R5 | A plant or a test of this plan depends on a slider's pixel-to-value arithmetic (the dial dragged to 29, to 84). | The values are asserted as premises before they are used; a change of the slider's geometry fails the premise by name, not a later claim obscurely. |
| R6 | The production image grows. | By three small classes; `FormulaCompiler` (137 lines) leaves the lazy `spreadsheet` part. MEASURED, §5.8. |
| R7 | The `Widget` method ceiling is raised by one. | A ceiling is a budget (lint doc §3b): raised in the change that needs it, its dated reason beside the number. The alternative, folding the node's question into an existing `Widget` method to save the count, is the shape bent to the count (§10). |
| R8 | A cell's formula could read the compiler's locals before (§6.3 item 8). | No formula in the suite or the shipped sheets does. A user's saved sheet that did would show `#ERR` in that cell. |

---

## 10. Rejected (do not re-attempt without new evidence)

- **The node keeps the function form, compiled once.** It would remove the recompile and nothing
  else: two formula languages would remain, with two error behaviours. The owner ruled the expression
  (§6.1 choice 1).
- **A shared base class or record for a cell and a node** (the notebook proposal's "one record").
  They share no state but the formula (§4.1). And the house has no mixins.
- **`Formula` in the `spreadsheet` part, the node awaiting the part.** A node computes inside a
  dataflow drain: there is nothing to await there, and a part's absence must be a no-op at every call
  site, which "the node cannot compute" is not. Core (§4.2), ruled (§6.1 choice 6).
- **`Formula` in `app-kit`** (the base layer both lazy parts require). It would work for packaging,
  but the class serves the engine, names no app, and the notebook's third holder may be core.
- **Commit at every keystroke.** Ruled against (§6.1 choice 2): a half-typed formula would flash
  `#SYNTAX` into the output box at each letter and, when it happened to compile, drive real widgets
  with a half-meant value.
- **Commit only at the end of an edit** (no notice of other changes). Leaves a program's `setText`,
  an outside undo and a wire into the box without effect until an input moves: today's defect, kept
  for three reachable cases (§4.3).
- **The node's formula eager instead of lazy** (compiled at construction, and again in a copy hook
  and a load hook). Three sites that must each remember, against one accessor. And the copy hook is
  the one a later class forgets.
- **A copy shares its original's formula** (no `copyTransients`). Right while the texts agree, wrong
  for a copy made while a person types (MEASURED, §3.2): the copy would show one text and compute
  another, with no caret in it to explain why.
- **Deliver the error to what the node drives.** Ruled against (§6.1 choice 3); §4.4.
- **Declare a copied node's time edges at its first recompute.** A clock node has no input to bring a
  first recompute, and an edge declared in a pass is what the copied-circuit arc removed (§4.5; that
  plan's §10).
- **Fold the node's join question into `Wiring.declareEdges`** (to add no method to `Widget`). The
  wiring is the widget's wire list; a formula's time edge is no wire, and a node with a formula of
  time and no wire has no `Wiring` to ask.
- **A pin per name the formula uses** (`price * qty` making two pins). It needs a wire that names the
  pin it lands on, the owner-gated wire vocabulary (`docs/plans/wire-vocabulary-extensions-plan.md`).
  Ruled out of this plan (§6.1 choice 4), filed (§11).
- **Convert saved function-style formulas on load.** No compatibility is owed (§0.5 rule 8).
- **Name the node's private act `_commitFormula`, and list it in the tier-naming audit's table.**
  That table (`FAMILIES`, in `Fizzygum-tests/scripts/tier-naming-audit/tier-naming-prelude.js`) sorts
  geometry corners into their families; a formula taken from a text is no corner, and the audit's own
  advice for such a method is another word. MET, not argued: the rehearsal's first gauntlet (§5.9).

---

## As built (2027-01-01): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited, with the file counts §7 states, and the three gate numbers
moved are the three U2's patch carries. What a unit asks to compare was the one given: every new or moved picture by its
hash, the plants, each failing by its claim (6 rows, 33), the axis matrices (384 plays, 312), U2's four followers with no
`WORLD_INVENTORY_` line, the presuites (698 tests, 701) and the suites by finger (679, 682) with no failure, the
tier-naming gate's self-test (16 cases), the production tree, and both probes, the as-built readings with an empty diff.
What follows is the rest.

**U2's step 5 did not print its OK line: six `.DS_Store` files.** `check-new-references.js --unit=u2` exited 1 with
`FAILED — 6 difference(s)`, each `UNLISTED … .DS_Store` under `SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly`'s
`automation-assets/`: the Finder's own files, from June and July 2026, ignored by git. The references themselves were all
there, 152 files of 76 references, every hash right, none missing, none moved. The run stopped and asked; the owner ruled
the step met (2027-01-01), with neither the files nor the program changed. The program lists a folder's every file, and
the rehearsal's fresh clones held none of these.

**Two sentences about moved pictures are wrong; the pictures are right.** Their hashes are the plan's, and what moved was
measured pixel by pixel. Both sentences are also in the tests repository's commit messages, used as written.
- §5.3 and §7.1 (and `97a28aa287`) say U1's class list stands "a few pixels higher". In
  `macroCodeBrowserWalksPackageClassCategoryMethod` `image_1` its rows stand 9 px LOWER (18 at dpr 2), a pure shift. In
  `macroFindInCodeFromASelectedName` `image_2` and `image_3` no row moves, only the scroll thumb.
- §7.2 (and `150e13f62f`) says U2's inspector thumb is "a few pixels shorter". In
  `macroDuplicatedInspectorDrivesCopiedTargetOnly` `image_2` it has the same length and stands 1 px lower (2 at dpr 2).

**Two living lines the patches left naming a method that does not exist.** A search of the living text for the retired
names found them after U2, and this close corrects both: `docs/architecture/serialization-duplication-reference.md` said
`_formulaInForce` for the public `formulaInForce` (U2's patch wrote it), and the notebook proposal said
`_resolveBoundName`, which U1 deletes, for `SheetModel.exportedValueAt`.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3575 s, none run a second time; `dpr1`, `dpr2` and `webkit`
each played 701 tests and `finger` 682, none failed; the self-tests 31 files, 969 cases. Nothing under `src/`,
`buildSystem/`, the tests or the harness changed after it. The presuites closed U1 in 351 s and U2 in 353.

---

## 11. Filed, not done (each with its evidence; none blocks this plan)

1. **A copied or loaded SHEET declares its cells' edges as it is copied or loaded, not as it joins
   the world.** `SimpleSpreadsheetWdgt._recommitAllCells` runs from the sheet's copy and load hooks, and a
   cell's commit declares edges whether or not the world holds the sheet. MEASURED
   (`prototype/probes/sheet-orphan-edges.js`, on today's build and on the plan's): a sheet whose A1 is `seconds > 0` gives the seconds source 1 subscriber; its window copied and
   the copy never added, 2, the copy an orphan; the copy destroyed, 1; the sheet destroyed, 0, and the
   source no longer ticking (`prototype/results/sheet-orphan-edges.txt`). So a destroyed copy lets go;
   a copy held and never added keeps the source ticking.
   The node does it the other way in this plan (edges at the join). Bringing the sheet to the same
   rule is a small arc of its own: `_recommitAllCells` at the join, through
   `_declareDataflowEdges`.
2. **A pin per name used in a formula.** Owner-gated with the wire vocabulary; §6.1 choice 4.
3. **The node's output as a cell shows it** (a colour as a swatch, a widget live). In effect the
   notebook's code cell; it brings in the notebook's D4. §6.1 choice 5.
4. **A mark on the formula box while its text is not yet in force** (§6.2). The text's
   "modified" notice and the node's comparison are both there; what is missing is only the drawing,
   and a ruling that it is wanted.
5. **The two experimental nodes** (`RegexSubstitutionPatchNodeWdgt`, `DiffingPatchNodeWdgt`) compute
   by their own code, with no formula. Untouched (§6.1).
6. **`docs/plans/dataflow-engine-implementation-plan.md`** names `FormulaCompiler` and `SheetError`
   throughout. It is the record of landed phases, left as written; `src/dataflow/CLAUDE.md` and the
   spec are the present-tense texts, and both are updated. If it is ever archived, that is the
   moment to stamp it.
7. **Two tests fail played alone at `--speed=normal`, on the base too.**
   `SystemTest_macroSpreadsheetResizeViewport`: its title-bar drag lands the window at 8@8 where the
   test expects 20@10, every play (MEASURED twice on the base build; met by the rehearsal's axis
   matrix). `SystemTest_macroInspectorFindsByName`: it plays past the single runner's two-minute
   bound. Both are green at the suite's speed. Neither is this plan's; both are in
   `prototype/results/known-before.txt`, so the axis matrix does not play them.

### The BACKLOG ledger

Removed by U3 (done by this plan):

```
- [ ] ⛔ §12 (Medium; owner: the notebook's D1 to D4): a calculating node as a cell outside a sheet, one formula evaluator
```

Added by U3, under a heading for this plan (each one line, pointing here):

```
- [ ] **A copied or loaded sheet declares its cells' edges as it is copied, not as it joins the world** — a copy never added leaves a subscriber on a time source its cells name; a node declares at the join, `SimpleSpreadsheetWdgt._recommitAllCells` does not (the plan's §11.1, its probe) — by program, low.
- [ ] ⛔ **A pin per name a node's formula uses** — `price * qty` making two input pins; needs a wire that names the pin it lands on (owner: the wire vocabulary; the plan's §11.2).
- [ ] ⛔ **A calculating node's output shown as a cell shows it** — a colour as a swatch, a widget live; in effect the notebook's code cell (owner: the notebook's D4; the plan's §11.3).
- [ ] **A mark on a node's formula box while its text is not yet in force** — the notice and the comparison exist, the drawing and a ruling that it is wanted do not (the owner's look first; the plan's §11.4) — low.
- [ ] **Two tests fail played alone at `--speed=normal`, before the node-as-cell plan too** — `macroSpreadsheetResizeViewport` (a title-bar drag lands its window at 8@8, not 20@10) and `macroInspectorFindsByName` (past the single runner's two-minute bound); green at the suite's speed — a watching browser's default, medium.
```

Added after the close, from what the plan and its run had left in prose:

```
- [ ] ⛔ **The wait between typing a node's formula and seeing its value** — the output box keeps the old value until a click elsewhere or Escape; the owner's look at the built thing, which decides the mark on the formula box too (the plan's §6.2).
- [ ] **Only the gauntlet holds a private `_apply…`/`_commit…` name outside `Widget` to its family** — a wrong one passes the build and the presuite and costs a whole gauntlet (two arcs met it); the names are in the source, so a build gate could read them (the plan's §5.9) — tooling, medium.
```

Noted, not queued (a limit by design, a record left as written, or one nobody reaches through the product):

- The two experimental nodes, `RegexSubstitutionPatchNodeWdgt` and `DiffingPatchNodeWdgt`, compute by their own code
  (item 5, §6.1).
- `docs/plans/dataflow-engine-implementation-plan.md` names `FormulaCompiler` and `SheetError`: stamp it if it is ever
  archived (item 6).
- A node's formula typed as a function shows the function's own text, and a slider it drives reads `NaN`; no badge is
  built for it (§6.3 item 10). No compatibility is owed to the old form.
- This plan's `check-new-references.js` counts a Finder `.DS_Store` as an unlisted file, so it can fail in a tree a
  person has browsed and never in a fresh clone ("As built"). A plan that copies the program skips that name, as the
  build's readers of the tests repository do (`LEFTOVER_FILES`, `buildSystem/lib/tests-repo-code.js`).

---

## 12. References

- `docs/plans/unification-survey-plan.md` §12: the item this plan carries out.
- `docs/plans/notebook/notebook-design-proposal.md`: the notebook, whose D3 this plan settles and
  whose code cell would be a third holder of a `Formula`.
- `docs/specs/dataflow-engine-spec.md`: the engine's design (§6 time sources, §8 connections, §9 the
  sheet, §9.6 errors as values). `src/dataflow/CLAUDE.md`: the engine in one page.
  `src/spreadsheet/CLAUDE.md`: the sheet.
- `docs/archive/copied-circuit-edges/copied-circuit-edges-plan.md`: the join walk this plan extends,
  and the form of this document.
- `docs/archive/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`: `Wiring`, the wire
  verbs the tests' fixtures use (`wirePinTo`).
- `docs/architecture/lint-and-static-checks.md` §3b: how a gate finding is answered by its class
  (a convention takes its marker with a reason; a budget is raised with a dated reason).
- `docs/architecture/serialization-duplication-reference.md`: `@serializationTransients`,
  `@copyTransients`, `keptByReferenceOnDeepCopy`.
- `docs/architecture/immutable-value-classes.md`: the policy `Formula` and `FormulaError` follow.
- `docs/plans/wire-vocabulary-extensions-plan.md`: owner-gated; what §11.2 waits on.
- `Fizzygum-tests/CLAUDE.md`: the runners, the axes, the follower proof, the plant rail.
- Memory: `node-as-cell-arc.md` (this arc), `copied-circuit-edges-arc.md`,
  `wires-for-any-value-widget-arc.md`, `notebook-proposal.md`.

---

## Appendix A. What stands beside this plan, how it was proven, the plants

### A.1 What stands beside it

```
docs/plans/node-as-cell/
  node-as-cell-plan.md                   this file
  patches/
    u1-fizzygum.patch  u1-tests.patch    U1 (no picture is in a patch: step 4 captures)
    u2-fizzygum.patch  u2-tests.patch    U2
    u3-fizzygum.patch                    U3
  messages/
    u1-tests.txt  u1-fizzygum.txt        each unit's commit messages (append your attribution lines)
    u2-tests.txt  u2-fizzygum.txt
    u3-fizzygum.txt
  prototype/
    capture-both.sh  capture-one.sh      step 4
    check-new-references.js              step 5 (reads results/references.json)
    make-references.js                   how references.json was made (for the record)
    axis-matrix.js                       step 7
    plant-check.js  plant-table.json     step 9
    plants/                              23 plants, one fault each (A.3)
    probes/
      lib.js                             boots a page of a build; read its header first
      node-today.js                      §5.2
      node-as-built.js                   §5.4
      mid-typing-copy.js                 §5.4, §3.2
      sheet-orphan-edges.js              §11.1
      join-cost.js                       §5.7
      function-style.js                  §6.3 item 10
      node-as-cell-stand-in.js           the run-time stand-in the owner's pictures were made from,
      pictures.js                        before any source was written (it patches a running page;
                                         the method names in it are its own, not the patches')
    review/                              the before and after pictures the owner ruled from
    results/
      u1-pictures.txt  u2-pictures.txt   the tests each unit captures
      u1-axis-tests.txt  u2-axis-tests.txt
      u2-new-tests.txt
      references.json                    every reference of those tests, by unit
      known-before.txt                   two plays that fail before this plan too
      new-tests-before-u2.txt            the three tests failing on U1's tree
      node-today.json  node-as-built.json  node-as-cell.json (the stand-in's readings)
      sheet-orphan-edges.txt  join-cost.txt  function-style.json
      rehearsal/                         every quoted line of §5.9, as the rehearsal printed it
```

### A.2 How it was proven

1. **Before any source**: a stand-in that patches a running page of today's build
   (`node-as-cell-stand-in.js`) made the node behave as proposed, for before and after pictures; the
   owner ruled the six choices from them (§6.1).
2. **The proving clone**: both repositories cloned at the base into a scratch `Fizzygum-all/`, with
   its own `Fizzygum-builds/`, and symlinks to the real `node_modules`, `font-assets` and
   `vendor/swcanvas` (each excluded in `.git/info/exclude`). Every `fg` there ran as
   `FG_TEST_RAILS=1 FG_TMP=<its own tmp> <clone>/Fizzygum/fg …`, so nothing of the real workspace was
   built, run or written. U1 was built up and committed there, then U2, then U3.
3. **A second clone at U1's commit**, to see the three new tests FAIL without U2.
4. **The patches** are `git diff` between those commits, pictures left out.
5. **The rehearsal** (§5.9): fresh clones at the base again, and this plan's §7 followed step by step
   from the patches and lists as shipped, ending on a gauntlet. Its first gauntlet failed on one name;
   the name was changed on the proving clone, U2's patches cut again, and U2, U3 and the gauntlet run
   again on the rehearsal's clones from its U1 commits.

### A.3 The plants

Each is a file of `prototype/plants/`, riding a runner's `--prelude=`: it waits for the world, patches
one method or table of the running page, and prints `PLANT installed: <its file>`.
`plant-table.json` pairs each with the test that must then fail and the words of the failing claim;
`plant-check.js` requires the plant applied, the run failed, and that claim among the failures.
`--unit=u1` plays U1's rows (on U1's tree, where the node's tests do not exist yet); `--unit=u2`
plays all.

| The plant | The fault it puts in | Seen failing by (the unit whose rows hold it): the words of the failing claim |
|---|---|---|
| `u1-a-commit-cuts-every-edge-into-its-node` | a holder's commit drops every edge into its node, a wire's too: removeReferenceEdgesInto spares nothing | ACalculatingNodeComputesAsACellDoes (u2): "the dial moved to 40" |
| `u1-a-commit-keeps-the-old-formulas-edges` | a holder's commit drops no edge of the formula it held: removeReferenceEdgesInto does nothing | SpreadsheetSecondsCell (u1): "seconds source has 1 subscriber after A1 cleared"<br>ANodeTicksWhileItsFormulaNamesTime (u2): "seconds committed over frame" |
| `u1-a-formula-binds-no-helper` | a formula binds no helper name: mix is an unknown name in it | SpreadsheetColorCell (u1): "SystemTest_macroSpreadsheetColorCell_image_1"<br>ACalculatingNodeComputesAsACellDoes (u2): "a helper every formula can call" |
| `u1-a-formula-binds-no-time-name` | seconds and frame are no names of a formula: the table of time names is empty | SpreadsheetSecondsCell (u1): "A1 (seconds > 1e9) is true"<br>ANodeTicksWhileItsFormulaNamesTime (u2): "frame committed" |
| `u1-a-formula-computes-on-an-error-value` | a formula runs even when a name it reads is worth an error: no error is handed on before it runs | SpreadsheetErrorPropagation (u1): "SystemTest_macroSpreadsheetErrorPropagation_image_1" |
| `u1-a-text-that-does-not-compile-makes-a-formula` | a text that does not compile makes a formula all the same, one that answers nothing: no #SYNTAX error is made | AJavaScriptParseErrorIsToldBesideTheHand (u1): "a formula the engine refuses is a syntax error"<br>scriptSheetEntryAndReaders (u1): "a syntax error is its kind"<br>ACalculatingNodeComputesAsACellDoes (u2): "a text that does not compile" |
| `u2-a-copy-shares-its-originals-formula` | a copy of a node carries its original's formula: the formula is no copy transient | ANodeTicksWhileItsFormulaNamesTime (u2): "a copy not yet added" |
| `u2-a-formula-saying-nothing-empties-the-output` | a formula that says nothing empties the node's output, so what the node drives loses its last value | ACalculatingNodeComputesAsACellDoes (u2): "comments alone" |
| `u2-a-formulas-error-is-delivered` | a node's output takes its formula's error: the #SYNTAX error is delivered to what the node drives | ACalculatingNodeComputesAsACellDoes (u2): "a text that does not compile" |
| `u2-a-joining-node-declares-only-its-wires` | a node that joins the world declares its wires' edges and none of its formula's | ANodeTicksWhileItsFormulaNamesTime (u2): "the copy added"<br>ANodeTicksWhileItsFormulaNamesTime (u2): "the window's file opened" |
| `u2-a-joining-widget-declares-nothing` | a widget that joins the world declares no edge: the question the add asks of each widget of a joining subtree answers nothing | ACopiedCircuitWorksPastItsFirstWidget (u2): "the copy holds sixteen wires of its own"<br>ALoadedCircuitWorksPastItsFirstWidget (u2): "it holds sixteen wires of its own" |
| `u2-a-node-commits-at-every-keystroke` | a node commits the text of its box at each change, the caret in the box or not | ANodesFormulaTakesEffectAsItsEditEnds (u2): "typed over, the caret still in the box" |
| `u2-a-node-compiles-at-every-recompute` | a node compiles the text of its box each time it computes, as before the plan: no formula is held | ACalculatingNodeComputesAsACellDoes (u2): "by the very formula the node held"<br>ANodesFormulaTakesEffectAsItsEditEnds (u2): "computed by the formula committed last" |
| `u2-a-node-is-not-told-of-its-boxs-text` | a node does not register with the text of its formula box, so no change of it reaches the node | ANodesFormulaTakesEffectAsItsEditEnds (u2): "a program sets the box" |
| `u2-a-node-knows-no-input-name` | a node's formula reads no input: in1 to in4 are no names of it | ACalculatingNodeComputesAsACellDoes (u2): "an expression computes as its edit ends" |
| `u2-a-nodes-commit-declares-no-time-edge` | a node's commit drops the edges of the formula it held and declares none of the new one's | ANodeTicksWhileItsFormulaNamesTime (u2): "frame committed" |
| `u2-a-save-carries-the-nodes-formula` | a save of a node carries its formula: the formula is no serialization transient | ANodeTicksWhileItsFormulaNamesTime (u2): "the function-valued property .compiledFn has no editable source" |
| `u2-a-text-that-does-not-compile-shows-no-badge` | a formula whose text does not compile answers nothing when asked its value, not its #SYNTAX error (a cell reads the error at its commit; only a node asks) | ACalculatingNodeComputesAsACellDoes (u2): "a text that does not compile" |
| `u2-a-thrown-formula-shows-nothing` | a node whose formula throws shows no #ERR: it does not turn the throw into its own answer | ACalculatingNodeComputesAsACellDoes (u2): "a formula that throws as it runs" |
| `u2-an-edits-end-always-compiles` | a node compiles again at each notice of its box, the text the same or not | ANodesFormulaTakesEffectAsItsEditEnds (u2): "an edit opened and ended with nothing typed" |
| `u2-an-orphan-nodes-commit-declares-its-edges` | a node's commit declares its formula's edges wherever the node is, in the world or not | ANodeTicksWhileItsFormulaNamesTime (u2): "a formula set on the copy before it is added" |
| `u2-at-in-a-nodes-formula-is-the-world` | @ in a node's formula is the world, as before the plan, not the node | ACalculatingNodeComputesAsACellDoes (u2): "@ is the node" |
| `u2-the-end-of-an-edit-tells-nobody` | a text whose edit ends tells nobody: noteEditEnded does not ask whether its content was modified | ANodesFormulaTakesEffectAsItsEditEnds (u2): "a click elsewhere ends the edit"<br>ANodesFormulaTakesEffectAsItsEditEnds (u2): "Escape ends the edit"<br>ANodesFormulaTakesEffectAsItsEditEnds (u2): "the window dragged while the person typed" |

Three things the table shows that are worth knowing before changing this code:

- **A cell never asks a formula that did not compile for its value** (it reads `formula.error` at its
  commit and holds no formula), so the plant on `valueFor`'s error answer is held by the node's test
  alone, and the plant that makes a broken text compile to nothing is the one a sheet test holds.
- **The plant that cuts every edge into a committing node** passes every sheet test (a cell has only
  plain records into it): the node's test holds it, by a wire that must survive a commit.
- **Compiled once** is held twice: by identity (`formulaInForce()` answers the same object across a
  recompute) and by behaviour (a node that compiled at each recompute would compute with a half-typed
  text: C.2's claim 3).

---

## Appendix B. What each patch changes, file by file

`git apply` is the authority; this is for step 2's reading, and for a hunk that will not apply.

### B.1 `u1-fizzygum.patch` (29 files) and `u1-tests.patch` (18 files)

Fizzygum, the change:

- `src/dataflow/Formula.coffee` (new): §3.1.
- `src/dataflow/FormulaError.coffee` (new): `SheetError`, renamed; its body is the old class's, its
  comment says whose it is now. `src/spreadsheet/SheetError.coffee` (deleted).
- `src/dataflow/FormulaHelpers.coffee` (moved from `src/spreadsheet/`; the patch shows a moved file
  as one deleted and one new): the class as it was, its comment naming `Formula`.
- `src/spreadsheet/FormulaCompiler.coffee` (deleted).
- `src/spreadsheet/SheetCellRecord.coffee`: the fields `compiledFn` and `boundNames` become
  `formula` (in both transient lists); `commitSource` (new, §3.1); `dataflowRecompute` asks the
  formula; `_resolveBoundName` goes (the formula resolves its own names; the cell hands it
  `exportedValueAt`); `dataflowNoteError` answers a `FormulaError`.
- `src/spreadsheet/SimpleSpreadsheetWdgt.coffee`, `CellWdgt.coffee`,
  `src/examples/sheet/SampleSheetApp.coffee`: each `FormulaCompiler.commit cell, source` is
  `cell.commitSource source` (six sites); `SheetError` is `FormulaError`; comments follow.
  `src/spreadsheet/SheetModel.coffee`: three comments.
- `src/dataflow/DataflowEngine.coffee`: `removeReferenceEdgesInto` (new, public);
  `removeEdgesInto` → `_removeEdgesInto`; comments.
- `src/dataflow/DataflowSource.coffee`, `FrameSource.coffee`, `SecondsSource.coffee`: comments (who
  subscribes to a time source: a formula's holder).

Fizzygum, names in comments and docs (one or two lines each): `src/Refusal.coffee`,
`src/basic-widgets/SliderWdgt.coffee`, `src/boot/globalFunctions.coffee`,
`src/duplication/Duplicator.coffee`, `buildSystem/parts.json` (the spreadsheet part's description),
`NOMENCLATURE.md`, `docs/architecture/build-and-packaging.md`,
`constructor-and-parameter-conventions.md`, `immutable-value-classes.md`,
`serialization-duplication-reference.md`, `words.md`, `docs/specs/dataflow-engine-spec.md`; and
`src/dataflow/CLAUDE.md` (the "Formulas" section, new) and `src/spreadsheet/CLAUDE.md` (the compiler's
section rewritten around `commitSource`).

Tests:

- `scripts/serialization-roundtrip-headless.js`: three fixtures commit a cell's text by
  `commitSource`; two comments.
- Five tests commit a cell's text by call (`SpreadsheetEditCancel`, `…LoopRejected`, `…RefsRecalc`,
  `…ResizeViewport`, `…ScrollWheel`): `record.commitSource source`.
- `SystemTest_scriptSheetEntryAndReaders`: a claim reads `instanceof FormulaError`; its class tag.
- `SystemTest_macroInspectorFindsByName`: finds by the word `Simple` (§5.3).
- `SystemTest_macroSpreadsheetLiteralEntry`: a comment in its macro.
- Metadata words alone: `SpreadsheetDropWidgetIntoCell`, `…ErrorPropagation`, `…SecondsCell`.

### B.2 `u2-fizzygum.patch` (17 files) and `u2-tests.patch` (7 files)

Fizzygum, the change:

- `src/authoring/CalculatingPatchNodeWdgt.coffee`: §3.2, whole.
- `src/basic-widgets/TextWdgt.coffee`: `noteEditEnded` gains
  `@checkIfTextContentWasModifiedFromTextAtStart()`, with its comment.
- `src/basic-widgets/Widget.coffee`: `_declareDataflowEdges` (new); the walk of `_addNoSettle` calls
  it; one comment near `evaluateString` no longer says a patch node evaluates its formula there.
- `src/examples/degrees-converter/DegreesConverterApp.coffee`: the two formulas (§3.2).
- `buildSystem/check-layering.js`: `CONNECTOR_CALLER_ALLOWLIST` holds `recalculateOutput` and
  `dataflowNoteError`, with the hand-list marker.
  `buildSystem/check-complexity-ratchets.js`: `Widget`'s method ceiling 423, its reason.

Fizzygum, comments and docs: `src/dataflow/Formula.coffee`, `FormulaError.coffee`,
`DataflowEngine.coffee`, `SecondsSource.coffee`, `src/basic-widgets/Wiring.coffee` (each now names
the node as a holder, or the join's question); `src/dataflow/CLAUDE.md` ("Formulas": the node's
commit rule and its join; "Connections client": what a patch node's `updateTarget` leaves to the
join); `docs/specs/dataflow-engine-spec.md`, `docs/architecture/layering-naming-convention.md`,
`lint-and-static-checks.md`, `serialization-duplication-reference.md` (the node's transient),
`words.md` ("commit" in prose: a node's formula too, its private method named for what it does).

Tests: the three new tests, two files each (Appendix C); `scripts/serialization-roundtrip-headless.js`
(the node fixture's formula is an expression; the saved node carries no `_formula`).

### B.3 `u3-fizzygum.patch` (3 files)

`docs/BACKLOG.md`, `docs/plans/unification-survey-plan.md`,
`docs/plans/notebook/notebook-design-proposal.md`: §7.3 step 1.

---

## Appendix C. The tests

Three new tests, all in U2 (U1 changes no behaviour: the suite as it stands is its test). Each builds
its fixture by code and drives it with real input where a person's act is the subject (typing, a
click elsewhere, Escape, a drag), and by a public call where it is not. Each destroys what it builds;
the followers of §7 prove it. The files in `patches/u2-tests.patch` are the authority; this is what
each claims, in order, with the value it must read.

The fixture the first two share: a **dial** (a `SliderWdgt`, 220×24, at 90,150), wired to `in1` of a
**node** (a `CalculatingPatchNodeWdgt` in a window at 380,60), whose output is wired to a **note** (a
`TextWdgt` saying `?`, at 790,140). `saying()` reads three things, joined by ` | `: the node's output
box, its output (what its wires deliver), the note.

### C.1 `SystemTest_macroACalculatingNodeComputesAsACellDoes` (U2; 13 claims, 2 pictures)

| # | The claim (its words begin) | Must read |
|---|---|---|
| 1 | a new node's formula box holds its hint | `# formula here e.g.` / `# in1 * 2` |
| 2 | the premise: the dial stands at 29 | `29\|29` |
| 3 | a new node, its input moved: an empty output box, no output, the note as it was | ` \| undefined \| ?` |
| 4 | the formula box holds the two lines typed | `# twice the dial` / `in1 * 2` |
| 5 | an expression computes as its edit ends | `58 \| 58 \| 58` |
| 6 | the dial moved to 40: 80, by the very formula the node held | `true\|true\|80 \| 80 \| 80` |
| | **image_1** | the dial a little left of centre; the node's window, its formula box holding the two lines, its output box `80`; the note `80` |
| 7 | a text that does not compile: #SYNTAX in the output box | `#SYNTAX \| 80 \| 80` |
| 8 | the dial dragged to 84 under the broken formula: nothing moves but the dial | `84\|#SYNTAX \| 80 \| 80` |
| | **image_2** | the dial far right; the formula box `in1 *`; the output box `#SYNTAX`; the note still `80` |
| 9 | a formula that throws as it runs: #ERR | `#ERR \| 80 \| 80` |
| 10 | mended: the dial's 84 and one | `85 \| 85 \| 85` |
| 11 | three lines, two of them names of the formula's own, and a helper every formula can call (mix) | `rgb(100,50,25)` three times |
| 12 | @ is the node: its first input read both ways | `168 \| 168 \| 168` |
| 13 | comments alone: an empty output box, the output and the note as they were | ` \| 168 \| 168` |

On the build before U2 (§5.5): claims 1 and 3 to 13 fail (the hint is the function form; an expression
is not a function, so nothing computes).

### C.2 `SystemTest_macroANodesFormulaTakesEffectAsItsEditEnds` (U2; 11 claims, 1 picture)

Starts from `in1 * 2` committed and the dial at 50. `typing` is `world.caret?.target is` the node's
formula box.

| # | The claim (its words begin) | Must read |
|---|---|---|
| 1 | the premise: the dial stands at 50 and the node says twice that | `false\|100 \| 100 \| 100` |
| 2 | typed over, the caret still in the box: the box holds the new text, the node says what it said | `true\|in1 + 1000\|100 \| 100 \| 100` |
| 3 | the dial moved to 30 while the person types: computed by the formula committed last | `true\|60 \| 60 \| 60` |
| | **image_1** | the caret in the formula box after `in1 + 1000`; the output box `60`; the note `60` |
| 4 | a click elsewhere ends the edit: the typed formula in force, though no input moved | `false\|1030 \| 1030 \| 1030` |
| 5 | typed over again, before Escape: the node says what it said | `true\|1030 \| 1030 \| 1030` |
| 6 | Escape ends the edit: the typed text stands and is in force | `false\|in1 + 1\|31 \| 31 \| 31` |
| 7 | the window dragged while the person typed: the edit ended, the typed formula in force | `false\|29 \| 29 \| 29` |
| 8 | an edit opened and ended with nothing typed: the node holds the very formula it held | `true\|false\|true\|29 \| 29 \| 29` |
| 9 | a program sets the box's text, nobody typing: in force at once | `90 \| 90 \| 90` |
| 10 | a text wired into the formula box: its words are the formula, in force as the wire offers them | `in1 * 4\|120 \| 120 \| 120` |
| 11 | the wired text changes: the new formula in force in the same cycle | `in1 * 5\|150 \| 150 \| 150` |

In claim 3 the dial is moved by call, not by a drag: a press on another widget would end the edit,
which is claim 4's subject.

### C.3 `SystemTest_macroANodeTicksWhileItsFormulaNamesTime` (U2; 13 claims, 1 picture)

A node alone in a window. `drivenBy node` reads `hasEdge` from the frame source and from the seconds
source; `sources()` reads each source's subscriber count and whether it is in the world's stepping
set.

| # | The claim (its words begin) | Must read |
|---|---|---|
| 1 | a new node names no time | `false,false \| 0,false,0,false` |
| 2 | frame committed: the frame source drives the node and ticks, the seconds source does not | `true,false \| 1,true,0,false` |
| 3 | the node's output is the frame count, a number that moves on with no input moved | `number\|true` |
| 4 | seconds committed over frame: only the seconds source drives the node and ticks | `false,true \| 0,false,1,true` |
| 5 | the comparison is true | `true \| true` |
| 6 | frame >= 0 committed: the frame source alone, one subscriber | `true,false \| 1,true,0,false` |
| 7 | a copy not yet added: no source drives it, the sources count as before, and its formula is its own | `false,false \| 1,true,0,false \| true \| frame >= 0` |
| 8 | a formula set on the copy before it is added: the copy holds it, and still no source drives it | `false,false \| 1,true,0,false \| frame > 0` |
| 9 | the copy added: the frame source drives it too, two subscribers | `true,false \| 2,true,0,false` |
| 10 | the window's file opened: the frame source drives the loaded node, three subscribers | `true,false \| 3,true,0,false` |
| 11 | the copy and the loaded node, each given the bare frame: both move on | `true\|true` |
| | **image_1** | three node windows side by side, each formula box `frame >= 0`, each output box `true` |
| 12 | the copy and the loaded node destroyed: one subscriber left | `true,false \| 1,true,0,false` |
| 13 | a formula naming no time committed: no source drives the node, neither ticks | `false,false \| 0,false,0,false \| 2` |

(After claim 11 the copy and the loaded node are given `frame >= 0` again, so the picture is taken with
it in all three: a formula of time whose value does not move, the same picture at every frame.)


---

## Appendix D. Start prompt for the executing session

Paste this into a NEW session (Opus is enough: the design is settled, every edit is a patch, every
check has its expected line).

```
Execute, cold, the plan at
/Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/node-as-cell/node-as-cell-plan.md
(a calculating node is a cell outside a sheet: one Formula, compiled once, for a sheet's cell and a
patch node). Use the execute-plan-tier skill. The plan is complete and self-contained: its §0.5 is the
protocol, its §7 the steps, its patches/, messages/ and prototype/ folders hold every edit, commit
message and check.

Do, in order:
1. Read what §0.5 step 1 lists. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status` and check it
   against §0.5 step 2 (Fizzygum 32edc833, Fizzygum-tests 2a9525dc18, 698 tests, the build fresh).
2. Commit the plan's folder alone (§0.5 step 3).
3. U1, then U2, by the eleven-step loop of §7, each closing on a green presuite and a green suite by
   finger (U2 also on the tier-naming gate's self-test, §7.2), committed tests repository first with
   the plan's message files.
4. U3 (§7.3): the ledger patch, doc-narration, `fg homepage`, the two probes, ONE `fg gauntlet`, then
   the close (archive the plan, stamp it, the INDEX line, the memory note, one commit).

You are granted: applying the plan's patches, building, capturing the pictures of the tests each
unit's list names, running every check the plan names, and committing in both repositories with the
plan's messages. You are NOT granted: a push; a capture of any picture the plan does not list; a
change to a gate, ceiling, baseline or allowlist beyond the three the plan's own patches carry; an
edit of a patch's design. Where the tree, a gate or a number differs from what the plan says, stop
and report with the log; do not work around it. Long operations run once, in the background, their
output to a log; wait for the harness's notice, do not poll.

Report at the end: the commits of both repositories, the gauntlet's verdict line, everything that
differed from the plan, and what its §11 files. Never push.
```
