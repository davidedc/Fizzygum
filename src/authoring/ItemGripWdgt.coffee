# THE GRIP that lifts an item of a document being edited: a paragraph, a clock, a picture, a list, a
# drawing. The document stands one of us beside each item of its page, in the room it keeps on the page's
# left while it is edited (leftPaddingOfPlane), level with the item's first line (a text's) or its top:
# we come with edit mode and go with it, and follow our items as they move (DocumentViewportWdgt.
# _placeItemGrips, re-read at every arrange of the document). Every row of the page moves the same way, by
# its grip, whatever a drag on the item itself means: a paragraph's selects in it (the document takes no
# drag through it, DocumentViewportWdgt.takesNoDragThroughItemOnPlane), a list's scrolls it, a drawing's
# paints, and an item whose drag means nothing else (a clock) still lifts on it too.
#   - a drag from me lifts my item, carried with the pointer where it took hold of me, and drops it where
#     it is let go, as a drag lifts any loose widget (findRootForGrab answers my item; the hand's lift
#     ends any edit, and my item, off the page, takes me with it);
#   - a finger's drag is mine at once, with no hold, as on any chrome that owns the drags starting on
#     it, so the pane I stand in does not scroll under it;
#   - pressing me keeps an edit in progress (I am editor chrome, as a toolbar is), so a click on me moves
#     no caret and no focus;
#   - I am the minimum target square (the 44 rule) and wear six dots in my middle
#     (ItemGripIconAppearance), in the theme's grip ink, darker while the pointer rests on me or a
#     press on me stands;
#   - I am the edit's chrome, no part of the document: no layout counts me, and a copy or a save of the
#     document leaves me out.
class ItemGripWdgt extends Widget

  # the item a drag from me lifts, beside which my document stands me (standBeside)
  item: undefined

  #: initialization

  constructor: ->
    super()
    @appearance = @createAppearance()
    side = WorldWdgt.theme.minimumTargetSize
    @__commitExtent new Point side, side

  createAppearance: -> new ItemGripIconAppearance @

  #: drag and drop

  # what a drag from me lifts: my item, never me
  findRootForGrab: ->
    @item

  # a finger's drag on me is mine at once, with no hold (ActivePointerWdgt._touchPressArmsAtOnce)
  ownsDragsStartingOnMe: -> true

  #: layout

  # stand beside `anItem`, at `topLeft` (my document's page computes where): public, my document
  # places me as it places its items
  standBeside: (anItem, topLeft) ->
    @item = anItem
    @_applyMoveTo topLeft
    @showAsMyItemShows()

  # I show exactly while my item shows: a hidden item keeps its place on the page and looks as gone as one in
  # the bin, which six dots beside it would deny. Asked as I am stood and as my item is shown or hidden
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

  # my ink, read as I am painted (ItemGripIconAppearance): darker while the pointer rests on me or a
  # press on me stands
  _gripInk: ->
    theme = WorldWdgt.theme
    if world.hand.pressesOn(@) or world.hand.restsOn(@) then theme.itemGripActiveInk else theme.itemGripInk

  #: notifications

  # The hand's answers about me may have moved (ActivePointerWdgt._tellPointerStateChanged): my ink is
  # read from them as I am painted, so I repaint.
  notePointerStateChanged: ->
    @_changed()
