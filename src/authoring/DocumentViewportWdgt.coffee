# DocumentWdgt's viewport (extends VerticalStackViewportWdgt) -- named for that role, not
# just for having "a more human name". Also provides additional document-oriented
# features such as for adding divider lines, bullets etc.
#
# A document is a sheet of PAPER: a borderless documentPageFill reaching my own edges, in a window
# as bare on the desk -- a window holding me keeps ROOM round me, as every Maker does round its
# content (wantsWindowRoom), so my edges stand clear of its lines and of its toolbars; I am its
# PANE, not a page, so a drop in that room and my plane's selection ring keep my own rules
# (FrameWdgt._hostsAPage) -- its items stacked documentItemSpacing apart
# and documentItemSpacing in from my edges, the MARGIN I keep around my plane (planeMargin), where
# my plane is cropped and my scroll indicators and my plane's selection ring stand; each paragraph
# in the document text (fonts.document, the documentText ink) on the editable-item fill, and the
# texts on the page dressed as ITEMS: rounded blocks, each text inset from its block's edges
# (itemShapeOfTextOnPlane).

class DocumentViewportWdgt extends VerticalStackViewportWdgt

  colloquialName: ->
    "document"

  # A window holding me keeps the theme's room (windowPageGutter) round me on every side and between
  # me and each band it docks, as round a page, while I stay its PANE (no wantsWindowPageGutter): a
  # drop in that room lands in my plane and my plane's ring stays in my margin. Asked by that window
  # at every measure and arrange (FrameWdgt._keepsRoomRoundMyContent), through ?().
  wantsWindowRoom: -> true

  # Smart-placement protocol (see CreatorWdgt.activated):
  # the placer routes a creator-button click to a frame's CONTENT --
  # `where.contents.smartPlace` -- and for a DocumentWdgt that content is this
  # viewport: append the click-created widget and scroll it into view. (§5.B: was
  # on the fused SimpleDocumentWdgt, which only relayed to this viewport.)
  acceptsSmartPlacedWidgets: ->
    @dragsDropsAndEditingEnabled

  smartPlace: (widgetToBePlaced, creator) ->
    @add widgetToBePlaced
    @scrollToBottom()
    @bringToForeground()
    creator.bringToForeground()

  # A paragraph of mine: editable, selectable text in the document role (fonts.document, the
  # documentText ink) on the editable-item fill. Every paragraph a document builds comes from
  # here -- the helpers below, the Docs Maker's starting paragraph, the info, welcome, how-to-save
  # and sample documents -- and one set at another size (a title) keeps the role's line height
  # scaled with its em box (StringWdgt.linePitch).
  getNormalParagraph: (text) ->
    theme = WorldWdgt.theme
    paragraph = new SimpleTextWdgt text,
      fontRole: theme.fonts.document
      color: theme.documentText
      backgroundColor: theme.editableItemFill
      backgroundTransparency: 1
    paragraph.isEditable = true
    paragraph.enableSelecting()
    return paragraph

  # I open with one of my own paragraphs (the stack sample opens with a plain text)
  _scaffoldParagraph: (text) ->
    @getNormalParagraph text

  # My look as a page, read as I and my stack are painted: the document's paper, with no border of
  # my own -- a borderless sheet whose edge is where its fill ends, at the lines of a window holding
  # me or bare on the desk; my margin shows my own fill, which is my plane's (the mimic).
  _defaultPaneFill: ->
    WorldWdgt.theme.documentPageFill

  _surfaceStroke: ->
    undefined

  # MY ITEM SPACING (documentItemSpacing): my items stand that far apart -- the GAP, which my stack
  # asks of me through its plane (interElementGapOfPlane) -- and that far in from my edges: my MARGIN
  # (planeMargin), where my plane is cropped and my indicators and my plane's selection ring stand,
  # and my stack's padding, so my content frame and my stack's own arrange size the stack to one
  # bottom. While my page keeps the grips' room my margin on the LEFT narrows to the frame border's
  # width (frameBorderWidth): my grips stand in the band strip's column, which starts that far in from
  # a window's edge, and my plane must show there (ViewportWdgt.planeLeftMargin). Taken from the theme at the top of every arrange of mine, never from a previous one: a
  # document saved, loaded, duplicated or moved is spaced for the theme it is next laid out in, in a
  # window as on the desk. The margin is mapping state, so it goes through its write funnel
  # (ViewportWdgt._writePlaneMargin).
  _positionAndResizeChildren: ->
    @_takeItemSpacing()
    super
    @_placeItemGrips()

  _takeItemSpacing: ->
    spacing = WorldWdgt.theme.documentItemSpacing
    @_writePlaneMargin spacing, (if @_keepsTheGripsRoom() then WorldWdgt.theme.frameBorderWidth else spacing)
    @extraPadding = 0
    @contents?.padding = spacing

  # content set into me stands at my margin, which I take first: my constructor sets my opening
  # paragraph before any arrange of mine has run (VerticalStackViewportWdgt)
  setContents: (aWdgt) ->
    @_takeItemSpacing()
    super aWdgt

  # THE GAP between two consecutive items on my page, asked through my plane by my stack
  # (VerticalStackPanelWdgt.interElementGap) at every measure and arrange: the theme's item spacing,
  # the same as my margin. Read from the theme at every ask and kept nowhere.
  interElementGapOfPlane: (plane) ->
    return undefined unless @isMyContentsPanel plane
    WorldWdgt.theme.documentItemSpacing

  # THE ITEM SHAPE `text`, standing on my page, wears, asked through my plane (the stack:
  # VerticalStackPanelWdgt.itemShapeOfContainedText) by the text itself, at every measure, paint and
  # point mapping (StringWdgt's THE ITEM SHAPE, which also says which texts can wear one): a block
  # filled rounded at documentItemCornerRadius, its text standing documentItemHorizontalPadding in
  # from the block's sides and documentItemVerticalPadding from its top and bottom. While my page is
  # edited, a text that is an item of my page has its grip's bar joined to its left side, so its two
  # left corners are square, as the bar's facing ones are (_standGripBeside): the two read as one
  # block. Read from the theme and my mode at every ask and kept nowhere, so a document laid out in a
  # world wears that world's, and a flip of my mode re-shapes my texts as it re-flows them.
  itemShapeOfTextOnPlane: (plane, text) ->
    return undefined unless @isMyContentsPanel plane
    theme = WorldWdgt.theme
    r = theme.documentItemCornerRadius
    cornerRadii: if @_gripJoins text then [0, r, r, 0] else [r, r, r, r]
    inset: new Point theme.documentItemHorizontalPadding, theme.documentItemVerticalPadding

  # Does `item`'s grip's bar JOIN it, its facing corners square, as the item's are? While my page is
  # edited, beside each item of my page that is dressed as a block (a text wearing my item shape); an
  # item that is no block (a clock, a picture) has a bar standing alone beside it.
  _gripJoins: (item) ->
    @_pageIsEdited() and @_isAnItemOfMyPage item

  # MY PARAGRAPHS MOVE BY A GRIP, NOT BY A DRAG. I place my paragraphs, so a drag that starts on one
  # is the paragraph's own: it selects in it (its edit opening, StringWdgt.beginDragSelection), and a
  # finger's plain drag scrolls me. Lifting one is its grip's gesture (ItemGripWdgt). Asked by my
  # plane of what a press met there (VerticalStackPanelWdgt.takesNoDragThrough, the grab funnel's
  # question of a holder): every text declared selectable on my page, the paragraphs I build
  # (getNormalParagraph); never a template, which a drag copies (the Templates window's items), and
  # nothing that is not text, which a drag still lifts (as its grip does). In view mode my content gives up nothing
  # anyway (Widget.grabsToParentWhenDragged), so the answer is the same in either mode.
  takesNoDragThroughItemOnPlane: (plane, item) ->
    @isMyContentsPanel(plane) and item.isSelectable is true and not item.isTemplate

  # THE ROOM FOR THE GRIPS: while my page is edited and holds an item, my plane keeps a room on its left as wide as a
  # band's strip (barStripThickness), where each item's grip stands in the strip's own column: past the frame border's
  # width my left margin narrows to (_takeItemSpacing), a strip cell wide (barIconSize, which the 44 rule holds), then
  # a seam the strip's rule wide. My items stand right of it, where a docked toolbar's first tool starts. A page in
  # view mode keeps none, and none does a page whose every item is a template (the Templates window's, each copied by
  # a drag): no grip would ever stand there. Asked through my plane (VerticalStackPanelWdgt._leftPadding) at every
  # measure and arrange, like my item gap, and kept nowhere, so a flip of my window's mode, or a page's first item
  # arriving or its last leaving, re-flows my page at the next arrange.
  leftPaddingOfPlane: (plane) ->
    return undefined unless @isMyContentsPanel(plane) and @_keepsTheGripsRoom()
    WorldWdgt.theme.barStripThickness

  _keepsTheGripsRoom: ->
    @_pageIsEdited() and @contents.children.some (item) => @_isAnItemOfMyPage item

  _pageIsEdited: ->
    @contents? and not @contents.sitsInViewModeContent()

  # AN ITEM OF MY PAGE, the rows a grip lifts while my page is edited: whatever my page lays out (never a caret, a
  # handle or a grip, all layout-inert, nor a drop slot or an adder, LayoutElementAdderOrDropletWdgt), text or not, but
  # no template (a drag copies one). A hidden item is still one: it keeps its place and my room.
  _isAnItemOfMyPage: (item) ->
    not item.isLayoutInert?() and not item.isLayoutAdderOrDroplet?() and not item.isTemplate

  # An item of my page SHOWN OR HIDDEN (Widget.hide / show, told through my plane: VerticalStackPanelWdgt.
  # _reactToChildShownOrHidden): its grip shows or hides with it (ItemGripWdgt.showAsMyItemShows). Pixels only: a hide
  # moves no layout, so the grip stays where it stands, beside its item, which has not moved either.
  noteItemShownOrHidden: (plane, item) ->
    return unless @isMyContentsPanel plane
    for each in plane.children when each.isItemGrip?() and each.item is item
      each.showAsMyItemShows()
    return

  # MY ITEMS' GRIPS, placed at every arrange of mine, which every move of my items, an item arriving on my page or
  # leaving it and a flip of my window's mode all run: while my page is edited, each item on it has ONE grip standing
  # in my page's room (_standGripBeside); in view mode, none. A hidden item keeps its place, my room and its grip,
  # hidden with it (ItemGripWdgt.showAsMyItemShows): hidden, it looks as gone as one filed to the bin. A grip whose item
  # has left my page goes. Each is found among my plane's children by the item it lifts, never kept in a field, so
  # nothing of them outlives them or is saved; added during my arrange, a grip is free-floating and inert, and moves no
  # layout (Widget._invalidateLayout).
  _placeItemGrips: ->
    plane = @contents
    return unless plane?
    items = if @_pageIsEdited() then (item for item in plane.children when @_isAnItemOfMyPage item) else []
    gripOf = @_gripsToKeepOn plane, new Set items
    for item in items
      grip = gripOf.get item
      unless grip?
        grip = new ItemGripWdgt
        plane._addNoSettle grip
      @_standGripBeside grip, item

  # The grips on my plane to keep, by the item each lifts: one for each item that has one (`withAGrip`); every other one
  # goes (its item gone from my page, or a second beside the same item).
  _gripsToKeepOn: (plane, withAGrip) ->
    gripOf = new Map
    for each in plane.children.slice() when each.isItemGrip?()
      if withAGrip.has(each.item) and not gripOf.has each.item
        gripOf.set each.item, each
      else
        each._fullDestroyNoSettle()
    gripOf

  # A grip in my page's room, in the strip's column: its BAR from my plane box's left edge (my narrowed left margin
  # in), a strip cell wide (barIconSize), as tall as its item and level with it, joining it where the item is a
  # block (_gripJoins); its MARK's middle level with the LOWER of the middle of the item's first line -- a text's,
  # read off the text's own geometry (the top of its first line's box, StringWdgt.slotCoordinates, in the plane they
  # both stand in), whatever its padding and alignment -- and the middle of the item's top cell, the top of the item
  # a cell tall (the whole item, when shorter). So a one-line text's mark stands by its line, a taller text's no
  # higher than the first cell of its bar, a large first line's by that line, and a clock's by its top.
  _standGripBeside: (grip, item) ->
    cell = WorldWdgt.theme.barIconSize
    cellMiddle = item.top() + Math.floor (Math.min item.height(), cell) / 2
    lineMiddle = if item.slotCoordinates? and item.linePitch?
      (item.slotCoordinates 0).y + Math.floor (item.linePitch item.fittingFontSize) / 2
    else
      cellMiddle
    left = @contents.left() + @_planeMarginOnLeft()
    bar = new Rectangle left, item.top(), left + cell, item.bottom()
    grip.standBeside item, bar, (Math.max lineMiddle, cellMiddle), (@_gripJoins(item) and item.wearsAnItemShape?() is true)

  # A COPY of me holds none of my grips (a copy leaves them out: ItemGripWdgt.isLeftOutOfCopiesAndSaves), and it is
  # made laid out, so no arrange of mine would come to stand them: I schedule my re-layout, which does, as a restored
  # viewport schedules its own (ViewportWdgt._afterDeserialization), which places them after a load.
  _reactToBeingCopied: ->
    super
    @_scheduleRelayoutRespectingPhase()

  makeAllContentIntoTemplates: ->
    childrenNotHandlesNorCarets = @childrenNotHandlesNorCarets @contents

    for w in childrenNotHandlesNorCarets
      w.isTemplate = true

  addNormalParagraph: (text) ->
    paragraph = @getNormalParagraph text
    @add paragraph
    return paragraph

  # a DIVIDER: an empty paragraph with a header line -- one line tall, so on my page an item one
  # line plus its padding tall, its rule running through the middle of that line from 5 px past
  # the (empty) text to the end of the item's text area (StringWdgt._drawHeaderUnderline)
  addDivider: ->
    divider = @getNormalParagraph ""
    divider.toggleHeaderLine()
    @add divider
    return divider

  # the standard centred 22 px title line of the info documents (InfoDocs' shared header, the
  # welcome doc's sections), on the document role's line height scaled to its size (33 px lines)
  addTitle: (text) ->
    title = @getNormalParagraph text
    title.alignCenter()
    title.setFontSize 22
    @add title
    return title

  # a bold section heading at the running text size (the templates window's
  # section labels)
  addSectionHeading: (text) ->
    heading = @getNormalParagraph text
    heading.setBold true
    @add heading
    return heading

  addIndentedText: (text)->
    indentedText = @getNormalParagraph text
    indentedText._applyExtent new Point Math.round(92*@width()/100), 335
    @add indentedText
    indentedText._contentStackSpec.setAlignmentToRight()
    return indentedText

  addBulletPoint: (text) ->
    bulletPoint = @addIndentedText "• " + text
    return bulletPoint

  addCodeBlock: (text) ->
    codeBlock = @addIndentedText "a code block with\n  some example\n    code in here"
    codeBlock.setFontName codeBlock.monoFontStack
    @add codeBlock
    return codeBlock

  addSpacer: (numberOfLines = 1) ->
    spacer = @getNormalParagraph "\n".repeat(Math.max 0, numberOfLines - 1)
    spacer.isEditable = true
    spacer.enableSelecting()
    @add spacer
    return spacer
