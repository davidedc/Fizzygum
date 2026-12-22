# The appearance paint convention — local logical coordinates through the ctx matrix

**Status**: reference (present-tense, verified against src). Landed by the appearance
local-coords arc (affine plan §7.7 — `docs/archive/appearance-local-coords-plan.md`). Read this
before writing or modifying any `*Appearance` paint body, and together with
`integer-pixel-placement-and-sizing.md` (the C1 float-arithmetic case law it leans on) and
`transforms.md` (the island architecture this convention feeds).

## The law

> An appearance body draws its widget's OWN pixels in widget-local LOGICAL coordinates,
> through the ctx matrix, inside the standard scope
> (save → damage clip → alpha → `useLogicalPixelsUntilRestore` → translate to widget position).
> Damage clipping, the shadow-silhouette fallback, and back-buffer/pattern blitting are the
> PREAMBLE's device-space business — a body never touches `al/at/sl/st`. The body receives the
> damage box as a LOCAL rect (`localDamageBox`) — **fills may be sized to it, art may not be
> placed relative to it**: art takes its geometry from the widget and lets the clip bound it.
> Exception, by declaration only: a body may draw in integer DEVICE pixels anchored at the
> widget origin when its art is dpr-conditional pixel work (the SizeAware family, the analog
> clock) — such a body documents it and never reads `al/at`.
> Ctx state set by a body is contained by the preamble's save/restore; leaving state as a
> contract for a callee within one body is allowed, across bodies it is not.

## The one preamble

`Appearance._paintInLocalScope aContext, clippingRectangle, appliedShadow, bodyFn`
(`src/Appearance.coffee`) is the single spelling of the scope. It returns undefined when there is
nothing to draw, else runs `bodyFn ctx, localDamageBox, appliedShadow` inside the scope and
restores. `localDamageBox` = the damage box translated to widget-local logical coordinates
(integer — both the damage box and the widget position are integer by the placement law).

### ⚠⚠ `localDamageBox` is NOT the widget's own rect

