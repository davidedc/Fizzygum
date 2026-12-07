# Integer pixel placement & sizing — policy and rationale

**Status**: reference. Distilled from the 2026-07-09 investigation that came out of the C1
clock back-buffer work (`docs/archive/interactive-render-perf-A-C-plan.md` §3.1; the runtime-perf
§8 ledger). Read this before adding a back buffer to a directly-drawn widget, before
"rounding" anything in the layout/paint path, or when a SystemTest shifts by 1px.

## TL;DR

- **Every widget is PLACED and SIZED in integer coordinates.** A widget's applied
  `@bounds` — its top-left position AND its width/height — are integers, in *logical*
  pixels, which become integer *device* pixels at any `ceilPixelRatio` (dpr 1 and 2).
- **Fractional "desired" geometry is allowed, but kept on the side.** Layout may *want*
  a fractional size/position (a stretchable panel splitting 100px among 3 children wants
  33.33 each); that intent is remembered separately, and the *applied* bounds are rounded.
- **Internal content rendering is NOT integer, and that is correct.** Vector/icon art,
  charts, and rotated/scaled strokes draw in floating-point design space inside their
  paint functions. Forcing that to integer would distort the artwork. It is not "placement".
- **Integer placement is NECESSARY but NOT SUFFICIENT for a back buffer to be byte-identical
  to a direct draw** (see §5, the C1 lesson).

## 1. The three layers of geometry

Keep these distinct — most confusion comes from conflating them:

| Layer | What | Integer? | Where |
|---|---|---|---|
| **A. Applied bounds** (`@bounds`) | where a widget is placed + its size on screen | **YES — enforced** | `@position()`, `@extent()` |
| **B. Desired / logical geometry** | what layout *wants* before rounding | may be fractional, **remembered on the side** | `@desiredPosition`, `@desiredExtent`, the `StretchLayoutSpec` edge fractions |
| **C. Internal content rendering** | the pixels a widget draws *inside* its box | fractional & legitimate | appearance `paintFunction` / `renderingHelper` |

Layer A is the "placement & sizing" the policy governs. Layers B and C are *supposed* to
carry fractions.

## 2. How placement & sizing are kept integer (Layer A)

Rounding happens at the geometry-commit points, not scattered through callers:

- **Position** — `Widget._moveToNoSettle` (`src/basic-widgets/Widget.coffee`):
  ```coffee
  aPoint = aPoint.round()
  newX = Math.max aPoint.x, 0
  newY = Math.max aPoint.y, 0
  ```
- **Size** — `Widget.__commitExtent` (`src/basic-widgets/Widget.coffee`):
  ```coffee
  aPoint = aPoint.round()
  ```
  `__commitExtent` is the bottom of the extent-apply path (`_applyExtent` / `_applyWidth` /
  `_applyHeight` / `setExtent` all funnel through it). Its two single-axis siblings
  `__commitWidth` / `__commitHeight` are separate commit leaves — called directly by
  `ToolTipWdgt`, `MenuItemWdgt`, `NumberPromptWdgt` — and round identically
  (`Math.max Math.round(width or 0), 0`), so *every* size change is rounded whichever leaf it
  lands on. Three leaves, one rule.
- **The device blit coordinates** derived from bounds are integer too:
  `Widget.calculateKeyValues` rounds the visible damage box and multiplies by
  `ceilPixelRatio`, so `al/at/sl/st/w/h` (the drawImage/fillRect args) are integer device
  pixels.
- **The arrange-APPLY path rounds AT THE PRODUCER.** `_moveToNoSettle` / `__commitExtent` above are
  the *desired-geometry* funnel; a container arranging children BYPASSES it, applying a computed
  target straight through `_applyMoveTo` / `_reLayout` (which deliberately do **not** re-round —
  the 2015 contract was "round once at the source, assert on apply"). So each arrange producer that
  computes a *fractional* target (`parentDim * fraction`, `height/n` tick spacing, `center()` on an
  odd extent, corner-internal `minDim`, the horizontal-stack distribution) rounds its own
  point/bounds — carrying an EXACT running accumulator where one exists (the horizontal stack) so
  proportions still telescope without drift. See `docs/archive/fractional-widget-bounds-investigation-plan.md`.
