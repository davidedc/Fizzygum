# CLAUDE.md — src/spreadsheet/

The **spreadsheet app** — the dataflow engine's first client (cells wired by named references
in CoffeeScript formulas). Normative design:
**[`../../docs/specs/dataflow-engine-spec.md`](../../docs/specs/dataflow-engine-spec.md)** §9;
build order + phase ledger:
**[`../../docs/plans/dataflow-engine-implementation-plan.md`](../../docs/plans/dataflow-engine-implementation-plan.md)**.
The dataflow engine itself is in [`../dataflow/`](../dataflow/CLAUDE.md).

## Packaging: this directory is a LAZY PART, with its desktop door inside it

This directory is the `spreadsheet` part (`buildSystem/parts.json`), marked `"eager": false` and
`requires: ["app-kit", "authoring"]` (its launcher extends `WindowedApp`; its window docks a
`SheetToolbarWdgt`, which lives in `authoring` with the text tools it extends): on `index.html` its
classes are not in the page — and, on a precompiled tree, not in `js/pre-compiled.js` — until
something asks for them. Production ships it that way; the `lean` appliance profile does not ship it
at all.

It has TWO doors, each naming this ONE part in its `requiredParts`, which the inherited `launch`
awaits (the inline already-loaded path is a correctness requirement, not an optimisation — the suite
runs eager-everything and measures cycles):
- **`SpreadsheetApp`** ("Sheets Maker", on the desktop) lives HERE, beside the grid it opens: a
  desktop icon is built at boot from core art and the class NAME (AppLauncherWdgt's lazy mode), so the
  door costs nothing until clicked, and the click fetches door and grid as one part — the way the
  Makers live inside `authoring`.
- **`SampleSheetApp`** (the Examples folder's "Party budget") lives in the sibling
  [`../examples/sheet/`](../examples/sheet/), alone in its one-class `example-sheet` part: a FOLDER IS
  A DOOR — opening the folder fetches its five doors and nothing else.
⚠ An `if SimpleSpreadsheetWdgt?` guard would be WRONG anywhere here — for a lazy part that reads "not
fetched yet" and swallows the click. The dataflow engine this app is built on is NOT lazy and NOT a
part: `src/dataflow/` is core. Reference: `docs/architecture/build-and-packaging.md` §2.

## What's here (grows per phase)
- `SimpleSpreadsheetWdgt.coffee` — the naked grid: the model owner / formula scope / keyboard
  receiver / editor focus for every click in it (`focusesAsAWhole`) / geometry authority (Phases
  2a/2b/8 + follow-ons F5/F1/F6, and the UX arc `docs/archive/spreadsheet-ux-plan.md`). It is a PAGE in
  its window (`wantsWindowPageGutter`: the room and the page services) and paints only the edit-mode
  tone under its cells while its window is edited, and its PAGE EDGE off a window, over its children
  (`SheetAppearance`) — every other visible thing is a child widget (see `SheetFormulaBarWdgt` /
  `SheetCellsPanelWdgt` / `SheetHeaderCellWdgt` / `CellWdgt` below) — and it CLIPS at its bounds (a
  `ScrollIndicatorHostWdgt`, so a `ClippingWdgt`, cropping partial-edge headers; the panel crops partial
  cells). It materialises the widget chrome
  (`_buildChromeNoSettle` — sized with the sheet, headers built/trimmed to the visible
  counts) + the VIEWPORT of cells over the 26×100 LOGICAL sheet — the viewport DERIVES from
  the sheet's extent (F6: default 5×10, partial edge cells at a non-quantized granted size;
  the `_reLayout` arrange re-derives chrome + viewport on every resize)
  (`_reconcileViewportNoSettle` — F1 scroll: sheet-owned `viewOriginCol/Row`, wheel +
  keyboard scroll-follow, two scroll pins and two scroll indicators, the viewport invariant below), reconciles each cell's value into its
  widget (`_reconcileCellNoSettle`), owns the single-cell selection (SHEET-space; cells render
  their own ring off the PUBLIC `isSelectedAddress`) and the EDIT STATE (standard-caret
  editing — the editor WIDGET lives on the editing cell and the standard `CaretWdgt` does the
  text work; the sheet starts edits from its keys/gestures, receives commit/cancel through
  `acceptCellEdit`/`cancelCellEdit`, and an edit COMMITS before any scroll), houses the
  shared edge-stroke helper `paintGridEdges` (the edge-ownership colours + the crossing rule),
  owns `@model` and is the formula SCOPE (`@` inside a formula is this widget).
- `SpreadsheetWdgt.coffee` — the FRAMED citizen (Frame-model §5.B, owner decision D2): one of the
  Makers' documents (`MakerDocumentWdgt`, in `authoring`, which owns the window title, the
  save-or-destroy close and the teardown-guarded payload reset every such document shares), and a
  thin one over the naked grid: its payload, `colloquialName` ("Sheets Maker", its title), its
  toolbar (`_toolbarClasses` → `[SheetToolbarWdgt]`, docked on top), and whether the user has put
  anything in it (`hasStartingContentBeenChangedByUser`: some cell holds an entry or a format,
  `SheetModel.isBlank`), nothing else. Closed with something in it, a sheet offers to be saved as a
  desktop icon; closed blank, it is destroyed. `SpreadsheetApp` and `SampleSheetApp` open this one
  (the sample sets its close policy to `'close'`, so it never offers).
- `SpreadsheetApp.coffee` — the "Sheets Maker" desktop opener (see Packaging); opens a sheet at
  its `defaultExtent` (the formula bar over a 5 × 10 grid at 100%).
- `SheetFormulaBarWdgt.coffee` + `SheetFormulaBarAppearance.coffee` — the FORMULA BAR, a frozen
  row across the sheet's top, above the column headers: the selected cell's address, its source in
  a text field (where a cell can also be edited, the cell following as it is typed), an error's
  message, and the zoom button opening the zoom levels. CHROME at the size a finger needs
  (`Theme.spreadsheetFormulaBarHeight`, 44) and never zoomed. Built, placed and synced by the sheet
  (`syncNoSettle`), and ADOPTED on restore and duplicate like the cells (re-attached, kept by the
  re-index sweep): rebuilding it there would build its zoom button, which settles, inside the
  `_reactToBeingCopied` / `_afterDeserialization` notifications (the notification-settle gate).
