# A PEN SIZE'S DOT: the face of a colour band's size cell (DrawingSizeButtonWdgt) -- one round dot as
# many px across as the cell's step names (its dotDiameter: 4, 8 or 16), whatever the square it is
# drawn in (a 32 px mark box, a 24 px picture on the band's overflow menu), and never wider than that
# square. The three cells' dots side by side are the steps' sizes as a person compares them.
#   IN THE CELL'S INK (_useInk: what the cell answers as its fill), which is the ink its holder holds
# now while the cell stands in a toolbar, read as I paint (DrawingSizeButtonWdgt._fillForMyState): the
# dots are the band's current-colour well, so they follow the ink with nothing copied. A copy standing
# in no toolbar (the overflow menu's picture) answers the toolbar glyph ink.
#   ALIGNED: the dot's box stands on whole device px, centred in the square (Math.floor of the spare
# px), so a dot whose diameter has the square's parity sits exactly in its middle. Drawn with the
# house's disc command (fillCircle), which each backend rasterizes its own way.
class DrawingSizeDotIconAppearance extends SizeAwareIconAppearance

  # natural/layout size (IconWdgt._resizeToWithoutSpacing aspect-fits this)
  preferredSize: new Point 100, 100

  #: drawing

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    d = Math.min wDev, hDev, @widget.dotDiameter() * ceilPixelRatio
    return if d < 1
    left = x0 + Math.floor (wDev - d) / 2
    top = y0 + Math.floor (hDev - d) / 2
    @_useInk ctx
    ctx.fillCircle left + d / 2, top + d / 2, d / 2
    return
