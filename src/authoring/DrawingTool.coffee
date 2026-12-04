# THE PERSON'S PAINT TOOL for one key, what `new` makes: every member a tool's prototype has is
# DrawingToolBase's, and I declare none of my own beyond the constructor every class's prototype owns,
# so an inspector on a tool lists the tool's own members alone (DrawingToolBase's header says why) and
# its class button reads my name. My CLASS side holds what each stock key means (stockRecipes), and makes
# and keeps the tools, stock and the person's variants alike (of); statics live on the class function,
# which no member list of a tool enumerates.
class DrawingTool extends DrawingToolBase

  # THE STOCK TOOLS: what each stock key means, always -- an edit of a stock tool makes the person's
  # variant of it instead (DrawingToolBase.sourceChanged, User.drawingToolVariants) --, one RECORD per key
  # of member name -> CoffeeScript source, in the tool's member order. Holders speak in KEYS (their choice
  # of the piece "tool": User's and FrameWdgt's heldDrawingChoice), so this table is where a stock key
  # becomes behaviour, as the person's list is where a variant's key does; which keys a palette offers,
  # and the face of each, is the palette's
  # (PaintToolbarWdgt). Each source is TEXT a person reads and edits, as an injection takes it
  # (Widget.injectPropertyInto): a function literal, or a value written as code -- `sizes`, the pen's
  # pixels at the size steps 1, 2 and 3 a holder may hold (User.DRAWING_SIZE_STEPS), which the
  # surface's penSize reads at its holder's step. A paint surface puts every member on itself while it carries the
  # tool (CanvasGlassTopWdgt._takeUpToolInReach), so a member runs with @ the surface and speaks the
  # surface's paint verbs, in drawing pixels; the surface calls the hooks a member may be: strokeBegan,
  # strokeMoved and strokeEnded through a stroke, hovered at a move that lays no paint, each one a tool
  # may leave out. No member takes a name the surface answers (DrawingToolBase.nameTheSurfaceAnswers).
  #   A record's FIRST member is the one "Edit code" opens
  # (CodeInjectingSimpleRectangularButtonWdgt._memberToEdit), and its text opens with one comment line
  # naming the verbs the record uses, so the person who opens a tool reads its vocabulary first. Every
  # source is a '''-string: nothing in it is interpolated as this class is defined, and the build's
  # syntax gate compiles each member as a tool compiles it, so a stock recipe that does not compile
  # fails the build rather than a person's first stroke. No colour is written here: a recipe reads the
  # ink its surface's holder holds and the drawing's paper.
  @stockRecipes:
    pencil:
      strokeBegan: '''
        # verbs: dot, segment, previousPoint, ink, previewDot
        (pos) -> @dot pos, @ink(), 1
        '''
      strokeMoved: '''
        (pos) -> @segment @previousPoint(), pos, @ink(), 1
        '''
      hovered: '''
        (pos) -> @previewDot pos, 1
        '''
    brush:
      strokeBegan: '''
        # verbs: dot, segment, previousPoint, ink, penSize, previewDot
        (pos) -> @dot pos, @ink(), @penSize()
        '''
      strokeMoved: '''
        (pos) -> @segment @previousPoint(), pos, @ink(), @penSize()
        '''
      hovered: '''
        (pos) -> @previewDot pos, @penSize()
        '''
      sizes: '''
        [2, 6, 14]
        '''
    spray:
      strokeBegan: '''
        # verbs: sprayAt, ink, penSize
        (pos) -> @sprayAt pos, @ink(), @penSize(), 12
        '''
      strokeMoved: '''
        (pos) -> @sprayAt pos, @ink(), @penSize(), 12
        '''
      sizes: '''
        [8, 16, 28]
        '''
    eraser:
      strokeBegan: '''
        # verbs: dot, segment, previousPoint, paper, penSize, previewDot
        (pos) -> @dot pos, @paper(), @penSize()
        '''
      strokeMoved: '''
        (pos) -> @segment @previousPoint(), pos, @paper(), @penSize()
        '''
      hovered: '''
        (pos) -> @previewDot pos, @penSize()
        '''
      sizes: '''
        [6, 14, 30]
        '''
    fill:
      strokeBegan: '''
        # verbs: fillAt, ink
        (pos) -> @fillAt pos, @ink()
        '''
    "color picker":
      strokeBegan: '''
        # verbs: setInk, pixelAt, armPreviousTool
        (pos) ->
          @setInk @pixelAt pos
          @armPreviousTool()
        '''
    line:
      strokeMoved: '''
        # verbs: previewShape, shape, strokeStart, ink, penSize
        (pos) -> @previewShape 'line', @strokeStart(), pos, @ink(), @penSize(), false
        '''
      strokeEnded: '''
        (pos) -> @shape 'line', @strokeStart(), pos, @ink(), @penSize(), false
        '''
      sizes: '''
        [1, 3, 6]
        '''
    text:
      strokeEnded: '''
        # verbs: openPendingText, strokeStart
        (pos) -> @openPendingText @strokeStart()
        '''
      sizes: '''
        [12, 18, 28]
        '''
    rectangle:
      strokeMoved: '''
        # verbs: previewShape, shape, strokeStart, ink, penSize
        (pos) -> @previewShape 'rectangle', @strokeStart(), pos, @ink(), @penSize(), false
        '''
      strokeEnded: '''
        (pos) -> @shape 'rectangle', @strokeStart(), pos, @ink(), @penSize(), false
        '''
      sizes: '''
        [1, 3, 6]
        '''
    ellipse:
      strokeMoved: '''
        # verbs: previewShape, shape, strokeStart, ink, penSize
        (pos) -> @previewShape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), false
        '''
      strokeEnded: '''
        (pos) -> @shape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), false
        '''
      sizes: '''
        [1, 3, 6]
        '''
    "filled rectangle":
      strokeMoved: '''
        # verbs: previewShape, shape, strokeStart, ink, penSize
        (pos) -> @previewShape 'rectangle', @strokeStart(), pos, @ink(), @penSize(), true
        '''
      strokeEnded: '''
        (pos) -> @shape 'rectangle', @strokeStart(), pos, @ink(), @penSize(), true
        '''
      sizes: '''
        [1, 3, 6]
        '''
    "filled ellipse":
      strokeMoved: '''
        # verbs: previewShape, shape, strokeStart, ink, penSize
        (pos) -> @previewShape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), true
        '''
      strokeEnded: '''
        (pos) -> @shape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), true
        '''
      sizes: '''
        [1, 3, 6]
        '''

  # THE STOCK MEMBERS OF `toolKey` (stockRecipes), or undefined for a key naming no tool. A key is DATA
  # -- a holder's field, a loaded file's -- so it is answered only as one of the table's OWN keys:
  # "constructor" or "__proto__" names no tool.
  @stockMembers: (toolKey) ->
    DrawingTool.stockRecipes[toolKey]  if Object::hasOwnProperty.call DrawingTool.stockRecipes, toolKey

  # THE PERSON'S TOOL FOR `toolKey`, or undefined for a key naming no tool: one per key per person (the
  # acting person, world.user: what a palette and a paint surface ask), kept on the person
  # (User.drawingTools, a table keyed by data, so read by an own-key test) and made from what the key
  # means now -- a stock key its stock members (stockMembers), which no edit changes; a key of the
  # person's variants that variant's members (User.drawingToolVariantFor), the tool keeping its family
  # (`basedOn`) -- the first time it is asked, and again whenever that meaning is another record than
  # the one it was made from or last wrote (a world load replaced the person's variants:
  # User.replaceDrawingToolVariants). The same object every time, so an inspector open on it goes on
  # editing the person's tool. Compared by identity, so an ask costs a lookup and a compare.
  @of: (toolKey) ->
    person = world.user
    variant = person.drawingToolVariantFor toolKey
    meaning = DrawingTool.stockMembers(toolKey) ? variant?.members
    return undefined unless meaning?
    person.drawingTools ?= {}
    tool = person.drawingTools[toolKey]  if Object::hasOwnProperty.call person.drawingTools, toolKey
    tool ?= person.drawingTools[toolKey] = new DrawingTool toolKey
    tool.basedOn = variant.basedOn  if variant?
    tool._takeMembersFrom meaning  unless tool._madeFrom is meaning
    tool
