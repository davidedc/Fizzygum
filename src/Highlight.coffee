# A HIGHLIGHT marks, for as long as a gesture lasts, a THING or a PLACE, and what it marks decides which of its
# two forms it takes:
#   - a RING marks a thing that is there to see and plays a part in the gesture: the receiver a release
#     reaches, a receiver that declines it, the window a grip resizes.
#   - a WASH marks a PLACE where nothing stands yet: where a release would put what the hand carries -- the
#     band a dock would make (FrameWdgt.bandBoxIfDocked). A ring there would read as a strip of what lies
#     under it, selected.
#   One thing is washed, and why: the widget a hovered menu row NAMES (a hierarchy menu's, a chooser's).
# The widget a person right-clicks is usually the selected one, already wearing the selection ring, so a
# ring there would double that ring, or stand beside it as a second ring nobody could tell from it.
#   A producer names WHAT it marks, through one of my style factories below, and never a form or a colour:
# the form is decided here, once. It declares a target -> style into world.widgetsToBeHighlighted (the
# hand's drag: ActivePointerWdgt._declareDragEmbedEphemerals; a window's grip: FrameGripWdgt; a menu row
# standing for a widget: Widget.turnOnHighlight), or, for the band a dock would make, a place no widget
# stands in yet, a box in its host's plane (world.dragEmbedDockBandDeclared).
#   A highlight is NO WIDGET. Once a cycle the world derives from those declarations one RECORD per
# highlight -- a value {style, box, radii}, its box in the plane of the widget that paints it -- and files it
# under its PAINTER, the outermost widget sharing its target's plane (WorldWdgt._deriveHighlightRecords).
# The painter paints its records over its whole subtree, as its last paint step, after its selection
# overlay (Widget._paintMyHighlights): so a highlight shows its target's whole area over everything in its
# own window, as a browser's inspector does, lies under every window and menu in front of that window,
# and turns, scales and clips with the window it lies in. The desktop itself, the one target that is no
# window's (a chooser's "Desktop" row), is its own painter and washes itself under every window and menu
# (WorldWdgt.paintIntoAreaOrBlitFromBackBuffer).
#   I am the class of the styles and of the two painters: the RING (paintRing), which the editor-focus
# selection outline (paintSelectionRing, its one scope) and a selected desktop icon's tile border paint with too,
# and the WASH (paintWash). I skin no widget, so I am no Appearance.
class Highlight

  # --- the styles: a plain record, built only by these factories, each named by what it marks -------------
  #   {form:"fill",    color}          — a wash over the box, in a colour translucent by its own alpha,
  #                                      painted at full alpha
  #   {form:"outline", color, alpha}   — a ring inside the box

  # THINGS, ringed, at one width so a target that changes state does not jump (drag-embed spec §11): a
  # receptive drop candidate in the accent -- the receiver the release reaches --, a view-mode target that
  # declines the drop in the neutral line colour. A ring, not a wash: a wash over a whole receiver is far
  # too loud for a drag affordance.
  @candidateOutlineStyle: -> {form: "outline", color: WorldWdgt.theme.dropCandidateOutline, alpha: 1}
  @reluctantOutlineStyle: -> {form: "outline", color: WorldWdgt.theme.dropReluctantOutline, alpha: 1}
  # the window a frame's grip would resize (FrameGripWdgt), at that same width
  @resizeTargetOutlineStyle: -> {form: "outline", color: WorldWdgt.theme.resizeTargetOutline, alpha: 1}

  # A PLACE where nothing stands yet, washed: where a release would put what the hand carries (the band a
  # dock would make).
  @landingAreaStyle: -> {form: "fill", color: WorldWdgt.theme.dropLandingWash}

  # The widget a hovered menu row names, washed: the one thing that is (see my header).
  @namedByARowStyle: -> {form: "fill", color: WorldWdgt.theme.hoverHighlightWash}

  # Do two lists of records paint the same? The same records in the same order: form, colour, alpha, box
  # and radii, each compared by value (WorldWdgt._deriveHighlightRecords tells a painter only when its list
  # does not). `others` undefined (the painter painted none): no.
  @recordsPaintTheSame: (records, others) ->
    return false unless others? and others.length is records.length
    records.every (record, i) ->
      other = others[i]
      record.style.form is other.style.form and record.style.color.equals(other.style.color) and
        record.style.alpha is other.style.alpha and record.box.equals(other.box) and
        record.radii.every (radius, corner) -> radius is other.radii[corner]

  # ONE RECORD (WorldWdgt._deriveHighlightRecords), painted inside an open scope whose matrix is in logical
  # pixels with its origin at the top-left of the record's box (Widget._paintMyHighlights opens it): a ring
  # dropOutlineWidth thick, its stroke half on, since the things a ring marks -- windows, cards, menus --
  # draw their own 1 px border along their outline; or a wash over the box. Either follows the corners the
  # record names.
  @paintRecord: (ctx, record) ->
    box = record.box
    if record.style.form is "outline"
      Highlight.paintRing ctx, box.width(), box.height(), WorldWdgt.theme.dropOutlineWidth, record.radii,
        record.style.color, true
    else
      Highlight.paintWash ctx, box.width(), box.height(), record.radii, record.style.color
    return

  # THE RING, painted inside an open scope whose matrix is in logical pixels with its origin at the top-left
  # of the w x h box the ring lies in: `ringWidth` thick, wholly inside the box, in `ringColor`, its outer
  # corners rounded at `radii` (per corner, [topLeft, topRight, bottomRight, bottomLeft]: the corners of
  # what it outlines, Widget.cornerRadiiFollowingMyOutline) and its inner ones concentric with them.
  #   It is a FILL, not a stroke: the region between the box rounded at those radii and the same box inset
  # by the ring's width, each corner rounded at its radius less the width (the concentric inner edge -- the
  # border idiom the size-aware icons use), filled even-odd. Its outer edge therefore lands on exactly the
  # pixels a rounded fill of the box covers, which is how the outlined body is filled
  # (BoxyAppearance.fillOutline). When `outlinesAStroke` (the outlined body draws a 1 px border along its
  # outline: BoxyAppearance.strokeOutline's spelling), the crisp 1 px stroke of the outer edge goes over
  # it: on SWCanvas a stroked corner covers a pixel or two its fill leaves out, and without it the body's
  # border would show outside the ring there. A 2 px stroke inset 1 px (a stroke centred on the ring)
  # follows the corners less closely: it leaves the body's own border and fill showing outside it at every
  # rounded corner, at dpr 1 and 2 alike. Over a body with no border that stroke would land, at dpr 1, on a
  # few pixels at each rounded corner the body leaves to whatever is behind it, so it is left out there.
  #   Asked of the CLASS: it needs only the box. A highlight's ring (paintRecord), the editor-focus selection
  # outline (paintSelectionRing below) and a selected desktop icon's tile border (DesktopIconAppearance): each
  # with its own role and width, one ring.
  @paintRing: (ctx, w, h, ringWidth, radii, ringColor, outlinesAStroke) ->
    outerRadii = Highlight.ringEdgeRadii radii, 0
    ctx.fillStyle = ringColor.toString()
    ctx.beginPath()
    ctx.roundRect 0, 0, w, h, outerRadii
    # a box too small to hold the ring's inside is all ring
    if w > 2 * ringWidth and h > 2 * ringWidth
      ctx.roundRect ringWidth, ringWidth, w - 2 * ringWidth, h - 2 * ringWidth, Highlight.ringEdgeRadii radii, ringWidth
    ctx.fill "evenodd"
    return unless outlinesAStroke
    ctx.strokeStyle = ringColor.toString()
    ctx.lineWidth = 1
    ctx.strokeRoundRect 0.5, 0.5, w - 1, h - 1, outerRadii
    return

  # THE EDITOR-FOCUS SELECTION OUTLINE (visual-design-system §4.8: the accent says "selected"), in the one scope
  # every painter of it opens: the selected widget over itself (Widget._drawSelectionOverlay), or the host the
  # world names for its ring (WorldWdgt.editorSelectionRingHost) round it -- a window round its page in its
  # gutter (FrameWdgt._paintPageSelectionRing), a viewport round its plane (ViewportWdgt._drawSelectionOverlay),
  # a panel round a kept mark standing on it (PanelWdgt._paintRingOfHostedMark). Clipped to the damage (`al`,
  # `at`, `w`, `h`: device pixels of the context it is painted into), at full alpha whatever the painter's, laid
  # out in logical pixels with the origin moved to the top-left of `ringBox`, the box it fills to its edges in the
  # painter's plane, in whatever context that is -- the world canvas, or the buffer of the transform island the
  # painter stands in, where it warps with it. Then the ring (paintRing): selectionOutlineWidth thick in the
  # selectionOutline role, its outer corners `radii`, its stroke half on only when `outlinesAStroke`. Its
  # geometry is `ringBox`, never the damage box.
  @paintSelectionRing: (ctx, al, at, w, h, ringBox, radii, outlinesAStroke) ->
    theme = WorldWdgt.theme
    ctx.save()
    ctx.clipToRectangle al, at, w, h
    ctx.globalAlpha = 1
    ctx.useLogicalPixelsUntilRestore()
    ctx.translate ringBox.left(), ringBox.top()
    Highlight.paintRing ctx, ringBox.width(), ringBox.height(), theme.selectionOutlineWidth, radii,
      theme.selectionOutline, outlinesAStroke
    ctx.restore()
    return

  # THE WASH, painted inside the same scope as the ring: the w x h box filled ONCE in `washColor`,
  # translucent by its own alpha, its corners rounded at `radii` -- the corners of what it covers where the
  # box meets them, so it lies on a rounded body and leaves that body's corner notches to whatever shows
  # there. It is the ring filled solid: its edge is the ring's outer edge, filled with the call a rounded
  # box's own body is filled with (BoxyAppearance.fillOutline: fillRoundRect over the whole box), so over a
  # body whose corners are its own rounded outline it covers, on SWCanvas, exactly the device pixels that
  # body's rounded fill covers, at dpr 1 and 2. One fill, so no pixel is tinted twice.
  @paintWash: (ctx, w, h, radii, washColor) ->
    ctx.fillStyle = washColor.toString()
    ctx.fillRoundRect 0, 0, w, h, Highlight.ringEdgeRadii radii, 0
    return

  # The radii roundRect takes for a ring's edge `inset` in from a box whose corners are rounded at `radii`
  # (per corner): each radius less the inset, never below 0 -- the outer edge at 0, the concentric inner
  # edge at the ring's width. A uniform radius goes as the SCALAR (SWCanvas's scalar entry, as
  # BoxyAppearance._roundRectRadii hands it), per-corner radii as the 4-array.
  @ringEdgeRadii: (radii, inset) ->
    edge = (Math.max(0, radius - inset) for radius in radii)
    if edge.every((radius) -> radius is edge[0]) then edge[0] else edge
