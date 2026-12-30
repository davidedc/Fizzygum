# How the Fizzygum layout system works

**What this is.** The durable, present-tense reference for how Fizzygum computes widget geometry: the per-frame
cycle it lives in, the settle discipline that keeps it sound, the sizing model it applies, and the invariants the
build and the runtime enforce. Written to be picked up cold. It points rather than duplicates:

- naming tiers (the `_`/`__` scheme, the geometry-apply 2×2, the notification grid) → `docs/architecture/layering-naming-convention.md`
- the build-time gates and run-time censuses → `docs/architecture/lint-and-static-checks.md`
- integer placement policy, the back-buffer caveat, the plane-local vs `screen*` two-vocabulary law → `docs/architecture/integer-pixel-placement-and-sizing.md`
- the scrolling-container family (the viewport chrome composite, the plane role, `scrollPolicy`, the scrolled-content contract) → `docs/architecture/viewports-and-planes.md`

**The one principle everything below is a corollary of.** Layout is a *pure function of the event stream and the
final geometry* — never of wall-clock timers, frame counts, or intermediate passes. A widget **measures** (no side
effects), then **arranges** (applies geometry once); a settle-time up-edge does any container re-fit. That purity is
what makes the pixel-exact SystemTest suite deterministic.

---

## 1. The world cycle

`WorldWdgt.doOneCycle` (`src/WorldWdgt.coffee`) runs every frame, in four phases. The stations named here are the
ones layout drives or is driven by; `doOneCycle` runs others (macro-step pacing, the end-of-cycle pixel-read seam,
the budgeted source-compile station) that are outside this doc's scope — read the method rather than treat this as
the whole cycle:

- **(a) surface deferred errors** — the IN-WORLD error console for the errors the *previous* cycle's repaint and
  settle caught (`_showErrorsHappenedInRepaintingStepInPreviousCycle`, `_showLayoutErrorsFromPreviousCycle`),
  because the console cannot be built inside either pass. The console LINE of each caught error is not deferred:
  every catch (a settle's, a paint's, a step's, an input event's) writes its gated line where it catches, so a
  consumer that never sees another cycle still sees it.
- **(b) input + stepping** — `_playQueuedEvents` drains the *whole* event backlog this frame, returning only at a
  future-timed event or at one that must wait (`InputEvent.waitsBeforeProcessing`: a drop that would stamp text whose
  glyph atlas is not in yet), which it keeps, with every event behind it, for a later cycle; then the test replay, `progressFramePacedActions` (the frame-paced source-batch fetch that
  brings a lazy part in) and `_runChildrensStepFunction` (animation: each stepping widget on the world or the hand); then
  `_keepEditingOnScreenNoSettle`, which keeps editing true to what the events and steps left on screen (an edit
  whose text left the screen ends, and a move of where the editor focus stands is announced, for the dataflow
  drain right after it to carry to the toolbars).
- **(c) the settle block** — the drains, the geometry settle, and the two reads that must see it:
  `world.dataflow.recalculateDataflow()` (`src/dataflow/DataflowEngine.coffee`) · `storageSorter.drainPendingSort()` ·
  `_drainPendingFractionalBookkeepingSeeds()` → **`recalculateLayouts()`** →
  `hand.reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges()` (`src/ActivePointerWdgt.coffee`), which
  reads the *settled* geometry paint will read → `_drainPendingFractionalReRecords()`, which re-records against
  that same settled geometry.
- **(d) overlay reconcilers + paint** — `pinouts?.reconcile()`, `_deriveHighlightRecords()` (the highlights as
  records filed under the widgets that paint them, no widget made),
  `_updateEditorSelectionOverlay()`, `addDragAffordanceWidgets()`, `reconcileToolFeedback()` (a held tool's
  declared feedback, in one ephemeral widget), `reconcileToolTip()` (the tip a pointer's rest has earned, in
  one more), then **`_repaintDamagedRects()`** repaints the
  damage rectangles of an already-settled world.

**Four drain stations, one-way coupled.** Phase (c) opens with three cheap value/bookkeeping drains before the
geometry one: `recalculateDataflow` settles VALUES, `storageSorter.drainPendingSort` reclassifies bin/shelf
residents (which may dirty real layout), `_drainPendingFractionalBookkeepingSeeds` fills the `__add` fraction seed
(bookkeeping writes only) — then `recalculateLayouts` settles GEOMETRY. The coupling is **one-way for VALUES —
dataflow may dirty layout, and layout may never mark a value stale** — which is why dataflow runs *before* layout: a
formula/connection that writes a widget's text feeds this frame's geometry settle and paint.

⚠ **The one narrow exception, and why it is not a hole.** A layout station may announce a **non-value** change
(`markNonValueChange`), which wakes only the `firesOnAnyChange` edges — consumers that RE-READ the producer rather
than receive a value. `ScrollIndicatorHostWdgt._reLayoutScrollbars` makes it, telling whatever tracks it that its scroll
geometry settled, so any number of scrollbars follow it rather than the two it holds fields for; and a text's
style and placement writers make it when an arrange reaches them (a frame re-weighting its title, an axis
aligning its labels), telling the menu rows that tick on that state. (A tool
cell's announcement that its tool's active state may have moved, `GlassBoxBottomWdgt.noteItemStateChanged`, is
raised from the dataflow station or from input, never from an arrange: a toolbar tells its cells whenever what
its tools show may have moved — the editor focus, its style or mode, the person's hand, the holder it works for —
`ToolbarWdgt.noteToolStatesChanged`.) This cannot
re-enter the value settle (nothing is marked stale, no value is pulled) and it cannot loop (the announcement is
dark unless someone re-reads, and re-reading marks nothing). What it costs is a cadence: an announcement raised
*inside* `recalculateLayouts` has missed this cycle's dataflow station and is drained by the next one.
⭐ **Measured, not assumed:** that lag is **zero frames for anything a gesture drives**, because `doOneCycle` plays
INPUT before the dataflow station — so a wheel/drag/track-click scroll announces itself in time for the same
cycle's drain — and **exactly one frame** only for a change originating inside the layout pass itself, where
nothing is in motion. See `docs/archive/connector-ubiquity-and-reflection-plan.md` §P8 "As landed".

(The dataflow engine has its own spec; see `docs/specs/dataflow-engine-spec.md` and `src/dataflow/CLAUDE.md`.
This doc covers only the layout station.)

**Paint reads layout but never schedules it.** The events→settle→paint boundary is the load-bearing invariant:
events fix layout step-by-step, the end-of-cycle settle drains the rest, then `_repaintDamagedRects` paints. There is no
caret step in `doOneCycle` — a caret move self-settles its scroll-follow in-place during its own event, and paint-time
caret work is the *inert* re-sync `CaretWdgt.justBeforeBeingPainted → _adjustAccordingToTargetText`, which schedules no
layout. The "paint never schedules layout" boundary is enforced by a dynamic gate (see §7).

