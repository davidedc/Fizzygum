# ONE MEMBER OF ONE OBJECT: the member `name` of `holder`. I say what an inspector shows of that
# member (shownText), and I am the one place that knows HOW it is edited. An OBJECT's member is
# edited through THE INSTANCE EDIT PROTOCOL, which its holder services -- a widget (Widget), or any
# object that answers the same verbs. Its verbs make a holder EDITED AS AN OBJECT (canEdit asks for
# them):
#   - injectProperty (name, txt): the member becomes the value txt evaluates to, compiled before
#     anything changes (a compile error is thrown, changing nothing), a function made from txt kept
#     with its source -- through the one body every holder shares, Widget.injectPropertyInto, which
#     each holder hands its own evaluation of an assignment against itself (that body may not call a
#     holder's private one). A holder that keeps only some members refuses the others there, thrown
#     like a compile error.
#   - addOwnProperty (name), duplicateOwnProperty (oldName, newName), renameOwnProperty (oldName,
#     newName), removeOwnProperty (name): each makes its edit. A widget's always do; a holder that
#     refuses one changes nothing and throws a Refusal saying why.
#   - sourceChanged (): the ONE notification, made by a person's GESTURE once its edit is made -- my
#     steps' (_notifyOfEdit) and a run's (Widget._runningAPersonsCode) -- and by nothing else.
# A second capability, apart from the first: a RECEIVER TYPED CODE RUNS AGAINST answers
# evaluateString (code, opts), the RUN verb, code run with the holder as `this` -- what a member
# editor's run rows run (codeReceiverOf). A widget is both; the macro toolkit answers an evaluateString
# of its own and is not edited, so its editor has no run rows. (A paint tool is a class, edited as its
# class through its prototype: ClassMemberRef.)
# Every edit verb but the notification edits alone and tells no one: the product drives them too, as
# plumbing (a load's {"$src"}). Each of my steps (add, save,
# changeSource, duplicate, rename, remove) is what a person's gesture takes, and what a script calls: it
# makes the edit, records it where a world snapshot needs it (a Save of a function: SourceEditsRegistry),
# tells ONCE (_notifyOfEdit), and answers true. A STEP THAT WILL NOT ACT THROWS A Refusal, its words the
# bubble's, changing nothing and telling no one: a name no new member can take (whyNameCannotBeTaken), a
# member it cannot act on (whyItCannotBe), a name its holder refuses. The gesture says it beside the hand
# (Refusal.saidBy); a script catches it. A step with nothing to do -- a rename to my own name --
# answers false. A class's member is ClassMemberRef's, whose steps go through the class's meta-object
# instead.
#   Three questions about a holder are mine to answer too, so no inspector asks them another way:
# which reference a member of it takes (of), whether its members are edited at all (canEdit), and
# what code typed in a member's editor runs against (codeReceiverOf). A gesture asks before it takes
# a step whether its verb applies at all, and a step of mine assumes its holder is one canEdit answers.
#
# SHALLOWLY IMMUTABLE (docs/architecture/immutable-value-classes.md): my two fields are never written
# after construction, though `holder` is a live object. I am a VALUE an inspector's widgets hold: a
# member editor holds me (MemberEditorWdgt.memberRef), and I am an inspector's subject when it shows
# one member (InspectorWdgt.inspectedObject). So a copy and a save of either carry me, an ordinary
# object of my class, and I declare no keptByReferenceOnDeepCopy: a copy of an inspector together
# with its subject must point at the COPIED holder, which only an ordinary walk of me gives (the
# copy's identity map hands my copy the copied holder), never at the original's.
class MemberRef

  # the object whose member I am: a live object, read and edited where it is
  holder: undefined
  # my member's name in my holder
  name: undefined

  # The CoffeeScript kept with the function a Fizzygum class FUNCTION holds as its STATIC `name`
  # (Class.memberRecordOf): its own class's record, or -- a static `extend` copied down, still that very
  # function -- the declaring ancestor's. A function no class made under a record (a run's static, an
  # override no record names) has none and reads as its compiled text, which is true, where a source
  # recorded under the NAME would be code this class does not run. undefined for a holder that is no
  # class function, or a function with no record.
  @_recordedStaticSourceOf: (holder, name) ->
    return undefined unless typeof holder is "function" and classNamed(holder.name) is holder
    Class.memberRecordOf holder[name]

  # THE REFERENCE for the member `name` of `holder`: a CLASS's member when holder is a Fizzygum
  # class's prototype (isAClassPrototype), whose members are its class's, edited through the class's
  # meta-object and recorded, never as an object's; an object's otherwise. The one place that decision
  # is made, so no opener that shows a class's prototype has to send it anywhere else.
  # scripting API
  @of: (holder, name) ->
    if isAClassPrototype holder then new ClassMemberRef holder, name else new MemberRef holder, name

  # Can `holder`'s members be edited at all? A Fizzygum class's prototype, through its class; an
  # object that services the instance edit protocol (my header: its verbs arrive together, so one probe
  # answers for them all) -- a CAPABILITY query, never `instanceof Widget`, so a non-widget that
  # services the protocol is edited too. A
  # number, a string, a Point, a plain object, a built-in class's prototype, a class function: no --
  # you cannot inject a property into 42. Asked by every edit gesture, not only by the builds that
  # offer them: a restored list or editor keeps the buttons its file holds.
  @canEdit: (holder) ->
    (isAClassPrototype holder) or holder?.injectProperty?

  # What code typed in a member's editor runs against (TextWdgt._codeReceiver, through
  # MemberEditorWdgt.codeReceiver): its holder, exactly when typed code can be RUN against it -- it is
  # EDITED AS AN OBJECT (injectProperty, the protocol canEdit asks for, whose notification, sourceChanged,
  # a run ends in) AND it is a RECEIVER TYPED CODE RUNS AGAINST (evaluateString, the run verb), and it is
  # no class's prototype, whose class code run against it would change unrecorded. Two capabilities,
  # both asked (my header names them apart). A widget answers both. The macro toolkit answers
  # a run verb of its own but is not edited, so it has no notification for a run to end in: no run rows
  # either. A holder no edit reaches -- a number, an immutable Point, a plain object, a function -- gets
  # none at all, rather than rows that throw or write to a value meant to stay as it is.
  @codeReceiverOf: (holder) ->
    holder if holder?.injectProperty? and holder.evaluateString? and !isAClassPrototype holder

  #: initialization

  constructor: (@holder, @name) ->

  #: testing

  # I am shown as ONE TEXT, a BODY: an inspector whose subject I am shows my editor, and no member list
  # and no class button (InspectorWdgt.showsOneText), whoever holds me, and an inspector browser stands
  # that inspector where its body goes (InspectorBrowserWdgt._placeNoSettle).
  editsAsText: -> true

  # What my editor shows of me (shownText) is CoffeeScript, drawn in its looks
  # (MemberEditorWdgt.showsCoffeeScript): a function's source, or a value as code prints it.
  showsCoffeeScript: -> true

  #: printing

  # what an inspector titles me (Utils.colloquialNameOf asks): my member's name
  colloquialName: -> @name

  #: comparing

  # Do I name the same member as `other` -- the same holder's, under the same name? Two references
  # made for one member at two clicks are two objects, and an inspector showing one shows the other
  # (InspectorWdgt.showsSubject), so a member chosen again reloads the editor already showing it. The
  # question every value of the tool answers (PackagesRef, PackageRef, CategoryRef, ClassCommentRef
  # answer it too): I ask `other` the question of my own kind (namesMember), never its type, and only a
  # member reference answers it, so nothing else that holds a `holder` and a `name` (a category of a
  # class) is ever the same subject as I am -- asked of a value alone (InspectorWdgt.isAValueOfTheTool):
  # my class's prototype, and ClassMemberRef's, answer it too, and each is a class, no member.
  sameSubjectAs: (other) ->
    InspectorWdgt.isAValueOfTheTool(other) and other.namesMember?(@holder, @name) is true

  # Do I name the member `name` of `holder`? What a member reference answers, asked by sameSubjectAs of
  # the other value; a class's member reference (ClassMemberRef) answers it as I do.
  namesMember: (holder, name) ->
    holder is @holder and name is @name

  #: printing

  # What an inspector shows of my member, which its member editor shows (MemberEditorWdgt: its build,
  # its reload when the member is chosen again, and after a Save of a value): a function's source,
  # read where my holder holds it, or a field's recorded source, else its value as code. Where that
  # text IS a class's recorded source (_recordingClass), my member's comment in that class stands above
  # it, as the class's file has it (Class.withLeadingComment: the comment, a line break, the source;
  # the source alone where the member has none), so the editor shows what the class says of the member
  # beside its code -- on a class's prototype and on an object that inherits the member alike.
  shownText: ->
    val = @holder[@name]

    # A function shows the source of the member my holder HAS, read where it is held: the first link
    # of my holder's prototype chain that holds the member decides.
    #   Held by anything but a Fizzygum class's prototype -- my holder itself, or an object it was
    # made from -- it is a function of that holder's own: the source it keeps (Widget.keptSourceOf, an
    # injected one's), or, held by a class FUNCTION, the source recorded for that very static
    # (_recordedStaticSourceOf); never the source of a class member it shadows.
    #   Held by a class's prototype, it is a class member: the source kept WITH that very function
    # (Class.memberRecordOf), never a source recorded under its NAME, which a run's replacement need not
    # be. A `constructor` row is the class function: its constructor's source where the class writes one.
    #   A function with no source kept or recorded shows as the one printer prints it
    # (Utils.printedFormOf): a Fizzygum CLASS by its name, its code form -- a field holding one, and
    # the `constructor` row of a class that writes no constructor -- and any other function as its
    # compiled text.
    if Utils.isFunction(val)
      holder = @_linkHoldingMyMember()
      source =
        if holder? and !isAClassPrototype holder
          Widget.keptSourceOf(val) ? MemberRef._recordedStaticSourceOf holder, @name
        else
          Class.memberRecordOf val
      txt = source ? Utils.printedFormOf val
    else
      # a field shows its recorded source where there is one, else its own VALUE as the one printer
      # prints values (Utils.printedFormOf): CoffeeScript that evaluates to it where it has a code
      # form, so a Save of the text as shown stores what is held -- `Color.create 80, 80, 80`, `[5]`, a
      # string escaped -- and its printed form where it has none (a widget's debug name). An
      # undefined field reads "undefined", whatever my holder's constructor holds under the same name.
      txt = @_fieldSource() ? Utils.printedFormOf val
    recordingClass = @_recordingClass()
    if recordingClass? then Class.withLeadingComment recordingClass.commentOf(@name), txt else txt

  # The first link of my holder's prototype chain that OWNS my member's name -- my holder itself, an
  # object it was made from, a class's prototype -- or undefined where no link does. Where a function
  # my holder answers is held, which decides the source it shows (shownText) and whether that source
  # is a class's record (_recordingClass).
  _linkHoldingMyMember: ->
    link = @holder
    link = Object.getPrototypeOf link until !link? or Object::hasOwnProperty.call link, @name
    link ? undefined

  # THE CLASS WHOSE RECORD THE TEXT I SHOW IS (shownText), or undefined where that text is no class's
  # recorded source: the one answer my text and a class member's Save both read (ClassMemberRef.save),
  # so the comment an editor shows above my member's code and the comment its Save splits off cannot
  # disagree. A FUNCTION is a class's record where a Fizzygum class's prototype holds it
  # (_linkHoldingMyMember: on an object or a class's prototype alike; `constructor` too, whose function
  # is the class, its record the class's constructor source) and that class records under my name the
  # very source kept with the function (Class.memberRecordOf): a member whose source names a function
  # made elsewhere (`foo: Bar::baz`) shows that function's source, which is no record of my name's, and
  # so no comment of my name's. An object's own function shows the source it keeps, no class's. A
  # FIELD is a class's record where its recorded source is shown, the class _fieldSource reads it from
  # (_fieldRecordingClass); an object's field shows its value, no class's record.
  _recordingClass: ->
    val = @holder[@name]
    return @_fieldRecordingClass() unless Utils.isFunction val
    link = @_linkHoldingMyMember()
    return undefined unless isAClassPrototype link
    theClass = link.constructor.class
    record = Class.memberRecordOf val
    theClass if record? and theClass?.nonStaticPropertiesSources[@name] is record

  # the recorded SOURCE of my member when it is no function -- the one the class that records it keeps
  # (_fieldRecordingClass) -- or undefined to show its VALUE.
  _fieldSource: ->
    @_fieldRecordingClass()?.nonStaticPropertiesSources[@name]

  # the class whose record of my member is shown when it is no function (_fieldSource), or undefined
  # to show its VALUE: an OBJECT's member keeps showing the instance's value -- per-instance state is
  # its own truth. ClassMemberRef overrides this with the prototype-level truth (the class up its
  # chain that records the field, while its value holds).
  _fieldRecordingClass: ->
    undefined

  #: testing

  # Can a rename, a removal or a duplicate act on my member? Where nothing says it cannot
  # (whyItCannotBe: the participle it is asked with shapes only its words, never whether it answers).
  # Asked by a class member's move to a category and its list of categories (ClassMemberRef), which
  # act only on a member my holder's class itself holds.
  _canBeRenamedOrRemoved: ->
    !@whyItCannotBe("renamed")?

  # WHY A RENAME, A REMOVAL OR A DUPLICATE CANNOT ACT ON MY MEMBER, in words placed for a tooltip and a
  # bubble that say what my member cannot be (`done`: "duplicated", "renamed", "removed"), or undefined
  # where they can: only a member my holder OWNS can. One up its prototype chain belongs to a class,
  # and is edited as that class's member: removed here it would delete nothing, and renamed or
  # duplicated here it would become a copy of the class's member on my holder with no source of its
  # own, which no world snapshot can save -- so its words name the class whose prototype holds it
  # (_linkHoldingMyMember; a link that is no class's prototype is named for what it is, an object).
  # Nor `constructor`, which is my holder's class itself (Class.refuseTheConstructor). The one
  # statement of the rule, which _canBeRenamedOrRemoved derives and a member list's verbs read
  # (MemberListWdgt.whyVerbDoesNotApply). My member's name quoted, as a message that starts with a
  # member's name quotes it (whyNameCannotBeTaken says why). A query.
  whyItCannotBe: (done) ->
    if @name is "constructor"
      return '"constructor" is the\nclass itself: it cannot\nbe ' + done
    return undefined  if Object::hasOwnProperty.call @holder, @name
    link = @_linkHoldingMyMember()
    from = if isAClassPrototype link then link.constructor.name else "an object"
    '"' + @name + '" is inherited\nfrom ' + from + ": only a\nmember of its own can\nbe " + done + " here"

  # WHY NO MEMBER OF MY HOLDER CAN BE MADE UNDER `name` BY ITS CODE, A NAME ABOVE THE LINE its class's chain
  # draws (MemberListWdgt.prototypesListedFor), in words placed for a bubble, or undefined where none is: a
  # line is drawn among a CLASS's members (ClassMemberRef's answer), and an object's own member is a value of
  # its own, so here none is. Asked by every step that makes a member under a name (whyNameCannotBeTaken),
  # by a class member's Save and its change by a call, and by an editor that shows such a member
  # (MemberEditorWdgt), before anything changes. A query.
  whyNameIsAboveTheLine: (name) ->
    undefined

  # WHY NO NEW MEMBER OF MY HOLDER CAN TAKE THE NAME `name`, in words placed for a bubble, or undefined
  # where one can. An add, a duplicate and a rename each make a member under a new name (`noun` names
  # which: "a new member", "a duplicate", "a rename"), and three names refuse it:
  #   - `constructor`, which no member can take: a widget's or a prototype's `constructor` is its class,
  #     what every `.constructor` read answers (Class.refuseTheConstructor);
  #   - a name above the line my holder's class's chain draws (whyNameIsAboveTheLine: a widget's own
  #     member, on a tool), in that rule's words;
  #   - a name my holder already ANSWERS, its own member's or one it inherits: the new member would
  #     overwrite an own one, or stand over an inherited one and change what my holder answers (an add
  #     of `color` on a rectangle: an own member holding nothing, so the rectangle paints no fill). An
  #     own version of an inherited member is made the one way that stays: that member's Save.
  # The test is the `of` test on my holder, which on a holder my edits reach (canEdit) never throws and
  # runs no getter. The one statement of the rule and of its words, which my steps throw
  # (_refuseTheName).
  #   A MESSAGE THAT STARTS WITH A MEMBER'S NAME QUOTES IT ("color" is a member…): a pop-up shows its
  # message with its first character a capital (FrameWdgt._titleDisplayCase, "sentence"), and a member's
  # name is case-sensitive -- `Color` would name another member. Quoted, the first character is the
  # quote mark and the name keeps its case. Every refusal of the code tools that opens on a name quotes
  # it by this rule. A query.
  whyNameCannotBeTaken: (name, noun) ->
    return '"constructor" is the class\nitself: no member can\ntake its name'  if name is "constructor"
    aboveTheLine = @whyNameIsAboveTheLine name
    return aboveTheLine  if aboveTheLine?
    '"' + name + '" is a member\nalready: ' + noun + "\nreplaces no member"  if name of @holder

  # the guards every step opens with: a Refusal thrown, nothing done, where my member cannot be acted on
  # (`done`, whyItCannotBe) or the name a new member would take cannot be taken (whyNameCannotBeTaken)
  _refuseTheStep: (done) ->
    Refusal.throwIfAny @whyItCannotBe done

  _refuseTheName: (name, noun) ->
    Refusal.throwIfAny @whyNameCannotBeTaken name, noun

  #: member editing

  # the one differing step between an object's and a class's add (mirroring save below): an object's
  # member goes through its holder's addOwnProperty twin, which may refuse, throwing (my header).
  # Refused first, my name taken already (_refuseTheName). ClassMemberRef overrides this with its class
  # edit step. Answers me, the member as it now exists.
  # scripting API
  add: ->
    @_refuseTheName @name, "a new member"
    @holder.addOwnProperty @name
    @_notifyOfEdit()
    @

  # the one differing step between an object's and a class's save: an object's member is injected
  # onto my holder (ClassMemberRef overrides this to edit the class's member through its
  # meta-object); an injection that refuses throws, as one that does not compile does, so nothing
  # follows it. A function saved is logged as an instance-scope source edit, which a world snapshot
  # carries (SourceEditsRegistry, §12): this Save is the one writer of that record, so the product's
  # own injections (a load's re-injections) log nothing; and the registry records only a holder with an
  # identity (a widget's).
  save: (txt) ->
    @holder.injectProperty @name, txt
    if Utils.isFunction @holder[@name]
      world?.sourceEditsRegistry?.recordInstanceEdit? @holder, @name, txt
    @_notifyOfEdit()
    true

  # MY MEMBER CHANGED TO `source` BY A CALL, a script's (world.changeMethod reaches a class's through
  # ClassMemberRef's): an object's member is what my Save makes of the source, which has no comment to
  # keep, so `opts` (a class member's comment and category) asks nothing of it. Answers me, the member as it
  # now exists; code that does not compile throws, having changed nothing.
  # scripting API
  changeSource: (source, opts = {}) ->
    @save source
    @

  # the one differing step between an object's and a class's duplicate: my member, kept, and a copy
  # of it under newName on my holder, through its duplicateOwnProperty twin (a field's copy holds the
  # same value; an injected method's is injected again from its kept source, so it keeps a source of
  # its own). Recorded nowhere, as a rename is not: a copied method rides a save as its own {"$src"}.
  # ClassMemberRef overrides this with an edit under the new name. Refused first: a member that is not
  # my holder's own, or `constructor` (_refuseTheStep), and a new name no member can take
  # (_refuseTheName) -- the twin would overwrite a member my holder has under it, and stand an own one
  # over one it inherits -- then by a holder refusing a name of its own, in its twin (my header). Answers the
  # copy, the member under `newName`.
  # scripting API
  duplicate: (newName) ->
    @_refuseTheStep "duplicated"
    @_refuseTheName newName, "a duplicate"
    @holder.duplicateOwnProperty @name, newName
    @_notifyOfEdit()
    MemberRef.of @holder, newName

  # the one differing step between an object's and a class's rename (mirroring save above): an
  # object's member goes through its holder's renameOwnProperty twin (an injected method's function
  # carries its kept source to the new name). ClassMemberRef overrides this with an edit under the new
  # name and a removal of the old. Refused first, a member that is not my holder's own, or `constructor`
  # (_refuseTheStep); then a rename onto my member's own name, which is nothing to do (a move onto it
  # would drop the member), does nothing, says nothing and answers false; then a new name no member can
  # take (_refuseTheName); then a twin refusing a name of its holder's. Answers the member under its new name.
  # scripting API
  rename: (newName) ->
    @_refuseTheStep "renamed"
    return false  if newName is @name
    @_refuseTheName newName, "a rename"
    @holder.renameOwnProperty @name, newName
    @_notifyOfEdit()
    MemberRef.of @holder, newName

  # removal's differing step, same seam as rename: an object's member goes through its holder's
  # removeOwnProperty twin (the member's function goes, and its kept source with it). Refused, a member
  # that is not my holder's own, or `constructor` (_refuseTheStep). Answers nothing: nothing is made.
  # (ClassMemberRef overrides this with its class removal step.)
  # scripting API
  remove: ->
    @_refuseTheStep "removed"
    @holder.removeOwnProperty @name
    @_notifyOfEdit()
    return

  #: notifications

  # The one notification each of my edit steps ends in, once its edit is made -- mine and
  # ClassMemberRef's alike, so it is the ONE seat a step tells from -- in three parts. First, what the
  # edit reaches is told (_tellWhatTheEditReaches), the one part a class's member tells differently.
  # Then every member list on my holder asks its verbs again (MemberListWdgt.noteMembersMayHaveChanged):
  # a step can change which members my holder OWNS -- an add, a duplicate, a rename or a remove which
  # it has, a Save of an inherited member whether that member is its own -- and the list a step was
  # taken in (or the editor a Save was pressed in) is not the only list that may stand on my holder.
  # Last, every inspector on my holder reads its name again (InspectorWdgt.noteSubjectsNameMayHaveChanged):
  # what was told may have renamed it (an edit of a widget's own colloquialName). Last
  # because a name is read through code the person may have written (a colloquialName of their own,
  # Utils.colloquialNameOf), which may throw: the edit, and every list showing what it changed, stand
  # by then.
  _notifyOfEdit: ->
    @_tellWhatTheEditReaches()
    MemberListWdgt.noteMembersMayHaveChanged @holder
    InspectorWdgt.noteSubjectsNameMayHaveChanged @holder

  # what my edit reaches, told: my holder's sourceChanged (a widget's, Widget.sourceChanged), since the
  # edit was made under it. ClassMemberRef's is the world's.
  _tellWhatTheEditReaches: ->
    # settling-call-sanctioned: the tail of my edit steps (_notifyOfEdit), which only an inspector's edit
    # gestures reach (a member list's Add…, Duplicate…, Rename… and Remove, a member editor's Save), at event
    # time and never inside a settle -- the notification is the edit's own settle
    @holder.sourceChanged()
