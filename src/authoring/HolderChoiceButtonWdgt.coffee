# A DRAWING CHOICE CELL: a toolbar tool standing for ONE CHOICE of one PIECE of what a person paints
# with -- a tool, an ink, a pen's size step (drawingPiece, one of User.DRAWING_CHOICE_FIELDS' pieces;
# drawingChoice, the value). I answer my own press: I set my choice of my piece on my HOLDER -- the
# window whose edge slot my toolbar occupies while it is docked, the person while it floats
# (ToolbarWdgt.hostWindowOf) -- and I am the ACTIVE tool exactly while my holder holds my choice of
# my piece. Both holders answer the same keyed pair (heldDrawingChoice, holdDrawingChoice), so I never
# ask which kind I found. I push nothing onto any drawing: each piece is read, when it is used, from
# the drawing's own nearest holder of that piece (User.holderOfDrawingPieceFor).
#   A subclass names its piece (a class's cells all choose one), its face and its name as a tool;
# the paint tool cell adds what a press on a TOOL means beyond holding it
# (PaintToolButtonWdgt).
#
# I LOOK LIKE EVERY OTHER TOOL: my hover / press state shows on the tool cell I stand in
# (lightsAToolCell, notePointerStateChanged), which also shows whether I am the ACTIVE tool
# (isActiveTool) -- one look for every choice cell, the cell's active plate. My face is either a face
# widget (the `face` option: a tool's icon, built in the toolbar glyph ink) or my own appearance (a
# subclass's createAppearance: an icon appearance, inking itself in what I answer as my fill,
# _fillForMyState), drawn in the mark box my cell names.

