# CLAUDE.md — src/dataflow/

The **dataflow / calculation engine**: ONE engine serving two clients — patch-programming
circuits (widgets wired by connections) and the spreadsheet (cells wired by named
references). Normative design: **[`../../docs/specs/dataflow-engine-spec.md`](../../docs/specs/dataflow-engine-spec.md)**;
naming: **[`../../NOMENCLATURE.md`](../../NOMENCLATURE.md)** (dataflow table); cold-executable
build order: **[`../../docs/plans/dataflow-engine-implementation-plan.md`](../../docs/plans/dataflow-engine-implementation-plan.md)**.
This file is the operating summary — the `DataflowEngine.coffee` class header carries the full
node-protocol contract.

## ⛔ Packaging: this directory is CORE, deliberately — do not make it a part

It looks like an app slice (it sits next to `src/spreadsheet/`, which IS a lazy part), and it is
not one. **Owner decision, 2026-07-30**, with the enumeration behind it in
`../../docs/archive/core-app-slices-partition-plan.md` §4 Phase 3: dataflow is the **wiring
substrate**, not an app. `Wiring`'s wire verbs (`wireTo` / `trackTarget` /
`declareWireTo`) are how a widget that produces a value (`producesPinKind`; it answers `wiring()`) wires itself to any other widget — each mirroring its list into the
engine through `DataflowEngine.ensureWireEdges` — and `WorldWdgt.doOneCycle` drains it EVERY cycle.
`Wiring` alone reaches `world.dataflow` UNGUARDED at more than a dozen sites; the
few optional-chained reaches are the spreadsheet's, the teardown's and some chrome's. Its absence would therefore be a boot-time throw
or a dead wire, never a reduction: wires would never fire, sliders would stop driving their targets,
patch nodes would go dead. That is broken rather than reduced, which fails the rule that a part's
absence must be a NO-OP at every call site
(`../../docs/architecture/build-and-packaging.md` §2) — the test for whether something can be a
part at all. The same judgment keeps `src/meta` out.

⇒ Each of the spreadsheet's two lazy-part doors (`SpreadsheetApp`, `SampleSheetApp`) names ONE
part in its `requiredParts`, awaited inside `launch`. The parts' `requires` lists are the opposite
case — what a part is MADE OF, ingested before its classes exist — and none reaches dataflow, which
is core.

## What's here

- `DataflowEngine.coffee` — the engine. A plain delegated collaborator (NOT a Widget), reached
  as `world.dataflow` (the MacroToolkit / WidgetFactory pattern). Ships in every build (a
  product feature, and core in every profile — see the packaging note above), so WorldWdgt
  constructs it UNGUARDED.
- `DataflowSource.coffee` — the shared base of the time sources: the subscriber-count field, the
  `subscriberCountChanged` stepping-loop registration (add while depended-upon, delete at zero)
  and the `step -> markStale this` tick. Each subclass carries only its cadence and its pulled
  value.
- `SecondsSource.coffee` / `FrameSource.coffee` — the two **time sources** (spec §6). Plain
  non-serialized singletons the engine builds LAZILY (`world.dataflow.secondsSource()` /
  `.frameSource()`) on the first `seconds` / `frame` subscription, each a **pure dataflow source**
  (has `dataflowValue`, no `dataflowRecompute`) — so they tick **only while a cell depends on
  them** (see below). Cadence: `fps:1` synchronised / `fps:0`. The pulled value is a NUMBER:
  `seconds` = epoch seconds from `WorldWdgt.dateOfCurrentCycleStart`; `frame` =
  `WorldWdgt.frameCount`.
- `Formula.coffee`, `FormulaError.coffee`, `FormulaHelpers.coffee` — a text of CoffeeScript compiled
  once into what a node computes with, the error that is a value, and the helper names every
  formula can call ("Formulas" below).

(The spreadsheet client lives in `../spreadsheet/`.)

## Formulas

A `Formula` is a typed text compiled ONCE (`new Formula source, clientNameScan`): the function it
means and the names it reads, bound as the function's parameters by one scan of the source
(comments and strings stripped). It is core because it names no client: its HOLDER, the dataflow
node that computes with it (a sheet's cell, `SheetCellRecord`; a calculating node,
`CalculatingPatchNodeWdgt`), states its own names as a pattern (a cell: cell addresses; a node:
`in1` to `in4`) and says what each is worth as the formula computes
(`valueFor scope, clientValueOf`, `scope` being `@` inside the formula: a cell's sheet, a node
itself). The other names are the
formula's own, the same for every holder: each `FormulaHelpers` static (`mix`), and the time names
`seconds` / `frame` (`Formula.TIME_SOURCES`, one table for the scan, the value and the edge).

