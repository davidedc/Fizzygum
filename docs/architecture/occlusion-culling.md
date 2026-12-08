# Occlusion culling — purpose and mechanism

**Status**: reference (feature LANDED — Avenue A, top-level, stateless). This documents what
ships and why. For the feasibility study, the correctness derivation, the measurement
methodology, and the deferred follow-on phases (Avenue B, descend), see
[`docs/plans/occlusion-culling-plan.md`](../plans/occlusion-culling-plan.md). This feature is orthogonal to and
composes with [`docs/archive/interactive-render-perf-A-C-plan.md`](../archive/interactive-render-perf-A-C-plan.md):
that one makes the painting that DOES happen cheaper; this one avoids painting occluded widgets
at all.

## TL;DR

- The canvas repaints damage regions ("damage rectangles") **back-to-front**. If some widget in
  the paint stack draws a **solid opaque fill that fully covers** the damage rect, everything
  painted *beneath* it in that rect is wasted overdraw (profiling: ~35% of a busy-drag frame was
  raw fill rasterization, much of it hidden behind opaque windows).
- **The fix**: before painting a damage rect, find the frontmost widget that provably paints an
  opaque fill covering the whole rect, and **start painting from there** — skipping the desktop
  fill and every widget behind it, within that rect.
- **The same claim answers two more questions** (§2c, §2d): a widget's drop shadow is painted only
  round its own opaque body, which its content then fills; and a window being DRAGGED — it rides
  the hand, which paints last — covers what it is dragged across, so where it covers, the world
  paints the hand alone and the rest of the rect, up to four strips, the full way.
- **Correctness is a one-way trap**: a wrong "it's covered" silently drops pixels (caught only by
  the byte-exact SystemTests). So the coverage test is **conservative by construction** — any
  uncertainty yields "not covered", making every error a false *negative* (a redundant repaint),
  never a dropped pixel.
- **Measured**: on a busy 21-window desktop (SWCanvas, plain wallpaper), same-build A/B shows
  window-drag ~3.0×, pen-draw ~2.1×, and a clock-behind-window "covered" scene ~4.3× cheaper per
  frame; the coverage scan itself is not a profile hotspot. Dragging ONE large window, the shadow
  and carried-coverer forms with the rounded-clip split (§5b) take a 1600×1000 window's paint from
  29 to 8.5 ms a frame: 37 fps to 60.

## 1. The problem it solves

Painting is a recursive, **back-to-front** walk driven by the damage system
(`WorldWdgt._repaintDamagedRects` → `fullPaintIntoAreaOrBlitFromBackBuffer` per damage rect). For each
damage rect the world paints its own desktop fill, then every top-level widget from rearmost to
frontmost (`world.children` is a back-to-front array), each painting its whole subtree; later =
on top. When an opaque window sits in front of that rect, the desktop fill and every rearward
widget are painted and then **completely overpainted** — pure overdraw.

