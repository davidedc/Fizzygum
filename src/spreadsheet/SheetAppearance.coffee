# Paints what a SimpleSpreadsheetWdgt shows of its own: the content-editing tone under its cells
# while its window is edited, and, off a window, its PAGE EDGE, a 1 px line along each of its four
# sides in the stretchablePageEdge role -- its boundary against the desk. In its window's room it
# draws no edge in either mode: it scrolls, and no line runs round a scrolling content in its window
# (the window's own lines and the room mark it; the tone marks where it ends while it is edited).
# Everything else the sheet shows is a child's (its header cells, its cells, its formula bar).
#   The edge is painted AFTER the children (paintStroke, which the sheet's
# ClippingWdgt calls once they have all painted), so a partial cell, a header's fill
# or a hosted widget reaching the sheet's edge never paints over it. The two vertical sides stop short
# of the horizontal ones, so no pixel is filled twice.

class SheetAppearance extends Appearance

  # chrome paints at the ambient alpha (see Appearance)
  alphaPolicy: "none"

  # the normal paint: the theme's content-editing tone over my whole box while my sheet's window
  # shows its extent -- it keeps room round the sheet and is edited (Widget.showsExtentInWindow) --
  # under the cells, which hold no fill of their own, so the room round the sheet shows where it
  # ends; else nothing (the children paint the sheet, and the window body shows through its empty
  # cells). No shadow: a sheet casts none of its own.
  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
    return if appliedShadow? or !@widget.showsExtentInWindow()
    @_paintInUnshadowedScope aContext, clippingRectangle, (ctx) =>
      ctx.fillStyle = WorldWdgt.theme.contentEditingFill.toString()
      ctx.fillRect 0, 0, @widget.width(), @widget.height()
      return
    return

  # Does my widget's body draw a 1 px line along its outline? While it stands off a window's room:
  # my four sides are one, painted over the children (paintStroke), so the sheet's thin scroll
  # indicators stand one pixel clear of it (ScrollIndicatorHostWdgt._indicatorEdgeInset). In its
  # window's room I draw none (Widget.standsInWindowPageGutter), and the indicators stand as every
  # unstroked host's do. Read live, as the paint reads it.
  outlineIsStroked: ->
    not @widget.standsInWindowPageGutter()

  # the after-children paint: the four sides, while I draw them (outlineIsStroked)
  paintStroke: (aContext, clippingRectangle) ->
    return unless @outlineIsStroked()
    @_paintInUnshadowedScope aContext, clippingRectangle, (ctx) =>
      w = @widget.width()
      h = @widget.height()
      ctx.fillStyle = WorldWdgt.theme.stretchablePageEdge.toString()
      ctx.fillRect 0, 0, w, 1
      ctx.fillRect 0, h - 1, w, 1
      ctx.fillRect 0, 1, 1, h - 2
      ctx.fillRect w - 1, 1, 1, h - 2
      return
    return
