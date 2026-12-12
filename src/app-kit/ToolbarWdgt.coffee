# The ONE shared toolbar construction (Frame-model plan §5.C): a scrollable
# strip of tool thumbnails -- a ViewportWdgt wrapping a ToolPanelWdgt grid.
# The SAME construction serves both toolbar homes, and in BOTH it is a FrameWdgt's content: FLOATING
# (a window on the desktop, built by the toolbar creator buttons / ToolbarsApp) and DOCKED (a band
# in a host frame's edge slot). The tools inside don't bind to an editor instance, which is exactly
# what lets one construction serve every home.
#
# I ANSWER ONE QUESTION -- WHO I WORK FOR (hostWindow): the window whose edge slot I occupy while I
# am docked, the person while I float (or stand inside a window as its content, which is no dock).
# Each tool resolves its own subject from that answer (hostWindowOf), by its own kind, so a toolbar
# mixing kinds is right by construction:
#   - a PROPERTY tool (bold, an alignment, a font: EditorContentPropertyChangerButtonWdgt) acts on
#     the style the editor focus hands over -- within my host's reach while I am docked, anywhere
#     while I work for the person (WorldWdgt.editorStyleSubject);
#   - a CREATOR (CreatorWdgt) places what its click makes into my host's content, or nowhere when that
#     content takes none, while I am docked; into the topmost window that takes it, else the desktop,
#     while I work for the person;
#   - a DRAWING CHOICE cell (HolderChoiceButtonWdgt: a paint tool, an ink, a pen size) sets its
#     choice of its piece on its HOLDER: my host, else the person.
#
# I HOLD THE ONE REFRESH of my tools' looks (noteToolStatesChanged) and the TWO EDGES a tool's look
# can depend on (_subscribeToWhatMyToolsShow): world -> me (the selection, its style, the mode
# holding it, what an undo would do), delivering the refresh, and world.user -> me (the person's
# drawing choices), delivering the person's change (noteDrawingChoicesOrToolsChanged), which runs the
# refresh. A host window tells me itself when a drawing choice of its own changes
# (FrameWdgt.holdDrawingChoice), I tell myself when I dock or leave, and a code change tells me too
# (_codeChangedNoSettle), since what my tools are can be code.
#
# A subclass is an ITEM LIST (_toolbarItems) and, where they differ, its docking side and its depth
# in cells. The paint toolbox's cells name their tools by KEY: a key is a paint tool CLASS's name, and
# the tools are classes. A subclass whose items stand for KEYS that change under it declares a KEYED
# ROSTER (_rosterKeys, the keys it shows now, in order; _toolbarItemFor, the item for a key;
# _rosterKeyOf, the key an item stands for), and my cells are reconciled to it before my refresh runs
# (_reconcileRosterNoSettle): the paint toolbox's keys are the stock tool classes' and those of each
# tool class made here, so the classes that stand change them, and a code change is where they do.
#
# Colloquial name rides the contents: ToolPanelWdgt.viewportColloquialName
# names the whole strip "toolbar" in hierarchy menus.