- **The always-on guard `Widget._assertBoundsWellFormed`** (finite + integer — called from every bounds-commit leaf —
  `__commitExtent`/`__commitWidth`/`__commitHeight`, `_applyMoveByBase`, `_applyGrantedBounds`,
  `_commitBounds`) `console.error`s `NON_FINITE_GEOMETRY` (NaN/Infinity) **and** `NON_INTEGER_GEOMETRY`
  (fractional applied bounds); **both are wired into the headless runners' fail-gate**, so a
  fractional `@bounds` FAILS the suite even when the pixels happen to match. It replaced the
  `debugIfFloats` hooks — a real integer assertion 2015→2018, silently stubbed to a no-op in 2018,
  and deleted in 2026 (`fbc2a3a4`) — restoring the enforcement that had lapsed for ~8 years.

Empirically confirmed: with the guard hard-gated, the full suite reports **zero**
`NON_INTEGER_GEOMETRY` on every leg it has — SWCanvas at dpr 1 and dpr 2, plus the WebKit
cross-engine run — so every widget's applied `@bounds` is integer. (There is no native suite leg:
the backend is baked into the entry page, and the suite drives `worldWithSystemTestHarness.html`,
which IS the SWCanvas page. The native page is covered instead by the boot-smoke gate, which boots
every shipped entry page and fails on any console error — this guard's included.)
The earlier evidence was narrower: instrumenting `AnalogClockWdgt`'s paint logged
`@position()` always integer with an identity CTM — true, but it only exercised the desired funnel,
not the arrange-apply path, which is how the ~2018→2025 fractional-placement gap went unnoticed.

## 3. Fractional geometry "on the side" (Layer B)

The framework deliberately keeps the *fractional* intent even though it applies integers.
The canonical case is a child inside a **stretchable panel** (or on the desktop): its
applied bounds are integer, but its *proportional situation in the holding panel* is
remembered as the four EDGE fractions of a `StretchLayoutSpec` record
(layout.md §4.2 — written at intent moments by the `__add` seed / F6 re-record drains,
never re-derived from the imposed integers), so that when the panel is later resized, the
child's box derives from the exact fractions — independently rounded per edge in
`grantedBoundsWithin`, so abutting children share boundaries — rather than drifting off
accumulated rounding. Same idea for `@desiredPosition` / `@desiredExtent`: layout records
what it wants; the mutator rounds what it commits.

**Rule:** never "fix" a fractional *desired* value by rounding it at the source — that
destroys the information Layer B exists to preserve. Rounding belongs only at the commit
points in §2.

## 4. Why the policy exists

- **The software renderer (SWCanvas) is non-antialiased.** A fractional device position
  does not render at sub-pixel precision — it only changes *which* integer pixels a shape
  covers, frame to frame. Integer placement gives stable, jitter-free motion; fractional
  placement would buy nothing but shimmer. (The native canvas backend *is* AA, so it would
  render sub-pixel — but that is `index.html`'s backend only; the owner runs `index-sw.html`
  and the test suite runs the SWCanvas harness page.)
- **The SystemTests assert byte-exact pixels.** Deterministic output requires geometry to be
  a pure function of the event stream + final integer bounds. See `Fizzygum-tests/DETERMINISM.md`.
- **dpr-independence.** Integer *logical* bounds × `ceilPixelRatio` = integer *device* pixels
  at dpr 1 and dpr 2 alike, so the same integer discipline holds at both densities.
- **Back-buffer alignment.** A widget cached to an offscreen buffer (its `BackBuffer`) is
  blitted at its rounded device origin; integer placement is what lets that blit land on the
  pixel grid (see §5 for the important caveat).

## 5. Integer placement is necessary but NOT sufficient for back-buffer byte-identity

This is the sharp lesson from **C1**, a measured back buffer of an analog clock's static tick face (the clock
paints whole device pixels live, with no buffer: `AnalogClockAppearance`).
Placing a widget at an integer position does **not** guarantee that rendering its content
into an origin buffer and blitting it is byte-identical to drawing it directly — because
relocating the draw changes the floating-point CTM:

- **Direct draw** bakes the widget position into the float transform, so a tick endpoint
  rasterises as `floor(a·squareDim + position + w/2)`.
- **Buffer + blit** draws at the buffer origin, then adds the position back as an *integer*
  pixel offset: `floor(a·squareDim + w/2) + position`.