- **Immutable and never saved.** A holder whose text changes makes a new one; it names its formula
  among its `@serializationTransients` and `@copyTransients` (a formula holds a function, which no
  save carries) and compiles again from its text.
- **Errors are values** (`FormulaError`, spec §9.6): a text that does not compile makes a formula
  whose value is a `#SYNTAX` error; a name whose value is an error makes the formula that same
  error, before it runs; a formula that throws is caught by the engine around the holder's
  recompute, and the holder's `dataflowNoteError` answers a `#ERR`. A cell's value IS the error, so
  the cells reading it show it too; a calculating node shows the badge in its output box and
  delivers nothing, so what it drives keeps the last value it computed.
- **A formula's edges are its holder's to declare, at its commit.** The holder first drops the
  edges of the formula it held, `removeReferenceEdgesInto` (the plain records into the node, with no
  action and not `firesOnAnyChange`: wires into the node and re-reading subscriptions are spared),
  then declares the new ones: its own (a cell: one from each cell it names, cycle-checked; a node:
  none, its inputs come by wires) and the time names' (`Formula.declareTimeEdgesInto`).
- **A cell commits as its edit is accepted; a node, whenever nobody is typing in its formula box**:
  as an edit of the box ends, however it ends, and at any change of its text made with no caret in
  it (a program's, an undo from outside the box, a wire's). The box's text tells the node of both
  (`StringWdgt.checkIfTextContentWasModifiedFromTextAtStart`, `TextWdgt.noteEditEnded`), and while a
  person types the node computes with the formula committed last
  (`CalculatingPatchNodeWdgt.textContentModified`).
- **A copied or loaded node declares its formula's time edges as it JOINS the world**
  (`_declareDataflowEdges`, below), never as it is copied or loaded: a node never added would stay
  in the engine's maps.

## Time sources & the subscriber count (spec §6)

A "ticking" cell (or calculating node) is an ORDINARY node with an edge FROM a time source — there
is no volatile-cell concept (NOMENCLATURE). The engine keeps each source ticking **only while something needs it**:
`addEdge` and the verbs that remove an edge call `_notifySubscriberCount(producer)`, which — for a producer that
implements `subscriberCountChanged` (a time source does; a cell does not) — reports its current
out-edge count. The source registers in the stepping loop on the `0 → positive` crossing and
deregisters on `positive → 0`. So entering the first `seconds` cell makes the per-second ticker
exist; clearing the last one makes it cease (a cell's commit drops its old formula's edges,
`removeReferenceEdgesInto`). `removeAllEdgesOf` drops a dying node's incoming edges too, so the
death of a `seconds` cell decrements its source.

## Connections client (spec §8)

The patch-programming circuits (widgets wired by a driving widget's wire list — `wires`, one
`WireSpec` each, made and cut by its `Wiring`) are the engine's SECOND client. A wire IS a dataflow edge,
and engine delivery is the only path:

- **Edges derive from the wire list.** `DataflowEngine.ensureWireEdges` reconciles a widget's
  whole list into `addEdge producer → wire.target wire.edgeOpts()` (re-wiring first
  `_removeOutgoingWireEdgesOf`, which spares `firesOnAnyChange` records). The wire verbs call it
  eagerly: a wire has its edge the moment it is made, by the "Connect to" menu or in code (a
  `ViewportWdgt` scrollbar's `@hBar.wiring().trackTarget @, "setScrollX"`, the prompt slider's
  `slider.wiring().declareWireTo @, "takeSliderValue"`). A widget that JOINS the world with wires it
  was copied or loaded with declares them then (`Wiring.declareEdges`, by the widget's
  `_declareDataflowEdges`, asked of the whole joining subtree by `Widget._addNoSettle`). ⚠ The index STANDS STILL while a pass walks it: a list that
  changes inside a pass (a cell wiring to itself the widget its formula made, a sink making or
  cutting a wire) is HELD by the engine and declared as that walk ends (`_declareHeldWireLists`),
  so the wire has its edge for the next pass of the same drain, the one that walks the offer it
  pooled. Nothing derives an edge later than that.
