# The look of the GRIP that lifts an item of a document being edited (ItemGripWdgt): six square
# dots, two columns of three, centred in its square -- the mark a block editor puts beside the block a
# drag of it moves. SIZE-AWARE: the dots are whole device pixels at every size, each one
# side (never under 2) and each placed by rounding its own centre, so the two columns and the three
# rows stay evenly spaced and the mark stays sharp on the non-AA backend. The square is the grip's
# whole box (a 44 px target, the 44 rule) and the mark stands in its middle, about a quarter of its
# width and half its height. Ink only, no halo, painted in the ink its widget's pointer state calls
# for (ItemGripWdgt._gripInk).
class ItemGripIconAppearance extends SizeAwareIconAppearance

  COLUMNS: [0.40, 0.60]          # each column's centre, as a fraction of the square's side
  ROWS: [0.30, 0.50, 0.70]       # each row's centre
  DOT: 0.08                      # a dot's side

  #: colour roles

  _iconColorString: ->
    (@ownColorInsteadOfWidgetColor ? @widget._gripInk?() ? @widget.color).toString()

  #: drawing

  # each dot's top-left and its side, for an S x S device-px square, relative to its top-left corner
  _dots: (S) ->
    d = Math.max 2, Math.round S * @DOT
    for cy in @ROWS
      for cx in @COLUMNS
        [(Math.round S * cx - d / 2), (Math.round S * cy - d / 2), d]

  _paintSizeAware: (ctx, x0, y0, wDev, hDev) ->
    S = Math.min wDev, hDev
    return if S < 8
    x = x0 + Math.floor (wDev - S) / 2
    y = y0 + Math.floor (hDev - S) / 2
    @_useInk ctx
    for row in @_dots S
      for [dx, dy, d] in row
        ctx.fillRect x + dx, y + dy, d, d
    return
