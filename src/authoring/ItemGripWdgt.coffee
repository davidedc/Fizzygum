# THE GRIP that lifts an item of a document being edited: a paragraph, a clock, a picture, a list, a
# drawing. The document stands one of us beside each item of its page, in the room it keeps on the page's
# left while it is edited (leftPaddingOfPlane): the band strip's column, so the grips run down the page
# under a docked toolbar's strip. We come with edit mode and go with it, and follow our items as they move
# (DocumentViewportWdgt._placeItemGrips, re-read at every arrange of the document). Every row of the page
# moves the same way, by its grip, whatever a drag on the item itself means: a paragraph's selects in it
# (the document takes no drag through it, DocumentViewportWdgt.takesNoDragThroughItemOnPlane), a list's
# scrolls it, a drawing's paints, and an item whose drag means nothing else (a clock) still lifts on it too.
#   - a drag from me lifts my item, carried with the pointer where it took hold of me, and drops it where
#     it is let go, as a drag lifts any loose widget (findRootForGrab answers my item; the hand's lift
#     ends any edit, and my item, off the page, takes me with it);
#   - a finger's drag is mine at once, with no hold, as on any chrome that owns the drags starting on
#     it, so the pane I stand in does not scroll under it;
#   - pressing me keeps an edit in progress (I am editor chrome, as a toolbar is), so a click on me moves
#     no caret and no focus;
#   - I wear a BAR as tall as my item and the strip's grip dots on it (ItemGripAppearance): beside a text,
#     the bar and the text's block read as one block, a seam of the page between them; the bar darkens
#     while the pointer rests on me and again while a press on me stands. My box holds the bar and a
#     strip cell centred on the dots, so I am never a smaller target than the minimum (the 44 rule);
#   - I am the edit's chrome, no part of the document: no layout counts me, and a copy or a save of the
#     document leaves me out.
class ItemGripWdgt extends Widget

  # the item a drag from me lifts, beside which my document stands me (standBeside)
  item: undefined
  # where my look stands in me, in my own coordinates, as my document last stood me (standBeside): my
  # bar, the middle of my mark, and whether my bar joins my item's block (its facing corners square)
  barInMe: undefined
  markMiddleInMe: undefined
  joinsItem: false

  #: initialization

  constructor: ->
    super()
    @appearance = @createAppearance()
    side = WorldWdgt.theme.minimumTargetSize
    @__commitExtent new Point side, side

  createAppearance: -> new ItemGripAppearance @

  #: drag and drop

  # what a drag from me lifts: my item, never me
  findRootForGrab: ->
    @item

  # a finger's drag on me is mine at once, with no hold (ActivePointerWdgt._touchPressArmsAtOnce)
  ownsDragsStartingOnMe: -> true

  #: layout

  # stand beside `anItem`: my BAR at `bar` (in the plane my item and I stand in), my mark's middle at
  # `markMiddle` down it, my bar joining my item's block or not (`joinsItem`) -- my document's page
  # computes all three (DocumentViewportWdgt._standGripBeside). My box is the bar and the strip cell
  # centred on my mark, together: public, my document places me as it places its items.
  standBeside: (anItem, bar, markMiddle, joinsItem) ->
    @item = anItem
    cell = WorldWdgt.theme.barIconSize
    cellTop = markMiddle - Math.floor cell / 2
    box = bar.merge new Rectangle bar.left(), cellTop, bar.left() + cell, cellTop + cell
    barInMe = bar.translateBy box.origin.neg()
    markMiddleInMe = markMiddle - box.top()
    unless barInMe.equals(@barInMe) and markMiddleInMe is @markMiddleInMe and joinsItem is @joinsItem
      @barInMe = barInMe
      @markMiddleInMe = markMiddleInMe
      @joinsItem = joinsItem
      @_changed()
    @_applyBounds box
    @showAsMyItemShows()

  # I show exactly while my item shows: a hidden item keeps its place on the page and looks as gone as one in
  # the bin, which a grip beside it would deny. Asked as I am stood and as my item is shown or hidden
  # (DocumentViewportWdgt.noteItemShownOrHidden).
  showAsMyItemShows: ->
    if @item.isVisible then @show() else @hide()

  isLayoutInert: -> true

  #: structure

  # what I am, asked by my document as it finds me among its page's children
  isItemGrip: -> true

  skipsAddShadowManagement: -> true

  # editor chrome: pressing me keeps an edit in progress, and its caret
  excludedFromEditorFocusTracking: -> true

  #: copying and serialization

  isLeftOutOfCopiesAndSaves: -> true

  #: drawing

  # the pointer states my bar shows, read as I am painted (ItemGripAppearance): a press on me stands, or
  # the pointer rests on me
  _showsPress: ->
    world.hand.pressesOn @

  _showsHover: ->
    world.hand.restsOn @

  #: notifications

  # The hand's answers about me may have moved (ActivePointerWdgt._tellPointerStateChanged): my bar's
  # tone is read from them as I am painted, so I repaint.
  notePointerStateChanged: ->
    @_changed()