- **A wire carries no value; the drain PULLS it.** `Wiring.fire` is `markStale` of its widget for
  a wired one and a bare `markNonValueChange` for an unwired one; it derives no edge.
  `_processNode` → `_deliverIncomingWireValues` pushes each changed producer's
  value onto the consumer via the wire action, routed through the target's `_<action>Connector`
  lane, which joins the pass settle. A widget SINK then takes the equal-value cutoff on its pulled
  `dataflowValue` (`Widget.dataflowValue -> @exportedValue()`, which resolves through the widget's
  declared principal pin — the palette's reads `@choice` that way; patch nodes and the fanout
  family override outright, → `@output` / `@inputValue`); a pure source stays always-changed. Neither applies to a
  node seeded only by `markNonValueChange` into which no producer reacted this pass: sink or source, it has not
  changed, so its wires deliver nothing and the engine records no value for it (`DataflowEngine._readValueChanged`),
  until its next visit that reads its value (a fire, a delivery into it, a re-read of what it tracks), which then
  delivers it; a computing node still recomputes.
- **The echo is dropped.** A setter's onward-fire tail (a slider's `@wiring().fire()`, a patch node's
  `updateTarget`) re-marking the node the engine is
  applying is dropped via `@_applyingNode`, so a driven ring is ONE pass. The engine's visit-once
  + equal-value cutoff terminate a cascade: there are no connection tokens, and no trailing token
  argument on a connection setter.