These are equal in exact arithmetic but **IEEE-754 addition is not associative**, so they
differ by ≤1px when the endpoint sits near a pixel boundary. It is **size- and
dpr-dependent**: for the clock, byte-exact at 70/130px on dpr 1, but 130px diverges on dpr 2
(867/900 offsets) and the 200px default diverges on both — which is exactly why the resize
and nested-window clock tests passed at dpr 1 yet failed at dpr 2. (The measured sweep
is in `docs/archive/interactive-render-perf-A-C-plan.md` §3.1; the throwaway repro
scripts behind it were session scratch and are not kept.)

**Consequences / guidance for future back-buffer conversions:**

- Content that is **axis-aligned rects + text at integer positions** is FP-robust — a back
  buffer of it is byte-safe. (This is why regular `TextWdgt` labels back-buffer cleanly.)
- Content with **rotated / non-uniformly scaled strokes or vector paths** (clock ticks,
  angled icons) is FP-sensitive: expect ≤1px shifts and plan for a reference recapture, or
  keep drawing it live.
- Do **not** try to "gate" a back buffer on an integer-transform check — positions are
  already integer; the divergence is in the internal float rasterisation, not the placement.

## 6. What is legitimately fractional (Layer C) — do not "fix" these

The paint-time fractional device transforms you will see (e.g. via a transform-op probe)
come from *content rendering*, not placement:

- **Vector / icon art** — `IconAppearance` subclasses draw a fixed floating-point **design**
  (e.g. `ToothpasteIconAppearance`: `moveTo 181.43, 78.29; bezierCurveTo 165.67, 78.29,
  152.86, 91.16, …`), **scaled to fit** the integer box. The fit-scale and the
  design's own fractional coordinates make the drawn content land at fractional device
  positions. Rounding these would deform the icons.
- **Charts / plots** — data-driven `scale`+`translate` to fractional positions
  (`renderingHelper` in the sample-dashboard plots).

All of this is Layer C: correct, inherent, and out of scope for the integer-placement policy.

## 7. Direct-shape chrome: the ONE crisp spelling per shape

Compactly-parametrisable chrome shapes (menu/button/window rounded rects, slider
stadiums, title-bar rings) do not go through `beginPath()`/`arc()` paths. They use
**SWCanvas's non-standard direct-call names as the shared vocabulary** — on the
SWCanvas backend these reach dedicated rasterizers (fast for solid colour +
source-over + uniform scale, with tier-0 rect-clip support so a per-widget damage
clip never materialises a full-surface mask); on the native backend the same names
are path-based polyfills in
`src/boot/extensions/CanvasRenderingContext2D-extensions.coffee`. One spelling per
shape is crisp on both backends at every `ceilPixelRatio` (integer logical box ×
integer scale = integer device box, and the rasterizers' contracts are pinned by
SWCanvas's core tests):

- **Rounded rect** — fill the widget box: `fillRoundRect 0, 0, w, h, r`;
  1-logical-px ring just inside it: `strokeRoundRect 0.5, 0.5, w - 1, h - 1, r`
  (valid because SWCanvas's 1px stroke snaps its corners onto the edges' pixel
  frame). Used by `BoxyAppearance` / menus / window chrome.
- **Stadium** — fill the widget box, both orientations, exactly `[0,w)×[0,h)`:
  `fillStadium 0, 0, w, h` (cap radius `min(w,h)/2` is implied). Used by
  `CircleBoxyAppearance` (sliders). Deliberately fill-only.
- **Circle** — fill inscribed in an s×s box at `x,y`: `fillCircle x + s/2, y + s/2, s/2`
  (covers exactly the box, both parities). Thick ring: `strokeCircle cx, cy, rMid`
  with `lineWidth` = ring thickness — the rasterized annulus is exactly
  `[rMid − lw/2, rMid + lw/2]`. Used by `IconAppearance`'s button rings (in the
  icon's specification space; the icon transform is always a uniform
  aspect-fit scale, so it hits the fast path). Under a NON-uniform transform
  SWCanvas gates the direct circle/arc paths onto the generic pipeline, which
  draws the correct ellipse — content needing ellipses simply renders slower,
  never wrong. ⚠ A ring is a mid-radius `strokeCircle`, never a `fillCircle`
  minus an inner `fillCircle` — at small radii the subtracted disc reads
  4-petaled under non-AA.
