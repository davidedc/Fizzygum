# AN OBJECT LIST: an inspector's view of the OBJECTS its subject holds in one way, one row per object
# -- a widget's CHILDREN (the parts copies and saves carry), a class's INSTANCES (its subclasses'
# included, as its class's instances set holds them), or a class's direct SUBCLASSES (sorted by name);
# and the code browser's lists of VALUES and of what they name: the PACKAGES (a PackageRef per part this
# artifact ships), a package's CLASSES (their prototypes, sorted by name), a class's CATEGORIES (a
# CategoryRef each, "all" first). A value is made afresh at each read, so a row's value is found again
# by what it names, never by identity (_objectOfRow).
# A row chosen is a CHOICE (InspectorBrowserWdgt.showChoice): the inspector after mine shows that
# object, on the view of my own title when the object offers one that lists something (a walk keeps
# its view: InspectorWdgt._keepTheWalksViewNoSettle), and its browser's trail names it by my relation
# and the row's label (chosenRowLabelFor, InspectorWdgt.nameOfMyChoice) -- a list of the code browser's
# states no relation, so what a row of it chose names itself there. A class's categories list whose one
# row is "all" (a class that names no category) has that row chosen as it opens, and only then, by its
# browser (markMyLoneChoice); a categories list chooses, for the door on a member, the category
# that member stands in (chooseTheCategoryOfMember); and a list chooses the row a find names, as a
# click on it would (chooseRowLabelled). A package whose part is not loaded yet is chosen
# once its part has arrived (_chooseOnceItsPartsAreIn). I stand in an inspector (InspectorWdgt), whose
# chooser builds me; picked out of it, I still list and choose.
#   WHICH objects I list is my derivation, named as my inspector builds me (derivationName: one of my
# six methods below), so a copy or a restore of me knows it. A row READS by the house rule for rows
# that name widgets (CommandPanelWdgt.rowLabelsNaming: "Rectangle", "Rectangle 2"), a class by its
# class's name, and a value by its own name, as data ("meta-tools", "all", "choosing"), in a member
# row's look with its tag column empty (objectRowFactsOf). My list holds
# LABELS, strings, as every list does, and I hold the objects, in an array built with those labels in
# one derivation (_derivedRows); a pressed row is resolved by the PLACE it carries (its element's index
# in my list, which the list hands me with the label: ListWdgt.select), and honoured only while my
# label at that place is the one pressed (chooseRow says why both are asked).
#   The objects are DERIVED and never carried: neither a copy nor a file of me holds one (my `objects`
# is transient for both walkers), so no corpse is captured into a file, no save of a class's inspector
# that showed its instances is refused, and no copy shares them. A row is honoured only while it is true
# (chooseRow): a copy or a restore of me, holding no objects, derives them at its first press; and an
# object that is not in my subject's list as it stands is no choice. Nothing refreshes my list but my
# inspector's lit chooser toggle (_rereadNoSettle), a copy's first press that finds it stale, my own
# verbs, each of which reads it again once it has acted, and, for a list read off code -- a class's
# categories, a package's classes, a class's subclasses --, a code change that changed it
# (_followTheCodeNoSettle: my choice follows its category's rename, and what it stood for gone is a
# departed choice).
#   MY VERBS are the widget menu's own, where that menu offers them: a CHILDREN list, in developer mode,
# offers DUPLICATE -- a copy of the chosen child beside it, in the same parent (Widget.duplicateBesideMe),
# so my list, read again, shows it, offered only where the parent has a place for that copy -- and
# REMOVE, the menu's Delete (Widget.close: into the bin, or onto the shelf when a shortcut or a wire
# points at the child -- the storage drain's rule, as for the menu's Delete --, from where a person
# takes it back), each on a child that menu acts on as itself (verbApplies). A class's CATEGORIES list
# offers the verbs of the class's categories, in every mode: ADD… a category, RENAME… the chosen one,
# REMOVE it while no method stands in it, each a step of the category's value (CategoryRef), as a member
# list's verbs are steps of its members' references. A list of CLASSES -- a package's CLASSES, a class's
# SUBCLASSES -- offers the verbs of classes, in every mode, each a step of the package's value
# (PackageRef): ADD… a class, in that package with no superclass, or, in a class's Subclasses list, a
# subclass of that class in its package; and REMOVE the chosen class, while it is one a person added
# here that nothing stands on; no duplicate and no rename of a class are offered. Every verb's button
# says why while its verb does not apply, in its tooltip and in a bubble at a press on it
# (whyVerbDoesNotApply, the one statement of my verbs' state). An INSTANCES list spans the whole world
# -- the hand, the bin and the shelf, menus, this tool's own parts -- and offers no verb, nor does the
# code browser's list of packages.
#   Top to bottom, the elements of a vertical DIVISION stack (StackLayoutEngine): my LIST, which takes
# the slack, dressed as every view's list is (MemberListWdgt.dressAsAViewsList) and, on a value's
# subject, at a value list's width (_standAsAValuesListNoSettle), my CUT-NOTICE band when I list only the
# first MemberListWdgt.MOST_ITEMS_LISTED, and my VERBS band (ListVerbsBandWdgt: a drawn icon button per
# verb I offer) while I offer one. In an inspector I paint nothing; standing anywhere else I paint the
# inspector's body (InspectorBodyAppearance).
class ObjectListWdgt extends Widget

  # A class's CATEGORIES list reads what the class MEMBER MAPS record (the categories its members are
  # filed under, _categoriesOfMySubject), and they exist only once the reflective layer has arrived. In
  # an inspector, the inspector's own declaration brings the layer before I am restored; restoring me
  # from a file APART from it (picked out of it and saved alone) asks because of this one
  # (Deserializer._needsTheReflectiveLayer, which both file doors consult) -- as MemberListWdgt says.
  # A package's CLASSES list needs the layer as much, for the core package: it reads the source vault
  # (_classesOfMySubject), and on a pre-compiled tree the vault holds no core class's source until the
  # layer has brought it (a lazy part's sources arrive with its part), so a list of core's classes
  # restored alone, before the layer, would list nothing. A Subclasses list's VERBS read what the layer
  # brings as much -- the package its Add puts a subclass in (the vault's tag of its class's text), and
  # whether another class's code names a class made here (the member maps) --; a Children, Instances
  # or Packages list reads neither, and asks for a layer it then never reads: one declaration per
  # class, and the class is one.
  readsClassMemberMaps: true

  # the object whose objects I list, and deliberately not called `target` (MemberListWdgt says why)
  inspectedObject: undefined
  # the name of my method that derives my objects: "_childrenOfMySubject", "_instancesOfMySubject",
  # "_subclassesOfMySubject", "_packagesOfMySubject", "_classesOfMySubject" or "_categoriesOfMySubject"
  derivationName: undefined
  # my list (a ListWdgt in member mode, holding my labels), built again whenever my list is read again
  list: undefined
  # my band saying I list only the first objects, built only when I do
  cutNoticeBand: undefined
  # my VERBS band (ListVerbsBandWdgt), my last cell, standing exactly while I offer a verb (verbsOffered):
  # built and taken away by its reconcile (_reconcileMyVerbsBandNoSettle), its buttons following my
  # chosen row's child, category or class (verbApplies) whenever I ask it to reflect them
  verbsBand: undefined
  # my objects, in my list's rows' order, parallel to my labels: transient for both walkers (below)
  objects: undefined
  # the labels my list was built from, in its rows' order (possibly none: my list then shows its
  # placeholder row, "(empty)"). Carried by copies and files: a copy's first press compares them
  labels: undefined
  # MY LONE CHOICE NOT ASKED FOR YET: true from each OPENING of mine -- every read of my list (my build's,
  # and the re-reads a person's gesture asks: my inspector's lit chooser toggle, a copy's first press that
  # finds me stale, my verbs) and my reload (my subject chosen again: _reloadNoSettle) -- until my
  # inspector's browser next asks me for it (markMyLoneChoice), whatever I answer then; so a lone choice is
  # made as I open and as a person opens me again, never after a departure, which opens nothing, nor after
  # a read a code change made (_followTheCodeNoSettle), which no gesture asked. A moment of my
  # opening, which neither a copy nor a file of me carries: a copy or a restore of me, shown as it was
  # carried, makes no lone choice until a press reads it again.
  _loneChoiceUnasked: false
  # MY CHOICE FOLLOWED A CODE CHANGE AND STANDS UNSEEN YET: true from a code change's read of my list that
  # marked my chosen row again (_followTheCodeNoSettle) -- a fresh list shows its first rows,
  # and the row can stand below them -- until the change's settle is done and the row is brought into
  # view (noteCodeChangeSettled). A moment of one notification, which neither a copy nor a file carries.
  _followedChoiceUnrevealed: false

  # my objects, in the array parallel to my labels: derived, never carried (my header says why); and
  # the moments of my opening (_loneChoiceUnasked) and of a code change (_followedChoiceUnrevealed)
  @serializationTransients: ["objects", "_loneChoiceUnasked", "_followedChoiceUnrevealed"]
  @copyTransients: ["objects", "_loneChoiceUnasked", "_followedChoiceUnrevealed"]

  #: initialization

  # The subject and my derivation's name are my identity, my two positional parameters.
  #   A BUILD THAT THROWS LEAVES NOTHING OF ME -- a guard of this class's own, because a view switch
  # recovers from my build failing (InspectorWdgt._showViewNoSettle) and must not leak the view it gave
  # up on; not a pattern every constructor follows. My list is derived as I am built, and a derivation can
  # throw in a person's own code (a listed widget's injected colloquialName, which naming its row reads).
  # A half-built me would stay in my classes' `instances` sets -- alive, held by nothing, never destroyed
  # -- so I destroy what I built of myself and let the error go on. Through the core: I am an orphan, so
  # nothing outside me hears my death, and no settle of mine may run inside the switch that builds me
  # (InspectorWdgt._replaceViewNoSettle, a core).
  constructor: (@inspectedObject, @derivationName) ->
    super()
    @appearance = new InspectorBodyAppearance @
    @setMinAndMaxBoundsAndSpreadability (new Point 1, 1), (new Point 1, 1), DivisionStackLayoutSpec.SPREADABILITY_SPACERS
    try
      @_buildAndConnectChildren()
    catch error
      @_fullDestroyNoSettle()
      throw error

  #: drawing

  # MY SHADOW IS THE BODY'S BOX, my parts' silhouettes left out, while I paint the body
  # (InspectorBodyAppearance.castsOnlyTheBody says when, and its header why); otherwise my base's pass.
  _fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow: (aContext, clippingRectangle, appliedShadow) ->
    if @appearance.castsOnlyTheBody appliedShadow
      @paintIntoAreaOrBlitFromBackBuffer aContext, clippingRectangle, appliedShadow
    else
      super

  #: initialization

  # Build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns settled).
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->
    @_rereadNoSettle()

  #: listing

  # MY LIST READ AGAIN from my subject as it stands, in this order: what it replaces goes FIRST -- my
  # list and my cut-notice band, each destroyed where it stands in me (one a person took out is theirs,
  # and stays where they put it), and the place my new list takes remembered: where my list stood, else
  # where my cut-notice band stood, else right before my verbs band, else my end --; THEN my objects and
  # labels derived; then my list built from them in that place, my cut-notice band after it, and my
  # verbs band reconciled, my last cell (_reconcileMyVerbsBandNoSettle). A list is derived only once
  # what it replaces is gone: a derivation that runs while they stand lists and counts them (a class's
  # instances include my old list's own rows and labels), though they are destroyed a moment later.
  # At my build, at my inspector's lit chooser toggle (InspectorWdgt._showViewNoSettle, which asks
  # every view this by this name), at a copy's first press that finds my list stale (chooseRow), after
  # each of my verbs, and at a code change that changed what I read off code
  # (_followTheCodeNoSettle, which then takes back the opening below). A fresh list selects
  # nothing, and each read OPENS me: my lone choice is to be asked for again (_loneChoiceUnasked), so a
  # class's lone "all" is chosen again as its list is read again, as when it first opened.
  _rereadNoSettle: ->
    if @list?.parent is @
      at = @children.indexOf @list
      @list._fullDestroyNoSettle()
    else if @cutNoticeBand?.parent is @
      at = @children.indexOf @cutNoticeBand
    else
      at = @_indexOfMyVerbsBand()
    @cutNoticeBand._fullDestroyNoSettle()  if @cutNoticeBand?.parent is @
    {objects, labels, count} = @_derivedRows()
    @objects = objects
    @labels = labels
    @_buildListNoSettle at
    @_buildCutNoticeNoSettle objects.length, count
    @_loneChoiceUnasked = true
    @_reconcileMyVerbsBandNoSettle()
    @_invalidateLayout()

  #: verbs

  # where my verbs band stands among my children, or undefined while none of mine does: the place a
  # cell built after my list goes, so my band stays my last cell
  _indexOfMyVerbsBand: ->
    @children.indexOf @verbsBand  if @verbsBand?.parent is @

  # MY VERBS BAND, its one rule: it stands, my last cell, exactly while I offer a verb (verbsOffered) --
  # built when none stands, taken away when I offer none -- and its buttons then reflect my verbs
  # (ListVerbsBandWdgt.reflectVerbs). A band a person took out of me is theirs, and stays where they put
  # it: I let go of it, and build my own again while I offer a verb. Builds nothing when nothing is out
  # of place. At every read of my list (_rereadNoSettle), and when the developer mode switches
  # (_devModeChangedNoSettle). A core, inside the settle of whatever asks it.
  _reconcileMyVerbsBandNoSettle: ->
    @verbsBand = undefined  unless @verbsBand?.parent is @
    offers = (Object.keys @verbsOffered()).length > 0
    if offers and !@verbsBand?
      @verbsBand = new ListVerbsBandWdgt @
      @_addNoSettle @verbsBand, layoutSpec: @verbsBand.divisionBox('y')
      @_invalidateLayout()
    else if !offers and @verbsBand?
      @verbsBand._fullDestroyNoSettle()
      @verbsBand = undefined
      @_invalidateLayout()
    @verbsBand?.reflectVerbs()
    return

  #: notifications

  # THE DEVELOPER MODE SWITCHED (WorldWdgt.toggleDevMode tells every widget that answers this): the verbs I
  # offer are developer mode's (verbsOffered), so my verbs band follows it at once, built or taken away
  # (_reconcileMyVerbsBandNoSettle). A core, inside the world's one settle.
  _devModeChangedNoSettle: ->
    @_reconcileMyVerbsBandNoSettle()

  # CODE CHANGED that I may run or read (my base's two callers: WorldWdgt.noteCodeChanged, under every
  # widget -- a person's step edited a class's member, comment or categories, or made a class, or a load
  # replayed a file's edits -- and an edit made under me, Widget.sourceChanged): my base's step
  # (Widget._codeChangedNoSettle); a list whose rows are read off code follows it (_followTheCodeNoSettle:
  # a class's categories, a package's classes, a class's subclasses); then my verbs band, while one
  # stands, reflects my verbs again (ListVerbsBandWdgt.reflectVerbs), since what they act on may be read
  # off code -- a widget's own answers to the menu's questions, a class's categories and whether a method
  # stands in one, whether another class's code names a class made here -- and such an edit is made in
  # any list on its subject, mine or another's, or in none. A core, inside the settle of whichever
  # caller tells me.
  _codeChangedNoSettle: ->
    super
    @_followTheCodeNoSettle()
    @verbsBand?.reflectVerbs()

  # MY ROWS FOLLOW THE CODE, a list's whose rows are read off code (_readsMyRowsOffCode: a class's
  # categories, a package's classes, a class's subclasses), at a code change, while I hold my objects and
  # my list stands in me (a copy or a restore of me derives them at its first press, and a list a person
  # took out of me is theirs): while my derivation reads as my labels do, nothing changes; else a step in
  # another list, or in none, changed them -- a category added, renamed or removed, a method moved out of a
  # category only it stood in, a class made in my package or under my subject's class -- and my list is
  # read again (_rereadNoSettle), which OPENS nothing (no gesture of a person's asked it, so my lone choice
  # stays unasked: _loneChoiceUnasked). Then what my chosen row stood for, as I held it (_heldChoice), is
  # followed where it stands now: a category where its value says it stands (CategoryRef.asItStandsNow:
  # under its name, or under the name a rename just gave it), a class's prototype as itself while it is
  # one (isAClassPrototype: its class still the page's). One that stands is my chosen row again, marked
  # chosen, dispatching nothing (ListWdgt.markSelected), so what follows me for it stays, following a
  # rename itself (InspectorWdgt._codeChangedNoSettle), and the row is brought into view once the change's
  # settle has laid my fresh list out (_followedChoiceUnrevealed, noteCodeChangeSettled: a fresh list
  # shows its first rows); one that is gone (a category's Remove, which only an empty category takes) is a
  # DEPARTED choice, and what followed it goes (InspectorBrowserWdgt.noteAChoiceDepartedNoSettle). The
  # list a person's verb was pressed in reads its rows again after its step and chooses nothing (my verbs'
  # actions), whatever this kept. A core.
  _followTheCodeNoSettle: ->
    return  unless @_readsMyRowsOffCode() and @objects? and @list?.parent is @
    {labels} = @_derivedRows()
    return  if labels.length is @labels.length and labels.every((each, i) => each is @labels[i])
    chosen = @_heldChoice()
    @_rereadNoSettle()
    @_loneChoiceUnasked = false
    return  unless chosen?
    now = if InspectorWdgt.isAValueOfTheTool chosen then chosen.asItStandsNow() else (chosen  if isAClassPrototype chosen)
    place = (k for each, k in @objects when now? and ObjectListWdgt._standsFor each, now)[0]
    if place?
      @list.markSelected @list.rowAt place
      @_followedChoiceUnrevealed = true
    else
      InspectorBrowserWdgt.noteAChoiceDepartedNoSettle @
    return

  # Are my rows read off CODE, so that a code change can change them: a class's categories
  # (_listsCategories), a package's classes, or a class's subclasses? Asked where my following a code
  # change is such a list's own (_followTheCodeNoSettle).
  _readsMyRowsOffCode: ->
    @_listsCategories() or @_listsClasses()

  # A CODE CHANGE'S SETTLE IS DONE (WorldWdgt.noteCodeChanged asks every widget that answers this, once its
  # settle has laid the world out): a choice of mine that followed the change (_followedChoiceUnrevealed)
  # has its row brought WHOLE into my list's view, the least way, as a choice made for the person brings
  # its row into view (ListWdgt.scrollRowIntoView, as chooseTheCategoryOfMember does), read off the
  # geometry that settle left -- a choice a person cannot see is none they can act on. Only while my list
  # stands in me and its row is still chosen; nothing else of mine moves.
  noteCodeChangeSettled: ->
    return  unless @_followedChoiceUnrevealed
    @_followedChoiceUnrevealed = false
    @list.scrollRowIntoView @list.selected  if @list?.parent is @ and @list.selected?
    return

  #: verbs

  # MY VERBS (my verbs band's protocol, ListVerbsBandWdgt): the TABLE of the verbs I offer, each the name
  # of my method that performs it and the words that say it. A CHILDREN list offers the widget menu's two
  # verbs, DUPLICATE and REMOVE (the menu's Delete), where that menu offers them: in developer mode,
  # since user mode builds no widget's menu (Widget.buildContextMenu); neither asks anything, so neither's
  # words end in "…". A class's CATEGORIES list offers the verbs of its class's categories in every mode,
  # as a member list offers its subject's members' (MemberListWdgt.verbsOffered): ADD a category, RENAME
  # the chosen one -- each past a prompt, so its words end in "…" -- and REMOVE it, at once. A list of
  # CLASSES, a package's or a class's subclasses (_listsClasses), offers the verbs of classes in every
  # mode, as a categories list does: ADD a class, past a prompt, and REMOVE the chosen one, at once. Any
  # other list of mine offers none, and then I have no band (my header says why). Read as my band is
  # reconciled, and as every verb is asked whether it applies.
  verbsOffered: ->
    if @_listsCategories()
      return {
        add: {action: "addCategoryPopout", words: "Add…"}
        rename: {action: "renameCategoryPopout", words: "Rename…"}
        remove: {action: "removeChosenCategory", words: "Remove"}
      }
    if @_listsClasses()
      return {
        add: {action: "addClassPopout", words: "Add…"}
        remove: {action: "removeChosenClass", words: "Remove"}
      }
    return {}  unless @derivationName is "_childrenOfMySubject" and world.isDevMode
    {
      duplicate: {action: "duplicateChosenChild", words: "Duplicate"}
      remove: {action: "removeChosenChild", words: "Remove"}
    }

  # Am I a class's CATEGORIES list (my derivation _categoriesOfMySubject)? Asked where my verbs are a
  # categories list's own, and among the lists read off code (_readsMyRowsOffCode).
  _listsCategories: ->
    @derivationName is "_categoriesOfMySubject"

  # Am I a list of CLASSES: a package's (_classesOfMySubject) or a class's subclasses
  # (_subclassesOfMySubject)? Asked where my verbs are a list of classes' own, and among the lists read
  # off code (_readsMyRowsOffCode).
  _listsClasses: ->
    @derivationName is "_classesOfMySubject" or @derivationName is "_subclassesOfMySubject"

  # DOES `verb` APPLY NOW? While I offer it (verbsOffered) and nothing says it does not
  # (whyVerbDoesNotApply, my one statement of my verbs' state, which my verbs band reads too), so a
  # button stands enabled exactly where its press acts, and its tooltip and the bubble a press on it
  # raises say why where it does not.
  # My verbs band reflects me (ListVerbsBandWdgt.reflectVerbs, which asks my whyVerbDoesNotApply) at
  # each seat I know of where that changes: every read of my list, whose fresh list selects nothing
  # (_rereadNoSettle); each choice of a row (chooseRow); my choice dropped (clearChoice, and my reload:
  # _reloadNoSettle); the developer mode switched; code changed (_codeChangedNoSettle: a class's
  # categories, whether a method stands in one, the classes of a package and whether another class's
  # code names one change only by code changing). A change to the child that none of them sees --
  # moved, closed or wrapped by another gesture -- or to a class's instances shows at my next seat, or
  # at a press on a button it left disabled, which finds no reason and has my band reflect again; my
  # actions ask again when pressed, so a button that shows a stale state never acts on a child the
  # menu would not act on, nor on a category or a class its step would not act on.
  verbApplies: (verb) ->
    @verbsOffered()[verb]? and !@whyVerbDoesNotApply(verb)?

  # WHY `verb`, one I offer, DOES NOT APPLY NOW, in words placed for a tooltip and a bubble, or undefined
  # EXACTLY while it applies: the ONE statement of my verbs' state (my verbs band's protocol,
  # ListVerbsBandWdgt), read by my verbApplies, by my band as it reflects my buttons (the reason its
  # button's tooltip's second paragraph) and by a press on a disabled button, which says it beside the
  # hand. Each list's verbs ask their own subject's questions: a CATEGORIES list's the category's
  # (_whyACategoryVerbDoesNotApply), a list of CLASSES' the class's (_whyAClassVerbDoesNotApply), a
  # CHILDREN list's the child's (_whyAChildVerbDoesNotApply). Each reason says what blocks the verb,
  # then the rule it meets, a name of data (a category's) quoted, as a message that starts with a
  # member's name quotes it (MemberListWdgt._refusesAsAnAnsweredName says why). A verb that acts on
  # my chosen row's object says "nothing is chosen" (ListVerbsBandWdgt.nothingChosenWords) while no
  # row of mine stands for one (_chosenObject: none selected, the placeholder row, a row of a stale
  # list, or a copy or a restore of me before its first press, which holds no objects).
  whyVerbDoesNotApply: (verb) ->
    return @_whyACategoryVerbDoesNotApply verb  if @_listsCategories()
    return @_whyAClassVerbDoesNotApply verb  if @_listsClasses()
    @_whyAChildVerbDoesNotApply verb

  # A CHILDREN list's verb: both act on the CHILD my chosen row stands for (_chosenObject), so neither
  # applies while no row is chosen, nor on a child the widget menu does not reach and act on as itself
  # (Widget.developerMenuReachesMe: a right-click reaches its own menu -- not a construct's internal
  # structure, nor a widget whose container takes its menu over -- and the figure both its rows act on
  # is the child, not a transform island it is the sole content of: one reason for the three, which
  # tell apart only by Widget's own private questions). Then each verb asks its own row's guards:
  #   DUPLICATE, a child that does not refuse a copy, as the menu's Duplicate row asks (refusesDuplication:
  #   the bin's opener), and whose parent has a place for a copy beside it (Widget.copyPlaceBesideMe: the
  #   next cell of a stack, or free on a surface that places its children freely; none in a window's
  #   content slot, a docked band, a viewport's bars, where an add would land the copy elsewhere);
  #   REMOVE, a child the menu's Delete removes as itself, not a part of a window, whose Delete closes the
  #   window in its place (Widget.windowClosedInMyPlace).
  # The child is named by its row's own label, the words my list shows for it.
  _whyAChildVerbDoesNotApply: (verb) ->
    child = @_chosenObject()
    return ListVerbsBandWdgt.nothingChosenWords "a child", verb  unless child?
    label = @list.selected.labelString
    done = if verb is "duplicate" then "duplicated" else "removed"
    unless child.developerMenuReachesMe()
      return label + " has no menu\nof its own: only a child\nits own menu reaches\ncan be " + done + " here"
    if verb is "duplicate"
      return label + " is the only\none of its kind: it\ncannot be duplicated"  if child.refusesDuplication?()
      return label + " has no place\nbeside it for a copy\nwhere it stands"  unless child.copyPlaceBesideMe()?
    else if child.windowClosedInMyPlace()?
      return label + " is part of a\nwindow: removing it\nwould close the window"
    undefined

  # A CATEGORIES list's verb: ADD never refused -- a category is added to the class, whatever is chosen,
  # "all" or nothing included; RENAME and REMOVE act on the category my chosen row stands for, so neither
  # applies while no row is chosen, and then each asks the category's own step's question
  # (CategoryRef.whyItCannotBeRenamed, whyItCannotBeRemoved: "all", a category the class has no more, a
  # category a method stands in), so a button is enabled exactly where its step acts.
  _whyACategoryVerbDoesNotApply: (verb) ->
    return undefined  if verb is "add"
    chosen = @_chosenObject()
    return ListVerbsBandWdgt.nothingChosenWords "a category", verb  unless chosen?
    if verb is "rename" then chosen.whyItCannotBeRenamed() else chosen.whyItCannotBeRemoved()

  # A list of CLASSES' verb: ADD while a class added in me has a package to stand in
  # (_packageOfANewClass: always in a package's list; in a Subclasses list, while my class stands and
  # its text has a package -- none for a class the vault holds no text of, a test's own); REMOVE while
  # my chosen row stands for a class and nothing says it cannot be removed, by the step's own statement
  # (PackageRef.whyClassCannotBeRemoved: the build ships it, it has an instance, a subclass, another
  # class's code names it, …), so its button is enabled exactly where its step acts -- but for a class
  # whose instances do not register, which its press alone asks the world about (a walk too dear for
  # every reflect: PackageRef says why), whose Remove may stand enabled and its press refuse it, saying
  # why.
  _whyAClassVerbDoesNotApply: (verb) ->
    if verb is "add"
      return undefined  if @_packageOfANewClass()?
      return @inspectedObject.constructor.name + " stands in no\npackage: no subclass\nof it can be added here"
    chosen = @_chosenObject()
    return ListVerbsBandWdgt.nothingChosenWords "a class", verb  unless chosen?
    PackageRef.whyClassCannotBeRemoved chosen.constructor

  # THE PACKAGE A CLASS ADDED IN ME STANDS IN, its part's name, or undefined where none can: a
  # package's Classes list's own package; a Subclasses list's, its class's package -- the part the
  # source vault tags that class's text with (SourceVault.partOf) -- while that class is the page's
  # (isAClassPrototype: no subclass is made under a class gone), none for a class the vault holds no
  # text of (one the meta-system's constructor alone made: a test's).
  _packageOfANewClass: ->
    return @inspectedObject.name  if @derivationName is "_classesOfMySubject"
    SourceVault.partOf @inspectedObject.constructor.name  if isAClassPrototype @inspectedObject

  #: choosing

  # THE OBJECT MY CHOSEN ROW STANDS FOR, or undefined: my list's selected row (ListWdgt.selected),
  # honoured as a press on it is (_objectOfRow: my label at its place the row's own, the object there
  # still in my derivation), among the objects I hold -- none while I hold none (a copy or a restore of
  # me, before its first press), as what a row opens in a new inspector reads.
  _chosenObject: ->
    row = @list?.selected
    @_objectOfRow @objects, row.labelString, row.argumentToAction1  if row? and @objects?

  # THE OBJECT MY CHOSEN ROW STOOD FOR AS I HOLD IT, or undefined: my label at the row's place the row's
  # own, the object there among the objects I hold -- whether or not my derivation still answers it, which
  # _chosenObject asks too -- so a code change finds what my choice stood for before my list is read again
  # (_followTheCodeNoSettle).
  _heldChoice: ->
    row = @list?.selected
    @objects[row.argumentToAction1]  if row? and @objects? and @labels[row.argumentToAction1] is row.labelString

  #: verbs

  # MY VERBS' ACTIONS, my verbs band's buttons' (each hands me its verb, which names nothing more I
  # need). Each acts only while its verb applies (verbApplies): a disabled button runs none (its press
  # says why instead, SimpleButtonWdgt), and a call another caller makes on a child the widget menu
  # would not act on does nothing and says nothing. It acts through the
  # widget's own verb, as the menu's row does; then my list is read again from my subject as it stands,
  # in one settle (_rereadNoSettle: a fresh list selects nothing), and what followed my inspector for my
  # old list's choice goes (InspectorBrowserWdgt.showChoice, with no subject), after that settle.
  #   DUPLICATE: a copy of the chosen child beside it, in the same parent (Widget.duplicateBesideMe: the
  # next cell of a stack, or on top of what stands in a free surface, 10 px right of and below the
  # child, as the menu's copy stands on the desktop), so my list, read again, shows it.
  duplicateChosenChild: ->
    if @verbApplies "duplicate"
      @_chosenObject().duplicateBesideMe()
      @_settleLayoutsAfter => @_rereadNoSettle()
      InspectorBrowserWdgt.showChoice @, undefined
    return

  #   REMOVE: the widget menu's Delete, exactly (Widget.close: into the bin, or onto the shelf when a
  # shortcut or a wire points at the child, as the storage drain files what is closed; from either a
  # person takes it back), so my list, read again, holds it no more.
  removeChosenChild: ->
    if @verbApplies "remove"
      @_chosenObject().close()
      @_settleLayoutsAfter => @_rereadNoSettle()
      InspectorBrowserWdgt.showChoice @, undefined
    return

  # A CATEGORIES list's verbs' actions, each a STEP of the category's value (CategoryRef: the meta-object's
  # edit, its one record, one notification), taken only while its verb applies (verbApplies) and only
  # where the step makes its edit, which it answers: a step that refuses -- a name that is no category's,
  # or one the class has already, said beside the hand by the step; the chosen name given again to a
  # rename, said by nothing -- changes nothing, and my list and its choice stay as they are. A step that
  # made its edit is followed as my Children verbs are: my list read again (_rereadNoSettle: a fresh list
  # selects nothing), then what followed my inspector goes (InspectorBrowserWdgt.showChoice, with no
  # subject), after that settle -- and a Remove that leaves "all" alone, my list read again as one row,
  # has "all" chosen again by my browser's seat as that choice reconciles it (markMyLoneChoice: each read
  # opens me), as a class that names no category opens on it. All of it only while I am not destroyed: a
  # step's own notice may take a widget away (the one rule every gesture taking a step keeps,
  # MemberListWdgt's member editing says how), and nothing is built into one it took.
  #   ADD…: a prompt for the new category's name, never empty (Chrome cannot handle an empty one, as the
  # member list's Add… says: MemberListWdgt.addPropertyPopout), then the category at the end of the
  # class's list (CategoryRef.addCategoryNamed, asked of "all" of my subject's class: the step reads the
  # class alone).
  addCategoryPopout: ->
    @prompt "new category name:", @, "addNewCategory", defaultContents: "new category"

  addNewCategory: (name) ->
    if @verbApplies("add") and (new CategoryRef @inspectedObject).addCategoryNamed(name) and !@destroyed
      @_settleLayoutsAfter => @_rereadNoSettle()
      InspectorBrowserWdgt.showChoice @, undefined
    return

  #   RENAME…: a prompt for the chosen category's new name, the chosen name as its default
  # (CategoryRef.renameTo: the name given again does nothing and says nothing, before any refusal).
  renameCategoryPopout: ->
    return unless @verbApplies "rename"
    @prompt "category name:", @, "renameChosenCategory", defaultContents: @_chosenObject().name

  renameChosenCategory: (name) ->
    if @verbApplies("rename") and @_chosenObject().renameTo(name) and !@destroyed
      @_settleLayoutsAfter => @_rereadNoSettle()
      InspectorBrowserWdgt.showChoice @, undefined
    return

  #   REMOVE: the chosen category taken off the class's list, at once, while it is empty
  # (CategoryRef.remove).
  removeChosenCategory: ->
    if @verbApplies("remove") and @_chosenObject().remove() and !@destroyed
      @_settleLayoutsAfter => @_rereadNoSettle()
      InspectorBrowserWdgt.showChoice @, undefined
    return

  # A list of CLASSES' verbs' actions, each a STEP of a package's value (PackageRef: the class made or
  # forgotten, its one record or its records gone, one notification), taken only while its verb
  # applies (verbApplies) and only where the step acts, which it answers: a step that refuses -- a name
  # that can be no new class's, a class something stands on, each said beside the hand by the step --
  # changes nothing, and my list and its choice stay as they are. A step that acted is followed as my
  # category verbs are: my list read again (_rereadNoSettle: a fresh list selects nothing, so the class
  # an Add made is not chosen either), then what followed my inspector goes
  # (InspectorBrowserWdgt.showChoice, with no subject), after that settle; all of it only while I am not
  # destroyed, the step's own notice having been heard by every list that lists the class
  # (_followTheCodeNoSettle).
  #   ADD…: a prompt for the new class's name, its default a name the Add takes (an Add's prompt offers a
  # name, as the member list's Add… does: MemberListWdgt.addPropertyPopout; a prompt for a name to FIND
  # opens empty, InspectorBrowserWdgt.findByNamePopout, a name there being typed, never edited from one
  # offered), the first free one of a numbered row (PackageRef.aNameANewClassCanTake), so a second Add
  # offers the next. Then the
  # class, in my package (_packageOfANewClass) -- a class with no superclass in a package's list, a
  # subclass of my class in a Subclasses list (PackageRef.addClassNamed, extending it).
  addClassPopout: ->
    return unless @verbApplies "add"
    @prompt "new class name:", @, "addNewClass", defaultContents: PackageRef.aNameANewClassCanTake()

  addNewClass: (name) ->
    superclass = @inspectedObject.constructor  if @derivationName is "_subclassesOfMySubject"
    if @verbApplies("add") and (new PackageRef @_packageOfANewClass()).addClassNamed(name, extending: superclass) and !@destroyed
      @_settleLayoutsAfter => @_rereadNoSettle()
      InspectorBrowserWdgt.showChoice @, undefined
    return

  #   REMOVE: the class my chosen row stands for forgotten, every tool on it first destroyed, its records
  # with it (PackageRef.removeClass, which asks again at the press whether it can be removed: for a class
  # whose instances do not register, whether a save of this world would write an object of it).
  removeChosenClass: ->
    if @verbApplies("remove") and PackageRef.removeClass(@_chosenObject().constructor) and !@destroyed
      @_settleLayoutsAfter => @_rereadNoSettle()
      InspectorBrowserWdgt.showChoice @, undefined
    return

  #: listing

  # THE ONE DERIVATION, objects and labels together: every object my derivation answers, the first
  # MOST_ITEMS_LISTED of them kept, their labels, and how many there are in all.
  _derivedRows: ->
    all = @[@derivationName]()
    objects = all[...MemberListWdgt.MOST_ITEMS_LISTED]
    {objects, labels: (@_labelsOf objects), count: all.length}

  # How my rows read: a VALUE of the tool (InspectorWdgt.isAValueOfTheTool: a package, a category) by
  # its own name, as DATA, never re-cased ("meta-tools", "all", "choosing"), and never asked a widget's
  # question; a class's prototype by its class's name (data, unique to its class, and a prototype is
  # never asked a widget's question) -- a value class's too, which is a class, never a value of its class
  # (a Subclasses list of MemberRef reads "ClassMemberRef"); a widget by the house rule for rows that name
  # widgets, all of them at once, since a row's wording depends on its neighbours.
  _labelsOf: (objects) ->
    if objects.every((each) -> InspectorWdgt.isAValueOfTheTool each)
      (String each.colloquialName() for each in objects)
    else if objects.every((each) -> isAClassPrototype each)
      (each.constructor.name for each in objects)
    else
      CommandPanelWdgt.rowLabelsNaming objects

  # MY SIX DERIVATIONS, each a FRESH array, never my subject's own (a children array is live, an
  # instances set is no array): the parts of my subject copies and saves carry; the instances of its
  # class, its subclasses' included; the prototypes of the classes whose superclass is my subject's
  # class, sorted by class name (the page's own order of its classes is the engine's).
  _childrenOfMySubject: ->
    @inspectedObject.childrenCarriedByCopiesAndSaves()

  _instancesOfMySubject: ->
    Array.from @inspectedObject.constructor.instances

  _subclassesOfMySubject: ->
    ObjectListWdgt.subclassesOf @inspectedObject

  # THE DIRECT SUBCLASSES of the class whose prototype is `prototype`, their prototypes, sorted by class
  # name: every class of the page (allClassFunctions) whose superclass is that class. The one derivation
  # of a class's subclasses, a Subclasses list's (_subclassesOfMySubject) and a Remove's guard that a
  # class made here has none (PackageRef.whyClassCannotBeRemoved). A query.
  @subclassesOf: (prototype) ->
    names = (each.name for each in allClassFunctions() when each.__super__ is prototype)
    (classNamed(name).prototype for name in names.sort())

  # ... and the code browser's three, each made afresh at every read, so a row's value is found again by
  # what it names (_objectOfRow). The PACKAGES, my subject the packages (PackagesRef): a PackageRef per
  # part this artifact ships, in the order the page's manifest names them (PartsRegistry.partNames), a
  # part not loaded yet among them.
  _packagesOfMySubject: ->
    (new PackageRef name for name in world.parts.partNames())

  # A package's CLASSES, my subject a package (PackageRef): the prototypes of its classes this page
  # defines, sorted by class name as Subclasses are -- the package's own statement of its classes
  # (PackageRef.namesOfMyClasses: the source vault's, each a class's prototype through boot's name
  # lookup, classNamed), so neither a source whose class this page has not defined yet (a lazy part's,
  # as it arrives) nor the meta-system's own Class, which is no Fizzygum class, is listed; the classes it
  # names that the page does not define yet (a lazy part not loaded) are not listed either. A lazy part
  # not loaded yet has no class defined: its list is empty.
  _classesOfMySubject: ->
    (classNamed(name).prototype for name in @inspectedObject.namesOfMyClasses() when classNamed(name)?)

  # A class's CATEGORIES, my subject a class's prototype: "all" first (a CategoryRef with no name: every
  # member of the class), then a CategoryRef per category of the class's record, in the order a reader
  # meets them (Class.categories: its markers' names, then any other category a METHOD stands in). A
  # class that names no category lists "all" alone.
  _categoriesOfMySubject: ->
    holder = @inspectedObject
    named = (new CategoryRef holder, name for name in holder.constructor.class.categories())
    [new CategoryRef holder].concat named

  # MY LIST, built from my labels and added at `atIndex` among my children (_rereadNoSettle says where,
  # and has removed what it replaces). A member list's look, its tag column empty (objectRowFactsOf); a
  # click dispatches chooseRow; no double-click of its own (a click already opens the object); a row
  # asked what it opens in a new inspector asks objectToOpenInANewInspector. Dressed as a view's list,
  # and, on a value's subject, as a value's list (_standAsAValuesListNoSettle).
  _buildListNoSettle: (atIndex) ->
    @list = new ListWdgt @labels.slice(),
      target: @
      action: "chooseRow"
      memberFactsQuery: "objectRowFactsOf"
      newInspectorQuery: "objectToOpenInANewInspector"
    MemberListWdgt.dressAsAViewsList @list
    @_standAsAValuesListNoSettle()
    @_addNoSettle @list, atIndex: atIndex, layoutSpec: @list.divisionBox('y')

  # A VALUE'S LIST STANDS AT ONE WIDTH. My subject a value of the tool (InspectorWdgt.isAValueOfTheTool:
  # the packages, a package), I am its inspector's one view (InspectorWdgt._views), so no chooser band and no
  # toggles band stands in my column, and a view's list is dressed to a chrome target's square
  # (MemberListWdgt.dressAsAViewsList): my column would desire about that square's 44 px. So my list
  # desires inspectorValueListWidth across instead, a theme metric and never its labels' width, so the
  # longest name widens no column, and a longer label is cut off with "…" in its row, as a member row's
  # name is (ListWdgt: its member rows are as wide as it is). Its least stays the square, so a drag of the
  # column divider narrows my column as it narrows any. Every other list of mine stands in a column whose
  # chooser gives it its width. A core on my fresh list, before I add it (an orphan's box setter
  # schedules nothing).
  _standAsAValuesListNoSettle: ->
    return unless InspectorWdgt.isAValueOfTheTool @inspectedObject
    theme = WorldWdgt.theme
    side = theme.minimumTargetSize
    least = new Point side, side
    desired = new Point theme.inspectorValueListWidth, side
    @list.setMinAndMaxBoundsAndSpreadability least, desired, DivisionStackLayoutSpec.SPREADABILITY_SPACERS

  # my cut-notice band in step with my list (_rereadNoSettle has removed the one standing in me): a
  # fresh one after my list, before my verbs band (else at my end), when I list `listed` of `count`
  # objects (MemberListWdgt.cutNoticeBandFor), and none otherwise
  _buildCutNoticeNoSettle: (listed, count) ->
    @cutNoticeBand = MemberListWdgt.cutNoticeBandFor listed, count
    @_addNoSettle @cutNoticeBand, atIndex: @_indexOfMyVerbsBand(), layoutSpec: @cutNoticeBand.divisionBox('y')  if @cutNoticeBand?

  # WHAT MY LIST SHOWS BESIDE A ROW'S NAME (my list's memberFactsQuery): no kind tag, and not dimmed.
  objectRowFactsOf: (ignored) ->
    kindTag: ""
    dimmed: false

  #: choosing

  # A CLICK on a row: ListWdgt.select hands me the row's LABEL and the PLACE the row carries (its
  # element's index in the list that built it; undefined for a hand-made row). I ask BOTH: the place
  # makes two rows that read alike two (a label alone cannot say which was pressed), and the label makes
  # a row of a stale list no choice -- a row of a list a person took out of me, still dispatching here,
  # whose place in my labels now reads another label. A row keeps naming its own object when a row
  # above it left the list, since its place was fixed at the build. Three rules, so a row is honoured
  # only while it is true:
  #   holding NO objects (I am a copy or a restore), I derive them now: labels the same as my list's,
  #   in order, and I hold those objects and go on; otherwise my list is stale, so it is built again
  #   from the derivation and NOTHING is chosen;
  #   my label at the row's place must be the label pressed: then my object there is the row's; else --
  #   a hand-made row, the placeholder row (my labels are none), a stale list's row -- NO choice;
  #   the object must still be in my derivation as it stands now (a child of my subject still, still
  #   registered, still a subclass); one that is not is NO choice, as a member list's label that names
  #   no member is.
  # No choice removes what followed my inspector (InspectorBrowserWdgt.showChoice, with no subject), after any
  # settle of mine, as every gesture asks it. The second and third rules are a query (_objectOfRow), which
  # what a row opens in a new inspector asks too, of the objects I hold (objectToOpenInANewInspector);
  # the first rule's derivation, which labels every object again and so runs a person's code (a listed
  # widget's injected colloquialName), is the press's alone, as holding the objects and building my list
  # again are. My verbs follow the row chosen, once I hold my objects (a stale list read again reflects
  # them itself). An object that names PARTS it needs before it can be shown (a package, its own:
  # InspectorWdgt.partsNeededToShow, which asks a value of the tool alone, never a class's prototype) is
  # chosen once they are in (_chooseOnceItsPartsAreIn).
  chooseRow: (label, place) ->
    unless @objects?
      {objects, labels} = @_derivedRows()
      if labels.length is @labels.length and labels.every((each, i) => each is @labels[i])
        @objects = objects
      else
        @_settleLayoutsAfter => @_rereadNoSettle()
        InspectorBrowserWdgt.showChoice @, undefined
        return
    @verbsBand?.reflectVerbs()
    object = @_objectOfRow @objects, label, place
    parts = InspectorWdgt.partsNeededToShow object
    if parts.length then @_chooseOnceItsPartsAreIn object, parts else InspectorBrowserWdgt.showChoice @, object
    return

  # A CHOICE OF `object` ONCE THE PARTS IT NAMES ARE IN (`parts`: a package's own, which on index.html
  # and on a production tree may be a lazy part not loaded yet, whose classes the source vault holds
  # none of -- decision D15: a package not loaded yet is listed, a plain row like any other, and its
  # choice loads it). They are awaited the tool's one way (InspectorBrowserWdgt.whenPartsAreIn, over
  # PartsRegistry.whenAllLoaded), which runs the choice INLINE when they are in already, so there --
  # every part of the suite's all-eager pages -- the choice is made at the press, as any other row's.
  # Otherwise what followed my inspector goes at the press, as after a choice of no subject
  # (InspectorBrowserWdgt.showChoice: nothing follows me while the parts load), and the choice is made
  # as they arrive, only while I am not destroyed and while the row pressed is still my list's choice,
  # standing for that very object (_chosenObject): a person may destroy me, or what holds me, during
  # the wait (the door-callback law, PartsRegistry's header), press another row of mine, or have my list
  # read again, whose fresh list chooses nothing -- and then nothing is chosen. A load that fails says
  # so in a bubble by the hand, under the same two conditions. A window CLOSED during the wait is filed
  # whole, not destroyed (Widget.close: into the bin, from where a person takes it back), so the choice
  # is made in it there, and it comes back showing the package chosen.
  _chooseOnceItsPartsAreIn: (object, parts) ->
    chosenAtThePress = InspectorBrowserWdgt.whenPartsAreIn parts, @, (=> @_chosenObject() is object), =>
      InspectorBrowserWdgt.showChoice @, object
    InspectorBrowserWdgt.showChoice @, undefined  unless chosenAtThePress
    return

  # THE OBJECT A PRESSED ROW STANDS FOR among `objects` (mine, parallel to my labels), or undefined:
  # the object at the row's `place` while my label there is the row's `label`, and only while it is
  # still in my derivation as it stands now (chooseRow's second and third rules): some object the
  # derivation answers stands for it (_standsFor). A query.
  _objectOfRow: (objects, label, place) ->
    object = objects[place]  if @labels[place] is label
    return undefined  unless object?
    object  if @[@derivationName]().some (each) -> ObjectListWdgt._standsFor each, object

  # Does `each`, an object a derivation of mine answers, stand for `object`: IS it, or, a value of the
  # tool made afresh at that read (InspectorWdgt.isAValueOfTheTool: a package, a category; never a
  # class's prototype, which is never asked a value's question), names the same thing (sameSubjectAs)?
  # The one statement of a row's object found again in a fresh read: a press's (_objectOfRow) and a code
  # change's (_followTheCodeNoSettle). A query.
  @_standsFor: (each, object) ->
    each is object or (InspectorWdgt.isAValueOfTheTool(each) and each.sameSubjectAs(object) is true)

  # WHAT A ROW OF MINE OPENS IN A NEW INSPECTOR (my list's newInspectorQuery:
  # ListWdgt.toOpenInANewInspectorBy hands me the row's label and place): the object its press would
  # choose among the objects I HOLD, by chooseRow's second and third rules (_objectOfRow: my label at
  # the row's place the row's, the object still in my derivation), named by the row's label, the words
  # it shows; undefined where that press would choose nothing. Holding no objects -- a copy or a
  # restore of me, before its first press -- my rows name nothing yet: I derive no rows again for the
  # question. A menu that offers the row is built on its answer (Widget.buildContextMenu,
  # buildHierarchyMenu), and deriving my rows LABELS every listed object (_derivedRows), running a
  # person's code (a listed widget's injected colloquialName, which can throw), so the answer reads what
  # I hold -- the third rule reads my derivation's objects alone, labelling none -- and a menu build
  # runs nothing of a person's. A Cmd-click on such a row is a plain press, whose own derivation holds
  # the objects from then on (chooseRow's first rule). A query, as the press is not: it never builds my
  # list again, and holds no objects.
  objectToOpenInANewInspector: (label, place) ->
    object = @_objectOfRow @objects, label, place  if @objects?
    {subject: object, name: label}  if object?

  # THE CATEGORY OF MY SUBJECT'S MEMBER `name` CHOSEN, as a person's click on its row chooses it: I am a
  # class's CATEGORIES list, the first view of an inspector on a class's prototype, and the door on a
  # member goes through me (InspectorBrowserWdgt.chooseMember: the member is chosen next in the list my
  # choice opens). A METHOD goes through the category it stands in as the class that holds it files it
  # (MemberListWdgt.categoryOfMember, the rule a category's list filters by, so the method is in the
  # list that opens), where a row of mine stands for that category; every other member through "all",
  # my first row, which lists them all: a method in no category, one filed under a name my subject's
  # class names nowhere (a superclass's method, under a category of the superclass's own), and a member
  # no category's list holds -- a FIELD (decision D8), a root class's default `constructor` -- for which
  # that rule answers no category. Its row, found by its place, since a category may read
  # as "all" does (ListWdgt.rowAt), is chosen as a click on it chooses it, so what follows my inspector
  # shows the category, and the browser brings it into view -- unless it is my list's choice already and
  # what follows my inspector shows it (a class's lone "all", chosen as I opened: markMyLoneChoice, its
  # list following my inspector) -- and scrolled whole into my list's view (_chooseRowAt, the tail my two
  # doors share). Answers
  # whether the category stands chosen: false, nothing pressed, from any list of mine but a categories
  # one, for a name my subject does not answer, and while I hold no objects or my list stands in no
  # child of mine.
  chooseTheCategoryOfMember: (name) ->
    return false  unless @derivationName is "_categoriesOfMySubject" and @objects? and @list?.parent is @
    holder = @inspectedObject
    return false  unless name? and name of Object holder
    category = MemberListWdgt.categoryOfMember holder, name
    place = (k for each, k in @objects when category and each.name is category)[0] ? 0
    @_chooseRowAt place

  # THE ROW READING `label` CHOSEN as a person's click on it chooses it: a door for a choice made for
  # the person, through which the browser's find walks the code browser's lists, a package's row in the
  # packages' and a class's in a package's (InspectorBrowserWdgt._chooseRowIn). The first row of my list
  # that reads it, found by its place among my labels (a package's name and a class's are each one row's
  # own), chosen and scrolled into view as my categories' door chooses its row (_chooseRowAt): a row that
  # is my list's choice already and followed is not pressed again. Answers whether it stands chosen: false
  # while my list stands in no child of mine (a person took it out: it is theirs, and nothing of it is
  # touched), and for a label none of my rows reads.
  chooseRowLabelled: (label) ->
    return false  unless @list?.parent is @
    @_chooseRowAt @labels.indexOf label

  # MY ROW AT `place` CHOSEN, the tail my two doors share (chooseTheCategoryOfMember, chooseRowLabelled):
  # pressed (my list's select, which hands me the row: chooseRow, so what follows my inspector shows its
  # object) -- unless it is my list's choice already and what follows my inspector shows its object
  # (InspectorBrowserWdgt.showsAfter, the one rule of a row chosen already), so nothing is pressed again,
  # nothing reloaded and nothing settled; a row my list has chosen that nothing follows (a person took
  # the step after mine out, or picked up what showed it) is pressed again, as a click on it presses it,
  # and no other row's choice is dropped for it --, then scrolled whole into my list's view, read off the
  # geometry that choice's settle left, as a member list's door scrolls its member's row
  # (MemberListWdgt.chooseMember). Answers whether the row stands chosen after: false where no row stands
  # at that place, and where the press chose nothing (a copy's stale list, read again by its first
  # press, whose fresh list selects nothing: chooseRow).
  _chooseRowAt: (place) ->
    row = @list.rowAt place
    return false  unless row?
    @list.select row  unless @list.selected is row and InspectorBrowserWdgt.showsAfter @, @objects?[place]
    return false  unless @list.selected is row
    @list.scrollRowIntoView row
    true

  # MY LONE CHOICE, MARKED AND ANSWERED: a LIST OF ONE NEEDS NO CHOICE where its one row is the whole of
  # my subject -- a class's CATEGORIES list of a class that names no category, its one row "all", every
  # member of the class (decision D13) -- so that row is chosen as I open, by my inspector's browser,
  # never by me on my own: a choice adds an inspector after mine, which is the browser's to place, in
  # its own settle (InspectorBrowserWdgt._chooseALoneChoiceNoSettle, through my inspector:
  # InspectorWdgt.markMyViewsLoneChoice). Here my row is marked chosen, dispatching nothing
  # (ListWdgt.markSelected), so it reads as a pressed row would to every reader of my choice
  # (chosenRowLabelFor, my inspector's trail and its reveal of my chosen row), and the object it stands
  # for is answered, for the browser to show. AS I OPEN (decision D13's words: "chosen as the list
  # opens"): only at the first time my browser asks after an opening of mine (_loneChoiceUnasked, set by
  # every read of my list and by my reload, cleared by that ask, whatever it answers) -- so a person's
  # gesture that opens me again (my inspector's lit Categories toggle, my class chosen again) chooses
  # "all" again as my first opening did, while a departure that leaves my inspector its browser's last
  # step with my row unchosen -- a column after mine destroyed, a body picked up -- opens nothing and
  # chooses nothing; a copy or a restore of me, shown as carried, makes none before a press reads it.
  # Nothing is marked, and undefined answered, while any row of mine is chosen already, while my list
  # stands in no child of mine (a person took it out of me), and while I hold no objects. Only a
  # categories list has such a row: a list of one child, one class or one package is a list a person
  # chooses in.
  markMyLoneChoice: ->
    opening = @_loneChoiceUnasked
    @_loneChoiceUnasked = false
    return undefined  unless opening and @derivationName is "_categoriesOfMySubject" and @objects?.length is 1
    return undefined  unless @list?.parent is @ and !@list.selected?
    row = @list.rowLabelled @labels[0]
    return undefined  unless row?
    @list.markSelected row
    # a row chosen is a state my verbs read: the band reflects it, as every other choice of mine does
    @verbsBand?.reflectVerbs()
    @objects[0]

  #: testing

  # DO I LIST NOTHING? My derivation answered no object as I last read it: my labels, parallel to my
  # objects and carried by copies and files, are none (my list then shows its placeholder row). Asked by
  # the inspector that shows me as the view a walk keeps (InspectorWdgt._keepTheWalksViewNoSettle: a
  # walk whose view lists nothing shows its first view instead).
  listsNothing: ->
    @labels.length is 0

  # DO I STAND ON THE CLASS `klass`: is my subject the class, its prototype -- my Categories, Instances
  # or Subclasses list of it -- or a value of the tool held by either (InspectorWdgt.isASubjectOfTheClass)?
  # Asked of every live widget before a class made here is removed, which destroys each that does
  # (InspectorBrowserWdgt.destroyEveryToolOn, asked by PackageRef.removeClass): a list of a package's
  # classes stands on no class, and reads its rows again
  # at the code change the Remove tells (_followTheCodeNoSettle).
  standsOnTheClass: (klass) ->
    InspectorWdgt.isASubjectOfTheClass @inspectedObject, klass

  #: choosing

  # THE LABEL OF MY CHOSEN ROW, while that row chose `subject`, else undefined: my list's selected row
  # (ListWdgt.selected), honoured as chooseRow honours a press -- my label at the row's place is the
  # row's own -- and, while I hold my objects, only when my object there IS `subject`: the step after
  # my inspector in its browser may be another than the one my row chose (a person took the inspector
  # my row chose out of the browser, and the next one now follows mine), and that step names nothing of
  # mine. A copy or a restore of me holds no objects until its first press (my header says why), and
  # its row, true at its place, is taken for what it chose. Asked by my inspector, as it names the
  # choice made in me on its browser's trail and keeps a walk's view (InspectorWdgt.nameOfMyChoice,
  # titleOfMyChoice).
  chosenRowLabelFor: (subject) ->
    row = @list?.selected
    return undefined  unless row? and @labels[row.argumentToAction1] is row.labelString
    row.labelString  unless @objects? and @objects[row.argumentToAction1] isnt subject

  # NO ROW OF MINE IS CHOSEN any more: my inspector chose something else after itself (its class button
  # pressed, InspectorWdgt.chooseMyClass; a class's Comment chosen, InspectorWdgt.showViewNamed). My
  # choice is dropped (_dropMyChoice); nothing is derived again, and no lone choice is offered again: what
  # follows my inspector shows its other choice. Paint only.
  clearChoice: ->
    @_dropMyChoice()

  # MY SUBJECT CHOSEN AGAIN (my inspector's reload, InspectorWdgt._reloadNoSettle, inside its browser's
  # settle, which removed what followed it): my choice dropped, and my LONE CHOICE offered again
  # (_loneChoiceUnasked), a person's choice of my subject again opening me again, so my browser's seat
  # chooses a class's lone "all" again, as when I first opened. Paint only, and a field of my opening.
  _reloadNoSettle: ->
    @_dropMyChoice()
    @_loneChoiceUnasked = true
    return

  # my list's selection dropped (ListWdgt.clearSelection) and my verbs following it: the one statement
  # clearChoice and my reload share. Paint only.
  _dropMyChoice: ->
    @list?.clearSelection()
    @verbsBand?.reflectVerbs()
    return
