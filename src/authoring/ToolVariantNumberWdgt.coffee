# THE NUMBER ON A VARIANT'S CELL: the "2" of "spray 2" (User.drawingToolVariants), shown on the cell of a
# person's own tool, which wears its original's face (PaintToolbarWdgt._toolbarItemFor), so the cell says
# which of the family it is. The paint tool cell builds me with itself, as its child
# (CodeInjectingSimpleRectangularButtonWdgt), and I stand at its lower-right corner (cornerSpec), 1 px
# inside the plate the cell's state lights (toolCellPlateInset). A number is fixed once given
# (User.addDrawingToolVariant), so I am built once and never told of a change.
#   I AM WORDING, so my number is TYPED, never drawn, by my appearance (ToolVariantNumberAppearance: the
# theme's toolVariantNumber font role, the atlas-safe way a typed face is typed, the toolbar glyph ink),
# on a KNOCKOUT: my whole box filled first in the colour behind me (knockoutColor), which changes with
# the cell's state (at rest, hovered, pressed, lit), so the face's strokes under my number never cross
# it. My box is my number's: its width and a digit's height, and 1 px around them
# (ToolVariantNumberAppearance.extentOfNumber).
#   I CATCH NO POINTER (catchesPointerAt): a press on me is a press on the cell's tool I stand on, the
# whole of whose box is its target.
class ToolVariantNumberWdgt extends Widget

  # the number I show, as the text typed ("2")
  numberText: undefined

  # my corner knob, the layoutSpec the cell hands me at add() time (the pattern LayoutSpec.coffee names,
  # alongside HandleWdgt.cornerSpec): the cell's lower-right corner, backed off it by the plate's inset
  # and 1 px more
  cornerSpec: undefined

  #: initialization

  # `number` is the variant's number (2 and up), which I show as long as I stand: it never changes.
  constructor: (number) ->
    super()
    @numberText = String number
    @appearance = @createAppearance()
    inset = WorldWdgt.theme.toolCellPlateInset + 1
    @cornerSpec = new CornerInternalLayoutSpec 'bottomRight', 0, 0, new Point inset, inset
    @__commitExtent @appearance.extentOfNumber()

  createAppearance: ->
    new ToolVariantNumberAppearance @

  #: drawing

  # THE COLOUR BEHIND ME, which my appearance fills my box with under my number, read at every paint:
  # the fill the tool cell I stand in shows for its tool's state now -- the tool I stand on, whose
  # pointer state and whose being the tool in hand the cell lights (GlassBoxBottomWdgt.fillForToolState:
  # hovered, pressed, lit) --, or, where that fill is none (the cell at rest paints nothing), the body of
  # the nearest window I stand in, which then shows through the cell (its colour). Undefined while I
  # stand on no such tool (picked out of its cell) or in no window: my appearance then fills nothing.
  knockoutColor: ->
    tool = @parent
    return undefined unless tool?.isActiveTool? and tool.lightsAToolCell?()
    fill = GlassBoxBottomWdgt.fillForToolState tool, tool.isActiveTool()
    return fill  unless fill.isFullyTransparent()
    (@allParentsBottomToTopSuchThat (each) -> each.isFrame?())[0]?.color

  #: hit testing

  # THE ROLE (my header): something to look at, never a pointer target.
  catchesPointerAt: (aPoint) ->
    false