On a partial repaint it is a SUB-RECT of the widget — whatever region is being redrawn this pass.
That distinction is invisible when a body only fills: painting one colour over exactly the damaged
part gives the same picture however large that part is, which is why the background fills in the
tree pass it straight to `_fillLocalRectSnappedToDevicePixels` and are right to, and why a fill of a
fixed part of the widget (a seam between panes, a band's edge rule) intersects its own rect with it
and fills only that.

**Art is different.** Geometry placed relative to `localDamageBox` lands wherever the damage
happened to start, so the same widget draws differently depending on what else moved. Take art
geometry from the widget — origin `(0,0)`, extent `@widget.width()`/`@widget.height()` — and paint
the whole of it; the scope has already clipped to the damage box, so the partial case costs
nothing and needs no arithmetic. `Appearance._paintPlate` is the model: the plate is sized from
`@widget` alone (its whole box, its radius clamped to the box), and never reads the damage box.

⚠ **A screenshot test cannot see this class of bug** — it settles the world before capturing, and a
full repaint hides it. The instrument is the **paint-truthfulness gate** (`fg presuite` /
`fg gauntlet`'s `paint` leg), which forces a full repaint of each test's settled end-state and
compares. It is what caught a menu-row grip placed this way: six pixels, on the one path where a
row moved up because a neighbour was dragged out of the menu.

Related: the parameter was called `localArea` until the same trap was walked into; the name is now
the fact, because two independent comments already had to gloss it as "the damage box" at the point
of use. The class-level knob is `@clipsToDamageBox`.

The block is the LAST argument, which is what the CoffeeScript idiom needs. The scope's two knobs
are therefore **declared by the appearance class**, not passed per call — no appearance varies
either between paints, so each is a class-level fact:

`@alphaPolicy` picks the globalAlpha policy:

| policy | effect | users |
|---|---|---|
| `undefined` (the base) | `(appliedShadow.alpha or 1) × @widget.alpha` — the norm | almost everyone |
| `"none"` | globalAlpha untouched (ambient) | the sheet cells (edge/ring chrome) |
| `"backgroundTransparencyNormalPass"` | `@widget.backgroundTransparency`, normal pass only | the plot family |

⚠ A subclass inherits these like any field. That is correct here only because each declaring class
is also where the `_paintInLocalScope` call lives, so the field cannot reach a subclass whose paint
the declaration was not already deciding. Check that before adding a third knob.

`@clipsToDamageBox: false` skips the scope's damage clip — for a body whose every draw provably
bounds itself to damage∩tight (`RectangularAppearance`: its fills and stroke are exact rects). This is not an optimization but a PIXEL contract: in an
island buffer the ambient translate can be FRACTIONAL (a rotated-container payload's figure
has a fractional slot origin), where an added rect-clip's boundary quantization differs from
the fills' and cuts an edge column — the legacy device paint never clipped, so neither may
the converted one. (Found at dpr 2 via `macroDropIntoRotatedStretchablePanelStretchesOnResize`.)

`Appearance._fillLocalRectSnappedToDevicePixels` is the fill spelling for every fill that
legacy code routed through `Widget.paintRectangle`: it reproduces that path's `Math.round`
device-grid quantization. For integer geometry it is the identity; it exists because PLANE
positions can be legitimately fractional (the reparent-transparency figure landing), where
raw fractional fills would quantize at the rasterizer instead.

Class-specific pre-guards (shadow-pass early returns, `thisSpacerIsTransparent`, the sheet
back-ref checks) stay in the caller, before the scope call.

## Why through-the-matrix

- **Vector replay** (affine plan §7.1/§7.2): a body that draws through the CTM can be replayed
  under an arbitrary transform; a body that computes `* ceilPixelRatio` device coordinates
  cannot. After this arc, every body except the declared device-space family is replay-shaped.
- **No fast path is lost**: SWCanvas's direct-shape dispatchers gate on
  `isAxisAligned`/`isUniformScale`, never on `isIdentity` — a translate/scale CTM disengages
  nothing (the complete per-entry dispatch table lives in the SWCanvas repo's
  `DIRECT-RENDERING-SUMMARY.MD` §3).
- **Byte-identity is provable for integer/dyadic geometry**: under an integer translate and the
  dpr scale, integer/dyadic coordinates map to the exact same device values (IEEE-754 exact),
  so the conversion changed no reference. Non-dyadic arithmetic (`/3`, trig, fit-scales) is the
  C1 hazard — preserve association order when touching such a body
  (`integer-pixel-placement-and-sizing.md` §5).
- **Text wins at dpr 2**: the SWCanvas atlas direct-blit requires the CTM scale to equal the
  dpr; absolute-device text on the world context missed it.

## The declared device-space exceptions

- **The SizeAware icon family** (`src/icons/SizeAwareIconAppearance.coffee`, base + its icons):
  dpr-conditional integer-device pixel art, by documented design. The law's exception clause.
- **The analog clock** (`AnalogClockAppearance`): the same kind of work — its face, marks and hands
  are whole device pixels whose parity matches the face's centre (`pixelsForUnits`), so a hand is the
  same width pointing every way — in its own device-space preamble, anchored at the widget origin.
- **Blits are preamble business**: a back-buffered widget's blit (`BackBuffer.blitOf`, named so
  an appearance can compose it). `PaletteAppearance` is a two-layer shape over that blit: a cached
  buffer is keyed on class + extent (+ the code a widget holds of its own) and therefore SHARED, so anything per-instance — a palette's
  choice marker — has to be drawn live on top, and that half rides the scope. Such an appearance
  keeps its own entry (it calls the blit before opening the scope).
- **Pattern fills**: a `CanvasPattern` anchors to the coordinate space — under the scope's CTM
  the tile would scale with the dpr and its phase would follow the translate.
  `DesktopAppearance._paintBackgroundPatternFill` therefore runs AFTER the scope closes, in
  device pixels, through `Wallpaper.fillPattern`, the one fill of a pattern, which a mark laying the
  desktop's paper shares (`Paper.paintBackgroundInto`), so its tile lands where the desktop's does.
- **The editor-focus selection outline** (`Widget._drawSelectionOverlay`) is not an appearance body
  but is laid out like one, in ONE scope every painter of a ring shares (`Highlight.paintSelectionRing`):
  it clips to the damage box in device pixels, then works in logical pixels translated to the ring's box,
  and the drop outline's painter (`Highlight.paintRing`) draws it in the context the painter paints
  into — the world canvas, or its island's buffer. Its painters: the widget itself, round its own box; a
  window round its page, in its gutter (`FrameWdgt._paintPageSelectionRing`, called from the window's own
  `paintIntoAreaOrBlitFromBackBuffer` after its fill and before its children); a viewport round its plane,
  in its margin (`ViewportWdgt._drawSelectionOverlay`, from the clipping widget's overlay seat, last, over
  its plane, its bars and its border); and a panel round a kept mark standing on it, outside the mark's box
  (`PanelWdgt._paintRingOfHostedMark`, right after that mark among its children, so what stands in front
  of the mark covers it).

## The vocabulary law: pixels say "damage", layout says "dirty"

- **damage** names a pixel REGION needing repaint, in any of its three lives: the world's
  per-cycle rect list (`world.damageRects`, derived by the flesh-out and repainted by
  `_repaintDamagedRects`), the in-flight clip descending the paint recursion
  (`damageBox`/`localDamageBox` — the damage-box law above), and a kept surface's invalidated
  regions (`TransformFrameWdgt._islandBufferDamageRects`).
- **dirty** names layout-engine invalidation state and nothing else (`hasDirtyDescendant`,
  `dirtyRoots`, the dirty-tree climb).
- Deliberately neither: the text-atlas settle-gate booleans (`anyTextDirty` family — "needs
  recomposite" state, the screenshot-ready gate's vocabulary) and English "broken" meaning
  NOT WORKING (the invariant `alert "... is broken"` probes; a failing test).

## Related spellings

- `IconAppearance` keeps its own scope: a different translate+scale into its 200×200 spec
  space — already through-the-matrix, untouched by this arc.
- `RectangularAppearance.paintStroke` draws the rectangular border at ONE LOGICAL pixel
  (2 device px at dpr 2) — the same thickness and the same raw local spelling as
  `BoxyAppearance.strokeOutline` (`lineWidth 1`, half-logical-pixel inset), so every
  rectangular-family border shares one look through the matrix. It is also a standalone entry
  (clipping panels and the world re-stroke after children), so it derives its own key values.
  Deliberately NOT device-grid-snapped: a widget's plane position is integer by the placement
  law (snapping is provably the identity), and the one genuinely fractional offset — a
  compensating wrapper's figure origin plus its rotation pair — lives in the CTM, which a body
  never reads. Thin strokes render CONTINUOUSLY under rotated composites: SWCanvas samples the
  rotation composite bilinear (`docs/architecture/transforms.md` §8, sampling contract), so a
  1-2px feature cannot disintegrate into dashes at the warp.
- `BoxyAppearance.paintStroke` is the rounded-box twin of that after-children entry, with one
  difference: it paints only when the appearance's `strokesOverChildren` knob is on (a clipping
  widget whose outline must be painted OVER its content — the redesign's frame look). With the knob
  off the stroke is painted once, with the fill, under the children; with it on, once, after them.
  It shares `strokeOutline` with the base paint, so `BubblyAppearance`'s outline strokes from either
  entry, and it takes per-corner radii (an HTML5 `roundRect()` 4-array in `cornerRadius`).
