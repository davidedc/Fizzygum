# THE PAINT SURFACE ("the glass"): the transparent canvas over a drawing's canvas
# (@underlyingCanvasWdgt). A tool lays its paint on the canvas under me, in the drawing's own pixels,
# and shows its feedback -- the outline of where it would land -- on my own raster, which holds
# nothing else.
#
# I TAKE MY TOOL UP WHEN I AM USED. A tool is the person's DrawingTool for a key (DrawingTool.of: made
# from the person's edit of that tool, else from DrawingTool's stock recipes), whose members I carry as
# INSTANCE members of mine while I carry it, each compiled on me from its source. A press and a move
# that lays no paint each ask, at that very event, which tool I should carry: none while my
# drawing sits in view-mode content, else the one my nearest holder of the tool holds (_holderOf: the
# nearest window whose content I stand in and that wears a toolbar choosing that piece, else the
# person). Nothing pushes a tool onto me and nothing has to tell me when the answer changes, so no
# change of hand, of window, of docking, of nesting, of mode or of the person's edit can leave me
# carrying a stale one. The ink and the pen's size step are read the same way, each from its own
# piece's nearest holder, at every use (ink, penSize) -- the person's where that holder holds none
# (_choiceToPaintWith).
#
# A STROKE IS A PRESS. My six pointer handlers are the stroke's whole life, and each maps its point
# ONCE, through the canvas's drawingPointAt, to a drawing pixel before any tool code sees it. A tool's
# members are HOOKS I call, each one a tool may leave out: strokeBegan at the press that opens a
# stroke, strokeMoved at each pressed move over me while it is open, strokeEnded at its release,
# hovered at a move that lays no paint. A stroke is one STEP of the canvas's (beginStep at its press,
# endStep at its release), so a press that is cancelled puts the drawing back as the step found it,
# its pixels and what a first paint sets (cancelStep), and calls no hook. A hook paints only through
# my paint verbs, below: the one vocabulary every tool speaks, in whole drawing pixels.

