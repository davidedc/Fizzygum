# THE RECTANGLE: the face of the paint toolbox's rectangle tool -- the shape the tool draws, a
# landscape rectangle with square corners, in outline. Its twin, FilledRectangleIconAppearance, is the
# same rectangle filled, the face of the filled rectangle tool, and names only that (FILLED): the two
# stand one above the other in the toolbox, and the filled face is the outline's silhouette at every
# size, so the pair reads as one shape drawn two ways. Drawn as a SIZE-AWARE icon in the text
# toolbar's style (docs/architecture/visual-design-system.md §4.6), beside the paint bucket: a paint
# tool's face is a picture, drawn in its tool cell's 32 px mark box (GlassBoxBottomWdgt), and the
# toolbar's overflow menu shows it as a 24 px picture.
#   INK ONLY: a tool cell's plate follows its state (none at rest, desk hovered and active), so a paper
# interior would show as a patch on it; the outline's inside is whatever the cell shows.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine), the paint
# bucket's line: 1 px in the 32 px mark box (3 at dpr 2) and in the 24 px picture (2 at dpr 2). Each
# wall is a fillRect t thick -- the top and bottom walls the whole width, the side walls between them
# -- so the corners are square and solid and no pixel is painted twice.
#   SPANS: the width and the height are spans of S's parity (_spanOfParity), so the rectangle sits on
# the exact centre of the square both ways.
#   DETAIL BY RULE: the outline keeps a hole at least MIN_HOLE px each way (the hole is what tells the
# outline from the filled face), the height growing for it where it must; the width stays at least
# MIN_LANDSCAPE px more than the height, so the shape never turns into a square; the filled face takes
# the very same box. A square under MIN_SIZE px draws nothing.
#   Proportions are in GLYPH_GRID units of the square the icon paints in (one unit is 32 / 44 px in the
# mark box).

class RectangleIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  # the outline (false) or its silhouette (true): FilledRectangleIconAppearance names true
  FILLED: false

  LINE: 2              # the line, in grid units (see the header)
  RECT_WIDTH: 30       # the rectangle's outer width (units): 22 px in the mark box
  RECT_HEIGHT: 22      # its outer height: 16 px in the mark box
  MIN_HOLE: 2          # px: the least hole the outline keeps, each way
  MIN_LANDSCAPE: 2     # px: the least the width exceeds the height by
  MIN_SIZE: 12

  #: geometry

  # the rectangle in a glyph square of S px, relative to its top-left corner: the line t, the outer
  # width W and height H, and the top-left corner of the rectangle
  _rectangleMetrics: (S) ->
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    H = @_spanOfParity S, @RECT_HEIGHT, S % 2, 2 * t + @MIN_HOLE
    W = @_spanOfParity S, @RECT_WIDTH, S % 2, H + @MIN_LANDSCAPE
    {S, t, W, H, left: (S - W) / 2, top: (S - H) / 2}

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    m = @_rectangleMetrics S
    @_useInk ctx
    if @FILLED
      ctx.fillRect x + m.left, y + m.top, m.W, m.H
    else
      @_paintOutline ctx, x + m.left, y + m.top, m

  # the outline whose top-left corner is (left, top): the top and bottom walls the whole width, the
  # side walls between them
  _paintOutline: (ctx, left, top, m) ->
    {t, W, H} = m
    ctx.fillRect left, top, W, t
    ctx.fillRect left, top + H - t, W, t
    ctx.fillRect left, top + t, t, H - 2 * t
    ctx.fillRect left + W - t, top + t, t, H - 2 * t
