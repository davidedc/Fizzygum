# Widgetic node class only cares about the
# parent/child connection between
# widgets. It's good to connect/disconnect
# widgets and to find parents or children
# who satisfy particular properties.
# OUT OF SCOPE:
# It's important to note that this layer
# knows nothing about visibility, targets,
# image buffers, damage rectangles, events,
# position and extent (and hence bounds).
# Please no invocations to changed or fullChanged
# or updateBackBuffer in here, and no
# touching of any of the out-of-scope properties
# mentioned.

class TreeNode

  parent: undefined
  # "children" is an ordered list of the immediate
  # children of this node. First child is at the
  # back relative to other children, last child is at the
  # top.
  #
  # The repaint mechanism in Fizzygum is back-to-front,
  # so first the "parent" widget is drawn, then the children,
  # where first child is re-painted first.
  #
  # The slight exception is the shadow, which, when it exists, is NOT
  # a child widget — it is a "property" object (@shadowInfo) rendered as
  # a pure drawing effect: a widget that has a shadow re-paints its WHOLE
  # subtree once, faintly and offset, FIRST (before the normal
  # back-to-front paint of itself + its children), so the shadow sits
  # behind everything. Widgets never bake a shadow into their own
  # back-buffer — this unified recursive re-paint is the only shadow
  # mechanism (see Widget.coffee "How the shadow painting works").
  #
  # Note that when you add a widget A to a widget B, it doesn't
  # mean that A is contained in B. The two potentially might
  # not even overlap.
  children: undefined

  cachedRoot: undefined
  checkRootCache: undefined

  checkFirstParentClippingAtBoundsCache: undefined
  cachedFirstParentClippingAtBounds: undefined

  #: initialization

  constructor: (@parent, @children = []) ->

  
  #: printing

  # TreeNode string representation: e.g. 'a TreeNode[3]'
  toString: ->
    if @children?
      childrenLength = @children.length
    else
      childrenLength = "-"
    "a TreeNode" + "[" + childrenLength + "]"

  #: structure
  # atIndex -- WHERE AMONG THE SIBLINGS, an index into @children; absent means append. It is NOT a
  # screen position, and the name says so on purpose: while this slot was called `position` two
  # callers up the chain read it as one and passed a Point, which Array::splice coerces to NaN and
  # then to 0 -- inserting at the front and dropping the intended placement in silence. See
  # docs/architecture/constructor-and-parameter-conventions.md R4.
  _addChild: (node, atIndex) ->
    WorldWdgt.noteStructureChange()
    if !atIndex?
      @children.push node
    else
      @children.splice atIndex, 0, node
    node.parent = @
  
  isLastChild: ->
    if !@parent?
      return false

    # got a parent but I'm not one of the children
    idx = @parent.children.indexOf @
    if idx == -1
      return false

    # check if already last child
    # i.e. topmost
    if idx == @parent.children.length - 1
      return true
    return false


  # used from bringToForeground method
  # for example when you
  # click widgets around... they
  # pop to the foreground
  moveAsLastChild: ->
    return unless @parent?

    # got a parent but I'm not one of the children
    idx = @parent.children.indexOf @
    if idx == -1
      return

    if @isLastChild()
      return

    @parent.children.splice idx, 1
    @parent.children.push @
    @parent._reactToChildMovedToFront? @
    # whoever invoked this should probably
    # do a _fullChanged() we don't do it
    # here because it seems like a lower-level
    # function calling a higher-level one.

  # I MOVE AMONG MY SIBLINGS TO STAND RIGHT IN FRONT OF `sibling`, or behind them all with none given: the place a
  # surface's undo puts a widget back at (PanelWdgt._putBackAtNoSettle). Answers whether I moved: not where I stand
  # there already, where I have no parent, or where `sibling` is no child of my parent (it left since: the order it
  # named is gone). As moveAsLastChild, I leave the repaint to my caller; no raise is told (_reactToChildMovedToFront
  # is a raise's), since this puts back an order, it brings nothing forward.
  moveToStandInFrontOf: (sibling) ->
    return false  unless @parent?
    siblings = @parent.children
    from = siblings.indexOf @
    behindIndex = if sibling? then siblings.indexOf sibling else -1
    return false  if from is -1 or (sibling? and behindIndex is -1)
    to = if behindIndex < from then behindIndex + 1 else behindIndex
    return false  if to is from
    siblings.splice from, 1
    siblings.splice to, 0, @
    true
  
  removeChild: (node) ->
    WorldWdgt.noteStructureChange()
    @children.remove node
    node.parent = undefined

  #: storage

  markItAndItsParentsAsReachable: (newGcSessionId) ->
    @gcSessionId = newGcSessionId
    if @parent?
      if @parent.gcSessionId == newGcSessionId
        return
      # stop at a storage container's boundary: marking a resident
      # reachable must never mark the bin/shelf themselves
      if @isDirectlyInBin() or @isDirectlyInShelf()
        return
      @parent.markItAndItsParentsAsReachable newGcSessionId
  
  #: structure

  # Am I attached to neither the world nor the hand -- off the screen and not carried: closed, filed in the
  # bin or on the shelf, or never placed? A program's way to learn whether a widget it holds is still out.
  # scripting API
  isOrphan: ->
    root = @root()
    if root == world or root == world.hand
      return false
    return true

  #: storage

  # check if the widget is on its own in the bin
  # (rather than being part of a widget that is in the
  # bin)
  isDirectlyInBin: ->
    @parent?.parent?.parent == world.binWdgt

  # check if the widget rests on the shelf on its own (the shelf holds its
  # residents DIRECTLY -- a bare, never-viewed panel; no viewport/contents
  # sandwich like the bin's)
  isDirectlyInShelf: ->
    @parent == world.shelfWdgt

  # was this storage resident marked reachable by the given classification
  # session (itself, or through a marked ancestor)? Same climb for both
  # containers: boundary = either container.
  isInStorageButReachable: (newGcSessionId) ->
    if @gcSessionId == newGcSessionId
      return true
    if @parent.gcSessionId == newGcSessionId
      return true
    if @parent == world.binWdgt or @parent == world.shelfWdgt
      return false
    return @parent.isInStorageButReachable newGcSessionId


  #: private

  # THE cached-derivation oracle. Each derived query that memoises its answer against a WorldWdgt
  # version counter (root and firstParentClippingAtBounds here, Widget's bounds and visibility
  # queries, and their overrides) keeps a SLOW twin that derives the answer without its own memo.
  # While world.doubleCheckCachedMethodsResults is on (the settle leg's prelude arms it), the query
  # hands me its answer and its twin's, and I report a disagreement under the gate token the headless
  # runners fail on. The query tests the flag itself, so a disarmed read pays one field test and
  # never runs its twin. An answer with `equals` (a Rectangle) is compared by it, any other (a node,
  # a boolean) by identity. `path` names the path that answered ("cached", "uncached", an override's
  # own "island") where the query reports its paths apart.
  _reportIfCachedDiverges: (queryName, answer, slowAnswer, path) ->
    diverges = if answer?.equals? then !answer.equals slowAnswer else answer isnt slowAnswer
    return unless diverges
    which = if path? then " (" + path + ")" else ""
    console.error "CACHED_DERIVATION_DIVERGED -- " + queryName + " is broken" + which

  #: structure
  SLOWroot: ->
    if @parent?
      return @parent.SLOWroot()
    else
      return @

  #: structure
  root: ->
    if @checkRootCache == WorldWdgt.structureVersion
      result = @cachedRoot
    else
  
      theRoot = @
      if @parent?
        theRoot = @parent.root()

      @checkRootCache = WorldWdgt.structureVersion
      @cachedRoot = theRoot
      result = @cachedRoot

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "root", result, @SLOWroot()

    return result

  # returns the path of this widget in terms
  # of children positions relative to the world.
  # Meaning that if the widget is not attached to the
  # world or if it's attached to the hand, then
  # undefined is returned.
  # Example: [0, 2, 1] means that this widget is
  # at
  #  world.children[0].children[2].children[1]
  pathOfChildrenPositionsRelativeToWorld: (pathSoFar) ->
    if !pathSoFar?
      pathSoFar =
        actualPath: []
        lengthOfChildrenArrays: []

    if @parent?
      pathSoFar.actualPath.push @parent.children.indexOf @
      pathSoFar.lengthOfChildrenArrays.push @parent.children.length
      @parent.pathOfChildrenPositionsRelativeToWorld pathSoFar
    else
      if @ == world
        pathSoFar.actualPath.reverse()
        pathSoFar.lengthOfChildrenArrays.reverse()
        return pathSoFar
      else
        return undefined

  
  # Returns all the internal AND terminal nodes in the subtree starting
  # at this node - including this node.
  # Remember that the @children property already sorts widgets
  # from bottom to top

  allChildrenBottomToTop: ->
    result = [@] # includes myself
    @children.forEach (child) ->
      result = result.concat child.allChildrenBottomToTop()
    result

  #: copying and serialization

  # My children as a copy or a save carries them: every child but one the world keeps under me and that is
  # no part of me (Widget.isLeftOutOfCopiesAndSaves: the text caret, an ephemeral overlay). A FRESH list in my
  # own order, never my children array itself, whether or not a child is left out -- a walker holds the answer
  # and never the live array. The Duplicator and the Serializer walk a widget's children through it.
  childrenCarriedByCopiesAndSaves: ->
    @children.filter (child) -> not child.isLeftOutOfCopiesAndSaves?()

  # Me and everything under me that a copy or a save of me carries, in allChildrenBottomToTop's order: a child
  # left out (childrenCarriedByCopiesAndSaves) is left out with all it holds. The copy closure
  # (Widget.allWidgetsInStructureForCopy) and the world snapshot's roots (Serializer.serializeWorld) are built
  # from it.
  subtreeCarriedByCopiesAndSaves: ->
    carried = [@]
    for child in @childrenCarriedByCopiesAndSaves()
      carried = carried.concat child.subtreeCarriedByCopiesAndSaves()
    carried

  #: structure

  # the easiest way here would be to just return
  #   @allChildrenBottomToTop().slice().reverse()
  # but that's slower.
  # So we do the proper visit here instead.
  allChildrenTopToBottomSuchThat: (predicate) ->
    collected = []


    # if I have children, then start from the top
    # one (i.e. the last in the array) towards the bottom
    # one and concatenate their respective
    # top-to-bottom lists
    for widgetNumber in [@children.length-1..0] by -1
      widget = @children[widgetNumber]
      collected = collected.concat widget.allChildrenTopToBottomSuchThat predicate

    # base case: after we checked all the
    # children, we add ourselves to the last position
    # of the list since this node is at the bottom of all of
    # its children...
    if predicate.call undefined, @
      collected.push @ # include myself

    return collected


  # A shorthand to run a function on all the internal/terminal nodes in the
  # subtree starting at this node - including this node - depth-first, in
  # paint order (this node first, then each child's own subtree, bottom
  # child before top child). Cheaper than @allChildrenBottomToTop(): no
  # intermediary arrays are built.
  forAllChildrenBottomToTop: (aFunction) ->
    aFunction.call undefined, @
    if @children.length
      @children.forEach (child) ->
        child.forAllChildrenBottomToTop aFunction
  
  # Return all "parent" nodes from the root down to this node (including both)
  allParentsBottomToTop: ->
    if @parent?
      someParents = @parent.allParentsBottomToTop()
      someParents.push @
      return someParents
    else
      return [@]
  
  # Not implemented via concat (as a simpler version could): concat is
  # slower than pushing an array element, since concat shallow-copies both
  # parts of the array.

  # Return all "parent" nodes from this node up to the root (including both)
  allParentsTopToBottom: ->
    return @allParentsBottomToTop().reverse()

  # this should be quicker than allParentsTopToBottomSuchThat
  # cause there are no concats making shallow copies.
  allParentsBottomToTopSuchThat: (predicate) ->
    result = []
    if @parent?
      result = @parent.allParentsBottomToTopSuchThat predicate
    if predicate.call(undefined, @)
      result.push @
    result

  allParentsTopToBottomSuchThat: (predicate) ->
    collected = []
    if predicate.call undefined, @
      collected = [@] # include myself
    if @parent?
      collected = collected.concat @parent.allParentsTopToBottomSuchThat predicate
    return collected

  # Am I `widget` or one of the widgets holding it (self included)? A program's way to learn whether a
  # widget it holds is inside another, nested by embed or by a person's drop. A loop up the chain,
  # answering at the first match, with no list built.
  # scripting API
  isAncestorOf: (widget) ->

    if Automator? and !widget?
      # this happens when in a test, you select
      # a menu entry that doesn't exist: the macro is looking for a widget or menu item that is not
      # in the world, and the report fails the test.
      console.error "INVARIANT_VIOLATED: isAncestorOf was asked about no widget -- in a test, the macro is looking for a widget/menu item that isn't present in the current world state"

    # test the widget itself
    if widget is @
      return true
    examinedWidget = widget
    # could use recursion, but
    # a loop will do too
    while examinedWidget.parent?
      examinedWidget = examinedWidget.parent
      if examinedWidget is @
        return true
    return false

  amITheFirstSibling: ->
    if @parent.children[0] == @
      return true
    return false

  amITheLastSibling: ->
    if @parent.children[@parent.children.length - 1] == @
      return true
    return false

  positionAmongSiblings: ->
    theCount = 0
    for eachSibling in @parent.children
      if eachSibling == @
        return theCount
      theCount++

  siblingBeforeMeIsA: (theConstructor) ->
    if @amITheFirstSibling()
      return false
    if @parent.children[@positionAmongSiblings()-1] instanceof theConstructor
      return true
    return false

  siblingAfterMeIsA: (theConstructor) ->
    if @amITheLastSibling()
      return false
    if @parent.children[@positionAmongSiblings()+1] instanceof theConstructor
      return true
    return false

  lastSiblingBeforeMeSuchThat: (predicate) ->
    theCount = 0
    indexOfWidget = undefined
    for eachSibling in @parent.children
      if eachSibling == @
        break
      if predicate.call undefined, eachSibling
        indexOfWidget = theCount
      theCount++

    if indexOfWidget?
      return @parent.children[indexOfWidget]
    else
      return undefined

  firstSiblingAfterMeSuchThat: (predicate) ->
    searchActuallyOngoing = false
    for eachSibling in @parent.children
      if searchActuallyOngoing
        if predicate.call undefined, eachSibling
          return eachSibling
      if eachSibling == @
        searchActuallyOngoing = true
    return undefined

  # The children a layout places: every child but the layout-inert chrome standing among them
  # (isLayoutInert: a resize handle, a caret, a tool's feedback).
  childrenInLayout: (whereToAct = @) ->
    whereToAct.children.filter (w) ->
      !w.isLayoutInert?()

  # find the nth child satisfying
  # a property.
  # This is used when finding
  # the nth buttons of a menu
  # having a particular label.
  # (so that we can say: automatically
  # click on the nth button labelled "X")
  nthChildSuchThat: (n, predicate) ->
    theCount = 0
    for w in @children
      if predicate.call undefined, w
        theCount++
        if theCount is n
          return w
    return undefined

  firstChildSuchThat: (predicate) ->
    @nthChildSuchThat 1, predicate

  SLOWfirstParentClippingAtBounds: (widgetToStartFrom = @) ->
    if widgetToStartFrom.parent?
      if widgetToStartFrom.parent.clipsAtRectangularBounds
        return widgetToStartFrom.parent
      else
        return widgetToStartFrom.parent.SLOWfirstParentClippingAtBounds()
    else
      return undefined

  firstParentClippingAtBounds: ->
    if @checkFirstParentClippingAtBoundsCache == WorldWdgt.structureVersion
      if world.doubleCheckCachedMethodsResults
        @_reportIfCachedDiverges "firstParentClippingAtBounds", @cachedFirstParentClippingAtBounds, @SLOWfirstParentClippingAtBounds(), "cached"
      return @cachedFirstParentClippingAtBounds

    if @parent?
      if @parent.clipsAtRectangularBounds
        result = @parent
      else
        result = @parent.firstParentClippingAtBounds()
    else
      result =  undefined

    if world.doubleCheckCachedMethodsResults
      @_reportIfCachedDiverges "firstParentClippingAtBounds", result, @SLOWfirstParentClippingAtBounds(), "uncached"

    @checkFirstParentClippingAtBoundsCache = WorldWdgt.structureVersion
    @cachedFirstParentClippingAtBounds = result


  
  # returns the first parent (going up from this node, including this node)
  # that is an instance of any of the given classes, as [theParent,
  # theMatchedConstructor]. Accepts multiple classes via varargs — there is
  # no separate "parentThatIsAnyOf" method, this already covers that case.
  parentThatIsA: (constructors...) ->
    # including myself
    for eachConstructor in constructors
      if @ instanceof eachConstructor
        return [@, eachConstructor]
    return undefined  unless @parent
    @parent.parentThatIsA constructors...


  # There would be another, simpler, implementation
  # which is also slower, where you first collect all
  # the children from top to bottom and then do the
  # test on each. But this is more efficient - we don't
  # need to create that entire list to start with, we
  # just navigate through the children arrays depth-first
  # (in reverse order though, see below)
  # and stop at the first widget that satisfies the test.
  topWdgtSuchThat: (predicate) ->
    # base case: a leaf tests only itself.
    if @children.length == 0
      if predicate.call undefined, @
        return @
      else
        return undefined
    # children tested top-to-bottom (last array index = topmost); first match wins.
    for widgetNumber in [@children.length-1..0] by -1
      widget = @children[widgetNumber]
      foundWidget = widget.topWdgtSuchThat predicate
      if foundWidget?
        return foundWidget
    if predicate.call undefined, @
      return @

    return undefined

  topmostChildSuchThat: (predicate) ->
    # tested top-to-bottom (last index = topmost); first match wins.
    for widgetNumber in [@children.length-1..0] by -1
      widget = @children[widgetNumber]
      if predicate.call undefined, widget
        return widget
    return undefined

  collectAllChildrenBottomToTopSuchThat: (predicate) ->
    collected = []
    if predicate.call(undefined, @)
      collected = [@] # include myself
    @children.forEach (child) ->
      collected = collected.concat(child.collectAllChildrenBottomToTopSuchThat(predicate))
    return collected