---

## 2. The settle discipline

Geometry is stateful, so the engine forbids the one failure mode that makes stateful layout unmaintainable: a
mutation re-entering the machinery that is mid-way through applying it. Three tiers, and **mixing them throws**.

### 2.1 The three tiers

- **Public self-settling wrappers.** Every public geometry/structural mutator is shaped
  `@_settleLayoutsAfter => @_<name>NoSettle(…)` — a thin wrapper over a non-settling core. `Widget._settleLayoutsAfter`
  (`src/basic-widgets/Widget.coffee`) sets `world._inLayoutMutation`, runs the core, then runs `recalculateLayouts()`
  **exactly once** before returning. So each public call leaves the world settled on return. The pure-geometry setters
  are `setBounds`, `moveTo`, `setExtent`, `setWidth`, `setHeight`; the structural entry point is `add` (over an
  `_addNoSettle` core). The same wrapper backs structural mutators — `close`, `destroy`, `fullDestroy`,
  `collapse`/`unCollapse`, `createReference`, `setMaxDim`, `_buildAndConnectChildren` (defined per-subclass), … — each
  over a `*NoSettle` core.

- **Immediate (geometry) mutators only mutate.** The `__commitExtent` / `_commitBounds` / `_applyExtentBase` /
  `_applyMoveByBase` family sets `@bounds` and **never** schedules layout. The `_apply*Base` members repaint; the
  `__commitExtent`/`_commitBounds` leaves are silent bottoms (no repaint, no self-relayout — the calling arrange
  already owes both). Inside an *arrange* a container applies its own geometry through these non-notifying twins, so a
  settled container never re-dirties itself.

- **Off-settle code records intent, never applies.** An event handler that is not inside a settle schedules layout via
  `_invalidateLayout()` (which climbs to the parent) or records a `@desired*` and lets a public flush drain it — never
  a synchronous `_reLayout`.

**Internal callers use the cores, not the wrappers.** Other product code and gesture streams call `_<name>NoSettle`
directly; calling the public wrapper mid-sequence would flush early and re-order deferred work.

### 2.2 The throws are the enforcement

Clean layering here is a *checked* invariant, not a convention. Two runtime tripwires guard it:

- `_settleLayoutsAfter` **throws** the moment a public setter is reached on an *attached* widget while a
  settle/pass is already open (`world._inLayoutMutation` or `world._recalculatingLayouts`).
- `_invalidateLayout` **throws `FLOWRULE_VIOLATION`** if an immediate mutator tries to schedule layout mid-pass.

Plus the build-time layering lint (`buildSystem/check-layering.js`) catches the name-recognizable offenders before
they can run. Together they make "public self-settles once; low-level code never schedules layout" a property the
build and the runtime *verify* (rules and predicates: `docs/architecture/lint-and-static-checks.md`). The motivation
is a real recursion/hang, not purity: a container that re-invalidated itself mid-pass once made the convergence loop
(§3) never terminate.

### 2.3 The orphan defer and the connector lane

`_settleLayoutsAfter` has two sanctioned exceptions to the throw:

- **Orphan defer.** If the receiver is detached from both world and hand (`TreeNode.isOrphan`), a call reached inside
  an open settle **defers** (runs the core, does not flush) — a constructor building its innards on an orphan must not
  re-enter `recalculateLayouts`. A *top-level* orphan call still flushes its own subtree, so `new Foo()` returns
  settled (every constructor routes children through `_buildAndConnectChildren` over a `_buildAndConnectChildrenNoSettle`
  core; the `check-constructors-build.js` gate enforces this).
- **The connector lane.** Reactive wiring cascades use a parallel wrapper,
  `_settleLayoutsAfterOrJoinEnclosingPass`, reached only through `_<name>Connector` entrypoints (e.g.
  `StringWdgt._setTextConnector`, `_setFontSizeConnector`). It is identical to `_settleLayoutsAfter` **except** that,
  reached inside an enclosing settle's mutation window, it **joins** it instead of throwing — so a value propagating
  around a wired circuit (the °C↔°F converter) opens **one** settle and every later hop joins it, settling the whole
  cascade once. Reached from inside the flush walk itself it keeps the strict orphan-defer + throw. The lane is opt-in
  per entrypoint and gated by check-layering rule `[P]`.

