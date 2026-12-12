# THE DRAW MAKER'S PANE (ImageWdgt's payload): the viewport a Drawings Maker holds as its content,
# showing its one PAGE -- the drawing's stretchable container, its canvas and the glass over it -- at
# the drawing's own size. A window smaller than the drawing scrolls it, one larger shows it whole with
# my fill around it: the window's size never scales the picture. The page stands drawingPaneMargin in
# from my plane's top left, the content padding setContents is given, so that margin scrolls with the
# drawing; around it shows my fill (_defaultPaneFill: the window body's paper, the content-editing tone
# while my window is edited), and the window keeps its room round me as every Maker does round its
# content (wantsWindowRoom).
#   I state my shape ONCE, in drawingPage and drawingCanvas (seeing my page through the transform island
# a rotation wraps it in where it stands, pageInFigure): my Maker's close-ask, its fresh page when mine
# leaves, my drop route and my mode read it there. Every point of me my drawing does not cover is my
# drawing's room, as a window's page gutter is its page's: while I show a page that is not collapsed, a
# payload released there goes to the drawing first, by the drawing's own drop rules
# (receiverOfDropsAroundMe: its canvas stamps what it takes). My mode is the one my window answers with,
# and my page's and its canvas's follow it: my menu carries the editing lock rows, which flip it as my
# window's edit toggle does, and my page's own rows hand their flip to me.

