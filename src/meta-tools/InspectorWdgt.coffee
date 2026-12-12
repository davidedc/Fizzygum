# AN INSPECTOR: one subject (inspectedObject), and one VIEW of it at a time. In an inspector browser
# (InspectorBrowserWdgt) I am one of its sequence: my subject was chosen in the inspector before me, and
# what is chosen in me goes to the one after me (InspectorBrowserWdgt.showChoice). Where I stand is my
# browser's to say: a column of its set (InspectorRowWdgt), or, shown as one text (showsOneText), its
# BODY, below its set at its full width while its setting puts the body there (bodyPlace).
#   ON NO SUBJECT (undefined, the house's one absence value: nothing a person inspects is ever
# undefined) I am a browser's EMPTY BODY, standing where its body goes while nothing shown as one text
# is chosen: my header reads "(nothing chosen)" and my one view, "Nothing", is a spring of a member
# editor's least size that paints nothing (_newEmptyPane), so I need and desire the height a member's
# body does, and the lists above me keep their height whether a member is chosen or not. I am no step
# of my browser's sequence (InspectorBrowserWdgt.inspectors): nobody chose me.
#   Top to bottom, the elements of a vertical DIVISION stack (StackLayoutEngine), so I have no layout
# of my own: my HEADER band (BandWdgt) -- my subject's name, and a plain button naming the class it is
# made by (SimpleButtonWdgt, the house's "press me"), whose press chooses that class --, my CHOOSER band
# when my subject offers more than one view, and my VIEW, which takes the rest. The views my subject
# offers are _views(), by what it holds or answers, never by its type: a member's editor (MemberEditorWdgt) when my subject is shown as one text
# (showsOneText: it answers editsAsText, as a MemberRef does), and nothing else; a VALUE of the code
# browser one list, of what it names: the packages a row per part (PackagesRef, an ObjectListWdgt), a
# package its classes (PackageRef, an ObjectListWdgt), and a category its class's members (CategoryRef,
# a MemberListWdgt); a
# class's prototype its CATEGORIES first, then its INSTANCES, where instances register, and its
# SUBCLASSES (ObjectListWdgt); anything else its MEMBERS (MemberListWdgt), first, then, a widget, its
# CHILDREN (ObjectListWdgt). HOW a member is edited is never mine
# to know: my views ask the member's reference (MemberRef.of), so an object, a class's prototype and a
# value are each shown the one way.
#   My CHOOSER is a band of toggles (LabelledToggleWdgt), one per view, the shown one ON: a press on
# another shows that view in place of mine, a press on the lit one has my view read its list again,
# and either then closes what follows me in my browser's sequence (showViewNamed). One toggle may stand
# for a CHOICE instead of a view (a class's Comment: viewsOfAClass): its press chooses a subject, shown
# after me (in my browser's body: the class's comment), my view staying as it is; it is ON exactly
# while what follows me shows that subject, as my browser tells me at its one seat
# (reflectWhatFollowsMe), so two toggles may be lit at once, my view's and the choice's. A switch
# writes no width of mine: a width a person stated stands as it is, and with none I take my natural
# width, my new view in it. Chosen in a list of objects that states their relation to its subject, I
# show the view of the title I was chosen in, when my subject offers it and it lists something (a walk
# keeps its view: _keepTheWalksViewNoSettle says how).
#   I name the choice made in me as my browser's TRAIL names that step (nameOfMyChoice): "Class
# RectangleWdgt" for my class button's, the relation my view lists and the row's label for a row of a
# list of objects that states one ("Child Rectangle 2"); a member, a value a member holds, and what a
# row of the code browser's lists chose (a package, a class, a category) name themselves, and my own
# step names itself so too (trailNameOfMySubject: "Rectangle", "Point", "color", "RectangleWdgt",
# "meta-tools").
#   A view a person takes OUT of me leaves its PLACE in me (viewsPlace): a spring of my stack that
# paints nothing (BandSpaceWdgt), 1 px each way, as a band's spring is. A division stack hands ALL
# its spare room to its cells, by their margins of most over desired, and by their desired sizes
# when no cell has a margin (StackLayoutEngine, its third regime): with my pinned header my only
# cell, my header would stretch down my whole height. The place takes my spare height as my view
# did, and claims none of my width, so my natural width is then my bands'.
#   MY WIDTH IN A SET is my own answer (getDesiredDim, getMaxDim), never my division box's: my
# NATURAL width, what my cells desire (my header's, my chooser's, my view's), or the width a person
# STATED (statedWidth) by dragging the column divider on my right, never below my least; and as my
# most width that same width, unless my set says I take its spare room (InspectorRowWdgt.takesMySlack:
# its last column does).
#   My header opens with a SPLIT BUTTON (SplitGripWdgt) exactly while a divider stands before me
# (InspectorDividerWdgt): in my set, the column divider on my left, which sizes the column before me;
# above me as my browser's body, the divider between my browser's set and me, which sizes the strip of
# lists above me. The button is the touch-sized control of that divider, a tab joined to it, along its
# axis (across beside a column divider, turned a quarter under the body's), the two of them painted as
# one piece, a drag on either sizing what that divider sizes. The button is DERIVED from where I stand,
# never told: my row reconciles it at every choice (an inspector a choice adds among them) and whenever
# a child leaves the row, and my browser reconciles its body's at every choice and whenever a child
# leaves the browser (_reconcileSplitGripNoSettle, which also introduces the button to that splitter)
# -- a widget a person attaches is no moment of its own, and waits for the next of those -- and so do
# a copy of me and a restore of me, which can stand in no row. A button a person took out of my header
# comes back at my holder's next reconcile.
#   In a row, or as my browser's body, I paint nothing: my bands paint their rules, and my browser
# paints the body under all of us (inspectorBodyFill). Picked out of it I paint that body myself, and
# my views stand on it either way (InspectorBodyAppearance, laysTheInspectorBodyUnderItsParts).
class InspectorWdgt extends Widget

  # the object I am a view OF, and deliberately not called `target`: `@target` elsewhere means
  # information flow (a dataflow consumer, a dispatch receiver) or a tracked reference edge, and
  # reading one as the other is the hazard this name exists to remove. My FIRST own field, assigned
  # before my base constructor writes any other, so every walk of me meets it first (a save's
  # refusal names the path it took: `(InspectorWdgt#N) → .inspectedObject`). Written again only where a
  # value I show follows its rename, the same thing under its new name (_codeChangedNoSettle).
  inspectedObject: undefined

  # my header band, its title (my subject's name) and its class button (undefined while my subject
  # stands below no class of its own: _classAbove), each built once, with me
  header: undefined
  headerTitle: undefined
  classButton: undefined
  # the widget showing my subject: a member editor, a member list or an object list
  view: undefined
  # my CHOOSER band and its toggles, in the order of _views(), each pressing showViewNamed with its
  # view's title as its argument; undefined while my subject offers one view only
  chooser: undefined
  viewToggles: undefined
  # the title of the view I show (a title of _views()): my chooser shows it ON
  shownViewTitle: undefined
  # the SPLIT BUTTON I built to lead my header (a SplitGripWdgt), or undefined while I have none. What
  # my header shows is read off my header, never remembered: my button shows exactly while it stands
  # in my header BEFORE my title (_showsMySplitGrip). One a person took out (picked up, destroyed) or
  # put back after my title is theirs: my reconcile lets go of it, leaving the widget where it stands,
  # and leads my header afresh.
  splitGrip: undefined
  # the PLACE my view left in me (my header says why): built once, as my view leaves me
  # (_reactToChildRemoved), and gone at the next switch, which ends with a view standing in me
  # (_removeMyPlaceNoSettle); undefined while my view has not left me since
  viewsPlace: undefined
  # am I being destroyed as a whole (_fullDestroyNoSettle)? Then my view leaving me is my teardown,
  # and no place is kept for it (as my row's flag, InspectorRowWdgt)
  _beingFullDestroyed: undefined
  # THE WIDTH A PERSON STATED for me, in whole px, or undefined: my natural width then, what my cells
  # desire (getDesiredDim). Written only by a drag of the column divider on my right, or of its split
  # button (_setStatedSizeDeferredSettle). Mine for my whole life, a person's choice nothing derives, so
  # a copy and a save carry it, and a switch of my view, a reload and a "Pick up" out of my set leave it
  # as it is.
  statedWidth: undefined

  # IS `subject` A VALUE OF THE TOOL -- a member (MemberRef), the packages (PackagesRef), a package
  # (PackageRef), a category of a class (CategoryRef), a class's comment (ClassCommentRef)? The ONE
  # answer, which every question of the values' protocol is asked behind -- editsAsText, sameSubjectAs,
  # partsNeededToShowMe and each value's question of its own kind (namesPackage, namesCategory, ...) --
  # in my views, the object lists, my browser and the values themselves. A value answers sameSubjectAs,
  # the question every value answers by its own kind; but its CLASS'S PROTOTYPE answers every method of
  # the protocol too, since they are prototype methods, and a class's prototype is a CLASS
  # (isAClassPrototype), asked first: it shows its categories, its comment and its subclasses as every
  # class's prototype does, and is never read as a value of its class, which would build an editor on no
  # holder, list the parts of no package, or await a part named undefined.
  @isAValueOfTheTool: (subject) ->
    !isAClassPrototype(subject) and subject?.sameSubjectAs?

  # IS `subject` A SUBJECT OF THE CLASS `klass`: the class itself, its prototype, or a value of the tool
  # (isAValueOfTheTool) whose holder is either -- a member of it, a category of it, its comment; the
  # packages and a package hold none. The one statement of what a tool on a class shows, which every tool
  # asks of its own subject (standsOnTheClass: an inspector, a member list, an object list, a member's
  # editor), so a Remove of a class made here destroys every tool on it before it forgets the class
  # (InspectorBrowserWdgt.destroyEveryToolOn, asked by PackageRef.removeClass). A query.
  @isASubjectOfTheClass: (subject, klass) ->
    held = if InspectorWdgt.isAValueOfTheTool(subject) then subject.holder else subject
    held? and klass? and (held is klass or held is klass.prototype)

  # THE PARTS `subject` NEEDS IN BEFORE IT IS SHOWN, of those this artifact ships: what a VALUE of the
  # tool names (isAValueOfTheTool, then its partsNeededToShowMe: a package its own part, whose classes
  # the source vault holds only once that part is in), each one world.parts.isAvailable answers for --
  # a part this artifact never shipped can never arrive, so it is no wait, and its package rightly lists
  # nothing -- else none. Asked where a person's gesture brings a package into a browser: a press on its
  # row (ObjectListWdgt.chooseRow) and the opener of a browser on it (Widget.spawnInspector: "Open
  # in a new inspector" on that row), each showing it once they are in (PartsRegistry.whenAllLoaded:
  # inline where they are, as every part is on the suite's pages). A file that holds a browser on a
  # package loads its part before it is restored (PackageRef.partsNeededByARecord, which the file doors'
  # pre-scan asks: Deserializer.loadWhatItNeeds).
  @partsNeededToShow: (subject) ->
    return []  unless InspectorWdgt.isAValueOfTheTool subject
    (part for part in (subject.partsNeededToShowMe?() ? []) when world.parts.isAvailable part)

  #: initialization

  # The subject is my identity, my one positional parameter (undefined for an empty body: my header
  # says what I am then). I open on my first view; a walk that keeps its view shows another once my
  # browser stands me in its sequence (_keepTheWalksViewNoSettle). A copy and a save of me run no
  # constructor: each shows the view I was copied or saved showing (shownViewTitle, carried).
  #   MY OWN DIVISION BOX, which my set adds me by, is no input to my width in a set (my header says
  # what is), and its least and desired sizes are no input while I have cells: it is the plain box
  # every part of the tool wears, least and desired 1 x 1, with a spacer's spreadability, because
  # out of a set only a division stack I stand in as a cell reads my most size -- my browser's, as its
  # body below, and one a person puts me in (an "Edit layout" slot); on the desktop, where a "Pick up"
  # puts me, none does -- and there I take that stack's spare room as each view of mine takes the spare
  # room of my own stack: a body takes all the height its browser's strip of lists and divider leave.
  constructor: (@inspectedObject) ->
    super()
    @appearance = new InspectorBodyAppearance @
    @_buildAndConnectChildren()
    @setMinAndMaxBoundsAndSpreadability (new Point 1, 1), (new Point 1, 1), DivisionStackLayoutSpec.SPREADABILITY_SPACERS

  #: drawing

  # I lay the inspector's body under my views: the browser I stand in paints it under me -- as a column
  # of its set, whose row lays it under me too, or as its body below the set, a cell of the browser
  # itself -- and standing in neither I paint it myself (InspectorBodyAppearance), so a view of mine
  # paints none of its own.
  laysTheInspectorBodyUnderItsParts: -> true

  # MY SHADOW IS THE BODY'S BOX, my parts' silhouettes left out (my views' with them), while I paint the
  # body (InspectorBodyAppearance.castsOnlyTheBody says when, and its header why); otherwise my base's
  # pass.
  _fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow: (aContext, clippingRectangle, appliedShadow) ->
    if @appearance.castsOnlyTheBody appliedShadow
      @paintIntoAreaOrBlitFromBackBuffer aContext, clippingRectangle, appliedShadow
    else
      super

  #: layout

  # MY DESIRED SIZE: my natural one, what my cells desire (my base's, which the stack derives), but
  # across, while a person stated my width (statedWidth), that width, never below my least. Read by
  # the division arrange of whatever holds me and by my set's measure
  # (InspectorRowWdgt.scrolledContentMeasure). Collapsed, I desire nothing, stated or not (my base's
  # answer).
  getDesiredDim: ->
    natural = super()
    return natural  unless @statedWidth? and !@isInCollapsedSubtree()
    new Point (Math.max @getMinDim().x, @statedWidth), natural.y

  # MY MOST SIZE. Across: my desired width, unless my holder says I take its spare room
  # (InspectorRowWdgt.takesMySlack: my set's last column does), and then a spacer's most over that
  # width (DivisionStackLayoutSpec.maxFor, the house's spreadability arithmetic), so my set's division
  # arrange hands me all the room beyond its cells' own widths. My holder is asked each time, never
  # remembered: a choice or a "Pick up" that leaves another column last moves the spare room to it.
  # Standing in a holder that answers no such question, my base's answer (my box's most width, at
  # least my desired: my constructor says where that is read). Down: always my base's.
  getMaxDim: ->
    most = super()
    takesTheSlack = @parent?.takesMySlack? @
    return most  unless takesTheSlack?
    desiredWidth = @getDesiredDim().x
    width = if takesTheSlack then DivisionStackLayoutSpec.maxFor desiredWidth, DivisionStackLayoutSpec.SPREADABILITY_SPACERS else desiredWidth
    new Point width, most.y

  # MY SIZE STATED, as a column: my width, by a drag-move STREAM, the column divider on my right being
  # dragged, or its split button (InspectorDividerWdgt.nonFloatDragging, SplitGripWdgt.nonFloatDragging:
  # the stream handlers check-layering [O] lets call a *DeferredSettle entrypoint). The one write every
  # cell a divider sizes answers (the strip of lists answers it too: InspectorRowViewportWdgt), so the
  # two handlers write a column and the strip alike. An entrypoint of the private deferred-settle family
  # Widget._setMaxDimDeferredSettle heads: my core's effect, its layout flush riding the one end-of-cycle
  # settle (world.deferredSettlingEnabled off: settled at each call), both branches reaching the core
  # directly.
  _setStatedSizeDeferredSettle: (width) ->
    if world?.deferredSettlingEnabled
      @_deferredSettleDeclare => @_setStatedSizeNoSettle width
    else
      @_settleLayoutsAfter => @_setStatedSizeNoSettle width

  # My stated width written (statedWidth), and my layout invalidated, which climbs to my set, whose
  # measure reads my desired width. Settles nothing. Nothing to do when that width is stated already.
  _setStatedSizeNoSettle: (width) ->
    return if width is @statedWidth
    @statedWidth = width
    @_invalidateLayout()

  # MY WIDTH STATED BY A CALL, as a drag of the divider on my right states it: `width` through that drag's
  # own clamp (InspectorDividerWdgt.statableSize: a whole px, never below my least), written by my core and
  # settled. Answers the width stated, or undefined where none can be. A width that is no number is a
  # program's mistake, an Error. The scripting-API call on a split (the two-mode plan's Phase 9, gap 8),
  # and the one a drag's script twin states its size by (MacroToolkit._splitByScript).
  # thin-wrap-exempt: a program's scripting-API call -- it checks the width it is handed and takes it through the
  # drag's clamp, then answers what it stated; the core takes a width a drag's solve has clamped already, as the drag
  # streams hand it one
  # scripting API
  setStatedSize: (width) ->
    unless typeof width is "number" and isFinite width
      throw new Error "setStatedSize: a width is a number of pixels, not #{width}"
    stated = InspectorDividerWdgt.statableSize @, 'x', width
    @_settleLayoutsAfter (=> @_setStatedSizeNoSettle stated)  if stated?
    stated

  #: initialization

  # Build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns
  # settled): my header, my chooser when my subject offers more than one view, then my first view, put
  # in me as a switch puts a view (_replaceViewNoSettle: nothing shows a view in me yet, so it goes
  # after my bands). My build opens on my first view alone: the view a walk keeps is my switch's to
  # show, once I stand in my browser (_keepTheWalksViewNoSettle), so a view of it that cannot be built
  # leaves me whole there, showing my first, never throwing out of my constructor with me half built,
  # registered and held by nothing.
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->
    @_buildHeaderNoSettle()
    views = @_views()
    @_buildChooserNoSettle views  if views.length > 1
    @_replaceViewNoSettle views[0]
    @_reflectViewOnToggles()

  #: views

  # A WALK KEEPS ITS VIEW: chosen in a view of the inspector before me that lists objects, I show the
  # view of that title in place of my first (`title`: InspectorWdgt.titleOfMyChoice, asked of that
  # inspector, undefined for any other choice), when my subject offers it. My browser asks it once I
  # stand in its sequence, last in the choice that placed me (InspectorBrowserWdgt._showNextToNoSettle),
  # and it goes through my SWITCH (_showViewNoSettle), the path a person's press on that view's toggle
  # takes: a view that cannot be built leaves my first in its place, and its error goes on, out of the
  # choice, to be told as any thrown gesture is (the world's input catch: the console's INPUT_ERROR line,
  # the error log opened on it). When the view it shows LISTS NOTHING (ObjectListWdgt.listsNothing), my
  # first takes its place again, the same way: only a list built from my subject knows it is empty. So
  # a subclass chosen in Subclasses shows its own Subclasses, a child chosen in Children its Children,
  # either one holding none its first view (a class's Categories, a widget's Members), and an instance
  # chosen in Instances its Members (a widget offers no Instances). Where a walk shows another view, my
  # first is built and then replaced: the price of a switch that can fail and leave me whole. A core: my
  # browser's choice runs it inside its own settle.
  _keepTheWalksViewNoSettle: (title) ->
    return unless title? and title isnt @shownViewTitle and @_viewRowTitled(title)?
    @_showViewNoSettle title
    @_showViewNoSettle @_views()[0][0]  if @view.listsNothing?()
    return

  # THE VIEWS MY SUBJECT OFFERS: a hand-kept TABLE, in my chooser's order, one row per view: its TITLE
  # (the face of its toggle, and the name a switch asks for), the name of my method that BUILDS it,
  # and, for a list of objects, the name of the DERIVATION that list lists (one of ObjectListWdgt's) and
  # the RELATION its objects stand in to my subject, the singular of the title, in sentence case: the
  # word my browser's trail names a choice in that list by (nameOfMyChoice: "Child Rectangle 2").
  # A row that names NO builder is a CHOICE, not a view: its third item names my method that answers
  # the SUBJECT a press on its toggle chooses (_subjectChosenBy), shown after me, never in me.
  # Which rows my subject gets is asked of what it holds or answers, never of its type.
  #   No subject (an empty body) offers NOTHING, an empty pane (_newEmptyPane).
  #   A class's prototype (isAClassPrototype) offers its CLASS'S views (viewsOfAClass), asked before any
  #   question of a value: a value class's prototype answers the values' protocol too, and is a class.
  #   A subject shown as one text (showsOneText: a member, a class's comment) offers its SOURCE alone,
  #   in a member's editor.
  #   A VALUE of the code browser (isAValueOfTheTool) offers ONE list, asked by the question of its own
  #   kind it answers (each value's sameSubjectAs asks the same): the packages (namesThePackages:
  #   PackagesRef) one row per PACKAGE, a package (namesPackage: PackageRef) its CLASSES, and a category
  #   (namesCategory: CategoryRef) its MEMBERS, in a member list on its class (_newCategoryMemberList).
  #   None of these rows states a relation: a row of such a list names its value itself, so my browser's
  #   trail names the step chosen there by its subject, and no walk keeps the view.
  #   Anything else offers its MEMBERS first, then CHILDREN -- a widget: it holds a children array and
  #   answers the parts copies and saves carry (childrenCarriedByCopiesAndSaves); a plain object holding
  #   one answers no such parts.
  #   The table's names are strings, held true both ways: the dead-method gate (check-dead-methods.js)
  # reads a string that is a whole method name as a reference to that method, so a builder or a
  # derivation no row names reads dead and fails the build; and a row naming a method that is not
  # there throws as its view is built (the tests that press each toggle are named on its row).
  _views: ->
    s = @inspectedObject
    return [["Nothing", "_newEmptyPane"]]  unless s?
    return InspectorWdgt.viewsOfAClass s  if isAClassPrototype s
    return [["Source", "_newMemberEditor"]]  if @showsOneText()
    if InspectorWdgt.isAValueOfTheTool s
      # hand-list-sanctioned: a view's title, its builder and its derivation; a stale name throws as the
      # view is built, an unnamed method reads dead (check-dead-methods.js)
      return [["Packages", "_newObjectList", "_packagesOfMySubject"]]  if s.namesThePackages?() is true
      # hand-list-sanctioned: a view's title, its builder and its derivation; a stale name throws as the
      # view is built, an unnamed method reads dead (check-dead-methods.js)
      return [["Classes", "_newObjectList", "_classesOfMySubject"]]  if s.namesPackage?
      return [["Members", "_newCategoryMemberList"]]  if s.namesCategory?
    views = [["Members", "_newMemberList"]]
    # hand-list-sanctioned: a view's title, its builder, its derivation and its relation; a stale name
    # throws at this toggle's press (SystemTest_macroInspectorChildrenViewWalksTheWidgetTree), an
    # unnamed method reads dead (check-dead-methods.js)
    views.push ["Children", "_newObjectList", "_childrenOfMySubject", "Child"]  if Array.isArray(s.children) and s.childrenCarriedByCopiesAndSaves?
    views

  # A CLASS'S VIEWS, `prototype` a class's prototype, the rows of my views' table (_views says what a row
  # holds) for an inspector on it, in its chooser's order -- a question of my class, so the code browser
  # reads the views a class's column offers before one stands (InspectorBrowserWdgt._codePathWidth: its
  # chooser's width), from these rows, never from a copy of them:
  #   CATEGORIES -- the class's method categories, "all" first, "scripting API" next where the class marks a
  #     call (ObjectListWdgt._categoriesOfMySubject: a CategoryRef each, chosen to show that category's members
  #     in the inspector after me);
  #   COMMENT -- a CHOICE row (it names no builder): a press on its toggle chooses the class's comment
  #     (_classCommentOfMySubject: a ClassCommentRef, shown as one text, in my browser's body), switching
  #     no view of mine, so my view stays the one shown and lit (showViewNamed);
  #   INSTANCES -- where the class's instances register (registerThisInstance): only a widget class's
  #     do, so no other class offers a list that could only stay empty;
  #   SUBCLASSES -- any class's.
  # A class's prototype reads no children array, so it offers no Children, and its members are what
  # its "all" category lists.
  @viewsOfAClass: (prototype) ->
    # hand-list-sanctioned: a view's title, its builder and its derivation; a stale name throws as the
    # view is built, an unnamed method reads dead (check-dead-methods.js)
    views = [["Categories", "_newObjectList", "_categoriesOfMySubject"]]
    views.push ["Comment", undefined, "_classCommentOfMySubject"]
    # hand-list-sanctioned: a view's title, its builder, its derivation and its relation; a stale
    # name throws at this toggle's press (SystemTest_macroInspectorClassViewsListInstancesAndSubclasses),
    # an unnamed method reads dead (check-dead-methods.js)
    views.push ["Instances", "_newObjectList", "_instancesOfMySubject", "Instance"]  if prototype.registerThisInstance?
    # hand-list-sanctioned: a view's title, its builder, its derivation and its relation; a stale
    # name throws at this toggle's press (SystemTest_macroInspectorClassViewsListInstancesAndSubclasses),
    # an unnamed method reads dead (check-dead-methods.js)
    views.push ["Subclasses", "_newObjectList", "_subclassesOfMySubject", "Subclass"]
    views

  # THE ROW OF MY VIEWS' TABLE TITLED `title`, or undefined: the view a switch shows (_showViewNoSettle),
  # and whether my subject offers the view a walk keeps (_keepTheWalksViewNoSettle)
  _viewRowTitled: (title) ->
    (each for each in @_views() when each[0] is title)[0]

  # THE RELATION THE OBJECTS MY SHOWN VIEW LISTS stand in to my subject (its row's fourth item: "Child",
  # "Instance", "Subclass"), or undefined while my view lists none
  _relationOfMyView: ->
    @_viewRowTitled(@shownViewTitle)?[3]

  # Does the row of my views' table titled `title` stand for a CHOICE, not a view? It names no builder
  # (_views: a class's Comment). Read by my toggles' press (showViewNamed) and by their reflections: a
  # view's toggle shows my view (_reflectViewOnToggles), a choice's what follows me
  # (reflectWhatFollowsMe).
  _isAChoice: (title) ->
    (row = @_viewRowTitled title)? and !row[1]?

  # THE SUBJECT the choice row titled `title` chooses, made afresh by the method its third item names (a
  # class's comment: _classCommentOfMySubject), or undefined for a title no choice row holds
  _subjectChosenBy: (title) ->
    @[@_viewRowTitled(title)[2]]()  if @_isAChoice title

  #: testing

  # IS MY SUBJECT SHOWN AS ONE TEXT -- am I a BODY? It is a value of the tool (isAValueOfTheTool: never
  # a class's prototype, which answers editsAsText too) that answers editsAsText (a member: MemberRef; a
  # class's comment: ClassCommentRef). The one question that decides what such a subject offers (_views:
  # its source alone), and where my browser stands me (its body's place:
  # InspectorBrowserWdgt._placeNoSettle), asked of me, never of my subject, by my browser.
  showsOneText: ->
    InspectorWdgt.isAValueOfTheTool(@inspectedObject) and @inspectedObject.editsAsText?() is true

  #: views

  # MY VIEWS' BUILDERS, named by my views' table (_views) and each handed a row's derivation name,
  # which only a list of objects takes.
  #   An EMPTY PANE, for no subject: a spring of my stack (BandSpaceWdgt) that paints nothing, its
  # least height and its desired size a member editor's least (inspectorEditorLeastWidth wide, a footer
  # band tall: MemberEditorWdgt's box), so as an empty body I need and desire what a member's body does,
  # and my browser's division stack hands its other cells the same height either way, in every regime.
  _newEmptyPane: ->
    theme = WorldWdgt.theme
    new BandSpaceWdgt theme.inspectorEditorLeastWidth, theme.footerBandHeight, springs: true

  _newMemberEditor: ->
    new MemberEditorWdgt @inspectedObject

  _newMemberList: ->
    new MemberListWdgt @inspectedObject

  # A CATEGORY'S MEMBERS, my subject a category of a class (CategoryRef): a member list on the class's
  # prototype it names (its holder), so a member chosen there is the class's (MemberRef.of), listing the
  # METHODS of that category (MemberListWdgt's opts.category: the category's name), the class's
  # scripting-API calls for "scripting API" (CategoryRef.SCRIPTING_API_ROW), or, for "all" (no name), every
  # member, as a class's member list lists them.
  _newCategoryMemberList: ->
    new MemberListWdgt @inspectedObject.holder, category: @inspectedObject.name

  # a LIST OF OBJECTS my subject holds in one way: the ones `derivationName` (an ObjectListWdgt method,
  # named by a row of my views' table) lists
  _newObjectList: (derivationName) ->
    new ObjectListWdgt @inspectedObject, derivationName

  #: initialization

  # MY CHOOSER BAND, a band of toggles written as a member list's toggles band is
  # (BandWdgt.toggleBandItems: toggleBandInset in, the toggles toggleBandGap apart, a spring,
  # toggleBandInset again), one toggle per view (its face and its argument the view's title, its action
  # showViewNamed), at toggleBandHeight, its rule along its bottom. The toggles are shown my view
  # (_reflectViewOnToggles) once it exists.
  _buildChooserNoSettle: (views) ->
    theme = WorldWdgt.theme
    @viewToggles = for view in views
      new LabelledToggleWdgt target: @, action: "showViewNamed", arg1: view[0], face: view[0]
    @chooser = new BandWdgt theme.toggleBandHeight, (BandWdgt.toggleBandItems @viewToggles), rule: "bottom"
    @_addNoSettle @chooser, layoutSpec: @chooser.divisionBox('y')

  #: views

  # My chooser shows my view: the toggle of the view I show ON, every other view's OFF. My build and
  # every switch end here, and nothing else sets a view's toggle of mine, so a toggle and my view cannot
  # disagree. A CHOICE's toggle (_isAChoice) shows what follows me, never my view, and only my browser
  # sets it (reflectWhatFollowsMe): built OFF, as nothing follows a fresh inspector.
  _reflectViewOnToggles: ->
    for toggle in (@viewToggles ? []) when !@_isAChoice toggle.argumentToAction1
      toggle.setOn (toggle.argumentToAction1 is @shownViewTitle)
    return

  # A TOGGLE OF MY CHOOSER PRESSED (slot 3 is its argument, the view's title; slots 1 and 2, the toggle
  # and its subject, carry nothing I need).
  #   A CHOICE's toggle (_isAChoice: a class's Comment) chooses its subject (_subjectChosenBy), as a press
  # on a row of my view chooses one: what follows me shows it (InspectorBrowserWdgt.showChoice: a class's
  # comment in my browser's body), everything after me going, and my view stays as it stands, still my
  # shown one, its toggle still lit. My view drops its own choice first, as my class button's press has
  # it drop it (chooseMyClass): what follows me shows that choice no more.
  #   A view's toggle: my SWITCH to that view (_switchToView).
  showViewNamed: (ignored, ignored2, title) ->
    if @_isAChoice title
      @view?.clearChoice?()
      InspectorBrowserWdgt.showChoice @, @_subjectChosenBy title
    else
      @_switchToView title
    return

  # MY FIRST VIEW SHOWN -- the one that lists my subject's members: a widget's or an object's Members, a
  # class's Categories (my views' table's first row, _views) -- as a press on its toggle shows it
  # (_switchToView), while another stands in me in its place (a widget's Children, a class's Instances
  # or Subclasses) or none does (a person took it out), and what followed me goes. Nothing while it is
  # the view standing in me already. A call that asks for the view by what it lists, with none of a
  # toggle's four slots to fill: the browser's walk to a member goes through it
  # (InspectorBrowserWdgt._chooseMemberThrough), its find's walks among them, while its find READS my
  # members with no switch (InspectorBrowserWdgt._foundAmongMembers).
  showMyFirstView: ->
    title = @_views()[0][0]
    @_switchToView title  unless title is @shownViewTitle and @_myViewStandsInMe()
    return

  # MY SWITCH TO THE VIEW TITLED `title`: that view in place of mine, or, the lit one asked for, my
  # view's list read again, in ONE settle (_showViewNoSettle); then, after that settle, what followed me
  # goes, as after any choice of no subject in me (InspectorBrowserWdgt.showChoice) -- after a switch
  # that threw too, which leaves me showing my first view (_showViewNoSettle says how): the browser's
  # settle then lays that out before the error goes on. A view toggle's press (showViewNamed), and my
  # first view asked for by a call (showMyFirstView).
  _switchToView: (title) ->
    try
      @_settleLayoutsAfter => @_showViewNoSettle title
    finally
      InspectorBrowserWdgt.showChoice @, undefined
    return

  # DOES MY VIEW STAND IN ME? It does while a child of mine holds it: my view itself, or a transform
  # island that wraps it in place, having taken its slot and its spec (_childHoldingMyView). The one
  # question the switch, the departure of a child (_reactToChildRemoved) and showsSubject ask.
  _myViewStandsInMe: ->
    @_childHoldingMyView()?

  # THE CHILD OF MINE THAT HOLDS MY VIEW -- my view, or the island wrapping it in place -- or undefined
  # while my view stands in no child of mine (a person took it out) or I have none (inside a switch).
  _childHoldingMyView: ->
    return undefined unless @view?
    (each for each in @children when each.isAncestorOf @view)[0]

  # WHERE A VIEW OR ITS PLACE GOES when nothing shows my view in me: right after my chooser, else right
  # after my header, else first -- the last of my bands that is still mine.
  _indexAfterMyBands: ->
    after = if @chooser?.parent is @ then @chooser else @header
    @children.indexOf(after) + 1

  # THE SWITCH, cores only, in this order and for these reasons:
  #   the LIT toggle, while my view stands in me: a place left standing beside it (my view came back to
  #   me) goes first, then my view reads its list again (_rereadNoSettle: a member list re-filters,
  #   keeping its filters; an object list derives its list again);
  #   any other toggle, or the lit one while my view stands in no child of mine: the view put in me
  #   afresh (_replaceViewNoSettle): what shows my view in me goes first, my view let go of BEFORE it
  #   goes, and the fresh view is built only THEN;
  #   and my chooser shown the view.
  #   A VIEW THAT CANNOT BE BUILT LEAVES ME WHOLE. Building or re-reading a view can throw (a derivation
  #   meeting a listed widget whose injected colloquialName answers no string), and by then what it
  #   replaces is gone. So on a throw I show my FIRST view (_views' first row), put in me the same way,
  #   my title and my toggles naming it, and the error goes on, to be told as any thrown gesture is (the
  #   world's input catch: the console's INPUT_ERROR line, the error log opened on it). If the view that
  #   threw IS my first, nothing more is tried, and the error goes on as it is.
  #   No width of mine is written: a width a person stated (statedWidth) stands, and with none I take
  #   my natural width, the fresh view in it.
  #   A title no row of my table holds, and a CHOICE row (it names no builder: a class's Comment, which
  #   a press chooses instead, showViewNamed), show no view: nothing changes in me.
  _showViewNoSettle: (title) ->
    rereads = title is @shownViewTitle and @_myViewStandsInMe()
    row = @_viewRowTitled title
    return unless rereads or row?[1]?
    try
      if rereads
        @_removeMyPlaceNoSettle()
        @view._rereadNoSettle()
      else
        @_replaceViewNoSettle row
    catch error
      first = @_views()[0]
      throw error  if title is first[0]
      @_replaceViewNoSettle first
      @_reflectViewOnToggles()
      throw error
    @_reflectViewOnToggles()

  # A VIEW PUT IN ME, the view of `row` (a row of my views' table): what shows my view in me goes first
  # (_removeWhatShowsMyViewNoSettle, which answers where it stood), and only THEN is the fresh view
  # built, and added there: a view derives its list as it is built (ObjectListWdgt), and a list
  # derived while what it replaces stands lists that too (a class's instances include the old view's
  # own parts), though it is destroyed a moment later. The fresh view is my view, and its title the
  # one I show. A row's relation, its fourth item, builds nothing (_relationOfMyView reads it).
  _replaceViewNoSettle: (row) ->
    [title, builder, derivationName] = row
    at = @_removeWhatShowsMyViewNoSettle()
    @view = @[builder] derivationName
    @shownViewTitle = title
    @_addNoSettle @view, atIndex: at, layoutSpec: @view.divisionBox('y')
    return

  # WHAT SHOWS MY VIEW IN ME GOES, and where it stood is answered: the child of mine that holds my view
  # (_childHoldingMyView) and my place, whichever of them stand in me, each destroyed -- a view a person
  # took out of me is theirs, and stays where they put it, and so does anything of theirs that stands
  # anywhere else -- and the place answered is where the first of them stood in me, else right after my
  # bands (_indexAfterMyBands). I let go of my view and of my place BEFORE either goes, so neither
  # departure, heard in _reactToChildRemoved, is my view's: neither builds a place.
  _removeWhatShowsMyViewNoSettle: ->
    holder = @_childHoldingMyView()
    first = (each for each in @children when each is holder or each is @viewsPlace)[0]
    at = if first? then @children.indexOf(first) else @_indexAfterMyBands()
    @view = undefined
    @_removeMyPlaceNoSettle()
    holder?._fullDestroyNoSettle()
    at

  # MY PLACE GOES: destroyed while it stands in me, and forgotten either way (a person may have taken it
  # out or destroyed it). Asked whenever my view comes to stand in me, which a place stands for the lack of.
  _removeMyPlaceNoSettle: ->
    place = @viewsPlace
    @viewsPlace = undefined
    place._fullDestroyNoSettle()  if place?.parent is @
    return

  #: initialization

  # MY HEADER BAND: inspectorHeaderInset in, my title, my CLASS BUTTON when my subject has a class
  # above it, and inspectorHeaderInset again; its rule along its bottom. It opens with no split button:
  # my holder's reconcile gives me one where a splitter stands before me.
  #   My class button is the house's plain button (SimpleButtonWdgt: "a bordered rounded rectangle
  # means press me", visual-design-system §4.3), the class's name as its face -- data, as it is -- and
  # chooseMyClass as its action, which asks _classAbove when it is pressed, so the button holds no
  # class. It looks like nothing that is ON: the class is a thing to go to, not a state my header is in.
  # buttonHeight tall (36) in my header, a chrome target's height (44), centred down it: the 44 rule's
  # smaller control in a row at least 44 tall (§4.2).
  #   My TITLE is my subject's name, one line of fonts.buttonLabel in inspectorHeaderTitle, a text
  # that GIVES WAY (BandWdgt's `gives` item): it is my header's spring, so its box takes all the width
  # my header's other pieces leave, running up to my class button, and my class button stands at my
  # header's right. Its text is cropped with "…" where that box is narrower than it, and stands at the
  # box's start where the box is wider. My header's least and desired widths are its other pieces' and
  # the few px the title's box can shrink to, the same whatever the name: a long name widens no window,
  # and holds no split beside me where it stands.
  _buildHeaderNoSettle: ->
    theme = WorldWdgt.theme
    @headerTitle = new StringWdgt (String @_subjectName()), fontRole: theme.fonts.buttonLabel, color: theme.inspectorHeaderTitle
    items = [theme.inspectorHeaderInset, {gives: @headerTitle}]
    if (classLink = @_classAbove())?
      @classButton = new SimpleButtonWdgt target: @, action: "chooseMyClass", face: classLink.constructor.name
      items.push @classButton
    items.push theme.inspectorHeaderInset
    @header = new BandWdgt theme.inspectorHeaderHeight, items, rule: "bottom"
    @_addNoSettle @header, layoutSpec: @header.divisionBox('y')

  #: testing

  # Do I show `subject`? It is my subject, or -- a value chosen again, made again as a new one (a
  # member's reference, a package, a category) -- my subject is a value of the tool
  # (isAValueOfTheTool: never a class's prototype, which answers the question too) naming the same thing
  # (sameSubjectAs, which every value of the tool answers by its own kind: MemberRef.sameSubjectAs); and
  # my view stands in me to show it (_myViewStandsInMe: itself, or wrapped in place). A view a person
  # took out of me shows my subject elsewhere, and I am left a header over its empty place: I show no
  # subject then, so a choice of it replaces me with a fresh inspector, as a choice of another subject
  # does, rather than reloading a view I do not hold.
  showsSubject: (subject) ->
    return false unless @_myViewStandsInMe()
    subject is @inspectedObject or (InspectorWdgt.isAValueOfTheTool(@inspectedObject) and @inspectedObject.sameSubjectAs(subject) is true)

  # DO I STAND ON THE CLASS `klass`: is my subject the class, its prototype, or a member, a category or
  # the comment of it (isASubjectOfTheClass)? Asked of every live widget before a class made here is
  # removed, which destroys each that does, my browser's steps from the first on the class
  # (InspectorBrowserWdgt.destroyEveryToolOn, asked by PackageRef.removeClass). An empty body, on no
  # subject, stands on none.
  standsOnTheClass: (klass) ->
    InspectorWdgt.isASubjectOfTheClass @inspectedObject, klass

  #: notifications

  # MY VIEW LEFT ME -- picked out, carried off by a drag, deleted into the bin, attached elsewhere,
  # destroyed, itself or the island that wrapped it in place: heard here, the one seat every path
  # reaches, inside the settle of the verb that took it. Its PLACE is kept (my header says why), once:
  # a SPRING of my stack (BandSpaceWdgt), desiring 1 px each way, as a band's spring does, with a
  # spacer's spreadability, so it takes my spare height and claims none of my width; it stands where
  # my view stood -- right after the last of my bands that is still mine (_indexAfterMyBands). Only a
  # view that LEFT: one that still stands in me (_myViewStandsInMe: re-added to me, or wrapped in place
  # by a transform island that takes its slot and its spec) still stands for itself; while a place
  # stands nothing more is kept; and a switch lets go of my view before it goes
  # (_removeWhatShowsMyViewNoSettle), so I have none then. Not once I am destroyed, nor while I am torn
  # down whole (the flag): nothing is built into a dying inspector. Cores only: a space settles nothing
  # as it is made, and the verb that took my view owns the settle.
  #   With my view gone I show my subject no more (showsSubject), and nothing of my browser's sequence
  # changed for its reconciles to hear, so my browser is told (InspectorBrowserWdgt.
  # noteWhatAStepShowsMayHaveChanged, while I stand in one): the step before me, a class's column, lights
  # its Comment only while I, its body, show that comment. Paint only.
  _reactToChildRemoved: (child) ->
    return if @destroyed or @_beingFullDestroyed
    return if !@view? or @viewsPlace? or @_myViewStandsInMe()
    return unless child.isAncestorOf @view
    @viewsPlace = new BandSpaceWdgt 1, 1, springs: true
    @_addNoSettle @viewsPlace, atIndex: @_indexAfterMyBands(), layoutSpec: @viewsPlace.divisionBox('y')
    InspectorBrowserWdgt.holding(@)?.noteWhatAStepShowsMayHaveChanged()
    return

  # MY VIEW CAME BACK TO ME -- a view a person took out of me, attached to me again (or the island that
  # wraps it): heard as it is added (Widget._addNoSettle tells the holder each child it adds). While my
  # place stands (viewsPlace: my view left me since my last switch), a child that holds my view is my
  # view come back, so I show my subject again (showsSubject), and my browser is told, as when it left
  # (_reactToChildRemoved): the Comment of the step before me is lit again while I show that comment. My
  # own adds are none of these: a switch removes my place before it adds its fresh view, and my place
  # holds no view. Not once I am destroyed, nor while I am torn down whole. Paint only.
  _reactToChildAdded: (child) ->
    return if @destroyed or @_beingFullDestroyed
    return unless @viewsPlace? and @view? and child.isAncestorOf @view
    InspectorBrowserWdgt.holding(@)?.noteWhatAStepShowsMayHaveChanged()
    return

  # CODE CHANGED (WorldWdgt.noteCodeChanged, under every widget): my base's step (Widget._codeChangedNoSettle),
  # then MY SUBJECT FOLLOWS ITS RENAME -- a value of the tool that names something code can rename (a
  # category of a class: CategoryRef.asItStandsNow), answering a fresh value on its new name when the step
  # that told this renamed it, is my subject from now on: its name is read again
  # (_reReadMySubjectsNameNoSettle), and my view follows it by its own step
  # (MemberListWdgt._codeChangedNoSettle: its category renamed with it). A subject that stands as it was,
  # one that answers no such question, and one that is gone (a category removed, which only the list I
  # was chosen in lets go of: ObjectListWdgt._followTheCodeNoSettle) stay as they are. A core, inside the
  # world's one settle.
  _codeChangedNoSettle: ->
    super
    now = @inspectedObject.asItStandsNow?()  if InspectorWdgt.isAValueOfTheTool @inspectedObject
    return  unless now? and now isnt @inspectedObject
    @inspectedObject = now
    @_reReadMySubjectsNameNoSettle()
    return

  # MY SUBJECT'S NAME READ AGAIN: my header's title reads it (_subjectName), and my browser names my step
  # anew (InspectorBrowserWdgt.noteAStepsNameChangedNoSettle: its trail, and its window's title where I am
  # its first). Run where my name may have changed under me: my subject followed its rename
  # (_codeChangedNoSettle), or an edit of it may have renamed it (noteSubjectsNameMayHaveChanged: an edit
  # of a widget's own colloquialName). A name that reads as it did
  # changes nothing. A core.
  _reReadMySubjectsNameNoSettle: ->
    @headerTitle._setTextNoSettle String @_subjectName()
    InspectorBrowserWdgt.holding(@)?.noteAStepsNameChangedNoSettle @
    return

  # AN EDIT OF `subject` MAY HAVE CHANGED ITS NAME (MemberRef._notifyOfEdit, after the edit's holder was
  # told it: an edit of a widget's own colloquialName renames it): every inspector of mine
  # standing on it reads its name again, in one settle of the world's around the core below. At event
  # time, as the edit's notification is.
  @noteSubjectsNameMayHaveChanged: (subject) ->
    world._settleLayoutsAfter -> InspectorWdgt._noteSubjectsNameMayHaveChangedNoSettle subject

  # the core: each inspector of mine standing on `subject`, and not destroyed, reads its name again
  # (_reReadMySubjectsNameNoSettle); none standing on it, nothing changes
  @_noteSubjectsNameMayHaveChangedNoSettle: (subject) ->
    for each in Array.from(InspectorWdgt.instances) when each.inspectedObject is subject and !each.destroyed
      each._reReadMySubjectsNameNoSettle()
    return

  #: lifecycle

  # Destroyed as a whole: flagged at entry, so my view, destroyed with me, finds me being torn down
  # (_reactToChildRemoved) and no place is built into a dying inspector.
  _fullDestroyNoSettle: ->
    @_beingFullDestroyed = true
    super

  #: choosing

  # MY SUBJECT CHOSEN AGAIN (InspectorBrowserWdgt.showChoice, which asks only while I show it, my view
  # standing in me): my view takes it back -- a member editor puts its member's text back over what is
  # typed, as one step of its undo history; a member list chooses no row of its own any more, since
  # what followed it for its choice has gone; and a list of objects, which drops its choice too, opens
  # again, so a class's lone "all" is chosen again (ObjectListWdgt._reloadNoSettle). A core: the browser
  # calls it inside its one settle.
  _reloadNoSettle: ->
    @view._reloadNoSettle()
    return

  #: printing

  # my window's title, and how a row names me: "Inspector — " and my subject's name, as it is
  colloquialName: ->
    "Inspector — " + @_subjectName()

  # My subject's name: a class's PROTOTYPE by its class's name, as DATA ("AnalogClockWdgt": my subject
  # IS that class, and the name is how a person finds it); anything else through the service, never by
  # asking it -- an inspector is handed whatever the user asked to inspect, a number, a string, a Point
  # among it, and the service names those from their class (Utils.colloquialNameOf). A member, and
  # every value of the tool, names itself (MemberRef.colloquialName: "color"; the packages "Packages", a
  # package "meta-tools", a category "all"). No subject (an empty body) reads "(nothing chosen)". My
  # header's title and my window's title read it, and so does my browser's trail for my step
  # (trailNameOfMySubject).
  _subjectName: ->
    return "(nothing chosen)"  unless @inspectedObject?
    if isAClassPrototype @inspectedObject then @inspectedObject.constructor.name else Utils.colloquialNameOf @inspectedObject

  # MY STEP AS MY BROWSER'S TRAIL NAMES IT when the inspector before me names no choice for it
  # (InspectorBrowserWdgt._nameOfLevel): my subject's name, read as my header reads it (_subjectName,
  # made text by String: whatever a person's widget answers as its colloquialName, text or not, reads,
  # where a text's own methods would throw on what is not text), in SENTENCE case where the words are
  # OURS -- a widget's or a value's colloquial name, the name of its kind ("Rectangle", "Point"),
  # capitalised by the house's reading for a row that names a widget (StringWdgt.inDisplayCase, as
  # Widget.rowName reads it) -- and as it is where they are DATA, never re-cased (visual-design-system
  # §4.9): a class's name (my subject a class's prototype) and a VALUE's name (isAValueOfTheTool: a
  # member's, a package's, a category's, "all").
  trailNameOfMySubject: ->
    name = String @_subjectName()
    return name  if isAClassPrototype(@inspectedObject) or InspectorWdgt.isAValueOfTheTool(@inspectedObject)
    StringWdgt.inDisplayCase name, "sentence"

  #: choosing

  # The class my subject is made by: the first link ABOVE it on its prototype chain that is a
  # class's own prototype (it owns a `constructor` that is a function), unless that is Object. An
  # object's is its class; a class's prototype's is its superclass (a value class's too: it is a class,
  # never a value); a number's is Number. A VALUE of the tool has none (isAValueOfTheTool: a member's
  # holder's class is the inspector's before mine, and the packages, a package, a category or a class's
  # comment is no object a person made of a class), so my header has no class button on one; and no
  # subject has none either (its link is Object's). undefined when there is none.
  _classAbove: ->
    return undefined  if InspectorWdgt.isAValueOfTheTool @inspectedObject
    link = Object.getPrototypeOf Object @inspectedObject
    until !link? or ((Object::hasOwnProperty.call link, "constructor") and Utils.isFunction link.constructor)
      link = Object.getPrototypeOf link
    link  if link? and link.constructor.name isnt "Object"

  # MY CLASS BUTTON's action: the class above my subject is my choice, and what follows me shows it. So
  # my view drops its own choice first, if it shows one: what follows me shows that choice no more (and
  # no row of my view chosen is how nameOfMyChoice tells this choice from one made in my view).
  chooseMyClass: ->
    @view?.clearChoice?()
    InspectorBrowserWdgt.showChoice @, @_classAbove()

  # WHAT MY CLASS BUTTON OPENS IN A NEW INSPECTOR (ButtonWdgt.toOpenInANewInspector asks me, the
  # button's target): the class above my subject (_classAbove, what its press chooses), named by the
  # class's name, the button's face. Any other button of mine -- a toggle of my chooser -- opens nothing
  # apart.
  toOpenInANewInspectorBy: (button) ->
    return undefined  unless button is @classButton and (theClass = @_classAbove())?
    {subject: theClass, name: theClass.constructor.name}

  # HOW I NAME `subject`, the choice made in me that the inspector after me in my browser's sequence
  # shows, as my browser's trail names that step (InspectorBrowserWdgt._nameOfLevel); undefined when
  # that step names itself by its own subject. Chosen by my CLASS BUTTON (_choseMyClass: no row of my
  # view is chosen, and `subject` is the class above mine): "Class " and that class's name. Chosen in
  # my VIEW where it lists objects (_labelOfMyListChoiceOf: my shown view's row of my views' table states
  # the objects' relation to my subject, and the row chosen in it chose `subject`): that relation and
  # the label of the row ("Child Rectangle 2", "Instance Rectangle", "Subclass BlinkerWdgt"). The
  # relation is our word, in sentence case, and leads; a class's name and a row's label follow as they
  # read, never re-cased (visual-design-system §4.9). A member chosen in my member list, or the value a
  # member holds, names itself.
  nameOfMyChoice: (subject) ->
    return "Class " + subject.constructor.name  if @_choseMyClass subject
    label = @_labelOfMyListChoiceOf subject
    @_relationOfMyView() + " " + label  if label?

  # THE TITLE OF THE VIEW `subject` WAS CHOSEN IN, while that view lists objects and its chosen row chose
  # `subject` (as nameOfMyChoice reads a choice in my view), else undefined: what my browser asks the
  # inspector it builds on that choice to show once it stands (InspectorWdgt._keepTheWalksViewNoSettle),
  # so a walk keeps its view.
  titleOfMyChoice: (subject) ->
    @shownViewTitle  if @_labelOfMyListChoiceOf(subject)?

  # Is `subject` the choice my CLASS BUTTON made? It is the class above mine, and no row of my view is
  # chosen: the button's action drops my view's choice before it chooses (chooseMyClass), and every
  # other choice made in me is made by a row of my view, which stays chosen.
  _choseMyClass: (subject) ->
    subject? and subject is @_classAbove() and !@_myChosenRow()?

  # The label of the row of my view that chose `subject`, while my view stands in me and lists objects
  # (_relationOfMyView) and that row chose it (ObjectListWdgt.chosenRowLabelFor), else undefined
  _labelOfMyListChoiceOf: (subject) ->
    return undefined  unless @_relationOfMyView()? and @_myViewStandsInMe()
    @view.chosenRowLabelFor? subject

  # THE ROW CHOSEN IN MY VIEW, or undefined: my view's list's selected row (ListWdgt.selected, set before
  # the row's choice is handed on), while my view stands in me. A member editor and an empty pane list
  # nothing, and so choose no row.
  _myChosenRow: ->
    @view?.list?.selected  if @_myViewStandsInMe()

  # MY CHOSEN ROW BROUGHT INTO MY LIST'S VIEW, the least way (ListWdgt.scrollRowIntoView), when one is
  # chosen (_myChosenRow): asked by my browser as a press on a step of its trail brings my column into
  # view (InspectorBrowserWdgt.revealTrailLevel), so the row the next step was chosen by shows with it.
  # The browser never reaches into my view's list itself. The scroll is my list's, applied at once
  # (scrollTo and its post-scroll pair), as every scroll of a list is.
  revealMyChosenRow: ->
    row = @_myChosenRow()
    @view.list.scrollRowIntoView row  if row?
    return

  # THE CLASS'S COMMENT, my subject a class's prototype: a fresh ClassCommentRef on it, what a press on
  # my Comment toggle chooses (its choice row names me: viewsOfAClass)
  _classCommentOfMySubject: ->
    new ClassCommentRef @inspectedObject

  # WHAT FOLLOWS ME SHOWN ON MY CHOOSER: `next` is the inspector following me in my browser's sequence
  # (undefined: none follows me), and each CHOICE's toggle of mine (_isAChoice: a class's Comment) is ON
  # exactly while `next` shows that choice's subject (showsSubject: a fresh one, made for the question,
  # names the same thing as the one shown), OFF otherwise. Told by my browser at its ONE seat
  # (InspectorBrowserWdgt._noteMySequenceMayHaveChangedNoSettle), whenever its sequence may have
  # changed, and whenever a step's view left it or came back (noteWhatAStepShowsMayHaveChanged), never
  # asked of the browser by me. Paint only (LabelledToggleWdgt.setOn).
  reflectWhatFollowsMe: (next) ->
    for toggle in (@viewToggles ? []) when @_isAChoice toggle.argumentToAction1
      toggle.setOn (next?.showsSubject(@_subjectChosenBy toggle.argumentToAction1) is true)
    return

  # MY VIEW'S LONE CHOICE, marked chosen in it and answered (ObjectListWdgt.markMyLoneChoice: a class's
  # categories list whose one row is "all", as it opens and only then), while my view stands in me
  # (_myViewStandsInMe); undefined otherwise, and from every view that has none. Asked by my browser at
  # its one seat (InspectorBrowserWdgt._chooseALoneChoiceNoSettle), which shows the answer after me: my
  # browser never reaches into my view itself. Paint only.
  markMyViewsLoneChoice: ->
    @view.markMyLoneChoice?()  if @_myViewStandsInMe()

  #: splitting

  # The divider that stands before me, or undefined: read off my holder's children each time I am asked
  # (InspectorRowWdgt.splitterBefore, the column divider on my left in my set; InspectorBrowserWdgt's,
  # the divider above me as its body), never stored, so a split button never drags the divider of a set
  # or a browser I am not in. Only a row or a browser answers: anywhere else (a copy of me, standing
  # alone; a transform island turning me) none stands before me.
  _splitterBeforeMe: ->
    @parent?.splitterBefore? @

  # THE DIVIDER `button` DRAGS, asked by a split button as it is dragged and as it is painted
  # (SplitGripWdgt): the divider before me, which sizes the column on my left or, above me as a body,
  # the strip of lists, exactly while `button` is my own split button and LEADS my header
  # (_showsMySplitGrip). Any other button drags none -- a stray a person put after my title, before my
  # next reconcile lets go of it, or one standing in another inspector's header -- so a drag on it moves
  # nothing.
  splitterMovedBy: (button) ->
    @_splitterBeforeMe()  if button is @splitGrip and @_showsMySplitGrip()

  # Does my header show my split button? I hold one and it LEADS my header: it stands in my header
  # before my title, where my lead is (every piece before my title: BandWdgt._replacePiecesBeforeNoSettle).
  # Read off my header each time, as showsSubject reads my view, and by the two pieces' places, never
  # by "first": an "Edit layout" slot stands before my button while my band is edited.
  _showsMySplitGrip: ->
    return false unless @splitGrip?.parent is @header
    pieces = @header.children
    pieces.indexOf(@splitGrip) < pieces.indexOf(@headerTitle)

  # MY SPLIT BUTTON, derived: my header opens with one exactly while a splitter stands before me
  # (_splitterBeforeMe), along that splitter's axis (StackElementsSizeAdjustingWdgt.splitAxis: the
  # button's identity, SplitGripWdgt's one parameter). A header or a title a person took out of me is
  # theirs, and my lead is what stands before my title, so while either stands anywhere else I judge
  # nothing and change nothing. Otherwise what my header shows is read off it (_showsMySplitGrip), never
  # remembered: a button I built that does not lead -- a person picked it up, destroyed it, or put it
  # back after my title -- or that leads along another axis than the splitter's (I stood in a row and
  # stand as a body now, or the other way round) is let go of (my field cleared, the widget left where it
  # stands: one that leads goes with my lead, one that does not is the person's), so a copy or a file of
  # me made from then on carries no widget that left me, and my lead, which lost it, is rebuilt whole.
  # Nothing to do when my header shows what is wanted; else my header is RE-LED in place -- every piece
  # of it before my title (BandWdgt._replacePiecesBeforeNoSettle), the gap a lost button left included
  # -- with a fresh split button and inspectorHeaderGap, or with inspectorHeaderInset alone. Only that
  # lead changes: my title, my class button and my band stay the same
  # widgets, and nothing made here settles as it is made, so my copy and restore hooks may run it as
  # my row's reconcile does. Inside a layout pass (an "Edit layout" slot the pass takes away tells my
  # row a child left) I change nothing: a lead rebuilt there would schedule layout mid-pass, so my
  # row's next reconcile outside a pass rebuilds it.
  #   Here my button and the splitter before me are INTRODUCED: a button leading my header is joined
  # to that splitter (LayoutChromeWdgt.noteJoinedBy, a no-op while they are joined already, and the
  # one place a join is made: LayoutChromeWdgt.joinedPiece's rule), which also joins them again in a
  # copy or a restore of me, whose parts hold nothing (joinedPiece is never copied nor saved), joins my
  # button to a splitter that replaced the one before me, and parts the splitter from a button I let
  # go of, which a fresh button replaces.
  _reconcileSplitGripNoSettle: ->
    return if world?._recalculatingLayouts
    return unless @header?.parent is @ and @headerTitle?.parent is @header
    splitter = @_splitterBeforeMe()
    axis = splitter?.splitAxis()
    lost = @splitGrip? and !(@_showsMySplitGrip() and @splitGrip.axis is axis)
    @splitGrip = undefined  if lost
    wanted = splitter?
    if lost or wanted isnt @splitGrip?
      theme = WorldWdgt.theme
      @splitGrip = if wanted then new SplitGripWdgt axis else undefined
      lead = if wanted then [@splitGrip, theme.inspectorHeaderGap] else [theme.inspectorHeaderInset]
      @header._replacePiecesBeforeNoSettle @headerTitle, lead
    splitter.noteJoinedBy @splitGrip  if wanted
    return

  #: copying and serialization

  # The two notifications a widget built without its constructor gets (Duplicator, Deserializer: both
  # ask them through ?(), and no class above me answers either): a copy of me, or a restore of me,
  # stands where it stands -- alone, it is in no row and sheds a split button it was copied or saved
  # with; inside a copied or restored row, or as the body of a copied or restored browser, its holder's
  # structure gives back what it had, the divider before it joined to its button again. My view is
  # rebuilt by neither: it shows what it was copied or saved showing, and an object list, which carries
  # no object, derives its objects at its first press (ObjectListWdgt.chooseRow).
  _reactToBeingCopied: ->
    @_reconcileSplitGripNoSettle()
    return

  _afterDeserialization: ->
    @_reconcileSplitGripNoSettle()
    return
