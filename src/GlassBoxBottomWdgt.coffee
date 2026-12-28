# A TOOL CELL: the square a toolbar's tool stands in (ToolPanelWdgt wraps every tool it is given in
# one), which is also the larger target a thumbnail is grabbed by. It holds the tool -- its ITEM, its
# first child -- and, over a tool that is there only to be dragged out (not actionableAsThumbnail),
# the LID a press lands on (GlassBoxTopWdgt).
#
# A WIDGET OF THE PERSON'S OWN put into a toolbar stands in me as it stood outside, at its own size, shown small
# by the frame it stands in (miniature). WHAT I HAND OUT of it is ONE thing however it is taken: a fresh copy
# (copyOfToolToHandOut), as large and laid out as it. Its lid is a creator, so a click on it places that copy and
# a drag out of it carries it.
#
# MY CHILDREN HAVE TWO ROLES (ruling G3: a target and its mark are separate dials). What a tap on me
# reaches -- my lid, or a tool that takes its own taps (thumbnailClickReceiver) -- is the TARGET, and
# fills my whole square. My tool's PICTURE is the MARK, and stands in the MARK BOX, a toolMarkSize
# square centred in me, which keeps the picture clear of the band's border: a product's picture under
# its creator is sized to the mark box; a widget of the person's own is shown small in it; a tool that
# is its own target keeps my whole square and draws its picture at the mark box's side when it
# declares its face a picture (drawsFaceInToolMarkBox; I write it the side, glyphSize); a face drawn
# as a glyph for my whole square carries its own white space and is left as it is (_reLayoutSelf).
#
# MY LOOK is my tool's state and nothing else, every value a Theme role or metric (the draft's tool
# button): a PLATE toolCellPlateInset inside my square, rounded at toolCellCornerRadius, with no
# border (ToolCellAppearance), so it keeps clear of the border lines of a band as deep as I am; no
# fill at rest, so the glyph stands alone on whatever the strip stands on; toolCellHoverFill while
# my tool is hovered,
# toolCellPressedFill while it is pressed, toolCellActiveFill while it is the ACTIVE tool (hovered or
# not; pressed shows pressed). While my tool has NOTHING TO ACT ON (a property tool handed no subject
# that offers its verb, a pen size while the tool in hand takes none) I am DIMMED: no hover and no press
# fill -- the disabled look every control wears -- the active plate kept while my tool is the active one
# (a pen size's step stays shown; a property tool with nothing to act on is never active), and my
# tool's glyph re-inks itself in toolbarGlyphDimmed,
# asking me (EditorContentPropertyChangerButtonWdgt._fillForMyState), so my fill and its ink come
# from one answer. The pointer state is the hand's answer about the widget a press on me reaches
# (thumbnailClickReceiver: the lid, or the tool itself), when that widget is a tool that lights its
# cell (lightsAToolCell); whether my tool is active, and whether it has something to act on, are its
# own answers (isActiveTool, hasSomethingToActOn: capabilities, so a tool that is never active, or
# never dims -- a creator, a paint tool --, need not answer). The look is read from these as I am
# painted (_fillForMyState), and repainted when I am told one moved (noteItemStateChanged): by the
# tool whose pointer state moved (every tool family and the lid say so as the hand tells them), and
# by the toolbar I stand in when which tool is active, or which has
# something to act on, may have moved (ToolbarWdgt.noteToolStatesChanged: the selection, its style
# or its mode moved, a paint tool's holder changed its tool, or the toolbar docked or left). No tool
# pushes a colour onto me, and I keep none, so no family can leave one behind.
#
# MY TARGET IS CUT TO MY OUTLINE: it lies flush in my square, so I paint my children inside my rounded
# outline, and a press in one of my corner notches reaches neither me nor my target but whatever lies
# behind me (_roundedChildClipRadii: the rounded frame's mechanism, visual-design-system §4.7).
# Anywhere else in my square a press lands on my target, at rest as much as hovered: a fill of no
# colour changes how I paint, never my shape.