class DrawingViewportWdgt extends ViewportWdgt

  # a drawing's size IS its content: cropping it would hide part of the picture with no cue (see
  # ViewportWdgt.offersScrollPolicyToggle)
  offersScrollPolicyToggle: false

  #: printing

  colloquialName: ->
    "drawing"

  #: colour roles

  # My look in view mode, read as I and my plane (which wears my pane's look) are painted: the window
  # body's paper around the drawing -- in edit mode the theme's content-editing tone
  # (ViewportWdgt._paneFill), so the room round the drawing shows where my pane ends. The drawing's
  # edge is its canvas's own border, while it keeps it (crossesItsDrawingsBorder).
  _defaultPaneFill: ->
    WorldWdgt.theme.windowBodyFill

  #: structure

  # A window holding me keeps the theme's room (windowPageGutter) round me on every side and between
  # me and each band it docks, as round a page, while I stay its PANE (no wantsWindowPageGutter): a
  # drop in that room is stamped on my drawing (dropReceiverForPointsOnMyBody). Asked by that window
  # at every measure and arrange (FrameWdgt._keepsRoomRoundMyContent), through ?().
  wantsWindowRoom: -> true

  # DO I CROSS MY DRAWING'S BORDER? While I stand in my window's room (Widget.standsInWindowPageGutter)
  # and my drawing overflows me both ways (both my bars show, _scrollAxisOverflows), my edges cut it
  # on every side, and a border along the sides that scroll into view would read as the drawing's end:
  # then its canvas and its glass draw none (StretchableCanvasWdgt.keepsItsBorder). With one bar or
  # none, a drawing shown whole along an axis keeps its border, its edge against my fill.
  crossesItsDrawingsBorder: ->
    @standsInWindowPageGutter() and @hBar? and @vBar? and
      @_scrollAxisOverflows(@hBar) and @_scrollAxisOverflows(@vBar)

  # MY PAGE: the page one of my plane's figures shows (pageInFigure), or undefined while I hold none.
  # PUBLIC: my Maker asks it (ImageWdgt), and so does my page, to know that I am the pane showing it
  # (StretchableWidgetContainerWdgt._paneShowingMeAsItsPage).
  drawingPage: ->
    return undefined unless @contents?
    for figure in @contents.childrenNotHandlesNorCarets()
      page = @pageInFigure figure
      return page  if page?
    undefined

  # THE PAGE A FIGURE OF MY PLANE SHOWS: the figure itself when it is a drawing's page -- it answers
  # setRatio, the stretchable container's ratio lock -- or the page inside the transform island(s)
  # wrapping it where it stands (a rotation's, Widget._materializeSugarIslandNoSettle), seen through them
  # the way a policy question sees a figure's real class (Widget._dropPolicyProxy); else undefined.
  # PUBLIC: my Maker asks it of the figure that leaves my plane, whether that figure is my page or holds
  # it (ImageWdgt._reactToChildRemovedInViewport).
  pageInFigure: (figure) ->
    content = figure._dropPolicyProxy()
    content  if content.setRatio?

  # MY DRAWING: my page's canvas, the one whose painting my Maker's close asks about. A program reaches it by my
  # window's workpiece (FrameWdgt.workpiece, through ImageWdgt._myWorkpiece), which reads it here.
  drawingCanvas: ->
    @drawingPage()?.contents

  # A FRESH PAGE PUT INTO ME inside a settle already open: my Maker's, as the page I held leaves me
  # (ImageWdgt._reactToChildRemovedInViewport). It takes each step setContents takes for the content it
  # is handed: my plane moves to my top left, my scroll goes back to the origin, and the page stands my
  # margin and my extra padding in from my top left; the add rides the open settle, which re-fits me
  # (the invalidation standing for setContents' own re-fit). Two of setContents' steps do not apply:
  # my extra padding stays the one my Maker set me up with, and what my plane still holds stays,
  # since it is no construction scaffold but what a person put there. The page takes my mode first,
  # through its own core while it still stands alone, so the flip reaches the page and its canvas and
  # nothing else, as a container's fresh page takes the container's
  # (StretchableWidgetContainerWdgt._reactToChildRemoved). In view mode my plane holds what it holds
  # locked (Widget._disableDragsDropsAndEditingNoSettle), so it holds this page locked too.
  _holdPageNoSettle: (page) ->
    page._disableDragsDropsAndEditingNoSettle() unless @dragsDropsAndEditingEnabled
    @contents._applyMoveTo @position()
    @_writeScrollOffset 0, 0
    page._applyMoveTo @position().add @planeMargin + @extraPadding
    page.lockToPanels() unless @contents.dragsDropsAndEditingEnabled
    @contents._addNoSettle page
    @_invalidateLayout()

  #: edit mode

  # MY FLIP REACHES MY PAGE. My mode is the one my window answers with (FrameWdgt.isInEditMode asks
  # its content), and my page's and its canvas's follow it, as a page's do where it is its window's
  # content and the window's toggle flips the page's own core: a viewport's core flips me, my plane
  # and my window's bar, and locks or unlocks what my plane holds (ViewportWdgt's cores), and then my
  # page's own core flips the page and its canvas. My page is asked even when my flag already holds the
  # mode asked, so a toggle brings back a page whose mode stands apart from mine. A toggle raised on my
  # page reaches me first (StretchableWidgetContainerWdgt._paneShowingMeAsItsPage): by the time I ask
  # it, my flag already holds the mode it asked for, so it acts on itself and hands nothing back.
  _enableDragsDropsAndEditingNoSettle: ->
    super()
    @drawingPage()?._enableDragsDropsAndEditingNoSettle()

  _disableDragsDropsAndEditingNoSettle: ->
    super()
    @drawingPage()?._disableDragsDropsAndEditingNoSettle()

  #: drag and drop

  # THE RECEIVER OF DROPS AROUND MY DRAWING: my page's own, its canvas, which stamps what it takes
  # (StretchableWidgetContainerWdgt.receiverOfDropsAroundMe), or undefined while I hold no page or my
  # page is collapsed. Asked through ?() by my plane for its body
  # (ScrolledPaneWdgt.dropReceiverForPointsOnMyBody) and by me for mine (below), so a payload released
  # anywhere in me beside the drawing is stamped on it, moved first inside the drawing's visible box
  # (Widget._takeInAsDropped, `keptInside`), as one released in a window's page gutter is.
  receiverOfDropsAroundMe: ->
    page = @drawingPage()
    return undefined if !page? or page.collapsed
    page.receiverOfDropsAroundMe?()

  # WHO RECEIVES A DROP ON MY BODY (ViewportWdgt.dropReceiverForPointsOnMyBody says who asks): my
  # drawing's receiver, never my plane -- the room around my drawing is the drawing's. A window holding
  # me as its pane asks me the same for its own body (FrameWdgt.dropReceiverForPointsOnMyBody).
  dropReceiverForPointsOnMyBody: ->
    @receiverOfDropsAroundMe()

  #: menus

  # my rows, then the editing lock rows (Widget._addEditingLockMenuEntries), which lock what my plane
  # holds and flip my mode: the mode my window answers with (FrameWdgt.isInEditMode asks its content),
  # so a row flips my drawing exactly as the window's edit toggle does, my page included (my edit mode
  # cores above)
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super

    if @contents?
      childrenNotHandlesNorCarets = @childrenNotHandlesNorCarets @contents

    @_addEditingLockMenuEntries menu, childrenNotHandlesNorCarets
