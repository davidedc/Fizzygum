# THE LINE: the line tool's face (LineIconWdgt) -- one straight line rising from the bottom left to the
# top right at 45 degrees, the line the tool draws from where a stroke starts to where it ends. Drawn as
# a SIZE-AWARE icon in the toolbar's style (docs/architecture/visual-design-system.md §4.6), beside the
# paint bucket: a paint tool's face, drawn in its tool cell's 32 px mark box, and a 24 px picture on
# its toolbar's overflow menu.
#   INK ONLY: a tool cell's plate follows its state (none at rest, desk hovered and active), so a paper
# interior would show as a patch on it.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine, 2 units: 1 px
# in the 32 px mark box and in the 24 px picture, 3 and 2 at dpr 2), the paint bucket's line. The line
# is a slanted band t px on every row and every column, as the family's slanted walls are: ONE fill,
# its two 45-degree edges half a pixel off the pixel grid's diagonals (x + y = integer + 0.5), so no
# row's centre ties an edge and every row holds exactly t px (the shortcut badge's shaft does the
# same). Its ends are level, the band's top and bottom edges. A fill, never a stroke: a 45-degree
# stroke t wide is t * sqrt(2) px across a row, which the non-anti-aliased backend rounds one way on
# some rows and the other way on the rest.
#   CENTRED: the band is SPAN units tall, a span of S's parity (_spanOfParity), so it stands on the
# square's middle exactly; it is t - 1 px wider than tall (each row one px right of the row below), so
# it is centred across exactly where t is odd, and half a px left of centre where t is even.
#   DETAIL BY RULE: a line has no detail to drop; a square under MIN_SIZE px draws nothing.
#   Proportions are in GLYPH_GRID units of the square the icon paints in.
class LineIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  LINE: 2         # the line, in grid units (see the header)
  SPAN: 30        # how far the line runs up (and across), in grid units: its rows
  MIN_SIZE: 10

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    m = @_lineMetrics S
    @_useInk ctx
    @_paintLineBand ctx, x + m.left, y + m.top, m

  # the band: n rows from `top`, the bottom row's run [left, left + t), each row above it one px further
  # right. Its left edge is x + y = left + top + n - 0.5 (the right edge t further right), so on row r,
  # whose centre is r + 0.5, the edge stands on the whole px left + (top + n - 1 - r): the run starts
  # there and holds exactly t px centres
  _paintLineBand: (ctx, left, top, m) ->
    {t, n} = m
    edge = left - 0.5
    ctx.beginPath()
    ctx.moveTo edge, top + n
    ctx.lineTo edge + t, top + n
    ctx.lineTo edge + n + t, top
    ctx.lineTo edge + n, top
    ctx.closePath()
    ctx.fill()

  #: geometry

  # the line in a glyph square of S px, relative to its top-left corner: the line t, the band's rows n
  # and columns w, and its top-left corner, centred in the square (see the header)
  _lineMetrics: (S) ->
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    n = @_spanOfParity S, @SPAN, S % 2, 2
    w = n + t - 1
    {t, n, w, left: Math.floor((S - w) / 2), top: (S - n) / 2}
