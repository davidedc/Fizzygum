# The look of the GRIP that lifts an item of a document being edited (ItemGripWdgt): the strip's
# column, item by item. Two parts, each where my widget says it stands (ItemGripWdgt.standBeside):
#   the BAR   a flat fill as tall as the item, the strip's cell wide, standing a seam's width from it:
#             itemGripFill at rest -- the tone of the text blocks, so a text's bar and its block read as
#             one block with a seam of the page between them -- itemGripHoverFill while the pointer
#             rests on my widget, itemGripPressFill while a press on it stands. Its outer corners are
#             rounded at the item's own rounding (documentItemCornerRadius); the corners facing a block
#             it joins are square, as that block's facing corners are (DocumentViewportWdgt.
#             itemShapeOfTextOnPlane), and a bar standing alone, beside an item that is no block (a
#             clock, a picture), is rounded at all four.
#   the MARK  the house's grip dots (Appearance._paintGripDots) in itemGripMark, the same in every
#             state: the band strip's own mark, kept barGripMarkInset in from a barIconSize cell
#             centred on the mark's middle, so a grip's dots and a strip's are one size and one count --
#             and never off the bar: beside an item shorter than the mark, the rows that fit in it.
# My widget's box holds the bar and that cell both, so where an item is shorter than a cell the box
# reaches past the bar's ends, unpainted: the target stays the minimum (the 44 rule) whatever the
# item's height. Every value is my widget's state or a Theme role or metric, read as I paint.
#   My SHAPE is my widget's whole box (the base answer): a press anywhere in it lifts the item. My
# SILHOUETTE is the bar, on any shadow pass: it is opaque, so its black version is the complete
# silhouette, and the dots inside it add none.
class ItemGripAppearance extends Appearance

  #: drawing

  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->

    @_paintInLocalScope aContext, clippingRectangle, appliedShadow, (ctx) =>
      theme = WorldWdgt.theme
      bar = @widget.barInMe
      return unless bar?

      ctx.fillStyle = (if appliedShadow? then theme.shadowColor else @_fillForMyWidgetsState()).toString()
      ctx.fillRoundRect bar.left(), bar.top(), bar.width(), bar.height(), @_barCornerRadii bar
      return if appliedShadow?

      cell = theme.barIconSize
      cellTop = @widget.markMiddleInMe - Math.floor cell / 2
      field = new Rectangle(bar.left(), cellTop, bar.left() + cell, cellTop + cell).insetBy theme.barGripMarkInset
      @_paintGripDots ctx, (field.intersect bar), theme.itemGripMark

    return undefined

  # the bar's tone for the pointer state my widget shows now: pressed, else hovered, else at rest
  _fillForMyWidgetsState: ->
    theme = WorldWdgt.theme
    if @widget._showsPress()
      theme.itemGripPressFill
    else if @widget._showsHover()
      theme.itemGripHoverFill
    else
      theme.itemGripFill

  # the bar's corners, in CSS border-radius order (topLeft, topRight, bottomRight, bottomLeft): the
  # item's rounding, never more than half the bar's short side, on the outer corners, and square on
  # the two that face a block the bar joins
  _barCornerRadii: (bar) ->
    r = Math.min WorldWdgt.theme.documentItemCornerRadius, Math.floor(bar.width() / 2), Math.floor(bar.height() / 2)
    if @widget.joinsItem then [r, 0, 0, r] else [r, r, r, r]
