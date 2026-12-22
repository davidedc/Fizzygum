# THE POINTER: the face of the toolbox's pointer cell (PointerButtonWdgt), the empty hand -- the mouse
# pointer's arrow as a desktop draws it: the tip at the upper left, the long side straight down from it,
# the other side at 45 degrees, and a tail leaving the back between the two barbs. Drawn as a SIZE-AWARE
# icon in the toolbar's control-glyph style (docs/architecture/visual-design-system.md §4.6), beside the
# paint tools' faces: the tool cell's 32 px mark box, and a 24 px picture on the toolbar's overflow menu.
#   INK ONLY: a tool cell's plate follows its state (none at rest, desk hovered and active), so a paper
# interior would show as a patch on it; the arrow's inside is whatever the cell shows.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine, 2 units: 1 px
# in the 32 px mark box and in the 24 px picture, 3 and 2 at dpr 2), the paint tools' line. The outline is
# ONE fill, the arrow's silhouette less the same shape with every edge moved in by t along the axis
# nearest its normal, so each wall is t px on every row or column it crosses. Fills, never strokes: a
# 45-degree stroke rounds one way on some rows and the other way on the rest on the non-anti-aliased
# backend (LineIconAppearance).
#   ON THE GRID: the long side, the back of the right barb and the tail's end are whole px. The two
# 45-degree edges run half a pixel off the pixel diagonals. The tail's sides go one px across every two
# rows, from a multiple of half a px, so they cross each row's centre line a quarter px from any pixel's
# centre. No pixel centre ties an edge anywhere.
#   SHAPE: the two barbs reach as far from the tip as each other (the long side is the 45-degree side's
# length), and the tail stands where the same length of back shows on either side of it.
#   CENTRED: the width and the height are spans of S's parity (_spanOfParity), so the arrow's box stands
# on the square's middle exactly, both ways.
#   DETAIL BY RULE: the outline, its tail's hole MIN_TAIL_HOLE px at least, stands while the right barb
# reaches MIN_BARB px past that tail; in a smaller square the arrow is its silhouette, filled, with a
# tail TAIL_HOLE units thick (at least 2 px). A square under MIN_SIZE px draws nothing.
#   Proportions are in GLYPH_GRID units of the square the icon paints in.
class PointerIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  LINE: 2             # the line, in grid units (see the header)
  WIDTH: 19           # from the long side to the right barb's point: 14 px in the mark box
  HEIGHT: 33          # from the tip to the tail's end: 24 px in the mark box
  TAIL_HOLE: 3        # the tail's inside, across a row
  MIN_TAIL_HOLE: 2    # px: the least the outline's tail keeps inside
  MIN_BARB: 3         # px: the least the right barb reaches past the outline's tail
  MIN_SIZE: 12

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    m = @_pointerMetrics S
    @_useInk ctx
    ctx.beginPath()
    @_addPolygonSubpath ctx, x + m.left, y + m.top, @_arrowInsetBy m, 0
    ctx.closePath()
    if m.outlined
      # the inside, wound the other way, so the one fill leaves it open
      @_addPolygonSubpath ctx, x + m.left, y + m.top, (@_arrowInsetBy m, m.t).reverse()
      ctx.closePath()
    ctx.fill()

  #: geometry

  # the arrow in a glyph square of S px: the line t, its width w and height h, the length `side` of its
  # long side, its top-left corner (left, top), and its tail: `tail` px across a row, its left side the
  # line x = y / 2 + tailX from the arrow's corner. Outlined where the outline's own tail leaves the
  # barbs clear, else filled, on a thinner tail (see the header)
  _pointerMetrics: (S) ->
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    w = @_spanOfParity S, @WIDTH, S % 2, 2
    h = @_spanOfParity S, @HEIGHT, S % 2, 2
    m = {t, w, h, side: Math.round(w * Math.SQRT2), left: (S - w) / 2, top: (S - h) / 2}
    hole = Math.max @MIN_TAIL_HOLE, Math.round S * @TAIL_HOLE / @GLYPH_GRID
    @_seatTail m, 2 * t + hole
    m.outlined = (@_barbPastTail m) >= @MIN_BARB
    @_seatTail m, hole  unless m.outlined
    m

  # the tail, `tail` px across a row, seated in `m` where as much of the back shows left of it, along the
  # left barb's 45-degree back, as right of it, along the right barb's level one: the two lengths are
  # (side + 0.5 + 2 * tailX) / 3 * sqrt(2) and w / 2 - tailX - tail, equal at the tailX below, taken to
  # the nearest half px
  _seatTail: (m, tail) ->
    m.tail = tail
    level = m.w / 2 - tail - (m.side + 0.5) * Math.SQRT2 / 3
    m.tailX = Math.round(2 * level / (1 + 2 * Math.SQRT2 / 3)) / 2
    return

  # how far the right barb reaches past the tail along the arrow's level back, in px
  _barbPastTail: (m) ->
    m.w - (m.w / 2 + m.tailX + m.tail)

  # THE ARROW'S CORNERS, every edge moved in by d (0: the silhouette; t: the outline's inside), clockwise
  # from the tip: each corner is where its two edges, so moved, cross
  _arrowInsetBy: (m, d) ->
    {w, h, side, tail, tailX} = m
    back = w - d                      # the right barb's level back: y
    end = h - d                       # the tail's level end: y
    tailLeft = (y) -> y / 2 + tailX + d
    tailRight = (y) -> y / 2 + tailX + tail - d
    # the left barb's back is x + y = side + 0.5 - d; the tail's left side leaves it at this y
    notch = (side + 0.5 - 2 * d - tailX) / 1.5
    [
      [d, 2 * d - 0.5]                # the tip: the 45-degree side is x = y + 0.5 - d
      [back + 0.5 - d, back]
      [(tailRight back), back]
      [(tailRight end), end]
      [(tailLeft end), end]
      [(tailLeft notch), notch]
      [d, side + 0.5 - 2 * d]
    ]
