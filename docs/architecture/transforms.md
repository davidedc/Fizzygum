# Affine widget transforms (rotate / scale islands)

How Fizzygum rotates and scales a widget subtree **now**. This is the present-tense
reference for the transform subsystem: the "island" model, the canonical
`TransformSpec`, the two-vocabulary geometry law, layout coupling, input plane-mapping,
the rendering/caching path, and how duplication/save preserve a transform.

Related evergreen docs (do not duplicate — this doc points):
- Two-vocabulary geometry naming, the full table of methods: `docs/archive/affine-geometry-api-plan.md`.
- Integer placement/sizing policy: `docs/architecture/integer-pixel-placement-and-sizing.md`.
- Layout / settle / arrange mechanics: `docs/architecture/layout.md`.
- Serialization/duplication internals: `docs/architecture/serialization-duplication-reference.md`.

---

## 1. The mental model: a transform is an "island", not a widget property

A widget carries no rotation/scale of its own. A transform lives on an **island** — a
`TransformFrameWdgt` (`src/TransformFrameWdgt.coffee`) that wraps exactly one content
subtree and owns one `TransformSpec`. The island is the Squeak/CSS-compositor primitive:
an **invisible clipping frame** that rasterizes its content **un-transformed** into a back
buffer, then composites that buffer **through the transform** at paint time.

Everything inside the island uses ordinary absolute Fizzygum coordinates as if the island
were untransformed — the **virtual plane**. The transform is applied only at composite
time. So layout, arrange, settle, and content code never see the matrix; only rendering,
damage-mapping, and hit-testing do.

`TransformFrameWdgt extends PanelWdgt` to inherit `ClippingWdgt`'s clipping: a
clipping frame whose bounds-recursion terminates at itself and whose children clip to its
box. The island's own `@bounds` is the **slot box** — integer, axis-aligned, absolute,
ordinary Fizzygum geometry that layout sees. The frame paints no chrome of its own
(`@appearance = @color = @strokeColor = undefined` in the constructor), so an **identity** island
is byte-for-byte just its children painted normally.

**Dormant guarantee.** When a spec is identity (`TransformSpec::isIdentity` — an exact test
on the canonical scalars, `rotationDegrees % 360 == 0 and scale == 1`), every override in
`TransformFrameWdgt` falls back to stock `PanelWdgt`/`Widget` behaviour via `super`. An
identity island is a plain invisible clipping panel; the whole feature adds zero behaviour
on any hot path when no non-identity island exists. This is why the subsystem can ship
"always on" — off-island code paths are unchanged, object-for-object.

### 1.1 Two island classes

- **`TransformFrameWdgt`** — the base island. A **fixed figure** for its parent's layout:
  it reports a claimed extent, is never stretched, and does **not** define `_reLayoutChildren`,
  so a free-floating child's `_invalidateLayout` climb stops at it. This is the
  explicitly-authored island.
- **`TrackingTransformFrameWdgt`** (`src/TrackingTransformFrameWdgt.coffee`) — a *size-
  tracking* variant whose slot (`@bounds`) **hugs** its content child's bounds. It defines
  `_reLayout`/`_reLayoutChildren`, so it participates in the settle loop's ordered up-edge
  like `VerticalStackPanelWdgt`/`ViewportWdgt` (tracking-container capability is a
  *class*, never a per-widget flag). It also carries the **layout-transparency** overrides
  (§5). `implementsDeferredLayout` is pinned `false` so defining `_reLayout` does not flip
  its resize classification away from the base island's.

### 1.2 Rotation/scale "sugar" on a plain widget

Any widget can be rotated/scaled without an author ever naming an island. `Widget`
(`src/basic-widgets/Widget.coffee`) exposes the property sugar `setRotationDegrees` /
`setScaleFactor` (self-settling wrappers over `_setRotationDegreesNoSettle` /
`_setScaleFactorNoSettle` → `_changeTransformSugarNoSettle`). The shared core finds the enclosing
**sugar** island (`_enclosingSugarIsland` — one that `_materializedBySugar` **and** wraps exactly
this widget as sole content), applies the partial spec change, and:

- If none exists and the target is non-identity, **materializes** one in place
  (`_materializeSugarIslandNoSettle`): creates a `TrackingTransformFrameWdgt`, sets
  `_materializedBySugar = true`, homes it into the widget's former parent slot + layoutSpec
  (position-invariant — no z-order raise; the placement spec rides across as `_addNoSettle`'s
  `layoutSpec:` argument, and the content-stack knob is pre-seeded onto the still-empty island
  before the homing — §5.4), then reparents the widget into it as a free-floating child. There is
  no hand-carry method: container-side reads resolve the shared knob SLOT-FIRST through
  `Widget::contentStackSpec`, which is what retired it.
- **Dematerializes** the island if the spec returned to identity
  (`_dematerializeSugarIslandIfIdentityNoSettle`), reparenting the widget back at the island's
  index + layoutSpec and dropping the empty island — restoring the exact pre-materialize structure.