class CanvasGlassTopWdgt extends CanvasWdgt

  underlyingCanvasWdgt: undefined
  defaultRejectDrags: true

  # THE CODE MY TOOL MEMBERS CAME FROM: the member code (DrawingToolBase.memberCode, a JSON text of
  # member name -> source) of the tool I last took up, undefined while I carry none. My take-up
  # compares it with the code of the tool I should carry now, and takes the next tool up on a change.
  # A plain saved field: after a load or a copy it still names what my restored members came from, so
  # the first use after either compares truly.
  _takenUpToolCode: undefined
  # THE MEMBERS I PUT ON ME at that take-up, by name, in its order: the members of that code I took up
  # and made (_takeUpToolInReach), and the names my next change removes, so what I remove is exactly
  # what I put on me. A plain saved field, as the code beside it.
  _takenUpMemberNames: undefined

  # IS A STROKE OPEN ON ME: from the press that opens it (pressBegan) until that press ends or is
  # cancelled. A moment of one gesture, which neither a copy nor a save carries.
  _strokeOpen: false
  # THE STROKE'S LAST POINT, a drawing pixel (what previousPoint answers a tool that joins its points),
  # or undefined where the run is broken: the pointer left me mid-stroke (hoverExited), and the next
  # pressed move over me starts the run again at its own point, so no join crosses the drawing where
  # the pointer never went. A moment of one gesture, as the flag above.
  _previousPoint: undefined
  # DOES AN OUTLINE SHOW ON MY RASTER (previewDot)? A fact of my raster, so it goes where my raster
  # goes: a copy keeps both (the Duplicator copies a raster's pixels), a save keeps neither (my raster
  # is a render cache, Widget's backBuffer, so a restored glass starts clear).
  _previewShown: false
  @serializationTransients: ["_strokeOpen", "_previousPoint", "_previewShown"]
  @copyTransients: ["_strokeOpen", "_previousPoint"]

  #: initialization

  constructor: ->
    super
    # the overlay canvas is usually attached to a Canvas
    # which unfortunately is a Panel (it shouldn't, it should
    # just clip at its bounds as a ClippingWdgt TODO ). So, usually
    # things inside a Panel can be dragged-out of it, so we have
    # to avoid that here
    @isLockingToPanels = true

  #: printing

  # what a person calls me: the surface a drawing is painted on
  colloquialName: -> "paint surface"

  #: hit testing

  # I clear myself to FULLY TRANSPARENT, so my CanvasAppearance's per-pixel answer (which I would
  # otherwise take, as every CanvasWdgt does) is "the pointer is never on me" — and hover would stop
  # registering the moment the paint surface is clean. My whole box takes the pointer instead:
  # that is what makes me the glass over the canvas. ⚠ It belongs HERE and not in whichever
  # client builds me (ImageWdgt today) — set from outside, a second client, or one dropped line,
  # silently gets a dead paint surface.
  catchesPointerAt: (aPoint) ->
    @boundsContainPoint aPoint

  #: colour roles

  # I lay no paper: my raster starts clear, so the canvas under me shows through me (CanvasWdgt
  # lays its role's paper when it holds no colour of its own; as glass, I answer none).
  _surfaceFill: ->
    undefined

  #: event handling

  # WHILE A TOOL IS IN MY REACH a drag that starts on me is that tool's stroke, which is what I am for,
  # and nothing competes for it. The hand asks this of a press's ancestry
  # (ActivePointerWdgt._touchPressArmsAtOnce) to know whether a FINGER must press and hold before its
  # drag means what a mouse drag means: on a drawing with a tool in reach it never does. With none (view
  # mode, an empty holder) I own no drag, and a finger's drag on me scrolls the pane around my drawing.
  ownsDragsStartingOnMe: ->
    @_toolInReach()?

  # A PRIMARY PRESS ON ME (Widget.pressBegan says what a receiver answers). While a tool is in my reach
  # I take the press as the start of its stroke and KEEP it, as a piece of layout chrome owning its
  # drag does (LayoutChromeWdgt.pressBegan): I raise what I stand in, as every press does, and the
  # press goes no further, so a pane around my drawing that scrolls by a plain drag never takes the
  # stroke for a drag-scroll and scrolls under it. The stroke opens here: my feedback goes, I take up
  # the tool in my reach (a finger has no hover, so a press must), the canvas opens a step, and
  # the tool's strokeBegan runs at the press's pixel. A take-up that throws does so before anything
  # opens, and I stay in the press's audience, so its ending finds no stroke; a strokeBegan that throws
  # does so with the stroke and its step open, so its pressed moves go on and its release closes both,
  # keeping what was laid. With no tool in reach I pass the press on, as any widget does.
  pressBegan: (pos) ->
    if @ownsDragsStartingOnMe()
      @bringToForeground()
      @_clearPreview()
      @_takeUpToolInReach()
      point = @underlyingCanvasWdgt.drawingPointAt pos
      @underlyingCanvasWdgt.beginStep()
      @_strokeOpen = true
      @_previousPoint = point
      @strokeBegan? point
      return false
    super

  # A PRESSED MOVE OVER ME. With a stroke open on me it is the stroke's next point: the tool's
  # strokeMoved runs at its pixel, and the pixel becomes the stroke's last point. A run the pointer
  # broke by leaving me (hoverExited) starts again here, at this point. With no stroke open on me -- a
  # stroke that began elsewhere passing over, a press that is not primary -- it lays no paint: it is a
  # hover (the pointer's own rule: a paint tool lays paint under the primary button, and previews under
  # any other), so ink stays on the drawing its stroke began on.
  #   strokeMoved is told when the point CHANGES: a pressed move mapping to the stroke's last point
  # does nothing. The pointer re-sends a pressed move at a standing position every cycle, so without
  # this a stroke held still would lay its segment again and again -- unseen in an opaque ink, a
  # translucent one darkening once per cycle. Paint is a function of the pointer's events, never of
  # the clock: a tool held still paints once.
  pressMoved: (pos) ->
    return @hoverMoved pos  unless @_strokeOpen
    point = @underlyingCanvasWdgt.drawingPointAt pos
    return if @_previousPoint?.equals point
    @_previousPoint ?= point
    @_clearPreview()
    @strokeMoved? point
    @_previousPoint = point

  # THE STROKE'S RELEASE: the tool's strokeEnded runs at the release's pixel, then the canvas closes
  # the step, whatever the hook did. A release that ends no stroke of mine does nothing.
  pressEnded: (pos) ->
    return unless @_strokeOpen
    try
      @strokeEnded? @underlyingCanvasWdgt.drawingPointAt pos
    finally
      @_strokeOpen = false
      @_previousPoint = undefined
      @underlyingCanvasWdgt.endStep()

  # A CANCELLED PRESS (a scroll took it, a lift, an abort): my feedback goes, and a stroke it opened
  # leaves no trace -- the canvas puts the drawing back as the step found it, and no hook runs.
  pressCancelled: ->
    @_clearPreview()
    return unless @_strokeOpen
    @_strokeOpen = false
    @_previousPoint = undefined
    @underlyingCanvasWdgt.cancelStep()

  # A MOVE THAT LAYS NO PAINT: my old feedback goes, and the tool in my reach shows where it would
  # land (its hovered hook) -- unless the hand carries a widget, whose drop is what a person is aiming
  # then, so I show nothing over it.
  hoverMoved: (pos) ->
    @_clearPreview()
    return if world.hand.isThisPointerDraggingSomething()
    @_takeUpToolInReach()
    @hovered? @underlyingCanvasWdgt.drawingPointAt pos

  # The pointer leaves me: my feedback goes, and a stroke open on me breaks its run (_previousPoint),
  # so its next point over me is not joined to the point where it left.
  hoverExited: ->
    @_clearPreview()
    @_previousPoint = undefined

  #: paint verbs

  # THE INK TO PAINT WITH: the one my nearest holder of the ink holds, else the person's
  # (_choiceToPaintWith), read at every use
  ink: ->
    @_choiceToPaintWith "ink"

  # THE PEN'S SIZE, in drawing pixels: my tool's `sizes` table at the size step my nearest holder of
  # the step holds, else the person's (_choiceToPaintWith, from 1), and 1 for a tool with no table or a
  # step it has no size for
  penSize: ->
    @sizes?[@_choiceToPaintWith("sizeStep") - 1] ? 1

  # THE DRAWING'S PAPER (CanvasWdgt.paperColor of the canvas under me): what an eraser paints with
  paper: ->
    @underlyingCanvasWdgt.paperColor()

  # THE STROKE'S LAST POINT (_previousPoint): the press's pixel during strokeBegan, the point before
  # this one during strokeMoved, the point itself where the run broke
  previousPoint: ->
    @_previousPoint

  # A DOT of `ink`, `size` pixels across, centred on the drawing pixel `at`: a segment from the pixel to
  # itself, so a dot and a segment's every step are the same nib
  dot: (at, ink, size) ->
    @segment at, at, ink, size

  # A LINE of `ink` from the drawing pixel `from` to `to`, both ends included, with no gap however far
  # apart they are: the integer line between them (Bresenham's), one pixel per step, the nib
  # (_nibRows) stamped at every step. Size 1 is that line itself; a larger size is a round nib `size`
  # pixels across, so a stroke of size 6 covers the rows from 3 above its line to 2 below it. Every
  # pixel is WHOLE, laid by integer fillRect on the canvas's painting context in drawing pixels
  # (getContextForPainting, the door, told the rectangle the line covers), so every backend lays the
  # same pixels. Points are taken at their pixel (floored) and the size at its nearest whole pixel,
  # 1 at least.
  segment: (from, to, ink, size) ->
    size = Math.max 1, Math.round size
    x = Math.floor from.x
    y = Math.floor from.y
    endX = Math.floor to.x
    endY = Math.floor to.y
    rows = @_nibRows size
    half = Math.floor size / 2
    covered = new Rectangle Math.min(x, endX) - half, Math.min(y, endY) - half, Math.max(x, endX) - half + size, Math.max(y, endY) - half + size
    context = @underlyingCanvasWdgt.getContextForPainting covered
    context.fillStyle = ink.toString()
    stepX = if x < endX then 1 else -1
    stepY = if y < endY then 1 else -1
    spanX = Math.abs endX - x
    spanY = -Math.abs endY - y
    error = spanX + spanY
    loop
      for [row, first, last] in rows
        context.fillRect x + first, y + row, last - first + 1, 1
      break if x is endX and y is endY
      twice = 2 * error
      if twice >= spanY
        error += spanY
        x += stepX
      if twice <= spanX
        error += spanX
        y += stepY
    return

  # THE OUTLINE OF THE NIB `size` pixels across, centred on the drawing pixel `at`, shown on my raster
  # in the preview role (Theme.paintPreviewOutline): the nib's pixels that touch a pixel outside it,
  # side by side or above and below (the whole nib, for a nib 2 pixels across or less). It replaces the
  # outline shown before it; the drawing under me is never touched.
  previewDot: (at, size) ->
    size = Math.max 1, Math.round size
    x = Math.floor at.x
    y = Math.floor at.y
    rows = @_nibRows size
    @_clearPreview()
    context = @_previewContext()
    context.fillStyle = WorldWdgt.theme.paintPreviewOutline.toString()
    for [row, first, last], index in rows
      above = rows[index - 1]
      below = rows[index + 1]
      for column in [first..last]
        onTheEdge = column is first or column is last or !above? or !below? or
          column < above[1] or column > above[2] or column < below[1] or column > below[2]
        context.fillRect x + column, y + row, 1, 1  if onTheEdge
    @_previewShown = true
    @_changed()

  #: drawing

  # THE NIB `size` pixels across, as its rows from top to bottom, each [row, first, last]: the row's
  # offset from the pixel it is centred on and the first and last columns it covers there. A pixel is
  # in the nib when the centre of its square lies strictly inside the circle `size` across around the
  # nib's centre (the centre of the middle pixel for an odd size, the corner where the middle four
  # meet for an even one): so a size covers exactly `size` rows and columns, those of size 6 from 3
  # before its pixel to 2 after, and size 1 is the pixel alone. Whole numbers only, so every backend
  # reads the same nib.
  _nibRows: (size) ->
    odd = size % 2
    half = Math.floor size / 2
    rows = []
    for row in [-half...size - half]
      down = 2 * row + 1 - odd
      across = (column for column in [-half...size - half] when (2 * column + 1 - odd) * (2 * column + 1 - odd) + down * down < size * size)
      rows.push [row, across[0], across[across.length - 1]]  if across.length > 0
    rows

  # MY RASTER'S CONTEXT, framed in the DRAWING's pixels: my raster made, or remade at my size, here at
  # use (a drawing that appears under a resting pointer is hovered before anything paints it, so my
  # feedback can come before my raster), and scaled so a drawing pixel covers the part of my raster
  # that shows it (my extent over the drawing's grid, at the pixel ratio).
  _previewContext: ->
    context = @_createRefreshOrGetBackBuffer().canvasContext
    grid = @underlyingCanvasWdgt.drawingExtent()
    context.setTransform ceilPixelRatio * @width() / grid.x, 0, 0, ceilPixelRatio * @height() / grid.y, 0, 0
    context

  # MY FEEDBACK GOES, if any shows (_previewShown): my raster cleared to transparent, which is all it
  # ever holds besides the outline, so the drawing under me shows through again.
  _clearPreview: ->
    return unless @_previewShown
    @_previewShown = false
    return unless @backBuffer?
    context = @backBuffer.canvasContext
    context.setTransform 1, 0, 0, 1, 0, 0
    context.clearRect 0, 0, @backBuffer.canvas.width, @backBuffer.canvas.height
    @_changed()

  #: the tool

  # Bring my tool members in line with the tool I should carry NOW. COST PER USE, while nothing
  # changed: the tool asked of my holder (DrawingTool.of: a lookup and an identity compare) and one
  # string compare of its member code with the one I took up -- the same string, so equal by
  # reference. On a change, every member I put on me at my last take-up goes, read from my own saved
  # field, before the new tool's members are compiled on me from their sources, never shared as the
  # tool's own functions: a `=>` a person types binds me, and a copied or loaded drawing compiles its
  # own from its {"$src"} either way. So two tools never mix on me.
  #   The member code is read ONCE, where it is parsed, and filtered there: a member under a name I
  # already answer is NEVER put on me (DrawingToolBase.nameTheSurfaceAnswers), whatever brought it into
  # the tool -- a file's record, code run elsewhere -- since standing over a name of mine would break me;
  # such a record is inert on every surface, while the inspector on the tool still lists the member and
  # its Remove removes it. Each other member is put on me in its own try, and the code and the names I
  # made are recorded whatever happened, so no failure is tried again at the next use; a member that
  # fails (its text throws as it is evaluated: DrawingToolBase._standInFor) is simply absent from me,
  # and after all of them the first failure is rethrown, ONCE, to the pointer event's catch, which says
  # it in the Error log.
  _takeUpToolInReach: ->
    wanted = @_toolInReach()?.memberCode()
    return if wanted is @_takenUpToolCode
    # public-call-sanctioned: removeOwnProperty and injectProperty are the edit verbs of my own
    # instance members -- settle-free, touching no geometry -- and taking a tool up IS editing them
    @removeOwnProperty name for name in @_takenUpMemberNames ? []
    @_takenUpToolCode = wanted
    @_takenUpMemberNames = made = []
    firstFailure = undefined
    for own name, source of (if wanted? then JSON.parse wanted else {}) when !DrawingToolBase.nameTheSurfaceAnswers name
      try
        @injectProperty name, source
        made.push name
      catch error
        firstFailure ?= error
    throw firstFailure if firstFailure?
    return

  # The tool I should carry now, or undefined for none: none while my drawing sits in view-mode content
  # (Widget.sitsInViewModeContent: the canvas under me holds my drawing's mode, which the container
  # coordinating it sets -- a Drawings Maker's edit toggle reaches it there, through the Maker's pane,
  # which flips its page (DrawingViewportWdgt's edit mode cores), and the page's own toggle reaches the
  # Maker's bar through that pane -- and view mode around the drawing reaches in too, up to the nearest
  # window with an edit toggle), else the person's tool for
  # the key my holder of the tool holds (DrawingTool.of: the person's edit of that tool, else the
  # stock one); a holder holding no key gives none.
  _toolInReach: ->
    return undefined if @sitsInViewModeContent()
    toolKey = @_holderOf("tool").heldDrawingChoice "tool"
    DrawingTool.of toolKey  if toolKey?

  # WHO HOLDS `piece` OF MY DRAWING CHOICES (User.DRAWING_CHOICE_FIELDS): climbing my ancestors, the
  # first window whose CONTENT I stand in (its contents is the child the climb came up through -- a
  # band is no window's content) and that wears a toolbar choosing that piece
  # (ToolbarWdgt.wearsDrawingPiece); none, and the person does. The nearer holder wins: a drawing
  # inside a window wearing a toolbar for a piece follows that window for it, never the hand.
  _holderOf: (piece) ->
    cameThrough = @
    holder = @parent
    while holder?
      return holder if holder.isFrame?() and holder.contents is cameThrough and ToolbarWdgt.wearsDrawingPiece holder, piece
      cameThrough = holder
      holder = holder.parent
    world.user

  # WHAT I PAINT WITH of `piece` -- the ink, the pen's size step: my nearest holder's choice of it
  # (_holderOf), else, that holder holding none, the person's, which always answers: the person is the
  # holder every climb ends at, and always holds both (User.DRAWING_PIECES_ALWAYS_HELD, which their
  # write keeps when handed none). A window wearing a cell of a piece may hold none of it -- its toolbar's
  # arrival gave it the person's (ToolbarWdgt.noteDockedOn), but a cell put into a band already docked
  # brings nothing -- and a stroke there still paints. Never the tool: a holder holding no tool is an
  # empty hand, which paints nothing (_toolInReach).
  _choiceToPaintWith: (piece) ->
    @_holderOf(piece).heldDrawingChoice(piece) ? world.user.heldDrawingChoice piece