**A declaration is no settle.** `_deferredSettleDeclare` (§7's declared riders) only marks the pushes it covers
intentional; it opens no mutation window, so an orphan's settle reached inside one flushes the whole world there and
then. A core that takes a widget out of a holder that ANSWERS its removal (a removal notification the holder may answer
by building: a window's default content, a Maker's fresh payload) runs inside a settle its dispatcher opens, never in a
declaration window — the pick-up's extraction of a tilted figure's part included (`Widget._resolvePickUpFigure`). The
drop's re-home of the carried payload off the hand into a fresh island may stay declared: the hand answers no removal.

**The same figure, one step earlier: the enqueue-side orphan.** `_invalidateLayout`'s PARENTLESS-RECEIVER branch (§3)
is the counterpart on the *invalidation* side rather than the settle side: a widget with no `@parent` marks itself
(`__markForRelayout`) and returns — there is no ancestor to climb into, so the climb is structurally vacuous, and
with it the mid-pass FLOWRULE throw (§2.2) and the careless-push audit (§7), which excludes orphans anyway. The
free-floating layout-inert receiver (caret / handle) reaches the same shape from the other side, for the same
reason. Both are cases where the guards **pass because they cannot fire, never because they are silenced**
(`docs/archive/unify-layout-enqueue-primitives-plan.md` §2). This is what makes "a widget built inside a flush is
layout-neutral because it is an orphan" true of the **enqueue** as well as of the settle above: a build core that
marks its own fresh layout (a button's face, a switch's paired button) is legal wherever a widget may be built —
including mid-arrange, as a chrome strip's roster is re-derived.

### 2.4 The layout-method family

These names are the durable vocabulary (full convention: `docs/architecture/layering-naming-convention.md`):

| method | role |
|---|---|
| `_reLayout(newBounds)` | the per-node **arrange**: position self, apply own extent, place corner/edge-internal children, mark fixed, re-lay any child the arrange moved |
| `_reLayoutSelf` | self-only heal hook (empty on base `Widget`); fired by `_applyExtentBase` when a widget's own extent commits |
| `_reLayoutChildren` | the **container arrange chokepoint** — the marker that a container *tracks its content's size*; the stack/scroll containers dispatch it to `_positionAndResizeChildren`, the tracking island's override does its own content-hug math |
| `_positionAndResizeChildren` | the actual measure-and-place-children body — the definers: `VerticalStackPanelWdgt`, `ViewportWdgt`, `FrameWdgt`, `FrameBarWdgt`, plus `CommandPanelWdgt` and `ToolbarWdgt`, which override only the body and inherit the marker from the stack and the viewport respectively |

`_reLayoutChildren` is defined by every size-tracking container and nothing else — the definers: the
stack panel and the viewport, the tracking-transform island, `FrameWdgt` (which `extends Widget` and defines its
own) plus its title bar, the docked paint toolbar, and the size-tracking menu-row
widgets (slider / string-field / colour-picker / menu-header). Anything without it is not a
size-tracking container, and the re-fit machinery (§3) is a no-op on it.

---

## 3. The settle engine: invalidate up, walk down in order, iterate to a fixed point

`recalculateLayouts` (`src/WorldWdgt.coffee`) is a thin re-entrancy guard around `_recalculateLayoutsBody`, which is
the engine. The drain is an **ordered root-down walk**:

```
until the work-list is empty:
   sweep out the settled entries
   derive the dirty flags + dirty ROOTS fresh, climbing current parent pointers
   for each root: descend parent-BEFORE-child along "has dirty descendant" flags,
       settling each not-yet-valid node (_reLayout), and re-laying any child
       the arrange moved or resized, and any deeper composite it sized as a leaf
```

**What the engine re-lays after an arrange.** An arrange places children through the override-*bypassing* tier
(`_applyExtentBase` / `_applyMoveToBase`), so the child's own `_reLayout` does not run by itself. A leaf needs none (the
base fires its `_reLayoutSelf`); a widget that places children of its own does. The engine re-lays it, in two ways that
make one guarantee: (a) a SNAPSHOT of the settled node's children, taken before its `_reLayout` — any child whose frame
moved or resized is re-laid after it; (b) for what the snapshot cannot see, a NOTE. An arrange can reach below its own
children — a viewport runs its content stack's arrange itself (the `arrangesOwnScrolledChildren` contract), a stack
sizes a nested window or stack through `_setWidthSizeHeightAccordingly`, which arranges that one's children too — and a
composite such an arrange sizes as a leaf (children, but no `_reLayoutChildren`) is resized before its own parent is
settled, so that parent's snapshot sees no change. `_applyExtentBase` notes it
(`WorldWdgt.__noteCompositeResizedByAnArrange`), `_markLayoutAsFixed` strikes the note, and after each settled node's
`_reLayout` the engine re-lays every composite still noted (`__reLayoutCompositesResizedSince`). The note map exists
only while a flush runs, so a bypass resize made outside one is not noted.

Two facts make this a *fixed-point* loop, not a fixed count of passes:

1. **Invalidation climbs up; layout flows down.** `_invalidateLayout` marks the widget invalid (via the shared no-climb
   atom `__markForRelayout`) then recurses to `@parent` — short-circuiting if the triggering child is free-floating — so
   one deep change enqueues the whole ancestor chain, and the walk then descends once from the dirty root. In the common
   case a localized change is **climb up once, walk down once**: one top-down arrange. Each `_reLayout` ends in
   `_markLayoutAsFixed`, so the next round drops the entry.

2. **A settle can re-dirty something outside the subtree it just settled — the settle-time up-edge.** After the walk
   settles ANY node, `Widget._reFitMyTrackingContainerAfterSettle` re-fits that node's size-tracking container via
   `_reFitContainer`, **iff the node's box actually changed** (the settle step gates the call on the box delta). Because the
   container reads the node's *final*, just-settled geometry, it re-fits correctly in one visit. This is the only
   source of genuine iteration, and it is concentrated at container boundaries that re-dirty each other
   (free-floating content ↔ its tracking container).

**Order-independence.** Settled layout is a pure function of geometry-at-that-instant and converges to the same fixed
point regardless of iteration order — that is what licenses the ordered down-walk and the fact that a heavy frame's
final layout is the composition of several full settle passes in event order.

**Who may enqueue into a *draining* flush.** New breakage may originate **only from the settle machinery itself**,
through the no-climb atom `__markForRelayout`, aimed at the one directly-affected widget. Every outside channel throws
mid-pass (§2.2). The sanctioned mid-pass writers all route through the shared phase-valve
`_scheduleRelayoutRespectingPhase` (`if world._recalculatingLayouts then @__markForRelayout() else @_invalidateLayout()`):
the settle-time up-edge, the collapse-by-width valve, the composite schedule-valve in
`_applyExtent`, and the viewport commit-seam. (The caret's scroll-follow is not one of them: it enqueues itself
via `_invalidateLayout`, whose inert-receiver branch handles it, and the follow then runs as the caret's own
`_reLayout` inside the draining flush.) A crashing `_reLayout` cannot wedge the drain: the loop's catch
force-marks the thrower fixed and hides it, deferring the report to the next cycle — outside the flush.

**Termination.** Each arrange is an idempotent fixed point and non-notifying (a settled container never re-enqueues
itself), the up-edge skips an unchanged frame, and the constraint-box sizing model (§4) makes width↔height cycles
structurally impossible. A never-fire iteration-cap assert exists only to convert a hypothetical non-terminating
cycle into a loud `RECALC_NONCONVERGENCE` throw (`src/WorldWdgt.coffee`) rather than a frozen tab — it is a backstop,
not a convergence budget.

---

## 4. The sizing model — one constraint box, pure measure

**No accessor reports where geometry is heading.** `width()`, `height()`, `bounds`, … read the *applied* `@bounds`.
A container that must size itself to its content therefore cannot ask "how big will you be?" by reading — it must
**measure**.

### 4.1 The pure measure protocol

Every width→height widget defines a side-effect-free
**`preferredExtentForWidth(availW) → Point`** — "what extent would I take at this width, without touching `@bounds`."
It is overridden on `TextWdgt`, `VerticalStackPanelWdgt`, `FrameWdgt`, `AnalogClockWdgt`,
`RatioLockedWdgt`, `TransformFrameWdgt` (and more); the base `Widget` default returns current
height (width-invariant). A container measures its subtree with `Widget.subWidgetsMergedPreferredBounds` — the pure
twin of the applied-bounds `subWidgetsMergedFullBounds`.

**The one sanctioned applied read-back that survives** is the non-content-sizing folder/toolbar frame merging
children's *applied* bounds (`subWidgetsMergedFullBounds`): it reads genuine user-placed free-floating state, not
layout feedback. It is the layout system's single named state-read — do not add a second. Where a container child
genuinely must be sized-then-measured, the value is **handed forward** from the sizing call
(`_setWidthSizeHeightAccordingly` returns its resulting height) rather than mutated-then-read-back.
That height is FINAL for every size-tracking child: the call re-fits a deferred-layout widget at once, and
settles a non-deferred tracking container (a window, a stack) whose re-fit the new width left pending — the
same `_reLayout()` the settle loop would run on the child's own turn, pulled into the caller's arrange, so
byte-exact. Without it, a child whose height follows its width (a window round a ratio-keeping plot) changes
after its container has placed it, and the up-edge re-visits the container. The one exclusion is a widget
whose re-lay may re-negotiate its OWN width (`FrameWdgt._reLayoutMayResizeOwnWidth`: a free-floating window
before its first placement), which is left to its independent settle.

