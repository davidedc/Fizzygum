# A PAINT TOOL AS AN OBJECT A PERSON EDITS: the person's tool for one key (a DrawingTool, made and
# kept by DrawingTool.of), whose OWN members are the tool -- the hooks a paint surface calls through a
# stroke and at a move that lays no paint (strokeBegan, strokeMoved, strokeEnded, hovered), any
# helpers they call, and values such as the pen's `sizes` -- each kept with its CoffeeScript source. A
# surface that takes the tool up puts each member on itself as an instance member, compiled there from
# its source (CanvasGlassTopWdgt._takeUpToolInReach), so a member's `@` is that surface, never me.
#   I hold EVERY prototype member a tool has: its fields, its name, the instance edit protocol it
# services (MemberRef's header states the protocol; I am its worked case of a holder that is no
# widget) and its write-through to the person. DrawingTool, what `new` makes, declares none of its
# own, so a member list on a tool -- whose default filter lists what the subject's own class declares
# and what no class declares -- lists the tool's own members alone, read dimmed as a widget's injected
# members are, with my plumbing one class up, where the Inherited filter lists it.
#   The protocol, verb by verb: my injection is the one body every holder shares
# (Widget.injectPropertyInto), evaluated by my own private eval (_evaluateAgainstMe); I keep only a
# member I can write back as TEXT, since the person's record keeps text (_sourceOfMember), and refuse
# any other as code that does not compile is refused; my add, duplicate and rename twins refuse a new
# member under a name the paint surface already answers (nameTheSurfaceAnswers), and each twin answers
# whether it made its edit; my notification (sourceChanged) writes me to the person, whose one list of
# tools of their own every palette and every surface reads (User.drawingToolVariants): an edit of a stock
# tool makes me a new variant of it, and an edit of the person's variant rewrites it.
#   I am EDITED AS AN OBJECT, but I am NO RECEIVER TYPED CODE RUNS AGAINST: I answer no evaluateString,
# the run verb, so a member editor on me offers no run rows (MemberRef.codeReceiverOf). My members run
# with `@` the paint surface that took me up, never me, so code run against me would mean nothing --
# and a run could leave me a member with no source, which no record of the person's could keep.
#   NO WIDGET: I hold functions, strings and keys, never a widget, so I stand in no tree and no
# teardown owes me anything; I live as long as the person who holds me (User.drawingTools), and a widget
# I held would live as long, a window closed and destroyed kept alive by the person's tool. The one
# widget I need to know of -- the holder a door on me was opened from, which my edit making a variant
# arms -- I know through a WeakRef (_editedFrom), which keeps nothing alive.
class DrawingToolBase

  # the key I am the person's tool for: a stock key ('pencil' | 'toothpaste' | 'spray' | …: DrawingTool
  # .stockRecipes' keys) or a key of the person's variants ("spray 2": User.drawingToolVariants) -- my
  # name, and the variant my edits rewrite (sourceChanged)
  toolKey: undefined
  # while I am a variant, the stock key of my family (its `basedOn`: User.drawingToolVariants), so an
  # edit of me that makes a new variant makes it in my family; undefined while I am a stock tool
  basedOn: undefined
  # the person's record my members were last made from or written to (DrawingTool.of compares it, by
  # identity, with what my key means now) and its text (memberCode): derived, never saved
  _madeFrom: undefined
  _memberCode: undefined
  # the holder the last door on me was opened from (noteEditDoorOpenedFor), as a WeakRef, undefined while
  # that door named none: read and let go of by my next edit that makes a variant (sourceChanged), never
  # saved and never copied
  _editedFrom: undefined
  @serializationTransients: ["_madeFrom", "_memberCode", "_editedFrom"]
  # a copy of whatever holds me (an inspector window's Duplicate) holds ME: the person has one tool per key
  keptByReferenceOnDeepCopy: true

  # My key is my identity: a tool always has one.
  constructor: (@toolKey) ->

  # THE NAME OF THE TOOL A KEY NAMES, as a person reads it ("pencil tool"): its one definition, which a
  # tool answers as its own name (colloquialName) and so does the palette's tool button for that key
  # (CodeInjectingSimpleRectangularButtonWdgt.colloquialName), so a window, a menu's title and a row
  # naming either say the same words.
  @colloquialNameForKey: (toolKey) ->
    toolKey + " tool"

  # what an inspector titles me (Utils.colloquialNameOf asks): my key's tool's name
  colloquialName: ->
    DrawingToolBase.colloquialNameForKey @toolKey

  # ---- the instance edit protocol (MemberRef's header) ----------------------------------------

  # MY EVALUATION of an injection's assignment against myself: codeSource compiled (compileFGCode) and
  # run with me as `this`, the evaluation I hand the one body every holder shares
  # (Widget.injectPropertyInto), which may not call it itself (it is mine and private) and so is handed
  # it. The same one line as Widget.evaluateString, written here and not shared: a widget's injection
  # keeps evaluating in that method, as it is, and mine is PRIVATE, so I answer no run verb (my header:
  # no code is run against me). opts.typedFrom places a compile error in the text a person typed, as
  # Widget's does.
  _evaluateAgainstMe: (codeSource, opts = {}) ->
    eval compileFGCode codeSource, true, typedFrom: opts.typedFrom

  # The edit alone: the member `propertyName` becomes the value txt evaluates to, through the one body
  # every holder shares (Widget.injectPropertyInto: compiled before anything changes, a function made
  # from txt kept with its source). KEPT ONLY IF I CAN WRITE IT BACK AS TEXT, the way the person's
  # record keeps it (_sourceOfMember): a function with its kept source, or a value with a code form.
  # What a txt NAMING a function (`Math.max`) or holding a widget makes is neither, so I put back what
  # I held under that name -- my own member, or none -- and refuse it as code that does not compile is
  # refused (`isCompileError`), which the saving gesture tells beside the hand and leaves the editor
  # modified (Widget._savingTypedCode). Every plumbing caller (a load's {"$src"}, my duplicate twin)
  # hands me a kept source or a code form, and is never refused (a stand-in's text, duplicated, throws
  # again as it threw when I was made: _standInFor).
  injectProperty: (propertyName, txt) ->
    had = Object::hasOwnProperty.call @, propertyName
    before = @[propertyName]
    Widget.injectPropertyInto @, propertyName, txt, (assignment, opts) => @_evaluateAgainstMe assignment, opts
    return if DrawingToolBase._sourceOfMember(@[propertyName])?
    if had then @[propertyName] = before else delete @[propertyName]
    refusal = new Error "the code makes no member a tool can keep",
      cause: new Error "a tool's member is a function, or a value written as code"
    refusal.isCompileError = true
    throw refusal

  # the add twin: a new own member, undefined until a save gives it a value -- refused under a name the
  # paint surface answers (_refusesAsAToolMemberName). Answers whether it added.
  addOwnProperty: (propertyName) ->
    return false if @_refusesAsAToolMemberName propertyName
    @[propertyName] = undefined
    true

  # the duplicate twin: my member oldName, kept, and a copy of it under newName -- refused under a name
  # the paint surface answers. A function with its kept source is injected again under the new name, from
  # that source and through my own injectProperty, so the copy keeps a source of its own; anything else
  # is the slot copied. Answers whether it duplicated.
  duplicateOwnProperty: (oldName, newName) ->
    return false if @_refusesAsAToolMemberName newName
    keptSource = Widget.keptSourceOf @[oldName]
    if keptSource?
      @injectProperty newName, keptSource
    else
      @[newName] = @[oldName]
    true

  # the rename twin: my member re-keyed, its function carrying its kept source to the new name --
  # refused under a name the paint surface answers. Answers whether it renamed.
  renameOwnProperty: (oldName, newName) ->
    return false if @_refusesAsAToolMemberName newName
    @[newName] = @[oldName]
    delete @[oldName]
    true

  # the remove twin: my member goes, and with its function the source the function keeps. Answers that
  # it removed.
  removeOwnProperty: (propertyName) ->
    delete @[propertyName]
    true

  # A NAME NO TOOL MEMBER TAKES: one the paint surface already answers, owned or inherited -- a member
  # its class chain gives it or a field of its own, each declared at class level, so its class's
  # prototype answers them all. Every member of a tool is put on each surface that takes the tool up as
  # an OWN member, and deleted from it at the next change of tool (CanvasGlassTopWdgt._takeUpToolInReach):
  # under a name the surface answers, it would stand over the surface's own -- a member `width` over its
  # width(), so the surface's own feedback throws at every move; one named hoverMoved or pressBegan over
  # the handlers that take the tool up, so the drawing never paints again -- or overwrite a field of the
  # surface's and then delete it (`bounds`, `parent`), a drawing no one could mend. The rule a member
  # list holds a subject's own new names to (MemberListWdgt._refusesAsAnAnsweredName), one level over:
  # here the surface is what answers. Its ONE statement, asked at TWO doors and no third: the gestures
  # that make a member under a new name, which SAY it to the person (_refusesAsAToolMemberName: Add…,
  # Duplicate…, Rename…), and the surface's take-up, the point of damage, which keeps such a member off
  # every surface whatever brought it into the tool (CanvasGlassTopWdgt._takeUpToolInReach).
  @nameTheSurfaceAnswers: (name) ->
    name of CanvasGlassTopWdgt.prototype

  # A new member's name refused, saying why, when the paint surface answers it (nameTheSurfaceAnswers).
  # Said through the world (I am no widget to open a bubble from), the name quoted as a message that starts
  # with a member's name quotes it (MemberListWdgt._refusesAsAnAnsweredName). Answers whether it refused.
  _refusesAsAToolMemberName: (name) ->
    return false unless DrawingToolBase.nameTheSurfaceAnswers name
    world.inform '"' + name + '" is the paint\nsurface\'s own: no tool\nmember takes its name'
    true

  # THE ONE NOTIFICATION, a person's gesture's (an inspector's Save, Add…, Duplicate…, Rename… and
  # Remove): I write myself to the person, the record I write being the one I remember making myself
  # from, so I am not made again from it. Every palette's cell and every paint surface reading my key
  # takes the edit up at its next use (DrawingTool.of, CanvasGlassTopWdgt._takeUpToolInReach). Nothing of
  # mine paints, lays out or was banned, so that is all an edit of mine changes. Two ways, by what I am:
  #   THE PERSON'S VARIANT for my key (the tool they hold for it: User.drawingTools) is REWRITTEN in place
  # (User.rewriteDrawingToolVariant): its key, number and place stay.
  #   ANY OTHER TOOL -- a stock tool, which no edit changes, or a tool that is not the person's own for
  # its key (one restored from a file with an inspector open on it, one whose variant was removed) --
  # becomes a NEW VARIANT of my family (User.addDrawingToolVariant: my stock key, or the family of the
  # variant I was), and I am RE-KEYED as it: the same object, so the inspector open on me goes on editing
  # me, under the new key and family, the person's tool for that key from now on; the person lets go of
  # me under my old key (their next ask of it makes a fresh stock tool). Then the holder the door on me
  # was opened from (_editedFrom), while it stands, holds the new variant in hand, through its own write
  # (holdDrawingChoice) -- a window's write tells its toolboxes at once, which re-derive their looks; the
  # variant's cell comes with the person's announcement (ToolbarWdgt.notePersonsDrawingChoicesOrToolsChanged)
  # -- and I let go of it. A door that named no holder arms nothing.
  #   ONE SETTLE OF THE WORLD'S around the whole of it (_writeMyselfToThePersonNoSettle, the core): I am no
  # widget, so the settle I open is the world's, and the notification is reached only at event time,
  # never inside a settle (MemberRef._tellWhatTheEditReaches), as a widget's own sourceChanged settles.
  #   THE PERSON'S RECORD KEEPS EXACTLY MY MEMBERS THAT CAN BE READ BACK AS TEXT (memberSources). A
  # member with no source to state (_sourceOfMember answers none: a function with no kept source, a
  # value with no code form) is left out of it, never written as undefined -- no gesture of mine makes
  # one (my Save refuses it), but code run elsewhere can write one straight into me. Such a member stays
  # on me for the session, shown as any member with no source is, reaches no drawing (a surface takes up
  # only what my record holds as text), and is gone with my next make (_takeMembersFrom).
  sourceChanged: ->
    world._settleLayoutsAfter => @_writeMyselfToThePersonNoSettle()

  # sourceChanged's core (its comment says what I write, when I become a new variant, and whose settle
  # stands around me).
  _writeMyselfToThePersonNoSettle: ->
    record = @memberSources()
    @_madeFrom = record
    @_memberCode = JSON.stringify record
    person = world.user
    if person.drawingToolVariantFor(@toolKey)? and person.drawingTools?[@toolKey] is @
      person.rewriteDrawingToolVariant @toolKey, record
      return
    family = @basedOn ? @toolKey
    delete person.drawingTools[@toolKey]  if person.drawingTools?[@toolKey] is @
    @toolKey = person.addDrawingToolVariant family, record
    @basedOn = family
    (person.drawingTools ?= {})[@toolKey] = @
    holder = @_editedFrom?.deref()
    @_editedFrom = undefined
    holder.holdDrawingChoice "tool", @toolKey  if holder? and !holder.destroyed
    return

  # A DOOR ON ME OPENED: told by both ways an inspector opens on me, the door (Widget.spawnInspector) and
  # a step in a browser (InspectorBrowserWdgt.showChoice), `holder` the holder the door's press arms -- a
  # palette cell's "Edit code" names the one its press arms (CodeInjectingSimpleRectangularButtonWdgt.
  # _memberToEdit: a window, or the person) -- or undefined, for any other door and for every step.
  # Remembered, WEAKLY (_editedFrom: my header says why), until my next edit that makes a variant arms it
  # there (sourceChanged). The last door opened is the one remembered, so a door that names no holder
  # leaves me none: an edit through it arms nothing.
  noteEditDoorOpenedFor: (holder) ->
    @_editedFrom = if holder? then new WeakRef holder else undefined
    return

  # ---- my members, read and made -------------------------------------------------------------

  # MY MEMBERS: my own properties no class of mine declares -- exactly what a member list stitches beside
  # my class's members (MemberListWdgt._filteredMemberNames); my fields are declared, so never members.
  _memberNames: ->
    (name for own name of @ when name not of Object.getPrototypeOf @)

  # MY MEMBERS AS THE PERSON'S RECORD KEEPS THEM: member name -> source text (_sourceOfMember), in my
  # members' order, a fresh record each time it is asked -- the members that can be read back as text
  # and no other (sourceChanged states the rule). What I write back, and so what my member code says.
  memberSources: ->
    stated = ([name, DrawingToolBase._sourceOfMember @[name]] for name in @_memberNames())
    Object.fromEntries (entry for entry in stated when entry[1]?)

  # MY MEMBER CODE: my record as one text, the JSON of member name -> source, which a paint surface
  # compares with the one it took up at every use and, on a change, takes up and records as
  # one reading (CanvasGlassTopWdgt._takeUpToolInReach) -- the same string while nothing changed, so the
  # compare is by reference. Kept from my last make or write, worked out again only when neither kept it
  # (a tool restored from a file).
  memberCode: ->
    @_memberCode ?= JSON.stringify @memberSources()

  # The text a member of mine is kept as: a function's kept source (Widget.keptSourceOf), else a value's
  # code form (Utils.codeFormOf), else undefined -- a member that cannot be kept as text. The ONE answer
  # to "can this member be kept as text", which my Save's refusal asks (injectProperty) and my write-back
  # asks (memberSources), so the two cannot disagree.
  @_sourceOfMember: (value) ->
    Widget.keptSourceOf(value) ? Utils.codeFormOf(value)

  # MY MEMBERS MADE FROM `record` (member name -> source: the members of the person's variant my key
  # names, or a stock key's stock members, DrawingTool.stockMembers): every member of mine removed, the record remembered
  # FIRST, by identity (DrawingTool.of compares it) and as text (memberCode), so I am never made again
  # from the same record; then EVERY member of it tried, in its order, through the one body every holder
  # shares (Widget.injectPropertyInto) -- plumbing, refused nothing: a record holds kept sources and
  # code forms. A member whose text cannot be made (it does not compile, or it compiles and throws as it
  # is evaluated) stands in me as its stand-in (_standInFor), and after all of them the FIRST failure is
  # rethrown, ONCE: the house's road for code a person typed that compiles and then throws -- the asking
  # gesture's catch, which says it in the Error log -- while every later ask finds me made, of every
  # member I could make.
  _takeMembersFrom: (record) ->
    delete @[name] for name in @_memberNames()
    @_madeFrom = record
    @_memberCode = JSON.stringify record
    evaluate = (assignment, opts) => @_evaluateAgainstMe assignment, opts
    firstFailure = undefined
    for own name, source of record
      try
        Widget.injectPropertyInto @, name, source, evaluate
      catch error
        firstFailure ?= error
        @_standInFor name, source
    throw firstFailure if firstFailure?
    return

  # THE STAND-IN for my member `name`, whose text `source` in the person's record could not be made into
  # it: a FUNCTION THAT DOES NOTHING, keeping `source` as its source (Widget.keepSourceWith). A function,
  # because a function is the one kind of member that carries its own text: so the inspector lists the
  # member and its editor shows the person's text (MemberRef.shownText reads the kept source, and my
  # members are edited, MemberRef.canEdit), a Save of mended text makes the real member in its place
  # (injectProperty), and my write-back hands the text on unchanged (memberSources, through
  # _sourceOfMember), so the person's record loses nothing. It is a made member nowhere that would
  # mislead: no surface gets it -- a surface takes me up from the TEXT, which fails there the same way
  # and leaves the member off it (CanvasGlassTopWdgt._takeUpToolInReach) -- and a world snapshot or a
  # file holding me writes no {"$src"} for it (its text spells no function literal): that save is
  # refused by the member's name until it is mended or removed (Serializer), while the person's own
  # record carries the text. Its row in my member list reads as a method's ("fn").
  _standInFor: (name, source) ->
    standIn = ->
    Widget.keepSourceWith standIn, source
    @[name] = standIn
    return