- `SheetAppearance.coffee` — the sheet's paint of its own: under its cells, the theme's
  `contentEditingFill` while its window shows its extent (`Widget.showsExtentInWindow`: the room kept,
  the window edited), else nothing; and, off a window, the page edge, 1 px of `stretchablePageEdge` on all
  four sides, painted after the children (`ClippingWdgt`'s `paintStroke` call). In its window's room it
  draws no edge in either mode (`Widget.standsInWindowPageGutter`): a scrolling content draws no line round
  itself in its window. It answers whether the outline is stroked (`outlineIsStroked`, read live), so the
  sheet's thin scroll indicators stand clear of the line where there is one and 1 px in where there is none.
- `SheetCellStyle.coffee` — what the editing tools act on while the sheet is the editor focus: the
  selected cell's STYLE, answering the StringWdgt style protocol the text tools duck-type (`isBold`,
  `setBold`, …) plus the sheet tools' (`pickFillColor`, `setDecimals` and the field `decimalsShown` the
  decimals tools step from, their verb — none on a cell showing no number, where they show dimmed —
  `enterSource`). A plain class made fresh per ask; it holds nothing — every
  write goes to the record's format through `SimpleSpreadsheetWdgt.setCellStyle`, the program's call too.
- `SheetCellsPanelWdgt.coffee` (F5) — the TRANSPARENT `PanelWdgt` subclass spanning the data
  region and hosting the `CellWdgt`s (owner direction: cells attach into a container
  subclass). Undefined appearance (the sheet never painted a data background — the backdrop shows
  through, as always); clicks escalate through it to the sheet; drops/lock-menu/editing
  amenities neutralised; its inherited bounds-clipping is LOAD-BEARING since F6 (it crops the
  PARTIAL edge cells a non-cell-quantized window size leaves at the right/bottom; pre-F6 it
  was only a standing guard — F1's cell-quantized reconcile kept every visible cell tiling it
  exactly). Paints no residual border (the old outermost right/bottom strokes were clipped
  invisible — F5 receipt C).