class HolderChoiceButtonWdgt extends SimpleRectangularButtonWdgt

  # WHICH PIECE OF A DRAWING CHOICE I choose ("tool" | "ink" | "sizeStep": User.DRAWING_CHOICE_FIELDS),
  # declared by each subclass: what my toolbar tells a window wearing it that the window holds
  # (ToolbarWdgt.drawingPiecesHeld).
  drawingPiece: undefined

  # MY CHOICE of my piece, the value I set on my holder and am active while it holds: a tool's KEY, an
  # ink's Color, a size step's number. A VALUE rather than my identity, because the fact outlives every
  # toolbar that shows it (User). undefined for a cell that chooses its value elsewhere (a
  # prompt: MoreColorsButtonWdgt), and for the one that chooses nothing, the empty hand (PointerButtonWdgt).
  drawingChoice: undefined

  # I act on my own press rather than standing in a cell waiting to be dragged out, so the tool
  # grid puts no glass LID over me and a tap on my cell reaches me (ToolPanelWdgt._addNoSettle,
  # and the dispatch law on CommandSpec).
  actionableAsThumbnail: true

  # MY FACE IS A PICTURE that fills the room my box gives it, so the tool cell I stand in -- whose whole
  # square is my target -- names the side it is drawn at (GlassBoxBottomWdgt._reLayoutSelf, the mark
  # box), and I seat my face in that side (_faceBoundsIn), or my own appearance draws in it.
  drawsFaceInToolMarkBox: true

  # THE SIDE MY FACE IS DRAWN AT inside my box: the tool cell I stand in writes it as it seats me, my
  # box staying the cell's whole target; unset, my face fills the room my padding leaves.
  glyphSize: undefined

  # WHAT I AM AS A TOOL, in a word: the name I am given (the `toolName` option: a paint tool cell's
  # tool in a person's words, MarkWdgt.wordsFor), else my face widget's (the icon's toolName --
  # "pencil", "toothpaste"), else my class's, which I show as my tooltip too, and by which a toolbar's
  # overflow row names me (OverflowChevronButtonWdgt).
  toolName: undefined

  #: initialization

  # `drawingChoice` is the choice I stand for; the options: `face`, the icon widget I show (a subclass
  # whose own appearance is its face gives none), and `toolName`, my name as a tool where my face's
  # would not do. No target and no action: I answer my own press (activated), so the inherited trigger
  # has nothing to dispatch.
  constructor: (@drawingChoice, opts = {}) ->
    super face: opts.face
    # no rectangle and no border: my class's appearance is my face, or none at all -- and the
    # undefined appearance paints nothing, my whole box still catching the pointer
    # (Widget.catchesPointerAt)
    @appearance = @createAppearance()
    @strokeColor = undefined
    name = opts.toolName ? opts.face?.toolName
    @toolName = name if name?
    @toolTipMessage = @toolName

  # my look: none of my own while a face widget shows me; a subclass whose face is its own appearance
  # answers that appearance
  createAppearance: ->
    undefined

  #: event handling

  # MY HOVER AND PRESS show on the tool cell I stand in, never on me (GlassBoxBottomWdgt.fillForToolState
  # asks this of the widget whose state a cell shows).
  lightsAToolCell: ->
    true

  # The hand's answers about me may have moved (ActivePointerWdgt._tellPointerStateChanged): I paint
  # nothing of my pointer state, so I tell the cell I stand in, which repaints over me. A parent that
  # is no cell answers nothing.
  notePointerStateChanged: ->
    @parent?.noteItemStateChanged?()

  #: drawing

  # THE INK MY OWN FACE IS DRAWN IN, which an icon appearance of mine asks as it paints
  # (IconAppearance._iconColor): the toolbar glyph ink, the ink of every toolbar's glyphs. A face widget
  # carries its own ink, built in, and asks nothing of me.
  _fillForMyState: ->
    WorldWdgt.theme.toolbarGlyph

  #: layout

  # MY FACE IS A PICTURE (Widget.isPointerTargetAt, AM-I-A-PICTURE): nothing in it is a pointer
  # target, so a press on it is a press on me, and the press, the release and the click all reach me
  # together -- my cell shows pressed while the press lasts, and once it ends, hovered or at rest by
  # where the pointer is (the hand's answers about me).
  _showsChildAsAPicture: (child) ->
    child is @faceWidget

  # MY FACE'S BOX in the room my padding leaves (ButtonWdgt._reLayout's soft hook): the mark box my cell
  # names (glyphSize), centred, never larger than the room; all of the room while no cell has named one.
  _faceBoundsIn: (room) ->
    return room unless @glyphSize?
    side = Math.min @glyphSize, room.width(), room.height()
    origin = new Point room.left() + Math.round((room.width() - side) / 2), room.top() + Math.round((room.height() - side) / 2)
    origin.extent new Point side, side

  #: accessing

  # WHO HOLDS MY PIECE: the window my toolbar works for, else the person. Read at every asking, never
  # stored, so a toolbar that docks or floats away is answered by its new holder at once.
  _holder: ->
    ToolbarWdgt.hostWindowOf(@) ? world.user

  #: testing

  # Am I the ACTIVE tool -- does my holder hold my choice of my piece, by the one meaning of the same
  # choice its own write goes by (User.sameDrawingChoice: an equal ink counts)? My cell asks at every
  # derivation of its look, and an overflow row standing for my cell ticks by the same answer. A holder
  # holding nothing for my piece makes no cell active, but the pointer's, which answers for itself (PointerButtonWdgt).
  isActiveTool: ->
    held = @_holder().heldDrawingChoice @drawingPiece
    held? and User.sameDrawingChoice held, @drawingChoice

  #: event handling

  # A press on me is about my holder and about nothing above me, so the click ENDS here rather than
  # climbing the strip -- the shape every other toolbar tool has (a creator button and an
  # editor-property button both end their clicks the same way). A tap on my cell and my overflow row
  # (OverflowChevronButtonWdgt.triggerToolFromMenu) both arrive here, and set on my holder the choice a
  # press on me holds (_choiceAPressHolds).
  #   No settle here: the person's write is an ANNOUNCEMENT the cycle's dataflow drain delivers to
  # every toolbar, and a window's write tells its docked toolbars itself (FrameWdgt.holdDrawingChoice).
  activated: ->
    if @ifInsidePopUpThenClosesUnpinnedPopUpsWhenClicked
      @propagateKillPopUps()
    @_holder().holdDrawingChoice @drawingPiece, @_choiceAPressHolds()
    return

  # THE CHOICE A PRESS ON ME HOLDS: mine. A cell whose press means more answers its own.
  _choiceAPressHolds: ->
    @drawingChoice

  # AN INK CELL'S SECOND ROLE (a swatch's press, DrawingInkButtonWdgt; More colors' answer,
  # MoreColorsButtonWdgt): the text in my reach is written in `ink` from now on -- what the editor focus
  # hands the tools of the window I work for (WorldWdgt.editorStyleSubject), where it answers setTextColor --
  # a kept mark selected answers it too, taking `ink` as the ink its stroke is laid in (MarkWdgt.setTextColor).
  # Nothing in reach, or a subject that takes no text colour (a drawing with no text pending), and only the
  # ink changes.
  _inkTheTextInReach: (ink) ->
    subject = world.editorStyleSubject ToolbarWdgt.hostWindowOf @
    subject.setTextColor ink  if subject?.setTextColor?
    return