The architecture already anticipated this (GitHub issue #149): an opacity-driven child-skip already
ships in the *shadow* path of `ClippingWdgt.coffee`. This feature adds the equivalent skip for **content** painting.

## 2. The mechanism (Avenue A — stateless per-rect pre-scan)

Two pieces, both in the framework source — the predicate and the per-rect skip; §2c and §2d are
two more uses of the same predicate:

### 2a. `Widget::opaqueCoveredRect()` — the coverage predicate

Returns the axis-aligned rectangle this widget **provably paints fully opaque**, in logical px
world coordinates, or `undefined`. It is the single geometry the whole feature rests on, and it is
answered at **two layers**: the widget decides whether its paint is *modulated* out of a claim, and
the **appearance** supplies the claim's *geometry*, beside the paint that creates it. Everything is
evaluated at runtime (never baked per class — appearances are swapped live, e.g. a re-parented
window flips Rectangular↔Boxy).

**`Widget::opaqueCoveredRect()` — the widget-side gates**, then `@appearance?.opaqueCoveredRect()`:

1. **Not ephemeral** (`not @isEphemeral()`) — highlights / drag affordances are translucent
   screen-toppers, never coverers.
2. **Opaque** — `@alpha == 1` and `@color._a == 1` (a translucent colour makes `fillStyle` emit
   `rgba(…)`).

**`Appearance::opaqueCoveredRect()` — the shape-side geometry.** The base answers `undefined`: a
shape makes no coverage claim unless it states one. Two state one:

- `RectangularAppearance` → the **tight box** (bounds minus the four paddings — the main fill clips
  there), or the **full bounds** if there is an opaque `backgroundColor` (which fills the whole
  clipped bounds, padding ring included);
- `BoxyAppearance` (rounded windows) → the **inscribed box**: bounds inset by `cornerRadius + 1` on
  every side (the straight edges fill crisply; only the corner arcs anti-alias, so +1 is
  conservative).

⚠⚠ **A claim is inherited, and a subclass that changes the OUTLINE must therefore refuse it.**
`BubblyAppearance` does: its rounded body occupies only the top `h - h/5` of the box (the rest is
the tail strip), so `BoxyAppearance`'s inscribed box reaches below the fill for any bubble taller
than about `5×(cornerRadius+1)` — and a `SpeechBubbleWdgt` standing on the desktop is a direct child
of the world, so it *is* asked. It overrides back to `undefined`. `DesktopAppearance` inherits the rectangular claim correctly
(a wallpaper tile sits *on* the full fill), as `MenuAppearance` does the boxy one;
`SimpleDropletAppearance` (a rounded well) claims nothing.

ⓘ The back-buffered widgets (`StringWdgt`, `CanvasWdgt`, `PaletteWdgt` and their subclasses) blit
an offscreen buffer of unknown per-pixel opacity and claim nothing: a text has no appearance, and a
palette's and a canvas's (`PaletteAppearance`, `CanvasAppearance`) answer `undefined`, so nothing at
the widget layer has to test how a widget's paint is routed. Every other class that
draws arbitrary pixels — `HandleWdgt`, `LayoutChromeWdgt`, `LabelButtonWdgt`, `PenWdgt`,
`CellWdgt`, `SheetHeaderCellWdgt`, `AnalogClockWdgt`, `Example3DPlotWdgt`,
`GraphsPlotsChartsWdgt` — does so through its own `*Appearance` subclass, which takes the base's
`undefined`.

**A transform island claims through its one content** (`TransformFrameWdgt.opaqueCoveredRect`, its
section "THE OCCLUSION CLAIM"). At identity an island is a plain invisible panel and claims nothing.
Turned or scaled, it answers the largest upright rect inside where its warp lays down its content's
own claim:

- **Its conditions**, each answering `undefined` when in doubt: the page draws on SWCanvas; the
  island is not ephemeral and `@alpha == 1` (the composite draws at `globalAlpha` = its alpha); it
  has exactly one child; that child's claim, cut to the slot (the buffer holds nothing outside it),
  is not empty; and the child is **about to paint there** (`not preliminaryCheckNothingToDraw`).
  That last gate looks BELOW the island: a hidden or collapsed content leaves the buffer empty
  while the island itself stays visible, and no reader's own guard asks what an island holds
  (`SystemTest_macroRotatedWindowHiddenContentClaimsNoCover` fails without it).
- **Its geometry**: the content's claim is inset 2 logical px a side in the island's VIRTUAL
  plane, where the warp's taps read the buffer (`ceil(2 / scale)` below a scale of 1); the largest
  upright rect inside that, as the spec turns and scales it, is
  `TransformSpec.largestAxisAlignedRectInsideTurned`; it is moved to where the spec maps the
  inset rect's EXACT centre (`mapPoint`, right for an absent and a pinned anchor alike), rounded
  inward, and one more px is taken off each side. Every pixel inside then samples opaque texels
  only, and SWCanvas writes it fully opaque.
- **Where**: the SWCanvas page alone. The claim is a statement about a sampler. SWCanvas's is read
  and measured here (a paint-twice oracle, §5c); the browser's own is neither, and the native page
  warps a turned window at almost no cost. The native page's claim is banked
  (`docs/archive/rotated-window-drag-plan.md` B10).

Its readers are the three below, unchanged: a turned window on the desktop is a frontmost coverer
(§2b), its shadow shows only outside the rect (§2c), and dragged, it covers what it crosses (§2d).
An island nested in another island's content is asked by none of them.

ⓘ The world itself is never asked: its readers ask the desktop's widgets (§2b), a shadow's caster
(§2c), what the hand carries (§2d), and an island its one content (above).

Padding ≠ 0 and a *translucent* `backgroundColor` are **not** exclusions — the tight-box result
already accounts for both.

**Its sibling predicate is [`shapeContainsPoint`](widget-authoring-guidelines.md#5-appearance)**,
the pointer's shape question, which shares no code with this one on purpose: this one is about how
much a widget *paints* (and so consults `@alpha` and colour opacity, and must be conservative in
the direction of claiming less), while that one is about where a widget *is* (and so consults
neither, and is exact).

### 2b. `WorldWdgt::_paintedFromFrontmostCoverer(aContext, aRect)` — the per-rect skip

Called from the world's `fullPaintIntoAreaOrBlitFromBackBuffer` **before** the normal `super()`
pass; if it returns `true` (it did the painting), `super()` is skipped and only the hand/cursor is
painted on top as before. It:

1. bails if `WorldWdgt.occlusionCullingEnabled` is off, or the context is not the live screen
   (scratch / back-buffer contexts and their bookkeeping are left untouched);
2. narrows the rect to the desktop: `damagedPart = aRect ∩ boundingBox()`; bails if empty;
3. **reverse-scans `world.children`** (back-to-front array ⇒ reverse = front-to-back): the first
   child whose `opaqueCoveredRect()` contains `damagedPart` (with a **+1px** margin for
   logical-grid rounding) **and** whose `clippedThroughBounds()` contains `damagedPart` (so an
   ancestor clip hasn't cut the fill) is the coverer;
4. if found: preserves the world's own paint-record bookkeeping
   (`_recordDrawnAreaForNextDamageRects` — the world can itself be a damagedWidget, e.g. on a
   wallpaper change), then paints the coverer **and everything in front of it** (`children[k..]`)
   narrowed to `damagedPart`, replicates the trailing panel stroke, and returns `true`;
5. else returns `false` → the caller paints the normal full-depth way.

### 2c. `Widget::_partsWhereMyShadowCanShow(aContext, clippingRectangle)` — the shadow under its own body

A widget with a drop shadow (`@shadowInfo`) paints its whole subtree TWICE in its full paint
(`Widget::fullPaintIntoAreaOrBlitFromBackBuffer`): first as shadow — a translucent blend, the
costliest fill there is on SWCanvas — then as itself, over the same rect, in the same context,
under the same clip. Every shadow pixel inside the widget's own `opaqueCoveredRect()` is then
filled solid by its content. So the shadow pass is handed only the parts of the rect outside that
claim: `clippingRectangle.areasOutside coveredRect` — `Rectangle::areasOutside`, a rect minus a
rect as up to four rectangles that never overlap (two full-width bands above and below, two pieces
left and right between them) — one shadow paint per part. A large window's shadow pass shrinks to
the thin ring its shadow actually shows in.

The same two gates as §2b (`WorldWdgt.occlusionCullingEnabled`, the live screen) — anywhere else the
whole rect. It is the ONE shadow call site, so every `_fullPaintIntoAreaOrBlitFromBackBufferJustShadow`
override (`ClippingWdgt`'s opaque-panel shortcut, `TransformFrameWdgt`'s) is handed the smaller parts
without knowing.

### 2d. `WorldWdgt::_partCoveredByWhatTheHandCarries(aContext, aRect)` — the carried coverer

A dragged window is not in `world.children`: it rides the hand, which the world paints LAST, on
top of everything — so §2b never asks it, and a large window dragged over the desktop covers the
damage of its own drag without that cover ever saving a pixel. The world's full paint
(`WorldWdgt::fullPaintIntoAreaOrBlitFromBackBuffer`) asks it first:

1. the same two gates as §2b;
2. the first hand child whose `opaqueCoveredRect()` meets `aRect ∩ boundingBox()`, and that paints
   there at all (`preliminaryCheckNothingToDraw`, which walks visibility up through the hand) — the
   hand clips nothing, so no ancestor clip can cut its fill;
3. if found, the covered part is painted with the HAND alone, and the rest of the rect —
   `aRect.areasOutside coveredPart`, up to four strips — the full way, each strip still offered to
   §2b's frontmost-coverer skip. The world's own paint-record bookkeeping
   (`_recordDrawnAreaForNextDamageRects`) is kept once, as §2b keeps it.

This is what makes a dragged window's OWN damage — its old and new place plus its shadow, each a
rect no top-level widget covers — cheap: the inside of the window is painted once, by the window.

## 3. Why it is safe

When a coverer is found, its opaque fill covers every pixel of the damage rect, so anything
skipped beneath it would have been overpainted anyway — the final pixels are identical to the
full-depth pass. This holds even for the coverer's own drop shadow: all painting is clipped to
`damagedPart`, and the coverer's fill (which contains `damagedPart + 1px`) overpaints its own
pre-content shadow. §2c is that last sentence made general: what its shadow pass leaves out is
exactly what its own content pass fills. §2d is §2b with the hand as the frontmost child: what the
hand alone paints over the covered part, the carried widget's fill overpaints there in the full
pass too, and the strips round it are painted the full way. Splitting a rect is itself pixel-exact:
every paint is clipped to the rect it is handed, and a fill or a blend touches each pixel once, so
painting four disjoint parts paints what painting their union paints. The only way to be wrong is
to *over-claim* a covered rect, and every gate in §2a guards against that by yielding `undefined` /
a smaller rect on any doubt. The byte-exact
SystemTest suite (300+ tests × dpr1/dpr2/WebKit — `fg status` prints the live count) is the proof;
it also empirically covers the paint-record skip.

## 4. The control flag

`WorldWdgt.occlusionCullingEnabled` (default `true`) is a **class-level** property, so it is
invisible to world-snapshot serialization. It exists to:

- drive the `prof-interactive.js --cull=on|off|both` **same-build A/B** measurement, and
- serve as the `DETERMINISM.md` **"disable the mechanism"** first move — if a suspect SystemTest
  still fails with it `false`, the failure is not this feature.

Setting it `false` restores the exact untouched `super()` paint path, the whole-rect shadow pass
and the hand painted over the whole rect: all three forms (§2b–§2d) answer to it.

## 5. Measured impact

Same-build A/B via `docs/profiling/prof-interactive.js --sw --wallpaper=plain --cull=both --occl`
(busy ~21-window desktop, dpr1, 2 reps), cull off → on:

| phase | median off → on | speedup | fire-rate |
|---|---|---|---|
| window drag | 84 → 28 ms | ~3.0× | ~72% |
| pen draw | 86 → 40 ms | ~2.1× | ~68% |
| clock behind a window (`covered`) | 58 → 13 ms | ~4.3× | ~99% |

The coverage scan is not a hotspot (the per-frame median *drops*, not rises; ~25k cheap
rect-tests over a whole run). Instruments: `--occl` adds per-phase {rects seen, culled fires,
fire-rate} counters + a scan-call count; the `covered` phase parks a large window over the desktop
`AnalogClockWdgt` and holds input-free frames (the clock keeps animating under it).

### 5b. One large window, dragged (2026-12-07)

The complaint this answered: on SWCanvas a window dragged across a quiet desktop drops under
60 fps as soon as it is large, where the native canvas stays smooth. A drag probe (one SampleDocApp
window float-dragged by its title bar, 120 frames, headless Chrome, 2560×1300, dpr 1) split the
frame three ways: the shadow pass under the window's own body (~26%), the rounded-outline child
clip (~40% — SWCanvas then built a non-rectangular clip's mask one pixel at a time over the whole
clipped area and tested it per pixel in every fill under it), and the window itself never being a coverer (busy
desktop: ~90–110 ms a frame). The three answers are §2c, the band split of the rounded clip
(`Widget::_paintChildrenInsideMyRoundedOutline`: the rows between the corner squares need no mask,
[`visual-design-system.md`](visual-design-system.md) §4.7) and §2d. Paint ms per drag frame,
median, the same build with the three restored at runtime for "before":

| window, desktop | before | after |
|---|---|---|
| 800×500, empty | 9.0 | 5.3 |
| 1600×1000, empty | 29.2 | 8.5 |
| 2400×1200, empty | 42.5 | 8.4 |
| 1300×900 over four 1300×900 windows | 87.8 | 13.5 |
| 1200×750 at dpr 2 (1512×900 viewport) | 57.2 | 15.0 |

Separately, 1600×1000: the shadow form alone 26.7 → 20.0, the clip split alone 26.7 → 14.8 (the
prototypes'). Headed, the 1600×1000 drag goes from 37 fps to the display's 60. A paint-twice oracle
(each live damage rect painted the old way and the new way from the same pixels, the surfaces
compared) reads 0 differing pixels over every rect of a drag, its drop and the still frames after it
— one window, the busy desktop, a slide app, dpr 2 — and bites on two plants: a 30 px over-claim,
and the rounded clip dropped (in the scenes where content reaches a corner notch). Probe and
oracle: `Fizzygum-tests/.scratch/sw-perf/` (gitignored).

### 5c. One large window, turned (2026-12-08)

The window of §5b turned 15° on the SWCanvas page and dragged the same way: the island's claim
(§2a) takes a drag frame's paint from 16.1 to 11.3 ms at dpr 1 (55 to 66 fps) and from 60.1 to
38.8 ms at dpr 2. Both figures already include the warped layer, which makes the drag copy instead
of warp ([`transforms.md`](transforms.md) §8.1); before either, the frame took 71 and 282 ms. A
paint-twice oracle (each live damage rect painted with the island's claim withdrawn and with it,
from the same pixels) reads 0 differing pixels in every rect of a drag, its drop and the still
frames after it. It does so at 15°, 44°, 45°, 90°, 135°, 180°, 270° and 340°, at 15° scaled 1.5
and 33° scaled 0.6, at a scale of 1.5 and of 0.6 alone, with a pinned anchor, and at dpr 2. A
30 px over-claim makes most rects differ. ⚠ The oracle sees an over-claim only where what lies
behind the claim CHANGES between frames. A run whose drag carries nothing reads 0 whatever the
claim (at some angles and scales a large window's title bar leaves the screen and the grab
misses it), so count the carried-coverer fires before trusting a clean read.

SWCanvas builds a clip mask, and an opaque fill reads it, a byte (8 pixels) at a time (its
`DIRECT-RENDERING-SUMMARY.MD` §9 entry 36), so the clip in one piece costs a fraction of the ~40%
above, and the band split keeps that fraction. 1600×1000, paint ms per drag frame, median, interleaved:

| | split on | clip in one piece |
|---|---|---|
| dpr 1, the engine before | 8.1 | 11.6 |
| dpr 1, the byte-at-a-time engine | 8.0 | 8.25 |
| dpr 2, the engine before | 20.3 | 35.0 |
| dpr 2, the byte-at-a-time engine | 19.95 | 21.35 |

## 6. Scope and future work

What ships is **top-level** culling: it skips a damage rect's overdraw only when a single
**top-level** `world.children` widget covers the **entire** rect (§2b), or a widget the hand
carries covers some of it (§2d, the plan's P5b and P5c as one); and a shadow under its own caster's
body (§2c). A turned or scaled transform island takes part in all three through the upright rect
inside its turned body, on the SWCanvas page (§2a); a claim the turned body's own shape, an island
nested in another island's content, and the native page's claim stay banked
(`docs/plans/affine-transforms-plan.md` §7 item 3, `docs/archive/rotated-window-drag-plan.md` B10).
Deferred (owner-gated, detailed in the plan):

- **Avenue B (P4)** — a maintained, incrementally-invalidated list of the sizable opaque widgets +
  their covered rects, replacing the per-rect scan with an O(short-list) lookup. Same
  `opaqueCoveredRect()` geometry, just cached; its defining risk is **staleness** (a missed
  invalidation drops pixels), which is why the stateless Avenue A shipped first.
- **Descend / per-widget (P5)** — test *each* widget's clipped redraw against the opaque set, so a
  rect that no single widget covers can still skip its individually-occluded widgets (needs a
  tree-wide z-order; partial coverage needs fringe clipping, P5c). This is where the residual
  ~30% of overdraw — the rects Avenue A can't fire on — lives.

## 7. Verifying / debugging

- Correctness gate: `./fg gauntlet` (dpr1 + dpr2 + WebKit, all byte-exact) + `./fg homepage`. A
  dropped pixel fails loudly; **fix the predicate, never recapture references** to hide it.
- A suspect SystemTest: flip `WorldWdgt.occlusionCullingEnabled = false` and re-run — if it still
  fails, it is not this feature.
- Measure: `node docs/profiling/prof-interactive.js --sw --cull=both --occl` (always `--sw`; the
  software backend is the felt runtime). Read the fire-rate before judging ms deltas. With
  `--cull=off`, §2c and §2d are off too.