Only a **sugar-materialized** island auto-removes at identity; an explicitly-authored island
stays (merely dormant). The `_materializedBySugar` boolean serializes, so a saved-then-
reloaded sugar island stays sugar-removable. The getters `rotationDegrees()` / `scaleFactor()`
mirror the sugar setters' scope; `accumulated*()` walks **all** ancestor islands (sugar +
explicit) for the total visual transform (rotations sum, scales multiply — a similitude); `isVisuallyTransformed()` asks
whether any strict ancestor island is non-identity, even where their turns cancel (a compensating wrapper's do).

---

## 2. `TransformSpec`: the canonical description

`src/TransformSpec.coffee` describes a **similitude** — uniform scale + rotation about an
anchor. The design rule: **the scalars are canonical and exact; the 3×2 matrix is derived on
demand and never stored as truth.**

- **Canonical scalars (the only serialized state):** `rotationDegrees` (float),
  `scale` (float > 0), `anchor` (`undefined` ⇒ slot-box centre, else a `Point` in slot-box/plane
  coords), `claimsSpace` (layout-coupling mode, §5). Extracting angle/scale back out of a
  matrix is what forced Lively's epsilon-hacks — Fizzygum never does it, so `isIdentity`'s
  `% 360 == 0` / `== 1` tests stay exact.
- **IMMUTABLE.** A `TransformSpec` is never mutated after construction: the owning island
  replaces its whole spec through the withers (`withScale` / `withRotationDegrees` /
  `withAnchor` / `withClaimsSpace`), each returning `this` when the value is unchanged and a
  fresh spec (through the constructor, preserving its `scale > 0` normalization) otherwise.
  The withers are deliberately named `with*`, not `set*` — a `set*` name would collide with
  the widget-side self-settling wrappers and false-trip the layering gate. Being an immutable
  value it declares `keptByReferenceOnDeepCopy`, so deep copies share the spec instance.
- **Matrix is cheap and derived.** `matrixForSlot(slotBounds)` returns `{a,b,c,d,e,f}` for
  `p' = A + s·Rot(θ)·(p − A)` mapping slot/virtual coords up to the island's **parent** plane;
  `inverseMatrixForSlot` is its exact inverse (for hit-testing). Because the matrix is derived
  there is no cached-matrix bookkeeping to get wrong under `deepCopy` — only scalars serialize.
- **Point maps:** `mapPoint` (forward, virtual → parent plane) and `inverseMapPoint`
  (parent → virtual). There is deliberately no `inverseMapRect` / `compose` / `inverseMapVector` —
  point-map both endpoints and subtract for deltas.
- **Rect maps — two twins:**
  - `mapRect` (via `_mapRectWithMatrix`) → the **integer, padded** AABB of the 4 transformed
    corners (floor mins, ceil maxes, **+1px** for AA bleed). This is the **damage / footprint**
    box, safe to feed the damage-rect machinery unchanged.
  - `mapRectExact` (via `_mapRectExactWithMatrix`) → the **exact, unpadded, possibly-fractional**
    AABB of the same corners. This is the **screen-family** backing store — never fed to
    layout/moveTo. Kept as a parallel method so `mapRect`'s proven damage padding stays
    byte-untouched.
- **Trig.** `_cosSin` returns exact `[1,0]` with **no trig call** for a zero angle (identity
  and pure-scale specs have no trig dependency); a non-zero angle calls plain `Math.cos/sin` —
  which on the reference-matched pages IS the shared deterministic fdlibm port, and on the native
  page is the platform's own (§9). `Math.PI` and `Math.sqrt` are IEEE-exact across engines,
  so the sweep-square and matrix `e/f` terms are deterministic.

---

## 3. The two-vocabulary geometry law

Under an island, a widget's screen position is **not** its bounds position. Fizzygum resolves
this by splitting the public geometry methods into two families **distinguishable by name** (canonical
spec: `docs/archive/affine-geometry-api-plan.md`):

- **Layout-box family** — `width` / `height` / `extent` / `bounds` / `boundingBox` /
  `position` / `center` / `left` / … : the widget's **own-plane** layout box. Plane-local,
  untransformed, **integer**. Inside an island these are virtual-plane values. Transforms never
  affect them. Layout / settle / arrange / content code operate on these — the load-bearing
  invariant.
- **Screen family** — every name contains **`screen`**: `screenBounds`,
  `localPointToScreen`, `screenPointToMyPlane`, … : post-transform screen-plane values,
  **possibly fractional**. Never feed them to layout / moveTo.

The rule is total: no non-`screen` method returns transformed geometry; no `screen` method
returns plane-local geometry. The Widget-level accessors (`src/basic-widgets/Widget.coffee`):

- `screenBounds` — walk `@parent` innermost→outermost, mapping the box's corners through each
  non-identity ancestor island's **exact** matrix (`mapRectExact`). No clip, no padding.
  Identity fast path returns `@boundingBox()` (same object).
- `localPointToScreen(aPoint)` — a virtual-plane point up to screen, each ancestor island's
  **forward** map innermost→outermost.
- `screenPointToMyPlane(aPoint)` — a screen point down into this widget's plane, each ancestor
  island's **inverse** map outermost→innermost. Used by hit-testing (§7).

These walks (and the damage lane's `mapRectToScreen`) never ask what class an ancestor is. They
climb by ONE iterator over the mapping ancestors, `_enclosingMappedPlaneRoot` (asked again of the
root it returned, it steps on), and each mapping ancestor answers the **plane-mapping protocol**:
`mapsPlaneOfChild(child)` — does it map the plane of the child the walk climbed from — and the
verbs that do it (`mapPointFromChildPlane`, `mapPointIntoChildPlane`,
`mapDamageRectFromChildPlane`, `mapClipFromChildPlane`, `mapRectExactFromChildPlane`, and
the island-only `rotationDegreesOfChildPlane` / `scaleOfChildPlane`, which the `accumulated*` pair
sums and multiplies). An
island answers with its spec, pivoting on its slot box, and answers nothing at identity; a
scrolled viewport answers with its translation ([`viewports-and-planes.md`](viewports-and-planes.md)).
A third kind of plane is a class answering the protocol (the walks ask nothing else of it; the
island machinery that re-specs or picks out a figure still reads an island's own spec). The order
of operations is the walks' own and byte-exact: the inverses apply outermost first (the walk
recurses), the accumulators fold innermost first.

All three return the point/rect **unchanged** (same object) with no mapping ancestor, so
they are byte-identical when dormant. The island's own `clippedThroughBounds` / `clipThrough`
"two faces" (§7) are framework-internal damage/hit machinery, **not** a public screen-bounds
proxy — which is exactly why `screenBounds()` exists.

---

## 4. Slot box, footprint, and the island's two faces

The island presents two different rectangles to two different audiences
(`TransformFrameWdgt`):

- **To descendants** (`clipThrough`, consumed via `firstParentClippingAtBounds`): the **slot
  box only** — a plane-pure clip terminal. Ancestor *screen* clips do not commute with the
  transform, so they are deliberately **not** intersected here; they are applied to inner
  damage *after* mapping, in the flesh-out hook (`Widget::mapRectToScreen`).
- **To the outer world** (`clippedThroughBounds` / `fullClippedBounds`): the **screen
  footprint** = `mapRect(slot box)` ∩ the ancestor screen-clip chain (`_screenFootprintForDamage`
  ∩ `_ancestorScreenClip`). Larger than the slot box when scaled up ("ink overflow"). The chain is the
  same climb every widget's clip-through takes (`ClippingWdgt.clipThroughForDescendant`), so an
  ancestor's per-child crop (a viewport's plane box, a window's content box) cuts an island's footprint
  as it cuts any child's.

Both cached methods have `SLOW*` oracle twins overridden in lockstep for the
`doubleCheckCachedMethodsResults` gate, and report a disagreement, as every cached derivation does,
through the one oracle `TreeNode._reportIfCachedDiverges` (path `"island"`).

---

## 5. Layout coupling & transparency

### 5.1 `claimsSpace` — what an island reserves from its parent's layout

`TransformSpec.claimsSpace` picks how much space a non-identity island claims (methods
`_claimedBoxFor` / `claimedExtentFor` / `slotOffsetWithinClaim`):

- **`footprint`** — **THE DEFAULT**. The corner-mapped integer
  AABB of the transformed slot box. Changes with angle/scale, so the parent **reflows on a
  transform change**. Serves the document author: a rotated image must not overlap the text
  below it.
- **`slot`** — paint-only ("Lively firewall"): the claimed box is the slot box itself; the
  parent reserves nothing extra and **never reflows** on a transform change. An expert opt-in.
- **`sweep`** — the anchor-aware circumscribed square (`_sweepSquareFor`): depends on
  scale/extent/anchor but **not** angle, so a spinning figure reflows once then stays put.

A non-identity island is a **fixed figure** for arrange: `preferredExtentForWidth` reports the
claimed extent (never stretched), `_applyExtentBase` early-returns to keep `@bounds` the slot
box, and `_applyMoveToBase` parks the slot at `claimedOrigin + slotOffsetWithinClaim`.
Reflow-on-transform-change is gated to `claimsSpace != 'slot'`
(`_reflowIfClaimChangedNoSettle`, memoized on `_lastClaimedExtent`). Public mutators
(`setScale` / `setRotation` / `setClaimsSpace`) are self-settling wrappers over `*NoSettle`
cores; the settle resolves a coupled island's reflow.

Because `footprint` is the default, a halo-rotate drag inside a tracking container reflows its
siblings **per drag event** (each settle re-reserves the rotated AABB) — the owner-accepted D1
implication (`rotationHalo_apply` note).

### 5.2 Scroll reachability (the D2 twin)

Layout and *reachability* answer different questions: even a `slot` island claims nothing from
siblings, yet its rotated ink must still be scrollable-to. `TransformSpec.scrollOverflowBoxFor`
returns **claimed box ∪ the ink's integer hull** (the unpadded exact mapped AABB, floor/ceil'd
— nested inside the sweep square at every angle). `TransformFrameWdgt` exposes it as
`scrollOverflowBoundsInParentPlane` (undefined at identity) for the enclosing viewport's content-
extent merge, and re-fits that content frame when the box changes
(`_reFitViewportIfReachChangedNoSettle`, memoized on `_lastScrollOverflowBox`).

### 5.3 Layout transparency (the tracking island)

`TrackingTransformFrameWdgt` is the **fourth member of the sugar-island transparency family**
(hit / interaction / reparent / **layout** — see
`docs/archive/drop-into-rotated-container-layout-transparency-plan.md`). The invisible sugar
wrapper is plumbing, so a **parent-driven sizing protocol** must pass through to its sole
content — otherwise a widget dropped into / rotated inside a stretchable panel or a vertical
stack never stretches on a container resize.

- `_applyExtent` — **deliberately NOT mode-gated**: a *dictating* container (stretchable-panel
  fractions, a window sizing its content) owns its children's geometry, and that contract holds
  in every `claimsSpace` mode. It forwards the extent to the content, then re-hugs the slot
  (`_reLayoutChildren true`, arrange-driven).
- The **stack protocol trio** — `preferredExtentForWidth` / `_setWidthSizeHeightAccordingly` /
  `getMinimumExtent` — **is** mode-gated (the S2 mode gate): under `slot` they forward
  transparently to the content; under a coupled mode ('footprint'/'sweep') they answer as a fixed
  figure. Two of them do it by deferring: `preferredExtentForWidth` takes `super` into the base
  island's claim-reporting override, `getMinimumExtent` takes `super` into the plain `Widget`
  default (the stored `@minimumExtent` field). `_setWidthSizeHeightAccordingly` cannot — a stack
  advances its row cursor by the height this RETURNS — so it computes and returns the claimed
  height itself (`claimedExtentFor(@bounds).y`), ignoring the offered width exactly as the base
  island's measure ignores `availW`. So the coupled island measures as a fixed figure, and the
  `footprint` default reaches the mainstream case (a halo-rotated image in a document is a sugar =
  tracking island).
- The gate answers an ASKING container only (`_claimsSpaceFromMyContainer`, its one condition). As a
  WINDOW's content (its attachment spec frame-content-active) the island is sized by a DICTATING
  container (`layout.md` §4.3), which borrows `_setWidthSizeHeightAccordingly` as its width→height
  sizing and has no siblings to negotiate with: there the trio forwards to the content in every mode,
  so a window keeps the size it had round the upright content, and the tilt is ink that never claims
  window space. The window shows that ink only inside the box it gives its content (its per-child crop,
  `FrameWdgt._clipThroughForChild`): where the tilt crosses the title or grip strip it is cut, and the
  strip's controls take the presses there.

The **content→slot** hugging direction (`_reLayout` sync-settles a pending content, then
`_reLayoutChildren` re-hugs) stays for all modes. Slot-set is `@bounds = newSlot` directly (the
established island slot-set idiom); the buffer rebuilds from `@bounds` on the next composite, so
content stops clipping at the frozen footprint. Round a content that is itself turned or scaled (an
island in an island: a turned widget shown small by a tool cell, `GlassBoxBottomWdgt.miniature`) the
slot hugs the box that figure SHOWS in, not its untransformed box, because an island clips what it
shows to its slot (`TransformFrameWdgt._slotRound`).

### 5.4 The LENS declarations — an island's content-stack preferences ARE its content's knob

The content-stack spec (layout.md §4.2) holds preferences about the DISPLAYED thing's nature
("empty vertical space around a clock is meaningless") — and the island displays exactly that
thing, transformed; it has no content-nature of its own. Same doctrine as `catchesPointerAt` /
the escalate-only click / `resolvesEditorSelectionToContent`: the invisible wrapper adds no
behavior of its own. So base `TransformFrameWdgt` overrides the two content-stack initialisers
(`initialiseDefaultFrameContentLayoutSpec` / `initialiseDefaultVerticalStackLayoutSpec`) to
DELEGATE creation to `soleContent()`'s own class-specific initialiser and SHARE the object —
identity-mapped by both graph engines, so edits made through the island hit the one knob the
content resumes on unwrap (a rotated clock's window stays height-locked while wrapped; a
rotated stack element adopted by a document applies the content's alignment/grow edits). One
seam asks while the island is still EMPTY — `_materializeSugarIslandNoSettle` homes the island
into a FrameWdgt former parent BEFORE reparenting the content (the skin-derivation order), and
the frame's mount guard runs the initialiser right then — so the materialize PRE-SEEDS the
island's field with the content's knob before homing.

The island's **`colloquialName` is the third lens member**: it reads through to
`soleContent()`'s name ("transform frame" only when empty), so a window bar / inspector
title / console title naming the island names the displayed thing (dev-facing hierarchy and
menus stay CLASS-named — they never ask `colloquialName`). Its timing twin of the pre-seed:
the frame bar CAPTURES the name at mount, during the materialize's empty window, so the
island's `_reactToChildAdded` nudges `FrameWdgt.noteContentsNameMayHaveChanged()` (an
intent-named public note, the `noteWallpaperChanged` idiom) once the content arrives.

Pinned by `SystemTest_macroIslandLensWindowHeightLock` (identity + name oracles, the
wrapped-resize height-lock, the bar naming the clock — "analog clock", shown "Analog clock" — while wrapped) and — since the
ONE-OBJECT identity is a duplication/serialization property no pixel can show — by the
`island.keptSpec.*` checks in `Fizzygum-tests/scripts/serialization-roundtrip-headless.js` (the
gauntlet's serialization leg), which hold that identity across materialize, dissolve, `fullCopy`
and a whole-world snapshot round-trip, and alongside a container's own record riding the slot;
their C/D/E derivation from the sharing/coexistence probes is recorded in
`docs/archive/island-content-preferences-plan.md`.

---

## 6. Pinned anchors

The `anchor` is `undefined` (⇒ slot-box centre) for the entire un-resized population. An **absent**
anchor (`undefined`) derives from the slot centre and rides moves for free. But a resize of a
rotated figure would move the derived centre and rigidly translate every persisting screen point
by `(I − sR)·delta` — the title bar of a collapsed tilted window would visibly jump. The fix
(§7.5 **Bug D**) is to **pin** the anchor at its current absolute point across extent changes:

- **Set/pin.** `TrackingTransformFrameWdgt._reLayoutChildren` pins the anchor on a
  **content-driven** extent change (`@transformSpec.anchor = @transformSpec._anchorFor @bounds`)
  and translates an already-pinned anchor on a pure move; it **un-pins** (back to `undefined`) when the
  anchor coincides with the new slot centre again (canonical minimal form).
- **Cleared on arrange.** On an **arrange-driven** re-fit (`arrangeDriven = true`, forwarded from
  `_applyExtent` / `_setWidthSizeHeightAccordingly`) it **clears** the anchor: the parent's
  fractional model owns placement, so a stale pinned anchor would telescope and drift the render
  off the slot. Clearing it re-glues render to slot.
- **Pinned anchors ride moves.** A pinned anchor is an absolute plane point, so it must ride a
  rigid translation of the island. `TransformFrameWdgt` overrides the three distinct move
  primitives — `_applyMoveBy`, `_applyMoveByBase`, `__commitMoveBy` — each adding `delta` to the
  anchor. Dormant off pinned anchors (the guard skips an absent anchor).
- **Pick-up normalization** (§7.5 **Bug G**). Before a figure travels across planes,
  `_normalizePinnedAnchorNoSettle` re-expresses a pinned-anchor similitude as its rendering-
  identical **absent-anchor** form (translate the whole figure by
  `t = (I − sR)(A − centre)`, computed by `TransformSpec._nilAnchorEquivalentTranslation`).
  **Order matters:** read `t` while the anchor is still pinned, CLEAR the anchor
  (`withAnchor undefined`), *then* translate — else the move-level anchor-rides would drag `A`
  along and void the algebra. Integer rounding of `t` costs ≤1px, accepted at a grab (a new state).

---

## 7. Input under transform

Pointer events are **plane-mapped** before they reach a handler. The dispatcher
(`ActivePointerWdgt`, `src/ActivePointerWdgt.coffee`) hands every handler a plane-mapped `pos`
**parameter** (a drag's step, `nonFloatDragging`, its point in the plane the dragged widget names for
its drag, its own where it names none: `input-and-gestures.md`, "What a drag means"), and hit-testing
runs in the plane where a widget's virtual geometry lives:
`w.screenPointToMyPlane(@position())` maps the raw screen pointer down through each ancestor
island's inverse transform, so a widget's bounds test, corner fall-through, and per-pixel
surface test (`catchesPointerAt`) come out exact for free. Off every island `screenPointToMyPlane`
returns the same point ⇒ byte-identical dormant. A widget inside an island is hit only where the
island SHOWS. The island cuts its children to its slot box alone (`TransformFrameWdgt.clipThrough`, a
clip pure in their plane), so no clip above the island (a viewport's, a panel's edge, a window's box
for its content) reaches them; `Widget.isPointerTargetAt`'s ancestor walk therefore asks each island it
climbs past to test the point, carried into the island's own plane, against the box the island shows —
its `clippedThroughBounds`, its turned footprint cut by every clip above it — not against its
`clipThrough`, which is the slot box and hides nothing. The part of a tilted widget an ancestor cuts
away is neither painted nor pressed.

The island itself is invisible plumbing and never claims a hit: it declares `catchesPointerAt: ->
false`, so `Widget.isPointerTargetAt` never selects the frame — a click descends into content
first, then falls through empty content to what is behind.

**Gate.** A build-time lint (`buildSystem/check-raw-pointer-reads.js`, in the static-check
suite — see `docs/architecture/lint-and-static-checks.md`) **bans** a pointer-event handler body
(`press*`/`hover*` / `activated` / `scrolledBy` / `nonFloatDragging` / …, closures included) from consuming the raw
screen-plane `world.hand.position()` unmapped. Consume the mapped `pos` parameter, or map at the
read site with `screenPointToMyPlane` on the same line (the drag-scroll idiom). Off-island the
mapped point *is* the raw point, so the bug class is invisible until a widget is **tilted** —
which is exactly why it needs a structural gate rather than review.

---

## 8. Rendering

The island intercepts at the content-recursion point
(`_fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow`): identity → stock
invisible-panel blit; else → `_compositeIslandBuffer`. Three composite paths, picked by the spec
(`TransformFrameWdgt`):

- **identity** — stock clipping-panel blit (byte-identical to the bare children).
- **pure scale** (`_compositeScaleOnly`) — the **whole buffer** drawn through the one
  slot→dst mapping under a rect clip to the damage region (`clipToRectangle`, no
  `setTransform`); every mapped rect stays axis-aligned. The clip — not a src sub-rect —
  is what confines the draw: under the smoothing sampler a per-strip src sub-rect would
  give each damage strip its own rounded mapping (a half-texel phase shift), so an
  incremental composite would visibly diverge from a full one at strip
  seams; one continuous mapping + clip makes strips byte-identical to the full composite
  by construction (pinned by `SystemTest_macroOversizedShadowChildInScaledIslandRepaintsBuffer`'s
  numeric A/B). At an INTEGER scale the composite sets `imageSmoothingEnabled = false`
  for the one draw: an integer axis-aligned upscale is pure pixel duplication — crisp,
  information-preserving — and both backends honor the standard flag, so native and
  SWCanvas agree at every scale (integer crisp-NN, non-integer smooth).
- **rotation** — render-straight-then-warp, by one of two composites that draw the same picture
  (§9 names the one place they can differ), both under a **mandatory** real clip to
  `(damage ∩ screen footprint)`: a transformed `drawImage` cannot express the damage-rect clip via
  src/dst rects, and a spill would paint over un-repainted front content (z-order corruption).
  - the **direct warp** (`_compositeTransformed`): `ctx.transform` composes `(device × island
    matrix)` onto the incoming CTM and `drawImage`s the whole buffer onto the slot box under the
    clip, at every composite.
  - the **warped layer** (`_compositeWarpedLayer`; on the SWCanvas page, §8.1 says when): the
    buffer warped ONCE into device space, and every composite copies it under the same clip at the
    slot's whole-device-pixel origin — a step-1 blit, which SWCanvas runs as a 32-bit row copy. A
    dragged island moves by whole pixels, so its turned picture is the same at every frame up to
    that offset.

  **Sampling contract (SWCanvas).** SWCanvas's `drawImage` samples **bilinear** whenever
  the draw actually RESAMPLES the source: any non-axis-aligned transform (`b ≠ 0 || c ≠ 0`
  — every rotated composite), and any axis-aligned draw whose **effective sample step ≠ 1**
  (the per-device-pixel source step `invA·xScale` / `invD·yScale` — the CTM scale and the
  src/dst rect ratio COMPOSE, so a `ctx.scale` re-blit and a rect-scaled blit both count,
  while dpr-2's scale(2)×half-size-rect compensation steps exactly 1 and does not).
  Step-1 axis-aligned draws — every plain blit, glyph, back-buffer and shadow-scratch
  blit — keep the historical nearest-neighbor bytes BY CONSTRUCTION. The bilinear path
  samples at the dest pixel center, filters **premultiplied** (the arbitrary RGB under the
  buffer's transparent background cannot fringe into edges), takes HTML5's filtering rule
  at the edges (a tap outside the source sub-rect but inside the image reads the image; a
  tap outside the image takes the nearest edge texel), and reduces bit-exactly to the pure texel when a
  sample lands on a texel center — so an exact-90° composite with integer translation
  stays crisp, no blur. `imageSmoothingEnabled` is implemented per HTML5 (default `true`,
  boolean, save/restore state, both API layers; `false` forces nearest-neighbor for every
  transform). Fizzygum sets it `false` in exactly ONE place: `_compositeScaleOnly`'s
  integer-scale opt-out (§ above) — never at any step-1 site, whose bytes need no flag.
  WHY bilinear on rotation: nearest-neighbor's floor-quantized sample point periodically
  lands on the texel BESIDE a 1-2px source feature, disintegrating hairline strokes and
  selection overlays into dashes — a compensating wrapper (`TrackingTransformFrameWdgt`)
  resamples TWICE (±θ) and suffers it worst. WHY smooth on scale: native smooths scaled
  draws by default, so NN scaled islands were the one remaining visible backend
  divergence; and NN downscale DROPS rows/columns (dashed diagonals, vanished hairlines)
  where bilinear averages them. v1 sampled nearest-neighbor everywhere; the rotation half
  landed first (bilinear arc), the scale half second (scale-smoothing arc). Contract
  pinned SWCanvas-side by `tests/core/057-drawimage-rotated-bilinear-contract.js` +
  `tests/core/058-drawimage-scaled-smoothing-contract.js` (step-1 byte-equality, the
  opt-out, seam-free clipped composition); Fizzygum-side by
  `SystemTest_macroRotatedStrokedRectSingleComposite`,
  `SystemTest_macroDropStrokedRectIntoRotatedPanel`, and the scaled-island references.

**A highlight is its painter's paint.** A highlight on a widget is painted by the outermost widget of
that widget's plane (`Highlight`, `Widget._paintMyHighlights`): for a widget inside an island, the
island's content, which paints it into the island's buffer with the rest of its subtree, so it turns
with the island and a change to it is the content's own repaint (`noteHighlightsChanged`); for the
island itself, the widget that holds it in the parent's plane. No overlay is ever parented into an
island.

### 8.1 The island buffer cache

The content subtree is rasterized **un-transformed once** and kept across composites
(`docs/archive/island-buffer-cache-plan.md`), so a transform-only change (rotation/scale step,
island drag) re-warps with **zero** re-rasterization, and a content change re-rasterizes only the
dirty sub-rect. Fields on `TransformFrameWdgt` (all **derived render state**, listed in
`@serializationTransients`, dropped on `deepCopy` via `_reactToBeingCopied`):

- `_islandBuffer` — the kept content canvas (physical pixels).
- `_islandBufferSlotExtent` — the slot extent it was built at (the realloc key; a slot **extent**
  change forces a full rebuild, a pure move keeps the buffer).
- `_islandBufferDamageRects` — `undefined` (clean) | a **coalesced disjoint rect-list**, relative to the
  slot's origin | `"all"`.
- `_islandBufferGeneration` — the `WorldWdgt.immutableBackBufferGeneration` the buffer was built
  at.
- `_islandShadowSilhouette` — the black-silhouette twin of `_islandBuffer` the shadow pass
  composites (§8.2); cleared by every `_rasterizeIslandContent` (the one funnel for buffer-pixel
  changes), so it rebuilds at most once per content change and never on a pure transform change.
- `_warpedLayer`, `_warpedLayerKey`, `_warpedLayerOffset`, `_warpedLayerSilhouette` — the warped
  layer of a rotated island on the SWCanvas page (below), the key it was warped for, where its
  top-left pixel stands from the slot's top-left (whole device pixels), and its black-silhouette
  twin; released with the buffer (`_dropWarpedLayer`).

`_refreshIslandBuffer` forces a full rebuild when there is no buffer, on a slot-extent change, or
when `_islandBufferGeneration != WorldWdgt.immutableBackBufferGeneration` — the **async glyph-
atlas invalidation**: SWCanvas warms text atlases asynchronously; when one warms with no record of
who drew it cold, the whole-world reset (`resetImmutableBackBuffersCache`) bumps the epoch AND
repaints the whole world, so this downstream cache rebuilds from the now-warm text (a render change
with no `_changed()` event — the one non-event invalidation the cache needs; native never loads an
atlas, so the epoch never bumps). An ATTRIBUTED warm-up (`WorldWdgt.noteColdGlyphRegionsWarm`) leaves
the epoch alone: the warmed widgets' own damage reaches the buffer through the flesh-out lanes at the
next repaint. The epoch never moves without that whole repaint — a bump has every island rebuild
while the screen repaints only what was damaged, and incremental and full repaints then disagree.
The cache is active only when both the global kill-switch (`WorldWdgt.islandBufferCacheEnabled`) and
the per-island opt-in (`cachesBuffer`) are on; the OFF path is byte-identical to the pre-cache
rebuild-every-time.

**A picture never reads the buffer.** A composite into a context that is neither the world canvas
nor a parent island's buffer is a PICTURE of the island (`Widget.fullImage`: a drawing's stamp, the
hand's trial of what it carries before a stamp, a menu row's miniature). The buffer is a cache of
what the screen last showed, and a widget's damage reaches it only at the next repaint, so a picture
taken before then would copy pixels the next repaint replaces (placeholder glyph boxes an atlas's
arrival has just retired). `_compositeIslandBuffer` therefore rasterises a fresh, uncached raster for
a picture (`_freshRasterForAPicture`, `_rasterizeIslandContent` with `forAPicture`): the world is not
flagged as painting an island, so no descendant records a last-painted bound off it; the buffer and
its silhouette twin stay as they were, and the shadow pass takes the fresh raster's own silhouette.

**A transform change never dirties the buffer** (`_transformChangedNoSettle` — the §4.5
invariant: buffer content depends only on virtual content; the matrix affects only compositing).
Content-damage rects are deposited **only** from the two damage flesh-out lanes, by the walk that
carries a rect to the screen (`mapDamageRectFromChildPlane` with `depositBufferDamage = true`, at each
island it crosses): the destination half (`Widget::mapRectToScreen`), the source half
(`screenRectOfBufferRect`, below) and, for a widget that is not showing (hidden, collapsed, off the
world), the destination half's mark on the buffers alone (`Widget.markOnTheBuffersAboveMe`: such a
widget is still content of every island above it, and the screen is told nothing). Each lands in
`_depositIslandBufferDamageRect`, which grows the rect by `expandBy(1).growBy world.damageRectMargin`
(a child's shadow + AA fringe) and coalesces the disjoint list. A cost ceiling
(`_coalesceDamageList`, gated by `WorldWdgt.damageRectListEnabled` and the class constants
`ISLAND_DAMAGE_MAX_RECTS` / `ISLAND_DAMAGE_AREA_FRACTION`) collapses the list to its bounding box
when N clipped subtree walks would cost more than one bbox walk
(`docs/archive/island-buffer-cache-rectlist-plan.md`). The identity path never reads the buffer,
so returning to identity drops it (`_dropIslandBufferIfIdentity`).

**Everything an island keeps about its content is kept relative to its slot**, so nothing it keeps
is falsified when the island moves, turns, scales or is scrolled, none of which re-rasters the
buffer. The buffer's pixels are (pixel 0,0 is the slot's top-left); so is the warped layer (below);
so is the pending damage, which the refresh puts back at the slot's origin as it stands then, so
damage that waits for a repaint (the island covered, clipped away or hidden) is still in place after
a move; and so are the last-painted records of every widget painted into the buffer. A widget records
where it was painted on the surface that holds its pixels (`Widget._recordDrawnAreaForNextDamageRects`):
painted on the world canvas, two screen rects; painted into a buffer, two places ON THAT BUFFER
(`_rectOnBufferOf`: carried up through any scrolled pane in between, then made relative to the
slot's origin) and the island beside them (`_islandBufferSourceIsland`). At flush the island carries
such a place to the screen as it stands then (`screenRectOfBufferRect`: the damage lane's walk begun
at the island itself) and marks it for rastering again in its buffer and in every buffer above. The
map at flush is the right one: what is on screen is the last painted frame, so if the island's way to
the screen has not changed since, the map now is that frame's; if it has, whatever changed it damaged
the island's whole old footprint, and the buffer is slot-sized. The island is remembered, so a widget
detached between paint and flush (a close or a destroy severs its parent after its `_fullChanged`)
still erases its turned place. The full lane spends both records and the island together, and a
copy drops records made on a buffer (it carries no island): a place on a buffer read without its
island would pass for a screen rect. A widget's change reaches the lanes whether or not the hand
carries it (no shortcut to the hand), so content inside a carried figure is rastered while it
changes, as at rest.

The standing check is the `islandtruth` gauntlet leg (`Fizzygum-tests/scripts/island-truth-gate.js`):
after every cycle of every test it asks whether each kept buffer that is current equals a fresh raster
of its content (`_freshRasterForAPicture`, no warp), and, after a cycle that composited an island,
whether the screen equals a whole repaint through the ordinary route; its truth pass records nothing
and refreshes nothing, so it heals nothing it checks. The profile must be empty.

**The warped layer (a rotated island on the SWCanvas page).** SWCanvas warps a canvas in
JavaScript, a bilinear sample per pixel, and the direct warp pays that over the whole buffer at
every composite — twice a frame (shadow pass, content pass) while a rotated window is dragged. So a
rotated island keeps its buffer warped once, the **warped layer**, and every composite copies it
(§8). The layer is live (`_warpedLayerLive`) when the buffer cache is, on the SWCanvas page
(`window.FIZZYGUM_USE_SWCANVAS`), for a rotated spec, at a whole-pixel slot origin, and never for a
picture; any other composite takes the direct warp, and one that finds the layer not live drops it.
On the native page the browser warps a canvas itself, and a layer would hold two canvases the size
of the turned footprint for nothing.

- **Slot-relative, so a move keeps it.** The layer is warped by `D`, the spec's
  `slotRelativeMatrixFor` (its similitude with the slot's top-left as the origin of both planes;
  it shares one body with `matrixForSlot`, `_matrixAboutAnchor`) scaled to device pixels: a pure
  function of the content, the slot's extent, the spec and `ceilPixelRatio`, never of where the
  slot stands. The key holds exactly those scalars (rotation, scale, the slot-relative anchor, the
  extent, the pixel ratio); a composite that finds it stale warps the layer anew. The layer's box
  is the slot box at the origin mapped through `D`, floored and ceiled, with 2 device pixels of
  margin a side. A layer past SWCanvas's 16384-pixel side (`WARPED_LAYER_MAX_SIDE`) is not made.
- **The whole-pixel rule.** A copy is a copy only at a whole device-pixel offset, so the layer
  serves a slot whose origin is a whole number of device pixels and no other. A payload dropped
  into a rotated container is wrapped in a compensating island at a FRACTIONAL place in that
  container's plane (§3's one sanctioned fractional class), and what it holds rides the same
  fraction: those islands take the direct warp. The rule reads the island's own slot and rests on
  one invariant: above an island on whole pixels every paint-time translation is whole too (the
  shadow's offset, a viewport's scroll, a parent island's buffer translated by minus its slot
  origin), since a parent at a fractional origin has no child at a whole one. Its standing gate is
  the three tests that hold such an island: `SystemTest_macroDropStrokedRectIntoRotatedPanel`,
  `SystemTest_macroDropIntoRotatedStretchablePanelStretchesOnResize` and
  `SystemTest_macroTransformFramePickOutStaysRotated` fail without it.
- **The funnel's second duty.** `_rasterizeIslandContent`, where the buffer's pixels change, keeps
  the layer in step at once (`_keepWarpedLayerInStepWithBuffer`), so the frame's two composites
  find nothing pending: a fresh buffer canvas or a stale key drops the layer (the next composite
  builds it); a rect repainted into the kept buffer re-warps the layer rect it can reach
  (`_warpedLayerRectReachedBy`: the clip relative to the slot, snapped outward to whole buffer
  texels, grown by 1 logical px a side in the buffer's plane — the bilinear taps reach one texel —
  mapped through `D`, floored and ceiled plus 1 a side), cleared and warped under a rect clip, so it
  holds what a whole rebuild would. The silhouette twin follows the same rect
  (`_refreshWarpedLayerSilhouetteRect`): the rect's silhouette made apart in a canvas its size
  (`HTMLCanvasElement.blackSilhouetteOfRect`), then copied in — a step-1 copy and a whole-surface
  fill, both 32-bit loops in SWCanvas, where a clipped `source-in` on the twin itself takes the
  engine's slower two-pass path. A picture's raster is not the buffer and touches neither.
- **Equal to the direct warp by construction**, wherever the slot-relative and the absolute matrix
  give the same samples: the layer is drawn over transparent at alpha 1, so it holds each warped
  pixel unchanged, and the copy reads it back unresampled under the same clip and alpha. The one
  difference is an exact tie (§9). `SystemTest_macroIslandBufferCacheByteIdentity` holds the layer
  against the direct warp (with the cache off the island warps the direct way), the silhouette
  twin's refresh included.

### 8.2 Shadows and damage-rect under rotation

The island is transparent (`@appearance = undefined`), so it casts its **content's** shadow, not a box
silhouette: `_fullPaintIntoAreaOrBlitFromBackBufferJustShadow` reverts to the base `Widget`
shadow-paint. Because the warp composes onto the incoming CTM (which carries the unified shadow
pass' offset translate), the warp lands the shadow at the correctly rotated/scaled place — no
quad-silhouette special case. What gets composited in the shadow pass is **not** the buffer
itself but its **black silhouette** (`_shadowSilhouetteOfIslandBuffer`: the buffer's alpha
channel with every visible pixel black, via a `source-in` fill — cached as
`_islandShadowSilhouette`, see §8.1): the recursive shadow paint blackens every widget's fill
(`appliedShadow? ⇒ Color.BLACK`) before applying the shadow alpha, and the composite must match
it. An island its warped layer serves (§8.1) copies the layer's own silhouette twin instead
(`_shadowSilhouetteOfWarpedLayer`) and never builds the buffer's: a silhouette of a warp is the
warp of the silhouette (the filter carries alpha alone, and black stays black). Re-tinting the buffer's own colours at shadow alpha instead is the trap: a near-white
window's "shadow" would then *lighten* the desktop.
Per-pixel coverage (AA fringes, semi-transparent content) carries through the silhouette, so
partially-covered pixels shade proportionally, exactly as in the recursive pass. Regression
guard: `SystemTest_macroTiltedFigureShadowAsDarkAsStraight` (numeric A/B — survives reference
recapture). Broken-rect repaint stays correct
because damage crosses each island via `mapRectToScreen` (virtual → screen AABB, clipped in the
screen plane against the outermost island's visible rect), and the mandatory composite clip
guarantees the warp touches only the damage region. The SOURCE rect of a widget painted into a
buffer (where it was) is the island's map, made at flush, of the place on its buffer the widget
recorded (§8.1; `WorldWdgt._sourceDamageRectOfRecord`, one helper both lanes ask), never a screen
rect remembered from an earlier paint.

**Occlusion.** On the SWCanvas page a turned or scaled island answers the occlusion hook,
`opaqueCoveredRect`, with the largest upright rect inside where its warp lays down its one
content's opaque fill, drawn in until every pixel inside samples opaque texels
([`occlusion-culling.md`](occlusion-culling.md) §2a has its conditions and geometry). Its shadow
is then painted only outside that rect (the shadow under its own body), what lies behind it is not
repainted there, and dragged, it covers what it crosses. The footprint AABB never decides a skip:
the claim lies inside the turned body. The native page's island claims nothing.

---

## 9. Determinism & accepted limitations

- **Deterministic trig.** ECMAScript leaves `Math.sin/cos/tan/atan2/asin/acos`
  implementation-approximated (only `+ − × ÷` and `sqrt` are correctly-rounded everywhere), and
  V8 vs JavaScriptCore disagree by ~1 ULP on 10–20% of trig values — which shifts SWCanvas'
  rotated output a pixel or two per engine and breaks the exact SHA reference match. The fix is
  `DetTrig`, a faithful JS port of SunPro's **fdlibm** computed only with `+ − × ÷` and
  `Math.sqrt` (`runtime-prelude/deterministic-trig.js`). Determinism is a property of the ENTRY
  PAGE, not of the build: `build_it_please.sh` prepends the shim and runs `DetTrig.install(Math)`
  into the **SW boot bundle only**, ahead of SWCanvas and of every class compile, so the
  reference-matched pages (`worldWithSystemTestHarness.html`, `index-sw.html`) rotate
  engine-independently, while `index.html` installs nothing and rotates with the platform's own
  trig — deliberately, since its pixels match no reference (owner call). ⛔ No source may NAME
  `DetTrig`: `TransformSpec._cosSin` and `HandleWdgt._pointerAngleToTargetAnchorDegrees` call plain
  `Math.cos/sin/atan2`, which resolve to the port exactly where it is installed; a named reference
  throws `DetTrig is not defined` on the native page the moment a widget is rotated (the boot-smoke
  gate rotates one there to keep that honest). The zero-angle fast path takes no trig at all.
- **Sampling: smooth whenever the draw resamples; integer zooms crisp by policy.** SWCanvas
  `drawImage` samples bilinear on rotation AND on axis-aligned draws whose effective sample
  step ≠ 1 (§8 sampling contract); step-1 blits stay byte-exact nearest-neighbor.
  `imageSmoothingEnabled` is implemented (default true; Fizzygum's one opt-out is the
  integer-scale island composite, which renders crisp pixel-duplication on BOTH backends).
  At an island's outer boundary SWCanvas draws a pixel exactly when its centre lies inside
  the turned slot box, its taps clamped to the edge texel (HTML5's filtering rule): a hard
  edge, not a faded one. Accepted nuances: 90°-multiple ROTATED islands take the
  smoothing sampler even at integer scale (the spec matrix carries ~1e-16 trig residues
  at quadrant angles, and NN's floor through a residue-skewed inverse picks wrong texels
  — extending the crisp policy there needs quadrant-exact `_cosSin`, see
  `../plans/affine-transforms-plan.md` §7 banked item 8);
  and bilinear minification below ~0.5× aliases (native's bilinear tier does too — a
  box-filter/mipmap tier is future work).
- **Ties: the warped layer gives ONE answer at every position.** The layer (§8.1) and the direct
  warp sample through two matrices equal as mathematics, the slot-relative and the absolute, and
  floating point can tell them apart only at an exact TIE: a pixel centre exactly on a turned edge
  (drawn or not), or a filtered channel exactly on .5 (rounded up or down). Ties occur where the
  geometry is exact: odd multiples of 45° (turned edges through pixel centres), a SCALED quarter
  turn (samples exactly between texels), and a compensating island inside a rotated container
  (the two warps compose to a plain shift, so the second samples the first at exact fractions).
  There the direct warp's own answer depends on where the island stands — the same scene at two
  positions differs by a boundary pixel, or a channel by one level, so a dragged window shimmers —
  while the layer's does not. A reference that pins a tie pins one answer:
  `SystemTest_macroDropStrokedRectIntoRotatedPanel` and
  `SystemTest_macroDropIntoRotatedStretchablePanelStretchesOnResize` pin the layer's.
- **An island's occlusion claim is an upright rect, not its turned body.** At mid angles large
  bands of the body lie outside the rect (a 1600×1000 window at 45° claims about 700×700 of its 1.6 Mpx) and keep
  their full repaint, the shadow under them included; quad containment is banked
  (`../plans/affine-transforms-plan.md` §7 item 3). An island claims nothing with more than one
  child, nor on the native page (§8.2).
- **≤1px at a grab.** `_normalizePinnedAnchorNoSettle` rounds its compensating translation to
  integer pixels — a ≤1px shift accepted at a pick-up (a new state).
- **Integer own-plane placement still holds.** Widgets remain integer-placed **in their own
  plane**; only the screen-family queries are derived/fractional (§3, and
  `docs/architecture/integer-pixel-placement-and-sizing.md`).

---

## 10. Duplication, save, pick-up, close and destroy take the figure

A widget's rotation/scale lives on its enclosing island, not on the widget, so any operation that
"takes the widget" must take the **figure** (widget + island plumbing). The one look-through idiom
is `Widget::_enclosingIslandFigure` — it climbs through sole-content island(s) and returns the
outermost island (or the widget itself off any island, byte-identical dormant). Entry points
(`src/basic-widgets/Widget.coffee`):

- **Duplicate** (`duplicate`, which the menu's `duplicateMenuAction` calls) — `fullCopy` the figure (its
  `deepCopy` deep-copies the `TransformSpec` for free), stood free on the desktop, offset from the figure's
  position (`_standCopyFreeIn`); the copy's `_applyMoveTo` rides a pinned anchor along. It answers the
  figure's copy (the island, where there is one).
- **Duplicate beside** (`duplicateBesideMe`, an inspector's Children list's Duplicate) — the same figure
  copied, put beside it in its parent (`copyPlaceBesideMe`); the list offers it only on a child that IS
  its figure (`developerMenuReachesMe`), so the sole content of an island is never copied apart from it.
- **Duplicate + pick up** (`duplicateAndPickItUp`) — same figure resolution, then
  `_normalizePinnedAnchorNoSettle` first (the hand-carry pipeline assumes a slot-centre pivot). Public
  API with no menu item since arc 3 phase 7 — the one "Duplicate" item leaves its copy standing, never
  carried.
- **Pick up** (`pickUpMenuAction`) — `_resolvePickUpFigure` (the same resolution the drag pipeline's
  `determineGrabs` uses, so a menu pick-up and a drag grab take the same thing), then `pickUp`. A genuine
  sub-part is EXTRACTED into a fresh island inside a settle of the resolution's own (`_pickOutRotatedFigureNoSettle`):
  the holder it leaves hears it go and may build (a window's default content, a Maker's fresh payload). The island is
  re-homed so the figure's centre stays where it was on the screen, rounded to the nearest whole pixel (a centre
  mapped through a turn is a fraction): at most half a pixel off, and every widget in whole pixels (§3). A reused figure's transform fold is DECLARED
  instead and rides the grab's first settle, which runs once the release has taken the figure out of its host's
  layout.
- **Save** (`serialize`, and so `saveToFile`, the menu's) — serialize the figure, not the bare content:
  the Serializer clears the root's parent, and serializing bare content would **throw** a
  `SerializationError` (the content still references its island). The file's name stays derived from the
  content.
- **Close, and the way back** (`close`, `restoreFromStorage`) — the figure is filed in the bin or on the shelf and
  comes back whole (`_closeNoSettle`), its top-left at the place a restore states.
- **Bring back** (`spawnAt`) — the one verb that brings a widget resting somewhere else to a place on the desktop:
  a shortcut's press and the bin's link pressed over its open window (each at the centre of what was pressed), an
  app's one window launched again (by the hand). It hands the act to the figure, so a turned widget comes turned and
  no island stays behind empty. A shortcut asks what comes up of its referent's figure
  (`ShortcutWdgt._bringUpReferencedWidgetNow`), so a turned widget answers as an upright one in its place does: a
  window's turned content is part of its window and is not brought up alone.
- **Destroy** (`fullDestroy`, the menu's "Destroy" and a program's call) — the figure is destroyed: an island left
  turning nothing would stand where the widget stood, empty and unseen.

What a PROGRAM holds is the widget, never the island a turn put round it: the world's lists (`windows`,
`desktopWidgets`, `binContents`, `shelfContents`) see through an island that turns one widget
(`WorldWdgt._widgetSeenThroughIslands`), and `restoreFromStorage` answers the widget it restored. A widget turned by
`setRotationDegrees` stands in a tracking island (`TrackingTransformFrameWdgt`) whose top-left is its own, so its
`position()` reads back the place a program states for it: after a turn, a restore or a `moveTo`, widget and island
read the same top-left.

A DOCK is the one drop that sheds the figure instead (`_shedFigureForDockNoSettle`): a frame released on a dock offer
takes its host's turn, its sugar island set straight and dissolved, since a band lies along its host's edge and turns
only with its host; every other drop re-expresses the figure for its new plane (`_reExpressFigureForPlaneOfNoSettle`).

Related look-throughs: `_parentThroughIslands` (container-side, for classification like
`FrameWdgt.isInternal` / bin residency) and `_dropPolicyProxy` (payload-side, so a tilted
window is seen as a window by drop policy). A window's grip asks the figure too
(`FrameWdgt.offersAResizeHandle`: the window floats free inside its island, but the island wears
the attachment the window wears upright, so a tilted nested window hides its grip as an upright one
does, and a tilted window on the desktop keeps it; a re-homed island re-asks it,
`TransformFrameWdgt._reactToBeingAdded`). Full serialization internals:
`docs/architecture/serialization-duplication-reference.md`.

---

## 11. History, future work & case law

- The subsystem was built by the (still-open, as-built-documented) **affine transforms** arc.
  Banked / deferred work lives in `docs/plans/affine-transforms-plan.md` §7 — not enumerated
  here.
- The `§7.5 KNOWN BUGS` dossier in that plan (Bugs A/B/D/E/F/G; C was an audit-phase error) is the
  as-built record of the interaction/reparent/anchor edge cases summarized above.
- The island-over-per-widget-local-coordinates decision was re-examined 2026-07-24 against
  Maloney's Morphic retrospective and the Morphic 3 / Cuis VectorGraphics record, and
  REAFFIRMED — the decision record, the evidence, and the falsifiable reopen conditions are
  that plan's §5-R.
- Archived closed plans (see `docs/archive/INDEX.md`):
  - `affine-geometry-api-plan.md` — the two-vocabulary methods + `mapRectExact` (full table).
  - `island-buffer-cache-plan.md` + `island-buffer-cache-rectlist-plan.md` — the buffer cache and
    disjoint damage rect-list.
  - `drop-into-rotated-container-layout-transparency-plan.md` — island layout transparency on
    resize.
  - `duplication-and-save-preserve-transforms-plan.md` — the enclosing-island figure lookup at
    duplicate/save/pick-up.
  - `claimsspace-footprint-default-and-scroll-reachability-plan.md` — the D1 (`footprint` default)
    and D2 (scroll reachability) decisions.
  - `island-content-preferences-plan.md` — the LENS declarations (§5.4): content-stack
    preferences + `colloquialName` read through to the content; ⚖ a lens answer a consumer
    CAPTURES during the materialize's empty window needs a pre-seed or an arrival-time nudge.
- The `footprint`-default flip (owner decision D1, 2026-07-17) makes a sugar-rotated document
  image reflow its siblings per drag — the current, intended behaviour, not a regression.
