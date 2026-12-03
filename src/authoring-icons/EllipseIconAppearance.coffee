# THE ELLIPSE: the face of the paint toolbox's ellipse tool -- one hollow ellipse, wider than tall,
# the shape the tool draws. Drawn as a SIZE-AWARE icon in the text toolbar's style
# (docs/architecture/visual-design-system.md §4.6), beside the paint bucket: the 32 px mark box of a
# 44 px tool cell (64 at dpr 2), and a 24 px picture on the toolbox's overflow menu.
# FilledEllipseIconAppearance draws the very same ellipse FILLED, so the two tools' cells read as a pair.
#   INK ONLY: a tool cell's plate follows its state (none at rest, desk hovered and active), so a paper
# interior would show as a patch on it.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine), the paint
# bucket's line. The ellipse is a FILLED ring, because a stroke along a flat ellipse bulges into
# points at its tight ends: its outline, and the same outline moved t inward along its normal, wound
# the other way, in one fill. The inner edge is that moved outline and not a smaller ellipse: an
# ellipse with both half axes t shorter runs closer than t to the outer one between its ends, and at
# t = 1 the non-AA backend breaks the ring there.
#   BOTH EDGES ARE SAMPLED BY ANGLE (_ellipseQuarter) at the same angles, one quarter computed and
# mirrored into the other three, so the ring and the filled face mirror exactly about both axes at
# every size, and every point of the outer edge has its inner twin t away. (The context's ellipse
# command would flatten the outline itself, with a segment count that is odd at some radii on the
# non-AA backend, so its left half would not mirror its right.) A sample every SAMPLE_STEP px of
# outline at most keeps the curve smooth on the AA backend.
#   SPANS: the outer ellipse's width and height are spans of S's parity (_spanOfParity), so its
# centre is the square's exact centre and its four ends lie on whole px.
#   DETAIL BY RULE: the hole keeps at least MIN_HOLE px across, and the line stays thinner than the
# outline's tightest curve (at the ends of its long axis), the line thinning where either would not hold
# (the hole is what tells this face from the filled one); a square under MIN_SIZE px draws nothing.
#   Proportions are in GLYPH_GRID units of the square the icon paints in.

class EllipseIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  # whether the ellipse is filled (FilledEllipseIconAppearance) or a ring of line t (mine)
  FILLED: false

  LINE: 2              # the line, in grid units (see the header)
  ELLIPSE_WIDTH: 30    # the outer ellipse's width (units)
  ELLIPSE_HEIGHT: 22   # its height
  SAMPLE_STEP: 1       # px of outline between two samples, at most
  MIN_HOLE: 2          # px the hole keeps across, at least
  MIN_SIZE: 12

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    m = @_ellipseMetrics S
    @_useInk ctx
    ctx.beginPath()
    @_addEllipseSubpath ctx, x + m.cx, y + m.cy, m, 0
    @_addEllipseSubpath ctx, x + m.cx, y + m.cy, m, m.t unless @FILLED
    ctx.fill()

  #: geometry

  # the ellipse in a glyph square of S px, relative to its top-left corner: its centre (cx, cy), its
  # outer half width a and half height b, the line t (see DETAIL BY RULE in the header) and the
  # samples per quarter turn q
  _ellipseMetrics: (S) ->
    W = @_spanOfParity S, @ELLIPSE_WIDTH, S % 2, 2
    H = @_spanOfParity S, @ELLIPSE_HEIGHT, S % 2, 2
    a = W / 2
    b = H / 2
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    # the outline's tightest curve, at the ends of its long axis
    tightest = Math.min(a, b) * Math.min(a, b) / Math.max(a, b)
    t = Math.max 1, Math.min t, Math.floor((H - @MIN_HOLE) / 2), Math.ceil(tightest) - 1
    # a quarter of the outline is shorter than a + b
    q = Math.max 2, Math.ceil (a + b) / @SAMPLE_STEP
    {t, a, b, q, cx: S / 2, cy: S / 2}

  # the q + 1 points of the quarter from the right end (k = 0) down to the bottom end (k = q), each
  # moved `inset` px inward along the ellipse's normal there, relative to the centre
  _ellipseQuarter: (m, inset) ->
    {a, b, q} = m
    for k in [0..q]
      # the bottom end exactly where it lies (cos of a right angle in floating point is not 0)
      [cos, sin] = if k is q then [0, 1] else [Math.cos(Math.PI / 2 * k / q), Math.sin(Math.PI / 2 * k / q)]
      # the outward normal is (b cos, a sin), of this length
      n = Math.sqrt b * b * cos * cos + a * a * sin * sin
      [a * cos - inset * b * cos / n, b * sin - inset * a * sin / n]

  #: path building

  # the outline moved `inset` px inward along its normal, as one more closed subpath centred on
  # (cx, cy): clockwise on screen for the outline itself, the other way round for an inset one, so
  # the nonzero fill of the two leaves the ring
  _addEllipseSubpath: (ctx, cx, cy, m, inset) ->
    quarter = @_ellipseQuarter m, inset
    q = m.q
    points = []
    points.push quarter[k] for k in [0..q]
    points.push [-quarter[q - k][0], quarter[q - k][1]] for k in [1..q]
    points.push [-quarter[k][0], -quarter[k][1]] for k in [1..q]
    points.push [quarter[q - k][0], -quarter[q - k][1]] for k in [1...q]
    points.reverse() if inset > 0
    for [dx, dy], i in points
      if i is 0 then ctx.moveTo cx + dx, cy + dy else ctx.lineTo cx + dx, cy + dy
    ctx.closePath()
