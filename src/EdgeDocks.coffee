# THE DOCKS ALONG A HOST'S EDGES: what a widget that takes frames in at its four edges does about them. Whoever
# wants a host's docks asks it for me (its edgeDocks()), and answering that is the whole of being a host: the host
# makes one of me at each ask, since I hold nothing but the host and read its children, so there is nothing of me to
# keep, to save or to copy. A WINDOW is a host (FrameWdgt): its bands stand in its body, around its content. The
# DESKTOP is a host (WorldWdgt): its bands stand at the screen's edges, and what stands on it stands in the room they
# leave (WorldWdgt.workArea). It answers none of the questions below, a plain box.
#   A BAND is a frame that is a child of my host and carries an EdgeDockLayoutSpec, and that is the whole of what
# docked means: I keep no list of bands, I read my host's children. The spec says WHERE (the side), HOW MUCH of the
# host's body the band gets, whether the dock stands ENGAGED, and the band's RANK among the bands of its side: a
# greater rank stands nearer the host's content. A frame docking takes the side's greatest rank plus one (_specFor),
# so it joins its side nearest the content and the bands the side holds stay as they are, outward of it: no dock
# destroys a band. A frame that leaves my host, or whose edge spec goes, is no band of mine from then on, with
# nothing to forget.
#   A SLOT is what one band takes out of the host's body: the band's inset, the band, and the host's body margin
# between it and what stands inward of it (_slotThicknessFor). A side's bands stand side by side from the host's edge
# inward, a slot each. The CORNERS go to the top and bottom bands, which run across the whole body; the left and
# right ones are columns between them.
#   Each band is an ordinary frame: no type test on what docks, no docked skin. Its spec owns its placement, and its
# card look, its grip and its missing close piece and resizer all follow from the spec (FrameWdgt). A band is STABLE
# across its host's mode flips: view mode DISENGAGES the dock of a band whose payload is there for editing (a
# toolbar: no room taken, hidden) instead of churning the tree, and every other band stands where it is
# (EdgeDockLayoutSpec.engagedUnder).
#   WHAT I ASK MY HOST. Each is a capability a host answers where it differs from a PLAIN BOX, which answers none:
#     edgeDockBodyBox()       the box its bands and its content share, of which I read the left, the top and the
#                             width (the bottom follows from the content's height, which whoever asks a placement
#                             hands me). A plain box: its bounds.
#     edgeDockBodyMargin()    the gap it keeps between that box's edge, or a band, and what stands inward of it.
#                             A plain box: none.
#     edgeDockOfferBox()      the region whose edges it offers to a frame held over them. A plain box: its bounds.
#     offersEdgeDocksNow()    whether it offers them at all now. A plain box: always.
#     holdsEdgeBandsNow()     whether its body is there to hold bands now. A plain box: always.
#     engagesEveryEdgeDock()  whether its mode engages every dock. A plain box: always.
#     contentHeightWithEdgeSlot(side, slotThickness)
#                             how tall its content would stand with one more slot at `side`. A plain box: what its
#                             top and bottom bands, and that slot, leave of its height.
# And what every widget answers: its children, the add my dock is made through (_addNoSettle) and its layout's
# mark (_invalidateLayout).
#   WHAT A HOST IS TOLD, each a capability too: noteBandDocked(aBand), by me, once a dock is made and the band is
# its child; noteBandLeft(aBand), by the band itself as its edge spec goes (FrameWdgt._setLayoutSpec), since leaving
# a slot is exactly dropping that spec.