class GlassBoxBottomWdgt extends BoxWdgt

  # The LID over my tool, when my tool is there only to be looked at (not actionableAsThumbnail): what the tool
  # panel that wraps the tool lays over it and records here (ToolPanelWdgt._cellFor) -- a GlassBoxTopWdgt over a
  # widget a person put into the panel, which hands out a copy of it, or a product's creator over a picture of
  # its product (CreatorButtonWdgt.pictureForMyCell), which makes the product afresh; undefined when my tool
  # catches its own taps, and once my lid has left me (_reactToChildRemoved). A reference into my own subtree,
  # so a copy holds its own lid and a save keeps it.
  lid: undefined

  # THE FRAME THAT SHOWS A PERSON'S OWN WIDGET SMALL: a transform frame round it (showSmall), scaled until the
  # widget fits my mark box. The widget stands in it as it stood outside, at its own size, laid out as it was, so
  # what I show is the widget itself, small, and a copy of it leaves me as large as it came in. undefined when my
  # tool stands in me directly (a tool that takes its own taps, a product's picture). A reference into my own
  # subtree, as my lid is.
  miniature: undefined

  colloquialName: -> "tool cell"

  # my rounding is the tool cell's, from the theme, as I am built; my fill is read as I am painted
  constructor: ->
    super WorldWdgt.theme.toolCellCornerRadius
    @appearance = @createAppearance()

  # my look is the tool cell's: my state's fill painted as a PLATE inset in my box, my shape and my
  # children's clip staying my whole box
  createAppearance: -> new ToolCellAppearance @

  # I already stand in a tool panel's grid as a cell, so a panel I am added to seats me as I am and
  # wraps me in no second cell (ToolPanelWdgt._addNoSettle asks whatever it is given; only I answer).
  standsAsAToolCell: ->
    true

  # The one widget I wrap -- the tool this cell offers, which is what names the cell in a menu, and
  # what my copyOfToolToHandOut copies: read through the frame that shows it small, where it stands in one.
  glassBoxItem: ->
    if @miniature? then @miniature.soleContent() else @children[0]

  # STAND `tool` IN ME AT ITS OWN SIZE, SHOWN SMALL (the tool panel's, for a widget of the person's own:
  # ToolPanelWdgt._cellFor). My seating fits the frame to my mark box (_reLayoutSelf).
  showSmall: (tool) ->
    @miniature = new TrackingTransformFrameWdgt tool, (new TransformSpec 0, 1, "slot")
    @add @miniature

  # THE ONE THING I HAND OUT, whichever gesture takes it: a fresh copy of my tool, no Template itself, as large
  # as my tool, which stands in me at its own size (miniature). A click on my lid places it and a drag out of my
  # lid carries it (GlassBoxTopWdgt, through CreatorWdgt's two handlers), so the two cannot disagree. Undefined
  # when the copy is refused (Widget.fullCopy throws why, and the tool says it beside the hand: Refusal.saidBy).
  copyOfToolToHandOut: ->
    tool = @glassBoxItem()
    copy = Refusal.saidBy tool, => tool.fullCopy()
    return undefined unless copy?
    copy.isTemplate = false
    copy

  # The widget a TAP on me actually reaches, which is therefore what any PROJECTION of this cell
  # -- a toolbar overflow menu's row -- must click: one dispatch contract for every tool family.
  # A tool that is not actionable as a thumbnail wears a LID (ToolPanelWdgt puts one there), and
  # then the lid is what the pointer lands on and the lid is what carries the click; a tool that
  # handles its own clicks wears none and catches its taps itself. It is also the widget whose
  # pointer state my look shows.
  thumbnailClickReceiver: ->
    @lid ? @glassBoxItem()

  # MY LID LEFT ME, wherever it went (destroyed, or re-parented by "Attach"): I forget it, so a tap on
  # me reaches my tool again and I never name a widget standing elsewhere, or a destroyed one (the dock
  # slots' rule, FrameWdgt._freeDockSlotOf). A lid re-added to me is still mine. The frame that shows my
  # tool small, the same.
  _reactToChildRemoved: (child) ->
    @lid = undefined if child is @lid and child.parent isnt @
    @miniature = undefined if child is @miniature and child.parent isnt @

  # ===== my look =====

  # MY TOOL'S STATE MOVED: the hand's answers about the widget a press on me reaches moved (that
  # widget's notePointerStateChanged tells me: CreatorWdgt, EditorContentPropertyChangerButtonWdgt,
  # HolderChoiceButtonWdgt), or my tool may have become or stopped being the active
  # one, or gained or lost something to act on (told by my toolbar, ToolbarWdgt.noteToolStatesChanged:
  # the edited text, its style or its mode moved, a holder of a drawing choice changed it, the toolbar
  # docked or left). My look is read as I am painted, so I repaint -- my tool's glyph with me, whose
  # ink reads me -- and I pass the news on, so what shows my tool's state THROUGH me re-reads it: a
  # toolbar overflow menu's row for my tool, ticked by holdsActiveTool (OverflowChevronButtonWdgt).
  # markNonValueChange: what moved is not a value (I have none to deliver).
  noteItemStateChanged: ->
    @_changed()
    world.dataflow?.markNonValueChange @

  # Is my tool the ACTIVE one, by its own answer (isActiveTool, a capability: a tool that is never
  # active answers nothing)? Read by my look and by a menu row that reflects me
  # (MenuRowReflectionSpec.readerName).
  holdsActiveTool: ->
    @glassBoxItem()?.isActiveTool?() ? false

  # Has my tool NOTHING TO ACT ON, by its own answer (hasSomethingToActOn answering false; a tool that
  # answers nothing is never dimmed)? Read by my look and by my tool's ink
  # (EditorContentPropertyChangerButtonWdgt._fillForMyState).
  holdsToolWithNothingToActOn: ->
    @glassBoxItem()?.hasSomethingToActOn?() is false

  # My fill for my tool's state now, which my BoxyAppearance reads as it paints me (and no border: I
  # answer no stroke). Dimmed, whatever the pointer does, the active fill while my tool is active and
  # the rest fill otherwise; else the tool cell's look (fillForToolState).
  _fillForMyState: ->
    if @holdsToolWithNothingToActOn()
      return if @holdsActiveTool() then WorldWdgt.theme.toolCellActiveFill else WorldWdgt.theme.toolCellFill
    GlassBoxBottomWdgt.fillForToolState @thumbnailClickReceiver(), @holdsActiveTool()

  # THE TOOL CELL'S FILL for a tool whose pointer state `stateHolder` shows -- the hand's answers about
  # it (ActivePointerWdgt.pressesOn, restsOn), when it is a tool that lights a cell (lightsAToolCell:
  # every toolbar tool family, a cell's lid, the overflow chevron; an absent holder, or any other
  # widget -- a menu row standing in a cell shows its own hover --, reads as at rest) -- and which is or
  # is not the active tool: toolCellPressedFill while pressed, toolCellHoverFill while hovered, else
  # toolCellActiveFill while active, else toolCellFill. ONE answer for every wearer of the look: my
  # cells, and the toolbar's overflow chevron, which stands in no cell (OverflowChevronAppearance).
  @fillForToolState: (stateHolder, isActive) ->
    theme = WorldWdgt.theme
    if stateHolder?.lightsAToolCell?()
      return theme.toolCellPressedFill if world.hand.pressesOn stateHolder
      return theme.toolCellHoverFill if world.hand.restsOn stateHolder
    if isActive then theme.toolCellActiveFill else theme.toolCellFill

  # ===== my tool, cut to my outline =====

  # The per-corner radii [topLeft, topRight, bottomRight, bottomLeft] of the rounded outline my
  # children are cut to, or undefined when I have no rounding: my own outline's. My paint asks it
  # (below), and so does every descendant's pointer test (Widget.isPointerTargetAt, AM-I-UNCUT).
  _roundedChildClipRadii: ->
    radii = @appearance?.outlineCornerRadii?()
    return undefined unless radii? and Math.max(radii...) > 0
    radii

  # WHAT OF ME A SCROLLED PLANE KEEPS REACHABLE, in my parent's plane: my own box, read where a viewport
  # sizes its plane's frame from the boxes of what stands in it (Widget.subWidgetsMergedFullBounds, a
  # toolbar's strip). Where my children stand is my seating's output (_reLayoutSelf), never state to keep
  # in reach; and while my outline is rounded (_roundedChildClipRadii: the theme's tool cell corner
  # radius above 0) they are cut to it, in paint and for the pointer, so nothing of theirs shows or takes
  # a press past my box. Unrounded they are not cut, and my box is still all a scroll keeps in reach of
  # me. Their own geometry can reach past me while I stand new in a strip: the strip's add seats my tool
  # at my side (ToolPanelWdgt._addNoSettle), but the face inside my tool keeps the size my tool was built
  # at until the settle lays my tool out, which it does after the viewport around the strip has sized
  # its plane (parents first); counted, those pixels would widen the plane past its viewport and show a
  # scroll indicator over nothing.
  scrollOverflowBoundsInParentPlane: ->
    @bounds

  # Widget's content paint -- my own fill, my children, the selection overlay -- with my children
  # painted inside my rounded outline (Widget._paintChildrenInsideMyRoundedOutline, the rounded
  # frame's own): they lie inside my square, so nothing of theirs is lost but what my notches cut.
  # Unrounded, exactly Widget's body. ⚠ LOCKSTEP with Widget's
  # _fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow: an edit to that body must be
  # mirrored here.
  _fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow: (aContext, clippingRectangle, appliedShadow) ->
    @paintIntoAreaOrBlitFromBackBuffer aContext, clippingRectangle, appliedShadow
    radii = @_roundedChildClipRadii()
    if !radii?
      @_paintChildrenOver aContext, clippingRectangle, appliedShadow
    else
      damagedPartOfMe = @boundingBox().intersect clippingRectangle
      unless damagedPartOfMe.isEmpty()
        @_paintChildrenInsideMyRoundedOutline aContext, damagedPartOfMe, appliedShadow, radii
    @_paintOverlaysOverMySubtree aContext, clippingRectangle, appliedShadow

  # I SEAT EACH CHILD BY ITS ROLE (the two roles, my header): the target at my whole side, a product's
  # picture under its creator at the mark box's, a widget of the person's own shown small in the mark box.
  # A target whose face is a picture is told the mark box's side (glyphSize) BEFORE it is seated, since a
  # button lays its face out as its box is applied.
  _reLayoutSelf: ->

    @_repaintAsOneUnit =>

      markSide = WorldWdgt.theme.toolMarkSize
      target = @thumbnailClickReceiver()

      for w in @childrenNotHandlesNorCarets()

        # a menu item is sized to its text
        # (instead of `w instanceof MenuItemWdgt`; type-test-elimination campaign)
        if w.isTextSizedGlassBoxItem?()
          w._applyMoveTo @topLeft().add((new Point 0 ,(@height() - w.height())/2 ).round())
        else if w is target
          w.glyphSize = markSide if w.drawsFaceInToolMarkBox
          @_seatAtSide w, @width()
        else if w is @miniature
          w._showSmallInNoSettle @bounds.insetBy (@width() - markSide) / 2
        else
          @_seatAtSide w, markSide

  # size `w` to a square of `side` -- to that square's fit of its own ratio, where it locks one
  # (idealRatioWidthToHeight: its longer side is `side`) -- and centre it in my box
  _seatAtSide: (w, side) ->
    if w.idealRatioWidthToHeight?
      ratio = w.idealRatioWidthToHeight
      if ratio > 1
        # more wide than tall
        w._applyExtent new Point side, side / ratio
      else
        # more tall than wide
        w._applyExtent new Point side * ratio, side
    else
      w._applyExtent new Point side, side
    w._applyMoveTo @topLeft().add((new Point (@width() - w.width())/2 ,(@height() - w.height())/2 ).round())
