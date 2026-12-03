# THE UNDO ARROW: a U-turn -- a line running right from an open head that points LEFT, turning down
# and back round a half-circle HOOK, and running back left under itself as the TAIL: the way back to
# where the last step started. Drawn as a SIZE-AWARE icon in the text toolbar's style
# (docs/architecture/visual-design-system.md §4.6), the face of the undo tool; its mirror, the head
# pointing RIGHT (POINTS), is the redo arrow (RedoIconAppearance), so the two halves of the pair are
# the same drawing at every size, pixel for pixel mirrored. A property tool's face is a glyph for the
# whole 44 x 44 tool cell; the toolbar's overflow menu shows it as a 24 px picture.
#   INK ONLY: a tool cell's plate follows its state (none at rest, desk hovered and active), so a paper
# interior would show as a patch on it.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine, 2 units:
# 2 px in the 44 cell, 4 at dpr 2, 1 in the 24 px picture), every part a fill and all of them ONE
# path and one fill (no stroke, so no round cap meets another anywhere):
#   - the U: the top line, the hook and the tail as ONE outline -- an outer half circle HOOK units in
#     radius about the hook's centre column, an inner one t less, joined by the two lines -- so the
#     lines run into the hook with no join of their own. The hook's centre stands on a whole px and its
#     radius is whole, so every straight edge of the U lies on a pixel edge and the top and the bottom
#     of the hook are each exactly t rows, the rows of the lines they carry on.
#   - the HEAD: an open chevron, two 45-degree arms whose ROW RUN n is the odd integer nearest
#     t * sqrt(2) (so an arm reads as heavy as a line t thick), meeting in a point at the tip and cut
#     flat where each arm's centre line has run ARM along each axis -- the open head of the bar's
#     double arrow (DoubleArrowIconAppearance), pointing left. Its vertex stands on the lattice that
#     keeps every slanted edge half a px off the pixel centres (along each one, x + y or x - y is a
#     whole number and a half), so no row ties, the arms mirror about the line's axis, and the redo
#     arrow is the exact mirror. The top line starts a px inside the head's ink on its outermost row, so it never
#     shows past the head's slanted edge.
#   SHARED LINE: the head stands on the top line's axis, so through the tip runs one line.
#   DETAIL BY RULE: the hook's hole keeps 2 px (its radius at least t + 1); the head's lower arm stays
# a px clear above the tail, its run shortening where the U is too short for it (never under a px);
# nothing is dropped, because each part carries the meaning (a line with no hook is a plain arrow); a
# square under MIN_SIZE px draws nothing.
#   The arrow -- the head's tip to the hook's outer edge, the head's top to the tail's bottom -- is
# centred in the square by whole px, and the redo arrow mirrors that placement. Proportions are in
# GLYPH_GRID units of the square the icon paints in (one unit is one px in the 44 cell).

class UndoIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  # the way the head points: "left" the undo arrow, "right" its mirror (RedoIconAppearance names it)
  POINTS: "left"

  LINE: 2         # the line, in grid units (see the header)
  REACH: 14       # the top line's run, from the head's tip to the hook's centre column
  HOOK: 7         # the hook's outer radius: the U stands twice as tall
  ARM: 6          # each arm of the head: how far its centre line runs along each axis
  TAIL: 8         # the tail's run, from the hook's centre column back towards the head
  MIN_SIZE: 12

  #: geometry

  # the arrow in a glyph square of S px, in a frame whose x origin is the hook's centre column and
  # whose y origin is the top line's top row: the line t, the head's row run n, the hook's outer
  # radius R (the U is 2R tall), the top line's left end x0, the tail's left end -tail, the head's
  # vertex vx on the line's axis cy and its arms' run hh (a whole px where cy is a pixel edge, half a
  # px more where it is a pixel centre, so the arms' cuts fall on pixel edges), and the shift (ox, oy)
  # that places the frame's origin in the square
  _uTurnArrowMetrics: (S) ->
    px = (units) => Math.round S * units / @GLYPH_GRID
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    n = Math.max 1, 2 * Math.round((t * Math.SQRT2 - 1) / 2) + 1
    R = Math.max t + 1, px @HOOK
    reach = px @REACH
    tail = px @TAIL
    cy = t / 2
    # the tip's column is -reach: on its axis rows the head inks from its outer edges' meeting point
    # (vx - n/2) when t is odd, from half a px right of it when t is even
    vx = -reach + (if t % 2 is 1 then n / 2 else (n - 1) / 2)
    half = (t % 2) / 2
    # the lower arm's cut (cy + hh) stays a px clear above the tail's top row (2R - t)
    hh = Math.max 1 + half, Math.min(Math.max(1, px @ARM) + half, 2 * R - t - 1 - cy)
    # the first column the head inks on the top line's outermost row, plus one
    x0 = vx - n / 2 + cy - 0.5 + 1
    top = cy - hh
    width = reach + R
    height = 2 * R - top
    ox = Math.round((S - width) / 2) + reach
    oy = Math.floor((S - height) / 2) - top
    {S, t, n, R, reach, tail, cy, vx, hh, x0, ox, oy}

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    m = @_uTurnArrowMetrics S
    @_useInk ctx
    ctx.beginPath()
    @_addUSubpath ctx, x, y, m
    @_addPolygonSubpath ctx, x, y, @_placed(m, @_headPoints m)
    ctx.closePath()
    ctx.fill()

  #: geometry

  # a column of the arrow's frame as a column of the square: the undo arrow's as it is, the redo
  # arrow's mirrored about the square's centre (a whole px stays whole, a half stays a half)
  _columnInSquare: (m, fx) ->
    if @POINTS is "left" then m.ox + fx else m.S - (m.ox + fx)

  # points of the arrow's frame, as points of the square
  _placed: (m, points) ->
    ([(@_columnInSquare m, fx), m.oy + fy] for [fx, fy] in points)

  #: path building

  # the U, as one more subpath: along the top line's top edge, round the hook's outer half circle,
  # back along the tail's bottom edge, up its left end, along its top edge, back round the inner half
  # circle and along the top line's bottom edge. Clockwise for the undo arrow, as the head is; the
  # redo arrow mirrors both, so the two always turn the same way and one nonzero fill joins them.
  _addUSubpath: (ctx, x, y, m) ->
    {t, R, tail, x0} = m
    X = (fx) => x + @_columnInSquare m, fx
    Y = (fy) -> y + m.oy + fy
    # a half circle about the hook's centre, from angle a0 to a1, mirrored with the arrow
    arc = (r, a0, a1, anticlockwise) =>
      if @POINTS is "left"
        ctx.arc X(0), Y(R), r, a0, a1, anticlockwise
      else
        ctx.arc X(0), Y(R), r, Math.PI - a0, Math.PI - a1, !anticlockwise
    ctx.moveTo X(x0), Y(0)
    ctx.lineTo X(0), Y(0)
    arc R, -Math.PI / 2, Math.PI / 2, false
    ctx.lineTo X(-tail), Y(2 * R)
    ctx.lineTo X(-tail), Y(2 * R - t)
    ctx.lineTo X(0), Y(2 * R - t)
    arc R - t, Math.PI / 2, -Math.PI / 2, true
    ctx.lineTo X(x0), Y(t)
    ctx.closePath()

  #: geometry

  # the open head pointing left, as one polygon in the arrow's frame: the upper arm's outer and inner
  # edges x + y = (vx + cy) -/+ n/2, the lower arm's x - y = (vx - cy) -/+ n/2, meeting in a point at
  # the tip (vx - n/2) and a notch (vx + n/2), each arm cut flat on the pixel edge hh above or below
  # the axis
  _headPoints: (m) ->
    {vx, cy, n, hh} = m
    [
      [vx - n / 2, cy]
      [vx - n / 2 + hh, cy - hh]
      [vx + n / 2 + hh, cy - hh]
      [vx + n / 2, cy]
      [vx + n / 2 + hh, cy + hh]
      [vx - n / 2 + hh, cy + hh]
    ]
