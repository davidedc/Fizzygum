class ToolPanelWdgt extends PanelWdgt

  # (My grid's dials -- the cell's side, the least gap between two cells and my padding along the
  # strip -- are the theme's toolbar metrics, read through the small readers under "my grid's
  # dials" at every arrange and measure, and never copied into me: a toolbar saved and loaded, or
  # duplicated, lays itself out in the theme of the world that lays it out. A strip's depth in
  # cells is no dial of mine: my arrange fills whatever box it is given, and a measure that turns
  # on a depth is handed it by whoever asks, a toolbar its own (ToolbarWdgt.dockThickness,
  # naturalPayloadExtentWithin).)

  # the trailing chevron my arrange shows when my cells outrun my strip (ruling T2, absorbed
  # into the single geometry): a strip shows the prefix that fits and this pops the remainder as
  # a menu. Declared so duplication carries the handle.
  overflowChevron: undefined

  constructor: ->
    super()
    @appearance = @createAppearance()

  # I paint nothing of my own, neither a fill nor a border, so what lies under me shows: in a
  # toolbar, the frame it lives in (a docked band's card, a floating toolbar's window), whose
  # outline is then the one line around my cells (visual-design-system §4.1); in a plain
  # ViewportWdgt, that viewport's own fill and border. A press between two cells still lands on
  # me: the base appearance's shape is my whole box.
  createAppearance: -> new SeamRulesAppearance @

  # ===== my grid's dials, from the theme =====
  _cellSide: ->
    WorldWdgt.theme.toolThumbnailSize

  # the least gap between two cells: the gap a strip that hugs its cells shows, and the one the
  # fit count reserves, so it decides how many cells a strip shows
  _minimumGap: ->
    WorldWdgt.theme.toolInternalPadding

  # my padding ALONG the strip, before its first slot and after its last. Across it I have none:
  # a strip is exactly its rows of cells deep, so a one-row band is as deep as a frame's strip.
  _alongPadding: ->
    WorldWdgt.theme.toolAlongPadding

  # my enclosing viewport borrows my colloquial name (type-test-elimination ε; see
  # ViewportWdgt.colloquialName)
  viewportColloquialName: ->
    "toolbar"

  # ONE settle over the whole bundle; each core's _invalidateLayout is deduped by
  # layoutIsValid, so N adds still cost one flush.
  addMany: (widgetsToBeAdded) ->
    @_settleLayoutsAfter => @_addManyNoSettle widgetsToBeAdded

  # NON-settling core (mirror of _addNoSettle): the COMPLETE addMany minus the settle. A core building a tools
  # panel (createToolsPanel) loop-adds through this so the whole bundle rides ONE enclosing flush; each
  # _addNoSettle's _invalidateLayout is deduped by layoutIsValid, so N adds still cost one flush.
  _addManyNoSettle: (widgetsToBeAdded) ->
    for eachWidget in widgetsToBeAdded
      @_addNoSettle eachWidget
    return

  # _addNoSettle -- my add core: Widget.add, the one public settle wrapper, reaches it by late
  # binding (the pre-convert shape is in docs/archive/layout-optimizations-and-oo-cleanup-plan.md).
  _addNoSettle: (aWdgt, opts = {}) ->
    positionInPlane = opts.positionInPlane

    # annotation + handle both attach to the viewport directly (was their two instanceof)
    # (type-test-elimination campaign). The overflow chevron is CHROME I build and place
    # myself, so it joins as itself rather than as a wrapped tool thumbnail.
    if aWdgt.attachesToViewportDirectly?() or aWdgt is @overflowChevron
      super aWdgt, opts
    else
      # A CREATOR WHOSE PRODUCT HAS NO GLYPH brings a picture of it for its cell (CreatorButtonWdgt.pictureForMyCell,
      # asked through ?(): a piece of art, which is its own best picture). The cell's tool is then that picture and
      # the creator is the cell's lid, in place of the lid a tool that is only looked at is given (_cellFor).
      lid = undefined
      if (picture = aWdgt.pictureForMyCell?())?
        lid = aWdgt
        aWdgt = picture

      # A tool that says itself what a drag out of it carries is like a product's creator (CreatorButtonWdgt: the
      # text box's makes a text box when dragged), so it is no Template; any other is one.
      if aWdgt.grabbedWidgetSwitcheroo == Widget::grabbedWidgetSwitcheroo
        aWdgt.isTemplate = true

      aWdgt = @_cellFor aWdgt, lid  unless aWdgt.standsAsAToolCell?()

      childrenNotHandlesNorCarets = @childrenNotHandlesNorCarets()

      dropSlot = @_findDropSlot positionInPlane, childrenNotHandlesNorCarets

      if dropSlot?
        super aWdgt, Object.assign {}, opts, atIndex: dropSlot
      else
        # no drop position (a programmatic add): append after the existing icons
        super aWdgt, opts

      @_invalidateLayout()

  # A CELL HOLDING `tool`, seated provisionally at my corner (the arrange my add schedules places it). A tool that
  # is there only to be looked at (not actionableAsThumbnail, or one that comes with `lid`) wears a LID, which is
  # what the pointer rests on: `lid`, a product's creator over a picture of its product, else, over a widget of the
  # person's own, a GlassBoxTopWdgt, which hands out a copy of it. The person's widget keeps its own size, shown
  # small by its cell (GlassBoxBottomWdgt.showSmall), and its lid's tooltip says WHICH widget it is: the word it
  # states for what it is in a panel (toolName: "rectangle", "map pin"), else the tooltip it shows itself (an app
  # launcher, a button dropped into the panel), else its row's name with what tells it from another of its kind
  # (Widget.distinguishedRowName) -- read through the frame of a widget turned or scaled, whose own name is a
  # frame's.
  _cellFor: (tool, lid) ->
    cell = new GlassBoxBottomWdgt
    if lid? or tool.actionableAsThumbnail
      cell.add tool
    else
      lid = new GlassBoxTopWdgt
      named = tool.soleContent?() ? tool
      lid.toolTipMessage = named.toolName ? named.toolTipMessage ? named.distinguishedRowName()
      cell.showSmall tool
    if lid?
      cell.add lid
      cell.lid = lid

    cell._applyMoveTo @topLeft()
    # TODO anti-pattern - this _applyExtent should be called within _reLayout, not here
    cell._applyExtent new Point @_cellSide(), @_cellSide()
    cell._invalidateLayout()
    cell

  # Where among `children` (a childrenNotHandlesNorCarets list) does a payload dropped at `posInPlane`
  # -- the release point expressed in MY plane (the drop dispatcher maps it, ActivePointerWdgt.drop)
  # -- land? The sibling insertion index (one past a cell whose right half holds the point; a cell
  # reaches the least gap past its right and bottom edges), or undefined when the point is over no
  # cell, and the add then appends at the end. Pure computation.
  _findDropSlot: (posInPlane, children) ->
    return undefined unless posInPlane? and children.length > 0
    reach = @_minimumGap()
    positionNumberAmongSiblings = 0
    for w in children
      if w.bounds.growBy(reach).containsPoint posInPlane
        if w.bounds.growBy(reach).rightHalf().containsPoint posInPlane
          positionNumberAmongSiblings++
        return positionNumberAmongSiblings
      positionNumberAmongSiblings++
    return undefined

  # The inherited seam re-fits my holder whenever a child leaves me, because a child leaving is
  # normally a GESTURE and my content really did change. The overflow chevron is neither: it is
  # chrome MY OWN arrange builds and retires, inside the very flush that is settling my holder,
  # so re-fitting for it would re-dirty a node the pass has already settled -- a settle re-visit
  # for a piece whose whole existence is a layout OUTPUT.
  _reactToChildRemoved: (child) ->
    # the field still names the piece while it dies: _layOutOverflowChevron clears it only after
    # the destroy returns.
    return if child is @overflowChevron
    super child

  _reLayout: (newBoundsForThisLayout) ->
    @_reLayoutWithOwnContents newBoundsForThisLayout

  # my tool cells, in strip order: every content child except the overflow chevron, which is
  # chrome I place myself rather than a tool the strip offers.
  _toolCells: ->
    (w for w in @childrenNotHandlesNorCarets() when w isnt @overflowChevron)

  # What sits BEHIND the chevron right now: each CELL the arrange hid. The chevron asks me at pop
  # time and builds its remainder menu from the answer, so the menu is DERIVED at open rather than
  # kept in step with me.
  #   Cells rather than the tools inside them, because a row stands in for a TAP on the cell and
  # only the cell knows what a tap on it reaches (thumbnailClickReceiver) -- for a drag-out
  # thumbnail that is the lid over the tool, and the tool itself carries no click at all.
  cellsBehindTheOverflowChevron: ->
    (cell for cell in @_toolCells() when !cell.visibleBasedOnIsVisibleProperty())

  # the step from one cell's edge to the next at the least gap: the cell itself plus that gap
  _cellPitch: ->
    @_cellSide() + @_minimumGap()

  # how many whole cells a run of `run` pixels holds at the least gap between them, with
  # `padding` before the first and after the last (along a strip, my along padding; across it,
  # none) -- and always at least one, so a strip too short for a cell still has a slot for the
  # chevron
  _cellsFittingIn: (run, padding) ->
    Math.max 1, Math.floor (run - 2 * padding + @_minimumGap()) / @_cellPitch()

  # THE INVERSE of _cellsFittingIn: the run that holds exactly `count` cells at the least gap --
  # their pitches minus the gap the last one does not need, plus the padding at each end. The two
  # must stay inverses, which is why they are written as one pair here and read from both the
  # arrange (which fits) and the hug (which sizes): a strip at the run this answers has no
  # leftover, so its cells sit exactly the least gap apart.
  _naturalRunFor: (count, padding) ->
    count * @_cellPitch() - @_minimumGap() + 2 * padding

  # MY DEPTH AS A STRIP `depthInCells` cells deep: the cross-axis run that many cells need and
  # nothing beside them, so a one-row band is one cell deep, 44, and its card's two border lines
  # make it 46, a frame strip's thickness. The same _naturalRunFor the hug and the arrange use,
  # so a docked band's depth and a floating window's box are ONE arithmetic. PURE -- a count and
  # theme dials, no laid-out extent -- which is exactly what a dock thickness must be
  # (§6.1 rule 1), and read at every measure (ToolbarWdgt.dockThickness, which names the depth),
  # so a band follows the theme it is laid out in.
  naturalGridCrossExtent: (depthInCells) ->
    @_naturalRunFor depthInCells, 0

  # HOW MANY WHOLE CELLS a run ACROSS a strip holds, `run` pixels: the count my arrange lays across
  # my run (_layOutOwnContents: a strip has no padding across itself), rounded down to whole cells
  # and never less than one. The inverse of naturalGridCrossExtent, and pure like it: a toolbar
  # docked in no band asks it of its own shorter side, which is then what my run crosses, to say
  # how many cells deep it stands (ToolbarWdgt.depthInCellsAsIStand).
  cellsAcross: (run) ->
    @_cellsFittingIn run, 0

  # MY SHORTEST USABLE RUN as a strip: the run that holds exactly one slot at my along padding --
  # the overflow chevron's slot, once a second cell would not fit -- so the chevron stands whole
  # and takes its press. The along-axis sibling of naturalGridCrossExtent, and PURE in the same way
  # (theme dials only): a docked band's host asks it, through ToolbarWdgt.shortestDockedRun, for
  # the narrowest extent a person's grip drag may leave the band.
  shortestUsableRun: ->
    @_naturalRunFor 1, @_alongPadding()

  # THE BOX THAT HUGS MY CELLS, within the `room` a free-floating home can offer (owner ruling:
  # a floating toolbar hugs its payload; C10's never-bigger-than-the-world is what `room` carries),
  # my run DOWN the box unless `runsVertically` is false (my toolbar hugged where it stands wider than
  # tall: ToolbarWdgt._reconcileRosterNoSettle). Across my run: `depthInCells` cells (my toolbar's
  # depth, which it hands me), or as many as the room holds where that is fewer, and nothing beside
  # them, so nothing overflows sideways. Along it: EVERY cell's run at the least gap, my along padding
  # at either end of it, capped by the room and, when capped, QUANTIZED DOWN to whole cells -- a sliver
  # of a cell shows nothing anyone can use, and the overflow chevron carries what is left out either
  # way. Either way the run has no leftover.
  naturalGridExtentWithin: (room, depthInCells, runsVertically = true) ->
    roomAcross = if runsVertically then room.x else room.y
    roomAlong = if runsVertically then room.y else room.x
    across = Math.min depthInCells, (@_cellsFittingIn roomAcross, 0)
    along = Math.min (Math.max 1, Math.ceil @_toolCells().length / across), (@_cellsFittingIn roomAlong, @_alongPadding())
    acrossRun = @_naturalRunFor across, 0
    alongRun = @_naturalRunFor along, @_alongPadding()
    if runsVertically then new Point acrossRun, alongRun else new Point alongRun, acrossRun

  # DO I RUN DOWN a box `runW` wide and `runH` tall, docked in no band? Along its longer side, as my
  # arrange lays me out (_layOutOwnContents) -- across, where the two are equal. Docked, my run is my
  # band's edge instead (ToolbarWdgt.stripRunsVertically). Pure, so my toolbar asks it of the box it
  # stands in to hug me as I run (ToolbarWdgt._reconcileRosterNoSettle).
  runsVerticallyIn: (runW, runH) ->
    runH > runW

  # WHERE EACH OF `count` SLOTS STARTS along one axis of my box, `run` long, `padding` in from
  # either end. PACKED, the slots stand the least gap apart from the start and the leftover lies
  # past the last, so a tool keeps its place however long the strip grows. SPREAD -- only while my
  # box is FULL, which is the only time its leftover is less than one cell (owner ruling 2026-11-03,
  # docs/archive/toolbar-grid-and-bar-run.md) -- the last slot ends `padding` short of the far end
  # and the leftover is shared between the slots (space-between), which puts the chevron at the far
  # end and moves each tool by a few pixels at most. One slot sits `padding` in either way -- or, on a
  # run too short to hold it with its padding (a band squeezed below its shortest usable run by the
  # bands around it), centred in the run: padding keeps a tool off my box's ends, and never pushes a
  # tool out of my box. Each slot is rounded on its own, so a fractional share never commits a
  # fractional bound and the last spread slot still ends exactly at the padding.
  _slotOffsets: (count, run, padding, spread) ->
    return [Math.min(padding, Math.max(0, Math.floor((run - @_cellSide()) / 2)))] if count is 1
    unless spread
      return (padding + i * @_cellPitch() for i in [0...count])
    leftover = run - 2 * padding - @_cellSide()
    (padding + Math.round(i * leftover / (count - 1)) for i in [0...count])

  # place one cell in slot `slot` of my grid, centred in its cell box. Slots fill a `columns`-wide
  # grid row by row, in reading order, at the column and row offsets _slotOffsets gave each axis.
  _placeInSlot: (w, slot, grid) ->
    offset = new Point grid.columnOffsets[slot % grid.columns], grid.rowOffsets[Math.floor slot / grid.columns]
    centring = new Point (@_cellSide() - w.width()) / 2, (@_cellSide() - w.height()) / 2
    w._applyMoveTo @position().add(offset).add(centring).round()

  # position my contents against my CURRENT frame (already committed by
  # _reLayoutWithOwnContents, so the @-geometry read below is the frame this layout grants me)
  _layOutOwnContents: ->

    cells = @_toolCells()

    # The box my cells must fit in is my enclosing viewport's, read via the
    # widthContentsMustFitWithin? / heightContentsMustFitWithin? capabilities, not `instanceof
    # ViewportWdgt` (type-test-elimination ε): only a viewport answers; any other parent (or no
    # parent) leaves my own extent.
    runW = @parent?.widthContentsMustFitWithin?() ? @width()
    runH = @parent?.heightContentsMustFitWithin?() ? @height()

    # I am a GRID that fills my box: as many columns as fit across it and as many rows as fit down
    # it, at the least gap. A strip is not a separate case -- it is a box a whole number of cells
    # deep, so a docked band (as deep as its toolbar's dockThickness) shows that many rows or
    # columns because that is all its box holds. The one thing that still knows a direction is the
    # padding: my along padding at the ends of my RUN, none across it. Docked, my run is my band's
    # edge, which my toolbar says (stripRunsVertically, a capability: only a toolbar answers) --
    # never my box's aspect, since a two-cell band down a side squashed shorter than it is deep
    # still runs down; otherwise it is my box's longer side.
    vertical = @parent?.stripRunsVertically?() ? @runsVerticallyIn runW, runH
    paddingX = if vertical then 0 else @_alongPadding()
    paddingY = if vertical then @_alongPadding() else 0
    columns = @_cellsFittingIn runW, paddingX
    rows = @_cellsFittingIn runH, paddingY

    # The trailing slot becomes the chevron's the moment one cell would be left out, so the
    # count that SHOWS is one short of the fit whenever anything overflows. When everything
    # fits there is no chevron at all -- a control nothing needs charges no rent.
    overflows = cells.length > columns * rows
    shownCount = if overflows then columns * rows - 1 else cells.length

    # The slots in use -- the shown cells, and the chevron's whenever anything overflows -- fill
    # rows in reading order: packed while they all fit, spread across both axes while I am full.
    slotsInUse = if overflows then shownCount + 1 else shownCount
    grid =
      columns: columns
      columnOffsets: @_slotOffsets Math.min(slotsInUse, columns), runW, paddingX, overflows
      rowOffsets: @_slotOffsets Math.ceil(slotsInUse / columns), runH, paddingY, overflows

    for cell, i in cells
      if i < shownCount
        cell.show()
        @_placeInSlot cell, i, grid
      else
        # hidden BY the layout (visibility as layout OUTPUT, never as layout input) and parked
        # in the chevron's own slot, so an out-of-sight cell also stops stretching my frame.
        cell.hide()
        @_placeInSlot cell, shownCount, grid

    @_layOutOverflowChevron overflows, shownCount, grid

  # The chevron EXISTS exactly while some cell is hidden: built into the trailing slot the moment
  # one overflows, RETIRED the moment they all fit again. A control nothing needs charges no rent,
  # and a parked-and-hidden one still charges the rent of a widget nobody can see -- so this is a
  # build-and-retire derivation, the same shape the frame bar's roster uses for its own pieces.
  #   Both halves go through the NON-settling cores: this runs inside a layout pass, where the
  # self-settling public add/destroy would re-enter the flush guard.
  _layOutOverflowChevron: (overflows, shownCount, grid) ->
    unless overflows
      if @overflowChevron?
        # the SUBTREE, through the non-settling core: an icon button owns a face widget, and
        # destroying the button alone would leave that face alive and off-tree -- an escaped
        # widget the instances registry pins forever.
        @overflowChevron._fullDestroyNoSettle()
        @overflowChevron = undefined
      return
    unless @overflowChevron?
      @overflowChevron = new OverflowChevronButtonWdgt
      # my own core routes the chevron past the tool-wrapping branch (it is chrome I place, not
      # a tool the strip offers)
      @_addNoSettle @overflowChevron
    cellExtent = new Point @_cellSide(), @_cellSide()
    @overflowChevron._applyExtent cellExtent  unless @overflowChevron.extent().equals cellExtent
    # its mark is drawn smaller than its cell-sized target (IconButtonWdgt.glyphSize: the placer
    # names it), at the theme's side, read at every arrange
    @overflowChevron.glyphSize = WorldWdgt.theme.toolOverflowGlyphSize
    @_placeInSlot @overflowChevron, shownCount, grid


