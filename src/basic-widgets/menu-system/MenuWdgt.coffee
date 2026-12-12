# A MenuWdgt is the FRAMED CITIZEN of the menu kind (the Frame-model §5.B pattern
# DocumentWdgt uses): a menu IS its frame, exactly as a document IS its window. The
# frame does all the chrome work — the title strip, the menu box, the shadow, the
# lifetime state (a menu is born TRANSIENT: it closes on a click outside, and pinning
# it makes it furniture) — and this class declares only the per-kind knowledge: the
# rows payload it wraps, its title, and the row methods its openers compose through.
#
# The payload is a CommandPanelWdgt (a vertical stack of menu items, dividers and small
# editors) inside a PopUpRowsViewportWdgt, which is what bounds a menu to the world and
# scrolls whatever does not fit. The panel paints nothing: the FRAME draws the menu box.
#
# The opener composes a menu's ITEMS after construction (addMenuItem / addLine) and
# then pops it up, so the menu is ALWAYS fully built before it is shown. It therefore
# lays its panel out + hugs it at popUp (see _reactToBeingAdded), and again only when what
# its rows measure changes — a re-add, a row gained, lost or relabelled, a change of lifetime
# (a pop-up's title is one of its rows' entries only while it is a pop-up) — it is
# deliberately NOT a size-tracking container of its rows. (An earlier size-tracking design
# that re-drove the panel on every settle shifted the menu ±1px and un-hovered the item
# under the pointer — §5.2d.) The row methods are DELEGATED to the panel so the ~380
# `menu.addMenuItem` call sites and the MacroToolkit test hooks are untouched.

