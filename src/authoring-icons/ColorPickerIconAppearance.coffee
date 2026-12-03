# THE EYEDROPPER: the face of the paint toolbox's colour picker (ColorPickerIconWdgt) -- a pipette lying
# along the square's rising diagonal, its rubber BULB at the top right, a COLLAR across it where the
# bulb meets the glass, and the glass BARREL running down to its TIP at the bottom left. Drawn as a
# SIZE-AWARE icon in the text toolbar's style (docs/architecture/visual-design-system.md §4.6), beside
# the paint bucket: a paint tool cell's 32 px mark box, and a 24 px picture on the toolbox's overflow
# menu.
#   INK ONLY: a tool cell's plate follows its state (none at rest, desk hovered and active), so a paper
# interior would show as a patch on it. The collar and the bulb are ONE solid outline, the HEAD; the
# barrel is an ink RING (its outline and the same outline inset t, one even-odd fill), so the plate
# shows through its hollow.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine, 2 units: 1 px
# in the 32 px mark box, 3 at dpr 2; 1 in the 24 px picture, 2 at dpr 2), the barrel's walls and its
# square end alike.
#   ON THE DIAGONAL: every edge ALONG the pipette is a line x + y = a half px, and every edge ACROSS it a
# line x - y = a half px, so no edge ties a pixel centre: a band along the axis holds the same count of
# px on every row and on every column, and a wall t px across a row is t px down a column too. Widths
# are counted that way, in px across a ROW (a band w px across a row is w / sqrt 2 thick). The axis
# runs through the square's centre, and every width is odd, so each band sits on the axis exactly and
# the face is its own mirror image about it.
#   THE TIP: the barrel's end is cut square by one vertical line and one horizontal line meeting on the
# axis, so the nozzle is a right-angled corner pointing down the diagonal, its walls on whole px. The
# bulb's far end is a half circle about a centre on the axis, an arc in the head's one path.
#   SHARED LINES: the collar closes the barrel's top -- the barrel's outline and its hollow both end on
# the collar's lower edge, so the collar is the barrel's top wall -- and the bulb stands on the collar's
# upper edge, so no line is doubled.
#   DETAIL BY RULE: the barrel is hollow from the size at which its hole, at the exact size, is MIN_HOLE
# px across a row (the hole is odd, so at least 3 px: walls 1 px apart on a diagonal meet at their
# corners), and a solid band below it; the bulb is at least 2 px wider than the barrel across a row and
# the collar 2 wider than the bulb, so each step shows; a square under MIN_SIZE px draws nothing.
#   Proportions are in GLYPH_GRID units of the square the icon paints in (one unit is one px in a 44
# square): a place along the pipette is the x of the point on the axis it crosses, the axis running from
# the bottom-left corner (0, 44) to the top-right one (44, 0).

class ColorPickerIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  LINE: 2              # the line, in grid units (see the header)
  TIP_X: 5             # the tip: the corner of the barrel's square end
  COLLAR_X: 25         # where the barrel meets the collar
  BULB_END_X: 39       # the bulb's far end
  BARREL: 9            # the barrel's width, across a row
  BULB: 13             # the bulb's width, across a row
  COLLAR: 21           # the collar's width, across a row
  COLLAR_DEPTH: 4      # the collar's depth along the axis, across a row
  MIN_HOLE: 2          # px across a row the barrel's hole keeps at the exact size, or the barrel is solid
  MIN_SIZE: 12

  #: geometry

  # every measurement the eyedropper is built from, in device px, for the square of S px whose top-left
  # corner is (x, y). The pipette is laid out on two coordinates: u = x + y ACROSS the axis (the axis is
  # u = U, through the square's centre), and v = x - y ALONG it (rising toward the bulb). The widths are
  # odd spans (_spanOfParity), so each band's edges stand half a px off the axis's px; the places along
  # the axis are the nearest half px, so the edges across it never tie a px centre either. The tip's
  # corner stands on whole px, on the axis.
  _eyedropperMetrics: (x, y, S) ->
    exact = (units) => S * units / @GLYPH_GRID
    half = (z) -> Math.round(z - 0.5) + 0.5
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    U = x + y + S
    vc = x - y
    tipX = x + Math.round exact @TIP_X
    tipY = U - tipX
    hollow = exact(@BARREL - 2 * @LINE) >= @MIN_HOLE
    barrel = @_spanOfParity S, @BARREL, 1, (if hollow then 2 * t + @MIN_HOLE else 1)
    bulb = @_spanOfParity S, @BULB, 1, barrel + 2
    collar = @_spanOfParity S, @COLLAR, 1, bulb + 2
    depth = Math.max 1, Math.round exact @COLLAR_DEPTH
    collarV = vc + half 2 * exact(@COLLAR_X) - S
    # the half circle's centre: as far up the axis as leaves the bulb's far end at BULB_END_X, and never
    # below the collar's upper edge, where the bulb's straight sides start
    arcV = Math.max vc + half(2 * exact(@BULB_END_X) - S) - bulb / 2, Math.ceil collarV + depth
    # the hollow needs room between the square end's inner corner and the collar
    hollow = false if collarV <= 2 * (tipX + t) - U + barrel / 2 - t
    {S, t, U, tipX, tipY, hollow, barrel, bulb, collar, depth, collarV, arcV}

  # the point (u, v) of the pipette's coordinates (_eyedropperMetrics) in device px
  _onDiagonal: (u, v) ->
    [(u + v) / 2, (u - v) / 2]

  # the barrel's outline inset by d (0 its ink, t its hollow): the band along the axis between
  # u = U - barrel / 2 + d and U + barrel / 2 - d, cut below by the square end (the vertical line
  # x = tipX + d and the horizontal one y = tipY - d) and above by the collar's lower edge
  _barrelOutline: (m, d) ->
    lo = m.U - m.barrel / 2 + d
    hi = m.U + m.barrel / 2 - d
    left = m.tipX + d
    bottom = m.tipY - d
    [
      [left, lo - left]
      [left, bottom]
      [hi - bottom, bottom]
      @_onDiagonal hi, m.collarV
      @_onDiagonal lo, m.collarV
    ]

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    m = @_eyedropperMetrics x, y, S
    @_useInk ctx
    @_paintBarrel ctx, m
    @_paintHead ctx, m
    return

  # the barrel: a ring -- its outline and the same outline inset t, one even-odd fill -- or, where its
  # hole would not show, the solid outline
  _paintBarrel: (ctx, m) ->
    ctx.beginPath()
    @_addPolygonSubpath ctx, 0, 0, @_barrelOutline m, 0
    ctx.closePath()
    if m.hollow
      @_addPolygonSubpath ctx, 0, 0, @_barrelOutline m, m.t
      ctx.closePath()
    ctx.fill "evenodd"

  # the head, ONE outline: the half circle round the bulb's far end, the bulb's straight side down to the
  # collar's upper edge, the collar across the axis down to its lower edge (the barrel's top) and back
  # up, and the bulb's other side
  _paintHead: (ctx, m) ->
    {U, collarV, arcV} = m
    c = m.collar / 2
    b = m.bulb / 2
    top = collarV + m.depth
    [cx, cy] = @_onDiagonal U, arcV
    [sx, sy] = @_onDiagonal U + b, arcV
    ctx.beginPath()
    # from the bulb's lower-right side round its far end to its upper-left side (b / sqrt 2: the
    # distance from the axis to a side, in px)
    ctx.moveTo sx, sy
    ctx.arc cx, cy, b / Math.SQRT2, Math.PI / 4, -3 * Math.PI / 4, true
    for [u, v] in [[U - b, top], [U - c, top], [U - c, collarV], [U + c, collarV], [U + c, top], [U + b, top]]
      [px, py] = @_onDiagonal u, v
      ctx.lineTo px, py
    ctx.closePath()
    ctx.fill()