class ToolbarWdgt extends ViewportWdgt

  # MY DEFAULT SIDE: which of a host frame's four edge slots my band takes when the host docks
  # me. A per-instance property with a per-TYPE class default, user-adjustable per frame via the
  # band's "Dock" context-menu submenu, which edits the band's own edge spec.
  # FLOATING is not a state this field records: I am a PAYLOAD either way (program ruling C11) --
  # what docks and floats is the frame around me, and dragging its grip onto the desktop is
  # exactly what turns a band into a window.
  dockSide: 'left'

  # MY OWN DEPTH, in cells: how many cells deep my strip is where nothing else says -- the depth a
  # window hugging me gives me (naturalPayloadExtentWithin) and the depth a host docks me at when I
  # arrive with no shape of my own (a Maker's own toolbar, framed fresh). A toolbar that arrives
  # from somewhere docks at the depth it stands at, which its band's edge spec records
  # (EdgeDockLayoutSpec.depthInCells). A per-TYPE class default, like dockSide; undefined: the
  # theme's toolRows (_ownDepthInCells).
  depthInCells: undefined

  # a toolbar strip's scrolling is part of its design — a docked strip that
  # cannot scroll strands its off-edge buttons (see
  # ViewportWdgt.offersScrollPolicyToggle)
  offersScrollPolicyToggle: false

  #: initialization

  constructor: ->
    super new ToolPanelWdgt
    @appearance = @createAppearance()
    @_buildAndConnectChildren()

  # I paint nothing of my own, neither a fill nor a border (one line per edge, visual-design-system
  # §4.1): every home I have is a FrameWdgt's payload -- a docked band's card, a floating
  # toolbar's window -- whose body is my background and whose outline is my edge, so a fill or a
  # border of mine would paint those lines a second time. A press anywhere in my box still lands
  # on me: the base appearance's shape is my whole box.
  createAppearance: -> new SeamRulesAppearance @

  #: docking

  # MY CROSS-AXIS SIZE when docked `depthInCells` cells deep -- the count my band's edge spec
  # recorded as I arrived (EdgeDockLayoutSpec.thicknessGrantedTo hands it to me), or my own depth
  # where it recorded none: width for left/right, height for top/bottom -- what I ask the band to
  # grant me, which the band then wraps in its own chrome. DERIVED from my grid's own cell metrics
  # (ToolPanelWdgt.naturalGridCrossExtent: that many cells, with no padding across them, so a
  # one-row band with its card's two lines is a frame strip's 46) -- the same capability the
  # FLOATING manifestation hugs its payload with, so a band is exactly as deep as its cells need and
  # no pixel constant anywhere says otherwise (owner ruling: one criterion for every toolbar, docked
  # or free). The pixels are answered at every measure and never recorded -- a band records a
  # COUNT -- so a host saved and loaded, or duplicated, lays its band out in the current theme.
  # PURE -- a count, my class's depth and theme dials, never a laid-out size -- because the host's
  # pure measures read it through the band's spec (§6.1 rule 1).
  dockThickness: (depthInCells) ->
    @contents.naturalGridCrossExtent (depthInCells ? @_ownDepthInCells())

  # HOW MANY CELLS DEEP I AM where nothing else says: my class's depth, else the theme's toolRows,
  # and never less than one. What I hand my grid for a depth (dockThickness, the floating hug), so
  # the grid reads no field of mine.
  _ownDepthInCells: ->
    Math.max 1, (@depthInCells ? WorldWdgt.theme.toolRows)

  # THE DEPTH I STAND AT NOW, in cells: the whole cells my shorter side holds, which is what my grid
  # lays across it (ToolPanelWdgt.cellsAcross). A host asks it as I arrive from somewhere, and my
  # band's edge spec records it, so I dock at the depth I floated at (FrameWdgt._edgeDockSpecFor).
  # Asked only while I am docked in no band -- floating, or on the hand: a band lifted out stands at
  # its band's extent and is measured afresh, and a re-side keeps its spec -- so my grid's run is my
  # longer side, never my band's edge (stripRunsVertically). Collapsed I show no grid and answer
  # nothing, and dock at my own depth. It writes nothing: the picture of a dock not yet made asks it
  # at every pointer move of a hold.
  depthInCellsAsIStand: ->
    return undefined if @collapsed
    @contents.cellsAcross Math.min @width(), @height()

  # DOES MY STRIP RUN DOWN, while I am docked? A band's run is a fact of its dock -- the length of the
  # edge it takes (EdgeDockLayoutSpec.runAxis, read off the spec my frame carries, as dockHost reads
  # it) -- never of its box's aspect: a two-cell band down a side, squashed shorter than it is deep by
  # its host's grip, still runs down, its depth across, as my band's thickness already counts it
  # (dockThickness: my depth in cells, no padding across). My grid asks it to know which of its axes
  # is the run (ToolPanelWdgt._layOutOwnContents). undefined while I am docked in no band (floating,
  # or a window's content): the grid then runs along its box's longer side.
  stripRunsVertically: ->
    runAxis = @parent?.layoutSpec?.runAxis?()
    return undefined unless runAxis?
    runAxis is "vertical"

  # THE SHORTEST RUN I STAY USABLE AT, DOCKED: the twin of dockThickness along the band's run -- my
  # grid's one-slot run, where my overflow chevron stands whole (ToolPanelWdgt.shortestUsableRun).
  # The host whose edge slot I occupy asks it of each docked payload, as a capability, so a payload
  # that is no toolbar answers nothing (FrameWdgt.smallestExtentKeepingMyControlsUsable). Pure, like
  # dockThickness.
  shortestDockedRun: ->
    @contents.shortestUsableRun()

  #: testing

  # WHAT I SHOW SAYS WHAT I AM: my tools are my identity, so a frame around me needs no title while I
  # show (FrameWdgt._payloadIdentifiesItself, which adds the "while"), and with nothing to read its
  # bar is free to run down its side (FrameWdgt._runAxis). Not true of every payload: two text panes
  # look alike and only their titles tell them apart, and a menu's rows are commands like mine but
  # its title names the widget they act on, which its rows do not.
  identifiesItself: ->
    true

  #: edit mode

  # I AM THERE FOR EDITING: my tools change the content of the window I work for, so a window that
  # holds an edit mode puts my band away while it views and gives it back when it edits (my band's
  # edge spec asks, EdgeDockLayoutSpec.engagedUnder, as a capability: a payload with no answer -- a
  # docked document -- stands in both modes). Not the question providesAmenitiesForEditing answers,
  # which I answer too, inheriting ViewportWdgt's: that one says a container HOLDS an edit mode, the
  # mode its content's view-only-ness is read against (Widget.sitsInViewModeContent); this one says
  # I am one of the things such a mode is there to show only while it edits.
  isAnAmenityForEditing: ->
    true

  #: event handling

  # Clicking BETWEEN the buttons (the strip/grid background) must not steal the
  # editor focus pointer (world.editorFocusWdgt) from the widget being edited.
  excludedFromEditorFocusTracking: ->
    true

  #: initialization

  # Subclass hook: the toolbar's item list, each item made afresh as I ask (a `new X` inside a
  # method needs no load-order edge: every class is defined by the time a toolbar is built).
  _toolbarItems: ->
    []

  # MY ROSTER, EACH TOOL AT ITS OWN SIZE: a tool whose class states the size it has as a tool (toolExtent:
  # a map pin's, a speech bubble's) is given it before its cell takes it in, so that is the size the cell
  # keeps (GlassBoxBottomWdgt.toolOwnExtent) and a copy leaves at. A tool that states none comes in as it
  # is built. Only my own roster passes here: a widget a person puts into a toolbar comes in at the size
  # the person gave it.
  _rosterAtToolExtents: ->
    for tool in @_toolbarItems()
      tool._applyExtent tool.toolExtent if tool.toolExtent?
      tool

  #: docking

  # ===== who I work for =====

  # The window I work for: the one whose edge slot my frame occupies (FrameWdgt.dockHost), asked of my
  # frame at every asking. undefined: I work for the person -- I float, or my frame is another
  # window's content, which is no dock. Every edge-slot dock ties me, whatever the host holds.
  hostWindow: ->
    @parent?.dockHost?()

  # THE TOOLBAR A WIDGET STANDS IN: found by climbing from it, itself first, to its nearest ancestor
  # that answers whom it works for (hostWindow) -- a capability, so no tool names a toolbar class.
  # undefined when it stands in no toolbar. The one climb: who a tool works for is asked through it
  # (hostWindowOf), and so is who announces what a tool shows through a menu of its own
  # (ChangeFontButtonWdgt._fontsMenuAnnouncer).
  @toolbarOf: (aWidget) ->
    each = aWidget
    while each?
      return each if each.hostWindow?
      each = each.parent
    undefined

  # WHO A TOOL WORKS FOR, the one home every tool asks: the window the toolbar it stands in
  # (toolbarOf) works for (hostWindow). undefined when the tool stands in no toolbar or its toolbar
  # floats: the tool then works for the person.
  @hostWindowOf: (aWidget) ->
    @toolbarOf(aWidget)?.hostWindow()

  #: testing

  # THE PIECES OF A DRAWING CHOICE my tools choose ("tool", "ink", "sizeStep": User
  # .DRAWING_CHOICE_FIELDS), each once, in my tools' order: the pieces my cells name (drawingPiece),
  # whatever else I carry beside them; none for a toolbar of no such cell. A window wearing me then
  # holds its own choice of each (FrameWdgt.heldDrawingChoice), which the drawings in its content
  # paint with.
  drawingPiecesHeld: ->
    pieces = []
    for each in @allChildrenBottomToTop() when each.drawingPiece? and each.drawingPiece not in pieces
      pieces.push each.drawingPiece
    pieces

  # Does `aFrame` WEAR `piece` -- does one of the payloads in its edge slots choose it? Asked by the
  # climb to a drawing's holder of a piece (holderOfDrawingPieceFor), and by a toolbar leaving a window.
  # A frame with no slots wears nothing.
  @wearsDrawingPiece: (aFrame, piece) ->
    (aFrame.dockedPayloads?() ? []).some (each) -> piece in (each.drawingPiecesHeld?() ? [])

  # WHO HOLDS `piece` (User.DRAWING_CHOICE_FIELDS) FOR `aWidget`, a widget standing in some window's
  # content (a drawing's paint surface, CanvasGlassTopWdgt._holderOf; the content a pen size cell's
  # window shows, DrawingSizeButtonWdgt): climbing its ancestors, the first window whose CONTENT it stands
  # in (its contents is the child the climb came up through -- a band is no window's content) and that
  # wears a toolbar choosing that piece (wearsDrawingPiece); none, and the person does. The nearer
  # holder wins: a drawing inside a window wearing a toolbar for a piece follows that window for it,
  # never the hand. A program's way to learn where to hold a choice for a drawing it paints
  # (holdDrawingChoice on the holder answered); a name that is no piece is refused (User.fieldOfDrawingPiece).
  # scripting API
  @holderOfDrawingPieceFor: (aWidget, piece) ->
    User.fieldOfDrawingPiece piece
    cameThrough = aWidget
    holder = aWidget.parent
    while holder?
      return holder if holder.isFrame?() and holder.contents is cameThrough and ToolbarWdgt.wearsDrawingPiece holder, piece
      cameThrough = holder
      holder = holder.parent
    world.user

  #: notifications

  # MY TOOLS' STATES MAY HAVE MOVED: the selection, its style or where it stands moved, an edit
  # mode flipped, or what an undo would do changed (the world's announcement), the person's drawing
  # choices did (the user's, run by noteDrawingChoicesOrToolsChanged), the window I work for changed a
  # drawing choice (FrameWdgt.holdDrawingChoice), code changed (_codeChangedNoSettle), or I changed whom
  # I work for by docking or leaving. LOOKS ONLY: I add, remove and move no cell (only
  # noteDrawingChoicesOrToolsChanged does), so whoever tells me may tell me where it stands, at event
  # time too.
  # Every one of my cells re-derives its look, asking its tool (a tool with no state to show answers
  # nothing and stays at rest), the hidden ones too, so a cell my strip shows later is already right;
  # each cell passes the news on to what shows it through it (a toolbar overflow menu's row). And I
  # pass it on myself, so what shows my tools' subject THROUGH me re-reads it: the rows of my font
  # tool's Fonts menu, which name me as their announcer (ChangeFontButtonWdgt._fontsMenuAnnouncer),
  # ticked by the tool's currentFontName and enabled while it has something to act on.
  # markNonValueChange: what moved is not my value (I have none to deliver).
  noteToolStatesChanged: ->
    for cell in @contents.childrenNotHandlesNorCarets()
      cell.noteItemStateChanged?()
    world.dataflow?.markNonValueChange @
    return

  # THE DRAWING CHOICES OR THE TOOLS CHANGED: the user's announcement, which the world.user -> me edge
  # delivers (_subscribeToWhatMyToolsShow) inside the dataflow drain's settle, a code change, which
  # WorldWdgt.noteCodeChanged runs inside its one settle (_codeChangedNoSettle), and my subscribe, run once
  # as I am made, restored or copied (its marker says where each of those runs). It is here, and nowhere
  # else, that my cells are reconciled to my keys (_rosterKeys, while I declare a keyed roster: the stock
  # tool classes, then each made here; _reconcileRosterNoSettle: equal keys change nothing), so a tool class
  # that came or went has its cell or has none before any look is read; then every look is re-derived
  # (noteToolStatesChanged), the person's choices and the tools' own answers among what my tools read.
  noteDrawingChoicesOrToolsChanged: ->
    @_reconcileRosterNoSettle()  if @_rosterKeys?
    @noteToolStatesChanged()
    return

  # MY KEYED ROSTER RECONCILED, while I declare one (my header): my keyed cells (_keyedCells), in my
  # strip's order, against the keys I show now (_rosterKeys). Equal, nothing changes. Else a cell whose
  # key went is destroyed, a cell whose key stays is KEPT -- the very cell, so what acts on it goes on
  # acting on it: a pinned copy of my overflow chevron's menu acts on a tool's cell wherever my strip
  # now shows it (OverflowChevronButtonWdgt) -- and a key that came gets a cell at its place among them
  # (_keepTheCellsOfStayingKeysNoSettle, _addRosterCellsNoSettle), so my cells end in the keys' order
  # and the next reconcile finds them equal. Then, while I float, the window that hugs me re-hugs me AS
  # I STAND: at my depth (depthInCellsAsIStand: a person who made me deeper keeps that) and running the
  # way I run (ToolPanelWdgt.runsVerticallyIn: a person who laid me wider than tall keeps that), through
  # FrameWdgt._sizeToPayloadNaturalExtentNoSettle, which sizes only a free-floating window, so a cell
  # that came stands in a line of its own when the last is full; docked, my band keeps its depth and my
  # overflow chevron offers what my strip does not show. A core, run only by noteDrawingChoicesOrToolsChanged:
  # inside the dataflow drain's settle, which the person's edge delivers it in, inside a code change's one
  # settle (_codeChangedNoSettle), or where my subscribe runs it as I am made, restored or copied (its
  # marker says where each of those runs) -- never by a look refresh, which any caller may run at event
  # time.
  _reconcileRosterNoSettle: ->
    keys = @_rosterKeys()
    held = @_keyedCells()
    return  if held.length is keys.length and held.every (each, i) -> each.key is keys[i]
    start = @contents.children.indexOf held[0].cell  if held.length > 0
    kept = @_keepTheCellsOfStayingKeysNoSettle held, keys
    @_addRosterCellsNoSettle keys, kept, start
    depth = @depthInCellsAsIStand()
    if depth? and !@hostWindow()?
      @parent?._sizeToPayloadNaturalExtentNoSettle? depth, (@contents.runsVerticallyIn @width(), @height())
    return

  # MY KEYED CELLS, in my strip's order, each with its key: each cell whose tool stands for a key of my
  # roster (_rosterKeyOf), never a cell of no key (an undo's), which my reconcile leaves as it is.
  _keyedCells: ->
    ({key, cell} for cell in @contents.childrenNotHandlesNorCarets() when (key = @_rosterKeyOf cell.glassBoxItem?())?)

  # THE CELLS THAT STAY, of my keyed cells `held` (in my strip's order) against `keys`: each cell whose key
  # `keys` lacks is destroyed, and the cells of the keys that stay are kept while they stand in the keys'
  # order. From the first that does not, they are destroyed too, to be made again in order
  # (_addRosterCellsNoSettle): only a load reorders them -- a file whose toolbar's cells stand in another
  # order than the tool classes it names, or with two cells for one key -- and rebuilding from there is the
  # simplest answer that leaves my cells in the keys' order whatever the file held. Answers the kept
  # cells, in order.
  _keepTheCellsOfStayingKeysNoSettle: (held, keys) ->
    staying = (each for each in held when each.key in keys)
    order = (key for key in keys when staying.some (each) -> each.key is key)
    inOrder = 0
    inOrder++  while inOrder < staying.length and staying[inOrder].key is order[inOrder]
    for each in held when each.key not in keys or each in staying[inOrder..]
      each.cell._fullDestroyNoSettle()
    staying[...inOrder]

  # A CELL FOR EACH OF `keys` THAT `kept` (the cells that stay, in the keys' order) HOLDS NONE FOR, each at
  # its place: just after the cell of the key before it, the first of all at child index `place` (where
  # my keyed cells began; undefined: after every other) (_addRosterCellNoSettle); then my own layout
  # re-fit around them, as my batched add does (ViewportWdgt._addManyNoSettle). A core of my roster's
  # reconcile (_reconcileRosterNoSettle).
  _addRosterCellsNoSettle: (keys, kept, place) ->
    next = 0
    for key in keys
      if kept[next]?.key is key
        place = @contents.children.indexOf(kept[next].cell) + 1
        next++
      else
        @_addRosterCellNoSettle key, place
        place++  if place?
    @_invalidateLayout()
    return

  # THE CELL FOR `key`, into my strip at child index `place` (undefined: after every other): the item
  # for the key (_toolbarItemFor) at its own size as a tool, as my build gives it (_rosterAtToolExtents),
  # wrapped in its cell by my strip (ToolPanelWdgt._addNoSettle), and the cell LOCKED to my strip as my
  # build locks every item (Widget._disableDragsDropsAndEditingNoSettle, which passes over a strip locked
  # already).
  _addRosterCellNoSettle: (key, place) ->
    item = @_toolbarItemFor key
    item._applyExtent item.toolExtent  if item.toolExtent?
    @contents._addNoSettle item, atIndex: place
    cell = if item.parent is @contents then item else item.parent
    cell.lockToPanels()
    cell.blendInWithPanelColor?()
    return

  # THE TWO EDGES a tool's look can depend on, made once each (the index already knows whether I
  # hold one): world -> me, which announces the editor focus, its style, where it stands, every
  # edit-mode flip and every flip of what an undo would do (WorldWdgt._setEditorFocusNoSettle /
  # noteStyleChanged / _keepEditingOnScreenNoSettle / noteEditModeChanged / noteUndoAnswersChanged), and
  # world.user -> me, which announces the person's drawing choices (User). The first delivers my
  # refresh (noteToolStatesChanged), the second the person's change (noteDrawingChoicesOrToolsChanged:
  # my keyed roster reconciled, then my refresh). Both
  # firesOnAnyChange, because neither announcement is the producer's VALUE (each is a
  # markNonValueChange); I never read what is delivered, my tools re-read their subjects. There is no
  # list of toolbars anywhere: the engine's edge index is the set, and Widget._destroyNoSettle takes
  # me out of it as I die. The drain runs in the cycle's dataflow station, ahead of layout and
  # paint, so what my cells show is a function of the event stream. Then I meet the tools and show the
  # state as it stands (the person's change, run once), so a toolbar built, loaded or copied has a cell
  # for each tool that stands, and while a bold text is being edited shows B active from the start. Made with my tools, and again by a deserialized shell and by a duplicate, neither of
  # which runs a constructor.
  _subscribeToWhatMyToolsShow: ->
    return unless world?.dataflow?
    unless world.dataflow.hasEdge world, @
      world.dataflow.addEdge world, @, action: "noteToolStatesChanged", firesOnAnyChange: true
    if world.user? and !world.dataflow.hasEdge world.user, @
      world.dataflow.addEdge world.user, @,
        action: "noteDrawingChoicesOrToolsChanged", firesOnAnyChange: true
    # public-call-sanctioned: noteDrawingChoicesOrToolsChanged is public because the person's edge
    # above delivers it by name, inside the dataflow drain's settle, where a settle of mine would throw
    # (Widget._settleLayoutsAfter refuses an attached widget inside a mutation window); so it settles
    # nothing itself, and it cannot be a settling wrapper over a core of its own, the shape this rule
    # otherwise asks for. Run once here, it is how I meet the tools as I come to be, and each
    # of my callers runs it where what it changes is laid out: my build inside its own settle, on the
    # orphan I am as I am constructed (_buildAndConnectChildren); a copy (_reactToBeingCopied) and a
    # widget file's restore (_afterDeserialization) on an orphan, laid out as it is attached; a world
    # load's restore (_afterDeserialization) inside step 3's declared deferral, laid out by step 7's
    # settle in the same call (WorldWdgt.loadWorldSnapshot).
    @noteDrawingChoicesOrToolsChanged()
    return

  # CODE CHANGED UNDER ME (WorldWdgt.noteCodeChanged, inside its one settle): a tool class may have come
  # or gone, or a tool's `sizes` changed, so my keyed roster is reconciled and every look re-derived, as
  # when the person's choices change.
  _codeChangedNoSettle: ->
    super
    # public-call-sanctioned: noteDrawingChoicesOrToolsChanged is public because the person's edge
    # delivers it by name inside the dataflow drain's settle (_subscribeToWhatMyToolsShow), so it settles
    # nothing itself; here it runs inside the one settle WorldWdgt.noteCodeChanged wraps every widget's
    # code-change step in, where its cells are laid out.
    @noteDrawingChoicesOrToolsChanged()
    return

  #: copying and serialization

  _afterDeserialization: ->
    super
    @_subscribeToWhatMyToolsShow()

  _reactToBeingCopied: ->
    super
    @_subscribeToWhatMyToolsShow()

  #: docking

  # I ARRIVED in `host`'s edge slot (told by FrameWdgt._dockFrameNoSettle, my slot already mine), so
  # I work for `host` from now on and every tool of mine re-derives its look. Moving a toolbar changes
  # neither what it shows nor what the drawing it joins paints with: so for each piece I choose
  # (drawingPiecesHeld) that no other payload `host` wears chooses, the host adopts the person's
  # choice of it as it stands, an empty hand included. A piece `host` already wears it keeps, and I
  # show its choice from now on.
  noteDockedOn: (host) ->
    for piece in @drawingPiecesHeld()
      othersChooseIt = host.dockedPayloads().some (each) => each isnt @ and piece in (each.drawingPiecesHeld?() ? [])
      host.holdDrawingChoice piece, world.user?.heldDrawingChoice(piece) unless othersChooseIt
    @noteToolStatesChanged()
    return

  # I LEFT `host`'s edge slot by being re-homed (told by FrameWdgt._reactToChildRemoved, my slot
  # already free; never for a destroy, a re-side, a disengage or a collapse), so I work for the person
  # from now on and every tool of mine re-derives its look. The same invariant, piece by piece: for
  # each piece I choose that `host` wears no more, the person takes the host's choice of it, which I
  # go on showing, an empty hand included, and the host gives it up. A host holding none of the ink or
  # of the size step has made no choice of it to hand over: the person keeps theirs, since a person
  # always holds both (User.alwaysHolds: the person's write refuses none of either), and I show it from
  # now on.
  noteUndockedFrom: (host) ->
    for piece in @drawingPiecesHeld() when not ToolbarWdgt.wearsDrawingPiece host, piece
      choice = host.heldDrawingChoice piece
      host.holdDrawingChoice piece, undefined
      world.user.holdDrawingChoice piece, choice  if choice? or not User.alwaysHolds piece
    @noteToolStatesChanged()
    return

  #: layout

  # THE BOX A FRAME AROUND ME TAKES WHEN I FLOAT -- my grid's own natural box, my own depth in
  # cells across (_ownDepthInCells), within the `room` the frame has left after its chrome (owner
  # ruling: a free manifestation HUGS its payload, so there are no per-toolbar size constants
  # anywhere). Answered as a capability rather than claimed by a type test, so the frame asks
  # every payload the same question and only a payload with an answer sizes its window. My DOCKED
  # manifestation asks the same grid the same way -- it takes the cross axis alone (dockThickness,
  # granted through the edge-dock spec) because its long axis is the host's to force.
  # `depthInCells` and `runsVertically`, when handed, are the depth to hug me at in place of my own and
  # the way my strip runs in place of down: the depth I stand at and the way I run where I stand, as a
  # floating window re-hugs me when my roster changes (_reconcileRosterNoSettle).
  naturalPayloadExtentWithin: (room, depthInCells, runsVertically) ->
    @contents.naturalGridExtentWithin room, (depthInCells ? @_ownDepthInCells()), runsVertically

  #: initialization

  # Children are built in the core reached via the settling wrapper (the
  # check-constructors-build contract: a constructor must not @add its own
  # children inline). Constructed standalone (an orphan at each call site), the
  # wrapper's settle defers, so the batch is added NoSettle and the caller
  # settles once on attach. The batched _addManyNoSettle is deliberate: an
  # earlier measurement found it ~2x faster (avg ~5.4 ms vs ~10 ms) and
  # lower-variance than adding the widgets one at a time.
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->
    @_addManyNoSettle @_rosterAtToolExtents()
    # born LOCKED: a toolbar's items are template thumbnails (dragging one out
    # yields a copy), not editable content -- every home wants the drops/edits
    # lock, so the build applies it once instead of each call site.
    @_disableDragsDropsAndEditingNoSettle()
    @_subscribeToWhatMyToolsShow()

  #: layout

  # A width change re-WRAPS the grid, and the base viewport re-fit is
  # measure-then-commit: it reads the items' APPLIED bounds, commits the
  # contents frame from them, and only then re-places the items -- so wrapping
  # at a NEW width converges one pass late, leaving a stale contents frame at
  # the old wrap height (fg census caught it: a 2-row 75px grid frame inside
  # the 40px docked strip after a narrow->wide frame resize). Re-place the
  # items at my (already-applied) viewport width FIRST, so the base measures
  # the CURRENT wrap and the whole re-fit is a one-pass fixed point.
  _positionAndResizeChildren: ->
    @contents._reLayout @contents.bounds
    super
