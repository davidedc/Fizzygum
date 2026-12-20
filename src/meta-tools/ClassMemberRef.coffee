# ONE MEMBER OF ONE CLASS: the member `name` of a Fizzygum class's PROTOTYPE, `holder`, edited
# through the class's meta-object (Class.applyMemberEdit / removeMember) and recorded for a snapshot
# to replay. Every Fizzygum class is edited this way, a value class or an appearance as much as a
# widget class: the meta-object serves them all, and the edit reaches whoever can show it
# (WorldWdgt.noteCodeChanged). A value class's INSTANCES stay immutable -- an inspector on one is
# read-only -- while its class's members are edited here.
#   I am made for a Fizzygum class's PROTOTYPE and nothing else (MemberRef.of), and my steps need
# that prototype. What I SHOW (shownText): a field reads as the source the first class up its chain
# records, while my holder reads the value that source made, and as its value otherwise
# (_fieldRecordingClass); a text that is a class's recorded source reads with my member's comment in
# that class above it (MemberRef._recordingClass), and my Save splits the two apart again (save).
#
# My edit steps: ONE per operation. Each makes the meta-object's edit AND its registry record
# (SourceEditsRegistry, through _editClassMember / _removeClassMember), so no step of mine can change
# a prototype unrecorded, and a world snapshot replays exactly what was done. Those two notify no
# one: Class leaves that to its caller, and a step can be two of them (a rename is an edit under the
# new name and a removal of the old; a duplicate and a rename share the copy that tells no one,
# _editCopyUnder) -- so each step ends in ONE notification (_notifyOfEdit), and answers true. A step
# that will not act throws a Refusal and changes nothing, as each of MemberRef's does (its header).
#   Where my class's chain draws a LINE (a tool's ends at MarkWdgt: MemberListWdgt.prototypesListedFor), every
# step of mine that would make my class's member under a name above it refuses that name -- an add, a
# duplicate, a rename, a Save, a change by a call (whyNameIsAboveTheLine). A load replaying a file's edits
# takes none of my steps (SourceEditsRegistry): a file holds what the editors took.
class ClassMemberRef extends MemberRef

  #: member editing

  # `opts` goes to the edit (Class.applyMemberEdit): the member's comment and category where my step
  # SETS them (opts.comment, opts.category), or, for a copy, the member whose two it CARRIES
  # (opts.notesOf); else the edit keeps the member's. The record carries the notes the edit set -- a
  # copy's as the edited member then holds them, each only where there is one -- and neither where it
  # set none (SourceEditsRegistry.recordClassEdit).
  _editClassMember: (memberName, source, opts = {}) ->
    theClass = @holder.constructor.class
    theClass.applyMemberEdit memberName, source, opts
    recorded = opts
    if opts.notesOf?
      recorded =
        comment: theClass.commentOf(memberName) or undefined
        category: theClass.categoryOf(memberName) or undefined
    world?.sourceEditsRegistry?.recordClassEdit? @holder, memberName, source, recorded

  _removeClassMember: (memberName) ->
    @holder.constructor.class.removeMember memberName
    world?.sourceEditsRegistry?.recordClassMemberRemoval? @holder, memberName

  #: notifications

  # What my steps' edit reaches, told (the first part of the one notification every step ends in,
  # MemberRef._notifyOfEdit, whose second part -- the member lists on my holder asking their verbs
  # again -- is the base's for me too): code changed under every widget (WorldWdgt.noteCodeChanged),
  # which re-lays and repaints whatever derives from it -- the base's is my holder's alone, and my
  # holder is a class's prototype.
  _tellWhatTheEditReaches: ->
    # settling-call-sanctioned: the tail of my edit steps (_notifyOfEdit), which only an inspector's edit
    # gestures reach (a member list's Add…, Duplicate…, Rename… and Remove, a member editor's Save), at event
    # time and never inside a settle -- the notification is the edit's own settle
    world.noteCodeChanged()

  #: printing

  # Prototype-level truth for a FIELD: the class whose recorded SOURCE it shows (MemberRef._fieldSource
  # reads the source off it), the first class up the chain that records one -- its current source (its
  # body's, or an edit's since: Class.applyMemberEdit keeps it) -- but only while my holder still reads
  # the VALUE that source made there (Class.fieldRecordHolds): a value has no identity to key a record
  # by, so a run's write (or one shadowing it further down) is told by the value it left, which I then
  # show, as an object's member is shown. undefined when no source is recorded, or its value is gone
  # (the base then falls back to showing the VALUE, and shows no comment above it).
  _fieldRecordingClass: ->
    value = @holder[@name]
    goingUpTargetProtChain = @holder
    while goingUpTargetProtChain?.constructor?.class?
      theClass = goingUpTargetProtChain.constructor.class
      if theClass.nonStaticPropertiesSources[@name]?
        return undefined unless Class.fieldRecordHolds goingUpTargetProtChain, @name, value
        return theClass
      goingUpTargetProtChain = goingUpTargetProtChain.__proto__
    undefined

  #: testing

  # WHY NO MEMBER OF MY CLASS CAN BE MADE UNDER `name`, A NAME ABOVE THE LINE my class's chain draws, in words
  # placed for a bubble, or undefined where none is: where a class of the chain draws a line -- the OUTERMOST:
  # among the answers of the classes that declare one, the class of the chain standing furthest up it, whichever
  # class declared it, an answer that is no class of the chain passed over (MemberListWdgt.prototypesListedFor:
  # a tool's ends at MarkWdgt) --, a name the prototypes above the line answer -- a widget's own member, on a
  # tool (`step`, `bounds`, `children`), or one every object answers (`valueOf`) --,
  # since my class's member under it would stand over theirs for every instance of my class: on a tool, every
  # mark. Read off the prototypes as they live on this page, so a member installed on a class above the line is
  # one too. `constructor` is none: every class holds its own, and its own rule refuses it (whyItCannotBe). A
  # name below the line -- a hook of a tool, a parent tool's among them, or a paint verb -- is none: my Save
  # makes my class's own version of it. The words name the member quoted, as a message that starts with a
  # member's name quotes it (MemberRef.whyNameCannotBeTaken says why). The one statement of the rule, which
  # every step that makes a member under a name asks (whyNameCannotBeTaken: an add, a duplicate, a rename), and
  # my Save, my change by a call and an editor showing such a member ask too, each before anything changes; and
  # a member list's choice of a name the line hides says it (MemberListWdgt.chooseMember). A query.
  whyNameIsAboveTheLine: (name) ->
    return undefined  if name is "constructor"
    prototypes = MemberListWdgt.prototypesListedFor @holder
    return undefined  unless prototypes?
    above = Object.getPrototypeOf prototypes[prototypes.length - 1]
    '"' + name + '" is a widget\'s\nown member: a tool\ncan\'t redefine it'  if above? and name of above

  #: member editing

  # a member added to my class is an edit of it to "undefined"; refused, a name taken (MemberRef's). Answers me,
  # the member as it now exists.
  # scripting API
  add: ->
    @_refuseTheName @name, "a new member"
    @_editClassMember @name, "undefined"
    @_notifyOfEdit()
    @

  # A METHOD added to my class IN `category` (a category's name, as my class's record keeps one: a
  # category's member list adds there, MemberListWdgt.addProperty): an edit of my member to a stub, `->`,
  # its category set to `category` (Class.applyMemberEdit's opts.category), recorded with it, then the one
  # notification. A stub, never "undefined": a field stands in no category's list, so the member a person
  # just added would show nowhere in the list they added it in. Refused as an add is. Answers me, as an add does.
  addMethodIn: (category) ->
    @_refuseTheName @name, "a new member"
    @_editClassMember @name, "->", category: category
    @_notifyOfEdit()
    @

  # MY MEMBER CHANGED TO `source` BY A CALL, a script's (world.changeMethod): the edit my Save makes,
  # recorded and told once, with NO COMMENT IN THE SOURCE -- my member keeps its comment and category
  # (Class.applyMemberEdit keeps each it is not handed) unless `opts` names them: opts.comment as lines
  # of `#` ("" clears it), opts.category a category's name. A Save splits a comment off the typed text
  # because the editor shows one above the code; a call hands the code alone. Refused, `constructor`,
  # the class itself (whyItCannotBe), and a name above the line my class's chain draws
  # (whyNameIsAboveTheLine: a widget's own member, on a tool), each a Refusal thrown before anything changes;
  # a member my class inherits from below the line is changed as my Save changes it, made my class's own
  # over its superclass's. Code that does not compile throws, having changed nothing.
  # Answers me, the member as it now exists.
  # scripting API
  changeSource: (source, opts = {}) ->
    throw new Refusal @whyItCannotBe "changed"  if @name is "constructor"
    Refusal.throwIfAny @whyNameIsAboveTheLine @name
    notes = {}
    notes.comment = opts.comment  if opts.comment?
    notes.category = opts.category  if opts.category?
    @_editClassMember @name, source, notes
    @_notifyOfEdit()
    @

  # MY METHOD MOVED to `category` (a category of my class's, Class.categories): a person's gesture, a
  # Save that changes only my method's category -- an edit of my member to the source its function
  # keeps, its category set to `category` (Class.applyMemberEdit's opts.category, its comment kept),
  # recorded with it -- then the one notification. Guarded as the copy is (_sourceToRecompileFor: a
  # method a run replaced has no source to recompile, and is refused, thrown, rather than put back to
  # its recorded source). Only a METHOD my class itself holds moves, as a list of its
  # members shows it (Class.isAListedMethod), never `constructor` (_canBeRenamedOrRemoved: my class's own
  # member), since a category groups methods; any
  # other member, and a move to the category my method stands in already, changes nothing and says
  # nothing. Answers whether it moved my method.
  moveToCategory: (category) ->
    return false unless @_canBeRenamedOrRemoved() and @holder.constructor.class.isAListedMethod @name
    return false if category is @holder.constructor.class.categoryOf @name
    source = @_sourceToRecompileFor "move"
    @_editClassMember @name, source, category: category
    @_notifyOfEdit()
    true

  # THE CATEGORIES MY METHOD CAN MOVE TO, in my class's order (Class.categories): each but the one it
  # stands in, where my move would make the move (moveToCategory) -- a METHOD my class itself holds as a
  # list of its members shows it (Class.isAListedMethod, the one rule of what stands in a category), never
  # `constructor` (_canBeRenamedOrRemoved), whose function keeps its recorded source (_sourceToRecompile,
  # the move's guard asked without a word) -- and none anywhere else: a field, an inherited member, a
  # method a run replaced. A query, saying nothing: what a menu over my member's row offers is built on it
  # (MemberListWdgt.addMenuEntriesForMemberRow), and its press asks it again (moveMemberToCategory).
  categoriesToMoveTo: ->
    return []  unless @_canBeRenamedOrRemoved() and @holder.constructor.class.isAListedMethod(@name) and @_sourceToRecompile()?
    theClass = @holder.constructor.class
    own = theClass.categoryOf @name
    (each for each in theClass.categories() when each isnt own)

  # The shared save scaffolding lives in MemberEditorWdgt.save; a class's member differs only in HOW
  # the edit is applied: through the meta-object that owns the member, which compiles it and keeps
  # its source so CoffeeScript stays editable. Its failure is any save's (MemberEditorWdgt.save runs me
  # through Widget._savingTypedCode): an edit that does not compile changes nothing and is reported;
  # any other throw reaches the Error log.
  #   THROUGH THE SPLIT: the typed text is my member's comment and its source where my editor shows the
  # one above the other (_typedCommentAndSource). The source is edited; the comment is handed only where
  # it differs from the one my member has as it stands, which is the one the edit keeps when none is
  # handed: a Save that leaves the comment as shown records none, and one whose comment lines the person
  # deleted hands "", clearing it. A compile error's place (typedLocation: the compiler's, and
  # Widget.refuseCodeAfterAFunction's) is counted in the source handed on, so its line is shifted down
  # by the comment's lines, and the refusal names the line the person sees.
  #   REFUSED FIRST, a name above the line my class's chain draws (whyNameIsAboveTheLine: a widget's own member,
  # on a tool), a Refusal thrown before anything changes; an editor on such a member takes no typing and its Save
  # stands disabled, saying why (MemberEditorWdgt), so no press reaches this.
  save: (txt) ->
    Refusal.throwIfAny @whyNameIsAboveTheLine @name
    {comment, source} = @_typedCommentAndSource txt
    opts = if comment? and comment isnt @holder.constructor.class.commentOf(@name) then {comment} else {}
    # my class's own member, method or field: the Class meta-object owns the edit mechanics
    # (Class.applyMemberEdit -- super rewritten exactly as at boot). Unlike an instance edit,
    # nothing but the record remembers a prototype edit -- the registry's essential case (§12).
    try
      @_editClassMember @name, source, opts
    catch error
      error.typedLocation.line += comment.split("\n").length if comment and error?.typedLocation?
      throw error
    @_notifyOfEdit()
    true

  # The text typed in my editor as my Save hands it on, {comment, source}: split apart at its leading
  # comment (Class.splitLeadingComment: "" for a text opening on code) where my editor shows my member's
  # comment above its code -- the text I show is a class's recorded source (MemberRef._recordingClass,
  # the answer my text reads too) -- else the text whole as the source and no comment (undefined: the
  # edit keeps my member's), as where my editor shows a field's value.
  _typedCommentAndSource: (txt) ->
    if @_recordingClass()? then Class.splitLeadingComment txt else {comment: undefined, source: txt}

  # THE COPY a duplicate and a rename share, which tells no one: an edit under newName of my member's
  # recorded SOURCE (_sourceToRecompileFor), so the copy is recompiled and its `super` calls the new
  # name. The copy carries my member's comment and category with its source, as my class's stores hold
  # them (opts.notesOf): carried, never judged, so the member of a class the meta-system's constructor
  # alone made, from a text of its own (a test's class), whose text may hold a `###` block or code above
  # a member (Class._refuseNotes), copies as any other. Its record
  # carries only the notes there are, and a replay keeps newName's for one it does not carry: none,
  # since newName is a name my holder does not answer, by my steps' guard below
  # (Class.applyMemberEdit, SourceEditsRegistry.recordClassEdit). A member with no source to recompile
  # is refused, thrown, changing nothing.
  _editCopyUnder: (newName, verb) ->
    @_editClassMember newName, (@_sourceToRecompileFor verb), notesOf: @name

  # THE SOURCE A RECOMPILE OF MY MEMBER STARTS FROM -- a copy's (_editCopyUnder) and a move's
  # (moveToCategory), the one guard they share. A member with none to recompile (_sourceToRecompile) is
  # refused: a Refusal thrown, with the gesture's verb in the words, and my member's name quoted, as a
  # message that starts with a member's name quotes it (MemberRef.whyNameCannotBeTaken says why).
  _sourceToRecompileFor: (verb) ->
    source = @_sourceToRecompile()
    throw new Refusal '"' + @name + '" has no CoffeeScript\nsource in ' + @holder.constructor.class.name + "\nto " + verb  unless source?
    source

  # The guard itself, a query that says nothing: the source I show for my member (shownText) -- a
  # function's, the one its FUNCTION keeps (Class.memberRecordOf); a field's, its class's only while my
  # holder holds the value it made (Class.fieldRecordHolds) -- or undefined for a member my class has no
  # source for (one its source never wrote, nor any edit since) and one a run replaced or rewrote (its
  # source is no longer what it holds), which have nothing to recompile. Asked by the refusal above, and,
  # quietly, by what my method can move to (categoriesToMoveTo), on which a menu is built.
  _sourceToRecompile: ->
    theClass = @holder.constructor.class
    held = @holder[@name]
    source = theClass.nonStaticPropertiesSources[@name]
    sourceIsWhatItHolds = if Utils.isFunction(held) then Class.memberRecordOf(held) is source else Class.fieldRecordHolds @holder, @name, held
    source  if theClass.definesMember(@name) and sourceIsWhatItHolds

  # A duplicate is the copy alone (_editCopyUnder), recorded as the one edit under the new name, then
  # the one notification. Refused, changing nothing and telling no one, as MemberRef's is: a member my
  # class does not hold itself, or `constructor` (_refuseTheStep); a new name no member can take
  # (_refuseTheName: under a name my holder answers, the edit would replace a member my class defines,
  # or define one over a superclass's); and the copy's own guard, a member with no source to recompile.
  # Answers the copy, the member under `newName`.
  # scripting API
  duplicate: (newName) ->
    @_refuseTheStep "duplicated"
    @_refuseTheName newName, "a duplicate"
    @_editCopyUnder newName, "duplicate"
    @_notifyOfEdit()
    MemberRef.of @holder, newName

  # A rename is the copy (_editCopyUnder), then a removal of the old name: the record of it is the two
  # steps, and it tells once. Refused as a duplicate is, and as MemberRef's rename: a rename onto my
  # member's own name, which would remove the member the copy just wrote, is nothing to do -- it does
  # nothing, says nothing and answers false. Otherwise it answers the member under its new name.
  # scripting API
  rename: (newName) ->
    @_refuseTheStep "renamed"
    return false  if newName is @name
    @_refuseTheName newName, "a rename"
    @_editCopyUnder newName, "rename"
    @_removeClassMember @name
    @_notifyOfEdit()
    MemberRef.of @holder, newName

  # My class's member, through the Class meta-object (never a raw delete, re-key or assignment
  # on the prototype, after which the class's store of member sources would disagree with what
  # its prototype holds, and neither the next edit nor a snapshot load could tell). Removing a
  # member my class defines over its superclass's leaves the superclass's in force
  # (Class.removeMember). Refused, a member my class does not hold itself, or `constructor`
  # (_refuseTheStep). Answers nothing: nothing is made.
  # scripting API
  remove: ->
    @_refuseTheStep "removed"
    @_removeClassMember @name
    @_notifyOfEdit()
    return
