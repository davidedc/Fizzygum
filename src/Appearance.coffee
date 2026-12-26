# The base of the pluggable per-widget painters. The paint convention (the law, its
# rationale, and the declared device-space exceptions) is in
# docs/architecture/appearance-paint-convention.md: a body draws its widget's OWN pixels
# in widget-local LOGICAL coordinates through the ctx matrix, inside _paintInLocalScope
# below — device-space business (damage clipping, blits, the shadow-silhouette fallback)
# belongs to the preamble, never to bodies.
class Appearance

  widget: undefined

  # ===== the two _paintInLocalScope knobs, DECLARED per class =====
  # Neither varies between paints of the same appearance, so both are class-level facts rather than
  # call arguments (the field-as-truth idiom used for claimsSpace / laysIconsHorizontallyInGrid).
  #
  # @alphaPolicy — which globalAlpha the scope establishes:
  #   undefined — the shadow-aware product (appliedShadow.alpha or 1) × widget alpha (the norm)
  #   "none"    — untouched; the body paints at the ambient alpha (the sheet cells' edge/ring chrome)
  #   "backgroundTransparencyNormalPass" — @widget.backgroundTransparency, normal pass only (the
  #               plot family: in the shadow pass the body's simpleShadow sets its own)
  alphaPolicy: undefined
  #
  # @clipsToDamageBox — RectangularAppearance declares FALSE:
  # its legacy device paint never clipped (its fills/stroke bound themselves to damage∩tight), and
  # adding the clip is NOT free of pixels — in an island buffer the ambient translate can be
  # FRACTIONAL (a fractional slot origin), where the clip's own boundary quantization differs from
  # the fills' and can cut an edge column (found at dpr 2, macroDropIntoRotatedStretchablePanel…).
  clipsToDamageBox: true
  # A colour of my own, painted instead of my widget's @color: an icon whose ink is fixed whatever
  # its widget's colour says -- a toolbar creator's glyph, in the toolbarGlyph ink, on a tool cell
  # whose look shows the tool's state (GlassBoxBottomWdgt) -- takes it here, at construction. (A
  # toolbar property tool takes none: its ink follows its state, read at paint.)
  ownColorInsteadOfWidgetColor: undefined

  #: initialization

  constructor: (@widget, @ownColorInsteadOfWidgetColor) ->

  #: geometry

  # ===== the two SHAPE questions an appearance answers about a point / a rect =====
  # Both are about the OUTLINE I draw, not about how see-through the drawing is: neither
  # consults @widget.alpha, and neither is a claim about ink. That separation is the point —
  # `alpha` and `backgroundTransparency` change how a shape is PAINTED, never where it IS.

  # Does my outline contain this point? (widget-plane logical coordinates.)
  #   TOTAL: every implementation must answer for EVERY point, false outside the widget's
  # bounds included — a caller may hold no bounds test of its own. The base claims the whole
  # box: an appearance that does not describe an outline is taken to fill the box it is given,
  # which is what an icon glyph, a clock face or a label button all want. ⚠ That default is
  # DECLARED here rather than left to a hole, because 104 of the 112 appearance classes take it:
  # an unanswered predicate hands `undefined` to a caller expecting a boolean, and a whole
  # subsystem then rides on how the caller happens to coerce it.
  #   ⚠ A subclass that changes the OUTLINE must re-answer: BubblyAppearance's tail leaves the
  # bottom fifth of the box outside the rounded body, so inheriting BoxyAppearance's test
  # over-claims there (see its own note).
  shapeContainsPoint: (aPoint) ->
    @widget.boundsContainPoint aPoint

  # The axis-aligned rectangle my paint provably fills FULLY OPAQUE, in LOGICAL px world
  # coordinates — or undefined for "I make no claim". The occlusion-culling pre-scan
  # (WorldWdgt._paintedFromFrontmostCoverer) skips everything behind a widget whose rect
  # covers the damage, so this is the one answer here that must be CONSERVATIVE: a too-big
  # rect silently drops pixels painted beneath, caught only by the pixel-exact SystemTests.
  #   The widget-side gates (alpha, colour opacity, ephemerality) live on Widget.opaqueCoveredRect,
  # which asks this only once they pass. ⚠ Same non-inheritance warning as above, and here it
  # has teeth: a subclass whose outline leaves part of the box unfilled MUST override back to
  # undefined, or the culler will drop real pixels.
  opaqueCoveredRect: ->
    undefined

  #: drawing

  # The key-values half of the paint preamble: bail (undefined) if there is nothing to draw, else return
  # the [damageBox,sl,st,al,at,w,h] key-values (undefined when the widget is sub-pixel / off-clip). ZERO draw
  # ops. _paintInLocalScope below consumes it; RectangularAppearance's paint also calls it directly
  # as an early bail that gates its post-scope stroke + wallpaper epilogues.
  _calculateKeyValuesOrNil: (aContext, clippingRectangle) ->
    if @widget.preliminaryCheckNothingToDraw clippingRectangle, aContext
      return undefined
    [damageBox,sl,st,al,at,w,h] = @widget.calculateKeyValues aContext, clippingRectangle
    return undefined if w < 1 or h < 1 or damageBox.isEmpty()
    return [damageBox,sl,st,al,at,w,h]

  # THE one appearance paint scope (the appearance paint convention): undefined when there is nothing
  # to draw, else runs
  #   bodyFn aContext, localDamageBox, appliedShadow
  # inside save → damage clip → alpha → logical pixels → translate to the widget position, then
  # restores. The body draws the widget's OWN pixels in widget-local LOGICAL coordinates through
  # the ctx matrix; localDamageBox is a widget-local logical rect (integer), handed over so a body
  # can fill exactly the part of itself being repainted.
  #   ⚠⚠ IT IS NOT THE WIDGET'S OWN RECT, and on a partial repaint it is a sub-rect of it. Fills may
  # use it, because painting one colour over exactly the damaged part gives the same picture either
  # way. ART MAY NOT: geometry placed relative to it lands wherever the damage happened to start.
  # Take art geometry from the widget (`@widget.width()`/`height()`, origin 0,0) and let the clip
  # bound it — _paintPlate below is the model, and a grip that ignored this came
  # back three pixels short whenever a neighbouring row was removed.
  #   Device-space business (the damage clip here, back-buffer blits, the shadow-silhouette
  # fallback) stays OUT of bodies — a body never sees al/at.
  # (IconAppearance keeps its own scope: a different translate+scale into its 200×200 spec space.)
  #
  # The two knobs are DECLARED BY THE CLASS (@alphaPolicy / @clipsToDamageBox below), not passed per
  # call, because no appearance varies them between paints — each one wants a fixed policy for its
  # whole life. Declaring them keeps this signature at four operands with the block LAST, which is
  # what the CoffeeScript block idiom needs; carrying them as a bag in front of the block instead
  # made every default caller write `undefined` to reach past it (R3 of
  # docs/architecture/constructor-and-parameter-conventions.md — 8 of the 14 callers did).
  _paintInLocalScope: (aContext, clippingRectangle, appliedShadow, bodyFn) ->
    keyValues = @_calculateKeyValuesOrNil aContext, clippingRectangle
    return undefined unless keyValues?
    [damageBox,sl,st,al,at,w,h] = keyValues

    # soft hook, only CaretWdgt defines it (the inert paint-time re-place); same slot it always
    # ran in: after the key values, before any ctx op
    @widget.justBeforeBeingPainted?()

    aContext.save()

    # clip out the damage rectangle as we are
    # going to paint the whole of the box.
    if @clipsToDamageBox
      aContext.clipToRectangle al,at,w,h

    if @alphaPolicy == "backgroundTransparencyNormalPass"
      if !appliedShadow?
        # `? 1`: an absent backgroundTransparency means fully opaque (Widget's class-level
        # default) — never hand the canvas an undefined. See the note in
        # StringWdgt::_prepareTextBufferContext: an invalid globalAlpha is not necessarily
        # loud, and relying on "the previous value stands" would silently paint at whatever
        # alpha the ambient context happened to carry.
        aContext.globalAlpha = @widget.backgroundTransparency ? 1
    else if @alphaPolicy != "none"
      aContext.globalAlpha = (if appliedShadow? then appliedShadow.alpha else 1) * @widget.alpha

    aContext.useLogicalPixelsUntilRestore()
    widgetPosition = @widget.position()
    aContext.translate widgetPosition.x, widgetPosition.y

    bodyFn aContext, damageBox.translateBy(widgetPosition.neg()), appliedShadow

    aContext.restore()


  # The scope of a paint that is NEVER in the shadow pass — an after-children stroke (a frame's or a
  # page's edge), a border painted over its fill: _paintInLocalScope with no applied shadow. Its one
  # `undefined` is that absent shadow VALUE, an operand, not a hole (R3 of
  # docs/architecture/constructor-and-parameter-conventions.md): every caller of _paintInLocalScope
  # passes all four arguments, because the trailing bodyFn is required. Naming the case here keeps
  # that literal in one place.
  _paintInUnshadowedScope: (aContext, clippingRectangle, bodyFn) ->
    @_paintInLocalScope aContext, clippingRectangle, undefined, bodyFn

  # Fill a widget-local rect SNAPPED to the device-pixel grid — the quantization contract a
  # device-space fill carries, i.e. each edge Math.round()ed to a whole device pixel. For the
  # normal integer-geometry widget the snap is the identity (bit-exact same fill). It exists
  # for the widgets whose PLANE position is legitimately FRACTIONAL — a payload dropped into a
  # rotated container lands at the inverse-mapped screen point (the reparent-transparency
  # figure), fractional in general — where handing the raw fractional rect to the rasterizer
  # rounds edges differently (ceil(v−0.5) boundaries) than the legacy Math.round did, shifting
  # a fill edge by 1 device px (found at dpr 2, macroDropIntoRotatedStretchablePanel…). The
  # C1 float-arithmetic case law: docs/architecture/integer-pixel-placement-and-sizing.md §5.
  _fillLocalRectSnappedToDevicePixels: (ctx, localRect) ->
    widgetPosition = @widget.position()
    l = Math.round (localRect.left() + widgetPosition.x) * ceilPixelRatio
    t = Math.round (localRect.top() + widgetPosition.y) * ceilPixelRatio
    w = Math.round localRect.width() * ceilPixelRatio
    h = Math.round localRect.height() * ceilPixelRatio
    ctx.fillRect l / ceilPixelRatio - widgetPosition.x, t / ceilPixelRatio - widgetPosition.y, w / ceilPixelRatio, h / ceilPixelRatio

  #: shared figures

  # The rules between my widget's panes (Widget._seamRects), each filled in the seamRule colour over
  # the part of it being repainted. A container appearance calls this inside its open scope, after
  # its own fill and before my widget's children paint, in the normal pass only (a seam is part of
  # the container's look, not of its silhouette). A seam is a GAP between children, so no child ever
  # paints over it and the order is never contested.
  _paintSeamRules: (ctx, localDamageBox) ->
    seams = @widget._seamRects()
    return if seams.length == 0
    ctx.fillStyle = WorldWdgt.theme.seamRule.toString()
    for seam in seams
      toBePainted = seam.intersect localDamageBox
      if toBePainted.isNotEmpty()
        @_fillLocalRectSnappedToDevicePixels ctx, toBePainted

  # THE PLATE over my widget's whole box: `fill` rounded at `radius` -- one radius, or one per corner
  # ([topLeft, topRight, bottomRight, bottomLeft], visual-design-system §4.7) -- and, when a `stroke`
  # is given, the 1 px border just inside it at the same radius, in the house crisp spelling (the
  # button's look, visual-design-system §4.3: a bordered rounded rectangle means "press me"). A box
  # narrower than twice a radius rounds at half its short side. Painted inside my _paintInLocalScope
  # body (widget-local logical pixels), its geometry my widget's box, never the damage box: the scope
  # has clipped to that. A handle's plate (HandleAppearance) and the layout chrome's
  # (LayoutChromeAppearance) are painted with it; a plate with no stroke is a borderless well (an empty
  # icon holder's drop placeholder, SimpleDropletAppearance; a prompt's text field,
  # StringFieldAppearance) or a flat piece (a split's divider and its tab, SplitPieceAppearance), and a
  # plate filled in shadowColor with no stroke is any of them as a shadow silhouette.
  _paintPlate: (ctx, radius, fill, stroke) ->
    w = @widget.width()
    h = @widget.height()
    r = @_plateRadius radius
    ctx.fillStyle = fill.toString()
    ctx.fillRoundRect 0, 0, w, h, r
    return unless stroke?
    ctx.lineWidth = 1
    ctx.strokeStyle = stroke.toString()
    ctx.strokeRoundRect 0.5, 0.5, w - 1, h - 1, r
    return

  # The radius THE PLATE over my widget's box is rounded at for a requested `radius`: that radius,
  # but never more than half the box's side, rounded down -- so a box narrower than twice it rounds at
  # half its short side; for radii per corner, each corner's so. _paintPlate rounds by it, and so does
  # an appearance answering the corners of its plate (StringFieldAppearance.outlineCornerRadii), so
  # the two cannot disagree.
  _plateRadius: (radius) ->
    return (@_plateRadius each for each in radius)  if Array.isArray radius
    Math.min radius, Math.floor(@widget.width() / 2), Math.floor(@widget.height() / 2)

  # THE GRIP DOTS, the house's mark for "hold here and drag": square dots gripDotSize a side on a
  # gripDotPitch, in `ink`, standing in `field` -- a widget-local rect, already kept clear of
  # whatever the dots must not touch: as many as fit on each axis, at most opts.mostColumns across
  # and opts.mostRows down (each absent: no bound), the field they make centred in `field`, none on
  # an axis too short for one (a `field` inset past its own size included). A band's strip shows them
  # over its plate (FrameStripAppearance), a split adjuster along its length and the split button
  # joining it a field across the two (SplitPieceAppearance).
  # Painted inside my _paintInLocalScope body: they are ART, so `field` comes from my widget's box,
  # never from the damage box (the scope has clipped to that). Integers throughout, and each dot
  # filled snapped to device pixels, so every dot is whole device pixels at every density.
  _paintGripDots: (ctx, field, ink, opts = {}) ->
    size = WorldWdgt.theme.gripDotSize
    columns = @_gripDotStartsAlong field.left(), field.width(), opts.mostColumns ? Infinity
    rows = @_gripDotStartsAlong field.top(), field.height(), opts.mostRows ? Infinity
    ctx.fillStyle = ink.toString()
    for x in columns
      for y in rows
        @_fillLocalRectSnappedToDevicePixels ctx, new Rectangle x, y, x + size, y + size
    return

  # Where the grip dots start along one axis of their field, which starts at `start` and runs
  # `length` (negative for a field inset past its own size): as many as fit, a pitch apart, at most
  # `mostDots`, the run they make centred; none where not even one fits.
  _gripDotStartsAlong: (start, length, mostDots) ->
    theme = WorldWdgt.theme
    size = theme.gripDotSize
    pitch = theme.gripDotPitch
    count = Math.min mostDots, Math.max 0, Math.floor((length - size) / pitch) + 1
    first = start + Math.floor (length - ((count - 1) * pitch + size)) / 2
    (first + i * pitch for i in [0...count])


  #: drawing

  # Shadow-pass wrapper for appearances whose art sets its own colours internally (icons,
  # the analog clock) — where the boxy pattern of swapping ONE fill to the shadow colour cannot
  # reach the art's colours. Renders `paintColoredArt` (the appearance's NORMAL, full-colour
  # painting; receives the scratch context, pre-translated so the art's usual absolute device
  # coordinates land in the scratch) into a scratch canvas of MY WIDGET'S BOX, blackens it in
  # place, and blits the DAMAGED part of it (w×h device px at al, at) at the shadow alpha.
  #   THE SCRATCH STARTS AT MY WIDGET'S CORNER, NEVER AT THE DAMAGE'S. Art is laid out in fractions
  # of a pixel, and where one of its edges runs through a pixel's centre the answer for that pixel
  # turns on the last bits of the sum that places the edge, so on the translation the art is drawn
  # under. A scratch that started where the damage did gave such a pixel one answer under one damage
  # rectangle and the other under the next, and the screen kept whichever repaint came last: a
  # shadow no whole repaint would paint (a world map's lost a pixel as a USA map was carried across
  # it). From my widget's corner the silhouette is one picture, whichever part of it is asked for
  # (the art itself is already clipped to the damage, so the work it adds is the blackening of the
  # box). This honours the shadow-pass PAINT contract (Widget.coffee "How the
  # shadow painting works": per-pixel coverage, chroma always black) with zero per-primitive
  # colour surgery, so future art changes stay contract-true for free. The art must paint
  # EXACTLY as its normal (non-shadow) path does, @widget.alpha included — per-pixel opacity
  # carries into the silhouette, so the blit applies ONLY the shadow's own alpha on top
  # (total = appliedShadow.alpha × widget alpha, the recursive pass's formula, not squared).
  _paintDamagedAreaAsBlackSilhouette: (aContext, al, at, w, h, appliedShadow, paintColoredArt) ->
    cornerX = @widget.left() * ceilPixelRatio
    cornerY = @widget.top() * ceilPixelRatio
    scratch = HTMLCanvasElement.createOfPhysicalDimensions new Point @widget.width() * ceilPixelRatio, @widget.height() * ceilPixelRatio
    sctx = scratch.getContext "2d"
    sctx.translate -cornerX, -cornerY
    paintColoredArt sctx
    HTMLCanvasElement.blackenIntoSilhouetteInPlace scratch, WorldWdgt.theme.shadowColor
    aContext.save()
    aContext.globalAlpha = appliedShadow.alpha
    aContext.drawImage scratch, al - cornerX, at - cornerY, w, h, al, at, w, h
    aContext.restore()

  # This method only paints this very widget
  # i.e. it doesn't descend the children
  # recursively. The recursion mechanism is done by fullPaintIntoAreaOrBlitFromBackBuffer,
  # which eventually invokes paintIntoAreaOrBlitFromBackBuffer.
  # Note that this widget might paint something on the screen even if
  # it's not a "leaf".
  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