- **Calc-style patch nodes** carry `dataflowRecompute` on their shared base (`PatchNodeWdgt` — run
  the node's computation over the stored inputs → `@output`), and their `updateTarget` is
  unconditionally `markStale`. It derives no edge and needs none: a node's wires are declared as the
  verbs make them, or as the node joins the world with them, and a calculating node's formula's time
  edges as it commits its formula, or as it joins ("Formulas" above).
- **An action a wire can reach must be drain-safe.** The prompt slider's action reaches `edit()`
  (public and self-settling, illegal mid-drain-flush), so it is a `public / _NoSettle / _Connector`
  trio that JOINS the drain settle (`NumberPromptWdgt.takeSliderValue`, over
  `WorldWdgt._editNoSettle` and `StringWdgt._editNoSettle`).
- **`firesPerEvent` is a per-wire delivery policy that no delivery reads yet.** Default `false` =
  **pooled** (one drain per cycle using final values); `true` = **per-event** (a synchronous
  mini-pass inside each event, spec §4), which is DEFERRED: the flag rides the edge record's opts
  and delivery always pools (screen-indistinguishable, spec §13). It lives on the wire record —
  `WireSpec.firesPerEvent`, surfaced as `edgeOpts()` and `isFiringPerEvent()` — as a PROTOTYPE
  default, so an untoggled wire carries no own property and serializes as target + action alone.
  The "Fires per event" row (ticked while the policy is on — a drawn tick, the label stays plain)
  flips it, in the menu the shared connection menu's row for EACH live wire opens
  (`Wiring.addMenuEntriesTo` → `openWireMenu` → `toggleFiresPerEventOfWire`,
  which flips the flag on the wire its row names by its (target, action) identity and announces
  the WIDGET with `markNonValueChange`: the rows tick by asking its wiring,
  `isWireFiringPerEvent`).
- Sheet reference edges (no `action`) are skipped by wire delivery. Node death is under "Rules
  for engine code".

A controller drives as many targets as it has `WireSpec` records, and there is deliberately no
`@target`/`@action` shim to read them through. The steps that brought the circuits onto the
engine are the plan's Phase 6.

## The model in one breath

An **edge** means "when this changes, that must react". **Notifications carry no values** —
a source only marks a node **stale**; values are **pulled** from nodes at recompute time. The
engine keeps only a **derived, disposable** forward+reverse index (`@edgesFrom` / `@edgesTo`);
edges live locally on the widgets (a controller's `@wires`, one `WireSpec` each) and in formula text (a cell's
references), so a duplicated or restored wired structure needs no engine fix-up — the client
re-declares its edges. ⚠ For a copied or restored SUBTREE that happens as it joins the world:
`Widget._addNoSettle` has every widget in the subtree declare the edges it brings
(`Widget._declareDataflowEdges`: its wires', by `Wiring.declareEdges`, the forward edges and a
tracking control's opposite one; a calculating node adds its formula's time edges). The add makes it
because only the add ROOT hears `_reactToBeingAdded`, and no fire makes it later: a fire derives no
edge, since one that did could serve only a widget changed at event time, and a widget DRIVEN by a wire
fires inside a pass (without the declaration a copied or loaded circuit delivers nothing, and a
scrollbar nested in a duplicated or loaded viewport does not follow its content). It moves no value: a
copy arrives saying what its original says. Nothing the engine holds is ever serialized.

## Node protocol (duck-typed)

A node is any object held by identity. It MAY implement:

| member | role |
|---|---|
| `dataflowRecompute() -> value` | a COMPUTING node's thunk (a cell's formula, a calc patch node). Absence = a pure source/sink. |
| `dataflowValue() -> value` | current value, pulled by consumers and by the cutoff for non-computing nodes (a widget's `exportedValue()`). |
| `dataflowApply(value)` | a RESERVED sink hook — no node implements it today; wire delivery goes through the engine's own `_deliverWireValue` instead. If ever implemented it must route via the target's `_<action>Connector` lane or a bare mutator, NEVER a public self-settling setter. |
| `dataflowNoteError(error) -> value` | optional: turn a mid-recompute throw into the node's own answer (a cell → a `FormulaError`, its value; a calculating node → its last output, the `#ERR` badge shown in its output box). |

A node with neither `dataflowRecompute` nor `dataflowValue` is treated as **always-changed**
(the safe default for a source), unless it was seeded only by `markNonValueChange`. Equality for the equal-value cutoff is `_valuesEqual`
(`a.equals?(b)` when defined, else identity).

`User` (`world.users`, core) is a live non-widget node on this seam beside `DataflowSource`: it
holds no `dataflowRecompute`, only `markNonValueChange`s when one of its drawing choices (`holdDrawingChoice`: the
tool, the ink, the pen's size step) changes. Every toolbar holds one `firesOnAnyChange` edge to it and one to the world
(which announces the editor focus, its style and the mode holding it): on either announcement its cells re-derive
their looks and it re-announces itself (`ToolbarWdgt.noteToolStatesChanged`); on the person's, a toolbar with a keyed
roster first reconciles its cells to its keys (`noteDrawingChoicesOrToolsChanged`, which a code change runs too: a
paint tool is a class), so a toolbar mixing tool kinds keeps every look current. A window holding drawing choices of its own (`FrameWdgt.holdDrawingChoice`) is no dataflow
node: it tells the toolbars it wears directly.

## The two verbs, and the drain

- **`markStale(node, forced)`** — the public, policy-aware verb sources call (demotes to the
  bare pool atom during a drain). It means **"my VALUE changed"**. The `firesPerEvent` per-event
  LANE is DEFERRED — delivery always POOLS regardless of the per-wire flag;
  see "Connections client" above and `docs/measurements/dataflow-measurements.md`.
- **`markNonValueChange(node)`** — its sibling: *a property that is NOT my value changed* (a
  text's font, its soft wrap, a wire's delivery policy). A node has ONE value, so saying this
  with `markStale` would re-deliver the unchanged principal value along every wire — inert for
  an ordinary value pin, a **cascading force-fire** for a `bang` pin. It wakes only the out-edges
  (of a non-computing node; a computing one still recomputes and fires if its output moved)
  declared **`firesOnAnyChange`** ("my consumer RE-READS the producer rather than receiving its
  value"), which is what a reflected menu row is, and what a scrollbar tracking its panel is; and
  it is **dark** unless such an edge exists. Spec §3a; connector plan §P3, §P8.
  ⚠ It deliberately carries **no echo rule**, unlike `markStale`. `markStale` drops a re-mark of the
  node the engine is applying into because the engine already owns that node's value-downstream
  walk; a non-value announcement wakes a DIFFERENT edge set, which the engine is NOT walking for a
  node it reached as a wire CONSUMER — so the same guard would DELETE the announcement rather than
  deduplicate it (measured: a scroll panel driven by one bar never telling its other bars).
  ⭐ **These two verbs are the engine's two PRODUCTION GRANULARITIES, and each has its own kind of
  two-way relationship** — which is why binding needed no new edge kind (connector plan §P2). At NODE
  granularity (`markStale`, a wire, the value HANDED over) a bind is simply two wires, one each way;
  at PIN granularity (`markNonValueChange`, `firesOnAnyChange`, the consumer RE-READS) it is a tracking
  wire (`trackTarget`). ⇒ Because a wire delivers the producer's PRINCIPAL value, a two-wire bind is
  necessarily **principal ⇄ principal**; binding one widget's value to some OTHER property of another
  is the second shape, not the first. A pin-aware `pullValue` sibling would be a value edge at pin
  granularity — the thing this split exists to keep apart — so it is not wanted and was not added.
- **`__poolStale(node, forced)`** — the bare atom: push into the stale pool, nothing else.
- **`recalculateDataflow()`** — the once-per-cycle drain, called from `WorldWdgt.doOneCycle` right
  after `_runChildrensStepFunction` and before `recalculateLayouts` (two more bookkeeping drains —
  the storage sorter and the fractional seeds — sit between it and the geometry settle).
  **Dataflow settles VALUES, layout settles GEOMETRY**; the coupling is one-way FOR VALUES (dataflow
  may dirty layout; layout must never `markStale`). ⚠ A layout station MAY announce a NON-value
  change — see `markNonValueChange` above; it marks no value and pulls nothing, so it cannot
  re-enter the value settle, and its only cost is cadence. Empty-pool early-return keeps it
  dark-cheap. Otherwise drain-until-quiet: each pass snapshots the pool (insertion order =
  event order), computes the downstream closure, orders it (`_orderTopologically`: Kahn +
  one-lap-from-entry remainder, a ring entered at its value-change seeds before any non-value
  announcement — on a ring the entry decides the RESULT, not just the pass count: spec §7,
  `../../../Fizzygum-tests/DETERMINISM.md` §3j; and a ring takes ONE EDIT per pass — a later edit on a ring
  that already has one waits, untouched, for the next pass of the same drain and is a barrier meanwhile
  (`_editsHeldForALaterPass`), so co-batched edits end exactly where separate cycles would; a new wire's
  on-connect offer, made inside `duringWireConnection`, is not an edit), and walks it once — a node runs only if it is a seed or a
  producer of it changed this pass (dynamic pruning = the equal-value cutoff); `visited` covers
  sink application, so a ring walks exactly one lap. The engine opens ONE layout settle per
  pass (`world._settleLayoutsAfter`); every `_<action>Connector` sink JOINS it.
  `DATAFLOW_NONCONVERGENCE` (a generous pass-count cap) turns a divergent loop into a loud
  error, not a frozen frame.

## Rules for engine code

- Never call a public self-settling setter, `_invalidateLayout`, or a connection's settling
  entrypoint. Sinks route via `_<action>Connector` / bare mutators only.
- **Node death is TWO verbs, in order** (`Widget._destroyNoSettle` calls both):
  `severWiresIntoDyingNode` first — every producer the reverse index knows un-wires the dying
  target, because a wire record left on a LIVING controller's `@wires` would be faithfully
  re-declared the next time that list is (a wire made or cut on it) and the drain would deliver
  into the corpse — then
  `removeAllEdgesOf`, which drops the node from BOTH adjacency maps, the pools and the wire lists
  held for a walk's end (a dead node left in the index is a leak AND a ghost recompute, and a
  destroyed widget keeps its `wires`). A wire is in the index only once declared (a copied or
  loaded widget's as it joins the world, a wire made while a pass walks as that walk ends), so
  sever alone is partial; `Wiring._pruneWiresOntoDestroyedTargets`, run where such a list is
  declared (`declareEdges`), is the same invariant's other chokepoint: no wire record outlives
  its target.
- **A producer's out-edges are not all wires.** It owns as many WIRES as it has `WireSpec` records
  (connector plan §P4) plus any number of edges from consumers that merely re-read it, so a re-wire
  clears the wires only (`_removeOutgoingWireEdgesOf`) — clearing everything would silently
  unsubscribe an open menu. `ensureWireEdges` mirrors the whole list, which is why removing a record
  and reconciling IS the un-wire: the edge stops being derivable.
- **A (producer, consumer) pair can carry SEVERAL records** — two wires onto two pins of one target,
  or a wire alongside a `firesOnAnyChange` subscription. ⚠ `@edgesTo` maps consumer → a Set of
  PRODUCERS, so it collapses the pair however many records join them: anything that must see all of
  them walks the forward set (`_edgeRecords`), never the reverse index. Reading one record per pair
  delivers one wire and silently drops the rest.
- NOMENCLATURE: no `settle` / `invalidate` / `dirty` / `coalesced` / `announce` / `volatile` in
  dataflow identifiers; "source" stays qualified ("dataflow source", "time source").

## Verifying (from the umbrella `fg`)

- Inner loop: `fg presuite`. The drain is
  dark-cheap when nothing is stale (empty-pool early return), so a cycle that touches no
  cell/wire is unaffected; measured convergence is in `docs/measurements/dataflow-measurements.md`.
- The world holds a well-known singleton (`world.dataflow`), so run the serialization legs
  (`npm run test:serialization` + `:file`) whenever the serialized surface changes.
