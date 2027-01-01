# Dataflow engine & spreadsheet — design spec

**Status:** **IMPLEMENTED** (Phases 0–7, 2026-07-06; + the Phase 8 view follow-on "widgetise the grid").
The design shipped; the `docs/plans/dataflow-engine-implementation-plan.md` status ledger + its per-phase
"Landed" receipts are the build record, and `docs/measurements/dataflow-measurements.md` carries the measured
drain-convergence numbers (typical 1 pass, peak 2 for a sink-onto-source chain). Phase 8 is a
VIEW-only refactor — the engine/model/value-protocol/serialization design below is untouched by it.
**Vocabulary:** `NOMENCLATURE.md` (root) is normative for every term used here; the layout-side renames
it depended on landed in `docs/archive/coalesced-nomenclature-rename-plan.md`.

**Deviations decided during execution** (each recorded in its phase's commit message):
- **2a** — direct-paint viewport, no `ViewportWdgt` yet; fixed-size window content (elasticity 0) for a
  one-cycle settle (determinism).
- **2b** — a buffer-driven overlay editor, NO caret (deterministic Enter-commits / Escape-cancels; the
  framework provided no accept/cancel handlers, and the caret was believed to blink under a screenshot).
  **SUPERSEDED 2026-07-24 (the standard-caret arc,
  `docs/archive/spreadsheet-standard-caret-editing-plan.md`): cell editing now IS the standard
  `CaretWdgt` on an editable in-cell editor** — type-to-edit replace / Enter / F2 / double-click-at-slot
  enter it; Enter commits and Escape reverts via the caret's accept/cancel escalations landing on the
  `CellWdgt`; acting elsewhere commits. (The 2b fears resolved: accept/cancel escalations were made
  deliverable — they fire from the target now — and the caret is pinned always-visible under the
  Automator, so screenshots stay deterministic.)
- **3** — the value-class algebra lives as METHODS on the value classes (`Color.mixed` / `lighter` /
  `darker`); `FormulaHelpers` is a thin free-function veneer.
- **4** — `CellSocketWdgt` + RETAIN-AND-REMOUNT: a widget-VALUED cell keeps its live widget across
  recompute / save / scroll, never destroy-rebuild (§13).
- **5** — `seconds` / `frame` pull a NUMBER, not a `Date`, so the equal-value cutoff is a scalar compare.
- **6a** — `firesPerEvent` landed DARK (stored + menu-toggled; nothing read it yet).
- **6b** — engine delivery behind an A/B switch (`world.dataflowWiresEnabled`, default OFF); the ECHO (a
  ported controller's onward-fire tail re-marking the node being applied) is suppressed via `@_applyingNode`
  ⇒ a driven ring is 1 pass (measured — `docs/measurements/dataflow-measurements.md`).
- **6c** — `DataflowEngine.ensureWireEdges` makes "edges derive from `@target`/`@action`" TOTAL (covers wires
  set by DIRECT assignment — scrollbars, the prompt slider — not only menu-wired ones); the prompt slider's
  `edit()` action was made drain-safe via the standard `_*NoSettle` lattice (`WorldWdgt.edit`/`_editNoSettle`;
  `PromptWdgt.reactToSliderAction`→`takeSliderValue`, off the reserved `reactTo*` prefix).
- **6d** — the connection token machinery (`_acceptsConnectionToken` / `connectionsCalculationToken` /
  `makeNewConnectionsCalculationToken`) AND the A/B switch are DELETED; engine delivery is the ONLY path. The
  visit-once + equal-value cutoff provide the cascade termination the token used to.
- **8 (view follow-on)** — "widgetise the grid" REVERSES §9.1's "no widget-per-cell": every VISIBLE cell is
  now a real `CellWdgt` (the Phase-4 `CellSocketWdgt` generalised — it also paints the scalar text the sheet
  used to). This does NOT reintroduce widget virtualisation: widget count is bounded by the VIEWPORT, not the
  sparse model (an off-screen cell is a live node with no widget). Data cells only (headers/gridlines stay
  painted chrome). Byte-identical — the whole suite + serialization legs stayed green with no reference change.
- **STILL DEFERRED** — the `firesPerEvent` PER-EVENT synchronous mini-pass (§4 / §13): the per-wire flag rides
  the edge record, but delivery POOLS regardless (the two are screen-indistinguishable; §13 open point).
  `true` is stored against the day the scoped mini-pass lands.
- **OPTIONAL FOLLOW-ONS (fleshed out 2026-07-06, UNSCHEDULED — plan §3-F):** F1 scroll + viewport
  materialise/recycle (supersedes §9.1's scroll-panel hosting with a sheet-owned view origin) · F2 selection
  border + overlay editor into the `CellWdgt` · F3 the "operate" cell menu (§9.5) · F4 drag-and-drop desktop
  widgets into cells (the §9.1 "kind-of-entry metadata", as a persistent `widgetEntry`) · F5 headers-as-widgets
  + cell-owned grid chrome (owner direction 2026-07-17 — the §9.1 grid's headers become selectable widgets and
  the sheet's own paint goes EMPTY). **F5 (with F2 folded in) LANDED 2026-07-17** — §9.1's "everything a
  widget" bullet is the shipped form. **F1 scroll LANDED 2026-07-17 too** (sheet-owned `viewOriginCol/Row`
  over a 26×100 logical sheet, wheel + keyboard scroll-follow, viewport materialise/recycle with the
  hidden-rich-cell exemption — §13 retain-and-remount extended to scroll; origin-0 render byte-identical,
  zero recaptures). **And F4 widget-entry cells LANDED 2026-07-17** (the §9.1 kind-of-entry metadata as
  the persistent `widgetEntry`: drop a desktop widget INTO a cell / drag it back out — see the §9.1
  note). **And F6 resizable viewport LANDED 2026-07-17** (owner-initiated, plan §3-F F6: the viewport
  DERIVES from the window-granted extent — a bigger window shows more of the logical sheet with
  PARTIAL edge cells, backdrop past the sheet edge, the default open size byte-identical; scroll
  clamps/follow use full-cell counts so the overlay editor never mounts on a clipped cell).
  Only F3 (the "operate" menu) remains, cold-executable in the plan.

This spec defines ONE dataflow engine that serves two clients: the existing
**patch-programming** circuits (widgets wired by connections) and the upcoming
**spreadsheet** app (cells wired by named references). It records what was decided; §12
lists the alternatives that were considered only briefly, and §13 the points deliberately
left open.

---

## 1. Core model

**An edge means: "when this changes, that must react."** Circuits declare edges by drawing a
wire; sheets declare them by naming a cell in a formula. Same fact, two gestures — so one
engine sees only nodes and edges.

Node roles:
- **dataflow source** — anything that can change independently of formulas, and that
  *transduces its private phenomenon into staleness markings*: an input-driven widget (a
  slider transduces mouse movement), a time source (transduces the passage of time, §6), an
  edited cell (transduces keystrokes).
- **computing node** — a node with a recompute thunk: a cell with a formula, a calculating
  patch node.
- **sink** — an application of a value onto a plain widget property (`setText`, `setColor`).
  A sink can simultaneously be a source with its own outgoing edges (e.g. a slider driven by
  the batch that also drives others) — this is expected, not an anomaly (§5).

## 2. Edges live locally; the engine owns only a derived index

- A **wire** is stored on the widget that owns it — one `WireSpec` record in the widget's
  ordered `wires` list (made and cut by its `Wiring`), so one widget may hold several (connector plan §P4). This storage
  survives.
- A **reference** is stored in the formula text of the cell (discovered by identifier scan,
  §9.2).
- The engine keeps a **derived, disposable index** of all edges (forward + reverse
  adjacency), rebuilt on load, on copy, on wire creation/removal, on formula commit. For a
  copied or restored subtree the rebuild happens as it JOINS the world: `Widget._addNoSettle`
  has every widget in the subtree declare the edges it brings (`Widget._declareDataflowEdges`): its
  wires' (`Wiring.declareEdges`, the forward edges and a tracking control's reverse one) and, for a
  calculating node, its formula's time edges. The add makes the declaration because only
  the add root hears `_reactToBeingAdded`, and no fire makes it later: a fire derives no edge (one
  that did could serve only a widget changed at event time, and a widget driven by a wire fires
  inside a pass). A wire list that changes while a pass walks the index is held by the engine and
  mirrored as that walk ends: the index stands still under the walk, and the wire has its edge for
  the next pass of the same drain.

**Rationale (decisive):** widget-stored references already survive both structure-copy
mechanisms for free — duplication (the `Duplicator` engine, `src/duplication/`, remaps
in-structure object references and keeps external ones) and serialization (`src/serialization/` encodes in-structure
references as `{"$r": n}` and world-singleton references as well-known keys `{"$wk": …}` —
see `docs/architecture/serialization-duplication-reference.md`). A centrally-owned edge list would break
every duplication/save of a wired structure. Corollary: duplicating a circuit or a sheet
needs no engine fix-up at all; the engine re-reads and re-indexes. This mirrors the existing
house pattern of deriving load-order by scanning class sources
(`dependencies-finding.coffee`).

The engine itself is a plain delegated collaborator, `world.dataflow` (`DataflowEngine`),
`keptByReferenceOnDeepCopy: true`, and a `"dataflow"` entry in `WellKnownObjects`' table for the
serializer — the
`MacroToolkit`/`WidgetFactory` pattern: a cohesive responsibility delegated out to a plain collaborator
([`widget-authoring-guidelines.md`](../architecture/widget-authoring-guidelines.md) §16).

## 3. The two verbs, and what travels

Mirroring layout's `_invalidateLayout` / `__markForRelayout` split:

- **`markStale`** — the public, policy-aware verb sources call. Self-routing (dual-mode):
  during a dataflow drain it demotes to the bare atom; outside a drain it either runs a
  per-event mini-pass (if reached via a `firesPerEvent` wire, §4) or pools.
- **`__poolStale`** — the bare atom: push the node into the **stale pool**, nothing else.

**Notifications carry no values.** Values are **pulled** from the nodes at recompute time.
This is load-bearing three times over: pooling is lossless (ten markings of one source
collapse to one; the pull reads the latest value), per-cycle batching needs no merge logic,
and multi-source events need no token/freshness protocol.

### 3a. Value changes vs non-value changes

`markStale` means **"my VALUE changed"**, and a node has exactly one value (a widget's is its
principal pin — `Widget.dataflowValue` → `exportedValue()`). But an object has many properties,
and a consumer may watch one that is *not* the value: a menu row showing a text's font, its
soft-wrap state, a wire's `firesPerEvent` policy. Announcing those with `markStale` would fire
the node's **wires**, re-delivering the unchanged principal value — inert for an ordinary value
pin (the target's equal-value cutoff stops the traversal) and a **cascading force-fire** when the
target pin is `bang`. So there is a second announcement, and an edge declares which it listens to:

| | meaning | fires |
|---|---|---|
| `markStale node` | my VALUE changed | every out-edge |
| `markNonValueChange node` | a property that is not my value changed | only `firesOnAnyChange` edges |
| edge opt `firesOnAnyChange` | my consumer **re-reads** the producer rather than receiving its value | both announcements |

A reflected menu row is the shape: it ignores the delivered value entirely and re-reads through
its own `readerName` (§P7 of `../archive/connector-ubiquity-and-reflection-plan.md`). Wires leave
the flag false and stay value-only. `markNonValueChange` is **dark** unless the node actually has
a re-reading subscriber — its callers are ordinary property setters. It delivers nothing that pass whether or not
anything is wired INTO the node: a non-computing node seeded only by it, into which no producer reacted that pass,
has not changed its value — sink or pure source alike — so its wires stay silent and the drain records no value for
it. A value it moved without a fire reaches its wires at its next visit that reads its value: a fire of its own, a
delivery into it, a re-read of what it tracks. A computing node so seeded still recomputes, and fires every out-edge
if its output differs from the one last recorded (a copied or loaded node has none). A value mark **supersedes** a
non-value one raised earlier in the same frame, in either order.

⚠ Because a wire is not the only kind of out-edge a producer can have, re-wiring a controller
drops its **wire** edges only (`_removeOutgoingWireEdgesOf`); an edge whose consumer merely
re-reads the producer is not the re-wirer's to revoke.

## 4. Delivery: two lanes, one pass algorithm

Per-wire policy **`firesPerEvent`** (default `false`), set from the wire's menu:

- **Pooled (default):** `markStale` adds to the stale pool. Once per cycle, the drain
  station runs (§4.1). Ten drag events + a tick in one frame ⇒ one recompute batch, using
  final values.
- **Per-event (`firesPerEvent: true`):** `markStale` runs a synchronous **mini-pass**
  inside the event, scoped to that wire's downstream, applying sinks within the event's own
  in-place settle. This preserves legacy connection call-stack shape and serves genuinely
  event-hungry consumers (counters, bang-driven patches). Mixed fan-out is per-wire: one
  slider can feed a per-event counter and a pooled label, each with its own semantics.
  ⚠ This lane is **STILL DEFERRED** (the deviation at the top of the file): the per-wire flag
  rides the edge record and the wire's menu toggles it, but delivery POOLS regardless — so this
  bullet describes what lands the day the scoped mini-pass is built, not what runs today.

On screen the lanes are indistinguishable (paint happens once per cycle); per-event buys
side-effects-per-event and read-your-writes within a frame, at N× the evaluation cost.

### 4.1 The drain station in `doOneCycle`

```
_playQueuedEvents                        ← per-event mini-passes run in here, inside their events
_runChildrensStepFunction                ← stepping: time sources mark themselves stale
dataflow.recalculateDataflow             ← drain the dataflow stale pool (this spec)
storageSorter.drainPendingSort           ← bin/shelf eager-sort drain (unrelated pool)
_drainPendingFractionalBookkeepingSeeds  ← fractional-bookkeeping drain (unrelated pool)
recalculateLayouts                       ← layout's end-of-cycle flush
hand hover re-sync                       ← reads SETTLED geometry (moved after the flush, 2026-07-04)
_repaintDamagedRects                     ← paint
```

- **After stepping**, so this frame's ticks join this frame's batch.
- **Before `recalculateLayouts`**, so sink applications feed this frame's settle and paint
  (running after layouts would reintroduce the one-cadence-lag bug class).
- **Two more drain stations sit between the two**, both dark-cheap and both draining
  unrelated pools: `storageSorter.drainPendingSort` (bin/shelf eager sorting) and
  `_drainPendingFractionalBookkeepingSeeds` (fractional-bookkeeping seeds). Both run
  *after* `recalculateDataflow`, and neither marks anything dataflow-stale, so they
  neither feed nor disturb this spec's drain.
- Since the hover re-sync moved after the end-of-cycle flush
  (hover-resync-after-flush, 2026-07-04), it reads the settled fixed point that paint
  reads — which automatically includes dataflow-driven geometry changes, with no
  dataflow-specific handling needed.

### 4.2 One recompute pass

1. Take the stale set; compute its downstream closure via the index.
2. Order it topologically (strongly-connected components condensed; within an SCC,
   propagate from the entry node, §7).
3. Recompute each affected node **at most once per pass**, pulling current input values.
4. **Equal-value cutoff:** a recomputed value that `equals` the old one marks nothing
   further stale. (Force-fire exempts this, §8.)
5. Apply sinks via the **connector lane** (`_<action>Connector` variants) or bare
   mutators — never the public self-settling setters. Settle mechanics (verified
   2026-07-05): a connector JOINS an enclosing settle but OPENS one when it is a
   cascade's first hop (`_settleLayoutsAfterOrJoinEnclosingPass`; check-layering's
   settle-tier whitelist) — so the engine opens ONE settle around each pass's
   interleaved recompute+apply and every connector application joins it: the same
   first-hop-owns-the-settle shape today's event cascades use, transplanted to the
   drain. Pure repaint sinks (`_changed()`-only) need no settle; residual layout dirt
   still lands in the `recalculateLayouts` that follows.

## 5. Re-entrancy during the drain

New staleness *while draining* is legitimate and expected — sink-onto-source coupling,
presenter lifecycle hooks, and (uniquely here) **user formula side effects**, which create
edges the index cannot see. Policy, adapted from the layout system's discipline:

- **Demote, don't throw:** during a drain, ALL marking — including via `firesPerEvent`
  wires — degrades to `__poolStale`. One drain at a time; `recalculateDataflow` re-entered
  throws (guard flag `_recalculatingDataflow`).
- **Drain until quiet:** if the pool is non-empty after a pass, run another pass (fresh
  visit-once set). The equal-value cutoff makes convergent feedback stop naturally.
- **`DATAFLOW_NONCONVERGENCE`:** a never-fire pass-count assert (generous cap, measured
  expectations documented: 1 pass typical, 2 for sink-onto-source chains) converts a
  genuinely divergent side-effect loop into a loud, attributed error instead of a frozen
  frame loop.
- **Throwing formulas:** a formula that throws mid-pass has its cell **force-resolved to an
  error value** (§9.6) so the drain cannot spin on it; the exception detail is stashed and
  reported on the error console outside the drain (the layout catch's pattern, upgraded:
  spreadsheets can show the error as a value instead of hiding the offender).
- **One-way coupling:** dataflow may generate layout dirt; layout code must never generate
  dataflow staleness — that direction keeps a hard throw (arranges are engine-owned and
  sworn non-notifying).

Convergence is a *verified property of the constraint set* (pure recomputes §9.5,
equal-value cutoff, visit-once, per-client cycle policy) — not a structural guarantee;
hence the assert stays and pass counts are instrumented from day one.

## 6. Time sources (no "volatile" concept)

`SecondsSource` and `FrameSource` are world-level dataflow sources whose private transducer
is the stepping loop: they register in `world.steppingWdgts` (at `fps: 1` / `fps: 0`) **only
while they have subscriber edges**, and their `step()` does exactly one thing: `markStale`.
Formulas never read the wall clock; the bindings `seconds` / `frame` (§9.2) are edges to
these sources, and their values are pulled from the world's one-timestamp-per-cycle
(`WorldWdgt.dateOfCurrentCycleStart`) and `WorldWdgt.frameCount`. Consequences: every cell
in a batch sees the same instant; tests mock/scribble one object; deleting the last
`frame` formula makes the 60 Hz ticker cease to exist.

A clock *widget* in a cell is the same thing with a face: a time source that also paints.

## 7. Cycles: detect centrally, decide per client

The index knows the whole graph, so loop detection is engine machinery; the policy is the
client's:

- **Circuits:** loops allowed — the visit-once-per-pass rule walks a ring exactly one lap
  from the node where the change entered and stops where it began (the °C↔°F converter is
  the acceptance test; it must keep its current behavior). On a ring the entry decides the
  RESULT, so a pass with several marks on one ring enters where a VALUE change entered: the value
  seeds lead the walk (event order), the non-value announcements (§3a) follow. An announcement
  asks re-readers to re-read; it is not a change entering the ring, and a lap started there has
  them re-read state the value change is about to overwrite. The shape is a tracking pair:
  entering at the announcement would lose a press on a scrollbar's track whenever it drains in one
  cycle with the hover that fattens the bar. The diagnosis is in
  `../../../Fizzygum-tests/DETERMINISM.md` §3j.
  **A ring takes ONE EDIT per pass.** Two edits on one ring walked by one lap would each travel
  only as far as the other, so the result would depend on whether load drained them in one cycle
  (a bind's earlier edit winning; the °C↔°F ring left contradicting itself). So the pass keeps the
  EARLIEST edit of each ring (two seeds share a ring when each reaches the other inside the pass's
  closure) and holds every later one for the next pass of the SAME drain, untouched, as a barrier
  meanwhile: nothing in the pass reaches or writes into it. The drain then performs exactly the
  separate-cycles sequence, in event order — measured equal to it on a bind, on the six-stop
  converter (two and three edits) and on a viewport's two scrollbars, which write DIFFERENT pins of
  one consumer and so defeat any rule that only picks an entry. An EDIT is a value mark that is not a
  new wire's on-connect offer (`duringWireConnection`, §8): building a circuit marks every stop at
  once, and a stop like a calculator node has no value of its own yet to offer.
- **Sheets:** a formula commit whose edges would close a loop is **rejected at commit**;
  the cell gets a `#LOOP` error value. (A per-sheet capped-iteration mode can be layered on
  the same SCC machinery later.)

## 8. Client: patch programming (migration)

- Edges derive from the owner's `@wires` list; the "Connect to" menus and wire storage are
  unchanged in kind. `firesPerEvent` is a per-wire property (a `WireSpec` field) with a menu toggle
  on that wire's own row.
- **A reciprocal BIND is two ordinary wires and nothing else** (connector plan §P2) — no bind record,
  no bind attribute on an edge, no engine involvement. The `Bind ⇄` gesture makes both at once; a pair
  wired by hand in two gestures is the same thing. Termination is the cycle machinery already
  specified in §7 (visit-once, the equal-value cutoff, and the echo drop of §1.13 for the node being
  applied into), measured at one lap — the same guarantee the six-node °C↔°F ring relies on.
  ⭐ Because a wire delivers the producer's PRINCIPAL value (§9.3), a bind is necessarily
  **principal ⇄ principal**: the two granularities at which a relationship can be two-way are the
  NODE (a pair of wires) and the PIN (a wire plus a `firesOnAnyChange` re-read, §3a), and a binding of
  one widget's value to some *other* property of another is the second, not the first.
- The multi-input freshness gate (`allConnectedInputsAreFresh`) is **replaced** by
  any-input-marks-stale + pull-the-rest — this fixes the standing deadlock where a node with
  two independently-sourced inputs never fires. If a store-without-firing inlet is ever
  needed, it becomes an explicit **cold edge** attribute (updates the stored input, doesn't
  mark stale) — strictly more expressive than the gate.
- **`bang`** becomes a **force-fire** marking (stale-with-force: propagates despite the
  equal-value cutoff). `reactToTargetConnection` becomes "mark stale+forced on edge
  creation", made inside `world.dataflow.duringWireConnection` so the engine records it as a new
  wire's on-connect offer rather than an edit (§7's one-edit-per-ring rule).
- **Tokens retire last.** Strangler order: (1) engine lands serving the spreadsheet;
  (2) patch programming ports as the second client (edge-deriver over `@target`/`@action`,
  sinks via the connector lane), with connection setters accepting-and-ignoring the token
  argument during transition; (3) `_acceptsConnectionToken` and the token threading are
  deleted. If (2) stalls, the honest boundary remains: two engines, connections at the
  sheet's edge. **LANDED (Phase 6, 2026-07-06):** (1) = Phase 1, (2) = Phases 6a–6c behind a
  kill-switch, (3) = Phase 6d — the two engines are now ONE; `connectionsCalculationToken` and
  `world.dataflowWiresEnabled` are gone from the tree (0 matches).
- Expected test impact: final frames identical for DAG circuits and for the ring (visit-once
  emulates token termination); intermediate frames may shift ⇒ possibly a few SystemTest
  screenshot recaptures, per the usual rules.

## 9. Client: spreadsheet

### 9.1 Shell and grid
- App shell: `WindowedApp` subclass + a content `*Wdgt` in a
  `FrameWdgt` (the `DegreesConverterApp` shape).
- Columns lettered, rows numbered. **Sparse model**: a dictionary keyed `"A1"`; a cell
  record holds `{source, kind-of-entry metadata}` plus derived state
  `{formula, value, presenter}` (derived state is rebuildable, never serialized —
  same philosophy as the engine index). *(The kind-of-entry metadata LANDED as F4's
  persistent `widgetEntry`, 2026-07-17: a dropped desktop widget IS the cell's value — blank
  source, recompute entry-first, lifecycle owned by the drop / edit-commit / drag-out
  gestures; plan §3-F F4.)*
- **Painted chrome, widgetized contents** *(as originally designed; SUPERSEDED by Phase 8 — see next
  bullet)*: the sheet widget's appearance paints gridlines, headers, and plain text/number values
  directly; a live child widget (the **socket**) exists only for cells that hold/present rich widgets
  or are currently selected/being edited. This sidesteps the framework's lack of widget virtualization
  (paint is already clipped; layout and memory stay bounded). Hosted in a `ViewportWdgt`.
- **Widgetized viewport over painted chrome** *(Phase 8; itself SUPERSEDED by F5 — see next
  bullet)*: the sheet paints only the chrome (gridlines, headers, selection); every VISIBLE cell is a
  real `CellWdgt` child that renders its own value (painted scalar text, or a hosted value-widget /
  presenter). Widget count is bounded by the VIEWPORT, not the sparse model (an off-screen cell is a
  live node with NO widget; scroll — F1, landed 2026-07-17 — materialises/recycles the viewport's
  cells, hiding-not-destroying the widget-VALUED ones) — so this is NOT
  open-ended widget virtualization, just the standard bounded-viewport trick. The `CellWdgt` is the
  Phase-4 socket generalised to every cell.
- **Everything a widget; the sheet paints NOTHING** *(F5, landed 2026-07-17; the page edge below is the one
  exception since the UX arc; plan §3-F receipts)*: the headers become `SheetHeaderCellWdgt`s (toward future column/row selection), the
  data cells live in a transparent `SheetCellsPanelWdgt` (a `PanelWdgt` subclass; its bounds-clipping
  crops F6's partial edge cells — pre-F6 it was only the F1 viewport's standing guard), and every widget
  paints its own fill/edges/label/value — the selection
  ring is the selected `CellWdgt`'s own paint (drawn fully inside; the one recaptured pixel change),
  the overlay editor is the editing cell's child (F2), and the sheet keeps model/selection
  state/keyboard + the shared edge-stroke helper. Pixel law: per-widget TOP+LEFT edge ownership; the
  grid-coloured edge strokes before the dark edge (dark wins crossings); nobody strokes right/bottom;
  no data-background fill (the backdrop shows through, as always).
- **The sheet as a page, with a formula bar and a zoom** *(the UX arc, 2026-11-04 — `docs/archive/spreadsheet-ux-plan.md`,
  owner rulings R1–R13)*: the sheet is a PAGE in its window (the page gutter; its own 1 px edge, the one thing it
  paints, over its children); a FORMULA BAR across its top (the selected cell's address, its source, an error's
  message, the zoom control; chrome, never zoomed) where a cell can also be edited; its sizes (rows 36, columns 104,
  text 16 at 100%) times a ZOOM factor, a re-layout and never a picture scale; a click anywhere in it focuses the
  SHEET, and the editing tools act on its selected cell's style, held as the cell record's document-state
  `format`; Enter/Shift+Enter/Tab/Shift+Tab commit and move, Delete clears and keeps the format; left-aligned text
  spills into empty neighbours; its own toolbar (`SheetToolbarWdgt`); "Sheets Maker" on the desktop.
- Layout discipline: the `StretchablePanelWdgt` pattern — immediate `_apply*` mutators
  inside `_reLayout`, bulk child moves inside one `@_repaintAsOneUnit =>` block (the
  self-covering damage-coalescing unit).
- **No structural row/column insertion/deletion in v1** (named references break under it;
  reference-rewriting is a known scope sink, deliberately deferred).

### 9.2 Formula language: everything is CoffeeScript
A cell's content IS CoffeeScript source ("Alternative B" — chosen). `42` is a number,
`"total"` a string, `A1 * 2` a formula, `new Color 255, 0, 0` a Color, `new SliderWdgt` a
widget. No marker syntax.

- **Commit** compiles once via `compileFGCode`; the compiled function is cached (recomputes
  never re-compile). A source that doesn't compile yields a syntax error value (§9.6).
- **Identifier scan** (the house regex-scan idiom) binds, as function parameters:
  cell-shaped names (`A1`, `B2` — these also become the cell's edges), known
  `FormulaHelpers` names, and the time bindings `seconds` / `frame` (edges to the time
  sources, §6). One scan discovers dependencies, helper bindings, and tick subscriptions.
- Formulas evaluate with full world access, no sandbox — consistent with the framework;
  side effects are legal and handled by §5.

### 9.3 Values, exported values, and references
- A reference yields the referenced cell's **value**.
- If that value is a **Widget**, the reference yields the widget's **exported value**
  instead: `Widget.exportedValue()` — the value of the widget's **principal pin**, named by
  its `principalPinLabel` and read through that pin's declared getter
  ([`../architecture/widget-authoring-guidelines.md`](../architecture/widget-authoring-guidelines.md)
  §11). A widget that names no principal pin exports nothing, and the reference then yields
  the widget itself. Six classes name one today: `SliderWdgt` (`value`), the `StringWdgt`
  family (`text`), `StringFieldWdgt` (`value` — a READ-ONLY pin, nothing can drive it),
  `ColorPickerWdgt` and `PaletteWdgt` (both `picked color`), and `SwitchButtonWdgt`
  (`shown button`). A widget whose exported value is not a pin at all overrides
  `dataflowValue` instead (a patch node's `@output`).
- The cell **socket** is the two-way boundary adapter: it mounts the presenter/widget, and
  it is the connection target that interactive widget-sources (slider, picker, clock) fire
  into — each firing is a `markStale` on the cell.

### 9.4 Presentation: classify → present
Fallback chain, evaluated per recompute (so a cell's type may change freely):
1. value is a Widget → **it presents itself** (mounted live in the socket);
2. value answers **`cellPresenter()`** → use the returned widget (knowledge lives on the
   value's class — live-editable via the meta system; e.g. `Color.cellPresenter` returns a
   `RectangleWdgt` with `setColor`);
3. otherwise → text presenter of `toString()`.

The presenter is **one-way glass**: downstream never sees it. Editing a cell swaps the
presenter for the source text (the patch node's formula/output split, collapsed into one
cell).

### 9.5 Operations: the algebra is the value classes' method set
- Operations on values are **methods of the value classes** (`Color.mixed` — promoted from
  its currently-unused status; `lighter`/`darker` as new Color methods) — automatically
  exposed to formulas, discoverable, and **live-extensible** (a method added to the class
  through an inspector on it is available to the next recompute, since formulas compile from source).
- An optional **`FormulaHelpers`** veneer provides free-function style (`mix A1, B1`),
  bound by the identifier scan; helpers delegate to methods.
- An **"operate" menu** on a cell enumerates the value class's methods via the meta
  system (mirror of the pin-declaration introspection menus, `Widget.pins`) and writes
  formula text into a new cell. Its row in the cell's menu is a submenu row: labelled plain
  "operate" and built with `opensSubmenu: true`, which draws its chevron (never a typed arrow).
- **Purity law (normative):** operations used in formulas return new values and never
  mutate the receiver. `Color` is now officially immutable-and-cached (`Color.create` LRU
  shares instances; deep copy returns the same object; serialization emits a compact record
  restored through `create`) — mutation would corrupt colors world-wide. New value classes
  joining the algebra follow the same immutable pattern (with a compact serialized form per
  `docs/architecture/serialization-duplication-reference.md`). Enforced by convention first; defensive
  `deepCopy` on handoff is the documented fallback if it ever proves fragile.

### 9.6 Errors are values
A failed computation (`#SYNTAX`, `#ERR` + message, `#LOOP`) *is* the cell's value: the cell
is settled (the drain moves on), the presenter shows the error badge, references receive
and propagate error values. Stack-trace detail goes to the error console outside the drain.

### 9.7 Ticking cells: performance provisos
Per-second cells are trivially cheap. Per-frame (`frame`) cells are supported with three
normative constraints: (1) compiled-formula caching (§9.2); (2) **ticks repaint, never
re-layout** — fixed cell geometry, `_changed()` not `_invalidateLayout`; (3) cost is linear
in the affected subgraph — instrument it, and on overrun skip to the next frame (the
stepping loop's existing skip-don't-catch-up stance).

## 10. Determinism & testing

- Rendering stays a pure function of the event stream: all time enters through time
  sources (mockable, macro-scriptable); formulas cannot read wall clock; batches see one
  timestamp.
- Frame-driven cells are excluded from pixel assertions unless the macro drives synthetic
  ticks.
- Instrumentation from day one: recompute-pass counts per drain with documented expected
  peaks, in the spirit of the layout system's measured-convergence posture.

## 11. Implementation order

Detailed, cold-executable plan with phase ledger:
**`docs/plans/dataflow-engine-implementation-plan.md`**.

1. ~~Nomenclature plan executes~~ — done (the `*DeferredSettle` rename landed).
2. Engine core + spreadsheet v1 (sparse grid, CS formulas, Color as the first non-scalar
   value, classify→present, errors-as-values) — plan Phases 1–3.
3. Interactive-widget cells + time sources — plan Phases 4–5.
4. Patch-programming port (strangler, §8), token retirement — plan Phase 6.

## 12. Alternatives considered (brief)

- **Pure push (extend the token cascade):** rejected — the all-inputs-fresh gate deadlocks
  on independently-sourced inputs, and fixing it requires per-event reachability, i.e. a
  central graph anyway; unordered firing also glitches diamonds.
- **Pure pull (demand-driven, recompute-on-display):** rejected — re-adds push at both
  boundaries (widget sources in, sink connections out), and lazy evaluation at paint time
  conflicts with the determinism contract.
- **Centrally-owned edges:** rejected — breaks deep-copy/serialization of wired structures
  (§2).
- **Formula marker (`=` prefix / structural cell kinds):** everything-is-CoffeeScript
  chosen; `=`-prefix may return later as pure *entry sugar*, and structural
  `{kind, source}` storage remains compatible with it.
- **Sheet self-stepping for "volatile" cells:** rejected in favor of time sources — the
  sheet never polls; sources always tell (§6).
- **Defer-mid-drain staleness to next frame:** rejected — paints an inconsistent world
  (one-cadence lag).
- **Per-sheet engine instances:** one world-level engine chosen (the sheet-as-dataflow-hub
  story: wires may cross the sheet boundary in both directions); per-sheet partitioning
  remains a possible internal optimization.

## 13. Open questions (decide at implementation time)

- ~~Placement of the drain relative to the hand's enter/leave re-check~~ — resolved
  upstream: the hover re-sync now runs after `recalculateLayouts` (§4.1), so the drain
  slots directly between stepping and the layout flush.
- Range syntax (`FormulaHelpers` functions vs a light preprocessor — the fizzytiles
  `LCLCodePreprocessor` is precedent) and aggregate operations.
- Per-event mini-pass downstream scoping fine print (per-wire vs per-source).
- Presenter lifecycle: reuse-and-update vs rebuild per recompute (matters for interactive
  presenters keeping state).
- Ergonomics of plain-label entry under strict CoffeeScript (quoting labels), and whether
  `=`-entry sugar ships in v1.
- Whether any patch idiom actually needs cold edges (§8) before building them.
- Read-your-writes for scripts/macros reading cells mid-cycle (settle-on-read vs accept
  cycle granularity).
- Node identity naming for copied sheets/cells in the engine index.
- Widget-valued cells across save/load: the serialized tree carries the MOUNTED widget
  (the socket's child), while recommit-on-load rebuilds cell values from source — a naive
  recompute would REPLACE the restored widget with a fresh instance, discarding its
  runtime state (a moved slider's position). Re-mount the restored widget vs
  recompute-and-replace: plan Phase 4 decides and documents.
