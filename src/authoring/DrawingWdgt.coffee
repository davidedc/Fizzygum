# The framed DRAWING citizen, the Drawings Maker (Frame-model plan §5.D, owner decision D2): a
# drawing IS its window, with paint as its EDIT MODE (the provenance
# note's "Paint program + Image widget should use the same editing pattern as
# Text editor + Text widget"). Kind name + icon + toolbars + the
# paintable payload on the GenericPanelWdgt family base -- close policy, reset
# guard and title inherit; the changed-check is mine: a drawing is changed once
# anything is painted on it (hasStartingContentBeenChangedByUser).
#
# The payload is a PANE (DrawingViewportWdgt) holding one PAGE, the paint
# APPARATUS -- a StretchableWidgetContainerWdgt over a StretchableCanvasWdgt, which
# takes the strokes laid on it -- at the drawing's own size, scrolled when my
# window is smaller and never scaled to it. The two sizes are stated here: a fresh
# drawing's, and the window my one funnel opens it in (openInWindowAt), which shows
# that drawing whole. A page that leaves the pane leaves a fresh one behind
# (_reactToChildRemovedInViewport), and a drawing that leaves its page, destroyed or
# carried away, a fresh drawing (StretchableCanvasWdgt.freshPageOfMyKind). There is no bitmap loader: a load-image-file
# flow, when one is built, decides where a loader lives (docs/BACKLOG.md).