- **Line** — single straight segment: `strokeLine x1, y1, x2, y2` at the current
  `lineWidth` (SWCanvas's dedicated line rasterizer, hairline faintness rule
  included; the native polyfill strokes the two-point path). Multi-segment
  polylines stay ordinary stroked paths — per-segment direct calls would lose
  the joins.

The size-aware icons (`SizeAwareIconAppearance` + subclasses) speak this same
vocabulary for their curved and round shapes, plus plain filled/stroked paths for
oblique edges and free curves, on integer device-pixel geometry they compute
themselves: the geometry is the icon's business, the rasterization each backend's
(SWCanvas non-AA, native AA — the renders legitimately differ). Icon code never
re-implements a rasterization algorithm; only extra-small features (a few pixels)
may be hand-placed as fillRect runs. The doctrine lives in
`SizeAwareIconAppearance`'s header; the conversion case law in
`docs/plans/pixel-icons-plan.md` §5b.

**Geometry thinner than a device pixel — one rule, strokes and fills.** Stroke at the
TRUE sub-pixel width (e.g. a hairline in a tilted island); never pre-compensate. SWCanvas renders any stroke under
one DEVICE pixel wide as **1px geometry at opacity equal to its device width** — every pipeline, generic and direct,
keys the rule on the width through the enclosing transform (`getScaledLineWidth`), so the faintness scales with
the transform and the outline stays closed at any uniform scale. A FILL whose device box is under a pixel across an
axis is drawn the same way: as that box made one pixel thick (the row or column nearest its centre), at its mean
coverage as opacity. A thin PART inside a fill a pixel or more across both ways is not rescued — it may drop out
(the engine does no dropout control: a drawing that needs one is redrawn size-aware). Three consequences worth
knowing:

- a 0.5-logical stroke at dpr 2 is a TRUE 1px stroke — it renders crisp and
  fully opaque, not faint;
- the native backend honours the same rule through its own hairline handling —
  a fractional width comes out proportionally fainter there too (measured on
  Chrome: 0.5px black on white reads one uniform mid-gray, 0.5px white over red
  reads pink — on BOTH backends the faint stroke is a source-over blend with
  whatever lies beneath), so cross-backend the stroke WEIGHT matches even
  though the exact pixels differ (the usual native-vs-SWCanvas situation).
  This is the hairline faintness rule, NOT anti-aliasing: SWCanvas stays
  non-AA — one uniform level per stroke — while native distributes the
  coverage its own way;
- **the tell of geometry that misses the pixel grid is a tone the drawing does not name.** Thin geometry
  neither vanishes nor shreds into dashes: it shows faint. An icon or a drawing on integer geometry renders,
  on SWCanvas, in its own colours only — ink, paper, the fills it chooses — so a grey pixel in a black-on-white
  icon, or a pale grey mesh in a plot, marks a stroke or fill thinner than a device pixel. That is a defect
  to rework (a stroke one device pixel wide, a size-aware redraw), never a look to accept: a properly drawn
  line is fully inked. It reads more quietly than a gap does, so look for it, in review and in a sweep (a
  colour outside the drawing's own set).

The upstream reference for the rasterizer contracts, tier-0 clipping, the
per-shape eligibility conditions, the hairline stroke rule (incl. the
five-family opaque/alpha twin invariant) and the thin-fill rule is the SWCanvas repo's
`DIRECT-RENDERING-SUMMARY.MD` (§3, §5, "Thin-Fill Rule") and its `tests/core/046–055` and `103`.

## 8. Contributor checklist

- Adding a geometry mutator? Round at the commit point (mirror `__commitExtent` /
  `_moveToNoSettle`), and preserve any fractional *desired* value on the side — don't round it away.
- Adding a back buffer to a directly-drawn widget? Verify with the full gauntlet. Axis-aligned
  + text content is usually byte-safe; rotated/scaled/vector content may shift ≤1px (§5) and
  need a recapture — decide that up front.
- Seeing a 1px SystemTest shift after a paint/layout change? Check §5 (FP-sensitive content
  relocated) before assuming a placement bug — placement is almost certainly already integer.