### 4.2 The layout-spec FAMILY — one object per attachment, carried by the child

HOW a child participates in its container's layout is ONE spec object on the child — `Widget.layoutSpec`,
the ACTIVE attachment. **Free-floating means NO SPEC OWNS the child's placement** — `layoutSpec` undefined, or
a FOLLOWER spec whose `ownsPlacement()` is false — and the layouting system leaves such a widget alone
between its holder's own re-lays. The family base declares the AUTHORITY contract explicitly:
`LayoutSpec.ownsPlacement() -> true` (the arrange places the child FROM the spec; user intent must edit
the spec through its knobs — move a stack child by hand and the next arrange snaps it back);
`StretchLayoutSpec` alone answers false (it is derived placement MEMORY that trails the child's own
geometry — the child stays user-movable, handles show, its mutations don't climb). WHICH strategy places
a child is answered by duck-typed capability queries on its spec (`isDivisionElement?()`,
`isCornerInternal?()`, `isStackElementActive?()`, `isFrameContentActive?()`, `isStretchElement?()`,
`isEdgeDock?()`), never a type test. The sixth member, `EdgeDockLayoutSpec`, is the spec a DOCKED frame
carries: the host's statement that the child is a band along one of its four edges (`side`), what the band
grants its payload across that edge (`thicknessGrantedTo`: a payload's own `dockThickness`, at the depth in cells the
spec records for a toolbar that arrived with a shape of its own, `depthInCells`; else the cross extent it arrived with,
`thickness`), the host's mode switch (`engaged`: view mode
disengages a band whose payload is there for editing, a toolbar, taking its layout contribution to zero, and every
other band stands; `engagedUnder` is the one home of that rule), and a record of who made the attachment
(`broughtByContent`: the host, docking the toolbar its kind declares, which it docks and offers again only while no band so recorded is docked; or a person). It owns its carrier's placement, so a
docked frame is not free-floating, and leaving the slot is exactly dropping the spec.