class MenuWdgt extends FrameWdgt

  target: undefined
  title: undefined
  # WHAT MY TITLE IS, one of three: "name" -- it NAMES what I am about in our words (a widget, a
  # section, a chooser); "message" -- it SAYS something (an inform, the empty state of a chooser, a
  # question such as the bin's confirmation); "value" -- it IS DATA, words written as they are: a value
  # somebody asked to see, as code (Widget._informOfValue), or a thing's name as the thing itself
  # shows it, a member's or a class's among them (the one-row menu over what an inspector names,
  # Widget.buildContextMenu). A name shows in capitals while I am a pop-up, a message reads as a
  # sentence, and a value as it is, in either lifetime: data is never re-cased
  # (FrameWdgt._titleDisplayCase). While I am a pop-up a message also wears my rows' type, being what
  # I say, where a name or a value heads my rows in the header's small type (FrameWdgt._transientBarSpec).
  # Its opener says which, through the `titleKind` option: a title is a name unless its opener says
  # otherwise.
  titleKind: "name"
  fontSize: undefined
  # the CommandPanelWdgt that is my rows' whole visible body, and the viewport it lives
  # in — my @contents. Declared here so a duplicate has the handles to remap.
  rowsPanel: undefined
  rowsViewport: undefined

  # Role query (replaces `m instanceof MenuWdgt` in ActivePointerWdgt's
  # click-outside-a-menu dismissal): "am I a menu?" -- distinguishes menus from other frames. True here,
  # inherited by PromptWdgt/SaveShortcutPromptWdgt (mirroring the instanceof); dispatched via ?() (nothing
  # on Widget). Parallels isFrame. (type-test-elimination campaign)
  isMenu: ->
    true

  # Every menu is editor CHROME (Frame-model plan §5.D D2a), pinned or not: its rows act ON things and
  # are never content a person edits, so a press anywhere in a menu neither takes the editor focus nor
  # clears it, and does not end the ongoing edit. The pointer honours this by ANCESTRY, so my answer
  # covers my rows, their labels and icons, my dividers, my rows panel and its scroll bar. A prompt is no
  # menu (PromptWdgt extends FrameWdgt), so the field a person types into there takes the focus; a colour prompt,
  # which has no such field, answers chrome on its own (ColorPromptWdgt).
  excludedFromEditorFocusTracking: ->
    true

  # widgetOpeningThePopUp is the one required argument; everything else rides an opts object
  # (P5 arg-object conversion): target / title / fontSize, each undefined when absent, and
  # titleKind, "name" when absent.
  # The rows payload is built BEFORE super: it IS the frame's content operand, and the title
  # my frame reads for its strip -- and the case it shows in -- is mine to know first.
  constructor: (@widgetOpeningThePopUp, opts = {}) ->
    @target = opts.target
    @title = opts.title
    @titleKind = opts.titleKind ? "name"
    @fontSize = opts.fontSize
    # a menu is born mid-gesture UI: the lifetime entry enrols me in the open set and arms the
    # click-outside dismissal that ends me.
    @_setLifetimeNoSettle 'transient'
    super @_buildRowsPayload()
    @rowsViewport = @contents
    @rowsPanel = @rowsViewport.contents
    @isLockingToPanels = false
    # freshlyCreatedPopUps is a fact about CONSTRUCTION: the hand skips a pop-up born under the
    # very click that is still being processed, and clears the set at mouse-up.
    world.freshlyCreatedPopUps.add @

  # My payload: the rows panel inside the rows viewport (see the class comment for why the
  # viewport is unconditional). DELIBERATELY no rows here — a menu's ITEMS are composed by its
  # opener after construction (addMenuItem/addLine) and land in the panel.
  _buildRowsPayload: ->
    # my rows lie in my content box: the panel keeps my content padding inside my border
    panel = new CommandPanelWdgt target: @target, fontSize: @fontSize, padding: WorldWdgt.theme.menuContentPadding
    # dragging a menu by its title must move the MENU, and a child of a panel detaches instead
    # unless it locks to panels. ListWdgt does exactly this to its own rows panel, for exactly
    # this reason.
    panel.isLockingToPanels = true
    # the panel is TRANSPARENT chrome: my own box is the menu box (FrameWdgt
    # ._deriveAndSetBodyAppearance paints it), and a second box inside it would double the
    # stroke. Its shape still takes its own clicks — alpha is about painting, never hit-testing.
    panel.alpha = 0
    new PopUpRowsViewportWdgt panel

  # I am a menu only while I am mid-gesture UI. Pinned I am furniture, and I am named for what I
  # then am -- a window (program ruling C4: there is no such thing as a pinned-menu kind).
  #   My TITLE crosses that change of kind: titled, I answer "<title>" window, the symmetric twin
  # of my transient "<title>" menu. The title is the name a user gave me, not a record of what I
  # once was, so it is the document-names-its-window move rather than a history leak. BOTH
  # parentages answer "window" -- desktop or nested, the window/card difference is what I LOOK
  # like, never what I am called. Untitled I have no name of my own to offer, so my frame's plain
  # window / internal window stands.
  colloquialName: ->
    unless @isTransientPopUp()
      return super() unless @title
      return "\"" + @title + "\" window"
    if @title
      return "\"" + @title + "\" menu"
    else
      return "menu"

  # the KIND names me: my title is my own, not my payload's colloquial name
  _titleForContents: (unused_aWdgt) ->
    @title

  # my title is what my opener said it is (titleKind): a name unless it said a message or a value
  _titleKind: ->
    @titleKind

  # As another frame's CONTENT (a pinned menu dropped into a window), I keep the size I have
  # and do not grow in the holder's stack: a menu is its rows, and stretching it would only
  # add empty box.
  initialiseDefaultFrameContentLayoutSpec: ->
    @_contentStackSpec = new FrameContentLayoutSpec FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW , FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW, 0
    @_contentStackSpec.canSetHeightFreely = false

  # Lay out at ADD time -- the menu's layout trigger. The opener builds a menu, adds
  # its items (raw __add, no settle -- so the panel never re-lays-out its rows on
  # its own), then popUpAtHand; popUp attaches me to the world, firing this, which
  # drives the rows viewport's absorb: re-lay the rows, re-fit the viewport to their
  # measure, re-take my own extent from it. This one-shot-at-popUp model stands because a
  # menu is always fully composed BEFORE popUp; post-popUp membership changes go through
  # the SAME absorb, from the stack's own membership seam. Also fires on re-parenting (a
  # pinned menu dropped into a panel), re-laying at the new origin.
  _reactToBeingAdded: (whereTo, beingDropped) ->
    super
    @rowsViewport._reLayOutAfterContainedPanelChange()

  # ===== where I open =====

  # A SUBMENU OPENS BESIDE ITS ROW. Opened by a row that opens a submenu, standing in a menu on the
  # desktop (_rowOpeningMe), I stand against a side of that menu with my first row level with that row
  # (_besideTheRow says which side and where, from my first placement's own width and first-row depth,
  # _widthAtFirstPlacement and _depthOfMyFirstRow), and popUp keeps me on the desktop. So the menu the
  # row stands in stays in sight beside me, and the pointer that pressed the row has my rows next to it.
  # Opened by anything else -- a press on a widget, a row that opens no submenu, a row whose menu is
  # closing or stands off the desktop -- I open by the hand, as every pop-up does (FrameWdgt.popUpAtHand).
  popUpAtHand: ->
    row = @_rowOpeningMe()
    return super() unless row?
    place = MenuWdgt._besideTheRow row.screenBounds(), row.enclosingFrame().screenBounds(), world.bounds, @_widthAtFirstPlacement(), @_depthOfMyFirstRow()
    @popUp place, world

  # The row I open beside, or undefined: my opener (widgetOpeningThePopUp -- every submenu's builder
  # hands it the row whose press opened me) while it is a living row that opens a submenu
  # (MenuItemWdgt.opensSubmenu, its builder's statement) standing in a menu on the desktop, and I am
  # not a menu ABOUT that row: a right-click on a row builds the row's own menu, its subject the row
  # (Widget.buildHierarchyMenu, target: the row), and a menu about a widget opens where the pointer
  # pressed it. A menu marked for closure is no menu a row stands in: its rows' enclosingFrame passes
  # through it (FrameWdgt.enclosingFrame), so a row that closed its own menu as it opened me is not one.
  _rowOpeningMe: ->
    row = @widgetOpeningThePopUp
    return undefined unless row?.opensSubmenu is true and not row.destroyed and @target isnt row
    rowsMenu = row.enclosingFrame()
    return undefined unless rowsMenu.isMenu?() and rowsMenu.root() is world
    row

  # WHERE A SUBMENU OPENS, its top-left, read from five values alone: `row`, the screen box of the row
  # that opens it; `rowsMenu`, the screen box of the menu that row stands in; `desktop`, the world's box;
  # `width`, the submenu's width; `firstRowDepth`, how far below its top its first row stands. Its first
  # row LEVEL with the row; across, its left side against the menu's right side -- else, with no room
  # for it there, its right side against the menu's left side -- else, with room on neither side (a
  # desktop too narrow for the two menus side by side, a phone's), on the side with more room, where
  # popUp's clamp keeps it on the desktop, over the menu (FrameWdgt.popUp, _moveWithin). Room is the
  # desktop's alone: no other pop-up is read. A screen box under a turned or scaled island can be
  # fractional, so its edges are rounded: a whole point out.
  @_besideTheRow: (row, rowsMenu, desktop, width, firstRowDepth) ->
    menuLeft = Math.round rowsMenu.left()
    menuRight = Math.round rowsMenu.right()
    roomOnTheRight = desktop.right() - menuRight
    roomOnTheLeft = menuLeft - desktop.left()
    left =
      if roomOnTheRight >= width then menuRight
      else if roomOnTheLeft >= width then menuLeft - width
      else if roomOnTheRight >= roomOnTheLeft then menuRight
      else menuLeft - width
    new Point (Math.round left), (Math.round row.top() - firstRowDepth)

  # ===== row methods -- delegated to the rows-panel =====
  # The opener composes a menu by calling these on the MENU (dozens of MenusHelper
  # / addWidgetSpecificMenuEntries sites); the rows themselves live in the panel.

  addLine: ->
    @rowsPanel.addLine()

  addMenuItem: (label, target, action, opts = {}) ->
    @rowsPanel.addMenuItem label, target, action, opts

  removeMenuItem: (label) ->
    @rowsPanel.removeMenuItem label

  removeConsecutiveLines: ->
    @rowsPanel.removeConsecutiveLines()
