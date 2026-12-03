# MORE COLORS: the face of the colour band's last cell, the button that opens the colour picker for a
# colour none of the band's swatches holds -- an artist's PALETTE: a round board, the thumb's NOTCH
# cut into its lower right, and four paint DOTS in an arc over its upper half. The palette is the
# sign for colours to choose from; standing after the band's swatches, it reads as more of them.
# Drawn as a SIZE-AWARE icon in the toolbar's control-glyph style (docs/architecture/
# visual-design-system.md §4.6), beside the paint bucket: the tool cell's 32 px mark box (its button
# declares its face a picture), and a 24 px picture on the band's overflow menu.
#   INK ONLY: a tool cell's plate follows its state (none at rest, desk hovered and active), so a
# paper interior would show as a patch on it; and the dots are ink, because an icon's colours are its
# ink and its paper -- the band's palette is content, which its swatches show.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine, 2 units:
# 1 px in the 32 px mark box and the 24 px picture, 3 and 2 at dpr 2). The OUTLINE is four pieces
# of rings t thick, each a mid-radius strokeCircle (the house ring spelling) clipped to its own
# wedge: the board's circle round its top, a CORNER, the notch's circle (the board's edge runs along
# its outside), the other corner. A corner's circle touches the board's and the notch's, so each
# pair of pieces that meet ends on one shared line through both centres, and the line is t thick
# all round.
#   ALIGNED: the board and the notch are spans of S's parity, the notch's centre a whole px from the
# board's both ways, so the two circles' edges lie on pixel edges; the notch sits on the board's
# diagonal, so the outline is its own mirror image across it. The dots are placed for the left half
# and mirrored, so they mirror exactly about the board's vertical axis.
#   DETAIL BY RULE: a corner's radius is never under t (its inner edge is then the point where the two
# circles' inner edges meet); a dot is a fillCircle from MIN_ROUND_DOT px across and a square below
# that; the dots' arc draws in where a dot would come within a px of the board's line. The dots go
# together or not at all: all of them where every one keeps a px clear of the board's line, of the
# notch's and of the next dot (from 19 px at these proportions), else the board alone; under
# MIN_SIZE px nothing.
#   Proportions are in GLYPH_GRID units of the square the icon paints in (one unit is one px in the
# 44 cell).
class MoreColorsIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  LINE: 2              # the line, in grid units (see the header)
  BOARD: 35            # the board's outer diameter
  NOTCH: 12            # the notch circle's diameter: the board's edge runs along its outside
  NOTCH_OFFSET: 13     # the notch circle's centre, right of and below the board's centre (each way)
  CORNER: 2.5          # the outer radius of the two corners where the notch meets the board (at least t)
  DOTS: 4              # the dots, in mirrored pairs
  DOT: 5               # a dot's diameter
  DOT_ORBIT: 9         # the dots' centres' distance from the board's centre
  DOT_SPREAD: 180      # degrees from the first dot's centre to the last's, about the board's top
  MIN_ROUND_DOT: 4     # px: a smaller dot is a square
  MIN_SIZE: 12

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    m = @_moreColorsMetrics S
    @_useInk ctx
    @_paintOutline ctx, x, y, m
    @_paintDots ctx, x, y, m
    return

  #: geometry

  # the palette in a glyph square of S px, relative to its top-left corner: the line t, the board's
  # centre c (both ways) and outer radius R, the notch's centre (c + a both ways) and its radius r
  # (the board's edge along the notch), the corners' outer radius k, and the dots: their side d and
  # each one's top-left corner
  _moreColorsMetrics: (S) ->
    px = (units) => S * units / @GLYPH_GRID
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    m =
      S: S
      t: t
      c: S / 2
      R: (@_spanOfParity S, @BOARD, S % 2, 4 * t + 2) / 2
      r: (@_spanOfParity S, @NOTCH, S % 2, 2) / 2
      a: Math.round px @NOTCH_OFFSET
      d: Math.max 2, Math.round px @DOT
    m.k = Math.max t, Math.round px @CORNER
    m.dots = @_dotsThatFit m
    m

  #: drawing

  # THE OUTLINE in four pieces, each a piece of a ring t thick: the board's circle round its top, the
  # upper corner, the notch's circle, the lower corner. A corner is tangent to the board's circle and
  # to the notch's, so two pieces that meet share the line from each one's centre through where they
  # touch: each piece ends on that line (see _ringPiece).
  _paintOutline: (ctx, x, y, m) ->
    {c, R, r, a, t, k} = m
    cx = x + c
    cy = y + c
    [upper, lower] = @_cornerCentres a, R - k, r + k
    angleOf = (dx, dy) -> Math.atan2 dy, dx
    # each piece's two ends, as angles about its own centre, clockwise on screen
    boardFrom = angleOf lower[0], lower[1]
    boardTo = angleOf upper[0], upper[1]
    notchFrom = angleOf lower[0] - a, lower[1] - a
    notchTo = angleOf upper[0] - a, upper[1] - a
    @_ringPiece ctx, cx, cy, R - t / 2, t, boardFrom, boardTo
    @_ringPiece ctx, cx + upper[0], cy + upper[1], k - t / 2, t, boardTo, notchTo + Math.PI
    @_ringPiece ctx, cx + a, cy + a, r + t / 2, t, notchFrom, notchTo
    @_ringPiece ctx, cx + lower[0], cy + lower[1], k - t / 2, t, notchFrom + Math.PI, boardFrom

  # A PIECE OF A RING: the ring t thick round (cx, cy) whose middle has radius `mid` (a strokeCircle,
  # the house ring spelling), clipped to the wedge from angle `from` clockwise to `to` -- reaching a
  # half px further at each end, so two pieces that meet overlap there rather than leave a pixel whose
  # centre lies on the shared line to neither
  _ringPiece: (ctx, cx, cy, mid, t, from, to) ->
    to = @_angleAfter from, to
    over = 0.5 / Math.max mid, 0.5
    from -= over
    to += over
    reach = (mid + t + 2) / Math.cos(Math.PI / 16)
    steps = Math.max 2, Math.ceil((to - from) / (Math.PI / 8))
    ctx.save()
    ctx.beginPath()
    ctx.moveTo cx, cy
    for i in [0..steps]
      angle = from + (to - from) * i / steps
      ctx.lineTo cx + reach * Math.cos(angle), cy + reach * Math.sin(angle)
    ctx.closePath()
    ctx.clip()
    ctx.lineWidth = t
    ctx.strokeCircle cx, cy, mid
    ctx.restore()

  #: geometry

  # `to` moved by whole turns to the first angle after `from` (clockwise on screen)
  _angleAfter: (from, to) ->
    to += 2 * Math.PI while to <= from
    to -= 2 * Math.PI while to - from > 2 * Math.PI
    to

  # THE TWO CORNERS' CENTRES, relative to the board's centre, [upper, lower]: the points `inBoard`
  # from the board's centre and `outOfNotch` from the notch's (a right of it and a below), the upper
  # one right of the board's diagonal and the lower one its mirror image across it
  _cornerCentres: (a, inBoard, outOfNotch) ->
    apart = a * Math.SQRT2
    along = (inBoard * inBoard - outOfNotch * outOfNotch + apart * apart) / (2 * apart)
    across = Math.sqrt Math.max 0, inBoard * inBoard - along * along
    u = along / Math.SQRT2
    v = across / Math.SQRT2
    [[u + v, u - v], [u - v, u + v]]

  # the dots' top-left corners, or none (see the header)
  _dotsThatFit: (m) ->
    dots = @_dotsInPairs m
    if @_dotsKeepClear m, dots then dots else []

  # the DOTS dots spread evenly over DOT_SPREAD degrees about the board's top, on the dots' orbit:
  # the left one of each pair placed on the pixel grid, the right one its mirror
  _dotsInPairs: (m) ->
    {S, c, d} = m
    orbit = @_dotOrbit m
    first = (270 - @DOT_SPREAD / 2) * Math.PI / 180
    step = @DOT_SPREAD / (@DOTS - 1) * Math.PI / 180
    dots = []
    for i in [0...Math.floor @DOTS / 2]
      angle = first + i * step
      left = Math.round c + orbit * Math.cos(angle) - d / 2
      top = Math.round c + orbit * Math.sin(angle) - d / 2
      dots.push [left, top]
      dots.push [S - left - d, top]
    dots

  # THE DOTS' ORBIT in px: DOT_ORBIT, drawn in where a dot would come within a px of the board's line
  # however its place rounds -- a dot's reach from its centre (half its side, or half its diagonal
  # for a square) and the half px a rounded place can move it each way
  _dotOrbit: (m) ->
    {S, R, t, d} = m
    reach = if d >= @MIN_ROUND_DOT then d / 2 else d / 2 * Math.SQRT2
    Math.min S * @DOT_ORBIT / @GLYPH_GRID, R - t - 1 - reach - Math.SQRT1_2

  # whether every dot keeps a px clear of the board's line (inside it), of the notch's line (outside
  # it) and of every other dot: a round dot taken as its disc, a square one as its box
  _dotsKeepClear: (m, dots) ->
    {c, R, r, a, t, d} = m
    for [left, top], i in dots
      return false if (@_dotFarthestFrom m, left, top, c, c) > R - t - 1
      return false if (@_dotNearestTo m, left, top, c + a, c + a) < r + t + 1
      for [otherLeft, otherTop], j in dots when j > i
        apart = Math.max Math.abs(otherLeft - left), Math.abs(otherTop - top)
        return false if apart < d + 1
    true

  # how far the dot whose box's top-left corner is (left, top) reaches from the point (px, py) at
  # its farthest, and how near it comes at its nearest
  _dotFarthestFrom: (m, left, top, px, py) ->
    {d} = m
    if d >= @MIN_ROUND_DOT
      return (@_distance left + d / 2 - px, top + d / 2 - py) + d / 2
    dx = Math.max Math.abs(left - px), Math.abs(left + d - px)
    dy = Math.max Math.abs(top - py), Math.abs(top + d - py)
    @_distance dx, dy

  _dotNearestTo: (m, left, top, px, py) ->
    {d} = m
    if d >= @MIN_ROUND_DOT
      return (@_distance left + d / 2 - px, top + d / 2 - py) - d / 2
    @_distance px - Math.max(left, Math.min(px, left + d)), py - Math.max(top, Math.min(py, top + d))

  # Math.sqrt is exact on every engine, so a size's dots are the same everywhere
  _distance: (dx, dy) ->
    Math.sqrt dx * dx + dy * dy

  #: drawing

  # the dots: round from MIN_ROUND_DOT px across, else squares, an extra-small feature no circle
  # command expresses
  _paintDots: (ctx, x, y, m) ->
    {d} = m
    for [left, top] in m.dots
      if d >= @MIN_ROUND_DOT
        ctx.fillCircle x + left + d / 2, y + top + d / 2, d / 2
      else
        ctx.fillRect x + left, y + top, d, d
    return