class DrawingWdgt extends GenericPanelWdgt

  # THE TWO SIZES: a fresh drawing's, in pixels (its page's, which lays its canvas at 1:1), and the
  # window my funnel opens around it, in which that drawing, its pane's margin, the room I keep round
  # my pane, my docked toolbox and colour band and my chrome all fit, so a fresh drawing opens shown
  # whole; and tall enough that every stock cell of my toolbox shows, none behind the overflow chevron (its
  # fifteen, two across, take eight rows, a slot left for one tool made here). Methods, never class-level Points: a class constant may
  # not name another class.
  @freshDrawingExtent: ->
    new Point 542, 441

  @windowExtent: ->
    new Point 680, 666

  # MY ONE FUNNEL: a fresh Drawings Maker in a window at my window extent, its top left at
  # `position`. Answers what WorldWdgt.openFrameWith answers, the window, which is me: I am my
  # window. Every opener of a fresh drawing comes through here (FizzyPaintApp, the demo menu), a program's too.
  # scripting API
  @openInWindowAt: (position) ->
    world.openFrameWith (new DrawingWdgt), DrawingWdgt.windowExtent(), position

  #: printing

  colloquialName: ->
    "Drawings Maker"

  #: shortcuts

  representativeIcon: ->
    new SprayCanIconWdgt

  #: docking

  # the toolbars the frame docks in its edge slots (§5.C), each at its own side: the toolbox down the
  # left (the tool) and the colour band along the bottom (the ink and the pen's size step)
  _toolbarClasses: ->
    [PaintToolbarWdgt, PaintColorsToolbarWdgt]

  #: initialization

  # MY PAYLOAD: my pane holding a fresh page, the drawing's margin in from the pane's plane on every
  # side (the content padding the pane is given, which scrolls with the drawing)
  _makeStartingPayload: ->
    pane = new DrawingViewportWdgt
    pane.setContents @_makeStartingPage(), WorldWdgt.theme.drawingPaneMargin
    pane

  # A FRESH PAGE, at a fresh drawing's extent: the paint apparatus, a page over a fresh drawing
  # (StretchableCanvasWdgt), built for my payload and for my pane once its page leaves it
  # (_reactToChildRemovedInViewport). It refuses drops itself: a drop on the drawing reaches the drawing,
  # which stamps it.
  _makeStartingPage: ->
    container = new StretchableWidgetContainerWdgt new StretchableCanvasWdgt
    container.disableDrops()
    container._applyExtent DrawingWdgt.freshDrawingExtent()
    container

  #: testing

  # WHETHER A PERSON CHANGED MY DRAWING, the question my close asks before it lets me go
  # (MakerDocumentWdgt._closeFromFrameBarWhenSaveOrAsk): is anything painted on it
  # (StretchableCanvasWdgt.anythingPaintedYet), asked of the drawing my pane shows
  # (DrawingViewportWdgt.drawingCanvas)?
  hasStartingContentBeenChangedByUser: ->
    !!@contents?.drawingCanvas?()?.anythingPaintedYet

  #: editing

  # MY OWN SUBJECT FOR MY TOOLS: my drawing, the canvas my pane shows (DrawingViewportWdgt.drawingCanvas). A tool
  # docked on me acts on it while the editor focus stands outside my reach (WorldWdgt.editableEditorFocus): my
  # toolbox's Undo and Redo act on my drawing's history whichever window holds the focus.
  subjectForToolsWithNoFocusInReach: ->
    @contents?.drawingCanvas?()

  #: accessing

  # MY WORKPIECE (FrameWdgt.workpiece, which a program calls): the drawing, where a drawing's calls live (its strokes,
  # its undo, its extent) -- my payload is the pane that scrolls it (DrawingViewportWdgt.drawingCanvas)
  _myWorkpiece: ->
    @contents.drawingCanvas()

  #: structure

  # A DRAWINGS MAKER ALWAYS HAS A DRAWING. When my page leaves my pane alive -- the dev hierarchy's
  # "Pick up" or "Delete" of it, re-homing it to the hand or the bin -- my pane's plane relays the
  # departure here (ScrolledPaneWdgt._reactToChildRemoved, the bin's relay), and I put a fresh page in
  # my pane, as my window builds a fresh payload when its payload leaves it
  # (FrameWdgt._reactToChildRemoved). Alive or destroyed alike, as a window's content and a page's drawing:
  # a page destroyed alone (the dev "Destroy") is a page lost. Inside the departure's settle, so through my
  # pane's non-settling core. The child that leaves my pane's plane is my page, or the transform island a
  # rotation wrapped it in where it stood, which a "Pick up" or "Delete" of the page carries away whole
  # (Widget._enclosingIslandFigure); my pane says whether a figure shows a page, either way
  # (DrawingViewportWdgt.pageInFigure), as it says which page it shows. The question is asked of the
  # child itself: no page is remembered here, and by the time the relay arrives the child has left the
  # plane. Never for:
  #   - a page that left a plane being emptied (isBeingEmptied, asked of the widget the page left, as every
  #     holder asks it): my teardown's, my pane's or my plane's, or a setContents replacing the page --
  #     a page built into a plane emptying itself destroy by destroy would never let it end;
  #   - a child that shows no page, a page still under my pane (wrapped where it stands: the island
  #     takes my page's place on the plane before my page moves into it, so the plane hears my page
  #     leave once it stands in the island), or a pane that still holds a page.
  # MY OWN SUBJECT goes with my page, a fresh page put in its place: the drawing my
  # tools act on while the focus stands outside my reach (subjectForToolsWithNoFocusInReach) is another drawing,
  # with no history, or no drawing at all, while the focus may stand where it stood. So the world hears, once for
  # the departure, that what an undo would do has changed. My payload rebuilt changes it too
  # (_resetToDefaultContents).
  _reactToChildRemovedInViewport: (child) ->
    pane = @contents
    return unless pane?.pageInFigure? and pane.pageInFigure(child)?
    return if pane.contents.isBeingEmptied()
    return if pane.isAncestorOf(child) or pane.drawingPage()?
    pane._holdPageNoSettle @_makeStartingPage()
    world.noteUndoAnswersChanged()

  # MY PAYLOAD REBUILT: my pane left me, alive or destroyed, and I built a fresh one of my kind
  # (MakerDocumentWdgt._resetToDefaultContents, reached only from the departure FrameWdgt._reactToChildRemoved
  # hears while I stand). My own subject is the fresh pane's drawing now, with no history, while the focus may
  # stand where it stood: the world hears that what an undo would do has changed.
  _resetToDefaultContents: ->
    super
    world.noteUndoAnswersChanged()

  #: docking

  # BORN PAINTING. The toolbars my frame docks make me adopt WHAT THE PERSON HOLDS as they arrive
  # (ToolbarWdgt.noteDockedOn), piece by piece: open a drawing while holding the spray and red, and it
  # hands you the spray and red. An EMPTY hand falls back to the pencil, because a new drawing must
  # always be immediately paintable -- and that fallback is THIS drawing's birth choice, held by me
  # alone: it puts nothing in the person's hand, so a hand deliberately emptied stays empty everywhere
  # else. (The person always holds an ink and a size step, so those need no fallback.) The birth
  # choice comes with my TOOLBOX (PaintToolbarWdgt, the toolbar choosing the tool), so it is held only
  # by a call that docks my toolbox, missing as the call begins: at my birth, at a payload reset that
  # finds my own toolbox gone (floated away, or emptied of its toolbar), and from the "Toolbar" row of
  # my menu while it is missing. Any other call -- one docking my colour band alone (the row bringing it
  # back, a reset finding it gone and my toolbox docked), or one docking nothing -- leaves my tool as it
  # is, an empty hand included.
  _buildDockedToolbarsNoSettle: (side) ->
    docksMyToolbox = PaintToolbarWdgt in @_missingToolbarClasses()
    super
    # public-call-sanctioned: holdDrawingChoice is the holder's one write (FrameWdgt), settle-free and
    # touching no geometry; this birth choice is exactly that write
    @holdDrawingChoice "tool", "PencilMarkWdgt" if docksMyToolbox and !@heldDrawingChoice("tool")?
    return
