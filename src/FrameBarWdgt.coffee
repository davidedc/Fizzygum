# The title bar of a FrameWdgt -- ONE child that owns the title-strip pieces
# (titlebarBackground, label, close button, collapse/uncollapse switch,
# edit-mode toggle), their strip arrange, and the title half of the
# window/card skin (the body half stays on the frame). WHICH pieces the strip
# carries, at what metrics, and along which axis is NOT mine to decide: the
# frame derives all of it in one place (FrameWdgt._barSpec) and I build and lay
# out whatever that spec names -- so a manifestation is a ROSTER, never a bar
# subclass. A strip whose arrange shows no piece and no title (gripMarkShows)
# has its background paint the GRIP MARK there wherever its frame's look gives the
# mark an ink: a band's strip, a band being a card. The frame keeps ALIAS
# fields pointing at the same piece instances -- `win.label` / `win.closeButton`
# / `win.editButton` / `win.collapseUncollapseSwitchButton` /
# `win.titlebarBackground` are load-bearing contracts (MacroToolkit, the macro
# tests, FolderWindowWdgt's supplied close button, showEditModeInBar) -- so
# everything outside reaches the pieces through the frame exactly as before.
#
# The pieces' press protocol is answered HERE: the icon-button family
# deliberately targets ITSELF and asks its PARENT what a press means (see
# IconButtonWdgt's ctor note), and that parent is this bar -- which forwards to
# the frame (closeButtonInBarPressed & co. -- the frame owns what its bar
# buttons DO).
#
# ⚠ This must stay a plain (non-PanelWdgt) Widget with the inherited
# grabsToParentWhenDragged() == true: the grab climb
# (Widget.findFirstLooseWidget) stops at a child whose parent is a PanelWdgt,
# so a PanelWdgt bar would make a title-bar drag grab the LABEL instead of the
# window. Appearance-less: the background piece draws the strip, the bar itself
# paints nothing -- but it IS an opaque hit-target (the explicit appearance-less
# default), so strip clicks escalate through it to the frame.

