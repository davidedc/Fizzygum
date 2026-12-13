# Points to a Widget. There can be multiple PointerWdgt(s) for any
# Widget.

class PointerWdgt extends BoxWdgt

  # the widget I point at. NOT a tracked reference edge (I am not in
  # world.widgetsReferencingOtherWidgets); I re-point myself from its own createPointerWdgt.
  target: undefined

  # my whole box takes the pointer, corners included, rather than the rounded box my
  # BoxyAppearance draws — I am a label you point at, not a shape you aim for
  catchesPointerAt: (aPoint) ->
    @boundsContainPoint aPoint

  constructor: (@target) ->
    super()

    @color = Color.create 160, 160, 160

    @_buildAndConnectChildren()

    @moveTo new Point 10 + 60 * 0, 30 + 50 * 1

  # build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns settled).
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->
    lmContent1 = new CollapsedStateIconWdgt
    # my label names my target the way a row names it, with the detail that tells it from its
    # kind (Widget.distinguishedRowName)
    lmContent2 = new StringWdgt @target.distinguishedRowName(), color: Color.WHITE
    # override inherited properties:
    lmContent2.isEditable = false

    lmContent2.fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.SCALEUP
    lmContent2.fittingSpecWhenBoundsTooSmall = FittingSpecTextInSmallerBounds.CROP


    lmContent3 = new CloseIconButtonWdgt

    @_addNoSettle lmContent1, layoutSpec: lmContent1._ensureDivisionBox()
    @_addNoSettle lmContent2, layoutSpec: lmContent2._ensureDivisionBox()
    @_addNoSettle lmContent3, layoutSpec: lmContent3._ensureDivisionBox()
    

    lmContent1.setMinAndMaxBoundsAndSpreadability (new Point 10,10) , (new Point 20,20), DivisionStackLayoutSpec.SPREADABILITY_NONE
    lmContent2.setMinAndMaxBoundsAndSpreadability (new Point 10,10) , (new Point 20,20), DivisionStackLayoutSpec.SPREADABILITY_MEDIUM
    lmContent3.setMinAndMaxBoundsAndSpreadability (new Point 10,10) , (new Point 20,20), DivisionStackLayoutSpec.SPREADABILITY_NONE


  activated: (pos) ->
    if @target.destroyed
      @inform "The pointed widget\nis dead!"
      return

    if @target.isAncestorOf @
      @inform "The pointed widget is\nalready open and containing\nwhat you just clicked on!"
      return

    if !@target.isOrphan()
      @target.createPointerWdgt()
    myPosition = @positionAmongSiblings()
    @parent.add @target, atIndex: myPosition
    # my place, where it stands free; where my holder lays out what it holds, the place the layout gives it, which a
    # program cannot set (Widget._whyAProgramCannotPlaceMe: the geometry setters refuse there)
    @target.moveTo @position()  if @target.isFreeFloating()
    @close()

  closeThis: ->
    @close()

  closeThisAndTarget: ->
    @target.close()
    @close()

  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    menu.addLine()
    menu.addMenuItem "Close this button", @, "closeThis"
    menu.addMenuItem "Close target widget", @, "closeThisAndTarget"