**A pending geometry WISH is a free-floating-only value.** `@desiredExtent`/`@desiredPosition` are recorded only
by the deferred setters (`_setExtentNoSettle`, `_setBoundsNoSettle`, `_moveToNoSettle`, `_setWidthNoSettle`,
`_setHeightNoSettle`), and each of those five refuses the moment a spec owns the child's placement — free-floating
is the only state a wish can be recorded in. The five PUBLIC setters (`moveTo`, `setExtent`, `setBounds`, `setWidth`,
`setHeight`) ask the same question first and refuse a program's call aloud — a thrown `Refusal`
(`Widget._whyAProgramCannotPlaceMe`) — rather than do nothing. ARMING a placement-owning spec (`_setLayoutSpec`, whenever the
incoming spec's `ownsPlacement()` is true) therefore CLEARS any wish already pending, because that is the moment
the wish becomes unanswerable: the holder's grant IS the answer to it now, and a wish left lingering would fire
behind the holder's back at the child's next un-granted `_reLayout`, moving it off the frame the holder just gave
it and re-arming the settle-time up-edge (§3) back onto the holder. The one FOLLOWER, `StretchLayoutSpec`, is
exempt by the same rule: its carrier stays free-floating and keeps recording wishes, which is why its consumer
clears them itself, once per arrange, rather than once at arming time (`StretchablePanelWdgt._reLayout`, right
before granting each child's box).

**LIFECYCLE is exactly TWO kinds** — a spec is either a **carrier-owned KNOB** (an object the
widget owns for its whole life, holding underivable per-class/user preferences, which doubles as
the attachment value and is armed into the slot at attachment: `Widget._divisionBox`,
`HandleWdgt.cornerSpec` and the desktop furniture's corner knobs, and the content-stack spec
`Widget._contentStackSpec`) or a
**per-attachment RECORD** (derived at entry, discarded at detachment: `StretchLayoutSpec`, and
`EdgeDockLayoutSpec`, made when a frame docks and dropped when it leaves the slot).
Container-side reads of a child's content-stack spec go **SLOT-FIRST through the one accessor
`Widget.contentStackSpec()`** (the active spec when content-stack-capable, else the knob field):
while armed the two are the same object, and on a sugar ISLAND the spec rides the slot via the
materialize's `layoutSpec:` add-arg while the knob never leaves the wrapped content — and the
island is a LENS (transforms.md §5.4): its own content-stack initialisers DELEGATE to the
content's and share the one knob object (the materialize pre-seeds the island's field), so a
mount/adoption that asks the ISLAND for preferences gets the CONTENT's (a rotated clock's window
stays height-locked while wrapped). The resulting cross-widget sharing (content's field ==
island's slot/field while wrapped) is safe by the graph engines' identity-map traversal
contract: it fullCopies and serializes as one shared object. A FIELD read on an island is the historical proportional-tracking failure the retired
island hand-carry (`_moveKeptStackSpecTo`) existed to paper over — slot-first is correctness,
not style. The family (`src/LayoutSpec.coffee` is the abstract base):

- **`DivisionStackLayoutSpec`** — min/desired/max (both axes) + `axis` (`'x'` a row dividing width,
  `'y'` a vertical division stack dividing height) + `crossAlign` (`'stretch'` default, or
  `'start'|'center'|'end'` at the cell's own cross-axis desired extent). The engine is
  **`StackLayoutEngine.arrange`**: the three-regime division of the container's MAIN axis
  (under-min shrink / desired-margin grow / max-margin fill — max extents bite only in regime 3,
  which is what the divider's closed form rests on), axis-parameterized, one shared placement loop.
  LIFECYCLE: a per-widget KNOB (`Widget._divisionBox`, kept for the widget's whole life — a
  divider-tuned cell dragged out of its stack and back keeps its box), which doubles as the add-time
  attachment: `holder.add w, layoutSpec: w.divisionBox('y')`. A division stack runs ONE axis
  (`Widget._divisionChildrenAxis`), so a widget attached into one ("Attach with horizontal layout",
  `Widget.newParentChoiceWithHorizLayout`) joins it along the axis its cells already run, and starts an `'x'` row
  only in a holder with no cell yet; a widget dropped on an "Edit layout" slot joins along that slot's axis
  (`LayoutElementAdderOrDropletWdgt._reactToChildDropped`).
- **`VerticalStackLayoutSpec`** — `desiredWidth` (the width wish, captured at placement) + `grow`
  (0..1 share of extra space) + `alignment`, with
  `width = round( min( availW, desiredWidth + grow·(availW − desiredWidth) ) )` — the content
  stack's cross-axis FIT law (`VerticalStackPanelWdgt`; the main axis hugs content).
  LIFECYCLE: a carrier-owned KNOB (`Widget._contentStackSpec`) whose placement values are
  captured at each adoption — the object survives detachment, so explicit grow/alignment edits
  survive a grab-out-and-drop-back (and a desktop sojourn, where a stretch record occupies the
  slot while the knob rides in its field).
- **`FrameContentLayoutSpec`** (a `VerticalStackLayoutSpec` subclass) — adds the starting-size
  sentinels, `canSetHeightFreely`, and `attachedAsFrameContent` (the
  role bit that lets the SAME kept object be adopted by a stack). Consumed by `FrameWdgt`'s content
  negotiation; re-initialised per MOUNT and re-armed unless the mount is a same-content
  chrome-rebuild re-add.
- **`CornerInternalLayoutSpec`** — `anchor` (`'topLeft'|'topRight'|'bottomRight'|'rightMiddle'|
  'bottomMiddle'`) + `proportionOfParent`/`fixedSize`/`inset`, applied by base `_reLayout`'s corner
  pass; held by its carrier (`HandleWdgt.cornerSpec`, the triangle badges, the desktop furniture's
  `cornerSpec` knobs — `BinOpenerWdgt` bottomRight, `AnalogClockWdgt` topRight). SIZING IS
  OPTIONAL: a spec declaring a size (either term non-zero) sizes its carrier square; a ZERO-size
  declaration only PLACES, by the carrier's own per-axis extent (the furniture — whose extent is
  its own business, and need not be square). The furniture knobs are armed by their CREATORS at
  add (`createDesktop`, `menusHelper.binIconAndText`) — deliberately NOT via
  `defaultLayoutSpecWhenAddedTo`, which would re-anchor on every user re-drop: "corner-anchored
  until the user intervenes" is nothing but the family lifecycle (a grab disarms the slot, nothing
  re-arms it, the membership rule takes over — the opener is a desktop icon outside the desktop's
  consumption, the clock is consumed and proportionally tracks). The desktop's browser-resize
  reflow (`WorldWdgt._reLayoutDesktop`) is just the generic consumed-children loop + this corner
  pass — the last `instanceof` placement dispatch died with the corner-spec dissolution arc. It
  runs inside the desktop's WORK AREA (`WorldWdgt.workArea`: its box less what the bands docked at
  the screen's edges take), and again whenever that room changes, moving the icons by the shift of
  the room's corner (`architecture/toolbars.md` §2.1). A
  consuming holder (the desktop, a stretchable page) consumes only FREE-FLOATING children
  (`consumesFractionalGeometryOf` asks `isFreeFloating`), so a child whose spec owns its placement
  (a corner-armed piece, a division cell attached "with horizontal layout") is never given a stretch
  record: the holder's own arrange places it from its spec (a lone division cell fills a page).
- **`StretchLayoutSpec`** — the one FOLLOWER (`ownsPlacement()` false): the child's proportional
  placement record in a fractional-consuming holder, as four EDGE fractions of the holder's box
  (extents derive from independently ROUNDED edges in `grantedBoundsWithin`, so abutting children
  share every rounded boundary at every holder size — seams are unrepresentable), plus the
  outside-panel flag (gates the desktop's keep-within clamp) and `provisional` (a pre-placement
  heal guess the fill drain re-derives once). TWO consumers, each stating its complete child
  membership in `consumesFractionalGeometryOf(child)` — the ONE rule the `__add` seed, both world
  drain stations, and the consumer's own reflow all ask: `StretchablePanelWdgt` GRANTS whole
  spec-derived integer boxes through each child's own `_reLayout(bounds)` (the engine-standard
  shape; base `_reLayout`'s granted path routes through the polymorphic `_applyMoveTo` /
  `_applyExtent`, which is what keeps a transform island's pinned anchor riding and a composite
  interior's schedule-valve second re-lay alive — both measured falsifications of Base-twin
  routing); `WorldWdgt`'s desktop imposes POSITION only (`_moveInDesktopToFractionalPosition`,
  negative-edge dimensions deliberately skipped). RECORD LAW: edges are recorded at INTENT moments
  — the fill drain after a child enters a holder (post-builder-turn, last-write-wins) and the F6
  re-record family (drop / duplicate / file-load / app re-home /
  uncollapse / handle-release via the post-flush drain / a public geometry setter's return:
  `moveTo`, `setExtent`, `setBounds`, `setWidth`, `setHeight` re-record a FIRMLY recorded widget's
  place after their own settle, `Widget._reRecordStatedPlace`, the post-flush drain taking it where
  that settle was deferred) — and never re-derived from imposed integers (so the setters' cores, which
  a holder's reflow reaches, record nothing); `provisional` is the one sanctioned overwrite gate. Two moments state
  HALF a record, at once, the other half kept: a text box whose box follows its letters (the text tool's, in its first
  edit) states its EXTENT at each change of them that changes its box (`reTakeExtentFor`), and a caret's keep-in-view
  that slides a text along its line states the text's PLACE (`CaretWdgt._slideTargetBy`, `reTakePlaceFor`). One moment
  states a record from ANOTHER RECORD, not from a box: an undo or a redo putting a widget back on its page states the
  place, the size or both of the record its step kept (`restate`, from what `edges` answered at the step), and the
  widget takes the box that record grants on the page as it is now (`PanelWdgt._putBackAtNoSettle`). LIFECYCLE: per
  ATTACHMENT — created at record moments, cleared by grab/reparent like any active spec, re-derived fresh on re-entry
  (its values are derivable placement memory with no user-edited knobs, so nothing is lost — unlike the content-stack
  KNOB, which preserves underivable edits). It rides a sugar island's materialize/dematerialize through the ordinary
  `layoutSpec:` add-arg (the panel reads the ISLAND's spec — the figure it iterates).

A container's own box derives bottom-up: `getRecursiveMinDim`/`getRecursiveDesiredDim`/
`getRecursiveMaxDim` over the shared `_getRecursiveStackDim` walker — the children's division axis
is SUMMED and the cross axis takes the MAX, so an 'x' row nested as a 'y' cell reports its height
from its own children. There is no add-time proportional state and no width↔height cycle.

**The scaffold — layouts are directly manipulable.** The halo inserts axis-aware dividers between
division siblings (`StackElementsSizeAdjustingWdgt` — the closed-form exact pointer drag, on either
axis); "Edit layout" shows drop-slot adders between the elements (`LayoutElementAdderOrDropletWdgt`
+ `LayoutSpacerWdgt`, in the LAZY `authoring` part — the menu entry awaits the part,
`Widget.editLayout`), on BOTH families: a division container's context menu offers it directly, and
a content stack that accepts drops (`hostsContentStackDropSlots`, following the drop gate — menus
therefore excluded) offers it too, with a DOCUMENT surfacing the toggle on its own menu while the
entries target the inner stack. The two reconcilers share one insertion scan
(`Widget._insertAddersSuchThat`, membership-parameterized): division slots join the division on its
axis, content slots stay SPEC-LESS and the stack's arrange ADOPTS them; dropping onto a slot
inserts the payload at exactly that seam (the droplet is mode-aware off its own spec). Because a
reconciler runs MID-PASS, its structural edits keep the child free-floating at the boundary — insert
spec-less then activate via `_setLayoutSpec`; detach the spec before `_fullDestroyNoSettle` — so no
add/teardown invalidate fires mid-pass. `showAdders`/`removeAdders` are canonical self-settling
wrappers. A DIVISION CELL's knobs are menu-reachable: its spec's "Layout in row"/"Layout in
column" submenu (desired/max size prompts, cross-alignment entries — the settle-on-element setter
family on `DivisionStackLayoutSpec`, `element` bound at `_ensureDivisionBox`; the VSLS idiom; every row,
like the "Layout in stack" submenu's, targets the cell and names its box by reader through
`Widget.actOnLayoutKnobFromMenu`, so a copied pinned submenu drives the cell's real box), offered
through the cell's own step, `Widget._addMyDivisionCellMenuEntries`, which the chrome
(`LayoutChromeWdgt`: the size-adjusting divider, an inspector's split button, the spacer, the adder) overrides with
nothing.
A border layout is COMPOSITION, not an engine: a 'y' division stack whose middle cell is an 'x' row, dividers at the seams
(`WidgetFactory.createBorderLayoutScaffold`; pinned by `macroVerticalDivisionBorderSkeleton`).
A TOOL is composition the same way. The inspector (`InspectorBrowserWdgt`) is a 'y' division stack of its TRAIL band,
the viewport of its SET (`InspectorRowViewportWdgt`) and, with its body below (`bodyPlace`, its default), a divider
(`InspectorDividerWdgt`, down) and its BODY, the inspector of its sequence shown as one text (an empty one while none
is), which takes every pixel the other cells leave; the browser reconciles that structure itself
(`InspectorBrowserWdgt._reconcileMyStructureNoSettle`). There the viewport is the STRIP OF LISTS, a cell whose height is
STATED: its division box holds its least and a desired its most equals (spreadability 0), 312 as the browser is built
(362, five whole member rows, for the code browser: `InspectorBrowserWdgt._stateMyStripNoSettle`, by the subject it is
built on) and then wherever a drag of that divider states it, so the person's split
stands when the window is resized and only a browser too short for every cell's desired size takes some of it, the
engine's own way. While the set holds no column (a browser opened on a member) the strip is COLLAPSED, taking no room,
and no divider stands, so the body takes every pixel the trail leaves; the strip shows again at its stated height once a
column stands (`InspectorBrowserWdgt._reconcileMyStripNoSettle`, run where the browser's sequence may have changed). Its
least is DERIVED, never below the tallest least of the set's columns, read from their cells'
fields (`InspectorRowViewportWdgt.getMinDim`, with `getDesiredDim` never below it), so no drag squeezes a column's
bands. The set (`InspectorRowWdgt`, that viewport's plane) is an 'x' division row of inspectors with a divider
(`InspectorDividerWdgt`, across) between each two, which the set derives from its inspectors itself
(`InspectorRowWdgt._reconcileSplittersNoSettle`). The set is no division of a given width: its viewport commits the set's
own measure, every column at the width it answers (`InspectorWdgt.getDesiredDim`: what its cells desire, or a width a
person stated by a divider) and the last column the rest, so the set overflows and scrolls rather than squeeze a column;
while a choice that removed columns HOLDS the viewport's scroll (`InspectorRowWdgt._heldScrollOffset`, a field the
measure reads, honoured only at the viewport width it was written at), the set is at least that offset plus the view's
width, so the clamp leaves the offset standing until the viewport's next scroll lets go of it (a stroke, where it comes to
rest) (`viewports-and-planes.md`, "The scrolled-content contract"). Each inspector (`InspectorWdgt`) is a 'y' division stack of its header band, its
chooser band when its subject offers more than one view, and one view at a time (a member list or an object list, each a 'y' stack in turn: its list with its bands; or, when its subject is one member or a class's comment, a member editor, a code area that lays out its own pane and footer band); each band (`BandWdgt`) an 'x' row of controls fixed at their own sizes, centred down it, with gaps
(`BandSpaceWdgt`) and ONE piece that takes the slack, a spring or a text that gives. None of them, the browser included, has a
`_reLayout`: every cell is sized by its division box, and a holder's least width is its cells' (`getRecursiveMinDim`);
a band's desired width is its pieces' desired widths summed by the one statement that a band not yet built is read
through too (`BandWdgt.getRecursiveDesiredDim`, `desiredWidthOf`: the code browser's opening width).
Three rules such a row keeps: a piece meant to stay FIXED pins least = desired = max with spreadability 0
(`SPREADABILITY_NONE` still leaves a tenth of the desired size to take slack, and a "fixed" piece would wobble a
pixel as the row's width changes); a row whose cells all desire 0 along its axis divides by
zero (`StackLayoutEngine.arrange`, its third regime), so a spring desires 1, never 0, and a band adds its pieces in
ONE settle; and a widget's `minimumExtent` (5 × 5 by default) clamps what the stack hands it, so a piece that may be
thinner — a gap, a spring, a splitter — sets its own to 0 × 0.

**hug vs grow.** `grow 0` is a size-stability choice (a size-stable window content declares it in its
`initialiseDefaultFrameContentLayoutSpec` override — e.g. the clock and `IconWdgt`; the spreadsheet is a grow-1
fill); `grow 1` fills. A
container-owned window sizes like a captured one from birth — the container owns its width; the free desktop-window
hug is desktop behaviour. The aspect contract (`RatioLockedWdgt`) is documentation now, not a
cycle-breaker: a pure measure + role-appropriate grow, with the cycle structurally impossible.

### 4.3 ASKING containers vs DICTATING containers

The framework's containers split by *who owns the geometry*:

- **ASKING** containers (measure-based flow — the stacks) ask a child how much space it takes and lay out around the
  answer.
- **DICTATING** containers (window content sizing, the stretchable panel's fractional model) impose geometry: they own
  their children's extent.

`_applyExtent` — the extent-impose path — is **never mode-gated**. A DICTATING container forwards its imposed extent
to its content unconditionally: `TrackingTransformFrameWdgt._applyExtent` forwards to the content in *every*
claimsSpace mode (§5). Space *negotiation* is moddable; participation in *dictated* sizing is not. A window's
width→height sizing of its content borrows the stack's verb (`_setWidthSizeHeightAccordingly`), so a transformed
content answers that verb by its attachment: as a window's content it forwards to its content in every mode and
claims nothing (`TrackingTransformFrameWdgt._claimsSpaceFromMyContainer`).

A window's FIRST placement of its content is a negotiation (the content's starting-size sentinels,
`FrameContentLayoutSpec.preferredStartingHeight`), but for a docked band, which is dictated: its host lays it out by
`EdgeDocks.placements` and its edge spec owns its placement, so its payload's first placement negotiates nothing, in the arrange
and in the measure alike
(`FrameWdgt._positionAndResizeChildren`, `preferredExtentForWidth`): it gets from its first arrange what every later
arrange gives it. A band built inside the settle that docks it is laid out once, by its host, and that one arrange is
its final one.

---

## 5. claimsSpace — how a transformed island occupies its parent's layout

An affine island (`TransformFrameWdgt` / `TrackingTransformFrameWdgt`) rotates/scales its content. Its
`TransformSpec.claimsSpace` scalar (`src/TransformSpec.coffee`) governs how much of the parent's layout the island
*asks* for. Three modes:

| mode | claimed box | reflow behaviour |
|---|---|---|
| **`footprint`** (**the default**) | corner-mapped integer AABB of the transformed slot box | changes with angle/scale, so the parent reflows on a transform change |
| `slot` | the slot box itself (paint-only) | parent reserves nothing extra |
| `sweep` | anchor-aware circumscribed square | depends on scale/anchor but **not** angle — a spinning figure reflows once then stays put |

The default serves the document author: a rotated image in a document must not overlap the text below it; expert
authors set `slot` (paint-only) or `sweep` (spin-stable reserve) deliberately. claimsSpace gates **only** the ASKING
protocol (a coupled island answers the stack measure trio as a fixed figure reporting its claimed box); the DICTATING
contract holds in every mode (§4.3).

**Scroll reachability is a separate question from claim.** A scroll frame must make reachable the **claim ∪ the ink's
integer hull** (`TransformSpec.scrollOverflowBoxFor`), because under `slot` the claim never contains the rotated ink,
and ink alone would drop the claim under `sweep`/`slot`. The ink term is the *unpadded* exact mapped AABB, so it nests
inside the sweep square at every angle.

---

## 6. Integer placement

Every widget is **placed and sized in integer pixels in its own plane**, enforced. `Widget._assertBoundsWellFormed`
(called from each bounds-commit leaf) `console.error`s `NON_INTEGER_GEOMETRY` (fractional applied `@bounds`) and
`NON_FINITE_GEOMETRY` (NaN/Infinity), both wired into the headless runners' fail-gate — a fractional placement fails
the suite even when the pixels match. Bounds round at the *desired* funnel and at every layout producer that computes
a fractional target. Fractional *desired* geometry is kept on the side; internal *content* rendering (vector icons,
charts, rotated strokes) is legitimately fractional; and under an affine island the `screen*` query family is derived,
post-transform, and possibly fractional while the plane-local layout-box family stays integer. Full policy, rationale,
the back-buffer floating-point caveat, and the two-vocabulary law:
`docs/architecture/integer-pixel-placement-and-sizing.md`.

---

## 7. The standing zero-invariants (what a regression looks like)

The layout system holds three empty/zero baselines. A layout change that breaks any of them is a regression:

- **Zero careless end-of-cycle pushes — the end-of-cycle capstone gate.** A public mutator that *defers* to the
  end-of-cycle flush instead of self-settling is a "careless" leak; the careless subset of that population is driven
  to zero and held there. Legitimate riders remain: declared deferred-settle streams (the `*DeferredSettle`
  entrypoints), orphan/construction deferrals, and the in-pass re-fit seam.
- **Empty settle-re-visit baseline (`fg revisits`).** Every widget is visited **at most once per flush**, suite-wide —
  the committed baseline is empty. Any new re-visit means an arrange that is not idempotent, reads half-applied state,
  or a container notified mid-arrange, and is fixed at its cause. A baseline entry records an owner's decision about a
  design (a new up-edge argued as the right shape), never the answer to a finding.
- **Arrange-idempotence census (`fg census`).** Boots the app battery, resizes every window, then post-order forces a
  re-lay at each widget's *current* frame and diffs subtree geometry. Expected movers: **zero**. Any mover is a
  non-idempotent or stale arrange, fixed at the arrange.

Plus **paint is read-only**: paint schedules no layout (§1), held by the same `capstone` pass, which also arms
`WorldWdgt.auditPaintTimeLayoutScheduling` and fails on any schedule the product records during paint. These dynamic
gates run under `./fg gauntlet`; the build-time lints and the read-only censuses are documented in
`docs/architecture/lint-and-static-checks.md`.

---

## 8. Introducing a new layout — the rulebook

To fit the engine, a new widget / container / layout spec honours, in priority order:

1. **Never introduce a read-back.** Give a width→height child a pure `preferredExtentForWidth(availW)`; a container
   measures its subtree via `subWidgetsMergedPreferredBounds`. If you catch yourself calling
   `_setWidthSizeHeightAccordingly` and reading `.height()` back, hand the height *forward* from the sizing call
   instead. The one sanctioned applied read-back (§4.1) already exists — do not add a second.

2. **Keep it to ONE pass, and make your arrange IDEMPOTENT.** A container fits its content in a single settle visit;
   you get this for free by obeying the tiers, because the settle-time up-edge re-fits a size-tracking container after
   its content settles, once. **Do not add a mutation-driven container notification.** You declare *nothing* for your
   arrange — the engine re-lays your widget whenever an arrange moves it and schedules your re-lay whenever a raw
   resize commits your frame while you have children. In exchange, a re-run of your `_reLayout` at the converged frame
   MUST move nothing: place children from your OWN committed frame. Any new re-visit fails `fg revisits`; any mover
   fails `fg census`.

3. **Obey the tiers — the FLOWRULE is enforced, not advisory (§2).** Public setters self-settle (`@_settleLayoutsAfter
   => @_<name>NoSettle(…)`); internal callers use the core. Immediate mutators only mutate — never `_invalidateLayout`
   (rule `[E]`), never a structural self-settling wrapper (rule `[G]`); inside an arrange, apply your own geometry
   through the non-notifying `_apply*Base` twins. Off-settle code records intent via `_invalidateLayout` (which throws
   `FLOWRULE_VIOLATION` mid-pass) — never a synchronous `_reLayout` from an event handler. If your arrange genuinely
   must schedule mid-pass (precedent: a width-driven collapse), route it through the phase-valve
   `_scheduleRelayoutRespectingPhase`, aimed at the one directly-affected widget — never the bare climbing verb.

4. **Free-floating content climbs nothing; a size-tracking container gets the up-edge automatically.** A free-floating
   child (undefined `layoutSpec`, or a follower spec — `ownsPlacement()` false) does not invalidate its parent. If your container tracks
   its content's size, define `_reLayoutChildren` — that is the marker `_reFitContainer` gates on — and the settle loop
   re-fits you after your content settles. Do not wire a manual notification.

5. **Aspect content follows the aspect contract:** a pure `preferredExtentForWidth` + role-appropriate grow
   (`grow 0` for a size-stable stack element, `grow 1` for fill), documented at `RatioLockedWdgt`.

The SCHEDULE/APPLY invariant these realize is build-gated by lint `[F]`; a terminal synchronous apply that is
genuinely sanctioned carries a `# layout-apply-sanctioned: <why>` marker. Prefer a capability query (`foo?()` the
answering subclass defines) over an `instanceof`/type test. Full gate list, predicates, and markers:
`docs/architecture/lint-and-static-checks.md`.

---

## 9. Invalidation and repaint — and what settle does NOT do

Layout settle computes **geometry only**. It does not paint. Repaint is a separate *damage-rectangles* loop (pixels
say "damage"; "dirty" names layout invalidation and nothing else — the vocabulary law lives in
`docs/architecture/appearance-paint-convention.md`):

- `Widget._changed()` invalidates just this widget's rectangle; `Widget._fullChanged()` invalidates it plus its subtree.
- `WorldWdgt._repaintDamagedRects()` repaints the accumulated damage rectangles once per frame, at the tail of
  `doOneCycle`, against already-settled geometry.
- A text, a palette and a canvas keep their picture in a `BackBuffer` (`src/basic-widgets/BackBuffer.coffee`), an offscreen canvas they blit;
  pluggable `*Appearance` objects do the drawing. (Integer placement is *necessary but not sufficient* for a back
  buffer to be byte-identical to a direct draw — see the integer-placement doc.)

The clean separation is the point: an immediate geometry mutator repaints (`@_changed`) but schedules **no** layout;
the settle loop moves geometry but paints nothing; paint reads settled geometry but schedules nothing. Each stage
touches exactly one of {values, geometry, pixels}, in that order, per frame.

---

## History & case law

Present-tense truth lives here; the *why* — including approaches that were tried and falsified, so they are not
re-attempted — is in the archived plans, indexed in `docs/archive/INDEX.md`:

- **`layout-system-architecture-assessment.md`** — the canonical long-form description this doc distills, with the
  full per-frame spine, the flush model, and the verified code map.
- **`sizing-model-unification-plan.md`** — how the two-philosophies split collapsed into the one constraint box (§4);
  ⚖ shrink-to-fit stays forbidden; storage stays split by ownership.
- **`claimsspace-footprint-default-and-scroll-reachability-plan.md`** — why `footprint` is the default and how scroll
  reachability = claim ∪ ink hull (§5); ⚖ claimsSpace gates ASKING only, never DICTATING `_applyExtent`.
- **`proper-layouts-geometry-seam-removal-plan.md`** + **`ordered-downwalk-stage-b-plan.md`** — the deletion of the
  notify-by-mutation seam and the ordered root-down walk that replaced it (§3); ⚖ settled layout is order-independent.
- **`layout-settle-tier-rename-plan.md`** + **`private-noLayouting-core-callpaths-plan.md`** — the wrapper/`NoSettle`-core
  tier naming (§2).
- **`connection-cascade-settle-fix-plan.md`** — the connector settle lane (§2.3); ⚖ rejected: relaxing the general
  flow guard, or dispatching the cascade to the raw core.
- **`orphan-settledness-plan.md`** + **`all-constructors-settle-plan.md`** — the orphan defer and constructor-settling
  (§2.3).
- **`upedge-endgame-plan.md`** + **`end-of-cycle-flush-drawdown-plan.md`** — the standing zero-baselines (§7): the empty
  re-visit baseline and the arrange-idempotence census.
- **`proper-layouts-4.1-pure-measure-campaign-plan.md`** — the `preferredExtentForWidth` measure protocol (§4.1).
- **`fractional-widget-bounds-investigation-plan.md`** — the integer-placement enforcement arc (§6); ⚖ divider-drag
  reproportion is sub-pixel-sensitive — recapture, don't chase.
- **`layout-spec-family-unification-plan.md`** + **`layout-spec-family-followups-plan.md`** — the enum + loose box
  fields collapsed into the per-child spec-object family and the axis-parameterized `StackLayoutEngine` (§4.2), then
  the cell knobs went menu-reachable, drop-slots extended to content stacks, and the dock completed; ⚖⚖ specs SURVIVE
  detachment; ⚖ CoffeeScript defaults swallow undefined sentinels.
- **`stretch-fractional-auto-bookkeeping-plan.md`** — the framework-owned RECORD LAW: the fill-only `__add` seed +
  the F6 re-record family (§4.2 stretch entry); ⚖ fill never overwrites a recorded spec; ⚖ imposition rides the
  polymorphic plain twins.
- **`stretch-layout-spec-unification-plan.md`** — the fractional trio became `StretchLayoutSpec`, the one FOLLOWER
  (§4.2); ⚖⚖ AUTHORITY DIRECTION (`ownsPlacement()`) is the family's real axis; ⚖ an ARMED spec is not an inert
  field — the recorder gates on the consumer.
- **`kept-layout-spec-unification-plan.md`** — the KNOB MODEL: lifecycle = carrier-owned KNOB vs per-attachment
  RECORD, container reads slot-first through `contentStackSpec()`, the island hand-carry deleted (§4.2); ⚖⚖ a
  mechanism whose only purpose is preserving behavior is a backcompat smell.
- **`desktop-corner-spec-dissolution-plan.md`** — corner-spec sizing became optional, the desktop furniture carries
  creator-armed corner knobs, the last `instanceof` placement dispatch died (§4.2 corner entry); ⚖ the recorder
  refuses any spec that `ownsPlacement()`; ⚖ `loadWorldSnapshot` re-arms each child's deserialized slot.
- **`island-content-preferences-plan.md`** — the island LENS: its content-stack preferences (and its name) ARE its
  content's (§4.2; transforms.md §5.4); ⚖ a lens answer a consumer CAPTURES during the materialize's empty window
  needs a pre-seed or an arrival-time nudge.
- **`census-as-built-extension-plan.md`** — the census certifies as-built and post-resize separately (§7); ⚖ a
  calibrated tolerance constant can enshrine a broken state — clamp at the producer instead.