class FrameBarWdgt extends Widget

  # WHICH of the collapse switch's two glyphs is showing: the switch is built as [collapse,
  # uncollapse] (_addCollapseSwitchNoSettle) and its value is an index into that pair, so the
  # offer-to-collapse glyph, shown while the frame is EXPANDED, is the first, and the offer-to-expand
  # glyph, shown while it is collapsed, the second.
  @COLLAPSE_GLYPH: 0
  @UNCOLLAPSE_GLYPH: 1

  # THE ORDER THE STRIP GIVES ITS PIECES UP as it narrows (owner ruling, the graded roster): the
  # title goes first (the grade in _layOutTitleInStrip), then the edit toggle, then the collapse
  # switch, then the close button, and then the strip carries nothing at all. Least consequential
  # first -- editing is an amenity, collapsing is a convenience, and closing is the last thing a
  # window gives up. A roster name absent from this list is dropped after all of them (from the
  # roster's own tail), so a piece added tomorrow degrades rather than overflowing -- and is reported,
  # BAR_PIECE_UNORDERED (_pieceNamesThatFit).
  # hand-list-sanctioned: BAR_PIECE_UNORDERED (_pieceNamesThatFit, a headless-runner gate token) fails
  # every test whose frames carry a roster piece this order does not name: a piece renamed, or added
  @PIECE_DROP_ORDER: ["edit", "collapse", "close"]

  # the room a wrapped MESSAGE leaves at each side of its screen (widthMyHuggingTextWrapsAt): such a
  # pop-up never stands edge to edge, its shadow cut by the desktop's border
  @messageScreenMargin: 16

  frame: undefined
  titlebarBackground: undefined
  label: undefined
  closeButton: undefined
  collapseUncollapseSwitchButton: undefined
  editButton: undefined
  # WHICH style the title pieces I am holding right now were built for. The two styles are two
  # different pieces -- a ruled header band behind a self-hugging TextWdgt, or an inset strip
  # behind a fitted StringWdgt -- so a frame that changes manifestation needs them REBUILT, not
  # recoloured, and this is what tells the roster derive that they disagree with the spec.
  titleStyle: undefined
  # THE INK MY GLYPH PIECES WEAR -- at rest, and while one is hovered or pressed -- as my frame's
  # look named it at my last skin derivation (_deriveAndSetStripSkin). Kept, rather than asked of
  # the look whenever a piece is built, because a piece can be built BETWEEN two derivations: a
  # frame lifted out of a host that owned its placement gains its close piece (and its edit toggle) on
  # the hand, where its skin stays the one it was lifted with until it lands
  # (FrameWdgt._reactToBeingAdded), so the new piece must wear the ink its strip already wears.
  # Undefined until something records it, and after a look that names none (a pop-up's): the next
  # piece to be inked then reads my frame's look.
  glyphInk: undefined
  activeGlyphInk: undefined
  # WHETHER MY STRIP SHOWS ITS GRIP MARK: a layout OUTPUT, written by my arrange
  # (_positionAndResizeChildren), true exactly while my strip shows no piece and no title -- a docked
  # band no thicker than its strip, which offers no collapse piece, or any strip too short for its one
  # piece. My background's shape copies it onto the appearance that paints the mark
  # (_shapeTitlebarBackground), and the shape is re-applied by every derivation of my skin as well,
  # whose fresh appearance has no arrange of its own to ask. The mark is painted where my frame's look
  # gives it an ink (barGripMark): a card's does, so a band's strip shows it; a window's look names none.
  gripMarkShows: false

  # THE EVENT ONE OF MY PIECES ACTED ON — the stamp my own strip gesture reads to know whose click
  # it is looking at (see activated). Purely about a gesture in flight, so it never belongs in
  # a snapshot; merged up the chain by Serializer.transientsForClass, which ADDS to Widget's list.
  @serializationTransients: ["_eventOfAPiecePress"]
  _eventOfAPiecePress: undefined

  constructor: (@frame) ->
    super()

  colloquialName: ->
    "title bar"

  # The title bar and all its pieces (titlebarBackground / label / the chrome buttons) are frame CHROME,
  # never editor content (§5.D D-3/D21). Clicking the title must NOT make the hit piece world.editorFocusWdgt
  # -- otherwise the editor-focus SELECTION overlay frames the title (it sits inside the frame's
  # editing-amenity subtree, so the D21 walk would reach it). Declared on the bar so it covers every piece
  # BY ANCESTRY at ActivePointerWdgt's focus-set sites (the pieces are my children; the buttons also exclude
  # themselves via IconButtonWdgt).
  excludedFromEditorFocusTracking: -> true

  # MY PIECES DO NOT OWN DRAGS -- I DO. A chrome piece acts on a TAP (close, collapse, toggle the
  # edit toggle); a press on one that travels past the grab threshold is the user taking hold of the
  # STRIP, and it must do what a drag on my bare strip does: move a window, pull a docked band out
  # of its slot. Without this a piece cancels the drag outright (the button family rejects drags
  # by default) and a strip whose pieces cover it -- a band grip whose 44 px switch spans the
  # strip's whole row of targets -- becomes undraggable at exactly the place a user grabs it.
  #   Declared HERE, on the strip, in the parent-side shape wantsDetachOfChild already uses
  # (ButtonWdgt.rejectDrags consults both): a piece never has to know which strip it sits on, and
  # nothing in the hand learns a special case. The CLICK path is untouched -- a tap still fires
  # the button's own action, and the provenance stamp that tells my strip gesture "that was a
  # piece press" is written by the action, which a drag never reaches.
  ownsDragsOfMyChildren: -> true

  # I AM CHROME, so a drag that starts on me is MY gesture and nothing competes for it: dragging a
  # window by its title strip means move the window, whatever the finger is doing elsewhere. The
  # hand asks this of a press's ancestry (ActivePointerWdgt._touchPressArmsAtOnce) to know whether a
  # FINGER has to press and hold before its drag can mean what a mouse drag means — on me it never
  # does (ruling I2: chrome drags need no hold on either device). My pieces are covered by ancestry,
  # like every other policy I declare for the strip.
  #   Distinct from ownsDragsOfMyChildren above, which says WHOSE drag a press on a piece is; this
  # says what a drag starting anywhere on the strip MEANS to a finger.
  ownsDragsStartingOnMe: -> true

  # I present NO SURFACE OF MY OWN -- my titlebarBackground piece draws the strip -- so the
  # pointer falls THROUGH me: to my pieces (shaped where the strip is drawn), to the frame body
  # at the 1px border the background doesn't cover, and -- at the frame's rounded-corner notches
  # -- on through to whatever is BEHIND the frame. Without this the base claims my whole box (the
  # appearance-less default) and I would intercept hits at exactly those corner pixels the
  # frame's own shape excludes -- observed as the desktop folder shortcut losing its
  # pointer-under state when its window spawns at the click point (same corner story as
  # MenuWdgt / PromptWdgt, container arc §5.6).
  catchesPointerAt: (aPoint) ->
    false

  # The internal structure of a window's chrome, not a user-meaningful target:
  # excluded from the right-click hierarchy/disambiguation menu exactly like
  # CommandPanelWdgt (see Widget.getHierarchyMenuWidgets) -- every action a
  # user takes on the title strip belongs to the WINDOW ("Window" stays the
  # entry they navigate).
  hiddenFromHierarchyMenu: ->
    true

  # ===== the press protocol =====
  # The bar answers its buttons' `@parent.<x>ButtonInBarPressed?()` asks and
  # forwards to the frame, which owns the meaning (close/collapse the CONTENT,
  # toggle its edit mode).
  #   Every piece press comes through here, which is what makes this the one place that can STAMP
  # it: the strip's own gesture must know a click was a piece's, and by the time that click has
  # escalated to me the press has already moved the very pieces a positional test would ask about
  # (see activated).

  closeButtonInBarPressed: ->
    @_notePiecePress()
    @frame.closeButtonInBarPressed()

  editButtonInBarPressed: ->
    @_notePiecePress()
    @frame.editButtonInBarPressed()

  collapseButtonInBarPressed: ->
    @_notePiecePress()
    @frame.collapseButtonInBarPressed()

  uncollapseButtonInBarPressed: ->
    @_notePiecePress()
    @frame.uncollapseButtonInBarPressed()

  # A piece of mine is acting on THIS event. The EVENT CLOCK, never the wall clock and never a
  # bare flag: one click is drained under one WorldWdgt.timeOfEventBeingProcessed, so a press and
  # the escalation it causes share a stamp and no later gesture can. A flag would have to be
  # cleared by someone, and a press driven straight from code (a macro, a menu sweep) escalates to
  # nobody — it would leave the flag armed and swallow the next real strip tap forever.
  _notePiecePress: ->
    @_eventOfAPiecePress = WorldWdgt.timeOfEventBeingProcessed

  # Piece adds mirror the frame's add core (strip-spacing hook first) so a
  # piece type that overrides _resizeToWithoutSpacing behaves identically to
  # when the frame added it directly.
  _addNoSettle: (aWdgt, opts = {}) ->
    aWdgt._resizeToWithoutSpacing()
    super

  # ===== build =====
  # The background is keep-if-exist and the label is destroyed + rebuilt every
  # time, born blank -- every build path immediately re-derives its text from the
  # content. The button pieces are whatever the frame's CURRENT bar spec names
  # (below). The caller (the frame) passes -- on the first build -- any
  # ctor-supplied close button (FolderWindowWdgt injects its own).
  _buildAndConnectPiecesNoSettle: (suppliedCloseButton) ->
    spec = @frame._barSpec()

    if "title" in spec.pieces
      if !@titlebarBackground?
        @_buildTitlebarBackground()
      # label -- tear down through the non-settling core (inside the rebuild's settle)
      @label?._fullDestroyNoSettle()
      @label = @_buildTitleNoSettle spec
      @titleStyle = spec.titleStyle

    # the upper-left button, often a close button but it can be anything: the
    # frame's ctor-supplied piece is adopted here, and the roster below decides
    # whether the strip carries one at all
    @closeButton ?= suppliedCloseButton
    @_reDeriveRosterNoSettle()

  # The title piece, in the shape its style asks for: a WINDOW's is a plain fitted string the
  # arrange grants the span between the buttons; a POP-UP HEADER's hugs its own text (the strip
  # sizes itself to it), its lines LEFT-aligned, and the arrange places it the title inset into the
  # header band. Both paint straight onto the strip's background, take their font from the bar
  # spec's font role and their ink from the frame's look -- a window's title its weight too, which
  # focus moves; a header's weight is its role's, the one its look names -- and the weight their
  # FIT is measured in from the look as well (titleFitBold: a window's title is fit in its focused
  # weight; a header's, the weight it draws in, never moves). Both are BORN in those weights and in
  # the display case the frame decides for its title (FrameWdgt._titleDisplayCase), so the first
  # measure of either -- the header's hug above all -- is of the text as it shows, and no later
  # derivation of an unchanged look touches them. A piece rebuilt in the other style (a pinned
  # menu's header becoming its window title) is born in what its frame's kind at the rebuild calls
  # for.
  _buildTitleNoSettle: (spec) ->
    look = @frame._frameLook()
    displayCase = @frame._titleDisplayCase()
    if spec.titleStyle is "menuHeader"
      # BORN with its text: a multi-line text hugs its box only when told to (its box-hug core
      # is a one-shot, not a mode the way a plain string's is), so it must have something to
      # hug at build time. The frame re-asserts the same title right after.
      title = new TextWdgt (@frame._titleForContents(@frame.contents) ? ""), fontRole: spec.fontRole, displayCase: displayCase, fitBold: look.titleFitBold
      title.color = look.titleText
      title.alignLeft()
      @_addNoSettle title
      # the modern family does not self-size; make the title hug its text (and KEEP hugging it
      # through every later setText) so the strip's own thickness and the payload's row-width
      # floor can be read off it. Use the NoSettle core: the build settles ONCE, at its top.
      title._sizeToTextAndDisableFittingNoSettle()
      return title

    # the family and size the spec's font role names, on EVERY engine: a bar title is chrome like any
    # other, and chrome keyed on the user agent renders one world two ways -- which is precisely what
    # the cross-engine suite leg reads, and reports, as a defect. Its weight is the look's (a
    # focused window's title can be bolder than the role's), so it is born in the weight it shows,
    # and in the weight the look fits it in (the focused one, for a window focused or not).
    title = new StringWdgt "", fontRole: spec.fontRole, displayCase: displayCase, bold: look.titleBold, fitBold: look.titleFitBold

    title.color = look.titleText
    # a window title reads CENTRED in its strip (ruling C13): the arrange grants me a box centred
    # on the strip and clear of the pieces at both ends, and the text centres itself within it.
    title.alignCenter()
    @_addNoSettle title
    title

  # THE WIDTH PAST WHICH MY TITLE WRAPS, asked by my title piece each time it hugs its text (TextWdgt's
  # hug, through ?(): no other parent of a hugging text answers it). A pop-up's MESSAGE -- an inform's
  # words, a refusal -- is what the pop-up says, and it stands whole on its screen, a phone's included:
  # its title may take the room my band gives it (_layOutTitleBox) in a pop-up as wide as the desktop
  # less a margin at each side (messageScreenMargin: a wrapped message never stands edge to edge, its
  # shadow cut), the pop-up's chrome across taken off too -- its border, the band's inset past it and the
  # title's inset into the band, at both ends -- and past that its lines wrap. My band spans exactly
  # what my frame's rows span (FrameWdgt._transientBarSpec), so a title within that room never widens
  # the pop-up past the desktop. A message that fits stays one line, its hug unchanged; every other
  # title -- a name, a value, a window's -- hugs its text whatever its length: undefined.
  widthMyHuggingTextWrapsAt: ->
    spec = @frame._barSpec()
    return undefined unless spec.titleStyle is "menuHeader" and @frame._titleKind() is "message"
    world.width() - 2 * (FrameBarWdgt.messageScreenMargin + @_bandSideInset(spec) + spec.titleInset)

  # Build the button pieces the frame's CURRENT bar spec names, and retire the
  # ones it drops -- the edit button's build/retire idiom, generalized to the
  # whole roster. The roster follows the frame's ATTACHMENT: a host that owns a
  # frame's placement owns its membership, so a host-owned frame carries no
  # close piece (program ruling C6, the same isFreeFloating() predicate the
  # resize handle answers) -- hence the frame re-runs this at every (re)parenting
  # and every layout-spec change. It follows the frame's COLLAPSE too, and, for a
  # band, its thickness: a band offers its collapse piece only where collapsing gives
  # room back (FrameWdgt._offersCollapse) -- hence the frame also re-runs this at the
  # top of each of its arranges, the synchronous re-fit a collapse or an expand runs
  # included. Answers whether the roster actually CHANGED, so
  # the frame schedules my re-lay only when it did (a spec-less chrome child rides
  # the freefloating skip in Widget._addNoSettle's container invalidate, so these
  # adds and teardowns reach no layout on their own -- the frame's
  # _reDeriveBarRosterNoSettle schedules it, and an unconditional schedule would
  # re-lay an unchanged strip at every spec handoff).
  _reDeriveRosterNoSettle: ->
    spec = @frame._barSpec()
    pieces = spec.pieces
    rosterChanged = false
    # whatever the frame last titled itself survives every piece swap below (an empty window keeps
    # saying "empty window", a grip that widens back into a bar gets its title back). The STORED
    # words carry over, never the shown form: a rebuilt piece shows them in the display case it is
    # born in (_buildTitleNoSettle), so a pinned menu's "rectangle" header, shown "RECTANGLE",
    # becomes the window title "Rectangle".
    titleTextCarriedOver = @label?.text

    # the title pair (strip background + text piece) first: a roster that drops the title retires
    # both, and a roster that keeps it in a DIFFERENT style rebuilds both, since the two styles are
    # two different pieces.
    titleWanted = "title" in pieces
    if @titlebarBackground? and (!titleWanted or @titleStyle isnt spec.titleStyle)
      # the SUBTREE, through the non-settling core: the pieces own children of their own, and
      # destroying a piece alone would leave those alive and off-tree -- escaped widgets the
      # instances registry pins forever.
      @titlebarBackground._fullDestroyNoSettle()
      @titlebarBackground = undefined
      @label?._fullDestroyNoSettle()
      @label = undefined
      @titleStyle = undefined
      rosterChanged = true
    if titleWanted and !@titlebarBackground?
      @_buildTitlebarBackground()
      @label = @_buildTitleNoSettle spec
      @label._setTextNoSettle titleTextCarriedOver if titleTextCarriedOver?
      @titleStyle = spec.titleStyle
      rosterChanged = true

    if "close" in pieces
      if !@closeButton? or @closeButton.parent isnt @
        @closeButton ?= new CloseIconButtonWdgt
        @_addNoSettle @closeButton
        rosterChanged = true
    else if @closeButton?
      # the SUBTREE, through the non-settling core (the label/background idiom above): an
      # icon button owns a face widget, and destroying the button alone would leave that face
      # alive and off-tree -- an escaped widget the instances registry pins forever.
      @closeButton._fullDestroyNoSettle()
      @closeButton = undefined
      rosterChanged = true

    # the edit toggle, RETIRE side only: its build belongs to the frame, which pairs it with the mode
    # glyph to show (FrameWdgt._createAndAddEditButton, re-driven right after this).
    if ("edit" not in pieces) and @editButton?
      @_destroyEditButtonNoSettle()
      rosterChanged = true

    if "collapse" in pieces
      if !@collapseUncollapseSwitchButton? or @collapseUncollapseSwitchButton.parent isnt @
        @_addCollapseSwitchNoSettle()
        rosterChanged = true
    else if @collapseUncollapseSwitchButton?
      # the SUBTREE, as above: the switch owns the two glyph buttons it toggles between.
      @collapseUncollapseSwitchButton._fullDestroyNoSettle()
      @collapseUncollapseSwitchButton = undefined
      rosterChanged = true

    # a piece built just now wears my strip's ink from its first paint
    @_inkGlyphButtons() if rosterChanged
    rosterChanged

  # My collapse switch onto my strip -- built first if I hold none -- showing my frame's state. A switch
  # can arrive on a frame that is already collapsed: a band no thicker than its strip offers its piece
  # only as the way back (FrameWdgt._offersCollapse), so the frame collapses first and the piece is
  # built after. Such a switch must offer to expand it, or its first press would collapse a collapsed
  # frame. The switch's face is the frame's to tell (SwitchButtonWdgt.showsAStateHeldElsewhere): its own
  # click and its being added leave it alone.
  _addCollapseSwitchNoSettle: ->
    if !@collapseUncollapseSwitchButton?
      collapseButton = new CollapseIconButtonWdgt
      uncollapseButton = new UncollapseIconButtonWdgt
      @collapseUncollapseSwitchButton = new SwitchButtonWdgt [collapseButton, uncollapseButton], showsAStateHeldElsewhere: true
    @_addNoSettle @collapseUncollapseSwitchButton
    @_showMyFramesCollapseNoSettle()

  # MY COLLAPSE SWITCH SHOWS MY FRAME'S STATE, whoever changed it: the offer to expand while its content is
  # collapsed, the offer to collapse otherwise. Asked when the switch is put on my strip (above) and by my frame
  # whenever its content collapses or expands (FrameWdgt._reactToChildCollapsed / _reactToChildUnCollapsed) --
  # through the switch's own press, a tap on my collapsed strip, a script's collapse(), the developer menu's
  # Collapse alike. The switch never flips itself (SwitchButtonWdgt.showsAStateHeldElsewhere): its press runs
  # its button's action, the collapse or the expand, and this is what then turns its face.
  _showMyFramesCollapseNoSettle: ->
    glyph = if @frame.contents?.collapsed then FrameBarWdgt.UNCOLLAPSE_GLYPH else FrameBarWdgt.COLLAPSE_GLYPH
    @collapseUncollapseSwitchButton?._setToggleStateNoSettle glyph

  # Does my built strip disagree with the roster my frame's spec names? The pure question, asked
  # by a frame whose layout spec just changed: the answer decides whether that change is worth a
  # re-lay at all, and the re-lay is where the mutating half above runs (a gained piece is
  # CONSTRUCTED, which is a settling operation outside a flush). Same two names, same
  # membership test, so the two halves cannot drift apart.
  _rosterDisagreesWithSpec: ->
    spec = @frame._barSpec()
    pieces = spec.pieces
    titleWanted = "title" in pieces
    closeWanted = "close" in pieces
    collapseWanted = "collapse" in pieces
    return true if titleWanted isnt (@titlebarBackground? and @titlebarBackground.parent is @)
    return true if titleWanted and @titleStyle isnt spec.titleStyle
    return true if closeWanted isnt (@closeButton? and @closeButton.parent is @)
    return true if collapseWanted isnt (@collapseUncollapseSwitchButton? and @collapseUncollapseSwitchButton.parent is @)
    false

  # The roster names pieces; this is the one place a name meets its instance.
  _pieceNamed: (pieceName) ->
    switch pieceName
      when "close" then @closeButton
      when "collapse" then @collapseUncollapseSwitchButton
      when "title" then @label
      when "edit" then @editButton

  _buildTitlebarBackground: ->
    if @titlebarBackground?
      # tear down through the non-settling core: this runs inside the frame
      # rebuild's settle, so the public self-settling fullDestroy() would throw
      # under the single-mutation tier. The enclosing settle covers the re-layout.
      @titlebarBackground._fullDestroyNoSettle()

    # TODO we should really just instantiate a Widget,
    # and give it the shape, there is no reason to create
    # the dedicated shape widget and then change the appearance
    # as the window changes from internal to external and vice versa
    # HOWEVER a bunch of tests would fail if I do the proper
    # thing so we are doing this for the time being.
    # ONE kind of background for every strip -- a window's, a card's, a docked band's, a pop-up
    # header's: a box, which the look skins and my arrange shapes (a pop-up header's is built at
    # the look's rounding). Re-homing a frame changes how its background is skinned and which
    # corners it rounds, never what the background is.
    look = @frame._frameLook()
    @titlebarBackground = new BoxWdgt look.barCornerRadius
    @_skinTitlebarBackgroundTo look
    @_addNoSettle @titlebarBackground

  # MY HALF OF MY FRAME'S SKIN (the body's half is FrameWdgt._deriveAndSetBodyAppearance; the
  # frame runs the two as one, body first, FrameWdgt._deriveAndSetSkin): my background skinned as
  # my frame's look names it (FrameWdgt._frameLook) and shaped to the body it now wears, my title
  # in the look's ink and weight, and my glyph pieces in the look's glyph ink. Re-applied on every
  # derivation of that skin -- each re-parenting, each lifetime change -- and, without the body's
  # half, on each change of my frame's focus (FrameWdgt.noteFocusChanged), so a strip follows what
  # its frame now is: a window nested as a card takes the card's glyph ink. A strip still built in
  # another style than the one my frame's spec names (a pop-up just pinned, a copy of one) is about
  # to be rebuilt in that style by my roster derive, and the rebuild skins it; an untitled pop-up has
  # no strip to skin at all. The glyph ink is recorded and applied before that check, whatever style
  # my title pieces were built in, so the pieces such a rebuild constructs already wear what this
  # derivation decided.
  _deriveAndSetStripSkin: ->
    look = @frame._frameLook()
    @glyphInk = look.barGlyph
    @activeGlyphInk = look.barGlyphActive
    @_inkGlyphButtons()
    spec = @frame._barSpec()
    return unless @titlebarBackground? and @titleStyle is spec.titleStyle
    @_skinTitlebarBackgroundTo look
    @_shapeTitlebarBackground spec
    @label?.setColor look.titleText
    @_setTitleWeightNoSettle look.titleBold, look.titleFitBold

  # My title's WEIGHTS, as my frame's look names them: the one it draws in (titleBold) and the one
  # its fit is measured in (titleFitBold). My title is born in both (_buildTitleNoSettle), and takes
  # them again at each derivation of my skin, a focus flip among them. Weights that do not change
  # are a strict no-op: nothing repaints and nothing re-arranges. A changed one re-renders my title
  # (its back buffer is keyed on both) and schedules my re-lay, because whether my title shows at
  # all is decided by my arrange (_titleReadsWellEnough), on the fit's measure. A focus flip, which
  # the world decides just before its cycle's flush, moves only the drawn weight -- a window's title
  # is fit in its focused weight, focused or not -- and a re-parenting between a window and a card,
  # inside the gesture's own settle, can move both, from inside a pass when an arrange reaches it.
  # A pass refuses a CLIMBING invalidate, not the phase-valve's mark, so I schedule through the
  # valve: off-pass it invalidates me and the next flush re-lays me; in-pass it enqueues just me,
  # the one widget the change affects, and the walk's next round re-lays me in this same flush.
  _setTitleWeightNoSettle: (bold, fitBold) ->
    return unless @label?._setBoldNoSettle bold, fitBold
    @_scheduleRelayoutRespectingPhase()

  # Every glyph piece I carry wears my strip's ink (glyphInk): the ones already there take it again
  # (a no-op unless the ink moved), and one built a moment ago joins them. With no ink recorded yet
  # -- the first build, or a pop-up just pinned -- my frame's look names it now; a look naming none
  # (a pop-up's, whose strip carries no glyph piece) leaves the pieces as they are. A piece that
  # is no icon button (a close piece supplied by a frame subclass) has no glyph ink to take.
  _inkGlyphButtons: ->
    if !@glyphInk?
      look = @frame._frameLook()
      @glyphInk = look.barGlyph
      @activeGlyphInk = look.barGlyphActive
    return unless @glyphInk?
    for button in @_glyphButtons()
      button.setGlyphInk? @glyphInk, @activeGlyphInk
    return

  # The buttons whose glyphs my strip draws: the close piece, BOTH glyphs of the collapse switch
  # (the one it hides shows the moment the switch flips, so it is inked with the other), and the
  # edit toggle.
  _glyphButtons: ->
    buttons = []
    buttons.push @closeButton if @closeButton?
    buttons.push @collapseUncollapseSwitchButton.buttons... if @collapseUncollapseSwitchButton?
    buttons.push @editButton if @editButton?
    buttons

  # My background's SKIN from `look`: the appearance it wears, the ink of its rule and of its grip
  # mark, its fill, and its stroke -- applied as given, so a look naming none (every look: a strip's
  # one line is its rule) clears a stroke an earlier one left. Where the rule runs, and whether the
  # mark shows, are my shape's, below: a fresh appearance runs no rule and shows no mark until the
  # shape puts them back.
  _skinTitlebarBackgroundTo: (look) ->
    background = @titlebarBackground
    background.appearance = new look.barAppearance background
    background.appearance.ruleColor = look.barRule if look.barRule?
    background.appearance.gripMarkInk = look.barGripMark if look.barGripMark?
    background.setColor look.barFill
    background.strokeColor = look.barStroke

  # My background's SHAPE: which of its corners round, and where the rule along its content-facing
  # edge runs (redesign plan §2 rule D -- the band's own edge, painted by its own appearance:
  # BoxyAppearance.ruledEdge). A strip rounds exactly the corners it shares with its frame's
  # outline: one across the frame's top its top two [r, r, 0, 0], one down the frame's side its
  # left two [r, 0, 0, r], and a COLLAPSED one -- which is the whole frame -- all four. r is the
  # radius of the body the frame WEARS, less its border, so the strip's curve runs inside the
  # border's (read off the frame, never its look: a frame riding the hand keeps the body it was
  # lifted with until it lands, and its strip keeps fitting it). The rule, the spec's rule width
  # thick, runs along the edge that faces the frame's content: the bottom of a top strip, the right
  # of a side strip; a collapsed strip faces no content and runs none. The rule's two corners are
  # therefore always square. And the background shows the grip mark exactly while my arrange last
  # found my strip showing no piece and no title (gripMarkShows).
  #   The axis and the collapsed state change with NO re-derivation of the look (collapsing,
  # re-siding a dock, a dock engaging or disengaging), and so does what my strip shows, so the shape
  # follows the LAYOUT: my arrange applies it every time, and so does my skin, whose fresh appearance
  # runs no rule and shows no mark. A pop-up header band is shaped here too, more simply: it keeps the
  # square corners of its build, its rule runs along its bottom edge, the one facing the frame's rows,
  # and it shows no mark: its title is what it shows.
  _shapeTitlebarBackground: (spec) ->
    return unless @titlebarBackground? and @titleStyle is spec.titleStyle
    background = @titlebarBackground
    appearance = background.appearance
    if spec.titleStyle is "menuHeader"
      radii = background.cornerRadius
      ruledEdge = "bottom"
      gripMark = false
    else
      gripMark = @gripMarkShows
      bodyRadius = @frame.cornerRadius ? 0
      bodyRadius = Math.max bodyRadius... if Array.isArray bodyRadius
      r = Math.max 0, Math.round(bodyRadius) - WorldWdgt.theme.frameBorderWidth
      if @frame.contents?.collapsed
        radii = [r, r, r, r]
        ruledEdge = undefined
      else if spec.axis is "vertical"
        radii = [r, 0, 0, r]
        ruledEdge = "right"
      else
        radii = [r, r, 0, 0]
        ruledEdge = "bottom"
    current = background.cornerRadius
    sameRadii = current is radii or (Array.isArray(current) and Array.isArray(radii) and
      current.length is 4 and current.every((radius, i) -> radius is radii[i]))
    return if sameRadii and appearance.ruledEdge is ruledEdge and appearance.ruleWidth is spec.ruleWidth and appearance.showsGripMark is gripMark
    background.cornerRadius = radii
    appearance.ruledEdge = ruledEdge
    appearance.ruleWidth = spec.ruleWidth
    appearance.showsGripMark = gripMark
    # cross-invalidation-sanctioned: own sub-part — my background's outline, rule and mark follow my layout
    background._changed()

  # The edit button's lifecycle is driven by the FRAME (it depends on the
  # content's providesAmenitiesForEditing and dies/respawns on collapse /
  # uncollapse); the bar just houses the piece. The button targets itself, like
  # every IconButtonWdgt, and asks its parent -- this bar -- what a press means.
  _createAndAddEditButtonNoSettle: ->
    @editButton = new EditIconButtonWdgt
    @_addNoSettle @editButton
    @_inkGlyphButtons()
    @editButton

  # the SUBTREE, like every other piece I retire: an icon button owns a face widget, and destroying
  # the button alone leaves that face alive and off-tree -- an escaped widget the instances registry
  # pins forever. ONE retirement path for the whole roster.
  _destroyEditButtonNoSettle: ->
    @editButton?._fullDestroyNoSettle()
    @editButton = undefined

  # ===== the strip arrange =====
  # The bar's bounds ARE the frame's top strip (the frame hands them over in
  # its own arrange via `@bar._reLayout barBounds`), so all the piece math
  # reads off MY origin/extent -- the same absolute pixels the frame's flat
  # arrange produced.
  #
  # The roster is a LIST, not a set of fixed slots: the pieces named BEFORE
  # "title" lead from my left edge in order, the ones named AFTER it trail from
  # my right edge, and the title takes the span left between them -- so dropping
  # a piece closes its gap instead of leaving a hole. Every number comes from the
  # spec (which reads the theme's metrics), never from a literal here.
  #   A window strip lies INSIDE its frame's border: my bounds span the frame's
  # edge, and the spec's padding (that border) keeps my background and my pieces
  # in from my two ends and my outer side. The pieces abut -- each is a whole
  # target slot, and neighbouring targets need no gap between them -- and my
  # background runs on through my last row or column, the one the strip's own
  # rule takes along its content-facing edge.

  _reLayoutChildren: ->
    @_positionAndResizeChildren()

  _reLayout: (newBoundsForThisLayout) ->
    super
    @_reLayoutChildren()

  # Pinned false, NOT derived: defining _reLayout above would flip the derived
  # answer and mis-route its read sites -- the same pin the frame and the stack
  # carry.
  implementsDeferredLayout: ->
    false

  _positionAndResizeChildren: ->
    spec = @frame._barSpec()
    if spec.titleStyle is "menuHeader"
      @_layOutTitleBox spec
      return
    vertical = spec.axis is "vertical"

    titleAt = spec.pieces.indexOf "title"
    leadingPieces = spec.pieces.slice 0, titleAt
    trailingPieces = spec.pieces.slice titleAt + 1

    # ALONG the strip is my width when I run across a frame's top and my height when I run down a
    # band's leading end -- one arrange, two directions (program ruling C13).
    stripLength = if vertical then @height() else @width()
    stripStart = if vertical then @top() else @left()
    stripEnd = if vertical then @bottom() else @right()

    # THE ROSTER, GRADED BY FIT -- ONE derivation, right here, with the strip's length as one of
    # its inputs (ruling C5). Every piece the strip has no whole slot for gives its slot up, in
    # the order below, so a narrowing strip thins out to nothing instead of overlapping its own
    # buttons.
    #   NON-settling cores (not the public collapse/unCollapse): this is a layout pass, so reaching
    # the self-settling wrapper would re-enter the flush. The cores are idempotent, so an
    # already-correct button is a no-op exactly as the public guards made it. (check-layering [G])
    allPieces = leadingPieces.concat trailingPieces
    keptPieces = @_pieceNamesThatFit allPieces, stripLength, spec
    for pieceName in allPieces
      piece = @_pieceNamed pieceName
      continue unless piece?
      if pieceName in keptPieces
        piece._unCollapseNoSettle()
      else
        piece._collapseNoSettle()
    leadingPieces = (pieceName for pieceName in leadingPieces when pieceName in keptPieces)
    trailingPieces = (pieceName for pieceName in trailingPieces when pieceName in keptPieces)

    # my background: inside the frame's border on my two ends and my outer side, and on through
    # my content-facing edge, whose last row (or column) is the strip's rule
    inset = spec.padding
    if vertical
      @titlebarBackground._applyBounds (@position().add new Point inset, inset), new Point (spec.thickness - inset), (@height() - 2 * inset)
    else
      @titlebarBackground._applyBounds (@position().add new Point inset, inset), new Point (@width() - 2 * inset), (spec.thickness - inset)
    # TODO this looks better:
    #@titlebarBackground._applyExtent (new Point @width(), spec.thickness).subtract new Point 4,4
    #@titlebarBackground._applyMoveTo @position().add new Point 2,2

    # THE TITLE, after the pieces because it takes the span they leave, and it is the FIRST thing
    # the graded roster gives up: a strip too narrow to READ drops its text the same way the roster
    # above drops a button, and for the same reason -- the piece stays, so its text survives to be
    # shown again the moment the strip runs across a frame's top instead of down a band's side. A
    # title cropped past legibility gives itself up too (see _layOutTitleInStrip).
    titleShows = @_layOutTitleInStrip spec, leadingPieces, trailingPieces
    showing = @_showingPieceNames leadingPieces.concat trailingPieces

    # A STRIP THAT SHOWS NOTHING ELSE SHOWS ITS GRIP MARK: no piece and no title leave a bare strip,
    # which is the band's handle all the same (a docked band no thicker than its strip offers no
    # collapse piece, FrameWdgt._offersCollapse), so it says so with a field of dots. Recorded as my
    # layout output, then my background is shaped from it: rounded at the corners it shares with the
    # frame's outline, ruled along the edge that faces the frame's content, and marked or not -- all
    # three follow my axis, the frame's collapsed state and what this arrange shows, so every arrange
    # re-applies them, after the pieces and the title have taken their places.
    @gripMarkShows = showing.length is 0 and !titleShows
    @_shapeTitlebarBackground spec

    # A LONE PIECE, ALONE ON THE STRIP, CENTRES (ruling C13 as amended 2026-11-03,
    # docs/archive/toolbar-grid-and-bar-run.md): with nothing else on the strip it has no end to
    # belong to, and a lone collapse glyph pinned to one end of a long empty band reads as an
    # accident rather than as the band's control -- a side dock's horizontal bar centres it
    # horizontally, a top dock's vertical bar vertically, ONE arithmetic either way. Anything more
    # keeps its ENDS, whether a title shows between them or not, and whatever the reason one does
    # not: the roster reads from the strip's start, the leading pieces from there and the trailing
    # ones from its far end, so a window's close piece stays in its corner and its edit toggle at
    # the other end.
    if showing.length is 1 and !titleShows
      @_layOutPieceInSlot showing[0], stripStart + Math.round((stripLength - @_lengthOfPieces showing, spec) / 2), spec
    else
      slotStart = stripStart + spec.padding
      for pieceName in leadingPieces
        piece = @_pieceNamed pieceName
        @_layOutPieceInSlot pieceName, slotStart, spec if piece? and piece.parent == @
        slotStart += @_pieceLength pieceName, spec

      slotStart = stripEnd - spec.padding - @_lengthOfPieces trailingPieces, spec
      for pieceName in trailingPieces
        piece = @_pieceNamed pieceName
        @_layOutPieceInSlot pieceName, slotStart, spec if piece? and piece.parent == @ and !piece.isInCollapsedSubtree()
        slotStart += @_pieceLength pieceName, spec

  # How far a piece advances the strip: its own length if the spec names one (the edit toggle), else
  # one slot, the target box.
  _pieceLength: (pieceName, spec) ->
    spec.pieceLengths?[pieceName] ? spec.slotSize

  _lengthOfPieces: (pieceNames, spec) ->
    total = 0
    for pieceName in pieceNames
      total += @_pieceLength pieceName, spec
    total

  # WHICH of `pieceNames` the strip has room for, in roster order. The pieces abut and the strip keeps
  # its padding (the frame border) at each end, so the room is the inverse of the arithmetic the
  # placement uses -- the pieces' lengths + 2 * padding pixels. What falls out goes by
  # PIECE_DROP_ORDER, so the progression is the ruled one (edit toggle, collapse, close) rather than
  # "whatever was last".
  _pieceNamesThatFit: (pieceNames, stripLength, spec) ->
    # every piece my roster holds has its turn in the drop order: one the order does not name -- a piece
    # renamed, or one added -- would go last, from the tail, instead of in its ruled turn
    for pieceName in pieceNames when pieceName not in FrameBarWdgt.PIECE_DROP_ORDER
      console.error "BAR_PIECE_UNORDERED: #{pieceName} is on a frame strip's roster and has no place in FrameBarWdgt.PIECE_DROP_ORDER"
    room = Math.max 0, stripLength - 2 * spec.padding
    kept = pieceNames.slice()
    for pieceName in FrameBarWdgt.PIECE_DROP_ORDER
      break if @_lengthOfPieces(kept, spec) <= room
      droppedAt = kept.indexOf pieceName
      kept.splice droppedAt, 1 if droppedAt >= 0
    # a roster name the drop order does not know still has to fit: the tail goes
    kept.pop() while @_lengthOfPieces(kept, spec) > room
    kept

  # The names of the pieces of `pieceNames` that are actually on the strip right now -- mine, and
  # not collapsed away by the roster's fit grade above. Names, not pieces: a piece is placed by
  # its name, which is what its glyph size is keyed on (_layOutPieceInSlot).
  _showingPieceNames: (pieceNames) ->
    showing = []
    for pieceName in pieceNames
      piece = @_pieceNamed pieceName
      showing.push pieceName if piece? and piece.parent == @ and !piece.isInCollapsedSubtree()
    showing

  # PLACE THE TITLE, and answer whether it ends up showing at all.
  #   Its box is the widest one CENTRED on the strip that stays clear of the pieces at both ends:
  # inset from BOTH ends by the deeper of the two piece runs, so the text reads centred in the
  # strip's FULL width (ruling C13) whatever trails, and can never run under a button; the extra
  # room beside the shorter run is room a centred title cannot use anyway. Across the strip the
  # box is exactly the title's own text height (the spec's textHeight -- a fitted string paints
  # its text at the TOP of its box), centred in the strip's row of targets: not in its whole
  # thickness, which also spans the frame border above the targets and the rule below them.
  #   THE GRADE (ruling C13): a title that fits shows whole; a cropped one shows only while the
  # visible prefix keeps barTitleEllipsisMinFraction of the characters AND at least
  # barTitleEllipsisMinChars of them. Below either bar there is no title piece at all -- "World…"
  # and "t…" name nothing, and an empty strip says more than a garbled one.
  _layOutTitleInStrip: (spec, leadingPieces, trailingPieces) ->
    return false unless @label? and @label.parent == @
    # a strip running down a band's side is too narrow to read: the piece stays (its text survives
    # for the moment the strip runs across a top again) but it is collapsed out of the picture
    unless spec.showsText
      @label._collapseNoSettle()
      return false
    vertical = spec.axis is "vertical"
    stripLength = if vertical then @height() else @width()
    stripStart = if vertical then @top() else @left()

    leadInset = spec.padding + @_lengthOfPieces leadingPieces, spec
    trailInset = spec.padding + @_lengthOfPieces (@_showingPieceNames trailingPieces), spec
    titleInset = Math.max leadInset, trailInset
    titleLength = stripLength - 2 * titleInset

    if titleLength <= 0
      @label._collapseNoSettle()
      return false

    # uncollapsed BEFORE the grant: the grade below reads what the label would draw in the box it
    # is holding, so it must be holding one
    @label._unCollapseNoSettle()
    labelTop = @top() + spec.padding + Math.round (spec.slotSize - spec.textHeight) / 2
    labelBounds = new Rectangle new Point (stripStart + titleInset), labelTop
    @label._applyGrantedBounds labelBounds.setBoundsWidthAndHeight titleLength, spec.textHeight

    return true if @_titleReadsWellEnough()
    @label._collapseNoSettle()
    false

  # Does the title in the box it now holds still SAY the frame's name? Whole, always; cropped, only
  # while enough of it survives (the two barTitleEllipsis* dials) -- measured in the weight its fit
  # is measured in (numberOfCharactersThatFit), so a window's title is graded in its focused weight,
  # focused or not, and a focus flip never shows or hides it.
  _titleReadsWellEnough: ->
    preferences = WorldWdgt.preferencesAndSettings
    wholeLength = @label.text.length
    return true if wholeLength is 0
    keptLength = @label.numberOfCharactersThatFit()
    return true if keptLength >= wholeLength
    keptLength >= preferences.barTitleEllipsisMinChars and
      keptLength >= preferences.barTitleEllipsisMinFraction * wholeLength

  # The POP-UP strip: ONE header band, inside the frame's border on my outer side (the spec's
  # padding) and across the frame's content box (the band inset past the border at both ends), down
  # through my last row, which is the band's own rule -- so nothing of the band reaches the frame's
  # rows below me. The title text hugs itself, starts the title inset into the band, and is centred
  # down the band above its rule. An untitled pop-up carries no pieces at all, so there is nothing
  # to place.
  _layOutTitleBox: (spec) ->
    return unless @titlebarBackground? and @label?
    sideInset = @_bandSideInset spec
    bandHeight = spec.thickness - spec.padding
    @titlebarBackground._applyBounds (@position().add new Point sideInset, spec.padding),
      (new Point (@width() - 2 * sideInset), bandHeight)
    @_shapeTitlebarBackground spec
    # Integer placement (Layer A): the band's rows above its rule can leave an odd remainder around
    # the title, so round the centring offset to commit an integer @bounds.
    titleTopInBand = Math.round (bandHeight - spec.ruleWidth - @label.height()) / 2
    @label._applyMoveTo @titlebarBackground.position().add new Point spec.titleInset, titleTopInBand

  # How far in from each of my ends a pop-up header's band stands: the spec's padding (the frame's
  # border) and the band inset past it. The ONE statement of it, for the arrange that lays the band
  # (above) and the room it leaves a message title (widthMyHuggingTextWrapsAt).
  _bandSideInset: (spec) ->
    spec.padding + spec.bandInset

  # MY STRIP'S OWN GESTURES. The pieces escalate their clicks to me (they are shaped where they
  # are drawn; I am not a hit target), so this one handler covers the whole strip — and so it must
  # ask, for anything a piece could also mean, whether the click was a PIECE's. A piece has
  # already acted by the time it escalates: a press on the collapse button that this handler read
  # as a strip press would undo itself on the spot.
  #   It asks by PROVENANCE (the press protocol's stamp), never by position, because the press has
  # already RE-LAID my pieces: collapsing a docked band turns a narrow vertical strip into a
  # band-wide horizontal one, so the collapse glyph is no longer under the point that was clicked
  # and a positional test answers "not a piece" — which is exactly the tap-anywhere-to-expand case
  # below, and the collapse undid itself in the same click.
  #   A COLLAPSED frame expands on a tap ANYWHERE on its strip (program ruling C17): collapsed, a
  # frame IS its bar — a window's strip, a band's sliver — and at touch scale a sliver with one
  # small button at its end wastes its own target area.
  #   A tap on an EXPANDED strip keeps its own meaning: it PINS a transient frame — the pop-up
  # manifestation's one bar gesture, and the counterpart of the drag that moves it, since the
  # title is what you take hold of.
  activated: (ignored_pos, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9) ->
    super
    return unless @frame?
    return if @_clickIsAPiecePress()
    if @frame.contents?.collapsed
      @expandFromATapOnMyStrip()
      return
    # my strip names no other pop-up to close (FrameWdgt.pinPopUp): my frame is the one being pinned
    @frame.pinPopUp() if @frame.isTransientPopUp()

  # A tap on my collapsed strip, here or on the grip standing on it (FrameGripWdgt.activated). It IS a
  # press of the collapse switch: the frame's verb does the expanding, and the switch shows the expanded
  # state as the frame expands, as it does after every collapse and expand (_showMyFramesCollapseNoSettle).
  expandFromATapOnMyStrip: ->
    @frame.uncollapseButtonInBarPressed()

  # THE SHORTEST THIS STRIP CAN BE AND KEEP EVERY PIECE OF ITS ROSTER (close, collapse, its edit toggle):
  # the inverse of _pieceNamesThatFit's room test for the whole roster, the title aside (it gives itself up
  # first, by the graded roster). Shorter by one pixel, the first piece of PIECE_DROP_ORDER on the roster
  # goes (the edit toggle, or collapse on a strip without one). A pure
  # read of the roster my frame's spec names, so it does not depend on when it is asked. What my frame's
  # grip floor reads for a strip carrying a title (FrameWdgt.smallestExtentKeepingMyControlsUsable).
  shortestStripKeepingEveryPiece: ->
    spec = @frame._barSpec()
    2 * spec.padding + @_lengthOfPieces (pieceName for pieceName in spec.pieces when pieceName isnt "title"), spec

  # THE SHORTEST THIS STRIP CAN BE AND KEEP `aLength` OF ITS TRAILING END FREE, for something standing
  # there that is none of my pieces (a collapsed frame's grip). My arrange leads my pieces from the
  # strip's start (past my padding), so the tight case is that run of pieces with the length free
  # after it; a longer strip keeps its title as far from either end as the pieces reach, so the end
  # stays free. A LONE piece centres on a strip with no title, so it needs the length free on both of
  # its sides. A piece that trails stands at that very end, and no length frees it. A pure read of the
  # roster and of the pieces that exist, never of what my arrange last decided, so the answer does not
  # depend on when it is asked.
  shortestStripLeaving: (aLength) ->
    spec = @frame._barSpec()
    titleAt = spec.pieces.indexOf "title"
    existing = (pieceName for pieceName in spec.pieces when pieceName isnt "title" and @_pieceNamed(pieceName)?)
    return Infinity if existing.some (pieceName) -> spec.pieces.indexOf(pieceName) > titleAt
    piecesLength = @_lengthOfPieces existing, spec
    return piecesLength + 2 * aLength if existing.length is 1
    spec.padding + piecesLength + aLength

  # Was this escalated click a BUTTON piece's, rather than the strip's own? (the title text and
  # the strip background ARE the strip, and answer no.) A piece press stamps the event it acted on
  # and the click it escalates is that same event, so the two meet here without either the click
  # or the piece having to say where anything is.
  _clickIsAPiecePress: ->
    @_eventOfAPiecePress? and @_eventOfAPiecePress is WorldWdgt.timeOfEventBeingProcessed

  # A piece IS its SLOT -- the whole target box the strip advances by -- and DRAWS the glyph dial
  # centred inside it. Two dials, never one (program ruling G3: the bar arrange must never equate
  # a glyph with a box), and the piece takes the bigger of them: what a finger can hit is the slot,
  # while the ink stays the size the eye wants. The glyph's side is the piece's OWN (the spec keys
  # it by piece name: the window controls draw one size, the edit toggle another), and the collapse
  # switch hands its side on to both of its glyphs. The inset lives on the appearance, which is
  # where a shape already decides where it paints inside the box it is given.
  _layOutPieceInSlot: (pieceName, slotStart, spec) ->
    piece = @_pieceNamed pieceName
    if spec.axis is "vertical"
      pieceBounds = new Rectangle new Point @left() + spec.padding, slotStart
    else
      pieceBounds = new Rectangle new Point slotStart, @top() + spec.padding
    piece.glyphSize = spec.glyphSizes[pieceName]
    pieceLength = @_pieceLength pieceName, spec
    if spec.axis is "vertical"
      piece._reLayout pieceBounds.setBoundsWidthAndHeight spec.slotSize, pieceLength
    else
      piece._reLayout pieceBounds.setBoundsWidthAndHeight pieceLength, spec.slotSize
