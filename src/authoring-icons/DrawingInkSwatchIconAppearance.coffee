# AN INK'S SWATCH: the face of a colour band's ink cell (DrawingInkButtonWdgt) -- a square of the ink
# the cell chooses, FILLED, inside ONE LINE in the faces' own ink, so a white or a light swatch still
# shows on the light cell and on its plate. Drawn as a SIZE-AWARE icon in the toolbar's control-glyph
# style (docs/architecture/visual-design-system.md §4.6), beside the palette of "More colors…"
# (MoreColorsIconAppearance): the tool cell's 32 px mark box (its button declares its face a picture),
# and a 24 px picture on the band's overflow menu.
#   ONE LINE t: LINE grid units of the square (SizeAwareIconAppearance._controlGlyphLine, the palette
# face's line: 1 px in the 32 px mark box and the 24 px picture), the outline; the swatch's side a span
# of the square's parity (_spanOfParity), so it stands exactly in the middle of the square.
#   TWO COLOURS: the line is the icon ink (_useInk: what the cell answers as its fill, the toolbar glyph
# ink), the fill the ink the cell chooses (its drawingChoice), read as I paint.
#   Proportions are in GLYPH_GRID units of the square the icon paints in (one unit is one px in the
# 44 cell).
class DrawingInkSwatchIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  LINE: 2              # the outline, in grid units (see the header)
  SWATCH: 32           # the swatch's side, outline included, in grid units
  MIN_SIZE: 8

  #: drawing

  # the swatch: the outline as a square of ink, then the cell's ink inside it, the line's width in
  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < @MIN_SIZE
    t = @_controlGlyphLine S, @LINE / @GLYPH_GRID
    side = @_spanOfParity S, @SWATCH, S % 2, 2 * t + 2
    left = x0 + Math.floor((wDev - S) / 2) + (S - side) / 2
    top = y0 + Math.floor((hDev - S) / 2) + (S - side) / 2
    @_useInk ctx
    ctx.fillRect left, top, side, side
    ctx.fillStyle = @widget.drawingChoice.toString()
    ctx.fillRect left + t, top + t, side - 2 * t, side - 2 * t
    return
