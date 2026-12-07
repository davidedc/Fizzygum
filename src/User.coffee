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
# paint surface each find their nearest holder of a piece without asking which kind it is. A toolbar
# is a VIEW of its holder's facts and a CONTROLLER that writes them; each fact has one home per holder.
#   The person also holds their OWN TOOLS, the ONE list of the variants of the stock tools they made
# (drawingToolVariants): a stock tool is never edited, so an edit of one, made through any palette's
# cell, docked or floating, makes a variant of it ("spray 2") that every toolbox of theirs shows, and an
# edit of a variant rewrites it; either means that tool everywhere, since holders hold only a KEY and a
# key means the same members for every holder. And the person holds the TOOL OBJECTS those edits are
# made on (drawingTools), one per key, stock and variant, which the authoring part builds and keeps here.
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
# belongs to: what reads me at a pointer event -- a toolbar cell's press, a paint surface finding its
# holder of a piece (CanvasGlassTopWdgt._holderOf) -- reads `world.user`, the one acting.
class User

  # THE PIECES OF A DRAWING CHOICE, each to the field that holds it: the ONE map from a piece to its
  # field, read by both holders' pair (mine below, FrameWdgt's), so a piece is named the same way
  # wherever it is held. Plain data.
  @DRAWING_CHOICE_FIELDS: {tool: "armedDrawingTool", ink: "drawingInk", sizeStep: "drawingSizeStep"}

  # THE PIECES A PERSON ALWAYS HOLDS: the ink and the pen's size step. Of either, none is NO choice: a
  # window holding none of it has chosen nothing, and its drawings paint with mine
  # (CanvasGlassTopWdgt._choiceToPaintWith), so I always hold one, and my write keeps what I hold when
  # handed none (holdDrawingChoice). Not the tool: a tool of none IS a choice, the empty hand, handed
  # over and held like any tool.
  @DRAWING_PIECES_ALWAYS_HELD: ["ink", "sizeStep"]

  # HOW MANY STEPS a pen size has: a size step counts from 1 to this, and every tool's `sizes` table
  # lists its pen's pixels at each of them (DrawingTool). What a loaded record's step is checked
  # against (Deserializer._userRecordProblem).
  @DRAWING_SIZE_STEPS: 3

  # THE TOOL IN HAND: a tool KEY ('pencil' | 'toothpaste' | 'spray' | …: DrawingTool.stockRecipes' keys), or
  # undefined for an empty hand. A KEY and never a widget: the person holds a pencil, not one particular
  # palette's pencil button, and a key survives the death of every palette that ever showed it.
  #   Born holding a pencil, so a drawing born under the hand is born ready to draw.
  armedDrawingTool: 'pencil'

  # THE TOOL IN HAND BEFORE IT: the key the tool in hand replaced (undefined: an empty hand then, or no
  # change yet), kept by the one write of a choice as the tool changes (writeDrawingChoice), so a tool
  # that hands the hand back -- the colour picker, once it has picked -- re-arms it
  # (CanvasGlassTopWdgt.armPreviousTool). Saved with the world in my record, as the tool in hand is
  # (Serializer._userRecord).
  previousDrawingTool: undefined

  # THE INK IN HAND (a Color): a tool that lays ink reads its holder's at each stroke, through a paint
  # surface's ink verb (CanvasGlassTopWdgt.ink), so a stroke paints in the ink its nearest holder of
  # the ink holds as it starts -- mine for a drawing in no window wearing an ink of its own. Black for
  # every person until they choose another; saved with the world, in my record
  # (Serializer._userRecord), by reference, as the desktop's colour is.
  drawingInk: Color.BLACK

  # THE PEN SIZE IN HAND, as a STEP counted from 1 to DRAWING_SIZE_STEPS: a tool's `sizes` table
  # lists its pen's pixels at each step, and a paint surface's penSize verb reads the table at its
  # nearest holder's step (CanvasGlassTopWdgt.penSize), so one step gives each tool its own size. The
  # second, the middle of three, for every person until they choose another; saved, as the ink.
  drawingSizeStep: 2

  # THE PERSON'S OWN TOOLS, the variants of the stock tools they made: an ordered list of records
  # {key, basedOn, number, members}, in the order made, which every keyed roster of their tools follows
  # after the stock ones (PaintToolbarWdgt._rosterKeys). "spray 2" (`key`, the family's key, a space and
  # the number) is the second of the spray's family: `basedOn` is a stock key (DrawingTool.stockRecipes'
  # keys), the family's first, and `number` counts from 2. `members` is its MEMBER RECORD, a plain record
  # of member name -> source text, in the tool's member order, as the tool last wrote itself
  # (DrawingToolBase.sourceChanged, after an inspector's edit of it) -- the WHOLE tool's members, never a
  # change over its original's, so a Remove of a member is kept too. A stock key has no record here and
  # always means its stock members (DrawingTool.stockMembers): the first edit of a stock tool makes a
  # variant instead. TEXT, never a function: the person types text, and the CoffeeScript must stay around
  # to be opened and edited again. undefined until the first variant builds my own list -- never a list
  # on the prototype, which every person would share.
  drawingToolVariants: undefined

  # THE TOOLS I HOLD: tool key -> the person's tool for it (a DrawingTool), built and kept by
  # DrawingTool.of, which re-makes one from its key's record whenever the key means another one. A part's
  # objects, held here as the person's (the authoring part builds them; I name no class of it), and
  # never saved (my record names its fields: Serializer._userRecord) nor copied (I am in no tree).
  # undefined until the first ask builds my own object.
  drawingTools: undefined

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
    field = User.DRAWING_CHOICE_FIELDS[piece]
    return false if User.sameDrawingChoice value, holder[field]
    holder.previousDrawingTool = holder[field]  if piece is "tool"
    holder[field] = value
    true

  # MY WRITE of a drawing choice, the same for every piece, and it only STATES the fact: `value` is now
  # in hand for `piece` (a tool of undefined = an empty hand, which paints nothing), through the one
  # write both holders share (writeDrawingChoice). Undefined for a piece I always hold
  # (DRAWING_PIECES_ALWAYS_HELD) is no choice, so I keep what I hold and announce nothing: a window
  # holding no ink hands me its none as its colour band floats off it (ToolbarWdgt.noteUndockedFrom),
  # and I keep my ink.
  # IDEMPOTENT -- holding what is already held (sameDrawingChoice) changes nothing and announces
  # nothing -- so re-stating a recorded hand, as a restored snapshot does, is as safe as changing it.
  # That a SECOND TAP on the tool in hand means "put it down" is the meaning of a gesture, not of this
  # fact, so it is decided where the gesture is (CodeInjectingSimpleRectangularButtonWdgt._choiceAPressHolds).
  holdDrawingChoice: (piece, value) ->
    return if !value? and piece in User.DRAWING_PIECES_ALWAYS_HELD
    return unless User.writeDrawingChoice @, piece, value
    # markNonValueChange, not markStale: see the announce seam above. DARK when nobody watches.
    world.dataflow?.markNonValueChange @
    return

  # What I hold for `piece` (DRAWING_CHOICE_FIELDS): the reader of the pair, the same for every piece.
  heldDrawingChoice: (piece) ->
    @[User.DRAWING_CHOICE_FIELDS[piece]]

  # My variant under `key`, its record ({key, basedOn, number, members}: drawingToolVariants), or
  # undefined: a stock key and a key no variant of mine has among them. The one reader of a variant by
  # its key.
  drawingToolVariantFor: (key) ->
    @drawingToolVariants?.find (each) -> each.key is key

  # A NEW VARIANT of the stock tool `basedOn`, holding `members` (a member record), made mine, last in my
  # list: the family's next number (_nextDrawingToolVariantNumber), its key the family's, a space and
  # that number ("spray 2"). I keep the record I am handed: the tool that wrote it remembers making itself
  # from it (DrawingToolBase.sourceChanged), and a duplicate hands me a copy of its own
  # (CodeInjectingSimpleRectangularButtonWdgt.duplicateThisTool). Announced like the hand: every toolbox
  # of mine gives it a cell as my announcement reaches it, in the next dataflow drain
  # (ToolbarWdgt.notePersonsDrawingChoicesOrToolsChanged). Answers the new key.
  addDrawingToolVariant: (basedOn, members) ->
    number = @_nextDrawingToolVariantNumber basedOn
    key = basedOn + " " + number
    (@drawingToolVariants ?= []).push {key, basedOn, number, members}
    world.dataflow?.markNonValueChange @
    key

  # The next number of the family `basedOn`: one more than the highest a variant of mine in it holds,
  # 2 while it has none (the stock tool is the family's first). Counted over the variants that stand, so
  # the number of the highest, once removed, is given again.
  _nextDrawingToolVariantNumber: (basedOn) ->
    highest = 1
    for each in @drawingToolVariants ? [] when each.basedOn is basedOn
      highest = Math.max highest, each.number
    highest + 1

  # My variant `key` holds `members` from now on (a member record, kept as I am handed it, as an add
  # keeps it): the person's own tool for that key rewrote itself (DrawingToolBase.sourceChanged). Its
  # key, family, number and place stay. Every surface using that key takes it up at its next use;
  # announced like the hand. A key no variant of mine has changes nothing.
  rewriteDrawingToolVariant: (key, members) ->
    variant = @drawingToolVariantFor key
    return unless variant?
    variant.members = members
    world.dataflow?.markNonValueChange @
    return

  # MY VARIANT `key` REMOVED, and every holder holding it falls back to its original (`basedOn`): each
  # window holding it (FrameWdgt.instances: the bin's and the shelf's among them, since a window filed
  # there is a window still) and I, each through its own write (holdDrawingChoice); and in each of us a
  # tool held before (previousDrawingTool) that names it names its original, so a tool that hands the
  # hand back never re-arms a key that means nothing. A window's write tells its docked toolboxes at
  # once (FrameWdgt.holdDrawingChoice), and they re-derive their LOOKS only: no cell changes there, the
  # cells follow my announcement. Then the variant goes, with the tool I hold for it (drawingTools), and
  # the announce lets every toolbox of mine let its cell go, in the next dataflow drain
  # (ToolbarWdgt.notePersonsDrawingChoicesOrToolsChanged). A key no variant of mine has changes nothing.
  removeDrawingToolVariant: (key) ->
    variant = @drawingToolVariantFor key
    return unless variant?
    holders = (each for each in Array.from(FrameWdgt.instances) when !each.destroyed).concat [@]
    for holder in holders
      holder.holdDrawingChoice "tool", variant.basedOn  if holder.heldDrawingChoice("tool") is key
      holder.previousDrawingTool = variant.basedOn  if holder.previousDrawingTool is key
    @drawingToolVariants = (each for each in @drawingToolVariants when each isnt variant)
    @drawingToolVariants = undefined  if @drawingToolVariants.length is 0
    delete @drawingTools[key]  if @drawingTools? and Object::hasOwnProperty.call @drawingTools, key
    world.dataflow?.markNonValueChange @
    return

  # My variants BECOME `list`'s (each {key, basedOn, number, members}, in its order): a variant `list`
  # lacks is gone, and an undefined or empty `list` means none. A loaded world states its file's list
  # this way, before its widgets are made (WorldWdgt._restoreSnapshotToolVariants, the list vetted whole
  # first: Deserializer._toolVariantsProblem): the load keeps its users, so a variant made before it must
  # not outlive it. "Unchanged" is read record by record: the same keys in the same order, each of the same
  # family and number, with the same member names in the same order and the same sources (_sameMembers).
  # The records are objects of my own, never `list`'s, each member record made by Object.fromEntries, an
  # own entry whatever its member name spells (read out of a file, it is data) -- fresh records, so each
  # tool I hold, which compares its key's record by identity, re-makes itself at its next ask
  # (DrawingTool.of). The tools themselves stay mine: an inspector open on one goes on editing my tool.
  # Announced like the hand, and only when my variants changed.
  replaceDrawingToolVariants: (list) ->
    incoming = list ? []
    current = @drawingToolVariants ? []
    unchanged = incoming.length is current.length and
      incoming.every (each, i) ->
        mine = current[i]
        each.key is mine.key and each.basedOn is mine.basedOn and each.number is mine.number and User._sameMembers mine.members, each.members
    return if unchanged
    fresh = ({key: each.key, basedOn: each.basedOn, number: each.number, members: Object.fromEntries Object.entries each.members} for each in incoming)
    @drawingToolVariants = if fresh.length > 0 then fresh else undefined
    world.dataflow?.markNonValueChange @
    return

  # Do two member records hold the same members: the same names, in the same order, each with the same
  # source?
  @_sameMembers: (one, other) ->
    oneEntries = Object.entries one
    otherEntries = Object.entries other
    oneEntries.length is otherEntries.length and
      oneEntries.every ([name, source], i) -> otherEntries[i][0] is name and otherEntries[i][1] is source