- `SheetHeaderCellWdgt.coffee` (F5) — one widget per HEADER cell (kind column/row/corner + its
  index; 16 on a fresh sheet, direct sheet children, OUTSIDE the panel so a future scroll clip never
  touches the frozen headers). Paints (via its `SheetHeaderCellAppearance` — the header's
  fill/edge painter and the edge-kind predicates) its fill (`Theme.spreadsheetHeaderFill`) and its own
  top+left edges (none along the sheet's outer top and left boundary); its
  letter/number label is a passive `StringWdgt` CHILD ("scalar text is a StringWdgt child,
  period" — owner direction 2026-07-24), kept in sync + relabelled in place on scroll by
  `_syncLabelNoSettle` from the sheet's chrome ensure, box-inset (+4, +2) so the glyphs sit
  at the exact pre-conversion offsets. DERIVED chrome: destroyed + rebuilt from the
  geometry constants on restore, never adopted. Clicks escalate to the sheet; column/row
  SELECTION semantics are a deliberate later arc.
- `SheetModel.coffee` (2b) — the sparse data model: a Map keyed `"A1"` of `SheetCellRecord`s +
  the address algebra (`colToLetters`/`lettersToCol`, `addressFor`/`colRowFor`, `cellAt`/
  `getOrCreateCellAt`/`valueAt`). A plain class (not a Widget); back-ref `@sheetWidget`.
- `SheetCellRecord.coffee` (2b) — one cell AND the dataflow node the engine holds by identity.
  Persistent `{@sheet, @address, @source, @widgetEntry}`; derived `{@compiledFn, @boundNames,
  @value, @errorFlag}` in `@serializationTransients` and `@copyTransients` (left out of a save
  and of a copy, rebuilt on load/duplicate by recommitting). Node protocol: `dataflowRecompute` (entry-first — F4 below — else run the
  formula, cache `@value`) / `dataflowValue` (what refs pull).
- `FormulaCompiler.coffee` (2b) — stateless (class methods): `commit(cell, source)` scans the
  source (comments/strings stripped) for the identifiers to bind — cell refs (`A1`), helper
  names, and the time bindings `seconds`/`frame` (5, `@TIME_SOURCES` — binding → its source, the one table the scan, the edges and `SheetCellRecord`'s resolver read) — builds the
  `"(names) ->\n  <source>"` wrapper and compiles it ONCE via `compileFGCode` (bare) to
  `@compiledFn`; a compile failure yields a `#SYNTAX` `SheetError`. `commit` also declares the
  reactive edges: cell refs (with a cycle check) and time-source edges (`seconds`/`frame` → the
  world time singletons, no cycle check).
- `SheetError.coffee` (2b) — a failed computation IS the cell's value (`#SYNTAX`, `#ERR`,
  `#LOOP`). `{@kind, @message}`, `toString -> "#" + @kind`.
- `FormulaHelpers.coffee` (3) — the optional free-function veneer (`mix A1, B1`) over the value
  classes' method algebra (spec §9.5). Static methods only; each own-property name is a bindable
  helper (the compiler's scan + `SheetCellRecord._resolveBoundName` already resolve it).
- `CellWdgt.coffee` (4/8/F5) — one VISIBLE cell, as a real widget, rendering ALL of its cell's
  view state: its own top+left GRID EDGES (always — the F5 edge-ownership convention, via the
  sheet's `paintGridEdges`; the cell's own pixels — edges + ring — are painted by its
  `CellAppearance`), its own SELECTION RING when it is the selected cell (F2 — the
  inside form, off the sheet's public `isSelectedAddress`), its OVERLAY EDITOR while being
  edited (`_mountEditorNoSettle`/`_teardownEditorNoSettle` hold an EDITABLE `StringWdgt` as
  `@_editorWdgt`, a transient child the standard caret types into; the cell's
  `accept`/`cancel` handlers receive the caret's escalations and forward to the sheet, its
  `doubleActivated` starts an edit at the clicked slot, and `nextTab`/`previousTab` swallow
  Tab so an edit never hops to another entry field), and whichever value form the cell holds
  (spec §9.4 classify → present): a
  hosted value-widget (branch 1, a `new SliderWdgt`), a hosted presenter (branch 2, a Color →
  a swatch), or its scalar text as a passive `StringWdgt` CHILD (branch 3,
  `showScalarNoSettle` — the editor's exact configuration, box-inset (+4, +2) to the exact
  pre-conversion text position; destroyed while hosting, hidden while editing; "scalar text
  is a StringWdgt child, period" — owner direction 2026-07-24). Transparent background — the
  backdrop under the sheet shows through.
  Two-way: presentation DOWN (`hostNoSettle` / `showScalarNoSettle`), interaction UP (an
  interactive value-widget is wired via `wireValueWidget` so its firings hit the cell's
  `cellInput` → `markStale` on the cell). Serializes its `@address` + hosted widget (so a
  slider's dragged position rides the tree); the address→cell index, back-ref and editor are
  transient.

## The evaluation flow (2b)

Committing an edit is the engine's FIRST live client: `FormulaCompiler.commit cell, source`
compiles once, then `world.dataflow.markStale cell`; the once-per-cycle dataflow drain (between
stepping and layout in `doOneCycle`) calls `cell.dataflowRecompute()`, which runs
`@compiledFn.apply sheetWidget, boundValues` and caches `@value`; the grid repaints it — all in
the SAME cycle as the Enter event (deterministic, spec §10). `@` inside a formula is the
`SimpleSpreadsheetWdgt` (full world access, no sandbox — spec §9.2).

## References, errors & duplication (2c)

- **Reactive references.** `FormulaCompiler.commit` DECLARES the dataflow edges: it drops the
  cell's old incoming edges (`engine.removeEdgesInto`), then for each cell-shaped reference adds
  `engine.addEdge refCell, cell` — so editing an upstream cell marks it stale and the drain
  recomputes the downstream closure in dependency order (a diamond's bottom exactly once).
- **Cycle rejection (spec §7).** BEFORE wiring, each new edge is checked with
  `engine.wouldCloseCycle refCell, cell` (against the pre-commit graph); a cycle ⇒ the value
  becomes a `#LOOP` `SheetError`, `@compiledFn` is cleared, NO edges are declared (the drain cannot
  spin). Catches the trivial self-reference too.
- **Errors are values (spec §9.6).** A formula that THROWS is caught by the engine →
  `SheetCellRecord.dataflowNoteError` returns a `#ERR`. A cell whose INPUT is a `SheetError` yields
  that same error, short-circuiting before running its formula — so errors PROPAGATE along
  references. Error values paint in the error colour.
- **Deleting a cell (blank commit).** The value is cleared to `undefined` and the cell's incoming edges
  dropped, but the NODE is KEPT — so downstream references reactively see `undefined`. Full
  `removeAllEdgesOf` (node death) is reserved for the sheet's `_destroyNoSettle` (drops every cell's
  edges — the CORE, so bulk teardown reaches it too) and Phase 6 un-wiring; a plain deletion is not
  node death because the cell may still be referenced.

## Value protocol & presenters (3)

- **Exported value (spec §9.3).** `Widget.exportedValue()` is the unified reader a reference uses
  when a cell's value is a Widget: the widget names its PRINCIPAL PIN (`principalPinLabel`) and the
  pin says how to read it (`PinSpec`'s `get`). Its first live CONSUMER is the Phase-4 reference-read
  site (`SheetCellRecord._resolveBoundName` → `SheetModel.exportedValueAt` →
  `SheetCellRecord.exportedCellValue`): a ref to a widget-valued cell yields the widget's exported
  value (a slider's number), or the widget itself if it exports nothing. ⚠ A widget that declares no
  principal pin exports NOTHING, which is a different answer from "happens to carry a field of that
  name" — the distinction a fixed probe order over method names could not make.
- **The value-class algebra (spec §9.5).** Operations live as METHODS on the value classes, not in
  the sheet: `Color.mixed` (promoted from its old homepage-excluded, unused state — now shipped, and
  routed through the immutable `Color.create` factory), plus new `Color.lighter` / `Color.darker`.
  `FormulaHelpers.mix` is a thin free-function veneer that delegates to `Color.mixed`. Adding a
  method to a value class (even live, in an inspector on the class) makes it available to the next
  recompute, since formulas compile from source.
- **Classify → present (spec §9.4), in `SimpleSpreadsheetWdgt`.** Per recompute, `_cacheValue` calls
  `_reconcileCellNoSettle`, which routes the value into the cell's (always-present) `CellWdgt`: a value
  that answers `cellPresenter()` (a `Color` → a `RectangleWdgt` swatch) is hosted (branch 2); a value
  that IS a Widget is hosted live (branch 1 — see the Phase-4 section below); anything else the cell
  presents as `toString()` text in its scalar `StringWdgt` child (branch 3 —
  `showScalarNoSettle`; Phase 8 moved this off the sheet's old value-paint loop as a direct
  paint, the 2026-07-24 conversion made it a child widget). The reconcile runs INSIDE the drain's layout settle (`DataflowEngine._drainOnePass`
  wraps the pass), so every helper is a NoSettle core.
- **Presenter lifecycle (spec §13 decision): REBUILD on value change, not reuse-and-update.** A
  branch-2 presenter is pure display with no interactive state to keep, so the sheet disposes the
  old widget and calls `cellPresenter()` again — which keeps the sheet value-class-agnostic (no
  per-class "update this widget from that value" protocol). A churn-skip (`_presentedValuesEqual`,
  the engine's `equals?`-or-identity rule; the value lives on the cell widget as `presentedValue`) means a
  cell whose value is unchanged keeps its widget and rebuilds nothing. Interactive value-widgets that
  must preserve state are the widget-VALUED branch (Phase 4), which is RETAINED, never rebuilt.

## Widget-valued cells & their cell widget (4)

- **Branch 1 — a cell value that IS a Widget** (`new SliderWdgt`) mounts that widget LIVE in its
  `CellWdgt` (branch 1 of classify→present; presenters, branch 2, mount in the cell too).
  `@value` stays the raw widget (so the sheet presents it); a REFERENCE yields its EXPORTED value —
  `SheetCellRecord.exportedCellValue` runs `widget.exportedValue()` (`Widget.exportedValue`'s first
  live consumer), so `B1 = A1` on a slider-valued A1 shows the slider's number. The engine's cutoff
  compares the EXPORTED form too (`dataflowRecompute` / `dataflowValue` return it): a `Widget` has no
  `.equals`, so an identity cutoff on the widget would wrongly stop propagation when the user moves it.
- **RETAIN-AND-REMOUNT (spec §13), the phase's core rule.** A widget-valued cell's recompute runs its
  formula (`new SliderWdgt` → a throwaway) but the reconcile RETAINS the existing hosted widget when
  the class matches, discarding the throwaway. This is not an optimisation — it is what lets a
  widget-valued cell be marked stale by its OWN widget's interaction (a drag) without the recompute
  resetting the widget being dragged, and it is the SAME rule that (a) survives save/load and (b)
  the viewport's scroll reuses. The widget is (re)built only on first mount or a class
  change.
- **Interactivity IN (spec §9.3 Scenario A).** The cell wires an interactive value-widget
  (`wireValueWidget` → `widget.wiring()?.wireTo this, "cellInput"` — the two-operand wire verb, not the menu
  adapter; any widget that answers a wiring, a slider and a switch button alike): a
  drag or a press fires `cellInput` → `SimpleSpreadsheetWdgt._markCellStaleFromHostedWidgetNoSettle` → `markStale` on the
  cell → the pooled drain recomputes the cell (retaining the widget) and its dependents in one cycle.
  A presenter (branch 2) is "one-way glass" and is NOT wired. Drag-and-DROP of desktop widgets INTO
  cells is OUT of Phase-4 scope (deferred).
- **`SliderWdgt.getValue: -> @value`** joins the export chain (§1.15) — without it `exportedValue`
  falls through for a slider. `SimpleSpreadsheetWdgt.hostedWidgetAt address` is the PUBLIC reach into a
  mounted cell widget (a macro drags `sheet.hostedWidgetAt "A1"`, never the private `_cells`), and
  `cellWidgetAt address` the public reach into the CELL, the widget a program nests one in
  (`(sheet.cellWidgetAt "A1").embed w`): it refuses, in words, an address off the sheet and one with no cell built
  (only the cells in view are).
- **Save/load semantics — retain-and-remount (decided, spec §13).** The cell serializes its
  `@address` + its hosted widget, so a widget-valued cell's live widget (with its dragged position)
  RIDES the tree. On restore `_recommitAllCells` RE-INDEXES the cells (address→`CellWdgt`) and recompute
  RETAINS the restored widget (class match) instead of rebuilding it to the formula default — a moved
  slider comes back moved. The alternative (recompute-and-replace, discarding runtime state) was
  rejected: retain-and-remount is the same rule the live drag and Phase 8 scroll use, so save/load and
  scroll are one problem. The wiring serialises too — it is a `WireSpec` record in the hosted
  widget's own `@wires` list — so a restored slider is still live. (Pinned by the serialization rig's `sliderRetain` check: drag→77, save, load,
  assert 77 survived — and its `grid` check: 84 cells materialised both ways, rich cells host.)
- **v1 limitation (documented).** The retain check re-CONSTRUCTS a throwaway widget each recompute (to
  read its class) — a minor v1 cost.

## Widget-entry cells — drop a desktop widget INTO a cell (F4)

- **Two ENTRY KINDS coexist per cell record:** a FORMULA (`@source`, everything before F4 —
  including formulas that CONSTRUCT widgets, `new SliderWdgt`, which keep their exact Phase-4
  semantics: source persists, widget retained by class match) and a **widget entry**
  (`@widgetEntry`, F4): a desktop widget DROPPED into the cell IS the cell's value — no
  formula, blank source. `dataflowRecompute` checks the entry FIRST, so the entry kind wins;
  refs flow through `exportedCellValue` unchanged (a dropped slider exports its number).
- **The GESTURES own the entry lifecycle; `FormulaCompiler.commit` never reads or writes
  `widgetEntry`** (pure source machinery). SET by the drop (`CellWdgt._reactToChildDropped`:
  re-host through `hostNoSettle` — which tolerates the already-a-child dropped widget — wire,
  blank-commit the source, set the entry, mark stale). CLEARED by (a) a USER edit-commit on
  the cell (`SimpleSpreadsheetWdgt._acceptEditNoSettle`) — typed content of ANY kind, including
  blank, replaces the dropped widget, which is DESTROYED with the unhost exactly like a
  formula-widget class change (eject-to-world instead was considered and REJECTED for v1
  scope) — and (b) the drag-OUT (`CellWdgt._reactToChildGrabbed`): grabbing the entry widget
  back out empties the cell — entry + wiring cleared: `grabbedWdgt.wiring()?.unwireFrom this, "cellInput"`
  (§P4's un-wire verb) drops exactly the wire the cell made in `wireValueWidget` and leaves any
  other connection the widget carries alone — which the old blanket `removeAllEdgesOf` could not
  do, and got away with only because a value-widget in a cell had no other edges to lose. ⚠ The
  cached `record.value` is cleared
  through the normal blank-commit path — without that the next recompute's branch-1 reconcile
  would RE-HOST the widget right off the hand. Dependents see `undefined` next drain; the widget
  lands wherever dropped.
- **The drag-out needed a NEW parent-side seam** (found empirically: NO payload class was
  grabbable out of a cell — `Widget.grabsToParentWhenDragged`'s generic solid-with-parent
  branch climbs the grab to the window when the parent is a plain Widget, so the plan's
  "slider-only" risk framing was falsified): `wantsDetachOfChild(aWdgt)` — a
  `wantsDropOfChild`-style opt-in query the solid-with-parent branch consults; `CellWdgt`
  defines it (true exactly for its `hostedWidget` — the editor and any other child stay solid),
  as do a window for its docked bands and a pinned pop-up's panel for its rows. And the same investigation exposed a LATENT F5
  hole, closed here: the panel move had silently made every CELL float-draggable out of the
  grid (`isLockingToPanels` defaults false and panel children are loose) — `CellWdgt` now
  locks to panels (grid chrome is never rippable), restoring the pre-F5 solidity.
- **Accept gate:** `CellWdgt.wantsDropOfChild` asks the base funnel (`Widget.wantsDropOfChild`:
  a cell takes drops by class, `_acceptsDrops`, except in view-mode content) and then refuses
  window-class payloads (`requiresDeliberateEmbedding` — a cell is no place for a window; the
  refused drop falls through to the desktop). The restore path needs NO special-casing: a
  blank source commits to nothing and the recompute's entry-first branch re-presents the
  restored widget (retained by identity), with its wiring riding serialization.

## Time sources — `seconds` / `frame` (5)

- **A ticking cell is an ordinary node with an edge from a time source** (spec §6) — no volatile
  concept. `FormulaCompiler.scanBoundNames` reserves `seconds` / `frame` (boundary-guarded, so
  `secondsElapsed` / `foo.frame` don't match); `commit` declares an edge `world.dataflow.secondsSource()`
  / `frameSource()` → cell (no cycle check — a source has no inputs). `SheetCellRecord._resolveBoundName`
  resolves the binding to the source's current `dataflowValue()`. The two sources live in
  `../dataflow/` (`SecondsSource`, `FrameSource`); the subscriber-count lifecycle that makes them tick
  only while a cell depends on them is engine machinery (see `../dataflow/CLAUDE.md`).
- **Pulled shape is a NUMBER** (decided Phase 5): `seconds` = epoch seconds
  (`Math.floor(dateOfCurrentCycleStart.getTime() / 1000)`), `frame` = `WorldWdgt.frameCount`. NOT the
  raw `Date` — formula arithmetic and the engine's `_valuesEqual` cutoff both want a scalar, so two
  cycles in the same wall second pull the same integer and the cutoff stops propagation until the
  second ticks. `frameCount` is incremented at cycle END (after the drain), so a `frame` formula sees
  the count of cycles COMPLETED before this one. Formulas NEVER read the wall clock — all time enters
  through the sources (mockable → deterministic, spec §10).
- **Ticks repaint, never re-layout** (spec §9.7). A tick recompute goes `_cacheValue` → `_changed()`
  (paint) + the cell reconcile; a scalar takes the text branch (the cell's scalar `StringWdgt` child) — there
  is NO `_invalidateLayout` on the tick path. Cost is linear in the affected subgraph
  (`world.dataflow.lastDrainRecomputeCount`). A `frame` cell defeats the drain's empty-pool early
  return every cycle by design (it IS per-frame); a `seconds` cell only re-propagates when the
  integer second changes.
- **Determinism:** the SecondsCell SystemTest displays time COMPARISONS (`seconds > 1e9`, always
  true), so no raw instant reaches a pixel reference; the numeric + subscriber-lifecycle facts are
  proven by value assertions. Frame/second-driven cells are excluded from pixel refs unless a macro
  drives the tick (`../../../Fizzygum-tests/DETERMINISM.md`).

## Serialization & duplication (spec §2 — the engine index is derived, never serialized)

The SHEET serializes its model + cell SOURCES + geometry (and, Phase 4/8/F5, its widget
children: the cells panel with the `CellWdgt`s + their hosted value-widgets inside, and the
header cells); the engine's edges are NOT serialized or deep-copied. On **restore**
(`_afterDeserialization`) and **duplicate** (`_reactToBeingCopied`) the sheet calls
`_recommitAllCells` — first `_reindexCellsNoSettle` (rescue the `CellWdgt`s out of the
snapshot's chrome, DESTROY the derived chrome — panel, header cells — plus any stray such as
what a mid-edit save carries under a cell (the overlay editor and the hidden scalar text; the caret
beside them rides no copy and no save, `Widget.isLeftOutOfCopiesAndSaves`), re-attach the cells' back-ref and re-index them,
ADOPT the formula bar and the two scroll bars (kept by the sweep, re-attached, never rebuilt), then the
view funnel (`_reDeriveViewNoSettle`): rebuild the chrome + re-home the cells into the fresh panel, and
`_reconcileViewportNoSettle` re-establishes the viewport invariant for the RESTORED view
origin — visible cells re-placed at their slots, an off-viewport HIDDEN rich cell keeping its
exemption, gaps filled; ONE path serves pre-F5 snapshots, whose cells are
direct children, and post-F5 ones), then recommit every cell (rebuild `compiledFn`/`value`
AND re-declare edges), mark all stale, one drain — so a restored/duplicated sheet re-declares
its OWN edges, RETAINS its widget-valued cells' live widgets (class match) and REBUILDS its
presenters from values (a Color's swatch is DERIVED, spec §9.4; its churn-skip
`presentedValue` is undefined after restore, forcing the rebuild — no orphan/double), needing no
engine fix-up. **The constructor builds the full
grid, but the deserialize/duplicate path SKIPS the constructor (`Object.create`), so the restored/copied
cells ride the snapshot and are adopted by the re-index — never a double grid.** (This replaced Phase 3's
"sweep every derived child then rebuild" — the cell widget makes widget state survive, which the sweep
destroyed.) This requires the plain data classes to be
deep-copyable: `SheetModel`/`SheetCellRecord` ride the `Duplicator`'s generic walk, `SheetError`
declares `keptByReferenceOnDeepCopy` (immutable), and the `@cells` Map clones through the
engine's own `Map`/`Set` handlers. A cell record's derived fields are dropped on serialize
(`@serializationTransients`) and left out of a copy (`@copyTransients`, the Duplicator's Note 5): the
copied sheet recommits every cell and the next drain recomputes them, as a loaded one does. **Keys follow the editor
focus:** with no caret live the world hands a key to the editor focus (`WorldWdgt.pressKey`), so a sheet's
`processKeyDown` is reached only while that sheet is `world.editorFocusWdgt`; it acts while the sheet
shows on a screen (`_keysAreMine`), and answers true for a key of its grid, leaving any other to the world (an
undo chord) — so of several sheets only the focused one acts (a
duplicate never edits in lockstep), a sheet worked on earlier never takes keys typed into another text, and a
focused sheet put away (its window collapsed or closed) stays the focus but clears and edits nothing unseen. **A sheet holds an
edit mode, and in view mode takes no entry.** The mode is the grid's own (`providesAmenitiesForEditing: true`, its
`dragsDropsAndEditingEnabled`, its two mode cores), switched by the pencil of the window around it: every Maker's
document offers the toggle (`MakerDocumentWdgt`). It takes no entry in its own view mode, nor while it sits in
view-mode content (`Widget.sitsInViewModeContent`: a grid nested bare in a document whose window shows the eye):
`_startEditNoSettle`, `_acceptEditNoSettle` and `_clearSelectedCellNoSettle` ask ONE funnel, `_takesEntry` (its own
mode and the content around it), and `CellWdgt`'s drop funnel asks the walk, which a viewing grid answers for its
cells; no drag takes anything out of a cell there, since the grab funnel (`Widget.grabsToParentWhenDragged`) and a
button's `isDetachablePayloadOfMyParent` ask it of every holder first. The grid's own flip to view mode commits an
open edit first (acting elsewhere commits); an edit open across a flip it does not hear (the document's around it)
ends without writing at its next key in view mode, and back in edit mode a key resumes it. The arrows, Tab, the
wheel, the zoom and a widget living in a cell (a slider) still act: view mode is a use mode. **Its own view mode
is also a LOOK**, which follows its own mode alone (`showsHeaders`, heard at the flip: `_noteMyModeFlippedNoSettle`):
the headers are put away (`_headerW` / `_headerH` answer 0, so the cells start at the sheet's corner and the view
re-derives; `_deriveHeadersNoSettle` keeps none), a gridline is the fainter `spreadsheetGridlineViewing`
(`paintGridEdges`), a cell's edges beside the headers are none (`CellAppearance`), and the formula bar's field
shows no well (`SheetFormulaBarWdgt.fieldTakesTyping`). The window puts the sheet toolbar away with its docks.
A Sheets Maker nested in a document answers to its own pencil, as every nested Maker does.

## Design north star (spec §9, F5, and the UX arc `docs/archive/spreadsheet-ux-plan.md`)

**The sheet paints only its edit-mode tone and its page edge; every other visible thing is a widget.** The formula bar
(`SheetFormulaBarWdgt`), the data cells (`CellWdgt`, inside the transparent
`SheetCellsPanelWdgt`) and the header cells (`SheetHeaderCellWdgt`, direct children) each paint
their own fill/edges/ring and carry their label/value as CHILD widgets (hosted value / presenter /
passive scalar-text `StringWdgt`) — the sheet is the model owner, formula scope,
editor focus (which is what takes its keys) and geometry authority, and its appearance (`SheetAppearance`) lays the edit-mode tone
under them in its window and, off a window, draws its 1 px page edge over them. The widgetisation's history: "painted chrome, widgetized contents" (Phase 4,
sockets for rich cells only) → "widgetized viewport over painted chrome" (Phase 8, every visible
DATA cell a widget) → "everything a widget" (F5, owner direction 2026-07-17: anything
selectable/clickable should be a Widget — headers included, toward future column/row selection).
Two invariants: widget count stays bounded by the VIEWPORT, not the sparse model — an off-screen cell
(Z99 in a formula) is a live dataflow node whose record recomputes with NO widget; scroll (F1)
materialises/recycles the viewport's widgets over the 26×100 logical sheet, with the
hidden-rich-cell exemption keeping off-screen widget-VALUED cells' hosted widgets alive in the tree.
And the cell is the two-way boundary adapter: it hosts the value/presenter widget and is the
connection target interactive widget-sources (slider, picker, clock) fire into — each firing a
`markStale` on the cell. Pixel law: every widget strokes its own TOP+LEFT edges; a gridline
strokes BEFORE the header rule (the rule wins crossings — the crossing rule); no edge along the
sheet's outer left (the page edge is the line, or, in a window, the room's edge) or under the formula bar
(its bottom rule is), nor where a neighbour's text spills over a cell; nobody strokes right/bottom (the
page edge is the line there too, or the room's edge); no widget fills the data background (the sheet's own
tone, or the window's paper, shows through) except a cell whose format sets a fill. Every colour is a `Theme` role (`spreadsheet*`), read at paint or build
time, so a saved or duplicated sheet wears the current look.

## The UX arc (`docs/archive/spreadsheet-ux-plan.md`, owner rulings R1–R13)

- **Page + sizes + zoom.** A PAGE in its window (the room, the edit-mode tone, no edge of its own there). At 100% a row is 36, a
  column 104, the number column 48, the letter row 36, text 16 (`fonts.spreadsheetCell`,
  `fonts.spreadsheetHeader`), vertically centred. `zoomFactor` (one of `ZOOM_LEVELS`, 60–200%,
  DOCUMENT state, own-only-when-zoomed) multiplies all of those through the `_colW` / `_rowH` /
  `_headerW` / `_headerH` / `textInsetPx` readers every placement uses — a re-layout, never a picture
  scale (which blurs text under SWCanvas, measured). `setZoomFactor` re-derives chrome, viewport and
  every visible cell's look, and ends at the view funnel, whose scroll bars' arrange announces (`markNonValueChange`):
  the zoom menu's rows are views of `currentZoomFactor`, so a pinned one re-ticks; the menu is editor chrome, so a level chosen from it
  leaves the sheet the focus. Cells stay CONTENT (design doc §4.2); the finger is served by the
  formula bar and the zoom.
- **The formula bar** (`SheetFormulaBarWdgt`) is at the top of the grid (`_gridTop()`), never zoomed.
  An edit can start in the cell or in the bar (`_startEditNoSettle seed, inBar`); the cell's editor is
  mounted either way and whichever view lacks the caret mirrors the other on the caret's
  `reactToKeystroke` escalation; `_liveEditorWdgt()` is the one that commits. Each edit's undo history is
  its own in either view: the cell's editor is built for each edit, and the bar's one field forgets the
  last edit's history as an edit starts (`SheetFormulaBarWdgt.beginEditNoSettle` →
  `StringWdgt.forgetUndoHistory`).
- **Focus and formatting.** `focusesAsAWhole` makes every click in the sheet focus the SHEET
  (`WorldWdgt._setEditorFocusNoSettle`), and a window opened around a sheet focuses it
  (`WorldWdgt.openFrameWith`), so a fresh sheet takes typing and the arrows at once; the sheet acts on
  keys only while it is the focus. The text tools ask the focus for its `textStyleSubject` and
  the sheet hands over a `SheetCellStyle` of the selected cell. Formatting is the record's `format`
  (bold, italic, fontName, fontSize, align, fill, decimals — DOCUMENT state, kept by a clear), written
  only through `setCellStyle` (a scripting-API call: an address, a style object; a font no fonts menu
  offers, a size off a text's range or decimals off 0–10 refused in words, read back by `cellStyleAt`);
  the cell's look derives from it (`_textLookFor`: numbers right, the
  rest left unless the format aligns them; `_displayTextFor`: a number to its decimals). The style
  answers only the alignment the format SETS, so no alignment tool is active on a cell that sets
  none and the tools hold still as the selection crosses numbers and text. Every
  selection move goes through `_moveSelectionNoSettle` and announces itself (`world.noteStyleChanged`
  + the bar's sync), so the tools' active looks follow the keyboard too.
- **Keys.** One "commit and move" verb: Enter down, Shift+Enter up (the caret's `accept` carries the
  key, `CaretWdgt.accept how`), Tab right, Shift+Tab left (`nextTab`/`previousTab` on the cell and the
  bar → `tabFromEdit`); acting elsewhere commits without moving; Tab/Shift+Tab move in selection mode
  too; Delete/Backspace clear the content and keep the format. Errors never block a commit. A program enters a cell
  as that verb does, `enterSourceAndMove address, source, how` (the moves are one table, `entryMoves`, the caret's
  accept reads too), refused where typing is (`_takesEntry`); `enterSource`, a tool's entry, moves nothing and enters in
  view mode too; `selectCell` selects as a click does. An address off the sheet is refused by all three, in the same
  words. Every entry writes through one core, `_writeSourceNoSettle`. A program reads a cell by `sourceAt`
  (what it says) and `valueAt` (what a reference to it reads, as of the last drain).
- **Text spill.** Left-aligned text runs on into empty cells to its right (`_reflowSpillOfRowNoSettle`,
  per row, whenever a cell of the row is presented and for every row after a viewport change); a
  covered cell strokes no left edge; numbers, errors, centre/right-aligned text and the editing cell
  never spill. A spill width is measured at the text's built size (`CellWdgt.textNeedsWidth`) — a
  fresh text has not fitted yet, so its fitting size is not the one to read.

## Phase 8 decisions / deviations (recorded also in the plan)

- **Full viewport materialised at construction; deserialize/duplicate adopt the snapshot's cells.**
  The constructor builds the chrome (`_buildChromeNoSettle`, the two scroll bars among it) + all 5×10 viewport `CellWdgt`s
  (`_reconcileViewportNoSettle`; freefloating + absolute — they float-follow the sheet; F1 split
  the old `_buildGridNoSettle` into these two: cells follow the view origin, chrome doesn't).
  The deserialize/duplicate path SKIPS the constructor (`Object.create`), so the restored/copied
  cells ride the snapshot and `_reindexCellsNoSettle` adopts them; both rebuild calls are
  idempotent (keyed by field / "kind:index" / address) so they only fill gaps — never a double
  grid.
- **Selection + editing: the sheet owns the STATE, the cell renders it (F2, executed with
  F5).** Clicks on a cell escalate to the sheet's `activated` (cell → cells panel, whose
  `activated` deliberately escalates, → sheet), which hit-tests via `_cellAtLocal` and
  keeps `@selectedCol/Row` + the selection-mode keys (the editing-mode keys belong to the
  standard caret since the standard-caret arc — see the editing model in the 2b section).
  RENDERING lives in the cell: the ring paints off the sheet's public `isSelectedAddress`
  (drawn fully INSIDE the cell, `strokeRect 2,2,w−4,h−4` — the ONE deliberate pixel change of
  the F5 landing, the whole `macroSpreadsheet*` family recaptured), and the overlay editor is
  the editing cell's transient `@_editorWdgt` child (the cell suppresses its scalar text while
  it holds one; the old sheet-side `_isCellBeingEdited` died). Why the ring had to move (F5
  receipt B): once cells stroke their own edges AFTER the sheet's paint, a sheet-drawn ring's
  antialiased bands get overdrawn — 91/348 px flip at dpr1/dpr2 — so sheet-drawn selection
  cannot survive the widgetisation.

## F1 decisions (scroll — landed 2026-07-17; recorded also in plan §3-F)

- **Sheet-owned view origin, NOT a `ViewportWdgt`** (extends the 2a direct-paint deviation
  permanently): frozen headers, the origin-0 byte-identity constraint, and CELL-QUANTIZED
  steps don't fit the scroll panel's pixel model. `viewOriginCol/Row` are PROTOTYPE defaults
  (own-only-when-scrolled — an unscrolled sheet serializes byte-for-byte as pre-F1; a pre-F1
  snapshot restores to origin 0 through the prototype) and DOCUMENT state (a saved scrolled
  sheet restores scrolled — NOT transients). Logical bounds `sheetCols`×`sheetRows` (26×100);
  the viewport is extent-DERIVED since F6 (the old `numCols`/`numRows` constants are retired
  — `defaultViewportCols/Rows` only size the default open extent). The origin is also two PINS,
  "scroll column" and "scroll row" (numerical, announcing), so a slider can drive or follow it: their
  setters follow the pin-setter trio (`setViewOriginCol/Row`, public and self-settling; the
  `_…Connector` twin a wire's delivery reaches inside the drain; the `_…NoSettle` core), round to a whole
  cell, commit an open edit before they scroll (whenever the asked origin differs from the shown one,
  even where the clamp then moves nothing; a wheel at its limit commits nothing), and move by the same
  mover as the wheel and the keys (its clamp is the clamp); `sliderRangeForPin` answers whole columns or rows through
  `SliderRange.forScrolling` (the scale a viewport's bar uses too), undefined when everything fits.
  ONE view funnel serves every change of the origin or its range, `_reDeriveViewNoSettle`, which the
  mover, the arrange, the zoom, the restore and the constructor all end at: it clamps the origin (the
  shared `_clampedViewOrigin`, which the mover's own check also uses: an origin left past the greatest
  one by a grown or enlarged sheet is pulled back), rebuilds the chrome, reconciles the cells
  (`_reconcileViewportNoSettle`) and arranges the two scroll bars, whose arrange announces
  (`markNonValueChange`), so a tracking slider re-reads it.
- **The sheet presents the two scroll indicators every viewport shows**, and is still not a viewport
  (the reasons above stand): it extends `ScrollIndicatorHostWdgt`, the one home of the presentation
  (`docs/architecture/viewports-and-planes.md`), and answers its hooks — its bars run along the data region (`_scrollBarRunBox`, `_dataRegionBox`), an axis
  overflows while whole cells do not fit, and the bars drive the two scroll pins. The chrome step builds
  them when missing, above the cells panel (which goes in at index 0); a restore or a copy ADOPTS them.
  Off a window its page edge is a stroked line (`SheetAppearance.outlineIsStroked`), so its thin bars stand 2 px
  in; in its window's room it strokes none and they stand 1 px in. A
  bar over the last row or column is a bar there, as on every pane; a click on a bar keeps to the bar
  (`SliderWdgt`: a host's bar keeps its own click), so it selects no cell, and it leaves the editor
  focus where it was: a bar is chrome, excluded from focus tracking like every host's.
- **THE VIEWPORT INVARIANT** (re-established by `_reconcileViewportNoSettle` on every origin
  change and on restore): exactly one VISIBLE `CellWdgt` per on-screen address at the viewport
  rect of (address − origin); exactly one HIDDEN `CellWdgt` per OFF-screen widget-VALUED cell
  (the **hidden-rich-cell exemption**: it `__hide`s in place so its hosted widget's runtime
  state keeps riding the tree and survives save/load — spec §13 retain-and-remount extended to
  scroll; the exemption predicate is "the hosted widget IS the record's value, or the record's
  value is still undefined on the restore path"); nothing else. `@_cells` indexes both. A recompute
  that turns a hidden cell's value non-widget recycles it on the spot
  (`_reconcileCellNoSettle`); a widget value committed to a cell with NO widget materialises a
  hidden one right there (widgets ride the TREE, not the model — losing the mount would lose
  the widget on save).
- **Wheel + keyboard scroll-follow** (the third mover is a scroll pin's delivery, above). `scrolledBy:` on the sheet (the `ActivePointerWdgt.processWheel`
  climb — cells and the panel deliberately don't implement it) follows the `ViewportWdgt`
  model (axis suppression, invertWheel* prefs, per-axis at-limit ESCALATION) but quantizes to
  whole rows/cols; positive raw deltaY scrolls the view DOWN. Arrows clamp to the LOGICAL sheet
  and scroll-follow minimally; starting an edit scroll-follows first (the selection can sit
  off-viewport), and an in-progress edit COMMITS before any scroll (click-away-commits
  precedent) — the overlay editor never moves mid-edit. Headers never move: their labels derive
  from origin + slot at paint time (relabel-in-place).
- **Origin-0 byte-identity.** At view origin (0,0) every offset is the identity — the whole
  pre-F1 reference set passes unchanged (zero recaptures; all new pixels live in new tests).

## F6 decisions (resizable viewport, partial edge cells — landed 2026-07-17; details in plan §3-F)

- **The viewport DERIVES from the sheet's applied extent — never stored.** The `numCols`/
  `numRows` constants are RETIRED into two derivation pairs: `_viewportCols/RowsPartial`
  (ceil — a partial column/row counts as on-screen; feeds membership and, origin-clamped via
  `_visibleCols/Rows`, the materialise loops / header build/trim / hit-test) and
  `_viewportCols/RowsFull` (floor — scroll clamps, wheel at-limit, scroll-follow: the
  selection and the overlay editor always land on FULLY-visible cells). At the max origin
  every remaining column/row is fully visible and residual pixels are BACKDROP (owner
  decision 2); the origin clamp on the visible counts is the landing deviation — without it
  the partial count would address a column PAST the sheet edge there. `defaultViewportCols/
  Rows` (5×10) only size the default open extent.
- **FILL-class window content by DELETION**: the pre-F6 fixed-size overrides died; the
  default `FrameContentLayoutSpec` (grow 1, `canSetHeightFreely` true) + the BASE Widget
  sizing protocol are exactly right. The default open size is PINNED by `SpreadsheetApp`
  as a CONTENT extent (568×440 at 100%): the app opens the window at whatever outer extent the frame's
  live chrome needs to grant exactly that (`FrameWdgt.extentWrappingPayloadAt`), so the default
  grid is the same under any chrome.
- **The resize seam is a `_reLayout` override** (the `StretchableWidgetContainerWdgt`
  precedent: bounds-first `_applyGrantedBounds`, then `_buildChromeNoSettle` +
  `_reconcileViewportNoSettle` re-derive everything from the just-applied frame, then
  `super`) — NOT `_positionAndResizeChildren`, which is a stack-family dispatch the
  plain-Widget `_reLayout` never calls. Reached via `_applyExtent`'s schedule-valve in the
  same flush the window grants the extent; idempotent (census), at most one visit per flush
  (revisits). Every child places ABSOLUTELY from the sheet's frame, which subsumes
  float-follow on the arrange path; scroll re-runs the chrome ensure/trim (header validity
  is origin-dependent near the sheet edge).
- **One clip for everything**: the sheet is a `ClippingWdgt` (crops
  the partial HEADERS, which live outside the panel); the panel's inherited clip crops the
  partial CELLS — both byte-invisible at the default size (suite-proven). The sheet gains
  `minimumExtent` = the formula bar, the headers and one cell (152×116 at 100%, `_leastExtent`).
- **Nothing new serializes**: the viewport derives from `@bounds` (already document state) —
  a resized sheet round-trips through its bounds; a pre-F6 default-bounds snapshot restores
  to 5×10 through the same derivations.

## Phase 2a decisions / deviations (recorded also in the plan)

- **Text in Arial** (`Theme.fonts.spreadsheetCell`, 16 px at 100% since the UX arc). SWCanvas ships
  bitmap atlases for Arial/Times/Courier only (`src/boot/extensions/SWCanvasElement-extensions.coffee`),
  so Arial is the deterministic choice.
- **Its own icon**, `SpreadsheetIconWdgt` (core `src/icons`: the family's content card ruled as a grid with a
  header row and column), named by `AppCatalog` and answered by `SimpleSpreadsheetWdgt.representativeIcon`.
- **The launcher is "Sheets Maker" on the desktop** (`SpreadsheetApp`), and the Examples folder holds
  the party-budget example (`SampleSheetApp`). (The launcher first sat in the folder to avoid
  shifting the desktop's icons in reference screenshots; test worlds draw no desktop, so that cost
  never existed.) Tests open a sheet via `(new SpreadsheetApp).launch()`.

## Phase 2b decisions / deviations (recorded also in the plan)

- **The editing model (standard-caret arc, 2026-07-24 —
  `docs/archive/spreadsheet-standard-caret-editing-plan.md`):** the editing cell's overlay
  `StringWdgt` is EDITABLE (`isEditable`, `alwaysEditsInline` — an over-long text stays
  inline-ellipsised, never the pop-out "edit:" prompt) and the sheet enters it via
  `world._editNoSettle` inside the edit-start settle, so the standard `CaretWdgt` — a cell
  child, since `world.edit` parents the caret into the editor's parent — does all typing /
  click-positioning / arrows / selection. Entry gestures: type-to-edit REPLACE (a printable
  key seeds a fresh editor), Enter/F2 edit the existing source (caret at end), double-click
  edits with the caret AT THE CLICKED SLOT (`startEditAtPointer`; the non-editable
  scalar-text child escalates `doubleActivated` to the cell). Exit: Enter COMMITS (and, with
  the UX arc, moves the selection down — Shift+Enter up) and Escape REVERTS via the caret's
  accept/cancel escalations (editor → cell → sheet's `acceptCellEdit`/`cancelCellEdit`; the
  formula bar's field reaches the same two); acting elsewhere COMMITS (the pointer's click-away
  funnel calls `caret.accept()`, the wheel commits before scrolling — tearing down a
  still-live caret in the same settle). A DANGLING edit — its caret ended by a path that fires
  no escalation: a put-away (`WorldWdgt._keepEditingOnScreenNoSettle`) or the flip to view mode of a
  document the grid stands bare in —
  RESUMES on the sheet's next key while its editor stands in the sheet, shows on a screen and takes typing
  (`StringWdgt.isTextEntryField`; owner ruling 2026-11-19): the caret comes back at the text's end and takes
  the key, so Escape cancels, Enter commits and moves down, Backspace deletes one character;
  otherwise the key ends it through the commit, which writes what the editor holds but nothing in
  view mode or once the editor's cell has left the viewport, and a click elsewhere in the sheet
  ends it the same way. While the edit is live the sheet's `processKeyDown` ignores
  keys (`_isCaretEditLive`); the edit-starting key never double-delivers into the fresh
  caret because `KeydownInputEvent` dispatches over a SNAPSHOT of the receivers Set; Tab
  and Shift+Tab commit and move right / left (`nextTab`/`previousTab` → `tabFromEdit`), so
  they never climb to `WorldWdgt.nextTab`. Multi-line editing stays deferred (spec §9.1).
- **Settle discipline:** the mount/teardown of the overlay editor mutates the tree, so the ONE
  layout settle is opened at the PUBLIC event entries (`processKeyDown` / `activated`, like
  `world.edit`) and every edit-lifecycle helper is a `*NoSettle` core using `_addNoSettle` /
  `_setTextNoSettle` / `_fullDestroyNoSettle` / `_apply*` (satisfies `check-layering.js`).
- **Evaluation through the engine** (not eager in `commit`): commit compiles + `markStale`; the
  drain computes the value. This is what makes the spreadsheet the engine's first live client.

## Determinism (the suite is byte-exact — see ../../../Fizzygum-tests/DETERMINISM.md)

The paint is a pure function of `{selection, geometry}` — no wall-clock, no frame count, no
intermediate-layout dependence. Keep it that way (time enters only through the engine's time
sources).

## Verifying (umbrella `fg`)

`fg presuite`. New behaviour ⇒ new
`SystemTest_macro*` tests in the sibling repo (author per `../macros/CLAUDE.md` +
`../macros/MACRO-PATTERNS.md`); recaptures are WebKit-verified.
