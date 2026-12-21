# A PEN SIZE CELL of the colour band (PaintColorsToolbarWdgt): a drawing choice cell of the piece
# "sizeStep" (HolderChoiceButtonWdgt) standing for one size step, its drawingChoice, counted from 1 (a
# tool's `sizes` table gives its pen's pixels at each: MarkWdgt.penSize). A press makes my step the one my
# holder holds, and I am the ACTIVE tool while it is.
#   MY FACE is my own appearance, a DOT as many px across as my step's nominal diameter
# (DOT_DIAMETERS: the steps' sizes as a person compares them, whatever each tool lays at that step),
# in the ink my holder holds NOW while I stand in a toolbar (_fillForMyState, read as the dot is
# painted): my band's dots double as its current-colour well, following the ink with nothing copied.
# My toolbar repaints my cell whenever my holder's choices move and whenever the editor focus moves or
# what it stands in changes (ToolbarWdgt.noteToolStatesChanged, which the world's announcement of the
# focus reaches: WorldWdgt._keepEditingOnScreenNoSettle), so a dot in a toolbar is never stale -- neither
# its ink nor its dimming, which follows the mark the focus may name (below). A copy of me standing in no
# toolbar -- the one an overflow row photographs (OverflowChevronButtonWdgt._miniatureOf) -- has no holder
# whose ink it could show, and paints its dot in the toolbar glyph ink, as every other copy's face is
# pictured.
#   A MARK SELECTED takes my step too: where the editor focus hands the tools of the window I work for a kept
# mark whose class takes a size (_markInReach), a press on me also gives it the box its stroke has at my step's
# size, its stroke laid again there (MarkWdgt.setPenSizeAtStep). I am lit by my holder's step alone, never by the
# mark's.
#   I HAVE NOTHING TO ACT ON while the tool in hand takes no size (hasSomethingToActOn) -- a fill, a colour
# picker, a filled shape, an empty hand -- and no mark that takes one is selected. My cell then shows me
# DIMMED, as every tool with nothing to act on is shown -- my dot in the dimmed glyph ink, still on the
# active plate while my step is held, so the step a sized tool will take shows through
# (GlassBoxBottomWdgt._fillForMyState) -- and a press on me is refused, as theirs is (activated).

class DrawingSizeButtonWdgt extends HolderChoiceButtonWdgt

  # THE DOTS' DIAMETERS, in px, one per size step from 1 (User.DRAWING_SIZE_STEPS of them)
  @DOT_DIAMETERS: [4, 8, 16]

  # the piece I choose: the pen's size step
  drawingPiece: "sizeStep"

  # what I am as a tool, my tooltip and my overflow row's name
  toolName: "pen size"

  #: initialization

  # my look: the dot of my step
  createAppearance: ->
    new DrawingSizeDotIconAppearance @

  #: drawing

  # MY DOT'S DIAMETER, in px: my step's (DOT_DIAMETERS), asked by my dot as it paints
  dotDiameter: ->
    DrawingSizeButtonWdgt.DOT_DIAMETERS[@drawingChoice - 1]

  # THE INK MY DOT IS DRAWN IN, asked by it as it paints (IconAppearance._iconColor): the dimmed glyph
  # ink while the cell I stand in shows me with nothing to act on (my header); else, standing in a
  # toolbar (ToolbarWdgt.toolbarOf), the ink my holder holds now; standing in none, or my holder
  # holding no ink, the toolbar glyph ink of every other face
  _fillForMyState: ->
    return WorldWdgt.theme.toolbarGlyphDimmed  if @parent?.holdsToolWithNothingToActOn?()
    ink = @_holder().heldDrawingChoice "ink" if ToolbarWdgt.toolbarOf(@)?
    ink ? super()

  #: testing

  # HAVE I SOMETHING TO ACT ON now -- does the tool in hand take a size (MarkWdgt.takesASize), or is a mark
  # that takes one selected in my reach (_markInReach)? A capability query, read by the cell I stand in for
  # its look and for my ink (GlassBoxBottomWdgt.holdsToolWithNothingToActOn), and by an overflow row
  # standing for me for its enablement. The tool in hand is the one a drawing in my window's content paints
  # with: its nearest holder of the tool, by the climb every drawing makes (User.holderOfDrawingPieceFor),
  # and the person's while I work for the person. Destroyed, I have nothing.
  hasSomethingToActOn: ->
    return false if @destroyed
    host = ToolbarWdgt.hostWindowOf @
    holder = if host?.contents? then User.holderOfDrawingPieceFor(host.contents, "tool") else world.user
    (MarkWdgt.takesASize holder.heldDrawingChoice "tool") or (@_markInReach host)?

  # THE MARK IN MY REACH: the subject the editor focus hands the tools of `host`, the window I work for
  # (WorldWdgt.editorStyleSubject, through ToolbarWdgt.hostWindowOf, as every tool of the editor's asks),
  # where it takes a size step (MarkWdgt.takesASizeStep: a kept mark whose class takes a size, selected);
  # else undefined -- no mark selected, or one in view-mode content, which hands over nothing
  _markInReach: (host) ->
    subject = world.editorStyleSubject host
    subject  if subject?.takesASizeStep?()

  #: event handling

  # A PRESS ON ME -- a tap on my cell, or an overflow row standing for me -- holds my step on my holder,
  # and gives the mark in my reach, if any, its box at my step's size (MarkWdgt.setPenSizeAtStep); it is
  # refused while I have nothing to act on (hasSomethingToActOn): a dimmed tool takes no press, whatever
  # its family (EditorContentPropertyChangerButtonWdgt.activated).
  activated: ->
    return unless @hasSomethingToActOn()
    super
    @_markInReach(ToolbarWdgt.hostWindowOf @)?.setPenSizeAtStep @drawingChoice
    return
