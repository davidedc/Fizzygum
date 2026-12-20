# A MEMBER LIST: an inspector's view of one object's members -- which ones it has, as a list of
# rows, each a kind tag and the member's name -- and, for a subject whose members are edited
# (MemberRef.canEdit), the gestures that change WHICH members it has: Add… Duplicate… Rename…
# Remove. A row chosen is a CHOICE (InspectorBrowserWdgt.showChoice): the inspector after mine shows
# that member (a click: its editor, MemberEditorWdgt) or that member's value (a double-click, when
# the value has members to show: an object, or a class), so I show no member's code myself. I stand
# in an inspector (InspectorWdgt) whose subject is my inspectedObject, its first view; picked out of
# it, I still list and edit it.
#   Top to bottom, the elements of a vertical DIVISION stack (StackLayoutEngine), each a band of mine
# or my list: my TOGGLES band (BandWdgt), my member LIST, which takes the slack, my CUT-NOTICE band
# when my list cuts an indexed subject's items, and my VERBS band (ListVerbsBandWdgt: a drawn icon
# button per verb I offer, verbsOffered) when my subject's members are edited. I have no layout of my
# own. In an inspector I paint nothing -- my bands paint their rules, and the browser paints the body
# under all of us -- and standing anywhere else I paint that body myself (InspectorBodyAppearance):
# one body under my bands, one shadow.
#   A CATEGORY'S LIST (my category: an inspector on one method category of a class, CategoryRef) lists
# that class's METHODS filed under the category, with Inherited the superclasses' methods each of them
# files under the same name (_filteredMemberNames); an Add… there adds a method in it (addProperty); and
# it follows its category's rename (_followMyCategoryNoSettle). On a class's prototype, a menu over a
# row of a method the class itself holds offers "Move to category" (addMenuEntriesForMemberRow), a
# submenu of the class's other categories, whose press moves the method (moveMemberToCategory).
#   My TOGGLES (LabelledToggleWdgt) show my member FILTER -- Methods, Fields (none in a category's
# list), Inherited, Own props only (none for a class's prototype, whose every member is its class's)
# -- whose one truth is my
# showing* fields. A click on a toggle runs its action (toggleShowing*), which flips that field and
# RE-FILTERS me (_refilterMembers): my member list is rebuilt from the filter as it stands,
# every other child of mine stays the same widget, and every toggle is shown its field. Adding,
# duplicating, renaming or removing a member re-filters me the same way. A re-filter's fresh list
# selects nothing, so what followed my inspector for its selection goes (InspectorBrowserWdgt.showChoice,
# with no subject): every gesture of mine asks the browser AFTER its own settle, never inside it.
#   Each edit is ONE step of the member's reference (MemberRef.of: an object's member through the
# instance edit protocol, a class's through its meta-object, recorded), which makes the edit, tells
# once, and answers true: a step that refuses (a name a new member cannot take, a class's member with
# no source to copy) changes nothing and throws
# its words, which the gesture says beside the hand (Refusal.saidBy), so it neither re-filters
# nor drops the selection.
#   A NEW member's name -- the one an Add…, a Duplicate… or a Rename… gives -- is one my subject does
# not already answer, its own or inherited (MemberRef.whyNameCannotBeTaken refuses an answered one, in one
# sentence): no gesture of mine overwrites a member or stands an own one over an inherited one. My
# subject's own version of an inherited member is made by choosing that member and pressing Save.
#   Where a class of my subject's chain draws a LINE (a tool's ends at MarkWdgt: prototypesListedFor), my
# list with Inherited on ends at it, and no gesture of mine, nor a Save, makes my subject's class a member
# under a name a class above the line holds (ClassMemberRef.whyNameIsAboveTheLine).
class MemberListWdgt extends Widget

  # the object whose members I list, and deliberately not called `target`: `@target` elsewhere means
  # information flow (a dataflow consumer, a dispatch receiver) or a tracked reference edge, and
  # reading one as the other is the hazard this name exists to remove
  inspectedObject: undefined
  # the METHOD CATEGORY I list, a category's name as my subject's class's record keeps it
  # (Class.categories), CategoryRef.SCRIPTING_API_ROW to list the class's scripting-API calls (Add… off
  # there: a method joins them by its marker, whyVerbDoesNotApply), or undefined to list every member: a
  # CATEGORY's list, on a class's prototype
  # (InspectorWdgt._newCategoryMemberList), lists only the methods of that category (_filteredMemberNames),
  # has no Fields toggle (fields stand in no category) and adds a METHOD there (addProperty). A
  # configuration given as I am built (opts.category), an own field only then, so a copy and a save
  # carry it, written again only where it follows its category's rename (_followMyCategoryNoSettle)
  category: undefined
  # my member list (a ListWdgt in member mode), built again at every re-filter
  list: undefined
  # my band saying my list cuts an indexed subject's items, built only when it does
  cutNoticeBand: undefined
  # my VERBS band (ListVerbsBandWdgt), my last cell, built once, only while I offer a verb
  # (verbsOffered): its buttons follow what my verbs act on (verbApplies) whenever I ask it to
  # reflect them
  verbsBand: undefined

  # my filter's TOGGLES (LabelledToggleWdgt), each ON exactly while the showing* field it stands for
  # is true (_reflectFiltersOnToggles). A class's prototype gets no own-props toggle, and a category's
  # list no fields toggle, so that field stays undefined there.
  showMethodsToggle: undefined
  showFieldsToggle: undefined
  showInheritedToggle: undefined
  showOwnPropsOnlyToggle: undefined

  # my member FILTER (_filteredMemberNames), and the one place its state lives: my toggles show it,
  # and a toggle's action flips it here (toggleShowing*).
  showingFields: true
  showingMethods: true
  showingInherited: false
  showingOwnPropsOnly: false

  # MY CHOSEN MEMBER FOLLOWED A CODE CHANGE AND STANDS UNSEEN YET: true from a re-filter that followed the
  # members I list and marked the member chosen in me again (_followMyMembersNoSettle) -- a fresh list
  # shows its first rows, and the row can stand below them -- until the change's settle is done and the
  # row is brought into view (noteCodeChangeSettled). A moment of one notification, which neither a copy
  # nor a file carries.
  _followedChoiceUnrevealed: false

  # the moment of a code change (_followedChoiceUnrevealed), never carried
  @serializationTransients: ["_followedChoiceUnrevealed"]
  @copyTransients: ["_followedChoiceUnrevealed"]

  # At most this many ITEMS of an indexed subject are listed, and at most this many objects in an
  # object list (ObjectListWdgt): a person scrolls a list, and no list of a million rows is one -- a
  # surface's pixel buffer, reached by drilling into a canvas, holds millions, and every row is a
  # widget. A cut list is said in a cut-notice band (cutNoticeBandFor).
  @MOST_ITEMS_LISTED: 1000

  # THE CUT-NOTICE BAND of a list that shows `listed` of `count` things, or undefined when it shows
  # them all: the one statement of the band both list views build (mine and ObjectListWdgt's). Its text
  # gives way as an inspector's title does (BandWdgt's `gives` item): the band's spring, cropped with
  # "…" where the band is narrower than it, so its length is in none of the list's widths. As tall as an
  # inspector's header, its rule along its top.
  @cutNoticeBandFor: (listed, count) ->
    return undefined unless count > listed
    theme = WorldWdgt.theme
    noticeText = new StringWdgt ("The first " + listed + " of " + count + " items are listed."), fontRole: theme.fonts.buttonLabel
    new BandWdgt theme.inspectorHeaderHeight, [theme.inspectorHeaderInset, {gives: noticeText}, theme.inspectorHeaderInset], rule: "top"

  # A LIST DRESSED AS A VIEW'S: it takes no drops; it wears the inspector's pane roles
  # (ViewportWdgt.wearPaneRoles; its plane wears them too), read as it paints and kept by name, so the
  # body and the bands' rules show through it; and its division box is a chrome target's side square,
  # least and desired, and grows to any size, so the slack of the view's stack is the list's. The one
  # statement both list views dress their list by (mine and ObjectListWdgt's).
  @dressAsAViewsList: (list) ->
    list.disableDrops()
    list.wearPaneRoles fill: "inspectorPaneFill", stroke: "inspectorPaneStroke"
    side = WorldWdgt.theme.minimumTargetSize
    square = new Point side, side
    list.setMinAndMaxBoundsAndSpreadability square, square, DivisionStackLayoutSpec.SPREADABILITY_SPACERS

  #: initialization

  # The subject is my identity, my one positional parameter; opts.category, the method category I list
  # (my field says what it is), my one configuration, assigned only when given. My own division box takes
  # my inspector's slack: its most size is large, while my least and desired sizes are my bands' and my
  # list's, which the stack derives.
  constructor: (@inspectedObject, opts = {}) ->
    super()
    @category = opts.category  if opts.category?
    @appearance = new InspectorBodyAppearance @
    @setMinAndMaxBoundsAndSpreadability (new Point 1, 1), (new Point 1, 1), DivisionStackLayoutSpec.SPREADABILITY_SPACERS
    @_buildAndConnectChildren()

  #: drawing

  # MY SHADOW IS THE BODY'S BOX, my parts' silhouettes left out, while I paint the body
  # (InspectorBodyAppearance.castsOnlyTheBody says when, and its header why); otherwise my base's pass.
  _fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow: (aContext, clippingRectangle, appliedShadow) ->
    if @appearance.castsOnlyTheBody appliedShadow
      @paintIntoAreaOrBlitFromBackBuffer aContext, clippingRectangle, appliedShadow
    else
      super

  #: initialization

  # Build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns
  # settled). Built once, at construction: a filter change or a member add / duplicate / rename /
  # remove rebuilds only my member list (_refilterMembers), and every other child stays.
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->
    theme = WorldWdgt.theme

    # my filter's toggles, the ones my class says a list like me shows (filterTogglesFor), each with its
    # fixed face and the one action that flips its field, held in its field, in a band of toggles
    # (BandWdgt.toggleBandItems); the state each shows is set from my filter once they all exist
    # (_reflectFiltersOnToggles, below)
    toggles = for [face, action, field] in MemberListWdgt.filterTogglesFor @inspectedObject, @category
      @[field] = new LabelledToggleWdgt target: @, action: action, face: face
    @_addCellNoSettle new BandWdgt theme.toggleBandHeight, (BandWdgt.toggleBandItems toggles), rule: "bottom"
    @_reflectFiltersOnToggles()

    @_buildAndConnectMemberList()

    # my cut notice, when my list cuts an indexed subject's items, so the list never reads as the whole
    # collection
    {items, itemCount} = @_subjectsItemsAndNames()
    @cutNoticeBand = MemberListWdgt.cutNoticeBandFor items.length, itemCount
    @_addCellNoSettle @cutNoticeBand  if @cutNoticeBand?

    # my verbs band, when I offer a verb (verbsOffered: none while my subject's members are edited by
    # no step), its buttons' enabled states then reflected: a fresh list selects nothing, so all but
    # Add… are disabled
    if (Object.keys @verbsOffered()).length > 0
      @verbsBand = new ListVerbsBandWdgt @
      @_addCellNoSettle @verbsBand
    @verbsBand?.reflectVerbs()
    @_invalidateLayout()

  # MY FILTER'S TOGGLES for a list on `subject` listing `category` (undefined: every member), in my
  # toggles band's order, each a row: its FACE, the ACTION that flips the showing* field it stands for,
  # and the FIELD of mine that holds it. A question of my class, so the code browser reads the toggles a
  # class's list shows before one stands (InspectorBrowserWdgt._codePathWidth: their band's width), from
  # these rows, never from a copy of them; my build reads them as it builds them. Methods; Fields, but
  # in a CATEGORY's list (a category groups methods, and no field stands in one: decision D8, so a
  # toggle there could only change nothing); Inherited; Own props only, but on a CLASS'S PROTOTYPE
  # (every member it lists is its class's).
  @filterTogglesFor: (subject, category) ->
    # hand-list-sanctioned: a toggle's face, its action and its field; an unnamed action reads dead
    # (check-dead-methods.js), and a stale field throws as every list builds (_reflectFiltersOnToggles
    # reads it unguarded: SystemTest_macroCodeBrowserCategoriesListAndFilter)
    toggles = [["Methods", "toggleShowingMethods", "showMethodsToggle"]]
    # hand-list-sanctioned: a toggle's face, its action and its field; an unnamed action reads dead
    # (check-dead-methods.js), and a stale field drops the toggle from a list's toggles read by name
    # (SystemTest_macroCodeBrowserCategoriesListAndFilter, under "all")
    toggles.push ["Fields", "toggleShowingFields", "showFieldsToggle"]  unless category?
    # hand-list-sanctioned: a toggle's face, its action and its field; an unnamed action reads dead
    # (check-dead-methods.js), and a stale field throws as every list builds (_reflectFiltersOnToggles
    # reads it unguarded: SystemTest_macroCodeBrowserCategoriesListAndFilter)
    toggles.push ["Inherited", "toggleShowingInherited", "showInheritedToggle"]
    # hand-list-sanctioned: a toggle's face, its action and its field; an unnamed action reads dead
    # (check-dead-methods.js)
    toggles.push ["Own props only", "toggleShowingOwnPropsOnly", "showOwnPropsOnlyToggle"]  unless isAClassPrototype subject
    toggles

  # a child of mine added as the next element of my vertical division stack
  _addCellNoSettle: (cell) ->
    @_addNoSettle cell, layoutSpec: cell.divisionBox('y')

  #: verbs

  # MY VERBS (my verbs band's protocol, ListVerbsBandWdgt): the TABLE of the verbs I offer, each the
  # name of my method that performs it and the words that say it -- all four while my subject's members
  # are edited (MemberRef.canEdit), none otherwise, and then I have no band. A subject whose members no
  # step edits gets a READ-ONLY list, which is the honest presentation rather than a degraded one;
  # offering controls that could only refuse is worse than offering none (the same reasoning
  # `createDesktop` uses to skip an app icon a profile cannot provide). Add…, Duplicate… and Rename…
  # open a prompt, so their words end in "…"; Remove removes at once. The prompts and their refusals
  # are below (MY EDITS).
  verbsOffered: ->
    return {} unless MemberRef.canEdit @inspectedObject
    {
      add: {action: "addPropertyPopout", words: "Add…"}
      duplicate: {action: "duplicatePropertyPopout", words: "Duplicate…"}
      rename: {action: "renamePropertyPopout", words: "Rename…"}
      remove: {action: "removeProperty", words: "Remove"}
    }

  # DOES `verb` APPLY NOW? While I offer it (verbsOffered) and nothing says it does not
  # (whyVerbDoesNotApply, my one statement of my verbs' state, which my verbs band reads too), so a
  # button stands enabled exactly where its press acts, and its tooltip and the bubble a press on it
  # raises say why where it does not.
  # My verbs band reflects me (ListVerbsBandWdgt.reflectVerbs, which asks my whyVerbDoesNotApply) at
  # each seat I know of where that changes: my build, whose fresh list selects nothing; each selection
  # (selectionFromList, a row that names no member included); each re-filter, whose fresh list selects
  # nothing; my choice dropped (clearChoice, and my reload: _reloadNoSettle); and every STEP taken on
  # a member of my subject -- an add, a duplicate, a rename or a remove in any member list on it, mine
  # or another's, and a member editor's Save -- each of which ends in one notification
  # (MemberRef._notifyOfEdit, which asks noteMembersMayHaveChanged).
  #   What no step makes is NOT seen: a run of typed code (a member editor's run rows) and a write of
  # the product's own (a menu's colour written onto my subject) can make an inherited member its own
  # or take one away, and my buttons then show what they showed until my next seat -- the next choice
  # asks again, and so does a press on a button left disabled, which finds no reason and has my band
  # reflect again. The actions ask the same question when pressed, since other callers reach them
  # directly, so a button that shows a stale state never acts on a member it cannot.
  verbApplies: (verb) ->
    @verbsOffered()[verb]? and !@whyVerbDoesNotApply(verb)?

  # WHY `verb`, one I offer, DOES NOT APPLY NOW, in words placed for a tooltip and a bubble, or undefined
  # EXACTLY while it applies: the ONE statement of my verbs' state (my verbs band's protocol,
  # ListVerbsBandWdgt), read by my verbApplies, by my band as it reflects my buttons (the reason its
  # button's tooltip's second paragraph) and by a press on a disabled button, which says it beside the
  # hand. ADD applies while the category I list stands (_myCategoryStands: always, for a list of every
  # member), so no method is filed under a name my subject's class lists no more. DUPLICATE, RENAME and
  # REMOVE act on the SELECTED member, so they apply only while my list's selection names one
  # (_selectedMemberName: not with nothing selected, nor on my placeholder row), and then only where my
  # member reference can act on it (MemberRef.whyItCannotBe: a member my subject OWNS, never
  # `constructor`). A name of data (a category's) quoted, as a message that starts with a member's
  # name quotes it (MemberRef.whyNameCannotBeTaken says why).
  whyVerbDoesNotApply: (verb) ->
    if verb is "add"
      if @category is CategoryRef.SCRIPTING_API_ROW
        return "a method joins the\nscripting API by the\nlast line of its comment,\n\"# scripting API\", with\nits values test"
      return undefined  if @_myCategoryStands()
      return '"' + @category + '" is no category\nof ' + @inspectedObject.constructor.name + " now: nothing\ncan be added in it"
    name = @_selectedMemberName()
    return ListVerbsBandWdgt.nothingChosenWords "a member", verb  unless name?
    done = {duplicate: "duplicated", rename: "renamed", remove: "removed"}[verb]
    MemberRef.of(@inspectedObject, name).whyItCannotBe done

  # A STEP WAS TAKEN ON A MEMBER OF `holder` (MemberRef._notifyOfEdit, the one notification every step
  # ends in: an add, a duplicate, a rename, a remove, a Save, a class method's move to a category,
  # ClassMemberRef.moveToCategory): which members it has, or which of them it owns, may have changed, so
  # every member list on it asks its verbs again -- the member chosen in one may be the member another
  # list's step removed, added back or duplicated, or the member a Save made its own. Every one there
  # is, wherever it stands (my class's instances, the registry every widget class keeps): a step knows
  # no list it was taken in. The list a step was taken in re-filters too (_refilterMembers), which asks
  # again once its fresh list stands. Paint only. (A class's categories lists hear a step on the class
  # through the step's other part, the world's notification: ObjectListWdgt._codeChangedNoSettle.)
  @noteMembersMayHaveChanged: (holder) ->
    MemberListWdgt.instances.forEach (each) ->
      each.verbsBand?.reflectVerbs()  if each.inspectedObject is holder
    return

  #: filtering

  # My toggles' ACTIONS, one per toggle (a toggle hands itself in slot 1; none of them needs it).
  # Each flips the filter field its toggle stands for and re-filters me, in ONE settle: the field is
  # the filter's truth, and the re-filter shows every toggle its field (_reflectFiltersOnToggles).
  # Then, after that settle, what followed my inspector for my old list's selection goes: my fresh list
  # selects nothing.
  toggleShowingMethods: ->
    @_settleLayoutsAfter =>
      @showingMethods = !@showingMethods
      @_refilterMembersNoSettle()
    InspectorBrowserWdgt.showChoice @, undefined

  toggleShowingFields: ->
    @_settleLayoutsAfter =>
      @showingFields = !@showingFields
      @_refilterMembersNoSettle()
    InspectorBrowserWdgt.showChoice @, undefined

  toggleShowingInherited: ->
    @_settleLayoutsAfter =>
      @showingInherited = !@showingInherited
      @_refilterMembersNoSettle()
    InspectorBrowserWdgt.showChoice @, undefined

  toggleShowingOwnPropsOnly: ->
    @_settleLayoutsAfter =>
      @showingOwnPropsOnly = !@showingOwnPropsOnly
      @_refilterMembersNoSettle()
    InspectorBrowserWdgt.showChoice @, undefined

  #: listing

  # My subject's ITEMS -- an INDEXED subject's: an Array's (a subclass's too), a typed array's (a buffer
  # view with a length; a DataView has none), a string's -- the first MOST_ITEMS_LISTED of them in index
  # order, `itemCount` how many it holds; and the names of its other enumerable members, own and
  # inherited (`named`). Any other subject has no items: every name is a member's.
  #   A typed array's or a string's items are its indices below its length, and they are all its own
  # names, so only its chain is walked for the others: a walk of its own names costs a key per item
  # (a surface's pixels: millions, every time the list is built). An Array's items are the indices it
  # HOLDS, read off the one walk of its names -- a sparse Array holds fewer than its length.
  _subjectsItemsAndNames: ->
    o = @inspectedObject
    most = MemberListWdgt.MOST_ITEMS_LISTED
    if typeof o is "string" or (NativeValueKinds.isBufferView(o) and typeof o.length is "number")
      named = (property for property of Object.getPrototypeOf o)
      return {items: (String i for i in [0...Math.min o.length, most]), itemCount: o.length, named}
    items = []
    named = []
    itemCount = 0
    holdsItems = o instanceof Array
    for property of o
      if holdsItems and MemberListWdgt._isAnIndex property
        itemCount++
        items.push property if items.length < most
      else
        named.push property
    {items, itemCount, named}

  # Is `name` an array index ("0", "1", ... below 2^32 - 1), as an indexed subject's items are named?
  @_isAnIndex: (name) ->
    /^(0|[1-9]\d*)$/.test(name) and Number(name) < 4294967295

  #: choosing

  # THE MEMBER A LABEL OF MY LIST NAMES, or undefined: a label that names no member of my subject is
  # no member, and nothing of mine chooses it or acts on it. My list's rows are my subject's members
  # but for one: a list built from no names shows one placeholder row, "(empty)", in its own words
  # (ListWdgt), and holds that label as its one element, so its elements cannot tell the placeholder
  # from a member of that name; my subject can, for every name my list is built from is one of its
  # properties (_subjectsItemsAndNames), and the placeholder is none -- unless my subject has a member
  # of that very name, one my filter hides, which the placeholder then names. Asked as an object, so a
  # string's items are found. Every reader of a label of mine asks here: a choice (selectionFromList,
  # and the value a double click chooses, _valueWithMembersToShow), what a row opens in a new inspector
  # (memberToOpenInANewInspector), and my verbs, through my selection (_selectedMemberName).
  _memberNamedBy: (label) ->
    label  if label? and label of Object @inspectedObject

  # the member my list's selected row names, or undefined: none selected, or the placeholder
  _selectedMemberName: ->
    @_memberNamedBy @list?.selected?.labelString

  #: filtering

  # My toggles show my filter: each is ON exactly while the showing* field it stands for is true.
  # The build and every re-filter end here, and nothing else sets a toggle of mine, so a toggle and
  # its field cannot disagree; a toggle taken out of me still stands for my field and follows it.
  _reflectFiltersOnToggles: ->
    @showMethodsToggle.setOn @showingMethods
    @showFieldsToggle?.setOn @showingFields
    @showInheritedToggle.setOn @showingInherited
    @showOwnPropsOnlyToggle?.setOn @showingOwnPropsOnly

  # A RE-FILTER: my member set may have changed -- a toggle flipped my filter, or a member was added,
  # duplicated, renamed or removed -- so my member LIST is built again from my filter as it stands
  # (_buildAndConnectMemberList), and nothing else is: my toggles and my bands stay the same widgets.
  # What showed the old list's selection shows none, as at my construction: no member is
  # selected, and my verbs band shows only Add… enabled (ListVerbsBandWdgt.reflectVerbs). My toggles
  # are then shown my filter.
  _refilterMembers: ->
    @_settleLayoutsAfter => @_refilterMembersNoSettle()

  _refilterMembersNoSettle: ->
    @_buildAndConnectMemberList()
    @verbsBand?.reflectVerbs()
    @_reflectFiltersOnToggles()
    @_invalidateLayout()

  #: listing

  # MY LIST READ AGAIN, as my inspector asks when its chooser's lit toggle, mine, is pressed
  # (InspectorWdgt._showViewNoSettle): a re-filter, keeping my filter as it stands. The name every view
  # a chooser offers answers (ObjectListWdgt's derives its list again). A core: my inspector calls it
  # inside its switch's settle.
  _rereadNoSettle: ->
    @_refilterMembersNoSettle()

  #: filtering

  # The names of the members my filter lets through, in the order my list shows them. It starts
  # from every enumerable property of my subject and of its whole prototype chain (a Fizzygum
  # class's members are enumerable, its methods included) and keeps:
  #   a category   in a category's list (my category), only the METHODS that stand in it, each as the
  #                class that holds it files it (categoryOfMember): with inherited, a superclass's method
  #                is listed where its own class files it under the same name
  #   methods      only while showingMethods
  #   fields       only while showingFields
  #   inherited    while showingInherited, up to the line a class of its chain draws, where one does
  #                (_namesUpToTheLine: a tool's list ends at MarkWdgt); otherwise only the members my
  #                subject's own class declares, and those stitched onto my subject that no class of its
  #                chain has
  #   own props    while showingOwnPropsOnly, only my subject's own properties
  # and never an empty name nor a `constructor` no list shows (_listableNames), sorted -- after an
  # INDEXED subject's items (an Array's, a typed array's), which come first in index order, whose order
  # is their meaning, and at most MOST_ITEMS_LISTED of them. `showingInherited`, my Inherited toggle's
  # field unless given, so a find can ask what I list with it on (namesListedWithInherited).
  _filteredMemberNames: (showingInherited = @showingInherited) ->
    {items, named} = @_subjectsItemsAndNames()
    attribs = MemberListWdgt._listableNames @inspectedObject, named

    if @category?
      attribs = attribs.filter (prop) => MemberListWdgt._standsUnder @inspectedObject, prop, @category

    if !@showingMethods
      attribs = attribs.filter (prop) => !Utils.isFunction @inspectedObject[prop]

    if !@showingFields
      attribs = attribs.filter (prop) => Utils.isFunction @inspectedObject[prop]

    # if we don't show inherited props, then we let through two types of props (each side of the "or"
    # takes care of one type):
    #   1) the ones that are defined in the immediate class of the object (i.e. are own properties of the prototype)
    #   2) the ones that are just stitched to the object but are in none of the classes upwards i.e.
    #      are not a reachable property from the prototype
    if !showingInherited and (classPrototype = @_subjectsClassPrototype())?
      attribs = attribs.filter (prop) => Object::hasOwnProperty.call(classPrototype, prop) or (prop not of classPrototype)

    attribs = MemberListWdgt._namesUpToTheLine @inspectedObject, attribs  if showingInherited

    if @showingOwnPropsOnly
      attribs = attribs.filter (prop) => Object::hasOwnProperty.call @inspectedObject, prop

    attribs.sort()
    # an indexed subject's ITEMS first, in their order (each its own, so the inherited and own-props
    # filters keep them all; an Array may hold functions, so the methods and fields toggles hold for
    # them too)
    items = items.filter((i) => !Utils.isFunction @inspectedObject[i]) if !@showingMethods
    items = items.filter((i) => Utils.isFunction @inspectedObject[i]) if !@showingFields
    items.concat attribs

  # THE PROTOTYPES A LIST OF `holder`'s MEMBERS SHOWS WITH INHERITED ON where a class on its chain draws a LINE
  # (its static inheritedMembersEndAt, answering the class whose members are the last its subclasses' lists show:
  # a tool's, MarkWdgt): the prototype of `holder`'s class and of each class above it up to the line's, the line's
  # included, in that order; undefined where no class on the chain draws one, a list then showing every member the
  # chain holds. The chain is walked up from the class (superclassOf), each class that OWNS the static asked, and
  # among their answers the line is the OUTERMOST: the answer that is a class of the chain standing FURTHEST UP
  # it (its greatest place in the chain), whichever class declared it. So a class below a line that draws one of
  # its own moves nothing down, a static extend copied down answers what its declarer answers, and an answer that
  # is no class of the chain is passed over, the others standing. The one reader of the line: what a list shows
  # (_namesUpToTheLine) and the names a class's member refuses (ClassMemberRef.whyNameIsAboveTheLine) read it
  # here, so the two cannot disagree. The declaration is read off whatever class it is handed: no class is named
  # here. A query.
  @prototypesListedFor: (holder) ->
    chain = []
    answers = []
    klass = holder?.constructor
    while typeof klass is "function" and klass not in chain
      chain.push klass
      answers.push klass.inheritedMembersEndAt()  if Object::hasOwnProperty.call klass, "inheritedMembersEndAt"
      klass = superclassOf klass
    lineAt = -1
    for each in answers
      lineAt = Math.max lineAt, chain.indexOf each
    return undefined  if lineAt < 0
    (each.prototype for each in chain[0..lineAt])

  # THE NAMES AMONG `named`, members of `holder`, A LIST SHOWS WITH INHERITED ON where a class on its chain draws a
  # line (prototypesListedFor): those `holder` holds as its own -- an object's own members, as every list shows
  # them -- and those a prototype up to the line holds; never one only a class above the line holds. All of them
  # where no class draws one. Read by every list with Inherited on (_filteredMemberNames) and by a find before any
  # list stands (namesAFreshListShows), so a find and a package's row read the same list. A query.
  @_namesUpToTheLine: (holder, named) ->
    prototypes = MemberListWdgt.prototypesListedFor holder
    return named  unless prototypes?
    owns = (link, name) -> Object::hasOwnProperty.call link, name
    (each for each in named when (owns holder, each) or prototypes.some (link) -> owns link, each)

  # THE NAMES I LIST WITH MY INHERITED TOGGLE ON, my other toggles as they stand (_filteredMemberNames),
  # my filter left as it is: what a find offers in my browser (InspectorBrowserWdgt._foundAmongMembers),
  # and where my choice call turns Inherited on (chooseMember), so a member that only Inherited hides is
  # found, and chosen with Inherited turned on, while one another toggle hides -- Methods, Fields, Own
  # props only -- is not. A query.
  namesListedWithInherited: ->
    @_filteredMemberNames true

  # THE NAMES AMONG `named`, members of `holder`, A LIST OF ITS MEMBERS CAN SHOW: every one but an empty
  # name, and a `constructor` no list shows (_showsTheConstructorOf: a class made here lists none the
  # page generated for it). The first filter of every list's names (_filteredMemberNames) and of those a
  # find reads before any list of them stands (namesAFreshListShows). A query.
  @_listableNames: (holder, named) ->
    (each for each in named when each and (each isnt "constructor" or MemberListWdgt._showsTheConstructorOf holder))

  # THE NAMES A FRESH LIST OF `holder`'s MEMBERS SHOWS, read before any list of them stands: every toggle
  # as a fresh list has it (Methods and Fields on, Own props only off, no category) but Inherited, which
  # opts.inherited says -- on, every member `holder`'s chain holds up to the line a class of it draws, where
  # one does (_namesUpToTheLine); off, those `holder` holds as its own --, sorted, as the list shows them.
  # Asked, either way, of a CLASS'S PROTOTYPE, whose "all" category's list it reads (its own members, with
  # Inherited off, the ones the class declares: what such a list lets through, _filteredMemberNames), by
  # the browser's find, which names a class's members before any
  # list on it stands (InspectorBrowserWdgt._membersNamed); and, with Inherited on, of an object that
  # holds no items, a widget whose Children stand where its Members list would, whose list the walk's
  # switch to its Members builds afresh (InspectorBrowserWdgt._foundAmongMembers). A query.
  @namesAFreshListShows: (holder, opts = {}) ->
    named = if opts.inherited then MemberListWdgt._namesUpToTheLine(holder, (name for name of holder)) else Object.keys holder
    MemberListWdgt._listableNames(holder, named).sort()

  # THE CATEGORY THE MEMBER `name` OF `holder` STANDS IN, as the class that HOLDS it files it: the first
  # link of `holder`'s prototype chain that owns the name -- a class's prototype for its own member, a
  # superclass's for one it inherits -- and that link's class's record (Class.categoryOf), while the
  # member is a METHOD that class's members list shows (Class.isAListedMethod: the one rule of what
  # stands in a category, which the class's own answers -- its categories, what is empty -- read too);
  # "" for none, for any other member (a field, a root class's default `constructor`), and for a link
  # that is no class's prototype. So an inherited method is filed where its own class files it, and a
  # method a class writes over its superclass's is filed where that class files it. The ONE statement of
  # the rule here: a category's list filters by it (_filteredMemberNames, `holder` my subject), and the
  # opener on a member chooses the category it names, so the member stands in the list that opens
  # (ObjectListWdgt.chooseTheCategoryOfMember).
  @categoryOfMember: (holder, name) ->
    theClass = MemberListWdgt._linkHolding(holder, name)?.constructor?.class
    if theClass?.isAListedMethod?(name) then theClass.categoryOf(name) else ""

  # DOES THE MEMBER `name` OF `holder` STAND UNDER `category`, a row of a class's categories list (my category):
  # under a category's name, where the class holding it files it there (categoryOfMember); under "scripting API"
  # (CategoryRef.SCRIPTING_API_ROW), where the class holding it marks it a scripting-API call
  # (Class.isAScriptingApiCall), so with Inherited a superclass's marked method is listed where its own class marks
  # it, as a superclass's method is where its class files it. What a category's list lists (_filteredMemberNames).
  # A query.
  @_standsUnder: (holder, name, category) ->
    if category is CategoryRef.SCRIPTING_API_ROW
      MemberListWdgt._linkHolding(holder, name)?.constructor?.class?.isAScriptingApiCall?(name) is true
    else
      MemberListWdgt.categoryOfMember(holder, name) is category

  # DOES A MEMBER LIST SHOW `holder`'s `constructor` ROW: unless the link of its prototype chain that
  # holds it (_linkHolding) is a class's prototype whose class lists it as no method (Class.isAListedMethod:
  # the constructor the page generated for a class made here, which no person wrote) -- so a class made
  # here and an instance of it list no such row, while every class the build ships lists its
  # `constructor` as it always has. The one rule of that row in a list (_filteredMemberNames), from the
  # class's own record. A query.
  @_showsTheConstructorOf: (holder) ->
    link = MemberListWdgt._linkHolding holder, "constructor"
    return true  unless isAClassPrototype link
    link.constructor.class?.isAListedMethod?("constructor") isnt false

  # THE FIRST LINK OF `holder`'s PROTOTYPE CHAIN THAT OWNS `name` -- `holder` itself, an object it was
  # made from, a class's prototype -- or undefined where none does: where a member a list shows is
  # held, whose class files it (categoryOfMember) and says whether its `constructor` is listed
  # (_showsTheConstructorOf). A query.
  @_linkHolding: (holder, name) ->
    link = holder
    link = Object.getPrototypeOf link  until !link? or Object::hasOwnProperty.call link, name
    link ? undefined

  #: listing

  # My member LIST, built from the names my filter lets through (_filteredMemberNames) and added to
  # me as the element after my toggles band. The build makes the first one; a re-filter makes it again:
  # the list it replaces, while still mine, is destroyed, and the new one takes its place among my
  # children; a list taken out of me is not mine to replace, so it stays where it is and the new one
  # stands before my cut-notice and verbs bands. A fresh list selects nothing and shows its first rows.
  #   A MEMBER list: each row a kind tag and the member's name, as wide as the list (MemberRowWdgt),
  # told what each member is by my memberFactsOf. Everything the list reaches me through is a method
  # NAME -- a click selects a member (selectionFromList), a double-click opens its value
  # (inspectMemberValue), a row asked what it opens in a new inspector asks me
  # (memberToOpenInANewInspector), and a menu over a row asks me for the rows I add to it
  # (addMenuEntriesForMemberRow) -- so a copy of me is reached by its own list, and the list holds no
  # closure. It is dressed as a view's list (dressAsAViewsList): no drops, the inspector's pane roles,
  # kept by name, so the body and my bands' rules show through it and a list taken out of me keeps
  # them, and a division box a chrome target's side square at least, growing to any size: the slack of
  # my stack is its, while my bands state my width.
  _buildAndConnectMemberList: ->
    if @list?.parent is @
      atIndex = @children.indexOf @list
      @list._fullDestroyNoSettle()
    else
      atIndex = (@children.indexOf band for band in [@cutNoticeBand, @verbsBand] when band?.parent is @)[0]

    @list = new ListWdgt @_filteredMemberNames(),
      target: @
      action: "selectionFromList"
      doubleClickAction: "inspectMemberValue"
      memberFactsQuery: "memberFactsOf"
      newInspectorQuery: "memberToOpenInANewInspector"
      rowMenuEntriesAdder: "addMenuEntriesForMemberRow"
    MemberListWdgt.dressAsAViewsList @list
    @_addNoSettle @list, atIndex: atIndex, layoutSpec: @list.divisionBox('y')

  # WHAT MY LIST SHOWS OF A MEMBER beside its name (my list's memberFactsQuery, asked once per row
  # as the list is built): its KIND TAG -- "fn" for a function, "var" for anything else, the split my
  # methods and fields toggles filter by -- and whether its name is DIMMED: dimmed unless my subject's
  # own class declares it, so a member inherited from a superclass, or stitched onto my subject with
  # no class declaring it, reads muted, and a member of my subject's own class reads in ink.
  #
  # TODO show the static methods and variables in yet another color.
  memberFactsOf: (memberName) ->
    kindTag: if Utils.isFunction @inspectedObject[memberName] then "fn" else "var"
    dimmed: !((classPrototype = @_subjectsClassPrototype())? and Object::hasOwnProperty.call classPrototype, memberName)

  # The prototype my subject's class gives its instances, or undefined for a subject made with NO prototype
  # (Object.create null -- a meta-object's record store, a run's own): no class declares any member of such a
  # subject, so every one is its own, and its members are read with Object's methods, never its own.
  _subjectsClassPrototype: ->
    classPrototype = @inspectedObject?.constructor?.prototype
    classPrototype if classPrototype? and typeof classPrototype is "object"

  #: choosing

  # A CLICK on a member row (ListWdgt.select hands me its member's name, my list's selection already
  # moved to that row): my verbs follow the selection, and the member is my CHOICE -- the
  # inspector after mine shows it (InspectorBrowserWdgt.showChoice; the member's reference, MemberRef.of,
  # says how it is edited). The same member chosen again is reloaded there: its saved text put back
  # over unsaved typing, as one step of its undo history. A label that names no member (my list's
  # placeholder, a row whose member has gone since my list was built: _memberNamedBy) is NO choice,
  # and said as one: my verbs show no member to act on, and what followed my inspector for the row
  # chosen before goes. With nothing after my inspector, that changes nothing a person sees.
  selectionFromList: (selected) ->
    @verbsBand?.reflectVerbs()
    name = @_memberNamedBy selected
    InspectorBrowserWdgt.showChoice @, (if name? then MemberRef.of(@inspectedObject, name))

  # A CHOICE MADE FOR THE PERSON, as their own clicks would make it (InspectorBrowserWdgt.chooseMember,
  # and the browser's find): the member `name` of my subject. Hidden by my filter, my list showing no row
  # of it: where my Inherited toggle ALONE hides it -- a member a superclass declares, an own version of
  # one included, while the toggle is off: one I list with it on, my other toggles as they stand
  # (namesListedWithInherited) -- the toggle is turned on first, as its click turns it on
  # (toggleShowingInherited), which takes away what followed my inspector; where my other toggles hide
  # it (Methods, Fields, Own props only: a person's re-filter), nothing is turned on and nothing taken
  # away -- an editor following me keeps what is typed in it -- and a bubble by the hand says so, the
  # name quoted as data (it may begin with a small letter: MemberRef.whyNameCannotBeTaken says why); a
  # member the LINE hides -- one my subject's list would not show with every toggle on, since only a class
  # above the line its chain draws holds it, never my subject itself (a widget's own, on a tool:
  # _namesUpToTheLine keeps nothing of it) -- is said the same way, in the words its class's member refuses
  # that name in (ClassMemberRef.whyNameIsAboveTheLine), never as the toggles' doing, on the class's
  # prototype and on an instance of it alike; a member my subject or a class up to the line holds, which
  # Methods, Fields or Own props only hides, gets the toggles' words. Then its
  # row is clicked (my list's select, which hands me the row: selectionFromList), so my verbs follow it
  # and its editor stands as my browser's body (below the lists, or right of me) -- unless it is my
  # list's choice already and that editor shows it (InspectorBrowserWdgt.showsAfter, the one rule of a
  # row chosen already, which an object list's choice call follows too: ObjectListWdgt._chooseRowAt), which
  # is not pressed again, so the editor keeps what is typed in it; a row my list has chosen whose editor a
  # person picked up is pressed again -- and last the row is scrolled WHOLE into my list's view
  # (ListWdgt.scrollRowIntoView), read off the geometry that choice's settle left. A name my subject does
  # not answer (_memberNamedBy) chooses nothing, and says nothing: the window stands with nothing chosen.
  chooseMember: (name) ->
    return unless @_memberNamedBy(name)?
    unless @list.rowLabelled(name)?
      unless name in @namesListedWithInherited()
        hiddenByTheLine = MemberListWdgt._namesUpToTheLine(@inspectedObject, [name]).length is 0
        classPrototype = @_subjectsClassPrototype()
        aboveTheLine = MemberRef.of(classPrototype, name).whyNameIsAboveTheLine name  if hiddenByTheLine and classPrototype?
        @inform aboveTheLine ? '"' + name + '" is hidden\nby the list\'s toggles'
        return
      @toggleShowingInherited()
    row = @list.rowLabelled name
    return unless row?
    @list.select row  unless @list.selected is row and InspectorBrowserWdgt.showsAfter @, MemberRef.of(@inspectedObject, name)
    @list.scrollRowIntoView row
    return

  # A DOUBLE-CLICK on a member row (ListWdgt.openRow hands me its member's name, after the click that
  # chose the member): when the member's VALUE has members of its own to show (_valueWithMembersToShow)
  # that value is my choice, in place of the member, so the inspector after mine shows it (a class
  # function's `__super__` its superclass's prototype, edited as that class, MemberRef.of). Any other
  # value -- a method, a number, a string -- opens nothing more: the click already chose the row, and its
  # editor stands. So does a label that names no member (_memberNamedBy).
  inspectMemberValue: (memberName) ->
    value = @_valueWithMembersToShow memberName
    InspectorBrowserWdgt.showChoice @, value  if value?

  # THE VALUE OF THE MEMBER A LABEL OF MINE NAMES (_memberNamedBy), when it has members of its own to
  # show -- an object, or a Fizzygum CLASS (a function carrying the class marker, as classNamed tells
  # it: a widget's `constructor` row) -- else undefined: a method, a number, a string, nothing at all,
  # or a label that names no member. The ONE statement of what is worth a list of its own, read by my
  # double click, which adds it as a column (inspectMemberValue), and by what a row of mine opens in a
  # new inspector, which opens it apart (memberToOpenInANewInspector).
  _valueWithMembersToShow: (label) ->
    return undefined  unless (name = @_memberNamedBy label)?
    value = @inspectedObject[name]
    value  if value? and (typeof value is "object" or (Utils.isFunction(value) and classNamed(value.name) is value))

  # WHAT A ROW OF MINE OPENS IN A NEW INSPECTOR (my list's newInspectorQuery: ListWdgt.toOpenInANewInspectorBy
  # hands me the row's label): for a label that names a member (_memberNamedBy), the member's VALUE when
  # it has members of its own to show (_valueWithMembersToShow: what my double click adds as a column),
  # else the MEMBER, opened as the opener on a member opens it -- its holder, my subject, with the member
  # chosen in it (Widget.spawnInspector's opts.member); named, either way, by the member's name, the
  # words its row shows. A label that names no member opens nothing: my placeholder row, "(empty)" --
  # unless my subject has a member of that very name, one my filter hides, which the placeholder then
  # names and opens, as a press on it chooses it (_memberNamedBy).
  memberToOpenInANewInspector: (label) ->
    return undefined  unless (name = @_memberNamedBy label)?
    value = @_valueWithMembersToShow name
    if value? then {subject: value, name: name} else {subject: @inspectedObject, member: name, name: name}

  # NO ROW OF MINE IS CHOSEN any more: what follows my inspector shows something other than my choice,
  # or nothing, so my list drops its selection (ListWdgt.clearSelection) and my verbs follow.
  # One act, two paths: my inspector's class button pressed (InspectorWdgt.chooseMyClass, at the press,
  # before my browser settles the choice), and my subject chosen again (my inspector's reload, inside
  # my browser's settle, which removes what stood right of it): a list holds no text to put back, so
  # this is its reload. Paint only -- my selected row's look and my verbs' -- so a core both paths
  # reach.
  clearChoice: ->
    @_reloadNoSettle()

  _reloadNoSettle: ->
    @list?.clearSelection()
    @verbsBand?.reflectVerbs()
    return

  #: notifications

  # CODE CHANGED (WorldWdgt.noteCodeChanged, under every widget): my base's step
  # (Widget._codeChangedNoSettle), then a category's list follows its category's name
  # (_followMyCategoryNoSettle), then every list follows the members it lists (_followMyMembersNoSettle),
  # and my verbs band reflects my verbs again: whether my Add… applies is read off code (_myCategoryStands),
  # so a category a Remove took away disables it at once. A core, inside the world's one settle.
  _codeChangedNoSettle: ->
    super
    @_followMyCategoryNoSettle()
    @_followMyMembersNoSettle()
    @verbsBand?.reflectVerbs()
    return

  # MY CATEGORY'S NAME FOLLOWS THE CODE, a category's list's (my category), at a code change: when it is no
  # category of my subject's class any more (_myCategoryStands) and the step that told this RENAMED it
  # (CategoryRef.asItStandsNow: the one lookup every widget on a category asks), I list the category under
  # its new name, my category written; a category that is GONE (a Remove, which only an empty category
  # takes) leaves me as I stand -- my list empty, and my Add… applying no more (verbApplies) -- and the list
  # I was chosen from lets go of me (ObjectListWdgt._followTheCodeNoSettle). A core.
  _followMyCategoryNoSettle: ->
    return  unless @category? and !@_myCategoryStands()
    now = (new CategoryRef @inspectedObject, @category).asItStandsNow()
    @category = now.name  if now?
    return

  # THE MEMBERS I LIST FOLLOW THE CODE, every member list's, at a code change, once my category's name has
  # followed it (_followMyCategoryNoSettle; a category gone leaves me as I stand). Any step, in any list or
  # in none, can change what I list -- a method moved in or out of my category in another browser, a
  # rename, an add, a remove -- or what a member I list IS: a Save that makes a field a method, or a
  # member my subject inherited its own, changes its row's words and look (memberFactsOf). So while my
  # list shows what my filter lets through as it stands, each row as it would read now
  # (_myListShowsMyFilter: a rename refiles the very methods I list), nothing more changes, and otherwise
  # my member list is re-filtered (_refilterMembersNoSettle), the member chosen in me marked chosen
  # again, dispatching nothing (ListWdgt.markSelected), so what follows me for it, its editor, stays,
  # and its row is brought into view once the change's settle has laid my fresh list out
  # (noteCodeChangeSettled). A chosen member my filter lets through no more -- moved out, removed, or a
  # superclass's filed under a name the rename took away, my Inherited toggle on -- is a departed choice,
  # and what followed it goes (InspectorBrowserWdgt.noteAChoiceDepartedNoSettle). A core.
  _followMyMembersNoSettle: ->
    return  unless @_myCategoryStands()
    return  if @_myListShowsMyFilter()
    chosen = @_selectedMemberName()
    @_refilterMembersNoSettle()
    row = @list.rowLabelled chosen  if chosen?
    if row?
      @list.markSelected row
      @_followedChoiceUnrevealed = true
      @verbsBand?.reflectVerbs()
    else if chosen?
      InspectorBrowserWdgt.noteAChoiceDepartedNoSettle @
    return

  # A CODE CHANGE'S SETTLE IS DONE (WorldWdgt.noteCodeChanged asks every widget that answers this, once its
  # settle has laid the world out): a member chosen in me that followed the change (_followedChoiceUnrevealed)
  # has its row brought WHOLE into my list's view, the least way, as a choice made for the person brings
  # its row into view (ListWdgt.scrollRowIntoView, as chooseMember does), read off the geometry that settle
  # left. Only while my list stands in me and its row is still chosen; nothing else of mine moves.
  noteCodeChangeSettled: ->
    return  unless @_followedChoiceUnrevealed
    @_followedChoiceUnrevealed = false
    @list.scrollRowIntoView @list.selected  if @list?.parent is @ and @list.selected?
    return

  #: testing

  # Does the category I list stand -- one of my subject's class's categories as it stands
  # (Class.categories)? Always, for a list of every member (no category of mine). Asked by my Add… and
  # its verb (addProperty, verbApplies) and at a code change (_followMyCategoryNoSettle,
  # _followMyMembersNoSettle).
  _myCategoryStands: ->
    !@category? or @category in @inspectedObject.constructor.class.categories()

  # Does my list show what my filter lets through as it stands (_filteredMemberNames): the elements it was
  # built from, which a list built from no names holds as its one placeholder row (ListWdgt: "(empty)"),
  # and each member's row reading as it would now -- its kind tag and its dimming, as memberFactsOf says
  # them (MemberRowWdgt.showsFacts; a row of my list's element `i` is its row at `i`, ListWdgt.rowAt)?
  # Asked at a code change, so my list is built again only where its rows would differ
  # (_followMyMembersNoSettle). A query.
  _myListShowsMyFilter: ->
    names = @_filteredMemberNames()
    shown = @list?.elements ? []
    return shown.length is 1 and shown[0] is "(empty)"  if names.length is 0
    shown.length is names.length and names.every (each, i) =>
      shown[i] is each and @list.rowAt(i)?.showsFacts?(@memberFactsOf each) isnt false

  # DO I STAND ON THE CLASS `klass`: is my subject, the holder whose members I list, the class or its
  # prototype (InspectorWdgt.isASubjectOfTheClass)? Asked of every live widget before a class made here
  # is removed, which destroys each that does (InspectorBrowserWdgt.destroyEveryToolOn, asked by
  # PackageRef.removeClass).
  standsOnTheClass: (klass) ->
    InspectorWdgt.isASubjectOfTheClass @inspectedObject, klass

  #: member editing

  # MY EDITS. Each of my four edit gestures -- Add…, Duplicate…, Rename…, Remove -- is one STEP of my
  # member's reference (MemberRef.of: its add, duplicate, rename and remove), which makes the edit,
  # records it where a world snapshot needs it, tells ONCE, and answers true. My member set changed, so
  # I re-filter (_refilterMembers), and what followed my inspector for my selection goes
  # (InspectorBrowserWdgt.showChoice, with no subject), after my settle. A step that REFUSED throws its
  # words, which I say beside the hand (Refusal.saidBy), and a step with nothing to do answers
  # false; either changed nothing, so I keep my list and my choice as they are.
  #   A STEP'S OWN NOTICE CAN TAKE ME AWAY, so after it each gesture goes on only while I am not destroyed:
  # the world's notification (WorldWdgt.noteCodeChanged) has every list on my subject's class follow the
  # change, and a categories list whose chosen category the step emptied of the one method that kept it
  # (a category off its class's list) lets go of that choice, the column of mine with it
  # (ObjectListWdgt._followTheCodeNoSettle). The one rule every gesture that takes a step
  # keeps, whichever list or editor it stands in (MemberEditorWdgt.save, ObjectListWdgt's category verbs):
  # nothing is built into, nor asked of, a widget its own step destroyed.

  # The add, past the prompt (addPropertyPopout). Refused by the step, said here: the name
  # `constructor`, and a name my subject already ANSWERS, its own or one it inherits
  # (MemberRef.whyNameCannotBeTaken) -- an add never overwrites a member nor stands over one my subject
  # inherits, as a duplicate and a rename do not. My subject's own version of an inherited member is
  # made by choosing that member and pressing Save.
  #   In a CATEGORY's list (my category) the member added is a METHOD in that category
  # (ClassMemberRef.addMethodIn: a stub, `->`), so it stands in the list it was added in, which lists that
  # category's methods only -- and only while that category stands (verbApplies: one a Remove took
  # away is no place to file a method); anywhere else the member added holds nothing (MemberRef.add).
  addProperty: (prop) ->
    return unless prop? and @verbApplies "add"
    member = MemberRef.of @inspectedObject, prop
    return unless Refusal.saidBy @, => (if @category? then member.addMethodIn @category else member.add())
    return if @destroyed
    @_refilterMembers()
    InspectorBrowserWdgt.showChoice @, undefined

  addPropertyPopout: ->
    # an Add… that does not apply (a category's list whose category is gone) asks nothing: my disabled
    # button runs no action (its press says why instead), and a call another caller makes says nothing
    return unless @verbApplies "add"
    # Chrome cannot handle empty strings (others do), hence the "property" default
    @prompt "new property name:", @, "addProperty", defaultContents: "property"

  # A duplicate, past the prompt (duplicatePropertyPopout): the selected member, kept, and a copy of it
  # under the name given. A duplicate of a member I do not offer to duplicate does nothing and says
  # nothing (verbApplies), as my disabled button runs nothing. Refused by the step, said here: the name
  # `constructor`, and a name my subject already ANSWERS, its own or one it inherits, the selected
  # member's own included (MemberRef.whyNameCannotBeTaken) -- a copy never overwrites a member nor
  # stands over one my subject inherits.
  duplicateProperty: (newName) ->
    return unless newName? and @verbApplies "duplicate"
    member = MemberRef.of @inspectedObject, @_selectedMemberName()
    return unless Refusal.saidBy @, => member.duplicate newName
    return if @destroyed
    @_refilterMembers()
    InspectorBrowserWdgt.showChoice @, undefined

  # The prompt of a duplicate, the selected member's name its default, opened only while the verb
  # applies (verbApplies): with no member selected -- a fresh list has NO default selection, and its
  # placeholder row names no member (_selectedMemberName) -- or one I do not offer to duplicate, it
  # opens nothing and says nothing, as my disabled button runs nothing (its press says why instead).
  duplicatePropertyPopout: ->
    return unless @verbApplies "duplicate"
    propertyName = @_selectedMemberName()
    @prompt "name of the copy:", @, "duplicateProperty", defaultContents: propertyName

  # A rename to the name the member already has changes nothing, so the step does nothing, says
  # nothing and answers false, before any refusal is asked (its move would otherwise drop the member it
  # moves onto itself); so does a rename handed no name (a prompt cancelled), as an add and a duplicate
  # do, and a rename of a member I do not offer to rename (verbApplies), as my disabled button runs
  # nothing. Refused by the step, said here: the name `constructor`, and any other name my subject
  # already ANSWERS, its own or one it inherits (MemberRef.whyNameCannotBeTaken) -- a rename never
  # overwrites another member nor stands over one my subject inherits.
  renameProperty: (prop) ->
    return unless prop? and @verbApplies "rename"
    member = MemberRef.of @inspectedObject, @_selectedMemberName()
    return unless Refusal.saidBy @, => member.rename prop
    return if @destroyed
    @_refilterMembers()
    InspectorBrowserWdgt.showChoice @, undefined

  # The prompt of a rename, opened only while the verb applies, as a duplicate's is
  # (duplicatePropertyPopout says when it does not).
  renamePropertyPopout: ->
    return unless @verbApplies "rename"
    propertyName = @_selectedMemberName()
    @prompt "property name:", @, "renameProperty", defaultContents: propertyName

  # The remove of the selected member, at once, only while the verb applies, as a duplicate's prompt
  # opens (duplicatePropertyPopout says when it does not): a member I do not offer to remove stays.
  removeProperty: ->
    return unless @verbApplies "remove"
    member = MemberRef.of @inspectedObject, @_selectedMemberName()
    # a removal answers nothing, so `true` says it ran: saidBy answers undefined for a step refused
    return unless Refusal.saidBy @, => (member.remove(); true)
    return if @destroyed
    @_refilterMembers()
    InspectorBrowserWdgt.showChoice @, undefined

  # A METHOD MOVED TO A CATEGORY, the action of a row of the "Move to category" menu
  # (popUpCategoriesToMoveTo: slots 3 and 4 its arguments, the method's name and the category; slots 1
  # and 2, the row and its menu's subject, carry nothing I need). The categories are asked again at the
  # press (ClassMemberRef.categoriesToMoveTo: a menu stands while lists change under it), so a category
  # gone since the menu was built, or the method's own, moves nothing. Then it is one STEP of the
  # member's reference (ClassMemberRef.moveToCategory), and a member step is followed as each of mine is:
  # I re-filter (in a category's list the method leaves it), and what followed my inspector for my
  # selection, the method's editor among it, goes (InspectorBrowserWdgt.showChoice, with no subject),
  # after my settle. The categories list beside me reflects its verbs through the step's notification (a
  # category the move emptied offers its Remove: ObjectListWdgt._codeChangedNoSettle).
  moveMemberToCategory: (ignored, ignored2, name, category) ->
    return unless category in @_categoriesToMoveTo(name)
    member = MemberRef.of @inspectedObject, name
    return unless Refusal.saidBy @, => member.moveToCategory category
    return if @destroyed
    @_refilterMembers()
    InspectorBrowserWdgt.showChoice @, undefined

  # the categories the member `name` of my subject can move to (ClassMemberRef.categoriesToMoveTo): none
  # unless my subject is a class's PROTOTYPE -- a category is the filing of a class's methods; a widget's
  # members are its own -- and `name` a member of it (_memberNamedBy)
  _categoriesToMoveTo: (name) ->
    return []  unless isAClassPrototype(@inspectedObject) and @_memberNamedBy(name)?
    MemberRef.of(@inspectedObject, name).categoriesToMoveTo()

  #: menus

  # THE ROWS A MENU OVER A ROW OF MINE ADDS for its member (my list's rowMenuEntriesAdder, which
  # ListWdgt.addMenuEntriesForRow asks with the row's label, the menu being built over it): "Move to
  # category" for a METHOD my subject's class itself holds that can move to another of its categories
  # (_categoriesToMoveTo) -- in a category's list and in the list of every member alike, in both modes,
  # since the two menus over a row both build it (ButtonWdgt.addMenuEntriesForWhatIName) -- and none
  # otherwise. No "…": the row asks nothing, it opens a menu of the categories (popUpCategoriesToMoveTo),
  # its chevron drawn, and the menu it stands in stays while that one opens.
  addMenuEntriesForMemberRow: (menu, label) ->
    name = @_memberNamedBy label
    return  unless name? and @_categoriesToMoveTo(name).length > 0
    menu.addMenuItem "Move to category", @, "popUpCategoriesToMoveTo", arg1: name, closesUnpinnedPopUps: false, opensSubmenu: true
    return

  # THE "Move to category" MENU of the method `name` (slot 3, the row's argument; slot 1 the row that
  # opens it, slot 2 its menu's subject, which I need not): titled by the method's name AS IT IS WRITTEN,
  # data, never re-cased (titleKind "value", as the menu over its row is titled), one row per category it
  # can move to, in its class's order, its own left out (_categoriesToMoveTo), each NAMED as it is written
  # too -- a category's name is data, lower-case by its rule, as the categories list beside shows it -- and
  # pressing moveMemberToCategory with the method and the category. There is no row for "no category": a
  # method moves to a category of its class's.
  popUpCategoriesToMoveTo: (widgetOpeningThePopUp, ignored, name) ->
    menu = new MenuWdgt widgetOpeningThePopUp, target: @, title: name, titleKind: "value"
    for category in @_categoriesToMoveTo name
      menu.addMenuItem category, @, "moveMemberToCategory", arg1: name, arg2: category
    menu.popUpAtHand()
