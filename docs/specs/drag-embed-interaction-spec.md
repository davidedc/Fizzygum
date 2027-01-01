# Drag-embed interaction spec — replacing the two-toggle window-drop gate with dwell-to-arm

**Status: ✅ IMPLEMENTED (2026-07-06).** Built across the drag-embed arc's Phases 1–3, 3.5, 5, and 6 (Phase 4
rejected); per-phase landed status + commit hashes live in `docs/archive/drag-embed-implementation-plan.md`. Every
file:line anchor below was verified at implementation time, but **line numbers drift — grep the named symbol.**

**Deviations from this spec, as-built** (all owner-approved during execution; the plan's per-phase LANDED boxes
carry the detail):
- **§8 land-and-offer pill + §9 teaching hint — DROPPED** (owner-rejected 2026-07-06, Phase 4: too intrusive).
  A reluctant, or merely unarmed, release now just lands the payload on the world at the release point (§7). So
  decision 7's "one interactable element (the pill)" is moot — EVERY drag visual is now an ephemeral.
- **Internal/external SWITCH BUTTON deleted; eject button never built; pencil↔eye glyph swap deferred** (Phase 5,
  slimmed). A window's internal-ness is DERIVED from its parentage (`FrameWdgt.isInternal`) and the whole-window
  skin (body + title bar) is re-derived on every re-parenting; the manual switch is deleted. Drag-OUT already
  ejects a nested window (Phase 3's rule flip), so there is no eject button. The pencil↔eye edit-mode glyph was
  cut from this arc and extracted to its own owner-requested follow-up plan (separate, not part of this spec); the
  control is a sliding toggle today (`docs/archive/edit-mode-sliding-toggle.md`).
  §10 is the as-built title-bar record.
- **Decision 4 (dashboards default edit-ON) — REVERSED** (owner "keep view-locked" 2026-07-06): `SampleDashboardApp`
  stays view-locked at construction. Only the payload-class dwell rule changed, not app editing defaults.
- **§8's OFFSET_LANDING_PX landing offset — DROPPED** with the pill: the payload lands normally where released.
- **§6 charge mechanic — REVISED** (2026-07-06, the single pre-authorized reframe): the per-event GAP-CREDIT
  accumulator was FALSIFIED by the S2 hardware spike → replaced by a pure elapsed-event-time decision + a
  clock-pattern ring feedback (revision record in §6). Falsification budget: 1 of 2 spent.

Owner decisions baked in (2026-07-05; **items 4 and 7 were later revised — see the deviations above**):

1. **Anchor point for "over" = the cursor** (not the dragged window's center/bounds).
2. **Drag-OUT of view-mode containers stays blocked forever** ("solid to read" is a permanent promise; this
   spec changes drop-IN only).
3. **Nesting depth: uniform rule at all depths** — recommended and specified in §5/§6 (innermost receptive
   candidate, per-candidate dwell, no depth-dependent timings).
4. **Dashboards default to edit-ON at construction** (slides/documents keep their current defaults).
5. **§4's payload-class rule is APPROVED (owner sign-off 2026-07-05)** — dwell applies only to *window*
   payloads; plain-widget drops into editable containers stay instant, as today. (Rationale: without it, every
   paragraph/snippet drop in the Docs Maker authoring loop would inherit the dwell friction, and ~6 existing
   SystemTests would change semantics for no protective gain.)
6. **Wheel-scrolling a destination mid-drag is supported and composes with the dwell** — owner-raised
   question, answered in §6.1. (§6's charge mechanic was REVISED 2026-07-06 after the S2 hardware spike:
   elapsed event-time decision + clock-pattern ring feedback; see the revision record in §6.)
7. **All non-interactable visuals ride the EPHEMERAL overlay system** (owner direction 2026-07-06) — the
   existing declare-and-reconcile highlighting/pinouting mechanism (§2 receipts, §11 per-element mapping).
   The one interactable element (the §8 pill) is explicitly NOT an ephemeral.

---

## §0 — Orientation (self-contained)

**Fizzygum** = CoffeeScript GUI framework on one `<canvas>` (Morphic.js descendant); "web operating system"
with windows, desktop, drag-and-drop, live in-system editing. Umbrella `/Users/davidedellacasa/code/Fizzygum-all/`
(NOT a git repo) holds sibling repos `Fizzygum/` (source, ~510 `.coffee`), `Fizzygum-tests/` (byte-exact
screenshot macro SystemTests, one directory per test under `tests/`), `Fizzygum-builds/` (generated — never
edit). `undefined` is the one absence value; one class per file; no imports (every class a global).
Commands via `./fg` from the umbrella root: `./fg build` · `./fg suite`
· `./fg gauntlet` (build + dpr1 + dpr2 + webkit + apps + gates) · `./fg test <name>`. Determinism doctrine:
render/layout/input must be a pure function of the **event stream** — never wall-clock (`Fizzygum-tests/DETERMINISM.md`).

## §1 — Problem, goals, non-goals

**Problem.** Embedding a window (e.g. a plot) into a container (e.g. a slide) currently requires TWO persistent
toggles to be pre-set on two different objects: the dragged window must be "internal" (droppable — the
internal/external switch, upper right of its title bar) AND the destination's content must be in edit mode (the
pencil). Both controls are cryptic, their conjunction is invisible, and **refusal is indistinguishable from
success**: a refused drop lands on the world *on top of* the target, looking embedded
(`SystemTest_macroLockedDocumentRejectsDrop` asserts exactly this). Yet both protections guard real things:
windows are moved constantly and must not nest by accident; view mode is the "reading is safe" promise.

**Goals.** (a) Express embed-intent **in the gesture** (a quasimode held during the drag), not as standing
configuration; (b) make the would-be outcome visible *before* release; (c) make refusal visibly different from
success; (d) teach the destination's edit/view gate in context; (e) keep the common gesture — moving a window —
exactly as cheap as today; (f) stay deterministic (event-time, byte-exact screenshots).

**Non-goals.** Drag-out of view-mode containers (owner decision 2: stays blocked — no long-press-to-tear).
Ghost/preview insertion (feedforward rendering of the embedded result) — good future work, out of scope.
Menu-verb channels ("embed into…") — compatible, separate work. No global world edit mode. A PROGRAM nests by a call,
`container.embed widget, at:` (`Widget.embed`), with no dwell: a call is deliberate, and it takes the drop's own way
into the container (`Widget._takeInAsDropped`).

**Design principle** (the one rule everything below instantiates): **permission scales with demonstrated intent
strength.** Flick-drag < drag-release < drag-linger-release < explicit click on a pill/menu — matched against
how much the destination has to lose.

## §2 — Current-mechanism receipts (verify anchors by grepping the symbol)

| Mechanism | Where (2026-07-05) |
|---|---|
| Self drop-gate: `wantsToBeDropped()` → `@internal`; base default true | `FrameWdgt.coffee:256` · `Widget.coffee:2910` |
| Drop routing: if `!wantsToBeDropped()` → target forced to `world`, else climb | `ActivePointerWdgt.drop`, `ActivePointerWdgt.coffee:247-287` |
| Target resolution: cursor hit-test then parent-climb until `wantsDropOfChild`; the climb STARTS at what the hit widget names for points on its own body (`dropReceiverForPointsOnMyBody`: a page window's gutter and a letterboxed Stretchable page's margin name the page's receiver, a viewport keeping a plane margin names its plane, a plane names what its viewport names for drops around its content (a Drawings Maker's pane: its drawing's canvas), and a window around such a viewport names what its margin names), and a payload released there is moved inside that receiver | `ActivePointerWdgt.dropTargetFor`, `_dropClimbStart`, `topWdgtUnderPointer`; the move inside, `Widget._takeInAsDropped` (`keptInside`) |
| Accept predicate: `wantsDropOfChild` → `@_acceptsDrops` (default false; `enableDrops`/`disableDrops`) and not `sitsInViewModeContent` (content in view mode takes no drop; every override that can take a drop asks through `super`) | `Widget.wantsDropOfChild` |
| Grab mirror: content in view mode gives nothing up — a widget whose holder sits in view-mode content grabs to its parent, so a drag that would lift it out climbs, up to the window the content stands in, which takes no drag through its content: the drag lifts nothing (non-float drags keep their own answers; folders, the bin and their links bound the walk); a button there is no detachable payload | `Widget.grabsToParentWhenDragged` (`@parent?.sitsInViewModeContent()`), `FrameWdgt.takesNoDragThrough`, `ButtonWdgt.isDetachablePayloadOfMyParent` |
| Edit/view toggle: pencil → window relay → content `dragsDropsAndEditingEnabled` | `EditIconButtonWdgt` → `FrameBarWdgt` → `FrameWdgt.editButtonInBarPressed` → the content's base `Widget.editButtonPressedFromFrameBar` (the fused editor middle layer dissolved — Frame-model §5.B/§5.D) |
| Edit-off cascades a drops-lock into the citizen's container + hides the docked toolbar | `StretchableWidgetContainerWdgt._disableDragsDropsAndEditingNoSettle` → `FrameWdgt.showViewModeInBar` (toolbar-slot collapse) |
| Pencil state shown by color only | `FrameWdgt.makePencilYellow/makePencilClear` `:536-548` |
| Internal/external switch + `makeInternal`/`makeExternal` (re-skin, unlock, reparent to world) | `FrameWdgt.coffee:177-202, 525-534` |
| Windows accept drops only while EMPTY ("Drop a widget in here" placeholder) | `FrameWdgt.coffee:398` (enable) · `:421` (disable on child landed) · `FrameContentsPlaceholderText` |
| Drag-hover hooks (a carrying-hand enter/exit pair) were dispatched every move and implemented by nobody — DELETED, since a dead extension point is re-added when a consumer exists | `_dispatchEventsFollowingMouseMove` |
| Grab origin recorded at grab (return-anchor candidate) | `ActivePointerWdgt.coffee:196` (`grabOrigin = aWdgt.situation()`) |
| Existing dwell precedents: 500ms autoscroll (wall-clock — the documented anomaly, do NOT copy) · 300ms multi-click (event-time — the template) | `ViewportWdgt.coffee:709` · `doubleClickWindowMs`, `ActivePointerWdgt.coffee:28` |
| Drag threshold 7px (also the linger radius we reuse) | `PreferencesAndSettings.coffee:54` (`grabDragThreshold`) |
| Wheel routing: to first `scrolledBy`-implementing widget on the climb from the cursor hit — **no drag gate**, so wheel-during-drag already scrolls the destination today (the carried widget rides on the hand, outside the world tree, and cannot swallow it) | `ActivePointerWdgt.processWheel` `:721-726` |
| Wheel scroll-chaining: an inner panel at its limit escalates the wheel to an outer scroll panel (can move the candidate away from under a stationary cursor) | `ViewportWdgt.wheel`, `ViewportWdgt.coffee:812-823` (`escalateEvent 'wheel'`) |
| **EPHEMERALS** (owner's term; in code: the overlay widgets a reconciler owns): declared state (a pin-out's `widgetsToBePinouted`, the drag's dwell), reconciled ONCE PER CYCLE just before paint — diff-based create / reposition-if-target-bounds-changed / destroy-when-undeclared. A HIGHLIGHT is declared the same way (`world.widgetsToBeHighlighted`, target → style; `world.dragEmbedDockBandDeclared`) and makes no widget: the cycle derives RECORDS, each filed under the widget that paints it, the outermost of its target's plane (`Highlight`) | `PinoutsOverlay.reconcile` (homepage-EXCLUDED, debug-only) · `WorldWdgt.addDragAffordanceWidgets` · `WorldWdgt._deriveHighlightRecords`, all called in `WorldWdgt.doOneCycle` before `_repaintDamagedRects` |
| Ephemeral properties: hit-test-EXCLUDED (→ non-interactable, click-through, can never steal hoverEntered/drops); shadow-free (`castsShadow: -> false` — "not anything material"); world children added last (always on top); lifecycle wholly reconciler-owned | `Widget.isEphemeral` (the per-instance `_ephemeralOverlay`), read by `Widget.isPointerTargetAt` and `Widget.skipsAddShadowManagement` |
| Producer API precedent: declare/undeclare only — `turnOnHighlight`/`turnOffHighlight` mutate the desired state, nothing touches the paint directly (menu "represents a widget" hover-highlight is the existing consumer) | `Widget.turnOnHighlight` · `MenuItemWdgt` |
| Text-ephemeral precedent: the pinout readout is a plate (`ToolTipWdgt`) anchored at `target.right()+10, top()` | `PinoutsOverlay.reconcile` |

## §3 — The model in one paragraph

Destinations alone decide whether a drop may nest (the internal/external *source-side* precondition is
deleted; `@internal` becomes derived state = "am I currently nested?"). Destinations fall into four
**receptivity tiers** (§4). The **payload class** decides whether arming friction applies: a *window* payload
must be **armed by lingering** (~450ms within a 7px radius) over the candidate before a release embeds; a
*plain-widget* payload embeds instantly into any receptive destination, exactly as today. While dragging, the
live candidate is continuously resolved (cursor anchor, innermost receptive — §5) and highlighted; the armed
state is loud and labelled ("Drop to insert into '<title>'"). View-mode destinations never accept mid-drag:
they show a lock cue, and a release near them lands the payload visibly OFFSET with a one-click
**land-and-offer pill** ("Insert" / "Edit & insert") so the intent completes without abort-toggle-redrag.

## §4 — Payload classes × destination tiers

**Payload classes.**
- **Window class** (deliberate-embed): any `FrameWdgt` (and subclasses). Protocol: a new predicate on Widget,
  suggested `requiresDeliberateEmbedding()` — base returns false, `FrameWdgt` overrides true. (Do NOT key off
  `isFrame` at call sites — capability, not type test, per the type-test-elimination convention.)
- **Plain class**: everything else (icons, text snippets, composites, sub-menus, clocks…). Behavior unchanged
  from today in every accept case.

**Destination tiers** (a classification of the widget that would win the §5 climb):

| Tier | Members | Window payload | Plain payload | Visual while hovered (drag in progress) |
|---|---|---|---|---|
| **Eager** | empty `FrameWdgt` (placeholder showing), `SimpleDropletWdgt`, `LayoutElementAdderOrDropletWdgt` | dwell-to-arm (no exception — empty windows are exactly where accidental window-nesting happens) | instant accept | bright invite highlight, immediate |
| **Willing** | edit-mode framed-citizen containers (slides, dashboards, patch, the Drawings Maker `DrawingWdgt` — their `StretchableWidgetContainerWdgt` payload), edit-mode `DocumentWdgt` scroll panel, edit-mode `PanelWdgt`/stacks/scroll panels (anything whose `wantsDropOfChild` is true) | dwell-to-arm | instant accept | candidate highlight; ring while charging (window payload only) |
| **Reluctant** | the same widgets in VIEW mode (`providesAmenitiesForEditing` true, `isInEditMode()` false — a window answers its content's mode) | never accepts mid-drag → lock cue; land-and-offer on release (§8) | same | neutral outline + "view-only" badge |
| **Refusing** | inspector panes, plot glass, full windows' chrome, anything `_acceptsDrops` false without editing amenities | inert (no cue) | inert | none |

Tier membership is *computed*, not a new stored flag: eager/willing = `wantsDropOfChild` true (the existing
predicate); reluctant = the §5 climb found no acceptor but passed a widget with
`providesAmenitiesForEditing and !isInEditMode()`; refusing = neither.

**Owner decision 4 was REVERSED 2026-07-06** (owner "keep view-locked" — see the deviations note at the top):
dashboards stay view-locked at construction, exactly like slides and docs. `SampleDashboardApp` keeps the
`slideWdgt.disableDragsDropsAndEditing()` call in its window-assembly tail, as `SampleSlideApp` and
`InfoDocs.createNextTo` (the info-doc builder) keep theirs. Only the payload-class dwell rule
above changed; no app's default editing state changed as part of this arc.

### §4.1 — Dock bands: a receptivity tier ahead of the four (`frame-lifetime-and-docking-plan.md` §2.4/§2.5)

A dock host's four edge **bands** (a host is any widget that answers `edgeDocks()`, an `EdgeDocks`: a window, and
the desktop, whose edges are the screen's) — strips `dockBandDepth` deep in from the edges of the box it offers,
a window's body or the desktop's whole box (the
preference is deliberately ≥ the strip's thickness, `frameBorderWidth + barIconSize + barRuleWidth`, so a
band is never thinner than the grip a drop produces) — are drop candidates `ActivePointerWdgt._dockBandUnderPointerFor`
checks **before** the tier climb of §4/§5 even starts, and the climb never runs at all once a band answers: a
host offering a band under the pointer wins outright over its own ordinary content receptivity, whatever tier
that content is in. Three gates keep the offer narrow:
- **Frame payload only.** `_dockBandUnderPointerFor` returns nothing unless the payload's real class answers
  `isFrame?()` (through `_dropPolicyProxy()`, so a tilted window's sugar wrapper is seen through too) — a
  plain widget never sees a band, and neither does a menu/prompt's own rows-viewport content (only the FRAME
  itself docks, never what it holds).
- **Never into your own subtree.** A host skips the offer when the dragged frame is one of ITS OWN
  ancestors (`not payloadPolicy.isAncestorOf wdgt`) — a frame never offers a slot to something it currently
  lives inside.
- **Never in view mode.** A host that holds an edit mode and is viewing offers no band, and neither does one
  standing in view-mode content (`EdgeDocks.sideOfferedAt` asks its host, `FrameWdgt.offersEdgeDocksNow`: `engagesEveryEdgeDock` and
  `sitsInViewModeContent`): the gestures that compose a viewing window refuse (a drag on a band's strip moves the
  window, and a tool band landing there would land hidden), and content in view mode takes nothing. The climb of §5 then runs as over any point of that host, finds its
  content the reluctant target (§7's `LOCKED_CUE`: the neutral outline and the view-only badge), and the
  release leaves the frame on the desktop. A toolbar is born locked, so a frame holding one, in a slot or
  floating, offers no band either: a frame released over a docked band docks at the HOST's side, when the
  point is in the host's own offer.
- Each host's docks answer `sideOfferedAt(pointInItsOwnPlane)` with the point already mapped into ITS plane
  (`screenPointToMyPlane`), so a host inside a rotated/scaled island offers the band the user is actually
  pointing at, not the unmapped screen point.
- **The desktop is asked last.** The climb goes up from the widget under the pointer and ends at the desktop, a
  host too: a window's own edge under the pointer wins over the screen's where the two meet, and elsewhere along
  a screen edge the desktop's offer holds whatever lies there (`architecture/toolbars.md` §2.1).

**Arming reuses §6 verbatim — no new timing constant.** A band candidate is `payload._dropPolicyProxy()
.requiresDeliberateEmbedding()` exactly like any other frame candidate, so the SAME per-candidate dwell/arm
state machine applies; a band even counts as its own "candidate" for the reset rule of §5 — moving from one
band to a different side of the same host, or between a band and the host's ordinary content, re-anchors the
linger and disarms, precisely as changing candidate widget does. Every frame is `requiresDeliberateEmbedding
→ true` regardless of `lifetime` (program ruling C8: ONE rule for every frame, whatever it was born as), so a
still-transient pop-up citizen (a menu, a prompt) is dwell-armed over a band too — but its GRAB has already
promoted it to `'persistent'` before the drag even begins (`FrameWdgt._reactToBeingGrabbed`: taking hold of a
menu makes it furniture at the grab, not the drop), so whatever actually lands in a slot is always persistent
furniture, never mid-gesture UI.

**Candidate highlight = the band the release would MAKE**, not the host's outline and not the strip the offer
is made from: the hand declares `world.dragEmbedDockBandDeclared {host, box}` with the answer of the host's docks to
`boxIfDocked(theFrame, side)`, and the hand stands the host's own outline down while the band is
offered (it declares no ring on the host), the host's window painting a wash over that box instead — a WASH, not
the candidate's ring (`Highlight.landingAreaStyle`: the box filled once in `dropLandingWash`, the accent at 20 %, its corners
following the host's where they meet them): the candidate's ring marks a thing, the receiver, and the band is a
place nothing stands in yet, which a ring would show as a strip of the page, selected. It is applied to a region
of the host's body rather than to a widget, in the host's plane, so it turns with a rotated/scaled host and never
reaches past it (§11). The box is the band's
place and size once docked: a toolbar's is its `dockThickness` thick at the depth in cells it stands at as it
arrives (`EdgeDockLayoutSpec.depthInCells`), a window's as thick as its payload arrives, a side column starts below a top band, and a side a band already holds previews the band that would join
it, nearest the content. `boxIfDocked` docks nothing and writes nothing. It derives the box from the terms the dock
itself would produce, each with one home the host's arrange and measure share: the spec the dock would hand
over (`EdgeDocks._specFor`), the thickness the frame measures under it (`FrameWdgt.bandThicknessUnder`), the
host's content height with one more slot (its `contentHeightWithEdgeSlot`; a window's `_steadyContentHeight`), the
placement of each band of a side (`EdgeDocks._boxesAt`), and what the frame takes of the box it is granted
(`FrameWdgt.bandBoxTakenOf`). Over a screen edge the host is the desktop, which paints the wash itself, under
whatever stands there.

**Release outcome (§7): docks, not embeds.** An ARMED release resolved to a band skips the ordinary
`_beforeChildDropped` content hand-off (a dock takes a slot BESIDE the host's content, never instead of it)
and instead calls `target.add wdgtToDrop, dockSide: <the band's side>`, which arms a fresh
`EdgeDockLayoutSpec` at that side (`EdgeDocks.dockNoSettle`; it records the payload's arrival thickness unless the payload declares its own `dockThickness`, for a toolbar
standing somewhere as it arrives its depth in cells as it stood, and the extent the frame arrives with, which it takes back as it leaves) — the side is always the
DROP's, never any default the payload might otherwise declare for itself.

## §5 — Candidate resolution (owner decisions 1 + 3)

Runs on every pointer move while float-dragging (hook: `_dispatchEventsFollowingMouseMove` — the hand's own
over-list dispatch loop; the resolver is the same climb `dropTargetFor` does at release, so move-time preview and release-time outcome CANNOT disagree).
**For a frame payload, this entire climb is subordinate to §4.1's dock-band check**, which runs first: a host
offering a band under the pointer wins outright and the climb below never runs for that event.

- **Anchor = the cursor point** (decision 1). The hit-test is `topWdgtUnderPointer()`; the dragged widget's own
  bounds/center are irrelevant. A huge window dragged by its corner embeds only if the *cursor* is over the
  destination — predictable, matches every OS; the highlight communicates it.
- **Candidate = the innermost receptive widget on the parent-climb from the hit** (decision 3, uniform at all
  depths; the climb starts where `dropTargetFor`'s does, `ActivePointerWdgt._dropClimbStart` — over a page
  window's gutter at the page's receiver, over a viewport's plane margin at its plane, over the own body of a window
  around such a viewport at that plane — while the dock offer
  is consulted first, from the hit itself):
  climb until `wantsDropOfChild(payload)` is true, exactly as `dropTargetFor` — with TWO additions:
  1. **The world is never a "candidate"** for embed UX. If the climb reaches `world`, there is no candidate: no
     highlight, no dwell, release lands on the desktop (today's behavior, untouched).
  2. The climb also records the innermost **reluctant** widget it passed (for the lock cue + §8 pill). If an
     acceptor exists BELOW a reluctant ancestor, the acceptor wins and the reluctant ancestor is ignored -- which,
     with view mode inherited downward, happens only across a window with its own pencil (or a fixed edit mode: a
     folder, the bin): below a holder in view mode, nothing else accepts.
- **Per-candidate dwell; candidate change = full reset.** The charge accumulator, armed state, and all visuals
  belong to the current candidate. When the resolved candidate changes (deeper container entered, target left,
  view/edit differs), charge drops to zero and arming restarts. No depth-scaled timings, no dwell-to-descend,
  no escalation-outward — one rule everywhere, learnable in one encounter. Transiently crossing a nested willing
  widget while repositioning inside an armed slide WILL disarm; accepted simplicity — the always-visible
  highlight + label make the current candidate unambiguous, which is the actual safety property.
- Special-case preserved: `BinOpenerWdgt` keeps its `wantsToBeDropped`-style world-forcing; the base
  `wantsToBeDropped` protocol survives for such widgets even though `FrameWdgt` stops overriding it.

## §6 — State machine + timing constants (window payloads; plain payloads skip CHARGING and are armed on entry)

States, per drag: `FREE` (no candidate) → `CANDIDATE` (over an eager/willing target, charge 0) →
`CHARGING` (pointer lingering: stays within LINGER_RADIUS_PX of the linger origin) → `ARMED` →
(release = embed). Parallel state `LOCKED_CUE` while the resolution yields only a reluctant widget.

Transitions:
- `CANDIDATE → CHARGING`: immediately (linger origin = entry pointer position + THAT event's timestamp).
- **ARMED decision = pure event-time ELAPSED: `event.time − lingerOrigin.time ≥ DWELL_ARM_MS`,** evaluated at
  EVERY input event over the candidate — pointer moves within the radius, wheel events, and the RELEASE
  itself. No accumulator, no per-event credit. Any pointer-move event landing beyond LINGER_RADIUS_PX of the
  origin RE-ANCHORS the origin (position + timestamp), so a transit across a big target never arms no matter
  how slow — arming requires one unbroken ≥450ms stay inside a 7px circle, and between events the pointer
  cannot move, so per-event checking is exact. (Never wall-clock in the decision — the `doubleClickWindowMs`
  pattern; the 500ms autoscroll `Date.now()` remains the one anomaly, not copied.)
  - A genuinely FROZEN hold arms correctly: the release event sees the full elapsed time. This is the
    S2-VALIDATED case — spike telemetry (plan §2) measured real still-holds of 3644/3762ms purely from event
    timestamps, while proving the mouse emits ZERO move events when truly still.
  - ⚠ REVISION RECORD (2026-07-06): v1 of this section specced a per-event GAP-CREDIT accumulator
    (`min(gap,100ms)` per event), premised on hand-tremor event streams during "still" hovers. The S2
    hardware spike FALSIFIED the premise (zero events while still → credit freezes; release top-up made
    outcomes inconsistent). This elapsed-time decision + clock-driven feedback (next bullet) is the single
    pre-authorized reframe; the falsified accumulator is not to be re-attempted.
- **Ring feedback is PRESENTATION, driven by the established time-animated-widget pattern** (the analog
  clock precedent, `src/apps/AnalogClockWdgt.coffee:99-108`): the charging-ring ephemeral steps on
  `world.steppingWdgts`, filling over wall time from the linger origin (quantized to RING_STEPS), and while a
  test plays (`aTestIsPlaying()`) follows the harness's virtual pacing exactly as live clocks already do
  in byte-exact tests. The decision NEVER reads ring state; production users always SEE the ring fill during
  a sincere hold (cycles never stop), so an armed release is never a surprise — the loud-armed-state promise
  is kept by feedback, not by crippling the decision rule.
- `CHARGING → ARMED`: the elapsed predicate above, evaluated per event; the ARMED state then LATCHES while
  the cursor stays within the same candidate's bounds (aiming movement no longer re-anchors — see below).
- **`ARMED` persists while the cursor stays within the SAME candidate's bounds** — the linger requirement
  applies only to arming; after arming, the user must be free to move to aim the drop point. Leaving the
  candidate (or candidate change) → instant disarm → `FREE`/`CANDIDATE` for the new resolution.
- Any state, release: see §7. Esc during drag: cancel to `grabOrigin` (VERIFY current Esc-cancel behavior at
  implementation; `grabOrigin` is recorded at `ActivePointerWdgt.coffee:196`).

| Constant | Value | Rationale |
|---|---|---|
| `DWELL_ARM_MS` | 450 | Snappy end of the spring-loaded-folder range; consistent with the codebase's two 500ms dwells |
| `LINGER_RADIUS_PX` | 7 | = `grabDragThreshold` — reuse the constant, one notion of "stationary" |
| `RING_STEPS` | 5 | quantized progress (90ms/step) — discrete steps; ring animates via stepping (clock pattern), decision is event-time |
| ~~`OFFSET_LANDING_PX`~~ | 24 | **DROPPED with §8/§9** (2026-07-06) — never implemented, and no such constant exists in the tree; a refused release lands where it was released, with no offset (§7) |

Optional refinement, banked not specced: a size sanity check (window payload ≤ ~⅔ of candidate area to arm).
Deterministic and cheap; add only if real-world accidents demand it.

### §6.1 — Wheel-scrolling the destination mid-drag (owner decision 6)

Wheel-during-drag **already works today**: `processWheel` routes to the first `scrolledBy`-implementing widget on
the climb from the cursor hit with no drag gate, and the carried widget rides on the hand outside the world
tree, so it cannot intercept (§2 receipts). This spec KEEPS it and promotes it to the first-class way of
reaching an off-view insertion point — for window payloads it is the ONLY scroll channel, since §12 gates
edge-auto-scroll OFF for them (explicit intent replaces implicit surprise). Rules:

1. **Wheel never resets the linger.** The linger radius tests *pointer* position only; wheel/trackpad
   scrolling doesn't move the pointer, so this falls out naturally — stated here so nobody ever "hardens" the
   reset to any-input.
2. **Wheel events are evaluation points for the elapsed-time decision** (§6): they don't move the pointer,
   so the linger origin stands and elapsed keeps growing through a scroll — a user who scrolls to find the
   spot typically arrives already armed, and each wheel event lets the logical armed bit flip visibly
   mid-scroll. (Deliberately NOT instant-arm-on-wheel: trackpad momentum deltas can arrive un-aimed during
   transit; banked as a possible accelerator, like the modifier key.)
3. **Candidate identity governs, re-resolved per event, and scrolling usually preserves it.** Content sliding
   under the stationary cursor changes what the hit-test returns, but the climb resolves to the same
   container → charge/armed persist. Two genuine candidate changes, both handled by the general
   reset-on-candidate-change rule (the highlight announces them):
   - a *nested* receptive container scrolls under the cursor → candidate switches to it, charge resets;
   - **scroll-chaining** (inner panel at limit escalates to an outer panel, §2) carries the candidate
     away from under the cursor (its on-screen position rides the outer scroll) → disarm. Correct: the
     thing being aimed at literally left.
4. **View-mode (reluctant) destinations still scroll.** View mode locks *editing*, not reading; wheel over
   them behaves as today, with the lock cue simply staying up.
5. In flowing documents the insertion point at release follows the cursor position within the (now scrolled)
   flow — existing behavior, nothing new needed.

## §7 — Release-outcome matrix (window payload)

| Release while… | Outcome |
|---|---|
| `FREE` (no candidate / over world) | Lands on world at release point. Today's move-over, byte-for-byte the goal. |
| `CANDIDATE`/`CHARGING` (not yet armed) | Lands on world at release point (it IS the common move-over — no bounce, no scold). **EXCEPTION — sticky re-embed (owner-approved 2026-07-06, plan Phase 3.5):** if the resolved container IS the payload's CURRENT parent (a nested window merely being repositioned within its own container), it STAYS nested with no dwell — only embedding into a NEW container requires arming. |
| `ARMED` | **Over ordinary content:** embeds — same call sequence as today's accepted drop (`_beforeChildDropped` → `add` → settle → `_reactToChildDropped`/`_reactToBeingDropped`, `ActivePointerWdgt.drop`). **Over a dock band instead (§4.1, frame payloads only):** docks — `_beforeChildDropped` is skipped (a dock takes a slot BESIDE the host's content, not instead of it) and `target.add wdgtToDrop, dockSide: <the band's side>` arms a fresh `EdgeDockLayoutSpec` there (`EdgeDocks.dockNoSettle`). |
| `LOCKED_CUE` (over reluctant only) | Lands on world at the release point — a plain move-over, NO offset. (An earlier draft offset the landing + offered a pill, §8; both were DROPPED 2026-07-06 — the payload just lands normally where released.) |

Plain payloads: unchanged accept behavior (instant embed over eager/willing); over a reluctant (view-mode)
container they land on the world at the release point, same as a window (the container refuses the drop, so the
payload stays on the desktop where it was released).

## §8 — The land-and-offer pill (reluctant destinations) — ❌ DROPPED 2026-07-06

> **NOT IMPLEMENTED / owner-rejected 2026-07-06.** The pill was built and working (a MenuWdgt transient with
> Insert / Edit & insert) but the owner found the popup too intrusive. A reluctant drop now simply lands the
> payload on the world at the release point (§7). The design below is kept as a record, not a spec to build.

A small transient widget placed adjacent to the landed payload (world child, above it):

> **"NYC: traffic" is in view mode** — [ **Insert** ] [ ✎ **Edit & insert** ]

- **Insert**: embeds programmatically (same reaction sequence as an accepted drop); destination STAYS in view
  mode. (Programmatic `add` does not consult `wantsDropOfChild` — only the hand's climb does — so this is
  mechanically clean; VERIFY against the slide container's add path at implementation.)
- **Edit & insert**: calls the content's `enableDragsDropsAndEditing` (the edit toggle's knob moves to the pencil, toolbar appears),
  then embeds. Leaves the destination open for follow-up arranging.
- **Dismissal is event-driven, never timed** (determinism): next pointer-down outside the pill, Esc, or
  grabbing the landed widget again. No auto-fade timeout.
- The pill is **NOT an ephemeral** (its buttons must receive clicks, so it CANNOT be hit-test-excluded — an
  earlier draft of this spec got that wrong). It is a real transient widget of the MENU family, which already
  owns the dismiss-on-outside-click behavior. It IS excluded from world-snapshot serialization (follow
  whatever transient-exclusion pattern menus/tooltips use — VERIFY in `src/serialization/`).

This replaces "abort drag → find pencil → click → re-drag" with one click, without ever letting a timer pierce
the view-mode promise: modifying a view-mode container always requires an explicit click.

## §9 — Unarmed-release teaching hint — ❌ DROPPED 2026-07-06

> **NOT IMPLEMENTED / owner-rejected 2026-07-06.** The hint was built and working (a click-through text
> ephemeral) but it fired on EVERY unarmed window release over a container — far too often. An unarmed release
> now just lands on the world (§7) with no hint. The design below is kept as a record, not a spec to build.

Releasing a window payload over a willing candidate *before* armed is ambiguous (move-over vs. failed embed
attempt by someone who doesn't know the dwell). The drop behaves as move-over (§7) — but show a small
non-blocking hint near the landing: *"On desktop — to insert into 'NYC: traffic', hold still over it while
dragging."* Same event-driven dismissal as the pill (next pointer-down), no timeout, purely informational, no
buttons. This is the discoverability backstop: the mechanic explains itself at the exact moment of failed
intent, at zero cost to deliberate move-over users (who click next and never parse it).

## §10 — Title-bar changes (Phase 5 as-built — SLIMMED)

The internal/external switch button is DELETED outright (not repurposed). A window's internal-ness is now
DERIVED from parentage (`FrameWdgt.isInternal` = "am I nested" = my parent is neither the world nor the hand),
and the whole-window skin (body appearance + title-bar appearance/colors) FOLLOWS it automatically on every
re-parenting (`_reactToBeingAdded` re-applies it, skipping the transient pick-up by the hand): drag a window into
a container → the card look (the card radius, a `line` stroke); out to the desktop → the window look (the window radius,
a `frame` stroke). So the manual toggle has no job left.
(A window built `internal=true` and then nested via `container.add` — a dashboard/document plot — ends up
byte-identical to the old stored-flag path, because the full skin re-derives to internal on that add.)

1. **Internal/external switch → DELETED.** `wantsToBeDropped` (the `@internal` self-gate), `makeInternal`,
   `makeExternal`, `createAndAddInternalExternalSwitchButton`, the `internalExternalSwitchButton` field, the
   `alwaysShowInternalExternalButton` handling, and the whole internal/external icon family (the two icon-button
   classes + their icon widgets + their appearances) are all removed, plus the now-dead
   `holderWindowMadeIntoExternal` of the ratio-locked widgets (`RatioLockedWdgt`). **No eject button:** dragging a nested
   window OUT to the desktop already ejects it (Phase 3's rule flip — an unarmed release over the world detaches;
   sticky re-embed only keeps it nested when released over its own container). The `internal` /
   `alwaysShowInternalExternalButton` constructor args (4th/5th at every `new FrameWdgt …, true, true` site)
   become INERT (retirement is a deferred sweep); deserialization ignores any stored `internal`.
2. **Edit button (pencil) unchanged in kind, moved in place.** NO pencil↔eye glyph swap (owner cut it 2026-07-06);
   `makePencilYellow`/`makePencilClear` stay (yellow = editing, clear = view). With the switch gone, the pencil
   simply takes the now-vacant rightmost title-bar slot (the label extends by one slot; the pencil's collapse
   threshold retightens to match).
3. Not done: the optional edit-mode title-bar tint (deferred).

## §11 — Visuals: nearly everything is an EPHEMERAL (owner direction 2026-07-06)

**The delivery mechanism for all non-interactable visuals is the existing ephemeral/overlay system (§2
receipts): declare desired state; the per-cycle reconciler (runs after events + layout flush + hover re-sync,
immediately before paint) creates/moves/destroys the overlay widgets — or, for a highlight, derives the records
its painter paints.** Nothing is baked into any target's
back-buffer (the unified-shadow doctrine holds for free — `castsShadow: -> false` is literally its
expression here), nothing can intercept input (hit-test-excluded by construction), and no widget being
highlighted/decorated carries any state about its own decoration. Per element:

| Element | Mechanism | Spec |
|---|---|---|
| Candidate highlight | **A HIGHLIGHT RECORD — declared like an ephemeral** (`widgetsToBeHighlighted.set candidate, style` on resolution, delete on candidate change), painted by the outermost widget of the candidate's plane (`Highlight`) | 2px (logical) rounded outline just inside the box the candidate presents to an overlay (`boxPresentedToOverlays`: its `clippedThroughBounds`; a viewport keeping a margin presents its plane box); the accent (`dropCandidateOutline`), 2 px (`dropOutlineWidth`), its corners following the target's own (`Widget.cornerRadiiFollowingMyOutline`). The style rides the declaration (a Map target → style: `Highlight.candidateOutlineStyle`) |
| Dock band highlight (§4.1) | **A HIGHLIGHT RECORD keyed to a BOX, not a widget** (`world.dragEmbedDockBandDeclared {host, box}`): a band is a region of its host's body, not a widget, so it rides its own declaration slot instead of the `widgetsToBeHighlighted` channel above — the host's own candidate outline stands down for as long as a band is offered | A WASH, not the row above's ring (`Highlight.landingAreaStyle`, `dropLandingWash`: the accent at 20 %): the band is a place nothing stands in yet, where the candidate is a thing; laid over the box of the band the release would make (`EdgeDocks.boxIfDocked`: its place and size once docked) rather than a widget's bounds; in the host's plane, painted by the host's window (the desktop paints its own), so it turns with a rotated/scaled host and never reaches past it |
| Charging ring (the radial timeout) | **EPHEMERAL anchored to what the hand carries, and a STEPPING one** (the analog-clock pattern, `AnalogClockWdgt.coffee:99-108`): fills over wall time from the linger origin in production; while a test plays (`aTestIsPlaying()`) follows the harness's virtual pacing like the clocks already do in byte-exact tests. Reconciler positions it where the armed label stands (the row below: `WorldWdgt.dragAffordancePlaceBy`); repaints only on quantized step change | Radius ~9px; RING_STEPS discrete segments; PRESENTATION ONLY — the armed decision is §6's event-time elapsed check and never reads ring state |
| Armed label | **EPHEMERAL — text type**: words on the plate every floating label wears (`ToolTipWdgt`) | Below what the hand carries, or above it where below would fall past the screen's bottom, and inside the screen (`WorldWdgt.dragAffordancePlaceBy`, from the carried box the hand declares): "Drop to insert into '<title>'" (title truncated ~24 chars); over a dock offer, "Drop to dock at the <side> of '<title>'" |
| Lock badge (reluctant) | **EPHEMERAL anchored to the destination's title bar** — deliberately NOT a state change of the real edit toggle: it never leaks state into `FrameWdgt`/button rendering, and vanishes by undeclaration | A `line`-coloured outline (`dropReluctantOutline`, the candidate's width) on the destination + a "view-only" badge on the same plate as the armed label, inside the top right corner of the box the destination presents (`dragBadgeInset`) |
| §9 teaching hint | **EPHEMERAL — text type.** Non-interactability is exactly right here: it is click-THROUGH (the next click acts on the world AND dismisses it — the pointer-down handler drops the declaration) | One line near the landing; no buttons, no timeout |
| §8 land-and-offer pill | **NOT an ephemeral — it has buttons.** Interactability violates the ephemeral definition; it is a real transient widget of the menu family (menus already own dismiss-on-outside-click) | See §8 |
| ~~Refused-landing nudge~~ | **DROPPED with §8** — it was to be neither an ephemeral nor a widget of its own, but a transient movement of the real landed widget (2-frame quantized) | Moot: a refused release lands where it was released, unnudged (§7) |

Implementation note: the drag ephemerals are PRODUCT features — they live on the shipped path
(`WorldWdgt.addDragAffordanceWidgets`), NOT the homepage-excluded pin-out overlay (`PinoutsOverlay`).

## §12 — Engineering + determinism notes

- **Hook point**: candidate resolution + state machine live off `_dispatchEventsFollowingMouseMove`
  (`ActivePointerWdgt.coffee:933-963`); the hit-test already runs there every move, so the added cost is the
  short parent-climb. `drop()` (`:247`) loses the `wantsToBeDropped`→world forcing branch for windows (keeps it
  for `BinOpenerWdgt`-style widgets) and gains the ARMED/unarmed branch.
- **Sticky re-embed (§7 exception, Phase 3.5): identify the window's OWN container by the pre-grab parent, not
  the live parent.** While float-dragging, the payload's `.parent` is the HAND (`grab()` reparents it to the
  hand via `@add`), so `wdgtToDrop.parent` at drop time is useless for "is this the same container it came
  from?". Instead read **`@grabOrigin.origin`** — `situation()` records `{origin: @parent, …}` at grab time
  (`ActivePointerWdgt.coffee`, in `grab()` just BEFORE `@add aWdgt`), so it is exactly the PRE-grab container.
  In the window / not-armed branch: `stickyTarget = @dropTargetFor wdgtToDrop` (the same climb the preview and
  the armed branch use); if `stickyTarget isnt world and stickyTarget is @grabOrigin.origin`, nest there (no
  dwell, no offset) instead of defaulting to world. This turned `grabOrigin` from write-only dead state into a
  live read; it is set on every hand-grab path (direct `grab()`, and `pickUp()` → `grab()`) and overwritten by
  each grab, so it is always the current payload's origin at `drop()`. `world.hand` is not in `world.children`,
  so the dragged payload is excluded from `topWdgtUnderPointer`/`dropTargetFor` — the climb resolves to the real
  container under the cursor, never the payload itself.
- **Ephemerals: separation of concerns + a free synergy.** The state machine (§6) only mutates declarative
  state (which candidate, which charge step, armed?, lock cue?); the reconciler turns state into pixels once
  per cycle pre-paint. Because the reconciler already repositions overlays when the target's paint bounds
  change (`hasMaybeChangedPaintBounds` → re-apply the box the target presents), the candidate highlight tracks the
  destination through §6.1 wheel-scrolling and through any layout settle FOR FREE — no per-event visual
  bookkeeping. And since ephemerals are hit-test-excluded, no overlay can ever perturb candidate resolution,
  `hoverEntered` dispatch, or the drop climb (no feedback loops between feedback and input).
- **Landed (Phase 1): the `isEphemeral` capability** (the owner's term, as a capability on `Widget`).
  `Widget.isEphemeral()` — backed by the per-instance `@_ephemeralOverlay` flag — is the ONE check behind
  hit-test exclusion, casting no shadow (a plate alone casts one: `ToolTipWdgt.castsShadow`), being left out of a copy or a save of what it stands in, at
  whatever depth (`Widget.isLeftOutOfCopiesAndSaves`, which answers it) and "reconciler-owned lifecycle". `topWdgtUnderPointer` reads the single
  `!m.isEphemeral()` where it used to enumerate per-type marker predicates, one per overlay kind (a pin-out
  label's `wdgtThisWdgtIsPinouting` survives only as its back-reference to its target, not as the hit-test
  gate) — so this spec's own new ephemeral types
  (ring, label, badge, hint) cost that list nothing. (Capability, not `instanceof` — per the
  type-test-elimination convention.)
- **Event-time decision, clock-driven feedback**: the arming DECISION derives only from input-event
  timestamps (macro tests synthesize them, so arm/re-anchor/disarm are exactly testable at `speed=fastest`
  with speed-invariant references); the ring/pulse ANIMATIONS ride the stepping + `aTestIsPlaying()`
  pattern that already keeps live clocks byte-exact in the suite.
- **Auto-scroll interaction** (behavior change to gate): with windows always droppable,
  `maybeStartAutoScrollForDraggedWidget` would begin edge-scrolling scroll panels during window drags (today
  external windows skip it — `ActivePointerWdgt.coffee:957`). Gate edge-auto-scroll OFF for window payloads
  (dragging a window across a big scroll panel must not scroll it).
- **Serialization/migration**: `@internal` is currently real state (constructor arg, presumably serialized).
  On load of old snapshots: ignore the stored value, derive from parentage. VERIFY against
  `docs/architecture/serialization-duplication-reference.md` for how retired props are handled.
- **Homepage build**: all of this is product code (no `if Automator?` guards needed except in any test-only
  instrumentation).

## §13 — Behavior-change + SystemTest inventory

**Semantics CHANGED (tests need rework, not just recapture):**
- `macroInternalVsExternalWindowDrop` — the internal/external distinction disappears; rewrite as the new pair:
  armed-drop nests vs. unarmed-drop lands on world (same "move the panel, see who travels" assertion style).
- `macroLockedDocumentRejectsDrop` — refused drop now lands OFFSET + pill; extend to click **Insert** and
  assert the embed.
- `macroInternalWindowDroppedIntoWindowFits`, `macroWindowWithAClockInAWindowConstructionTwo`,
  `macroResizeWindowContainingInternalWindow`, `macroClosingInnerWindowKeepsOuter` — wherever the macro drops a
  window, insert a linger (synthesized stationary time ≥ DWELL_ARM_MS) before release. VERIFY which of these
  construct programmatically vs. by drop.
- Sample apps: dashboard opens edit-ON (pixel change: toolbar visible → recapture + intent update).

**Semantics UNCHANGED (plain payloads — the payload-class rule is what protects these):**
`macroIconDroppedIntoDocumentFlows`, `macroDocumentPreservesDroppedWidgetSizes`,
`macroConstrainingStackForcesDroppedWidgetsToFullWidth`, `macroCompositeDragsAsUnitIntoScrollPanel`,
`macroSubMenuDroppedIntoPanelPinsItself`, `macroInspectorRejectsDrops`.

**NEW macros — as-built status** (Phase 6 closeout, 2026-07-06):

- ✅ **AUTHORED** (spec name = actual `SystemTest_macro…` name): linger-arms-then-drop-embeds =
  `DragEmbedWindowLingerArms` · slow-transit-never-arms (= slow-transit-re-anchors-never-arms) =
  `DragEmbedWindowTransitNeverArms` · release-while-charging-lands-on-world =
  `DragEmbedReleaseWhileChargingLandsOnWorld` · armed-persists-while-aiming-within-candidate =
  `DragEmbedArmedPersistsWhileAiming` · candidate-change-resets = `DragEmbedCandidateChangeResets` ·
  still-hold-then-release-ARMS = `DragEmbedStillHoldReleaseArms` (Phase 6) ·
  window-drag-does-not-autoscroll-scrollpanel = `DragEmbedWindowDoesNotAutoscrollPanel` (Phase 6). Drag-OUT
  ejection (what the cut eject-button did) is covered by `DragEmbedRepositionNestedWindowStaysWithoutDwell`
  case B (Phase 3.5); the internal/external rework is `InternalVsExternalWindowDrop` (armed-nests vs
  unarmed-lands, Phase 3).
- ❌ **MOOT** (feature cut/rejected — nothing to author): view-mode-cue + pill-Insert · pill-Edit&insert
  (pencil→eye + toolbar) · eject-button-pops-out-nested-window · dashboard-edit-on · the "+hint" on
  release-while-charging. (§8/§9 dropped; pencil↔eye / eject / switch cut in Phase 5; dashboards kept view-locked.)
- ⏸ **NOT AUTHORED — deliberate, documented** (not silent): **eager-empty-window-still-requires-dwell-for-window-
  payload** — skipped as a duplicate: its code path is identical to release-while-charging-lands-on-world (an
  unarmed window → sticky-fail → lands on world), differing only in the target widget's appearance (empty window
  vs panel), so it adds no mechanism coverage. **wheel-mid-drag-scrolls-destination-while-elapsed-grows** and
  **scroll-chaining-mid-drag-disarms** — deferred: the underlying wheel-during-drag behavior is pre-existing
  (§6.1 receipts, unchanged by this arc), and a byte-exact screenshot test needs heavy nested-panel /
  scroll-chaining fixtures with real determinism risk for low marginal assurance. Banked for a future session.

## §14 — Open items

**EXECUTION PLAN: `docs/archive/drag-embed-implementation-plan.md`** (2026-07-06) — spikes S1-S3 + Phases 1-6, fresh
anchor table verified on `b91cd9b5`.

- ~~NEEDS OWNER SIGN-OFF: the §4 payload-class rule~~ → **APPROVED 2026-07-05** (header decision 5). All
  design decisions are now owner-settled.
- VERIFY items CLOSED 2026-07-06 (receipts in the plan §1): **Esc-cancel of drags does NOT exist**
  (snap-back would be NEW functionality; out of scope, offset landing suffices — NOTE: `grabOrigin` WAS
  write-only dead state as of this verify, but Phase 3.5 now READS `grabOrigin.origin` for the sticky-re-embed
  parent check, §12; it is still not used for any Esc-cancel/snap-back); **the world serializer walks ALL world
  children as snapshot roots** → live ephemerals are NOT
  auto-excluded; the plan's Phase 1 adds explicit exclusion via the `isEphemeral` capability + witness probe.
- VERIFY items remaining (owned by plan phases): programmatic-add path into slide containers for the pill's
  Insert (Phase 4); which changed-tests construct vs. drop (spike S3); whether real-mouse hover event streams
  fill the gap-credit (spike S2 — THE critical empirical unknown, fallback pre-selected).
- Deferred, deliberately: ghost/preview insertion (feedforward); "embed into…" menu verb; modifier-key
  dwell-skip accelerator; the size sanity check (§6); long-press-to-tear (rejected for now by owner decision 2);
  retiring the `FrameWdgt` constructor's `internal`/`alwaysShowInternalExternalButton` args (follow-up sweep).
