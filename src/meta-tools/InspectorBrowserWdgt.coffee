# THE BROWSER: the inspector as a TOOL. "Inspect" opens me (Widget.spawnInspector), and "Code browser"
# -- the Dev tools menu's row, and the desktop menu's in developer mode -- opens me on the packages
# (MenusHelper.openCodeBrowser), as THE CODE BROWSER (_isTheCodeBrowsersRoot), in a window of my
# default extent (openInAWindowOn), and I stand with no window too (`world.add new InspectorBrowserWdgt
# target`), resized then by the halo, as any widget.
#   I hold a SEQUENCE of inspectors (InspectorWdgt; inspectors): the first on the subject a person asked
# to inspect, each next one on a subject chosen in the one before it (showChoice). A CHOICE replaces
# whatever follows the inspector it was made in, in ONE settle: the subject the next inspector already
# shows is reloaded there, any other subject gets a new inspector, and no subject only removes what
# follows the chooser (showNextTo). Nothing else of mine ever removes an inspector. One choice I make
# myself, as a person's press would: where my last inspector's list holds one row that is the whole of
# its subject (a class that names no category: its "all"), that row is chosen as the list opens, at my
# one seat (_chooseALoneChoiceNoSettle).
#   WHERE each inspector stands is mine to say, never the sequence's (_placeNoSettle). My LISTS stand in
# my SET (InspectorRowWdgt, my `row`), a row of columns, each new one at its end. My BODY -- the
# inspector of my sequence that shows one thing as text (InspectorWdgt.showsOneText: its subject a
# member), always its last -- stands where my SETTING says (bodyPlace, fixed as I am built): "below"
# puts it under my set, at my full width, a divider between them that a person drags; "beside" leaves
# it my set's last column. The set owns its structure, the splitters between its columns and each
# column's split button, and tells me when a reconcile of it may have changed my sequence
# (_noteMySequenceMayHaveChangedNoSettle); MY structure -- my trail, and, with my body below, my strip
# of lists, its divider and my body's place -- is mine (_reconcileMyStructureNoSettle).
#   My set is the PLANE of its own viewport (InspectorRowViewportWdgt, my `viewport`), which scrolls it
# sideways: each column stands at its own width, the last one taking the room the others leave, and
# a set wider than its viewport overflows it rather than narrowing a column. After a choice the
# inspector it shows is brought into view when it is a column of my set; one my body shows moves
# nothing (showChoice). A choice that removes columns of my set leaves its scroll where the choice
# found it (_holdMyScrollNoSettle), so nothing slides under a person's second click; a choice that
# removes no column of it keeps that hold (a reload, another member shown in my body: nothing in the
# set changed), and the set's next scroll lets go of it -- the reveal of a column a choice adds, or of a
# step of my trail, when it moves the set; a stroke, as it comes to rest --, and the room it kept then
# closes, as it does once the set's viewport stands at another width than the hold was made at.
#   MY TRAIL, the where-you-are band, names my sequence: one plain button per step of it but a first
# step on the packages, the code browser's root, which nobody chose (_trailSteps) (SimpleButtonWdgt, in
# order), a drawn chevron between two (MenuRowIndicatorWdgt), each step named as
# the inspector before it names the choice made in it ("Class RectangleWdgt", "Child Rectangle 2":
# InspectorWdgt.nameOfMyChoice), else by its own subject, in sentence case where the words are ours and
# as it is where they are data ("Rectangle", "Point", "color", "RectangleWdgt":
# InspectorWdgt.trailNameOfMySubject), its name read as its header reads its title, so my trail is
# never what stops me opening. A press on a step's button brings the column that step was chosen in
# whole into view, and the row chosen in it into its list's view (revealTrailLevel); a press with Cmd
# held, or the button's "Open in a new inspector" row, opens that step in a new browser of its own
# instead, beside me (toOpenInANewInspectorBy, openInAWindowOn's opts.beside). At its right end, after
# its spring and footerGap, a FIND… button stands wherever my first step lists names (_offersFind), the
# gap keeping it clear of my last step where my steps fill the band and leave the spring nothing
# (_trailItems): its press opens a one-line prompt for a name (findByNamePopout), whose OK hands the
# name to my find (findByName), which walks to the class or the member the name names through the doors
# a person's clicks go through, or offers a menu of what it names where it names several. A find is
# asked from a code text too, of a name selected there, read whole and in its own case (findInCode, the
# text's "Find in code" row): a fresh code browser of mine opens beside the text's window and walks
# there through that same find. My trail is
# DERIVED, never stored: whenever my sequence may have changed, its levels are derived again and, when
# the band standing first in me does not name them, or holds a Find… button where I offer none or none
# where I offer one, a fresh band stands where it stood
# (_reconcileMyTrailNoSettle), so it holds no name a later change could leave stale. A trail longer
# than my width squeezes its pieces, as every band of the tool does where its window is too narrow for
# it.
#   Top to bottom, the cells of one vertical DIVISION stack (StackLayoutEngine), so I have no layout of
# my own, my trail first, at its band's height (a footer band's, footerBandHeight). With my body
# beside: my set's viewport, which takes the rest of my box, its division box's most unbounded
# (_stateMyViewportBesideNoSettle). With my body
# below: my set's viewport, the STRIP OF LISTS, at the height its division box states (its least, and a
# desired its most equals: natural as I am built, _stateMyStripNoSettle, then whatever a drag of my
# divider states), never below the least height a column of my set needs; my DIVIDER
# (InspectorDividerWdgt, down), which sizes the strip, its finger's tab leading my body's header; and
# my BODY, which takes every pixel the other cells leave. The strip's height is a person's: resizing me
# leaves it where they put it, and only a box too short for every cell's desired size takes some of it
# away, the engine's own way, giving it back as I grow again; a drag of my divider while I am no taller
# than my cells' least sizes states nothing, so the height they stated stands
# (InspectorDividerWdgt.sizeDraggedTo). While my set holds NO column -- a browser opened on a member,
# one whose last column a person took out -- there is no list to show: my strip HIDES (collapsed, it
# draws nothing and takes no room), no divider stands, and my body takes every pixel my trail leaves;
# the strip shows again, at the height it had, once a column stands (_reconcileMyStripNoSettle).
#   The body's place is NEVER EMPTY: while nothing shown as one text is chosen it holds an EMPTY BODY,
# an inspector on no subject ("(nothing chosen)", InspectorWdgt), no step of my sequence, which needs
# and desires the height a member's body does, so the strip keeps its height whether a member is chosen
# or not. Whenever my body leaves me I rebuild what is missing -- an empty body in the reconcile of my
# structure (_reconcileMyStructureNoSettle), then, while my strip shows, exactly one divider right
# before it, and its tab (_reconcileMyStripNoSettle) --: a choice that removes it runs that reconcile
# itself, once, at its end (_showNextToNoSettle), and a person's "Pick up" or "Destroy" of it runs it
# as the body leaves me (_reactToChildRemoved).
#   I paint the BODY every part of the tool in me stands on (inspectorBodyFill), and say so to my parts
# (laysTheInspectorBodyUnderItsParts); a part of the tool standing anywhere else paints a body of its
# own (InspectorBodyAppearance).
#   My NAME (colloquialName) is my first inspector's ("Inspector — RectangleWdgt"); the code browser's
# names where a person stands in it instead: "Code browser — " and my trail's LAST level ("Code
# browser — add"), "Code browser" alone while my trail names no level (before any choice). The
# window whose content I am takes its title from it, and whenever my name is another than the one that
# window was last given -- my first column gone from my set (a person's "Pick up", "Destroy" or
# "Attach" of it, which reaches only my set), the body I was opened on gone, a step renamed, and in the
# code browser nearly every choice -- that window re-titles itself
# (FrameWdgt.noteContentsNameMayHaveChanged); a title something else gave that window (a shortcut's)
# stands until then.
class InspectorBrowserWdgt extends ClippingWdgt

  # I CLIP my children -- their paint and their pointer targeting -- to my rectangle, the house way
  # (a ClippingWdgt, as every panel, viewport and frame is), the same with no window as in one. My set's
  # viewport, a cell of mine, clips my set again at its own box: the set is never narrower than its
  # viewport, so no column of it is squeezed below what its controls need, and what of it does not fit
  # is scrolled out of view, never cut. In a window I lie flush against, my clip changes no pixel: the
  # window clips its content at the box it gives it, which is my box. Opaque, my silhouette is my box,
  # so my children add nothing to the shadow I cast with no window.

  # WHERE MY BODY STANDS (my header says what each means): "below", my default, or "beside". A SETTING,
  # given as I am built (opts.bodyPlace) and never written after, so a copy and a save carry what it was
  # built with (an own field only when given).
  bodyPlace: "below"
  # my SET, the row of columns my inspectors stand in (an InspectorRowWdgt): built once, with me, as
  # my viewport's plane
  row: undefined
  # my SET'S VIEWPORT (an InspectorRowViewportWdgt), which holds my set as its plane and scrolls it
  # sideways: built once, with me, around my set, as the cell after my trail (with my body below, the
  # strip of lists)
  viewport: undefined
  # my TRAIL band (a BandWdgt), my first cell: built afresh, where the one it replaces stood, whenever
  # the levels it names are not my sequence's (_reconcileMyTrailNoSettle). One a person took out
  # of me is theirs, and stays where they put it; the fresh one stands first in me, and this names it.
  trail: undefined
  # the NAME my window's title was last given (colloquialName, as it read then), so my window re-titles
  # itself only when my name is another one (_retitleMyWindowWhenMyNameChangedNoSettle). Set first as my
  # build ends, which tells no one: I stand in no window yet, and a window reads my name itself as it
  # opens me. Text, never a widget, so it names nothing a later change could leave stale.
  _nameGiven: undefined
  # am I being destroyed as a whole (_fullDestroyNoSettle)? Then a child of mine leaving me is my
  # teardown, and nothing of mine is rebuilt on the way out (as my set's flag, InspectorRowWdgt)
  _beingFullDestroyed: undefined
  # am I changing my own cells -- my build, a choice (_showNextToNoSettle), the reconcile of my strip
  # (_reconcileMyStripNoSettle) or the rebuild of my trail (_rebuildMyTrailNoSettle)? Their own
  # removals tell me a child left, and must not rebuild anything inside them; nor are my strip and my
  # trail reconciled inside the first two, each of which ends with one reconcile of my structure, which
  # reconciles them once. True only inside one synchronous call, so no copy or save carries it true.
  _changingMyCells: false
  # HOW MANY FINDS I HAVE BEGUN (findByName), so the number of my last one: a find that waits for a lazy
  # part walks, as the part arrives, only while it is still my last (_standsWhereAFindStood), so the last
  # find a person made wins. A count, never a widget: a copy and a save carry it as any number, and no
  # wait of a find outlives the page it began in.
  _findsBegun: 0

  # THE DEFAULT EXTENT of a browser on `subject`, its one statement: a browser built with no window
  # gives itself this extent, and a window opened on a fresh browser opens at it (openInAWindowOn, which
  # hands it to the window). 808 tall: in a window that tall, under my trail band and my strip of lists
  # at its natural 312, my body shows twelve lines of code; on a desktop 768 tall, where the clamp below
  # makes the window 768, still ten (the code browser's body shows fewer, under its taller strip:
  # _stateMyStripNoSettle). 1000 wide; the CODE BROWSER (`subject` the packages: _isTheCodeBrowsersRoot)
  # as wide as the four columns of its code path need (_codePathWidth), so a walk from a package to a
  # member stands whole in it. CLAMPED to the desktop's extent (the world's), so a window never opens
  # wider or taller than the desktop it opens on: opening keeps a window's top-left inside the desktop
  # and never shrinks it (WorldWdgt.openFrameWith), so a window larger than the desktop would run past
  # its edges. A method, never a class-level Point: a class constant may not name another class.
  @defaultExtent: (subject) ->
    width = if InspectorBrowserWdgt._isTheCodeBrowsersRoot(subject) then InspectorBrowserWdgt._codePathWidth() else 1000
    (new Point width, 808).min world.extent()

  # THE WIDTH THE CODE BROWSER'S CODE PATH NEEDS, its window's: its four columns, each at the width it
  # stands at, three column dividers between them (layoutAdjusterThickness each), and the window's
  # chrome across, its border and its body margin at each side (FrameWdgt._chromeWidth of a window whose
  # strips run across its top and its bottom, which take nothing across), so the browser in that window
  # holds the four whole. The columns: the packages' and a package's classes', lists of VALUES, at the
  # width such a list desires (inspectorValueListWidth: ObjectListWdgt._standAsAValuesListNoSettle);
  # a class's, at its widest cell, its CHOOSER, for a class whose instances register (Widget's, and so
  # every widget class's: its chooser holds every view a class offers); a member list's under "all",
  # at its widest cell, its band of TOGGLES on a class's prototype (its band of verbs, buttons a chrome
  # target wide that hold no text, is narrower). Each band's toggles are the ones its builder's class
  # says it shows (InspectorWdgt.viewsOfAClass, MemberListWdgt.filterTogglesFor), each as wide as the
  # toggle's class says a toggle on its label is (LabelledToggleWdgt.widthForLabel: a label's width,
  # which each backend measures its own way), the band written as a band of toggles is and its width
  # the width such a band desires, the question the band's own desired size asks of its pieces
  # (BandWdgt.toggleBandItems, desiredWidthOf): every number asked, nothing built.
  @_codePathWidth: ->
    theme = WorldWdgt.theme
    divider = theme.layoutAdjusterThickness
    bandOf = (faces) -> BandWdgt.desiredWidthOf BandWdgt.toggleBandItems (LabelledToggleWdgt.widthForLabel face for face in faces)
    classColumn = bandOf (view[0] for view in InspectorWdgt.viewsOfAClass Widget.prototype)
    memberColumn = bandOf (toggle[0] for toggle in MemberListWdgt.filterTogglesFor Widget.prototype)
    chrome = 2 * (theme.frameBorderWidth + theme.frameBodyMargin)
    2 * (theme.inspectorValueListWidth + divider) + classColumn + divider + memberColumn + chrome

  # WHERE A WINDOW OPENED APART LANDS, this tool's own two numbers (_landingBeside): the gap between it
  # and the window it was opened apart from, and how far it cascades from that window's corner when no
  # side has room.
  @APART_GAP: 16
  @CASCADE_STEP: 48

  # THE MOST THINGS A FIND OFFERS IN ITS MENU (findByName): a find that finds more opens none, and its
  # bubble says how many it found, and that more of the name is to be typed.
  @MOST_FOUND_LISTED: 40

  # WHERE A WINDOW OPENED APART FROM ANOTHER LANDS, its top-left, read from three values alone:
  # `original`, the box of the window it is opened apart from; `desktop`, the world's box; and `extent`,
  # the new window's (my default extent: defaultExtent). RIGHT of the original, else LEFT of it, their
  # tops level, else BELOW it, their lefts level, APART_GAP between the two -- the first of the three
  # where the whole window lies inside the desktop. Room is the desktop's alone: no other
  # window is read, so where a window lands never hangs on what else stands there. With room on no side,
  # CASCADED: CASCADE_STEP right of and below the original's top-left, a place that may run past the
  # desktop, since opening keeps a window inside it, moving it and never shrinking it
  # (WorldWdgt.openFrameWith). Whole numbers in, a whole point out.
  @_landingBeside: (original, desktop, extent) ->
    gap = InspectorBrowserWdgt.APART_GAP
    sides = [
      (new Point original.right() + gap, original.top())
      (new Point original.left() - gap - extent.x, original.top())
      (new Point original.left(), original.bottom() + gap)
    ]
    for place in sides
      return place  if desktop.containsRectangle place.extent extent
    original.topLeft().add InspectorBrowserWdgt.CASCADE_STEP

  #: initialization

  # The subject is my identity, my one positional parameter: the subject of my first inspector.
  # opts.bodyPlace is my setting ("below" or "beside"), assigned only when given, so my class's default
  # stands otherwise (a parameter assigned unconditionally would write undefined over it).
  constructor: (subject, opts = {}) ->
    super()
    @bodyPlace = opts.bodyPlace  if opts.bodyPlace?
    @__commitExtent InspectorBrowserWdgt.defaultExtent subject
    @color = WorldWdgt.theme.inspectorBodyFill
    @appearance = new RectangularAppearance @
    @_buildAndConnectChildren subject

  #: drawing

  # I lay the inspector's body under my parts (my appearance paints it, under all of them), so a part
  # of the tool standing in me paints none of its own (InspectorBodyAppearance asks, as it paints).
  laysTheInspectorBodyUnderItsParts: -> true

  #: initialization

  # Build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns
  # settled): my set, empty, then its viewport around it, a cell of mine (its division box stated
  # first, by my setting: with my body below, the strip's height, by my subject, _stateMyStripNoSettle;
  # beside, a box whose most is unbounded, _stateMyViewportBesideNoSettle), then my first inspector,
  # placed where I place one, while I am changing my cells (the flag: my set's reconcile, which the
  # placing runs, reconciles no strip and builds no trail of mine yet), then my structure reconciled
  # (_reconcileMyStructureNoSettle): with my body below, an empty body when my first inspector is no
  # body, then my strip shown with my divider before the body while my set holds a column, hidden while
  # it holds none (a browser opened on a member); and either way my trail, built there once, my first
  # cell. So a browser on a member is first laid out with its strip hidden. The subject is handed to the
  # build rather than read from a field of mine, where the canonical pair reads one: it is my first
  # inspector's subject, held by that inspector (InspectorWdgt.inspectedObject), and a field of mine
  # holding it would go on naming it after that inspector is gone.
  _buildAndConnectChildren: (subject) ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle subject

  _buildAndConnectChildrenNoSettle: (subject) ->
    @row = new InspectorRowWdgt()
    @viewport = new InspectorRowViewportWdgt @row
    if @bodyPlace is "below" then @_stateMyStripNoSettle subject else @_stateMyViewportBesideNoSettle()
    @_addNoSettle @viewport, layoutSpec: @viewport.divisionBox('y')
    @_changingMyCells = true
    try
      @_placeNoSettle new InspectorWdgt subject
    finally
      @_changingMyCells = false
    @_reconcileMyStructureNoSettle()

  #: layout

  # MY STRIP OF LISTS, with my body below: my set's viewport's division box pins its HEIGHT -- its least,
  # and a desired its most equals (spreadability 0), so no spare room of mine goes to it and my body
  # takes all of it. Its width is no input: my division stack stretches every cell across me. A core on
  # my fresh viewport, before my build adds it (an orphan's box setter schedules nothing).
  #   LEAST, the box's: one whole member row under a member list's bands: header 44 + toggles 48 +
  # verbs 52 (the bands: inspectorHeaderHeight, toggleBandHeight, and footerBandHeight, the height of
  # the list's verbs band, ListVerbsBandWdgt), the rows' panel's padding 4 (memberRowsPanelPadding)
  # and one row 42 (memberRowHeight): 190. The strip's own least is never below the tallest least of
  # my set's columns (InspectorRowViewportWdgt.getMinDim): 236 while a member list stands under a
  # chooser (every widget's column, every class's: header 44, chooser 48, the list's toggles 48, its
  # rows' least 44, its verbs band 52). So my own least, my cells'
  # summed -- my trail's 52, the strip's, my divider's 12 and my body's 96 (header 44, an editor's least
  # 52) -- is 396 while such a column stands, 350 while none does, and 148 while my set holds no column
  # at all, my strip hidden and no divider standing (_reconcileMyStripNoSettle); given less, my division
  # stack squeezes every cell (its first regime).
  #   NATURAL, the height I am built with, by my `subject`: the bands' 144 and four rows' 168, 312,
  # which the rows' panel's padding cuts to THREE whole member rows and 38 px of a fourth; in a column
  # with a chooser (48 more) two whole rows and 32 px of a third. The CODE BROWSER's (`subject` the
  # packages: _isTheCodeBrowsersRoot), whose lists are where a person reads a class, FIVE whole member
  # rows: the bands', the rows' panel's padding above and below them and five rows, 362. A drag of my
  # divider states the height after that, and it stays.
  _stateMyStripNoSettle: (subject) ->
    theme = WorldWdgt.theme
    bands = theme.inspectorHeaderHeight + theme.toggleBandHeight + theme.footerBandHeight
    least = bands + theme.memberRowsPanelPadding + theme.memberRowHeight
    natural =
      if InspectorBrowserWdgt._isTheCodeBrowsersRoot subject
        bands + 2 * theme.memberRowsPanelPadding + 5 * theme.memberRowHeight
      else
        bands + 4 * theme.memberRowHeight
    @viewport.setMinAndMaxBoundsAndSpreadability (new Point 0, least), (new Point 0, natural), 0

  # MY SET'S VIEWPORT, with my body beside: the rest of my box under my trail, every spare px of mine,
  # however tall I am. Its division box is the plain one every part of the tool wears -- least and
  # desired 1 x 1, with a spacer's spreadability (InspectorWdgt's, which my body wears below) -- so its
  # most is unbounded, and my division stack's third regime, which hands spare room out by the cells'
  # margins of most over desired, hands all of mine to it: my trail's box has no such margin. Its least
  # and desired heights are no input: the viewport's own answers are never below its set's least height
  # (InspectorRowViewportWdgt.getMinDim, getDesiredDim). A core on my fresh viewport, before my build
  # adds it, as the strip's twin above.
  _stateMyViewportBesideNoSettle: ->
    plain = new Point 1, 1
    @viewport.setMinAndMaxBoundsAndSpreadability plain, plain, DivisionStackLayoutSpec.SPREADABILITY_SPACERS

  #: structure

  # MY SEQUENCE, in order: the columns of my set, left to right (InspectorRowWdgt.columns), never an
  # inspector a person attached into a column or onto my set free-floating; then, with my body below,
  # my body while it shows a subject (an empty body is no step of it: nobody chose it). Derived from my
  # children each time, never stored. Whatever reads the sequence asks me, never my set: my rule of
  # choice, my name, my trail, the door on a member.
  inspectors: ->
    columns = @row.columns()
    body = @_bodyStanding()
    if body?.inspectedObject? then columns.concat [body] else columns

  # MY BODY STANDING BELOW MY SET: with my body below, my own child that is an inspector (it answers
  # showsSubject) and a cell of my division stack -- my set's columns are my set's children, never mine
  # -- or undefined; with my body beside, none ever. An inspector a person attached onto me free-floating
  # is none; of two cells that are inspectors, the first.
  _bodyStanding: ->
    return undefined  unless @bodyPlace is "below"
    (each for each in @_divisionCells() when each.showsSubject?)[0]

  # MY DIVISION CELLS, top to bottom: my children my division stack lays out (their spec a division
  # element's)
  _divisionCells: ->
    (child for child in @children when child.layoutSpec?.isDivisionElement?())

  #: splitting

  # Is `child` a DIVIDER of mine? Asked of the capability its users need, never of a type, as my set
  # asks it (InspectorRowWdgt._isMySplitter): a cell of my division stack that answers a divider's solve
  # (sizeDraggedTo). A trading adjuster the halo's "Resize/move…" adds beside a cell of mine answers
  # none, and an "Edit layout" slot is a cell that answers none either.
  _isMySplitter: (child) ->
    (child.layoutSpec?.isDivisionElement?() is true) and child.sizeDraggedTo?

  # MY CELLS: my division cells that are my set's viewport, a divider of mine or an inspector, in order
  # -- the only cells my body's place reads, my trail none of them -- so an "Edit layout" slot between
  # two of them, or a widget a person attached to my stack, does not stand between them (as my set's
  # twin, InspectorRowWdgt._myCells)
  _myCells: ->
    (cell for cell in @_divisionCells() when cell is @viewport or @_isMySplitter(cell) or cell.showsSubject?)

  # THE CELL JUST BEFORE `cell` among my cells, or undefined (first, or no cell of mine)
  _cellBefore: (cell) ->
    cells = @_myCells()
    at = cells.indexOf cell
    cells[at - 1]  if at > 0

  # The divider standing just before `inspector` among my cells, or undefined: what its split button
  # drags (InspectorWdgt._splitterBeforeMe asks) -- my divider, before my body (none stands while my
  # strip hides: _reconcileMyStripNoSettle).
  splitterBefore: (inspector) ->
    before = @_cellBefore inspector
    before  if before? and @_isMySplitter before

  # THE CELL `divider` SIZES, splitterBefore's twin: my set's viewport, the strip of lists, while it is
  # the cell just before that divider, or undefined. Asked by the divider as a drag on it, or on its split
  # button, begins and goes on (InspectorDividerWdgt.dragAnchorAt, sizeDraggedTo).
  cellSizedBy: (divider) ->
    @viewport  if @viewport? and @_cellBefore(divider) is @viewport

  # THE MOST `cell` MAY TAKE down me, in whole px: my height less the desired heights of my other
  # division cells, so my stack still fits me at every cell's desired size (the division arrange's third
  # regime, where each of them lies at exactly its desired size), and a divider dragged as far as that
  # stays under the pointer: past it the strip's height would be more than I can give it, and the body
  # would be squeezed. No more than the strip's least, it says I am no taller than my cells' least sizes
  # summed (my other cells' least and desired are one), where my stack squeezes every cell (its first
  # regime) and my divider's solve states nothing. Read from fields and my own height, which no drag of
  # my divider changes. Asked by my divider's solve (InspectorDividerWdgt.sizeDraggedTo, dragAnchorAt).
  mostSizeOf: (cell) ->
    others = 0
    others += each.getDesiredDim().y  for each in @_divisionCells() when each isnt cell
    Math.floor @height() - others

  # THE PLANE MY SCROLL LEAVES STILL: my own -- nothing scrolls my cells -- so a drag on my divider is
  # measured in my plane, where a point mapped in stays put however my set is scrolled (a transform
  # island around me maps into it). Asked by my divider (InspectorDividerWdgt.dragPlane), as my set's twin
  # is (InspectorRowWdgt.planeItsScrollLeavesStill).
  planeItsScrollLeavesStill: -> @

  #: printing

  # MY NAME, my window's title (my header says when it re-titles): my first inspector's, or, for the
  # code browser (my first step on the packages: _isTheCodeBrowsersRoot), "Code browser — " and the
  # name of my trail's LAST level, as my trail names it (_trailLevels), "Code browser" alone while my
  # trail names no level -- before any choice, the packages naming none. Our words lead, as the
  # inspector's do ("Inspector — " and its subject's name), and the level's name follows as it reads.
  colloquialName: ->
    first = @inspectors()[0]
    return first?.colloquialName() ? "Inspector"  unless InspectorBrowserWdgt._isTheCodeBrowsersRoot first?.inspectedObject
    levels = @_trailLevels()
    return "Code browser"  unless levels.length > 0
    "Code browser — " + levels[levels.length - 1].name

  #: choosing

  # THE BROWSER `widget` STANDS IN: its nearest ancestor that answers showNextTo, or undefined (a
  # column, a view or a set a person picked out of me stands in none). From a column of mine the climb
  # passes my set and my set's viewport, which answer no such thing; my body's parent is me. Asked by
  # showChoice, from the chooser's inspector, and by my set, to tell me what its reconcile changed.
  @holding: (widget) ->
    holder = widget?.parent
    holder = holder.parent  until !holder? or holder.showNextTo?
    holder

  # WHERE A CHOICE GOES. `chooser` -- an inspector, or a view inside one -- chose `subject`: the
  # inspector following the chooser's in its browser's sequence shows it (showNextTo). Chosen again,
  # the subject already there is RELOADED (a member's editor takes its saved text back, as one step of
  # its undo history); any other subject replaces it, and everything following it goes either way. No
  # subject (undefined) only removes what follows the chooser: what its view stood for has gone, or it
  # chose a row that names no member (MemberListWdgt.selectionFromList).
  #   Two climbs: from the chooser to the nearest ancestor that answers showsSubject (its inspector,
  # itself included), then from that inspector to the browser it stands in (holding). A chooser whose
  # inspector is in no browser's SEQUENCE (inspectors) stands under no browser, whatever holds it -- an
  # inspector or a view a person picked out of its window, an inspector a person attached into a
  # column or onto a set free-floating -- and opens the subject in a browser of its own, in a window
  # (openInAWindowOn): a sequence it is no step of has no inspector following it to show the choice. An
  # empty body is no step of any sequence, and offers no choice.
  #   Every gesture asks me AFTER its own settle, never inside it: a browser settles once per choice
  # (showNextTo, which answers the inspector the choice shows), and then that inspector, and only that,
  # is brought whole into view, the least way, by the set's viewport, in a settle of its own
  # (InspectorRowViewportWdgt.revealColumn: its scroll lands on the set that settle laid out, and it
  # returns with the set laid out again where it rests). It is the fresh inspector or the
  # reloaded one -- a column of the set, or the body below it, which is no column and moves nothing --
  # or, after a choice of no subject, the chooser itself; or, where my lone choice followed it in that
  # settle (a class's lone "all": _chooseALoneChoiceNoSettle), the column that choice added, as any
  # choice's column is revealed. So a member chosen in a column partly in view
  # shows in the body and scrolls nothing, and the column stands still under the pointer for a second
  # click (a double-click opens the member's value: MemberListWdgt.inspectMemberValue).
  @showChoice: (chooser, subject) ->
    # a step is a door that names no holder: the subject is told so before it shows, as the other caller,
    # Widget.spawnInspector, tells the subject it opens on the holder its door names (a paint tool answers)
    subject?.noteEditDoorOpenedFor? undefined
    {inspector, browser} = InspectorBrowserWdgt._stepOf chooser
    if browser?
      shown = browser.showNextTo inspector, subject
      browser.viewport.revealColumn shown
    else if subject?
      InspectorBrowserWdgt.openInAWindowOn subject
    return

  # THE STEP `chooser` STANDS IN: the nearest ancestor of it that answers showsSubject (its inspector, itself
  # included), and the browser that inspector is a step of the sequence of (holding, then its inspectors),
  # else no browser -- the two climbs a choice makes (showChoice), a departed one (noteAChoiceDepartedNoSettle)
  # and the question whether a choice is followed (showsAfter).
  @_stepOf: (chooser) ->
    inspector = chooser
    inspector = inspector.parent  until !inspector? or inspector.showsSubject?
    browser = InspectorBrowserWdgt.holding inspector
    {inspector, browser: (browser  if browser? and inspector in browser.inspectors())}

  # IS A CHOICE OF `subject` MADE IN `chooser` FOLLOWED: does the step after the inspector `chooser` stands
  # in, in its browser's sequence (_stepOf), show `subject` (InspectorWdgt.showsSubject: its view standing
  # in it)? The ONE rule of a row its list has chosen already, which every door a choice made for the
  # person goes through asks of its row (ObjectListWdgt._chooseRowAt: a package's, a class's and a
  # category's; MemberListWdgt.chooseMember: a member's): a row its list has chosen and the next step
  # shows is not pressed again, so nothing is reloaded and an editor keeps what is typed in it; a row its
  # list has chosen that nothing follows -- a person took the step after it out, or picked up what showed
  # it -- is pressed again, as a click on it presses it. A chooser in no browser's sequence has nothing
  # following it. A query.
  @showsAfter: (chooser, subject) ->
    {inspector, browser} = InspectorBrowserWdgt._stepOf chooser
    browser?._inspectorsAfter(inspector)[0]?.showsSubject(subject) is true

  # A CHOICE ONCE THE PARTS `parts` ARE IN, made for `asker`, a widget of the tool: the ONE shape of every
  # wait of the tool for a lazy part -- a package's row pressed (ObjectListWdgt._chooseOnceItsPartsAreIn)
  # and my find's walk to a class (_walkToWhatWasFound). They are awaited the house's one way
  # (PartsRegistry.whenAllLoaded), which runs its callback INLINE where they are in already, as every part
  # is on the suite's all-eager pages: then `choose` runs at once, and true is answered. Otherwise false,
  # and as they arrive `choose` runs only while `asker` is not destroyed (the door-callback law,
  # PartsRegistry.whenAllLoaded) and `stillAsked` answers true -- what the person asked for is what they
  # still stand on, each asker saying what that is --; else nothing is done, and nothing said. A load
  # that FAILS is the asker's to answer, whatever it failed with -- a file that did not arrive
  # (loadJSFilePromise's string) or code that did not load (an Error) -- since every asker owns the
  # rejection it gets (PartsRegistry.ensureLoaded): a bubble by the hand says the package did not load,
  # under the same two conditions, and nothing is thrown on. Only the load's own rejection is answered
  # so: `choose` runs after the wait, outside it, and a throw there is a bug, which stays one.
  @whenPartsAreIn: (parts, asker, stillAsked, choose) ->
    atThePress = true
    choseAtThePress = false
    loading = world.parts.whenAllLoaded parts, ->
      if atThePress
        choseAtThePress = true
        choose()
      return
    atThePress = false
    return true  if choseAtThePress
    stillWanted = -> !asker.destroyed and stillAsked()
    loading.then (-> choose()  if stillWanted()), ->
      asker.inform 'the package\n"' + parts.join('", "') + '"\ndid not load'  if stillWanted()
    false

  # A CHOICE MADE IN `chooser` DEPARTED, inside the settle of what tells it: what it chose is no more, by no
  # gesture made in my sequence (a category another list's Remove took off its class, which the categories
  # list it was chosen in hears at the code change the Remove tells: ObjectListWdgt._codeChangedNoSettle;
  # a method a category's list stood chosen on, which that list, following a rename, lists no more:
  # MemberListWdgt._followMyMembersNoSettle). What followed it goes, as after a choice of no subject
  # (_showNextToNoSettle, the choice's own core, which reconciles my structure), and nothing is revealed:
  # no press of the person's made it, so nothing of mine scrolls under their pointer. A chooser in no
  # browser's sequence has nothing following it to take away. A core.
  @noteAChoiceDepartedNoSettle: (chooser) ->
    {inspector, browser} = InspectorBrowserWdgt._stepOf chooser
    browser?._showNextToNoSettle inspector, undefined
    return

  # EVERY TOOL STANDING ON THE CLASS `klass` DESTROYED -- never closed: a closed window goes into the bin,
  # which a save carries with the world, and a tool left on a class that is then forgotten would make
  # every save of the world refuse it -- wherever it stands: the desktop, the bin, the shelf, the hand,
  # picked out of its window, held by nothing. A tool is a live widget that answers it stands on the class
  # (standsOnTheClass: an inspector, a member list, an object list or a member's editor whose subject is
  # the class, its prototype, or a member, a category or the comment of it). Each goes by where it stands:
  # in a browser (holding) whose SEQUENCE has a step on the class (inspectors), the browser loses it from
  # its FIRST such step -- a later step goes with every step after it, as a choice of nothing in the step
  # before it takes them (showNextTo, which reveals nothing: no press of the person's was made there), and
  # the first step takes the whole browser; then whatever is still doomed -- that browser, or a tool its
  # steps do not hold (a lone inspector, a view picked out of its inspector, one attached elsewhere) -- is
  # destroyed with the window it is the content of (windowClosedInMyPlace). Each in its own settle, at the
  # event time of the gesture that asks, while the class still answers whatever a tool's teardown reads: a
  # person's Remove of a class made here, before it forgets the class (PackageRef.removeClass).
  @destroyEveryToolOn: (klass) ->
    for tool in Array.from(Widget.instances) when !tool.destroyed and tool.standsOnTheClass?(klass)
      browser = InspectorBrowserWdgt.holding tool
      steps = browser?.inspectors() ? []
      first = steps.findIndex (each) -> each.standsOnTheClass klass
      browser.showNextTo steps[first - 1], undefined  if first > 0
      doomed = if first is 0 then browser else tool
      (doomed.windowClosedInMyPlace() ? doomed).fullDestroy()  unless doomed.destroyed
    return

  # A BROWSER ON `subject` IN A WINDOW of its own, at my default extent (the browser states it, and its
  # window opens at it), its body where my class puts it (bodyPlace's default): the ONE statement of
  # that opening, for the doors (Widget.spawnInspector, MenusHelper.openCodeBrowser), for a find in code
  # (findInCode) and for a choice made under no browser (showChoice). It opens by the hand -- or, opened APART from what
  # `opts.beside` (a widget) stands in, beside the window holding it: the top widget on the desktop
  # that holds it (rootForFocus), its box read once, as the window opens, and nothing of it kept
  # (_landingBeside says where). One that stands on no desktop -- carried, held by nothing, gone --
  # leaves the window by the hand. Once the window stands, the column the browser's BUILD added by its
  # lone choice (a class that names no category: its "all" column, the step after its first) is brought
  # whole into view, the least way, as any choice's column is (showChoice: the set laid out in the window
  # is what its reveal reads), so a set built on such a class shows its members; a build that made no
  # such choice has one step and moves nothing. Answers the browser.
  @openInAWindowOn: (subject, opts = {}) ->
    browser = new InspectorBrowserWdgt subject
    original = opts.beside?.rootForFocus()
    position =
      if original?.parent is world
        InspectorBrowserWdgt._landingBeside original.bounds, world.bounds, browser.extent()
      else
        world.hand.position().subtract new Point 50, 100
    world.openFrameWith browser, browser.extent(), position
    steps = browser.inspectors()
    browser.viewport.revealColumn steps[steps.length - 1]  if steps.length > 1
    browser

  # THE MEMBER `name` CHOSEN THROUGH MY FIRST INSPECTOR, as a person's clicks would choose it
  # (_chooseMemberThrough): the door that opens me ON a member (Widget.spawnInspector's opts.member:
  # "Open in a new inspector" on a member's row or on my body's step of my trail, the paint tools'
  # "Edit code"). Answers the inspector of mine that shows the member, or undefined where none does.
  chooseMember: (name) ->
    @_chooseMemberThrough @inspectors()[0], name

  # THE MEMBER `name` CHOSEN THROUGH `step`, an inspector of mine, as a person's clicks would choose it:
  # the one path of the door on a member (chooseMember, through my first step) and of my find's walks
  # (_walkTo: through my first step; _walkToTheClass: through a class's step). The step
  # shows the view that lists its subject's members first, as a press on that view's toggle shows it,
  # when another stands in it (InspectorWdgt.showMyFirstView: a widget's Children, a class's
  # Subclasses). Its view chooses the member when it lists members (MemberListWdgt.chooseMember: the
  # members of an object, a tool among them, or of a category). When it lists a CLASS'S CATEGORIES (the
  # step's subject a class's prototype), the member's category is chosen there first, as a click on its
  # row chooses it (ObjectListWdgt.chooseTheCategoryOfMember: a method's own category, "all" for a
  # method in none and for a field; a category already chosen there, a lone "all" my build chose, is
  # not pressed again), and the member is then chosen in that category's list, the inspector following
  # the step; a name that class's prototype does not answer chooses nothing. An inspector on one member
  # (a MemberRef subject: a lone editor) lists none and chooses nothing, nor does no step. No settle of
  # my own: each step the choice takes settles itself, one after the other. Answers the inspector of mine
  # that shows the member once the choice is made (InspectorWdgt.showsSubject), undefined where none does: a
  # name not answered, a member the list's toggles hide, no list.
  _chooseMemberThrough: (step, name) ->
    step?.showMyFirstView()
    lister = step?.view
    if lister?.chooseTheCategoryOfMember?
      return  unless lister.chooseTheCategoryOfMember name
      lister = @_inspectorsAfter(step)[0]?.view
    return  unless lister?.chooseMember?
    lister.chooseMember name
    member = MemberRef.of lister.inspectedObject, name
    (each for each in @inspectors() when each.showsSubject member)[0]

  # `subject` shown after `inspector`, mine, as one settle (showChoice says what that means); answers
  # the inspector that shows it, or the one a lone choice of mine showed after it (the core's answer,
  # which the settle hands back).
  showNextTo: (inspector, subject) ->
    @_settleLayoutsAfter => @_showNextToNoSettle inspector, subject

  # Every inspector following `inspector` is destroyed but the next one, when that one already shows
  # the subject: it is reloaded instead (my body among them: a member chosen again in the list before
  # it reloads its editor, as one step of its undo history). A new subject gets a new inspector, placed
  # where I place one (_placeNoSettle), on its first view. A column's width is its own
  # (InspectorWdgt.getDesiredDim), so a choice leaves every column it keeps at the width it had, but for
  # my set's spare room, which goes to whichever column is then my set's last
  # (InspectorRowWdgt.takesMySlack). Before anything goes, my set's scroll is held where the choice
  # found it when the choice removes a column of my set (_holdMyScrollNoSettle).
  #   Then my set's structure is reconciled, whatever the choice removed or added -- a reload or a
  # choice of no subject may do neither -- so a split button a person took out of a header, or put back
  # after its title, leads that header again after every choice, and a child a person attached to my
  # set is reconciled too (InspectorWdgt._reconcileSplitGripNoSettle; with nothing out of place it
  # changes nothing); its reconcile tells me, at its end, that my sequence may have changed.
  #   All of it while I am CHANGING MY CELLS (the flag): a body the choice removes builds no empty body
  # as it leaves, nor does an empty body a fresh body replaces, so no choice builds a body only to
  # destroy it a moment later; and the reconciles of my set the choice runs reconcile no strip and no
  # trail of mine. My structure is reconciled ONCE, after (_reconcileMyStructureNoSettle): the body the
  # choice placed, or an empty one where it left none; my strip shown or hidden as my set holds a column
  # or none, with its divider and its tab while it shows; and my trail, reconciled there once.
  #   BEFORE that reconcile, A WALK KEEPS ITS VIEW: the fresh inspector shows the view of the title
  # `inspector` names for the choice (InspectorWdgt.titleOfMyChoice: the title of a list of objects the
  # choice was made in, read as the choice finds it), when its subject offers that view
  # (InspectorWdgt._keepTheWalksViewNoSettle), through its switch -- so the reconcile, which may make a
  # LONE CHOICE in my last inspector's view (_noteMySequenceMayHaveChangedNoSettle), finds the view the
  # walk keeps, never the first one it replaces. A view that cannot be built leaves its first in its
  # place, and the error goes on out of this choice once the reconcile has run (in a finally), so by
  # then the choice has placed and reconciled everything it changes.
  #   ANSWERS the inspector the choice shows: the reloaded one, the fresh one, or, for a choice of no
  # subject, `inspector` itself, the chooser -- unless my reconcile made a LONE CHOICE after it (a class
  # chosen whose list opens on its lone "all", or a class's Categories shown again: the choice removed
  # everything after the inspector it shows, so whatever follows that one now is the lone choice's), and
  # then the inspector THAT shows, my last: the one a choice's reveal brings into view (showChoice), so the
  # column a lone choice adds is revealed as any choice's is.
  _showNextToNoSettle: (inspector, subject) ->
    @_changingMyCells = true
    try
      following = @_inspectorsAfter inspector
      reloaded = following[0]  if subject? and following[0]?.showsSubject subject
      if subject? and !reloaded?
        fresh = new InspectorWdgt subject
        walksView = inspector.titleOfMyChoice subject
      leaving = if reloaded? then following[1..] else following
      @_holdMyScrollNoSettle leaving
      @_removeInspectorsNoSettle leaving
      reloaded?._reloadNoSettle()
      @_placeNoSettle fresh  if fresh?
      @row._reconcileSplittersNoSettle()
    finally
      @_changingMyCells = false
    try
      fresh?._keepTheWalksViewNoSettle walksView
    finally
      @_reconcileMyStructureNoSettle()
    shown = reloaded ? fresh ? inspector
    @_inspectorsAfter(shown).pop() ? shown

  # A CHOICE THAT REMOVES COLUMNS LEAVES MY SET'S SCROLL WHERE IT FOUND IT. Asked by every choice, once,
  # before `leaving` -- what that choice removes -- goes: when a column of my set is among them, my set
  # is told to hold its viewport's offset as the choice found it, at the width its viewport stands at
  # (InspectorRowWdgt._holdScrollAtNoSettle: at that width its measure keeps that offset in reach, its
  # last column taking the room the removed ones leave, so its viewport's clamp has nothing to slide).
  # Any other choice leaves a hold an earlier one left as it stands: one that removes no column -- a
  # reload (the second click of a double-click), another member shown in my body below my set --
  # changes nothing in the set, so nothing may slide under the person's pointer; one that adds a column
  # leaves the hold to that column's reveal, which lets go of it if it scrolls, in its own settle
  # (InspectorRowViewportWdgt.revealColumn), as every scroll lets go of it (a stroke as it comes to
  # rest: InspectorRowViewportWdgt._scrollX says when). The offset and the width are read before
  # anything goes, as the choice found them. A core, inside the choice's settle.
  _holdMyScrollNoSettle: (leaving) ->
    columns = @row.columns()
    return unless (each for each in leaving when each in columns).length > 0
    @row._holdScrollAtNoSettle @viewport.getScrollX(), @viewport.width()

  #: structure

  # my inspectors following `inspector`, in order; none when it is no inspector of mine
  _inspectorsAfter: (inspector) ->
    mine = @inspectors()
    at = mine.indexOf inspector
    return [] if at < 0
    mine[at + 1..]

  # WHERE `inspector`, a fresh one of my sequence, stands: with my body below, a BODY -- it shows one
  # thing as text (InspectorWdgt.showsOneText), asked of the inspector, never of its subject -- in my
  # body's place (_placeBodyNoSettle); anything else, and everything with my body beside, at my set's
  # end (InspectorRowWdgt._addColumnNoSettle, which reconciles my set's splitters: a splitter between it
  # and the column before it, and its split button). A core: my build and a choice place one inside
  # their own settle, each reconciling my body's place after it.
  _placeNoSettle: (inspector) ->
    if @bodyPlace is "below" and inspector.showsOneText()
      @_placeBodyNoSettle inspector
    else
      @row._addColumnNoSettle inspector

  # `inspector`, a body, put in my body's place as a cell of my division stack: where the body standing
  # there stands (an empty one: a choice has removed any other), which is destroyed only THEN, so its
  # departure finds a body standing and needs nothing built; with none standing, after my last cell.
  # Its divider and its tab are my strip's reconcile's, which my build and a choice run after.
  _placeBodyNoSettle: (inspector) ->
    standing = @_bodyStanding()
    at = if standing? then @children.indexOf(standing) else undefined
    @_addNoSettle inspector, atIndex: at, layoutSpec: inspector.divisionBox('y')
    standing?._fullDestroyNoSettle()
    return

  # `inspectors`, all of them following one boundary of my sequence, destroyed, each telling the one
  # that held it that it left: a column, my set (InspectorRowWdgt._reactToChildRemoved), which
  # reconciles its splitters every time, the one before each going with it; my body, me
  # (_reactToChildRemoved), inside a choice, which reconciles my structure once, after.
  _removeInspectorsNoSettle: (inspectors) ->
    each._fullDestroyNoSettle() for each in inspectors
    return

  # MY STRUCTURE, its one rule, in two parts. With my body below (with it beside, I have no body's
  # place), MY BODY'S PLACE is never empty: an EMPTY body is built when no body stands. Then, my body
  # below or beside, WHAT FOLLOWS FROM MY SEQUENCE, which may have changed (a body I was opened on may
  # have gone, a choice may have placed one, or a column), mine to judge
  # (_noteMySequenceMayHaveChangedNoSettle): my window's title, a lone choice, my strip and its divider,
  # my trail and my steps' choice toggles, once for my build and once for each choice. Builds nothing
  # when nothing is out of place. Cores only:
  # my build, a choice and a child's departure run it inside their own settle.
  _reconcileMyStructureNoSettle: ->
    @_addEmptyBodyNoSettle()  if @bodyPlace is "below" and !@_bodyStanding()?
    @_noteMySequenceMayHaveChangedNoSettle()
    return

  # an EMPTY BODY, an inspector on no subject (InspectorWdgt's header says what it is), after my last cell
  _addEmptyBodyNoSettle: ->
    empty = new InspectorWdgt undefined
    @_addNoSettle empty, layoutSpec: empty.divisionBox('y')
    return

  # MY STRIP AND ITS DIVIDER, with my body below, their one rule. My STRIP OF LISTS, my set's viewport,
  # SHOWS exactly while my set holds a column (InspectorRowWdgt.columns), and HIDES while it holds none
  # -- collapsed (Widget._collapseNoSettle: it draws nothing and takes no room, so my body takes every
  # pixel my trail leaves) --: a browser opened on a member (a member list picked out of its inspector,
  # a member clicked in it: showChoice), or one whose last column a person took out. While it shows,
  # exactly one DIVIDER stands, right before my body -- every other divider of mine destroyed (a stray
  # one before my set's viewport, a second one before the body, one a person attached anywhere else in
  # my stack), one added there when none stands there --; while it hides, none does, since there is no
  # strip to size. Then my body's header re-derives its split button, the divider's tab, from it
  # (InspectorWdgt._reconcileSplitGripNoSettle: with no divider before the body, no tab). A set's viewport
  # a person took out of me is theirs, and stands as they left it. Run under my flag, in a try/finally:
  # the dividers it destroys tell me they left, and that must reconcile nothing again inside this run.
  # Builds nothing when nothing is out of place. A core, run where my sequence's note runs, inside the
  # settle of what told it, so the strip a choice hides or brings back is never laid out on the way.
  _reconcileMyStripNoSettle: ->
    return  unless @bodyPlace is "below" and (body = @_bodyStanding())?
    shows = @row.columns().length > 0
    @_changingMyCells = true
    try
      if @viewport.parent is @
        if shows then @viewport._unCollapseNoSettle() else @viewport._collapseNoSettle()
      kept = @splitterBefore body  if shows
      each._fullDestroyNoSettle()  for each in @_divisionCells() when @_isMySplitter(each) and each isnt kept
      @_addDividerBeforeNoSettle body  if shows and !kept?
      body._reconcileSplitGripNoSettle()
    finally
      @_changingMyCells = false
    return

  # a divider (InspectorDividerWdgt, down my stack) added right before `body`
  _addDividerBeforeNoSettle: (body) ->
    divider = new InspectorDividerWdgt()
    @_addNoSettle divider, atIndex: @children.indexOf(body), layoutSpec: divider.divisionBox('y')
    return

  #: notifications

  # A CHILD OF MINE LEFT ME (destroyed, or re-homed: a "Pick up", an "Attach", a drop into another
  # widget -- or re-added to me elsewhere, which also tells me). A divider that left me, however it left
  # (my reconcile's own removals and my teardown included), is told so first, and parts from the split
  # button joined to it (StackElementsSizeAdjustingWdgt.noteLeftMyStack). The rest not while I am
  # destroyed or being destroyed as a whole, not while I am changing my own cells (my build, a choice,
  # my strip's reconcile, my trail's rebuild: each rebuilds what it must itself), and not inside a layout pass
  # (an "Edit layout" slot the pass takes away tells me a child left, and what I would build there would
  # schedule layout mid-pass: my next reconcile outside a pass builds it): an inspector that left me,
  # not destroyed, re-derives its split button where it stands now (a body picked out sheds its tab);
  # then my structure is reconciled, which builds an empty body when my body left, then reconciles my
  # strip, its divider and the tab, and my trail (a fresh one first in me when it was my trail that
  # left).
  _reactToChildRemoved: (child) ->
    child.noteLeftMyStack?()
    return if @destroyed or @_beingFullDestroyed or @_changingMyCells or world?._recalculatingLayouts
    child._reconcileSplitGripNoSettle?()  unless child.destroyed or child.parent is @
    @_reconcileMyStructureNoSettle()

  #: lifecycle

  # Destroyed as a whole: flagged at entry, so every child my teardown destroys finds me being torn
  # down (_reactToChildRemoved) and nothing is built into a dying browser.
  _fullDestroyNoSettle: ->
    @_beingFullDestroyed = true
    super

  #: notifications

  # MY SEQUENCE MAY HAVE CHANGED: the ONE seat of what follows from it, told by my set at the end of
  # every reconcile of it (a choice's, and a person's "Pick up" or "Destroy" of a column's, which reaches
  # only my set) and by the reconcile of my structure (my build's, a choice's, and a child's departure
  # from me). What follows:
  #   Nothing while I am changing my cells (my build and a choice each run it once, at their end, in the
  # reconcile of my structure), once I am destroyed or while I am torn down whole (nothing is built into
  # a dying browser), or inside a layout pass (an "Edit layout" slot the pass takes away tells my set a
  # child left, and a band built there would schedule layout mid-pass). There I change nothing, as an
  # inspector's split button waits (InspectorWdgt._reconcileSplitGripNoSettle): a skipped rebuild leaves
  # my band as it stood until my next reconcile outside a pass, naming the levels it was built for; a
  # press on it derives my levels again (revealTrailLevel), so its index meets a real level or reveals
  # nothing. A slot leaves my set's columns as they stood, so my strip and my name have nothing to follow.
  #   A LONE CHOICE first (_chooseALoneChoiceNoSettle): my last inspector's view chooses its one row when
  # a list of one needs no choice (a class that names no category: its "all"), as that list opens, and
  # the choice, a choice of mine like any other, reconciles everything below for the sequence it leaves,
  # so nothing more is done here. Else:
  #   MY STRIP AND ITS DIVIDER, with my body below: shown while my set holds a column, hidden while it
  # holds none (_reconcileMyStripNoSettle); MY TRAIL (_reconcileMyTrailNoSettle); each step's CHOICE
  # TOGGLES, lit exactly while the step after it shows their choice (_reflectWhatFollowsEachStep); and,
  # last, MY NAME, read off the sequence they followed: my window re-titled when my name is another than
  # the one it was last given (_retitleMyWindowWhenMyNameChangedNoSettle).
  _noteMySequenceMayHaveChangedNoSettle: ->
    return if @_changingMyCells or @destroyed or @_beingFullDestroyed or world?._recalculatingLayouts
    return if @_chooseALoneChoiceNoSettle()
    @_reconcileMyStripNoSettle()
    @_reconcileMyTrailNoSettle()
    @_reflectWhatFollowsEachStep()
    @_retitleMyWindowWhenMyNameChangedNoSettle()
    return

  # MY WINDOW RE-TITLED WHEN MY NAME IS ANOTHER than the one it was last given (_nameGiven): my name
  # read (colloquialName) and kept, and the window whose content I am re-derives its title from it
  # (FrameWdgt.noteContentsNameMayHaveChanged), through its label's NoSettle cores, settling nothing.
  # With my name the same, that window's title is left as it stands, so a title something else gave it
  # stands until my name changes. Asked by my sequence's note and by a step's rename
  # (noteAStepsNameChangedNoSettle). A core, inside the settle of what told them.
  _retitleMyWindowWhenMyNameChangedNoSettle: ->
    name = @colloquialName()
    return if name is @_nameGiven
    @_nameGiven = name
    @parent.noteContentsNameMayHaveChanged()  if @parent?.isMyContents?(@) and @parent.noteContentsNameMayHaveChanged?
    return

  # A LIST OF ONE NEEDS NO CHOICE (decision D13): when my LAST inspector -- the step nothing follows --
  # shows a view whose one row stands for the whole of its subject (a class's categories list of a class
  # that names no category, its one row "all": ObjectListWdgt.markMyLoneChoice), that row is chosen, as
  # a person's press on it would choose it, and HERE, at my one seat, never by the list on its own: the
  # inspector asks its view to mark its row chosen, dispatching nothing
  # (InspectorWdgt.markMyViewsLoneChoice), and I show the object it answers after that inspector
  # (_showNextToNoSettle), in the settle my note runs in. ONLY AS THE LIST OPENS (D13's words): a list
  # answers its lone choice the first time it is asked after it opens -- its every read, the first and
  # those a person's gesture asks, and its reload, its subject chosen again -- and never otherwise
  # (ObjectListWdgt.markMyLoneChoice), so a departure that leaves a class's column my last step with its
  # "all" unchosen -- a person's Destroy of the column after it, a "Pick up" of the comment my body shows
  # -- chooses nothing, and neither does a copy or a restore of a list before a press reads it; a row
  # chosen already stands, and a view a person took out chooses nothing. So a class chosen opens on "all"
  # chosen, its members in the column after it, and so does a class whose walk shows no other view (a
  # choice keeps a walk's view before its reconcile reaches me: _showNextToNoSettle), a class's
  # Categories shown again or its lit toggle pressed, and the class chosen again. The column the choice
  # adds is REVEALED as any choice's column is, after the choice that made it: that choice's own answer
  # names it (_showNextToNoSettle), and its reveal brings it whole into view (showChoice); my build's,
  # once my window stands (openInAWindowOn). Answers whether I chose. A core, inside the settle of what
  # told my note.
  _chooseALoneChoiceNoSettle: ->
    sequence = @inspectors()
    last = sequence[sequence.length - 1]
    choice = last?.markMyViewsLoneChoice()
    return false  unless choice?
    @_showNextToNoSettle last, choice
    true

  # EACH STEP'S CHOICE TOGGLES (a class's Comment) SHOW WHAT FOLLOWS IT: every inspector of my sequence
  # is handed the one following it (undefined for my last), and lights a choice's toggle exactly while
  # that one shows the choice's subject (InspectorWdgt.reflectWhatFollowsMe: a class's column lights
  # Comment while my body shows that class's comment). Read off my sequence as it stands, at my one
  # seat, and whenever a step's view left it or came back to it (noteWhatAStepShowsMayHaveChanged), so
  # a toggle is lit only while what follows it shows its choice. Paint only.
  _reflectWhatFollowsEachStep: ->
    sequence = @inspectors()
    each.reflectWhatFollowsMe sequence[k + 1]  for each, k in sequence
    return

  # WHAT A STEP OF MINE SHOWS MAY HAVE CHANGED, my sequence the same: an inspector of mine
  # whose view a person took out of it, or attached to it again (InspectorWdgt._reactToChildRemoved,
  # _reactToChildAdded), shows its subject no more, or again (InspectorWdgt.showsSubject), which no
  # reconcile of mine hears -- the steps are the same. So each step's choice toggles show what follows
  # them again (_reflectWhatFollowsEachStep): a class's Comment is lit exactly while my body shows that
  # class's comment, never over the empty place its editor left. Not once I am destroyed or while I am
  # torn down whole, nor while I am changing my cells (my build and a choice reflect them once, at their
  # end). Paint only.
  noteWhatAStepShowsMayHaveChanged: ->
    return if @destroyed or @_beingFullDestroyed or @_changingMyCells
    @_reflectWhatFollowsEachStep()
    return

  # A STEP OF MINE, `inspector`, NAMES ITS SUBJECT ANEW, my sequence the same: its subject followed a
  # rename (InspectorWdgt._codeChangedNoSettle: a category another list renamed), which no reconcile of
  # mine hears -- the steps are the same. So my trail is reconciled (_reconcileMyTrailNoSettle, which
  # builds nothing while it names my levels as they stand), and my window re-titled when my name is
  # another (_retitleMyWindowWhenMyNameChangedNoSettle): my first step renamed, or, in the code browser,
  # the step my trail's last level names. An inspector that is no step of my sequence (inspectors: one a
  # person attached into a column) names nothing of mine. Not once I am destroyed or while I am torn down
  # whole, not while I am changing my cells, and not inside a layout pass, as my sequence's note
  # (_noteMySequenceMayHaveChangedNoSettle). A core, inside the settle of what told the step.
  noteAStepsNameChangedNoSettle: (inspector) ->
    return if @destroyed or @_beingFullDestroyed or @_changingMyCells or world?._recalculatingLayouts
    return unless inspector in @inspectors()
    @_reconcileMyTrailNoSettle()
    @_retitleMyWindowWhenMyNameChangedNoSettle()
    return

  #: trail

  # MY TRAIL, its one rule: the band standing first in me names my levels as they stand (_trailLevels).
  # Builds nothing when it does (_trailNames), as every reconcile of the tool builds nothing when
  # nothing is out of place; rebuilt otherwise (_rebuildMyTrailNoSettle). A core, run where my sequence's
  # note runs.
  _reconcileMyTrailNoSettle: ->
    levels = @_trailLevels()
    @_rebuildMyTrailNoSettle levels  unless @_trailNames levels
    return

  # DOES MY TRAIL, AS IT STANDS, NAME `levels`? It stands in me, and its BUTTONS -- its pieces that press
  # revealTrailLevel at me -- are one per level, in order, each with its face standing in it, the face's
  # text the level's name, and the button's argument the level's index. It reads FIELDS of the band's
  # pieces as they stand, never a laid-out size: each piece's target and action, a button's argument
  # (argumentToAction1), its face (faceWidget) and that face's text. The chevrons, gaps and spring
  # between the buttons are not read: they follow from the count and from Find… standing (the gap before
  # it), so one a person took out of the band stays out until my levels change. And it holds my FIND…
  # button, the piece that presses findByNamePopout at me, exactly while I offer one (_offersFind): what
  # my first step offers can change while every level keeps its name -- the code browser's packages,
  # which name no level, taken out of it leave it no level either.
  _trailNames: (levels) ->
    return false  unless @trail?.parent is @
    holdsFind = @trail.children.some (each) => each.target is @ and each.action is "findByNamePopout"
    return false  unless holdsFind is @_offersFind()
    buttons = (each for each in @trail.children when each.target is @ and each.action is "revealTrailLevel")
    return false  unless buttons.length is levels.length
    buttons.every (button, k) ->
      button.argumentToAction1 is k and button.faceWidget?.parent is button and button.faceWidget.text is levels[k].name

  # MY TRAIL BUILT AFRESH, naming `levels`: a fresh band; then the one it replaces, while it stands in
  # me, destroyed, and the fresh one added where it stood -- a trail a person took out of me is theirs,
  # and stays where they put it, and the fresh one stands first in me. Rebuilt whole rather than re-led:
  # nothing holds the band but me, and a band has one re-lead core, for a lead
  # (BandWdgt._replacePiecesBeforeNoSettle). Run under my flag, in a try/finally: the band it destroys
  # tells me it left, and that must rebuild nothing inside this run. A core: my trail's reconcile runs it
  # inside the settle of what told my sequence's note, and the fresh band, an orphan as it is made,
  # settles only itself (orphan-settledness: `new X()` returns settled), as my build's and a choice's
  # fresh parts do.
  _rebuildMyTrailNoSettle: (levels) ->
    fresh = new BandWdgt WorldWdgt.theme.footerBandHeight, (@_trailItems levels), rule: "bottom"
    @_changingMyCells = true
    try
      at = 0
      if @trail?.parent is @
        at = @children.indexOf @trail
        @trail._fullDestroyNoSettle()
      @trail = fresh
      @_addNoSettle @trail, atIndex: at, layoutSpec: @trail.divisionBox('y')
    finally
      @_changingMyCells = false
    return

  # MY TRAIL'S PIECES, a band of plain buttons at a footer band's metrics, the house's one statement of
  # such a band (footerInset in, footerGap between two buttons, footerInset at its end; its height
  # footerBandHeight, its rule along its BOTTOM, the line between it and my set): one SimpleButtonWdgt
  # per level of `levels` (_trailLevels), its face the level's name, pressing revealTrailLevel with the
  # level's INDEX as its argument, never a widget; and between two buttons the menu row's submenu mark, drawn
  # (MenuRowIndicatorWdgt ChevronRightIconAppearance), in a square of inspectorTrailChevronSize, in its
  # own ink (inspectorTrailChevron), its INK footerGap clear of each button: the gaps beside it are
  # footerGap less the part of its square its ink leaves empty on that side
  # (ChevronRightIconAppearance.inkSpanX, as a menu row aligns its own chevron by its ink:
  # MenuItemWdgt._submenuChevronInkSpan). The band centres every piece down itself, and the chevron's
  # ink is centred in its square, so the ink stands on the buttons' centre line. After the spring, while
  # I offer it (_offersFind), footerGap and my FIND… button: a plain button too, its face the words
  # "Find…" (wording, its "…" saying it asks first), pressing findByNamePopout. The spring is the one
  # piece that takes the band's slack (BandWdgt) and the gap before Find… is fixed, so wherever the band
  # holds every piece whole, Find… stands footerInset short of its right end however many steps stand
  # before it, and where the steps fill the band and leave the spring nothing, Find… still stands
  # footerGap clear of the last of them, as a footer band's right group stands footerGap after its left
  # group (FooterBandLayout). A band longer than my width squeezes every piece, Find… and its gap with
  # the steps (StackLayoutEngine, its first regime), so the gap narrows with them and never closes. With
  # no step (a person took my only column out, and my body shows nothing) the band holds its insets and
  # its spring alone.
  _trailItems: (levels) ->
    theme = WorldWdgt.theme
    side = theme.inspectorTrailChevronSize
    [inkLeft, inkRight] = ChevronRightIconAppearance.inkSpanX side
    items = [theme.footerInset]
    for level, k in levels
      if k > 0
        chevron = new MenuRowIndicatorWdgt ChevronRightIconAppearance, glyphSize: side, color: theme.inspectorTrailChevron
        items.push theme.footerGap - inkLeft, chevron, theme.footerGap - (side - inkRight)
      items.push new SimpleButtonWdgt target: @, action: "revealTrailLevel", arg1: k, face: level.name
    items.push BandWdgt.SPRING
    if @_offersFind()
      items.push theme.footerGap, new SimpleButtonWdgt target: @, action: "findByNamePopout", face: "Find…"
    items.concat [theme.footerInset]

  # DO I OFFER FIND…? While my first step lists names -- the packages, a package's classes, a class's
  # categories, an object's members --, and never while it shows one text (InspectorWdgt.showsOneText: a
  # member, or a class's comment, opened alone) or while I show nothing (a person took my only column
  # out): there is no name there to find. Derived from my sequence each time it is asked, never stored:
  # by my trail's pieces (_trailItems) and by its reconcile (_trailNames).
  _offersFind: ->
    first = @inspectors()[0]
    first? and not first.showsOneText()

  # IS `subject` THE CODE BROWSER'S ROOT -- THE PACKAGES: a value of the tool
  # (InspectorWdgt.isAValueOfTheTool) that answers namesThePackages (PackagesRef; never PackagesRef's own
  # prototype, a class)? The root every path of the code browser starts from, which nobody chose. The ONE
  # statement of what makes a browser THE CODE BROWSER -- a browser whose first step is on the packages
  # (MenusHelper.openCodeBrowser builds one; a browser on a package, a class or a member opened apart is
  # none) -- asked of the subject a browser is built on, for its width (defaultExtent) and its strip's
  # height (_stateMyStripNoSettle), and of my first step's subject, for my name (colloquialName) and for
  # my trail's steps (_trailSteps).
  @_isTheCodeBrowsersRoot: (subject) ->
    InspectorWdgt.isAValueOfTheTool(subject) and subject.namesThePackages?() is true

  # MY TRAIL'S STEPS: the steps of my sequence (inspectors) that name a level, in order -- every one but
  # a first step on THE PACKAGES (_isTheCodeBrowsersRoot), which nobody chose and so names no level. An
  # empty body is no step. Read by my levels (_trailLevels) and by what a level's button opens apart
  # (toOpenInANewInspectorBy), so a level's index names one step for both.
  _trailSteps: ->
    sequence = @inspectors()
    if InspectorBrowserWdgt._isTheCodeBrowsersRoot sequence[0]?.inspectedObject then sequence[1..] else sequence

  # MY TRAIL'S LEVELS, derived from my sequence each time they are asked, never stored: one per step of
  # my trail (_trailSteps), in order, each its NAME (_nameOfLevel) and the COLUMN a press on it brings
  # into view -- the step before it in my sequence, where it was chosen (with my body below, the body's
  # level is my set's last column, the list it was chosen in; a package's, the packages' column, which
  # names no level of its own), and, for my first step, which nobody chose, its own.
  _trailLevels: ->
    sequence = @inspectors()
    for inspector in @_trailSteps()
      chooser = sequence[sequence.indexOf(inspector) - 1]
      {name: (@_nameOfLevel inspector, chooser), column: (chooser ? inspector)}

  # HOW MY TRAIL NAMES `inspector`, a step of my sequence, `chooser` the step before it (undefined for my
  # first): as `chooser` names the choice made in it (InspectorWdgt.nameOfMyChoice: "Class
  # RectangleWdgt", "Child Rectangle 2"), else as the step names itself (InspectorWdgt.trailNameOfMySubject:
  # its subject's name read as its header reads it, in sentence case where the words are ours,
  # "Rectangle", "Point", and as it is where they are data, "color", "RectangleWdgt"). Text either way,
  # and read so that naming a step throws nowhere its header's title did not: my trail is never what
  # stops me opening.
  _nameOfLevel: (inspector, chooser) ->
    chooser?.nameOfMyChoice(inspector.inspectedObject) ? inspector.trailNameOfMySubject()

  # A PRESS ON A LEVEL OF MY TRAIL. Slot 3 is the level's INDEX, my trail's button's argument -- never a
  # widget: a button holding a column would name a corpse once that column is gone --, and slots 1 and
  # 2, the button and its subject, carry nothing I need: the level of that index revealed (_revealLevel).
  revealTrailLevel: (ignored, ignored2, index) ->
    @_revealLevel index

  # MY LEVEL AT `index` REVEALED, the one door of a reveal of my trail's: a press on a level's button
  # (revealTrailLevel) and the end of every walk of my find (_walkTo), which reveals my last level. The
  # levels are derived again (_trailLevels, the derivation my band is reconciled to: an index meets the
  # level of that index as my sequence stands now -- the very one my band names, unless a layout pass
  # left my band standing over a sequence that changed (_noteMySequenceMayHaveChangedNoSettle) -- and an
  # index past them reveals nothing), and that level's column is brought whole into view by my set's
  # viewport, the least way (InspectorRowViewportWdgt.revealColumn: a column not of my set, my body below
  # among them, moves nothing), then the row chosen in it into its list's view
  # (InspectorWdgt.revealMyChosenRow): I never reach into a column's list. No settle of my own: the reveal
  # settles itself, letting go of a hold a choice left on my set when it moves it, and the row's scroll is
  # its list's, applied at once.
  _revealLevel: (index) ->
    level = @_trailLevels()[index]
    return unless level?
    # settling-call-sanctioned: I am reached only where no settle or pass is open -- a press on a level's
    # button (revealTrailLevel) and the end of a walk of my find (_walkTo), at my find's prompt's OK or a
    # row of its menu pressed, each at event time, or at a lazy part's arrival, a promise's continuation --,
    # and my set's viewport's own settle, its scroll laid out where it rests, is the point
    @viewport.revealColumn level.column
    level.column.revealMyChosenRow()
    return

  #: finding

  # A PRESS ON MY TRAIL'S FIND… BUTTON (_trailItems): the house's one-line text prompt, by the hand, for
  # a name to find, opened EMPTY -- a name is typed, never edited from one offered --, whose OK, or Enter
  # in its field (PromptWdgt.accept), hands what was typed to my find (findByName). The four slots of the
  # button's dispatch carry nothing I need.
  findByNamePopout: ->
    @prompt "find by name:", @, "findByName", defaultContents: ""

  # MY FIND: the name typed into my Find… prompt (findByNamePopout), as its OK delivers it, or the
  # words of a row of the menu a find opens (findChosen) -- the one seat every find starts at, in three
  # phases. A name of nothing but spaces is no name: it does nothing, and says nothing; nor does any
  # name once I am destroyed, or while I offer no Find… (_offersFind: I show nothing, or one text), as a
  # prompt or a menu pinned by a person may deliver one then. Any other, its spaces trimmed, BEGINS a
  # find, my last one (_findsBegun), and is READ and MATCHED (_whatANameFinds), and what it found is
  # ANSWERED: ONE thing, and I walk to it, as a person's clicks would (_walkToWhatWasFound); SEVERAL, a
  # menu of them by the hand, one row each (_popUpWhatWasFound) -- unless they are more than
  # MOST_FOUND_LISTED, and then a bubble says how many, and what more to type
  # (_wordsOfTooManyFound) --; NOTHING, and a bubble says so (_wordsOfNothingFound). A bubble quotes
  # the name as data, its case its own (as a refusal quotes a name: PackageRef._whyANewClassCannotBeNamed).
  findByName: (text) ->
    name = text.trim()
    return if name is "" or @destroyed or !@_offersFind()
    @_findsBegun++
    found = @_whatANameFinds name
    if found.length is 1
      @_walkToWhatWasFound found[0]
    else if found.length > InspectorBrowserWdgt.MOST_FOUND_LISTED
      @inform InspectorBrowserWdgt._wordsOfTooManyFound found, name
    else if found.length > 1
      @_popUpWhatWasFound found
    else
      @inform @_wordsOfNothingFound name
    return

  # WHAT A FIND THAT FOUND NOTHING SAYS, `name` the name typed, quoted as data: in a browser of classes
  # (my code browser, a browser on a package: _packagesMyFindSearches), that no class's or member's name
  # begins so; in any other, that no member of my first step's subject does, the subject named as my
  # trail names its level (_nameOfLevel). Its lines broken where a bubble's break.
  _wordsOfNothingFound: (name) ->
    first = @inspectors()[0]
    return 'no class or member\nbegins "' + name + '"'  if @_packagesMyFindSearches(first)?
    'no member of\n' + @_nameOfLevel(first) + ' begins\n"' + name + '"'

  # WHAT A FIND THAT FOUND MORE THAN MOST_FOUND_LISTED SAYS, `found` what it found and `name` the name
  # typed, quoted as data: how many names begin so, and that more of the name is to be typed -- or, where
  # they are members of several classes (_classesOfTheMembersFound), how many classes have one, and that
  # its class is to be typed too, as "Class.member" reads one: more of a member's whole name, typed,
  # narrows nothing. Its lines broken where a bubble's break.
  @_wordsOfTooManyFound: (found, name) ->
    classes = InspectorBrowserWdgt._classesOfTheMembersFound found
    return classes.length + ' classes have\n"' + name + '": type its\nclass too, as Class.' + name  if classes.length > 1
    found.length + ' names begin\n"' + name + '": type more\nof the name'

  # THE CLASSES WHOSE MEMBERS `found` NAMES, by name, each once, in the order found: none where it names
  # classes, or members of my first step's subject, which names no class. The one statement of "members
  # of several classes", read by my find's menu's title (_popUpWhatWasFound) and its bubble's words
  # (_wordsOfTooManyFound). A query.
  @_classesOfTheMembersFound: (found) ->
    classes = []
    classes.push each.className  for each in found when each.memberName? and each.className? and each.className not in classes
    classes

  # A ROW OF THE MENU A FIND OPENS, CHOSEN (_popUpWhatWasFound): slot 3 is the row's words, which name
  # what it found as a find reads a name ("Point3D", "Point.add", "color": _wordsOfWhatWasFound), found
  # again by my find (findByName), so the row is honoured as my sequence and the page stand at the
  # press: a menu stands while what it found may change under it. Slots 1 and 2, the row and its menu's
  # subject, carry nothing I need.
  findChosen: (ignored, ignored2, words) ->
    @findByName words

  # READ AND MATCHED: WHAT `name` FINDS in me, a list, each thing found an object naming as much of it as
  # the name does -- `className` and `packageName` (the package holding the class) for a class, and
  # `memberName` for a member, of that class or of my first step's subject. In my CODE BROWSER (my first
  # step on the packages) and in a browser on a PACKAGE, among the classes those packages hold
  # (_packagesMyFindSearches, _foundAmongClasses); in any other browser of mine, among the members of my
  # first step's subject (_foundAmongMembers). Asked while I offer Find… (findByName), so a first step
  # stands.
  _whatANameFinds: (name) ->
    first = @inspectors()[0]
    packages = @_packagesMyFindSearches first
    if packages? then @_foundAmongClasses(name, packages) else @_foundAmongMembers(name, first)

  # THE PACKAGES MY FIND SEARCHES, by name, while my first step, `first`, lists names of classes: every
  # package this artifact ships, a lazy part's not loaded yet among them (PartsRegistry.partNames), in my
  # code browser (_isTheCodeBrowsersRoot); the one package `first` stands on in a browser on a package
  # (namesPackage: PackageRef); undefined in any other browser of mine.
  _packagesMyFindSearches: (first) ->
    subject = first.inspectedObject
    return world.parts.partNames()  if InspectorBrowserWdgt._isTheCodeBrowsersRoot subject
    [subject.name]  if InspectorWdgt.isAValueOfTheTool(subject) and subject.namesPackage?

  # WHAT `name` FINDS AMONG THE CLASSES OF `packages` (_classesIn). The name is ONE word, or a class's
  # and a member's, the two separated by a space, a "." or ">>" ("Point add", "Point.add",
  # "Point>>add"); more words than two, or a separator with no word beside it, name nothing. A class's
  # and a member's: the members, of every class the first word names (_entriesNamed), that the second
  # names (_membersNamed, each such class's members its list of every member shows with Inherited on).
  # One word, the first of these that finds anything: the CLASS it is the name of (_entriesNamedExactly);
  # else the members it names of the class I stand on (_chosenClassName), the one it IS the name of, else
  # every one it begins (_membersNamed); else the CLASSES it begins (_entriesBegunBy); else the members it
  # names that a class DECLARES, each class's own (opts.ownOnly), among every class defined here. So a
  # member of the class a person stands on is found before a class whose name merely begins so.
  _foundAmongClasses: (name, packages) ->
    words = name.split /\s*>>\s*|\s*\.\s*|\s+/
    return []  if words.length > 2 or "" in words
    [classWord, memberWord] = words
    classes = InspectorBrowserWdgt._classesIn packages
    return InspectorBrowserWdgt._membersNamed memberWord, InspectorBrowserWdgt._entriesNamed(classWord, classes, "className")  if memberWord?
    exact = InspectorBrowserWdgt._entriesNamedExactly classWord, classes, "className"
    return exact  if exact.length > 0
    chosen = @_chosenClassName()
    ofTheChosen = InspectorBrowserWdgt._membersNamed classWord, (each for each in classes when each.className is chosen)
    return ofTheChosen  if ofTheChosen.length > 0
    begun = InspectorBrowserWdgt._entriesBegunBy classWord, classes, "className"
    return begun  if begun.length > 0
    InspectorBrowserWdgt._membersNamed classWord, classes, ownOnly: true

  # THE CLASSES MY FIND SEARCHES, each {className, packageName}, sorted by the class's name: every class
  # each package of `packages` holds, a lazy part's that the page does not define yet among them
  # (PackageRef.namesOfMyClasses: the build's manifest names those), so a find names a class before its
  # part is in. Asked by my find (_foundAmongClasses), by a walk to a class's category
  # (standOnTheCategory) and by a find in code (_whatCodeNames), which has no browser of mine to ask. A
  # query.
  @_classesIn: (packages) ->
    classes = []
    for packageName in packages
      classes = classes.concat ({className, packageName} for className in (new PackageRef packageName).namesOfMyClasses())
    classes.sort (a, b) -> if a.className < b.className then -1 else if a.className > b.className then 1 else 0

  # THE CLASS I STAND ON, its name, the class a find takes a lone member's name to be of: the subject of
  # the first step of my sequence on a class's prototype (isAClassPrototype) -- the class chosen in my
  # package's list --; undefined while none stands.
  _chosenClassName: ->
    (each.inspectedObject.constructor.name for each in @inspectors() when isAClassPrototype each.inspectedObject)[0]

  # WHAT `word` NAMES AMONG THE MEMBERS OF `classes` (each {className, packageName}), each thing found
  # {className, packageName, memberName}, in the order _membersOf lists them: those `word` names
  # (_entriesNamed, over every class's members at once, so an exact name anywhere outranks a beginning
  # anywhere).
  @_membersNamed: (word, classes, opts = {}) ->
    InspectorBrowserWdgt._entriesNamed word, InspectorBrowserWdgt._membersOf(classes, opts), "memberName"

  # THE MEMBERS OF `classes` (each {className, packageName}), each {className, packageName, memberName},
  # in the classes' order, then each class's members' (sorted): of each class this page defines (a lazy
  # part's not loaded yet has no members to name), the names a fresh list of every member of it shows
  # (MemberListWdgt.namesAFreshListShows) -- with Inherited on, every member its chain holds, or, with
  # opts.ownOnly, only those the class declares. What my find matches a typed name against
  # (_membersNamed) and a find in code a whole one (_whatCodeNames). A query.
  @_membersOf: (classes, opts = {}) ->
    members = []
    for each in classes when isAClassPrototype classNamed(each.className)?.prototype
      names = MemberListWdgt.namesAFreshListShows classNamed(each.className).prototype, inherited: !opts.ownOnly
      members = members.concat ({className: each.className, packageName: each.packageName, memberName} for memberName in names)
    members

  # WHAT `name` FINDS AMONG THE MEMBERS OF MY FIRST STEP'S SUBJECT, `first` that step: `name`, read
  # whole, a member's name, each thing found {memberName}. Read as the step stands, its view never
  # switched to read it -- only a walk to a member found switches it (_chooseMemberThrough) --, so a find
  # that finds nothing, or opens a menu a person dismisses, leaves a widget's Children shown, and what
  # follows the step, as they stood. The names offered are the ones its view lists with its Inherited
  # toggle on and its other toggles as they stand, where its view is a list of members
  # (MemberListWdgt.namesListedWithInherited); else -- a class's prototype, whose step lists its
  # categories, and a widget whose Children stand where its Members would -- the ones a fresh list of
  # every member of the subject shows with Inherited on (MemberListWdgt.namesAFreshListShows), the list
  # the walk's switch builds; none for a value of the tool (a member, a class's comment: one text). So a
  # member only Inherited hid is found, and the walk turns Inherited on for it
  # (MemberListWdgt.chooseMember), and one another toggle hides is not. A name names what _entriesNamed
  # says.
  _foundAmongMembers: (name, first) ->
    holder = first.inspectedObject
    names = first.view?.namesListedWithInherited?()
    names ?= MemberListWdgt.namesAFreshListShows(holder, inherited: true)  unless InspectorWdgt.isAValueOfTheTool holder
    InspectorBrowserWdgt._entriesNamed name, ({memberName} for memberName in (names ? [])), "memberName"

  # THE ENTRIES `text` NAMES among `entries`, each read by its field `key` (its class's or its member's
  # name), in their order, case set aside: those whose name IS the text (_entriesNamedExactly), and only
  # where none is, every one whose name BEGINS with it (_entriesBegunBy). So "point" finds the class
  # Point however many names begin with it, and "poi" finds every one that does. A query.
  @_entriesNamed: (text, entries, key) ->
    exact = InspectorBrowserWdgt._entriesNamedExactly text, entries, key
    if exact.length > 0 then exact else InspectorBrowserWdgt._entriesBegunBy text, entries, key

  # THE ENTRIES WHOSE NAME IS `text`, each read by its field `key`, in their order, case set aside -- the
  # one whose case is the text's too, where there is one (of "Point" and "point", "point" names the second
  # alone; "POINT", both). A query.
  @_entriesNamedExactly: (text, entries, key) ->
    lower = text.toLowerCase()
    exact = (each for each in entries when each[key].toLowerCase() is lower)
    caseExact = (each for each in exact when each[key] is text)
    if caseExact.length > 0 then caseExact else exact

  # THE ENTRIES WHOSE NAME IS `text`, IN ITS CASE, each read by its field `key`, in their order: a name
  # selected whole, which a find in code reads (_whatCodeNames), where a typed one sets case aside
  # (_entriesNamedExactly). A query.
  @_entriesNamedInCase: (text, entries, key) ->
    (each for each in entries when each[key] is text)

  # THE ENTRIES WHOSE NAME BEGINS WITH `text`, each read by its field `key`, in their order, case set
  # aside (a name that IS the text among them). A query.
  @_entriesBegunBy: (text, entries, key) ->
    lower = text.toLowerCase()
    (each for each in entries when each[key].toLowerCase().startsWith lower)

  # THE MENU OF WHAT A FIND FOUND where it found several (findByName), by the hand, my own: titled by
  # what its rows name -- "Which member?" where every row names a member of one class or of my first
  # step's subject, "Which class?" where they name classes, or members of several
  # (_classesOfTheMembersFound) --, a NAME title, our words, written in sentence case and shown, as a
  # pop-up shows every name title, in capitals (MenuWdgt.titleKind: "WHICH CLASS?"); one row per thing
  # found, in the order found, reading the words that name it AS THEY ARE WRITTEN, data, never re-cased
  # (_wordsOfWhatWasFound: "Point3D", "Point.add", "color"), pressing findChosen with those words.
  _popUpWhatWasFound: (found) ->
    ofOneClass = found.every((each) -> each.memberName?) and InspectorBrowserWdgt._classesOfTheMembersFound(found).length <= 1
    menu = new MenuWdgt @, target: @, title: (if ofOneClass then "Which member?" else "Which class?")
    for each in found
      words = InspectorBrowserWdgt._wordsOfWhatWasFound each
      menu.addMenuItem words, @, "findChosen", arg1: words
    menu.popUpAtHand()
    return

  # THE WORDS THAT NAME `found`, a thing a find found, as a find reads a name: a class's name, a
  # member's, or the two joined by a "." ("Point.add"), each as it is written.
  @_wordsOfWhatWasFound: (found) ->
    (each for each in [found.className, found.memberName] when each?).join "."

  # A WALK TO WHAT A FIND FOUND (findByName), `found` naming a member, a class, or a member of a class
  # (_walkTo). A MEMBER of my first step's subject: at once. A CLASS, and a member of it: once the
  # package holding the class is in (whenPartsAreIn: INLINE where it is, as every part is on the suite's
  # pages; a lazy part not loaded yet loads first, and the walk is made as it arrives only while I stand
  # where the find stood as it began -- _standsWhereAFindStood: no later find begun, my steps on the
  # subjects they were on --, else nothing is done and nothing said; a load that fails says so in a bubble
  # by the hand, under the same conditions).
  _walkToWhatWasFound: (found) ->
    if found.className?
      stood = @_whereIStandForAFind()
      InspectorBrowserWdgt.whenPartsAreIn [found.packageName], @, (=> @_standsWhereAFindStood stood), => @_walkTo found
    else
      @_walkTo found
    return

  # THE WALK ITSELF, through the doors a person's clicks go through, each level chosen as a click
  # chooses it, and one chosen already and followed not pressed again (InspectorBrowserWdgt.showsAfter):
  # to a member of my first step's subject, through that step (_chooseMemberThrough, the door on a
  # member's own path); to a class, and a member of it, from my first step (_walkToTheClass). Then my
  # last level is revealed, as a press on its button reveals it (_revealLevel): its column whole in my
  # set's view and its row in its list's, so a walk shows where it ends -- a find of what is chosen
  # already, which presses nothing, among them.
  _walkTo: (found) ->
    if found.className? then @_walkToTheClass found else @_chooseMemberThrough @inspectors()[0], found.memberName
    @_revealLevel @_trailLevels().length - 1
    return

  # THE WALK TO A CLASS, and to a member or a category of it, its package in: in my code browser, the
  # package's row chosen in my first step's list, the packages' (a browser on a package starts at its own
  # first step); then the class's row in the package's list that follows (_chooseRowIn); then, for a
  # member, the member chosen through the class's step (_chooseMemberThrough: its own category, then its
  # row); for a category (`categoryName`: a walk to a class's category, standOnTheCategory), the
  # category's row in the class's step's list of its categories (_chooseRowIn). A level whose row chooses
  # no step that follows it stops the walk where it stands.
  _walkToTheClass: (found) ->
    first = @inspectors()[0]
    inTheCodeBrowser = InspectorBrowserWdgt._isTheCodeBrowsersRoot first?.inspectedObject
    packageStep = if inTheCodeBrowser then @_chooseRowIn(first, found.packageName) else first
    classStep = @_chooseRowIn packageStep, found.className
    @_chooseMemberThrough classStep, found.memberName  if classStep? and found.memberName?
    @_chooseRowIn classStep, found.categoryName  if classStep? and found.categoryName?
    return

  # STANDING ON A CLASS'S CATEGORY: in me, a browser of classes (my code browser, a browser on a package:
  # _packagesMyFindSearches), the class `className` among the classes my find searches (_classesIn) is
  # walked to as a find of it walks (_walkToWhatWasFound: its package in first), its category
  # `categoryName` chosen at the walk's end (_walkToTheClass), and the walk's last level revealed
  # (_walkTo), the category's row scrolled into its list's view as its choice scrolls it. The door that
  # opens the code browser at a class's category stands me there (MenusHelper.openCodeBrowserAt). A
  # class my find does not search, and any class in a browser of mine of no classes, stand me nowhere.
  standOnTheCategory: (className, categoryName) ->
    first = @inspectors()[0]
    packages = @_packagesMyFindSearches first  if first?
    return unless packages?
    found = (each for each in InspectorBrowserWdgt._classesIn(packages) when each.className is className)[0]
    @_walkToWhatWasFound {className, packageName: found.packageName, categoryName}  if found?
    return

  # THE ROW READING `label` CHOSEN IN `step`'s LIST as a click chooses it, and the step its choice opens
  # answered: the list's own door (ObjectListWdgt.chooseRowLabelled: a row that is its choice already and
  # followed is not pressed again, one that is its choice and followed by nothing -- a person took that
  # step out of me -- is pressed again, as InspectorBrowserWdgt.showsAfter rules; the row scrolled whole
  # into its list's view), so once the door answers its row chosen, the step after `step` is the one that
  # row chose, or none while a package's part loads (ObjectListWdgt._chooseOnceItsPartsAreIn: never on my
  # find's walk, which awaits the part first). Undefined where `step` lists no such row -- its list taken
  # out of it among them, which is the person's, and left as it is.
  _chooseRowIn: (step, label) ->
    @_inspectorsAfter(step)[0]  if step?.view?.chooseRowLabelled?(label)

  # WHERE I STAND FOR A FIND: the number of my last find (_findsBegun), then the subject of each step of
  # mine, in order -- read as a find begins to wait for a part (_walkToWhatWasFound), and again as it
  # arrives (_standsWhereAFindStood).
  _whereIStandForAFind: ->
    [@_findsBegun].concat (each.inspectedObject for each in @inspectors())

  # DO I STAND WHERE A FIND STOOD, `stood` my standing as it began to wait (_whereIStandForAFind): every
  # item the same, by identity -- no later find of mine begun, and my steps on the very subjects they were
  # on, in order. A find that waits for a part walks only then (_walkToWhatWasFound), so neither a later
  # find nor a choice a person made in me during the wait is undone by it. A query.
  _standsWhereAFindStood: (stood) ->
    now = @_whereIStandForAFind()
    now.length is stood.length and now.every (each, k) -> each is stood[k]

  # A FIND IN CODE: what `text` names as code (TextWdgt.nameReadInCode), asked from `asker`, the code text a
  # person selected it in -- where my window lands beside, who says a bubble, and whose death cancels the
  # door that brings me in (MenusHelper.findInCode). Read and matched first (_whatCodeNames), so nothing
  # opens unless there is somewhere to go; then answered as my find answers (findByName): ONE thing
  # found, and a fresh code browser of mine opens beside `asker`'s window and walks to it, its find handed
  # the words that name it ("Point", "Point.add": _wordsOfWhatWasFound), which it reads as a person's typed
  # "Class" or "Class.member", awaiting a lazy part where it must; SEVERAL, a menu by the hand titled
  # "Which class?", one row each, its words as written, each pressing the door again with its words
  # (MenusHelper.findInCodeChosen), which then find that one; more than MOST_FOUND_LISTED, the code browser
  # opens beside all the same and says how many classes declare the name, and how to name one
  # (_wordsOfTooManyInCode); NOTHING, a bubble by the hand quoting what was selected, as data. A text
  # that reads as no name finds nothing and says nothing (its row is offered for a name alone:
  # TextWdgt._nameToFindInCode).
  @findInCode: (text, asker) ->
    reading = TextWdgt.nameReadInCode text
    return  unless reading?
    found = InspectorBrowserWdgt._whatCodeNames reading
    if found.length is 1
      browser = InspectorBrowserWdgt.openInAWindowOn new PackagesRef(), beside: asker
      browser.findByName InspectorBrowserWdgt._wordsOfWhatWasFound found[0]
    else if found.length > InspectorBrowserWdgt.MOST_FOUND_LISTED
      browser = InspectorBrowserWdgt.openInAWindowOn new PackagesRef(), beside: asker
      browser.inform InspectorBrowserWdgt._wordsOfTooManyInCode found.length, reading.name
    else if found.length > 1
      menu = new MenuWdgt asker, target: asker, title: "Which class?"
      for each in found
        words = InspectorBrowserWdgt._wordsOfWhatWasFound each
        menu.addMenuItem words, menusHelper, "findInCodeChosen", arg1: words
      menu.popUpAtHand()
    else
      asker.inform 'no class or member\nis named "' + text.trim() + '"'
    return

  # WHAT A NAME READ AS CODE NAMES (`reading`, TextWdgt.nameReadInCode), each thing found as my find's
  # are ({className, packageName}, and memberName for a member), among every class every package of this
  # artifact holds (_classesIn), matched WHOLE and IN ITS CASE: a selected name is already whole, so
  # neither a beginning of names nor another case is what it means (my typed find sets both aside, for a
  # name typed a letter at a time). "Class.member": that class's members of that name, as its list of
  # every member shows them with Inherited on -- one at most. One name with no "@": the class of that
  # name where there is one, and nothing else, so a menu of what was found never mixes a class with
  # members, and a row's words read again find that row alone; else, as with an "@" (a member of what the
  # code runs against, never a class), the members of that name the classes DECLARE, each class's own
  # (_membersOf, opts.ownOnly), in the classes' order. Each match is a name equal to the one read, case
  # and all (_entriesNamedInCase). A query.
  @_whatCodeNames: (reading) ->
    classes = InspectorBrowserWdgt._classesIn world.parts.partNames()
    if reading.className?
      ofTheClass = InspectorBrowserWdgt._entriesNamedInCase reading.className, classes, "className"
      return InspectorBrowserWdgt._entriesNamedInCase reading.name, InspectorBrowserWdgt._membersOf(ofTheClass), "memberName"
    unless reading.memberOnly
      theClass = InspectorBrowserWdgt._entriesNamedInCase reading.name, classes, "className"
      return theClass  if theClass.length > 0
    InspectorBrowserWdgt._entriesNamedInCase reading.name, InspectorBrowserWdgt._membersOf(classes, ownOnly: true), "memberName"

  # WHAT A FIND IN CODE THAT FOUND MORE THAN MOST_FOUND_LISTED SAYS (findInCode), in the code browser it
  # opens: how many classes declare `name`, and that its class is to be typed too in my Find…, as
  # "Class.member" reads one. Its lines broken where a bubble's break.
  @_wordsOfTooManyInCode: (count, name) ->
    count + ' classes declare\n"' + name + '": type its\nclass too in Find…,\nas Class.' + name

  #: choosing

  # WHAT A STEP OF MY TRAIL OPENS IN A NEW INSPECTOR (ButtonWdgt.toOpenInANewInspector asks me, the
  # button's target): the subject of the step its index names among my trail's steps (_trailSteps), as
  # my sequence stands now -- the sequence a press on it reveals in (revealTrailLevel) -- and a step
  # showing one MEMBER (my body: its inspector showsOneText, its subject a member's reference, which
  # answers namesMember: MemberRef) as the door on a member opens it, the member's holder with the member
  # chosen in it (its reference's holder and name), as a member row of a list opens one, since a member
  # alone has no list to be chosen in; any other step that shows one text (a class's comment:
  # ClassCommentRef) opens ALONE, its subject itself, a browser whose first inspector is that body, its
  # strip hidden, as a browser opened on a member is; named by
  # the words its button SHOWS, its face's text, read off the button rather than derived again
  # (_trailLevels): naming a step reads its subject's name, a person's code where the subject is their
  # widget (an injected colloquialName, which can throw), and a menu that offers the row is built on this
  # answer, so a menu build runs nothing of a person's. Any other button of mine, and an index past my
  # steps, opens nothing apart.
  toOpenInANewInspectorBy: (button) ->
    return undefined  unless button.action is "revealTrailLevel"
    step = @_trailSteps()[button.argumentToAction1]
    return undefined  unless step?
    name = button.faceWidget?.text
    shown = step.inspectedObject
    if step.showsOneText() and shown.namesMember?
      {subject: shown.holder, member: shown.name, name: name}
    else
      {subject: shown, name: name}