class EdgeDocks

  # the four sides, in the order a host's arrange places them: the two full-width sides first, so the flank columns
  # share the vertical span left between their bands
  # hand-list-sanctioned: SystemTest_macroDocsToolbarDockSidesAndFloat (the top band offer, and the "Right" and
  # "Bottom" rows of the Dock submenu, built from this list) and SystemTest_macroDockAnyFrame (the left band offer)
  # fail on a side missing here or spelled apart from the sides an edge spec names
  @SIDES: ["top", "bottom", "left", "right"]

  # the widget whose docks I am
  host: undefined

  #: initialization

  constructor: (@host) ->

  #: accessing

  # EVERY FRAME DOCKED AT `side`, outermost first, counting or not (bandsAt): my host's children carrying an edge
  # spec of that side, by rank (my header).
  framesAt: (side) ->
    frames = (child for child in @host.children when child.layoutSpec?.isEdgeDock?() and child.layoutSpec.side is side)
    frames.sort (a, b) -> a.layoutSpec.rank - b.layoutSpec.rank

  # Every frame in my slots, counting or not, in my slots' order: SIDES, then each side's outermost first. What asks
  # after my bands as a whole reads it.
  frames: ->
    frames = []
    for side in EdgeDocks.SIDES
      frames = frames.concat @framesAt side
    frames

  # THE BANDS AT `side` THAT COUNT, outermost first: each with its dock engaged (view mode disengages a tool band's,
  # EdgeDockLayoutSpec.engagedUnder), and my host's body there to hold them -- a collapsed window is just its
  # titlebar, so it has no body and no bands. Pure reads: the measures consume these, so they never touch a
  # laid-out extent (a band's thickness is recorded on its spec).
  bandsAt: (side) ->
    return [] unless @_hostHoldsBandsNow()
    (band for band in @framesAt side when band.layoutSpec.engaged)

  # THE PAYLOADS OF THE FRAMES IN MY SLOTS, in my slots' order. A band its host's view mode disengaged is hidden
  # and still docked, so its payload is still listed. Paint-agnostic: whoever needs to know what a host holds at
  # its edges asks it (a window, of what it wears: FrameWdgt.wearsDrawingPiece).
  payloads: ->
    (frame.contents for frame in @frames() when frame.contents?)

  #: testing

  # Does my host hold `aWdgt` in one of my slots? Asked by the hooks that must let a band through: a band is a
  # payload its host HOLDS, never the payload it wraps.
  holds: (aWdgt) ->
    aWdgt.parent is @host and aWdgt.layoutSpec?.isEdgeDock?() is true

  # MAY `aWdgt` LEAVE ITS SLOT by its own gestures: its strip, its "Dock" and "Float" rows and their verbs? Only a
  # band of mine, and only while my host's mode engages every dock: while a window views, a band's own gestures
  # leave it where it is, a docked document's as much as a put-away toolbar's.
  letsLeave: (aWdgt) ->
    @holds(aWdgt) and @_hostEngagesEveryDock()

  #: layout

  # The thickness each band that counts at `side` measures under the spec it carries (FrameWdgt.bandThicknessUnder),
  # outermost first: what the measure sums (thicknessAt) and the placement cuts its box by (_boxesAt).
  _bandThicknessesAt: (side) ->
    (band.bandThicknessUnder band.layoutSpec for band in @bandsAt side)

  # What the bands docked at `side` take out of my host's body, past the body margin the host already counts at
  # that edge: the slots of the bands that count there. 0 for a side with no band that counts: none docked,
  # disengaged, or the body gone.
  thicknessAt: (side) ->
    @_sideThicknessFor @_bandThicknessesAt side

  # What bands of these `thicknesses` take out of the body at one side: each one's slot, summed; 0 for none. The
  # one home of a side's total: the measure reads it (thicknessAt) and the placement cuts the box of a side's bands
  # out of it (_boxesAt).
  _sideThicknessFor: (thicknesses) ->
    thickness = 0
    for bandThickness in thicknesses
      thickness += @_slotThicknessFor bandThickness
    thickness

  # What a band `bandThickness` thick takes out of the body, at whichever side: its slot (my header). One term for
  # each slot of a side's total, for where each band of a side stands past the one before, and for the slot a frame
  # about to dock would add (boxIfDocked).
  _slotThicknessFor: (bandThickness) ->
    @bandInset() + bandThickness + @_bodyMargin()

  # How much further a band stands in, on its three outer sides, past my host's body margin: what the theme's
  # dockedBandInset asks beyond that margin, and nothing once the margin reaches it. So every band stands the larger
  # of the body margin and the band inset in from the body's inner edges -- a page's gutter no wider than the band
  # inset moves no band, it only parts the band from the page (its fourth side, toward the content, keeps the body
  # margin alone). Read at every measure and arrange, never copied, so a saved or duplicated host places its bands
  # in the current theme. A pure dial, as the slot terms above must be.
  bandInset: ->
    Math.max 0, WorldWdgt.theme.dockedBandInset - @_bodyMargin()

  # WHERE A SIDE'S BANDS STAND, TOGETHER, in my host's own plane: the box `bandThickness` thick at `side` that they
  # take as one (for a lone band, that band's own box), the top slots taking `topDockThickness` of the body and the
  # content `stackHeight` tall. Inside the body box (edgeDockBodyBox: past the host's edges and its body margin) the
  # box stands the band inset further in on its three OUTER sides, its fourth side facing the content across the
  # body margin -- TOP/BOTTOM: a box across the whole body less the inset at each end, the content starting a body
  # margin below it (top) or ending a body margin above it (bottom); LEFT/RIGHT: a column on that flank spanning the
  # content's vertical span less the inset at each end, so a column and a top or bottom band stand as far apart
  # where they meet as a band stands in from the body's edges.
  #   PURE. Each band's own place is cut out of this box by _boxesAt, the one home of where a band stands.
  _boundsOfSide: (side, bandThickness, topDockThickness, stackHeight) ->
    bodyMargin = @_bodyMargin()
    bandInset = @bandInset()
    body = @_bodyBox()
    bandRun = Math.max 0, body.width() - 2 * bandInset
    columnTop = body.top() + topDockThickness + bandInset
    columnRun = Math.max 0, stackHeight - 2 * bandInset
    switch side
      when 'top'
        (new Rectangle new Point body.left() + bandInset, body.top() + bandInset).setBoundsWidthAndHeight bandRun, bandThickness
      when 'bottom'
        (new Rectangle new Point body.left() + bandInset, body.top() + topDockThickness + stackHeight + bodyMargin).setBoundsWidthAndHeight bandRun, bandThickness
      when 'right'
        (new Rectangle new Point body.right() - bandInset - bandThickness, columnTop).setBoundsWidthAndHeight bandThickness, columnRun
      else # 'left'
        (new Rectangle new Point body.left() + bandInset, columnTop).setBoundsWidthAndHeight bandThickness, columnRun

  # WHERE EACH BAND OF ONE SIDE STANDS, outermost first, given each one's thickness (`thicknesses`, in the same
  # order), the top slots taking `topDockThickness` of the body and the content `stackHeight` tall. The side's bands
  # measure together as one band would -- the side's total (_sideThicknessFor, the very sum the measure reads), less
  # the band inset and the body margin _boundsOfSide itself adds around the whole -- and stand side by side inside
  # that box from its OUTER edge inward, each a slot past the one before, so two bands of a side stand as far apart
  # (the body margin and the band inset) as bands of different sides do where they meet. A lone band's box is the
  # whole box.
  #   PURE, and the one home of where a band stands: a host's arrange places its bands by it (placements), with
  # the content height its pass derived, and the picture of a dock not yet made asks it the terms that dock would
  # give (boxIfDocked), so the two cannot disagree.
  _boxesAt: (side, thicknesses, topDockThickness, stackHeight) ->
    return [] if thicknesses.length is 0
    together = (@_sideThicknessFor thicknesses) - (@bandInset() + @_bodyMargin())
    whole = @_boundsOfSide side, together, topDockThickness, stackHeight
    offset = 0
    for thickness in thicknesses
      box = switch side
        when 'top' then (new Rectangle new Point whole.left(), whole.top() + offset).setBoundsWidthAndHeight whole.width(), thickness
        when 'bottom' then (new Rectangle new Point whole.left(), whole.bottom() - offset - thickness).setBoundsWidthAndHeight whole.width(), thickness
        when 'right' then (new Rectangle new Point whole.right() - offset - thickness, whole.top()).setBoundsWidthAndHeight thickness, whole.height()
        else (new Rectangle new Point whole.left() + offset, whole.top()).setBoundsWidthAndHeight thickness, whole.height()
      offset += @_slotThicknessFor thickness
      box

  # WHERE EVERY BAND THAT COUNTS STANDS, for my host's own arrange to apply: one {band, box} per band, in my slots'
  # order, the content `stackHeight` tall -- the height the host's pass just gave it, so every placement is
  # pass-local, with no applied-bounds read-back. I place nothing myself: laying a band out is the arrange's act
  # (the host drives each band through its _reLayout with its box, in the pass that lays the host out).
  placements: (stackHeight) ->
    topDockThickness = @thicknessAt "top"
    placements = []
    for side in EdgeDocks.SIDES
      boxes = @_boxesAt side, (@_bandThicknessesAt side), topDockThickness, stackHeight
      for band, i in @bandsAt side
        placements.push {band: band, box: boxes[i]}
    placements

  #: docking

  # THE DOCK OFFER. WHICH edge of my host, if any, is at this point of its own plane -- 'top' | 'bottom' | 'left' |
  # 'right', or undefined for a point it does not offer. The offer is the strips `dockBandDepth` deep along the four
  # edges of the host's offer box (edgeDockOfferBox); releasing a dragged FRAME in one docks it there instead of
  # dropping it into what lies there, which is the whole of what a band is (no type test on WHAT docks, only on
  # where it lands).
  #   The asker is the hand: its drop resolution consults every host on the climb from the pointer, handing each
  # the point IN THAT HOST'S OWN PLANE. A host that offers nothing now answers so itself (offersEdgeDocksNow: a
  # window in view mode, a collapsed one, mid-gesture UI), and the hand's climb then goes on as over any point of
  # it.
  sideOfferedAt: (aPointInHostPlane) ->
    return undefined unless @_hostOffersNow()
    body = @_offerBox()
    return undefined unless body.containsPoint aPointInHostPlane
    depth = WorldWdgt.preferencesAndSettings.dockBandDepth
    # the NEAREST edge wins, so the corners belong to the band whose edge they are closest to and every point of
    # the box has exactly one answer
    distances =
      top: aPointInHostPlane.y - body.top()
      bottom: body.bottom() - aPointInHostPlane.y
      left: aPointInHostPlane.x - body.left()
      right: body.right() - aPointInHostPlane.x
    nearestSide = undefined
    for side in EdgeDocks.SIDES
      continue if distances[side] > depth
      nearestSide = side if !nearestSide? or distances[side] < distances[nearestSide]
    nearestSide

  # The strip of the offer at `side`, in my host's own plane: the points a release docks at that side from, the
  # corners aside (those go to the nearer edge, as sideOfferedAt answers). Same box, same depth, as the answer
  # above. It is where to AIM, never the picture of the dock: the hand washes the band the release would make
  # (boxIfDocked).
  offerBoxAt: (side) ->
    body = @_offerBox()
    depth = WorldWdgt.preferencesAndSettings.dockBandDepth
    switch side
      when 'top' then new Rectangle body.origin, new Point body.right(), Math.min(body.top() + depth, body.bottom())
      when 'bottom' then new Rectangle (new Point body.left(), Math.max(body.bottom() - depth, body.top())), body.corner
      when 'right' then new Rectangle (new Point Math.max(body.right() - depth, body.left()), body.top()), body.corner
      else new Rectangle body.origin, new Point Math.min(body.left() + depth, body.right()), body.bottom()

  # THE BAND `aFrame` WOULD BE, docked at `side`: its box in my host's own plane, as the host's arrange would place
  # it once the dock is made -- what the hand washes while a frame hovers over the offer, so the preview is the
  # place and the size of what the release makes. Derived, with nothing docked and nothing written, from the terms
  # the dock itself would produce: the spec it would hand the frame (_specFor), the thickness the frame measures
  # under it, the slot that band ADDS at `side` -- the frame would stand nearest the content on its side, inward of
  # every band the side holds, which all stay -- the content's height with that slot added (my host's own rule,
  # contentHeightWithEdgeSlot), and the placement the arrange uses (_boxesAt, the frame's box being the side's
  # last); then the frame says what it takes of the box granted it (FrameWdgt.bandBoxTakenOf).
  boxIfDocked: (aFrame, side) ->
    dockSpec = @_specFor aFrame, side
    bandThickness = aFrame.bandThicknessUnder dockSpec
    slotThickness = @_slotThicknessFor bandThickness
    topDockThickness = @thicknessAt("top") + (if side is "top" then slotThickness else 0)
    boxes = @_boxesAt side, ((@_bandThicknessesAt side).concat [bandThickness]), topDockThickness, (@_contentHeightWithSlot side, slotThickness)
    aFrame.bandBoxTakenOf boxes[boxes.length - 1], dockSpec

  # The edge spec `aFrame` carries once docked at `side`: WHERE, its RANK there (past every band the side holds),
  # HOW MUCH (the cross extent its payload arrives with, recorded only for a payload that declares no dockThickness
  # of its own; for one that measures itself in cells, a toolbar, the depth in cells it stands at), the extent the
  # frame arrives with, which it leaves at, and whether the
  # dock stands engaged, which the spec answers from my host's mode now and from what the payload is
  # (EdgeDockLayoutSpec.engagedUnder). Built here for the dock (dockNoSettle) and for the picture of it before the
  # release (boxIfDocked), so the band the hand washes is measured under the very spec the dock would hand over --
  # which is why it stays pure: it builds a spec and writes nothing else, neither on `aFrame` nor on its payload,
  # since the hand asks it at every pointer move of a hold.
  _specFor: (aFrame, side) ->
    payload = aFrame.contents
    unless payload.dockThickness?
      arrivalThickness = if side is "top" or side is "bottom" then payload.height() else payload.width()
    dockSpec = new EdgeDockLayoutSpec side, arrivalThickness
    dockSpec.rank = @_rankJoining side, aFrame
    dockSpec.engaged = dockSpec.engagedUnder @_hostEngagesEveryDock(), payload
    # a payload that measures itself in cells keeps the depth it STANDS at where its frame stands somewhere (a
    # window on the desktop, a frame on the hand); a frame fresh from its constructor has no shape of its own yet,
    # and its payload docks at its own depth. Written only where there is a count, so any other payload's spec
    # carries no depth at all.
    depthInCells = payload.depthInCellsAsIStand?() if aFrame.parent?
    dockSpec.depthInCells = depthInCells if depthInCells?
    # and the extent the frame itself STANDS at, on the same terms: what it takes back as it leaves
    # (EdgeDockLayoutSpec.extentAtArrival). Collapsed, that is the extent it keeps to open at.
    if aFrame.parent?
      dockSpec.extentAtArrival = if payload.collapsed then aFrame.extentWhenCollapsed else aFrame.extent()
    dockSpec

  # Dock a frame in my slot at `side`. The spec is the whole act: it says WHERE and HOW MUCH of the body the band
  # gets -- and everything else about the docked manifestation (card look, a grip across the band, no close, no
  # resizer) derives from the frame carrying it. What the band grants the PAYLOAD is the thickness the payload
  # declares for itself if it declares one (dockThickness, which the spec asks at every measure, at the depth in
  # cells the payload stood at as it arrived, a count the spec records, or else at its own depth), else the extent
  # it arrives with, which the spec records. The spec is armed BEFORE the add, so the band's own roster derive
  # already sees the mode it lands in.
  dockNoSettle: (aFrame, side) ->
    dockSpec = @_specFor aFrame, side
    @host._addNoSettle aFrame, notContent: true, layoutSpec: dockSpec
    @reflectVisibilityNoSettle()
    @host._invalidateLayout()
    @host.noteBandDocked? aFrame

  # Move a band of mine to another of my sides. A dock IS a placement, so re-siding is an edit to the spec that
  # places the band -- the same frame, the same payload, a different edge. It takes the new side's greatest rank
  # plus one, as a fresh dock does, and the bands there stay. Only while the band may leave its slot (letsLeave).
  reSideNoSettle: (aBand, side) ->
    return unless @letsLeave aBand
    dockSpec = aBand.layoutSpec
    return if dockSpec.side is side
    dockSpec.rank = @_rankJoining side, aBand
    dockSpec.side = side
    @host._invalidateLayout()

  #: visibility

  # Whether a band is DRAWN follows its dock's engagement -- never the other way round, because visibility is never
  # a layout input (the layout reads the spec, in bandsAt). One place, re-driven wherever engagement can change: a
  # mode flip, the host's own collapse, a fresh dock. Per side, a band shows exactly while it counts there, and
  # every other one is hidden.
  reflectVisibilityNoSettle: ->
    for side in EdgeDocks.SIDES
      counting = @bandsAt side
      for dockedFrame in @framesAt side
        # public-call-sanctioned: show/hide are the public visibility pair (driven cross-object all over the
        # system) -- they settle nothing and touch no geometry, so reaching them from a NoSettle core is
        # settle-neutral.
        if dockedFrame in counting then dockedFrame.show() else dockedFrame.hide()
    return

  # My host's mode's half of the same question, handed in by the flip (`engaged`: whether its mode now engages
  # every dock): editing ENGAGES every dock, viewing puts away each band whose payload is there for editing and
  # leaves every other band standing (EdgeDockLayoutSpec.engagedUnder, the one home of that rule, asked per band).
  # The user's own collapse of a band is the band's business and survives the round trip.
  engageNoSettle: (engaged) ->
    changed = false
    for dockedFrame in @frames()
      dockSpec = dockedFrame.layoutSpec
      wanted = dockSpec.engagedUnder engaged, dockedFrame.contents
      continue if dockSpec.engaged is wanted
      dockSpec.engaged = wanted
      changed = true
    return unless changed
    @reflectVisibilityNoSettle()
    @host._invalidateLayout()

  #: private

  # The rank `aFrame` takes joining `side`: one past the greatest of the side's other frames, so it stands nearest
  # the content there (my header).
  _rankJoining: (side, aFrame) ->
    1 + Math.max 0, (frame.layoutSpec.rank for frame in @framesAt side when frame isnt aFrame)...

  # My host's answers, each with a plain box's where the host gives none (my header).
  _bodyBox: ->
    @host.edgeDockBodyBox?() ? @host.bounds

  _bodyMargin: ->
    @host.edgeDockBodyMargin?() ? 0

  _offerBox: ->
    @host.edgeDockOfferBox?() ? @host.bounds

  _hostOffersNow: ->
    @host.offersEdgeDocksNow?() ? true

  _hostHoldsBandsNow: ->
    @host.holdsEdgeBandsNow?() ? true

  _hostEngagesEveryDock: ->
    @host.engagesEveryEdgeDock?() ? true

  _contentHeightWithSlot: (side, slotThickness) ->
    asked = @host.contentHeightWithEdgeSlot? side, slotThickness
    return asked if asked?
    across = if side is "top" or side is "bottom" then slotThickness else 0
    @host.height() - @thicknessAt("top") - @thicknessAt("bottom") - across
