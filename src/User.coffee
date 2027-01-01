# User — the PERSON at the machine, and the modal state they carry from one widget to the next:
# what they are HOLDING, not what any widget owns. A plain delegated collaborator (the
# UntitledNamingService / DataflowEngine pattern), NOT a Widget: the world HAS-A list of them,
# `world.users`, with `world.user` naming the one who is acting.
#
# WHY THE STATE LIVES HERE. A DRAWING CHOICE -- the tool, the ink, the pen's size step, each a PIECE
# of what a person paints with (DRAWING_CHOICE_FIELDS) -- is held by one of two HOLDERS, piece by
# piece. A window wearing, in one of its edge slots, a toolbar whose cells choose a piece holds its
# own choice of that piece (FrameWdgt): a toolbar docked there sets it, and the drawings inside that
# window paint with it. Every other choice is held by the person, here: a FLOATING toolbar sets mine,
# and every drawing that stands in no window wearing a toolbar for that piece paints with it. Both
# holders answer the same keyed pair (heldDrawingChoice, holdDrawingChoice), so a toolbar's cell and a
# drawing each find their nearest holder of a piece without asking which kind it is. A toolbar
# is a VIEW of its holder's facts and a CONTROLLER that writes them; each fact has one home per holder.
#   A tool is held by its class's NAME ("PencilMarkWdgt"), never as an object: what a name means is the
# tool class of that name, the same for every holder (toolClassHeldFor asks it by capability, a toolbox by
# MarkWdgt.named, and the two answer the same classes), and a tool a person makes
# is a class like any other, kept by the world's code (SourceEditsRegistry), never by me.
#
# ── THE ANNOUNCE SEAM ────────────────────────────────────────────────────────────────────────
# I am a dataflow NODE (DataflowEngine's duck-typed node protocol: any object the engine holds by
# identity -- the SecondsSource / FrameSource precedent for a non-widget source). A change here
# ANNOUNCES with markNonValueChange, the weaker of the two verbs, because a person has no single
# VALUE for a wire to carry: my watchers RE-READ me. They subscribe with `firesOnAnyChange`, which
# is exactly the seam a reflecting menu row uses (MenuItemWdgt._subscribeToWhatIShow), one
# level up: a row reflects a widget's property, a palette reflects a person's hand.
#
# ── WHAT IS AND IS NOT MINE ──────────────────────────────────────────────────────────────────
# `world.editorFocusWdgt` (which widget the person is editing) and `world.caret` (where their
# typing goes) are the same KIND of fact and are future kin here -- they stay on the world, not
# here.
#   Multi-user INPUT ATTRIBUTION is out of scope: `world.users` is a list because the concept is
# per-person, and it holds ONE member today. Nothing here decides which person an incoming event
# belongs to: what reads me at a pointer event -- a toolbar cell's press, a drawing or its tool's mark
# finding its holder of a piece (holderOfDrawingPieceFor) -- reads `world.user`, the one acting.
class User

  # THE PIECES OF A DRAWING CHOICE, each to the field that holds it: the ONE map from a piece to its
  # field, read by both holders' pair (mine below, FrameWdgt's), so a piece is named the same way
  # wherever it is held. Plain data.
  @DRAWING_CHOICE_FIELDS: {tool: "armedDrawingTool", ink: "drawingInk", sizeStep: "drawingSizeStep"}

  # THE FIELD that holds `piece` (DRAWING_CHOICE_FIELDS), for every write and read of a choice, both holders'; a
  # name that is no piece (an own key of the map: "constructor" is none) is refused, in words, before anything is
  # read or written.
  @fieldOfDrawingPiece: (piece) ->
    unless Object.prototype.hasOwnProperty.call User.DRAWING_CHOICE_FIELDS, piece
      throw new Refusal '"' + piece + '" is not a\ndrawing choice'
    User.DRAWING_CHOICE_FIELDS[piece]

  # THE PIECES A PERSON ALWAYS HOLDS, each with the words a person reads for it: the ink and the pen's size
  # step. Of either, none is NO choice: a window holding none of it has chosen nothing, and its drawings
  # paint with mine (MarkWdgt._choiceToPaintWith), so I always hold one, and my write refuses none of
  # either (holdDrawingChoice). Not the tool: a tool of none IS a choice, the empty hand, handed over and
  # held like any tool.
  @DRAWING_PIECES_ALWAYS_HELD: {ink: "an ink", sizeStep: "a pen size"}

  # Do I always hold `piece` (DRAWING_PIECES_ALWAYS_HELD, an own key of it: "constructor" is none)?
  @alwaysHolds: (piece) ->
    Object.prototype.hasOwnProperty.call User.DRAWING_PIECES_ALWAYS_HELD, piece

  # HOW MANY STEPS a pen size has: a size step counts from 1 to this, and every tool's `sizes` table
  # lists its pen's pixels at each of them (MarkWdgt.penSize). What a loaded record's step is checked
  # against (Deserializer._userRecordProblem).
  @DRAWING_SIZE_STEPS: 3

  # THE TOOL IN HAND: a tool class's NAME ('PencilMarkWdgt' | 'SprayMarkWdgt' | … | a tool made here,
  # 'Spray2MarkWdgt': MarkWdgt.named), or undefined for an empty hand. A NAME and never a widget: the person
  # holds a pencil, not one particular palette's pencil button, and a name survives the death of every
  # palette that ever showed it. A name that names no tool is an empty hand too.
  #   Born with an empty hand, so nothing that follows my hand leaves marks until a tool is picked from a toolbox; a
  # Draw window holds the pencil if it holds none (DrawingWdgt._buildDockedToolbarsNoSettle), so its drawing is born
  # ready to draw.
  armedDrawingTool: undefined

  # THE TOOL IN HAND BEFORE IT: the name the tool in hand replaced (undefined: an empty hand then, or no
  # change yet), kept by the one write of a choice as the tool changes (writeDrawingChoice), so a tool
  # that hands the hand back -- the colour picker, once it has picked -- re-arms it
  # (MarkWdgt.armPreviousTool). Saved with the world in my record, as the tool in hand is
  # (Serializer._userRecord).
  previousDrawingTool: undefined

  # THE INK IN HAND (a Color): a tool that lays ink reads its holder's at each stroke, through a mark's
  # ink verb (MarkWdgt.ink), so a stroke paints in the ink its nearest holder of
  # the ink holds as it starts -- mine for a drawing in no window wearing an ink of its own. Black for
  # every person until they choose another; saved with the world, in my record
  # (Serializer._userRecord), by reference, as the desktop's colour is.
  drawingInk: Color.BLACK

  # THE PEN SIZE IN HAND, as a STEP counted from 1 to DRAWING_SIZE_STEPS: a tool's `sizes` table
  # lists its pen's pixels at each step, and a mark's penSize verb reads the table at its
  # nearest holder's step (MarkWdgt.penSize), so one step gives each tool its own size. The
  # second, the middle of three, for every person until they choose another; saved, as the ink.
  drawingSizeStep: 2

  # THE KEYBOARD FAMILY I type on: "mac" (Cmd and Option) or "pc" (Ctrl), whose conventions every caret follows
  # for line and document ends, word jumps, word and line deletes, select-all, undo and redo
  # (CaretWdgt.chordVerbs), and whether Ctrl+Alt types (a PC's AltGr, CaretWdgt.keystrokeMayType); the world reads
  # its undo and redo chords too, sent to what an undo acts on while no caret is live (WorldWdgt.focusVerbForKey).
  # The page's (keyboardFamilyOfThisPage), never saved with a world -- my record is an explicit one (Serializer._userRecord)
  # -- so a world saved on a Mac imposes no Cmd on a PC.
  keyboardFamily: undefined

  constructor: ->
    @keyboardFamily = User.keyboardFamilyOfThisPage()

  # the family the page's ?keys= names (stashed at boot: window.FIZZYGUM_KEYS), else the platform's own: a Mac's,
  # an iPhone's or an iPad's keyboard is a Mac's (Cmd and Option), every other a PC's (Ctrl)
  @keyboardFamilyOfThisPage: ->
    return window.FIZZYGUM_KEYS if window.FIZZYGUM_KEYS in ["mac", "pc"]
    if /^(Mac|iPhone|iPad|iPod)/.test navigator.platform then "mac" else "pc"

  # ARE TWO DRAWING CHOICES THE SAME: the same value, or equal values -- an ink is a Color, a value
  # class whose equal instances are one colour (Color.equals), and an ink held may be another instance
  # of the same colour (a copy's, a loaded world's, one Color.create made afresh). The ONE meaning of
  # "the same choice": what the one write of a choice finds already held (writeDrawingChoice, for
  # both holders) and what a choice cell is lit by (HolderChoiceButtonWdgt.isActiveTool).
  @sameDrawingChoice: (a, b) ->
    a is b or a?.equals?(b) is true

  # THE ONE WRITE of a drawing choice, for BOTH holders (my holdDrawingChoice and FrameWdgt's, each
  # announcing its own change its own way): `holder` holds `value` for `piece` (DRAWING_CHOICE_FIELDS),
  # and a change of the tool leaves the tool it replaces as the holder's previousDrawingTool. Answers
  # whether anything changed: holding what is already held (sameDrawingChoice) changes nothing, the
  # tool held before included.
  @writeDrawingChoice: (holder, piece, value) ->
    field = User.fieldOfDrawingPiece piece
    return false if User.sameDrawingChoice value, holder[field]
    holder.previousDrawingTool = holder[field]  if piece is "tool"
    holder[field] = value
    true

  # MY WRITE of a drawing choice, the same for every piece, and it only STATES the fact: `value` is now
  # in hand for `piece` (a tool of undefined = an empty hand, which paints nothing), through the one
  # write both holders share (writeDrawingChoice). Undefined for a piece I always hold
  # (DRAWING_PIECES_ALWAYS_HELD) is no choice, and is refused in words ("A person always holds an ink"),
  # nothing changed: a window holding no ink hands me nothing as its colour band floats off it
  # (ToolbarWdgt.noteUndockedFrom), and I keep my ink.
  # IDEMPOTENT -- holding what is already held (sameDrawingChoice) changes nothing and announces
  # nothing -- so re-stating a recorded hand, as a restored snapshot does, is as safe as changing it.
  # That a SECOND TAP on the tool in hand means "put it down" is the meaning of a gesture, not of this
  # fact, so it is decided where the gesture is (PaintToolButtonWdgt._choiceAPressHolds).
  # A program's way to put a choice in a person's hand: `world.user.holdDrawingChoice "ink", red`. Where a drawing
  # follows its window for a piece instead, holderOfDrawingPieceFor says so. A name that is no piece is refused
  # (fieldOfDrawingPiece).
  # scripting API
  holdDrawingChoice: (piece, value) ->
    if !value? and User.alwaysHolds piece
      throw new Refusal "A person always\nholds " + User.DRAWING_PIECES_ALWAYS_HELD[piece]
    return unless User.writeDrawingChoice @, piece, value
    # markNonValueChange, not markStale: see the announce seam above. DARK when nobody watches.
    world.dataflow?.markNonValueChange @
    return

  # What I hold for `piece` (DRAWING_CHOICE_FIELDS): the reader of the pair, the same for every piece. A name that
  # is no piece is refused (fieldOfDrawingPiece).
  # scripting API
  heldDrawingChoice: (piece) ->
    @[User.fieldOfDrawingPiece piece]

  # WHO HOLDS `piece` (DRAWING_CHOICE_FIELDS) FOR `aWidget`, a widget standing in some window's content (a drawing,
  # its mark's: MarkWdgt._holderOf; the tool in a surface's reach: toolClassHeldFor; the content a pen size
  # cell's window shows: DrawingSizeButtonWdgt.hasSomethingToActOn): climbing its ancestors, the first window whose
  # CONTENT it stands in (its contents is the child the climb came up through -- a band is no window's content) and
  # that wears that piece (FrameWdgt.wearsDrawingPiece); none, and the person acting does (world.user). The nearer
  # holder wins: a drawing inside a window wearing a toolbar for a piece follows that window for it, never the hand.
  # The ONE climb, kept in core with the holders it finds and naming no toolbar class, so any asker, core's own
  # included, can make it. A program's way to learn where to hold a choice for a drawing it paints
  # (holdDrawingChoice on the holder answered); a name that is no piece is refused (fieldOfDrawingPiece).
  # scripting API
  @holderOfDrawingPieceFor: (aWidget, piece) ->
    User.fieldOfDrawingPiece piece
    cameThrough = aWidget
    holder = aWidget.parent
    while holder?
      return holder if holder.isFrame?() and holder.contents is cameThrough and holder.wearsDrawingPiece piece
      cameThrough = holder
      holder = holder.parent
    world.user

  # THE TOOL CLASS IN `aWdgt`'S REACH, or undefined: the class the holder of its tool (holderOfDrawingPieceFor)
  # names, where the name is a class's (boot's classNamed: a name is data) whose prototype opens a stroke
  # (beginOn) and whose superclass's does too: a paint tool's class, never the base that gives every tool its
  # strokes and paints nothing itself -- none for a holder holding nothing, or a name of no paint tool. The ONE
  # answer to "which tool reaches here", asked at every use and never kept, so an edit of a tool's class reaches
  # its next stroke through the class itself: the hand's climb at a press and a hover
  # (ActivePointerWdgt.strokeHostOf) and a drawing (StretchableCanvasWdgt._toolClassInReach) ask it. Core,
  # naming no paint tool's class: the capability is asked, not the class.
  @toolClassHeldFor: (aWdgt) ->
    name = User.holderOfDrawingPieceFor(aWdgt, "tool").heldDrawingChoice "tool"
    toolClass = classNamed name  if typeof name is "string"
    toolClass  if toolClass?.prototype.beginOn? and toolClass.__super__?.constructor.prototype.beginOn?

  # EVERY HOLDER HOLDING THE TOOL `name` HOLDS `instead` from now on -- each window (FrameWdgt.instances:
  # the bin's and the shelf's among them) and each person, through its own write (holdDrawingChoice) --,
  # and in each a tool held before (previousDrawingTool) that names it names `instead`. Asked by a tool class
  # being removed, whichever door removes it (MarkWdgt.beforeBeingRemoved, which the one removal step asks:
  # PackageRef.removeClass), so no hand is left holding a name of nothing.
  @everyHolderOfTheToolHolds: (name, instead) ->
    holders = (each for each in Array.from(FrameWdgt.instances) when !each.destroyed).concat world.users
    for holder in holders
      holder.holdDrawingChoice "tool", instead  if holder.heldDrawingChoice("tool") is name
      holder.previousDrawingTool = instead  if holder.previousDrawingTool is name
    return
