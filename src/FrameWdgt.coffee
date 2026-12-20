# THE ONE CHROME CONTAINER. A frame wraps ONE payload (@contents) in the manipulation chrome a
# user handles it by — a title strip, a resize affordance, four edge slots — and MANIFESTS
# differently according to two runtime facts and nothing else (program rulings C1/C4/C12):
#
#   my LIFETIME    'persistent' (furniture: a window, a card, a docked band) or 'transient'
#                  (mid-gesture UI: a menu, a prompt). It changes mid-life — pinning IS that
#                  change — which is why it is a state here and not a class hierarchy.
#   my ATTACHMENT  free-floating on the desktop (a window: the window look, close, resizer in its
#                  grip strip),
#                  nested in a container (a card: the card look, no close), or held by a host's
#                  edge spec (a docked band: the card look, a grip across it, no close, no resizer).
#
# So a window, a card, a menu, a prompt and a docked toolbar are the SAME class in five states;
# a frame is stackable and dockable anywhere, and every transition (pin, nest, dock, undock,
# duplicate) is a state change or a reparent, never a rebuild.

class FrameWdgt extends ClippingWdgt

  # A frame's content can transiently stick out of the frame (mid width/height
  # negotiation, mid drop), so I clip at my bounds, as a ClippingWdgt, and my content at the
  # box I give it (_clipThroughForChild), so it never covers my chrome. That base also
  # carries the _applyMoveBy whole-subtree move override -- the repaint path a parent stack
  # takes when it moves this frame as a tracking-container child.

  # my four edge slots, in the order my arrange places them: the two full-width sides first, so
  # the flank columns share the vertical span left between their bands
  # hand-list-sanctioned: SystemTest_macroDocsToolbarDockSidesAndFloat (the top band offer, and the "Right"
  # and "Bottom" rows of the Dock submenu, built from this list) and SystemTest_macroDockAnyFrame (the left
  # band offer) fail on a side missing here or spelled apart from my slots' keys
  @DOCK_SIDES: ["top", "bottom", "left", "right"]

  # TODO we already have the concept of "droplet" widget
  # so probably we should re-use that. The current drop
  # area management seems a little byzantine...

  # An EMPTY frame accepts drops (Widget's class default is false); the
  # ctor/reset/content paths then enable/disable per content state.
  _acceptsDrops: true

  # the title bar -- ONE child (FrameBarWdgt) owning the five title-strip
  # pieces and the title half of the skin
  bar: undefined
  # ALIASES into the bar's pieces: same instances, frame-side names -- these are
  # load-bearing contracts (MacroToolkit + the macro tests reach win.label /
  # win.closeButton / win.editButton / win.collapseUncollapseSwitchButton /
  # win.titlebarBackground; FolderWindowWdgt supplies its own closeButton;
  # showEditModeInBar drives @editButton). Kept in sync at the three mutation
  # points: build, edit-button destroy on collapse, recreate on uncollapse. Each is
  # undefined while my strip carries no such piece (a host-owned frame's close, a
  # docked band's edit toggle, the collapse piece of a band no thicker than its strip).
  label: undefined
  closeButton: undefined
  editButton: undefined
  collapseUncollapseSwitchButton: undefined
  titlebarBackground: undefined
  resizer: undefined
  padding: undefined
  contents: undefined
  # MY EMPTY-STATE PLACEHOLDER, which exists exactly while I hold nothing else: whenever it is
  # defined it is my mounted @contents. It is built when I start empty or lose my contents, and
  # destroyed the moment real contents arrive -- never kept off my tree, so a copy, a save and the
  # world inventory meet it as an ordinary child or not at all. A placeholder that LEAVES me,
  # by any route, stops being mine: the next one is built fresh.
  defaultContents: undefined
  # MY FOUR EDGE SLOTS (program ruling C12): a `side -> [FrameWdgt, …]` map, each side's docked
  # frames in a list OUTERMOST FIRST. A frame docked at a side joins its list at the END, nearest my
  # content, and the bands already there stay: no dock destroys a band. Each is an ordinary frame
  # carrying an EdgeDockLayoutSpec of mine — no type test, no docked SKIN: the spec owns its
  # placement, and its card skin, its grip and its missing close/resizer all derive from that. A
  # framed citizen whose kind declares its toolbars (_toolbarClasses) gets each docked here at
  # construction, recorded as a band my content BROUGHT (EdgeDockLayoutSpec.broughtByContent): each
  # docked again while no such band holds its kind, and offered on my "Toolbar" row then; a plain
  # window docks none for what it holds, so a content change retires no band. A band is STABLE
  # across mode flips: view mode DISENGAGES the dock of a band whose payload is there for editing (a
  # toolbar: zero layout contribution, hidden) instead of churning the tree, and every other band
  # stands where it is (EdgeDockLayoutSpec.engagedUnder). Built per instance in the constructor, one
  # list per side of DOCK_SIDES -- a class-level object literal would be ONE map shared by every
  # frame.
  dockedFrames: undefined

  # THE DRAWING CHOICES I HOLD, one field per PIECE (User.DRAWING_CHOICE_FIELDS), each while I wear,
  # in an edge slot, a toolbar whose cells choose that piece: the tool (a class's NAME), the ink (a Color), the
  # pen's size step (a number from 1); undefined for a piece I do not hold. I am one of the two holders
  # of a choice (the person, User, is the other) and answer the same keyed pair, heldDrawingChoice /
  # holdDrawingChoice, so what reads a holder never asks which kind it found. I hold only the value:
  # what a tool's name means is its class's business (MarkWdgt.named), and the payloads I dock tell me when to adopt or
  # give up a piece (they are told of their own arrival and departure: _dockFrameNoSettle,
  # _reactToChildRemoved). Ordinary fields -- a string, a value-class Color, a number -- so they ride
  # my save and my copy as they stand.
  armedDrawingTool: undefined
  drawingInk: undefined
  drawingSizeStep: undefined
  # THE TOOL I HELD BEFORE the one I hold (a NAME; undefined: none then, or no change yet), kept by the
  # one write of a choice as my tool changes (User.writeDrawingChoice), so a tool that hands the tool
  # back -- the colour picker, once it has picked -- re-arms it (MarkWdgt.armPreviousTool).
  # An ordinary field too, riding my save and my copy as the three above do.
  previousDrawingTool: undefined

  # ===== LIFETIME: one state, two manifestations of it (program rulings C2/C3) =====
  # MY ONE LIFETIME STATE, which every transient-vs-furniture branch below reads:
  #   'transient'  — mid-gesture UI (a menu, a prompt). The next click outside me (or on a
  #                  descendant that triggers) dismisses me; a world snapshot drops me;
  #                  dismissal destroys me outright.
  #   'persistent' — furniture: a window, or a pinned pop-up. Nothing outside me dismisses me,
  #                  a snapshot saves me, and closing me re-homes me to the bin like any widget.
  # It CHANGES mid-life — pinning is exactly that change — which is why it is a state on one
  # class rather than two class hierarchies. Set through setLifetime / _setLifetimeNoSettle,
  # which is also where every consequence of the change lives. A frame is born furniture; the
  # pop-up citizens (MenuWdgt / PromptWdgt) declare 'transient' in their own constructors.
  lifetime: 'persistent'
  # Serialization: my closure mark pairs with the world.popUpsMarkedForClosure set, which is never
  # serialized, so it must not persist — a triggering menu-item click marks its menu BEFORE running
  # the action, so a menu-driven save would otherwise bake the mark into the file. (__add also
  # clears it on attach, but the file should not carry it in the first place.) A deep-copied true
  # mark (the same menu action can duplicate its own menu) is inert on the clone: it is never in the
  # world's set (no aligner puts it there), and that same __add clear wipes the field on the clone's
  # first attach. Merged up the chain by Serializer.transientsForClass — this ADDS to Widget's list.
  # The host a grab lifted me out of as the band its content brought (_liftedAsTheOwnBandOf) lasts
  # one gesture, and a file has no gesture in flight.
  @serializationTransients: ["isPopUpMarkedForClosure", "_liftedAsTheOwnBandOf"]
  isPopUpMarkedForClosure: false
  # the widgetOpeningThePopUp gets the "parent" pop-up, and tells an
  # opener which open pop-up is its own (ChangeFontButtonWdgt._myOpenFontsMenu
  # finds its open Fonts menu by it, at every press).
  # the "parent" pop-up is the menu that this menu is attached to,
  # but we need this extra property because it's not the
  # actual parent. The reason is that menus are actually attached
  # to the world widget. This is for a couple of reasons:
  # 1) they can still appear at the top even if the "parent menu"
  #    or the parent object are not in the foreground. This is
  #    what happens for example in OSX, you can right-click on a
  #    widget that is not in the background but the menu that comes up
  #    will be in the foreground.
  # 2) they can appear unoccluded if the "parent widget" or "parent object"
  #    are in a widget that clips at its boundaries.
  # undefined on a window: nothing opened it.
  widgetOpeningThePopUp: undefined

  # the geometry remembered ACROSS a collapse, so uncollapsing restores what was there: recorded in
  # _beforeChildCollapsed. undefined until the first collapse.
  contentsExtentWhenCollapsed: undefined
  extentWhenCollapsed: undefined

  # the width my bar has been given while collapsed, by my grip, a halo's handle or a setter
  # (_noteAWidthAskedOfMyBar), which it goes back to at each collapse. undefined for a bar nobody has
  # resized, which simply has my width. A width given to my bar is about the bar, so from then on the two
  # leave each other alone: it does not change the width I come back at, and resizing me does not change it.
  barsOwnWidth: undefined

  # the extent my payload had in a dock band, carried across the grab that lifts me out of it:
  # read in _beforeBeingGrabbed, applied (and cleared) in _reactToBeingGrabbed
  _payloadExtentInTheBand: undefined

  # the host whose content brought me, the band, carried across the grab that lifts me out of its
  # slot: read in _beforeBeingGrabbed, and at the drop that ends that gesture (_reactToBeingDropped),
  # which clears it. Docked on that same host by that same drop, I have only changed side, as by my
  # "Dock" row, and stay the band its content brought. undefined for a band a person docked, and
  # outside a grab.
  _liftedAsTheOwnBandOf: undefined

  #: title bar

  # §4.1 pure measure (Stage D): a window's preferred height-at-width, side-effect-free (no
  # @bounds write, no seam) -- it MIRRORS the steady-state _positionAndResizeChildren WITHOUT
  # mutating anything, so a parent (a stack/scroll holding this window) can MEASURE this window
  # instead of mutating-it-and-reading-the-applied-height-back. Replaces the Stage-B stub.
  #
  #   window height = content height-at-its-allotted-width + chrome
  #
  # - chrome (== the arrange's partOfHeightUsedUp): the title strip plus the body's edges and margins,
  #   and the grip strip when I offer a grip -- chrome comes from the shared _chromeHeight (one home
  #   for the measure and the arrange).
  # - content height: when the content sets its height FREELY (a scroller / slider / document fills
  #   whatever height the window is dragged to), the height is the window's OWN height minus chrome
  #   (mirrors the contentsRecursivelyCanSetHeightFreely branch); otherwise the content DICTATES the
  #   height (wrapping text, a stack, an aspect widget), so we RECURSE into its measure at the width
  #   it gets in the window -- getWidthInStack(availW - _chromeWidth()), which reproduces the
  #   arrange's no-arg getWidthInStack() since availableWidthForContents() == width() - _chromeWidth().
  # contentsRecursivelyCanSetHeightFreely is width-independent, so testing it here (before the
  # recursion) matches the arrange's post-width-set test. A collapsed window is just its titlebar.

  # THE bar spec -- what my title bar carries, at which metrics, along which axis. ONE
  # derivation, read by the bar for BOTH its build and its arrange and by my own chrome
  # accounting, so a manifestation of a frame is a ROSTER OF PIECES and a set of dials, never
  # a bar subclass (program rulings C5/C6/C13/C15/G2/G3). The fields:
  #
  #   pieces        the strip's roster, left to right. The names before "title" lead from the
  #                 bar's left edge, the ones after it trail from its right edge, "title" takes
  #                 the span between. A free-floating frame offers "close"; a HOST-OWNED one
  #                 does not -- a host that owns my placement owns my membership, and you leave
  #                 such a host by dragging out, with right-click ➜ close as the fallback (C6).
  #                 "collapse" is offered where collapsing gives room back (_offersCollapse):
  #                 by every frame but a docked band no thicker than its strip.
  #   resizer       which resize affordance the frame offers: "payloadSized" (the grip, iff the
  #                 payload sizes freely) or "none". The grip answers the same free-floating
  #                 predicate itself in HandleWdgt.wouldShow -- ONE home, so this field states the
  #                 policy the payload half adds to it. The grip strip follows the grip.
  #   axis          the direction the strip runs. A free frame's bar is on top, always (C15).
  #   showsText     whether the title piece carries its text (a bar too thin for text does not).
  #   naturalWidth  what the bar contributes to its frame's width hug: "none" asks for nothing,
  #                 "titleText" hugs the title text.
  #   thickness / slotSize / pieceLengths / glyphSizes / padding / ruleWidth / textHeight
  #                 the metrics, each read off the theme (G2): the strip's own thickness, the
  #                 target box a piece advances the strip by, the length along the strip of a piece
  #                 that is longer than that box, by piece name (every other piece is one slot),
  #                 the side of the glyph each button piece draws inside its box, by piece name
  #                 (G3: a target and its mark are separate dials; the window controls and the edit
  #                 toggle's icons are two glyph sizes, and a strip that carries no button piece
  #                 names none), the inset the strip keeps
  #                 from my edges, the width of the rule the strip draws along its content-facing
  #                 edge, and the title's height. Every strip's padding is my BORDER: its
  #                 background sits inside it along my outer side (and, for a window strip, at
  #                 both ends, with its pieces), so its thickness is that border, its band and
  #                 its own rule (redesign plan §4 W1, W2). A window strip's band is one row of
  #                 abutting targets. A window title's height is its piece's own line height,
  #                 read off the piece once it exists (the theme's stand-in before).
  #   bandInset / titleInset
  #                 a pop-up header's own two, named by its spec alone: how far past my border, at
  #                 both ends, its band stops (my content padding, so the band spans exactly the
  #                 content box my rows span), and how far into the band its title text starts.
  #   fontRole      the title's font: a theme font role (family, size and weight together).
  #
  #   titleStyle    how the title strip is built and laid out: "windowBar" (the strip spans my
  #                 whole top edge inside my border, the title text centred in the span the
  #                 pieces leave) or "menuHeader" (a flat header band across my content box,
  #                 inside my border, ruled along its bottom; the title text hugs itself, starts
  #                 the title inset into the band and is centred down it).
  #
  # WHICH row applies is my LIFETIME (program ruling C4): a TRANSIENT frame is a menu and wears
  # the pop-up row -- `pieces: ["title"]` (a tap on it pins the frame), `naturalWidth: "titleText"`,
  # the menu-header metrics. A PERSISTENT one is furniture and wears the window row, whatever it
  # was born as: a pinned menu IS a window, down to its strip. Both are laid out by the same bar
  # through the same arrange. What the strip LOOKS like -- its background's appearance and colours,
  # its title's ink, its glyphs' ink -- is not the spec's: it is my look (_frameLook), which the bar
  # reads.
  _barSpec: ->
    return @_transientBarSpec() if @isTransientPopUp()
    theme = WorldWdgt.theme
    pieces = []
    pieces.push "close" if @isFreeFloating()
    pieces.push "collapse" if @_offersCollapse()
    pieces.push "title"
    # A DOCKED band's strip is a GRIP: take hold of it, or collapse it where collapsing gives room
    # back (_offersCollapse), and nothing else (program ruling C12) -- editing what a band holds is
    # not a band gesture, and a host that owns my placement owns what my strip offers, exactly as it
    # owns my close piece. Set free on the desktop I am an ordinary window again and carry the edit
    # toggle my payload's amenities call for (ruling C5).
    pieces.push "edit" if @offersEditToggle()

    axis = @_barAxis()
    pieces: pieces
    resizer: if @isFreeFloating() then "payloadSized" else "none"
    axis: axis
    # a strip running along my side is too narrow for a title, so it carries pieces only; and a
    # payload that says what it is while it shows (_payloadIdentifiesItself) needs no title either
    showsText: axis is "horizontal" and !@_payloadIdentifiesItself()
    naturalWidth: "none"
    # the strip, measured from my OUTER edge: my border, one row of targets, then the strip's own
    # rule, which my payload lies past.
    thickness: theme.barStripThickness
    slotSize: theme.barIconSize
    pieceLengths:
      edit: theme.barToggleBoxLength
    glyphSizes:
      close: theme.barControlGlyphSize
      collapse: theme.barControlGlyphSize
      edit: theme.barToggleGlyphSize
    padding: theme.frameBorderWidth
    ruleWidth: theme.barRuleWidth
    textHeight: @_windowTitleTextHeight()
    fontRole: theme.fonts.windowTitle
    titleStyle: "windowBar"

  # DO I OFFER MY COLLAPSE PIECE? A frame no host's slot holds always does. A docked band does where
  # collapsing gives room back: collapsed, a band IS its strip (_bandThicknessUnder), so a band no
  # thicker than its strip -- a one-row toolbar, as deep as a strip by construction -- would hide what
  # it holds and free nothing; and while I am collapsed, the piece is the way back. Pure: theme dials
  # and my band's own measure, never a laid-out extent. What my window strip's "collapse" piece reads
  # (_barSpec).
  _offersCollapse: ->
    dockSpec = @_myEdgeDockSpec()
    return true if !dockSpec? or @contents?.collapsed
    (@_bandThicknessUnder dockSpec) > WorldWdgt.theme.barStripThickness

  #: edit mode

  # Do I offer my own edit toggle -- the pencil in my strip? When my payload, or I, hold an edit mode
  # (providesAmenitiesForEditing) that can be switched -- not one held FIXED (alwaysInEditMode: a
  # folder window) -- and I am not a docked band (a band's strip is a grip: editing
  # what it holds is not a band gesture). What my window strip's "edit" piece reads (_barSpec; a
  # transient pop-up wears its own strip, with no such piece, and holds no mode anyway), and what makes
  # me a mode BOUNDARY: a window with its own toggle answers alone for its content's view mode,
  # whatever stands around it (Widget.sitsInViewModeContent). PUBLIC query.
  offersEditToggle: ->
    return false if @alwaysInEditMode
    !@_myEdgeDockSpec()? and @_holdsAnEditMode()

  # Do I hold an edit mode at all: do I, or does my payload, provide the amenities for editing
  # (providesAmenitiesForEditing)? A framed citizen declares them itself (a Maker's document), a
  # plain frame gets them from the content it wraps. The mode's flag is my payload's either way
  # (isInEditMode).
  _holdsAnEditMode: ->
    !!(@providesAmenitiesForEditing or @contents?.providesAmenitiesForEditing)

  #: title bar

  # The height my window title takes in my strip: the title piece's own line height (a fitted
  # string paints its text at the TOP of the box it is granted, so the box is exactly its text and
  # the strip centres that), its line box's pitch at its set font size. My strip derives in my
  # constructor before the piece exists, and the theme's stand-in answers until then -- every
  # arrange of the strip runs after the piece is built, so the title is placed by the real height.
  _windowTitleTextHeight: ->
    title = @bar?.label
    return WorldWdgt.theme.titleBarTextHeight unless title?
    title.linePitch title.originallySetFontSize

  # WHICH DIRECTION MY STRIP RUNS (program rulings C13/C15, as amended 2026-11-03:
  # docs/archive/toolbar-grid-and-bar-run.md), from my RUN alone (_runAxis) -- no per-frame knob,
  # and nothing about what I am or where I stand beyond what the run already says:
  #   NO RUN, my strip runs across my TOP, where a title reads. That is every frame whose bar has a
  # title to carry, and every collapsed frame nothing holds.
  #   EXPANDED, it runs ACROSS my run at its leading end -- down my left when I run left to right,
  # across my top when I run top to bottom -- so it costs my long side, which has room to spare. A
  # docked band's thickness so stays its payload's alone, and a wide toolbar window keeps its height.
  #   COLLAPSED, I AM my bar, so it runs ALONG my run: a full-width strip for a top/bottom dock, a
  # full-height sliver for a side one.
  _barAxis: ->
    run = @_runAxis()
    return "horizontal" unless run?
    return run if @contents?.collapsed
    if run is "horizontal" then "vertical" else "horizontal"

  # MY RUN: the axis I am long along, as given by whoever shapes me -- or undefined when nothing does.
  #   A host's SLOT gives the length of its edge (EdgeDockLayoutSpec.runAxis), expanded or collapsed:
  # the host keeps the slot's shape either way.
  #   Otherwise my PAYLOAD gives my longer side, while it shows and says what it is
  # (_payloadIdentifiesItself): such a payload needs no title, so nothing ties my bar to my top. A
  # square takes no run. My own extent decides, never my payload's, which my bar's side would feed
  # back into: the extent is what a person set, and a frame wrapping a payload (extentWrappingPayloadAt)
  # already has the payload's proportions -- a band lifted out of its slot has its band's, and a new
  # toolbar window sized to its natural grid (sizeToPayloadNaturalExtent) starts square.
  #   Otherwise I have none: a payload with a title to show, or a collapsed one, shapes nothing.
  _runAxis: ->
    dockSpec = @_myEdgeDockSpec()
    return dockSpec.runAxis() if dockSpec?
    return undefined unless @_payloadIdentifiesItself()
    return "horizontal" if @width() > @height()
    return "vertical" if @height() > @width()
    undefined

  # Does my payload, as it shows NOW, say what it is -- a toolbar, whose tools are its identity
  # (ToolbarWdgt.identifiesItself)? Then my title would only repeat it. A collapsed payload shows
  # nothing, so it says nothing, and my title is back exactly when its face is hidden.
  _payloadIdentifiesItself: ->
    return false unless @contents? and !@contents.collapsed
    !!@contents.identifiesItself?()

  #: docking

  # The edge spec a HOST handed me, if I am docked in one of its slots; undefined otherwise (a
  # desktop window, a card in a stack, a pop-up). The one place the "am I a band?" question is
  # asked, through the spec family's duck-typed capability query.
  _myEdgeDockSpec: ->
    return @layoutSpec if @layoutSpec?.isEdgeDock?()
    undefined

  # The window whose edge slot I occupy, or undefined when I am docked in none (a desktop window, a
  # window nested in another's content, a pop-up). PUBLIC, built on the private question above: my
  # payload asks it to learn whom it works for (ToolbarWdgt.hostWindow).
  dockHost: ->
    @parent if @_myEdgeDockSpec()?

  #: title bar

  # The POP-UP row of the same vocabulary: my strip is my header BAND -- inside my border, across
  # my content box (bandInset past the border at both ends, so it spans exactly what my rows
  # span), the title text plus a pixel of air above and below it, and below that the band's own
  # rule, its bottom edge (redesign plan §2 rule D). A tap on it pins me. Measured from my OUTER
  # edge like a window strip -- my border, the band, the rule -- so at its floor it is exactly as
  # thick as a window strip, and pinning me moves nothing below it. An UNTITLED pop-up carries no
  # strip at all: an empty roster, and a thickness of 0 so my rows start just inside my border.
  #   The band's height is read off the title piece, which hugs its own text and never
  # stretches (the bar sizes it to text and disables fitting), so this is stable applied
  # geometry, not a mutate-then-read-back. Before the piece exists -- the appearance derivation
  # runs in my constructor -- the window title's own height stands in.
  #   A titled band is floored at menuRowHeight: the tap that pins me lands on it, so it is a
  # target of the same size as a row (G3/G5), and it is one of my rows in every other respect.
  #   Its title's font is its TYPE's (_popUpTitleType), decided by what my title is, as its ink, which
  # my look names, is.
  _transientBarSpec: ->
    theme = WorldWdgt.theme
    titled = !!@_titleForContents @contents
    textHeight = @bar?.label?.height() ? theme.titleBarTextHeight
    bandHeight = Math.max textHeight + 2, theme.menuRowHeight
    pieces: (if titled then ["title"] else [])
    resizer: "none"
    axis: "horizontal"
    showsText: true
    naturalWidth: "titleText"
    thickness: (if titled then theme.frameBorderWidth + bandHeight + theme.menuHeaderRuleWidth else 0)
    slotSize: theme.barIconSize
    # a pop-up strip carries no button piece, so no glyph to size
    glyphSizes: {}
    padding: theme.frameBorderWidth
    bandInset: theme.menuContentPadding
    titleInset: theme.menuHeaderTitleInset
    ruleWidth: theme.menuHeaderRuleWidth
    textHeight: textHeight
    fontRole: @_popUpTitleType().fontRole
    titleStyle: "menuHeader"

  # What my title contributes to my payload's OWN row width: a pop-up's rows all equalize to the
  # widest entry, and its title is one of those entries even though it lives in my chrome (the
  # spec's "titleText" natural width): the title text, and its band's title inset on both sides of
  # it (the band spans the rows' width, so this is what keeps a long title clear of the band's
  # ends). The rows panel PULLS this through the pop-up climb, so a rows panel outside a frame (a
  # list's) simply gets nothing, and so does an untitled pop-up's, which has no title piece.
  _titleEntryWidth: ->
    spec = @_barSpec()
    return 0 unless spec.naturalWidth is "titleText" and @bar?.label?
    @bar.label.width() + 2 * spec.titleInset

  # What the titlebar strip takes out of my HEIGHT -- the bar spec's own thickness when the strip
  # runs across my top, nothing when it runs down my side. The measure, the arrange and the bar
  # itself read ONE number (§6.1 rule 1).
  _titlebarHeight: ->
    return 0 unless @_barSpec().axis is "horizontal"
    @_barSpec().thickness

  # The WIDTH twin: what a strip running down my side takes out of my width, and nothing when it
  # runs across my top. Exactly one of the two is ever non-zero -- a strip has one direction.
  _titlebarWidth: ->
    return 0 unless @_barSpec().axis is "vertical"
    @_barSpec().thickness

  #: layout

  # ===== my body's edges =====
  # My BODY is what my border encloses, less my strips: my payload and my docked bands lie in it.
  # Its inner edge sits in from my outer edge by my STRIP's thickness on the side my strip runs
  # along (the strip spans my border, its band and its rule: _barSpec), by my border inset and my
  # GRIP STRIP on the edge opposite it (_bodyEdgeBottom, _bodyEdgeRight), and by my BORDER INSET on
  # every other side. Past
  # those edges my payload keeps my BODY MARGIN, and the same margin
  # parts a band from my payload. A band stands in from those edges, on every side but the one it
  # faces my payload across, by the larger of my body margin and the theme's band inset
  # (_dockedBandInset is what the band inset adds past my margin). My body margin depends on what
  # my payload's class asks of me: a payload I keep ROOM round -- every PAGE (a surface you work on,
  # which declares wantsWindowPageGutter) and every Maker's scrolling pane (Docs' document, Draw's
  # drawing area, which declare wantsWindowRoom) -- keeps the theme's page gutter; any other payload,
  # a PANE whose edges are my own lines (an inspector, a folder), the theme's frame body margin. A
  # document keeps its own margin inside its edges besides (ViewportWdgt.planeMargin). My padding
  # (_chromePadding) is border inset plus the frame body margin: a pane's inset where no strip runs,
  # whatever my payload is.

  # The part of my padding that is my border: the theme's border width, which my padding always
  # holds (_chromePadding), whatever my payload is.
  _borderInset: ->
    WorldWdgt.theme.frameBorderWidth

  # The margin my payload keeps from every inner edge of my body, a strip's rule and a docked band's
  # side included. A payload I keep ROOM round keeps the theme's page gutter, read here at every
  # measure and arrange and never copied into me, so a saved or duplicated window keeps the room of
  # the world it lands in; any other payload keeps the part of my padding past my border (the
  # theme's frame body margin, _chromePadding). Every chrome term below reads this one answer, so
  # the measure and the arrange agree whichever it is. ROOM only: what my body's points do with a
  # drop and whose selection ring I paint ask whether my payload is a PAGE (_hostsAPage).
  _bodyMargin: ->
    return WorldWdgt.theme.windowPageGutter if @_keepsRoomRoundMyContent()
    @padding - @_borderInset()

  # Do I keep ROOM round my payload? Its class says so: a PAGE asks for it (wantsWindowPageGutter)
  # and a Maker's scrolling pane does (wantsWindowRoom), both capabilities asked through ?(), so a
  # payload that answers neither lies flush against my lines. Asked of my payload as its class is:
  # through any sugar island a rotation or a scale wrapped it in (Widget._dropPolicyProxy, the
  # payload-side look-through for a class question), since tilting a document or a sheet does not
  # change what it is, so its window keeps its room and its size. Asked at every read and never
  # kept, stored or serialized, because my payload can be swapped.
  _keepsRoomRoundMyContent: ->
    declarer = @contents?._dropPolicyProxy()
    !!(declarer?.wantsWindowPageGutter?() or declarer?.wantsWindowRoom?())

  # Is my payload a PAGE -- a surface you work on (a sheet, a canvas, a board) -- rather than a
  # PANE? The payload's class declares it (wantsWindowPageGutter, a capability asked through ?(): a
  # payload that does not answer is a pane). The PAGE SERVICES ask it, never the room: my body's
  # points receive drops for my page (dropReceiverForPointsOnMyBody) and my room holds my page's
  # selection ring (hostsSelectionRingOf); a pane I keep room round (a document, a drawing area)
  # keeps its own rules for both. Asked at every read and never kept, stored or serialized, because
  # my payload can be swapped.
  _hostsAPage: ->
    !!@contents?.wantsWindowPageGutter?()

  # THE ROOM I KEEP AROUND `aPayload`: my body margin (the theme's page gutter) when aPayload is my
  # content -- or the payload inside the island a rotation wrapped my content in -- and I keep room
  # round it, else 0: around a pane I keep no room round, a band, my strip or a widget that is not
  # mine I keep none. A content asks it of the window it stands in (Widget.standsInWindowPageGutter,
  # through ?(), seen through its islands), so what it shows of its own edge can follow the room I
  # already give it (a sheet draws no outline there, a stretchable page's edges follow the mode:
  # StretchablePanelWdgt._insetEdgeRects); a parent that does not answer keeps no room. Read live
  # and never stored, so it follows the theme and every re-parenting.
  pageGutterAround: (aPayload) ->
    return 0 unless @contents? and (aPayload is @contents or aPayload is @contents._dropPolicyProxy())
    return 0 unless @_keepsRoomRoundMyContent()
    @_bodyMargin()

  # DO I SHOW THE EXTENT OF `aPayload`: do I keep room round it (pageGutterAround) and am I in edit
  # mode? Then it is painted in the theme's content-editing tone (contentEditingFill), so the room
  # round it shows where it ends; in view mode it shows its own fill and stands alone. My mode is my
  # content's (isInEditMode), so the answer flips with the core that flips it, and every content
  # whose fill reads it repaints there. A content asks it through ?() (Widget.showsExtentInWindow);
  # read at paint and never stored.
  showsContentExtentOf: (aPayload) ->
    (@pageGutterAround aPayload) > 0 and @isInEditMode()

  #: drag and drop

  # WHO RECEIVES A DROP ON MY BODY -- on a point of it that none of my children covers: my room,
  # my border. While I keep room around a PAGE that room is the page's, so a payload
  # released there goes to the page: to the child my page names as receiving drops around it
  # (receiverOfDropsAroundMe, asked through ?(): a stretchable page's content), else to my page
  # itself, and the page's own drop rules decide from there (a page that refuses a payload refuses
  # it in my room too, and the climb goes on past me as it would from me). Around a PANE (a payload
  # that is no page and no window, whether I keep room round it or not), my body's points go where
  # the pane's own body's go (its dropReceiverForPointsOnMyBody, asked through ?()): a pane keeping
  # a margin of its own (a document: ViewportWdgt.planeMargin; a drawing area: its page) names what
  # takes a drop there, so a payload released in my room, on my grip strip or beside a docked band
  # lands as one released in the pane's own margin does. Around any other
  # payload -- a pane that names nobody (one keeping no margin, a placeholder), a window, a
  # collapsed payload -- nobody: the climb starts at me, and I refuse drops while I hold content. A
  # point on my strip, my grip or a docked band is that child's, never mine; my grip strip beside
  # my grip is my body, so it counts here, and a payload released on it lands inside the page, or
  # the pane's plane, like one released in the gutter or the margin. PUBLIC: the hand asks it,
  # through ?(), of the top widget under the pointer, where both its drop climbs start
  # (ActivePointerWdgt._dropClimbStart) and where its drop learns that a release fell in my gutter
  # (_targetReachedThroughAGutter); its dock offer and a press never ask it.
  dropReceiverForPointsOnMyBody: ->
    return undefined if !@contents? or @contents.collapsed
    return (@contents.receiverOfDropsAroundMe?() ? @contents) if @_hostsAPage()
    return undefined if @contents.isFrame?()
    @contents.dropReceiverForPointsOnMyBody?()

  #: layout

  # How far in from my outer TOP my body's inner edge sits: my strip, when it runs across my top
  # (it always spans my border), else my border inset.
  _bodyEdgeTop: ->
    Math.max @_titlebarHeight(), @_borderInset()

  # The LEFT twin: my strip when it runs down my side, else my border inset. A title strip runs
  # along my top or my left, never elsewhere.
  _bodyEdgeLeft: ->
    Math.max @_titlebarWidth(), @_borderInset()

  # The BOTTOM twin: my border inset, and the grip strip inside it while it lies along my bottom. So
  # my payload's margin to my grip strip is the very margin it keeps from my title strip's rule.
  _bodyEdgeBottom: ->
    @_borderInset() + @_gripStripThicknessAt "bottom"

  # The RIGHT twin: my border inset, and the grip strip inside it while it lies down my right.
  _bodyEdgeRight: ->
    @_borderInset() + @_gripStripThicknessAt "right"

  # WHICH OF MY EDGES MY GRIP STRIP LIES ALONG: the one opposite my bar -- my bottom under a bar across
  # my top, my right beside a bar down my left -- so my strips stand at the two ends of whatever my bar
  # crosses, and the grip keeps the corner it always has. Undefined while I have no strip: exactly
  # while my grip would not show, so a frame with nothing to resize keeps that room for its payload. It
  # asks my grip the question my grip's own showing answers (HandleWdgt.wouldShow: free-floating, and
  # not standing in a window in view mode), never whether it shows yet: the measure and the arrange
  # read this, and a visibility is never a layout input. A frame born without a grip (a pop-up, which
  # keeps none when pinned) has no strip, and neither has a frame still building, whose grip comes last.
  # Collapsed there is none whatever the grip answers: I have no body to keep a strip in, and a grip
  # with room stands on my bar. So my collapsed extent never depends on my grip.
  _gripStripSide: ->
    return undefined if @contents?.collapsed
    return undefined unless @resizer?.wouldShow()
    if @_barSpec().axis is "vertical" then "right" else "bottom"

  # What my grip strip takes out of my body at `side`: the theme's thickness when it lies there, else 0.
  _gripStripThicknessAt: (side) ->
    if @_gripStripSide() is side then WorldWdgt.theme.frameGripStripThickness else 0

  # Where my grip strip lies, in my LOCAL coordinates: inside my border, along the edge it lies on and
  # both ends of it. Undefined while I have none. My body's appearance paints it (FrameBodyAppearance).
  _gripStripRect: ->
    side = @_gripStripSide()
    return undefined unless side?
    thickness = WorldWdgt.theme.frameGripStripThickness
    border = @_borderInset()
    if side is "right"
      new Rectangle @width() - border - thickness, border, @width() - border, @height() - border
    else
      new Rectangle border, @height() - border - thickness, @width() - border, @height() - border

  # Where my payload's top-left sits from mine when it fills its region: past my body's leading
  # edges, the bands docked at my left and my top (each with its inset), and my body margin. The
  # arrange seats it there, and a frame re-wrapping a payload in place reads the same offset
  # (floatOutOfDock).
  _payloadOffset: ->
    new Point (@_bodyEdgeLeft() + @_leftDockThickness() + @_bodyMargin()),
      (@_bodyEdgeTop() + @_topDockThickness() + @_bodyMargin())

  # Window chrome height -- everything that is NOT content: my body's top and bottom edges (my grip
  # strip is in the bottom one), my body margin past each, and the bands docked at my top and bottom
  # with their insets. ONE home for the measure (preferredExtentForWidth) and the arrange
  # (_positionAndResizeChildren): they MUST agree, or the window's measure diverges from what its
  # arrange then applies (assessment §6.1 rule 1). In two terms: what my STRIPS take of my height
  # past my border inset (each body edge is my border inset plus the strip on it: my title strip
  # across my top, my grip strip along my bottom), and the rest, which is all a band measures
  # across itself.
  _chromeHeight: ->
    @_bodyEdgeTop() + @_bodyEdgeBottom() - 2 * @_borderInset() + @_chromeBesidesStripsAcross "vertical"

  # My chrome across `crossAxis` ("vertical": of my height; "horizontal": of my width) that is NO
  # strip's: my border inset and my body margin on both sides, and the bands docked on those two
  # sides with their insets. No term of it turns on where I stand, so it is what I measure across
  # myself as a BAND, in a slot or about to take one (_bandThicknessUnder), besides what the band
  # grants my payload: a band's strip runs across its run and a band keeps no grip strip, so no
  # strip of mine lies across it.
  _chromeBesidesStripsAcross: (crossAxis) ->
    docks = if crossAxis is "vertical" then @_topDockThickness() + @_bottomDockThickness() else @_leftDockThickness() + @_rightDockThickness()
    2 * (@_borderInset() + @_bodyMargin()) + docks

  #: docking

  # ===== the four edge slots' layout terms =====
  # The frames docked at one of my edges THAT COUNT, outermost first: each still my child, its
  # dock engaged (view mode disengages a tool band's, EdgeDockLayoutSpec.engagedUnder), and my body
  # actually there to hold them -- a collapsed frame is just its titlebar, so it has no body and no
  # bands. Pure reads: the measures consume these, so they never touch a laid-out extent (a band's
  # thickness is recorded on its spec).
  _bandsAt: (side) ->
    return [] if @contents?.collapsed
    (band for band in (@dockedFrames?[side] ? []) when band.parent == @ and band._myEdgeDockSpec()?.engaged)

  # The thickness each band that counts at `side` measures under the spec it carries
  # (_bandThicknessUnder), outermost first: what the measure sums (_dockThicknessAt) and the
  # placement cuts its box by (_bandBoxesAt).
  _bandThicknessesAt: (side) ->
    (band._bandThicknessUnder band.layoutSpec for band in @_bandsAt side)

  # Every frame in my slots, counting or not, in my slots' order: DOCK_SIDES, then each side's
  # outermost first. What asks after my bands as a whole reads it: whether a widget is one of them,
  # what I wear, which of them my content brought (_bandsMyContentBrought).
  _framesInMySlots: ->
    frames = []
    for side in FrameWdgt.DOCK_SIDES
      frames = frames.concat (@dockedFrames?[side] ? [])
    frames

  # What the bands docked at `side` take out of my body, past the body margin my payload offset and
  # my chrome already count at that edge: the slots of the bands that count there (_sideThicknessFor
  # of their thicknesses, _bandThicknessesAt). 0 for a side with no band that counts: none docked,
  # disengaged, or collapsed away.
  _dockThicknessAt: (side) ->
    @_sideThicknessFor @_bandThicknessesAt side

  # What bands of these `thicknesses` take out of my body at one side: each one's slot
  # (_slotThicknessFor), summed; 0 for none. The one home of a side's total: the measure reads it
  # (_dockThicknessAt) and the placement cuts the box of a side's bands out of it (_bandBoxesAt).
  _sideThicknessFor: (thicknesses) ->
    thickness = 0
    for bandThickness in thicknesses
      thickness += @_slotThicknessFor bandThickness
    thickness

  # What a band `bandThickness` thick takes out of my body, at whichever side: the band's inset, the
  # band, and my body margin between it and what stands inward of it (my content, or the side's next
  # band, whose own inset follows). One term for each slot of a side's total (_sideThicknessFor), for
  # where each band of a side stands past the one before (_bandBoxesAt), and for the slot a frame
  # about to dock would add (bandBoxIfDocked).
  _slotThicknessFor: (bandThickness) ->
    @_dockedBandInset() + bandThickness + @_bodyMargin()

  # How much further a band docked in one of my slots stands in, on its three outer sides, past my
  # body margin: what the theme's dockedBandInset asks beyond that margin, and nothing once my margin
  # reaches it. So every band stands the larger of my body margin and the band inset in from my
  # body's inner edges, whatever my payload is -- a page's gutter no wider than the band inset moves
  # no band, it only parts the band from the page (its fourth side, toward my payload, keeps my body
  # margin alone). Read at every measure and arrange, never copied into me, so a saved or duplicated
  # host places its bands in the current theme. A pure dial, as the slot terms above must be.
  _dockedBandInset: ->
    Math.max 0, WorldWdgt.theme.dockedBandInset - @_bodyMargin()

  # MY OWN cross extent as a band (program ruling C13) under `dockSpec`: the spec I carry in a
  # host's slot (a host asks it of each band that counts, _bandThicknessesAt, with the band's own
  # layoutSpec), or the one a host would hand me, asked before I dock so the hand can outline the
  # band a release would make (bandBoxIfDocked). Expanded, what the band grants my payload
  # (EdgeDockLayoutSpec.thicknessGrantedTo: a toolbar's own dockThickness, asked now at the depth in
  # cells the spec records, or the extent my payload arrived with) plus my chrome across the band
  # that is no strip's (my border and body margin on both sides, and my own bands there:
  # _chromeBesidesStripsAcross), so the payload gets exactly the extent it asked for and my grip,
  # running ACROSS the band, adds nothing; collapsed, I AM my bar, so the band is the strip's
  # thickness, the theme's one home of it (never 0 -- there has to be something left to tap). A pure
  # measure: no term reads where I stand, so the answer is the same before the dock and after it,
  # and none reads my strip's spec, which asks this measure whether I offer my collapse piece
  # (_offersCollapse).
  _bandThicknessUnder: (dockSpec) ->
    return WorldWdgt.theme.barStripThickness if @contents?.collapsed
    crossAxis = if dockSpec.runAxis() is "horizontal" then "vertical" else "horizontal"
    (dockSpec.thicknessGrantedTo @contents) + @_chromeBesidesStripsAcross crossAxis

  # The four named terms my chrome accounting reads (one home each side, so _chromeHeight and
  # _chromeWidth stay readable).
  _topDockThickness: ->
    @_dockThicknessAt "top"

  _bottomDockThickness: ->
    @_dockThicknessAt "bottom"

  _leftDockThickness: ->
    @_dockThicknessAt "left"

  _rightDockThickness: ->
    @_dockThicknessAt "right"

  #: layout

  # Frame chrome WIDTH -- everything that is not content width: my body's left and right edges (a
  # strip running down my side is the left one), my body margin past each, and the bands docked
  # on either flank with their insets. The width sibling of _chromeHeight, and the ONE home the
  # measures and the arrange both read (§6.1 rule 1): availableWidthForContents, the width
  # negotiation and the first-placement hug all route through it.
  _chromeWidth: ->
    @_bodyEdgeLeft() + @_bodyEdgeRight() - 2 * @_borderInset() + @_chromeBesidesStripsAcross "horizontal"

  # (U2) The first-placement WIDTH negotiation, as a PURE function of the spec's
  # preferredStartingWidth sentinels -- ONE home for the measure's pre-capture branch (below)
  # and the arrange's first-placement branch: they MUST agree (assessment §6.1 rule 1), or a
  # parent measuring this window mid-construction diverges from what the window's own arrange
  # then applies -- that divergence (the old flag guard reported the CURRENT, pre-negotiation
  # extent) was the root of the nested-window settle re-visits. availW = the window width the
  # caller proposes (the arrange passes its own current width).
  _negotiatedContentWidth: (availW) ->
    spec = @contents.contentStackSpec()
    if spec.preferredStartingWidth == FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW
      # (U3-C) "the size I have now" through the content's preferredExtent, not its raw
      # width(): identical for plain content (base preferredExtent IS the applied extent),
      # but content whose OWN first placement is pending (a nested window) answers with the
      # extent that placement will produce -- so this window places it at its FINAL size in
      # one shot and the settle loop's injection never has to re-visit us.
      @contents.preferredExtent().x
    else if spec.preferredStartingWidth == FrameContentLayoutSpec.DONT_MIND
      availW - @_chromeWidth()
    else
      spec.preferredStartingWidth

  # (§9.7-Q, owner-decided 2026-07-17) THE width a first placement hands the content, as a
  # pure function of MY OWN attachment -- ONE home for the arrange's first-placement branch
  # and the measure's pre-capture branch (§6.1 rule 1, same contract as _negotiatedContentWidth):
  # - my own attachment is FREE-FLOATING (a desktop window): the content gets the width it
  #   asked for (the sentinel negotiation above) and the window HUGS it -- unchanged.
  # - I am CONTAINER-OWNED (window content / stack element): THE CONTAINER OWNS MY WIDTH.
  #   I never self-resize to the content, and the content gets the same container-derived
  #   width a captured window would hand it (getWidthInStack is total pre-capture, U2) --
  #   a container-owned window sizes like a captured one FROM BIRTH. This deletes the
  #   first-placement shrink->re-widen width ping-pong structurally (suite-verified
  #   byte-identical: every suite-covered hug of a container-owned window was anyway
  #   reasserted to exactly this width by its container's re-fit).
  _firstPlacementContentWidth: (availW) ->
    if @isFreeFloating()
      @_negotiatedContentWidth availW
    else
      @contents.contentStackSpec().getWidthInStack availW - @_chromeWidth()

  # (U3-C) A window whose first placement is PENDING (content spec uncaptured) answers
  # preferredExtent with the extent that placement will produce -- the PURE mirror of the
  # arrange's first-placement branch (width: the negotiation + padding + the not-freefloating
  # clamp; height: the pre-capture measure at that width, which mirrors the height sentinels).
  # A collapsed-content or captured (steady-state) window IS its applied extent, like any
  # plain widget. Recursion (a window in a window in ...) terminates at plain content.
  preferredExtent: ->
    spec = @contents?.contentStackSpec()
    if !spec? or spec.desiredWidth? or @contents.collapsed then return @extent()
    if @isFreeFloating() and spec.preferredStartingWidth != FrameContentLayoutSpec.DONT_MIND
      # the width hug (DESKTOP windows only -- §9.7-Q, same own-layoutSpec predicate as the
      # arrange's first-placement branch, incl. the not-recursively-freefloating min-clamp;
      # keep the two in lockstep)
      windowWidth = @_negotiatedContentWidth(@width()) + @_chromeWidth()
      if !@recursivelyAttachedAsFreeFloating()
        windowWidth = Math.min @width(), windowWidth
    else
      # container-owned (or DONT_MIND): the width stays what the container hands me
      windowWidth = @width()
    new Point windowWidth, @preferredExtentForWidth(windowWidth).y

  preferredExtentForWidth: (availW) ->
    if @contents? and !@contents.collapsed
      spec = @contents.contentStackSpec()
      # A content transiently WITHOUT its layoutSpec (mid drop/delete) has no derivable measure --
      # keep the measure total and report the current extent.
      if !spec? then return new Point (availW ? @width()), @height()
      chrome = @_chromeHeight()
      if !spec.desiredWidth? and !@_myEdgeDockSpec()?
        # FIRST placement hasn't run yet -- the spec capture is the one-shot latch (U2; this
        # branch replaced the deleted contentNeverSetInPlaceYet guard). Mirror the arrange's
        # first-placement negotiation PURELY, so an outer container measuring this window
        # DURING construction already sees the extent the window's own arrange will take --
        # not the garbage pre-negotiation extent the old guard reported. The recursion into
        # the content's measure is safe pre-capture: getWidthInStack is total (U2). A band
        # negotiates nothing, so it measures as its arrange takes it, the steady way.
        if spec.preferredStartingHeight == FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW
          # (U3-C) through preferredExtent, not raw height() -- see _negotiatedContentWidth
          desiredHeight = @contents.preferredExtent().y
          if !@recursivelyAttachedAsFreeFloating()
            desiredHeight = Math.min desiredHeight, @height() - chrome
        else if spec.preferredStartingHeight == FrameContentLayoutSpec.DONT_MIND
          desiredHeight = Math.round @height() - chrome
        else
          # (§9.7-Q) through the shared first-placement width -- container-owned windows
          # measure at the container-derived width, desktop windows at the negotiated one,
          # exactly as the arrange will apply (lockstep via _firstPlacementContentWidth).
          desiredHeight = @contents.preferredExtentForWidth(@_firstPlacementContentWidth(availW ? @width())).y
        return new Point (availW ? @width()), desiredHeight + chrome
      return new Point availW, (@_steadyContentHeight availW, @_chromeWidth(), chrome) + chrome
    else if @contents?.collapsed
      return new Point availW, @_titlebarHeight()
    return new Point availW, @height()

  # The height my content takes once its first placement is behind it, `availW` wide and my chrome
  # taking `chromeWidth` and `chromeHeight` of me: the room my height leaves, when the content sets
  # its height freely; else its own height at the width my chrome leaves it. The steady-state rule
  # of the measure above, with my chrome as PARAMETERS, so the same rule answers for the chrome I
  # have and for the chrome a dock about to be made would give me (bandBoxIfDocked).
  _steadyContentHeight: (availW, chromeWidth, chromeHeight) ->
    return Math.round @height() - chromeHeight if @contentsRecursivelyCanSetHeightFreely()
    recommendedElementWidth = @contents.contentStackSpec().getWidthInStack availW - chromeWidth
    @contents.preferredExtentForWidth(recommendedElementWidth).y

  #: initialization

  # `contents` (the widget this window wraps) is the one meaningful argument; every call site
  # passes only it. closeButton is optional, supplied via the opts object (FolderWindowWdgt
  # injects its own). The former `internal` / `alwaysShowInternalExternalButton`
  # positional args are GONE (P5 arg-object conversion): internal-ness is DERIVED from parentage
  # (see isInternal) and the internal/external switch button is gone, so both were inert — neither
  # was ever bound to `@`, stored, or serialized.
  constructor: (@contents, opts = {}) ->
    super()
    @closeButton = opts.closeButton

    if !@contents?
      @defaultContents = new FrameContentsPlaceholderText
      @contents = @defaultContents
    else if @contents._contentStackSpec?.isFrameContentSpec?()
      # (U2 re-arm, constructor edition) ctor-supplied content may be a VETERAN
      # of a previous windowed life (the bin: closed with its window destroyed,
      # then re-wrapped fresh at the next open), carrying a spec still LATCHED
      # and still BOUND (@stack) to the dead window -- widths would then be
      # granted from the dead frame's frozen geometry (the reopened-bin bug,
      # 2026-07-23). Un-latch exactly as the public add does for a cross-window
      # remount (see add's isSameContentRemount note): this mount's first
      # placement then re-captures and re-binds. A fresh spec is already
      # unlatched, so this is a no-op for the universal fresh-content case.
      @contents._contentStackSpec.desiredWidth = undefined

    @dockedFrames = {}
    for side in FrameWdgt.DOCK_SIDES
      @dockedFrames[side] = []
    @padding = @_chromePadding()
    # TODO this looks better:
    #@padding = 10
    # I am born in my look's body (the one derivation that decides it); my strip, built next, is
    # skinned by its own build. A pop-up citizen declares its lifetime before this constructor
    # runs, so a menu is born in the menu box.
    @_deriveAndSetBodyAppearance()
    @_buildAndConnectChildren()

    if @contents == @defaultContents
      @_setEmptyWindowLabelNoSettle()
    else
      @disableDrops()
      # an UNTITLED pop-up carries no title piece at all, so there is nothing to title
      @_retitleNoSettle @_titleForContents @contents

    # settled-after-new: SETTLE the starting extent as the constructor's LAST act (was
    # @_applyExtent, which left a pending re-fit -- and, for default contents, the
    # _setEmptyWindowLabelNoSettle label too -- so `new FrameWdgt` returned UNsettled). This flushes both.
    # Kept on the public setExtent rather than folded into _buildAndConnectChildrenNoSettle: that core is
    # SHARED with the rebuild-on-drop paths, which must NOT reset a user-resized window back to its default.
    @setExtent @_initialExtent()

  # The extent I take at construction. A window opens at a default size the opener then imposes
  # over; a frame born TRANSIENT is mid-gesture UI, sized by what it holds from the moment it
  # exists, so `new MenuWdgt` hands back something with a real extent rather than a placeholder one.
  _initialExtent: ->
    if @isTransientPopUp()
      @preferredExtent()
    else
      new Point 300, 300

  #: layout

  # SIZE ME TO MY PAYLOAD -- the one derivation a free-floating home with a self-measuring payload
  # uses instead of a number from its opener (owner ruling: a floating toolbar hugs its cells, one
  # criterion for every toolbar). The payload names its own box within the ROOM I have left, which
  # is the world minus my chrome: C10's never-bigger-than-the-world, handed to the payload as a
  # budget so a payload that must give something up knows exactly how much there is.
  #   Capability-dispatched (the isFrame?() idiom): a payload with no answer is untouched, so this
  # is a capability a payload opts into, never a type test here.
  sizeToPayloadNaturalExtent: ->
    @_settleLayoutsAfter => @_sizeToPayloadNaturalExtentNoSettle()

  # sizeToPayloadNaturalExtent's core, which a payload already inside a settle runs itself: a toolbar
  # whose roster grew or shrank re-hugged as it stands (ToolbarWdgt._reconcileRosterNoSettle),
  # `depthInCells` and `runsVertically` handed to its measure (naturalPayloadExtentWithin), which takes
  # its own depth, running down, where it is handed none. Only a free-floating frame takes the size
  # (_setExtentNoSettle). One standing on the desktop then keeps inside it, as every window sized or
  # placed by code is kept (moveWithin's core, _moveWithinNoSettle, reading the size just asked for):
  # the room caps how big I grow, never where I stand, so a window low on the desktop that grows would
  # reach past its bottom edge. A window being built stands on no desktop yet, and its opener places
  # it, then keeps it inside (WorldWdgt.openFrameWith, ToolbarCreatorButtonWdgt._buildToolWindow).
  _sizeToPayloadNaturalExtentNoSettle: (depthInCells, runsVertically) ->
    return unless @contents?.naturalPayloadExtentWithin?
    return unless @contents.contentStackSpec()?
    chromeWidth = @_chromeWidth()
    chromeHeight = @_chromeHeight()
    room = new Point (world.width() - chromeWidth), (world.height() - chromeHeight)
    payloadExtent = @contents.naturalPayloadExtentWithin room, depthInCells, runsVertically
    @_setExtentNoSettle new Point (payloadExtent.x + chromeWidth), (payloadExtent.y + chromeHeight)
    @_moveWithinNoSettle world  if @parent is world
    return

  # MY PADDING: my border (a payload lies inside the outline I stroke over it) plus the theme's
  # frame body margin past it -- how far a PANE payload sits in from my OUTER edge where no strip
  # runs (see "my body's edges" for how the strip side and a docked band read it). The same for
  # every manifestation: a pop-up's rows lie inside my border like any pane, and the padding they
  # keep inside it is their rows panel's own (the pop-up's content padding, handed to its
  # CommandPanelWdgt). Read once, at construction, and kept as my padding whatever my payload is: a
  # payload I keep ROOM round keeps the theme's page gutter, which _bodyMargin reads at every
  # measure in place of this.
  _chromePadding: ->
    theme = WorldWdgt.theme
    theme.frameBorderWidth + theme.frameBodyMargin


  #: shortcuts

  # in general, windows just create a reference of themselves and
  # that is it. However, windows containing a ScriptWdgt create
  # a special type of reference that has a slightly different icon
  # and when pressed actually runs the script rather than
  # bringing up the script
  # (the trailing opts rides through — the arrow-contract declaration, plan §4.4)
  createReference: (placeToDropItIn = world, referenceName, opts = {}) ->
    # ScriptWdgt content yields a special script shortcut (runs the script on a press);
    # any other content falls to the default reference via super. The content type decides via
    # specialFrameReferenceShortcut instead of `@contents instanceof ScriptWdgt`.
    # (type-test-elimination campaign)
    widgetToAdd = @contents?.specialFrameReferenceShortcut?(@, referenceName, opts)
    if widgetToAdd?
      # this "add" is going to try to position the reference
      # in some smart way (i.e. according to a grid)
      placeToDropItIn.add widgetToAdd
      widgetToAdd.setExtent WidgetHolderWithCaptionWdgt.standardDesktopIconExtent()
      @bringToForeground()
      widgetToAdd
    else
      super

  # The core's shortcut-class seam (Widget._buildShortcutWidget): my content's specialization
  # must hold on the paths that never reach the menu override above — a folder-drop FILING and
  # the save-close prompt both route through _createReferenceAndCloseNoSettle, so a filed script
  # window keeps its script-ness (a run-on-press ScriptShortcutWdgt, not a plain document
  # shortcut). Content without a specialization falls to the base document shortcut.
  _buildShortcutWidget: (referenceName, opts) ->
    @contents?.specialFrameReferenceShortcut?(@, referenceName, opts) ? super referenceName, opts


  #: testing

  # A window is "internal" -- drawn with the flat, embedded title-bar skin and called an
  # "internal window" -- exactly when it is NESTED inside a real container: its parent is
  # neither the desktop (world) nor the hand (world.hand, its transient parent while being
  # float-dragged). DERIVED from parentage rather than a stored flag, so the skin simply
  # FOLLOWS where the window lives -- drag it into a container and it reads internal, out to
  # the desktop and it reads external -- re-applied on every (re)parenting by _reactToBeingAdded.
  # This is what let us delete makeInternal / makeExternal and the manual internal/external
  # switch button: nesting a window (drag-with-dwell) or ejecting it (drag-out, Phase 3 rule
  # flip) now updates the skin automatically, no toggle needed.
  isInternal: ->
    # A sugar island -- the transient TransformFrameWdgt that setRotationDegrees/setScaleFactor wraps a
    # widget in to tilt/scale it -- is an IMPLEMENTATION DETAIL of "this window is tilted", NOT a real
    # container the window was nested into. Classify against my REAL container (through any sugar wrap):
    # tilting an EXTERNAL window keeps it external (true parent still world), a tilted INTERNAL window keeps
    # it internal (true parent still the real container). The look-through idiom is shared with
    # BinWdgt.holds (§7.5 Bug A/B) -- one _parentThroughIslands, not a bespoke check per site.
    # Option B (latent 2): the look-through also climbs EXPLICIT sole-content islands, so an
    # explicitly-islanded window on the desktop reads EXTERNAL (its real home is the world).
    p = @_parentThroughIslands()
    p? and p isnt world and p isnt world?.hand

  # Am I a TOP-LEVEL WINDOW -- furniture standing on the desktop? Persistent (a transient menu or
  # prompt is mid-gesture UI), and my real home is the world: my parent seen through any transform
  # island I ride as its sole content (_parentThroughIslands, isInternal's look-through), so a tilted
  # window is one. A card and a docked band live in a real container, a frame riding the hand or
  # parked off the tree (in the bin) stands on no desktop, and none of them is one. Visibility is not
  # part of it: the hidden error console is a top-level window nobody sees. The world's FOCUS asks it
  # of each frame on its desktop (WorldWdgt._deriveFocusedFrame): the frontmost visible one is the
  # focused frame. Its SELECTION asks it too, and never names one (WorldWdgt._setEditorFocusNoSettle):
  # a top-level window is focused, never selected.
  isTopLevelWindow: ->
    @isPersistent() and @_parentThroughIslands() is world

  #: title

  # The window title a (re)mounted content yields -- ONE home for the ctor and
  # _addNoSettle title sites. A framed CITIZEN (a FrameWdgt subclass that IS its
  # kind -- Frame-model plan §5.B) overrides this to its own colloquialName: the
  # kind names the window, not the generic payload inside it.
  _titleForContents: (aWdgt) ->
    titleToBeSet = aWdgt.colloquialName()
    if titleToBeSet == "window"
      titleToBeSet = "window with another " + titleToBeSet
    if titleToBeSet == "internal window"
      titleToBeSet = "window with an " + titleToBeSet
    titleToBeSet

  # The name my title strip carries, as stored (the display case is my title piece's, not the
  # name's). A ROW of a pop-up asks its pop-up for this to prefix the question its prompt opens with
  # ("rectangle\nalpha\nvalue:", CommandPanelWdgt.promptTitleAsking), which is why it is public: the
  # asker is the row, several classes away. The citizens answer their own kind of title.
  titleText: ->
    @_titleForContents @contents

  # HOW MY TITLE SHOWS: the display case my strip's title piece wears (StringWdgt.displayCase) over
  # the words my title stores, which stay as they are for every reader of them -- a pinned menu's
  # window title, a prompt's title built from a menu's, a saved file's name. The ONE place the case
  # is decided: my bar builds every title piece in it, in either style, and I re-assert it whenever
  # I re-title. A title that IS data -- a value (a value's bubble, Widget._informOfValue), or a thing's
  # name as the thing shows it (the one-row menu over what an inspector names, Widget.buildContextMenu)
  # -- shows as it is, in either lifetime, pinned too: data is never re-cased. A pop-up's header that
  # NAMES something in our words shows in capitals ("RECTANGLE", "DESKTOP", "FONTS"); every other title
  # reads as a sentence, its first character a capital: a window's, a pinned or collapsed one's, a
  # card's, a prompt's question and a pop-up's message.
  _titleDisplayCase: ->
    switch @_titleKind()
      when "value" then undefined
      when "name" then (if @isTransientPopUp() then "upper" else "sentence")
      else "sentence"

  # MY TITLE'S TYPE WHILE I AM A POP-UP, {fontRole, ink}: decided by what my title is (_titleKind), as
  # its display case is (_titleDisplayCase). A MESSAGE -- an inform's words, a refusal, a question --
  # is what the pop-up SAYS, so it wears my rows' type (fonts.menuRow, menuRowText) and reads as the
  # pop-up's main text, before the row that answers it; a name or a value heads my rows in the
  # header's small type (fonts.menuHeader, menuHeaderText). The ONE statement of it: my header band's
  # spec takes its font (_transientBarSpec), my look its ink and weight (_frameLook). A pinned pop-up
  # is a window, its title the window strip's.
  _popUpTitleType: ->
    theme = WorldWdgt.theme
    if @_titleKind() is "message"
      {fontRole: theme.fonts.menuRow, ink: theme.menuRowText}
    else
      {fontRole: theme.fonts.menuHeader, ink: theme.menuHeaderText}

  # What my title is, as a menu's opener states it (MenuWdgt.titleKind): "name", "message" or
  # "value". A plain frame states none (a window's title, a prompt's question): undefined, which
  # reads as a sentence.
  _titleKind: ->
    undefined

  # Re-derive the bar title from my CURRENT contents' colloquialName. Intent-named public
  # note (the noteWallpaperChanged idiom) for a contents whose ANSWER to colloquialName
  # changes after the mount captured it — the materialize homes an EMPTY island into me
  # before its content moves in (the load-bearing skin-derivation order), so the island
  # nudges me here once it holds the content its lens name reads through to. Non-settling
  # label core: the nudge arrives inside the add's own settle (same reason as the
  # _addNoSettle title site).
  noteContentsNameMayHaveChanged: ->
    return unless @contents? and @contents != @defaultContents
    @_retitleNoSettle @_titleForContents @contents

  # A title that carries a NAME (a shortcut bringing me up names me by its caption,
  # ShortcutWdgt._bringUpReferencedWidgetNow): my content's kind, then the name after a dash, as
  # stored -- "folder — Examples", shown "Folder — Examples" in my title's display case
  # (visual-design-system §4.9; the inspector titles are stored the same way).
  setTitle: (newTitle) ->
    @_settleLayoutsAfter => @_retitleNoSettle @contents.colloquialName() + " — " + newTitle

  setTitleWithoutPrependedContentName: (newTitle) ->
    @_settleLayoutsAfter => @_retitleNoSettle newTitle

  # THE ONE WAY MY TITLE'S TEXT CHANGES, through the non-settling label core: every title write of
  # mine comes here. The text is an INPUT to my strip's arrange -- FrameBarWdgt._layOutTitleInStrip
  # grades how much of it survives the box it is granted, and a strip whose title gives itself up
  # centres a lone piece -- so new text re-lays my strip. My label is fitted to that box, so its own
  # text change invalidates nothing above it. An untitled pop-up carries no title piece, so there is
  # nothing to re-title. The text is shown in my title's display case (_titleDisplayCase), asserted
  # before the text is set so the label measures the shown form; a change of case alone re-lays my
  # strip too, since it changes what shows.
  _retitleNoSettle: (newTitle) ->
    return unless @label?
    titleBefore = @label.text
    caseBefore = @label.displayCase
    @label._setDisplayCaseNoSettle @_titleDisplayCase()
    @label._setTextNoSettle newTitle
    @bar?._invalidateLayout() unless @label.text is titleBefore and @label.displayCase is caseBefore

  #: shortcuts

  representativeIcon: ->
    if @contents == @defaultContents
      return super
    else
      return @contents.representativeIcon()

  #: lifecycle

  # The close-from-bar POLICY (Frame-model plan §5.E E2): a tracked field replaces
  # the per-instance `closeFromFrameBar = -> …` monkey-patches the sample/info
  # factories used to inject. 'saveOrAsk'
  # (default) runs the per-kind hook below; 'close'/'destroy' are the one-shot
  # sample/info behaviours -- a property, not injected code. 'destroy' destroys the
  # WHOLE window, its subtree with it: a single-widget destroy would leave every
  # child alive, registered and unreachable for the rest of the session.
  closeFromFrameBarPolicy: 'saveOrAsk'

  closeFromFrameBar: ->
    switch @closeFromFrameBarPolicy
      when 'close' then @close()
      when 'destroy' then @fullDestroy()
      else @_closeFromFrameBarWhenSaveOrAsk()

  # The 'saveOrAsk' hook. Base = a plain frame lets its CONTENT decide how to
  # close (ScriptWdgt/ErrorsLogViewer/BinWdgt/generic windows, via
  # Widget.closeFromContainerFrame); the Makers' documents override it with the
  # save-or-destroy close they share (MakerDocumentWdgt), and FolderWindowWdgt
  # with its own variant.
  _closeFromFrameBarWhenSaveOrAsk: ->
    @contents?.closeFromContainerFrame @

  # WOULD MY BAR'S CLOSE ASK, at the hand, whether to save me? The one statement of it: each close that
  # asks (the save prompt's three sites -- MakerDocumentWdgt's and FolderWindowWdgt's
  # _closeFromFrameBarWhenSaveOrAsk, ScriptWdgt.closeFromContainerFrame) asks its own part of it before it
  # prompts, and a program's closeWindow asks it whole, so the two cannot disagree. Only a window with
  # content and the 'saveOrAsk' policy can ask; which of those does is its kind's say.
  # scripting API
  asksToBeSavedAtClose: ->
    @contents? and @closeFromFrameBarPolicy is 'saveOrAsk' and @_asksToBeSavedWhenSaveOrAsk()

  # The kind's say, for a 'saveOrAsk' window with content. Base = a plain frame: its CONTENT says, as it
  # says how the window closes (closeFromContainerFrame) -- a script asks when nothing reaches its window
  # (ScriptWdgt.asksToBeSavedWhenItsWindowCloses), other content asks nothing. The Makers' documents and the
  # folder windows answer for themselves.
  _asksToBeSavedWhenSaveOrAsk: ->
    !!@contents.asksToBeSavedWhenItsWindowCloses?(@)

  # A WINDOW CLOSED AS ITS BAR'S BUTTON CLOSES IT, by a program (closeButtonInBarPressed: my policy, my
  # content's say), except where that close would ASK, at the hand, whether to save me
  # (asksToBeSavedAtClose): there the program has answered already, `saveAs: <name>` saving me under that
  # name as the prompt's OK does (a shortcut of that name on the desktop, me on the shelf:
  # createReferenceAndClose). Not saving me is destroying me, as the prompt's Don't save does: fullDestroy.
  # A window that asks, closed with no name, is a program's mistake (a person is asked there, and the
  # program said nothing), and so is a name where nothing asks: an Error, before anything closes. Answers the
  # shortcut it left on the desktop when it saved me, and nothing when it closed me another way.
  # scripting API
  closeWindow: (opts = {}) ->
    if @asksToBeSavedAtClose()
      unless typeof opts.saveAs is "string"
        throw new Error "closeWindow: this #{@colloquialName()} asks whether to save it as it closes -- say saveAs: a name, or destroy it (fullDestroy)"
      return @createReferenceAndClose world, opts.saveAs
    if opts.saveAs?
      throw new Error "closeWindow: this #{@colloquialName()} asks nothing as it closes, so it is saved under no name"
    @closeButtonInBarPressed()
    return

  #: title bar

  # The title-bar buttons announce their press to their holder (the bar, which
  # forwards here) instead of testing `@parent instanceof FrameWdgt` themselves
  # -- the frame owns what its bar buttons MEAN. closeButtonInBarPressed mirrors
  # the old button branch exactly (a contents-bearing window closes from the
  # bar, an empty one just closes); a non-bar container of a close button has no
  # such method, so that button falls back to Widget.close().
  # (type-test-elimination campaign; A2b routes the asks through FrameBarWdgt.)
  closeButtonInBarPressed: ->
    if @contents? then @closeFromFrameBar() else @close()

  editButtonInBarPressed: ->
    @contents?.editButtonPressedFromFrameBar?()

  collapseButtonInBarPressed: ->
    @contents.collapse()

  uncollapseButtonInBarPressed: ->
    @contents.unCollapse()

  #: layout

  # duringReInflation: true ONLY for the one synchronous re-fit inside _reactToChildUnCollapsed --
  # the content must KEEP its just-restored extent instead of being stretched to a mid-restore
  # window height; every other caller (incl. the preferredExtentForWidth measure) takes the
  # default false. History/rationale: docs/archive/upedge-endgame-plan.md §9-E4.
  contentsRecursivelyCanSetHeightFreely: (duringReInflation = false) ->
    # instead of `!(@contents instanceof FrameWdgt)` (type-test-elimination campaign)
    if !@contents.isFrame?()
      # FIT_BOX_TO_TEXT content drives its OWN height from its wrapped text, so the
      # window must FOLLOW that height (shrinking when a widen re-wraps to fewer
      # lines), not stretch the content to fill a freely-dragged height. A
      # SimpleTextWdgt already forces this via its content spec's canSetHeightFreely
      # = false in its ctor; keying off the mode generalizes it to any contained
      # TextWdgt (a non-text content has no fittingSpec, so this is a no-op for it).
      if @contents.fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT then return false
      return (@contents.contentStackSpec().canSetHeightFreely and !@contents.isInCollapsedSubtree()) and !duringReInflation
    return @contents.contentsRecursivelyCanSetHeightFreely()

  recursivelyAttachedAsFreeFloating: ->
    if @isFreeFloating()
      return true

    if @parent?
      # instead of `@parent instanceof FrameWdgt` (type-test-elimination campaign)
      if @parent.isFrame?()
        return @parent.recursivelyAttachedAsFreeFloating()

    return false


  #: drag and drop

  # A FRAME is the DELIBERATE-EMBED payload class (drag-embed spec §4): dropping one into a container
  # must be armed by a dwell (spec §6), so a frame is never nested by accident during the constant
  # move-a-window gesture. (Overrides Widget's plain default.)
  #   ONE rule for every frame, whatever it was born as (program ruling C8): taking hold of a menu
  # already makes it furniture, so carrying it onwards is the same move-it-around gesture a window's
  # drag is, and it passes over containers on the way exactly as often.
  requiresDeliberateEmbedding: ->
    true

  # A frame does NOT impose its ratio on dropped children (was the
  # `!(whereIn instanceof FrameWdgt)` exclusion in the ratio-keeping hooks /
  # Example3DPlotWdgt) -- but it DOES release the constraint when a child is
  # grabbed back out, exactly as a stack does. RatioLockedWdgt queries the
  # holder via ?(), so an absent release method would silently stop releasing.
  # (type-test-elimination campaign; the release was inherited from the stack
  # until the A2a de-inherit made it explicit.)
  imposesRatioConstraintOnDroppedChildren: ->
    false

  releasesRatioConstraintOnGrabbedChildren: ->
    true

  #: title

  # Re-title the (content-less) window through the NON-settling label core (hence the NoSettle
  # name): reached either during construction (orphan -> deferred) or from _resetToDefaultContents
  # once my contents has left me, inside the settle of the verb that took it, which flushes it -- a
  # self-settling setText would open a nested settle mid-pass. (The label is fitted to its box, so
  # the swap moves no geometry of its own; _retitleNoSettle re-lays the strip, whose arrange grades
  # the title.)
  _setEmptyWindowLabelNoSettle: ->
    # a strip too narrow for text carries no title piece, so there is nothing to title
    if @isInternal()
      @_retitleNoSettle "empty internal window"
    else
      @_retitleNoSettle "empty window"

  #: testing

  # Polymorphic replacement for `instanceof FrameWdgt`: lets Widget / the smart-placer
  # ask "are you a window?" without naming this subclass. Defined ONLY here -- there is NO
  # Widget base default (Widget is the God class under decomposition), so every call site
  # dispatches via `?()` and a non-window answers undefined (falsy). (type-test-elimination campaign)
  isFrame: -> true

  # Role query, the frame-side twin of ViewportWdgt.isMyContentsPanel: is aWdgt my WHOLE CONTENT
  # (@contents, the payload my chrome wraps -- never my strip, my grip or a docked band)? A panel or
  # viewport asks it of its parent as it paints (PanelWdgt / ViewportWdgt / VerticalStackPanelWdgt
  # ._surfaceStroke): along my content my border and my strip's rule are the line, so the content
  # wears the window content's border role -- derived from where it stands at every paint, so it
  # follows every re-parenting and is never stored. Only a frame answers (?.()-dispatched).
  isMyContents: (aWdgt) ->
    aWdgt is @contents

  #: printing

  colloquialName: ->
    if @isInternal()
      return "internal window"
    else
      return "window"

  # What tells me from another window on a row that names me (Widget.distinguishedRowName): my
  # title as my strip SHOWS it ('Window "Docs Maker"'). Nothing when I show no title, or when my
  # name already says it — a menu's and a prompt's name quote their title, a Maker's name is its
  # title — where it would tell nothing more.
  _rowNameDistinction: ->
    return undefined unless @label?
    title = @label.transformTextOneToOne @label.text
    return undefined if @colloquialName().toLowerCase().includes title.toLowerCase()
    title

  #: layout

  # The re-fit chokepoint (the `_reLayoutChildren?` size-tracking marker keys off this
  # definition): re-fit chrome + content via the frame's own arrange below.
  _reLayoutChildren: ->
    @_positionAndResizeChildren()

  # Stack-pattern deferred re-fit (A2a: was inherited from the stack): super applies my
  # own bounds first (bounds-first rule), then the arrange, then re-place the
  # corner-internal overlays at the FINAL frame -- the arrange may have re-committed my
  # own height after super's corner tail already placed them (idempotent when not).
  _reLayout: (newBoundsForThisLayout) ->
    @_noteAWidthAskedOfMyBar()
    super
    @_reLayoutChildren()
    @_reLayoutCornerInternalChildren()

  # Pinned false, NOT derived: defining _reLayout above would flip the derived answer
  # and mis-route the two read sites (_setWidthSizeHeightAccordingly's invalidate +
  # subWidgetsMergedFullBounds) -- the same pin the stack carries.
  implementsDeferredLayout: ->
    false

  # The width this frame offers its content -- consumed by the content's spec
  # (FrameContentLayoutSpec / VerticalStackLayoutSpec call
  # `@stack.availableWidthForContents()`, and for frame content that "@stack" IS
  # this frame). (A2a: was inherited from the stack.) Routed through
  # _chromeWidth so a band docked on either flank -- and a strip running down my
  # own side -- narrows the content everywhere the specs read it.
  availableWidthForContents: ->
    @width() - @_chromeWidth()

  # A window fits its OWN width to its content -- but ONLY in the FIRST-PLACEMENT branch of its
  # arrange (the steady-state branch re-fits height alone, exactly like a stack), and -- post
  # §9.7-Q (rule B2+D, owner-decided 2026-07-17) -- ONLY when the window is itself attached
  # FREE-FLOATING: a CONTAINER-OWNED window never self-resizes its width (its container owns it,
  # see the first-placement branch's own-layoutSpec gate in _positionAndResizeChildren). So this
  # capability -- "re-laying me synchronously while my container is mid-arrange may re-negotiate
  # my width, diverging from my normal independent settle" (the historical failure: an outer
  # window's early settle collapsed an inner window to its content's aspect width) -- DERIVES
  # from BOTH one-shot states: TRUE only while the content spec is uncaptured (first placement
  # pending, U2-B) AND my own attachment is free-floating (the only case whose first placement
  # touches my width). A captured window is height-only under re-lay; so is a container-owned
  # window even pre-capture -- both safe to early-settle single-pass in
  # FrameWdgt._positionAndResizeChildren. Narrowing the pre-capture term to own-FF is what
  # retires the LAST nested-window settle re-visits: a first-placement inner window now settles
  # inside its outer's arrange instead of on its own later turn + an up-edge re-visit of the
  # outer (up-edge endgame V1-b, docs/archive/upedge-endgame-plan.md §9). Absent (undefined via ?()) on
  # a stack, whose synchronous re-lay keeps its container-assigned width.
  _reLayoutMayResizeOwnWidth: ->
    @isFreeFloating() and !@contents?.contentStackSpec()?.desiredWidth?

  #: structure

  # _addNoSettle -- the non-settling core of add(): Widget.add, the one public settle wrapper,
  # reaches it by late binding. Folds in the frame's content bookkeeping (title, @contents
  # swap, spec init + first-placement re-arm) so the build/teardown chain
  # (_buildAndConnectChildrenNoSettle) adds chrome + content WITHOUT flushing layouts: super
  # reaches Widget._addNoSettle directly (A2a de-inherit), all non-settling. Adding @contents
  # through THIS core (vs the bare base _addNoSettle) is exactly what keeps the content wired by
  # the deferred re-fit.
  # opts.notContent -- add as CHROME, not as my content: skip the title/@contents bookkeeping below.
  # The frame is the only receiver in the add family that acts on it.
  _addNoSettle: (aWdgt, opts = {}) ->
    # opts.dockSide -- the incoming widget takes one of my EDGE SLOTS, not my content slot: the
    # hand's drop-to-dock names the side the release resolved to, and the dock core arms the edge
    # spec that places it. One structural entry, one option, so a docked arrival is the same add
    # every other arrival is.
    return @_dockFrameNoSettle aWdgt, opts.dockSide if opts.dockSide?
    notContent = opts.notContent
    # the polymorphic strip-spacing hook (a base no-op; some widget types override
    # it) runs on every add, mirroring the stack's add core.
    aWdgt._resizeToWithoutSpacing()
    # caret + handle are the layout decorations (was their two instanceof) (type-test-elimination campaign)
    unless notContent or aWdgt.isLayoutInert?()
      # re-title through the NON-settling label core: _addNoSettle already runs inside the
      # add's settle, so the title change rides that flush instead of opening a nested one.
      # An untitled pop-up carries no title piece, so there is nothing to re-title.
      @_retitleNoSettle @_titleForContents aWdgt
      # (§9.7-Q, owner-decided 2026-07-17) a chrome rebuild (_buildAndConnectChildrenNoSettle,
      # reached from _reactToChildDropped / _resetToDefaultContents) re-adds the widget that
      # is ALREADY my content. That is bookkeeping, not a re-mount: the placement it would
      # re-negotiate was just negotiated in the same flush, so re-arming for it only produced
      # a duplicate first-placement pass (one settle re-visit per drop, probe-verified).
      isSameContentRemount = aWdgt == @contents
      # detach the OLD occupant -- but only if it is actually MY child:
      # TreeNode.removeChild clears node.parent unconditionally, so in the ctor
      # case (@contents pre-assigned to the incoming widget) removing a widget
      # that still belongs to ANOTHER parent would clobber that parentage --
      # Widget._addNoSettle below would then see no previousParent, so the real
      # old parent would neither be notified (_reactToChildRemoved, its re-fit)
      # nor have its children list cleaned by __add. It matters wherever a ctor
      # is handed a widget that still has a home.
      @removeChild @contents if @contents.parent == @
      # real contents replace my placeholder, which exists only while it is shown: destroyed here,
      # never kept (a drop has already taken it off my tree, _beforeChildDropped)
      if @defaultContents? and !isSameContentRemount
        @defaultContents._fullDestroyNoSettle()
        @defaultContents = undefined
      @contents = aWdgt
      # Deferred-layout (capstone probe): the window-content re-fit now DEFERS to the settle cycle
      # (super -> _addNoSettle invalidates the window; the inherited _reLayout runs @_reLayoutChildren on
      # the recalculateLayouts pass). The old synchronous pre-fit (@_reLayoutChildren here) is removed.
      # Init the content's FrameContentLayoutSpec up-front -- the pre-fit used to do this implicitly
      # via _positionAndResizeChildren, so without it the deferred re-fit would deref an uninitialised spec.
      aWdgt.initialiseDefaultFrameContentLayoutSpec() unless aWdgt._contentStackSpec?.isFrameContentSpec?()
      # a kept spec may come from a STACK life (attachedAsFrameContent flipped false by the
      # stack's adoption) — this mount makes it frame content again
      aWdgt._contentStackSpec.attachedAsFrameContent = true
      # (U2) re-arm the first-placement ONE-SHOT for this mount: content (re)mounted into a
      # window re-negotiates its placement. The old model re-ran the capture via
      # the contentNeverSetInPlaceYet flag; the CAPTURE is now itself the latch, so un-latch it
      # (a fresh spec is already unlatched; this covers content carrying a spec from a prior
      # life) -- but NOT for a same-widget chrome-rebuild re-add (§9.7-Q above): the standing
      # capture is exactly the placement this mount already has.
      aWdgt._contentStackSpec.desiredWidth = undefined unless isSameContentRemount
      super aWdgt, Object.assign {}, opts, layoutSpec: aWdgt._contentStackSpec
      # the windows standing in my new payload now stand in me, and my mode is my payload's
      @_noteMyModeToWindowsInMe() unless isSameContentRemount
    else
      super aWdgt, opts
    @resizer?._moveInFrontOfSiblings()

  #: notifications

  # (A2a, was inherited from the stack) membership-change re-fit -- same
  # absorb-or-refit contract as the inline in _reactToChildDropped below.
  #   A departing BAND frees its slot here, leaving its side's list (the bands inward of it close
  # up): the grab that lifts a docked frame out re-homes it and notifies me, and a list still
  # holding a child that lives somewhere else would reserve a band for it forever. Any other child
  # leaving has no slot to free.
  #   And its payload is told it LEFT me (noteUndockedFrom, a capability: a payload with nothing to
  # do about it answers nothing), once its slot is free, so what it reads of me no longer counts it.
  # Only a departure by re-homing is one: this hook is also a destroy's notification (the dying child
  # is already marked destroyed), and a destroy is no departure. (A re-side by the band's "Dock" row
  # never reaches this hook: the band stays my child. One by its strip does, twice: the grab lifts it
  # out, and the drop docks it again.)
  #   MY CONTENT LEAVING ME is heard here too, and here alone: this is the one seat for every way out.
  # Whatever takes it away -- the hand (a "Pick up", a drag of a tilted content), another parent
  # ("Attach"), the bin (a nested window's "Close") or its own destroy -- re-homes it through
  # _addNoSettle or ends it through _destroyNoSettle, and each tells me once it is gone. So I show my
  # default content again after the fact, once per departure, inside the settle of the verb that took
  # it (a "Pick up" of my content while I stand in a rotated or scaled figure, my own island or one of a
  # container I stand in, extracts it into an island of its own inside the pick-up's settle,
  # Widget._resolvePickUpFigure), where what my rebuild constructs defers its own
  # settle to that one -- a Maker's fresh payload among it. A hook run before the verb would answer an
  # intent, and an intent can come to nothing: a busy hand takes nothing.
  #   Only a content that LEFT me: one re-added to me, or moved into a widget of mine (a band of my
  # own), is still mine, and is not replaced.
  #   Docked in a host's slot, I am a band, and a band keeps its thickness when its payload leaves,
  # as every window keeps its size: my edge spec keeps what the departing payload was granted, which
  # my placeholder, declaring no thickness of its own, is then granted; and it stops recording me as
  # a band my host's content brought, since what I hold next is not what it brought
  # (EdgeDockLayoutSpec.notePayloadLeft).
  #   Not while I am being emptied, nor once I am destroyed (isBeingEmptied): the rebuild would re-title
  # a bar the destroy-until-empty iteration has already destroyed and detached, and mount content
  # that iteration can never reach -- alive, unowned, and pinned forever by the instances registry.
  _reactToChildRemoved: (child) ->
    wasDocked = @_isMyDockedFrame child
    @_freeDockSlotOf child if wasDocked
    child.contents?.noteUndockedFrom? @ if wasDocked and !child.destroyed
    if child is @contents and !@isAncestorOf(child) and !@isBeingEmptied()
      @_myEdgeDockSpec()?.notePayloadLeft child
      @_resetToDefaultContents()
    return if @parent?._reLayOutAfterContainedPanelChange?()
    @_reFitContainer()

  #: docking

  # Forget a band, wherever it went (dragged out, destroyed, re-docked elsewhere): it leaves the list
  # of the side that held it, and the others keep their order.
  _freeDockSlotOf: (child) ->
    return unless @dockedFrames?
    for side in FrameWdgt.DOCK_SIDES
      @dockedFrames[side] = (each for each in @dockedFrames[side] when each isnt child)
    return

  #: visibility

  _beforeChildCollapsed: (child) ->
    if child == @contents
      @contentsExtentWhenCollapsed = @contents.extent()
      @extentWhenCollapsed = @extent()

      # tear down the edit button through the bar's non-settling core: this hook fires inside
      # collapse's settle, so the public self-settling destroy() would throw under the
      # single-mutation tier. The enclosing collapse settle covers the re-layout.
      @bar._destroyEditButtonNoSettle()
      @editButton = undefined

  _beforeChildUnCollapsed: (child) ->
    if child == @contents
      # the last step of a drag on my bar's grip may still be pending, in this same cycle. Its width
      # is my bar's to keep, and the wish itself, for the bar I am about to stop being, goes.
      @_noteAWidthAskedOfMyBar()
      @desiredExtent = undefined

    @_createAndAddEditButton()

  # Whoever sizes me while I am collapsed (my grip, a halo's handle, a setter: they all come down to
  # @desiredExtent, so this one funnel covers them) is sizing my bar. A width is my bar's to keep
  # (barsOwnWidth), and what I come back at is untouched. Height is not theirs to ask: my bar is as tall
  # as its strip. Only a wish counts, so a width a host grants a docked sliver is no width of my bar's.
  _noteAWidthAskedOfMyBar: ->
    return unless @desiredExtent? and @contents?.collapsed
    @barsOwnWidth = @desiredExtent.x
    @desiredExtent = new Point @desiredExtent.x, @height()

  #: handles

  # Do I offer a resize grip right now? Not while a host places me, seen through the transform islands
  # I am the sole content of (_enclosingIslandFigure): tilted or scaled, I float free inside my island,
  # but the island wears the attachment I wear upright, so a window that is a window's content is sized
  # by that window either way and answers as it does upright (my resizer asks my own attachment too,
  # HandleWdgt.wouldShow, which inside an island is always free; an island re-homed with me inside
  # re-asks, TransformFrameWdgt._reactToBeingAdded). Not while I stand in a window in view mode: its
  # arrangement is not there to be changed, whatever mode I am in myself. Expanded, otherwise, always.
  # Collapsed I AM my bar, so my grip offers the bar's width, and only while the bar has room for it
  # beside its pieces: they outrank it (owner ruling, docs/archive/collapsed-bar-grip.md), so a narrower
  # bar shows them and no grip, which also leaves nothing covered that a tap on the strip must reach
  # (ruling C17). My resizer's own visibility asks this, and so does my grip strip (_gripStripSide). A
  # pure read: my arrange re-asks it as a collapsed width lands.
  offersAResizeHandle: ->
    return false unless @_enclosingIslandFigure().isFreeFloating()
    return false if @_standsInAWindowInViewMode()
    return true unless @contents?.collapsed
    @width() >= @shortestBarKeepingMyGrip()

  # The narrowest my bar can be and still have room for my grip. My grip's drag stops here, so it
  # never takes itself away from under the pointer holding it.
  shortestBarKeepingMyGrip: ->
    @bar.shortestStripLeaving @resizer.reachFromMyFramesCorner()

  # THE SMALLEST EXTENT MY CONTROLS STAY USABLE AT (owner rulings: a person's grip drag stops where my
  # title strip's close, collapse and edit toggle stay whole, and where my docked bars' overflow chevron
  # stays usable; never a minimum, since code can still force me to any extent). My grip's drag stops
  # here (FrameGripWdgt.extentMyDragAsksOfMyTarget). It floors me:
  #   - for my STRIP, when it carries a title (a strip with none -- a toolbar window's, along my short
  #     side -- is not floored): along it, every piece of its roster
  #     (FrameBarWdgt.shortestStripKeepingEveryPiece); across it, my chrome, so the strip and my grip
  #     never overlap;
  #   - for my BANDS: every band that counts, on every side (_bandsAt: engaged, my body there), by the
  #     floor it asks (_floorKeepingBandUsable), along its run and across it.
  # My content is EMPTY at my chrome plus what it keeps as a margin of its own (a document's,
  # ViewportWdgt.planeMargin, its left side planeLeftMargin), at both ends: a pane with a margin shows
  # nothing in it, so that room is no content a drag may take away.
  # Undefined when neither asks for anything (an untitled strip, no band that asks), so such a window
  # is not floored at all. Pure: theme dials, my roster and my bands' own measures, the terms my
  # arrange lays the strip and the bands out by.
  smallestExtentKeepingMyControlsUsable: ->
    margin = @contents?.planeMargin ? 0
    emptyHeight = @_chromeHeight() + 2 * margin
    emptyWidth = @_chromeWidth() + margin + (@contents?.planeLeftMargin ? margin)
    floor = (new Point @bar.shortestStripKeepingEveryPiece(), emptyHeight) if @_barSpec().showsText
    for side in FrameWdgt.DOCK_SIDES
      for band in @_bandsAt side
        bandFloor = @_floorKeepingBandUsable band, side, emptyWidth, emptyHeight
        continue unless bandFloor?
        floor = if floor? then floor.max bandFloor else bandFloor
    floor

  # THE FLOOR ONE BAND OF MINE ASKS of my extent, docked at `side`, with my content empty at
  # `emptyWidth` by `emptyHeight`: undefined when it asks none (it is collapsed, or its payload
  # answers no shortestDockedRun), else a Point that floors me on BOTH axes:
  #   - along its run, so the band's chevron stands whole: the band's inset at both ends, the band's
  #     own chrome along the run, and that run, plus what else my body spends along it -- for a top
  #     or bottom band my body's edges and margins, for a left or right one my whole chrome height (a
  #     column runs between my top and bottom slots);
  #   - across it: my chrome there, the extent at which my content is empty and every band of mine
  #     still inside me (on a window whose strip carries a title, the strip's own cross term asks as
  #     much).
  # Pure, like the floor it is maxed into (smallestExtentKeepingMyControlsUsable).
  _floorKeepingBandUsable: (band, side, emptyWidth, emptyHeight) ->
    return undefined if band.contents?.collapsed
    run = band.contents?.shortestDockedRun?()
    return undefined unless run?
    if side is "top" or side is "bottom"
      along = @_bodyEdgeLeft() + @_bodyEdgeRight() + 2 * (@_bodyMargin() + @_dockedBandInset()) + band._chromeWidth() + run
      new Point along, emptyHeight
    else
      along = @_chromeHeight() + 2 * @_dockedBandInset() + band._chromeHeight() + run
      new Point emptyWidth, along

  # Is the nearest window around me in view mode? The climb ends at the first frame it meets
  # (enclosingFrame), and a window nested in a nested window answers to the one holding it, not to
  # the outermost. A root that is no frame (the desktop, a parked subtree) has no mode to ask.
  _standsInAWindowInViewMode: ->
    host = @parent?.enclosingFrame()
    return false unless host?.isFrame?()
    !host.isInEditMode()

  # PUBLIC notification from my grip: it came or went (FrameGripWdgt.updateVisibility), so my grip strip
  # did, and my body takes up or gives back that room. A payload that sizes freely takes the room and
  # I keep my height. A payload that dictates its height keeps it, so MY height changes by a strip
  # along my bottom -- one down my right (beside a bar down my left, _gripStripSide) takes my width,
  # which a payload's height says nothing about -- and it changes HERE rather than at my arrange: a host adopting me mid-arrange reads my applied
  # height straight after handing me its spec (Widget._setWidthSizeHeightAccordingly), and my first
  # placement in a window reads it too. Left to my arrange, my host would size itself by the strip
  # I just lost and be re-visited by the up-edge when I shed it. Collapsed there is no strip to account
  # for and nothing to re-lay: my extent is my bar's, the grip takes none of its room, and it is placed
  # at every arrange whether it shows or not. My own arrange is what asks it then (_positionAndResizeChildren),
  # so scheduling another would be a re-visit. The phase valve, because this arrives both from outside
  # a flush (a parent's mode flip) and from inside one (that adoption).
  noteMyGripCameOrWent: ->
    @_changed()
    return if @contents?.collapsed
    if @_barSpec().axis is "horizontal" and @contents?.contentStackSpec()? and !@contentsRecursivelyCanSetHeightFreely()
      strip = WorldWdgt.theme.frameGripStripThickness
      @_applyExtentBase new Point @width(), @height() + (if @resizer.isVisible then strip else -strip)
    @_scheduleRelayoutRespectingPhase()

  # My mode just changed, or was re-asserted, so each window standing directly in me re-asks whether
  # it offers a grip (_standsInAWindowInViewMode). The walk stops at those windows: the ones nested in
  # them answer to them. Idempotent, like the protocol that drives it: a grip that neither comes nor
  # goes does nothing.
  _noteMyModeToWindowsInMe: ->
    visit = (widget) ->
      for child in widget.children
        if child.isFrame?() then child.resizer?.updateVisibility() else visit child
      return
    visit @contents if @contents?

  #: notifications

  _reactToChildCollapsed: (child) ->
    if child == @contents
      # my bar's collapse switch shows the state, whatever collapsed my content
      @bar._showMyFramesCollapseNoSettle()
      # a collapsed window is JUST its titlebar, so its bands are gone with its body
      # (_bandsAt already reads them out of the layout; the pixels follow here)
      @_reflectDockVisibilityNoSettle()
      # (my grip re-asks in the arrange below: _positionAndResizeChildren). A host that owns my placement
      # owns my bar's width too.
      if @barsOwnWidth? and @isFreeFloating()
        @_applyWidth @barsOwnWidth
      # layout-apply-sanctioned: collapse re-fit (must stay synchronous, residuals-audit fam 4)
      @_reLayoutChildren()
      @_invalidateLayout()   # (property sub-seam deletion) uniform climb replaces the property re-fit seam
      @parent.parent._invalidateLayout() if @_amIDirectlyInsideNonTextWrappingViewport()   # (proper-layouts) reach the viewport grandparent; the window's bare climb is dropped at the non-tracking @contents PanelWdgt

  _reactToChildUnCollapsed: (child) ->
    if child == @contents
      # my bar's collapse switch shows the state, whatever expanded my content
      @bar._showMyFramesCollapseNoSettle()
      # my body is back, so the bands engaged in it are back with it -- and the grip that sizes it
      @_reflectDockVisibilityNoSettle()
      @resizer?.updateVisibility()
      @_applyExtent @extentWhenCollapsed
      @contents._applyExtent @contentsExtentWhenCollapsed
      # layout-apply-sanctioned: uncollapse re-fit (must stay synchronous, residuals-audit fam 4).
      # duringReInflation=true -- the content keeps its just-restored extent; see
      # contentsRecursivelyCanSetHeightFreely. (Direct arrange call: _reLayoutChildren is exactly
      # this dispatch, and only THIS caller carries the mode.)
      @_positionAndResizeChildren true
      # RE-RECORD (the F6 family, auto-bookkeeping arc): uncollapse just restored my extent,
      # so my extent fractions are stale -- a geometry-change re-record, which the fill-only
      # seed (placement-time, fresh widgets only) deliberately does not cover.
      @_rememberFractionalSituationInHoldingPanel()
      @_invalidateLayout()   # (property sub-seam deletion) uniform climb replaces the property re-fit seam
      @parent.parent._invalidateLayout() if @_amIDirectlyInsideNonTextWrappingViewport()   # (proper-layouts) reach the viewport grandparent; the window's bare climb is dropped at the non-tracking @contents PanelWdgt

  #: docking

  # ===== the slots' occupants =====

  # THE DOCK OFFER. WHICH edge band, if any, is at this point of my body — 'top' | 'bottom' |
  # 'left' | 'right', or undefined for a point that belongs to my content. My bands are the strips
  # `dockBandDepth` deep along the four edges of the region my content otherwise fills; releasing a
  # dragged FRAME in one docks it there instead of dropping it into that content, which is the whole
  # of what a band is (program ruling C12 — no type test on WHAT docks, only on where it lands).
  #   PUBLIC because the asker is the hand: its drop resolution consults every frame on the climb
  # from the pointer, handing each the point IN THAT FRAME'S OWN PLANE. Mid-gesture UI offers no
  # bands (a menu is not furniture to dock into), and neither does a collapsed frame — it has no
  # body to give away.
  #   Nor does a frame in VIEW mode, or one standing in view-mode content: while a window views, the
  # gestures that compose it refuse (_myModeEngagesMyDocks) -- this offer, a drag on a band's strip
  # (it moves the window, wantsDetachOfChild), a band's "Dock" and "Float" rows and their verbs --
  # and a tool band landing there would land hidden; and content in view mode takes nothing (the
  # drop funnel's rule, Widget.wantsDropOfChild, for the one arrival that does not pass that funnel).
  # The hand's climb then goes on as over any point of my body, and finds my content reluctant: the
  # neutral outline and the view-only badge, and a release that leaves the frame on the desktop. So a
  # toolbar, born locked, offers no band either, in a slot or floating.
  dockSideAt: (aPointInMyPlane) ->
    return undefined if @isTransientPopUp()
    return undefined if @contents?.collapsed
    return undefined if !@_myModeEngagesMyDocks() or @sitsInViewModeContent()
    body = @_dockBandsBox()
    return undefined unless body.containsPoint aPointInMyPlane
    depth = WorldWdgt.preferencesAndSettings.dockBandDepth
    # the NEAREST edge wins, so the corners belong to the band whose edge they are closest to and
    # every point of the body has exactly one answer
    distances =
      top: aPointInMyPlane.y - body.top()
      bottom: body.bottom() - aPointInMyPlane.y
      left: aPointInMyPlane.x - body.left()
      right: body.right() - aPointInMyPlane.x
    nearestSide = undefined
    for side in FrameWdgt.DOCK_SIDES
      continue if distances[side] > depth
      nearestSide = side if !nearestSide? or distances[side] < distances[nearestSide]
    nearestSide

  # The region my bands divide up: everything inside me that is not one of my own strips (my title
  # strip, my grip strip). Pure geometry the hand's hit resolution and the band highlight both read,
  # so the offer and the picture of it cannot disagree.
  _dockBandsBox: ->
    new Rectangle (new Point @left() + @_titlebarWidth(), @top() + @_titlebarHeight()),
      new Point @right() - (@_gripStripThicknessAt "right"), @bottom() - (@_gripStripThicknessAt "bottom")

  # The strip of the offer at `side`, in my own plane: the points a release docks at that side
  # from, the corners aside (those go to the nearer edge, as dockSideAt answers). Same box, same
  # depth, as the answer above. It is where to AIM, never the picture of the dock: the hand
  # washes the band the release would make (bandBoxIfDocked).
  dockBandBoxAt: (side) ->
    body = @_dockBandsBox()
    depth = WorldWdgt.preferencesAndSettings.dockBandDepth
    switch side
      when 'top' then new Rectangle body.origin, new Point body.right(), Math.min(body.top() + depth, body.bottom())
      when 'bottom' then new Rectangle (new Point body.left(), Math.max(body.bottom() - depth, body.top())), body.corner
      when 'right' then new Rectangle (new Point Math.max(body.right() - depth, body.left()), body.top()), body.corner
      else new Rectangle body.origin, new Point Math.min(body.left() + depth, body.right()), body.bottom()

  # WHERE A SIDE'S BANDS STAND, TOGETHER, in my body, in my own plane: the box `bandThickness`
  # thick at `side` that they take as one (for a lone band, that band's own box), my top slots
  # taking `topDockThickness` of my body and my content `stackHeight` tall. Past my body's inner
  # edges (my border or my bar) and my body margin, the box stands my band inset (_dockedBandInset:
  # what the theme's band inset adds past that margin) further in on its three OUTER sides, its
  # fourth side facing the content across my body margin -- TOP/BOTTOM: a box across my whole body
  # less the inset at each end, the content starting a body margin below it (top) or ending a body
  # margin above it (bottom: the box's top lands a body margin below the content, and its bottom
  # stands the band inset above where the content region's bottom sits, my bottom edge and body
  # margin, and the grip strip above them when I keep one -- _chromeHeight carries the matching
  # reservation); LEFT/RIGHT: a column on that flank spanning the content's vertical span less the
  # inset at each end, so a column and a top or bottom band stand as far apart where they meet as a
  # band stands in from my body's edges.
  #   PURE. Each band's own place is cut out of this box by _bandBoxesAt, the one home of where a
  # band stands.
  _bandBoundsAt: (side, bandThickness, topDockThickness, stackHeight) ->
    bodyMargin = @_bodyMargin()
    bandInset = @_dockedBandInset()
    bodyLeft = @left() + @_bodyEdgeLeft() + bodyMargin
    bodyTop = @top() + @_bodyEdgeTop() + bodyMargin
    bodyWidth = @width() - @_bodyEdgeLeft() - @_bodyEdgeRight() - 2 * bodyMargin
    bandRun = Math.max 0, bodyWidth - 2 * bandInset
    columnTop = bodyTop + topDockThickness + bandInset
    columnRun = Math.max 0, stackHeight - 2 * bandInset
    switch side
      when 'top'
        (new Rectangle new Point bodyLeft + bandInset, bodyTop + bandInset).setBoundsWidthAndHeight bandRun, bandThickness
      when 'bottom'
        (new Rectangle new Point bodyLeft + bandInset, bodyTop + topDockThickness + stackHeight + bodyMargin).setBoundsWidthAndHeight bandRun, bandThickness
      when 'right'
        (new Rectangle new Point @right() - @_bodyEdgeRight() - bodyMargin - bandInset - bandThickness, columnTop).setBoundsWidthAndHeight bandThickness, columnRun
      else # 'left'
        (new Rectangle new Point bodyLeft + bandInset, columnTop).setBoundsWidthAndHeight bandThickness, columnRun

  # WHERE EACH BAND OF ONE SIDE STANDS, outermost first, given each one's thickness (`thicknesses`,
  # in the same order), my top slots taking `topDockThickness` of my body and my content
  # `stackHeight` tall. The side's bands measure together as one band would -- the side's total
  # (_sideThicknessFor, the very sum my measure reads), less the band inset and the body margin
  # _bandBoundsAt itself adds around the whole -- and stand side by side inside that box from its
  # OUTER edge inward, each a slot (_slotThicknessFor) past the one before, so two bands of a side
  # stand as far apart (my body margin and my band inset) as bands of different sides do where they
  # meet. A lone band's box is the whole box.
  #   PURE, and the one home of where a band stands: my arrange places the bands I hold by it, with
  # the content height its pass derived, and the picture of a dock not yet made asks it the terms
  # that dock would give (bandBoxIfDocked), so the two cannot disagree.
  _bandBoxesAt: (side, thicknesses, topDockThickness, stackHeight) ->
    return [] if thicknesses.length is 0
    together = (@_sideThicknessFor thicknesses) - (@_dockedBandInset() + @_bodyMargin())
    whole = @_bandBoundsAt side, together, topDockThickness, stackHeight
    offset = 0
    for thickness in thicknesses
      box = switch side
        when 'top' then (new Rectangle new Point whole.left(), whole.top() + offset).setBoundsWidthAndHeight whole.width(), thickness
        when 'bottom' then (new Rectangle new Point whole.left(), whole.bottom() - offset - thickness).setBoundsWidthAndHeight whole.width(), thickness
        when 'right' then (new Rectangle new Point whole.right() - offset - thickness, whole.top()).setBoundsWidthAndHeight thickness, whole.height()
        else (new Rectangle new Point whole.left() + offset, whole.top()).setBoundsWidthAndHeight thickness, whole.height()
      offset += @_slotThicknessFor thickness
      box

  # THE BAND `aFrame` WOULD BE, docked at `side`: its box in my own plane, as my arrange would
  # place it once the dock is made -- what the hand washes while a frame hovers over the offer,
  # so the preview is the place and the size of what the release makes. Derived, with nothing
  # docked and nothing written, from the terms the dock itself would produce: the spec it would
  # hand the frame (_edgeDockSpecFor), the thickness the frame measures under it
  # (_bandThicknessUnder), the slot that band ADDS at `side` (_slotThicknessFor, the term each slot
  # of a side's total is) -- the frame would stand nearest my content on its side, inward of every
  # band the side holds, which all stay -- my content's height with my chrome so changed
  # (_steadyContentHeight, the measure's own rule), and the placement my arrange uses (_bandBoxesAt,
  # the frame's box being the side's last); then the frame says what it takes of the box I would
  # grant it (_bandBoxTakenOf). PUBLIC: the hand asks it of the host an offer names.
  bandBoxIfDocked: (aFrame, side) ->
    dockSpec = @_edgeDockSpecFor aFrame, side
    bandThickness = aFrame._bandThicknessUnder dockSpec
    slotThickness = @_slotThicknessFor bandThickness
    topDockThickness = @_topDockThickness() + (if side is "top" then slotThickness else 0)
    chromeHeight = @_chromeHeight()
    chromeWidth = @_chromeWidth()
    if side is "top" or side is "bottom"
      chromeHeight += slotThickness
    else
      chromeWidth += slotThickness
    boxes = @_bandBoxesAt side, ((@_bandThicknessesAt side).concat [bandThickness]), topDockThickness, (@_steadyContentHeight @width(), chromeWidth, chromeHeight)
    aFrame._bandBoxTakenOf boxes[boxes.length - 1], dockSpec

  # WHAT I TAKE OF THE BOX A HOST GRANTS ME as a band under `dockSpec`: all of it, but for my height
  # in a side column when my payload keeps a height of its own (a text, which does not set its
  # height freely). There my strip runs across my top, so my arrange makes me my payload's height
  # plus my chrome, from the granted top (newHeight, in _positionAndResizeChildren), and the column
  # below me stays the host's. My chrome there is my strip past my border inset, and my chrome that
  # is no strip's. Everywhere else a band is exactly the box its host reserved: a strip down my
  # side takes my height as given, a payload that sets its height freely fills what it is given,
  # and collapsed I am my bar, which runs along the slot. Pure, like the thickness above, and for
  # the same asker: the picture of a dock before it is made.
  _bandBoxTakenOf: (grantedBox, dockSpec) ->
    return grantedBox if dockSpec.runAxis() is "horizontal" or @contents.collapsed or @contentsRecursivelyCanSetHeightFreely()
    myHeight = @contents.height() + @_barSpec().thickness - @_borderInset() + @_chromeBesidesStripsAcross "vertical"
    grantedBox.setBoundsWidthAndHeight grantedBox.width(), myHeight

  # Am I holding this widget in one of my slots, as one of the bands a side's list holds? (asked by
  # the content hooks, which must let a band through: a band is a payload I HOLD, never the payload
  # I WRAP)
  _isMyDockedFrame: (aWdgt) ->
    aWdgt in @_framesInMySlots()

  # THE UNDOCK GESTURE, as one declaration (the container gate of the notification grid): a band
  # in one of my slots is a payload I HOLD, not a part of me, so a drag on its grip lifts THE BAND
  # out instead of moving me -- the same parent-side opt-in the spreadsheet's widget-entry cell
  # uses (Widget.grabsToParentWhenDragged asks its parent this). Everything else about me stays
  # solid under a drag: my bar, my pieces, my resizer. Only while my mode engages every dock
  # (_myModeEngagesMyDocks): while I view, a band's own gestures leave it where it is, a docked
  # document's as much as a put-away toolbar's, so a drag on a band's strip is a drag on me, and the
  # band's own "Dock" and "Float" rows, which ask me this, are not offered (the generic rows that
  # move any widget, a dev menu's "Pick up", do not ask me). While I stand in content in view
  # mode the band stays docked whatever I answer: the grab funnel asks first whether I sit in
  # view-mode content, and a drag on the band takes that content as a whole.
  wantsDetachOfChild: (aWdgt) ->
    @_isMyDockedFrame(aWdgt) and @_myModeEngagesMyDocks()

  # MY STRIP MOVES ME, MY CONTENT DOES NOT. A drag that starts in my content and climbs to me finds
  # nothing to lift (Widget.findFirstLooseWidget asks me this of the child the climb came through), so
  # it is my content's to use: a pane scrolls by it, a text selects by it, and where neither does, it
  # does nothing. Taking hold of me is my strip's gesture -- my bar, a band's grip -- and my border's,
  # which reach me by another child or by none. Only while I have a strip to take hold of: a pop-up
  # with no title has none (_transientBarSpec, thickness 0), and still moves by its body.
  takesNoDragThrough: (aWdgt) ->
    aWdgt is @contents and @_barSpec().thickness > 0

  # The public, self-settling dock: the hand's drop lands here (through the add's dockSide option),
  # and so does the toolbar row on my own menu. A top-level gesture declares its own flush.
  dockFrame: (aFrame, side) ->
    @_settleLayoutsAfter => @_dockFrameNoSettle aFrame, side

  # Dock a frame in my slot at `side`. The spec is the whole act: it says WHERE and HOW MUCH of my
  # body the band gets -- and everything else about the docked manifestation (card skin, a grip
  # across the band, no close, no resizer) derives from the frame's no-longer-free-floating
  # attachment. What the band grants the PAYLOAD is the thickness the payload declares for itself
  # if it declares one (dockThickness, which the spec asks at every measure, at the depth in cells
  # the payload stood at as it arrived, a count the spec records, or else at its own depth), else
  # the extent it arrives with, which the spec records. The frame joins the side's list at its END,
  # nearest my content, and the bands the side already holds stay as they are, outward of it: a
  # dock destroys nothing. Last, the payload is told it ARRIVED (noteDockedOn, a capability: a
  # payload with nothing to do about it answers nothing), with its place in the list already taken,
  # so what it reads of me counts it.
  _dockFrameNoSettle: (aFrame, side) ->
    payload = aFrame.contents
    # armed BEFORE the add, so the band's own roster derive already sees the mode it lands in
    dockSpec = @_edgeDockSpecFor aFrame, side
    @_addNoSettle aFrame, notContent: true, layoutSpec: dockSpec
    # after the add: a re-dock's own departure notification would otherwise take back out of the
    # list the frame I just put in it
    @dockedFrames[side].push aFrame
    @_reflectDockVisibilityNoSettle()
    @_invalidateLayout()
    payload.noteDockedOn? @

  # The edge spec `aFrame` carries once docked at `side`: WHERE, HOW MUCH (the cross extent its
  # payload arrives with, recorded only for a payload that declares no dockThickness of its own; for
  # one that measures itself in cells, a toolbar, the depth in cells it stands at), and whether the
  # dock stands engaged, which the spec answers from my mode now and from what the payload is
  # (EdgeDockLayoutSpec.engagedUnder). Built here for the dock (_dockFrameNoSettle) and for the
  # picture of it before the release (bandBoxIfDocked), so the band the hand washes is measured
  # under the very spec the dock would hand over -- which is why it stays pure: it builds a spec
  # and writes nothing else, neither on `aFrame` nor on its payload, since the hand asks it at
  # every pointer move of a hold.
  _edgeDockSpecFor: (aFrame, side) ->
    payload = aFrame.contents
    unless payload.dockThickness?
      arrivalThickness = if side is "top" or side is "bottom" then payload.height() else payload.width()
    dockSpec = new EdgeDockLayoutSpec side, arrivalThickness
    dockSpec.engaged = dockSpec.engagedUnder @_myModeEngagesMyDocks(), payload
    # a payload that measures itself in cells keeps the depth it STANDS at where its frame stands
    # somewhere (a window on the desktop, a frame on the hand); a frame fresh from its constructor
    # has no shape of its own yet, and its payload docks at its own depth. Written only where there
    # is a count, so any other payload's spec carries no depth at all.
    depthInCells = payload.depthInCellsAsIStand?() if aFrame.parent?
    dockSpec.depthInCells = depthInCells if depthInCells?
    dockSpec

  # DOES MY MODE ENGAGE EVERY DOCK? Editing does, and so does holding no mode at all (a clock's
  # window, an empty one); viewing engages only the bands whose payload is not there for editing
  # (EdgeDockLayoutSpec.engagedUnder, re-asked at every flip by _engageDocksNoSettle). So: yes,
  # unless I hold an edit mode and am viewing. Asked by the spec a fresh dock lands with
  # (_edgeDockSpecFor) and by the gestures that compose me, which refuse while I view: the offer
  # (dockSideAt), and a band's leaving by its strip or by its "Dock" and "Float" rows
  # (wantsDetachOfChild).
  _myModeEngagesMyDocks: ->
    !@_holdsAnEditMode() or @isInEditMode()

  # Whether a band is DRAWN follows its dock's engagement -- never the other way round, because
  # visibility is never a layout input (the layout reads the spec, in _bandsAt). One place,
  # re-driven wherever engagement can change: the mode flip, my own collapse, a fresh dock. Per
  # side, a band still mine shows exactly while it counts there, and every other one is hidden.
  _reflectDockVisibilityNoSettle: ->
    for side in FrameWdgt.DOCK_SIDES
      counting = @_bandsAt side
      for dockedFrame in (@dockedFrames?[side] ? [])
        continue unless dockedFrame.parent == @
        # public-call-sanctioned: show/hide are the public visibility pair (driven cross-object all
        # over the system) -- they settle nothing and touch no geometry, so reaching them from a
        # NoSettle core is settle-neutral.
        if dockedFrame in counting then dockedFrame.show() else dockedFrame.hide()
    return

  # My mode's half of the same question, handed in by the flip (`engaged`: whether my mode now
  # engages every dock, showEditModeInBar / showViewModeInBar): editing ENGAGES every dock, viewing
  # puts away each band whose payload is there for editing and leaves every other band standing
  # (EdgeDockLayoutSpec.engagedUnder, the one home of that rule, asked per band). The user's own
  # collapse of a band is the band's business and survives the round trip.
  _engageDocksNoSettle: (engaged) ->
    changed = false
    for dockedFrame in @_framesInMySlots()
      dockSpec = dockedFrame._myEdgeDockSpec()
      continue unless dockSpec?
      wanted = dockSpec.engagedUnder engaged, dockedFrame.contents
      continue if dockSpec.engaged is wanted
      dockSpec.engaged = wanted
      changed = true
    return unless changed
    @_reflectDockVisibilityNoSettle()
    @_invalidateLayout()

  # The bands in my slots that my content BROUGHT, in my slots' order: each still my child, its edge
  # spec carrying the record my toolbar build writes (EdgeDockLayoutSpec.broughtByContent). Counting
  # or not: a band my view mode disengaged, or one I hold while collapsed, is still my content's,
  # and so is one moved to another side, by its "Dock" row or by its strip. A band a person docked
  # is none of them, whatever it holds -- a second copy of my content's own toolbar included. A
  # toolbar my content declares and no band here holds is MISSING (_missingToolbarClasses): my rebuild
  # docks the missing ones (_buildAndConnectChildrenNoSettle), and my "Toolbar" row is offered, and
  # acts, only while one is.
  _bandsMyContentBrought: ->
    (band for band in @_framesInMySlots() when band.parent is @ and band._myEdgeDockSpec()?.broughtByContent)

  # WHAT I WEAR: the payloads of the frames in my edge slots, in my slots' order (DOCK_SIDES, each
  # side's outermost first), each one still mine (a band on its way out is not). A band my view mode
  # disengaged is hidden and still docked, so its payload is still listed. PUBLIC and paint-agnostic:
  # whoever needs to know what a window wears asks it (ToolbarWdgt.noteDockedOn; wearsDrawingPiece),
  # and I tell these payloads when a drawing choice of mine changes (holdDrawingChoice).
  dockedPayloads: ->
    payloads = []
    for dockedFrame in @_framesInMySlots()
      payloads.push dockedFrame.contents if dockedFrame.parent is @ and dockedFrame.contents?
    payloads

  # DO I WEAR `piece` (User.DRAWING_CHOICE_FIELDS): does a payload I wear (dockedPayloads) choose it,
  # among the pieces its cells choose (drawingPiecesHeld, a toolbar's: a payload with no answer chooses
  # none)? My choice of a piece counts only while I wear it: the one climb to a widget's holder of a
  # piece asks it of each window whose content it comes up through (User.holderOfDrawingPieceFor), and
  # a toolbar leaving me asks it of each piece it chooses (ToolbarWdgt.noteUndockedFrom).
  wearsDrawingPiece: (piece) ->
    @dockedPayloads().some (each) -> piece in (each.drawingPiecesHeld?() ? [])

  #: accessing

  # MY WORKPIECE: what the app I hold works on, the object a program's calls for it live on -- my content: the sheet
  # a Sheets window holds, the document a Docs window holds, the widget a window was opened with (openFrameWith). Read
  # afresh at each ask, so it follows a payload a Maker rebuilt after losing one (MakerDocumentWdgt
  # ._resetToDefaultContents). An empty window works on nothing: undefined (my placeholder text is my own chrome). A
  # Maker whose payload only wraps what it works on answers that (_myWorkpiece: GenericPanelWdgt its panel, ImageWdgt
  # its drawing). Each kind builds afresh what it works on when that is lost while I stand (a Maker its payload, a
  # page its panel or its drawing), so what I work on is found destroyed only once I am destroyed with it, by a
  # program still holding me: that is refused in words, never answered as the live thing I work on.
  # scripting API
  workpiece: ->
    piece = @_myWorkpiece()
    throw new Refusal "What this window\nworks on was\ndestroyed"  if piece?.destroyed
    piece

  # what I hold that my app works on, read afresh at each ask (workpiece, which refuses it destroyed): my content,
  # nothing while I show my placeholder
  _myWorkpiece: ->
    return undefined  if @contents is @defaultContents
    @contents

  # MY WRITE of a drawing choice I hold (the fields above), the User's twin, the same for every piece,
  # through the one write both holders share (User.writeDrawingChoice): it only states the fact, and
  # IDEMPOTENTLY -- holding what I already hold, by the one meaning of the same choice
  # (User.sameDrawingChoice), changes nothing and tells no one. After a real change each payload I wear
  # is told its tools' states may have moved (noteToolStatesChanged, a capability: a payload with no
  # tools to show answers nothing), so a toolbar docked on me shows my choice at once. That tell re-derives
  # LOOKS only: what I hold changes no toolbar's cells, which follow the tool classes that stand
  # (ToolbarWdgt.noteDrawingChoicesOrToolsChanged), so my write is settle-free wherever it runs --
  # at event time, from a macro, inside a settle. The drawings in my content need no telling: what paints
  # on each reads its holder's choices at its next use. A program's way to set a choice for the drawings I
  # hold, where I wear a toolbar choosing it (User.holderOfDrawingPieceFor); a name that is no piece is
  # refused (User.fieldOfDrawingPiece).
  # scripting API
  holdDrawingChoice: (piece, value) ->
    return unless User.writeDrawingChoice @, piece, value
    for eachPayload in @dockedPayloads()
      eachPayload.noteToolStatesChanged?()
    return

  # What I hold for `piece` (User.DRAWING_CHOICE_FIELDS), undefined while I hold none: the pair's reader. A name
  # that is no piece is refused (User.fieldOfDrawingPiece).
  # scripting API
  heldDrawingChoice: (piece) ->
    @[User.fieldOfDrawingPiece piece]

  #: docking

  # Build each MISSING toolbar my content declares (_missingToolbarClasses) and dock it, framed, at the
  # side it asks for (its dockSide), joining the bands that side holds, in the order my content
  # declares them. A framed CITIZEN declares its kind's toolbars itself (_toolbarClasses, §5.B: a list
  # of toolbar classes), and a plain frame declares none, so it docks nothing for what it holds: a
  # window that holds a Maker leaves the Maker's toolbars to the Maker, which docks its own on itself
  # (two bars on one page otherwise, the outer one docked again by every rebuild). One already docked
  # is not built again, so this may be asked at any time.
  # `side` overrides each toolbar's own (the "Toolbar" submenu's rows name one).
  #   The ONE funnel that docks what my content brings, so it is the one that RECORDS a band as my
  # content's (EdgeDockLayoutSpec.broughtByContent): what tells that band from one a person docked,
  # whatever each holds.
  _buildDockedToolbarsNoSettle: (side) ->
    for toolbarClass in @_missingToolbarClasses()
      toolbar = new toolbarClass
      band = new FrameWdgt toolbar
      @_dockFrameNoSettle band, (side ? toolbar.dockSide)
      # the record, written once the dock has armed the spec: the dock builds the spec
      # (_edgeDockSpecFor), which stays pure because the picture of a dock not yet made
      # (bandBoxIfDocked) builds one too
      band.layoutSpec.broughtByContent = true
    return

  #: menus

  # The frame's own context-menu entries (on top of the generic Widget set), DELIBERATELY menu
  # entries, never bar buttons (owner ruling D9, Frame-model plan §5.C: don't spend bar space on
  # them): a band's own "Dock" and "Float" rows, offered while I carry a host's edge spec and the
  # host lets me go, and a host's "Toolbar" row, offered while a toolbar of my content's is missing
  # (_missingToolbarClasses).
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    # A BAND's own rows: where it sits, and how to stop being a band at all. They are the band's
    # because a docked frame owns its own placement question -- the host owns only whether there is
    # a slot to sit in (program ruling C12) and whether its band may leave the one it sits in
    # (wantsDetachOfChild: a viewing host keeps its bands where they are, so they are not offered).
    if @_myEdgeDockSpec()? and @parent?.wantsDetachOfChild? @
      menu.addLine()
      menu.addMenuItem "Dock", @, "dockSideMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: ""
      menu.addMenuItem "Float", @, "floatOutOfDock", toolTip: "leave the slot for a window on the desktop"
    # A HOST's row: dock the toolbars my kind declares and no band my content brought holds, at a
    # side. Offered while one is missing, whatever else is docked on me (a drop can still dock a
    # second copy of a toolbar beside the first), and DELIBERATELY a menu entry, never a bar button
    # (owner ruling D9: don't spend bar space on it).
    if @_missingToolbarClasses().length > 0
      menu.addLine()
      menu.addMenuItem "Toolbar", @, "toolbarSideMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: ""
    # the pin is offered only while there is something to pin: furniture is already staying
    if @isTransientPopUp()
      menu.addLine()
      menu.addMenuItem "Pin", @, "pinPopUp", closesUnpinnedPopUps: false

  # THE TOOLBARS TO OFFER: the toolbar classes my kind declares (_toolbarClasses: a framed citizen
  # does -- §5.B; a plain frame declares none, whatever it holds) that no band my content brought
  # holds (_bandsMyContentBrought), in my kind's order; empty when there is none to offer. A band a
  # person docked does not stand for one, a copy of the same toolbar included, and neither does my
  # own toolbar once floated away. A band holds a toolbar of a class when its payload is an instance
  # of exactly that class. Asked by the "Toolbar" row, again by its verb at its click
  # (addToolbarAtSide), and by every build of them (_buildDockedToolbarsNoSettle).
  _missingToolbarClasses: ->
    brought = (band.contents?.constructor for band in @_bandsMyContentBrought())
    (toolbarClass for toolbarClass in (@_toolbarClasses?() ? []) when toolbarClass not in brought)

  # The BAND's side chooser (the "Dock" submenu): the three sides I am not on (the VSLS-alignment /
  # division-cell menu pattern -- the current one is nothing to choose). A row SHOWS its side
  # capitalised ("Top") and carries the side itself ("top"), the name my slots are keyed by.
  dockSideMenu: (widgetOpeningThePopUp, targetWidget) ->
    menu = new MenuWdgt widgetOpeningThePopUp, target: targetWidget
    currentSide = @_myEdgeDockSpec()?.side
    for side in FrameWdgt.DOCK_SIDES
      menu.addMenuItem (CommandPanelWdgt.rowLabelOfValue side), @, "dockAtSide", arg1: side  if side isnt currentSide
    menu.popUpAtHand()

  # The HOST's side chooser (the "Toolbar" submenu): all four, since every side takes one more band
  # (it joins the side's list nearest my content, and the bands there stay); its rows are labelled
  # like the "Dock" submenu's.
  toolbarSideMenu: (widgetOpeningThePopUp, targetWidget) ->
    menu = new MenuWdgt widgetOpeningThePopUp, target: targetWidget
    for side in FrameWdgt.DOCK_SIDES
      menu.addMenuItem (CommandPanelWdgt.rowLabelOfValue side), @, "addToolbarAtSide", arg1: side
    menu.popUpAtHand()

  #: docking

  # Move me to another of my host's slots. A dock IS a placement, so re-siding is an edit to the
  # spec that places me -- the same frame, the same payload, a different edge. I leave my side's
  # list and join the new side's at its end, nearest the content, as a fresh dock does, and the
  # bands there stay. Only while my host lets me leave my slot (wantsDetachOfChild): a viewing host
  # keeps me where I am, and a row of mine pinned while it edited does nothing then.
  # (Menu-dispatched: the first two slots of the four-slot convention are the row and the menu's
  # subject, and this verb wants neither.)
  dockAtSide: (ignored, ignored2, side) ->
    @_settleLayoutsAfter => @_reSideMyDockNoSettle side

  _reSideMyDockNoSettle: (side) ->
    dockSpec = @_myEdgeDockSpec()
    return unless dockSpec?
    return if dockSpec.side == side
    host = @parent
    return unless host?.wantsDetachOfChild? @
    host._freeDockSlotOf @
    dockSpec.side = side
    host.dockedFrames[side].push @
    host._invalidateLayout()

  # Dock my content's MISSING toolbars, each framed, at `side`, joining the bands that side holds,
  # each recorded as a band my content brought (_buildDockedToolbarsNoSettle). Only while the row
  # would be offered (_missingToolbarClasses), asked again at the click: a "Toolbar" submenu pinned on
  # the desktop outlives the menu that offered it, and once my content's toolbars are all docked its
  # rows do nothing, as a band's pinned "Dock" and "Float" rows do nothing once its host keeps it
  # (dockAtSide, floatOutOfDock). (Menu-dispatched -- see dockAtSide for the two named-as-unread
  # slots.)
  addToolbarAtSide: (ignored, ignored2, side) ->
    @_settleLayoutsAfter => @_addToolbarAtSideNoSettle side

  _addToolbarAtSideNoSettle: (side) ->
    return unless @_missingToolbarClasses().length > 0
    @_buildDockedToolbarsNoSettle side

  # LEAVE THE SLOT for the desktop, AS I AM. There is nothing to convert -- I am already a frame,
  # and everything that made me look docked was my edge spec, which the desktop does not give me:
  # I land wearing a window's skin, close piece, resize handle and top bar. I pop out IN PLACE (my
  # payload keeps its own top-left) and my payload, docked in nothing, works for the person, like
  # every summoned toolbar (ToolbarWdgt.hostWindow). Only while my host lets me go
  # (wantsDetachOfChild): a viewing host keeps me where I am, and a "Float" row pinned while it
  # edited does nothing then.
  floatOutOfDock: ->
    return unless @_myEdgeDockSpec()? and @parent?.wantsDetachOfChild? @
    payload = @contents
    payloadPosition = payload.position()
    payloadExtent = payload.extent()
    # the add re-homes me out of my host (Widget._addNoSettle notifies its _reactToChildRemoved,
    # which frees the slot and re-fits its chrome over the freed region)
    world.add @
    # the desktop gives me a window's chrome where the band gave me a grip, so re-wrap my payload
    # at the extent it had
    @setExtent @extentWrappingPayloadAt payloadExtent
    # the arrange seats my payload inside my chrome: past my body's edges (my border, my bar), a
    # band of my OWN docked at my left or top (a Docs frame's text toolbar, with its inset) and my
    # body margin, so I land that far up-left of it
    @_applyMoveTo payloadPosition.subtract @_payloadOffset()
    @_moveWithin world

  #: drag and drop

  # LIFTED OUT OF A DOCK SLOT by my grip: the band's look goes (Widget._beforeBeingGrabbed drops my
  # edge spec) and a window's comes, whose bar runs across my top where the band's ran down my side.
  # Kept at my outer size, a top or bottom band would hand its payload the bar's height out of its
  # own and squeeze it; so, as floatOutOfDock does, I re-wrap my payload at the extent it had in the
  # band. That extent is read HERE, while the band still grants it, and applied once I am on the
  # hand (_reactToBeingGrabbed): resized while still my host's child, I would make the host re-fit
  # around a band I am leaving, in the very pass that lays it out. My top-left stays, so I do not
  # jump under the pointer that holds me. A collapsed band is just its bar, with no extent to keep.
  #   Leaving as the band my host's content brought, I carry that host across the gesture, read
  # while the spec still records it (_liftedAsTheOwnBandOf, settled at the drop that ends it).
  _beforeBeingGrabbed: ->
    dockSpec = @_myEdgeDockSpec()
    @_payloadExtentInTheBand = @contents.extent()  if dockSpec? and @contents? and !@contents.collapsed
    @_liftedAsTheOwnBandOf = @parent  if dockSpec?.broughtByContent
    super()

  #: layout

  # My extent around a payload of `payloadExtent`, in the chrome I wear NOW: read off the mounted
  # content's own spec, the one home the measure and the arrange share, no literals. Both ways out of
  # a dock slot re-wrap with it (floatOutOfDock and a grab of my grip), so the two cannot disagree.
  # PUBLIC because an opener sizes a window by what it must GRANT its payload: it states the
  # payload's extent and asks me for mine (SpreadsheetApp opens its sheet at its opening grid
  # whatever my chrome measures).
  extentWrappingPayloadAt: (payloadExtent) ->
    payloadExtent.add new Point @_chromeWidth(), @_chromeHeight()

  #: structure

  # SHOW MY DEFAULT CONTENT AGAIN, my contents having left me: the placeholder, titled as an empty
  # window, drops accepted again. Every band I wear stays, in its list, alive: a plain window docks
  # no toolbar for what it holds (_buildDockedToolbarsNoSettle), so whatever it wears a person
  # docked, and the placeholder brings none. (A Maker shows a fresh page of its kind instead,
  # keeping its bands too: MakerDocumentWdgt._resetToDefaultContents.) I keep my size: the
  # placeholder takes whatever room I have (its frame-content spec does not mind its size), so an
  # emptied window stays where the person had it, the size they had it at. (A window born empty
  # takes its starting extent in its constructor, _initialExtent, which reaches nothing here.)
  _resetToDefaultContents: ->
    # public-call-sanctioned: enableDrops is the trivial public drop-acceptance setter (macros and
    # cross-object code drive it) — settle-free, consciously reused here.
    @enableDrops()
    # reached once my contents has left me -- a placeholder that leaves stops being mine too -- so
    # the placeholder I show next is a fresh one
    @defaultContents = new FrameContentsPlaceholderText
    @contents = @defaultContents
    # Reached only from _reactToChildRemoved, inside the settle of the verb that took my contents.
    # Rebuild through the non-settling core, so the marks ride that settle instead of re-entering the
    # public self-settler.
    @_buildAndConnectChildrenNoSettle()
    @_setEmptyWindowLabelNoSettle()

  #: drag and drop

  _beforeChildDropped: (child) ->
    @removeChild @contents

  # Landing decides my shadow: the hand's lifted one goes away with the hand, and where I come to
  # rest says what I cast instead (see the policy below).
  #   And it ends the gesture that lifted me out of a slot as the band my host's content brought
  # (_liftedAsTheOwnBandOf). Docked again on that same host, by the strip drag or any grab of me, I
  # have only changed side, as my "Dock" row would have moved me (_reSideMyDockNoSettle, which keeps
  # the spec): so the fresh spec the dock armed records me as that host's own again, and the host
  # neither offers its "Toolbar" row nor docks a second copy at its next rebuild. Landing anywhere
  # else, I am what any frame dropped there is: on the desktop a window, on another host a person's
  # band.
  _reactToBeingDropped: (whereIn) ->
    super
    @layoutSpec.broughtByContent = true  if @_liftedAsTheOwnBandOf? and @dockHost() is @_liftedAsTheOwnBandOf
    @_liftedAsTheOwnBandOf = undefined
    @contents?._reactToHolderFrameDropped? whereIn
    @_updatePopUpShadow()

  # "You moved it, it stays" (program ruling C8): taking hold of a TRANSIENT frame makes it
  # furniture at the GRAB, not at the drop — carry a menu anywhere, including straight back onto the
  # desktop, and it survives the next click. A notification callback declares no settle of its own
  # (layering rule [J]), so this takes the NoSettle entry and the mark it leaves rides the flush the
  # grab dispatcher owns around this gesture.
  _reactToBeingGrabbed: (whereFrom) ->
    @contents?._reactToHolderFrameGrabbed? whereFrom
    @_setLifetimeNoSettle 'persistent' if @isTransientPopUp()
    # lifted out of a dock slot: re-wrap my payload at the extent it had in the band (see
    # _beforeBeingGrabbed, which read it while the band still granted it)
    if @_payloadExtentInTheBand?
      @_setExtentNoSettle @extentWrappingPayloadAt @_payloadExtentInTheBand
      @_payloadExtentInTheBand = undefined

  #: menus

  # ===== the transient policy: registries, dismissal, pinning =====

  hierarchyOfPopUps: ->
    ascendingWdgts = @
    hierarchy = new Set [ascendingWdgts]
    while ascendingWdgts?.getParentPopUp?
      ascendingWdgts = ascendingWdgts.getParentPopUp()
      if ascendingWdgts?
        hierarchy.add ascendingWdgts
    return hierarchy

  # for pop ups, the propagation happens through the getParentPopUp method
  # rather than the parent property, but for other normal widgets it goes
  # up the parent property
  propagateKillPopUps: ->
    if @isTransientPopUp()
      @getParentPopUp()?.propagateKillPopUps()
      @_markPopUpForClosure()

  _markPopUpForClosure: ->
    world.popUpsMarkedForClosure.add @
    @isPopUpMarkedForClosure = true

  #: lifetime

  # "Am I furniture?" — the persistent half of the lifetime state, under the name the rows
  # (CommandPanelWdgt.wantsDetachOfChild), the shadow policy and the close policy ask by.
  #   This and its transient twin below are the ONLY readers of the lifetime field: every branch
  # that turns on the state asks one of them, so the enum's spelling is stated twice and nowhere
  # else, and a question about the state is asked in words rather than by string comparison.
  isPersistent: ->
    @lifetime is 'persistent'

  # Role query for the world snapshot (Serializer.serializeWorld): a TRANSIENT frame is
  # mid-gesture UI — it auto-closes on the next outside click / item trigger (indeed the very
  # menu-item click that starts a "Save world snapshot…" has already marked its menu for
  # closure) — so a snapshot drops it, exactly like the ephemeral overlays. A PERSISTENT one
  # is desktop furniture and is saved. Dispatched via ?() (nothing on Widget), like isMenu.
  #   It is also my own branches' reader (see isPersistent above): the strip spec, the birth
  # extent, the dock offer, the grab pin, the closure sweep, the shadow, the skin and the
  # citizens' names all ask HERE rather than comparing the field to a string.
  isTransientPopUp: ->
    @lifetime is 'transient'

  #: menus

  getParentPopUp: ->
    if @isPersistent()
      return @parent
    else
      if @widgetOpeningThePopUp?
        return @widgetOpeningThePopUp.enclosingFrame()
    return undefined

  #: structure

  # The climb STOPS AT ME (the base walks on to the root): I am the pop-up my subtree belongs
  # to — the rows that ask whether they may be lifted, the hand's dismissal sweep and my own
  # rows viewport's re-hug all mean ME. A frame MARKED for closure is on its way out, so the
  # question passes through it to whatever holds it.
  enclosingFrame: ->
    if !@isPopUpMarkedForClosure or !@parent? then return @
    return @parent.enclosingFrame()

  #: lifetime

  # The public, self-settling half of the lifetime state (the core below does the work).
  setLifetime: (aLifetime) ->
    @_settleLayoutsAfter => @_setLifetimeNoSettle aLifetime

  # THE ONE PLACE MY LIFETIME CHANGES, so the one place every consequence of the change lives.
  #   Entering 'persistent' hands me to the user: the click-outside dismissal callback goes (nothing
  # outside me may dismiss me any more) and my rows re-read the grip fact (see
  # _invalidateRowsAfterPinChange).
  #   Entering 'transient' makes me mid-gesture UI: I join the open set the world sweeps and arms the
  # click-outside dismissal that ends me.
  #   Either way my MANIFESTATION follows (program ruling C4): my skin (_deriveAndSetSkin) and the
  # shadow are derived here and now, and my strip is re-derived — but a strip that gains or loses a piece
  # CONSTRUCTS one, so the derive itself runs only inside a flush. In-pass (a lifetime change reached
  # from an arrange) that flush is the one already running; out of pass I only MARK, and the arrange
  # derives at its top on the flush the gesture supplies. Same two tiers, same discriminator, as
  # _setLayoutSpec's roster derive.
  #   And so does my WIDTH: a pop-up's title is one of its rows' entries only while it is a pop-up
  # (_titleEntryWidth reads my bar spec), so a pop-up's rows viewport re-takes my extent from my rows
  # here, as it does at an add -- my width is a function of my rows, my title and my lifetime, never
  # of the lifetime I had at my last add.
  #   Nothing settles here, so every caller must bring a declared flush for that mark to ride: the
  # user-facing pins (the strip tap, the "Pin" row) come through the setLifetime wrapper above, and
  # the grab reaches me from a notification callback, whose settle the grab dispatcher owns.
  _setLifetimeNoSettle: (aLifetime) ->
    # public-call-sanctioned: onClickOutsideMeOrAnyOfMyChildren is pure REGISTRY bookkeeping (one
    # add/delete on world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren) — it settles nothing and
    # touches no geometry, so calling it from a NoSettle core is settle-neutral (the same sign-off
    # Widget._destroyNoSettle carries for the same call).
    @lifetime = aLifetime
    if aLifetime is 'persistent'
      @onClickOutsideMeOrAnyOfMyChildren undefined
      @_invalidateRowsAfterPinChange()
    else
      world.openPopUps.add @
      @onClickOutsideMeOrAnyOfMyChildren "close"
    @_deriveAndSetSkin()
    @_updatePopUpShadow()
    if world?._recalculatingLayouts
      @_reDeriveBarRosterNoSettle()
    else
      @_invalidateLayout() if @bar?._rosterDisagreesWithSpec()
    @rowsViewport?._reLayOutAfterContainedPanelChange()
    return

  # The user-facing verb for "this pop-up stays" — the header tap and the "Pin" row land here. The
  # pin itself is the lifetime entry above; what belongs to THIS verb is the sibling sweep: the
  # pop-ups I was opened from are mid-gesture UI that the pin ends, so the chain above me is marked
  # for closure and drained. It is invoked on the pop-up to be pinned; the triggering menu item — the
  # row or the strip that was tapped — is the first parameter, and it is what the sweep starts from.
  #   Both callers are top-level gestures, so the pin goes through the SELF-SETTLING lifetime entry:
  # the change marks my strip, and a public mutator declares its own flush rather than leaving the
  # mark for the end of the cycle. The sweep that follows settles per closed pop-up, as it always has.
  # PIN ME: I become furniture, staying when the pointer acts elsewhere. `askingRow` is the row of ANOTHER
  # pop-up that asked (my context menu's "Pin" row, ButtonWdgt.trigger handing itself in): that pop-up and the
  # transient chain it opened from close, as a row's action closes its menu. A pin with no row -- my own strip's
  # press (FrameBarWdgt.activated), a script -- closes nothing but what is already marked for closing.
  pinPopUp: (askingRow) ->
    @setLifetime 'persistent'
    askingRow?.enclosingFrame().propagateKillPopUps()
    world.closePopUpsMarkedForClosure()

  #: drawing

  # Pinning changes what my ROWS draw: a command row in a pinned menu wears a grip, because
  # being pinned is what makes it liftable (ButtonWdgt.isDetachablePayloadOfMyParent →
  # CommandPanelWdgt.wantsDetachOfChild). That is a fact about ME which they read, so nothing
  # marks them stale unless I do — and the shadow swap above cannot stand in for it: it marks
  # ME, which re-blits my buffer without re-rendering the rows inside it, and on a pop-up pinned
  # into a non-world parent it drops the shadow instead and may not mark anything at all.
  #   No self-marking twin on the row can replace this: a verb whose only job is "repaint
  # yourself" is the general-purpose public repaint verb the invalidation-privacy campaign
  # removed, and the row has no way to notice a state change on me.
  _invalidateRowsAfterPinChange: ->
    # cross-invalidation-sanctioned: own sub-parts — my rows' paint derives from the lifetime I just set
    row._changed() for row in (@rowsPanel?.children ? [])
    return

  # WHETHER I cast a shadow is my PARENTAGE (program ruling C4): standing on the desktop I float
  # over it, held in a container I am part of what holds me and cast nothing, and riding the hand I
  # cast the hand's lifted one, which the hand adds itself right after this. WHAT the desktop
  # shadow looks like is my look's, and that is the addShadow policy below. Orphan: nothing to
  # cast onto and no home to read — the placement that gives me one asks again.
  _updatePopUpShadow: ->
    return unless @parent?
    # public-call-sanctioned: addShadow/removeShadow are the public shadow methods (also driven
    # externally, e.g. by the grab gesture) — consciously reused by this shadow-policy core.
    if @parent == world
      @addShadow()
    else
      @removeShadow()

  # The shadow I cast at rest is my look's (_frameLook): the one desktop shadow every world child
  # wears, transient or persistent alike. An EXPLICIT offset or alpha always wins: the hand adds its
  # lifted one while it carries me.
  addShadow: (offset, alpha) ->
    look = @_frameLook()
    super (offset ? look.shadowOffset), (alpha ? look.shadowAlpha)

  # The desktop shadow cast for me AT REST, re-taken from my look, by whichever of us stands on the
  # desktop: me, or the transform island I ride as its sole content -- a tilted window's world child
  # is its island, which casts my shadow at my look's alpha (TransformFrameWdgt.addShadow), and I
  # cast none of my own inside it. Standing anywhere else nothing casts one for me at rest: held in
  # a container I cast nothing, and riding the hand I wear the lifted one the hand gave me, which my
  # landing replaces. Run wherever my look's shadow can have moved under a shadow already cast: on a
  # focus flip (noteFocusChanged), and when I move into an island (_reactToBeingAdded).
  _reCastRestingShadow: ->
    figure = @_enclosingIslandFigure()
    figure.addShadow() if figure.parent is world

  #: pop ups

  # ALWAYS-ON invariant, in the family of Widget._assertBoundsWellFormed: a pop-up bigger
  # than the world is a pop-up with rows nothing can click. It needs a guard of its own
  # because NO screenshot test reliably catches one — a reference disagrees only if a macro
  # happens to click the row that went missing, which is why menus were shipping rows off
  # the bottom edge unnoticed. The headless runners fail-gate on this token (like
  # NON_INTEGER_GEOMETRY), so the invariant is checked by every test that opens any pop-up
  # rather than by remembering to look.
  _assertFitsInTheWorld: ->
    return unless world?
    return unless @width() > world.width() or @height() > world.height()
    console.error "POPUP_LARGER_THAN_WORLD -- #{@constructor.name} is #{@width()}x#{@height()} in a #{world.width()}x#{world.height()} world, so part of it cannot be reached"
    return

  # ===== the placement verbs =====

  # Placed with my FIRST ROW under the pointer, and centred on the hand across: the row a user
  # is about to want is already where the pointer is, so the click that opened me can dismiss me
  # without moving. Deliberately never the strip itself: a tap there PINS me, which is the
  # opposite of dismissing me.
  #   Both coordinates are the LAYOUT's own, read before the add that lays me out runs it (my
  # composer adds my rows after I am built, and that add is where I take their size): down, how far
  # below my top my first row stands (_depthOfMyFirstRow), plus the one pixel that lands the pointer
  # INSIDE the row rather than on its edge; across, the middle of the width my first placement will
  # give me (_widthAtFirstPlacement). So it holds for an untitled pop-up (no strip) exactly as for a
  # titled one, and cannot drift from where the row really lands.
  popUpCenteredAtHand: (world) ->
    offset = new Point (Math.floor @_widthAtFirstPlacement() / 2), (@_depthOfMyFirstRow() + 1)
    @popUp (world.hand.position().subtract offset), world

  # The width my next FIRST PLACEMENT lays me out at: the arrange's own hug (my payload's
  # negotiated width plus my chrome, the free-floating branch of _positionAndResizeChildren), asked
  # before it runs. A pop-up's add re-arms that placement (PopUpRowsViewportWdgt
  # ._reLayOutAfterContainedPanelChange), so until the add my applied width can predate my rows.
  _widthAtFirstPlacement: ->
    @_negotiatedContentWidth(@width()) + @_chromeWidth()

  # How far below my top my FIRST ROW stands, its twin down: where my arrange seats my payload
  # (_payloadOffset) plus how far below its top my payload seats its first row (firstRowTopInset), the
  # layout's own numbers, read before the add that lays me out. The ONE statement of it, for the two
  # placements that put my first row somewhere: under the pointer (popUpCenteredAtHand) and level
  # with the row that opened me (MenuWdgt.popUpAtHand).
  _depthOfMyFirstRow: ->
    @_payloadOffset().y + (@contents?.firstRowTopInset?() ? 0)

  # By the hand: my top-left at the pointer. A menu a submenu row opens stands beside that row
  # instead (MenuWdgt.popUpAtHand).
  popUpAtHand: ->
    @popUp world.hand.position(), world

  popUp: (pos, widgetToAttachTo) ->
    @__commitMoveTo pos
    widgetToAttachTo.add @
    # the @_moveWithin method
    # needs to know the extent of the widget
    # so it must be called after the widgetToAttachTo.add
    # method: the add's own settle is where my content measure caps me and I take that size,
    # and clamping decides WHERE that fits.
    @_moveWithin world
    @_assertFitsInTheWorld()
    # shadow must be added after the widget
    # has been placed somewhere because
    # otherwise there is no visible image
    # to base the shadow on
    # P.S. this is the thing that causes the MenuWdgt buffer
    # to be painted after the creation.
    # (addShadow's own _fullChanged closes the invalidation — the add dispatcher
    # already set the dedup flag, so no trailing repaint call is needed here.)
    @addShadow()

  #: lifecycle

  # ===== teardown =====

  # Leaving the open set belongs in the CORE, beside the _closeNoSettle half below: bulk teardown
  # recurses core-to-core (fullDestroyChildren / _fullDestroyNoSettle) and never calls the public
  # destroy(), so an override there misses every pop-up destroyed as part of a subtree. WorldWdgt's
  # per-cycle openPopUps sweep already covers the gap, which is why this is a tier correction rather
  # than a visible-leak fix.
  _destroyNoSettle: ->
    super
    world.openPopUps.delete @

  # Dismissal policy: a PERSISTENT frame is furniture -- closing it is the ordinary
  # widget close (re-homed to the bin, revivable like any widget). A TRANSIENT one
  # is mid-gesture UI (menus, prompts, informs): dismissal destroys it outright,
  # like tooltips -- it is rebuilt fresh by its opener every time, so warehousing it
  # would only grow the bin and every world snapshot.
  # Either way I leave the open set here, in the core: the public close() is the
  # inherited canonical wrap, and the NoSettle drain reaches me directly.
  # Idempotent (return if @destroyed): a stale widgetOpeningThePopUp chain can re-mark
  # an already-dismissed pop-up; the destroy branch explicitly no-ops on it.
  _closeNoSettle: (restingContainer) ->
    return if @destroyed
    world.openPopUps.delete @
    if @isPersistent()
      super
    else
      @_fullDestroyNoSettle()

  #: copying and serialization

  # A duplicate is born furniture: nobody is mid-gesture with a copy, so it must not evaporate on
  # the next click (SystemTest_macroDuplicatedMenuAutoPinsOnDesktop asserts exactly that).
  # The state is written directly rather than through the lifetime entry: the copy is a fresh ORPHAN,
  # so the entry's registry and strip work has nothing to reach and its shadow derive has no home to
  # read — the copy carries my shadow verbatim until the copy gesture lands it somewhere. What the
  # copy DOES need at once is the skin AND the width its new lifetime calls for: the skin
  # (_deriveAndSetSkin) so that it never spends the carry wearing a menu box -- its body now, while
  # its strip, still built in the pop-up style, is rebuilt in the window style on the first arrange,
  # and that build skins it -- and the width its rows give it (the re-take _setLifetimeNoSettle
  # makes), since a pop-up's title stops being one of its rows' entries as it becomes furniture.
  # Both are the CHANGE's consequences, so they run only where there is one — copying furniture
  # copies its skin and its width along with everything else.
  fullCopy: ->
    # a copy refused throws (Widget.fullCopy) before anything here runs
    copiedWidget = super
    lifetimeChanges = copiedWidget.isTransientPopUp()
    copiedWidget.onClickOutsideMeOrAnyOfMyChildren undefined
    copiedWidget.lifetime = 'persistent'
    if lifetimeChanges
      copiedWidget._deriveAndSetSkin()
      copiedWidget.rowsViewport?._reLayOutAfterContainedPanelChange()
    return copiedWidget

  #: structure

  # My whole skin follows my nesting (isInternal, derived from parentage), so it is re-derived
  # (_deriveAndSetSkin) whenever I land in a new home: a container makes me a card, the desktop a
  # window. Drag-drop and a programmatic add both route through here after the reparent, so a
  # dashboard/document that builds a nested window via `container.add` gets the card skin too. The
  # transient pick-up by the hand (whereTo is world.hand) is SKIPPED: the skin stays put during a
  # drag and settles on release.
  _reactToBeingAdded: (whereTo, beingDropped) ->
    super
    # the roster is derived from my ATTACHMENT, not from my parentage, so it holds on the hand
    # too (a frame in the hand owns its own placement, hence carries its close piece)
    @_reDeriveBarRosterNoSettle()
    # the window I now stand in decides whether I offer a grip (offersAResizeHandle)
    @resizer?.updateVisibility()
    @_deriveAndSetSkin() if whereTo isnt world?.hand
    # moved into a transform island, I cast my shadow through it: a tilt homes the island EMPTY on
    # the desktop before I move in, so the shadow it took there names no look of mine yet
    @_reCastRestingShadow() if @_enclosingIslandFigure() isnt @

  #: notifications

  _reactToChildDropped: (theWidget) ->
    # a band that just landed in one of my slots is a payload I HOLD: it does not become my content
    # (the slot registration is the add's own work)
    return if @_isMyDockedFrame theWidget
    # Anything else dropped on me becomes my content, and every band I hold stays: only an EMPTY
    # window takes such a drop (an occupied one accepts none, below), and a plain window docks no
    # toolbar for what it holds, a Maker dropped in included, which wears its own
    # (_buildDockedToolbarsNoSettle): so the rebuild adds no band.
    @contents = theWidget
    # (A2a, was the stack super) membership-change re-fit: if my container absorbs the
    # change (a viewport re-fits me + its scrollbars), skip my own re-fit; else it
    # DEFERS to the cycle. My own bookkeeping below runs either way, as it always did.
    unless @parent?._reLayOutAfterContainedPanelChange?()
      @_reFitContainer()
    # public-call-sanctioned: disableDrops is the trivial public drop-acceptance setter (macro-visible
    # behaviour: an occupied window stops accepting drops) — settle-free, consciously reused here.
    @disableDrops()
    # _reactToChildDropped runs inside the drop's single settle, so rebuild through the NON-settling core
    # (not the public _buildAndConnectChildren wrapper, which would re-enter the flush guard) -- same
    # as the _resetToDefaultContents lifecycle path above.
    @_buildAndConnectChildrenNoSettle()

  #: drawing

  # MY LOOK: every value my skin wears, as ONE plain record -- the one place a frame's look is
  # decided. My body (_deriveAndSetBodyAppearance), my strip (FrameBarWdgt: its background's build,
  # skin and shape, its title's and its glyphs' ink) and my own shadow (addShadow) READ it; none of
  # them decides a look of its own. A pure query: it reads my state and the theme, writes nothing,
  # and answers at any time (a pop-up citizen asks before its own super has run).
  #   The inputs are my MANIFESTATION (program ruling C4) -- my lifetime crossed with my parentage:
  # transient is a MENU (its pop-up header style goes with it), persistent on the desktop a WINDOW,
  # persistent nested in a real container a CARD -- plus, for a menu's rounding, the world's
  # flat-look preference, and, for a window, FOCUS: the window the world names its focused frame
  # (WorldWdgt.isFocusedFrame, decided once per cycle from z-order) wears the focused roles where
  # every other window wears the window roles. Focus enters here and only here; a menu and a card
  # are never focused. Collapsed and docked are not
  # inputs: a collapsed frame wears the look it wears expanded, and a docked band is the card its
  # parentage makes it. (WHICH corners my strip rounds and WHETHER it draws its rule do follow
  # those two -- they change with no re-derivation of the look -- so my strip decides them from its
  # own axis and my collapsed state, at its arrange: FrameBarWdgt._shapeTitlebarBackground.)
  #   The fields:
  #     manifestation       "menu" | "window" | "card"
  #     bodyAppearance      the appearance class my body wears: the menu box for a menu, the
  #                         rounded box and its grip strip for a window and a card alike
  #     bodyFill, bodyStroke, bodyCornerRadius
  #                         my body's colours and rounding (an undefined rounding is the
  #                         appearance's own default). A menu box is paper with the menu stroke --
  #                         nothing else paints it: my rows panel is a transparent stack inside me.
  #     bodyStrokesOverChildren
  #                         whether my 1 px outline is stroked ONCE, after my children, rather than
  #                         with my fill under them (BoxyAppearance.strokesOverChildren), so content
  #                         laid against my border never covers it
  #     bodyClipsChildrenToOutline
  #                         whether my children are clipped to my ROUNDED outline rather than to my
  #                         rectangle (BoxyAppearance.clipsChildrenToOutline -- the rounded child
  #                         clip, below), so they neither paint nor catch presses in my corner notches
  #     barAppearance       the appearance class my strip's background wears: the rounded box that
  #                         paints a strip's grip mark (FrameStripAppearance), for every strip
  #     barFill, barStroke  its colours. No look strokes a strip, and the stroke is applied as
  #                         given, so an undefined one clears a stroke an earlier look left
  #     barCornerRadius     a pop-up header band's rounding, given when the strip builds it: none,
  #                         since the band's rule is its bottom edge and a ruled band wants square
  #                         rule ends (BoxyAppearance.ruledEdge). A persistent frame's look names
  #                         none: its strip rounds the corners it shares with my outline to the body
  #                         I wear, less my border, at its arrange (FrameBarWdgt._shapeTitlebarBackground)
  #     barRule             the ink of the rule my strip draws along its content-facing edge;
  #                         undefined for none
  #     barGlyph, barGlyphActive
  #                         the ink of the glyphs my strip's button pieces draw (close, collapse /
  #                         uncollapse): at rest, and while one is hovered or pressed. Undefined
  #                         for a strip that carries no button piece (a pop-up header)
  #     barGripMark         the ink of the grip mark, the field of dots my strip shows where it
  #                         shows no piece and no title (FrameStripAppearance): a card's, which a
  #                         docked band no thicker than its strip wears -- the mark is a band's
  #                         handle, and a band is a card. Undefined, no mark, for a window (a window
  #                         strip narrowed below its one piece shows nothing, and paints nothing) and
  #                         for a pop-up header
  #     barToggleTrack, barToggleKnob, barToggleKnobGlyph, barToggleGlyph
  #                         the edit-mode toggle's inks: its track, its knob, the icon on the knob
  #                         and the icon off it at rest (hovered or pressed that one takes
  #                         barGlyphActive). Undefined for a strip that carries no toggle
  #     titleText           my title's ink (painted straight onto my strip's background)
  #     titleBold           my title's weight: its font role's bold flag (FrameBarWdgt takes it at
  #                         its title's build and at each derivation of its skin)
  #     titleFitBold        the weight my title's FIT is measured in -- whether it shows whole,
  #                         cropped or not at all (StringWdgt.fitBold; FrameBarWdgt takes it beside
  #                         titleBold): a window's, focused or not, is the FOCUSED title's weight, so
  #                         a focus flip, which changes the weight my title draws in, never changes
  #                         which characters it shows, nor whether it shows. A card's and a menu's,
  #                         never focused, is the weight they draw in, so neither loses characters
  #                         to a weight it never wears
  #     shadowOffset, shadowAlpha
  #                         the shadow I cast at rest on the desktop
  _frameLook: ->
    theme = WorldWdgt.theme
    if @isTransientPopUp()
      # my title in its type's ink and its font's weight (_popUpTitleType: the font its spec gives it)
      titleType = @_popUpTitleType()
      return {
        manifestation: "menu"
        bodyAppearance: MenuAppearance
        bodyFill: theme.menuBodyFill
        bodyStroke: theme.menuStroke
        # rounded titled or not, and not at all in a flat look
        bodyCornerRadius: if WorldWdgt.preferencesAndSettings.isFlat then 0 else theme.menuCornerRadius
        # a pop-up clips and strokes last like a window: an overflowing pop-up's scrolled rows and
        # its scroll indicator stop at its outline, and its rows panel catches nothing in its notches
        bodyStrokesOverChildren: true
        bodyClipsChildrenToOutline: true
        barAppearance: FrameStripAppearance
        barFill: theme.menuHeaderFill
        barStroke: undefined
        barCornerRadius: 0
        barRule: theme.menuHeaderRule
        barGlyph: undefined
        barGlyphActive: undefined
        barGripMark: undefined
        barToggleTrack: undefined
        barToggleKnob: undefined
        barToggleKnobGlyph: undefined
        barToggleGlyph: undefined
        titleText: titleType.ink
        titleBold: titleType.fontRole.bold
        titleFitBold: titleType.fontRole.bold
        shadowOffset: theme.desktopShadowOffset
        shadowAlpha: theme.desktopShadowAlpha
      }

    internal = @isInternal()
    # a card is never focused: focus is a top-level window's
    focused = !internal and !!world?.isFocusedFrame @
    windowStroke = if focused then theme.focusedWindowFrameStroke else theme.windowFrameStroke
    windowBarFill = if focused then theme.focusedWindowBarFill else theme.windowBarFill
    windowBarGlyph = if focused then theme.focusedWindowBarGlyph else theme.windowBarGlyph
    manifestation: if internal then "card" else "window"
    bodyAppearance: FrameBodyAppearance
    bodyFill: if internal then theme.cardBodyFill else theme.windowBodyFill
    bodyStroke: if internal then theme.cardFrameStroke else windowStroke
    bodyCornerRadius: if internal then theme.cardCornerRadius else theme.windowCornerRadius
    bodyStrokesOverChildren: true
    bodyClipsChildrenToOutline: true
    barAppearance: FrameStripAppearance
    barFill: if internal then theme.cardBarFill else windowBarFill
    barStroke: undefined
    barCornerRadius: undefined
    barRule: if focused then theme.focusedWindowBarRule else theme.barRule
    barGlyph: if internal then theme.cardBarGlyph else windowBarGlyph
    barGlyphActive: if focused then theme.focusedWindowBarGlyphActive else theme.barGlyphActive
    barGripMark: if internal then theme.cardBarGripMark else undefined
    barToggleTrack: if focused then theme.focusedWindowBarToggleTrack else theme.barToggleTrack
    barToggleKnob: if focused then theme.focusedWindowBarToggleKnob else theme.barToggleKnob
    barToggleKnobGlyph: theme.barToggleKnobGlyph
    barToggleGlyph: if focused then theme.focusedWindowBarToggleGlyph else (if internal then theme.cardBarGlyph else windowBarGlyph)
    titleText: if focused then theme.focusedWindowTitleText else theme.windowTitleText
    titleBold: if focused then theme.fonts.focusedWindowTitle.bold else theme.fonts.windowTitle.bold
    titleFitBold: if internal then theme.fonts.windowTitle.bold else theme.fonts.focusedWindowTitle.bold
    shadowOffset: theme.desktopShadowOffset
    shadowAlpha: if focused then theme.focusedWindowShadowAlpha else theme.desktopShadowAlpha

  # MY WHOLE SKIN, re-derived from my look as ONE act: my body (below) and my strip
  # (FrameBarWdgt._deriveAndSetStripSkin: its background's skin and shape, its title's ink and
  # weight, its glyphs' ink), then a repaint of me. Every derivation after my birth runs it -- each
  # re-parenting (_reactToBeingAdded), each lifetime change (_setLifetimeNoSettle, the pin among
  # them), a copy that changes lifetime (fullCopy) -- and so does a transform island I ride in as its
  # sole content whenever IT is re-homed (TransformFrameWdgt._reactToBeingAdded): only the root of an
  # add hears it, and my look follows the container I really live in, seen through that island
  # (isInternal), which the island's move changes. My constructor derives only my body: my strip
  # does not exist yet, and its build skins it. A change of FOCUS is no such derivation: it takes
  # the narrow re-skin (noteFocusChanged).
  _deriveAndSetSkin: ->
    @_deriveAndSetBodyAppearance()
    @bar?._deriveAndSetStripSkin()
    @_changed()

  # The BODY half of my skin (_deriveAndSetSkin runs it with the strip's half): my WHOLE body look,
  # applied from _frameLook on EVERY derivation, whatever my lifetime -- the appearance (the menu
  # box, or the rounded box of a window and a card), its fill, stroke and rounding, and its two
  # knobs. There is deliberately no fourth, "pinned menu" look: that would key on what I once was,
  # the one input a derived look may never take, so a pinned menu wears the window's body.
  #   The rule this makes: my look WINS at every derivation, so a body colour or a corner radius set
  # by hand ("Corner radius…", its pin) lasts until I next change parent or lifetime. A focus flip
  # is no such derivation (noteFocusChanged): it re-writes my body's STROKE from my look and never
  # its fill or its rounding, so a stroke set by hand on a top-level window lasts until its focus
  # next changes.
  #   The knobs go on the NEW appearance: they live on the appearance instance, and a fresh one
  # starts with both off. As the appearance's own fields they are saved with it, so a frame a
  # snapshot restores WITHOUT re-deriving (a nested one: only the top-level frames hear
  # _reactToBeingAdded on a load) keeps the look it was saved in.
  _deriveAndSetBodyAppearance: ->
    look = @_frameLook()
    @appearance = new look.bodyAppearance @
    @appearance.strokesOverChildren = look.bodyStrokesOverChildren
    @appearance.clipsChildrenToOutline = look.bodyClipsChildrenToOutline
    @color = look.bodyFill
    @strokeColor = look.bodyStroke
    @cornerRadius = look.bodyCornerRadius

  # PUBLIC notification -- my FOCUS changed: the world just made me its focused frame, or made
  # another frame focused in my place (WorldWdgt._updateFocusedFrameNoSettle, its once-per-cycle
  # station). Focus is an input of my look (_frameLook), so I re-skin -- NARROWLY, only what focus
  # changes about me: my strip (its fill, its rule, its glyphs' ink, its title's ink and weight:
  # FrameBarWdgt._deriveAndSetStripSkin), my body's STROKE, and the desktop shadow cast for me at
  # rest (_reCastRestingShadow). Never my whole body (_deriveAndSetBodyAppearance): that is the
  # parentage-and-lifetime derivation, and it would wipe a fill or a rounding set by hand on every
  # flip. Each part invalidates itself, and I invalidate myself.
  #   Riding the hand I am re-skinned like anywhere else -- a carried frame IS the focused one for
  # the whole carry (WorldWdgt._deriveFocusedFrame), so it must look it -- while my manifestation
  # stays the one I was lifted with: nothing here touches my body's appearance, fill or rounding,
  # and my strip keeps fitting the body it was lifted with (FrameBarWdgt._shapeTitlebarBackground
  # reads my rounding off me, never off my look). Only my shadow waits there: the hand owns the
  # lifted one it gave me, and the landing re-derives the one I cast at rest. Parked off the tree
  # (closed into the bin) I am re-skinned too: my last whole derivation already matches my
  # parentage there. Destroyed, or an orphan, I have nothing to re-skin.
  noteFocusChanged: ->
    return if @destroyed or !@parent?
    @bar?._deriveAndSetStripSkin()
    @strokeColor = @_frameLook().bodyStroke
    @_reCastRestingShadow()
    @_changed()

  #: geometry

  # ===== the ROUNDED CHILD CLIP (redesign plan §3a option (a), spikes S1b/S1c) =====
  # My LOOK decides it (_frameLook's bodyClipsChildrenToOutline, set on my body's appearance as its
  # clipsChildrenToOutline knob): every rounded frame -- a window, a card, a docked band, a menu or a
  # prompt -- clips its children to its rounded OUTLINE rather than to its rectangle, so content laid
  # flush into it cannot paint (or catch presses) in the notches outside its corners; a square one
  # (a pop-up in the flat look) has no notch and keeps the rectangle. With the knob off, every paint
  # and hit test of mine runs exactly the code a rectangular clip runs.

  # The per-corner radii [topLeft, topRight, bottomRight, bottomLeft] of the ROUNDED outline I clip my
  # children to, or undefined when I clip them to my rectangle: my body's own radii, read through my
  # appearance, when its clip knob is on and my body is rounded. My paint asks it, and so does every
  # descendant's pointer test (Widget.isPointerTargetAt probes EVERY ancestor for it on EVERY hit
  # test) -- which is why the decision is a FIELD read off my appearance, set once per derivation,
  # and never a fresh derivation of my look.
  _roundedChildClipRadii: ->
    return undefined unless @appearance?.clipsChildrenToOutline
    radii = @appearance.outlineCornerRadii?()
    return undefined unless radii? and Math.max(radii...) > 0
    radii

  # My children's paint is ClippingWdgt's, in both of its passes: it paints them inside my rounded
  # outline while I answer one (ClippingWdgt._paintChildrenInsideMe), and each of them through the
  # clip it shows through, which I answer for my content (below). (Painting children inside a rounded
  # outline -- _paintChildrenInsideMyRoundedOutline and the helpers it calls -- is Widget's, shared
  # with the other widget that cuts its children to its outline, a tool cell.)

  # ===== the box my CONTENT shows through =====

  # THE CLIP MY CONTENT SHOWS THROUGH: the clip that reaches me, cut to the box I give my content --
  # my body less my body margin and my docked bands, where my arrange seats a content that fills it
  # (from _payloadOffset, my extent less my chrome across and down, _chromeWidth and _chromeHeight).
  # So a content painting past its own box -- a tilted content's turned corners, a child standing
  # out of a content that clips nothing -- never covers my strip, my grip strip, my border, my page
  # gutter or a band, and is no pointer target there: the pointer agrees with the paint. An upright
  # content lies in that box, so nothing of it is cut; my strip, my grip and my bands show in place.
  # A frame shorter than its own chrome gives its content no box, and shows none of it. My answer to
  # ClippingWdgt's question, which the clip-through walk asks (ClippingWdgt.clipThroughForDescendant)
  # and my children's paint asks (Widget._paintChildrenOver).
  _clipThroughForChild: (clipSoFar, child) ->
    return clipSoFar unless child is @contents
    regionOrigin = @position().add @_payloadOffset()
    regionCorner = regionOrigin.add new Point @width() - @_chromeWidth(), @height() - @_chromeHeight()
    clipSoFar.intersect new Rectangle regionOrigin, regionCorner

  #: drawing

  # ===== my page's SELECTION RING, in my page gutter (window-page-gutter plan D3, D8) =====
  # While I keep a gutter around a PAGE, the editor-selection ring of my page lies OUTSIDE the page,
  # in that gutter, and I paint it: the space is mine, so what lies in it is mine to paint. It stands
  # theme.pageSelectionOutlineOffset out from my page's box, selectionOutlineWidth thick, its corners
  # my page's grown by that reach (a square corner stays square), painted after my own fill and
  # before my children -- so my grip, my last child, lies over it. I host it only while my gutter is
  # at least that reach wide, so nothing else reaches it (a band stands a whole gutter from my page,
  # my border a whole gutter from its edges). The selected widget then paints no ring of its own
  # (Widget._paintEditorSelectionOverlayIfSelected). The world decides once per cycle whose ring I
  # paint and around which box, by asking hostsSelectionRingOf and hostedSelectionRingBox below, and
  # tells me when that ring comes, goes, changes hands or moves (noteHostedSelectionRingChanged), the
  # three answers a viewport gives too for its plane, whose ring it paints in its margin or at its
  # box (ViewportWdgt). Every other selection ring -- a paragraph's, a board's, the page's in a
  # window whose gutter cannot hold it -- stays inside its own widget.

  # Do I paint the selection ring of `aWdgt`? Only while my gutter HOLDS the ring (my payload is a
  # PAGE, my body margin is at least the ring's reach, my page is not collapsed and shows) and
  # `aWdgt` FILLS my page: my page itself, or a widget inside it whose visible box is my page's
  # visible box. A narrower gutter would put the ring over my border or a band, so there the
  # selected widget keeps its own ring, inside its box. A click on a page selects the child that
  # covers it -- a stretchable page's panel -- and never the page, so that child's ring is my page's
  # ring (a drawing's canvas, which a press on it focuses as a whole, wears no ring at all:
  # WorldWdgt._widgetBeingEdited); an item ON my page (a letterboxed slide, a Fizzytiles board) keeps
  # its ring inside its own box. PUBLIC: the world's selection reconciler asks it, through ?(), of the
  # nearest ancestor of the selected widget that answers it (WorldWdgt._editorSelectionRingHostOf);
  # a widget that does not answer hosts no ring.
  hostsSelectionRingOf: (aWdgt) ->
    return false unless @_hostsAPage() and @_bodyMargin() >= WorldWdgt.theme.pageSelectionOutlineReach and !@contents.collapsed
    return false unless @contents.isAncestorOf aWdgt
    pageBox = @contents.clippedThroughBounds()
    # nothing of my page shows (hidden, or clipped away by a container I stand in): no ring to paint
    return false if pageBox.isEmpty()
    # aWdgt's visible box is in my page's plane: no viewport stands between them, since a viewport
    # answers this question for its own plane and the world asks the nearest that answers it; past a
    # transform island a box is turned or scaled, so it is no box of my page's
    return false unless aWdgt._enclosingNonIdentityIsland() is @contents._enclosingNonIdentityIsland()
    pageBox.equals aWdgt.clippedThroughBounds()

  # THE BOX OF THE RING I paint around my page: my page's visible box grown by the ring's reach
  # (pageSelectionOutlineReach; the ring is the band between this box and my page's box grown by the
  # air alone). The ONE home of the ring's geometry, read by my paint (_paintPageSelectionRing) and by
  # the world's selection reconciler, which keeps the last answer beside the host and tells me when
  # it changes (WorldWdgt._updateEditorSelectionOverlay) -- so the box the world compares is the box
  # I paint. PUBLIC query, read live at every ask: my page's box moves with my resizes and with every
  # band floated out of me, docked into me or collapsed.
  hostedSelectionRingBox: ->
    @contents.clippedThroughBounds().expandBy WorldWdgt.theme.pageSelectionOutlineReach

  # PUBLIC notification -- the page selection ring I paint came to me, left me, moved (my page's box
  # changed while it stayed selected), or now belongs to a different selected widget's page. The
  # world's selection reconciler calls it on any such change
  # (WorldWdgt._updateEditorSelectionOverlay). The ring lies in MY gutter, outside the selected
  # widget's box, so that widget's own repaint cannot cover it: a widget's damage reaches 1 px past
  # its top and left edges (and the damage margin past its right and bottom), so the ring's top and
  # left sides would stay on screen. I invalidate MYSELF here, in the method the world invokes on me
  # (widget-citizenship point 2) -- the world never reaches into my _changed().
  noteHostedSelectionRingChanged: ->
    @_changed()

  # My body's own paint (my appearance: my fill), then -- in the normal pass, while the world names me
  # the host of the selection ring (WorldWdgt.editorSelectionRingHost) -- my page's ring, over that
  # fill and under my children. My paint (ClippingWdgt's) reaches here before it paints my children,
  # inside my rounded outline or not. The shadow pass never paints the ring: a selection is no part
  # of my silhouette.
  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
    super
    return if appliedShadow? or world?.editorSelectionRingHost() isnt @
    @_paintPageSelectionRing aContext, clippingRectangle

  # THE PAGE RING: selectionOutlineWidth thick, pageSelectionOutlineOffset out from my page's visible
  # box, filling hostedSelectionRingBox to its edges, in the selectionOutline role, its corners the
  # ones my page shows (cornerRadiiFollowingMyOutline) each grown by the ring's reach, a square corner
  # staying square. Painted by the selection outline's own painter in its own spelling
  # (Widget._drawSelectionOverlay): clipped to the damaged part of me (device pixels), at full alpha,
  # laid out in logical pixels with the origin moved to the ring's top-left, in whatever context I am
  # painted into -- the world canvas, or the buffer of the transform island I sit in, where it warps
  # with me. Its geometry is hostedSelectionRingBox, never the damage box. Its stroke half stays off:
  # the ring's outer edge lies over my own fill in the gutter, where no border runs under it.
  _paintPageSelectionRing: (aContext, clippingRectangle) ->
    [damageBox, sl, st, al, at, w, h] = @calculateKeyValues aContext, clippingRectangle
    return unless damageBox? and damageBox.isNotEmpty() and w >= 1 and h >= 1
    theme = WorldWdgt.theme
    reach = theme.pageSelectionOutlineReach
    ringBox = @hostedSelectionRingBox()
    pageBox = ringBox.insetBy reach
    radii = ((if radius > 0 then radius + reach else 0) for radius in @contents.cornerRadiiFollowingMyOutline pageBox)
    aContext.save()
    aContext.clipToRectangle al, at, w, h
    aContext.globalAlpha = 1
    aContext.useLogicalPixelsUntilRestore()
    aContext.translate ringBox.left(), ringBox.top()
    Highlight.paintRing aContext, ringBox.width(), ringBox.height(), theme.selectionOutlineWidth,
      radii, theme.selectionOutline, false
    aContext.restore()

  #: initialization

  # ONE settle around the whole rebuild via the single-mutation tier (_settleLayoutsAfter). The
  # core is non-settling: it adds the bar (whose pieces build through the bar's own non-settling
  # core) AND the content through @_addNoSettle, so nothing self-settles per add and nothing
  # re-fits the HALF-built window mid-loop -- the window's content bookkeeping rides along in
  # FrameWdgt._addNoSettle. The single settle runs AFTER the core: O(1) relayouts.
  #
  # This PUBLIC self-settler is only ever called STANDALONE (the constructor). Every rebuild path that
  # fires from inside an enclosing settle -- my content leaving me (_reactToChildRemoved)
  # -> _resetToDefaultContents -> rebuild, or _reactToChildDropped inside the drop's settle -- goes through the
  # non-settling @_buildAndConnectChildrenNoSettle directly, never this wrapper, so the wrapper never
  # re-enters a flush. The chrome the core constructs adds to ORPHANS, exempt from the flush-throw
  # (Widget._settleLayoutsAfter's orphan guard precedes the throw). (Phase 3b; window-rebuild follow-up.)
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->

    if !@bar?
      @bar = new FrameBarWdgt @
      @_addNoSettle @bar, notContent: true
    # the bar builds/keeps its pieces (label rebuilt every time, the rest
    # keep-if-exist); @closeButton is the ctor-supplied one on the first build
    # (FolderWindowWdgt injects its own), then the alias of the bar's.
    @bar._buildAndConnectPiecesNoSettle @closeButton
    # re-point the aliases at the (possibly fresh) pieces -- see the field block.
    @titlebarBackground = @bar.titlebarBackground
    @label = @bar.label
    @closeButton = @bar.closeButton
    @collapseUncollapseSwitchButton = @bar.collapseUncollapseSwitchButton

    @_createAndAddEditButton()

    @_addNoSettle @contents

    # the toolbars my kind declares for my content, each docked only while no band my content brought
    # holds it (_missingToolbarClasses; keep-if-exist like the bar pieces): a Maker's fresh payload of
    # its kind finds the Maker's own bands still docked, wherever they were moved, and one floated
    # away or emptied is docked afresh. A band a person docked is no stand-in for one, and stays
    # beside it. A plain frame declares none. Born disengaged when viewing.
    @_buildDockedToolbarsNoSettle()

    # the resize affordance the spec names: a frame that sizes to what it holds (a pop-up hugs
    # its rows) offers none. A frame is an ORPHAN while it builds -- hence free-floating, hence
    # offering the grip -- so a window always gets one and hides it while a host owns its
    # placement (HandleWdgt.updateVisibility); only a manifestation that says "none" from birth
    # goes without. The grip is the frame's own resizer (FrameGripWdgt: its look, size, inset and
    # square hit area), never the plain handle a halo puts on a widget.
    if !@resizer? and @_barSpec().resizer isnt "none"
      # Attach the resizer, then record it. @resizer stays undefined DURING its own add so the
      # `@resizer?._moveInFrontOfSiblings()` in _addNoSettle (above) is a no-op for the resizer
      # itself -- it only re-fronts the resizer when LATER content is added.
      resizer = new FrameGripWdgt
      @_addNoSettle resizer, layoutSpec: resizer.defaultLayoutSpecWhenAddedTo(@)
      @resizer = resizer

  #: title bar

  # My bar's roster follows my ATTACHMENT (a host that owns my placement owns my membership,
  # so a host-owned frame carries no close piece -- ruling C6) and my LIFETIME (a menu wears the
  # title-only strip, furniture the window strip -- ruling C4), so it is re-derived wherever either
  # can change: at every (re)parenting, at every layout-spec change -- the very seam the resize
  # handle's own visibility rides (HandleWdgt.updateVisibility, driven from Widget::_setLayoutSpec)
  # -- and at every lifetime change. It follows my COLLAPSE too, and, as a band, my thickness (a band
  # offers its collapse piece only where collapsing gives room back, _offersCollapse), which is why it
  # is also re-derived at the top of each of my arranges (_positionAndResizeChildren), the synchronous
  # re-fit a collapse or an expand runs included. Re-points the aliases at what the bar now holds (a strip that
  # changes style carries a fresh title piece and background), and schedules my strip's re-lay only
  # when the roster really moved -- a spec-less chrome child rides the freefloating skip in
  # Widget._addNoSettle's container invalidate, so no layout is reached by the add alone.
  _reDeriveBarRosterNoSettle: ->
    return unless @bar?
    return unless @bar._reDeriveRosterNoSettle()
    @titlebarBackground = @bar.titlebarBackground
    @label = @bar.label
    @closeButton = @bar.closeButton
    @collapseUncollapseSwitchButton = @bar.collapseUncollapseSwitchButton
    # the edit toggle is the one piece whose BUILD carries a mode to reflect, so the bar retires it
    # with the rest of the roster and I put it back: docking me drops it, setting me free on the
    # desktop hands it back, showing the mode my payload is in at that moment.
    @editButton = @bar.editButton
    @_createAndAddEditButton()
    # The pieces just gained or retired are not placed yet, and the flush this change belongs to
    # must place them. OFF-PASS: invalidate me -- the climb reaches whoever owns my placement, and
    # my arrange re-lays my bar. IN-PASS a climbing invalidate is the flow-rule violation
    # (Widget._invalidateLayout), so the phase-valve enqueues the one widget the change affects, my
    # bar, with no climb. The mark serves every in-pass reach: the top of my own arrange re-lays my
    # bar a few lines later and so consumes it (no extra visit); every other reach -- a HOST handing
    # me a spec mid-arrange (a stack adopting me as a cell, a frame adopting me as its content --
    # _setLayoutSpec), a lifetime change reached from an arrange -- is followed by nothing that
    # must lay my bar out in this flush: my frame may come out of the host's arrange unchanged, and
    # then no arrange of mine runs at all. The walk's next round lays my bar out at the frame I am
    # left with.
    if world?._recalculatingLayouts
      @bar._scheduleRelayoutRespectingPhase()
    else
      @_invalidateLayout()

  #: layout

  # A spec that OWNS my placement makes me host-owned, which is exactly what my bar's roster
  # (and the resize handle's visibility, in the base) turns on.
  #   THE PRINCIPLE: deriving the roster CONSTRUCTS a gained piece, and a widget constructor
  # settles — so the derive runs ONLY inside a flush. Two tiers, split by the world's own pass
  # state (the same discriminator the derive's own scheduling reads):
  #   IN-PASS — a host handing me a spec mid-arrange (a stack adopting me as a cell, a frame
  # adopting me as its content), where nothing promises that an arrange of mine follows in this
  # pass — derive NOW: the fresh piece is an orphan, so its constructor's settle is the auto-defer
  # (Widget._settleLayoutsAfter) and the derive is settle-neutral by construction; and the derive
  # enqueues my bar, so the strip it changed is laid out in this same flush
  # (_reDeriveBarRosterNoSettle).
  #   OUT-OF-PASS — a notification callback dropping my spec on a grab
  # (Widget._beforeBeingGrabbed), and every other spec change outside a flush — MARK only: a
  # callback owns no settle (layering rule [J]), and my arrange derives at its top on the flush the
  # gesture's own settle supplies. The mark is worth making only when the strip actually disagrees
  # with the spec, which is what the bar's query answers.
  _setLayoutSpec: (newLayoutSpec) ->
    super
    if world?._recalculatingLayouts
      @_reDeriveBarRosterNoSettle()
      return
    @_invalidateLayout() if @bar?._rosterDisagreesWithSpec()

  #: edit mode

  # Reflect the content's edit/view mode in the title-bar edit-mode toggle, whose knob
  # stands under the icon of the current mode (pencil = editing now, eye = viewing now);
  # the toggle owns its own look (see EditIconButtonWdgt; its inks are my look's), so
  # this just sets the mode.
  # Driven from the enable/disable state-reflection callers, not from clicks.
  showEditModeInBar: ->
      @editButton?.showEditMode()
      # my slots follow the mode: editing ENGAGES every dock (the band takes its space back and
      # is drawn again). NoSettle core -- this protocol is driven from inside the content's
      # enable/disable settle; the engagement invalidates, and that flush covers it.
      @_engageDocksNoSettle true
      @_noteMyModeToWindowsInMe()

  showViewModeInBar: ->
      @editButton?.showViewMode()
      @_engageDocksNoSettle false
      @_noteMyModeToWindowsInMe()

  # Frame-level edit-mode switch (§5.B), the cores Widget's two settling wrappers
  # (enable/disableDragsDropsAndEditing) reach by late binding: route through the PAYLOAD's
  # own core -- the payload owns the dragsDropsAndEditingEnabled flag and its core does the
  # recursive child locking/unlocking -- then flip my own bar (I am the bar owner;
  # the payload's `@parent?.show*ModeInBar?()` notify reaches me too, idempotently).
  # The Widget base core would act SHALLOWLY on @contents (one child level, no
  # payload-specific propagation) and notify only @parent. I write no flag of my
  # own: my mode is my payload's (isInEditMode), which the bar's edit toggle switches
  # without passing through me.
  _enableDragsDropsAndEditingNoSettle: ->
    @contents?._enableDragsDropsAndEditingNoSettle()
    # public-call-sanctioned: showEditModeInBar is the window-bar mode PROTOCOL, driven
    # cross-object by content widgets (`@parent?.showEditModeInBar?()`), so it stays public — and
    # it settles nothing (it marks; the settling wrapper I inherit from Widget flushes the mark)
    @showEditModeInBar()

  _disableDragsDropsAndEditingNoSettle: ->
    # a mode held fixed (alwaysInEditMode) stays on (Widget's core says the same; a program's call is
    # refused before it reaches me)
    return if @alwaysInEditMode
    @contents?._disableDragsDropsAndEditingNoSettle()
    # public-call-sanctioned: showViewModeInBar is the window-bar mode PROTOCOL, driven
    # cross-object by content widgets (`@parent?.showViewModeInBar?()`), so it stays public — and
    # it settles nothing (it marks; the settling wrapper I inherit from Widget flushes the mark)
    @showViewModeInBar()

  # My edit mode is my content's (I always have one -- a placeholder when nothing else): the
  # content holds the flag and the bar's edit toggle switches it there directly, so a copy of my own
  # would fall stale. It is what decides whether I am framed as the widget being edited when I am
  # the focus (WorldWdgt._widgetBeingEdited), whether a drop finds me reluctant, and which way my
  # toggle turns me when I am another window's content.
  isInEditMode: ->
    @contents.isInEditMode()

  _createAndAddEditButton: ->
    # public-call-sanctioned: showEditModeInBar/showViewModeInBar are the window-bar mode PROTOCOL —
    # content widgets drive them cross-object (`@parent?.showEditModeInBar?()`), so they stay public.
    # The roster carries the edit toggle exactly when the amenities are there to drive — a framed
    # CITIZEN provides them itself (its payload may be a plain Widget container, §5.B), a plain
    # frame gets them from the content it wraps — so the spec is the one home for that question.
    if ("edit" in @_barSpec().pieces) and !@editButton?
      @editButton = @bar._createAndAddEditButtonNoSettle()

      if @contents.dragsDropsAndEditingEnabled
        @showEditModeInBar()
      else
        @showViewModeInBar()

  #: layout

  # (A2a, was inherited from the stack) when THIS frame is another frame's CONTENT (a
  # window nested in a window), its spec pins canSetHeightFreely = false on top of the
  # base init -- byte-what the stack's override did.
  initialiseDefaultFrameContentLayoutSpec: ->
    super
    @_contentStackSpec.canSetHeightFreely = false

  # The re-fit chokepoint for a window (no scrollbars): re-fit chrome + content. Reached via my own
  # _reLayoutChildren (above, FrameWdgt's own -- A2a de-inherited the stack base), which dispatches straight here.
  # duringReInflation: passed true ONLY by _reactToChildUnCollapsed's synchronous re-fit -- see
  # contentsRecursivelyCanSetHeightFreely (up-edge endgame V1-d).
  _positionAndResizeChildren: (duringReInflation = false) ->

    # The roster is my spec's consequence and lands HERE, at the top of the arrange, because
    # gaining a piece CONSTRUCTS one: inside this flush the piece is an orphan and its
    # constructor's settle defers, while every other reach — a notification callback dropping my
    # spec on a grab — would open a flush of its own. The strip is laid out a few lines below, so
    # a piece gained here is placed in this same pass.
    @_reDeriveBarRosterNoSettle()

    stackHeight = 0

    if @contents? and !@contents.collapsed
      # Order-independent spec init: (re)init whenever the content's ACTIVE spec is not
      # frame-content — a fresh mount's active spec is set by _addNoSettle before this
      # deferred re-fit runs, so the common steady state skips; anything else (transient /
      # stack-flavoured / missing spec) gets a fresh FrameContentLayoutSpec and is adopted.
      if !@contents.layoutSpec?.isFrameContentActive?()
        @contents.initialiseDefaultFrameContentLayoutSpec()
        @contents._setLayoutSpec @contents._contentStackSpec

      # (U2) the first-placement ONE-SHOT is CONTENT-owned: an uncaptured spec (desiredWidth
      # unset -- fresh init above, or re-armed on content (re)mount in _addNoSettle) selects
      # the negotiation branch ONCE; captureInitialPlacement below is itself the latch. Computed
      # BEFORE the capture latches, and used by BOTH the width branch here and the height branch below.
      firstPlacement = !@contents.contentStackSpec().desiredWidth?

      if firstPlacement
        recommendedElementWidth = @_firstPlacementContentWidth @width()
        if @isFreeFloating() and @contents.contentStackSpec().preferredStartingWidth != FrameContentLayoutSpec.DONT_MIND
          # THIS_ONE_I_HAVE_NOW / an explicit px on a DESKTOP window: the WINDOW resizes
          # (hugs) to the content's width. A CONTAINER-OWNED window never self-resizes its
          # width -- the container owns it (§9.7-Q, owner-decided 2026-07-17; the predicate
          # is MY OWN layoutSpec, NOT recursivelyAttachedAsFreeFloating(), which answers for
          # the ISLAND -- a window nested in a desktop window IS recursively-freefloating).
          # ⚠ suppressing the hug ALONE (still handing the content the negotiated width) is
          # the U3-C falsified shape (plan §6): the content freezes at a width its window
          # never converges to (stale applied-vs-spec, clipped text). The sound form is the
          # PAIRED rule in _firstPlacementContentWidth: no hug AND the container-derived
          # content width, so window and content agree from birth.
          if @recursivelyAttachedAsFreeFloating()
            windowWidth = recommendedElementWidth + @_chromeWidth()
          else
            windowWidth = Math.min @width(), recommendedElementWidth + @_chromeWidth()
          @_applyExtentBase new Point windowWidth, @height()

        @contents._contentStackSpec.captureInitialPlacement @contents, @


      else
        recommendedElementWidth = @contents.contentStackSpec().getWidthInStack()

      partOfHeightUsedUp = @_chromeHeight()

      # this re-layouts each widget to fit the width.
      # Docked, I am a band: my host dictates my box (my EdgeDockLayoutSpec owns my placement), so
      # my payload's first placement negotiates nothing -- it gets, from my first arrange, what
      # every later arrange gives it, the grant _bandBoxTakenOf pictures.
      if firstPlacement and !@_myEdgeDockSpec()?
        if @contents.contentStackSpec().preferredStartingHeight == FrameContentLayoutSpec.THIS_ONE_I_HAVE_NOW
          # (U3-C) through preferredExtent, not raw height() -- see _negotiatedContentWidth
          desiredHeight = @contents.preferredExtent().y
          if !@recursivelyAttachedAsFreeFloating()
            desiredHeight = Math.min desiredHeight, @height() - partOfHeightUsedUp
          @contents._applyWidth recommendedElementWidth
          @contents._applyHeight desiredHeight
        else if @contents.contentStackSpec().preferredStartingHeight == FrameContentLayoutSpec.DONT_MIND
          @contents._applyWidth recommendedElementWidth
          desiredHeight = Math.round @height() - partOfHeightUsedUp
          @contents._applyHeight desiredHeight
        else
          # Path B: the sizing HANDS its resulting height back -- no read-back of @contents.height().
          desiredHeight = @contents._setWidthSizeHeightAccordingly recommendedElementWidth

        # (no flag clear -- captureInitialPlacement above latched the one-shot)
      else
        # Path B: take the resulting height from the sizing call, not a read-back of @contents.height().
        # The call also settles a NON-deferred tracking content (a stack) whose re-fit the width left
        # pending, so this is its FINAL height and I fit it in this pass
        # (Widget._setWidthSizeHeightAccordingly).
        desiredHeight = @contents._setWidthSizeHeightAccordingly recommendedElementWidth

        if @contentsRecursivelyCanSetHeightFreely duringReInflation
          desiredHeight = Math.round @height() - partOfHeightUsedUp
          @contents._applyHeight desiredHeight

      # contained text that has OPTED INTO FIT_BOX_TO_TEXT (a SimpleTextWdgt,
      # or any bare TextWdgt put into that mode) fits its BOX to the TEXT: it wraps
      # to the width we set generically above and its height follows the wrapped
      # content. We RESPECT the mode rather than imposing it, so the empty-window
      # placeholder — a TextWdgt that stays FIT_TEXT_TO_BOX — is left alone. Here we
      # only (re)assert soft-wrap (the actual reflow is driven by the generic
      # width-set above → the widget's own FIT_BOX_TO_TEXT _reLayoutSelf).
      if @contents.fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
        @contents.softWrap = true

      # centre the content in its REGION -- the width my chrome leaves it (my body's edges, my
      # body margin past them, a band docked on either flank), starting where a payload that
      # fills it starts (_payloadOffset), so content as wide as its region sits exactly there
      payloadOffset = @_payloadOffset()
      leftPosition = @left() + payloadOffset.x + Math.floor (@width() - @_chromeWidth() - recommendedElementWidth) / 2

      @contents._applyMoveTo new Point leftPosition, @top() + payloadOffset.y
      stackHeight += desiredHeight

    if @contents? and @contents.collapsed
      partOfHeightUsedUp = @_titlebarHeight()


    # A strip running down my SIDE spans my whole height, so my height is given, not my content's
    # sum: a band is exactly as thick as the host reserved for it, whether my payload fills it or my
    # collapsed body leaves nothing in it at all, and a window wearing its strip down its side (a
    # toolbar running left to right, _runAxis) is as tall as it was made.
    if @_barSpec().axis is "vertical"
      newHeight = @height()
    else
      newHeight = stackHeight + partOfHeightUsedUp

    @_applyExtentBase new Point @width(), newHeight

    # Collapsed, whether my grip has room on my bar depends on my width, which is final here, so here is
    # where it re-asks: every width a collapsed frame takes comes through this arrange. Nothing in my
    # layout reads the answer (_gripStripSide), so asking cannot change what this pass has placed.
    @resizer?.updateVisibility() if @contents?.collapsed

    # the title strip: hand the bar its bounds (my top strip at the FINAL width, or my leading
    # side strip at my final height -- the first-placement hug above may have just re-committed
    # them); the bar's own arrange places the pieces along whichever direction it runs.
    if @bar? and @bar.parent == @
      barBounds = new Rectangle @position()
      if @_barSpec().axis is "vertical"
        barBounds = barBounds.setBoundsWidthAndHeight @_titlebarWidth(), @height()
      else
        barBounds = barBounds.setBoundsWidthAndHeight @width(), @_titlebarHeight()
      @bar._reLayout barBounds

    # the four slots: place each side's bands in my body (_bandBoxesAt, with
    # the content height this pass just derived, so every placement is
    # pass-local -- no applied-bounds read-back). Driven SYNCHRONOUSLY via _reLayout bounds,
    # the same drive as @bar above -- a band's _reLayout applies its own
    # bounds THEN re-fits its chrome and payload, and the payload viewport in
    # turn re-fits its contents+scrollbars, so a width change that
    # re-wraps the tool grid converges IN THIS PASS. (A bare
    # _applyMoveTo/_applyExtent drive commits the viewport but re-fits
    # nothing, leaving the inner panel at a stale wrap height -- fg census
    # caught exactly that: ToolPanel 75 tall inside the 40 strip after a
    # narrow->wide window resize.)
    topDockThickness = @_topDockThickness()
    for side in FrameWdgt.DOCK_SIDES
      boxes = @_bandBoxesAt side, (@_bandThicknessesAt side), topDockThickness, stackHeight
      for band, i in @_bandsAt side
        band._reLayout boxes[i]

    # (the resizer needs no placement here: it is corner-attached — its CornerInternalLayoutSpec,
    # bottom-right at the grip's own inset past my border (FrameGripWdgt._cornerInsetFrom), which puts
    # it inside my grip strip, is applied by base _reLayout's corner tail against my final frame)
